// 섬 풍경의 재료 붓: 음영 진 공 · 잎 덩이 · 풀 윗면 · 자갈 흙 · 바위 · 나무 · 집 · 산 · 배.
// 16비트 게임 배경처럼, 빛은 늘 왼쪽 위에서 오고, 램프(어두움 → 밝음) 칸 사이를 베이어 무늬로 섞는다.
import { hash, pick, type Pix, type Ramp } from './pix';

const clamp = (v: number) => Math.max(0, Math.min(1, v));

/** 빛을 받은 공. 구름 덩이 · 덤불 · 바위 알의 바탕 */
export function ball(p: Pix, cx: number, cy: number, r: number, ramp: Ramp, o: { maxY?: number; rough?: number; seed?: number; lift?: number } = {}) {
  const R = Math.ceil(r);
  for (let dy = -R; dy <= R; dy++) for (let dx = -R; dx <= R; dx++) {
    const x = Math.round(cx + dx), y = Math.round(cy + dy);
    if (o.maxY !== undefined && y > o.maxY) continue;
    const rr = r - (o.rough ? hash(x, y, o.seed ?? 0) * o.rough : 0);
    const d2 = (dx * dx + dy * dy) / (rr * rr);
    if (d2 > 1) continue;
    const nz = Math.sqrt(1 - d2);
    let v = ((-dx * 0.55 - dy * 0.8) / r) * 0.45 + nz * 0.55 + (o.lift ?? 0);
    if (d2 > 0.72 && dx + dy > 0) v -= 0.25;                  // 오른쪽 아래 테두리는 그늘
    p.set(x, y, pick(ramp, clamp(v), x, y));
  }
}

/** 잎 덩이: 작은 잎 조각들로 채운 타원. 가장자리는 잎끝처럼 들쭉날쭉하다 */
export function leaves(p: Pix, cx: number, cy: number, rx: number, ry: number, ramp: Ramp, seed: number, lift = 0) {
  for (let dy = -Math.ceil(ry) - 2; dy <= ry + 2; dy++) for (let dx = -Math.ceil(rx) - 2; dx <= rx + 2; dx++) {
    const x = Math.round(cx + dx), y = Math.round(cy + dy);
    const nx = dx / rx, ny = dy / ry, d2 = nx * nx + ny * ny;
    // 잎 칸: 가로 4 · 세로 3, 줄마다 엇갈린다
    const ly = Math.floor((y + 1000) / 3), lx = Math.floor((x + 1000 + (ly & 1) * 2) / 4);
    const n = hash(lx, ly, seed);
    if (d2 > 1 - n * 0.3 + (hash(x, y, seed) < 0.2 ? 0.15 : 0)) continue;
    const cxl = lx * 4 - 1000 - (ly & 1) * 2 + 2 - cx, cyl = ly * 3 - 1000 + 1.5 - cy;   // 잎 가운데
    const lnx = cxl / rx, lny = cyl / ry;
    const nz = Math.sqrt(Math.max(0, 1 - Math.min(1, lnx * lnx + lny * lny)));
    let v = (-lnx * 0.4 - lny * 0.65) * 0.5 + nz * 0.5 + (n - 0.5) * 0.4 + lift;
    const inX = (x + 1000 + (ly & 1) * 2) % 4, inY = (y + 1000) % 3;
    if (inY === 2 && inX >= 2) v -= 0.3;                       // 잎 아래 그늘
    if (inY === 0 && inX === 0) v += 0.15;                     // 잎끝 반짝
    p.set(x, y, pick(ramp, clamp(v), x, y, 0.6));
  }
}

