#!/usr/bin/env python3
"""Réplica de referência (numpy) da MESMA matemática do sandbox Godot.

Serve para validar a lógica e produzir medições indicativas quando o Godot não
está disponível. NÃO substitui o veredito oficial (que exige a execução Godot,
inclusive a corrida contínua de 60 s, C6).

Uso: python3 tools/ref_python/sandbox_ref.py [dir_saida]
"""
import json, math, sys, os, time
import numpy as np
from scipy.spatial import cKDTree
from scipy.sparse import lil_matrix, csr_matrix
from scipy.sparse.linalg import spsolve
from scipy.sparse.csgraph import connected_components

# ----------------------------------------------------------------- constantes
ARM_ANGLE = math.radians(8.0)
ADIR_L = np.array([math.sin(ARM_ANGLE), -math.cos(ARM_ANGLE), 0.0])
B_TRUE = 0.05        # largura de blend da verdade
B_RAW = 0.005        # "pintura crua"
REGIONS = ["abdomen", "peito", "coxa", "canela", "pe", "braco", "antebraco"]

def mirror(v):
    return np.array([-v[0], v[1], v[2]])

def build_skeleton():
    names, parents, heads, tails = [], [], [], []
    def add(n, p, h, t):
        names.append(n); parents.append(p); heads.append(np.array(h, float)); tails.append(np.array(t, float))
    add("pelvis", -1, (0, 0.95, 0), (0, 1.05, 0))
    add("spine", 0, (0, 1.05, 0), (0, 1.25, 0))
    add("chest", 1, (0, 1.25, 0), (0, 1.47, 0))
    sh = np.array([0.21, 1.44, 0.0]); el = sh + ADIR_L * 0.28; wr = el + ADIR_L * 0.25; ht = wr + ADIR_L * 0.08
    for side in ("L", "R"):
        m = (lambda v: np.array(v, float)) if side == "L" else (lambda v: mirror(np.array(v, float)))
        base = len(names)
        add("clav_" + side, 2, m((0.03, 1.44, 0)), m(sh))
        add("upperarm_" + side, base, m(sh), m(el))
        add("forearm_" + side, base + 1, m(el), m(wr))
        add("hand_" + side, base + 2, m(wr), m(ht))
    for side in ("L", "R"):
        m = (lambda v: np.array(v, float)) if side == "L" else (lambda v: mirror(np.array(v, float)))
        base = len(names)
        add("thigh_" + side, 0, m((0.09, 0.95, 0)), m((0.09, 0.52, 0)))
        add("shin_" + side, base, m((0.09, 0.52, 0)), m((0.09, 0.08, 0)))
        add("foot_" + side, base + 1, m((0.09, 0.08, 0)), m((0.09, 0.03, 0.15)))
    return dict(names=names, parents=np.array(parents), heads=np.array(heads), tails=np.array(tails))

SK = build_skeleton()
BI = {n: i for i, n in enumerate(SK["names"])}
NB = len(SK["names"])

def bone_hops():
    adj = [[] for _ in range(NB)]
    for b, p in enumerate(SK["parents"]):
        if p >= 0:
            adj[b].append(p); adj[p].append(b)
    H = np.full((NB, NB), 99, int)
    for s in range(NB):
        H[s, s] = 0; q = [s]
        while q:
            n = q.pop(0)
            for m in adj[n]:
                if H[s, m] == 99:
                    H[s, m] = H[s, n] + 1; q.append(m)
    return H
HOPS = bone_hops()

def smoothstep(e0, e1, x):
    t = np.clip((x - e0) / (e1 - e0), 0.0, 1.0)
    return t * t * (3 - 2 * t)

def chain_weights(s, bones, joints, b):
    """Partição da unidade ao longo de uma cadeia. bones[k], juntas joints[k] entre bones[k] e bones[k+1]."""
    S = [smoothstep(j - b, j + b, s) for j in joints]
    W = np.zeros((len(s), NB))
    W[:, bones[0]] += 1 - S[0]
    for k in range(1, len(bones) - 1):
        W[:, bones[k]] += S[k - 1] - S[k]
    W[:, bones[-1]] += S[-1]
    return W

# ----------------------------------------------------------------- partes (tubos)
def interp_table(xs, ys, x):
    return np.interp(x, xs, ys)

def tube_frame(d):
    ref = np.array([0.0, 0.0, 1.0]) if abs(d[2]) < 0.9 else np.array([0.0, 1.0, 0.0])
    u = np.cross(ref, d); u /= np.linalg.norm(u)
    v = np.cross(d, u)
    return u, v

def parts_spec():
    P = []
    # torso: y de 0.88 a 1.50
    P.append(dict(name="torso", side="", p0=np.array([0, 0.97, 0.0]), p1=np.array([0, 1.50, 0.0]),
                  ts=[0, 0.08, 0.23, 0.38, 0.53], sx=[0.165, 0.16, 0.13, 0.15, 0.16], sz=[0.11, 0.105, 0.095, 0.11, 0.10],
                  seg_hi=36, seg_lo=16))
    for side in ("L", "R"):
        m = (lambda v: np.array(v, float)) if side == "L" else (lambda v: mirror(np.array(v, float)))
        sh = SK["heads"][BI["upperarm_" + side]]; ad = (SK["tails"][BI["hand_" + side]] - sh); ad /= np.linalg.norm(ad)
        P.append(dict(name="arm_" + side, side=side, p0=sh, p1=SK["tails"][BI["hand_" + side]],
                      ts=[0, 0.28, 0.53, 0.61], sx=[0.045, 0.04, 0.03, 0.025], sz=None, seg_hi=18, seg_lo=10))
        P.append(dict(name="leg_" + side, side=side, p0=m((0.09, 0.97, 0)), p1=m((0.09, 0.07, 0)),
                      ts=[0, 0.03, 0.45, 0.67, 0.90], sx=[0.078, 0.078, 0.05, 0.055, 0.04], sz=None, seg_hi=24, seg_lo=12))
        P.append(dict(name="foot_" + side, side=side, p0=m((0.09, 0.06, -0.05)), p1=m((0.09, 0.03, 0.17)),
                      ts=[0, 0.05, 0.222], sx=[0.04, 0.042, 0.03], sz=None, seg_hi=14, seg_lo=8))
    return P

