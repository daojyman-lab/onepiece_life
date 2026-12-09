// 섬 풍경을 겹겹이 그린다: 하늘 · 해 · 먼 산(정지) → 흐르는 뭉게구름 → 바다(움직임) → 배 → 섬과 앞쪽 풀숲(정지) → 날씨.
// 정지한 층은 한 번만 그려 두고, 매 프레임에는 움직이는 것만 다시 찍는다. DOM을 쓰지 않는다.
import { ball, boat, broadTree, cactus, cobble, coral, deadTree, flagTower, grass, house, kelp, leaves, mountain, palmTree, pineTree, snowCap, stones, type HouseStyle } from './paint';
import { hash, pick, Pix, type Ramp } from './pix';
import { seeded, type Mood, type Vista } from './vista';

interface Pal {
  sky: Ramp;            // 위(어둠) → 수평선(밝음)
  sun?: Ramp; moon?: boolean;
  cloud: Ramp;
  far: Ramp;
  sea: Ramp;            // 깊음 → 수평선
  top: 'grass' | 'snow' | 'sand' | 'ash';
  topRamp: Ramp;
  body: Ramp;           // 흙 · 바위 벽
  cliff: Ramp;          // 바다 쪽 절벽
  stone: Ramp;
  leaf: Ramp; wood: Ramp;
  roofs: Ramp[]; wall: Ramp; frame: Ramp;
  houseKind: HouseStyle['kind'];
  rock: Ramp; cap?: Ramp;
  near: 'leaves' | 'snow' | 'dune' | 'dead' | 'reef' | 'cloud' | 'rock';
}

const WOOD: Ramp = ['#2a1608', '#4c2c14', '#704424', '#986034', '#b88048'];
const FRAME: Ramp = ['#2a1608', '#5a3418', '#8a5a30'];
const GRASS: Ramp = ['#173f14', '#24661c', '#369024', '#52b02c', '#86d43c'];
const LEAF: Ramp = ['#0a2a0e', '#164818', '#246a22', '#3a8e2a', '#62b43a', '#9cdc58'];
const DIRT: Ramp = ['#2e1a0c', '#4e3016', '#6e4822', '#8e6232', '#b08448'];
const STONE: Ramp = ['#353a36', '#5e665e', '#8c9686', '#bcc6b0', '#e6ecd8'];
const CLIFF: Ramp = ['#24191a', '#45332e', '#66503f', '#887057', '#ad9474'];
const ROOFS: Ramp[] = [
  ['#46120e', '#782218', '#a43626', '#cc4e36', '#ec7656'],
  ['#16264a', '#263a74', '#3656a0', '#4e76c4', '#78a0e0'],
  ['#163418', '#26582a', '#3a7c3c', '#56a050', '#80c470'],
  ['#38200e', '#5e3618', '#86522a', '#ae7642', '#d09c60'],
];
const WALL: Ramp = ['#76664f', '#a49478', '#ccc0a2', '#eee6ce'];

const BASE: Pal = {
  sky: ['#3266c4', '#3e7ad4', '#5090e0', '#68a8ea', '#88c0f0', '#acd6f4', '#d4ecf8'],
  sun: ['#f0c040', '#f8dc70', '#fff0a8', '#fffce8'],
  cloud: ['#7e9cc4', '#a2bad8', '#c6d8ec', '#e6f0fa', '#ffffff'],
  far: ['#4a6c9c', '#5c80ae', '#7496c0', '#90aed0'],
  sea: ['#163f7c', '#1c5596', '#2870b2', '#3a8ccc', '#5eaee0', '#9cd4f0'],
  top: 'grass', topRamp: GRASS, body: DIRT, cliff: CLIFF, stone: STONE, leaf: LEAF, wood: WOOD,
  roofs: ROOFS, wall: WALL, frame: FRAME, houseKind: 'gable',
  rock: ['#3a4a5c', '#4e6074', '#66788c', '#8294a6'],
  near: 'leaves',
};

