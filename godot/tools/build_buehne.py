# „Vorhang auf!“: Bühnentechnik und Pappkulissen → assets/env/buehne.glb. Vorderseite +z, Boden y = 0.
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from benv import *
from mathutils import noise
HIER = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(HIER, "build_tiere.py")).read(); exec(src[src.index("def koerper"):src.index("def pferd")], globals())
j2 = open(os.path.join(HIER, "build_jahr2.py")).read(); exec(j2[j2.index("def ring"):j2.index("# ================= Auto")], globals())
HD = "Holz"
ge = open(os.path.join(HIER, "build_gericht.py")).read(); exec(ge[ge.index("def glatt"):ge.index("# ---- Richterbank")], globals())
OUT = os.path.join(HIER, "..", "assets", "env", "buehne.glb")
B = lambda x, y, z, w, h, d, m, b=0.010, ry=0.0: box("b", (x, y, z), (w, h, d), m, b, ry)
random.seed(1993); R = random.uniform; pi = math.pi; C = math.cos; S = math.sin
T = lambda P, r, m, k=8, zu=False: tube("t", P, r, m, k, zu)
KR = lambda n, r, y=0.0, z=0.0, ax="z": [((C(2 * pi * i / n) * r, y + S(2 * pi * i / n) * r, z) if ax == "z" else (z, y + S(2 * pi * i / n) * r, C(2 * pi * i / n) * r)) for i in range(n)]

# ---- Donnerblech: Galgen und (getrennt) das Blech, Ursprung am oberen Rand
for s in (-1, 1):
    T([(s * .78, 0, 0), (s * .78, 2.42, 0)], .040, "Holz_Dunkel", 12); T([(s * .78, .85, 0), (s * .78, .03, .42)], .024, "Holz_Dunkel", 8); T([(s * .78, .85, 0), (s * .78, .03, -.42)], .024, "Holz_Dunkel", 8); B(s * .78, .03, 0, .10, .06, .95, "Holz_Dunkel", .014)
T([(-.92, 2.38, 0), (.92, 2.38, 0)], .036, "Holz_Dunkel", 12)
for s in (-1, 1): T(KR(14, .052, 2.38, 0, "x") and [(s * .42 + .0, 2.38 + S(a) * .052, C(a) * .052) for a in [2 * pi * i / 14 for i in range(14)]], .009, "Eisen", 6, True); [ei(s * .78, 2.44, 0, .055, "Messing", (1, 1, 1), 2)]
prop("Donnergalgen")
bm = bmesh.new(); NX, NY = 26, 34; G_ = []
for j in range(NY + 1):
    z_ = []
    for i in range(NX + 1):
        x = (i / NX - .5) * 1.18; y = -.18 - j / NY * 1.62; w = .035 * noise.noise(Vector((x * 2.2, y * 2.6, 3))) * (.3 + j / NY) + .018 * S(y * 9 + x * 3) * (j / NY); z_.append(bm.verts.new(V(x, y, w)))
    G_.append(z_)
for j in range(NY):
    for i in range(NX): bm.faces.new((G_[j][i], G_[j + 1][i], G_[j + 1][i + 1], G_[j][i + 1]))
bmesh.ops.recalc_face_normals(bm, faces=bm.faces); o = obj("bl", bm, "Zink"); so = o.modifiers.new("s", "SOLIDIFY"); so.thickness = .006; bake(o); smooth_by_angle(o, 40)
B(0, -.17, 0, 1.24, .07, .035, "Holz_Hell", .008); [kette([(s * .42, .0, 0), (s * .42, -.15, 0)], .006, .032) for s in (-1, 1)]
for s in (-1, 1): T(glatt([(s * .40, -1.62, .012), (s * .40, -1.60, .09), (s * .20, -1.60, .09), (s * .20, -1.62, .012)]), .012, "Eisen", 8)
prop("Donnerblech")

# ---- Windmaschine: Bock, Trommel mit Latten (getrennt, Achse x), Segeltuch darüber
for s in (-1, 1):
    for q in (-1, 1): T([(s * .62, .92, 0), (s * .62, 0, q * .44)], .034, "Holz", 10)
    B(s * .62, .30, 0, .05, .07, .62, "Holz", .01); B(s * .62, .94, 0, .09, .14, .16, "Eisen", .02)
