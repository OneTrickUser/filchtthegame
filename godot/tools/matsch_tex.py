# Matschspuren (1,3 × 2,4 m): Stiefelabdrücke mit Profil, Klumpen und Spritzer → textures/matsch_{0,1,2}.png + _n.png
import numpy as np
from PIL import Image
W, H = 560, 1024; PX = W / 1.3
def noise(rng, w, h, cells):
    out = np.zeros((h, w)); amp = 1.0; tot = 0
    for c in cells:
        g = rng.random((int(h / c) + 3, int(w / c) + 3)).astype(np.float32)
        im = Image.fromarray(g).resize((int(g.shape[1] * c), int(g.shape[0] * c)), Image.BICUBIC); out += amp * np.asarray(im)[:h, :w]; tot += amp; amp *= .55
    return out / tot
Y, X = np.mgrid[0:H, 0:W].astype(np.float32)
sm = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))
for v in range(3):
    r = np.random.default_rng(40 + v); n1 = noise(r, W, H, [70, 32, 15, 7]); n2 = noise(r, W, H, [18, 8, 4, 2]); hgt = np.zeros((H, W), np.float32)
    for k in range(12):                                                 # Schritte (Zehen nach unten = Laufrichtung +z)
        wer = k // 6; k = k % 6; cx = W / 2 + (.17 if wer else -.15) * PX + (-1 if k % 2 else 1) * .105 * PX + r.normal() * 9; cy = (.20 + .17 * wer + k * .36) * PX + r.normal() * 8; a = (-1 if k % 2 else 1) * .16 + r.normal() * .07; s = -1 if k % 2 else 1
        dx, dy = X - cx, Y - cy; u = (dx * np.cos(a) + dy * np.sin(a)) / PX; w = (-dx * np.sin(a) + dy * np.cos(a)) / PX
        sohle = 1 - sm(.85, 1.12, np.hypot((u - s * .004) / (.052 + .010 * sm(-.04, .07, w)), (w - .045) / .105) + (n2 - .5) * .35)
        absatz = 1 - sm(.85, 1.15, np.hypot(u / .040, (w + .105) / .040) + (n2 - .5) * .35)
        profil = .45 + .55 * sm(-.15, .35, np.sin(w * 2 * np.pi / .021) + .5 * np.cos(u * 2 * np.pi / .035))
        frisch = [1.0, .92, .8, .68, .55, .42][k]
        m = np.maximum(sohle, absatz) * profil * sm(1 - frisch - .12, 1 - frisch + .25, n1 * .75 + n2 * .35); hgt = np.maximum(hgt, m * (.55 + .4 * frisch))
        rand = np.exp(-((np.hypot(u / .062, (w - .02) / .15) - 1.08) / .10) ** 2) * sm(.52, .66, n1) * frisch; hgt = np.maximum(hgt, rand * .42)      # herausgequollener Wulst
    for k in range(11):                                                 # abgefallene Klumpen
        cx, cy, R = W / 2 + r.normal() * .22 * PX, r.uniform(.15, 1.7) * PX, r.uniform(.015, .052) * PX; d = np.hypot(X - cx, (Y - cy) * r.uniform(.8, 1.2)) / R + (n1 - .5) * 1.5 + (n2 - .5) * .6; hgt = np.maximum(hgt, 1 - sm(.55, 1.05, d))
    for k in range(420):
        R = r.uniform(.0012, .0065) * PX; cx, cy = W / 2 + r.normal() * .22 * PX, r.uniform(.05, 2.3) * PX; x0, x1, y0, y1 = [int(q) for q in (max(0, cx - 9), min(W, cx + 9), max(0, cy - 9), min(H, cy + 9))]
        if x1 > x0 and y1 > y0: hgt[y0:y1, x0:x1] = np.maximum(hgt[y0:y1, x0:x1], (1 - sm(.5, 1.1, np.hypot(X[y0:y1, x0:x1] - cx, Y[y0:y1, x0:x1] - cy) / R)) * .7)
    schleier = sm(.50, .78, n1) * np.exp(-((X - W / 2) / (.24 * PX)) ** 2) * .55 * np.clip(1.15 - Y / H, 0, 1)      # dünner Schmierfilm
    al = np.clip(np.maximum(sm(.05, .42, hgt) * .96, schleier), 0, 1) * sm(0, 26, X) * sm(0, 26, W - X) * sm(0, 26, Y) * sm(0, 26, H - Y)
    t = np.clip(hgt * .8 + (n2 - .5) * .7, 0, 1)[..., None]; col = np.array([44, 31, 20]) * (1 - t) + np.array([88, 64, 42]) * t
    Image.fromarray(np.dstack([col, al * 255]).clip(0, 255).astype(np.uint8), "RGBA").save(f"textures/matsch_{v}.png")
    q = hgt * 7 + n2 * 2.2 * (hgt > .03); gy, gx = np.gradient(q); N = np.dstack([-gx, gy, np.ones_like(q)]); N /= np.linalg.norm(N, axis=2, keepdims=True); Image.fromarray(((N * .5 + .5) * 255).astype(np.uint8)).save(f"textures/matsch_{v}_n.png")
