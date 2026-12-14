"""Calibra a tabela de helpers e roda as varreduras de referência.

Uso:  python3 tools/sweep.py            (a partir da raiz do projeto)
Saídas:
  data/aux_rig_table.json          tabela junta -> auxiliares -> curvas (lida pelo Godot)
  results/reference_twist.csv      varredura de torção
  results/reference_bend.csv       varredura de dobra
  results/reference_combined.csv   pose combinada
  results/calibration.csv          resultado da calibração por chave (inclui teto)
"""
import csv, json, math, os, sys
import numpy as np
sys.path.insert(0, os.path.dirname(__file__))
import reference_model as R

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.makedirs(os.path.join(ROOT, 'results'), exist_ok=True)
os.makedirs(os.path.join(ROOT, 'data'), exist_ok=True)

I = np.array([0, 0, 0, 1.0])
P, TRIS, NLAT, YS = R.build_mesh()
M = R.Metrics(P, TRIS, NLAT, YS)
RY = P[:, 1]
TOL = 0.02          # tolerância de volume relativo registrada (|v-1| <= 2%)
SWING_FRACTION = 0.5
KEYS = [0, 15, 30, 45, 60, 75, 90, 105, 120, 135, 150, 165]
RBF_AZ = [0, 45, 90, 135, 180, 225, 270, 315]
RBF_SIGMA = 20.0

def bend_q(phi_deg, az_deg=0.0):
    a = math.radians(az_deg)
    return R.q_axis_angle([math.cos(a), 0, math.sin(a)], math.radians(phi_deg))

def twist_q(th_deg):
    return R.q_axis_angle([0, 1, 0], math.radians(th_deg))

def pose_helper(qD, qE, push, scale, n_twist=0, gain=1.0):
    names, W = R.build_weights(RY, n_twist, True)
    sw, _, _ = R.swing_twist_y(qD)
    d = R.q_to_mat(sw) @ np.array([0, 1.0, 0])
    horiz = np.array([d[0], 0, d[2]]); hn = np.linalg.norm(horiz)
    outer = -horiz/hn if hn > 1e-6 else np.zeros(3)
    rot = R.q_power_identity(sw, SWING_FRACTION*gain)
    tf = (rot, outer*push*gain*R.RADIUS, np.array([1+(scale-1)*gain, 1, 1+(scale-1)*gain]))
    return R.skin_lbs(P, W, R.bone_matrices(names, n_twist, qD, qE, tf))

# ---------------------------------------------------------------- calibração
def calibrate():
    rows, push_keys, scale_keys = [], [], []
    for phi in KEYS:
        qD = bend_q(phi)
        if phi == 0:
            push_keys.append(0.0); scale_keys.append(1.0)
            rows.append(dict(angle=phi, push=0, scale=1, vol=1, dihedral=11.25, within_tol=True, note='repouso'))
            continue
        best = None
        t_prev = push_keys[-1]
        # push monotônico e com passo limitado: evita curva serrilhada quando o diedro
        # máximo é dominado pela dobra interna (auto-contato), que é ruidosa.
        for t in np.arange(t_prev, min(1.0, t_prev + 0.15) + 1e-9, 0.05):
            f = lambda s: M.evaluate(pose_helper(qD, I, t, s), R.ELBOW_REGION)
            lo, hi = 0.8, 2.5
            vhi = f(hi)['vol_region']
            if vhi < 1.0:
                cand = (hi, f(hi), False)
            else:
                for _ in range(22):
                    mid = 0.5*(lo+hi)
                    if f(mid)['vol_region'] < 1.0: lo = mid
                    else: hi = mid
                s = 0.5*(lo+hi); m = f(s)
                cand = (s, m, abs(m['vol_region']-1) <= TOL)
            key = (not cand[2], cand[1]['dihedral_max'], t)
            if best is None or key < best[0]:
                best = (key, t, cand)
        _, t, (s, m, ok) = best
        push_keys.append(round(float(t), 4)); scale_keys.append(round(float(s), 4))
        rows.append(dict(angle=phi, push=round(float(t),4), scale=round(float(s),4),
                         vol=round(m['vol_region'],4), dihedral=round(m['dihedral_max'],2),
                         within_tol=ok, note='' if ok else 'teto: escala máx. 2.5 não atinge 1.0'))
        print('calib', rows[-1], flush=True)
    return rows, push_keys, scale_keys

