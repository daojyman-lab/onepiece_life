// 섬 지도 창: 지금 머무는 섬을 Kenney 타일로 내려다본다. 항구 · 마을 · 해군 기지 · 숲과 주인공의 자리를 보여 준다.
import { useEffect, useMemo, useRef, useState } from 'preact/hooks';
import { actions } from '../../app/store';
import type { Life5 } from '../../core/types';
import { Modal } from '../common';
import { drawIslandMap, drawZoneLabels, loadSheets } from '../map/drawMap';
import { buildIslandMap } from '../map/islandMap';
import { mapViewOf } from '../map/mapView';
import { TILE } from '../map/tiles';
import { heroWho5 } from '../view';

export function MapModal({ s }: { s: Life5 }) {
  const v = mapViewOf(s);
  const key = `${v.input.island}|${v.input.base}|${v.input.theme}`;
  const map = useMemo(() => buildIslandMap(v.input), [key]);
  const who = heroWho5(s);
  const ref = useRef<HTMLCanvasElement>(null);
  const live = useRef({ map, who, at: v.at });
  live.current = { map, who, at: v.at };
  const [failed, setFailed] = useState(false);

  useEffect(() => {
    let raf = 0, t = 0, stop = false;
    const buf = document.createElement('canvas');
    loadSheets().then((img) => {
      if (stop) return;
      const loop = () => {
        const c = ref.current;
        if (!c) return;
        const { map: m, who: w, at } = live.current;
        const W = m.w * TILE, H = m.h * TILE;
        if (buf.width !== W || buf.height !== H) { buf.width = W; buf.height = H; }
        // 휴대폰은 1배로 그리고 옆으로 밀어 본다. 넓은 화면은 2배로 그린 뒤 CSS가 창에 맞춘다
        const scale = matchMedia('(max-width: 760px)').matches ? 1 : 2;
        if (c.width !== W * scale || c.height !== H * scale) {
          c.width = W * scale; c.height = H * scale;
          // 좁은 화면: 주인공이 가운데 오게 처음 한 번 밀어 둔다
          const f = c.parentElement, spot = m.spots[at];
          if (f && f.scrollWidth > f.clientWidth) f.scrollLeft = spot.x * TILE * scale - f.clientWidth / 2;
        }
        const bx = buf.getContext('2d')!, ctx = c.getContext('2d')!;
        drawIslandMap(bx, img, m, t++, { who: w, at });
        ctx.imageSmoothingEnabled = false;
        ctx.drawImage(buf, 0, 0, W * scale, H * scale);
        drawZoneLabels(ctx, m, scale);
        raf = requestAnimationFrame(loop);
      };
      raf = requestAnimationFrame(loop);
    }).catch(() => setFailed(true));
    return () => { stop = true; cancelAnimationFrame(raf); };
  }, []);

  return (
    <Modal title="섬 지도" onClose={() => actions.close()} wide cls="map-modal">
      <div class="row t9" style={{ marginBottom: 6 }}>
        <span class="tag">{v.title}</span><span class="soft">{v.note}</span>
      </div>
      <div class="map-frame">
        {failed ? <div class="paper t9">지도 타일을 불러오지 못했다.</div>
          : <canvas ref={ref} class="island-map" aria-label={`${v.title} 지도: ${map.zones.map((z) => z.label).join(' · ')}`} />}
      </div>
      <div class="t9 soft" style={{ marginTop: 6 }}>타일: Kenney Tiny Town · RPG Urban · Roguelike RPG (CC0)</div>
    </Modal>
  );
}
