# „Seifenkistenrennen“: sechs Kisten, Räder, Fundkiste, Streckenkram → assets/env/kisten.glb. Front +z, Boden y = 0, Sitz ungefähr (0, .42, −.15).
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from benv import *
from mathutils import noise
HIER = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(HIER, "build_tiere.py")).read(); exec(src[src.index("def koerper"):src.index("def pferd")], globals())
j2 = open(os.path.join(HIER, "build_jahr2.py")).read(); exec(j2[j2.index("def ring"):j2.index("# ================= Auto")], globals())
HD = "Holz"
ge = open(os.path.join(HIER, "build_gericht.py")).read(); exec(ge[ge.index("def glatt"):ge.index("# ---- Richterbank")], globals())
OUT = os.path.join(HIER, "..", "assets", "env", "kisten.glb")
B = lambda x, y, z, w, h, d, m, b=0.010, ry=0.0: box("b", (x, y, z), (w, h, d), m, b, ry)
random.seed(1995); R = random.uniform; pi = math.pi; C = math.cos; S = math.sin
T = lambda P, r, m, k=8, zu=False: tube("t", P, r, m, k, zu)
VZ, HZ = .74, -.66          # Achsen
def fahrwerk(m="Eisen", h=.27, br=.56):       # Achsen, Lenkseil, Längsträger
    for z in (VZ, HZ): T([(-br, h, z), (br, h, z)], .020, m, 10); B(0, h + .035, z, .74, .06, .09, "Holz_Dunkel", .012)
    for s in (-1, 1): T([(s * .30, h + .02, VZ), (s * .16, h + .09, .30), (s * .05, h + .30, .22)], .008, "Kordel", 6)
def loch(S_, mat, dick=.03, innen=None):      # Schale aus Ringen, oben offen
    loft(S_, mat)
def wanne(P, mat, rand, innen=None, k=40):    # Schale: Liste (y, z0, z1, halbe Breite, Potenz); oben offen mit Wulst
    bm = bmesh.new(); L = []
    def rg(y, z0, z1, w, n, o=0.):
        r = []
        for i in range(k): a = 2 * pi * i / k; c, s = C(a), S(a); r.append(bm.verts.new(V(math.copysign(abs(c) ** (2 / n), c) * (w - o), y, (z0 + z1) / 2 + math.copysign(abs(s) ** (2 / n), s) * ((z1 - z0) / 2 - o))))
        return r
    A = [rg(*p) for p in P]; I = [rg(p[0] + (.03 if j == 0 else 0), *p[1:], .028) for j, p in enumerate(P)]
    for Q, um in ((A, 0), (I, 1)):
        for a, b in zip(Q, Q[1:]):
            for i in range(k): f = (a[i], a[(i + 1) % k], b[(i + 1) % k], b[i]); q = bm.faces.new(f[::-1] if um else f); q.material_index = um
        q = bm.faces.new(Q[0] if um else Q[0][::-1]); q.material_index = um
    for i in range(k): bm.faces.new((A[-1][i], A[-1][(i + 1) % k], I[-1][(i + 1) % k], I[-1][i]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces); o = obj("wa", bm, [mat, innen or mat]); smooth_by_angle(o, 50)
    y, z0, z1, w, n = P[-1]; T([(math.copysign(abs(C(a)) ** (2 / n), C(a)) * (w - .012), y, (z0 + z1) / 2 + math.copysign(abs(S(a)) ** (2 / n), S(a)) * ((z1 - z0) / 2 - .012)) for a in [2 * pi * i / k for i in range(k)]], .026, rand, 10, True); return o

# ================= Räder (Mitte im Ursprung, Achse x, Außenseite +x) =================
def rad(name, r, speichen, reif, felge, nabe, breit=.055, dick=.018):
    ax = lambda a, q, x: (x, C(a) * q, S(a) * q); N = 40
    T([ax(2 * pi * i / N, r - .012, 0) for i in range(N)], .016, reif, 8, True)
    bm = bmesh.new(); v = []
    for i in range(N): a = 2 * pi * i / N; v.append([bm.verts.new(V(*ax(a, q, x))) for q, x in ((r, -breit / 2), (r, breit / 2), (r - .012, breit / 2), (r - .055, breit * .42), (r - .055, -breit * .42), (r - .012, -breit / 2))])
    for i in range(N):
        for j in range(6): f = bm.faces.new((v[i][j], v[i][(j + 1) % 6], v[(i + 1) % N][(j + 1) % 6], v[(i + 1) % N][j])); f.material_index = 0 if j in (0, 1, 5) else 1
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces); o = obj("fe", bm, [reif, felge]); smooth_by_angle(o, 40)
    for i in range(speichen): a = 2 * pi * i / speichen; T([ax(a, .035, .004), ax(a, r * .5, .002), ax(a, r - .045, 0)], dick, felge, 8)
    for x0, x1, q in ((-.05, .05, .050), (.045, .062, .036), (.06, .085, .020)): T([(x0, 0, 0), (x1, 0, 0)], q, nabe, 16)
    prop(name)
