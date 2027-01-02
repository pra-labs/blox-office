// Shared 2D scene + character rig. Every shape is a point list so each style can redraw it its own way.
const SPEC_CAST = window.SPEC.cast, CAP = window.SPEC.frames.map(f => f.caption);
const W = 540, H = 960;

function ell(cx, cy, rx, ry, n = 40, a0 = 0, a1 = Math.PI * 2) {
  const p = [];
  for (let i = 0; i <= n; i++) { const a = a0 + (a1 - a0) * i / n; p.push([cx + Math.cos(a) * rx, cy + Math.sin(a) * ry]); }
  return p;
}
function smooth(c, closed = true, n = 8) {              // Catmull-Rom through control points
  const out = [], L = c.length, at = i => closed ? c[(i + L) % L] : c[Math.max(0, Math.min(L - 1, i))];
  for (let i = 0; i < (closed ? L : L - 1); i++) {
    const [p0, p1, p2, p3] = [at(i - 1), at(i), at(i + 1), at(i + 2)];
    for (let k = 0; k < n; k++) {
      const t = k / n, t2 = t * t, t3 = t2 * t;
      out.push([0, 1].map(d => .5 * (2 * p1[d] + (-p0[d] + p2[d]) * t + (2 * p0[d] - 5 * p1[d] + 4 * p2[d] - p3[d]) * t2 + (-p0[d] + 3 * p1[d] - 3 * p2[d] + p3[d]) * t3)));
    }
  }
  if (!closed) out.push(c[L - 1]);
  return out;
}
function rrect(x, y, w, h, r = 6) {
  r = Math.min(r, w / 2, h / 2);
  return [...ell(x + w - r, y + r, r, r, 6, -Math.PI / 2, 0), ...ell(x + w - r, y + h - r, r, r, 6, 0, Math.PI / 2),
  ...ell(x + r, y + h - r, r, r, 6, Math.PI / 2, Math.PI), ...ell(x + r, y + r, r, r, 6, Math.PI, Math.PI * 1.5)];
}
function limb(a, b, ra, rb) {                            // tapered capsule
  const t = Math.atan2(b[1] - a[1], b[0] - a[0]);
  return [...ell(a[0], a[1], ra, ra, 10, t + Math.PI / 2, t + Math.PI * 1.5), ...ell(b[0], b[1], rb, rb, 10, t - Math.PI / 2, t + Math.PI / 2)];
}
function shade(hex, f) {
  const n = parseInt(hex.slice(1), 16);
  return '#' + [n >> 16, n >> 8 & 255, n & 255].map(v => Math.round(Math.max(0, Math.min(255, f < 0 ? v * (1 + f) : v + (255 - v) * f))).toString(16).padStart(2, '0')).join('');
}

let S = [];
const P = (pts, fill, o = {}) => S.push({ pts, fill, ...o });
const Ln = (pts, color, w, o = {}) => S.push({ pts, fill: color, line: w, ...o });
const R = (x, y, w, h, fill, r = 4, o = {}) => P(rrect(x, y, w, h, r), fill, o);