/** 자갈 · 바위 벽: inside(x, y)인 칸을 둥근 돌 알로 채운다. cw · ch는 돌 하나의 크기 */
export function cobble(p: Pix, x0: number, y0: number, x1: number, y1: number, inside: (x: number, y: number) => boolean,
  ramp: Ramp, cw: number, ch: number, seed: number, shade: (x: number, y: number) => number = () => 0) {
  for (let y = y0; y < y1; y++) for (let x = x0; x < x1; x++) {
    if (!inside(x, y)) continue;
    // 돌 알: 줄마다 어긋나고, 알마다 크기와 자리가 조금씩 다르다. 가까운 알 둘 중 더 가까운 쪽에 속한다
    const row = Math.floor((y + 4096) / ch);
    let best = 9, bx = 0, by = 0, bn = 0, brx = 1, bry = 1;
    for (let rr = row - 1; rr <= row + 1; rr++) {
      const off = hash(rr, 7, seed) * cw;
      const col = Math.floor((x + 4096 + off) / cw);
      for (let cc = col - 1; cc <= col + 1; cc++) {
        const n = hash(cc, rr, seed);
        const ccx = cc * cw - off + cw / 2 + (hash(cc, rr, seed + 1) - 0.5) * cw * 0.5 - 4096;
        const ccy = rr * ch + ch / 2 + (hash(cc, rr, seed + 2) - 0.5) * ch * 0.5 - 4096;
        const rx = cw * (0.42 + n * 0.22), ry = ch * (0.42 + n * 0.2);
        const ox = x - ccx, oy = y - ccy;
        const d2 = (ox * ox) / (rx * rx) + (oy * oy) / (ry * ry);
        if (d2 < best) { best = d2; bx = ox; by = oy; bn = n; brx = rx; bry = ry; }
      }
    }
    let v: number;
    if (best > 1) v = 0.06 + hash(x, y, seed) * 0.08;               // 돌 사이 틈
    else v = 0.46 + (-bx / brx - by / bry) * 0.2 + Math.sqrt(1 - best) * 0.18 + (bn - 0.5) * 0.24;
    v += shade(x, y);
    p.set(x, y, pick(ramp, clamp(v), x, y));
  }
}

/** 풀 윗면: 두툼한 풀 띠 + 위로 솟은 풀잎 + 아래로 늘어진 풀 */
export function grass(p: Pix, x0: number, x1: number, top: number, ramp: Ramp, seed: number, o: { blades?: number; drip?: boolean; thick?: number } = {}) {
  const thick = o.thick ?? 5, blades = o.blades ?? 0.55;
  for (let x = x0; x < x1; x++) {
    const edge = x === x0 || x === x1 - 1;
    for (let k = 0; k < thick; k++) p.set(x, top + k, pick(ramp, clamp(0.95 - k * 0.17 - (edge ? 0.25 : 0) + (hash(x, k, seed) - 0.5) * 0.25), x, top + k));
    // 늘어진 풀
    if (o.drip !== false) {
      const d = hash(x >> 1, 3, seed) < 0.5 ? Math.floor(hash(x >> 1, 4, seed) * 4) : 0;
      for (let k = 0; k < d; k++) p.set(x, top + thick + k, ramp[Math.max(0, 1 - (k > 1 ? 1 : 0))]);
    }
    // 풀잎
    if (!edge && hash(x, 1, seed) < blades) {
      const h = 1 + Math.floor(hash(x, 2, seed) * (hash(x, 5, seed) < 0.15 ? 7 : 4));
      const lean = hash(x, 6, seed) < 0.5 ? -1 : 1;
      for (let k = 1; k <= h; k++) {
        const bx = x + (k > h * 0.6 ? lean : 0);
        p.set(bx, top - k, ramp[k >= h - 1 ? ramp.length - 1 : Math.max(1, ramp.length - 2)]);
      }
    }
  }
}

/** 눈 윗면 + 고드름 */
export function snowCap(p: Pix, x0: number, x1: number, top: number, ramp: Ramp, seed: number, icicles = true) {
  for (let x = x0; x < x1; x++) {
    const bump = hash(x >> 2, 9, seed) < 0.5 ? 1 : 0;
    for (let k = -bump; k < 5; k++) p.set(x, top + k, pick(ramp, clamp(0.95 - (k + 1) * 0.14), x, top + k));
    if (icicles && hash(x, 3, seed) < 0.45) {
      const len = 2 + Math.floor(hash(x, 4, seed) * (hash(x, 8, seed) < 0.2 ? 8 : 4));
      for (let k = 0; k < len; k++) p.set(x, top + 5 + k, ramp[k < len - 1 ? 1 : 0]);
      if (len > 4) p.set(x + 1, top + 5, ramp[2]);
    }
  }
}

/** 줄 돌 띠: 풀 아래 박힌 둥근 돌 한 줄 */
export function stones(p: Pix, x0: number, x1: number, y: number, ramp: Ramp, seed: number) {
  for (let x = x0 + 2; x < x1 - 2;) {
    const r = 2 + hash(x, 0, seed) * 1.6;
    ball(p, x, y + r * 0.6, r, ramp);
    x += Math.round(r * 2 + 1 + hash(x, 1, seed) * 3);
  }
}

// ── 나무

