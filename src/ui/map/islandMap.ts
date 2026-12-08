// 섬 지도 만들기: 섬 이름으로 시드를 정해 늘 같은 모양의 섬을 짓는다. 그림 없이 칸 배열만 만든다 (DOM을 쓰지 않아 테스트할 수 있다).
// 바다 → 모래 해변 → 풀밭 위에 남쪽 항구(돌 부두 · 잔교), 가운데 마을(집 · 흙길), 해군 기지(성벽 · 광장), 서쪽 숲을 앉힌다.
import { T, type TileRef } from './tiles';

export type Ground = 'sea' | 'sand' | 'grass' | 'dirt' | 'plaza' | 'quay' | 'pier' | 'base';
export type ZoneId = 'harbor' | 'town' | 'base' | 'woods';
export type MapTheme = 'temperate' | 'autumn' | 'snow' | 'desert';

export interface Zone { id: ZoneId; label: string; x: number; y: number; w: number; h: number }

export interface IslandMapInput {
  island: string;
  /** 해군 기지가 있는 섬인가 */
  base: boolean;
  theme?: MapTheme;
}

export interface IslandMap {
  w: number; h: number;
  theme: MapTheme;
  /** 땅의 종류 (줄 우선: y * w + x) */
  ground: Ground[];
  /** 바닥 타일 */
  floor: TileRef[];
  /** 바닥 위에 얹는 것 (나무 · 집 · 울타리 · 소품). 없으면 null */
  over: (TileRef | null)[];
  zones: Zone[];
  /** 주인공이 서 있는 자리: 뭍에 있을 때(마을 광장)와 배에 있을 때(잔교 끝) */
  spots: { town: { x: number; y: number }; pier: { x: number; y: number } };
}

export const MAP_W = 44;
export const MAP_H = 28;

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

