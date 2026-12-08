// 섬 풍경 그리기: 하늘 → 먼 섬 → 바다 → 앞쪽 땅 · 집 · 나무 → 날씨 입자 순으로 한 장을 그린다.
// 땅 · 나무 · 구름 · 잔교 널은 Kenney Pixel Platformer 타일(CC0), 집 · 배 · 산 · 날씨는 코드로 그린다. t는 물결 · 구름 · 눈송이용 시간.
import tilesURL from '../../assets/tiles/kenney-pixel-platformer.png';
import { SHEET_COLS, T, TILE, type Top } from './tiles';
import { CELL, type Mood, type Vista } from './vista';

let sheet: Promise<HTMLImageElement> | null = null;
export function loadSheet(): Promise<HTMLImageElement> {
  sheet ??= new Promise((ok, fail) => {
    const img = new Image();
    img.onload = () => ok(img);
    img.onerror = () => fail(new Error('타일 시트를 불러오지 못했다'));
    img.src = tilesURL;
  });
  return sheet;
}

interface Palette { sky: [string, string, string]; sea: [string, string]; far: string; sun: string | null; moon?: boolean }
const PAL: Record<Mood, Palette> = {
  harbor: { sky: ['#58b0ec', '#80c8f4', '#b4e4f8'], sea: ['#2f8fd0', '#2a7fc0'], far: '#5b8fb8', sun: '#fff4a8' },
  jungle: { sky: ['#7cc4b0', '#a8dcbc', '#e4f4c8'], sea: ['#2f9cb0', '#2a86a0'], far: '#4f7a68', sun: '#fff4a8' },
  snow: { sky: ['#a8c4dc', '#c8dcec', '#e8f0f8'], sea: ['#4a78a0', '#3c6488'], far: '#8ca4bc', sun: null },
  desert: { sky: ['#e8845c', '#f4ac74', '#fcd49c'], sea: ['#3a8ec6', '#2f7ab0'], far: '#c07a50', sun: '#fff8d0' },
  blossom: { sky: ['#e8a4b8', '#f4c8d0', '#fce8d8'], sea: ['#4a88c0', '#3c74a8'], far: '#a87890', sun: '#fff4e0' },
  mist: { sky: ['#2a2440', '#3e3658', '#5a5070'], sea: ['#2a3450', '#222a40'], far: '#463e5c', sun: null, moon: true },
  sky: { sky: ['#2f78d8', '#58a0ec', '#8cc8f8'], sea: ['#ffffff', '#e8f4fc'], far: '#c8e0f4', sun: '#fffce0' },
  undersea: { sky: ['#0c3a6a', '#145088', '#1e6aa4'], sea: ['#0c3a6a', '#0a2e56'], far: '#0e4478', sun: null },
  volcano: { sky: ['#6a3a4a', '#a8584a', '#e0905c'], sea: ['#2a5878', '#22486a'], far: '#4a3040', sun: null },
};
const ROOFS: Record<Mood, [string, string][]> = {
  harbor: [['#c8503c', '#8c3226'], ['#3c6cb0', '#284a80'], ['#4f8a4a', '#355e32'], ['#9c5f33', '#6a4426']],
  jungle: [['#9c5f33', '#6a4426']],
  snow: [['#f4f8fa', '#b8c8d8']],
  desert: [['#e8d0a0', '#c8a870']],
  blossom: [['#3a3a4a', '#26262f'], ['#6a2a2a', '#4a1c1c']],
  mist: [['#3a2e48', '#261e30']],
  sky: [['#f4f8fa', '#c8d8e8']],
  undersea: [['#58c8d8', '#3a98a8']],
  volcano: [['#5a4a4a', '#3a2e2e']],
};
const INK = '#2c170b';

