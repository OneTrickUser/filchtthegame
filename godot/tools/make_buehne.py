# „Vorhang auf!“: vier Prospekte in Schülermalerei (Plakafarbe auf Leinwand) → assets/bilder/prospekt0..3.jpg, 1280 × 640. Aufruf: make_buehne.py [Lockhart-Kopf.png]
import sys, os, math, random
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
Z = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "bilder"); W, H = 1280, 640; F = 2
rnd = random.Random(4); npr = np.random.default_rng(4); R = rnd.uniform
def rauschen(w, h, g, o=4):
    a = np.zeros((h, w)); s = 0
    for k in range(o):
        q = max(1, g >> k); n = npr.random((h // q + 3, w // q + 3)); im = Image.fromarray((n * 255).astype("uint8")).resize((w + 2 * q, h + 2 * q), 3); a += np.asarray(im, float)[q:q + h, q:q + w] / 255 / 2 ** k; s += 1 / 2 ** k
    return a / s
class Bild:
    def __init__(s, oben, unten):
        v = np.linspace(0, 1, H)[:, None, None]; a = np.array(oben) * (1 - v) + np.array(unten) * v; s.a = np.broadcast_to(a, (H, W, 3)).copy(); s.a *= (.88 + .24 * rauschen(W, H, 90))[..., None]; s.strich(s.a, 1)
    def strich(s, a, k):                         # sichtbare Pinselzüge, leicht schräg
        n = npr.random((H, W // 14 + 2)); n = np.asarray(Image.fromarray((n * 255).astype("uint8")).resize((W, H), 3), float) / 255; a *= (.90 + .20 * n * k)[..., None]
    def flaeche(s, P, c, wackel=5, rand=None, st=1.):
        m = Image.new("L", (W * F, H * F)); Q = []
        for (x0, y0), (x1, y1) in zip(P, P[1:] + P[:1]):
            n = max(1, int(math.hypot(x1 - x0, y1 - y0) / 26)); Q += [((x0 + (x1 - x0) * i / n + R(-wackel, wackel) * .5) * F, (y0 + (y1 - y0) * i / n + R(-wackel, wackel) * .5) * F) for i in range(n)]
        ImageDraw.Draw(m).polygon(Q, 255); m = m.resize((W, H), Image.LANCZOS).filter(ImageFilter.GaussianBlur(.8)); m = np.asarray(m, float) / 255
        t = np.ones((H, W, 3)) * np.array(c, float); t *= (.80 + .40 * rauschen(W, H, 60))[..., None]; s.strich(t, st); deck = m * (.90 + .10 * rauschen(W, H, 8, 2))
        s.a = s.a * (1 - deck[..., None]) + t * deck[..., None]
        if rand is not None: s.linie(P + P[:1], rand, 5)
    def linie(s, P, c, b=5):
        m = Image.new("L", (W * F, H * F)); d = ImageDraw.Draw(m)
        for (x0, y0), (x1, y1) in zip(P, P[1:]):
            n = max(1, int(math.hypot(x1 - x0, y1 - y0) / 2))
            for i in range(n + 1): r = b * F * .5 * R(.7, 1.2); x = (x0 + (x1 - x0) * i / n + R(-1, 1)) * F; y = (y0 + (y1 - y0) * i / n + R(-1, 1)) * F; d.ellipse((x - r, y - r, x + r, y + r), fill=255)
        m = np.asarray(m.resize((W, H), Image.LANCZOS), float)[..., None] / 255 * .92; s.a = s.a * (1 - m) + np.array(c, float) * m
    def oval(s, x, y, rx, ry, c, **k): s.flaeche([(x + math.cos(t) * rx, y + math.sin(t) * ry) for t in [2 * math.pi * i / 40 for i in range(40)]], c, **k)
    def fertig(s, n):
        lein = 1 + .05 * np.sin(np.arange(W) * 2.1)[None, :] * np.sin(np.arange(H) * 2.1)[:, None]; a = s.a * lein[..., None] * (.93 + .1 * rauschen(W, H, 200, 2))[..., None]
        for x in (W * .335, W * .665): a[:, int(x):int(x) + 2] *= .72; a[:, int(x) + 2:int(x) + 4] *= 1.08                 # Nähte der Leinwandbahnen
        for i in range(30):                                                                                             # Farbspritzer
            x, y, r = rnd.randrange(W), rnd.randrange(H), R(1, 4); yy, xx = np.ogrid[:H, :W]; a[(xx - x) ** 2 + (yy - y) ** 2 < r * r] *= rnd.choice((.7, 1.25))
        Image.fromarray(np.clip(a, 0, 255).astype("uint8")).save(os.path.join(Z, f"prospekt{n}.jpg"), quality=88); print("Prospekt", n)
def huegel(y, h, p, n=40): return [(0, H)] + [(W * i / n, y - h * (.5 + .5 * math.sin(i / n * p + y)) - h * .3 * math.sin(i / n * p * 2.7)) for i in range(n + 1)] + [(W, H)]
def baum_kahl(b, x, y, l, a, t=0, c=(22, 20, 26)):
    x1, y1 = x + math.cos(a) * l, y - math.sin(a) * l; b.linie([(x, y), (x1, y1)], c, max(3, 17 - t * 5))
    if t < 3:
        for q in (-.55, .1, .6): baum_kahl(b, x1, y1, l * .62, a + q + R(-.15, .15), t + 1, c)
# 0 Moor bei Bandon
b = Bild((24, 26, 66), (70, 84, 120)); b.oval(300, 150, 92, 92, (236, 226, 176)); b.oval(270, 130, 20, 16, (206, 194, 140)); b.oval(330, 180, 26, 20, (206, 194, 140))
for i in range(70): x, y = R(0, W), R(0, 280); b.linie([(x - 5, y), (x + 5, y)], (236, 230, 190), 3); b.linie([(x, y - 5), (x, y + 5)], (236, 230, 190), 3)
b.flaeche(huegel(430, 80, 9), (38, 58, 62)); X = 900
b.flaeche([(X, 420), (X, 230), (X + 22, 230), (X + 22, 210), (X + 44, 210), (X + 44, 230), (X + 70, 230), (X + 76, 300), (X + 190, 316), (X + 196, 280), (X + 240, 262), (X + 250, 430)], (58, 60, 78), rand=(24, 22, 34)); b.flaeche([(X + 26, 300), (X + 26, 268), (X + 37, 254), (X + 48, 268), (X + 48, 300)], (244, 200, 80))
b.flaeche(huegel(520, 60, 13), (30, 62, 44)); baum_kahl(b, 1130, 560, 130, 1.65); baum_kahl(b, 110, 580, 150, 1.45)
for i in range(4): b.oval(R(300, 1000), R(545, 620), R(60, 120), R(9, 18), (92, 112, 134))
for x, y in ((520, 120), (610, 90), (700, 150)): b.linie([(x - 32, y - 12), (x - 14, y - 6), (x - 8, y + 4), (x, y - 4), (x + 8, y + 4), (x + 14, y - 6), (x + 32, y - 12)], (16, 14, 20), 7)
b.fertig(0)
# 1 Wagga Wagga
b = Bild((250, 190, 90), (246, 130, 70)); b.oval(1010, 160, 86, 86, (255, 232, 110)); [b.linie([(1010 + math.cos(a) * 104, 160 + math.sin(a) * 104), (1010 + math.cos(a) * 150, 160 + math.sin(a) * 150)], (255, 226, 96), 12) for a in [i * math.pi / 8 for i in range(16)]]
b.flaeche([(90, 430), (150, 300), (230, 280), (430, 284), (510, 310), (560, 430)], (186, 66, 38)); [b.linie([(130 + i * 60, 420), (170 + i * 50, 300)], (150, 46, 28), 6) for i in range(7)]
b.flaeche(huegel(450, 26, 8), (204, 98, 46)); b.flaeche(huegel(560, 22, 15), (178, 74, 36))
b.flaeche([(700, 470), (700, 370), (900, 370), (900, 470)], (150, 116, 74), rand=(70, 44, 26)); b.flaeche([(676, 376), (720, 316), (886, 316), (926, 376)], (110, 122, 128), rand=(60, 50, 50)); b.flaeche([(776, 470), (776, 404), (822, 404), (822, 470)], (66, 40, 26)); b.flaeche([(846, 436), (846, 404), (882, 404), (882, 436)], (250, 226, 130), rand=(70, 44, 26))
K = (126, 74, 42)                                                                                                  # das Känguru
b.oval(330, 500, 46, 64, K); b.oval(306, 420, 28, 34, K); b.oval(282, 392, 27, 19, K); b.linie([(302, 380), (306, 336)], K, 13); b.linie([(316, 384), (328, 342)], K, 13); b.linie([(366, 540), (420, 566), (478, 562)], K, 18); b.linie([(320, 556), (270, 574)], K, 18); b.linie([(300, 462), (268, 480)], K, 10); b.oval(320, 510, 22, 26, (196, 146, 96)); b.oval(318, 490, 13, 12, K); b.oval(275, 387, 4, 5, (10, 10, 10)); b.linie([(258, 400), (270, 406), (282, 402)], (60, 20, 20), 3)
for x in (60, 610, 1130, 1210): b.linie([(x, 580), (x, 510)], (70, 110, 60), 20); b.linie([(x, 552), (x + 24, 546), (x + 26, 522)], (70, 110, 60), 12)
b.fertig(1)
# 2 Himalaya
b = Bild((96, 160, 220), (220, 234, 246))
for x, y, w, c in ((200, 130, 330, (118, 132, 170)), (640, 60, 420, (134, 148, 186)), (1070, 150, 340, (112, 126, 164))):
    b.flaeche([(x - w, 520), (x - w * .4, y + 150), (x, y), (x + w * .45, y + 170), (x + w, 520)], c); b.flaeche([(x - w * .30, y + 116), (x, y), (x + w * .30, y + 118), (x + w * .16, y + 100), (x + w * .06, y + 150), (x - w * .06, y + 104), (x - w * .16, y + 146)], (246, 248, 252))
b.flaeche(huegel(470, 50, 7), (228, 236, 246)); b.flaeche([(860, 480), (860, 410), (1010, 410), (1010, 480)], (112, 70, 40), rand=(50, 30, 20)); b.flaeche([(836, 418), (934, 338), (1034, 418)], (250, 250, 253), rand=(120, 130, 160)); b.flaeche([(916, 480), (916, 430), (950, 430), (950, 480)], (250, 206, 90), rand=(50, 30, 20))
b.flaeche(huegel(570, 40, 11), (244, 247, 252))
for x, y, q in ((110, 560, 1.2), (250, 520, .8), (1180, 550, 1.1), (560, 500, .6)):
    b.linie([(x, y), (x, y - 20 * q)], (70, 44, 26), 12)
    for i in range(3): b.flaeche([(x - (54 - i * 13) * q, y - (18 + i * 34) * q), (x, y - (76 + i * 34) * q), (x + (54 - i * 13) * q, y - (18 + i * 34) * q)], (26, 84, 62), rand=(246, 248, 252))
for i in range(12): b.oval(180 + i * 48 + R(-6, 6), 616 - (i % 2) * 14, 13, 8, (150, 166, 200))                    # Riesenfußspuren
for i in range(150): x, y = R(0, W), R(0, H); r = R(2, 5); b.linie([(x, y), (x + 1, y)], (252, 252, 255), r * 1.6)
b.fertig(2)
# 3 Sternenhimmel mit Lockhart als Sonne
b = Bild((150, 60, 130), (250, 170, 120))
cx, cy = 640, 236
for i in range(36):
    a = 2 * math.pi * i / 36
    if i % 2 == 0: b.flaeche([(cx + math.cos(a) * 150, cy + math.sin(a) * 150), (cx + math.cos(a) * 900, cy + math.sin(a) * 900), (cx + math.cos(a + .17) * 900, cy + math.sin(a + .17) * 900), (cx + math.cos(a + .17) * 150, cy + math.sin(a + .17) * 150)], (255, 206, 96), st=.6)
b.oval(cx, cy, 190, 190, (255, 224, 110), rand=(196, 120, 20))
if len(sys.argv) > 1:
    k = Image.open(sys.argv[1]).convert("RGB"); s = min(k.size); k = k.crop((8, 72, 8 + s, 72 + s)).resize((330, 330), 3).filter(ImageFilter.MedianFilter(7)).filter(ImageFilter.ModeFilter(9)); q = np.asarray(k, float); weg = (np.abs(q - [29, 30, 34]).max(2) < 22)[..., None]; q = np.floor(q / 28) * 28 + 20; q[..., 0] *= 1.15; q[..., 1] *= 1.05; q = np.where(weg, [150, 200, 214], q)
    yy, xx = np.mgrid[:330, :330]; m = np.clip((162 - np.hypot(xx - 165, yy - 165)) / 5, 0, 1)[..., None]; y0, x0 = cy - 165, cx - 165; b.a[y0:y0 + 330, x0:x0 + 330] = b.a[y0:y0 + 330, x0:x0 + 330] * (1 - m) + np.clip(q * 1.0, 0, 255) * m
for x, y, q in ((180, 470, 1.3), (430, 560, 1.1), (860, 550, 1.2), (1110, 470, 1.4), (640, 620, 1.5), (90, 610, 1.2), (1230, 610, 1.1)):
    for dx, dy, r in ((-70, 14, 46), (-26, -14, 58), (30, -6, 62), (80, 18, 44), (0, 22, 60)): b.oval(x + dx * q, y + dy * q, r * q, r * q * .72, (255, 240, 244))
def stern(x, y, r, c): b.flaeche([(x + math.sin(i * math.pi / 5) * r * (1 if i % 2 == 0 else .42), y - math.cos(i * math.pi / 5) * r * (1 if i % 2 == 0 else .42)) for i in range(10)], c, wackel=2, rand=(200, 130, 30))
for x, y, r in ((130, 120, 34), (300, 220, 24), (1000, 100, 30), (1160, 240, 36), (240, 60, 18), (1060, 330, 20), (380, 90, 26), (900, 230, 18)): stern(x, y, r, (255, 236, 130))
b.fertig(3)
