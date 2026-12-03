// Prozedurale Texturen (alles im Code erzeugt, keine externen Dateien)
import * as THREE from 'three';

export function rng(seed) {
  let s = seed >>> 0 || 1;
  return () => {
    s ^= s << 13; s >>>= 0;
    s ^= s >> 17;
    s ^= s << 5; s >>>= 0;
    return s / 4294967296;
  };
}

function cnv(w, h) {
  const c = document.createElement('canvas');
  c.width = w; c.height = h;
  return c;
}

function addNoise(ctx, w, h, amt, rand) {
  const d = ctx.getImageData(0, 0, w, h);
  const a = d.data;
  for (let i = 0; i < a.length; i += 4) {
    const n = (rand() - 0.5) * amt;
    a[i] += n; a[i + 1] += n; a[i + 2] += n;
  }
  ctx.putImageData(d, 0, 0);
}

function shade(hex, f) {
  const c = new THREE.Color(hex);
  c.r = Math.min(1, Math.max(0, c.r * f));
  c.g = Math.min(1, Math.max(0, c.g * f));
  c.b = Math.min(1, Math.max(0, c.b * f));
  return '#' + c.getHexString();
}

function toTex(c, srgb = true) {
  const t = new THREE.CanvasTexture(c);
  t.wrapS = t.wrapT = THREE.RepeatWrapping;
  t.anisotropy = 8;
  if (srgb) t.colorSpace = THREE.SRGBColorSpace;
  return t;
}

// Mauerwerk / Fliesen. Liefert Farb- und Bump-Map.
export function blockTexture(o) {
  const size = o.size || 512;
  const rowH = o.rowH || 64;
  const minW = o.minW || 70, maxW = o.maxW || 150;
  const gap = o.gap ?? 3;
  const rand = rng(o.seed || 1);
  const c = cnv(size, size), b = cnv(size, size);
  const ctx = c.getContext('2d'), bx = b.getContext('2d');
  ctx.fillStyle = o.mortar; ctx.fillRect(0, 0, size, size);
  bx.fillStyle = '#1e1e1e'; bx.fillRect(0, 0, size, size);

  const rows = Math.round(size / rowH);
  for (let r = 0; r < rows; r++) {
    const y = r * rowH;
    let x = o.tiles ? 0 : Math.floor(rand() * maxW);
    const start = x;
    while (x < start + size) {
      let w = o.tiles ? rowH * (o.tileAspect || 1) : Math.floor(minW + rand() * (maxW - minW));
      if (x + w > start + size) w = start + size - x;
      if (w < 12) break;
      const base = o.palette[Math.floor(rand() * o.palette.length)];
      const lf = 0.9 + rand() * 0.2;
      const col = shade(base, lf);
      const bump = Math.floor(170 + rand() * 60);
      for (const ox of [0, -size]) {
        const bxp = x + ox;
        if (bxp + w < 0 || bxp > size) continue;
        drawBlock(ctx, bx, bxp, y, w, rowH, gap, col, bump, rand, o);
      }
      x += w;
    }
  }
  addNoise(ctx, size, size, o.noise ?? 26, rand);
  addNoise(bx, size, size, 40, rand);
  return { map: toTex(c), bump: toTex(b, false) };
}

