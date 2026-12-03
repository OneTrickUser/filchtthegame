// Kapitel 1 (Prototyp): "Der erste Abend"
import * as THREE from 'three';
import { makePeeves, makeStudent, animatePeeves, animateHumanoid } from './characters.js';
import { peevesHelper } from './peevesHelper.js';
import { stainTexture } from './textures.js';

const V = (x, y, z) => new THREE.Vector3(x, y, z);

export const CH1_STEPS = ['Ankunft', 'Peeves-Chaos', 'Die Rüstung', 'Die Spur', 'Erwischt!', 'Feierabend'];

function makeStinkbomb() {
  const g = new THREE.Group();
  const b = new THREE.Mesh(new THREE.SphereGeometry(0.17, 12, 10), new THREE.MeshStandardMaterial({ color: 0x6fa83a, roughness: 0.5, emissive: 0x1a3a08 }));
  const f = new THREE.Mesh(new THREE.CylinderGeometry(0.015, 0.015, 0.14, 4), new THREE.MeshStandardMaterial({ color: 0xc8a060 }));
  f.position.y = 0.2;
  const s = new THREE.Mesh(new THREE.SphereGeometry(0.03, 6, 4), new THREE.MeshBasicMaterial({ color: 0xffb030 }));
  s.position.y = 0.28;
  b.castShadow = true;
  g.add(b, f, s);
  return g;
}

function makeMop() {
  const g = new THREE.Group();
  const stick = new THREE.Mesh(new THREE.CylinderGeometry(0.02, 0.02, 1.3, 5), new THREE.MeshStandardMaterial({ color: 0x8a6a40 }));
  stick.position.y = -0.3;
  const head = new THREE.Mesh(new THREE.CylinderGeometry(0.12, 0.18, 0.18, 8), new THREE.MeshStandardMaterial({ color: 0xd8d0b8, roughness: 1 }));
  head.position.y = -0.95;
  g.add(stick, head);
  g.rotation.x = 0.5;
  return g;
}

const SPOTS = [
  { fred: V(-18.7, 1.2, -11.4), george: V(-18.3, 1.2, -13.2), yaw: Math.PI / 2 },
  { fred: V(13.0, 0, 9.6), george: V(12.2, 0, 10.8), yaw: -2.356 },
  { fred: V(-14.5, 0, 17.6), george: V(-13.2, 0, 16.6), yaw: 2.356 },
];

export async function runChapter1(G, startStep = 0) {
  const W = G.W, scene = G.scene, ui = G.ui;

  // Mopp an Filchs Hand
  if (!G.mop && !G.filch.obj.userData.mop) {
    G.mop = makeMop();
    G.mop.visible = false;
    G.filch.obj.userData.armR.userData.hand.add(G.mop);
  }

  // Ritterrüstung im Korridor
  const armor = W.makeArmor();
  armor.position.copy(W.spots.brokenArmor); armor.rotation.y = Math.PI / 2;
  scene.add(armor);
  W.colliders.push({ minX: -3.8, maxX: -2.8, minZ: -42.5, maxZ: -41.5, top: 2.2, bottom: 0 });

  // Sammelobjekte: liegengebliebene Stinkbomben
  const sbSpots = [V(-12, 0, -16), V(12, 0, -14), V(-2, 0, 10), V(16, 0, 16), V(-17, 1.2, -18), V(6, 0, 4), V(0, 0, -30), V(2.5, 0, -56), V(-18, 1.2, 2), V(18.5, 0, -18)];
  sbSpots.forEach((p, i) => G.addPickup('c1_sb_' + i, makeStinkbomb(), p, () => {
    G.addConf(1);
    G.ansehen = Math.min(100, G.ansehen + 1); ui.setAnsehen(G.ansehen);
    ui.toast('Stinkbombe konfisziert!', 1200);
  }));

  const steps = [stepIntro, stepPeeves, stepArmor, stepTrail, stepCatch, stepOutro];
  const ctx = { armor, twins: null };
  if (startStep >= 3) ctx.armorDone = true;
  for (let i = startStep; i < steps.length; i++) {
    G.writeSave({ chapter: 1, step: i });
    await steps[i](G, ctx, i === startStep);
  }
}

