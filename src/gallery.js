// Figuren-Galerie: Raum hinter einer Tür im Korridor, in dem alle Figuren aus der Figurenliste stehen.
// Jede Figur bekommt eine eigene Leerlauf-Animation (Art, Tempo und Zeitversatz verschieden).
import * as THREE from 'three';
import { makeChar, animateHumanoid } from './characters.js';
import { ROSTER } from './roster.js';

const IDLES = ['look', 'arms', 'wand', 'sway', 'tap', 'hips', 'scratch', 'look', 'wand', 'arms'];
// Erwachsene mit weiten Ärmeln: keine Gesten mit hoch erhobenem Arm
const IDLES_ADULT = ['look', 'arms', 'sway', 'tap', 'hips', 'look', 'sway', 'arms'];

function plaque(name, year) {
  const c = document.createElement('canvas'); c.width = 320; c.height = 96;
  const x = c.getContext('2d');
  const g = x.createLinearGradient(0, 0, 0, 96); g.addColorStop(0, '#e8cf8a'); g.addColorStop(1, '#b8954a');
  x.fillStyle = g; x.fillRect(0, 0, 320, 96);
  x.strokeStyle = '#5a3a10'; x.lineWidth = 6; x.strokeRect(3, 3, 314, 90);
  x.fillStyle = '#3a240a'; x.textAlign = 'center';
  x.font = 'bold 38px Georgia, serif'; x.fillText(name, 160, 52);
  x.font = 'italic 20px Georgia, serif'; x.fillText('ab Jahr ' + year, 160, 80);
  const t = new THREE.CanvasTexture(c); t.colorSpace = THREE.SRGBColorSpace; t.anisotropy = 4;
  return t;
}

