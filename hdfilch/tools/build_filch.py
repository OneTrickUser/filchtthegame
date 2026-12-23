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
    return scalp_w(p).astype(float) * 0.5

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
Pcol = Pm + Nb * 0.012
body_o = mk_obj("Koerper", Pcol, col_tris)
body_o.modifiers.new("col", "COLLISION")
body_o.collision.thickness_outer = 0.006
body_o.collision.cloth_friction = 6.0

# Schoß: Ringe um beide Beine, vorne geschlitzt
S = 72
ang = np.linspace(0, 2 * np.pi, S, endpoint=False)
dirs = np.stack([np.sin(ang), np.cos(ang)], 1)
legs = used & ~np.isin(DOM, list(FEET | HANDS | HEADSET))
NR = 26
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
    rad = sup0 + 0.02 + 0.07 * t ** 1.3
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
st.vertex_group_mass = "pin"
st.pin_stiffness = 1.0
cs = cm.collision_settings
cs.distance_min = 0.006
cs.use_self_collision = True
cs.self_distance_min = 0.004
cs.collision_quality = 4
SC.frame_start = 1; SC.frame_end = 90
cm.point_cache.frame_end = 90
for f in range(1, 91):
    SC.frame_set(f)
dg = bpy.context.evaluated_depsgraph_get()
ev = sk.evaluated_get(dg).to_mesh()
skirt_P = np.array([Bi(v.co) for v in ev.vertices])
sk.evaluated_get(dg).to_mesh_clear()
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
skin_tex = textures.skin(Pm[vi], Nb[vi], uv, tris.tolist(), HEAD, 2048, hair=hair_tint)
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

# ================= Mantel oben =================
is_foot = np.isin(DOM, list(FEET))
lowerarm = np.isin(DOM, ["lowerarm01.L", "lowerarm01.R", "lowerarm02.L", "lowerarm02.R"])
up_sel = cov & used & ~is_foot & (Pm[:, 1] > y_cut - 0.06)
# Ärmel enden 3 cm vor dem Handgelenk
for side in ("L", "R"):
    a = HEAD["lowerarm02." + side]; b = HEAD["wrist." + side]
    ax = (b - a) / np.linalg.norm(b - a)
    up_sel &= ~(((Pm - b) @ ax > -0.03) & np.isin(DOM, list(desc("lowerarm01." + side))))
uf = [(vs, ts) for vs, ts in body_faces if all(up_sel[v] for v in vs)]
cvi, cuv, ctris = split_uv(VT, uf)
off = np.full(len(Pm), 0.014)
off[lowerarm] = 0.02
belly = (Pm[:, 1] < HEAD["spine03"][1]) & (Pm[:, 1] > y_cut - 0.1) & ~lowerarm & ~np.isin(DOM, list(desc("upperarm01.L") | desc("upperarm01.R")))
off[belly] = 0.022
Pc = Pm[cvi] + Nb[cvi] * off[cvi][:, None]
# Körperdetails glätten (Brust, Rippen), Nähte zusammenhalten
weld = {}
for j, v in enumerate(cvi):
    weld.setdefault(v, []).append(j)
uniq = np.array(sorted(weld)); remap = {v: k for k, v in enumerate(uniq)}
Pu = np.array([Pc[weld[v][0]] for v in uniq])
Tu = np.array([[remap[cvi[i]] for i in t] for t in ctris])
Pu = laplace(Pu, Tu, 6, 0.45)
# nicht in den Körper einsinken
Bu = Pm[uniq]; Nu = Nb[uniq]
d = ((Pu - Bu) * Nu).sum(1)
Pu += Nu * np.maximum(0, off[uniq] * 0.8 - d)[:, None]
Pc = Pu[[remap[v] for v in cvi]]
pos, nrm, uvs, T, src = solidify(Pc, ctris, cuv * 7.0, 0.004)
PRIMS.append(dict(pos=pos, nrm=nrm, uv=uvs, idx=T, W=Wfull[cvi][src], material="Mantel", tan=True))

