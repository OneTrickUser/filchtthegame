# Jahr 2 → assets/env/jahr2.glb: Peitschende Weide (Stamm + zweiteilige Äste zum Schlagen), hellblaues Auto mit abfallenden Teilen,
# Alraunen, Ohrenschützer, Basilisk (Kopf, Kiefer, Glieder, Schwanzspitze), Zauberstab, Spiegelscherbe, Wasserpfütze
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from benv import *
from mathutils import noise
src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "build_tiere.py")).read()
exec(src[src.index("def koerper"):src.index("def pferd")], globals())
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "env", "jahr2.glb")
B = lambda x, y, z, w, h, d, m, b=0.012: box("b", (x, y, z), (w, h, d), m, b)
random.seed(22); R = random.uniform; pi = math.pi

def ring(z, w, y0, y1, n, k=36):      # abgerundetes Rechteck (Superellipse) quer zur Fahrtrichtung
    P = []
    for i in range(k):
        a = 2 * pi * i / k; c, s = math.cos(a), math.sin(a)
        P.append((math.copysign(abs(c) ** (2 / n), c) * w, (y0 + y1) / 2 + math.copysign(abs(s) ** (2 / n), s) * (y1 - y0) / 2, z))
    return P
def loft(S, mat, winkel=40):
    bm = bmesh.new(); L = [[bm.verts.new(V(*p)) for p in s] for s in S]
    for a, b in zip(L, L[1:]):
        for i in range(len(a)): bm.faces.new((a[i], a[(i + 1) % len(a)], b[(i + 1) % len(a)], b[i]))
    bm.faces.new(L[0]); bm.faces.new(L[-1]); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); o = obj("lo", bm, mat); smooth_by_angle(o, winkel); return o

# ================= Auto (kleiner englischer Wagen der 60er, Front +z, Länge 3,9 m) =================
PR = [(-1.93, .60, .42, .84, 5), (-1.90, .70, .36, .90, 6), (-1.80, .75, .30, .94, 7), (-1.40, .77, .26, .93, 7), (-.80, .775, .25, .92, 7), (0, .775, .25, .91, 7), (.60, .77, .25, .90, 7), (.95, .765, .25, .885, 7), (1.40, .755, .27, .85, 6.5),
      (1.75, .74, .32, .82, 6), (1.88, .69, .37, .79, 5), (1.91, .60, .42, .74, 5)]
loft([ring(*p) for p in PR], "Lack_Hellblau")
for s in (-1, 1):       # Heckflossen, Zierleiste, Griff, Radlauf, Tür­fuge
    tube("fl", [(s * .70, .93, -.9), (s * .715, .965, -1.35), (s * .72, 1.0, -1.72), (s * .71, .95, -1.93)], [.02, .045, .055, .035], "Lack_Hellblau", 10)
    tube("zl", [(s * .782, .66, 1.75), (s * .792, .66, .5), (s * .792, .66, -1.75)], .010, "Chrom", 6)
    for z in (.58, -.46): B(s * .779, .60, z, .006, .56, .012, "Gummi", 0)
    B(s * .80, .76, -.34, .02, .022, .13, "Chrom", .006)
    for z in (1.18, -1.18):
        cylx("rk", (s * .72, .30, z), .345, .13, "Gummi", "x", 30, .01)
        o = lathe("rf", (0, 0, 0), [(.20, -.075), (.285, -.07), (.30, -.03), (.30, .03), (.285, .07), (.20, .075), (.20, -.075)], "Gummi", 30); rot(o, z=pi / 2); o.location = V(s * .73, .29, z)
        o = lathe("fe", (0, 0, 0), [(0, .035), (.05, .04), (.06, .025), (.13, .02), (.17, .045), (.205, .04), (.205, -.04), (0, -.04)], "Chrom", 26); rot(o, z=-s * pi / 2); o.location = V(s * .765, .29, z)
    # Scheinwerfer und Rücklichter
    o = lathe("sw", (0, 0, 0), [(.0, .045), (.05, .040), (.085, .02), (.092, 0), (.0, 0)], "Autolampe", 24); rot(o, x=pi / 2); o.location = V(s * .52, .66, 1.885)
    o = lathe("sr", (0, 0, 0), [(.088, 0), (.112, 0), (.112, .03), (.098, .045), (.088, .03), (.088, 0)], "Chrom", 26); rot(o, x=pi / 2); o.location = V(s * .52, .66, 1.875)
    ei(s * .62, .72, -1.915, .055, "Edelstein", (.8, 1.35, .6), 2)
