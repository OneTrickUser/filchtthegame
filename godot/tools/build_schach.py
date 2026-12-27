# Riesenschach (McGonagalls Figuren unter der Falltür): Ursprung = Mitte Standfläche, vorn = +z. Material „Schach“ wird je Seite getauscht → assets/env/schach.glb
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from benv import *
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "env", "schach.glb")
random.seed(64); R = random.uniform; pi = math.pi; S = math.sin; C = math.cos
B = lambda x, y, z, w, h, d, m="Schach", b=0.006: box("b", (x, y, z), (w, h, d), m, b)
def fuss(r, h=0):      # gemeinsamer Sockel, liefert Oberkante
    lathe("fu", (0, 0, 0), [(r * .97, 0), (r, .02), (r, .075), (r * .96, .095), (r * .90, .10), (r * .90, .118), (r * .94, .135), (r * .93, .165), (r * .80, .205), (r * .70, .225), (r * .69, .245)], "Schach", 56)
    lathe("fr", (0, 0, 0), [(r * .905, .098), (r * .935, .101), (r * .935, .115), (r * .905, .118)], "Schach_Gold", 56)
def ring(y, r, d=.022, m="Schach_Gold"): tube("ri", [(r * C(a), y, r * S(a)) for a in [i / 48 * 2 * pi for i in range(48)]], d, m, 10, True)
def ei(c, a, m="Schach", seg=36, rg=20, f=None):
    bm = bmesh.new(); V_ = []
    for i in range(1, rg):
        t = pi * i / rg; row = []
        for j in range(seg):
            p = 2 * pi * j / seg; x, y, z = S(t) * S(p), C(t), S(t) * C(p); x, y, z = f(x, y, z) if f else (x, y, z); row.append(bm.verts.new(V(c[0] + a[0] * x, c[1] + a[1] * y, c[2] + a[2] * z)))
        V_.append(row)
    for i in range(len(V_) - 1):
        for j in range(seg): bm.faces.new((V_[i][j], V_[i][(j + 1) % seg], V_[i + 1][(j + 1) % seg], V_[i + 1][j]))
    bm.faces.new(V_[0]); bm.faces.new(V_[-1]); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); o = obj("ei", bm, m); smooth_by_angle(o, 80); return o
def loft(P, m="Schach", glatt=70):      # P[ring][k] geschlossen, Enden zu
    bm = bmesh.new(); V_ = [[bm.verts.new(V(*p)) for p in r] for r in P]; n = len(P[0])
    for i in range(len(P) - 1):
        for k in range(n): bm.faces.new((V_[i][k], V_[i][(k + 1) % n], V_[i + 1][(k + 1) % n], V_[i + 1][k]))
    bm.faces.new(V_[0]); bm.faces.new(V_[-1]); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); o = obj("lo", bm, m); smooth_by_angle(o, glatt); return o
# ---- Bauer: Wächter mit Eisenhut, Rundschild und Kettenkragen, 1,12 m
fuss(.30)
lathe("k", (0, 0, 0), [(.215, .24), (.175, .30), (.145, .40), (.132, .52), (.140, .62), (.165, .68), (.205, .705), (.215, .725), (.205, .745), (.150, .765), (.125, .785), (.120, .80)], "Schach", 48)
ring(.725, .214, .012); ei((0, .905, 0), (.128, .140, .134))
lathe("hu", (0, 0, 0), [(.232, .925), (.238, .932), (.205, .955), (.150, .975), (.143, 1.01), (.125, 1.06), (.080, 1.10), (.030, 1.118), (.022, 1.135), (.028, 1.150), (0, 1.168)], "Schach", 48); ring(.972, .149, .009)
for s in (-1, 1): ei((s * .048, .895, .118), (.020, .011, .012), "Schach_Dunkel", 14, 8)
B(0, .875, .134, .022, .062, .030, b=.008)
lathe("sch", (0, 0, 0), [(0, .026), (.030, .024), (.036, .012), (.105, .006), (.118, .010), (.122, .002), (.118, -.006), (0, -.004)], "Schach", 40); o = bpy.context.scene.objects; q = [x for x in SC.collection.objects if x.name.startswith("sch")][-1]; rot(q, x=pi / 2 - .12); q.location = V(0, .50, .155)
q = [(.112 * C(a), .50 + .112 * S(a), .160 - .012 * S(a)) for a in [i / 32 * 2 * pi for i in range(32)]]; tube("sr", q, .008, "Schach_Gold", 8, True)
prop("Schach_Bauer")
# ---- Turm: Burgturm mit Zinnen, Schießscharten, Mauerfugen, 1,42 m
fuss(.35)
lathe("t", (0, 0, 0), [(.255, .24), (.228, .32), (.214, .60), (.214, .86), (.232, .93), (.285, .985), (.292, 1.0), (.292, 1.13), (.235, 1.13), (.235, 1.07), (0, 1.07)], "Schach", 56)
ring(.945, .240, .012); ring(.33, .230, .012)
for i in range(8):
    a = i / 8 * 2 * pi; o = B(0, 0, 0, .125, .155, .062, b=.012); rot(o, y=a); o.location = V(.264 * S(a), 1.20, .264 * C(a))
