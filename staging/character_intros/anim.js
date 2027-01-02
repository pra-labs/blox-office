// Deterministic intro animation: window.setup(timing) once, then window.renderFrame(style, i) -> PNG data URL.
// World coordinates are 540x960 (as in the style_matrix prototype), drawn at 2x.
const K = 2, FPS = 30;
const FONT_B = '"Arial Black", Arial, sans-serif', FONT_C = '"Comic Sans MS", "Chalkboard SE", cursive';
const cv = document.createElement('canvas'); cv.width = W * K; cv.height = H * K; document.body.appendChild(cv);
const c = cv.getContext('2d');

let T, DUR, BLINKS, VIS, BEAT, CHUNKS;
const clamp = (v, a = 0, b = 1) => Math.max(a, Math.min(b, v));
const ease = x => { x = clamp(x); return x * x * (3 - 2 * x); };
const spring = x => x <= 0 ? 0 : 1 - Math.exp(-7 * x) * Math.cos(11 * x);
const pulse = (t, a, b, fade = .18) => ease((t - a) / fade) * ease((b - t) / fade);     // 0 -> 1 -> 0 envelope
const norm = w => w.toLowerCase().replace(/[^a-z0-9]/g, '');

// ---------------------------------------------------------------- characters
const CHARS = {
  me: {
    name: 'ABHINAV', role: 'LEAD SDET', comicBg: '#7fd4e8', accent: '#1f2a44',
    beats(find, cue) {
      return { roll: find('works').start, rollEnd: find('machine').end + .25, prod: find('prod').start, prodEnd: find('dikha').end + .3,
        fri: find('friday').start, sign: find('signoff').start, punch: find('sapne').start, shut: cue('laptop_shut', find('sapne').start),
        shots: [.9, find('works').start + .55, find('prod').start + .6, find('signoff').start + .35, find('sapne').start + .4, DUR - .25] };
    },
    camera(t, b) {
      let z = 1 + .04 * t / DUR, cy = 430;
      z += .14 * pulse(t, b.prod, b.prodEnd, .22);
      const p = spring((t - b.punch) * 1.4); z += .26 * p; cy -= 40 * p;
      return { z, cx: 270, cy };
    },
    punch: (t, b) => t >= b.punch,
    card(t, b, k) { vetoCard(t, b, k); },
    scene(t, f, b) {
      const x = 270, y = 372, r = 94, desk_ = y + 3.62 * r;
      const roll = pulse(t, b.roll, b.rollEnd), prod = pulse(t, b.prod, b.prodEnd), dead = t >= b.punch;
      const close = ease((t - b.shut) / .22);
      const nod = Math.sin(clamp((t - .35) / .75) * Math.PI * 2) * .09;
      const breathe = Math.sin(t * 2.1) * 3;
      const talk = f.vis === 'closed' ? 0 : 1;
      const spin = clamp((t - b.roll - .25) / .9) * Math.PI;                              // eyes sweep up and over
      chair(x, y + 20, 88);
      person('me', x, y + breathe, r, {
        expr: dead ? 'deadpan' : roll > .5 ? 'calm' : prod > .5 ? 'side' : 'calm',
        look: roll > .05 ? Math.cos(spin) * roll : 0, lookY: -1.4 * roll * Math.sin(spin),
        open: f.open, vis: f.vis, mouth: dead || (prod > .5) ? 'smirk' : undefined,
        brow: .09 * pulse(t, b.fri, b.fri + 1) + .05 * talk * Math.max(0, Math.sin(t * 5.3)),
        browR: .13 * pulse(t, b.sign, b.sign + 1.1),
        hy: dead ? 0 : nod + .018 * talk * Math.sin(t * 9), tilt: dead ? 0 : .035 * Math.sin(t * 1.7) + .11 * roll
      });
      desk(desk_);
      const up = spring((t - b.prod) * 1.6) * ease((b.prodEnd - t) / .2);                  // "prod pe dikha": point up
      const onLid = ease((t - (b.punch - .05)) / .2);
      const lid = desk_ - 8 - (150 - 128 * close) - 8;
      const lidHand = [(x + 78 - x) / r, (lid - y) / r];
      const rest = [1.62, 3.6], raised = [2.15, 1.75];
      const hr = [0, 1].map(k => rest[k] + (raised[k] - rest[k]) * up + (lidHand[k] - rest[k]) * onLid);
      arm('me', x, y + breathe, r, -1, [-1.85, 3.25], [-1.62, 3.6]);
      if (onLid < .5 && up < .1) arm('me', x, y + breathe, r, 1, [1.85, 3.25], hr);
      S.push(...capture(() => { laptop(x, desk_ + 12, 290); const h = 290 * .52 - (290 * .52 - 24) * close;
        S.length = S.length - 2; P([[x - 145, desk_ + 4 - h], [x + 145, desk_ + 4 - h], [x + 157, desk_ + 4], [x - 157, desk_ + 4]], '#c3c8cf', { prop: 1, shade: 1 });
        P(ell(x, desk_ + 4 - h * .5, 13, Math.max(3, 13 * (1 - close * .7)), 18), '#eef1f4', { prop: 1 }); }));
      if (!(onLid < .5 && up < .1)) {
        if (up > .5) {                                        // open "show me" palm: four spread fingers and a thumb
          const hx = x + hr[0] * r, hy = y + breathe + hr[1] * r, skin = SPEC_CAST.me.colors.skin;
          for (const k of [-1.5, -.5, .5, 1.5]) P(limb([hx + k * .11 * r, hy - .08 * r], [hx + k * .19 * r, hy - (.62 - Math.abs(k) * .05) * r], .085 * r, .072 * r), skin, { who: 'me' });
          P(limb([hx - .12 * r, hy + .05 * r], [hx - .5 * r, hy - .14 * r], .11 * r, .085 * r), skin, { who: 'me' });
        }
        arm('me', x, y + breathe, r, 1, [1.9, 3.15 - .2 * up], hr);
      }
    }
  },

  alex: {
    name: 'ALEX', role: 'SDET · CHAOS DETECTOR', comicBg: '#ffd0a0',
    beats(find, cue) {
      const b = { mug: cue('mug_clink', find('coffee').start), ci: find('flaky').start, green: find('green').start, file: find('maine').start, assert: find('assert').start, punch: find('bro').start };
      b.shots = [.9, b.mug + .6, b.green + .5, b.assert + .5, b.punch + .5, DUR - .2];
      return b;
    },
    camera(t, b) { const p = spring((t - b.punch) * 1.4); return { z: 1 + .04 * t / DUR + .2 * p, cx: 270, cy: 420 - 35 * p }; },
    punch: (t, b) => t >= b.punch,
    card(t, b, k) {                                            // CI monitor: green ticks flash in, then the assert line
      popCard(t, b.green, b.punch - .05, 396, 208, 236, 160, k, () => {
        text('CI BUILD', 0, -60, 22, k.ink, k.font);
        for (let n = 0; n < 3; n++) {
          if (t < b.green + .12 + n * .16) continue;
          const y = -28 + n * 30;
          c.fillStyle = '#23b35a'; c.beginPath(); c.arc(-82, y, 11, 0, 7); c.fill();
          c.strokeStyle = '#fff'; c.lineWidth = 3.5; c.beginPath(); c.moveTo(-88, y); c.lineTo(-83, y + 5); c.lineTo(-75, y - 5); c.stroke();
          if (n < 2 || t < b.assert) { c.fillStyle = '#93a59a'; c.fillRect(-60, y - 5, 150 - n * 30, 10); }
          else text('assert true == true', -62, y, 15, '#d81f26', 'Menlo, monospace', 700, 'left');
        }
      });
    },
    scene(t, f, b) {
      const x = 270, y = 374, r = 94, desk_ = y + 3.62 * r;
      const lift = ease((t - b.mug) / .35) * ease((b.mug + 1.5 - t) / .35);
      const skeptic = pulse(t, b.green, b.punch, .2), dead = t >= b.punch;
      const shake = dead ? Math.sin((t - b.punch) * 13) * Math.max(0, 1 - (t - b.punch) / 1.3) : 0;
      chair(x, y + 20, 88);
      person('alex', x, y + Math.sin(t * 2.4) * 3, r, {
        expr: dead ? 'deadpan' : skeptic > .5 ? 'side' : 'calm', look: dead ? 0 : .8 * skeptic, open: f.open, vis: f.vis, mouth: dead ? 'smirk' : undefined,
        browR: .17 * skeptic, brow: .06 * pulse(t, b.ci, b.ci + .8),
        hx: .09 * shake, hy: .025 * (f.vis === 'closed' ? 0 : Math.sin(t * 10)), tilt: .05 * Math.sin(t * 2.3) * (dead ? 0 : 1) + .06 * skeptic
      });
      desk(desk_);
      laptop(x + 60, desk_ + 12, 190);
      const rest = [-1.6, 3.35], up = [-1.55, 1.85];
      arm('alex', x, y, r, -1, [-2.05, 3.15 - .3 * lift], [0, 1].map(k => rest[k] + (up[k] - rest[k]) * lift), { mug: 1 });
      arm('alex', x, y, r, 1, [1.9, 3.25], [1.2, 3.55]);
    }
  },

  maya: {
    name: 'MAYA', role: 'SENIOR ARCHITECT', comicBg: '#b7a6ff',
    beats(find, cue) {
      const b = { calm: find('chillati').start, diagram: cue('pop', find('architecture').start), quiet: find('chup').start, short: find('shortcut').start, punch: find('blast').start };
      b.adjust = b.calm - .1;
      b.shots = [.9, b.adjust + .5, b.diagram + .7, b.short + .4, b.punch + .5, DUR - .2];
      return b;
    },
    camera(t, b) { const p = spring((t - b.punch) * 1.4); return { z: 1 + .045 * t / DUR + .19 * p, cx: 270, cy: 420 - 30 * p }; },
    punch: (t, b) => t >= b.punch,
    card(t, b, k) {                                            // system diagram
      popCard(t, b.diagram, b.punch - .05, 396, 208, 232, 164, k, () => {
        const node = (x, y, label, col, at) => { const a = spring((t - b.diagram - at) * 2.2); if (a <= 0) return; c.save(); c.translate(x, y); c.scale(a, a); c.fillStyle = col; c.fillRect(-36, -16, 72, 32); text(label, 0, 1, 15, '#fff', k.font); c.restore(); };
        c.strokeStyle = k.ink; c.lineWidth = 3; c.beginPath(); c.moveTo(0, -42); c.lineTo(0, -6); c.moveTo(-62, 36); c.lineTo(-62, -6); c.lineTo(62, -6); c.lineTo(62, 36); c.stroke();
        node(0, -52, 'API', '#3f7fc4', .05); node(-62, 46, 'QUEUE', '#7a4ac4', .25); node(62, 46, 'DB', t > b.short ? '#d81f26' : '#2c7a4b', .4);
      });
    },
    scene(t, f, b) {
      const x = 270, y = 374, r = 94, desk_ = y + 4.3 * r;
      const adj = pulse(t, b.adjust, b.adjust + 1, .28), dry = t >= b.punch;
      person('maya', x, y + Math.sin(t * 1.8) * 2.5, r, {
        expr: dry ? 'side' : 'calm', look: dry ? .1 : t > b.diagram && t < b.quiet ? .75 : 0, lookY: t > b.diagram && t < b.quiet ? -.6 : 0, open: f.open, vis: f.vis,
        mouth: dry ? 'smirk' : undefined, browR: .15 * pulse(t, b.short, DUR + 1), brow: .05 * pulse(t, b.quiet, b.quiet + .9),
        gy: -.07 * pulse(t, b.adjust + .35, b.adjust + .75, .15), tilt: .02 * Math.sin(t * 1.3) + (dry ? -.05 : 0), hy: .012 * (f.vis === 'closed' ? 0 : Math.sin(t * 8))
      });
      // arms crossed; the right hand leaves the cross to push the glasses up
      arm('maya', x, y, r, -1, [-1.6, 3.2], [.55, 3.0]);
      const rest = [-.75, 2.75], touch = [.95, .05];
      arm('maya', x, y, r, 1, [1.6 + .35 * adj, 3.25 - .9 * adj], [0, 1].map(k => rest[k] + (touch[k] - rest[k]) * adj));
      desk(desk_);
    }
  },

  owen: {
    name: 'OWEN', role: 'ENGINEERING MANAGER', comicBg: '#ffe27a', redAlarm: true,
    beats(find, cue) {
      const b = { hey: find('hey').start, quick: find('quick').start, fri: find('friday').start, tension: find('tension').start, wait: find('haiwait').start, punch: find('prod').start };
      b.panic = Math.max(b.wait, b.punch - .45);
      b.shots = [b.hey + .55, b.quick + .5, b.fri + .4, b.tension + .6, b.punch + .45, DUR - .2];
      return b;
    },
    camera(t, b) { const p = spring((t - b.punch) * 1.5); const q = t > b.punch ? Math.sin(t * 47) * 2.5 * Math.max(0, 1 - (t - b.punch)) : 0; return { z: 1 + .035 * t / DUR + .24 * p, cx: 270 + q, cy: 410 - 40 * p }; },
    punch: (t, b) => t >= b.punch,
    card(t, b, k) {
      popCard(t, b.quick, b.tension, 404, 198, 200, 104, k, () => { text('5 MIN SYNC', 0, -18, 24, k.ink, k.font); text(t > b.fri ? '+ FRIDAY HOTFIX' : '(just a quick one)', 0, 20, 17, t > b.fri ? '#d81f26' : k.ink, k.font); });
      popCard(t, b.punch, DUR + 1, 398, 198, 220, 104, k, () => { text('PROD DOWN', 0, -14, 30, '#d81f26', k.font); text('SEV-1 · 500 errors', 0, 24, 17, k.ink, k.font); });
    },
    scene(t, f, b) {
      const x = 270, y = 372, r = 88, desk_ = y + 4.3 * r;
      const panic = t >= b.panic;
      const clapping = pulse(t, b.hey - .15, b.quick - .1, .15);
      const watch = pulse(t, b.quick, b.tension - .1, .25);
      const up = spring((t - b.panic) * 2);
      person('owen', x, y + Math.sin(t * 3) * 3, r, {
        expr: panic ? 'panic' : clapping > .5 ? 'announce' : 'smile', look: panic ? 0 : -.7 * watch, lookY: panic ? 0 : .9 * watch, open: panic ? 1 : f.open, vis: f.vis,
        brow: panic ? .06 : .04, hx: panic ? Math.sin(t * 40) * .018 : 0, hy: .03 * (f.vis === 'closed' ? 0 : Math.sin(t * 9)), tilt: panic ? 0 : .06 * Math.sin(t * 2)
      });
      const hit = Math.abs(Math.sin((t - b.hey) * 11));
      const pose = (side) => {
        let e = [side * 2.0, 3.3], h = [side * 1.55, 3.7];
        const mix = (e2, h2, k) => { e = e.map((v, i) => v + (e2[i] - v) * k); h = h.map((v, i) => v + (h2[i] - v) * k); };
        mix([side * 2.15, 3.15], [side * (.22 + .65 * hit), 2.45], clapping);
        if (side < 0) mix([-2.05, 3.0], [-.35, 2.4], watch); else mix([1.9, 3.3], [.15, 3.0], watch);
        mix([side * 2.35, 1.9], [side * 1.38, .15], panic ? up : 0);
        return [e, h];
      };
      desk(desk_);
      for (const side of [-1, 1]) { const [e, h] = pose(side); arm('owen', x, y, r, side, e, h); }
      if (watch > .5) { const [, h] = pose(-1); R(x + (h[0] - .42) * r, y + (h[1] - .2) * r, .34 * r, .4 * r, '#1c1f26', r * .09, { who: 'owen' }); P(ell(x + (h[0] - .25) * r, y + h[1] * r, .12 * r, .14 * r, 18), '#7fe0ff', { who: 'owen', fine: 1 }); }
      if (clapping > .5 && hit < .3) for (const dx of [-1, 0, 1]) Ln([[x + dx * .55 * r, y + 1.95 * r], [x + dx * .9 * r, y + 1.6 * r]], '#ffb020', 7, { fx: 1 });
    }
  }
};
function capture(draw) { const keep = S; S = []; draw(); const out = S; S = keep; return out; }

