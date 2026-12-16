import { ORIGINS, originOf, type OriginId } from '../origins';
import type { Turning, Door, ValueId } from '../../core/types';

export const ORIGIN_PREFIX = 'origin_';
export type OriginStage = 'child' | 'youth0' | 'youth1' | 'adult0' | 'adult1';
export const sceneId = (id: OriginId, stage: OriginStage) => ORIGIN_PREFIX + id + '_' + stage;

function scene(id: OriginId, stage: OriginStage): Turning {
  const arc = originOf(id);
  const child = stage === 'child', adult = stage.startsWith('adult');
  const chapter = child ? arc.child : (adult ? arc.adult : arc.youth)[stage.endsWith('0') ? 0 : 1];
  function door([label, value, result]: [string, ValueId, string, ...string[]], index: number): Door {
    return {
      label, hint: '', values: { [value]: 2 },
      ...(index === 2 ? { when: [{ c: 'originHelp' as const }] } : {}),
      fx: [
        { op: 'log', text: result, weight: 'heavy' },
        { op: 'originChoice', scene: sceneId(id, stage), index },
      ],
    };
  }
  return {
    id: sceneId(id, stage), title: chapter.title, kind: 'door', speaker: 'hero', weight: 0, repeat: 'once',
    when: [{ c: 'ashore' }],
    body: '{originMemory}\n\n' + chapter.body,
    doors: adult ? [...chapter.choices, arc.together].map(door) : chapter.choices.map(door),
  };
}

const stages: OriginStage[] = ['child', 'youth0', 'youth1', 'adult0', 'adult1'];
export const ORIGIN_TURNINGS = (Object.keys(ORIGINS) as OriginId[]).flatMap(id => stages.map(stage => scene(id, stage)));
