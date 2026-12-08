// tests/game/island-vista.test.ts — 섬 풍경 픽셀 그림의 설계도와 그리기
import { describe, expect, it } from 'vitest';
import { buildVista, moodOf, BASE_SPAN, VISTA_W, type Mood } from '../../src/ui/vista/vista';
import { buildLayers, renderFrame } from '../../src/ui/vista/scene';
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
      const spans: [number, number, string][] = [];
      const claim = (a: number, b: number, who: string) => {
        for (const [s, e, w] of spans) expect(b <= s || a >= e, `${island}: ${who} ${a}-${b} / ${w} ${s}-${e}`).toBe(true);
        spans.push([a, b, who]);
      };
      const right = v.baseX !== null ? VISTA_W - BASE_SPAN : VISTA_W;
      for (const hs of v.houses) {
        const t = v.terraces.find((tr) => hs.x >= tr.x0 && hs.x + hs.w <= tr.x1);
        expect(t, `${island}: 집이 한 단 위에 있다`).toBeDefined();
        expect(hs.y).toBe(t!.y);
        expect(hs.x + hs.w).toBeLessThanOrEqual(right);
        claim(hs.x, hs.x + hs.w, 'house');
      }
      for (const tr of v.trees) {
        expect(tr.x - tr.w / 2).toBeGreaterThanOrEqual(v.landX);
        expect(tr.x + tr.w / 2).toBeLessThanOrEqual(right);
        claim(tr.x - tr.w / 2, tr.x + tr.w / 2, tr.kind);
      }
    }
  });

  it('분위기 아홉 가지 모두 그려지고, 빈 칸 없이 화면을 채운다', () => {
    const climates: Record<Mood, string | undefined> = {
      harbor: undefined, jungle: '태고의 밀림', snow: '겨울섬', desert: '가뭄에 마른 사막', blossom: '쇄국의 나라',
      mist: '마의 삼각지대', sky: '하늘섬', undersea: '해저 만 미터', volcano: '불과 얼음의 섬',
    };
    for (const [mood, climate] of Object.entries(climates)) {
      const v = buildVista({ island: '시럽 마을', climate, base: true, sailing: mood === 'harbor' });
      expect(v.mood).toBe(mood);
      const L = buildLayers(v);
      const f = renderFrame(L, 0);
      expect(f.data.every((px) => px !== 0), `${mood}: 투명한 칸이 남았다`).toBe(true);
      // 움직이는 그림: 시간이 지나면 무언가 달라진다
      const before = f.data.slice();
      expect(renderFrame(L, 300).data.some((px, i) => px !== before[i]), `${mood}: 움직이지 않는다`).toBe(true);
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