export function setupGallery(G) {
  const W = G.W, D = W.galleryDoor, R = W.galleryRoom;
  if (!D || !R) return null;
  const scene = G.scene;
  const S = { open: false, built: false, chars: [], group: new THREE.Group(), building: false };
  S.group.visible = false;
  scene.add(S.group);

  // --- Tür (dreht sich an der Angel in den Raum) ---
  const hinge = new THREE.Group();
  hinge.position.set(4.5, 0, D.z + D.w / 2);
  const wood = W.M.darkWood;
  const leaf = new THREE.Mesh(new THREE.BoxGeometry(0.12, D.h - 0.05, D.w - 0.08), wood);
  leaf.position.set(0, (D.h - 0.05) / 2, -(D.w - 0.08) / 2); leaf.castShadow = leaf.receiveShadow = true;
  hinge.add(leaf);
  for (const y of [0.5, 1.4, 2.2]) {
    const band = new THREE.Mesh(new THREE.BoxGeometry(0.14, 0.08, D.w - 0.2), W.M.iron);
    band.position.set(0, y, -(D.w - 0.08) / 2); hinge.add(band);
  }
  for (const sx of [-1, 1]) {
    const knob = new THREE.Mesh(new THREE.SphereGeometry(0.06, 10, 8), W.M.gold);
    knob.position.set(sx * 0.1, 1.2, -(D.w - 0.3)); hinge.add(knob);
  }
  scene.add(hinge);
  W.camBlockers.push(leaf);
  const doorCol = { minX: 4.0, maxX: 5.0, minZ: D.z - D.w / 2, maxZ: D.z + D.w / 2, top: D.h, bottom: 0 };
  W.colliders.push(doorCol);

  // --- Licht im Raum (bleibt immer in der Szene, damit keine Shader neu gebaut werden müssen) ---
  const lights = [];
  for (const z of [(R.Z0 + R.Z1) / 2]) { // nur eine Lampe: jedes Licht kostet überall Rechenzeit
    const l = new THREE.PointLight(0xffd8a0, 0, 20, 1.2); l.position.set((R.X0 + R.X1) / 2 + 1, 4.3, z); scene.add(l); lights.push(l);
    const lamp = new THREE.Mesh(new THREE.SphereGeometry(0.22, 12, 8), new THREE.MeshBasicMaterial({ color: 0xffe2a8 }));
    lamp.position.copy(l.position); S.group.add(lamp);
  }

  const inRoom = (p) => p.x > R.X0 - 0.2 && p.x < R.X1 && p.z < R.Z0 && p.z > R.Z1;
  const nearDoor = (p) => p.x > -4 && p.x < R.X1 && Math.abs(p.z - D.z) < 14;

  // Tür auf/zu (E an der Tür, von beiden Seiten)
  let it = null, anim = 0;
  const swing = (to, done) => {
    const from = hinge.rotation.y, t0 = G.t, my = ++anim;
    G.updaters.push((g) => {
      if (my !== anim) return false;
      const k = Math.min(1, (g.t - t0) / 0.9), e = k * k * (3 - 2 * k);
      hinge.rotation.y = from + (to - from) * e;
      if (k >= 1 && done) done();
      return k < 1;
    });
  };
  const offer = () => {
    it = G.addInteract({ pos: new THREE.Vector3(4.5, 0, D.z), r: 1.9, actor: 'filch', label: S.open ? 'Tür schließen' : 'Tür öffnen', extra: true, onDone: () => (S.open ? close() : open()) });
  };
  const open = () => {
    if (S.open) return;
    S.open = true;
    G.audio.success && G.audio.success();
    const i = W.colliders.indexOf(doorCol); if (i >= 0) W.colliders.splice(i, 1);
    const i2 = W.camBlockers.indexOf(leaf); if (i2 >= 0) W.camBlockers.splice(i2, 1);
    if (it) G.removeInteract(it);
    swing(-1.75);
    offer();
  };
  const close = () => {
    if (!S.open) return;
    S.open = false;
    if (it) G.removeInteract(it);
    swing(0, () => {
      if (S.open) return;
      if (!W.colliders.includes(doorCol)) W.colliders.push(doorCol);
      if (!W.camBlockers.includes(leaf)) W.camBlockers.push(leaf);
      // wer genau in der Tür steht, wird sanft herausgeschoben
      for (const a of [G.filch, G.cat]) if (a && G.blocked(a.obj.position.x, a.obj.position.z, a.obj.position.y, a.radius, false)) G.unstick(a);
    });
    offer();
  };
  offer();
  S.open_ = open; S.close_ = close;

  // --- Figuren aufstellen (verteilt auf mehrere Bilder, damit nichts ruckelt) ---
  function list() {
    const seen = new Map();
    for (const yr of ROSTER) for (const [name, spec] of yr.chars) if (!seen.has(name)) seen.set(name, { name, spec, year: yr.year });
    return [...seen.values()];
  }
  function build() {
    if (S.building) return;
    S.building = true;
    const all = list();
    const rows = [[], [], []];
    all.forEach((c, i) => rows[Math.min(2, Math.floor(i / Math.ceil(all.length / 3)))].push(c));
    const rowX = [13.9, 15.55, 17.3], rowY = [0, 0.35, 0.7];
    const jobs = [];
    rows.forEach((row, r) => {
      const wOf = (c) => 0.55 + 0.75 * Math.max(1, (c.spec.width || 1) * (c.spec.scale || 1));
      const total = row.reduce((a, c) => a + wOf(c), 0);
      let z = (R.Z0 + R.Z1) / 2 + total / 2;
      row.forEach((c, i) => { const w = wOf(c); z -= w / 2; jobs.push({ c, x: rowX[r] + (i % 2) * 0.12, y: rowY[r], z, idx: jobs.length }); z -= w / 2; });
    });
    let rnd = 12345;
    const rand = () => ((rnd = (rnd * 16807) % 2147483647) / 2147483647);
    G.updaters.push(() => {
      const j = jobs.shift();
      if (!j) { S.built = true; precompile(); return false; }
      const o = makeChar(j.c.spec);
      o.position.set(j.x, j.y, j.z);
      o.rotation.y = -Math.PI / 2 + (rand() - 0.5) * 0.35;
      const u = o.userData;
      const L = j.c.spec.base === 'student' ? IDLES : IDLES_ADULT;
      u.idle = { type: L[j.idx % L.length], rate: 0.75 + rand() * 0.5, ph: rand() * 100 };
      u.noSway = true;
      o.traverse((m) => { if (m.isMesh) { m.castShadow = false; } });
      S.group.add(o);
      // Namensschild auf kleinem Pult
      const pm = new THREE.MeshStandardMaterial({ map: plaque(j.c.name, j.c.year), roughness: 0.5, metalness: 0.2 });
      const pl = new THREE.Mesh(new THREE.PlaneGeometry(0.62, 0.19), pm);
      pl.position.set(j.x - 0.62, j.y + 0.42, j.z); pl.rotation.set(0, -Math.PI / 2, 0); pl.rotateX(-0.5);
      const post = new THREE.Mesh(new THREE.BoxGeometry(0.05, 0.4, 0.05), W.M.darkWood); post.position.set(j.x - 0.6, j.y + 0.2, j.z);
      S.group.add(pl, post);
      W.colliders.push({ minX: j.x - 0.3, maxX: j.x + 0.3, minZ: j.z - 0.3, maxZ: j.z + 0.3, top: j.y + 1.8, bottom: j.y });
      S.chars.push(o);
      return true;
    });
  }

  // Shader und Texturen einmal vorab an die Grafikkarte geben, damit beim ersten Betreten nichts hakt
  function precompile() {
    try {
      const was = S.group.visible; S.group.visible = true;
      G.renderer.compile(G.scene, G.camera);
      S.group.traverse((m) => { if (m.isMesh) for (const mt of [].concat(m.material)) if (mt.map) G.renderer.initTexture(mt.map); });
      S.group.visible = was;
    } catch (e) { /* nicht schlimm */ }
  }
  // Figuren schon im Hintergrund aufbauen (ab dem Titelbild, eine pro Bild), nicht erst beim Öffnen der Tür
  build();

  // --- pro Bild: Sichtbarkeit, Licht, Animation ---
  G.npcs.push({
    update: (dt, t) => {
      const p = G.active.obj.position;
      const vis = inRoom(p) || (hinge.rotation.y < -0.02 && nearDoor(p));
      S.group.visible = vis;
      for (const l of lights) l.intensity = THREE.MathUtils.lerp(l.intensity, vis ? 34 : 0, Math.min(1, dt * 4));
      if (!vis) return;
      for (const o of S.chars) animateHumanoid(o, 0, dt, t);
    },
  });
  G.gallery = S;
  return S;
}
