# MakeHuman-Grundnetz (CC0) laden, Targets anwenden, Skelett und Gewichte berechnen
import json, os
import numpy as np

MH = os.environ.get("MH_DATA", "/home/user/makehumancommunity/makehuman/makehuman/data")

def load_obj(path=MH + "/3dobjs/base.obj"):
    V, VT, faces = [], [], []
    grp = None
    for line in open(path):
        if line.startswith("v "):
            V.append([float(x) for x in line.split()[1:4]])
        elif line.startswith("vt "):
            VT.append([float(x) for x in line.split()[1:3]])
        elif line.startswith("g "):
            grp = line.split()[1]
        elif line.startswith("f "):
            vs, ts = [], []
            for c in line.split()[1:]:
                a = c.split("/")
                vs.append(int(a[0]) - 1); ts.append(int(a[1]) - 1 if len(a) > 1 and a[1] else -1)
            faces.append((grp, vs, ts))
    return np.array(V), np.array(VT), faces

def read_target(path):
    idx, d = [], []
    for line in open(path):
        if line[0] in "#\n":
            continue
        p = line.split()
        idx.append(int(p[0])); d.append([float(p[1]), float(p[2]), float(p[3])])
    return np.array(idx, int), np.array(d)

def apply(V, rel, w):
    if abs(w) < 1e-6:
        return
    p = MH + "/targets/" + rel + ".target"
    if not os.path.exists(p):
        print("FEHLT:", rel); return
    i, d = read_target(p)
    if len(i):
        V[i] += d * w

def macro(V, age=0.5, muscle=0.5, weight=0.5, race="caucasian"):
    def tri(v):  # min/average/max
        if v < 0.5:
            return {"min": (0.5 - v) / 0.5, "average": v / 0.5, "max": 0.0}
        return {"min": 0.0, "average": (1 - v) / 0.5, "max": (v - 0.5) / 0.5}
    if age >= 0.5:
        ag = {"young": (1 - age) / 0.5, "old": (age - 0.5) / 0.5}
    else:
        ag = {"child": (0.5 - age) / 0.5, "young": age / 0.5}
    mu, we = tri(muscle), tri(weight)
    for a, wa in ag.items():
        for m, wm in mu.items():
            for w, ww in we.items():
                apply(V, "macrodetails/universal-male-%s-%smuscle-%sweight" % (a, m, w), wa * wm * ww)
        apply(V, "macrodetails/%s-male-%s" % (race, a), wa)

def skeleton(V):
    d = json.load(open(MH + "/rigs/default.mhskel"))
    J = {k: V[v].mean(axis=0) for k, v in d["joints"].items()}
    bones = {}
    for name, b in d["bones"].items():
        bones[name] = {"parent": b["parent"], "head": J[b["head"]], "tail": J[b["tail"]]}
    # Reihenfolge: Eltern vor Kindern
    order, seen = [], set()
    def visit(n):
        if n in seen:
            return
        p = bones[n]["parent"]
        if p:
            visit(p)
        seen.add(n); order.append(n)
    for n in bones:
        visit(n)
    return bones, order

def weights(order, nverts):
    d = json.load(open(MH + "/rigs/default_weights.mhw"))["weights"]
    W = np.zeros((nverts, len(order)), np.float32)
    bi = {n: i for i, n in enumerate(order)}
    for b, lst in d.items():
        if b not in bi:
            continue
        for v, w in lst:
            if v < nverts:
                W[v, bi[b]] = w
    return W

def fit_proxy(mhclo, V):
    base = os.path.dirname(mhclo)
    refs, scale, obj = [], {}, None
    mode = None
    for line in open(mhclo):
        p = line.split()
        if not p or p[0].startswith("#"):
            continue
        if p[0] in ("x_scale", "y_scale", "z_scale"):
            a, b, dist = int(p[1]), int(p[2]), float(p[3])
            ax = "xyz".index(p[0][0])
            scale[ax] = abs(V[a, ax] - V[b, ax]) / dist
        elif p[0] == "obj_file":
            obj = os.path.join(base, p[1])
        elif p[0] == "verts":
            mode = "v"
        elif mode == "v" and len(p) == 9:
            refs.append([float(x) for x in p])
        elif mode == "v" and len(p) == 1:
            refs.append([float(p[0]), 0, 0, 1, 0, 0, 0, 0, 0])
        elif mode == "v" and len(p) not in (1, 9):
            mode = None
    r = np.array(refs)
    i = r[:, :3].astype(int)
    w = r[:, 3:6]
    off = r[:, 6:9] * np.array([scale.get(0, 1), scale.get(1, 1), scale.get(2, 1)])
    P = (V[i] * w[:, :, None]).sum(1) + off
    PV, PT, PF = load_obj(obj)
    return P, PT, PF, i, w
