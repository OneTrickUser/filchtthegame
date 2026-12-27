# „Die Fahrkarten, bitte!“: Innenleben des Hogwarts-Express, Imbisswagen, Schaffnerkram, Dachlandschaft → assets/env/express.glb. Front +z, Boden y = 0.
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from benv import *
from mathutils import noise
HIER = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(HIER, "build_tiere.py")).read(); exec(src[src.index("def koerper"):src.index("def pferd")], globals())
j2 = open(os.path.join(HIER, "build_jahr2.py")).read(); exec(j2[j2.index("def ring"):j2.index("# ================= Auto")], globals())
HD = "Holz"
ge = open(os.path.join(HIER, "build_gericht.py")).read(); exec(ge[ge.index("def glatt"):ge.index("# ---- Richterbank")], globals())
OUT = os.path.join(HIER, "..", "assets", "env", "express.glb")
B = lambda x, y, z, w, h, d, m, b=0.010: box("b", (x, y, z), (w, h, d), m, b)
random.seed(1992); R = random.uniform; pi = math.pi; C = math.cos; S = math.sin
T = lambda P, r, m, k=8, zu=False: tube("t", P, r, m, k, zu)
HZ, HD, MS, PL = "Holz_Zug", "Holz", "Messing", "Stoff_Rot"
def rund(x0, y0, x1, y1, r, z, n=5):          # Rechteck mit runden Ecken als Punktliste
    o = []
    for cx, cy, a0 in ((x1 - r, y1 - r, 0), (x0 + r, y1 - r, pi / 2), (x0 + r, y0 + r, pi), (x1 - r, y0 + r, 1.5 * pi)):
        for i in range(n + 1): a = a0 + pi / 2 * i / n; o.append((cx + r * C(a), cy + r * S(a), z))
    return o
def polster(x, y, z, w, h, d, m=PL, nx=3, ny=3, tief=.022, neig=0):    # Kapitonné: gewölbtes Kissen mit eingezogenen Knöpfen (Front +z)
    N, K = nx * 8, ny * 8; bm = bmesh.new(); v = {}
    kn = [((i + (.5 if j % 2 else 0)) / nx, (j + .5) / ny) for j in range(ny) for i in range(nx + 1) if 0.02 < (i + (.5 if j % 2 else 0)) / nx < .98]
    for i in range(N + 1):
        for j in range(K + 1):
            u, t = i / N, j / K; e = min(1, 7 * min(u, 1 - u)) ** .5 * min(1, 7 * min(t, 1 - t)) ** .5
            q = min(((u - a) * w) ** 2 + ((t - b) * h) ** 2 for a, b in kn); f = d * (.35 + .65 * e) - tief * math.exp(-q / .0011) - .010 * math.exp(-q / .008)
            v[i, j] = bm.verts.new(V(x + (u - .5) * w, y + (t - .5) * h * C(neig) - f * S(neig), z + f * C(neig) + (t - .5) * h * -S(neig)))
    for i in range(N):
        for j in range(K): bm.faces.new((v[i, j], v[i + 1, j], v[i + 1, j + 1], v[i, j + 1]))
    o = obj("po", bm, m); smooth_by_angle(o, 80)
    for a, b in kn: ei(x + (a - .5) * w, y + (b - .5) * h * C(neig), z + d - tief + .004 - (b - .5) * h * S(neig), .011, MS, (1, 1, .5), 1)

# ---- Sitzbank (2,5 m) mit Kapitonné-Lehne, Ohren, Heizrohr und Gepäcknetz
B(0, .20, .05, 2.5, .30, .50, HZ); [fuellung(-.94 + i * .626, .21, .305, .60, .28, HZ) for i in range(4)]
B(0, .02, .04, 2.5, .05, .46, HD); T([(-1.2, .07, .36), (1.2, .07, .36)], .022, MS, 10)
o = B(0, .43, .06, 2.46, .15, .62, PL, .05); T([(-1.22, .50, .365), (1.22, .50, .365)], .012, MS, 8)
for i in range(3): polster(-.82 + i * .82, .93, -.24, .80, .80, .11, PL, 3, 3)
for i in range(4): T([(-1.225 + i * .8167, .52, -.15), (-1.225 + i * .8167, 1.32, -.17)], .020, HD, 10)
for s in (-1, 1):      # Ohrenbacken und Armlehnen
    o = B(s * 1.20, 1.15, -.10, .085, .40, .24, PL, .035); T(glatt([(s * 1.20, .70, .30), (s * 1.20, .74, .18), (s * 1.20, .74, -.10)]), [.030] * 11, HD, 12); T([(s * 1.20, .5, .28), (s * 1.20, .69, .29)], .018, MS, 10)