# ================= Mantelschoß =================
skirt_P = laplace(skirt_P, skirt_tris, 1, 0.3)
t_row = skirt_rows / (NR - 1)
suv = np.stack([skirt_cols / S * 7.5 * 1.25, t_row * (y_cut - y_hem) * 7.0 * 1.7], 1)
Ws = np.zeros((len(skirt_P), len(order)), np.float32)
wl = np.clip(0.5 + (skirt_P[:, 0] - center0[0]) / 0.18, 0, 1)
legw = 0.75 * t_row ** 1.1
upf = 1 - 0.4 * t_row
Ws[:, BI["root"]] = 1 - legw
Ws[:, BI["upperleg01.L"]] = legw * wl * upf
Ws[:, BI["upperleg01.R"]] = legw * (1 - wl) * upf
Ws[:, BI["lowerleg01.L"]] = legw * wl * (1 - upf)
Ws[:, BI["lowerleg01.R"]] = legw * (1 - wl) * (1 - upf)
pos, nrm, uvs, T, src = solidify(skirt_P, skirt_tris, suv, 0.005)
PRIMS.append(dict(pos=pos, nrm=nrm, uv=uvs, idx=T, W=Ws[src], material="Mantel", tan=True))

# ================= Ringförmige Teile (Gürtel, Kragen, Aufschläge) =================
def ring_part(rings, Wr, material, uvscale=(6.0, 1.0), closed=True, solid=0.0):
    R, Sx, _ = rings.shape
    P = rings.reshape(-1, 3)
    T = []
    for r in range(R - 1):
        for s in range(Sx if closed else Sx - 1):
            a = r * Sx + s; b = r * Sx + (s + 1) % Sx; c = (r + 1) * Sx + s; d = (r + 1) * Sx + (s + 1) % Sx
            T += [[a, c, b], [b, c, d]]
    T = np.array(T)
    uv = np.stack([np.tile(np.arange(Sx) / Sx, R) * uvscale[0], np.repeat(np.linspace(0, 1, R), Sx) * uvscale[1]], 1)
    Wf = np.repeat(Wr, Sx, 0) if Wr.shape[0] == R else Wr
    if solid > 0:
        pos, nrm, uvs, TT, src = solidify(P, T, uv, solid)
        PRIMS.append(dict(pos=pos, nrm=nrm, uv=uvs, idx=TT, W=Wf[src], material=material, tan=True))
    else:
        PRIMS.append(dict(pos=P, nrm=vnormals(P, T), uv=uv, idx=T, W=Wf, material=material, tan=True))

def support_ring(sel, y, c=None, S=72):
    a = np.linspace(0, 2 * np.pi, S, endpoint=False)
    dd = np.stack([np.sin(a), np.cos(a)], 1)
    pts = Pm[sel & (np.abs(Pm[:, 1] - y) < 0.025)]
    if c is None:
        c = pts[:, [0, 2]].mean(0)
    sup = ((pts[:, [0, 2]] - c) @ dd.T).max(0)
    for _ in range(4):
        sup = np.maximum(sup, (np.roll(sup, 1) + np.roll(sup, -1)) * 0.5)
    return c, sup, dd

# Gürtel über der Naht
trunk = used & ~np.isin(DOM, list(HANDS | HEADSET | FEET)) & ~np.isin(DOM, list(desc("upperarm01.L") | desc("upperarm01.R")))
c_b, sup_b, dd = support_ring(trunk, y_cut + 0.03)
skirt_top = skirt_P[skirt_rows <= 2]
rel = skirt_top[:, [0, 2]] - c_b
sup_s = (rel @ dd.T).max(0)
sup_b = np.maximum(sup_b + 0.026, sup_s + 0.006)
rings = np.array([[[c_b[0] + dd[s, 0] * (sup_b[s] + e), y_cut + 0.03 + h, c_b[1] + dd[s, 1] * (sup_b[s] + e)] for s in range(72)]
                  for h, e in ((-0.024, 0.0), (-0.022, 0.003), (0.022, 0.003), (0.024, 0.0))])
Wb = np.zeros((4, len(order)), np.float32); Wb[:, BI["spine05"] if "spine05" in BI else BI["root"]] = 0.5; Wb[:, BI["root"]] += 0.5
ring_part(rings, Wb, "Leder", (10.0, 0.6))
belt_front = np.array([c_b[0] + dd[0, 0] * sup_b[0], y_cut + 0.03, c_b[1] + dd[0, 1] * sup_b[0]])
belt_right = np.array([c_b[0] + dd[54, 0] * sup_b[54], y_cut + 0.03, c_b[1] + dd[54, 1] * sup_b[54]])

