# Animationen: Gehen/Rennen aus Motion-Capture (Bandai Namco Research Motiondataset 2, Stil "elderly", CC BY-NC 4.0)
# auf das MakeHuman-Skelett übertragen; Stehen und Springen selbst gebaut.
import numpy as np
import bvh

DATA = "/home/user/makehumancommunity/bandai/dataset/Bandai-Namco-Research-Motiondataset-2/data/"
MAP = {  # Ziel <- Quelle
    "root": "Hips", "spine04": "Spine", "spine02": "Chest", "neck01": "Neck", "head": "Head",
    "clavicle.L": "Shoulder_L", "upperarm01.L": "UpperArm_L", "lowerarm01.L": "LowerArm_L", "wrist.L": "Hand_L",
    "clavicle.R": "Shoulder_R", "upperarm01.R": "UpperArm_R", "lowerarm01.R": "LowerArm_R", "wrist.R": "Hand_R",
    "upperleg01.L": "UpperLeg_L", "lowerleg01.L": "LowerLeg_L", "foot.L": "Foot_L",
    "upperleg01.R": "UpperLeg_R", "lowerleg01.R": "LowerLeg_R", "foot.R": "Foot_R",
}
DISTRIBUTE = {"spine04", "spine02", "neck01", "head"}   # Drehung über Zwischenknochen verteilen

# ---------- Quaternion/Matrix ----------
def rot_between(a, b):
    a = a / np.linalg.norm(a); b = b / np.linalg.norm(b)
    v = np.cross(a, b); c = a @ b
    if c < -0.9999:
        ax = np.cross(a, [1, 0, 0]);
        if np.linalg.norm(ax) < 1e-3:
            ax = np.cross(a, [0, 1, 0])
        ax /= np.linalg.norm(ax)
        return axis_angle(ax, np.pi)
    vx = np.array([[0, -v[2], v[1]], [v[2], 0, -v[0]], [-v[1], v[0], 0]])
    return np.eye(3) + vx + vx @ vx / (1 + c)

def axis_angle(ax, ang):
    ax = np.asarray(ax, float); ax = ax / np.linalg.norm(ax)
    K = np.array([[0, -ax[2], ax[1]], [ax[2], 0, -ax[0]], [-ax[1], ax[0], 0]])
    return np.eye(3) + np.sin(ang) * K + (1 - np.cos(ang)) * K @ K

def mat2quat(m):
    # (n,3,3) -> (n,4) xyzw
    m = np.asarray(m)
    q = np.zeros((len(m), 4))
    tr = m[:, 0, 0] + m[:, 1, 1] + m[:, 2, 2]
    for i in range(len(m)):
        M = m[i]
        if tr[i] > 0:
            s = np.sqrt(tr[i] + 1.0) * 2
            q[i] = [(M[2, 1] - M[1, 2]) / s, (M[0, 2] - M[2, 0]) / s, (M[1, 0] - M[0, 1]) / s, 0.25 * s]
        elif M[0, 0] > M[1, 1] and M[0, 0] > M[2, 2]:
            s = np.sqrt(1.0 + M[0, 0] - M[1, 1] - M[2, 2]) * 2
            q[i] = [0.25 * s, (M[0, 1] + M[1, 0]) / s, (M[0, 2] + M[2, 0]) / s, (M[2, 1] - M[1, 2]) / s]
        elif M[1, 1] > M[2, 2]:
            s = np.sqrt(1.0 + M[1, 1] - M[0, 0] - M[2, 2]) * 2
            q[i] = [(M[0, 1] + M[1, 0]) / s, 0.25 * s, (M[1, 2] + M[2, 1]) / s, (M[0, 2] - M[2, 0]) / s]
        else:
            s = np.sqrt(1.0 + M[2, 2] - M[0, 0] - M[1, 1]) * 2
            q[i] = [(M[0, 2] + M[2, 0]) / s, (M[1, 2] + M[2, 1]) / s, 0.25 * s, (M[1, 0] - M[0, 1]) / s]
    q /= np.linalg.norm(q, axis=1, keepdims=True)
    # Vorzeichen stetig halten
    for i in range(1, len(q)):
        if q[i] @ q[i - 1] < 0:
            q[i] = -q[i]
    return q

def mat_pow(M, f):
    # Drehung um den Bruchteil f
    out = np.zeros_like(M)
    for i in range(len(M)):
        R = M[i]
        ang = np.arccos(np.clip((np.trace(R) - 1) / 2, -1, 1))
        if ang < 1e-6:
            out[i] = np.eye(3); continue
        ax = np.array([R[2, 1] - R[1, 2], R[0, 2] - R[2, 0], R[1, 0] - R[0, 1]]) / (2 * np.sin(ang))
        out[i] = axis_angle(ax, ang * f)
    return out

