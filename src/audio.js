// Synthetische Klänge (WebAudio) – keine Audiodateien nötig
export class Audio {
  constructor() {
    this.ctx = null;
    this.musicOn = true;
    this.musicTimer = null;
  }
  init() {
    if (this.ctx) return;
    const AC = window.AudioContext || window.webkitAudioContext;
    if (!AC) return;
    this.ctx = new AC();
    this.master = this.ctx.createGain(); this.master.gain.value = 0.8; this.master.connect(this.ctx.destination);
    this.sfx = this.ctx.createGain(); this.sfx.gain.value = 0.9; this.sfx.connect(this.master);
    this.mus = this.ctx.createGain(); this.mus.gain.value = 0.16; this.mus.connect(this.master);
    // Rauschpuffer
    const len = this.ctx.sampleRate * 1;
    this.noise = this.ctx.createBuffer(1, len, this.ctx.sampleRate);
    const d = this.noise.getChannelData(0);
    for (let i = 0; i < len; i++) d[i] = Math.random() * 2 - 1;
    this.startAmbience();
  }
  get t() { return this.ctx.currentTime; }

  env(g, t, a, peak, dec) {
    g.gain.setValueAtTime(0.0001, t);
    g.gain.exponentialRampToValueAtTime(peak, t + a);
    g.gain.exponentialRampToValueAtTime(0.0001, t + a + dec);
  }
  tone(freq, dur, type = 'sine', vol = 0.2, dest = this.sfx, when = 0, glide = null) {
    if (!this.ctx) return;
    const t = this.t + when;
    const o = this.ctx.createOscillator(), g = this.ctx.createGain();
    o.type = type; o.frequency.setValueAtTime(freq, t);
    if (glide) o.frequency.exponentialRampToValueAtTime(glide, t + dur);
    this.env(g, t, 0.01, vol, dur);
    o.connect(g); g.connect(dest);
    o.start(t); o.stop(t + dur + 0.05);
  }
  noiseBurst(dur, freq, q, vol, when = 0, type = 'bandpass', sweepTo = null) {
    if (!this.ctx) return;
    const t = this.t + when;
    const s = this.ctx.createBufferSource(); s.buffer = this.noise;
    const f = this.ctx.createBiquadFilter(); f.type = type; f.frequency.setValueAtTime(freq, t); f.Q.value = q;
    if (sweepTo) f.frequency.exponentialRampToValueAtTime(sweepTo, t + dur);
    const g = this.ctx.createGain();
    this.env(g, t, 0.01, vol, dur);
    s.connect(f); f.connect(g); g.connect(this.sfx);
    s.start(t, Math.random() * 0.5); s.stop(t + dur + 0.05);
  }

  // ---- Effekte ----
  step(cat) { if (cat) this.noiseBurst(0.04, 3000, 1, 0.03); else this.noiseBurst(0.08, 600 + Math.random() * 200, 2, 0.12); }
  mop() { this.noiseBurst(0.35, 900, 3, 0.18, 0, 'bandpass', 2400); this.noiseBurst(0.2, 400, 2, 0.08, 0.15); }
  splat() { this.noiseBurst(0.3, 300, 1.5, 0.35, 0, 'lowpass', 120); this.tone(120, 0.2, 'sine', 0.2, this.sfx, 0, 50); }
  pickup() { [880, 1175, 1568].forEach((f, i) => this.tone(f, 0.18, 'triangle', 0.12, this.sfx, i * 0.06)); }
  clank() { [220, 330, 495, 660].forEach((f, i) => this.tone(f * (1 + Math.random() * 0.02), 0.6, 'square', 0.04, this.sfx, i * 0.01)); this.noiseBurst(0.2, 3000, 4, 0.1); }
  success() { [523, 659, 784, 1046].forEach((f, i) => this.tone(f, 0.35, 'triangle', 0.14, this.sfx, i * 0.1)); }
  fail() { [392, 330, 262].forEach((f, i) => this.tone(f, 0.3, 'sawtooth', 0.06, this.sfx, i * 0.15)); }
  alert() { this.tone(880, 0.12, 'square', 0.08); this.tone(1320, 0.18, 'square', 0.08, this.sfx, 0.1); }
  whoosh() { this.noiseBurst(0.5, 400, 1, 0.15, 0, 'bandpass', 3000); }
  meow() {
    if (!this.ctx) return;
    const t = this.t;
    const o = this.ctx.createOscillator(), f = this.ctx.createBiquadFilter(), g = this.ctx.createGain();
    o.type = 'sawtooth';
    o.frequency.setValueAtTime(520, t);
    o.frequency.linearRampToValueAtTime(820, t + 0.18);
    o.frequency.linearRampToValueAtTime(480, t + 0.55);
    f.type = 'bandpass'; f.Q.value = 4;
    f.frequency.setValueAtTime(900, t); f.frequency.linearRampToValueAtTime(1800, t + 0.2); f.frequency.linearRampToValueAtTime(700, t + 0.55);
    this.env(g, t, 0.05, 0.25, 0.55);
    o.connect(f); f.connect(g); g.connect(this.sfx);
    o.start(t); o.stop(t + 0.7);
  }
  cackle() { for (let i = 0; i < 6; i++) this.tone(600 + Math.random() * 300, 0.09, 'square', 0.05, this.sfx, i * 0.11, 400); }