def build_table(push_keys, scale_keys, tw_scale_keys, n_twist=3):
    dirs, push, sdelta = [[0, 1, 0]], [0.0], [0.0]
    for az in RBF_AZ:
        for phi, p, s in zip(KEYS, push_keys, scale_keys):
            if phi == 0: continue
            d = R.q_to_mat(bend_q(phi, az)) @ np.array([0, 1.0, 0])
            dirs.append([round(float(x), 6) for x in d]); push.append(p); sdelta.append(round(s-1, 4))
    return {
        "version": 1,
        "description": "Tabela junta -> auxiliares -> curva de resposta. Ângulos em graus, push em unidades de raio.",
        "joints": [
            {
                "name": "elbow", "parent_bone": "U", "driver_bone": "D", "twist_axis": [0, 1, 0],
                "aux": [{
                    "bone": "H", "kind": "volume_helper", "rest_offset": [0, 1, 0],
                    "swing_fraction": SWING_FRACTION, "twist_fraction": 0.0,
                    "push_radius": R.RADIUS, "driver_mode": "curve",
                    "curve": {"input": "swing_angle_deg", "keys": KEYS, "push": push_keys, "scale": scale_keys},
                    "rbf": {"input": "swing_dir", "sigma_deg": RBF_SIGMA, "dirs": dirs,
                            "push": push, "scale_delta": sdelta}
                }]
            },
            {
                "name": "wrist", "parent_bone": "D", "driver_bone": "E", "twist_axis": [0, 1, 0],
                "twist_bones": {"count": n_twist, "distribution": "even", "zone": list(R.TWIST_ZONE),
                                "radial_scale_curve": {"input": "twist_angle_deg", "keys": TWIST_KEYS,
                                                       "scale": tw_scale_keys, "enabled": False}}
            }
        ]
    }

def rbf_from_table(tab):
    rb = tab['joints'][0]['aux'][0]['rbf']
    return R.RBF(rb['dirs'], rb['push'], rb['sigma_deg']), R.RBF(rb['dirs'], rb['scale_delta'], rb['sigma_deg'])

# ---------------------------------------------------------------- varreduras

def row(angle, cfg, m):
    return dict(angle=angle, config=cfg, vol_region=round(m['vol_region'], 4), vol_total=round(m['vol_total'], 4),
                dihedral_max=round(m['dihedral_max'], 2), min_ring_radius=round(m['min_ring_radius'], 4),
                max_ring_radius=round(m['max_ring_radius'], 4),
                degenerate=m['degenerate'])

TWIST_KEYS = [0, 30, 60, 90, 120, 150, 180]

def calibrate_twist_scale(n=3):
    names, W = R.build_weights(RY, n, False)
    keys = []
    rows = []
    for th in TWIST_KEYS:
        qE = twist_q(th)
        f = lambda s: M.evaluate(R.skin_lbs(P, W, R.bone_matrices(names, n, I, qE, twist_scale=s)), R.TWIST_REGION)
        if th == 0:
            keys.append(1.0); rows.append(dict(angle=th, scale=1.0, vol=1.0, max_ring_radius=1.0)); continue
        lo, hi = 1.0, 1.6
        for _ in range(24):
            mid = 0.5*(lo+hi)
            if f(mid)['vol_region'] < 1.0: lo = mid
            else: hi = mid
        sc = round(0.5*(lo+hi), 4); m = f(sc)
        keys.append(sc)
        rows.append(dict(angle=th, scale=sc, vol=round(m['vol_region'],4), max_ring_radius=round(m['max_ring_radius'],4)))
        print('twist-scale', rows[-1], flush=True)
    return keys, rows

def twist_sweep(scale_keys):
    out = []
    base = R.build_weights(RY, 0, False)
    tb = {n: R.build_weights(RY, n, False) for n in (1, 2, 3, 5, 8)}
    for th in range(0, 181, 5):
        qE = twist_q(th)
        names, W = base
        mats = R.bone_matrices(names, 0, I, qE)
        out.append(row(th, 'lbs', M.evaluate(R.skin_lbs(P, W, mats), R.TWIST_REGION)))
        out.append(row(th, 'dqs', M.evaluate(R.skin_dqs(P, W, mats), R.TWIST_REGION)))
        for n, (names, W) in tb.items():
            mats = R.bone_matrices(names, n, I, qE)
            out.append(row(th, f'twist_bones_{n}', M.evaluate(R.skin_lbs(P, W, mats), R.TWIST_REGION)))
        names, W = tb[3]
        sc = float(np.interp(th, TWIST_KEYS, scale_keys))
        mats = R.bone_matrices(names, 3, I, qE, twist_scale=sc)
        out.append(row(th, 'twist_bones_3_scaled', M.evaluate(R.skin_lbs(P, W, mats), R.TWIST_REGION)))
    return out

