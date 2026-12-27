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

def _heading(b):
    # Blickrichtung (Gierwinkel) je Bild aus den Hüftgelenken
    n = b["names"]; d = b["gpos"][:, n.index("UpperLeg_L")] - b["gpos"][:, n.index("UpperLeg_R")]
    w = np.unwrap(np.arctan2(-d[:, 2], d[:, 0]))
    k = np.ones(9) / 9.0
    return np.convolve(np.pad(w, 4, mode="edge"), k, "valid")

def find_cycle(b, lo, hi, pmin, pmax):
    # Ganzer Doppelschritt: von „linker Fuß geht nach vorn vorbei“ bis zum nächsten Mal, die ähnlichste Stelle gewinnt
    n = b["names"]; h = n.index("Hips"); w = _heading(b); nf = b["nf"]
    rel = b["gpos"] - b["gpos"][:, h:h + 1]
    c, s = np.cos(-w), np.sin(-w)
    X = rel[..., 0] * c[:, None] + rel[..., 2] * s[:, None]; Z = -rel[..., 0] * s[:, None] + rel[..., 2] * c[:, None]
    rel = np.stack([X, rel[..., 1], Z], -1)
    vel = np.gradient(rel, axis=0) * 4.0
    d = Z[:, n.index("Foot_L")] - Z[:, n.index("Foot_R")]
    tempo = np.linalg.norm(np.gradient(b["gpos"][:, h], axis=0)[:, [0, 2]], axis=1); lahm = tempo < 0.6 * np.percentile(tempo, 80)
    up = [i for i in range(2, nf - 3) if d[i] <= 0 < d[i + 1] and d[min(i + 3, nf - 1)] > d[max(i - 3, 0)] + 3]
    best = (1e18, 0, 0)
    for i, a in enumerate(up[:-1]):
        for q in range(-3, 4):
            e = up[i + 1] + q
            if e >= nf or e - a < 12:
                continue
            m = np.linalg.norm(rel[a] - rel[e]) + np.linalg.norm(vel[a] - vel[e]) + 60.0 * abs(w[e] - w[a]) + 120.0 * lahm[a:e].mean()
            if m < best[0]:
                best = (m, a, e - a)
    assert best[2], "kein ganzer Schritt gefunden"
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
    # Schleife schließen: den Rest-Unterschied gleichmäßig über den ganzen Schritt verteilen
    for n in local:
        E = local[n][0] @ local[n][-1].T
        for i in range(len(frames)):
            local[n][i] = mat_pow(E[None], i / (len(frames) - 1.0))[0] @ local[n][i]
    off = off + (off[0] - off[-1])[None] * t[:, None]
    # Filch-Haltung: gebeugter Rücken, Kopf vor
    add_rot(local, "spine03", axis_angle([1, 0, 0], stoop))
    add_rot(local, "neck02", axis_angle([1, 0, 0], -stoop * 1.2 - 0.12))
    finger_curl(c, local, len(frames))
    return {"local": local, "root_off": off, "dt": b["ft"], "n": len(frames), "speed": speed * scale_y}

# ---------- Gang nachbearbeiten ----------
def fk(c, clip, names):
    # Weltposition der Knochen (ohne Wurzelversatz)
    n = clip["n"]; RW, PW = {}, {}
    def go(m):
        if m in RW:
            return
        p = c.par.get(m); L = clip["local"].get(m)
        if L is None: L = np.repeat(np.eye(3)[None], n, 0)
        if not p:
            RW[m] = L; PW[m] = np.repeat(c.HEAD[m][None], n, 0); return
        go(p); PW[m] = PW[p] + np.einsum("fij,j->fi", RW[p], c.HEAD[m] - c.HEAD[p]); RW[m] = np.einsum("fij,fjk->fik", RW[p], L)
    for m in names: go(m)
    return PW, RW

def _glatt(x, k):
    # geschlossene Schleife glätten (letztes Bild = erstes)
    y = x[:-1]; q = np.exp(-0.5 * (np.arange(-3 * k, 3 * k + 1) / max(k, 1e-6)) ** 2); q /= q.sum()
    z = np.stack([sum(w * np.roll(y, i - 3 * k, 0) for i, w in enumerate(q))])[0]
    return np.concatenate([z, z[:1]])

def sohlen(c, clip):
    PW, RW = fk(c, clip, ["foot.L", "foot.R"]); out = []
    for s in "LR":
        f = "foot." + s; H = c.HEAD[f]; T = c.TAIL[f]
        ferse = np.array([H[0], 0.0, H[2] - 0.35 * abs(T[2] - H[2])]); ball = np.array([T[0], 0.0, T[2]])
        out.append([PW[f] + np.einsum("fij,j->fi", RW[f], q - H) for q in (ferse, ball)])
    return out          # [L/R][Ferse/Ballen] -> (n,3)

