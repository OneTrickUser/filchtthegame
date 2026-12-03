// Filch – Sieben Jahre Hogwarts · Hauptprogramm
import { EffectComposer } from 'three/examples/jsm/postprocessing/EffectComposer.js';
import { RenderPass } from 'three/examples/jsm/postprocessing/RenderPass.js';
import { UnrealBloomPass } from 'three/examples/jsm/postprocessing/UnrealBloomPass.js';
import { ShaderPass } from 'three/examples/jsm/postprocessing/ShaderPass.js';
import { OutputPass } from 'three/examples/jsm/postprocessing/OutputPass.js';
import * as THREE from 'three';
import { buildWorld } from './world.js';
import { makeFilch, makeCat, makeStudent, makeChar, makePeeves, animateHumanoid, animateCat, animatePeeves } from './characters.js';
import { ROSTER } from './roster.js';
import { Audio } from './audio.js';
import { UI, SPEAKERS } from './ui.js';
import { runChapter1, CH1_STEPS } from './chapter1.js';
import { runPrologue, PRO_STEPS } from './prologue.js';
import { setupCrowd } from './crowd.js';
import { PERCY, BOMBER } from './roster.js';
import { loadModels } from './rig.js';
import { setupGallery } from './gallery.js';

const SAVE_KEY = 'filch_save_v1';
const STEP_H = 0.55;

class Game {
  constructor() {
    this.canvas = document.getElementById('gl');
    this.renderer = new THREE.WebGLRenderer({ canvas: this.canvas, antialias: true, powerPreference: 'high-performance' });
    this.renderer.setPixelRatio(Math.min(window.devicePixelRatio, 1.5));
    this.renderer.setSize(window.innerWidth, window.innerHeight);
    this.renderer.shadowMap.enabled = true;
    this.renderer.shadowMap.type = THREE.PCFSoftShadowMap;
    this.renderer.toneMapping = THREE.ACESFilmicToneMapping;
    this.renderer.toneMappingExposure = 1.05;
    this.renderer.outputColorSpace = THREE.SRGBColorSpace;

    this.scene = new THREE.Scene();
    this.scene.fog = new THREE.Fog(0xd8bfd0, 70, 320);
    this.camera = new THREE.PerspectiveCamera(62, window.innerWidth / window.innerHeight, 0.1, 1200);
    this.setupFX();

    this.audio = new Audio();
    this.ui = new UI(this.audio);
    this.W = buildWorld(this.scene, this.renderer);

    // Figuren
    this.filch = this.makeActor(makeFilch(), 'filch', 0.38);
    this.cat = this.makeActor(makeCat(), 'cat', 0.22);
    this.active = this.filch;
    try { this.makePortraits(); } catch (e) { console.warn('Portraits', e); }

    this.keys = {};
    this.pressed = {};
    this.mouse = { dx: 0, dy: 0, down: false };
    this.cam = { yaw: Math.PI, pitch: 0.28, dist: 4.4, curDist: 4.4 };
    this.state = 'title';
    this.t = 0;
    this.waiters = [];
    this.updaters = [];
    this.interactables = [];
    this.markers = [];
    this.pickups = [];
    this.npcs = [];
    this.npcColliders = []; // umherstehende Schüler (Kreise)
    this.ansehen = 30;
    this.conf = 0;
    this.stamina = 1;
    this.carry = null;
    this.controlLock = false;
    this.ray = new THREE.Raycaster();
    this.stepAcc = 0;
    this.save = this.loadSave();
    const q = new URLSearchParams(location.search);
    this.testDt = q.get('dt') ? parseFloat(q.get('dt')) : 0;

    this.markerTex = this.makeMarkerTex();
    this.bindInput();
    this.bindMenus();
    window.addEventListener('resize', () => this.onResize());

    this.filch.obj.position.set(0, 0, -14);
    this.cat.obj.position.set(1, 0, -15);
    setupGallery(this);
    // ein paar Schüler im Schloss: Gruppen im Hof, einer im Korridor, zwei laufen zwischen Hof und Korridor
    const V3 = (x, y, z) => new THREE.Vector3(x, y, z);
    this.castleCrowd = setupCrowd(this, [
      { type: 'group', at: V3(-5, 0, 13), n: 3, r: 0.8 },
      { type: 'group', at: V3(11.5, 0, -16), n: 2, r: 0.6, rot: 1.2 },
      { type: 'single', at: V3(-3.2, 0, -48.5), yaw: Math.PI / 2 },
      // kleines Easter Egg im Korridor
      { type: 'group', at: V3(2.3, 0, -57.2), specs: [ROSTER[0].chars[5][1], ROSTER[0].chars[6][1]], r: 0.7, rot: Math.PI / 2, noScold: true,
        lines: [[1, 'Hagrid? Ist das nicht dieser hässliche, haarige Kerl?'], [0, 'Sie haben „fett“ vergessen.']] },
      { type: 'walker', route: [V3(-8, 0, 3), V3(0, 0, -28), V3(-1.5, 0, -51)] },
      { type: 'walker', route: [V3(6, 0, -11), V3(-6, 0, -3), V3(-2, 0, 16), V3(12, 0, 17)] },
    ], { seed: 1234, active: () => !this.inStation && this.state !== 'title' });
    this.clock = new THREE.Clock();
    this.renderer.setAnimationLoop(() => this.loop());
  }

