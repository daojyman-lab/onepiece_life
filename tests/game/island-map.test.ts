// tests/game/island-map.test.ts — 섬 지도(횡스크롤, Kenney Pixel Platformer 타일) 만들기
import { describe, expect, it } from 'vitest';
import { buildIslandMap, LAND_TOP, SEA_TOP, themeOf } from '../../src/ui/map/islandMap';
import { mapViewOf, MARINE_BASE_PORTS } from '../../src/ui/map/mapView';
import { SHEET_TILES } from '../../src/ui/map/tiles';
import { SEAS } from '../../src/shared/data/seas';
import { newLife5 } from '../../src/core/state';

const ALL_PORTS = SEAS.flatMap((s) => s.ports);

describe('섬 지도 (횡스크롤)', () => {
  it('같은 섬은 언제나 같은 지도, 다른 섬은 다른 지도', () => {
    const a = buildIslandMap({ island: '시럽 마을', base: false });
    expect(buildIslandMap({ island: '시럽 마을', base: false })).toEqual(a);
    expect(buildIslandMap({ island: '로그타운', base: false }).props).not.toEqual(a.props);
  });

  it.each(ALL_PORTS)('%s: 바다로 시작해 바다로 끝나고, 구역이 차례대로 놓인다', (island) => {
    for (const base of [false, true]) for (const theme of ['temperate', 'snow', 'desert'] as const) {
      const m = buildIslandMap({ island, base, theme });
      expect(m.cols.length).toBe(m.w);
      expect(m.ground.length).toBe(m.w * m.h);
      expect(m.cols[0].kind).toBe('sea');
      expect(m.cols[m.w - 1].kind).toBe('sea');
      // 왼쪽부터 숲 → 마을 → (기지) → 항구
      expect(m.zones.map((z) => z.id)).toEqual(base ? ['woods', 'town', 'base', 'harbor'] : ['woods', 'town', 'harbor']);
      for (let i = 1; i < m.zones.length; i++) expect(m.zones[i].x).toBeGreaterThanOrEqual(m.zones[i - 1].x + m.zones[i - 1].w);
      // 주인공 자리: 광장은 뭍 위, 잔교 끝은 물 위의 널
      expect(m.cols[m.spots.town.x].kind).toBe('harbor');
      expect(m.cols[m.spots.pier.x].kind).toBe('pier');
      expect(m.ground[m.spots.pier.row * m.w + m.spots.pier.x]).not.toBeNull();
      expect(m.spots.town.row).toBe(LAND_TOP);
      // 땅 위로 솟는 것(나무 · 문)은 하늘 안에 있고, 물 칸에는 수면 타일이 있다
      for (let x = 0; x < m.w; x++) {
        const c = m.cols[x];
        if (c.kind === 'sea' || c.kind === 'pier') expect(m.ground[SEA_TOP * m.w + x]).not.toBeNull();
        else expect(m.ground[c.top * m.w + x]).not.toBeNull();
      }
      for (const ref of [...m.ground, ...m.props]) {
        if (ref === null) continue;
        expect(ref).toBeGreaterThanOrEqual(0);
        expect(ref).toBeLessThan(SHEET_TILES);
      }
      // 집은 마을 칸 안에, 문은 집 폭 안에
      for (const hs of m.houses) {
        for (let x = hs.x; x < hs.x + hs.w; x++) expect(m.cols[x].kind).toBe('town');
        expect(hs.door).toBeGreaterThanOrEqual(0); expect(hs.door).toBeLessThan(hs.w);
      }
      expect(!!m.base).toBe(base);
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
