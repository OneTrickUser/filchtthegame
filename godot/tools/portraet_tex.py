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
d = sys.argv[1]; BG = [(58, 42, 26), (34, 44, 36), (62, 34, 24), (36, 38, 52), (48, 44, 30), (50, 32, 36), (30, 42, 48), (56, 46, 34)]
for j, a in enumerate(sys.argv[2:]):
    n, nr = a.split("="); im = Image.open(os.path.join(d, n + "_oben.png")).convert("RGB"); W, H = (704, 520) if nr == "norris" else (512, 704); s = max(W / im.width, H / im.height); im = im.resize((round(im.width * s), round(im.height * s)), Image.LANCZOS); x = (im.width - W) // 2; y = max(0, (im.height - H) // 2); a = np.asarray(im.crop((x, y, x + W, y + H))).astype(np.float64)
    g = np.abs(a - np.array([34, 35, 40])).max(2); mask = np.asarray(Image.fromarray(((g > 14) * 255).astype(np.uint8)).filter(ImageFilter.MedianFilter(7)).filter(ImageFilter.GaussianBlur(2))) / 255.0
    yy, xx = np.mgrid[0:H, 0:W]; r = np.hypot((xx - W * .45) / W, (yy - H * .38) / H); bg = np.array((120, 70, 34) if nr == "norris" else BG[j % 8], float)[None, None] * (1.5 - 1.5 * r[..., None]) * (.6 + .8 * noise(H, W, 6)[..., None]); a = a * mask[..., None] + np.maximum(bg, 4) * (1 - mask[..., None])
    a += (noise(H, W, 40)[..., None] - .5) * 26; a = kuwahara(kuwahara(a, 4), 2); t = noise(H, W, 90)[..., None]; a = a * (.90 + .2 * t)
    l = a.mean(2, keepdims=True); a = (l + (a - l) * .82) * np.array([1.02, .90, .68]) * .84; v = 1 - .55 * np.clip(np.hypot((xx - W / 2) / W, (yy - H / 2) / H) * 1.5 - .35, 0, 1); a *= v[..., None]
    c = noise(H, W, 34); cr = np.exp(-(np.abs(c - .5) / .004) ** 2); a *= (1 - .16 * cr)[..., None]
    Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).save(os.path.join(OUT, "portraet_%s.jpg" % nr), quality=90)
