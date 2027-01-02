// Per-style renderers over the shared shape list.
const FONT_B = '"Arial Black", Arial, sans-serif';
let seed = 1;
const rnd = () => (seed = (seed * 16807) % 2147483647) / 2147483647;
const path = (c, pts, closed = true) => { c.beginPath(); pts.forEach((p, i) => i ? c.lineTo(p[0], p[1]) : c.moveTo(p[0], p[1])); if (closed) c.closePath(); };
const canvas = (w = W, h = H) => { const c = document.createElement('canvas'); c.width = w; c.height = h; return [c, c.getContext('2d', { willReadFrequently: true })]; };
const bbox = pts => pts.reduce((b, [x, y]) => [Math.min(b[0], x), Math.min(b[1], y), Math.max(b[2], x), Math.max(b[3], y)], [1e9, 1e9, -1e9, -1e9]);

function wrap(c, text, max) {
  const out = []; let cur = '';
  for (const w of text.split(' ')) { const t = cur ? cur + ' ' + w : w; if (c.measureText(t).width > max && cur) { out.push(cur); cur = w; } else cur = t; }
  if (cur) out.push(cur);
  return out;
}
function caption(c, text, o = {}) {           // bottom edge of the block sits 150 px above the frame bottom
  if (!text) return;
  let size = o.size || 38;
  const font = () => `${o.weight || 900} ${size}px ${o.font || FONT_B}`;
  c.font = font();
  let lines = wrap(c, text, 420);
  while (lines.length > 2) { size -= 2; c.font = font(); lines = wrap(c, text, 420); }
  const lh = size * 1.22, bottom = H - 150, top = bottom - lh * lines.length;
  const wmax = Math.max(...lines.map(l => c.measureText(l).width));
  if (o.box) o.box(c, W / 2 - wmax / 2 - 16, top - 10, wmax + 32, lh * lines.length + 20);
  c.textAlign = 'center'; c.textBaseline = 'middle'; c.lineJoin = 'round';
  lines.forEach((l, i) => {
    const y = top + lh * (i + .5);
    if (o.stroke !== 0) { c.lineWidth = o.stroke || 9; c.strokeStyle = o.strokeColor || '#000'; c.strokeText(l, W / 2, y); }
    c.fillStyle = o.color || '#fff'; c.fillText(l, W / 2, y);
  });
}

// ---------- 04 clean vector: real SVG DOM, flat fills, gradient light, no outlines
function vector(shapes, text) {
  const NS = 'http://www.w3.org/2000/svg';
  const svg = document.createElementNS(NS, 'svg');
  svg.setAttribute('width', W); svg.setAttribute('height', H);
  const d = (pts, closed) => 'M' + pts.map(p => p.map(v => v.toFixed(1)).join(' ')).join('L') + (closed ? 'Z' : '');
  const add = (tag, a) => { const e = document.createElementNS(NS, tag); for (const k in a) e.setAttribute(k, a[k]); svg.appendChild(e); return e; };
  let id = 0;
  const pal = { '#cfd6dc': '#dbe9f6', '#aeb6bd': '#35466b', '#8d8f93': '#46597f', '#b9bfc0': '#c3d6ec', '#dfe5e4': '#c9dcf0', '#b98453': '#f0a868', '#8d5f3a': '#d98b52', '#6f4729': '#b86f3d' };
  for (const s of shapes) {
    const fill = pal[s.fill] || s.fill;
    if (s.line) { add('path', { d: d(s.pts, false), fill: 'none', stroke: fill, 'stroke-width': s.line, 'stroke-linecap': 'round', 'stroke-linejoin': 'round', opacity: 1 }); continue; }
    add('path', { d: d(s.pts, true), fill, opacity: s.soft ? Math.min(1, s.soft + .1) : 1 });
    if (s.shade) {                       // one crisp half-tone shadow, clipped to the shape
      const [x0, y0, x1, y1] = bbox(s.pts), cid = 'c' + id++;
      const cp = add('clipPath', { id: cid });
      const p = document.createElementNS(NS, 'path'); p.setAttribute('d', d(s.pts, true)); cp.appendChild(p);
      add('ellipse', { cx: x1 + (x1 - x0) * .12, cy: (y0 + y1) / 2 + (y1 - y0) * .12, rx: (x1 - x0) * .42, ry: (y1 - y0) * .72, fill: '#1b2350', opacity: .13, 'clip-path': `url(#${cid})` });
    }
    if (s.light) add('path', { d: d([[s.pts[0][0] - 170, 70], [s.pts[0][0], 70], [s.pts[0][0] + 70, 420], [s.pts[0][0] - 240, 420]], true), fill: '#fff', opacity: .12 });
  }
  document.body.appendChild(svg);
  const [c, x] = canvas();
  caption(x, text, { size: 34, stroke: 0, color: '#fff', box: (k, bx, by, bw, bh) => { k.fillStyle = '#17213d'; k.beginPath(); k.roundRect(bx - 4, by, bw + 8, bh, 20); k.fill(); k.fillStyle = '#ffb020'; k.fillRect(bx + 20, by + bh - 6, bw - 40, 6); } });
  c.style.cssText = 'position:absolute;left:0;top:0'; document.body.appendChild(c);
}

