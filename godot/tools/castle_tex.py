# Buntglas, Hausbanner und Läufer für das HD-Schloss (alles selbst gezeichnet) → assets/bilder
import math, random, os
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont
H = os.path.dirname(os.path.abspath(__file__)); OUT = H + "/../assets/bilder"; FONT = H + "/../fonts/Caladea-Bold.ttf"
rng = np.random.default_rng(5); random.seed(5)
def noise(w, h, s):
    a = rng.random((h // s + 2, w // s + 2)); return np.asarray(Image.fromarray((a * 255).astype(np.uint8)).resize((w, h), Image.BICUBIC)) / 255.0
# ---- Buntglas: Voronoi-Scherben mit Bleiruten, Farbe nach Motiv ----
def glass(name, motif):
    W, HH = 512, 1280; sx = W / 1.0
    yy, xx = np.mgrid[0:HH, 0:W]; X = xx / W * 2 - 1; Y = 1 - yy / HH          # X -1..1, Y 0..1 (unten..oben)
    P = np.array([[random.uniform(0, W), random.uniform(0, HH)] for _ in range(230)])
    d1 = np.full((HH, W), 1e9); d2 = d1.copy(); idx = np.zeros((HH, W), int)
    for i, (px, py) in enumerate(P):
        d = np.hypot(xx - px, yy - py); m = d < d1; d2 = np.where(m, d1, np.minimum(d2, d)); d1 = np.where(m, d, d1); idx[m] = i
    lead = (d2 - d1) < 5
    pal_bg = [(24, 52, 120), (30, 74, 150), (18, 40, 96), (40, 96, 160), (60, 60, 130)]
    pal_rim = [(150, 26, 30), (176, 48, 28), (120, 18, 36)]; pal_gold = [(230, 168, 48), (242, 196, 88), (214, 140, 36)]; pal_grn = [(30, 110, 66), (46, 136, 80), (22, 86, 60)]; pal_wht = [(226, 226, 206), (206, 214, 214)]
    def region(px, py):
        x, y = px / W * 2 - 1, 1 - py / HH; yy_ = y * 2.5      # Meter
        if abs(x) > 0.82 or y < 0.05: return pal_rim
        dx, dy = x * 0.5, yy_ - 1.45
        r = math.hypot(dx, dy)
        if motif == "mond":
            if r < 0.3 and math.hypot(dx - 0.11, dy - 0.06) > 0.23: return pal_gold
            if r < 0.36: return pal_wht if r > 0.3 else pal_bg
        elif motif == "kelch":
            if dy > 0 and dy < 0.3 and abs(dx) < 0.22 - 0.02 / (dy + 0.1): return pal_gold
            if -0.25 < dy <= 0 and abs(dx) < 0.05: return pal_gold
            if -0.35 < dy <= -0.25 and abs(dx) < 0.18: return pal_gold
        elif motif == "schluessel":
            if 0.09 < math.hypot(dx, dy - 0.3) < 0.2: return pal_gold
            if -0.45 < dy < 0.12 and abs(dx) < 0.045: return pal_gold
            if -0.42 < dy < -0.24 and 0 < dx < 0.18: return pal_gold
        elif motif == "baum":
            if math.hypot(dx, dy - 0.15) < 0.34: return pal_grn
            if -0.55 < dy < 0 and abs(dx) < 0.06: return pal_rim
        elif motif == "stern":
            a = math.atan2(dx, dy); q = 0.19 + 0.15 * math.cos(5 * a)
            if r < q: return pal_gold
            if r < 0.4: return pal_wht if int(a * 8) % 2 else pal_bg
        if y < 0.28: return pal_grn if (px // 60 + py // 60) % 2 else pal_bg
        return pal_bg
    cols = np.array([random.choice(region(px, py)) for px, py in P], float) * np.array([[random.uniform(0.75, 1.2)] for _ in P])
    img = cols[idx]; n = noise(W, HH, 24) * 0.35 + noise(W, HH, 6) * 0.2 + 0.72; img = img * n[..., None]
    frame = (np.abs(X) > 0.8) & (np.abs(X) < 0.83)
    for y0 in (0.26, 0.52, 0.78): frame |= np.abs(Y - y0) < 0.004
    lead |= frame
    img[lead] = (14, 14, 16)
    Image.fromarray(img.clip(0, 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(0.7)).save(f"{OUT}/glas_{name}.jpg", quality=92)
for m in ("mond", "kelch", "schluessel", "baum", "stern"): glass(m, m)
# ---- Banner ----
def lion(d, c, s, f): pass
def banner(name, bg, fg, letter):
    W, HH = 640, 1600; im = Image.new("RGB", (W, HH), bg); d = ImageDraw.Draw(im); dk = tuple(int(v * 0.62) for v in bg)
    # Damast-Muster im Grund
    for j in range(-1, 12):
        for i in range(-1, 5):
            cx = i * 160 + (80 if j % 2 else 0); cy = j * 150
            d.polygon([(cx, cy - 60), (cx + 46, cy), (cx, cy + 60), (cx - 46, cy)], outline=dk, width=4); d.ellipse([cx - 14, cy - 14, cx + 14, cy + 14], fill=dk)
    # Borten
    for x in (26, W - 26 - 34): d.rectangle([x, 0, x + 34, HH], fill=fg); d.rectangle([x + 8, 0, x + 26, HH], fill=tuple(int(v * 0.7) for v in fg))
    for y in range(20, HH, 46):
        for x in (43, W - 43): d.ellipse([x - 7, y - 7, x + 7, y + 7], fill=fg)
    d.rectangle([0, 0, W, 40], fill=fg)
    # Schild
    cx, cy = W / 2, 620; pts = []
    for t in np.linspace(0, 1, 40): pts.append((cx + 185 * (1 - t ** 2.6), cy - 40 + t * 310))
    sh = [(cx - 185, cy - 230), (cx + 185, cy - 230)] + pts + [(2 * cx - x, y) for x, y in pts[::-1]]
    d.polygon(sh, fill=fg); k = 0.9; sh2 = [(cx + (x - cx) * k, cy + (y - cy) * k) for x, y in sh]; d.polygon(sh2, fill=tuple(int(v * 0.85) for v in bg))
    d.line([(cx - 165, cy - 60), (cx + 165, cy - 60)], fill=fg, width=10)
    f = ImageFont.truetype(FONT, 330); d.text((cx, cy + 60), letter, font=f, fill=fg, anchor="mm")
    for a in range(5):       # Sterne oben im Schild
        x = cx - 120 + a * 60; y = cy - 140; d.polygon([(x + (22 if i % 2 == 0 else 9) * math.sin(i * math.pi / 5), y - (22 if i % 2 == 0 else 9) * math.cos(i * math.pi / 5)) for i in range(10)], fill=fg)
    # Ranken unter dem Schild
    for s in (-1, 1):
        p = [(cx + s * (20 + 150 * math.sin(t * 2.6)), 960 + t * 360) for t in np.linspace(0, 1, 40)]; d.line(p, fill=fg, width=9)
        for q in p[5::5]: d.ellipse([q[0] - 17, q[1] - 9, q[0] + 17, q[1] + 9], fill=fg)
    a = np.asarray(im).astype(float); yy, xx = np.mgrid[0:HH, 0:W]
    weave = 0.93 + 0.07 * np.sin(xx * 1.9) * np.sin(yy * 1.9); folds = 0.9 + 0.13 * np.sin(xx / W * 17 + noise(W, HH, 200) * 2); a *= (weave * folds * (0.88 + 0.24 * noise(W, HH, 60)))[..., None]
    a *= (1 - 0.35 * np.clip((yy / HH - 0.82) / 0.18, 0, 1) * noise(W, HH, 30))[..., None]
    Image.fromarray(a.clip(0, 255).astype(np.uint8)).save(f"{OUT}/banner_{name}.jpg", quality=90)
banner("g", (120, 14, 18), (214, 164, 62), "G"); banner("s", (16, 74, 44), (186, 192, 196), "S"); banner("r", (24, 38, 108), (176, 124, 66), "R"); banner("h", (206, 160, 30), (30, 26, 22), "H"); banner("w", (84, 18, 34), (208, 162, 74), "W")
# ---- Läufer (eine Kachel, 2.4 m x 2.4 m) ----
W = 1024; im = Image.new("RGB", (W, W), (112, 14, 20)); d = ImageDraw.Draw(im); g = (196, 142, 54); dk = (72, 8, 14); bl = (28, 34, 74)
for x in (0, W - 120): d.rectangle([x, 0, x + 120, W], fill=dk)
for x in (18, W - 18 - 12, 100, W - 112): d.rectangle([x, 0, x + 12, W], fill=g)
for y in range(0, W, 128):
    for x in (64, W - 64): d.polygon([(x, y + 20), (x + 26, y + 64), (x, y + 108), (x - 26, y + 64)], fill=g); d.polygon([(x, y + 42), (x + 12, y + 64), (x, y + 86), (x - 12, y + 64)], fill=dk)
for cy in (0, 512, 1024):
    for r, c in ((210, g), (194, dk), (150, g), (138, bl), (80, g), (66, (112, 14, 20)), (26, g)): d.polygon([(512, cy - r), (512 + r, cy), (512, cy + r), (512 - r, cy)], fill=c)
for cy in (256, 768):
    for x in (300, 724): 
        for r, c in ((90, g), (80, dk), (34, g)): d.ellipse([x - r, cy - r, x + r, cy + r], fill=c)
        for k in range(8):
            a = k * math.pi / 4; d.line([(x + math.cos(a) * 38, cy + math.sin(a) * 38), (x + math.cos(a) * 74, cy + math.sin(a) * 74)], fill=g, width=8)
a = np.asarray(im).astype(float); yy, xx = np.mgrid[0:W, 0:W]; a *= (0.8 + 0.12 * np.sin(xx * 1.57) * np.sin(yy * 1.57) + 0.25 * rng.random((W, W)))[..., None]
Image.fromarray(a.clip(0, 255).astype(np.uint8)).save(f"{OUT}/laeufer.jpg", quality=90)
