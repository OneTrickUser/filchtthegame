# Gemalte Porträts fürs Schloss: Studiobilder der eigenen Figuren → Ölgemälde (Kuwahara-Filter, Firnis, dunkler Grund)
# Aufruf: portraet_tex.py <ordner mit *_oben.png> name=nr …
import sys, os
import numpy as np
from PIL import Image, ImageFilter
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "bilder")
rng = np.random.default_rng(5)
def noise(h, w, z):
    s = np.zeros((h, w))
    for k, a in ((z, 1), (z * 2, .5), (z * 4, .25)): s += a * np.asarray(Image.fromarray(rng.random((k, k)).astype(np.float32)).resize((w, h), Image.BICUBIC))
    return s / 1.75
def kuwahara(a, r):
    P = np.pad(a, ((r, r), (r, r), (0, 0)), mode="edge"); I = np.cumsum(np.cumsum(np.pad(P, ((1, 0), (1, 0), (0, 0))), 0), 1); J = np.cumsum(np.cumsum(np.pad(P.mean(2) ** 2, ((1, 0), (1, 0))), 0), 1); L = np.cumsum(np.cumsum(np.pad(P.mean(2), ((1, 0), (1, 0))), 0), 1); h, w = a.shape[:2]; k = r + 1; best = np.full((h, w), 1e9); out = a.copy()
    S = lambda T, y, x: T[y + k:y + k + h, x + k:x + k + w] - T[y:y + h, x + k:x + k + w] - T[y + k:y + k + h, x:x + w] + T[y:y + h, x:x + w]
    for y, x in ((0, 0), (0, r), (r, 0), (r, r)):
        n = k * k; m = S(I, y, x) / n; v = S(J, y, x) / n - (S(L, y, x) / n) ** 2; q = v < best; best[q] = v[q]; out[q] = m[q]
    return out
# --atlas <ordner> name…  → portraet_atlas.png (4×4 Figuren mit Alpha) und portraet_grund.jpg (4×2 gemalte Hintergründe)
def farbe(a):
    l = a.mean(2, keepdims=True); return (l + (a - l) * .82) * np.array([1.02, .90, .68]) * .84
