import sys, os, json, glob, struct
sys.path.insert(0, '/tmp/cv2pkg')
ROOT = os.path.expanduser('~/workspace/claude-sandbox/contato-macio/soft_contact_sandbox')
os.chdir(ROOT); sys.path.insert(0, 'tools')
import numpy as np
import analyze_godot as ag
import joint_sim as js

crit = json.load(open('criteria/criteria.json'))
GD = os.path.join(ROOT, 'results', 'godot')
ref = js.RefCache()  # keyed by idx%40 below: theta repeats every 10 s = 40 samples
runs = []
for csvp in sorted(glob.glob(os.path.join(GD, 'joint_*_T*.csv'))):
    tag = os.path.basename(csvp)[:-4]
    method, topo = tag[6:tag.rindex('_')], tag[tag.rindex('_')+1:]
    c = ag.read_csv(csvp)
    (nv, every), body = ag.read_bin(os.path.join(GD, tag + '.bin'), b'SBJ1', 2)
    Prest, F = ag.read_obj_faces(os.path.join(GD, tag + '_rest.obj'))
    geo = js.make_geo(Prest, F)
    rsz = 4 + nv * 12
    recs = []
    for off in range(0, len(body), rsz):
        fi = struct.unpack('<i', body[off:off+4])[0]
        Q = np.frombuffer(body[off+4:off+rsz], dtype='<f4').astype(float).reshape(-1, 3)
        recs.append((fi, Q))
    # verify periodicity: Q at sample i == Q at i+40 (same theta, next cycle)
    maxrep = 0.0
    for i in range(len(recs) - 40):
        maxrep = max(maxrep, float(np.abs(recs[i][1] - recs[i+40][1]).max()))
    rec = dict(t=[], theta=[], vol=[], dev=[], groove=[], protrude=[], kmax=[], kref=[], dihedral=[], flipped=[], nrm_err=[])
    cache = {}
    for fi, Q in recs:
        idx = fi // every
        key = idx % 40
        if key not in cache:
            th = js.theta_at(fi / 60.0)
            mt = js.sample_metrics(Q, F, th, key, ref, geo)
            mt.pop('_mask'); mt.pop('_rmask')
            cache[key] = mt
        mt = cache[key]
        th = js.theta_at(fi / 60.0)
        rec['t'].append(fi / 60.0); rec['theta'].append(float(np.degrees(th))); rec['vol'].append(float(c['vol_err'][fi]))
        for k, v in mt.items():
            rec[k].append(v)
    rec = {k: np.array(v) for k, v in rec.items()}
    rec['vol_all'] = c['vol_err'].astype(float)
    fails = js.verdict(rec, crit)
    par = None
    mp = os.path.join(ROOT, 'results', 'mirror', f'joint_{method}_{topo}.npz')
    if os.path.exists(mp):
        mr = np.load(mp)
        par = {k: float(np.abs(mr[k] - rec[k]).max()) for k in ('dev', 'groove', 'dihedral', 'flipped', 'vol_all') if k in mr.files and len(mr[k]) == len(rec[k])}
    runs.append(dict(method=method, topo=topo, fails=fails, parity_vs_mirror_maxabs=par,
                     summary=dict(dev_max=float(rec['dev'].max()), vol_max=float(rec['vol_all'].max()),
                                  flipped_max=int(rec['flipped'].max()), by_theta=js.by_theta(rec, crit)),
                     deform_ms_mean=float(c['deform_us'].mean() / 1000),
                     deform_ms_p95=float(np.percentile(c['deform_us'], 95) / 1000),
                     periodicity_maxabs=maxrep))
    json.dump(runs, open(os.path.join(GD, 'verdict_joint.json'), 'w'), indent=1, default=float)
    print(f"[joint] {tag}: fails={len(fails)} dev_max={rec['dev'].max():.3f} flipped={int(rec['flipped'].max())} rep={maxrep:.2e}", flush=True)
print('DONE joint', len(runs))