  // Sprecherbilder für Dialoge: echte Köpfe der Figuren einmal rendern und als Bild ablegen
  makePortraits() {
    const sc = new THREE.Scene();
    sc.background = new THREE.Color('#4a3622');
    sc.add(new THREE.HemisphereLight(0xfff0e0, 0x403020, 1.5));
    const key = new THREE.DirectionalLight(0xffe8d0, 2.4); key.position.set(-1.5, 2, 3); sc.add(key);
    const rim = new THREE.DirectionalLight(0xc8d8ff, 1.3); rim.position.set(2, 1.5, -2); sc.add(rim);
    const R = this.renderer, el = R.domElement;
    const cam = new THREE.PerspectiveCamera(24, el.width / el.height, 0.01, 50);
    const cv = document.createElement('canvas'); cv.width = cv.height = 192;
    const ctx = cv.getContext('2d');
    const twin = (l) => makeStudent({ hair: '#b5662f', freckles: true, seed: 41, letter: l });
    const list = [
      ['filch', () => makeFilch(), 0.12, 0.22],
      ['fred', () => twin('F'), 0.09, 0.24],
      ['george', () => twin('G'), 0.09, 0.24],
      ['peeves', () => makePeeves(), 0.0, 0.3],
      ['norris', () => makeCat(), 0.0, 0.17],
      ['percy', () => makeChar(PERCY), 0.1, 0.24],
      ['schueler', () => makeChar(BOMBER), 0.09, 0.22],
    ];
    for (const [k, build, up, rad] of list) {
      const o = build(); sc.add(o); o.updateMatrixWorld(true);
      if (k === 'george') o.rotation.y = -0.25; else o.rotation.y = 0.25;
      o.updateMatrixWorld(true);
      const hp = new THREE.Vector3(); o.userData.head.getWorldPosition(hp); hp.y += up;
      const dist = rad / Math.tan(THREE.MathUtils.degToRad(cam.fov / 2));
      cam.position.set(hp.x, hp.y + 0.03, hp.z + dist); cam.lookAt(hp);
      R.render(sc, cam);
      const S = Math.min(el.width, el.height);
      ctx.drawImage(el, (el.width - S) / 2, (el.height - S) / 2, S, S, 0, 0, 192, 192);
      SPEAKERS[k].img = cv.toDataURL('image/png');
      sc.remove(o);
    }
  }

  makeActor(obj, kind, radius) {
    this.scene.add(obj);
    return { obj, kind, radius, vy: 0, speed: 0, yaw: 0, ground: 0 };
  }

  // ---------- Speichern ----------
  loadSave() { try { return JSON.parse(localStorage.getItem(SAVE_KEY)); } catch { return null; } }
  writeSave(data) {
    this.save = { ...data, ansehen: this.ansehen, conf: this.conf, collected: this.collected || [] };
    try { localStorage.setItem(SAVE_KEY, JSON.stringify(this.save)); } catch { /* egal */ }
  }

  // ---------- Eingabe ----------
  bindInput() {
    addEventListener('keydown', (e) => {
      if (e.repeat) { this.keys[e.code] = true; return; }
      this.keys[e.code] = true;
      this.pressed[e.code] = true;
      if (['Space', 'KeyE'].includes(e.code) && this.ui.dialogActive) this.ui.advance();
      if (e.code === 'Escape' || e.code === 'KeyP') {
        if (this.state === 'play') this.pause(); else if (this.state === 'pause' && performance.now() - this.pauseTime > 400) this.resume(true);
      }
      if (e.code === 'KeyG') { this.fx = !this.fx; try { localStorage.setItem('filch_fx', this.fx ? '1' : '0'); } catch (er) {} this.ui.toast(this.fx ? 'Grafik-Effekte an' : 'Grafik-Effekte aus (schneller)', 1200); }
      if (e.code === 'KeyM') { const on = this.audio.toggleMusic(); this.ui.toast(on ? 'Musik an' : 'Musik aus', 1000); }
      if (e.code === 'KeyN') this.skipTask();
      if (e.code === 'KeyC' && this.state === 'play') this.sneakOn = !this.sneakOn;
      if (e.code === 'KeyL' && this.state === 'play') {
        this.lanternMode = ((this.lanternMode || 0) + 1) % 3;
        const u = this.filch.obj.userData;
        u.lanternStowed = this.lanternMode === 2;
        if (u.lanternGlass) u.lanternGlass.material.emissiveIntensity = this.lanternMode === 0 ? 1.6 : 0.05;
        this.audio.pickup && this.audio.pickup();
        this.ui.toast(['Laterne an', 'Laterne aus', 'Laterne weggesteckt'][this.lanternMode], 1000);
      }
      if (e.code === 'Space') e.preventDefault();
    });
    addEventListener('keyup', (e) => { this.keys[e.code] = false; });
    // Schutz: Strg+W / Tab schließen während des Spiels nachfragen
    addEventListener('beforeunload', (e) => { if (this.state === 'play' || this.state === 'pause') { e.preventDefault(); e.returnValue = ''; } });
    addEventListener('blur', () => { this.keys = {}; });
    this.canvas.addEventListener('mousedown', () => {
      this.mouse.down = true;
      if (this.ui.dialogActive) this.ui.advance();
      if (this.state === 'play' && document.pointerLockElement !== this.canvas) {
        try { this.canvas.requestPointerLock()?.catch?.(() => {}); } catch { /* ok */ }
      }
    });
    document.getElementById('dialog').addEventListener('mousedown', () => this.ui.advance());
    addEventListener('mouseup', () => { this.mouse.down = false; });
    addEventListener('mousemove', (e) => {
      if (document.pointerLockElement === this.canvas || this.mouse.down) {
        this.mouse.dx += e.movementX; this.mouse.dy += e.movementY;
      }
    });
    document.addEventListener('pointerlockchange', () => {
      if (document.pointerLockElement === this.canvas) this.wasLocked = true;
      else if (this.wasLocked && this.state === 'play') {
        this.wasLocked = false;
        // direkt nach dem Fortsetzen verliert der Browser die Maus manchmal noch einmal – dann nicht gleich wieder pausieren
        if (performance.now() - (this.resumeTime || 0) > 800) this.pause();
      }
    });
  }

  bindMenus() {
    const $ = (id) => document.getElementById(id);
    $('bCont').disabled = !this.save;
    $('bNew').onclick = () => this.startGame(0, true, 0);
    $('bCont').onclick = () => this.startGame(this.save?.step ?? 0, false, this.save?.chapter ?? 1);
    $('bCtrl').onclick = () => { $('title').classList.add('hidden'); $('ctrlScreen').classList.remove('hidden'); };
    $('bBack').onclick = () => { $('ctrlScreen').classList.add('hidden'); $('title').classList.remove('hidden'); };
    $('bResume').onclick = () => this.resume();
    $('bMusic').onclick = () => { const on = this.audio.toggleMusic(); $('bMusic').textContent = 'Musik: ' + (on ? 'An' : 'Aus'); };
    $('bCheckpoint').onclick = () => { this.writeSave(this.save); this.state = 'leaving'; location.hash = 'cont'; location.reload(); };
    $('bMenu').onclick = () => { this.state = 'leaving'; location.hash = ''; location.reload(); };
    if (location.hash === '#cont' && this.save) { location.hash = ''; setTimeout(() => this.startGame(this.save.step, false, this.save.chapter ?? 1), 50); }
  }

