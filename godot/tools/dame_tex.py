# Die fette Dame (Gemälde) und die zerfetzte Leinwand → assets/bilder/dame.jpg, dame_riss.jpg, dame_leer.jpg
import os, math, random, colorsys, numpy as np
from PIL import Image, ImageDraw, ImageFilter
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "bilder"); random.seed(5); R = random.uniform
src = Image.open(os.path.join(D, "portraet_6.jpg")).convert("RGB"); W, H = src.size
a = np.asarray(src).astype(float) / 255
# Hintergrund: Hut weg (oberer Streifen), Kleid rosa, Haare dunkel
mx, mn = a.max(2), a.min(2); hue = np.zeros_like(mx); d = mx - mn + 1e-6
r, g, b = a[..., 0], a[..., 1], a[..., 2]
blau = (b > r * .90) & (mx > .17); yy, xx = np.mgrid[0:H, 0:W] / np.array([H, W])[:, None, None]
grau = a.mean(2, keepdims=True); rosa = grau * np.array([1.75, .82, 1.02]); a = np.where(blau[..., None] & (yy > .30)[..., None], rosa, a)
a = np.where((blau & (yy < .30))[..., None], np.array([.045, .06, .055]), a)
haar = (r > b * 1.35) & (yy < .40) & (np.hypot((xx - .54) / .115, (yy - .215) / .115) > 1) & (mx > .2); a = np.where(haar[..., None], grau * np.array([.55, .30, .20]), a)
im = Image.fromarray((np.clip(a, 0, 1) * 255).astype("uint8")); S = 1024; h = int(S * 1.1 / .8)
# breiter: Figur um die Mittelachse strecken (Gesicht weniger als Körper)
im = im.resize((S, h), Image.LANCZOS); q = np.asarray(im); Y, X = np.mgrid[0:h, 0:S]; k = np.interp(Y / h, [0, .12, .33, .45, 1], [1.12, 1.20, 1.28, 1.50, 1.62]); c = .535 * S
sx = np.clip((X - c) / k + c, 0, S - 1).astype(int); q = q[Y, sx]; im = Image.fromarray(q)
dr = ImageDraw.Draw(im, "RGBA")
def fleck(x, y, rx, ry, col, n=26, rot=0):
    for _ in range(n):
        t = R(0, 6.283); u = math.sqrt(R(0, 1)); px = x + math.cos(t) * u * rx; py = y + math.sin(t) * u * ry; s = R(.18, .42) * min(rx, ry) + 3; j = R(.75, 1.25); dr.ellipse([px - s * 1.5, py - s, px + s * 1.5, py + s], fill=tuple(int(min(255, v * j)) for v in col) + (int(R(120, 210)),))
# Haar über den alten Hut, Kranz aus Weinlaub und Trauben
fleck(c, h * .085, S * .17, h * .062, (58, 31, 20), 150); [fleck(c + s * S * .165, h * .21, S * .045, h * .10, (54, 29, 19), 60) for s in (-1, 1)]
for i in range(15):
    t = math.pi * (1.02 + .96 * i / 14); x = c + math.cos(t) * S * .185; y = h * .135 + math.sin(t) * h * .072
    fleck(x, y, 26, 17, (62, 92, 34), 14)
    if i % 2: [dr.ellipse([u - 9, v - 9, u + 9, v + 9], fill=(74, 28, 84, 230)) for u, v in [(x + R(-20, 20), y + R(-4, 24)) for _ in range(6)]]
# Doppelkinn, rote Backen, Perlenkette, Weinglas
dr.arc([c - S * .10, h * .27, c + S * .10, h * .345], 15, 165, fill=(150, 98, 70, 170), width=7)
for s in (-1, 1): fleck(c + s * S * .070, h * .252, 26, 16, (206, 98, 84), 16)
for i in range(17): t = math.pi * (i + .5) / 17; x = c + math.cos(t) * S * .16; y = h * .375 + math.sin(t) * h * .055; dr.ellipse([x - 12, y - 12, x + 12, y + 12], fill=(222, 210, 184, 255)); dr.ellipse([x - 6, y - 8, x, y - 2], fill=(255, 250, 235, 255))
gx, gy = S * .17, h * .60
dr.polygon([(gx - 48, gy - 100), (gx + 48, gy - 100), (gx + 30, gy), (gx - 30, gy)], fill=(120, 20, 34, 225)); dr.ellipse([gx - 48, gy - 114, gx + 48, gy - 86], fill=(158, 36, 50, 255)); dr.rectangle([gx - 5, gy, gx + 5, gy + 90], fill=(200, 190, 165, 210)); dr.ellipse([gx - 40, gy + 82, gx + 40, gy + 102], fill=(200, 190, 165, 210)); fleck(gx + 10, gy + 48, 62, 34, (214, 158, 122), 60)
def oel(im, s=9, k=3):
    for _ in range(k): im = im.filter(ImageFilter.ModeFilter(s))
    n = np.random.default_rng(3).normal(0, 1, (im.height // 5, im.width // 3)); n = np.asarray(Image.fromarray(((n - n.min()) / (n.max() - n.min()) * 255).astype("uint8")).resize(im.size, Image.BICUBIC)).astype(float) / 255 - .5
    A = np.asarray(im).astype(float) * (1 + n[..., None] * .22); V = np.hypot((X / S - .5) * 1.5, (Y / h - .45) * 1.25)[..., None]; return Image.fromarray(np.clip(A * np.clip(1.22 - V * .75, .35, 1.1), 0, 255).astype("uint8"))
dame = oel(im); dame.save(os.path.join(D, "dame.jpg"), quality=92)
grund = Image.open(os.path.join(D, "portraet_grund.jpg")).convert("RGB"); w4, h2 = grund.width // 4, grund.height // 2
leer = grund.crop((w4 * 2, 0, w4 * 3, h2)).resize((S, h), Image.LANCZOS); leer.save(os.path.join(D, "dame_leer.jpg"), quality=90)
riss = leer.copy(); dr = ImageDraw.Draw(riss)
for k in range(4):        # vier Krallenhiebe: dunkle Schlitze mit hellem, aufgerolltem Leinwandrand
    x0 = S * (.16 + .20 * k); P, Q = [], []
    for i in range(25): t = i / 24; x = x0 + S * .20 * t + 14 * math.sin(i * 1.3 + k); y = h * (.10 + .04 * k) + h * .70 * t; b_ = (10 + 46 * math.sin(math.pi * t)) * R(.8, 1.15); P.append((x - b_, y)); Q.append((x + b_, y))
    dr.polygon([(x - 13, y) for x, y in P] + [(x + 13, y) for x, y in Q[::-1]], fill=(176, 158, 122)); dr.polygon(P + Q[::-1], fill=(12, 9, 7))
riss.filter(ImageFilter.GaussianBlur(1.2)).save(os.path.join(D, "dame_riss.jpg"), quality=90)
