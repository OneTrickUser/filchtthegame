# Filchs Mopp: Ursprung = Boden unter dem Kopf, Stiel zeigt nach +Y (1,42 m). Holzstiel mit Drehkörper, Eisenklemme, Baumwollfransen.
import bpy, bmesh, math, os, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gltf
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "char", "mopp.glb")
rng = np.random.default_rng(5); G = gltf.GLB()
def vn(P, T):
    N = np.zeros_like(P); f = np.cross(P[T[:, 1]] - P[T[:, 0]], P[T[:, 2]] - P[T[:, 0]])
    for k in range(3): np.add.at(N, T[:, k], f)
    return N / np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-9)
def tube(C, R, seg=12):
    C = np.asarray(C, float); R = np.broadcast_to(np.asarray(R, float), (len(C),)); d = np.gradient(C, axis=0); d /= np.linalg.norm(d, axis=1, keepdims=True)
    a0 = np.array([1.0, 0, 0]) if abs(d[0][0]) < .8 else np.array([0, 0, 1.0]); P = []; U = []; L = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(C, axis=0), axis=1))])
    for i in range(len(C)):
        e1 = np.cross(d[i], a0); e1 /= np.linalg.norm(e1); e2 = np.cross(d[i], e1)
        for s in range(seg + 1):
            t = 2 * np.pi * s / seg; P.append(C[i] + R[i] * (np.cos(t) * e1 + np.sin(t) * e2)); U.append([s / seg, L[i]])
    T = []
    for i in range(len(C) - 1):
        for s in range(seg): a = i * (seg + 1) + s; b = a + seg + 1; T += [[a, a + 1, b], [a + 1, b + 1, b]]
    P = np.array(P); T = np.array(T); N = vn(P, T); c = np.repeat(C, seg + 1, 0)
    if ((P - c) * N).sum() < 0: T = T[:, ::-1]; N = -N
    return P, N, np.array(U), T
def join(L):
    o = np.cumsum([0] + [len(l[0]) for l in L[:-1]]); return [np.concatenate([l[k] for l in L]) for k in range(3)] + [np.concatenate([l[3] + q for l, q in zip(L, o)])]
def mat(n, c, m, r): return G.material({"name": n, "doubleSided": True, "pbrMetallicRoughness": {"baseColorFactor": [*c, 1], "metallicFactor": m, "roughnessFactor": r}})
pr = []
def add(L, m): P, N, U, T = join(L); pr.append({"pos": P, "nrm": N, "uv": U, "idx": T, "material": m})
y = np.linspace(.135, 1.42, 26); C = np.stack([.004 * np.sin(y * 5), y, .003 * np.sin(y * 7 + 1)], 1); R = .0125 + .0008 * np.sin(y * 21); R[-2:] = [.0125, .006]
add([tube(C, R, 14)], mat("Mopp_Holz", (.105, .052, .022), 0, .6))
iron = mat("Laterne_Eisen", (.1, .1, .1), 1, .5)
add([tube([[0, .10, 0], [0, .128, 0], [0, .132, 0], [0, .17, 0], [0, .172, 0]], [.034, .034, .024, .017, .014], 18), tube([[-.075, .105, 0], [.075, .105, 0]], [.011, .011], 10)] + [tube([[x, .092, 0], [x, .118, 0]], [.0145, .0145], 10) for x in (-.07, .07)], iron)
S = []
for i in range(150):
    x = rng.uniform(-.07, .07); side = 1 if i % 2 else -1; a = rng.normal(0, .5); L = rng.uniform(.13, .20); out = np.array([x * 1.1 + .05 * a, 0, side * rng.uniform(.25, 1.0)]); out[2] *= .13; out[0] += .02 * a
    t = np.linspace(0, 1, 8)[:, None]; p0 = np.array([x, .105, side * .006]); q = p0 + out * t ** .75 + np.array([0, -1, 0]) * np.minimum(L * t * (1.4 - .5 * t), .098 - .012 * rng.random())
    q[:, 1] = np.maximum(q[:, 1], .006 + .02 * rng.random()); q += np.sin(t * rng.uniform(4, 9) + rng.uniform(0, 6)) * .004 * [1, 0, 1]
    S.append(tube(q, np.linspace(.0052, .0045, 8), 5))
add(S, mat("Mopp_Garn", (.30, .27, .21), 0, .95))
G.node({"name": "Mopp", "mesh": G.mesh("Mopp", pr)}, root=True); G.save(OUT); print("OK", sum(len(p["pos"]) for p in pr))
