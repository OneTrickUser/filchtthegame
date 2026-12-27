# Staubsauger-Schleife, Schlupp, Lichtschalter → audio/sauger.wav, schlupp.wav, schalter.wav
import numpy as np, wave, os
SR = 32000; Z = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "audio"); rng = np.random.default_rng(1956)
def save(n, x, g=.8):
    x = x / np.abs(x).max() * g; w = wave.open(os.path.join(Z, n + ".wav"), "wb"); w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x * 32767).astype("<i2").tobytes()); w.close(); print(n, len(x) / SR)
def band(x, a, b):      # zyklisch, damit die Schleife nahtlos ist
    X = np.fft.rfft(x); f = np.fft.rfftfreq(len(x), 1 / SR); X *= 1 / (1 + (a / np.maximum(f, 1)) ** 4) / (1 + (f / b) ** 4); return np.fft.irfft(X, len(x))
D = 2.0; t = np.arange(int(D * SR)) / SR; tau = 2 * np.pi
m = sum(a * np.sin(tau * f * t + p + .25 * np.sin(tau * 3 * t)) for f, a, p in ((100, .5, 0), (200, .8, 1), (300, .35, 2), (400, .45, .5), (600, .25, 1.4), (812, .30, .3), (1624, .18, 2.1), (2436, .08, .7)))
luft = band(rng.standard_normal(len(t)), 500, 5200); luft /= luft.std(); brumm = band(rng.standard_normal(len(t)), 60, 260); brumm /= brumm.std()
save("sauger", m * .55 + luft * .42 * (1 + .12 * np.sin(tau * 4 * t)) + brumm * .25, .62)
D = .34; t = np.arange(int(D * SR)) / SR; f = 260 + 1500 * (t / D) ** 2.2; x = np.sin(tau * np.cumsum(f) / SR) * np.exp(-((t - .19) / .085) ** 2) * .8 + band(rng.standard_normal(len(t)), 700, 6000) * .10 * (t / D) ** 2 * (t < .30); x[int(.30 * SR):] = 0
k = np.arange(int(.05 * SR)) / SR; x[int(.29 * SR):int(.29 * SR) + len(k)] += np.sin(tau * (190 - 900 * k) * k) * np.exp(-k * 90) * .9; save("schlupp", x)
t = np.arange(int(.12 * SR)) / SR; n = band(rng.standard_normal(len(t)), 900, 7000); n /= np.abs(n).max(); save("schalter", n * np.exp(-t * 260) + .6 * np.roll(n, 700) * np.exp(-np.maximum(0, t - .022) * 180) * (t > .022) + .5 * np.sin(tau * 1300 * t) * np.exp(-t * 130))