export function trunk(p: Pix, x: number, base: number, h: number, w: number, ramp: Ramp, seed: number, lean = 0) {
  for (let k = 0; k < h; k++) {
    const cx = x + lean * (k / h) * (k / h);
    const ww = w + (k < 3 ? 2 - k * 0.6 : 0);
    for (let i = 0; i < ww; i++) {
      const px = Math.round(cx - ww / 2 + i), y = base - k;
      const v = 0.85 - (i / ww) * 0.8 + (hash(px, y >> 1, seed) - 0.5) * 0.2;
      p.set(px, y, pick(ramp, clamp(v), px, y));
    }
  }
}

export function broadTree(p: Pix, x: number, base: number, size: number, leaf: Ramp, wood: Ramp, seed: number) {
  const h = 26 + size * 6, r = 13 + size * 2.5;
  trunk(p, x, base, h - r * 0.6, 4, wood, seed);
  // 가지
  for (let k = 0; k < 6; k++) { p.set(x - 3 - (k >> 1), base - h + r * 0.6 + 4 - k, wood[1]); p.set(x + 3 + (k >> 1), base - h + r * 0.6 + 2 - k, wood[1]); }
  const cy = base - h;
  leaves(p, x - r * 0.55, cy + 4, r * 0.75, r * 0.6, leaf, seed + 1, -0.12);
  leaves(p, x + r * 0.6, cy + 5, r * 0.7, r * 0.58, leaf, seed + 2, -0.18);
  leaves(p, x, cy - 2, r, r * 0.78, leaf, seed + 3);
}

export function pineTree(p: Pix, x: number, base: number, size: number, needle: Ramp, wood: Ramp, seed: number, snow?: Ramp) {
  const h = 34 + size * 8, tiers = 4 + size;
  trunk(p, x, base, 6, 4, wood, seed);
  const top = base - h;
  for (let t = 0; t < tiers; t++) {
    const ty = top + (t * (h - 8)) / tiers, th = (h - 8) / tiers + 5;
    const hw = 3 + (t + 1) * (5 + size * 0.8);
    for (let dy = 0; dy < th; dy++) {
      const half = hw * (0.25 + 0.75 * (dy / th)) * (t === 0 ? dy / th + 0.1 : 1);
      for (let dx = -Math.ceil(half); dx <= half; dx++) {
        const px = x + dx, py = Math.round(ty + dy + (Math.abs(dx) > half - 2 ? 1 : 0));
        if (dy === Math.floor(th) - 1 && hash(px, py, seed) < 0.5) continue;   // 끝이 들쭉날쭉
        const v = 0.62 - (dx / hw) * 0.42 - (dy / th) * 0.2 + (hash(px >> 1, py, seed) - 0.5) * 0.35;
        p.set(px, py, pick(needle, clamp(v), px, py));
        if (snow && dy < 3 + (hash(px >> 1, t, seed) < 0.5 ? 1 : 0) && Math.abs(dx) < half - 1)
          p.set(px, py, pick(snow, clamp(0.9 - (dx / hw) * 0.35 - dy * 0.12), px, py));
      }
    }
  }
}

export function palmTree(p: Pix, x: number, base: number, size: number, frond: Ramp, wood: Ramp, seed: number) {
  const h = 34 + size * 7, lean = (hash(x, 1, seed) < 0.5 ? -1 : 1) * (6 + size * 2);
  for (let k = 0; k < h; k++) {
    const cx = x + lean * (k / h) * (k / h), y = base - k;
    const ring = k % 4 === 0;
    for (let i = -1; i <= 2; i++) p.set(Math.round(cx + i), y, wood[ring ? 0 : Math.max(0, 3 - (i + 1))] ?? wood[0]);
  }
  const tx = x + lean, ty = base - h;
  for (let f = 0; f < 7; f++) {
    const ang = -Math.PI + (f / 6) * Math.PI + (hash(f, 2, seed) - 0.5) * 0.3;
    const len = 15 + size * 2 + hash(f, 3, seed) * 4;
    const dir = Math.cos(ang);
    for (let s = 0; s <= len; s++) {
      const u = s / len;
      const fx = tx + dir * s;
      const fy = ty + Math.sin(ang) * s * 0.45 + u * u * 12 + (Math.abs(dir) < 0.3 ? -4 * (1 - u) : 0);
      const shade = dir < 0 ? 0.8 : 0.5;
      p.set(Math.round(fx), Math.round(fy), pick(frond, clamp(shade - u * 0.25), Math.round(fx), Math.round(fy)));
      p.set(Math.round(fx), Math.round(fy) - 1, pick(frond, clamp(shade + 0.15 - u * 0.2), Math.round(fx), Math.round(fy)));
      // 작은 잎사귀
      if (s % 2 === 0 && u > 0.15) for (let k = 1; k <= 3 - Math.floor(u * 2); k++) {
        p.set(Math.round(fx - dir * k * 0.4), Math.round(fy) + k, frond[Math.max(0, Math.floor(shade * frond.length) - 1)]);
      }
    }
  }
  ball(p, tx - 1, ty + 1, 2.4, wood);                           // 열매
  ball(p, tx + 2, ty + 2, 2.2, wood);
}

