# HD-Filch: MakeHuman-Körper (CC0) + neu modellierte Kleidung (Mantel mit Stoffsimulation in Blender, Gürtel mit
# Schlüsseln, Schal, Kragen, Hose, Stiefel), Haarkarten, Haut mit Poren/Falten, Animationen aus Motion-Capture
# (Bandai Namco Research Motiondataset 2, CC BY-NC 4.0). Läuft mit dem bpy-Python: /home/user/ext/bvenv/bin/python
import io, os, sys, math, json
import numpy as np
from PIL import Image, ImageFilter
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import mh, gltf, textures

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "..", "assets", "char", "filch.glb")
SCALE = 0.1
RNG = np.random.default_rng(5)
import hashlib, pickle
CACHE = os.path.join(HERE, ".cache"); os.makedirs(CACHE, exist_ok=True)
def cached(name, key, fn):
    """Teure Schritte (Stoffsimulation, Hauttextur) nur bei geänderten Eingaben neu rechnen."""
    h = hashlib.sha1(pickle.dumps(key)).hexdigest()[:16]; f = os.path.join(CACHE, f"{name}_{h}.pkl")
    if os.path.exists(f): return pickle.load(open(f, "rb"))
    r = fn(); pickle.dump(r, open(f, "wb")); return r

# ================= Körper =================
V0, VT, F = mh.load_obj()
V = V0.copy()
mh.macro(V, age=0.84, muscle=0.3, weight=0.25)
FACE = {
    "nose/nose-hump-incr": 0.7, "nose/nose-scale-vert-incr": 0.4, "nose/nose-scale-depth-incr": 0.3, "nose/nose-point-down": 0.3,
    "nose/nose-point-width-decr": 0.15, "nose/nose-nostrils-width-decr": 0.15,
    "cheek/l-cheek-volume-decr": 0.55, "cheek/r-cheek-volume-decr": 0.55, "cheek/l-cheek-bones-incr": 0.35, "cheek/r-cheek-bones-incr": 0.35,
    "eyes/l-eye-bag-incr": 0.7, "eyes/r-eye-bag-incr": 0.7, "eyes/l-eye-eyefold-down": 0.3, "eyes/r-eye-eyefold-down": 0.3,
    "eyes/l-eye-push1-in": 0.2, "eyes/r-eye-push1-in": 0.2,
    "mouth/mouth-lowerlip-volume-decr": 0.35, "mouth/mouth-upperlip-volume-decr": 0.45, "mouth/mouth-angles-down": 0.5,
    "mouth/mouth-laugh-lines-in": 0.5,
    "head/head-age-incr": 1.0, "head/head-fat-decr": 0.4, "head/head-oval": 0.35,
    "ears/l-ear-scale-incr": 0.3, "ears/r-ear-scale-incr": 0.3, "ears/l-ear-lobe-incr": 0.5, "ears/r-ear-lobe-incr": 0.5,
    "chin/chin-prominent-incr": 0.25, "chin/chin-width-decr": 0.2, "neck/neck-scale-horiz-decr": 0.3,
    "forehead/forehead-temple-decr": 0.3,
}
for k, w in FACE.items():
    mh.apply(V, k, w)
bones, order = mh.skeleton(V)
BI = {n: i for i, n in enumerate(order)}
Wfull = mh.weights(order, len(V))
floor = V[[i for g, vs, ts in F if g == "body" for i in vs]][:, 1].min()
to_m = lambda P: (P - np.array([0, floor, 0])) * SCALE

def tri_faces(faces):
    out = []
    for vs, ts in faces:
        if len(vs) == 4:
            out += [([vs[0], vs[1], vs[2]], [ts[0], ts[1], ts[2]]), ([vs[0], vs[2], vs[3]], [ts[0], ts[2], ts[3]])]
        else:
            out.append((vs, ts))
    return out

def vnormals(P, tris):
    N = np.zeros_like(P)
    t = np.asarray(tris)
    fn = np.cross(P[t[:, 1]] - P[t[:, 0]], P[t[:, 2]] - P[t[:, 0]])
    for k in range(3):
        np.add.at(N, t[:, k], fn)
    return N / np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-9)

def top4(W):
    idx = np.argsort(-W, axis=1)[:, :4]
    w = np.take_along_axis(W, idx, 1)
    s = w.sum(1, keepdims=True)
    w = np.where(s > 0, w / np.maximum(s, 1e-9), np.array([1, 0, 0, 0]))
    idx = np.where(s > 0, idx, BI["spine03"])
    return idx.astype(np.uint16), w.astype(np.float32)

def tangents(P, N, UV, T):
    t = np.asarray(T)
    p0, p1, p2 = P[t[:, 0]], P[t[:, 1]], P[t[:, 2]]
    u0, u1, u2 = UV[t[:, 0]], UV[t[:, 1]], UV[t[:, 2]]
    e1, e2 = p1 - p0, p2 - p0
    d1, d2 = u1 - u0, u2 - u0
    r = d1[:, 0] * d2[:, 1] - d2[:, 0] * d1[:, 1]
    r = np.where(np.abs(r) < 1e-12, 1e-12, r)
    sdir = (e1 * d2[:, 1:2] - e2 * d1[:, 1:2]) / r[:, None]
    tdir = (e2 * d1[:, 0:1] - e1 * d2[:, 0:1]) / r[:, None]
    TA = np.zeros_like(P); BA = np.zeros_like(P)
    for k in range(3):
        np.add.at(TA, t[:, k], sdir); np.add.at(BA, t[:, k], tdir)
    TA = TA - N * (N * TA).sum(1, keepdims=True)
    bad = np.linalg.norm(TA, axis=1) < 1e-9
    TA[bad] = np.cross(N[bad], [0, 1, 0.01])
    TA /= np.maximum(np.linalg.norm(TA, axis=1, keepdims=True), 1e-9)
    w = np.where((np.cross(N, TA) * BA).sum(1) < 0, -1.0, 1.0)
    return np.concatenate([TA, w[:, None]], 1)

def split_uv(UVsrc, faces):
    key, verts, tris = {}, [], []
    for vs, ts in tri_faces(faces):
        tri = []
        for v, t in zip(vs, ts):
            k = (v, t)
            if k not in key:
                key[k] = len(verts); verts.append(k)
            tri.append(key[k])
        tris.append(tri)
    vi = np.array([v for v, t in verts]); ti = np.array([t for v, t in verts])
    uv = UVsrc[ti].copy(); uv[:, 1] = 1.0 - uv[:, 1]
    return vi, uv, np.array(tris)

def png(img):
    b = io.BytesIO(); img.save(b, "PNG"); return b.getvalue()

def jpg(img, q=90):
    b = io.BytesIO(); img.convert("RGB").save(b, "JPEG", quality=q); return b.getvalue()

HEAD = {n: to_m(bones[n]["head"]) for n in order}
TAIL = {n: to_m(bones[n]["tail"]) for n in order}
PAR = {n: bones[n]["parent"] for n in order}
def desc(root):
    out = {root}
    for n in order:
        if PAR[n] in out:
            out.add(n)
    return out
HEADSET = desc("neck01"); HANDS = desc("wrist.L") | desc("wrist.R"); FEET = desc("foot.L") | desc("foot.R")

body_faces = [(vs, ts) for g, vs, ts in F if g == "body"]
Pm = to_m(V)
body_tris_v = np.array([t for t, _ in tri_faces(body_faces)])
Nb = vnormals(Pm, body_tris_v)
DOM = np.array(order)[np.argmax(Wfull, axis=1)]
used = np.zeros(len(Pm), bool); used[body_tris_v.ravel()] = True

# Landmarken
eyeL, eyeR = HEAD["eye.L"], HEAD["eye.R"]
eye_y, eye_z = eyeL[1], eyeL[2]
head_c = HEAD["head"] + np.array([0, 0.09, 0.01])
is_head = np.isin(DOM, list(HEADSET)) & used
top = Pm[is_head][:, 1].max()
neck_y = HEAD["neck01"][1]
ear_x = abs(eyeL[0]) + 0.045
y_cut = (HEAD["upperleg01.L"][1] + HEAD["pelvis.L"][1]) * 0.5 + 0.02     # Taille
knee_y = HEAD["lowerleg01.L"][1]
y_hem = knee_y - 0.2
ankle_y = HEAD["foot.L"][1]
print("Höhe %.3f  Taille %.3f  Knie %.3f  Saum %.3f" % (Pm[used][:, 1].max(), y_cut, knee_y, y_hem))

def scalp_w(c):
    # Haarkranz: Seiten + Hinterkopf, oben licht
    on = c[:, 1] > eye_y - 0.03
    behind = c[:, 2] < eye_z - 0.035 - np.clip((c[:, 1] - eye_y) * 0.3, 0, 1)
    sides = (np.abs(c[:, 0]) > ear_x - 0.012) & (c[:, 1] > eye_y - 0.02)
    crown = (c[:, 1] > top - 0.04) & (c[:, 2] > head_c[2] - 0.07)
    not_ear = ~((np.abs(c[:, 0]) > ear_x + 0.003) & (c[:, 1] < eye_y + 0.025) & (np.abs(c[:, 2] - (eye_z - 0.085)) < 0.035))
    return on & (behind | sides) & ~crown & not_ear & (c[:, 1] > eye_y - 0.065)

def hair_tint(p):
    return np.mean([scalp_w(p + o) for o in np.random.default_rng(1).normal(size=(14, 3)) * .007], 0) * .5

# ================= Blender: Mantelschoß mit Stoffsimulation, Umgebungsverdeckung =================
import bpy, bmesh
from mathutils import Vector
from mathutils.bvhtree import BVHTree
from mathutils.kdtree import KDTree
for o in list(bpy.data.objects):
    bpy.data.objects.remove(o, do_unlink=True)
SC = bpy.context.scene
B = lambda p: Vector((p[0], -p[2], p[1]))          # Y-oben -> Blender Z-oben
Bi = lambda v: np.array([v[0], v[2], -v[1]])

def mk_obj(name, P, tris):
    me = bpy.data.meshes.new(name)
    me.from_pydata([tuple(B(p)) for p in P], [], [tuple(int(i) for i in t) for t in tris])
    o = bpy.data.objects.new(name, me)
    SC.collection.objects.link(o)
    return o

# Kollisionskörper: Rumpf + Beine, minimal aufgepolstert (Hosenstoff)
legs_sel = used & ~np.isin(DOM, list(HEADSET | HANDS)) & (Pm[:, 1] < y_cut + 0.25)
col_tris = body_tris_v[legs_sel[body_tris_v].all(1)]
Pcol = Pm + Nb * np.where(Pm[:, 1] < knee_y + .05, .034, .014)[:, None]
body_o = mk_obj("Koerper", Pcol, col_tris)
body_o.modifiers.new("col", "COLLISION")
body_o.collision.thickness_outer = 0.006
body_o.collision.cloth_friction = 6.0

# Schoß: Ringe um beide Beine, vorne geschlitzt
S = 120
ang = np.linspace(0, 2 * np.pi, S, endpoint=False)
dirs = np.stack([np.sin(ang), np.cos(ang)], 1)
legs = used & ~np.isin(DOM, list(FEET | HANDS | HEADSET))
NR = 40
ys = np.linspace(y_cut + 0.03, y_hem, NR)
band0 = legs & (np.abs(Pm[:, 1] - ys[0]) < 0.03)
center0 = Pm[band0][:, [0, 2]].mean(0)
rel0 = Pm[band0][:, [0, 2]] - center0
sup0 = (rel0 @ dirs.T).max(0)
for _ in range(4):
    sup0 = np.maximum(sup0, (np.roll(sup0, 1) + np.roll(sup0, -1)) * 0.5)