# ---------- Übertragung ----------
class Ctx:
    pass

def setup(order, parents, HEAD, TAIL):
    c = Ctx()
    c.order, c.par, c.HEAD, c.TAIL = order, parents, HEAD, TAIL
    c.BI = {n: i for i, n in enumerate(order)}
    def mapped_anc(n):
        p = parents[n]; chain = []
        while p and p not in MAP:
            chain.append(p); p = parents[p]
        return p, chain[::-1]
    c.manc = {n: mapped_anc(n) for n in MAP}
    return c

def tgt_dir(c, n):
    # Zielrichtung des Segments: Kopf -> Kopf des nächsten abgebildeten Kindes (oder Schwanz)
    kids = [m for m in MAP if c.manc[m][0] == n]
    nxt = {"root": "spine04", "spine04": "spine02", "spine02": "neck01", "neck01": "head", "clavicle.L": "upperarm01.L", "clavicle.R": "upperarm01.R"}
    if n in nxt:
        return c.HEAD[nxt[n]] - c.HEAD[n]
    if n.startswith("wrist"):
        return c.HEAD["finger3-1." + n[-1]] - c.HEAD[n]
    if n.startswith("foot"):
        return c.TAIL[n] - c.HEAD[n]
    if n == "head":
        return c.TAIL[n] - c.HEAD[n]
    if len(kids) == 1:
        return c.HEAD[kids[0]] - c.HEAD[n]
    return c.TAIL[n] - c.HEAD[n]

def src_dir(b, j, f):
    names = b["names"]
    kids = [k for k, p in enumerate(b["parents"]) if p == j]
    nm = names[j]
    pick = {"Hips": "Spine", "Chest": "Neck", "Shoulder_L": "UpperArm_L", "Shoulder_R": "UpperArm_R"}
    if nm in pick:
        k = names.index(pick[nm])
    else:
        k = kids[0]
    d = b["gpos"][f, k] - b["gpos"][f, j]
    if np.linalg.norm(d) < 1e-6:   # End Site ohne Länge: Richtung des Elternsegments fortsetzen
        d = b["gpos"][f, j] - b["gpos"][f, b["parents"][j]]
    return d

def retarget(c, b, frames, ref):
    names = b["names"]
    G = b["grot"]
    T = {}
    for n, sname in MAP.items():
        j = names.index(sname)
        A = rot_between(src_dir(b, j, ref), tgt_dir(c, n))
        M = G[ref, j].T @ A.T
        T[n] = G[frames, j] @ M
    local = {}
    for n in MAP:
        a, chain = c.manc[n]
        rel = T[n] if a is None else np.einsum("fji,fjk->fik", T[a], T[n])
        if n in DISTRIBUTE and chain:
            part = mat_pow(rel, 1.0 / (len(chain) + 1))
            for m in chain:
                local[m] = part
            local[n] = part
        else:
            local[n] = rel
    return local

def find_cycle(b, lo, hi, pmin, pmax):
    names = b["names"]
    h = names.index("Hips")
    rel = (b["gpos"] - b["gpos"][:, h:h + 1]).reshape(b["nf"], -1)
    best = (1e18, 0, 0)
    for P in range(pmin, pmax):
        for f0 in range(lo, hi - P):
            d = np.linalg.norm(rel[f0] - rel[f0 + P])
            if d < best[0]:
                best = (d, f0, P)
    return best[1], best[2]

def finger_curl(c, local, nf, amount=1.0):
    for side in ("L", "R"):
        palm = np.array([0, -1.0, 0])
        for fi in range(1, 6):
            for k, ang in ((1, 0.35), (2, 0.5), (3, 0.35)):
                n = "finger%d-%d.%s" % (fi, k, side)
                if n not in c.BI:
                    continue
                d = c.TAIL[n] - c.HEAD[n]; d /= np.linalg.norm(d)
                nn = palm - d * (palm @ d)
                ax = np.cross(d, nn)
                a = ang * amount * (0.5 if fi == 1 else 1.0)
                local[n] = np.repeat(axis_angle(ax, a)[None], nf, 0)

def add_rot(local, n, R):
    if n in local:
        local[n] = np.einsum("ij,fjk->fik", R, local[n]) if R.ndim == 2 else np.einsum("fij,fjk->fik", R, local[n])
    else:
        local[n] = R if R.ndim == 3 else R[None]

