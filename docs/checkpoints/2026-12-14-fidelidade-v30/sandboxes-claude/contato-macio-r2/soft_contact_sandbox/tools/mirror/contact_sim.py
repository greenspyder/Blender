"""Cenário de contato: duas massas + objeto cilíndrico entrando na costura. 60 s contínuos por corrida.

Uso: python3 contact_sim.py [--level 3] [--methods B0,B1,B2,M_nb,M] [--out ../../results/mirror]
"""
import argparse, ctypes, hashlib, json, os, sys, time
import numpy as np
from softcore import (ellipsoid, mesh_volume, vertex_area_vectors, Canal, smoothstep,
                      baseline_radial_project, baseline_radial_soft, squash_matrix, seg_closest)

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..'))
CRIT_PATH = os.path.join(ROOT, 'criteria', 'criteria.json')
lib = ctypes.CDLL(os.path.join(HERE, 'libwind.so'))
dp = ctypes.POINTER(ctypes.c_double)
lp = ctypes.POINTER(ctypes.c_long)
lib.inside_depth.argtypes = [dp, ctypes.c_int, dp, lp, ctypes.c_int, dp, dp]
lib.ray_x_hits.argtypes = [dp, ctypes.c_int, dp, lp, ctypes.c_int, dp, dp]


def _p(a, t=ctypes.c_double):
    return a.ctypes.data_as(ctypes.POINTER(t))


def inside_depth(P, V, F):
    P = np.ascontiguousarray(P, float); V = np.ascontiguousarray(V, float); F = np.ascontiguousarray(F, np.int64)
    w = np.zeros(len(P)); d = np.zeros(len(P))
    if len(P):
        lib.inside_depth(_p(P), len(P), _p(V), _p(F, ctypes.c_long), len(F), _p(w), _p(d))
    return w, d


def ray_x(O, V, F):
    O = np.ascontiguousarray(O, float); V = np.ascontiguousarray(V, float); F = np.ascontiguousarray(F, np.int64)
    mn = np.zeros(len(O)); mx = np.zeros(len(O))
    lib.ray_x_hits(_p(O), len(O), _p(V), _p(F, ctypes.c_long), len(F), _p(mn), _p(mx))
    return mn, mx

# ---------------------------------------------------------------------------
# Parâmetros (idênticos a scripts/contact_rig.gd)
# ---------------------------------------------------------------------------
P = dict(
    radii=(0.16, 0.17, 0.15), cx=0.162, g_min=0.002,
    rod_h=0.25, rod_z0=0.30, rod_zmin=0.0, margin=0.10, k_rel=0.5, Le_rel=2.0,
    release_omega=30.0,
    jig_freq=2.5, jig_zeta=0.12, jig_couple=0.3, jig_sigma=1.0, jig_clamp_rel=0.25,
    root_ax=0.015, root_fx=0.9, root_ay=0.025, root_fy=1.8,
    impulses=((10.0, 0.6), (30.0, 0.6), (52.0, 0.6)),
    seam_facing_min=-0.25, rim_lo=-0.7, rim_hi=0.2, bulge_cap_rel=0.5,
    act_rel=0.5, lim_knee=0.6, lim_k_mult=8.0, mask_lo=0.0, mask_hi=0.5,
)


def build_schedule(dt, n):
    t = np.arange(n) * dt
    z = np.full(n, P['rod_z0']); phase = np.array(['free'] * n, dtype=object); spd = np.zeros(n)
    cyc = np.full(n, -1)
    tt = 1.0; ci = 0
    span = P['rod_z0'] - P['rod_zmin']
    for v, nc in ((0.1, 2), (0.5, 4), (2.0, 6)):
        for _ in range(nc):
            ti = span / v
            for name, dur in (('insert', ti), ('hold', 1.0), ('retract', ti), ('wait', 1.5)):
                sel = (t >= tt) & (t < tt + dur)
                if name == 'insert':
                    z[sel] = P['rod_z0'] - v * (t[sel] - tt)
                elif name == 'hold':
                    z[sel] = P['rod_zmin']
                elif name == 'retract':
                    z[sel] = P['rod_zmin'] + v * (t[sel] - tt)
                phase[sel] = name; spd[sel] = v; cyc[sel] = ci
                tt += dur
            ci += 1
    return t, z, phase, spd, cyc