SLIT = int(NR * 0.68)          # ab dieser Reihe offen
verts, vid = [], {}
for r, y in enumerate(ys):
    t = r / (NR - 1)
    rad = sup0 + 0.02 + 0.085 * t ** 1.2 + 0.016 * t * np.sin(ang * 9 + 0.7 * np.sin(ang * 2))
    for s in range(S):
        vid[(r, s)] = len(verts)
        verts.append([center0[0] + dirs[s, 0] * rad[s], y, center0[1] + dirs[s, 1] * rad[s]])
    if r >= SLIT:
        vid[(r, S)] = len(verts)
        verts.append([center0[0] + dirs[0, 0] * rad[0] - 0.005, y, center0[1] + dirs[0, 1] * rad[0]])
        verts[vid[(r, 0)]][0] += 0.005
quads = []
for r in range(NR - 1):
    for s in range(S):
        a, b = vid[(r, s)], vid[(r + 1, s)]
        if s < S - 1:
            c, d = vid[(r + 1, s + 1)], vid[(r, s + 1)]
        else:
            c = vid[(r + 1, S)] if r + 1 >= SLIT else vid[(r + 1, 0)]
            d = vid[(r, S)] if r >= SLIT else vid[(r, 0)]
        quads.append((a, b, c, d))
verts = np.array(verts)
def sim_skirt():
    me = bpy.data.meshes.new("Schoss")
    me.from_pydata([tuple(B(p)) for p in verts], [], quads)
    sk = bpy.data.objects.new("Schoss", me)
    SC.collection.objects.link(sk)
    vg = sk.vertex_groups.new(name="pin")
    pin_ids = [vid[(r, s)] for r in range(2) for s in range(S)]
    vg.add(pin_ids, 1.0, "REPLACE")
    cm = sk.modifiers.new("cloth", "CLOTH")
    st = cm.settings
    st.quality = 10
    st.mass = 0.5
    st.tension_stiffness = 25; st.compression_stiffness = 25; st.shear_stiffness = 10; st.bending_stiffness = 1.2
    st.air_damping = 2.0
    st.shrink_min = -0.03
    st.vertex_group_mass = "pin"
    st.pin_stiffness = 1.0
    cs = cm.collision_settings
    cs.distance_min = 0.006
    cs.use_self_collision = True
    cs.self_distance_min = 0.004
    cs.collision_quality = 4
    SC.frame_start = 1; SC.frame_end = 60
    cm.point_cache.frame_end = 60
    for f in range(1, 61):
        SC.frame_set(f)
    dg = bpy.context.evaluated_depsgraph_get()
    ev = sk.evaluated_get(dg).to_mesh()
    skirt_P = np.array([Bi(v.co) for v in ev.vertices])
    sk.evaluated_get(dg).to_mesh_clear()
    return skirt_P
skirt_P = cached('schoss', (verts, quads, Pcol, S, NR, 'v2'), sim_skirt)
print("Stoffsimulation fertig, Saum-Verschiebung %.3f m" % np.abs(skirt_P - verts).max())
skirt_tris = []
for a, b, c, d in quads:
    skirt_tris += [[a, b, c], [a, c, d]]
skirt_tris = np.array(skirt_tris)
skirt_rows = np.zeros(len(verts)); skirt_cols = np.zeros(len(verts))
for (r, s), i in vid.items():
    skirt_rows[i] = r; skirt_cols[i] = s

# ================= Geometrie-Hilfen =================
def laplace(P, tris, it, lam=0.5, fixed=None):
    n = len(P)
    nb = [set() for _ in range(n)]
    for a, b, c in tris:
        nb[a] |= {b, c}; nb[b] |= {a, c}; nb[c] |= {a, b}
    nb = [np.array(list(s), int) for s in nb]
    for _ in range(it):
        Q = P.copy()
        for i in range(n):
            if len(nb[i]) and (fixed is None or not fixed[i]):
                Q[i] = P[i] + lam * (P[nb[i]].mean(0) - P[i])
        P = Q
    return P

def boundary_edges(tris):
    cnt = {}
    for t in tris:
        for k in range(3):
            a, b = int(t[k]), int(t[(k + 1) % 3])
            key = (min(a, b), max(a, b))
            cnt[key] = cnt.get(key, [0, a, b]); cnt[key][0] += 1
    return [(v[1], v[2]) for v in cnt.values() if v[0] == 1]

def solidify(P, tris, uv, thick, W=None, extra=None):
    # Innenschale + Ränder; liefert pos, nrm, uv, tris (+ gleiche Zusatzfelder)
    N = vnormals(P, tris)
    n = len(P)
    inner = P - N * thick
    pos = np.concatenate([P, inner])
    nrm = np.concatenate([N, -N])
    uvs = np.concatenate([uv, uv])
    T = np.concatenate([tris, tris[:, ::-1] + n])
    rim = []
    be = boundary_edges(tris)
    rp, rn, ru, rt = [], [], [], []
    base = len(pos)
    for a, b in be:
        q = [P[a], P[b], inner[b], inner[a]]
        e = P[b] - P[a]
        nn = np.cross(e, N[a]); nn /= max(np.linalg.norm(nn), 1e-9)
        k = base + len(rp)
        rp += q; rn += [nn] * 4; ru += [uv[a], uv[b], uv[b] + [0, 0.02], uv[a] + [0, 0.02]]
        rt += [[k, k + 1, k + 2], [k, k + 2, k + 3]]
        rim += [a, b, b, a]
    if rp:
        pos = np.concatenate([pos, rp]); nrm = np.concatenate([nrm, rn]); uvs = np.concatenate([uvs, ru]); T = np.concatenate([T, rt])
    src = np.concatenate([np.arange(n), np.arange(n), np.array(rim, int)]) if rim else np.concatenate([np.arange(n), np.arange(n)])
    return pos, nrm, uvs, T, src

# Gewichte aus dem nächsten Körperpunkt
kd = KDTree(int(used.sum()))
uidx = np.where(used & ~np.isin(DOM, list(HANDS)) | (used & np.isin(DOM, ["wrist.L", "wrist.R"])))[0]
kd = KDTree(len(uidx))
for k, i in enumerate(uidx):
    kd.insert(B(Pm[i]), k)
kd.balance()
def weights_near(P, k=6):
    W = np.zeros((len(P), len(order)), np.float32)
    for j, p in enumerate(P):
        res = kd.find_n(B(p), k)
        ws = 0.0
        for co, idx, d in res:
            w = 1.0 / (d + 0.004) ** 2
            W[j] += Wfull[uidx[idx]] * w
            ws += w
        W[j] /= ws
    return W

PRIMS = []      # Einträge: dict(pos,nrm,uv,idx,W,material,ao=True)

# ================= Haut =================
vi, uv, tris = split_uv(VT, body_faces)
import inspect
skin_tex = cached('haut', (Pm, uv, inspect.getsource(textures.skin), hair_tint(Pm)), lambda: textures.skin(Pm[vi], Nb[vi], uv, tris.tolist(), HEAD, 2048, hair=hair_tint))
# unter Kleidung verborgene Flächen weglassen
vis = np.isin(DOM, list(HEADSET | HANDS))
vis &= ~(np.isin(DOM, list(HEADSET)) & (Pm[:, 1] < neck_y - 0.05))
cov = ~vis
keep = ~cov[vi][tris].all(1)
PRIMS.append(dict(pos=Pm[vi], nrm=Nb[vi], uv=uv, idx=tris[keep], W=Wfull[vi], material="Haut", tan=True))

# Augen
Pe, PT, PF, ri, rw = mh.fit_proxy(mh.MH + "/eyes/high-poly/high-poly.mhclo", V)
Pe = to_m(Pe)
ef = [(vs, ts) for g, vs, ts in PF]
evi, euv, etris = split_uv(PT, ef)
Ne = vnormals(Pe, [t for t, _ in tri_faces(ef)])
We = np.zeros((len(Pe), len(order)), np.float32)
We[Pe[:, 0] > 0, BI["eye.L"]] = 1.0; We[Pe[:, 0] <= 0, BI["eye.R"]] = 1.0
PRIMS.append(dict(pos=Pe[evi], nrm=Ne[evi], uv=euv, idx=etris, W=We[evi], material="Auge", ao=False))

# ================= Hilfen für Kleidung =================
def smooth_weld(P, T, it=0):
    """Normalen über doppelte Punkte (UV-Naht) hinweg mitteln."""
    N = np.zeros_like(P); fn = np.cross(P[T[:, 1]] - P[T[:, 0]], P[T[:, 2]] - P[T[:, 0]])
    for k in range(3): np.add.at(N, T[:, k], fn)
    key = np.unique(np.round(P, 6), axis=0, return_inverse=True)[1].reshape(-1)
    S_ = np.zeros((key.max() + 1, 3)); np.add.at(S_, key, N); N = S_[key]
    return N / np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-12)

def loft(rings, W, material, uvd=1 / 0.35, closed=True, cap0=False, cap1=False, wear=None, flip=False, ao=True):
    """rings (R,S,3) -> Fläche mit UV in Metern*uvd; W (R,B) oder (R*S,B)"""
    rings = np.asarray(rings, float); R, S_, _ = rings.shape
    if closed: rings = np.concatenate([rings, rings[:, :1]], 1)
    C = rings.shape[1]
    du = np.linalg.norm(np.diff(rings, axis=1), axis=2).mean(0); u = np.concatenate([[0], np.cumsum(du)])
    dv = np.linalg.norm(np.diff(rings, axis=0), axis=2).mean(1); v = np.concatenate([[0], np.cumsum(dv)])
    uv = np.stack([np.tile(u, R), np.repeat(v, C)], 1) * uvd
    i, j = np.meshgrid(np.arange(R - 1), np.arange(C - 1), indexing="ij"); a = (i * C + j).ravel()
    T = np.concatenate([np.stack([a, a + 1, a + C + 1], 1), np.stack([a, a + C + 1, a + C], 1)])
    P = rings.reshape(-1, 3)
    if flip: T = T[:, ::-1]
    W = np.asarray(W)
    if len(W) == R: Wf = np.repeat(W, C, 0)
    else:
        Wf = W.reshape(R, S_, -1); Wf = np.concatenate([Wf, Wf[:, :1]], 1).reshape(R * C, -1) if closed else W
    wr = np.zeros(R * C) if wear is None else np.repeat(np.broadcast_to(wear, (R,)), C)
    for flag, row in ((cap0, 0), (cap1, R - 1)):
        if flag:
            k = len(P); idx = np.arange(C) + row * C
            P = np.vstack([P, rings[row].mean(0)[None]]); uv = np.vstack([uv, uv[idx].mean(0)[None]]); Wf = np.vstack([Wf, Wf[idx[:1]]]); wr = np.append(wr, wr[idx[0]])
            t = np.stack([np.full(C - 1, k), idx[1:], idx[:-1]], 1)
            if row: t = t[:, ::-1]
            T = np.concatenate([T, t[:, ::-1] if flip else t])
    PRIMS.append(dict(pos=P, nrm=smooth_weld(P, T), uv=uv, idx=T, W=Wf, material=material, tan=True, wear=wr, ao=ao))

def sweep(path, a, b, up, W, material, seg=14, uvd=1 / 0.35, twist=None, sq=1.0, caps=True, wear=0.0):
    """Band/Wulst mit elliptischem Querschnitt (a = quer, b = dick) entlang path; up = Flächennormale je Punkt"""
    path = np.asarray(path, float); n = len(path); a = np.broadcast_to(a, (n,)); b = np.broadcast_to(b, (n,))
    t = np.gradient(path, axis=0); t /= np.linalg.norm(t, axis=1, keepdims=True)
    up = np.broadcast_to(np.asarray(up, float), (n, 3)); up = up - t * (up * t).sum(1, keepdims=True); up = up / np.linalg.norm(up, axis=1, keepdims=True)
    sd = np.cross(t, up); g = np.linspace(0, 2 * np.pi, seg, endpoint=False)
    cx = np.sign(np.cos(g)) * np.abs(np.cos(g)) ** sq; cy = np.sign(np.sin(g)) * np.abs(np.sin(g)) ** sq
    rings = path[:, None] + sd[:, None] * (a[:, None] * cx)[..., None] + up[:, None] * (b[:, None] * cy)[..., None]
    loft(rings, W, material, uvd, cap0=caps, cap1=caps, wear=wear)