def build_mesh(density, offset):
    """density: 'hi' (anéis a 0.012 m) ou 'lo' (0.035 m, fase deslocada meia-célula)."""
    spacing = 0.012 if density == "hi" else 0.035
    pos, part, sval, tris, region = [], [], [], [], []
    for pi, sp in enumerate(parts_spec()):
        d = sp["p1"] - sp["p0"]; L = np.linalg.norm(d); d = d / L
        u, v = tube_frame(d)
        M = sp["seg_hi"] if density == "hi" else sp["seg_lo"]
        phase = 0.0 if density == "hi" else math.pi / M
        nr = max(2, int(round(L / spacing)) + 1)
        base = len(pos)
        for i in range(nr):
            s = L * i / (nr - 1)
            rx = interp_table(sp["ts"], sp["sx"], s) + offset
            rz = (interp_table(sp["ts"], sp["sz"], s) + offset) if sp["sz"] is not None else rx
            for j in range(M):
                a = 2 * math.pi * j / M + phase
                p = sp["p0"] + d * s + u * (rx * math.cos(a)) + v * (rz * math.sin(a))
                pos.append(p); part.append(pi); sval.append(s)
        for i in range(nr - 1):
            for j in range(M):
                a = base + i * M + j; b = base + i * M + (j + 1) % M
                c = base + (i + 1) * M + j; dd = base + (i + 1) * M + (j + 1) % M
                tris.append((a, c, b)); tris.append((b, c, dd))
    pos = np.array(pos); tris = np.array(tris, int); part = np.array(part); sval = np.array(sval)
    # orientar triângulos para fora (por tubo)
    specs = parts_spec()
    for pi, sp in enumerate(specs):
        sel = np.where(part[tris[:, 0]] == pi)[0]
        t = tris[sel]
        n = np.cross(pos[t[:, 1]] - pos[t[:, 0]], pos[t[:, 2]] - pos[t[:, 0]])
        d = sp["p1"] - sp["p0"]; d = d / np.linalg.norm(d)
        c = pos[t].mean(1); rel = c - sp["p0"]; radial = rel - np.outer(rel @ d, d)
        if np.sum(np.einsum("ij,ij->i", n, radial)) < 0:
            tris[sel] = t[:, [0, 2, 1]]
    mesh = dict(pos=pos, tris=tris, part=part, s=sval)
    mesh["region"] = np.array([region_of(specs[p], s, pos[i]) for i, (p, s) in enumerate(zip(part, sval))])
    mesh["side"] = np.array([specs[p]["side"] for p in part])
    mesh["normals"] = vertex_normals(pos, tris)
    mesh["adj"] = adjacency(len(pos), tris)
    return mesh

def region_of(sp, s, p):
    n = sp["name"]
    if n == "torso":
        return "peito" if p[1] >= 1.25 - 1e-6 else "abdomen"
    if n.startswith("leg"):
        return "coxa" if s < 0.45 - 1e-6 else "canela"
    if n.startswith("foot"):
        return "pe"
    if n.startswith("arm"):
        return "braco" if s < 0.28 - 1e-6 else "antebraco"

def vertex_normals(pos, tris):
    n = np.cross(pos[tris[:, 1]] - pos[tris[:, 0]], pos[tris[:, 2]] - pos[tris[:, 0]])
    vn = np.zeros_like(pos)
    for k in range(3):
        np.add.at(vn, tris[:, k], n)
    return vn / np.maximum(np.linalg.norm(vn, axis=1, keepdims=True), 1e-12)

def adjacency(nv, tris):
    nb = [set() for _ in range(nv)]
    for a, b, c in tris:
        nb[a].update((b, c)); nb[b].update((a, c)); nb[c].update((a, b))
    return [sorted(x) for x in nb]

def edges_of(tris):
    e = np.vstack([tris[:, [0, 1]], tris[:, [1, 2]], tris[:, [2, 0]]])
    e = np.sort(e, axis=1)
    return np.unique(e, axis=0)

# ----------------------------------------------------------------- pesos verdade
def truth_weights(mesh, b):
    specs = parts_spec()
    W = np.zeros((len(mesh["pos"]), NB))
    for pi, sp in enumerate(specs):
        idx = np.where(mesh["part"] == pi)[0]
        s = mesh["s"][idx]; p = mesh["pos"][idx]; side = sp["side"]
        if sp["name"] == "torso":
            y = p[:, 1]
            Wp = chain_weights(y, [BI["pelvis"], BI["spine"], BI["chest"]], [1.05, 1.25], b)
            for sd, sgn in (("L", 1), ("R", -1)):
                c = smoothstep(1.34, 1.46, y) * smoothstep(0.05, 0.14, sgn * p[:, 0]) * 0.7
                Wp *= (1 - c)[:, None]; Wp[:, BI["clav_" + sd]] += c
            W[idx] = Wp
        elif sp["name"].startswith("leg"):
            W[idx] = chain_weights(s, [BI["pelvis"], BI["thigh_" + side], BI["shin_" + side], BI["foot_" + side]],
                                   [0.02, 0.45, 0.89], b)
        elif sp["name"].startswith("foot"):
            d = sp["p1"] - sp["p0"]; L = np.linalg.norm(d); d /= L
            sj = float((SK["heads"][BI["foot_" + side]] - sp["p0"]) @ d)
            W[idx] = chain_weights(s, [BI["shin_" + side], BI["foot_" + side]], [sj], max(b, 0.005))
        else:
            W[idx] = chain_weights(s, [BI["clav_" + side], BI["upperarm_" + side], BI["forearm_" + side], BI["hand_" + side]],
                                   [0.02, 0.28, 0.53], b)
    return W

