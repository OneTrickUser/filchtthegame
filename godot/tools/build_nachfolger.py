# „Der Nachfolger“: acht Schlüssel, jeder mit eigenem Charakter, der große Ring und der Abschiedskorb → assets/env/nachfolger.glb
# Schlüssel hängen: Öse oben im Ursprung, Bart unten (−y), flach in der x-y-Ebene, etwa 0,17 lang.
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from benv import *
import bmesh
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "env", "nachfolger.glb")
B = lambda x, y, z, w, h, d, m, b=0.0012, ry=0.0: box("b", (x, y, z), (w, h, d), m, b, ry)
T = lambda P, r, m, k=10, zu=False: tube("t", P, r, m, k, zu)
pi = math.pi; C = math.cos; S = math.sin; random.seed(2006); R = random.uniform
def reif(x, y, r, d, m, n=28, sx=1.0, sy=1.0): T([(x + S(i / n * 2 * pi) * r * sx, y + C(i / n * 2 * pi) * r * sy, 0) for i in range(n + 1)], d, m, 10)
def glatt(P, n=5):      # Catmull-Rom durch die Punkte
    Q = []; L = len(P); zu = P[0] == P[-1]
    for i in range(L - 1):
        a = P[i - 1] if i else (P[-2] if zu else P[0]); b, c = P[i], P[i + 1]; d = P[i + 2] if i + 2 < L else (P[1] if zu else P[-1])
        for k in range(n):
            t = k / n; Q.append(tuple(.5 * (2 * b[j] + (c[j] - a[j]) * t + (2 * a[j] - 5 * b[j] + 4 * c[j] - d[j]) * t * t + (3 * b[j] - a[j] - 3 * c[j] + d[j]) * t ** 3) for j in range(3)))
    return Q + [P[-1]]
def kugel(x, y, z, r, m, n=16): lathe("k", (x, y - r, z), [(0.0001, 0)] + [(r * S(i / 8 * pi), r - r * C(i / 8 * pi)) for i in range(1, 8)] + [(0.0001, 2 * r)], m, n)
def schaft(y0, y1, r, m, wulst=()):
    P = [(.0002, y1 - .002), (r * .8, y1), (r, y1 + .002)]
    for w in sorted(wulst): P += [(r, w - .004), (r * 1.55, w - .002), (r * 1.55, w + .002), (r, w + .004)]
    lathe("s", (0, 0, 0), P + [(r, y0)], m, 18)
def bart(y, zacken, m, d=.007, t=.030):
    for (dy, w) in zacken: B(.004 + w / 2, y + dy, 0, w, .0075, d, m)
    B(.007, y + sum(z[0] for z in zacken) / len(zacken), 0, .010, abs(zacken[-1][0] - zacken[0][0]) + .0075, d, m)

# 1 Kerker: grob, ganz verrostet, mit abgebrochener Zacke und Kettenglied
reif(0, -.024, .021, .0052, "Schl_Rost"); schaft(-.044, -.160, .0062, "Schl_Rost", (-.052, -.060)); bart(-.140, ((-.012, .024), (0, .010), (.012, .026)), "Schl_Rost", .009)
reif(.016, -.052, .011, .0028, "Schl_Rost", 16, .6); prop("Schl_Kerker")
# 2 Gewächshaus: Messing grün angelaufen, Griff als Blatt, Ranke um den Schaft
T(glatt([(0, -.002, 0), (-.020, -.018, 0), (-.017, -.036, 0), (0, -.050, 0), (.017, -.036, 0), (.020, -.018, 0), (0, -.002, 0)]), .0036, "Schl_Gruen"); T([(0, -.004, 0), (0, -.050, 0)], .0024, "Schl_Gruen")
for y, x in ((-.020, .012), (-.030, .013)):
    for s in (-1, 1): T([(0, y - .008, 0), (s * x, y + .004, 0)], .0016, "Schl_Gruen", 7)
