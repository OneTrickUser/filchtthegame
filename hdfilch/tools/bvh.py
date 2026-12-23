# Minimaler BVH-Leser + Vorwärtskinematik (numpy)
import numpy as np

def _rot(axis, deg):
    a = np.radians(deg)
    c, s = np.cos(a), np.sin(a)
    n = len(a)
    m = np.zeros((n, 3, 3))
    if axis == 'X':
        m[:, 0, 0] = 1; m[:, 1, 1] = c; m[:, 1, 2] = -s; m[:, 2, 1] = s; m[:, 2, 2] = c
    elif axis == 'Y':
        m[:, 1, 1] = 1; m[:, 0, 0] = c; m[:, 0, 2] = s; m[:, 2, 0] = -s; m[:, 2, 2] = c
    else:
        m[:, 2, 2] = 1; m[:, 0, 0] = c; m[:, 0, 1] = -s; m[:, 1, 0] = s; m[:, 1, 1] = c
    return m

def load(path):
    tok = open(path).read().split()
    i = 0
    names, parents, offsets, chans = [], [], [], []
    stack = []
    while tok[i] != 'MOTION':
        t = tok[i]
        if t in ('ROOT', 'JOINT'):
            names.append(tok[i + 1]); parents.append(stack[-1] if stack else -1)
            offsets.append([0, 0, 0]); chans.append([])
            i += 2
        elif t == 'End':
            names.append(None); parents.append(stack[-1]); offsets.append([0, 0, 0]); chans.append([])
            i += 2
        elif t == '{':
            stack.append(len(names) - 1); i += 1
        elif t == '}':
            stack.pop(); i += 1
        elif t == 'OFFSET':
            offsets[stack[-1]] = [float(x) for x in tok[i + 1:i + 4]]; i += 4
        elif t == 'CHANNELS':
            n = int(tok[i + 1]); chans[stack[-1]] = tok[i + 2:i + 2 + n]; i += 2 + n
        else:
            i += 1
    nf = int(tok[i + 2]); ft = float(tok[i + 5])
    data = np.array(tok[i + 6:], dtype=float).reshape(nf, -1)
    J = len(names)
    lpos = np.repeat(np.array(offsets, float)[None], nf, 0)
    lrot = np.repeat(np.eye(3)[None, None], nf, 0).repeat(J, 1)
    c = 0
    for j in range(J):
        R = np.repeat(np.eye(3)[None], nf, 0)
        for ch in chans[j]:
            v = data[:, c]; c += 1
            if ch.endswith('position'):
                lpos[:, j, 'XYZ'.index(ch[0])] = v
            else:
                R = R @ _rot(ch[0], v)
        lrot[:, j] = R
    gpos = np.zeros((nf, J, 3)); grot = np.zeros((nf, J, 3, 3))
    for j in range(J):
        p = parents[j]
        if p < 0:
            grot[:, j] = lrot[:, j]; gpos[:, j] = lpos[:, j]
        else:
            grot[:, j] = grot[:, p] @ lrot[:, j]
            gpos[:, j] = gpos[:, p] + np.einsum('fij,fj->fi', grot[:, p], lpos[:, j])
    return dict(names=names, parents=parents, gpos=gpos, grot=grot, ft=ft, nf=nf)
