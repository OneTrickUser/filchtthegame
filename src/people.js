// Menschliche Figuren im Stil der frühen 2000er-PC-Spiele:
// realistischere Proportionen, lange Umhänge mit Faltenwurf und farbigem Futter,
// aufgemalte Gesichter (Texturen werden im Code gemalt).
import * as THREE from 'three';
import { rng } from './textures.js';
import { instantiate } from './rig.js';

const std = (o) => new THREE.MeshStandardMaterial({ roughness: 0.85, ...o });

function mesh(geo, mat, x = 0, y = 0, z = 0, parent) {
  const me = new THREE.Mesh(geo, mat);
  me.position.set(x, y, z);
  me.castShadow = true; me.receiveShadow = true;
  if (parent) parent.add(me);
  return me;
}
function canvas(w, h) { const c = document.createElement('canvas'); c.width = w; c.height = h; return c; }
function tex(c) { const t = new THREE.CanvasTexture(c); t.colorSpace = THREE.SRGBColorSpace; t.anisotropy = 4; return t; }
function noise(ctx, w, h, amt, rand) {
  const d = ctx.getImageData(0, 0, w, h), a = d.data;
  for (let i = 0; i < a.length; i += 4) { const n = (rand() - 0.5) * amt; a[i] += n; a[i + 1] += n; a[i + 2] += n; }
  ctx.putImageData(d, 0, 0);
}
function col(hex, f) {
  const c = new THREE.Color(hex);
  return `rgb(${Math.min(255, c.r * 255 * f) | 0},${Math.min(255, c.g * 255 * f) | 0},${Math.min(255, c.b * 255 * f) | 0})`;
}

// ---------- Stoff mit Faltenwurf ----------
// Die Vorderseite liegt bei u = 0.5 (Canvas-Mitte), unten = Saum.
function clothTexture(base, o = {}) {
  const W = 512, H = 512, rand = rng(o.seed || 7);
  const c = canvas(W, H), ctx = c.getContext('2d');
  ctx.fillStyle = base; ctx.fillRect(0, 0, W, H);
  const ph = [rand() * 6, rand() * 6, rand() * 6];
  for (let x = 0; x < W; x++) {
    const u = x / W * Math.PI * 2;
    const f = Math.sin(u * 7 + ph[0]) * 0.5 + Math.sin(u * 13 + ph[1]) * 0.3 + Math.sin(u * 23 + ph[2]) * 0.2;
    const g = ctx.createLinearGradient(0, 0, 0, H);
    const strength = o.folds ?? 1;
    const top = f * 0.08 * strength, bottom = f * 0.32 * strength;
    const css = (k) => (k >= 0 ? `rgba(255,240,220,${k})` : `rgba(0,0,0,${-k * 1.3})`);
    g.addColorStop(0, css(top)); g.addColorStop(1, css(bottom));
    ctx.fillStyle = g; ctx.fillRect(x, 0, 1, H);
  }
  // diagonale Knitterfalten
  for (let i = 0; i < 40; i++) {
    ctx.strokeStyle = `rgba(0,0,0,${0.05 + rand() * 0.08})`;
    ctx.lineWidth = 1 + rand() * 3;
    const x = rand() * W, y = rand() * H;
    ctx.beginPath(); ctx.moveTo(x, y); ctx.quadraticCurveTo(x + (rand() - 0.5) * 30, y + 20, x + (rand() - 0.5) * 20, y + 40 + rand() * 40); ctx.stroke();
  }
  // Abnutzung unten
  const dirt = ctx.createLinearGradient(0, H * 0.75, 0, H);
  dirt.addColorStop(0, 'rgba(40,30,20,0)'); dirt.addColorStop(1, `rgba(40,30,20,${o.dirt ?? 0.25})`);
  ctx.fillStyle = dirt; ctx.fillRect(0, H * 0.75, W, H * 0.25);
  if (o.trim) { ctx.fillStyle = o.trim; ctx.fillRect(0, H - 14, W, 14); ctx.fillStyle = 'rgba(0,0,0,.3)'; ctx.fillRect(0, H - 16, W, 2); }
  if (o.front) o.front(ctx, W, H, rand);
  // Naht hinten
  ctx.fillStyle = 'rgba(0,0,0,.25)'; ctx.fillRect(0, 0, 2, H); ctx.fillRect(W - 2, 0, 2, H);
  noise(ctx, W, H, 14, rand);
  return tex(c);
}

// ---------- Gesicht ----------
// Kugel-UV: Gesichtsmitte bei u = 0.25 → Canvas x = W/4.
function faceTexture(o) {
  const W = 512, H = 256, rand = rng(o.seed || 3);
  const c = canvas(W, H), ctx = c.getContext('2d');
  ctx.fillStyle = o.skin; ctx.fillRect(0, 0, W, H);
  const cx = W / 4;
  // weiche Schattierung (Wangen, Schläfen)
  const sh = ctx.createRadialGradient(cx, 140, 20, cx, 140, 140);
  sh.addColorStop(0, 'rgba(255,230,210,0.18)'); sh.addColorStop(1, 'rgba(80,40,20,0.28)');
  ctx.fillStyle = sh; ctx.fillRect(0, 0, W, H);
  for (const dx of [-38, 38]) {
    const b = ctx.createRadialGradient(cx + dx, 160, 2, cx + dx, 160, 26);
    b.addColorStop(0, o.blush || 'rgba(210,110,100,0.35)'); b.addColorStop(1, 'rgba(210,110,100,0)');
    ctx.fillStyle = b; ctx.fillRect(cx + dx - 30, 130, 60, 60);
  }
  // Nasenschatten
  ctx.fillStyle = 'rgba(90,50,30,0.22)';
  ctx.beginPath(); ctx.ellipse(cx - 7, 140, 4, 20, 0.1, 0, 7); ctx.fill();
  ctx.beginPath(); ctx.ellipse(cx, 160, 10, 4, 0, 0, 7); ctx.fill();
  // Augen
  const ey = o.eyeY || 122, ex = o.eyeDX || 25;
  for (const s of [-1, 1]) {
    const x = cx + s * ex;
    if (o.bags) { // Tränensäcke
      ctx.strokeStyle = 'rgba(90,50,60,0.45)'; ctx.lineWidth = 3;
      ctx.beginPath(); ctx.arc(x, ey + 4, 15, 0.2 * Math.PI, 0.8 * Math.PI); ctx.stroke();
      ctx.beginPath(); ctx.arc(x, ey + 8, 15, 0.25 * Math.PI, 0.75 * Math.PI); ctx.stroke();
    }
    ctx.fillStyle = '#f5f0e6';
    ctx.beginPath(); ctx.ellipse(x, ey, o.eyeW || 12, o.eyeH || 7, 0, 0, 7); ctx.fill();
    ctx.fillStyle = o.iris || '#4a6a9a';
    ctx.beginPath(); ctx.arc(x + s * -1, ey + 0.5, o.irisR || 5.5, 0, 7); ctx.fill();
    ctx.fillStyle = '#111';
    ctx.beginPath(); ctx.arc(x + s * -1, ey + 0.5, (o.irisR || 5.5) * 0.45, 0, 7); ctx.fill();
    ctx.fillStyle = '#fff'; ctx.fillRect(x + 1, ey - 3, 2, 2);
    // Lid
    ctx.strokeStyle = 'rgba(40,20,10,0.9)'; ctx.lineWidth = 2.5;
    ctx.beginPath(); ctx.ellipse(x, ey, (o.eyeW || 12) + 1, (o.eyeH || 7) + 1, 0, Math.PI * 1.05, Math.PI * 1.95); ctx.stroke();
    // Brauen
    ctx.strokeStyle = o.brow || '#5a3a20'; ctx.lineWidth = o.browW || 4; ctx.lineCap = 'round';
    ctx.beginPath();
    const by = ey - (o.browUp || 15);
    const ang = (o.browAngle || 0) * s;
    ctx.moveTo(x - s * 13, by + ang * 6); ctx.quadraticCurveTo(x, by - 4, x + s * 13, by - ang * 6); ctx.stroke();
  }
  // Mund
  const my = o.mouthY || 182;
  ctx.strokeStyle = o.lip || '#8a3a34'; ctx.lineWidth = 3;
  ctx.beginPath();
  const curve = o.smile ?? 0;
  ctx.moveTo(cx - 14, my + curve * -4); ctx.quadraticCurveTo(cx, my + curve * 6, cx + 14, my + curve * -4 + (o.smirk || 0)); ctx.stroke();
  ctx.strokeStyle = 'rgba(120,50,40,0.35)'; ctx.lineWidth = 4;
  ctx.beginPath(); ctx.moveTo(cx - 8, my + 6); ctx.quadraticCurveTo(cx, my + 9, cx + 8, my + 6); ctx.stroke();
  if (o.wrinkles) {
    ctx.strokeStyle = 'rgba(80,50,30,0.35)'; ctx.lineWidth = 1.5;
    for (let i = 0; i < 4; i++) { ctx.beginPath(); ctx.moveTo(cx - 30, 78 + i * 7); ctx.quadraticCurveTo(cx, 74 + i * 7 + (rand() - .5) * 4, cx + 30, 78 + i * 7); ctx.stroke(); }
    for (const s of [-1, 1]) { ctx.beginPath(); ctx.moveTo(cx + s * 14, 156); ctx.quadraticCurveTo(cx + s * 24, 176, cx + s * 20, 196); ctx.stroke(); }
  }
  if (o.stubble) {
    for (let i = 0; i < 900; i++) {
      const a = rand() * Math.PI, r = 30 + rand() * 30;
      const x = cx + Math.cos(a) * r * 1.2 * (rand() < 0.5 ? -1 : 1) * 0.8, y = 168 + Math.sin(a) * r * 0.9;
      ctx.fillStyle = 'rgba(70,60,50,0.35)'; ctx.fillRect(x, y, 1.5, 1.5);
    }
  }
  if (o.freckles) {
    for (let i = 0; i < 40; i++) { ctx.fillStyle = 'rgba(160,80,40,0.5)'; ctx.beginPath(); ctx.arc(cx + (rand() - 0.5) * 70, 140 + rand() * 22, 1.3, 0, 7); ctx.fill(); }
  }
  if (o.hairline) { // Haaransatz oben + hinten
    ctx.fillStyle = o.hairline;
    ctx.beginPath(); ctx.moveTo(0, 0); ctx.lineTo(W, 0);
    ctx.lineTo(W, H * 0.62);
    ctx.lineTo(cx + W * 0.2, H * 0.55);
    for (let x = cx + 60; x > cx - 60; x -= 10) ctx.lineTo(x, 70 + Math.sin(x) * 6 + rand() * 8);
    ctx.lineTo(cx - W * 0.2, H * 0.55); ctx.lineTo(0, H * 0.62); ctx.closePath(); ctx.fill();
    ctx.fillStyle = o.hairline; ctx.fillRect(cx + W * 0.2, 0, W, H * 0.7);
  }
  noise(ctx, W, H, 10, rand);
  return tex(c);
}