function drawBlock(ctx, bx, x, y, w, h, g, col, bump, rand, o) {
  const x0 = x + g, y0 = y + g, ww = w - g * 2, hh = h - g * 2;
  ctx.fillStyle = col;
  ctx.fillRect(x0, y0, ww, hh);
  // Flecken
  ctx.save();
  ctx.beginPath(); ctx.rect(x0, y0, ww, hh); ctx.clip();
  for (let i = 0; i < 7; i++) {
    const r = 6 + rand() * hh * 0.6;
    ctx.fillStyle = rand() < 0.5 ? 'rgba(0,0,0,0.07)' : 'rgba(255,255,255,0.06)';
    ctx.beginPath();
    ctx.arc(x0 + rand() * ww, y0 + rand() * hh, r, 0, Math.PI * 2);
    ctx.fill();
  }
  if (o.cracks && rand() < 0.35) {
    ctx.strokeStyle = 'rgba(0,0,0,0.25)'; ctx.lineWidth = 1;
    ctx.beginPath();
    let cx = x0 + rand() * ww, cy = y0;
    ctx.moveTo(cx, cy);
    for (let i = 0; i < 5; i++) { cx += (rand() - 0.5) * 14; cy += hh / 5; ctx.lineTo(cx, cy); }
    ctx.stroke();
  }
  ctx.restore();
  // Fase: hell oben/links, dunkel unten/rechts
  ctx.fillStyle = 'rgba(255,255,240,0.18)';
  ctx.fillRect(x0, y0, ww, 3); ctx.fillRect(x0, y0, 3, hh);
  ctx.fillStyle = 'rgba(0,0,0,0.28)';
  ctx.fillRect(x0, y0 + hh - 3, ww, 3); ctx.fillRect(x0 + ww - 3, y0, 3, hh);

  bx.fillStyle = `rgb(${bump},${bump},${bump})`;
  bx.fillRect(x0, y0, ww, hh);
  bx.fillStyle = 'rgba(0,0,0,0.25)';
  bx.fillRect(x0, y0 + hh - 4, ww, 4); bx.fillRect(x0 + ww - 4, y0, 4, hh);
}

export function grassTexture(seed = 5) {
  const s = 512, rand = rng(seed);
  const c = cnv(s, s), ctx = c.getContext('2d');
  ctx.fillStyle = '#4c7a2e'; ctx.fillRect(0, 0, s, s);
  for (let i = 0; i < 60; i++) {
    ctx.fillStyle = rand() < 0.5 ? 'rgba(30,60,10,0.15)' : 'rgba(140,170,60,0.12)';
    ctx.beginPath(); ctx.arc(rand() * s, rand() * s, 20 + rand() * 60, 0, 7); ctx.fill();
  }
  for (let i = 0; i < 9000; i++) {
    const x = rand() * s, y = rand() * s;
    const g = 90 + rand() * 90;
    ctx.strokeStyle = `rgba(${g * 0.45},${g},${g * 0.25},0.7)`;
    ctx.lineWidth = 1;
    ctx.beginPath(); ctx.moveTo(x, y); ctx.lineTo(x + (rand() - 0.5) * 4, y - 3 - rand() * 6); ctx.stroke();
  }
  addNoise(ctx, s, s, 18, rand);
  return toTex(c);
}

export function dirtTexture(seed = 9) {
  const s = 256, rand = rng(seed);
  const c = cnv(s, s), ctx = c.getContext('2d');
  ctx.fillStyle = '#8b7058'; ctx.fillRect(0, 0, s, s);
  for (let i = 0; i < 400; i++) {
    const g = 100 + rand() * 90;
    ctx.fillStyle = `rgb(${g},${g * 0.85},${g * 0.7})`;
    ctx.beginPath(); ctx.arc(rand() * s, rand() * s, 1 + rand() * 3, 0, 7); ctx.fill();
  }
  addNoise(ctx, s, s, 30, rand);
  return toTex(c);
}

export function woodTexture(seed = 3, base = '#6b4526') {
  const s = 256, rand = rng(seed);
  const c = cnv(s, s), ctx = c.getContext('2d');
  const planks = 4, pw = s / planks;
  for (let p = 0; p < planks; p++) {
    ctx.fillStyle = shade(base, 0.85 + rand() * 0.3);
    ctx.fillRect(p * pw, 0, pw, s);
    for (let i = 0; i < 14; i++) {
      ctx.strokeStyle = `rgba(30,15,5,${0.1 + rand() * 0.2})`;
      ctx.lineWidth = 1 + rand();
      const x = p * pw + rand() * pw;
      ctx.beginPath(); ctx.moveTo(x, 0);
      ctx.bezierCurveTo(x + (rand() - .5) * 8, s * .3, x + (rand() - .5) * 8, s * .6, x + (rand() - .5) * 6, s);
      ctx.stroke();
    }
    ctx.fillStyle = 'rgba(0,0,0,0.5)'; ctx.fillRect(p * pw, 0, 2, s);
  }
  addNoise(ctx, s, s, 20, rand);
  return toTex(c);
}