# Schließe + Schlüsselbund (Eisen)
def box_mesh(c, sx, sy, sz, rot=np.eye(3)):
    q = np.array([[x, y, z] for x in (-1, 1) for y in (-1, 1) for z in (-1, 1)]) * np.array([sx, sy, sz]) / 2
    q = q @ rot.T + c
    F6 = [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)]
    P, N, T = [], [], []
    for f in F6:
        k = len(P)
        P += [q[i] for i in f]
        n = np.cross(q[f[1]] - q[f[0]], q[f[2]] - q[f[0]]); n /= np.linalg.norm(n)
        N += [n] * 4
        T += [[k, k + 2, k + 1], [k, k + 3, k + 2]]
    return np.array(P), np.array(N), np.array(T)

def torus_mesh(c, R, r, axis_u, axis_v, nu=20, nv=8):
    P, N, T = [], [], []
    w = np.cross(axis_u, axis_v)
    for i in range(nu):
        a = 2 * np.pi * i / nu
        cen = c + (np.cos(a) * axis_u + np.sin(a) * axis_v) * R
        rd = np.cos(a) * axis_u + np.sin(a) * axis_v
        for j in range(nv):
            b = 2 * np.pi * j / nv
            n = np.cos(b) * rd + np.sin(b) * w
            P.append(cen + n * r); N.append(n)
    for i in range(nu):
        for j in range(nv):
            a = i * nv + j; b2 = ((i + 1) % nu) * nv + j; c2 = ((i + 1) % nu) * nv + (j + 1) % nv; d = i * nv + (j + 1) % nv
            T += [[a, b2, c2], [a, c2, d]]
    return np.array(P), np.array(N), np.array(T)

metal = []
def add_metal(P, N, T, bone_w):
    metal.append((P, N, T, np.repeat(bone_w[None], len(P), 0)))
Wroot = np.zeros(len(order), np.float32); Wroot[BI["root"]] = 1.0
fwd = np.array([0, 0, 1.0])
P_, N_, T_ = box_mesh(belt_front + fwd * 0.006, 0.05, 0.042, 0.008)
add_metal(P_, N_, T_, Wroot)
# Ring an der rechten Hüfte, Schlüssel hängen daran
out_r = (belt_right - np.array([c_b[0], belt_right[1], c_b[1]])); out_r /= np.linalg.norm(out_r)
kc = belt_right + out_r * 0.012 - np.array([0, 0.045, 0])
P_, N_, T_ = torus_mesh(kc, 0.025, 0.0028, np.array([0, 1.0, 0]), np.cross(out_r, [0, 1.0, 0]))
add_metal(P_, N_, T_, Wroot)
tang = np.cross([0, 1.0, 0], out_r)
for k in range(5):
    a = -0.9 + k * 0.45
    p0 = kc + (np.cos(a + np.pi) * np.array([0, 1.0, 0]) + np.sin(a) * tang) * 0.025
    dirk = np.array([0, -1.0, 0]) * 0.8 + tang * np.sin(a) * 0.6
    dirk /= np.linalg.norm(dirk)
    L = 0.055 + 0.015 * (k % 2)
    side = np.cross(dirk, out_r)
    rot = np.stack([side, dirk, out_r], 1)
    P_, N_, T_ = box_mesh(p0 + dirk * L * 0.5, 0.005, L, 0.002, rot)
    add_metal(P_, N_, T_, Wroot)
    P_, N_, T_ = torus_mesh(p0 + dirk * 0.006, 0.007, 0.0018, dirk, side, 12, 6)
    add_metal(P_, N_, T_, Wroot)
    P_, N_, T_ = box_mesh(p0 + dirk * (L - 0.008) + side * 0.006, 0.012, 0.006, 0.002, rot)
    add_metal(P_, N_, T_, Wroot)

