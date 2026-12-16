# Eigenes Titelthema: geheimnisvoller Walzer in e-Moll mit Celesta/Glöckchen (eigene Komposition).
# python3 tools/make_theme.py  ->  audio/theme.wav  (nahtlose Schleife, 32 Takte)
import numpy as np, wave, os
SR = 22050
OUT = os.path.join(os.path.dirname(__file__), '..', 'audio')
N = lambda m: 440 * 2 ** ((m - 69) / 12)
bpm = 104; beat = 60 / bpm

def save(name, x):
    x = np.clip(x, -1, 1)
    with wave.open(os.path.join(OUT, name + '.wav'), 'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((x * 32767).astype('<i2').tobytes())

def add(buf, y, when):
    s = int(when * SR); e = min(len(buf), s + len(y)); buf[s:e] += y[:e - s]

def celesta(f, dur, vol):
    n = int((dur + 1.6) * SR); t = np.arange(n) / SR
    y = np.zeros(n)
    for p, a, d in ((1.0, 1.0, 1.4), (2.0, 0.35, 0.6), (4.07, 0.18, 0.25), (6.98, 0.07, 0.12)):
        y += a * np.sin(2 * np.pi * f * p * t) * np.exp(-t / d)
    att = np.minimum(1, t / 0.004)
    return y * att * vol

def pad(f, dur, vol):
    n = int((dur + 0.3) * SR); t = np.arange(n) / SR
    e = np.minimum(1, t / 0.25) * np.exp(-np.maximum(0, t - dur) / 0.12)
    y = np.sin(2 * np.pi * f * t) + 0.3 * np.sin(2 * np.pi * f * 2.003 * t)
    return y * e * vol * (1 + 0.15 * np.sin(2 * np.pi * 4.5 * t))

def pluck(f, dur, vol):
    n = int((dur + 0.2) * SR); t = np.arange(n) / SR
    ph = (f * t) % 1
    y = 2 * np.abs(2 * ph - 1) - 1
    return y * np.exp(-t / 0.35) * vol

# Harmonie (Grundton, Akkordtöne) – 16 Takte, zweimal
E, G, B, C, A, Fs, D, Ds = 52, 55, 59, 48, 45, 54, 50, 51
prog = [
    (40, [52, 55, 59]), (40, [52, 55, 59]), (36, [48, 52, 55]), (36, [48, 52, 55]),
    (45, [57, 60, 64]), (45, [57, 60, 64]), (47, [51, 54, 57]), (47, [51, 54, 57]),
    (40, [52, 55, 59]), (43, [55, 59, 62]), (36, [48, 52, 55]), (45, [57, 60, 64]),
    (42, [54, 57, 60]), (47, [51, 54, 57]), (40, [52, 55, 59]), (47, [51, 54, 57]),
]
# Melodie: (Taktschlag-Offset, MIDI, Länge in Schlägen) je Takt – eigene Linie, schrittweise + Arpeggien
A1 = [
    [(0, 76, 2), (2, 74, 1)], [(0, 72, 1), (1, 71, 1), (2, 72, 1)], [(0, 76, 2), (2, 79, 1)], [(0, 72, 3)],
    [(0, 69, 1), (1, 72, 1), (2, 76, 1)], [(0, 81, 2), (2, 79, 1)], [(0, 78, 1), (1, 76, 1), (2, 75, 1)], [(0, 71, 3)],
    [(0, 76, 1), (1, 79, 1), (2, 83, 1)], [(0, 86, 2), (2, 83, 1)], [(0, 84, 1), (1, 83, 1), (2, 81, 1)], [(0, 81, 2), (2, 76, 1)],
    [(0, 78, 1), (1, 81, 1), (2, 84, 1)], [(0, 83, 1), (1, 78, 1), (2, 75, 1)], [(0, 76, 3)], [(0, 71, 1), (1, 75, 1), (2, 78, 1)],
]
A2 = [[(o, m + (12 if i in (0, 1, 4, 5) else 0), l) for (o, m, l) in bar] for i, bar in enumerate(A1)]
A2[15] = [(0, 76, 1), (1, 71, 1), (2, 67, 1)]
mel = A1 + A2

bars = 32
L = bars * 3 * beat
buf = np.zeros(int((L + 3) * SR))
for bar in range(bars):
    t0 = bar * 3 * beat
    root, ch = prog[bar % 16]
    add(buf, pluck(N(root), beat * 0.9, 0.30), t0)
    for k in (1, 2):
        for nn in ch:
            add(buf, pad(N(nn), beat * 0.75, 0.035), t0 + k * beat)
    for (o, m, l) in mel[bar]:
        add(buf, celesta(N(m), l * beat, 0.22), t0 + o * beat)
    # Glöckchen-Schimmer alle 4 Takte
    if bar % 4 == 3:
        for k, nn in enumerate((ch[0] + 36, ch[1] + 36, ch[2] + 36)):
            add(buf, celesta(N(nn), 0.3, 0.05), t0 + 2 * beat + k * beat / 3)
n = int(L * SR)
tail = buf[n:]; buf = buf[:n]; buf[:len(tail)] += tail   # Nachklang an den Anfang → nahtlose Schleife
# leichter Hall (zwei Echos)
for dly, g in ((0.11, 0.25), (0.23, 0.12)):
    d = int(dly * SR); buf[d:] += buf[:-d] * g
save('theme', buf / np.max(np.abs(buf)) * 0.8)
print('theme ok', round(L, 1), 's')