export function waterTexture() {
  const s = 128, rand = rng(77);
  const c = cnv(s, s), ctx = c.getContext('2d');
  const g = ctx.createLinearGradient(0, 0, s, 0);
  g.addColorStop(0, 'rgba(150,210,240,0.55)');
  g.addColorStop(0.5, 'rgba(220,245,255,0.9)');
  g.addColorStop(1, 'rgba(150,210,240,0.55)');
  ctx.fillStyle = g; ctx.fillRect(0, 0, s, s);
  for (let i = 0; i < 40; i++) {
    ctx.strokeStyle = `rgba(255,255,255,${0.3 + rand() * 0.5})`;
    ctx.lineWidth = 1 + rand() * 2;
    const x = rand() * s;
    const y = rand() * s;
    ctx.beginPath(); ctx.moveTo(x, y); ctx.lineTo(x + (rand() - .5) * 3, y + 10 + rand() * 25); ctx.stroke();
  }
  return toTex(c);
}

export function poolTexture() {
  const s = 256, rand = rng(78);
  const c = cnv(s, s), ctx = c.getContext('2d');
  ctx.fillStyle = '#5fb7d6'; ctx.fillRect(0, 0, s, s);
  for (let i = 0; i < 120; i++) {
    ctx.strokeStyle = `rgba(230,250,255,${0.2 + rand() * 0.4})`;
    ctx.lineWidth = 1 + rand() * 2;
    const x = rand() * s, y = rand() * s, r = 5 + rand() * 25;
    ctx.beginPath(); ctx.arc(x, y, r, rand() * 6, rand() * 6 + 1.2); ctx.stroke();
  }
  return toTex(c);
}

export function cloudTexture(seed) {
  const s = 256, rand = rng(seed);
  const c = cnv(s, s / 2), ctx = c.getContext('2d');
  for (let i = 0; i < 26; i++) {
    const x = s * 0.15 + rand() * s * 0.7, y = s * 0.18 + rand() * s * 0.18;
    const r = 15 + rand() * 30;
    const g = ctx.createRadialGradient(x, y, 0, x, y, r);
    g.addColorStop(0, 'rgba(255,250,252,0.55)');
    g.addColorStop(1, 'rgba(255,240,250,0)');
    ctx.fillStyle = g;
    ctx.beginPath(); ctx.arc(x, y, r, 0, 7); ctx.fill();
  }
  const t = new THREE.CanvasTexture(c);
  t.colorSpace = THREE.SRGBColorSpace;
  return t;
}

export function stainTexture(seed = 4, color = [70, 90, 30]) {
  const s = 128, rand = rng(seed);
  const c = cnv(s, s), ctx = c.getContext('2d');
  for (let i = 0; i < 22; i++) {
    const a = rand() * 7, d = rand() * s * 0.3;
    const x = s / 2 + Math.cos(a) * d, y = s / 2 + Math.sin(a) * d;
    const r = 6 + rand() * 20;
    ctx.fillStyle = `rgba(${color[0] + rand() * 30},${color[1] + rand() * 30},${color[2]},0.85)`;
    ctx.beginPath(); ctx.arc(x, y, r, 0, 7); ctx.fill();
  }
  for (let i = 0; i < 14; i++) {
    const a = rand() * 7, d = s * 0.32 + rand() * s * 0.12;
    ctx.fillStyle = `rgba(${color[0]},${color[1]},${color[2]},0.8)`;
    ctx.beginPath(); ctx.arc(s / 2 + Math.cos(a) * d, s / 2 + Math.sin(a) * d, 2 + rand() * 4, 0, 7); ctx.fill();
  }
  ctx.fillStyle = 'rgba(255,255,200,0.25)';
  ctx.beginPath(); ctx.arc(s * 0.45, s * 0.42, 8, 0, 7); ctx.fill();
  const t = new THREE.CanvasTexture(c);
  t.colorSpace = THREE.SRGBColorSpace;
  return t;
}