for q in (-1, 1): B(0, .30, q * .31, 1.26, .07, .05, "Holz", .01); B(0, .03, q * .44, 1.40, .06, .08, "Holz", .014)
bm = bmesh.new(); L = []
for i in range(25):
    a = -.25 * pi + 1.5 * pi * i / 24; r = .475 if 2 < i < 22 else .50; L.append([bm.verts.new(V(-.46 + .92 * j / 8, .92 + S(a) * r + .006 * S(j * 2.3 + i), C(a) * r)) for j in range(9)])
for a, b in zip(L, L[1:]): [bm.faces.new((a[j], a[j + 1], b[j + 1], b[j])) for j in range(8)]
o = obj("tu", bm, "Sackleinen"); so = o.modifiers.new("s", "SOLIDIFY"); so.thickness = .012; bake(o); smooth_by_angle(o, 60)
prop("Windmaschine")
for s in (-.44, 0, .44): T(KR(28, .40, 0, s, "x"), .022, "Holz_Hell", 8, True); [T([(s, 0, 0), (s, S(a) * .40, C(a) * .40)], .016, "Holz_Hell", 6) for a in [2 * pi * i / 6 for i in range(6)]]
for i in range(16): a = 2 * pi * i / 16; o = B(0, S(a) * .425, C(a) * .425, .96, .020, .055, "Holz_Kiste", .005); rot(o, x=a + pi / 2)
T([(-.74, 0, 0), (.80, 0, 0)], .024, "Eisen", 10); T([(.80, 0, 0), (.80, .26, 0)], .018, "Eisen", 8); T([(.80, .26, 0), (.98, .26, 0)], .024, "Holz_Hell", 10)
prop("Windtrommel")

# ---- Seilwinde (Vorhang, Kulissen, Flugseil): Bock und Rolle mit Kurbel (Achse x)
for s in (-1, 1): B(s * .34, .42, 0, .07, .84, .30, "Holz_Dunkel", .016); B(s * .34, .03, 0, .12, .06, .62, "Holz_Dunkel", .014); B(s * .34, .80, 0, .10, .16, .20, "Eisen", .02)
B(0, .12, 0, .66, .10, .14, "Holz_Dunkel", .012); B(0, .60, -.13, .66, .10, .05, "Holz_Dunkel", .010)
prop("Winde")
cylx("w", (0, 0, 0), .085, .60, "Holz_Hell", "x", 24, .008); [cylx("w", (s * .285, 0, 0), .19, .030, "Holz", "x", 28, .008) for s in (-1, 1)]
for lage in range(2):
    n = 13; T([(-.25 + .50 * (i / (n * 16)), S(2 * pi * i / 16) * (.102 + .026 * lage), C(2 * pi * i / 16) * (.102 + .026 * lage)) for i in range(n * 16 + 1)], .0165, "Kordel", 6)
T([(-.44, 0, 0), (.50, 0, 0)], .022, "Eisen", 10); T([(.50, 0, 0), (.50, .30, 0)], .017, "Eisen", 8); T([(.50, .30, 0), (.68, .30, 0)], .023, "Holz_Hell", 10); T([(-.44, 0, 0), (-.44, -.30, 0)], .017, "Eisen", 8); T([(-.44, -.30, 0), (-.60, -.30, 0)], .023, "Holz_Hell", 10)
prop("Winde_Rolle")

# ---- Kalklicht-Scheinwerfer: Dreibein und Kopf (getrennt, Ursprung im Gelenk, strahlt nach +z)
for i in range(3): a = 2 * pi * i / 3 + pi / 6; T([(0, .95, 0), (C(a) * .46, 0, S(a) * .46)], .022, "Eisen", 8); ei(C(a) * .46, .02, S(a) * .46, .035, "Messing", (1, .6, 1), 2)
T([(0, .60, 0), (0, 1.42, 0)], .030, "Messing", 12); T(KR(16, .06, 0, 0) and [(C(a) * .05, .95, S(a) * .05) for a in [2 * pi * i / 16 for i in range(16)]], .020, "Eisen", 6, True)
T(glatt([(-.27, 1.62, 0), (-.27, 1.48, 0), (-.12, 1.42, 0), (.12, 1.42, 0), (.27, 1.48, 0), (.27, 1.62, 0)]), .018, "Eisen", 8)
prop("Scheinwerfer_Fuss")
lathe("g", (0, 0, 0), [(.0, -.30), (.13, -.29), (.20, -.22), (.225, -.05), (.225, .16), (.245, .18), (.245, .22), (.215, .22), (.205, .16), (.19, -.05), (.10, -.18), (0, -.20)], "Eisen", 36); lathe("r", (0, 0, 0), [(0, -.16), (.10, -.13), (.17, -.04), (.20, .10)], "Messing", 30); ei(0, .12, 0, .19, "Glas_Hell", (1, .16, 1), 3); ei(0, -.02, 0, .050, "Lampe_Warm", (1, 1, 1), 2)
for o in list(SC.collection.objects):
    pass
