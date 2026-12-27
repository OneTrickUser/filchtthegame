# Fanplakat „KRUM“ für den Zeltplatz: eigenes Figurenbild (tools/dev/leute.tscn), als dreifarbiger Holzschnitt. Aufruf: build_krum_plakat.py kopf.png
import sys, os
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter
H = os.path.dirname(os.path.abspath(__file__)); a = np.asarray(Image.open(sys.argv[1]).convert("RGB").resize((840, 1040), Image.LANCZOS).filter(ImageFilter.GaussianBlur(3))).astype(float)
grau = a @ [.3, .59, .11]; bg = np.abs(a - a[5, 5]).max(-1) < 16; W, HH = 736, 1000
rot, creme, schw = np.array([150, 18, 20]), np.array([232, 214, 176]), np.array([26, 14, 14])
haut = (a[..., 0] - a[..., 2] > 20) & (a[..., 1] > 70)
o = np.where(bg[..., None], rot, np.where(haut[..., None], np.where((grau > 178)[..., None], creme, np.where((grau > 128)[..., None], (creme * .72 + rot * .28), schw)), np.where((grau > 46)[..., None], np.array([92, 10, 14]), schw)))
yy, xx = np.mgrid[:1040, :840]; w = np.arctan2(yy - 520, xx - 420); st = (np.floor(w / np.pi * 14) % 2 == 0) & bg; o[st] = np.array([186, 40, 28])
im = Image.fromarray(o.astype("uint8")).crop((52, 60, 52 + W, 60 + HH - 60)); P = Image.new("RGB", (W, HH), tuple(schw)); P.paste(im, (0, 0)); d = ImageDraw.Draw(P); d.rectangle((0, 800, W, HH), fill=tuple(schw))
f = ImageFont.truetype(H + "/../fonts/Caladea-Bold.ttf", 196); b = d.textbbox((0, 0), "KRUM", font=f); d.text(((W - b[2]) / 2, 880 - b[3] / 2 - 12), "KRUM", font=f, fill=tuple(creme)); d.rectangle((14, 14, W - 15, HH - 15), outline=tuple(creme), width=8)
n = np.random.default_rng(3).normal(0, 7, (HH, W, 1)); q = np.clip(np.asarray(P).astype(float) + n, 0, 255).astype("uint8"); Image.fromarray(q).resize((368, 500), Image.LANCZOS).save(H + "/../assets/bilder/krum_plakat.jpg", quality=88)
