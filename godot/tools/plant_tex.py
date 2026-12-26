# Malt die Blatt-Atlanten (RGBA + Normalmap) für Bäume, Hecken, Efeu, Tannen und Gras. Alles selbst erzeugt.
import math, random, os
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "pflanzen")
S = 1024
random.seed(3)
def leaf_shape(kind, L, W):
    pts = []
    n = 26
    if kind == "efeu":
        # fünflappiges Blatt
        for i in range(61):
            a = -math.pi + 2 * math.pi * i / 60
            r = 0.62 + 0.38 * abs(math.cos(a * 2.5)) ** 1.5
            if abs(a) > 2.6: r *= 0.55
            pts.append((L * 0.45 + math.cos(a) * r * L * 0.55, math.sin(a) * r * W * 1.15))
        return pts
    for sgn in (1, -1):
        rng = range(n + 1) if sgn > 0 else range(n, -1, -1)
        for i in rng:
            t = i / n
            w = math.sin(math.pi * t ** 0.8) ** 0.85 * W * (1 - 0.25 * t)
            if kind == "eiche": w *= 0.78 + 0.22 * math.cos(t * 26)
            else: w *= 1 + 0.05 * math.cos(t * 60)
            pts.append((t * L, sgn * w))
    return pts
def draw_leaf(img, hgt, x, y, ang, L, W, col, kind, z):
    ca, sa = math.cos(ang), math.sin(ang)
    P = [(x + px * ca - py * sa, y + px * sa + py * ca) for px, py in leaf_shape(kind, L, W)]
    m = Image.new("L", img.size, 0); ImageDraw.Draw(m).polygon(P, fill=255)
    bb = m.getbbox()
    if not bb: return
    m = m.crop(bb); arr = np.asarray(m) / 255.0
    yy, xx = np.mgrid[bb[1]:bb[3], bb[0]:bb[2]]
    u = ((xx - x) * ca + (yy - y) * sa) / L; v = (-(xx - x) * sa + (yy - y) * ca) / max(W, 1)
    vein = np.exp(-(v * 9) ** 2) * 0.35 + np.clip(np.cos((u * 9 - np.abs(v) * 1.4) * 2 * math.pi) - 0.86, 0, 1) * 1.1
    sh = 0.82 + 0.22 * u - 0.16 * np.abs(v) + vein * 0.55 + (v > 0) * 0.07
    c = np.stack([sh * col[0], sh * col[1], sh * col[2]], -1)
    base = np.asarray(img.crop(bb)).astype(float)
    a = arr[..., None]
    out = base.copy()
    out[..., :3] = base[..., :3] * (1 - a) + np.clip(c, 0, 255) * a
    out[..., 3:] = np.maximum(base[..., 3:], a * 255)
    img.paste(Image.fromarray(out.astype(np.uint8), "RGBA"), bb[:2])
    h = hgt[bb[1]:bb[3], bb[0]:bb[2]]
    hh = z + 10 * (1 - np.abs(v)) - vein * 5
    h[:] = np.where(arr > 0.5, hh, h)
def bleed(img):
    # Farbe in die durchsichtigen Bereiche ziehen, damit die Ränder in den Mipmaps nicht dunkel werden
    a = np.asarray(img).astype(float); al = a[..., 3:] / 255
    rgb = a[..., :3] * al; w = al.copy()
    I = Image.fromarray((np.concatenate([rgb, al * 255], -1)).clip(0, 255).astype(np.uint8), "RGBA")
    acc = rgb.copy(); ws = w.copy()
    for r in (4, 12, 40):
        b = np.asarray(I.filter(ImageFilter.GaussianBlur(r))).astype(float)
        k = (ws < 0.99)
        acc = np.where(k, acc + b[..., :3] * (1 - ws), acc); ws = np.where(k, ws + b[..., 3:] / 255 * (1 - ws), ws)
    mean = (rgb.sum((0, 1)) / max(1, w.sum()))
    col = np.where(ws > 0.02, acc / np.maximum(ws, 0.02), mean)
    out = np.concatenate([np.where(al > 0.6, a[..., :3], col), a[..., 3:]], -1)
    return Image.fromarray(out.clip(0, 255).astype(np.uint8), "RGBA")
