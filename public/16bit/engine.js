// 신호 처리·채보 후처리·MIDI·슈퍼패미컴식 샘플러. 외부 의존성이 없어 worker와 테스트가 함께 쓴다.
'use strict';
const OUT = 32000;           // 결과 샘플레이트 (슈퍼패미컴 DSP와 같음)
const IN = 44100;            // 음원 분리 입력
const SR = 22050;            // 분리된 파트와 채보 입력
const HOP = 256, FPS = SR / HOP;
const clamp = (v, a, b) => v < a ? a : v > b ? b : v;
const hz = m => 440 * 2 ** ((m - 69) / 12);

/* ---------- FFT ---------- */
function makeFFT(n) {
  const cos = new Float64Array(n / 2), sin = new Float64Array(n / 2), rev = new Uint32Array(n), bits = Math.log2(n);
  for (let i = 0; i < n / 2; i++) { cos[i] = Math.cos(2 * Math.PI * i / n); sin[i] = -Math.sin(2 * Math.PI * i / n); }
  for (let i = 0; i < n; i++) rev[i] = (rev[i >> 1] >> 1) | ((i & 1) << (bits - 1));
  return (re, im) => {
    for (let i = 0; i < n; i++) { const j = rev[i]; if (j > i) { let t = re[i]; re[i] = re[j]; re[j] = t; t = im[i]; im[i] = im[j]; im[j] = t; } }
    for (let size = 2; size <= n; size *= 2) {
      const half = size / 2, step = n / size;
      for (let i = 0; i < n; i += size) for (let j = 0, k = 0; j < half; j++, k += step) {
        const a = i + j, b = a + half, tr = re[b] * cos[k] - im[b] * sin[k], ti = re[b] * sin[k] + im[b] * cos[k];
        re[b] = re[a] - tr; im[b] = im[a] - ti; re[a] += tr; im[a] += ti;
      }
    }
  };
}
const hann = n => Float64Array.from({ length: n }, (_, i) => .5 - .5 * Math.cos(2 * Math.PI * i / n));

/* ---------- 음원 분리: STFT → 신경망 → 마스크 → 역STFT ----------
   Spleeter와 같은 4096/1024 STFT를 쓰고, 신경망이 다루는 0~11kHz만 되돌려 22.05kHz 모노 파트를 바로 얻는다. */
const FRAME = 4096, STEP = 1024, T = 512, F = 1024;
async function separate(L, R, runNets, progress = () => {}) {
  const fft = makeFFT(FRAME), ifft = makeFFT(FRAME / 2), win = hann(FRAME), half = hann(FRAME / 2);
  const frames = Math.ceil(L.length / STEP) + 3, stems = Array.from({ length: 4 }, () => new Float32Array(Math.ceil(L.length / 2)));
  const re = new Float64Array(FRAME), im = new Float64Array(FRAME), ir = new Float64Array(FRAME / 2), ii = new Float64Array(FRAME / 2);
  const spec = new Float32Array(T * F * 4);
  for (let base = 0; base < frames; base += T) {
    const mag = new Float32Array(T * F * 2), count = Math.min(T, frames - base);
    spec.fill(0);
    for (let t = 0; t < count; t++) {
      const start = (base + t - 3) * STEP;
      for (let i = 0; i < FRAME; i++) { const s = start + i, ok = s >= 0 && s < L.length; re[i] = ok ? L[s] * win[i] : 0; im[i] = ok ? R[s] * win[i] : 0; }
      fft(re, im); // 좌우를 실수부·허수부에 실어 한 번에 변환
      for (let k = 0; k < F; k++) {
        const n = (FRAME - k) % FRAME, o = (t * F + k) * 4, m = (t * F + k) * 2;
        const lr = (re[k] + re[n]) / 2, li = (im[k] - im[n]) / 2, rr = (im[k] + im[n]) / 2, ri = (re[n] - re[k]) / 2;
        spec[o] = lr; spec[o + 1] = li; spec[o + 2] = rr; spec[o + 3] = ri;
        mag[m] = Math.hypot(lr, li); mag[m + 1] = Math.hypot(rr, ri);
      }
    }
    const est = await runNets(mag);
    for (let t = 0; t < count; t++) for (const pair of [0, 2]) {
      ir.fill(0); ii.fill(0);
      for (let k = 0; k < F; k++) {
        const o = (t * F + k) * 4, m = (t * F + k) * 2;
        let sl = 1e-10, sr = 1e-10;
        for (let s = 0; s < 4; s++) { sl += est[s][m] ** 2; sr += est[s][m + 1] ** 2; }
        const part = s => {
          const a = (est[s][m] ** 2 + 2.5e-11) / sl / 2, b = (est[s][m + 1] ** 2 + 2.5e-11) / sr / 2;
          return [a * spec[o] + b * spec[o + 2], a * spec[o + 1] + b * spec[o + 3]];
        };
        const [ar, ai] = part(pair), [br, bi] = part(pair + 1);
        // 역변환은 켤레를 이용해 순방향 FFT로 계산한다: conj(A + iB)
        ir[k] = ar - bi; ii[k] = -(ai + br);
        if (k) { ir[FRAME / 2 - k] = ar + bi; ii[FRAME / 2 - k] = ai - br; }
      }
      ifft(ir, ii);
      const start = (base + t - 3) * STEP / 2, a = stems[pair], b = stems[pair + 1];
      for (let i = 0; i < FRAME / 2; i++) { const s = start + i; if (s >= 0 && s < a.length) { const g = half[i] / FRAME / 1.5; a[s] += ir[i] * g; b[s] -= ii[i] * g; } }
    }
    progress(Math.min(1, (base + T) / frames));
  }
  return { vocals: stems[0], drums: stems[1], bass: stems[2], other: stems[3] };
}

