# Fahrgeräusch (nahtlose Schleife mit Schienenstößen) und Pfiff der Lok → audio/gleis.wav, audio/pfiff.wav
import numpy as np, wave, os
SR = 22050; A = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "audio"); rng = np.random.default_rng(5)
def schreib(n, x):
    x = np.clip(x / np.max(np.abs(x)) * .85, -1, 1)
    with wave.open(os.path.join(A, n), "wb") as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x * 32767).astype("<i2").tobytes())
def band(n, lo, hi):              # periodisches Rauschen in einem Band
    f = np.fft.rfft(rng.normal(size=n)); q = np.fft.rfftfreq(n, 1 / SR); f *= np.exp(-((np.log2(np.maximum(q, 1)) - np.log2((lo * hi) ** .5)) / (np.log2(hi / lo) / 2)) ** 2); y = np.fft.irfft(f, n); return y / y.std()
T = 3.2; n = int(SR * T); t = np.arange(n) / SR
x = .30 * band(n, 40, 160) + .10 * band(n, 200, 900) * (1 + .3 * np.sin(2 * np.pi * t / T * 4))
for k in range(4):
    for d, g in ((0, 1.), (.13, .8), (.42, .55), (.55, .45)):
        i = int((k * T / 4 + d) * SR); m = int(.12 * SR); s = np.arange(m) / SR; j = (np.arange(m) + i) % n
        x[j] += g * (1.5 * np.sin(2 * np.pi * 74 * s) * np.exp(-s * 34) + .8 * np.sin(2 * np.pi * 212 * s) * np.exp(-s * 60) + .35 * rng.normal(size=m) * np.exp(-s * 90))
schreib("gleis.wav", x)
T = 2.1; n = int(SR * T); t = np.arange(n) / SR; e = np.minimum(1, t / .08) * np.minimum(1, (T - t) / .35)
y = sum(a * np.sin(2 * np.pi * np.cumsum(f * (1 + .012 * np.minimum(1, t / .2) + .002 * np.sin(2 * np.pi * 5.5 * t))) / SR) for f, a in ((622, 1), (740, .8), (932, .6), (1244, .25), (1480, .2)))
schreib("pfiff.wav", (y + .5 * band(n, 1800, 5000)) * e)
