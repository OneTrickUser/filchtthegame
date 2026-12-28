# Malt die acht Wandbilder für „Frühjahrsputz“: Hintergrund, Figuren (aus tools/dev/fresken.gd), Heiligenscheine, Spruchband, dann Putz, Risse und verblasste Farben.
# Aufruf: python tools/make_fresken.py <Ordner mit f*_g*.png> <Schrift.ttf> [nur,…]   → assets/bilder/fresko0..7.jpg
import sys, math, random, os
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter
O, F = sys.argv[1], sys.argv[2]; NUR = [int(x) for x in sys.argv[3].split(',')] if len(sys.argv) > 3 else range(8)
Z = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'assets', 'bilder'); W, H, S = 1152, 768, 2; M = 768 / 2.75; Y0 = 704
OCK, ROT, BLAU, GRUN, GOLD, CREME, BRAUN, NACHT = (214, 172, 98), (140, 52, 36), (62, 92, 128), (92, 112, 62), (222, 176, 62), (232, 214, 172), (86, 56, 34), (38, 50, 84)
px = lambda x: 576 + x * M
def flaeche(col): return Image.new('RGB', (W * S, H * S), col)
class D:                                    # Zeichnen in Bildpunkten bei doppelter Auflösung, mit leicht zittriger Hand
    def __init__(s, im): s.d = ImageDraw.Draw(im); s.r = random.Random(7)
    def z(s, p, a=1.2): return [((x + s.r.uniform(-a, a)) * S, (y + s.r.uniform(-a, a)) * S) for x, y in p]
    def poly(s, p, f, o=BRAUN, w=3):
        q = s.z(p); s.d.polygon(q, fill=f)
        if o: s.d.line(q + [q[0], q[1]], fill=o, width=int(w * S), joint='curve')
    def linie(s, p, f=BRAUN, w=3): s.d.line(s.z(p), fill=f, width=int(w * S), joint='curve')
    def kreis(s, x, y, r, f, o=BRAUN, w=3): s.poly([(x + r * math.cos(a / 20 * math.pi), y + r * math.sin(a / 20 * math.pi)) for a in range(40)], f, o, w)
def rauten(d, f1, f2, y1=0):                # gemusterter Goldgrund
    for i in range(-2, 34):
        for j in range(0, 24):
            x, y = i * 38 + (j % 2) * 19, j * 32
            d.d.polygon([((x + a) * S, (y + b) * S) for a, b in ((0, -9), (7, 0), (0, 9), (-7, 0))], fill=f2)
            d.d.ellipse([(x + 17) * S, (y - 2) * S, (x + 21) * S, (y + 2) * S], fill=f1)
def boden(d, f, y=640, welle=10, n=1.6): d.poly([(-20, H + 20), (-20, y)] + [(x, y + welle * math.sin(x / 1152 * math.pi * 2 * n)) for x in range(0, W + 20, 24)] + [(W + 20, y), (W + 20, H + 20)], f)
def gras(d, y=655, f=GRUN):
    for i in range(70):
        x = d.r.uniform(30, W - 30); yy = d.r.uniform(y, H - 40)
        for a in (-5, 0, 5): d.linie([(x, yy), (x + a, yy - 13)], tuple(int(c * .7) for c in f), 2)
    for i in range(22):
        x = d.r.uniform(40, W - 40); yy = d.r.uniform(y, H - 40); c = d.r.choice([ROT, CREME, GOLD]); d.kreis(x, yy, 5, c, BRAUN, 1.5)
def sonne(d, x, y, r, f, mond=False, laune=1):
    if not mond:
        for i in range(16):
            a = i * math.pi / 8; b = math.pi / 22; l = r * (1.75 if i % 2 else 1.45)
            d.poly([(x + r * 1.05 * math.cos(a - b * 2), y + r * 1.05 * math.sin(a - b * 2)), (x + l * math.cos(a), y + l * math.sin(a)), (x + r * 1.05 * math.cos(a + b * 2), y + r * 1.05 * math.sin(a + b * 2))], ROT if i % 2 else f, BRAUN, 2)
    d.kreis(x, y, r, f)
    for s in (-1, 1): d.kreis(x + s * r * .36, y - r * .12, r * .10, BRAUN, None); d.linie([(x + s * r * .55, y - r * .36), (x + s * r * .2, y - r * .34)], BRAUN, 3)
    d.linie([(x, y - r * .05), (x - r * .1, y + r * .2), (x + r * .06, y + r * .22)], BRAUN, 2.5)
    d.linie([(x + r * t, y + r * (.42 + laune * (.10 - .30 * t * t))) for t in (-.4, -.2, 0, .2, .4)], BRAUN, 3)