// ---------- Haarsträhnen (mit Alpha) ----------
function hairTexture(color, o = {}) {
  const W = 256, H = 256, rand = rng(o.seed || 9);
  const c = canvas(W, H), ctx = c.getContext('2d');
  if (!o.alpha) { ctx.fillStyle = col(color, 0.95); ctx.fillRect(0, 0, W, H); }
  for (let i = 0; i < (o.strands || 380); i++) {
    const x = rand() * W;
    const len = o.alpha ? H * (0.55 + rand() * 0.45) : H;
    ctx.strokeStyle = col(color, 0.8 + rand() * 0.55);
    ctx.lineWidth = 1 + rand() * 2.5;
    ctx.beginPath(); ctx.moveTo(x, 0);
    ctx.bezierCurveTo(x + (rand() - .5) * 10, len * 0.3, x + (rand() - .5) * 14, len * 0.7, x + (rand() - .5) * 18, len);
    ctx.stroke();
  }
  return tex(c);
}

function leg(parent, x, hipY, len, r, mat, shoeMat) {
  const piv = new THREE.Group();
  piv.position.set(x, hipY, 0);
  mesh(new THREE.CylinderGeometry(r, r * 0.85, len, 10), mat, 0, -len / 2, 0, piv);
  const shoe = mesh(new THREE.SphereGeometry(r * 1.25, 10, 8), shoeMat, 0, -len + r * 0.45, r * 0.9, piv);
  shoe.scale.set(1, 0.6, 2.0);
  parent.add(piv);
  return piv;
}

function sleeveArm(parent, x, y, len, r, clothMat, liningMat, skinMat) {
  const piv = new THREE.Group();
  piv.position.set(x, y, 0);
  const pts = [[r * 1.9, -len], [r * 1.5, -len * 0.7], [r * 1.15, -len * 0.3], [r * 1.0, 0]].map(([a, b]) => new THREE.Vector2(a, b));
  const sl = mesh(new THREE.LatheGeometry(pts, 12), clothMat, 0, 0, 0, piv);
  sl.material = clothMat;
  const inner = mesh(new THREE.LatheGeometry(pts, 12), liningMat, 0, 0, 0, piv);
  inner.scale.set(0.96, 1, 0.96);
  mesh(new THREE.SphereGeometry(r * 1.3, 12, 10), clothMat, -Math.sign(x) * r * 0.4, -0.02, 0, piv).scale.set(1.2, 0.9, 0.9);
  const hand = mesh(new THREE.SphereGeometry(r * 0.75, 10, 8), skinMat, 0, -len - r * 0.25, 0.01, piv);
  hand.scale.set(0.85, 1.25, 0.7);
  const thumb = mesh(new THREE.SphereGeometry(r * 0.28, 6, 5), skinMat, r * 0.45, -len - r * 0.05, r * 0.3, piv);
  thumb.scale.set(1, 1.6, 1);
  piv.userData.hand = hand;
  parent.add(piv);
  return piv;
}

function latheMesh(points, mat, seg = 20) {
  const g = new THREE.LatheGeometry(points.map(([r, y]) => new THREE.Vector2(r, y)), seg, Math.PI, Math.PI * 2);
  return mesh(g, mat);
}

// Umhang/Mantel unterhalb der Taille mit Futter + Schwing-Animation
function robeSkirt(parent, points, outerTex, liningColor, seg = 40, depth = 0.8) {
  const outer = latheMesh(points, std({ map: outerTex, roughness: 0.95 }), seg);
  const inner = latheMesh(points, std({ color: liningColor, roughness: 0.9, side: THREE.BackSide }), seg);
  // echte Falten in der Silhouette + flacher (Menschen sind breiter als tief)
  const top = points[points.length - 1][1], bot = points[0][1];
  for (const [me, f] of [[outer, 1], [inner, 0.975]]) {
    const pa = me.geometry.attributes.position;
    for (let i = 0; i < pa.count; i++) {
      const x = pa.getX(i), y = pa.getY(i), z = pa.getZ(i);
      const k = Math.max(0, Math.min(1, (top - y) / (top - bot)));
      const a = Math.atan2(x, z);
      const fold = 1 + (Math.sin(a * 9) * 0.035 + Math.sin(a * 5 + 1.3) * 0.02) * k;
      pa.setXYZ(i, x * fold * f, y, z * fold * f * depth);
    }
    me.geometry.computeVertexNormals();
  }
  parent.add(outer, inner);
  const base = outer.geometry.attributes.position.array.slice();
  return { outer, inner, base, top: points[points.length - 1][1], bottom: points[0][1] };
}

export function swayRobe(r, speed, t, lean = 1) {
  if (!r) return;
  const span = r.top - r.bottom;
  for (const me of [r.outer, r.inner]) {
    const p = me.geometry.attributes.position;
    const a = p.array, b = r.base;
    for (let i = 0; i < a.length; i += 3) {
      const y = b[i + 1];
      const k = Math.pow(Math.max(0, Math.min(1, (r.top - y) / span)), 1.6); // 0 oben, 1 am Saum
      const ang = Math.atan2(b[i], b[i + 2]);
      a[i] = b[i] + Math.sin(t * 3.1 + ang * 2) * 0.012 * k * (0.4 + speed * 0.4);
      a[i + 2] = b[i + 2] - speed * 0.045 * k * lean + Math.sin(t * 2.3 + ang * 3) * 0.01 * k;
      a[i + 1] = y + Math.abs(Math.sin(t * 4.2 + ang)) * 0.006 * k * speed;
    }
    p.needsUpdate = true;
  }
}

// ================= Filch =================
export function makeFilchOld() {
  const root = new THREE.Group();
  const coatTex = clothTexture('#4a3524', { seed: 21, dirt: 0.4 });
  const coatTopTex = clothTexture('#4a3524', {
    seed: 22, folds: 0.6, dirt: 0,
    front: (ctx, W, H) => {
      // offener Mantel: Weste + Hemd in der Mitte
      ctx.fillStyle = '#6e5a3a'; ctx.beginPath(); ctx.moveTo(W / 2 - 38, H); ctx.lineTo(W / 2 - 26, 40); ctx.lineTo(W / 2 + 26, 40); ctx.lineTo(W / 2 + 38, H); ctx.fill();
      ctx.fillStyle = '#cdbf9e'; ctx.beginPath(); ctx.moveTo(W / 2 - 18, 0); ctx.lineTo(W / 2, 90); ctx.lineTo(W / 2 + 18, 0); ctx.fill();
      ctx.fillStyle = '#3a2a1c'; ctx.beginPath(); ctx.moveTo(W / 2 - 8, 10); ctx.lineTo(W / 2, 60); ctx.lineTo(W / 2 + 8, 10); ctx.fill();
      ctx.fillStyle = '#b89a50';
      for (let i = 0; i < 5; i++) { ctx.beginPath(); ctx.arc(W / 2, 140 + i * 70, 5, 0, 7); ctx.fill(); }
      ctx.strokeStyle = 'rgba(0,0,0,.45)'; ctx.lineWidth = 4;
      ctx.beginPath(); ctx.moveTo(W / 2 - 38, H); ctx.lineTo(W / 2 - 26, 40); ctx.moveTo(W / 2 + 38, H); ctx.lineTo(W / 2 + 26, 40); ctx.stroke();
      // Revers
      ctx.fillStyle = '#3e2c1e';
      ctx.beginPath(); ctx.moveTo(W / 2 - 26, 40); ctx.lineTo(W / 2 - 60, 0); ctx.lineTo(W / 2 - 18, 0); ctx.fill();
      ctx.beginPath(); ctx.moveTo(W / 2 + 26, 40); ctx.lineTo(W / 2 + 60, 0); ctx.lineTo(W / 2 + 18, 0); ctx.fill();
    },
  });
  const coat = std({ map: coatTex, roughness: 0.95 });
  const coatTop = std({ map: coatTopTex, roughness: 0.95 });
  const lining = 0x2e2218;
  const skinCol = '#dcb9a0';
  const skin = std({ color: skinCol, roughness: 0.75 });
  const trousers = std({ color: 0x2f2822 });
  const shoe = std({ color: 0x1b1410, roughness: 0.45 });
  const hipY = 0.82;

  const legL = leg(root, -0.1, hipY, 0.8, 0.065, trousers, shoe);
  const legR = leg(root, 0.1, hipY, 0.8, 0.065, trousers, shoe);

  const body = new THREE.Group(); body.position.y = hipY; root.add(body);
  // Mantelschoß bis über die Knöchel
  const robe = robeSkirt(body, [[0.36, -0.7], [0.33, -0.5], [0.29, -0.25], [0.25, 0.0], [0.23, 0.1]], coatTex, lining);

  const torso = new THREE.Group(); torso.rotation.x = 0.32; body.add(torso);
  const tl = latheMesh([[0.23, -0.02], [0.25, 0.15], [0.27, 0.32], [0.27, 0.44], [0.22, 0.54], [0.12, 0.6], [0.06, 0.62]], coatTop, 28);
  tl.scale.z = 0.78; torso.add(tl);
  // Buckel + hochgezogene Schultern
  mesh(new THREE.SphereGeometry(0.21, 14, 10), coat, 0, 0.44, -0.07, torso).scale.set(1.15, 0.75, 0.85);
  // Kragen
  const collar = mesh(new THREE.TorusGeometry(0.1, 0.035, 8, 16), coat, 0, 0.6, -0.01, torso);
  collar.rotation.x = Math.PI / 2 + 0.3;

  // Kopf
  const head = new THREE.Group(); head.position.set(0, 0.7, 0.12); head.rotation.x = -0.3; head.scale.setScalar(1.15); torso.add(head);
  mesh(new THREE.CylinderGeometry(0.05, 0.065, 0.13, 10), skin, 0, -0.04, -0.02, head);
  const faceMat = std({
    roughness: 0.7,
    map: faceTexture({
      skin: skinCol, seed: 31, iris: '#8a7a3a', eyeW: 14, eyeH: 10, irisR: 4, eyeDX: 26, bags: true, wrinkles: true, stubble: true,
      brow: '#7a746a', browW: 4, browAngle: 0.9, smile: -1, lip: '#7a4a40', blush: 'rgba(200,120,110,0.25)',
    }),
  });
  const skull = mesh(new THREE.SphereGeometry(0.125, 28, 20), faceMat, 0, 0.12, 0, head);
  skull.scale.set(0.92, 1.12, 1.0);
  mesh(new THREE.SphereGeometry(0.06, 12, 8), skin, 0, 0.03, 0.05, head).scale.set(1.25, 0.8, 0.9);
  // Hakennase
  const nose = mesh(new THREE.ConeGeometry(0.024, 0.075, 8), std({ color: 0xd0a888, roughness: 0.7 }), 0, 0.1, 0.13, head);
  nose.rotation.x = Math.PI / 2 + 0.35;
  mesh(new THREE.SphereGeometry(0.018, 8, 6), std({ color: 0xc89c80 }), 0, 0.085, 0.145, head);
  // Ohren
  for (const s of [-1, 1]) mesh(new THREE.SphereGeometry(0.03, 8, 6), skin, s * 0.115, 0.12, -0.005, head).scale.set(0.45, 1.1, 0.8);
  // Lange, strähnige graue Haare (Schale ohne Vorderseite) + lichter Scheitel
  const hairCol = '#aaa69c';
  const hairMat = std({ map: hairTexture(hairCol, { alpha: true, seed: 5, strands: 520 }), transparent: true, alphaTest: 0.35, side: THREE.DoubleSide, roughness: 0.9, emissive: 0x2a2824 });
  const hg = new THREE.LatheGeometry([[0.0, 0.265], [0.07, 0.25], [0.12, 0.21], [0.137, 0.14], [0.14, 0.06], [0.15, -0.04], [0.17, -0.14], [0.19, -0.22]].map(([a, b]) => new THREE.Vector2(a, b)), 22, 0.95, Math.PI * 2 - 1.9);
  const hairM = mesh(hg, hairMat, 0, 0, -0.005, head);
  hairM.castShadow = true;
  const capMat = std({ map: hairTexture(hairCol, { seed: 6 }), roughness: 0.9 });
  const cap = mesh(new THREE.SphereGeometry(0.129, 20, 12, 0, Math.PI * 2, 0, Math.PI * 0.42), capMat, 0, 0.12, -0.008, head);
  cap.scale.set(0.95, 1.12, 1.03);
  cap.rotation.x = -0.35;

  // Arme in weiten Mantelärmeln
  const armL = sleeveArm(torso, -0.28, 0.5, 0.56, 0.055, coat, std({ color: lining, side: THREE.BackSide }), skin);
  const armR = sleeveArm(torso, 0.28, 0.5, 0.56, 0.055, coat, std({ color: lining, side: THREE.BackSide }), skin);
  armL.rotation.z = -0.1; armR.rotation.z = 0.1;

  // Laterne
  const lantern = new THREE.Group();
  const brass = std({ color: 0x8a6a2a, metalness: 0.7, roughness: 0.4 });
  mesh(new THREE.TorusGeometry(0.03, 0.005, 4, 10), brass, 0, -0.03, 0, lantern);
  mesh(new THREE.ConeGeometry(0.075, 0.07, 6), brass, 0, -0.1, 0, lantern);
  const glass = new THREE.Mesh(new THREE.CylinderGeometry(0.058, 0.058, 0.14, 6), new THREE.MeshStandardMaterial({ color: 0xffd27a, emissive: 0xffa030, emissiveIntensity: 1.4, transparent: true, opacity: 0.85 }));
  glass.position.y = -0.21; lantern.add(glass);
  for (let i = 0; i < 6; i++) { const a = i / 6 * Math.PI * 2; mesh(new THREE.BoxGeometry(0.008, 0.14, 0.008), brass, Math.sin(a) * 0.058, -0.21, Math.cos(a) * 0.058, lantern); }
  mesh(new THREE.CylinderGeometry(0.075, 0.075, 0.02, 6), brass, 0, -0.29, 0, lantern);
  lantern.position.y = -0.62;
  armR.add(lantern);
  const lanternLight = new THREE.PointLight(0xffb050, 0, 8, 1.8);
  lanternLight.position.y = -0.2;
  lantern.add(lanternLight);

  root.userData = { kind: 'filch', legL, legR, armL, armR, body, torso, head, robe, phase: 0, lantern, lanternLight, stride: 5.0, limp: true };
  return root;
}

