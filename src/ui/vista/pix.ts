// 섬 풍경용 작은 픽셀 화폭. 캔버스 없이 Uint32 배열에 직접 찍는다 (Node에서도 그릴 수 있다).
// 색은 '#rrggbb' 문자열로 받고, 안에서는 ABGR(리틀 엔디언 RGBA) 정수로 들고 있다. 0은 투명.

export type Ramp = readonly string[];

const cache = new Map<string, number>();
export function rgba(hex: string): number {
  let v = cache.get(hex);
  if (v === undefined) {
    const n = parseInt(hex.slice(1, 7), 16);
    v = ((0xff << 24) | ((n & 0xff) << 16) | (n & 0xff00) | ((n >> 16) & 0xff)) >>> 0;
    cache.set(hex, v);
  }
  return v;
}

/** 4×4 베이어 행렬 (0..15) — 색 띠 사이를 바둑판 무늬로 섞는다 */
const BAYER = [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5];
export function bayer(x: number, y: number): number { return (BAYER[(y & 3) * 4 + (x & 3)] + 0.5) / 16; }

/** 좌표 해시 → 0..1 */
export function hash(x: number, y: number, s = 0): number {
  let h = (Math.imul(x | 0, 374761393) + Math.imul(y | 0, 668265263) + Math.imul(s | 0, 2147483647)) | 0;
  h = Math.imul(h ^ (h >>> 13), 1274126177);
  return ((h ^ (h >>> 16)) >>> 0) / 4294967296;
}

/** 0..1 값을 램프의 칸으로. 칸 경계는 베이어 무늬로 섞는다 */
export function pick(ramp: Ramp, v: number, x: number, y: number, dither = 1): string {
  const f = Math.max(0, Math.min(0.9999, v)) * ramp.length + (bayer(x, y) - 0.5) * dither;
  return ramp[Math.max(0, Math.min(ramp.length - 1, Math.floor(f)))];
}

export class Pix {
  readonly data: Uint32Array;
  constructor(readonly w: number, readonly h: number) { this.data = new Uint32Array(w * h); }
  inside(x: number, y: number) { return x >= 0 && y >= 0 && x < this.w && y < this.h; }
  set(x: number, y: number, c: string | number) {
    x |= 0; y |= 0;
    if (x < 0 || y < 0 || x >= this.w || y >= this.h) return;
    this.data[y * this.w + x] = typeof c === 'number' ? c : rgba(c);
  }
  get(x: number, y: number): number { return this.inside(x, y) ? this.data[(y | 0) * this.w + (x | 0)] : 0; }
  filled(x: number, y: number) { return this.get(x, y) !== 0; }
  rect(x: number, y: number, w: number, h: number, c: string) {
    const v = rgba(c);
    const x0 = Math.max(0, Math.round(x)), y0 = Math.max(0, Math.round(y));
    const x1 = Math.min(this.w, Math.round(x + w)), y1 = Math.min(this.h, Math.round(y + h));
    for (let yy = y0; yy < y1; yy++) this.data.fill(v, yy * this.w + x0, yy * this.w + Math.max(x0, x1));
  }
  /** 다른 화폭을 (dx, dy)에 겹쳐 그린다. 투명(0)은 건너뛴다 */
  blit(src: Pix, dx: number, dy: number) {
    dx = Math.round(dx); dy = Math.round(dy);
    for (let y = 0; y < src.h; y++) {
      const ty = y + dy;
      if (ty < 0 || ty >= this.h) continue;
      for (let x = 0; x < src.w; x++) {
        const v = src.data[y * src.w + x];
        if (!v) continue;
        const tx = x + dx;
        if (tx >= 0 && tx < this.w) this.data[ty * this.w + tx] = v;
      }
    }
  }
  /** 가로로 감아 돌며 겹쳐 그린다 (흐르는 구름 띠) */
  blitWrap(src: Pix, dx: number, dy: number) {
    const off = ((Math.round(dx) % src.w) + src.w) % src.w;
    for (let y = 0; y < src.h; y++) {
      const ty = y + Math.round(dy);
      if (ty < 0 || ty >= this.h) continue;
      for (let x = 0; x < this.w; x++) {
        const v = src.data[y * src.w + ((x - off + src.w) % src.w)];
        if (v) this.data[ty * this.w + x] = v;
      }
    }
  }
  copyFrom(src: Pix) { this.data.set(src.data); }
  /** 반투명하게 섞어 찍는다 (빛줄기 · 안개) */
  blend(x: number, y: number, c: string, a: number) {
    x |= 0; y |= 0;
    if (x < 0 || y < 0 || x >= this.w || y >= this.h) return;
    const i = y * this.w + x, d = this.data[i], s = rgba(c);
    const mix = (sh: number) => Math.round(((d >>> sh) & 0xff) * (1 - a) + ((s >>> sh) & 0xff) * a);
    this.data[i] = ((0xff << 24) | (mix(16) << 16) | (mix(8) << 8) | mix(0)) >>> 0;
  }
}