export function drawVista(ctx: CanvasRenderingContext2D, img: HTMLImageElement, v: Vista, t: number) {
  const W = v.w, H = v.h, p = PAL[v.mood];
  const r = (x: number, y: number, w: number, h: number, c: string) => { ctx.fillStyle = c; ctx.fillRect(Math.round(x), Math.round(y), Math.round(w), Math.round(h)); };
  const tile = (i: number, x: number, y: number) =>
    ctx.drawImage(img, (i % SHEET_COLS) * TILE, Math.floor(i / SHEET_COLS) * TILE, TILE, TILE, Math.round(x), Math.round(y), TILE, TILE);
  const tt = Math.floor(t / 10);
  ctx.imageSmoothingEnabled = false;

  // ── 하늘: 세 띠
  const hz = v.horizon;
  r(0, 0, W, H, p.sky[0]); r(0, hz * 0.4, W, H, p.sky[1]); r(0, hz * 0.75, W, H, p.sky[2]);
  if (p.sun) { const sx = W - 70; r(sx, 18, 16, 20, p.sun); r(sx - 2, 20, 20, 16, p.sun); r(sx + 4, 22, 8, 10, '#ffffff'); }
  if (p.moon) { r(W - 70, 18, 14, 16, '#f0ecd8'); r(W - 72, 20, 18, 12, '#f0ecd8'); r(W - 66, 20, 10, 12, p.sky[0]); }
  if (v.mood === 'mist' || v.mood === 'undersea') {
    for (let i = 0; i < 24; i++) if ((i * 7 + tt) % 9 < 6) r((i * 53) % W, (i * 31) % Math.max(1, hz - 20), 1, 1, v.mood === 'mist' ? '#d8d0f0' : '#7ab8e0');
  }
  // 해저: 위에서 내려오는 빛줄기
  if (v.mood === 'undersea') for (let i = 0; i < 4; i++) {
    const x0 = 40 + i * 120 + Math.sin(t * 0.01 + i) * 6;
    for (let y = 0; y < H; y += 2) r(x0 + y * 0.35, y, 14, 2, 'rgba(180,230,255,0.08)');
  }
  // 구름 (하늘섬은 많이, 해저 · 밤에는 없음)
  if (v.mood !== 'undersea') for (const [cx, cy] of v.clouds) {
    const x = ((cx * CELL + t * 0.08) % (W + 80)) - 40;
    for (let i = 0; i < 3; i++) {
      if (v.mood === 'mist') { r(x + i * TILE, cy * CELL + 8, TILE, 4, '#4e4668'); continue; }
      tile(T.cloud[i], x + i * TILE, cy * CELL);
    }
  }

  // ── 먼 풍경: 섬 실루엣, 분위기별 산
  for (const [fx, fw, fh] of v.farIslands) {
    if (v.mood === 'sky' || v.mood === 'undersea') continue;
    for (let s = 0; s < fh; s += 2) r(fx - fw / 2 + s, hz - fh + s, fw - s * 2, 2, p.far);
  }
  if (v.mood === 'snow' || v.mood === 'volcano' || v.mood === 'jungle') {
    // 큰 산: 계단 삼각형. 겨울은 눈 모자, 화산 · 밀림은 연기
    const mx = v.mood === 'snow' ? W * 0.32 : W * 0.25, mh = v.mood === 'snow' ? 96 : 78, mw = 200;
    for (let s = 0; s < mh; s += 2) {
      const half = (mw / 2) * (s / mh);
      r(mx - half, hz - mh + s, half * 2, 2, v.mood === 'snow' ? '#7890a8' : '#4a3a3a');
      if (v.mood === 'snow' && s < mh * 0.35) r(mx - half, hz - mh + s, half * 2, 2, '#f4f8fa');
    }
    if (v.mood !== 'snow') for (let i = 0; i < 5; i++) {
      const k = (tt + i * 3) % 15, sy = hz - mh - 6 - k * 4;
      r(mx - 6 + Math.sin(i + k * 0.4) * 6, sy, 12 + k, 8, v.mood === 'volcano' ? '#5a4a52' : '#a8b8a8');
    }
    if (v.mood === 'volcano') { r(mx - 8, hz - mh - 2, 16, 4, '#f06030'); r(mx - 4, hz - mh - 4, 8, 2, '#ffd060'); }
  }

  // ── 바다 (하늘섬은 구름 바다, 해저는 물 그대로)
  if (v.mood === 'sky') {
    const cy = v.landRow * CELL + 10;
    r(0, cy, W, H - cy, '#ffffff');
    for (let x = -20; x < W; x += 36) { const b = ((x + tt * 2) % 6); r(x + b, cy - 8, 40, 10, '#ffffff'); r(x + b, cy - 2, 40, 3, '#e4f0fa'); }
  } else if (v.mood !== 'undersea') {
    r(0, hz, W, H - hz, p.sea[0]); r(0, hz, W, 2, '#d8f0f8'); r(0, hz + (H - hz) * 0.5, W, H, p.sea[1]);
    for (let y = hz + 6, row = 0; y < H; y += 6, row++) for (let i = 0; i < W / 24 + 1; i++) {
      const wx = (i * 24 + row * 9 + tt * (row % 2 ? 1 : 2)) % (W + 12) - 6;
      r(wx, y, 5, 1, v.mood === 'mist' ? '#4a5878' : row % 2 ? '#7cc8ec' : '#b8e8f4');
    }
  }

  // 밀림 · 꽃의 나라: 땅 뒤로 겹겹이 선 나무 그림자
  if (v.mood === 'jungle' || v.mood === 'blossom') {
    const col = v.mood === 'jungle' ? '#3f7a58' : '#d890a8';
    for (let x = v.landX * CELL; x < W; x += 15) {
      const hh = 20 + ((x * 7) % 23);
      const y = v.landRow * CELL - hh;
      r(x + 3, y - 3, 12, 4, INK); r(x, y, 18, hh + 4, INK);
      r(x + 4, y - 2, 10, 3, col); r(x + 1, y + 1, 16, hh + 4, col);
    }
  }
  // ── 앞쪽 땅 (하늘섬은 구름 위에 뜬 섬)
  const land = v.mood === 'snow' ? T.snow : v.mood === 'desert' || v.mood === 'undersea' ? T.sand : T.grass;
  const cols = v.tops.length;
  for (let x = v.landX; x < cols; x++) {
    const top = v.tops[x];
    const lowerL = x === v.landX || v.tops[x - 1] > top, lowerR = x === cols - 1 ? false : v.tops[x + 1] > top;
    const beach = x < v.landX + 2 && v.mood !== 'snow' && v.mood !== 'sky' ? T.sand : land;
    tile(pick(beach, lowerL, lowerR), x * CELL, top * CELL);
    const bottom = v.mood === 'sky' ? v.landRow + 2 : Math.ceil(H / CELL);
    for (let y = top + 1; y < bottom; y++) {
      const exposedL = x === v.landX || v.tops[x - 1] > y, exposedR = x < cols - 1 && v.tops[x + 1] > y;
      tile(pick(y === bottom - 1 && v.mood === 'sky' ? T.soilBottom : T.soil, exposedL, exposedR), x * CELL, y * CELL);
    }
  }
  if (v.mood === 'sky') {
    // 섬 아래 구름 띠
    const y = (v.landRow + 2) * CELL - 6;
    for (let x = v.landX * CELL - 10; x < W; x += 30) r(x + (tt % 4), y, 34, 10, '#ffffff');
  }

  // ── 잔교와 배
  const ground = v.landRow * CELL;
  if (v.mood !== 'sky' && v.mood !== 'undersea' && v.mood !== 'blossom') {
    for (let i = 3; i >= 1; i--) tile(i === 3 ? T.plank.left : T.plank.mid, (v.landX - i) * CELL, ground);
    for (let i = 3; i >= 1; i -= 2) { r((v.landX - i) * CELL + 7, ground + 14, 4, 24, INK); r((v.landX - i) * CELL + 8, ground + 14, 2, 24, '#6a4426'); }
  }
  if (v.mood !== 'undersea' && v.mood !== 'sky') drawBoat(r, v.boatX + (v.sailing ? Math.sin(t * 0.01) * 20 : 0), hz + 34 + (tt % 4 < 2 ? 0 : 1), v.mood === 'mist');

  // ── 집 · 기지 · 나무
  const roofs = ROOFS[v.mood];
  for (const hs of v.houses) {
    const top = v.tops[hs.x];
    if (v.mood === 'desert') drawDome(r, hs.x * CELL, top * CELL, hs.w * CELL, hs.h * CELL);
    else if (v.mood === 'undersea') drawBubbleHouse(r, hs.x * CELL, top * CELL, hs.w * CELL, hs.h * CELL, t);
    else drawHouse(r, hs.x * CELL, top * CELL, hs.w * CELL, hs.h * CELL, roofs[hs.roof % roofs.length], v.mood === 'mist');
  }
  if (v.base) drawFlagTower(r, (cols - 2) * CELL - 4, v.tops[cols - 2] * CELL);
  for (const [x, big] of v.trees) drawTree(tile, r, v.mood, x * CELL, v.tops[x] * CELL, big);
  for (const x of v.tufts) {
    const g = v.tops[x] * CELL;
    if (v.mood === 'undersea' || v.mood === 'sky') continue;
    if (v.mood === 'snow' || v.mood === 'desert' || v.mood === 'volcano' || v.mood === 'mist') { r(x * CELL + 5, g - 4, 8, 4, INK); r(x * CELL + 6, g - 3, 6, 3, v.mood === 'snow' ? '#f4f8fa' : '#9a8a7a'); continue; }
    r(x * CELL + 4, g - 5, 1, 5, '#3f8a4a'); r(x * CELL + 8, g - 7, 1, 7, '#3f8a4a'); r(x * CELL + 12, g - 4, 1, 4, '#3f8a4a');
    r(x * CELL + 7, g - 9, 3, 3, (x % 3) ? '#f6c744' : '#f07890');
  }
  if (v.mood === 'undersea') for (let x = 1; x < cols; x += 3) drawCoral(r, x * CELL + 4, v.tops[x] * CELL, x);

  // ── 날씨 입자: 눈 · 꽃잎 · 거품 · 안개 · 갈매기
  if (v.mood === 'snow') for (let i = 0; i < 60; i++) {
    const x = (i * 37 + Math.sin(t * 0.02 + i) * 8) % W, y = (i * 23 + t * (0.3 + (i % 3) * 0.15)) % H;
    r(x, y, i % 4 === 0 ? 2 : 1, i % 4 === 0 ? 2 : 1, '#ffffff');
  }
  if (v.mood === 'blossom') for (let i = 0; i < 26; i++) {
    const x = (W - ((i * 41 + t * (0.25 + (i % 3) * 0.1)) % (W + 20))), y = (i * 29 + t * 0.18 + Math.sin(t * 0.03 + i) * 6) % H;
    r(x, y, 2, 1, '#f8c0d0'); r(x + 1, y + 1, 1, 1, '#e890a8');
  }
  if (v.mood === 'undersea') for (let i = 0; i < 22; i++) {
    const x = (i * 47 + Math.sin(t * 0.03 + i) * 3) % W, y = H - ((i * 31 + t * (0.2 + (i % 3) * 0.1)) % H);
    r(x, y, 3, 3, '#a8e0f8'); r(x + 1, y + 1, 1, 1, '#0c3a6a');
  }
  if (v.mood === 'mist') for (let i = 0; i < 3; i++) {
    const y = hz - 10 + i * 26, x = ((t * (0.1 + i * 0.05)) % (W + 200)) - 200;
    r(x, y, 260, 8, 'rgba(180,170,210,0.18)'); r(x + 300, y + 4, 200, 6, 'rgba(180,170,210,0.14)');
  }
  if (v.mood === 'jungle' || v.mood === 'volcano') r(0, 0, W, H, v.mood === 'jungle' ? 'rgba(120,180,80,0.08)' : 'rgba(240,120,60,0.08)');
  if (v.mood === 'harbor' || v.mood === 'blossom' || v.mood === 'desert') for (let i = 0; i < 3; i++) {
    const gx = ((i * 140 + t * 0.4) % (W + 40)) - 20, gy = 40 + i * 18 + (tt + i) % 3;
    const wing = (tt + i) % 4 < 2;
    r(gx, gy, 3, 1, '#ffffff'); r(gx + 4, gy, 3, 1, '#ffffff'); r(gx + 3, gy + 1, 1, 1, '#ffffff');
    if (wing) { r(gx - 1, gy - 1, 1, 1, '#ffffff'); r(gx + 7, gy - 1, 1, 1, '#ffffff'); }
  }
}

