// 섬 지도 창(횡스크롤): 지금 머무는 섬을 옆에서 본 긴 그림으로 보여 준다. 끌거나 휠 · 화살표 · 단추로 좌우로 민다.
// 처음에는 주인공이 가운데 오게 카메라를 둔다.
import { useEffect, useMemo, useRef, useState } from 'preact/hooks';
import { actions } from '../../app/store';
import type { Life5 } from '../../core/types';
import { Modal } from '../common';
import { drawStripView, drawZoneLabels, loadSheets, renderStrip } from '../map/drawMap';
import { buildIslandMap } from '../map/islandMap';
import { mapViewOf } from '../map/mapView';
import { TILE } from '../map/tiles';
import { heroWho5 } from '../view';

const STEP = TILE * 8;

export function MapModal({ s }: { s: Life5 }) {
  const v = mapViewOf(s);
  const key = `${v.input.island}|${v.input.base}|${v.input.theme}`;
  const map = useMemo(() => buildIslandMap(v.input), [key]);
  const who = heroWho5(s);
  const ref = useRef<HTMLCanvasElement>(null);
  const live = useRef({ map, who, at: v.at });
  live.current = { map, who, at: v.at };
  /** 카메라 왼쪽 끝 (낮은 해상도 px). null이면 주인공에 맞춘다 */
  const cam = useRef<{ x: number | null; target: number | null }>({ x: null, target: null });
  const view = useRef({ vw: 0 });
  const [failed, setFailed] = useState(false);

  const clamp = (x: number) => Math.max(0, Math.min(live.current.map.w * TILE - view.current.vw, x));
  const heroX = () => { const sp = live.current.map.spots[live.current.at]; return sp.x * TILE + TILE / 2 - view.current.vw / 2; };
  const nudge = (dx: number) => { const c = cam.current; c.target = clamp((c.target ?? c.x ?? 0) + dx); };
  const toHero = () => { cam.current.target = clamp(heroX()); };

  useEffect(() => {
    let raf = 0, t = 0, stop = false;
    const buf = document.createElement('canvas');
    loadSheets().then((sh) => {
      if (stop) return;
      let builtFor: unknown = null, strip: HTMLCanvasElement | null = null;
      const loop = () => {
        const c = ref.current;
        if (!c) return;
        const { map: m, who: w, at } = live.current;
        if (builtFor !== m) { strip = renderStrip(m, sh); builtFor = m; cam.current.x = null; }
        // 넓은 화면은 2배, 휴대폰은 1배. 캔버스 폭은 창 폭을 따른다
        const scale = matchMedia('(max-width: 760px)').matches ? 1 : 2;
        const H = m.h * TILE, vw = Math.max(TILE * 6, Math.min(m.w * TILE, Math.floor(c.clientWidth / scale)));
        view.current.vw = vw;
        if (buf.width !== vw || buf.height !== H) { buf.width = vw; buf.height = H; }
        if (c.width !== vw * scale || c.height !== H * scale) { c.width = vw * scale; c.height = H * scale; }
        const cm = cam.current;
        if (cm.x === null) cm.x = clamp(heroX());
        if (cm.target !== null) {                              // 단추 · 화살표는 몇 장면에 걸쳐 미끄러진다
          const d = cm.target - cm.x;
          cm.x = Math.abs(d) < 1 ? cm.target : cm.x + d * 0.2;
          if (cm.x === cm.target) cm.target = null;
        }
        cm.x = clamp(cm.x);
        drawStripView(buf.getContext('2d')!, sh, m, strip!, cm.x, vw, t++, { who: w, at });
        const ctx = c.getContext('2d')!;
        ctx.imageSmoothingEnabled = false;
        ctx.drawImage(buf, 0, 0, vw * scale, H * scale);
        drawZoneLabels(ctx, m, cm.x, scale);
        raf = requestAnimationFrame(loop);
      };
      raf = requestAnimationFrame(loop);
    }).catch(() => setFailed(true));
    const key = (e: KeyboardEvent) => {
      if (e.key === 'ArrowLeft') { nudge(-STEP); e.preventDefault(); }
      else if (e.key === 'ArrowRight') { nudge(STEP); e.preventDefault(); }
    };
    addEventListener('keydown', key);
    return () => { stop = true; cancelAnimationFrame(raf); removeEventListener('keydown', key); };
  }, []);

  // 끌어서 밀기 · 휠
  const drag = useRef<{ x: number; cam: number } | null>(null);
  const scaleNow = () => { const c = ref.current; return c && view.current.vw ? c.clientWidth / view.current.vw : 1; };
  const onDown = (e: PointerEvent) => {
    drag.current = { x: e.clientX, cam: cam.current.x ?? 0 };
    cam.current.target = null;
    (e.currentTarget as HTMLElement).setPointerCapture(e.pointerId);
  };
  const onMove = (e: PointerEvent) => {
    if (!drag.current) return;
    cam.current.x = clamp(drag.current.cam - (e.clientX - drag.current.x) / scaleNow());
  };
  const onUp = () => { drag.current = null; };
  const onWheel = (e: WheelEvent) => {
    const d = Math.abs(e.deltaX) > Math.abs(e.deltaY) ? e.deltaX : e.deltaY;
    cam.current.target = null;
    cam.current.x = clamp((cam.current.x ?? 0) + d / scaleNow());
    e.preventDefault();
  };

  return (
    <Modal title="섬 지도" onClose={() => actions.close()} wide cls="map-modal">
      <div class="row t9" style={{ marginBottom: 6 }}>
        <span class="tag">{v.title}</span><span class="soft">{v.note}</span>
      </div>
      <div class="map-frame">
        {failed ? <div class="paper t9">지도 타일을 불러오지 못했다.</div>
          : <canvas ref={ref} class="island-map" aria-label={`${v.title} 지도: ${map.zones.map((z) => z.label).join(' · ')}`}
            onPointerDown={onDown} onPointerMove={onMove} onPointerUp={onUp} onPointerCancel={onUp} onWheel={onWheel} />}
      </div>
      <div class="row map-bar">
        <button class="btn small" onClick={() => nudge(-STEP)} aria-label="왼쪽으로">◀</button>
        <button class="btn small" onClick={toHero}>내 자리</button>
        {map.zones.map((z) => (
          <button key={z.id} class="btn small" onClick={() => { cam.current.target = clamp((z.x + z.w / 2) * TILE - view.current.vw / 2); }}>{z.label}</button>
        ))}
        <button class="btn small" onClick={() => nudge(STEP)} aria-label="오른쪽으로">▶</button>
      </div>
      <div class="t9 soft" style={{ marginTop: 6 }}>끌거나 휠 · ← → 로 좌우를 본다 · 타일: Kenney Pixel Platformer (CC0)</div>
    </Modal>
  );
}
