# Festschmuck → assets/env/fest.glb: Tannengirlande quer durch den Korridor, Bogengirlande, großer Kranz mit Schleife
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from benv import *
D = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(D, "build_tiere.py")).read(); exec(src[src.index("def koerper"):src.index("def pferd")], globals())
OUT = os.path.join(D, "..", "assets", "env", "fest.glb")
random.seed(24); R = random.uniform; pi = math.pi; S = math.sin; C = math.cos

def tannen(pts, dicke, dichte, zweig=.15):
    """Girlande aus kleinen Tannenzweigen entlang der Punkte (Spielkoordinaten)."""
    P = [Vector(p) for p in pts]; bm = bmesh.new(); bh = bmesh.new(); up0 = Vector((0, 1, 0))
    for a, b in zip(P, P[1:]):
        L = (b - a).length; t = (b - a) / L; s = t.cross(up0); s = s.normalized() if s.length > .1 else Vector((0, 0, 1)); u = s.cross(t).normalized(); n = max(1, round(L * dichte))
        for k in range(n):
            p = a + t * L * ((k + R(0, 1)) / n); w = R(0, 2 * pi); r = s * C(w) + u * S(w); d = (t * R(.5, 1.1) + r * R(.6, 1.0) - up0 * .15).normalized(); LL = zweig * R(.75, 1.15); e0 = p + r * dicke * .25; e1 = e0 + d * LL
            q = d.cross(r); q = q.normalized() if q.length > .05 else u; o = q.cross(d).normalized()
            v = [bh.verts.new(V(*(e0 + q * .004))), bh.verts.new(V(*(e0 - q * .004))), bh.verts.new(V(*(e1)))]; bh.faces.new(v)
            for j in range(20):       # Nadeln: rundum, nach vorn gelegt
                f = (j + .5) / 20; g = e0.lerp(e1, f); w2 = j * 2.4; m = (q * C(w2) + o * S(w2) * .55); nd = (m * R(.8, 1.0) + d * .75).normalized(); nl = .046 * (1.1 - .45 * f); br = nd.cross(m.cross(nd) if abs(nd.dot(m)) < .99 else o); br = br.normalized() * .0033 if br.length > .01 else q * .0033
                bm.faces.new((bm.verts.new(V(*(g - br))), bm.verts.new(V(*(g + br))), bm.verts.new(V(*(g + nd * nl)))))
    obj("na", bm, "Tannennadel"); obj("ho", bh, "Tannenholz"); tube("kern", [tuple(p) for p in P], dicke * .33, "Tannenkern", 7)

def bogen(a, b, tief, n=14):
    a, b = Vector(a), Vector(b); return [tuple(a.lerp(b, i / n) - Vector((0, tief * (1 - (2 * i / n - 1) ** 2), 0))) for i in range(n + 1)]
def kugel(p, r, mat):
    lathe("kg", (p[0], p[1] - r, p[2]), [(0, 0)] + [(r * S(pi * i / 14), r - r * C(pi * i / 14)) for i in range(1, 14)] + [(0, 2 * r)], mat, 22); cylx("ka", (p[0], p[1] + r + .008, p[2]), r * .22, .022, "Gold", "y", 12, .002)
def schleife(c, k, vor):
    # flache Schleife an einer senkrechten Fläche (vor = +z)
    c = Vector(c); N = Vector((0, 0, 1))
    for sx in (-1, 1):
        Q = []
        for i in range(17):
            t = i / 16; w = pi * t; Q.append(tuple(c + Vector((sx * k * .62 * S(w) ** .85, k * (.30 * S(2 * w) * .6 + .10 * S(w)), k * (.16 * (1 - C(2 * w)) * .5 + .03 + (.05 if t > .5 else 0))))))
        straehne(Q, k * .20, k * .20, "Schleifenband", (0, .35, 1))
        straehne([tuple(c + Vector((sx * k * (.05 + .30 * t + .05 * S(5 * t)), -k * 1.02 * t, k * (.05 + .05 * S(7 * t))))) for t in [i / 10 for i in range(11)]], k * .17, k * .21, "Schleifenband", (1, .2 * sx, 0))
    o = box("kn", tuple(c + Vector((0, 0, k * .09))), (k * .17, k * .20, k * .13), "Schleifenband", k * .045)

# quer durch den Korridor: Kapitell (±3,58 | 5,36) → Balkenmitte (0 | 6,50), je ein Bogen (Ursprung Bodenmitte, unter dem Deckenbalken)
for s in (-1, 1):
    Q = bogen((s * 3.56, 5.34, 0), (0, 6.46, 0), .62); tannen(Q, .15, 62)
    for k, i in enumerate((2, 4, 6, 8, 10, 12)): kugel((Q[i][0], Q[i][1] - .155, R(-.03, .03)), R(.050, .066), ("Kugel_Rot", "Kugel_Gold")[k % 2])
for vz in (1, -1):
    pass
schleife((0, 6.40, .10), .50, 1)
prop("Girlande_Quer")
# Bogengirlande 3,2 m (Wand, Tisch, Geländer), Ursprung Mitte oben
Q = bogen((-1.6, 0, 0), (1.6, 0, 0), .42); tannen(Q, .13, 60)
for k, i in enumerate((2, 5, 9, 12)): kugel((Q[i][0], Q[i][1] - .14, .05), .052, ("Kugel_Rot", "Kugel_Gold")[k % 2])
for s in (-1, 1): schleife((s * 1.6, .02, .08), .30, 1)
prop("Girlande_Bogen")
# Kranz 1,15 m, Schleife unten, Rücken an der Wand (z = 0)
K = [(.45 * C(a), .45 * S(a), .10) for a in [2 * pi * i / 40 for i in range(41)]]
tannen(K, .20, 130, .16)
for i in range(11): a = 2 * pi * (i + .5) / 11; kugel((.44 * C(a), .44 * S(a), .215), (.042, .055, .036)[i % 3], ("Kugel_Rot", "Kugel_Gold", "Kugel_Rot")[i % 3])
schleife((0, -.42, .23), .46, 1)
prop("Festkranz")
export(OUT)
