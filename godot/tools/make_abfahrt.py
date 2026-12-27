# Rennstrecke „Seifenkistenrennen“: Mittellinie, Höhenprofil und Geländehöhen berechnen -> assets/karten/abfahrt.json
#   Start am Schlosstor (0, 0), Ziel in Hogsmeade. Fahrtrichtung nach −z.
#   python tools/make_abfahrt.py [vorschau.png]
import json, base64, sys
import numpy as np

P = np.array([(0, 40), (0, 0), (0, -55), (32, -108), (88, -132), (118, -182), (84, -232), (14, -240), (-50, -248), (-92, -282), (-100, -330), (-84, -374), (-26, -384), (40, -392), (78, -440), (52, -500),
     (-14, -520), (-78, -548), (-92, -606), (-44, -648), (14, -672), (34, -724), (12, -782), (0, -840), (0, -900), (0, -960)], float)
def catmull(P, n=60):
    out = []
    for i in range(len(P) - 1):
        p0, p1, p2, p3 = P[max(i - 1, 0)], P[i], P[i + 1], P[min(i + 2, len(P) - 1)]
        t = np.linspace(0, 1, n, endpoint=False)[:, None]
        out.append(.5 * (2 * p1 + (p2 - p0) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t ** 2 + (3 * p1 - p0 - 3 * p2 + p3) * t ** 3))
    return np.vstack(out + [P[-1:]])
R = catmull(P); s = np.append(0, np.cumsum(np.linalg.norm(np.diff(R, axis=0), axis=1))); L = int(s[-1]); S = np.arange(0, L + 1.0)
X = np.interp(S, s, R[:, 0]); Z = np.interp(S, s, R[:, 1])
i0 = int(np.argmin(np.hypot(X, Z)))                         # Startlinie
i1 = int(np.argmin(np.abs(Z + 850) + np.abs(X)))            # Ziellinie
ib = int(np.argmin(np.abs(Z + 312) + (X > 0) * 999))         # Brücke
# ---- Höhenprofil: Gefälle je Meter
knick = [(0, 0), (i0 - 2, .0), (i0 + 10, .13), (i0 + 60, .12), (i0 + 110, .07), (i0 + 180, .06), (i0 + 260, .10), (i0 + 340, .05), (i0 + 420, .11), (i0 + 520, .06), (i0 + 600, .035), (i0 + 690, .05), (i0 + 760, .11), (i0 + 860, .06), (i0 + 960, .10), (i0 + 1040, .06), (i1 - 60, .045), (i1, .0), (L, .0)]
g = np.interp(S, *zip(*knick)); H = np.cumsum(g[::-1])[::-1]; H -= H[-1]
H = H + .55 * np.sin(S / 23.) * np.clip((S - i0 - 60) / 60, 0, 1) * np.clip((i1 - 90 - S) / 60, 0, 1)
schanzen = [i0 + 215, ib + 175, ib + 330, ib + 520]        # Absprungkante
for q in schanzen:
    a = np.clip((S - (q - 9)) / 9, 0, 1); H += np.where((S >= q - 9) & (S <= q), 1.15 * a * a, 0)
# ---- Kurvenneigung aus der Krümmung
T = np.stack([np.gradient(X), np.gradient(Z)], 1); T /= np.linalg.norm(T, axis=1)[:, None]; w = np.unwrap(np.arctan2(T[:, 0], T[:, 1])); k = np.gradient(w); k = np.convolve(np.pad(k, 9, "edge"), np.ones(19) / 19, "valid")
B = np.clip(-k * 5.5, -.16, .16)                              # Querneigung (m Höhe je m nach links): Außenseite höher
W = np.full(len(S), 5.0); W += 1.3 * np.clip(np.abs(k) / .018, 0, 1); d = np.abs(S - ib); W[d < 16] = 4.2      # Halbe Breite, schmale Brücke
# ---- Gelände
D = 3.0; x0, x1, z0, z1 = -300, 300, -1080, 150; xs = np.arange(x0, x1 + 1, D); zs = np.arange(z0, z1 + 1, D); GX, GZ = np.meshgrid(xs, zs)
rng = np.random.default_rng(5)
def rausch(x, z, f, seed):
    r = np.random.default_rng(seed); n = 256; v = r.random((n, n)); a = x * f + 900.; b = z * f + 900.; i, j = np.floor(a).astype(int), np.floor(b).astype(int); u, t = a - i, b - j; u, t = u * u * (3 - 2 * u), t * t * (3 - 2 * t); i %= n; j %= n; e = lambda p, q: v[(i + p) % n, (j + q) % n]
    return (e(0, 0) * (1 - u) + e(1, 0) * u) * (1 - t) + (e(0, 1) * (1 - u) + e(1, 1) * u) * t - .5
