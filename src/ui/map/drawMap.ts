// 섬 지도 그리기(횡스크롤): 땅 · 나무 · 집을 긴 그림 한 장에 미리 그려 두고, 매 장면마다 카메라가 보는 부분만 잘라 그린다.
// 배경(하늘 · 먼 풍경 · 구름)은 카메라보다 느리게 움직여 깊이를 낸다. 정수 배율로만 키운다.
import tilesURL from '../../assets/tiles/kenney-pixel-platformer.png';
import bgURL from '../../assets/tiles/kenney-pixel-platformer-backgrounds.png';
import { bodySprite, type Who } from '../pixel/pixelArt';
import { LAND_TOP, SEA_TOP, type House, type IslandStrip } from './islandMap';
import { BG, BG_COLS, BG_TILE, SHEET_COLS, TILE } from './tiles';

export interface Sheets { tiles: HTMLImageElement; bg: HTMLImageElement }
let sheets: Promise<Sheets> | null = null;

const loadImage = (src: string) => new Promise<HTMLImageElement>((ok, fail) => {
  const img = new Image();
  img.onload = () => ok(img);
  img.onerror = () => fail(new Error(`타일 시트를 불러오지 못했다: ${src}`));
  img.src = src;
});

/** 시트 둘을 한 번만 불러 둔다 */
export function loadSheets(): Promise<Sheets> {
  sheets ??= Promise.all([loadImage(tilesURL), loadImage(bgURL)]).then(([tiles, bg]) => ({ tiles, bg }));
  return sheets;
}

const tile = (ctx: CanvasRenderingContext2D, img: HTMLImageElement, i: number, x: number, y: number) =>
  ctx.drawImage(img, (i % SHEET_COLS) * TILE, Math.floor(i / SHEET_COLS) * TILE, TILE, TILE, x, y, TILE, TILE);

const ROOF: Record<House['roof'], [string, string]> = {
  red: ['#c8503c', '#8c3226'], blue: ['#3c6cb0', '#284a80'], green: ['#4f8a4a', '#355e32'], brown: ['#9c5f33', '#6a4426'],
};
const INK = '#2c170b';

/** 집: 벽 · 창 · 계단식 지붕 (Kenney 묶음에 집이 없어 코드로 그린다) */
function drawHouse(ctx: CanvasRenderingContext2D, hs: House) {
  const x = hs.x * TILE, w = hs.w * TILE, floor = LAND_TOP * TILE + 2, top = (LAND_TOP - hs.h) * TILE;
  const r = (px: number, py: number, rw: number, rh: number, c: string) => { ctx.fillStyle = c; ctx.fillRect(px, py, rw, rh); };
  r(x + 1, top, w - 2, floor - top, INK);
  r(x + 2, top + 1, w - 4, floor - top - 1, '#f8ecc0');
  r(x + w - 8, top + 1, 6, floor - top - 1, '#dcc890');                 // 오른쪽 그늘
  for (let c = 0; c < hs.w; c++) {
    if (c === hs.door) continue;
    for (let row = 1; row < hs.h + 1; row++) {
      if (row === 1 && hs.h > 2 && c % 2 === 1) continue;
      const wx = x + c * TILE + 5, wy = (LAND_TOP - row) * TILE + 4;
      if (wy < top + 3) continue;
      r(wx - 1, wy - 1, 10, 10, INK); r(wx, wy, 8, 8, '#58a8dc'); r(wx, wy, 3, 3, '#b4e4f8'); r(wx + 3, wy, 1, 8, INK); r(wx, wy + 3, 8, 1, INK);
    }
  }
  // 지붕: 처마가 벽보다 한 칸씩 나오고, 세 단으로 좁아진다
  const [roof, shade] = ROOF[hs.roof];
  for (let s = 0; s < 3; s++) {
    const inset = s * Math.max(6, Math.floor(w / 7)), ry = top - 8 - s * 8;
    r(x - 6 + inset, ry, w + 12 - inset * 2, 9, INK);
    r(x - 5 + inset, ry + 1, w + 10 - inset * 2, 7, roof);
    r(x - 5 + inset, ry + 6, w + 10 - inset * 2, 2, shade);
  }
  // 굴뚝
  r(x + w - 18, top - 30, 8, 12, INK); r(x + w - 17, top - 29, 6, 10, '#a85a3c');
}

