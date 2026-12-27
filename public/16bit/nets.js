// TensorFlow.js로 두 공개 모델을 돌린다: Spleeter 4stems(음원 분리)와 Basic Pitch(음높이).
'use strict';
(() => {
  const STEMS = ['vocals', 'drums', 'bass', 'other'];
  const CACHE = '16bit-models-v1';

  async function pickBackend(wasmPath) {
    const web = typeof WorkerGlobalScope !== 'undefined' && typeof OffscreenCanvas !== 'undefined';
    if (web) {
      const gl = new OffscreenCanvas(1, 1).getContext('webgl2'), info = gl && gl.getExtension('WEBGL_debug_renderer_info');
      const name = gl ? String(gl.getParameter(info ? info.UNMASKED_RENDERER_WEBGL : gl.RENDERER)) : '';
      if (gl && !/swiftshader|llvmpipe|software/i.test(name)) try { if (await tf.setBackend('webgl')) { await tf.ready(); return 'webgl'; } } catch (e) { console.warn(e); }
    }
    tf.wasm.setWasmPaths(wasmPath);
    await tf.setBackend('wasm'); await tf.ready();
    return 'wasm';
  }

  // 가중치는 처음 한 번만 내려받고 브라우저에 보관한다
  async function getBytes(url, onBytes) {
    let store = null;
    try { store = await caches.open(CACHE); } catch {}
    const hit = store && await store.match(url);
    if (hit) { const b = await hit.arrayBuffer(); onBytes(b.byteLength); return b; }
    const res = await fetch(url);
    if (!res.ok) throw new Error('MODEL');
    const reader = res.body.getReader(), parts = [];
    let size = 0;
    for (;;) { const { done, value } = await reader.read(); if (done) break; parts.push(value); size += value.length; onBytes(value.length); }
    const all = new Uint8Array(size);
    let at = 0;
    for (const p of parts) { all.set(p, at); at += p.length; }
    if (store) try { await store.put(url, new Response(all)); } catch {}
    return all.buffer;
  }

  function unpack(entries, buffer) {
    const w = {};
    for (const e of entries) {
      const size = e.shape.reduce((a, b) => a * b, 1);
      if (e.dtype === 'float32') { w[e.name] = tf.tensor(new Float32Array(buffer, e.offset, size), e.shape); continue; }
      const q = new Int8Array(buffer, e.offset, size), f = new Float32Array(size), C = e.shape[3], O = e.shape[2];
      for (let i = 0; i < size; i++) f[i] = q[i] * e.scale[e.axis === 3 ? i % C : Math.floor(i / C) % O];
      w[e.name] = tf.tensor(f, e.shape);
    }
    // 배치 정규화는 추론 때 곱셈·덧셈 하나로 줄일 수 있다
    for (let i = 0; i < 12; i++) {
      const [g, b, m, v] = ['gamma', 'beta', 'moving_mean', 'moving_variance'].map(k => w[`bn${i}/${k}`]);
      w[`bn${i}`] = tf.tidy(() => { const s = g.div(v.add(1e-3).sqrt()); return [s, b.sub(m.mul(s))]; });
      tf.dispose([g, b, m, v]);
    }
    return w;
  }

  // Spleeter의 unet.py와 같은 구조
  const unet = (w, x) => tf.tidy(() => {
    const conv = (t, i) => tf.conv2d(t, w[`conv${i}/kernel`], 2, 'same').add(w[`conv${i}/bias`]);
    const norm = (t, i) => t.mul(w[`bn${i}`][0]).add(w[`bn${i}`][1]);
    const up = (t, i) => { const [b, h, l] = t.shape, k = w[`up${i}/kernel`]; return norm(tf.elu(tf.conv2dTranspose(t, k, [b, h * 2, l * 2, k.shape[2]], 2, 'same').add(w[`up${i}/bias`])), 6 + i); };
    const skip = [];
    let t = x;
    for (let i = 0; i < 6; i++) { const c = conv(t, i); skip.push(c); if (i < 5) t = tf.elu(norm(c, i)); }
    t = up(skip[5], 0);
    for (let i = 1; i < 6; i++) t = up(tf.concat([skip[5 - i], t], 3), i);
    return tf.sigmoid(tf.conv2d(t, w['conv6/kernel'], 1, 'same', 'NHWC', 2).add(w['conv6/bias'])).mul(x);
  });

  async function load(base, progress, fetchBytes = getBytes) {
    let got = 0;
    const count = n => { got += n; progress(Math.min(1, got / 45.18e6)); };
    const json = async u => JSON.parse(new TextDecoder().decode(await fetchBytes(base + u, count)));
    const nets = [];
    for (const s of STEMS) nets.push(unpack(await json(`models/spleeter/${s}.json`), await fetchBytes(`${base}models/spleeter/${s}.bin`, count)));
    const topo = await json('models/basic-pitch/model.json');
    const bp = await tf.loadGraphModel(tf.io.fromMemory({
      modelTopology: topo.modelTopology, format: topo.format,
      weightSpecs: topo.weightsManifest.flatMap(m => m.weights),
      weightData: await fetchBytes(`${base}models/basic-pitch/${topo.weightsManifest[0].paths[0]}`, count),
    }));

    async function separateChunk(mag) {
      const x = tf.tensor4d(mag, [1, 512, 1024, 2]), out = [];
      for (const w of nets) { const y = unet(w, x); out.push(await y.data()); y.dispose(); }
      x.dispose();
      return out;
    }

    // 2초 창을 겹쳐 가며 돌리고, 가장자리 15프레임을 버린 뒤 실제 시각의 프레임에 놓는다
    async function pitch(x, progress) {
      const WIN = 43844, HOPS = 36164, PAD = 3840, n = Math.floor(x.length / 256) + 1;
      const frames = new Float32Array(n * 88), onsets = new Float32Array(n * 88), windows = Math.ceil((x.length + PAD) / HOPS);
      for (let i = 0; i < windows; i++) {
        const seg = new Float32Array(WIN), at = i * HOPS - PAD;
        seg.set(x.subarray(Math.max(0, at), Math.min(x.length, at + WIN)), Math.max(0, -at));
        const input = tf.tensor3d(seg, [1, WIN, 1]), res = bp.execute(input, ['Identity_1', 'Identity_2']);
        const [f, o] = await Promise.all(res.map(r => r.data())), shift = Math.round(at / 256);
        tf.dispose([input, res]);
        for (let k = 15; k < 157; k++) { const t = k + shift; if (t >= 0 && t < n) { frames.set(f.subarray(k * 88, k * 88 + 88), t * 88); onsets.set(o.subarray(k * 88, k * 88 + 88), t * 88); } }
        progress((i + 1) / windows);
      }
      return { frames, onsets };
    }
    return { separateChunk, pitch };
  }
  globalThis.Nets = { pickBackend, load };
})();
