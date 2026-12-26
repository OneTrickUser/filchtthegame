# Tiere und Geheimgang-Teile → assets/env/tiere.glb (Einhorn, Thestral, Spinne, Ratte, Netz, Waldkraut, Statue der Hexe, Wandteppich, Falltür, loser Stein)
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from benv import *
from mathutils import noise
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "env", "tiere.glb")
random.seed(31); R = random.uniform
B = lambda x, y, z, w, h, d, m, b=0.012: box("b", (x, y, z), (w, h, d), m, b)
def koerper(ketten, mat, voxel=0.016, smooth=6, ratio=0.4, sx=1.0, rau=0.0):
    # Ketten aus (x, y, z, r[, breite]) → verschmolzene, geglättete Haut
    bm = bmesh.new()
    for K in ketten:
        for a, b in zip(K, K[1:] if len(K) > 1 else K):
            pa, pb = Vector(a[:3]), Vector(b[:3]); n = max(1, int((pb - pa).length / (min(a[3], b[3]) * 0.45)) + 1)
            for i in range(n + 1):
                t = i / n; p = pa.lerp(pb, t); r = a[3] + (b[3] - a[3]) * t; w = (a[4] if len(a) > 4 else 1.0) * (1 - t) + (b[4] if len(b) > 4 else 1.0) * t
                q = bmesh.new(); bmesh.ops.create_icosphere(q, subdivisions=2, radius=r); bmesh.ops.scale(q, vec=Vector((w, 1, 1)), verts=q.verts); bmesh.ops.translate(q, vec=V(*p), verts=q.verts); me = bpy.data.meshes.new("t"); q.to_mesh(me); q.free(); bm.from_mesh(me); bpy.data.meshes.remove(me)
    o = obj("ko", bm, mat); m = o.modifiers.new("r", "REMESH"); m.mode = "VOXEL"; m.voxel_size = voxel; s = o.modifiers.new("s", "SMOOTH"); s.iterations = smooth; s.factor = 0.5; d = o.modifiers.new("d", "DECIMATE"); d.ratio = ratio; bake(o)
    if rau:
        for v in o.data.vertices: v.co += v.normal * noise.noise(v.co * 14) * rau
    for p in o.data.polygons: p.use_smooth = True
    return o
def ei(x, y, z, r, m, s=(1, 1, 1), sub=3): bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=r); o = obj("ei", bm, m); o.scale = (s[0], s[2], s[1]); o.location = V(x, y, z); smooth_by_angle(o, 80); return o
def straehne(pts, w0, w1, mat, side):
    # flaches, gebogenes Haarband
    bm = bmesh.new(); n = len(pts); S = Vector(side).normalized(); L = []
    for i, p in enumerate(pts): t = i / (n - 1); w = (w0 + (w1 - w0) * t) / 2; p = Vector(p); L.append((bm.verts.new(V(*(p - S * w))), bm.verts.new(V(*(p + S * w)))))
    for a, b in zip(L, L[1:]): bm.faces.new((a[0], b[0], b[1], a[1]))
    o = obj("hs", bm, mat); smooth_by_angle(o, 80); return o
