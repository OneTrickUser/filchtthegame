# HD-Mrs.-Norris: Körper über Blender-Skin-Modifier (organische Form), eigenes Skelett, Gewichte nach Knochenabstand,
# Animationen prozedural (Gehen im Kreuzgang, Galopp, Schleichen, Sprung). Fell kommt in Godot als Schalen-Shader.
# COLOR_0 trägt die Ruhelage (für Tabby-Streifen, die beim Laufen nicht „schwimmen“).
import os, sys, math, json
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gltf
import bpy, bmesh
from mathutils import Vector

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "char", "norris.glb")
B = lambda p: Vector((p[0], -p[2], p[1]))
Bi = lambda v: np.array([v[0], v[2], -v[1]])
for o in list(bpy.data.objects):
    bpy.data.objects.remove(o, do_unlink=True)
SC = bpy.context.scene

# ---------- Skelett (Godot-Koordinaten, Katze schaut nach +Z) ----------
J = {
    "root": ((0, 0.25, -0.11), None), "spine": ((0, 0.255, -0.01), "root"), "chest": ((0, 0.25, 0.08), "spine"),
    "neck": ((0, 0.28, 0.13), "chest"), "head": ((0, 0.33, 0.17), "neck"),
    "tail1": ((0, 0.255, -0.17), "root"), "tail2": ((0, 0.25, -0.24), "tail1"), "tail3": ((0, 0.27, -0.31), "tail2"),
    "tail4": ((0, 0.31, -0.37), "tail3"), "tail5": ((0, 0.37, -0.41), "tail4"),
}
for s, x in (("L", 1), ("R", -1)):
    J["fl_up." + s] = ((0.045 * x, 0.22, 0.1), "chest")
    J["fl_lo." + s] = ((0.045 * x, 0.12, 0.095), "fl_up." + s)
    J["fl_paw." + s] = ((0.045 * x, 0.035, 0.11), "fl_lo." + s)
    J["hl_up." + s] = ((0.05 * x, 0.22, -0.13), "root")
    J["hl_lo." + s] = ((0.052 * x, 0.14, -0.07), "hl_up." + s)
    J["hl_hock." + s] = ((0.048 * x, 0.06, -0.15), "hl_lo." + s)
    J["hl_paw." + s] = ((0.048 * x, 0.02, -0.125), "hl_hock." + s)
order = list(J)
BI = {n: i for i, n in enumerate(order)}
HEAD = {n: np.array(J[n][0], float) for n in order}
PAR = {n: J[n][1] for n in order}

# ---------- Form: Skin-Modifier über einem Kantengerüst ----------
pts, rad, edges = [], [], []
def P(p, r):
    pts.append(p); rad.append(r); return len(pts) - 1
def chain(lst):
    for a, b in zip(lst, lst[1:]):
        edges.append((a, b))
    return lst
hip = P((0, 0.24, -0.12), (0.068, 0.072))
mid = P((0, 0.245, -0.02), (0.072, 0.078))
ch = P((0, 0.24, 0.07), (0.064, 0.075))
nk = P((0, 0.28, 0.13), (0.042, 0.046))
hd = P((0, 0.322, 0.178), (0.07, 0.062))
mz = P((0, 0.302, 0.232), (0.034, 0.027))
chain([hip, mid, ch, nk, hd, mz])
tl = [P((0, 0.255, -0.17), (0.018, 0.018)), P((0, 0.25, -0.24), (0.016, 0.016)), P((0, 0.27, -0.31), (0.015, 0.015)),
      P((0, 0.31, -0.37), (0.014, 0.014)), P((0, 0.37, -0.41), (0.013, 0.013)), P((0, 0.42, -0.42), (0.008, 0.008))]
edges.append((hip, tl[0])); chain(tl)
for x in (1, -1):
    s0 = P((0.042 * x, 0.22, 0.095), (0.03, 0.034))
    s1 = P((0.045 * x, 0.12, 0.095), (0.019, 0.021))
    s2 = P((0.045 * x, 0.035, 0.105), (0.014, 0.015))
    s3 = P((0.045 * x, 0.012, 0.125), (0.016, 0.012))
    edges.append((ch, s0)); chain([s0, s1, s2, s3])
    h0 = P((0.047 * x, 0.21, -0.125), (0.04, 0.05))
    h1 = P((0.052 * x, 0.14, -0.075), (0.024, 0.026))
    h2 = P((0.048 * x, 0.06, -0.15), (0.015, 0.015))
    h3 = P((0.048 * x, 0.012, -0.12), (0.015, 0.012))
    edges.append((hip, h0)); chain([h0, h1, h2, h3])