sub = np.arange(0, len(S), 4); num = np.zeros_like(GX, float); den = np.zeros_like(num); best = np.full(GX.shape, 1e9); bi = np.zeros(GX.shape, int)
for i in range(0, len(S), 2):
    d2 = (GX - X[i]) ** 2 + (GZ - Z[i]) ** 2; m = d2 < best; best[m] = d2[m]; bi[m] = i
    if i % 4 == 0: q = 1 / (d2 + 60) ** 2.2; num += q * H[i]; den += q
dist = np.sqrt(best); weit = num / den
huegel = rausch(GX, GZ, 1 / 95., 1) * 34 + rausch(GX, GZ, 1 / 38., 2) * 11 + rausch(GX, GZ, 1 / 13., 3) * 2.2
rand = np.clip((dist - 70) / 160, 0, 1); G = weit + huegel * np.clip((dist - 11) / 60, 0, 1) ** 1.2 + rand ** 1.6 * 46 * (.8 + rausch(GX, GZ, 1 / 120., 7) * 1.6)
seite = (GX - X[bi]) * T[bi, 1] - (GZ - Z[bi]) * T[bi, 0]     # + = links der Fahrtrichtung (Fahrt nach −z: +x ist rechts, darum Vorzeichen unten)
links = seite
strasse = H[bi] + B[bi] * np.clip(links, -W[bi], W[bi])
f = np.clip((dist - W[bi] - 1.2) / 9, 0, 1); f = f * f * (3 - 2 * f); G = strasse * (1 - f) + G * f
G -= .22 * np.clip(1 - np.abs(dist - W[bi] * .4) / (W[bi] + 2), 0, 1)          # unter dem Straßenband bleiben
# Dorf flach
v = np.clip((-GZ - 770) / 40, 0, 1) * np.clip((1030 + GZ) / 40, 0, 1) * np.clip((62 - np.abs(GX)) / 25, 0, 1); G = G * (1 - v) + np.minimum(G, H[bi] - .06) * v * (dist < 60) + G * v * (dist >= 60)
# Schlossplatz oben flach
v = np.clip((GZ + 8) / 14, 0, 1) * np.clip((110 - np.abs(GX)) / 40, 0, 1); G = G * (1 - v) + (H[i0] - .08) * v
# Fluss unter der Brücke
b = ib; n = np.array([T[b, 1], -T[b, 0]]); lau = (GX - X[b]) * T[b, 0] + (GZ - Z[b]) * T[b, 1] + 13 * np.sin(((GX - X[b]) * n[0] + (GZ - Z[b]) * n[1]) / 38.) * np.clip((np.abs((GX - X[b]) * n[0] + (GZ - Z[b]) * n[1]) - 14) / 40, 0, 1)
wasser = float(H[b] - 5.2); r = np.clip((np.abs(lau) - 7) / 15, 0, 1); r = r * r * (3 - 2 * r); tal = np.minimum(G, wasser - 1.3); G = tal * (1 - r) + G * r
ww = np.clip((np.abs(lau) - 9) / 14, 0, 1)
low, sp = float(G.min()), float(G.max() - G.min()); q = np.round((G - low) / sp * 65535).astype("<u2")
json.dump({"x0": x0, "z0": z0, "d": D, "nx": len(xs), "nz": len(zs), "tief": low, "spanne": sp, "h": base64.b64encode(q.tobytes()).decode(), "start": i0, "ziel": i1, "bruecke": b, "wasser": wasser, "schanzen": schanzen,
           "x": np.round(X, 3).tolist(), "z": np.round(Z, 3).tolist(), "y": np.round(H, 3).tolist(), "b": np.round(B, 4).tolist(), "w": np.round(W, 2).tolist()}, open("assets/karten/abfahrt.json", "w"), separators=(",", ":"))
print("Länge", i1 - i0, "m, Brücke bei", ib - i0, "Gefälle", round(H[i0] - H[i1], 1), "m, kleinster Radius", round(1 / np.abs(k).max(), 1), "Gitter", G.shape, "Höhe", G.min().round(1), G.max().round(1), "Brücke y", H[b].round(1))
if len(sys.argv) > 1:
    from PIL import Image, ImageDraw
    gy, gx = np.gradient(G, D); sh = np.clip(.55 + (gx * .5 + gy * .5), 0, 1); im = np.stack([sh * 170, sh * 200, sh * 120], 2); im[(G < wasser) & (np.abs(lau) < 20)] = (60, 100, 160); im = Image.fromarray(im.astype("uint8")).resize((len(xs) * 3, len(zs) * 3)); dr = ImageDraw.Draw(im)
    for i in range(i0, i1): px, pz = (X[i] - x0) / D * 3, (Z[i] - z0) / D * 3; dr.ellipse((px - 2, pz - 2, px + 2, pz + 2), fill=(200, 160, 90))
    for i in schanzen + [i0, i1, b]: px, pz = (X[i] - x0) / D * 3, (Z[i] - z0) / D * 3; dr.ellipse((px - 5, pz - 5, px + 5, pz + 5), outline=(255, 0, 0), width=2)
    im.save(sys.argv[1])