def nach_vorn():
    from mathutils import Matrix as _M
    for o in SC.collection.objects:
        if o.type != "MESH" or o.name.split(".")[0] not in ("g", "r", "ei", "Ei"): continue
KOPF_ = [o for o in SC.collection.objects if o.type == "MESH" and o.name.split(".")[0] in ("g", "r")] + [o for o in SC.collection.objects if o.type == "MESH" and o.name.lower().startswith("ei")]
from mathutils import Matrix as _M
for o in set(KOPF_):          # Achse y → z (Spiel) heißt: in Blender z → −y
    o.data.transform(_M.Rotation(pi / 2, 4, "X") @ _M.Translation(o.location) @ o.rotation_euler.to_matrix().to_4x4() @ _M.Diagonal((*o.scale, 1))); o.location = (0, 0, 0); o.rotation_euler = (0, 0, 0); o.scale = (1, 1, 1)
for s in (-1, 1): T([(s * .20, 0, 0), (s * .30, 0, 0)], .022, "Messing", 10)
for q in range(4):
    a = q * pi / 2; o = B(C(a) * .27, S(a) * .27, .29, .012 if q % 2 == 0 else .36, .36 if q % 2 == 0 else .012, .19, "Eisen", .003); rot(o, y=(-.42 * C(a)), x=(.42 * S(a)))
T([(0, .22, -.10), (0, .33, -.10), (0, .33, .02)], .014, "Eisen", 6); [T([(-.06, .225, -.16 + i * .05), (.06, .225, -.16 + i * .05)], .008, "Kohle", 6) for i in range(4)]
prop("Scheinwerfer_Kopf")

# ---- Nebelkessel: Dreibein, Kessel, Blasebalg, Rohr
lathe("k", (0, .22, 0), [(0, 0), (.16, .02), (.30, .12), (.35, .27), (.33, .42), (.28, .50), (.33, .54), (.33, .57), (.27, .56), (.24, .50), (.30, .40), (.30, .27), (.24, .12), (0, .06)], "Eisen", 40)
for i in range(3): a = 2 * pi * i / 3; T([(C(a) * .26, .34, S(a) * .26), (C(a) * .40, .0, S(a) * .40)], .028, "Eisen", 8)
cyl("s", (0, .66, 0), .27, .01, "Seifenlauge", 32)
for s in (-1, 1): T([(s * .33 , .66 + S(a) * .06, C(a) * .06) for a in [2 * pi * i / 12 for i in range(12)]], .012, "Eisen", 6, True)
for i in range(6): a = 2 * pi * i / 6 + R(-.2, .2); o = B(C(a) * .10, .06, S(a) * .10, .07, .07, .36, "Holz_Kiste", .02, a + pi / 2)
for y in (.205, .440):
    bm = bmesh.new(); Q = [(-.26, -.05), (-.10, -.17), (.16, -.17), (.24, -.08), (.24, .08), (.16, .17), (-.10, .17), (-.26, .05)]; f = bm.faces.new([bm.verts.new(V(.72 + a, y, b)) for a, b in Q]); r = bmesh.ops.extrude_face_region(bm, geom=[f]); bmesh.ops.translate(bm, verts=[v for v in r["geom"] if isinstance(v, bmesh.types.BMVert)], vec=V(0, .026, 0)); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); obj("p", bm, "Holz_Hell")
for i in range(6): f = .75 + .25 * (i % 2); T([(.72 + C(2 * pi * j / 20) * .21 * f, .235 + i * .034, S(2 * pi * j / 20) * .15 * f) for j in range(20)], .021, "Leder_Braun", 6, True)
T([(.48, .22, 0), (.20, .10, 0)], .022, "Messing", 8); T([(.94, .455, 0), (1.18, .50, 0)], .018, "Holz_Hell", 8); T([(.94, .20, 0), (1.18, .19, 0)], .018, "Holz_Hell", 8)
prop("Nebelkessel")