export function cactus(p: Pix, x: number, base: number, size: number, ramp: Ramp) {
  const h = 18 + size * 5;
  const col = (cx: number, b: number, hh: number, w: number) => {
    for (let k = 0; k < hh; k++) for (let i = 0; i < w; i++) {
      const y = b - k, px = cx - Math.floor(w / 2) + i;
      const round = k >= hh - 2 && (i === 0 || i === w - 1);
      if (round) continue;
      const v = 0.85 - (i / w) * 0.7 + ((px + k) % 3 === 0 ? -0.1 : 0);
      p.set(px, y, pick(ramp, clamp(v), px, y));
    }
  };
  col(x, base, h, 6);
  col(x - 6, base - 6 - size, 9, 4); for (let i = 0; i < 4; i++) p.set(x - 5 + i, base - 6 - size, ramp[1]);
  col(x + 6, base - 9, 7 + size, 4); for (let i = 0; i < 3; i++) p.set(x + 3 + i, base - 9, ramp[1]);
}

export function deadTree(p: Pix, x: number, base: number, size: number, wood: Ramp, seed: number) {
  const h = 24 + size * 6;
  trunk(p, x, base, h, 3, wood, seed, (hash(x, 0, seed) - 0.5) * 6);
  const branch = (bx: number, by: number, dir: number, len: number) => {
    for (let k = 0; k < len; k++) { p.set(bx + dir * k, by - Math.floor(k * 0.7), wood[k < len / 2 ? 1 : 0]); if (k === len - 3) p.set(bx + dir * (k + 1), by - k + 2, wood[0]); }
  };
  branch(x, base - h * 0.55, -1, 8 + size * 2);
  branch(x + 1, base - h * 0.75, 1, 7 + size * 2);
  branch(x, base - h + 2, -1, 5);
}

export function kelp(p: Pix, x: number, base: number, size: number, ramp: Ramp, t: number) {
  const h = 30 + size * 12;
  for (let k = 0; k < h; k++) {
    const sw = Math.sin(k * 0.18 + t * 0.03 + x) * (k / h) * 4;
    const cx = Math.round(x + sw);
    p.set(cx - 1, base - k, ramp[4]); p.set(cx, base - k, ramp[3]); p.set(cx + 1, base - k, ramp[2]); p.set(cx + 2, base - k, ramp[1]);
    if (k % 6 === 3) for (let j = 1; j <= 3; j++) { p.set(cx - 1 - j, base - k + j - 1, ramp[3]); p.set(cx + 2 + j, base - k - j + 1, ramp[1]); }
  }
}

export function coral(p: Pix, x: number, base: number, size: number, ramp: Ramp, seed: number) {
  const arms = 4 + size;
  for (let a = 0; a < arms; a++) {
    let cx = x + (a - arms / 2) * 3, y = base;
    const h = 8 + hash(a, 0, seed) * (8 + size * 4);
    for (let k = 0; k < h; k++) {
      if (k % 4 === 2) cx += hash(a, k, seed) < 0.5 ? -1 : 1;
      ball(p, cx, y - k, 1.5, ramp);
    }
    ball(p, cx, y - h, 2.2, ramp, { lift: 0.15 });
  }
}

// ── 집 · 탑 · 배

export interface HouseStyle { roof: Ramp; wall: Ramp; frame: Ramp; lit?: boolean; snow?: Ramp; kind?: 'gable' | 'hip' | 'dome' | 'bubble' | 'pagoda' }

