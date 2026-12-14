"""Cenário de silhueta: membro redondo dobrando 0->150->0 graus (período 10 s), 60 s contínuos.

Métodos: LBS, DQS, IMP (DQS + reprojeção na iso-superfície smin), IMP_V (IMP + offset de iso p/ volume, LUT),
PSD (LBS + corretivos baked de IMP_V em 50/100/150 graus, interpolação linear por ângulo).
Topologias: T2, T4, T8 (anéis por R), T4J (4 + 12 na junta), T4H (4 com laços inclinados 30 graus).
"""
import argparse, ctypes, hashlib, json, os, time
import numpy as np
import cv2
from softcore import (limb_mesh, mesh_volume, deform_lbs, deform_dqs, deform_implicit, smin_field,
                      lbs_weight, rotz, face_normals, vertex_normals, smoothstep)

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..'))
CRIT_PATH = os.path.join(ROOT, 'criteria', 'criteria.json')
lib = ctypes.CDLL(os.path.join(HERE, 'libwind.so'))
lib.raster_tris.argtypes = [ctypes.POINTER(ctypes.c_double), ctypes.POINTER(ctypes.c_long), ctypes.c_int,
                            ctypes.POINTER(ctypes.c_ubyte), ctypes.c_int, ctypes.c_int, ctypes.c_double, ctypes.c_double, ctypes.c_double]

J = dict(R=0.12, L1=0.35, L2=0.35, k0_rel=0.8, nseg=32, period=10.0, theta_max_deg=150.0,
         px_rel=1 / 150.0, psd_keys_deg=(50.0, 100.0, 150.0), lut_step_deg=5.0)
TOPOS = {'T2': dict(density=2), 'T4': dict(density=4), 'T8': dict(density=8),
         'T4J': dict(density=4, joint_density=12), 'T4H': dict(density=4, tilt_deg=30.0)}
METHODS = ('LBS', 'DQS', 'IMP', 'IMP_V', 'PSD')


def theta_at(t):
    return np.radians(J['theta_max_deg']) * 0.5 * (1 - np.cos(2 * np.pi * t / J['period']))


def make_topo(name):
    R = J['R']
    return limb_mesh(R, J['L1'], J['L2'], nseg=J['nseg'], **TOPOS[name])


def build_lut(P, F):
    """eps(theta) tal que volume(IMP_V) = volume de repouso. Bisseção."""
    R = J['R']; V0 = mesh_volume(P, F); k0 = J['k0_rel'] * R
    ths = np.arange(0, J['theta_max_deg'] + 1e-9, J['lut_step_deg'])
    eps = []
    for th in ths:
        lo, hi = -0.1 * R, 0.5 * R
        for _ in range(40):
            mid = 0.5 * (lo + hi)
            V = mesh_volume(deform_implicit(P, np.radians(th), R, J['L1'], J['L2'], k0, iso_eps=mid), F)
            if V < V0:
                lo = mid
            else:
                hi = mid
        eps.append(0.5 * (lo + hi))
    return ths, np.array(eps)


def lut_eval(lut, theta):
    ths, eps = lut
    return float(np.interp(np.degrees(theta), ths, eps))


def deform(method, P, theta, lut, psd):
    R = J['R']; k0 = J['k0_rel'] * R
    if method == 'LBS':
        return deform_lbs(P, theta, R)[0]
    if method == 'DQS':
        return deform_dqs(P, theta, R)
    if method == 'IMP':
        return deform_implicit(P, theta, R, J['L1'], J['L2'], k0)
    if method == 'IMP_V':
        return deform_implicit(P, theta, R, J['L1'], J['L2'], k0, iso_eps=lut_eval(lut, theta))
    if method == 'PSD':
        keys, deltas = psd
        th = np.degrees(theta)
        kn = np.concatenate([[0.0], keys]); dl = [np.zeros_like(P)] + deltas
        acc = np.zeros_like(P)
        for i in range(len(kn)):
            left = kn[i - 1] if i > 0 else None; right = kn[i + 1] if i + 1 < len(kn) else None
            if left is not None and left <= th <= kn[i]:
                h = (th - left) / (kn[i] - left)
            elif right is not None and kn[i] <= th <= right:
                h = (right - th) / (right - kn[i])
            elif th == kn[i]:
                h = 1.0
            else:
                h = 0.0
            acc += h * dl[i]
        return lbs_apply(P + acc, P, theta)
    raise ValueError(method)


