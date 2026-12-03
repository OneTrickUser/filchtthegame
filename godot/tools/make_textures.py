# Erzeugt die Texturen (Farbe + Normal Map) für den Godot-Test.  python3 godot/tools/make_textures.py
import numpy as np
from PIL import Image
import os
OUT = os.path.join(os.path.dirname(__file__), '..', 'textures')
N = 512
rng = np.random.default_rng(7)

def noise(n=N, oct=5, seed=0):
    r = np.random.default_rng(seed)
    out = np.zeros((n, n))
    for o in range(oct):
        s = 4 * 2 ** o
        g = r.random((s + 1, s + 1)); g[-1, :] = g[0, :]; g[:, -1] = g[:, 0]
        x = np.linspace(0, s, n, endpoint=False)
        xi = x.astype(int); xf = x - xi; xf = xf * xf * (3 - 2 * xf)
        a = g[np.ix_(xi, xi)]; b = g[np.ix_(xi, xi + 1)]; c = g[np.ix_(xi + 1, xi)]; d = g[np.ix_(xi + 1, xi + 1)]
        fy = xf[:, None]; fx = xf[None, :]
        out += ((a * (1 - fx) + b * fx) * (1 - fy) + (c * (1 - fx) + d * fx) * fy) / 2 ** o
    return (out - out.min()) / (out.max() - out.min())

def normal_from(h, strength=4.0):
    dx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * strength
    dy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * strength
    nz = np.ones_like(h)
    l = np.sqrt(dx * dx + dy * dy + nz * nz)
    n = np.stack([-dx / l, dy / l, nz / l], -1)  # OpenGL-Konvention (Godot)
    return ((n * 0.5 + 0.5) * 255).astype(np.uint8)

def save(name, col, h, strength=4.0, rough=None):
    Image.fromarray(np.clip(col * 255, 0, 255).astype(np.uint8)).save(f'{OUT}/{name}.png')
    Image.fromarray(normal_from(h, strength)).save(f'{OUT}/{name}_n.png')
    if rough is not None: Image.fromarray(np.clip(rough * 255, 0, 255).astype(np.uint8)).save(f'{OUT}/{name}_r.png')

y, x = np.mgrid[0:N, 0:N]
n1, n2 = noise(seed=1), noise(seed=2, oct=6)

# Ziegel (Läuferverband), London-Braun-Rot mit Ruß
rows = 16; bh = N / rows; bw = bh * 2.6
row = (y // bh).astype(int); off = (row % 2) * bw / 2
col_i = ((x + off) // bw).astype(int)
lx = (x + off) % bw; ly = y % bh
mortar = (lx < 3) | (ly < 3)
bid = row * 97 + col_i * 31
tint = np.random.default_rng(3).random(rows * 97 + 40 * 31 + 100)[bid]
base = np.stack([0.50 + tint * 0.16, 0.27 + tint * 0.08, 0.20 + tint * 0.05], -1)
base *= (0.82 + n2[..., None] * 0.3)
soot = noise(seed=9, oct=3)[..., None]
base *= (1 - soot * 0.35)
mcol = np.array([0.55, 0.52, 0.47]) * (0.8 + n1[..., None] * 0.3)
colr = np.where(mortar[..., None], mcol, base)
h = np.where(mortar, 0.0, 0.7 + n2 * 0.3)
save('brick', colr, h, 3.0, np.where(mortar, 0.95, 0.85 + n1 * 0.1))

# Bahnsteig-Platten (große Steinplatten)
s = N / 4
lx = x % s; ly = y % (s * 0.75)
joint = (lx < 3) | (ly < 3)
pid = (x // s).astype(int) * 7 + (y // (s * 0.75)).astype(int) * 13
pt = np.random.default_rng(5).random(200)[pid]
stone = np.array([0.56, 0.55, 0.52]) * (0.85 + pt[..., None] * 0.15) * (0.78 + n2[..., None] * 0.35)
stone *= 1 - (noise(seed=11, oct=4)[..., None] > 0.72) * 0.12  # Flecken
colr = np.where(joint[..., None], np.array([0.25, 0.24, 0.22]), stone)
h = np.where(joint, 0.0, 0.6 + n2 * 0.4)
save('slab', colr, h, 2.5, np.where(joint, 1.0, 0.75 + n1 * 0.2))

# Holzdielen
pw = N / 6
plank = (x // pw).astype(int)
gap = (x % pw) < 3
grain = np.sin((y / N) * 40 + n1 * 12 + plank * 3.1) * 0.5 + 0.5
pt = np.random.default_rng(8).random(10)[plank]
wood = np.stack([0.42 + pt * 0.1, 0.28 + pt * 0.06, 0.16 + pt * 0.03], -1) * (0.8 + grain[..., None] * 0.25) * (0.85 + n2[..., None] * 0.2)
colr = np.where(gap[..., None], np.array([0.08, 0.06, 0.04]), wood)
h = np.where(gap, 0, 0.6 + grain * 0.15 + n2 * 0.2)
save('wood', colr, h, 2.0, 0.7 + n1 * 0.2)

# Lackiertes Metall (wird im Spiel eingefärbt): fast weiß mit leichter Patina
m = 0.85 + n2 * 0.1 - (noise(seed=21, oct=6) > 0.8) * 0.1
save('paint', np.stack([m, m, m], -1), n2 * 0.3, 1.0, 0.35 + n1 * 0.25)

# Schotter
g = noise(seed=31, oct=7)
stones = (np.sin(x * 0.9 + g * 20) * np.sin(y * 0.9 + g * 17)) * 0.5 + 0.5
gr = np.stack([0.38, 0.35, 0.32]) if False else None
colr = np.stack([0.33 + stones * 0.2, 0.31 + stones * 0.18, 0.28 + stones * 0.16], -1) * (0.7 + g[..., None] * 0.4)
save('gravel', colr, stones * 0.7 + g * 0.3, 5.0, 0.95 + g * 0.05)

# Hallenboden (heller Terrazzo mit Fugen)
s = N / 2
joint = ((x % s) < 2) | ((y % s) < 2)
speck = (np.random.default_rng(4).random((N, N)) > 0.97)
terr = np.array([0.72, 0.69, 0.63]) * (0.9 + n2[..., None] * 0.15)
terr = np.where(speck[..., None], np.array([0.35, 0.33, 0.3]), terr)
colr = np.where(joint[..., None], np.array([0.4, 0.38, 0.35]), terr)
save('terrazzo', colr, np.where(joint, 0, 0.5 + n2 * 0.2), 1.5, np.where(joint, 0.9, 0.35 + n1 * 0.2))
print('ok')
