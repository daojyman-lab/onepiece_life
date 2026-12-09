// 섬 풍경: 섬의 분위기를 보여 주는 한 장짜리 픽셀 그림의 설계도. 조작하는 지도가 아니라 그림이다.
// 섬의 기후 이름으로 분위기(mood)를 고르고, 섬 이름을 시드로 단 · 집 · 나무 · 구름의 자리를 정한다 (같은 섬은 늘 같은 그림).
// 좌표는 모두 낮은 해상도 픽셀. DOM을 쓰지 않는다 (Node에서 시험한다). 그리기는 paint.ts · scene.ts.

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

/** 땅의 한 단: x0 ≤ x < x1 구간의 윗면이 y */
export interface Terrace { x0: number; x1: number; y: number }
export interface VistaHouse { x: number; w: number; h: number; roof: number; y: number }
export type TreeKind = 'broad' | 'pine' | 'palm' | 'cactus' | 'blossom' | 'dead' | 'kelp' | 'coral';
export interface VistaTree { x: number; y: number; kind: TreeKind; size: number; w: number }

export interface Vista {
  mood: Mood;
  seed: number;
  w: number; h: number;
  /** 수평선 높이 (하늘섬은 구름 바다의 윗면) */
  horizon: number;
  /** 섬이 시작하는 x (왼쪽 절벽) */
  landX: number;
  terraces: Terrace[];
  houses: VistaHouse[];
  trees: VistaTree[];
  /** 뭉게구름: [가운데 x, 밑면 y, 크기] */
  clouds: [number, number, number][];
  /** 먼 섬 · 산 실루엣: [가운데 x, 폭, 높이] */
  far: [number, number, number][];
  /** 큰 산 (겨울 · 화산 · 밀림): 가운데 x, 폭, 높이 */
  peak: { x: number; w: number; h: number } | null;
  boatX: number;
  /** 기지 탑의 x (없으면 null) */
  baseX: number | null;
  sailing: boolean;
}

export const VISTA_W = 384;
export const VISTA_H = 208;
/** 기지 깃발 탑이 차지하는 오른쪽 폭 */
export const BASE_SPAN = 26;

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

function hashName(name: string): number {
  let h = 2166136261;
  for (let i = 0; i < name.length; i++) { h ^= name.charCodeAt(i); h = Math.imul(h, 16777619); }
  return h >>> 0;
}

/** 시드에서 나오는 작은 난수열 (mulberry32) */
export function seeded(seed: number) {
  let a = seed >>> 0;
  return () => {
    a = (a + 0x6d2b79f5) | 0;
    let t = Math.imul(a ^ (a >>> 15), 1 | a);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

const TREE_OF: Record<Mood, TreeKind[]> = {
  harbor: ['broad', 'broad', 'palm'],
  jungle: ['broad', 'palm', 'broad'],
  snow: ['pine'],
  desert: ['palm', 'cactus', 'cactus'],
  blossom: ['blossom'],
  mist: ['dead'],
  sky: ['broad', 'palm'],
  undersea: ['kelp', 'coral', 'coral'],
  volcano: ['dead', 'pine'],
};
/** 나무 종류마다 차지하는 폭 (겹침 검사에 쓴다) */
export const TREE_W: Record<TreeKind, number> = { broad: 30, blossom: 32, pine: 18, palm: 26, cactus: 12, dead: 18, kelp: 10, coral: 16 };

export function buildVista(input: VistaInput): Vista {
  const seed = hashName(input.island);
  const rnd = seeded(seed);
  const int = (a: number, b: number) => a + Math.floor(rnd() * (b - a + 1));
  const mood = moodOf(input.climate);
  const W = VISTA_W, H = VISTA_H;
  const horizon = mood === 'sky' ? 150 : mood === 'undersea' ? 0 : int(112, 120);

  // 섬: 왼쪽 절벽에서 오른쪽 끝까지. 한두 단의 계단 땅
  const landX = mood === 'undersea' ? 0 : int(118, 150);
  const low = mood === 'undersea' ? 178 : mood === 'sky' ? 132 : int(150, 156);
  const terraces: Terrace[] = [];
  if (mood === 'undersea') terraces.push({ x0: 0, x1: W, y: low });
  else {
    const split = int(landX + 90, landX + 140);
    terraces.push({ x0: landX, x1: split, y: low });
    terraces.push({ x0: split, x1: W, y: low - int(14, 20) });
  }

  const baseX = input.base && mood !== 'undersea' && mood !== 'sky' ? W - BASE_SPAN + 4 : null;
  const right = baseX !== null ? W - BASE_SPAN : W;

  // 집: 밀림은 집 대신 나무, 안개 섬은 외딴 집 하나
  const houses: VistaHouse[] = [];
  const spans: [number, number][] = [];          // 차지한 x 구간 [시작, 끝)
  const free = (a: number, b: number) => spans.every(([s, e]) => b <= s || a >= e);
  if (mood !== 'jungle') {
    const n = mood === 'mist' ? 1 : mood === 'undersea' ? 2 : int(2, 3);
    for (let tries = 0; houses.length < n && tries < 40; tries++) {
      const w = mood === 'undersea' ? int(30, 38) : int(26, 36);
      const t = terraces[int(0, terraces.length - 1)];
      const x = int(t.x0 + 10, t.x1 - w - 4);
      if (x + w > right || x < t.x0 + 6 || !free(x - 4, x + w + 4)) continue;
      houses.push({ x, w, h: int(18, 26), roof: int(0, 3), y: t.y });
      spans.push([x - 4, x + w + 4]);
    }
    houses.sort((a, b) => a.x - b.x);
  }

  // 나무: 남은 땅에
  const trees: VistaTree[] = [];
  const kinds = TREE_OF[mood];
  const want = mood === 'jungle' ? 9 : mood === 'blossom' ? 6 : mood === 'undersea' ? 6 : mood === 'desert' ? 3 : 5;
  for (let tries = 0; trees.length < want && tries < 80; tries++) {
    const kind = kinds[int(0, kinds.length - 1)];
    const w = TREE_W[kind];
    const t = terraces[int(0, terraces.length - 1)];
    const x = int(t.x0 + w / 2 + 4, t.x1 - w / 2 - 2);
    if (x + w / 2 > right || !free(x - w / 2, x + w / 2)) continue;
    trees.push({ x, y: t.y, kind, size: int(0, 2), w });
    spans.push([x - w / 2, x + w / 2]);
  }
  trees.sort((a, b) => a.y - b.y || a.x - b.x);

  const clouds: [number, number, number][] = [];
  for (let x = int(-20, 20); x < W + 40; x += int(70, 120)) clouds.push([x, int(36, horizon > 100 ? 92 : 70), int(0, 2)]);
  const far: [number, number, number][] = [];
  for (let i = 0, n = int(1, 2); i < n; i++) far.push([int(20, Math.max(60, landX - 20)), int(70, 130), int(10, 22)]);
  const peak = mood === 'snow' || mood === 'volcano' || mood === 'jungle'
    ? { x: int(70, 150), w: int(170, 220), h: mood === 'volcano' ? int(62, 72) : int(66, 84) } : null;

  return {
    mood, seed, w: W, h: H, horizon, landX, terraces, houses, trees, clouds, far, peak,
    boatX: input.sailing ? int(30, 70) : landX - int(46, 56),
    baseX,
    sailing: !!input.sailing,
  };
}
