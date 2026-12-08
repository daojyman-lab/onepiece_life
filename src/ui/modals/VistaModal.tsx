// 섬 풍경 창: 지금 머무는 섬의 분위기를 한 장짜리 픽셀 그림으로 보여 준다. 조작은 없고, 물결 · 구름 · 배 · 날씨만 움직인다.
import { useEffect, useMemo, useRef } from 'preact/hooks';
import { actions } from '../../app/store';
import type { Life5 } from '../../core/types';
import { Modal } from '../common';
import { buildLayers, renderFrame } from '../vista/scene';
import { buildVista } from '../vista/vista';
import { vistaViewOf } from '../vista/vistaView';

export function VistaModal({ s }: { s: Life5 }) {
  const v = vistaViewOf(s);
  const key = JSON.stringify(v.input);
  const layers = useMemo(() => buildLayers(buildVista(v.input)), [key]);
  const ref = useRef<HTMLCanvasElement>(null);
  const live = useRef(layers);
  live.current = layers;

  useEffect(() => {
    let raf = 0, t = 0, last = 0;
    const buf = document.createElement('canvas');
    const loop = (now: number) => {
      raf = requestAnimationFrame(loop);
      const c = ref.current;
      if (!c || now - last < 33) return;                       // 초당 30장이면 충분하다
      last = now; t += 2;
      const L = live.current, f = renderFrame(L, t);
      if (buf.width !== f.w || buf.height !== f.h) { buf.width = f.w; buf.height = f.h; }
      buf.getContext('2d')!.putImageData(new ImageData(new Uint8ClampedArray(f.data.buffer as ArrayBuffer), f.w, f.h), 0, 0);
      // 창 폭에 맞는 가장 큰 정수 배율
      const scale = Math.max(1, Math.floor((c.parentElement?.clientWidth ?? f.w) / f.w));
      if (c.width !== f.w * scale) { c.width = f.w * scale; c.height = f.h * scale; }
      const ctx = c.getContext('2d')!;
      ctx.imageSmoothingEnabled = false;
      ctx.drawImage(buf, 0, 0, c.width, c.height);
    };
    raf = requestAnimationFrame(loop);
    return () => cancelAnimationFrame(raf);
  }, []);

  return (
    <Modal title="섬 풍경" onClose={() => actions.close()} wide cls="vista-modal">
      <div class="row t9" style={{ marginBottom: 6 }}>
        <span class="tag">{v.title}</span><span class="soft">{v.note}</span>
      </div>
      <div class="vista-frame">
        <canvas ref={ref} class="vista" role="img" aria-label={`${v.title}의 풍경`} />
      </div>
    </Modal>
  );
}