def Wbone(**k):
    w = np.zeros(len(order), np.float32)
    for n, v in k.items(): w[BI[n.replace("_L", ".L").replace("_R", ".R")]] = v
    return w

def run_cloth(o, frames, *a, cols=None, **k):
    P = np.array([v.co[:] for v in o.data.vertices])
    return cached(o.name, (P, frames, a, k, cols), lambda: _run_cloth(o, frames, *a, **k))

def _run_cloth(o, frames, pin=None, slack=0.0, mass=0.4, bend=0.8, tens=20, dist=0.005, selfc=True, damp=2.0, q=8, grav=1.0):
    cm = o.modifiers.new("cloth", "CLOTH"); st = cm.settings
    st.quality = q; st.mass = mass; st.tension_stiffness = tens; st.compression_stiffness = tens; st.shear_stiffness = tens * 0.4
    st.bending_stiffness = bend; st.air_damping = damp; st.shrink_min = -slack; st.effector_weights.gravity = grav
    if pin is not None:
        vg = o.vertex_groups.new(name="pin")
        for i, w in enumerate(pin):
            if w > 0: vg.add([i], float(w), "REPLACE")
        st.vertex_group_mass = "pin"; st.pin_stiffness = 1.0
    cs = cm.collision_settings; cs.distance_min = dist; cs.use_self_collision = selfc; cs.self_distance_min = 0.003; cs.collision_quality = 3
    SC.frame_start = 1; SC.frame_end = frames; cm.point_cache.frame_end = frames
    for f in range(1, frames + 1): SC.frame_set(f)
    dg = bpy.context.evaluated_depsgraph_get(); e = o.evaluated_get(dg); me = e.to_mesh()
    P = np.array([Bi(v.co) for v in me.vertices]); e.to_mesh_clear()
    return P

def collider(name, P, T, outer=0.004):
    o = mk_obj(name, P, T); o.modifiers.new("col", "COLLISION"); o.collision.thickness_outer = outer; o.collision.cloth_friction = 8.0
    return o

def surf_bvh(P, T): return BVHTree.FromPolygons([tuple(p) for p in P], [tuple(int(i) for i in t) for t in T], epsilon=0.0)

def patch(bvh_, W_src, P_src, c, u, v, w, h, off, material, nu=10, nv=10, thick=0.004, corner=0.0, vshape=0.0, wear_edge=True):
    """aufgesetztes Stoffstück (Tasche, Klappe, Flicken): Raster auf die Oberfläche projiziert, Rand rund abgesenkt"""
    c, u, v = (np.asarray(q, float) for q in (c, u, v)); n = np.cross(u, v); n /= np.linalg.norm(n)
    G_ = np.zeros((nv + 2, nu + 2, 3)); We = np.zeros((nv + 2, nu + 2))
    for i in range(nv + 2):
        for j in range(nu + 2):
            a = np.clip((j - 0.5) / (nu - 1) if 0 < j < nu + 1 else (0 if j == 0 else 1), 0, 1) if nu > 1 else .5
            b = np.clip((i - 0.5) / (nv - 1) if 0 < i < nv + 1 else (0 if i == 0 else 1), 0, 1)
            x = (a - .5) * w; y = (b - .5) * h
            y -= vshape * (1 - abs(a - .5) * 2) * (1 - b)          # Klappenspitze unten
            if corner: x *= 1 - corner * max(0, .25 - b) * abs(a - .5) * 2
            q = c + u * x + v * y
            loc, nn, idx, d = bvh_.ray_cast(Vector(q + n * .12), Vector(-n), .3)
            p = np.array(loc) if loc is not None else q
            nn = np.array(nn) if loc is not None else n
            if nn @ n < 0: nn = -nn
            edge = i in (0, nv + 1) or j in (0, nu + 1)
            G_[i, j] = p + nn * (-0.002 if edge else off + thick); We[i, j] = 0.8 if (i in (1, nv) or j in (1, nu)) and wear_edge else 0.0
    P = G_.reshape(-1, 3); kd_ = KDTree(len(P_src))
    for k, p in enumerate(P_src): kd_.insert(tuple(p), k)
    kd_.balance(); W = np.stack([W_src[kd_.find(tuple(p))[1]] for p in P])
    k0 = len(PRIMS); loft(G_, W, material, closed=False)
    PRIMS[k0]["wear"] = We.reshape(-1)
    nn = PRIMS[k0]["nrm"]
    if (nn.sum(0) @ n) < 0: PRIMS[k0]["idx"] = PRIMS[k0]["idx"][:, ::-1]; PRIMS[k0]["nrm"] = -nn
    return G_

def knob(c, n, r, material, W, h=0.5, rim=True):
    """gewölbter Knopf mit Rand"""
    n = n / np.linalg.norm(n); e = np.cross(n, [0, 1.0, 0.01]); e /= np.linalg.norm(e); f = np.cross(n, e); g = np.linspace(0, 2 * np.pi, 16, endpoint=False)
    prof = [(1.0, -.25), (1.05, .1), (.98, .3), (.84, .32), (.78, .2), (.55, .32 + h * .3), (.25, .36 + h * .4), (.02, .38 + h * .42)]
    rings = np.array([[c + (e * math.cos(a) + f * math.sin(a)) * r * k + n * r * z for a in g] for k, z in prof])
    k0 = len(PRIMS); loft(rings, np.repeat(W[None], len(prof), 0), material, wear=np.array([0, .8, .9, .5, 0, .2, .6, .7]))
    if (PRIMS[k0]["nrm"][-17:] @ n).mean() < 0: PRIMS[k0]["idx"] = PRIMS[k0]["idx"][:, ::-1]; PRIMS[k0]["nrm"] *= -1

def vnoise(p, seed=0): return textures.fbm(np.asarray(p) + seed * 7.3, 3)

# ================= Mantel oben (Stoffsimulation mit Stoffzugabe -> echte Falten) =================
is_foot = np.isin(DOM, list(FEET))
lowerarm = np.isin(DOM, ["lowerarm01.L", "lowerarm01.R", "lowerarm02.L", "lowerarm02.R"])
ARMS = desc("upperarm01.L") | desc("upperarm01.R")
is_arm = np.isin(DOM, list(ARMS))
up_sel = cov & used & ~is_foot & (Pm[:, 1] > y_cut - 0.03)
for side in ("L", "R"):
    a = HEAD["lowerarm02." + side]; b = HEAD["wrist." + side]; ax = (b - a) / np.linalg.norm(b - a)
    up_sel &= ~(((Pm - b) @ ax > -0.012) & np.isin(DOM, list(desc("lowerarm01." + side))))
uf = [(vs, ts) for vs, ts in body_faces if all(up_sel[v] for v in vs)]
uniq = np.array(sorted({v for vs, _ in uf for v in vs})); remap = {v: k for k, v in enumerate(uniq)}
off = np.full(len(Pm), 0.024); off[is_arm] = 0.021; off[lowerarm] = 0.026
belly = (Pm[:, 1] < HEAD["spine03"][1]) & ~is_arm; off[belly] = 0.026
Tu = np.array([[remap[i] for i in t] for t, _ in tri_faces(uf)])
Pu = laplace(Pm[uniq] + Nb[uniq] * off[uniq][:, None], Tu, 14, 0.5)
d = ((Pu - Pm[uniq]) * Nb[uniq]).sum(1); Pu += Nb[uniq] * np.maximum(0, off[uniq] * 0.75 - d)[:, None]
me = bpy.data.meshes.new("Oberteil"); me.from_pydata([tuple(B(p)) for p in Pu], [], [tuple(remap[v] for v in vs) for vs, _ in uf])
uvl = me.uv_layers.new(name="UV"); li = 0
for vs, ts in uf:
    for t in ts: uvl.data[li].uv = tuple(VT[t]); li += 1
top_o = bpy.data.objects.new("Oberteil", me); SC.collection.objects.link(top_o)
ss = top_o.modifiers.new("s", "SUBSURF"); ss.levels = ss.render_levels = 1
dg = bpy.context.evaluated_depsgraph_get(); me2 = bpy.data.meshes.new_from_object(top_o.evaluated_get(dg)); top_o.modifiers.clear(); top_o.data = me2
P0 = np.array([Bi(v.co) for v in me2.vertices]); Tq = [tuple(p.vertices) for p in me2.polygons]
ed = {}
for f in Tq:
    for k in range(len(f)):
        e = (min(f[k], f[k - 1]), max(f[k], f[k - 1])); ed[e] = ed.get(e, 0) + 1
rim = np.zeros(len(P0), bool)
for e, c in ed.items():
    if c == 1: rim[list(e)] = True
col_o = collider("KollKoerper", Pm + Nb * 0.006, body_tris_v[(used & ~np.isin(DOM, list(HANDS | FEET)))[body_tris_v].all(1)])
body_o.modifiers.clear()
print("Oberteil", len(P0)); PS = run_cloth(top_o, 34, pin=rim * 1.0, slack=0.11, bend=0.35, tens=14, dist=0.006, grav=0.7, selfc=False, cols=Pm)
top_o.modifiers.clear()
print("  Verschiebung", np.abs(PS - P0).max())
uvq = np.array([l.uv[:] for l in me2.uv_layers[0].data])
key, vl, tl, li = {}, [], [], 0
for f in Tq:
    ids = []
    for v in f:
        k = (v, round(uvq[li][0], 5), round(uvq[li][1], 5)); li += 1
        if k not in key: key[k] = len(vl); vl.append((v, uvq[li - 1]))
        ids.append(key[k])
    for k in range(1, len(ids) - 1): tl.append((ids[0], ids[k], ids[k + 1]))
Tw = np.array([[f[0], f[k], f[k + 1]] for f in Tq for k in range(1, len(f) - 1)])
PS = laplace(PS, Tw, 1, 0.35)
# Bund: Oberteil auf Rockweite ausstellen, damit der Gürtel rundum anliegt
arm_i = [BI[n] for n in ARMS]; Wcoat = weights_near(P0); tb = skirt_P[skirt_rows <= 3]; cb0 = tb[:, [0, 2]].mean(0)
ang_t = np.arctan2(tb[:, 0] - cb0[0], tb[:, 2] - cb0[1]) % (2 * np.pi); rad_t = np.linalg.norm(tb[:, [0, 2]] - cb0, axis=1)
RB = np.array([rad_t[np.abs((ang_t - a + np.pi) % (2 * np.pi) - np.pi) < .12].max() for a in np.linspace(0, 2 * np.pi, 72, endpoint=False)]); 
for _ in range(2): RB = (np.roll(RB, 1) + np.roll(RB, -1) + 2 * RB) / 4
rb_at = lambda a: np.interp((a % (2 * np.pi)) / (2 * np.pi) * 72, np.arange(73), np.append(RB, RB[0]))
o_ = PS[:, [0, 2]] - cb0; l_ = np.linalg.norm(o_, axis=1); k_ = np.clip(1 - (PS[:, 1] - y_cut - .055) / .10, 0, 1) ** 1.5 * (Wcoat[:, arm_i].sum(1) < .3) * (l_ < .3)
tgt = rb_at(np.arctan2(o_[:, 0], o_[:, 1])) + .003 + .004 * np.clip((PS[:, 1] - y_cut - .05) / .03, 0, 1); nl = l_ + np.maximum(0, tgt - l_) * k_
nl = np.where((np.abs(PS[:, 1] - y_cut - .03) < .045) & (k_ > 0), np.minimum(nl, tgt), nl)
PS[:, [0, 2]] = cb0 + o_ * (nl / np.maximum(l_, 1e-6))[:, None]
cvi = np.array([v for v, _ in vl]); cuv = np.array([u for _, u in vl]); cuv[:, 1] = 1 - cuv[:, 1]; ctris = np.array(tl)
Pc = PS[cvi]
if (vnormals(PS, Tw) * (PS - Pm[used].mean(0))).sum() < 0: ctris = ctris[:, ::-1]; Tw = Tw[:, ::-1]
k = len(Pc); pos, nrm, uvs, T, src = solidify(Pc, ctris, cuv * 7.0, 0.004)
nrm[:k] = smooth_weld(Pc, ctris)
PRIMS.append(dict(pos=pos, nrm=nrm, uv=uvs, idx=T, W=Wcoat[cvi][src], material="Mantel", tan=True, wear=(rim[cvi][src]) * 0.6))
coat_bvh = surf_bvh(PS, Tw); Ncoat = vnormals(PS, Tw)

