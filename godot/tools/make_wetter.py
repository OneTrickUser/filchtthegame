# Regen (nahtlose Schleife) und Donner, rein synthetisch
import numpy as np, wave
R = 22050; r = np.random.default_rng(11)
def band(n, lo, hi, tilt=0.0):                 # Rauschen im Frequenzband, periodisch über n Samples
    f = np.fft.rfftfreq(n, 1 / R); s = r.normal(size=f.size) + 1j * r.normal(size=f.size)
    g = 1 / (1 + (lo / np.maximum(f, 1)) ** 4) / (1 + (f / hi) ** 4) * np.maximum(f, 20.0) ** tilt
    x = np.fft.irfft(s * g, n); return x / abs(x).max()
def save(name, b, a):
    b = b / abs(b).max() * a
    with wave.open('audio/%s.wav' % name, 'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(R); w.writeframes((b * 32767).astype('<i2').tobytes())
n = R * 7
b = band(n, 500, 7000, -0.35) * 0.55 + band(n, 120, 700, -0.2) * 0.22
b *= 1 + 0.12 * np.sin(np.arange(n) / n * 2 * np.pi * 3) + 0.07 * np.sin(np.arange(n) / n * 2 * np.pi * 7 + 1)
for i in range(1500):                          # einzelne Tropfen auf Stein
    m = int(R * r.uniform(0.006, 0.022)); t = np.arange(m) / R; f = r.uniform(1400, 5200)
    d = np.sin(2 * np.pi * f * t * (1 + 6 * t)) * np.exp(-t * r.uniform(220, 520)) * r.uniform(0.04, 0.34) ** 1.4
    k = (r.integers(n) + np.arange(m)) % n; b[k] += d
save('regen', b, 0.6)
for j, (l, kn) in enumerate(((5.5, 0.9), (6.5, 0.25))):   # nah und fern
    n = int(R * l); t = np.arange(n) / R; e = np.zeros(n)
    for k in range(9):
        t0 = 0.05 + abs(r.normal()) * l * 0.18; e += np.where(t > t0, np.exp(-(t - t0) * r.uniform(1.0, 2.6)) * (1 - np.exp(-(t - t0) * 30)), 0) * r.uniform(0.4, 1)
    d = band(n, 28, 110, -0.5) * e + band(n, 90, 900, -0.5) * e ** 2 * 0.25 * kn + band(n, 600, 5000) * np.exp(-((t - 0.09) / 0.05) ** 2) * kn * 0.7
    save('donner%d' % j, d * np.minimum(1, (l - t) / 1.2), 0.85)