def pferd(duenn, haut, voxel):
    q = duenn; T = [[(0, 1.14, -0.66, 0.27 * q, 0.95), (0, 1.17, -0.35, 0.27 * q, 0.95), (0, 1.10, 0.05, 0.30 * q, 0.92), (0, 1.13, 0.42, 0.29 * q, 0.86)], [(0, 1.20, 0.46, 0.25 * q, 0.7), (0, 1.42, 0.68, 0.185 * q, 0.62), (0, 1.64, 0.84, 0.145 * (q + 1) / 2, 0.62), (0, 1.82, 0.93, 0.115, 0.72)],
        [(0, 1.84, 0.96, 0.115, 0.78), (0, 1.77, 1.10, 0.098, 0.78), (0, 1.67, 1.26, 0.066, 0.82), (0, 1.60, 1.37, 0.058, 0.9)], [(0, 1.74, 1.02, 0.09, 0.7), (0, 1.62, 1.22, 0.045, 0.8)]]
    for s in (-1, 1):
        dz = 0.10 * s
        T += [[(s * 0.15, 1.04, 0.42, 0.16 * q, 0.8), (s * 0.15, 0.80, 0.44 + dz * 0.5, 0.092 * q), (s * 0.145, 0.52, 0.42 + dz, 0.058), (s * 0.145, 0.44, 0.42 + dz, 0.054), (s * 0.145, 0.18, 0.40 + dz * 0.8, 0.034), (s * 0.145, 0.10, 0.43 + dz * 0.8, 0.044)],
              [(s * 0.14, 1.12, -0.62, 0.22 * q, 0.8), (s * 0.16, 0.90, -0.60 - dz * 0.4, 0.14 * q, 0.8), (s * 0.16, 0.68, -0.68 - dz, 0.075), (s * 0.155, 0.54, -0.80 - dz, 0.056), (s * 0.155, 0.20, -0.74 - dz, 0.036), (s * 0.155, 0.11, -0.70 - dz, 0.046)]]
        for z, h in ((0.42 + dz * 0.8, 0.02), (-0.69 - dz, 0.02)): lathe("hu", (s * (0.145 if z > 0 else 0.155), 0, z), [(0.066, 0), (0.05, 0.09), (0.03, 0.10), (0, 0.10)], "Horn_Dunkel", 16)
    k = koerper(T, haut, voxel, 7, 0.35)
    for s in (-1, 1):
        o = lathe("oh", (0, 0, 0), [(0.02, 0), (0.034, 0.05), (0.024, 0.11), (0, 0.16)], haut, 10); o.scale = (0.75, 0.5, 1); rot(o, x=-0.25, z=-s * 0.3); o.location = V(s * 0.055, 1.90, 0.93)
        ei(s * 0.066, 1.79, 1.10, 0.021, "Auge_Schwarz" if q > 0.9 else "Auge_Milch", (0.7, 1, 1.15), 2); ei(s * 0.032, 1.605, 1.425, 0.010, "Horn_Dunkel", (0.6, 1, 0.7), 2)
    return k
# ================= Einhorn =================
pferd(1.0, "Fell_Einhorn", 0.016)
N = 46; pts = []
for i in range(N * 6 + 1):
    t = i / (N * 6); a = i * math.pi / 8; r = 0.027 * (1 - t) + 0.002; pts.append((math.cos(a) * r * 0.55, 0.62 * t, math.sin(a) * r * 0.55))
hn = [tube("ho", pts, [0.017 * (1 - i / len(pts)) + 0.0015 for i in range(len(pts))], "Horn_Perlmutt", 6), lathe("hk", (0, 0, 0), [(0.03, -0.03), (0.026, 0), (0.001, 0.62)], "Horn_Perlmutt", 12)]
for o in hn: rot(o, x=0.72); o.location = V(0, 1.90, 1.06)
for i in range(130):       # Mähne fällt nach rechts und links
    t = R(0, 1); y = 1.93 - 0.55 * t; z = 0.95 - 0.42 * t ** 1.1 - 0.075; s = 1 if R(0, 1) < 0.72 else -1; L = R(0.24, 0.42); P = [(0, y, z)]
    for k in range(1, 6): u = k / 5; P.append((s * (0.03 + 0.10 * math.sin(u * 1.7) + R(-0.008, 0.008)), y + 0.035 * math.sin(u * 3) - L * u ** 1.3, z - 0.05 * u + 0.03 * math.sin(u * 5 + i)))
    straehne(P, 0.034, 0.006, "Maehne_Silber", (0.1, 0.3, 1))
