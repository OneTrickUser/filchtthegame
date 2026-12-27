# Aufschlaggeräusche statt des einen Metallklangs „clank“: blech (Rüstung), wumms (Tür, Stein, schweres Eisen), klirr (Kleinteile, Schloss)
import os, wave
import numpy as np
SR = 44100; OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "audio"); rng = np.random.default_rng(11)
def rausch(n, lo, hi):      # Rauschen im Band lo..hi
    F = np.fft.rfft(rng.normal(size=n)); f = np.fft.rfftfreq(n, 1 / SR); F *= np.exp(-(np.maximum(0, np.log2(np.maximum(f, 1) / hi)) * 2.2) ** 2) * np.exp(-(np.maximum(0, np.log2(lo / np.maximum(f, 1))) * 2.2) ** 2)
    x = np.fft.irfft(F, n); return x / np.max(np.abs(x))
def moden(t, f0, verh, amp, d0):   # schwingende Platte: unharmonische Teiltöne, hohe klingen schneller aus
    return sum(a * np.sin(2 * np.pi * f0 * v * t + rng.uniform(0, 6.3)) * np.exp(-t * d0 * (1 + .55 * (v - 1))) for v, a in zip(verh, amp))
def schlag(x, bei, dazu, g=1.0):
    i = int(bei * SR); m = min(len(dazu), len(x) - i); x[i:i + m] += dazu[:m] * g
def raum(x, g=.16):        # kurzer Hall eines Steingangs
    n = int(.32 * SR); h = rng.normal(size=n) * np.exp(-np.arange(n) / SR * 17); h = np.convolve(h, np.ones(9) / 9, "same"); L = len(x) + n
    y = np.fft.irfft(np.fft.rfft(x, L) * np.fft.rfft(h, L), L)[:len(x)]; return x + y / max(1e-9, np.max(np.abs(y))) * g * np.max(np.abs(x))
def save(name, x, pegel):
    x = x.copy(); k = int(.03 * SR); x[-k:] *= np.linspace(1, 0, k); x[:44] *= np.linspace(0, 1, 44); x = x / np.max(np.abs(x)) * pegel
    with wave.open(os.path.join(OUT, name + ".wav"), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((np.clip(x, -1, 1) * 32767).astype("<i2").tobytes())
    print(name, round(len(x) / SR, 2), "s, RMS", round(float(np.sqrt(np.mean(x ** 2))), 3))
for i in range(3):         # gedämpftes Blech auf Leder: dumpfer Stoß, kurzer matter Klang, zweites leises Nachsetzen
    n = int(.55 * SR); t = np.arange(n) / SR; x = np.zeros(n)
    def platte(f): return moden(t, f, (1, 1.47, 2.09, 2.76, 3.9, 5.4), (.5, .8, .55, .4, .22, .12), 21) * .55 + rausch(n, 180, 900) * np.exp(-t * 55) * .9 + np.sin(2 * np.pi * (95 + 60 * np.exp(-t * 60)) * t) * np.exp(-t * 34) * .8
    schlag(x, 0, platte(305 + 45 * i)); schlag(x, .085 + .02 * i, platte(390 + 40 * i), .38); schlag(x, .17 + .02 * i, rausch(int(.1 * SR), 1200, 4200) * np.exp(-np.arange(int(.1 * SR)) / SR * 45), .10)
    save("blech%d" % i, raum(x), .62)
for i in range(3):         # schwerer Schlag: tiefer Körper, etwas Eisen, Knarzen von Holz
    n = int(.75 * SR); t = np.arange(n) / SR
    x = np.sin(2 * np.pi * np.cumsum(52 + 8 * i + 70 * np.exp(-t * 38)) / SR) * np.exp(-t * 11) + rausch(n, 60, 420) * np.exp(-t * 24) * .8 + moden(t, 128 + 14 * i, (1, 1.62, 2.4, 3.3), (.4, .3, .2, .1), 17) * .5 + rausch(n, 700, 2600) * np.exp(-t * 75) * .22
    save("wumms%d" % i, raum(x, .26), .72)
for i in range(3):         # kleines Metall: Schlüssel, Riegel, Münze
    n = int(.4 * SR); t = np.arange(n) / SR; x = np.zeros(n)
    for d, g, f in ((0, 1, 1750 + 210 * i), (.045 + .01 * i, .55, 2300 + 130 * i), (.11, .25, 1980)):
        schlag(x, d, moden(t, f, (1, 1.51, 2.27, 3.1), (.8, .5, .3, .15), 30) + rausch(n, 1500, 6000) * np.exp(-t * 160) * .5, g)
    save("klirr%d" % i, raum(x, .12), .42)