// ---------- 07 sunday toon: paper, wobbly double pen line, offset colour fill
function toon(shapes, text) {
  const [cv, c] = canvas(); seed = 7;
  const wob = (pts, a) => {
    const out = []; const ph = rnd() * 9;
    for (let i = 0; i < pts.length; i++) {
      const p = pts[i], q = pts[(i + 1) % pts.length], L = Math.hypot(q[0] - p[0], q[1] - p[1]), n = Math.max(1, Math.round(L / 14));
      for (let k = 0; k < n; k++) { const t = k / n, j = out.length; out.push([p[0] + (q[0] - p[0]) * t + Math.sin(j * .9 + ph) * a + (rnd() - .5) * a, p[1] + (q[1] - p[1]) * t + Math.cos(j * .7 + ph) * a + (rnd() - .5) * a]); }
    }
    return out;
  };
  const warm = f => shade(f, .1);
  c.fillStyle = '#f6ecd4'; c.fillRect(0, 0, W, H); c.lineJoin = c.lineCap = 'round';
  for (const s of shapes) {
    if (s.line) { path(c, s.pts, false); c.strokeStyle = s.fill === '#ffffff' ? '#fff' : s.glass ? '#3a2a22' : s.fill; c.lineWidth = s.line * 1.25; c.stroke(); continue; }
    const pts = s.fine ? s.pts : wob(s.pts, s.bg ? 1.6 : 1.1);
    c.save(); if (s.bg) c.globalAlpha = .5;
    path(c, pts); c.fillStyle = s.soft ? shade(s.fill, .15) : warm(s.fill); c.globalAlpha *= s.soft ? s.soft : 1; c.translate(s.fine ? 0 : 2.5, s.fine ? 0 : 2); c.fill();
    c.restore();
    if (s.fine || (s.soft && s.soft < .6)) continue;
    c.strokeStyle = s.bg ? 'rgba(90,64,50,.45)' : '#43281e'; c.lineWidth = s.bg ? 1.6 : 3.2; path(c, pts); c.stroke();
    if (!s.bg && !s.eye) { c.lineWidth = .9; path(c, wob(s.pts, 1.8)); c.stroke(); }
  }
  for (let i = 0; i < 26000; i++) { c.fillStyle = rnd() < .5 ? 'rgba(120,90,50,.09)' : 'rgba(255,255,255,.14)'; c.fillRect(rnd() * W, rnd() * H, 1.6, 1.6); }
  caption(c, text, { font: '"Comic Sans MS", "Chalkboard SE", cursive', weight: 700, size: 38, color: '#43281e', strokeColor: '#fff8e6', stroke: 4,
    box: (k, x, y, w, h) => { k.fillStyle = '#fff8e6'; k.strokeStyle = '#43281e'; k.lineWidth = 3.5; path(k, wob(rrect(x, y, w, h, 20), 1.4)); k.fill(); k.stroke(); } });
  document.body.appendChild(cv);
}

