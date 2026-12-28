'use strict';
importScripts('vendor/tf.min.js', 'vendor/tf-backend-wasm.min.js', 'engine.js', 'nets.js');

let models = null, latest = 0, raw = null, score = null, vocals = null, voiceTempo = null;
const CANCEL = {};
onmessage = async ({ data }) => {
  const { id } = data;
  try {
    if (data.load) { latest = id; raw = score = null; await convert(data); }
    else if (score && id === latest) {
      if (data.opt) { score = build(data.opt); sendScore(id, data.opt); }
      for (const p of data.parts) sendPart(id, p, data.inst[p]);
      postMessage({ type: 'refresh', id });
    }
    if (data.midi && score) { const m = Engine.toMidi(score, data.inst); postMessage({ type: 'midi', id, bytes: m }, [m.buffer]); }
  } catch (e) { if (e !== CANCEL) { if (e.message !== 'SILENT') console.error(e); postMessage({ type: 'error', id, message: e.message }); } }
};
const build = opt => Engine.splitChord(Engine.arrange(Engine.polish(Engine.retempo(opt.snap ? Engine.quantize(raw) : raw, opt.tempo), opt), opt));
function sendScore(id, opt) {
  const key = opt.tempo && `${opt.tempo}/${opt.snap}`; // 목소리는 빠르기가 바뀔 때만 다시 만든다
  const voice = key === voiceTempo ? undefined : Engine.brr(Engine.stretch(vocals, score));
  voiceTempo = key;
  postMessage({ type: 'score', id, score, voice }, voice ? [voice.buffer] : []);
}
function sendPart(id, part, inst) {
  const pcm = Engine.render(score, part, inst);
  postMessage({ type: 'part', id, part, pcm }, [pcm.buffer]);
}
async function convert({ id, load: [l, r], inst, opt }) {
  // 새 곡이 들어오면 진행 중이던 변환을 멈춘다
  const say = (stage, p) => { if (id !== latest) throw CANCEL; postMessage({ type: 'progress', id, stage, p }); };
  say('AI 모델 준비하는 중 (처음 한 번, 45MB)', 0);
  models ||= (async () => { const backend = await Nets.pickBackend(new URL('vendor/', location).href); return { backend, ...await Nets.load(new URL('./', location).href, p => postMessage({ type: 'progress', id, stage: 'AI 모델 준비하는 중 (처음 한 번, 45MB)', p })) }; })();
  let m;
  try { m = await models; } catch (e) { models = null; console.error(e); throw new Error('MODEL'); }
  const slow = m.backend === 'wasm' ? ' (그래픽 가속이 없어 오래 걸립니다)' : '';
  say('보컬·드럼·베이스·반주로 나누는 중' + slow, 0);
  const stems = await Engine.separate(l, r, m.separateChunk, p => say('보컬·드럼·베이스·반주로 나누는 중' + slow, p));
  const sheet = await Engine.transcribe(stems, m, p => say('파트별로 MIDI 악보 만드는 중', p));
  say('가상악기로 연주하는 중', .1);
  raw = sheet;
  score = build(opt);
  vocals = stems.vocals; voiceTempo = undefined;
  sendScore(id, opt);
  for (const p of ['lead', 'high', 'chord', 'low', 'arp', 'bass', 'drums', 'pump']) sendPart(id, p, inst[p]);
  postMessage({ type: 'done', id });
}