# ================= Mantelschoß =================
skirt_P = laplace(skirt_P, skirt_tris, 1, 0.3)
t_row = skirt_rows / (NR - 1)
suv = np.stack([skirt_cols / S * 7.5 * 1.25, t_row * (y_cut - y_hem) * 7.0 * 1.7 * 0.6], 1)
# Stoffknochen: Gitter aus NC Bahnen x NRB Reihen, bilinear gewichtet; bewegt werden sie im Spiel von scripts/coat_sim.gd
NC, NRB = 16, 6; NB0 = len(order)
Ws = np.zeros((len(skirt_P), NB0 + NC * NRB), np.float32); SKB = np.zeros((NC, NRB, 3))
fr = t_row * (NRB - 1); r0 = np.minimum(fr.astype(int), NRB - 2); fr = fr - r0
fc = skirt_cols / S * NC; c0_ = fc.astype(int) % NC; fc = fc - np.floor(fc); ix = np.arange(len(skirt_P))
for dc, wc in ((0, 1 - fc), (1, fc)):
    for dr, wr in ((0, 1 - fr), (1, fr)): np.add.at(Ws, (ix, NB0 + ((c0_ + dc) % NC) * NRB + r0 + dr), wc * wr)
for c in range(NC):
    for r in range(NRB):
        q = (np.abs((skirt_cols / S * NC - c + NC / 2) % NC - NC / 2) < .5) & (np.abs(t_row * (NRB - 1) - r) < .12); SKB[c, r] = skirt_P[q].mean(0)
pos, nrm, uvs, T, src = solidify(skirt_P, skirt_tris, suv, 0.005)
PRIMS.append(dict(pos=pos, nrm=nrm, uv=uvs, idx=T, W=Ws[src], material="Mantel", tan=True, wear=np.clip((t_row[src] - .965) / .03, 0, 1), dirt=np.clip((t_row[src] - .55) / .45, 0, 1) ** 1.6))
skirt_bvh = surf_bvh(skirt_P, skirt_tris)

def support_ring(sel, y, c=None, S=72):
    a = np.linspace(0, 2 * np.pi, S, endpoint=False); dd = np.stack([np.sin(a), np.cos(a)], 1)
    pts = Pm[sel & (np.abs(Pm[:, 1] - y) < 0.025)]
    if c is None: c = pts[:, [0, 2]].mean(0)
    sup = ((pts[:, [0, 2]] - c) @ dd.T).max(0)
    for _ in range(4): sup = np.maximum(sup, (np.roll(sup, 1) + np.roll(sup, -1)) * 0.5)
    return c, sup, dd

# ================= Gürtel =================
trunk = used & ~np.isin(DOM, list(HANDS | HEADSET | FEET)) & ~is_arm
c_b, sup_b, dd = support_ring(trunk, y_cut + 0.03)
c_b = cb0; sup_b = np.array([rb_at(a) for a in np.linspace(0, 2 * np.pi, 72, endpoint=False)]) + .0105
prof = [(-.027, -.004), (-.027, .002), (-.024, .0055), (-.019, .0045), (.019, .0045), (.024, .0055), (.027, .002), (.027, -.004)]
yb = y_cut + 0.03
rings = np.array([[[c_b[0] + dd[s, 0] * (sup_b[s] + e), yb + h, c_b[1] + dd[s, 1] * (sup_b[s] + e)] for s in range(72)] for h, e in prof])
Wb = np.repeat(Wbone(root=.5, **{"spine05": .5})[None], len(prof), 0)
loft(rings, Wb, "Leder", wear=np.array([0, .7, 1, .1, .1, 1, .7, 0]))
bp = lambda deg, h=0.0, e=0.0: np.array([c_b[0] + math.sin(math.radians(deg)) * (np.interp(deg % 360, np.arange(73) * 5, np.append(sup_b, sup_b[0])) + e), yb + h, c_b[1] + math.cos(math.radians(deg)) * (np.interp(deg % 360, np.arange(73) * 5, np.append(sup_b, sup_b[0])) + e)])
Wroot = Wb[0]
def wire(path, r, material="Eisen", closed=False, W=Wroot, seg=8, wear=.4):
    path = np.asarray(path, float)
    if closed: path = np.vstack([path, path[:2]])
    n = len(path); t = np.gradient(path, axis=0); t /= np.maximum(np.linalg.norm(t, axis=1, keepdims=True), 1e-9)
    c = path.mean(0); ref = np.cross(path[len(path) // 3] - path[0], path[2 * len(path) // 3] - path[0]) if n > 5 else np.array([.2, .3, .9])
    if np.linalg.norm(ref) < 1e-9: ref = np.array([.21, .33, .9])
    sweep(path, r, r, np.repeat(ref[None] / np.linalg.norm(ref), n, 0), np.repeat(W[None], n, 0), material, seg=seg, caps=not closed, wear=wear)
# Schließe: Rahmen + Dorn
fr = []
for a in np.linspace(0, 2 * np.pi, 28, endpoint=False):
    cx, cy = np.sign(np.cos(a)) * abs(np.cos(a)) ** .35, np.sign(np.sin(a)) * abs(np.sin(a)) ** .35
    fr.append(bp(cx * 11, cy * .034, .012))
wire(fr, .0045, "Messing", closed=True); wire([bp(-11, 0, .012), bp(0, 0, .016), bp(11, 0, .013)], .003, "Messing")
# Schlaufenende
sweep([bp(d_, -.002 - d_ * .0001, .0085) for d_ in range(12, 40, 3)], .021, .0025, [bp(d_, 0, 1) - bp(d_, 0, 0) for d_ in range(12, 40, 3)], np.repeat(Wroot[None], 10, 0), "Leder", sq=.5, wear=.3)
# Gürteltasche links
c_ = bp(62, -.055, .030); n_ = bp(62, 0, 1) - bp(62, 0, 0); s_ = np.cross([0, 1.0, 0], n_)
def rbox(c, s, u, n, w, h, d, material, W, k=.45, rows=((-1, .3), (-.96, .8), (-.8, 1), (0, 1.04), (.8, 1), (.96, .8), (1, .3))):
    g = np.linspace(0, 2 * np.pi, 28, endpoint=False); cx = np.sign(np.cos(g)) * abs(np.cos(g)) ** k; cy = np.sign(np.sin(g)) * abs(np.sin(g)) ** k
    loft(np.array([[c + u * h / 2 * y + s * w / 2 * f * a + n * d / 2 * f * b for a, b in zip(cx, cy)] for y, f in rows]), np.repeat(W[None], len(rows), 0), material, cap0=True, cap1=True, wear=.15, flip=True)
rbox(c_, s_, np.array([0, 1.0, 0]), n_, .105, .095, .045, "Leder", Wroot)
rbox(c_ + n_ * .005 + np.array([0, .018, 0]), s_, np.array([0, 1.0, 0]), n_, .112, .066, .050, "Leder", Wroot)
knob(c_ + n_ * .031 + np.array([0, -.004, 0]), n_, .008, "Messing", Wroot)
# Schlüsselbund rechts
kc = bp(-70, -.062, .022); no = bp(-70, 0, 1) - bp(-70, 0, 0); tg_ = np.cross([0, 1.0, 0], no); dn = np.array([0, -1.0, 0])
circ = lambda c, r, u, v, n=20: [c + (u * math.cos(a) + v * math.sin(a)) * r for a in np.linspace(0, 2 * np.pi, n, endpoint=False)]
wire(circ(kc, .036, dn, tg_, 28), .0028, closed=True); wire(circ(kc + np.array([0, .045, 0]), .013, dn, no, 16), .0026, closed=True)
for k in range(7):
    a = -1.15 + k * .38; p0 = kc + (dn * math.cos(a) + tg_ * math.sin(a)) * .036; dk = dn * .93 + tg_ * math.sin(a) * .42 + no * (.10 * ((k % 3) - 1)); dk /= np.linalg.norm(dk); sk_ = np.cross(dk, no); L = .075 + .022 * ((k * 5) % 3); mt = "Messing" if k in (1, 4) else "Eisen"
    wire(circ(p0 + dk * .012, .0115, dk, sk_, 16), .0024, mt, closed=True)
    wire([p0 + dk * x for x in (.022, .028, .034, L * .6, L)], .0030, mt); wire(circ(p0 + dk * .029, .0036, sk_, no, 10), .0018, mt, closed=True)
    for q, l_ in ((L - .004, .014), (L - .013, .010)): sweep([p0 + dk * q, p0 + dk * q + sk_ * l_ * .5, p0 + dk * q + sk_ * l_], .0032, .0016, np.repeat(no[None], 3, 0), np.repeat(Wroot[None], 3, 0), mt, seg=8, sq=.4, wear=.5)

# ================= Schultercape (eigene Simulation über dem Mantel) =================
ny = neck_y + 0.004
neck_sel = used & np.isin(DOM, list(HEADSET) + ["spine01", "clavicle.L", "clavicle.R"])
c_n, sup_n, dd = support_ring(neck_sel, ny)
top_o.modifiers.new("col", "COLLISION"); 
bpy.data.objects.remove(top_o); coat_col = collider("KollMantel", PS, Tw, 0.004); bpy.data.objects.remove(col_o)
CS, CR = 132, 30; cl = 0.31; ga = np.linspace(math.radians(17), 2 * np.pi - math.radians(17), CS)
verts = []
for r in range(CR):
    t = r / (CR - 1)
    for a in ga:
        s0 = np.interp(a / (2 * np.pi) * 72, np.arange(73), np.append(sup_n, sup_n[0])) + .020
        rad = s0 + cl * t * .93 + .010 * t * math.sin(a * 13); y = ny - .004 + .012 * t - .10 * t * t * (.35 + .65 * abs(math.cos(a)))
        verts.append([c_n[0] + math.sin(a) * rad * (1 + .10 * t * abs(math.sin(a))), y + .05 * t * math.exp(-((abs(math.sin(a)) - 1) / .3) ** 2), c_n[1] + math.cos(a) * rad])
verts = np.array(verts); quads = [(r * CS + s, (r + 1) * CS + s, (r + 1) * CS + s + 1, r * CS + s + 1) for r in range(CR - 1) for s in range(CS - 1)]
me = bpy.data.meshes.new("Cape"); me.from_pydata([tuple(B(p)) for p in verts], [], quads); cape_o = bpy.data.objects.new("Cape", me); SC.collection.objects.link(cape_o)
pin = np.zeros(len(verts)); pin[:CS * 2] = 1
cape_P = run_cloth(cape_o, 60, pin=pin, slack=0.05, mass=.5, bend=.7, tens=22, dist=.006, selfc=True, cols=PS); bpy.data.objects.remove(cape_o)
cape_T = np.array([t for a, b, c, d_ in quads for t in ((a, b, c), (a, c, d_))]); cape_P = laplace(cape_P, cape_T, 1, .35)
if vnormals(cape_P, cape_T)[:, 1].mean() < 0: cape_T = cape_T[:, ::-1]
kdc = KDTree(len(PS))
for i, p in enumerate(PS): kdc.insert(tuple(p), i)
kdc.balance(); Wcape = np.stack([np.mean([Wcoat[i] for _, i, _ in kdc.find_n(tuple(p), 8)], 0) for p in cape_P]).reshape(CR, CS, -1)
for _ in range(14):      # Gewichte glätten, damit der Stoff zwischen Arm und Rumpf nicht reißt
    Wcape[1:-1] = (Wcape[:-2] + Wcape[2:] + 2 * Wcape[1:-1]) / 4; Wcape[:, 1:-1] = (Wcape[:, :-2] + Wcape[:, 2:] + 2 * Wcape[:, 1:-1]) / 4
Wcape = Wcape.reshape(CR * CS, -1); rr = np.repeat(np.arange(CR), CS); ss_ = np.tile(np.arange(CS), CR)
cuv2 = np.stack([ss_ / CS * 4.2, rr / CR * cl / .35], 1)
pos, nrm, uvs, T, src = solidify(cape_P, cape_T, cuv2, .0045)
PRIMS.append(dict(pos=pos, nrm=nrm, uv=uvs, idx=T, W=Wcape[src], material="Mantel", tan=True, wear=((rr[src] > CR - 2) | (ss_[src] < 1) | (ss_[src] > CS - 2)) * .8))
Gc = cape_P.reshape(CR, CS, 3); Nc = vnormals(cape_P, cape_T).reshape(CR, CS, 3); WG = Wcape.reshape(CR, CS, -1)
def seam(P_, N_, W_, h=.0008, r=.0010, st_=.011):
    L = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(P_, axis=0), axis=1))]); at = lambda A, q: np.array([np.interp(q, L, A[:, c]) for c in range(A.shape[1])])
    for q in np.arange(st_ * .3, L[-1] - st_, st_):
        qs = [q, q + st_ * .3, q + st_ * .6]; n_ = at(N_, q); wq = at(W_, q)
        sweep([at(P_, x) + n_ * hh for x, hh in zip(qs, (-.0004, h, -.0004))], r * 1.3, r, np.repeat(n_[None], 3, 0), np.repeat(wq[None], 3, 0), "Naht", seg=5, caps=False)