for k in range(5): B(0, .54 + k * .042, 1.915, .74, .016, .02, "Chrom", .004)
B(0, .62, 1.90, .78, .25, .02, "Gummi", .004); B(0, .5, -1.945, .42, .11, .012, "Emaille", .003)
# Kabine mit nach innen geneigter Heckscheibe
G0 = [(.70, .62, .90), (.58, .10, 1.36), (.58, -.98, 1.37), (.70, -.72, .91)]
bm = bmesh.new(); W = {s: [bm.verts.new(V(s * x, y, z)) for x, z, y in G0] for s in (-1, 1)}
bm.faces.new(W[1]); bm.faces.new(W[-1][::-1])
for i in range(4): bm.faces.new((W[1][i], W[-1][i], W[-1][(i + 1) % 4], W[1][(i + 1) % 4]))
bmesh.ops.recalc_face_normals(bm, faces=bm.faces); obj("gl", bm, "Glas_Auto")
for s in (-1, 1):
    for a, b, r in ((0, 1, .022), (3, 2, .035)): tube("sl", [(s * G0[a][0], G0[a][2] - .02, G0[a][1]), (s * G0[b][0], G0[b][2], G0[b][1])], r, "Lack_Hellblau", 10)
    tube("ms", [(s * .705, .90, -.12), (s * .585, 1.36, -.16)], .020, "Lack_Hellblau", 8); tube("rl", [(s * .71, .905, .62), (s * .71, .915, -.72)], .014, "Chrom", 6)
loft([ring(z, w, y - h, y + h, 4) for z, w, y, h in ((.17, .50, 1.37, .012), (.13, .60, 1.385, .03), (-.4, .625, 1.405, .042), (-.98, .62, 1.395, .038), (-1.10, .56, 1.385, .018))], "Lack_Weiss")
o = tube("lr", [(.36 + math.cos(a) * .17, .90 + math.sin(a) * .15, .30 - math.sin(a) * .08) for a in [k * pi / 9 for k in range(18)]], .012, "Gummi", 8, True)
for x in (-.34, .34): B(x, .80, -.28, .46, .5, .12, "Leder_Braun", .05)
B(0, .80, -.78, 1.1, .4, .12, "Leder_Braun", .05)
prop("Auto")
# lose Teile
tube("st", [(-.78, .0, -.22), (-.77, 0, -.05), (-.66, 0, .04), (0, 0, .08), (.66, 0, .04), (.77, 0, -.05), (.78, 0, -.22)], .042, "Chrom", 14); [ei(s * .3, .06, .06, .05, "Chrom", (.7, 1.6, .7), 2) for s in (-1, 1)]; prop("Auto_Stossstange")
o = lathe("sp", (0, 0, 0), [(0, .01), (.085, .01), (.095, 0), (.08, -.04), (0, -.06)], "Chrom", 24); tube("sa", [(0, -.05, 0), (0, -.12, .02), (.02, -.17, .04)], .012, "Chrom", 8); prop("Auto_Spiegel")
lathe("ka", (0, 0, 0), [(0, .055), (.05, .06), (.06, .045), (.13, .04), (.17, .06), (.205, .05), (.215, .0), (.205, 0), (.16, .03), (0, .03)], "Chrom", 30); prop("Auto_Radkappe")
tube("au", [(0, .05, -.5), (0, .06, 0), (.03, .05, .42)], .032, "Stahl", 12); cylx("to", (0, .09, -.05), .085, .55, "Stahl", "z", 18, .02); prop("Auto_Auspuff")

# ================= Peitschende Weide =================
T = [[(0, -.5, 0, 1.15), (.1, .6, .05, .92), (.25, 1.8, .0, .82), (.05, 3.0, -.1, .84), (-.15, 4.0, .0, 1.0), (0, 4.8, .1, 1.05)], [(0, 4.4, 0, 1.15, 1.1), (.1, 5.3, .1, .95)]]
for k in range(9):       # Wurzeln
    a = k / 9 * 2 * pi + R(-.2, .2); l = R(1.7, 2.9); T.append([(math.cos(a) * .6, .75, math.sin(a) * .6, .42), (math.cos(a) * 1.25, .22, math.sin(a) * 1.25, .30), (math.cos(a) * l, -.12, math.sin(a) * l, .17)])