/* ---------- 채보 후처리 ----------
   입력은 Basic Pitch의 확률표(프레임 × 88건반, 0 = A0) */
const KEY0 = 21, KEYS = 88;
function percentile(a, p) { const s = Float32Array.from(a).sort(); return s.length ? s[Math.min(s.length - 1, Math.floor(p * s.length))] : 0; }
function envelope(x) {
  const n = Math.floor(x.length / HOP) + 1, e = new Float32Array(n);
  for (let t = 0; t < n; t++) { let s = 0; const c = t * HOP; for (let i = Math.max(0, c - HOP); i < Math.min(x.length, c + HOP); i++) s += x[i] * x[i]; e[t] = Math.sqrt(s / (2 * HOP)); }
  return e;
}
// 창마다 정규화하는 모델이라 조용한 구간에서도 음을 지어낸다. 실제 음량으로 거른다.
function gate(P, env, ref) {
  for (let t = 0; t < env.length; t++) if (env[t] < ref * .06) { P.frames.fill(0, t * KEYS, (t + 1) * KEYS); P.onsets.fill(0, t * KEYS, (t + 1) * KEYS); }
}
const loudness = (env, ref, a, b) => { let m = 0; for (let t = a; t < b; t++) m = Math.max(m, env[t] || 0); return clamp(.45 + .55 * m / ref, .45, 1); };

// 한 번에 한 음만 내는 파트(보컬·베이스): 가장 그럴듯한 선율 하나를 비터비로 고른다
function monophonic({ frames, onsets }, n, lo, hi, env, ref) {
  const N = hi - lo + 1, REST = .28, SWITCH = 1.2, off = lo - KEY0, back = new Uint8Array(n * (N + 1));
  let cur = new Float32Array(N + 1), nx = new Float32Array(N + 1);
  for (let t = 0; t < n; t++) {
    let top = 0;
    for (let q = 1; q <= N; q++) if (cur[q] > cur[top]) top = q;
    for (let q = 0; q <= N; q++) {
      const jump = cur[top] - SWITCH, stay = cur[q] >= jump;
      back[t * (N + 1) + q] = stay ? q : top;
      const i = t * KEYS + off + q - 1;
      nx[q] = (stay ? cur[q] : jump) + (q ? frames[i] + .5 * onsets[i] : REST);
    }
    [cur, nx] = [nx, cur];
  }
  const path = new Uint8Array(n);
  let q = cur.indexOf(Math.max(...cur));
  for (let t = n - 1; t >= 0; t--) { path[t] = q; q = back[t * (N + 1) + q]; }
  const notes = [];
  for (let t = 0; t < n;) {
    const p = path[t];
    if (!p) { t++; continue; }
    const on = k => k < n ? onsets[k * KEYS + off + p - 1] : 0;
    let e = t + 1;
    while (e < n && path[e] === p && !(e - t >= 7 && on(e) > .5 && on(e) >= on(e - 1) && on(e) > on(e + 1))) e++;
    if (e - t >= 5) notes.push({ t: t / FPS, d: (e - t) / FPS, m: lo + p - 1, vel: loudness(env, ref, t, e) });
    t = e;
  }
  return notes;
}