def lbs_apply(Pshape, Prest, theta):
    w = lbs_weight(Prest[:, 1], J['R'])
    Rm = rotz(theta)
    return (1 - w)[:, None] * Pshape + w[:, None] * (Pshape @ Rm.T)


def build_psd(P, lut):
    R = J['R']; deltas = []
    w = lbs_weight(P[:, 1], R)
    for kd in J['psd_keys_deg']:
        th = np.radians(kd)
        target = deform('IMP_V', P, th, lut, None)
        c, s = np.cos(th), np.sin(th)
        # M_v = (1-w)I + w Rz, bloco xy: [[a,-b],[b,a]] com a=(1-w)+w c, b=w s
        a = (1 - w) + w * c; b = w * s
        det = a * a + b * b
        x = (a * target[:, 0] + b * target[:, 1]) / det
        y = (-b * target[:, 0] + a * target[:, 1]) / det
        rest_shape = np.stack([x, y, target[:, 2]], 1)
        deltas.append(rest_shape - P)
    return np.array(J['psd_keys_deg']), deltas


def face_adjacency(F):
    e = {}
    pairs = []
    for fi, f in enumerate(F):
        for a, b in ((f[0], f[1]), (f[1], f[2]), (f[2], f[0])):
            key = (min(a, b), max(a, b))
            if key in e:
                pairs.append((e[key], fi))
            else:
                e[key] = fi
    return np.array(pairs)


def raster(P2, F, x0, y0, px, W, H):
    img = np.zeros((H, W), np.uint8)
    P2 = np.ascontiguousarray(P2, float); F = np.ascontiguousarray(F, np.int64)
    lib.raster_tris(P2.ctypes.data_as(ctypes.POINTER(ctypes.c_double)), F.ctypes.data_as(ctypes.POINTER(ctypes.c_long)), len(F),
                    img.ctypes.data_as(ctypes.POINTER(ctypes.c_ubyte)), W, H, x0, y0, px)
    return img


def contour_curv(mask, sigma=3.0):
    cs, _ = cv2.findContours(mask, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_NONE)
    c = max(cs, key=len)[:, 0, :].astype(float)
    n = len(c)
    k = int(4 * sigma)
    g = np.exp(-0.5 * (np.arange(-k, k + 1) / sigma) ** 2); g /= g.sum()
    xs = np.convolve(np.concatenate([c[-k:, 0], c[:, 0], c[:k, 0]]), g, 'valid')
    ys = np.convolve(np.concatenate([c[-k:, 1], c[:, 1], c[:k, 1]]), g, 'valid')
    dx = np.gradient(xs); dy = np.gradient(ys); ddx = np.gradient(dx); ddy = np.gradient(dy)
    kap = (dx * ddy - dy * ddx) / np.maximum((dx * dx + dy * dy) ** 1.5, 1e-12)
    return c, kap


def signed_dist(mask):
    inside = cv2.distanceTransform(mask, cv2.DIST_L2, 5)
    outside = cv2.distanceTransform(255 - mask, cv2.DIST_L2, 5)
    return outside - inside  # >0 fora da máscara


class RefCache:
    def __init__(self):
        self.c = {}

    def get(self, idx, theta, x0, y0, px, W, H):
        if idx in self.c:
            return self.c[idx]
        xs = x0 + (np.arange(W) + 0.5) * px; ys = y0 + (np.arange(H) + 0.5) * px
        X, Y = np.meshgrid(xs, ys)
        P = np.stack([X.ravel(), Y.ravel(), np.zeros(X.size)], 1)
        Fv, _ = smin_field(P, theta, J['L1'], J['L2'], J['k0_rel'] * J['R'])
        m = (Fv.reshape(H, W) <= J['R']).astype(np.uint8) * 255
        c, kap = contour_curv(m)
        out = (None, signed_dist(m).astype(np.float16), c, kap)  # float16: memória (240 amostras)
        self.c[idx] = out
        return out


def make_geo(P, F):
    R = J['R']
    adj = face_adjacency(F)
    cen_y = P[F].mean(1)[:, 1]
    jz_faces = np.abs(cen_y) < 2 * R
    px = J['px_rel'] * R; ext = 0.62
    return dict(adj=adj, jz_faces=jz_faces, jz_pairs=jz_faces[adj[:, 0]] | jz_faces[adj[:, 1]],
                jz_verts=np.abs(P[:, 1]) < 2 * R, px=px, x0=-ext, y0=-ext, W=int(2 * ext / px), H=int(2 * ext / px))