  pause() {
    this.state = 'pause';
    this.pauseTime = performance.now();
    document.getElementById('pause').classList.remove('hidden');
    if (document.pointerLockElement) document.exitPointerLock();
  }
  resume(byKey = false) {
    document.getElementById('pause').classList.add('hidden');
    this.state = 'play';
    this.resumeTime = performance.now();
    this.wasLocked = false;
    this.clock.getDelta();
    // Mit Esc fortgesetzt: Maus nicht sofort wieder einfangen (sonst wertet der Browser die Esc-Taste als
    // "Maus freigeben" und das Pausenmenü springt gleich wieder auf). Ein Klick ins Bild fängt sie wieder.
    if (byKey) { this.ui.toast('Klick ins Bild für die Maussteuerung', 1600); return; }
    try { this.canvas.requestPointerLock()?.catch?.(() => {}); } catch { /* ok */ }
  }

  startGame(step, fresh, chapter = 1) {
    this.sneakOn = false;
    this.audio.init();
    this.audio.startMusic();
    document.getElementById('title').classList.add('hidden');
    if (fresh) { this.ansehen = 30; this.conf = 0; this.collected = []; }
    else if (this.save) { this.ansehen = this.save.ansehen ?? 30; this.conf = this.save.conf ?? 0; this.collected = this.save.collected || []; }
    this.ui.setAnsehen(this.ansehen); this.ui.setConf(this.conf);
    this.state = 'play';
    this.ui.showHUD(true);
    try { this.canvas.requestPointerLock()?.catch?.(() => {}); } catch { /* ok */ }
    (async () => {
      if (chapter === 0) { await runPrologue(this, step); step = 0; }
      await runChapter1(this, step);
    })().catch((e) => console.error(e));
  }

  // ---------- Hilfsfunktionen für Story-Skripte ----------
  // Aufgabe sofort erledigen (Taste N): eigene Überspring-Funktion der Aufgabe oder alle offenen Aufgaben-Interaktionen abschließen
  skipTask() {
    if (this.state !== 'play' || this.ui.dialogActive || this.controlLock) return false;
    if (this.skipFn) { const f = this.skipFn; this.skipFn = null; f(); this.ui.toast('Aufgabe übersprungen', 1200); return true; }
    let n = 0;
    for (let k = 0; k < 40; k++) {
      const it = this.interactables.find((i) => !i.extra && i.active && (!i.cond || i.cond()));
      if (!it) break;
      this.removeInteract(it);
      if (it.onProgress) it.onProgress(1);
      it.onDone(); n++;
    }
    if (n) this.ui.toast('Aufgabe übersprungen', 1200);
    return n > 0;
  }
  waitUntil(fn) { return new Promise((res) => this.waiters.push({ fn, res })); }
  wait(sec) { const end = this.t + sec; return this.waitUntil(() => this.t >= end); }
  async say(lines) {
    this.controlLock = true;
    await this.ui.dialog(lines);
    this.controlLock = false;
    this.lastSay = this.t;
  }
  addAnsehen(v, why) {
    this.ansehen = Math.max(0, Math.min(100, this.ansehen + v));
    this.ui.setAnsehen(this.ansehen);
    this.ui.toast(`${v > 0 ? '+' : ''}${v} Ansehen${why ? '<br><small>' + why + '</small>' : ''}`, 1800);
  }
  addConf(n) { this.conf += n; this.ui.setConf(this.conf); }

  addInteract(o) {
    const it = { r: 1.6, actor: 'filch', hold: 0, progress: 0, active: true, ...o };
    this.interactables.push(it);
    return it;
  }
  removeInteract(it) { it.active = false; this.interactables = this.interactables.filter((x) => x !== it); }

  addMarker(getPos, h = 2.6) {
    const sp = new THREE.Sprite(new THREE.SpriteMaterial({ map: this.markerTex, depthTest: false, transparent: true }));
    sp.scale.set(0.55, 0.75, 1);
    sp.renderOrder = 10;
    this.scene.add(sp);
    const mk = { sp, getPos: typeof getPos === 'function' ? getPos : () => getPos, h };
    this.markers.push(mk);
    return { remove: () => { this.scene.remove(sp); this.markers = this.markers.filter((m) => m !== mk); } };
  }
  makeMarkerTex() {
    const c = document.createElement('canvas'); c.width = 64; c.height = 88;
    const ctx = c.getContext('2d');
    ctx.fillStyle = '#ffd34a'; ctx.strokeStyle = '#5a3a08'; ctx.lineWidth = 5;
    ctx.beginPath(); ctx.moveTo(10, 10); ctx.lineTo(54, 10); ctx.lineTo(54, 44); ctx.lineTo(62, 44); ctx.lineTo(32, 82); ctx.lineTo(2, 44); ctx.lineTo(10, 44); ctx.closePath();
    ctx.fill(); ctx.stroke();
    const t = new THREE.CanvasTexture(c); t.colorSpace = THREE.SRGBColorSpace;
    return t;
  }

  addPickup(id, mesh, pos, onPick) {
    if ((this.collected || []).includes(id)) return;
    mesh.position.copy(pos);
    this.scene.add(mesh);
    this.pickups.push({ id, mesh, base: pos.y, onPick });
  }

  tween(vec, to, dur, ease = (k) => k * k * (3 - 2 * k)) {
    const from = vec.clone();
    const start = this.t;
    return new Promise((res) => {
      this.updaters.push(function upd(g) {
        const k = Math.min(1, (g.t - start) / dur);
        vec.lerpVectors(from, to, ease(k));
        if (k >= 1) { res(); return false; }
        return true;
      });
    });
  }

  placeActor(a, x, y, z, yaw) {
    a.obj.position.set(x, y, z);
    a.vy = 0;
    if (yaw !== undefined) { a.yaw = yaw; a.obj.rotation.y = yaw; }
  }
  setCameraBehind(a) { this.cam.yaw = a.yaw + Math.PI; }

  switchActor(to) {
    if (to === this.active) return;
    this.active = to;
    this.ui.setChar(to.kind);
    this.cam.dist = to.kind === 'cat' ? 2.8 : 4.4;
    if (to.kind === 'cat') this.audio.meow();
  }

