# Doppelseite „Tagesprophet“ → assets/bilder/tagesprophet.jpg (Texte frei erfunden)
import os, random, math
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
F = lambda s: ImageFont.truetype(os.path.join(D, "fonts", "Caladea-Bold.ttf"), s)
random.seed(3); rs = np.random.RandomState(3); W, H = 1400, 960
im = Image.new("RGB", (W, H), (205, 192, 160)); d = ImageDraw.Draw(im); T = (38, 32, 28)
def text(x, y, w, zeilen):
    for k in range(zeilen):
        xx = x; e = x + w * (0.6 if k == zeilen - 1 else 1)
        while xx < e - 8: l = random.uniform(8, 34); d.rectangle((xx, y + k * 13, min(e, xx + l), y + k * 13 + 5), fill=(92, 82, 68)); xx += l + 6
def bild(x, y, w, h, art):
    d.rectangle((x, y, x + w, y + h), fill=(120, 108, 88)); d.rectangle((x + 5, y + 5, x + w - 5, y + h - 5), fill=(150, 138, 114)); cx = x + w / 2
    if art == 0:            # Schlosssilhouette
        for q, b, hh in ((0.2, 26, 80), (0.35, 60, 60), (0.5, 24, 130), (0.62, 70, 74), (0.8, 26, 96)): d.rectangle((x + w * q, y + h - 40 - hh, x + w * q + b, y + h - 30), fill=(66, 58, 50)); d.polygon([(x + w * q - 5, y + h - 40 - hh), (x + w * q + b + 5, y + h - 40 - hh), (x + w * q + b / 2, y + h - 74 - hh)], fill=(52, 46, 40))
        d.rectangle((x + 5, y + h - 40, x + w - 5, y + h - 5), fill=(84, 74, 60))
    else:                   # Zauberer mit Spitzhut
        d.ellipse((cx - 70, y + h * 0.62, cx + 70, y + h * 1.3), fill=(60, 52, 46)); d.ellipse((cx - 32, y + h * 0.36, cx + 32, y + h * 0.68), fill=(178, 162, 134)); d.polygon([(cx - 62, y + h * 0.42), (cx + 62, y + h * 0.42), (cx + 14, y + h * 0.08)], fill=(48, 42, 38)); d.polygon([(cx - 30, y + h * 0.58), (cx + 30, y + h * 0.58), (cx, y + h * 0.86)], fill=(206, 196, 172)); d.rectangle((x, y + h, x + w, y + h * 1.32), fill=(205, 192, 160))
EN = os.environ.get("SPRACHE") == "en"
UE = {"TAGESPROPHET": "DAILY PROPHET", "Die Zeitung der Zaubererwelt · 5 Knuts": "The wizarding world's newspaper · 5 Knuts", "HOGWARTS BEGINNT WIEDER –": "HOGWARTS STARTS AGAIN –", "HAUSMEISTER „NICHT ERFREUT“": "CARETAKER “NOT AMUSED”",
      "SQUIB-VERBAND FORDERT: MEHR MOPS": "SQUIB UNION DEMANDS MORE MOPS", "ANZEIGE": "ADVERTISEMENT", "Madam Sauberzahns": "Madam Cleantooth's", "Schleimlöser": "Slime Remover", "Löst Schleim,": "Removes slime,", "Trollrotz und": "troll bogeys and", "Ehekrisen.": "marriage crises.", "Nur 9 Sickel!": "Only 9 Sickles!", "KATZE DES JAHRES": "CAT OF THE YEAR"} if EN else {}
mitte = lambda x, w, y, s, f: d.text((x + w / 2, y), UE.get(s, s), font=F(f), fill=T, anchor="ma")
# rechte Seite = Titel
mitte(720, 660, 40, "TAGESPROPHET", 78); d.line((730, 134, 1370, 134), fill=T, width=4); mitte(720, 660, 142, "Die Zeitung der Zaubererwelt · 5 Knuts", 20); d.line((730, 172, 1370, 172), fill=T, width=2)
mitte(720, 660, 186, "HOGWARTS BEGINNT WIEDER –", 38); mitte(720, 660, 230, "HAUSMEISTER „NICHT ERFREUT“", 38); bild(740, 290, 360, 260, 0); text(1120, 292, 240, 20); text(740, 575, 300, 24); text(1060, 575, 300, 24)
# linke Seite
mitte(20, 640, 44, "SQUIB-VERBAND FORDERT: MEHR MOPS", 30); text(40, 96, 190, 28); bild(250, 96, 200, 210, 1); text(470, 96, 190, 28); text(250, 330, 200, 10)
d.line((40, 480, 660, 480), fill=T, width=2); d.rectangle((44, 500, 340, 900), outline=T, width=4); mitte(44, 296, 520, "ANZEIGE", 18); mitte(44, 296, 560, "Madam Sauberzahns", 28); mitte(44, 296, 598, "Schleimlöser", 36); mitte(44, 296, 650, "Löst Schleim,", 24); mitte(44, 296, 682, "Trollrotz und", 24); mitte(44, 296, 714, "Ehekrisen.", 24); mitte(44, 296, 830, "Nur 9 Sickel!", 28)
mitte(350, 320, 498, "KATZE DES JAHRES", 28); text(370, 540, 290, 26)
d.line((700, 20, 700, 940), fill=(160, 146, 118), width=5)
a = np.asarray(im).astype(float); n = np.asarray(Image.fromarray((rs.rand(30, 44) * 255).astype(np.uint8)).resize((W, H), Image.BICUBIC)).astype(float) / 255; a *= (0.88 + 0.2 * n)[..., None]; a += rs.randn(H, W, 1) * 3
Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(0.6)).save(os.path.join(D, "assets", "bilder", "tagesprophet%s.jpg" % ("_en" if EN else "")), quality=92)
