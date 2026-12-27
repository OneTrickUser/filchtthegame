# Silvester 1999 („Der Jahrtausendkäfer“) → assets/env/silvester.glb. Front +z, Boden y = 0.
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from benv import *
from mathutils import noise
HIER = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(HIER, "build_tiere.py")).read(); exec(src[src.index("def koerper"):src.index("def pferd")], globals())
j2 = open(os.path.join(HIER, "build_jahr2.py")).read(); exec(j2[j2.index("def ring"):j2.index("# ================= Auto")], globals())
ze = open(os.path.join(HIER, "build_zelt.py")).read(); exec(ze[ze.index("def tuch"):ze.index("def hering")], globals())
OUT = os.path.join(HIER, "..", "assets", "env", "silvester.glb")
B = lambda x, y, z, w, h, d, m, b=0.012: box("b", (x, y, z), (w, h, d), m, b)
random.seed(1999); R = random.uniform; pi = math.pi; C = math.cos; S = math.sin
T = lambda P, r, m, k=8, zu=False: tube("t", P, r, m, k, zu)

# ---- Tafel für fünf (1,25 × 3,7 m): weißes Tuch mit Faltenwurf, gedrechselte Beine
B(0, .735, 0, 1.02, .045, 3.35, "Holz_Dunkel", .012)
for sx in (-1, 1):
    for sz in (-1, 0, 1): lathe("be", (sx * .48, 0, sz * 1.62), [(.035, 0), (.05, .03), (.028, .08), (.045, .22), (.03, .32), (.05, .5), (.06, .56), (.06, .72)], "Holz_Dunkel", 14)
def tafel(u, v):          # u rundum, v von oben nach unten
    a = u * 2 * pi; n = 9; c, s = C(a), S(a); x = math.copysign(abs(c) ** (2 / n), c) * .625; z = math.copysign(abs(s) ** (2 / n), s) * 1.85
    f = v ** 1.2; w = .026 * S(a * 22 + 1.5 * S(a * 3)) * f + .012 * S(a * 41) * f; lang = .33 + .12 * abs(S(2 * a)) ** 3
    return (x * (1 + (w + .03 * f) / .625), .765 - lang * v - .006 * (1 - v), z * (1 + (w + .03 * f) / 1.85))
tuch(tafel, 220, 7, "Tafeltuch", 75)
def platte(u, v): x, y, z = tafel(u, 0); return (x * v, .7655 + .002 * noise.noise(Vector((x * v * 4, z * v * 4, 1))) - .004 * v ** 8, z * v)
tuch(platte, 220, 10, "Tafeltuch", 75)
tuch(lambda u, v: ((u - .5) * .38, .7705 + .0015 * S(v * 60), (v - .5) * 3.4), 6, 60, "Samt_Rot", 75)
for sz in (-1, 1): T([((i / 12 - .5) * .38, .772, sz * 1.70) for i in range(13)], .005, "Messing", 6)
prop("Tafel_Silvester")
# ---- Speisestuhl mit hoher Lehne
for sx in (-1, 1):
    lathe("sb", (sx * .21, 0, .20), [(.02, 0), (.032, .02), (.02, .06), (.032, .18), (.022, .3), (.034, .40)], "Holz_Dunkel", 12); T([(sx * .21, 0, -.24), (sx * .205, .2, -.205), (sx * .20, .45, -.20), (sx * .20, .85, -.225), (sx * .195, 1.20, -.285)], .021, "Holz_Dunkel", 10)
    T([(sx * .21, .14, .19), (sx * .21, .14, -.2)], .012, "Holz_Dunkel", 8); ei(sx * .195, 1.225, -.288, .03, "Holz_Dunkel", (1, 1.2, 1), 2)
