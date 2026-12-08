// 섬 지도 만들기(횡스크롤): 섬을 옆에서 본 긴 띠로 짓는다. 섬 이름을 시드로 해서 같은 섬은 언제나 같은 모양이다.
// 왼쪽 바다 → 모래 해변 → 숲(언덕) → 마을 → 해군 기지(있는 섬만) → 항구 → 잔교 → 오른쪽 바다.
// 그림 없이 칸 번호 배열만 만든다 (DOM을 쓰지 않아 테스트할 수 있다).
import { T, type Top } from './tiles';

export type Land = 'sea' | 'beach' | 'woods' | 'town' | 'base' | 'harbor' | 'pier';
export type ZoneId = 'woods' | 'town' | 'base' | 'harbor';
export type MapTheme = 'temperate' | 'snow' | 'desert';

export interface IslandMapInput {
  island: string;
  /** 해군 기지가 있는 섬인가 */
  base: boolean;
  theme?: MapTheme;
}

/** 한 칸 폭의 땅: 종류와 윗면 줄(바다는 수면 줄) */
export interface Column { kind: Land; top: number }
export interface Zone { id: ZoneId; label: string; x: number; w: number }
/** 코드로 그리는 집: 왼쪽 칸, 폭(칸), 벽 높이(칸), 지붕 색, 문이 있는 칸(왼쪽에서 셈) */
export interface House { x: number; w: number; h: number; roof: 'red' | 'blue' | 'green' | 'brown'; door: number }
export interface Spot { x: number; row: number }

export interface IslandStrip {
  w: number; h: number; theme: MapTheme;
  cols: Column[];
  /** 땅 · 물 타일 (줄 우선: row * w + x). 없으면 null */
  ground: (number | null)[];
  /** 땅 위에 얹는 타일 (나무 · 팻말 · 상자 · 울타리 · 문) */
  props: (number | null)[];
  houses: House[];
  /** 해군 기지 담벼락이 서는 칸 범위 */
  base: { x: number; w: number } | null;
  zones: Zone[];
  /** 주인공 자리: 뭍(항구 광장), 배(잔교 끝). row는 발밑 땅의 줄 */
  spots: { town: Spot; pier: Spot };
  /** 하늘의 구름: [칸, 줄] */
  clouds: [number, number][];
}

export const STRIP_H = 14;
export const LAND_TOP = 10;
export const SEA_TOP = 11;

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