def save(name, img, hgt, strength=2.0):
    bleed(img).save(f"{OUT}/{name}.png")
    h = 0.4 * np.asarray(Image.fromarray((hgt * 2.5).clip(0, 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(1.2)))
    gy, gx = np.gradient(h.astype(float))
    n = np.stack([-gx * strength * 0.1, gy * strength * 0.1, np.ones_like(h)], -1); n /= np.linalg.norm(n, axis=-1, keepdims=True)
    al = np.asarray(img)[..., 3:] / 255.0
    n = n * al + np.array([0, 0, 1.0]) * (1 - al)
    Image.fromarray(((n * 0.5 + 0.5) * 255).astype(np.uint8)).save(f"{OUT}/{name}_n.png")
def twig(d, pts, w0, col):
    for i in range(len(pts) - 1):
        d.line([pts[i], pts[i + 1]], fill=col, width=max(2, int(w0 * (1 - i / len(pts)))))
def cluster(name, kind, base, n, L, W):
    img = Image.new("RGBA", (S, S), (0, 0, 0, 0)); hgt = np.zeros((S, S)); d = ImageDraw.Draw(img)
    # Äste vom unteren Rand auffächernd
    tips = []
    for k in range(7):
        a = -math.pi / 2 + (k - 3) * 0.36 + random.uniform(-0.1, 0.1); p = [(S / 2, S * 0.97)]; ln = S * random.uniform(0.6, 0.85)
        for i in range(1, 9):
            a += random.uniform(-0.09, 0.09); p.append((p[-1][0] + math.cos(a) * ln / 8, p[-1][1] + math.sin(a) * ln / 8))
        twig(d, p, 13, (66, 50, 34, 255)); tips += [(q, a) for q in p[2:]]
        for j in range(2, 8):
            for sg in (-1, 1):
                b = a + sg * random.uniform(0.6, 1.1); l2 = S * random.uniform(0.1, 0.2)
                q2 = [(p[j][0] + math.cos(b) * l2 * t / 3, p[j][1] + math.sin(b) * l2 * t / 3) for t in range(4)]
                twig(d, q2, 6, (74, 58, 38, 255)); tips += [(q, b) for q in q2[1:]]
    for i in range(n):
        q, a = random.choice(tips); z = i * 60 / n
        ang = a + random.uniform(-1.3, 1.3); f = random.uniform(0.7, 1.15); t = i / n
        c = [b * random.uniform(0.82, 1.1) * (0.55 + 0.5 * t) for b in base]
        if random.random() < 0.06: c = [c[1] * 0.95, c[1] * 0.85, c[2]]
        x, y = q[0] + random.uniform(-14, 14), q[1] + random.uniform(-14, 14)
        ex, ey = x + math.cos(ang) * L * f, y + math.sin(ang) * L * f
        if not (8 < ex < S - 8 and 8 < ey < S - 8): continue
        draw_leaf(img, hgt, x, y, ang, L * f, W * f, c, kind, z)
    save(name, img, hgt)
cluster("laub", "eiche", (92, 128, 46), 620, 104, 30)
cluster("efeu", "efeu", (54, 96, 38), 330, 100, 45)
cluster("buchs", "buchs", (70, 108, 38), 1700, 54, 17)
def fir():
    img = Image.new("RGBA", (S, S), (0, 0, 0, 0)); hgt = np.zeros((S, S)); d = ImageDraw.Draw(img)
    dh = Image.new("F", (S, S), 0); dd = ImageDraw.Draw(dh)
    def spray(x, y, a, ln, w, depth):
        n = max(6, int(ln / 7)); px, py = x, y
        for i in range(n):
            t = i / n; nx, ny = px + math.cos(a) * ln / n, py + math.sin(a) * ln / n
            d.line([(px, py), (nx, ny)], fill=(78, 56, 38, 255), width=max(2, int(w * (1 - t))))
            for s in (-1, 1):
                for r in range(2):
                    b = a + s * random.uniform(0.55, 1.0); l2 = random.uniform(20, 32) * (1 - t * 0.35)
                    g = random.uniform(0.6, 1.15); c = (int(44 * g), int(82 * g), int(48 * g), 255)
                    e = (px + math.cos(b) * l2, py + math.sin(b) * l2)
                    d.line([(px, py), e], fill=c, width=5); dd.line([(px, py), e], fill=random.uniform(10, 50), width=5)
            if depth > 0 and i > 1 and i % 9 == 0:
                for s in (-1, 1): spray(nx, ny, a + s * random.uniform(0.6, 0.85), ln * 0.46 * (1 - t * 0.8), w * 0.5, depth - 1)
            a += random.uniform(-0.02, 0.02); px, py = nx, ny
    spray(S / 2, S * 0.98, -math.pi / 2, S * 0.93, 15, 2)
    save("tanne", img, np.asarray(dh), 1.2)
fir()
def grass():
    img = Image.new("RGBA", (S, S), (0, 0, 0, 0)); hgt = np.zeros((S, S))
    for i in range(150):
        x = S * random.uniform(0.12, 0.88); a = -math.pi / 2 + random.gauss(0, 0.16) + (x / S - 0.5) * 0.5; L = S * random.uniform(0.45, 0.93); w = random.uniform(7, 13)
        g = random.uniform(0.7, 1.15); c = (int(96 * g), int(128 * g), int(52 * g)); bend = random.uniform(-0.5, 0.5); L_, R_ = [], []
        px, py = x, S - 2
        for k in range(15):
            t = k / 14; ww = w * (1 - t) ** 0.7
            L_.append((px - ww, py)); R_.append((px + ww, py)); px += math.cos(a + bend * t) * L / 14; py += math.sin(a + bend * t) * L / 14
        ImageDraw.Draw(img).polygon(L_ + R_[::-1], fill=c + (255,)); ImageDraw.Draw(img).line([((l[0] + r[0]) / 2, l[1]) for l, r in zip(L_, R_)], fill=tuple(int(v * 1.18) for v in c) + (255,), width=3)
    save("gras", img, hgt)
grass()
for f in sorted(os.listdir(OUT)):
    if f.endswith(".png"):
        a = np.asarray(Image.open(f"{OUT}/{f}")); print(f, a.shape, round(a[..., 3].mean() / 255, 2) if a.shape[-1] == 4 else "")
