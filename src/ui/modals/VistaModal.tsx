// 섬 풍경 창: 지금 머무는 섬의 분위기를 한 장짜리 픽셀 그림으로 보여 준다. 조작은 없고, 물결 · 구름 · 눈 · 꽃잎만 움직인다.
import { useEffect, useMemo, useRef, useState } from 'preact/hooks';
import { actions } from '../../app/store';
import type { Life5 } from '../../core/types';
import { Modal } from '../common';
import { drawVista, loadSheet } from '../vista/drawVista';
import { buildVista } from '../vista/vista';
import { vistaViewOf } from '../vista/vistaView';

export function VistaModal({ s }: { s: Life5 }) {
  const v = vistaViewOf(s);
  const key = JSON.stringify(v.input);
  const vista = useMemo(() => buildVista(v.input), [key]);
  const ref = useRef<HTMLCanvasElement>(null);
  const live = useRef(vista);
  live.current = vista;
  const [failed, setFailed] = useState(false);

  useEffect(() => {
    let raf = 0, t = 0, stop = false;
    const buf = document.createElement('canvas');
    loadSheet().then((img) => {
      if (stop) return;
      const loop = () => {
        const c = ref.current;
        if (!c) return;
        const vs = live.current;
        if (buf.width !== vs.w || buf.height !== vs.h) { buf.width = vs.w; buf.height = vs.h; }
        drawVista(buf.getContext('2d')!, img, vs, t++);
        // 창 폭에 맞는 가장 큰 정수 배율
        const scale = Math.max(1, Math.floor((c.parentElement?.clientWidth ?? vs.w) / vs.w));
        if (c.width !== vs.w * scale) { c.width = vs.w * scale; c.height = vs.h * scale; }
        const ctx = c.getContext('2d')!;
        ctx.imageSmoothingEnabled = false;
        ctx.drawImage(buf, 0, 0, c.width, c.height);
        raf = requestAnimationFrame(loop);
      };
      raf = requestAnimationFrame(loop);
    }).catch(() => setFailed(true));
    return () => { stop = true; cancelAnimationFrame(raf); };
  }, []);

  return (
    <Modal title="섬 풍경" onClose={() => actions.close()} wide cls="vista-modal">
      <div class="row t9" style={{ marginBottom: 6 }}>
        <span class="tag">{v.title}</span><span class="soft">{v.note}</span>
      </div>
      <div class="vista-frame">
        {failed ? <div class="paper t9">풍경 타일을 불러오지 못했다.</div>
          : <canvas ref={ref} class="vista" role="img" aria-label={`${v.title}의 풍경`} />}
      </div>
      <div class="t9 soft" style={{ marginTop: 6 }}>타일: Kenney Pixel Platformer (CC0)</div>
    </Modal>
  );
}