def atlas(d, namen, W=384, H=528):
    A = np.zeros((H * 4, W * 4, 4), np.uint8)
    for j, n in enumerate(namen[:16]):
        im = Image.open(os.path.join(d, n + "_oben.png")).convert("RGBA").resize((W, H), Image.LANCZOS)      # Bilder aus leute.gd mit FREI=1 (durchsichtiger Grund)
        g = np.asarray(im).astype(np.float64); a, g = g[..., :3], g[..., 3]; pg = [os.path.join(d, n + "_grund%d.png" % k) for k in (0, 1)]
        if os.path.exists(pg[1]):
            q = [np.asarray(Image.open(x).convert("RGB").resize((W, H), Image.LANCZOS)).astype(np.float64) for x in pg]; u = np.abs(q[0] - q[1]).sum(2); g = 255 * (1 - np.clip(u / u[0, 0], 0, 1)); a = np.minimum(q[0], q[1])
        for _ in range(3): b = np.asarray(Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(3))).astype(np.float64); w = np.asarray(Image.fromarray(((g > 128) * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(3))) / 255.0 + 1e-3; a = np.where((g > 128)[..., None], a, np.clip(b / w[..., None], 0, 255))
        m = np.asarray(Image.fromarray(((g > 110) * 255).astype(np.uint8)).filter(ImageFilter.MedianFilter(5)).filter(ImageFilter.GaussianBlur(1.3))) / 255.0
        a += (noise(H, W, 40)[..., None] - .5) * 24; a = farbe(kuwahara(a, 3) * (.90 + .2 * noise(H, W, 90)[..., None]))
        A[(j // 4) * H:(j // 4 + 1) * H, (j % 4) * W:(j % 4 + 1) * W] = np.dstack([np.clip(a, 0, 255), m * 255]).astype(np.uint8)
    Image.fromarray(A).save(os.path.join(OUT, "portraet_atlas.png"))
    G = np.zeros((H * 2, W * 4, 3), np.uint8); yy, xx = np.mgrid[0:H, 0:W]; u = xx / W; v = yy / H
    def flach(c): r = np.hypot(u - .45, v - .38); return np.array(c, float) * (1.7 - 1.6 * r[..., None])
    def berge(himmel, ferne, wiese):
        t = v[..., None]; a = np.array(himmel[0], float) * (1 - t) + np.array(himmel[1], float) * t; a = a * (.8 + .5 * noise(H, W, 5)[..., None])
        for k in range(4):
            q = k / 3; lin = .42 + .13 * k + (.12 - .02 * k) * (noise(1, W, 5 + 2 * k)[0] - .5) * 2; f = np.array(ferne, float) * (1 - q) + np.array(wiese, float) * q; a = np.where((v > lin)[..., None], f * (.7 + .6 * noise(H, W, 14)[..., None]), a)
        return a
    def vorhang(c): f = .5 + .5 * np.sin(u * 46 + 2.5 * np.sin(v * 3 + u * 4)); return np.array(c, float) * (.35 + .95 * f[..., None] ** 1.5) * (1.25 - .6 * v[..., None])
    def regal():
        a = np.ones((H, W, 3)) * (22, 14, 8); y = 0
        while y < H:
            h = H // 6; x = 0
            while x < W:
                b = int(rng.integers(9, 22)); hh = int(h * rng.uniform(.62, .86)); c = np.array([(96, 38, 24), (46, 58, 38), (38, 44, 66), (92, 70, 36), (60, 40, 28)][rng.integers(5)]) * rng.uniform(.6, 1.1); p = np.abs(np.linspace(-1, 1, b)); a[y + h - 8 - hh:y + h - 8, x:x + b] = (c * (1.15 - .6 * p[:, None] ** 2))[None, :min(b, W - x)]; x += b + 1
            a[y + h - 8:y + h] = (70, 46, 26); y += h
        return a[:H]
    def fenster():
        a = np.ones((H, W, 3)) * (44, 38, 32) * (.7 + .6 * noise(H, W, 9)[..., None]); s = berge(((70, 88, 120), (190, 150, 96)), (70, 80, 96), (44, 52, 34)); b = np.where(v > .28, np.abs(u - .74) < .2, np.hypot((u - .74) / .2, (v - .28) / .2) < 1) & (v < .78); sp = (np.abs(u - .74) < .008) | (np.abs((v * 7) % 1 - .5) > .47); return np.where((b & ~sp)[..., None], s, a)
    for j, a in enumerate([flach((70, 48, 28)), berge(((90, 108, 130), (206, 176, 120)), (96, 110, 120), (66, 70, 34)), vorhang((112, 26, 20)), regal(), fenster(), vorhang((34, 58, 44)), berge(((40, 44, 70), (150, 84, 56)), (60, 56, 76), (30, 34, 28)), flach((40, 52, 48))]):
        a = kuwahara(a + (noise(H, W, 40)[..., None] - .5) * 24, 4); G[(j // 4) * H:(j // 4 + 1) * H, (j % 4) * W:(j % 4 + 1) * W] = np.clip(farbe(a) * .8, 0, 255)
    Image.fromarray(G).save(os.path.join(OUT, "portraet_grund.jpg"), quality=91)
if sys.argv[1] == "--atlas": atlas(sys.argv[2], sys.argv[3:]); sys.exit()
d = sys.argv[1]; BG = [(58, 42, 26), (34, 44, 36), (62, 34, 24), (36, 38, 52), (48, 44, 30), (50, 32, 36), (30, 42, 48), (56, 46, 34)]
for j, a in enumerate(sys.argv[2:]):
    n, nr = a.split("="); im = Image.open(os.path.join(d, n + "_oben.png")).convert("RGB"); W, H = (704, 520) if nr == "norris" else (512, 704); s = max(W / im.width, H / im.height); im = im.resize((round(im.width * s), round(im.height * s)), Image.LANCZOS); x = (im.width - W) // 2; y = max(0, (im.height - H) // 2); a = np.asarray(im.crop((x, y, x + W, y + H))).astype(np.float64)
    g = np.abs(a - np.array([34, 35, 40])).max(2); mask = np.asarray(Image.fromarray(((g > 14) * 255).astype(np.uint8)).filter(ImageFilter.MedianFilter(7)).filter(ImageFilter.GaussianBlur(2))) / 255.0
    yy, xx = np.mgrid[0:H, 0:W]; r = np.hypot((xx - W * .45) / W, (yy - H * .38) / H); bg = np.array((120, 70, 34) if nr == "norris" else BG[j % 8], float)[None, None] * (1.5 - 1.5 * r[..., None]) * (.6 + .8 * noise(H, W, 6)[..., None]); a = a * mask[..., None] + np.maximum(bg, 4) * (1 - mask[..., None])
    a += (noise(H, W, 40)[..., None] - .5) * 26; a = kuwahara(kuwahara(a, 4), 2); t = noise(H, W, 90)[..., None]; a = a * (.90 + .2 * t)
    l = a.mean(2, keepdims=True); a = (l + (a - l) * .82) * np.array([1.02, .90, .68]) * .84; v = 1 - .55 * np.clip(np.hypot((xx - W / 2) / W, (yy - H / 2) / H) * 1.5 - .35, 0, 1); a *= v[..., None]
    c = noise(H, W, 34); cr = np.exp(-(np.abs(c - .5) / .004) ** 2); a *= (1 - .16 * cr)[..., None]
    Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).save(os.path.join(OUT, "portraet_%s.jpg" % nr), quality=90)
