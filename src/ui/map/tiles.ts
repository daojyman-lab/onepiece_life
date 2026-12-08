// 섬 지도가 쓰는 Kenney 타일(16×16, CC0)의 이름표. 그림 파일과 출처는 src/assets/tiles/README.md.
// 칸 번호는 시트 왼쪽 위에서 오른쪽으로 센다 (줄 × 열 수 + 칸).

export const TILE = 16;

export type SheetId = 'town' | 'urban' | 'sea';

/** 시트마다 가로 칸 수 */
export const SHEET_COLS: Record<SheetId, number> = { town: 12, urban: 27, sea: 7 };

/** 한 칸: [시트, 칸 번호] */
export type TileRef = readonly [SheetId, number];

const town = (i: number): TileRef => ['town', i];
const urban = (row: number, col: number): TileRef => ['urban', row * 27 + col];
const sea = (i: number): TileRef => ['sea', i];

/** 아홉 칸 테두리: 왼위 · 위 · 오른위 / 왼 · 가운데 · 오른 / 왼아래 · 아래 · 오른아래 */
export type Nine = readonly [TileRef, TileRef, TileRef, TileRef, TileRef, TileRef, TileRef, TileRef, TileRef];
const nine = (f: (r: number, c: number) => TileRef, r0: number, c0: number): Nine =>
  [f(r0, c0), f(r0, c0 + 1), f(r0, c0 + 2), f(r0 + 1, c0), f(r0 + 1, c0 + 1), f(r0 + 1, c0 + 2), f(r0 + 2, c0), f(r0 + 2, c0 + 1), f(r0 + 2, c0 + 2)] as const;

export const T = {
  // ── 땅 (Tiny Town)
  grass: town(0), grassTuft: town(1), grassFlower: town(2), stepStone: town(43),
  /** 흙길: 풀밭 위에 아홉 칸으로 깐다 */
  dirt: nine((r, c) => town(r * 12 + c), 1, 0),
  // ── 나무 (Tiny Town)
  pine: town(4), pineAutumn: town(3), bush: town(5), tree: town(16), treeAutumn: town(15),
  sapling: town(28), saplingAutumn: town(27), mushroom: town(29),
  // ── 집 (Tiny Town): 지붕 두 줄 + 벽 한 줄
  roofRed: [[town(52), town(53), town(54)], [town(64), town(65), town(66)]] as const,
  roofGray: [[town(48), town(49), town(50)], [town(60), town(61), town(62)]] as const,
  wallWood: { left: town(72), mid: town(73), right: town(75), window: town(84), door: town(85) },
  wallStone: { left: town(76), mid: town(77), right: town(79), window: town(88), door: town(89) },
  // ── 울타리 · 성벽 (Tiny Town)
  fence: { left: town(80), mid: town(81), right: town(82) },
  sign: town(83), well: town(104), log: town(106), barrel: town(130), bucket: town(131),
  rampart: nine((r, c) => town(96 + r * 12 + c), 0, 0),
  battlement: { left: town(99), mid: town(100), right: town(102) },
  // ── 항구 · 광장 (RPG Urban)
  quay: nine(urban, 6, 8),
  plaza: nine(urban, 3, 8),
  pavement: urban(1, 9),
  lampTop: urban(6, 7), lampFoot: urban(7, 7),
  bench: urban(10, 0), crate: urban(10, 4), crateOpen: urban(10, 3),
  // ── 바다 (Roguelike RPG Pack)
  water: sea(0), water2: sea(1), sand: sea(2), planks: sea(3), stone: sea(4), planks2: sea(5),
} as const;