for k in range(13):      # Stümpfe der alten Äste rund um den Kopf
    a = k / 13 * 2 * pi + R(-.2, .2); h = R(3.9, 5.5); e = R(1.35, 1.8); T.append([(math.cos(a) * .6, h, math.sin(a) * .6, .40), (math.cos(a) * e, h + R(.2, .7), math.sin(a) * e, R(.24, .32))])
for k in range(8): a = R(0, 2 * pi); y = R(.6, 3.8); T.append([(math.cos(a) * .72, y, math.sin(a) * .72, R(.2, .34))])      # Knorren
st = koerper(T, "Rinde_Weide", 0.085, 4, 0.75)
for v in st.data.vertices:      # tiefe, senkrechte Furchen
    p = v.co; a = math.atan2(p.y, p.x); f = noise.noise(Vector((a * 3.2 + p.z * .35, p.z * .5, 3.1))) * .10 + abs(noise.noise(Vector((a * 7.0, p.z * .8, 8)))) * -.09; v.co += v.normal * f
smooth_by_angle(st, 60)
for k in range(54):      # dünne Ruten, stehen vom Kopf ab
    a = R(0, 2 * pi); h = R(4.4, 5.7); e = R(1.2, 1.6); L = R(2.0, 4.2); st_ = R(.35, 1.15); P = []
    for i in range(7): u = i / 6; P.append((math.cos(a + .25 * u * R(-1, 1)) * (e + L * u * .75), h + L * (u * st_ - .55 * u * u) + R(-.05, .05), math.sin(a) * (e + L * u * .75)))
    tube("ru", P, [.075 * (1 - i / 6) ** .8 + .008 for i in range(7)], "Rinde_Weide", 7)
prop("Weide_Stamm")
# Schlagast in zwei Teilen (Ursprung = Gelenk, wächst nach +z)
koerper([[(0, 0, -.2, .34), (.06, .10, 1.0, .27), (-.05, .12, 2.1, .235), (.0, 0, 3.4, .22)], [(.05, .2, 1.2, .26)], [(-.12, .05, 2.3, .22)]], "Rinde_Weide", 0.045, 4, 0.6, rau=.05); prop("Weide_Ast_A")
koerper([[(0, 0, -.1, .23), (.08, .06, 1.0, .20), (-.05, -.04, 2.0, .20), (.04, .0, 2.9, .25), (0, .0, 3.4, .30), (0, 0, 3.8, .24)], [(.18, .1, 3.3, .20)], [(-.16, -.08, 3.55, .19)]], "Rinde_Weide", 0.045, 4, 0.6, rau=.06)
for k in range(16): a = R(0, 2 * pi); z = R(1.2, 3.9); L = R(.5, 1.5); tube("zw", [(math.cos(a) * .15, math.sin(a) * .15, z), (math.cos(a) * (.2 + L * .5), math.sin(a) * (.2 + L * .45), z + L * .5), (math.cos(a) * (.25 + L * .7), math.sin(a) * (.2 + L * .5) - L * .12, z + L)], [.035, .02, .006], "Rinde_Weide", 6)
prop("Weide_Ast_B")

# ================= Alraune =================
kp = [[(0, .10, 0, .085), (0, .17, 0, .095), (0, .235, .0, .062)], [(0, .29, .005, .098, 1.02), (0, .335, 0, .09)]]
for s in (-1, 1):
    kp += [[(s * .06, .19, .0, .04), (s * .135, .175, .04, .028), (s * .185, .215, .075, .022), (s * .215, .26, .09, .012)], [(s * .05, .09, .0, .045), (s * .075, .03, .05, .034), (s * .09, -.03, .06, .02), (s * .10, -.075, .09, .010)]]
    for q in (-.02, .02): kp.append([(s * .205, .25, .09, .012), (s * (.23 + q), .285, .10 + q, .007)])