for y, n in ((.42, 9), (.52, 9), (.62, 9), (.72, 9), (.82, 9)):      # Mauerfugen als feine Rillenringe
    ring(y, .2165 + (.0 if y > .5 else .006), .0035, "Schach_Dunkel")
    for i in range(n):
        a = (i + (.5 if int(y * 100) % 20 < 10 else 0)) / n * 2 * pi; r = .2155 + (.004 if y < .5 else 0); tube("fv", [(r * S(a), y, r * C(a)), (r * S(a), y + .10 if y < .8 else y + .04, r * C(a))], .0035, "Schach_Dunkel", 6)
for i in range(4): a = i / 4 * 2 * pi; o = B(0, 0, 0, .030, .15, .02, "Schach_Dunkel", .004); rot(o, y=a); o.location = V(.211 * S(a), .66, .211 * C(a))
prop("Schach_Turm")
# ---- Springer: Pferdekopf mit Mähne und Zaumzeug, 1,50 m
fuss(.34)
lathe("h", (0, 0, 0), [(.245, .24), (.225, .28), (.215, .31), (.225, .335), (.20, .36), (0, .37)], "Schach", 48); ring(.322, .222, .012)
# Hals: Ringe von der Brust zum Nacken; (y, z, halbe Tiefe, halbe Breite, Neigung)
hals = [(.34, .005, .190, .165, .0), (.42, .010, .192, .150, -.05), (.52, .000, .178, .128, -.18), (.64, -.022, .160, .110, -.30), (.77, -.045, .145, .098, -.35), (.90, -.050, .135, .092, -.20), (1.02, -.035, .130, .090, .10), (1.12, .000, .120, .088, .45), (1.19, .045, .095, .078, .80)]
def ringe(L, n=36, kant=.0):
    P = []
    for (y, z, t, b, w) in L:
        P.append([(b * S(a) * (1 - .12 * C(a)), y + t * C(a) * S(w), z + t * C(a) * C(w)) for a in [k / n * 2 * pi for k in range(n)]])
    return P
loft(ringe(hals))
# Kopf: vom Genick zur Nase (Richtung schräg nach vorn unten)
ax = nzv = Vector((0, -.60, .80)).normalized(); up = Vector((0, .80, .60)); P = []
for (d, hoch, tief, b) in ((-.10, .060, .055, .050), (-.06, .098, .100, .084), (.00, .112, .140, .098), (.08, .108, .150, .100), (.16, .092, .125, .088), (.24, .075, .092, .068), (.32, .066, .072, .058), (.39, .066, .068, .061), (.44, .058, .064, .058), (.475, .036, .044, .042)):
    c = Vector((0, 1.150, .062)) + ax * d; r = []
    for k in range(36):
        a = k / 36 * 2 * pi; ca = C(a); h_ = hoch * ca if ca > 0 else tief * ca; w_ = b * S(a) * (1 - .18 * max(0, ca)) * (1 + .10 * max(0, -ca)); q = c + up * h_; r.append((w_, q.y, q.z))
    P.append(r)
