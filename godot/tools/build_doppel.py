# Sofakissen (die falsche Mrs. Norris ohne Zauber) → assets/env/doppel.glb
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from benv import *
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "env", "doppel.glb")
N = 28; W, H = 0.23, 0.085
def rand(u): return abs(u) ** 2.2 * (1 if u > 0 else -1)
def umriss(u, v):                      # Ecken spitz nach außen, Seiten leicht eingezogen
    k = 1.0 - 0.085 * (1 - u * u) * abs(v) ** 4; l = 1.0 - 0.085 * (1 - v * v) * abs(u) ** 4
    return u * W * l, v * W * k
def dick(u, v): return H * ((1 - u ** 4) * (1 - v ** 4)) ** 0.42
bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap"); G = {}
for s in (1, -1):
    for i in range(N + 1):
        for j in range(N + 1):
            u, v = i / N * 2 - 1, j / N * 2 - 1; r = i in (0, N) or j in (0, N)
            if s < 0 and r: G[s, i, j] = G[1, i, j]; continue
            x, z = umriss(u, v); d = dick(u, v)
            d *= 1 - 0.16 * math.exp(-((u + 0.1) ** 2 + (v * 1.6) ** 2) * 5) if s > 0 else 0.8      # hier saß wohl eine Katze
            d += 0.004 * math.sin(u * 9 + v * 3) * (1 - u * u) * (1 - v * v)
            G[s, i, j] = bm.verts.new(V(x, H + s * d, z))
for s in (1, -1):
    for i in range(N):
        for j in range(N):
            q = [(i, j), (i, j + 1), (i + 1, j + 1), (i + 1, j)]
            if s < 0: q = q[::-1]
            f = bm.faces.new([G[(s,) + a] for a in q]); f.smooth = True
            for lo, a in zip(f.loops, q): lo[uv].uv = (a[0] / N * 0.46, a[1] / N * 0.46)
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
P = [obj("k", bm, "Stoff_Kariert")]
R = [umriss(t, -1) for t in [i / 12 * 2 - 1 for i in range(12)]] + [umriss(1, t) for t in [i / 12 * 2 - 1 for i in range(12)]] + [umriss(-t, 1) for t in [i / 12 * 2 - 1 for i in range(12)]] + [umriss(-1, -t) for t in [i / 12 * 2 - 1 for i in range(12)]]
Q = [tube("p", [(x, H, z) for x, z in R], 0.0065, "Stoff_Rot", 8, True)]
for sx in (-1, 1):
    for sz in (-1, 1):
        x, z = sx * (W + 0.012), sz * (W + 0.012)
        Q.append(lathe("t", (x, H - 0.012, z), [(0, 0.022), (0.011, 0.018), (0.014, 0.006), (0.009, -0.002), (0.013, -0.012), (0.017, -0.055), (0, -0.058)], "Stoff_Rot", 12))
T = lathe("tt", (0, 0, 0), [(0, 0.022), (0.011, 0.018), (0.014, 0.006), (0.009, -0.002), (0.013, -0.012), (0.017, -0.055), (0, -0.058)], "Stoff_Rot", 12)
a = join(P + Q, "Sofakissen"); T.name = T.data.name = "Troddel"; export(OUT)