B(0, 1.37, -.20, 2.5, .07, .14, HD, .016); T([(-1.24, 1.42, -.16), (1.24, 1.42, -.16)], .014, MS, 10)
for x in (-1.1, 0, 1.1):          # Netzkonsolen
    T(glatt([(x, 1.92, -.26), (x, 1.90, -.10), (x, 1.98, .12), (x, 2.08, .20)]), .013, MS, 8); T(glatt([(x, 1.72, -.27), (x, 1.78, -.16), (x, 1.90, -.10)]), .010, MS, 8); ei(x, 2.09, .20, .022, MS, (1, 1, 1), 2)
T([(-1.24, 2.07, .20), (1.24, 2.07, .20)], .012, MS, 10); T([(-1.24, 1.93, -.25), (1.24, 1.93, -.25)], .010, MS, 8)
g = lambda u, w: (-1.22 + 2.44 * u, 1.93 + .13 * w * w - .035 * S(pi * w) - .012 * S(u * 9 * pi) ** 2 * S(pi * w), -.25 + .45 * w)
for k in range(33): T([g(min(1, max(0, k / 30 + (w / 6 - .5) * .10)), w / 6) for w in range(7)], .0032, "Kordel", 4); T([g(min(1, max(0, k / 30 - (w / 6 - .5) * .10)), w / 6) for w in range(7)], .0032, "Kordel", 4)
prop("Abteilbank")

# ---- Außenwand mit Fenster, 3,1 m breit, 2,95 hoch (innen +z); Öffnung 1,5 × 1,05 ab y = 0,95
B(0, .46, -.04, 3.1, .92, .10, HZ, .004); B(0, 2.48, -.04, 3.1, .96, .10, HZ, .004)
for s in (-1, 1): B(s * 1.165, 1.475, -.04, .77, 1.11, .10, HZ, .004)
for i in range(3): fuellung(-1.0 + i * 1.0, .50, .015, .92, .62, HZ)
T(rund(-.77, .93, .77, 2.02, .13, .03), .032, HD, 10, True); T(rund(-.735, .965, .735, 1.985, .10, .035), .010, MS, 8, True)
for s in (-1, 1): prism("ec", "xy", "z", [(0, 0), (.14, 0), (0, .14)], .04) if False else None
B(0, 1.475, .0, .03, 1.02, .03, HD, .006); B(0, .905, .06, 1.66, .035, .15, HD, .012); B(0, 1.70, .0, 1.48, .025, .025, HD, .006)
o = B(.0, 1.18, .055, .055, .50, .008, "Leder_Braun", .002); [ei(0, .98 + i * .10, .062, .008, MS, (1, 1, .4), 1) for i in range(4)]
T([(-1.0, 2.13, .10), (1.0, 2.13, .10)], .014, MS, 10); [ei(s * 1.02, 2.13, .10, .030, MS, (1, 1, 1), 2) for s in (-1, 1)]; [T([(s * .97, 2.13, .10), (s * .97, 2.16, .0)], .009, MS, 8) for s in (-1, 1)]
for s in (-1, 1):                # gebundene Vorhänge
    bm = bmesh.new(); v = {}; N, K = 40, 16
    for j in range(K + 1):
        t = j / K; y = 2.12 - 1.26 * t; e = 1 - .52 * math.exp(-((t - .62) / .20) ** 2)
        for i in range(N + 1):
            u = i / N; xx = .98 - .32 * e * u - .02 * (1 - e); v[i, j] = bm.verts.new(V(s * xx, y, .10 + .028 * S(u * 7 * 2 * pi) * (.5 + .5 * e) + .012 * S(u * 11 + t * 3)))
    for i in range(N):
        for j in range(K): bm.faces.new((v[i, j], v[i + 1, j], v[i + 1, j + 1], v[i, j + 1]) if s < 0 else (v[i, j], v[i, j + 1], v[i + 1, j + 1], v[i + 1, j]))
    smooth_by_angle(obj("vo", bm, "Samt_Rot"), 80); o = lathe("bd", (s * .895, 1.31, .10), [(.075, 0), (.080, .02), (.075, .05)], "Goldborte", 16); o.scale = (1.1, .55, 1)
