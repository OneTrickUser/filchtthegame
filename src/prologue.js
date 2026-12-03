// Prolog: Filch am Bahnhof. Er kommt als Squib nicht durch die Absperrung zu Gleis 9¾ und wird von Percy abgeholt.
// Auf dem Bahnsteig lernt man nebenbei: Laufen, Springen, Hochziehen, Tragen, Mrs. Norris, Schleichen.
import * as THREE from 'three';
import { makeChar, animateHumanoid } from './characters.js';
import { buildStation, SX, STATION_BOUNDS } from './station.js';
import { setupCrowd, randomStudent } from './crowd.js';
import { PERCY, BOMBER } from './roster.js';

const V = (x, y, z) => new THREE.Vector3(x, y, z);
export const PRO_STEPS = ['Bahnhof', 'Gepäck', 'Schlüssel', 'Stinkbombe', 'Einsteigen'];

function makeTrunk(W) {
  const g = new THREE.Group();
  const b = new THREE.Mesh(new THREE.BoxGeometry(0.62, 0.36, 0.38), new THREE.MeshStandardMaterial({ color: 0x4a2e18, roughness: 0.7 }));
  b.position.y = 0.18; b.castShadow = true; g.add(b);
  for (const x of [-0.2, 0.2]) { const s = new THREE.Mesh(new THREE.BoxGeometry(0.05, 0.37, 0.39), W.M.iron); s.position.set(x, 0.18, 0); g.add(s); }
  g.name = 'Koffer';
  return g;
}
function makeKeys(W) {
  const g = new THREE.Group();
  const ring = new THREE.Mesh(new THREE.TorusGeometry(0.06, 0.012, 6, 14), W.M.gold); ring.rotation.x = Math.PI / 2; g.add(ring);
  for (let i = 0; i < 3; i++) { const k = new THREE.Mesh(new THREE.BoxGeometry(0.02, 0.012, 0.11), W.M.gold); k.position.set(Math.sin(i * 2) * 0.05, 0, 0.08 + Math.cos(i * 2) * 0.02); k.rotation.y = i * 0.5 - 0.5; g.add(k); }
  g.position.y = 0.02;
  return g;
}

export async function runPrologue(G, startStep = 0) {
  const W = G.W, ui = G.ui;
  const S = W.station || buildStation(G);
  S.group.visible = true;
  G.inStation = true;
  if (!G._stationUpd) { G._stationUpd = true; G.updaters.push((g, dt) => { S.update(dt, g.t); return true; }); }

  // Percy (holt Filch ab)
  const percy = makeChar(PERCY);
  percy.userData.idle = { type: 'hips', rate: 1, ph: 3 };
  G.scene.add(percy);
  const P = { obj: percy, speed: 0, path: null };
  const percyNpc = { update: (dt, t) => {
    if (P.st) { const moving = G.followPath(percy, P.st, P.speed || 2.4, dt); animateHumanoid(percy, moving ? (P.speed || 2.4) : 0, dt, t); if (!moving) P.st = null; return; }
    if (P.face) { let d = Math.atan2(G.filch.obj.position.x - percy.position.x, G.filch.obj.position.z - percy.position.z) - percy.rotation.y; d = Math.atan2(Math.sin(d), Math.cos(d)); percy.rotation.y += d * Math.min(1, dt * 3); }
    animateHumanoid(percy, 0, dt, t);
  } };
  G.npcs.push(percyNpc);
  const percyTo = (pts, speed = 2.4) => new Promise((res) => { P.speed = speed; P.st = { path: pts.map((p) => p.clone()), k: 0 }; G.waitUntil(() => !P.st).then(res); });
  const placePercy = (p, yaw = 0) => { percy.position.copy(p); percy.rotation.y = yaw; P.st = null; };

  // ein paar Leute auf dem Bahnsteig
  if (!S.crowd) {
    const fam = [{ base: 'adult', female: true, head: 'f', hairStyle: 'bun', hair: '#5a3a2a', robe: '#3a4a6a', lining: '#2a3450', seed: 601, smile: 0.4 },
      randomStudent(Math.random, { scale: 0.88 }), randomStudent(Math.random, { scale: 0.92 })];
    S.crowd = setupCrowd(G, [
      { type: 'group', at: V(SX + 9, 0, 4.5), specs: fam, r: 0.8 },
      { type: 'group', at: V(SX + 8.5, 0, -10.5), n: 2, r: 0.6, rot: 0.6 },
      { type: 'single', at: V(SX + 1.2, 0, -37.5), yaw: 0.2 },
      { type: 'walker', route: [V(SX + 9.5, 0, -2), V(SX + 9.5, 0, -12.5), V(SX + 2.5, 0, -11)] },
    ], { seed: 777, bounds: STATION_BOUNDS, active: () => !!G.inStation, noSway: false });
  }

  const steps = [stepMuggle, stepPlatform, stepKeys, stepSneak, stepBoard];
  const ctx = { S, P, percy, placePercy, percyTo };
  for (let i = startStep; i < steps.length; i++) {
    G.writeSave({ chapter: 0, step: i });
    await steps[i](G, ctx, i === startStep);
  }
  // aufräumen: Bahnhof aus, weiter mit Kapitel 1
  G.npcs.splice(G.npcs.indexOf(percyNpc), 1);
  G.scene.remove(percy);
  S.group.visible = false;
  G.inStation = false;
  ui.clearBubbles();
}