const PAL: Record<Mood, Pal> = {
  harbor: BASE,
  jungle: {
    ...BASE,
    sky: ['#3a8ab0', '#4a9cbc', '#5eaec4', '#78c0c8', '#98d0c8', '#bce0c8', '#e0f0d0'],
    far: ['#2e5a50', '#3a6c5c', '#4a7e68', '#5e9074'],
    sea: ['#0e4a5c', '#145e70', '#1c7684', '#2a8e94', '#48aaa8', '#88d0c4'],
    leaf: ['#062410', '#0e3c16', '#1a5a1e', '#2a7a26', '#48a02e', '#7cc842'],
    rock: ['#24443a', '#305446', '#3e6652', '#527a60'], cap: undefined,
  },
  snow: {
    ...BASE,
    sky: ['#5a7aa6', '#6a8ab4', '#7e9cc0', '#94b0cc', '#acc4d8', '#c6d8e6', '#e4eef4'],
    sun: undefined,
    cloud: ['#8494ac', '#a2b2c6', '#c0ccdc', '#dde6ee', '#f6fafc'],
    far: ['#6e86a4', '#8098b4', '#94aac2', '#aabcd0'],
    sea: ['#1c3654', '#264868', '#325c7e', '#427294', '#5c8cac', '#90b4cc'],
    top: 'snow', topRamp: ['#6c84a8', '#98acc8', '#c4d4e6', '#e8f0f8', '#ffffff'],
    body: ['#26303e', '#3a4658', '#506074', '#687a90', '#8a9cb0'],
    cliff: ['#222a38', '#343e50', '#4a566a', '#627086', '#8090a6'],
    leaf: ['#0a2420', '#123a2e', '#1c5040', '#2a6650', '#3e7e62'],
    rock: ['#4c5c74', '#5e6e86', '#728298', '#8a9aae'], cap: ['#a8b8cc', '#c8d6e4', '#e8f0f8', '#ffffff'],
    near: 'snow',
  },
  desert: {
    ...BASE,
    sky: ['#c4504a', '#d4644e', '#e07c56', '#ea9662', '#f2b070', '#f8ca86', '#fce2a8'],
    sun: ['#f8d070', '#fce498', '#fff4c8', '#ffffff'],
    cloud: ['#c47c6c', '#dc9c84', '#eebca0', '#f8d8bc', '#fff0dc'],
    far: ['#a86048', '#b87254', '#c88662', '#d69c74'],
    sea: ['#164a7a', '#1c5e90', '#2674a8', '#348cbe', '#58a8d0', '#98cce0'],
    top: 'sand', topRamp: ['#a4703c', '#c48c4c', '#dcac64', '#f0c87e', '#fce4a4'],
    body: ['#6a3c1c', '#8a5226', '#a86c34', '#c48a48', '#dcaa64'],
    cliff: ['#5a321a', '#7a4824', '#9a6232', '#b88044', '#d4a05c'],
    leaf: ['#1c3c14', '#2c5a1c', '#407a24', '#5c9a30', '#84bc44'],
    roofs: [['#a07848', '#c49860', '#e0b878', '#f4d498', '#fff0c4']], wall: ['#b08860', '#d0a878', '#e8c898', '#f8e4c0'],
    houseKind: 'dome', near: 'dune',
  },
  blossom: {
    ...BASE,
    sky: ['#9a6aa8', '#ae7cb2', '#c490bc', '#d8a6c4', '#e8bccc', '#f4d4d6', '#fceae2'],
    sun: ['#f8c8a0', '#fcdcbc', '#fff0dc', '#ffffff'],
    cloud: ['#b48aac', '#cca4c0', '#e2c0d4', '#f4dce6', '#fff4f6'],
    far: ['#8a6890', '#9a7a9e', '#ac8eae', '#c0a4c0'],
    sea: ['#2a3c78', '#344e90', '#4264a8', '#567ebe', '#7c9cd0', '#b4c4e4'],
    leaf: ['#5a1c38', '#8a3058', '#bc4c7c', '#e078a0', '#f4a4c0', '#ffd4e2'],
    roofs: [['#16161e', '#262630', '#383846', '#4e4e60', '#6a6a7e'], ['#3a1414', '#5a1e1e', '#7c2a2a', '#a03c3c', '#c45c58']],
    wall: ['#8c7c6c', '#b8a894', '#ded2bc', '#f8f0e0'], houseKind: 'pagoda',
  },
  mist: {
    ...BASE,
    sky: ['#120e22', '#1a142e', '#221a3a', '#2c2246', '#382c54', '#463862', '#584870'],
    sun: undefined, moon: true,
    cloud: ['#241c38', '#30264a', '#3e325a', '#4e426a', '#625678'],
    far: ['#1c1830', '#241e3a', '#2c2644', '#362e50'],
    sea: ['#0c0e1e', '#121628', '#1a1e34', '#222840', '#2e3450', '#424a66'],
    topRamp: ['#141c1c', '#1e2c26', '#2a3c30', '#38503c', '#4a6448'],
    body: ['#140e14', '#20161e', '#2e2028', '#3c2c34', '#4e3c42'],
    cliff: ['#120c14', '#1c141e', '#281e2a', '#362a36', '#463844'],
    stone: ['#1c1c24', '#2c2c38', '#40404e', '#565666', '#70707e'],
    leaf: ['#0c1410', '#141e18', '#1e2a20', '#28382a', '#344636', '#445844'],
    wood: ['#100a0c', '#1e1418', '#2c2024', '#3c2e30', '#4c3c3c'],
    roofs: [['#140e1c', '#201828', '#2e2438', '#3e3248', '#504258']], wall: ['#2c2630', '#3e3642', '#524856', '#685e6a'],
    frame: ['#0c080a', '#1c1418', '#2c2024'],
    near: 'dead',
  },
  sky: {
    ...BASE,
    sky: ['#1e52b8', '#2a64c8', '#3a7ad8', '#5092e4', '#6cacee', '#90c6f4', '#bce0fa'],
    sun: ['#f8e8a0', '#fcf2c4', '#fffae4', '#ffffff'],
    far: ['#90b4dc', '#a4c4e4', '#b8d4ec', '#cce2f4'],
    roofs: [['#6c8ab4', '#8ea8cc', '#b2c8e2', '#d8e6f4', '#ffffff']], wall: ['#a8b4c4', '#c8d4e0', '#e4ecf4', '#ffffff'],
    houseKind: 'dome', near: 'cloud',
  },
  undersea: {
    ...BASE,
    sky: ['#082448', '#0c3058', '#103c68', '#164c7c', '#1e5e90', '#2a72a4', '#3c88b8'],
    sun: undefined,
    sea: ['#082448', '#0c3058', '#103c68', '#164c7c', '#1e5e90', '#2a72a4'],
    far: ['#0c2c50', '#10365c', '#164268', '#1c4e76'],
    top: 'sand', topRamp: ['#806848', '#a08458', '#bca06c', '#d4bc84', '#ecd8a4'],
    body: ['#4a3c30', '#60503e', '#78664e', '#907e62', '#aa9878'],
    leaf: ['#0e3a2a', '#145036', '#1c6a44', '#288654', '#3ca466', '#5ec47c'],
    roofs: [['#3a8ca0', '#58aabc', '#7cc8d6', '#a8e4ec', '#e0fafc']], wall: ['#5c6c80', '#7c8ca0', '#a0aec0', '#c8d4e0'],
    houseKind: 'bubble', near: 'reef',
  },
  volcano: {
    ...BASE,
    sky: ['#2a1420', '#401c28', '#5c2630', '#7c3436', '#a04a3a', '#c86a44', '#e8945c'],
    sun: undefined,
    cloud: ['#2c1c22', '#40282c', '#563838', '#6e4a46', '#8a6056'],
    far: ['#3a2028', '#4a2a30', '#5a343a', '#6c4044'],
    sea: ['#140e18', '#1e1622', '#2a1e2c', '#3a2a36', '#58383c', '#a05a44'],
    top: 'ash', topRamp: ['#2a2224', '#3e3434', '#544848', '#6c5e5a', '#8a7a72'],
    body: ['#1c1416', '#2c2022', '#3e2e2e', '#52403c', '#6a5650'],
    cliff: ['#180f12', '#281a1c', '#3a2828', '#4e3836', '#664c48'],
    leaf: ['#141c10', '#1e2a16', '#2a3a1e', '#3a4c28', '#4e6234'],
    wood: ['#140c0c', '#24181a', '#382a28', '#4c3a36', '#604a44'],
    roofs: [['#201818', '#302424', '#443434', '#5a4646', '#725c5a']], wall: ['#4c4040', '#665858', '#827272', '#a08e8c'],
    rock: ['#1e1418', '#2e1e22', '#40282c', '#543638'],
    near: 'rock',
  },
};

