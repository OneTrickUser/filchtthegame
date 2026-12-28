# Schwappen: ein kurzer Platscher aus gefiltertem Rauschen und drei Tropfen (fallende Blasentöne)
import os, wave
import numpy as np
SR = 22050; OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "audio"); rng = np.random.default_rng(5)
n = int(.45 * SR); t = np.arange(n) / SR; r = rng.normal(size=n); r = np.convolve(r, np.ones(14) / 14, "same"); r -= np.convolve(r, np.ones(90) / 90, "same")
x = r * np.minimum(1, t * 120) * np.exp(-t * 22) * 2.2
for d, g, f in ((.05, .8, 620), (.13, .6, 880), (.24, .45, 740)):
    i = int(d * SR); u = t[:n - i]; x[i:] += g * np.sin(2 * np.pi * (f * u + 900 * u * u)) * np.exp(-u * 48) * np.minimum(1, u * 500)
k = int(.03 * SR); x[-k:] *= np.linspace(1, 0, k); x = x / np.max(np.abs(x)) * .7
with wave.open(os.path.join(OUT, "tropf.wav"), "wb") as w:
    w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x * 32767).astype("<i2").tobytes())