// 여러 음을 함께 내는 파트: Basic Pitch의 음표 생성 방식(Apache-2.0)을 옮긴 것
function polyphonic({ frames, onsets }, n, lo, hi, env, ref, voices) {
  const ON = .5, FR = .3, TOL = 11, MIN = 7, a = lo - KEY0, b = hi - KEY0, at = (t, k) => t * KEYS + k;
  // 세기가 갑자기 커진 곳도 음의 시작으로 본다
  let om = 0, dm = 1e-9;
  const diff = new Float32Array(n * KEYS), on = new Float32Array(n * KEYS);
  for (let t = 2; t < n; t++) for (let k = a; k <= b; k++) {
    const v = frames[at(t, k)];
    om = Math.max(om, onsets[at(t, k)]);
    dm = Math.max(dm, diff[at(t, k)] = Math.max(0, Math.min(v - frames[at(t - 1, k)], v - frames[at(t - 2, k)])));
  }
  for (let i = 0; i < on.length; i++) on[i] = Math.max(onsets[i], diff[i] * om / dm);
  const left = frames.slice(), found = [];
  const clear = (t, k) => { for (let j = Math.max(0, k - 1); j <= Math.min(KEYS - 1, k + 1); j++) left[at(t, j)] = 0; };
  const forward = (t, k) => { let i = t + 1, gap = 0; while (i < n - 1 && gap < TOL) { gap = left[at(i, k)] < FR ? gap + 1 : 0; i++; } return i - gap; };
  const push = (s, e, k) => { let v = 0; for (let t = s; t < e; t++) v += frames[at(t, k)]; found.push({ s, e, k, amp: v / (e - s) }); };
  for (let t = n - 2; t > 0; t--) for (let k = b; k >= a; k--) {
    const v = on[at(t, k)];
    if (v < ON || v <= on[at(t - 1, k)] || v <= on[at(t + 1, k)]) continue;
    const e = forward(t, k);
    if (e - t <= MIN) continue;
    push(t, e, k);
    for (let i = t; i < e; i++) clear(i, k);
  }
  // 시작점이 뚜렷하지 않은 긴 음 줍기
  const rest = [];
  for (let t = 1; t < n - 1; t++) for (let k = a; k <= b; k++) if (left[at(t, k)] > FR) rest.push(at(t, k));
  rest.sort((p, q) => frames[q] - frames[p]);
  for (const i of rest) {
    if (left[i] <= FR) continue;
    const t = Math.floor(i / KEYS), k = i % KEYS, e = forward(t, k);
    let s = t - 1, gap = 0;
    while (s > 0 && gap < TOL) { gap = left[at(s, k)] < FR ? gap + 1 : 0; s--; }
    s += gap + 1;
    for (let j = s; j < e; j++) clear(j, k);
    if (e - s > MIN * 2) push(s, e, k);
  }
  // 동시 발음 수 제한: 약한 음부터 버린다
  const load = new Uint8Array(n);
  return found.sort((p, q) => q.amp * Math.sqrt(q.e - q.s) - p.amp * Math.sqrt(p.e - p.s)).filter(o => {
    let peak = 0;
    for (let t = o.s; t < o.e; t++) peak = Math.max(peak, load[t]);
    if (peak >= voices) return false;
    for (let t = o.s; t < o.e; t++) load[t]++;
    return true;
  }).map(o => ({ t: o.s / FPS, d: (o.e - o.s) / FPS, m: o.k + KEY0, vel: loudness(env, ref, o.s, o.e) * clamp(.6 + o.amp * .5, .6, 1) })).sort((p, q) => p.t - q.t);
}