// --------------------------------------------------------------- 0: Muggel-Seite
async function stepMuggle(G, ctx) {
  const ui = G.ui, S = ctx.S;
  G.controlLock = true;
  ui.showHUD(false);
  await ui.fade(1, 10);
  const st = S.spots.muggleStart;
  G.placeActor(G.filch, st.x, 0, st.z, Math.PI); G.placeActor(G.cat, st.x - 0.9, 0, st.z + 0.4, Math.PI);
  G.setCameraBehind(G.filch); G.cam.pitch = 0.2;
  ctx.placePercy(V(SX, -20, 11), 0); // noch versteckt
  await ui.card('Prolog', 'Gleis 9¾', 'London, am ersten September.<br>Auch ein Hausmeister muss irgendwie nach Hogwarts kommen.', 4200);
  ui.fade(0, 1500);
  ui.showHUD(true);
  ui.setObjective(null);
  await G.say([
    { who: 'filch', text: 'Jedes Jahr dasselbe. Muggel-Bahnhof, Muggel-Gedränge, Muggel-Tauben.' },
    { who: 'norris', text: 'Miau.' },
    { who: 'filch', text: 'Ganz recht, meine Liebe. Zwischen Gleis 9 und 10. Wir gehen einfach durch die Wand. Diesmal klappt es.' },
  ]);
  ui.tip('<b>WASD</b> laufen · <b>Maus</b> Kamera (ins Bild klicken) · <b>Shift</b> rennen', 9000);
  ui.setObjective('Geh zur <b>Absperrung</b> zwischen Gleis 9 und 10.');
  const mk = G.addMarker(S.spots.barrier, 2.6);
  G.skipFn = () => G.placeActor(G.filch, SX, 0, 13.2, Math.PI);
  await G.waitUntil(() => { const p = G.filch.obj.position; return p.z < 13.5 && Math.abs(p.x - SX) < 3; });
  G.skipFn = null;
  mk.remove();
  // Bumm.
  G.controlLock = true;
  G.audio.clank();
  ui.toast('*BONK*', 1000);
  G.tween(G.filch.obj.position, V(G.filch.obj.position.x, 0, 13.9), 0.25);
  G.camShake = 0.4;
  await G.wait(0.6);
  await G.say([
    { who: 'filch', text: 'Aua! … Natürlich. Für einen Squib bleibt eine Wand eben eine Wand.' },
    { who: 'filch', text: 'Dreißig Jahre im Dienst, und jedes Jahr wieder diese Wand.' },
  ]);
  // Percy kommt aus der Wand
  ctx.placePercy(V(SX + 0.6, 0, 11.2), 0);
  await ctx.percyTo([V(SX + 0.9, 0, 13.4)], 1.6);
  ctx.P.face = true;
  await G.say([
    { who: 'percy', text: 'Mr. Filch? Percy Weasley, Vertrauensschüler. Professor McGonagall schickt mich.' },
    { who: 'percy', text: 'Hier entlang, bitte. Und nicht bummeln, der Zug fährt pünktlich!' },
    { who: 'filch', text: 'Ein Weasley. Natürlich ist es ein Weasley.' },
    { who: 'percy', text: 'Halten Sie sich an meinem Ärmel fest. Augen zu, einfach geradeaus.' },
  ]);
  await ui.fade(1, 700);
  G.controlLock = false;
}