def bulge_cubic(Pr, Nr, F, wts):
    """Coeficientes (c1,c2,c3) do volume adicionado por Pr + a*wts*Nr: dV(a) = c1 a + c2 a^2 + c3 a^3 (exato p/ malha triangular)."""
    b = wts[:, None] * Nr
    p0, p1, p2 = Pr[F[:, 0]], Pr[F[:, 1]], Pr[F[:, 2]]
    b0, b1, b2 = b[F[:, 0]], b[F[:, 1]], b[F[:, 2]]
    det = lambda a_, b_, c_: np.einsum('ij,ij->i', a_, np.cross(b_, c_))
    c1 = (det(b0, p1, p2) + det(p0, b1, p2) + det(p0, p1, b2)).sum() / 6
    c2 = (det(b0, b1, p2) + det(b0, p1, b2) + det(p0, b1, b2)).sum() / 6
    c3 = det(b0, b1, b2).sum() / 6
    return float(c1), float(c2), float(c3)


def solve_cubic_amp(cub, target, a0):
    c1, c2, c3 = cub
    a = a0
    for _ in range(4):
        g = c1 * a + c2 * a * a + c3 * a ** 3 - target
        dg = c1 + 2 * c2 * a + 3 * c3 * a * a
        if abs(dg) < 1e-12:
            break
        a -= g / dg
    return a


def unique_edges(F):
    e = np.concatenate([F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 0]]], 0)
    e.sort(1)
    return np.unique(e, axis=0)


