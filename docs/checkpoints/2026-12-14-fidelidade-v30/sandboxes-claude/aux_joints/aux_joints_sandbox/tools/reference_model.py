"""Modelo de referência (numpy) — espelha 1:1 a matemática dos scripts GDScript.

Serve para: (1) calibrar as curvas dos helpers que vão na tabela de dados,
(2) gerar os números do README neste ambiente (sem binário do Godot), e
(3) servir de oráculo para o teste headless do Godot (mesmos CSVs, mesmas colunas).

Rig (espaço do modelo, Y = eixo do membro):
  U  (braço)      pivô y=-1, estático
  D  (antebraço)  pivô y= 0  (cotovelo)  -> dobra (swing)
  E  (mão)        pivô y=+1  (punho)     -> torção (twist) relativa a D
  T1..TN          filhos de D, recebem fração k/(N+1) do twist de E
  H  (helper)     filho de U no cotovelo: fração do swing de D + empurrão + escala radial
"""
from __future__ import annotations
import json, math, sys, time
import numpy as np

# ---------------- parâmetros (iguais a scripts/limb_config.gd) ----------------
Y0, Y1 = -1.0, 1.4
RADIUS = 0.25
RINGS = 77          # anéis ao longo de Y
SEGS = 32           # segmentos ao redor
ELBOW_BAND = 0.45   # meia-largura da banda U<->D (~1 diâmetro de cada lado)
TWIST_ZONE = (0.5, 1.2)
ELBOW_REGION = (-0.55, 0.55)   # região medida para volume da dobra (y de repouso)
TWIST_REGION = TWIST_ZONE    # região medida para volume da torção

# ---------------- quaternions (x, y, z, w) ----------------
def q_axis_angle(axis, ang):
    a = np.asarray(axis, float); a = a / np.linalg.norm(a)
    s = math.sin(ang / 2)
    return np.array([a[0]*s, a[1]*s, a[2]*s, math.cos(ang / 2)])

def q_mul(a, b):
    ax, ay, az, aw = a; bx, by, bz, bw = b
    return np.array([aw*bx + ax*bw + ay*bz - az*by,
                     aw*by - ax*bz + ay*bw + az*bx,
                     aw*bz + ax*by - ay*bx + az*bw,
                     aw*bw - ax*bx - ay*by - az*bz])

def q_conj(q):
    return np.array([-q[0], -q[1], -q[2], q[3]])

def q_to_mat(q):
    x, y, z, w = q
    return np.array([[1-2*(y*y+z*z), 2*(x*y-z*w), 2*(x*z+y*w)],
                     [2*(x*y+z*w), 1-2*(x*x+z*z), 2*(y*z-x*w)],
                     [2*(x*z-y*w), 2*(y*z+x*w), 1-2*(x*x+y*y)]])

def mat_to_q(m):
    t = np.trace(m)
    if t > 0:
        s = math.sqrt(t + 1.0) * 2
        return np.array([(m[2,1]-m[1,2])/s, (m[0,2]-m[2,0])/s, (m[1,0]-m[0,1])/s, 0.25*s])
    i = int(np.argmax(np.diag(m)))
    if i == 0:
        s = math.sqrt(1.0 + m[0,0] - m[1,1] - m[2,2]) * 2
        return np.array([0.25*s, (m[0,1]+m[1,0])/s, (m[0,2]+m[2,0])/s, (m[2,1]-m[1,2])/s])
    if i == 1:
        s = math.sqrt(1.0 + m[1,1] - m[0,0] - m[2,2]) * 2
        return np.array([(m[0,1]+m[1,0])/s, 0.25*s, (m[1,2]+m[2,1])/s, (m[0,2]-m[2,0])/s])
    s = math.sqrt(1.0 + m[2,2] - m[0,0] - m[1,1]) * 2
    return np.array([(m[0,2]+m[2,0])/s, (m[1,2]+m[2,1])/s, 0.25*s, (m[1,0]-m[0,1])/s])

def swing_twist_y(q):
    """Decomposição swing-twist com eixo de twist = Y local. q = swing * twist."""
    tw = np.array([0.0, q[1], 0.0, q[3]])
    n = np.linalg.norm(tw)
    if n < 1e-9:
        tw = np.array([0, 0, 0, 1.0])
    else:
        tw = tw / n
    sw = q_mul(q, q_conj(tw))
    twist_angle = 2.0 * math.atan2(tw[1], tw[3])
    # normaliza para (-pi, pi]
    if twist_angle > math.pi: twist_angle -= 2*math.pi
    if twist_angle <= -math.pi: twist_angle += 2*math.pi
    return sw, tw, twist_angle