// ---------------------------------------------------------------- character
// who, head centre (x,y), head radius r; o: expr, look(-1..1), hands [[x,y],[x,y]] in head radii, legs, tilt
function person(who, x, y, r, o = {}) {
  const C = SPEC_CAST[who].colors, T = window.TOON || { head: 1, eye: 1 };
  const g = { who };
  const U = (dx, dy) => [x + dx * r, y + dy * r];
  const sm = (pts, n) => smooth(pts.map(p => U(...p)), true, n);
  const female = who === 'maya';
  const sw = female ? 1.25 : who === 'owen' ? 1.65 : 1.5;
  const torsoCol = { me: C.polo, alex: C.hoodie, maya: C.blazer, owen: C.shirt }[who];

  if (female) P(sm([[-1.05, -.5], [0, -1.28], [1.05, -.5], [1.22, .7], [1.3, 1.55], [.55, 1.75], [-.55, 1.75], [-1.3, 1.55], [-1.22, .7]]), C.hair, g);   // back hair
  if (who === 'alex') P(sm([[-1.15, 1.25], [-.8, .55], [.8, .55], [1.15, 1.25], [0, 1.7]]), shade(C.hoodie, -.18), g); // hood
  if (o.legs) {
    const pc = who === 'owen' ? C.chinos : C.pants;
    R(x - sw * .72 * r, y + 4.1 * r, sw * .66 * r, (o.legs) * r, pc, r * .25, g);
    R(x + sw * .06 * r, y + 4.1 * r, sw * .66 * r, (o.legs) * r, pc, r * .25, g);
    for (const s of [-1, 1]) P(ell(x + s * sw * .45 * r, y + (4.1 + o.legs) * r, r * .48, r * .2), '#2a1c14', g);
  }
  R(x - .34 * r, y + .6 * r, .68 * r, .9 * r, shade(C.skin, -.12), r * .2, g);                          // neck
  const torso = [[-.45, 1.18], [-sw * .82, 1.38], [-sw, 1.9], [-sw * .9, 3], [-sw * .8, 4.45], [0, 4.6], [sw * .8, 4.45], [sw * .9, 3], [sw, 1.9], [sw * .82, 1.38], [.45, 1.18], [0, 1.28]];
  P(sm(torso, 5), torsoCol, { ...g, shade: 1 });
  if (who === 'me') {                                                                                  // polo collar + placket
    P([U(-.5, 1.12), U(-.04, 1.34), U(-.34, 1.7)], shade(C.polo, .22), g);
    P([U(.5, 1.12), U(.04, 1.34), U(.34, 1.7)], shade(C.polo, .22), g);
    R(x - .09 * r, y + 1.34 * r, .18 * r, 1.05 * r, shade(C.polo, .14), 2, g);
    for (const d of [1.62, 2.05]) P(ell(x, y + d * r, r * .055, r * .055, 10), '#e8e8ee', { ...g, fine: 1 });
  }
  if (who === 'alex') {
    P([U(-.55, 1.18), U(0, 1.38), U(.55, 1.18), U(.38, 4.45), U(-.38, 4.45)], C.tee, g);              // open hoodie shows olive tee
    Ln([U(-.55, 1.2), U(-.4, 4.4)], shade(C.hoodie, .3), r * .07, g);
    Ln([U(.55, 1.2), U(.4, 4.4)], shade(C.hoodie, .3), r * .07, g);
    Ln([U(-.4, 1.2), U(0, 2.75)], C.lanyard, r * .13, g);
    Ln([U(.4, 1.2), U(0, 2.75)], C.lanyard, r * .13, g);
    R(x - .34 * r, y + 2.7 * r, .68 * r, .88 * r, '#f4f4f4', 4, g);
    R(x - .2 * r, y + 2.86 * r, .4 * r, .34 * r, C.lanyard, 2, { ...g, fine: 1 });
  }
  if (who === 'maya') {
    P([U(-.48, 1.18), U(.48, 1.18), U(0, 3.05)], C.top, g);
    R(x - .16 * r, y + 3 * r, .32 * r, 1.45 * r, C.top, 2, g);
    P([U(-.48, 1.14), U(-.02, 3.05), U(-.62, 2.1), U(-.5, 1.95), U(-.78, 1.6)], shade(C.blazer, .18), g);
    P([U(.48, 1.14), U(.02, 3.05), U(.62, 2.1), U(.5, 1.95), U(.78, 1.6)], shade(C.blazer, .18), g);
  }
  if (who === 'owen') {
    P([U(-.45, 1.14), U(.45, 1.14), U(0, 1.75)], shade(C.skin, -.08), g);
    P([U(-.48, 1.06), U(-.02, 1.75), U(-.6, 1.62)], '#d7e6fa', g);
    P([U(.48, 1.06), U(.02, 1.75), U(.6, 1.62)], '#d7e6fa', g);
    Ln([U(0, 1.75), U(0, 4.35)], shade(C.shirt, -.25), r * .05, g);
    for (const d of [2.15, 2.75, 3.35]) P(ell(x, y + d * r, r * .055, r * .055, 10), '#ffffff', { ...g, fine: 1 });
    R(x - sw * .82 * r, y + 4.22 * r, sw * 1.64 * r, .32 * r, C.belt, 4, g);
    R(x - .2 * r, y + 4.22 * r, .4 * r, .32 * r, '#c9b48a', 3, g);
  }
  // head
  const hs = T.head;
  const V = (dx, dy) => [x + dx * r * hs, y + dy * r * hs + (1 - hs) * r * .3];
  const hm = (pts, n) => smooth(pts.map(p => V(...p)), true, n);
  for (const s of [-1, 1]) P(ell(...V(s * .93, .04), r * .17 * hs, r * .25 * hs, 20), C.skin, g);
  const jaw = female ? .62 : who === 'owen' ? .82 : .72;
  P(hm([[0, -1.05], [.72, -.8], [.92, -.15], [.85, .42], [jaw * .72, .86], [0, 1.08], [-jaw * .72, .86], [-.85, .42], [-.92, -.15], [-.72, -.8]]), C.skin, { ...g, shade: 1, head: 1 });
  if (who === 'me') P(hm([[-.86, .22], [-.62, .45], [-.3, .5], [0, .44], [.3, .5], [.62, .45], [.86, .22], [.72, .8], [.35, 1.09], [0, 1.15], [-.35, 1.09], [-.72, .8]]), shade(C.hair, .14), { ...g, soft: .55 });
  if (who === 'alex') P(hm([[-.76, .45], [-.35, .58], [0, .52], [.35, .58], [.76, .45], [.52, .93], [0, 1.1], [-.52, .93]]), shade(C.hair, .1), { ...g, soft: .38 });

  // face
  const e = o.expr || 'calm', look = (o.look || 0), E = T.eye;
  const panic = e === 'panic';
  const ew = (panic ? .25 : .19) * E, eh = (panic ? .25 : e === 'side' || e === 'deadpan' ? .085 : e === 'happy' ? .11 : .135) * E;
  for (const s of [-1, 1]) {
    const ex = s * .37, ey = -.08;
    P(ell(...V(ex, ey), ew * r * hs, eh * r * hs, 24), '#fffdf8', { ...g, eye: 1 });
    P(ell(...V(ex + look * ew * .55, ey + (o.lookY || 0) * eh * .4), (panic ? .055 : .09) * r * hs * E, Math.min((panic ? .055 : .095) * E, eh) * r * hs, 16), '#1c120e', { ...g, fine: 1 });
    if (e === 'side' || e === 'deadpan') Ln([V(ex - ew - .03, ey - eh), V(ex + ew + .03, ey - eh)], '#2a1a14', r * .05 * hs, g);
    const by = ey - (panic ? .45 : e === 'announce' ? .4 : .27);
    const tilt = panic ? -s * .11 : e === 'side' ? (s * look > 0 ? .07 : -.03) : e === 'smile' || e === 'announce' ? -.02 : 0;
    Ln(smooth([V(ex - .23, by + (s < 0 ? -tilt : 0) + .02), V(ex, by - (e === 'deadpan' || e === 'side' ? 0 : .05)), V(ex + .23, by + (s > 0 ? -tilt : 0) + .02)], false), who === 'owen' ? '#57514d' : shade(C.hair, .04), r * (female ? .065 : .1) * hs, g);
  }
  Ln(smooth([V(.03, .02), V(.14, .34), V(-.05, .38)], false), shade(C.skin, -.32), r * .055 * hs, { ...g, fine: 1 });
  const lip = female ? '#a8423e' : '#7c332a';
  if (panic) { P(hm([[-.26, .64], [0, .56], [.26, .64], [.2, .84], [0, .9], [-.2, .84]]), '#3b0f0c', g); R(...V(-.17, .62), .34 * r * hs, .08 * r * hs, '#ffffff', 2, { ...g, fine: 1 }); }
  else if (e === 'announce') { P(hm([[-.4, .54], [0, .58], [.4, .54], [.24, .88], [0, .96], [-.24, .88]]), '#3b0f0c', g); R(...V(-.27, .57), .54 * r * hs, .1 * r * hs, '#ffffff', 2, { ...g, fine: 1 }); }
  else if (e === 'smile' || e === 'happy') { P(hm([[-.36, .58], [0, .64], [.36, .58], [.2, .8], [0, .84], [-.2, .8]]), '#ffffff', g); }
  else if (e === 'side') Ln([V(-.2, .68), V(.06, .68), V(.24, .63)], lip, r * .07 * hs, g);
  else Ln([V(-.2, .68), V(.2, .68)], lip, r * .07 * hs, g);
  if (who === 'me') Ln(smooth([V(-.3, .58), V(0, .49), V(.3, .58)], false), shade(C.hair, .1), r * .1 * hs, { ...g, fine: 1 });

  // hair
  if (who === 'me') P(hm([[-.98, .12], [-1.08, -.55], [-.9, -1.05], [-.5, -1.18], [-.25, -1.42], [.15, -1.28], [.5, -1.38], [.88, -1.08], [1.1, -.6], [.98, .12], [.82, -.4], [.6, -.62], [.3, -.52], [.02, -.72], [-.28, -.55], [-.58, -.7], [-.82, -.4]]), C.hair, { ...g, shade: 1 });
  if (who === 'alex') P(hm([[-.98, .05], [-1.14, -.52], [-.86, -.74], [-1.02, -1.04], [-.52, -1.06], [-.4, -1.4], [0, -1.18], [.34, -1.38], [.52, -1.1], [1.0, -1.04], [.9, -.76], [1.14, -.48], [.96, .05], [.82, -.42], [.56, -.5], [.42, -.34], [.14, -.6], [-.1, -.34], [-.36, -.62], [-.62, -.36], [-.8, -.48]], 4), C.hair, { ...g, shade: 1 });
  if (who === 'maya') P(hm([[-1.02, .55], [-1.1, -.45], [-.72, -1.08], [0, -1.27], [.72, -1.08], [1.1, -.45], [1.02, .55], [.86, -.1], [.62, -.55], [-.05, -.72], [-.28, -.92], [-.62, -.55], [-.86, -.1]]), C.hair, { ...g, shade: 1 });
  if (who === 'owen') {
    P(hm([[-.93, .02], [-1.02, -.6], [-.74, -1.08], [-.2, -1.28], [.5, -1.3], [.94, -.94], [1.02, -.45], [.93, .02], [.8, -.5], [.56, -.76], [.1, -.7], [-.4, -.82], [-.74, -.55], [-.82, -.2]]), C.hair, { ...g, shade: 1 });
    Ln(smooth([V(-.48, -1.14), V(-.4, -.92), V(-.5, -.78)], false), '#c9c4be', r * .06 * hs, { ...g, fine: 1 });
    for (const [a, b] of [[[-.3, -1.08], [.62, -1.06]], [[-.28, -.92], [.52, -.92]]]) Ln(smooth([V(...a), V(.2, a[1] - .1), V(...b)], false), '#b9b3ad', r * .05 * hs, { ...g, fine: 1 });
    for (const s of [-1, 1]) P(hm([[s * .88, -.4], [s * .93, .1], [s * .8, .02], [s * .8, -.42]]), '#bdb8b3', g);
  }
  if (who === 'me' || who === 'maya') {                                                                 // glasses
    const gc = C.glasses, gw = who === 'me' ? .055 : .09;
    for (const s of [-1, 1]) {
      const ring = who === 'me' ? rrect(...V(s * .37 - .29, -.32), .58 * r * hs, .48 * r * hs, .15 * r) : ell(...V(s * .37, -.07), .31 * r * hs, .27 * r * hs, 32);
      Ln([...ring, ring[0]], gc, r * gw * hs, { ...g, glass: 1 });
      if (who === 'maya') for (let k = 0; k < 7; k++) P(ell(ring[k * 4][0], ring[k * 4][1], r * .03, r * .03, 8), '#c48a3c', { ...g, fine: 1 });
    }
    Ln([V(-.09, -.16), V(.09, -.16)], gc, r * gw * hs, g);
    for (const s of [-1, 1]) Ln([V(s * .65, -.16), V(s * .93, -.08)], gc, r * gw * hs, g);
  }
  if (panic) for (const [dx, dy, k] of [[1.18, -.55, 1], [-1.16, -.15, .75]]) P(smooth([V(dx, dy - .32 * k), V(dx + .14 * k, dy), V(dx, dy + .14 * k), V(dx - .14 * k, dy)], true), '#7fd0ff', g);
}
// arms are separate so they can sit above desks: h = hand position, e = elbow (head radii), side -1/1
function arm(who, x, y, r, side, e, h, o = {}) {
  const C = SPEC_CAST[who].colors, g = { who };
  const sw = who === 'maya' ? 1.2 : who === 'owen' ? 1.5 : 1.38;
  const col = { me: C.polo, alex: C.hoodie, maya: C.blazer, owen: C.shirt }[who];
  const s = [x + side * sw * r * .92, y + 1.78 * r], el = [x + e[0] * r, y + e[1] * r], ha = [x + h[0] * r, y + h[1] * r];
  P(limb(s, el, .42 * r, .34 * r), shade(col, -.06), { ...g, shade: 1 });
  if (who === 'me') { const m = [s[0] + (el[0] - s[0]) * .72, s[1] + (el[1] - s[1]) * .72]; P(limb(m, el, .29 * r, .28 * r), C.skin, g); P(limb(el, ha, .28 * r, .18 * r), C.skin, g); }
  else if (who === 'owen') { P(limb(el, ha, .27 * r, .18 * r), C.skin, g); P(limb([el[0] - (ha[0] - el[0]) * .06, el[1] - (ha[1] - el[1]) * .06], [el[0] + (ha[0] - el[0]) * .14, el[1] + (ha[1] - el[1]) * .14], .39 * r, .37 * r), '#d7e6fa', g); }
  else P(limb(el, ha, .34 * r, .23 * r), col, { ...g, shade: 1 });
  P(ell(ha[0], ha[1], .25 * r, .25 * r, 20), C.skin, g);
  if (o.point) P(limb(ha, [ha[0] + o.point[0] * r, ha[1] + o.point[1] * r], .11 * r, .09 * r), C.skin, g);
  if (o.mug) { const m = SPEC_CAST.alex.colors.mug; Ln(ell(ha[0] + .46 * r, ha[1] - .12 * r, .22 * r, .26 * r, 20, -1.4, 1.4), m, .12 * r, g); R(ha[0] - .36 * r, ha[1] - .62 * r, .74 * r, .86 * r, m, .14 * r, { ...g, shade: 1 }); P(ell(ha[0] + .01 * r, ha[1] - .6 * r, .34 * r, .09 * r, 20), '#5a3620', g); for (let k = 0; k < 3; k++) P(limb([ha[0] - .3 * r + k * .24 * r, ha[1] - .06 * r], [ha[0] - .18 * r + k * .24 * r, ha[1] + .02 * r], .11 * r, .1 * r), C.skin, g); }
}

