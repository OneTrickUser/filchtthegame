# Kameraverschluss für den Fotomodus: zwei kurze Klicks
import numpy as np, wave
R = 44100; r = np.random.default_rng(3); b = np.zeros(int(R * 0.22))
for t0, f, a in [(0.0, 2300, 0.55), (0.012, 900, 0.35), (0.085, 1700, 0.6), (0.1, 620, 0.4)]:
    n = int(R * 0.03); t = np.arange(n) / R; i = int(t0 * R)
    b[i:i + n] += a * np.exp(-t * 260) * (0.55 * r.uniform(-1, 1, n) + 0.45 * np.sin(2 * np.pi * f * t))
b = b / abs(b).max() * 0.7
with wave.open('audio/click.wav', 'wb') as w:
    w.setnchannels(1); w.setsampwidth(2); w.setframerate(R); w.writeframes((b * 32767).astype('<i2').tobytes())
