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

# ---------- Form: Ellipsoide und Kapseln, per Voxel-Remesh zu einem Körper verschmolzen ----------
bm_ = bmesh.new()
from mathutils import Matrix
def ell(c, r, rx=0.0, u=20, v=12):
    m = Matrix.Translation(B(c)) @ Matrix.Rotation(-rx, 4, "X") @ Matrix.Diagonal((r[0], r[2], r[1], 1))
    bmesh.ops.create_uvsphere(bm_, u_segments=u, v_segments=v, radius=1.0, matrix=m)
def cap(ch, step=.006):
    for (a, ra), (b, rb) in zip(ch, ch[1:]):
        a, b = np.array(a, float), np.array(b, float); n = max(2, int(np.linalg.norm(b - a) / step))
        for t in np.linspace(0, 1, n): ell(a + (b - a) * t, (ra + (rb - ra) * t,) * 3, u=14, v=8)
ell((0, .236, .070), (.054, .076, .082)); ell((0, .242, 0), (.056, .068, .10)); ell((0, .236, -.07), (.050, .058, .08)); ell((0, .243, -.13), (.052, .062, .062))
cap([((0, .262, .100), .050), ((0, .300, .145), .043), ((0, .325, .168), .040)])
ell((0, .337, .180), (.049, .043, .049)); ell((0, .352, .176), (.036, .030, .036))
for x in (1, -1):
    ell((.025 * x, .317, .197), (.027, .025, .028)); ell((.0105 * x, .3065, .2275), (.0145, .0125, .0175)); ell((.036 * x, .225, .088), (.028, .058, .042)); ell((.041 * x, .197, -.125), (.029, .064, .056))
    cap([((.041 * x, .20, .092), .026), ((.043 * x, .125, .089), .0175), ((.043 * x, .045, .099), .0130)]); ell((.043 * x, .0155, .111), (.0170, .0145, .024))
    cap([((.045 * x, .185, -.118), .036), ((.050 * x, .130, -.076), .0245), ((.048 * x, .068, -.148), .0135), ((.048 * x, .022, -.137), .0122)]); ell((.048 * x, .0145, -.113), (.0165, .0135, .028))
    for k in range(4):
        dx = (k - 1.5) * .0080; dz = -.0018 * (k - 1.5) ** 2
        ell((.043 * x + dx, .0095, .131 + dz), (.0056, .0088, .0100), u=10, v=8); ell((.048 * x + dx, .0090, -.088 + dz), (.0054, .0084, .0100), u=10, v=8)
ell((0, .324, .216), (.0125, .014, .028), .35); ell((0, .2955, .2195), (.0125, .0095, .0145))
cap([((0, .262, -.165), .021), ((0, .25, -.24), .0165), ((0, .27, -.31), .0165), ((0, .31, -.37), .0170), ((0, .37, -.41), .0155), ((0, .425, -.420), .010)])
me = bpy.data.meshes.new("Katze"); bm_.to_mesh(me); bm_.free(); o = bpy.data.objects.new("Katze", me); SC.collection.objects.link(o)
rm = o.modifiers.new("rm", "REMESH"); rm.mode = "VOXEL"; rm.voxel_size = .0046; rm.use_smooth_shade = True
sm = o.modifiers.new("sm", "SMOOTH"); sm.factor = .5; sm.iterations = 5
dg = bpy.context.evaluated_depsgraph_get(); ev = o.evaluated_get(dg); m2 = ev.to_mesh(); m2.calc_loop_triangles()
Pv = np.array([Bi(v.co) for v in m2.vertices]); T = np.array([tuple(t.vertices) for t in m2.loop_triangles]); ev.to_mesh_clear()
def vnormals(P_, T_):
    N = np.zeros_like(P_); fn = np.cross(P_[T_[:, 1]] - P_[T_[:, 0]], P_[T_[:, 2]] - P_[T_[:, 0]])
    for k in range(3): np.add.at(N, T_[:, k], fn)
    return N / np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-9)