loft(P)
def am(d, h, x): q = Vector((0, 1.150, .062)) + ax * d + up * h; return (x, q.y, q.z)
for s in (-1, 1):
    ei(am(.075, .052, s * .088), (.017, .024, .030), "Schach_Dunkel", 18, 12); tube("li", [am(.030, .062, s * .086), am(.055, .088, s * .083), am(.090, .086, s * .085), am(.120, .055, s * .084)], .011, "Schach", 10)      # Auge, Lid
    ei(am(.425, .012, s * .050), (.012, .017, .015), "Schach_Dunkel", 14, 8)      # Nüstern
    tube("na", [am(.400, .030, s * .053), am(.430, .038, s * .049), am(.452, .018, s * .045), am(.440, -.006, s * .050)], .008, "Schach", 8)
    tube("ma", [am(.462, -.030, s * .036), am(.42, -.034, s * .056), am(.36, -.030, s * .061)], .0045, "Schach_Dunkel", 6)      # Maul
    e = [am(-.055, .080, s * .048), am(-.075, .125, s * .056), am(-.085, .175, s * .058), am(-.080, .215, s * .052)]; tube("oh", e, [.030, .032, .021, .004], "Schach", 14); tube("oi", [tuple(p[i] + (0, .0, .020)[i] for i in range(3)) for p in e[:3]], [.012, .015, .006], "Schach_Dunkel", 8)
    tube("ga", [am(-.02, -.135, s * .055), am(.045, -.150, s * .070), am(.11, -.118, s * .082), am(.13, -.060, s * .092)], .013, "Schach", 10)      # Ganasche
    for a_, b_ in ((.30, .30), (.045, -.02)):      # Riemen
        pass
    ei(am(.300, -.005, s * .066), (.010, .020, .020), "Schach_Gold", 16, 10)
def riemen(d, d2, hk=1.06):
    r = []
    for k in range(36):
        a = k / 36 * 2 * pi; ca = C(a); dd = d + d2 * ca; i = min(range(len(LL)), key=lambda j: abs(LL[j][0] - dd)); j = min(i + 1, len(LL) - 1) if dd > LL[i][0] else max(i - 1, 0); f = 0 if i == j else abs(dd - LL[i][0]) / abs(LL[j][0] - LL[i][0]); hoch, tief, b = [LL[i][n] * (1 - f) + LL[j][n] * f for n in (1, 2, 3)]
        h_ = (hoch if ca > 0 else tief) * ca * hk; w_ = b * S(a) * (1 - .18 * max(0, ca)) * (1 + .10 * max(0, -ca)) * hk; r.append(am(dd, h_, w_))
    tube("rm", r, .0085, "Schach_Gold", 8, True)
LL = ((-.10, .060, .055, .050), (-.06, .098, .100, .084), (.00, .112, .140, .098), (.08, .108, .150, .100), (.16, .092, .125, .088), (.24, .075, .092, .068), (.32, .066, .072, .058), (.39, .066, .068, .061), (.44, .058, .064, .058))
riemen(.30, .0); riemen(-.005, .025)
for s in (-1, 1): tube("rb", [am(.30, .0, s * .064), am(.20, .010, s * .083), am(.10, .012, s * .104), am(.0, .010, s * .103)], .0085, "Schach_Gold", 8)
# Mähne: überlappende Strähnenplatten am Kamm
N = 15
for i in range(N):
    t = i / (N - 1); y = 1.235 - t * .80; z = -.045 - .150 * S(min(1, t * 1.5) * pi / 2) + (.030 * (t - .66) / .34 if t > .66 else 0); l = .105 + .045 * S(t * pi)
    for s in (-1, 1):
        tube("mn", [(s * .012, y + .020, z + .055), (s * .034, y + .012, z - .012 + .01 * R(-1, 1)), (s * .052, y - .035, z - .038), (s * .060, y - .035 - l * .7, z - .012 + .014 * R(-1, 1)), (s * .050, y - .035 - l, z + .012)], [.018, .032, .034, .022, .004], "Schach", 10)