def run(method, D, level, dt=1 / 60, dur=60.0, out_dir=None, wind_every=6):
    n = int(round(dur / dt))
    r = D / 2.0
    w = r * (1 + P['margin']); k = P['k_rel'] * w; Le = P['Le_rel'] * w
    R0 = P['radii'][0]
    regions = []
    for side in (-1, 1):
        c = np.array([side * P['cx'], 0.0, 0.0])
        Pr, Nr, F = ellipsoid(level, P['radii'], c)
        u_nb = np.array([-float(side), 0.0, 0.0])
        AVr = vertex_area_vectors(Pr, F)
        facing = Nr @ u_nb
        # conjunto da costura (numerador do volume): onde o campo de abertura pode agir
        cand = np.nonzero(facing > P['seam_facing_min'])[0]
        # peso fixo do bojo (borda ao redor da costura, sem encarar a vizinha) -> denominador constante
        x_ = np.clip((facing - P['rim_lo']) / (P['rim_hi'] - P['rim_lo']), 0.0, 1.0)
        beta = 16.0 * x_ * x_ * (1.0 - x_) ** 2
        den0 = float((beta * (Nr * AVr).sum(1)).sum())
        ph_ = np.array([0, 0, -1.0])
        bmask = beta * (1.0 - smoothstep(P['mask_lo'], P['mask_hi'], Nr @ ph_))
        cub = bulge_cubic(Pr, Nr, F, bmask)
        regions.append(dict(c=c, Pr=Pr, Nr=Nr, F=F, AV=AVr, V0=mesh_volume(Pr, F), u_nb=u_nb, cub=cub,
                            beta=beta, den0=den0, cand=cand, edges=unique_edges(F), o=np.zeros(3), ov=np.zeros(3)))
    t, zr, phase, spd, cyc = build_schedule(dt, n)
    K = (2 * np.pi * P['jig_freq']) ** 2; Cd_ = 2 * P['jig_zeta'] * np.sqrt(K); Kc = P['jig_couple'] * K
    imp_frames = {int(round(ti / dt)): dv for ti, dv in P['impulses']}
    S0 = np.array([0, 0, P['rod_z0']]); a_hat = np.array([0, 1.0, 0]); ph = np.array([0, 0, -1.0])
    c_state = 0.0; c_vel = 0.0
    rec = {k_: np.full(n, np.nan) for k_ in ('clear', 'crater', 'lateral', 'volL', 'volR', 'maxdisp', 'canal_min', 'interpen', 'gap_mid', 'dV_est_err')}
    clamp_hits = 0
    snap_frames = {int(round(x / dt)) for x in (0.5, 4.0, 7.0)}
    snaps = {}
    for i in range(n):
        ti = t[i]
        root = np.array([P['root_ax'] * np.sin(2 * np.pi * P['root_fx'] * ti), P['root_ay'] * np.sin(2 * np.pi * P['root_fy'] * ti), 0])
        acc_root = np.array([-P['root_ax'] * (2 * np.pi * P['root_fx']) ** 2 * np.sin(2 * np.pi * P['root_fx'] * ti),
                             -P['root_ay'] * (2 * np.pi * P['root_fy']) ** 2 * np.sin(2 * np.pi * P['root_fy'] * ti), 0])
        # --- jiggle acoplado
        if i in imp_frames:
            for g in regions:
                g['ov'][1] -= imp_frames[i]
        oL, oR = regions[0]['o'].copy(), regions[1]['o'].copy()
        for g, onb in ((regions[0], oR), (regions[1], oL)):
            acc = -K * g['o'] - Cd_ * g['ov'] - acc_root - Kc * (g['o'] - onb)
            if method.startswith('R2C'):
                lim = P['jig_clamp_rel'] * R0; knee = P['lim_knee'] * lim; on = np.linalg.norm(g['o'])
                if on > knee:
                    acc = acc - P['lim_k_mult'] * K * (on - knee) * g['o'] / on
            g['ov'] = g['ov'] + acc * dt
            g['o'] = g['o'] + g['ov'] * dt
            nrm = np.linalg.norm(g['o'])
            if nrm > P['jig_clamp_rel'] * R0:
                clamp_hits += 1
                g['o'] *= P['jig_clamp_rel'] * R0 / nrm
        Sm = []
        for g in regions:
            S, s, q = squash_matrix(g['o'][1], R0, P['jig_sigma']); g['S'] = S; g['q'] = q
        need = P['radii'][0] * regions[0]['q'] + P['radii'][0] * regions[1]['q'] + P['g_min']
        sep = (regions[1]['c'] + regions[1]['o'] - regions[0]['c'] - regions[0]['o'])[0]
        if sep < need:
            corr = need - sep
            regions[0]['o'][0] -= corr / 2; regions[1]['o'][0] += corr / 2
            rv = regions[1]['ov'][0] - regions[0]['ov'][0]
            if rv < 0:
                m_ = 0.5 * (regions[1]['ov'][0] + regions[0]['ov'][0])
                regions[0]['ov'][0] = m_; regions[1]['ov'][0] = m_
        # --- objeto e canal
        z = zr[i]
        A = np.array([0, -P['rod_h'], z]); B = np.array([0, P['rod_h'], z])
        c_rod = P['rod_z0'] - z
        if c_rod >= c_state:
            c_vel = (c_rod - c_state) / dt if i > 0 else 0.0
            c_state = c_rod
        else:
            om = P['release_omega']
            acc = -om * om * (c_state - c_rod) - 2 * om * c_vel
            c_vel += acc * dt; c_state += c_vel * dt
            if c_state < c_rod:
                c_state = c_rod; c_vel = 0.0
        canal = Canal(S0, a_hat, P['rod_h'], ph, c_state + w, w, k, Le)
        finals = []
        for gi, g in enumerate(regions):
            S = g['S']; Sinv = np.linalg.inv(S)
            ctr = root + g['c'] + g['o']
            Pa = root + g['c'] + g['o'] + (g['Pr'] - g['c']) @ S.T
            Na = g['Nr'] @ Sinv
            Na /= np.linalg.norm(Na, axis=1, keepdims=True)
            AVa = g['AV'] @ Sinv
            if method == 'B0':
                disp = np.zeros_like(Pa)
            elif method == 'B1':
                disp = baseline_radial_project(Pa, A, B, r, P['margin'])
            elif method == 'B2':
                disp = baseline_radial_soft(Pa, A, B, w, k)
            else:
                sgn = canal.side_sign(ctr)
                disp, s_, e_ = canal.parting(Pa, sgn)
                if method.startswith('R2'):
                    act = 1.0
                    if method in ('R2C',):
                        cd = g['cand']
                        q = seg_closest(Pa[cd], A, B)
                        gap_min = float(np.linalg.norm(Pa[cd] - q, axis=1).min()) - r
                        act = 1.0 - float(smoothstep(0.0, P['act_rel'] * w, np.array([gap_min]))[0])
                        disp = disp * act
                    g['act'] = act
                    cd = g['cand']
                    dV_est = float((disp[cd] * AVa[cd]).sum())
                    bf = g['beta'] * (1.0 - smoothstep(P['mask_lo'], P['mask_hi'], Na @ ph))
                    if method == 'R2A':
                        den = float((bf * (Na * AVa).sum(1)).sum())
                        amp = float(np.clip(-dV_est / den, 0.0, P['bulge_cap_rel'] * R0)) if den > 1e-12 else 0.0
                    else:
                        a0 = -dV_est / g['cub'][0]
                        amp = float(np.clip(solve_cubic_amp(g['cub'], -dV_est, a0), 0.0, P['bulge_cap_rel'] * R0))
                    disp = disp + (amp * bf)[:, None] * Na
                if method == 'M_ph':
                    # variante pós-hoc: bojo não age em faces voltadas para a direção de avanço
                    cd = g['cand']
                    dV_est = float((disp[cd] * AVa[cd]).sum())
                    bf = g['beta'] * (1.0 - smoothstep(0.0, 0.5, Na @ ph))
                    den = float((bf * (Na * AVa).sum(1)).sum())
                    amp = float(np.clip(-dV_est / den, 0.0, P['bulge_cap_rel'] * R0)) if den > 1e-12 else 0.0
                    disp = disp + (amp * bf)[:, None] * Na
                if method == 'M':
                    cd = g['cand']
                    dV_est = float((disp[cd] * AVa[cd]).sum())
                    amp = float(np.clip(-dV_est / g['den0'], 0.0, P['bulge_cap_rel'] * R0))
                    disp = disp + (amp * g['beta'])[:, None] * Na
                    g['dV_est'] = dV_est
            Pf = Pa + disp
            finals.append(Pf)
            g['Pf'] = Pf; g['disp'] = disp
        # --- métricas por quadro
        vL = mesh_volume(regions[0]['Pf'], regions[0]['F']); vR = mesh_volume(regions[1]['Pf'], regions[1]['F'])
        rec['volL'][i] = abs(vL - regions[0]['V0']) / regions[0]['V0']
        rec['volR'][i] = abs(vR - regions[1]['V0']) / regions[1]['V0']
        dall = np.concatenate([regions[0]['disp'], regions[1]['disp']])
        rec['crater'][i] = max(0.0, float((dall @ ph).max())) / r
        rec['lateral'][i] = float(np.abs(dall @ canal.n).max()) / r
        rec['maxdisp'][i] = float(np.linalg.norm(dall, axis=1).max()) / r
        cmin = 1e9
        for g in regions:
            Pf = g['Pf']; F = g['F']; E = g['edges']
            pts = np.concatenate([Pf, Pf[F].mean(1), 0.5 * (Pf[E[:, 0]] + Pf[E[:, 1]])])
            q = seg_closest(pts, A, B)
            cmin = min(cmin, float(np.linalg.norm(pts - q, axis=1).min()) - r)
        rec['clear'][i] = cmin / r
        if method == 'M':
            # erro da estimativa de 1a ordem vs volume exato (antes do bojo) — diagnóstico
            pass
        if i % wind_every == 0:
            depth = 0.0
            for a_, b_ in ((0, 1), (1, 0)):
                Pa_, Pb_ = regions[a_]['Pf'], regions[b_]['Pf']
                lo = Pb_.min(0) - 0.01; hi = Pb_.max(0) + 0.01
                sel = np.all((Pa_ >= lo) & (Pa_ <= hi), 1)
                if sel.any():
                    wv, dv = inside_depth(Pa_[sel], Pb_, regions[b_]['F'])
                    ins = wv > 0.5
                    if ins.any():
                        depth = max(depth, float(dv[ins].max()))
            rec['interpen'][i] = depth / R0
            if z <= 0.10:
                zs = np.linspace(z, 0.14, 6)
                O = np.array([[-1.0, y, zz] for y in (-0.05, 0.0, 0.05) for zz in zs])
                _, xLmax = ray_x(O, regions[0]['Pf'], regions[0]['F'])
                xRmin, _ = ray_x(O, regions[1]['Pf'], regions[1]['F'])
                gap = xRmin - xLmax
                gap = np.where(np.isnan(gap), np.inf, gap)
                rec['canal_min'][i] = float(gap.min()) / D
        if phase[i] == 'hold':
            O = np.array([[-1.0, 0.0, 0.07]])
            _, xL = ray_x(O, regions[0]['Pf'], regions[0]['F'])
            xR, _ = ray_x(O, regions[1]['Pf'], regions[1]['F'])
            rec['gap_mid'][i] = float(xR[0] - xL[0]) if np.isfinite(xR[0] - xL[0]) else np.nan
        if i in snap_frames and out_dir:
            snaps[i] = [g['Pf'].copy() for g in regions]
    # --- recuperação por ciclo
    recov = []
    for ci in range(int(cyc.max()) + 1):
        idx = np.nonzero((cyc == ci) & np.isin(phase, ['retract', 'wait']) & (zr - r >= 0.155))[0]
        if not len(idx):
            continue
        i0 = idx[0]
        after = np.nonzero(rec['maxdisp'][i0:] < 0.01)[0]
        recov.append(dict(cycle=ci, speed=float(spd[i0]), t_exit=float(t[i0]),
                          recovery_s=float(after[0] * dt) if len(after) else float('inf')))
    res = dict(method=method, D=D, level=level, clamp_hits=clamp_hits, recov=recov)
    return res, rec, (t, zr, phase, spd), snaps, regions