export function buildIslandMap(input: IslandMapInput): IslandStrip {
  const rnd = seeded(input.island);
  const theme = input.theme ?? 'temperate';
  const int = (a: number, b: number) => a + Math.floor(rnd() * (b - a + 1));

  // ── 땅 종류를 왼쪽부터 차례로 깐다
  const cols: Column[] = [];
  const zones: Zone[] = [];
  const lay = (kind: Land, n: number, top = kind === 'sea' || kind === 'pier' ? SEA_TOP : LAND_TOP) => {
    const x = cols.length;
    for (let i = 0; i < n; i++) cols.push({ kind, top });
    return x;
  };
  lay('sea', 10);
  lay('beach', int(3, 5));
  const woodsW = int(14, 18), woodsX = lay('woods', woodsW);
  zones.push({ id: 'woods', label: '숲', x: woodsX, w: woodsW });
  // 숲의 언덕: 두 단으로 솟는다
  const hillX = woodsX + int(3, 5), hillW = int(5, 8);
  for (let x = hillX; x < hillX + hillW; x++) cols[x].top = LAND_TOP - 1;
  for (let x = hillX + 2; x < hillX + hillW - 2; x++) cols[x].top = LAND_TOP - 2;
  lay('woods', 2);                                              // 숲과 마을 사이 빈터

  // 마을: 집 네다섯 채, 사이사이 울타리
  const houses: House[] = [];
  const townX = cols.length;
  const nHouses = int(4, 5);
  const roofs: House['roof'][] = ['red', 'blue', 'green', 'brown'];
  for (let i = 0; i < nHouses; i++) {
    const w = int(4, 6), gap = int(2, 3);
    const x = lay('town', w);
    houses.push({ x, w, h: int(2, 3), roof: roofs[int(0, roofs.length - 1)], door: int(1, w - 2) });
    lay('town', gap);
  }
  zones.push({ id: 'town', label: '마을', x: townX, w: cols.length - townX });

  // 해군 기지: 담벼락을 두른 땅 (있는 섬만)
  let base: IslandStrip['base'] = null;
  if (input.base) {
    const bw = 14, bx = lay('base', bw);
    base = { x: bx, w: bw };
    zones.push({ id: 'base', label: '해군 기지', x: bx, w: bw });
    lay('town', 2);
  }

  // 항구 광장과 잔교
  const harborW = 10, harborX = lay('harbor', harborW);
  zones.push({ id: 'harbor', label: '항구', x: harborX, w: harborW });
  const pierW = int(6, 8), pierX = lay('pier', pierW);
  lay('sea', 14);

  const w = cols.length, h = STRIP_H;
  const at = (x: number, y: number) => y * w + x;
  const ground: (number | null)[] = new Array(w * h).fill(null);
  const props: (number | null)[] = new Array(w * h).fill(null);

  // ── 땅 · 물 타일
  const topOf = (kind: Land): Top => kind === 'beach' || kind === 'harbor' || kind === 'base' ? T.sand
    : theme === 'snow' ? T.snow : theme === 'desert' ? T.sand : T.grass;
  const isWater = (k: Land) => k === 'sea' || k === 'pier';
  for (let x = 0; x < w; x++) {
    const c = cols[x];
    if (isWater(c.kind)) {
      ground[at(x, SEA_TOP)] = (x + 1) % 4 === 0 ? T.waterTop2 : T.waterTop;
      for (let y = SEA_TOP + 1; y < h; y++) ground[at(x, y)] = T.water;
      if (c.kind === 'pier') {
        const end = x === pierX ? 'left' : x === pierX + pierW - 1 ? 'right' : 'mid';
        ground[at(x, LAND_TOP)] = T.plank[end === 'left' ? 'mid' : end];   // 잔교는 뭍에 붙어 있다
      }
      continue;
    }
    // 이웃이 더 낮으면(또는 물이면) 그쪽 모서리를 둥글린다
    const lower = (nx: number, row: number) => nx < 0 || nx >= w || isWater(cols[nx].kind) || cols[nx].top > row;
    const top = topOf(c.kind);
    ground[at(x, c.top)] = lower(x - 1, c.top) ? top.left : lower(x + 1, c.top) ? top.right : top.mid;
    for (let y = c.top + 1; y < h; y++) {
      const set = y === h - 1 ? T.soilBottom : T.soil;
      ground[at(x, y)] = lower(x - 1, y) ? set.left : lower(x + 1, y) ? set.right : set.mid;
    }
  }

  // ── 숲: 큰 나무 · 작은 나무 · 풀
  const free = (x: number, y: number) => x >= 0 && x < w && props[at(x, y)] === null;
  const smallTree = (x: number) => {
    const t = cols[x].top;
    if (theme === 'desert') { props[at(x, t - 1)] = T.cactus; return; }
    if (theme === 'snow') { props[at(x, t - 1)] = T.pine; return; }
    props[at(x, t - 4)] = T.treeTop; props[at(x, t - 3)] = T.treeMid; props[at(x, t - 2)] = T.trunk; props[at(x, t - 1)] = T.trunkFoot;
  };
  const bigTree = (x: number) => {
    const t = cols[x].top;
    if (cols[x - 1].top !== t || cols[x + 1].top !== t || theme !== 'temperate') { smallTree(x); return; }
    for (let i = 0; i < 3; i++) {
      props[at(x - 1 + i, t - 5)] = T.bigTop[i]; props[at(x - 1 + i, t - 4)] = T.bigMid[i]; props[at(x - 1 + i, t - 3)] = T.bigLow[i];
    }
    props[at(x, t - 2)] = T.bigTrunk; props[at(x, t - 1)] = T.bigTrunkFoot;
  };
  for (let x = woodsX + 1; x < woodsX + woodsW - 1; x++) {
    const t = cols[x].top;
    if (!free(x - 1, t - 1) || !free(x, t - 1) || !free(x + 1, t - 1)) continue;
    const r = rnd();
    if (r < 0.4) { bigTree(x); x += 2; }
    else if (r < 0.75) { smallTree(x); x += 1; }
    else if (r < 0.92) props[at(x, t - 1)] = [T.sprout, T.sprout2, T.mushroom][int(0, 2)];
  }
  // 해변 끝과 마을 입구에 팻말
  props[at(townX - 1, LAND_TOP - 1)] = T.signRight;

  // ── 마을: 문 타일과 집 사이 울타리
  for (const hs of houses) {
    props[at(hs.x + hs.door, LAND_TOP - 2)] = T.doorTop;
    props[at(hs.x + hs.door, LAND_TOP - 1)] = T.doorFoot;
    const gx = hs.x + hs.w;
    if (cols[gx]?.kind === 'town' && rnd() < 0.7) props[at(gx, LAND_TOP - 1)] = T.fence;
    else if (cols[gx]?.kind === 'town' && theme === 'temperate') props[at(gx, LAND_TOP - 1)] = T.sprout2;
  }

  // ── 해군 기지 문
  if (base) {
    const gate = base.x + Math.floor(base.w / 2);
    props[at(gate, LAND_TOP - 2)] = T.doorTop; props[at(gate, LAND_TOP - 1)] = T.doorFoot;
  }

  // ── 항구: 상자 더미, 팻말
  props[at(harborX + 1, LAND_TOP - 1)] = T.crate; props[at(harborX + 2, LAND_TOP - 1)] = T.crate; props[at(harborX + 1, LAND_TOP - 2)] = T.box;
  props[at(harborX + harborW - 2, LAND_TOP - 1)] = T.sign;

  // ── 구름
  const clouds: [number, number][] = [];
  for (let x = int(2, 8); x < w - 3; x += int(9, 16)) clouds.push([x, int(1, 4)]);

  return {
    w, h, theme, cols, ground, props, houses, base, zones, clouds,
    spots: {
      town: { x: harborX + Math.floor(harborW / 2), row: LAND_TOP },
      pier: { x: pierX + pierW - 2, row: LAND_TOP },
    },
  };
}

/** 기후 이름에서 지도의 계절을 고른다 */
export function themeOf(climateName: string | undefined): MapTheme {
  if (!climateName) return 'temperate';
  if (/겨울|눈|얼음|설산/.test(climateName)) return 'snow';
  if (/사막|가뭄|모래/.test(climateName)) return 'desert';
  return 'temperate';
}
