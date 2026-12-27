# „Der erste Tag“ (1973): Schiebermütze, Pringles Gehstock, Pappkarton im Regen, Vertrag → assets/env/jahr73.glb
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from benv import *
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "env", "jahr73.glb")
random.seed(73); R = random.uniform; pi = math.pi; S = math.sin; C = math.cos
B = lambda x, y, z, w, h, d, m, b=0.004: box("b", (x, y, z), (w, h, d), m, b)
def netz(name, P, mat, zu=True, dicke=0.0, deckel=False):      # P[ring][k] = (x, y, z); zu = Ringe geschlossen
    bm = bmesh.new(); V_ = [[bm.verts.new(V(*p)) for p in r] for r in P]; n = len(P[0])
    for i in range(len(P) - 1):
        for k in range(n if zu else n - 1):
            q = [V_[i][k], V_[i][(k + 1) % n], V_[i + 1][(k + 1) % n], V_[i + 1][k]]
            if len(set(q)) == 4: bm.faces.new(q)
    if deckel: bm.faces.new(V_[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    o = obj(name, bm, mat); smooth_by_angle(o, 70)
    if dicke:
        s = o.modifiers.new("s", "SOLIDIFY"); s.thickness = dicke; s.offset = 0; bake(o)
    return o
# ---- Schiebermütze: Ursprung = Mitte des Mützenbands, +z = vorn
N = 56
def krone(t):      # t 0 = Band, 1 = Mitte oben
    r = []
    for k in range(N):
        a = 2 * pi * k / N; v = max(0.0, C(a)); wu = 1 + 0.018 * S(5 * a + 1) * S(t * pi) + 0.012 * S(9 * a) * S(t * pi)
        if t < .42: q = t / .42; rad = 1 + 0.17 * S(q * pi / 2) + 0.11 * v * q; y = 0.034 * q ** 1.4
        else: q = (t - .42) / .58; rad = (1.17 + 0.11 * v) * C(q * pi / 2) ** .8; y = 0.034 + 0.030 * S(q * pi / 2)
        m = 1 if t < .42 else C((t - .42) / .58 * pi / 2); y += -0.026 * v * min(1, t * 2) * m
        r.append((0.089 * rad * wu * S(a), y, 0.110 * rad * wu * C(a) + 0.012 * t))
    return r
netz("kr", [krone(i / 16 * .985) for i in range(17)], "Tweed", dicke=0.003, deckel=True)
netz("bd", [[(0.090 * S(2 * pi * k / N), y, 0.111 * C(2 * pi * k / N)) for k in range(N)] for y in (-0.012, 0.004)], "Tweed", dicke=0.004)
br = []
for i in range(7):      # Schirm
    q = i / 6; br.append([((0.089 + 0.018 * q) * S(a), -0.006 - 0.020 * q ** 1.5 - 0.010 * abs(S(a)) * q, 0.109 * C(a) + 0.058 * q * max(0.0, C(a * 1.12)) + 0.002) for a in [(-1.25 + 2.5 * k / 24) for k in range(25)]])
netz("sch", br, "Tweed", zu=False, dicke=0.005)
lathe("kn", (0, 0.0625, 0.012), [(0.010, 0), (0.009, 0.004), (0, 0.006)], "Tweed", 14)
for k in range(8):      # Nähte der acht Bahnen
    a = 2 * pi * (k + .5) / 8; j = int(round((k + .5) / 8 * N)) % N
    tube("na", [krone(i / 14 * .97)[j] for i in range(3, 15)], 0.0012, "Tweed_Naht", 5)
prop("Schiebermuetze")
# ---- Gehstock mit Eisenspitze (Griff oben, Ursprung am Boden)
tube("gs", [(0.004 * S(i * .9), 0.03 + i * 0.07, 0.003 * C(i * 1.3)) for i in range(12)] + [(0.0, 0.855, 0.004), (0.0, 0.885, 0.022), (0, 0.893, 0.052), (0, 0.882, 0.084), (0, 0.858, 0.100)], [0.0115] * 12 + [0.0125, 0.0135, 0.0135, 0.013, 0.012], "Holz_Dunkel", 12)
lathe("sp", (0, 0, 0), [(0.007, 0), (0.0125, 0.012), (0.0135, 0.05), (0.0125, 0.052)], "Eisen", 14); lathe("rg", (0, 0.80, 0), [(0.0125, 0), (0.0155, 0.003), (0.0155, 0.018), (0.0125, 0.021)], "Messing_Alt", 16)
prop("Gehstock")
# ---- Aufgeweichter Karton mit Decke, eine Lasche hängt
w, h, d = 0.46, 0.26, 0.34; t = 0.006
B(0, 0.004, 0, w, 0.008, d, "Pappe"); 
for s in (-1, 1): B(s * w / 2, h / 2, 0, t, h, d, "Pappe"); B(0, h / 2, s * d / 2, w, h, t, "Pappe")
for (sx, sz, w_) in ((1, 0, -.95), (-1, 0, .30), (0, 1, -1.15), (0, -1, .22)):      # Laschen: Gelenk an der Oberkante, Winkel über der Waagerechten
    l = .13; c = l / 2 * C(w_); y = h + l / 2 * S(w_)
    o = B(0, 0, 0, l if sx else w, t, d if sx else l, "Pappe")
    if sx: rot(o, z=sx * w_); o.location = V(sx * (w / 2 + c), y, 0)
    else: rot(o, x=-sz * w_); o.location = V(0, y, sz * (d / 2 + c))
P = []
for i in range(15):      # Decke: Mulde mit Falten
    u = i / 14 - .5; P.append([(u * (w - .03), 0.085 + 0.055 * (abs(u) * 2) ** 2 + 0.050 * (abs(q) * 2) ** 2 + 0.010 * S(u * 19 + q * 8) + 0.007 * S(q * 27), q * (d - .03)) for q in [j / 12 - .5 for j in range(13)]])
netz("dk", P, "Wolle_Karo", zu=False, dicke=0.008); prop("Karton_Decke")
# ---- Vertrag: Pergament mit Siegel, liegt flach (Ursprung = Mitte)
P = [[(u * .21, 0.003 + 0.010 * (abs(v) * 2) ** 4 + 0.002 * S(u * 9 + v * 5), v * .30) for u in [i / 10 - .5 for i in range(11)]] for v in [j / 14 - .5 for j in range(15)]]
netz("vt", P, "Pergament", zu=False, dicke=0.0012)
for k in range(11): B(R(-.006, .002) - (.03 if k in (4, 10) else 0), 0.0065, -0.105 + k * 0.0175, .16 - (.06 if k in (4, 10) else 0), 0.0006, 0.0022, "Tinte", 0)
B(-.045, 0.0066, .112, .075, .0006, .0016, "Tinte", 0); B(.05, 0.0066, .112, .06, .0006, .0016, "Tinte", 0)
lathe("sg", (.062, 0.006, .092), [(.019, 0), (.021, .002), (.018, .005), (.012, .0042), (0, .0042)], "Siegellack", 18); prop("Vertrag")
export(OUT)
