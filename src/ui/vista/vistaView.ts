// 지금 인생에서 섬 풍경에 넘길 것을 고른다. DOM을 쓰지 않는다.
import { climateOf } from '../../data/climates';
import type { Life5 } from '../../core/types';
import { SEA_BY_ID } from '../../shared/data/seas';
import type { VistaInput } from './vista';

/** 해군 기지가 서 있는 항구. 주인공이 해군이면 머무는 섬마다 기지 깃발이 보인다 */
export const MARINE_BASE_PORTS: ReadonlySet<string> = new Set(['셸스 타운', '로그타운', '모로섬', '에니에스 로비']);

export interface VistaView { input: VistaInput; title: string; note: string }

export function vistaViewOf(s: Life5): VistaView {
  const h = s.hero, sea = SEA_BY_ID[h.sea];
  const climate = climateOf(h.island, s);
  return {
    input: { island: h.island, climate: climate?.name, base: h.standing === 'marine' || MARINE_BASE_PORTS.has(h.island), sailing: !!s.passage },
    title: [sea?.name, h.island].filter(Boolean).join(' · '),
    note: s.passage ? `${h.island}을 뒤로하고 항해 중` : climate ? climate.name : '머무는 섬',
  };
}