// 노래가 없는 곡: 반주에서 가장 높은 선율을 멜로디로 떼어 낸다
function skyline(notes) {
  const lead = [], rest = [];
  for (const n of notes) {
    let covered = 0;
    for (const o of notes) if (o.m > n.m) covered += Math.max(0, Math.min(n.t + n.d, o.t + o.d) - Math.max(n.t, o.t));
    (n.m >= 60 && covered < n.d * .4 ? lead : rest).push(n);
  }
  for (let i = 0; i < lead.length - 1; i++) if (lead[i].t + lead[i].d > lead[i + 1].t) lead[i] = { ...lead[i], d: Math.max(.05, lead[i + 1].t - lead[i].t) };
  return { lead, rest };
}

/* ---------- 드럼과 빠르기 ---------- */
function fluxes(x) {
  const fft = makeFFT(1024), win = hann(1024), n = Math.floor(x.length / HOP) + 1;
  const low = new Float32Array(n), mid = new Float32Array(n), high = new Float32Array(n), tail = new Float32Array(n);
  const re = new Float64Array(1024), im = new Float64Array(1024), hist = [new Float32Array(512), new Float32Array(512)];
  for (let t = 0; t < n; t++) {
    const prev = hist[t % 2]; // 두 프레임(23ms) 전
    let l = 0, m = 0, h = 0, q = 0;
    for (let i = 0; i < 1024; i++) { re[i] = (x[t * HOP - 512 + i] || 0) * win[i] / 256; im[i] = 0; }
    fft(re, im);
    for (let b = 2; b < 488; b++) {
      const v = Math.log1p(300 * Math.hypot(re[b], im[b])), d = v - prev[b];
      prev[b] = v;
      if (b >= 60) q += v;
      if (d > 0) { if (b < 7) l += d; else if (b >= 14 && b < 140) m += d; else if (b >= 280) h += d; }
    }
    low[t] = l / 5; mid[t] = m / 126; high[t] = h / 208; tail[t] = q / 428;
  }
  return { low, mid, high, tail, n };
}
function findTempo(flux) {
  const n = flux.n, env = new Float32Array(n), R = 22, on = new Float32Array(n);
  for (let i = 0; i < n; i++) env[i] = flux.low[i] * .5 + flux.mid[i] + flux.high[i] * .5;
  let acc = 0, sq = 0;
  for (let i = -R; i < n; i++) { // 주변 평균을 빼 음량 변화의 영향을 줄인다
    if (i + R < n) acc += env[i + R];
    if (i - R - 1 >= 0) acc -= env[i - R - 1];
    if (i >= 0) { on[i] = Math.max(0, env[i] - acc / (2 * R + 1)); sq += on[i] ** 2; }
  }
  const sd = Math.sqrt(sq / n);
  if (sd < 1e-4) return 120;
  const ac = lag => { let s = 0; for (let i = lag; i < n; i++) s += on[i] * on[i - lag]; return s / Math.max(1, n - lag) / sd / sd; };
  const lags = Array.from({ length: Math.ceil(FPS * 2) + 4 }, (_, i) => i ? ac(i) : 0);
  let best = -1, period = FPS / 2;
  for (let lag = Math.floor(FPS * 60 / 185); lag <= FPS * 60 / 62; lag++) {
    const s = (Math.max(lags[lag], lags[lag - 1] * .9, lags[lag + 1] * .9) + .5 * Math.max(lags[2 * lag], lags[2 * lag - 1], lags[2 * lag + 1] || 0)) * Math.exp(-.5 * (Math.log2(lag / (FPS / 2)) / .7) ** 2);
    if (s > best) { best = s; period = lag; }
  }
  // 동적 계획법 박 추적 (Ellis 2007) 뒤, 박 간격의 중앙값 근처만 평균 내 정밀도를 높인다
  const score = new Float32Array(n), from = new Int32Array(n).fill(-1);
  for (let i = 0; i < n; i++) {
    let top = 0, arg = -1;
    for (let j = Math.max(0, i - Math.round(period * 2)); j <= i - Math.round(period / 2); j++) { const s = score[j] - 100 * Math.log((i - j) / period) ** 2; if (s > top) { top = s; arg = j; } }
    score[i] = on[i] / sd + top; from[i] = arg;
  }
  let end = n - 1;
  for (let i = Math.max(0, n - Math.round(period)); i < n; i++) if (score[i] > score[end]) end = i;
  const gaps = [];
  for (let i = end; i >= 0 && from[i] >= 0; i = from[i]) gaps.push(i - from[i]);
  if (!gaps.length) return 60 * FPS / period;
  const med = percentile(gaps, .5), near = gaps.filter(g => Math.abs(g - med) <= med * .08);
  return 60 * FPS * near.length / near.reduce((a, b) => a + b, 0);
}
function findDrums(flux) {
  const { low, mid, high, tail, n } = flux, sum = new Float32Array(n), hits = [];
  const ref = b => Math.max(.12, percentile(b.filter((v, i) => i > 0 && v >= b[i - 1] && v >= (b[i + 1] || 0) && v > .05), .9));
  const L = ref(low), M = ref(mid), H = ref(high), Q = percentile(tail, .97) || 1;
  for (let i = 0; i < n; i++) sum[i] = low[i] / L + mid[i] / M + high[i] / H;
  for (let i = 1; i < n - 1; i++) {
    let top = true;
    for (let j = Math.max(0, i - 4); j <= Math.min(n - 1, i + 4); j++) if (sum[j] > sum[i] || (sum[j] === sum[i] && j < i)) top = false;
    if (!top || sum[i] < .35) continue;
    const near = b => Math.max(b[i - 1], b[i], b[i + 1]);
    const l = near(low) / L, m = near(mid) / M, h = near(high) / H, ring = (tail[Math.min(n - 1, i + 4)] || 0) / Q, t = i / FPS;
    const snare = m > .5 && h > .35 && ring > .4;
    if (l > (snare ? .85 : .55)) hits.push({ t, kind: 'kick', vel: clamp(l, .5, 1) }); // 스네어의 저음 성분을 킥으로 세지 않는다
    if (snare) hits.push({ t, kind: 'snare', vel: clamp(m, .5, 1) });
    else if (h > .25) hits.push({ t, kind: 'hat', vel: clamp(h, .35, 1) });
  }
  return hits;
}

