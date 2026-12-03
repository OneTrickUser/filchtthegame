// Komplette Testreihe A–Z für den Filch-Prototyp
const { chromium } = require('playwright');
const URL = 'file://' + require('path').resolve(__dirname, '../game/index.html');
const results = [];
const ok = (name, cond, info = '') => { results.push([name, !!cond, info]); console.log((cond ? 'OK   ' : 'FAIL ') + name + (info ? '  — ' + info : '')); };
const ARGS = ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist'];

async function open(browser, qs = '?dt=0.05', o = {}) {
  const ctx = await browser.newContext({ viewport: o.viewport || { width: 1280, height: 720 } });
  if (o.save) await ctx.addInitScript((s) => { if (!sessionStorage.getItem('seeded')) { localStorage.setItem('filch_save_v1', JSON.stringify(s)); sessionStorage.setItem('seeded', '1'); } }, o.save);
  const p = await ctx.newPage();
  const errs = [], dialogs = [];
  p.on('pageerror', (e) => errs.push('PAGEERR ' + e.message));
  p.on('console', (m) => { if (m.type() === 'error') errs.push('CONSOLE ' + m.text()); });
  p.on('dialog', async (d) => { dialogs.push(d.type()); await d.accept(); });
  await p.goto(URL + qs + (o.hash || ''));
  await p.waitForFunction(() => window.__game, null, { timeout: 30000 });
  await p.waitForTimeout(800);
  return { ctx, p, errs, dialogs, G: (fn, a) => p.evaluate(fn, a) };
}
const vis = (p, id) => p.evaluate((id) => !document.getElementById(id).classList.contains('hidden'), id);
async function skipDialogs(t, n = 60) {
  for (let i = 0; i < n; i++) { if (!(await t.G(() => __game.ui.dialogActive))) { await t.p.waitForTimeout(400); if (!(await t.G(() => __game.ui.dialogActive))) return true; } await t.p.keyboard.press('Space'); await t.p.waitForTimeout(150); await t.p.keyboard.press('Space'); await t.p.waitForTimeout(150); }
  return false;
}

