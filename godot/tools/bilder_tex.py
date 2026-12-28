# kleine gemalte Bilder: Zugfenster von außen (Abteil), Türfenster, Plakate → assets/bilder
import random, math, os
from PIL import Image, ImageDraw, ImageFilter
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "bilder")
random.seed(3)
W, H = 1040, 680
im = Image.new("RGB", (W, H)); d = ImageDraw.Draw(im)
for y in range(H): t = y / H; d.line([(0, y), (W, y)], fill=(int(214 - 70 * t), int(158 - 72 * t), int(92 - 52 * t)))
for x in range(0, W, 65): d.line([(x, 0), (x, H)], fill=(120, 72, 38), width=4)
d.rectangle([0, 150, W, 172], fill=(104, 60, 30)); d.rectangle([0, 60, W, 74], fill=(180, 140, 70))
for x in range(0, W, 22): d.line([(x, 74), (x + 22, 150)], fill=(150, 112, 58), width=2); d.line([(x + 22, 74), (x, 150)], fill=(150, 112, 58), width=2)
d.rounded_rectangle([360, 20, 560, 120], 16, fill=(92, 50, 26)); d.rounded_rectangle([600, 40, 720, 122], 12, fill=(52, 60, 50))
for sx in (90, 330, 570, 810): d.rounded_rectangle([sx, 330, sx + 215, H + 40], 46, fill=(126, 22, 26)); d.rounded_rectangle([sx + 14, 344, sx + 201, H + 40], 40, fill=(150, 30, 32)); [d.ellipse([sx + 50 + 55 * i, 430 + 90 * j, sx + 60 + 55 * i, 440 + 90 * j], fill=(96, 14, 18)) for i in range(3) for j in range(3)]; d.rounded_rectangle([sx + 40, 318, sx + 175, 392], 10, fill=(226, 214, 190))
im = im.filter(ImageFilter.GaussianBlur(3)); ov = Image.new("L", (W, H), 0); o = ImageDraw.Draw(ov); o.ellipse([W * 0.3, -H * 0.5, W * 0.7, H * 0.5], fill=170); im = Image.composite(Image.new("RGB", (W, H), (255, 214, 140)), im, ov.filter(ImageFilter.GaussianBlur(120)).point(lambda v: int(v * 0.6)))
d = ImageDraw.Draw(im)
for s in (0, 1):
    for k in range(7):
        x = k * 24 if s == 0 else W - k * 24 - 24; c = 74 + (k % 2) * 26; d.polygon([(x, 0), (x + 24, 0), (x + 24 + (6 - k) * (3 if s == 0 else -3), H), (x + (6 - k) * (3 if s == 0 else -3), H)], fill=(c + 40, c // 4, c // 4))
d.rectangle([0, 0, W, 26], fill=(110, 24, 26)); im.filter(ImageFilter.GaussianBlur(1.4)).save(D + "/zugfenster.jpg", quality=90)
im.crop((420, 100, 860, 680)).resize((448, 600)).save(D + "/zugtuer.jpg", quality=90)

# ---- Plakate (eigene Entwürfe, 600 × 900) ----
from PIL import ImageFont
F = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "fonts", "Caladea-Bold.ttf")
import numpy as np
def poster(name, bg, fg, title, sub, art):
    im = Image.new("RGB", (600, 900), bg); d = ImageDraw.Draw(im)
    d.rectangle([24, 24, 576, 876], outline=fg, width=6); d.rectangle([36, 36, 564, 864], outline=fg, width=2); art(d, im)
    def txt(t, y, s, c):
        f = ImageFont.truetype(F, s)
        while d.textlength(t, font=f) > 500: s -= 2; f = ImageFont.truetype(F, s)
        d.text((300 - d.textlength(t, font=f) / 2, y), t, font=f, fill=c)
    for i, t in enumerate(title): txt(t, 62 + i * 74, 68, fg)
    for i, t in enumerate(sub): txt(t, 768 - (len(sub) - 1) * 38 + i * 40, 34, fg)
    a = np.asarray(im).astype(float); n = np.asarray(Image.effect_noise((600, 900), 26)).astype(float)[..., None] - 128; b = np.asarray(Image.effect_noise((30, 45), 60).resize((600, 900), Image.BICUBIC)).astype(float)[..., None] - 128
    a = a * (0.93 + b / 900) + n * 0.25; a = a * 0.9 + np.array([34, 27, 16]) * 0.45 * 0.6; Image.fromarray(a.clip(0, 255).astype("uint8")).filter(ImageFilter.GaussianBlur(0.7)).save(D + "/" + name + ".jpg", quality=90)
def zug(d, im):
    for i in range(9): d.polygon([(40, 640 - i * 30), (190 + i * 20, 430 - i * 6), (360, 600 - i * 30), (560, 420), (560, 700), (40, 700)], fill=(60 + i * 12, 84 + i * 10, 96 + i * 8))
    d.rectangle([40, 640, 560, 700], fill=(58, 74, 44)); d.polygon([(70, 660), (520, 610), (520, 560), (70, 600)], fill=(142, 26, 28)); d.ellipse([70, 575, 190, 695], fill=(26, 24, 26)); d.ellipse([88, 593, 172, 677], fill=(60, 58, 60)); d.rectangle([110, 530, 142, 585], fill=(26, 24, 26))
    for i in range(7): r = 24 + i * 11; d.ellipse([126 + i * 46 - r, 505 - i * 22 - r, 126 + i * 46 + r, 505 - i * 22 + r], fill=(232, 226, 210))
def krug(d, im):
    d.rounded_rectangle([190, 360, 400, 680], 22, fill=(196, 126, 38)); d.rounded_rectangle([385, 420, 480, 600], 40, outline=(170, 104, 30), width=26)
    for x in (230, 290, 350): d.line([(x, 390), (x, 660)], fill=(224, 164, 70), width=12)
    for i in range(9): d.ellipse([165 + i * 28, 310 + (i % 3) * 14, 235 + i * 28, 385 + (i % 3) * 14], fill=(250, 240, 214))
def eule(d, im):
    d.ellipse([190, 330, 410, 690], fill=(120, 84, 48)); d.ellipse([200, 270, 400, 470], fill=(140, 100, 60)); d.polygon([(205, 330), (215, 235), (285, 290)], fill=(120, 84, 48)); d.polygon([(395, 330), (385, 235), (315, 290)], fill=(120, 84, 48))
    for x in (252, 348): d.ellipse([x - 42, 325, x + 42, 409], fill=(236, 200, 90)); d.ellipse([x - 20, 347, x + 20, 387], fill=(20, 16, 14))
    d.polygon([(285, 395), (315, 395), (300, 435)], fill=(220, 150, 40)); [d.arc([225 + (j % 2) * 18 + i * 34, 480 + j * 34, 259 + (j % 2) * 18 + i * 34, 514 + j * 34], 0, 180, fill=(84, 56, 30), width=5) for i in range(4) for j in range(5)]
def besen(d, im):
    d.ellipse([360, 300, 520, 460], fill=(238, 226, 180)); d.line([(110, 640), (440, 400)], fill=(110, 66, 34), width=18)
    for i in range(22): d.line([(180, 588), (70 + i * 5, 640 + (i * 37) % 70)], fill=(176, 128, 62), width=5)
    d.line([(160, 575), (200, 628)], fill=(60, 34, 20), width=10)
if os.environ.get("SPRACHE") == "en":
    poster("plakat_zug_en", (206, 188, 148), (112, 24, 26), ["Hogwarts", "Express"], ["Departs 11 o'clock", "Late? Your problem."], zug)
    poster("plakat_bier_en", (38, 56, 44), (230, 200, 120), ["Butterbeer"], ["Three Broomsticks, Hogsmeade", "Now also without hairs!"], krug)
    poster("plakat_eule_en", (52, 48, 78), (224, 206, 160), ["Owl Post"], ["Fast. Quiet.", "Mostly in one piece."], eule)
    poster("plakat_besen_en", (112, 40, 34), (238, 214, 160), ["Broom", "Wash"], ["Mon – Fri, by appointment"], besen)
    raise SystemExit
poster("plakat_zug", (206, 188, 148), (112, 24, 26), ["Hogwarts-", "Express"], ["Abfahrt 11 Uhr", "Verspätung? Dein Problem."], zug)
poster("plakat_bier", (38, 56, 44), (230, 200, 120), ["Butterbier"], ["Drei Besen, Hogsmeade", "Jetzt auch ohne Haare drin!"], krug)
poster("plakat_eule", (52, 48, 78), (224, 206, 160), ["Eulenpost"], ["Schnell. Leise.", "Meistens am Stück."], eule)
poster("plakat_besen", (112, 40, 34), (238, 214, 160), ["Besen-", "Waschanlage"], ["Mo – Fr, nur mit Termin"], besen)