export function buildIslandMap(input: IslandMapInput): IslandMap {
  const w = MAP_W, h = MAP_H, rnd = seeded(input.island);
  const theme = input.theme ?? 'temperate';
  const at = (x: number, y: number) => y * w + x;
  const inside = (x: number, y: number) => x >= 0 && y >= 0 && x < w && y < h;
  const ground: Ground[] = new Array(w * h).fill('sea');
  const over: (TileRef | null)[] = new Array(w * h).fill(null);

  // ── 섬 모양: 모서리가 둥근 네모(초타원)에 줄마다 조금씩 흔들림을 준다
  const cx = w / 2 - 0.5, cy = h / 2 - 1.5, rx = w * 0.44, ry = h * 0.40;
  const wobble = Array.from({ length: h }, () => (rnd() - 0.5) * 0.12);
  for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
    const dx = (x - cx) / rx, dy = (y - cy) / ry;
    if (Math.abs(dx) ** 3.5 + Math.abs(dy) ** 3.5 <= 1 + wobble[y]) ground[at(x, y)] = 'grass';
  }
  // 해변: 바다에 닿은 땅은 모래, 그 안쪽 한 겹도 반쯤 모래
  const touchesSea = (x: number, y: number) => [[1, 0], [-1, 0], [0, 1], [0, -1]].some(([ox, oy]) => !inside(x + ox, y + oy) || ground[at(x + ox, y + oy)] === 'sea');
  const coast: number[] = [];
  for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) if (ground[at(x, y)] === 'grass' && touchesSea(x, y)) coast.push(at(x, y));
  for (const i of coast) ground[i] = 'sand';
  for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
    if (ground[at(x, y)] !== 'grass') continue;
    const nearSand = [[1, 0], [-1, 0], [0, 1], [0, -1]].some(([ox, oy]) => ground[at(x + ox, y + oy)] === 'sand');
    if (nearSand && rnd() < 0.2) ground[at(x, y)] = 'sand';
  }

  const zones: Zone[] = [];
  const fill = (x0: number, y0: number, zw: number, zh: number, g: Ground) => {
    for (let y = y0; y < y0 + zh; y++) for (let x = x0; x < x0 + zw; x++) if (inside(x, y)) { ground[at(x, y)] = g; over[at(x, y)] = null; }
  };

  // ── 항구: 남쪽 바닷가를 돌 부두로 막고, 잔교를 바다 쪽으로 낸다
  let southCoast = 0;
  const midX = Math.floor(cx);
  for (let y = h - 1; y >= 0; y--) if (ground[at(midX, y)] !== 'sea') { southCoast = y; break; }
  const harborW = 10, harborX = midX - Math.floor(harborW / 2), plazaY = southCoast - 3;
  fill(harborX, plazaY, harborW, 3, 'plaza');
  fill(harborX, southCoast + 1, harborW, 2, 'quay');        // 부두 안쪽 물
  const pierX = harborX + 3 + Math.floor(rnd() * 3), pierLen = 4;
  for (let y = southCoast + 1; y < Math.min(h, southCoast + 1 + pierLen); y++) { ground[at(pierX, y)] = 'pier'; ground[at(pierX + 1, y)] = 'pier'; }
  zones.push({ id: 'harbor', label: '항구', x: harborX, y: plazaY, w: harborW, h: 3 });
  over[at(harborX + 1, plazaY)] = T.crate; over[at(harborX + 2, plazaY)] = T.crateOpen;
  over[at(harborX + harborW - 2, plazaY + 1)] = T.bench;
  const pierEnd = { x: pierX, y: Math.min(h - 1, southCoast + pierLen) };

  // ── 해군 기지: 항구 옆 바닷가에 성벽을 두른 네모 (있는 섬만). 바다로 조금 튀어나와도 그대로 둔다
  const baseLeft = rnd() < 0.5;
  const bw = 9, bh = 7, by = plazaY - 3;
  const bx = baseLeft ? harborX - bw - 2 : harborX + harborW + 2;
  if (input.base) {
    fill(bx, by, bw, bh, 'base');
    zones.push({ id: 'base', label: '해군 기지', x: bx, y: by, w: bw, h: bh });
  }

  // ── 숲: 기지가 없는 쪽(또는 서쪽)
  const woodsLeft = input.base ? !baseLeft : true;
  const ww = 8, wh = 8, wy = Math.floor(cy) - 3;
  const wx = woodsLeft ? Math.floor(cx - rx) + 3 : Math.floor(cx + rx) - 3 - ww;
  zones.push({ id: 'woods', label: '숲', x: wx, y: wy, w: ww, h: wh });

  // ── 마을: 가운데 위쪽에 집 두 줄, 광장에서 올라오는 큰길과 마을 앞 골목
  const townX = midX - 8, townY = Math.max(2, Math.floor(cy) - 6), townW = 16;
  const roadY = townY + 7;                                     // 집 사이를 가로지르는 골목
  for (let y = roadY; y < plazaY; y++) { ground[at(midX, y)] = 'dirt'; ground[at(midX - 1, y)] = 'dirt'; }
  for (let x = townX; x < townX + townW; x++) { ground[at(x, roadY)] = 'dirt'; ground[at(x, roadY + 1)] = 'dirt'; }
  zones.push({ id: 'town', label: '마을', x: townX, y: townY, w: townW, h: 9 });

  // 집: 지붕 두 줄 + 벽 한 줄(문 하나 · 창 하나). 마을 골목 위쪽에 넷, 아래쪽에 둘
  const house = (x: number, y: number, red: boolean, door: number) => {
    const roof = red ? T.roofRed : T.roofGray, wall = red ? T.wallWood : T.wallStone;
    for (let r = 0; r < 2; r++) for (let c = 0; c < 3; c++) { over[at(x + c, y + r)] = roof[r][c]; ground[at(x + c, y + r)] = 'grass'; }
    for (let c = 0; c < 3; c++) {
      over[at(x + c, y + 2)] = c === door ? wall.door : c === (door + 1) % 3 ? wall.window : c === 0 ? wall.left : c === 2 ? wall.right : wall.mid;
      ground[at(x + c, y + 2)] = 'grass';
    }
    ground[at(x + door, y + 3)] = 'dirt';
  };
  // 큰길(midX-1, midX)을 비워 두고 왼쪽에 둘, 오른쪽에 둘
  for (const x of [midX - 8, midX - 5, midX + 2, midX + 5]) house(x, roadY - 4, rnd() < 0.6, 1);
  for (const x of [midX - 6, midX + 3]) if (rnd() < 0.85) house(x, roadY + 2, rnd() < 0.5, 1);
  // 우물 · 팻말 · 가로등
  over[at(midX + 1, roadY - 1)] = T.well;
  over[at(midX - 2, plazaY - 1)] = T.sign;
  over[at(harborX, plazaY - 1)] = T.lampTop; over[at(harborX, plazaY)] = T.lampFoot;
  over[at(harborX + harborW - 1, plazaY - 1)] = T.lampTop; over[at(harborX + harborW - 1, plazaY)] = T.lampFoot;

  // 기지 안: 회색 지붕 막사 하나와 성벽
  if (input.base) {
    for (let x = bx; x < bx + bw; x++) { over[at(x, by)] = x === bx ? T.battlement.left : x === bx + bw - 1 ? T.battlement.right : T.battlement.mid; }
    for (let y = by + 1; y < by + bh; y++) { over[at(bx, y)] = T.rampart[3]; over[at(bx + bw - 1, y)] = T.rampart[5]; }
    for (let x = bx + 1; x < bx + bw - 1; x++) over[at(x, by + bh - 1)] = T.rampart[7];
    over[at(bx, by + bh - 1)] = T.rampart[6]; over[at(bx + bw - 1, by + bh - 1)] = T.rampart[8];
    // 항구 쪽 옆벽에 문을 내고 광장까지 흙길
    const gateX = baseLeft ? bx + bw - 1 : bx, gateY = plazaY + 1;
    over[at(gateX, gateY)] = null;
    const from = baseLeft ? bx + bw : harborX + harborW, to = baseLeft ? harborX - 1 : bx - 1;
    for (let x = from; x <= to; x++) ground[at(x, gateY)] = 'dirt';
    // 막사
    const hx = bx + 2;
    for (let r = 0; r < 2; r++) for (let c = 0; c < 3; c++) over[at(hx + c, by + 1 + r)] = T.roofGray[r][c];
    over[at(hx, by + 3)] = T.wallStone.left; over[at(hx + 1, by + 3)] = T.wallStone.door; over[at(hx + 2, by + 3)] = T.wallStone.window;
    over[at(bx + bw - 3, by + 2)] = T.barrel; over[at(bx + bw - 3, by + 4)] = T.crate;
  }

  // 숲: 숲 구역은 빽빽하게, 나머지 풀밭에는 드문드문
  const isAutumn = theme === 'autumn';
  const trees = isAutumn ? [T.treeAutumn, T.pineAutumn, T.saplingAutumn, T.bush] : [T.tree, T.tree, T.sapling, T.bush];
  for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
    const i = at(x, y);
    if (ground[i] !== 'grass' || over[i]) continue;
    const inWoods = x >= wx && x < wx + ww && y >= wy && y < wy + wh;
    const inTown = x >= townX && x < townX + townW && y >= townY && y < townY + 9;
    const p = inWoods ? 0.55 : inTown ? 0.04 : 0.09;
    if (rnd() < p) over[i] = trees[Math.floor(rnd() * trees.length)];
    else if (inWoods && rnd() < 0.15) over[i] = T.mushroom;
  }

  // ── 바닥 타일 고르기
  const floor: TileRef[] = ground.map((g, i) => {
    const x = i % w, y = Math.floor(i / w);
    switch (g) {
      case 'sea': return (x * 7 + y * 13) % 5 === 0 ? T.water2 : T.water;
      case 'sand': return T.sand;
      case 'pier': return T.planks;
      case 'base': return T.pavement;
      case 'grass': { const r = (x * 31 + y * 17) % 11; return r === 0 ? T.grassFlower : r < 3 ? T.grassTuft : T.grass; }
      case 'dirt': return nineOf(T.dirt, ground, w, h, x, y, (o) => o === 'dirt');
      case 'plaza': return nineOf(T.plaza, ground, w, h, x, y, (o) => o === 'plaza');
      case 'quay': return nineOf(T.quay, ground, w, h, x, y, (o) => o === 'quay' || o === 'pier' || o === 'sea');
    }
  });

  return {
    w, h, theme, ground, floor, over, zones,
    spots: { town: { x: midX, y: plazaY + 1 }, pier: pierEnd },
  };
}

/** 같은 종류끼리 이어지는 아홉 칸 테두리에서 알맞은 칸을 고른다 */
function nineOf(n: readonly TileRef[], ground: Ground[], w: number, h: number, x: number, y: number, same: (g: Ground) => boolean): TileRef {
  const s = (ox: number, oy: number) => {
    const nx = x + ox, ny = y + oy;
    return nx >= 0 && ny >= 0 && nx < w && ny < h && same(ground[ny * w + nx]);
  };
  const up = s(0, -1), down = s(0, 1), left = s(-1, 0), right = s(1, 0);
  const row = !up ? 0 : !down ? 2 : 1;
  const col = !left ? 0 : !right ? 2 : 1;
  return n[row * 3 + col];
}

/** 기후 이름에서 지도의 계절감을 고른다 */
export function themeOf(climateName: string | undefined): MapTheme {
  if (!climateName) return 'temperate';
  if (/겨울|눈|얼음|설산/.test(climateName)) return 'snow';
  if (/사막|가뭄|모래/.test(climateName)) return 'desert';
  if (/가을|단풍|낙엽/.test(climateName)) return 'autumn';
  return 'temperate';
}
