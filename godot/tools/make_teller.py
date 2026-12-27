# Zierteller mit Kätzchen (selbst gemalt, PIL) → assets/env/teller.png: 8 Kätzchen, oben ruhig, unten miauend. 4×4 Felder à 256.
import math, random, os
from PIL import Image, ImageDraw, ImageFilter
import numpy as np
S = 768; OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "env", "teller.png")
FELL = [((214, 138, 66), (168, 92, 34)), ((236, 230, 220), (206, 196, 184)), ((92, 84, 82), (52, 46, 46)), ((190, 172, 148), (128, 108, 84)), ((232, 206, 164), (196, 152, 98)), ((150, 156, 168), (104, 110, 124)), ((120, 82, 54), (72, 46, 30)), ((224, 224, 226), (120, 116, 116))]
GRUND = [(240, 206, 216), (214, 226, 240), (242, 230, 200), (222, 238, 214), (236, 210, 232), (246, 222, 206), (208, 232, 232), (244, 214, 214)]
AUGE = [(90, 150, 80), (90, 150, 210), (220, 170, 60), (110, 160, 90), (100, 160, 200), (210, 150, 60), (150, 180, 80), (110, 170, 200)]
def misch(a, b, f): return tuple(int(x + (y - x) * f) for x, y in zip(a, b))
def fell(d, rng, cx, cy, rx, ry, hell, dunkel, n, lang, streif=False):
    d.ellipse([cx - rx, cy - ry, cx + rx, cy + ry], fill=misch(hell, dunkel, .35))
    for _ in range(n):
        a = rng.uniform(0, 2 * math.pi); r = math.sqrt(rng.random()); x = cx + rx * r * math.cos(a); y = cy + ry * r * math.sin(a)
        w = math.atan2(y - cy, x - cx) + rng.uniform(-.35, .35); l = lang * rng.uniform(.6, 1.2)
        licht = .5 - .5 * ((x - cx) / rx * -.5 + (y - cy) / ry * -.8) ; f = min(1, max(0, licht * .8 + rng.uniform(-.18, .18)))
        if streif and math.sin((x - cx) / rx * 9 + abs(y - cy) / ry * 4) > .55 and y < cy + ry * .2: f = min(1, f + .55)
        d.line([x, y, x + math.cos(w) * l, y + math.sin(w) * l], fill=misch(misch(hell, (255, 255, 255), .25), dunkel, f), width=3)
