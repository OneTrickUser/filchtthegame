// Bahnhof (Prolog): Muggel-Halle mit der Absperrung zwischen Gleis 9 und 10, dahinter das magische Gleis mit dem Schulzug.
// Liegt weit draußen (x ≈ 300), damit er das Schloss nicht stört. Wird nur während des Prologs angezeigt.
import * as THREE from 'three';
import * as TX from './textures.js';
import { worldUV } from './world.js';

export const SX = 300; // Mitte des Bahnhofs (x)
export const STATION_BOUNDS = { x0: SX - 6, x1: SX + 11.6, z0: -39.5, z1: 28 };

function signTex(lines, o = {}) {
  const c = document.createElement('canvas'); c.width = o.w || 512; c.height = o.h || 160;
  const x = c.getContext('2d');
  x.fillStyle = o.bg || '#1a2a5a'; x.fillRect(0, 0, c.width, c.height);
  x.strokeStyle = o.border || '#e8e0c8'; x.lineWidth = 8; x.strokeRect(6, 6, c.width - 12, c.height - 12);
  x.fillStyle = o.fg || '#f4f0e0'; x.textAlign = 'center'; x.textBaseline = 'middle';
  lines.forEach((t, i) => {
    let fs = o.fs || 72;
    do { x.font = `bold ${fs}px Georgia, serif`; } while (x.measureText(t).width > c.width - 40 && --fs > 14);
    x.fillText(t, c.width / 2, c.height * (i + 0.5) / lines.length + 4);
  });
  const t = new THREE.CanvasTexture(c); t.colorSpace = THREE.SRGBColorSpace; t.anisotropy = 4;
  return t;
}

