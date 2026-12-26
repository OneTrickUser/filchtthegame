# Vorfälle → assets/env/vorfall.glb: Niffler (Leib, Vorderpfote, Hinterpfote), Beute, Wandventil mit Handrad, Sandsack, Krötenkübel
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from benv import *
from mathutils import noise
D = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(D, "build_tiere.py")).read(); exec(src[src.index("def koerper"):src.index("def pferd")], globals())
src = open(os.path.join(D, "build_hund.py")).read(); exec(src[src.index("def zotteln"):src.index("# ---------------- Körper: liegt")], globals())
OUT = os.path.join(D, "..", "assets", "env", "vorfall.glb")
random.seed(77); R = random.uniform; pi = math.pi; S = math.sin; C = math.cos
B = lambda x, y, z, w, h, d, m, b=0.012: box("b", (x, y, z), (w, h, d), m, b)

# ---------------- Niffler: maulwurfartig, runder Hintern, langer nackter Rüssel (Blick +z, 0,42 m lang)
l = koerper([[(0, .105, -.13, .080, 1.12), (0, .118, -.05, .100, 1.12), (0, .112, .04, .088, 1.08), (0, .112, .105, .066, 1.05), (0, .108, .15, .048), (0, .098, .185, .032)], [(0, .05, -.10, .06, 1.2), (0, .05, .03, .055, 1.2)]], "Fell_Schwarz", .008, 5, .45)
zotteln(l, 2600, lambda g: .034 if g.z < .1 else .018, lambda g: (g.x * 2.0, -.25, -1.0), lambda g: g.z > .165, .0085, "Fell_Schwarz_Z")
koerper([[(0, .100, .165, .030), (0, .090, .215, .021, 1.15), (0, .080, .255, .017, 1.45), (0, .076, .272, .014, 1.7)]], "Haut_Rosa", .005, 3, .6)
for s in (-1, 1):
    ei(s * .010, .080, .287, .0042, "Kohle", (1, .8, .6), 1); ei(s * .043, .138, .142, .0125, "Auge_Schwarz", (1, 1, 1), 2)
    ei(s * .058, .160, .085, .020, "Fell_Schwarz", (.5, 1, 1), 2); ei(s * .062, .159, .089, .012, "Haut_Rosa", (.5, 1, 1), 2)
zotteln(koerper([[(0, .10, -.20, .022), (0, .115, -.25, .016), (0, .14, -.285, .007)]], "Fell_Schwarz", .006, 2, .6), 260, lambda g: .022, lambda g: (0, .3, -1), breit=.007, mat="Fell_Schwarz_Z")
B(0, .068, .070, .062, .006, .006, "Haut_Rosa", .002)       # Beutelrand
prop("Niffler_Leib")
def pfote(name, L, w):
    zotteln(koerper([[(0, 0, 0, .026), (0, -.035, .012, .021)]], "Fell_Schwarz", .006, 2, .6), 120, lambda g: .016, lambda g: (0, -1, 0), breit=.006, mat="Fell_Schwarz_Z")
    koerper([[(0, -.045, .014, .015, 1.3), (0, -.058, .030, .013, w)]] + [[((i - 1.5) * .0095 * w, -.060, .036, .0060), ((i - 1.5) * .0125 * w, -.064, .036 + L, .0042)] for i in range(4)], "Haut_Rosa", .0036, 2, .7)
    for i in range(4): o = lathe("kr", (0, 0, 0), [(.0034, 0), (.0024, .008), (.0004, .018)], "Horn_Dunkel", 6); rot(o, x=pi / 2 + .25); o.location = V((i - 1.5) * .0128 * w, -.064, .034 + L)
    prop(name)
pfote("Niffler_Vorn", .022, 1.7); pfote("Niffler_Hinten", .030, 1.3)

