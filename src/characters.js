// Figuren aus Grundformen (Low-Poly, früher-2000er-Stil)
import * as THREE from 'three';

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

// ---------------- Filch ----------------
export function makeFilch() {
  const root = new THREE.Group();
  const coat = std(0x4b3727), vest = std(0x6a5436), trousers = std(0x2f2822), shoe = std(0x1b1410, { roughness: 0.5 });
  const skin = std(0xdcbfa2), hair = std(0x8e8b84), shirt = std(0xcfc4ac);
  const hipY = 0.82;
  const legL = leg(root, -0.11, hipY, 0.8, 0.075, trousers, shoe);
  const legR = leg(root, 0.11, hipY, 0.8, 0.075, trousers, shoe);

  // Mantelschoß (am Becken, kippt nicht mit dem Oberkörper)
  const skirt = lathe([[0.2, 0.08], [0.25, -0.15], [0.3, -0.38], [0.33, -0.52]], coat, 14);
  skirt.material = coat.clone(); skirt.material.side = THREE.DoubleSide;
  skirt.position.y = hipY;
  root.add(skirt);

  const body = new THREE.Group();
  body.position.y = hipY;
  root.add(body);
  const torso = new THREE.Group();
  torso.rotation.x = 0.32; // Buckel
  body.add(torso);
  const tor = lathe([[0.21, 0], [0.24, 0.18], [0.25, 0.36], [0.23, 0.48], [0.15, 0.6], [0.07, 0.64], [0, 0.65]], coat, 14);
  torso.add(tor);
  // Buckel
  m(new THREE.SphereGeometry(0.2, 10, 8), coat, 0, 0.46, -0.08, torso).scale.set(1.1, 0.8, 0.9);
  // Weste + Hemdkragen
  m(new THREE.BoxGeometry(0.2, 0.36, 0.06), vest, 0, 0.32, 0.215, torso);
  m(new THREE.BoxGeometry(0.1, 0.12, 0.05), shirt, 0, 0.53, 0.19, torso);
  for (let i = 0; i < 3; i++) m(new THREE.SphereGeometry(0.012, 6, 4), std(0xb09040, { metalness: 0.7 }), 0, 0.2 + i * 0.09, 0.25, torso);
  // Kopf
  const head = new THREE.Group();
  head.position.set(0, 0.7, 0.1);
  head.rotation.x = -0.25;
  head.scale.setScalar(1.22);
  torso.add(head);
  m(new THREE.CylinderGeometry(0.055, 0.06, 0.12, 8), skin, 0, -0.04, 0, head);
  const skull = m(new THREE.SphereGeometry(0.13, 14, 12), skin, 0, 0.11, 0.01, head);
  skull.scale.set(0.95, 1.15, 1.05);
  // Hängebacken
  m(new THREE.SphereGeometry(0.06, 8, 6), skin, -0.07, 0.03, 0.06, head);
  m(new THREE.SphereGeometry(0.06, 8, 6), skin, 0.07, 0.03, 0.06, head);
  // Nase
  const nose = m(new THREE.ConeGeometry(0.03, 0.09, 6), std(0xd4a88c), 0, 0.09, 0.15, head);
  nose.rotation.x = Math.PI / 2;
  // Glubschaugen
  eye(head, -0.047, 0.14, 0.105, 0.03, 0x6a5a2a);
  eye(head, 0.047, 0.14, 0.105, 0.03, 0x6a5a2a);
  // dunkle Augenringe + Brauen
  m(new THREE.BoxGeometry(0.05, 0.012, 0.02), std(0x5a5550), -0.047, 0.18, 0.12, head).rotation.z = 0.2;
  m(new THREE.BoxGeometry(0.05, 0.012, 0.02), std(0x5a5550), 0.047, 0.18, 0.12, head).rotation.z = -0.2;
  // Mund (missmutig)
  m(new THREE.BoxGeometry(0.07, 0.01, 0.02), std(0x6a3a30), 0, 0.035, 0.125, head).rotation.z = 0.08;
  // Ohren
  m(new THREE.SphereGeometry(0.03, 6, 5), skin, -0.125, 0.11, 0, head).scale.set(0.5, 1, 0.8);
  m(new THREE.SphereGeometry(0.03, 6, 5), skin, 0.125, 0.11, 0, head).scale.set(0.5, 1, 0.8);
  // strähniges graues Haar (Glatze oben)
  const hairCap = m(new THREE.SphereGeometry(0.138, 14, 10, Math.PI * 0.3, Math.PI * 1.4, Math.PI * 0.32, Math.PI * 0.4), hair, 0, 0.11, -0.005, head);
  hairCap.scale.set(1, 1.15, 1.08);
  for (let i = 0; i < 16; i++) {
    const a = Math.PI * 0.25 + (i / 15) * Math.PI * 1.5;
    const len = 0.18 + (i % 3) * 0.05;
    const s = m(new THREE.CylinderGeometry(0.012, 0.004, len, 4), hair, Math.sin(a) * 0.125, 0.1 - len / 2 + 0.05, Math.cos(a) * 0.12 - 0.01, head);
    s.rotation.z = Math.sin(a) * 0.15;
    s.rotation.x = Math.cos(a) * -0.15;
  }
  // Arme
  const armL = arm(torso, -0.27, 0.52, 0.58, 0.06, coat, skin);
  const armR = arm(torso, 0.27, 0.52, 0.58, 0.06, coat, skin);
  armL.rotation.z = -0.08; armR.rotation.z = 0.08;

  // Laterne
  const lantern = new THREE.Group();
  const brass = std(0x8a6a2a, { metalness: 0.7, roughness: 0.4 });
  m(new THREE.CylinderGeometry(0.004, 0.004, 0.1, 4), brass, 0, -0.05, 0, lantern);
  m(new THREE.ConeGeometry(0.07, 0.06, 6), brass, 0, -0.12, 0, lantern);
  const glass = new THREE.Mesh(new THREE.CylinderGeometry(0.055, 0.055, 0.13, 6), new THREE.MeshStandardMaterial({ color: 0xffd27a, emissive: 0xffa030, emissiveIntensity: 1.4, transparent: true, opacity: 0.85 }));
  glass.position.y = -0.22; lantern.add(glass);
  m(new THREE.CylinderGeometry(0.07, 0.07, 0.02, 6), brass, 0, -0.295, 0, lantern);
  lantern.position.y = -0.62;
  armR.add(lantern);
  const lanternLight = new THREE.PointLight(0xffb050, 0, 8, 1.8);
  lanternLight.position.y = -0.2;
  lantern.add(lanternLight);

  root.userData = {
    kind: 'filch', legL, legR, armL, armR, body, torso, head, phase: 0, idleT: 0,
    lantern, lanternLight, stride: 5.0, limp: true,
  };
  return root;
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

// ---------------- Schüler (z. B. die Zwillinge) ----------------
export function makeStudent(o = {}) {
  const root = new THREE.Group();
  const robe = std(0x18181c), trim = std(o.house1 ?? 0x8a1414), gold = std(o.house2 ?? 0xd4a640);
  const skin = std(o.skin ?? 0xf0caa8), hair = std(o.hair ?? 0xc0501a), trousers = std(0x2a2a30), shoe = std(0x111111, { roughness: 0.5 });
  const s = o.scale ?? 1;
  const hipY = 0.82;
  const legL = leg(root, -0.1, hipY, 0.8, 0.07, trousers, shoe);
  const legR = leg(root, 0.1, hipY, 0.8, 0.07, trousers, shoe);
  const skirt = lathe([[0.2, 0.1], [0.27, -0.25], [0.32, -0.62]], robe, 14);
  skirt.material = robe.clone(); skirt.material.side = THREE.DoubleSide;
  skirt.position.y = hipY;
  root.add(skirt);
  const trimRing = m(new THREE.TorusGeometry(0.32, 0.015, 4, 16), trim, 0, hipY - 0.62, 0, root);
  trimRing.rotation.x = Math.PI / 2;
  const body = new THREE.Group(); body.position.y = hipY; root.add(body);
  const torso = new THREE.Group(); body.add(torso);
  torso.add(lathe([[0.2, 0], [0.23, 0.2], [0.24, 0.38], [0.2, 0.5], [0.1, 0.58], [0, 0.6]], robe, 14));
  // Hemd + Krawatte (Hausfarben)
  m(new THREE.BoxGeometry(0.14, 0.3, 0.04), std(0xeeeeee), 0, 0.38, 0.2, torso);
  m(new THREE.BoxGeometry(0.04, 0.26, 0.05), trim, 0, 0.36, 0.215, torso);
  // Schal
  const scarf = m(new THREE.TorusGeometry(0.1, 0.045, 6, 12), trim, 0, 0.56, 0.02, torso);
  scarf.rotation.x = Math.PI / 2;
  for (let i = 0; i < 4; i++) m(new THREE.BoxGeometry(0.08, 0.06, 0.03), i % 2 ? gold : trim, -0.08, 0.48 - i * 0.06, 0.18, torso);
  // Kopf
  const head = new THREE.Group(); head.position.set(0, 0.66, 0.02); torso.add(head);
  m(new THREE.SphereGeometry(0.125, 14, 12), skin, 0, 0.08, 0, head).scale.set(0.95, 1.1, 1);
  eye(head, -0.042, 0.1, 0.1, 0.022, 0x3a5a8a);
  eye(head, 0.042, 0.1, 0.1, 0.022, 0x3a5a8a);
  m(new THREE.ConeGeometry(0.02, 0.05, 5), skin, 0, 0.07, 0.125, head).rotation.x = Math.PI / 2;
  const smile = m(new THREE.TorusGeometry(0.035, 0.008, 4, 10, Math.PI), std(0x8a3a3a), 0, 0.03, 0.11, head);
  smile.rotation.z = Math.PI;
  // Sommersprossen
  for (let i = 0; i < 6; i++) m(new THREE.SphereGeometry(0.005, 4, 3), std(0xb06a40), (i % 3 - 1) * 0.03 + (i > 2 ? 0 : 0.0), 0.06 + (i > 2 ? 0.01 : 0), 0.118, head);
  // Haare (wuschelig)
  const hc = m(new THREE.SphereGeometry(0.135, 12, 10, 0, Math.PI * 2, 0, Math.PI * 0.55), hair, 0, 0.1, -0.01, head);
  hc.scale.set(1.02, 1.15, 1.1);
  for (let i = 0; i < 7; i++) {
    const a = (i / 7) * Math.PI * 2;
    m(new THREE.SphereGeometry(0.045, 6, 5), hair, Math.sin(a) * 0.1, 0.2 + (i % 2) * 0.02, Math.cos(a) * 0.08 - 0.02, head);
  }
  m(new THREE.BoxGeometry(0.2, 0.05, 0.06), hair, 0, 0.19, 0.1, head).rotation.x = 0.4;
  const armL = arm(torso, -0.26, 0.48, 0.56, 0.06, robe, skin);
  const armR = arm(torso, 0.26, 0.48, 0.56, 0.06, robe, skin);
  armL.rotation.z = -0.1; armR.rotation.z = 0.1;
  // Zauberstab
  const wand = m(new THREE.CylinderGeometry(0.008, 0.012, 0.3, 5), std(0x3a2414), 0, -0.68, 0.1, armR);
  wand.rotation.x = Math.PI / 2;
  root.scale.setScalar(s);
  root.userData = { kind: 'student', legL, legR, armL, armR, body, torso, head, phase: 0, stride: 5.5, wand };
  return root;
}

// ---------------- Animation ----------------
export function animateHumanoid(ch, speed, dt, t) {
  const u = ch.userData;
  const moving = speed > 0.05;
  u.phase += dt * speed * u.stride;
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
  if (u.kind === 'filch') {
    u.torso.rotation.x = 0.32 + runF * 0.15 + (u.crouch || 0) * 0.35;
    u.torso.rotation.z = moving ? Math.sin(u.phase) * 0.05 : 0;
  }
}

export function animateCat(cat, speed, dt, t) {
  const u = cat.userData;
  u.phase += dt * speed * u.stride;
  const amp = speed > 0.05 ? Math.min(0.8, 0.3 + speed * 0.1) : 0;
  const s = Math.sin(u.phase);
  u.legs[0].rotation.x = s * amp; u.legs[3].rotation.x = s * amp;
  u.legs[1].rotation.x = -s * amp; u.legs[2].rotation.x = -s * amp;
  u.body.position.y = 0.3 + (speed > 0.05 ? Math.abs(Math.cos(u.phase)) * 0.02 : 0);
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