def sample_metrics(Q, F, th, idx, ref, geo):
    """Métricas de silhueta/sombreamento de uma amostra (usado pelo espelho e por analyze_godot.py)."""
    R = J['R']; px = geo['px']; x0 = geo['x0']; y0 = geo['y0']; W = geo['W']; H = geo['H']
    adj = geo['adj']; jz_pairs = geo['jz_pairs']; jz_faces = geo['jz_faces']; jz_verts = geo['jz_verts']
    m = raster(Q[:, :2], F, x0, y0, px, W, H)
    _, rsd, rc, rk = ref.get(idx, th, x0, y0, px, W, H)
    rsd = rsd.astype(np.float32); rm = (rsd < 0).astype(np.uint8) * 255
    c, kap = contour_curv(m)
    sd_mesh_pts = rsd[c[:, 1].astype(int), c[:, 0].astype(int)]
    msd = signed_dist(m)
    sd_ref_pts = msd[rc[:, 1].astype(int), rc[:, 0].astype(int)]
    groove = max(float((-sd_mesh_pts).max()), float(sd_ref_pts.max()), 0.0) * px / R
    protrude = max(float(sd_mesh_pts.max()), float((-sd_ref_pts).max()), 0.0) * px / R
    fn = face_normals(Q, F)
    cosd = np.clip((fn[adj[jz_pairs, 0]] * fn[adj[jz_pairs, 1]]).sum(1), -1, 1)
    dih = float(np.degrees(np.arccos(cosd)).max())
    cen = Q[F].mean(1)
    _, g = smin_field(cen, th, J['L1'], J['L2'], J['k0_rel'] * R)
    flipped = int(((fn * g).sum(1)[jz_faces] < 0).sum())
    vn = vertex_normals(Q, F)
    _, gv = smin_field(Q, th, J['L1'], J['L2'], J['k0_rel'] * R)
    gv /= np.maximum(np.linalg.norm(gv, axis=1, keepdims=True), 1e-12)
    ne = float(np.degrees(np.arccos(np.clip((vn * gv).sum(1)[jz_verts], -1, 1))).max())
    return dict(dev=max(groove, protrude), groove=groove, protrude=protrude, kmax=float(np.abs(kap).max() * R / px),
                kref=float(np.abs(rk).max() * R / px), dihedral=dih, flipped=flipped, nrm_err=ne, _mask=m, _rmask=rm)