kp += [[(0, .28, .095, .026, .9)], [(0, .035, -.05, .03), (.03, -.05, -.08, .012)]]
al = koerper(kp, "Alraunenhaut", 0.0085, 3, 0.7)
for v in al.data.vertices: p = v.co; v.co += v.normal * (.0035 * math.sin(p.z * 190 + noise.noise(p * 30) * 5) + .004 * noise.noise(p * 40))
ei(0, .262, .092, .036, "Rachen", (1.0, 1.1, .5)); ei(0, .240, .108, .018, "Zunge", (1.1, .5, .7), 2)
for s in (-1, 1): tube("au", [(s * .018, .318, .094), (s * .036, .326, .092), (s * .056, .316, .080)], [.004, .006, .003], "Holz_Dunkel", 6); tube("br", [(s * .012, .336, .094), (s * .038, .352, .088), (s * .062, .345, .072)], [.005, .008, .004], "Alraunenhaut", 6)
for k in range(26): a = R(0, 2 * pi); y = R(-.02, .24); tube("wu", [(math.cos(a) * .07, y, math.sin(a) * .07), (math.cos(a) * .11, y - R(0, .03), math.sin(a) * .11), (math.cos(a) * R(.12, .16), y - R(.02, .07), math.sin(a) * .14)], [.005, .003, .001], "Alraunenhaut", 5)
prop("Alraune")
def blatt(a, L, w, h0, steil, mat):
    bm = bmesh.new(); G = []; N = 9
    for i in range(N):
        u = i / (N - 1); br = w * math.sin(pi * (u * .86 + .10)) ** .8 * (1 - .15 * abs(math.sin(u * 22))); r = L * u * math.cos(steil * (1 - u * .55)); y = h0 + L * (math.sin(steil) * u - .45 * u * u); c, s = math.cos(a), math.sin(a)
        G.append([bm.verts.new(V(c * r - s * q * br, y - abs(q) * br * .25 + (.012 * math.sin(u * 16) if q else 0), s * r + c * q * br)) for q in (-1, -.5, 0, .5, 1)])
    for x, y in zip(G, G[1:]):
        for j in range(4): bm.faces.new((x[j], x[j + 1], y[j + 1], y[j]))
    o = obj("bl", bm, mat); smooth_by_angle(o, 90); return o
for k in range(13): blatt(k * 2.4, R(.24, .42), R(.045, .075), .40 if k % 2 else .385, R(.6, 1.25), "Blatt_Alraune")
for k in range(4): a = k * 1.6; tube("bs", [(0, .37, 0), (math.cos(a) * .02, .42, math.sin(a) * .02)], [.02, .012], "Alraunenhaut", 7)
prop("Alraune_Blaetter")
lathe("to", (0, 0, 0), [(0, 0), (.13, 0), (.15, .02), (.185, .27), (.21, .27), (.215, .335), (.185, .335), (.175, .29), (0, .285)], "Terrakotta", 30); ei(0, .27, 0, .172, "Erde", (1, .22, 1)); prop("Topf_Alraune")
# Ohrenschützer (rosa Plüsch – Filch bekommt immer die rosa)
tube("bg", [(math.cos(a) * .118, math.sin(a) * .155, 0) for a in [k * pi / 14 for k in range(15)]], .008, "Stahl", 8)
for s in (-1, 1):
    o = ei(s * .118, -.005, 0, .062, "Plueschrosa", (.55, 1.05, 1.0))
    for k in range(160): a = R(0, 2 * pi); t = math.acos(R(-1, 1)); n = Vector((math.cos(a) * math.sin(t) * .55, math.cos(t), math.sin(a) * math.sin(t))); c = Vector((s * .118, -.005, 0)) + n * .058; e = c + (n + Vector((R(-.4, .4), R(-.6, .1), R(-.4, .4)))) * .028; straehne([tuple(c), tuple((c + e) / 2 + n * .004), tuple(e)], .010, .001, "Plueschrosa", (0, 1, .3) if abs(n.y) < .7 else (1, 0, 0))
prop("Ohrenschuetzer")