// ---------------------------------------------------------------- timeline
window.setup = (timing, who) => {
  T = timing; DUR = T.duration; const C = CHARS[who]; T.who = who;
  const find = w => { const hit = T.words.find(x => norm(x.w).startsWith(w)) || T.words.find(x => norm(x.w).includes(w)); if (!hit) throw new Error('beat word missing: ' + w); return hit; };
  BEAT = C.beats(find, (type, d) => (T.cues.find(q => q.type === type) || { t: d }).t);
  let s = 5; const rand = () => (s = (s * 16807) % 2147483647) / 2147483647;
  BLINKS = []; for (let t = 1.2; t < DUR; t += 2.5 + rand() * 1.5) BLINKS.push(t);
  // visemes: loudness decides how far the mouth opens, the word's vowels decide the shape
  VIS = T.rms.map((v, i) => {
    const t = i / FPS, w = T.words.find(x => t >= x.start - .03 && t <= x.end + .03);
    if (v < .07 || !w) return 'closed';
    const vow = norm(w.w).match(/[aeiou]/g) || ['a'];
    const ch = vow[Math.min(vow.length - 1, Math.floor(clamp((t - w.start) / Math.max(.05, w.end - w.start)) * vow.length))];
    if (v < .2) return 'small';
    if (ch === 'o' || ch === 'u') return 'O';
    if (ch === 'a') return v > .5 ? 'wide' : 'mid';
    return v > .55 ? 'mid' : 'small';
  });
  for (let i = 1; i < VIS.length - 1; i++) if (VIS[i] !== VIS[i - 1] && VIS[i] !== VIS[i + 1] && VIS[i] !== 'closed' && VIS[i - 1] !== 'closed') VIS[i] = VIS[i - 1];
  // caption chunks: at most 4 words / 22 characters, never across sentences
  CHUNKS = []; let cur = [];
  for (const w of T.words) {
    if (cur.length && (cur.length >= 4 || cur.map(x => x.w).join(' ').length + w.w.length > 22 || w.sentence !== cur[0].sentence || /[.?!…—]['’]?$/.test(cur[cur.length - 1].w))) { CHUNKS.push(cur); cur = []; }
    cur.push(w);
  }
  CHUNKS.push(cur);
  return { frames: T.frames, beats: BEAT };
};

// ---------------------------------------------------------------- shared drawing
const path = (x, pts, closed = true) => { x.beginPath(); pts.forEach((p, i) => i ? x.lineTo(p[0], p[1]) : x.moveTo(p[0], p[1])); if (closed) x.closePath(); };
const bbox = pts => pts.reduce((b, [x, y]) => [Math.min(b[0], x), Math.min(b[1], y), Math.max(b[2], x), Math.max(b[3], y)], [1e9, 1e9, -1e9, -1e9]);
const screenSpace = () => c.setTransform(K, 0, 0, K, 0, 0);
const camSpace = m => c.setTransform(K * m.z, 0, 0, K * m.z, K * m.cx * (1 - m.z), K * m.cy * (1 - m.z));
let seed = 1;
const rnd = () => (seed = (seed * 16807) % 2147483647) / 2147483647;

// karaoke caption; block bottom sits 150 px (MarginV 300 at 1080x1920) above the frame bottom
function caption(t, st) {
  let i = -1; CHUNKS.forEach((ch, k) => { if (t >= ch[0].start - 1e-3) i = k; });
  if (i < 0) return;
  const ch = CHUNKS[i], next = CHUNKS[i + 1];
  if (t > ch[ch.length - 1].end + .6 && (!next || t < next[0].start)) return;
  let size = st.size; const font = () => c.font = `${st.weight} ${size}px ${st.font}`;
  let lines;
  for (;;) {
    font(); lines = [[]];
    for (const w of ch) { const l = lines[lines.length - 1]; if (l.length && c.measureText([...l, w].map(x => x.w).join(' ')).width > 410) lines.push([w]); else l.push(w); }
    if (lines.length <= 2 && lines.every(l => c.measureText(l.map(x => x.w).join(' ')).width <= 430)) break;
    size -= 2;
  }
  const lh = size * 1.3, bottom = H - 150, top = bottom - lh * lines.length;
  const wmax = Math.max(...lines.map(l => c.measureText(l.map(x => x.w).join(' ')).width));
  const active = [...ch].reverse().find(w => t >= w.start - 1e-3) || ch[0];
  st.box(W / 2 - wmax / 2 - 20, top - 12, wmax + 40, lh * lines.length + 24);
  font(); c.textAlign = 'left'; c.textBaseline = 'middle'; c.lineJoin = 'round';
  lines.forEach((l, n) => {
    let x = W / 2 - c.measureText(l.map(w => w.w).join(' ')).width / 2; const y = top + lh * (n + .5);
    for (const w of l) {
      if (st.stroke) { c.lineWidth = st.stroke; c.strokeStyle = st.strokeColor; c.strokeText(w.w, x, y); }
      c.fillStyle = w === active ? st.active : st.color; c.fillText(w.w, x, y);
      x += c.measureText(w.w + ' ').width;
    }
  });
}
const text = (s, x, y, size, color, font = FONT_B, weight = 900, align = 'center') => { c.font = `${weight} ${size}px ${font}`; c.textAlign = align; c.textBaseline = 'middle'; c.fillStyle = color; c.fillText(s, x, y); };

// pop-up cards: shared content and motion, per-style skin
function popCard(t, from, to, cx, cy, w, h, skin, draw) {
  const a = spring((t - from) * 1.7) * ease((to - t) / .15);
  if (a <= .01) return;
  c.save(); c.translate(cx, cy); c.scale(a, a); c.rotate(.04);
  skin.panel(-w / 2, -h / 2, w, h); c.lineCap = 'round'; draw(); c.restore();
}
function vetoCard(t, b, skin) {
  popCard(t, b.fri, b.punch, 404, 232, 200, 100, skin, () => {
    text('FRIDAY', 0, -18, 26, skin.ink, skin.font); text('DEPLOY?', 0, 16, 26, skin.ink, skin.font);
    const k = ease((t - b.sign) / .18);
    if (k > 0) { c.strokeStyle = '#e03b3b'; c.lineWidth = 7; c.beginPath(); c.moveTo(-86, 40); c.lineTo(-86 + 172 * k, 40 - 80 * k); c.stroke(); }
  });
}
// largest size up to `size` that keeps the title inside its box
function fit(s, size, max, font, weight) { while (size > 12) { c.font = `${weight} ${size}px ${font}`; if (c.measureText(s).width <= max) break; size--; } return size; }

// ---------------------------------------------------------------- clean vector
const PAL = { '#cfd6dc': '#dbe9f6', '#aeb6bd': '#35466b', '#8d8f93': '#46597f', '#b9bfc0': '#c3d6ec', '#dfe5e4': '#c9dcf0', '#b98453': '#f0a868', '#8d5f3a': '#d98b52', '#6f4729': '#b86f3d' };
function vector(shapes, cam, t, C) {
  let alarmDrawn = false;
  screenSpace(); c.fillStyle = '#dbe9f6'; c.fillRect(0, 0, W, H);
  camSpace(cam); c.lineCap = c.lineJoin = 'round';
  for (const s of shapes) {
    if (!s.bg && !alarmDrawn && C.redAlarm && C.punch(t, BEAT)) {   // red burst behind the character
      alarmDrawn = true; c.save(); screenSpace(); c.fillStyle = 'rgba(224,59,59,.34)'; c.fillRect(0, 0, W, H); c.translate(270, 360); c.rotate(t * .25); c.fillStyle = 'rgba(255,196,61,.55)';
      for (let k = 0; k < 18; k++) { const a = k / 18 * 6.283; c.beginPath(); c.moveTo(0, 0); c.arc(0, 0, 900, a, a + .13); c.fill(); }
      c.restore();
    }
    const fill = PAL[s.fill] || s.fill;
    if (s.line) { path(c, s.pts, false); c.strokeStyle = fill; c.lineWidth = s.line; c.stroke(); continue; }
    path(c, s.pts); c.globalAlpha = s.soft ? Math.min(1, s.soft + .1) : 1; c.fillStyle = fill; c.fill(); c.globalAlpha = 1;
    if (s.shade) {
      const [x0, y0, x1, y1] = bbox(s.pts);
      c.save(); path(c, s.pts); c.clip(); c.fillStyle = 'rgba(27,35,80,.13)'; c.beginPath();
      c.ellipse(x1 + (x1 - x0) * .12, (y0 + y1) / 2 + (y1 - y0) * .12, (x1 - x0) * .42, (y1 - y0) * .72, 0, 0, 7); c.fill(); c.restore();
    }
  }
  screenSpace();
  for (let i = 0; i < 9; i++) {                       // slow floating check/dot motes
    const x = 30 + (i * 137) % 480, y = 150 + ((i * 211 - t * (8 + i % 3 * 5)) % 420 + 420) % 420;
    if (x > 110 && x < 430) continue;
    c.fillStyle = i % 2 ? 'rgba(255,176,32,.55)' : 'rgba(53,70,107,.28)'; c.beginPath(); c.arc(x, y, 4 + i % 3 * 2, 0, 7); c.fill();
  }
  const a = spring((t - .15) * 1.6);                   // role badge
  c.save(); c.translate(270 - (1 - a) * 460, 84);
  const title = `${C.name} // ${C.role}`, ts = fit(title, 28, 420, FONT_B, 900), tw = c.measureText(title).width;
  c.fillStyle = '#17213d'; c.beginPath(); c.roundRect(-tw / 2 - 30, -34, tw + 60, 68, 34); c.fill();
  c.fillStyle = '#ffb020'; c.fillRect(-tw / 2, 20, tw, 4);
  text(title, 0, -1, ts, '#fff');
  c.restore();
  C.card(t, BEAT, { ink: '#17213d', font: FONT_B, panel: (x, y, w, h) => { c.fillStyle = '#fff'; c.beginPath(); c.roundRect(x, y, w, h, 18); c.fill(); c.fillStyle = '#ffb020'; c.fillRect(x + 18, y + h - 7, w - 36, 7); } });
  caption(t, { size: 36, weight: 900, font: FONT_B, color: '#fff', active: '#ffc53d', box: (x, y, w, h) => { c.fillStyle = '#17213d'; c.beginPath(); c.roundRect(x, y, w, h, 22); c.fill(); } });
}

// ---------------------------------------------------------------- sunday toon (paper is static; line boil steps every 5 frames = 6 fps)
const paper = (() => {
  const p = document.createElement('canvas'); p.width = W * K; p.height = H * K; const x = p.getContext('2d'); seed = 7;
  for (let i = 0; i < 70000; i++) { x.fillStyle = rnd() < .5 ? 'rgba(120,90,50,.09)' : 'rgba(255,255,255,.14)'; x.fillRect(rnd() * p.width, rnd() * p.height, 2.6, 2.6); }
  return p;
})();
const wob = (pts, a) => {
  const out = []; const ph = rnd() * 9;
  for (let i = 0; i < pts.length; i++) {
    const p = pts[i], q = pts[(i + 1) % pts.length], n = Math.max(1, Math.round(Math.hypot(q[0] - p[0], q[1] - p[1]) / 14));
    for (let k = 0; k < n; k++) { const u = k / n, j = out.length; out.push([p[0] + (q[0] - p[0]) * u + Math.sin(j * .9 + ph) * a * .7 + (rnd() - .5) * a * .7, p[1] + (q[1] - p[1]) * u + Math.cos(j * .7 + ph) * a * .7 + (rnd() - .5) * a * .7]); }
  }
  return out;
};
function toon(shapes, cam, t, C, i) {
  const boil = Math.floor(i / 5) % 3, seen = {};
  screenSpace(); c.fillStyle = '#f6ecd4'; c.fillRect(0, 0, W, H);
  camSpace(cam); c.lineJoin = c.lineCap = 'round';
  for (const s of shapes) {
    if (s.line) { path(c, s.pts, false); c.strokeStyle = s.fill === '#ffffff' ? '#fff' : s.glass ? '#3a2a22' : s.fill; c.lineWidth = s.line * 1.25; c.stroke(); continue; }
    // seed by shape identity so one shape appearing never re-rolls the others; background lines do not boil
    const key = s.fill + s.pts.length + (s.bg ? 'b' : ''); seen[key] = (seen[key] || 0) + 1;
    seed = 1; for (const ch of key) seed = (seed * 31 + ch.charCodeAt(0)) % 2147483000;
    seed += seen[key] * 7919 + (s.bg ? 0 : boil * 104729) + 1;
    const pts = s.fine || s.eye ? s.pts : wob(s.pts, s.bg ? 1.6 : 1.4);
    c.save(); if (s.bg) c.globalAlpha = .5; if (s.soft) c.globalAlpha *= s.soft;
    path(c, pts); c.fillStyle = shade(s.fill, s.soft ? .15 : .1); c.translate(s.fine ? 0 : 2.5, s.fine ? 0 : 2); c.fill(); c.restore();
    if (s.fine || (s.soft && s.soft < .6)) continue;
    c.strokeStyle = s.bg ? 'rgba(90,64,50,.45)' : '#43281e'; c.lineWidth = s.bg ? 1.6 : 3.2; path(c, pts); c.stroke();
    if (!s.bg && !s.eye) { c.lineWidth = .9; path(c, wob(s.pts, 2)); c.stroke(); }
  }
  c.setTransform(1, 0, 0, 1, 0, 0); c.drawImage(paper, 0, 0); screenSpace();
  const box = (x, y, w, h, rad = 20) => { seed = 99 + boil * 31 + Math.round(w); c.fillStyle = '#fff8e6'; c.strokeStyle = '#43281e'; c.lineWidth = 3.5; path(c, wob(rrect(x, y, w, h, rad), 1.4)); c.fill(); c.stroke(); };
  c.save(); c.translate(270, 82 - (1 - spring((t - .15) * 1.6)) * 200); c.rotate(-.025);
  box(-178, -44, 356, 88);
  text(C.name + ' says hi!', 0, -17, 22, '#b4532a', FONT_C, 700); text(C.role, 0, 16, 34, '#43281e', FONT_C, 700);
  c.restore();
  C.card(t, BEAT, { ink: '#43281e', font: FONT_C, panel: (x, y, w, h) => box(x, y, w, h, 14) });
  caption(t, { size: 40, weight: 700, font: FONT_C, color: '#43281e', active: '#d9531e', box: (x, y, w, h) => box(x, y, w, h) });
}

// ---------------------------------------------------------------- ink comic
const dots = (color, gap, r) => { const p = document.createElement('canvas'); p.width = p.height = gap; const k = p.getContext('2d'); k.fillStyle = color; k.beginPath(); k.arc(gap / 2, gap / 2, r, 0, 7); k.fill(); return c.createPattern(p, 'repeat'); };
const bgDots = dots('rgba(20,30,90,.35)', 9, 2.4), shDots = dots('rgba(10,0,30,.5)', 7, 2.1), skinDots = dots('rgba(200,40,40,.28)', 7, 1.6);
const punch = hex => { const n = parseInt(hex.slice(1), 16), v = [n >> 16, n >> 8 & 255, n & 255], m = (v[0] + v[1] + v[2]) / 3; return '#' + v.map(a => clamp(Math.round(m + (a - m) * 1.5 + (a - 128) * .12), 0, 255).toString(16).padStart(2, '0')).join(''); };
function comic(shapes, cam, t, C, i, who) {
  const hit = CHARS[who].punch(t, BEAT);
  screenSpace(); c.lineJoin = c.lineCap = 'round';
  c.fillStyle = hit ? '#e8322f' : C.comicBg; c.fillRect(0, 0, W, H);
  c.save(); c.translate(270, 360); c.rotate(hit ? Math.floor(i / 3) * .035 : t * .02); c.fillStyle = hit ? '#ffd23f' : 'rgba(255,255,255,.5)';
  for (let k = 0; k < 28; k++) { const a = k / 28 * 6.283; c.beginPath(); c.moveTo(0, 0); c.lineTo(Math.cos(a) * 900, Math.sin(a) * 900); c.lineTo(Math.cos(a + .09) * 900, Math.sin(a + .09) * 900); c.fill(); }
  c.restore();
  c.fillStyle = bgDots; c.fillRect(0, 0, W, H);
  camSpace(cam);
  for (const s of shapes) {
    if (s.bg) {
      if (hit || s.fine || s.fill === '#cfd6dc' || s.fill === '#8d8f93' || s.fill === '#b9bfc0') continue;
      path(c, s.pts); c.fillStyle = s.light ? '#fff' : 'rgba(255,255,255,.55)'; c.fill(); c.strokeStyle = '#111'; c.lineWidth = 3; c.stroke(); continue;
    }
    if (s.line) { path(c, s.pts, false); c.strokeStyle = punch(s.fill); c.lineWidth = s.line * (s.glass ? 1.5 : 1.2); c.stroke(); continue; }
    path(c, s.pts); c.globalAlpha = s.soft || 1; c.fillStyle = s.eye || s.fine ? s.fill : punch(s.fill); c.fill(); c.globalAlpha = 1;
    const [x0, y0, x1, y1] = bbox(s.pts);
    if (s.shade) {
      c.save(); path(c, s.pts); c.clip();
      c.fillStyle = s.head ? skinDots : shDots; c.beginPath(); c.moveTo(x0 + (x1 - x0) * .58, y0); c.lineTo(x1, y0); c.lineTo(x1, y1); c.lineTo(x0 + (x1 - x0) * .42, y1); c.fill();
      c.fillStyle = s.young ? 'rgba(0,0,0,0)' : '#0d0b12'; c.beginPath(); c.moveTo(x1, y0 + (y1 - y0) * .2); c.quadraticCurveTo(x0 + (x1 - x0) * (s.head ? .93 : .68), (y0 + y1) / 2, x1 - (x1 - x0) * (s.head ? .28 : .42), y1); c.lineTo(x1, y1); c.fill();
      c.restore();
    }
    if (!s.fine && !(s.soft < .6)) { path(c, s.pts); c.strokeStyle = '#0d0b12'; c.lineWidth = Math.min(6, Math.max(2.4, Math.min(x1 - x0, y1 - y0) * .05 + 1.8)); c.stroke(); }
  }
  screenSpace();
  c.strokeStyle = '#fff'; c.lineWidth = 16; c.strokeRect(0, 0, W, H); c.strokeStyle = '#0d0b12'; c.lineWidth = 6; c.strokeRect(11, 11, W - 22, H - 22);
  const box = (x, y, w, h, fill) => { c.fillStyle = '#0d0b12'; c.fillRect(x + 7, y + 7, w, h); c.fillStyle = fill; c.fillRect(x, y, w, h); c.lineWidth = 4; c.strokeStyle = '#0d0b12'; c.strokeRect(x, y, w, h); };
  c.save(); c.translate(270, 88 - (1 - spring((t - .1) * 1.6)) * 220); c.rotate(-.03);
  box(-210, -40, 420, 80, '#ffd23f');
  text(`${C.name} // ${C.role}`, 0, 2, fit(`${C.name} // ${C.role}`, 31, 396, FONT_C, 700), '#0d0b12', FONT_C, 700);
  c.restore();
  C.card(t, BEAT, { ink: '#0d0b12', font: FONT_C, panel: (x, y, w, h) => box(x, y, w, h, '#fff') });
  caption(t, { size: 38, weight: 700, font: FONT_C, color: '#0d0b12', active: '#d81f26', box: (x, y, w, h) => box(x, y, w, h, '#fff') });
  const flash = 1 - (t - BEAT.punch) / .14;
  if (flash > 0 && flash <= 1) { c.fillStyle = `rgba(255,255,255,${flash * .8})`; c.fillRect(0, 0, W, H); }
}

window.renderFrame = (style, i) => {
  const who = T.who, C = CHARS[who], t = i / FPS;
  window.TOON = style === 'sunday_toon' ? { head: 1.1, eye: 1.2 } : { head: 1, eye: 1 };
  const since = Math.min(...BLINKS.map(b => t >= b ? t - b : 9));
  const f = { vis: VIS[i] || 'closed', open: since < .16 ? Math.abs(since - .08) / .08 : 1 };
  S = []; office(); C.scene(t, f, BEAT);
  const cam = C.camera(t, BEAT);
  ({ clean_vector: vector, sunday_toon: toon, ink_comic: comic })[style](S, cam, t, C, i, who);
  return cv.toDataURL('image/png');
};