// ---------------------------------------------------------------- set
function office(o = {}) {
  R(-10, -10, 560, 980, '#cfd6dc', 0, { bg: 1 });
  R(-10, -10, 560, 132, '#aeb6bd', 0, { bg: 1 });
  for (const x of [40, 330]) R(x, 40, 170, 30, '#fdfbe8', 6, { bg: 1, light: 1 });
  R(30, 170, 215, 250, '#9fc3dc', 6, { bg: 1 });
  for (const [x, w, h] of [[45, 34, 90], [84, 44, 140], [134, 30, 70], [170, 58, 115]]) R(x, 420 - h, w, h, '#7d9cb8', 2, { bg: 1, fine: 1 });
  R(132, 170, 10, 250, '#e8edf0', 0, { bg: 1 });
  R(300, 170, 210, 250, '#dfe5e4', 6, { bg: 1 });
  R(315, 190, 180, 130, '#fbfdfc', 4, { bg: 1 });
  for (const [x, y, w, c] of [[330, 214, 90, '#3f7fc4'], [330, 240, 130, '#55606a'], [330, 266, 70, '#d2574a']]) R(x, y, w, 8, c, 3, { bg: 1, fine: 1 });
  R(262, -10, 26, 700, '#b9bfc0', 0, { bg: 1 });
  R(-10, 640, 560, 330, '#8d8f93', 0, { bg: 1 });
}
function desk(y) {
  R(-20, y, 580, 40, '#b98453', 8, { shade: 1, prop: 1 });
  R(-20, y + 38, 580, 980 - y, '#8d5f3a', 2, { prop: 1 });
  R(-20, y + 38, 580, 12, '#6f4729', 0, { prop: 1 });
}
function monitor(x, y, w, h) {
  R(x + w * .42, y + h, w * .16, h * .24, '#41454c', 2, { prop: 1 });
  R(x + w * .26, y + h * 1.2, w * .48, h * .07, '#41454c', 6, { prop: 1 });
  R(x, y, w, h, '#23262c', 10, { prop: 1 });
  R(x + 10, y + 10, w - 20, h - 20, '#f1f7f2', 4, { prop: 1, screen: 1 });
  R(x + 10, y + 10, w - 20, h * .11, '#2c7a4b', 2, { prop: 1 });
  for (let i = 0; i < 6; i++) {
    const yy = y + h * .2 + i * h * .12;
    P(ell(x + 30, yy + 7, 11, 11, 18), '#23b35a', { prop: 1 });
    Ln([[x + 24, yy + 7], [x + 29, yy + 12], [x + 37, yy + 2]], '#ffffff', 3.5, { prop: 1 });
    R(x + 48, yy + 3, (w - 80) * (.55 + (i * 37 % 40) / 100), 8, '#93a59a', 3, { prop: 1, fine: 1 });
  }
}
function laptop(x, y, w, closing) {           // seen from behind the lid; base on desk at y
  R(x - w * .58, y - 8, w * 1.16, 20, '#9aa0a8', 8, { prop: 1 });
  const h = closing ? w * .22 : w * .52;
  P([[x - w * .5, y - 8 - h], [x + w * .5, y - 8 - h], [x + w * .54, y - 8], [x - w * .54, y - 8]], '#c3c8cf', { prop: 1, shade: 1 });
  P(ell(x, y - 8 - h * .5, w * .045, closing ? w * .025 : w * .045, 18), '#eef1f4', { prop: 1 });
}
function chair(x, y, r) { R(x - 1.75 * r, y + 1.5 * r, 3.5 * r, 4 * r, '#3b4049', r * .6, { prop: 1 }); }

