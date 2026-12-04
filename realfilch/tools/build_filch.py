# Baut den realistischen Filch als .glb: MakeHuman-Körper (CC0) + eigene Haut, Haare, Mantel, Schuhe
# + Animationen aus Motion-Capture (Bandai Namco Research Motiondataset, CC BY-NC 4.0) und selbst gebaute.
import io, os, sys
import numpy as np
from PIL import Image
import mh, gltf

OUT = sys.argv[1] if len(sys.argv) > 1 else "/home/user/filchtthegame/realfilch/assets/filch.glb"
SCALE = 0.1   # MakeHuman: Dezimeter

# ---------------- Körperform ----------------
V0, VT, F = mh.load_obj()
V = V0.copy()
mh.macro(V, age=0.84, muscle=0.3, weight=0.22)
FACE = {
    "nose/nose-hump-incr": 0.8, "nose/nose-scale-vert-incr": 0.45, "nose/nose-scale-depth-incr": 0.35, "nose/nose-point-down": 0.35,
    "nose/nose-point-width-decr": 0.2, "nose/nose-greek-decr": 0.3, "nose/nose-nostrils-width-decr": 0.2,
    "cheek/l-cheek-volume-decr": 0.7, "cheek/r-cheek-volume-decr": 0.7, "cheek/l-cheek-bones-incr": 0.45, "cheek/r-cheek-bones-incr": 0.45,
    "cheek/l-cheek-inner-decr": 0.4, "cheek/r-cheek-inner-decr": 0.4,
    "eyes/l-eye-bag-incr": 0.8, "eyes/r-eye-bag-incr": 0.8, "eyes/l-eye-eyefold-down": 0.4, "eyes/r-eye-eyefold-down": 0.4,
    "eyes/l-eye-scale-decr": 0.2, "eyes/r-eye-scale-decr": 0.2, "eyes/l-eye-push1-in": 0.3, "eyes/r-eye-push1-in": 0.3,
    "mouth/mouth-lowerlip-volume-decr": 0.5, "mouth/mouth-upperlip-volume-decr": 0.6, "mouth/mouth-angles-down": 0.6,
    "mouth/mouth-laugh-lines-in": 0.6, "mouth/mouth-scale-horiz-incr": 0.15,
    "head/head-age-incr": 1.0, "head/head-fat-decr": 0.5, "head/head-scale-horiz-decr": 0.15, "head/head-oval": 0.4,
    "ears/l-ear-scale-incr": 0.35, "ears/r-ear-scale-incr": 0.35, "ears/l-ear-lobe-incr": 0.6, "ears/r-ear-lobe-incr": 0.6,
    "ears/l-ear-wing-incr": 0.3, "ears/r-ear-wing-incr": 0.3,
    "chin/chin-prominent-incr": 0.3, "chin/chin-width-decr": 0.25, "neck/neck-scale-horiz-decr": 0.35, "neck/neck-scale-depth-decr": 0.2,
    "forehead/forehead-temple-decr": 0.4,
}
for k, w in FACE.items():
    mh.apply(V, k, w)

bones, order = mh.skeleton(V)
BI = {n: i for i, n in enumerate(order)}
Wfull = mh.weights(order, len(V))

floor = V[[i for g, vs, ts in F if g == "body" for i in vs]][:, 1].min()
def to_m(P):
    Q = (P - np.array([0, floor, 0])) * SCALE
    return Q

# ---------------- Hilfen ----------------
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
    t = np.array(tris)
    fn = np.cross(P[t[:, 1]] - P[t[:, 0]], P[t[:, 2]] - P[t[:, 0]])
    for k in range(3):
        np.add.at(N, t[:, k], fn)
    return N / np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-9)

def top4(W):
    idx = np.argsort(-W, axis=1)[:, :4]
    w = np.take_along_axis(W, idx, 1)
    s = w.sum(1, keepdims=True)
    w = np.where(s > 0, w / np.maximum(s, 1e-9), np.array([1, 0, 0, 0]))
    idx = np.where(s > 0, idx, BI["head"])
    return idx.astype(np.uint16), w.astype(np.float32)

def tangents(P, N, UV, T):
    t = np.array(T)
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
    TA /= np.maximum(np.linalg.norm(TA, axis=1, keepdims=True), 1e-9)
    w = np.where((np.cross(N, TA) * BA).sum(1) < 0, -1.0, 1.0)
    return np.concatenate([TA, w[:, None]], 1)

def split_uv(P, N, W, UVsrc, faces):
    # Vertices nach (v, vt) trennen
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
    return vi, uv, tris

def png(img):
    b = io.BytesIO(); img.save(b, "PNG"); return b.getvalue()

G = gltf.GLB()