def bend_sweep(tab):
    out = []
    aux = tab['joints'][0]['aux'][0]; cv = aux['curve']
    rp, rs = rbf_from_table(tab)
    names, W = R.build_weights(RY, 0, False)
    for phi in range(0, 151, 5):
        qD = bend_q(phi)
        mats = R.bone_matrices(names, 0, qD, I)
        out.append(row(phi, 'lbs', M.evaluate(R.skin_lbs(P, W, mats), R.ELBOW_REGION)))
        out.append(row(phi, 'dqs', M.evaluate(R.skin_dqs(P, W, mats), R.ELBOW_REGION)))
        out.append(row(phi, 'helper_rot_only', M.evaluate(pose_helper(qD, I, 0, 1), R.ELBOW_REGION)))
        p = np.interp(phi, cv['keys'], cv['push']); s = np.interp(phi, cv['keys'], cv['scale'])
        out.append(row(phi, 'helper_curve', M.evaluate(pose_helper(qD, I, p, s), R.ELBOW_REGION)))
        for az in (0.0, 22.5):
            q = bend_q(phi, az)
            d = R.q_to_mat(q) @ np.array([0, 1.0, 0])
            p = rp.eval(d) if phi > 0 else 0.0; s = 1 + (rs.eval(d) if phi > 0 else 0.0)
            out.append(row(phi, f'helper_rbf_az{az:g}', M.evaluate(pose_helper(q, I, p, s), R.ELBOW_REGION)))
    return out

def combined(tab):
    cv = tab['joints'][0]['aux'][0]['curve']
    out = []
    for phi, th in ((90, 90), (120, 150)):
        qD, qE = bend_q(phi), twist_q(th)
        names, W = R.build_weights(RY, 0, False)
        mats = R.bone_matrices(names, 0, qD, qE)
        for cfg, Q in (('lbs', R.skin_lbs(P, W, mats)), ('dqs', R.skin_dqs(P, W, mats))):
            m1 = M.evaluate(Q, R.ELBOW_REGION); m2 = M.evaluate(Q, R.TWIST_REGION)
            out.append(dict(bend=phi, twist=th, config=cfg, vol_elbow=round(m1['vol_region'],4),
                            vol_twist=round(m2['vol_region'],4), vol_total=round(m1['vol_total'],4),
                            dihedral_max=round(m1['dihedral_max'],2)))
        p = np.interp(phi, cv['keys'], cv['push']); s = np.interp(phi, cv['keys'], cv['scale'])
        Q = pose_helper(qD, qE, p, s, n_twist=3)  # twist bones sem escala radial
        m1 = M.evaluate(Q, R.ELBOW_REGION); m2 = M.evaluate(Q, R.TWIST_REGION)
        out.append(dict(bend=phi, twist=th, config='aux(helper_curve+twist_bones_3)', vol_elbow=round(m1['vol_region'],4),
                        vol_twist=round(m2['vol_region'],4), vol_total=round(m1['vol_total'],4),
                        dihedral_max=round(m1['dihedral_max'],2)))
    return out

def write_csv(name, rows):
    path = os.path.join(ROOT, 'results', name)
    with open(path, 'w', newline='') as f:
        w = csv.DictWriter(f, fieldnames=list(rows[0].keys())); w.writeheader(); w.writerows(rows)
    print('escrito', path)

if __name__ == '__main__':
    calib, pk, sk = calibrate()
    write_csv('calibration.csv', calib)
    twk, twrows = calibrate_twist_scale(3)
    write_csv('calibration_twist_scale.csv', twrows)
    tab = build_table(pk, sk, twk)
    with open(os.path.join(ROOT, 'data', 'aux_rig_table.json'), 'w') as f:
        json.dump(tab, f, indent=1)
    write_csv('reference_twist.csv', twist_sweep(twk))
    write_csv('reference_bend.csv', bend_sweep(tab))
    write_csv('reference_combined.csv', combined(tab))