export interface Layers { v: Vista; pal: Pal; sky: Pix; clouds: Pix; front: Pix; frame: Pix }

export function buildLayers(v: Vista): Layers {
  const pal = PAL[v.mood];
  const W = v.w, H = v.h, hz = v.horizon, S = v.seed % 100000;
  const rnd = seeded(v.seed ^ 0x5bd1e995);

  // ── 하늘
  const sky = new Pix(W, H);
  const skyBottom = v.mood === 'undersea' ? H : hz;
  for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) sky.set(x, y, pick(pal.sky, Math.min(1, y / skyBottom), x, y, 1.6));
  const sunX = W - 78, sunY = 34;
  if (pal.sun) {
    for (let r = 22; r > 14; r -= 4) for (let a = 0; a < 360; a += 6) {     // 햇무리: 바둑판으로 흩어진 빛
      const x = Math.round(sunX + Math.cos(a * Math.PI / 180) * r * (0.6 + hash(a, r, S) * 0.4)), y = Math.round(sunY + Math.sin(a * Math.PI / 180) * r * (0.6 + hash(r, a, S) * 0.4));
      if ((x + y) & 1) sky.set(x, y, pal.sky[pal.sky.length - 1]);
    }
    ball(sky, sunX, sunY, 11, pal.sun, { lift: 0.25 });
  }
  if (pal.moon) {
    ball(sky, sunX, sunY, 12, ['#a8a088', '#d0c8a8', '#ece6cc', '#fffcec'], { lift: 0.2 });
    ball(sky, sunX + 6, sunY - 3, 10, pal.sky.slice(0, 2), {});
    for (let i = 0; i < 60; i++) sky.set(hash(i, 0, S) * W, hash(i, 1, S) * hz * 0.8, i % 5 ? '#6a5c88' : '#e8e0ff');
  }
  if (v.peak) {
    const pk = v.peak;
    mountain(sky, pk.x, hz, pk.w, pk.h, pal.rock, S, v.mood === 'volcano' ? undefined : pal.cap ?? (v.mood === 'jungle' ? undefined : pal.cap), v.mood === 'volcano');
    if (v.mood === 'volcano') {                                              // 분화구의 붉은 빛
      for (let dy = 0; dy < 10; dy++) for (let dx = -14; dx <= 14; dx++) {
        const y = hz - pk.h + 2 + dy, x = pk.x + dx;
        if (sky.filled(x, y) && hash(x, y, S) < 0.9 - dy * 0.08 - Math.abs(dx) * 0.03) sky.set(x, y, dy < 2 ? '#ffd860' : dy < 5 ? '#f08030' : '#a83c28');
      }
      for (let k = 0; k < 5; k++) {                                          // 흘러내리는 용암 줄기
        let x = pk.x + (k - 2) * 6;
        for (let y = hz - pk.h + 6; y < hz - pk.h + 18 + k * 7; y++) { x += hash(k, y, S) < 0.5 ? (k < 2 ? -1 : 1) : 0; sky.set(x, y, y % 3 ? '#e85a28' : '#ffb040'); }
      }
    }
  }
  // 먼 섬: 수평선 위 낮은 실루엣
  if (v.mood !== 'sky' && v.mood !== 'undersea') for (const [fx, fw, fh] of v.far) {
    for (let x = Math.round(fx - fw / 2); x < fx + fw / 2; x++) {
      const u = (x - fx) / (fw / 2);
      const top = Math.round(hz - fh * (1 - u * u) - (hash(x >> 2, 0, S) - 0.5) * 3);
      for (let y = top; y < hz; y++) sky.set(x, y, pick(pal.far, (u < 0 ? 0.7 : 0.35) + (y - top) / fh * 0.3, x, y));
    }
  }
  // 하늘섬: 수평선 아래가 구름 바다
  if (v.mood === 'sky') {
    sky.rect(0, hz + 6, W, H, pal.cloud[3]);
    for (let row = 0; row < 4; row++) for (let x = -10; x < W + 10;) {
      const r = 8 + hash(x, row, S) * 8 - row;
      ball(sky, x, hz + 4 + row * 14, r, pal.cloud, { lift: 0.12 - row * 0.05 });
      x += Math.round(r * 1.3);
    }
  }
  // 해저: 바닥 저 멀리 바위 언덕
  if (v.mood === 'undersea') {
    for (let x = 0; x < W; x++) {
      const top = Math.round(150 - 18 * Math.sin(x * 0.02 + 1) - 10 * Math.sin(x * 0.051));
      for (let y = top; y < H; y++) sky.set(x, y, pick(pal.far, 0.5 + (y - top) * -0.01 + (hash(x >> 1, y >> 1, S) - 0.5) * 0.3, x, y));
    }
  }

  // ── 뭉게구름 띠 (가로로 감아 흐른다)
  const clouds = new Pix(W, Math.max(1, hz));
  if (v.mood !== 'undersea') for (const [cx, by, size] of v.clouds) {
    const span = 34 + size * 18, n = 6 + size * 3;
    const puffs: [number, number, number][] = [];
    for (let i = 0; i < n; i++) {
      const u = i / (n - 1);
      const r = (5 + rnd() * 5 + size * 2) * (1 - Math.abs(u - 0.5) * 0.9);
      puffs.push([cx - span / 2 + u * span + (rnd() - 0.5) * 6, by - r * 0.55 - (1 - Math.abs(u - 0.5) * 2) * size * 4, r]);
    }
    puffs.sort((a, b) => b[2] - a[2]);
    for (const [px, py, r] of puffs) for (const ox of [0, -W, W]) ball(clouds, px + ox, py, r, pal.cloud, { maxY: by });
    for (let x = cx - span / 2 - 2; x < cx + span / 2 + 2; x += 5) for (const ox of [0, -W, W]) ball(clouds, x + ox, by - 2, 3.5, pal.cloud, { maxY: by, lift: -0.15 });
  }

  // ── 섬 (앞층)
  const front = new Pix(W, H);
  const t0 = v.terraces[0];
  const floating = v.mood === 'sky';
  const bottomAt = (x: number) => floating ? Math.round(t0.y + 22 + 30 * Math.sin(Math.min(1, (x - v.landX) / (W - v.landX)) * Math.PI) + (hash(x >> 2, 9, S) - 0.5) * 6) : H;
  const edgeAt = (y: number) => v.mood === 'undersea' ? -1 : Math.round(v.landX - Math.max(0, y - t0.y) * (floating ? -0.4 : 0.32) + (hash(y >> 2, 5, S) - 0.5) * 5);
  const topAt = (x: number) => { let y = H; for (const t of v.terraces) if (x >= t.x0 && x < t.x1) y = t.y; return y; };

  // 섬 뒤 언덕 숲
  const backHill = v.mood !== 'undersea' && v.mood !== 'desert';
  if (backHill) {
    const hx0 = v.landX + 20;
    const hillLeaf = v.mood === 'snow' ? pal.leaf : pal.leaf;
    for (let x = hx0; x < W + 20; x += 13 + Math.floor(hash(x, 0, S) * 8)) {
      const gy = Math.min(topAt(Math.min(W - 1, x)), topAt(Math.min(W - 1, x + 10)));
      if (v.mood === 'snow' || v.mood === 'volcano') pineTree(front, x, gy + 4, 0, pal.leaf, pal.wood, S + x, v.mood === 'snow' ? pal.topRamp : undefined);
      else if (v.mood === 'mist') deadTree(front, x, gy + 2, 1, pal.wood, S + x);
      else leaves(front, x, gy - 8 - hash(x, 1, S) * 10, 12 + hash(x, 2, S) * 6, 12 + hash(x, 3, S) * 5, hillLeaf.slice(0, 4), S + x, -0.25);
    }
  }
  if (v.mood === 'desert') {                                                // 모래 언덕
    for (let x = v.landX + 10; x < W; x++) {
      const top = Math.round(t0.y - (24 + 12 * Math.sin((x - v.landX) * 0.03 + 1)) * Math.min(1, (x - v.landX - 10) / 50));
      for (let y = top; y < t0.y + 2; y++) front.set(x, y, pick(pal.topRamp, 0.75 - (y - top) * 0.012 - (Math.cos((x - v.landX) * 0.03 + 1) > 0 ? 0 : 0.2), x, y));
    }
  }

  // 땅 몸통: 자갈 흙, 바다 쪽은 큰 바위 절벽
  const inside = (x: number, y: number) => x >= edgeAt(y) && y >= topAt(x) + 3 && y < bottomAt(x);
  const sand = pal.top === 'sand';
  cobble(front, 0, 0, W, H, inside, pal.body, sand ? 8 : 6, sand ? 4 : 5, S,
    (x, y) => -Math.max(0, (y - topAt(x)) / 90) * 0.5 - (floating ? Math.max(0, (y - t0.y) / 60) * 0.3 : 0));
  cobble(front, 0, 0, W, H, (x, y) => inside(x, y) && x < edgeAt(y) + 18 + hash(y >> 2, 2, S) * 6, pal.cliff, 11, 8, S + 1,
    (x, y) => 0.12 - (x - edgeAt(y)) * 0.012);
  // 단과 단 사이 벽은 왼쪽을 향해 밝다
  for (let i = 1; i < v.terraces.length; i++) {
    const t = v.terraces[i], lowY = v.terraces[i - 1].y;
    cobble(front, t.x0, t.y, t.x0 + 10, lowY + 3, () => true, pal.cliff, 9, 7, S + 2, (x) => 0.18 - (x - t.x0) * 0.02);
  }
  // 윗면
  for (const t of v.terraces) {
    const x0 = t === t0 ? edgeAt(t.y) : t.x0;
    if (pal.top === 'grass') { stones(front, x0, t.x1, t.y + 4, pal.stone, S); grass(front, x0, t.x1, t.y, pal.topRamp, S); }
    else if (pal.top === 'snow') { stones(front, x0, t.x1, t.y + 4, pal.body, S); snowCap(front, x0, t.x1, t.y, pal.topRamp, S); }
    else if (pal.top === 'sand') grass(front, x0, t.x1, t.y, pal.topRamp, S, { blades: 0.04, drip: false, thick: 4 });
    else { grass(front, x0, t.x1, t.y, pal.topRamp, S, { blades: 0.15, drip: false, thick: 4 }); }
  }
  // 하늘섬 아래 매달린 바위
  if (floating) for (let i = 0; i < 6; i++) {
    const x = v.landX + 20 + i * ((W - v.landX) / 6) + hash(i, 0, S) * 10, y = bottomAt(Math.round(x)) - 2;
    for (let k = 0; k < 6 + hash(i, 1, S) * 10; k++) for (let dx = -3 + (k >> 2); dx <= 3 - (k >> 2); dx++) front.set(x + dx, y + k, pick(pal.cliff, 0.5 - dx * 0.1, x + dx, y + k));
  }

  // 잔교
  if (v.mood !== 'sky' && v.mood !== 'undersea' && v.mood !== 'blossom') {
    const py = t0.y + 3, x0 = v.landX - 44, x1 = edgeAt(py) + 4;
    for (const postX of [x0 + 2, x0 + 20, x1 - 10]) for (let y = py + 3; y < H; y++) { front.set(postX, y, pal.wood[2]); front.set(postX + 1, y, pal.wood[1]); front.set(postX + 2, y, pal.wood[0]); }
    for (let x = x0; x < x1; x++) for (let k = 0; k < 4; k++) front.set(x, py + k, (x - x0) % 5 === 4 ? pal.wood[0] : pal.wood[k === 0 ? 4 : k === 3 ? 1 : 3 - ((x >> 3) & 1)]);
  }

  // 집
  for (const hs of v.houses) {
    const roof = pal.roofs[hs.roof % pal.roofs.length];
    house(front, hs.x, hs.y + 1, hs.w, hs.h, { roof, wall: pal.wall, frame: pal.frame, lit: v.mood === 'mist', kind: pal.houseKind, snow: v.mood === 'snow' ? pal.topRamp : undefined }, S + hs.x);
  }
  // 나무 (다시마는 흔들리므로 프레임마다)
  for (const tr of v.trees) {
    const g = tr.y + 2;
    switch (tr.kind) {
      case 'broad': broadTree(front, tr.x, g, tr.size, pal.leaf, pal.wood, S + tr.x); break;
      case 'blossom': broadTree(front, tr.x, g, tr.size, pal.leaf, pal.wood, S + tr.x); break;
      case 'pine': pineTree(front, tr.x, g, tr.size, v.mood === 'blossom' ? LEAF : pal.leaf, pal.wood, S + tr.x, v.mood === 'snow' ? pal.topRamp : undefined); break;
      case 'palm': palmTree(front, tr.x, g, tr.size, v.mood === 'desert' ? pal.leaf : LEAF, pal.wood, S + tr.x); break;
      case 'cactus': cactus(front, tr.x, g, tr.size, ['#1c3c1c', '#2c5a24', '#407c2c', '#5c9c38', '#84c050']); break;
      case 'dead': deadTree(front, tr.x, g, tr.size, pal.wood, S + tr.x); break;
      case 'coral': coral(front, tr.x, g, tr.size, CORALS[tr.x % CORALS.length], S + tr.x); break;
      case 'kelp': break;
    }
  }

  // ── 앞쪽 풀숲: 화면 아래 왼쪽과 위 왼쪽을 감싸는 가장 가까운 층
  nearLayer(front, v, pal, S);

  return { v, pal, sky, clouds, front, frame: new Pix(W, H) };
}