def q_power_identity(q, f):
    """slerp(identity, q, f) pelo caminho curto."""
    if q[3] < 0: q = -q
    ang = 2 * math.acos(min(1.0, q[3]))
    if ang < 1e-9: return np.array([0, 0, 0, 1.0])
    axis = q[:3] / math.sin(ang / 2)
    return q_axis_angle(axis, ang * f)

# ---------------- transform 4x4 helpers ----------------
def T(rot=None, pos=(0,0,0), scale=(1,1,1)):
    m = np.eye(4)
    r = np.eye(3) if rot is None else q_to_mat(rot)
    m[:3,:3] = r @ np.diag(scale)
    m[:3,3] = pos
    return m

# ---------------- interpolação de curva (piecewise linear) ----------------
def curve_eval(keys_x, keys_y, x):
    return float(np.interp(x, keys_x, keys_y))

# ---------------- RBF gaussiano sobre direção de swing ----------------
class RBF:
    def __init__(self, dirs, values, sigma_deg):
        self.dirs = np.asarray(dirs, float)
        self.dirs /= np.linalg.norm(self.dirs, axis=1, keepdims=True)
        self.sigma = math.radians(sigma_deg)
        P = self._phi(self.dirs)
        self.coef = np.linalg.solve(P + 1e-9*np.eye(len(P)), np.asarray(values, float))
    def _phi(self, X):
        d = np.clip(X @ self.dirs.T, -1, 1)
        ang = np.arccos(d)
        return np.exp(-(ang / self.sigma)**2)
    def eval(self, x):
        x = np.asarray(x, float); x = x / np.linalg.norm(x)
        return (self._phi(x[None, :]) @ self.coef)[0]

# ---------------- malha ----------------
def build_mesh():
    ys = np.linspace(Y0, Y1, RINGS)
    ang = 2*np.pi*np.arange(SEGS)/SEGS
    P = []
    for y in ys:
        for a in ang:
            P.append([RADIUS*math.cos(a), y, RADIUS*math.sin(a)])
    P.append([0, Y0, 0]); P.append([0, Y1, 0])
    P = np.array(P)
    tris = []
    for i in range(RINGS-1):
        for j in range(SEGS):
            a = i*SEGS + j; b = i*SEGS + (j+1) % SEGS
            c = (i+1)*SEGS + (j+1) % SEGS; d = (i+1)*SEGS + j
            tris.append([a, c, b]); tris.append([a, d, c])
    nlat = len(tris)
    cb, ct = RINGS*SEGS, RINGS*SEGS+1
    for j in range(SEGS):
        a = j; b = (j+1) % SEGS
        tris.append([cb, a, b])
        a = (RINGS-1)*SEGS + j; b = (RINGS-1)*SEGS + (j+1) % SEGS
        tris.append([ct, b, a])
    tris = np.array(tris)
    # garante orientação para fora
    if signed_volume(P, tris) < 0:
        tris = tris[:, [0, 2, 1]]
    return P, tris, nlat, ys

def signed_volume(P, tris):
    a, b, c = P[tris[:,0]], P[tris[:,1]], P[tris[:,2]]
    return float(np.einsum('ij,ij->i', a, np.cross(b, c)).sum() / 6.0)

def smoothstep(e0, e1, x):
    t = np.clip((x - e0) / (e1 - e0), 0, 1)
    return t*t*(3 - 2*t)

# ---------------- rig / pesos ----------------
BONES_BASE = ['U', 'D', 'E']

def bone_list(n_twist, helper):
    names = ['U', 'D', 'E'] + [f'T{k+1}' for k in range(n_twist)]
    if helper: names.append('H')
    return names

def build_weights(rest_y, n_twist, helper):
    names = bone_list(n_twist, helper)
    idx = {n: i for i, n in enumerate(names)}
    W = np.zeros((len(rest_y), len(names)))
    wD = smoothstep(-ELBOW_BAND, ELBOW_BAND, rest_y)
    wU = 1 - wD
    if helper:
        wH = 1 - np.abs(2*wD - 1)
        W[:, idx['U']] = np.maximum(0, wU - wH/2)
        dpart = np.maximum(0, wD - wH/2)
        W[:, idx['H']] = wH
    else:
        W[:, idx['U']] = wU
        dpart = wD
    # zona de torção dentro do domínio de D
    u = smoothstep(TWIST_ZONE[0], TWIST_ZONE[1], rest_y)
    if n_twist == 0:
        W[:, idx['D']] += dpart * (1 - u)
        W[:, idx['E']] += dpart * u
    else:
        chain = ['D'] + [f'T{k+1}' for k in range(n_twist)] + ['E']
        m = len(chain) - 1
        s = u * m
        k0 = np.minimum(np.floor(s).astype(int), m - 1)
        frac = s - k0
        for v in range(len(rest_y)):
            W[v, idx[chain[k0[v]]]] += dpart[v] * (1 - frac[v])
            W[v, idx[chain[k0[v]+1]]] += dpart[v] * frac[v]
    return names, W