/** 해군 기지: 낮은 담 · 흰 본관 · 깃대 */
function drawBase(ctx: CanvasRenderingContext2D, bx: number, bw: number) {
  const r = (px: number, py: number, rw: number, rh: number, c: string) => { ctx.fillStyle = c; ctx.fillRect(px, py, rw, rh); };
  const x = bx * TILE, w = bw * TILE, floor = LAND_TOP * TILE + 2;
  // 담: 두 칸 높이, 위에 톱니
  const wallTop = floor - TILE * 1.5;
  r(x, wallTop, w, floor - wallTop, INK); r(x + 1, wallTop + 1, w - 2, floor - wallTop - 1, '#9aa3b5');
  for (let i = 0; i < w; i += 12) { r(x + i, wallTop - 6, 7, 7, INK); r(x + i + 1, wallTop - 5, 5, 6, '#b8c0ce'); }
  for (let i = 6; i < w; i += 18) r(x + i, wallTop + 8, 10, 1, '#7a8496');
  // 본관: 가운데 여덟 칸, 네 칸 높이
  const hw = 8 * TILE, hx = x + (w - hw) / 2, htop = (LAND_TOP - 4) * TILE;
  r(hx, htop, hw, floor - htop, INK); r(hx + 1, htop + 1, hw - 2, floor - htop - 1, '#eef2f6');
  r(hx + 1, htop + 14, hw - 2, 5, '#2a4a8a');
  r(hx - 4, htop - 6, hw + 8, 7, INK); r(hx - 3, htop - 5, hw + 6, 5, '#f4f8fa');
  for (let c = 0; c < 8; c++) for (const row of [2, 3]) {
    if (c === 3 || c === 4) continue;
    const wx = hx + c * TILE + 5, wy = (LAND_TOP - row) * TILE + 6;
    r(wx - 1, wy - 1, 10, 9, INK); r(wx, wy, 8, 7, '#58a8dc'); r(wx, wy, 3, 2, '#b4e4f8');
  }
  // 깃대와 깃발 (흰 바탕에 푸른 띠)
  const px = hx + hw / 2;
  r(px, htop - 46, 2, 40, '#6a4426');
  r(px + 2, htop - 46, 18, 12, INK); r(px + 3, htop - 45, 16, 10, '#f4f8fa'); r(px + 3, htop - 41, 16, 2, '#2a4a8a');
}

/** 땅 · 집 · 소품을 긴 그림 한 장으로 */
export function renderStrip(m: IslandStrip, sh: Sheets): HTMLCanvasElement {
  const c = document.createElement('canvas');
  c.width = m.w * TILE; c.height = m.h * TILE;
  const ctx = c.getContext('2d')!;
  ctx.imageSmoothingEnabled = false;
  for (const hs of m.houses) drawHouse(ctx, hs);
  if (m.base) drawBase(ctx, m.base.x, m.base.w);
  for (let y = 0; y < m.h; y++) for (let x = 0; x < m.w; x++) {
    const g = m.ground[y * m.w + x];
    if (g !== null) tile(ctx, sh.tiles, g, x * TILE, y * TILE);
  }
  // 잔교 기둥
  for (let x = 0; x < m.w; x++) if (m.cols[x].kind === 'pier' && x % 2 === 0) {
    ctx.fillStyle = INK; ctx.fillRect(x * TILE + 7, LAND_TOP * TILE + 14, 5, TILE * 2);
    ctx.fillStyle = '#6a4426'; ctx.fillRect(x * TILE + 8, LAND_TOP * TILE + 14, 3, TILE * 2);
  }
  for (let y = 0; y < m.h; y++) for (let x = 0; x < m.w; x++) {
    const p = m.props[y * m.w + x];
    if (p !== null) tile(ctx, sh.tiles, p, x * TILE, y * TILE);
  }
  return c;
}

export interface MapMarker { who: Who; at: 'town' | 'pier' }

