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

/* ---------- 노래 멜로디 (SwiftF0) ---------- */
const VR = 16000, VHOP = VR / 1000 * 16; // 16kHz, 16ms 간격
function resample(x) { // 22.05kHz → 16kHz, 창을 씌운 sinc
  const UP = 320, DOWN = 441, H = 24, cut = VR / SR * .96, y = new Float32Array(Math.floor(x.length * UP / DOWN)), taps = [];
  for (let p = 0; p < UP; p++) {
    const w = Float64Array.from({ length: 2 * H }, (_, i) => { const d = i - H + 1 - p / UP; return (d ? Math.sin(Math.PI * d * cut) / (Math.PI * d) : cut) * (.5 + .5 * Math.cos(Math.PI * d / (H + 1))); });
    taps.push(w);
  }
  for (let i = 0; i < y.length; i++) { const at = i * DOWN, k = Math.floor(at / UP), w = taps[at % UP]; let s = 0; for (let j = 0; j < 2 * H; j++) s += w[j] * (x[k - H + 1 + j] || 0); y[i] = s; }
  return y;
}
// 해상도가 다른 세 스펙트럼을 로그 주파수 128칸으로 모은다 (프레임 × 128 × 3)
function multiSpectra(audio, model) {
  const x = resample(audio), frames = Math.max(1, Math.floor(x.length / VHOP)), BINS = 128, spectra = new Float32Array(frames * BINS * 3);
  for (let c = 0; c < 3; c++) {
    const win = model[`window${c}`].data, n = win.length, fft = makeFFT(n), index = model[`bank${c}/index`].data, value = model[`bank${c}/value`].data, eps = model.eps.data[c];
    const re = new Float64Array(n), im = new Float64Array(n), mag = new Float64Array(n / 2 + 1), sum = new Float64Array(BINS);
    for (let t = 0; t < frames; t++) {
      const s = t * VHOP - n / 2;
      for (let i = 0; i < n; i++) { re[i] = (x[s + i] || 0) * win[i]; im[i] = 0; }
      fft(re, im);
      for (let k = 0; k <= n / 2; k++) mag[k] = Math.hypot(re[k], im[k]);
      sum.fill(0);
      for (let i = 0; i < index.length; i++) sum[index[i] % BINS] += mag[Math.floor(index[i] / BINS)] * value[i];
      for (let b = 0; b < BINS; b++) spectra[(t * BINS + b) * 3 + c] = Math.log(sum[b] + eps);
    }
  }
  return { spectra, frames };
}
// 음높이 곡선을 음표로: 조율을 맞추고, 비브라토와 미끄러짐에 흔들리지 않는 계단을 비터비로 찾는다
function singingNotes({ hz: f, conf }, env, ref) {
  const LO = 38, N = 49, SWITCH = 2, n = f.length, FR = VHOP / VR, midi = Float32Array.from(f, v => 69 + 12 * Math.log2(v / 440));
  const loud = t => env[Math.min(env.length - 1, Math.round(t * FR * FPS))], on = t => conf[t] >= .5 && loud(t) > ref * .1;
  let c = 0, s = 0;
  for (let t = 0; t < n; t++) if (on(t)) { c += conf[t] * Math.cos(2 * Math.PI * midi[t]); s += conf[t] * Math.sin(2 * Math.PI * midi[t]); }
  const tune = Math.atan2(s, c) / (2 * Math.PI), back = new Uint8Array(n * (N + 1));
  let cur = new Float32Array(N + 1), nx = new Float32Array(N + 1);
  for (let t = 0; t < n; t++) {
    let top = 0;
    const voiced = on(t);
    for (let q = 1; q <= N; q++) if (cur[q] > cur[top]) top = q;
    for (let q = 0; q <= N; q++) {
      const stay = cur[q] >= cur[top] - SWITCH, gain = q ? (voiced ? 1 - 1.2 * Math.min(1, (midi[t] - tune - LO - q + 1) ** 2) : 0) : (voiced ? 0 : .6);
      back[t * (N + 1) + q] = stay ? q : top;
      nx[q] = (stay ? cur[q] : cur[top] - SWITCH) + gain;
    }
    [cur, nx] = [nx, cur];
  }
  const path = new Uint8Array(n);
  let q = cur.indexOf(Math.max(...cur));
  for (let t = n - 1; t >= 0; t--) { path[t] = q; q = back[t * (N + 1) + q]; }
  const notes = [];
  for (let t = 0; t < n;) {
    if (!path[t]) { t++; continue; }
    let e = t + 1;
    // 같은 음이라도 소리가 잠깐 꺼졌다 다시 커지면 새 음으로 끊는다
    const again = k => k - t >= 6 && loud(k) > 2 * Math.min(loud(k - 1), loud(k - 2), loud(k - 3), loud(k - 4)) && loud(k) >= loud(k - 1);
    while (e < n && path[e] === path[t] && !again(e)) e++;
    if (e - t >= 4) notes.push({ t: t * FR, d: (e - t) * FR, m: LO + path[t] - 1, vel: loudness(env, ref, Math.floor(t * FR * FPS), Math.ceil(e * FR * FPS)) });
    t = e;
  }
  return notes;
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

// 한 번에 한 음만 내는 파트(베이스): 가장 그럴듯한 선율 하나를 비터비로 고른다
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
  // 확률표는 실제 소리보다 몇 프레임 먼저 차오른다. 음의 시작은 시작점 확률의 봉우리로, 없으면 세기가 다 오른 때로 잡는다.
  const attack = (t, e, p) => {
    const i = k => k * KEYS + off + p - 1, end = Math.min(e, t + 11);
    let best = -1, full = 0;
    for (let k = Math.max(0, t - 2); k < end; k++) { if (onsets[i(k)] > (best < 0 ? .25 : onsets[i(best)])) best = k; full = Math.max(full, frames[i(k)]); }
    if (best >= 0) return best;
    for (let k = t; k < end; k++) if (frames[i(k)] >= full * .8) return k;
    return t;
  };
  const notes = [];
  for (let t = 0; t < n;) {
    const p = path[t];
    if (!p) { t++; continue; }
    const on = k => k < n ? onsets[k * KEYS + off + p - 1] : 0;
    let e = t + 1;
    while (e < n && path[e] === p && !(e - t >= 7 && on(e) > .5 && on(e) >= on(e - 1) && on(e) > on(e + 1))) e++;
    const a = attack(t, e, p), last = notes[notes.length - 1];
    if (last && last.t + last.d > a / FPS) last.d = a / FPS - last.t;
    if (e - a >= 4) notes.push({ t: a / FPS, d: (e - a) / FPS, m: lo + p - 1, vel: loudness(env, ref, t, e) });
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
  const steady = p => Array.from({ length: Math.ceil(n / p) + 2 }, (_, i) => i * p / FPS);
  if (sd < 1e-4) return { bpm: 120, beats: steady(FPS / 2) };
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
  const raw = [];
  for (let i = end; i >= 0; i = from[i]) raw.push(i);
  raw.reverse();
  if (raw.length < 3) return { bpm: 60 * FPS / period, beats: steady(period) };
  const gaps = raw.slice(1).map((v, i) => v - raw[i]), med = percentile(gaps, .5), near = gaps.filter(g => Math.abs(g - med) <= med * .08);
  const gap = near.reduce((a, b) => a + b, 0) / near.length;
  // 앞뒤 4박에 직선을 맞춰 프레임 단위의 떨림을 없앤다
  const beats = raw.map((_, i) => {
    const lo = Math.max(0, i - 4), hi = Math.min(raw.length - 1, i + 4), c = (lo + hi) / 2;
    let sy = 0, sxy = 0, sxx = 0;
    for (let k = lo; k <= hi; k++) { sy += raw[k]; sxy += (k - c) * raw[k]; sxx += (k - c) ** 2; }
    return (sy / (hi - lo + 1) + sxy / sxx * (i - c)) / FPS;
  });
  while (beats[0] > 0) beats.unshift(beats[0] - gap / FPS);
  while (beats[beats.length - 1] <= n / FPS) beats.push(beats[beats.length - 1] + gap / FPS);
  return { bpm: 60 * FPS / gap, beats };
}
// 초 ↔ 박 위치 (박 사이는 직선으로 잇는다)
function toBeat(beats, t) { let a = 0, b = beats.length - 2; while (a < b) { const c = (a + b + 1) >> 1; if (beats[c] <= t) a = c; else b = c - 1; } return a + (t - beats[a]) / (beats[a + 1] - beats[a]); }
function toTime(beats, x) { const i = clamp(Math.floor(x), 0, beats.length - 2); return beats[i] + (x - i) * (beats[i + 1] - beats[i]); }

// 모든 파트를 같은 격자(16분음표, 셋잇단이 더 맞으면 셋잇단)에 놓아 악기끼리 박자를 맞춘다
function quantize(score) {
  const all = [...score.drums, ...score.drums, ...score.lead, ...score.chord, ...score.bass].map(n => toBeat(score.beats, n.t));
  const fit = div => { let c = 0, s = 0; for (const x of all) { c += Math.cos(2 * Math.PI * x * div); s += Math.sin(2 * Math.PI * x * div); } return { div, r: Math.hypot(c, s) / Math.max(1, all.length), shift: Math.atan2(s, c) / (2 * Math.PI) / div }; };
  let grid = fit(4);
  for (const div of [3, 6]) { const g = fit(div); if (g.r > grid.r + .1) grid = g; }
  const { div, shift } = grid, cell = t => Math.round((toBeat(score.beats, t) - shift) * div), time = c => Math.max(0, toTime(score.beats, c / div + shift));
  const snap = (notes, mono) => {
    const slots = new Map();
    for (const n of notes) {
      const a = cell(n.t), key = `${a}/${mono ? '' : n.m ?? n.kind}`, old = slots.get(key), b = n.d === undefined ? a : Math.max(a + 1, cell(n.t + n.d));
      if (!old || (n.d ?? n.vel) > (old.n.d ?? old.n.vel)) slots.set(key, { n, a, b }); // 같은 칸에 겹치면 더 긴(드럼은 더 센) 쪽만
    }
    const list = [...slots.values()].sort((p, q) => p.a - q.a), next = new Map();
    for (let i = list.length - 1; i >= 0; i--) { const o = list[i], k = mono ? 0 : o.n.m; if (next.has(k)) o.b = Math.min(o.b, next.get(k)); next.set(k, o.a); }
    return list.map(({ n, a, b }) => { const t = time(a); return n.d === undefined ? { ...n, t } : { ...n, t, d: Math.min(score.dur, time(b)) - t }; }).filter(n => n.t < score.dur && (n.d === undefined || n.d > .02));
  };
  // 박 위치를 격자에 맞춰 옮겨 두면 MIDI에서도 음표가 마디선에 놓인다
  const gap = score.beats[1] - score.beats[0], beats = [score.beats[0] - gap, ...score.beats].map((_, i, a) => toTime(a, i + shift));
  if (beats[1] <= 0) beats.shift();
  return { ...score, beats, lead: snap(score.lead, true), chord: snap(score.chord), bass: snap(score.bass, true), drums: snap(score.drums) };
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
async function transcribe(stems, { pitch, melody }, progress = () => {}) {
  const n = Math.floor(stems.vocals.length / HOP) + 1, mix = new Float32Array(stems.vocals.length), env = {}, ref = {};
  for (const k in stems) { env[k] = envelope(stems[k]); ref[k] = percentile(env[k], .95); for (let i = 0; i < mix.length; i++) mix[i] += stems[k][i]; }
  const total = percentile(envelope(mix), .95);
  if (total < 2e-4) throw new Error('SILENT');
  const active = k => ref[k] > total * .08; // 새어 들어온 소리뿐인 파트는 비워 둔다
  const run = async (k, from, make) => { if (!active(k)) return []; const P = await pitch(stems[k], p => progress(from + p * .33)); gate(P, env[k], ref[k]); return make(P); };
  let lead = active('vocals') ? singingNotes(await melody(stems.vocals, p => progress(p * .33)), env.vocals, ref.vocals) : [];
  const bass = await run('bass', .33, P => monophonic(P, n, 26, 60, env.bass, ref.bass));
  const hasVoice = lead.reduce((s, x) => s + x.d, 0) > 3;
  let chord = await run('other', .66, P => polyphonic(P, n, 40, 96, env.other, ref.other, hasVoice ? 4 : 5));
  if (!hasVoice) { const s = skyline(chord); lead = s.lead; chord = s.rest; }
  return { dur: mix.length / SR, ...findTempo(fluxes(active('drums') ? stems.drums : mix)), hasVoice, lead, chord, bass, drums: active('drums') ? findDrums(fluxes(stems.drums)) : [] };
}

/* ---------- 빠르기 바꾸기 ----------
   박마다 간격을 목표 빠르기로 고르게 편다. 반박·두 배로 세는 편이 원곡에 가까우면 그렇게 센다(70BPM → 140으로 보고 125로). */
function retempo(score, target) {
  if (!target) return score;
  const far = m => Math.abs(Math.log(target / (score.bpm * m))), mult = [1, 2, .5].reduce((a, b) => far(b) < far(a) ? b : a);
  let from = score.beats;
  if (mult === 2) from = from.flatMap((b, i) => i + 1 < from.length ? [b, (b + from[i + 1]) / 2] : [b]);
  if (mult === .5) { from = from.filter((_, i) => i % 2 === 0); from.push(2 * from[from.length - 1] - from[from.length - 2]); }
  const gap = 60 / target, zero = toBeat(from, 0), beats = from.map((_, i) => (i - zero) * gap), move = t => (toBeat(from, t) - zero) * gap;
  const shift = notes => notes.map(n => { const t = move(n.t); return n.d === undefined ? { ...n, t } : { ...n, t, d: move(n.t + n.d) - t }; });
  return { ...score, bpm: target, beats, from, dur: move(score.dur), lead: shift(score.lead), chord: shift(score.chord), bass: shift(score.bass), drums: shift(score.drums) };
}
// 목소리를 같은 시간표로 늘이거나 줄인다. 음높이는 그대로 두는 WSOLA: 이어 붙일 때 파형이 가장 잘 맞는 자리를 찾는다.
function stretch(x, score) {
  if (!score.from) return x;
  const W = 1024, H = W / 2, R = 300, win = hann(W), y = new Float32Array(Math.ceil(score.dur * SR));
  let next = 0;
  for (let o = -H; o < y.length; o += H) {
    const want = Math.round(toTime(score.from, toBeat(score.beats, Math.max(0, (o + H) / SR))) * SR) - H;
    let best = want, top = -Infinity;
    if (o > -H) for (let c = want - R; c <= want + R; c += 4) { let s = 0; for (let i = 0; i < H; i += 4) s += (x[c + i] || 0) * (x[next + i] || 0); if (s > top) { top = s; best = c; } }
    if (top === 0) best = want;
    for (let i = Math.max(0, -o); i < W && o + i < y.length; i++) y[o + i] += (x[best + i] || 0) * win[i];
    next = best + H;
  }
  return y;
}

/* ---------- 악보 다듬기 ----------
   tidy: 채보가 잘게 끊어 놓은 음을 잇고 베이스의 빈 곳을 채운다. octave: 멜로디를 옮길 옥타브 수, 'auto'면 반주 위로 올라오게 고른다. */
function joinNotes(notes, gap, isPiece) {
  const out = [], last = new Map();
  for (const n of notes) {
    const p = last.get(n.m), hole = p ? n.t - p.t - p.d : Infinity;
    // 이어진 음보다 또렷이 세게 치면 진짜로 다시 친 음이다
    if (p && hole < gap && n.vel <= p.vel * 1.12 && isPiece(p, n)) { p.d = Math.max(p.d, n.t + n.d - p.t); continue; }
    const c = { ...n };
    out.push(c); last.set(n.m, c);
  }
  return out;
}
function fillBass(bass, chord, beats) {
  const out = [], beatAt = t => toBeat(beats, t);
  bass.forEach((n, i) => {
    const c = { ...n }, next = bass[i + 1];
    out.push(c);
    if (!next) return;
    const from = beatAt(n.t + n.d), hole = beatAt(next.t) - from;
    if (hole <= .02) return;
    if (hole <= .5) { c.d = next.t - n.t; return; } // 짧은 틈은 앞 음을 늘인다
    if (hole > 8) return; // 원곡이 일부러 비운 긴 구간은 둔다
    for (let b = Math.ceil(from - .13); b < beatAt(next.t) - .13; b++) {
      const t = Math.max(n.t + n.d, toTime(beats, b)), d = Math.min(next.t, toTime(beats, b + 1)) - t, on = chord.filter(o => o.t < t + d * .6 && o.t + o.d > t + d * .4);
      if (d < .08 || !on.length) continue; // 화음도 쉬면 함께 쉰다
      const low = on.reduce((a, o) => o.m < a.m ? o : a), pc = on.some(o => o.m % 12 === n.m % 12) ? n.m % 12 : low.m % 12;
      const m = [24, 36, 48].map(o => o + pc).reduce((a, x) => Math.abs(x - n.m) < Math.abs(a - n.m) ? x : a);
      out.push({ t, d: d * .95, m, vel: n.vel * .85 });
    }
  });
  return out;
}
function autoOctave(lead) {
  const total = lead.reduce((s, n) => s + n.d, 0);
  if (!total) return 0;
  let sum = 0;
  const mid = [...lead].sort((a, b) => a.m - b.m).find(n => (sum += n.d) >= total / 2).m;
  return clamp(Math.ceil((67 - mid) / 12), 0, 2);
}
function polish(score, { tidy, octave = 0 }) {
  let { lead, chord, bass, beats } = score;
  if (tidy) {
    const beat = 60 / score.bpm;
    chord = joinNotes(chord, .07, (a, b) => Math.min(a.d, b.d) < beat * .55);
    lead = joinNotes(lead, .03, (a, b) => Math.min(a.d, b.d) < .11); // 음절보다 짧은 조각만 잇는다
    bass = fillBass(joinNotes(bass, .07, (a, b) => Math.min(a.d, b.d) < beat * .3), chord, beats);
  }
  const up = 12 * (octave === 'auto' ? autoOctave(lead) : octave);
  if (up) lead = lead.map(n => ({ ...n, m: clamp(n.m + up, 36, 100) }));
  return { ...score, lead, chord, bass };
}

/* ---------- 하우스 편곡 ----------
   beat: 원곡 드럼 대신 4박 킥 비트를 깐다. chop: 길게 이어지는 화음을 16분음표 단위로 썰어 다시 친다.
   bright: 화음을 분산화음으로 풀어 얹고, 비트를 브레이크비트로 깔고, 마지막에는 멜로디를 옥타브로 겹친다.
   build: 처음과 후반에 드럼과 베이스를 비웠다가 스네어 롤로 몰아 터뜨린다. */
function arrange(score, { beat, chop, bright, build }) {
  if (!beat && !chop && !bright && !build) return score;
  const { beats, dur } = score, count = beats.length - 1, at = x => toTime(beats, x);
  // 마디의 첫 박: 스네어는 2·4박에, 베이스와 화음은 1박에 몰린다고 보고 네 후보 중 고른다
  const vote = [0, 0, 0, 0], tally = (notes, w, shift) => { for (const n of notes) { const x = toBeat(beats, n.t), b = Math.round(x); if (Math.abs(x - b) < .13) for (const k of shift) vote[((b - k) % 4 + 4) % 4] += w * (n.d ? Math.min(1, n.d) : 1); } };
  tally(score.drums.filter(d => d.kind === 'snare'), 1.5, [1, 3]); tally(score.bass, 1, [0]); tally(score.chord, .5, [0]);
  const first = vote.indexOf(Math.max(...vote)), pos = b => ((b - first) % 4 + 4) % 4, barOf = b => Math.floor((b - first) / 4);
  const out = { ...score };
  // 네 마디 단위로 잔잔한 구간을 정한다. 열여섯 마디가 안 되는 곡은 나눌 자리가 없어 그대로 둔다.
  const bars = Math.floor((toBeat(beats, dur) - first) / 4), rest = Math.max(4, 4 * Math.round(bars / 40)), split = build && bars >= 16;
  const breakAt = Math.max(rest + 4, 4 * Math.round(bars * .6 / 4));
  const calm = bar => split && (bar < rest || (bar >= breakAt && bar < breakAt + rest)), last = bar => split && (bar === rest - 1 || bar === breakAt + rest - 1);
  const barAt = t => barOf(Math.floor(toBeat(beats, t) + .02));
  if (bright) {
    const arp = [], WALK = [0, 1, 2, 3, 2, 1, 2, 3];
    for (let b = 0; b < count; b++) for (let c = 0; c < 4; c++) {
      const t = at(b + c / 4), d = (at(b + (c + 1) / 4) - t) * .9, mid = t + d / 2;
      if (t < 0 || t >= dur - .05) continue;
      const tones = new Set();
      for (const n of score.chord) { if (n.t > mid) break; if (n.t + n.d > mid) tones.add(72 + n.m % 12); }
      if (!tones.size) continue;
      const up = [...tones].sort((x, y) => x - y), i = WALK[(pos(b) * 4 + c) % 8];
      arp.push({ t, d: Math.min(d, dur - t), m: up[i % up.length] + 12 * Math.min(1, Math.floor(i / up.length)), vel: c === 0 ? 1 : .72 });
    }
    out.arp = arp;
    const from = split ? breakAt + rest : Infinity;
    out.lead = score.lead.flatMap(n => barAt(n.t) >= from && n.m <= 84 ? [n, { ...n, m: n.m + 12, vel: n.vel * .5 }] : [n]);
  }
  if (chop) {
    const PATTERNS = [[0, 3, 6, 8, 11, 14], [0, 3, 6, 10, 12, 14], [0, 3, 6, 8, 11, 14], [0, 3, 6, 8, 10, 12, 13, 14, 15]], stabs = [];
    for (let b = 0; b < count; b++) for (let c = 0; c < 4; c++) {
      const step = pos(b) * 4 + c, pat = PATTERNS[((barOf(b) % 4) + 4) % 4], i = pat.indexOf(step);
      if (i < 0) continue;
      const t = Math.max(0, at(b + c / 4)), len = Math.min(2, (pat[i + 1] ?? 16) - step), d = (at(b + (c + len) / 4) - t) * .8, mid = t + d * .4;
      if (t >= dur - .05 || d < .03) continue;
      for (const n of score.chord) { if (n.t > mid) break; if (n.t + n.d > mid) stabs.push({ t, d: Math.min(d, dur - t), m: n.m, vel: n.vel * (i ? .85 : 1) }); }
    }
    out.chord = stabs;
  }
  if (beat) {
    const drums = [], sounding = new Uint8Array(count), hit = (x, kind, vel) => { const t = at(x); if (t > -.06 && t < dur - .05) drums.push({ t: Math.max(0, t), kind, vel }); };
    for (const n of [...score.lead, ...score.chord, ...score.bass, ...score.drums]) for (let b = Math.max(0, Math.floor(toBeat(beats, n.t))); b < count && beats[b] < n.t + (n.d || .01); b++) sounding[b] = 1;
    for (let b = 0; b < count; b++) {
      if (!sounding[b] && !sounding[b - 1] && !sounding[b + 1]) continue; // 원곡이 쉬는 곳은 함께 쉰다
      if (bright) { // 브레이크비트: 1·3박 언저리의 킥, 2·4박 스네어, 사이를 메우는 여린 스네어
        const p = pos(b), odd = barOf(b) & 1, fill = ((barOf(b) % 4) + 4) % 4 === 3 && p === 3;
        for (const [step, vel] of odd ? [[0, 1], [3, .8], [10, 1], [13, .7]] : [[0, 1], [6, .8], [10, 1]]) if (step >> 2 === p) hit(b + step % 4 / 4, 'kick', vel);
        if (p % 2) { hit(b, 'snare', 1); hit(b, 'clap', .6); }
        for (const step of [7, 9]) if (step >> 2 === p) hit(b + step % 4 / 4, 'snare', .28);
        for (let c = 0; c < 4; c++) { if (fill && c > 1) hit(b + c / 4, 'snare', .5 + c * .12); hit(b + c / 4, c === 2 ? 'open' : 'hat', c === 2 ? .7 : c ? .4 : .7); }
        continue;
      }
      const p = pos(b), fill = ((barOf(b) % 8) + 8) % 8 === 7 && p === 3;
      hit(b, 'kick', 1);
      if (p % 2) hit(b, 'clap', 1);
      for (let c = 0; c < 4; c++) { if (fill) hit(b + c / 4, 'snare', .55 + c * .15); else if (c === 2) hit(b + .5, 'open', .9); else hit(b + c / 4, 'hat', c ? .55 : .4); }
    }
    out.drums = drums;
  }
  if (split) {
    out.bass = out.bass.filter(n => !calm(barAt(n.t)));
    out.drums = out.drums.filter(n => !calm(barAt(n.t)));
    for (let b = 0; b < count; b++) if (last(barOf(b))) for (let c = 0; c < (pos(b) < 2 ? 2 : 4); c++) {
      const step = pos(b) < 2 ? 2 : 1, t = at(b + c * step / 4);
      if (t >= 0) out.drums.push({ t, kind: 'snare', vel: .25 + .7 * (pos(b) * 4 + c * step) / 16 });
    }
    out.drums.sort((x, y) => x.t - y.t);
  }
  return out;
}

// 반주를 고음·중음·저음으로 나눈다. 곡마다 음역이 달라 울린 시간의 1/3, 2/3 지점에서 자르되 상식적인 범위를 벗어나지 않는다.
function splitChord(score) {
  const all = [...score.chord].sort((a, b) => a.m - b.m), total = all.reduce((s, n) => s + n.d, 0);
  const cut = (part, lo, hi) => { let sum = 0; const n = all.find(x => (sum += x.d) >= total * part); return clamp(n ? n.m : lo, lo, hi); };
  const a = cut(1 / 3, 52, 58), b = Math.max(a + 5, cut(2 / 3, 62, 69));
  return { ...score, high: score.chord.filter(n => n.m >= b), chord: score.chord.filter(n => n.m >= a && n.m < b), low: score.chord.filter(n => n.m < a) };
}

/* ---------- MIDI 파일 ---------- */
const PROGRAM = { flute: 73, trumpet: 56, oboe: 68, synth: 80, strings: 48, piano: 0, harp: 46, organ: 19, guitar: 24, slap: 36, finger: 33,
  nes50: 80, nes25: 80, nes12: 80, nestri: 38,
  hpiano: 1, horgan: 17, saw: 81, pluck: 84, pulse: 80, anthem: 81, glow: 90, bell: 98, fmbass: 38, organbass: 39 };
const DRUM_KEY = { kick: 36, snare: 38, clap: 39, hat: 42, open: 46 };
function toMidi(score, inst) {
  const PPQ = 480, tick = s => Math.max(0, Math.round(toBeat(score.beats, s) * PPQ)), be = (v, n) => Array.from({ length: n }, (_, i) => (v >>> (8 * (n - 1 - i))) & 255);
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
  // 박마다 빠르기를 적어 악보의 마디선과 실제 연주 시각을 함께 맞춘다
  const tempo = score.beats.slice(1).flatMap((b, i) => { const m = meta(81, be(Math.round((b - score.beats[i]) * 1e6), 3)); return i ? [...vlq(PPQ), ...m.slice(1)] : m; });
  const extra = [['high', 'High chords', 4], ['low', 'Low chords', 5], ['arp', 'Arpeggio', 3]].filter(([k]) => score[k]).map(([k, name, ch]) => track(name, ch, PROGRAM[inst[k]], score[k]));
  const parts = [
    chunk('MThd', [...be(1, 2), ...be(5 + extra.length, 2), ...be(PPQ, 2)]),
    chunk('MTrk', [...meta(88, [4, 2, 24, 8]), ...tempo, ...meta(47, [])]),
    track('Melody', 0, PROGRAM[inst.lead], score.lead), track('Chords', 1, PROGRAM[inst.chord], score.chord), track('Bass', 2, PROGRAM[inst.bass], score.bass),
    ...extra,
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

  // 레트로 하우스: 90년대 하우스의 건반·오르간과 톱니파 스탭을 합성으로 흉내 낸 소리. clean은 BRR 없이 밝게 재생한다.
  hpiano:    { clean: 1, amp: (h, t) => 1 / h ** .85 * Math.exp(-t * h * .9) * (h % 5 === 0 ? .4 : 1), knock: .16, sec: .45, loop: 128, chorus: .22, env: [.002, .5, 0, .09] },
  horgan:    { clean: 1, amp: (h, t) => ([0, 1, .55, .7, .12, 0, .3, 0, .22][h] || 0) * (h > 2 ? .35 + .65 * Math.exp(-t * 14) : 1), knock: .1, sec: .3, loop: 1, env: [.002, .2, .4, .05] },
  saw:       { clean: 1, amp: (h, t) => 1 / h / (1 + (h / (14 + 40 * Math.exp(-t * 6))) ** 4), sec: .4, loop: 128, chorus: .7, env: [.003, .35, .5, .08] },
  pluck:     { clean: 1, amp: (h, t) => (h % 2 ? 1 : .4) / h / (1 + (h / (6 + 34 * Math.exp(-t * 14))) ** 4), sec: .25, loop: 1, env: [.002, .2, 0, .12] },
  anthem:    { clean: 1, amp: (h, t) => (h % 2 ? 1 : .8) / h / (1 + (h / (20 + 30 * Math.exp(-t * 5))) ** 4), sec: .4, loop: 128, chorus: .55, env: [.004, .5, .75, .14], vib: .1 },
  glow:      { clean: 1, amp: h => 1 / h ** 1.1 / (1 + (h / 16) ** 4), sec: .1, loop: 128, chorus: .9, env: [.03, .8, .85, .25] },
  pulse:     { clean: 1, amp: h => Math.abs(Math.sin(Math.PI * h * .25)) / h * Math.exp(-h / 30), sec: .02, loop: 1, env: [.003, .22, .55, .06], vib: .12 },
  bell:      { clean: 1, amp: (h, t) => ({ 1: 1, 3: .12, 4: .55 * Math.exp(-t * 5), 7: .35 * Math.exp(-t * 10), 11: .18 * Math.exp(-t * 18) }[h] || 0), sec: .3, loop: 1, env: [.002, .4, 0, .3] },
  fmbass:    { clean: 1, amp: (h, t) => (h === 1 ? 1 : (h % 2 ? .75 : .95) * Math.exp(-(h - 2) / (1.2 + 7 * Math.exp(-t * 13)))), knock: .06, sec: .3, loop: 1, env: [.002, .3, .4, .04] },
  organbass: { clean: 1, amp: (h, t) => ([0, 1, .7, .35, .1, 0, .12][h] || 0) * (h > 2 ? .2 + .8 * Math.exp(-t * 18) : 1), knock: .12, sec: .25, loop: 1, env: [.002, .22, .3, .04] },

  // 8비트 게임기: 사각파 세 가지와 16단계로 깎인 삼각파
  nes50:  { clean: 1, amp: h => h % 2 / h, sec: .02, loop: 1, env: [.002, .5, .7, .03], vib: .16 },
  nes25:  { clean: 1, amp: h => Math.sin(Math.PI * h * .25) / h, sec: .02, loop: 1, env: [.002, .4, .6, .03], vib: .12 },
  nes12:  { clean: 1, amp: h => Math.sin(Math.PI * h * .125) / h, sec: .02, loop: 1, env: [.002, .3, .5, .03], vib: .12 },
  nestri: { clean: 1, steps: 7.5, amp: h => h % 2 ? (h % 4 === 1 ? 1 : -1) / h ** 2 : 0, sec: .02, loop: 1, env: [.002, 1, 1, .015] },
};
function makeNoise(seed) { return () => { seed ^= seed << 13; seed ^= seed >>> 17; seed ^= seed << 5; return (seed | 0) / 2147483648; }; }
const samples = new Map();
function sampleFor(name, m) {
  const root = clamp(Math.round(m / 6) * 6, 24, 102), key = name + root;
  let s = samples.get(key);
  if (s) return s;
  const I = INSTRUMENTS[name], noise = makeNoise(0x51f15e5 + root);
  const limit = I.clean ? OUT * 2 : OUT;
  let P = I.clean ? 256 : 128; // 한 주기의 샘플 수. 재생할 때 원래보다 빨라지지 않게 정해 앨리어싱을 막는다.
  while (P > 16 && hz(root + 3) * P > limit) P /= 2;
  const rate = hz(root) * P, unit = Math.max(16, P), start = Math.ceil(I.sec * rate / unit) * unit, len = start + I.loop * P, x = new Float32Array(len);
  const top = Math.min(P / 2 - 1, Math.floor((I.clean ? 13000 : 10000) / hz(root)), I.clean ? 100 : 48), sines = I.chorus ? [-1, 0, 1] : [0];
  for (let h = 1; h <= Math.max(1, top); h++) sines.forEach(c => {
    const w = 2 * Math.PI * h / P * (1 + c / I.loop), spread = h * 2.4, ph = c < 0 ? spread : c > 0 ? Math.PI - spread : 0; // 좌우 위상의 합을 π로 두면 겹쳐도 음량이 출렁이지 않는다
    let a = 0, da = 0;
    for (let i = 0; i < len; i++) {
      if (i % 32 === 0) { a = I.amp(h, Math.min(i, start) / rate); da = i < start ? (I.amp(h, Math.min(i + 32, start) / rate) - a) / 32 : 0; }
      x[i] += (c ? .5 * I.chorus : 1) * (a + da * (i % 32)) * Math.sin(w * i + ph);
    }
  });
  let peak = 0;
  for (const v of x) peak = Math.max(peak, Math.abs(v));
  let lp = 0;
  for (let i = 0; i < len; i++) {
    const t = i / rate;
    x[i] /= peak;
    if (I.steps) x[i] = (Math.floor(x[i] * I.steps * .999) + .5) / I.steps;
    lp += (noise() - lp) * .35;
    if (I.knock) x[i] += noise() * I.knock * Math.exp(-t / .006);
    if (I.breath && i < start) x[i] += lp * (I.breath + .25 * Math.exp(-t / .03));
    x[i] *= .8;
  }
  s = { data: I.clean ? x : brr(x), start, len, P };
  samples.set(key, s);
  return s;
}
// 슈퍼패미컴 DSP의 4점 가우시안 보간. 특유의 둥근 소리가 여기서 나온다.
const GAUSS = (() => {
  const g = new Float32Array(1024);
  for (let i = 0; i < 256; i++) { const f = i / 256, w = [f + 1, f, f - 1, f - 2].map(d => Math.exp(-d * d / .8)), s = w[0] + w[1] + w[2] + w[3]; for (let k = 0; k < 4; k++) g[i * 4 + k] = w[k] / s; }
  return g;
})();
// 소리가 다 차오르기까지 걸리는 시간. 그만큼 먼저 울려야 현악과 피아노가 같은 박에 들린다.
const delays = new Map();
function attackDelay(name) {
  if (!delays.has(name)) {
    delays.set(name, 0);
    const y = playNotes([{ t: 0, d: .5, m: 60, vel: 1 }], name, OUT / 2), env = [];
    for (let i = 0; i < y.length; i += 32) { let m = 0; for (let k = i; k < Math.min(y.length, i + 200); k++) m = Math.max(m, Math.abs(y[k])); env.push(m); }
    const early = Math.max(...env.slice(0, 200)); // 0.2초 안의 최고치 기준
    delays.set(name, Math.max(0, env.findIndex(v => v > early * .6) + 3) / 1000);
  }
  return delays.get(name);
}
function playNotes(notes, name, N) {
  const early = attackDelay(name);
  const out = new Float32Array(N), I = INSTRUMENTS[name], [att, tau, sus, rel] = I.env;
  for (const n of notes) {
    const s = sampleFor(name, n.m), { data, start, len } = s, loop = len - start, begin = Math.max(0, Math.round((n.t - early) * OUT)), body = Math.round(n.d * OUT), end = Math.min(N - begin, body + Math.ceil(rel * OUT));
    const inc = hz(n.m) * s.P / OUT, a = att * OUT, fall = Math.exp(-1 / (tau * OUT));
    let pos = 0, dec = 1;
    for (let i = 0; i < end; i++) {
      let e = sus + (1 - sus) * dec;
      dec *= fall;
      if (i < a) e *= i / a;
      if (i > body) e *= (1 - (i - body) / (rel * OUT)) ** 2;
      const k = pos | 0, g = ((pos - k) * 256 | 0) * 4, at = j => data[j >= len ? j - loop : j];
      const y0 = k ? data[k - 1] : 0, y1 = data[k], y2 = at(k + 1), y3 = at(k + 2);
      let v;
      if (I.clean) { const f = pos - k, c = (y2 - y0) / 2, q = y0 - 2.5 * y1 + 2 * y2 - .5 * y3, r = (y3 - y0) / 2 + 1.5 * (y1 - y2); v = ((r * f + q) * f + c) * f + y1; } // 에르미트 보간
      else v = GAUSS[g] * y0 + GAUSS[g + 1] * y1 + GAUSS[g + 2] * y2 + GAUSS[g + 3] * y3;
      out[begin + i] += v * e * n.vel;
      let d = inc;
      if (I.vib && i > 7000) { const t = i / OUT; d *= 1 + I.vib * .0578 * Math.min(1, (t - .22) / .3) * Math.sin(2 * Math.PI * 5.6 * t); }
      pos += d;
      while (pos >= len) pos -= loop;
    }
  }
  return out;
}
const kits = {};
function sfcKit() {
  const RATE = 16000, noise = makeNoise(0x2f6e2b1);
  const make = (sec, fn) => { const x = new Float32Array(Math.floor(sec * RATE / 16) * 16); for (let i = 0; i < x.length; i++) x[i] = fn(i / RATE) * Math.min(1, (x.length - i) / 100); const c = brr(x); return Float32Array.from({ length: c.length * 2 - 2 }, (_, i) => i % 2 ? (c[i >> 1] + c[(i >> 1) + 1]) / 2 : c[i >> 1]); };
  let ph = 0, last = 0;
  const kit = {
    kick: make(.26, t => { ph += (46 + 140 * Math.exp(-t / .022)) / RATE; return .8 * Math.sin(2 * Math.PI * ph) * Math.exp(-t / .09) + noise() * .2 * Math.exp(-t / .004); }),
    snare: make(.22, t => Math.sin(2 * Math.PI * (185 + 60 * Math.exp(-t / .01)) * t) * .45 * Math.exp(-t / .045) + noise() * .5 * Math.exp(-t / .06)),
    hat: make(.07, t => { const n = noise(), v = n - last; last = n; return v * .22 * Math.exp(-t / .016); }),
    open: make(.2, t => { const n = noise(), v = n - last; last = n; return v * .2 * Math.exp(-t / .07); }),
  };
  kit.clap = kit.snare;
  return kit;
}
// 하우스 드럼. 모두 합성이며 기종 이름은 소리의 성격을 가리킨다.
function houseKit(type) {
  const noise = makeNoise(0x3c6ef35), sin = x => Math.sin(2 * Math.PI * x);
  const make = (sec, fn) => { const x = new Float32Array(Math.floor(sec * OUT)); for (let i = 0; i < x.length; i++) x[i] = fn(i / OUT) * Math.min(1, (x.length - i) / 200); return x; };
  const band = (f, q) => { let lo = 0, bp = 0; const c = 2 * Math.sin(Math.PI * f / OUT); return x => { lo += c * bp; const hi = x - lo - q * bp; bp += c * hi; return [bp, hi]; }; };
  // [끝 높이, 휘는 폭, 휘는 시간, 때리는 폭, 울림, 찌그러짐, 딱 소리]
  const kick = (sec, [f, bend, tb, snap, ring, drive, click]) => { let ph = 0; return make(sec, t => { ph += (f + bend * Math.exp(-t / tb) + snap * Math.exp(-t / .009)) / OUT; return .85 * Math.tanh(drive * sin(ph) * Math.exp(-t / ring)) + noise() * click * Math.exp(-t / .002); }); };
  const clap = (f, q, ring, gain) => { const flt = band(f, q); return make(ring * 4, t => { const burst = [0, .011, .022].reduce((a, o) => a + (t >= o ? Math.exp(-(t - o) / .004) : 0), 0) + (t >= .03 ? .8 * Math.exp(-(t - .03) / ring) : 0); return flt(noise() * burst)[0] * gain; }); };
  const snare = (f, tone, body, hiss, ring, cut) => { const flt = band(cut, .9); return make(ring * 3.4, t => sin((f + 90 * Math.exp(-t / .012)) * t) * tone * Math.exp(-t / body) + flt(noise())[1] * hiss * Math.exp(-t / ring)); };
  const cymbal = (partials, metal, cut) => { const phase = partials.map(() => 0), flt = band(cut, .8); return () => { let v = 0; partials.forEach((p, i) => { phase[i] = (phase[i] + p / OUT) % 1; v += phase[i] < .5 ? metal : -metal; }); return flt(v + noise() * (.55 - metal))[1]; }; };
  const hats = (c, closed, open, gain) => ({ hat: make(.06, t => c() * gain * Math.exp(-t / closed)), open: make(open * 3.2, t => c() * gain * .77 * Math.exp(-t / open)) });
  const crush = (kit, hold, steps) => { for (const k in kit) kit[k] = kit[k].map((v, i, a) => Math.round(a[i - i % hold] * steps) / steps); return kit; };
  const METAL = [2050, 3070, 4140, 5410, 6350, 8210];
  switch (type) {
    case 'k808': return { kick: kick(.75, [46, 14, .06, 90, .3, 1.5, .08]), clap: clap(1050, .5, .1, .8), snare: snare(175, .55, .07, .2, .05, 2600), ...hats(cymbal([1640, 2470, 3260, 4100, 5230, 6170], .09, 6200), .018, .13, .2) };
    case 'k707': return crush({ kick: kick(.2, [62, 70, .02, 120, .075, 1.8, .4]), clap: clap(1500, .7, .05, .85), snare: snare(215, .6, .045, .32, .055, 1800), ...hats(cymbal(METAL, .05, 5600), .016, .09, .26) }, 2, 48);
    case 'lofi': return crush({ kick: kick(.26, [56, 48, .035, 60, .1, 2.2, .5]), clap: clap(900, .8, .06, .9), snare: snare(195, .7, .07, .4, .08, 1100), ...hats(cymbal(METAL, .02, 3600), .02, .11, .24) }, 3, 20);
    case 'hard': return { kick: kick(.42, [47, 85, .05, 260, .2, 7, .5]), clap: clap(1700, .45, .09, .8), snare: snare(210, .5, .06, .45, .09, 1900), ...hats(cymbal(METAL, .13, 6000), .015, .1, .24) };
    default: return { kick: kick(.36, [49, 60, .045, 210, .16, 2.4, .25]), clap: clap(1250, .55, .07, .75), snare: snare(190, .5, .05, .3, .06, 2200), ...hats(cymbal(METAL, .1, 5000), .013, .075, .26) };
  }
}
// 8비트 드럼: 15비트 시프트 레지스터 잡음과 뚝 떨어지는 삼각파
function nesKit() {
  const noise = rate => { let r = 1, acc = 0, v = 1; return () => { acc += rate / OUT; while (acc >= 1) { acc--; r = (r >> 1) | (((r ^ (r >> 1)) & 1) << 14); v = r & 1 ? 1 : -1; } return v; }; };
  const make = (sec, fn) => Float32Array.from({ length: Math.floor(sec * OUT) }, (_, i) => fn(i / OUT));
  const step = v => Math.ceil(v * 15) / 15 * (v > .03); // 음량도 16단계
  const hit = (sec, rate, ring, gain) => { const n = noise(rate); return make(sec, t => n() * gain * step(Math.exp(-t / ring))); };
  let ph = 0;
  const tick = noise(9000), kick = make(.16, t => { ph = (ph + (48 + 190 * Math.exp(-t / .025)) / OUT) % 1; return .95 * Math.round((4 * Math.abs(ph - .5) - 1) * 7.5) / 7.5 * Math.min(1, (.16 - t) / .03) + tick() * .25 * step(Math.exp(-t / .006)); });
  const snare = hit(.2, 11000, .05, .5);
  return { kick, snare, clap: snare, hat: hit(.05, 30000, .012, .22), open: hit(.2, 30000, .06, .2) };
}
const KITS = ['nes', 'sfc', 'k909', 'k808', 'k707', 'lofi', 'hard'];
function playDrums(hits, name, N) {
  const kit = kits[name] ||= name === 'sfc' ? sfcKit() : name === 'nes' ? nesKit() : houseKit(name), out = new Float32Array(N);
  for (const h of hits) { const y = kit[h.kind], b = Math.round(h.t * OUT); for (let i = 0; i < y.length && b + i < N; i++) out[b + i] += y[i] * h.vel; }
  return out;
}
// 사이드체인 펌핑 곡선(0 = 그대로, -1 = 무음). 킥마다 다른 소리를 눌렀다가 되살린다.
const PUMP = 8000;
function pumpCurve(score) {
  const y = new Float32Array(Math.ceil(score.dur * PUMP)), len = Math.round(clamp(45 / score.bpm, .2, .4) * PUMP);
  for (const h of score.drums) if (h.kind === 'kick') {
    const b = Math.round(h.t * PUMP);
    for (let i = -24; i < len; i++) if (b + i >= 0 && b + i < y.length) y[b + i] = Math.min(y[b + i], -h.vel * (i < 0 ? 1 + i / 24 : (1 - i / len) ** 1.6));
  }
  return y;
}
const LEVEL = { lead: .16, chord: .09, bass: .16, drums: .15, arp: .08, high: .085, low: .08 };
// 원곡의 크고 작음은 남기되 차이를 절반쯤으로 줄인다. 약 3초 동안의 평균 음량을 따라간다.
function level(y) {
  const H = OUT / 20, n = Math.ceil(y.length / H), p = new Float64Array(n), R = 30;
  for (let i = 0; i < y.length; i++) p[i / H | 0] += y[i] ** 2 / H;
  const heard = p.filter(v => v > 1e-5);
  if (!heard.length) return;
  const mean = heard.reduce((a, b) => a + b) / heard.length, g = new Float32Array(n + 1);
  for (let i = 0; i < n; i++) { let s = 0, c = 0; for (let k = Math.max(0, i - R); k <= Math.min(n - 1, i + R); k++) if (p[k] > 1e-5) { s += p[k]; c++; } g[i] = c ? clamp((mean / (s / c)) ** .3, .5, 2) : 1; }
  g[n] = g[n - 1];
  for (let i = 0; i < y.length; i++) { const k = i / H | 0, f = i / H - k; y[i] *= g[k] + (g[k + 1] - g[k]) * f; }
}
// 멜로디가 울리는 동안 반주를 약 3dB 낮춘다
function makeRoom(y, lead) {
  const want = new Uint8Array(y.length), a = 1 / (.06 * OUT);
  for (const n of lead) want.fill(1, Math.max(0, Math.round((n.t - .03) * OUT)), Math.max(0, Math.round((n.t + n.d + .1) * OUT)));
  for (let i = 0, v = 0; i < y.length; i++) { v += (want[i] - v) * a; y[i] *= 1 - .3 * v; }
}
function render(score, part, instrument) {
  if (part === 'pump') return pumpCurve(score);
  const N = Math.ceil(score.dur * OUT), y = part === 'drums' ? playDrums(score.drums, instrument, N) : playNotes(score[part] || [], instrument, N);
  if (part !== 'drums') level(y);
  let s = 0, n = 0; // 울리는 구간의 평균 음량을 파트별 기준에 맞춘다
  for (const v of y) if (Math.abs(v) > .005) { s += v * v; n++; }
  if (n) { const g = LEVEL[part] / Math.sqrt(s / n); for (let i = 0; i < N; i++) y[i] *= g; }
  if (part === 'high' || part === 'chord' || part === 'low') makeRoom(y, score.lead);
  return y;
}

globalThis.Engine = { OUT, PUMP, KITS, IN, SR, HOP, FPS, KEYS, KEY0, T, F, INSTRUMENTS, hz, separate, resample, multiSpectra, singingNotes, transcribe, monophonic, polyphonic, quantize, retempo, stretch, polish, arrange, splitChord, toMidi, brr, render };