// ---------------------------------------------------------------
async function stepIntro(G) {
  const ui = G.ui;
  G.placeActor(G.filch, 0, 0, -14, 0);
  G.placeActor(G.cat, 1, 0, -15, 0);
  G.setCameraBehind(G.filch);
  G.cam.pitch = 0.22;
  G.controlLock = true;
  ui.showHUD(false);
  await ui.fade(1, 10);
  await ui.card('Jahr 1', 'Der erste Abend', 'Während oben in der Großen Halle das Festessen beginnt,<br>beginnt für einen Mann die Arbeit.', 4200);
  ui.fade(0, 1500);
  ui.showHUD(true);
  ui.setObjective(null);
  await G.say([
    { who: 'filch', text: 'Ein neues Schuljahr. Dreihundert neue Gründe, warum mein Rücken schmerzt.' },
    { who: 'filch', text: 'Und jeder dieser kleinen Bälger hat einen Zauberstab. Einen ZAUBERSTAB! Und was hab ich? Einen Mopp.' },
    { who: 'norris', text: 'Miau.' },
    { who: 'filch', text: 'Ja, meine Süße. Du und ich. Wie jedes Jahr.' },
  ]);
  ui.tip('<b>WASD</b> laufen · <b>Maus</b> Kamera (ins Bild klicken) · <b>Shift</b> rennen · <b>C</b> schleichen an/aus', 9000);
  ui.setObjective('Mach deine Abendrunde durch den Schlosshof.');
  await G.wait(5);
}

async function stepPeeves(G, ctx, fresh) {
  const ui = G.ui, scene = G.scene;
  if (fresh) { G.placeActor(G.filch, 0, 0, -10, 0); G.setCameraBehind(G.filch); }
  const pv = makePeeves();
  pv.position.set(-30, 12, 10);
  pv.scale.setScalar(1.3);
  scene.add(pv);
  const npc = { update: (dt, t) => { animatePeeves(pv, dt, t); const f = G.filch.obj.position; pv.rotation.y = Math.atan2(f.x - pv.position.x, f.z - pv.position.z); } };
  G.npcs.push(npc);
  G.audio.cackle();
  ui.toast('Hihihihi!', 1200);
  const fp = G.filch.obj.position;
  await G.tween(pv.position, V(fp.x - 3, 4.2, fp.z + 5), 2.4);
  await G.say([
    { who: 'peeves', text: 'Oooooh! Filchi-Filch, der alte Knilch! Peevesy hat dir ein Willkommensgeschenk mitgebracht!' },
    { who: 'filch', text: 'PEEVES! Wag es ja nicht —' },
  ]);
  G.controlLock = true;
  const stainPos = [V(-5, 0, -8), V(3, 0, -15), V(-3, 0, 5), V(14.5, 0, -8), V(4, 0, 16), V(-15, 1.2, -6)];
  const stains = [];
  const throwBomb = (from, to) => new Promise((res) => {
    const b = new THREE.Mesh(new THREE.SphereGeometry(0.15, 8, 6), new THREE.MeshStandardMaterial({ color: 0x6fa83a }));
    scene.add(b);
    const st = G.t, dur = 0.8;
    G.updaters.push((g) => {
      const k = Math.min(1, (g.t - st) / dur);
      b.position.lerpVectors(from, to, k);
      b.position.y += Math.sin(k * Math.PI) * 2.5;
      if (k >= 1) { scene.remove(b); res(); return false; }
      return true;
    });
  });
  const ps = [];
  for (let i = 0; i < stainPos.length; i++) {
    const sp = stainPos[i];
    await G.tween(pv.position, V(sp.x * 0.7, 4 + Math.random(), sp.z * 0.7), 0.55);
    G.audio.whoosh();
    ps.push(throwBomb(pv.position.clone(), sp.clone().setY(sp.y + 0.05)).then(() => {
      G.audio.splat();
      const m = new THREE.Mesh(new THREE.PlaneGeometry(2.0, 2.0).rotateX(-Math.PI / 2), new THREE.MeshStandardMaterial({ map: stainTexture(i + 3), transparent: true, roughness: 0.25, depthWrite: false, polygonOffset: true, polygonOffsetFactor: -2 }));
      m.position.copy(sp).setY(sp.y + 0.04);
      m.rotation.y = Math.random() * 6;
      m.receiveShadow = true;
      scene.add(m);
      stains.push(m);
      m.scale.setScalar(0.1);
      G.tween(m.scale, V(1, 1, 1), 0.25);
    }));
  }
  await Promise.all(ps);
  G.audio.cackle();
  await G.say([
    { who: 'peeves', text: 'Stinkbomben-Schleim! Frisch und duftig! Viel Spaß beim Wischen, Hausmeisterchen!' },
  ]);
  G.tween(pv.position, V(10, 25, 30), 2.5).then(() => { scene.remove(pv); G.npcs.splice(G.npcs.indexOf(npc), 1); });
  await G.say([
    { who: 'filch', text: 'Eines Tages... eines Tages wirft Dumbledore dich raus. Und an dem Tag werde ich TANZEN.' },
    { who: 'filch', text: 'Na schön. Der Mopp. Wieder mal.' },
  ]);
  G.controlLock = false;
  ui.tip('Stell dich auf einen Fleck und <b>halte E</b>, um zu wischen. Liegengebliebene <b>Stinkbomben</b> sammelst du durch Drüberlaufen ein.', 8000);

  let done = 0;
  const upd = () => ui.setObjective(`Wische Peeves' Schleim weg <b>(${done}/${stains.length})</b>`);
  upd();
  await new Promise((resolve) => {
    stains.forEach((m) => {
      const mk = G.addMarker(m.position, 1.6);
      G.addInteract({
        pos: m.position, r: 1.4, hold: 1.6, label: 'Wischen',
        onProgress: (p) => { m.scale.setScalar(1 - p * 0.75); m.material.opacity = 1 - p * 0.6; },
        onDone: () => {
          G.scene.remove(m); mk.remove();
          done++; upd();
          G.addAnsehen(2);
          if (done === stains.length) resolve();
        },
      });
    });
  });
  G.audio.success();
  await G.say([
    { who: 'filch', text: 'Sauber. Bis morgen früh. Dann fängt alles wieder von vorne an.' },
  ]);
  G.addAnsehen(5, 'Schlosshof geputzt');
}