# ================= Basilisk (Blick +z) =================
K = [[(0, 0, -.35, .40, 1.05), (0, .05, .1, .44, 1.12), (0, .10, .55, .43, 1.22), (0, .06, 1.0, .33, 1.30), (0, .0, 1.45, .24, 1.35), (0, -.03, 1.72, .17, 1.4)]]
for s in (-1, 1): K += [[(s * .28, .36, .35, .13), (s * .34, .36, .72, .13), (s * .28, .25, 1.05, .10), (s * .17, .18, 1.55, .07)], [(s * .42, .02, .15, .20), (s * .40, -.05, .6, .16)]]
kf = koerper(K, "Schuppen", 0.030, 3, 0.8)
for v in kf.data.vertices: p = v.co; v.co += v.normal * .012 * abs(math.sin(p.y * 26 + (p.x * 13)) * math.sin(p.x * 26 + p.z * 13))
for s in (-1, 1):
    ei(s * .425, .285, .84, .095, "Auge_Basilisk"); ei(s * .487, .295, .885, .040, "Auge_Schwarz", (.6, 1.7, .8), 2); ei(s * .40, .375, .80, .10, "Schuppen", (1.15, .5, 1.5), 2)
    for i, (x, y, z, L) in enumerate(((.20, .46, .30, .34), (.32, .42, .12, .42), (.42, .28, .02, .38), (.46, .08, -.02, .30), (.08, .50, .15, .30))): o = lathe("ho", (0, 0, 0), [(.052, 0), (.036, L * .5), (.004, L)], "Horn_Dunkel", 10); rot(o, x=-1.15 + .1 * i, z=-s * (.25 + .12 * i)); o.location = V(s * x, y, z)
    for x, z, h in ((.20, 1.60, .34), (.27, 1.36, .15), (.31, 1.15, .13), (.34, .95, .11), (.09, 1.79, .12)): o = lathe("za", (0, 0, 0), [(.036 if h > .3 else .022, 0), (.024 if h > .3 else .014, h * .55), (.002, h)], "Zahn", 10); rot(o, x=pi - .12); o.location = V(s * x, -.10, z)
    ei(s * .07, .12, 1.87, .022, "Rachen", (1, .7, .8), 2)
ei(0, -.12, .95, .36, "Rachen", (.92, .25, 2.2))
prop("Basilisk_Kopf")
kk = koerper([[(0, -.08, -.1, .24, 1.35), (0, -.12, .5, .20, 1.6), (0, -.09, 1.0, .15, 1.75), (0, -.05, 1.38, .11, 1.7)]], "Schuppen_Bauch", 0.030, 4, 0.8); ei(0, -.01, .6, .30, "Rachen", (.85, .2, 2.3))
tube("zu", [(0, .02, .3), (0, .06, .9), (0, .05, 1.35)], [.06, .045, .03], "Zunge", 10); [tube("zg", [(0, .05, 1.34), (s * .05, .06, 1.55), (s * .11, .03, 1.72)], [.026, .016, .004], "Zunge", 8) for s in (-1, 1)]
for s in (-1, 1):
    for x, z, h in ((.15, 1.36, .24), (.22, 1.12, .11), (.27, .88, .11), (.30, .62, .10)): o = lathe("za", (0, 0, 0), [(.028 if h > .2 else .02, 0), (.018 if h > .2 else .012, h * .55), (.002, h)], "Zahn", 10); o.location = V(s * x, .0, z)
prop("Basilisk_Kiefer")
# Körperglied: Länge 0,7 (z 0 … −0,7), Radius 0,42; Bauchplatten unten, Schuppenreihen, Rückenstachel
bm = bmesh.new(); N = 44; H = 13; G = []
for j in range(H):
    z = .06 - .82 * j / (H - 1); row = []
    for i in range(N):
        a = 2 * pi * i / N; y = math.sin(a); r = .42 + .016 * abs(math.sin(i * pi / 2 + (j % 4) * pi / 4)) * (1 if y > -.55 else 0); r *= .985 + .03 * (1 - ((j % 3) / 3)) if y > -.55 else .97 + .05 * (1 - (j % 4) / 4); row.append(bm.verts.new(V(math.cos(a) * r, y * r * .94, z)))
    G.append(row)
for a, b in zip(G, G[1:]):
    for i in range(N): bm.faces.new((a[i], a[(i + 1) % N], b[(i + 1) % N], b[i]))
bm.normal_update()
if sum(f.normal.x * f.calc_center_median().x + f.normal.z * f.calc_center_median().z for f in bm.faces) < 0: bmesh.ops.reverse_faces(bm, faces=bm.faces)      # offene Röhre: außen muss außen sein
o = obj("gl", bm, ["Schuppen", "Schuppen_Bauch"])
for p in o.data.polygons:
    if p.center.z < -.22: p.material_index = 1