def mittel(R):
    U, _, Vt = np.linalg.svd(R.mean(0)); return U @ Vt

def staerker(clip, bones, k):
    # Ausschlag um die mittlere Haltung verstärken oder dämpfen
    for n in bones:
        if n in clip["local"]:
            M = mittel(clip["local"][n]); clip["local"][n] = np.einsum("ij,fjk->fik", M, mat_pow(np.einsum("ji,fjk->fik", M, clip["local"][n]), k))

def bild(clip, n2, warp=None):
    # auf n2 Bilder umrechnen; warp: neue Phase -> alte Phase
    n = clip["n"]; q = np.linspace(0, 1, n2); a = (warp(q) if warp else q) * (n - 1); i = np.clip(a.astype(int), 0, n - 2); f = a - i; loc = {}
    for k, R in clip["local"].items():
        Q = mat2quat(R); z = Q[i] * (1 - f)[:, None] + Q[i + 1] * f[:, None]; z /= np.linalg.norm(z, axis=1, keepdims=True); x, y, zz, w = z.T
        loc[k] = np.stack([np.stack([1 - 2 * (y * y + zz * zz), 2 * (x * y - zz * w), 2 * (x * zz + y * w)], -1), np.stack([2 * (x * y + zz * w), 1 - 2 * (x * x + zz * zz), 2 * (y * zz - x * w)], -1), np.stack([2 * (x * zz - y * w), 2 * (y * zz + x * w), 1 - 2 * (x * x + y * y)], -1)], 1)
    o = clip["root_off"]; off = o[i] * (1 - f)[:, None] + o[i + 1] * f[:, None]
    return {"local": loc, "root_off": off, "dt": clip["dt"] * (n - 1) / (n2 - 1), "n": n2, "speed": clip.get("speed", 0)}

def boden(c, clip, art="gehen"):
    # Füße wirklich auf den Boden stellen und den Vorschub so verteilen, dass der Standfuß nicht rutscht
    S = sohlen(c, clip); y = np.stack([p[:, 1] for f in S for p in f], 1); low = y.min(1)
    if art == "gehen":
        clip["root_off"][:, 1] = _glatt(-low, 1)
        n = clip["n"]; v = np.zeros(n - 1); mid = [p for f in S for p in f]
        for i in range(n - 1):
            w = [np.exp(-(m[i, 1] - low[i]) / 0.008) for m in mid]
            v[i] = -sum(q * (m[i + 1, 2] - m[i, 2]) for q, m in zip(w, mid)) / sum(w)
        clip["speed"] = max(0.1, v.mean() / clip["dt"]); z = np.concatenate([[0], np.cumsum(v - v.mean())]); z = _glatt(z - z.mean(), 2)
        clip["root_off"][:, 2] = np.clip(z, -0.07, 0.07)
    else:
        clip["root_off"][:, 1] -= np.min(low + clip["root_off"][:, 1])
    return clip

def einheit(c, clip, art="gehen", bilder=33):
    # Jeder Gang dauert als Datei genau 1 s je Doppelschritt: so bleiben Gehen und Rennen beim Überblenden im Takt.
    clip = bild(clip, bilder); boden(c, clip, art); clip["speed"] *= clip["dt"] * (clip["n"] - 1); clip["dt"] = 1.0 / (clip["n"] - 1)
    return clip

