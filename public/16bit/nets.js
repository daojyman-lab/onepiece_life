// TensorFlow.js로 세 공개 모델을 돌린다: Spleeter 4stems(음원 분리), SwiftF0(노래 멜로디), Basic Pitch(베이스와 반주).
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
    const count = n => { got += n; progress(Math.min(1, got / 45.31e6)); };
    const json = async u => JSON.parse(new TextDecoder().decode(await fetchBytes(base + u, count)));
    const nets = [];
    for (const s of STEMS) nets.push(unpack(await json(`models/spleeter/${s}.json`), await fetchBytes(`${base}models/spleeter/${s}.bin`, count)));
    const topo = await json('models/basic-pitch/model.json');
    const bp = await tf.loadGraphModel(tf.io.fromMemory({
      modelTopology: topo.modelTopology, format: topo.format,
      weightSpecs: topo.weightsManifest.flatMap(m => m.weights),
      weightData: await fetchBytes(`${base}models/basic-pitch/${topo.weightsManifest[0].paths[0]}`, count),
    }));

    const f0 = {}, f0Bytes = await fetchBytes(`${base}models/swift-f0/model.bin`, count);
    for (const e of await json('models/swift-f0/model.json')) f0[e.name] = { shape: e.shape, data: new Float32Array(f0Bytes, e.offset, e.shape.reduce((a, b) => a * b, 1)) };
    for (const k in f0) if (k.startsWith('conv')) f0[k] = tf.tensor(f0[k].data, f0[k].shape);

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
    // 한 음씩 나는 소리의 음높이 곡선. swift-f0 0.3.0의 계산을 그대로 옮겼다. 16ms마다 {hz, conf}를 돌려준다.
    const PADS = [[1, 1, 1], [3, 1, 1], [3, 1, 1], [51, 0, 17], [51, 0, 17], [54, 0, 27], [54, 0, 27], [40, 0, 40], [40, 0, 40], [48, 0, 48], [48, 0, 48], [6, 1, 2], [6, 1, 2]]; // 위아래 여백, 좌우 여백, 간격
    async function melody(x, progress) {
      const BINS = 128, CHUNK = 1875, FROM = 75, TO = 1200, { spectra, frames } = Engine.multiSpectra(x, f0), hz = new Float32Array(frames), conf = new Float32Array(frames);
      const conv = (t, i, top, bottom, side, gap = 1) => tf.conv2d(tf.pad(t, [[0, 0], [top, bottom], [side, side], [0, 0]]), f0[`conv${i}/kernel`], 1, 'valid', 'NHWC', [gap, 1]).add(f0[`conv${i}/bias`]);
      const same = (t, i) => conv(t, i, PADS[i][0], PADS[i][0], PADS[i][1], PADS[i][2]);
      for (let start = 0; start < frames; start += CHUNK) {
        const end = Math.min(frames, start + CHUNK), a = Math.max(0, start - 11), b = Math.min(frames, end + 10), n = b - a;
        const [scoreT, confT] = tf.tidy(() => {
          const input = tf.tensor4d(spectra.subarray(a * BINS * 3, b * BINS * 3), [1, n, BINS, 3]).transpose([0, 2, 1, 3]);
          let t = tf.relu(same(input, 0));
          for (let i = 1; i < 13; i += 2) t = tf.relu(t.add(same(tf.relu(same(t, i)), i + 1)));
          t = tf.relu(conv(t.slice([0, 0, 0, 0], [1, 96, n, 12]), 13, 1, 0, 1));
          const voiced = tf.concat([conv(t, 14, 2, 2, 0).max(1), input.mean([1, 3]).expandDims(2)], 2).expandDims(1);
          return [conv(t, 15, 0, 0, 0).reshape([95, n]).transpose(), tf.sigmoid(conv(tf.relu(conv(voiced, 16, 0, 0, 1)), 17, 0, 0, 0)).reshape([n])];
        });
        const [score, c] = await Promise.all([scoreT.data(), confT.data()]), table = f0.hz.data, ok = k => k >= 0 && k < 95 && table[k] >= FROM && table[k] <= TO;
        tf.dispose([scoreT, confT]);
        for (let t = start; t < end; t++) {
          const row = (t - a) * 95;
          let any = 0, best = -1, sum = 0, log = 0;
          for (let k = 0; k < 95; k++) { if (score[row + k] > score[row + any]) any = k; if (ok(k) && (best < 0 || score[row + k] > score[row + best])) best = k; }
          for (let k = best - 1; k <= best + 1; k++) if (ok(k)) { const w = Math.exp(score[row + k] - score[row + best]); sum += w; log += w * Math.log(table[k]); }
          hz[t] = Math.exp(log / sum); conf[t] = ok(any) ? c[t - a] : 0;
        }
        progress(end / frames);
      }
      return { hz, conf };
    }
    return { separateChunk, pitch, melody };
  }
  globalThis.Nets = { pickBackend, load };
})();