// ---------- 05 ink comic: limited high-contrast palette, Ben-Day dots, solid black shadow wedges
function comic(shapes, text, frame) {
  const [cv, c] = canvas(); c.lineJoin = c.lineCap = 'round';
  const dots = (color, gap, r) => { const [p, k] = canvas(gap, gap); k.fillStyle = color; k.beginPath(); k.arc(gap / 2, gap / 2, r, 0, 7); k.fill(); return c.createPattern(p, 'repeat'); };
  const bgDots = dots('rgba(20,30,90,.35)', 9, 2.4), shDots = dots('rgba(10,0,30,.5)', 7, 2.1), skinDots = dots('rgba(200,40,40,.28)', 7, 1.6);
  const bgc = { 1: '#ffe27a', 2: '#7fd4e8', 3: '#ffd0a0', 4: '#e83b3b', 5: '#b7a6ff', 6: '#ff9f45' }[frame];
  c.fillStyle = bgc; c.fillRect(0, 0, W, H);
  c.save(); c.translate(270, 360); c.fillStyle = frame === 4 ? '#ffd23f' : 'rgba(255,255,255,.5)';
  for (let i = 0; i < 28; i++) { const a = i / 28 * 6.283; c.beginPath(); c.moveTo(0, 0); c.lineTo(Math.cos(a) * 900, Math.sin(a) * 900); c.lineTo(Math.cos(a + .09) * 900, Math.sin(a + .09) * 900); c.fill(); }
  c.restore();
  c.fillStyle = bgDots; c.fillRect(0, 0, W, H);
  const punch = hex => { const n = parseInt(hex.slice(1), 16); let v = [n >> 16, n >> 8 & 255, n & 255]; const m = (v[0] + v[1] + v[2]) / 3; return '#' + v.map(a => Math.max(0, Math.min(255, Math.round(m + (a - m) * 1.5 + (a - 128) * .12))).toString(16).padStart(2, '0')).join(''); };
  for (const s of shapes) {
    if (s.bg) {                                   // background reduced to a few inked architecture shapes
      if (frame === 4 || s.fine || s.fill === '#cfd6dc' || s.fill === '#8d8f93' || s.fill === '#b9bfc0') continue;
      path(c, s.pts); c.fillStyle = s.light ? '#fff' : 'rgba(255,255,255,.55)'; c.fill(); c.strokeStyle = '#111'; c.lineWidth = 3; c.stroke(); continue;
    }
    if (s.line) { path(c, s.pts, false); c.strokeStyle = s.fx ? '#111' : punch(s.fill); c.lineWidth = s.line * (s.glass ? 1.5 : 1.2); c.stroke(); continue; }
    path(c, s.pts); c.globalAlpha = s.soft || 1; c.fillStyle = s.eye || s.fine ? s.fill : punch(s.fill); c.fill(); c.globalAlpha = 1;
    const [x0, y0, x1, y1] = bbox(s.pts);
    if (s.shade) {
      c.save(); path(c, s.pts); c.clip();
      c.fillStyle = s.head ? skinDots : shDots; c.beginPath(); c.moveTo(x0 + (x1 - x0) * .58, y0); c.lineTo(x1, y0); c.lineTo(x1, y1); c.lineTo(x0 + (x1 - x0) * .42, y1); c.fill();
      c.fillStyle = '#0d0b12'; c.beginPath(); c.moveTo(x1, y0 + (y1 - y0) * .2); c.quadraticCurveTo(x0 + (x1 - x0) * (s.head ? .93 : .68), (y0 + y1) / 2, x1 - (x1 - x0) * (s.head ? .28 : .42), y1); c.lineTo(x1, y1); c.fill();
      c.restore();
    }
    if (!s.fine && !(s.soft < .6)) { path(c, s.pts); c.strokeStyle = '#0d0b12'; c.lineWidth = Math.min(6, Math.max(2.4, Math.min(x1 - x0, y1 - y0) * .05 + 1.8)); c.stroke(); }
  }
  c.strokeStyle = '#fff'; c.lineWidth = 16; c.strokeRect(0, 0, W, H); c.strokeStyle = '#0d0b12'; c.lineWidth = 6; c.strokeRect(11, 11, W - 22, H - 22);
  caption(c, text, { font: '"Comic Sans MS", "Chalkboard SE", cursive', weight: 700, size: 36, color: '#0d0b12', stroke: 0,
    box: (k, x, y, w, h) => { k.fillStyle = '#0d0b12'; k.fillRect(x + 7, y + 7, w, h); k.fillStyle = '#fff'; k.fillRect(x, y, w, h); k.lineWidth = 4; k.strokeStyle = '#0d0b12'; k.strokeRect(x, y, w, h); } });
  document.body.appendChild(cv);
}