const pick = (set: Top, lowerL: boolean, lowerR: boolean) => lowerL ? set.left : lowerR ? set.right : set.mid;
type R = (x: number, y: number, w: number, h: number, c: string) => void;

function drawHouse(r: R, x: number, ground: number, w: number, h: number, [roof, shade]: [string, string], dark: boolean) {
  const top = ground - h + 2, floor = ground + 2;
  r(x + 1, top, w - 2, floor - top, INK);
  r(x + 2, top + 1, w - 4, floor - top - 1, dark ? '#6a5e78' : '#f8ecc0');
  r(x + w - 7, top + 1, 5, floor - top - 1, dark ? '#544a62' : '#dcc890');
  const cols = Math.floor(w / CELL);
  const door = Math.floor(cols / 2);
  for (let c = 0; c < cols; c++) for (let row = 1; row * CELL <= h - 6; row++) {
    const wx = x + c * CELL + 5, wy = ground - row * CELL + 4;
    if (c === door && row === 1) {
      r(wx - 1, wy - 2, 10, CELL - 2, INK); r(wx, wy - 1, 8, CELL - 3, '#8a5a34'); r(wx + 6, wy + 6, 1, 1, '#f6c744');
      continue;
    }
    const lit = dark ? '#f6c744' : '#58a8dc';
    r(wx - 1, wy - 1, 10, 10, INK); r(wx, wy, 8, 8, lit); if (!dark) r(wx, wy, 3, 3, '#b4e4f8'); r(wx + 3, wy, 1, 8, INK); r(wx, wy + 3, 8, 1, INK);
  }
  for (let s = 0; s < 3; s++) {
    const inset = s * Math.max(5, Math.floor(w / 7)), ry = top - 8 - s * 7;
    r(x - 5 + inset, ry, w + 10 - inset * 2, 8, INK);
    r(x - 4 + inset, ry + 1, w + 8 - inset * 2, 6, roof);
    r(x - 4 + inset, ry + 5, w + 8 - inset * 2, 2, shade);
  }
  r(x + w - 16, top - 26, 7, 10, INK); r(x + w - 15, top - 25, 5, 8, '#a85a3c');
  if (!dark) for (let i = 0; i < 3; i++) r(x + w - 14 + i, top - 32 - i * 4, 3, 3, '#e8eef4');
}