tube("sk", [am(-.07, .105, 0), am(-.02, .135, .012), am(.05, .140, -.008), am(.11, .112, .006)], [.020, .030, .024, .004], "Schach", 12)      # Schopf
for s in (-1, 1): tube("sk", [am(-.07, .100, s * .02), am(-.01, .128, s * .040), am(.06, .118, s * .052)], [.016, .022, .004], "Schach", 10)
prop("Schach_Springer")
# ---- Läufer: Bischof mit Mitra (Kerbe) und Kreuz, 1,72 m
fuss(.33)
lathe("l", (0, 0, 0), [(.225, .24), (.180, .30), (.140, .44), (.112, .66), (.102, .88), (.108, .98), (.140, 1.02), (.200, 1.045), (.208, 1.062), (.196, 1.080), (.130, 1.10), (.150, 1.12), (.150, 1.135), (.115, 1.155)], "Schach", 48)
ring(1.062, .206, .012); ring(.30, .184, .011); ring(1.128, .149, .009)
for i in range(8): a = (i + .5) / 8 * 2 * pi; tube("fa", [(r * S(a), y, r * C(a)) for r, y in ((.176, .32), (.142, .44), (.114, .66), (.104, .88), (.107, .97))], .011, "Schach", 8)      # Gewandfalten
m = ei((0, 1.345, 0), (.158, .235, .158), f=lambda x, y, z: (x * (1 - .28 * max(0, y) ** 2), y, z * (1 - .28 * max(0, y) ** 2)))
k = box("kerbe", (0, 0, 0), (.055, .30, .50), "Schach_Dunkel", 0); rot(k, z=-.62); k.location = V(.110, 1.485, 0); subtract(m, [k])
ei((0, 1.595, 0), (.032, .032, .032), "Schach_Gold"); B(0, 1.675, 0, .026, .125, .026, "Schach_Gold", .006); B(0, 1.690, 0, .090, .026, .026, "Schach_Gold", .006)
prop("Schach_Laeufer")
# ---- Dame: hohe Krone mit neun Zacken, Schleier, 1,92 m
fuss(.37)
lathe("d", (0, 0, 0), [(.255, .24), (.205, .30), (.160, .46), (.126, .72), (.114, .98), (.122, 1.12), (.160, 1.165), (.228, 1.19), (.236, 1.208), (.222, 1.226), (.150, 1.245), (.170, 1.268), (.170, 1.285), (.128, 1.305), (.135, 1.40), (.172, 1.54), (.226, 1.665), (.232, 1.68), (.214, 1.685), (.160, 1.62), (0, 1.60)], "Schach", 60)
ring(1.208, .234, .013); ring(.30, .210, .012); ring(1.277, .169, .010); ring(1.50, .163, .010)
for i in range(12): a = (i + .5) / 12 * 2 * pi; tube("fa", [(r * S(a), y, r * C(a)) for r, y in ((.202, .32), (.162, .46), (.128, .72), (.116, .98), (.121, 1.10))], .010, "Schach", 8)
for i in range(9):
    a = i / 9 * 2 * pi; tube("za", [(.215 * S(a), 1.655, .215 * C(a)), (.236 * S(a), 1.72, .236 * C(a)), (.244 * S(a), 1.775, .244 * C(a))], [.036, .024, .010], "Schach", 10); ei((.245 * S(a), 1.79, .245 * C(a)), (.022, .022, .022), "Schach_Gold", 18, 10)
    b = a + pi / 9; ei((.196 * S(b), 1.59, .196 * C(b)), (.016, .026, .016), "Schach_Gold", 14, 8)
lathe("ku", (0, 0, 0), [(.155, 1.62), (.140, 1.69), (.095, 1.75), (.040, 1.78), (.030, 1.80), (0, 1.80)], "Schach", 40); ei((0, 1.835, 0), (.044, .044, .044), "Schach_Gold")
prop("Schach_Dame")
# ---- König: Bügelkrone mit Tatzenkreuz und Schwert vor der Brust, 2,12 m
fuss(.39)
lathe("kg", (0, 0, 0), [(.270, .24), (.220, .30), (.176, .48), (.146, .76), (.136, 1.02), (.146, 1.18), (.184, 1.225), (.246, 1.25), (.254, 1.268), (.240, 1.288), (.170, 1.306), (.188, 1.33), (.188, 1.348), (.150, 1.368), (.156, 1.46), (.190, 1.62), (.222, 1.735), (.226, 1.75), (.205, 1.755), (0, 1.76)], "Schach", 60)
ring(1.268, .252, .014); ring(.30, .225, .012); ring(1.339, .187, .010); ring(1.735, .224, .013)
for i in range(4):
    a = (i + .5) / 4 * 2 * pi; tube("bu", [(.200 * S(a), 1.74, .200 * C(a)), (.205 * S(a), 1.82, .205 * C(a)), (.150 * S(a), 1.885, .150 * C(a)), (.060 * S(a), 1.90, .060 * C(a)), (0, 1.895, 0)], .020, "Schach", 10)
    for q in range(5): t = q / 4; r = .205 - .10 * t ** 2; ei((r * S(a) * 1.10, 1.79 + .10 * S(t * pi / 2), r * C(a) * 1.10), (.010, .010, .010), "Schach_Gold", 12, 8)
