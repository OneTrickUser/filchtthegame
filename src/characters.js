// Figuren aus Grundformen (Low-Poly, früher-2000er-Stil)
import * as THREE from 'three';
import { swayRobe, animateRig } from './people.js';
export { makeFilch, makeStudent, makeChar } from './people.js';

const std = (color, o = {}) => new THREE.MeshStandardMaterial({ color, roughness: 0.85, ...o });

function m(geo, mat, x = 0, y = 0, z = 0, parent) {
  const mesh = new THREE.Mesh(geo, mat);
  mesh.position.set(x, y, z);
  mesh.castShadow = true;
  mesh.receiveShadow = true;
  if (parent) parent.add(mesh);
  return mesh;
}

function lathe(points, mat, seg = 14) {
  const g = new THREE.LatheGeometry(points.map(([r, y]) => new THREE.Vector2(r, y)), seg);
  const mesh = new THREE.Mesh(g, mat);
  mesh.castShadow = true; mesh.receiveShadow = true;
  return mesh;
}

function eye(parent, x, y, z, r, pupilColor = 0x1a1a1a, white = 0xf4f0e6) {
  const e = m(new THREE.SphereGeometry(r, 10, 8), std(white, { roughness: 0.4 }), x, y, z, parent);
  m(new THREE.SphereGeometry(r * 0.5, 8, 6), std(pupilColor, { roughness: 0.3 }), 0, 0, r * 0.68, e);
  return e;
}

function leg(parent, x, hipY, len, r, mat, shoeMat) {
  const piv = new THREE.Group();
  piv.position.set(x, hipY, 0);
  m(new THREE.CylinderGeometry(r, r * 0.85, len, 8), mat, 0, -len / 2, 0, piv);
  m(new THREE.BoxGeometry(r * 2.3, r * 1.4, r * 4), shoeMat, 0, -len + r * 0.5, r * 0.9, piv);
  parent.add(piv);
  return piv;
}

function arm(parent, x, y, len, r, sleeveMat, skinMat) {
  const piv = new THREE.Group();
  piv.position.set(x, y, 0);
  m(new THREE.CylinderGeometry(r, r * 1.25, len, 8), sleeveMat, 0, -len / 2, 0, piv);
  const hand = m(new THREE.SphereGeometry(r * 0.85, 8, 6), skinMat, 0, -len - r * 0.4, 0, piv);
  hand.scale.set(0.9, 1.2, 0.8);
  piv.userData.hand = hand;
  parent.add(piv);
  return piv;
}