/* ---------- 분리된 파트 → 악보 ---------- */
async function transcribe(stems, pitch, progress = () => {}) {
  const n = Math.floor(stems.vocals.length / HOP) + 1, mix = new Float32Array(stems.vocals.length), env = {}, ref = {};
  for (const k in stems) { env[k] = envelope(stems[k]); ref[k] = percentile(env[k], .95); for (let i = 0; i < mix.length; i++) mix[i] += stems[k][i]; }
  const total = percentile(envelope(mix), .95);
  if (total < 2e-4) throw new Error('SILENT');
  const active = k => ref[k] > total * .08; // 새어 들어온 소리뿐인 파트는 비워 둔다
  const run = async (k, from, make) => { if (!active(k)) return []; const P = await pitch(stems[k], p => progress(from + p * .33)); gate(P, env[k], ref[k]); return make(P); };
  let lead = await run('vocals', 0, P => monophonic(P, n, 40, 86, env.vocals, ref.vocals));
  const bass = await run('bass', .33, P => monophonic(P, n, 26, 60, env.bass, ref.bass));
  const hasVoice = lead.reduce((s, x) => s + x.d, 0) > 3;
  let chord = await run('other', .66, P => polyphonic(P, n, 40, 96, env.other, ref.other, hasVoice ? 4 : 5));
  if (!hasVoice) { const s = skyline(chord); lead = s.lead; chord = s.rest; }
  return { dur: mix.length / SR, bpm: findTempo(fluxes(mix)), hasVoice, lead, chord, bass, drums: active('drums') ? findDrums(fluxes(stems.drums)) : [] };
}

