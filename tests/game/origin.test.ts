import { describe, expect, it } from 'vitest';
import { autoplay5 } from '../../src/core/autoplay';
import { buildEnding } from '../../src/core/ending';
import { normalizeLife5 } from '../../src/core/load';
import { emptyMeta5 } from '../../src/core/meta';
import { beginOrigin, originHelp, originView, progressOrigin } from '../../src/core/origin';
import { apply5, invariants5 } from '../../src/core/reduce';
import { newLife5 } from '../../src/core/state';
import { openTurning } from '../../src/core/turning';
import type { Life5, Lineage, Wealth } from '../../src/core/types';
import { ORIGINS, type OriginId } from '../../src/data/origins';
import { TURNING_BY_ID } from '../../src/data/turnings';

const backgrounds: [Lineage, Wealth, OriginId][] = [
  ['orphan', 'poor', 'cloth'], ['commoner', 'poor', 'bowl'], ['commoner', 'comfortable', 'clock'],
  ['marineFamily', 'common', 'bell'], ['outcast', 'poor', 'gate'],
];
function born(lineage: Lineage = 'commoner', wealth: Wealth = 'poor') {
  const s = newLife5(44, { lineage, wealth });
  s.pending = null;
  return s;
}
function open(s: Life5, age: number) {
  s.age = age;
  const id = progressOrigin(s);
  if (!id || !openTurning(s, TURNING_BY_ID[id]) || s.pending?.kind !== 'door') throw Error('열리지 않은 장면 ' + id);
  expect(s.pending.body).not.toMatch(/undefined|null|\{.+?\}/);
  return s.pending;
}
function answer(s: Life5, index: number) {
  apply5(s, { type: 'answer', index });
  expect(s.pending).toBeNull();
}

