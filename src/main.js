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
import { UI } from './ui.js';
import { runChapter1, CH1_STEPS } from './chapter1.js';
import { loadModels } from './rig.js';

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
    this.camera = new THREE.PerspectiveCamera(62, window.innerWidth / window.innerHeight, 0.05, 1200);
    this.setupFX();

    this.audio = new Audio();
    this.ui = new UI(this.audio);
    this.W = buildWorld(this.scene, this.renderer);

    // Figuren
    this.filch = this.makeActor(makeFilch(), 'filch', 0.38);
    this.cat = this.makeActor(makeCat(), 'cat', 0.22);
    this.active = this.filch;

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
    this.clock = new THREE.Clock();
    this.renderer.setAnimationLoop(() => this.loop());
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
        if (this.state === 'play') this.pause(); else if (this.state === 'pause' && performance.now() - this.pauseTime > 400) this.resume();
      }
      if (e.code === 'KeyG') { this.fx = !this.fx; try { localStorage.setItem('filch_fx', this.fx ? '1' : '0'); } catch (er) {} this.ui.toast(this.fx ? 'Grafik-Effekte an' : 'Grafik-Effekte aus (schneller)', 1200); }
      if (e.code === 'KeyM') { const on = this.audio.toggleMusic(); this.ui.toast(on ? 'Musik an' : 'Musik aus', 1000); }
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
      else if (this.wasLocked && this.state === 'play') { this.wasLocked = false; this.pause(); }
    });
  }

  bindMenus() {
    const $ = (id) => document.getElementById(id);
    $('bCont').disabled = !this.save;
    $('bNew').onclick = () => this.startGame(0, true);
    $('bCont').onclick = () => this.startGame(this.save?.step ?? 0, false);
    $('bCtrl').onclick = () => { $('title').classList.add('hidden'); $('ctrlScreen').classList.remove('hidden'); };
    $('bBack').onclick = () => { $('ctrlScreen').classList.add('hidden'); $('title').classList.remove('hidden'); };
    $('bResume').onclick = () => this.resume();
    $('bMusic').onclick = () => { const on = this.audio.toggleMusic(); $('bMusic').textContent = 'Musik: ' + (on ? 'An' : 'Aus'); };
    $('bCheckpoint').onclick = () => { this.writeSave(this.save); this.state = 'leaving'; location.hash = 'cont'; location.reload(); };
    $('bMenu').onclick = () => { this.state = 'leaving'; location.hash = ''; location.reload(); };
    if (location.hash === '#cont' && this.save) { location.hash = ''; setTimeout(() => this.startGame(this.save.step, false), 50); }
  }

  pause() {
    this.state = 'pause';
    this.pauseTime = performance.now();
    document.getElementById('pause').classList.remove('hidden');
    if (document.pointerLockElement) document.exitPointerLock();
  }
  resume() {
    document.getElementById('pause').classList.add('hidden');
    this.state = 'play';
    this.clock.getDelta();
    try { this.canvas.requestPointerLock()?.catch?.(() => {}); } catch { /* ok */ }
  }

  startGame(step, fresh) {
    this.audio.init();
    this.audio.startMusic();
    document.getElementById('title').classList.add('hidden');
    if (fresh) { this.ansehen = 30; this.conf = 0; this.collected = []; }
    else if (this.save) { this.ansehen = this.save.ansehen ?? 30; this.conf = this.save.conf ?? 0; this.collected = this.save.collected || []; }
    this.ui.setAnsehen(this.ansehen); this.ui.setConf(this.conf);
    this.state = 'play';
    this.ui.showHUD(true);
    try { this.canvas.requestPointerLock()?.catch?.(() => {}); } catch { /* ok */ }
    runChapter1(this, step).catch((e) => console.error(e));
  }

  // ---------- Hilfsfunktionen für Story-Skripte ----------
  waitUntil(fn) { return new Promise((res) => this.waiters.push({ fn, res })); }
  wait(sec) { const end = this.t + sec; return this.waitUntil(() => this.t >= end); }
  async say(lines) {
    this.controlLock = true;
    await this.ui.dialog(lines);
    this.controlLock = false;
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
  blocked(x, z, y, r) {
    for (const c of this.W.colliders) {
      if (c.top <= y + STEP_H || c.bottom >= y + 1.6) continue;
      const cx = Math.max(c.minX, Math.min(x, c.maxX));
      const cz = Math.max(c.minZ, Math.min(z, c.maxZ));
      if ((x - cx) ** 2 + (z - cz) ** 2 < r * r) return true;
    }
    for (const b of this.dynColliders || []) {
      if ((x - b.x) ** 2 + (z - b.z) ** 2 < (r + b.r) ** 2) return true;
    }
    return false;
  }
  groundAt(x, z, y) {
    let g = 0;
    for (const c of this.W.colliders) {
      if (x >= c.minX && x <= c.maxX && z >= c.minZ && z <= c.maxZ && c.top <= y + STEP_H + 0.01 && c.top > g) g = c.top;
    }
    return g;
  }
  moveActor(a, dx, dz, dt) {
    const p = a.obj.position;
    if (dx || dz) {
      if (!this.blocked(p.x + dx, p.z, p.y, a.radius)) p.x += dx;
      if (!this.blocked(p.x, p.z + dz, p.y, a.radius)) p.z += dz;
    }
    const g = this.groundAt(p.x, p.z, p.y);
    if (p.y > g + 0.01) { a.vy -= 22 * dt; p.y = Math.max(g, p.y + a.vy * dt); if (p.y === g) a.vy = 0; }
    else { p.y += (g - p.y) * Math.min(1, dt * 18); a.vy = 0; }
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
    const ap = this.active.obj.position;
    this.W.sun.target.position.set(ap.x, 0, ap.z);
    this.W.sun.position.copy(ap).add(this.W.sunOffset).setY(this.W.sunOffset.y);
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
    const sneaking = canMove && k.KeyC && a === this.filch;
    let running = canMove && (k.ShiftLeft || k.ShiftRight) && len > 0;
    if (a === this.filch) {
      if (running && this.stamina > 0.02) this.stamina = Math.max(0, this.stamina - dt * 0.22);
      else { running = false; this.stamina = Math.min(1, this.stamina + dt * 0.12); }
      this.ui.setStamina(this.stamina);
    }
    this.sneaking = sneaking;
    const base = a === this.cat ? (running ? 6.5 : 3.6) : sneaking ? 1.3 : running ? 4.3 : 2.5;
    let speed = 0;
    if (len > 0) {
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
    // Schritte
    if (speed > 0) {
      this.stepAcc += dt * speed * (a === this.cat ? 1.4 : 0.8);
      if (this.stepAcc > 1) { this.stepAcc = 0; if (!sneaking) this.audio.step(a === this.cat); }
    }

    // Die andere Figur
    const other = a === this.filch ? this.cat : this.filch;
    if (other === this.cat && !this.catPinned) this.catFollow(dt);
    else this.moveActor(other, 0, 0, dt);
    if (other !== this.cat || this.catPinned) other.speed = 0;

    this.filch.obj.userData.crouch = THREE.MathUtils.lerp(this.filch.obj.userData.crouch || 0, sneaking ? 1 : 0, dt * 8);
    animateHumanoid(this.filch.obj, this.filch.speed, dt, t);
    animateCat(this.cat.obj, this.cat.speed, dt, t);

    // drinnen/draußen
    const inside = this.filch.obj.position.z < -21.5 || this.active.obj.position.z < -21.5;
    if (inside !== this.inside) {
      this.inside = inside;
      this.audio.setOutdoors(!inside);
    }
    const ll = this.filch.obj.userData.lanternLight;
    ll.intensity = THREE.MathUtils.lerp(ll.intensity, this.filch.obj.position.z < -21 ? 5 : 0, dt * 3);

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
    if (dist > 18) { c.obj.position.copy(target); c.speed = 0; return; }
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
  window.__mk = { makeStudent, makeChar, makePeeves, animateHumanoid, ROSTER, THREE };
});