def humpeln(c, clip, k, bad="L"):
    # Das schlechte Bein trägt nur kurz: Oberkörper kippt darüber, Knie bleibt steifer, Fuß dreht nach außen.
    sx = 1.0 if bad == "L" else -1.0
    S = sohlen(c, clip); lo = [np.minimum(f[0][:, 1], f[1][:, 1]) for f in S]; me = lo["LR".index(bad)]; an = lo["RL".index(bad)]
    st = _glatt((me < an).astype(float), 2)                      # 1 = steht auf dem schlechten Bein
    dauer = np.cumsum(np.concatenate([[0], 1.0 - 0.30 * k * st[:-1]])); dauer /= dauer[-1]; alt = np.linspace(0, 1, clip["n"])
    loc = clip["local"]
    for nm, a in (("spine04", -0.050), ("spine02", -0.045), ("spine01", -0.03)):
        add_rot(loc, nm, np.stack([axis_angle([0, 0, 1], sx * a * k * (x - 0.35)) @ axis_angle([1, 0, 0], 0.05 * k * x) for x in st]))
    add_rot(loc, "neck01", np.stack([axis_angle([0, 0, 1], -sx * -0.07 * k * (x - 0.35)) for x in st]))
    staerker(clip, ["lowerleg01." + bad], max(.45, 1.0 - 0.35 * k)); staerker(clip, ["upperleg01." + bad], 1.0 - 0.16 * k)
    add_rot(loc, "foot." + bad, axis_angle([0, 1, 0], sx * 0.22 * k))
    clip["root_off"][:, 0] += sx * 0.022 * k * (st - st.mean())
    return bild(clip, clip["n"], lambda q: np.interp(q, dauer, alt))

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
    # "air": 0 s Abdruck (steigend) · 0,5 s Scheitel · 1 s Füße suchen den Boden – das Spiel wählt die Stelle nach der Steiggeschwindigkeit.
    # Werte: Hüfte L/R (vor), Knie L/R, Fuß L/R (Spitze runter), Oberkörper vor, Arm vor L/R, Arm seitlich, Ellbogen, Hocke
    if kind == "land":
        T = 0.45
        K = [(0.00, .42, .30, .35, .30, .0, .0, .14, .25, .15, .45, .5, .0), (0.09, .95, .85, 1.45, 1.40, -.45, -.5, .42, -.25, -.30, .22, .7, 1.), (0.22, .62, .55, 1.0, .95, -.36, -.38, .28, .10, .05, .14, .6, .62), (T, .0, .0, .0, .0, .0, .0, .0, .0, .0, .0, .0, .0)]
    else:
        T = 1.0
        K = [(0.00, .55, -.38, .75, .25, .35, .75, .10, -.35, .85, .16, .55, .0), (0.22, 1.05, -.10, 1.35, .75, .45, .60, .18, .15, 1.10, .34, .75, .0), (0.50, .95, .50, 1.20, 1.15, .30, .40, .22, .45, .80, .55, .70, .0), (0.78, .62, .48, .55, .70, .05, .10, .16, .40, .45, .62, .55, .0), (T, .45, .30, .30, .32, -.05, .0, .12, .28, .20, .50, .50, .0)]
    n = int(T * 30) + 1; t = np.linspace(0, T, n); K = np.array(K); W = np.stack([np.interp(t, K[:, 0], K[:, i]) for i in range(1, K.shape[1])], 1)
    q = np.array([.25, .5, .25])
    for _ in range(3):
        W[1:-1] = W[:-2] * q[0] + W[1:-1] * q[1] + W[2:] * q[2]
    local = {k: np.repeat(R[None], n, 0) for k, R in base.items()}
    X = [1, 0, 0]; rot = lambda ax, x: np.stack([axis_angle(ax, v) for v in x])
    for i, side in enumerate("LR"):
        s = 1.0 if side == "L" else -1.0
        add_rot(local, "upperleg01." + side, rot(X, -W[:, i])); add_rot(local, "lowerleg01." + side, rot(X, W[:, 2 + i])); add_rot(local, "foot." + side, rot(X, W[:, 4 + i]))
        add_rot(local, "upperarm01." + side, np.einsum("fij,fjk->fik", rot([0, 0, 1], s * W[:, 9]), rot(X, -W[:, 7 + i]))); add_rot(local, "lowerarm01." + side, rot(X, -W[:, 10]))
    add_rot(local, "spine04", rot(X, W[:, 6])); add_rot(local, "neck01", rot(X, -W[:, 6] * .7))
    cl = {"local": local, "root_off": np.zeros((n, 3)), "dt": T / (n - 1), "n": n}
    if kind == "land":
        S = sohlen(c, cl); cl["root_off"][:, 1] = -np.stack([p[:, 1] for f in S for p in f], 1).min(1)
        PW, _ = fk(c, cl, ["foot.L", "foot.R"]); cl["root_off"][:, 2] = -(PW["foot.L"][:, 2] + PW["foot.R"][:, 2]) * .5 + c.HEAD["foot.L"][2]
    return cl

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

def _haltung(c, base, T, K):
    # Schlüsselhaltungen → Clip. Werte: Hüfte L/R (vor), Knie L/R, Fuß L/R, Oberkörper vor, Arm vor L/R, Arm seitlich L/R, Ellbogen L/R, Kippen (um z), Drehen (um y), Höhe
    n = int(T * 30) + 1; t = np.linspace(0, T, n); K = np.array(K, float); W = np.stack([np.interp(t, K[:, 0] * T, K[:, i]) for i in range(1, K.shape[1])], 1)
    for _ in range(3):
        W[1:-1] = W[:-2] * .25 + W[1:-1] * .5 + W[2:] * .25
    local = {k: np.repeat(R[None], n, 0) for k, R in base.items()}; X = [1, 0, 0]; rot = lambda ax, x: np.stack([axis_angle(ax, v) for v in x])
    for i, side in enumerate("LR"):
        s = 1.0 if side == "L" else -1.0
        add_rot(local, "upperleg01." + side, rot(X, -W[:, i])); add_rot(local, "lowerleg01." + side, rot(X, W[:, 2 + i])); add_rot(local, "foot." + side, rot(X, W[:, 4 + i]))
        add_rot(local, "upperarm01." + side, np.einsum("fij,fjk->fik", rot([0, 0, 1], s * W[:, 9 + i]), rot(X, -W[:, 7 + i]))); add_rot(local, "lowerarm01." + side, rot(X, -W[:, 11 + i]))
    add_rot(local, "spine04", rot(X, W[:, 6])); add_rot(local, "neck01", rot(X, -W[:, 6] * .8))
    add_rot(local, "root", np.einsum("fij,fjk->fik", rot([0, 1, 0], W[:, 14]), rot([0, 0, 1], W[:, 13])))
    off = np.zeros((n, 3)); off[:, 1] = W[:, 15]
    return {"local": local, "root_off": off, "dt": T / (n - 1), "n": n}