B(0, 2.88, .03, 3.1, .13, .06, HD, .012); B(0, .05, .03, 3.1, .10, .05, HD, .010); B(0, 2.32, .02, 3.1, .04, .03, MS, .006)
for s in (-1, 1): B(s * 1.52, 1.48, .03, .06, 2.9, .05, HD, .010)
prop("Zugwand_Fenster")
B(0, 1.475, 0, 1.50, 1.06, .006, "Glas_Wagen", 0); prop("Zugglas")
# ---- Wand ohne Fenster (gleiches Feld)
B(0, 1.47, -.04, 3.1, 2.94, .10, HZ, .004); [fuellung(-1.0 + i * 1.0, .50, .015, .92, .62, HZ) for i in range(3)]; [fuellung(-1.0 + i * 1.0, 1.55, .015, .92, 1.30, HZ) for i in range(3)]
B(0, 2.88, .03, 3.1, .13, .06, HD, .012); B(0, .05, .03, 3.1, .10, .05, HD, .010); B(0, 2.32, .02, 3.1, .04, .03, MS, .006)
prop("Zugwand")
# ---- Trennwand zwischen Abteilen: 3,2 m (x), beidseitig, mit Spiegelfeldern über der Lehne
B(0, 1.5, 0, 3.2, 3.0, .07, HZ, .004)
for s in (-1, 1):
    for i in range(3): 
        x = -1.0 + i; B(x, 1.67, s * .038, .80, .44, .012, HD, .006); T(rund(x - .38, 1.47, x + .38, 1.87, .05, s * .046), .010, MS, 8, True); B(x, 1.67, s * .046, .72, .36, .006, "Karton" if i != 1 else "Spiegel", .001)
    B(0, 2.88, s * .05, 3.2, .13, .05, HD, .012); B(0, 2.32, s * .045, 3.2, .035, .02, MS, .006)
prop("Abteil_Trennwand")
# ---- Gangseite des Abteils: 3,1 m, Durchgang 1,1 m in der Mitte, Schiebetür halb offen steckt in der Wand
for s in (-1, 1):
    B(s * 1.05, .46, 0, 1.0, .92, .07, HZ, .004); B(s * 1.05, 2.62, 0, 1.0, .76, .07, HZ, .004)
    for q in (-1, 1): 
        o = fuellung(s * 1.05, .48, q * .035, .88, .62, HZ) if q > 0 else None
        if q < 0: B(s * 1.05, .48, -.04, .74, .48, .03, HZ, .012)
        T(rund(s * 1.05 - .44, .96, s * 1.05 + .44, 2.20, .10, q * .036), .026, HD, 10, True); T(rund(s * 1.05 - .41, .99, s * 1.05 + .41, 2.17, .08, q * .040), .008, MS, 6, True)
    for a in (.535, 1.525): B(s * a, 1.48, 0, .07, 2.96, .10, HD, .012)
    T(glatt([(s * .60, 1.0, .07), (s * .60, 1.05, .10), (s * .60, 1.22, .10), (s * .60, 1.27, .07)]), .010, MS, 8)
