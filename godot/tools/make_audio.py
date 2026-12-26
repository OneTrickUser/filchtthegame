# Erzeugt alle Klänge + die Musikschleife (synthetisch, wie die WebAudio-Klänge der Browser-Version).
# python3 tools/make_audio.py  ->  audio/*.wav
import numpy as np, wave, os, random
SR = 22050
OUT = os.path.join(os.path.dirname(__file__), '..', 'audio')
rng = np.random.default_rng(7)
random.seed(7)

def save(name, x, sr=SR):
    x = np.clip(x, -1, 1)
    with wave.open(os.path.join(OUT, name + '.wav'), 'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(sr)
        w.writeframes((x * 32767).astype('<i2').tobytes())

def env(n, a, peak, dec):
    t = np.arange(n) / SR
    e = np.where(t < a, peak * (1e-4 / peak) ** (1 - t / a), peak * (1e-4 / peak) ** np.minimum(1.0, (t - a) / dec))
    e[t > a + dec] = 0
    return e

def osc(kind, f):  # f: Frequenz pro Sample (Array)
    ph = np.cumsum(f) / SR
    if kind == 'sine': return np.sin(2 * np.pi * ph)
    if kind == 'square': return np.sign(np.sin(2 * np.pi * ph))
    if kind == 'sawtooth': return 2 * (ph % 1) - 1
    return 2 * np.abs(2 * (ph % 1) - 1) - 1  # triangle

def tone(buf, freq, dur, kind='sine', vol=0.2, when=0.0, glide=None):
    n = int((dur + 0.05) * SR); s = int(when * SR)
    t = np.arange(n) / SR
    f = freq * (glide / freq) ** np.minimum(1, t / dur) if glide else np.full(n, freq)
    y = osc(kind, f) * env(n, 0.01, vol, dur)
    end = min(len(buf), s + n); buf[s:end] += y[:end - s]

def biquad(x, kind, f0, q):
    # einfacher RBJ-Filter mit (ggf. pro Sample) variabler Frequenz
    f0 = np.broadcast_to(np.asarray(f0, float), x.shape)
    y = np.zeros_like(x); x1 = x2 = y1 = y2 = 0.0
    for i in range(len(x)):
        w = 2 * np.pi * min(f0[i], SR * 0.45) / SR; al = np.sin(w) / (2 * q); c = np.cos(w)
        if kind == 'bandpass': b0, b1, b2 = al, 0, -al
        else: b0 = b1h = (1 - c) / 2; b0, b1, b2 = (1 - c) / 2, 1 - c, (1 - c) / 2
        a0, a1, a2 = 1 + al, -2 * c, 1 - al
        yi = (b0 * x[i] + b1 * x1 + b2 * x2 - a1 * y1 - a2 * y2) / a0
        x2, x1, y2, y1 = x1, x[i], y1, yi; y[i] = yi
    return y

def noise(buf, dur, freq, q, vol, when=0.0, kind='bandpass', sweep=None):
    n = int((dur + 0.05) * SR); s = int(when * SR)
    t = np.arange(n) / SR
    f = freq * (sweep / freq) ** np.minimum(1, t / dur) if sweep else np.full(n, freq)
    y = biquad(rng.uniform(-1, 1, n), kind, f, q) * env(n, 0.01, vol, dur)
    end = min(len(buf), s + n); buf[s:end] += y[:end - s]

def make(dur, fn, name, gain=2.2):
    b = np.zeros(int(dur * SR)); fn(b); save(name, b * gain)

for i in range(4):
    make(0.15, lambda b: noise(b, 0.08, 600 + random.random() * 200, 2, 0.12), 'step%d' % i, 3.0)
make(0.1, lambda b: noise(b, 0.04, 3000, 1, 0.03), 'step_cat', 6.0)
make(0.6, lambda b: (noise(b, 0.35, 900, 3, 0.18, 0, 'bandpass', 2400), noise(b, 0.2, 400, 2, 0.08, 0.15)), 'mop')
make(0.45, lambda b: (noise(b, 0.3, 300, 1.5, 0.35, 0, 'lowpass', 120), tone(b, 120, 0.2, 'sine', 0.2, 0, 50)), 'splat')
make(0.4, lambda b: [tone(b, f, 0.18, 'triangle', 0.12, i * 0.06) for i, f in enumerate([880, 1175, 1568])], 'pickup')
make(0.75, lambda b: ([tone(b, f * (1 + random.random() * 0.02), 0.6, 'square', 0.04, i * 0.01) for i, f in enumerate([220, 330, 495, 660])], noise(b, 0.2, 3000, 4, 0.1)), 'clank')
make(0.8, lambda b: [tone(b, f, 0.35, 'triangle', 0.14, i * 0.1) for i, f in enumerate([523, 659, 784, 1046])], 'success')
make(0.8, lambda b: [tone(b, f, 0.3, 'sawtooth', 0.06, i * 0.15) for i, f in enumerate([392, 330, 262])], 'fail')
make(0.35, lambda b: (tone(b, 880, 0.12, 'square', 0.08), tone(b, 1320, 0.18, 'square', 0.08, 0.1)), 'alert')
make(0.6, lambda b: noise(b, 0.5, 400, 1, 0.15, 0, 'bandpass', 3000), 'whoosh')
make(0.8, lambda b: [tone(b, 600 + random.random() * 300, 0.09, 'square', 0.05, i * 0.11, 400) for i in range(6)], 'cackle')

# Miau: Sägezahn durch Bandpass, Tonhöhe und Filter gleiten
n = int(0.7 * SR); t = np.arange(n) / SR
f = np.interp(t, [0, 0.18, 0.55, 0.7], [520, 820, 480, 480])
ff = np.interp(t, [0, 0.2, 0.55, 0.7], [900, 1800, 700, 700])
save('meow', biquad(osc('sawtooth', f), 'bandpass', ff, 4) * env(n, 0.05, 0.25, 0.55) * 3.0)

# Brabbel-Stimmen
VO = {'filch': (95, 'sawtooth', 700), 'peeves': (330, 'square', 1800), 'fred': (180, 'sawtooth', 1200), 'george': (190, 'sawtooth', 1250),
      'percy': (170, 'sawtooth', 1100), 'erzaehler': (140, 'triangle', 900), 'dumbledore': (120, 'triangle', 800), 'default': (160, 'sawtooth', 1000), 'kid': (230, 'sawtooth', 1400)}
for who, (base, kind, fc) in VO.items():
    for i in range(4):
        n = int(0.11 * SR); t = np.arange(n) / SR
        fr = base * (0.85 + random.random() * 0.4)
        f = fr + (fr * (0.9 + random.random() * 0.25) - fr) * np.minimum(1, t / 0.07)
        y = biquad(osc(kind, f), 'bandpass', fc * (0.8 + random.random() * 0.5), 3) * env(n, 0.01, 0.12, 0.07)
        save('v_%s%d' % (who, i), y * 4.0)

# Vögel
for i in range(3):
    b = np.zeros(int(0.7 * SR)); base = 2200 + random.random() * 1400
    for k in range(2 + i): tone(b, base * (1 + random.random() * 0.2), 0.08, 'sine', 0.025, k * 0.12, base * 1.3)
    save('bird%d' % i, b * 8)

# Wind (Schleife, 6 s)
n = 6 * SR
w = biquad(rng.uniform(-1, 1, n), 'lowpass', 400 + 120 * np.sin(np.arange(n) / SR * 0.7), 0.7)
fade = int(0.5 * SR); w[:fade] *= np.linspace(0, 1, fade); w[-fade:] *= np.linspace(1, 0, fade)
w2 = w.copy(); w2[:fade] += w[-fade:][::1] * 0  # weiche Kanten reichen für die Schleife
save('wind', w * 0.9)

# Musik: eigene verspielt-düstere Walzerschleife in d-Moll (32 Takte)
bpm = 132; beat = 60 / bpm
N = lambda m: 440 * 2 ** ((m - 69) / 12)
chords = [[50, 53, 57], [46, 50, 53], [43, 46, 50], [45, 49, 52], [50, 53, 57], [48, 52, 55], [46, 50, 53], [45, 49, 52]]
mel = [74, 77, 76, 74, 72, 74, 70, 69, 67, 69, 70, 74, 73, 69, 64, 69, 74, 77, 81, 79, 77, 76, 77, 74, 72, 70, 69, 67, 69, 73, 76, 74]
bars = 32
L = bars * 3 * beat
b = np.zeros(int((L + 2) * SR))
for bar in range(bars):
    t0 = bar * 3 * beat; ch = chords[bar % 8]
    tone(b, N(ch[0] - 12), beat * 2.6, 'triangle', 0.5, t0)
    for bb in (1, 2):
        for nn in ch: tone(b, N(nn + 12), beat * 0.6, 'sine', 0.12, t0 + bb * beat)
    for k in range(3):
        if (bar + k) % 7 == 6: continue
        f = N(mel[(bar * 3 + k) % 32])
        tone(b, f, beat * 0.9, 'triangle', 0.18, t0 + k * beat)
        tone(b, f * 2, beat * 0.4, 'sine', 0.05, t0 + k * beat)
n = int(L * SR)
tail = b[n:]; b = b[:n]; b[:len(tail)] += tail  # Nachklang an den Anfang (nahtlose Schleife)
save('music', b / np.max(np.abs(b)) * 0.8)
print('ok', len(os.listdir(OUT)))

# Pergament: Rascheln beim Auf-/Zuklappen der Karte, Kratzen der Tinte
def rustle(b):
    for i in range(7):
        noise(b, 0.05 + random.random() * 0.05, 2500 + random.random() * 3000, 1.2, 0.12 + random.random() * 0.08, i * 0.045 + random.random() * 0.02)
make(0.45, rustle, 'paper', 2.5)
make(0.9, lambda b: [noise(b, 0.06, 4500 + random.random() * 1500, 6, 0.05, i * 0.12 + random.random() * 0.03) for i in range(7)], 'ink', 3.0)

# Kapitel 4: gezupfte Harfensaite (Karplus-Strong), Bellen, Schnarchen
def saite(f, dur=1.6):
    n = int(SR / f); b = rng.uniform(-1, 1, n); b = np.convolve(b, np.ones(5) / 5, 'same'); y = np.zeros(int(dur * SR))
    for i in range(len(y)):
        y[i] = b[i % n]; b[i % n] = 0.4985 * (b[i % n] + b[(i + 1) % n])
    return y * np.minimum(1, np.arange(len(y)) / 60) * np.minimum(1, (len(y) - np.arange(len(y))) / 2000)
save('harfe', saite(392) * 0.9)
n = int(0.42 * SR); t = np.arange(n) / SR
f = np.interp(t, [0, 0.04, 0.16, 0.42], [95, 175, 120, 70])
b = osc('sawtooth', f * (1 + 0.06 * np.sin(2 * np.pi * 41 * t))) * 0.8 + rng.uniform(-1, 1, n) * 0.5
b = biquad(b, 'bandpass', np.interp(t, [0, 0.06, 0.42], [380, 900, 320]), 1.6) + 0.5 * biquad(b, 'lowpass', 260, 0.8)
b *= np.interp(t, [0, 0.012, 0.12, 0.3, 0.42], [0, 1, 0.8, 0.15, 0])
save('bellen', np.tanh(b * 3.2) * 0.9)
n = int(2.4 * SR); t = np.arange(n) / SR
h = (0.5 + 0.5 * osc('sawtooth', np.interp(t, [0, 1.1, 2.4], [24, 30, 21]))) ** 2 * rng.uniform(-1, 1, n)
h = biquad(h, 'bandpass', np.interp(t, [0, 1.0, 1.3, 2.4], [170, 330, 260, 130]), 1.8) * np.interp(t, [0, 0.35, 1.0, 1.25, 1.7, 2.4], [0, 0.8, 1, 0.12, 0.6, 0])
save('schnarchen', h / np.max(np.abs(h)) * 0.75)

# ---- Jahr 2: Basilisk, Alraune, Auto ----
n = int(1.5 * SR); t = np.arange(n) / SR
z = rng.uniform(-1, 1, n); z = biquad(z, 'bandpass', 2600 + 900 * np.sin(2 * np.pi * 0.9 * t), 1.1) * (0.7 + 0.3 * np.sin(2 * np.pi * 23 * t)) * np.interp(t, [0, 0.12, 0.9, 1.5], [0, 1, 0.7, 0])
z += biquad(rng.uniform(-1, 1, n), 'lowpass', 180, 0.8) * np.interp(t, [0, 0.3, 1.1, 1.5], [0, 0.9, 0.6, 0]) * 1.6
save('zischen', z / np.max(np.abs(z)) * 0.8)
n = int(2.2 * SR); t = np.arange(n) / SR
f = np.interp(t, [0, 0.12, 0.5, 0.9, 1.4, 2.2], [520, 930, 1010, 900, 1080, 640]) * (1 + 0.035 * np.sin(2 * np.pi * 7.5 * t) + 0.02 * np.interp(t, np.linspace(0, 2.2, 90), rng.uniform(-1, 1, 90)))
q = osc('sawtooth', f) * 0.6 + osc('square', f * 1.51) * 0.22 + rng.uniform(-1, 1, n) * 0.25
q = biquad(q, 'bandpass', 1500 + 500 * np.sin(2 * np.pi * 2.6 * t), 0.9) + 0.5 * biquad(q, 'bandpass', 3200, 1.4)
q = np.tanh(q * 2.4) * (0.75 + 0.25 * np.sign(np.sin(2 * np.pi * 38 * t))) * np.interp(t, [0, 0.05, 1.8, 2.2], [0, 1, 0.9, 0])
save('alraune', q / np.max(np.abs(q)) * 0.8)
n = int(0.5 * SR); t = np.arange(n) / SR
u = (osc('square', np.full(n, 392.0)) + osc('square', np.full(n, 494.0))) * 0.4 * np.interp(t, [0, 0.02, 0.42, 0.5], [0, 1, 1, 0])
save('hupe', biquad(u, 'bandpass', 1100, 0.7) * 0.9)
n = int(3.0 * SR); t = np.arange(n) / SR; r = np.interp(t, [0, 3.0], [46, 60])
mo = osc('sawtooth', r) * 0.5 + osc('square', r * 0.5) * 0.35 + rng.uniform(-1, 1, n) * 0.18 * (0.5 + 0.5 * np.sin(2 * np.pi * np.cumsum(r) / SR))
mo *= 1 - 0.8 * (np.interp(t, np.linspace(0, 3, 40), (rng.uniform(0, 1, 40) > 0.82).astype(float)))      # stottert
save('motor', biquad(mo, 'lowpass', 700, 0.8) * np.interp(t, [0, 0.3, 2.6, 3.0], [0, 1, 1, 0]) * 0.8)