for i in range(26): P = [(R(-0.02, 0.02), 1.93, 1.0), (R(-0.04, 0.04), 1.95, 1.07), (R(-0.06, 0.06), 1.88, 1.14), (R(-0.07, 0.07), 1.78, 1.17)]; straehne(P, 0.022, 0.004, "Maehne_Silber", (1, 0, 0))
for i in range(90):       # Schweif
    a = R(-0.05, 0.05); b = R(-1, 1); L = R(0.75, 1.0); P = [(a * 0.4, 1.30 + R(-0.03, 0.02), -0.90), (a, 1.33, -1.0 - R(0, 0.03)), (a + b * 0.04, 1.33 - L * 0.35, -1.12 - R(0, 0.05)), (a + b * 0.08, 1.33 - L * 0.7, -1.13 - 0.06 * R(0, 1)), (a + b * 0.06, 1.33 - L, -1.04 - 0.08 * R(-1, 1))]; straehne(P, 0.03, 0.006, "Maehne_Silber", (1, 0, R(-0.6, 0.6)))
prop("Einhorn")
# ================= Thestral: ausgemergelt, Lederhaut, Fledermausflügel =================
pferd(0.66, "Haut_Thestral", 0.015)
for k in range(9):       # Rippen + Wirbel
    z = -0.30 + k * 0.085; r = 0.205 - 0.004 * (k - 4) ** 2 * 0.6
    for s in (-1, 1): tube("ri", [(s * math.sin(a) * r * 0.93, 1.13 + math.cos(a) * r, z + 0.05 * math.sin(a)) for a in [0.25 + 2.1 * i / 9 for i in range(10)]], [0.008 + 0.009 * math.sin(math.pi * i / 9) for i in range(10)], "Haut_Thestral", 6)
