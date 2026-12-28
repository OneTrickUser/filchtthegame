# Turmuhr: Glockenschlag (große Bronzeglocke mit Teiltönen Unterton, Prime, Terz, Quinte, Oktave) und das Ticken des großen Pendels
import os, wave
import numpy as np
SR = 22050; OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "audio"); rng = np.random.default_rng(12)
def save(name, x, pegel):
    k = int(.25 * SR) if len(x) > SR else int(.02 * SR); x[-k:] *= np.linspace(1, 0, k); x = x / np.max(np.abs(x)) * pegel
    with wave.open(os.path.join(OUT, name + ".wav"), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x * 32767).astype("<i2").tobytes())
n = int(4.2 * SR); t = np.arange(n) / SR; x = np.zeros(n); f = 98.0
for v, a, d in ((.5, .55, .42), (1, .8, .62), (1.19, .72, .75), (1.5, .34, 1.1), (2, 1.0, 1.0), (2.52, .30, 1.9), (3.01, .34, 2.2), (4.05, .24, 3.2), (5.2, .15, 4.6), (6.6, .09, 6.5)):
    for q in (-.0011, .0013): x += .5 * a * np.sin(2 * np.pi * f * v * (1 + q) * t + rng.uniform(0, 6.3)) * np.exp(-t * d)      # leicht verstimmte Paare: die Glocke schwebt
x += rng.normal(size=n) * np.exp(-t * 70) * .5; x *= np.minimum(1, t * 900)
save("glocke", x, .8)
n = int(.32 * SR); t = np.arange(n) / SR; x = np.zeros(n)
for d, g, f in ((0, 1, 210), (.055, .55, 330)):
    i = int(d * SR); m = n - i; u = t[:m]; x[i:] += g * (np.sin(2 * np.pi * f * u) * np.exp(-u * 38) + .5 * np.sin(2 * np.pi * f * 2.76 * u) * np.exp(-u * 60) + rng.normal(size=m) * np.exp(-u * 190) * .7)
save("tack", x, .7)
