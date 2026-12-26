# Mrs. Norris: Gehen, Traben, Galopp, Schleichen, Sprung. Pfoten setzen wirklich auf (Beine per IK), der Rücken arbeitet mit.
# Ein Clip = 1 s = ein ganzer Schrittzyklus; cat_anim.json nennt die Schrittlänge in m. Aufruf: python cat_gait.py (tauscht nur die Animationen aus)
import os, sys, json, math
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gltf
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "char", "norris.glb")
X, Y, Z = [1., 0, 0], [0, 1., 0], [0, 0, 1.]
def q(ax, a): ax = np.asarray(ax, float); return np.array([*(ax * math.sin(a / 2)), math.cos(a / 2)])
def mul(a, b):
    x1, y1, z1, w1 = a; x2, y2, z2, w2 = b
    return np.array([w1 * x2 + x1 * w2 + y1 * z2 - z1 * y2, w1 * y2 - x1 * z2 + y1 * w2 + z1 * x2, w1 * z2 + x1 * y2 - y1 * x2 + z1 * w2, w1 * w2 - x1 * x2 - y1 * y2 - z1 * z2])
def rx(a, v): c, s = math.cos(a), math.sin(a); return np.array([v[0], v[1] * c - v[2] * s, v[1] * s + v[2] * c])
phi = lambda v: math.atan2(v[2], -v[1])                 # 0 = nach unten, + = nach vorn
sm = lambda x: (lambda t: t * t * (3 - 2 * t))(min(1., max(0., x)))
TAU = 2 * math.pi

class Katze:
    def __init__(s, G):
        nodes = G.j["nodes"]; s.G = G; s.jn = G.j["skins"][0]["joints"]; s.order = [nodes[i]["name"] for i in s.jn]; s.id = dict(zip(s.order, s.jn)); s.PAR = {n: None for n in s.order}
        for i in s.jn:
            for k in nodes[i].get("children", []):
                if nodes[k].get("name") in s.PAR: s.PAR[nodes[k]["name"]] = nodes[i]["name"]
        s.H = {}
        for n in s.order: s.H[n] = np.array(nodes[s.id[n]]["translation"], float) + (s.H[s.PAR[n]] if s.PAR[n] else 0)
    def bein(s, P, ri, side, vorn, ziel, zeh, schieb):
        # P/ri: Lage und Neigung von Brust bzw. Becken; ziel: Pfotengelenk (Welt), zeh: Pfotenneigung
        a, b, c = [(("fl_up.", "fl_lo.", "fl_paw.") if vorn else ("hl_up.", "hl_lo.", "hl_hock."))[i] + side for i in range(3)]; H = s.H; par = s.PAR[a]
        A = P[par] + rx(ri[par], H[a] - H[par]) + np.array([0, 0, schieb]); L1, L2 = np.linalg.norm(H[b] - H[a]), np.linalg.norm(H[c] - H[b]); d = ziel - A; D = min(math.hypot(d[1], d[2]), (L1 + L2) * .998); D = max(D, abs(L1 - L2) + .01)
        f = phi(d); w = math.acos(max(-1, min(1, (L1 * L1 + D * D - L2 * L2) / (2 * L1 * D)))); f1 = f - w if vorn else f + w            # Ellbogen nach hinten, Knie nach vorn
        K = np.array([0, -math.cos(f1), math.sin(f1)]) * L1; E = np.array([0, -math.cos(f), math.sin(f)]) * D; f2 = phi(E - K)
        g1 = phi(H[b] - H[a]) - f1; g2 = phi(H[c] - H[b]) - f2
        s.r[a] = q(X, g1 - ri[par]); s.r[b] = q(X, g2 - g1); s.r[c] = q(X, zeh - g2); s.t[a] = H[a] - H[par] + rx(-ri[par], np.array([0, 0, schieb]))
    def haltung(s, off, rn, sp, ch, nk=0., hd=0., gier=0.):
        # Becken, Lende, Brust als Neigungen um X; liefert die Lage von Becken und Brust
        s.r = {n: np.array([0, 0, 0, 1.]) for n in s.order}; s.t = {}; H = s.H; P = {"root": H["root"] + off}; ri = {"root": rn, "spine": rn + sp, "chest": rn + sp + ch}
        P["spine"] = P["root"] + rx(rn, H["spine"] - H["root"]); P["chest"] = P["spine"] + rx(ri["spine"], H["chest"] - H["spine"])
        s.r["root"], s.r["spine"], s.r["chest"] = q(X, rn), q(X, sp), q(X, ch); s.r["neck"] = q(X, nk - ri["chest"] * .5); s.r["head"] = mul(q(Y, gier), q(X, hd - ri["chest"] * .5 - nk)); s.t["root"] = P["root"]; return P, ri
    def schwanz(s, ph, amp, heb, wog=0.):
        for k in range(1, 6): s.r["tail%d" % k] = mul(q(Y, amp * math.sin(TAU * ph - k * .7)), q(X, -heb * .15 + wog * math.sin(TAU * ph - k * .8)))
    def clip(s, name, dur, n, fn):
        ts = np.linspace(0, dur, n); R = {b: [] for b in s.order}; T = {b: [] for b in ["root", "fl_up.L", "fl_up.R", "hl_up.L", "hl_up.R"]}
        for t in ts:
            fn(t / dur)
            for b in s.order: R[b].append(s.r[b])
            for b in T: T[b].append(s.t.get(b, s.H[b] - (s.H[s.PAR[b]] if s.PAR[b] else 0)))
        ch = []
        for b in s.order:
            a = np.array(R[b])
            for i in range(1, n):
                if a[i] @ a[i - 1] < 0: a[i] = -a[i]
            ch.append((s.id[b], "rotation", a))
        for b in T: ch.append((s.id[b], "translation", np.array(T[b])))
        s.G.animation(name, ts, ch)