# ---- Falltürhebel (Griff getrennt, Ursprung unten)
B(0, .06, 0, .34, .12, .62, "Eisen", .02); [B(s * .09, .17, 0, .03, .20, .44, "Eisen", .012) for s in (-1, 1)]; [ei(sx * .13, .125, sz * .26, .018, "Messing", (1, .6, 1), 2) for sx in (-1, 1) for sz in (-1, 1)]
T([(.09, .27 + .02 * S(pi * i / 12), -.20 + .40 * i / 12) for i in range(13)], .010, "Messing", 6); prop("Hebel")
T([(0, 0, 0), (0, .92, 0)], .024, "Eisen", 10); T([(0, .92, 0), (0, 1.14, 0)], .034, "Holz_Hell", 12); ei(0, 1.15, 0, .038, "Messing", (1, 1, 1), 2); cylx("a", (0, 0, 0), .045, .20, "Eisen", "x", 16, .006); prop("Hebel_Griff")

# ---- Rampenlicht in Muschel, Pult mit Regiebuch
bm = bmesh.new(); L = []
for i in range(13):
    a = pi * i / 12; L.append([bm.verts.new(V(-C(a) * r_ * (1 + .05 * S(i * pi)), .02 + S(a) * r_ * .9, -.06 + z_ - .02 * (i % 2))) for r_, z_ in ((.03, .06), (.10, .0), (.17, .02), (.21, .07))])
for a, b in zip(L, L[1:]): [bm.faces.new((a[j], b[j], b[j + 1], a[j + 1])) for j in range(3)]
o = obj("mu", bm, "Messing"); so = o.modifiers.new("s", "SOLIDIFY"); so.thickness = .008; bake(o); smooth_by_angle(o, 50); cyl("k", (0, .05, .05), .026, .10, "Wachs", 14, bev=.006); ei(0, .135, .05, .016, "Lampe_Warm", (.7, 1.7, .7), 2); B(0, .008, .03, .30, .016, .20, "Holz_Dunkel", .004)
prop("Rampenlicht")

# ---- Pappkulissen (doppelt sichtbar): Baum mit Gesichtsloch, Busch, Mond, Wolke, Goldrahmen
def pappe(P, m, z=0., d=.022): prism("pa", (0, 0, z), "z", P, d, m)
def wolke_p(cx, cy, w, h, n, zacken=.16):
    return [(cx + C(a) * w * (1 + zacken * abs(S(n * a / 2))), cy + S(a) * h * (1 + zacken * abs(S(n * a / 2)))) for a in [2 * pi * i / (n * 6) for i in range(n * 6)]]
pappe([(-.30, 0), (.30, 0), (.20, .35), (.18, 1.05), (-.18, 1.05), (-.20, .35)], "Pappe_Braun", 0)
def loch(P, cx, cy, rx, ry, m, z, d=.022):
    o = prism("pa", (0, 0, z), "z", P, d, m); cu = prism("cu", (0, 0, z - .2), "z", [(cx + C(2 * pi * i / 28) * rx, cy + S(2 * pi * i / 28) * ry) for i in range(28)], .6, None); subtract(o, [cu]); return o
loch(wolke_p(0, 1.62, .72, .74, 9), 0, 1.50, .125, .165, "Pappe_Gruen", .03)
for x, y, q in ((-.42, 1.95, .16), (.38, 2.0, .18), (.45, 1.40, .13), (-.40, 1.32, .12), (0, 2.12, .13)): pappe(wolke_p(x, y, q, q * .8, 6), "Pappe_Hellgruen", .054, .006)
for x, y in ((-.30, 1.70), (.52, 1.72), (.18, 2.12), (-.12, 1.14)): pappe([(x + C(2 * pi * i / 18) * .055, y + S(2 * pi * i / 18) * .055) for i in range(18)], "Pappe_Rot", .062, .006)
B(0, .75, -.03, .05, 1.10, .04, "Holz_Hell", .006); prop("Baum_Pappe")
pappe(wolke_p(0, .34, .72, .36, 11), "Pappe_Gruen"); [pappe(wolke_p(x, y, .16, .10, 6), "Pappe_Hellgruen", .024, .006) for x, y in ((-.36, .42), (.30, .50), (.02, .26))]; o = B(0, .30, -.16, .04, .62, .04, "Holz_Hell", .006); rot(o, x=.42); prop("Busch_Pappe")
pappe(wolke_p(0, 0, .95, .34, 11, .22), "Pappe_Weiss"); pappe(wolke_p(-.2, -.06, .55, .17, 8), "Pappe_Grau", .024, .005); [T([(s * .55, .15, 0), (s * .55, 7.0, 0)], .008, "Kordel", 5) for s in (-1, 1)]; prop("Wolke_Pappe")
pappe([(C(a) * .52, S(a) * .52) for a in [2 * pi * i / 48 for i in range(48)]], "Pappe_Gelb"); [pappe([(x + C(a) * q, y + S(a) * q) for a in [2 * pi * i / 18 for i in range(18)]], "Pappe_Ocker", .024, .005) for x, y, q in ((-.2, .18, .10), (.18, -.1, .13), (-.1, -.26, .07), (.25, .27, .06))]; T([(0, .5, 0), (0, 7.0, 0)], .008, "Kordel", 5); prop("Mond_Pappe")
# Rahmen fürs Riesenporträt 3,0 × 3,8 (Mitte)
def leiste(z, br, d, m):
    for s in (-1, 1): B(s * (1.5 + br / 2), 0, z, br, 3.8 + 2 * br, d, m, .03); B(0, s * (1.9 + br / 2), z, 3.0 + 2 * br, br, d, m, .03)