describe('출생에서 시작한 고향 이야기', () => {
  for (const [lineage, wealth, id] of backgrounds) it(id + '의 모든 경로가 선택창 저장을 거쳐 5년 뒤 단 한 번 돌아온다', () => {
    const variants = new Set<string>();
    for (const child of [0, 1]) for (const youth of [0, 1]) for (const adult of [0, 1, 2]) {
      let s = born(lineage, wealth);
      expect(s.origin?.id).toBe(id);
      expect(s.log.some(line => line.text.includes(ORIGINS[id].beginning.split('.')[0]))).toBe(true);
      const cursor = s.rng.cursor;
      beginOrigin(s);
      expect(s.rng.cursor).toBe(cursor);
      for (const [age, index, stage] of [[6, child, 'child'], [13, youth, 'youth' + child], [21, adult, 'adult' + youth]] as const) {
        if (age === 21) {
          s.age = 18;
          expect(progressOrigin(s)).toBeNull();
          expect(s.origin?.reminder?.text).toContain(ORIGINS[id].news[youth]);
        }
        const p = open(s, age);
        expect(p.turning).toBe('origin_' + id + '_' + stage);
        expect(p.doors[index].locked).toBeNull();
        const read = normalizeLife5(JSON.parse(JSON.stringify(s)));
        expect(read?.pending).toEqual(p);
        s = read!;
        const before = s.log.at(-1)?.id;
        answer(s, index);
        expect(s.log.at(-1)?.id).not.toBe(before);
        expect(progressOrigin(s)).toBeNull();
      }
      s.age = 25;
      progressOrigin(s);
      expect(s.origin?.later).toBeUndefined();
      s.age++;
      progressOrigin(s);
      const seq = s.seq;
      progressOrigin(s);
      expect(s.seq).toBe(seq);
      expect((s.news ?? []).filter(n => n.id === 'origin:' + id)).toHaveLength(adult === 1 ? 0 : 1);
      expect(s.origin?.later?.age).toBe(26);
      expect(invariants5(s, true)).toEqual([]);
      const end = buildEnding(s, emptyMeta5()).origin!;
      expect(end.note).toBe('');
      expect(end.lines.at(-1)).toContain(s.origin!.later!.text);
      expect(normalizeLife5(structuredClone(s))?.origin).toEqual(s.origin);
      variants.add(end.lines.join('|'));
      s.age = 39; progressOrigin(s);
      expect(s.origin?.legacy).toBeUndefined();
      s.age = 40; progressOrigin(s);
      expect(s.origin?.legacy?.text).toContain('고향의 한 아이');
      const after = s.seq;
      progressOrigin(s);
      expect(s.seq).toBe(after);
      expect(buildEnding(s, emptyMeta5()).origin!.lines.at(-1)).toContain(s.origin!.legacy!.text);
      expect(normalizeLife5(structuredClone(s))?.origin).toEqual(s.origin);
    }
    expect(variants.size).toBe(12);
  });
  it('다음 세대의 편지는 생존한 여덟 살 이상 자녀에게서 온다', () => {
    const s = born();
    open(s, 6); answer(s, 0); open(s, 13); answer(s, 1);
    s.age = 18; progressOrigin(s);
    open(s, 21); answer(s, 1);
    s.age = 30; progressOrigin(s);
    s.people.push({ ...s.people[0], id: 'daughter', name: '나루', relation: '딸', age: 9, alive: true });
    s.age = 41; progressOrigin(s);
    expect(s.origin?.legacy).toBeUndefined();
    s.age = 42;
    const missing = structuredClone(s);
    missing.people.at(-1)!.missing = true;
    progressOrigin(missing);
    expect(missing.origin?.legacy?.text).toContain('고향의 한 아이');
    progressOrigin(s);
    expect(s.origin?.legacy?.text).toContain('딸 나루');
    expect(s.origin?.legacy?.text).toContain('넉넉한 해');
  });
  it('고향에서 멀리 떨어지면 실제 유대와 실종·사망을 구분하고 다른 부모로 대체하지 않는다', () => {
    const s = born();
    open(s, 6); answer(s, 0);
    const person = s.people.find(p => p.id === s.origin!.witness!.id)!;
    expect(person.bond).toBe(58);
    person.alive = false; person.missing = true;
    expect(open(s, 13).body).toContain('행방');
    answer(s, 1);
    s.hero.island = '드럼 왕국';
    s.age = 21; progressOrigin(s);
    expect(progressOrigin(s)).toBeNull();
    person.alive = true; person.missing = false; person.bond = 70;
    expect(originHelp(s)).toBe(true);
    const away = structuredClone(s);
    expect(open(away, 25).doors[2].locked).toBeNull();
    answer(away, 2);
    expect(away.origin?.adult?.text).toContain(person.name);
    person.alive = false;
    const p = open(s, 25);
    expect(p.body).toContain('세상에 없다');
    expect(p.doors[2].locked).toBeTruthy();
    apply5(s, { type: 'answer', index: 2 });
    expect(s.pending).toBe(p);
    answer(s, 0);
  });
  it('항해, 수감, 기존 대기열과 먼저 열린 창을 건너뛰고 귀향한 뒤 이어진다', () => {
    const s = born();
    open(s, 6); answer(s, 1); open(s, 13); answer(s, 0);
    s.age = 18; progressOrigin(s);
    s.age = 22;
    s.passage = { to: s.hero.town, route: 'calm', partsLeft: 1, partsSpent: 0, maxParts: 2 };
    expect(progressOrigin(s)).toBeNull();
    s.passage = null; s.hero.standing = 'prisoner';
    expect(progressOrigin(s)).toBeNull();
    s.hero.standing = 'civil'; s.queue = ['kid_rival'];
    expect(progressOrigin(s)).toBeNull();
    s.queue = [];
    const p = open(s, 22);
    expect(progressOrigin(s)).toBeNull();
    expect(s.pending).toBe(p);
    expect(p.doors[2].locked).toBeNull();
  });
  it('도중에 끝난 삶에는 미래의 결말이 없고, 예전 저장에 지나간 선택을 만들지 않는다', () => {
    const s = born();
    const old = structuredClone(s);
    delete old.origin;
    const loaded = normalizeLife5(old)!;
    expect(loaded).toBeTruthy();
    expect(originView(loaded)).toBeNull();
    expect(progressOrigin(loaded)).toBeNull();
    open(s, 6); answer(s, 1);
    s.hero.alive = false; s.age = 27;
    expect(progressOrigin(s)).toBeNull();
    expect(buildEnding(s, emptyMeta5()).origin!.lines).toHaveLength(2);
    expect(normalizeLife5({ ...s, origin: { id: 'unknown' } })).toBeNull();
    expect(normalizeLife5({ ...s, origin: { id: 'cloth', child: { index: 3, age: 7, text: '' } } })).toBeNull();
  });
  it('실제 생애 진행에서도 한 장면을 두 번 열지 않고 소식과 함께 마친다', () => {
    const lives = Array.from({ length: 24 }, (_, i) => autoplay5(7200 + i, 'lean'));
    expect(lives.some(r => r.s.origin?.later)).toBe(true);
    for (const { s, stuck, violations } of lives) {
      expect(stuck).toBe(false);
      expect(violations).toEqual([]);
      expect(s.tried.filter(k => k.startsWith('origin_')).length).toBeLessThanOrEqual(3);
      if (s.age >= 14) expect(s.origin?.child).toBeDefined();
    }
  });
});