# Kragen (hochgestellt, leicht ausgestellt), vorne offen
ny = neck_y + 0.004
neck_sel = used & np.isin(DOM, list(HEADSET) + ["spine01", "clavicle.L", "clavicle.R"])
c_n, sup_n, dd = support_ring(neck_sel, ny)
rings, wr = [], []
for k, h in enumerate(np.linspace(-0.04, 0.028, 7)):
    t = k / 6
    r = sup_n + 0.016 + 0.01 * t
    open_ = np.clip((np.cos(np.linspace(0, 2 * np.pi, 72, endpoint=False)) - 0.75) / 0.25, 0, 1)
    ring = np.stack([c_n[0] + dd[:, 0] * r, np.full(72, ny + h) - open_ * 0.04 * t, c_n[1] + dd[:, 1] * r], 1)
    rings.append(ring)
    w = np.zeros(len(order), np.float32); w[BI["spine01"]] = 1 - 0.6 * t; w[BI["neck01"]] = 0.6 * t
    wr.append(w)
rings = np.array(rings)
# vorne aufschneiden
Sx = 72
keep_cols = [s for s in range(Sx) if not (s < 4 or s > Sx - 5)]
rings = rings[:, keep_cols[len(keep_cols) // 2:] + keep_cols[:len(keep_cols) // 2]]
ring_part(rings, np.array(wr), "Mantel", (5.0, 0.6), closed=False, solid=0.004)

# Schal: dicker Wulst um den Hals + ein Ende hängt vorne links herab
rings, wr = [], []
for k, h in enumerate(np.linspace(-0.035, 0.03, 6)):
    t = k / 5
    bulge = np.sin(t * np.pi)
    r = sup_n + 0.03 + 0.022 * bulge
    noise = 0.004 * np.sin(np.linspace(0, 2 * np.pi, 72, endpoint=False) * 5 + k)
    ring = np.stack([c_n[0] + dd[:, 0] * (r + noise), np.full(72, ny + h + 0.012), c_n[1] + dd[:, 1] * (r + noise)], 1)
    rings.append(ring)
    w = np.zeros(len(order), np.float32); w[BI["spine01"]] = 0.7 - 0.4 * t; w[BI["neck01"]] = 0.3 + 0.4 * t
    wr.append(w)
ring_part(np.array(rings), np.array(wr), "Schal", (8.0, 1.0))
PRIMS[-1]["ao"] = False
# hängendes Ende: Streifen über die Brust (dem Mantel folgend)
chest_sel = up_sel
start = np.array([c_n[0] + 0.04, ny - 0.01, c_n[1] + sup_n[0] + 0.035])
path = [start]
p = start.copy()
for k in range(16):
    p = p + np.array([0.003, -0.026, 0])
    # auf Mantelfläche + 1 cm legen
    dists = np.linalg.norm(Pc - p, axis=1)
    j = np.argmin(dists)
    nrm_c = vnormals(Pc, ctris)[j] if k == 0 else nrm_c
    p = p + (((Pc[j] - p) @ np.array([0, 0, 1.0])) + 0.016) * np.array([0, 0, 1.0])
    path.append(p.copy())
path = np.array(path)
wid = 0.085
Lp = len(path)
strip = np.array([[q + np.array([-wid / 2, 0, 0]), q + np.array([wid / 2, 0, 0])] for q in path])
# leichte Wölbung
strip[:, 0, 2] -= 0.006; strip[:, 1, 2] -= 0.006
rings = np.transpose(strip, (0, 1, 2))
Wst = weights_near(path)
Wst2 = np.repeat(Wst, 2, 0)
rp = rings.reshape(-1, 3)
Tst = []
for r in range(Lp - 1):
    a = r * 2
    Tst += [[a, a + 2, a + 1], [a + 1, a + 2, a + 3]]
Tst = np.array(Tst)
uvst = np.stack([np.tile([0, 1.0], Lp), np.repeat(np.linspace(0, 4, Lp), 2)], 1)
pos, nrm, uvs, T, src = solidify(rp, Tst, uvst, 0.008)
# Fransen am Ende
PRIMS.append(dict(pos=pos, nrm=nrm, uv=uvs, idx=T, W=Wst2[src], material="Schal", tan=True))
fr_P, fr_T, fr_W = [], [], []
for k in range(9):
    x = -wid / 2 + wid * (k + 0.5) / 9
    base = path[-1] + np.array([x, 0, 0.002])
    P_, N_, T_ = box_mesh(base + np.array([0, -0.022, 0]), 0.004, 0.044, 0.004)
    fr_T.append(T_ + sum(len(q) for q in fr_P)); fr_P.append(P_)
P_ = np.concatenate(fr_P)
PRIMS.append(dict(pos=P_, nrm=vnormals(P_, np.concatenate(fr_T)), uv=np.zeros((len(P_), 2)), idx=np.concatenate(fr_T),
                  W=np.repeat(Wst[-1:], len(P_), 0), material="Schal", tan=True))

# Ärmelaufschläge
for side in ("L", "R"):
    a = HEAD["lowerarm02." + side]; b = HEAD["wrist." + side]
    ax = (b - a) / np.linalg.norm(b - a)
    ref = np.array([0, 1.0, 0]) if abs(ax[1]) < 0.9 else np.array([1.0, 0, 0])
    e1 = np.cross(ax, ref); e1 /= np.linalg.norm(e1); e2 = np.cross(ax, e1)
    near = (np.abs((Pm - b) @ ax + 0.04) < 0.02) & lowerarm
    relp = Pm[near] - b
    rr = np.sqrt(((relp @ e1) ** 2 + (relp @ e2) ** 2)).max() + 0.025
    aa = np.linspace(0, 2 * np.pi, 40, endpoint=False)
    rings = []
    for k, s in enumerate(np.linspace(-0.1, -0.03, 5)):
        rad = rr + (0.005 if k in (1, 2, 3) else 0.0)
        rings.append(b + ax * s + (np.outer(np.cos(aa), e1) + np.outer(np.sin(aa), e2)) * rad)
    w = np.zeros(len(order), np.float32); w[BI["lowerarm02." + side]] = 1.0
    ring_part(np.array(rings), np.repeat(w[None], 5, 0), "Mantel", (3.0, 0.5))

# Knöpfe (dunkles Horn)
btn = []
Ncu = vnormals(Pc, ctris)
for y in np.linspace(HEAD["spine01"][1] - 0.02, y_cut + 0.08, 5):
    cand = np.where((np.abs(Pc[:, 0]) < 0.015) & (np.abs(Pc[:, 1] - y) < 0.02) & (Ncu[:, 2] > 0.5))[0]
    if len(cand) == 0:
        continue
    j = cand[np.argmax(Pc[cand, 2])]
    c0 = Pc[j] + Ncu[j] * 0.003
    P_, N_, T_ = torus_mesh(c0, 0.007, 0.0035, np.array([1.0, 0, 0]), np.array([0, 1.0, 0]), 14, 6)
    btn.append((P_, N_, T_, np.repeat(Wfull[cvi[j]][None], len(P_), 0)))
for name, lst in (("Knopf", btn), ("Eisen", metal)):
    if not lst:
        continue
    Ps, Ns, Ts, Ws_ = [], [], [], []
    base = 0
    for P_, N_, T_, W_ in lst:
        Ps.append(P_); Ns.append(N_); Ts.append(T_ + base); Ws_.append(W_); base += len(P_)
    PRIMS.append(dict(pos=np.concatenate(Ps), nrm=np.concatenate(Ns), uv=np.zeros((base, 2)), idx=np.concatenate(Ts),
                      W=np.concatenate(Ws_), material=name))

# ================= Hose + Stiefel =================
trou_sel = cov & used & ~is_foot & (Pm[:, 1] < y_hem + 0.1)
tf = [(vs, ts) for vs, ts in body_faces if all(trou_sel[v] for v in vs)]
tvi, tuv, ttris = split_uv(VT, tf)
ft = np.clip((ankle_y + 0.12 - Pm[tvi][:, 1]) / 0.1, 0, 1)
Pt = Pm[tvi] + Nb[tvi] * (0.012 + 0.012 * ft)[:, None]
PRIMS.append(dict(pos=Pt, nrm=Nb[tvi], uv=tuv * 7.0, idx=ttris, W=Wfull[tvi], material="Hose", tan=True))
boot_sel = used & (is_foot | (cov & (Pm[:, 1] < ankle_y + 0.07)))
bf = [(vs, ts) for vs, ts in body_faces if all(boot_sel[v] for v in vs)]
bvi, buv, btris = split_uv(VT, bf)
Pbt = Pm[bvi] + Nb[bvi] * 0.01
Pbt[:, 1] = np.maximum(Pbt[:, 1], 0.0)
# Sohle: unterste Punkte flach + etwas breiter
low = Pbt[:, 1] < 0.02
Pbt[low, 1] = 0.0
PRIMS.append(dict(pos=Pbt, nrm=vnormals(Pbt, btris), uv=buv * 5.0, idx=btris, W=Wfull[bvi], material="Stiefel", tan=True))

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

hv = Pm[is_head & (Pm[:, 1] > eye_y - 0.03)]
def push_out(p, margin):
    dd_ = hv - p
    i = np.argmin((dd_ * dd_).sum(1))
    o = p - head_c; oq = hv[i] - head_c
    lo, lq = np.linalg.norm(o), np.linalg.norm(oq)
    if lo < lq + margin:
        p = head_c + o / max(lo, 1e-6) * (lq + margin)
    return p

def grow(r, length, layer):
    n = r - head_c; n /= np.linalg.norm(n)
    d = n * 0.5 + np.array([0, -0.55, -0.3]) + np.array([np.sign(r[0]) * 0.1, 0, 0])
    d /= np.linalg.norm(d)
    pts = [r + n * 0.002]
    p = pts[0].copy()
    seg = 0.014
    for k in range(int(length / seg)):
        d = d + np.array([0, -0.25, -0.03]) + RNG.normal(size=3) * 0.05
        d /= np.linalg.norm(d)
        p = p + d * seg
        p = push_out(p, 0.004 + layer * 0.006)
        # Ohren frei lassen
        if p[2] > eye_z - 0.05 and abs(p[0]) < ear_x + 0.018 + layer * 0.004 and p[1] < top - 0.03:
            p[0] = np.sign(p[0] if abs(p[0]) > 1e-4 else 1.0) * (ear_x + 0.018 + layer * 0.004)
        # über Kragen/Schal legen (Radius je Richtung), endet knapp darunter
        if p[1] < ny + 0.05:
            o = np.array([p[0] - c_n[0], p[2] - c_n[1]])
            lo = np.linalg.norm(o)
            a_ = math.atan2(o[0], o[1]) % (2 * math.pi)
            rc = sup_n[int(a_ / (2 * math.pi) * 72) % 72] + 0.04 + layer * 0.004
            if lo < rc:
                k_ = 0.5
                p[0] += (c_n[0] + o[0] / max(lo, 1e-6) * rc - p[0]) * k_
                p[2] += (c_n[1] + o[1] / max(lo, 1e-6) * rc - p[2]) * k_
        if p[1] < ny - 0.02:
            break
        pts.append(p.copy())
    return np.array(pts)

cards = []
roots = sample_faces(scalp_w, 480)
for k, r in enumerate(roots):
    layer = k % 3
    L = 0.13 + 0.08 * RNG.random()
    if r[1] > top - 0.07:
        L *= 0.55
    path = grow(r, L, layer)
    if len(path) >= 3:
        cards.append((path, 0.008 + 0.006 * RNG.random(), RNG.random()))
# einzelne dünne Strähnen über der Glatze (zurückgekämmt)
for k in range(26):
    x = RNG.normal() * 0.025
    r = np.array([x, top - 0.003, eye_z - 0.02 + RNG.random() * 0.04])
    pts = [r]
    p = r.copy()
    for s in range(12):
        p = p + np.array([x * 0.08, 0, -0.016])
        p = push_out(p, 0.002)
        pts.append(p.copy())
    cards.append((np.array(pts), 0.006, RNG.random()))

hp, hn, hu, ht, hw_ = [], [], [], [], []
base = 0
for path, w0, var in cards:
    n = len(path)
    tg = np.gradient(path, axis=0); tg /= np.maximum(np.linalg.norm(tg, axis=1, keepdims=True), 1e-9)
    outv = path - head_c; outv /= np.maximum(np.linalg.norm(outv, axis=1, keepdims=True), 1e-9)
    side = np.cross(tg, outv); side /= np.maximum(np.linalg.norm(side, axis=1, keepdims=True), 1e-9)
    t = np.linspace(0, 1, n)
    w = w0 * (1 - 0.45 * t)
    Lft = path - side * w[:, None] * 0.5; Rgt = path + side * w[:, None] * 0.5
    vv = np.empty((2 * n, 3)); vv[0::2] = Lft; vv[1::2] = Rgt
    nn = np.repeat(outv, 2, 0)
    col = int(var * 4) % 4
    u0 = col * 0.25
    uvv = np.stack([np.tile([u0, u0 + 0.25], n), np.repeat(t, 2)], 1)
    hp.append(vv); hn.append(nn); hu.append(uvv)
    for i in range(n - 1):
        a = base + 2 * i
        ht += [[a, a + 2, a + 1], [a + 1, a + 2, a + 3]]
    base += 2 * n
hp = np.concatenate(hp); hn = np.concatenate(hn); hu = np.concatenate(hu); ht = np.array(ht)
Wh = np.zeros((len(hp), len(order)), np.float32)
Wh[:, BI["head"]] = 1.0
# lange Spitzen leicht an den Nacken binden, damit sie beim Kopfdrehen nicht durch den Kragen gehen
low_h = np.clip((head_c[1] - 0.06 - hp[:, 1]) / 0.08, 0, 0.6)
Wh[:, BI["head"]] -= low_h; Wh[:, BI["neck01"]] += low_h
PRIMS.append(dict(pos=hp, nrm=hn, uv=hu, idx=ht, W=Wh, material="Haare", ao=False))

# Augenbrauen (buschig, grau) als kleine Karten
bp_, bn_, bu_, bt_ = [], [], [], []
base = 0
for sx in (1.0, -1.0):
    e = eyeL if sx > 0 else eyeR
    for k in range(70):
        t = RNG.random()
        x = e[0] + sx * (-0.02 + 0.045 * t)
        y = e[1] + 0.018 + 0.006 * np.sin(t * np.pi) + RNG.normal() * 0.002
        cand = np.where((np.abs(Pm[:, 0] - x) < 0.004) & (np.abs(Pm[:, 1] - y) < 0.004) & (Pm[:, 2] > e[2]) & is_head)[0]
        if len(cand) == 0:
            continue
        v = cand[np.argmax(Pm[cand, 2])]
        r0 = Pm[v] + Nb[v] * 0.0008
        d = np.array([sx * 0.85, 0.25 + RNG.normal() * 0.3, 0.0]); d -= Nb[v] * (d @ Nb[v]); d /= np.linalg.norm(d)
        L = 0.008 + 0.008 * RNG.random()
        sd = np.cross(d, Nb[v]); sd /= np.linalg.norm(sd)
        q = [r0 - sd * 0.0015, r0 + sd * 0.0015, r0 + d * L + Nb[v] * 0.002 - sd * 0.001, r0 + d * L + Nb[v] * 0.002 + sd * 0.001]
        bp_ += q; bn_ += [Nb[v]] * 4
        u0 = 0.25 * (k % 4)
        bu_ += [[u0, 0], [u0 + 0.25, 0], [u0, 0.6], [u0 + 0.25, 0.6]]
        bt_ += [[base, base + 2, base + 1], [base + 1, base + 2, base + 3]]
        base += 4
bp_ = np.array(bp_)
Wbr = np.zeros((len(bp_), len(order)), np.float32); Wbr[:, BI["head"]] = 1.0
PRIMS.append(dict(pos=bp_, nrm=np.array(bn_), uv=np.array(bu_, float), idx=np.array(bt_), W=Wbr, material="Haare", ao=False))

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
        pr["col"] = None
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
    pr["col"] = np.concatenate([np.repeat(ao[:, None], 3, 1), np.ones((len(P), 1))], 1)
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
eye_img = textures.age_eye(Image.open(mh.MH + "/eyes/materials/brown_eye.png").convert("RGBA"))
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
ibm = np.zeros((len(order), 4, 4))
for i, n in enumerate(order):
    m = np.eye(4); m[:3, 3] = -HEAD[n]; ibm[i] = m.T
root_joint = jnodes[BI["root"]]

prims = []
for pr in PRIMS:
    jo, we = top4(pr["W"])
    d = {"pos": pr["pos"], "nrm": pr["nrm"], "uv": pr["uv"], "idx": np.asarray(pr["idx"]), "joints": jo, "weights": we, "material": MID[pr["material"]]}
    if pr.get("tan"):
        d["tan"] = tangents(pr["pos"], pr["nrm"], pr["uv"] * np.array([1, -1]), pr["idx"])
    if pr.get("col") is not None:
        d["col"] = pr["col"]
    prims.append(d)
mesh = G.mesh("Filch", prims)
skin_i = G.skin(jnodes, ibm, root_joint)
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
