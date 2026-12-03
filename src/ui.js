// HUD, Dialoge, Einblendungen
const $ = (id) => document.getElementById(id);

export const SPEAKERS = {
  filch: { name: 'Argus Filch', color: '#5a4030', letter: 'F' },
  norris: { name: 'Mrs. Norris', color: '#5e554a', letter: '🐈' },
  peeves: { name: 'Peeves', color: '#ff7a1a', letter: 'P' },
  fred: { name: 'Fred Weasley', color: '#c0501a', letter: 'F' },
  george: { name: 'George Weasley', color: '#c0501a', letter: 'G' },
  percy: { name: 'Percy Weasley', color: '#c0501a', letter: 'P' },
  schueler: { name: 'Schüler', color: '#3a5a2a', letter: 'S' },
  erzaehler: { name: '', color: '#2a2040', letter: '✦' },
};

export const CONTROLS = [
  ['W A S D', 'Laufen'], ['Maus', 'Kamera (Klick ins Bild fängt die Maus)'], ['Shift', 'Rennen (kostet Puste)'],
  ['C (halten)', 'Schleichen'], ['Leertaste', 'Springen'], ['E (halten)', 'Benutzen / Wischen / Aufheben'], ['Q', 'Wechsel Filch ↔ Mrs. Norris'],
  ['Leertaste / E', 'Dialog weiter'], ['L', 'Laterne an / aus / wegstecken'], ['N', 'Aufgabe sofort erledigen'], ['M', 'Musik an/aus'], ['G', 'Grafik-Effekte an/aus'], ['Esc', 'Pause'],
];

const ICON_FILCH = '<svg width="36" height="36" viewBox="0 0 36 36"><path d="M18 3 v5" stroke="#c99a35" stroke-width="2"/><path d="M10 10 h16 l-2 4 h-12z" fill="#c99a35"/><rect x="12" y="14" width="12" height="13" rx="2" fill="#ffd27a" stroke="#c99a35" stroke-width="2"/><path d="M10 27 h16 v3 h-16z" fill="#c99a35"/></svg>';
const ICON_CAT = '<svg width="36" height="36" viewBox="0 0 36 36"><path d="M7 30 Q6 14 9 6 L14 13 Q18 12 22 13 L27 6 Q30 14 29 30 Z" fill="#8a8070"/><circle cx="13.5" cy="19" r="2.4" fill="#ffd23a"/><circle cx="22.5" cy="19" r="2.4" fill="#ffd23a"/><path d="M13.5 17.2 v3.6 M22.5 17.2 v3.6" stroke="#000" stroke-width="1"/><path d="M18 23 l-1.5 1.5 h3z" fill="#3a2020"/></svg>';

export class UI {
  constructor(audio) {
    this.audio = audio;
    this.dialogActive = false;
    this.advanceReq = false;
    this.toastTimer = null;
    $('ctrlList').innerHTML = $('ctrlList2').innerHTML = CONTROLS.map(([k, v]) => `<b>${k}</b><span>${v}</span>`).join('');
    this.setChar('filch');
  }
  showHUD(v) { document.querySelectorAll('.hud').forEach((e) => e.classList.toggle('hidden', !v)); }
  setObjective(text) {
    if (!text) { $('objective').classList.add('hidden'); return; }
    $('objective').classList.remove('hidden');
    $('objText').innerHTML = text;
  }
  setConf(n) { $('conf').textContent = n; }
  setAnsehen(v) { $('ans').style.width = Math.max(0, Math.min(100, v)) + '%'; }
  setChar(kind) {
    $('charIcon').innerHTML = kind === 'cat' ? ICON_CAT : ICON_FILCH;
    $('charName').textContent = kind === 'cat' ? 'Mrs. Norris' : 'Argus Filch';
    document.querySelector('#hud-bl .hint + .hint').textContent = kind === 'cat' ? '[Q] Filch' : '[Q] Mrs. Norris';
  }
  setStamina(f) { $('stam').firstElementChild.style.width = Math.round(f * 100) + '%'; }
  prompt(text, progress = null) {
    const p = $('prompt');
    if (!text) { p.classList.add('hidden'); return; }
    p.classList.remove('hidden');
    const html = `<span class="key">E</span>${text}` + (progress !== null ? `<div class="pb"><div style="width:${Math.round(progress * 100)}%"></div></div>` : '');
    if (p._h !== html) { p.innerHTML = html; p._h = html; }
  }
  toast(text, ms = 2200) {
    const t = $('toast');
    t.innerHTML = text; t.style.opacity = 1;
    clearTimeout(this.toastTimer);
    this.toastTimer = setTimeout(() => { t.style.opacity = 0; }, ms);
  }
  tip(html, ms = 6000) {
    const t = $('tip');
    t.innerHTML = html; t.classList.remove('hidden'); t.style.opacity = 1;
    clearTimeout(this.tipTimer);
    if (ms) this.tipTimer = setTimeout(() => { t.style.opacity = 0; setTimeout(() => t.classList.add('hidden'), 500); }, ms);
  }
  hideTip() { $('tip').classList.add('hidden'); }
  detect(screen, f) {
    const d = $('detect');
    if (!screen) { d.classList.add('hidden'); return; }
    d.classList.remove('hidden');
    d.style.left = screen.x + 'px'; d.style.top = screen.y + 'px';
    $('dfill').setAttribute('y', String(46 - 46 * f));
    $('dshape').setAttribute('fill', f > 0.7 ? '#e02a1a' : '#e8b020');
  }

