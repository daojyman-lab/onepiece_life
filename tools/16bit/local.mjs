// 16비트 음악 변환기를 내 컴퓨터에서 연다. 유튜브 링크는 이 컴퓨터에 설치된 yt-dlp로 가져온다.
// 사용: npm run music   (yt-dlp 필요)
// 켜 두면 공개 사이트에 넣은 유튜브 링크도 이 컴퓨터가 대신 가져온다.
// 이 컴퓨터(127.0.0.1)에서만 접속된다. 외부에 공개하는 서버로 쓰지 않는다.
import { createServer } from 'node:http';
import { spawn } from 'node:child_process';
import { createReadStream } from 'node:fs';
import { mkdtemp, readdir, rm, stat } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { extname, join, normalize, sep } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';

const ROOT = fileURLToPath(new URL('../../public/16bit/', import.meta.url));
const TYPES = { '.html': 'text/html; charset=utf-8', '.js': 'text/javascript', '.json': 'application/json', '.wasm': 'application/wasm', '.bin': 'application/octet-stream', '.md': 'text/markdown; charset=utf-8' };
const SITE = 'https://daojyman-lab.github.io'; // 이 도우미를 부를 수 있는 유일한 외부 사이트
const MAX_SEC = 480, TIMEOUT = 180_000;
const INSTALL = 'yt-dlp가 설치되어 있지 않습니다. 터미널에서 pip install -U "yt-dlp[default]" 를 실행한 뒤 다시 시도해 주세요.';

// 주소를 그대로 넘기지 않고 영상 번호만 꺼내 다시 만든다
export function videoId(text) {
  let u;
  try { u = new URL(text); } catch { return null; }
  if (!/^https?:$/.test(u.protocol)) return null;
  const host = u.hostname.replace(/^(www|m|music)\./, ''), path = u.pathname.split('/');
  const id = host === 'youtu.be' ? path[1] : host === 'youtube.com' ? (u.searchParams.get('v') ?? (['shorts', 'embed', 'live'].includes(path[1]) ? path[2] : null)) : null;
  return id && /^[\w-]{11}$/.test(id) ? id : null;
}

export function explain(log) {
  if (/does not pass filter|is_live/i.test(log)) return '8분이 넘거나 생방송 중인 영상은 변환할 수 없습니다.';
  if (/private video|video unavailable|removed|not available/i.test(log)) return '비공개이거나 삭제되었거나 이 지역에서 볼 수 없는 영상입니다.';
  if (/sign in|confirm your age|not a bot/i.test(log)) return '유튜브가 로그인을 요구해 가져올 수 없는 영상입니다.';
  if (/no such option|unsupported version|please update|HTTP Error 403|nsig|JavaScript runtime/i.test(log)) return 'yt-dlp가 오래되었을 수 있습니다. 터미널에서 pip install -U "yt-dlp[default]" 로 업데이트해 주세요.';
  return '유튜브에서 소리를 가져오지 못했습니다. 인터넷 연결을 확인하고 다시 시도해 주세요.';
}

function run(command, args, signal) {
  return new Promise((done, fail) => {
    const p = spawn(command, args, { signal, windowsHide: true, stdio: ['ignore', 'pipe', 'pipe'], env: { ...process.env, PYTHONIOENCODING: 'utf-8' } });
    let out = '', err = '';
    p.stdout.setEncoding('utf8').on('data', d => { out += d; });
    p.stderr.setEncoding('utf8').on('data', d => { err = (err + d).slice(-8000); });
    p.on('error', fail);
    p.on('close', code => done({ code, out, err }));
  });
}

let tool = null;
async function findTool(custom) {
  if (custom) return custom;
  for (const t of [['yt-dlp'], ['python3', '-m', 'yt_dlp'], ['python', '-m', 'yt_dlp'], ['py', '-m', 'yt_dlp']]) {
    try { if ((await run(t[0], [...t.slice(1), '--version'])).code === 0) return t; } catch { /* 다음 후보 */ }
  }
  return null;
}