rad("Rad_Holz", .27, 10, "Eisen", "Holz_Hell", "Eisen")
rad("Rad_Draht", .27, 22, "Leder_Schwarz", "Messing", "Messing", .05, .004)
rad("Rad_Klein", .19, 6, "Leder_Schwarz", "Eisen", "Eisen", .07, .012)
# Scheibenrad (Silberpfeil)
lathe("s", (0, 0, 0), [(.03, -.03), (.24, -.028), (.268, -.022), (.27, 0), (.268, .022), (.24, .028), (.16, .040), (.06, .052), (.03, .055)], ["Silber"], 40); T([(C(2 * pi * i / 40) * .262, 0, S(2 * pi * i / 40) * .262) for i in range(40)], .018, "Leder_Schwarz", 8, True); cyl("n", (0, .045, 0), .035, .03, "Lack_Gruen", 16, bev=.006)
for o in list(SC.collection.objects):
    if o.type == "MESH" and o.name not in ("x",) and not o.name.startswith(("Rad_",)) and o.parent is None and not o.get("fertig"): pass
from mathutils import Matrix as _M
def kippen(alt):          # alles seit „alt“ um z drehen: y → x
    for o in SC.collection.objects:
        if o.name in alt or o.type != "MESH": continue
        o.data.transform(o.matrix_world if False else _M.Translation(o.location) @ o.rotation_euler.to_matrix().to_4x4()); o.location = (0, 0, 0); o.rotation_euler = (0, 0, 0); o.data.transform(_M.Rotation(-pi / 2, 4, "Y") @ _M.Identity(4))
ALT = [o.name for o in SC.collection.objects if o.name.startswith("Rad_")]
kippen(ALT); prop("Rad_Scheibe")

# ================= 1: Filch – die SEIFENkiste: genagelte Holzkiste, Zuber vorn, Mopp als Mast, Bürsten als Stoßstange =================
fahrwerk()
for i in range(5): B(-.30 + i * .15, .335, -.02, .142, .028, 1.72, "Holz_Kiste", .006)
for s in (-1, 1):
    for j in range(3): o = B(s * .385, .425 + j * .125, -.16 - .02 * j, .026, .118, 1.30 - .10 * j, "Holz_Kiste", .006); rot(o, z=R(-.012, .012), x=R(-.008, .008))
    for z in (-.74, -.18, .38): B(s * .408, .535, z, .026, .40, .07, "Holz_Kiste", .006); [ei(s * .424, .40 + q * .125, z + R(-.01, .01), .0085, "Eisen", (.5, 1, 1), 1) for q in range(3)]