def summarize(res, rec, sched, crit):
    t, zr, phase, spd = sched
    c = crit['contact']
    D = res['D']; out = {}
    groups = {f'v{v}': (spd == v) for v in c['speeds']}
    groups['free'] = (phase == 'free')
    inside = zr <= 0.10
    for gname, sel in groups.items():
        g = {}
        def mx(key, s=sel):
            a = rec[key][s]; a = a[np.isfinite(a)]
            return float(a.max()) if len(a) else None
        def mn(key, s=sel):
            a = rec[key][s]; a = a[np.isfinite(a)]
            return float(a.min()) if len(a) else None
        g['clearance_min_over_r'] = mn('clear', sel & inside)
        g['crater_max_over_r'] = mx('crater')
        g['lateral_hold_min_over_r'] = mn('lateral', sel & (phase == 'hold'))
        g['canal_open_min_over_D'] = mn('canal_min', sel & inside)
        g['volume_rel_err_max'] = max(mx('volL') or 0, mx('volR') or 0)
        g['interpen_max_over_R0'] = mx('interpen')
        out[gname] = g
    rc = [x['recovery_s'] for x in res['recov']]
    out['recovery_max_s'] = max(rc) if rc else None
    out['recovery_by_cycle'] = res['recov']
    gm = rec['gap_mid'][np.isfinite(rec['gap_mid'])]
    out['gap_hold_mid_mean'] = float(gm.mean()) if len(gm) else None
    out['clamp_hits'] = res['clamp_hits']
    return out


