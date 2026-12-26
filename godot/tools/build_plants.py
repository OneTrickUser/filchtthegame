# Bäume, Tannen, Büsche, Hecke, Efeu, Gras → assets/env/pflanzen.glb. Blattkarten mit nach außen gewölbten Normalen.
# Vertexfarbe: R = Windstärke, G = Umgebungsschatten (innen dunkel), B = Zufall
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from benv import *
import random
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "env", "pflanzen.glb")

class Mesh:
    def __init__(s): s.v = []; s.f = []; s.uv = []; s.n = []; s.c = []; s.m = []
    def quad(s, P, UV, N, C, m):
        i = len(s.v); s.v += P; s.f.append((i, i + 1, i + 2, i + 3)); s.uv += UV; s.n += N; s.c += C; s.m.append(m)
    def tube(s, pts, rad, seg, m, vlen=1.0, wind=(0, 0)):
        i0 = len(s.v); L = 0
        for k, p in enumerate(pts):
            d = (pts[min(k + 1, len(pts) - 1)] - pts[max(k - 1, 0)]).normalized()
            a = d.orthogonal().normalized(); a = (Vector((1, 0, 0)) - d * d.x).normalized() if abs(d.x) < 0.95 else a
            b = d.cross(a)
            if k: L += (p - pts[k - 1]).length
            for j in range(seg + 1):
                t = 2 * math.pi * j / seg; n = a * math.cos(t) + b * math.sin(t)
                s.v.append(p + n * rad[k]); s.n.append(n); s.uv.append((j / seg, L * vlen)); w = wind[0] + (wind[1] - wind[0]) * k / max(1, len(pts) - 1); s.c.append((w, 1, 0.5, 1))
        for k in range(len(pts) - 1):
            for j in range(seg):
                q = i0 + k * (seg + 1) + j; s.f.append((q, q + 1, q + seg + 2, q + seg + 1)); s.m.append(m)
    def done(s, name, mats, loc=(0, 0, 0)):
        me = bpy.data.meshes.new(name); me.from_pydata([V(*p) for p in s.v], [], s.f); me.validate(clean_customdata=False)
        for mn in mats: me.materials.append(M(mn))
        uvl = me.uv_layers.new(name="UVMap"); col = me.color_attributes.new("Col", "BYTE_COLOR", "CORNER")
        for p, mi in zip(me.polygons, s.m):
            p.material_index = mi; p.use_smooth = True
            for li in p.loop_indices:
                vi = me.loops[li].vertex_index; uvl.data[li].uv = s.uv[vi]; col.data[li].color_srgb = s.c[vi]
        me.normals_split_custom_set_from_vertices([V(*n) for n in s.n])
        o = bpy.data.objects.new(name, me); link(o); o.location = V(*loc); return o

def card(m, base, d, up, size, w, center, ao, wind, mat, uv=(0, 0, 1, 1), bend=0.0, spread=1.0):
    # Karte: unten Mitte = base, wächst entlang d; Normalen zeigen von center nach außen
    side = d.cross(up)
    side = side.normalized() if side.length > 1e-3 else Vector((1, 0, 0))
    b = random.random()
    def nr(p):
        n = (p - center); n = n.normalized() if n.length > 1e-3 else Vector((0, 1, 0))
        return n
    P = [base - side * w / 2, base + side * w / 2, base + side * w / 2 + d * size, base - side * w / 2 + d * size]
    if bend: P[2] = P[2] + Vector((0, -bend, 0)); P[3] = P[3] + Vector((0, -bend, 0))
    u0, v0, u1, v1 = uv
    aos = [ao * 0.75, ao * 0.75, min(1, ao * 1.15), min(1, ao * 1.15)]
    m.quad(P, [(u0, v0), (u1, v0), (u1, v1), (u0, v1)], [nr(p) for p in P], [(wind * (0.5 if i < 2 else 1.0), aos[i], b, 1) for i in range(4)], mat)

def rnd_dir(rng=random):
    z = rng.uniform(-1, 1); a = rng.uniform(0, 2 * math.pi); r = math.sqrt(1 - z * z)
    return Vector((r * math.cos(a), z, r * math.sin(a)))

