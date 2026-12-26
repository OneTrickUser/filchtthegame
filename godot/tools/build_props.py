# Kleinteile für alle Räume → assets/env/fackel.glb: Kopf (Ursprung = Flammenfuß), Arm (Länge 1 m entlang +z, wird skaliert), Platte (Rückseite bei z=0)
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from benv import *
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "env", "fackel.glb")
def lz(name, prof, mat, seg=18): return lathe(name, (0, 0, 0), prof, mat, seg)
P = [lz("h", [(0, -0.92), (0.014, -0.91), (0.026, -0.86), (0.028, -0.5), (0.036, -0.35), (0.042, -0.24), (0, -0.24)], "Holz_Balken", 14)]
for y in (-0.8, -0.62): P.append(lz("w", [(0.026, y), (0.034, y + 0.008), (0.034, y + 0.03), (0.026, y + 0.038)], "Eisen", 14))
P.append(lz("k", [(0.04, -0.36), (0.055, -0.35), (0.06, -0.3), (0.05, -0.28), (0.05, -0.36)], "Eisen"))
for y, r in ((-0.2, 0.078), (-0.06, 0.1)): P.append(lz("r", [(r, y), (r + 0.012, y + 0.003), (r + 0.012, y + 0.024), (r, y + 0.027), (r - 0.006, y + 0.013), (r, y)], "Eisen", 22))
for i in range(6):      # Körbchen aus geschmiedeten Bügeln
    a = i * math.pi / 3
    for (y0, r0), (y1, r1) in (((-0.31, 0.05), (-0.19, 0.084)), ((-0.19, 0.084), (-0.05, 0.106)), ((-0.05, 0.106), (0.05, 0.13)), ((0.05, 0.13), (0.075, 0.15))):
        c = Vector((math.cos(a) * (r0 + r1) / 2, (y0 + y1) / 2, math.sin(a) * (r0 + r1) / 2)); L = math.hypot(y1 - y0, r1 - r0)
        b = box("b", (0, 0, 0), (0.007, L + 0.008, 0.02), "Eisen", 0.003); b.rotation_euler = (Matrix.Rotation(-a, 3, "Z") @ Matrix.Rotation(math.atan2(r1 - r0, y1 - y0), 3, "Y")).to_euler(); b.location = V(*c)
P.append(lz("d", [(0, -0.26), (0.05, -0.25), (0.068, -0.17), (0.072, -0.08), (0.058, -0.01), (0.03, 0.03), (0, 0.035)], "Docht", 16))
for k in range(5): P.append(lz("s", [(0.05 + 0.02 * min(1, k / 2), -0.23 + 0.045 * k), (0.066 + 0.012 * min(1, k / 2), -0.215 + 0.045 * k), (0.05 + 0.02 * min(1, k / 2), -0.2 + 0.045 * k)], "Docht", 16))
P += [o for o in SC.collection.objects if o.name.split(".")[0] == "b"]
A = [box("A", (0, -0.34, 0.5), (0.03, 0.03, 1.0), "Eisen", 0.0), box("A", (0, -0.72, 0.5), (0.02, 0.02, 1.0), "Eisen", 0.0)]
A.append(lz("ring", [(0.028, -0.735), (0.042, -0.735), (0.042, -0.705), (0.028, -0.705), (0.028, -0.735)], "Eisen", 16)); A_ring = A.pop(); P.append(A_ring)
W = [box("W", (0, -0.53, -0.012), (0.15, 0.56, 0.024), "Eisen", 0.008), box("W", (0, -0.34, -0.03), (0.07, 0.07, 0.05), "Eisen", 0.012), box("W", (0, -0.72, -0.03), (0.055, 0.055, 0.05), "Eisen", 0.012)]
for x in (-0.05, 0.05):
    for y in (-0.3, -0.53, -0.76): s = cyl("n", (0, 0, 0), 0.013, 0.014, "Eisen", 8); s.rotation_euler = (math.pi / 2, 0, 0); s.location = V(x, y, -0.026); W.append(s)
def grp(objs, name):
    seen = set(); objs = [o for o in objs if not (o.name in seen or seen.add(o.name))]
    by = {}
    for o in objs: by.setdefault(o.data.materials[0].name, []).append(o)
    for m, l in by.items(): join(l, name + "__" + m)
grp(P, "Kopf"); grp(A, "Arm"); grp(W, "Platte")
export(OUT)