// ---------------- Mrs. Norris ----------------
export function makeCat() {
  const root = new THREE.Group();
  const fur = std(0x5e554a, { roughness: 1 }), furDark = std(0x463f37, { roughness: 1 });
  const body = new THREE.Group();
  body.position.y = 0.3;
  root.add(body);
  const torso = m(new THREE.CapsuleGeometry(0.085, 0.3, 6, 10), fur, 0, 0, 0, body);
  torso.rotation.x = Math.PI / 2;
  // Beine
  const legs = [];
  for (const [x, z] of [[-0.06, 0.15], [0.06, 0.15], [-0.06, -0.15], [0.06, -0.15]]) {
    const p = new THREE.Group(); p.position.set(x, -0.02, z);
    m(new THREE.CylinderGeometry(0.025, 0.02, 0.27, 6), furDark, 0, -0.135, 0, p);
    m(new THREE.SphereGeometry(0.028, 6, 4), furDark, 0, -0.27, 0.01, p);
    body.add(p); legs.push(p);
  }
  // Kopf
  const head = new THREE.Group();
  head.position.set(0, 0.11, 0.25);
  body.add(head);
  m(new THREE.SphereGeometry(0.085, 12, 10), fur, 0, 0, 0, head).scale.set(1, 0.9, 0.95);
  m(new THREE.SphereGeometry(0.045, 8, 6), fur, 0, -0.025, 0.065, head).scale.set(1.1, 0.7, 0.9);
  const earG = new THREE.ConeGeometry(0.035, 0.08, 4);
  m(earG, furDark, -0.05, 0.08, -0.01, head).rotation.z = 0.25;
  m(earG, furDark, 0.05, 0.08, -0.01, head).rotation.z = -0.25;
  const eyeM = new THREE.MeshStandardMaterial({ color: 0xffd23a, emissive: 0xffaa00, emissiveIntensity: 0.9 });
  const e1 = m(new THREE.SphereGeometry(0.02, 8, 6), eyeM, -0.035, 0.015, 0.072, head);
  const e2 = m(new THREE.SphereGeometry(0.02, 8, 6), eyeM, 0.035, 0.015, 0.072, head);
  for (const e of [e1, e2]) m(new THREE.BoxGeometry(0.006, 0.03, 0.01), std(0x000000), 0, 0, 0.018, e);
  m(new THREE.SphereGeometry(0.012, 6, 4), std(0x3a2020), 0, -0.01, 0.11, head);
  // Schwanz
  const tail = new THREE.Group();
  tail.position.set(0, 0.03, -0.22);
  body.add(tail);
  let parent = tail;
  const segs = [];
  for (let i = 0; i < 7; i++) {
    const s = new THREE.Group();
    s.position.set(0, 0.06, 0);
    if (i === 0) s.position.set(0, 0, 0);
    m(new THREE.CylinderGeometry(0.018 - i * 0.0015, 0.02 - i * 0.0015, 0.07, 6), furDark, 0, 0.03, 0, s);
    s.rotation.x = i === 0 ? -0.9 : 0.12;
    parent.add(s); parent = s; segs.push(s);
  }
  root.userData = { kind: 'cat', legs, body, head, tail: segs, phase: 0, stride: 9 };
  return root;
}

// ---------------- Peeves ----------------
// Eigene Version: blass-bläulicher Poltergeist mit Riesengrinsen, schwarzem Strubbelhaar,
// rot gemustertem Gehrock, gelber Fliege, Kniebundhose, Ringelsocken und spitzen Schnabelschuhen.
function patternTex(base, ink, kind) {
  const c = document.createElement('canvas'); c.width = c.height = 64;
  const x = c.getContext('2d');
  x.fillStyle = base; x.fillRect(0, 0, 64, 64);
  x.fillStyle = ink; x.strokeStyle = ink; x.lineWidth = 2;
  if (kind === 'stripes') { for (let i = 0; i < 64; i += 16) x.fillRect(0, i, 64, 8); }
  else {
    // kleine Rauten und Kringel (Brokat-Muster)
    for (let r = 0; r < 4; r++) for (let q = 0; q < 4; q++) {
      const cx = q * 16 + (r % 2) * 8 + 4, cy = r * 16 + 8;
      x.beginPath(); x.moveTo(cx, cy - 5); x.lineTo(cx + 4, cy); x.lineTo(cx, cy + 5); x.lineTo(cx - 4, cy); x.closePath(); x.fill();
      x.beginPath(); x.arc(cx + 8, cy - 8, 2.5, 0, Math.PI * 1.5); x.stroke();
    }
  }
  const t = new THREE.CanvasTexture(c); t.colorSpace = THREE.SRGBColorSpace;
  t.wrapS = t.wrapT = THREE.RepeatWrapping;
  return t;
}