B(0, 2.62, 0, 1.0, .76, .07, HZ, .004); fuellung(0, 2.62, .03, .92, .44, HZ); B(0, 2.24, 0, 1.12, .07, .12, HD, .012); B(0, 2.88, .05, 3.1, .13, .05, HD, .012); B(0, 2.88, -.05, 3.1, .13, .05, HD, .012)
o = lathe("ns", (0, 0, 0), [(0, 0), (.095, 0), (.10, .008), (.085, .014), (0, .014)], MS, 28); rot(o, x=pi / 2); o.location = V(0, 2.62, .058)
prop("Abteil_Front")
for s in (-1, 1): B(s * 1.05, 1.58, 0, .86, 1.22, .006, "Glas_Wagen", 0)
prop("Abteil_Glas")
# ---- Decke: Tonne 5,5 m breit, 3,1 m lang, mit Spanten, Lüftungsrosette
def tonne(x0, x1, y0, h, z0, z1, m, d=.05, n=24, name="to"):
    P = [(x0 + (x1 - x0) * i / n, y0 + h * S(pi * i / n) ** .8) for i in range(n + 1)]
    loft([[(x, y, z) for x, y in P] + [(x, y + d, z) for x, y in P[::-1]] for z in (z0, z1)], m, 40)
tonne(-2.75, 2.75, 2.90, .30, -1.55, 1.55, "Lack_Creme"); tonne(-2.75, 2.75, 2.84, .30, -1.60, -1.48, HD, .07); tonne(-2.75, 2.75, 2.84, .30, 1.48, 1.60, HD, .07); tonne(-2.75, 2.75, 2.875, .30, -.03, .03, HD, .04)
for x in (-1.7, 1.05): lathe("ro", (x, 3.07 if x < 0 else 3.14, 0), [(.20, .05), (.19, .02), (.14, .0), (.12, .02), (.05, .01), (.02, -.02), (0, -.02)], MS, 28)
prop("Zug_Decke")
# ---- Stirnwand 5,5 m mit Durchgang bei x = -1.7 (1,1 × 2,15)
B(-2.50, 1.5, 0, .5, 3.0, .10, HZ, .004); B(.80, 1.5, 0, 3.9, 3.0, .10, HZ, .004); B(-1.7, 2.62, 0, 1.12, .84, .10, HZ, .004); tonne(-2.75, 2.75, 2.86, .30, -.05, .05, HZ, .02)
for q in (-1, 1):
    for x in (-.45, .65, 1.75): B(x, .52, q * .055, .98, .60, .02, HD, .012); B(x, 1.62, q * .055, .98, 1.24, .02, HD, .012); T(rund(x - .42, 1.07, x + .42, 2.17, .06, q * .066), .009, MS, 6, True)
    for s in (-1, 1): B(-1.7 + s * .59, 1.10, q * .05, .10, 2.2, .06, HD, .014)
    B(-1.7, 2.24, q * .05, 1.34, .12, .07, HD, .016)
prop("Zug_Stirnwand")
# ---- Faltenbalg zwischen den Wagen (Länge 1 m, lichte Weite 1,3 × 2,25)
for i in range(9):
    w = .69 if i % 2 else .78; z = -.48 + i * .12; P = rund(-w, -.02, w, 2.32 + (w - .69), .16, z)
    if i: loft([alt, P], "Leder_Schwarz", 60, False) if False else None
    T(P, .035, "Leder_Schwarz", 8, True); alt = P
loft([[(x * (1 if i % 2 else 1.10), 1.15 + (y - 1.15) * (1 if i % 2 else 1.05), -.50 + i * .0625) for x, y, _ in rund(-.72, -.03, .72, 2.36, .16, 0)] for i in range(17)], "Leder_Schwarz", 20, False) if False else None
B(0, -.02, 0, 1.34, .05, 1.06, "Eisen", .006); [B(0, .012, -.42 + i * .12, 1.2, .012, .035, "Eisen", .004) for i in range(8)]
prop("Faltenbalg")
# ---- WC-Tür (0,78 × 2,05) mit Milchglas und Riegelschild
B(0, 1.03, 0, .78, 2.05, .05, HZ, .006)
for q in (-1, 1): 
    B(0, .42, q * .03, .60, .62, .02, HD, .012); T(rund(-.24, .98, .24, 1.80, .05, q * .03), .022, HD, 8, True)
    B(0, 1.39, q * .026, .46, .80, .008, "Milchglas", .10 if False else .001)