export function gargoyleTexture() {
  const s = 256;
  const c = cnv(s, s), ctx = c.getContext('2d');
  const rand = rng(12);
  ctx.fillStyle = '#4a5878'; ctx.fillRect(0, 0, s, s);
  ctx.fillStyle = '#6b7a9c'; ctx.fillRect(14, 14, s - 28, s - 28);
  // Gesicht
  ctx.fillStyle = '#8a97b5';
  ctx.beginPath(); ctx.ellipse(128, 128, 82, 92, 0, 0, 7); ctx.fill();
  ctx.fillStyle = '#7682a3';
  // Hörner
  ctx.beginPath(); ctx.moveTo(60, 70); ctx.lineTo(30, 20); ctx.lineTo(85, 55); ctx.fill();
  ctx.beginPath(); ctx.moveTo(196, 70); ctx.lineTo(226, 20); ctx.lineTo(171, 55); ctx.fill();
  // Brauen
  ctx.fillStyle = '#5a6688';
  ctx.beginPath(); ctx.moveTo(62, 92); ctx.lineTo(120, 108); ctx.lineTo(118, 90); ctx.lineTo(70, 75); ctx.fill();
  ctx.beginPath(); ctx.moveTo(194, 92); ctx.lineTo(136, 108); ctx.lineTo(138, 90); ctx.lineTo(186, 75); ctx.fill();
  // Augen
  ctx.fillStyle = '#20263a';
  ctx.beginPath(); ctx.ellipse(95, 118, 14, 10, 0, 0, 7); ctx.fill();
  ctx.beginPath(); ctx.ellipse(161, 118, 14, 10, 0, 0, 7); ctx.fill();
  // Nase
  ctx.fillStyle = '#9aa6c2';
  ctx.beginPath(); ctx.moveTo(128, 115); ctx.lineTo(108, 160); ctx.lineTo(148, 160); ctx.fill();
  // Maul
  ctx.fillStyle = '#151a2a';
  ctx.beginPath(); ctx.ellipse(128, 192, 40, 24, 0, 0, 7); ctx.fill();
  ctx.fillStyle = '#c8d0e0';
  for (let i = 0; i < 5; i++) {
    ctx.beginPath(); ctx.moveTo(96 + i * 16, 172); ctx.lineTo(104 + i * 16, 186); ctx.lineTo(112 + i * 16, 172); ctx.fill();
  }
  addNoise(ctx, s, s, 30, rand);
  return toTex(c);
}

export function bannerTexture(c1, c2, seed = 1) {
  const w = 128, h = 320;
  const c = cnv(w, h), ctx = c.getContext('2d');
  const rand = rng(seed);
  ctx.fillStyle = c1; ctx.fillRect(0, 0, w, h);
  ctx.fillStyle = c2;
  ctx.fillRect(8, 0, 6, h); ctx.fillRect(w - 14, 0, 6, h);
  // Wappenschild
  ctx.beginPath();
  ctx.moveTo(30, 90); ctx.lineTo(98, 90); ctx.lineTo(98, 150);
  ctx.quadraticCurveTo(98, 190, 64, 205); ctx.quadraticCurveTo(30, 190, 30, 150);
  ctx.closePath(); ctx.fill();
  ctx.fillStyle = c1;
  ctx.beginPath(); ctx.arc(64, 140, 18, 0, 7); ctx.fill();
  ctx.fillStyle = c2;
  ctx.beginPath(); ctx.arc(64, 140, 9, 0, 7); ctx.fill();
  // Zacken unten
  ctx.clearRect(0, h - 30, w, 30);
  ctx.fillStyle = c1;
  ctx.beginPath(); ctx.moveTo(0, h - 30); ctx.lineTo(w, h - 30); ctx.lineTo(w, h); ctx.lineTo(w / 2, h - 30); ctx.lineTo(0, h); ctx.fill();
  addNoise(ctx, w, h, 18, rand);
  const t = new THREE.CanvasTexture(c);
  t.colorSpace = THREE.SRGBColorSpace;
  return t;
}

