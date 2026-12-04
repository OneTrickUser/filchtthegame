# Erzeugt das Pergament für die Karte: textures/parchment.png (Flecken, Fasern, dunkle Ränder)
import numpy as np, os
from PIL import Image, ImageFilter, ImageDraw
rng = np.random.default_rng(1234)
W = H = 1024
OUT = os.path.join(os.path.dirname(__file__), '..', 'textures', 'parchment.png')

def smooth_noise(scale):
    small = rng.random((H // scale + 2, W // scale + 2))
    im = Image.fromarray((small * 255).astype(np.uint8)).resize((W, H), Image.BICUBIC)
    return np.asarray(im, float) / 255.0

n = sum(smooth_noise(s) * w for s, w in [(256, 0.45), (64, 0.3), (16, 0.17), (4, 0.08)])
n = (n - n.min()) / (n.max() - n.min())
base = np.array([232, 212, 168], float)
dark = np.array([196, 160, 108], float)
img = base[None, None, :] * (1 - n[..., None] * 0.55) + dark[None, None, :] * (n[..., None] * 0.55)

# Flecken (Tee, Tinte, Alter)
stain = Image.new('L', (W, H), 0)
d = ImageDraw.Draw(stain)
for i in range(16):
    x, y = rng.integers(0, W), rng.integers(0, H)
    r = rng.integers(20, 110)
    d.ellipse([x - r, y - r * rng.uniform(0.6, 1.2), x + r, y + r * rng.uniform(0.6, 1.2)], fill=int(rng.integers(30, 80)))
    d.ellipse([x - r, y - r, x + r, y + r], outline=int(rng.integers(40, 90)), width=int(rng.integers(2, 5)))
stain = np.asarray(stain.filter(ImageFilter.GaussianBlur(6)), float) / 255.0
img *= (1 - stain[..., None] * np.array([0.25, 0.32, 0.45]))

# Fasern
fib = Image.new('L', (W, H), 0)
d = ImageDraw.Draw(fib)
for i in range(900):
    x, y = rng.integers(0, W), rng.integers(0, H)
    a = rng.uniform(0, np.pi)
    L = rng.integers(6, 30)
    d.line([x, y, x + np.cos(a) * L, y + np.sin(a) * L], fill=int(rng.integers(20, 60)), width=1)
fib = np.asarray(fib.filter(ImageFilter.GaussianBlur(0.6)), float) / 255.0
img *= (1 - fib[..., None] * 0.3)

# dunkle, angesengte Ränder
yy, xx = np.mgrid[0:H, 0:W]
ex = np.minimum(xx, W - 1 - xx) / W
ey = np.minimum(yy, H - 1 - yy) / H
edge = np.clip(1 - np.minimum(ex, ey) / 0.09, 0, 1) ** 2
edge *= 0.75 + 0.5 * smooth_noise(32)
img *= (1 - np.clip(edge, 0, 1)[..., None] * np.array([0.45, 0.55, 0.7]))
Image.fromarray(np.clip(img, 0, 255).astype(np.uint8)).save(OUT)
print('ok', OUT)