// --------------------------------------------------------------- 1: Bahnsteig, Springen, Hochziehen, Tragen
async function stepPlatform(G, ctx, fresh) {
  const ui = G.ui, S = ctx.S, W = G.W;
  if (fresh) { await ui.fade(1, 10); }
  const ms = S.spots.magicStart;
  G.placeActor(G.filch, ms.x, 0, ms.z, Math.PI); G.placeActor(G.cat, ms.x - 1, 0, ms.z + 0.3, Math.PI);
  G.setCameraBehind(G.filch); G.cam.pitch = 0.18;
  ctx.placePercy(V(SX + 1.5, 0, -1.2), Math.PI); ctx.P.face = true;
  ui.fade(0, 900);
  ui.showHUD(true);
  G.controlLock = true;
  await G.say([
    { who: 'erzaehler', text: 'Dampf, Eulen, Gedränge. Gleis 9¾.' },
    { who: 'percy', text: 'Willkommen auf dem Gleis! Oh – da ist wohl ein Gepäckwagen umgekippt.' },
    { who: 'percy', text: 'Kommen Sie einfach über die Koffer rüber, Mr. Filch.' },
  ]);
  G.controlLock = false;
  ui.tip('Mit der <b>Leertaste</b> springst du über die Koffer.', 9000);
  ui.setObjective('Spring über die umgefallenen <b>Koffer</b> zu Percy.');
  G.skipFn = () => G.placeActor(G.filch, SX + 1.5, 0, -0.2, Math.PI);
  await G.waitUntil(() => G.filch.obj.position.z < S.spots.jumpRow - 0.6 && !G.filch.air);
  G.skipFn = null;
  // Truhe liegt oben auf dem Kofferberg
  const trunk = makeTrunk(W);
  const top = S.spots.stack;
  trunk.position.copy(top).add(V(0.1, 0, 0.2)); trunk.name = 'Truhe';
  G.scene.add(trunk);
  G.controlLock = true;
  await G.say([
    { who: 'percy', text: 'Sehr gut! Ihre Truhe … ist leider ganz oben auf dem Kofferberg gelandet.' },
    { who: 'filch', text: 'Selbstverständlich ist sie das.' },
  ]);
  G.controlLock = false;
  ui.tip('Lauf an eine hohe Kante und drück die <b>Leertaste</b>, um dich <b>hochzuziehen</b>. Im Sprung hältst du dich an Kanten fest.', 11000);
  ui.setObjective('Hol deine <b>Truhe</b> vom Kofferberg <small>(hochziehen mit Leertaste)</small>.');
  let mk = G.addMarker(top, 1.0);
  await new Promise((resolve) => {
    G.addInteract({ pos: top, r: 1.6, label: 'Truhe nehmen', cond: () => !G.carry && G.filch.obj.position.y > top.y - 0.3,
      onDone: () => { G.carry = trunk; G.audio.pickup(); resolve(); } });
    G.skipFn = () => { G.placeActor(G.filch, top.x - 0.4, top.y, top.z + 0.4, Math.PI); };
  });
  G.skipFn = null;
  mk.remove();
  ui.tip('Du trägst die Truhe. Spring einfach vom Stapel runter.', 6000);
  ui.setObjective('Bring die Truhe zum <b>Gepäckwagen</b> des Zuges.');
  mk = G.addMarker(S.vanDoor, 2.6);
  await new Promise((resolve) => {
    G.addInteract({ pos: S.vanDoor, r: 1.8, label: 'Truhe einladen', cond: () => G.carry === trunk,
      onDone: () => { G.scene.remove(trunk); G.carry = null; G.audio.clank(); resolve(); } });
    G.skipFn = () => { G.carry = trunk; G.placeActor(G.filch, S.vanDoor.x + 0.6, 0, S.vanDoor.z, -Math.PI / 2); };
  });
  G.skipFn = null;
  mk.remove();
  G.addAnsehen(2);
}

