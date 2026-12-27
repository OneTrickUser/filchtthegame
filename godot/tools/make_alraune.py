# Schrei der Alraune: schreiendes Baby + Eule + Wurzelgemüse. Stimmlippen-Impulse durch Formantfilter, zwei Lagen, rauer Rand.
# python3 tools/make_alraune.py -> audio/alraune.wav
import numpy as np, wave, os
SR = 44100
rng = np.random.default_rng(23)
D = 2.5; n = int(D * SR); t = np.arange(n) / SR
def weich(rate, sd):
    k = int(D * rate) + 3; return np.interp(t, np.arange(k) / rate, rng.normal(0, sd, k))
def filt(x, f, bw):          # Resonator mit gleitender Mitte
    y = np.zeros(len(x)); r = np.exp(-np.pi * bw / SR); a1 = 2 * r * np.cos(2 * np.pi * f / SR); a2 = -r * r; g = (1 - r) * np.sqrt(1 - 2 * r * np.cos(4 * np.pi * f / SR) + r * r)
    y1 = y2 = 0.0
    for i in range(len(x)):
        y0 = g[i] * x[i] + a1[i] * y1 + a2 * y2; y[i] = y0; y2 = y1; y1 = y0
    return y
def lage(kurve, zit, rau, formanten, saat):
    f0 = np.interp(t, *kurve) * (1 + zit * np.sin(2 * np.pi * np.cumsum(6.4 + weich(3, .7)) / SR) + weich(28, .008))
    ph = np.cumsum(f0) / SR; fr = ph % 1.0
    q = np.where(fr < .58, .5 - .5 * np.cos(np.pi * fr / .58), np.where(fr < .72, np.cos(np.pi / 2 * (fr - .58) / .14), 0))
    q = np.diff(q, prepend=0) * SR / f0 / 6                       # Ableitung: helle, gepresste Stimme
    unter = 1 - rau * (.5 + .5 * np.sign(np.sin(np.pi * ph)))      # Unterton: Stimme kippt
    q = q * unter + rng.normal(0, .10, n) * (.4 + .6 * (fr < .5))
    return sum(a * filt(q, np.interp(t, [0, .25, 1.5, D], fs), bw) for fs, bw, a in formanten)
auf = [0, .10, .42, .95, 1.35, 1.95, D]
kipp = np.interp(t, [0, .7, .8, 1.15, 1.25, 1.9, D], [.0, .0, .55, .55, .1, .5, .2])
eins = lage((auf, [430, 690, 830, 770, 900, 760, 420]), .022, kipp, [([700, 1150, 1080, 700], 130, 1.0), ([1500, 1900, 1750, 1300], 190, .8), ([3100, 3500, 3350, 2900], 260, .65), ([4600, 4900, 4800, 4400], 420, .3)], 1)
zwei = lage((auf, [610, 1010, 1190, 1120, 1290, 1080, 560]), .030, kipp * .6, [([1050, 1300, 1250, 950], 200, .7), ([2500, 2900, 2700, 2300], 300, .8), ([5200, 5600, 5400, 5000], 600, .25)], 2)
x = eins / np.abs(eins).max() + .42 * zwei / np.abs(zwei).max()
x *= np.interp(t, [0, .03, .12, 1.0, 1.08, 1.18, 1.9, 2.3, D], [0, .6, 1, .92, .55, 1, .85, .25, 0])
x = np.tanh(x * 1.5) / np.tanh(1.5)
# Gewächshaus: kurze gläserne Rückwürfe
y = x.copy()
for d, a in ((.013, .22), (.029, .18), (.047, .13), (.083, .10), (.121, .07), (.178, .045)):
    m = int(d * SR); y[m:] += a * x[:-m]
y -= np.convolve(y, np.ones(150) / 150, 'same')                   # Rumpeln weg
y = y / np.abs(y).max() * .72; y[-900:] *= np.linspace(1, 0, 900)
with wave.open(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'audio', 'alraune.wav'), 'wb') as w:
    w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((y * 32767).astype('<i2').tobytes())
S = np.abs(np.fft.rfft(y * np.hanning(n))); f = np.fft.rfftfreq(n, 1 / SR)
print('Spitze %.0f Hz, Schwerpunkt %.0f Hz, RMS %.3f' % (f[S.argmax()], (f * S).sum() / S.sum(), np.sqrt((y ** 2).mean())))