// ================= Schüler (Hogwarts-Umhang) =================
export function makeStudentOld(o = {}) {
  const root = new THREE.Group();
  const house1 = o.house1 || '#8a1414', house2 = o.house2 || '#d4a640';
  const hairCol = o.hair || '#c4521c';
  const skinCol = o.skin || '#efc9a6';
  const robeTex = clothTexture('#16161b', { seed: o.seed || 41, trim: house1, dirt: 0.1 });
  const robeTopTex = clothTexture('#16161b', {
    seed: (o.seed || 41) + 1, folds: 0.5, dirt: 0,
    front: (ctx, W, H) => {
      // Hemd + Krawatte im V-Ausschnitt
      // offener Umhang → Pullover sichtbar
      const sw = o.sweater || '#7a1c1c';
      ctx.fillStyle = sw; ctx.beginPath(); ctx.moveTo(W / 2 - 50, 0); ctx.lineTo(W / 2 - 38, H); ctx.lineTo(W / 2 + 38, H); ctx.lineTo(W / 2 + 50, 0); ctx.fill();
      for (let y = 0; y < H; y += 6) { ctx.fillStyle = 'rgba(0,0,0,.08)'; ctx.fillRect(W / 2 - 50, y, 100, 2); }
      ctx.fillStyle = '#eeeeee'; ctx.beginPath(); ctx.moveTo(W / 2 - 22, 0); ctx.lineTo(W / 2, 46); ctx.lineTo(W / 2 + 22, 0); ctx.fill();
      if (o.letter) { ctx.fillStyle = '#e6b84a'; ctx.font = 'bold 90px Georgia, serif'; ctx.textAlign = 'center'; ctx.fillText(o.letter, W / 2, 210); }
      // Wappen auf der Brust (Hausfarben)
      ctx.fillStyle = house1; ctx.beginPath(); ctx.moveTo(W / 2 - 112, 120); ctx.lineTo(W / 2 - 78, 120); ctx.lineTo(W / 2 - 78, 150); ctx.quadraticCurveTo(W / 2 - 95, 170, W / 2 - 112, 150); ctx.fill();
      ctx.strokeStyle = house2; ctx.lineWidth = 3; ctx.stroke();
      // Futter-Kante
      ctx.strokeStyle = house1; ctx.lineWidth = 10;
      ctx.beginPath(); ctx.moveTo(W / 2 - 54, 0); ctx.lineTo(W / 2 - 42, H); ctx.moveTo(W / 2 + 54, 0); ctx.lineTo(W / 2 + 42, H); ctx.stroke();
    },
  });
  const robe = std({ map: robeTex, roughness: 0.95 });
  const robeTop = std({ map: robeTopTex, roughness: 0.95 });
  const lining = new THREE.Color(house1).getHex();
  const skin = std({ color: skinCol, roughness: 0.7 });
  const trousers = std({ color: 0x2a2a30 });
  const shoe = std({ color: 0x111111, roughness: 0.4 });
  const hipY = 0.82;
  const legL = leg(root, -0.09, hipY, 0.8, 0.062, trousers, shoe);
  const legR = leg(root, 0.09, hipY, 0.8, 0.062, trousers, shoe);
  const body = new THREE.Group(); body.position.y = hipY; root.add(body);
  const robeR = robeSkirt(body, [[0.38, -0.74], [0.32, -0.5], [0.26, -0.2], [0.22, 0.05], [0.21, 0.12]], robeTex, lining);
  const torso = new THREE.Group(); body.add(torso);
  const tl = latheMesh([[0.21, 0.0], [0.23, 0.18], [0.25, 0.36], [0.24, 0.45], [0.17, 0.54], [0.07, 0.59], [0.04, 0.6]], robeTop, 28);
  tl.scale.z = 0.78; torso.add(tl);
  // Kapuze hinten
  const hood = mesh(new THREE.SphereGeometry(0.13, 12, 8, 0, Math.PI * 2, 0, Math.PI / 2), robe, 0, 0.5, -0.12, torso);
  hood.scale.set(1.3, 0.5, 0.8); hood.rotation.x = -0.6;
  // Kopf
  const head = new THREE.Group(); head.position.set(0, 0.68, 0.01); head.scale.setScalar(1.2); torso.add(head);
  mesh(new THREE.CylinderGeometry(0.045, 0.05, 0.1, 10), skin, 0, -0.02, 0, head);
  const face = std({
    roughness: 0.7,
    map: faceTexture({ skin: skinCol, seed: o.seed || 41, iris: o.iris || '#5a7aa8', freckles: o.freckles, smile: 1, smirk: -3, brow: col(hairCol, 0.7), browW: 3.5, hairline: hairCol, eyeW: 11, eyeH: 6.5 }),
  });
  const skull = mesh(new THREE.SphereGeometry(0.12, 28, 20), face, 0, 0.1, 0, head);
  skull.scale.set(0.93, 1.1, 1.0);
  const nose = mesh(new THREE.ConeGeometry(0.018, 0.045, 8), skin, 0, 0.085, 0.118, head);
  nose.rotation.x = Math.PI / 2 + 0.3;
  for (const s of [-1, 1]) mesh(new THREE.SphereGeometry(0.027, 8, 6), skin, s * 0.11, 0.1, 0, head).scale.set(0.45, 1, 0.8);
  // Haare: Kappe + Strähnen + Pony
  const hm = std({ map: hairTexture(hairCol, { seed: (o.seed || 41) + 3 }), roughness: 0.85 });
  const cap = mesh(new THREE.SphereGeometry(0.128, 22, 14, 0, Math.PI * 2, 0, Math.PI * 0.5), hm, 0, 0.11, -0.012, head);
  cap.scale.set(1.0, 1.12, 1.06); cap.rotation.x = -0.5;
  const tuftMat = std({ map: hairTexture(hairCol, { alpha: true, seed: 8, strands: 300 }), transparent: true, alphaTest: 0.35, side: THREE.DoubleSide });
  const fringe = new THREE.LatheGeometry([[0.1, 0.245], [0.125, 0.215], [0.132, 0.19], [0.128, 0.165]].map(([a, b]) => new THREE.Vector2(a, b)), 16, -0.9, 1.8);
  mesh(fringe, tuftMat, 0, 0, 0.005, head);
  const back = new THREE.LatheGeometry([[0.13, 0.2], [0.14, 0.12], [0.135, 0.04], [0.118, -0.0]].map(([a, b]) => new THREE.Vector2(a, b)), 16, 1.35, Math.PI * 2 - 2.7);
  mesh(back, tuftMat, 0, 0, 0, head);
  // Arme
  const liningMat = std({ color: lining, side: THREE.BackSide });
  const armL = sleeveArm(torso, -0.25, 0.47, 0.55, 0.05, robe, liningMat, skin);
  const armR = sleeveArm(torso, 0.25, 0.47, 0.55, 0.05, robe, liningMat, skin);
  armL.rotation.z = -0.1; armR.rotation.z = 0.1;
  const wand = mesh(new THREE.CylinderGeometry(0.007, 0.011, 0.3, 6), std({ color: 0x3a2414 }), 0, -0.66, 0.1, armR);
  wand.rotation.x = Math.PI / 2;
  root.scale.setScalar(o.scale ?? 1);
  root.userData = { kind: 'student', legL, legR, armL, armR, body, torso, head, robe: robeR, phase: 0, stride: 5.5, wand };
  return root;
}