T([(-.21, .22, .2), (.21, .22, .2)], .013, "Holz_Dunkel", 8); B(0, .425, 0, .48, .05, .46, "Holz_Dunkel", .012); o = B(0, .47, .01, .44, .07, .42, "Samt_Rot", .032)
o = B(0, .86, -.235, .34, .40, .05, "Samt_Rot", .02); rot(o, x=0.06) if False else None
B(0, .62, -.215, .38, .05, .035, "Holz_Dunkel", .01); B(0, 1.10, -.262, .38, .06, .035, "Holz_Dunkel", .01)
loft([[(x * k, 1.13 + y * k, -.275 + dz) for x, y in [(-.18, 0), (.18, 0), (.17, .05), (.09, .075), (.05, .13), (0, .15), (-.05, .13), (-.09, .075), (-.17, .05)]] for k, dz in ((.96, -.018), (1, -.008), (1, .008), (.96, .018))], "Holz_Dunkel", 30); ei(0, 1.20, -.252, .026, "Messing", (1, 1, .5), 2)
for i in range(9): ei(-.17 + i * .0425, .665, -.206, .006, "Messing", (1, 1, .5), 1); ei(-.17 + i * .0425, 1.055, -.206, .006, "Messing", (1, 1, .5), 1)
prop("Speisestuhl")
# ---- Löwenfell: flach ausgebreitet, Kopf mit Mähne hebt sich (an +z)
def fell(u, v):
    a = u * 2 * pi; r = .30 + .10 * C(2 * a)
    for w, q, b in ((.62, .62, .26), (pi - .62, .62, .26), (-.80, .74, .26), (pi + .80, .74, .26)):      # vier Beine
        d = (a - w + pi) % (2 * pi) - pi; r += q * math.exp(-(d / b) ** 2)
    r += .16 * math.exp(-(((a - pi / 2 + pi) % (2 * pi) - pi) / .5) ** 2) + .16 * math.exp(-(((a + pi / 2 + pi) % (2 * pi) - pi) / .5) ** 2); r *= 1 + .02 * S(a * 37) + .015 * S(a * 61)
    x = C(a) * r * v * .92; z = S(a) * r * v * 1.35; return (x, .012 + .028 * (1 - v ** 6) + .008 * noise.noise(Vector((x * 5, z * 5, 0))) * (1 - v ** 4), z)
tuch(fell, 150, 12, "Fell_Loewe", 80)
P = [(0, .035, -.62)] + [(.10 * S(i * .7), .035, -.62 - i * .085) for i in range(1, 9)]; T(P, [.03, .028, .026, .024, .022, .021, .02, .02, .018], "Fell_Loewe", 10); ei(P[-1][0], .05, P[-1][2] - .05, .055, "Maehne_Loewe", (.8, .8, 1.5), 2)
K = [[(0, .13, .62, .13, 1.0), (0, .17, .80, .155, 1.0), (0, .165, .92, .125, .95)], [(0, .125, .95, .095, 1.05), (0, .115, 1.08, .075, 1.1)], [(0, .055, .86, .07, 1.1), (0, .05, 1.03, .045, 1.2)]]
koerper(K, "Fell_Loewe", .014, 7, .5)
for s in (-1, 1):
    ei(s * .068, .215, .985, .021, "Auge_Gelb", (1, 1, .8), 2); ei(s * .070, .216, 1.0, .008, "Auge_Schwarz", (.7, 1.6, .6), 2); T([(s * .035, .245, .99), (s * .07, .252, .985), (s * .105, .225, .955)], [.010, .014, .006], "Fell_Loewe", 6)
    ei(s * .042, .118, 1.125, .042, "Fell_Loewe_Hell", (1, .75, .9), 2); ei(s * .125, .285, .80, .045, "Fell_Loewe", (1, 1, .45), 2); ei(s * .125, .285, .815, .028, "Fell_Loewe_Hell", (1, 1, .45), 2)
    lathe("za", (s * .042, .06, 1.115), [(.001, 0), (.009, .025), (.010, .042)], "Zahn", 8); lathe("zb", (s * .034, .058, 1.055), [(.008, 0), (.006, .02), (.001, .034)], "Zahn", 8)
    for i in range(4): a = -.2 + i * .13; T([(s * .055, .115, 1.14), (s * (.12 + .02 * i), .115 + a * .12, 1.13), (s * (.19 + .02 * i), .10 + a * .30, 1.10)], [.0014, .001, .0004], "Zahn", 4)
    for w in (.62, -.80):
        a = w if s > 0 else pi - w; px, _, pz = fell((a % (2 * pi)) / (2 * pi), .97); d = Vector((px, 0, pz)).normalized(); q = Vector((-d.z, 0, d.x))
        ei(px, .03, pz, .085, "Fell_Loewe", (1, .38, 1), 3)
        for i in range(4):
            c = Vector((px, .028, pz)) + d * (.075 - .012 * abs(i - 1.5)) + q * (i - 1.5) * .038; ei(c.x, c.y, c.z, .026, "Fell_Loewe", (1, .75, 1), 2); T([tuple(c + d * .018), tuple(c + d * .036 + Vector((0, .003, 0))), tuple(c + d * .050 - Vector((0, .012, 0)))], [.0055, .0045, .001], "Horn_Dunkel", 6)