for k in range(20): z = -0.8 + k * 0.066; ei(0, (1.33 if z < 0.45 else 1.33 + (z - 0.45) * 0.9) - 0.03 * math.cos(z * 3), z if z < 0.45 else 0.45 + (z - 0.45) * 0.7, 0.024, "Haut_Thestral", (0.8, 1.1, 1.0), 1)
for s in (-1, 1): ei(s * 0.10, 1.31, -0.62, 0.05, "Haut_Thestral", (1, 1.1, 1.3), 2); ei(s * 0.11, 1.27, 0.36, 0.055, "Haut_Thestral", (0.8, 1.4, 1), 2)
for s in (-1, 1):       # Flügel halb angelegt
    S0 = Vector((s * 0.13, 1.30, 0.28)); E = Vector((s * 0.62, 1.72, 0.02)); H = Vector((s * 0.98, 1.62, 0.42)); F = [Vector((s * 1.95, 1.72, -0.35)), Vector((s * 1.72, 1.02, -0.95)), Vector((s * 1.18, 0.72, -1.15)), Vector((s * 0.62, 0.78, -1.08))]
    tube("fl", [S0, S0.lerp(E, 0.5) + Vector((0, 0.05, 0)), E], [0.045, 0.034, 0.03], "Haut_Thestral", 8); tube("fl", [E, E.lerp(H, 0.5) + Vector((0, 0.03, 0)), H], [0.03, 0.024, 0.022], "Haut_Thestral", 8); o = lathe("kr", (0, 0, 0), [(0.014, 0), (0.008, 0.05), (0, 0.1)], "Horn_Dunkel", 6); rot(o, x=0.7); o.location = V(*H)
    B_ = [[H.lerp(f, t) + Vector((0, 0.14 * math.sin(math.pi * t), 0)) for t in [i / 8 for i in range(9)]] for f in F]
    for b in B_: tube("fi", b, [0.017 * (1 - i / 10) + 0.002 for i in range(9)], "Haut_Thestral", 6)
    W0 = Vector((s * 0.12, 1.14, -0.42)); wand = [S0.lerp(W0, i / 8) for i in range(9)]; el = [E.lerp(wand[8], i / 8) + Vector((0, 0.02, 0)) for i in range(9)]
    rows = B_ + [wand]; bm = bmesh.new()
    for A, C in zip(rows, rows[1:]):
        g = []
        for i in range(9): g.append([bm.verts.new(V(*(A[i].lerp(C[i], j / 6) - Vector((0, 0.07 * math.sin(math.pi * j / 6) * (i / 8), 0)) + (H.lerp(E, 0.5) - A[i].lerp(C[i], j / 6)) * 0.13 * math.sin(math.pi * j / 6) * (i / 8) ** 2))) for j in range(7)])
        for i in range(8):
            for j in range(6): bm.faces.new((g[i][j], g[i + 1][j], g[i + 1][j + 1], g[i][j + 1]))
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.002); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); o = obj("me", bm, "Flughaut"); smooth_by_angle(o, 80)
for i in range(46): t = R(0, 1); y = 1.93 - 0.5 * t; z = 0.93 - 0.42 * t; L = R(0.12, 0.22); s = R(-1, 1); straehne([(0, y, z - 0.07), (s * 0.04, y - L * 0.2, z - 0.10), (s * 0.07, y - L, z - 0.10)], 0.016, 0.003, "Maehne_Schwarz", (0.2, 0.2, 1))
for i in range(40): b = R(-1, 1); L = R(0.7, 0.95); straehne([(0, 1.27, -0.83), (b * 0.02, 1.27, -0.93), (b * 0.06, 1.27 - L * 0.5, -1.02), (b * 0.08, 1.27 - L, -0.98)], 0.02, 0.004, "Maehne_Schwarz", (1, 0, R(-0.5, 0.5)))
prop("Thestral")
# ================= Riesenspinne: Körper (Hüfthöhe 1,0) und ein Bein (Hüfte im Ursprung, streckt sich nach +x) =================
def borsten(o, n, L, mat):
    vs = [(v.co.copy(), v.normal.copy()) for v in o.data.vertices]; bm = bmesh.new()
    for p, nn in random.sample(vs, min(n, len(vs))):
        d = (nn + Vector((R(-0.4, 0.4), R(0, 0.7), R(-0.2, 0.5)))).normalized(); t = d.orthogonal().normalized() * 0.0055; l = L * R(0.5, 1.3); u = d.cross(t.normalized()) * 0.0055; a = [bm.verts.new(p + q) for q in (t, -0.5 * t + u, -0.5 * t - u)]; c = bm.verts.new(p + d * l); [bm.faces.new((a[i], a[(i + 1) % 3], c)) for i in range(3)]
    obj("bo", bm, mat)
h = koerper([[(0, 1.05, 0.32, 0.36, 1.15), (0, 1.08, 0.72, 0.30, 1.1), (0, 1.02, 1.0, 0.22, 1.1)], [(0, 1.0, 0.18, 0.12), (0, 1.12, -0.1, 0.14)]], "Chitin", 0.03, 4, 0.5, rau=0.012); borsten(h, 900, 0.09, "Borste")
a = koerper([[(0, 1.18, -0.36, 0.38), (0, 1.32, -0.85, 0.62, 1.06), (0, 1.22, -1.35, 0.44), (0, 1.08, -1.68, 0.14)]], "Spinnenleib", 0.04, 5, 0.5, rau=0.02); borsten(a, 2200, 0.13, "Borste")
for x, y, z, r in ((0.09, 1.23, 1.10, 0.062), (0.22, 1.21, 1.02, 0.042), (0.11, 1.34, 1.00, 0.04), (0.24, 1.31, 0.88, 0.034)): [ei(s * x, y, z, r, "Auge_Spinne") for s in (-1, 1)]
for s in (-1, 1):
    koerper([[(s * 0.10, 1.0, 1.10, 0.085), (s * 0.11, 0.84, 1.24, 0.075), (s * 0.10, 0.74, 1.27, 0.055)]], "Chitin", 0.02, 3, 0.6); tube("gi", [(s * 0.10, 0.74, 1.27), (s * 0.09, 0.62, 1.25), (s * 0.05, 0.50, 1.14)], [0.036, 0.024, 0.003], "Horn_Dunkel", 8); tube("ta", [(s * 0.22, 0.98, 1.02), (s * 0.34, 1.10, 1.28), (s * 0.30, 0.86, 1.55), (s * 0.24, 0.62, 1.60)], [0.05, 0.042, 0.034, 0.02], "Chitin", 8)