async function stepArmor(G, ctx, fresh) {
  const ui = G.ui, scene = G.scene, armor = ctx.armor;
  if (fresh) { G.placeActor(G.filch, 0, 0, -12, Math.PI); G.setCameraBehind(G.filch); }
  // Teile verstecken, umgefallene Kopien verteilen
  const names = { helm: 'Helm', chest: 'Brustpanzer', shield: 'Schild' };
  const floorPos = { helm: [V(1.8, 0.24, -36.5), [0.3, 0, 1.4]], chest: [V(-1.4, 0.3, -47.5), [Math.PI / 2, 0.3, 0]], shield: [V(2.4, 0.05, -51), [0, 0, 0]] };
  const loose = {};
  for (const n of Object.keys(names)) {
    const part = armor.getObjectByName(n);
    part.visible = false;
    const c = part.clone();
    c.visible = true;
    c.name = names[n];
    c.userData.key = n;
    c.position.copy(floorPos[n][0]);
    c.rotation.set(...floorPos[n][1]);
    if (n === 'shield') c.rotation.set(0, 0, 0);
    scene.add(c);
    loose[n] = c;
  }
  G.audio.clank();
  setTimeout(() => G.audio.clank(), 250);
  await G.say([{ who: 'filch', text: 'Was war DAS? ... Das kam aus dem Korridor. Aus MEINEM Korridor!' }]);
  ui.setObjective('Sieh im Korridor nach dem Rechten.');
  const mk = G.addMarker(V(0, 0, -24), 2.6);
  G.skipFn = () => { G.switchActor(G.filch); G.placeActor(G.filch, 0, 0, -32); G.placeActor(G.cat, 1, 0, -31); };
  await G.waitUntil(() => G.filch.obj.position.z < -31);
  G.skipFn = null;
  mk.remove();
  await G.say([
    { who: 'filch', text: 'Meine Rüstung! Frisch poliert! Drei Stunden hab ich daran gewienert!' },
    { who: 'norris', text: 'Miau.' },
    { who: 'filch', text: 'Du hast recht. Erst aufräumen. Dann Rache.' },
  ]);

  const stand = W_spot(G);
  let placed = 0;
  const upd = () => ui.setObjective(`Bau die Ritterrüstung wieder zusammen <b>(${placed}/3)</b><br><small>Teile aufheben (E) und zum Sockel tragen</small>`);
  upd();
  await new Promise((resolve) => {
    const markers = {};
    let standMk = null;
    const addStand = () => {
      G.addInteract({
        pos: stand, r: 1.9, label: () => `${G.carry?.name} anbringen`, cond: () => !!G.carry,
        onDone: () => {
          const key = G.carry.userData.key;
          scene.remove(G.carry); G.carry = null;
          armor.getObjectByName(key).visible = true;
          G.audio.clank();
          if (standMk) { standMk.remove(); standMk = null; }
          placed++; upd();
          if (placed === 3) resolve(); else addStand();
        },
      });
    };
    addStand();
    for (const n of Object.keys(loose)) {
      const c = loose[n];
      markers[n] = G.addMarker(c.position, 1.2);
      G.addInteract({
        pos: c.position.clone(), r: 1.5, label: `${c.name} aufheben`, cond: () => !G.carry,
        onDone: () => {
          markers[n].remove();
          G.carry = c;
          c.rotation.set(0, 0, 0);
          G.audio.pickup();
          standMk = G.addMarker(stand, 2.6);
        },
      });
    }
  });
  ctx.armorDone = true;
  G.audio.success();
  await G.say([
    { who: 'filch', text: 'Na bitte. Wie neu.' },
    { who: 'filch', text: 'Und morgen früh läuft wieder irgendein Erstklässler daran vorbei und sagt: „Guck mal, eine Rüstung.“ Keiner sagt: „Danke, Mr. Filch.“' },
  ]);
  G.addAnsehen(8, 'Rüstung repariert');
}
function W_spot(G) { return G.W.spots.brokenArmor.clone().add(V(0.9, 0, 0)); }

