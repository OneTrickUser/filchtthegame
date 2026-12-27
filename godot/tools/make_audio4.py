# Klänge: Holztür (Klinke, Angel, dumpfer Schlag) und der Spitzenton der fetten Dame
import os
q = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "make_audio3.py")).read(); exec(q[:q.index('n = int(3.6 * SR)')])
def schlag(n0, fs, d, amp, rausch=.3):
    t = np.arange(n - n0) / SR; s = np.zeros(n)
    s[n0:] = amp * (sum(a * np.sin(2 * np.pi * f * t) * np.exp(-t * d * (1 + i * .5)) for i, (f, a) in enumerate(fs)) + rausch * biquad(rng.uniform(-1, 1, n - n0), 'bandpass', 900, .8) * np.exp(-t * 60)); return s
n = int(1.25 * SR); t = np.arange(n) / SR
s = schlag(0, [(2350, .5), (3900, .3), (1450, .3)], 85, .30, .5) + schlag(int(.075 * SR), [(1800, .4), (3100, .3)], 95, .22, .5)      # Klinke
u = np.clip((t - .14) / .52, 0, 1); f = 210 + 120 * np.sin(np.pi * u) + 30 * np.sin(2 * np.pi * 7 * t)                          # Angel ächzt
kn = biquad((np.sin(2 * np.pi * np.cumsum(f) / SR) > .93).astype(float) * rng.uniform(.4, 1, n), 'bandpass', 780, 3.0); s += kn * np.sin(np.pi * u) ** .7 * .55
s += schlag(int(.72 * SR), [(74, 1.), (128, .6), (205, .35), (330, .2)], 15, .85, .55) + schlag(int(.79 * SR), [(1300, .4), (2600, .3)], 80, .16, .5)
s[-int(.05 * SR):] *= np.linspace(1, 0, int(.05 * SR)); save('door', s / np.max(np.abs(s)) * .8)
n = int(1.9 * SR); t = np.arange(n) / SR
f = np.interp(t, [0, .25, .5, 1.6, 1.9], [620, 880, 1046, 1060, 760]) * (1 + np.interp(t, [0, .5, 1.6], [.003, .012, .035]) * np.sin(2 * np.pi * 6.1 * t)); ph = 2 * np.pi * np.cumsum(f) / SR
h = np.sin(ph) + .45 * np.sin(2 * ph) + .30 * np.sin(3 * ph) + .10 * np.sin(4 * ph); h += .06 * biquad(rng.uniform(-1, 1, n), 'bandpass', 2600, 1.5)
h *= np.interp(t, [0, .06, .5, 1.55, 1.9], [0, .5, 1, .9, 0]); e = h.copy()
for d, a in ((.031, .3), (.077, .22), (.143, .14)): m = int(d * SR); e[m:] += h[:-m] * a
save('scream', e / np.max(np.abs(e)) * .6)
print("ok 4")