  // Sprechblase über einer Figur (Bildschirmposition wird jedes Bild nachgeführt)
  bubble(text, getScreen, ms = 2600) {
    const b = document.createElement('div');
    b.className = 'bubble'; b.textContent = text;
    document.body.appendChild(b);
    const born = performance.now();
    const B = { b, getScreen, dead: false };
    const tick = () => {
      if (B.dead) return;
      const age = performance.now() - born, sp = getScreen();
      if (!sp || age > ms + 500) { b.remove(); B.dead = true; return; }
      b.style.left = sp.x + 'px'; b.style.top = sp.y + 'px';
      b.style.opacity = age > ms ? 0 : 1;
      requestAnimationFrame(tick);
    };
    tick();
    return B;
  }
  clearBubbles() { document.querySelectorAll('.bubble').forEach((e) => e.remove()); }

  advance() { this.advanceReq = true; }

  async dialog(lines) {
    this.dialogActive = true;
    $('prompt').classList.add('hidden');
    const box = $('dialog');
    box.classList.remove('hidden');
    for (const ln of lines) {
      const sp = SPEAKERS[ln.who] || SPEAKERS.erzaehler;
      $('dName').textContent = sp.name;
      const pt = $('dPt');
      pt.style.background = `radial-gradient(circle at 35% 30%, ${sp.color}, #111)`;
      pt.innerHTML = sp.img ? `<img src="${sp.img}" alt="" style="width:100%;height:100%;object-fit:cover;display:block">` : ln.who === 'norris' ? ICON_CAT.replace(/36/g, '70') : ln.who === 'filch' ? ICON_FILCH.replace(/36/g, '64') : sp.letter;
      pt.classList.toggle('hidden', ln.who === 'erzaehler');
      box.style.paddingLeft = ln.who === 'erzaehler' ? '26px' : '132px';
      $('dText').style.fontStyle = ln.who === 'erzaehler' ? 'italic' : 'normal';
      if (ln.who === 'norris') this.audio.meow();
      if (ln.fx) ln.fx();
      const text = ln.text;
      this.advanceReq = false;
      let shown = 0;
      await new Promise((res) => {
        const tick = () => {
          if (this.advanceReq) { this.advanceReq = false; shown = text.length; }
          shown = Math.min(text.length, shown + 1);
          $('dText').textContent = text.slice(0, shown);
          if (ln.who !== 'norris' && shown % 2 === 0 && text[shown - 1] !== ' ') this.audio.voice(ln.who);
          if (shown < text.length) setTimeout(tick, 26);
          else res();
        };
        tick();
      });
      await new Promise((res) => {
        const chk = () => { if (this.advanceReq) { this.advanceReq = false; res(); } else setTimeout(chk, 30); };
        chk();
      });
    }
    box.classList.add('hidden');
    this.dialogActive = false;
  }

  fade(to, ms = 800) {
    const f = $('fade');
    f.style.transition = `opacity ${ms}ms`;
    f.style.opacity = to;
    return new Promise((r) => setTimeout(r, ms));
  }

  async card(h, s, p = '', ms = 3500, keep = false) {
    const c = $('card');
    $('cardH').textContent = h; $('cardS').textContent = s; $('cardP').innerHTML = p;
    c.classList.remove('hidden'); c.style.opacity = 0;
    await new Promise((r) => requestAnimationFrame(r));
    c.style.opacity = 1;
    await new Promise((r) => setTimeout(r, ms));
    if (keep) return;
    c.style.opacity = 0;
    await new Promise((r) => setTimeout(r, 1000));
    c.classList.add('hidden');
  }
  hideCard() { $('card').classList.add('hidden'); }
}