  // "Brabbel"-Stimme beim Text
  voice(who) {
    if (!this.ctx) return;
    const v = { filch: [95, 'sawtooth', 700], peeves: [330, 'square', 1800], fred: [180, 'sawtooth', 1200], george: [190, 'sawtooth', 1250], norris: [500, 'sawtooth', 1500], erzaehler: [140, 'triangle', 900], dumbledore: [120, 'triangle', 800] }[who] || [160, 'sawtooth', 1000];
    const t = this.t;
    const o = this.ctx.createOscillator(), f = this.ctx.createBiquadFilter(), g = this.ctx.createGain();
    o.type = v[1];
    const fr = v[0] * (0.85 + Math.random() * 0.4);
    o.frequency.setValueAtTime(fr, t);
    o.frequency.linearRampToValueAtTime(fr * (0.9 + Math.random() * 0.25), t + 0.07);
    f.type = 'bandpass'; f.Q.value = 3; f.frequency.value = v[2] * (0.8 + Math.random() * 0.5);
    this.env(g, t, 0.01, 0.12, 0.07);
    o.connect(f); f.connect(g); g.connect(this.sfx);
    o.start(t); o.stop(t + 0.1);
  }

  // ---- Atmosphäre ----
  startAmbience() {
    const s = this.ctx.createBufferSource(); s.buffer = this.noise; s.loop = true;
    const f = this.ctx.createBiquadFilter(); f.type = 'lowpass'; f.frequency.value = 400;
    const g = this.ctx.createGain(); g.gain.value = 0.035;
    s.connect(f); f.connect(g); g.connect(this.master); s.start();
    this.windGain = g;
    this.birdTimer = setInterval(() => {
      if (!this.outdoors || Math.random() < 0.5) return;
      const base = 2200 + Math.random() * 1400;
      for (let i = 0; i < 2 + Math.floor(Math.random() * 3); i++) this.tone(base * (1 + Math.random() * 0.2), 0.08, 'sine', 0.025, this.sfx, i * 0.12, base * 1.3);
    }, 2500);
  }
  setOutdoors(v) {
    this.outdoors = v;
    if (this.windGain) this.windGain.gain.setTargetAtTime(v ? 0.035 : 0.012, this.t, 0.5);
  }

  // ---- Musik: eigene, verspielt-düstere Walzerschleife in d-Moll ----
  startMusic() {
    if (!this.ctx || this.musicTimer) return;
    const bpm = 132, beat = 60 / bpm;
    const N = (n) => 440 * Math.pow(2, (n - 69) / 12);
    const chords = [[50, 53, 57], [46, 50, 53], [43, 46, 50], [45, 49, 52], [50, 53, 57], [48, 52, 55], [46, 50, 53], [45, 49, 52]];
    const mel = [74, 77, 76, 74, 72, 74, 70, 69, 67, 69, 70, 74, 73, 69, 64, 69, 74, 77, 81, 79, 77, 76, 77, 74, 72, 70, 69, 67, 69, 73, 76, 74];
    let bar = 0;
    let next = this.t + 0.2;
    const sched = () => {
      while (next < this.t + 1.0) {
        const ch = chords[bar % chords.length];
        if (this.musicOn) {
          this.tone(N(ch[0] - 12), beat * 2.6, 'triangle', 0.5, this.mus, next - this.t);
          for (const b of [1, 2]) for (const n of ch) this.tone(N(n + 12), beat * 0.6, 'sine', 0.12, this.mus, next - this.t + b * beat);
          for (let k = 0; k < 3; k++) {
            const idx = (bar * 3 + k) % mel.length;
            if ((bar + k) % 7 === 6) continue;
            const f = N(mel[idx]);
            this.tone(f, beat * 0.9, 'triangle', 0.18, this.mus, next - this.t + k * beat);
            this.tone(f * 2, beat * 0.4, 'sine', 0.05, this.mus, next - this.t + k * beat);
          }
        }
        next += beat * 3;
        bar++;
      }
    };
    this.musicTimer = setInterval(sched, 200);
    sched();
  }
  toggleMusic() { this.musicOn = !this.musicOn; return this.musicOn; }
}