me = bpy.data.meshes.new("Katze")
me.from_pydata([tuple(B(p)) for p in pts], edges, [])
o = bpy.data.objects.new("Katze", me)
SC.collection.objects.link(o)
skm = o.modifiers.new("skin", "SKIN")
for i, sv in enumerate(me.skin_vertices[0].data):
    sv.radius = rad[i]
me.skin_vertices[0].data[hip].use_root = True
sub = o.modifiers.new("sub", "SUBSURF"); sub.levels = 2
sm = o.modifiers.new("sm", "SMOOTH"); sm.factor = 0.6; sm.iterations = 4
dg = bpy.context.evaluated_depsgraph_get()
ev = o.evaluated_get(dg)
m2 = ev.to_mesh()
m2.calc_loop_triangles()
Pv = np.array([Bi(v.co) for v in m2.vertices])
T = np.array([[t.vertices[0], t.vertices[2], t.vertices[1]] for t in m2.loop_triangles])
ev.to_mesh_clear()

def vnormals(P_, T_):
    N = np.zeros_like(P_)
    fn = np.cross(P_[T_[:, 1]] - P_[T_[:, 0]], P_[T_[:, 2]] - P_[T_[:, 0]])
    for k in range(3):
        np.add.at(N, T_[:, k], fn)
    return N / np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-9)
N = vnormals(Pv, T)
if (N * (Pv - Pv.mean(0))).sum() < 0:
    T = T[:, ::-1]; N = -N
print("Katze: %d Punkte, %d Dreiecke" % (len(Pv), len(T)))

# Ohren (Kegel, leicht nach außen), Nase
def cone(base, tip, r, seg=10):
    ax = tip - base; ax /= np.linalg.norm(ax)
    e1 = np.cross(ax, [0, 0, 1.0]); e1 /= np.linalg.norm(e1); e2 = np.cross(ax, e1)
    ps = [base + (np.cos(a) * e1 * 1.0 + np.sin(a) * e2 * 0.55) * r for a in np.linspace(0, 2 * np.pi, seg, endpoint=False)]
    ps.append(tip); ps.append(base)
    tris = []
    for i in range(seg):
        tris.append([i, (i + 1) % seg, seg]); tris.append([(i + 1) % seg, i, seg + 1])
    return np.array(ps), np.array(tris)
parts = [(Pv, T, "Fell")]
for x in (1, -1):
    cp, ct = cone(np.array([0.034 * x, 0.365, 0.168]), np.array([0.048 * x, 0.398, 0.163]), 0.016)
    parts.append((cp, ct, "Fell"))
# Augen (leuchtend), Nase
def sphere(c, r, nu=12, nv=8):
    ps, tr = [], []
    for i in range(nv + 1):
        th = np.pi * i / nv
        for j in range(nu):
            ph = 2 * np.pi * j / nu
            ps.append(c + r * np.array([np.sin(th) * np.cos(ph), np.cos(th), np.sin(th) * np.sin(ph)]))
    for i in range(nv):
        for j in range(nu):
            a = i * nu + j; b = i * nu + (j + 1) % nu; c2 = (i + 1) * nu + j; d = (i + 1) * nu + (j + 1) % nu
            tr += [[a, b, c2], [b, d, c2]]
    return np.array(ps), np.array(tr)
for x in (1, -1):
    sp, st = sphere(np.array([0.025 * x, 0.336, 0.232]), 0.0085)
    parts.append((sp, st, "Augen"))
np_, nt_ = sphere(np.array([0, 0.312, 0.262]), 0.006, 8, 6)
parts.append((np_, nt_, "Nase"))

# ---------- Gewichte nach Abstand zu Knochenstrecken ----------
def seg_dist(p, a, b):
    ab = b - a
    t = np.clip(((p - a) @ ab) / max(ab @ ab, 1e-9), 0, 1)
    return np.linalg.norm(p - (a + t[:, None] * ab), axis=1)
child = {}
for n in order:
    if PAR[n]:
        child.setdefault(PAR[n], []).append(n)
TAILP = {}
for n in order:
    c = child.get(n)
    if c:
        TAILP[n] = HEAD[c[0]] if n not in ("chest", "root") else HEAD[{"chest": "neck", "root": "spine"}[n]]
    else:
        TAILP[n] = HEAD[n] + (HEAD[n] - HEAD[PAR[n]]) * 0.6
def weights(P_):
    D = np.stack([seg_dist(P_, HEAD[n], TAILP[n]) for n in order], 1)
    # Beine nur auf ihrer Seite
    for n in order:
        if n.endswith(".L"):
            D[P_[:, 0] < -0.005, BI[n]] = 9
        if n.endswith(".R"):
            D[P_[:, 0] > 0.005, BI[n]] = 9
    W = 1.0 / (D + 0.004) ** 5
    idx = np.argsort(-W, 1)[:, :3]
    Wk = np.take_along_axis(W, idx, 1)
    out = np.zeros_like(W)
    np.put_along_axis(out, idx, Wk, 1)
    return out / out.sum(1, keepdims=True)