schaft(-.048, -.158, .0048, "Schl_Gruen"); T([(S(i * .55) * .0068, -.060 - i * .0032, C(i * .55) * .0068) for i in range(24)], .0015, "Schl_Ranke", 6)
for i in (5, 12, 19): kugel(S(i * .55) * .0095, -.060 - i * .0032, C(i * .55) * .0095, .0035, "Schl_Ranke", 8)
bart(-.146, ((-.008, .018), (.004, .018)), "Schl_Gruen"); prop("Schl_Gewaechshaus")
# 3 Küche: kurz und dick, Griff wie eine Birne
lathe("birne", (0, -.052, 0), [(.0002, 0), (.012, .001), (.020, .010), (.021, .020), (.014, .032), (.008, .042), (.006, .048), (.0002, .050)], "Schl_Birne", 24); T([(0, -.004, 0), (.003, .004, 0), (.009, .008, 0)], .0018, "Holz", 7); reif(0, 0, .007, .0018, "Messing", 16)
schaft(-.050, -.120, .0100, "Messing", (-.058,)); bart(-.106, ((-.009, .022), (.009, .022)), "Messing", .012); prop("Schl_Kueche")
# 4 Astronomieturm: lang, dünn, silbern, Griff Mondsichel mit Stern
T([(S(a) * .022, -.026 + C(a) * .022, 0) for a in [(.35 + i / 22 * 5.3) for i in range(23)]], .0040, "Schl_Silber"); kugel(.006, -.026, 0, .0055, "Schl_Stern", 12)
for i in range(5): a = i / 5 * 2 * pi; T([(.006, -.026, 0), (.006 + S(a) * .0125, -.026 + C(a) * .0125, 0)], .0016, "Schl_Stern", 6)
reif(0, -.001, .006, .0016, "Schl_Silber", 14); schaft(-.047, -.190, .0036, "Schl_Silber", (-.056, -.064, -.072)); bart(-.178, ((-.006, .014), (.002, .009), (.010, .014)), "Schl_Silber", .005); prop("Schl_Turm")
# 5 Mädchenklo im zweiten Stock: Griff als Tropfen, nass, mit hängenden Tropfen
T(glatt([(0, -.002, 0), (-.012, -.022, 0), (-.018, -.036, 0), (-.012, -.050, 0), (0, -.054, 0), (.012, -.050, 0), (.018, -.036, 0), (.012, -.022, 0), (0, -.002, 0)]), .0038, "Schl_Nass"); kugel(0, -.036, 0, .0105, "Schl_Tropfen", 18)
schaft(-.052, -.160, .0050, "Schl_Nass", (-.062,)); bart(-.146, ((-.010, .020), (0, .020), (.010, .012)), "Schl_Nass")
for x, y, r in ((.006, -.075, .0034), (-.004, -.098, .0028), (.022, -.162, .0036), (.0, -.168, .0046)): kugel(x, y, .004, r, "Schl_Tropfen", 10)
prop("Schl_Klo")
# 6 Verbotene Abteilung: Griff als Maul mit Zähnen, ein Auge
for s in (-1, 1): T(glatt([(s * .003, -.004, 0), (s * .021, -.014, 0), (s * .024, -.028, 0), (s * .014, -.044, 0), (0, -.050, 0)]), .0044, "Schl_Schwarz")
for i in range(5):
    x = -.014 + i * .007; lathe("z", (x, -.017 - abs(i - 2) * .001, 0), [(.0002, -.009), (.0028, 0), (.0002, .001)], "Zahn", 8); lathe("z", (x * .8, -.040 + abs(i - 2) * .0015, 0), [(.0028, 0), (.0002, .008)], "Zahn", 8)