const CORALS: Ramp[] = [
  ['#6a1c34', '#a02c48', '#d44c62', '#f07c84', '#ffb0a8'],
  ['#6a3c10', '#a0601c', '#d48c30', '#f0b450', '#ffd890'],
  ['#3c1c6a', '#5a2ca0', '#7c4cd0', '#a07cec', '#c8b0ff'],
];

function nearLayer(p: Pix, v: Vista, pal: Pal, S: number) {
  const W = v.w, H = v.h;
  const ledge = (x1: number, y: number) => {
    const inside = (x: number, yy: number) => yy >= y + 3 + Math.max(0, x - x1 + 14) * 1.4 && x < x1;
    cobble(p, 0, y, x1, H, inside, pal.body, 6, 5, S + 9, (x, yy) => -0.25 - (yy - y) * 0.01);
  };
  switch (pal.near) {
    case 'leaves': {
      const y = H - 18;
      ledge(96, y);
      stones(p, 0, 84, y + 4, pal.stone, S + 3);
      grass(p, 0, 86, y, pal.topRamp, S + 3, { blades: 0.8 });
      for (let i = 0; i < 6; i++) {                                         // 풀꽃
        const fx = 6 + Math.floor(hash(i, 0, S) * 76), fy = y - 3 - Math.floor(hash(i, 1, S) * 3);
        const c = v.mood === 'blossom' ? '#f8a0c0' : i % 2 ? '#f8d040' : '#f86070';
        p.set(fx, fy, c); p.set(fx - 1, fy + 1, c); p.set(fx + 1, fy + 1, c); p.set(fx, fy + 2, c); p.set(fx, fy + 1, '#fff8e0');
      }
      leaves(p, -8, 2, 62, 26, pal.leaf, S + 11, -0.05);                   // 위 왼쪽 가지 끝의 잎
      leaves(p, 40, -4, 34, 16, pal.leaf, S + 12, 0.05);
      break;
    }
    case 'snow': {
      const y = H - 18;
      ledge(96, y);
      snowCap(p, 0, 86, y, pal.topRamp, S + 3);
      pineTree(p, 18, y + 2, 2, pal.leaf, pal.wood, S + 5, pal.topRamp);
      break;
    }
    case 'dune':
      for (let x = 0; x < 170; x++) {
        const u = x / 170;
        const top = Math.round(H - 26 + u * u * 30 - 6 * Math.sin(x * 0.06));
        const slope = Math.cos(x * 0.06);
        for (let y = top; y < H; y++) p.set(x, y, pick(pal.topRamp, (slope > 0 ? 0.62 : 0.85) - (y - top) * 0.025 + (y === top ? 0.15 : 0), x, y));
        if (hash(x, 0, S) < 0.08) p.set(x, top + 3 + Math.floor(hash(x, 1, S) * 8), pal.topRamp[1]);
      }
      break;
    case 'dead': {
      const y = H - 16;
      ledge(80, y);
      grass(p, 0, 72, y, pal.topRamp, S + 3, { blades: 0.4 });
      deadTree(p, 22, y + 2, 2, pal.wood, S + 6);
      break;
    }
    case 'rock': {
      const y = H - 20;
      ledge(100, y);
      grass(p, 0, 90, y, pal.topRamp, S + 3, { blades: 0.1, drip: false, thick: 4 });
      for (let i = 0; i < 5; i++) ball(p, 10 + i * 18, y - 3, 4 + hash(i, 0, S) * 3, pal.cliff, { maxY: y + 2 });
      break;
    }
    case 'reef':
      for (let i = 0; i < 3; i++) {                                         // 이끼 낀 바위
        const bx = 230 + i * 60 + hash(i, 4, S) * 20, r = 10 + hash(i, 5, S) * 8;
        ball(p, bx, v.terraces[0].y + 2, r, pal.body, { maxY: v.terraces[0].y + 4 });
        leaves(p, bx - 2, v.terraces[0].y + 2 - r * 0.7, r * 0.7, 3, pal.leaf, S + i, 0.1);
      }
      for (let i = 0; i < 4; i++) coral(p, 14 + i * 22, H - 2, 2, CORALS[i % CORALS.length], S + i);
      break;
    case 'cloud':
      for (let x = -10; x < W + 10;) { const r = 9 + hash(x, 0, S) * 9; ball(p, x, H + 4 - r * 0.2, r, pal.cloud, { lift: 0.1 }); x += Math.round(r * 1.4); }
      break;
  }
}

