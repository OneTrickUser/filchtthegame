# HD-Leute: Schüler, Lehrer, Eltern … aus dem MakeHuman-Grundnetz (CC0) mit eigener Kleidung (Roben mit Stoffsimulation), Haarkarten, Bärten, Hüten.
#   bvenv/bin/python tools/build_people.py g_snape s0 …     (ohne Namen: alle)
# Ergebnis: assets/leute/<name>.glb (nur Form + schlankes Skelett) und leute.json (Farben). Haut-/Haartexturen sind für alle gemeinsam (people_tex.py).
import os, sys, math, json, hashlib, pickle
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [HERE, os.path.join(HERE, "..", "..", "hdfilch", "tools")]
import mh, gltf, textures, anims, bvh as BVH
import bpy
from mathutils import Vector
from mathutils.bvhtree import BVHTree
from mathutils.kdtree import KDTree
OUT = os.path.join(HERE, "..", "assets", "leute"); CACHE = os.path.join(HERE, ".cache"); os.makedirs(OUT, exist_ok=True); os.makedirs(CACHE, exist_ok=True)
X, Y, Z = np.eye(3); SC = bpy.context.scene
V0, VT, F = mh.load_obj(); BODY = [(vs, ts) for g, vs, ts in F if g == "body"]
nz = lambda v: np.asarray(v, float) / max(np.linalg.norm(v), 1e-9)
sst = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((np.asarray(x, float) - a) / (b - a), 0, 1))
def tri(faces):
    o = []
    for vs, ts in faces:
        o.append((vs[:3], ts[:3]))
        if len(vs) == 4: o.append(([vs[0], vs[2], vs[3]], [ts[0], ts[2], ts[3]]))
    return o
BT = np.array([v for v, _ in tri(BODY)]); USED = np.zeros(len(V0), bool); USED[BT.ravel()] = True
KEEP = ["root", "spine05", "spine04", "spine03", "spine02", "spine01", "neck01", "neck02", "neck03", "head", "jaw"] + [n + s for s in (".L", ".R") for n in (
    "eye", "clavicle", "shoulder01", "upperarm01", "upperarm02", "lowerarm01", "lowerarm02", "wrist", "pelvis", "upperleg01", "upperleg02", "lowerleg01", "lowerleg02", "foot", "toe1-1",
    "finger1-1", "finger1-2", "finger2-1", "finger2-2", "finger3-1", "finger3-2", "finger4-1", "finger4-2", "finger5-1", "finger5-2")]
def macro(V, sex, age, mu, we):
    tr = lambda v: {"min": max(0, .5 - v) / .5, "average": 1 - abs(v - .5) / .5, "max": max(0, v - .5) / .5}
    ag = {"young": (1 - age) / .5, "old": (age - .5) / .5} if age >= .5 else {"child": (.5 - age) / .5, "young": age / .5}
    for a, wa in ag.items():
        for m, wm in tr(mu).items():
            for w, ww in tr(we).items(): mh.apply(V, f"macrodetails/universal-{sex}-{a}-{m}muscle-{w}weight", wa * wm * ww)
        mh.apply(V, f"macrodetails/caucasian-{sex}-{a}", wa)
def vnorm(P, T):
    N = np.zeros_like(P); fn = np.cross(P[T[:, 1]] - P[T[:, 0]], P[T[:, 2]] - P[T[:, 0]])
    for k in range(3): np.add.at(N, T[:, k], fn)
    return N / np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-9)
def weldn(P, T):
    key = np.unique(np.round(P, 6), axis=0, return_inverse=True)[1].reshape(-1); N = np.zeros((key.max() + 1, 3)); fn = np.cross(P[T[:, 1]] - P[T[:, 0]], P[T[:, 2]] - P[T[:, 0]])
    for k in range(3): np.add.at(N, key[T[:, k]], fn)
    N = N[key]; return N / np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-12)
def laplace(P, T, it, lam=.5, fix=None):
    E_ = np.unique(np.sort(np.concatenate([T[:, [0, 1]], T[:, [1, 2]], T[:, [2, 0]]]), 1), axis=0); d = np.zeros(len(P)); np.add.at(d, E_.ravel(), 1); d = np.maximum(d, 1)[:, None]; P = P.copy()
    for _ in range(it):
        S = np.zeros_like(P); np.add.at(S, E_[:, 0], P[E_[:, 1]]); np.add.at(S, E_[:, 1], P[E_[:, 0]]); D = lam * (S / d - P)
        if fix is not None: D[fix] = 0
        P += D
    return P
def rim_edges(T):
    e = np.concatenate([T[:, [0, 1]], T[:, [1, 2]], T[:, [2, 0]]]); u, i, c = np.unique(np.sort(e, 1), axis=0, return_index=True, return_counts=True); return e[i[c == 1]]
def split(faces):
    key, vl, tl = {}, [], []
    for vs, ts in tri(faces):
        t = []
        for v, u in zip(vs, ts):
            if (v, u) not in key: key[(v, u)] = len(vl); vl.append((v, u))
            t.append(key[(v, u)])
        tl.append(t)
    vi = np.array([v for v, _ in vl]); uv = VT[[u for _, u in vl]].copy(); uv[:, 1] = 1 - uv[:, 1]; return vi, uv, np.array(tl)
def B_(p): return Vector((p[0], -p[2], p[1]))
bvh = lambda P, T: BVHTree.FromPolygons([tuple(p) for p in P], [tuple(int(i) for i in t) for t in T])
def cached(name, key, fn):
    f = os.path.join(CACHE, name + "_" + hashlib.sha1(pickle.dumps(key)).hexdigest()[:16] + ".pkl")
    if os.path.exists(f): return pickle.load(open(f, "rb"))
    r = fn(); pickle.dump(r, open(f, "wb")); return r
def cloth(P, Q, pin, cP, cT, frames=36, bend=.9):
    def go():
        for o in list(bpy.data.objects): bpy.data.objects.remove(o, do_unlink=True)
        def mk(n, p, f): me = bpy.data.meshes.new(n); me.from_pydata([tuple(B_(q)) for q in p], [], [tuple(int(i) for i in t) for t in f]); o = bpy.data.objects.new(n, me); SC.collection.objects.link(o); return o
        c = mk("k", cP, cT); c.modifiers.new("c", "COLLISION"); c.collision.thickness_outer = .005; c.collision.cloth_friction = 6
        o = mk("s", P, Q); vg = o.vertex_groups.new(name="pin")
        for i in np.where(pin)[0]: vg.add([int(i)], 1.0, "REPLACE")
        m = o.modifiers.new("cloth", "CLOTH"); s = m.settings; s.quality = 6; s.mass = .45; s.tension_stiffness = s.compression_stiffness = 22; s.shear_stiffness = 9; s.bending_stiffness = bend; s.air_damping = 2.2; s.shrink_min = -.03; s.vertex_group_mass = "pin"
        k = m.collision_settings; k.distance_min = .006; k.use_self_collision = False; k.collision_quality = 3; SC.frame_start = 1; SC.frame_end = frames; m.point_cache.frame_end = frames
        for f in range(1, frames + 1): SC.frame_set(f)
        e = o.evaluated_get(bpy.context.evaluated_depsgraph_get()); me = e.to_mesh(); return np.array([[v.co.x, v.co.z, -v.co.y] for v in me.vertices])
    return cached("robe", (P, Q, pin, cP, frames, bend, "v3"), go)