  screenPos(v) {
    const p = v.clone().project(this.camera);
    if (p.z > 1) return null;
    return { x: (p.x * 0.5 + 0.5) * innerWidth, y: (-p.y * 0.5 + 0.5) * innerHeight };
  }

  // ---------- Physik ----------
  blocked(x, z, y, r, dyn = true) {
    for (const c of this.W.colliders) {
      if (c.top <= y + STEP_H || c.bottom >= y + 1.6) continue;
      const cx = Math.max(c.minX, Math.min(x, c.maxX));
      const cz = Math.max(c.minZ, Math.min(z, c.maxZ));
      if ((x - cx) ** 2 + (z - cz) ** 2 < r * r) return true;
    }
    if (dyn) for (const b of this.dynColliders || []) {
      if ((x - b.x) ** 2 + (z - b.z) ** 2 < (r + b.r) ** 2) return true;
    }
    if (dyn) for (const b of this.npcColliders) {
      if (b.on && (x - b.x) ** 2 + (z - b.z) ** 2 < (r + b.r) ** 2 && Math.abs(y - b.y) < 1.2) return true;
    }
    return false;
  }
  // Hindernis für den Blick? (auf Körperhöhe y, oder – mit Standhöhe base – alles ab Kniehöhe, z. B. Brüstungen, Kübel, Stufen)
  sightBlocks(c, y, base) {
    const lo = c.bottom ?? c.minY, hi = c.top ?? c.maxY;
    if (lo <= y && hi >= y) return true;
    return base !== undefined && hi > base + 0.45 && lo < base + 1.8;
  }
  // Wie weit reicht der Blick waagerecht ab (ox,oz)? Endet an Hindernissen und – wenn der Betrachter erhöht steht – an Kanten nach unten
  sightDist(ox, oz, y, dx, dz, max, base) {
    let best = max;
    const hit = (minX, maxX, minZ, maxZ) => {
      if (ox > minX && ox < maxX && oz > minZ && oz < maxZ) return; // steht selbst drin
      let t0 = 0, t1 = best;
      for (const [o, d, lo, hi] of [[ox, dx, minX, maxX], [oz, dz, minZ, maxZ]]) {
        if (Math.abs(d) < 1e-9) { if (o < lo || o > hi) return; continue; }
        let a = (lo - o) / d, b = (hi - o) / d; if (a > b) [a, b] = [b, a];
        t0 = Math.max(t0, a); t1 = Math.min(t1, b); if (t0 > t1) return;
      }
      best = Math.min(best, t0);
    };
    for (const c of this.W.colliders) if (this.sightBlocks(c, y, base)) hit(c.minX, c.maxX, c.minZ, c.maxZ);
    for (const c of this.W.sightBoxes || []) if (this.sightBlocks(c, y, base)) hit(c.minX, c.maxX, c.minZ, c.maxZ);
    if (base !== undefined && base > 0.3) {
      // erhöht (Terrasse): an der Kante endet der Blick auf diesem Boden
      for (let t = 0.25; t < best; t += 0.25) {
        if (Math.abs(this.groundAt(ox + dx * t, oz + dz * t, base + 0.1) - base) > 0.45) { best = t - 0.25 + this.edgeT(ox, oz, dx, dz, t - 0.25, t, base); break; }
      }
    }
    return best;
  }
  edgeT(ox, oz, dx, dz, a, b, base) { // Kante genauer finden (Bisektion)
    let lo = 0, hi = b - a;
    for (let k = 0; k < 6; k++) { const m = (lo + hi) / 2; if (Math.abs(this.groundAt(ox + dx * (a + m), oz + dz * (a + m), base + 0.1) - base) > 0.45) hi = m; else lo = m; }
    return lo;
  }
  // Sichtlinie frei? (Strecke gegen alle festen Hindernisse + reine Sichtblocker wie Büsche)
  sightClear(from, to) {
    const dx = to.x - from.x, dy = to.y - from.y, dz = to.z - from.z;
    const test = (minX, maxX, minY, maxY, minZ, maxZ) => {
      let t0 = 0, t1 = 1;
      for (const [o, d, lo, hi] of [[from.x, dx, minX, maxX], [from.y, dy, minY, maxY], [from.z, dz, minZ, maxZ]]) {
        if (Math.abs(d) < 1e-9) { if (o < lo || o > hi) return false; continue; }
        let a = (lo - o) / d, b = (hi - o) / d; if (a > b) [a, b] = [b, a];
        t0 = Math.max(t0, a); t1 = Math.min(t1, b); if (t0 > t1) return false;
      }
      return t1 > 0.02 && t0 < 0.98;
    };
    for (const c of this.W.colliders) if (test(c.minX, c.maxX, c.bottom, c.top, c.minZ, c.maxZ)) return false;
    for (const c of this.W.sightBoxes || []) if (test(c.minX, c.maxX, c.minY, c.maxY, c.minZ, c.maxZ)) return false;
    return true;
  }
  groundAt(x, z, y) {
    let g = 0;
    for (const c of this.W.colliders) {
      if (x >= c.minX && x <= c.maxX && z >= c.minZ && z <= c.maxZ && c.top <= y + STEP_H + 0.01 && c.top > g) g = c.top;
    }
    return g;
  }
  // steckt eine Figur in der Geometrie fest (z.B. in einer Stufe), nächsten freien Platz suchen
  unstick(a) {
    const p = a.obj.position;
    for (let rr = 0; rr <= 3; rr += 0.15) {
      const n = rr ? Math.ceil(rr * 12) : 1;
      for (let k = 0; k < n; k++) {
        const ang = (k / n) * Math.PI * 2, x = p.x + Math.cos(ang) * rr, z = p.z + Math.sin(ang) * rr;
        const y = this.groundAt(x, z, p.y + 1.0);
        if (y - p.y > 1.2) continue;
        if (!this.blocked(x, z, y, a.radius, false)) { p.set(x, y, z); a.vy = 0; return true; }
      }
    }
    return false;
  }
  moveActor(a, dx, dz, dt) {
    const p = a.obj.position;
    if (this.blocked(p.x, p.z, p.y, a.radius, false)) this.unstick(a);
    if (dx || dz) {
      if (!this.blocked(p.x + dx, p.z, p.y, a.radius)) p.x += dx;
      if (!this.blocked(p.x, p.z + dz, p.y, a.radius)) p.z += dz;
    }
    const g = this.groundAt(p.x, p.z, p.y);
    if (a.vy > 0 || p.y > g + 0.01) {
      a.vy -= 22 * dt; p.y += a.vy * dt;
      if (p.y <= g) { p.y = g; a.vy = 0; }
      a.air = p.y > g + 0.05;
    } else { p.y += (g - p.y) * Math.min(1, dt * 18); a.vy = 0; a.air = false; }
  }