for j in range(4): B(0, .425 + j * .125, -.80 - .02 * j, .77, .118, .028, "Holz_Kiste", .006)      # hohe Rückwand
for x in (-.26, .26): B(x, .60, -.845, .07, .52, .026, "Holz_Kiste", .006)
B(0, .455, -.36, .66, .05, .46, "Stoff_Sack", .022); o = B(0, .70, -.72, .62, .42, .09, "Stoff_Sack", .04); rot(o, x=.10)
# schräge Haube aus Waschbrett
B(0, .475, .50, .77, .27, .03, "Holz_Kiste", .006); o = B(0, .60, .66, .60, .025, .52, "Holz_Hell", .006); rot(o, x=.30)
for i in range(13): a = -.22 + i * .036; T([(-.24, .616 - a * S(.30), .66 + a * C(.30)), (.24, .616 - a * S(.30), .66 + a * C(.30))], .009, "Zink", 6)
for s in (-1, 1): o = B(s * .30, .47, .72, .035, .24, .46, "Holz_Kiste", .006)
B(0, .43, .95, .66, .20, .03, "Holz_Kiste", .006)
# Eimer als Scheinwerfer
for s in (-1, 1): T([(s * .24, .50, .95), (s * .24, .50, 1.02)], .020, "Eisen", 8)
def eimer_z(x, y, z, r=.095, l=.17):
    bm = bmesh.new(); N = 24; Q = [(.70, 0), (1, l), (1.05, l), (1.05, l - .012), (.94, l - .012), (.90, .03)]; L = [[bm.verts.new(V(x + C(2 * pi * i / N) * r * q, y + S(2 * pi * i / N) * r * q, z + h)) for i in range(N)] for q, h in Q]
    for a, b in zip(L, L[1:]): [bm.faces.new((a[i], a[(i + 1) % N], b[(i + 1) % N], b[i])) for i in range(N)]
    bm.faces.new(L[0]); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); o = obj("ei", bm, "Zink"); smooth_by_angle(o, 40); ei(x, y, z + .04, r * .60, "Lampe_Warm", (1, 1, .5), 2)
for s in (-1, 1): eimer_z(s * .24, .50, 1.02)
# Bürsten-Stoßstange
B(0, .33, 1.06, .86, .07, .05, "Holz_Hell", .016)
for i in range(30): [T([(-.41 + i * .0283, .33 + q * .02, 1.085), (-.41 + i * .0283 + R(-.006, .006), .33 + q * .024, 1.15 + R(-.008, .008))], .0055, "Borsten", 4) for q in (-1, 0, 1)]
# Mast: Mopp hinten links, Flagge ist ein Putzlappen
T([(-.33, .32, -.84), (-.33, 1.86, -.86)], .015, "Holz_Hell", 10)
for i in range(46): a = 2 * pi * i / 46 * 2.4; r = .02 + .055 * (i % 5) / 5; q = R(.20, .30); T(glatt([(-.33 + C(a) * r * .3, 1.86, -.86 + S(a) * r * .3), (-.33 + C(a) * (r + .05), 1.90, -.86 + S(a) * (r + .05)), (-.33 + C(a) * (r + .10), 1.82, -.86 + S(a) * (r + .10)), (-.33 + C(a) * (r + .10), 1.86 - q, -.86 + S(a) * (r + .10))], 3), .010, "Kordel", 5)
# Lenkrad: Klobrille
T([(C(2 * pi * i / 30) * .125 * (1 if S(2 * pi * i / 30) < .3 else .94), .70 + S(2 * pi * i / 30) * .125 * .62 + .02, .33 + S(2 * pi * i / 30) * .125 * -.78) for i in range(30)], .020, "Holz_Hell", 10, True); T([(0, .72, .33), (0, .62, .46)], .014, "Eisen", 8)
# Handbremse: alter Stiefel an einem Hebel
T([(.45, .36, -.20), (.47, .72, -.06)], .012, "Eisen", 8); ei(.47, .735, -.055, .024, "Holz_Dunkel", (1, 1, 1), 2)
prop("Kiste_Filch")
# Seifenstück obenauf (Kühlerfigur)
o = B(0, .05, 0, .17, .07, .10, "Seife_Stueck", .03); prop("Seifenstueck")