def hautfleck(P, uv, s):      # gleichmäßig helle Stelle der Hauttextur, weit weg vom Rand der UV-Inseln
    from PIL import Image
    b = np.asarray(Image.open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets/leute/haut_farbe.jpg")).convert("L").resize((512, 512))).astype(float); best = (-1e9, None)
    for i in np.where((P[:, 1] < s.waist) & (P[:, 1] > s.knee))[0][::7]:
        x, y = uv[i] * 511; x, y = int(x), int(y)
        for yy, f in ((y, 0), (511 - y, 1)):
            if f == FLIPV and 14 < x < 497 and 14 < yy < 497: q = b[yy - 14:yy + 15, x - 14:x + 15]; w = q.min() - q.std() * 2; best = max(best, (w, i))
    return uv[best[1]]
FLIPV = 0
class Person:
    def __init__(s, name, o):
        s.name, s.o = name, o; s.rng = np.random.default_rng(int(hashlib.md5(name.encode()).hexdigest()[:6], 16)); s.PR = []
        V = V0.copy(); macro(V, "female" if o.get("f") else "male", o["age"], o.get("mu", .45), o.get("we", .45))
        r = s.rng.uniform(-1, 1, 12); g = dict(o.get("face", {}))
        for k, (a, b) in enumerate((("nose/nose-scale-horiz-incr", "nose/nose-scale-horiz-decr"), ("nose/nose-point-up", "nose/nose-point-down"), ("chin/chin-width-incr", "chin/chin-width-decr"), ("mouth/mouth-scale-horiz-incr", "mouth/mouth-scale-horiz-decr"), ("head/head-round", "head/head-oval"), ("cheek/{}-cheek-volume-incr", "cheek/{}-cheek-volume-decr"), ("eyes/{}-eye-scale-incr", "eyes/{}-eye-scale-decr"))):
            g.setdefault(a if r[k] > 0 else b, abs(r[k]) * .35)
        for k, w in g.items():
            for q in ("l", "r") if "{}" in k else ("",): mh.apply(V, k.replace("{}", q), w)
        if o.get("elf"): s.elf(V)
        bones, order = mh.skeleton(V); W = mh.weights(order, len(V)); s.order = [n for n in order if n in KEEP]; bi = {n: i for i, n in enumerate(s.order)}; s.BI = bi
        def up(n):
            while n not in bi: n = bones[n]["parent"]
            return n
        s.W = np.zeros((len(V), len(s.order)), np.float32)
        for i, n in enumerate(order): s.W[:, bi[up(n)]] += W[:, i]
        s.PAR = {n: (up(bones[n]["parent"]) if bones[n]["parent"] else None) for n in s.order}
        fl = V[USED][:, 1].min(); H0 = V[USED][:, 1].max() - fl; s.S = o["h"] / H0; m = lambda p: (p - np.array([0, fl, 0])) * s.S
        w = o.get("breit", 1.0); wide = np.array([w, 1, w]); s.HEAD = {n: m(bones[n]["head"]) for n in s.order}; TL = {n: m(bones[n]["tail"]) for n in s.order}; hx = s.HEAD["neck01"][1]
        def bw(p):      # breite Leute: Rumpf breiter, Kopf bleibt
            p = np.atleast_2d(p).copy(); k = 1 + (w - 1) * (1 - sst(hx - .06, hx + .05, p[:, 1])); p[:, 0] *= k; p[:, 2] *= k; return p
        s.P = bw(m(V)); s.HEAD = {n: bw(v)[0] for n, v in s.HEAD.items()}; s.TAIL = {n: bw(v)[0] for n, v in TL.items()}; s.Vraw, s.m = V, lambda p: bw(m(p)); s.N = vnorm(s.P, BT); s.DOM = np.array(s.order)[np.argmax(s.W, 1)]
        H = s.HEAD; s.k = o["h"] / 1.75; s.ey = H["eye.L"][1]; s.ez = H["eye.L"][2]; s.ex = abs(H["eye.L"][0]); s.top = s.P[USED][:, 1].max(); s.hk = (s.top - s.ey) / .13; s.hc = np.array([0, s.ey - .01 * s.hk, s.ez - .085 * s.hk])
        q = USED & (np.abs(s.P[:, 0]) < .012 * s.k) & (s.P[:, 2] > s.ez - .055 * s.hk) & (s.P[:, 1] > s.ey - .16 * s.hk); s.kinn = s.P[q][:, 1].min(); s.neck = float(np.clip(s.kinn - .058 * s.k, H["neck01"][1] - .035 * s.k, H["neck01"][1])); print("Hals", round(H["neck01"][1] / s.k, 3), "Kinn", round(s.kinn / s.k, 3), "->", round(s.neck / s.k, 3)); s.kol = []; s.arm = np.array([n.split(".")[0] in ("upperarm01", "upperarm02", "lowerarm01", "lowerarm02", "wrist") or n.startswith("finger") for n in s.DOM])
        s.hand = np.array([n.startswith(("wrist", "finger")) for n in s.DOM]); s.head_ = np.isin(s.DOM, ["neck01", "neck02", "neck03", "head", "jaw", "eye.L", "eye.R"]); s.foot = np.array([n.startswith(("foot", "toe")) for n in s.DOM])
        s.hip = H["upperleg01.L"][1]; s.knee = H["lowerleg01.L"][1]; s.ank = H["foot.L"][1]; s.yoke = H["upperarm01.L"][1] - .075 * s.k; s.waist = s.hip + .10 * s.k
        # Armkoordinate 0 (Schulter) … 1 (Handgelenk)
        s.at = np.zeros(len(s.P))
        for q in "LR":
            a, b, c = H["upperarm01." + q], H["lowerarm01." + q], H["wrist." + q]; l1, l2 = np.linalg.norm(b - a), np.linalg.norm(c - b); sel = s.arm & (np.sign(s.P[:, 0]) == np.sign(a[0])); t1 = ((s.P - a) @ (b - a)) / l1; t2 = ((s.P - b) @ (c - b)) / l2
            s.at[sel] = (np.where(t1 < l1, np.maximum(t1, 0), l1 + np.maximum(t2, 0)) / (l1 + l2))[sel]
        ui = np.where(USED & ~s.hand)[0]; s.kd = KDTree(len(ui)); s.ui = ui
        for j, i in enumerate(ui): s.kd.insert(tuple(s.P[i]), j)
        s.kd.balance()
    def elf(s, V):
        # Hauself: großer Kopf auf dünnem Hals, riesige Augen, lange Nase, große Hände und Füße. Die Ohren kommen später eigens (ohren()).
        o = s.o; bones, order = mh.skeleton(V); W = mh.weights(order, len(V)); J = lambda n: np.array(bones[n]["head"], float)
        def zweig(n):
            r = np.zeros(len(V))
            for i, b in enumerate(order):
                q = b
                while q and q != n: q = bones[q]["parent"]
                if q == n: r += W[:, i]
            return np.clip(r, 0, 1)
        for n, f in (("wrist.L", 1.35), ("wrist.R", 1.35), ("foot.L", 1.25), ("foot.R", 1.25)): c = J(n); V += zweig(n)[:, None] * (f - 1) * (V - c)
        wk = zweig("head"); wn = np.clip(zweig("neck01") - wk, 0, 1); c = J("head"); K_ = o.get("elfkopf", 1.62); V += (wk[:, None] * (K_ - 1)) * (V - c)
        ax = V * [0, 1, 0] + c * [1, 0, 1]; V += wn[:, None] * .30 * (ax - V)      # Hals dünner
        bones, _ = mh.skeleton(V); hh = V[USED][:, 1].max() - c[1]; e = [np.array(bones["eye." + q]["head"], float) for q in "LR"]; ab = abs(e[0][0])
        kopf = wk > .5
        ohr = kopf & (np.abs(V[:, 0]) > .43 * hh) & (np.abs(V[:, 1] - e[0][1]) < .32 * hh)      # eigene Ohren anlegen: flach an den Kopf
        V[ohr, 0] = np.sign(V[ohr, 0]) * (.43 * hh + (np.abs(V[ohr, 0]) - .43 * hh) * .25)
        for q in e:      # Augen samt Lidern radial vergrößern
            q = q + [np.sign(q[0]) * .02 * hh, 0, 0]; d = V - q; r = np.linalg.norm(d * [1, 1, .8], axis=1) / (ab * 1.30); w = np.clip(1 - r ** 3, 0, 1) ** 1.2 * wk; V += d * (w * o.get("elfauge", .85))[:, None]
            d = V - q; r = np.linalg.norm(d * [.8, 1, .8], axis=1) / (ab * 1.25); w = np.clip(1 - r ** 2, 0, 1) ** .8 * wk * USED; V[:, 1] += d[:, 1] * w * o.get("elflid", 1.5)      # Lider weit auf (der Augapfel bleibt)
        for sx in (1, -1):      # Sorgenfalten: innere Brauen hoch, äußere hinunter
            for bx, h_ in ((.35, 1.), (1.75, -.6)): c_ = np.array([sx * ab * bx, e[0][1] + ab * .75, V[kopf][:, 2].max() - .12 * hh]); w = np.clip(1 - (np.linalg.norm((V - c_) * [1, 1, .6], axis=1) / (ab * .9)) ** 2, 0, 1) * wk * USED; V[:, 1] += w * h_ * o.get("elfsorge", .06) * hh
        nz = kopf & (np.abs(V[:, 0]) < .03 * hh) & (V[:, 1] < e[0][1]) & (V[:, 1] > e[0][1] - .42 * hh); tip = V[nz][np.argmax(V[nz][:, 2])].copy(); d = V - tip; r = np.linalg.norm(d * [1.15, .8, .5], axis=1) / (.17 * hh); w = np.clip(1 - r ** 2, 0, 1) ** 1.5 * wk; lang, dick, tief = o.get("elfnase", (.22, 0., -.05)); V += w[:, None] * np.array([0, tief * hh, lang * hh]) + d * (w * dick)[:, None] * [1, 1, .7]
    def ohren(s):
        uvn = s.PR[0]["uv"]; P0 = s.PR[0]["P"]; u0 = hautfleck(P0, uvn, s); k = s.hk; L, B_, hang = s.o.get("elfohr", (.17, .058, .02))
        q = USED & s.head_ & (np.abs(s.P[:, 1] - s.ey) < .03 * k); hw = np.percentile(np.abs(s.P[q][:, 0]), 99); zm = np.percentile(s.P[q][:, 2], 42)
        for sx in (1, -1):
            nT, nV = 22, 13; P = []; U = []
            for a in range(nT):
                t = a / (nT - 1); b = B_ * k * (.42 + .58 * np.sin(np.pi * min(1, t * 1.25 + .10)) if t < .45 else .985 * (1 - ((t - .45) / .55) ** 1.7) ** .85) + .0012; mx = hw - .014 * k + L * k * t; my = s.ey + .012 * k + .075 * k * t ** 1.2 - hang * k * t ** 3 * 2; mz = zm - .055 * k * t - .02 * k * t * t
                for c in range(nV):
                    v = -1 + 2 * c / (nV - 1); mu = .030 * k * (1 - t * .6) * (v * v - .35); rand = .008 * k * np.exp(-((abs(v) - .86) / .12) ** 2) * (1 - t); fal = .004 * k * np.sin(v * 7 + t * 3) * np.sin(np.pi * t)      # Muschel, Rand, Falten
                    P.append([sx * (mx - .10 * k * mu), my + b * v + .012 * k * t, mz + mu + rand + fal]); U.append(u0 + np.array([.006 * v, .012 * t]))
            P = np.array(P); T = []
            for a in range(nT - 1):
                for c in range(nV - 1): e = a * nV + c; T += [[e, e + 1, e + nV + 1], [e, e + nV + 1, e + nV]]
            T = np.array(T); T = T if sx < 0 else T[:, ::-1]
            if vnorm(P, T)[:, 2].mean() < 0: T = T[:, ::-1]
            s.solid(P, T, np.array(U), np.repeat(s.bone(head=1.)[None], len(P), 0), "Haut", .0055 * k)
        for q in s.PR[1:]:
            if q["m"] == "Haut": q["ao"] = False; q["wear"][:] = 0; q["dirt"][:] = 0
    def near(s, P, k=5):
        W = np.zeros((len(P), len(s.order)), np.float32)
        for j, p in enumerate(P):
            t = 0
            for _, i, d in s.kd.find_n(tuple(p), k): w = 1 / (d + .004) ** 2; W[j] += s.W[s.ui[i]] * w; t += w
            W[j] /= t
        return W
    def bone(s, **k):
        w = np.zeros(len(s.order), np.float32)
        for n, v in k.items(): w[s.BI[n.replace("_L", ".L").replace("_R", ".R")]] = v
        return w
    def add(s, P, T, uv, W, mat, wear=0., nrm=None, ao=True, col=None, dirt=0.):
        P = np.asarray(P, float); T = np.asarray(T); n = len(P); f = lambda q: np.broadcast_to(np.asarray(q, float), (n,)).copy()
        s.PR.append(dict(P=P, T=T, uv=np.asarray(uv, float), W=np.asarray(W, np.float32), m=mat, N=weldn(P, T) if nrm is None else nrm, wear=f(wear), dirt=f(dirt), ao=ao, col=col)); return s.PR[-1]
    def solid(s, P, T, uv, W, mat, th=.004, inner=None, wear=0., dirt=0.):
        N = weldn(P, T); n = len(P); Q = P - N * th; f = lambda q: np.broadcast_to(np.asarray(q, float), (n,)); wear, dirt = f(wear), f(dirt); s.add(P, T, uv, W, mat, wear, N, dirt=dirt); s.add(Q, T[:, ::-1], uv, W, inner or mat, 0, -N)
        e = rim_edges(T); a, b = e[:, 0], e[:, 1]; k = np.arange(len(e)) * 4; R = np.stack([P[a], P[b], Q[b], Q[a]], 1).reshape(-1, 3); U = np.stack([uv[a], uv[b], uv[b] + [0, .02], uv[a] + [0, .02]], 1).reshape(-1, 2); ix = np.stack([a, b, b, a], 1).ravel()
        s.add(R, np.concatenate([np.stack([k, k + 1, k + 2], 1), np.stack([k, k + 2, k + 3], 1)]), U, W[ix], mat, .7)
    def loft(s, R, W, mat, uvd=2.9, closed=True, caps=(0, 0), wear=0., ao=True, fix=True, dirt=0.):
        R = np.asarray(R, float); n, m, _ = R.shape; W = np.asarray(W); W = np.repeat(W[:, None], m, 1) if W.ndim == 2 and len(W) == n else (np.broadcast_to(W, (n, m, len(W))) if W.ndim == 1 else W.reshape(n, m, -1))
        if closed: R = np.concatenate([R, R[:, :1]], 1); W = np.concatenate([W, W[:, :1]], 1)
        c = R.shape[1]; u = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(R, axis=1), axis=2).mean(0))]); v = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(R, axis=0), axis=2).mean(1))])
        uv = np.stack([np.tile(u, n), np.repeat(v, c)], 1) * uvd; i, j = np.meshgrid(np.arange(n - 1), np.arange(c - 1), indexing="ij"); a = (i * c + j).ravel(); T = np.concatenate([np.stack([a, a + 1, a + c + 1], 1), np.stack([a, a + c + 1, a + c], 1)]); P = R.reshape(-1, 3); W = W.reshape(n * c, -1); wr = np.repeat(np.broadcast_to(wear, (n,)), c)
        for on, row in zip(caps, (0, n - 1)):
            if on: k = len(P); ix = np.arange(c) + row * c; P = np.vstack([P, R[row, :-1].mean(0)[None]]); uv = np.vstack([uv, uv[ix].mean(0)[None]]); W = np.vstack([W, W[ix[:1]]]); wr = np.append(wr, 0); t = np.stack([np.full(c - 1, k), ix[1:], ix[:-1]], 1); T = np.concatenate([T, t[:, ::-1] if row else t])
        if fix is not None and fix is not False:
            ctr = np.repeat(R.mean(1), c, 0); ctr = np.vstack([ctr, P[len(ctr):]]); 
            if ((P - ctr) * vnorm(P, T)).sum() < 0: T = T[:, ::-1]
        return s.add(P, T, uv, W, mat, wr, ao=ao, dirt=dirt)
    def tube(s, path, r, W, mat, seg=8, closed=False, b=None, up=None, wear=.2, uvd=2.9):
        p = np.asarray(path, float); p = np.vstack([p, p[:2]]) if closed else p; n = len(p); t = np.gradient(p, axis=0); t /= np.maximum(np.linalg.norm(t, axis=1, keepdims=True), 1e-9); r = np.broadcast_to(r, (n,)); b = r if b is None else np.broadcast_to(b, (n,))
        if up is None: up = np.cross(p[n // 3] - p[0], p[2 * n // 3] - p[0]); up = np.array([.2, .4, .9]) if np.linalg.norm(up) < 1e-9 else up
        up = np.asarray(up, float); up = np.vstack([up, up[:2]]) if closed and up.ndim == 2 and len(up) == n - 2 else up; up = np.broadcast_to(up, (n, 3)); up = up - t * (up * t).sum(1, keepdims=True); up = up / np.maximum(np.linalg.norm(up, axis=1, keepdims=True), 1e-9); sd = np.cross(t, up); g = np.linspace(0, 2 * np.pi, seg, endpoint=False)
        R = p[:, None] + sd[:, None] * (r[:, None] * np.cos(g))[..., None] + up[:, None] * (b[:, None] * np.sin(g))[..., None]; W = np.asarray(W); return s.loft(R, W if W.ndim > 1 else np.repeat(W[None], n, 0), mat, uvd, caps=(0, 0) if closed else (1, 1), wear=wear)
    # ---------- Körper ----------
    def koerper(s):
        if s.o.get("nackt"):      # Troll: grobe, knubbelige Haut
            d = textures.fbm(s.P * 5.5, 3) * .030 + np.maximum(0, .22 - textures.cells(s.P, 7.)) * .16; q = np.abs(s.P[:, 1] - s.ey) < .10 * s.hk; d[q & s.head_] *= .25; d[s.hand] *= .4; s.P = s.P + s.N * d[:, None]; s.N = vnorm(s.P, BT)
        vis = USED if s.o.get("nackt") or (s.o.get("elf") and not s.o.get("kobold")) else (s.head_ & (s.P[:, 1] > s.neck - .06 * s.k) & ((np.abs(s.P[:, 0]) < .085 * s.k) | (s.P[:, 1] > s.kinn))) | s.hand | (s.arm & (s.at > .78) & (s.o.get("robe", 1) == 0)); vi, uv, T = split(BODY); keep = vis[vi][T].any(1); T = T[keep]; u = np.unique(T); r = np.full(len(vi), -1); r[u] = np.arange(len(u)); s.add(s.P[vi[u]], r[T], uv[u], s.W[vi[u]], "Haut", 0, s.N[vi[u]])
        Pe, PT, PF, _, _ = mh.fit_proxy(mh.MH + "/eyes/high-poly/high-poly.mhclo", s.Vraw); Pe = s.m(Pe); key, vl, tl = {}, [], []
        for vs, ts in tri([(v, t) for _, v, t in PF]):
            t = []
            for v, u in zip(vs, ts):
                if (v, u) not in key: key[(v, u)] = len(vl); vl.append((v, u))
                t.append(key[(v, u)])
            tl.append(t)
        vi = np.array([v for v, _ in vl]); uv = PT[[u for _, u in vl]].copy(); uv[:, 1] = 1 - uv[:, 1]; P = Pe[vi]; W = np.where(P[:, :1] > 0, s.bone(eye_L=1.), s.bone(eye_R=1.)); s.add(P, np.array(tl), uv, W, "Auge", ao=False)
        s.hbvh = bvh(s.P, BT[(s.head_ & USED)[BT].all(1)])
    # ---------- Oberteil aus dem Körpernetz ----------
    def oberteil(s, mat, off, y0, sleeves=1.0, bell=0., cut=None, inner=None, smooth=6, fold=.004, th=.003, neck=.012, eins=False, vlinie=None):
        sel = USED & ~s.head_ & ~s.hand & ~s.foot & ((s.P[:, 1] > y0) | s.arm) & (~s.arm | (s.at < sleeves - .01)) & ~np.array([n.startswith(("upperleg", "lowerleg")) for n in s.DOM])
        sel |= USED & (s.DOM == "neck01") & (s.P[:, 1] < s.neck + .012 * s.k) if s.o.get("elf") else USED & s.head_ & ((s.P[:, 1] < s.neck + neck * s.k) | ((np.abs(s.P[:, 0]) > .062 * s.k) & (s.P[:, 1] < s.neck + .05 * s.k)))
        fc = [(vs, ts) for vs, ts in BODY if all(sel[v] for v in vs)]
        if cut: fc = [(vs, ts) for vs, ts in fc if not cut(s.P[vs].mean(0), s.N[vs].mean(0))]
        vi, uv, T = split(fc); u = np.unique(vi); r = np.zeros(len(s.P), int); r[u] = np.arange(len(u)); Tu = r[vi][T]; P0 = s.P[u]; N0 = s.N[u]; at = s.at[u]; arm = s.arm[u]; b = bell * at ** 1.7 * arm
        P = P0 + N0 * (off + b)[:, None]
        if bell > 0:
            for q in "LR":
                a, c = s.HEAD["lowerarm01." + q], s.HEAD["wrist." + q]; ax = nz(c - a); dn = nz((-Y - Z * .5) - ax * ((-Y - Z * .5) @ ax)); w = arm & (np.sign(P0[:, 0]) == np.sign(a[0])); P[w] += dn * (b[w] * 1.5 * np.clip(N0[w] @ dn + .35, 0, 1.3))[:, None]
        P = laplace(P, Tu, smooth, .5); d = ((P - P0) * N0).sum(1); P += N0 * np.maximum(0, off * .7 - d)[:, None]
        rv = np.unique(rim_edges(Tu)); rv = rv[(np.abs(P[rv, 1] - y0) < .035 * s.k) & ~arm[rv]]; P[rv, 1] = y0; P0[rv] = P[rv] - N0[rv] * off      # gerader Saum
        if vlinie:
            y_, m_ = vlinie; rv = np.unique(rim_edges(Tu)); q = rv[(np.abs(P[rv, 0]) < .075 * s.k) & (P[rv, 2] > s.HEAD["neck01"][2] - .01 * s.k) & (P[rv, 1] > y_ - .05 * s.k)]; x_, dy = P[q, 0], P[q, 1] - (y_ + np.abs(P[q, 0]) * m_); L_ = 1 + m_ * m_; P[q, 0] = x_ + np.sign(x_) * dy * m_ / L_; P[q, 1] -= dy / L_; P0[q] = P[q] - N0[q] * off
        ph = s.rng.uniform(0, 9); P += N0 * (fold * textures.fbm(P * np.array([16, 5, 16]) / s.k + ph, 2) * (1 + 2 * at * (bell > 0)) + fold * .8 * np.sin(at * 34 + 3 * textures.fbm(P * 9 + ph, 1)) * np.exp(-((at - .52) / .12) ** 2) * arm)[:, None]
        # Netz einmal unterteilen -> weicher Fall
        Pv = P[r[vi]]; Wv = s.W[vi]; e = np.sort(np.concatenate([T[:, [0, 1]], T[:, [1, 2]], T[:, [2, 0]]]), 1); eu, ei = np.unique(e, axis=0, return_inverse=True); ei = ei.reshape(-1); n = len(T)
        Nv = N0 * 0 + vnorm(P, Tu); Nv = Nv[r[vi]]; mid = (Pv[eu[:, 0]] + Pv[eu[:, 1]]) / 2; h = Pv[eu[:, 1]] - Pv[eu[:, 0]]; mid += (Nv[eu[:, 0]] * (h * Nv[eu[:, 0]]).sum(1, keepdims=True) - Nv[eu[:, 1]] * (h * Nv[eu[:, 1]]).sum(1, keepdims=True)) / 8
        if s.o.get("fein", False):
            m = len(Pv); A, B2, C = T.T; ab, bc, ca = ei[:n] + m, ei[n:2 * n] + m, ei[2 * n:] + m; T = np.concatenate([np.stack(t, 1) for t in ((A, ab, ca), (ab, B2, bc), (ca, bc, C), (ab, bc, ca))]); Pv = np.vstack([Pv, mid]); Wv = np.vstack([Wv, (Wv[eu[:, 0]] + Wv[eu[:, 1]]) / 2]); uv = np.vstack([uv, (uv[eu[:, 0]] + uv[eu[:, 1]]) / 2])
        if s.o.get("robe", 1) and not s.o.get("nackt"):      # unter der Passe (und darunter Weste, Hemd) hängt alles nur am Rumpf, sonst klafft er beim Senken der Arme von der Stoffbahn weg
            rumpf = ~s.arm[vi] if len(vi) == len(Pv) else np.concatenate([~s.arm[vi], np.zeros(len(Pv) - len(vi), bool)]); yp = s.yoke - .035 * s.k; f_ = (1 - sst(yp + .045 * s.k, yp + .15 * s.k, Pv[:, 1])) * rumpf; Wv = Wv.copy()
            for n_ in ("clavicle", "shoulder01", "upperarm01", "upperarm02", "lowerarm01"):
                for q in (".L", ".R"): j_ = s.BI[n_ + q]; Wv[:, s.BI["spine02"]] += Wv[:, j_] * f_; Wv[:, j_] = Wv[:, j_] * (1 - f_)
        if s.o.get("robe", 1) and not s.o.get("nackt") and mat != "Robe" and len(vi) == len(Pv):      # unsichtbar unter Passe und Ärmel: weglassen, dann sticht auch nichts durch
            weg = np.where(s.arm[vi], s.at[vi] < .60, (np.abs(Pv[:, 0]) > .105 * s.k * s.o.get("breit", 1)) & (Pv[:, 1] > s.yoke + .01 * s.k)); T = T[~weg[T].all(1)]
        s.add(Pv, T, uv * 7, Wv, mat) if eins else s.solid(Pv, T, uv * 7, Wv, mat, th, inner); return Pv, T, Wv
    def ring(s, y, sel, c=None, m=72, band=.022):
        a = np.linspace(0, 2 * np.pi, m, endpoint=False); d = np.stack([np.sin(a), np.cos(a)], 1); q = s.P[sel & (np.abs(s.P[:, 1] - y) < band * max(.7, s.k))]; c = (q[:, [0, 2]].max(0) + q[:, [0, 2]].min(0)) / 2 if c is None else c; r = ((q[:, [0, 2]] - c) @ d.T).max(0)
        for _ in range(3): r = np.maximum(r, (np.roll(r, 1) + np.roll(r, -1)) / 2)
        return c, r
    def legw(s, P, amt=.94):
        T_ = s.near(P); L = sst(s.hip + .12 * s.k, s.hip - .12 * s.k, P[:, 1]) * amt if False else (1 - sst(s.hip - .10 * s.k, s.hip + .08 * s.k, P[:, 1])) * amt
        lo = (1 - sst(s.knee - .10 * s.k, s.knee + .08 * s.k, P[:, 1])) * .85; wl = sst(-.10 * s.k, .10 * s.k, P[:, 0]); g = lambda n: s.bone(**{n: 1.})
        leg = wl[:, None] * ((1 - lo)[:, None] * g("upperleg01_L") + lo[:, None] * g("lowerleg01_L")) + (1 - wl)[:, None] * ((1 - lo)[:, None] * g("upperleg01_R") + lo[:, None] * g("lowerleg01_R"))
        for n in ("clavicle", "shoulder01", "upperarm01", "upperarm02", "lowerarm01"):      # Arme ziehen nicht am Rumpfstoff
            for q in (".L", ".R"): T_[:, s.BI["spine02"]] += T_[:, s.BI[n + q]]; T_[:, s.BI[n + q]] = 0
        T_[:, s.BI["root"]] += sum(T_[:, s.BI[n + q]] for n in ("upperleg01", "upperleg02", "lowerleg01", "lowerleg02", "foot", "toe1-1") for q in (".L", ".R"))
        for n in ("upperleg01", "upperleg02", "lowerleg01", "lowerleg02", "foot", "toe1-1"): T_[:, [s.BI[n + ".L"], s.BI[n + ".R"]]] = 0
        return T_ * (1 - L)[:, None] + leg * L[:, None]
    # ---------- Stoffbahn um den Körper (Robe, Kleid, Rock) ----------
    def latz(s, k):          # Schürzenlatz: liegt auf der Brust auf, Träger laufen über die Schultern nach hinten zum Bund
        bvh = BVHTree.FromPolygons([tuple(p) for p in s.ub[0]], [tuple(int(i) for i in t) for t in s.ub[1]]); y0, y1, w = s.waist + .275 * k, s.waist + .025 * k, .100 * k; xs = np.linspace(-1, 1, 25); ys = np.linspace(y0, y1, 22)
        def vorne(x, y):
            h = bvh.ray_cast((float(x), float(y), 1.), (0, 0, -1)); return h[0].z if h[0] else np.nan
        Z_ = np.array([[vorne(x * w * (1 + .12 * i / 21), y) for x in xs] for i, y in enumerate(ys)]); Z_ = np.where(np.isnan(Z_), np.nanmin(Z_), Z_)
        for _ in range(6):   # Stoff spannt sich über Mulden
            Z_[:, 1:-1] = np.maximum(Z_[:, 1:-1], (Z_[:, :-2] + Z_[:, 2:]) / 2); Z_[1:-1] = np.maximum(Z_[1:-1], (Z_[:-2] + Z_[2:]) / 2)
        F = np.array([[[x * w * (1 + .12 * i / 21), y, Z_[i, j] + .0085 * k] for j, x in enumerate(xs)] for i, y in enumerate(ys)]); B_ = F - [0, 0, .005 * k]; R = np.concatenate([F, B_[:, ::-1]], 1); s.loft(R, s.near(R.reshape(-1, 3)).reshape(len(ys), 50, -1), "Schuerze", caps=(0, 0))
        for q in (-1, 1):
            x = q * w * .86; c = np.array([x, s.waist + .24 * k, float(Z_[4, 12]) - .11 * k]); P_ = []
            for a in np.linspace(.12, np.pi + .75, 40):
                d = np.array([0, np.sin(a), np.cos(a)]); h = bvh.ray_cast(tuple(c + d * .9), tuple(-d)); 
                if h[0] and (np.array(h[0][:]) - c) @ d > 0: P_.append(np.array(h[0][:]) + d * .006 * k)
            P_ = np.array(P_)
            for _ in range(4): P_[1:-1] = (P_[:-2] + 2 * P_[1:-1] + P_[2:]) / 4
            t = np.gradient(P_, axis=0); up = np.cross(t, [1., 0, 0]); up /= np.maximum(np.linalg.norm(up, axis=1, keepdims=True), 1e-9); s.tube(P_, .015 * k, s.near(P_), "Schuerze", 8, b=.0032 * k, up=up)
    def bahn(s, mat, y0, y1, off, flare, gap=0., folds=13, amp=.02, sim=True, inner=None, m=88, n=26, th=.004, dirt=.18, pleat=0., vorn=0.):
        tr = USED & ~s.arm & ~s.head_ & ~s.hand & ~s.foot; yb = np.linspace(y0, max(y1, s.hip - .1 * s.k), 7); c, r = s.ring(y0, tr & (s.P[:, 1] < s.yoke + .02)); r = np.maximum(r, s.ring(y0 - .02 * s.k, tr & (np.abs(s.P[:, 0]) < .24 * s.k * s.o.get("breit", 1)), c)[1])
        ky = np.vstack(s.kol) if s.kol and gap else None
        def mitstoff(y, q):      # schon angezogene Röcke/Kleider zählen zum Umfang
            if ky is None: return q
            e = ky[np.abs(ky[:, 1] - y) < .03 * s.k]; g_ = np.linspace(0, 2 * np.pi, 72, endpoint=False)
            return np.maximum(q, ((e[:, [0, 2]] - c) @ np.stack([np.sin(g_), np.cos(g_)])).max(0)) if len(e) else q
        rs = [r] + [mitstoff(y, np.maximum(s.ring(y, tr, c)[1], .5 * r)) for y in yb[1:]]; run = np.maximum.accumulate(np.array(rs), 0) if y0 > s.waist else np.array(rs); a0 = np.linspace(0, 2 * np.pi, 73); ang = np.linspace(-vorn, vorn, m) if vorn else np.linspace(gap, 2 * np.pi - gap, m) if gap else np.linspace(0, 2 * np.pi, m, endpoint=False); V = np.zeros((n, m, 3)); ys = np.linspace(y0, y1, n)
        for i, y in enumerate(ys):
            t = i / (n - 1); base = np.array([np.interp(y, yb[::-1], [np.interp(a % (2 * np.pi), a0, np.append(q, q[0])) for q in run][::-1]) for a in ang]) if y > yb[-1] else np.interp(ang % (2 * np.pi), a0, np.append(run[-1], run[-1][0]))
            R_ = base + off + flare * t ** 1.15 + amp * min(1, t * 4 + .25) * (np.sin(ang * folds + .8 * np.sin(ang * 2 + 1)) + .35 * np.sin(ang * (folds * 2 + 1) + 2)) * (.45 + .55 * t)
            if pleat: R_ = base + off + flare * t + pleat * (.3 + .7 * t) * ((ang * folds / np.pi) % 1 - .5)
            V[i] = np.stack([c[0] + np.sin(ang) * R_, np.full(m, y), c[1] + np.cos(ang) * R_], 1)
        P = V.reshape(-1, 3); cl = not gap; Q = [(i * m + j, (i + 1) * m + j, (i + 1) * m + (j + 1) % m, i * m + (j + 1) % m) for i in range(n - 1) for j in range(m if cl else m - 1)]; T = np.array([t for a, b, c_, d in Q for t in ((a, b, c_), (a, c_, d))])
        if sim:
            q = tr & USED; ct = BT[q[BT].all(1)]; cP = s.P + s.N * (.022 * s.k)
            for kp, kt in getattr(s, "kolT", []): ct = np.vstack([ct, kt + len(cP)]); cP = np.vstack([cP, kp])
            pin = np.zeros(len(P), bool); pin[:m * 2] = 1; P = cloth(P, Q, pin, cP, ct, 34)
            P[:, 1] = np.maximum(P[:, 1], .012); P = laplace(P, T, 1, .3)
        uv = np.stack([np.tile(np.arange(m) / m * 7 * s.k, n), np.repeat(np.arange(n) / (n - 1) * (y0 - y1) * 5, m)], 1); t = np.repeat(np.arange(n) / (n - 1), m)
        if vnorm(P, T)[:, [0, 2]].ravel() @ (P[:, [0, 2]] - c).ravel() < 0: T = T[:, ::-1]
        W = s.legw(P); s.solid(P, T, uv, W, mat, th, inner, wear=sst(.96, 1, t) * .6, dirt=sst(.7, 1, t) * dirt if y1 < .3 else 0); 
        if not gap: s.kol.append(P); s.kolT = getattr(s, "kolT", []) + [(P + weldn(P, T) * .006 * s.k, T)]
        return P.reshape(n, m, 3), W.reshape(n, m, -1)
    # ---------- Robe: Passe mit Ärmeln + simulierte Bahn + Blenden + Kapuze ----------
    def robe(s, o):
        k = s.k; g0 = .035 * k; fz = s.HEAD["neck01"][2]; bell = o.get("bell", .032) * k; yk = s.yoke
        cut = lambda c, n: c[2] > fz - .02 * k and abs(c[0]) < (.068 - .036 * np.clip((s.neck - c[1]) / (s.neck - yk), 0, 1)) * k and n[2] > -.2
        Pt, Tt, Wt = s.oberteil("Robe", .017 * k, yk - .035 * k, .97, bell, cut, "Futter", 7, .005 * k, neck=-.006); ga = o.get("gap", .30); G, Wg = s.bahn("Robe", yk + .01 * k, o.get("saum", .07) * k, .012 * k, o.get("weit", .13) * k, ga, o.get("falten", 13), .016 * k, True, "Futter")
        s.rob = np.vstack([Pt, G.reshape(-1, 3)]); m = G.shape[1]; Tg = np.array([t for i in range(G.shape[0] - 1) for j in range(m - 1) for a in [i * m + j] for t in ((a, a + m, a + m + 1), (a, a + m + 1, a + 1))]); s.robT = np.vstack([Tt, Tg + len(Pt)]); s.robW = np.vstack([Wt, Wg.reshape(-1, len(s.order))]); s.rbvh = bvh(s.rob, s.robT); kd = KDTree(len(s.rob)); [kd.insert(tuple(p), i) for i, p in enumerate(s.rob)]; kd.balance(); s.rkd = kd
        # Blende an beiden Vorderkanten, vom Nacken bis zum Saum
        c, rn = s.ring(s.neck + .012 * k, USED & ~s.arm & (np.abs(s.P[:, 0]) < .075 * k), band=.02); s.cn, s.rn = c, rn; nr = lambda a: np.interp((a % (2 * np.pi)) / (2 * np.pi) * 72, np.arange(73), np.append(rn, rn[0]))
        for sx, j0 in ((1, 0), (-1, m - 1)):
            pts, ups = [], []
            for a in np.linspace(math.pi, .62, 14):
                rr = nr(a) + .024 * k; l, n_, _, _ = s.rbvh.find_nearest(Vector((c[0] + sx * math.sin(a) * rr, s.neck + .012 * k, c[1] + math.cos(a) * rr))); n_ = np.array(n_); aus = np.array([sx * math.sin(a), .9, math.cos(a)]); n_ = n_ if n_ @ aus > 0 else -n_; pts.append(np.array(l) + n_ * .005 * k); ups.append(nz(n_ + aus * .4))
            for y in np.linspace(s.neck - .05 * k, yk + .02 * k, 6)[1:]:
                q = (s.neck - y) / (s.neck - yk); x = c[0] + sx * ((1 - q) * .074 * k + q * abs(G[0, j0, 0] - c[0])); zz = [h[2] for h in (s.rbvh.ray_cast(Vector((x + sx * e * k, y, 1)), Vector((0, 0, -1)), 2)[0] for e in (.0, .008, .016, .024)) if h and h[2] > s.HEAD["neck01"][2] + .02 * k]; pts.append([x, y, (max(zz) if zz else pts[-1][2]) + .007 * k])
            pts += [G[i, j0] + np.array([0, 0, .003]) for i in range(1, G.shape[0])]; pts = np.array(pts)
            for _ in range(5): pts[1:-1] = (pts[:-2] + pts[2:] + 2 * pts[1:-1]) / 4
            W = np.stack([s.robW[kd.find(tuple(p))[1]] for p in pts]); n = len(pts); up = np.zeros((n, 3))
            for i, p in enumerate(pts): q = p - np.array([c[0], p[1], c[1]]); up[i] = ups[i] if i < 14 else nz(q * [1, 0, 1])
            for _ in range(14): W[1:-1] = (W[:-2] + W[2:] + 2 * W[1:-1]) / 4
            s.tube(pts, np.interp(np.arange(n), [0, 9, 16, n - 1], [.013, .020, .025, .020]) * k, W, "Futter", 12, b=.006 * k, up=up, wear=.15)
        if o.get("kapuze", 1):      # Kapuze liegt als Beutel auf dem Rücken
            R, WW = [], []
            for v in np.linspace(0, 1, 12):
                y = s.neck + .015 * k - .27 * k * v; w = (.105 * (1 - v ** 2.2) + .012) * k; row, wr = [], []
                for u in np.linspace(-1, 1, 15):
                    x = c[0] + u * w * (1.12 if v < .3 else 1); h = s.rbvh.ray_cast(Vector((x, min(y, s.neck - .03 * k), -1)), Vector((0, 0, 1)), 2)[0]; z = h[2] if h else fz - .1 * k; b = .035 * k * math.sin(min(1, v * 1.15 + .12) * math.pi) ** .7 * (1 - u * u) ** .5
                    p = np.array([x, y + .02 * k * (1 - abs(u)) * v, z - .004 * k - b - .005 * k * math.sin(u * 9 + v * 6) * v * (1 - u * u)]); row.append(p); wr.append(s.robW[kd.find((p[0], min(p[1], s.neck - .03 * k), p[2]))[1]])
                R.append(row); WW.append(wr)
            R = np.array(R); n, m2, _ = R.shape; T = np.array([t for i in range(n - 1) for j in range(m2 - 1) for a in [i * m2 + j] for t in ((a, a + m2 + 1, a + m2), (a, a + 1, a + m2 + 1))]); P = R.reshape(-1, 3)
            if vnorm(P, T)[:, 2].mean() > 0: T = T[:, ::-1]
            s.solid(P, T, np.stack([np.tile(np.arange(m2) / 14 * .6, n), np.repeat(np.arange(n) / 11 * .8, m2)], 1), np.array(WW).reshape(len(P), -1), "Robe", .005, "Futter")
    # ---------- Kragen, Krawatte ----------
    def kragen(s, mat="Hemd", hoch=1.0, tie=None, y=.0):
        k = s.k; sel = USED & ~s.arm & (np.abs(s.P[:, 0]) < .072 * k); ny = s.neck + (.018 + y) * k; c, r = s.ring(ny, sel, band=.018); m = 56; ga = .10 if tie else .22; a = np.linspace(ga, 2 * np.pi - ga, m); rr = np.interp(a, np.linspace(0, 2 * np.pi, 73), np.append(r, r[0])) + .006 * k; fr = np.exp(-((np.pi - np.abs(a - np.pi)) / .5) ** 2)
        prof = [(0, -.022, 0), (.001, .002, 0), (.002, .010 * hoch, 0), (.005, .012 * hoch, 0), (.008, .005 * hoch, .1), (.011, -.008, .5), (.014, -.020, 1)] if hoch < 2 else [(0, -.02, 0), (.002, .01, 0), (.004, .03, 0), (.007, .031, 0), (.009, .012, 0), (.009, -.012, 0)]
        R = [np.stack([c[0] + np.sin(a) * (rr + (e + .012 * q * fr) * k), ny + (h - .012 * fr - .022 * q * fr) * k, c[1] + np.cos(a) * (rr + (e + .010 * q * fr) * k)], 1) for e, h, q in prof]
        s.loft(R, np.array([s.bone(spine01=1 - q, neck01=q) for q in (.2, .4, .6, .6, .5, .4, .3)][:len(prof)]), mat, closed=False, wear=[0, 0, .1, .3, 0, 0, .5][:len(prof)]); n0 = np.array([c[0], ny - .006 * k, c[1] + r[0] + .014 * k])
        if tie:
            b = bvh(s.ub[0], s.ub[1]); W = s.bone(spine01=.6, spine02=.4); K = [(-.016, .013), (-.012, .017), (0, .015), (.012, .011), (.018, .008)]; s.loft([[n0 + np.array([math.cos(g) * w, -h, math.sin(g) * w * .75]) * k for g in np.linspace(0, 2 * np.pi, 16, endpoint=False)] for h, w in K], W, tie, 6., caps=(1, 1)); pts = []
            for y in np.linspace(n0[1] - .012 * k, s.neck - (.158 if s.o.get("robe", 1) or 1 else 0) * k, 14): h = b.ray_cast(Vector((c[0], y, 1)), Vector((0, 0, -1)), 2)[0]; pts.append([c[0], y, (h[2] if h else pts[-1][2]) + .006 * k])
            pts = np.array(pts); pts[0, 2] = n0[2] + .002; pts[1:-1, 2] = (pts[:-2, 2] + pts[2:, 2] + pts[1:-1, 2]) / 3; s.tube(pts, np.linspace(.011, .026, 14) * k, s.near(pts, 8), tie, 10, b=.0035 * k, up=[[0, 0, 1.]], uvd=6.)
    def vrand(s, vy, vs, mat, o):      # Strickbündchen am V-Ausschnitt
        k = s.k; b = bvh(s.ub[0], s.ub[1]); pts = []; xe = .066 * k; zb = s.HEAD["neck01"][2]
        for x in np.concatenate([np.linspace(-xe, 0, 16), np.linspace(0, xe, 16)[1:]]):
            y = vy - .004 * k + abs(x) * vs; h = b.ray_cast(Vector((x, y, 1)), Vector((0, 0, -1)), 2)[0]; pts.append([x, y, (h[2] if h and h[2] > zb else (pts[-1][2] if pts else zb)) + .001 * k])
        pts = np.array(pts); z = pts[:, 2].copy(); z[1:-1] = (z[:-2] + z[1:-1] + z[2:]) / 3; pts[:, 2] = z; W = s.near(pts); up = np.tile([0, .1, 1.], (len(pts), 1)); s.tube(pts, .0095 * k, W, mat, 8, b=.005 * k, up=up, wear=0)
        if o.get("tie"): s.tube(pts - np.array([0, .0125 * k, -.0004]), .0035 * k, W, "Futter", 6, b=.0042 * k, up=up, wear=0)
    # ---------- Bündchen (Figuren ohne Robe): Ärmelenden, Strickbund unten ----------
    def buendchen(s, mat, bot, bund, rock):
        k = s.k; g = np.linspace(0, 2 * np.pi, 24, endpoint=False)
        for q in "LR":
            a, c = s.HEAD["lowerarm01." + q], s.HEAD["wrist." + q]; ax = nz(c - a); m = a + (c - a) * .925; u = nz(np.cross(ax, Y)); v = np.cross(ax, u); w = s.P[USED & s.arm & (np.sign(s.P[:, 0]) == np.sign(a[0]))]; w = w[np.abs((w - m) @ ax) < .022 * k]; m = m + u * (((w - m) @ u).max() + ((w - m) @ u).min()) / 2 + v * (((w - m) @ v).max() + ((w - m) @ v).min()) / 2; ru, rv = np.abs((w - m) @ u).max() + .010 * k, np.abs((w - m) @ v).max() + .010 * k
            P = m + (np.cos(g)[:, None] * u * ru + np.sin(g)[:, None] * v * rv); s.tube(P, .0055 * k, s.near(np.vstack([P, P[:2]])), mat, 8, True, b=.030 * k, up=np.repeat(ax[None], 24, 0), wear=0)
        if rock != "kleid":
            G, Wg = s.bahn(mat, s.waist - .012 * k, bot + .005 * k, .0085 * k, .001 * k, 0, 5, .001 * k, False, None, 72, 10); P = np.asarray(G)[-1]
            if bund: s.tube(P, .005 * k, np.vstack([Wg[-1], Wg[-1][:2]]), mat, 8, True, b=.022 * k, up=[[0, 1., 0]] * len(P), wear=0)
    # ---------- Beine ----------
    def beine(s, mat, off, top=None):
        y1 = top or s.waist; q = USED & ~s.arm & ~s.hand & ~s.head_ & (s.P[:, 1] < y1) & (~s.foot | (s.P[:, 1] > s.ank)); fc = [f for f in BODY if all(q[v] for v in f[0])]; vi, uv, T = split(fc); P = s.P[vi]; low = 1 - sst(s.ank, s.knee, P[:, 1])
        off = off if off < .005 else .003 + (off - .003) * (1 - sst(s.hip - .10 * s.k, s.hip + .02 * s.k, P[:, 1])); P = P + s.N[vi] * ((off * (1 + 1.1 * low) + (.35 * off * textures.fbm(P * np.array([14, 40, 14]) / s.k, 2) if np.max(off) > .005 else 0)) * s.k)[:, None]; s.add(P, T, uv * 7, s.W[vi], mat)
    def schuhe(s, mat="Schuh", schaft=0.):
        for q in "LR":
            f = USED & s.foot & (np.sign(s.P[:, 0]) == (1 if q == "L" else -1)); fp = s.P[f]; an = s.HEAD["foot." + q]; lp = fp[fp[:, 1] < .035 * s.k][:, [0, 2]]; c = lp.mean(0); _, ev = np.linalg.eigh(np.cov((lp - c).T)); a2 = ev[:, 1] * np.sign(ev[1, 1]); ax = np.array([a2[0], 0, a2[1]]); sd = np.cross(Y, ax); t = (lp - c) @ a2; z0, z1 = t.min() - .008 * s.k, t.max() + .016 * s.k; mi = (lp - c) @ np.array([sd[0], sd[2]]); o3 = np.array([c[0], 0, c[1]]) + sd * (mi.max() + mi.min()) / 2; L = z1 - z0; K = L / .295; inn = -np.sign(an[0]) * np.sign(sd[0])
            U = [0, .03, .10, .22, .34, .48, .62, .74, .85, .93, .98, 1]; HW = [.010, .024, .034, .037, .035, .040, .047, .049, .044, .033, .019, .006]; TH = [.045, .066, .086, .094, .092, .080, .066, .057, .051, .045, .038, .030]; g = np.linspace(0, 2 * np.pi, 22, endpoint=False); R = []
            for u in np.linspace(0, 1, 24):
                hw, th = np.interp(u, U, HW) * K, np.interp(u, U, TH) * K; ct = o3 + ax * (z0 + L * u) + sd * inn * .010 * K * math.sin(np.clip((u - .4) / .6, 0, 1) * math.pi / 2); ba = .018 * K; R.append([ct + sd * math.copysign(abs(math.cos(a)) ** .75, math.cos(a)) * hw + Y * (ba + (th - ba) * max(0, math.sin(a)) ** .8 + (.004 * math.sin(a) if math.sin(a) < 0 else 0) + .002 * math.sin(u * 60) * math.exp(-((u - .56) / .07) ** 2) * max(0, math.sin(a))) for a in g])
            W = np.repeat(s.bone(**{"foot_" + q: 1.})[None], 24, 0); w = sst(.62, .82, np.linspace(0, 1, 24))[:, None]; W = W * (1 - w) + s.bone(**{"toe1-1_" + q: 1.}) * w; s.loft(R, W, mat, caps=(1, 1), wear=np.clip((np.linspace(0, 1, 24) - .86) / .1, 0, .6))
            for u0, u1, y0, y1, e in ((0, 1, .009, .021, .004), (0, .27, 0, .010, .002)):
                ol = []
                for sg in (1, -1):
                    for u in np.linspace(u0, u1, 16)[::sg]: ol.append(o3 + ax * (z0 + L * u) + sd * (sg * (np.interp(u, U, HW) + e) * K + inn * .010 * K * math.sin(np.clip((u - .4) / .6, 0, 1) * math.pi / 2)))
                ol = np.array(ol); s.loft([ol + Y * y0 * K, ol + Y * y1 * K], np.repeat(np.concatenate([W[np.linspace(0, 23 * u1, 16).astype(int)], W[np.linspace(23 * u1, 0, 16).astype(int)]])[None], 2, 0), "Sohle", caps=(1, 1))
            rg = []; h1 = s.ank + (.03 + schaft) * s.k
            for y in np.linspace(.055 * K, h1, 8 if not schaft else 22):
                pt = s.P[USED & ~s.arm & ~s.hand & (np.sign(s.P[:, 0]) == np.sign(an[0])) & (np.abs(s.P[:, 1] - max(y, s.ank + .01)) < .03 * s.k) & (s.P[:, 2] < an[2] + .07 * s.k)][:, [0, 2]]; c2 = (pt.max(0) + pt.min(0)) / 2; r = ((pt - c2) @ np.stack([np.sin(g), np.cos(g)])).max(0); r = (np.roll(r, 1) + np.roll(r, -1) + 2 * r) / 4 + .008 * s.k + (.003 * np.sin(y * 150 + np.sin(g * 2)) if schaft else 0); rg.append(np.stack([c2[0] + np.sin(g) * r, np.full(22, y), c2[1] + np.cos(g) * r], 1))
            rg.append(rg[-1] * .97 + rg[-1].mean(0) * .03 - Y * .01); s.loft(rg, np.repeat(s.bone(**{"lowerleg02_" + q: .6, "foot_" + q: .4})[None], len(rg), 0) if not schaft else np.array([s.bone(**{"lowerleg02_" + q: min(1, .4 + i * .06), "foot_" + q: 1 - min(1, .4 + i * .06)}) for i in range(len(rg))]), mat, wear=.1)

def tangenten(P, N, uv, T):
    a, b, c = P[T[:, 0]], P[T[:, 1]], P[T[:, 2]]; u, v, w = uv[T[:, 0]], uv[T[:, 1]], uv[T[:, 2]]; e1, e2, d1, d2 = b - a, c - a, v - u, w - u; det = d1[:, 0] * d2[:, 1] - d2[:, 0] * d1[:, 1]; det = np.where(np.abs(det) < 1e-14, 1e-14, det)[:, None]
    ta = (e1 * d2[:, 1:] - e2 * d1[:, 1:]) / det; bi = (e2 * d1[:, :1] - e1 * d2[:, :1]) / det; TA, BI = np.zeros_like(P), np.zeros_like(P); ar = np.linalg.norm(np.cross(e1, e2), axis=1, keepdims=True); ta = ta / np.maximum(np.linalg.norm(ta, axis=1, keepdims=True), 1e-12) * ar; bi = bi / np.maximum(np.linalg.norm(bi, axis=1, keepdims=True), 1e-12) * ar
    for k in range(3): np.add.at(TA, T[:, k], ta); np.add.at(BI, T[:, k], bi)
    TA -= N * (TA * N).sum(1, keepdims=True); l = np.linalg.norm(TA, axis=1); bad = l < 1e-12; TA[bad] = np.cross(N[bad], [.3, .9, .2]); TA /= np.maximum(np.linalg.norm(TA, axis=1, keepdims=True), 1e-12); return np.c_[TA, np.where((np.cross(N, TA) * BI).sum(1) > 0, -1., 1.)]
class Klein(gltf.GLB):      # kompakte Vertexdaten
    def mesh(s, name, prims):
        out = []
        for p in prims:
            w = np.floor(p["weights"] * 255 + .5).astype(int); w[:, 0] += 255 - w.sum(1); A = lambda a, k, **q: s.accessor(a, k, 34962, **q); c = np.clip(p["col"] * 255 + .5, 0, 255).astype(np.uint8)
            at = {"POSITION": A(p["pos"].astype(np.float32), "VEC3", minmax=True), "NORMAL": A(p["nrm"].astype(np.float32), "VEC3"), "TEXCOORD_0": A(p["uv"].astype(np.float32), "VEC2"), "TANGENT": A(np.round(np.clip(tangenten(p["pos"], p["nrm"], p["uv"], np.asarray(p["idx"])), -1, 1) * 32767).astype(np.int16), "VEC4", normalized=True), "COLOR_0": A(c, "VEC4", normalized=True), "JOINTS_0": A(p["joints"].astype(np.uint8), "VEC4"), "WEIGHTS_0": A(w.astype(np.uint8), "VEC4", normalized=True)}
            out.append({"attributes": at, "indices": s.accessor(p["idx"].astype(np.uint16 if len(p["pos"]) < 65535 else np.uint32).ravel(), "SCALAR", 34963), "material": p["material"]})
        s.j["meshes"].append({"name": name, "primitives": out}); return len(s.j["meshes"]) - 1
D1 = "/home/user/makehumancommunity/bandai/dataset/Bandai-Namco-Research-Motiondataset-1/data/dataset-1_"
STIL = {"k": ("normal", "active"), "f": ("feminine", "active"), "m": ("normal", "active"), "stolz": ("proud", "proud"), "alt": ("old", "old"), "riese": ("giant", "giant"), "scheu": ("not-confident", "not-confident"), "froh": ("happy", "happy"), "muede": ("tired", "tired")}
def bewegung(G, c, jn, s, o):
    st = STIL[o.get("gang", "f" if o.get("f") else "m")]; b = BVH.load(D1 + "walk_normal_001.bvh"); sc = s.hip / (b["gpos"][0, b["names"].index("UpperLeg_L"), 1] * .01); anims.DATA = D1
    hal = o.get("haltung", 0.); W = anims.clip_from_bvh(c, "walk_%s_001.bvh" % st[0], 22, 56, sc, hal); N = W if st[0] == "normal" else anims.clip_from_bvh(c, "walk_normal_001.bvh", 24, 50, sc, hal); base = anims.pose_base(c, N); R = anims.clip_from_bvh(c, "run_%s_001.bvh" % st[1], 14, 32, sc, hal); I = anims.clip_idle(c, base, hal)
    def welt(cl, n):
        R = np.repeat(np.eye(3)[None], cl["n"], 0); ch = []
        while n: ch.append(n); n = s.PAR[n]
        for m in ch[::-1]:
            if m in cl["local"]: R = np.einsum("fij,fjk->fik", R, cl["local"][m])
        return R
    mitte = lambda R: (lambda u: u[0] @ u[2])(np.linalg.svd(R.mean(0)))
    for cl, vor in ((I, .0), (W, .03), (R, .16)):      # Kopf waagrecht, Oberkörper aufrecht
        for kn, soll in (("spine02", vor), ("head", vor * .3)):
            if kn not in cl["local"]: continue
            Z_ = mitte(welt(cl, kn)); w = np.arctan2(Z_[2, 1], Z_[1, 1]); cl["local"][kn] = np.einsum("fij,jk->fik", cl["local"][kn], anims.axis_angle([1, 0, 0], soll - w))
    W = anims.einheit(c, W); R = anims.einheit(c, R, "rennen")          # 1 s je Doppelschritt, Füße auf dem Boden
    for nm, cl in (("idle", I), ("walk", W), ("run", R), ("jump_air", anims.clip_jump(c, base, "air"))): anims.emit(G, c, jn, nm, cl)
    return {"walk": round(float(W["speed"]), 3), "run": round(float(R["speed"]), 3)}
if __name__ == "__main__": sys.modules["build_people"] = sys.modules["__main__"]
import people_hair, people_spec
def make(name):
    o = people_spec.P[name]; s = Person(name, o); s.koerper(); k = s.k; T = o.get("teile", {}); bot = s.hip - .02 * k
    vy, vs = s.neck - .15 * k, 1.9
    vcut = lambda c, n: n[2] > -.1 and c[2] > s.HEAD["neck01"][2] - .015 * k and c[1] > vy + abs(c[0]) * vs
    rock, unten = o.get("rock"), o.get("unten", "Pullover")
    H1 = None
    if o.get("nackt"):
        s.ub = (s.P, BT); w = s.waist + .02 * k; s.bahn("Kleid", w, s.knee + .06 * k, .012 * k, .05 * k, 0, 9, .02 * k, True, None, 72, 12, .02, .6); c, r = s.ring(w, USED & ~s.arm & ~s.hand & ~s.head_); g = np.linspace(0, 2 * np.pi, 72, endpoint=False); P_ = np.stack([c[0] + np.sin(g) * (r + .02 * k), np.full(72, w), c[1] + np.cos(g) * (r + .02 * k)], 1); s.tube(P_, .010 * k, s.near(np.vstack([P_, P_[:2]])), "Schuh", 8, True, b=.028 * k, up=[[0, 1., 0]]); people_hair.extras(s, o); fertig(s, o); return
    if o.get("kobold"): s.ohren()
    if o.get("elf") and not o.get("kobold"):      # Kissenbezug: ärmelloses Hemd bis über die Knie, Strick um den Bauch
        s.ohren(); s.ub = s.oberteil("Weste", .014 * k, s.waist - .02 * k, .10, .02 * k, None, None, 14, .006 * k, neck=-.004); s.bahn("Weste", s.waist + .03 * k, s.knee - .02 * k, .020 * k, o.get("elfweit", .05) * k, 0, 9, .02 * k, True, None, 80, 18, .010, .5)
        w = s.waist + .012 * k; c, r = s.ring(w, USED & ~s.arm & ~s.hand & ~s.head_); g = np.linspace(0, 2 * np.pi, 60, endpoint=False); r = np.interp(g, np.linspace(0, 2 * np.pi, 73), np.append(r, r[0])); P_ = np.stack([c[0] + np.sin(g) * (r + .030 * k), w + .008 * k * np.sin(g * 2 + 1), c[1] + np.cos(g) * (r + .030 * k)], 1); s.tube(P_, .011 * k, s.near(np.vstack([P_, P_[:2]])), "Hose", 8, True)
        a = P_[7]; [s.tube([a, a + np.array([.012 * q, -.03, .02]) * k * 1.6, a + np.array([.03 * q, -.11 - .02 * q, .012]) * k * 1.6], .009 * k, np.repeat(s.near(a[None]), 3, 0), "Hose", 7) for q in (-1, 1)]
        if o.get("socken"): s.schuhe("Schuh", 0.)
        people_hair.extras(s, o); fertig(s, o); s.PR = [q for q in s.PR if q["m"] not in ("Knopf", "Glas", "Stab")]; return fertig(s, o, True)
    if o.get("hemd", 1): H1 = s.oberteil("Hemd", .004 * k, s.neck - .19 * k, .02, cut=lambda c, n: (n[2] < -.3 and c[1] < s.neck - .02 * k) or abs(c[0]) > (.078 if c[1] < s.neck - .02 * k else .09) * k, neck=.03, eins=True)
    s.ub = s.oberteil(unten, .010 * k, bot if o.get("robe", 1) or not o.get("jacke") else bot, .985, .004 * k, vcut if o.get("hemd", 1) else None, None, 5 if o.get("robe", 1) else 14, .004 * k, neck=o.get("halsloch", .026), eins=bool(o.get("robe", 1)), vlinie=(vy, vs) if o.get("hemd", 1) else None)
    U0 = s.ub
    if H1: s.ub = (np.vstack([H1[0], s.ub[0]]), np.vstack([H1[1], s.ub[1] + len(H1[0])]))
    if o.get("hemd", 1): s.vrand(vy, vs, unten, o)
    if rock == "falten": s.bahn("Rock", s.waist - .01 * k, s.knee + .05 * k, .012 * k, .055 * k, 0, 24, 0, False, None, 192, 8, .003, 0, .016 * k); s.beine("Strumpf", .003, s.waist - .05 * k)
    elif rock == "kleid": s.bahn("Kleid", s.waist + .02 * k, .085 * k, .010 * k, o.get("kleidweit", .07) * k, 0, 11, .008 * k, False, None, 96, 22); s.beine("Strumpf", .003, s.ank + .15 * k)
    else: s.beine("Hose", .004 if o.get("robe", 1) else .0095, s.waist)
    if not o.get("robe", 1): s.buendchen(unten, bot, unten == "Pullover", rock)
    s.schuhe("Schuh", o.get("schaft", 0.))
    if o.get("schuerze"):
        s.bahn("Schuerze", s.waist + .03 * k, s.knee - .07 * k, .020 * k, .035 * k, .01, 5, .010 * k, True, None, 48, 18, .003, .3, 0., 1.45); s.latz(k)
        c, r = s.ring(s.waist + .03 * k, USED & ~s.arm & ~s.hand & ~s.head_); g = np.linspace(0, 2 * np.pi, 60, endpoint=False); r = np.interp(g, np.linspace(0, 2 * np.pi, 73), np.append(r, r[0])) + .022 * k; P_ = np.stack([c[0] + np.sin(g) * r, np.full(60, s.waist + .03 * k), c[1] + np.cos(g) * r], 1); s.tube(P_, .005 * k, s.near(np.vstack([P_, P_[:2]])), "Schuerze", 8, True, b=.016 * k, up=[[0, 1., 0]] * 60)
    if o.get("robe", 1): s.robe(o)
    if o.get("hemd", 1) or o.get("kragen"): s.kragen("Hemd" if o.get("hemd", 1) else unten, o.get("kragen", 1.), "Krawatte" if o.get("tie") else None)
    elif not o.get("kapuze_zu"):      # Strickbund am Hals
        c, r = s.ring(s.neck + .012 * k, USED & ~s.arm & (np.abs(s.P[:, 0]) < .075 * k), band=.02); g = np.linspace(0, 2 * np.pi, 40, endpoint=False); r = np.interp(g, np.linspace(0, 2 * np.pi, 73), np.append(r, r[0])) + .007 * k; s.tube(np.stack([c[0] + np.sin(g) * r, s.neck + .022 * k - .018 * k * np.cos(g), c[1] + np.cos(g) * r], 1), .008 * k, s.bone(spine01=.7, neck01=.3), unten, 8, True, b=.014 * k, up=[[0, 1., 0]], wear=0)
    people_hair.extras(s, o); fertig(s, o)
    if name != "peeves": s.PR = [q for q in s.PR if q["m"] not in ("Knopf", "Glas", "Stab")]; fertig(s, o, True)
def ausduennen(p, ratio, haar=False):
    if haar:      # jede dritte Haarkarte, dafür breiter
        P, T = p["P"], p["T"]; comp = np.arange(len(P)); st = np.array([0]); a = T.min(1); ends = np.flatnonzero(np.bincount(np.concatenate([T[:, 0], T[:, 1], T[:, 2]]), minlength=len(P)) == 1); start = np.unique(np.sort(ends)[::2]); start = start[::1]; lab = np.searchsorted(start, comp, "right") - 1; keep = lab % 3 == 0; Q = P.copy(); i = np.arange(0, len(P) - 1, 2); m = (P[i] + P[i + 1]) / 2; d = (P[i + 1] - P[i]) / 2 * 1.9; Q[i], Q[i + 1] = m - d, m + d; tk = keep[T].all(1); T = T[tk]
    else:
        key, inv = np.unique(np.round(p["P"], 5), axis=0, return_inverse=True); inv = inv.reshape(-1); Tw = inv[p["T"]]; Tw = Tw[(Tw[:, 0] != Tw[:, 1]) & (Tw[:, 1] != Tw[:, 2]) & (Tw[:, 0] != Tw[:, 2])]
        me = bpy.data.meshes.new("d"); me.from_pydata([tuple(v) for v in key], [], [tuple(int(i) for i in t) for t in Tw]); ob = bpy.data.objects.new("d", me); SC.collection.objects.link(ob); md = ob.modifiers.new("d", "DECIMATE"); md.ratio = ratio; md.use_collapse_triangulate = True
        e = ob.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh(); Q = np.array([v.co[:] for v in e.vertices]); T = np.array([list(q.vertices) for q in e.polygons]); bpy.data.objects.remove(ob, do_unlink=True); kd = KDTree(len(p["P"])); [kd.insert(tuple(v), i) for i, v in enumerate(p["P"])]; kd.balance(); ix = np.array([kd.find(tuple(v))[1] for v in Q])
        return dict(p, P=Q, T=T, uv=p["uv"][ix], W=p["W"][ix], N=weldn(Q, T), C=p["C"][ix])
    u = np.unique(T); r = np.zeros(len(P), int); r[u] = np.arange(len(u)); return dict(p, P=Q[u], T=r[T], uv=p["uv"][u], W=p["W"][u], N=p["N"][u], C=p["C"][u])
def fertig(s, o, fern=False):
    if fern: s.PR = [ausduennen(p, .22, p["m"] in ("Haare", "Bart")) if len(p["T"]) > 60 and p["m"] != "Braue" else p for p in s.PR]; return schreiben(s, o, s.name + "_fern")
    vis = [p for p in s.PR if p["ao"]]; allP = np.concatenate([p["P"] for p in vis]); of = np.cumsum([0] + [len(p["P"]) for p in vis[:-1]]); T = np.concatenate([p["T"] + q for p, q in zip(vis, of)]); b = bvh(allP, T); D = s.rng.normal(size=(9, 3)); D /= np.linalg.norm(D, axis=1, keepdims=True)
    for p in s.PR:
        n = len(p["P"]); ao = np.ones(n)
        if p["ao"]:
            for i in range(n):
                nn = p["N"][i]; h = 0; q = Vector(p["P"][i] + nn * .003)
                for d in D:
                    v = (d if d @ nn > 0 else -d) * .6 + nn * .4; t = b.ray_cast(q, Vector(v / np.linalg.norm(v)), .16)[3]
                    if t is not None: h += 1 - t / .16 * .6
                ao[i] = 1 - .75 * h / len(D)
        p["C"] = p["col"] if p["col"] is not None else np.stack([ao, p["wear"], p["dirt"], np.ones(n)], 1)
    s.PR = [ausduennen(p, .5) if p["m"] in ("Pullover", "Weste", "Hemd", "Hose", "Strumpf", "Kleid", "Rock") and len(p["T"]) > 2500 else p for p in s.PR]; schreiben(s, o, s.name)
def schreiben(s, o, name):
    G = Klein(); jn = []
    for n in s.order: pa = s.PAR[n]; jn.append(G.node({"name": n, "translation": (s.HEAD[n] - (s.HEAD[pa] if pa else 0)).tolist(), "children": []}))
    for n in s.order:
        if s.PAR[n]: G.j["nodes"][jn[s.BI[s.PAR[n]]]]["children"].append(jn[s.BI[n]])
    ibm = np.tile(np.eye(4), (len(s.order), 1, 1)); ibm[:, 3, :3] = -np.array([s.HEAD[n] for n in s.order]); meshes = {}
    for p in s.PR: meshes.setdefault("Stab" if p["m"].startswith("Stab") else "Figur", {}).setdefault(p["m"], []).append(p)
    prims = {}; tot = 0
    for mn, gr in meshes.items():
        prims[mn] = []
        for m, L in gr.items():
            of = np.cumsum([0] + [len(p["P"]) for p in L[:-1]]); cat = lambda q: np.concatenate([p[q] for p in L]); W = cat("W"); ix = np.argsort(-W, 1)[:, :4]; w = np.take_along_axis(W, ix, 1); w = w / np.maximum(w.sum(1, keepdims=True), 1e-9); I = np.concatenate([p["T"] + q for p, q in zip(L, of)]); tot += len(I)
            prims[mn].append(dict(pos=cat("P"), nrm=cat("N"), uv=cat("uv"), col=cat("C"), idx=I, joints=ix, weights=w, material=G.material({"name": m, "pbrMetallicRoughness": {"roughnessFactor": .9, "metallicFactor": 0}, "doubleSided": m in ("Haare", "Bart")})))
    sk = G.skin(jn, ibm, jn[0]); G.node({"name": "Skeleton", "children": [jn[0]]}, root=True)
    for mn, L in prims.items(): G.node({"name": mn, "mesh": G.mesh(mn, L), "skin": sk}, root=True)
    c = anims.setup(s.order, s.PAR, s.HEAD, s.TAIL); an = bewegung(G, c, jn, s, o); G.save(os.path.join(OUT, name + ".glb")); inf = {"farben": o["farben"], "h": round(float(max(p["P"][:, 1].max() for p in s.PR)), 3), "huefte": round(float(s.hip), 3), "anim": an}
    for q in ("haut", "alt", "rot", "sommer", "stoppel", "iris", "lippe", "schatten", "narbe", "gold"):
        if q in o: inf[q] = o[q]
    if name == s.name: json.dump(inf, open(os.path.join(OUT, s.name + ".json"), "w"))
    print("OK", name, tot, "Dreiecke, Höhe %.2f" % inf["h"], flush=True)
def nur_gang(name):      # tauscht nur die Animationen in den fertigen Dateien aus (schnell)
    o = people_spec.P[name]; s = Person(name, o); c = anims.setup(s.order, s.PAR, s.HEAD, s.TAIL); J = os.path.join(OUT, name + ".json"); inf = json.load(open(J))
    for x in ("", "_fern"):
        f = os.path.join(OUT, name + x + ".glb")
        if not os.path.exists(f): continue
        G = gltf.load(f); by = {n.get("name"): i for i, n in enumerate(G.j["nodes"])}; G.j["animations"] = []; inf["anim"] = bewegung(G, c, [by[n] for n in s.order], s, o); G.aufraeumen(); G.save(f)
    json.dump(inf, open(J, "w")); print("Gang", name, inf["anim"], flush=True)
if __name__ == "__main__":
    a = [x for x in sys.argv[1:] if not x.startswith("-")] or list(people_spec.P)
    for n in a:
        try: nur_gang(n) if "--gang" in sys.argv else make(n)
        except Exception as e:
            import traceback; print("FEHLER", n); traceback.print_exc()