def top4(W):
    idx = np.argsort(-W, axis=1)[:, :4]
    w = np.take_along_axis(W, idx, 1)
    w /= w.sum(1, keepdims=True)
    return idx.astype(np.uint16), w.astype(np.float32)

lo = np.array([-0.12, -0.01, -0.5]); hi = np.array([0.12, 0.5, 0.3])
G = gltf.GLB()
MAT = {
    "Fell": G.material({"name": "Fell", "pbrMetallicRoughness": {"baseColorFactor": [0.42, 0.37, 0.32, 1], "metallicFactor": 0, "roughnessFactor": 0.9}}),
    "Augen": G.material({"name": "Augen", "pbrMetallicRoughness": {"baseColorFactor": [0.8, 0.7, 0.2, 1], "metallicFactor": 0, "roughnessFactor": 0.05},
                         "emissiveFactor": [0.55, 0.45, 0.1]}),
    "Nase": G.material({"name": "Nase", "pbrMetallicRoughness": {"baseColorFactor": [0.25, 0.14, 0.14, 1], "metallicFactor": 0, "roughnessFactor": 0.35}}),
}
prims = []
for P_, T_, mname in parts:
    W = weights(P_)
    if mname != "Fell" or P_ is not Pv:
        W[:] = 0; W[:, BI["head"]] = 1.0
    jo, we = top4(W)
    col = np.concatenate([(P_ - lo) / (hi - lo), np.ones((len(P_), 1))], 1)
    prims.append({"pos": P_, "nrm": vnormals(P_, T_), "uv": None, "col": col, "idx": T_, "joints": jo, "weights": we, "material": MAT[mname]})

jn = []
for n in order:
    t = HEAD[n] - (HEAD[PAR[n]] if PAR[n] else 0)
    jn.append(G.node({"name": n, "translation": t.tolist(), "children": []}))
for n in order:
    if PAR[n]:
        G.j["nodes"][jn[BI[PAR[n]]]]["children"].append(jn[BI[n]])
ibm = np.zeros((len(order), 4, 4))
for i, n in enumerate(order):
    m = np.eye(4); m[:3, 3] = -HEAD[n]; ibm[i] = m.T
mesh = G.mesh("Norris", prims)
sk = G.skin(jn, ibm, jn[BI["root"]])
G.node({"name": "Skeleton", "children": [jn[BI["root"]]]}, root=True)
G.node({"name": "NorrisMesh", "mesh": mesh, "skin": sk}, root=True)

# ---------- Animationen ----------
def q_axis(ax, a):
    ax = np.asarray(ax, float); ax /= np.linalg.norm(ax)
    return np.array([*(ax * np.sin(a / 2)), np.cos(a / 2)])
def q_mul(a, b):
    x1, y1, z1, w1 = a; x2, y2, z2, w2 = b
    return np.array([w1 * x2 + x1 * w2 + y1 * z2 - z1 * y2, w1 * y2 - x1 * z2 + y1 * w2 + z1 * x2,
                     w1 * z2 + x1 * y2 - y1 * x2 + z1 * w2, w1 * w2 - x1 * x2 - y1 * y2 - z1 * z2])
X, Y, Z = [1, 0, 0], [0, 1, 0], [0, 0, 1]

def make(name, dur, fn, fps=30):
    n = int(round(dur * fps)) + 1
    ts = np.linspace(0, dur, n)
    rot = {b: [] for b in order}
    tr = []
    for t in ts:
        ph = t / dur
        r, off = fn(ph)
        for b in order:
            rot[b].append(r.get(b, np.array([0, 0, 0, 1.0])))
        tr.append(HEAD["root"] + off)
    ch = [(jn[BI[b]], "rotation", np.array(rot[b])) for b in order]
    ch.append((jn[BI["root"]], "translation", np.array(tr)))
    G.animation(name, ts, ch)