# Beute: Taschenuhr, Silberlöffel, Schlüsselbund, Münzen als ein glitzerndes Häufchen
for i in range(15): a = i * 2.4; r = .012 * i ** .75; o = cylx("mu", (0, 0, 0), .017, .0035, "Silber" if i % 3 else "Gold", "y", 20, .0008); rot(o, x=R(-.3, .3), z=R(-.3, .3)); o.location = V(C(a) * r, .006 + .022 * math.exp(-r * 22) * R(.6, 1.2), S(a) * r)
cylx("uh", (.035, .022, .03), .030, .010, "Gold", "y", 28, .003); cylx("zi", (.035, .0285, .03), .024, .001, "Papier", "y", 24); B(.035, .0295, .036, .002, .001, .014, "Kohle", 0); B(.040, .0295, .03, .011, .001, .002, "Kohle", 0)
tube("lo", [(-.10, .010, -.03), (-.05, .016, -.01), (-.02, .022, .01)], .0032, "Silber", 8); ei(-.118, .010, -.038, .017, "Silber", (1.2, .3, .9), 2)
prop("Niffler_Beute")

# ---------------- Wandventil: Steigrohr mit Flansch, Stutzen und offenem Hahn (Wand hinten bei z=0, Achse Handrad z=.21)
tube("ro", [(0, 0, .075), (0, 1.9, .075)], .045, "Kupfer", 20)
for y in (.02, .62, 1.22, 1.88): lathe("fl", (0, y, .075), [(.045, -.022), (.066, -.018), (.066, .018), (.045, .022)], "Kupfer", 20); [cylx("ni", (C(a) * .056, y + .020, .075 + S(a) * .056), .006, .006, "Eisen", "y", 6) for a in [k * pi / 3 for k in range(6)]]
for y in (.32, 1.55): B(0, y, .035, .16, .05, .07, "Eisen", .008); tube("sc", [(-.05, y, .075), (-.036, y, .118), (0, y, .132), (.036, y, .118), (.05, y, .075)], .008, "Eisen", 6); [cylx("bo", (s * .066, y, .073), .009, .008, "Eisen", "z", 6) for s in (-1, 1)]
lathe("ge", (0, 1.05, .075), [(.045, -.09), (.072, -.055), (.080, 0), (.072, .055), (.045, .09)], "Messing", 24); cylx("st", (0, 1.05, .165), .026, .07, "Messing", "z", 18, .004); cylx("sp", (0, 1.05, .20), .010, .06, "Eisen", "z", 10)
tube("au", [(0, .80, .075), (0, .80, .16), (0, .775, .195), (0, .72, .205)], [.034, .034, .036, .040], "Messing", 18); lathe("lip", (0, .712, .205), [(.034, 0), (.046, 0), (.046, .016), (.034, .016)], "Messing", 20)
prop("Ventil")
tube("ri", [(C(a) * .115, S(a) * .115, 0) for a in [2 * pi * i / 36 for i in range(36)]], [.0125 + .0022 * (i % 6 < 3) for i in range(36)], "Lack_Rot", 10, True)
for i in range(5): a = i * 2 * pi / 5 + .3; tube("sp", [(C(a) * .02, S(a) * .02, 0), (C(a + .15) * .07, S(a + .15) * .07, .006), (C(a) * .112, S(a) * .112, 0)], [.010, .008, .009], "Lack_Rot", 8)
cylx("na", (0, 0, 0), .028, .034, "Lack_Rot", "z", 20, .005); cylx("mu", (0, 0, .022), .013, .012, "Eisen", "z", 6, .002)
prop("Ventilrad")

# ---------------- Sandsack (0,62 × 0,17 × 0,34)
o = B(0, .085, 0, .62, .17, .34, "Sackleinen", .06); m = o.modifiers.new("s", "SUBSURF"); m.levels = m.render_levels = 3; bake(o)
for v in o.data.vertices: n = noise.noise(v.co * 6.0); v.co += v.normal * (n * .022 + noise.noise(v.co * 22.0) * .006); v.co.z = max(0.0, v.co.z)
smooth_by_angle(o, 80); tube("na", [(-.30, .10 + .012 * S(k * 1.3), -.13 + k * .026) for k in range(11)], .005, "Seil", 6); prop("Sandsack")