seam(Gc[-3], Nc[-3], WG[-3]); seam(Gc[2:, 2], Nc[2:, 2], WG[2:, 2]); seam(Gc[2:, -3], Nc[2:, -3], WG[2:, -3])

# ================= Umlegekragen =================
fa = np.linspace(math.radians(20), 2 * np.pi - math.radians(20), 96)
s0 = np.interp(fa / (2 * np.pi) * 72, np.arange(73), np.append(sup_n, sup_n[0])); fr_ = np.exp(-((np.pi - np.abs(fa - np.pi)) / .55) ** 2)    # 1 = vorne
CP = [(.018, -.050, 0), (.020, -.028, 0), (.024, -.006, 0), (.030, .005, 0), (.039, .008, 0), (.050, .001, 0), (.062, -.018, .1), (.074, -.040, .45), (.084, -.058, .8), (.090, -.068, 1)]
rings, wr = [], []
for e, h, k in CP:
    rad = s0 + e + fr_ * (.020 * k); y = ny + h - fr_ * (.030 + .035 * k) - .012 * k * (1 - fr_) + .0025 * np.sin(fa * 9) * k
    rings.append(np.stack([c_n[0] + np.sin(fa) * rad, y, c_n[1] + np.cos(fa) * rad], 1)); t = np.clip((h + .05) / .06, 0, 1) * (1 - k)
    wr.append(Wbone(spine01=1 - .45 * t, neck01=.45 * t))
rings = np.array(rings)
# außen über das Cape legen
cb = surf_bvh(cape_P, cape_T)
for i in range(6, len(CP)):
    for j in range(96):
        l, n, ix, d_ = cb.ray_cast(Vector(rings[i, j] + [0, .25, 0]), Vector((0, -1, 0)), .5)
        if l is not None and rings[i, j, 1] < l[1] + .013: rings[i, j, 1] = l[1] + .013
rings = np.array([[np.interp(q, range(len(CP)), rings[:, j, c]) for c in range(3)] for q in np.linspace(0, len(CP) - 1, 28) for j in range(96)]).reshape(28, 96, 3)
for _ in range(2): rings[1:-1] = (rings[:-2] + rings[2:] + 2 * rings[1:-1]) / 4
Wk = np.array([[np.interp(q, range(len(CP)), np.array(wr)[:, b]) for b in range(len(order))] for q in np.linspace(0, len(CP) - 1, 28)], np.float32)
kP = rings.reshape(-1, 3); kT = np.array([t for i in range(27) for j in range(95) for a in [i * 96 + j] for t in ((a, a + 1, a + 97), (a, a + 97, a + 96))])
nk = vnormals(kP, kT).reshape(28, 96, 3)
if (nk[14] @ np.array([0, 1.0, 0])).mean() < 0: kT = kT[:, ::-1]; nk = -nk
kuv = np.stack([np.tile(np.arange(96) / 95 * 2.0, 28), np.repeat(np.arange(28) / 27 * .45, 96)], 1)
pos, nrm, uvs, T, src = solidify(kP, kT, kuv, .005); we = np.zeros((28, 96)); we[-2:] = 1; we[:, :1] = 1; we[:, -1:] = 1; we[8:12] = .5
PRIMS.append(dict(pos=pos, nrm=nrm, uv=uvs, idx=T, W=np.repeat(Wk, 96, 0)[src], material="Kragen", tan=True, wear=we.reshape(-1)[src]))
seam(rings[-4, 2:-2], nk[-4, 2:-2], np.repeat(Wk[-4][None], 92, 0))

# ================= Schal: zweimal gewickelt, zwei Enden =================
def neck_r(a): return np.interp((a % (2 * np.pi)) / (2 * np.pi) * 72, np.arange(73), np.append(sup_n, sup_n[0]))
def wrap(a0, a1, y0, y1, e0, e1, w, b, n=110, ph=0.0):
    A_ = np.linspace(a0, a1, n); t = np.linspace(0, 1, n); rad = neck_r(A_) + e0 + (e1 - e0) * t + .003 * np.sin(A_ * 3 + ph)
    frn = np.clip(np.cos(A_), 0, 1) ** 2
    P_ = np.stack([c_n[0] + np.sin(A_) * rad, ny + y0 + (y1 - y0) * t - frn * .030 + .004 * np.sin(A_ * 2 + ph), c_n[1] + np.cos(A_) * (rad + frn * .006)], 1)
    U_ = np.stack([np.sin(A_), .35 + 0 * A_, np.cos(A_)], 1)
    return P_, U_
Wsch = Wbone(spine01=.55, neck01=.45)
def scarf(P_, U_, w, b, W_=None, seed=0, seg=36):
    # Querschnitt mit Längsfalten
    n = len(P_); t = np.gradient(P_, axis=0); t /= np.linalg.norm(t, axis=1, keepdims=True); U_ = U_ - t * (U_ * t).sum(1, keepdims=True); U_ /= np.linalg.norm(U_, axis=1, keepdims=True); sd = np.cross(t, U_)
    g = np.linspace(0, 2 * np.pi, seg, endpoint=False); L = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(P_, axis=0), axis=1))])
    w = np.broadcast_to(w, (n,)); b = np.broadcast_to(b, (n,)); R_ = np.zeros((n, seg, 3))
    for j, a in enumerate(g):
        f = 1 + .16 * np.sin(a * 5 + L * 9 + seed) * np.abs(np.sin(a)) + .07 * np.sin(a * 9 - L * 17 + seed)
        R_[:, j] = P_ + sd * (w * np.sign(np.cos(a)) * abs(np.cos(a)) ** .8)[:, None] + U_ * (b * f * np.sign(np.sin(a)) * abs(np.sin(a)) ** .8)[:, None]
    loft(R_, np.repeat(Wsch[None], n, 0) if W_ is None else W_, "Schal", uvd=1 / .22, cap0=True, cap1=True)
P_, U_ = wrap(.3, 2 * np.pi + .6, -.022, -.012, .020, .024, .03, .012); scarf(P_, U_, .034, .013, seed=1)
P_, U_ = wrap(-1.0, 2 * np.pi - .2, .004, -.002, .012, .018, .03, .012, ph=2); scarf(P_, U_, .027, .012, seed=4)
allbvh = surf_bvh(np.vstack([PS, cape_P, kP]), np.vstack([Tw, cape_T + len(PS), kT + len(PS) + len(cape_P)]))
Wall = np.vstack([Wcoat, Wcape, np.repeat(Wk, 96, 0)])
Pall = np.vstack([PS, cape_P, kP]); kda = KDTree(len(PS))
for i, p in enumerate(PS): kda.insert(tuple(p), i)
kda.balance()
for x0, x1, ln, sd_, lift in ((.022, .040, .36, 2, .016), (-.020, -.030, .27, 5, .022)):
    pts = []
    n = 34
    for t in np.linspace(0, 1, n):
        x = c_n[0] + x0 + (x1 - x0) * t; y = ny - .036 - ln * t
        l, nn, ix, d_ = coat_bvh.ray_cast(Vector((x, y, 1.0)), Vector((0, 0, -1)), 2.0)
        z = l[2] if l is not None else pts[-1][2]
        pts.append([x, y, z + lift])
    pts = np.array(pts); z0 = c_n[1] + sup_n[0] + .045
    pts[:, 2] = np.maximum(pts[:, 2], z0 * np.exp(-np.linspace(0, 1, n) * 9) + pts[:, 2] * (1 - np.exp(-np.linspace(0, 1, n) * 9)))
    for _ in range(8): pts[1:-1, 2] = (pts[:-2, 2] + pts[2:, 2] + 2 * pts[1:-1, 2]) / 4
    We_ = np.stack([Wcoat[kda.find(tuple(p))[1]] for p in pts]); k_ = np.exp(-np.linspace(0, 1, n) * 8)[:, None]; We_ = We_ * (1 - k_) + Wsch[None] * k_
    for _ in range(6): We_[1:-1] = (We_[:-2] + We_[2:] + 2 * We_[1:-1]) / 4
    wd = np.interp(np.linspace(0, 1, n), [0, .25, 1], [.026, .040, .046]); scarf(pts, np.repeat([[0, .1, 1.0]], n, 0), wd, .0075, We_, seed=sd_)
    for q in range(16):      # Fransen: gedrehte Büschel
        fx = -.043 + .086 * q / 15; fp = [pts[-1] + np.array([fx + .003 * math.sin(q * 3 + s_ * 2) * s_, -.052 * s_, .001 + .003 * math.sin(q * 5 + s_ * 3)]) for s_ in np.linspace(0, 1, 6)]
        sweep(fp, np.linspace(.0026, .0018, 6), np.linspace(.0026, .0018, 6), np.repeat([[0, 0, 1.0]], 6, 0), np.repeat(We_[-1:], 6, 0), "Schal", seg=6, uvd=1 / .22)

# ================= Knopfleiste, Knöpfe, Taschen, Flicken =================
X, Y, Z = np.eye(3)
yt = ny - .05; ybt = y_cut + .055
patch(coat_bvh, Wcoat, PS, [c_n[0] - .002, (yt + ybt) / 2, 0.1], X, Y, .062, yt - ybt, .002, "Mantel", nu=5, nv=30, thick=.004)
def on_coat(x, y):
    l, nn, ix, d_ = coat_bvh.ray_cast(Vector((x, y, 1.0)), Vector((0, 0, -1)), 2.0)
    if l is None: return None
    nn = np.array(nn); nn = nn if nn[2] > 0 else -nn
    return np.array(l), nn, Wcoat[kda.find(tuple(l))[1]]