B(.31, 1.0, .035, .07, .20, .015, MS, .004); T(glatt([(.31, 1.03, .04), (.31, 1.03, .085), (.24, 1.03, .09), (.19, 1.025, .088)]), .009, MS, 8)
prop("WC_Tuer")
# ---- Wandlampe: Messingarm mit Tulpenglas
o = lathe("ro", (0, 0, 0), [(0, 0), (.055, 0), (.06, .008), (.04, .016), (.018, .024), (0, .024)], MS, 24); rot(o, x=pi / 2)
T(glatt([(0, 0, .02), (0, -.03, .07), (0, .0, .13), (0, .05, .14)]), [.010] * 16, MS, 10); lathe("ha", (0, .05, .14), [(.0, 0), (.03, .0), (.034, .02), (.026, .04), (0, .04)], MS, 18)
lathe("tu", (0, .085, .14), [(.024, 0), (.045, .02), (.058, .06), (.056, .10), (.072, .14), (.069, .14), (.053, .10), (.055, .06), (.042, .024), (.0, .01)], "Lampe_Warm", 24)
prop("Zuglampe")
# ---- Imbisswagen (1,15 m lang, Front +z)
for y in (.36, .70, 1.02): B(0, y, 0, 1.15, .03, .56, HD, .008); T(rund(-.575, -.28, .575, .28, .05, 0) and [(x, y + .06, z) for x, z, _ in rund(-.575, -.28, .575, .28, .05, 0)], .009, MS, 8, True)
for sx in (-1, 1):
    for sz in (-1, 1):
        T([(sx * .55, .22, sz * .255), (sx * .55, 1.12, sz * .255)], .016, MS, 12); ei(sx * .55, 1.14, sz * .255, .028, MS, (1, 1, 1), 2)
        T([(sx * .42 + .17 * C(a), .17 + .17 * S(a), sz * .30) for a in [i * pi / 12 for i in range(24)]], .013, HD, 8, True); T([(sx * .42 + .183 * C(a), .17 + .183 * S(a), sz * .30) for a in [i * pi / 12 for i in range(24)]], .008, "Eisen", 6, True)
        for k in range(8): a = k * pi / 4; T([(sx * .42, .17, sz * .30), (sx * .42 + .165 * C(a), .17 + .165 * S(a), sz * .30)], .006, HD, 6)
        cylx("na", (sx * .42, .17, sz * .30), .030, .06, MS, "z", 14, .004)
    T([(sx * .42, .17, -.30), (sx * .42, .17, .30)], .010, "Eisen", 8)
T(glatt([(-.56, 1.02, -.22), (-.72, 1.06, -.22), (-.78, 1.10, 0), (-.72, 1.06, .22), (-.56, 1.02, .22)]), .015, MS, 10)
def pastete(x, y, z, r=.055):
    o = lathe("pa", (x, y, z), [(0, 0), (r * .8, 0), (r, r * .35), (r * 1.10, r * .42), (r * 1.06, r * .55), (r * .7, r * .8), (r * .15, r * .92), (0, r * .86)], "Teig_Braun", 18)
    for k in range(12): a = k * pi / 6; ei(x + r * 1.05 * C(a), y + r * .50, z + r * 1.05 * S(a), r * .15, "Teig_Braun", (1, .8, 1), 1)
    for k in range(3): T([(x + r * .5 * C(k * 2.1 + d), y + r * (.93 - abs(d) * .2), z + r * .5 * S(k * 2.1 + d)) for d in (-.2, 0, .2)], r * .05, "Kuerbis", 4)
for i in range(5):
    for j in range(2): pastete(-.44 + i * .125, 1.035, -.14 + j * .13)
for i in range(3): pastete(-.36 + i * .115, 1.085, -.08)
for i in range(4):                 # Kesselkuchen
    x, z = -.42 + i * .125, .17; lathe("kk", (x, 1.035, z), [(.034, 0), (.046, .03), (.05, .05), (.052, .055)], "Kohle", 16); ei(x, 1.095, z, .047, "Zuckerguss", (1, .6, 1), 2)