// ---------------- Die Zwillinge ----------------
function spawnTwins(G, ctx) {
  if (ctx.twins) return ctx.twins;
  const scene = G.scene;
  const fred = makeStudent({ hair: '#b5662f', freckles: true, seed: 41, letter: 'F' });
  const george = makeStudent({ hair: '#b5662f', freckles: true, seed: 41, letter: 'G' });
  scene.add(fred, george);
  const crate = new THREE.Group();
  const cb = new THREE.Mesh(new THREE.BoxGeometry(0.6, 0.4, 0.45), G.W.M.wood);
  cb.position.y = 0.2; cb.castShadow = true; crate.add(cb);
  for (let i = 0; i < 5; i++) {
    const s = new THREE.Mesh(new THREE.SphereGeometry(0.1, 8, 6), new THREE.MeshStandardMaterial({ color: 0x6fa83a, emissive: 0x1a3a08 }));
    s.position.set(-0.2 + i * 0.1, 0.43, (i % 2) * 0.1 - 0.05); crate.add(s);
  }
  scene.add(crate);
  // Sichtkegel (Sichtbereich als Fächer; wird jedes Bild an Hindernissen abgeschnitten)
  const half = 0.6, seg = 48, MAXT = 600;
  const cg = new THREE.BufferGeometry();
  cg.setAttribute('position', new THREE.BufferAttribute(new Float32Array(MAXT * 9), 3).setUsage(THREE.DynamicDrawUsage));
  cg.setDrawRange(0, 0);
  const coneMat = new THREE.MeshBasicMaterial({ color: 0xffe066, transparent: true, opacity: 0.18, depthWrite: false, side: THREE.DoubleSide });
  const cone = new THREE.Mesh(cg, coneMat);
  cone.frustumCulled = false;
  cone.visible = false;
  scene.add(cone);
  // Blickweite je Winkel; zusätzlich Strahlen genau an Hindernis-Ecken, damit die Schattenkanten sauber sind
  const view = { yaw: 0, range: 10, gx: 0, gz: 0, hy: 0, base: 0 };
  const viewDist = (a) => { const wa = a + view.yaw; return G.sightDist(view.gx, view.gz, view.hy, Math.sin(wa), Math.cos(wa), view.range, view.base); };
  const wrap = (x) => Math.atan2(Math.sin(x), Math.cos(x));
  function buildCone() {
    const angs = [];
    for (let i = 0; i <= seg; i++) angs.push(-half + (2 * half * i) / seg);
    const eps = 0.0015, R2 = (view.range + 1.5) ** 2;
    const corners = (minX, maxX, minZ, maxZ) => {
      for (const [x, z] of [[minX, minZ], [minX, maxZ], [maxX, minZ], [maxX, maxZ]]) {
        const dx = x - view.gx, dz = z - view.gz;
        if (dx * dx + dz * dz > R2) continue;
        const a = wrap(Math.atan2(dx, dz) - view.yaw);
        if (Math.abs(a) < half) angs.push(a - eps, a + eps);
      }
    };
    for (const c of G.W.colliders) if (G.sightBlocks(c, view.hy, view.base)) corners(c.minX, c.maxX, c.minZ, c.maxZ);
    for (const c of G.W.sightBoxes) if (G.sightBlocks(c, view.hy, view.base)) corners(c.minX, c.maxX, c.minZ, c.maxZ);
    angs.sort((p, q) => p - q);
    const arr = cg.attributes.position.array;
    let n = 0, pa = null;
    for (const a of angs) {
      if (a < -half || a > half) continue;
      const d = viewDist(a), p = [Math.sin(a) * d, Math.cos(a) * d];
      if (pa && n < MAXT) { arr.set([0, 0, 0, pa[0], 0, pa[1], p[0], 0, p[1]], n * 9); n++; }
      pa = p;
    }
    cg.setDrawRange(0, n * 3);
    cg.attributes.position.needsUpdate = true;
  }

  const T = { fred, george, crate, cone, coneMat, spot: 0, state: 'idle', meter: 0, detectOn: false, look: 0, fleeT: 0 };
  T.place = (i) => {
    const s = SPOTS[i];
    T.spot = i;
    fred.position.copy(s.fred); george.position.copy(s.george);
    fred.rotation.y = s.yaw + Math.PI * 0.85;
    george.rotation.y = s.yaw;
    crate.position.copy(s.fred).add(V(Math.sin(s.yaw + 2.4) * 0.7, 0, Math.cos(s.yaw + 2.4) * 0.7));
    fred.scale.setScalar(1); george.scale.setScalar(1);
    fred.visible = george.visible = crate.visible = true;
    T.state = 'idle'; T.meter = 0;
    G.dynColliders = [{ x: fred.position.x, z: fred.position.z, r: 0.3 }, { x: george.position.x, z: george.position.z, r: 0.3 }, { x: crate.position.x, z: crate.position.z, r: 0.35 }];
  };
  T.place(0);

  const ray = new THREE.Raycaster();
  T.npc = {
    update: (dt, t) => {
      const s = SPOTS[T.spot];
      const fu = fred.userData, gu = george.userData;
      if (T.state === 'idle') {
        // Fred bastelt geduckt, George hält Wache
        fu.crouch = 0.8; fu.tinker = true;
        animateHumanoid(fred, 0, dt, t);
        // normal: hin und her schauen; abgelenkt (Peeves): zum Störenfried schauen
        const dis = T.distract && t < T.distract.until ? T.distract : null;
        if (T.distract && !dis) T.distract = null;
        const want = dis ? wrap(Math.atan2(dis.pos.x - george.position.x, dis.pos.z - george.position.z) - s.yaw) : Math.sin(t * 0.75) * 1.05;
        T.look += wrap(want - T.look) * Math.min(1, dt * (dis ? 5 : 3));
        animateHumanoid(george, 0, dt, t);
        gu.headYaw = Math.max(-1.1, Math.min(1.1, T.look * (dis ? 0.5 : 0.9)));
        george.rotation.y = s.yaw + T.look * (dis ? 0.6 : 0.35);
        if (dis) { fu.crouch = 0.2; fu.tinker = false; fu.headYaw = Math.max(-1.1, Math.min(1.1, wrap(Math.atan2(dis.pos.x - fred.position.x, dis.pos.z - fred.position.z) - fred.rotation.y))); }
        else fu.headYaw = 0;
        cone.position.copy(george.position).setY(george.position.y + 0.07);
        const lookYaw = s.yaw + T.look;
        cone.rotation.y = lookYaw;
        const range = G.sneaking ? 5.5 : 10;
        Object.assign(view, { yaw: lookYaw, range, gx: george.position.x, gz: george.position.z, hy: george.position.y + 0.9, base: george.position.y });
        if (cone.visible) buildCone();

        if (T.detectOn && G.state === 'play' && !G.ui.dialogActive) {
          const f = G.filch.obj.position;
          const dx = f.x - george.position.x, dz = f.z - george.position.z;
          const dist = Math.hypot(dx, dz);
          let diff = Math.atan2(dx, dz) - lookYaw;
          diff = Math.atan2(Math.sin(diff), Math.cos(diff));
          // gesehen nur innerhalb des sichtbaren (abgeschnittenen) Kegels
          let seen = dist < range && Math.abs(diff) < half && Math.abs(f.y - george.position.y) < 2.5 && dist < viewDist(diff) + 0.25;
          if (seen) {
            // Filch ist nur gesehen, wenn mindestens ein Körperpunkt (Füße, Bauch, Kopf) frei sichtbar ist
            const from = george.position.clone().setY(george.position.y + 1.6);
            const h = 1.7 - 0.6 * (G.filch.obj.userData.crouch || 0);
            seen = [0.3, h * 0.55, h - 0.1].some((yy) => {
              const to = f.clone().setY(f.y + yy);
              if (!G.sightClear(from, to)) return false;
              const dir = to.clone().sub(from), L = dir.length();
              ray.set(from, dir.normalize()); ray.far = L;
              return !ray.intersectObjects(G.W.camBlockers, false).length;
            });
          }
          const heard = !G.sneaking && G.filch.speed > 3 && dist < (dis ? 3 : 7);
          if (seen || heard) T.meter += dt * (G.sneaking ? 0.8 : 2.0) * (1.4 - Math.min(1, dist / 10)) + (heard ? dt * 1.2 : 0);
          else T.meter = Math.max(0, T.meter - dt * 0.35);
          coneMat.color.set(T.meter > 0.05 ? 0xff7040 : 0xffe066);
          coneMat.opacity = 0.18 + T.meter * 0.2;
          const sp = G.screenPos(george.position.clone().setY(george.position.y + 2.3));
          G.ui.detect(T.meter > 0.02 ? sp : null, Math.min(1, T.meter));
          if (T.meter >= 1) T.flee();
        }
      } else if (T.state === 'flee') {
        T.fleeT += dt;
        const f = G.filch.obj.position;
        for (const st of [fred, george]) {
          const d = st.position.clone().sub(f).setY(0).normalize();
          st.rotation.y = Math.atan2(d.x, d.z);
          const nx = st.position.x + d.x * dt * 5.5, nz = st.position.z + d.z * dt * 5.5;
          if (!G.blocked(nx, nz, st.position.y, 0.28, false)) { st.position.x = nx; st.position.z = nz; }
          st.position.y += (G.groundAt(st.position.x, st.position.z, st.position.y) - st.position.y) * Math.min(1, dt * 12);
          st.userData.crouch = 0; st.userData.tinker = false; st.userData.headYaw = 0;
          animateHumanoid(st, 5.5, dt, t);
        }
        if (T.fleeT > 1.0) { const k = Math.max(0.01, 1 - (T.fleeT - 1.0) * 2.5); fred.scale.setScalar(k); george.scale.setScalar(k); }
        if (T.fleeT > 1.4) {
          T.place((T.spot + 1) % SPOTS.length);
          G.ui.toast('Die Zwillinge haben sich ein neues Versteck gesucht.', 2600);
        }
      } else if (T.state === 'caught') {
        animateHumanoid(fred, 0, dt, t); animateHumanoid(george, 0, dt, t);
      }
    },
  };
  T.flee = () => {
    T.state = 'flee'; T.fleeT = 0; T.meter = 0;
    G.ui.detect(null);
    G.audio.alert();
    G.ui.toast('„FILCH! Abflug!“', 1600);
    G.addAnsehen(-3, 'Entdeckt!');
    G.dynColliders = [];
    G.crate = crate;
    crate.visible = false;
  };
  G.npcs.push(T.npc);
  ctx.twins = T;
  return T;
}