def tree(name, seed, H, trunk_h, R, r0, leaves):
    # H Kronenhöhe gesamt, R Kronenradius
    random.seed(seed); m = Mesh(); cc = Vector((0, trunk_h + (H - trunk_h) * 0.5, 0)); tips = []
    def branch(p, d, L, r, depth, wind):
        n = 5 + (2 if depth == 0 else 0); pts = [p]; rad = [r]; dd = d.copy()
        for k in range(1, n + 1):
            dd = (dd + rnd_dir() * (0.12 if depth == 0 else 0.22) + Vector((0, 0.06 * depth, 0))).normalized(); pts.append(pts[-1] + dd * L / n); rad.append(r * (1 - 0.5 * k / n))
        m.tube(pts, rad, 10 if depth == 0 else (6 if depth == 1 else 4), 0, 0.5, (wind, wind + 0.12 * (depth > 0)))
        if depth >= 2: tips.extend(pts[2:])
        if depth >= 3: return
        nc = (6, 5, 3)[depth]
        for k in range(nc):
            t = 0.55 + 0.45 * (k + 0.5) / nc if depth == 0 else 0.3 + 0.7 * (k + 0.5) / nc
            i = min(n - 1, int(t * n)); q = pts[i].lerp(pts[i + 1], t * n - i)
            out = rnd_dir(); a = k * 2.4 + random.uniform(-0.4, 0.4); out = Vector((math.cos(a), random.uniform(0.15, 0.75), math.sin(a)))
            nd = (out * 0.9 + dd * 0.45).normalized(); tgt = (H - trunk_h) * (0.42, 0.34, 0.26)[depth]
            branch(q, nd, tgt * random.uniform(0.8, 1.2) * (R / max(R, H - trunk_h)) * 1.35, rad[i] * 0.55, depth + 1, wind + 0.15)
    # Stammfuß
    base = [Vector((0, -0.15, 0)), Vector((0, 0.12, 0)), Vector((0, 0.45, 0))]
    m.tube(base, [r0 * 1.9, r0 * 1.35, r0 * 1.05], 10, 0, 0.5)
    branch(Vector((0, 0.4, 0)), Vector((0, 1, 0)), trunk_h + (H - trunk_h) * 0.35, r0 * 1.05, 0, 0.0)
    ys = [t.y for t in tips]; top = max(ys); lo = min(ys)
    # Kronen-Karten an den Zweigspitzen + zufällig in der Kronenhülle
    for i in range(leaves):
        q = random.choice(tips) + rnd_dir() * R * 0.12
        if i % 2:   # Krone rundum füllen
            e = rnd_dir(); e.y = max(e.y, -0.55); k = random.uniform(0.55, 1.0); q = cc + Vector((e.x * R * k, e.y * (H - trunk_h) * 0.52 * k, e.z * R * k))
        o = q - cc; d = (Vector((o.x, o.y * 0.8, o.z)).normalized() + rnd_dir() * 0.75).normalized()
        rel = min(1.0, math.sqrt((o.x / R) ** 2 + (o.z / R) ** 2 + (o.y / ((H - trunk_h) * 0.55)) ** 2)); s = R * random.uniform(0.42, 0.62)
        card(m, q - d * s * 0.3, d, rnd_dir(), s, s, cc - Vector((0, R * 0.3, 0)), 0.35 + 0.65 * rel, 0.35 + 0.4 * rel, 1)
    return m.done(name, ["Rinde", "Laub"])

def fir(name, seed, H, R, whorls):
    random.seed(seed); m = Mesh()
    pts = [Vector((math.sin(k * 0.7) * 0.02 * H * 0.1, H * k / 10 - 0.1, 0)) for k in range(11)]
    m.tube(pts, [H * 0.017 * (1 - 0.93 * k / 10) + 0.012 for k in range(11)], 9, 0, 0.5, (0, 0.25))
    for w in range(whorls):
        t = w / (whorls - 1); y = H * (0.1 + 0.87 * t ** 0.93); rr = R * (1 - t) ** 0.85 * random.uniform(0.86, 1.08) + 0.12; n = max(4, int(9 - 4 * t))
        for k in range(n):
            a = 2 * math.pi * (k + (w % 2) * 0.5) / n + random.uniform(-0.2, 0.2); ln = rr * random.uniform(0.82, 1.12)
            droop = -0.32 + 0.75 * t + random.uniform(-0.1, 0.1); d = Vector((math.cos(a), droop, math.sin(a))).normalized()
            for roll in (0.35, -0.35):
                up = Vector((0, 1, 0)) + Vector((-math.sin(a), 0, math.cos(a))) * roll
                card(m, Vector((0, y, 0)) + Vector((math.cos(a), 0, math.sin(a))) * 0.02, d, up, ln, ln * 0.7, Vector((0, y - rr * 0.9, 0)), 0.5 + 0.4 * t, 0.2 + 0.4 * t, 1, bend=ln * 0.1)
    return m.done(name, ["Rinde_Tanne", "Nadeln"])

