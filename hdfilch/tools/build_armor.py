"""Plattenrüstung mit Zweihänder (assets/env/ruestung.glb), komplett aus eigenen Flächen gebaut.
Jede Platte ist ein offener Loft mit Rollkante, Nieten und Fingerprints der Schmiede (Grate, Kanneluren).
Koordinaten wie Godot: Y oben, +Z vorne. COLOR_0: R = blanke Kante, G = AO, B = Messing."""
import os, sys, math
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gltf
import bpy
from mathutils import Vector
from mathutils.bvhtree import BVHTree
HERE = os.path.dirname(os.path.abspath(__file__))
v3 = lambda *a: np.array(a, float)
unit = lambda a: a / max(np.linalg.norm(a), 1e-9)
PARTS = []      # (pos, uv, tris, wear, brass, material)
MARK = {}       # Abschnitt -> (von, bis) in PARTS
TEILE = '--teile' in sys.argv   # zerlegbare Fassung (Helm, Brustpanzer, Schild einzeln) fürs Hauptspiel

def add(P, UV, T, wear, brass, mat):
    n = len(P)
    PARTS.append((np.asarray(P, float), np.asarray(UV, float), np.asarray(T, int),
                  np.broadcast_to(wear, (n,)).astype(float), np.broadcast_to(brass, (n,)).astype(float), mat))