  // Klettern: Kante vor der Figur finden (minUp..maxUp über den Füßen), oben muss Platz zum Stehen sein
  findLedge(a, minUp, maxUp) {
    const p = a.obj.position, fx = Math.sin(a.yaw), fz = Math.cos(a.yaw);
    for (const reach of [a.radius + 0.12, a.radius + 0.3, a.radius + 0.5]) {
      const x = p.x + fx * reach, z = p.z + fz * reach;
      let top = -1e9;
      for (const c of this.W.colliders) if (x >= c.minX && x <= c.maxX && z >= c.minZ && z <= c.maxZ && c.bottom <= p.y + 0.5 && c.top > top) top = c.top;
      if (top < p.y + minUp || top > p.y + maxUp) continue;
      const tx = p.x + fx * (reach + a.radius + 0.05), tz = p.z + fz * (reach + a.radius + 0.05);
      if (Math.abs(this.groundAt(tx, tz, top + 0.05) - top) > 0.06) continue;
      if (this.blocked(tx, tz, top, a.radius, false)) continue;
      return { top, x: tx, z: tz };
    }
    return null;
  }
  startClimb(a, L) {
    a.climb = { t: 0, from: a.obj.position.clone(), L, T1: a === this.cat ? 0.28 : 0.6, T2: a === this.cat ? 0.18 : 0.35 };
    a.vy = 0; a.air = false;
    if (a === this.filch) this.stamina = Math.max(0, this.stamina - 0.08);
    this.audio.step(a === this.cat);
  }
  updateClimb(a, dt) {
    const C = a.climb, p = a.obj.position, e = (k) => k * k * (3 - 2 * k);
    C.t += dt;
    const k1 = Math.min(1, C.t / C.T1), k2 = Math.max(0, Math.min(1, (C.t - C.T1) / C.T2));
    const ex = C.from.x + (C.L.x - C.from.x) * 0.25, ez = C.from.z + (C.L.z - C.from.z) * 0.25;
    p.y = C.from.y + (C.L.top - C.from.y) * e(k1);
    p.x = C.from.x + (ex - C.from.x) * e(k1) + (C.L.x - ex) * e(k2);
    p.z = C.from.z + (ez - C.from.z) * e(k1) + (C.L.z - ez) * e(k2);
    a.obj.userData.climbK = k2 < 1 ? 1 - k2 * 0.7 : 0;
    if (C.t >= C.T1 + C.T2) { p.set(C.L.x, C.L.top, C.L.z); a.climb = null; a.obj.userData.climbK = 0; }
  }

  // Wegsuche (A*) auf einem 25-cm-Raster: berücksichtigt Wände, Stufen und Höhen
  findPath(from, to, r = 0.3, B = { x0: -27, x1: 27, z0: -67, z1: 27 }) {
    const S = 0.25, gi = (v) => Math.round(v / S);
    const ti = gi(to.x), tj = gi(to.z);
    const k3 = (i, j, y) => i + ',' + j + ',' + Math.round(y * 10);
    const startY = this.groundAt(from.x, from.z, from.y);
    const start = { i: gi(from.x), j: gi(from.z), y: startY, g: 0, f: 0, p: null };
    const h = (n) => Math.hypot(n.i - ti, n.j - tj);
    start.f = h(start);
    const heap = [start], best = new Map([[k3(start.i, start.j, start.y), 0]]);
    const push = (n) => { heap.push(n); let c = heap.length - 1; while (c > 0) { const pa = (c - 1) >> 1; if (heap[pa].f <= heap[c].f) break; [heap[pa], heap[c]] = [heap[c], heap[pa]]; c = pa; } };
    const pop = () => { const top = heap[0], last = heap.pop(); if (heap.length) { heap[0] = last; let c = 0; for (;;) { const l = 2 * c + 1, rr = l + 1; let m = c; if (l < heap.length && heap[l].f < heap[m].f) m = l; if (rr < heap.length && heap[rr].f < heap[m].f) m = rr; if (m === c) break; [heap[m], heap[c]] = [heap[c], heap[m]]; c = m; } } return top; };
    const D = [[1, 0, 1], [-1, 0, 1], [0, 1, 1], [0, -1, 1], [1, 1, 1.414], [1, -1, 1.414], [-1, 1, 1.414], [-1, -1, 1.414]];
    let found = null, n = 0;
    while (heap.length && n++ < 40000) {
      const cur = pop();
      if (Math.abs(cur.i - ti) <= 1 && Math.abs(cur.j - tj) <= 1) { found = cur; break; }
      if (cur.g > (best.get(k3(cur.i, cur.j, cur.y)) ?? 1e9) + 1e-6) continue;
      for (const [di, dj, cost] of D) {
        const ni = cur.i + di, nj = cur.j + dj, x = ni * S, z = nj * S;
        if (x < B.x0 || x > B.x1 || z < B.z0 || z > B.z1) continue;
        if (this.blocked(x, z, cur.y, r, false)) continue;
        if (di && dj && (this.blocked(cur.i * S, z, cur.y, r, false) || this.blocked(x, cur.j * S, cur.y, r, false))) continue;
        const y = this.groundAt(x, z, cur.y);
        if (cur.y - y > 0.6) continue; // nicht von Mauern/Terrassen springen
        const nk = k3(ni, nj, y), g = cur.g + cost;
        if (g >= (best.get(nk) ?? 1e9)) continue;
        best.set(nk, g);
        const nd = { i: ni, j: nj, y, g, p: cur }; nd.f = g + h(nd);
        push(nd);
      }
    }
    if (!found) return null;
    const pts = [];
    for (let c = found; c; c = c.p) pts.push(new THREE.Vector3(c.i * S, c.y, c.j * S));
    pts.reverse(); pts.push(to.clone());
    // Glätten: Punkte überspringen, solange die direkte Linie frei ist
    const clear = (a, b) => { const L = a.distanceTo(b), st = Math.ceil(L / 0.1); for (let q = 1; q < st; q++) { const x = a.x + (b.x - a.x) * q / st, z = a.z + (b.z - a.z) * q / st; if (this.blocked(x, z, Math.min(a.y, b.y), r, false) || Math.abs(this.groundAt(x, z, Math.max(a.y, b.y)) - (a.y + (b.y - a.y) * q / st)) > 0.6) return false; } return true; };
    const out = [pts[0]];
    let i = 0;
    while (i < pts.length - 1) { let j = pts.length - 1; while (j > i + 1 && !clear(pts[i], pts[j])) j--; out.push(pts[j]); i = j; }
    return out;
  }
  // Figur folgt einem Pfad (gibt false zurück, wenn angekommen)
  followPath(obj, st, speed, dt) {
    const tgt = st.path[st.k];
    if (!tgt) return false;
    const p = obj.position, d = new THREE.Vector3(tgt.x - p.x, 0, tgt.z - p.z), L = d.length();
    if (L < 0.2) { st.k++; return st.k < st.path.length; }
    d.multiplyScalar(Math.min(L, speed * dt) / L);
    p.x += d.x; p.z += d.z;
    const g = this.groundAt(p.x, p.z, p.y);
    p.y += (g - p.y) * Math.min(1, dt * (g < p.y ? 10 : 18));
    let dy = Math.atan2(d.x, d.z) - obj.rotation.y; dy = Math.atan2(Math.sin(dy), Math.cos(dy));
    obj.rotation.y += dy * Math.min(1, dt * 8);
    return true;
  }