def hash01(i, k):
    x = math.sin(i * 12.9898 + k * 78.233) * 43758.5453
    return x - math.floor(x)

def add_paint_noise(W):
    W = W.copy()
    for i in range(W.shape[0]):
        dom = int(np.argmax(W[i])); added = 0
        for bb in range(NB):
            if added >= 3: break
            if HOPS[dom, bb] == 1 and W[i, bb] <= 0.0 and hash01(i, bb) > 0.4:
                W[i, bb] += 0.02; added += 1
        W[i] /= W[i].sum()
    return W

# ----------------------------------------------------------------- poses / FK / LBS
def rot(axis, deg):
    a = np.array(axis, float); a /= np.linalg.norm(a); t = math.radians(deg)
    K = np.array([[0, -a[2], a[1]], [a[2], 0, -a[0]], [-a[1], a[0], 0]])
    return np.eye(3) + math.sin(t) * K + (1 - math.cos(t)) * K @ K

X, Y, Z = (1, 0, 0), (0, 1, 0), (0, 0, 1)

def pose_defs():
    ad = ADIR_L.tolist()
    return {
        "ajoelhado": {"thigh_L": [(X, -90)], "shin_L": [(X, 150)], "foot_L": [(X, 40)]},
        "braco_atras": {"clav_L": [(Y, 20)], "upperarm_L": [(X, 60), (Z, -25)], "forearm_L": [(X, -90)]},
        "peito_fechado": {"spine": [(X, 25)], "chest": [(X, 20)], "clav_L": [(Y, -25)],
                          "upperarm_L": [(X, -90), (Y, -60)], "forearm_L": [(X, -60)]},
        "torcao_antebraco": {"hand_L": [(tuple(ad), 150)]},
    }

def local_rotations(pose_name, alpha):
    R = [np.eye(3) for _ in range(NB)]
    for bname, ops in pose_defs()[pose_name].items():
        for side_name, mir in ((bname, False), (bname[:-1] + "R" if bname.endswith("_L") else None, True)):
            if side_name is None: continue
            M = np.eye(3)
            for ax, deg in ops:
                ax = np.array(ax, float)
                if mir: ax = np.array([ax[0], -ax[1], -ax[2]])
                M = rot(ax, deg * alpha) @ M
            R[BI[side_name]] = M
    return R

def fk(Rloc):
    Rg = [None] * NB; ph = [None] * NB
    for b in range(NB):
        p = SK["parents"][b]
        if p < 0:
            Rg[b] = Rloc[b]; ph[b] = SK["heads"][b].copy()
        else:
            Rg[b] = Rg[p] @ Rloc[b]; ph[b] = Rg[p] @ (SK["heads"][b] - SK["heads"][p]) + ph[p]
    return np.array(Rg), np.array(ph)

def lbs(pos, W, Rg, ph):
    out = np.zeros_like(pos)
    for b in range(NB):
        w = W[:, b]
        nz = w > 0
        if not nz.any(): continue
        out[nz] += w[nz, None] * ((pos[nz] - SK["heads"][b]) @ Rg[b].T + ph[b])
    return out

def posed_tails(Rg, ph):
    return np.array([Rg[b] @ (SK["tails"][b] - SK["heads"][b]) + ph[b] for b in range(NB)])

# ----------------------------------------------------------------- métricas
def seg_dist(P, a, b):
    ab = b - a; t = np.clip(((P - a) @ ab) / (ab @ ab), 0, 1)
    return np.linalg.norm(P - (a + np.outer(t, ab)), axis=1)

REGION_CHAIN = {"abdomen": ["pelvis", "spine", "chest"], "peito": ["spine", "chest"],
                "coxa": ["thigh", "shin"], "canela": ["thigh", "shin", "foot"], "pe": ["shin", "foot"],
                "braco": ["clav", "upperarm", "forearm"], "antebraco": ["upperarm", "forearm", "hand"]}

def chain_bones(region, side):
    out = []
    for n in REGION_CHAIN[region]:
        out.append(BI[n] if n in BI else BI[n + "_" + side])
    return out

def radial_ratio(mesh, posed, Rg, ph):
    heads_r, tails_r = SK["heads"], SK["tails"]
    tails_p = posed_tails(Rg, ph)
    ratio = np.zeros(len(posed))
    for reg in REGIONS:
        for side in ("L", "R", ""):
            idx = np.where((mesh["region"] == reg) & (mesh["side"] == side))[0]
            if len(idx) == 0: continue
            bs = chain_bones(reg, side if side else "L")
            rr = np.min([seg_dist(mesh["pos"][idx], heads_r[b], tails_r[b]) for b in bs], axis=0)
            rp = np.min([seg_dist(posed[idx], ph[b], tails_p[b]) for b in bs], axis=0)
            ratio[idx] = rp / np.maximum(rr, 1e-6)
    return ratio