ei(0, .148, 1.155, .030, "Nase_Schwarz", (1.15, .7, .7), 2); ei(0, .072, 1.055, .040, "Zunge", (.8, .35, 1.3), 2)
for i in range(620):        # Mähne
    a = R(-.5, pi + .5); lage = R(0, 1); c0 = Vector((C(a) * .13, .165 + S(a) * .135, .84 - lage * .22)); aus = Vector((C(a), S(a) * .9, -.55 - .5 * lage)).normalized(); L = R(.13, .24)
    p = [c0 + aus * L * t + Vector((R(-.008, .008), -.13 * t * t * (1 + abs(C(a))), R(-.008, .008))) for t in (0, .3, .6, .85, 1)]; p = [(q.x, max(.02, q.y), q.z) for q in p]
    straehne(p, .026, .004, "Maehne_Loewe" if R(0, 1) < .6 else "Maehne_Loewe_2", (S(a) + .01, -C(a), R(-.3, .3)))
prop("Loewenfell")
# ---- Jahrtausendkäfer (35 cm): Messing, Zahnräder unter den Deckeln. Blickt nach +z
koerper([[(0, .085, -.10, .062, 1.25), (0, .09, .0, .070, 1.35), (0, .085, .07, .055, 1.3)]], "Messing_Dunkel", .007, 4, .7)
koerper([[(0, .088, .095, .046, 1.45), (0, .084, .125, .038, 1.35)]], "Kaefer_Panzer", .006, 5, .7); ei(0, .078, .165, .032, "Messing_Dunkel", (1.2, .85, .9), 3)
for s in (-1, 1):
    ei(s * .032, .088, .178, .0125, "Auge_Rot", (1, 1, 1), 2); T([(s * .018, .07, .188), (s * .042, .068, .215), (s * .036, .066, .245), (s * .012, .066, .258)], [.0085, .008, .006, .002], "Kaefer_Panzer", 8)
    for t in ((s * .034, .068, .232), (s * .030, .067, .248)): lathe("zz", t, [(.004, -.004), (.001, .008)], "Kaefer_Panzer", 6)
    T([(s * .016, .10, .185), (s * .05, .15, .22), (s * .095, .165, .235), (s * .125, .145, .25)], [.0035, .003, .0025, .002], "Messing", 6); ei(s * .128, .143, .251, .0085, "Messing", (1, 1, 1), 2)
    for z, zz in ((.085, .15), (.01, .015), (-.07, -.16)):
        T([(s * .055, .07, z), (s * .125, .105, (z + zz) / 2), (s * .155, .045, zz), (s * .19, .006, zz * 1.12)], [.0105, .0095, .007, .004], "Kaefer_Panzer", 8); ei(s * .125, .105, (z + zz) / 2, .0125, "Messing", (1, 1, 1), 2); ei(s * .155, .045, zz, .009, "Messing", (1, 1, 1), 2)
for x, z, r in ((-.03, -.03, .034), (.028, -.075, .028), (.02, .02, .024)):
    lathe("zr", (x, .150, z), [(0, .006), (r * .85, .006), (r * .85, -.004), (0, -.004)], "Messing", 24)
    for i in range(10): a = i / 10 * 2 * pi; box("zq", (x + C(a) * r * .92, .151, z + S(a) * r * .92), (r * .24, .009, r * .24), "Messing", .001)
    lathe("ac", (x, .150, z), [(.006, 0), (.006, .012), (0, .013)], "Messing_Dunkel", 10)