# ---------------- Blechkübel für Kröten (Ø 0,42)
lathe("ku", (0, 0, 0), [(0, .012), (.150, .012), (.150, 0), (.158, 0), (.205, .300), (.216, .302), (.218, .314), (.206, .316), (.198, .300), (.150, .022), (0, .022)], "Blech", 36)
for y, r in ((.09, .173), (.21, .192)): lathe("ri", (0, y, 0), [(r - .002, -.007), (r + .005, 0), (r - .001, .007)], "Blech", 36)
tube("he", [(C(a) * .212, .30 + S(a) * .17, 0) for a in [pi * i / 16 for i in range(17)]], .005, "Eisen", 8); cylx("gr", (0, .47, 0), .014, .11, "Holz_Dunkel", "x", 14, .003); [B(s * .212, .29, 0, .010, .045, .035, "Eisen", .003) for s in (-1, 1)]
prop("Kroetenkuebel")

# ---------------- Cornwall-Wichtel: 20 cm, Kopf wie eine Birne, Segelohren, dürre Glieder (Blick +z, Schwebepunkt = Bauch)
koerper([[(0, -.012, -.004, .0185, 1.0), (0, .012, .000, .0165), (0, .034, .000, .0125), (0, .048, .003, .0085)],
    [(0, .072, .004, .0290), (0, .092, .000, .0265), (0, .108, -.008, .014)], [(0, .062, .020, .016), (0, .052, .028, .009)],
    [(0, .068, .030, .0062), (0, .064, .044, .0045), (0, .058, .052, .0032)]] +
    [[(s * .024, .078, -.002, .0085), (s * .044, .092, -.010, .0075), (s * .066, .112, -.022, .0024)] for s in (-1, 1)] +
    [[(s * .016, .036, 0, .0068), (s * .034, .016, .008, .0050), (s * .044, .004, .026, .0042), (s * .046, .004, .036, .0052)] for s in (-1, 1)] +
    [[(s * .010, -.022, 0, .0085), (s * .016, -.048, .014, .0060), (s * .014, -.074, .002, .0044), (s * .016, -.080, .014, .0050), (s * .017, -.082, .024, .0030)] for s in (-1, 1)], "Haut_Wichtel", .0026, 3, .8)
for s in (-1, 1):
    ei(s * .0125, .078, .0255, .0088, "Auge_Schwarz", (1, 1.2, .7), 3); ei(s * .0105, .0825, .0312, .0022, "Zahn", (1, 1, .5), 1)
    for i in range(3): tube("fi", [(s * (.046 + (i - 1) * .004), .004, .038), (s * (.047 + (i - 1) * .007), .001, .050)], [.0019, .0010], "Haut_Wichtel", 6)
tube("mu", [(-.014, .0575, .0265), (-.006, .0535, .0320), (.006, .0535, .0320), (.014, .0575, .0265)], .0016, "Rachen", 6)
for i in range(6): x = -.010 + i * .004; ei(x, .0560, .0315 - abs(x) * .25, .0016, "Zahn", (.8, 1.5, .8), 1)
for i in range(9): a = R(-.9, .9); tube("ha", [(S(a) * .012, .112, -.010), (S(a) * .024, .130 + R(0, .010), -.016 + R(-.01, .01))], [.0013, .0004], "Haut_Wichtel", 5)
prop("Wichtel")
# Flügel (links; der rechte wird gespiegelt): zwei Libellenblätter mit Adern, Drehpunkt an der Schulter
def blatt(L, w, auf):
    bm = bmesh.new(); n = 14; o = []; u = []
    for i in range(n + 1): t = i / n; b = w * math.sin(pi * t ** .72) ** .8; x = t * L; o.append(bm.verts.new((x * C(auf) - b * .35 * S(auf), 0, 0))); u.append((x, b))
    bm.free(); P = []
    for t, b in [(i / n, w * math.sin(pi * (i / n) ** .72) ** .8) for i in range(n + 1)]: P.append((t * L, b * .55, -b * .45))
    bm = bmesh.new(); up = [bm.verts.new(V(x * C(auf) - h * S(auf), x * S(auf) + h * C(auf), -.010 - x * .12)) for x, h, _ in P]; lo = [bm.verts.new(V(x * C(auf) - h * S(auf), x * S(auf) + h * C(auf), -.010 - x * .12)) for x, _, h in P]
    for i in range(n):
        if (up[i].co - lo[i].co).length < 1e-6 and (up[i + 1].co - lo[i + 1].co).length < 1e-6: continue
        try: bm.faces.new([up[i], up[i + 1], lo[i + 1], lo[i]])
        except ValueError: pass
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-6); obj("bl", bm, "Fluegel_Wichtel")
    for k in (-.6, -.15, .3, .75): tube("ad", [(x * C(auf) - y * S(auf), x * S(auf) + y * C(auf), -.0098 - x * .12) for x, y in [(t * L * .96, (h if k > 0 else -l) * abs(k)) for t, h, l in [(q[0] / L, q[1], q[2]) for q in P[::2]]]], .0006, "Haut_Wichtel", 4)