prop("Spinne_Leib")
b = koerper([[(0, 0, 0, 0.095), (0.22, 0.10, 0, 0.085), (0.95, 0.74, 0, 0.066), (1.12, 0.76, 0, 0.07), (1.62, 0.12, 0, 0.05), (1.74, -0.02, 0, 0.045), (2.02, -0.72, 0, 0.026), (2.08, -0.98, 0, 0.014)]], "Chitin", 0.02, 3, 0.45, rau=0.006); borsten(b, 700, 0.075, "Borste"); prop("Spinne_Bein")
# ================= Spinnennetz 2,4 m (Ebene z = 0) =================
bm = bmesh.new()
def faden(p, q, w=0.005):
    d = (Vector(q) - Vector(p)).normalized(); n = Vector((-d.y, d.x, 0)) * w; c = [bm.verts.new(V(*(Vector(p) + n))), bm.verts.new(V(*(Vector(q) + n))), bm.verts.new(V(*(Vector(q) - n))), bm.verts.new(V(*(Vector(p) - n)))]; bm.faces.new(c)
sp = [(2 * math.pi * k / 15 + R(-0.08, 0.08), R(1.0, 1.35)) for k in range(15)]
for a, L in sp: faden((0, 0, 0), (math.cos(a) * L, math.sin(a) * L, 0), 0.0045)
for r in range(1, 17):
    f = (r / 16) ** 0.9
    for k in range(15):
        (a, L), (c, M) = sp[k], sp[(k + 1) % 15]
        if R(0, 1) < 0.07: continue
        p = Vector((math.cos(a) * L * f * 0.93, math.sin(a) * L * f * 0.93, 0)); q = Vector((math.cos(c) * M * f * 0.93, math.sin(c) * M * f * 0.93, 0)); m = (p + q) / 2 * 0.94 - Vector((0, 0.01, 0)); faden(p, m, 0.0028); faden(m, q, 0.0028)
obj("ne", bm, "Spinnfaden"); prop("Spinnennetz")
# ================= Ratte (Schnauze +z, 0,2 m) =================
koerper([[(0, 0.05, -0.09, 0.042), (0, 0.06, -0.03, 0.05), (0, 0.055, 0.05, 0.038), (0, 0.055, 0.10, 0.028), (0, 0.045, 0.14, 0.013)]] + [[(s * 0.035, 0.04, z, 0.018), (s * 0.04, 0.012, z + 0.012, 0.009)] for s in (-1, 1) for z in (-0.08, 0.055)], "Rattenfell", 0.007, 3, 0.5)
for s in (-1, 1): ei(s * 0.022, 0.085, 0.085, 0.016, "Haut_Rosa", (1, 1, 0.35), 2); ei(s * 0.016, 0.062, 0.118, 0.0045, "Auge_Schwarz", (1, 1, 1), 1)
tube("sc", [(0, 0.045, -0.125), (0.01, 0.03, -0.2), (-0.012, 0.012, -0.28), (0.015, 0.008, -0.36)], [0.009, 0.007, 0.005, 0.002], "Haut_Rosa", 6); ei(0, 0.046, 0.152, 0.005, "Haut_Rosa", (1, 1, 1), 1); prop("Ratte")
# ================= Waldkraut (0,4 m, leuchtende Blüten) =================
for k in range(9):
    a = k * 2.4; L = R(0.18, 0.3); bm = bmesh.new(); W_ = []
    for i in range(7): t = i / 6; w = 0.045 * math.sin(math.pi * min(1, t * 0.95 + 0.05)); r = L * t; y = 0.16 * math.sin(t * 2.2); c, s = math.cos(a), math.sin(a); W_.append([bm.verts.new(V(c * r - s * w * q, y - abs(q) * 0.012 * -1, s * r + c * w * q)) for q in (-1, 0, 1)])
    for i in range(6): [bm.faces.new((W_[i][j], W_[i + 1][j], W_[i + 1][j + 1], W_[i][j + 1])) for j in (0, 1)]
    o = obj("bl", bm, "Krautblatt"); smooth_by_angle(o, 80)
