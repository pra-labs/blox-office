// node render.js [style ...]  -> frames/<style>/f1..f6.png + times/<style>.json
const fs = require('fs'), path = require('path');
const { chromium } = require('/Users/abhipro/Developer/Github/BhuNaksha/web/node_modules/playwright');
const M = path.resolve(__dirname, '..');
const ENGINE = {
  '03_pixel_quest': 'HTML5 Canvas 180x320, nearest x3 (headless Chromium)', '04_clean_vector': 'SVG DOM (headless Chromium)',
  '05_ink_comic': 'Canvas 2D ink + Ben-Day (headless Chromium)', '07_sunday_toon': 'Canvas 2D wobble line (headless Chromium)',
  '09_watercolor_tale': 'Canvas 2D wash layers (headless Chromium)'
};
(async () => {
  const styles = process.argv.slice(2).length ? process.argv.slice(2) : Object.keys(ENGINE);
  const spec = fs.readFileSync(path.join(M, 'cast_spec.json'), 'utf8');
  const html = path.join(__dirname, 'index.html');
  fs.writeFileSync(html, `<!doctype html><meta charset="utf-8"><style>html,body{margin:0;width:540px;height:960px;overflow:hidden}svg,canvas{display:block}</style><body></body><script>window.SPEC=${spec}</script><script src="scene.js"></script><script src="styles.js"></script>`);
  let browser;
  try { browser = await chromium.launch(); } catch (e) { browser = await chromium.launch({ channel: 'chrome' }); }
  const page = await browser.newPage({ viewport: { width: 540, height: 960 } });
  const errs = []; page.on('pageerror', e => errs.push(e.message));
  await page.goto('file://' + html);
  for (const s of styles) {
    const dir = path.join(M, 'frames', s); fs.mkdirSync(dir, { recursive: true });
    const t0 = Date.now();
    for (let n = 1; n <= 6; n++) {
      await page.evaluate(([s, n]) => window.render(s, n), [s, n]);
      await page.screenshot({ path: path.join(dir, `f${n}.png`) });
    }
    const seconds = +((Date.now() - t0) / 1000).toFixed(2);
    fs.writeFileSync(path.join(M, 'times', s + '.json'), JSON.stringify({ engine: ENGINE[s], seconds, notes: 'stills only; shared rig in web/scene.js' }));
    console.log(s, seconds + 's');
  }
  await browser.close();
  if (errs.length) { console.log(errs); process.exit(1); }
})().catch(e => { console.error(e.message); process.exit(1); });