def clip_steigen(c, base):
    # niedrige Kante (Kiste, Podest): Knie hoch, Fuß drauf, Hände aufs Knie, hochdrücken
    return _haltung(c, base, 0.6, [(0, .0, .0, .0, .0, .0, .0, .05, .0, .0, .1, .1, .2, .2, 0, 0, 0), (.25, -.10, 1.45, .25, 1.60, .2, -.05, .42, .55, .75, .12, .10, .7, .6, 0, 0, -.02),
        (.55, -.35, 1.05, .45, 1.15, .5, -.1, .55, .70, .80, .10, .08, .9, .7, 0, 0, -.03), (.80, .75, .35, 1.25, .40, .2, .0, .25, .25, .30, .12, .12, .5, .4, 0, 0, -.01), (1, .0, .0, .0, .0, .0, .0, .0, .0, .0, .0, .0, .0, .0, 0, 0, 0)])

def clip_flanke(c, base):
    # Zaun, niedrige Mauer: linke Hand aufs Hindernis, Beine angezogen seitlich darüber schwingen, weiterlaufen
    return _haltung(c, base, 0.7, [(0, .30, -.25, .50, .30, .1, .5, .12, .45, -.2, .10, .15, .4, .6, 0, 0, 0), (.22, .55, .85, .70, 1.10, .5, .3, .40, .95, .10, .10, .45, .25, .6, .10, -.10, .0),
        (.50, 1.25, 1.45, 1.15, 1.25, .3, .3, .45, .55, .15, .25, .95, .10, .5, .42, -.30, .05), (.75, 1.00, .70, .60, .75, .0, .1, .30, -.10, .30, .35, .60, .3, .6, .20, -.12, .02), (1, .45, -.15, .35, .35, -.1, .1, .15, -.25, .35, .10, .10, .5, .6, 0, 0, 0)])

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
    walk = clip_from_bvh(c, "dataset-2_walk_normal_001.bvh", 24, 46, sc, 0.1)
    run = clip_from_bvh(c, "dataset-2_run_masculine_001.bvh", 14, 30, sc, 0.08)
    slow = clip_from_bvh(c, "dataset-2_walk_normal_001.bvh", 26, 50, sc, 0.1)
    base = pose_base(c, slow)
    idle = clip_idle(c, base, 0.18)
    # rechter Arm hält die Laterne: Schwung dämpfen
    for cl, k in ((walk, 0.45), (run, 0.55), (slow, 0.35)):
        staerker(cl, ["upperarm01.R", "lowerarm01.R"], k)
    staerker(walk, ["upperleg01.L", "upperleg01.R"], 1.3)         # längere Schritte statt Getrippel
    leise = {**slow, "local": {k: v.copy() for k, v in slow["local"].items()}}; staerker(leise, ["upperarm01.L", "lowerarm01.L", "upperarm01.R", "lowerarm01.R"], 0.45)
    sneak = crouchify(c, leise, 1.0, 0.32)
    walk = einheit(c, humpeln(c, walk, 1.45)); run = einheit(c, humpeln(c, run, 0.8), "rennen"); sneak = einheit(c, sneak)
    sneak_idle = crouchify(c, idle, 1.0, 0.32)
    for nm, cl in (("idle", idle), ("walk", walk), ("run", run), ("sneak", sneak), ("sneak_idle", sneak_idle),
                   ("jump_air", clip_jump(c, base, "air")),
                   ("jump_land", clip_jump(c, base, "land")), ("climb", clip_climb(c, base)),
                   ("steigen", clip_steigen(c, base)), ("flanke", clip_flanke(c, base))):
        emit(G, c, jnodes, nm, cl)
    print("Doppelschritt gehen %.2f m, rennen %.2f m, schleichen %.2f m, Skala %.2f" % (walk["speed"], run["speed"], sneak["speed"], sc))
    return {"walk": float(walk["speed"]), "run": float(run["speed"]), "sneak": float(sneak["speed"])}