(async () => {
  const browser = await chromium.launch({ args: ARGS });
  const T0 = Date.now();

  // ---------- A: Start, Titel, Menüs, Tasten ----------
  {
    const t = await open(browser);
    ok('A1 Seite lädt ohne Fehler', t.errs.length === 0, t.errs.join(' | '));
    ok('A2 Titelbildschirm sichtbar', await vis(t.p, 'title'));
    ok('A3 "Fortsetzen" ohne Spielstand deaktiviert', await t.G(() => document.getElementById('bCont').disabled));
    await t.p.click('#bCtrl'); await t.p.waitForTimeout(200);
    ok('A4 Steuerungsseite öffnet', await vis(t.p, 'ctrlScreen'));
    ok('A5 Steuerung listet G und C', await t.G(() => /Grafik-Effekte/.test(document.getElementById('ctrlScreen').textContent) && /Schleichen/.test(document.getElementById('ctrlScreen').textContent)));
    await t.p.click('#bBack'); await t.p.waitForTimeout(200);
    ok('A6 Zurück zum Titel', await vis(t.p, 'title'));
    await t.p.click('#bNew'); await t.p.waitForTimeout(1500);
    ok('A7 Neues Spiel startet', await t.G(() => __game.state === 'play') && !(await vis(t.p, 'title')));
    ok('A8 Spielstand (Schritt 0) gespeichert', await t.G(() => JSON.parse(localStorage.getItem('filch_save_v1')).step === 0));
    await t.p.waitForFunction(() => __game.ui.dialogActive, null, { timeout: 30000 }).catch(() => {});
    ok('A9 Intro-Dialog erscheint', await t.G(() => __game.ui.dialogActive));
    ok('A10 Dialoge lassen sich weiterklicken', await skipDialogs(t));
    // Bewegung
    const p0 = await t.G(() => __game.active.obj.position.toArray());
    const tw = await t.G(() => __game.t);
    await t.p.keyboard.down('KeyW');
    // nach Spielzeit warten statt nach Uhrzeit (Software-Grafik ist sehr langsam)
    await t.p.waitForFunction((t0) => __game.t - t0 > 1.2, tw, { timeout: 60000 }).catch(() => {});
    await t.p.keyboard.up('KeyW');
    const p1 = await t.G(() => __game.active.obj.position.toArray());
    const moved = Math.hypot(p1[0] - p0[0], p1[2] - p0[2]);
    ok('A11 Laufen mit W bewegt Filch', moved > 0.5 && p1[1] > -0.1 && p1[1] < 3, 'Strecke ' + moved.toFixed(2) + ' m');
    await t.p.keyboard.press('KeyC'); await t.p.waitForTimeout(600);
    ok('A12 Schleichen mit C (Figur duckt sich)', await t.G(() => (__game.filch.obj.userData.crouch || 0) > 0.3));
    await t.p.keyboard.press('KeyC'); await t.p.waitForTimeout(400);
    ok('A12b C nochmal beendet Schleichen', await t.G(() => !__game.sneakOn));
    // Tasten
    await t.p.keyboard.press('KeyM'); await t.p.waitForTimeout(150);
    ok('A13 M schaltet Musik (Hinweis)', /Musik/.test(await t.G(() => document.getElementById('toast').textContent)));
    await t.p.keyboard.press('KeyM');
    const fx0 = await t.G(() => __game.fx);
    await t.p.keyboard.press('KeyG'); await t.p.waitForTimeout(400);
    ok('A14 G schaltet Grafik-Effekte', (await t.G(() => __game.fx)) === !fx0);
    await t.p.keyboard.press('KeyG'); await t.p.waitForTimeout(200);
    // Pause
    await t.p.keyboard.press('Escape'); await t.p.waitForTimeout(600);
    ok('A15 Esc pausiert', await vis(t.p, 'pause') && await t.G(() => __game.state === 'pause'));
    const tp = await t.G(() => __game.t); await t.p.waitForTimeout(800);
    ok('A16 Spielzeit steht in der Pause', (await t.G(() => __game.t)) === tp);
    await t.p.click('#bMusic'); await t.p.waitForTimeout(150);
    ok('A17 Musik-Knopf im Pausenmenü', /Aus/.test(await t.G(() => document.getElementById('bMusic').textContent)));
    await t.p.click('#bMusic');
    await t.p.click('#bResume'); await t.p.waitForTimeout(300);
    ok('A18 Weiter-Knopf setzt fort', !(await vis(t.p, 'pause')) && await t.G(() => __game.state === 'play'));
    await t.p.keyboard.press('Escape'); await t.p.waitForTimeout(600); await t.p.keyboard.press('Escape'); await t.p.waitForTimeout(300);
    ok('A19 Esc zweimal = Pause und zurück', await t.G(() => __game.state === 'play'));
    // Fenstergröße
    await t.p.setViewportSize({ width: 800, height: 600 }); await t.p.waitForTimeout(500);
    const cw = await t.G(() => [__game.canvas.clientWidth, __game.camera.aspect]);
    ok('A20 Fenstergröße ändern', cw[0] === 800 && Math.abs(cw[1] - 800 / 600) < 0.01);
    await t.p.setViewportSize({ width: 1280, height: 720 }); await t.p.waitForTimeout(300);
    // Checkpoint-Knopf (darf keine "Seite verlassen?"-Abfrage auslösen)
    await t.p.keyboard.press('Escape'); await t.p.waitForTimeout(600);
    await Promise.all([t.p.waitForNavigation({ timeout: 15000 }).catch(() => {}), t.p.click('#bCheckpoint')]);
    await t.p.waitForFunction(() => window.__game && __game.state === 'play', null, { timeout: 30000 }).catch(() => {});
    ok('A21 "Letzter Checkpoint" lädt neu und spielt weiter', await t.G(() => __game.state === 'play'));
    ok('A22 Keine "Seite verlassen?"-Abfrage', t.dialogs.length === 0, t.dialogs.join(','));
    await skipDialogs(t, 20);
    await t.p.keyboard.press('Escape'); await t.p.waitForTimeout(600);
    await Promise.all([t.p.waitForNavigation({ timeout: 15000 }).catch(() => {}), t.p.click('#bMenu')]);
    await t.p.waitForFunction(() => window.__game, null, { timeout: 30000 }); await t.p.waitForTimeout(500);
    ok('A23 Hauptmenü-Knopf -> Titel, Fortsetzen aktiv', await vis(t.p, 'title') && !(await t.G(() => document.getElementById('bCont').disabled)));
    ok('A24 Keine Fehler im ganzen Ablauf A', t.errs.length === 0, t.errs.slice(0, 5).join(' | '));
    await t.ctx.close();
  }

  // ---------- B: Erreichbarkeit (Kollision, Stufen, Hecken, Statue) ----------
  {
    const t = await open(browser);
    const r = await t.G(() => {
      const g = __game, rad = g.filch.radius || 0.35, S = 0.2;
      const sp = g.filch.obj.position;
      const key = (i, j, y) => i + ',' + j + ',' + Math.round(y * 10);
      const seen = new Set(), cells = new Map(), q = [[Math.round(sp.x / S), Math.round(sp.z / S), g.groundAt(sp.x, sp.z, sp.y)]];
      seen.add(key(...q[0]));
      while (q.length) {
        const [i, j, y] = q.pop();
        cells.set(i + ',' + j, y);
        for (const [di, dj] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) {
          const nx = (i + di) * S, nz = (j + dj) * S;
          if (nx < -26 || nx > 26 || nz < -66 || nz > 26) continue;
          if (g.blocked(nx, nz, y, rad)) continue;
          const ny = g.groundAt(nx, nz, y);
          const k = key(i + di, j + dj, ny);
          if (seen.has(k)) continue; seen.add(k); q.push([i + di, j + dj, ny]);
        }
      }
      const near = (x, z, d = 1.6) => { for (const [k, y] of cells) { const [i, j] = k.split(',').map(Number); if ((i * S - x) ** 2 + (j * S - z) ** 2 < d * d) return true; } return false; };
      const targets = [];
      g.pickups.forEach((p) => targets.push(['Stinkbombe ' + p.id, p.mesh.position.x, p.mesh.position.z]));
      [[-5, -8], [3, -15], [-3, 5], [14.5, -8], [4, 16], [-15, -6]].forEach(([x, z], i) => targets.push(['Schleimfleck ' + i, x, z]));
      [[1.8, -36.5], [-1.4, -47.5], [2.4, -51]].forEach(([x, z], i) => targets.push(['Rüstungsteil ' + i, x, z]));
      for (const k of ['brokenArmor', 'office', 'tree', 'fountain']) targets.push(['Ort ' + k, g.W.spots[k].x, g.W.spots[k].z]);
      [[-18.7, -11.4], [13.0, 9.6], [-14.5, 17.6]].forEach(([x, z], i) => targets.push(['Zwillings-Versteck ' + i, x, z]));
      const bad = targets.filter(([n, x, z]) => !near(x, z)).map((a) => a[0]);
      return { cells: cells.size, total: targets.length, bad };
    });
    ok('B1 Alle Ziele zu Fuß erreichbar', r.bad.length === 0, r.total + ' Ziele, ' + r.cells + ' begehbare Felder' + (r.bad.length ? ', NICHT erreichbar: ' + r.bad.join(', ') : ''));
    await t.ctx.close();
  }

  // ---------- B2/G: Figuren-Galerie, Springen, Festhängen, Wegsuche ----------
  {
    const t = await open(browser, '?dt=0.05');
    await t.p.click('#bNew'); await t.p.waitForTimeout(1500);
    for (let i = 0; i < 300; i++) { const st = await t.G(() => ({ d: __game.ui.dialogActive, l: __game.controlLock })); if (!st.d && !st.l) break; if (st.d) await t.p.keyboard.press('Space'); await t.p.waitForTimeout(200); }
    // Tür öffnen wie ein Spieler: hinstellen, E drücken
    await t.G(() => { const g = __game; g.placeActor(g.filch, 3.2, 0, -42.5, Math.PI / 2); g.cam.yaw = -Math.PI / 2; });
    await t.p.waitForTimeout(600);
    const pr = await t.G(() => document.getElementById('prompt').textContent);
    await t.p.keyboard.press('KeyE'); await t.p.waitForTimeout(600);
    ok('G1 Tür zur Figuren-Galerie lässt sich öffnen', pr.includes('Tür öffnen') && (await t.G(() => __game.gallery.open)), 'Hinweis: "' + pr + '"');
    await t.p.waitForFunction(() => __game.gallery.built, null, { timeout: 180000 }).catch(() => {});
    const gi = await t.G(() => { const g = __game, S = g.gallery; const names = new Set(); __mk.ROSTER.forEach((y) => y.chars.forEach((c) => names.add(c[0])));
      const types = {}; S.chars.forEach((o) => { const u = o.userData.idle; (types[u.type] = types[u.type] || []).push(u); });
      const phs = new Set(S.chars.map((o) => o.userData.idle.ph.toFixed(3)));
      return { n: S.chars.length, want: names.size, types: Object.keys(types).length, uniquePh: phs.size }; });
    ok('G2 Alle Figuren stehen in der Galerie', gi.n === gi.want, gi.n + ' von ' + gi.want);
    ok('G3 Leerlauf-Animationen verschieden und zeitversetzt', gi.types >= 5 && gi.uniquePh === gi.n, gi.types + ' Animationsarten, ' + gi.uniquePh + ' verschiedene Zeitversätze');
    // Galerie zu Fuß erreichbar (Wegsuche von der Hofmitte bis vor die Figuren)
    const path = await t.G(() => { const T = __mk.THREE; const p = __game.findPath(new T.Vector3(0, 0, -10), new T.Vector3(12.5, 0, -42.5), 0.38); return p ? p.length : 0; });
    ok('G4 Galerie zu Fuß erreichbar', path > 1, path + ' Wegpunkte');
    // Springen
    const jmp = await t.G(async () => { const g = __game; g.placeActor(g.filch, 0, 0, -30, 0); await new Promise((r) => setTimeout(r, 400)); g.pressed.Space = true; let maxY = 0; for (let i = 0; i < 300; i++) { await new Promise((r) => setTimeout(r, 30)); maxY = Math.max(maxY, g.filch.obj.position.y); if (maxY > 0.2 && !g.filch.air) break; } return { maxY, end: g.filch.obj.position.y }; });
    ok('G5 Springen (Leertaste)', jmp.maxY > 0.2 && jmp.end < 0.05, 'Sprunghöhe ' + jmp.maxY.toFixed(2) + ' m, gelandet bei ' + jmp.end.toFixed(2));
    // Mrs. Norris in einer Treppenstufe -> befreit sich
    const un = await t.G(() => { const g = __game, c = g.cat; c.obj.position.set(-9.5, 0, -1); g.moveActor(c, 0, 0, 0.05); const q = c.obj.position; return !g.blocked(q.x, q.z, q.y, c.radius, false); });
    ok('G6 Mrs. Norris hängt nicht in Stufen fest', un);
    // Zwillinge: Weg vom Versteck auf der Terrasse ins Schloss geht über die Treppe
    const tw = await t.G(() => { const T = __mk.THREE, g = __game; const p = g.findPath(new T.Vector3(-18.7, 1.2, -11.4), new T.Vector3(0, 0, -30), 0.28); if (!p) return 'kein Weg'; for (let i = 1; i < p.length; i++) if (p[i - 1].y - p[i].y > 0.6) return 'Sprung bei ' + p[i].x.toFixed(1); return 'ok'; });
    ok('G7 Zwillinge nehmen die Treppe statt durch Wände/Boden', tw === 'ok', tw);
    ok('G8 Sprecherbilder gerendert', await t.G(() => ['filch', 'fred', 'george', 'peeves', 'norris'].every((k) => (__sp[k].img || '').startsWith('data:image/png'))));
    // Tür wieder schließen (von innen) und erneut öffnen
    const dc = await t.G(async () => { const g = __game, S = g.gallery; g.placeActor(g.filch, 6.0, 0, -42.5, -Math.PI / 2);
      const wait = async (cond) => { for (let i = 0; i < 400 && !cond(); i++) await new Promise((r) => setTimeout(r, 30)); };
      const n0 = g.W.colliders.length; S.close_(); const t0 = g.t; await wait(() => g.t - t0 > 1.2);
      const closed = !S.open && g.W.colliders.length === n0 + 1;
      const label = (g.interactables.find((i) => /Tür/.test(i.label)) || {}).label;
      S.open_(); const t1 = g.t; await wait(() => g.t - t1 > 1.2);
      return { closed, label, reopened: S.open && g.W.colliders.length === n0 }; });
    ok('G10 Tür lässt sich wieder schließen und öffnen', dc.closed && dc.reopened && dc.label === 'Tür öffnen', JSON.stringify(dc));
    const sc = await t.G(() => { const g = __game, V = __mk.THREE.Vector3, from = new V(6, 1.6, 14.5);
      return { kuebel: g.sightClear(from, new V(6, 0.6, 19.2)), kopf: g.sightClear(from, new V(6, 1.6, 19.2)), frei: g.sightClear(from, new V(3, 1.0, 15.5)) }; });
    ok('G11 Zwillinge sehen nicht durch Pflanzenkübel/Büsche', !sc.kuebel && !sc.kopf && sc.frei, JSON.stringify(sc));
    ok('G9 Keine Fehler in Galerie/Spiel', t.errs.length === 0, t.errs.slice(0, 3).join(' | '));
    await t.ctx.close();
  }

  // ---------- C: Jeder Checkpoint lädt korrekt ----------
  for (let s = 0; s < 6; s++) {
    const t = await open(browser, '?dt=0.05', { save: { chapter: 1, step: s, ansehen: 50, conf: 2, collected: [] }, hash: '#cont' });
    await t.p.waitForFunction(() => __game.state === 'play', null, { timeout: 20000 }).catch(() => {});
    await t.p.waitForTimeout(2500);
    await skipDialogs(t, 25);
    const st = await t.G(() => ({ state: __game.state, step: __game.save && __game.save.step, a: __game.ansehen, obj: document.getElementById('objText').textContent, dlg: __game.ui.dialogActive, card: !document.getElementById('card').classList.contains('hidden') }));
    ok('C' + (s + 1) + ' Checkpoint Schritt ' + s + ' (' + ['Ankunft', 'Peeves', 'Rüstung', 'Spur', 'Erwischt', 'Feierabend'][s] + ')', st.state === 'play' && st.step >= s && st.a === 50 && t.errs.length === 0, 'Aufgabe: "' + st.obj.slice(0, 50) + '"' + (t.errs.length ? ' Fehler: ' + t.errs[0] : ''));
    await t.ctx.close();
  }

  // ---------- H: Taste N erledigt Aufgaben sofort, Sichtkegel endet an Hindernissen ----------
  {
    const t = await open(browser, '?dt=0.05', { save: { chapter: 1, step: 2, ansehen: 50, conf: 0, collected: [] }, hash: '#cont' });
    await t.p.waitForFunction(() => __game.state === 'play', null, { timeout: 20000 }).catch(() => {});
    const t0 = Date.now(); let step = 2;
    while (Date.now() - t0 < 240000 && step < 3) {
      const st = await t.G(() => ({ d: __game.ui.dialogActive, l: __game.controlLock, step: JSON.parse(localStorage.getItem('filch_save_v1')).step }));
      step = st.step;
      if (st.d) await t.p.keyboard.press('Space'); else if (!st.l) await t.p.keyboard.press('KeyN');
      await t.p.waitForTimeout(300);
    }
    ok('H1 Taste N erledigt Aufgaben (Korridor + Rüstung)', step >= 3, 'Schritt ' + step + ' nach ' + ((Date.now() - t0) / 1000).toFixed(0) + ' s');
    const sd = await t.G(() => { const g = __game, a = Math.atan2(2.3, 1.2), b = Math.atan2(0, -1); return [g.sightDist(-18.3, -13.2, 2.1, Math.sin(a), Math.cos(a), 10), g.sightDist(-18.3, -13.2, 2.1, -1, 0, 10), g.sightDist(-18.3, -13.2, 2.1, 1, 0, 12, 1.2)]; });
    ok('H2 Sichtkegel endet an Statue, Mauer und Terrassen-Brüstung', sd[0] < 3 && sd[1] < 2 && sd[2] < 8.2, sd.map((v) => v.toFixed(2)).join(' / ') + ' m');
    ok('H3 Keine Fehler', t.errs.length === 0, t.errs.slice(0, 2).join(' | '));
    await t.ctx.close();
  }

  // ---------- K: Peeves als halber Verbündeter (lenkt die Zwillinge ab) ----------
  {
    const t = await open(browser, '?dt=0.05', { save: { chapter: 1, step: 4, ansehen: 50, conf: 0, collected: [] }, hash: '#cont' });
    await t.p.waitForFunction(() => __game.dbg && __game.dbg.helper, null, { timeout: 30000 }).catch(() => {});
    await t.G(() => { __game.dbg.helper.next = __game.t; }); // nicht 7 Spielsekunden warten (Software-Grafik ist sehr langsam)
    const t0 = Date.now(); let hs = '';
    while (Date.now() - t0 < 240000 && hs !== 'hover') {
      const st = await t.G(() => ({ d: __game.ui.dialogActive, hs: __game.dbg.helper.state }));
      hs = st.hs;
      if (st.d) { await t.p.waitForTimeout(400); await t.p.keyboard.press('Space'); }
      await t.p.waitForTimeout(300);
    }
    ok('K1 Peeves taucht auf und bietet Hilfe an', hs === 'hover' && await t.G(() => __game.interactables.some((i) => i.label === 'Peeves: Ablenken!')));
    await t.G(() => { const g = __game, it = g.interactables.find((i) => i.label === 'Peeves: Ablenken!'); if (it) { g.removeInteract(it); it.onDone(); } });
    await t.p.waitForFunction(() => __game.dbg.twins.distract, null, { timeout: 180000 }).catch(() => {});
    // Blickrichtung (= Sichtkegel) dreht sich zu Peeves
    const lookErr = () => { const T = __game.dbg.twins, g = T.george.position, pv = __game.dbg.helper.pv.position; if (!T.distract) return null;
      const want = Math.atan2(pv.x - g.x, pv.z - g.z), cur = T.cone.rotation.y; return Math.abs(Math.atan2(Math.sin(want - cur), Math.cos(want - cur))); };
    await t.p.waitForFunction(() => { const T = __game.dbg.twins, g = T.george.position, pv = __game.dbg.helper.pv.position; if (!T.distract) return false;
      const want = Math.atan2(pv.x - g.x, pv.z - g.z), cur = T.cone.rotation.y; return Math.abs(Math.atan2(Math.sin(want - cur), Math.cos(want - cur))) < 0.4; }, null, { timeout: 90000 }).catch(() => {});
    const lk = await t.G(lookErr);
    ok('K2 Zwillinge schauen zu Peeves, solange er ablenkt', lk !== null && lk < 0.4, lk === null ? 'keine Ablenkung' : 'Abweichung ' + lk.toFixed(2) + ' rad');
    ok('K3 Keine Fehler', t.errs.length === 0, t.errs.slice(0, 2).join(' | '));
    await t.ctx.close();
  }

  // ---------- P: Prolog am Bahnhof (Tutorial) + Klettern + Schüler im Schloss ----------
  {
    const t = await open(browser, '?dt=0.05');
    await t.p.click('#bNew');
    await t.p.waitForFunction(() => __game.W.station && __game.W.station.group.visible, null, { timeout: 30000 }).catch(() => {});
    ok('P1 Neues Spiel startet im Prolog am Bahnhof', await t.G(() => __game.save.chapter === 0 && __game.W.station.group.visible));
    // Mechanik direkt prüfen
    const m = await t.G(() => { const g = __game, S = g.W.station, f = g.filch, c = g.cat;
      g.placeActor(f, 304, 0, -3.7, Math.PI); const ledge = g.findLedge(f, 0.95, 1.9);
      const row = g.blocked(300, 1.0, 0, f.radius, false);
      const gap = S.spots.nookGap; const catFits = !g.blocked(gap.x, gap.z - 0.9, 0, c.radius, false), filchFits = !g.blocked(gap.x, gap.z - 0.9, 0, f.radius, false);
      return { ledge: !!ledge && Math.abs(ledge.top - 1.7) < 0.01, row, catFits, filchFits }; });
    ok('P2 Kofferberg erklimmbar, Kofferreihe muss übersprungen werden', m.ledge && m.row, JSON.stringify(m));
    ok('P3 Lücke nur für Mrs. Norris', m.catFits && !m.filchFits);
    // Prolog bis zum Zug durchklicken (N erledigt jede Aufgabe)
    const t0 = Date.now(); let ch = 0;
    while (Date.now() - t0 < 400000) {
      const st = await t.G(() => ({ d: __game.ui.dialogActive, l: __game.controlLock, ch: __game.save.chapter }));
      ch = st.ch; if (ch === 1) break;
      if (st.d) await t.p.keyboard.press('Space'); else if (!st.l) await t.p.keyboard.press('KeyN');
      await t.p.waitForTimeout(350);
    }
    ok('P4 Prolog bis zum Einsteigen spielbar, danach Kapitel 1', ch === 1, ((Date.now() - t0) / 1000).toFixed(0) + ' s');
    await t.p.waitForFunction(() => __game.castleCrowd.built, null, { timeout: 120000 }).catch(() => {});
    const cr = await t.G(() => ({ n: __game.castleCrowd.npcs.length, vis: __game.castleCrowd.npcs.every((n) => n.obj.visible), station: __game.W.station.group.visible }));
    ok('P5 Schüler im Schloss sichtbar, Bahnhof ausgeblendet', cr.n >= 8 && cr.vis && !cr.station, JSON.stringify(cr));
    ok('P6 Keine Fehler im Prolog', t.errs.length === 0, t.errs.slice(0, 3).join(' | '));
    await t.ctx.close();
  }

  // ---------- D: Grafik-Modus ohne Effekte ----------
  {
    const t = await open(browser, '?dt=0.05&lowfx');
    await t.p.click('#bNew'); await t.p.waitForTimeout(2000);
    ok('D1 Start mit ?lowfx (ohne Effekte)', (await t.G(() => __game.fx)) === false && t.errs.length === 0);
    await t.ctx.close();
  }

  // ---------- E: Bildrate (Software-Rendering, nur Richtwert) ----------
  {
    const t = await open(browser, '');
    await t.p.click('#bNew'); await t.p.waitForTimeout(1500);
    const fps = await t.G(() => new Promise((res) => { let n = 0; const t0 = performance.now(); const f = () => { n++; if (performance.now() - t0 < 4000) requestAnimationFrame(f); else res(n / 4); }; requestAnimationFrame(f); }));
    const tris = await t.G(() => __game.renderer.info.render.triangles);
    ok('E1 Läuft (Bildrate gemessen)', fps > 0, fps.toFixed(1) + ' fps ohne Grafikkarte (Software), ' + tris + ' Dreiecke/Bild');
    await t.ctx.close();
  }

  // ---------- F: Komplettes Kapitel durchspielen ----------
  {
    const t = await open(browser, '?dt=0.1', { save: { chapter: 1, step: 0, ansehen: 30, conf: 0, collected: [] }, hash: '#cont' });
    const p = t.p, G = t.G;
    const start = Date.now(); let lastStep = -1, ended = false;
    while (Date.now() - start < 900000) {
      const s = await G(() => { const g = __game; const its = g.interactables.filter((i) => i.active && !i.extra && (!i.cond || i.cond())).map((i) => { const q = typeof i.pos === 'function' ? i.pos() : i.pos; return { x: q.x, y: q.y, z: q.z, hold: i.hold, label: typeof i.label === 'function' ? i.label() : i.label, actor: i.actor }; }); return { step: g.save?.step, dlg: g.ui.dialogActive, its, active: g.active.kind, ended: document.getElementById('cardH').textContent }; });
      if (s.step !== lastStep) { console.log('     … Schritt', s.step, ((Date.now() - start) / 1000 | 0) + ' s'); lastStep = s.step; }
      if (s.ended === 'Ende des Prototyps') { ended = true; break; }
      if (s.dlg) { await p.waitForTimeout(300); await p.keyboard.press('Space'); await p.waitForTimeout(100); await p.keyboard.press('Space'); continue; }
      if (s.step === 3) {
        if (s.active !== 'cat') { await p.keyboard.press('KeyQ'); await p.waitForTimeout(300); continue; }
        await G(() => { __game.placeActor(__game.cat, -13, 1.2, -12, -Math.PI / 2); }); await p.waitForTimeout(1200);
        await G(() => { __game.placeActor(__game.cat, -15, 1.2, -12.6, -Math.PI / 2); }); await p.waitForTimeout(1200); continue;
      }
      if (s.step === 4 && s.its.length && s.its[0].label === 'Erwischen!') {
        if (s.active === 'cat') { await p.keyboard.press('KeyQ'); await p.waitForTimeout(300); continue; }
        const q = s.its[0];
        await G((q) => { __game.placeActor(__game.filch, q.x - 0.4, q.y, q.z - 1.3, 0.3); }, q); await p.waitForTimeout(300);
        await p.keyboard.press('KeyE'); await p.waitForTimeout(600); continue;
      }
      if (s.step === 2 && !s.its.length) { await G(() => __game.placeActor(__game.filch, 0, 0, -33, Math.PI)); await p.waitForTimeout(1000); continue; }
      const it = s.its.find((i) => i.actor === s.active || i.actor === 'any');
      if (it) {
        await G((q) => { __game.placeActor(__game.filch, q.x + 0.7, q.y, q.z + 0.7, Math.PI * 1.25); }, it); await p.waitForTimeout(300);
        if (it.hold > 0) {
          await p.keyboard.down('KeyE'); await p.waitForTimeout(1200);
          for (let k = 0; k < 40; k++) { const still = await G((q) => __game.interactables.some((i) => i.label === q.label && Math.abs((typeof i.pos === 'function' ? i.pos() : i.pos).x - q.x) < 0.01), it); if (!still) break; await p.waitForTimeout(300); }
          await p.keyboard.up('KeyE');
        } else { await p.keyboard.press('KeyE'); await p.waitForTimeout(500); }
        continue;
      }
      await p.waitForTimeout(400);
    }
    const fin = await G(() => ({ a: __game.ansehen, c: __game.conf, step: __game.save.step }));
    ok('F1 Kapitel 1 komplett bis zum Ende spielbar', ended, 'Ansehen ' + fin.a + ', konfisziert ' + fin.c + ', Dauer ' + ((Date.now() - start) / 1000 | 0) + ' s');
    ok('F2 Keine Fehler beim Durchspielen', t.errs.length === 0, t.errs.slice(0, 5).join(' | '));
    await p.screenshot({ path: require('path').join(__dirname, 'e2e_end.png') });
    await t.ctx.close();
  }

  await browser.close();
  const failed = results.filter((r) => !r[1]);
  console.log('\nERGEBNIS: ' + (results.length - failed.length) + '/' + results.length + ' bestanden, Laufzeit ' + ((Date.now() - T0) / 1000 | 0) + ' s');
  require('fs').writeFileSync(require('path').join(__dirname, 'e2e_results.json'), JSON.stringify(results, null, 1));
  process.exit(failed.length ? 1 : 0);
})();