// =====================================================================
// NEU: Figuren aus Blender-Modellen (glatter Körper, Skelett, Kleidung)
// =====================================================================
function cylUV(mesh) {
  const g = mesh.geometry;
  g.computeBoundingBox();
  const bb = g.boundingBox, p = g.attributes.position;
  const uv = new Float32Array(p.count * 2);
  const cx = (bb.min.x + bb.max.x) / 2, cz = (bb.min.z + bb.max.z) / 2;
  const h = Math.max(1e-4, bb.max.y - bb.min.y);
  for (let i = 0; i < p.count; i++) {
    uv[i * 2] = Math.atan2(p.getX(i) - cx, p.getZ(i) - cz) / (Math.PI * 2) + 0.5;
    uv[i * 2 + 1] = (p.getY(i) - bb.min.y) / h;
  }
  g.setAttribute('uv', new THREE.BufferAttribute(uv, 2));
}

function knitTexture(color, letter, o = {}) {
  const W = 512, H = 256, rand = rng(o.seed || 77);
  const c = canvas(W, H), ctx = c.getContext('2d');
  ctx.fillStyle = color; ctx.fillRect(0, 0, W, H);
  for (let y = 0; y < H; y += 5) for (let x = 0; x < W; x += 6) {
    ctx.fillStyle = `rgba(0,0,0,${0.06 + rand() * 0.06})`; ctx.beginPath(); ctx.moveTo(x, y); ctx.lineTo(x + 3, y + 5); ctx.lineTo(x + 6, y); ctx.fill();
  }
  ctx.fillStyle = 'rgba(0,0,0,.25)'; ctx.fillRect(0, H - 20, W, 20);
  if (letter) {
    ctx.save(); ctx.translate(W / 2, H * 0.52); ctx.scale(0.55, 1);
    ctx.fillStyle = '#e8bc4a'; ctx.strokeStyle = '#8a6418'; ctx.lineWidth = 4;
    ctx.font = 'bold 120px Georgia, serif'; ctx.textAlign = 'center'; ctx.textBaseline = 'middle';
    ctx.fillText(letter, 0, 0); ctx.strokeText(letter, 0, 0); ctx.restore();
  }
  noise(ctx, W, H, 12, rand);
  return tex(c);
}

function vestTexture() {
  const W = 512, H = 256, rand = rng(55);
  const c = canvas(W, H), ctx = c.getContext('2d');
  ctx.fillStyle = '#6a5636'; ctx.fillRect(0, 0, W, H);
  ctx.fillStyle = '#d2c4a2'; ctx.beginPath(); ctx.moveTo(W / 2 - 40, H); ctx.lineTo(W / 2, H - 90); ctx.lineTo(W / 2 + 40, H); ctx.fill();
  ctx.fillStyle = '#3a2a1c'; ctx.beginPath(); ctx.moveTo(W / 2 - 12, H); ctx.lineTo(W / 2, H - 60); ctx.lineTo(W / 2 + 12, H); ctx.fill();
  ctx.fillStyle = '#c0a050';
  for (let i = 0; i < 4; i++) { ctx.beginPath(); ctx.arc(W / 2, 40 + i * 38, 6, 0, 7); ctx.fill(); }
  ctx.strokeStyle = 'rgba(0,0,0,.3)'; ctx.lineWidth = 2; ctx.beginPath(); ctx.moveTo(W / 2, 0); ctx.lineTo(W / 2, H - 90); ctx.stroke();
  noise(ctx, W, H, 16, rand);
  return tex(c);
}


// =====================================================================
// Gesichter für die modellierten Köpfe (UV: u = Winkel um den Kopf, v = Höhe)
// Koordinaten in "Einheitskugel"-Maßen: x = seitlich, z = Höhe (Augen ~0.1, Mund ~-0.45)
// =====================================================================
const _faceCache = {};
function _sst(a, b, x) { const t = Math.max(0, Math.min(1, (x - a) / (b - a))); return t * t * (3 - 2 * t); }
export function paintFace(o) {
  const key = JSON.stringify(o);
  if (_faceCache[key]) return _faceCache[key];
  const W = 2048, H = 1024, rand = rng(o.seed || 3);
  const c = canvas(W, H), ctx = c.getContext('2d');
  const M = (x, z) => { const s = Math.sqrt(Math.max(1e-4, 1 - z * z)); const a = Math.asin(Math.max(-1, Math.min(1, x / s))); return [W * (0.5 + a / (Math.PI * 2)), H * (1 - z) / 2]; };
  const path = (pts) => { ctx.beginPath(); pts.forEach(([x, z], i) => { const [px, py] = M(x, z); i ? ctx.lineTo(px, py) : ctx.moveTo(px, py); }); };
  const ell = (cx, cz, rx, rz, n = 40) => { const p = []; for (let i = 0; i <= n; i++) { const a = i / n * Math.PI * 2; p.push([cx + Math.cos(a) * rx, cz + Math.sin(a) * rz]); } return p; };
  const soft = (x, z, r, color, k = 1) => { const [px, py] = M(x, z); const rr = r * W / (Math.PI * 2); const g = ctx.createRadialGradient(px, py, 0, px, py, rr); g.addColorStop(0, color); g.addColorStop(1, color.replace(/[\d.]+\)$/, '0)')); ctx.save(); ctx.translate(px, py); ctx.scale(1, k * 1.57); ctx.translate(-px, -py); ctx.fillStyle = g; ctx.fillRect(px - rr, py - rr, rr * 2, rr * 2); ctx.restore(); };
  // Haut
  ctx.fillStyle = o.skin; ctx.fillRect(0, 0, W, H);
  noise(ctx, W, H, 8, rand);
  // Haaransatz / Kopfhaut in Haarfarbe (verdeckt Übergänge)
  if (o.hairline) {
    const img = ctx.getImageData(0, 0, W, H), d = img.data, hc = new THREE.Color(o.hairline);
    const hr = hc.r * 255, hg = hc.g * 255, hb = hc.b * 255;
    for (let py = 0; py < H * 0.62; py++) {
      const z = 1 - 2 * py / H, s = Math.sqrt(Math.max(0, 1 - z * z));
      for (let px = 0; px < W; px++) {
        const a = (px / W - 0.5) * Math.PI * 2, f = s * Math.cos(a);
        const zt = -0.5 + 1.0 * _sst(-0.6, 0.85, f) - 0.03 + (o.hairlineOff || 0);
        const k = _sst(-0.03, 0.02, z - zt);
        if (k <= 0) continue;
        const i = (py * W + px) * 4;
        d[i] += (hr - d[i]) * k; d[i + 1] += (hg - d[i + 1]) * k; d[i + 2] += (hb - d[i + 2]) * k;
      }
    }
    ctx.putImageData(img, 0, 0);
  }
  // weiche Schattierung
  for (const s of [-1, 1]) {
    soft(s * 0.33, 0.1, 0.22, o.socketCol || 'rgba(120,70,60,0.18)', 0.7);   // Augenhöhle
    soft(s * 0.45, -0.22, 0.2, o.blush || 'rgba(225,110,100,0.28)', 0.8);     // Wangen
  }
  soft(0, -0.62, 0.18, 'rgba(110,60,40,0.12)', 0.5); // Kinnschatten
  soft(0, 0.45, 0.35, 'rgba(255,240,225,0.12)', 0.6); // Stirn hell
  if (o.scalp) { // Glatze: glänzend mit Altersflecken
    soft(0, 0.85, 0.5, 'rgba(255,235,215,0.25)', 1);
    for (let i = 0; i < 18; i++) soft((rand() - 0.5) * 0.9, 0.55 + rand() * 0.4, 0.02 + rand() * 0.03, 'rgba(150,100,60,0.35)');
  }
  const ex = o.eyeX || 0.32, ez = o.eyeZ || 0.1, ew = o.eyeW || 0.15, eh = o.eyeH || 0.09;
  for (const s of [-1, 1]) {
    const cx = s * ex;
    // Mandelform
    const up = [], lo = [];
    for (let i = 0; i <= 24; i++) {
      const t = i / 24, x = cx - ew + 2 * ew * t;
      const tt = s > 0 ? t : 1 - t; // innen -> außen
      up.push([x, ez + eh * Math.pow(Math.sin(Math.PI * t), 0.8) * (1 + 0.25 * (tt - 0.5))]);
      lo.push([x, ez - eh * 0.75 * Math.pow(Math.sin(Math.PI * t), 1.1)]);
    }
    if (o.bags) { // Tränensäcke
      for (let k = 1; k <= 2; k++) { path(lo.map(([x, z]) => [x, z - 0.035 * k])); ctx.strokeStyle = `rgba(90,50,60,${0.35 / k})`; ctx.lineWidth = 6; ctx.stroke(); }
      soft(cx, ez - eh - 0.04, 0.12, 'rgba(110,60,80,0.3)', 0.5);
    }
    if (o.eyeShadow) soft(cx, ez + 0.03, 0.2, o.eyeShadow, 0.55);
    path(up.concat(lo.slice().reverse())); ctx.closePath();
    ctx.fillStyle = o.sclera || '#f3eee4'; ctx.fill();
    ctx.save(); ctx.clip();
    const ir = o.irisR || 0.07, ix = cx - s * 0.006, iz = ez + 0.004;
    path(ell(ix, iz, ir, ir)); const [ipx, ipy] = M(ix, iz);
    const ig = ctx.createRadialGradient(ipx, ipy, 2, ipx, ipy, ir * 330);
    ig.addColorStop(0, new THREE.Color(o.iris || '#4a6a9a').offsetHSL(0, 0, 0.15).getStyle()); ig.addColorStop(0.7, o.iris || '#4a6a9a'); ig.addColorStop(1, '#1a1a22');
    ctx.fillStyle = ig; ctx.fill();
    if (o.slitPupil) path(ell(ix, iz, ir * 0.18, ir * 0.8)); else path(ell(ix, iz, ir * 0.42, ir * 0.42)); ctx.fillStyle = '#0c0c10'; ctx.fill();
    path(ell(ix + 0.025, iz + 0.025, 0.014, 0.014)); ctx.fillStyle = 'rgba(255,255,255,0.95)'; ctx.fill();
    // Schatten unter dem Oberlid
    path(up.concat(up.slice().reverse().map(([x, z]) => [x, z - 0.03]))); ctx.fillStyle = 'rgba(60,30,20,0.25)'; ctx.fill();
    ctx.restore();
    // Oberlid (Wimpernlinie) + Lidfalte
    path(up); ctx.strokeStyle = o.lash || '#2a1a14'; ctx.lineWidth = o.lashW || 7; ctx.lineCap = 'round'; ctx.stroke();
    path(up.map(([x, z]) => [x, z + 0.045 + (o.lid || 0)])); ctx.strokeStyle = 'rgba(110,60,40,0.35)'; ctx.lineWidth = 3; ctx.stroke();
    path(lo); ctx.strokeStyle = 'rgba(120,60,50,0.4)'; ctx.lineWidth = 3; ctx.stroke();
    // Augenbraue
    const bz = ez + eh + (o.browUp || 0.12), ang = (o.browAngle || 0);
    const bpts = [];
    for (let i = 0; i <= 16; i++) { const t = i / 16, x = cx + s * (-0.12 + 0.28 * t); bpts.push([x, bz + 0.04 * Math.sin(Math.PI * t) - ang * (t - 0.5) * 0.12]); }
    ctx.lineCap = 'round';
    for (let k = 0; k < (o.browBushy ? 3 : 1); k++) {
      path(bpts.map(([x, z]) => [x + (rand() - 0.5) * 0.01, z + (rand() - 0.5) * 0.015])); ctx.strokeStyle = o.brow || '#5a3a20'; ctx.lineWidth = (o.browW || 12) * (1 - k * 0.25); ctx.stroke();
    }
    if (o.wrinkles) { // Krähenfüße
      for (let k = 0; k < 3; k++) { path([[cx + s * (ew + 0.02), ez + 0.02 - k * 0.03], [cx + s * (ew + 0.1), ez + 0.04 - k * 0.05]]); ctx.strokeStyle = 'rgba(90,55,40,0.4)'; ctx.lineWidth = 3; ctx.stroke(); }
    }
  }
  // Nase
  const nz = o.noseZ ?? -0.15;
  for (const s of [-1, 1]) { path(ell(s * 0.05, nz - 0.045, 0.026, 0.016)); ctx.fillStyle = 'rgba(70,30,25,0.55)'; ctx.fill(); }
  soft(0, nz - 0.08, 0.1, 'rgba(110,55,40,0.25)', 0.4);
  // Mund
  const mz = o.mouthZ ?? -0.45, mw = o.mouthW || 0.17, sm = o.smile ?? 0.3;
  const lip = o.lip || '#c46a62';
  const ml = []; for (let i = 0; i <= 20; i++) { const t = i / 20, x = -mw + 2 * mw * t; ml.push([x, mz + sm * 0.05 * (Math.pow(2 * t - 1, 2) - 0.3) + (o.smirk || 0) * t * 0.03]); }
  path(ml.concat(ml.slice().reverse().map(([x, z], i) => [x, z + 0.035 * Math.sin(Math.PI * (1 - i / 20)) * (o.lipUp ?? 1)]))); ctx.fillStyle = new THREE.Color(lip).offsetHSL(0, 0, -0.08).getStyle(); ctx.fill();
  path(ml.concat(ml.slice().reverse().map(([x, z], i) => [x, z - 0.05 * Math.sin(Math.PI * (1 - i / 20)) * (o.lipLo ?? 1)]))); ctx.fillStyle = lip; ctx.fill();
  path(ml); ctx.strokeStyle = o.mouthLine || 'rgba(70,20,20,0.85)'; ctx.lineWidth = 5; ctx.stroke();
  if (o.teeth) { path(ml.map(([x, z]) => [x * 0.8, z - 0.012])); ctx.strokeStyle = '#f4f0e8'; ctx.lineWidth = 9; ctx.stroke(); }
  soft(0, mz - 0.03, 0.05, 'rgba(255,220,210,0.25)', 0.5);
  if (o.wrinkles) {
    for (let k = 0; k < 4; k++) { const z = 0.42 + k * 0.06; path(Array.from({ length: 13 }, (_, i) => [-0.32 + i * 0.053, z + Math.sin(i * 0.9 + k) * 0.01])); ctx.strokeStyle = 'rgba(100,60,40,0.35)'; ctx.lineWidth = 3; ctx.stroke(); }
    for (const s of [-1, 1]) { path([[s * 0.1, nz - 0.02], [s * 0.2, mz + 0.02], [s * 0.21, mz - 0.12]]); ctx.strokeStyle = 'rgba(90,50,35,0.45)'; ctx.lineWidth = 5; ctx.stroke(); }
    path([[-0.05, 0.3], [-0.03, 0.2]]); ctx.stroke(); path([[0.05, 0.3], [0.03, 0.2]]); ctx.stroke();
  }
  if (o.stubble) {
    for (let i = 0; i < 9000; i++) {
      const x = (rand() - 0.5) * 1.3, z = -0.32 - rand() * 0.62;
      if (Math.abs(x) < 0.17 && z > mz - 0.06 && z < mz + 0.05) continue;
      const [px, py] = M(x, z); ctx.fillStyle = `rgba(80,75,70,${0.25 + rand() * 0.3})`; ctx.fillRect(px, py, 2.5, 2.5);
    }
  }
  if (o.scar) { // Blitznarbe
    path([[0.1, 0.62], [0.03, 0.5], [0.08, 0.49], [0.0, 0.36]]); ctx.strokeStyle = 'rgba(150,50,50,0.85)'; ctx.lineWidth = 6; ctx.lineJoin = 'miter'; ctx.stroke();
  }
  if (o.scars) { for (const [x0, z0, x1, z1] of [[-0.45, 0.35, -0.15, -0.05], [0.2, 0.3, 0.5, 0.0], [-0.1, -0.2, 0.15, -0.35]]) { path([[x0, z0], [x1, z1]]); ctx.strokeStyle = 'rgba(160,80,80,0.6)'; ctx.lineWidth = 5; ctx.stroke(); } }
  if (o.slits) { for (const s of [-1, 1]) { path([[s * 0.03, -0.08], [s * 0.05, -0.17]]); ctx.strokeStyle = 'rgba(40,20,20,0.9)'; ctx.lineWidth = 6; ctx.stroke(); } }
  if (o.freckles) {
    for (let i = 0; i < 110; i++) { const x = (rand() - 0.5) * 0.85, z = -0.08 - rand() * 0.25; path(ell(x, z, 0.007 + rand() * 0.006, 0.006)); ctx.fillStyle = `rgba(170,90,45,${0.35 + rand() * 0.3})`; ctx.fill(); }
  }
  const t = new THREE.CanvasTexture(c);
  t.colorSpace = THREE.SRGBColorSpace; t.flipY = false; t.anisotropy = 8;
  t.wrapS = THREE.RepeatWrapping;
  _faceCache[key] = t;
  return t;
}