def verdict_run(summ, crit):
    c = crit['contact']; fails = []
    def chk(name, val, ok):
        if val is None:
            return
        if not ok(val):
            fails.append(f'{name}={val:.4g}')
    for g in [k for k in summ if k.startswith('v') or k == 'free']:
        s = summ[g]
        chk(f'C1[{g}] clearance', s['clearance_min_over_r'], lambda v: v >= c['C1_clearance_min_over_r'])
        chk(f'C2[{g}] crater', s['crater_max_over_r'], lambda v: v <= c['C2_crater_depth_max_over_r'])
        if g != 'free':
            chk(f'C3[{g}] lateral', s['lateral_hold_min_over_r'], lambda v: v >= c['C3_lateral_parting_min_over_r'])
            chk(f'C4[{g}] canal', s['canal_open_min_over_D'], lambda v: v >= c['C4_canal_open_min_over_D'])
        chk(f'C7[{g}] volume', s['volume_rel_err_max'], lambda v: v <= c['C7_volume_rel_err_max'])
        chk(f'C8[{g}] interpen', s['interpen_max_over_R0'], lambda v: v <= c['C8_interpenetration_max_over_R0'])
    chk('C6 recovery', summ['recovery_max_s'], lambda v: v <= c['C6_recovery_time_max_s'])
    chk('C9 clamp', float(summ['clamp_hits']), lambda v: v <= c['C9_jiggle_clamp_hits_max'])
    return fails