def flipped_tris(mesh, posed, W, Rg):
    t = mesh["tris"]; P = mesh["pos"]
    n0 = np.cross(P[t[:, 1]] - P[t[:, 0]], P[t[:, 2]] - P[t[:, 0]])
    n1 = np.cross(posed[t[:, 1]] - posed[t[:, 0]], posed[t[:, 2]] - posed[t[:, 0]])
    dom = np.argmax(W[t[:, 0]] + W[t[:, 1]] + W[t[:, 2]], axis=1)
    exp = np.einsum("tij,tj->ti", Rg[dom], n0)
    return np.einsum("ij,ij->i", n1, exp) < 0

def region_stats_deform(mesh, posed_a, posed_b):
    d = np.linalg.norm(posed_a - posed_b, axis=1) * 100.0
    out = {}
    for reg in REGIONS:
        m = mesh["region"] == reg
        out[reg] = dict(max_cm=float(d[m].max()), mean_cm=float(d[m].mean()))
    return out

# ----------------------------------------------------------------- diagnóstico
TAU_W = 0.10

def diagnose(mesh, W):
    P = mesh["pos"]
    D = np.stack([seg_dist(P, SK["heads"][b], SK["tails"][b]) for b in range(NB)], axis=1)
    near = np.argmin(D, axis=1); dmin = D[np.arange(len(P)), near]
    hops = HOPS[near]                    # (V, NB)
    bad_topo = hops >= 2
    bad_dist = D > np.maximum(2.5 * dmin, dmin + 0.10)[:, None]
    sig = W >= TAU_W
    flag_b = sig & (bad_topo | bad_dist)
    flagged = flag_b.any(axis=1)
    dom = np.argmax(W, axis=1)
    dominated = flag_b[np.arange(len(P)), dom]
    return flagged, dominated, flag_b

def flags_by_region(mesh, flagged, dominated):
    return {reg: dict(marcados=int((flagged & (mesh["region"] == reg)).sum()),
                      dominados=int((dominated & (mesh["region"] == reg)).sum())) for reg in REGIONS}

def inject_faults(mesh, W):
    """Retorna pesos com defeitos e dicionário defeito -> índices."""
    W = W.copy(); P = mesh["pos"]; F = {}
    L = mesh["side"] == "L"
    # F1 coxa: face interna da coxa L puxada pela coxa R
    F["F1_coxa"] = np.where(L & (mesh["region"] == "coxa") & (P[:, 0] < 0.05) & (P[:, 1] > 0.60) & (P[:, 1] < 0.90))[0]
    # F2 canela: canela L alta com peso do pé L
    F["F2_canela"] = np.where(L & (mesh["region"] == "canela") & (P[:, 1] > 0.28) & (P[:, 1] < 0.40))[0]
    # F3 peito: centro frontal do peito puxado pelos braços
    F["F3_peito"] = np.where((mesh["region"] == "peito") & (np.abs(P[:, 0]) < 0.06) & (P[:, 2] > 0.05) & (P[:, 1] < 1.38))[0]
    # F4 braço: face interna do braço L com peso do peito
    arm_in = np.zeros(len(P), bool)
    sh = SK["heads"][BI["upperarm_L"]]
    rel = P - sh; inward = np.array([-math.cos(ARM_ANGLE), -math.sin(ARM_ANGLE), 0.0])
    arm_in = (mesh["region"] == "braco") & L & ((rel @ inward) > 0.02) & (mesh["s"] > 0.08)
    F["F4_braco"] = np.where(arm_in)[0]
    def put(idx, bone, w):
        W[idx] *= (1 - w); W[idx, bone] += w
    put(F["F1_coxa"], BI["thigh_R"], 0.5)
    put(F["F2_canela"], BI["foot_L"], 0.4)
    half = F["F3_peito"]
    put(half, BI["upperarm_L"], 0.2); put(half, BI["upperarm_R"], 0.2)
    put(F["F4_braco"], BI["chest"], 0.5)
    return W, F

# ----------------------------------------------------------------- transferência
def closest_point_tri(p, a, b, c):
    """Ericson, vetorizado sobre triângulos (a,b,c: (n,3)). Retorna ponto e baricêntricas."""
    ab = b - a; ac = c - a; ap = p - a
    d1 = np.einsum("ij,ij->i", ab, ap); d2 = np.einsum("ij,ij->i", ac, ap)
    bp = p - b; d3 = np.einsum("ij,ij->i", ab, bp); d4 = np.einsum("ij,ij->i", ac, bp)
    cp = p - c; d5 = np.einsum("ij,ij->i", ab, cp); d6 = np.einsum("ij,ij->i", ac, cp)
    n = len(a); bary = np.zeros((n, 3)); done = np.zeros(n, bool)
    def setb(m, u, v, w):
        nonlocal done
        m = m & ~done
        bary[m] = np.stack([u[m], v[m], w[m]], 1)
        done |= m
    one = np.ones(n); zero = np.zeros(n)
    m = (d1 <= 0) & (d2 <= 0); setb(m, one, zero, zero)
    m = (d3 >= 0) & (d4 <= d3); setb(m, zero, one, zero)
    vc = d1 * d4 - d3 * d2
    m = (vc <= 0) & (d1 >= 0) & (d3 <= 0); v = d1 / np.where(d1 - d3 == 0, 1, d1 - d3); setb(m, 1 - v, v, zero)
    m = (d6 >= 0) & (d5 <= d6); setb(m, zero, zero, one)
    vb = d5 * d2 - d1 * d6
    m = (vb <= 0) & (d2 >= 0) & (d6 <= 0); w = d2 / np.where(d2 - d6 == 0, 1, d2 - d6); setb(m, 1 - w, zero, w)
    va = d3 * d6 - d5 * d4
    den = (d4 - d3) + (d5 - d6)
    m = (va <= 0) & ((d4 - d3) >= 0) & ((d5 - d6) >= 0); w = (d4 - d3) / np.where(den == 0, 1, den); setb(m, zero, 1 - w, w)
    tot = va + vb + vc; tot = np.where(tot == 0, 1, tot)
    v = vb / tot; w = vc / tot; setb(~done, 1 - v - w, v, w)
    q = bary[:, 0:1] * a + bary[:, 1:2] * b + bary[:, 2:3] * c
    return q, bary