# ================= 2: Fred & George – Badewanne auf Löwenfüßen, Raketen hinten =================
fahrwerk("Messing")
wanne([(.40, -.62, .62, .20, 2.2), (.44, -.76, .78, .29, 2.3), (.55, -.86, .88, .355, 2.4), (.70, -.92, .94, .39, 2.5), (.86, -.95, .98, .405, 2.5)], "Emaille", "Emaille")
for x, z in ((-.30, .56), (.30, .56), (-.30, -.54), (.30, -.54)): T(glatt([(x * .75, .47, z), (x * 1.05, .42, z), (x * 1.12, .34, z), (x * 1.0, .31, z + .02)]), dicke([.034, .030, .022, .034], 5), "Messing", 10)
# Armatur vorn als Kühlerfigur
T(glatt([(0, .86, .93), (0, 1.02, .93), (0, 1.10, .86), (0, 1.09, .74), (0, 1.02, .72)]), .022, "Messing", 12); [(T([(s * .10, .88, .93), (s * .10, .97, .93)], .016, "Messing", 10), [T([(s * .10 - .04 * C(a), .98, .93 - .04 * S(a)), (s * .10 + .04 * C(a), .98, .93 + .04 * S(a))], .008, "Messing", 8) for a in (0, pi / 2)]) for s in (-1, 1)]; T([(-.10, .90, .93), (.10, .90, .93)], .014, "Messing", 10)
for x, c in ((-.17, "Lack_Rot"), (0, "Lack_Gold"), (.17, "Lack_Rot")):       # Raketen
    T([(x, .62, -1.30), (x, .62, -.86)], .062, c, 18); T([(x, .62, -.88), (x, .62, -.76)], dicke([.062, .004], 1), "Lack_Gold" if c == "Lack_Rot" else "Lack_Rot", 18); T([(x, .62, -1.34), (x, .62, -1.29)], .040, "Kohle", 14); T([(x, .62, -1.22), (x, .62, -1.20)], .064, "Messing", 18)
T([(-.26, .54, -1.10), (.26, .54, -1.10)], .014, "Eisen", 8); T([(-.26, .54, -1.10), (-.26, .56, -.84)], .014, "Eisen", 8); T([(.26, .54, -1.10), (.26, .56, -.84)], .014, "Eisen", 8)
T([(C(2 * pi * i / 26) * .12, .86 + S(2 * pi * i / 26) * .09, .42 - S(2 * pi * i / 26) * .08) for i in range(26)], .014, "Messing", 8, True); T([(0, .86, .42), (0, .72, .60)], .012, "Messing", 8)
for i in range(16): a = R(0, 2 * pi); ei(C(a) * R(0, .30), .84, -.0 + S(a) * R(.3, .78), R(.03, .07), "Schaum", (1, .7, 1), 2)
prop("Kiste_Wanne")

# ================= 3: Hagrid – halbiertes Riesenfass mit Kuhhorn und Laterne (Maßstab schon größer) =================
fahrwerk("Eisen", .27, .66)
N = 22
for i in range(N + 1):                # Dauben als liegendes halbes Fass
    a = pi + pi * i / N; o = None; P_ = []
    bm = bmesh.new(); v = []
    for k in range(9):
        z = -.98 + 1.96 * k / 8; r = .56 - .10 * ((z / .98) ** 2)
        for d in (0, .035): b = pi * .46 / N; v.append([bm.verts.new(V(C(a + e * b) * (r - d), .96 + S(a + e * b) * (r - d), z)) for e in (-1, 1)])
    for k in range(8):
        p, q, p1, q1 = v[2 * k], v[2 * k + 1], v[2 * k + 2], v[2 * k + 3]
        for f in ((p[0], p[1], p1[1], p1[0]), (q[1], q[0], q1[0], q1[1]), (p[0], p1[0], q1[0], q[0]), (p[1], q[1], q1[1], p1[1])): bm.faces.new(f)
    for k in (0, 8): p, q = v[2 * k], v[2 * k + 1]; bm.faces.new((p[0], p[1], q[1], q[0]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces); obj("da", bm, "Holz_Fass")
for z in (-.86, -.36, .36, .86): r = .565 - .10 * ((z / .98) ** 2); T([(C(pi + pi * i / 24) * r, .96 + S(pi + pi * i / 24) * r, z) for i in range(25)], .018, "Eisen", 6)
for z in (-.92, .92):
    bm = bmesh.new(); r = .455; bm.faces.new([bm.verts.new(V(C(pi + pi * i / 24) * r, .96 + S(pi + pi * i / 24) * r, z)) for i in range(25)]); e = bmesh.ops.extrude_face_region(bm, geom=bm.faces[:]); bmesh.ops.translate(bm, vec=V(0, 0, .04), verts=[q for q in e["geom"] if isinstance(q, bmesh.types.BMVert)]); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); obj("bo", bm, "Holz_Fass")