for i in range(4): x, z = .20 + (i % 2) * .13, -.12 + (i // 2) * .16; lathe("gl", (x, 1.035, z), [(.045, 0), (.05, .01), (.05, .11), (.035, .13), (.035, .145), (.0, .145)], "Glas_Wagen", 18); lathe("de", (x, 1.18, z), [(.038, 0), (.04, .015), (.012, .03), (.014, .045), (0, .05)], MS, 16); [ei(x + R(-.028, .028), 1.05 + R(0, .085), z + R(-.028, .028), .011, random.choice(["Bohne_Rot", "Bohne_Gruen", "Bohne_Blau", "Bohne_Gelb"]), (1.3, 1, 1), 1) for _ in range(26)]
for i in range(6): x = -.46 + i * .10; B(x, .76, .08, .085, .085, .085, ["Lack_Blau", "Violett_Papier"][i % 2] if False else "Stoff_Violett", .004); B(x, .805, .08, .09, .008, .09, MS, .002)        # Schokofrösche
for i in range(5): x = .16 + i * .085; lathe("fl", (x, .715, .06 - .09 * (i % 2)), [(.030, 0), (.032, .01), (.032, .12), (.014, .16), (.014, .20), (.017, .205), (0, .21)], "Kuerbis", 14)
for i in range(3): o = B(-.34 + i * .32, .455, 0, .28, .16, .40, "Karton", .006); B(-.34 + i * .32, .538, 0, .285, .008, .06, "Stoff_Rot", .002)
prop("Imbisswagen")
pastete(0, 0, 0, .085); prop("Kuerbispastete")
# ---- Knipszange (Griff im Ursprung, Maul nach oben) und Schaffnermütze
for s in (-1, 1): T(glatt([(s * .030, -.085, 0), (s * .034, -.03, 0), (s * .018, .03, 0), (-s * .006, .065, 0), (-s * .014, .10, 0)]), [.0065] * 21, "Chrom", 10)
cylx("ni", (0, .052, 0), .011, .022, MS, "z", 16, .002); cylx("st", (0, .095, 0), .006, .03, "Chrom", "x", 10)
T([(.034 * C(a) * .4, -.02 + .02 * S(a), .0) for a in [i * pi / 8 for i in range(9)]], .0025, "Eisen", 6); prop("Knipszange")
lathe("mu", (0, 0, 0), [(.098, 0), (.100, .045), (.100, .048), (.128, .085), (.130, .098), (.110, .108), (.05, .112), (0, .113)], "Stoff_Schaffner", 36); lathe("ba", (0, .0, 0), [(.1005, .002), (.1025, .004), (.1025, .042), (.1005, .044)], "Goldborte", 36)
P = [[(.098 * S(a) * (1 + .0 * k) * (1 + k * .02), .006 - k * .030, .098 * C(a) + k * .060 * max(0, C(a)) ** .6) for a in [-1.15 + 2.3 * i / 16 for i in range(17)]] for k in (0, .5, 1)]
bm = bmesh.new(); vs = [[bm.verts.new(V(*p)) for p in r] for r in P]; [bm.faces.new((vs[k][i], vs[k][i + 1], vs[k + 1][i + 1], vs[k + 1][i])) for k in range(2) for i in range(16)]; o = obj("sc", bm, "Lack_Schwarz"); m_ = o.modifiers.new("s", "SOLIDIFY"); m_.thickness = .004; bake(o); smooth_by_angle(o, 60)
ei(0, .066, .118, .020, MS, (1, 1, .35), 2); [T([(s * .02, .066, .118), (s * .05, .076, .108)], [.008, .002], MS, 8) for s in (-1, 1)]; prop("Schaffnermuetze")
# ---- Wagendach zum Drauflaufen (17 m lang, z), Laufbohle in der Mitte, Lüfter, Oberkante Bohle y = 0
P = [(-1.50 + 3.0 * i / 20, -.42 * abs((i - 10) / 10) ** 2.4 - .03) for i in range(21)]
loft([[(x, y, z) for x, y in P] + [(x * .98, y - .06, z) for x, y in P[::-1]] for z in (-8.5, 8.5)], "Dach_Zug", 40)
for i in range(18): z = -8.45 + i * .994; T([(x, y + .008, z) for x, y in P], .014, "Dach_Zug", 6)
for s in (-1, 1):
    for k in range(6): B(s * .16, -.012, -7.05 + k * 2.82, .28, .028, 2.80, "Holz_Verwittert", .006)
    for k in range(12): B(s * .16, -.045, -7.8 + k * 1.42, .30, .05, .05, "Eisen", .004)
    T([(s * 1.47, -.40, -8.5), (s * 1.47, -.40, 8.5)], .03, MS, 8)
for k in range(4): x = .85 * (-1) ** k; z = -6.2 + k * 4.1; lathe("lu", (x, -.20, z), [(.11, 0), (.10, .06), (.07, .10), (.07, .20), (.15, .21), (.17, .25), (.12, .31), (.02, .34), (0, .34)], "Dach_Zug", 20)
prop("Zugdach")
# ---- Signalbrücke: 9 m breit, Querträger mit zwei Formsignalen; Unterkante Träger y = 4,95 über Schiene
for s in (-1, 1):
    for q in (-1, 1): B(s * 4.4 + q * .14, 3.0, 0, .07, 6.0, .10, "Eisen", .006)
    for k in range(10): T([(s * 4.4 - .14, .3 + k * .58, 0), (s * 4.4 + .14, .59 + k * .58, 0)], .018, "Eisen", 6)
for y in (5.0, 5.55): B(0, y, 0, 9.1, .09, .12, "Eisen", .006)
for k in range(16): T([(-4.4 + k * .55, 5.04 if k % 2 else 5.52, 0), (-3.85 + k * .55, 5.52 if k % 2 else 5.04, 0)], .02, "Eisen", 6)
B(0, 5.62, -.3, 9.0, .04, .7, "Holz_Verwittert", .006)
for x in (-2.2, 2.2): lathe("ma", (x, 5.6, 0), [(.06, 0), (.045, 1.7), (.06, 1.72), (.02, 1.9), (0, 1.92)], "Holz_Weiss", 12); o = B(x - .48, 7.1, .08, 1.0, .20, .03, "Lack_Rot", .006); B(x - .78, 7.1, .098, .10, .20, .01, "Holz_Weiss", .001); lathe("la", (x + .1, 6.98, .1), [(.05, 0), (.06, .02), (.06, .14), (.03, .18), (0, .19)], "Lampe_Warm", 12)
prop("Signalbruecke")
# ---- Tunnelportal: Quadermauer 22 × 13 m mit Öffnung 6,4 m (Scheitel 6,0 über Schiene), Tiefe 1,4
N = 20; I = [(-3.2, -1.0), (-3.2, 2.8)] + [(-3.2 * C(pi * i / N), 2.8 + 3.2 * S(pi * i / N)) for i in range(1, N)] + [(3.2, 2.8), (3.2, -1.0)]
bm = bmesh.new()
def fl(z, um):
    a = [bm.verts.new(V(x, y, z)) for x, y in I]; b = []
    for x, y in I: d = max(abs(x) / 11.0, (y - 2.0) / 9.0 if y > 2.0 else 0, 1e-3); b.append(bm.verts.new(V(x / d if d > 1e-3 else x, (2.0 + (y - 2.0) / d) if y > 2.0 else y, z)))
    for i in range(len(I) - 1): bm.faces.new((a[i], a[i + 1], b[i + 1], b[i]) if um else (b[i], b[i + 1], a[i + 1], a[i]))
    return a, b
a1, b1 = fl(.7, False); a2, b2 = fl(-.7, True)
for i in range(len(I) - 1): bm.faces.new((a1[i], a1[i + 1], a2[i + 1], a2[i])); bm.faces.new((b2[i], b2[i + 1], b1[i + 1], b1[i]))
bmesh.ops.recalc_face_normals(bm, faces=bm.faces); obj("po", bm, "Stein_Quader")
for i in range(17):
    a = pi * (i + .5) / 17; o = B(0, 0, 0, .56, .80, .30, "Stein_Trim", .04); rot(o, z=a - pi / 2); o.location = V(-3.55 * C(a) * -1, 2.8 + 3.55 * S(a), .75)
B(0, 11.2, 0, 22.6, .5, 1.8, "Stein_Trim", .05); o = B(0, 6.9, .82, .62, 1.0, .40, "Stein_Trim", .05)
prop("Tunnelportal")
export(OUT)