// --------------------------------------------------------------- 2: Schlüssel mit Mrs. Norris holen
async function stepKeys(G, ctx, fresh) {
  const ui = G.ui, S = ctx.S, W = G.W;
  if (fresh) {
    G.placeActor(G.filch, S.vanDoor.x + 1.2, 0, S.vanDoor.z + 0.5, Math.PI); G.placeActor(G.cat, S.vanDoor.x + 2, 0, S.vanDoor.z + 1, Math.PI);
    G.setCameraBehind(G.filch); await ui.fade(0, 600); ui.showHUD(true);
  }
  ctx.placePercy(V(SX + 2.6, 0, -12.5), Math.PI); ctx.P.face = true;
  const keys = makeKeys(W);
  keys.position.copy(S.spots.keys);
  G.scene.add(keys);
  G.controlLock = true;
  await G.say([
    { who: 'filch', text: 'Wo … wo sind meine Schlüssel? Eben hatte ich sie noch!' },
    { who: 'percy', text: 'Da drüben, hinter den Kisten. Sie müssen durch die Lücke gerollt sein.' },
    { who: 'filch', text: 'Da passe ich nie durch. Aber jemand anderes …' },
    { who: 'norris', text: 'Miau!' },
  ]);
  G.controlLock = false;
  ui.tip('Drück <b>Q</b>, um <b>Mrs. Norris</b> zu steuern. Sie passt durch enge Lücken.', 10000);
  ui.setObjective('Hol mit <b>Mrs. Norris</b> den Schlüsselbund hinter den Kisten. <small>(Q)</small>');
  let mk = G.addMarker(S.spots.keys, 1.0);
  let carried = false;
  await new Promise((resolve) => {
    G.addInteract({ pos: S.spots.keys, r: 1.0, actor: 'cat', label: 'Schlüssel schnappen',
      onDone: () => { carried = true; G.audio.pickup(); resolve(); } });
    G.skipFn = () => { carried = true; resolve(); };
  });
  G.skipFn = null;
  mk.remove();
  // Katze trägt die Schlüssel im Maul
  const head = G.cat.obj.userData.head || G.cat.obj;
  const carryUpd = () => { if (!carried) return false; const hp = new THREE.Vector3(); head.getWorldPosition(hp); keys.position.copy(hp).add(new THREE.Vector3(Math.sin(G.cat.yaw) * 0.12, -0.08, Math.cos(G.cat.yaw) * 0.12)); return true; };
  G.updaters.push(carryUpd);
  ui.setObjective('Bring die Schlüssel zu <b>Filch</b>.');
  mk = G.addMarker(() => G.filch.obj.position, 2.6);
  await new Promise((resolve) => {
    G.addInteract({ pos: () => G.filch.obj.position, r: 1.6, actor: 'cat', label: 'Schlüssel bringen', onDone: resolve });
    G.skipFn = resolve;
  });
  G.skipFn = null;
  carried = false;
  G.scene.remove(keys);
  mk.remove();
  G.switchActor(G.filch);
  G.controlLock = true;
  await G.say([
    { who: 'filch', text: 'Braves Mädchen. Was täte ich nur ohne dich.' },
    { who: 'norris', text: 'Prrr.' },
  ]);
  G.controlLock = false;
  G.addAnsehen(1);
}