const _hairCache = {};
function hairTex(color, seed = 9) {
  const k = color + seed; if (_hairCache[k]) return _hairCache[k];
  const W = 256, H = 256, rand = rng(seed);
  const c = canvas(W, H), ctx = c.getContext('2d');
  ctx.fillStyle = col(color, 0.8); ctx.fillRect(0, 0, W, H);
  for (let i = 0; i < 700; i++) {
    const x = rand() * W;
    ctx.strokeStyle = col(color, 0.65 + rand() * 0.75); ctx.lineWidth = 1 + rand() * 2.5;
    ctx.beginPath(); ctx.moveTo(x, -10); ctx.bezierCurveTo(x + (rand() - .5) * 12, H * 0.3, x + (rand() - .5) * 12, H * 0.7, x, H + 10); ctx.stroke();
  }
  const t = tex(c); t.wrapS = t.wrapT = THREE.RepeatWrapping; t.flipY = false;
  _hairCache[k] = t; return t;
}

function crestTexture(c1 = '#8a1414', c2 = '#d8a830') {
  const c = canvas(128, 160), ctx = c.getContext('2d');
  const shield = () => { ctx.beginPath(); ctx.moveTo(8, 8); ctx.lineTo(120, 8); ctx.lineTo(120, 80); ctx.quadraticCurveTo(118, 130, 64, 154); ctx.quadraticCurveTo(10, 130, 8, 80); ctx.closePath(); };
  shield(); ctx.fillStyle = c2; ctx.fill();
  ctx.save(); ctx.translate(64, 80); ctx.scale(0.86, 0.86); ctx.translate(-64, -80); shield(); ctx.clip();
  ctx.fillStyle = c1; ctx.fillRect(0, 0, 64, 80); ctx.fillRect(64, 80, 64, 90);
  ctx.fillStyle = c2; ctx.fillRect(64, 0, 64, 80); ctx.fillRect(0, 80, 64, 90);
  ctx.restore();
  ctx.strokeStyle = '#3a2a10'; ctx.lineWidth = 4; shield(); ctx.stroke();
  const t = tex(c); return t;
}

// Objekt so an einen Knochen hängen, dass es an der gewünschten Welt-Position sitzt
function attachTo(model, bone, obj, pos, rotX = 0, scale = 1) {
  model.updateMatrixWorld(true);
  obj.position.copy(pos); obj.rotation.set(rotX, 0, 0); obj.scale.setScalar(scale);
  obj.updateMatrix();
  obj.applyMatrix4(bone.matrixWorld.clone().invert());
  bone.add(obj);
  return obj;
}

function setupRig(root, model, mats) {
  const bones = {};
  const robes = [];
  model.traverse((o) => {
    if (o.isBone) { bones[o.name] = o; if (/[LR]$/.test(o.name) && !o.name.includes('.')) bones[o.name.slice(0, -1) + '.' + o.name.slice(-1)] = o; }
    if (o.isMesh) {
      o.castShadow = true; o.receiveShadow = true; o.frustumCulled = false;
      const n = (o.material && o.material.name || '').replace(/\.\d+$/, '');
      if (!o.geometry.attributes.uv) cylUV(o);
      if (mats[n]) o.material = mats[n];
      if (n === 'robe' || n === 'coat' || n === 'lining') robes.push(o);
    }
  });
  const rest = {};
  for (const k in bones) rest[k] = bones[k].quaternion.clone();
  root.add(model);
  return { bones, rest, robes };
}

function robeSwayInit(meshes) {
  return meshes.map((me) => {
    const p = me.geometry.attributes.position;
    me.geometry.computeBoundingBox();
    return { me, base: p.array.slice(), top: 1.05, bottom: me.geometry.boundingBox.min.y };
  });
}


