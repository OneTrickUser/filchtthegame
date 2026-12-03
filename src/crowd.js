// Ein paar Schüler (und Erwachsene), die herumstehen, sich unterhalten oder von Raum zu Raum laufen.
// Sie schauen Filch nach, machen Platz, sagen mal was – und lassen sich mit E ermahnen (etwas Ansehen).
import * as THREE from 'three';
import { makeChar, animateHumanoid } from './characters.js';

const HOUSES = [['#8a1414', '#d8a830'], ['#1a5a2a', '#b8bcc0'], ['#1a2a6a', '#a87a3a'], ['#d8b020', '#1a1a1a']];
const HAIR = ['#241a14', '#4a3020', '#6a4426', '#8a6a3a', '#c0a060', '#1a1612', '#7a3a1a', '#3a2a1e'];
const SKIN = ['#efc9a6', '#e8c09a', '#d8a880', '#c08a64', '#8a5a3a', '#f2d2b4'];

const SCOLD = ['Nicht rennen in den Gängen!', 'Hände weg von den Rüstungen!', 'Schuhe abtreten! Hier wurde gewischt!', 'Ich hab dich im Auge, Bürschchen.',
  'Noch ein Mucks und es gibt Nachsitzen!', 'Was lungert ihr hier rum?', 'Das melde ich!', 'Ab mit euch, aber leise!'];
const REPLY = ['Ja, Mr. Filch.', 'Wir gehen ja schon!', "'Tschuldigung …", 'Ich hab gar nichts gemacht!', '*murmelt* Alter Griesgram …', 'Kommt nicht wieder vor.'];
const PASS_FILCH = ['Psst – Filch!', 'Guten Abend, Mr. Filch …', 'Schnell, weg hier.', 'Bloß nicht auffallen.', 'Der hat schon wieder schlechte Laune.', 'Schinken.'];
const PASS_CAT = ['Ist das seine Katze?', 'Die Katze petzt alles!', 'Mrs. Norris … dann ist er nicht weit.', 'Miez, miez … lieber nicht.'];

let seedN = 500;
export function randomStudent(rand, o = {}) {
  const female = rand() < 0.5, h = HOUSES[Math.floor(rand() * 4)];
  const styles = female ? ['long', 'straight', 'long'] : ['mop', 'side', 'tousled', 'buzz', 'slick'];
  return { base: 'student', female, head: female ? 'f' : rand() < 0.3 ? 'r' : 'm', house1: h[0], house2: h[1], hair: HAIR[Math.floor(rand() * HAIR.length)],
    hairStyle: styles[Math.floor(rand() * styles.length)], skin: SKIN[Math.floor(rand() * SKIN.length)], iris: ['#4a7ab0', '#5a4030', '#3a6a4a', '#6a5030'][Math.floor(rand() * 4)],
    freckles: rand() < 0.2, skirtOn: female && rand() < 0.6, trousers: '#34343c', tie: true, sweater: '#6a6a70', scale: 0.9 + rand() * 0.16, seed: seedN++, ...o };
}