function drawDome(r: R, x: number, ground: number, w: number, h: number) {
  const top = ground - h + 6, floor = ground + 2;
  r(x + 1, top, w - 2, floor - top, INK); r(x + 2, top + 1, w - 4, floor - top - 1, '#ecd4a0'); r(x + w - 7, top + 1, 5, floor - top - 1, '#d0b47c');
  for (let s = 0; s < 4; s++) { const half = (w / 2 - 4) * Math.cos((s / 4) * 1.2); r(x + w / 2 - half, top - 6 - s * 4, half * 2, 5, s === 0 ? INK : '#f4e4c0'); }
  r(x + w / 2 - 4, floor - 14, 8, 12, INK); r(x + w / 2 - 3, floor - 13, 6, 11, '#6a4426');
  r(x + 5, top + 6, 6, 6, INK); r(x + w - 12, top + 6, 6, 6, INK);
}

function drawBubbleHouse(r: R, x: number, ground: number, w: number, h: number, t: number) {
  drawHouse(r, x, ground, w, h, ['#58c8d8', '#3a98a8'], false);
  // 집을 덮는 거품 막: 땅에 붙은 반원
  const cx = x + w / 2, rad = Math.max(w / 2 + 12, h + 34);
  for (let a = 0; a <= 72; a++) {
    if ((a + Math.floor(t / 8)) % 9 === 0) continue;
    const ang = (a / 72) * Math.PI;
    r(cx + Math.cos(ang) * rad, ground + 2 - Math.sin(ang) * rad, 2, 2, 'rgba(200,240,255,0.75)');
  }
}