def catmull(K, n):
    K = np.asarray(K, float)
    if len(K) == 2:
        t = np.linspace(0, 1, n)[:, None]; return K[0] * (1 - t) + K[1] * t
    Q = np.vstack([2 * K[0] - K[1], K, 2 * K[-1] - K[-2]])
    out = []
    for s in np.linspace(0, len(K) - 1, n):
        i = min(int(s), len(K) - 2); t = s - i
        a, b, c, d = Q[i], Q[i + 1], Q[i + 2], Q[i + 3]
        out.append(0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    return np.array(out)

def tube(path, r, mat="Platte", seg=7, wear=1.0, brass=0.0, closed=False, caps=False):
    path = np.asarray(path, float); n = len(path)
    if closed: d = np.roll(path, -1, 0) - np.roll(path, 1, 0)
    else: d = np.gradient(path, axis=0)
    r = np.broadcast_to(r, (n,))
    up = v3(0.13, 0.31, 0.94); prev = None
    P, UV, T = [], [], []; L = 0
    for i in range(n):
        t = unit(d[i])
        a = unit(np.cross(t, up)) if prev is None else unit(prev - t * (prev @ t))
        prev = a; b = np.cross(t, a)
        if i: L += np.linalg.norm(path[i] - path[i - 1])
        for k in range(seg + 1):
            g = 2 * math.pi * k / seg
            P.append(path[i] + (a * math.cos(g) + b * math.sin(g)) * r[i]); UV.append((k / seg * 2 * math.pi * r[i], L))
    m = n if closed else n - 1; w = seg + 1
    for i in range(m):
        j = (i + 1) % n
        for k in range(seg):
            A, B, C, D = i * w + k, i * w + k + 1, j * w + k + 1, j * w + k
            T += [(A, B, C), (A, C, D)]
    add(P, UV, T, wear, brass, mat)

def ball(c, r, brass=0.0, wear=0.8, flat=None, seg=10, mat="Platte"):
    # Niete/Knauf; flat = (Normale, Faktor)
    P, UV, T = [], [], []
    for i in range(seg // 2 + 1):
        a = math.pi * i / (seg // 2)
        for k in range(seg + 1):
            b = 2 * math.pi * k / seg
            q = v3(math.sin(a) * math.cos(b), math.cos(a), math.sin(a) * math.sin(b)) * r
            if flat is not None:
                nn = unit(np.asarray(flat[0], float)); q = q - nn * (q @ nn) * (1 - flat[1])
            P.append(np.asarray(c) + q); UV.append((b * r, a * r))
    w = seg + 1
    for i in range(seg // 2):
        for k in range(seg):
            A, B, C, D = i * w + k, i * w + k + 1, (i + 1) * w + k + 1, (i + 1) * w + k
            T += [(A, B, C), (A, C, D)]
    add(P, UV, T, wear, brass, mat)

def plate(A, B, front, prof, a0, a1, keel=0.0, kw=0.16, nu=40, nv=12, flute=None, lo=None, hi=None, bead=0.0032,
          rivets=(), brass_edge=False, exp=1.0, mat="Platte", bow=(0, 0)):
    """Platte zwischen A (s=0) und B (s=1). prof: (s, seitlich, vorn, hinten). Winkel 0 = front, in Grad.
    lo/hi: Versatz der Kante bei s=0/s=1 als Funktion des Winkels (rad). flute(t, s) -> Höhe."""
    A, B = np.asarray(A, float), np.asarray(B, float)
    L = np.linalg.norm(B - A); d = (B - A) / L
    f = np.asarray(front, float); f = unit(f - d * (f @ d)); s_ = np.cross(d, f) * -1
    pr = catmull(prof, 40)
    a0, a1 = math.radians(a0), math.radians(a1); full = abs(a1 - a0) > 2 * math.pi - 1e-3
    G = np.zeros((nv, nu, 3)); UV = np.zeros((nv, nu, 2)); W = np.zeros((nv, nu))
    for i in range(nv):
        for j in range(nu):
            t = a0 + (a1 - a0) * j / (nu - 1); v = i / (nv - 1)
            sl = lo(t) if lo else 0.0; sh = 1.0 + (hi(t) if hi else 0.0)
            s = sl + (sh - sl) * v; q = np.clip(s, pr[0, 0], pr[-1, 0])
            rs, rf, rb = (np.interp(q, pr[:, 0], pr[:, c]) for c in (1, 2, 3))
            ct, st = math.cos(t), math.sin(t)
            x = rs * math.copysign(abs(st) ** exp, st); z = (rf if ct > 0 else rb) * math.copysign(abs(ct) ** exp, ct)
            tt = math.atan2(st, ct); kk = keel(s) if callable(keel) else keel
            h = kk * math.exp(-(tt / kw) ** 2) + (flute(tt, s) if flute else 0.0)
            z += h * ct; x += h * st
            bw = 4 * s * (1 - s)
            G[i, j] = A + d * L * s + s_ * (x + bow[0] * bw) + f * (z + bow[1] * bw)
            UV[i, j] = (t * (rs + rf) / 2, s * L)
            e = min(v * L, (1 - v) * L, 9 if full else min(j, nu - 1 - j) / (nu - 1) * (a1 - a0) * rs)
            W[i, j] = math.exp(-e / 0.008) * 0.8 + 0.55 * min(1.0, abs(h) / 0.012)
    T = []
    for i in range(nv - 1):
        for j in range(nu - 1):
            a, b, c, e = i * nu + j, i * nu + j + 1, (i + 1) * nu + j + 1, (i + 1) * nu + j
            T += [(a, b, c), (a, c, e)]
    add(G.reshape(-1, 3), UV.reshape(-1, 2), T, np.clip(W.reshape(-1), 0, 1), 0.0, mat)
    if bead:
        be = 1.0 if brass_edge else 0.0
        if full:
            tube(G[0, :-1], bead, closed=True, brass=be); tube(G[-1, :-1], bead, closed=True, brass=be)
        else:
            loop = np.vstack([G[0], G[1:, -1], G[-1, ::-1][1:], G[::-1, 0][1:-1]])
            tube(loop, bead, closed=True, brass=be)
    for (ang, s) in rivets:
        j = (math.radians(ang) - a0) / (a1 - a0) * (nu - 1); i = s * (nv - 1)
        i0, j0 = int(np.clip(i, 1, nv - 2)), int(np.clip(round(j), 1, nu - 2))
        n = unit(np.cross(G[i0, j0 + 1] - G[i0, j0 - 1], G[i0 + 1, j0] - G[i0 - 1, j0]))
        ax = A + d * ((G[i0, j0] - A) @ d)
        if n @ (G[i0, j0] - ax) < 0: n = -n
        ball(G[i0, j0] + n * 0.001, 0.0062, brass=1.0, flat=(n, 0.55))
    return G

def mirror_since(k):
    for P, UV, T, w, b, m in PARTS[k:]:
        PARTS.append((P * v3(-1, 1, 1), UV.copy(), T[:, ::-1].copy(), w.copy(), b.copy(), m))

UP, F = v3(0, 1, 0), v3(0, 0, 1)
def body(y0, y1, prof, a0, a1, z=0.0, **k):
    # prof in echten Höhen
    pr = [((y - y0) / (y1 - y0), a, b, c) for y, a, b, c in prof]
    return plate((0, y0, z), (0, y1, z), F, pr, a0, a1, **k)

# ---------------- Unterkleid: Kettengeflecht ----------------
MARK['Unterkleid: Kettengeflecht'] = len(PARTS)
def mail(path, r, seg=22):
    tube(path, r, mat="Kette", seg=seg, wear=0.0)
body(0.60, 1.0, [(0.60, .21, .165, .16), (0.75, .195, .15, .15), (0.9, .172, .13, .135), (1.0, .14, .105, .11)], -180, 180, nu=64, nv=20, bead=0.003, mat="Kette",
     flute=lambda t, s: 0.008 * math.sin(t * 9) * (1 - s), lo=lambda t: 0.02 * math.sin(t * 9))
body(1.0, 1.5, [(1.0, .135, .10, .10), (1.3, .17, .13, .12), (1.44, .13, .09, .09), (1.5, .07, .065, .07)], -180, 180, nu=48, nv=16, bead=0, mat="Kette")

# ---------------- Brust / Rücken ----------------
MARK['Brust / Rücken'] = len(PARTS)
fan = lambda t, s: 0.0042 * max(0, math.cos(t * 11)) ** 3 * math.exp(-((s - 0.12) / 0.26) ** 2) * (abs(t) < 1.25) * (abs(t) > 0.18)
body(1.015, 1.465, [(1.015, .148, .118, .1), (1.07, .158, .137, .1), (1.18, .183, .172, .1), (1.29, .193, .176, .1), (1.38, .178, .150, .1), (1.44, .142, .112, .1), (1.465, .118, .098, .1)],
     -86, 86, keel=lambda s: 0.016 * (1 - 0.6 * s), kw=0.10, nu=72, nv=34, flute=fan, bead=0.0045, brass_edge=True,
     hi=lambda t: 0.05 * abs(math.sin(t)) ** 3, rivets=[(-80, .3), (80, .3), (-80, .6), (80, .6)])
# Plackart (zweite Lage, spitz zulaufend)
body(1.012, 1.30, [(1.012, .154, .124, .1), (1.07, .165, .1445, .1), (1.18, .190, .1800, .1), (1.30, .201, .1850, .1)], -84, 84, keel=lambda s: 0.0165 * (1 - 0.4 * s), kw=0.10, nu=72, nv=20,
     flute=lambda t, s: fan(t, s * 0.63), hi=lambda t: -0.62 * min(1, abs(t) / 1.3) ** 0.8 + 0.02, bead=0.0036, rivets=[(0, .9)])
body(1.015, 1.465, [(1.015, .148, .1, .118), (1.12, .165, .1, .135), (1.3, .19, .1, .155), (1.4, .172, .1, .135), (1.465, .118, .1, .098)], 94, 266, nu=56, nv=24, bead=0.004,
     flute=lambda t, s: 0.003 * math.cos(t * 10) ** 4 * (1 - s))
# Riemen an den Seiten
for sx in (-1, 1):
    for y in (1.12, 1.27):
        w = 0.178 if y < 1.2 else 0.198
        tube([v3(sx * w * 0.985, y, 0.03), v3(sx * w * 1.03, y, 0.0), v3(sx * w * 0.985, y, -0.03)], 0.007, mat="Leder", seg=6, wear=0)
# Bauchreifen
for i in range(4):
    yt = 1.035 - i * 0.052; yb = yt - 0.072; r = 0.0 + i * 0.0135
    body(yb, yt, [(yb, .170 + r, .142 + r * .9, .138 + r * .8), (yt - .02, .156 + r, .128 + r * .9, .124 + r * .8), (yt, .150 + r, .122 + r * .9, .119 + r * .8)], -180, 180,
         keel=0.008, kw=0.1, nu=72, nv=8, bead=0.0036, lo=lambda t: -0.10 * math.exp(-(t / 0.5) ** 2), rivets=[(-62, .35), (62, .35), (-118, .35), (118, .35)])
# Gürtel
body(1.018, 1.046, [(1.018, .160, .131, .126), (1.046, .157, .128, .123)], -180, 180, nu=64, nv=4, bead=0.0022, mat="Leder")
tube([v3(x, y, .139) for x, y in ((-.02, 1.014), (.02, 1.014), (.02, 1.05), (-.02, 1.05))], 0.0035, brass=1, closed=True)

# ---------------- Kragen (Halsberge) ----------------
MARK['Kragen (Halsberge)'] = len(PARTS)
for i in range(3):
    y0 = 1.448 + i * 0.026
    body(y0, y0 + .036, [(y0, .121 - i * .017, .116 - i * .014, .108 - i * .012), (y0 + .036, .100 - i * .015, .092 - i * .011, .094 - i * .012)], -180, 180, nu=56, nv=6, bead=0.003, keel=0.006, kw=.12,
         brass_edge=(i == 0))

# ---------------- Helm (Armet mit Spitzvisier) ----------------
MARK['Helm (Armet mit Spitzvisier)'] = len(PARTS)
SK = [(1.50, .082, .088, .100), (1.55, .094, .100, .114), (1.62, .101, .110, .124), (1.70, .102, .113, .126), (1.76, .092, .103, .114), (1.805, .068, .078, .086), (1.832, .032, .038, .042), (1.838, .004, .005, .005)]
body(1.50, 1.838, SK, 62, 298, nu=60, nv=40, bead=0.003)
body(1.74, 1.838, [(y, a, b, c) for y, a, b, c in ((1.74, .097, .108, .119), (1.76, .092, .103, .114), (1.805, .068, .078, .086), (1.832, .032, .038, .042), (1.838, .004, .005, .005))], -64, 64, nu=32, nv=16, bead=0)
# Kamm
comb = []
for a in np.linspace(-0.35, 3.75, 40):
    y = 1.70 + .150 * math.sin(a); z = -0.004 + (.118 if math.cos(a) > 0 else .131) * math.cos(a)
    comb.append((y, z))
P, UV, T = [], [], []
for i, (y, z) in enumerate(comb):
    o = unit(v3(0, y - 1.70, z)); h = 0.016 * math.sin(math.pi * i / 39) ** 0.5
    for x, k in ((-.006, 0), (-.0022, 1), (.0022, 1), (.006, 0)):
        P.append(v3(x, y, z) + o * (h * k - 0.012 * (1 - k))); UV.append((x, i * .01))
for i in range(39):
    for k in range(3):
        a = i * 4 + k; T += [(a, a + 1, a + 5), (a, a + 5, a + 4)]
add(P, UV, T, 0.7, 0, "Platte")
tube([v3(0, y, z) + unit(v3(0, y - 1.70, z)) * 0.016 * math.sin(math.pi * i / 39) ** 0.5 for i, (y, z) in enumerate(comb)], .0028)
# dunkles Innere hinter dem Sehschlitz
body(1.58, 1.76, [(1.58, .09, .098, .09), (1.76, .088, .096, .09)], -80, 80, nu=20, nv=4, bead=0, mat="Dunkel")
# Stirnplatte
body(1.712, 1.79, [(1.712, .1065, .1235, .1), (1.75, .1005, .1145, .1), (1.79, .083, .094, .1)], -78, 78, keel=.006, kw=.12, nu=44, nv=10, bead=.0034, lo=lambda t: 0.10 * abs(math.sin(t)), brass_edge=True, rivets=[(-40, .5), (40, .5)])
# Spitzvisier
VI = [(1.585, .101, .118, .1), (1.615, .106, .142, .1), (1.645, .1075, .166, .1), (1.668, .1075, .160, .1), (1.698, .1065, .134, .1)]
body(1.585, 1.698, VI, -84, 84, keel=.026, kw=.30, nu=64, nv=26, bead=.0036, hi=lambda t: -0.06 * abs(math.sin(t)))
def surf(prof, y, ang, keel=.026, kw=.30):
    pr = catmull(prof, 60); rs, rf = np.interp(y, pr[:, 0], pr[:, 1]), np.interp(y, pr[:, 0], pr[:, 2]); t = math.radians(ang)
    h = keel * math.exp(-(t / kw) ** 2); return v3((rs + h) * math.sin(t), y, rf * math.cos(t) + h * math.cos(t))
for sx in (-1, 1):          # Atemlöcher als Schlitze
    for i in range(5):
        for r_, (y0, y1) in enumerate(((1.597, 1.617), (1.627, 1.645))):
            a = sx * (15 + i * 9 + r_ * 3)
            tube([surf(VI, y0 + (y1 - y0) * k / 4, a) for k in range(5)], [.0012, .0032, .0036, .0032, .0012], mat="Dunkel", seg=6, wear=0)
# Kinnreff
body(1.492, 1.605, [(1.492, .092, .100, .1), (1.53, .099, .113, .1), (1.57, .1045, .130, .1), (1.605, .1055, .137, .1)], -88, 88, keel=.014, kw=.22, nu=52, nv=14, bead=.0036, brass_edge=True, rivets=[(-70, .5), (70, .5)])
for sx in (-1, 1):          # Drehpunkte
    c = v3(sx * .108, 1.695, .012)
    ball(c, .0165, brass=1, flat=((1, 0, 0), .32), seg=16); ball(c + v3(sx * .005, 0, 0), .007, flat=((1, 0, 0), .6))

# ---------------- rechte Körperhälfte, dann gespiegelt ----------------
MARK['rechte Körperhälfte, dann gespiegelt'] = len(PARTS)
K = len(PARTS)
SH, EL, WR = v3(.205, 1.405, -.005), v3(.292, 1.165, .01), v3(.105, 1.075, .235)
mail([SH + v3(-.03, -.01, 0), SH + v3(0, -.03, 0), (SH + EL) / 2, EL, (EL + WR) / 2, WR], [.040, .046, .047, .044, .036, .030])
out = unit(v3(.75, .62, 0))
# Schulter: Kugelplatte + Geschübe
N0, N1 = v3(.125, 1.462, -.004), v3(.262, 1.262, .002)
ax = N1 - N0
plate(N0, N0 + ax * .62, out, [(0, .062, .024, .06), (.25, .088, .052, .06), (.6, .100, .070, .07), (1, .099, .071, .07)], -118, 118, keel=.007, kw=.12, nu=56, nv=18, bead=.0042, brass_edge=True,
      flute=lambda t, s: 0.003 * max(0, math.cos(t * 7)) ** 3 * math.sin(math.pi * min(1, s * 1.1)), rivets=[(-95, .8), (95, .8)])
for i in range(3):
    a = .54 + i * .15
    plate(N0 + ax * a, N0 + ax * (a + .22), out, [(0, .097 - i * .008, .068 - i * .004, .06), (1, .0955 - i * .009, .0675 - i * .005, .06)], -108, 108, keel=.006, kw=.12, nu=44, nv=6, bead=.0034, rivets=[(-88, .5), (88, .5)])
ball(N0 + v3(.005, .025, .055), .012, brass=1, flat=((0, .5, 1), .4), seg=14)
# Oberarm
ua = EL - SH
plate(SH + ua * .42, SH + ua * .90, (1, .1, .25), [(0, .060, .060, .058), (.5, .058, .059, .056), (1, .052, .053, .052)], -170, 170, nu=44, nv=8, bead=.003, keel=.003)
# Ellbogenkachel mit Muschel
fd = unit(v3(.75, -.12, -.65))
plate(EL + unit(ua) * -.055, EL + unit(ua) * .055, fd, [(0, .050, .048, .04), (.3, .060, .064, .04), (.5, .064, .078, .04), (.7, .060, .064, .04), (1, .050, .048, .04)], -105, 105, keel=lambda s: .012 * math.sin(math.pi * np.clip(s, 0, 1)), kw=.2, nu=44, nv=16, bead=.0032)
wing = unit(v3(.45, .1, .9)); wu = unit(v3(-.2, 1, -.1)); wn = unit(np.cross(wu, wing)); 
P, UV, T, W = [], [], [], []
for i in range(9):
    for j in range(25):
        a = 2 * math.pi * j / 24; r = i / 8
        rad = .052 * (1 + .10 * math.cos(a * 6)) * (1.15 if math.cos(a) > 0 else .8)
        q = EL + v3(.012, 0, .028) + wn * (.046 + .010 * r * r + .004 * r * math.cos(a * 6)) * np.sign(wn[0] or 1) + wing * rad * r * math.cos(a) + wu * rad * r * math.sin(a)
        P.append(q); UV.append((a * .03, r * .05)); W.append(.2 + .7 * r ** 6)
for i in range(8):
    for j in range(24):
        a = i * 25 + j; T += [(a, a + 1, a + 26), (a, a + 26, a + 25)]
add(P, UV, T, W, 0, "Platte"); tube(P[8 * 25:8 * 25 + 24], .003, closed=True, brass=1); ball(P[0], .010, brass=1, flat=(wn, .45), seg=12)
# Unterarm + Stulpe
fa = WR - EL
plate(EL + fa * .16, EL + fa * .80, (.6, .7, .2), [(0, .049, .050, .049), (.3, .053, .054, .052), (.7, .044, .045, .044), (1, .037, .037, .037)], -178, 178, nu=44, nv=14, bead=.003, keel=.004, kw=.14, rivets=[(-150, .3), (150, .3), (-150, .7), (150, .7)])
plate(EL + fa * .60, EL + fa * 1.0, (.6, .7, .2), [(0, .066, .066, .064), (.4, .053, .053, .052), (1, .039, .037, .037)], -180, 180, nu=44, nv=12, bead=.0036, brass_edge=True, keel=.005, kw=.14, lo=lambda t: -.16 * math.exp(-(t / .5) ** 2),
      flute=lambda t, s: .0025 * max(0, math.cos(t * 8)) ** 2 * (1 - s))
# Bein
HI, KN, AN = v3(.098, .90, 0), v3(.122, .505, .015), v3(.135, .095, -.02)
mail([HI, HI + (KN - HI) * .5, KN, KN + (AN - KN) * .5, AN, AN + v3(0, -.05, .01)], [.082, .074, .055, .049, .038, .038])
# Beintasche
plate(v3(.108, .868, .055), v3(.128, .60, .070), (.28, 0, 1), [(0, .098, .092, .09), (.5, .100, .092, .09), (1, .092, .082, .08)], -62, 62, keel=.012, kw=.13, nu=44, nv=20, bead=.0042, brass_edge=True,
      hi=lambda t: .06 - .22 * min(1, abs(t) / 1.05) ** 1.5, flute=lambda t, s: .0035 * max(0, math.cos(t * 9)) ** 3 * (s > .1) * math.sin(math.pi * min(1, s)), rivets=[(-48, .1), (48, .1), (0, .1)])
# Diechling
plate(HI + (KN - HI) * .30, HI + (KN - HI) * .90, (.15, 0, 1), [(0, .088, .090, .08), (.5, .081, .084, .078), (1, .066, .068, .066)], -125, 125, keel=.007, kw=.12, nu=48, nv=14, bead=.0034, rivets=[(-110, .2), (110, .2), (-110, .8), (110, .8)])
# Kniekachel
plate(KN + v3(0, .085, 0), KN + v3(0, -.085, 0), (.08, 0, 1), [(0, .066, .066, .06), (.3, .070, .080, .06), (.5, .073, .094, .06), (.7, .068, .078, .06), (1, .060, .062, .06)], -112, 112, keel=lambda s: .015 * math.sin(math.pi * np.clip(s, 0, 1)), kw=.15, nu=48, nv=18, bead=.0036, rivets=[(-92, .25), (92, .25), (-92, .75), (92, .75)])
for y0, y1, r in ((.115, .065, .070), (-.065, -.118, .0665)):
    plate(KN + v3(0, y0, 0), KN + v3(0, y1, 0), (.08, 0, 1), [(0, r + .001, r + .004, .06), (1, r, r + .003, .06)], -108, 108, keel=.009, kw=.13, nu=40, nv=5, bead=.003)
c0 = KN + v3(.066, 0, -.008)
P, UV, T, W = [], [], [], []
for i in range(8):
    for j in range(25):
        a = 2 * math.pi * j / 24; r = i / 7; rad = .054 * (1 + .12 * math.cos(a * 5)) * (1.1 if math.cos(a) < 0 else .8)
        P.append(c0 + v3(.004 + .012 * r * r + .004 * r * math.cos(a * 5), rad * r * math.sin(a), rad * r * math.cos(a))); UV.append((a * .03, r * .05)); W.append(.2 + .7 * r ** 6)
for i in range(7):
    for j in range(24):
        a = i * 25 + j; T += [(a, a + 1, a + 26), (a, a + 26, a + 25)]
add(P, UV, T, W, 0, "Platte"); tube(P[7 * 25:7 * 25 + 24], .003, closed=True, brass=1); ball(P[0], .010, brass=1, flat=((1, 0, 0), .45), seg=12)
# Beinröhre
sb = AN - KN
plate(KN + sb * .20, KN + sb * .97, (.1, 0, 1), [(0, .061, .062, .060), (.25, .066, .064, .074), (.55, .058, .058, .062), (.85, .046, .048, .048), (1, .050, .053, .052)], -180, 180, keel=.009, kw=.11, nu=56, nv=22, bead=.0036, rivets=[(-92, .15), (92, .15), (-92, .85), (92, .85)])
# Schuh: Geschübe
ft = unit(v3(.22, 0, 1)); FT = v3(AN[0], 0, AN[2])
for i in range(7):
    z0 = -.035 + i * .036; h = np.interp(z0, [-.05, .02, .1, .2], [.105, .100, .066, .040]); h1 = np.interp(z0 + .045, [-.05, .02, .1, .2], [.103, .092, .058, .034]); w0 = .047 + .006 * math.sin(i / 6 * math.pi) - (.010 if i == 6 else 0)
    plate(FT + ft * z0, FT + ft * (z0 + .048), UP, [(0, w0 + .001, h + .002, .01), (1, w0 - .002, h1, .01)], -92, 92, keel=.005, kw=.16, nu=32, nv=5, bead=.0028, rivets=[(-72, .5), (72, .5)] if i < 6 else [])
plate(FT + ft * .205, FT + ft * .285, UP, [(0, .044, .036, .01), (.6, .030, .025, .01), (1, .003, .010, .01)], -92, 92, keel=.004, kw=.2, nu=32, nv=10, bead=.003)
plate(FT + ft * -.075, FT + ft * -.02, UP, [(0, .030, .085, .01), (.4, .044, .105, .01), (1, .049, .108, .01)], -92, 92, nu=32, nv=6, bead=.003)
sole = [FT + ft * a + v3(b, .006, 0) for a, b in ((-.07, 0), (-.05, .035), (.05, .045), (.17, .043), (.27, 0), (.17, -.040), (.05, -.043), (-.05, -.035))]
tube(catmull(sole + [sole[0]], 40)[:-1], .007, mat="Leder", closed=True, wear=0)
mirror_since(K)

# ---------------- Hände am Griff ----------------
MARK['Hände am Griff'] = len(PARTS)
GX, GZ = 0.0, .262
def hand(sx, yc):
    wr = WR * v3(sx, 1, 1); pal = v3(sx * .040, yc, GZ - .012)
    # Handrücken: drei Geschübe vom Handgelenk zum Griff
    d_ = pal - wr
    for i in range(3):
        plate(wr + d_ * (i * .30 - .05), wr + d_ * (i * .30 + .36), (sx * .55, .35, .7), [(0, .043, .030 - i * .002, .03), (1, .044, .029 - i * .002, .028)], -95, 95, nu=26, nv=5, bead=.0026, rivets=[(-70, .5), (70, .5)])
    mail([wr, pal], [.030, .030], 14)
    for f_ in range(4):         # Finger um den Griff
        y = yc + .036 - f_ * .0235; rr = .0275
        for seg_ in range(4):
            a0 = 0.15 + seg_ * .72; pts = []
            for k in range(6):
                a = a0 + .86 * k / 5
                pts.append(v3(GX + sx * rr * math.cos(a) * 1.05, y - .004 * math.sin(a), GZ + rr * math.sin(a)))
            tube(pts, [.0112, .0126, .0122, .0118, .0112, .0088], seg=9, wear=.25)
            tube([pts[0] + (pts[0] - v3(GX, pts[0][1], GZ)) * .02 + v3(0, .0115 * math.cos(b), 0) + unit(pts[0] - v3(GX, pts[0][1], GZ)) * .0118 * math.sin(b) for b in np.linspace(0, math.pi, 7)], .0016)
    th = [pal + v3(sx * -.004, .026, .012), pal + v3(sx * -.018, .040, .028), v3(GX - sx * .004, yc + .046, GZ + .030), v3(GX - sx * .022, yc + .042, GZ + .022)]
    tube(catmull(th, 12), np.interp(np.arange(12), [0, 6, 11], [.0145, .0135, .010]), seg=10, wear=.25)
    ball(th[-1], .010, wear=.4, seg=10)
hand(1, 1.150); hand(-1, 1.050)

# ---------------- Zweihänder ----------------
MARK['Zweihänder'] = len(PARTS)
def blade(y0, y1):
    P, UV, T, W = [], [], [], []
    ys = list(np.linspace(y0, y1, 24)); n = len(ys)
    for i, y in enumerate(ys):
        s = (y - y0) / (y1 - y0); w = .0265 + .006 * s if s > .08 else .0295 * (s / .08) ** .7 + .0005; t = .0058
        sec = [(-w, 0, 1), (-w * .72, t * .62, .5), (-w * .26, t, .3), (-w * .14, t * .45, .0), (w * .14, t * .45, .0), (w * .26, t, .3), (w * .72, t * .62, .5), (w, 0, 1), (w * .72, -t * .62, .5), (w * .26, -t, .3), (w * .14, -t * .45, 0), (-w * .14, -t * .45, 0), (-w * .26, -t, .3), (-w * .72, -t * .62, .5)]
        for x, z, e in sec: P.append((GX + x, y, GZ + z)); UV.append((x, y)); W.append(e)
    m = 14
    for i in range(n - 1):
        for k in range(m):
            a, b = i * m + k, i * m + (k + 1) % m; T += [(a, b, b + m), (a, b + m, a + m)]
    add(P, UV, T, W, 0, "Platte")
blade(.012, .985)
tube(catmull([v3(-.165, 1.012, GZ), v3(-.12, .994, GZ), v3(0, .990, GZ), v3(.12, .994, GZ), v3(.165, 1.012, GZ)], 30), np.interp(np.arange(30), [0, 3, 14.5, 26, 29], [.013, .0085, .0135, .0085, .013]), seg=12, wear=.5, brass=0)
for sx in (-1, 1): ball(v3(sx * .168, 1.013, GZ), .0165, brass=1, seg=14)
tube([v3(0, y, GZ) for y in np.linspace(.99, 1.215, 30)], [.0165 + .0014 * (i % 2) for i in range(30)], mat="Leder", seg=14, wear=0)
ball(v3(0, 1.238, GZ), .030, flat=((0, 0, 1), .62), seg=20, wear=.5); ball(v3(0, 1.238, GZ + .017), .013, brass=1, flat=((0, 0, 1), .4), seg=14); ball(v3(0, 1.238, GZ - .017), .013, brass=1, flat=((0, 0, 1), .4), seg=14)

if TEILE:                      # Holzständer im Inneren: bleibt stehen, wenn die Rüstung auseinanderfällt
    MARK["Staender"] = len(PARTS)
    tube([v3(0, y, 0) for y in np.linspace(.62, 1.47, 8)], .021, mat="Leder", seg=12, wear=0); ball(v3(0, 1.475, 0), .034, mat="Leder", seg=14, wear=0)
    tube([v3(x, 1.385 - abs(x) * .12, 0) for x in np.linspace(-.13, .13, 8)], .017, mat="Leder", seg=10, wear=0)
    tube([v3(x, .97, 0) for x in np.linspace(-.12, .12, 6)], .015, mat="Leder", seg=10, wear=0)
MARK["ende"] = len(PARTS)
if TEILE:
    # Wappenschild, lehnt vorn am linken Bein
    P, UV, T, W, BR = [], [], [], [], []; nu_, nv_ = 20, 26
    def rim(t):      # halbe Breite über die Höhe (t 0 = Spitze, 1 = oben)
        return .235 * (1 - (1 - min(1, t / .72)) ** 2.3)
    for i in range(nv_ + 1):
        t = i / nv_
        for j in range(nu_ + 1):
            u = j / nu_ * 2 - 1; w_ = max(rim(t), .004); x = u * w_; y = t * .62 + .02 * (1 - abs(u)) * (t > .98); z = .055 * (1 - (x / .24) ** 2) - .012
            cross = abs(x) < .024 or abs(y - .40) < .024
            P.append(v3(x, y, z + (.004 if cross else 0))); UV.append((x, y)); W.append(.15 + .8 * (abs(u) > .97 or t > .98 or t < .02)); BR.append(1.0 if cross else 0.0)
    for i in range(nv_):
        for j in range(nu_):
            a_ = i * (nu_ + 1) + j; T += [(a_, a_ + 1, a_ + nu_ + 2), (a_, a_ + nu_ + 2, a_ + nu_ + 1)]
    add(P, UV, T, W, BR, "Platte")
    ring = [P[i * (nu_ + 1)] for i in range(nv_ + 1)] + [P[nv_ * (nu_ + 1) + j] for j in range(1, nu_ + 1)] + [P[i * (nu_ + 1) + nu_] for i in range(nv_ - 1, 0, -1)]
    tube(ring, .007, closed=True, brass=1); ball(v3(0, .40, .062), .03, brass=1, flat=((0, 0, 1), .6), seg=18)
    for sx in (-1, 1):
        for y in (.2, .54): ball(v3(sx * rim(y / .62) * .82, y, .055 * (1 - (rim(y / .62) * .82 / .24) ** 2) - .008), .008, brass=1, flat=((0, 0, 1), .6))
    MARK["Schild"] = MARK["ende"]; MARK["ende"] = len(PARTS)
def sektion(i):
    last = "Rest"
    for k, v in sorted(MARK.items(), key=lambda q: q[1]):
        if v <= i: last = k
    if last.startswith("Zweih"): return "sword"
    c = PARTS[i][0].mean(0)
    if last.startswith("Unterkleid") and c[1] > 1.05: return "chest"      # Kettenhemd fällt mit dem Panzer
    if last.startswith("Hände"):       # erst die rechte, dann die linke Hand
        h0 = MARK["Hände am Griff"]; return "arm_l" if i < h0 + (MARK["Zweihänder"] - h0) // 2 else "arm_r"
    if last.startswith("rechte") and c[1] > 1.0: return "arm_l" if c[0] > 0 else "arm_r"
    return "helm" if last.startswith("Helm") else "chest" if last in CHEST else "shield" if last == "Schild" else "Rest"
CHEST = [h for h in MARK if "Brust" in h or "Rücken" in h or "Kragen" in h or "Bauch" in h or "Harnisch" in h]
# ================= Ausgabe =================
allP, allT, off = [], [], 0
for P, UV, T, w, b, m in PARTS:
    allP.append(P); allT.append(T + off); off += len(P)
AP, AT = np.vstack(allP), np.vstack(allT)
bvh = BVHTree.FromPolygons([Vector(p) for p in AP], [tuple(t) for t in AT.tolist()], epsilon=0.0)
rng = np.random.default_rng(3); DIR = rng.normal(size=(20, 3)); DIR /= np.linalg.norm(DIR, axis=1)[:, None]
g = gltf.GLB(); prims = []; MATI = {}; SPLIT = {}
CTR = lambda p: v3(0, np.clip(p[1], .3, 1.7), 0)
SECS = ("Rest", "helm", "chest", "shield", "arm_l", "arm_r", "sword") if TEILE else ("alles",)
for sec, mat in [(a_, b_) for a_ in SECS for b_ in ("Platte", "Kette", "Leder", "Dunkel")]:
    ps = [q for i, q in enumerate(PARTS) if q[5] == mat and (not TEILE or sektion(i) == sec)]
    if not ps: continue
    Ps, Ns, Us, Cs, Is, o = [], [], [], [], [], 0
    for P, UV, T, w, b, _ in ps:
        fn = np.cross(P[T[:, 1]] - P[T[:, 0]], P[T[:, 2]] - P[T[:, 0]]); N = np.zeros_like(P)
        for k in range(3): np.add.at(N, T[:, k], fn)
        # Nahtpunkte (gleiche Position) teilen die Normale
        key = np.unique(np.round(P, 6), axis=0, return_inverse=True)[1].reshape(-1); S = np.zeros((key.max() + 1, 3)); np.add.at(S, key, N); N = S[key]
        N /= np.maximum(np.linalg.norm(N, axis=1), 1e-12)[:, None]
        # nach außen drehen: Mehrheit der Normalen zeigt vom Schwerpunkt weg
        c = P.mean(0) if len(P) < 600 else np.array([P[:, 0].mean(), P[:, 1].mean(), P[:, 2].mean()])
        hits = 0
        for i in rng.choice(len(P), min(24, len(P)), replace=False):
            a = bvh.ray_cast(Vector(P[i] + N[i] * .002), Vector(N[i]), .4)[0]; b_ = bvh.ray_cast(Vector(P[i] - N[i] * .002), Vector(-N[i]), .4)[0]
            hits += (a is not None) - (b_ is not None)
        if hits > 0 or (hits == 0 and ((P - c) * N).sum() < 0): N = -N; T = T[:, ::-1]
        ao = np.zeros(len(P))
        for i in range(len(P)):
            n = Vector(N[i]); o_ = Vector(P[i]) + n * .0022; h = 0
            for d in DIR:
                dv = Vector(d)
                if dv.dot(n) < 0: dv = -dv
                r_ = bvh.ray_cast(o_, dv, .16)
                if r_[0] is not None: h += 1 - (r_[3] / .16) ** .5 * .6
            ao[i] = 1 - h / len(DIR)
        Ps.append(P); Ns.append(N); Us.append(UV); Is.append(T + o); o += len(P)
        Cs.append(np.stack([w, ao, b, np.ones(len(P))], 1))
    mi = MATI[mat] if mat in MATI else g.material({"name": mat, "doubleSided": True, "pbrMetallicRoughness": {"baseColorFactor": [.6, .6, .62, 1], "metallicFactor": 1.0, "roughnessFactor": .35}})
    MATI[mat] = mi; prims = SPLIT.setdefault(sec, []); prims.append({"pos": np.vstack(Ps), "nrm": np.vstack(Ns), "uv": np.vstack(Us), "idx": np.vstack(Is), "col": np.vstack(Cs), "material": mi})
    print(sec, mat, len(np.vstack(Ps)), "Punkte", len(np.vstack(Is)), "Dreiecke")
if TEILE:
    PIV = {"Rest": v3(0, 0, 0), "helm": v3(0, 1.66, 0), "chest": v3(0, 1.27, 0), "shield": v3(0, .33, 0), "arm_l": v3(.2, 1.2, .1), "arm_r": v3(-.2, 1.2, .1), "sword": v3(0, .62, .262)}
    from gltf import *
    kids = []
    for sec, pr in SPLIT.items():
        for q in pr: q["pos"] = q["pos"] - PIV[sec]
        nd = {"name": sec, "mesh": g.mesh(sec, pr), "translation": [float(c) for c in PIV[sec]]}
        if sec == "shield": nd["translation"] = [0.30, 0.31, 0.33]; nd["rotation"] = [-math.sin(.16), 0, 0, math.cos(.16)]
        g.node(nd, root=True)
    g.save(os.path.join(HERE, "..", "assets", "env", "ruestung_lose.glb"))
else:
    g.node({"name": "Ruestung", "mesh": g.mesh("Ruestung", SPLIT["alles"])}, root=True)
    g.save(os.path.join(HERE, "..", "assets", "env", "ruestung.glb"))