// ---------- 09 watercolour: layered translucent washes, pigment edge, bleed, paper grain
function water(shapes, text) {
  const [cv, c] = canvas(); seed = 23; c.lineJoin = c.lineCap = 'round';
  c.fillStyle = '#f7f1e3'; c.fillRect(0, 0, W, H);
  const rough = (pts, a) => { const out = []; for (let i = 0; i < pts.length; i++) { const p = pts[i], q = pts[(i + 1) % pts.length], n = Math.max(1, Math.round(Math.hypot(q[0] - p[0], q[1] - p[1]) / 9)); for (let k = 0; k < n; k++) out.push([p[0] + (q[0] - p[0]) * k / n + (rnd() - .5) * a, p[1] + (q[1] - p[1]) * k / n + (rnd() - .5) * a]); } return out; };
  for (const s of shapes) {
    if (s.line) { path(c, s.pts, false); c.strokeStyle = s.fill; c.globalAlpha = s.fx ? .45 : .85; c.lineWidth = s.line * .95; c.stroke(); c.globalAlpha = 1; continue; }
    if (s.fine || s.eye) { path(c, s.pts); c.globalAlpha = s.bg ? .3 : .92; c.fillStyle = s.fill; c.fill(); c.globalAlpha = 1; continue; }
    const [x0, y0, x1, y1] = bbox(s.pts), a = s.soft || 1;
    if (!s.bg) { path(c, s.pts); c.fillStyle = '#f7f1e3'; c.globalAlpha = .8 * a; c.fill(); }   // keeps figures legible over the background wash
    const grad = c.createLinearGradient(x0, y0, x1, y1);
    grad.addColorStop(0, shade(s.fill, .3)); grad.addColorStop(.55, s.fill); grad.addColorStop(1, shade(s.fill, -.12));
    for (let k = 0; k < 3; k++) { path(c, rough(s.pts, s.bg ? 16 : 5)); c.fillStyle = grad; c.globalAlpha = (s.bg ? .2 : .5) * a; c.fill(); }
    c.save(); path(c, s.pts); c.clip();
    for (let k = 0; k < 3; k++) { const bx = x0 + rnd() * (x1 - x0), by = y0 + rnd() * (y1 - y0), br = 6 + rnd() * Math.min(70, (x1 - x0) * .4); const rg = c.createRadialGradient(bx, by, 0, bx, by, br); const col = rnd() < .5 ? '255,252,240' : '60,40,70'; rg.addColorStop(0, `rgba(${col},${.17 * a})`); rg.addColorStop(1, `rgba(${col},0)`); c.globalAlpha = 1; c.fillStyle = rg; c.fillRect(bx - br, by - br, br * 2, br * 2); }
    c.restore();
    path(c, rough(s.pts, 2.5)); c.strokeStyle = shade(s.fill, -.42); c.globalAlpha = (s.bg ? .16 : .5) * a; c.lineWidth = s.bg ? 1.4 : 2.1; c.stroke(); c.globalAlpha = 1;
  }
  const img = c.getImageData(0, 0, W, H), d = img.data;
  const [n, nx] = canvas(90, 160);                   // low-frequency paper mottling
  for (let y = 0; y < 160; y++) for (let x = 0; x < 90; x++) { const v = 100 + rnd() * 155 | 0; nx.fillStyle = `rgb(${v},${v},${v})`; nx.fillRect(x, y, 1, 1); }
  const [b, bx] = canvas(); bx.drawImage(n, 0, 0, W, H); const m = bx.getImageData(0, 0, W, H).data;
  for (let i = 0; i < d.length; i += 4) { const g = (m[i] - 178) * .13 + (rnd() - .5) * 20; d[i] += g; d[i + 1] += g; d[i + 2] += g * .9; }
  c.putImageData(img, 0, 0);
  const v = c.createRadialGradient(270, 460, 300, 270, 460, 620); v.addColorStop(0, 'rgba(247,241,227,0)'); v.addColorStop(1, 'rgba(247,241,227,.6)'); c.fillStyle = v; c.fillRect(0, 0, W, H);
  caption(c, text, { font: 'Georgia, serif', weight: 700, size: 36, color: '#fffaf0', strokeColor: '#3a2c3e', stroke: 7 });
  document.body.appendChild(cv);
}