# ---------------- Skelett (Ruhelage ohne Drehung) ----------------
HEAD = {n: to_m(bones[n]["head"]) for n in order}
TAIL = {n: to_m(bones[n]["tail"]) for n in order}
jnodes = []
for n in order:
    p = bones[n]["parent"]
    t = HEAD[n] - (HEAD[p] if p else 0)
    jnodes.append(G.node({"name": n, "translation": t.tolist(), "children": []}))
for n in order:
    p = bones[n]["parent"]
    if p:
        G.j["nodes"][jnodes[BI[p]]]["children"].append(jnodes[BI[n]])
ibm = np.zeros((len(order), 4, 4))
for i, n in enumerate(order):
    m = np.eye(4); m[:3, 3] = -HEAD[n]
    ibm[i] = m.T  # spaltenweise
root_joint = jnodes[BI["root"]]

np.save("/tmp/filch_skel.npy", {"order": order, "head": HEAD, "tail": TAIL, "parent": {n: bones[n]["parent"] for n in order}}, allow_pickle=True)

PRIMS = []

# ---------------- Körper ----------------
body_faces = [(vs, ts) for g, vs, ts in F if g == "body"]
import textures
Pm = to_m(V)
body_tris_v = [t for t, _ in tri_faces(body_faces)]
Nb = vnormals(Pm, body_tris_v)
vi, uv, tris = split_uv(Pm, Nb, Wfull, VT, body_faces)
import clothes
covered = clothes.covered(Pm, Wfull, order, BI, HEAD)
skin = textures.skin(Pm[vi], Nb[vi], uv, tris, HEAD)
jo, we = top4(Wfull[vi])
tan = tangents(Pm[vi], Nb[vi], uv, tris)
mat_skin = G.material({"name": "Haut", "pbrMetallicRoughness": {"baseColorTexture": {"index": G.image(png(skin["albedo"]), "haut_farbe")},
    "metallicFactor": 0.0, "roughnessFactor": 1.0, "metallicRoughnessTexture": {"index": G.image(png(skin["orm"]), "haut_orm")}},
    "normalTexture": {"index": G.image(png(skin["normal"]), "haut_normal"), "scale": 1.0}})
cov_split = covered[vi]
tris = [t for t in tris if not (cov_split[t[0]] and cov_split[t[1]] and cov_split[t[2]])]   # unter Kleidung verborgen
PRIMS.append({"pos": Pm[vi], "nrm": Nb[vi], "uv": uv, "tan": tan, "idx": np.array(tris), "joints": jo, "weights": we, "material": mat_skin})

# ---------------- Augen ----------------
P, PT, PF, ri, rw = mh.fit_proxy(mh.MH + "/eyes/high-poly/high-poly.mhclo", V)
Pe = to_m(P)
ef = [(vs, ts) for g, vs, ts in PF]
Ne = vnormals(Pe, [t for t, _ in tri_faces(ef)])
evi, euv, etris = split_uv(Pe, Ne, None, PT, ef)
We = np.zeros((len(P), len(order)), np.float32)
left = Pe[:, 0] > 0
We[left, BI["eye.L"]] = 1.0; We[~left, BI["eye.R"]] = 1.0
ejo, ewe = top4(We[evi])
eye_img = Image.open(mh.MH + "/eyes/materials/brown_eye.png").convert("RGBA")
eye_img = textures.age_eye(eye_img)
mat_eye = G.material({"name": "Auge", "pbrMetallicRoughness": {"baseColorTexture": {"index": G.image(png(eye_img), "auge")},
    "metallicFactor": 0.0, "roughnessFactor": 0.08}, "alphaMode": "MASK", "alphaCutoff": 0.5})
PRIMS.append({"pos": Pe[evi], "nrm": Ne[evi], "uv": euv, "idx": np.array(etris), "joints": ejo, "weights": ewe, "material": mat_eye})

# ---------------- Kleidung, Haare ----------------
LM = skin["landmarks"]
for prim in clothes.build(G, Pm, Nb, Wfull, order, BI, HEAD, TAIL, body_faces, VT, LM, dict(top4=top4, vnormals=vnormals, tangents=tangents, png=png, split_uv=split_uv, tri_faces=tri_faces)):
    PRIMS.append(prim)

mesh = G.mesh("Filch", PRIMS)
skin_i = G.skin(jnodes, ibm, root_joint)
arm = G.node({"name": "Skeleton", "children": [root_joint]}, root=True)
G.node({"name": "FilchMesh", "mesh": mesh, "skin": skin_i}, root=True)

# ---------------- Animationen ----------------
import anims
anims.build(G, jnodes, order, BI, HEAD, TAIL)

os.makedirs(os.path.dirname(OUT), exist_ok=True)
G.save(OUT)
print("geschrieben:", OUT, "Knochen", len(order), "Prims", len(PRIMS))