for y in np.linspace(ny - .10, y_cut + .085, 5):
    for sx in (-1, 1):
        q = on_coat(c_n[0] + sx * .056, y)
        if q: knob(q[0] + q[1] * .003, q[1] * .3 + Z, .0115, "Messing", q[2])
kds = KDTree(len(skirt_P))
for i, p in enumerate(skirt_P): kds.insert(tuple(p), i)
kds.balance()
for sx in (-1, 1):
    a = math.radians(42) * sx; n_ = np.array([math.sin(a), 0, math.cos(a)]); u_ = np.cross(Y, n_)
    c_ = np.array([center0[0], y_cut - .16, center0[1]]) + n_ * .19
    patch(skirt_bvh, Ws, skirt_P, c_, u_, Y, .145, .165, .002, "Mantel", nu=12, nv=12, thick=.007, corner=.3)
    patch(skirt_bvh, Ws, skirt_P, c_ + Y * .085, u_, Y, .158, .058, .010, "Mantel", nu=12, nv=6, thick=.006, vshape=.022)
    l = skirt_bvh.ray_cast(Vector(c_ + Y * .052 + n_ * .12), Vector(-n_), .3)[0]
    if l is not None: knob(np.array(l) + n_ * .017, n_, .009, "Messing", Ws[kds.find(tuple(l))[1]])
# aufgenähter Flicken am Schoß mit groben Stichen
a = math.radians(-20); n_ = np.array([math.sin(a), 0, math.cos(a)]); u_ = np.cross(Y, n_); c_ = np.array([center0[0], y_hem + .13, center0[1]]) + n_ * .2
u2 = u_ * .98 + Y * .17; v2 = Y * .98 - u_ * .17
G_ = patch(skirt_bvh, Ws, skirt_P, c_, u2, v2, .085, .075, .004, "Flicken", nu=12, nv=12, thick=.003)
for side_ in (G_[1, 1:-1], G_[-2, 1:-1], G_[1:-1, 1], G_[1:-1, -2]):
    m = G_[1:-1, 1:-1].reshape(-1, 3).mean(0)
    for p in np.array([side_[int(k)] * (1 - (k % 1)) + side_[min(int(k) + 1, len(side_) - 1)] * (k % 1) for k in np.linspace(.3, len(side_) - 1.3, 8)]):
        o_ = p - m; o_ /= np.linalg.norm(o_); w_ = Ws[kds.find(tuple(p))[1]]
        sweep([p - o_ * .006 + n_ * .001, p + n_ * .0032, p + o_ * .006 - n_ * .0015], .0011, .0011, np.repeat(n_[None], 3, 0), np.repeat(w_[None], 3, 0), "Naht", seg=6)

# ================= Ärmelaufschläge + fingerlose Handschuhe =================
for side in ("L", "R"):
    a = HEAD["lowerarm02." + side]; b = HEAD["wrist." + side]; ax = (b - a) / np.linalg.norm(b - a)
    ref = Y if abs(ax[1]) < .9 else X; e1 = np.cross(ax, ref); e1 /= np.linalg.norm(e1); e2 = np.cross(ax, e1); aa = np.linspace(0, 2 * np.pi, 44, endpoint=False)
    sel = np.abs((PS - b) @ ax + .05) < .045; sel &= np.linalg.norm(PS - b, axis=1) < .14; rp = PS[sel] - b
    dcs = np.stack([np.cos(aa), np.sin(aa)], 1); sup = (np.stack([rp @ e1, rp @ e2], 1) @ dcs.T).max(0)
    for _ in range(3): sup = np.maximum(sup, (np.roll(sup, 1) + np.roll(sup, -1)) / 2)
    prof = [(.004, -.010), (.007, -.002), (.004, .004), (-.03, .007), (-.075, .010), (-.088, .010), (-.092, .006), (-.09, -.002)]
    rings = np.array([b + ax * s_ + (np.outer(np.cos(aa), e1) + np.outer(np.sin(aa), e2)) * (sup + e + .0015 * np.sin(aa * 6 + s_ * 40))[:, None] for s_, e in prof])
    w = Wbone(**{"lowerarm02_" + side: 1.0}); loft(rings, np.repeat(w[None], len(prof), 0), "Kragen", wear=np.array([.3, 1, .6, 0, .1, 1, .8, 0]), flip=False)
    if ((PRIMS[-1]["pos"] - b - ax * -.04) * PRIMS[-1]["nrm"]).sum() < 0: PRIMS[-1]["idx"] = PRIMS[-1]["idx"][:, ::-1]; PRIMS[-1]["nrm"] *= -1
    out_ = np.array([np.sign(b[0]) * .8, .1, -.5])
    for s_ in (-.03, -.06):
        j = int(np.argmax((np.outer(np.cos(aa), e1) + np.outer(np.sin(aa), e2)) @ out_)); nn = e1 * math.cos(aa[j]) + e2 * math.sin(aa[j]); knob(b + ax * s_ + nn * (sup[j] + .010), nn, .0085, "Messing", w)
gl = used & (np.isin(DOM, [n for n in order if n.startswith("wrist") or n.startswith("metacarpal")]) | np.isin(DOM, [n for n in order if n.startswith("finger") and "-1." in n]))
gf = [(vs, ts) for vs, ts in body_faces if all(gl[v] for v in vs)]; gvi, guv, gtr = split_uv(VT, gf)
pos, nrm, uvs, T, src = solidify(Pm[gvi] + Nb[gvi] * .0042, gtr, guv * 9.0, .003); nrm[:len(gvi)] = Nb[gvi]
PRIMS.append(dict(pos=pos, nrm=nrm, uv=uvs, idx=T, W=Wfull[gvi][src], material="Handschuh", tan=True))

# ================= Hose + Stiefel =================
trou_sel = cov & used & ~is_foot & (Pm[:, 1] < y_cut - 0.03) & ~is_arm & ~np.isin(DOM, list(HANDS))
tf = [(vs, ts) for vs, ts in body_faces if all(trou_sel[v] for v in vs)]
tvi, tuv, ttris = split_uv(VT, tf)
Pt = Pm[tvi] + Nb[tvi] * (.007 + .003 * vnoise(Pm[tvi] * [14, 40, 14]) - .026 * np.clip((Pm[tvi][:, 1] - y_hem - .16) / .12, 0, 1))[:, None]   # unter dem Mantel schmaler
PRIMS.append(dict(pos=Pt, nrm=smooth_weld(Pt, ttris), uv=tuv * 7.0, idx=ttris, W=Wfull[tvi], material="Hose", tan=True))
for side in ("L", "R"):
    FS = desc("foot." + side); fsel = used & np.isin(DOM, list(FS)); fp = Pm[fsel]; an = HEAD["foot." + side]
    lowp = fp[fp[:, 1] < .06][:, [0, 2]]; cc = lowp.mean(0); ev_, evec = np.linalg.eigh(np.cov((lowp - cc).T)); ax2 = evec[:, 1] * np.sign(evec[1, 1]); ax3 = np.array([ax2[0], 0, ax2[1]]); sd3 = np.cross(Y, ax3)
    q = (lowp - cc) @ ax2; z0, z1 = q.min() - .012, q.max() + .022; o3 = np.array([cc[0], 0, cc[1]]); mid = ((lowp - cc) @ np.array([sd3[0], sd3[2]])); cw = (mid.max() + mid.min()) / 2; o3 = o3 + sd3 * cw; L = z1 - z0; inn = -np.sign(an[0]) * np.sign(sd3[0])
    U = [0, .03, .10, .22, .34, .48, .62, .74, .85, .93, .98, 1.0]; HW = [.010, .026, .036, .039, .038, .043, .050, .052, .047, .036, .021, .006]; TH = [.050, .085, .115, .128, .126, .104, .080, .068, .060, .052, .044, .034]
    us = np.linspace(0, 1, 44); g = np.linspace(0, 2 * np.pi, 40, endpoint=False); rings = []; wr = []
    foot_w = Wfull[np.where(fsel)[0]]; 
    for u in us:
        hw = np.interp(u, U, HW); th = np.interp(u, U, TH); ctr = o3 + ax3 * (z0 + L * u) + sd3 * inn * .010 * math.sin(np.clip((u - .4) / .6, 0, 1) * math.pi / 2); base = .022 + .012 * np.clip((u - .72) / .28, 0, 1) ** 2
        cr = .0035 * math.sin(u * 70) * math.exp(-((u - .56) / .07) ** 2) + .0025 * vnoise([[u * 9, 1, 0]])[0]          # Gehfalten
        ring = []
        for a in g:
            x = math.copysign(abs(math.cos(a)) ** .75, math.cos(a)) * hw; s_ = math.sin(a); y = base + (th - base) * (max(0, s_) ** .8) if s_ > 0 else base + .004 * s_
            ring.append(ctr + sd3 * x + Y * (y + cr * max(0, s_)))
        rings.append(ring)
    rp = np.array(rings).reshape(-1, 3); Wf_ = weights_near(rp, 5); loft(rings, Wf_, "Stiefel", cap0=True, cap1=True, wear=np.clip((us - .86) / .1, 0, .7) + .1)
    def fixout(c):
        if ((PRIMS[-1]["pos"] - c) * PRIMS[-1]["nrm"]).sum() < 0: PRIMS[-1]["idx"] = PRIMS[-1]["idx"][:, ::-1]; PRIMS[-1]["nrm"] = -PRIMS[-1]["nrm"]
    fixout(rp.mean(0))
    # Sohle, Rahmen, Absatz
    def outline(u0, u1, e, n=30):
        uu = np.linspace(u0, u1, n); r_ = []
        for u in list(uu) + list(uu[::-1]):
            k = len(r_); hw = np.interp(u, U, HW) + e; s_ = 1 if k < n else -1; u_e = u + (e / L if u > .97 else (-e / L if u < .02 else 0))
            r_.append(o3 + ax3 * (z0 + L * u_e) + sd3 * (s_ * hw + inn * .010 * math.sin(np.clip((u - .4) / .6, 0, 1) * math.pi / 2)) + Y * .012 * np.clip((u - .72) / .28, 0, 1) ** 2)
        return np.array(r_)
    for u0, u1, y0, y1, e in ((0, 1, .012, .024, .005), (0, .27, 0, .013, .003)):
        o_ = outline(u0, u1, e); o1 = outline(u0, u1, e - .0025); rr_ = np.array([o1 + Y * y0, o_ + Y * (y0 + .002), o_ + Y * (y1 - .002), o1 + Y * y1]); loft(rr_, weights_near(rr_.reshape(-1, 3), 5), "Sohle", cap0=True, cap1=True, wear=[.2, .5, .6, .2]); fixout(rr_.reshape(-1, 3).mean(0))
    # Schaft mit Stauchfalten
    ytop = knee_y - .165; ys_ = np.linspace(.075, ytop, 60); legp = used & (np.sign(Pm[:, 0]) == np.sign(an[0])) & ~is_arm & ~np.isin(DOM, list(HANDS)) & (Pm[:, 2] < an[2] + .075); rings = []
    for y in ys_:
        pts = Pm[legp & (np.abs(Pm[:, 1] - max(y, ankle_y + .02)) < .035)][:, [0, 2]]; c = (pts.max(0) + pts.min(0)) / 2; dcs = np.stack([np.sin(g), np.cos(g)], 1); sup = ((pts - c) @ dcs.T).max(0)
        for _ in range(2): sup = (np.roll(sup, 1) + np.roll(sup, -1) + 2 * sup) / 4
        t = (y - .075) / (ytop - .075); f_ = .0065 * np.sin(y * 150 + 1.6 * np.sin(g * 2 + 1) + 1.2 * np.sin(g * 3 - y * 30)) * math.exp(-((t - .16) / .17) ** 2) + .003 * np.sin(y * 60 + 2 * np.sin(g + .6)) * (t < .8)
        rad = np.maximum(sup, .042) + .011 + .003 * t + f_; rings.append(np.stack([c[0] + np.sin(g) * rad, np.full(40, y), c[1] + np.cos(g) * rad], 1))
    top_r = rings[-1]; ct = top_r.mean(0)
    rings_all = rings + [ct + (top_r - ct) * k_ + Y * h for k_, h in ((1.03, .003), (1.06, .000), (1.075, -.010), (1.08, -.034), (1.075, -.038), (1.03, -.037))]
    rr_ = np.array(rings_all); loft(rr_, weights_near(rr_.reshape(-1, 3), 5), "Stiefel", wear=np.concatenate([np.full(60, .08), [.9, .9, .3, .6, .9, 0]]))
    if (np.sum((rr_[30] - rr_[30].mean(0)) * PRIMS[-1]["nrm"].reshape(66, 41, 3)[30, :40])) < 0: PRIMS[-1]["idx"] = PRIMS[-1]["idx"][:, ::-1]; PRIMS[-1]["nrm"] *= -1
    # Riemen mit Schnalle
    bb_ = surf_bvh(rr_.reshape(-1, 3), np.array([t for i in range(59) for j in range(40) for a, b in [(i * 40 + j, i * 40 + (j + 1) % 40)] for t in ((a, b, b + 40), (a, b + 40, a + 40))]))
    for y, w_ in ((ankle_y + .035, .011), (ytop - .07, .010)):
        k = int(np.argmin(np.abs(ys_ - y))); c = rr_[k].mean(0); path = []
        for a in np.linspace(0, 2 * np.pi, 41)[:-1]:
            dv = np.array([math.sin(a), 0, math.cos(a)]); path.append(c + dv * (np.interp(a, np.append(g, 2 * np.pi), np.append(*[(lambda r: (r, r[:1]))(np.linalg.norm(rr_[k] - c, axis=1))][0])) + .004) + Y * .006 * math.sin(a + 1))
        path = np.array(path); up = path - c; up[:, 1] = 0; W_ = weights_near(path, 5); path = np.vstack([path, path[:2]]); up = np.vstack([up, up[:2]]); W_ = np.vstack([W_, W_[:2]])
        sweep(path, w_, .0028, up, W_, "Leder", seg=12, sq=.45, caps=False, wear=.35)
        j = int(np.argmax(up[:40] @ np.array([np.sign(an[0]), 0, .5]))); n_ = up[j] / np.linalg.norm(up[j]); s_ = np.cross(Y, n_); c = path[j] + n_ * .004
        wire([c + s_ * .015 * np.sign(np.cos(t)) * abs(np.cos(t)) ** .4 + Y * .014 * np.sign(np.sin(t)) * abs(np.sin(t)) ** .4 for t in np.linspace(0, 2 * np.pi, 20, endpoint=False)], .0022, "Messing", closed=True, W=W_[j])

