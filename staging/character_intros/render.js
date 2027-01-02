// node render.js <char> [--lang hinglish] [--styles ink_comic,clean_vector]  (sunday_toon also works)
// Needs audio/<char>_<lang>/ from audio.py. Frames go straight into ffmpeg; no PNG folders.
const fs = require('fs'), path = require('path'), { spawn, spawnSync } = require('child_process');
const { chromium } = require('/Users/abhipro/Developer/Github/BhuNaksha/web/node_modules/playwright');
const FF = '/opt/homebrew/opt/ffmpeg-full/bin/ffmpeg', PROBE = '/opt/homebrew/opt/ffmpeg-full/bin/ffprobe';
const DIR = __dirname, OUT = path.join(DIR, 'out');
const arg = (k, d) => { const i = process.argv.indexOf(k); return i > 0 ? process.argv[i + 1] : d; };
const who = process.argv[2], lang = arg('--lang', 'hinglish');
const styles = arg('--styles', 'ink_comic,clean_vector').split(',');

function verify(file, t) {
  const p = JSON.parse(spawnSync(PROBE, ['-v', 'error', '-show_streams', '-show_format', '-of', 'json', file]).stdout);
  const v = p.streams.find(s => s.codec_type === 'video'), a = p.streams.find(s => s.codec_type === 'audio');
  const e = spawnSync(FF, ['-hide_banner', '-nostats', '-i', file, '-vn', '-af', 'ebur128=peak=true', '-f', 'null', '-']).stderr.toString();
  const sum = e.slice(e.lastIndexOf('Summary:'));
  const lufs = +sum.match(/I:\s+(\S+) LUFS/)[1], tp = +sum.match(/Peak:\s+(\S+) dBFS/)[1];
  const head = fs.readFileSync(file).subarray(0, 4096).toString('latin1');
  const ok = v.width === 1080 && v.height === 1920 && v.r_frame_rate === '30/1' && v.codec_name === 'h264' && v.pix_fmt === 'yuv420p' &&
    a.codec_name === 'aac' && a.sample_rate === '48000' && a.channels === 2 && head.includes('moov') && +v.nb_frames === t.frames &&
    Math.abs(lufs + 16) <= .3 && tp <= -2;
  return { duration: +p.format.duration, lufs, tp, ok };
}

(async () => {
  const src = path.join(DIR, 'audio', `${who}_${lang}`);
  const timing = JSON.parse(fs.readFileSync(path.join(src, 'vo_timing.json')));
  fs.mkdirSync(OUT, { recursive: true });
  const spec = fs.readFileSync(path.join(DIR, '..', 'style_matrix', 'cast_spec.json'), 'utf8');
  const html = path.join(DIR, 'index.html');
  fs.writeFileSync(html, `<!doctype html><meta charset="utf-8"><body style="margin:0"></body><script>window.SPEC=${spec}</script><script src="anim_rig.js"></script><script src="anim.js"></script>`);
  const browser = await chromium.launch().catch(() => chromium.launch({ channel: 'chrome' }));
  const report = [];
  try {
    const page = await browser.newPage();
    const errs = []; page.on('pageerror', e => errs.push(e.message));
    await page.goto('file://' + html);
    if (errs.length) throw new Error(errs.join('\n'));
    for (const style of styles) {
      const t0 = Date.now(), name = `${who}_${style}_${lang}`, file = path.join(OUT, name + '.mp4');
      const { frames, beats } = await page.evaluate(([t, w]) => window.setup(t, w), [timing, who]);
      const ff = spawn(FF, ['-v', 'error', '-y', '-f', 'image2pipe', '-framerate', '30', '-c:v', 'png', '-i', '-', '-i', path.join(src, 'mix.wav'),
        '-map', '0:v', '-map', '1:a', '-vf', 'scale=out_color_matrix=bt709,format=yuv420p', '-c:v', 'libx264', '-crf', '18', '-preset', 'medium',
        '-colorspace', 'bt709', '-color_primaries', 'bt709', '-color_trc', 'bt709', '-c:a', 'aac', '-b:a', '192k', '-ar', '48000', '-ac', '2', '-movflags', '+faststart', file],
        { stdio: ['pipe', 'inherit', 'inherit'] });
      const done = new Promise((res, rej) => ff.on('close', code => code ? rej(new Error('ffmpeg exit ' + code)) : res()));
      for (let i = 0; i < frames; i++) {
        const url = await page.evaluate(([s, i]) => window.renderFrame(s, i), [style, i]);
        if (!ff.stdin.write(Buffer.from(url.slice(url.indexOf(',') + 1), 'base64'))) await new Promise(r => ff.stdin.once('drain', r));
      }
      ff.stdin.end(); await done;
      const at = beats.shots;                   // title, each acting beat, the punchline
      const inputs = at.flatMap(s => ['-ss', Math.min(s, timing.duration - .05).toFixed(3), '-i', file]);
      const graph = at.map((_, k) => `[${k}:v]scale=360:640[v${k}];`).join('') + at.map((_, k) => `[v${k}]`).join('') + 'xstack=inputs=6:layout=0_0|w0_0|w0+w1_0|0_h0|w0_h0|w0+w1_h0';
      spawnSync(FF, ['-v', 'error', '-y', ...inputs, '-filter_complex', graph, '-frames:v', '1', '-q:v', '3', path.join(OUT, name + '_sheet.jpg')], { stdio: 'inherit' });
      const r = { file: name + '.mp4', style, voice: timing.voice, ...verify(file, timing), render_s: +((Date.now() - t0) / 1000).toFixed(1) };
      report.push(r); console.log(JSON.stringify(r));
    }
  } finally { await browser.close(); }
  if (report.length > 1) spawnSync(FF, ['-v', 'error', '-y', ...report.flatMap(r => ['-i', path.join(OUT, r.file)]), '-filter_complex',
    report.map((_, k) => `[${k}:v]scale=540:960[v${k}];`).join('') + report.map((_, k) => `[v${k}]`).join('') + `hstack=inputs=${report.length}[v]`,
    '-map', '[v]', '-map', '0:a', '-c:v', 'libx264', '-crf', '20', '-pix_fmt', 'yuv420p', '-c:a', 'copy', '-movflags', '+faststart', path.join(OUT, `${who}_preview_${lang}.mp4`)], { stdio: 'inherit' });
  fs.writeFileSync(path.join(OUT, `${who}_${lang}_report.json`), JSON.stringify(report, null, 1));
  if (!report.every(r => r.ok)) process.exit(1);
})().catch(e => { console.error(e.message); process.exit(1); });