blatt(.105, .036, .42); blatt(.075, .026, -.25)
prop("Wichtel_Fluegel")

# ---------------- Vogelkäfig aus Messing: Ø 0,34, Kuppel, Ring, offene Klappe vorn
lathe("bo", (0, 0, 0), [(0, 0), (.165, 0), (.174, .010), (.174, .034), (.166, .040), (.160, .018), (0, .018)], "Messing", 40)
for i in range(22):
    a = 2 * pi * i / 22
    if 4 <= i <= 7: tube("st", [(C(a) * .165, y, S(a) * .165) for y in (.225, .27)] + [(C(a) * .165 * C(b), .27 + .125 * S(b), S(a) * .165 * C(b)) for b in [pi / 2 * k / 7 for k in range(1, 8)]], .0021, "Messing", 6); continue
    tube("st", [(C(a) * .165, .036, S(a) * .165), (C(a) * .165, .27, S(a) * .165)] + [(C(a) * .165 * C(b), .27 + .125 * S(b), S(a) * .165 * C(b)) for b in [pi / 2 * k / 7 for k in range(1, 8)]], .0021, "Messing", 6)
for y in (.225, .27): tube("ri", [(C(a) * .167, y, S(a) * .167) for a in [2 * pi * i / 40 for i in range(40)]], .0036, "Messing", 8, True)
lathe("kn", (0, .392, 0), [(0, .030), (.010, .026), (.014, .016), (.020, .004), (.030, 0), (.026, -.006), (0, -.006)], "Messing", 20)
tube("tr", [(C(a) * .034, .452 + S(a) * .034, 0) for a in [2 * pi * i / 24 for i in range(24)]], .0045, "Messing", 8, True)
tube("sg", [(-.150, .14, 0), (.150, .14, 0)], .0055, "Holz_Dunkel", 10)
prop("Wichtelkaefig")
tube("ra", [(-.082, 0, 0), (.082, 0, 0), (.082, .185, 0), (-.082, .185, 0)], .0036, "Messing", 8, True)
for i in range(1, 7): x = -.082 + i * .164 / 7; tube("gi", [(x, 0, 0), (x, .185, 0)], .0021, "Messing", 6)
tube("ri", [(.060 + C(a) * .012, .095 + S(a) * .012, .006) for a in [2 * pi * i / 16 for i in range(16)]], .0022, "Eisen", 6, True)
prop("Wichtelkaefig_Klappe")

# ---------------- Das Monsterbuch der Monster: 0,30 × 0,38 × 0,11. Buchrücken hinten (−z), Maul vorn. Unterteil und Deckel getrennt, Drehpunkt Deckel = Rückenkante oben
def deckel(y, dicht):
    o = B(0, y, 0, .30, .022, .38, "Fell_Hund", .010); m = o.modifiers.new("s", "SUBSURF"); m.levels = m.render_levels = 3; m.subdivision_type = "SIMPLE"; bake(o)
    bpy.context.view_layer.update(); o.data.transform(o.matrix_world); o.matrix_world = Matrix.Identity(4)
    zotteln(o, dicht, lambda g: .050 if abs(g.x) < .13 else .036, lambda g: (g.x * 3.0, -.5 if y > .05 else -.1, g.z * 2.0), lambda g: False, .013, "Fell_Hund_Z")
deckel(.014, 900)
B(0, .052, .006, .276, .054, .350, "Papier", .006)
for k in range(9): B(0, .030 + k * .0055, .006, .2775, .0010, .3515, "Pergament_Amt", 0)
tube("zu", [(0, .082, -.02), (0, .088, .10), (.004, .086, .18), (.010, .066, .235), (.012, .040, .262)], [.030, .036, .034, .026, .012], "Zunge", 14)
for s in (-1, 1):
    for i in range(8): o = lathe("za", (0, 0, 0), [(.0085, 0), (.0065, .016), (.0005, R(.030, .042))], "Zahn", 7); o.location = V(s * .136, .078, -.10 + i * .037)
