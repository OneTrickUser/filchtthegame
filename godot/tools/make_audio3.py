# Klänge für Jahr 3 (eigene Datei, damit die älteren Klänge unverändert bleiben)
import os
q = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "make_audio.py")).read().split("\n")
kopf = []; k = 0
while k < len(q):      # nur Importe, Einstellungen und Funktionen übernehmen
    z = q[k]
    if z.startswith(("import ", "from ", "SR", "OUT", "rng", "random.seed", "np.random", "os.makedirs")): kopf.append(z)
    elif z.startswith("def "):
        kopf.append(z); k += 1
        while k < len(q) and (q[k].startswith((" ", "\t")) or q[k] == ""): kopf.append(q[k]); k += 1
        continue
    k += 1
exec("\n".join(kopf))
n = int(3.6 * SR); t = np.arange(n) / SR
f = np.interp(t, [0, .35, .9, 2.4, 3.0, 3.6], [260, 420, 560, 540, 430, 300]) * (1 + .008 * np.sin(2 * np.pi * 5.2 * t))
h = osc('triangle', f) * .7 + osc('sine', f * 2.01) * .22 + osc('sine', f * 3) * .09 + biquad(rng.uniform(-1, 1, n), 'bandpass', 900, 1.5) * .12
h *= np.interp(t, [0, .25, 1, 2.6, 3.6], [0, .7, 1, .8, 0]); e = h.copy()
for d, a in ((.23, .3), (.41, .2), (.67, .12)): m = int(d * SR); e[m:] += h[:-m] * a
save('heulen', e / np.max(np.abs(e)) * .75)
n = int(3.2 * SR); t = np.arange(n) / SR
r = biquad(rng.uniform(-1, 1, n), 'bandpass', np.interp(t, [0, 1.6, 3.2], [420, 900, 380]), 2.2) * (.55 + .45 * np.sign(np.sin(2 * np.pi * np.cumsum(np.interp(t, [0, 1.6, 3.2], [17, 26, 14])) / SR)))
r += biquad(rng.uniform(-1, 1, n), 'lowpass', 120, .8) * 1.5 + osc('sine', np.full(n, 52.0)) * .15
r *= np.interp(t, [0, .8, 1.7, 2.1, 3.2], [0, .8, 1, .45, 0]); save('roecheln', r / np.max(np.abs(r)) * .75)
n = int(2.0 * SR); t = np.arange(n) / SR
p = biquad(rng.uniform(-1, 1, n), 'lowpass', 420, .8) * (np.maximum(0, np.sin(2 * np.pi * 25 * t)) ** 2) * (.75 + .25 * np.sin(2 * np.pi * .5 * t)); save('schnurren', p / np.max(np.abs(p)) * .6)
n = int(.28 * SR); t = np.arange(n) / SR
s = np.sin(2 * np.pi * np.interp(t, [0, .05, .28], [170, 85, 60]) * t) * np.exp(-t * 26) + biquad(rng.uniform(-1, 1, n), 'bandpass', 1400, 1) * np.exp(-t * 70) * .8; save('stempel', s / np.max(np.abs(s)) * .8)
print("ok")
