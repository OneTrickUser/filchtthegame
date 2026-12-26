# Jahr 3 → assets/env/jahr3.glb: Dementor (Umhang, Kapuze, Hände), der große schwarze Hund (Teile zum Bewegen), Werwolf (Teile), Bretterverschlag,
# Schokolade, Steckbrief, Klemmbrett, Wurst, Netz
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from benv import *
from mathutils import noise
D = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(D, "build_tiere.py")).read(); exec(src[src.index("def koerper"):src.index("def pferd")], globals())
src = open(os.path.join(D, "build_hund.py")).read(); exec(src[src.index("def zotteln"):src.index("# ---------------- Körper: liegt")], globals())
OUT = os.path.join(D, "..", "assets", "env", "jahr3.glb")
B = lambda x, y, z, w, h, d, m, b=0.012: box("b", (x, y, z), (w, h, d), m, b)
random.seed(33); R = random.uniform; pi = math.pi
def netz(L, mat, zu=True, winkel=70, dick=0.0):
    bm = bmesh.new(); Q = [[bm.verts.new(V(*p)) for p in r] for r in L]; n = len(Q[0])
    for a, b in zip(Q, Q[1:]):
        for i in range(n if zu else n - 1): bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]))
    o = obj("nz", bm, mat)
    if dick: s = o.modifiers.new("s", "SOLIDIFY"); s.thickness = dick; s.offset = 0; bake(o)
    smooth_by_angle(o, winkel); return o

# ================= Dementor: 3 m hoch, schwebt; Ursprung am Boden unter ihm, Blick +z =================
N = 72
def mantel(y):       # Breite, Tiefe, z-Mitte nach Höhe
    P = [(0.15, .30, .26, -.30), (0.6, .36, .30, -.22), (1.2, .40, .31, -.10), (1.8, .42, .30, -.02), (2.15, .46, .27, .02), (2.36, .42, .24, .04), (2.48, .26, .20, .06), (2.56, .17, .17, .09)]
    for a, b in zip(P, P[1:]):
        if y <= b[0]: t = max(0, (y - a[0]) / (b[0] - a[0])); return [a[k] + (b[k] - a[k]) * t for k in (1, 2, 3)]
    return P[-1][1:]
saum = [0.15 + 0.32 * abs(noise.noise(Vector((i * .55, 2, 0)))) + (R(.1, .5) if i % 5 == 0 else 0) for i in range(N)]
L = []
for j in range(34):
    r = []
    for i in range(N):
        a = 2 * pi * i / N; y = saum[i] + (2.56 - saum[i]) * j / 33; w, d, z = mantel(y); u = 1 - (y - .15) / 2.41
        f = 1 + u * (.16 * math.sin(a * 9 + y * 1.1) + .10 * math.sin(a * 17 + y * 2.3)) + .03 * noise.noise(Vector((a * 2, y * 2, 4)))
        r.append((math.cos(a) * w * f, y, z + math.sin(a) * d * f))
    L.append(r)
netz(L, "Dementor_Stoff", dick=.012)
for k in range(46):  # Fetzen am Saum und an den Schultern
    a = R(0, 2 * pi); y0 = R(.35, 1.5) if k < 34 else R(2.0, 2.3); w, d, z = mantel(y0); l = R(.45, 1.1); P = []
    for q in range(7): t = q / 6; P.append((math.cos(a) * (w * 1.12 + .10 * math.sin(t * 5 + k)), y0 - l * t, z + math.sin(a) * (d * 1.12) - .22 * t * t + .05 * math.sin(t * 7 + k)))
    straehne(P, R(.07, .16), .008, "Dementor_Stoff", (-math.sin(a), 0, math.cos(a)))
# Kapuze: tiefer Trichter nach vorn, innen nichts
K = []
for j in range(16):
    t = j / 15; r = []
    for i in range(40):
        a = 2 * pi * i / 40; rr = .06 + .25 * math.sin(min(1, t * 1.25) * pi / 2) - .03 * t; z = -.16 + .52 * t; y = 2.68 + .05 * math.sin(t * pi) - .10 * t * t
        s = 1 + .05 * math.sin(a * 7 + t * 4) * t; r.append((math.cos(a) * rr * .86 * s, y + math.sin(a) * rr * 1.12 * s - (.06 if math.sin(a) < -.6 else 0), z + .09 * math.sin(a) * t))
    K.append(r)