def clip_from_bvh(c, fname, pmin, pmax, scale_y, stoop):
    b = bvh.load(DATA + fname)
    nf = b["nf"]
    f0, P = find_cycle(b, nf // 4, 3 * nf // 4, pmin, pmax)
    frames = np.arange(f0, f0 + P + 1)
    # Referenzbild: Füße am nächsten beieinander
    names = b["names"]
    fl, fr = names.index("Foot_L"), names.index("Foot_R")
    ref = frames[np.argmin(np.linalg.norm(b["gpos"][frames, fl] - b["gpos"][frames, fr], axis=1))]
    local = retarget(c, b, frames, ref)
    # Becken aufrichten: mittlere Drehung der Wurzel herausnehmen, Kinder gleichen aus (Welt-Haltung bleibt)
    U, _, Vt = np.linalg.svd(local["root"].mean(0))
    Rbar = U @ Vt
    local["root"] = np.einsum("fij,jk->fik", local["root"], Rbar.T)
    for n in c.order:
        if c.par.get(n) == "root":
            local[n] = np.einsum("ij,fjk->fik", Rbar, local[n]) if n in local else np.repeat(Rbar[None], len(frames), 0)
    # Wurzelbewegung: auf der Stelle, Höhe skaliert
    h = names.index("Hips")
    hp = b["gpos"][frames, h] * 0.01
    t = np.linspace(0, 1, len(frames))
    lin = hp[0] + (hp[-1] - hp[0]) * t[:, None]
    speed = np.linalg.norm((hp[-1] - hp[0])[[0, 2]]) / (P * b["ft"])
    off = (hp - lin) * scale_y
    off[:, 1] = (hp[:, 1] - hp[:, 1].mean()) * scale_y
    # leichte Glättung der Schleife: letztes Bild = erstes
    for n in local:
        local[n][-1] = local[n][0]
    off[-1] = off[0]
    # Filch-Haltung: gebeugter Rücken, Kopf vor
    add_rot(local, "spine03", axis_angle([1, 0, 0], stoop))
    add_rot(local, "neck02", axis_angle([1, 0, 0], -stoop * 1.2 - 0.12))
    finger_curl(c, local, len(frames))
    return {"local": local, "root_off": off, "dt": b["ft"], "n": len(frames), "speed": speed * scale_y}

def pose_base(c, src):
    # Mittelwert einer Schleife als Grundhaltung (Arme hängend); Beine senkrecht wie in der Ruhelage
    out = {}
    for n, R in src["local"].items():
        M = R.mean(0)
        U, _, Vt = np.linalg.svd(M)
        out[n] = U @ Vt
    def world(n):
        R = np.eye(3)
        chain = []
        while n:
            chain.append(n); n = c.par.get(n)
        for m in reversed(chain):
            R = R @ out.get(m, np.eye(3))
        return R
    for side in ("L", "R"):
        p = c.par["upperleg01." + side]
        out["upperleg01." + side] = world(p).T
        for k in ("upperleg02.", "lowerleg01.", "lowerleg02.", "foot.", "toe1-1."):
            if k + side in c.BI:
                out[k + side] = np.eye(3)
    return out

def clip_idle(c, base, stoop):
    n = 121
    t = np.linspace(0, 4.0, n)
    local = {}
    for k, R in base.items():
        local[k] = np.repeat(R[None], n, 0)
    br = np.sin(t * 2 * np.pi / 4.0)
    sway = np.sin(t * 2 * np.pi / 4.0 + 0.7)
    for k, amp in (("spine04", 0.012), ("spine02", 0.018)):
        Rs = np.stack([axis_angle([1, 0, 0], -amp * x) for x in br])
        add_rot(local, k, Rs)
    Rh = np.stack([axis_angle([0, 1, 0], 0.05 * np.sin(x * 2 * np.pi / 4.0 * 0.5)) @ axis_angle([1, 0, 0], 0.03 * np.sin(x * 2 * np.pi / 4.0 + 1.0)) for x in t])
    add_rot(local, "head", Rh)
    Rr = np.stack([axis_angle([0, 0, 1], 0.015 * x) for x in sway])
    add_rot(local, "root", Rr)
    for side, s in (("L", 1), ("R", -1)):
        add_rot(local, "upperleg01." + side, np.stack([axis_angle([0, 0, 1], -0.015 * x * s) for x in sway]))
    off = np.zeros((n, 3)); off[:, 0] = 0.006 * sway; off[:, 1] = 0.002 * br - 0.005
    for k in local:
        local[k][-1] = local[k][0]
    return {"local": local, "root_off": off, "dt": 4.0 / (n - 1), "n": n}

def clip_jump(c, base, kind):
    # Absprung (0.3 s), Flug (Schleife), Landung (0.35 s)
    if kind == "start":
        keys = [(0.0, 0.0, 0.0), (0.16, 1.0, 0.2), (0.3, -0.2, 1.0)]
    elif kind == "air":
        keys = [(0.0, 0.25, 1.0), (0.5, 0.45, 1.0), (1.0, 0.25, 1.0)]
    else:
        keys = [(0.0, 0.2, 1.0), (0.1, 1.1, 0.4), (0.4, 0.0, 0.0)]
    T = keys[-1][0]
    n = int(T * 30) + 1
    t = np.linspace(0, T, n)
    crouch = np.interp(t, [k[0] for k in keys], [k[1] for k in keys])
    arms = np.interp(t, [k[0] for k in keys], [k[2] for k in keys])
    local = {k: np.repeat(R[None], n, 0) for k, R in base.items()}
    for side in ("L", "R"):
        add_rot(local, "upperleg01." + side, np.stack([axis_angle([1, 0, 0], -0.9 * x) for x in crouch]))
        add_rot(local, "lowerleg01." + side, np.stack([axis_angle([1, 0, 0], 1.6 * x) for x in crouch]))
        add_rot(local, "foot." + side, np.stack([axis_angle([1, 0, 0], -0.7 * x) for x in crouch]))
        s = 1.0 if side == "L" else -1.0
        add_rot(local, "upperarm01." + side, np.stack([axis_angle([0, 0, 1], s * 0.55 * a) @ axis_angle([1, 0, 0], -0.2 * a) for a in arms]))
        add_rot(local, "lowerarm01." + side, np.stack([axis_angle([1, 0, 0], -0.35 * a) for a in arms]))
    add_rot(local, "spine04", np.stack([axis_angle([1, 0, 0], 0.35 * x) for x in crouch]))
    add_rot(local, "neck01", np.stack([axis_angle([1, 0, 0], -0.25 * x) for x in crouch]))
    leg = c.HEAD["root"][1]
    off = np.zeros((n, 3)); off[:, 1] = -leg * (1 - np.cos(0.9 * crouch)) * 0.75
    return {"local": local, "root_off": off, "dt": T / (n - 1), "n": n}

def emit(G, c, jnodes, name, clip):
    times = np.arange(clip["n"]) * clip["dt"]
    ch = []
    for n, R in clip["local"].items():
        if n not in c.BI:
            continue
        ch.append((jnodes[c.BI[n]], "rotation", mat2quat(R)))
    root_rest = c.HEAD["root"] - 0
    tr = root_rest[None] + clip["root_off"]
    ch.append((jnodes[c.BI["root"]], "translation", tr))
    G.animation(name, times, ch)

def crouchify(c, clip, amount, stoop):
    # Schleichen: Knie/Hüfte gebeugt, Oberkörper vor, Kopf hoch, Arme leicht vor dem Körper
    n = clip["n"]
    local = {k: v.copy() for k, v in clip["local"].items()}
    for k in list(c.BI):
        if k.startswith(("upperleg01", "lowerleg01", "foot.", "upperarm01", "lowerarm01", "spine0", "neck01")) and k not in local:
            local[k] = np.repeat(np.eye(3)[None], n, 0)
    for side in ("L", "R"):
        add_rot(local, "upperleg01." + side, axis_angle([1, 0, 0], -0.55 * amount))
        add_rot(local, "lowerleg01." + side, axis_angle([1, 0, 0], 0.95 * amount))
        add_rot(local, "foot." + side, axis_angle([1, 0, 0], -0.4 * amount))
        s = 1.0 if side == "L" else -1.0
        add_rot(local, "upperarm01." + side, axis_angle([1, 0, 0], -0.35 * amount) @ axis_angle([0, 0, 1], s * 0.12))
        add_rot(local, "lowerarm01." + side, axis_angle([1, 0, 0], -0.7 * amount))
    add_rot(local, "spine04", axis_angle([1, 0, 0], stoop))
    add_rot(local, "spine02", axis_angle([1, 0, 0], stoop * 0.6))
    add_rot(local, "neck01", axis_angle([1, 0, 0], -stoop * 1.3))
    off = clip["root_off"].copy()
    leg = c.HEAD["root"][1]
    off[:, 1] = off[:, 1] * 0.6 - leg * 0.13 * amount
    off[:, 2] -= 0.04 * amount
    return {"local": local, "root_off": off, "dt": clip["dt"], "n": n, "speed": clip.get("speed", 0)}

def clip_climb(c, base):
    # Hochziehen: Arme hoch an die Kante, Zug nach oben, Knie hoch, aufrichten (Dauer = T1+T2 = 0.95 s)
    T = 0.95
    n = int(T * 30) + 1
    t = np.linspace(0, T, n)
    k = t / T
    reach = np.interp(k, [0, 0.15, 0.55, 0.8, 1.0], [0.2, 1.0, 0.9, 0.35, 0.0])
    pull = np.interp(k, [0, 0.2, 0.6, 0.85, 1.0], [0.0, 0.1, 1.0, 0.6, 0.0])
    knee = np.interp(k, [0, 0.4, 0.65, 0.85, 1.0], [0.0, 0.3, 1.0, 0.5, 0.0])
    local = {kk: np.repeat(R[None], n, 0) for kk, R in base.items()}
    for side in ("L", "R"):
        s = 1.0 if side == "L" else -1.0
        add_rot(local, "upperarm01." + side, np.stack([axis_angle([1, 0, 0], -2.4 * r) @ axis_angle([0, 0, 1], s * 0.25 * r) for r in reach]))
        add_rot(local, "lowerarm01." + side, np.stack([axis_angle([1, 0, 0], -1.3 * p) for p in pull]))
        kn = knee if side == "R" else np.interp(k, [0, 0.5, 0.75, 0.9, 1.0], [0.0, 0.2, 0.7, 0.9, 0.0])
        add_rot(local, "upperleg01." + side, np.stack([axis_angle([1, 0, 0], -1.4 * x) for x in kn]))
        add_rot(local, "lowerleg01." + side, np.stack([axis_angle([1, 0, 0], 1.9 * x) for x in kn]))
    add_rot(local, "spine04", np.stack([axis_angle([1, 0, 0], 0.45 * p) for p in pull]))
    add_rot(local, "neck01", np.stack([axis_angle([1, 0, 0], -0.3 * r) for r in reach]))
    off = np.zeros((n, 3)); off[:, 2] = -0.12 * reach
    return {"local": local, "root_off": off, "dt": T / (n - 1), "n": n}

def build(G, jnodes, order, BI, HEAD, TAIL, parents=None):
    if parents is None:
        import json, mh
        d = json.load(open(mh.MH + "/rigs/default.mhskel"))["bones"]
        parents = {n: d[n]["parent"] for n in order}
    c = setup(order, parents, HEAD, TAIL)
    hip_t = HEAD["upperleg01.L"][1]
    b = bvh.load(DATA + "dataset-2_walk_elderly_001.bvh")
    hip_s = b["gpos"][0, b["names"].index("UpperLeg_L"), 1] * 0.01
    sc = hip_t / hip_s
    walk = clip_from_bvh(c, "dataset-2_walk_active_001.bvh", 24, 46, sc, 0.1)
    run = clip_from_bvh(c, "dataset-2_run_masculine_001.bvh", 14, 30, sc, 0.08)
    slow = clip_from_bvh(c, "dataset-2_walk_normal_001.bvh", 26, 50, sc, 0.1)
    base = pose_base(c, walk)
    idle = clip_idle(c, base, 0.18)
    # rechter Arm hält die Laterne: Schwung dämpfen, Unterarm leicht angewinkelt
    for cl, k in ((walk, 0.35), (run, 0.5), (slow, 0.3)):
        for n in ("upperarm01.R", "lowerarm01.R"):
            if n in cl["local"] and n in base:
                Bm = base[n]
                cl["local"][n] = np.einsum("ij,fjk->fik", Bm, mat_pow(np.einsum("ji,fjk->fik", Bm, cl["local"][n]), k))
    sneak = crouchify(c, slow, 1.0, 0.32)
    sneak["speed"] = slow["speed"] * 0.8
    sneak_idle = crouchify(c, idle, 1.0, 0.32)
    for nm, cl in (("idle", idle), ("walk", walk), ("run", run), ("sneak", sneak), ("sneak_idle", sneak_idle),
                   ("jump_start", clip_jump(c, base, "start")), ("jump_air", clip_jump(c, base, "air")),
                   ("jump_land", clip_jump(c, base, "land")), ("climb", clip_climb(c, base))):
        emit(G, c, jnodes, nm, cl)
    print("Geschwindigkeit gehen %.2f m/s, rennen %.2f m/s, schleichen %.2f, Skala %.2f" % (walk["speed"], run["speed"], sneak["speed"], sc))
    return {"walk": float(walk["speed"]), "run": float(run["speed"]), "sneak": float(sneak["speed"])}
