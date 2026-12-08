// 섬 풍경이 쓰는 Kenney Pixel Platformer 타일(18×18, CC0)의 이름표. 그림 파일과 출처는 src/assets/tiles/README.md.
// 칸 번호는 시트 왼쪽 위에서 오른쪽으로 센다 (줄 × 20 + 칸).

export const TILE = 18;
export const SHEET_COLS = 20;
export const SHEET_TILES = 20 * 9;

/** 땅 윗면: 왼끝 · 가운데 · 오른끝 */
export interface Top { left: number; mid: number; right: number }

export const T = {
  grass: { left: 21, mid: 22, right: 23 } as Top,
  sand: { left: 61, mid: 62, right: 63 } as Top,
  snow: { left: 101, mid: 102, right: 103 } as Top,
  /** 흙 속과 맨 아랫줄(아래 테두리 있음) */
  soil: { left: 120, mid: 122, right: 123 } as Top,
  soilBottom: { left: 140, mid: 142, right: 143 } as Top,
  plank: { left: 48, mid: 49, right: 50 } as Top,
  // 나무: 작은 나무(잎 두 줄 + 줄기 두 줄), 큰 나무(잎 세 칸 폭 세 줄 + 줄기)
  treeTop: 36, treeMid: 76, trunk: 116, trunkFoot: 136,
  bigTop: [17, 18, 19], bigMid: [37, 38, 39], bigLow: [57, 58, 59], bigTrunk: 117, bigTrunkFoot: 137,
  pine: 126, cactus: 127,
  cloud: [153, 154, 155],
} as const;