netz(K, "Dementor_Stoff", dick=.014); netz([[(0, 2.7, .16)] * 24, [(math.cos(i / 24 * 2 * pi) * .235, 2.64 + math.sin(i / 24 * 2 * pi) * .30, .17 + .05 * math.sin(i / 24 * 2 * pi)) for i in range(24)]], "Leere")
netz([[(math.cos(i / N * 2 * pi) * (.24 + .24 * t) * (1 + .05 * math.sin(i / N * 2 * pi * 11)), 2.62 - .42 * t ** 1.2, .06 + math.sin(i / N * 2 * pi) * (.20 + .13 * t)) for i in range(N)] for t in [k / 9 for k in range(10)]], "Dementor_Stoff", dick=.012)
prop("Dementor")
# Arm (Ursprung Schulter, zeigt nach +z): zerfetzter Ärmel und knochige, faulige Hand
netz([[(math.cos(i / 36 * 2 * pi) * (.10 + .10 * t) * (1 + .1 * math.sin(i / 36 * 2 * pi * 6)), -.05 * t - (.16 * t * t if math.sin(i / 36 * 2 * pi) < 0 else 0) + math.sin(i / 36 * 2 * pi) * (.10 + .09 * t), .78 * t + .05 * noise.noise(Vector((i * .7, 0, 9))) * t) for i in range(36)] for t in [k / 12 for k in range(13)]], "Dementor_Stoff", dick=.01)
T = [[(0, -.03, .4, .038), (0, -.05, .82, .026), (0, -.05, .92, .036, 1.4), (0, -.055, 1.0, .036, 1.7)]]
for k in range(5):
    x = (k - 2) * .032
    if k == 0: T.append([(-.045, -.055, .93, .017), (-.10, -.07, 1.0, .013), (-.12, -.10, 1.08, .012), (-.12, -.13, 1.13, .006)]); continue
    l = (.0, .92, 1.0, .96, .82)[k]; T.append([(x, -.05, 1.02, .015), (x * 1.35, -.045, 1.02 + .11 * l, .014), (x * 1.5, -.075, 1.02 + .20 * l, .011), (x * 1.5, -.13, 1.02 + .27 * l, .009), (x * 1.5, -.17, 1.02 + .285 * l, .004)])
koerper(T, "Dementor_Haut", .0075, 2, .8, rau=.004); prop("Dementor_Arm")

# ================= Schwarzer Hund (Ursprung am Boden, Blick +z, Schulter 0,85 m) =================
FZ, F = "Fell_Schwarz_Z", "Fell_Schwarz"
k = koerper([[(0, .74, -.50, .175, .85), (0, .76, -.25, .165, .85), (0, .74, .05, .20, .85), (0, .75, .30, .20, .85)], [(0, .80, .34, .165), (0, .92, .46, .13), (0, 1.0, .55, .115)]] +
            [[(s * .10, .68, .30, .11), (s * .11, .56, .31, .085)] for s in (-1, 1)] + [[(s * .10, .70, -.50, .13), (s * .11, .56, -.50, .10)] for s in (-1, 1)], F, .02, 5, .6)
zotteln(k, 3600, lambda g: .13 if g.y > .7 else .16, lambda g: (g.x * .3, -.5, -1), lambda g: False, .022, FZ); prop("Hund_Koerper")
K = [[(0, 0, 0, .105), (0, .04, .10, .115), (0, .05, .16, .108)], [(0, .0, .23, .070), (0, -.015, .33, .055), (0, -.02, .39, .046)], [(0, .06, .20, .06), (0, .02, .29, .042)]]
for s in (-1, 1): K.append([(s * .07, .13, .06, .045, .7), (s * .10, .19, .04, .032, .6), (s * .115, .15, .07, .024, .5)])
kp = koerper(K, F, .0085, 4, .7); zotteln(kp, 1500, lambda g: .02 if g.z > .24 else .065, lambda g: (g.x * .5, -.4, -1), lambda g: g.z > .37 or (abs(abs(g.x) - .05) < .028 and abs(g.y - .085) < .02 and g.z > .16), .012, FZ)
ei(0, .0, .432, .022, "Nase_Hund", (1.2, .85, .7), 2)
for s in (-1, 1): ei(s * .052, .078, .222, .0165, "Auge_Hell", (1, 1, .8), 2); ei(s * .055, .078, .234, .0085, "Auge_Schwarz", (1, 1, .7), 2)
tube("ma", [(-.035, -.045, .30), (0, -.055, .37), (.035, -.045, .30)], .004, "Rachen", 6); prop("Hund_Kopf")
def bein(name, h, kn):       # Ursprung am Schulter-/Hüftgelenk, hängt nach unten
    b = koerper([[(0, 0, 0, .075), (0, -h * .42, kn, .050), (0, -h * .50, kn * .9, .043), (0, -h * .90, 0, .032), (0, -h * .97, .03, .040, 1.15), (0, -h * .985, .075, .032, 1.25)]], F, .011, 4, .6)
    zotteln(b, 420, lambda g: .07 if g.y > -h * .6 else .03, lambda g: (0, -1, -.4), lambda g: g.y < -h * .95, .014, FZ); prop(name)
