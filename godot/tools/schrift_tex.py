# Schrift an der Wand (Jahr 2): mit dem Finger geschmiert, mit Laufnasen → assets/bilder/schrift.png
import os, random, numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter
random.seed(5); np.random.seed(5); H = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
W_, H_ = 2048, 1024; m = Image.new("L", (W_, H_), 0); d = ImageDraw.Draw(m); f = ImageFont.truetype(H + "/fonts/Caveat-Bold.woff", 250); lauf = []
EN = os.environ.get("SPRACHE") == "en"
for y, z in (((40, "THE CHAMBER IS"), (300, "OPEN! Beware,"), (560, "enemies of the Heir!")) if EN else ((40, "DIE KAMMER IST"), (300, "OFFEN! Zittert,"), (560, "Feinde des Erben!"))):
    x = (W_ - d.textlength(z, f)) / 2 + random.uniform(-40, 40)
    for c in z:
        b = Image.new("L", (420, 420), 0); ImageDraw.Draw(b).text((90, 40), c, 255, f, stroke_width=5, stroke_fill=255); b = b.rotate(random.uniform(-7, 7), Image.BICUBIC)
        m.paste(255, (int(x) - 90, int(y + random.uniform(-14, 14)) - 40), b); w = d.textlength(c, f)
        if c.strip() and random.random() < .75: lauf.append((x + w * random.uniform(.25, .75), y + 210))
        x += w
a = np.asarray(m)
for x, y in lauf:       # Laufnasen, beginnen am unteren Rand eines Strichs
    x = int(min(W_ - 8, max(8, x))); sp = np.nonzero(a[max(0, int(y) - 170):int(y) + 50, x] > 128)[0]
    if len(sp) == 0: continue
    y0 = max(0, int(y) - 170) + sp[-1]; L = random.randint(50, 270); r = random.uniform(4, 9)
    for k in range(L): rr = r * (1 - .45 * k / L); d.ellipse((x + 2.5 * np.sin(k / 23) - rr, y0 + k - rr, x + 2.5 * np.sin(k / 23) + rr, y0 + k + rr), 255)
    d.ellipse((x - r * 1.1, y0 + L - r, x + r * 1.1, y0 + L + r * 1.6), 255)
g = np.asarray(m.filter(ImageFilter.GaussianBlur(3)), float) / 255
def rausch(n): return np.asarray(Image.fromarray((np.random.rand(H_ // n + 1, W_ // n + 1) * 255).astype("uint8")).resize((W_, H_), Image.BICUBIC), float) / 255
no = rausch(4) * .5 + rausch(22) * .5; al = np.clip((g - .36 - (no - .5) * .55) * 7, 0, 1) * np.clip(.78 + rausch(9) * .5, 0, 1)
dick = np.asarray(m.filter(ImageFilter.GaussianBlur(9)), float) / 255; k = .55 + .5 * rausch(60) - .25 * dick
o = np.dstack([k * 150, k * 14, k * 12, al * 255]).clip(0, 255).astype("uint8"); Image.fromarray(o).save(H + "/assets/bilder/schrift%s.png" % ("_en" if EN else "")); print("ok", al.mean())
