# Stimmen für den Rüstungschor: vier gesungene Töne (Bass, Tenor, Alt, Sopran) wie aus einem Blechhelm, dazu ein kleiner Orgelton.
# Aufruf: python tools/make_chor.py  -> audio/chor0.wav (tief) … chor3.wav (hoch), audio/chor_orgel.wav
import numpy as np, wave, os
SR = 32000
rng = np.random.default_rng(3)
OUT = os.path.join(os.path.dirname(__file__), "..", "audio")

def midi(m): return 440.0 * 2 ** ((m - 69) / 12)

def reson(x, f, bw):                      # zweipoliges Resonanzfilter
    r = np.exp(-np.pi * bw / SR); c = 2 * r * np.cos(2 * np.pi * f / SR); g = 1 - r
    y = np.zeros_like(x); a = b = 0.0
    for i, v in enumerate(x):
        s = g * v + c * a - r * r * b; y[i] = s; b = a; a = s
    return y

def hall(x, sec, dunkel):
    n = int(sec * SR); h = rng.standard_normal(n) * np.exp(-np.arange(n) / SR * 6.0 / sec)
    h = np.convolve(h, np.ones(dunkel) / dunkel, "same"); h /= np.sqrt(np.sum(h * h))
    L = len(x) + n; k = 1 << (L - 1).bit_length()
    return np.fft.irfft(np.fft.rfft(x, k) * np.fft.rfft(h, k), k)[:L]

def saege(f, t, ph):                      # bandbegrenzter Kehlton: Obertöne mit 1/n^1.15
    p = 2 * np.pi * np.cumsum(f) / SR + ph; y = np.zeros_like(t)
    for n in range(1, int(9000 / f.max()) + 1): y += np.sin(n * p + n * 0.35) / n ** 1.15
    return y

def ton(m, formant, name, hauch, sek=2.3):
    t = np.arange(int(sek * SR)) / SR; f0 = midi(m); summe = np.zeros_like(t)
    for k in range(3):                    # drei leicht verstimmte Sänger im selben Helm
        vib = 1 + 0.0065 * np.sin(2 * np.pi * (4.9 + 0.35 * k) * t + k * 2.1) * np.clip((t - 0.25) / 0.5, 0, 1)
        scoop = 1 - 0.035 * np.exp(-t * 16)
        zitt = 1 + 0.0015 * np.interp(t, np.arange(0, sek + 0.1, 0.05), rng.standard_normal(int(sek / 0.05) + 3)[: len(np.arange(0, sek + 0.1, 0.05))])
        summe += saege(f0 * (1 + (k - 1) * 0.0028) * vib * scoop * zitt, t, k * 1.7)
    summe += hauch * rng.standard_normal(len(t)) * 2.0
    y = sum(a * reson(summe, f, b) * f / 500.0 for f, b, a in formant)
    helm = sum(a * reson(y, f, b) * f / 500.0 for f, b, a in [(455, 18, 0.5), (1130, 22, 0.35), (2270, 30, 0.22)])   # Blech schwingt mit
    y = y / np.abs(y).max() + 0.42 * helm / np.abs(helm).max()
    y *= np.clip(t / 0.045, 0, 1) ** 0.7 * np.clip((sek - t) / 0.35, 0, 1) * (0.86 + 0.14 * np.exp(-t * 3))
    n = hall(y, 1.0, 5); n /= np.abs(n).max(); y = np.concatenate([y / np.abs(y).max(), np.zeros(len(n) - len(y))]) + 0.34 * n
    schreib(name, y[: int((sek + 0.5) * SR)])

def schreib(name, y):
    y = y.copy(); k = int(0.25 * SR); y[-k:] *= np.linspace(1, 0, k); y = y / np.abs(y).max() * 0.86
    w = wave.open(os.path.join(OUT, name + ".wav"), "wb"); w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
    w.writeframes((y * 32767).astype("<i2").tobytes()); w.close(); print(name, round(len(y) / SR, 2), "s")

# Grundton je Stimme: mitten in der Lage, in der sie im Spiel singt (Transponieren bleibt klein)
ton(62, [(430, 70, 1.0), (820, 90, 0.75), (2450, 150, 0.16)], "chor0", 0.05)
ton(66, [(560, 80, 1.0), (960, 90, 0.8), (2600, 150, 0.2)], "chor1", 0.05)
ton(70, [(680, 90, 1.0), (1120, 100, 0.8), (2750, 160, 0.22)], "chor2", 0.06)
ton(74, [(780, 100, 1.0), (1250, 110, 0.75), (2950, 170, 0.26)], "chor3", 0.07)
# Orgel (Flitwicks Reiseharmonium)
t = np.arange(int(2.2 * SR)) / SR; f = midi(60); y = np.zeros_like(t)
for n, a in [(1, 1), (2, 0.5), (3, 0.28), (4, 0.2), (6, 0.08), (8, 0.05)]:
    y += a * np.sin(2 * np.pi * f * n * t * (1 + 0.0004 * n) + n) + a * 0.7 * np.sin(2 * np.pi * f * n * t * 1.0021 + 2 * n)
y *= (1 + 0.06 * np.sin(2 * np.pi * 5.2 * t)) * np.clip(t / 0.06, 0, 1) * np.clip((2.2 - t) / 0.5, 0, 1)
n = hall(y, 0.8, 9); schreib("chor_orgel", np.concatenate([y / np.abs(y).max(), np.zeros(len(n) - len(y))])[: int(2.5 * SR)] + 0.3 * (n / np.abs(n).max())[: int(2.5 * SR)])
