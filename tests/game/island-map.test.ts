// tests/game/island-map.test.ts — 섬 지도(Kenney 타일) 만들기
import { describe, expect, it } from 'vitest';
import { buildIslandMap, themeOf, type IslandMap } from '../../src/ui/map/islandMap';
import { mapViewOf, MARINE_BASE_PORTS } from '../../src/ui/map/mapView';
import { SHEET_COLS } from '../../src/ui/map/tiles';
import { SEAS } from '../../src/shared/data/seas';
import { newLife5 } from '../../src/core/state';

const ALL_PORTS = SEAS.flatMap((s) => s.ports);
const g = (m: IslandMap, x: number, y: number) => m.ground[y * m.w + x];

/** 시트 크기: 가로 칸 수 × 세로 칸 수 */
const SHEET_TILES = { town: 12 * 11, urban: 27 * 18, sea: 7 };

describe('섬 지도', () => {
  it('같은 섬은 언제나 같은 지도, 다른 섬은 다른 지도', () => {
    const a = buildIslandMap({ island: '시럽 마을', base: false });
    expect(buildIslandMap({ island: '시럽 마을', base: false })).toEqual(a);
    expect(buildIslandMap({ island: '로그타운', base: false }).over).not.toEqual(a.over);
  });

  it.each(ALL_PORTS)('%s: 가장자리는 바다, 잔교 끝은 바다에 닿고 모든 타일 번호가 시트 안에 있다', (island) => {
    for (const base of [false, true]) {
      const m = buildIslandMap({ island, base });
      expect(m.ground.length).toBe(m.w * m.h);
      for (let x = 0; x < m.w; x++) { expect(g(m, x, 0)).toBe('sea'); }
      for (let y = 0; y < m.h; y++) { expect(g(m, 0, y)).toBe('sea'); expect(g(m, m.w - 1, y)).toBe('sea'); }
      // 주인공 자리: 광장 위, 잔교 위
      expect(g(m, m.spots.town.x, m.spots.town.y)).toBe('plaza');
      expect(g(m, m.spots.pier.x, m.spots.pier.y)).toBe('pier');
      // 잔교는 땅에서 바다로 이어진다
      const below = m.spots.pier.y + 1 < m.h ? g(m, m.spots.pier.x, m.spots.pier.y + 1) : 'sea';
      expect(['sea', 'quay']).toContain(below);
      for (const ref of [...m.floor, ...m.over]) {
        if (!ref) continue;
        expect(ref[1]).toBeGreaterThanOrEqual(0);
        expect(ref[1]).toBeLessThan(SHEET_TILES[ref[0]]);
        expect(SHEET_COLS[ref[0]]).toBeGreaterThan(0);
      }
      // 구역: 항구 · 마을 · 숲은 늘, 해군 기지는 있을 때만. 구역은 지도 안에 있다
      const ids = m.zones.map((z) => z.id).sort();
      expect(ids).toEqual(base ? ['base', 'harbor', 'town', 'woods'] : ['harbor', 'town', 'woods']);
      for (const z of m.zones) {
        expect(z.x).toBeGreaterThan(0); expect(z.y).toBeGreaterThan(0);
        expect(z.x + z.w).toBeLessThan(m.w); expect(z.y + z.h).toBeLessThan(m.h);
      }
    }
  });

  it('해군 기지와 마을 집이 겹치지 않는다 (기지 땅 위에는 지붕이 기지 막사뿐)', () => {
    for (const island of ALL_PORTS) {
      const m = buildIslandMap({ island, base: true });
      const b = m.zones.find((z) => z.id === 'base')!;
      const t = m.zones.find((z) => z.id === 'town')!;
      const overlap = b.x < t.x + t.w && t.x < b.x + b.w && b.y < t.y + t.h && t.y < b.y + b.h;
      expect(overlap, island).toBe(false);
    }
  });

  it('기후 이름으로 지도 계절을 고른다', () => {
    expect(themeOf('겨울섬')).toBe('snow');
    expect(themeOf('가뭄에 마른 사막')).toBe('desert');
    expect(themeOf(undefined)).toBe('temperate');
  });

  it('해군이거나 기지가 있는 항구면 기지를 세우고, 항해 중이면 잔교에 선다', () => {
    const s = newLife5(3);
    const v = mapViewOf(s);
    expect(v.input.island).toBe(s.hero.island);
    expect(v.input.base).toBe(s.hero.standing === 'marine' || MARINE_BASE_PORTS.has(s.hero.island));
    expect(v.at).toBe(s.passage ? 'pier' : 'town');
    s.hero.standing = 'marine';
    expect(mapViewOf(s).input.base).toBe(true);
  });
});