def turm(d, x, y, b, h, f, dach=BLAU, fahne=1):
    d.poly([(x - b, y), (x - b, y - h), (x + b, y - h), (x + b, y)], f)
    for j in range(int(h / 26)):
        d.linie([(x - b, y - j * 26), (x + b, y - j * 26)], tuple(int(c * .82) for c in f), 1.5)
        for i in range(3): xx = x - b + (i + .5 * (j % 2)) * b * .8; d.linie([(xx, y - j * 26), (xx, y - j * 26 - 26)], tuple(int(c * .82) for c in f), 1.5)
    if dach: d.poly([(x - b * 1.35, y - h), (x, y - h - b * 2.5), (x + b * 1.35, y - h)], dach)
    if dach and fahne: d.linie([(x, y - h - b * 2.5), (x, y - h - b * 2.5 - 34)]); d.poly([(x, y - h - b * 2.5 - 34), (x + 34, y - h - b * 2.5 - 24), (x, y - h - b * 2.5 - 14)], ROT, BRAUN, 2)
    for j in range(1, int(h / 80) + 1): d.poly([(x - 7, y - j * 74), (x - 7, y - j * 74 - 22), (x, y - j * 74 - 32), (x + 7, y - j * 74 - 22), (x + 7, y - j * 74)], BRAUN, None)