leiste(0, .26, .10, "Gold"); leiste(.05, .10, .10, "Gold")
for i in range(56):
    u = i / 56 * 13.6; x, y = (-1.5 + u, 1.9 + .13) if u < 3 else ((1.63, 1.9 - (u - 3)) if u < 6.8 else ((1.5 - (u - 6.8), -2.03) if u < 9.8 else (-1.63, -1.9 + (u - 9.8)))); ei(x, y, .085, .062, "Gold", (1, 1, .6), 2)
for sx in (-1, 1):
    for sy in (-1, 1): [T(glatt([(sx * 1.62, sy * 2.02, .09), (sx * (1.62 + .16 * C(a)), sy * (2.02 + .16 * S(a)), .14), (sx * (1.62 + .26 * C(a + .5)), sy * (2.02 + .26 * S(a + .5)), .08)]), .035, "Gold", 8) for a in (0, .8, 1.6)]
prop("Riesenrahmen")

# ---- Kostüme für den Kopf (Ursprung am Scheitel): Todesfee, Werwolf, Yeti, Krone
def straehnen(n, m, l0, l1, r=.016, vorn=False, breit=.125, wirr=.03):
    for i in range(n):
        a = R(0, 2 * pi); 
        if not vorn and S(a) > .52: continue
        x, z = C(a) * breit * .86, S(a) * breit; l = R(l0, l1); T(glatt([(x * .25, .012, z * .25 - .01), (x * .8, -.015, z * .8 - .01), (x * 1.12 + R(-.01, .01), -.10, z * 1.12 - .01), (x * 1.25 + R(-wirr, wirr), -.10 - l * .5, z * 1.2 - .02 + R(-wirr, wirr)), (x * 1.3 + R(-wirr, wirr) * 2, -.10 - l, z * 1.2 - .03 + R(-wirr, wirr) * 2)], 3), r, m, 5)
straehnen(150, "Pappe_Hellgruen", .28, .62); prop("Kopf_Todesfee")
straehnen(90, "Fell_Braun", .05, .14, .014); 
for s in (-1, 1): prism("oh", (s * .085, .0, -.02), "z", [(-.045, -.02), (.045, -.02), (s * .02, .13)], .022, "Fell_Braun")
prism("na", (0, -.155, .10), "z", [(-.05, -.035), (.05, -.035), (.04, .03), (-.04, .03)], .11, "Pappe_Braun"); ei(0, -.125, .215, .022, "Kohle", (1.2, .8, .7), 2)
[prism("za", (s * .028, -.215, .17), "z", [(-.012, .03), (.012, .03), (0, -.018)], .012, "Pappe_Weiss") for s in (-1, 1)]; T([(-.12, -.10, 0), (-.06, -.15, .11)], .003, "Kordel", 4); T([(.12, -.10, 0), (.06, -.15, .11)], .003, "Kordel", 4); prop("Kopf_Werwolf")
straehnen(230, "Fell_Weiss", .16, .42, .020, False, .15, .05)
for s in (-1, 1): T(glatt([(s * .07, .02, 0), (s * .15, .06, .01), (s * .20, .16, .04), (s * .17, .24, .08)]), .026, "Pappe_Ocker", 8)
prop("Kopf_Yeti")
lathe("kr", (0, 0, 0), [(.115, -.03), (.125, -.03), (.130, .03), (.120, .03)], "Gold", 32)
for i in range(8): a = 2 * pi * i / 8; o = prism("z", (0, 0, 0), "z", [(-.036, .02), (.036, .02), (0, .115)], .008, "Gold"); rot(o, y=a); o.location = V(S(a) * .122, 0, C(a) * .122); ei(S(a) * .126, .122, C(a) * .126, .012, "Edelstein" if i % 2 else "Gold", (1, 1, 1), 1)
prop("Kopf_Krone")
export(OUT)