/** 한 프레임을 그린다. t는 프레임 수 (초당 60) */
export function renderFrame(L: Layers, t: number): Pix {
  const { v, pal, frame } = L;
  const W = v.w, H = v.h, hz = v.horizon, S = v.seed % 100000;
  frame.copyFrom(L.sky);
  frame.blitWrap(L.clouds, t * 0.04, 0);

  // 바다: 수평선 쪽이 밝고 앞쪽이 깊다. 물결 반짝임은 줄마다 다른 속도로 흐른다
  if (v.mood !== 'sky' && v.mood !== 'undersea') {
    const sunX = W - 78;
    for (let y = hz; y < H; y++) {
      const d = (y - hz) / (H - hz);
      const len = 2 + Math.floor(d * 10), speed = 0.05 + d * 0.25;
      for (let x = 0; x < W; x++) {
        let c = pick(pal.sea, 1 - Math.pow(d, 0.6), x, y, 1.2);
        if (y === hz) c = pal.sea[pal.sea.length - 1];
        const seg = Math.floor((x + t * speed * ((y & 1) ? 1 : -0.6) + 4096) / (len * 3));
        const hsh = hash(seg, y, S);
        const near = pal.sun && Math.abs(x - sunX) < 14 + d * 20;          // 해 아래 반짝이는 길
        if (hsh < (near ? 0.55 : 0.12) && (x + 4096 + Math.floor(t * speed)) % (len * 3) < len) c = pal.sea[Math.min(pal.sea.length - 1, near ? pal.sea.length - 1 : pal.sea.length - 2)];
        frame.set(x, y, c);
      }
    }
    // 섬 기슭의 하얀 물거품: 몇 줄에만 짧게, 밀려왔다 빠진다
    const t0 = v.terraces[0];
    for (let y = Math.max(hz + 8, t0.y + 10); y < H; y += 9) {
      const ex = Math.round(v.landX - Math.max(0, y - t0.y) * 0.32) - 1;
      const w = 2 + Math.round((Math.sin(t * 0.04 + y) + 1) * 3);
      for (let k = 0; k < w; k++) { frame.set(ex - k, y, k < 2 ? '#ffffff' : pal.sea[pal.sea.length - 1]); if (k < w - 2) frame.set(ex - k, y + 1, pal.sea[pal.sea.length - 2]); }
    }
  }

  // 화산 연기
  if (v.mood === 'volcano' && v.peak) {
    for (let i = 0; i < 7; i++) {
      const k = ((t * 0.15 + i * 14) % 98) / 98;
      ball(frame, v.peak.x + Math.sin(i * 2.1 + k * 3) * 10 + k * 30, v.horizon - v.peak.h - 4 - k * 70, 5 + k * 12, ['#1e1418', '#2e2226', '#40343a', '#56484c', '#6c5e60'], { lift: -0.1 });
    }
  }
  // 밀림 산의 구름 띠
  if (v.mood === 'jungle' && v.peak) for (let x = v.peak.x - v.peak.w / 2; x < v.peak.x + v.peak.w / 2; x += 2)
    for (let k = 0; k < 6; k++) if (((x + k + Math.floor(t / 12)) & 3) === 0) frame.blend(x, hz - v.peak.h * 0.55 + k, '#e8f4ec', 0.5);

  // 배
  if (v.mood !== 'sky' && v.mood !== 'undersea') {
    const bob = Math.round(Math.sin(t * 0.05) * 1.2);
    const bx = v.sailing ? ((v.boatX + t * 0.08) % (v.landX - 60)) : v.boatX;
    boat(frame, Math.round(bx), hz + 44 + bob, v.mood === 'mist' ? ['#3a3448', '#4c4458', '#625a6c', '#7a7284'] : ['#b8b0a0', '#d8d0bc', '#f0ead8', '#ffffff'],
      pal.wood, v.mood === 'mist' ? '#5a3448' : '#d84030');
  }
  // 다시마
  if (v.mood === 'undersea') for (const tr of v.trees) if (tr.kind === 'kelp') kelp(frame, tr.x, tr.y + 2, tr.size, pal.leaf, t);
  frame.blit(L.front, 0, 0);
  if (v.baseX !== null) flagTower(frame, v.baseX, topOf(v, v.baseX) + 2, ['#4a4a52', '#6a6a74', '#8c8c96', '#b0b0b8', '#d4d4da'], t);

  weather(frame, v, t, S);
  return frame;
}