class SurfaceQuery:
    def __init__(self, src):
        self.src = src; t = src["tris"]; P = src["pos"]
        self.cent = P[t].mean(1)
        self.rad = np.max(np.linalg.norm(P[t] - self.cent[:, None, :], axis=2), axis=1)
        self.maxrad = self.rad.max()
        self.tree = cKDTree(self.cent)
        self.tpart = src["part"][t[:, 0]]

    def closest(self, p, part_filter=None):
        src = self.src; t = src["tris"]; P = src["pos"]
        dist0, _ = self.tree.query(p)
        cand = np.array(self.tree.query_ball_point(p, dist0 + 2 * self.maxrad))
        if part_filter is not None:
            cand = cand[self.tpart[cand] == part_filter]
            if len(cand) == 0:
                cand = np.where(self.tpart == part_filter)[0]
        tt = t[cand]
        q, bary = closest_point_tri(np.broadcast_to(p, (len(cand), 3)), P[tt[:, 0]], P[tt[:, 1]], P[tt[:, 2]])
        dd = np.linalg.norm(q - p, axis=1)
        k = int(np.argmin(dd))
        return cand[k], bary[k], q[k], dd[k]

def transfer(src, Wsrc, tgt, method):
    nT = len(tgt["pos"]); W = np.zeros((nT, NB)); info = {}
    if method == "vizinho":
        tree = cKDTree(src["pos"])
        _, idx = tree.query(tgt["pos"])
        return Wsrc[idx], info
    sq = SurfaceQuery(src)
    t = src["tris"]
    matched = np.ones(nT, bool)
    diag = np.linalg.norm(tgt["pos"].max(0) - tgt["pos"].min(0))
    Dthr = 0.05 * diag; cosT = math.cos(math.radians(35.0))
    for i in range(nT):
        pf = tgt["part"][i] if method == "projecao_regiao" else None
        ti, bary, q, d = sq.closest(tgt["pos"][i], pf)
        tri = t[ti]
        W[i] = bary @ Wsrc[tri]
        if method == "robusta":
            n = bary @ src["normals"][tri]; n /= max(np.linalg.norm(n), 1e-12)
            matched[i] = (d <= Dthr) and (n @ tgt["normals"][i] >= cosT)
    if method == "robusta":
        W = inpaint(tgt, W, matched)
        info = dict(nao_casados=int((~matched).sum()), D_m=float(Dthr), angulo_graus=35.0)
    W = np.clip(W, 0, None); W /= W.sum(1, keepdims=True)
    return W, info

def inpaint(mesh, W, matched):
    """Harmônico (Laplaciano de grafo uniforme), Dirichlet nos casados. Simplificação declarada:
    o artigo usa Laplaciano cotangente + energia Dirichlet+Laplaciana."""
    nV = len(mesh["pos"]); U = np.where(~matched)[0]
    if len(U) == 0: return W
    A = lil_matrix((nV, nV))
    for i, nb in enumerate(mesh["adj"]):
        for j in nb: A[i, j] = 1.0
    A = csr_matrix(A)
    deg = np.asarray(A.sum(1)).ravel()
    # componentes sem nenhum vértice casado: mantém pesos do ponto mais próximo
    ncomp, lab = connected_components(A, directed=False)
    has_match = np.zeros(ncomp, bool); has_match[lab[matched]] = True
    U = U[has_match[lab[U]]]
    if len(U) == 0: return W
    from scipy.sparse import diags
    Lm = (diags(deg) - A).tocsr()
    I = np.setdiff1d(np.arange(nV), U)
    LUU = Lm[U][:, U].tocsc(); LUI = Lm[U][:, I]
    W = W.copy()
    rhs = -(LUI @ W[I])
    for b in range(NB):
        if np.any(rhs[:, b] != 0) or np.any(W[U, b] != 0):
            W[U, b] = spsolve(LUU, rhs[:, b])
    W = np.clip(W, 0, None); W /= W.sum(1, keepdims=True)
    return W

# ----------------------------------------------------------------- suavização
def k_ring(mesh, k):
    out = []
    for i in range(len(mesh["pos"])):
        seen = {i}; front = [i]
        for _ in range(k):
            nxt = []
            for v in front:
                for n in mesh["adj"][v]:
                    if n not in seen:
                        seen.add(n); nxt.append(n)
            front = nxt
        seen.discard(i); out.append(sorted(seen))
    return out

def smooth_pass(W, ring, lam=0.5):
    avg = np.array([W[r].mean(0) for r in ring])
    Wn = (1 - lam) * W + lam * avg
    return Wn / Wn.sum(1, keepdims=True)

# ----------------------------------------------------------------- experimentos
POSES = ["ajoelhado", "braco_atras", "peito_fechado", "torcao_antebraco"]
ALPHAS = [0.25, 0.5, 0.75, 1.0]

def pose_cache():
    return {(p, a): fk(local_rotations(p, a)) for p in POSES for a in ALPHAS}