// =====================================================================
// Baukasten: jede Figur aus Grundmodell + Kopf + Frisur + Bart + Kleidung
// =====================================================================
const HEADS = { student: { c: [0, 1.5, 0.014], s: [0.116, 0.144, 0.138] }, adult: { c: [0, 1.658, 0.016], s: [0.109, 0.152, 0.134] }, elf: { c: [0, 0.859, 0.01], s: [0.115, 0.11, 0.12] } };
const FACE_DEF = {
  student: { eyeX: 0.35, eyeW: 0.19, eyeH: 0.12, irisR: 0.088, mouthW: 0.19, lashW: 8, browW: 17 },
  student_f: { eyeX: 0.35, eyeW: 0.19, eyeH: 0.125, irisR: 0.088, mouthW: 0.17, lashW: 11, browW: 13, lip: '#d0706e' },
  adult: { eyeX: 0.33, eyeW: 0.15, eyeH: 0.085, irisR: 0.064, mouthW: 0.2, lashW: 7, browW: 16, lipUp: 0.7, lipLo: 0.8, smile: 0 },
  adult_f: { eyeX: 0.33, eyeW: 0.16, eyeH: 0.095, irisR: 0.07, mouthW: 0.18, lashW: 11, browW: 12, lip: '#c0605e', smile: 0.2 },
  elf: { eyeX: 0.42, eyeW: 0.27, eyeH: 0.24, irisR: 0.17, mouthW: 0.2, lashW: 6, browW: 8, iris: '#3f8a3a', noseZ: -0.12, mouthZ: -0.5, smile: 0.6 },
};

function makeAccessory(kind, o, H) {
  const g = new THREE.Group();
  const [cx, cy, cz] = H.c, [sx, sy, sz] = H.s;
  const ey = cy + 0.1 * sy, ez = cz + sz * 0.98;
  const metal = std({ color: o.glassesColor || 0x2a2018, metalness: 0.6, roughness: 0.4 });
  if (kind === 'glasses' || kind === 'halfmoon' || kind === 'bigglasses' || kind === 'squareglasses') {
    const r = kind === 'bigglasses' ? 0.042 : kind === 'halfmoon' ? 0.026 : 0.03;
    const ex = sx * 0.35;
    for (const s of [-1, 1]) {
      let ring;
      if (kind === 'halfmoon') ring = new THREE.Mesh(new THREE.TorusGeometry(r, 0.0025, 6, 16, Math.PI), metal), ring.rotation.z = Math.PI;
      else if (kind === 'squareglasses') ring = new THREE.Mesh(new THREE.TorusGeometry(r, 0.003, 4, 4), metal), ring.rotation.z = Math.PI / 4;
      else ring = new THREE.Mesh(new THREE.TorusGeometry(r, 0.003, 6, 20), metal);
      ring.position.set(s * ex, ey - (kind === 'halfmoon' ? 0.012 : 0), ez + 0.012); g.add(ring);
      if (kind === 'bigglasses') { const lens = new THREE.Mesh(new THREE.CircleGeometry(r, 20), new THREE.MeshStandardMaterial({ color: 0xddeeff, transparent: true, opacity: 0.25, roughness: 0.1 })); lens.position.copy(ring.position); g.add(lens); }
      const arm = new THREE.Mesh(new THREE.BoxGeometry(0.003, 0.003, sz * 0.95), metal); arm.position.set(s * (sx * 0.88), ey, cz + sz * 0.45); g.add(arm);
    }
    const br = new THREE.Mesh(new THREE.BoxGeometry(ex * 2 - r * 2, 0.003, 0.003), metal); br.position.set(0, ey + 0.005, ez + 0.014); g.add(br);
  } else if (kind === 'witchhat') {
    const hm = std({ color: o.hatColor || 0x1e4a2a, roughness: 0.9, side: THREE.DoubleSide });
    const brim = new THREE.Mesh(new THREE.CylinderGeometry(sx * 2.2, sx * 2.3, 0.01, 28), hm); brim.position.set(0, cy + sy * 0.72, cz); g.add(brim);
    const cone = new THREE.Mesh(new THREE.ConeGeometry(sx * 1.05, 0.34, 24), hm); cone.position.set(0, cy + sy * 0.72 + 0.17, cz - 0.01); cone.rotation.x = -0.12; g.add(cone);
    const band = new THREE.Mesh(new THREE.CylinderGeometry(sx * 1.02, sx * 1.06, 0.03, 24), std({ color: o.hatBand || 0x0e2a16 })); band.position.set(0, cy + sy * 0.74, cz); g.add(band);
    g.rotation.z = 0.06;
  } else if (kind === 'turban') {
    const tm = std({ color: o.turbanColor || 0x5a2a6a, roughness: 0.9 });
    for (let i = 0; i < 5; i++) { const t = new THREE.Mesh(new THREE.TorusGeometry(sx * (1.02 - i * 0.12), 0.035 - i * 0.003, 8, 24), tm); t.rotation.x = Math.PI / 2 + (i % 2 ? 0.15 : -0.1); t.position.set(0, cy + sy * (0.45 + i * 0.13), cz - 0.005); t.scale.set(1, 1.12, 1); g.add(t); }
    const top = new THREE.Mesh(new THREE.SphereGeometry(sx * 0.75, 16, 10), tm); top.position.set(0, cy + sy * 0.78, cz); top.scale.set(1, 0.6, 1.1); g.add(top);
  } else if (kind === 'bow') {
    const bm = std({ color: o.bowColor || 0xff7aa8 });
    for (const s of [-1, 1]) { const w = new THREE.Mesh(new THREE.ConeGeometry(0.025, 0.05, 8), bm); w.rotation.z = s * Math.PI / 2; w.position.set(s * 0.025 + 0.04, cy + sy * 0.95, cz + 0.02); g.add(w); }
  } else if (kind === 'magiceye') {
    const e = new THREE.Mesh(new THREE.SphereGeometry(0.03, 16, 12), std({ color: 0x6aa8e8, roughness: 0.2, emissive: 0x10305a })); e.position.set(-sx * 0.35, ey, ez + 0.005); g.add(e);
    const ring = new THREE.Mesh(new THREE.TorusGeometry(0.032, 0.006, 6, 16), std({ color: 0x5a5048, metalness: 0.7 })); ring.position.copy(e.position); ring.position.z += 0.01; g.add(ring);
    const strap = new THREE.Mesh(new THREE.TorusGeometry(sx * 1.02, 0.005, 4, 32), std({ color: 0x2a2018 })); strap.rotation.x = Math.PI / 2 + 0.2; strap.position.set(0, ey + 0.01, cz); strap.scale.set(1, 1.15, 1); g.add(strap);
  } else if (kind === 'beauxhat') {
    const hm = std({ color: 0x6a9ad8, roughness: 0.6 });
    const h = new THREE.Mesh(new THREE.CylinderGeometry(sx * 0.7, sx * 0.85, 0.05, 20), hm); h.position.set(0.02, cy + sy * 0.9, cz - 0.01); h.rotation.z = -0.25; g.add(h);
  } else if (kind === 'radish') {
    for (const s of [-1, 1]) { const r = new THREE.Mesh(new THREE.SphereGeometry(0.012, 8, 6), std({ color: 0xd84a7a })); r.position.set(s * sx * 1.0, cy - 0.06, cz); g.add(r); }
  }
  g.traverse((m) => { if (m.isMesh) { m.castShadow = true; } });
  return g;
}

