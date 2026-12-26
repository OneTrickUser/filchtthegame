# Das Dunkle Mal: Totenschädel aus Rauch, aus dessen Mund sich eine Schlange windet -> textures/mal.png (Helligkeit + Alpha)
import os, math, numpy as np
from PIL import Image, ImageDraw, ImageFilter
N = 1024
rng = np.random.default_rng(7)
def lage(f, blur):
    im = Image.new("L", (N, N), 0); f(ImageDraw.Draw(im)); return np.asarray(im.filter(ImageFilter.GaussianBlur(blur)), np.float32) / 255
def el(d, x, y, rx, ry, v): d.ellipse([x - rx, y - ry, x + rx, y + ry], fill=v)
def schaedel(d):
    el(d, 512, 300, 235, 225, 255); d.polygon([(300, 380), (724, 380), (672, 520), (640, 600), (384, 600), (352, 520)], fill=255)
    el(d, 362, 462, 58, 62, 255); el(d, 662, 462, 58, 62, 255)
    d.polygon([(392, 640), (632, 640), (610, 735), (560, 775), (464, 775), (414, 735)], fill=235)      # Unterkiefer
def loecher(d):
    d.polygon([(330, 345), (450, 330), (478, 400), (440, 452), (362, 446), (326, 400)], fill=255); d.polygon([(694, 345), (574, 330), (546, 400), (584, 452), (662, 446), (698, 400)], fill=255)
    d.polygon([(512, 440), (478, 520), (505, 528), (512, 505), (519, 528), (546, 520)], fill=255)
    for i in range(-4, 5): x = 512 + i * 29; d.line([(x, 556), (x * .97 + 15, 606)], fill=200, width=5); d.line([(x * .95 + 25, 640), (x * .92 + 40, 684)], fill=200, width=5)
    d.polygon([(398, 604), (626, 604), (616, 642), (408, 642)], fill=255)
def kontur(d):
    for s in (-1, 1): d.arc([512 + s * 120 - 95, 310, 512 + s * 120 + 95, 480], 200, 340, fill=255, width=12); d.line([(512 + s * 210, 430), (512 + s * 165, 560)], fill=170, width=10)
    d.arc([300, 90, 724, 480], 215, 325, fill=120, width=10)
# Schlange: aus dem Mund, Schleife nach links unten, Kopf rechts
P = []
for i in range(400):
    u = i / 399
    if u < .15: x, y = 512 + 10 * math.sin(u * 20), 620 + u / .15 * 120
    else:
        w = (u - .15) / .85; a = -math.pi / 2 - w * 2 * math.pi * 1.35; r = 150 + 40 * math.sin(w * 9)
        x, y = 512 + math.cos(a) * r * 1.5 * (0.35 + w * .75), 850 + math.sin(a) * r * .55 * (0.55 + w * .45) + 20 * w
    P.append((x, y, 26 * (1 - .25 * abs(u - .5)) + 6))
def schlange(d):
    for x, y, r in P: el(d, x, y, r, r, 255)
    x, y, r = P[-1]; x0, y0, _ = P[-12]; a = math.atan2(y - y0, x - x0); c, s = math.cos(a), math.sin(a)
    f = lambda px, py: (x + px * c - py * s, y + px * s + py * c)
    d.polygon([f(-10, -30), f(35, -44), f(92, -22), f(100, 0), f(92, 22), f(35, 44), f(-10, 30)], fill=255)
    d.line([f(98, 0), f(130, 0)], fill=255, width=6); d.line([f(128, 0), f(150, -14)], fill=255, width=5); d.line([f(128, 0), f(150, 14)], fill=255, width=5)
def schuppen(d):
    for i in range(6, 396, 9):
        x, y, r = P[i]; el(d, x, y, r * .55, r * .4, 255)
def noise(k):
    n = np.zeros((N, N), np.float32); a = 1.0
    for o in range(5):
        g = rng.random((k + 1, k + 1)).astype(np.float32); n += a * np.asarray(Image.fromarray((g * 255).astype(np.uint8)).resize((N, N), Image.BICUBIC), np.float32) / 255; a *= .55; k *= 2
    return (n - n.min()) / (n.max() - n.min())
r1, r2 = noise(5), noise(9)
s = np.clip(lage(schaedel, 7) - .92 * lage(loecher, 5), 0, 1); k = lage(kontur, 4); sl = lage(schlange, 4); sc = lage(schuppen, 3)
innen = s * (.35 + .75 * r1) + .5 * k * s
form = np.maximum(innen * (1 - sl), sl * (.55 + .45 * r2) - .4 * sc * sl)
hof = lage(schaedel, 60) * .35 * r2 + lage(schlange, 40) * .3 * r1
rand = np.clip(lage(schaedel, 3) - lage(schaedel, 14), 0, 1) * 1.1 + np.clip(sl - lage(schlange, 11), 0, 1) * .9
v = np.clip(form + rand + hof * (1 - np.clip(form * 1.5, 0, 1)), 0, 1)
yy, xx = np.mgrid[0:N, 0:N]; v *= np.clip((1 - np.hypot((xx - 512) / 512, (yy - 512) / 512)) * 6, 0, 1)
Image.fromarray(np.dstack([(v * 255).astype(np.uint8)] * 3 + [(v * 255).astype(np.uint8)]), "RGBA").save(os.path.join(os.path.dirname(__file__), "..", "textures", "mal.png"))