def bild(i, miau):
    rng = random.Random(100 + i); h, k = FELL[i]; im = Image.new("RGB", (S, S), GRUND[i]); d = ImageDraw.Draw(im)
    for _ in range(900):       # Pinselgrund
        x, y = rng.uniform(0, S), rng.uniform(0, S); c = misch(GRUND[i], (255, 255, 255) if rng.random() < .6 else (190, 150, 160), rng.uniform(.05, .35)); d.ellipse([x - 40, y - 14, x + 40, y + 14], fill=c)
    im = im.filter(ImageFilter.GaussianBlur(9)); d = ImageDraw.Draw(im); m = S / 2
    for _ in range(26):        # Rosenranken am Rand
        a = rng.uniform(0, 2 * math.pi); r = S * .43; x = m + r * math.cos(a); y = m + r * math.sin(a)
        for q in range(4): b = rng.uniform(0, 6.3); d.ellipse([x + 26 * math.cos(b) - 12, y + 26 * math.sin(b) - 8, x + 26 * math.cos(b) + 12, y + 26 * math.sin(b) + 8], fill=(110, 146, 92))
        for q, c in ((20, (206, 96, 122)), (14, (230, 140, 160)), (7, (250, 196, 206))): d.ellipse([x - q, y - q, x + q, y + q], fill=c)
    st = i in (0, 3, 6); fell(d, rng, m, m + 210, 150, 170, h, k, 2600, 26, st)
    for s in (-1, 1):          # Pfoten, Ohren
        fell(d, rng, m + s * 62, m + 268, 40, 34, misch(h, (255, 255, 255), .4), k, 300, 14)
        d.polygon([(m + s * 60, m - 150), (m + s * 178, m - 60), (m + s * 172, m - 236)], fill=misch(h, k, .5)); d.polygon([(m + s * 88, m - 140), (m + s * 158, m - 82), (m + s * 156, m - 200)], fill=(226, 158, 160))
        for _ in range(90): x = m + s * rng.uniform(84, 176); y = m - rng.uniform(80, 214) ; d.line([x, y, x + s * rng.uniform(-6, 6), y - 18], fill=misch(h, k, rng.random() * .7), width=2) if abs(x - m - s * 125) + (y - m + 90) * .1 < 40 and y > m - 200 + abs(x - m - s * 165) * .6 else None
    fell(d, rng, m, m - 10, 190, 160, h, k, 5200, 24, st); hell = misch(h, (255, 255, 255), .55)
    for s in (-1, 1): fell(d, rng, m + s * 38, m + 66, 52, 40, hell, h, 420, 12)
    if i == 7: fell(d, rng, m + 88, m - 40, 78, 74, (96, 90, 90), (40, 36, 36), 700, 18)
    for s in (-1, 1):
        x, y = m + s * 84, m - 16; b = 26 if miau else 48
        if miau: d.arc([x - 48, y - 26, x + 48, y + 40], 200, 340, fill=(40, 26, 24), width=9)
        else:
            d.ellipse([x - 50, y - 50, x + 50, y + 50], fill=(40, 26, 24)); d.ellipse([x - 44, y - 44, x + 44, y + 44], fill=AUGE[i]); d.ellipse([x - 30, y - 6, x + 30, y + 42], fill=misch(AUGE[i], (255, 255, 220), .4)); d.ellipse([x - 25, y - 36, x + 25, y + 34], fill=(16, 12, 14)); d.ellipse([x - 24, y - 34, x - 2, y - 12], fill=(255, 255, 255)); d.ellipse([x + 6, y + 10, x + 16, y + 20], fill=(230, 230, 240))
    d.polygon([(m - 18, m + 34), (m + 18, m + 34), (m, m + 54)], fill=(222, 130, 140))
    if miau: d.ellipse([m - 34, m + 62, m + 34, m + 132], fill=(110, 40, 44)); d.ellipse([m - 24, m + 98, m + 24, m + 130], fill=(226, 130, 138)); [d.polygon([(m + s * 22 - 6, m + 70), (m + s * 22 + 6, m + 70), (m + s * 22, m + 86)], fill=(250, 246, 236)) for s in (-1, 1)]
    else: [d.arc([m - 40 + (0 if s < 0 else 40), m + 42, m + (0 if s < 0 else 40), m + 86], 0 if s < 0 else 0, 180, fill=(70, 40, 40), width=5) for s in (-1, 1)]; d.line([m, m + 50, m, m + 66], fill=(70, 40, 40), width=5)
    for s in (-1, 1):
        for q in range(4): d.line([m + s * 60, m + 60 + q * 9, m + s * 236, m + 30 + q * 26], fill=(250, 248, 244), width=3)
    f = [(214, 80, 120), (90, 130, 200), (220, 170, 60), (120, 170, 90)][i % 4]      # Schleife
    for s in (-1, 1): d.polygon([(m, m + 158), (m + s * 84, m + 118), (m + s * 84, m + 198)], fill=f); d.line([m, m + 158, m + s * 70, m + 158], fill=misch(f, (0, 0, 0), .3), width=5)
    d.ellipse([m - 20, m + 138, m + 20, m + 178], fill=misch(f, (255, 255, 255), .2))
    im = im.filter(ImageFilter.GaussianBlur(1.2)); a = Image.new("L", (S, S), 0); ImageDraw.Draw(a).ellipse([6, 6, S - 6, S - 6], fill=255); im.putalpha(a); return im.resize((256, 256), Image.LANCZOS)
at = Image.new("RGBA", (1024, 1024))
for i in range(8):
    for j in (0, 1): at.paste(bild(i, j), ((i % 4) * 256, (i // 4) * 256 + j * 512))
at.save(OUT)
