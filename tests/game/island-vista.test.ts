// tests/game/island-vista.test.ts — 섬 풍경 픽셀 그림의 설계도
import { describe, expect, it } from 'vitest';
import { buildVista, moodOf, VISTA_COLS } from '../../src/ui/vista/vista';
import { vistaViewOf, MARINE_BASE_PORTS } from '../../src/ui/vista/vistaView';
import { ISLAND_CLIMATE } from '../../src/data/climates';
import { SEAS } from '../../src/shared/data/seas';
import { newLife5 } from '../../src/core/state';

const ALL_PORTS = SEAS.flatMap((s) => s.ports);

describe('섬 풍경', () => {
  it('기후 이름으로 분위기를 고른다', () => {
    expect(moodOf(undefined)).toBe('harbor');
    expect(moodOf('겨울섬')).toBe('snow');
    expect(moodOf('가뭄에 마른 사막')).toBe('desert');
    expect(moodOf('태고의 밀림')).toBe('jungle');
    expect(moodOf('하늘섬')).toBe('sky');
    expect(moodOf('매연이 걷힌 하늘')).toBe('harbor');
    expect(moodOf('해저 만 미터')).toBe('undersea');
    expect(moodOf('쇄국의 나라')).toBe('blossom');
    expect(moodOf('마의 삼각지대')).toBe('mist');
    expect(moodOf('불과 얼음의 섬')).toBe('volcano');
  });

  it('같은 섬은 언제나 같은 그림, 다른 섬은 다른 그림', () => {
    const a = buildVista({ island: '시럽 마을' });
    expect(buildVista({ island: '시럽 마을' })).toEqual(a);
    expect(buildVista({ island: '로그타운' })).not.toEqual(a);
  });

  it.each(ALL_PORTS)('%s: 집 · 나무 · 기지 탑이 그림 안에서 겹치지 않는다', (island) => {
    const climate = ISLAND_CLIMATE[island]?.name;
    for (const base of [false, true]) {
      const v = buildVista({ island, climate, base });
      expect(v.tops).toHaveLength(VISTA_COLS);
      const used = new Map<number, string>();
      const claim = (x: number, who: string) => { expect(used.get(x), `${island} ${x}: ${who} / ${used.get(x)}`).toBeUndefined(); used.set(x, who); };
      for (const hs of v.houses) {
        expect(hs.x).toBeGreaterThanOrEqual(v.landX);
        expect(hs.x + hs.w).toBeLessThanOrEqual(v.base ? VISTA_COLS - 3 : VISTA_COLS);
        for (let x = hs.x; x < hs.x + hs.w; x++) { claim(x, 'house'); expect(v.tops[x]).toBe(v.tops[hs.x]); }
      }
      for (const [x, big] of v.trees) for (const c of big ? [x - 1, x, x + 1] : [x]) {
        expect(c).toBeGreaterThanOrEqual(v.landX); expect(c).toBeLessThan(VISTA_COLS);
        claim(c, 'tree');
      }
      if (v.base) for (let x = VISTA_COLS - 3; x < VISTA_COLS; x++) expect(used.get(x)).toBeUndefined();
    }
  });

  it('지금 인생에서 섬 · 기후 · 항해 여부를 넘긴다', () => {
    const s = newLife5(3);
    const v = vistaViewOf(s);
    expect(v.input.island).toBe(s.hero.island);
    expect(v.input.base).toBe(s.hero.standing === 'marine' || MARINE_BASE_PORTS.has(s.hero.island));
    expect(v.input.sailing).toBe(!!s.passage);
  });
});