for s in (-1, 1): T([(s * .55, .965, -.95), (s * .565, .965, 0), (s * .55, .965, .95)], .030, "Holz_Dunkel", 10)
B(0, .66, -.36, .86, .06, .42, "Holz_Dunkel", .014); polster_ = B(0, .72, -.36, .80, .09, .40, "Fell_Braun", .04)
for s in (-1, 1): T(glatt([(s * .10, .92, .97), (s * .34, .96, 1.06), (s * .50, 1.12, 1.10), (s * .52, 1.30, 1.04)]), dicke([.055, .046, .030, .006], 5), "Horn", 12)
ei(0, .90, .98, .10, "Eisen", (1, .8, .5), 2); T([(0, .98, .72), (0, 1.12, .62)], .018, "Eisen", 8); T([(-.24, 1.13, .61), (.24, 1.13, .61)], .022, "Holz_Dunkel", 10)
T([(.40, .95, .80), (.40, 1.40, .82), (.40, 1.46, .94)], .014, "Eisen", 8); lathe("l", (.40, 1.20, .97), [(.0, 0), (.06, .005), (.065, .02), (.05, .03), (.05, .15), (.065, .16), (.02, .22), (0, .23)], "Eisen", 8); ei(.40, 1.29, .97, .046, "Lampe_Warm", (1, 1.2, 1), 2); T([(.40, 1.42, .97), (.40, 1.47, .94)], .006, "Eisen", 6)
prop("Kiste_Fass")

# ================= 4: Draco – Silberpfeil =================
fahrwerk("Silber")
loft([ring(z, w, y0, y1, n) for z, w, y0, y1, n in ((1.28, .03, .42, .47, 2), (1.18, .11, .36, .53, 2.1), (1.0, .19, .32, .59, 2.2), (.70, .27, .29, .66, 2.4), (.35, .33, .27, .71, 2.6), (.10, .355, .27, .70, 2.8), (-.10, .36, .27, .56, 3.2), (-.50, .36, .27, .56, 3.2), (-.60, .345, .27, .72, 2.6), (-.72, .32, .28, .92, 2.2), (-.90, .24, .32, .90, 2.1), (-1.12, .13, .38, .72, 2), (-1.30, .03, .46, .58, 2))], "Silber", 45)
for s in (-1, 1):
    T(glatt([(s * .115, .47, 1.17), (s * .275, .50, .72), (s * .345, .52, .30), (s * .368, .50, -.20), (s * .345, .52, -.62), (s * .20, .56, -1.05)]), .012, "Lack_Gruen", 8); T(glatt([(s * .10, .43, 1.19), (s * .272, .44, .72), (s * .345, .45, .30), (s * .368, .43, -.20), (s * .34, .45, -.62), (s * .20, .50, -1.05)]), .006, "Lack_Gruen", 8)
    T([(s * .30, .36, .15), (s * .42, .34, -.10), (s * .42, .34, -.75)], .030, "Silber", 12)