/** 카메라(camX, 낮은 해상도 px)가 보는 화면을 그린다. 낮은 해상도 캔버스(폭 vw) 기준 */
export function drawStripView(ctx: CanvasRenderingContext2D, sh: Sheets, m: IslandStrip, strip: HTMLCanvasElement,
  camX: number, vw: number, t: number, marker: MapMarker | null) {
  const H = m.h * TILE;
  ctx.imageSmoothingEnabled = false;
  // 배경: 하늘 → 먼 풍경(0.35배 속도) → 구름(0.6배 속도)
  const bg = BG[m.theme];
  const bgTile = (i: number, x: number, y: number) =>
    ctx.drawImage(sh.bg, (i % BG_COLS) * BG_TILE, Math.floor(i / BG_COLS) * BG_TILE, BG_TILE, BG_TILE, x, y, BG_TILE, BG_TILE);
  const horizon = (SEA_TOP - 1) * TILE - BG_TILE;               // 먼 풍경 줄의 위쪽
  const far = Math.floor(camX * 0.35);
  for (let x = -(far % BG_TILE) - BG_TILE; x < vw + BG_TILE; x += BG_TILE) {
    for (let y = horizon - BG_TILE; y > -BG_TILE; y -= BG_TILE) bgTile(bg.sky, x, y);
    const k = Math.floor((x + far) / BG_TILE);
    bgTile(bg.far[((k % 2) + 2) % 2], x, horizon);
    for (let y = horizon + BG_TILE; y < H; y += BG_TILE) bgTile(bg.ground, x, y);
  }
  for (const [cx, cy] of m.clouds) {
    const px = Math.round(cx * TILE - camX * 0.6 + t * 0.05) % (m.w * TILE);
    for (let i = 0; i < 3; i++) {
      const x = px + i * TILE;
      if (x > -TILE && x < vw) {
        const i3 = [153, 154, 155][i];
        ctx.drawImage(sh.tiles, (i3 % SHEET_COLS) * TILE, Math.floor(i3 / SHEET_COLS) * TILE, TILE, TILE, x, cy * TILE, TILE, TILE);
      }
    }
  }
  // 땅
  const sx = Math.round(camX);
  ctx.drawImage(strip, sx, 0, vw, H, 0, 0, vw, H);
  // 물 반짝임
  if (Math.floor(t / 24) % 2 === 0) {
    ctx.fillStyle = '#e8f8ff';
    for (let x = 0; x < m.w; x++) {
      const k = m.cols[x].kind;
      if ((k === 'sea' || k === 'pier') && x % 3 === 0) {
        const px = x * TILE - sx + 6;
        if (px > -TILE && px < vw) ctx.fillRect(px, (SEA_TOP + 1) * TILE + (x % 2) * 6 + 4, 5, 1);
      }
    }
  }
  // 주인공
  if (marker) {
    const spot = m.spots[marker.at];
    const sp = bodySprite(marker.who, Math.floor(t / 20) % 2, null);   // 20×24
    const px = spot.x * TILE + TILE / 2 - 10 - sx, py = spot.row * TILE - 22;
    ctx.drawImage(sp, px, py);
    const bob = Math.floor(t / 15) % 2;
    ctx.fillStyle = INK; ctx.fillRect(px + 7, py - 8 + bob, 6, 5);
    ctx.fillStyle = '#f6c744'; ctx.fillRect(px + 8, py - 7 + bob, 4, 3); ctx.fillRect(px + 9, py - 4 + bob, 2, 1);
  }
}

/** 구역 이름표: 키운 뒤의 캔버스에 또렷한 글씨로 (Galmuri11은 12px의 정수배에서만 또렷하다) */
export function drawZoneLabels(ctx: CanvasRenderingContext2D, m: IslandStrip, camX: number, scale: number) {
  const k = scale;
  ctx.font = `${12 * k}px 'Galmuri11', sans-serif`;
  ctx.textBaseline = 'middle';
  for (const z of m.zones) {
    const tw = Math.ceil(ctx.measureText(z.label).width) + 12 * k;
    const x = Math.round(((z.x + z.w / 2) * TILE - camX) * scale - tw / 2), top = 6 * k;
    if (x + tw < 0 || x > ctx.canvas.width) continue;
    ctx.fillStyle = INK; ctx.fillRect(x - 2 * k, top - 2 * k, tw + 4 * k, 22 * k);
    ctx.fillStyle = '#9c5f33'; ctx.fillRect(x, top, tw, 18 * k);
    ctx.fillStyle = '#4b2a17'; ctx.fillRect(x + 2 * k, top + 2 * k, tw - 4 * k, 14 * k);
    ctx.fillStyle = '#f8e8b8'; ctx.fillText(z.label, x + 6 * k, top + 9 * k);
  }
  ctx.textBaseline = 'alphabetic';
}
