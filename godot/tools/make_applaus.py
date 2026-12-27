# „Vorhang auf!“: Applaus, Gelächter, Blech, Vorhangseil → audio/*.wav (alles gerechnet)
import numpy as np, wave, os
S = 32000; Z = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "audio"); r = np.random.default_rng(7)
def ab(n, a, laut=.85):
    a = a / (np.abs(a).max() + 1e-9) * laut; w = wave.open(os.path.join(Z, n + ".wav"), "wb"); w.setnchannels(1); w.setsampwidth(2); w.setframerate(S); w.writeframes((a * 32767).astype("<i2").tobytes()); w.close(); print(n, len(a) / S)
def band(x, f0, f1):
    F = np.fft.rfft(x); f = np.fft.rfftfreq(len(x), 1 / S); F *= np.exp(-np.clip(f0 - f, 0, None) ** 2 / (f0 * .35) ** 2) * np.exp(-np.clip(f - f1, 0, None) ** 2 / (f1 * .5) ** 2); return np.fft.irfft(F, len(x))
def applaus(sek, leute, an=.25, aus=1.1):
    n = int(S * sek); o = np.zeros(n + S)
    for p in range(leute):
        f = r.uniform(700, 1700); takt = r.uniform(3.4, 5.4); t = r.uniform(0, .5); lt = r.uniform(.35, 1.) ; q = np.arange(int(S * .035)); kl = band(r.normal(size=len(q)), f, f * 2.1) * np.exp(-q / S / r.uniform(.004, .009)); kl /= np.abs(kl).max()
        while t < sek:
            i = int(t * S); o[i:i + len(kl)] += kl * lt * r.uniform(.7, 1.1); t += 1 / takt * r.uniform(.88, 1.12)
    h = np.minimum(1, np.arange(n) / S / an) * np.clip((sek - np.arange(n) / S) / aus, 0, 1); o = o[:n] * h; e = np.zeros(int(S * .5)); e[0] = 1; e += r.normal(size=len(e)) * np.exp(-np.arange(len(e)) / S / .12) * .035; return np.convolve(o, e)[:n]
ab("applaus", applaus(3.4, 46)); ab("applaus_wenig", applaus(1.5, 6, .05, .5), .5)
def lachen(sek, leute):
    n = int(S * sek); o = np.zeros(n + S)
    for p in range(leute):
        f0 = r.choice([r.uniform(130, 190), r.uniform(230, 380)]); t = r.uniform(0, .55); tk = r.uniform(4.6, 6.2); lt = r.uniform(.4, 1.); fo = np.array([780, 1250, 2700]) * (1 + (f0 > 200) * .16) * r.uniform(.92, 1.1); si = r.integers(5, 10)
        for k in range(si):
            d = r.uniform(.085, .12); m = int(S * d); q = np.arange(m) / S; f = f0 * (1.25 - .045 * k) * (1 + .12 * np.sin(np.pi * q / d)); ph = np.cumsum(f) / S; g = ((ph % 1.) < .35) * np.sin(np.pi * (ph % 1.) / .35) - .22; g = g + r.normal(size=m) * .10; h = r.normal(size=int(S * .035)) * .30
            x = np.concatenate([h * np.linspace(.2, 1, len(h)), g * np.sin(np.pi * np.minimum(1, q / d * 1.0)) ** .6]); F = np.fft.rfft(x, 8192); fr = np.fft.rfftfreq(8192, 1 / S); H = sum(a / (1 + ((fr - c) / b) ** 2) for c, b, a in zip(fo, (90, 120, 200), (1, .7, .35))) + .02; y = np.fft.irfft(F * H, 8192)[:len(x) + 1200]
            i = int(t * S); o[i:i + len(y)] += y * lt * (1 - .06 * k); t += 1 / tk * r.uniform(.92, 1.08)
            if t > sek - .3: break
    o = o[:n]; o *= np.clip((sek - np.arange(n) / S) / .5, 0, 1); e = np.zeros(int(S * .5)); e[0] = 1; e += r.normal(size=len(e)) * np.exp(-np.arange(len(e)) / S / .13) * .04; return np.convolve(o, e)[:n]
ab("lachen0", lachen(2.3, 17), .75); ab("lachen1", lachen(1.6, 7), .6); ab("lachen2", lachen(2.7, 30), .8)
n = int(S * 2.2); q = np.arange(n) / S; b = sum(np.sin(2 * np.pi * f * q * (1 + .012 * np.sin(2 * np.pi * w * q)) + r.uniform(0, 6)) * np.exp(-q / d) * a for f, w, d, a in ((47, 3.1, .9, 1.), (71, 4.3, .8, .9), (113, 5.2, .7, .7), (168, 6.6, .55, .5), (251, 7.1, .4, .4), (402, 8, .3, .25)))
ab("donnerblech", np.tanh((b * (.6 + .4 * np.sin(2 * np.pi * 6.5 * q) ** 2) + band(r.normal(size=n), 60, 700) * 1.1 * np.exp(-q / .55)) * 1.3))
n = int(S * 1.3); q = np.arange(n) / S; x = band(r.normal(size=n), 300, 1500) * (.35 + .65 * np.abs(np.sin(2 * np.pi * 7 * q)) ** 6) * np.sin(np.pi * q / 1.3) ** .5; ab("seilzug", x + .4 * band(r.normal(size=n), 1800, 2600) * (np.sin(2 * np.pi * 3.5 * q) > .93), .5)