for i in range(8): a = i / 8 * 2 * pi; ei((.212 * S(a), 1.68, .212 * C(a)), (.018, .028, .018), "Schach_Gold", 14, 8)
lathe("ka", (0, 0, 0), [(.185, 1.75), (.180, 1.80), (.130, 1.86), (0, 1.88)], "Schach_Dunkel", 40); ei((0, 1.925, 0), (.038, .034, .038), "Schach_Gold")
for w in (0, pi / 2):
    for s in (-1, 1):
        prism("kr", (0, 2.035, -.014), "z", [(C(w) * s * .012 - S(w) * -.012, S(w) * s * .012 + C(w) * -.012), (C(w) * s * .078 - S(w) * -.036, S(w) * s * .078 + C(w) * -.036), (C(w) * s * .078 - S(w) * .036, S(w) * s * .078 + C(w) * .036), (C(w) * s * .012 - S(w) * .012, S(w) * s * .012 + C(w) * .012)], .028, "Schach_Gold")
B(0, 2.035, 0, .034, .034, .030, "Schach_Gold", .004)
B(0, .66, .190, .044, .62, .014, "Schach", .005); B(0, 1.00, .196, .200, .034, .030, "Schach_Gold", .008); tube("gr", [(0, 1.01, .196), (0, 1.12, .196)], .015, "Schach_Dunkel", 10); ei((0, 1.14, .196), (.026, .026, .022), "Schach_Gold", 18, 10)
prop("Schach_Koenig")
# ---- Bruchstücke
for n in range(6):
    bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=2, radius=1)
    pl = [(Vector((R(-1, 1), R(-1, 1), R(-1, 1))).normalized(), R(.55, .85)) for _ in range(9)]
    for v in bm.verts:
        for nn, d in pl:
            e = v.co.dot(nn) - d
            if e > 0: v.co -= nn * e
        v.co = Vector((v.co.x * .10 * R(.97, 1.03), v.co.y * .085, v.co.z * .075))
    o = obj("br", bm, "Schach"); smooth_by_angle(o, 22); prop("Schach_Brocken%d" % n)
# ---- Echte Bruchstücke: jede Figur wird an gezackten Flächen durchgeschnitten, in jeder Bruchfläche steckt eine Eisenplatte (für Filchs Magneten)
# Ursprung = Achse, auf halber Höhe des Stücks. Dieselben Höhen stehen in scripts/schach.gd (TEILE).
from mathutils import noise
TEILE = {"Bauer": [0, .30, .74, 1.17], "Springer": [0, .30, .80, 1.62], "Laeufer": [0, .42, .98, 1.75], "Turm": [0, .44, .86, 1.20], "Dame": [0, .50, 1.10, 1.82], "Koenig": [0, .56, 1.12, 2.12]}
def zack(x, y, n): return noise.noise(Vector((x * 9 + n * 7.3, y * 9 - n * 3.1, n * 2.7))) * .055 + noise.noise(Vector((x * 26 + n, y * 26, 3.3))) * .018
def schnitt(bm, h, n, oben):      # behält den Teil über (oben) bzw. unter h; Bruchfläche mit eigenem Material (Index mi)
    for v in bm.verts: v.co.z -= zack(v.co.x, v.co.y, n)
    r = bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], dist=1e-5, plane_co=(0, 0, h), plane_no=(0, 0, 1), clear_outer=not oben, clear_inner=oben)
    ed = [e for e in r["geom_cut"] if isinstance(e, bmesh.types.BMEdge) and e.is_valid and e.is_boundary]
    alt = set(bm.faces); bmesh.ops.holes_fill(bm, edges=ed, sides=0); neu = [f for f in bm.faces if f not in alt]
    t = bmesh.ops.triangulate(bm, faces=neu)["faces"]
    for _ in range(2):
        innen = list({e for f in t for e in f.edges if all(q in t for q in e.link_faces)}); vor = set(bm.faces) - set(t)
        bmesh.ops.subdivide_edges(bm, edges=innen, cuts=1, use_grid_fill=False); t = [f for f in bm.faces if f not in vor]; t = bmesh.ops.triangulate(bm, faces=t)["faces"]
    for v in bm.verts: v.co.z += zack(v.co.x, v.co.y, n)
    return t
def platte(x, y, z, r=.052):
    lathe("pl", (x, y - .012, z), [(r, 0), (r, .020), (r * .85, .026), (0, .026)], "Schach_Eisen", 20)
    for a in range(3): ei((x + r * .55 * C(a * 2.09), y + .014, z + r * .55 * S(a * 2.09)), (.009, .006, .009), "Schach_Eisen", 8, 5)