B(0, .50, -.34, .56, .14, .42, "Leder_Schwarz", .05); o = B(0, .80, -.63, .44, .30, .08, "Leder_Schwarz", .035); rot(o, x=.20)
T(glatt([(-.30, .69, .14), (-.24, .82, .20), (0, .87, .23), (.24, .82, .20), (.30, .69, .14)]), .009, "Silber", 8)
T([(C(2 * pi * i / 26) * .11, .74 + S(2 * pi * i / 26) * .085, .10 - S(2 * pi * i / 26) * .07) for i in range(26)], .013, "Leder_Schwarz", 8, True)
# Schlange als Kühlerfigur
T(glatt([(0, .56, .98), (.03, .60, 1.02), (-.03, .64, 1.05), (.02, .70, 1.05), (0, .76, 1.09), (0, .765, 1.14)]), dicke([.010, .015, .017, .015, .016, .010], 5), "Silber", 10); [ei(s * .010, .775, 1.13, .005, "Lack_Gruen", (1, 1, 1), 1) for s in (-1, 1)]
o = B(0, 1.02, -.92, .02, .30, .34, "Silber", .008); rot(o, x=-.25)          # Finne
prop("Kiste_Silber")

# ================= 5: Luna – ein Riesenstiefel =================
fahrwerk("Holz_Hell")
SL = [(1.16, .10, .37, .47, 2), (1.08, .25, .33, .62, 2.3), (.92, .34, .32, .72, 2.5), (.66, .375, .32, .78, 2.6), (.36, .37, .32, .82, 2.6), (.16, .365, .32, .86, 2.6)]
loft([ring(*p) for p in SL], "Leder_Braun", 50)
wanne([(.33, -.84, .30, .34, 2.6), (.50, -.88, .28, .365, 2.6), (.80, -.86, .22, .365, 2.6), (1.02, -.86, .16, .375, 2.6), (1.10, -.87, .15, .385, 2.6)], "Leder_Braun", "Leder_Braun", "Stoff_Haus")
B(0, .325, .10, .70, .05, 2.0, "Holz_Dunkel", .02); B(0, .30, -.62, .68, .10, .50, "Holz_Dunkel", .02)
for i in range(5):       # Schnürung
    z = .20 + i * .13; y = .895 - i * .042
    T([(-.12, y - .006, z), (0, y + .016, z + .05), (.12, y - .006, z + .10)], .011, "Kordel", 6); T([(.12, y - .006, z), (0, y + .02, z + .05), (-.12, y - .006, z + .10)], .011, "Kordel", 6); [ei(s * .125, y - .010, z, .016, "Messing", (1, .5, 1), 1) for s in (-1, 1)]
for s in (-1, 1): T(glatt([(0, .92, .22), (s * .10, 1.02, .24), (s * .20, .98, .26), (s * .12, .92, .23), (0, .92, .22)]), .011, "Kordel", 6)
for i in range(9): a = 2 * pi * i / 9; ei(.372 * (1 if i % 2 else -1), .55 + (i % 3) * .14, -.70 + i * .10, .05, ["Lack_Gold", "Stoff_Violett", "Lack_Rot"][i % 3], (.12, 1, 1), 2)      # bunte Flicken
# Windrad aus Lakritz und Radieschen
T([(.30, 1.10, -.80), (.32, 1.62, -.82)], .010, "Holz_Hell", 8)
for i in range(6): a = 2 * pi * i / 6; o = B(.32 + C(a) * .11, 1.64 + S(a) * .11, -.79, .17, .06, .008, ["Lack_Rot", "Lack_Gold"][i % 2], .003); rot(o, z=a)
ei(.32, 1.64, -.775, .03, "Lack_Rot", (1, 1, 1), 2)
T([(C(2 * pi * i / 26) * .12, 1.0 + S(2 * pi * i / 26) * .08, .20 - S(2 * pi * i / 26) * .08) for i in range(26)], .013, "Holz_Hell", 8, True)
prop("Kiste_Stiefel")