export function portraitTexture(seed) {
  const w = 160, h = 200, rand = rng(seed);
  const c = cnv(w, h), ctx = c.getContext('2d');
  ctx.fillStyle = '#b08a2a'; ctx.fillRect(0, 0, w, h);
  ctx.fillStyle = '#7a5a12'; ctx.fillRect(10, 10, w - 20, h - 20);
  const bgs = ['#2c3b2a', '#3a2a28', '#2a2f40', '#40382a'];
  ctx.fillStyle = bgs[Math.floor(rand() * bgs.length)]; ctx.fillRect(16, 16, w - 32, h - 32);
  const robes = ['#5a1e1e', '#1e3a5a', '#2e4a22', '#4a2e5a', '#222'];
  ctx.fillStyle = robes[Math.floor(rand() * robes.length)];
  ctx.beginPath(); ctx.ellipse(w / 2, h - 16, 52, 60, 0, Math.PI, 0); ctx.fill();
  ctx.fillStyle = '#d8b090';
  ctx.beginPath(); ctx.ellipse(w / 2, 86, 22, 28, 0, 0, 7); ctx.fill();
  if (rand() < 0.6) {
    ctx.fillStyle = rand() < 0.5 ? '#ddd' : '#5a3a1a';
    ctx.beginPath(); ctx.moveTo(w / 2 - 18, 98); ctx.lineTo(w / 2 + 18, 98); ctx.lineTo(w / 2, 140); ctx.fill();
  }
  ctx.fillStyle = rand() < 0.5 ? '#3a2a1a' : '#888';
  ctx.beginPath(); ctx.ellipse(w / 2, 64, 24, 12, 0, Math.PI, 0); ctx.fill();
  if (rand() < 0.5) {
    ctx.fillStyle = robes[Math.floor(rand() * robes.length)];
    ctx.beginPath(); ctx.moveTo(w / 2 - 26, 62); ctx.lineTo(w / 2 + 26, 62); ctx.lineTo(w / 2 + 4, 14); ctx.fill();
  }
  ctx.fillStyle = '#111';
  ctx.fillRect(w / 2 - 10, 82, 4, 4); ctx.fillRect(w / 2 + 6, 82, 4, 4);
  addNoise(ctx, w, h, 22, rand);
  const t = new THREE.CanvasTexture(c);
  t.colorSpace = THREE.SRGBColorSpace;
  return t;
}

export function flameTexture() {
  const s = 64;
  const c = cnv(s, s), ctx = c.getContext('2d');
  const g = ctx.createRadialGradient(32, 40, 2, 32, 36, 30);
  g.addColorStop(0, 'rgba(255,255,220,1)');
  g.addColorStop(0.3, 'rgba(255,190,60,0.9)');
  g.addColorStop(0.7, 'rgba(255,90,10,0.4)');
  g.addColorStop(1, 'rgba(255,60,0,0)');
  ctx.fillStyle = g; ctx.fillRect(0, 0, s, s);
  const t = new THREE.CanvasTexture(c);
  t.colorSpace = THREE.SRGBColorSpace;
  return t;
}