function topOf(v: Vista, x: number) { for (const t of v.terraces) if (x >= t.x0 && x < t.x1) return t.y; return v.terraces[v.terraces.length - 1].y; }

function weather(p: Pix, v: Vista, t: number, S: number) {
  const W = v.w, H = v.h;
  const fall = (n: number, vx: number, vy: number, draw: (x: number, y: number, i: number) => void) => {
    for (let i = 0; i < n; i++) {
      const x = ((hash(i, 0, S) * W + t * vx * (0.6 + hash(i, 2, S) * 0.8)) % W + W) % W;
      const y = ((hash(i, 1, S) * H + t * vy * (0.6 + hash(i, 3, S) * 0.8)) % H + H) % H;
      draw(Math.round(x + Math.sin(t * 0.03 + i) * 3), Math.round(y), i);
    }
  };
  switch (v.mood) {
    case 'snow': fall(90, -0.1, 0.35, (x, y, i) => { p.set(x, y, '#ffffff'); if (i % 3 === 0) { p.set(x + 1, y, '#ffffff'); p.set(x, y + 1, '#ffffff'); p.set(x + 1, y + 1, '#dce8f4'); } }); break;
    case 'blossom': fall(40, 0.25, 0.22, (x, y, i) => { p.set(x, y, '#ffc8dc'); p.set(x + 1, y, i % 2 ? '#f48cb0' : '#ffe4ee'); }); break;
    case 'volcano': fall(50, 0.05, 0.2, (x, y, i) => p.set(x, y, i % 4 ? '#8a7a76' : '#f08040')); break;
    case 'undersea':
      for (let i = 0; i < 9; i++) {                                          // 물고기 떼
        const x = Math.round(((t * 0.3 + (i % 3) * 9 + hash(i, 7, S) * 6) % (W + 60)) - 30), y = Math.round(60 + Math.floor(i / 3) * 7 + (i % 3) * 3 + Math.sin(t * 0.04 + i) * 2);
        for (let k = 0; k < 5; k++) p.set(x + k, y, k < 2 ? '#f8d060' : '#f0a040');
        p.set(x + 1, y - 1, '#f8d060'); p.set(x + 2, y + 1, '#f0a040'); p.set(x - 1, y - 1, '#f0a040'); p.set(x - 1, y + 1, '#f0a040'); p.set(x + 4, y, '#202020');
      }
      fall(30, 0, -0.25, (x, y, i) => { const r = 1 + (i % 3); for (let a = 0; a < 8; a++) p.set(x + Math.round(Math.cos(a * 0.785) * r), y + Math.round(Math.sin(a * 0.785) * r), '#a8e0f8'); p.set(x - 1, y - 1, '#ffffff'); });
      for (let i = 0; i < 4; i++) {                                          // 위에서 내려오는 빛줄기
        const x0 = 30 + i * 100 + Math.sin(t * 0.01 + i) * 8;
        for (let y = 0; y < H * 0.8; y++) for (let k = 0; k < 10; k++) if (((k + y) & 1) === 0) p.blend(x0 + y * 0.35 + k, y, '#c8f0ff', 0.12 * (1 - y / (H * 0.8)));
      }
      break;
    case 'mist':
      for (let b = 0; b < 3; b++) {                                          // 흐르는 안개 띠
        const y0 = v.horizon - 6 + b * 26;
        for (let y = y0; y < y0 + 8; y++) for (let x = 0; x < W; x++) {
          const wave = Math.sin((x + t * (0.2 + b * 0.1)) * 0.03 + b) * 4;
          if (Math.abs(y - y0 - 4 - wave) < 3 && ((x + y) & 1) === 0) p.blend(x, y, '#8a80a8', 0.35);
        }
      }
      break;
    case 'harbor': case 'desert': case 'sky':
      for (let i = 0; i < 3; i++) {                                          // 갈매기
        const x = Math.round(((hash(i, 0, S) * W + t * (0.2 + i * 0.05)) % (W + 40)) - 20), y = Math.round(30 + i * 14 + Math.sin(t * 0.02 + i) * 4);
        const flap = Math.floor(t / 12 + i) % 2;
        const c = v.mood === 'desert' ? '#5a2c24' : '#f8f8f8';
        p.set(x, y, c); p.set(x - 1, y - flap, c); p.set(x - 2, y - 1, c); p.set(x + 1, y - flap, c); p.set(x + 2, y - 1, c);
      }
      break;
    default: break;
  }
}