smooth_by_angle(o, 28)
for z in (-.12, -.42): o = lathe("rs", (0, 0, 0), [(.055, 0), (.034, .09), (.003, .22)], "Horn_Dunkel", 8); rot(o, x=-.7); o.location = V(0, .37, z)
prop("Basilisk_Glied")
loft([ring(z, r, -r * .94, r * .94, 2, 24) for z, r in ((.05, .42), (-.5, .33), (-1.2, .21), (-1.9, .11), (-2.5, .045), (-2.7, .006))], "Schuppen", 60); prop("Basilisk_Schwanz")

# ================= Kleinkram =================
tube("zs", [(0, 0, 0), (0, .002, .06), (0, 0, .12), (.002, 0, .22), (0, .001, .33)], [.011, .013, .008, .006, .004], "Holz_Lack", 12); ei(0, 0, 0, .014, "Holz_Lack", (1, 1, 1), 2)      # Rons Stab: geknickt, mit Klebeband
tube("zk", [(0, .001, .33), (.03, .03, .37), (.07, .04, .43)], [.006, .005, .002], "Holz_Lack", 10); tube("kb", [(0, .001, .305), (.004, .004, .335), (.022, .022, .358)], [.0095, .012, .009], "Papier", 10); prop("Stab_Geknickt")
bm = bmesh.new(); Q = []      # Schwebefeder (liegt entlang z)
for i in range(17):
    t = i / 16; w = .034 * math.sin(min(1, max(0, (t - .2) / .8)) * pi) ** .6; h = .035 * math.sin(t * pi); Q.append([bm.verts.new(V(-w, h + w * .25, -.17 + .34 * t)), bm.verts.new(V(0, h, -.17 + .34 * t)), bm.verts.new(V(w, h + w * .25, -.17 + .34 * t))])
for a, b in zip(Q, Q[1:]):
    for k in range(2): bm.faces.new((a[k], b[k], b[k + 1], a[k + 1]))
o = obj("fd", bm, "Feder"); o.modifiers.new("s", "SOLIDIFY").thickness = .002; bake(o); tube("ki", [(0, .002, -.19), (0, .018, -.1), (0, .035, 0), (0, .002, .165)], [.0035, .003, .002, .001], "Papier", 8); prop("Feder_Weiss")
bm = bmesh.new(); P = [bm.verts.new(V(*p)) for p in ((-.10, 0, -.06), (.02, 0, -.11), (.11, 0, .01), (.03, 0, .10), (-.07, 0, .07))]; bm.faces.new(P); o = obj("sc", bm, "Spiegelglas"); o.modifiers.new("s", "SOLIDIFY").thickness = .006; bake(o); prop("Spiegelscherbe")
bm = bmesh.new(); N = 48; r0 = [1.0 + .22 * math.sin(3 * i / N * 2 * pi) + .12 * math.sin(7 * i / N * 2 * pi + 1) for i in range(N)]; rr = [[bm.verts.new(V(math.cos(i / N * 2 * pi) * r0[i] * q, h, math.sin(i / N * 2 * pi) * r0[i] * q)) for i in range(N)] for q, h in ((1, 0), (.97, .008), (.9, .012), (.4, .013))]; m_ = bm.verts.new(V(0, .013, 0))
for a, b in zip(rr, rr[1:]):
    for i in range(N): bm.faces.new((a[i], b[i], b[(i + 1) % N], a[(i + 1) % N]))
for i in range(N): bm.faces.new((rr[-1][i], m_, rr[-1][(i + 1) % N]))
bmesh.ops.recalc_face_normals(bm, faces=bm.faces); o = obj("pf", bm, "Pfuetzenwasser"); smooth_by_angle(o, 80); prop("Pfuetze_Wasser")
# Pergament-Lehrheft „Kwikzauber“ und Socke (Dobby)
B(0, .008, 0, .17, .016, .24, "Leder_Rosa", .003); B(.004, .008, 0, .165, .011, .232, "Papier", 0); B(0, .0168, .03, .12, .0008, .05, "Gold", 0); B(0, .0168, -.05, .09, .0008, .012, "Gold", 0); prop("Kwikzauber")
tube("so", [(0, .015, -.12), (0, .018, 0), (.01, .018, .07), (.05, .016, .13), (.10, .014, .15)], [.034, .032, .034, .030, .018], "Stoff_Socke", 12); prop("Socke")
export(OUT)
