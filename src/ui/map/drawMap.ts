// 섬 지도 그리기: 타일 시트 셋을 불러 16px 칸을 깔고, 구역 이름표와 주인공을 얹는다. 정수 배율로만 키운다.
import townURL from '../../assets/tiles/kenney-tiny-town.png';
import urbanURL from '../../assets/tiles/kenney-rpg-urban.png';
import seaURL from '../../assets/tiles/kenney-roguelike-sea.png';
import { bodySprite, type Who } from '../pixel/pixelArt';
import type { IslandMap } from './islandMap';
import { SHEET_COLS, TILE, type SheetId, type TileRef } from './tiles';

const URLS: Record<SheetId, string> = { town: townURL, urban: urbanURL, sea: seaURL };
let sheets: Promise<Record<SheetId, HTMLImageElement>> | null = null;

/** 시트 셋을 한 번만 불러 둔다 */
export function loadSheets(): Promise<Record<SheetId, HTMLImageElement>> {
  sheets ??= Promise.all((Object.keys(URLS) as SheetId[]).map((id) => new Promise<[SheetId, HTMLImageElement]>((ok, fail) => {
    const img = new Image();
    img.onload = () => ok([id, img]);
    img.onerror = () => fail(new Error(`타일 시트를 불러오지 못했다: ${id}`));
    img.src = URLS[id];
  }))).then((xs) => Object.fromEntries(xs) as Record<SheetId, HTMLImageElement>);
  return sheets;
}

const THEME_TINT: Record<IslandMap['theme'], string | null> = {
  temperate: null, autumn: null, snow: 'rgba(236, 244, 255, 0.38)', desert: 'rgba(240, 200, 120, 0.22)',
};

export interface MapMarker { who: Who; at: 'town' | 'pier' }

/** 지도 한 장을 낮은 해상도 캔버스에 그린다 (칸 하나 = 16px). t는 물결 · 걸음용 시간 */
export function drawIslandMap(ctx: CanvasRenderingContext2D, img: Record<SheetId, HTMLImageElement>, m: IslandMap, t: number, marker: MapMarker | null) {
  ctx.imageSmoothingEnabled = false;
  const put = (ref: TileRef, x: number, y: number) => {
    const [sheet, i] = ref, cols = SHEET_COLS[sheet];
    ctx.drawImage(img[sheet], (i % cols) * TILE, Math.floor(i / cols) * TILE, TILE, TILE, x * TILE, y * TILE, TILE, TILE);
  };
  const wave = Math.floor(t / 30) % 2;
  for (let y = 0; y < m.h; y++) for (let x = 0; x < m.w; x++) {
    const i = y * m.w + x;
    if (m.ground[i] === 'sea' || m.ground[i] === 'pier') put(m.ground[i] === 'sea' ? m.floor[i] : ['sea', 0], x, y);
    if (m.ground[i] !== 'sea') put(m.floor[i], x, y);
    // 물가의 흰 물결: 모래와 맞닿은 바다 칸 위쪽에 한 줄
    if (m.ground[i] === 'sea' && y > 0 && m.ground[i - m.w] === 'sand') {
      ctx.fillStyle = '#e8f8ff'; ctx.fillRect(x * TILE + (wave ? 2 : 0), y * TILE, TILE - 2, 1);
    }
  }
  for (let y = 0; y < m.h; y++) for (let x = 0; x < m.w; x++) {
    const o = m.over[y * m.w + x];
    if (o) put(o, x, y);
  }
  const tint = THEME_TINT[m.theme];
  if (tint) { ctx.fillStyle = tint; ctx.fillRect(0, 0, m.w * TILE, m.h * TILE); }

  if (marker) {
    const spot = m.spots[marker.at];
    const sp = bodySprite(marker.who, Math.floor(t / 20) % 2, null);   // 20×24
    const px = spot.x * TILE + TILE / 2 - 10, py = spot.y * TILE + TILE - 24;
    ctx.fillStyle = 'rgba(0,0,0,0.25)'; ctx.fillRect(px + 4, py + 22, 12, 3);
    ctx.drawImage(sp, px, py);
    // 머리 위 금빛 표시
    const bob = Math.floor(t / 15) % 2;
    ctx.fillStyle = '#2c170b'; ctx.fillRect(px + 7, py - 8 + bob, 6, 5);
    ctx.fillStyle = '#f6c744'; ctx.fillRect(px + 8, py - 7 + bob, 4, 3);
    ctx.fillStyle = '#f6c744'; ctx.fillRect(px + 9, py - 4 + bob, 2, 1);
  }
}

/** 구역 이름표: 키운 뒤의 캔버스 위에 또렷한 글씨로 그린다 */
export function drawZoneLabels(ctx: CanvasRenderingContext2D, m: IslandMap, scale: number) {
  // Galmuri11은 12px의 정수배에서만 또렷하다
  ctx.font = `${12 * scale}px 'Galmuri11', sans-serif`;
  const k = scale;
  ctx.textBaseline = 'middle';
  for (const z of m.zones) {
    const tw = Math.ceil(ctx.measureText(z.label).width) + 12 * k;
    const cx = (z.x + z.w / 2) * TILE * scale, y = z.y * TILE * scale - 6 * k;
    const x = Math.round(cx - tw / 2), top = Math.max(2 * k, Math.round(y - 9 * k));
    ctx.fillStyle = '#2c170b'; ctx.fillRect(x - 2 * k, top - 2 * k, tw + 4 * k, 22 * k);
    ctx.fillStyle = '#9c5f33'; ctx.fillRect(x, top, tw, 18 * k);
    ctx.fillStyle = '#4b2a17'; ctx.fillRect(x + 2 * k, top + 2 * k, tw - 4 * k, 14 * k);
    ctx.fillStyle = '#f8e8b8'; ctx.fillText(z.label, x + 6 * k, top + 9 * k);
  }
  ctx.textBaseline = 'alphabetic';
}