kugel(0, -.004, .003, .0062, "Schl_Auge", 14); kugel(0, -.004, .0078, .0022, "Schwarz", 10)
schaft(-.050, -.160, .0054, "Schl_Schwarz", (-.060, -.150)); bart(-.140, ((-.010, .022), (-.002, .014), (.008, .022)), "Schl_Schwarz"); prop("Schl_Verboten")
# 7 Große Halle: groß, golden, Griff als Kleeblatt mit rotem Stein
for a in (0, 2 * pi / 3, 4 * pi / 3): reif(S(a) * .015, -.028 + C(a) * .015, .0115, .0036, "Gold_Glanz", 20)
kugel(0, -.028, .001, .0075, "Schl_Rubin", 16); schaft(-.040, -.172, .0070, "Gold_Glanz", (-.050, -.060, -.160)); bart(-.146, ((-.014, .028), (-.005, .020), (.005, .020), (.014, .028)), "Gold_Glanz", .009); prop("Schl_Halle")
# 8 Besenkammer: aus Holz geschnitzt, mit Schnur und kleinen Borsten
T([(0, .002, 0), (0, -.030, 0)], .0062, "Holz"); kugel(0, -.006, 0, .0105, "Holz", 14); T([(-.006, -.020, .003), (.006, -.023, .003), (-.006, -.026, .003), (.006, -.029, .003)], .0018, "Seil", 6)
schaft(-.026, -.128, .0060, "Holz"); B(.014, -.118, 0, .022, .011, .009, "Holz")
for i in range(34): a = R(0, 6.28); r = R(0, .010); T([(S(a) * .004, -.126, C(a) * .004), (S(a) * r * 1.3, -.160 - R(0, .008), C(a) * r)], .0008, "Stroh", 4)
prop("Schl_Besen")
# Ring: großer Eisenring, vorn eine Stange für acht Schlüssel (für die Nahansicht)
T([(-.62, 0, 0), (.62, 0, 0)], .0085, "Eisen", 14)
for s in (-1, 1): kugel(s * .63, 0, 0, .020, "Messing", 18); lathe("w", (s * .60, 0, 0), [(.0085, -.01), (.014, -.006), (.014, .006), (.0085, .01)], "Messing", 14)
prop("Schl_Stange")
# Abschiedskorb: Korb mit Schleife, Wollsocken, Zitronendrops, Essigflasche
lathe("korb", (0, 0, 0), [(.0, .004), (.15, .004), (.165, .02), (.185, .12), (.195, .16), (.188, .165), (.175, .12), (.155, .025), (.0, .020)], "Seil", 34)
for k in range(8): reif2 = [(S(i / 34 * 2 * pi) * (.166 + k * .0038), .022 + k * .019, C(i / 34 * 2 * pi) * (.166 + k * .0038)) for i in range(35)]; T(reif2, .0075, "Stroh" if k % 2 else "Seil", 6)
T(glatt([(-.19, .16, 0), (-.17, .32, 0), (-.08, .42, 0), (0, .445, 0), (.08, .42, 0), (.17, .32, 0), (.19, .16, 0)]), .011, "Seil", 8)
lathe("fl", (-.06, .06, -.02), [(.0, 0), (.036, .002), (.040, .02), (.040, .14), (.020, .18), (.014, .20), (.014, .235), (.018, .236), (.018, .25), (.0, .25)], "Schl_Flasche", 22); B(-.06, .15, .0205, .05, .055, .004, "Papier", .001)
for s in (0, 1): T([(.07 + s * .05, .10, .03), (.07 + s * .05, .22, .02 + s * .02), (.075 + s * .05, .25, .06 + s * .02)], .026, "Schl_Wolle", 12, True)
for i in range(16): a = R(0, 6.28); r = R(0, .09); kugel(.02 + S(a) * r, .135 + R(0, .02), -.06 + C(a) * r * .6, .013, "Schl_Drops", 8)
for s in (-1, 1): T([(0, .445, 0), (s * .05, .485, .01), (s * .085, .455, .01), (s * .045, .432, .01), (0, .445, 0)], .008, "Schl_Rubin", 8); T([(0, .445, .008), (s * .03, .39, .02), (s * .045, .34, .02)], .006, "Schl_Rubin", 8)
prop("Abschiedskorb")
# Tillys Taschen: gefalteter Lappen und ein Apfel
for i in range(4): B(R(-.002, .002), .005 + i * .009, R(-.002, .002), .15 - i * .002, .0085, .11 - i * .002, "Schl_Lappen", .004, R(-.03, .03))
B(0, .0385, .018, .144, .0012, .012, "Schl_Rubin", 0); prop("Lappen")
lathe("a", (0, 0, 0), [(.002, .006), (.016, .000), (.031, .014), (.037, .034), (.034, .052), (.020, .064), (.008, .060), (.001, .054)], "Schl_Apfel", 26); T([(0, .054, 0), (.003, .070, 0), (.008, .078, 0)], .0018, "Holz", 6)
prop("Apfel_Tilly")
export(OUT)