/* ---------- MIDI 파일 ---------- */
const PROGRAM = { flute: 73, trumpet: 56, oboe: 68, synth: 80, strings: 48, piano: 0, harp: 46, organ: 19, guitar: 24, slap: 36, finger: 33 };
const DRUM_KEY = { kick: 36, snare: 38, hat: 42 };
function toMidi(score, inst) {
  const PPQ = 480, tick = s => Math.max(0, Math.round(s * score.bpm / 60 * PPQ)), be = (v, n) => Array.from({ length: n }, (_, i) => (v >>> (8 * (n - 1 - i))) & 255);
  const vlq = v => { const o = [v & 127]; while (v >>= 7) o.unshift(v & 127 | 128); return o; };
  const ascii = s => [...s].map(c => c.charCodeAt(0)), chunk = (id, d) => [...ascii(id), ...be(d.length, 4)].concat(d);
  const meta = (type, d) => [0, 255, type, ...vlq(d.length), ...d];
  const track = (name, ch, program, notes) => {
    const ev = [];
    for (const n of notes) { const v = Math.round(clamp(n.vel, 0, 1) * 112) + 15, a = tick(n.t); ev.push([a, 1, 0x90 | ch, n.m, v], [Math.max(a + 1, tick(n.t + n.d)), 0, 0x80 | ch, n.m, 0]); }
    ev.sort((p, q) => p[0] - q[0] || p[1] - q[1]);
    let d = meta(3, ascii(name)), last = 0;
    if (program !== null) d.push(0, 0xC0 | ch, program);
    for (const [t, , ...b] of ev) { d.push(...vlq(t - last), ...b); last = t; }
    return chunk('MTrk', d.concat(meta(47, [])));
  };
  const parts = [
    chunk('MThd', [...be(1, 2), ...be(5, 2), ...be(PPQ, 2)]),
    chunk('MTrk', [...meta(81, be(Math.round(60e6 / score.bpm), 3)), ...meta(88, [4, 2, 24, 8]), ...meta(47, [])]),
    track('Melody', 0, PROGRAM[inst.lead], score.lead), track('Chords', 1, PROGRAM[inst.chord], score.chord), track('Bass', 2, PROGRAM[inst.bass], score.bass),
    track('Drums', 9, null, score.drums.map(d => ({ t: d.t, d: .06, m: DRUM_KEY[d.kind], vel: d.vel }))),
  ];
  return Uint8Array.from(parts.flat());
}

/* ---------- BRR: 슈퍼패미컴의 4비트 ADPCM. 16샘플마다 필터와 시프트를 고른다. ---------- */
const FILTERS = [[0, 0], [15 / 16, 0], [61 / 32, -15 / 16], [115 / 64, -13 / 16]];
function brr(x) {
  const y = new Float32Array(x.length), dec = new Float64Array(16), keep = new Float64Array(16);
  let p1 = 0, p2 = 0;
  for (let s = 0; s < x.length; s += 16) {
    let best = Infinity;
    for (const [a, b] of FILTERS) {
      let need = 0, q1 = p1, q2 = p2;
      for (let i = s; i < s + 16; i++) { const v = (x[i] || 0) * 32767; need = Math.max(need, Math.abs(v - a * q1 - b * q2)); q2 = q1; q1 = v; }
      const base = clamp(Math.ceil(Math.log2(Math.max(1, need) / 7)), 0, 12);
      for (let sh = base; sh <= Math.min(12, base + 1); sh++) {
        const step = 2 ** sh;
        let err = 0; q1 = p1; q2 = p2;
        for (let i = 0; i < 16; i++) {
          const v = (x[s + i] || 0) * 32767, pred = a * q1 + b * q2, d = clamp(pred + clamp(Math.round((v - pred) / step), -8, 7) * step, -32768, 32767);
          err += (v - d) ** 2; dec[i] = d; q2 = q1; q1 = d;
        }
        if (err < best) { best = err; keep.set(dec); }
      }
    }
    for (let i = 0; i < 16 && s + i < y.length; i++) y[s + i] = keep[i] / 32768;
    p1 = keep[15]; p2 = keep[14];
  }
  return y;
}

/* ---------- 가상악기 ----------
   amp(h, t): t초의 h번째 배음 세기. sec초의 어택 뒤 loop주기를 되풀이한다.
   env: [어택, 감쇠 시정수, 지속 수준, 릴리스] */
