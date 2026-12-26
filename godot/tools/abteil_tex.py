# Zwei gemalte Landschaften für das Zugabteil (Schloss am See, Viadukt mit Zug) → assets/bilder/abteil_0/1.jpg
import os, math, random
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "bilder")
W, H = 768, 640
rs = np.random.RandomState(5); random.seed(5)
def rausch(s, w=W, h=H):
    a = rs.rand(max(2, h // s + 2), max(2, w // s + 2)); return np.asarray(Image.fromarray((a * 255).astype(np.uint8)).resize((w, h), Image.BICUBIC)).astype(float) / 255
def himmel(o, u):
    t = np.linspace(0, 1, H)[:, None, None]; a = np.array(o)[None, None] * (1 - t) + np.array(u)[None, None] * t; a = np.repeat(a, W, 1)
    wo = np.clip((rausch(160) * 0.6 + rausch(48) * 0.4 - 0.5) * 3.2, 0, 1)[..., None]; return Image.fromarray(np.clip(a * (1 - 0.5 * wo) + np.array((238, 214, 178)) * 0.5 * wo, 0, 255).astype(np.uint8))
def berg(d, y, amp, f, col, ph):
    d.polygon([(0, H)] + [(x, y - amp * (0.5 + 0.5 * math.sin(x * f + ph)) - amp * 0.35 * math.sin(x * f * 2.7 + ph * 2) - random.uniform(0, 3)) for x in range(0, W + 8, 8)] + [(W, H)], fill=col)
def tanne(d, x, y, h, c):
    for k in range(5): w = h * 0.3 * (1 - k / 5.5); yy = y - h * k / 5.6; d.polygon([(x - w, yy), (x + w, yy), (x, yy - h * 0.36)], fill=tuple(int(q * (0.85 + 0.07 * k)) for q in c))
def fertig(im, nr):
    a = np.asarray(im.filter(ImageFilter.GaussianBlur(1.0))).astype(float); g = np.zeros_like(a)       # Pinselstriche: in Stücken verschieben
    dx = ((rausch(14) - 0.5) * 16).astype(int); dy = ((rausch(14) - 0.5) * 12).astype(int); yy, xx = np.mgrid[0:H, 0:W]; a = a[np.clip(yy + dy, 0, H - 1), np.clip(xx + dx, 0, W - 1)]
    a *= (0.9 + 0.2 * rausch(5))[..., None]; r = np.hypot((xx - W / 2) / W, (yy - H / 2) / H); a *= (1.08 - 0.75 * r ** 1.6)[..., None]; a = a * 0.9 + np.array((62, 44, 22)) * 0.16
    Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).filter(ImageFilter.MedianFilter(5)).save(os.path.join(OUT, "abteil_%d.jpg" % nr), quality=92)
im = himmel((74, 86, 122), (226, 158, 98)); d = ImageDraw.Draw(im)
berg(d, 330, 90, 0.009, (104, 98, 122), 1.0); berg(d, 372, 60, 0.013, (76, 76, 96), 2.4)
c = (48, 44, 58)
d.polygon([(270, 420), (300, 350), (520, 345), (560, 420)], fill=(58, 54, 58))
for x, w, h, sp in ((318, 34, 78, 40), (352, 60, 52, 0), (402, 26, 128, 52), (430, 62, 66, 0), (484, 30, 96, 44), (512, 20, 60, 34), (300, 18, 46, 30)):
    y = 352; d.rectangle((x, y - h, x + w, y + 10), fill=c)
    if sp: d.polygon([(x - 4, y - h), (x + w + 4, y - h), (x + w / 2, y - h - sp)], fill=(38, 34, 50))
    else: d.polygon([(x - 2, y - h), (x + w + 2, y - h), (x + w - 8, y - h - 16), (x + 8, y - h - 16)], fill=(38, 34, 50))
    for q in range(h // 20):
        for z in range(max(1, w // 15)):
            if random.random() < 0.62: d.rectangle((x + 6 + z * 14, y - h + 10 + q * 18, x + 9 + z * 14, y - h + 17 + q * 18), fill=(250, 206, 118))
sp = im.crop((0, 230, W, 420)).transpose(Image.FLIP_TOP_BOTTOM).resize((W, 150)); im.paste(Image.blend(sp, Image.new("RGB", sp.size, (56, 62, 88)), 0.42), (0, 420)); d = ImageDraw.Draw(im)
for k in range(70): x, y = random.uniform(0, W), random.uniform(424, 565); d.line((x, y, x + random.uniform(20, 80), y), fill=random.choice([(196, 148, 104), (70, 76, 104), (120, 104, 104)]), width=2)
berg(d, 590, 30, 0.012, (44, 48, 30), 0.4); [tanne(d, x, 612 - random.uniform(0, 20), random.uniform(90, 190), (32, 44, 32)) for x in (20, 70, 118, 640, 700, 750, 560)]
fertig(im, 0)
im = himmel((108, 140, 170), (232, 212, 170)); d = ImageDraw.Draw(im)
berg(d, 300, 120, 0.007, (132, 146, 158), 0.3); berg(d, 360, 80, 0.011, (98, 118, 104), 2.0); berg(d, 430, 60, 0.008, (92, 108, 62), 3.6)
s, s2 = (150, 134, 112), (112, 100, 86)
d.rectangle((0, 318, W, 344), fill=s); d.line((0, 318, W, 318), fill=(182, 166, 140), width=4)
for k in range(9):
    x = k * 92 - 10; d.rectangle((x, 340, x + 26, 560), fill=s); d.rectangle((x + 18, 340, x + 26, 560), fill=s2); d.polygon([(x + 26, 344), (x + 92, 344), (x + 92, 384)] + [(x + 59 + 33 * math.cos(a), 384 - 34 * math.sin(a)) for a in [math.pi * i / 12 for i in range(13)]] + [(x + 26, 384)], fill=s)
for k in range(4): x = 180 + k * 96; d.rectangle((x, 280, x + 88, 312), fill=(128, 30, 26)); d.rectangle((x, 276, x + 88, 283), fill=(54, 40, 40)); [d.rectangle((x + 8 + q * 16, 288, x + 17 + q * 16, 299), fill=(244, 214, 150)) for q in range(5)]
d.rectangle((566, 284, 640, 312), fill=(120, 26, 24)); d.rectangle((566, 262, 592, 312), fill=(110, 24, 22)); d.rectangle((622, 262, 632, 286), fill=(36, 32, 32)); [d.ellipse((568 + q * 19, 304, 584 + q * 19, 320), fill=(34, 30, 30)) for q in range(4)]
for k in range(16): r = 10 + k * 2.2; x = 620 - k * 26; y = 250 - k * 5 + random.uniform(-8, 8); d.ellipse((x - r, y - r, x + r, y + r), fill=(236, 230, 218))
berg(d, 560, 40, 0.01, (84, 96, 48), 1.2); berg(d, 612, 24, 0.017, (60, 72, 36), 0.2); [tanne(d, x, 600 - random.uniform(0, 26), random.uniform(80, 160), (40, 58, 36)) for x in (34, 90, 690, 738, 600)]
fertig(im, 1)