def e1_transfer(meshes, PC):
    hi0, lo0, loA, loB, hiA = meshes["hi0"], meshes["lo0"], meshes["loA"], meshes["loB"], meshes["hiA"]
    cases = {"alta_baixa_A": (hi0, loA), "alta_baixa_B": (hi0, loB), "baixa_alta_A": (lo0, hiA)}
    out = {}
    for cname, (src, tgt) in cases.items():
        Wsrc = truth_weights(src, B_TRUE); Wt = truth_weights(tgt, B_TRUE)
        out[cname] = {}
        for m in ["vizinho", "projecao", "projecao_regiao", "robusta"]:
            t0 = time.time()
            W, info = transfer(src, Wsrc, tgt, m)
            dt = time.time() - t0
            tv = 0.5 * np.abs(W - Wt).sum(1)
            regs = {}
            for reg in REGIONS:
                msk = tgt["region"] == reg
                regs[reg] = dict(erro_peso_medio=float(tv[msk].mean()), erro_peso_max=float(tv[msk].max()))
            worst = {reg: 0.0 for reg in REGIONS}; worst_mean = {reg: 0.0 for reg in REGIONS}
            for p in POSES:
                Rg, ph = PC[(p, 1.0)]
                st = region_stats_deform(tgt, lbs(tgt["pos"], W, Rg, ph), lbs(tgt["pos"], Wt, Rg, ph))
                for reg in REGIONS:
                    worst[reg] = max(worst[reg], st[reg]["max_cm"]); worst_mean[reg] = max(worst_mean[reg], st[reg]["mean_cm"])
            fl, dom, _ = diagnose(tgt, W)
            fr = flags_by_region(tgt, fl, dom)
            for reg in REGIONS:
                regs[reg].update(deform_max_cm=worst[reg], deform_media_cm=worst_mean[reg], **fr[reg])
            ok = all(regs[r]["erro_peso_medio"] <= 0.02 and regs[r]["deform_max_cm"] <= 1.0 for r in REGIONS) and int(fl.sum()) == 0
            c12 = all(regs[r]["erro_peso_medio"] <= 0.02 and regs[r]["deform_max_cm"] <= 1.0 for r in REGIONS)
            out[cname][m] = dict(regioes=regs, marcados_total=int(fl.sum()), passa=bool(ok), tempo_s=dt, info=info,
                                 cond_1_2_passam=bool(c12))
            print(f"[E1] {cname:13s} {m:16s} passa={ok} max_def={max(worst.values()):.3f}cm marcados={int(fl.sum())}", flush=True)
    # veredito
    methods = ["vizinho", "projecao", "projecao_regiao", "robusta"]
    dirs = {m: dict(alta_baixa=out["alta_baixa_A"][m]["passa"] and out["alta_baixa_B"][m]["passa"],
                    baixa_alta=out["baixa_alta_A"][m]["passa"]) for m in methods}
    passing = [m for m in methods if dirs[m]["alta_baixa"] and dirs[m]["baixa_alta"]]
    def worst_def(m):
        return max(out[c][m]["regioes"][r]["deform_max_cm"] for c in cases for r in REGIONS)
    rec = None
    if passing:
        passing.sort(key=worst_def)
        best = worst_def(passing[0])
        ties = [m for m in passing if worst_def(m) - best <= 0.05]
        nolabel = [m for m in ties if m != "projecao_regiao"]
        rec = nolabel[0] if nolabel else ties[0]
    out["_veredito"] = dict(por_direcao=dirs, passam=passing, recomendado=rec or "nenhum método passa",
                           pior_deform_cm={m: worst_def(m) for m in methods})
    return out

def region_metrics(mesh, W, Rg, ph, edges, tri_region):
    posed = lbs(mesh["pos"], W, Rg, ph)
    rr = radial_ratio(mesh, posed, Rg, ph)
    fl = flipped_tris(mesh, posed, W, Rg)
    el0 = np.linalg.norm(mesh["pos"][edges[:, 0]] - mesh["pos"][edges[:, 1]], axis=1)
    el1 = np.linalg.norm(posed[edges[:, 0]] - posed[edges[:, 1]], axis=1)
    er = el1 / el0
    ereg = mesh["region"][edges[:, 0]]
    out = {}
    for reg in REGIONS:
        m = mesh["region"] == reg; tm = tri_region == reg; em = ereg == reg
        out[reg] = dict(radial_p5=float(np.percentile(rr[m], 5)), radial_media=float(rr[m].mean()),
                        invertidos_frac=float(fl[tm].mean()), aresta_p1=float(np.percentile(er[em], 1)))
    return out

def passes_c2(m):
    return m["radial_p5"] >= 0.85 and m["invertidos_frac"] <= 0.005 and m["aresta_p1"] >= 0.30