for k in range(4): a = k * 1.7 + 0.4; x, z = math.cos(a) * 0.09, math.sin(a) * 0.09; H_ = R(0.28, 0.42); tube("sg", [(0, 0, 0), (x * 0.5, H_ * 0.6, z * 0.5), (x, H_, z), (x * 1.3, H_ - 0.03, z * 1.3)], 0.005, "Krautblatt", 5); lathe("bt", (x * 1.35, H_ - 0.085, z * 1.35), [(0.034, 0), (0.028, 0.02), (0.022, 0.045), (0.006, 0.06), (0, 0.062)], "Krautbluete", 10)
prop("Waldkraut")
# ================= Statue: bucklige Hexe auf Sockel (Vorderseite +z, Sockel 0,9 × 0,7 × 0,7, Mitte z 0,3) =================
B(0, 0.06, 0.3, 0.98, 0.12, 0.78, "Stein_Trim", 0.02); B(0, 0.36, 0.3, 0.84, 0.5, 0.64, "Stein_Dunkel", 0.02); B(0, 0.655, 0.3, 0.96, 0.09, 0.76, "Stein_Trim", 0.02); B(0, 0.36, 0.63, 0.5, 0.2, 0.02, "Messing", 0.006)
T = [[(0, 0.86, 0.28, 0.27), (0, 1.1, 0.28, 0.23), (0, 1.38, 0.27, 0.20, 1.05), (0, 1.62, 0.26, 0.19, 1.15)], [(0.02, 1.62, 0.12, 0.17), (0.02, 1.76, 0.14, 0.13)], [(0, 1.74, 0.36, 0.07), (0, 1.84, 0.45, 0.10), (0, 1.79, 0.50, 0.075)], [(0, 1.84, 0.54, 0.024), (0, 1.80, 0.61, 0.018), (0, 1.765, 0.61, 0.012)], [(0, 1.745, 0.54, 0.024)],
     [(0.2, 1.62, 0.26, 0.085), (0.31, 1.38, 0.34, 0.07), (0.30, 1.30, 0.52, 0.055), (0.30, 1.32, 0.58, 0.04)], [(-0.2, 1.62, 0.26, 0.085), (-0.29, 1.38, 0.36, 0.07), (-0.14, 1.30, 0.50, 0.055), (-0.08, 1.31, 0.52, 0.04)]]