export function makePeeves() {
  const root = new THREE.Group();
  const glow = (col, k = 0.18) => ({ emissive: new THREE.Color(col).multiplyScalar(k) });
  const skin = std(0xbfd8e8, { roughness: 0.55, ...glow(0x6a9ac0, 0.35) });
  const coatTex = patternTex('#a81c22', '#6a0e14', 'brocade'); coatTex.repeat.set(3, 2);
  const coat = std(0xffffff, { map: coatTex, side: THREE.DoubleSide, ...glow(0xa81c22, 0.12) });
  const sleeve = std(0xffffff, { map: coatTex.clone(), ...glow(0xa81c22, 0.12) }); sleeve.map.repeat.set(1, 1.5);
  const red = std(0xc42a2a, glow(0xc42a2a)), darkRed = std(0x7a1218, glow(0x7a1218));
  const white = std(0xf4f2ea, glow(0xffffff, 0.12)), yellow = std(0xf2c21a, glow(0xf2c21a, 0.25));
  const black = std(0x141218, { roughness: 0.6 }), gold = std(0xd8a830, { metalness: 0.5, roughness: 0.4 });
  const sockTex = patternTex('#f4f2ea', '#c42a2a', 'stripes'); sockTex.repeat.set(1, 2);
  const sock = std(0xffffff, { map: sockTex, ...glow(0xffffff, 0.08) });

  const body = new THREE.Group();
  root.add(body);
  // Hemd + Weste
  const shirt = m(new THREE.CylinderGeometry(0.13, 0.12, 0.5, 12), white, 0, 0.06, 0, body);
  const vest = m(new THREE.CylinderGeometry(0.135, 0.14, 0.36, 12, 1, false, -1.1, 2.2), red, 0, 0.0, 0.004, body);
  for (let i = 0; i < 3; i++) m(new THREE.SphereGeometry(0.012, 6, 5), gold, 0, 0.1 - i * 0.08, 0.142, body);
  // Gehrock: vorne offen, hinten mit langen Schößen
  const coatPts = [[0.17, 0.3], [0.165, 0.18], [0.15, 0.02], [0.17, -0.14], [0.2, -0.3]];
  const coatM = lathe(coatPts, coat, 18); coatM.geometry = new THREE.LatheGeometry(coatPts.map(([r, y]) => new THREE.Vector2(r, y)), 18, 0.75, Math.PI * 2 - 1.5);
  body.add(coatM);
  for (const s of [-1, 1]) {
    const tail = m(new THREE.BoxGeometry(0.13, 0.42, 0.025), coat, s * 0.075, -0.42, -0.15, body);
    tail.rotation.x = 0.28; tail.rotation.z = s * 0.06;
    // Revers
    const lap = m(new THREE.BoxGeometry(0.05, 0.2, 0.02), darkRed, s * 0.1, 0.2, 0.135, body);
    lap.rotation.z = s * 0.35; lap.rotation.y = s * 0.5;
  }
  // Kragen + Fliege
  m(new THREE.CylinderGeometry(0.08, 0.1, 0.06, 10), white, 0, 0.33, 0, body);
  const bow = new THREE.Group(); bow.position.set(0, 0.31, 0.1); body.add(bow);
  for (const s of [-1, 1]) for (const t of [-1, 1]) { const w = m(new THREE.BoxGeometry(0.06, 0.03, 0.02), yellow, s * 0.032, t * 0.012, 0, bow); w.rotation.z = s * t * 0.45; }
  m(new THREE.SphereGeometry(0.017, 8, 6), yellow, 0, 0, 0.006, bow);
  // Hals + Kopf (groß)
  m(new THREE.CylinderGeometry(0.045, 0.055, 0.1, 8), skin, 0, 0.38, 0, body);
  const head = new THREE.Group(); head.position.y = 0.55; body.add(head);
  const R = 0.17, SX = 1.08, SY = 1.05, SZ = 0.96;
  m(new THREE.SphereGeometry(R, 18, 14), skin, 0, 0, 0, head).scale.set(SX, SY, SZ);
  const chin = m(new THREE.ConeGeometry(0.09, 0.12, 10), skin, 0, -0.17, 0.03, head); chin.rotation.x = Math.PI; chin.scale.z = 0.8;
  const surf = (x, y, off = 0) => new THREE.Vector3(x, y, SZ * Math.sqrt(Math.max(0.0004, R * R - (x / SX) ** 2 - (y / SY) ** 2)) + off);
  // Spitze Ohren
  for (const s of [-1, 1]) { const e = m(new THREE.ConeGeometry(0.04, 0.13, 6), skin, s * 0.18, 0.02, -0.01, head); e.rotation.z = -s * 1.25; e.scale.z = 0.4; }
  // Augen (groß, verschmitzt) + Brauen
  for (const s of [-1, 1]) {
    const p = surf(s * 0.062, 0.045, -0.022);
    const e = eye(head, p.x, p.y, p.z, 0.036, 0x101018); e.scale.y = 0.8;
    const b = m(new THREE.BoxGeometry(0.075, 0.02, 0.025), black, s * 0.065, 0.098, surf(s * 0.065, 0.098).z, head);
    b.rotation.z = s * 0.45;
  }
  // Nase
  const np = surf(0, -0.005); const nose = m(new THREE.ConeGeometry(0.022, 0.07, 6), skin, 0, np.y, np.z + 0.015, head); nose.rotation.x = Math.PI / 2 + 0.3;
  // Riesengrinsen: dunkler Mund + Zahnreihe, an der Kopfform entlang
  const arc = (w, y0, dip, off, n = 14) => { const pts = []; for (let i = 0; i <= n; i++) { const a = -1 + (2 * i) / n; pts.push(surf(a * w, y0 - dip * (1 - a * a) + Math.abs(a) ** 3 * 0.02, off)); } return new THREE.CatmullRomCurve3(pts); };
  const mouth = new THREE.Mesh(new THREE.TubeGeometry(arc(0.13, -0.06, 0.055, -0.014), 24, 0.028, 6), std(0x3a0812, { roughness: 0.8 }));
  mouth.scale.y = 1; head.add(mouth);
  const teeth = new THREE.Mesh(new THREE.TubeGeometry(arc(0.118, -0.048, 0.048, -0.001), 24, 0.012, 5), std(0xfbf8ee, { roughness: 0.3, ...glow(0xffffff, 0.2) }));
  head.add(teeth);
  // Grinsefalten
  for (const s of [-1, 1]) { const p = surf(s * 0.135, -0.03, 0); const f = m(new THREE.CapsuleGeometry(0.006, 0.04, 3, 5), std(0x8aa8c0), p.x, p.y, p.z, head); f.rotation.z = s * 0.5; }
  // Strubbelhaar
  const cap = new THREE.Mesh(new THREE.SphereGeometry(R * 1.06, 16, 10, 0, Math.PI * 2, 0, 1.35), black);
  cap.scale.set(SX, SY, SZ); cap.position.set(0, 0.012, -0.012); cap.rotation.x = -0.25; head.add(cap);
  let sd = 7;
  const rnd = () => ((sd = (sd * 16807) % 2147483647) / 2147483647);
  for (let i = 0; i < 14; i++) {
    const a = (i / 14) * Math.PI * 2, up = 0.55 + rnd() * 0.5;
    const dir = new THREE.Vector3(Math.sin(a) * Math.cos(up) * 0.9, Math.sin(up), Math.cos(a) * Math.cos(up) * 0.7 - 0.25).normalize();
    if (dir.z > 0.45) continue; // nicht ins Gesicht
    const sp = m(new THREE.ConeGeometry(0.035, 0.12 + rnd() * 0.06, 5), black, dir.x * R * 1.05, dir.y * R * 1.05 + 0.01, dir.z * R * 1.0, head);
    sp.quaternion.setFromUnitVectors(new THREE.Vector3(0, 1, 0), dir);
  }
  // Pony: ein paar Strähnen über der Stirn
  for (let i = 0; i < 5; i++) {
    const x = (i - 2) * 0.045, p = surf(x, 0.13, -0.01);
    const f = m(new THREE.ConeGeometry(0.03, 0.09, 5), black, p.x, p.y + 0.02, p.z - 0.01, head);
    f.rotation.x = 1.9; f.rotation.z = -x * 4 + (i % 2 ? 0.2 : -0.2);
  }
  // Arme (Gehrock-Ärmel, weiße Manschetten, bläuliche Hände)
  const mkArm = (s) => {
    const piv = new THREE.Group(); piv.position.set(s * 0.19, 0.27, 0); body.add(piv);
    m(new THREE.CylinderGeometry(0.045, 0.055, 0.32, 8), sleeve, 0, -0.16, 0, piv);
    m(new THREE.CylinderGeometry(0.05, 0.05, 0.04, 8), white, 0, -0.33, 0, piv);
    const hand = m(new THREE.SphereGeometry(0.045, 8, 6), skin, 0, -0.38, 0, piv); hand.scale.set(0.85, 1.2, 0.7);
    for (let f = 0; f < 3; f++) m(new THREE.CapsuleGeometry(0.009, 0.04, 3, 4), skin, (f - 1) * 0.016, -0.43, 0.01, piv);
    piv.userData.hand = hand;
    return piv;
  };
  const armL = mkArm(-1), armR = mkArm(1);
  armL.rotation.z = -0.5; armR.rotation.z = 0.5;
  // Beine: Kniebundhose, Ringelsocken, Schnabelschuhe mit hochgebogener Spitze
  const mkLeg = (s) => {
    const piv = new THREE.Group(); piv.position.set(s * 0.075, -0.2, 0); body.add(piv);
    m(new THREE.CylinderGeometry(0.06, 0.05, 0.2, 8), red, 0, -0.1, 0, piv);
    m(new THREE.TorusGeometry(0.047, 0.012, 5, 10), gold, 0, -0.2, 0, piv).rotation.x = Math.PI / 2;
    m(new THREE.CylinderGeometry(0.04, 0.032, 0.24, 8), sock, 0, -0.32, 0, piv);
    const shoe = new THREE.Group(); shoe.position.set(0, -0.45, 0.02); piv.add(shoe);
    const sh = m(new THREE.ConeGeometry(0.045, 0.2, 8), black, 0, 0, 0.06, shoe); sh.rotation.x = Math.PI / 2; sh.scale.x = 0.9;
    const tip = m(new THREE.ConeGeometry(0.018, 0.07, 6), black, 0, 0.03, 0.17, shoe); tip.rotation.x = 0.4;
    m(new THREE.SphereGeometry(0.014, 6, 5), yellow, 0, 0.06, 0.18, shoe);
    return piv;
  };
  const legL = mkLeg(-1), legR = mkLeg(1);
  root.traverse((o) => { if (o.isMesh) { o.castShadow = true; o.receiveShadow = false; } });
  root.userData = { kind: 'peeves', body, head, armL, armR, legL, legR, phase: 0 };
  return root;
}

