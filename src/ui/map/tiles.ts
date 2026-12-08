// 섬 지도가 쓰는 Kenney Pixel Platformer 타일(18×18, CC0)의 이름표. 그림 파일과 출처는 src/assets/tiles/README.md.
// 칸 번호는 시트 왼쪽 위에서 오른쪽으로 센다 (줄 × 20 + 칸).

export const TILE = 18;
export const SHEET_COLS = 20;
export const SHEET_TILES = 20 * 9;

/** 배경 시트: 24×24, 가로 8칸. 0줄 하늘, 1줄 먼 풍경, 2줄 땅 */
export const BG_TILE = 24;
export const BG_COLS = 8;

/** 땅 윗면: 왼끝 · 가운데 · 오른끝 */
export interface Top { left: number; mid: number; right: number }

export const T = {
  // ── 땅 윗면과 속
  grass: { left: 21, mid: 22, right: 23 } as Top,
  sand: { left: 61, mid: 62, right: 63 } as Top,
  snow: { left: 101, mid: 102, right: 103 } as Top,
  /** 흙 속: 왼끝 · 가운데 · 오른끝 (맨 아랫줄은 아래 테두리가 있는 줄) */
  soil: { left: 120, mid: 122, right: 123 } as Top,
  soilBottom: { left: 140, mid: 142, right: 143 } as Top,
  // ── 물
  waterTop: 53, waterTop2: 33, water: 73,
  // ── 잔교 · 상자
  plank: { left: 48, mid: 49, right: 50 } as Top,
  crate: 26, box: 29,
  // ── 팻말 · 울타리 · 문 · 깃발
  sign: 86, signLeft: 84, signRight: 85,
  fence: 106, gate: 105,
  doorTop: 130, doorFoot: 150,
  flagTop: 111, flagTop2: 112, pole: 131,
  // ── 나무: 잎(위) · 줄기(아래). 작은 나무는 한 칸 폭, 큰 나무는 세 칸 폭
  treeTop: 36, treeMid: 76, trunk: 116, trunkFoot: 136,
  bigTop: [17, 18, 19], bigMid: [37, 38, 39], bigLow: [57, 58, 59], bigTrunk: 117, bigTrunkFoot: 137,
  // ── 풀 · 꽃
  sprout: 124, sprout2: 125, pine: 126, cactus: 127, mushroom: 128,
  // ── 하늘
  cloud: [153, 154, 155],
} as const;

/** 배경 테마별 칸 [하늘, 먼 풍경 둘, 땅] */
export const BG = {
  temperate: { sky: 0, far: [1 + 8, 0 + 8], ground: 0 + 16 },
  snow: { sky: 0, far: [3 + 8, 2 + 8], ground: 0 + 16 },
  desert: { sky: 4, far: [4 + 8, 5 + 8], ground: 4 + 16 },
} as const;