  // ---------- Hauptschleife ----------
  loop() {
    const raw = this.clock.getDelta();
    const dt = this.testDt ? this.testDt : Math.min(0.05, raw);
    if (this.state === 'pause') { this.render(); return; }
    this.t += dt;
    const t = this.t;
    if (this.state === 'play') this.updatePlay(dt);
    else this.updateTitle(dt);
    this.W.updaters.forEach((f) => f(dt, t));
    this.updaters = this.updaters.filter((f) => f(this, dt) !== false);
    for (const w of this.waiters.slice()) if (w.fn()) { w.res(); this.waiters.splice(this.waiters.indexOf(w), 1); }
    this.updateMarkers(dt);
    this.npcs.forEach((n) => n.update && n.update(dt, t));
    // Sonne folgt der Figur (Schattenbereich)
    // Schattenbereich folgt der Figur – aber nur in ganzen Schatten-Texeln, sonst "krabbeln" die Schattenkanten (Flimmern)
    const ap = this.active.obj.position, sun = this.W.sun;
    if (!this._sh) {
      const d = this.W.sunOffset.clone().normalize();
      const r = new THREE.Vector3(0, 1, 0).cross(d).normalize(), u = d.clone().cross(r).normalize();
      const sc = sun.shadow.camera;
      this._sh = { d, r, u, texel: (sc.right - sc.left) / sun.shadow.mapSize.x, c: new THREE.Vector3() };
    }
    const S = this._sh, snap = (v) => Math.round(v / S.texel) * S.texel;
    const base = new THREE.Vector3(ap.x, 0, ap.z);
    S.c.set(0, 0, 0).addScaledVector(S.r, snap(base.dot(S.r))).addScaledVector(S.u, snap(base.dot(S.u))).addScaledVector(S.d, base.dot(S.d));
    sun.target.position.copy(S.c);
    sun.position.copy(S.c).add(this.W.sunOffset);
    this.render();
    this.pressed = {};
    this.mouse.dx = this.mouse.dy = 0;
  }

  updateTitle(dt) {
    const a = this.t * 0.05;
    this.camera.position.set(Math.sin(a) * 16, 6 + Math.sin(this.t * 0.2), Math.cos(a) * 16);
    this.camera.lookAt(0, 3, 0);
    animateHumanoid(this.filch.obj, 0, dt, this.t);
    animateCat(this.cat.obj, 0, dt, this.t);
  }

