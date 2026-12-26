# Wandteppich-Bild (Millefleurs mit Baum, Eule und zwei Katzen) → assets/bilder/wandteppich.jpg
import os, random, math
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
random.seed(8); W, H = 700, 1150; im = Image.new("RGB", (W, H), (22, 38, 40)); d = ImageDraw.Draw(im)
def blume(x, y, r, c):
    for k in range(5): a = k * 1.2566 + r; d.ellipse([x + math.cos(a) * r - r * .6, y + math.sin(a) * r - r * .6, x + math.cos(a) * r + r * .6, y + math.sin(a) * r + r * .6], fill=c)
    d.ellipse([x - r * .45, y - r * .45, x + r * .45, y + r * .45], fill=(206, 168, 80))
for _ in range(620):
    x, y = random.randint(60, W - 60), random.randint(60, H - 60); c = random.choice([(150, 52, 44), (188, 160, 108), (92, 112, 130), (166, 96, 60), (196, 182, 150)]); s = random.randint(9, 17)
    for a in (-.6, .1, .8): d.line([x, y, x + math.sin(a) * s, y - math.cos(a) * s], fill=(66, 92, 52), width=3)
    if random.random() < .6: blume(x, y - s, random.randint(3, 5), c)
hill = [(0, H)] + [(x, 880 - 60 * math.sin(x / W * math.pi) + 10 * math.sin(x * .05)) for x in range(0, W + 1, 20)] + [(W, H)]; d.polygon(hill, fill=(46, 66, 38))
for _ in range(260): x, y = random.randint(50, W - 50), random.randint(850, H - 60); d.line([x, y, x + random.randint(-6, 6), y - 16], fill=(84, 108, 56), width=3); (blume(x, y - 16, 4, random.choice([(170, 60, 50), (200, 180, 130)])) if random.random() < .35 else None)
def ast(x, y, a, L, w):
    x2, y2 = x + math.sin(a) * L, y - math.cos(a) * L; d.line([x, y, x2, y2], fill=(98, 66, 36), width=max(2, int(w)))
    if w > 4: [ast(x2, y2, a + q + random.uniform(-.15, .15), L * random.uniform(.68, .8), w * .66) for q in ((-.5, .45) if w > 12 else (-.6, .0, .6))]
    else:
        for _ in range(4): e = (x2 + random.randint(-20, 20), y2 + random.randint(-20, 20)); d.ellipse([e[0] - 11, e[1] - 7, e[0] + 11, e[1] + 7], fill=random.choice([(86, 112, 56), (112, 128, 66), (70, 92, 50)])); (d.ellipse([e[0] - 6, e[1] + 4, e[0] + 6, e[1] + 16], fill=(176, 62, 42)) if random.random() < .16 else None)
ast(W / 2, 900, 0, 190, 40)
def katze(x, y, s, c, c2):
    P = lambda *q: [(x + a * s, y + b) for a, b in q]
    d.polygon(P((-60, 0), (-64, -90), (-46, -140), (-18, -168), (20, -168), (44, -120), (56, -50), (60, 0)), fill=c); d.ellipse([x - s * 14 - 44, y - 246, x - s * 14 + 44, y - 158], fill=c); [d.polygon(P((q - 14, -228), (q - 26 if q < 0 else q + 2, -274), (q + 16, -238)), fill=c) for q in (-34, 14)]
    d.line(P((54, -8), (96, -24), (104, -80), (84, -120)), fill=c, width=18, joint="curve"); [d.line(P((-30 + k * 18, -150 + k * 6), (-20 + k * 20, -40)), fill=c2, width=7) for k in range(5)]; [d.ellipse([x - s * 14 + q - 8, y - 212, x - s * 14 + q + 8, y - 196], fill=(222, 178, 60)) for q in (-18, 18)]; [d.ellipse([x - s * 14 + q - 3, y - 212, x - s * 14 + q + 3, y - 196], fill=(20, 16, 12)) for q in (-18, 18)]
katze(185, 1010, 1, (128, 104, 78), (84, 64, 46)); katze(515, 1010, -1, (176, 156, 122), (120, 98, 70))
for r, c in ((0, (92, 28, 26)), (12, (182, 144, 66)), (20, (92, 28, 26)), (48, (182, 144, 66)), (54, (30, 40, 44))): d.rectangle([r, r, W - 1 - r, H - 1 - r], outline=c, width=30 if r in (0, 20) else 7)
for k in range(0, W, 35): [blume(k + 17, y, 6, (196, 160, 90)) for y in (34, H - 34)]
for k in range(0, H, 35): [blume(x, k + 17, 6, (196, 160, 90)) for x in (34, W - 34)]
a = np.asarray(im.filter(ImageFilter.GaussianBlur(1.2))).astype(float); yy, xx = np.mgrid[0:H, 0:W]; rng = np.random.default_rng(2)
a *= (0.86 + 0.14 * np.sin(yy * math.pi / 2.0 + (xx // 3 % 2) * math.pi))[..., None]; big = np.asarray(Image.fromarray(rng.random((14, 9)).astype(np.float32)).resize((W, H), Image.BICUBIC)); a = (a * (0.72 + 0.42 * big[..., None]) * (0.92 + 0.16 * rng.random((H, W, 1)))); g = a.mean(2, keepdims=True); a = g + (a - g) * 0.85
Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).save(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "bilder", "wandteppich.jpg"), quality=90)
