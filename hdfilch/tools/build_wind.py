"""Nahtlose Windspur (48 s, stereo): gefiltertes Rauschen im Frequenzraum, dadurch exakt periodisch."""
import numpy as np, wave, os
SR = 22050; T = 48; N = SR * T
rng = np.random.default_rng(7)
f = np.fft.rfftfreq(N, 1 / SR)
def noise(lo, hi, tilt, seed):
    r = np.random.default_rng(seed)
    s = (r.normal(size=f.size) + 1j * r.normal(size=f.size))
    env = (1 / (1 + (lo / np.maximum(f, 1e-3)) ** 4)) * (1 / (1 + (f / hi) ** 4)) * np.maximum(f, 20) ** tilt
    x = np.fft.irfft(s * env, N)
    return x / x.std()
def slow(per_max, seed, lo=0.25):   # langsame, periodische Böen 0..1
    r = np.random.default_rng(seed); t = np.arange(N) / N; y = np.zeros(N)
    for k in range(1, per_max + 1):
        y += np.sin(2 * np.pi * (k * t + r.random())) * r.uniform(0.4, 1) / k ** 0.6
    y = (y - y.min()) / (y.max() - y.min())
    return lo + (1 - lo) * y ** 1.4
gust = slow(9, 1)
ch = []
for c in (0, 1):
    base = noise(40, 260, -0.9, 10 + c) * 0.6 + noise(40, 260, -0.9, 99) * 0.6
    mid = noise(180, 700, -0.8, 20 + c) * 0.35
    hiss = noise(900, 3000, -0.8, 30 + c) * 0.06
    ch.append(base * (0.5 + 0.5 * gust) + (mid + hiss) * gust * slow(12, 40 + c, 0.5))
x = np.stack(ch, 1); x = np.tanh(x / np.abs(x).max() * 1.3) * 0.55
w = wave.open(os.path.join(os.path.dirname(__file__), "../assets/audio/wind.wav"), "wb")
w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR)
w.writeframes((x * 32767).astype("<i2").tobytes()); w.close()
print("Sprung am Loop:", float(np.abs(x[0] - x[-1]).max()), "typischer Schritt:", float(np.abs(np.diff(x, axis=0)).mean()), "rms", x.std())