def pfote(p, duty, vor, zur, hub):
    # -> (z, y, Pfotenneigung) eines Schritts; p 0…duty Stand, danach Schwung
    if p < duty:
        t = p / duty; rol = sm((t - .62) / .38); return vor + (zur - vor) * t, .022 * rol, .75 * rol
    t = (p - duty) / (1 - duty); e = t + math.sin(TAU * t) * -.10; auf = (1 - t) ** 3
    return zur + (vor - zur) * e, .022 * auf + hub * math.sin(math.pi * t) ** 1.2, .75 * (1 - sm(t * 2.2)) + 1.15 * math.sin(math.pi * min(1., t * 1.15)) ** 1.5 - .18 * sm((t - .7) / .3)

def baue(G):
    G.j["animations"] = []; k = Katze(G); H = k.H
    def gang(offs, duty, vf, zf, vh, zh, hub, off, rn, sp, ch, nk, hd, schw, sch=.022, tief=0.):
        def fn(ph):
            P, ri = k.haltung(np.array([0, off(ph), 0]), rn(ph), sp(ph), ch(ph), nk, hd)
            for n, o in offs.items():
                vorn = n[0] == "f"; p = (ph + o) % 1.; z, y, zeh = pfote(p, duty, vf if vorn else vh, zf if vorn else zh, hub * (1. if vorn else .85)); s_ = n[-1]
                g = H[("fl_paw." if vorn else "hl_hock.") + s_]; k.bein(P, ri, s_, vorn, g + np.array([0, y * (1. if vorn else 1.25), z]), zeh if vorn else zeh * .55, sch * (z / .12) if vorn else 0.)
                if not vorn: k.r["hl_paw." + s_] = q(X, -zeh * .35)
            schw(ph)
        return fn
    C = lambda a, f, p=0.: (lambda ph: a * math.cos(TAU * (f * ph - p)))
    k.clip("idle", 3., 61, lambda ph: ruhe(k, ph, 0.)); k.clip("sneak_idle", 3., 61, lambda ph: ruhe(k, ph, 1.))
    W = {"fL": .25, "fR": .75, "hL": 0., "hR": .5}; T = {"fL": 0., "fR": .5, "hL": .5, "hR": 0.}
    k.clip("walk", 1., 33, gang(W, .62, .105, -.115, .115, -.105, .030, lambda ph: -.014 + .005 * math.cos(2 * TAU * ph), C(.02, 2, .1), C(-.02, 2, .2), C(.02, 2, .3), .06, .02, lambda ph: k.schwanz(ph, .12, .7)))
    k.clip("trot", 1., 33, gang(T, .42, .125, -.130, .135, -.120, .045, lambda ph: -.012 + .012 * math.cos(2 * TAU * (ph + .12)), C(.035, 2, .15), C(-.05, 2, .3), C(.035, 2, .4), .10, .0, lambda ph: k.schwanz(ph, .09, .5, .05)))
    GL = {"hL": 0., "hR": .90, "fR": .56, "fL": .44}
    k.clip("run", 1., 33, gang(GL, .27, .150, -.140, .165, -.150, .062, lambda ph: .012 + .026 * math.cos(TAU * (ph - .36)), lambda ph: -.30 * math.cos(TAU * (ph + .03)) - .02, lambda ph: .30 * math.cos(TAU * (ph + .06)) + .04, lambda ph: .24 * math.cos(TAU * (ph + .10)) - .04, .16, .04, lambda ph: k.schwanz(ph, .03, -.4, .16), .035))
    k.clip("sneak", 1., 33, gang(W, .66, .095, -.100, .110, -.085, .034, lambda ph: -.062 + .003 * math.cos(2 * TAU * ph), C(.015, 2), C(-.02, 2), C(.02, 2), .30, -.02, lambda ph: k.schwanz(ph, .06, -.9), .024))
    # Sprung: 0 = Abdruck (gestreckt, Nase hoch), 0,5 = Scheitel (eingezogen), 1 = Vorderpfoten suchen den Boden
    KJ = np.array([[0., -.42, .10, .02, .115, .045, -.16, .015], [.25, -.24, -.02, .03, .105, .070, -.12, .030], [.5, 0., -.10, -.04, .08, .085, .02, .080], [.75, .20, -.02, -.02, .115, .045, .03, .085], [1., .30, .05, .02, .125, .005, .04, .060]])
    def luft(ph):
        rn, sp, ch, zf, yf, zh, yh = [np.interp(ph, KJ[:, 0], KJ[:, i]) for i in range(1, 8)]; P, ri = k.haltung(np.array([0, .01, 0]), rn, sp, ch, .1, 0.)
        for s_, d in (("L", .012), ("R", -.012)):
            for vorn, z, y, up in ((True, zf, yf, "fl_up."), (False, zh, yh, "hl_up.")):
                par = k.PAR[up + s_]; g = H[("fl_paw." if vorn else "hl_hock.") + s_]; A = P[par] + rx(ri[par], H[up + s_] - H[par]); k.bein(P, ri, s_, vorn, A + (g - H[up + s_]) + np.array([0, y + d * .5, z + d]), .5 if vorn else .7, .02 if vorn else 0.)
        k.schwanz(ph * .3, .05, .2 + 1.2 * ph)
    k.clip("jump_air", 1., 31, luft)
    def land(ph):
        a = math.sin(math.pi * min(1., ph * 1.0)) ** .8; stehe(k, np.array([0, -.055 * a, .012 * a]), .10 * a * (1 - ph), 0., -.06 * a, .15 * a); k.schwanz(ph * .3, .05, 1. - ph)
    k.clip("jump_land", .45, 15, land)
    def klettern(ph):
        a = math.sin(math.pi * ph); P, ri = k.haltung(np.array([0, 0., 0]), -.75 * a, .0, .15 * a, .1, 0.)
        for s_, d in (("L", 0.), ("R", .5)):
            w = math.sin(TAU * (ph * 1.5 + d))
            for vorn, up in ((True, "fl_up."), (False, "hl_up.")):
                par = k.PAR[up + s_]; g = H[("fl_paw." if vorn else "hl_hock.") + s_]; A = P[par] + rx(ri[par], H[up + s_] - H[par]); k.bein(P, ri, s_, vorn, A + (g - H[up + s_]) + np.array([0, (.09 if vorn else .03) * a + .03 * a * w, (.13 if vorn else .05) * a]), -.6 * a, .02 * a if vorn else 0.)
        k.schwanz(ph, .08, 1.)
    k.clip("climb", .46, 15, klettern)
    return {"walk": .37, "trot": .92, "run": 1.95, "sneak": .33}

def stehe(k, off, rn=0., sp=0., ch=0., nk=0., hd=0., gier=0.):
    P, ri = k.haltung(off, rn, sp, ch, nk, hd, gier)
    for s_ in "LR":
        for vorn in (True, False): k.bein(P, ri, s_, vorn, k.H[("fl_paw." if vorn else "hl_hock.") + s_].copy(), 0., 0.)
def ruhe(k, ph, duck):
    a = math.sin(2 * TAU * ph); stehe(k, np.array([.004 * math.sin(TAU * ph), -.004 + .002 * a - .058 * duck, 0]), 0., .01 * a, -.01 * a, .06 + .24 * duck, .03 * a, .25 * math.sin(TAU * ph) * (1 - .4 * duck)); k.schwanz(ph, .25 - .1 * duck, 1. - 1.9 * duck)

if __name__ == "__main__":
    G = gltf.load(OUT); meta = baue(G); G.aufraeumen(); G.save(OUT); json.dump(meta, open(os.path.join(os.path.dirname(OUT), "cat_anim.json"), "w")); print("Katze:", meta)