export function makeChar(o = {}) {
  const base = o.base || 'student';
  const root = new THREE.Group();
  const model = instantiate(base);
  const female = !!o.female;
  const skinCol = o.skin || (base === 'elf' ? '#c9b48e' : '#efc9a6');
  const hairCol = o.hair || '#4a3020';
  const house1 = o.house1 || '#8a1414', house2 = o.house2 || '#d8a830';
  const robeCol = o.robe || (base === 'elf' ? '#c8c0aa' : '#17171c');
  const robe = std({ map: clothTexture(robeCol, { seed: o.seed || 41, dirt: o.dirt ?? 0.1, front: o.stars ? (ctx, W, H, rand) => { ctx.fillStyle = o.stars; for (let i = 0; i < 90; i++) { const x = rand() * W, y = rand() * H, r = 3 + rand() * 4; ctx.beginPath(); for (let k = 0; k < 10; k++) { const a = k / 10 * Math.PI * 2, rr = k % 2 ? r * 0.45 : r; ctx.lineTo(x + Math.cos(a) * rr, y + Math.sin(a) * rr); } ctx.fill(); } } : null }), roughness: o.robeRough ?? 0.9, side: THREE.DoubleSide });
  const faceKey = base === 'elf' ? 'elf' : base + (female ? '_f' : '');
  const fo = { skin: skinCol, seed: o.seed || 41, iris: o.iris || '#4a7ab0', brow: o.brow || col(hairCol, 0.75), ...FACE_DEF[faceKey], ...(o.face || {}) };
  for (const k of ['freckles', 'scar', 'scars', 'wrinkles', 'stubble', 'bags', 'teeth', 'slits', 'eyeShadow', 'smile', 'smirk', 'lip']) if (o[k] !== undefined) fo[k] = o[k];
  if (o.hairline !== false && o.hairStyle && !['thin', 'bald', 'slick'].includes(o.hairStyle)) { fo.hairline = o.hairlineCol || hairCol; fo.hairlineOff = { side: 0.14, tousled: 0.11 }[o.hairStyle] || 0; }
  const tieTex = (() => { const c = canvas(64, 64), x = c.getContext('2d'); x.fillStyle = house1; x.fillRect(0, 0, 64, 64); x.strokeStyle = house2; x.lineWidth = 8; for (let i = -64; i < 128; i += 22) { x.beginPath(); x.moveTo(i, 0); x.lineTo(i + 64, 64); x.stroke(); } const t = tex(c); t.wrapS = t.wrapT = THREE.RepeatWrapping; t.repeat.set(2, 2); return t; })();
  const mats = {
    skin: std({ color: skinCol, roughness: 0.62 }), shoes: std({ color: o.shoes || 0x111111, roughness: 0.35 }), trousers: std({ color: o.trousers || 0x34343c }),
    shirt: std({ color: o.shirt || 0xeeeeee }),
    sweater: std({ map: knitTexture(o.sweater || '#7a1c1c', o.letter, { seed: (o.seed || 41) + 9 }), roughness: 1 }),
    vest: std({ map: knitTexture(o.vest || '#2a2a30', null, { seed: (o.seed || 41) + 5 }), roughness: 0.95 }),
    robe, lining: std({ color: o.lining || house1, roughness: 0.8, side: THREE.DoubleSide }),
    skirt: std({ color: o.skirt || 0x4a4a52, roughness: 0.95, side: THREE.DoubleSide }),
    tie: std({ map: tieTex, roughness: 0.7 }),
    pillow: std({ map: clothTexture(robeCol, { seed: 5, dirt: 0.5, folds: 1.5 }), roughness: 1, side: THREE.DoubleSide }),
    face: std({ roughness: 0.6, map: paintFace(fo) }),
    hair: std({ map: hairTex(hairCol, (o.seed || 41) + 3), roughness: o.hairRough ?? 0.6, side: THREE.DoubleSide }),
  };
  const R = setupRig(root, model, mats);
  const B = R.bones;
  // Varianten ein-/ausblenden
  const headV = 'head_' + (o.head || (female ? 'f' : 'm'));
  const hairV = o.hairStyle ? 'hair_' + o.hairStyle : null;
  const beardV = o.beard ? 'beard_' + o.beard : null;
  const showRobe = o.robeOn !== false;
  model.traverse((m) => {
    const n = m.name || '';
    if (n.startsWith('head_')) m.visible = n === headV || (base === 'elf');
    else if (n.startsWith('hair_')) m.visible = n === hairV || (n === 'hair_bunknot' && o.hairStyle === 'bun');
    else if (n.startsWith('beard_')) m.visible = n === beardV;
    else if (n === 'skirt' || n.startsWith('skirt')) m.visible = !!o.skirtOn;
    else if (n === 'tie' || n.startsWith('tie')) m.visible = !!o.tie;
    else if (/^(robe|sleeve|hood)/.test(n) && base !== 'elf') m.visible = showRobe;
  });
  if (o.hairCol2) { /* zweite Haarfarbe (z. B. Bart grau) */ }
  if (o.beardCol) {
    const bm = std({ map: hairTex(o.beardCol, (o.seed || 41) + 7), roughness: 0.65, side: THREE.DoubleSide });
    model.traverse((m) => { if (m.isMesh && (m.name || '').startsWith('beard_')) m.material = bm; });
  }
  // Zubehör am Kopf
  const H = HEADS[base];
  for (const a of o.acc || []) attachTo(model, B.head, makeAccessory(a, o, H), new THREE.Vector3(0, 0, 0));
  if (o.crest !== false && base !== 'elf' && showRobe && o.robeOn !== false && (base === 'student' || o.crest)) {
    const crest = new THREE.Mesh(new THREE.PlaneGeometry(0.055, 0.07), std({ map: crestTexture(house1, house2), roughness: 0.6, transparent: true, alphaTest: 0.5 }));
    attachTo(model, B.chest, crest, base === 'student' ? new THREE.Vector3(0.125, 1.17, 0.125) : new THREE.Vector3(0.135, 1.3, 0.14), 0, 1);
  }
  const handR = attachTo(model, B['hand.R'], new THREE.Group(), base === 'student' ? new THREE.Vector3(-0.22, 0.74, 0.04) : base === 'adult' ? new THREE.Vector3(-0.236, 0.82, 0.04) : new THREE.Vector3(-0.11, 0.38, 0.02));
  const handL = attachTo(model, B['hand.L'], new THREE.Group(), base === 'student' ? new THREE.Vector3(0.22, 0.74, 0.04) : base === 'adult' ? new THREE.Vector3(0.236, 0.82, 0.04) : new THREE.Vector3(0.11, 0.38, 0.02));
  let wand = null;
  if (o.wand !== false && base !== 'elf') { wand = mesh(new THREE.CylinderGeometry(0.007, 0.011, 0.32, 6), std({ color: o.wandColor || 0x3a2414 }), 0, 0, 0.1, handR); wand.rotation.x = Math.PI / 2; }
  if (o.cane) { const c = mesh(new THREE.CylinderGeometry(0.01, 0.01, 0.9, 6), std({ color: 0x111111, roughness: 0.3 }), 0, -0.4, 0.03, handL); mesh(new THREE.SphereGeometry(0.025, 10, 8), std({ color: 0xcfd3d8, metalness: 0.9, roughness: 0.25 }), 0, 0.06, 0.03, handL); }
  if (o.blackHand) handR.parent && model.traverse((m) => { if (m.isMesh && /handR/.test(m.name || '')) m.material = std({ color: 0x2a2220, roughness: 0.8 }); });
  // Körperbau
  const s = o.scale ?? 1, w = o.width ?? 1;
  if (o.headScale || w !== 1) { const hs = o.headScale || 1; B.head.scale.set(hs / w, hs, hs / w); }
  root.scale.set(s * w, s, s * w);
  root.userData = {
    kind: base === 'student' ? 'student' : 'npc', rig: R, model, head: B.head, phase: 0, stride: base === 'adult' ? 4.6 : 5.5,
    armL: { userData: { hand: handL } }, armR: { userData: { hand: handR } }, wand, sway: robeSwayInit(R.robes), spec: o,
  };
  return root;
}

export function makeFilch() {
  const root = new THREE.Group();
  const model = instantiate('filch');
  const skinCol = '#dcb9a0';
  const lining = std({ color: 0x2e2218, roughness: 0.95, side: THREE.DoubleSide });
  const coat = std({ map: clothTexture('#4a3524', { seed: 21, dirt: 0.4 }), roughness: 0.95, side: THREE.DoubleSide });
  const mats = {
    skin: std({ color: skinCol, roughness: 0.65 }), shoes: std({ color: 0x1b1410, roughness: 0.4 }), trousers: std({ color: 0x2f2822 }),
    vest: std({ map: vestTexture(), roughness: 0.85 }), coat, lining,
    face: std({ roughness: 0.62, map: paintFace({
      skin: skinCol, seed: 31, iris: '#7a6a3a', eyeW: 0.15, eyeH: 0.08, irisR: 0.062, eyeX: 0.33, bags: true, wrinkles: true, stubble: true, scalp: true,
      brow: '#8a847a', browW: 14, browBushy: true, browAngle: -0.8, browUp: 0.09, smile: -0.6, lip: '#a0625a', mouthW: 0.2, lipUp: 0.5, lipLo: 0.6,
      noseZ: -0.21, mouthZ: -0.5, blush: 'rgba(200,100,100,0.3)', socketCol: 'rgba(100,60,70,0.35)', lash: '#3a2a22', lashW: 6,
    }) }),
    hair: std({ map: hairTex('#b4aea2', 5), color: 0xffffff, roughness: 0.75, side: THREE.DoubleSide }),
    glove: std({ map: knitTexture('#4a4038', null, { seed: 4 }), roughness: 1 }),
    scarf: std({ map: knitTexture('#4a3c2a', null, { seed: 6 }), roughness: 1 }),
  };
  const R = setupRig(root, model, mats);
  const B = R.bones;
  const head = B.head;
  // Hand-Anker (für Laterne, Mopp, Tragen)
  const handR = attachTo(model, B['hand.R'], new THREE.Group(), new THREE.Vector3(-0.22, 0.74, 0.15));
  const handL = attachTo(model, B['hand.L'], new THREE.Group(), new THREE.Vector3(0.22, 0.74, 0.15));
  // Laterne
  const lantern = new THREE.Group();
  const brass = std({ color: 0x8a6a2a, metalness: 0.7, roughness: 0.4 });
  mesh(new THREE.TorusGeometry(0.03, 0.005, 4, 10), brass, 0, -0.03, 0, lantern);
  mesh(new THREE.ConeGeometry(0.075, 0.07, 6), brass, 0, -0.1, 0, lantern);
  const glass = new THREE.Mesh(new THREE.CylinderGeometry(0.058, 0.058, 0.14, 6), new THREE.MeshStandardMaterial({ color: 0xffd27a, emissive: 0xffa030, emissiveIntensity: 1.6, transparent: true, opacity: 0.85 }));
  glass.position.y = -0.21; lantern.add(glass);
  for (let i = 0; i < 6; i++) { const a = i / 6 * Math.PI * 2; mesh(new THREE.BoxGeometry(0.008, 0.14, 0.008), brass, Math.sin(a) * 0.058, -0.21, Math.cos(a) * 0.058, lantern); }
  mesh(new THREE.CylinderGeometry(0.075, 0.075, 0.02, 6), brass, 0, -0.29, 0, lantern);
  handR.add(lantern);
  const lanternLight = new THREE.PointLight(0xffb050, 0, 8, 1.8);
  lanternLight.position.y = -0.2;
  lantern.add(lanternLight);

  // Wischmop (nur beim Putzen sichtbar)
  const mop = new THREE.Group();
  const mopWood = new THREE.MeshStandardMaterial({ color: 0x6b4a2a, roughness: 0.8 });
  const mopRag = new THREE.MeshStandardMaterial({ color: 0x9a9384, roughness: 1 });
  const handle = mesh(new THREE.CylinderGeometry(0.018, 0.02, 1.45, 6), mopWood, 0, 0.72, 0, mop);
  mesh(new THREE.CylinderGeometry(0.05, 0.035, 0.08, 8), mopWood, 0, 0.04, 0, mop);
  for (let i = 0; i < 14; i++) {
    const a = i / 14 * Math.PI * 2, st = mesh(new THREE.CylinderGeometry(0.016, 0.012, 0.22, 4), mopRag, Math.sin(a) * 0.06, -0.06, Math.cos(a) * 0.06, mop);
    st.rotation.set(Math.cos(a) * 0.9, 0, -Math.sin(a) * 0.9);
  }
  mop.position.set(0, 0.06, 0.75); mop.rotation.x = -0.5; mop.visible = false;
  model.add(mop);

  root.userData = {
    kind: 'filch', rig: R, model, head, phase: 0, stride: 5.0, limp: true, hunch: 1, mop,
    armL: { userData: { hand: handL } }, armR: { userData: { hand: handR } },
    lantern, lanternLight, lanternGlass: glass, sway: robeSwayInit(R.robes),
  };
  return root;
}

export function makeStudent(o = {}) {
  return makeChar({ base: 'student', hairStyle: o.style || 'mop', ...o, hair: o.hair || '#c4521c' });
}

// ---------- Skelett-Animation ----------
const _q = new THREE.Quaternion(), _e = new THREE.Euler();
function pose(R, name, x = 0, y = 0, z = 0) {
  const b = R.bones[name]; if (!b) return;
  _e.set(x, y, z); _q.setFromEuler(_e);
  b.quaternion.copy(R.rest[name]).multiply(_q);
}