async function youtube(req, res, custom) {
  const say = (status, message) => { if (!res.headersSent) { res.writeHead(status, { 'content-type': 'application/json' }); res.end(JSON.stringify({ message })); } };
  let body = '';
  for await (const c of req) { body += c; if (body.length > 4000) return say(413, '주소가 너무 깁니다.'); }
  const id = videoId(body.trim());
  if (!id) return say(400, '유튜브 영상 주소가 아닙니다.');
  tool ??= await findTool(custom);
  if (!tool) return say(501, INSTALL);
  const dir = await mkdtemp(join(tmpdir(), '16bit-')), stop = new AbortController(), timer = setTimeout(() => stop.abort(), TIMEOUT);
  res.on('close', () => stop.abort()); // 페이지를 닫거나 다른 곡을 넣으면 내려받기도 멈춘다
  try {
    const { code, out, err } = await run(tool[0], [...tool.slice(1), '--ignore-config', '--no-playlist', '--no-progress', '--js-runtimes', `node:${process.execPath}`,
      '-f', 'bestaudio[ext=m4a]/bestaudio[ext=webm]/bestaudio', '--match-filters', `!is_live & duration<=${MAX_SEC}`, '--max-filesize', '200M',
      '--print', 'after_move:title', '-o', join(dir, 'audio.%(ext)s'), '--', `https://www.youtube.com/watch?v=${id}`], stop.signal);
    const file = (await readdir(dir)).find(f => f.startsWith('audio.') && !f.endsWith('.part'));
    if (code !== 0 || !file) { console.error(err || out); return say(502, explain(err || 'does not pass filter')); }
    const path = join(dir, file);
    res.writeHead(200, { 'content-type': 'audio/mp4', 'content-length': (await stat(path)).size, 'x-title': encodeURIComponent(out.trim().split('\n').pop() || id) });
    await new Promise((done, fail) => createReadStream(path).on('error', fail).pipe(res).on('finish', done).on('close', done));
  } catch (e) {
    if (e.code === 'ENOENT') { tool = null; say(501, INSTALL); } else { if (e.name !== 'AbortError') console.error(e); say(504, '시간이 너무 오래 걸려 멈췄습니다. 다시 시도해 주세요.'); }
  } finally { clearTimeout(timer); await rm(dir, { recursive: true, force: true }); }
}

export function start({ port = 8016, tool: custom } = {}) {
  tool = null;
  const server = createServer(async (req, res) => {
    try {
      // 다른 웹사이트가 이 서버를 몰래 부르지 못하게 주소와 전용 헤더를 확인한다
      const here = server.address().port;
      if (![`127.0.0.1:${here}`, `localhost:${here}`].includes(req.headers.host)) { res.writeHead(403); return res.end(); }
      const origin = req.headers.origin;
      if (origin === SITE) {
        res.setHeader('access-control-allow-origin', SITE);
        res.setHeader('access-control-expose-headers', 'x-title');
        res.setHeader('vary', 'origin');
      } else if (origin && origin !== `http://${req.headers.host}`) { res.writeHead(403); return res.end(); }
      const path = decodeURIComponent(new URL(req.url, 'http://x').pathname);
      if (path === '/api/youtube') {
        if (req.method === 'OPTIONS' && origin === SITE) {
          res.writeHead(204, { 'access-control-allow-methods': 'POST', 'access-control-allow-headers': 'x-16bit, content-type', 'access-control-allow-private-network': 'true', 'access-control-max-age': '600' });
          return res.end();
        }
        if (req.method !== 'POST' || req.headers['x-16bit'] !== '1') { res.writeHead(403); return res.end(); }
        return await youtube(req, res, custom);
      }
      const file = normalize(join(ROOT, path.endsWith('/') ? `${path}index.html` : path));
      if (!file.startsWith(normalize(ROOT).replace(/[\\/]?$/, sep)) || !(await stat(file)).isFile()) throw new Error('404');
      res.writeHead(200, { 'content-type': TYPES[extname(file)] || 'application/octet-stream', 'cache-control': 'no-cache' });
      createReadStream(file).pipe(res);
    } catch { if (!res.headersSent) res.writeHead(404); res.end(); }
  });
  return new Promise((done, fail) => server.once('error', fail).listen(port, '127.0.0.1', () => done(server)));
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  start({ port: +process.env.PORT || 8016 }).then(async s => {
    const url = `http://127.0.0.1:${s.address().port}/`;
    console.log(`\n유튜브 도우미가 켜졌습니다. 이 창을 켜 둔 채 아래 주소 중 하나를 여세요.\n\n  공개 사이트: ${SITE}/onepiece_life/16bit/#helper\n  내 컴퓨터:   ${url}\n\n끄려면 Ctrl+C\n`);
    if (!await findTool()) console.log(`${INSTALL}\n`);
  }, e => { console.error(e.code === 'EADDRINUSE' ? '이미 켜져 있거나 8016번 포트를 다른 프로그램이 쓰고 있습니다. PORT=8017 npm run music 처럼 다른 번호로 켜 주세요.' : e); process.exit(1); });
}