prop("Kaefer_Leib")
for s, n in ((-1, "L"), (1, "R")):       # Flügeldecke, Scharnier vorn (Ursprung am Halsschild)
    def deckel(u, v):
        a = u * pi * .5; zz = -v * .235; w = .098 * (1 - max(0, v - .25) ** 2 * 1.15) * min(1, .72 + v * 1.4) if v < .985 else .035; h = .080 * min(1, .60 + v * 2) * (1 - max(0, v - .35) ** 2 * 1.1)
        rille = .0022 * S(u * 26); return (s * S(a) * (w + rille), C(a) * (h + rille) - .0, zz)
    o = tuch(deckel, 30, 26, "Kaefer_Panzer", 80); mo = o.modifiers.new("d", "SOLIDIFY"); mo.thickness = .004; bake(o); smooth_by_angle(o, 60)
    T([(s * .003, .083 * min(1, .60 + v * 2) * (1 - max(0, v - .35) ** 2 * 1.1), -v * .235) for v in [i / 14 for i in range(15)]], .0028, "Messing", 6); prop("Kaefer_Deckel_" + n)
    tuch(lambda u, v: (s * (.004 + u * .21), .012 * S(u * pi) , -.02 - v * (.10 * S(min(1, u * 1.15 + .12) * pi * .92) + .02) - u * .09), 16, 6, "Kaefer_Fluegel", 80)
    for k in range(4): T([(0, .002, -.02)] + [(s * (.21 * t), .013 * S(t * pi) + .001, -.02 - t * .09 - k * .028 * S(t * pi * .9)) for t in (.3, .6, .95)], .0012, "Messing", 4)
    prop("Kaefer_Fluegel_" + n)
# ---- Jahresuhr: Steinrahmen (3,4 × 3,3 m), Zifferblatt oben, darunter vier Kästen für die Jahreszahl. Rückwand bei z = 0
B(0, .42, .11, 3.3, .84, .22, "Haustein", .03); B(0, -.06, .15, 3.6, .14, .32, "Haustein", .03); B(0, .90, .15, 3.5, .12, .30, "Haustein", .03)
for i in range(4):
    x = (i - 1.5) * .74; B(x, .42, .20, .62, .70, .10, "Messing_Dunkel", .02); B(x, .42, .235, .52, .60, .06, "Uhrblatt", .01)
    for sx in (-1, 1): B(x + sx * .285, .42, .265, .05, .70, .05, "Messing", .012); B(x, .42 + sx * .325, .265, .62, .05, .05, "Messing", .012)
    for sx in (-1, 1):
        for sy in (-1, 1): ei(x + sx * .285, .42 + sy * .325, .29, .02, "Messing", (1, 1, .6), 2)
def scheibe(y, z0, prof, m, k=56): o = lathe("sc", (0, 0, 0), prof, m, k); rot(o, x=pi / 2); o.location = V(0, y, z0); return o
for sx in (-1, 1):
    loft([[(sx * x, .96 + y, z) for x, y in [(1.70, 0), (1.70, .16), (1.50, .22), (1.34, .40), (1.26, .72), (1.12, 1.0), (.9, 1.0), (.9, 0)]] for z in (.0, .22)], "Haustein", 25); ei(sx * 1.52, 1.27, .11, .11, "Haustein", (1, 1, 1), 3)
B(0, 1.5, .08, 2.0, 1.1, .16, "Haustein", .02)
scheibe(2.02, .02, [(0, .24), (1.02, .24), (1.10, .20), (1.10, 0), (0, 0)], "Haustein"); scheibe(2.02, .24, [(.86, .0), (.88, .05), (.96, .06), (1.0, .03), (1.0, 0)], "Messing"); scheibe(2.02, .245, [(0, .018), (.875, .018), (.875, 0)], "Uhrblatt")
for i in range(60):
    a = i / 60 * 2 * pi; r = .82; g = i % 5 == 0; o = box("st", (0, 0, 0), (.028 if g else .010, .09 if g else .04, .008), "Messing_Dunkel", .002); rot(o, y=0); o.rotation_euler = (0, a, 0); o.location = V(S(a) * r, 2.02 + C(a) * r, .268)
RO = ["XII", "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI"]
for i, t in enumerate(RO):
    a = i / 12 * 2 * pi; cu = bpy.data.curves.new("z", "FONT"); cu.body = t; cu.size = .215; cu.align_x = "CENTER"; cu.align_y = "CENTER"; cu.extrude = .003; o = bpy.data.objects.new("z", cu); SC.collection.objects.link(o)
    bpy.context.view_layer.update(); me = bpy.data.meshes.new_from_object(o.evaluated_get(bpy.context.evaluated_depsgraph_get())); bpy.data.objects.remove(o); o = bpy.data.objects.new("z", me); me.materials.clear(); me.materials.append(M("Eisen_Zeiger")); link(o); o.rotation_euler = (pi / 2, 0, 0); o.location = V(S(a) * .65, 2.02 + C(a) * .65, .270)