# ================= Haarkarten =================
def sample_faces(sel_fn, n):
    t = body_tris_v
    c = Pm[t].mean(1)
    ok = sel_fn(c) & is_head[t].all(1)
    t = t[ok]
    a = np.linalg.norm(np.cross(Pm[t[:, 1]] - Pm[t[:, 0]], Pm[t[:, 2]] - Pm[t[:, 0]]), axis=1)
    pick = RNG.choice(len(t), n, p=a / a.sum())
    r1, r2 = RNG.random(n), RNG.random(n)
    s = np.sqrt(r1)
    bb = np.stack([1 - s, s * (1 - r2), s * r2], 1)
    return (Pm[t[pick]] * bb[:, :, None]).sum(1)

hsel = np.isin(DOM, list(HEADSET)) & used
head_bvh = surf_bvh(Pm, body_tris_v[hsel[body_tris_v].all(1)])
def push_out(p, margin):
    l, n, ix, d_ = head_bvh.find_nearest(Vector(p))
    if l is None: return p
    l, n = np.array(l), np.array(n)
    if n @ (l - head_c) < 0: n = -n
    h = (p - l) @ n
    return p + n * (margin - h) if h < margin else p
def skull(dv, margin):
    dv = dv / np.linalg.norm(dv); o = head_c + np.array([0, .01, 0]); l = head_bvh.ray_cast(Vector(o + dv * .3), Vector(-dv), .4)[0]
    return np.array(l) + dv * margin if l is not None else None

def grow(r, length, lay):
    n = r - head_c; n /= np.linalg.norm(n); side_ = np.sign(r[0]) if abs(r[0]) > .02 else 0
    d = n * .35 + np.array([side_ * .1, -.75, -.38]); d /= np.linalg.norm(d); p = r + n * .001; pts = [p.copy()]; seg = .010; wob = RNG.normal(size=2) * .10
    for k in range(int(length / seg)):
        d = d + np.array([0, -.22, 0]) + np.array([wob[0], 0, wob[1]]) * math.sin(k * .55 + wob[0] * 40) + RNG.normal(size=3) * .02; d /= np.linalg.norm(d)
        p = push_out(p + d * seg, .0035 + lay * .009 * min(1, k / 4))
        if p[1] < ny + .024:           # über den Umlegekragen fallen lassen
            o = np.array([p[0] - c_n[0], p[2] - c_n[1]]); lo = max(np.linalg.norm(o), 1e-6); rc = neck_r(math.atan2(o[0], o[1])) + .050 + lay * .008
            if lo < rc: k_ = np.clip((ny + .024 - p[1]) / .03, 0, 1); p[[0, 2]] += o / lo * (rc - lo) * k_
        pts.append(p.copy())
    return np.array(pts)
def resample(path, n):
    L = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(path, axis=0), axis=1))]); q = np.linspace(0, L[-1], n); return np.stack([np.interp(q, L, path[:, c]) for c in range(3)], 1)

cards = []
guides = sample_faces(scalp_w, 170); GP = []
for k, r in enumerate(guides):
    L = RNG.uniform(.15, .235) * (.8 if r[1] > top - .06 else 1); GP.append(resample(grow(r, L, RNG.random()), 15))
for r in sample_faces(scalp_w, 1500):
    if r[1] < eye_y - .01 and r[2] > eye_z - .10: continue
    if RNG.random() > .30 + .70 * np.clip((eye_z - .040 - np.clip((r[1] - eye_y) * .3, 0, 1) - r[2]) / .035, 0, 1): continue      # weicher Ansatz
    dg_ = np.linalg.norm(guides - r, axis=1); gi = np.argsort(dg_)[int(RNG.random() < .25)]; g_ = GP[gi]; t = np.linspace(0, 1, 15)[:, None]
    of = r - guides[gi]; cl_ = 1 - .72 * t ** .7; fr2 = np.cumsum(RNG.normal(size=(15, 3)) * .0011, 0)
    path = g_ + of * cl_ + fr2; path = path[: max(6, int(15 * RNG.uniform(.6, 1)))]
    path = np.array([push_out(p, .0025) for p in path]); cards.append((path, RNG.uniform(.007, .012), RNG.random(), 1.0))
# Überkämmsträhnen quer über die Glatze
for k in range(46):
    z = RNG.uniform(-.075, .040); a0, a1 = math.radians(RNG.uniform(58, 74)), math.radians(RNG.uniform(-62, 5)); pts = []
    for q in np.linspace(0, 1, 18):
        a = a0 + (a1 - a0) * q; p = skull(np.array([math.sin(a), math.cos(a), (z + .012 * math.sin(q * 3 + k)) / .10 - .22 * q]), .0016 + .001 * RNG.random())
        if p is not None: pts.append(p)
    if len(pts) > 6: cards.append((np.array(pts), RNG.uniform(.004, .008), RNG.random(), .45))

hp, hn, hu, ht, hc_ = [], [], [], [], []
base = 0
for path, w0, var, dens in cards:
    n = len(path); tg = np.gradient(path, axis=0); tg /= np.maximum(np.linalg.norm(tg, axis=1, keepdims=True), 1e-9)
    outv = path - (head_c + np.array([0, -.02, 0])); outv[:, 1] *= .6; outv /= np.maximum(np.linalg.norm(outv, axis=1, keepdims=True), 1e-9)
    sd = np.cross(tg, outv); sd /= np.maximum(np.linalg.norm(sd, axis=1, keepdims=True), 1e-9); tw = RNG.normal() * .5; sd2 = sd * math.cos(tw) + outv * math.sin(tw) * .6
    t = np.linspace(0, 1, n); w = w0 * (1 - .55 * t ** 1.5); vv = np.empty((2 * n, 3)); vv[0::2] = path - sd2 * w[:, None] / 2; vv[1::2] = path + sd2 * w[:, None] / 2
    nn = np.empty((2 * n, 3)); nn[0::2] = outv - sd * .45; nn[1::2] = outv + sd * .45; nn /= np.linalg.norm(nn, axis=1, keepdims=True)
    u0 = (int(var * 4) % 4) * .25; hp.append(vv); hn.append(nn); hu.append(np.stack([np.tile([u0 + .01, u0 + .01 + .23 * max(.3, dens)], n), np.repeat(t, 2)], 1))
    dep = np.repeat(np.clip(.45 + .55 * t, 0, 1) if dens == 1.0 else np.ones(n), 2); hc_.append(np.stack([dep, np.full(2 * n, RNG.random()), dep * 0, dep * 0 + 1], 1))
    for i in range(n - 1):
        a = base + 2 * i; ht += [[a, a + 2, a + 1], [a + 1, a + 2, a + 3]]
    base += 2 * n
# Augenbrauen: buschig, grau
for sx in (1.0, -1.0):
    e = eyeL if sx > 0 else eyeR
    for k in range(230):
        t = RNG.random() ** .85; x = e[0] + sx * (-.021 + .046 * t); y = e[1] + .0165 + .0065 * math.sin(t * 2.4 + .3) + RNG.normal() * .0021 * (1.2 - .6 * t)
        l, n_, ix, d_ = head_bvh.ray_cast(Vector((x, y, e[2] + .1)), Vector((0, 0, -1)), .2)
        if l is None: continue
        l, n_ = np.array(l), np.array(n_); n_ = n_ if n_[2] > 0 else -n_
        d = np.array([sx * (.35 + .75 * t), .75 - 1.05 * t + RNG.normal() * .22, .25]); d /= np.linalg.norm(d); L = RNG.uniform(.008, .015); sd = np.cross(d, n_); sd /= np.linalg.norm(sd)
        path = np.array([l - n_ * .0004 + d * L * q + n_ * (.0032 * q - .0022 * q * q) - Y * .003 * q * q for q in (0, .35, .7, 1)]); w = np.array([1, 1, .8, .4])[:, None] * .0011
        vv = np.empty((8, 3)); vv[0::2] = path - sd * w; vv[1::2] = path + sd * w; hp.append(vv); hn.append(np.repeat((n_ + Y * .3)[None] / np.linalg.norm(n_ + Y * .3), 8, 0)); u0 = .25 * (k % 4) + .02 + .16 * RNG.random()
        hu.append(np.stack([np.tile([u0, u0 + .055], 4), np.repeat([0, .15, .3, .5], 2)], 1)); hc_.append(np.tile([.25, RNG.random() * .5, 0, 1], (8, 1)))
        for i in range(3): a = base + 2 * i; ht += [[a, a + 2, a + 1], [a + 1, a + 2, a + 3]]
        base += 8
hp = np.concatenate(hp); hn = np.concatenate(hn); hu = np.concatenate(hu); ht = np.array(ht)
Wh = np.zeros((len(hp), len(order)), np.float32); low_h = np.clip((head_c[1] - .06 - hp[:, 1]) / .08, 0, .6)
Wh[:, BI["head"]] = 1 - low_h; Wh[:, BI["neck01"]] = low_h
PRIMS.append(dict(pos=hp, nrm=hn, uv=hu, idx=ht, W=Wh, material="Haare", ao=False, tan=True, colfix=np.concatenate(hc_)))