// ---------------- Animation ----------------
export function animateHumanoid(ch, speed, dt, t) {
  const u = ch.userData;
  if (u.rig) return animateRig(ch, speed, dt, t);
  const moving = speed > 0.05;
  u.phase += dt * speed * (u.stride / 5) * (Math.PI * 2) / (1.3 + 0.28 * speed);
  const runF = Math.min(1, speed / 4);
  const amp = moving ? 0.35 + runF * 0.45 : 0;
  const s = Math.sin(u.phase);
  const lerp = (a, b, k) => a + (b - a) * Math.min(1, k * dt);
  u.legL.rotation.x = lerp(u.legL.rotation.x, s * amp, 15);
  u.legR.rotation.x = lerp(u.legR.rotation.x, -s * amp, 15);
  if (!u.customArms) {
    u.armL.rotation.x = lerp(u.armL.rotation.x, -s * amp * 0.8, 15);
    u.armR.rotation.x = lerp(u.armR.rotation.x, u.kind === 'filch' ? s * amp * 0.3 - 0.15 : s * amp * 0.8, 15);
  }
  let bob = moving ? Math.abs(Math.cos(u.phase)) * 0.05 * (0.5 + runF) : Math.sin(t * 2) * 0.006;
  if (u.limp && moving) bob += (Math.sin(u.phase) > 0 ? 0.025 : 0); // Hinken
  u.body.position.y = 0.82 + bob - (u.crouch || 0) * 0.15;
  u.legL.position.y = u.legR.position.y = 0.82 - (u.crouch || 0) * 0.15;
  swayRobe(u.robe, moving ? speed : 0, t);
  if (u.kind === 'filch') {
    u.torso.rotation.x = 0.32 + runF * 0.15 + (u.crouch || 0) * 0.35;
    u.torso.rotation.z = moving ? Math.sin(u.phase) * 0.05 : 0;
  }
}