def twist_bone_y(k, n):
    # pivô no eixo, posicionado onde u = k/(n+1) (só visual; twist puro no eixo independe do pivô)
    target = k/(n+1)
    lo, hi = TWIST_ZONE
    for _ in range(60):
        mid = (lo+hi)/2
        if smoothstep(*TWIST_ZONE, mid) < target: lo = mid
        else: hi = mid
    return (lo+hi)/2

# ---------------- regra de helper (tabela de dados) ----------------
DEFAULT_TABLE_PATH = None

def helper_outputs(table, qD, mode, gain):
    """Retorna (rot_local, pos_local, scale_local) do helper H no espaço de U."""
    sw, tw, tang = swing_twist_y(qD)
    d = q_to_mat(sw) @ np.array([0, 1.0, 0])
    phi = math.degrees(math.acos(np.clip(d[1], -1, 1)))
    if mode == 'curve':
        push = curve_eval(table['angles'], table['push'], phi)
        scl = curve_eval(table['angles'], table['scale'], phi)
    elif mode == 'rbf':
        push = table['_rbf_push'].eval(d)
        scl = 1.0 + table['_rbf_scale'].eval(d)
    else:  # 'rot_only'
        push, scl = 0.0, 1.0
    # direção de dobra (para onde o antebraço aponta, no plano XZ); lado externo = oposto
    horiz = np.array([d[0], 0, d[2]])
    hn = np.linalg.norm(horiz)
    outer = -horiz/hn if hn > 1e-6 else np.zeros(3)
    push *= gain; scl = 1 + (scl - 1)*gain
    # intensidade também escala a fração de rotação
    rot = q_power_identity(sw, table['swing_fraction']*gain)
    pos = outer * push * RADIUS
    return rot, pos, np.array([scl, 1.0, scl])

# ---------------- pose global de todos os ossos ----------------
def bone_matrices(names, n_twist, qD, qE, helper_tf=None, twist_scale=1.0):
    """Retorna dict nome -> (M_skin 4x4 = Global * RestGlobal^-1)."""
    rest = {'U': T(pos=(0,-1,0)), 'D': T(pos=(0,0,0)), 'E': T(pos=(0,1,0))}
    G = {}
    G['U'] = T(pos=(0,-1,0))
    G['D'] = G['U'] @ T(rot=qD, pos=(0,1,0))
    G['E'] = G['D'] @ T(rot=qE, pos=(0,1,0))
    _, _, tang = swing_twist_y(qE)
    for k in range(n_twist):
        y = twist_bone_y(k+1, n_twist)
        rest[f'T{k+1}'] = T(pos=(0,y,0))
        G[f'T{k+1}'] = G['D'] @ T(rot=q_axis_angle([0,1,0], tang*(k+1)/(n_twist+1)), pos=(0,y,0),
                                   scale=(twist_scale, 1.0, twist_scale))
    if 'H' in names:
        rest['H'] = T(pos=(0,0,0))
        r, p, s = helper_tf
        G['H'] = G['U'] @ T(rot=r, pos=np.array([0,1.0,0]) + p, scale=s)
    return [G[n] @ np.linalg.inv(rest[n]) for n in names]

# ---------------- skinning ----------------
def skin_lbs(P, W, mats):
    M = np.stack(mats)                       # (B,4,4)
    Ph = np.c_[P, np.ones(len(P))]           # (V,4)
    blended = np.einsum('vb,bij->vij', W, M)
    return np.einsum('vij,vj->vi', blended, Ph)[:, :3]

def to_dq(m):
    q0 = mat_to_q(m[:3,:3])
    t = m[:3,3]
    qe = 0.5 * q_mul(np.array([t[0], t[1], t[2], 0.0]), q0)
    return q0, qe

