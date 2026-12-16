import { V } from '../data/balance';
import { RELATION_KIND } from '../data/words';
import { portOf } from '../data/navigation';
import { ORIGINS, originOf, type OriginId } from '../data/origins';
import { ORIGIN_PREFIX, sceneId, type OriginStage } from '../data/turnings/origins';
import { josa } from '../shared/core/josa';
import { logLine, logSentences } from './log';
import { ageWord } from './words';
import { publishIssue } from './world-news';
import type { Life5 } from './types';

type Memory = { age: number; text: string };
type Choice = Memory & { index: 0 | 1 };
export interface OriginStory {
  id: OriginId;
  witness?: { id: string; name: string };
  child?: Choice;
  youth?: Choice;
  reminder?: Memory;
  adult?: Memory & { index: 0 | 1 | 2 };
  later?: Memory;
  legacy?: Memory;
}

function selectOrigin({ hero: h }: Life5): OriginId {
  switch (h.lineage) {
    case 'orphan': return 'cloth';
    case 'pirateChild': case 'marineFamily': return 'bell';
    case 'samurai': case 'outcast': return 'gate';
    case 'commoner': return h.bornWealth === 'poor' ? 'bowl' : h.bornWealth === 'noble' ? 'gate' : 'clock';
  }
}

function beginning(o: OriginStory): string {
  const lead = o.witness ? o.witness.name + '이(가) 들려준 이야기다. ' : '고향에 이런 이야기가 남았다. ';
  return josa(lead + originOf(o.id).beginning);
}

/** 출생 시점의 실제 인물만 기록한다. 뒤늦게 만난 부모를 옛 기억에 끼워 넣지 않는다. */
export function beginOrigin(s: Life5): void {
  if (s.origin) return;
  const guardian = s.people.find(p => p.alive && ['할머니', '할아버지'].includes(p.relation));
  const parents = s.people.filter(p => p.alive && ['아버지', '어머니'].includes(p.relation));
  const p = guardian ?? (parents.length ? parents[(s.rng.seed >>> 4) % parents.length] : undefined);
  s.origin = { id: selectOrigin(s), ...(p ? { witness: { id: p.id, name: p.relation + ' ' + p.name } } : {}) };
  logSentences(s, beginning(s.origin), 'heavy', 'world');
}

const atHome = (s: Life5) => !s.passage && portOf(s.hero.town) === portOf(s.hero.island);
const witness = (s: Life5) => s.people.find(p => p.id === s.origin?.witness?.id);

export function originHelp(s: Life5): boolean {
  const p = witness(s);
  return !!s.origin && !s.passage && (atHome(s) || !!(p?.alive && !p.missing && p.bond >= 65 && s.origin.child?.index === 0));
}

function witnessLine(s: Life5, o: OriginStory): string {
  const p = witness(s);
  if (!o.witness || !p) return s.flags.includes('parentFound') ? '뒤늦게 만난 가족에게도 들려주고 싶은 이야기다.' : '';
  const name = o.witness.name;
  if (p.missing) return name + '의 행방은 여전히 알 수 없다.';
  if (!p.alive) return '이 이야기를 들려준 ' + name + '은(는) 이제 세상에 없다.';
  if (o.youth && !atHome(s) && originHelp(s)) return name + '에게 마을 일을 부탁할 수 있다.';
  if (p.aliases?.includes('다시 만난 부모')) return '다시 만난 ' + name + '에게도 그때의 기억이 남아 있다.';
  return '';
}

export function originMemory(s: Life5): string {
  const o = s.origin;
  if (!o) return '';
  const last = o.youth ?? o.child;
  const memory = last ? ageWord(last.age) + ' 때 ' + last.text : originOf(o.id).beginning;
  const where = !o.child ? '' : atHome(s) ? '고향에서 그때 일이 다시 떠올랐다.' : s.hero.town + '에서 온 편지를 펼쳤다.';
  return josa([where, memory, witnessLine(s, o)].filter(Boolean).join(' '));
}

function nextStage(o: OriginStory): OriginStage | null {
  if (!o.child) return 'child';
  if (!o.youth) return o.child.index === 0 ? 'youth0' : 'youth1';
  if (!o.adult) return o.youth.index === 0 ? 'adult0' : 'adult1';
  return null;
}

function adultChoices(o: OriginStory) {
  const arc = originOf(o.id);
  return [...arc.adult[o.youth!.index].choices, arc.together];
}

export function recordOriginChoice(s: Life5, scene: string, index: number): void {
  const o = s.origin;
  if (!o || !s.hero.alive || s.ended || (index !== 0 && index !== 1 && index !== 2)) return;
  const stage = nextStage(o);
  if (!stage || sceneId(o.id, stage) !== scene) return;
  const arc = originOf(o.id);
  const age = s.age;
  if (!o.child || !o.youth) {
    if (index === 2) return;
    const chapter = o.child ? arc.youth[o.child.index] : arc.child;
    const choice: Choice = { age, index, text: chapter.choices[index][2] };
    if (o.child) o.youth = choice;
    else {
      o.child = choice;
      const p = witness(s);
      if (index === 0 && p?.alive && !p.missing) {
        p.bond = Math.min(V.person.bondMax, p.bond + 8);
        const shared = o.witness!.name + '에게 그날 일을 전했다.';
        choice.text += ' ' + shared;
        logLine(s, shared, 'light', 'choice');
      }
    }
    return;
  }
  if (index === 2 && !originHelp(s)) return;
  const helper = index === 2 && !atHome(s) ? josa(o.witness!.name + '이(가) 고향에 뜻을 전해 줬다. ') : '';
  const text = helper + adultChoices(o)[index][2];
  o.adult = { age, index, text };
  if (helper) logLine(s, helper.trim(), 'light', 'choice');
}