export function house(p: Pix, x: number, ground: number, w: number, h: number, st: HouseStyle, seed: number) {
  const top = ground - h, kind = st.kind ?? 'gable';
  // 벽: 널빤지 결 + 왼쪽이 밝다
  for (let y = top; y < ground; y++) for (let i = 0; i < w; i++) {
    const px = x + i;
    let v = 0.75 - (i / w) * 0.35 + (hash(px >> 2, y, seed) - 0.5) * 0.12;
    if (kind !== 'dome' && kind !== 'bubble' && (y - top) % 4 === 3) v -= 0.18;
    if (y < top + 2) v -= 0.3;                                   // 처마 그늘
    p.set(px, y, pick(st.wall, clamp(v), px, y));
  }
  // 기둥 · 테두리
  for (let y = top; y < ground; y++) { p.set(x, y, st.frame[1]); p.set(x + w - 1, y, st.frame[0]); }
  for (let i = 0; i < w; i++) p.set(x + i, ground - 1, st.frame[0]);
  // 문 · 창
  const door = x + Math.floor(w * 0.6);
  for (let y = ground - 9; y < ground - 1; y++) for (let i = 0; i < 5; i++) p.set(door + i, y, i === 0 || y === ground - 9 ? st.frame[0] : st.frame[1 + (i === 1 ? 1 : 0)]);
  p.set(door + 3, ground - 5, '#e8c860');
  const win = (wx: number, wy: number) => {
    for (let dy = 0; dy < 5; dy++) for (let dx = 0; dx < 5; dx++) {
      const edge = dx === 0 || dy === 0 || dx === 4 || dy === 4;
      const cross = dx === 2 || dy === 2;
      p.set(wx + dx, wy + dy, edge ? st.frame[0] : cross ? st.frame[1] : st.lit ? (dy === 1 ? '#fff4b0' : '#f0b850') : (dx + dy < 4 ? '#a8d8f0' : '#5888b0'));
    }
  };
  if (w >= 24) win(x + 4, top + 6);
  if (h >= 22 && w >= 30) win(x + 4, top + 13);

  // 지붕
  const over = 3;
  if (kind === 'dome' || kind === 'bubble') {
    const r = w / 2 + 1;
    ball(p, x + w / 2, top + 1, r, st.roof, { maxY: top });
    if (kind === 'bubble') for (let i = 0; i < 4; i++) p.set(x + w / 2 - r * 0.4 + i, top - r * 0.6 - i * 0.5, '#ffffff');
    return;
  }
  const rh = kind === 'pagoda' ? Math.round(w * 0.32) : Math.round(w * 0.5);
  for (let r = 0; r < rh; r++) {
    const y = top - 1 - r;
    let half: number;
    if (kind === 'hip') half = w / 2 + over - r * 0.9;
    else if (kind === 'pagoda') half = w / 2 + over + 3 - r * 1.3 - (r < 2 ? 2 - r : 0) * -1.2;
    else half = (w / 2 + over) * (1 - r / rh);
    if (half < 1) break;
    for (let dx = -Math.ceil(half); dx <= half; dx++) {
      const px = Math.round(x + w / 2 + dx);
      const seam = ((px + (r >> 1) * 2) & 3) === 0;              // 기와 이음매
      let v = 0.72 - (dx / (w / 2 + over)) * 0.38 - (r % 2 ? 0.1 : 0) - (seam ? 0.18 : 0);
      if (r === 0) v -= 0.35;                                    // 처마 끝
      if (Math.abs(dx) >= half - 1) v -= 0.25;
      // 눈 덮인 지붕: 윗줄 대부분과 아래 처마 끝 몇 칸
      if (st.snow && r >= 2 && hash(px, r >> 1, seed) < 0.85) {
        p.set(px, y, pick(st.snow, clamp(0.9 - (dx / (w / 2 + over)) * 0.3), px, y)); continue;
      }
      p.set(px, y, pick(st.roof, clamp(v), px, y));
    }
  }
  // 굴뚝
  if (kind === 'gable' && hash(x, 0, seed) < 0.6) {
    const cx = x + Math.floor(w * 0.72);
    const cy = top - Math.round(rh * 0.55);
    for (let y = cy - 6; y < cy + 2; y++) for (let i = 0; i < 4; i++) p.set(cx + i, y, st.frame[i < 2 ? 1 : 0]);
  }
}