export function buildStation(G) {
  const W = G.W, M = W.M;
  const grp = new THREE.Group();
  grp.visible = false;
  G.scene.add(grp);
  const S = { group: grp, spots: {}, steam: [] };

  const brickT = TX.blockTexture({ palette: ['#8a3a28', '#9a4430', '#7a3222', '#a24a34', '#86402c'], mortar: '#b8ac98', seed: 77, rowH: 32, minW: 64, maxW: 72, gap: 3 });
  const mat = (t, scale, o = {}) => { const m = new THREE.MeshStandardMaterial({ map: t.map, bumpMap: t.bump, bumpScale: 2, roughness: 0.9, ...o }); m.userData.scale = scale; return m; };
  const brick = mat(brickT, 3);
  const platT = TX.blockTexture({ palette: ['#8c8a84', '#96938c', '#85827c', '#9c9890'], mortar: '#4a4844', seed: 79, tiles: true, rowH: 128, gap: 3 });
  const plat = mat(platT, 3);
  const gravel = new THREE.MeshStandardMaterial({ map: TX.gravelTexture(19), roughness: 1 }); gravel.userData.scale = 2;
  const red = new THREE.MeshStandardMaterial({ color: 0x8a1212, roughness: 0.45, metalness: 0.25 });
  const black = new THREE.MeshStandardMaterial({ color: 0x18181a, roughness: 0.5, metalness: 0.4 });
  const glass = new THREE.MeshStandardMaterial({ color: 0x2a3a48, roughness: 0.15, metalness: 0.5, emissive: 0x3a2a12, emissiveIntensity: 0.6 });
  const cream = new THREE.MeshStandardMaterial({ color: 0xe8dcc0, roughness: 0.7 });
  const yellow = new THREE.MeshStandardMaterial({ color: 0xd8b830, roughness: 0.8 });
  const gold = M.gold, iron = M.iron;

  const add = (m) => { m.receiveShadow = true; if (m.castShadow === undefined || m.castShadow !== false) m.castShadow = true; grp.add(m); return m; };
  function box(x, y, z, w, h, d, m, o = {}) {
    const g = new THREE.BoxGeometry(w, h, d);
    g.translate(x, y + h / 2, z);
    if (o.uv !== false) worldUV(g, o.s || (Array.isArray(m) ? m[0] : m).userData.scale || 2);
    const me = new THREE.Mesh(g, m);
    me.castShadow = o.cast !== false; me.receiveShadow = true; grp.add(me);
    if (o.collide !== false && y < 1.9) W.colliders.push({ minX: x - w / 2, maxX: x + w / 2, minZ: z - d / 2, maxZ: z + d / 2, top: y + h, bottom: y });
    if (o.cam) W.camBlockers.push(me);
    return me;
  }
  function plane(x, y, z, w, h, m, ry = 0, rx = 0) {
    const me = new THREE.Mesh(new THREE.PlaneGeometry(w, h), m);
    me.position.set(x, y, z); me.rotation.set(rx, ry, 0, 'YXZ'); grp.add(me); return me;
  }
  const solid = (minX, maxX, minZ, maxZ, top = 9) => W.colliders.push({ minX, maxX, minZ, maxZ, top, bottom: -2 });

  // ================= Muggel-Halle (Süden) =================
  const hz0 = 12, hz1 = 30;
  { const g = new THREE.PlaneGeometry(24, hz1 - hz0); g.rotateX(-Math.PI / 2); g.translate(SX, 0, (hz0 + hz1) / 2); worldUV(g, 3); const m = new THREE.Mesh(g, plat); m.receiveShadow = true; grp.add(m); }
  box(SX - 12.5, 0, (hz0 + hz1) / 2, 1, 7, hz1 - hz0 + 2, brick, { cam: true, collide: false }); solid(SX - 13, SX - 12, hz0, hz1);
  box(SX + 12.5, 0, (hz0 + hz1) / 2, 1, 7, hz1 - hz0 + 2, brick, { cam: true, collide: false }); solid(SX + 12, SX + 13, hz0, hz1);
  box(SX, 0, hz1 + 0.5, 26, 7, 1, brick, { cam: true, collide: false }); solid(SX - 13, SX + 13, hz1, hz1 + 1);
  // Bahnsteigkanten links/rechts (Muggel-Gleise) mit gelber Linie
  for (const sx of [-1, 1]) {
    const g = new THREE.PlaneGeometry(0.25, hz1 - hz0 - 1); g.rotateX(-Math.PI / 2); g.translate(SX + sx * 10.6, 0.012, (hz0 + hz1) / 2 + 0.5);
    grp.add(new THREE.Mesh(g, yellow));
    // Vordach an der Seite
    box(SX + sx * 10, 5.2, (hz0 + hz1) / 2, 5, 0.25, hz1 - hz0, iron, { collide: false, uv: false });
    for (let z = hz0 + 2; z < hz1; z += 5) box(SX + sx * 8, 0, z, 0.25, 5.2, 0.25, iron, { uv: false });
  }
  // Die Absperrung: dicke Ziegelwand zwischen den Hallen, mit Pfeiler für Gleis 9 und 10
  box(SX, 0, 10.75, 26, 7, 2.5, brick, { cam: true, collide: false }); solid(SX - 13, SX + 13, 9.5, 12);
  for (const [dx, n] of [[-2.6, '9'], [2.6, '10']]) {
    box(SX + dx, 0, 12.25, 1.3, 6.2, 0.5, brick, { collide: false });
    const sg = plane(SX + dx, 4.6, 12.52, 1.0, 1.0, new THREE.MeshStandardMaterial({ map: signTex([n], { w: 256, h: 256, fs: 170 }) }));
    sg.rotation.y = 0;
  }
  plane(SX, 5.6, 12.02, 4, 0.8, new THREE.MeshStandardMaterial({ map: signTex(['Gleis 9   |   Gleis 10'], { h: 100, fs: 56 }) }));
  S.spots.barrier = new THREE.Vector3(SX, 0, 12.6);
  S.spots.muggleStart = new THREE.Vector3(SX + 0.6, 0, 25);
  // Gepäckwagen mit Filchs Koffer (Start)
  {
    const tx = SX + 1.9, tz = 24.5;
    box(tx, 0.35, tz, 0.9, 0.08, 1.5, iron, { uv: false, collide: false });
    for (const [a, b] of [[-0.4, -0.65], [0.4, -0.65], [-0.4, 0.65], [0.4, 0.65]]) { const wh = new THREE.Mesh(new THREE.CylinderGeometry(0.12, 0.12, 0.06, 12), black); wh.rotation.z = Math.PI / 2; wh.position.set(tx + a, 0.12, tz + b); add(wh); }
    box(tx, 0.35, tz + 0.75, 0.9, 0.9, 0.06, iron, { uv: false, collide: false });
    box(tx, 0.43, tz - 0.1, 0.75, 0.45, 1.1, M.darkWood, { collide: false });
    W.colliders.push({ minX: tx - 0.5, maxX: tx + 0.5, minZ: tz - 0.8, maxZ: tz + 0.8, top: 1.0, bottom: 0 });
  }
  // Bänke und eine Uhr
  for (const z of [17, 22]) { box(SX - 9, 0.45, z, 0.6, 0.08, 2, M.wood, { collide: false }); box(SX - 9.25, 0.5, z, 0.08, 0.5, 2, M.wood, { collide: false }); W.colliders.push({ minX: SX - 9.35, maxX: SX - 8.7, minZ: z - 1, maxZ: z + 1, top: 0.9, bottom: 0 }); }
  { const clk = new THREE.Mesh(new THREE.CylinderGeometry(0.6, 0.6, 0.12, 24), cream); clk.rotation.x = Math.PI / 2; clk.position.set(SX, 4.4, 12.1); add(clk); }

  // ================= Magisches Gleis (Norden) =================
  const pz0 = -40, pz1 = 9.5, px0 = SX - 6, px1 = SX + 12;
  { const g = new THREE.PlaneGeometry(px1 - px0, pz1 - pz0); g.rotateX(-Math.PI / 2); g.translate((px0 + px1) / 2, 0, (pz0 + pz1) / 2); worldUV(g, 3); const m = new THREE.Mesh(g, plat); m.receiveShadow = true; grp.add(m); }
  // Bahnsteigkante + Gleisbett
  box(px0 + 0.15, -1.1, (pz0 + pz1) / 2, 0.3, 1.1, pz1 - pz0, M.grey, { collide: false });
  { const g = new THREE.PlaneGeometry(0.3, pz1 - pz0); g.rotateX(-Math.PI / 2); g.translate(px0 + 0.5, 0.012, (pz0 + pz1) / 2); grp.add(new THREE.Mesh(g, yellow)); }
  { const g = new THREE.PlaneGeometry(14, 80); g.rotateX(-Math.PI / 2); g.translate(px0 - 7, -1.1, -15); worldUV(g, 2); const m = new THREE.Mesh(g, gravel); m.receiveShadow = true; grp.add(m); }
  for (const dx of [-0.72, 0.72]) box(SX - 8.3 + dx, -1.1, -15, 0.12, 0.18, 80, iron, { collide: false, uv: false, cast: false });
  for (let z = -54; z < 24; z += 0.9) box(SX - 8.3, -1.1, z, 2.2, 0.08, 0.25, M.darkWood, { collide: false, cast: false });
  // Außenmauern (Westen hinter den Gleisen, Osten, Norden-Ende weit weg)
  box(SX - 16, -1.1, -15, 1, 10, 82, brick, { collide: false }); solid(SX - 16.5, SX - 15.5, -56, 25);
  box(px1 + 0.5, 0, (pz0 + pz1) / 2, 1, 8, pz1 - pz0, brick, { cam: true, collide: false }); solid(px1, px1 + 1, pz0, pz1);
  for (let z = pz0 + 4; z < pz1 - 2; z += 7) { // Blindbögen in der Ostwand
    box(px1 - 0.1, 0, z, 0.2, 3.6, 2.4, M.recess, { collide: false, uv: false });
    box(px1 - 0.15, 3.6, z, 0.3, 0.35, 3.0, M.light, { collide: false });
  }
  box((px0 + px1 + 1) / 2, 0, pz0 - 0.5, px1 - px0 + 1, 8, 1, brick, { cam: true, collide: false }); solid(px0, px1 + 1, pz0 - 1, pz0);
  box(SX - 1.5, -1.1, -56.5, 31, 11, 1, brick, { collide: false });
  // Vordach über dem Bahnsteig mit Säulen
  box(SX + 8.6, 5.4, (pz0 + pz1) / 2, 7, 0.25, pz1 - pz0, iron, { collide: false, uv: false });
  for (let z = pz0 + 3; z < pz1; z += 6) for (const x of [SX + 5.3]) {
    box(x, 0, z, 0.3, 5.4, 0.3, iron, { uv: false });
    box(x, 0, z, 0.55, 0.4, 0.55, iron, { uv: false, collide: false });
  }
  // Schild über dem Durchgang
  plane(SX, 4.3, 9.48, 3.6, 0.9, new THREE.MeshStandardMaterial({ map: signTex(['Gleis 9¾'], { bg: '#7a1414', border: '#e0b84a', fg: '#f0d890', h: 120, fs: 80 }) }), Math.PI);
  plane(SX + 6, 4.6, 9.48, 2.4, 0.6, new THREE.MeshStandardMaterial({ map: signTex(['Abfahrt 11 Uhr'], { bg: '#1a1a1a', border: '#d0b060', fg: '#f0e0b0', h: 120, fs: 64 }) }), Math.PI);

  // ================= Der Zug =================
  const tx = SX - 7.7; // Mitte des Zuges (Lücke zur Bahnsteigkante < Katzenbreite)
  const doors = [];
  function carriage(z0, z1, o = {}) {
    const L = z1 - z0, zc = (z0 + z1) / 2;
    box(tx, -0.75, zc, 3.0, 3.6, L, red, { collide: false, uv: false });
    const roof = new THREE.Mesh(new THREE.CylinderGeometry(1.75, 1.75, L, 20, 1, false, -Math.PI / 2, Math.PI), black);
    roof.rotation.x = Math.PI / 2; roof.scale.set(0.88, 1, 0.22); roof.position.set(tx, 2.85, zc); add(roof);
    box(tx, 1.95, zc, 3.04, 0.08, L - 0.2, gold, { collide: false, uv: false });
    box(tx, -0.95, zc, 2.6, 0.25, L - 1, black, { collide: false, uv: false });
    for (const wz of [z0 + 2.2, z1 - 2.2]) for (const dx of [-0.6, 0.6]) {
      const wh = new THREE.Mesh(new THREE.CylinderGeometry(0.42, 0.42, 0.12, 16), black); wh.rotation.z = Math.PI / 2; wh.position.set(tx + dx * 1.2, -0.7, wz + dx); add(wh);
    }
    // Fenster auf der Bahnsteigseite + Türen
    const side = tx + 1.505;
    const nWin = Math.floor((L - 3) / 1.6);
    for (let i = 0; i < nWin; i++) {
      const wz = z0 + 1.5 + (i + 0.5) * ((L - 3) / nWin);
      if (o.doorsAt && o.doorsAt.some((d) => Math.abs(d - wz) < 0.9)) continue;
      if (o.van) continue;
      plane(side, 1.35, wz, 0.95, 0.8, glass, Math.PI / 2);
      box(side - 0.02, 0.9, wz, 0.04, 0.06, 1.05, gold, { collide: false, uv: false, cast: false });
    }
    for (const dz of o.doorsAt || []) {
      plane(side + 0.005, 0.7, dz, 1.0, 2.0, o.van ? M.darkWood : new THREE.MeshStandardMaterial({ color: 0x6a0e0e, roughness: 0.5 }), Math.PI / 2);
      const h = new THREE.Mesh(new THREE.SphereGeometry(0.05, 8, 6), gold); h.position.set(side + 0.04, 1.1, dz + 0.35); add(h);
      if (!o.van) plane(side + 0.01, 1.4, dz, 0.5, 0.45, glass, Math.PI / 2);
      doors.push(new THREE.Vector3(px0 + 0.45, 0, dz));
    }
    W.colliders.push({ minX: tx - 1.5, maxX: tx + 1.52, minZ: z0, maxZ: z1, top: 4, bottom: -2 });
  }
  carriage(-2.5, 9.2, { doorsAt: [-1, 7.7] });
  carriage(-16, -3, { van: true, doorsAt: [-9.5] });
  carriage(-36, -16.5, { doorsAt: [-34.5, -26, -18] });
  // Kupplungen
  for (const z of [-2.75, -16.25]) box(tx, -0.5, z, 0.5, 0.5, 0.5, black, { collide: false, uv: false });
  W.colliders.push({ minX: tx - 1.5, maxX: tx + 1.52, minZ: -36.5, maxZ: 9.2, top: 4, bottom: -2 });
  // Lok
  {
    const z0 = -52, z1 = -36.8, L = z1 - z0;
    box(tx, -0.8, (z0 + z1) / 2, 2.8, 0.7, L, black, { collide: false, uv: false });
    const boiler = new THREE.Mesh(new THREE.CylinderGeometry(1.15, 1.15, 9, 24), red); boiler.rotation.x = Math.PI / 2; boiler.position.set(tx, 0.95, z0 + 5); add(boiler);
    for (const bz of [z0 + 1.5, z0 + 4, z0 + 7]) { const ring = new THREE.Mesh(new THREE.CylinderGeometry(1.18, 1.18, 0.12, 24), gold); ring.rotation.x = Math.PI / 2; ring.position.set(tx, 0.95, bz); add(ring); }
    const front = new THREE.Mesh(new THREE.CylinderGeometry(1.15, 1.15, 0.2, 24), black); front.rotation.x = Math.PI / 2; front.position.set(tx, 0.95, z0 + 0.45); add(front);
    const stack = new THREE.Mesh(new THREE.CylinderGeometry(0.32, 0.25, 1.6, 14), black); stack.position.set(tx, 2.6, z0 + 1.8); add(stack);
    const dome = new THREE.Mesh(new THREE.SphereGeometry(0.42, 14, 10, 0, Math.PI * 2, 0, Math.PI / 2), gold); dome.position.set(tx, 2.05, z0 + 5); add(dome);
    box(tx, -0.45, z1 - 2.8, 3.0, 3.4, 5.4, red, { collide: false, uv: false });
    const cab = new THREE.Mesh(new THREE.CylinderGeometry(1.75, 1.75, 5.6, 20, 1, false, -Math.PI / 2, Math.PI), black);
    cab.rotation.x = Math.PI / 2; cab.scale.set(0.9, 1, 0.2); cab.position.set(tx, 2.95, z1 - 2.8); add(cab);
    plane(tx + 1.505, 1.6, z1 - 2.2, 0.9, 0.8, glass, Math.PI / 2);
    for (let i = 0; i < 3; i++) for (const dx of [-0.6, 0.6]) { const wh = new THREE.Mesh(new THREE.CylinderGeometry(0.7, 0.7, 0.14, 20), red); wh.rotation.z = Math.PI / 2; wh.position.set(tx + dx * 1.25, -0.4, z0 + 3 + i * 1.9); add(wh); }
    W.colliders.push({ minX: tx - 1.5, maxX: tx + 1.52, minZ: z0, maxZ: z1, top: 4, bottom: -2 });
    S.chimney = new THREE.Vector3(tx, 3.5, z0 + 1.8);
  }
  // Dampf
  { const st = TX.glowTexture(235, 235, 240);
    for (let i = 0; i < 14; i++) {
      const sp = new THREE.Sprite(new THREE.SpriteMaterial({ map: st, transparent: true, depthWrite: false, opacity: 0.5 }));
      sp.userData.ph = i / 14; grp.add(sp); S.steam.push(sp);
    } }
  S.doors = doors;
  S.vanDoor = new THREE.Vector3(px0 + 0.45, 0, -9.5);
  S.boardDoor = new THREE.Vector3(px0 + 0.45, 0, -26);

  // ================= Hindernisse fürs Tutorial =================
  const caseCols = [0x6a3a1a, 0x2a3a5a, 0x5a1a1a, 0x3a4a2a, 0x7a5a2a, 0x4a2a4a];
  const caseMats = caseCols.map((c) => new THREE.MeshStandardMaterial({ color: c, roughness: 0.7 }));
  const suitcase = (x, y, z, w, h, d, k, collide = true) => {
    const m = box(x, y, z, w, h, d, caseMats[k % caseMats.length], { uv: false, collide });
    box(x, y + h * 0.48, z, w + 0.02, 0.05, d + 0.02, M.darkWood, { uv: false, collide: false, cast: false });
    return m;
  };
  // 1) Reihe umgefallener Koffer quer über den Bahnsteig -> drüberspringen
  { let k = 0; for (let x = px0 + 0.9; x < px1 - 0.2; x += 1.15) suitcase(x, 0, 1.0 + (k % 2) * 0.08, 1.05, 0.72, 0.7, k++); }
  S.spots.jumpRow = 1.0;
  // 2) Kofferberg (1,7 m) mit Filchs Truhe obendrauf -> hochziehen
  {
    const cx = SX + 4, cz = -5.5;
    suitcase(cx, 0, cz, 2.2, 0.85, 2.2, 1); suitcase(cx + 0.05, 0.85, cz - 0.05, 2.1, 0.85, 2.1, 4);
    W.colliders.push({ minX: cx - 1.1, maxX: cx + 1.1, minZ: cz - 1.1, maxZ: cz + 1.1, top: 1.7, bottom: 0 });
    S.spots.stack = new THREE.Vector3(cx, 1.7, cz);
  }
  // 3) Kistenstapel mit enger Lücke (nur die Katze passt durch) und einem Winkel dahinter
  {
    const x0 = px1 - 4.2, x1 = px1, z0 = -20.5, z1 = -14.5, H = 2.6;
    const crate = (x, z, w, d) => { box(x, 0, z, w, H, d, M.wood, { collide: false }); W.colliders.push({ minX: x - w / 2, maxX: x + w / 2, minZ: z - d / 2, maxZ: z + d / 2, top: H, bottom: 0 }); };
    const gapX = x0 + 1.6, gw = 0.5;
    crate((x0 + gapX - gw / 2) / 2, z1, gapX - gw / 2 - x0, 0.8);            // Vorderseite links der Lücke
    crate((gapX + gw / 2 + x1) / 2, z1, x1 - gapX - gw / 2, 0.8);            // Vorderseite rechts der Lücke
    crate(x0 + 0.4, (z0 + z1) / 2, 0.8, z1 - z0);                             // Westseite
    crate((x0 + x1) / 2, z0, x1 - x0, 0.8);                                   // Nordseite
    box((x0 + x1) / 2, H, (z0 + z1) / 2, x1 - x0, 0.15, z1 - z0, M.darkWood, { collide: false }); // Plane obendrauf
    W.colliders.push({ minX: x0, maxX: x1, minZ: z0, maxZ: z1, top: H + 0.15, bottom: H });
    S.spots.nookGap = new THREE.Vector3(gapX, 0, z1 + 0.9);
    S.spots.keys = new THREE.Vector3((x0 + x1) / 2 + 0.6, 0, (z0 + z1) / 2);
  }
  // 4) Deckung für das Anschleichen
  suitcase(SX + 2.2, 0, -22.5, 1.4, 1.3, 0.9, 2); suitcase(SX + 6.5, 0, -25.5, 1.2, 1.25, 1.0, 5);
  S.spots.sneakStart = new THREE.Vector3(SX + 3, 0, -19.5);
  S.spots.bomber = new THREE.Vector3(SX + 4, 0, -31);
  S.spots.magicStart = new THREE.Vector3(SX, 0, 7.6);

  // ================= Dampf-Animation =================
  S.update = (dt, t) => {
    if (!grp.visible) return;
    for (const sp of S.steam) {
      const k = ((t * 0.18 + sp.userData.ph) % 1 + 1) % 1;
      sp.position.set(S.chimney.x + Math.sin(k * 9 + sp.userData.ph * 20) * 0.4 * k + k * 2.5, S.chimney.y + k * 7, S.chimney.z + k * 6);
      sp.scale.setScalar(0.8 + k * 4.5);
      sp.material.opacity = 0.55 * (1 - k);
    }
  };
  W.station = S;
  return S;
}
