import { beforeAll, describe, expect, it } from 'vitest';
import source from '../public/16bit/engine.js?raw';

// 정적 스크립트라서 worker와 똑같이 전역으로 실행해 검사한다.
new Function(source)();
const E = (globalThis as any).Engine;
const { SR, HOP, FPS, KEYS, KEY0, OUT, hz } = E;
type Note = { t: number; d: number; m: number; vel: number };

const tables = (sec: number, notes: [number, number, number][]) => {
  const n = Math.floor((sec * SR) / HOP) + 1, frames = new Float32Array(n * KEYS).fill(0.05), onsets = new Float32Array(n * KEYS).fill(0.02);
  for (const [t, d, m] of notes) {
    const a = Math.round(t * FPS), b = Math.round((t + d) * FPS);
    for (let i = a; i < b; i++) frames[i * KEYS + m - KEY0] = 0.8;
    onsets[a * KEYS + m - KEY0] = 0.9;
  }
  return { n, P: { frames, onsets }, env: new Float32Array(n).fill(0.1) };
};
const near = (notes: Note[], want: [number, number, number][]) =>
  want.every(([t, d, m]) => notes.some((n) => n.m === m && Math.abs(n.t - t) < 0.04 && Math.abs(n.d - d) < 0.08));

describe('16비트 변환기', () => {
  it('분리 회로는 파트를 다시 더하면 원곡이 된다', async () => {
    const n = 44100 * 3, L = new Float32Array(n), R = new Float32Array(n);
    for (let i = 0; i < n; i++) { L[i] = 0.4 * Math.sin((2 * Math.PI * 440 * i) / 44100); R[i] = 0.3 * Math.sin((2 * Math.PI * 1500 * i) / 44100 + 1); }
    // 가짜 신경망: 1kHz 아래는 0번, 위는 3번 파트로 보낸다
    const cut = Math.round(1000 / (44100 / 4096));
    const split = async (mag: Float32Array) => [0, 1, 2, 3].map((s) => mag.map((v, i) => (s === 0 && ((i >> 1) % 1024) < cut) || (s === 3 && ((i >> 1) % 1024) >= cut) ? v : 0));
    const st = await E.separate(L, R, split);
    let e0 = 0, e3 = 0, leak = 0, s = 0;
    for (let i = 100; i < st.vocals.length - 100; i++) { e0 += (st.vocals[i] - L[2 * i] / 2) ** 2; e3 += (st.other[i] - R[2 * i] / 2) ** 2; leak += st.drums[i] ** 2 + st.bass[i] ** 2; s += (L[2 * i] / 2) ** 2; }
    expect(e0 / s).toBeLessThan(1e-3);
    expect(e3 / s).toBeLessThan(1e-3);
    expect(leak / s).toBeLessThan(1e-3);
  });
  it('보컬·베이스는 한 음씩, 같은 음을 다시 치면 끊어 적는다', () => {
    const want: [number, number, number][] = [[0.5, 0.4, 60], [0.9, 0.4, 64], [1.3, 0.3, 64], [2, 0.5, 67]];
    const { n, P, env } = tables(3, want), out: Note[] = E.monophonic(P, n, 40, 86, env, 0.1);
    expect(out.length).toBe(4);
    expect(near(out, want)).toBe(true);
  });
  it('반주는 화음을 적고 동시 발음 수를 지킨다', () => {
    const want: [number, number, number][] = [[0.5, 1, 60], [0.5, 1, 64], [0.5, 1, 67], [1.6, 0.8, 65], [1.6, 0.8, 69]];
    const { n, P, env } = tables(3, want);
    const out: Note[] = E.polyphonic(P, n, 40, 96, env, 0.1, 4);
    expect(out.length).toBe(5);
    expect(near(out, want)).toBe(true);
    expect(E.polyphonic(P, n, 40, 96, env, 0.1, 2).length).toBe(4);
  });

  it('확률이 미리 차올라도 음의 시작은 시작점 봉우리에 둔다', () => {
    const { n, P, env } = tables(3, [[1, 0.5, 60]]), a = Math.round(FPS);
    for (let i = a - 6; i < a; i++) P.frames[i * KEYS + 60 - KEY0] = 0.6;
    const out: Note[] = E.monophonic(P, n, 40, 86, env, 0.1);
    expect(out.length).toBe(1);
    expect(Math.abs(out[0].t - 1)).toBeLessThan(0.012);
  });
  it('어긋난 파트들을 한 격자에 모은다', () => {
    const beats = Array.from({ length: 20 }, (_, i) => i * 0.5 - 0.2), off = (i: number, k: number) => Math.sin(i * 7 + k * 3) * 0.035;
    const part = (k: number, m: number) => Array.from({ length: 16 }, (_, i) => ({ t: 0.3 + i * 0.5 + off(i, k), d: 0.4, m, vel: 1 }));
    const q = E.quantize({ dur: 9, bpm: 120, beats, lead: part(1, 72), chord: part(2, 60), bass: part(3, 36), drums: part(4, 0).map(({ t }) => ({ t, kind: 'kick', vel: 1 })) });
    for (let i = 0; i < 16; i++) for (const p of ['chord', 'bass', 'drums']) expect(q[p][i].t).toBe(q.lead[i].t);
    expect(Math.abs(q.lead[3].t - 1.8)).toBeLessThan(0.02);
    expect(q.beats[0]).toBeLessThanOrEqual(0);
    for (const n of q.lead) expect(Math.min(...q.beats.map((b: number) => Math.abs(b - n.t)))).toBeLessThan(1e-6);
  });
  it('하우스 편곡은 4박 킥을 깔고 화음을 썬다', () => {
    const beats = Array.from({ length: 34 }, (_, i) => i * 0.5), hold = (m: number) => Array.from({ length: 8 }, (_, i) => ({ t: i * 2, d: 2, m, vel: 1 }));
    // 원곡 스네어가 2·4박에 있다
    const src = { dur: 16, bpm: 120, beats, lead: hold(72), chord: [...hold(60), ...hold(64)].sort((a, b) => a.t - b.t), bass: hold(36), drums: Array.from({ length: 16 }, (_, i) => ({ t: 0.5 + i, kind: 'snare', vel: 1 })) };
    const a = E.arrange(src, { beat: true, chop: true }), of = (k: string) => a.drums.filter((d: any) => d.kind === k).map((d: any) => d.t);
    expect(of('kick')).toEqual(beats.slice(0, 32));
    expect(of('clap')).toEqual(src.drums.map((d) => d.t));
    expect(a.chord.length).toBeGreaterThan(src.chord.length * 5);
    for (const n of a.chord) { expect((n.t / 0.125) % 1).toBeCloseTo(0, 6); expect(n.d).toBeLessThan(0.25); }
    expect([a.lead, a.bass]).toEqual([src.lead, src.bass]);
    expect(E.arrange(src, { beat: false, chop: false })).toBe(src);
    const p: Float32Array = E.render(a, 'pump');
    expect(p[Math.round(4 * E.PUMP)]).toBeCloseTo(-1, 2);
    expect(p[Math.round(4.45 * E.PUMP)]).toBeCloseTo(0, 2);
  });
  it('벅찬 일렉트로는 분산화음을 얹고 비웠다가 터뜨린다', () => {
    const bars = 40, beats = Array.from({ length: bars * 4 + 2 }, (_, i) => i * 0.5), hold = (m: number) => Array.from({ length: bars }, (_, i) => ({ t: i * 2, d: 2, m, vel: 1 }));
    const src = { dur: bars * 2, bpm: 120, beats, lead: hold(72), chord: [...hold(60), ...hold(64), ...hold(67)].sort((a, b) => a.t - b.t), bass: hold(36), drums: Array.from({ length: bars * 2 }, (_, i) => ({ t: 0.5 + i, kind: 'snare', vel: 1 })) };
    const a = E.arrange(src, { beat: true, bright: true, build: true }), inBar = (list: any[], b: number) => list.filter((n) => n.t >= b * 2 - 1e-6 && n.t < b * 2 + 2 - 1e-6);
    expect(a.arp.length).toBe(bars * 16);
    expect(new Set(a.arp.map((n: Note) => n.m % 12))).toEqual(new Set([0, 4, 7]));
    for (const b of [0, 1, 2, 24, 26]) expect([inBar(a.drums, b).length, inBar(a.bass, b).length]).toEqual([0, 0]);
    for (const b of [3, 27]) { const roll = inBar(a.drums, b); expect(roll.every((d) => d.kind === 'snare')).toBe(true); expect(roll.length).toBe(12); expect(roll[11].vel).toBeGreaterThan(roll[0].vel * 2); }
    for (const b of [4, 23, 28, 39]) { expect(inBar(a.drums, b).filter((d) => d.kind === 'kick').length).toBeGreaterThan(2); expect(inBar(a.bass, b).length).toBe(1); }
    expect(inBar(a.lead, 10).map((n) => n.m)).toEqual([72]);
    expect(inBar(a.lead, 30).map((n) => n.m)).toEqual([72, 84]);
    expect(a.drums.every((d: any, i: number) => !i || d.t >= a.drums[i - 1].t)).toBe(true);
    const short = E.arrange({ ...src, dur: 20 }, { beat: true, bright: true, build: true });
    expect(inBar(short.drums, 0).length).toBeGreaterThan(5); // 짧은 곡은 비우지 않는다
    const midi: Uint8Array = E.toMidi(a, { lead: 'anthem', chord: 'glow', arp: 'pluck', bass: 'fmbass' });
    expect([midi[11], String.fromCharCode(...midi).split('MTrk').length - 1]).toEqual([6, 6]);
  });
  it('끊긴 음을 잇되 다시 친 음은 남기고, 멜로디를 반주 위로 올린다', () => {
    const beats = Array.from({ length: 34 }, (_, i) => i * 0.5), N = (t: number, d: number, m: number, vel = 0.8) => ({ t, d, m, vel });
    const src = { dur: 16, bpm: 120, beats, drums: [],
      lead: [N(0, 0.5, 62), N(0.5, 0.5, 62), N(1, 0.06, 64), N(1.06, 0.6, 64)],
      chord: [N(0, 0.2, 60), N(0.25, 0.7, 60), N(1, 0.2, 60, 1), N(2, 1, 60), N(3, 1, 60), N(4, 4, 64)],
      bass: [N(0, 0.4, 36), N(0.5, 1.5, 36), N(3, 0.5, 41), N(12, 1, 36)] };
    const p = E.polish(src, { tidy: true, octave: 'auto' });
    expect(p.lead.map((n: Note) => [n.m, +n.d.toFixed(2)])).toEqual([[74, 0.5], [74, 0.5], [76, 0.66]]);
    expect(p.chord.map((n: Note) => n.t)).toEqual([0, 1, 2, 3, 4]);
    expect(p.bass.slice(0, 5).map((n: Note) => [n.t, n.m])).toEqual([[0, 36], [0.5, 36], [2, 36], [2.5, 36], [3, 41]]);
    expect(p.bass.filter((n: Note) => n.t > 3.5 && n.t < 12).length).toBe(0); // 긴 공백은 채우지 않는다
    for (let i = 1; i < p.bass.length; i++) expect(p.bass[i].t).toBeGreaterThanOrEqual(p.bass[i - 1].t + p.bass[i - 1].d - 1e-6);
    expect(E.polish(src, { tidy: false, octave: 0 })).toEqual(src);
    expect(E.polish({ ...src, lead: [N(0, 1, 74)] }, { octave: 'auto' }).lead[0].m).toBe(74);
  });
  it('반주를 고음·중음·저음으로 빠짐없이 나누고 MIDI에도 따로 적는다', () => {
    const chord = [43, 48, 55, 60, 64, 67, 72, 76].map((m, i) => ({ t: i * 0.1, d: 1, m, vel: 1 })), beats = Array.from({ length: 6 }, (_, i) => i * 0.5);
    const p = E.splitChord({ dur: 2, bpm: 120, beats, lead: [], bass: [], drums: [], chord });
    expect([...p.low, ...p.chord, ...p.high].map((n: Note) => n.m)).toEqual(chord.map((n) => n.m));
    for (const k of ['low', 'chord', 'high']) expect(p[k].length).toBeGreaterThan(1);
    const midi: Uint8Array = E.toMidi(p, { lead: 'flute', high: 'harp', chord: 'strings', low: 'guitar', bass: 'slap' });
    expect([midi[11], String.fromCharCode(...midi).split('MTrk').length - 1]).toEqual([7, 7]);
    expect(E.splitChord({ chord: [] }).high).toEqual([]);
  });
  it('구간마다 다른 음량 차이를 줄인다', () => {
    const notes = (vel: (i: number) => number) => Array.from({ length: 40 }, (_, i) => ({ t: i * 0.5, d: 0.45, m: 60, vel: vel(i) }));
    const y: Float32Array = E.render({ dur: 20, lead: notes((i) => (i < 20 ? 0.3 : 1)), chord: [] }, 'lead', 'nes50'), rms = (a: number, b: number) => Math.sqrt(y.slice(a * E.OUT, b * E.OUT).reduce((s, v) => s + v * v, 0));
    const ratio = rms(13, 17) / rms(3, 7);
    expect(ratio).toBeGreaterThan(1.3);
    expect(ratio).toBeLessThan(2.4);
  });
  it('빠르기를 바꾸면 음표가 박에 맞게 옮겨지고 목소리도 음높이를 지키며 따라간다', () => {
    const grid = (bpm: number, sec: number) => Array.from({ length: Math.ceil((sec * bpm) / 60) + 2 }, (_, i) => (i * 60) / bpm - 0.1);
    const song = (bpm: number) => { const beats = grid(bpm, 12); return { dur: 12, bpm, beats, lead: beats.slice(1, 9).map((t) => ({ t, d: 30 / bpm, m: 69, vel: 1 })), chord: [], bass: [], drums: [{ t: beats[4], kind: 'kick', vel: 1 }] }; };
    const a = E.retempo(song(100), 125);
    expect(a.dur).toBeCloseTo(9.6, 5);
    a.lead.forEach((n: Note, i: number) => { if (i) expect(n.t - a.lead[i - 1].t).toBeCloseTo(0.48, 6); expect(n.d).toBeCloseTo(0.24, 6); });
    expect(a.beats).toContain(a.drums[0].t);
    expect(E.retempo(song(70), 125).dur).toBeCloseTo((12 * 140) / 125, 5); // 두 배로 세어 느려진다
    expect(E.retempo(song(100), 0).dur).toBe(12);
    // 6초에 시작하는 440Hz → 4.8초에 시작하는 440Hz
    const x = Float32Array.from({ length: 12 * SR }, (_, i) => (i > 6 * SR ? 0.5 * Math.sin((2 * Math.PI * 440 * i) / SR) : 0)), y: Float32Array = E.stretch(x, a);
    expect(y.length / SR).toBeCloseTo(9.6, 2);
    expect(Math.abs(y.findIndex((v) => Math.abs(v) > 0.25) / SR - 4.8)).toBeLessThan(0.03);
    let cross = 0, power = 0;
    for (let i = 6 * SR; i < 8 * SR; i++) { if (y[i] <= 0 && y[i + 1] > 0) cross++; power += y[i] ** 2 / (2 * SR); }
    expect(Math.abs(cross / 2 - 440)).toBeLessThan(3);
    expect(Math.sqrt(power)).toBeGreaterThan(0.3);
  });
  it('드럼 종류마다 깨지지 않고 서로 다른 소리를 낸다', () => {
    const out = E.KITS.map((kit: string) => ['kick', 'snare', 'clap', 'hat', 'open'].map((kind) => {
      const y: Float32Array = E.render({ dur: 1, drums: [{ t: 0.1, kind, vel: 1 }] }, 'drums', kit);
      expect(y.every((v) => Number.isFinite(v) && Math.abs(v) < 3)).toBe(true);
      expect(Math.max(...y.map(Math.abs))).toBeGreaterThan(0.1);
      return y;
    }));
    for (let a = 0; a < out.length; a++) for (let b = 0; b < a; b++) {
      let same = 0, pa = 0, pb = 0;
      out[a][0].forEach((v: number, i: number) => { same += v * out[b][0][i]; pa += v * v; pb += out[b][0][i] ** 2; });
      expect(same / Math.sqrt(pa * pb)).toBeLessThan(0.95);
    }
  });
  it('느리게 차오르는 악기도 같은 때에 들린다', () => {
    const rise = Object.keys(E.INSTRUMENTS).map((name) => {
      const y: Float32Array = E.render({ dur: 1, lead: [{ t: 0.3, d: 0.5, m: 60, vel: 1 }] }, 'lead', name), env: number[] = [];
      for (let i = 0; i < 16000; i += 32) env.push(Math.max(...Array.from(y.slice(i, i + 200), Math.abs)));
      return env.findIndex((v) => v > Math.max(...env) * 0.6) + 3;
    });
    for (const r of rise) expect(Math.abs(r - 300)).toBeLessThan(15);
  });

  describe('파트별 채보', () => {
    const N = SR * 12;
    let score: any;
    beforeAll(async () => {
      const drums = new Float32Array(N), other = new Float32Array(N);
      let seed = 7;
      const noise = () => ((seed = (seed * 16807) % 2147483647) / 1073741823.5) - 1;
      for (let k = 0; k < 24; k++) for (let i = 0; i < 0.15 * SR && k * SR / 2 + i < N; i++) {
        const u = i / SR;
        drums[k * SR / 2 + i] = k % 2 ? noise() * 0.4 * Math.exp(-u / 0.06) : Math.sin(2 * Math.PI * (50 * u - 3 * Math.exp(-u / 0.02))) * 0.6 * Math.exp(-u / 0.06);
      }
      for (let i = 0; i < N; i++) other[i] = 0.1 * Math.sin((2 * Math.PI * 440 * i) / SR);
      const pitch = async () => tables(12, [[1, 2, 69], [1, 2, 60], [4, 2, 71], [4, 2, 55]]).P;
      score = await E.transcribe({ vocals: new Float32Array(N), drums, bass: new Float32Array(N), other }, { pitch });
    });
    it('노래가 없으면 반주의 윗선율을 멜로디로 쓴다', () => {
      expect(score.hasVoice).toBe(false);
      expect(score.lead.map((n: Note) => n.m)).toEqual([69, 71]);
      expect(score.chord.map((n: Note) => n.m)).toEqual([60, 55]);
      expect(score.bass).toEqual([]);
    });
    it('빠르기와 킥·스네어 자리를 찾는다', () => {
      expect(Math.abs(score.bpm - 120)).toBeLessThan(1);
      const has = (kind: string, t: number) => score.drums.some((d: any) => d.kind === kind && Math.abs(d.t - t) < 0.04);
      for (let k = 1; k < 23; k++) expect([k, has(k % 2 ? 'snare' : 'kick', k / 2)]).toEqual([k, true]);
      expect(score.drums.length).toBeLessThan(30);
    });
    it('무음은 거절한다', async () => {
      const z = () => new Float32Array(SR);
      await expect(E.transcribe({ vocals: z(), drums: z(), bass: z(), other: z() }, {})).rejects.toThrow('SILENT');
    });
    it('규격에 맞는 MIDI를 쓴다', () => {
      const b: Uint8Array = E.toMidi(score, { lead: 'flute', chord: 'strings', bass: 'slap' }), v = new DataView(b.buffer);
      expect(String.fromCharCode(...b.slice(0, 4))).toBe('MThd');
      expect([v.getUint16(8), v.getUint16(10), v.getUint16(12)]).toEqual([1, 5, 480]);
      let at = 14, tracks = 0;
      while (at < b.length) { expect(String.fromCharCode(...b.slice(at, at + 4))).toBe('MTrk'); at += 8 + v.getUint32(at + 4); expect([...b.slice(at - 3, at)]).toEqual([255, 47, 0]); tracks++; }
      expect([at, tracks]).toEqual([b.length, 5]);
    });
  });

  it.each(Object.keys(E.INSTRUMENTS))('%s 가상악기는 음정이 맞고 깨지지 않는다', (name) => {
    for (const m of [40, 57, 69, 84]) {
      const y: Float32Array = E.render({ dur: 1, lead: [{ t: 0, d: 0.9, m, vel: 1 }] }, 'lead', name);
      expect(y.every((v) => Number.isFinite(v) && Math.abs(v) < 2)).toBe(true);
      // 비브라토 전 구간의 자기상관으로 주기를 잰다
      const lag0 = OUT / hz(m), ac = (lag: number) => { let s = 0; for (let i = 1500; i < 6500; i++) { const p = i + lag, k = Math.floor(p); s += y[i] * (y[k] + (y[k + 1] - y[k]) * (p - k)); } return s; };
      let best = -Infinity, at = 0;
      for (let c = -100; c <= 100; c += 4) { const s = ac(lag0 * 4 * 2 ** (c / 1200)); if (s > best) { best = s; at = c; } }
      expect(Math.abs(at)).toBeLessThanOrEqual(12);
    }
  });
  it('BRR 압축은 원음을 알아들을 만큼 유지한다', () => {
    const x = Float32Array.from({ length: 16000 }, (_, i) => 0.5 * Math.sin((2 * Math.PI * 440 * i) / 16000)), y = E.brr(x);
    let s = 0, e = 0;
    x.forEach((v, i) => { s += v * v; e += (v - y[i]) ** 2; });
    expect(10 * Math.log10(s / e)).toBeGreaterThan(20);
    expect(e).toBeGreaterThan(0);
  });
});