bein("Hund_Bein_V", .60, .02); bein("Hund_Bein_H", .60, -.07)
b = koerper([[(0, 0, 0, .05), (0, -.06, -.18, .045), (0, -.05, -.36, .035), (0, .02, -.50, .02)]], F, .012, 3, .6); zotteln(b, 700, lambda g: .13, lambda g: (g.x, -.3, -1), lambda g: False, .02, FZ); prop("Hund_Schwanz")

# ================= Werwolf (2,2 m, hager, aufrecht gebeugt; Teile mit Ursprung im Gelenk) =================
W, WZ = "Fell_Wolf", "Fell_Wolf_Z"
r_ = koerper([[(0, 0, 0, .165, 1.05), (0, .20, .03, .135, 1.05), (0, .42, .08, .20, 1.1), (0, .64, .16, .225, 1.2), (0, .76, .22, .18, 1.35)], [(0, .78, .26, .13), (0, .90, .36, .115), (0, .98, .44, .105)]] +
             [[(s * .16, .74, .20, .13), (s * .25, .72, .20, .10)] for s in (-1, 1)] + [[(s * .10, -.02, 0, .13), (s * .13, -.08, 0, .11)] for s in (-1, 1)], W, .02, 5, .6)
for v in r_.data.vertices:      # Rippen
    g = Vector((v.co.x, v.co.z, -v.co.y))
    if .28 < g.y < .66 and abs(g.x) > .07: v.co += v.normal * .012 * math.sin(g.y * 78 + abs(g.x) * 9)
zotteln(r_, 1900, lambda g: .15 if g.z < .05 or g.y > .75 else .05, lambda g: (g.x * .4, -1, -.3), lambda g: g.z > .12 and g.y < .70 and R(0, 1) < .6, .020, WZ); prop("Wolf_Rumpf")
K = [[(0, 0, 0, .115), (0, .05, .09, .115), (0, .05, .17, .10)], [(0, .015, .25, .066), (0, .0, .37, .050), (0, -.005, .45, .042)], [(0, .075, .20, .055), (0, .035, .33, .036)]]
for s in (-1, 1): K += [[(s * .07, .12, .02, .045, .7), (s * .10, .22, -.02, .032, .55), (s * .11, .30, -.03, .012, .5)], [(s * .055, .095, .20, .028), (s * .075, .088, .17, .025)]]
kp = koerper(K, W, .0085, 4, .7); zotteln(kp, 1300, lambda g: .015 if g.z > .24 else .08, lambda g: (g.x * .6, -.4, -1), lambda g: g.z > .42 or (abs(abs(g.x) - .052) < .026 and abs(g.y - .072) < .02 and g.z > .18), .013, WZ)
ei(0, .012, .492, .023, "Nase_Hund", (1.2, .85, .7), 2)
for s in (-1, 1):
    ei(s * .052, .066, .243, .0155, "Auge_Bernstein", (1, 1, .8), 2); ei(s * .055, .066, .2545, .0065, "Auge_Schwarz", (.8, 1, .7), 2)
    for x, z, h in ((.028, .455, .045), (.034, .40, .022), (.038, .35, .022), (.012, .478, .018)): o = lathe("za", (0, 0, 0), [(.0075 if h > .04 else .005, 0), (.001, h)], "Zahn", 7); rot(o, x=pi); o.location = V(s * x, -.028, z)
prop("Wolf_Kopf")
koerper([[(0, -.05, .02, .055, 1.1), (0, -.055, .16, .040, 1.15), (0, -.045, .27, .030, 1.1)]], W, .009, 3, .7); ei(0, -.025, .16, .05, "Rachen", (.7, .3, 2.0), 2); ei(0, -.012, .20, .028, "Zunge", (.9, .3, 2.6), 2)
for s in (-1, 1):
    for x, z, h in ((.020, .272, .036), (.027, .21, .02), (.030, .16, .02)): o = lathe("za", (0, 0, 0), [(.007 if h > .03 else .0045, 0), (.001, h)], "Zahn", 7); o.location = V(s * x, -.028, z)