// defs: [{ type:'group', at:V, n:3 | specs:[…], r }, { type:'walker', route:[V…], spec }, { type:'single', at:V, yaw }]
export function setupCrowd(G, defs, opt = {}) {
  let rnd = opt.seed || 4242;
  const rand = () => ((rnd = (rnd * 16807) % 2147483647) / 2147483647);
  const C = { npcs: [], groups: [], active: opt.active || (() => true), built: false };
  const jobs = [];
  for (const d of defs) {
    if (d.type === 'group') {
      const specs = d.specs || Array.from({ length: d.n || 3 }, () => randomStudent(rand));
      const grp = { center: d.at.clone(), members: [], talker: 0, nextSwap: 3 + rand() * 3, it: null, cool: 0, lines: d.lines, linesAt: -99, noScold: d.noScold, scoldText: d.scoldText };
      C.groups.push(grp);
      specs.forEach((sp, i) => {
        const a = (i / specs.length) * Math.PI * 2 + (d.rot || 0), r = d.r || 0.75;
        jobs.push(() => {
          const p = d.at.clone().add(new THREE.Vector3(Math.sin(a) * r, 0, Math.cos(a) * r));
          const n = makeNpc(sp, p);
          n.group = grp; n.baseYaw = Math.atan2(d.at.x - p.x, d.at.z - p.z); n.obj.rotation.y = n.baseYaw;
          grp.members.push(n);
        });
      });
    } else if (d.type === 'walker') {
      jobs.push(() => { const n = makeNpc(d.spec || randomStudent(rand), d.route[0]); n.route = d.route; n.leg = 0; n.wait = 1 + rand() * 3; n.paths = {}; n.speed = d.speed || 1.35; });
    } else if (d.type === 'single') {
      jobs.push(() => { const n = makeNpc(d.spec || randomStudent(rand), d.at); n.baseYaw = d.yaw || 0; n.obj.rotation.y = n.baseYaw; n.solo = true; });
    }
  }
  function makeNpc(spec, p) {
    const o = makeChar(spec);
    o.position.copy(p);
    o.traverse((m) => { if (m.isMesh) m.castShadow = true; });
    o.userData.noSway = !!opt.noSway;
    o.userData.idle = { type: 'look', rate: 0.8 + rand() * 0.4, ph: rand() * 100 };
    G.scene.add(o);
    const col = { x: p.x, z: p.z, y: p.y, r: 0.3, on: true };
    G.npcColliders.push(col);
    const n = { obj: o, col, cool: 0, sayT: -99, look: 0 };
    C.npcs.push(n);
    return n;
  }
  // eine Figur pro Bild bauen (kein Ruckeln)
  G.updaters.push(() => { const j = jobs.shift(); if (j) { j(); return true; } C.built = true; setupInteracts(); return false; });

  const headPos = (n) => n.obj.position.clone().setY(n.obj.position.y + 1.85 * (n.obj.userData.spec?.scale || 1));
  const say = (n, text, ms = 2400) => { n.sayT = G.t; G.ui.bubble(text, () => (C.visible ? G.screenPos(headPos(n)) : null), ms); };
  const pick = (L) => L[Math.floor(Math.random() * L.length)];

  // Ermahnen: eine Interaktion pro Gruppe bzw. pro Einzelfigur
  function offer(target) {
    const pos = () => (target.members ? target.center : target.obj.position);
    target.it = G.addInteract({ pos, r: target.members ? 2.3 : 1.7, actor: 'filch', label: 'Ermahnen', extra: true,
      cond: () => C.visible && G.t > target.cool,
      onDone: () => {
        target.it = null; target.cool = G.t + 35;
        say({ obj: G.filch.obj, sayT: 0 }, pick(SCOLD), 2200);
        const who = target.members ? target.members[Math.floor(Math.random() * target.members.length)] : target;
        setTimeout(() => say(who, pick(REPLY)), 900);
        if (target.members) target.members.forEach((m) => { m.spooked = G.t + 4; m.sayT = G.t + 20; });
        else { target.spooked = G.t + 4; target.sayT = G.t + 20; target.wait = Math.max(target.wait || 0, 2.5); }
        G.addAnsehen(1);
      } });
  }
  function setupInteracts() {
    for (const g of C.groups) if (!g.noScold) offer(g);
    for (const n of C.npcs) if (!n.group) offer(n);
  }

  const tmp = new THREE.Vector3();
  const turnTo = (n, yaw, k) => { let d = yaw - n.obj.rotation.y; d = Math.atan2(Math.sin(d), Math.cos(d)); n.obj.rotation.y += d * k; };
  G.npcs.push({
    update: (dt, t) => {
      const act = C.active();
      C.visible = act;
      for (const n of C.npcs) { n.obj.visible = act; n.col.on = act; }
      if (!act) return;
      const F = G.filch.obj.position, A = G.active.obj.position, isCat = G.active === G.cat;
      // Interaktionen nach Abkühlzeit wieder anbieten
      if (C.built) { for (const g of C.groups) if (!g.noScold && !g.it && t > g.cool) offer(g); for (const n of C.npcs) if (!n.group && !n.it && t > n.cool) offer(n); }
      // Gruppen mit festem Gespräch: spielen es ab, wenn man vorbeikommt
      for (const g of C.groups) if (g.lines && g.members.length && t - g.linesAt > 45 && !G.ui.dialogActive && Math.hypot(A.x - g.center.x, A.z - g.center.z) < 7) {
        g.linesAt = t;
        g.lines.forEach(([who, text], i) => setTimeout(() => { const m = g.members[who]; if (m && C.visible) { say(m, text, 2600); g.talker = who; g.nextSwap = 3; } }, i * 2900));
      }
      for (const g of C.groups) { g.nextSwap -= dt; if (g.nextSwap < 0) { g.talker = (g.talker + 1) % Math.max(1, g.members.length); g.nextSwap = 3 + Math.random() * 4; } }
      for (const n of C.npcs) {
        const p = n.obj.position, u = n.obj.userData;
        const dF = Math.hypot(F.x - p.x, F.z - p.z), dA = Math.hypot(A.x - p.x, A.z - p.z);
        if (dA > 60) { n.col.x = p.x; n.col.z = p.z; continue; } // weit weg: nichts berechnen
        let speed = 0;
        // Laufen
        if (n.route) {
          const blockedAhead = dF < 1.6 && Math.cos(Math.atan2(F.x - p.x, F.z - p.z) - n.obj.rotation.y) > 0.3;
          if (n.wait > 0) n.wait -= dt;
          else if (!blockedAhead && !(n.spooked > t)) {
            const key = n.leg;
            if (!n.paths[key]) {
              const from = n.route[n.leg], to = n.route[(n.leg + 1) % n.route.length];
              n.paths[key] = G.findPath(from, to, 0.3, opt.bounds) || [from.clone(), to.clone()];
              n.st = { path: n.paths[key], k: 0 };
            }
            if (!n.st || n.st.path !== n.paths[key]) n.st = { path: n.paths[key], k: 0 };
            if (!G.followPath(n.obj, n.st, n.speed, dt)) { n.leg = (n.leg + 1) % n.route.length; n.st = null; n.wait = 2 + Math.random() * 5; }
            else speed = n.speed;
          }
        }
        // Kopf/Körper: zu Filch (oder Katze) schauen, wenn sie nah sind, sonst zur Gruppe
        let lookYaw = null;
        if (dA < 4.5) lookYaw = Math.atan2(A.x - p.x, A.z - p.z);
        if (!speed) {
          if (lookYaw !== null && dA < 3) turnTo(n, lookYaw, Math.min(1, dt * 2.5));
          else if (n.baseYaw !== undefined) turnTo(n, n.baseYaw, Math.min(1, dt * 1.5));
        }
        const rel = lookYaw !== null ? Math.atan2(Math.sin(lookYaw - n.obj.rotation.y), Math.cos(lookYaw - n.obj.rotation.y)) : 0;
        u.headYaw = THREE.MathUtils.lerp(u.headYaw || 0, Math.max(-1.1, Math.min(1.1, rel)), Math.min(1, dt * 4));
        if (n.group) u.idle.type = n.group.members[n.group.talker] === n ? 'talk' : 'listen';
        animateHumanoid(n.obj, speed, dt, t);
        n.col.x = p.x; n.col.z = p.z; n.col.y = p.y;
        // Spruch im Vorbeigehen (selten)
        if (dA < 3.2 && t - n.sayT > 25 && Math.random() < dt * 0.6 && !G.ui.dialogActive) say(n, pick(isCat ? PASS_CAT : PASS_FILCH));
      }
    },
  });
  return C;
}