function drawCoral(r: R, x: number, ground: number, k: number) {
  const c = ['#f07890', '#f0a040', '#c070d0'][k % 3];
  for (let i = 0; i < 4; i++) r(x + i * 3, ground - 6 - ((k + i) % 3) * 4, 2, 8 + ((k + i) % 3) * 4, c);
}

function drawTree(tile: (i: number, x: number, y: number) => void, r: R, mood: Mood, x: number, ground: number, big: boolean) {
  if (mood === 'desert') { tile(T.cactus, x, ground - CELL); return; }
  if (mood === 'snow') { tile(T.pine, x, ground - CELL); r(x + 6, ground - 16, 6, 2, '#ffffff'); return; }
  if (mood === 'mist' || mood === 'volcano') { tile(T.trunk, x, ground - CELL * 2); tile(T.trunkFoot, x, ground - CELL); return; }
  if (mood === 'blossom') {
    tile(T.trunk, x, ground - CELL * 2); tile(T.trunkFoot, x, ground - CELL);
    const cx = x + 9, cy = ground - CELL * 2 - 6;
    for (const [dx, dy, s] of [[-12, 0, 14], [0, -8, 16], [8, 0, 14], [-4, 4, 16]] as const) { r(cx + dx - s / 2, cy + dy - s / 2, s, s, INK); }
    for (const [dx, dy, s] of [[-12, 0, 12], [0, -8, 14], [8, 0, 12], [-4, 4, 14]] as const) { r(cx + dx - s / 2, cy + dy - s / 2, s, s, '#f4b8c8'); r(cx + dx - s / 2 + 2, cy + dy - s / 2 + 2, 3, 3, '#fce0e8'); }
    return;
  }
  if (big) {
    for (let i = 0; i < 3; i++) { tile(T.bigTop[i], x - CELL + i * CELL, ground - CELL * 5); tile(T.bigMid[i], x - CELL + i * CELL, ground - CELL * 4); tile(T.bigLow[i], x - CELL + i * CELL, ground - CELL * 3); }
    tile(T.bigTrunk, x, ground - CELL * 2); tile(T.bigTrunkFoot, x, ground - CELL);
    return;
  }
  tile(T.treeTop, x, ground - CELL * 4); tile(T.treeMid, x, ground - CELL * 3); tile(T.trunk, x, ground - CELL * 2); tile(T.trunkFoot, x, ground - CELL);
}