  updatePlay(dt) {
    const t = this.t;
    const k = this.keys;
    // Kamera
    const sens = 0.0026;
    this.cam.yaw -= this.mouse.dx * sens;
    this.cam.pitch = Math.max(-0.35, Math.min(1.2, this.cam.pitch + this.mouse.dy * sens));
    if (k.ArrowLeft) this.cam.yaw += dt * 2;
    if (k.ArrowRight) this.cam.yaw -= dt * 2;
    if (k.ArrowUp) this.cam.pitch = Math.min(1.2, this.cam.pitch + dt);
    if (k.ArrowDown) this.cam.pitch = Math.max(-0.35, this.cam.pitch - dt);

    const canMove = !this.controlLock && !this.ui.dialogActive;
    if (canMove && this.pressed.KeyQ && !this.noSwitch) this.switchActor(this.active === this.filch ? this.cat : this.filch);
    if (this.pressed.KeyM) { /* in keydown */ }

    // Bewegung aktive Figur
    const a = this.active;
    let ix = 0, iz = 0;
    if (canMove) {
      if (k.KeyW) iz += 1; if (k.KeyS) iz -= 1;
      if (k.KeyA) ix -= 1; if (k.KeyD) ix += 1;
    }
    const len = Math.hypot(ix, iz);
    // C schaltet Schleichen an/aus; Rennen (Shift) beendet es
    if (canMove && (k.ShiftLeft || k.ShiftRight) && len > 0) this.sneakOn = false;
    const sneaking = canMove && this.sneakOn && a === this.filch;
    let running = canMove && (k.ShiftLeft || k.ShiftRight) && len > 0;
    if (a === this.filch) {
      // Puste: wer leer ist, muss sich erst etwas erholen (kein Flackern zwischen Rennen und Gehen)
      if (this.stamina <= 0.02) this.exhausted = true;
      if (this.exhausted && this.stamina > 0.3) this.exhausted = false;
      if (running && !this.exhausted) this.stamina = Math.max(0, this.stamina - dt * 0.22);
      else { running = false; this.stamina = Math.min(1, this.stamina + dt * 0.12); }
      this.ui.setStamina(this.stamina);
    }
    this.sneaking = sneaking;
    const base = a === this.cat ? (running ? 6.5 : 3.6) : sneaking ? 1.3 : running ? 4.3 : 2.5;
    let speed = 0;
    // Klettern läuft: keine Steuerung, bis die Figur oben steht
    if (a.climb) { this.updateClimb(a, dt); ix = iz = 0; }
    // Leertaste vor einer hohen Kante = hochziehen
    const ledge = canMove && !a.climb && this.pressed.Space && !a.air && a.vy === 0 && this.t - (this.lastSay ?? -9) > 0.3 && this.findLedge(a, 0.95, a === this.cat ? 1.6 : 1.9);
    if (ledge) this.startClimb(a, ledge);
    // Im Sprung gegen eine Kante: festhalten und hochziehen
    else if (canMove && !a.climb && a.air && len > 0 && a.vy < 2.5) { const L = this.findLedge(a, 0.15, a === this.cat ? 0.8 : 1.15); if (L) this.startClimb(a, L); }
    // Springen (Leertaste)
    if (canMove && !a.climb && !ledge && this.pressed.Space && !a.air && a.vy === 0 && this.t - (this.lastSay ?? -9) > 0.3) {
      a.vy = a === this.cat ? 7.6 : 7.0; a.air = true; // ca. 1,1 m (Filch) bzw. 1,3 m (Katze)
      if (a === this.filch && this.stamina > 0.05) this.stamina = Math.max(0, this.stamina - 0.05);
      this.audio.step(a === this.cat);
    }
    if (a.climb) { /* Klettern bewegt die Figur */ }
    else if (len > 0) {
      const fx = -Math.sin(this.cam.yaw), fz = -Math.cos(this.cam.yaw);
      const rx = Math.cos(this.cam.yaw), rz = -Math.sin(this.cam.yaw);
      const mx = (fx * iz + rx * ix) / len, mz = (fz * iz + rz * ix) / len;
      const target = Math.atan2(mx, mz);
      let d = target - a.yaw;
      d = Math.atan2(Math.sin(d), Math.cos(d));
      a.yaw += d * Math.min(1, dt * 12);
      speed = base * (this.carry && a === this.filch ? 0.8 : 1);
      this.moveActor(a, mx * speed * dt, mz * speed * dt, dt);
    } else this.moveActor(a, 0, 0, dt);
    a.obj.rotation.y = a.yaw;
    a.speed = speed;
    a.air = a.air || false;
    // Schritte
    if (speed > 0 && !a.air) {
      this.stepAcc += dt * speed * (a === this.cat ? 1.4 : 0.8);
      if (this.stepAcc > 1) { this.stepAcc = 0; if (!sneaking) this.audio.step(a === this.cat); }
    }

    // Die andere Figur
    const other = a === this.filch ? this.cat : this.filch;
    if (other === this.cat && !this.catPinned) this.catFollow(dt);
    else this.moveActor(other, 0, 0, dt);
    if (other !== this.cat || this.catPinned) other.speed = 0;

    this.filch.obj.userData.crouch = THREE.MathUtils.lerp(this.filch.obj.userData.crouch || 0, sneaking ? 1 : 0, dt * 8);
    // Animation mit geglätteter Geschwindigkeit (kein Ruckeln bei Tempowechseln)
    for (const ac of [this.filch, this.cat]) {
      ac.animSpeed = THREE.MathUtils.lerp(ac.animSpeed || 0, ac.speed, Math.min(1, dt * 8));
      ac.obj.userData.air = !!ac.air;
    }
    animateHumanoid(this.filch.obj, this.filch.animSpeed, dt, t);
    animateCat(this.cat.obj, this.cat.animSpeed, dt, t);

    // drinnen/draußen
    const inCastle = this.active.obj.position.x < 100; // Bahnhof liegt weit draußen bei x≈300
    const inside = inCastle && (this.filch.obj.position.z < -21.5 || this.active.obj.position.z < -21.5);
    if (inside !== this.inside) {
      this.inside = inside;
      this.audio.setOutdoors(!inside);
    }
    const ll = this.filch.obj.userData.lanternLight;
    ll.intensity = THREE.MathUtils.lerp(ll.intensity, (this.lanternMode || 0) !== 0 ? 0 : inCastle && this.filch.obj.position.z < -21 ? 5 : 1.2, dt * 3);

    // Kamera platzieren
    const tgt = a.obj.position.clone().add(new THREE.Vector3(0, a === this.cat ? 0.6 : 1.55, 0));
    const cp = Math.cos(this.cam.pitch);
    const dir = new THREE.Vector3(Math.sin(this.cam.yaw) * cp, Math.sin(this.cam.pitch), Math.cos(this.cam.yaw) * cp);
    this.ray.set(tgt, dir);
    this.ray.far = this.cam.dist;
    const hit = this.ray.intersectObjects(this.W.camBlockers, false)[0];
    const want = hit ? Math.max(0.5, hit.distance - 0.3) : this.cam.dist;
    this.cam.curDist += (want - this.cam.curDist) * Math.min(1, dt * (want < this.cam.curDist ? 20 : 4));
    this.camera.position.copy(tgt).addScaledVector(dir, this.cam.curDist);
    this.camera.lookAt(tgt);

    // Gegenstände tragen
    if (this.carry) {
      const hand = this.filch.obj.userData.armL.userData.hand;
      hand.getWorldPosition(this.carry.position);
      this.carry.position.y += 0.05;
      this.carry.rotation.y = this.filch.yaw;
    }

    // Einsammeln
    for (const p of this.pickups.slice()) {
      p.mesh.rotation.y += dt * 2;
      p.mesh.position.y = p.base + 0.25 + Math.sin(t * 3 + p.base * 7) * 0.12;
      if (p.mesh.position.distanceTo(this.filch.obj.position.clone().setY(p.base)) < 0.9 + 0.25) {
        this.scene.remove(p.mesh);
        this.pickups.splice(this.pickups.indexOf(p), 1);
        (this.collected = this.collected || []).push(p.id);
        this.audio.pickup();
        p.onPick && p.onPick();
      }
    }

    // Interaktionen
    let best = null, bd = 1e9;
    if (canMove) {
      for (const it of this.interactables) {
        if (!it.active || (it.actor !== 'any' && it.actor !== a.kind)) continue;
        if (it.cond && !it.cond()) continue;
        const pos = typeof it.pos === 'function' ? it.pos() : it.pos;
        const d = Math.hypot(pos.x - a.obj.position.x, pos.z - a.obj.position.z);
        if (d < it.r && d < bd && Math.abs(pos.y - a.obj.position.y) < 2) { best = it; bd = d; }
      }
    }
    if (best) {
      const label = typeof best.label === 'function' ? best.label() : best.label;
      if (best.hold > 0) {
        if (k.KeyE) {
          best.progress = Math.min(best.hold, best.progress + dt);
          if (!this.holdSnd || t - this.holdSnd > 0.45) { this.holdSnd = t; best.sound ? best.sound() : this.audio.mop(); }
          this.filch.obj.userData.customArms = true;
          this.filch.obj.userData.mopping = !best.sound;
          best.onProgress && best.onProgress(best.progress / best.hold);
          if (best.progress >= best.hold) { this.filch.obj.userData.customArms = false; this.filch.obj.userData.mopping = false; this.removeInteract(best); best.onDone(); }
        } else { this.filch.obj.userData.customArms = false; this.filch.obj.userData.mopping = false; }
        this.ui.prompt(label, best.progress / best.hold);
      } else {
        this.ui.prompt(label);
        if (this.pressed.KeyE) { this.removeInteract(best); best.onDone(); }
      }
    } else {
      this.ui.prompt(null);
      this.filch.obj.userData.customArms = false;
      this.filch.obj.userData.mopping = false;
    }
    // Mopp sichtbar beim Wischen
    if (this.mop) this.mop.visible = !!this.filch.obj.userData.mopping;
    this.filch.obj.userData.carrying = !!this.carry;
  }