# ================= 6: McGonagall – Ohrensessel im Schottenmuster =================
fahrwerk("Messing")
for s in (-1, 1): B(s * .28, .32, .04, .07, .06, 1.66, "Holz_Dunkel", .014)
B(0, .35, .55, .60, .025, .56, "Holz_Dunkel", .008); o = B(0, .43, .84, .60, .20, .03, "Holz_Dunkel", .010); rot(o, x=-.25)
B(0, .46, -.26, .66, .22, .66, "Schotten", .05); B(0, .585, -.20, .56, .13, .56, "Schotten", .05)
o = B(0, .98, -.62, .66, .86, .16, "Schotten", .06); rot(o, x=.12); o = B(0, .92, -.52, .50, .62, .10, "Schotten", .05); rot(o, x=.12)
for s in (-1, 1):
    B(s * .35, .60, -.25, .13, .34, .62, "Schotten", .045); T([(s * .35, .78, -.56), (s * .35, .785, .06)], .075, "Schotten", 16); ei(s * .35, .785, .065, .072, "Holz_Dunkel", (1, 1, .25), 2); o = B(s * .325, 1.16, -.50, .09, .46, .26, "Schotten", .04); rot(o, x=.12)
    for i in range(6): ei(s * .29, .42 + i * .055, .068, .008, "Messing", (1, 1, .5), 1)
T([(0, .36, .52), (0, .76, .34)], .014, "Messing", 8); T([(C(2 * pi * i / 26) * .13, .80 + S(2 * pi * i / 26) * .09, .33 - S(2 * pi * i / 26) * .09) for i in range(26)], .013, "Holz_Dunkel", 8, True)
# Teetablett an der Seite, Kanne festgeschraubt
B(.50, .66, .12, .02, .30, .03, "Messing", .004); lathe("t", (.53, .80, .12), [(0, 0), (.13, .002), (.14, .016), (.135, .016), (.125, .008), (0, .008)], "Messing", 28); lathe("k", (.53, .81, .12), [(0, 0), (.035, 0), (.062, .03), (.062, .06), (.035, .09), (.012, .095), (.014, .11), (0, .115)], "Porzellan", 20); T(glatt([(.585, .85, .12), (.62, .87, .12), (.63, .90, .12)]), .010, "Porzellan", 8); T(glatt([(.475, .89, .12), (.44, .87, .12), (.475, .84, .12)]), .006, "Porzellan", 8)
prop("Kiste_Sessel")

# ================= Strecke =================
# Fundkiste: Holzkiste mit Fragezeichen-Schild aus Messing
k = .60
for s in (-1, 1):
    for t in (-1, 1): B(s * .27, .30, t * .27, .07, k, .07, "Holz_Dunkel", .012); B(0, .30 + s * .27, t * .27, k, .07, .07, "Holz_Dunkel", .012); B(s * .27, .30 + t * .27, 0, .07, .07, k, "Holz_Dunkel", .012)
B(0, .30, 0, .50, .50, .50, "Holz_Hell", .01)
for q in range(4):
    a = q * pi / 2; P_ = glatt([(-.09, .40, .262), (-.05, .46, .262), (.04, .46, .262), (.09, .40, .262), (.06, .33, .262), (.0, .29, .262), (0, .22, .262)]); T([(x * C(a) + z * S(a), y, -x * S(a) + z * C(a)) for x, y, z in P_], .018, "Messing", 8); ei(.262 * S(a), .155, .262 * C(a), .024, "Messing", (1, 1, 1), 2)