// ---------- 03 pixel quest: 180x320 sprites, hard edges, sprite outlines, bitmap font, nearest x3
const GLYPH = {
  A: '01110100011000111111100011000110001', B: '11110100011000111110100011000111110', C: '01110100011000010000100001000101110', D: '11110100011000110001100011000111110', E: '11111100001000011110100001000011111', F: '11111100001000011110100001000010000', G: '01110100011000010111100011000101111', H: '10001100011000111111100011000110001', I: '11111001000010000100001000010011111', J: '00111000100001000010000101001001100', K: '10001100101010011000101001001010001', L: '10000100001000010000100001000011111', M: '10001110111010110101100011000110001', N: '10001110011010110011100011000110001', O: '01110100011000110001100011000101110', P: '11110100011000111110100001000010000', Q: '01110100011000110001101011001001101', R: '11110100011000111110101001001010001', S: '01111100001000001110000010000111110', T: '11111001000010000100001000010000100', U: '10001100011000110001100011000101110', V: '10001100011000110001100010101000100', W: '10001100011000110101101011010101010', X: '10001100010101000100010101000110001', Y: '10001100010101000100001000010000100', Z: '11111000010001000100010001000011111',
  '0': '01110100011001110101110011000101110', '1': '00100011000010000100001000010001110', '!': '00100001000010000100001000000000100', '%': '11001110100001000100010000101110011', '=': '00000000001111100000111110000000000', '.': '00000000000000000000000000110001100', ' ': '0'.repeat(35)
};
function pixel(shapes, text) {
  const K = 3, w = W / K, h = H / K;
  const [lo, c] = canvas(w, h);
  const quant = hex => { const n = parseInt(hex.slice(1), 16); return '#' + [n >> 16, n >> 8 & 255, n & 255].map(v => Math.min(255, Math.round(v / 24) * 24).toString(16).padStart(2, '0')).join(''); };
  const mono = (s, color) => {                      // rasterise one shape with no anti-aliasing
    const [t, k] = canvas(w, h); k.scale(1 / K, 1 / K); k.lineCap = k.lineJoin = 'round';
    path(k, s.pts, !s.line);
    if (s.line) { k.strokeStyle = '#000'; k.lineWidth = Math.max(K * 1.15, s.line); k.stroke(); } else { k.fillStyle = '#000'; k.fill(); }
    const im = k.getImageData(0, 0, w, h), d = im.data, n = parseInt(color.slice(1), 16);
    for (let i = 0; i < d.length; i += 4) { const on = d[i + 3] > (s.line ? 90 : 120); d[i] = n >> 16; d[i + 1] = n >> 8 & 255; d[i + 2] = n & 255; d[i + 3] = on ? 255 : 0; }
    k.setTransform(1, 0, 0, 1, 0, 0); k.putImageData(im, 0, 0); return t;
  };
  for (const s of shapes) {
    if (s.bg) { const pal = { '#cfd6dc': '#6c7fd8', '#aeb6bd': '#303078', '#8d8f93': '#484878', '#b9bfc0': '#a8c0f0', '#dfe5e4': '#90d8c0', '#9fc3dc': '#78d8f0', '#7d9cb8': '#4878c0' }; c.drawImage(mono(s, pal[s.fill] || quant(s.fill)), 0, 0); continue; }
    if (s.eye || (s.fine && s.fill === '#1c120e')) {  // eyes as crisp pixel blocks
      const [x0, y0, x1, y1] = bbox(s.pts).map(v => Math.round(v / K));
      c.fillStyle = s.fill; c.fillRect(x0, y0, Math.max(s.eye ? 3 : 2, x1 - x0), Math.max(s.eye ? 2 : 2, y1 - y0)); continue;
    }
    const col = quant(s.soft ? shade(s.fill, .18) : s.fill);
    if (!s.line && !s.fine) { const edge = mono(s, '#17121f'); for (const [dx, dy] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) if (!(s.soft < .6)) c.drawImage(edge, dx, dy); }
    if (s.soft < .6) { const m = mono(s, col), k = m.getContext('2d'); k.globalCompositeOperation = 'destination-out'; for (let y = 0; y < h; y++) for (let x = y % 2; x < w; x += 2) k.fillRect(x, y, 1, 1); c.drawImage(m, 0, 0); continue; }
    c.drawImage(mono(s, col), 0, 0);
    if (s.shade) { const [x0, , x1] = bbox(s.pts); const m = mono(s, quant(shade(s.fill, -.25))), k = m.getContext('2d'); k.clearRect(0, 0, (x1 - (x1 - x0) * .25) / K, h); c.drawImage(m, 0, 0); }
  }
  if (text) {                                          // RPG dialogue box, bottom edge 150 px (50 low-res px) up
    const words = text.split(' '), lines = [''];
    for (const word of words) { const l = lines[lines.length - 1], t = l ? l + ' ' + word : word; if (t.length * 6 > 140 && l) lines.push(word); else lines[lines.length - 1] = t; }
    const bh = lines.length * 11 + 9, y0 = h - 50 - bh;
    c.fillStyle = '#f4f0dc'; c.fillRect(13, y0, w - 26, bh); c.fillStyle = '#17121f'; c.fillRect(15, y0 + 2, w - 30, bh - 4); c.fillStyle = '#5c6bc0'; c.fillRect(16, y0 + 3, w - 32, bh - 6); c.fillStyle = '#161a3a'; c.fillRect(17, y0 + 4, w - 34, bh - 8);
    lines.forEach((l, i) => {
      const x = Math.round((w - l.length * 6 + 1) / 2), y = y0 + 6 + i * 11;
      [...l].forEach((ch, j) => { const g = GLYPH[ch]; if (!g) throw new Error('no glyph ' + ch); for (let p = 0; p < 35; p++) if (g[p] === '1') { c.fillStyle = '#fff'; c.fillRect(x + j * 6 + p % 5, y + (p / 5 | 0), 1, 1); } });
    });
  }
  const [cv, out] = canvas(); out.imageSmoothingEnabled = false; out.drawImage(lo, 0, 0, W, H);
  document.body.appendChild(cv);
}

window.render = (style, n) => {
  document.body.innerHTML = '';
  window.TOON = style === '07_sunday_toon' ? { head: 1.17, eye: 1.25 } : style === '03_pixel_quest' ? { head: 1.08, eye: 1.2 } : { head: 1, eye: 1 };
  const shapes = buildFrame(n), text = CAP[n - 1];
  ({ '03_pixel_quest': pixel, '04_clean_vector': vector, '05_ink_comic': comic, '07_sunday_toon': toon, '09_watercolor_tale': water })[style](shapes, text, n);
};
