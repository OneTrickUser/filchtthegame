# Kachelbare PBR-Texturen für die Testumgebung: Steinplatten, Mauerquader, Holz
import os, sys
import numpy as np
from PIL import Image

OUT = sys.argv[1] if len(sys.argv) > 1 else "/home/user/filchtthegame/realfilch/assets/tex"
os.makedirs(OUT, exist_ok=True)
R = np.random.default_rng(3)

def pnoise(size, cells, seed, oct=5):
    # periodisches Wertrauschen mit Oktaven
    out = np.zeros((size, size)); amp = 1.0; tot = 0.0
    rng = np.random.default_rng(seed)
    for o in range(oct):
        n = cells * 2 ** o
        g = rng.random((n, n))
        y, x = np.mgrid[0:size, 0:size] * (n / size)
        x0 = np.floor(x).astype(int); y0 = np.floor(y).astype(int)
        fx = x - x0; fy = y - y0
        fx = fx * fx * (3 - 2 * fx); fy = fy * fy * (3 - 2 * fy)
        a = g[y0 % n, x0 % n]; b = g[y0 % n, (x0 + 1) % n]; c = g[(y0 + 1) % n, x0 % n]; d = g[(y0 + 1) % n, (x0 + 1) % n]
        v = (a * (1 - fx) + b * fx) * (1 - fy) + (c * (1 - fx) + d * fx) * fy
        out += v * amp; tot += amp; amp *= 0.5
    return out / tot * 2 - 1

def voronoi(size, n, seed, jitter=0.8):
    rng = np.random.default_rng(seed)
    pts = (np.mgrid[0:n, 0:n].transpose(1, 2, 0) + 0.5 + (rng.random((n, n, 2)) - 0.5) * jitter)  # (gy,gx,[y,x])
    y, x = np.mgrid[0:size, 0:size] * (n / size)
    gy = np.floor(y).astype(int); gx = np.floor(x).astype(int)
    f1 = np.full((size, size), 9.0); f2 = np.full((size, size), 9.0); idx = np.zeros((size, size), int)
    for dy in (-1, 0, 1):
        for dx in (-1, 0, 1):
            cy = gy + dy; cx = gx + dx
            p = pts[cy % n, cx % n]
            py = p[..., 0] + (cy - cy % n); px = p[..., 1] + (cx - cx % n)
            d = np.sqrt((py - y) ** 2 + (px - x) ** 2)
            cid = (cy % n) * n + (cx % n)
            closer = d < f1
            f2 = np.where(closer, f1, np.minimum(f2, d))
            idx = np.where(closer, cid, idx)
            f1 = np.where(closer, d, f1)
    return f1, f2, idx

def normal_from_height(h, s):
    gx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * 0.5 * s
    gy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * 0.5 * s
    n = np.stack([-gx, gy, np.ones_like(h)], 2)
    return n / np.linalg.norm(n, axis=2, keepdims=True)

def save(name, alb, nrm, rough, ao):
    Image.fromarray((np.clip(alb, 0, 1) ** (1 / 1.0) * 255).astype(np.uint8)).save(f"{OUT}/{name}_albedo.png")
    Image.fromarray(((nrm * 0.5 + 0.5) * 255).astype(np.uint8)).save(f"{OUT}/{name}_normal.png")
    orm = np.stack([ao, rough, np.zeros_like(rough)], 2)
    Image.fromarray((np.clip(orm, 0, 1) * 255).astype(np.uint8)).save(f"{OUT}/{name}_orm.png")

def flagstones(size=2048):
    f1, f2, idx = voronoi(size, 6, 1, 0.7)
    edge = f2 - f1
    grout = np.clip(edge / 0.06, 0, 1)
    bevel = np.clip(edge / 0.18, 0, 1) ** 0.6
    rng = np.random.default_rng(5)
    tb = 0.75 + 0.35 * rng.random(36); warm = (rng.random(36) - 0.5) * 0.08
    tint = np.stack([tb + warm, tb, tb - warm], 1)
    big = pnoise(size, 4, 2); mid = pnoise(size, 16, 3); fine = pnoise(size, 64, 4, 3)
    h = bevel * 0.7 + 0.12 * big + 0.08 * mid + 0.04 * fine + rng.random(36)[idx] * 0.1
    h = np.where(grout < 1, h * grout, h)
    base = np.array([0.42, 0.40, 0.37])
    col = base * tint[idx] * (0.85 + 0.15 * big[..., None]) * (0.9 + 0.1 * mid[..., None])
    moss = np.clip((0.15 - edge) / 0.15, 0, 1) * np.clip(pnoise(size, 8, 9) * 1.5 + 0.2, 0, 1)
    col = col * (1 - moss[..., None] * 0.5) + moss[..., None] * 0.5 * np.array([0.18, 0.2, 0.12])
    col *= (0.55 + 0.45 * grout)[..., None]
    rough = 0.75 + 0.15 * mid - 0.25 * np.clip(-big, 0, 1) * grout   # glatter in Mulden (feucht)
    ao = 0.55 + 0.45 * grout
    save("boden", col, normal_from_height(h, 6.0), rough, ao)