def legs(ph, amp_f, amp_h, lift, offs, crouch=0.0):
    r = {}
    for leg, base in (("fl", "L"), ("fl", "R"), ("hl", "L"), ("hl", "R")):
        o = offs[leg + base]
        a = 2 * np.pi * (ph + o)
        sw = np.sin(a)
        up = max(0.0, np.cos(a))          # Pfote hoch, wenn Bein nach vorn schwingt
        if leg == "fl":
            r["fl_up." + base] = q_axis(X, -amp_f * sw + 0.25 * crouch)
            r["fl_lo." + base] = q_axis(X, -lift * up - 0.5 * crouch)
            r["fl_paw." + base] = q_axis(X, 0.6 * lift * up + 0.25 * crouch)
        else:
            r["hl_up." + base] = q_axis(X, -amp_h * sw - 0.35 * crouch)
            r["hl_lo." + base] = q_axis(X, lift * 0.8 * up + 0.5 * crouch)
            r["hl_hock." + base] = q_axis(X, -lift * up - 0.3 * crouch)
    return r

def tail(r, ph, amp, lift=0.0):
    for k in range(1, 6):
        r["tail%d" % k] = q_mul(q_axis(Y, amp * np.sin(2 * np.pi * ph - k * 0.6)), q_axis(X, -lift * 0.15))
    return r

WALK = {"flL": 0.25, "flR": 0.75, "hlL": 0.0, "hlR": 0.5}
def f_walk(ph):
    r = legs(ph, 0.42, 0.38, 0.7, WALK)
    tail(r, ph, 0.12, 0.6)
    r["head"] = q_axis(X, 0.05 * np.sin(4 * np.pi * ph))
    return r, np.array([0, 0.006 * np.cos(4 * np.pi * ph), 0])
def f_run(ph):
    G2 = {"flL": 0.5, "flR": 0.58, "hlL": 0.0, "hlR": 0.08}
    r = legs(ph, 0.75, 0.7, 1.0, G2)
    s = np.sin(2 * np.pi * ph)
    r["spine"] = q_axis(X, 0.18 * s); r["chest"] = q_axis(X, -0.12 * s)
    tail(r, ph, 0.05, 1.5)
    return r, np.array([0, 0.02 * np.cos(2 * np.pi * ph) + 0.01, 0])
def f_sneak(ph):
    r = legs(ph, 0.32, 0.3, 0.45, WALK, crouch=1.0)
    tail(r, ph, 0.06, -0.8)
    r["neck"] = q_axis(X, 0.35); r["head"] = q_axis(X, -0.3)
    return r, np.array([0, -0.06, 0])
def f_idle(ph):
    r = {}
    tail(r, ph, 0.25, 1.0)
    r["head"] = q_mul(q_axis(Y, 0.25 * np.sin(2 * np.pi * ph)), q_axis(X, 0.04 * np.sin(4 * np.pi * ph)))
    r["chest"] = q_axis(X, 0.01 * np.sin(4 * np.pi * ph))
    return r, np.array([0, 0.002 * np.sin(4 * np.pi * ph), 0])
def f_sneak_idle(ph):
    r, _ = f_sneak(0.0)
    r = {k: v for k, v in r.items() if not k.startswith("tail")}
    for k in ("fl_up", "fl_lo", "fl_paw", "hl_up", "hl_lo", "hl_hock"):
        for s in ("L", "R"):
            r.pop(k + "." + s, None)
    r.update(legs(0.0, 0, 0, 0, WALK, crouch=1.0))
    tail(r, ph, 0.15, -0.8)
    return r, np.array([0, -0.06, 0])
def f_air(ph):
    r = {}
    for s in ("L", "R"):
        r["fl_up." + s] = q_axis(X, -0.7); r["fl_lo." + s] = q_axis(X, -0.3)
        r["hl_up." + s] = q_axis(X, 0.6); r["hl_lo." + s] = q_axis(X, 0.3)
    r["spine"] = q_axis(X, -0.1)
    tail(r, ph, 0.05, 1.2)
    return r, np.zeros(3)
def f_land(ph):
    k = np.sin(np.pi * ph)
    r = legs(0.0, 0, 0, 0, WALK, crouch=k)
    return r, np.array([0, -0.05 * k, 0])
def f_climb(ph):
    a = np.sin(np.pi * ph)
    r = {}
    for s in ("L", "R"):
        r["fl_up." + s] = q_axis(X, -1.2 * a); r["hl_up." + s] = q_axis(X, 0.5 * a)
    r["spine"] = q_axis(X, -0.25 * a)
    return r, np.zeros(3)

make("idle", 3.0, f_idle)
make("walk", 0.55, f_walk)
make("run", 0.36, f_run)
make("sneak", 0.8, f_sneak)
make("sneak_idle", 3.0, f_sneak_idle)
make("jump_air", 0.6, f_air)
make("jump_land", 0.45, f_land)
make("climb", 0.46, f_climb)
G.save(OUT)
json.dump({"walk": 1.55, "run": 4.2, "sneak": 0.85}, open(os.path.join(os.path.dirname(OUT), "cat_anim.json"), "w"))
print("geschrieben", OUT)