/** 강제 이동 없이 귀향하면 먼저 만난다. 먼 곳에 남아도 이야기가 끊기지 않는다. */
export function progressOrigin(s: Life5): string | null {
  const o = s.origin;
  if (!o || !s.hero.alive || s.ended || s.pending || s.queue.length || s.passage ||
      s.hero.standing === 'prisoner' || s.lifeStory?.wait || o.legacy) return null;
  const age = s.age;
  const arc = originOf(o.id);
  if (o.adult) {
    if (o.later) {
      if (age < Math.max(40, o.later.age + 12)) return null;
      const child = s.people.find(p => p.alive && !p.missing && p.age >= 8 && RELATION_KIND.child.includes(p.relation));
      const sender = child ? child.relation + ' ' + child.name : '고향의 한 아이';
      const text = sender + '에게서 편지가 왔다. “' + adultChoices(o)[o.adult.index][4] + '”';
      o.legacy = { age, text };
      logLine(s, '「' + arc.title + '」 ' + text, 'heavy', 'world');
      return null;
    }
    if (age >= o.adult.age + 5) {
      const text = adultChoices(o)[o.adult.index][3];
      o.later = { age, text };
      const title = s.hero.town + ' · ' + arc.title;
      if (o.adult.index === 1) logLine(s, '고향에서 온 편지 — ' + text, 'heavy', 'world');
      else publishIssue(s, { id: 'origin:' + o.id, title, body: o.adult.text + ' ' + text, kind: 'local' }, '「' + title + '」 ' + text);
      s.timeline.push({ age, text: title + ' · ' + text });
    }
    return null;
  }
  if (!o.child) return age >= 6 && age <= 9 ? sceneId(o.id, 'child') : null;
  if (!o.youth) return age >= Math.max(13, o.child.age + 5) ? sceneId(o.id, nextStage(o)!) : null;
  if (!o.reminder && age >= o.youth.age + 3 && (age >= 18 || !atHome(s))) {
    const text = (atHome(s) ? '마을에서 들은 소식이다. ' : '고향에서 전갈이 왔다. ') + arc.news[o.youth.index];
    o.reminder = { age, text };
    logLine(s, '「' + arc.title + '」 ' + text, 'heavy', 'world');
    return null;
  }
  const ready = age >= Math.max(atHome(s) ? 21 : 25, o.youth.age + 6);
  return ready ? sceneId(o.id, nextStage(o)!) : null;
}

export function originView(s: Life5) {
  const o = s.origin;
  if (!o) return null;
  const entries = [o.child, o.youth, o.reminder, o.adult, o.later, o.legacy].filter((e): e is Memory => !!e);
  const lines = [beginning(o), ...entries.map(e => ageWord(e.age) + ' · ' + e.text)];
  const note = o.later ? '' : o.adult ? '그 선택이 남긴 뒷이야기까지는 듣지 못했다.'
    : o.youth ? '그 일에 어떤 답을 할지 끝내 정하지 못했다.'
    : '고향의 이야기는 여기까지 남았다.';
  const hint = o.reminder && !o.adult ? '고향에서는 ' + ageWord(Math.max(21, o.youth!.age + 6)) + '부터, 다른 곳에서는 ' + ageWord(Math.max(25, o.youth!.age + 6)) + '부터 답을 정할 수 있다.' : '';
  return { title: originOf(o.id).title, lines, note, hint };
}

export function validOrigin(s: Life5): boolean {
  const o = s.origin, pending = s.pending?.kind === 'door' ? s.pending.turning : '';
  if (typeof pending !== 'string') return false;
  const inScene = pending.startsWith(ORIGIN_PREFIX);
  if (o === undefined) return !inScene;
  if (!o || typeof o.id !== 'string' || !Object.hasOwn(ORIGINS, o.id) || (o.witness !== undefined && (!o.witness ||
      typeof o.witness.id !== 'string' || typeof o.witness.name !== 'string'))) return false;
  if ((o.youth && !o.child) || (o.reminder && !o.youth) || (o.adult && !o.youth) || (o.later && !o.adult) || (o.legacy && !o.later)) return false;
  let age = 0;
  for (const item of [o.child, o.youth, o.reminder, o.adult, o.later, o.legacy]) {
    if (item === undefined) continue;
    if (!item || typeof item.text !== 'string' || !Number.isInteger(item.age) || item.age < age || item.age > s.age) return false;
    age = item.age;
  }
  if ((o.child && ![0, 1].includes(o.child.index)) || (o.youth && ![0, 1].includes(o.youth.index)) ||
      (o.adult && ![0, 1, 2].includes(o.adult.index))) return false;
  const next = nextStage(o);
  return !inScene || (!!next && pending === sceneId(o.id, next));
}