function drawBoat(r: R, x: number, y: number, dark: boolean) {
  const hull = dark ? '#3a2a30' : '#9c6a3c', sail = dark ? '#8a8098' : '#f8f0d8';
  r(x + 18, y - 34, 2, 34, '#6a4426');
  r(x + 21, y - 32, 16, 22, INK); r(x + 22, y - 31, 14, 20, sail); r(x + 22, y - 22, 14, 2, dark ? '#5a4a60' : '#d8483c');
  r(x + 4, y - 26, 13, 16, INK); r(x + 5, y - 25, 12, 14, sail);
  r(x, y, 44, 3, INK); r(x + 1, y, 42, 2, '#d8a868'); r(x + 3, y + 3, 38, 5, INK); r(x + 4, y + 3, 36, 4, hull);
  r(x + 2, y + 9, 40, 1, '#d8f0f8');
}

function drawFlagTower(r: R, x: number, ground: number) {
  const top = ground - 64;
  r(x, top, 22, ground - top + 2, INK); r(x + 1, top + 1, 20, ground - top, '#eef2f6'); r(x + 1, top + 10, 20, 4, '#2a4a8a');
  for (let i = 0; i < 22; i += 6) r(x + i, top - 4, 4, 4, INK);
  r(x + 10, top - 26, 2, 22, '#6a4426'); r(x + 12, top - 26, 14, 9, INK); r(x + 13, top - 25, 12, 7, '#f4f8fa'); r(x + 13, top - 22, 12, 2, '#2a4a8a');
  r(x + 7, top + 20, 8, 8, INK); r(x + 8, top + 21, 6, 6, '#58a8dc');
}