export function flagTower(p: Pix, x: number, ground: number, stone: Ramp, t: number) {
  const h = 52, w = 14;
  cobble(p, x - w / 2, ground - h, x + w / 2, ground, () => true, stone, 5, 4, 77, (px) => (px - x) / w * -0.4);
  for (let i = -w / 2 - 2; i < w / 2 + 2; i++) for (let k = 0; k < 3; k++) p.set(x + i, ground - h - k, stone[k === 0 ? 1 : 3]);
  for (let i = -w / 2 - 2; i < w / 2 + 2; i += 3) for (let k = 3; k < 6; k++) p.set(x + i, ground - h - k, stone[2]);
  for (let k = 0; k < 22; k++) p.set(x, ground - h - 4 - k, '#e8e0d0');
  // 깃발: 파란 바탕 흰 띠, 펄럭인다
  for (let dy = 0; dy < 9; dy++) for (let dx = 1; dx < 15; dx++) {
    const wave = Math.round(Math.sin(dx * 0.6 - t * 0.12) * (dx / 15) * 1.5);
    p.set(x + dx, ground - h - 25 + dy + wave, dy >= 3 && dy <= 5 ? '#f4f4f0' : dx % 4 === 0 ? '#2c4c98' : '#3c64b8');
  }
  // 창
  for (let k = 0; k < 3; k++) for (let dy = 0; dy < 5; dy++) { p.set(x - 1, ground - h + 8 + k * 14 + dy, '#1c1414'); p.set(x, ground - h + 8 + k * 14 + dy, '#1c1414'); }
}

export function boat(p: Pix, x: number, waterY: number, sail: Ramp, hull: Ramp, flag: string) {
  const L = 34;
  // 선체: 아래로 둥근 곡선
  for (let i = 0; i < L; i++) {
    const u = i / (L - 1);
    const depth = Math.round(7 * Math.sin(Math.PI * Math.min(1, u * 1.15)));
    const topY = waterY - 6 + (u > 0.85 ? -2 : 0);
    for (let y = topY; y <= waterY + depth - 4; y++) {
      const k = y - topY;
      const v = k === 0 ? 0.9 : k === 2 ? 0.2 : 0.6 - k * 0.06;
      p.set(x + i, y, pick(hull, clamp(v), x + i, y));
    }
  }
  // 돛대 · 돛
  const mx = x + 15;
  for (let k = 0; k < 34; k++) p.set(mx, waterY - 6 - k, hull[1]);
  for (let dy = 0; dy < 22; dy++) {
    const bulge = Math.round(Math.sin((dy / 22) * Math.PI) * 3);     // 바람을 받아 오른쪽으로 부푼 네모 돛
    for (let dx = -10 + Math.round(bulge * 0.4); dx <= 10 + bulge; dx++) {
      if (dx === 0) continue;
      const v = 0.9 - ((dx + 10) / 24) * 0.45 - (dy / 22) * 0.1 + (dy % 7 === 6 ? -0.15 : 0);
      p.set(mx + dx, waterY - 36 + dy, pick(sail, clamp(v), mx + dx, waterY - 36 + dy));
    }
  }
  for (let dx = -11; dx <= 11; dx++) p.set(mx + dx, waterY - 14, hull[1]);
  for (let dx = -12; dx <= 12; dx++) p.set(mx + dx, waterY - 37, hull[0]);
  for (let i = 0; i < 5; i++) for (let k = 0; k < 3; k++) p.set(mx + 1 + i, waterY - 40 - 3 + k, flag);
}

/** 큰 산: 왼쪽 비탈은 밝고 오른쪽은 그늘. 능선 줄무늬와 눈 모자 */
export function mountain(p: Pix, cx: number, base: number, w: number, h: number, rock: Ramp, seed: number, cap?: Ramp, crater = false) {
  for (let x = Math.round(cx - w / 2); x < cx + w / 2; x++) {
    const u = (x - cx) / (w / 2);
    let shape = 1 - Math.pow(Math.abs(u), 1.4);
    if (crater && Math.abs(u) < 0.12) shape = Math.min(shape, 0.86 + Math.abs(u) * 0.6);
    const jag = (hash(x >> 2, 0, seed) - 0.5) * 4 + (hash(x >> 4, 1, seed) - 0.5) * 6;
    const top = Math.round(base - h * Math.max(0, shape) + jag * (1 - Math.abs(u) * 0.5));
    for (let y = top; y < base; y++) {
      const ridge = hash(Math.floor((x + (y - top) * (u < 0 ? 0.6 : -0.6)) / 3), 2, seed);
      let v = (u < 0 ? 0.66 : 0.3) + (ridge - 0.5) * 0.3 + ((y - top) / h) * -0.1;
      if (Math.abs(u) < 0.03) v -= 0.1;
      let ramp = rock;
      if (cap && y < base - h * 0.62 + (hash(x >> 1, 3, seed) - 0.5) * 8 + ridge * 6) { ramp = cap; v += 0.12; }
      p.set(x, y, pick(ramp, clamp(v), x, y));
    }
  }
}
