// 섬 풍경: 섬의 분위기를 보여 주는 한 장짜리 픽셀 그림의 설계도. 조작하는 지도가 아니라 그림이다.
// 섬의 기후 이름으로 분위기(mood)를 고르고, 섬 이름을 시드로 집 · 나무 · 구름의 자리를 정한다 (같은 섬은 늘 같은 그림).
// DOM을 쓰지 않는다 (Node에서 시험한다). 그리기는 drawVista.ts.

export type Mood = 'harbor' | 'jungle' | 'snow' | 'desert' | 'blossom' | 'mist' | 'sky' | 'undersea' | 'volcano';

export interface VistaInput {
  island: string;
  /** 섬 기후의 이름 (data/climates.ts). 없으면 평범한 항구 마을 */
  climate?: string;
  /** 해군 기지가 보이는가 */
  base?: boolean;
  /** 배를 타고 떠나는 중인가 (그림 속 배가 바다 한가운데로 나간다) */
  sailing?: boolean;
}

export interface VistaHouse { x: number; w: number; h: number; roof: number }
export interface Vista {
  mood: Mood;
  /** 그림 크기 (낮은 해상도 px). 칸은 18px */
  w: number; h: number;
  /** 수평선 높이(px), 앞쪽 땅의 윗면 줄(칸), 땅이 시작하는 칸 */
  horizon: number; landRow: number; landX: number;
  /** 땅의 높이 차: 칸마다 윗면 줄 */
  tops: number[];
  houses: VistaHouse[];
  /** 나무 자리: [칸, 큰 나무인가] */
  trees: [number, boolean][];
  /** 풀꽃 · 돌 같은 작은 것이 놓인 칸 */
  tufts: number[];
  clouds: [number, number][];
  /** 먼 섬 실루엣: [가운데 x, 폭, 높이] */
  farIslands: [number, number, number][];
  boatX: number;
  base: boolean;
  sailing: boolean;
}

export const VISTA_COLS = 27;
export const VISTA_ROWS = 14;
export const CELL = 18;

/** 기후 이름 → 분위기 */
export function moodOf(climate: string | undefined): Mood {
  if (!climate) return 'harbor';
  if (/하늘/.test(climate) && !/매연/.test(climate)) return 'sky';
  if (/해저|바닷속/.test(climate)) return 'undersea';
  if (/불과 얼음|화산/.test(climate)) return 'volcano';
  if (/겨울|눈|얼음/.test(climate)) return 'snow';
  if (/사막|가뭄/.test(climate)) return 'desert';
  if (/밀림|숲|코끼리/.test(climate)) return 'jungle';
  if (/쇄국|꽃|정열/.test(climate)) return 'blossom';
  if (/마의|안개|밤|폐허|폭풍/.test(climate)) return 'mist';
  return 'harbor';
}

/** 섬 이름에서 나오는 작은 난수열 (mulberry32) */
function seeded(name: string) {
  let h = 2166136261;
  for (let i = 0; i < name.length; i++) { h ^= name.charCodeAt(i); h = Math.imul(h, 16777619); }
  let a = h >>> 0;
  return () => {
    a = (a + 0x6d2b79f5) | 0;
    let t = Math.imul(a ^ (a >>> 15), 1 | a);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

export function buildVista(input: VistaInput): Vista {
  const rnd = seeded(input.island);
  const int = (a: number, b: number) => a + Math.floor(rnd() * (b - a + 1));
  const mood = moodOf(input.climate);
  const W = VISTA_COLS, H = VISTA_ROWS;

  // 앞쪽 땅: 오른쪽 열에서 열넷 칸. 꽃의 나라는 절벽처럼 높고, 해저는 바닥 전체가 모래
  const landRow = mood === 'blossom' ? 8 : mood === 'undersea' ? 11 : 10;
  const landX = mood === 'undersea' ? 0 : int(9, 12);
  const tops: number[] = [];
  for (let x = 0; x < W; x++) tops.push(landRow);
  // 언덕 하나: 땅 안쪽에 한두 단
  if (mood !== 'undersea') {
    const hx = int(landX + 7, W - 6), hw = int(4, 6);
    for (let x = hx; x < Math.min(W, hx + hw); x++) tops[x] = landRow - 1;
    for (let x = hx + 1; x < Math.min(W, hx + hw - 1); x++) if (rnd() < 0.7) tops[x] = landRow - 2;
  }

  // 집: 밀림 · 해저 바닥에는 집 대신 다른 것을 둔다. 사막은 둥근 지붕, 하늘섬은 흰 집
  const houses: VistaHouse[] = [];
  if (mood !== 'jungle') {
    let x = landX + int(1, 2);
    const n = mood === 'mist' ? 1 : int(2, 3);
    const right = input.base ? W - 3 : W;                         // 기지 깃발 탑 자리는 비운다
    for (let i = 0; i < n && x + 3 < right; i++) {
      const w = int(3, 4);
      if (x + w > right || tops.slice(x, x + w).some((t) => t !== tops[x])) { x += 1; i--; if (x > right - 4) break; continue; }
      houses.push({ x, w, h: int(2, 3), roof: int(0, 3) });
      x += w + int(1, 3);
    }
  }
  // 나무: 집이 없는 땅 칸에
  const trees: [number, boolean][] = [];
  const taken = new Set(houses.flatMap((hs) => Array.from({ length: hs.w + 1 }, (_, i) => hs.x - 1 + i)));
  if (input.base) for (let x = W - 4; x < W; x++) taken.add(x);
  const density = mood === 'jungle' ? 1 : mood === 'blossom' ? 0.7 : mood === 'desert' ? 0.25 : mood === 'undersea' ? 0 : 0.45;
  for (let x = landX + 2; x < W - 1; x++) {
    if (taken.has(x) || taken.has(x + 1)) continue;
    if (rnd() < density) {
      const big = mood !== 'snow' && mood !== 'desert' && !taken.has(x - 1) && tops[x - 1] === tops[x] && tops[x + 1] === tops[x] && rnd() < (mood === 'jungle' ? 0.7 : 0.5);
      trees.push([x, big]);
      x += big ? 2 : 1;
    }
  }

  // 풀꽃: 빈 땅 칸 몇 군데
  const tufts: number[] = [];
  const treeAt = new Set(trees.flatMap(([x, big]) => big ? [x - 1, x, x + 1] : [x]));
  for (let x = landX + 2; x < W; x++) if (!taken.has(x) && !treeAt.has(x) && rnd() < 0.35) tufts.push(x);
  const clouds: [number, number][] = [];
  for (let x = int(-1, 3); x < W; x += int(6, 10)) clouds.push([x, int(1, 4)]);
  const farIslands: [number, number, number][] = [];
  for (let i = 0; i < int(1, 2); i++) farIslands.push([int(20, Math.max(40, landX * CELL - 40)), int(50, 110), int(10, 26)]);

  return {
    mood, w: W * CELL, h: H * CELL, horizon: mood === 'sky' ? H * CELL : int(7, 8) * CELL + 4,
    landRow, landX, tops, houses, trees, tufts, clouds, farIslands,
    boatX: input.sailing ? int(3, 5) * CELL : (landX - 3) * CELL,
    base: !!input.base && mood !== 'undersea' && mood !== 'sky',
    sailing: !!input.sailing,
  };
}