  catFollow(dt) {
    const c = this.cat, f = this.filch;
    const behind = new THREE.Vector3(-Math.sin(f.yaw) * 1.1 + Math.cos(f.yaw) * 0.7, 0, -Math.cos(f.yaw) * 1.1 - Math.sin(f.yaw) * 0.7);
    const target = f.obj.position.clone().add(behind);
    const d = new THREE.Vector3().subVectors(target, c.obj.position).setY(0);
    const dist = d.length();
    if (dist > 18) { c.obj.position.copy(target); c.vy = 0; this.unstick(c); c.speed = 0; return; }
    // hängt die Katze fest (z. B. Filch ist auf eine Kiste geklettert), springt sie hinterher
    if (dist > 1.4 && c.lastDist !== undefined && c.lastDist - dist < dt * 0.3) c.stuckT = (c.stuckT || 0) + dt; else c.stuckT = 0;
    c.lastDist = dist;
    if (c.stuckT > 1.0) {
      c.stuckT = 0;
      const fp = f.obj.position;
      c.obj.position.set(fp.x - Math.sin(f.yaw) * 0.7, fp.y, fp.z - Math.cos(f.yaw) * 0.7);
      c.vy = 0; this.unstick(c);
      return;
    }
    if (dist > 0.5) {
      const sp = Math.min(6, dist * 2.2);
      d.normalize();
      const yaw = Math.atan2(d.x, d.z);
      let dd = Math.atan2(Math.sin(yaw - c.yaw), Math.cos(yaw - c.yaw));
      c.yaw += dd * Math.min(1, dt * 8);
      c.obj.rotation.y = c.yaw;
      this.moveActor(c, d.x * sp * dt, d.z * sp * dt, dt);
      c.speed = sp;
    } else { c.speed = 0; this.moveActor(c, 0, 0, dt); }
  }

  updateMarkers() {
    for (const m of this.markers) {
      const p = m.getPos();
      m.sp.position.set(p.x, p.y + m.h + Math.sin(this.t * 3) * 0.15, p.z);
    }
  }

  onResize() {
    this.camera.aspect = innerWidth / innerHeight;
    this.camera.updateProjectionMatrix();
    this.renderer.setSize(innerWidth, innerHeight);
    if (this.composer) { this.composer.setPixelRatio(this.renderer.getPixelRatio()); this.composer.setSize(innerWidth, innerHeight); }
  }

  // Nachbearbeitung: Bloom (Leuchten), warme Farbgebung, Vignette
  setupFX() {
    this.fx = !/[?&]lowfx/.test(location.search);
    try { const v = localStorage.getItem('filch_fx'); if (v !== null) this.fx = v === '1'; } catch (e) {}
    const r = this.renderer;
    const rt = new THREE.WebGLRenderTarget(innerWidth, innerHeight, { type: THREE.HalfFloatType, samples: 4 });
    const c = new EffectComposer(r, rt);
    c.setPixelRatio(r.getPixelRatio()); c.setSize(innerWidth, innerHeight);
    c.addPass(new RenderPass(this.scene, this.camera));
    this.bloom = new UnrealBloomPass(new THREE.Vector2(innerWidth / 2, innerHeight / 2), 0.32, 0.55, 0.92);
    c.addPass(this.bloom);
    c.addPass(new OutputPass());
    c.addPass(new ShaderPass({
      uniforms: { tDiffuse: { value: null } },
      vertexShader: 'varying vec2 vUv; void main(){ vUv=uv; gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.0); }',
      fragmentShader: `uniform sampler2D tDiffuse; varying vec2 vUv;
        void main(){ vec4 c = texture2D(tDiffuse, vUv);
          float l = dot(c.rgb, vec3(0.299,0.587,0.114));
          c.rgb = mix(vec3(l), c.rgb, 1.12);                 // etwas satter
          c.rgb *= vec3(1.03, 1.0, 0.95);                    // wärmer
          c.rgb = mix(c.rgb, c.rgb*c.rgb*(3.0-2.0*c.rgb), 0.18); // mehr Kontrast
          vec2 d = vUv - 0.5; c.rgb *= 1.0 - dot(d, d) * 0.55; // Vignette
          gl_FragColor = c; }`,
    }));
    this.composer = c;
  }
  render() {
    if (this.fx && this.composer) this.composer.render(); else this.renderer.render(this.scene, this.camera);
  }
}

window.addEventListener('DOMContentLoaded', async () => {
  await loadModels();
  const g = new Game();
  window.__game = g;
  window.__steps = CH1_STEPS;
  window.__proSteps = PRO_STEPS;
  window.__mk = { makeStudent, makeChar, makePeeves, animatePeeves, animateHumanoid, ROSTER, THREE };
  window.__sp = SPEAKERS;
});