// --------------------------------------------------------------- 3: Anschleichen und Stinkbombe abnehmen
async function stepSneak(G, ctx, fresh) {
  const ui = G.ui, S = ctx.S;
  const ss = S.spots.sneakStart, bp = S.spots.bomber;
  if (fresh) { G.placeActor(G.filch, ss.x, 0, ss.z + 2, Math.PI); G.placeActor(G.cat, ss.x + 0.8, 0, ss.z + 2.6, Math.PI); G.setCameraBehind(G.filch); await ui.fade(0, 600); ui.showHUD(true); }
  if (G.active !== G.filch) G.switchActor(G.filch);
  ctx.placePercy(V(SX + 1.2, 0, -16), Math.PI); ctx.P.face = true;
  // der Schüler mit der Stinkbombe
  const kid = makeChar(BOMBER);
  kid.position.copy(bp); kid.rotation.y = Math.PI; // schaut vom Spieler weg (Richtung Lok)
  G.scene.add(kid);
  const bomb = new THREE.Mesh(new THREE.SphereGeometry(0.07, 10, 8), new THREE.MeshStandardMaterial({ color: 0x6fa83a, emissive: 0x1a3a08 }));
  kid.userData.armR.userData.hand.add(bomb); bomb.position.set(0, -0.05, 0.05);
  const K = { state: 'busy', t: 0, next: 4, meter: 0 };
  G.npcColliders.push(K.col = { x: bp.x, z: bp.z, y: 0, r: 0.3, on: true });
  const kidNpc = { update: (dt, t) => {
    const u = kid.userData;
    K.t += dt;
    if (K.state === 'busy') {
      u.tinker = true; u.crouch = 0.2;
      // schaut sich ab und zu um
      const lookBack = K.t > K.next && K.t < K.next + 2.2;
      if (K.t > K.next + 2.2) { K.t = 0; K.next = 3 + Math.random() * 2.5; }
      const target = lookBack ? 0 : Math.PI;
      let d = target - kid.rotation.y; d = Math.atan2(Math.sin(d), Math.cos(d)); kid.rotation.y += d * Math.min(1, dt * 5);
      u.tinker = !lookBack;
      // bemerkt Filch? (Sicht nach hinten oder Lärm)
      if (G.state === 'play' && !G.ui.dialogActive && K.armed) {
        const f = G.filch.obj.position, dx = f.x - kid.position.x, dz = f.z - kid.position.z, dist = Math.hypot(dx, dz);
        let diff = Math.atan2(dx, dz) - kid.rotation.y; diff = Math.atan2(Math.sin(diff), Math.cos(diff));
        const eye = kid.position.clone().setY(1.5);
        const seen = dist < 9 && Math.abs(diff) < 0.8 && [0.3, 0.9, 1.5 - 0.5 * (G.filch.obj.userData.crouch || 0)].some((h) => G.sightClear(eye, f.clone().setY(f.y + h)));
        const heard = !G.sneaking && G.filch.speed > 0.5 && dist < 5;
        if (seen || heard) K.meter += dt * (heard ? 1.6 : 1.1); else K.meter = Math.max(0, K.meter - dt * 0.5);
        ui.detect(K.meter > 0.02 ? G.screenPos(kid.position.clone().setY(2.2)) : null, Math.min(1, K.meter));
        if (K.meter >= 1) { K.meter = 0; K.caughtFilch = true; }
      }
    } else { u.tinker = false; u.crouch = 0; }
    animateHumanoid(kid, 0, dt, t);
  } };
  G.npcs.push(kidNpc);
  G.controlLock = true;
  await G.say([
    { who: 'percy', text: 'Mr. Filch! Sehen Sie den Jungen da vorne? Ich glaube, der hat eine Stinkbombe!' },
    { who: 'filch', text: 'Im Zug. Am ersten Tag. Oh, das wird ein Vergnügen.' },
    { who: 'percy', text: 'Wenn er Sie kommen sieht, versteckt er sie. Sie müssen sich anschleichen.' },
  ]);
  G.controlLock = false;
  ui.tip('Drück <b>C</b> zum <b>Schleichen</b> (nochmal C oder Shift beendet es). Bleib hinter den Koffern, wenn er sich umdreht. Dann <b>E</b>!', 11000);
  ui.setObjective('Schleich dich an den Schüler heran und nimm ihm die <b>Stinkbombe</b> ab.');
  K.armed = true;
  const mk = G.addMarker(() => kid.position, 2.6);
  await new Promise((resolve) => {
    G.addInteract({ pos: () => kid.position, r: 1.7, label: 'Erwischen!', onDone: resolve });
    G.skipFn = resolve;
    // erwischt worden: zurück zum Start, nochmal versuchen
    G.updaters.push(() => {
      if (!K.armed) return false;
      if (K.caughtFilch) {
        K.caughtFilch = false;
        ui.detect(null);
        G.say([{ who: 'schueler', text: 'Huch – Filch! … Ich hab nichts, ehrlich!' }, { who: 'filch', text: 'Grrr. Er hat mich gesehen. Nochmal – diesmal leiser.' }]).then(() => {
          G.placeActor(G.filch, ss.x, 0, ss.z, Math.PI); G.setCameraBehind(G.filch);
        });
      }
      return true;
    });
  });
  G.skipFn = null;
  K.armed = false; K.state = 'caught';
  ui.detect(null);
  mk.remove();
  // Schüler dreht sich um
  { const d = G.filch.obj.position.clone().sub(kid.position); kid.rotation.y = Math.atan2(d.x, d.z); }
  bomb.parent && bomb.parent.remove(bomb);
  G.audio.success();
  G.controlLock = true;
  await G.say([
    { who: 'filch', text: 'Na, was haben wir denn da? Eine Stinkbombe. Konfisziert!' },
    { who: 'schueler', text: 'Aber … die war für meinen Bruder!' },
    { who: 'filch', text: 'Dann kann dein Bruder sich bei mir bedanken. Abmarsch!' },
  ]);
  G.controlLock = false;
  G.addConf(1); G.addAnsehen(3, 'Stinkbombe konfisziert');
  // Schüler geht weg
  K.state = 'leave'; K.col.on = false;
  const st = { path: [kid.position.clone(), V(SX + 9, 0, -30), V(SX + 9, 0, -20)], k: 0 };
  G.updaters.push((g, dt) => { const mv = g.followPath(kid, st, 2.2, dt); animateHumanoid(kid, mv ? 2.2 : 0, dt, g.t); if (!mv) { g.scene.remove(kid); g.npcs.splice(g.npcs.indexOf(kidNpc), 1); } return mv; });
  G.npcs.splice(G.npcs.indexOf(kidNpc), 1);
}