async function stepTrail(G, ctx, fresh) {
  const ui = G.ui;
  if (fresh) {
    G.placeActor(G.filch, 0, 0, -38, 0); G.placeActor(G.cat, 1, 0, -39, 0); G.setCameraBehind(G.filch);
    G.audio.setOutdoors(false);
  }
  if (ctx.armorDone) ['helm', 'chest', 'shield'].forEach((n) => { ctx.armor.getObjectByName(n).visible = true; });
  const T = spawnTwins(G, ctx);
  T.detectOn = true;
  await G.say([
    { who: 'norris', text: 'Miau! Miaaau!' },
    { who: 'filch', text: 'Was ist, meine Süße? ...' },
    { who: 'filch', text: '*schnüffel* ... Stinkbomben. Frisch gezündet. Draußen im Hof.' },
    { who: 'filch', text: 'Das riecht nach... WEASLEY.' },
    { who: 'filch', text: 'Lauf, meine Liebe. Finde sie. Du bist leiser als ich. Und hübscher.' },
  ]);
  ui.tip('Drücke <b>Q</b>, um <b>Mrs. Norris</b> zu steuern. Schüler beachten die Katze nicht – Filch dagegen hören sie von Weitem!', 10000);
  ui.setObjective('Spüre mit <b>Mrs. Norris</b> die Zwillinge im Schlosshof auf. <small>(Q)</small>');
  G.skipFn = () => {
    // Katze direkt in die Nähe der Zwillinge setzen (Richtung Hofmitte, damit sie nicht in einer Wand landet)
    if (T.state !== 'idle') T.place(T.spot);
    const gp = T.george.position, d = V(-gp.x, 0, -gp.z).normalize();
    G.switchActor(G.cat);
    const x = gp.x + d.x * 4, z = gp.z + d.z * 4;
    G.placeActor(G.cat, x, G.groundAt(x, z, gp.y + 0.5), z);
    G.unstick(G.cat);
  };
  await G.waitUntil(() => G.active === G.cat && G.cat.obj.position.distanceTo(T.george.position) < 5.5 && T.state === 'idle');
  G.skipFn = null;
  G.catPinned = true;
  await G.say([
    { who: 'fred', text: 'Sieh mal, George. Die Katze.' },
    { who: 'george', text: 'Ach, die. Die kann uns doch nicht verpetzen. Katzen können nicht reden.' },
    { who: 'fred', text: 'Ich schwör dir, die läuft jedes Mal direkt zu Filch.' },
    { who: 'george', text: 'Und? Bis der alte Knacker hier ist, sind wir längst fertig. Der braucht doch zehn Minuten für eine Treppe.' },
    { who: 'norris', text: '...Miau.' },
  ]);
  G.catPinned = false;
}