// Leerlauf-Animationen: Art, Tempo und Zeitversatz kommen aus u.idle = { type, rate, ph }
const _sm = (a) => { a = Math.max(0, Math.min(1, a)); return a * a * (3 - 2 * a); };
function idlePose(u, R, t, S) {
  const I = u.idle, k = t * I.rate + I.ph;
  const br = Math.sin(k * 1.7);                                   // Atmen
  const cyc = ((k * 0.11) % 1 + 1) % 1;                           // langsamer Gestenzyklus mit Pausen
  const g = _sm((Math.sin(cyc * Math.PI * 2) - 0.1) / 0.5);
  u.model.position.y = br * 0.005;
  pose(R, 'chest', S * br * 0.025, 0, Math.sin(k * 0.6) * 0.015);
  const head = (y, x = 0) => { pose(R, 'neck', S * x * 0.5, y * 0.5, 0); pose(R, 'head', S * x * 0.5, y * 0.5, 0); };
  switch (I.type) {
    case 'look':
      head(Math.sin(k * 0.5) * 0.7 * _sm(Math.abs(Math.sin(k * 0.25)) * 1.6), Math.sin(k * 0.33) * 0.12);
      pose(R, 'spine', 0, Math.sin(k * 0.5) * 0.08, 0);
      break;
    case 'arms': // verschränkte Arme, ab und zu Kopfschütteln
      pose(R, 'upper_arm.L', S * -0.55, 0.25, -0.15); pose(R, 'forearm.L', S * -1.75, 0, 0);
      pose(R, 'upper_arm.R', S * -0.6, -0.25, 0.15); pose(R, 'forearm.R', S * -1.7, 0, 0);
      head(Math.sin(k * 2.2) * 0.18 * g, 0.05);
      break;
    case 'wand': // hebt den Zauberstab und wirbelt ihn
      pose(R, 'upper_arm.R', S * -(0.15 + 1.0 * g), 0, 0.08 + 0.15 * g); pose(R, 'forearm.R', S * -(0.25 + 0.6 * g), 0, 0);
      pose(R, 'hand.R', S * Math.sin(k * 6) * 0.5 * g, Math.cos(k * 6) * 0.4 * g, 0);
      head(-0.1 * g, -0.12 * g);
      break;
    case 'sway': // Gewicht von einem Bein aufs andere
      pose(R, 'spine', 0, 0, Math.sin(k * 0.8) * 0.06);
      pose(R, 'thigh.L', 0, 0, Math.sin(k * 0.8) * 0.05); pose(R, 'thigh.R', 0, 0, Math.sin(k * 0.8) * 0.05);
      head(Math.sin(k * 0.4) * 0.25, 0);
      break;
    case 'tap': // ungeduldig mit dem Fuß wippen
      pose(R, 'foot.R', S * -Math.max(0, Math.sin(k * 9)) * 0.35 * g, 0, 0);
      pose(R, 'thigh.R', S * -0.05 * g, 0, 0);
      head(Math.sin(k * 0.6) * 0.3, 0.05);
      break;
    case 'hips': // Hände in die Hüften
      pose(R, 'upper_arm.L', S * 0.1, 0, -0.55); pose(R, 'forearm.L', S * -1.3, 0.4, 0);
      pose(R, 'upper_arm.R', S * 0.1, 0, 0.55); pose(R, 'forearm.R', S * -1.3, -0.4, 0);
      head(Math.sin(k * 0.45) * 0.4 * g, 0);
      break;
    case 'talk': { // erzählt mit Händen; Kopf schaut zur Gruppe (headYaw)
      const gest = _sm(Math.abs(Math.sin(k * 0.7)) * 1.4);
      pose(R, 'upper_arm.R', S * -(0.25 + 0.45 * gest + Math.sin(k * 3.1) * 0.12 * gest), 0, 0.12);
      pose(R, 'forearm.R', S * -(0.6 + 0.5 * gest), 0, 0);
      pose(R, 'upper_arm.L', S * -(0.1 + 0.25 * gest * Math.max(0, Math.sin(k * 1.3))), 0, -0.1);
      pose(R, 'forearm.L', S * -(0.4 + 0.4 * gest), 0, 0);
      head((u.headYaw || 0) + Math.sin(k * 1.9) * 0.12, Math.sin(k * 2.6) * 0.06 * gest);
      break;
    }
    case 'listen': // hört zu, nickt ab und zu
      head((u.headYaw || 0) + Math.sin(k * 0.3) * 0.08, Math.max(0, Math.sin(k * 3.2)) * 0.12 * _sm(Math.sin(k * 0.5) * 2));
      pose(R, 'spine', 0, 0, Math.sin(k * 0.7) * 0.03);
      break;
    case 'scratch': // kratzt sich am Kopf
      pose(R, 'upper_arm.R', S * -(0.2 + 1.9 * g), 0, 0.25 * g); pose(R, 'forearm.R', S * -(0.3 + 1.5 * g), 0, 0);
      pose(R, 'hand.R', S * Math.sin(k * 10) * 0.25 * g, 0, 0);
      head(0.15 * g, 0.15 * g);
      break;
  }
}

export function animateRig(ch, speed, dt, t) {
  const u = ch.userData, R = u.rig;
  if (u.idlePh === undefined) u.idlePh = Math.random() * 60; // jede Figur atmet in ihrem eigenen Takt
  const tt = t + u.idlePh;
  const moving = speed > 0.05;
  // Schrittfrequenz passend zur Schrittlänge: schneller laufen = längere Schritte, nicht nur hektischere Beine
  u.phase += dt * speed * (u.stride / 5) * (Math.PI * 2) / (1.3 + 0.28 * speed);
  const runF = Math.min(1, speed / 4);
  const target = moving ? 0.35 + runF * 0.4 : 0;
  u.amp = (u.amp || 0) + (target - (u.amp || 0)) * Math.min(1, dt * 6);
  u.airK = (u.airK || 0) + ((u.air ? 1 : 0) - (u.airK || 0)) * Math.min(1, dt * 12);
  const air = u.airK, ga = 1 - air;
  const amp = u.amp * ga, s = Math.sin(u.phase), c = Math.cos(u.phase);
  const cr = u.crouch || 0;
  const S = u.legSign ?? 1; // Achsen-Vorzeichen
  // Beine
  const lift = (v) => Math.max(0, v);
  pose(R, 'thigh.L', S * (s * amp - cr * 0.9 - air * 0.6), 0, 0);
  pose(R, 'thigh.R', S * (-s * amp - cr * 0.9 - air * 0.25), 0, 0);
  pose(R, 'shin.L', S * (lift(-c) * amp * 1.3 + cr * 1.5 + air * 0.9), 0, 0);
  pose(R, 'shin.R', S * (lift(c) * amp * 1.3 + cr * 1.5 + air * 0.5), 0, 0);
  pose(R, 'foot.L', S * cr * 0.6, 0, 0); pose(R, 'foot.R', S * cr * 0.6, 0, 0);
  // Becken-Wippen, Hinken
  let bob = moving ? Math.abs(c) * 0.035 * (0.6 + runF) * ga : Math.sin(tt * 2) * 0.004;
  if (u.limp && moving) bob += (0.5 + 0.5 * Math.tanh(s * 4)) * 0.018 * ga; // weiches Hinken statt Sprung
  u.model.position.y = bob - cr * 0.28;
  u.model.position.z = 0;
  // Oberkörper
  const lean = (u.kind === 'filch' ? runF * 0.2 : runF * 0.12) + cr * 0.35 + (u.tinker ? 0.3 : 0);
  pose(R, 'spine', S * lean, moving ? s * 0.08 : 0, 0);
  pose(R, 'chest', S * lean * 0.3, 0, moving ? s * 0.03 : Math.sin(tt * 1.5) * 0.01);
  pose(R, 'neck', S * -lean * 0.6, (u.headYaw || 0) * 0.5, 0);
  pose(R, 'head', 0, (u.headYaw || 0) * 0.5, 0);
  // Arme
  if (u.mop) {
    u.mop.visible = !!u.mopping; if (u.lantern) u.lantern.visible = !u.mopping && !u.lanternStowed;
    if (u.mopping) { const w = Math.sin(t * 7); u.mop.position.x = w * 0.18; u.mop.rotation.z = -w * 0.25; }
  }
  if (u.mopping) {
    const w = Math.sin(t * 7) * 0.18;
    pose(R, 'upper_arm.L', S * (-0.55 + w * 0.5), 0, -0.35 + w); pose(R, 'forearm.L', S * -0.7, 0, 0);
    pose(R, 'upper_arm.R', S * (-0.35 - w * 0.5), 0, 0.3 + w); pose(R, 'forearm.R', S * -0.9, 0, 0);
  } else if (u.tinker) {
    pose(R, 'upper_arm.L', S * (-1.1 + Math.sin(t * 5) * 0.2), 0, -0.15); pose(R, 'forearm.L', S * -0.9, 0, 0);
    pose(R, 'upper_arm.R', S * (-1.0 + Math.cos(t * 5) * 0.2), 0, 0.15); pose(R, 'forearm.R', S * -1.0, 0, 0);
  } else if (u.carrying) {
    pose(R, 'upper_arm.L', S * -0.4, 0, -0.25); pose(R, 'forearm.L', S * -0.85, 0, 0);
    pose(R, 'upper_arm.R', S * (-s * amp * 0.6), 0, 0.08); pose(R, 'forearm.R', S * -0.25, 0, 0);
  } else {
    const lanternArm = u.kind === 'filch' ? 0.35 : 1;
    pose(R, 'upper_arm.L', S * (-s * amp * 0.7 - air * 0.5), 0, -0.06 - air * 0.4);
    pose(R, 'upper_arm.R', S * (s * amp * 0.7 * lanternArm - (u.kind === 'filch' ? 0.15 : 0) - air * 0.3), 0, 0.06 + air * 0.3);
    pose(R, 'forearm.L', S * -(0.15 + lift(s) * amp * 0.6), 0, 0);
    pose(R, 'forearm.R', S * -(0.15 + lift(-s) * amp * 0.6 * lanternArm), 0, 0);
  }
  if (u.idle && !moving && !u.mopping && !u.tinker && !u.carrying) idlePose(u, R, t, S);
  // Hochziehen an einer Kante: Arme nach oben, Beine angewinkelt
  const ck = u.climbK || 0;
  if (ck > 0.01) {
    pose(R, 'upper_arm.L', S * -2.7 * ck, 0, -0.15 * ck); pose(R, 'forearm.L', S * -0.5 * ck, 0, 0);
    pose(R, 'upper_arm.R', S * -2.7 * ck, 0, 0.15 * ck); pose(R, 'forearm.R', S * -0.5 * ck, 0, 0);
    pose(R, 'thigh.L', S * -1.2 * ck, 0, 0); pose(R, 'shin.L', S * 1.4 * ck, 0, 0);
    pose(R, 'thigh.R', S * -0.5 * ck, 0, 0); pose(R, 'shin.R', S * 0.9 * ck, 0, 0);
    pose(R, 'spine', S * 0.35 * ck, 0, 0);
  }
  // Umhang schwingt
  if (!u.noSway) for (const r of u.sway) {
    const p = r.me.geometry.attributes.position, a = p.array, b = r.base;
    const span = r.top - r.bottom;
    for (let i = 0; i < a.length; i += 3) {
      const y = b[i + 1];
      const k = Math.pow(Math.max(0, Math.min(1, (r.top - y) / span)), 1.5);
      if (k <= 0) continue;
      const ang = Math.atan2(b[i], b[i + 2]);
      a[i] = b[i] + Math.sin(t * 3.1 + ang * 2) * 0.012 * k * (0.3 + speed * 0.4);
      a[i + 2] = b[i + 2] - speed * 0.04 * k + Math.sin(t * 2.3 + ang * 3) * 0.008 * k - cr * 0.0 ;
    }
    p.needsUpdate = true;
  }
}