const INSTRUMENTS = {
  flute:   { amp: (h, t) => [0, 1, .32, .16, .05, .02][h] || 0, breath: .05, sec: .15, loop: 32, env: [.035, .4, .85, .09], vib: .22 },
  trumpet: { amp: (h, t) => Math.exp(-((h - 3) ** 2) / 22) * Math.min(1, .35 + t * 16 / h), sec: .14, loop: 1, env: [.018, .3, .8, .07], vib: .14 },
  oboe:    { amp: h => [0, .5, .75, 1, .6, .35, .2, .22, .12, .08][h] || 0, sec: .05, loop: 1, env: [.025, .4, .85, .07], vib: .18 },
  synth:   { amp: h => (h % 2 ? 1 : .15) / h, sec: .02, loop: 1, env: [.004, .25, .7, .05], vib: .16 },
  strings: { amp: h => 1 / h ** 1.15, sec: .1, loop: 128, chorus: 1, env: [.07, .6, .85, .2] },
  organ:   { amp: h => [0, 1, .8, .4, .6, 0, .25, 0, .35][h] || 0, sec: .02, loop: 128, chorus: 1, env: [.012, 1, .95, .06] },
  piano:   { amp: (h, t) => 1 / h ** 1.25 * Math.exp(-t * h * 1.6) * (h === 7 ? .3 : 1), knock: .12, sec: .35, loop: 1, env: [.002, .55, 0, .14] },
  harp:    { amp: (h, t) => 1 / h ** 1.6 * Math.exp(-t * h * 5) * (h === 2 ? 1.5 : 1), knock: .05, sec: .25, loop: 1, env: [.002, .42, 0, .25] },
  guitar:  { amp: (h, t) => Math.abs(Math.sin(h * .66)) / h ** .9 * Math.exp(-t * h * 2.6), knock: .1, sec: .3, loop: 1, env: [.002, .45, 0, .1] },
  slap:    { amp: (h, t) => 1 / h ** .75 * Math.exp(-t * (h - 1) * 5), knock: .2, sec: .25, loop: 1, env: [.002, .45, .12, .05] },
  finger:  { amp: (h, t) => 1 / h ** 1.5 * Math.exp(-t * (h - 1) * 2), knock: .04, sec: .2, loop: 1, env: [.006, .7, .3, .06] },
};
function makeNoise(seed) { return () => { seed ^= seed << 13; seed ^= seed >>> 17; seed ^= seed << 5; return (seed | 0) / 2147483648; }; }
const samples = new Map();
function sampleFor(name, m) {
  const root = clamp(Math.round(m / 6) * 6, 24, 102), key = name + root;
  let s = samples.get(key);
  if (s) return s;
  const I = INSTRUMENTS[name], noise = makeNoise(0x51f15e5 + root);
  let P = 128; // 한 주기의 샘플 수. 재생할 때 원래보다 빨라지지 않게 정해 앨리어싱을 막는다.
  while (P > 16 && hz(root + 3) * P > OUT) P /= 2;
  const rate = hz(root) * P, unit = Math.max(16, P), start = Math.ceil(I.sec * rate / unit) * unit, len = start + I.loop * P, x = new Float32Array(len);
  const top = Math.min(P / 2 - 1, Math.floor(10000 / hz(root)), 48), sines = I.chorus ? [-1, 0, 1] : [0];
  for (let h = 1; h <= Math.max(1, top); h++) sines.forEach((c, v) => {
    const w = 2 * Math.PI * h / P * (1 + c / I.loop), ph = v * 2.1 * h;
    let a = 0, da = 0;
    for (let i = 0; i < len; i++) {
      if (i % 32 === 0) { a = I.amp(h, Math.min(i, start) / rate); da = i < start ? (I.amp(h, Math.min(i + 32, start) / rate) - a) / 32 : 0; }
      x[i] += (a + da * (i % 32)) * Math.sin(w * i + ph);
    }
  });
  let peak = 0;
  for (const v of x) peak = Math.max(peak, Math.abs(v));
  let lp = 0;
  for (let i = 0; i < len; i++) {
    const t = i / rate;
    x[i] /= peak;
    lp += (noise() - lp) * .35;
    if (I.knock) x[i] += noise() * I.knock * Math.exp(-t / .006);
    if (I.breath && i < start) x[i] += lp * (I.breath + .25 * Math.exp(-t / .03));
    x[i] *= .8;
  }
  s = { data: brr(x), start, len, P };
  samples.set(key, s);
  return s;
}
// 슈퍼패미컴 DSP의 4점 가우시안 보간. 특유의 둥근 소리가 여기서 나온다.
const GAUSS = (() => {
  const g = new Float32Array(1024);
  for (let i = 0; i < 256; i++) { const f = i / 256, w = [f + 1, f, f - 1, f - 2].map(d => Math.exp(-d * d / .8)), s = w[0] + w[1] + w[2] + w[3]; for (let k = 0; k < 4; k++) g[i * 4 + k] = w[k] / s; }
  return g;
})();
function playNotes(notes, name, N) {
  const out = new Float32Array(N), I = INSTRUMENTS[name], [att, tau, sus, rel] = I.env;
  for (const n of notes) {
    const s = sampleFor(name, n.m), { data, start, len } = s, loop = len - start, begin = Math.round(n.t * OUT), body = Math.round(n.d * OUT), end = Math.min(N - begin, body + Math.ceil(rel * OUT));
    const inc = hz(n.m) * s.P / OUT, a = att * OUT, fall = Math.exp(-1 / (tau * OUT));
    let pos = 0, dec = 1;
    for (let i = 0; i < end; i++) {
      let e = sus + (1 - sus) * dec;
      dec *= fall;
      if (i < a) e *= i / a;
      if (i > body) e *= (1 - (i - body) / (rel * OUT)) ** 2;
      const k = pos | 0, g = ((pos - k) * 256 | 0) * 4, at = j => data[j >= len ? j - loop : j];
      out[begin + i] += (GAUSS[g] * (k ? data[k - 1] : 0) + GAUSS[g + 1] * data[k] + GAUSS[g + 2] * at(k + 1) + GAUSS[g + 3] * at(k + 2)) * e * n.vel;
      let d = inc;
      if (I.vib && i > 7000) { const t = i / OUT; d *= 1 + I.vib * .0578 * Math.min(1, (t - .22) / .3) * Math.sin(2 * Math.PI * 5.6 * t); }
      pos += d;
      while (pos >= len) pos -= loop;
    }
  }
  return out;
}
let kit = null;
function playDrums(hits, N) {
  if (!kit) {
    const RATE = 16000, noise = makeNoise(0x2f6e2b1);
    const make = (sec, fn) => { const x = new Float32Array(Math.floor(sec * RATE / 16) * 16); for (let i = 0; i < x.length; i++) x[i] = fn(i / RATE) * Math.min(1, (x.length - i) / 100); return brr(x); };
    let ph = 0, last = 0;
    kit = {
      kick: make(.26, t => { ph += (46 + 140 * Math.exp(-t / .022)) / RATE; return .8 * Math.sin(2 * Math.PI * ph) * Math.exp(-t / .09) + noise() * .2 * Math.exp(-t / .004); }),
      snare: make(.22, t => Math.sin(2 * Math.PI * (185 + 60 * Math.exp(-t / .01)) * t) * .45 * Math.exp(-t / .045) + noise() * .5 * Math.exp(-t / .06)),
      hat: make(.07, t => { const n = noise(), v = n - last; last = n; return v * .22 * Math.exp(-t / .016); }),
    };
  }
  const out = new Float32Array(N);
  for (const h of hits) { const y = kit[h.kind], b = Math.round(h.t * OUT); for (let i = 0; i < y.length * 2 - 2 && b + i < N; i++) { const k = i >> 1; out[b + i] += (i % 2 ? (y[k] + y[k + 1]) / 2 : y[k]) * h.vel; } }
  return out;
}
const LEVEL = { lead: .16, chord: .11, bass: .16, drums: .15 };
function render(score, part, instrument) {
  const N = Math.ceil(score.dur * OUT), y = part === 'drums' ? playDrums(score.drums, N) : playNotes(score[part], instrument, N);
  let s = 0, n = 0; // 울리는 구간의 평균 음량을 파트별 기준에 맞춘다
  for (const v of y) if (Math.abs(v) > .005) { s += v * v; n++; }
  if (n) { const g = LEVEL[part] / Math.sqrt(s / n); for (let i = 0; i < N; i++) y[i] *= g; }
  return y;
}

globalThis.Engine = { OUT, IN, SR, HOP, FPS, KEYS, KEY0, T, F, INSTRUMENTS, hz, separate, transcribe, monophonic, polyphonic, toMidi, brr, render };