async function stepCatch(G, ctx, fresh) {
  const ui = G.ui;
  const T = spawnTwins(G, ctx);
  if (fresh) { G.placeActor(G.filch, 0, 0, -12, Math.PI * 1.5); G.setCameraBehind(G.filch); }
  T.detectOn = true;
  T.cone.visible = true;
  const mk = G.addMarker(() => (T.state === 'idle' ? T.george.position : V(0, -100, 0)), 2.6);
  ui.tip('Wechsle zu <b>Filch (Q)</b>. Schleiche mit <b>C</b> und bleib aus dem <b>gelben Sichtfeld</b>. Dann <b>E</b> zum Erwischen!', 10000);
  ui.setObjective('Schleich dich an die Zwillinge heran und <b>erwische sie auf frischer Tat!</b>');
  const helper = peevesHelper(G, T, { delay: 7 });
  G.dbg = { twins: T, helper }; // für Tests
  await new Promise((resolve) => {
    G.skipFn = resolve;
    const add = () => G.addInteract({
      pos: () => T.george.position, r: 1.8, label: 'Erwischen!', cond: () => T.state === 'idle',
      onDone: () => resolve(),
    });
    add();
    // falls die Interaktion durch Flucht hinfällig wird, immer wieder anbieten
    G.updaters.push(() => {
      if (T.state === 'caught') return false;
      if (!G.interactables.some((i) => i.label === 'Erwischen!')) add();
      return true;
    });
  });
  G.skipFn = null;
  helper.stop();
  T.state = 'caught';
  T.cone.visible = false;
  ui.detect(null);
  mk.remove();
  // Zwillinge drehen sich zu Filch
  for (const st of [T.fred, T.george]) {
    const d = G.filch.obj.position.clone().sub(st.position);
    st.rotation.y = Math.atan2(d.x, d.z);
    st.userData.crouch = 0; st.userData.tinker = false; st.userData.headYaw = 0;
  }
  G.audio.success();
  await G.say([
    { who: 'filch', text: 'HAB ICH EUCH! Stinkbomben! Im Schlosshof! Am ERSTEN ABEND!' },
    { who: 'fred', text: 'Guten Abend, Mr. Filch. Schicker Mantel heute.' },
    { who: 'george', text: 'Neu? Bringt Ihre Augen richtig zur Geltung.' },
    { who: 'filch', text: 'Spart euch das! Früher hat man Schüler wie euch an den Fußgelenken im Kerker aufgehängt. Die Ketten hab ich noch. Gut geölt. Für alle Fälle...' },
    { who: 'fred', text: 'Wir freuen uns schon riesig drauf.' },
    { who: 'filch', text: 'Nachsitzen! Alle beide! Und die Kiste hier wird BESCHLAGNAHMT.' },
  ]);
  if (helper.helped) {
    await G.say([
      { who: 'peeves', text: 'Hihihi! Gut gemacht, Filchi! Aber kein Wort zu niemandem – Peevesy hat einen RUF zu verlieren!' },
      { who: 'filch', text: 'Und die Stinkbomben bleiben trotzdem beschlagnahmt.' },
      { who: 'peeves', text: 'Spielverderber! PFFFRRT!' },
    ]);
  }
  G.addConf(5);
  G.addAnsehen(15, 'Weasley-Zwillinge erwischt!');
  T.crate.visible = false;
  // Zwillinge trotten ab
  G.dynColliders = [];
  const out = V(0, 0, -30);
  for (const st of [T.fred, T.george]) {
    const d = out.clone().sub(st.position).setY(0).normalize();
    st.rotation.y = Math.atan2(d.x, d.z);
  }
  T.state = 'leave';
  const st0 = G.t;
  // echte Wegsuche: über Treppen und durch die Tür ins Schloss, nicht durch Wände
  const walkers = [T.fred, T.george].map((st, i) => ({ obj: st, path: G.findPath(st.position, out, 0.28) || [out], k: 1, delay: i * 0.7, done: false }));
  G.updaters.push((g, dt) => {
    for (const w of walkers) {
      if (w.done) continue;
      const moving = g.t - st0 > w.delay && g.followPath(w.obj, w, 2.2, dt);
      if (g.t - st0 > w.delay && !moving) { w.done = true; w.obj.visible = false; }
      animateHumanoid(w.obj, moving ? 2.2 : 0, dt, g.t);
    }
    if (walkers.every((w) => w.done) || g.t - st0 > 45) { T.fred.visible = T.george.visible = false; return false; }
    return true;
  });
  await G.wait(2.5);
}