def write_obj(path, Ps, Fs):
    with open(path, 'w') as fh:
        off = 0
        for Pm, Fm in zip(Ps, Fs):
            for p in Pm:
                fh.write(f'v {p[0]:.6f} {p[1]:.6f} {p[2]:.6f}\n')
            for f in Fm:
                fh.write(f'f {f[0]+1+off} {f[1]+1+off} {f[2]+1+off}\n')
            off += len(Pm)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--level', type=int, default=3)
    ap.add_argument('--methods', default='B0,B1,B2,M_nb,M')
    ap.add_argument('--diameters', default=None)
    ap.add_argument('--wind-every', type=int, default=6)
    ap.add_argument('--out', default=os.path.join(ROOT, 'results', 'mirror'))
    ap.add_argument('--tag', default='')
    ap.add_argument('--set', action='append', default=[], help='override de parâmetro pós-hoc, ex.: Le_rel=1.0 (marcar com --tag)')
    a = ap.parse_args()
    for kv in a.set:
        k_, v_ = kv.split('=')
        P[k_] = float(v_)
    crit_bytes = open(CRIT_PATH, 'rb').read()
    crit = json.loads(crit_bytes); sha = hashlib.sha256(crit_bytes).hexdigest()
    os.makedirs(a.out, exist_ok=True)
    Ds = [float(x) for x in a.diameters.split(',')] if a.diameters else crit['contact']['diameters']
    r2p = os.path.join(ROOT, 'criteria', 'criteria_r2.json')
    sha2 = hashlib.sha256(open(r2p, 'rb').read()).hexdigest() if os.path.exists(r2p) else None
    allres = dict(criteria_sha256=sha, criteria_r2_sha256=sha2, level=a.level, params=P, runs=[])
    for m in a.methods.split(','):
        for D in Ds:
            t0 = time.time()
            res, rec, sched, snaps, regions = run(m, D, a.level, out_dir=a.out, wind_every=a.wind_every)
            summ = summarize(res, rec, sched, crit)
            fails = verdict_run(summ, crit)
            allres['runs'].append(dict(method=m, D=D, summary=summ, fails=fails, wall_s=time.time() - t0))
            tag = f'contact_L{a.level}{a.tag}_{m}_D{D:.3f}'
            np.savez_compressed(os.path.join(a.out, tag + '.npz'), t=sched[0], z=sched[1], speed=sched[3], **rec)
            for fi, Ps in snaps.items():
                write_obj(os.path.join(a.out, f'{tag}_f{fi}.obj'), Ps, [g['F'] for g in regions])
            print(f'{m:5s} D={D:.3f} fails={len(fails)} {fails[:4]} ({time.time()-t0:.1f}s)', flush=True)
    with open(os.path.join(a.out, f'contact_L{a.level}{a.tag}_summary.json'), 'w') as fh:
        json.dump(allres, fh, indent=1, default=float)


if __name__ == '__main__':
    main()