function buildFrame(n) {
  S = [];
  office();
  if (n === 1) {
    person('owen', 145, 262, 56, { expr: 'announce', legs: 4.2, look: .3 });
    chair(340, 445, 50); chair(465, 470, 48);
    person('alex', 466, 470, 48, { expr: 'calm', look: -1 });
    person('me', 332, 438, 52, { expr: 'calm', look: -1 });
    desk(690);
    laptop(332, 700, 130);
    arm('owen', 145, 262, 56, -1, [-2.2, 3.2], [-.25, 2.35]);
    arm('owen', 145, 262, 56, 1, [2.2, 3.2], [.25, 2.35]);
    for (const [a, b] of [[[108, 352], [86, 330]], [[145, 345], [145, 316]], [[182, 352], [204, 330]]]) Ln([a, b], '#ffb020', 7, { fx: 1 });
    arm('me', 332, 438, 52, -1, [-1.8, 3.6], [-.7, 4.6]); arm('me', 332, 438, 52, 1, [1.8, 3.6], [.7, 4.6]);
    arm('alex', 466, 470, 48, -1, [-1.9, 3.4], [-1, 2.9], { mug: 1 });
  }
  if (n === 2) {
    chair(155, 345, 82); chair(390, 325, 84);
    person('alex', 150, 340, 86, { expr: 'side', look: 1 });
    person('me', 392, 322, 88, { expr: 'side', look: -1 });
    desk(735);
    arm('alex', 150, 340, 86, -1, [-1.55, 3.6], [-.1, 3.0], { mug: 1 });
    arm('me', 392, 322, 88, 1, [1.4, 3.8], [.5, 4.7]);
  }
  if (n === 3) {
    chair(292, 360, 60);
    person('alex', 292, 355, 62, { expr: 'calm', look: .15 });
    person('owen', 430, 268, 68, { expr: 'smile', look: -.8, lookY: .8 });
    desk(700);
    monitor(14, 405, 200, 230);
    arm('alex', 292, 355, 62, -1, [-2.3, 3.0], [-2.1, 1.9], { point: [-.7, -.18] });
    arm('alex', 292, 355, 62, 1, [1.6, 3.9], [.7, 4.9]);
    arm('owen', 430, 268, 68, 1, [1.2, 4.3], [.35, 6.15]);
    laptop(240, 715, 120);
  }
  if (n === 4) {
    person('owen', 270, 398, 165, { expr: 'panic', look: 0 });
    for (let i = 0; i < 5; i++) { Ln([[30 + i * 5, 190 + i * 45], [68 + i * 3, 205 + i * 42]], '#4a5568', 6, { fx: 1 }); Ln([[510 - i * 5, 190 + i * 45], [472 - i * 3, 205 + i * 42]], '#4a5568', 6, { fx: 1 }); }
  }
  if (n === 5) {
    person('maya', 272, 238, 60, { expr: 'calm', look: -.2, lookY: .6, legs: 3 });
    chair(130, 430, 60); chair(420, 425, 60);
    person('me', 132, 422, 64, { expr: 'side', look: .7 });
    person('owen', 420, 418, 64, { expr: 'panic', look: -.9, lookY: -1 });
    desk(715);
    arm('maya', 272, 238, 60, -1, [-1.4, 3.3], [-.35, 3.9]); arm('maya', 272, 238, 60, 1, [1.4, 3.3], [.35, 3.9]);
    laptop(132, 725, 190);
    arm('me', 132, 422, 64, -1, [-1.75, 3.9], [-1.25, 4.6]); arm('me', 132, 422, 64, 1, [1.75, 3.9], [1.25, 4.6]);
  }
  if (n === 6) {
    person('maya', 405, 250, 54, { expr: 'calm', look: 0, legs: 3 });
    chair(240, 405, 80);
    person('me', 240, 395, 84, { expr: 'deadpan', look: 0 });
    desk(760);
    arm('maya', 405, 250, 54, -1, [-1.4, 3.3], [-.35, 3.9]); arm('maya', 405, 250, 54, 1, [1.4, 3.3], [.35, 3.9]);
    laptop(240, 772, 300, true);
    arm('me', 240, 395, 84, -1, [-2, 3.2], [-.8, 3.55]); arm('me', 240, 395, 84, 1, [2, 3.2], [.8, 3.55]);
  }
  return S;
}
