// Peeves als halber Verbündeter: Beim Anschleichen an die Zwillinge bietet er an, sie abzulenken.
// Meistens klappt das – manchmal kann er sich aber nicht beherrschen und verpetzt Filch.
import * as THREE from 'three';
import { makePeeves, animatePeeves } from './characters.js';

const V = (x, y, z) => new THREE.Vector3(x, y, z);
const TAUNT_TWINS = ['Huhu, Weasleys! Hier oben! Bäääh!', 'Rotschöpfe, Rotschöpfe, Stinkbombendiebe!', 'Wer hat Peevesys Stinkbomben geklaut? IHR!', 'Hey, ihr zwei! Eure Mama hat angerufen! Hihi!'];
const DONE = ['Den Rest machst du, Filchi! Hihi!', 'Schnell jetzt, Hausmeisterchen!', 'Peevesy war nie hier!'];
const BETRAY = ['… und FILCHI ist übrigens DA DRÜBEN! Hihihi!', 'Oh – psst, Filch schleicht sich gerade an! Ups. Hihi!'];

export function peevesHelper(G, T, opt = {}) {
  const ui = G.ui, scene = G.scene;
  const pv = makePeeves();
  pv.scale.setScalar(1.2);
  pv.visible = false;
  scene.add(pv);
  const H = { pv, state: 'away', next: G.t + (opt.delay ?? 6), uses: 0, helped: false, it: null, target: V(0, 0, 0), stopped: false };
  const head = () => pv.position.clone().setY(pv.position.y + 1.0);
  const bubble = (text, ms = 2600) => ui.bubble(text, () => (pv.visible ? G.screenPos(head()) : null), ms);

  function hoverSpot() {
    const f = G.filch.obj.position, yaw = G.filch.obj.rotation.y;
    return V(f.x - Math.sin(yaw + 0.9) * 1.6, f.y + 1.7, f.z - Math.cos(yaw + 0.9) * 1.6);
  }
  // Ablenkpunkt: von George aus möglichst weg von Filch und mit freier Sicht
  function distractSpot() {
    const g = T.george.position, f = G.filch.obj.position;
    const away = Math.atan2(g.x - f.x, g.z - f.z);
    let best = null, bs = -1;
    for (const da of [0, 0.5, -0.5, 1.0, -1.0, 1.5, -1.5]) {
      const a = away + da, free = G.sightDist(g.x, g.z, g.y + 1.6, Math.sin(a), Math.cos(a), 5, g.y);
      const sc = Math.min(free, 4) - Math.abs(da) * 0.4;
      if (sc > bs) { bs = sc; best = { a, d: Math.max(1.8, Math.min(free - 0.6, 4)) }; }
    }
    return V(g.x + Math.sin(best.a) * best.d, g.y + 2.2, g.z + Math.cos(best.a) * best.d);
  }
  function offer() {
    if (H.it) return;
    H.it = G.addInteract({ pos: () => pv.position.clone().setY(G.filch.obj.position.y), r: 2.6, label: 'Peeves: Ablenken!', extra: true,
      cond: () => H.state === 'hover' && T.state === 'idle' && G.active === G.filch,
      onDone: () => { H.it = null; distract(); } });
  }
  function distract() {
    H.uses++;
    H.state = 'distract';
    H.target = distractSpot();
    G.audio.whoosh();
    // ab dem zweiten Mal kann er manchmal nicht anders
    H.betray = H.uses > 1 && Math.random() < 0.25;
    H.phaseT = G.t;
  }

  async function arrive(first) {
    H.state = 'arrive';
    pv.visible = true;
    const f = G.filch.obj.position;
    pv.position.set(f.x + 8, f.y + 7, f.z + 8);
    H.target = hoverSpot();
    G.audio.cackle();
    if (first) {
      const t0 = G.t;
      await G.waitUntil(() => pv.position.distanceTo(hoverSpot()) < 1.5 || G.t - t0 > 4);
      await G.say([
        { who: 'peeves', text: 'Psssst! Filchi! Die zwei Rotschöpfe haben Peevesys Stinkbomben geklaut! MEINE Stinkbomben!' },
        { who: 'filch', text: 'DEINE? Die hast du mir vorhin noch in den Hof geworfen!' },
        { who: 'peeves', text: 'Eben! Stinkbomben werfen darf nur Peevesy. Peevesy lenkt sie ab – und du schnappst sie dir.' },
        { who: 'filch', text: 'Ich mache keine Geschäfte mit Poltergeistern.' },
        { who: 'peeves', text: 'Dann eben nicht! … Peevesy schwebt trotzdem hier rum. Falls du es dir anders überlegst. Hihi!' },
      ]);
      ui.tip('Geh zu <b>Peeves</b> und drück <b>E</b>: Er lenkt die Zwillinge kurz ab – meistens jedenfalls.', 9000);
    } else {
      bubble('Peevesy ist wieder daaa!', 2000);
    }
    H.state = 'hover';
    offer();
  }

  H.npc = {
    update: (dt, t) => {
      if (H.stopped) return;
      if (H.state === 'away') {
        if (t > H.next && T.state === 'idle' && !ui.dialogActive && G.state === 'play') { const first = !H.introduced; H.introduced = true; arrive(first); }
        return;
      }
      animatePeeves(pv, dt, t);
      if (H.state === 'hover' || H.state === 'arrive') H.target = hoverSpot();
      const k = Math.min(1, dt * (H.state === 'distract' ? 2.2 : 1.8));
      pv.position.lerp(H.target, k);
      // Blick: zu Filch beim Schweben, zu den Zwillingen beim Ablenken
      const look = H.state === 'distract' ? T.george.position : G.filch.obj.position;
      const yaw = Math.atan2(look.x - pv.position.x, look.z - pv.position.z);
      let d = yaw - pv.rotation.y; d = Math.atan2(Math.sin(d), Math.cos(d)); pv.rotation.y += d * Math.min(1, dt * 5);

      if (H.state === 'distract') {
        const arrived = pv.position.distanceTo(H.target) < 0.8;
        if (arrived && !H.taunted) {
          H.taunted = true; H.phaseT = t;
          G.audio.cackle();
          bubble(TAUNT_TWINS[Math.floor(Math.random() * TAUNT_TWINS.length)], 2800);
          T.distract = { pos: pv.position, until: t + 7 };
          if (H.betray) setTimeout(() => { if (T.state !== 'idle' || H.stopped) return; bubble(BETRAY[Math.floor(Math.random() * BETRAY.length)], 2600); T.distract = null; T.meter = Math.max(T.meter, 0.55); }, 3000);
        }
        if (H.taunted && t - H.phaseT > 7.2) {
          H.taunted = false; H.helped = true;
          if (!H.betray) bubble(DONE[Math.floor(Math.random() * DONE.length)], 2200);
          H.state = 'leave'; H.target = pv.position.clone().add(V(6, 9, 6));
          H.phaseT = t;
        }
        if (T.state !== 'idle') { T.distract = null; H.taunted = false; H.state = 'leave'; H.target = pv.position.clone().add(V(6, 9, 6)); H.phaseT = t; }
      } else if (H.state === 'leave' && t - H.phaseT > 2.5) {
        pv.visible = false; H.state = 'away'; H.next = t + 20;
      }
    },
  };
  G.npcs.push(H.npc);
  H.stop = () => {
    H.stopped = true;
    if (H.it) G.removeInteract(H.it);
    T.distract = null;
    G.npcs.splice(G.npcs.indexOf(H.npc), 1);
    scene.remove(pv);
  };
  return H;
}
