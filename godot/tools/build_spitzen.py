# Hohe, schlanke Türme hinter der Schlossfassade (Silhouette) → assets/env/spitzen.glb; benutzt die Bausteine aus build_land.py (steht in Weltkoordinaten der Ländereien)
import os, sys
HIER = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HIER)
q = open(os.path.join(HIER, "build_land.py"), encoding="utf-8").read(); __file__ = os.path.join(HIER, "build_land.py")
exec(q[:q.index("# ================= Schloss Mitte")])
OUT = os.path.join(HIER, "..", "assets", "env", "spitzen.glb"); random.seed(1993)
def lancet(p, yaw, w, h, warm=True):                 # einfaches Fenster: aus der Ferne reicht Scheibe, Rahmen, Kreuz
    n = names(); s = h * 0.66; prism("gl", (0, 0, 0.03), "z", arch_pts(w, s, None, 5), 0.02, "Bleiglas" if warm else "Bleiglas_Dunkel", uv=True); ring(w, s, 0.16, 0.34, 0.08, T_, None, 5)
    boxes([(0, s * 0.55, 0.08, 0.08, s * 1.1, 0.1), (0, s * 0.5, 0.08, w, 0.08, 0.1), (0, -0.08, 0.14, w + 0.6, 0.18, 0.4)], T_); at(since(n), p, yaw)
def wimpel(x, y, z, l, yaw):
    bm = bmesh.new(); n = 10; P = []
    for i in range(n + 1):
        t = i / n; w = math.sin(t * 7.0) * 0.28 * t; h = 0.95 * (1 - t)
        c = [(x + math.cos(yaw) * l * t - math.sin(yaw) * w, z + math.sin(yaw) * l * t + math.cos(yaw) * w)] * 2
        P.append([bm.verts.new(V(c[0][0], y - 0.12 * l * t * t + s * h, c[0][1])) for s in (-1, 1)])
    for i in range(n): bm.faces.new((P[i][0], P[i][1], P[i + 1][1], P[i + 1][0]))
    o = obj("wp", bm, "Stoff_Haus"); m = o.modifiers.new("s", "SOLIDIFY"); m.thickness = 0.05
def spitz(x, z, r, h, rh, wins, toechter=0):
    turm(x, z, r, h, rh, wins, 20)
    tube("fs", [(x, h + rh + 2.5, z), (x, h + rh + 7.0, z)], 0.07, "Eisen", 6); wimpel(x, h + rh + 6.0, z, r * 0.9 + 1.4, 0.35 + R(-0.2, 0.2))
    for k in range(toechter):                       # Erkertürmchen, die oben am Turm kleben
        a = 0.9 + k * 2.1; rr = r * 0.36; X, Z = x + math.cos(a) * (r + rr * 0.4), z + math.sin(a) * (r + rr * 0.4); y0 = h * (0.6 + 0.07 * k)
        lathe("et", (X, y0, Z), [(0.05, -rr * 3.2), (rr * 0.5, -rr * 2.0), (rr * 1.0, -rr * 0.6), (rr * 1.12, -0.3), (rr * 1.12, 0), (rr, 0.1), (rr, h * 0.17), (rr * 1.18, h * 0.17 + 0.2), (rr * 1.18, h * 0.17 + 0.6), (0, h * 0.17 + 0.6)], W_, 14)
        lathe("ed", (X, y0 + h * 0.17 + 0.55, Z), [(rr * 1.3, 0), (rr * 0.8, rr * 1.6), (rr * 0.35, rr * 3.6), (0.04, rr * 5.6)], D_, 14)
        lancet((X + math.cos(a) * rr * 0.98, y0 + h * 0.05, Z + math.sin(a) * rr * 0.98), math.pi / 2 - a, 0.6, 1.7, True)
for t in ((22, -104, 5.2, 82, 24, 9, 3), (-18, -101, 3.8, 72, 19, 7, 2), (-49, -98, 4.2, 60, 18, 7, 2), (62, -108, 4.4, 66, 19, 7, 2), (4, -128, 6.4, 92, 27, 6, 3), (82, -100, 3.4, 52, 15, 5, 1), (-70, -90, 3.2, 46, 14, 5, 1)): spitz(*t)
# hohe Brücke zwischen den beiden großen Türmen
for a, b, y in (((-18, -101), (22, -104), 47.0), ((-49, -98), (-18, -101), 38.0)):
    d = Vector((b[0] - a[0], b[1] - a[1])); L = d.length; yaw = math.atan2(-d.y, d.x); c = ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2); m = names()
    B(0, y + 1.9, 0, L, 3.8, 3.0, W_, 0.0); B(0, y - 0.1, 0, L, 0.4, 3.5, T_, 0.04); B(0, y + 3.9, 0, L, 0.35, 3.5, T_, 0.04)
    for s in (-1, 1): o = B(0, 0, 0, L, 0.16, 2.5, D_, 0.02); rot(o, x=s * 0.75); o.location = V(0, y + 4.8, s * 0.86)
    nb = int(L / 6.5)
    for k in range(nb):
        x = -L / 2 + L * (k + 0.5) / nb; lancet((x, y + 0.9, 1.5), 0, 0.9, 2.3, True)
        ring(L / nb - 1.0, -2.2, 0.5, 2.4, 0.0, W_, None, 8); o = SC.collection.objects[-1]; o.location = V(x, y - 1.4, 0)
    at(since(m), (c[0], 0, c[1]), yaw)
prop("Schloss_Spitzen")
export(OUT)