// --------------------------------------------------------------- 4: Einsteigen
async function stepBoard(G, ctx, fresh) {
  const ui = G.ui, S = ctx.S;
  if (fresh) { G.placeActor(G.filch, SX + 2, 0, -22, Math.PI); G.placeActor(G.cat, SX + 2.8, 0, -21.4, Math.PI); G.setCameraBehind(G.filch); await ui.fade(0, 600); ui.showHUD(true); }
  if (G.active !== G.filch) G.switchActor(G.filch);
  ctx.P.face = false;
  await ctx.percyTo([V(S.boardDoor.x + 1.0, 0, S.boardDoor.z + 1.2)], 2.6);
  ctx.P.face = true;
  G.audio.whoosh && G.audio.whoosh();
  ui.toast('Der Zug pfeift!', 1500);
  ui.setObjective('Steig in den <b>Zug</b> ein.');
  const mk = G.addMarker(S.boardDoor, 2.6);
  await new Promise((resolve) => {
    G.addInteract({ pos: S.boardDoor, r: 1.9, label: 'Einsteigen', onDone: resolve });
  });
  mk.remove();
  G.controlLock = true;
  await G.say([
    { who: 'percy', text: 'Das Abteil ganz hinten ist für Sie reserviert, Mr. Filch. Mit Katzenkorb.' },
    { who: 'filch', text: 'Hmpf. Sag deinen Brüdern, ich hab ein Auge auf sie. Auf ALLE.' },
    { who: 'percy', text: 'Das … sage ich ihnen jedes Jahr, Mr. Filch.' },
  ]);
  await ui.fade(1, 1200);
  ui.setObjective(null);
  G.controlLock = false;
}
