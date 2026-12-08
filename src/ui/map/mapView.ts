// 지금 인생에서 섬 지도에 넘길 것을 고른다. DOM을 쓰지 않는다.
import { climateOf } from '../../data/climates';
import type { Life5 } from '../../core/types';
import { SEA_BY_ID } from '../../shared/data/seas';
import { themeOf, type IslandMapInput } from './islandMap';

/** 해군 기지가 서 있는 항구. 주인공이 해군이면 머무는 섬마다 기지가 있다 */
export const MARINE_BASE_PORTS: ReadonlySet<string> = new Set(['셸스 타운', '로그타운', '모로섬', '에니에스 로비']);

export interface MapView {
  input: IslandMapInput;
  title: string;
  /** 주인공을 세울 자리: 뭍이면 마을 광장, 항해 중이면 잔교 끝 */
  at: 'town' | 'pier';
  note: string;
}

export function mapViewOf(s: Life5): MapView {
  const h = s.hero, sea = SEA_BY_ID[h.sea];
  const climate = s.passage ? undefined : climateOf(h.island, s);
  const base = h.standing === 'marine' || MARINE_BASE_PORTS.has(h.island);
  return {
    input: { island: h.island, base, theme: themeOf(climate?.name) },
    title: [sea?.name, h.island].filter(Boolean).join(' · '),
    at: s.passage ? 'pier' : 'town',
    note: s.passage ? `${h.island}의 잔교를 떠나 항해 중` : climate ? `기후: ${climate.name}` : '머무는 섬',
  };
}