def wall(size=2048):
    y, x = np.mgrid[0:size, 0:size] / size
    rows = 8
    rng = np.random.default_rng(8)
    row = np.floor(y * rows).astype(int)
    fy = y * rows - row
    h = np.zeros((size, size)); col = np.zeros((size, size, 3)); idx = np.zeros((size, size), int)
    for r in range(rows):
        n = rng.integers(3, 6)
        cuts = np.sort(rng.random(n - 1)) if n > 1 else np.array([])
        cuts = np.concatenate([[0], cuts, [1]]) + rng.random() * 0.3
        m = row == r
        xs = x[m]
        k = np.searchsorted(cuts, xs, side="right") - 1
        k2 = np.searchsorted(cuts, xs + 1, side="right") - 1
        use = np.where(k < 0, k2, k)
        xx = np.where(k < 0, xs + 1, xs)
        lo = cuts[np.clip(use, 0, len(cuts) - 2)]; hi = cuts[np.clip(use + 1, 0, len(cuts) - 1)]
        dx = np.minimum(xx - lo, hi - xx) * rows
        dy = np.minimum(fy[m], 1 - fy[m])
        e = np.minimum(dx, dy)
        h[m] = np.clip((e - 0.03) / 0.12, 0, 1) ** 0.5
        idx[m] = r * 10 + use
    big = pnoise(size, 4, 12); mid = pnoise(size, 20, 13); fine = pnoise(size, 80, 14, 3)
    r2 = np.random.default_rng(15); tb = 0.72 + 0.4 * r2.random(100); wm = (r2.random(100) - 0.5) * 0.08
    tint = np.stack([tb + wm, tb, tb - wm], 1)
    mortar = h < 0.02
    hh = h * 0.8 + 0.1 * mid + 0.05 * fine + 0.06 * big
    hh[mortar] = 0.02 + 0.02 * fine[mortar]
    base = np.array([0.5, 0.47, 0.42])
    col = base * tint[idx % 100] * (0.85 + 0.15 * big[..., None]) * (0.9 + 0.1 * mid[..., None])
    col[mortar] = np.array([0.36, 0.34, 0.3]) * (0.9 + 0.1 * fine[mortar][:, None])
    dirt = np.clip(1 - y, 0, 1) ** 4 * 0.0 + np.clip(y - 0.6, 0, 1) * 0.6 * np.clip(pnoise(size, 6, 20) + 0.5, 0, 1)
    col *= (1 - dirt[..., None] * 0.5)
    rough = 0.85 + 0.1 * mid
    ao = np.where(mortar, 0.55, 1.0) * (0.9 + 0.1 * h)
    save("mauer", col, normal_from_height(hh, 7.0), rough, ao)

def wood(size=1024):
    y, x = np.mgrid[0:size, 0:size] / size
    n = pnoise(size, 6, 31)
    rings = np.sin((x * 30 + n * 2.0 + pnoise(size, 3, 32) * 1.5) * np.pi * 2) * 0.5 + 0.5
    grain = pnoise(size, 64, 33, 3)
    planks = (np.abs(((x * 4) % 1) - 0.5) > 0.485)
    col = np.array([0.36, 0.24, 0.14]) * (0.7 + 0.3 * rings[..., None]) * (0.9 + 0.1 * grain[..., None])
    col[planks] *= 0.4
    h = rings * 0.3 + grain * 0.2 - planks * 0.8
    save("holz", col, normal_from_height(h, 3.0), 0.7 + 0.1 * grain, np.where(planks, 0.5, 1.0))

flagstones(); wall(); wood()
print("Texturen geschrieben nach", OUT)