prop("Wolf_Kiefer")
def glied(name, P, n, zot, hand=0):
    T = [P]; e = P[-1]
    if hand:
        for i in range(4): x = (i - 1.5) * .032; T.append([(x, e[1] - .03, e[2] + .02, .018), (x * 1.5, e[1] - .11 * hand, e[2] + .05, .015), (x * 1.6, e[1] - .18 * hand, e[2] + .09, .010)])
    b = koerper(T, W, .0095, 3, .65)
    if hand:
        for i in range(4): x = (i - 1.5) * .032 * 1.6; o = lathe("kr", (0, 0, 0), [(.0085, 0), (.006, .03), (.0008, .075)], "Horn_Dunkel", 7); rot(o, x=pi - .7); o.location = V(x, e[1] - .175 * hand, e[2] + .09)
    zotteln(b, n, lambda g: zot, lambda g: (g.x, -1, -.5), lambda g: g.y < e[1] + .03, .014, WZ); prop(name)
glied("Wolf_Arm_O", [(0, 0, 0, .085), (0, -.18, 0, .062), (0, -.42, 0, .046)], 420, .07); glied("Wolf_Arm_U", [(0, 0, 0, .046), (0, -.14, .0, .050), (0, -.40, 0, .030), (0, -.46, .01, .040, 1.3)], 420, .06, 1)
glied("Wolf_Bein_O", [(0, 0, 0, .125), (0, -.22, .03, .092), (0, -.46, .06, .060)], 480, .08)
glied("Wolf_Bein_U", [(0, 0, 0, .062), (0, -.16, -.10, .055), (0, -.33, -.20, .036), (0, -.52, -.13, .032), (0, -.60, -.06, .040, 1.2), (0, -.615, .04, .038, 1.35)], 420, .05)
for i in range(4): o = lathe("kr", (0, 0, 0), [(.010, 0), (.007, .03), (.001, .07)], "Horn_Dunkel", 7); rot(o, x=pi / 2 + .3); o.location = V((i - 1.5) * .026, -.62, .065)
prop("Wolf_Kralle")

# ================= Kleinkram =================
for k, (y, a, w) in enumerate([(.28, .05, 1.55), (.72, -.07, 1.7), (1.15, .03, 1.5), (1.58, -.04, 1.65), (.95, .72, 2.1)]):      # Bretterverschlag vor einem Loch
    o = B(0, 0, 0, w, .20, .035, "Holz_Alt", .008); rot(o, z=a); o.location = V(R(-.05, .05), y, .03 + (.035 if k == 4 else .012 * (k % 2)))
    for s in (-1, 1): o = cylx("na", (0, 0, 0), .010, .02, "Gusseisen", "z", 8); o.location = V(s * (w / 2 - .12) * math.cos(a), y + s * (w / 2 - .12) * math.sin(a), .06 + (.03 if k == 4 else 0))
prop("Bretterverschlag")
B(0, .012, 0, .16, .022, .09, "Schokolade", .003); [B(-.06 + i * .04, .026, -.022 + j * .044, .034, .010, .036, "Schokolade", .004) for i in range(4) for j in range(2)]; B(-.055, .013, 0, .075, .030, .098, "Papier_Lila", .002); prop("Schokolade")
B(0, 0, 0, .24, .34, .010, "Holz", .004); B(0, .0, .008, .21, .30, .004, "Papier", 0); B(0, .155, .012, .09, .03, .014, "Messing", .004); prop("Klemmbrett")
tube("wu", [(math.sin(t) * .10, .03 + .008 * math.sin(t * 3), math.cos(t) * .10) for t in [k * .26 for k in range(17)]], [.012] + [.028] * 15 + [.010], "Wurst", 14); prop("Wurst")
S = 13; bm = bmesh.new()
netzp = lambda i, j: (-1 + 2 * i / S, .10 + .22 * math.exp(-3 * ((i / S - .5) ** 2 + (j / S - .5) ** 2) * 4) + .02 * math.sin(i * 3 + j), -1 + 2 * j / S)
for i in range(S + 1): tube("n", [netzp(i, j) for j in range(S + 1)], .009, "Seil", 5); tube("n", [netzp(j, i) for j in range(S + 1)], .009, "Seil", 5)
prop("Fangnetz")
export(OUT)