def schloss(d, x, y, k=1., f=(188, 164, 124), neig=0):
    for dx, b, h, c in ((-250, 34, 190, BLAU), (-150, 44, 270, ROT), (0, 60, 330, BLAU), (150, 44, 250, ROT), (255, 32, 180, BLAU)): turm(d, x + dx * k, y, b * k, h * k, f, c)
    d.poly([(x - 260 * k, y), (x - 260 * k, y - 110 * k)] + [(x - 260 * k + i * 26 * k, y - (110 if (i // 2) % 2 else 132) * k) for i in range(21)] + [(x + 260 * k, y - 110 * k), (x + 260 * k, y)], f)
    d.poly([(x - 34 * k, y), (x - 34 * k, y - 56 * k), (x, y - 88 * k), (x + 34 * k, y - 56 * k), (x + 34 * k, y)], BRAUN, None)
def bogen(d, x, b, y1, y2, f=(188, 164, 124)):
    for s in (-1, 1): d.poly([(x + s * b, y2), (x + s * b, y1 + b * .7), (x + s * (b + 26), y1 + b * .7), (x + s * (b + 26), y2)], f); d.poly([(x + s * (b - 8), y1 + b * .7), (x + s * (b + 34), y1 + b * .7), (x + s * (b + 34), y1 + b * .7 - 16), (x + s * (b - 8), y1 + b * .7 - 16)], GOLD)
    n = 13; p = [(x + (b + 26) * math.cos(math.pi * i / n), y1 + b * .7 - (b * .72 + 26) * math.sin(math.pi * i / n)) for i in range(n + 1)]; q = [(x + b * math.cos(math.pi * i / n), y1 + b * .7 - b * .72 * math.sin(math.pi * i / n)) for i in range(n + 1)]
    for i in range(n): d.poly([p[i], p[i + 1], q[i + 1], q[i]], (f, ROT)[i % 2], BRAUN, 2)
def fliesen(d, y=640, a=CREME, b=ROT):
    d.poly([(-10, H + 10), (-10, y), (W + 10, y), (W + 10, H + 10)], a)
    for r in range(4):
        for i in range(-14, 15):
            if (i + r) % 2 == 0:
                y1, y2 = y + r * r * 9 + r * 14, y + (r + 1) ** 2 * 9 + (r + 1) * 14; k1, k2 = 62 + r * 12, 62 + (r + 1) * 12
                d.poly([(576 + i * k1, y1), (576 + (i + 1) * k1, y1), (576 + (i + 1) * k2, y2), (576 + i * k2, y2)], b, None)
def schein(d, x, y, r, art='gold'):
    if art == 'mopp':
        for i in range(34): a = i * math.pi / 17; l = r * (1.32 if i % 2 else 1.14); d.linie([(x + r * .5 * math.cos(a), y + r * .5 * math.sin(a)), (x + r * math.cos(a + .06), y + r * math.sin(a + .06)), (x + l * math.cos(a), y + l * math.sin(a))], CREME, 6)
        d.kreis(x, y, r * .98, CREME, BRAUN, 2); return
    d.kreis(x, y, r, GOLD, ROT, 5); d.kreis(x, y, r * .82, GOLD, BRAUN, 2)
    for i in range(20): a = i * math.pi / 10; d.kreis(x + r * .91 * math.cos(a), y + r * .91 * math.sin(a), 3, ROT, None)
def welle(d, x, y, r, s=1, f=BLAU):
    p = [(x + s * r * (1 - t / 26) * math.cos(t * .34 - 1.4), y + r * (1 - t / 26) * math.sin(t * .34 - 1.4)) for t in range(24)]
    d.linie(p, CREME, r * .20); d.linie(p, tuple(int(c * .75) for c in f), r * .07)
KOPF = {'gryf': 1.76, 'huff': 1.45, 'rav': 1.63, 'sly': 1.56, 'humb': 1.60}
def kopf(d, wer, x, gr=1., hoch=0., r=62, art='gold'): schein(d, px(x), Y0 - (KOPF[wer] * gr + hoch) * M, r * gr, art)
def b0(d):
    rauten(d, ROT, (200, 156, 80)); sonne(d, 960, 150, 52, GOLD); boden(d, (136, 148, 88), 520, 60, .5); boden(d, (120, 134, 74), 630, 10)
    for x, y in ((250, 545), (330, 565), (890, 560)):                                       # Schafe
        for a in range(6): d.kreis(x + 9 * math.cos(a), y + 6 * math.sin(a), 11, CREME, BRAUN, 1.5)
        d.kreis(x + 22, y - 4, 7, BRAUN, None); d.linie([(x - 8, y + 12), (x - 8, y + 24)]); d.linie([(x + 9, y + 12), (x + 9, y + 24)])
    gras(d); [kopf(d, *a) for a in (('gryf', -1.25), ('huff', -.42), ('rav', .42), ('sly', 1.28))]
def b1(d):
    rauten(d, ROT, (200, 156, 80)); boden(d, (136, 148, 88), 600, 20, .5); schloss(d, 576, 610, 1.05); boden(d, (138, 106, 66), 640, 8)
    for i in range(46): x, y = d.r.uniform(40, W - 40), d.r.uniform(655, 745); d.kreis(x, y, d.r.uniform(4, 15), (92, 62, 38), None)
    for i in range(34): x, y = d.r.uniform(330, 830), d.r.uniform(330, 600); d.kreis(x, y, d.r.uniform(3, 11), (104, 74, 46), None)
    [kopf(d, *a) for a in (('gryf', -1.35), ('rav', -.55), ('huff', .45), ('sly', 1.35))]
def b2(d):
    d.d.rectangle([0, 0, W * S, H * S], fill=(120, 132, 140)); rauten(d, CREME, (104, 116, 128)); bogen(d, 576, 250, 60, 650); fliesen(d)
    x0 = px(.12)
    for i in range(9): a = (i - 4) * .16; d.poly([(x0, 60), (x0 + 660 * math.sin(a - .035), 60 + 620 * math.cos(a)), (x0 + 660 * math.sin(a + .035), 60 + 620 * math.cos(a))], (238, 214, 140), None)
    kopf(d, 'humb', .12, 1.08, 0, 66, 'mopp'); [kopf(d, *a, 1., 0., 54) for a in (('gryf', -1.45), ('huff', -.72), ('rav', .92), ('sly', 1.55))]
def b3(d):
    d.d.rectangle([0, 0, W * S, H * S], fill=(112, 128, 104)); rauten(d, CREME, (98, 114, 92)); fliesen(d, 640, CREME, (104, 128, 92))
    p = [(576 + 470 * math.sin(t * .115), 560 - t * 4.5 - 20 * math.cos(t * .3)) for t in range(0, 86)]                                 # die Schlange im Rohr
    d.linie(p, BRAUN, 86); d.linie(p, (74, 118, 58), 78)
    for i, (x, y) in enumerate(p):
        if i % 3 == 0: d.kreis(x, y, 13, (142, 166, 74), None)
    x, y = p[-1]; d.poly([(x - 66, y - 20), (x - 20, y - 52), (x + 46, y - 40), (x + 66, y + 4), (x + 20, y + 42), (x - 46, y + 34)], (74, 118, 58)); [d.kreis(x + s * 24, y - 16, 12, GOLD) or d.linie([(x + s * 24, y - 24), (x + s * 24, y - 8)], BRAUN, 5) for s in (-1, 1)]; d.linie([(x, y + 38), (x, y + 72), (x - 12, y + 88)], ROT, 5); d.linie([(x, y + 72), (x + 12, y + 88)], ROT, 5)
    kopf(d, 'sly', -.95, 1.05); kopf(d, 'humb', 1.15, 1.05, 0, 62, 'mopp')
def b4(d):
    d.d.rectangle([0, 0, W * S, H * S], fill=NACHT); rauten(d, CREME, (56, 68, 104)); bogen(d, 260, 170, 90, 650); bogen(d, 892, 170, 90, 650); fliesen(d, 640, CREME, BLAU)
    for i in range(26): a = i * .7; x, y = px(.1) + (120 + i * 12) * math.cos(a), 300 + (70 + i * 7) * math.sin(a); d.poly([(x - 9, y - 7), (x + 10, y - 9), (x + 8, y + 8), (x - 10, y + 6)], d.r.choice([CREME, GOLD, ROT]), BRAUN, 1.5)
    kopf(d, 'gryf', -1.35, .95); kopf(d, 'humb', .95, 1.05, 0, 62, 'mopp'); kopf(d, 'huff', 1.62, .95, 0, 54)
def b5(d):
    d.d.rectangle([0, 0, 576 * S, H * S], fill=(168, 74, 52)); d.d.rectangle([576 * S, 0, W * S, H * S], fill=(78, 108, 74)); rauten(d, CREME, (150, 92, 58))
    p = [(576, 0), (540, 110), (600, 170), (556, 300), (606, 380), (562, 520), (590, 650)]; d.linie(p, BRAUN, 30); d.linie(p, GOLD, 18); fliesen(d)
    kopf(d, 'gryf', -1.2, 1.05); kopf(d, 'sly', 1.2, 1.08); kopf(d, 'humb', 0., .98, 0, 66, 'mopp')
def b6(d):
    d.d.rectangle([0, 0, W * S, H * S], fill=NACHT)
    for i in range(60): d.kreis(d.r.uniform(30, W - 30), d.r.uniform(30, 420), d.r.uniform(1.5, 4), CREME, None)
    sonne(d, 190, 150, 66, CREME, True, -1); schloss(d, 860, 560, .85, (120, 116, 122))
    for r in range(4):
        y = 520 + r * 62; boden(d, tuple(int(c * (1.1 - r * .13)) for c in BLAU), y, 26, 2.2 + r * .3)
        for i in range(9 - r): welle(d, 60 + i * (130 + r * 14) + r * 40, y + 4, 40 + r * 5, 1 if r % 2 else -1)
    kopf(d, 'humb', 0., 1.22, 0, 92, 'mopp')
def b7(d):
    rauten(d, ROT, (200, 156, 80)); bogen(d, 576, 470, 34, 660); fliesen(d)
    for x, c, h in ((-1.45, ROT, 1.62), (-.75, GOLD, 1.42), (0., BRAUN, 1.72), (.75, BLAU, 1.5), (1.45, GRUN, 1.5)):
        X = px(x); d.poly([(X - 62, 660), (X - 62, Y0 - h * M + 34), (X, Y0 - h * M - 16), (X + 62, Y0 - h * M + 34), (X + 62, 660)], c); d.poly([(X - 44, 660), (X - 44, Y0 - h * M + 48), (X, Y0 - h * M + 8), (X + 44, Y0 - h * M + 48), (X + 44, 660)], tuple(int(v * .8) for v in c), None)
    for w, x, h in (('g', -1.45, 1.40), ('h', -.75, 1.22), ('r', .75, 1.27), ('s', 1.45, 1.27)): schein(d, px(x), Y0 - h * M, 50)
    schein(d, px(0), Y0 - 1.52 * M, 62, 'mopp')
def tisch(d):                               # vor den Figuren: Tafel mit fünf Kelchen
    y = 560; d.poly([(70, y + 28), (92, y), (1060, y), (1082, y + 28)], CREME); d.poly([(70, y + 28)] + [(70 + i * 1012 / 24, y + 28 + (118 if i % 2 else 132)) for i in range(25)] + [(1082, y + 28)], (222, 204, 166))
    for i in range(1, 24): d.linie([(70 + i * 1012 / 24, y + 34), (70 + i * 1012 / 24, y + 140)], (188, 166, 126), 2)
    for i in range(12): x = 112 + i * 84; d.poly([(x, y + 66), (x + 14, y + 84), (x, y + 102), (x - 14, y + 84)], ROT, None)
    for i, x in enumerate((-1.45, -.75, 0, .75, 1.45)):
        X = px(x) + 46; k = 1.25 if i == 2 else 1.; d.poly([(X - 15 * k, y - 36 * k), (X + 15 * k, y - 36 * k), (X + 9 * k, y - 14 * k), (X + 3, y - 10 * k), (X + 3, y + 2), (X + 12 * k, y + 8), (X - 12 * k, y + 8), (X - 3, y + 2), (X - 3, y - 10 * k), (X - 9 * k, y - 14 * k)], GOLD, BRAUN, 2)
        d.poly([(X - 100, y + 10), (X - 84, y + 2), (X - 52, y + 2), (X - 36, y + 10), (X - 52, y + 17), (X - 84, y + 17)], (190, 190, 180), BRAUN, 2)
    d.kreis(px(.36), y - 4, 13, ROT, BRAUN, 2); d.kreis(px(-.36), y - 4, 12, GOLD, BRAUN, 2)
TEXT = ['ANNO 993 · Man könnte hier ein Schloss hinstellen', 'Eine Woche später · Wer macht das eigentlich weg?', 'Hankerton Humble · Er brachte seinen eigenen Mopp mit', 'Slytherin spricht: Da ist nichts im Rohr', 'Peeves zieht ein · Miete zahlt er nicht', 'Der große Streit · Einer wischte weiter', 'Die Nacht, als der See ins Schloss kam', 'Die fünf Gründer von Hogwarts']
TEXT_EN = ['ANNO 993 · One could put a castle here', 'One week later · Who is supposed to clean this up?', 'Hankerton Humble · He brought his own mop', 'Slytherin speaks: There is nothing in the pipe', 'Peeves moves in · He pays no rent', 'The great quarrel · One man went on mopping', 'The night the lake came into the castle', 'The five founders of Hogwarts']
EN = os.environ.get('SPRACHE') == 'en'; TEXT = TEXT_EN if EN else TEXT; END = '_en' if EN else ''
def band(im, t):
    d = D(im); f = ImageFont.truetype(F, 29 * S); w = d.d.textlength(t, font=f) / S; a, b = 576 - w / 2 - 34, 576 + w / 2 + 34; y = 44
    for s, x in ((-1, a), (1, b)): d.poly([(x, y + 12), (x + s * 44, y + 12), (x + s * 26, y + 36), (x + s * 44, y + 60), (x, y + 60)], (200, 172, 120))
    d.poly([(a, y), (b, y), (b, y + 50), (a, y + 50)], CREME); d.d.text((576 * S, (y + 25) * S), t, font=f, fill=(96, 26, 18), anchor='mm')
def rahmen(im):
    d = D(im); g = 26
    for r, c in (((0, 0, W, g), ROT), ((0, H - g, W, H), ROT), ((0, 0, g, H), ROT), ((W - g, 0, W, H), ROT)): d.d.rectangle([v * S for v in r], fill=c)
    for i in range(48):
        for y in (13, H - 13): x = 13 + i * (W - 26) / 47; d.kreis(x, y, 6, GOLD if i % 2 else CREME, None)
    for i in range(1, 31):
        for x in (13, W - 13): d.kreis(x, 13 + i * (H - 26) / 31, 6, GOLD if i % 2 else CREME, None)
    d.d.rectangle([g * S, g * S, (W - g) * S, (H - g) * S], outline=BRAUN, width=4 * S)
def rauschen(n, seed, stufen=5):
    r = np.random.default_rng(seed); a = np.zeros((H, W), np.float32)
    for i in range(stufen):
        k = n * 2 ** i; b = Image.fromarray((r.random((max(2, H * k // W), k)) * 255).astype(np.uint8)).resize((W, H), Image.BICUBIC); a += np.asarray(b, np.float32) / 255 / 2 ** i
    return (a - a.min()) / (a.max() - a.min())
def risse(seed, n=150):                     # Craquelé: Zellgrenzen
    r = np.random.default_rng(seed); p = r.random((n, 2)) * (H, W); yy, xx = np.mgrid[0:H, 0:W].astype(np.float32); v = rauschen(9, seed + 1); yy = yy + v * 60; xx = xx + rauschen(9, seed + 2) * 60
    a = np.full((H, W), 1e9, np.float32); b = a.copy()
    for q in p: e = (yy - q[0]) ** 2 + (xx - q[1]) ** 2; neu = e < a; b = np.where(neu, a, np.minimum(b, e)); a = np.where(neu, e, a)
    return np.clip(1 - (np.sqrt(b) - np.sqrt(a)) / 1.6, 0, 1)
AUGEN = {}
for z in open(O + '/log'):
    if z.startswith('AUGE'): t = z.split(); AUGEN.setdefault(int(t[1]), []).append((t[2], float(t[3]), [float(v) * .72 for v in t[4:]]))
def gesicht(d, wer, e):                     # Mandelaugen, Brauen, Nase, Mund wie auf alten Tafeln
    lx, ly, rx, ry = e; mx, my = (lx + rx) / 2, (ly + ry) / 2; ab = abs(lx - rx); u = 17. if wer != 'f_humble' else 18.; dk = (52, 30, 20); vorn = ab > u * .55; dr = (mx > 0) * 1
    ri = 1 if (lx > rx) else -1
    for x, y in ((lx, ly), (rx, ry)):
        if not vorn and x != (max if SEITE[wer, e[0]] > 0 else min)(lx, rx) and ab > 3: continue
        b = 7.2 if vorn else 6.; d.d.polygon([((x + a) * S, (y + c) * S) for a, c in ((-b, .5), (-b * .4, -4.2), (b * .4, -4.2), (b, .5), (b * .4, 3.6), (-b * .4, 3.6))], fill=(238, 226, 200)); d.d.line([((x + a) * S, (y + c) * S) for a, c in ((-b - 1, .5), (-b * .4, -4.4), (b * .4, -4.4), (b + 1, .5))], fill=dk, width=4)
        d.d.line([((x + a) * S, (y + c) * S) for a, c in ((-b, .8), (0, 4), (b, .8))], fill=dk, width=2); bl = SEITE[wer, e[0]] * 2.2; d.d.ellipse([(x + bl - 2.9) * S, (y - 3.4) * S, (x + bl + 2.9) * S, (y + 2.8) * S], fill=dk)
        d.d.line([((x + a) * S, (y + c) * S) for a, c in ((-b - 1, -8), (0, -11), (b + 1, -8))], fill=dk, width=5)
    s = SEITE[wer, e[0]]; nx = mx + s * u * .42; d.d.line([((mx + s * 2) * S, (my + 1) * S), ((nx + s * 1.5) * S, (my + 13) * S), ((nx - 4 if s >= 0 else nx + 4) * S, (my + 15) * S)], fill=dk, width=4, joint='curve')
    if wer != 'f_gryf': xx = mx + s * u * .34; d.d.line([((xx + a) * S, (my + c) * S) for a, c in ((-7, 22), (-3, 23.5), (3, 23.5), (7, 21.5))], fill=(134, 44, 34), width=5)
SEITE = {}
def malen(i):
    bg = flaeche(OCK); [b0, b1, b2, b3, b4, b5, b6, b7][i](D(bg)); bild = bg.resize((W, H), Image.LANCZOS)
    a = np.asarray(Image.open(f'{O}/f{i}_g0.png').convert('RGB'), np.float32); b = np.asarray(Image.open(f'{O}/f{i}_g1.png').convert('RGB'), np.float32)
    al = 1 - np.clip(np.abs(a - b).max(2) / 153, 0, 1); fig = np.minimum(a, b) / np.maximum(al, .05)[..., None]; m = Image.fromarray((al * 255).astype(np.uint8))
    fi = Image.fromarray(np.clip(fig, 0, 255).astype(np.uint8)).filter(ImageFilter.ModeFilter(5)).filter(ImageFilter.MedianFilter(3))
    f = np.asarray(fi, np.float32) / 255; hell = f.max(2, keepdims=True); st = np.clip(np.round(hell * 6) / 6 * .75 + hell * .25, .08, 1); f = f / np.maximum(hell, .02) * st     # wenige Tonstufen wie mit dem Pinsel
    f = (f ** .82) * .86 + np.array([.10, .075, .045])
    kante = np.asarray(m.filter(ImageFilter.MaxFilter(7)), np.float32) / 255 - al; innen = np.asarray(fi.convert('L').filter(ImageFilter.GaussianBlur(1.2)), np.float32); gy, gx = np.gradient(innen); innen = np.clip((np.hypot(gx, gy) - 7) / 16, 0, 1) * al
    g = np.asarray(bild, np.float32) / 255; g = g * (1 - al[..., None]) + f * al[..., None]; br = np.array(BRAUN) / 255 * .75
    for k, st in ((np.clip(kante, 0, 1), .92), (innen, .55)): g = g * (1 - k[..., None] * st) + br * k[..., None] * st
    im = Image.fromarray((np.clip(g, 0, 1) * 255).astype(np.uint8)).resize((W * S, H * S), Image.LANCZOS)
    schutz = np.zeros((H, W), np.float32); yy, xx = np.mgrid[0:H, 0:W]
    for wer, gier, e in AUGEN.get(i, []):
        SEITE[wer, e[0]] = max(-1, min(1, gier / 45)); gesicht(D(im), wer, e); schutz = np.maximum(schutz, np.clip(1.6 - np.hypot(xx - (e[0] + e[2]) / 2, yy - e[1] - 8) / 38, 0, 1))
    if i == 7: tisch(D(im))
    rahmen(im); band(im, TEXT[i]); g = np.asarray(im.resize((W, H), Image.LANCZOS), np.float32) / 255
    putz = np.array([.86, .79, .66]); n = rauschen(5, i * 10 + 1); fein = rauschen(90, i * 10 + 2, 3); g = g * (.86 + .26 * fein[..., None]); schutz[40:98, 60:1092] = .8; v = np.clip((n - .72) * 5, 0, .5) * (fein > .42) * (1 - schutz); g = g * (1 - v[..., None]) + putz * v[..., None]
    ab = np.clip((rauschen(14, i * 10 + 3) - .80) * 14, 0, 1); ab *= 1 - schutz; g = g * (1 - ab[..., None]) + putz * (.8 + .25 * fein[..., None]) * ab[..., None]            # abgeplatzte Stellen
    r = risse(i * 10 + 4); g = g * (1 - .42 * r[..., None]); gr = g.mean(2, keepdims=True); g = gr + (g - gr) * .88; g = g * np.array([1.03, 1., .93])
    Image.fromarray((np.clip(g, 0, 1) * 255).astype(np.uint8)).save(f'{Z}/fresko{i}{END}.jpg', quality=84); print('Bild', i, os.path.getsize(f'{Z}/fresko{i}{END}.jpg') // 1024, 'KB')
for i in NUR: malen(i)