export function glowTexture(r = 255, g = 230, b = 120) {
  const s = 64;
  const c = cnv(s, s), ctx = c.getContext('2d');
  const gr = ctx.createRadialGradient(32, 32, 0, 32, 32, 32);
  gr.addColorStop(0, `rgba(${r},${g},${b},1)`);
  gr.addColorStop(0.4, `rgba(${r},${g},${b},0.4)`);
  gr.addColorStop(1, `rgba(${r},${g},${b},0)`);
  ctx.fillStyle = gr; ctx.fillRect(0, 0, s, s);
  const t = new THREE.CanvasTexture(c);
  t.colorSpace = THREE.SRGBColorSpace;
  return t;
}

export function windowTexture() {
  const w = 64, h = 128;
  const c = cnv(w, h), ctx = c.getContext('2d');
  ctx.fillStyle = '#1c2438'; ctx.fillRect(0, 0, w, h);
  ctx.strokeStyle = '#3a3a3a'; ctx.lineWidth = 2;
  for (let y = 0; y < h; y += 14) { ctx.beginPath(); ctx.moveTo(0, y); ctx.lineTo(w, y + 7); ctx.stroke(); }
  for (let y = 0; y < h; y += 14) { ctx.beginPath(); ctx.moveTo(w, y); ctx.lineTo(0, y + 7); ctx.stroke(); }
  ctx.fillStyle = 'rgba(120,150,200,0.25)';
  ctx.fillRect(6, 6, 18, h - 12);
  const t = new THREE.CanvasTexture(c);
  t.colorSpace = THREE.SRGBColorSpace;
  return t;
}

export function gravelTexture(seed = 13) {
  const s = 256, rand = rng(seed);
  const c = cnv(s, s), ctx = c.getContext('2d');
  ctx.fillStyle = '#b39886'; ctx.fillRect(0, 0, s, s);
  for (let i = 0; i < 2600; i++) {
    const g = 120 + rand() * 110;
    ctx.fillStyle = `rgb(${g + 20},${g * 0.85},${g * 0.75})`;
    ctx.beginPath(); ctx.ellipse(rand() * s, rand() * s, 1 + rand() * 2.5, 1 + rand() * 2, rand() * 3, 0, 7); ctx.fill();
  }
  for (let i = 0; i < 500; i++) { ctx.fillStyle = 'rgba(60,40,30,0.35)'; ctx.fillRect(rand() * s, rand() * s, 1.5, 1.5); }
  addNoise(ctx, s, s, 22, rand);
  return toTex(c);
}

export function ivyTexture(seed = 17) {
  const w = 256, h = 512, rand = rng(seed);
  const c = cnv(w, h), ctx = c.getContext('2d');
  // Ranken
  ctx.strokeStyle = '#3a2e1a'; ctx.lineWidth = 2;
  const vines = [];
  for (let v = 0; v < 5; v++) {
    let x = w * (0.15 + rand() * 0.7), y = 0;
    ctx.beginPath(); ctx.moveTo(x, y);
    while (y < h * (0.6 + rand() * 0.4)) { x += (rand() - 0.5) * 18; y += 10; ctx.lineTo(x, y); vines.push([x, y]); }
    ctx.stroke();
  }
  for (const [x, y] of vines) {
    for (let k = 0; k < 3; k++) {
      const lx = x + (rand() - 0.5) * 34, ly = y + (rand() - 0.5) * 20, r = 6 + rand() * 7;
      const g = 70 + rand() * 70;
      ctx.fillStyle = `rgb(${g * 0.45},${g},${g * 0.3})`;
      ctx.beginPath();
      ctx.moveTo(lx, ly - r); ctx.lineTo(lx + r, ly - r * 0.2); ctx.lineTo(lx + r * 0.5, ly + r); ctx.lineTo(lx - r * 0.5, ly + r); ctx.lineTo(lx - r, ly - r * 0.2); ctx.closePath(); ctx.fill();
      ctx.strokeStyle = 'rgba(20,40,10,0.5)'; ctx.lineWidth = 1; ctx.stroke();
    }
  }
  const t = new THREE.CanvasTexture(c);
  t.colorSpace = THREE.SRGBColorSpace;
  return t;
}