for i in range(7): o = lathe("za", (0, 0, 0), [(.0090, 0), (.0070, .018), (.0005, R(.032, .046))], "Zahn", 7); o.location = V(-.108 + i * .036, .078, .176)
o = B(0, .055, -.186, .30, .100, .020, "Leder_Dunkel", .008); [tube("bu", [(-.150, y, -.197), (0, y, -.203), (.150, y, -.197)], .006, "Leder_Braun", 8) for y in (.026, .055, .084)]
for s in (-1, 1): [tube("be", [(s * .150, .014, -.10 + i * .10), (s * .185, .034, -.09 + i * .10), (s * .205, .002, -.08 + i * .10)], [.010, .007, .003], "Horn_Dunkel", 7) for i in range(3)]
prop("Monsterbuch_Unten")
deckel(.012, 2600)
for s in (-1, 1):
    for i in range(8): o = lathe("za", (0, 0, 0), [(.0085, 0), (.0065, .014), (.0005, R(.026, .038))], "Zahn", 7); rot(o, x=pi); o.location = V(s * .134, .002, -.082 + i * .037)
for i in range(6): o = lathe("za", (0, 0, 0), [(.0090, 0), (.0070, .016), (.0005, R(.028, .042))], "Zahn", 7); rot(o, x=pi); o.location = V(-.090 + i * .036, .002, .180)
B(0, -.001, 0, .270, .004, .345, "Rachen", .001)
for x, z, r in ((-.066, .118, .021), (.066, .118, .021), (-.026, .150, .015), (.026, .150, .015)):
    ei(x, .030, z, r, "Auge_Gelb", (1, 1, 1), 3); ei(x, .030 + r * .45, z + r * .72, r * .42, "Auge_Schwarz", (.5, 1.2, .8), 2)
    tube("li", [(x + C(a) * r * 1.02, .030 + S(a) * r * .55 + r * .25, z - S(a) * r * .5) for a in [pi * k / 8 for k in range(9)]], r * .24, "Leder_Dunkel", 8)
prop("Monsterbuch_Oben")

# ---------------- Päckchen mit Schleife (0,34 × 0,20 × 0,26), leicht verbeult, Anhänger
o = B(0, .10, 0, .34, .20, .26, "Packpapier", .012); m = o.modifiers.new("s", "SUBSURF"); m.subdivision_type = "SIMPLE"; m.levels = m.render_levels = 3; bake(o)
for v in o.data.vertices: v.co += v.normal * noise.noise(v.co * 11.0) * .004
smooth_by_angle(o, 50)
B(0, .10, 0, .036, .206, .266, "Schleifenband", .002); B(0, .10, 0, .346, .206, .036, "Schleifenband", .002)
def schlaufe(a, L, H):
    P = [(C(a) * L * S(pi * t) ** .8 * (1 if t < .5 else 1), .204 + H * (S(pi * t) * (1.25 if t < .5 else .35)), S(a) * L * S(pi * t) ** .8) for t in [i / 14 for i in range(15)]]; return straehne(P, .034, .034, "Schleifenband", (-S(a), 0, C(a)))
for a in (.35, .35 + pi, 1.9, 1.9 + pi): schlaufe(a, .105, .075)
for a in (1.1, 4.4): straehne([(0, .206, 0), (C(a) * .06, .222, S(a) * .06), (C(a) * .12, .209, S(a) * .12), (C(a) * .165, .212, S(a) * .165)], .032, .030, "Schleifenband", (-S(a), 0, C(a)))
cylx("kn", (0, .216, 0), .018, .024, "Schleifenband", "y", 14, .008)
o = B(.115, .206, .085, .075, .002, .045, "Papier", .001); rot(o, y=.5); [(lambda q: rot(q, y=.5))(B(.112, .2075, .078 + i * .010, .045, .0008, .002, "Kohle", 0)) for i in range(2)]
prop("Paeckchen")
export(OUT)
