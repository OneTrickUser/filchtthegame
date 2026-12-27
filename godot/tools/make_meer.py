# Meeresrauschen (nahtlose Schleife mit Brandungswellen) und Möwenrufe, rein synthetisch
import numpy as np, wave
R = 22050; r = np.random.default_rng(5)
def band(n, lo, hi, tilt=0.0):
    f = np.fft.rfftfreq(n, 1 / R); s = r.normal(size=f.size) + 1j * r.normal(size=f.size)
    g = 1 / (1 + (lo / np.maximum(f, 1)) ** 4) / (1 + (f / hi) ** 4) * np.maximum(f, 20.0) ** tilt
    x = np.fft.irfft(s * g, n); return x / abs(x).max()
def save(name, b, a):
    b = b / abs(b).max() * a
    with wave.open('audio/%s.wav' % name, 'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(R); w.writeframes((b * 32767).astype('<i2').tobytes())
n = R * 16; t = np.arange(n) / R; b = band(n, 60, 500, -0.5) * 0.35
for k, t0 in enumerate((0.6, 5.9, 11.1)):          # drei Wellen: anrollen, brechen, zurückziehen
    d = (t - t0) % 16; auf = np.clip(d / 1.9, 0, 1) ** 2; ab = np.exp(-np.maximum(0, d - 1.9) * 0.62)
    b += band(n, 180, 1500, -0.5) * auf * ab * 0.8 + band(n, 1500, 7500, -0.2) * auf ** 2 * np.exp(-np.maximum(0, d - 1.9) * 0.95) * 0.34 + band(n, 2500, 9000) * np.exp(-((d - 4.0) / 1.2) ** 2) * 0.07
save('meer', b, 0.55)
def ruf(f0, l, biegen, rauh):
    m = int(R * l); u = np.arange(m) / m; f = f0 * (1 + biegen * np.sin(np.pi * u ** 0.6)) * (1 - 0.18 * u); ph = 2 * np.pi * np.cumsum(f) / R
    x = sum(np.sin(ph * k + 0.4 * k) * a for k, a in ((1, 1.0), (2, 0.75), (3, 0.55), (4, 0.35), (5, 0.2), (6, 0.12)))
    x *= 1 + rauh * np.sin(2 * np.pi * 62 * np.arange(m) / R); return x * np.minimum(1, u * 14) * np.minimum(1, (1 - u) * 6)
def folge(name, teile):
    n = int(R * (sum(l + p for _, l, _, _, p in teile) + 0.25)); b = np.zeros(n); k = 0
    for f, l, bi, ra, p in teile: x = ruf(f, l, bi, ra); b[k:k + x.size] += x; k += int(R * (l + p))
    e = b.copy()
    for d, a in ((0.09, 0.22), (0.17, 0.12)): j = int(R * d); e[j:] += b[:-j] * a
    save(name, e, 0.5)
folge('moewe0', [(880, 0.42, 0.42, 0.25, 0.08), (930, 0.30, 0.36, 0.25, 0.05), (900, 0.26, 0.32, 0.3, 0.05), (860, 0.24, 0.3, 0.3, 0.0)])
folge('moewe1', [(760, 0.75, 0.55, 0.2, 0.0)])
folge('moewe2', [(620, 0.10, 0.2, 0.5, 0.05), (640, 0.10, 0.2, 0.5, 0.05), (620, 0.11, 0.2, 0.5, 0.05), (600, 0.12, 0.2, 0.5, 0.0)])