prop("Fundkiste")
# Strohballen
for i in range(1): o = B(0, .24, 0, 1.10, .48, .55, "Stroh", .05)
for x in (-.28, .28): T([(x, .0, .285), (x, .485, .285), (x, .485, -.285), (x, .0, -.285)], .008, "Kordel", 6)
for i in range(70): x, y, z = R(-.55, .55), R(.02, .48), random.choice((-.28, .28)); T([(x, y, z), (x + R(-.07, .07), y + R(-.05, .05), z * 1.12)], .003, "Stroh", 3)
prop("Strohballen")
# Zielbogen 11 m breit
for s in (-1, 1):
    T([(s * 5.9, 0, 0), (s * 5.9, 4.9, 0)], .11, "Holz_Dunkel", 14); T([(s * 5.9, 2.2, 0), (s * 5.9, 2.35, 0)], .125, "Messing", 14); ei(s * 5.9, 5.0, 0, .17, "Messing", (1, 1, 1), 3); T([(s * 5.9, 0, 0), (s * 5.9, .30, 0)], .16, "Stein_Trim", 14)
    [T([(s * 5.9, 3.1, 0), (s * 5.9 - s * .05, 0, t * 1.5)], .05, "Holz_Dunkel", 10) for t in (-1, 1)]
T([(-5.9, 4.6, 0), (5.9, 4.6, 0)], .05, "Holz_Dunkel", 10)
prop("Rennbogen")
# Richtungsschild mit Pfeil (zeigt nach +x)
T([(0, 0, 0), (0, 1.5, 0)], .045, "Holz_Dunkel", 10); prism("p", (0, .95, .06), "z", [(-.65, 0), (.35, 0), (.35, -.12), (.75, .22), (.35, .56), (.35, .44), (-.65, .44)], .045, "Lack_Rot"); prism("p", (0, .99, .09), "z", [(-.60, 0), (.38, 0), (.38, -.05), (.66, .18), (.38, .41), (.38, .36), (-.60, .36)], .02, "Holz_Weiss")
prop("Pfeilschild")
# Seifenpfütze, Klobürste, Mülltonnendeckel
bm = bmesh.new(); N = 40; mi = bm.verts.new(V(0, .035, 0)); L = []
for q, h in ((.35, .034), (.75, .028), (1, 0)): L.append([bm.verts.new(V(C(2 * pi * i / N) * q * (.95 + .14 * S(3 * 2 * pi * i / N) + .08 * S(5 * 2 * pi * i / N + 1)), h, S(2 * pi * i / N) * q * (.95 + .14 * S(3 * 2 * pi * i / N) + .08 * S(5 * 2 * pi * i / N + 1)))) for i in range(N)])
for i in range(N): bm.faces.new((mi, L[0][(i + 1) % N], L[0][i])); [bm.faces.new((a[i], a[(i + 1) % N], b[(i + 1) % N], b[i])) for a, b in zip(L, L[1:])]
bmesh.ops.recalc_face_normals(bm, faces=bm.faces); o = obj("pf", bm, "Seifenlauge"); smooth_by_angle(o, 80)
for i in range(34): a, q = R(0, 2 * pi), R(.1, .95) ** .6; ei(C(a) * q * .9, .035, S(a) * q * .9, R(.02, .07), "Schaum", (1, .7, 1), 1)
prop("Seifenpfuetze")
T([(0, 0, -.30), (0, 0, .16)], .014, "Porzellan", 10); ei(0, 0, -.31, .022, "Porzellan", (1, 1, 1), 2)
for i in range(150): a, z, r = R(0, 2 * pi), R(.10, .30), .065; T([(C(a) * .01, S(a) * .01, z), (C(a) * r, S(a) * r, z + R(-.01, .02))], .003, "Borsten", 3)
prop("Klobuerste_Flug")
lathe("d", (0, 0, 0), [(0, .09), (.10, .085), (.30, .055), (.44, .02), (.47, 0), (.47, -.03), (.455, -.03), (.45, .0), (.30, .04), (0, .07)], "Zink", 40); T(glatt([(-.09, .085, 0), (-.08, .14, 0), (.08, .14, 0), (.09, .085, 0)]), .012, "Zink", 8)
[T([(C(2 * pi * i / 40) * r, y, S(2 * pi * i / 40) * r) for i in range(40)], .007, "Zink", 6, True) for r, y in ((.20, .073), (.36, .043))]
prop("Tonnendeckel")
export(OUT)