// Dichte Buchsbaum-Hecke
export function hedgeTexture(seed = 23) {
  const s = 256, rand = rng(seed);
  const c = cnv(s, s), ctx = c.getContext('2d');
  ctx.fillStyle = '#2c4a1e'; ctx.fillRect(0, 0, s, s);
  for (let i = 0; i < 2600; i++) {
    const x = rand() * s, y = rand() * s, r = 2 + rand() * 4, g = 60 + rand() * 90;
    ctx.fillStyle = `rgb(${g * 0.5 | 0},${g | 0},${g * 0.3 | 0})`;
    ctx.beginPath(); ctx.ellipse(x, y, r, r * 0.6, rand() * 3, 0, Math.PI * 2); ctx.fill();
  }
  return toTex(c);
}

// Roter Läufer mit Goldborte und Ornamenten
export function rugTexture(seed = 29) {
  const w = 256, h = 512, rand = rng(seed);
  const c = cnv(w, h), ctx = c.getContext('2d');
  ctx.fillStyle = '#7a1418'; ctx.fillRect(0, 0, w, h);
  ctx.fillStyle = '#c39a3a'; ctx.fillRect(0, 0, 22, h); ctx.fillRect(w - 22, 0, 22, h);
  ctx.fillStyle = '#4a0c10'; ctx.fillRect(22, 0, 8, h); ctx.fillRect(w - 30, 0, 8, h);
  ctx.fillStyle = '#5a0e12';
  for (let y = 0; y < h; y += 32) { ctx.beginPath(); ctx.moveTo(11, y); ctx.lineTo(19, y + 16); ctx.lineTo(11, y + 32); ctx.lineTo(3, y + 16); ctx.fill();
    ctx.beginPath(); ctx.moveTo(w - 11, y); ctx.lineTo(w - 3, y + 16); ctx.lineTo(w - 11, y + 32); ctx.lineTo(w - 19, y + 16); ctx.fill(); }
  for (let y = 64; y < h; y += 128) {
    const cx = w / 2;
    ctx.fillStyle = '#b38a34';
    ctx.beginPath(); ctx.moveTo(cx, y - 44); ctx.lineTo(cx + 50, y); ctx.lineTo(cx, y + 44); ctx.lineTo(cx - 50, y); ctx.fill();
    ctx.fillStyle = '#7a1418';
    ctx.beginPath(); ctx.moveTo(cx, y - 32); ctx.lineTo(cx + 36, y); ctx.lineTo(cx, y + 32); ctx.lineTo(cx - 36, y); ctx.fill();
    ctx.fillStyle = '#d8b050'; ctx.beginPath(); ctx.arc(cx, y, 9, 0, Math.PI * 2); ctx.fill();
    ctx.fillStyle = '#9a7028';
    for (const dy of [-64, 64]) { ctx.beginPath(); ctx.arc(cx - 40, y + dy, 5, 0, 7); ctx.arc(cx + 40, y + dy, 5, 0, 7); ctx.fill(); }
  }
  addNoise(ctx, w, h, 22, rand);
  const t = toTex(c); t.wrapS = t.wrapT = THREE.RepeatWrapping; return t;
}

