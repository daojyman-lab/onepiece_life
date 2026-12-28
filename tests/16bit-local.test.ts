import { afterEach, describe, expect, it } from 'vitest';
// @ts-ignore 타입 선언이 없는 Node 스크립트
import { explain, start, videoId } from '../tools/16bit/local.mjs';

// yt-dlp 대신 -o 위치에 파일을 쓰는 가짜 프로그램
const fake = (code: string) => [(globalThis as any).process.execPath, '-e', code, '--'];
const WRITE = `const a=process.argv,o=a[a.indexOf('-o')+1].replace('%(ext)s','m4a');require('fs').writeFileSync(o,a.at(-1));console.log('제목 🎵')`;
let server: any = null;
const open = async (tool: string[]) => { server = await start({ port: 0, tool }); return `http://127.0.0.1:${server.address().port}`; };
const ask = (base: string, url: string, headers: Record<string, string> = { 'x-16bit': '1' }) => fetch(`${base}/api/youtube`, { method: 'POST', headers, body: url });
afterEach(() => { server?.closeAllConnections(); server?.close(); server = null; });

describe('유튜브 로컬 서버', () => {
  it('유튜브 영상 주소만 받는다', () => {
    const id = 'dQw4w9WgXcQ';
    for (const u of [`https://www.youtube.com/watch?v=${id}&list=PL1&t=3`, `https://youtu.be/${id}?si=x`, `https://music.youtube.com/watch?v=${id}`, `https://m.youtube.com/shorts/${id}`]) expect(videoId(u)).toBe(id);
    for (const u of ['', '--exec=ls', 'https://youtube.com/playlist?list=x', `https://youtube.com.evil.com/watch?v=${id}`, `https://evil.com/?v=${id}`, 'https://youtu.be/--exec', `file:///watch?v=${id}`]) expect(videoId(u)).toBe(null);
  });
  it('소리와 제목을 돌려주고 정리한 주소만 넘긴다', async () => {
    const res = await ask(await open(fake(WRITE)), 'https://youtu.be/dQw4w9WgXcQ?si=$(ls)');
    expect(res.status).toBe(200);
    expect(decodeURIComponent(res.headers.get('x-title')!)).toBe('제목 🎵');
    expect(await res.text()).toBe('https://www.youtube.com/watch?v=dQw4w9WgXcQ');
  });
  it('실패한 까닭을 알려 준다', async () => {
    const res = await ask(await open(fake(`console.error('ERROR: Private video');process.exit(1)`)), 'https://youtu.be/dQw4w9WgXcQ');
    expect(res.status).toBe(502);
    expect((await res.json()).message).toContain('비공개');
    expect(explain('[download] x does not pass filter (duration<=480), skipping ..')).toContain('8분');
  });
  it('공개 사이트에서만 부를 수 있다', async () => {
    const base = await open(fake(WRITE)), site = 'https://daojyman-lab.github.io', url = 'https://youtu.be/dQw4w9WgXcQ';
    const pre = await fetch(`${base}/api/youtube`, { method: 'OPTIONS', headers: { origin: site, 'access-control-request-method': 'POST' } });
    expect([pre.status, pre.headers.get('access-control-allow-origin'), pre.headers.get('access-control-allow-private-network')]).toEqual([204, site, 'true']);
    const ok = await ask(base, url, { 'x-16bit': '1', origin: site });
    expect([ok.status, ok.headers.get('access-control-expose-headers')]).toEqual([200, 'x-title']);
    for (const origin of ['https://evil.com', 'null', 'https://daojyman-lab.github.io.evil.com']) {
      const no = await ask(base, url, { 'x-16bit': '1', origin });
      expect([no.status, no.headers.get('access-control-allow-origin')]).toEqual([403, null]);
      expect((await fetch(`${base}/api/youtube`, { method: 'OPTIONS', headers: { origin } })).status).toBe(403);
    }
  });
  it('다른 사이트의 요청과 폴더 밖 파일은 막는다', async () => {
    const base = await open(fake(WRITE));
    expect((await ask(base, 'https://youtu.be/dQw4w9WgXcQ', {})).status).toBe(403);
    expect((await fetch(`${base}/api/youtube`)).status).toBe(403);
    expect((await fetch(`${base}/..%2f..%2fpackage.json`)).status).toBe(404);
    expect((await fetch(`${base}/`)).status).toBe(200);
  });
});