def skin_dqs(P, W, mats):
    dqs = [to_dq(m) for m in mats]
    Q0 = np.stack([d[0] for d in dqs]); QE = np.stack([d[1] for d in dqs])
    out = np.zeros_like(P)
    for v in range(len(P)):
        w = W[v]; nz = np.nonzero(w > 1e-8)[0]
        piv = nz[np.argmax(w[nz])]
        b0 = np.zeros(4); be = np.zeros(4)
        for b in nz:
            s = 1.0 if np.dot(Q0[b], Q0[piv]) >= 0 else -1.0   # antipodalidade
            b0 += w[b]*s*Q0[b]; be += w[b]*s*QE[b]
        n = np.linalg.norm(b0); b0 /= n; be /= n
        R = q_to_mat(b0)
        t = 2.0 * q_mul(be, q_conj(b0))[:3]
        out[v] = R @ P[v] + t
    return out

# ---------------- métricas ----------------
class Metrics:
    def __init__(self, P, tris, nlat, ys):
        self.tris = tris; self.nlat = nlat; self.ys = ys
        lat = tris[:nlat]
        # pares de faces por aresta (só superfície lateral)
        edges = {}
        for f, t in enumerate(lat):
            for a, b in ((t[0],t[1]), (t[1],t[2]), (t[2],t[0])):
                key = (min(a,b), max(a,b))
                edges.setdefault(key, []).append(f)
        self.pairs = np.array([v for v in edges.values() if len(v) == 2])
        self.rest_band = None
        self.rest_band = self.band_volumes(P)
        self.rest_total = signed_volume(P, tris)
        self.rest_dihedral = self.dihedrals(P)[0]

    def band_volumes(self, P):
        # volume por fatia entre anéis i e i+1, fechada por leques até o centróide do anel
        S = SEGS
        rings = P[:RINGS*S].reshape(RINGS, S, 3)
        cen = rings.mean(axis=1)
        nxt = np.roll(rings, -1, axis=1)
        fan = np.einsum('rsj,rsj->rs', cen[:,None,:].repeat(S,1), np.cross(rings, nxt)).sum(1)/6.0
        lat = self.tris[:self.nlat]
        a, b, c = P[lat[:,0]], P[lat[:,1]], P[lat[:,2]]
        tv = np.einsum('ij,ij->i', a, np.cross(b, c))/6.0
        lat_band = tv.reshape(RINGS-1, 2*S).sum(1)
        band = lat_band + (fan[1:] - fan[:-1]) * self._fan_sign(P, lat_band, fan)
        return band

    def _fan_sign(self, P, lat_band, fan):
        # sinal escolhido uma vez, no repouso, para que soma das fatias == volume total
        if not hasattr(self, '_fs'):
            total = signed_volume(P, self.tris)
            d = fan[-1] - fan[0]
            self._fs = 1.0 if abs(lat_band.sum() + d - total) < abs(lat_band.sum() - d - total) else -1.0
        return self._fs

    def region(self, P, lo, hi):
        band = self.band_volumes(P)
        mid = 0.5*(self.ys[1:] + self.ys[:-1])
        sel = (mid >= lo) & (mid <= hi)
        return band[sel].sum() / self.rest_band[sel].sum()

    def dihedrals(self, P):
        lat = self.tris[:self.nlat]
        a, b, c = P[lat[:,0]], P[lat[:,1]], P[lat[:,2]]
        n = np.cross(b - a, c - a)
        area = np.linalg.norm(n, axis=1)
        degenerate = area < 1e-10
        n = n / np.maximum(area, 1e-30)[:, None]
        f0, f1 = self.pairs[:,0], self.pairs[:,1]
        ok = ~(degenerate[f0] | degenerate[f1])
        cosang = np.clip(np.einsum('ij,ij->i', n[f0], n[f1]), -1, 1)
        ang = np.degrees(np.arccos(cosang))
        ang[~ok] = np.nan
        return ang, int(degenerate.sum())

    def evaluate(self, P, region):
        ang, ndeg = self.dihedrals(P)
        dev = ang - self.rest_dihedral
        rings = P[:RINGS*SEGS].reshape(RINGS, SEGS, 3)
        cen = rings.mean(1, keepdims=True)
        rad = np.linalg.norm(rings - cen, axis=2).mean(1)
        return dict(
            vol_total=signed_volume(P, self.tris)/self.rest_total,
            vol_region=self.region(P, *region),
            dihedral_max=float(np.nanmax(ang)),
            dihedral_dev_max=float(np.nanmax(dev)),
            min_ring_radius=float(rad.min()/RADIUS),
            max_ring_radius=float(rad.max()/RADIUS),
            degenerate=ndeg,
        )