async function stepOutro(G) {
  const ui = G.ui;
  ui.setObjective(null);
  await G.say([
    { who: 'filch', text: 'Wieder ein Tag geschafft, meine Süße.' },
    { who: 'filch', text: 'Weißt du... manchmal seh ich ihnen zu. Ein Schlenker mit dem Zauberstab, und der ganze Dreck ist weg. Ein Schlenker.' },
    { who: 'filch', text: 'Und ich schrubbe drei Stunden.' },
    { who: 'norris', text: 'Miau.' },
    { who: 'filch', text: 'Ja. Du hast recht. Ohne uns würde dieses Schloss im Chaos versinken. Auch wenn es keiner merkt.' },
  ]);
  G.controlLock = true;
  await ui.fade(1, 1500);
  ui.showHUD(false);
  await ui.card('Ende des Prototyps', 'Jahr 1 geht weiter …',
    `Troll im Mädchenklo · Nachts in der Verbotenen Abteilung · Strafarbeit im Verbotenen Wald<br><br>
     <b>Ansehen:</b> ${G.ansehen} / 100 &nbsp;·&nbsp; <b>Konfisziert:</b> ${G.conf}<br><br>
     <span style="opacity:.7">Esc → Hauptmenü</span>`, 6000, true);
  G.writeSave({ chapter: 1, step: 0 });
}