export function animateCat(cat, speed, dt, t) {
  const u = cat.userData;
  // Schrittfrequenz an Schrittlänge gekoppelt (vorher viel zu hektisch)
  u.phase += dt * speed * (Math.PI * 2) / (0.75 + 0.14 * speed);
  const tgt = speed > 0.05 ? Math.min(0.75, 0.3 + speed * 0.08) : 0;
  u.amp = (u.amp || 0) + (tgt - (u.amp || 0)) * Math.min(1, dt * 6);
  u.gal = (u.gal || 0) + (Math.max(0, Math.min(1, (speed - 4.5) / 1.5)) - (u.gal || 0)) * Math.min(1, dt * 5);
  u.airK = (u.airK || 0) + ((u.air ? 1 : 0) - (u.airK || 0)) * Math.min(1, dt * 12);
  const amp = u.amp * (1 - u.airK), s = Math.sin(u.phase), sb = Math.sin(u.phase - 1.3), g = u.gal, air = u.airK;
  // Gehen: diagonal gleich; Galopp: Vorderbeine zusammen, Hinterbeine versetzt
  u.legs[0].rotation.x = s * amp - air * 0.7;
  u.legs[1].rotation.x = (-s * (1 - g) + s * g) * amp - air * 0.7;
  u.legs[2].rotation.x = (-s * (1 - g) + sb * g) * amp + air * 0.7;
  u.legs[3].rotation.x = (s * (1 - g) + sb * g) * amp + air * 0.7;
  u.body.rotation.x = g * Math.sin(u.phase - 0.6) * 0.12 * (1 - air) - air * 0.15;
  u.body.position.y = 0.3 + (speed > 0.05 ? Math.abs(Math.cos(u.phase)) * 0.02 * (1 - g * 0.5) : 0);
  u.tail.forEach((sg, i) => { if (i > 0) sg.rotation.z = Math.sin(t * 2 + i * 0.6) * 0.12; });
  u.head.rotation.y = speed > 0.05 ? 0 : Math.sin(t * 0.7) * 0.4;
}

export function animatePeeves(p, dt, t) {
  const u = p.userData, ph = u.ph ?? (u.ph = Math.random() * 10);
  const T = t + ph;
  u.body.position.y = Math.sin(T * 2.6) * 0.1;
  u.body.rotation.z = Math.sin(T * 1.9) * 0.12;
  u.body.rotation.x = 0.08 + Math.sin(T * 1.3) * 0.06;
  if (!u.customArms) {
    u.armL.rotation.x = Math.sin(T * 4.5) * 0.5 - 0.2;
    u.armR.rotation.x = Math.cos(T * 4.5) * 0.5 - 0.2;
    u.armL.rotation.z = -0.5 - Math.sin(T * 2.2) * 0.2;
    u.armR.rotation.z = 0.5 + Math.cos(T * 2.4) * 0.2;
  }
  // Beine baumeln nach hinten (er schwebt)
  u.legL.rotation.x = 0.3 + Math.sin(T * 3.1) * 0.25;
  u.legR.rotation.x = 0.45 + Math.cos(T * 2.7) * 0.25;
  u.head.rotation.z = Math.sin(T * 1.7) * 0.18;
  u.head.rotation.x = Math.sin(T * 1.1) * 0.08;
}