def run(method, topo, lut, ref, dt=1 / 60, dur=60.0, sil_every=15):
    R = J['R']
    P, F = make_topo(topo)
    V0 = mesh_volume(P, F)
    psd = build_psd(P, lut) if method == 'PSD' else None
    n = int(round(dur / dt))
    geo = make_geo(P, F)
    rec = dict(t=[], theta=[], vol=[], dev=[], groove=[], protrude=[], kmax=[], kref=[], dihedral=[], flipped=[], nrm_err=[])
    vol_all = np.zeros(n)
    for i in range(n):
        t = i * dt; th = theta_at(t)
        Q = deform(method, P, th, lut, psd)
        vol_all[i] = abs(mesh_volume(Q, F) - V0) / V0
        if i % sil_every:
            continue
        idx = i // sil_every
        mt = sample_metrics(Q, F, th, idx, ref, geo)
        m = mt.pop('_mask'); rm = mt.pop('_rmask')
        rec['t'].append(t); rec['theta'].append(float(np.degrees(th))); rec['vol'].append(vol_all[i])
        for kk_, vv_ in mt.items():
            rec[kk_].append(vv_)
        if idx in (0, 20, 30, 40) and method in ('LBS', 'IMP_V', 'PSD', 'DQS', 'IMP') and topo in ('T4', 'T8'):
            cv2.imwrite(os.path.join(OUT, f'sil_{method}_{topo}_th{int(round(np.degrees(th)))}.png'),
                        np.dstack([m // 2 + rm // 4, m, rm])[::-1])
    rec = {k_: np.array(v) for k_, v in rec.items()}
    rec['vol_all'] = vol_all
    return rec, len(P), len(F)


def verdict(rec, crit):
    c = crit['silhouette']; f = []
    if rec['dev'].max() > c['S1_dev_max_over_R']: f.append(f"S1 dev={rec['dev'].max():.4f}")
    if rec['groove'].max() > c['S2_groove_max_over_R']: f.append(f"S2 groove={rec['groove'].max():.4f}")
    lim = 1.25 * rec['kref'] + 0.5
    if (rec['kmax'] > lim).any():
        i = int(np.argmax(rec['kmax'] - lim)); f.append(f"S3 kappaR={rec['kmax'][i]:.2f}>lim {lim[i]:.2f} @th={rec['theta'][i]:.0f}")
    if rec['vol_all'].max() > c['S4_volume_rel_err_max']: f.append(f"S4 vol={rec['vol_all'].max():.4f}")
    if rec['dihedral'].max() > c['S5_dihedral_max_deg_joint_zone']: f.append(f"S5 dihedral={rec['dihedral'].max():.1f}")
    if rec['flipped'].max() > c['S6_flipped_triangles_max']: f.append(f"S6 flipped={int(rec['flipped'].max())}")
    return f


OUT = os.path.join(ROOT, 'results', 'mirror')


def by_theta(rec, crit):
    c = crit['silhouette']; out = {}
    th = rec['theta']
    for lo, hi in ((0, 60), (60, 90), (90, 120), (120, 151)):
        s = (th >= lo) & (th < hi)
        if not s.any():
            continue
        lim = 1.25 * rec['kref'][s] + 0.5
        out[f'{lo}-{min(hi,150)}'] = dict(dev=float(rec['dev'][s].max()), groove=float(rec['groove'][s].max()),
            kappa_excess=float((rec['kmax'][s] - lim).max()), vol=float(rec['vol'][s].max()),
            dihedral=float(rec['dihedral'][s].max()), flipped=int(rec['flipped'][s].max()))
    def first(mask):
        return float(th[mask].min()) if mask.any() else None
    out['first_fail_theta'] = dict(S1=first(rec['dev'] > c['S1_dev_max_over_R']), S2=first(rec['groove'] > c['S2_groove_max_over_R']),
        S3=first(rec['kmax'] > 1.25 * rec['kref'] + 0.5), S5=first(rec['dihedral'] > c['S5_dihedral_max_deg_joint_zone']),
        S6=first(rec['flipped'] > c['S6_flipped_triangles_max']))
    return out


def main():
    global OUT
    ap = argparse.ArgumentParser()
    ap.add_argument('--methods', default=','.join(METHODS))
    ap.add_argument('--topos', default=','.join(TOPOS))
    ap.add_argument('--out', default=OUT)
    ap.add_argument('--tag', default='')
    a = ap.parse_args(); OUT = a.out
    cb = open(CRIT_PATH, 'rb').read(); crit = json.loads(cb); sha = hashlib.sha256(cb).hexdigest()
    Pd, Fd = make_topo('T8')
    lut = build_lut(Pd, Fd)
    with open(os.path.join(OUT, 'joint_lut.json'), 'w') as fh:
        json.dump(dict(theta_deg=lut[0].tolist(), eps=lut[1].tolist(), R=J['R'], k0_rel=J['k0_rel']), fh, indent=1)
    ref = RefCache()
    allres = dict(criteria_sha256=sha, params=J, runs=[])
    for topo in a.topos.split(','):
        for m in a.methods.split(','):
            t0 = time.time()
            rec, nv, nf = run(m, topo, lut, ref)
            f = verdict(rec, crit)
            np.savez_compressed(os.path.join(OUT, f'joint_{m}_{topo}.npz'), **rec)
            summ = dict(dev_max=float(rec['dev'].max()), groove_max=float(rec['groove'].max()), protrude_max=float(rec['protrude'].max()),
                        kmax=float(rec['kmax'].max()), kref_max=float(rec['kref'].max()), vol_max=float(rec['vol_all'].max()),
                        dihedral_max=float(rec['dihedral'].max()), flipped_max=int(rec['flipped'].max()), nrm_err_max=float(rec['nrm_err'].max()),
                        n_verts=nv, n_tris=nf, by_theta=by_theta(rec, crit))
            allres['runs'].append(dict(method=m, topo=topo, summary=summ, fails=f, wall_s=time.time() - t0))
            print(f'{topo:4s} {m:5s} fails={len(f)} {f} ({time.time()-t0:.0f}s)', flush=True)
    with open(os.path.join(OUT, f'joint_summary{a.tag}.json'), 'w') as fh:
        json.dump(allres, fh, indent=1)


if __name__ == '__main__':
    main()
