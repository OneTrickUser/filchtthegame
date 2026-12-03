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
export function makePeeves() {
  const root = new THREE.Group();
  const skin = std(0xe8c9a8), orange = std(0xff7a1a), purple = std(0x5a2a8a), green = std(0x2a8a3a), yellow = std(0xf0c020);
  const body = new THREE.Group();
  root.add(body);
  // Körper (bunt gestreift)
  const t1 = m(new THREE.SphereGeometry(0.22, 12, 10), purple, 0, 0, 0, body); t1.scale.set(1, 1.15, 0.9);
  m(new THREE.TorusGeometry(0.2, 0.035, 6, 14), orange, 0, 0.06, 0, body).rotation.x = Math.PI / 2;
  m(new THREE.TorusGeometry(0.19, 0.035, 6, 14), green, 0, -0.1, 0, body).rotation.x = Math.PI / 2;
  // Fliege
  const bow = new THREE.Group(); bow.position.set(0, 0.23, 0.13); body.add(bow);
  m(new THREE.ConeGeometry(0.06, 0.1, 4), orange, -0.05, 0, 0, bow).rotation.z = Math.PI / 2;
  m(new THREE.ConeGeometry(0.06, 0.1, 4), orange, 0.05, 0, 0, bow).rotation.z = -Math.PI / 2;
  // Kopf
  const head = new THREE.Group(); head.position.y = 0.42; body.add(head);
  m(new THREE.SphereGeometry(0.17, 14, 12), skin, 0, 0, 0, head).scale.set(1.05, 1, 1);
  eye(head, -0.06, 0.04, 0.13, 0.04, 0x101010);
  eye(head, 0.06, 0.04, 0.13, 0.04, 0x101010);
  // fieses Grinsen
  const grin = m(new THREE.TorusGeometry(0.075, 0.016, 6, 12, Math.PI), std(0x4a0a0a), 0, -0.04, 0.14, head);
  grin.rotation.z = Math.PI;
  m(new THREE.ConeGeometry(0.03, 0.07, 6), skin, 0, 0, 0.18, head).rotation.x = Math.PI / 2;
  // Brauen
  m(new THREE.BoxGeometry(0.06, 0.015, 0.02), std(0x222222), -0.06, 0.1, 0.15, head).rotation.z = -0.4;
  m(new THREE.BoxGeometry(0.06, 0.015, 0.02), std(0x222222), 0.06, 0.1, 0.15, head).rotation.z = 0.4;
  // Schellenhut
  const hat = new THREE.Group(); hat.position.y = 0.12; head.add(hat);
  const tips = [[-1, orange], [1, purple], [0, green]];
  tips.forEach(([d, mat]) => {
    const c = m(new THREE.ConeGeometry(0.07, 0.3, 6), mat, d * 0.1, 0.12, d === 0 ? -0.04 : 0, hat);
    c.rotation.z = -d * 0.8; c.rotation.x = d === 0 ? -0.5 : 0;
    m(new THREE.SphereGeometry(0.03, 6, 5), yellow, d * 0.22, 0.24, d === 0 ? -0.16 : 0, hat);
  });
  m(new THREE.CylinderGeometry(0.17, 0.17, 0.06, 12), yellow, 0, 0, 0, hat);
  // Arme + Beine
  const armL = arm(body, -0.22, 0.12, 0.3, 0.04, purple, skin);
  const armR = arm(body, 0.22, 0.12, 0.3, 0.04, purple, skin);
  armL.rotation.z = -0.6; armR.rotation.z = 0.6;
  const legL = leg(body, -0.08, -0.2, 0.3, 0.045, orange, std(0x8a2a8a));
  const legR = leg(body, 0.08, -0.2, 0.3, 0.045, green, std(0x8a2a8a));
  legL.rotation.x = -0.8; legR.rotation.x = -0.5;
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
  const u = p.userData;
  u.body.position.y = Math.sin(t * 3) * 0.12;
  u.body.rotation.z = Math.sin(t * 2.2) * 0.15;
  u.armL.rotation.x = Math.sin(t * 6) * 0.6;
  u.armR.rotation.x = Math.cos(t * 6) * 0.6;
  u.legL.rotation.x = -0.8 + Math.sin(t * 4) * 0.3;
  u.legR.rotation.x = -0.5 + Math.cos(t * 4) * 0.3;
  u.head.rotation.z = Math.sin(t * 1.7) * 0.2;
}