# ================= Umgebungsverdeckung je Vertex (Strahlen gegen alles) =================
allP, allT = [], []
base = 0
for pr in PRIMS:
    if pr["material"] in ("Haare", "Auge"):
        continue
    allP.append(pr["pos"]); allT.append(pr["idx"] + base); base += len(pr["pos"])
allP = np.concatenate(allP); allT = np.concatenate(allT)
bvh = BVHTree.FromPolygons([tuple(B(p)) for p in allP], [tuple(int(i) for i in t) for t in allT], epsilon=0.0)
DIRS = RNG.normal(size=(14, 3)); DIRS /= np.linalg.norm(DIRS, axis=1, keepdims=True)
for pr in PRIMS:
    if pr.get("ao") is False:
        pr["col"] = pr.get("colfix")
        continue
    P, N = pr["pos"], pr["nrm"]
    ao = np.ones(len(P))
    for i in range(len(P)):
        n = N[i]
        o = B(P[i] + n * 0.003)
        hit = 0.0
        for dv in DIRS:
            if dv @ n < 0:
                dv = -dv
            dv2 = dv * 0.6 + n * 0.4
            loc, nn, idx, dist = bvh.ray_cast(o, B(dv2 / np.linalg.norm(dv2)), 0.18)
            if loc is not None:
                hit += 1.0 - dist / 0.18 * 0.6
        ao[i] = 1.0 - 0.75 * hit / len(DIRS)
    pr["col"] = np.stack([ao, np.broadcast_to(pr.get("wear", 0.0), (len(P),)), np.broadcast_to(pr.get("dirt", 0.0), (len(P),)), np.ones(len(P))], 1).astype(float)
print("AO fertig")

# ================= Texturen =================
def hair_texture(size=(512, 1024)):
    W_, H_ = size
    img = np.zeros((H_, W_, 4), np.float32)
    for col in range(4):
        x0 = col * W_ // 4
        for k in range(38):
            x = x0 + 6 + RNG.random() * (W_ // 4 - 12)
            ph = RNG.random() * 6.28
            amp = 1.5 + RNG.random() * 3
            end = H_ * (0.55 + 0.45 * RNG.random())
            grey = RNG.random()
            c = np.array([0.3, 0.285, 0.27]) if grey < 0.45 else (np.array([0.48, 0.47, 0.46]) if grey < 0.8 else np.array([0.19, 0.17, 0.16]))
            c = c * (0.85 + 0.3 * RNG.random())
            wpx = 1.0 + RNG.random() * 1.4
            ys_ = np.arange(int(end))
            xs_ = x + amp * np.sin(ys_ / H_ * 7 + ph) + ys_ / H_ * RNG.normal() * 6
            for yy, xx in zip(ys_, xs_):
                tt = yy / end
                a = (1 - tt ** 3) * 0.95
                lo_, hi_ = int(xx - wpx), int(xx + wpx) + 1
                for xi in range(max(lo_, x0), min(hi_, x0 + W_ // 4)):
                    cov_ = max(0.0, 1 - abs(xi - xx) / wpx)
                    al = a * cov_
                    img[yy, xi, :3] = img[yy, xi, :3] * (1 - al) + c * (0.8 + 0.25 * (1 - tt)) * al
                    img[yy, xi, 3] = max(img[yy, xi, 3], al)
    # Farbe in transparente Bereiche ausdehnen (keine dunklen Säume)
    rgb = img[..., :3]; a = img[..., 3:]
    blur = np.asarray(Image.fromarray((np.clip(rgb, 0, 1) * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(6))).astype(np.float32) / 255
    ab = np.asarray(Image.fromarray((a[..., 0] * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(6))).astype(np.float32)[..., None] / 255
    fill = blur / np.maximum(ab, 1e-3)
    rgb = np.where(a > 0.05, rgb / np.maximum(a, 0.05) * np.minimum(a * 1.5, 1) + fill * (1 - np.minimum(a * 1.5, 1)), fill)
    out = np.concatenate([np.clip(rgb, 0, 1), a], 2)
    return Image.fromarray((out * 255).astype(np.uint8), "RGBA")

G = gltf.GLB()
hair_img = hair_texture()
eye_img = Image.open(mh.MH + "/eyes/materials/brown_eye.png").convert("RGBA")      # Farbe macht shaders/eye.gdshader
la, ln, lo = textures.fabric(512, [0.13, 0.08, 0.05], "leather", 9.0)
sa, sn, so = textures.fabric(512, [0.38, 0.12, 0.1], "wool", 3.0)
ta, tn, to_ = textures.fabric(512, [0.12, 0.11, 0.1], "wool", 5.0)
MATS = {
    "Haut": {"name": "Haut", "pbrMetallicRoughness": {"baseColorTexture": {"index": G.image(jpg(skin_tex["albedo"], 92), "haut_farbe")},
             "metallicFactor": 0.0, "roughnessFactor": 1.0, "metallicRoughnessTexture": {"index": G.image(jpg(skin_tex["orm"]), "haut_orm")}},
             "normalTexture": {"index": G.image(png(skin_tex["normal"]), "haut_normal")}},
    "Auge": {"name": "Auge", "pbrMetallicRoughness": {"baseColorTexture": {"index": G.image(png(eye_img), "auge")}, "metallicFactor": 0.0, "roughnessFactor": 0.05},
             "alphaMode": "MASK", "alphaCutoff": 0.5},
    "Mantel": {"name": "Mantel", "pbrMetallicRoughness": {"baseColorFactor": [0.3, 0.22, 0.16, 1], "metallicFactor": 0.0, "roughnessFactor": 0.9}, "doubleSided": False},
    "Hose": {"name": "Hose", "pbrMetallicRoughness": {"baseColorTexture": {"index": G.image(jpg(ta), "hose_farbe")}, "metallicFactor": 0.0, "roughnessFactor": 1.0,
             "metallicRoughnessTexture": {"index": G.image(jpg(to_), "hose_orm")}}, "normalTexture": {"index": G.image(png(tn), "hose_normal")}},
    "Stiefel": {"name": "Stiefel", "pbrMetallicRoughness": {"baseColorTexture": {"index": G.image(jpg(la), "stiefel_farbe")}, "metallicFactor": 0.0, "roughnessFactor": 1.0,
             "metallicRoughnessTexture": {"index": G.image(jpg(lo), "stiefel_orm")}}, "normalTexture": {"index": G.image(png(ln), "stiefel_normal")}},
    "Leder": {"name": "Leder", "pbrMetallicRoughness": {"baseColorFactor": [0.1, 0.06, 0.04, 1], "metallicFactor": 0.0, "roughnessFactor": 0.55}},
    "Schal": {"name": "Schal", "pbrMetallicRoughness": {"baseColorTexture": {"index": G.image(jpg(sa), "schal_farbe")}, "metallicFactor": 0.0, "roughnessFactor": 1.0,
             "metallicRoughnessTexture": {"index": G.image(jpg(so), "schal_orm")}}, "normalTexture": {"index": G.image(png(sn), "schal_normal")}},
    **{n_: {"name": n_, "pbrMetallicRoughness": {"baseColorFactor": [.4, .35, .3, 1], "metallicFactor": 0.0, "roughnessFactor": 0.8}} for n_ in ("Kragen", "Naht", "Flicken", "Handschuh", "Sohle", "Messing")},
    "Knopf": {"name": "Knopf", "pbrMetallicRoughness": {"baseColorFactor": [0.08, 0.06, 0.05, 1], "metallicFactor": 0.0, "roughnessFactor": 0.3}},
    "Eisen": {"name": "Eisen", "pbrMetallicRoughness": {"baseColorFactor": [0.45, 0.42, 0.38, 1], "metallicFactor": 1.0, "roughnessFactor": 0.45}},
    "Haare": {"name": "Haare", "pbrMetallicRoughness": {"baseColorTexture": {"index": G.image(png(hair_img), "haare")}, "metallicFactor": 0.0, "roughnessFactor": 0.5},
              "alphaMode": "MASK", "alphaCutoff": 0.35, "doubleSided": True},
}
MID = {k: G.material(v) for k, v in MATS.items()}

# ================= Skelett, Netz =================
jnodes = []
for n in order:
    p = PAR[n]
    t = HEAD[n] - (HEAD[p] if p else 0)
    jnodes.append(G.node({"name": n, "translation": t.tolist(), "children": []}))
for n in order:
    if PAR[n]:
        G.j["nodes"][jnodes[BI[PAR[n]]]]["children"].append(jnodes[BI[n]])
ibm = np.zeros((NB0 + NC * NRB, 4, 4))
for i, h_ in enumerate([HEAD[n] for n in order] + list(SKB.reshape(-1, 3))):
    m = np.eye(4); m[:3, 3] = -np.asarray(h_); ibm[i] = m.T
snodes = [G.node({"name": "rock_%d_%d" % (c, r), "translation": (SKB[c, r] - HEAD["root"]).tolist()}) for c in range(NC) for r in range(NRB)]
G.j["nodes"][jnodes[BI["root"]]]["children"] += snodes
root_joint = jnodes[BI["root"]]

groups = {}
for pr in PRIMS:
    n = len(pr["pos"])
    if pr.get("col") is None: pr["col"] = np.tile([1.0, 0, 0, 1], (n, 1))
    w_ = np.asarray(pr["W"], np.float32); pr["W"] = w_ if w_.shape[1] > NB0 else np.hstack([w_, np.zeros((n, NC * NRB), np.float32)])
    if pr.get("uv") is None: pr["uv"] = np.zeros((n, 2))
    if pr.get("tan"): pr["tan"] = tangents(pr["pos"], pr["nrm"], pr["uv"] * np.array([1, -1]), pr["idx"])
    else: pr["tan"] = np.tile([1.0, 0, 0, 1], (n, 1))
    groups.setdefault(pr["material"], []).append(pr)
MERGED = []
for mt, L_ in groups.items():
    o_ = np.cumsum([0] + [len(p["pos"]) for p in L_[:-1]])
    MERGED.append(dict(material=mt, idx=np.concatenate([np.asarray(p["idx"]) + o for p, o in zip(L_, o_)]), **{k: np.concatenate([np.asarray(p[k], float) for p in L_]) for k in ("pos", "nrm", "uv", "W", "col", "tan")}))
prims = []
for pr in MERGED:
    jo, we = top4(pr["W"])
    d = {"pos": pr["pos"], "nrm": pr["nrm"], "uv": pr["uv"], "idx": np.asarray(pr["idx"]), "joints": jo, "weights": we, "material": MID[pr["material"]]}
    d["tan"] = pr["tan"]; d["col"] = pr["col"]
    prims.append(d)
mesh = G.mesh("Filch", prims)
skin_i = G.skin(list(jnodes) + snodes, ibm, root_joint)
G.node({"name": "Skeleton", "children": [root_joint]}, root=True)
G.node({"name": "FilchMesh", "mesh": mesh, "skin": skin_i}, root=True)

import anims
json.dump({"order": order, "par": PAR, "head": {n: HEAD[n].tolist() for n in order}, "tail": {n: TAIL[n].tolist() for n in order}},
          open(os.path.join(HERE, "filch_skel.json"), "w"))
meta = anims.build(G, jnodes, order, BI, HEAD, TAIL, PAR)
os.makedirs(os.path.dirname(OUT), exist_ok=True)
G.save(OUT)
json.dump(meta, open(os.path.join(os.path.dirname(OUT), "filch_anim.json"), "w"))
print("geschrieben:", OUT, "Prims", len(prims), "Vertices", sum(len(p["pos"]) for p in prims), meta)