// Buntglasfenster (Spitzbogen), leuchtend
export function stainedGlassTexture(seed = 31) {
  const w = 128, h = 320, rand = rng(seed);
  const c = cnv(w, h), ctx = c.getContext('2d');
  const cols = ['#c8352a', '#2f5fb8', '#e2b03a', '#3f9a4a', '#8a3fa8', '#e07a2a', '#5ab0d8'];
  ctx.fillStyle = '#000'; ctx.fillRect(0, 0, w, h);
  ctx.save();
  ctx.beginPath(); ctx.moveTo(6, h); ctx.lineTo(6, 80); ctx.quadraticCurveTo(6, 8, w / 2, 4); ctx.quadraticCurveTo(w - 6, 8, w - 6, 80); ctx.lineTo(w - 6, h); ctx.closePath(); ctx.clip();
  for (let y = 0; y < h; y += 22) for (let x = 0; x < w; x += 22) {
    ctx.fillStyle = cols[(rand() * cols.length) | 0];
    ctx.beginPath(); ctx.moveTo(x + rand() * 6, y + rand() * 6); ctx.lineTo(x + 22 + rand() * 6, y + rand() * 6); ctx.lineTo(x + 22 + rand() * 6, y + 22 + rand() * 6); ctx.lineTo(x + rand() * 6, y + 22 + rand() * 6); ctx.fill();
  }
  // Rosette + Wappen in der Mitte
  ctx.fillStyle = '#f0d060'; ctx.beginPath(); ctx.arc(w / 2, 70, 26, 0, 7); ctx.fill();
  ctx.fillStyle = '#c8352a'; ctx.beginPath(); ctx.arc(w / 2, 70, 15, 0, 7); ctx.fill();
  ctx.strokeStyle = '#1a1410'; ctx.lineWidth = 3;
  for (let i = 0; i < 8; i++) { const a = i / 8 * Math.PI * 2; ctx.beginPath(); ctx.moveTo(w / 2, 70); ctx.lineTo(w / 2 + Math.cos(a) * 26, 70 + Math.sin(a) * 26); ctx.stroke(); }
  ctx.fillStyle = '#2f5fb8'; ctx.beginPath(); ctx.moveTo(w / 2 - 22, 170); ctx.lineTo(w / 2 + 22, 170); ctx.lineTo(w / 2 + 22, 205); ctx.quadraticCurveTo(w / 2, 235, w / 2 - 22, 205); ctx.fill();
  ctx.fillStyle = '#e2b03a'; ctx.fillRect(w / 2 - 4, 176, 8, 40);
  // Bleiruten
  ctx.strokeStyle = '#141008'; ctx.lineWidth = 2;
  for (let y = 0; y < h; y += 22) { ctx.beginPath(); ctx.moveTo(0, y + rand() * 4); ctx.lineTo(w, y + rand() * 4); ctx.stroke(); }
  for (let x = 0; x < w; x += 22) { ctx.beginPath(); ctx.moveTo(x, 0); ctx.lineTo(x + rand() * 4, h); ctx.stroke(); }
  ctx.lineWidth = 5; ctx.beginPath(); ctx.moveTo(w / 2, 100); ctx.lineTo(w / 2, 160); ctx.moveTo(0, 130); ctx.lineTo(w, 130); ctx.stroke();
  ctx.restore();
  ctx.strokeStyle = '#2a2018'; ctx.lineWidth = 8;
  ctx.beginPath(); ctx.moveTo(6, h); ctx.lineTo(6, 80); ctx.quadraticCurveTo(6, 8, w / 2, 4); ctx.quadraticCurveTo(w - 6, 8, w - 6, 80); ctx.lineTo(w - 6, h); ctx.stroke();
  return toTex(c);
}

// Lichtstrahl (weicher Verlauf)
export function shaftTexture() {
  const c = cnv(64, 256), ctx = c.getContext('2d');
  const g = ctx.createLinearGradient(0, 0, 0, 256);
  g.addColorStop(0, 'rgba(255,230,170,0)'); g.addColorStop(0.08, 'rgba(255,230,170,0.6)'); g.addColorStop(0.5, 'rgba(255,230,170,0.3)'); g.addColorStop(1, 'rgba(255,230,170,0)');
  ctx.fillStyle = g; ctx.fillRect(0, 0, 64, 256);
  const g2 = ctx.createLinearGradient(0, 0, 64, 0);
  g2.addColorStop(0, 'rgba(0,0,0,1)'); g2.addColorStop(0.5, 'rgba(0,0,0,0)'); g2.addColorStop(1, 'rgba(0,0,0,1)');
  ctx.globalCompositeOperation = 'destination-out'; ctx.fillStyle = g2; ctx.fillRect(0, 0, 64, 256);
  return toTex(c);
}