loft([[(x, 3.10 + y, z) for x, y in [(-.5, 0), (.5, 0), (.36, .13), (.16, .18), (0, .42), (-.16, .18), (-.36, .13)]] for z in (.02, .22)], "Haustein", 25); ei(0, 3.24, .23, .085, "Messing", (1, 1, .4), 3)
prop("Jahresuhr")
def zeiger(L, w):
    loft([[(x, y, z) for x, y in [(-w * .5, -.16), (w * .5, -.16), (w * .8, 0), (w * .45, L * .55), (w * 1.5, L * .70), (0, L), (-w * 1.5, L * .70), (-w * .45, L * .55), (-w * .8, 0)]] for z in (0, .014)], "Eisen_Zeiger", 20); scheibe(0, 0, [(0, .022), (w * 1.1, .022), (w * 1.3, .01), (w * 1.3, 0), (0, 0)], "Messing", 24)
zeiger(.80, .045); prop("Jahresuhr_Minute"); zeiger(.50, .06); prop("Jahresuhr_Stunde")
# ---- Tischkram
lathe("gl", (0, 0, 0), [(0, .0), (.034, .0), (.032, .005), (.006, .010), (.004, .05), (.005, .085), (.020, .098), (.036, .125), (.040, .160), (.035, .195), (.033, .195), (.038, .160), (.034, .127), (.019, .102), (0, .098)], "Glas_Klar", 28)
lathe("we", (0, 0, 0), [(0, .104), (.016, .106), (.030, .127), (.0335, .148), (0, .148)], "Wein_Rot", 24); prop("Weinglas")
lathe("ka", (0, 0, 0), [(0, 0), (.075, 0), (.10, .02), (.105, .07), (.07, .15), (.028, .20), (.026, .26), (.042, .285), (.038, .285), (.022, .26), (.024, .20), (.066, .148), (.10, .07), (0, .008)], "Glas_Klar", 36)
lathe("kw", (0, 0, 0), [(0, .010), (.096, .022), (.099, .07), (.066, .142), (0, .142)], "Wein_Rot", 30); ei(0, .315, 0, .034, "Glas_Klar", (1, 1.1, 1), 2); prop("Karaffe")
o = lathe("kl", (0, 0, 0), [(.13, .0), (.135, .022), (.165, .030), (.205, .022), (.21, 0)], "Holz_Hell", 48); o.scale = (1, 1.25, 1); [B(s * .06, .012, -.262, .035, .02, .05, "Messing", .006) for s in (-1, 1)]; prop("Klobrille")
def tor(r, q, y, m, a=36, b=14):
    T([(C(i / a * 2 * pi) * r, y, S(i / a * 2 * pi) * r) for i in range(a + 1)], q, m, b, False)
tor(.062, .034, .034, "Teig_Braun"); tuch(lambda u, v: (C(u * 2 * pi) * (.062 + .036 * C(pi * v)), .036 + .036 * S(pi * v) * (1 + .1 * S(u * 31)) + .001, S(u * 2 * pi) * (.062 + .036 * C(pi * v))), 48, 8, "Zuckerguss", 80)
for i in range(26): a = R(0, 2 * pi); w = R(.3, .7) * pi; r = .062 + .037 * C(w); o = box("sr", (0, 0, 0), (.011, .003, .003), ["Glas_Rot", "Glas_Blau", "Messing"][i % 3], .001); o.rotation_euler = (0, 0, R(0, 3)); o.location = V(C(a) * r, .036 + .040 * S(w), S(a) * r)
prop("Kringel")
T([(0, .012, -.16), (0, .010, -.04), (0, .004, .03)], [.007, .005, .006], "Zinn", 8); o = ei(0, .008, .065, .036, "Zinn", (1, .35, 1.35), 3); ei(0, .017, .065, .029, "Blei_Fluessig", (1, .28, 1.3), 3); prop("Bleiloeffel")
for n in range(3):
    random.seed(40 + n); K = [[(0, .03, 0, .02), (R(-.05, .05), .03 + R(0, .05), R(-.05, .05), R(.008, .02)), (R(-.08, .08), .03 + R(0, .09), R(-.08, .08), R(.004, .012))] for _ in range(6)]; koerper(K, "Blei_Fluessig", .004, 4, .6); prop("Bleiform_%d" % n)
export(OUT)