describe('노래 멜로디', () => {
  const curve = (sec: number, f: (t: number) => number | null) => {
    const n = Math.round(sec / 0.016), hz_ = new Float32Array(n), conf = new Float32Array(n);
    for (let i = 0; i < n; i++) { const m = f(i * 0.016); hz_[i] = m === null ? 100 : hz(m); conf[i] = m === null ? 0.1 : 0.9; }
    return { hz: hz_, conf };
  };
  it('비브라토와 미끄러짐을 한 음으로, 어긋난 조율도 맞게 적는다', () => {
    const f = (t: number) => (t < 0.5 ? null : t < 1.5 ? 60.3 + 0.4 * Math.sin(2 * Math.PI * 5.5 * t) : t < 2.5 ? 64.3 - 4 * Math.exp(-(t - 1.5) / 0.02) : null);
    const out: Note[] = E.singingNotes(curve(3, f), new Float32Array(300).fill(0.1), 0.1);
    expect(out.map((n) => n.m)).toEqual([60, 64]);
    expect(Math.abs(out[0].t - 0.5)).toBeLessThan(0.04);
    expect(Math.abs(out[1].t - 1.5)).toBeLessThan(0.06);
  });
  it('조용한 구간의 음은 버린다', () => {
    const env = new Float32Array(300).fill(0.1).fill(0.002, 130);
    const out: Note[] = E.singingNotes(curve(3, () => 60), env, 0.1);
    expect(out.length).toBe(1);
    expect(out[0].t + out[0].d).toBeLessThan(1.7);
  });
  it('16kHz로 바꿔도 소리가 그대로다', () => {
    const y: Float32Array = E.resample(Float32Array.from({ length: SR }, (_, i) => Math.sin((2 * Math.PI * 1000 * i) / SR)));
    for (let i = 100; i < 15900; i++) expect(Math.abs(y[i] - Math.sin((2 * Math.PI * 1000 * i) / 16000))).toBeLessThan(0.01);
  });
});