def e2_smoothing(mesh, PC):
    edges = edges_of(mesh["tris"]); tri_region = mesh["region"][mesh["tris"][:, 0]]
    W0 = truth_weights(mesh, B_RAW); Wt = truth_weights(mesh, B_TRUE)
    out = {"configs": {}}
    Ns = [0, 1, 2, 4, 8, 16, 32]
    for k in (1, 2):
        ring = k_ring(mesh, k)
        W = W0.copy(); done = 0
        for N in Ns:
            while done < N:
                W = smooth_pass(W, ring); done += 1
            key = f"N{N}_k{k}"
            res = {}; teto = {}
            for reg in REGIONS: teto[reg] = 0.0
            for a in ALPHAS:
                allpass = {reg: True for reg in REGIONS}
                for p in POSES:
                    Rg, ph = PC[(p, a)]
                    rm = region_metrics(mesh, W, Rg, ph, edges, tri_region)
                    res[f"{p}@{a}"] = rm
                    for reg in REGIONS:
                        allpass[reg] &= passes_c2(rm[reg])
                prev = a - 0.25
                for reg in REGIONS:
                    # teto = maior α que passa, exigindo que todos os α menores também passem
                    if allpass[reg] and teto[reg] == prev:
                        teto[reg] = a
            difusao = float((0.5 * np.abs(W - Wt).sum(1)).mean())
            out["configs"][key] = dict(N=N, k=k, teto=teto, menor_teto=min(teto.values()), metricas=res,
                                       desvio_vs_verdade=difusao)
            print(f"[E2] {key:8s} tetos={teto} desvio={difusao:.3f}", flush=True)
    # verdade (b=0.05) como referência
    res = {}
    teto = {reg: 0.0 for reg in REGIONS}
    for a in ALPHAS:
        allpass = {reg: True for reg in REGIONS}
        for p in POSES:
            Rg, ph = PC[(p, a)]
            rm = region_metrics(mesh, Wt, Rg, ph, edges, tri_region); res[f"{p}@{a}"] = rm
            for reg in REGIONS: allpass[reg] &= passes_c2(rm[reg])
        for reg in REGIONS:
            if allpass[reg] and teto[reg] == a - 0.25:
                teto[reg] = a
    out["referencia_verdade_b005"] = dict(teto=teto, metricas=res)
    keys = list(out["configs"].keys())
    keys.sort(key=lambda k: (-out["configs"][k]["menor_teto"], out["configs"][k]["N"], out["configs"][k]["k"]))
    out["_veredito"] = dict(recomendado=keys[0], menor_teto=out["configs"][keys[0]]["menor_teto"],
                            tetos=out["configs"][keys[0]]["teto"])
    return out

def limit_weights(W, maxinf, minw):
    W = W.copy()
    if maxinf < NB:
        order = np.argsort(-W, axis=1, kind="stable")
        drop = order[:, maxinf:]
        np.put_along_axis(W, drop, 0.0, axis=1)
    keep_dom = np.argmax(W, axis=1)
    small = W < minw
    small[np.arange(len(W)), keep_dom] = False
    W[small] = 0.0
    return W / W.sum(1, keepdims=True)

def e3_limits(mesh, PC):
    Wb = add_paint_noise(truth_weights(mesh, B_TRUE))
    base_posed = {p: lbs(mesh["pos"], Wb, *PC[(p, 1.0)]) for p in POSES}
    out = {"configs": {}, "influencias_base_media": float((Wb > 0).sum(1).mean()),
           "influencias_base_max": int((Wb > 0).sum(1).max())}
    for mi in (1, 2, 3, 4, 8):
        for mw in (0.0, 0.01, 0.02, 0.05, 0.10):
            W = limit_weights(Wb, mi, mw)
            worst = {reg: [0.0, 0.0] for reg in REGIONS}
            t0 = time.time()
            for p in POSES:
                st = region_stats_deform(mesh, lbs(mesh["pos"], W, *PC[(p, 1.0)]), base_posed[p])
                for reg in REGIONS:
                    worst[reg][0] = max(worst[reg][0], st[reg]["max_cm"]); worst[reg][1] = max(worst[reg][1], st[reg]["mean_cm"])
            dt = (time.time() - t0) / len(POSES) * 1000
            ok = all(worst[r][0] <= 0.5 and worst[r][1] <= 0.1 for r in REGIONS)
            key = f"max{mi}_min{mw:.2f}"
            out["configs"][key] = dict(max_ossos=mi, peso_min=mw, passa=bool(ok),
                                       influencias_media=float((W > 0).sum(1).mean()),
                                       regioes={r: dict(max_cm=worst[r][0], media_cm=worst[r][1]) for r in REGIONS},
                                       tempo_lbs_ms_numpy=dt)
            print(f"[E3] {key:14s} passa={ok} max={max(v[0] for v in worst.values()):.3f}cm infl={(W>0).sum(1).mean():.2f}", flush=True)
    rec = None
    for mi in (1, 2, 3, 4, 8):
        ok = [c for c in out["configs"].values() if c["max_ossos"] == mi and c["passa"]]
        if ok:
            rec = max(ok, key=lambda c: c["peso_min"]); break
    out["_veredito"] = dict(recomendado=(f"max{rec['max_ossos']}_min{rec['peso_min']:.2f}" if rec else "nenhum"))
    return out

def e4_diagnosis(mesh):
    Wt = truth_weights(mesh, B_TRUE)
    fl0, _, _ = diagnose(mesh, Wt)
    Wf, F = inject_faults(mesh, Wt)
    fl, dom, _ = diagnose(mesh, Wf)
    allbad = np.zeros(len(fl), bool)
    per = {}
    for k, idx in F.items():
        allbad[idx] = True
        per[k] = dict(n=int(len(idx)), recall=float(fl[idx].mean()) if len(idx) else float("nan"),
                      dominados=int(dom[idx].sum()))
    tp = int((fl & allbad).sum()); fp = int((fl & ~allbad).sum())
    prec = tp / max(tp + fp, 1)
    ok = all(v["recall"] >= 0.95 for v in per.values()) and prec >= 0.95 and int(fl0.sum()) == 0
    noise = add_paint_noise(Wt); fln, _, _ = diagnose(mesh, noise)
    fl0d = np.zeros(len(fl0), bool)
    out = dict(falsos_positivos_verdade=int(fl0.sum()),
               falsos_positivos_verdade_por_regiao=flags_by_region(mesh, fl0, fl0d), falsos_positivos_verdade_com_ruido=int(fln.sum()),
               por_defeito=per, precisao=prec, verdadeiros_pos=tp, falsos_pos=fp,
               por_regiao=flags_by_region(mesh, fl, dom), passa=bool(ok))
    print(f"[E4] passa={ok} prec={prec:.3f} recall={ {k: round(v['recall'],3) for k,v in per.items()} } FP_verdade={int(fl0.sum())}", flush=True)
    return out