vol = (np.cross(Pv[T[:, 0]], Pv[T[:, 1]]) * Pv[T[:, 2]]).sum()
if vol < 0: T = T[:, ::-1]
print("Katze: %d Punkte, %d Dreiecke" % (len(Pv), len(T)))
parts = [(Pv, T, "Fell")]; uvs_ = {}
# Ohren: gewölbte Blätter, außen Fell, innen Haut
for x in (1, -1):
    G_ = []; nu, nv = 11, 10
    bL, bR, tip = np.array([.0145 * x, .374, .186]), np.array([.0440 * x, .352, .170]), np.array([.0405 * x, .4120, .172])
    fw = np.array([.30 * x, .15, 1.0]); fw /= np.linalg.norm(fw)
    for i in range(nv):
        v = i / (nv - 1)
        for j in range(nu):
            u = j / (nu - 1); a, b = bL + (tip - bL) * v, bR + (tip - bR) * v
            ed = np.sin(np.pi * v) * .0035; p = a + (b - a) * u + (np.array([-x, 0, 0]) * (1 - u) + np.array([x, 0, 0]) * u) * ed - fw * (.0125 * np.sin(np.pi * u) * (1 - v) ** .8)
            G_.append(p)
    G_ = np.array(G_); q = np.array([t for i in range(nv - 1) for j in range(nu - 1) for a in [i * nu + j] for t in ((a, a + 1, a + nu + 1), (a, a + nu + 1, a + nu))])
    if (vnormals(G_, q).mean(0) @ fw) < 0: q = q[:, ::-1]
    parts.append((G_, q, "Ohr")); parts.append((G_ - vnormals(G_, q) * .0022, q[:, ::-1], "Fell"))
def sphere(c, r, nu=24, nv=16):
    r = np.broadcast_to(r, (3,)); ps, tr = [], []
    for i in range(nv + 1):
        for j in range(nu + 1):
            th, ph = np.pi * i / nv, 2 * np.pi * j / nu; ps.append(np.array(c) + r * np.array([np.sin(th) * np.cos(ph), np.cos(th), np.sin(th) * np.sin(ph)]))
    for i in range(nv):
        for j in range(nu):
            a = i * (nu + 1) + j; tr += [[a, a + 1, a + nu + 1], [a + 1, a + nu + 2, a + nu + 1]]
    return np.array(ps), np.array(tr)
for x in (1, -1):
    c = np.array([.0232 * x, .3365, .2165]); sp, st = sphere(c, .0122); ax = np.array([.36 * x, .03, 1.0]); ax /= np.linalg.norm(ax); e1 = np.cross([0, 1, 0], ax); e1 /= np.linalg.norm(e1); e2 = np.cross(ax, e1)
    d = (sp - c) / .0122; uvs_[len(parts)] = np.stack([d @ e1, d @ e2], 1) * .5 + .5; parts.append((sp, st, "Augen"))
np_, nt_ = sphere((0, .3145, .2455), (.0058, .0040, .0050), 14, 10); np_[:, 0] *= 1 - .5 * np.clip((.3145 - np_[:, 1]) / .004, 0, 1); parts.append((np_, nt_, "Nase"))
# Schnurrhaare + Brauenhaare
rw = np.random.default_rng(4); wp, wt = [], []
def whisker(p, d, L, w):
    p = np.array(p, float); d = np.array(d, float); d /= np.linalg.norm(d); sd = np.cross(d, [0, 0, 1.0]); sd /= np.linalg.norm(sd); k0 = len(wp); n = 7
    for i in range(n):
        t = i / (n - 1); q = p + d * L * t + np.array([0, -.35, -.25]) * L * t * t
        for e in (sd, np.cross(d, sd)): wp.extend([q - e * w * (1 - .85 * t), q + e * w * (1 - .85 * t)])
    for i in range(n - 1):
        for e in (0, 2): a = k0 + i * 4 + e; wt.extend([[a, a + 1, a + 5], [a, a + 5, a + 4]])
for x in (1, -1):
    for r_ in range(3):
        for c_ in range(4): whisker((x * (.0125 + .0028 * c_), .3105 - .0042 * r_, .2385 - .0035 * c_), (x, .16 - .17 * r_ + rw.normal() * .04, .30 - .16 * c_), .052 + rw.random() * .016, .00036)
    for c_ in range(3): whisker((x * (.018 + .005 * c_), .3515, .222), (x * (.25 + .3 * c_), 1.0, .5), .026, .0003)
parts.append((np.array(wp), np.array(wt), "Schnurr"))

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
MAT["Ohr"] = G.material({"name": "Ohr", "doubleSided": True, "pbrMetallicRoughness": {"baseColorFactor": [0.30, 0.15, 0.13, 1], "metallicFactor": 0, "roughnessFactor": 0.7}})
MAT["Schnurr"] = G.material({"name": "Schnurr", "doubleSided": True, "pbrMetallicRoughness": {"baseColorFactor": [0.85, 0.83, 0.78, 1], "metallicFactor": 0, "roughnessFactor": 0.5}})
prims = []
for pi_, (P_, T_, mname) in enumerate(parts):
    W = weights(P_)
    if mname != "Fell" or P_ is not Pv:
        W[:] = 0; W[:, BI["head"]] = 1.0
    jo, we = top4(W)
    col = np.concatenate([(P_ - lo) / (hi - lo), np.ones((len(P_), 1))], 1)
    prims.append({"pos": P_, "nrm": vnormals(P_, T_), "uv": uvs_.get(pi_, np.zeros((len(P_), 2))), "col": col, "idx": T_, "joints": jo, "weights": we, "material": MAT[mname]})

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