for nm, hs in TEILE.items():
    q = bpy.data.objects["Schach_" + nm]
    for i in range(len(hs) - 1):
        bm = bmesh.new(); bm.from_mesh(q.data); bm.transform(q.matrix_world)
        mats = [m.name for m in q.data.materials] + ["Schach_Bruch"]; bi = len(mats) - 1; mitte = (hs[i] + hs[i + 1]) / 2
        cap = []
        if i > 0: cap += schnitt(bm, hs[i], hs[i] * 10, True)
        if i < len(hs) - 2: cap += schnitt(bm, hs[i + 1], hs[i + 1] * 10, False)
        for f in cap:
            if f.is_valid: f.material_index = bi; f.smooth = False
        bmesh.ops.translate(bm, vec=(0, 0, -mitte), verts=bm.verts)
        o = obj("t", bm, mats)
        if i > 0: platte(0, hs[i] - mitte + zack(0, 0, hs[i] * 10) - .008, 0)
        if i < len(hs) - 2: platte(0, hs[i + 1] - mitte + zack(0, 0, hs[i + 1] * 10) + .004, 0)
        prop("Schach_%s_T%d" % (nm, i))
# ---- Vorschlaghammer: Stiel entlang +y (Ursprung = Stielende), Kopf quer (z)
tube("st", [(0, 0, 0), (.004, .30, 0), (-.003, .62, 0), (0, .98, 0)], [.021, .018, .018, .023], "Holz_Dunkel", 14); lathe("kn", (0, 0, 0), [(0, -.012), (.022, -.008), (.028, .01), (.024, .035), (.018, .05)], "Holz_Dunkel", 16)
for y in (.10, .135, .17, .205): ring_ = [(.0205 * C(a), y + .012 * a / 6.28, .0205 * S(a)) for a in [i / 14 * 2 * pi for i in range(15)]]; tube("bd", ring_, .006, "Leder", 6)
bm = bmesh.new()
for z, w in ((-.165, .052), (-.150, .062), (-.105, .062), (-.075, .050), (-.045, .056), (.045, .056), (.075, .050), (.105, .062), (.150, .062), (.165, .052)):
    for k in range(8): a = (k + .5) / 8 * 2 * pi; bm.verts.new(V(w * 1.08 * C(a), .925 + w * 1.08 * S(a), z))
bm.verts.ensure_lookup_table()
for i in range(9):
    for k in range(8): bm.faces.new((bm.verts[i * 8 + k], bm.verts[i * 8 + (k + 1) % 8], bm.verts[i * 8 + 8 + (k + 1) % 8], bm.verts[i * 8 + 8 + k]))
bm.faces.new(bm.verts[0:8]); bm.faces.new(bm.verts[72:80]); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); o = obj("ko", bm, "Schach_Eisen"); bevel(o, .004, 2, 25); smooth_by_angle(o, 30)
prop("Vorschlaghammer")
# ---- Hufeisenmagnet (Pole nach unten, Ursprung = Polfläche), rot mit blanken Polen, oben Öse
bg = [(.15 * C(a), .27 + .15 * S(a), 0) for a in [i / 20 * pi for i in range(21)]]
def eck(P, w, d, m):
    q = []
    for i, p in enumerate(P):
        a = Vector(P[min(i + 1, len(P) - 1)]) - Vector(P[max(i - 1, 0)]); a.normalize(); nx, ny = -a.y, a.x
        q.append([(p[0] + nx * w * s, p[1] + ny * w * s, d * t) for s, t in ((-1, -.8), (-.8, -1), (.8, -1), (1, -.8), (1, .8), (.8, 1), (-.8, 1), (-1, .8))])
    return loft(q, m, 40)
eck([(.15, .10, 0), (.15, .18, 0)] + bg + [(-.15, .18, 0), (-.15, .10, 0)], .045, .045, "Magnet_Rot")
for s in (-1, 1): B(s * .15, .05, 0, .088, .10, .088, "Schach_Eisen", .006)
tube("oe", [(.035 * C(a), .495 + .035 * S(a), 0) for a in [i / 24 * 2 * pi for i in range(24)]], .011, "Schach_Eisen", 8, True); prop("Hufeisenmagnet")
export(OUT)