# ---- twist
def e5_twist():
    L = 0.25; s0, s1 = -0.04, L + 0.08; spacing = 0.005; M = 24
    nr = int(round((s1 - s0) / spacing)) + 1
    s = np.linspace(s0, s1, nr)
    r_rest = np.interp(s, [s0, 0, L, s1], [0.036, 0.035, 0.03, 0.028])
    ang = 2 * np.pi * np.arange(M) / M
    configs = {"T0_degrau": (0, "degrau"), "T0_linear": (0, "linear"), "T1_linear": (1, "linear"),
               "T2_linear": (2, "linear"), "T3_linear": (3, "linear"), "T2_degrau": (2, "degrau"), "T3_degrau": (3, "degrau")}
    thetas = [60, 90, 120, 150, 180]
    meas = (s >= 0) & (s <= L + 0.03)
    out = {"configs": {}}
    for name, (n, kind) in configs.items():
        nodes = [k * L / (n + 1) for k in range(n + 2)]          # forearm .. hand(L)
        frac = [k / (n + 1) for k in range(n + 2)]
        nn = len(nodes)
        Wn = np.zeros((nr, nn))
        if kind == "linear":
            for i, si in enumerate(s):
                if si <= nodes[0]: Wn[i, 0] = 1
                elif si >= nodes[-1]: Wn[i, -1] = 1
                else:
                    k = np.searchsorted(nodes, si) - 1; t = (si - nodes[k]) / (nodes[k + 1] - nodes[k])
                    Wn[i, k] = 1 - t; Wn[i, k + 1] = t
        else:
            joints = [k * L / (n + 1) for k in range(1, n + 1)] + [L]
            b = 0.015 if n == 0 else 0.01
            S = [smoothstep(j - b, j + b, s) for j in joints]
            Wn[:, 0] = 1 - S[0]
            for k in range(1, nn - 1): Wn[:, k] = S[k - 1] - S[k]
            Wn[:, -1] = S[-1]
        res = {}; teto = 0
        for th in thetas:
            # raio posado médio do anel = |Σ w_k e^{i f_k θ}| * r (LBS de rotações em torno do eixo)
            z = Wn @ np.exp(1j * np.radians(th) * np.array(frac))
            q = np.abs(z)                       # razão radial por anel (exata para tubo circular)
            d = int(round(0.02 / spacing))
            groove = np.zeros(nr)
            for i in range(d, nr - d):
                groove[i] = (q[i - d] + q[i + d]) / 2 - q[i]
            qmin = float(q[meas].min()); gmax = float(groove[meas].max())
            ok = qmin >= 0.85 and gmax <= 0.03
            res[str(th)] = dict(razao_min=qmin, sulco=gmax, passa=bool(ok))
            if ok and teto == (thetas[thetas.index(th) - 1] if thetas.index(th) > 0 else 0):
                teto = th
        out["configs"][name] = dict(twist_bones=n, distribuicao=kind, por_theta=res, teto_graus=teto)
        print(f"[E5] {name:10s} 150°: min={res['150']['razao_min']:.3f} sulco={res['150']['sulco']:.3f} teto={teto}", flush=True)
    passing = [k for k, v in out["configs"].items() if v["por_theta"]["150"]["passa"]]
    passing.sort(key=lambda k: (out["configs"][k]["twist_bones"], 0 if out["configs"][k]["distribuicao"] == "linear" else 1))
    out["_veredito"] = dict(recomendado=passing[0] if passing else "nenhum", passam_150=passing)
    return out

def twist_mesh_check():
    """Confere a fórmula fechada do E5 contra LBS explícito numa malha de tubo (sanidade)."""
    th = math.radians(150); r = 0.03
    a = np.linspace(0, 2 * np.pi, 24, endpoint=False)
    p = np.stack([np.zeros(24), r * np.cos(a), r * np.sin(a)], 1)
    Rx = rot(X, 150)
    posed = 0.5 * p + 0.5 * p @ Rx.T
    return float(np.linalg.norm(posed[:, 1:], axis=1).mean() / r), abs(math.cos(th / 2))

def main():
    outdir = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(__file__), "..", "..", "results", "python_ref")
    os.makedirs(outdir, exist_ok=True)
    t0 = time.time()
    meshes = dict(hi0=build_mesh("hi", 0.0), lo0=build_mesh("lo", 0.0), loA=build_mesh("lo", 0.006),
                  loB=build_mesh("lo", 0.012), hiA=build_mesh("hi", 0.006))
    print({k: (len(m["pos"]), len(m["tris"])) for k, m in meshes.items()}, flush=True)
    PC = pose_cache()
    chk = twist_mesh_check()
    R = dict(malhas={k: dict(vertices=len(m["pos"]), triangulos=len(m["tris"])) for k, m in meshes.items()},
             sanidade_twist=dict(lbs_explicito=chk[0], formula=chk[1]))
    R["E1_transferencia"] = e1_transfer(meshes, PC)
    R["E2_suavizacao"] = e2_smoothing(meshes["loA"], PC)
    R["E3_limites"] = e3_limits(meshes["loA"], PC)
    R["E4_diagnostico"] = e4_diagnosis(meshes["loA"])
    R["E5_twist"] = e5_twist()
    R["tempo_total_s"] = time.time() - t0
    with open(os.path.join(outdir, "python_ref_results.json"), "w") as f:
        json.dump(R, f, indent=1, ensure_ascii=False)
    print("OK", R["tempo_total_s"])

if __name__ == "__main__":
    main()