for k in range(14): a = 2 * math.pi * k / 14; T.append([(math.cos(a) * 0.29, 0.74, 0.28 + math.sin(a) * 0.23, 0.045), (math.cos(a) * 0.23, 1.05, 0.28 + math.sin(a) * 0.19, 0.035), (math.cos(a) * 0.18, 1.35, 0.27 + math.sin(a) * 0.15, 0.02)])
koerper(T, "Skulptur", 0.014, 4, 0.35, rau=0.003); tube("st", [(0.30, 0.72, 0.60), (0.31, 1.1, 0.6), (0.29, 1.42, 0.59), (0.31, 1.52, 0.56), (0.28, 1.58, 0.53)], [0.022, 0.02, 0.022, 0.026, 0.018], "Skulptur", 9)
o = lathe("hu", (0, 0, 0), [(0.0, -0.02), (0.29, -0.02), (0.30, 0.0), (0.15, 0.035), (0.13, 0.05), (0.11, 0.18), (0.07, 0.33), (0.03, 0.46), (0, 0.5)], "Skulptur", 26); rot(o, x=-0.12, z=0.05); o.location = V(0, 1.90, 0.42)
for v in o.data.vertices: v.co.x += 0.5 * max(0, v.co.z - 0.2) ** 1.6; v.co.z += 0.02 * math.sin(math.atan2(v.co.y, v.co.x) * 3) * (v.co.xy.length > 0.2)
prop("Statue_Hexe")
B(0, 0.06, 0.3, 0.98, 0.12, 0.78, "Stein_Trim", 0.02); B(0, 0.36, 0.3, 0.84, 0.5, 0.64, "Stein_Dunkel", 0.02); B(0, 0.655, 0.3, 0.96, 0.09, 0.76, "Stein_Trim", 0.02); B(0, 0.36, 0.63, 0.5, 0.2, 0.02, "Messing", 0.006); prop("Statue_Sockel")
# ================= Wandteppich 1,4 × 2,3 (hängt am Ursprung nach unten), Falltür, loser Stein =================
bm = bmesh.new(); uvl = bm.loops.layers.uv.new("UVMap"); G = [[bm.verts.new(V(-0.7 + 1.4 * i / 28, -2.3 * j / 20, 0.02 + 0.016 * math.sin(i * 0.95) * (0.35 + 0.65 * j / 20) + 0.01 * math.sin(i * 0.4 + 1))) for j in range(21)] for i in range(29)]
for i in range(28):
    for j in range(20):
        f = bm.faces.new((G[i][j], G[i][j + 1], G[i + 1][j + 1], G[i + 1][j]))
        for l, (a, b) in zip(f.loops, ((i, j), (i, j + 1), (i + 1, j + 1), (i + 1, j))): l[uvl].uv = (a / 28, 1 - b / 20)
o = obj("wt", bm, "Wandteppich"); smooth_by_angle(o, 80)
for k in range(35): x = -0.69 + k * 1.38 / 34; tube("fr", [(x, -2.29, 0.02), (x + R(-0.006, 0.006), -2.38, 0.022)], [0.008, 0.012], "Buchgold", 5)
o = cylx("sg", (0, 0.03, 0.02), 0.028, 1.62, "Holz_Dunkel", "x", 12); [lathe("kn", (s * 0.83, 0.0, 0.02), [(0, 0), (0.035, 0.015), (0.04, 0.03), (0.035, 0.045), (0, 0.06)], "Messing", 12) for s in (-1, 1)]; [B(-0.56 + k * 0.28, 0.0, 0.02, 0.06, 0.1, 0.066, "Wandteppich_Rot", 0.01) for k in range(5)]; prop("Wandteppich")
[B(-0.4 + k * 0.2, 0.0, 0.45, 0.192, 0.045, 0.95, "Holz_Tisch", 0.008) for k in range(5)]; [B(0, 0.028, z, 0.92, 0.014, 0.08, "Eisen", 0.005) for z in (0.12, 0.78)]; tube("ri", [(math.cos(a) * 0.065, 0.045, 0.62 + math.sin(a) * 0.065) for a in [i * math.pi / 7 for i in range(14)]], 0.011, "Eisen", 7, True); B(0, 0.035, 0.555, 0.06, 0.03, 0.04, "Eisen", 0.008); [B(s * 0.34, 0.03, 0.02, 0.09, 0.03, 0.09, "Eisen", 0.008) for s in (-1, 1)]; prop("Falltuer")
o = B(0, 0.55, 0.03, 0.70, 0.40, 0.14, "Stein_Dunkel", 0.03); [B(x, y, 0.102, w, h, 0.012, "Russ", 0) for x, y, w, h in ((0, 0.55, 0.018, 0.12), (0.03, 0.58, 0.05, 0.014), (-0.03, 0.53, 0.05, 0.014))]; prop("Loser_Stein")
export(OUT)