def bush(name, seed, r, n, mat="Buchs", flat=1.0):
    random.seed(seed); m = Mesh(); c = Vector((0, r * flat, 0))
    core = []  # dunkler Kern gegen Durchblick
    for i in range(n):
        z = 1 - 2 * (i + 0.5) / n; a = i * 2.39996; q = math.sqrt(1 - z * z); o = Vector((q * math.cos(a), z * flat, q * math.sin(a)))
        d = (o + rnd_dir() * 0.7).normalized(); s = r * random.uniform(0.42, 0.6)
        card(m, c + o * r * 0.68 - d * s * 0.15, d, rnd_dir(), s, s, c, 0.55 + 0.45 * max(0, o.y * 0.5 + 0.5), 0.12, 0)
    for i in range(n // 3):
        z = 1 - 2 * (i + 0.5) / (n // 3); a = i * 2.39996; q = math.sqrt(1 - z * z); o = Vector((q * math.cos(a), z * flat, q * math.sin(a)))
        card(m, c + o * r * 0.55 - Vector((0, r * 0.35, 0)), (rnd_dir() * 0.5 + Vector((0, 1, 0))).normalized(), o, r * 0.7, r * 0.7, c, 0.3, 0.05, 0)
    return m.done(name, [mat])

def hedge(name, seed, L=1.0, W=0.5, H=0.55):
    # 1 m langes Stück (x), Kasten mit Blattkarten
    random.seed(seed); m = Mesh(); area = [("t", L * W), ("s", L * H), ("n", L * H)]
    for f, ar in area:
        for i in range(int(ar * 260)):
            u = random.uniform(-L / 2, L / 2)
            if f == "t": p = Vector((u, H, random.uniform(-W / 2, W / 2))); n = Vector((0, 1, 0))
            else:
                sg = 1 if f == "s" else -1; p = Vector((u, random.uniform(0.02, H), sg * W / 2)); n = Vector((0, 0.15, sg))
            d = (n + rnd_dir() * 0.9).normalized(); s = random.uniform(0.13, 0.2)
            card(m, p - n * 0.09, d, rnd_dir(), s, s, Vector((p.x, p.y, p.z)) - n * 0.6, 0.45 + 0.55 * p.y / H, 0.05, 0)
    # dunkler Kern
    for sg in (-1, 1):
        z = sg * (W / 2 - 0.07); P = [Vector((-L / 2, 0, z)), Vector((L / 2, 0, z)), Vector((L / 2, H - 0.06, z)), Vector((-L / 2, H - 0.06, z))]
        m.quad(P, [(0.5, 0.5)] * 4, [Vector((0, 0, sg))] * 4, [(0, 0.2, 0.5, 1)] * 4, 1)
    P = [Vector((-L / 2, H - 0.07, -W / 2 + 0.07)), Vector((L / 2, H - 0.07, -W / 2 + 0.07)), Vector((L / 2, H - 0.07, W / 2 - 0.07)), Vector((-L / 2, H - 0.07, W / 2 - 0.07))]
    m.quad(P, [(0.5, 0.5)] * 4, [Vector((0, 1, 0))] * 4, [(0, 0.3, 0.5, 1)] * 4, 1)
    return m.done(name, ["Buchs", "Kern"])

def ivy(name, seed, W, H, n):
    # wächst an einer Wand (Ebene z=0, Blick +z) von unten hoch
    random.seed(seed); m = Mesh(); strands = []
    for k in range(int(W * 5)):
        x = random.uniform(-W / 2, W / 2); p = [Vector((x, 0, 0.02))]; h = H * random.uniform(0.45, 1.0) * (1 - 0.5 * abs(x) / W); y = 0
        while y < h:
            y += 0.22; p.append(Vector((p[-1].x + random.uniform(-0.12, 0.12), y, 0.025)))
        m.tube(p, [0.016 * (1 - 0.7 * i / len(p)) for i in range(len(p))], 4, 0, 1.0); strands.append(p)
    for i in range(n):
        p = random.choice(random.choices(strands, weights=[len(s) for s in strands])[0]); a = random.gauss(0, 0.9)
        d = Vector((math.sin(a), math.cos(a) * 0.9, random.uniform(0.05, 0.4))).normalized(); s = random.uniform(0.45, 0.75)
        card(m, p + Vector((random.uniform(-0.1, 0.1), -0.15, random.uniform(0.02, 0.08))), d, Vector((0, 0, 1)), s, s, p + Vector((0, -0.4, -0.7)), random.uniform(0.6, 1), 0.08, 1)
    return m.done(name, ["Rinde", "Efeu"])

def tuft(name, seed, n, s):
    random.seed(seed); m = Mesh()
    for i in range(n):
        a = math.pi * i / n + random.uniform(-0.2, 0.2); up = Vector((math.cos(a), 0, math.sin(a)))
        card(m, Vector((random.uniform(-0.05, 0.05), -0.02, random.uniform(-0.05, 0.05))), Vector((random.uniform(-0.15, 0.15), 1, random.uniform(-0.15, 0.15))).normalized(), up, s, s * 1.2, Vector((0, -3, 0)), 0.8, 0.3, 0)
    return m.done(name, ["Gras"])

tree("Baum_A", 5, 7.0, 2.1, 2.7, 0.2, 640)
tree("Baum_B", 11, 5.2, 1.6, 2.1, 0.15, 480)
tree("Baum_C", 23, 11.0, 3.2, 4.6, 0.32, 1000)
fir("Tanne_A", 2, 17.0, 4.3, 26)
fir("Tanne_B", 9, 12.0, 3.2, 20)
fir("Tanne_C", 14, 22.0, 5.0, 30)
bush("Busch_A", 4, 0.78, 170)
bush("Busch_B", 8, 0.9, 160, "Laub", 0.75)
hedge("Hecke", 6)
ivy("Efeu_A", 3, 2.2, 6.5, 190); ivy("Efeu_B", 7, 1.6, 4.5, 110)
tuft("Gras", 1, 3, 0.4)
for o in SC.collection.objects: print(o.name, len(o.data.polygons))
export(OUT)
