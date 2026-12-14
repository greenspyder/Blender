"""Aplica os critérios (criteria/criteria.json) às saídas do teste Godot (results/godot/) com o MESMO código de métrica do espelho,
e mede paridade Godot x espelho Python. Uso (da raiz do projeto, depois de rodar tests/run_all.gd):

    python3 tools/analyze_godot.py

Requer: numpy, opencv-python (cv2), gcc (compila tools/mirror/libwind.so se faltar).
Saída: results/godot/verdict.json e results/godot/VERDICT.md
"""
import glob, hashlib, json, os, re, struct, subprocess, sys
import numpy as np

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..'))
MIR = os.path.join(ROOT, 'tools', 'mirror')
sys.path.insert(0, MIR)
if not os.path.exists(os.path.join(MIR, 'libwind.so')):
    subprocess.check_call(['gcc', '-O3', '-shared', '-fPIC', '-o', os.path.join(MIR, 'libwind.so'), os.path.join(MIR, 'wind.c'), '-lm'])
import contact_sim as cs  # noqa: E402
import joint_sim as js  # noqa: E402

GD = os.environ.get('SANDBOX_GODOT_DIR', os.path.join(ROOT, 'results', 'godot'))


def read_obj_faces(path):
    V, F = [], []
    for ln in open(path):
        if ln.startswith('v '):
            V.append([float(x) for x in ln.split()[1:4]])
        elif ln.startswith('f '):
            F.append([int(x) - 1 for x in ln.split()[1:4]])
    return np.array(V), np.array(F, dtype=np.int64)


def read_csv(path):
    lines = open(path).read().strip().split('\n')
    hdr = lines[0].split(',')
    cols = {h: [] for h in hdr}
    for ln in lines[1:]:
        for h, v in zip(hdr, ln.split(',')):
            cols[h].append(v)
    out = {}
    for h, v in cols.items():
        try:
            out[h] = np.array([float(x) for x in v])
        except ValueError:
            out[h] = np.array(v, dtype=object)
    return out


def read_bin(path, magic, nheader):
    b = open(path, 'rb').read()
    assert b[:4] == magic, path
    hdr = struct.unpack('<' + 'i' * nheader, b[4:4 + 4 * nheader])
    return hdr, b[4 + 4 * nheader:]


def mirror_name(level, method, D):
    """Nome do .npz do espelho correspondente ao método Godot."""
    if method.startswith('R2A_Le'):
        return f'contact_L{level}_r2_Le{method[6:]}_R2A_D{D:.3f}.npz'
    if method.startswith('R2C'):
        return f'contact_L{level}_r2C_{method}_D{D:.3f}.npz'
    return f'contact_L{level}_{method}_D{D:.3f}.npz'


def analyze_contact(crit):
    runs = []
    for csvp in sorted(glob.glob(os.path.join(GD, 'contact_L*_D*.csv'))):
        tag = os.path.basename(csvp)[:-4]
        m = re.match(r'contact_L(\d+)_(.+)_D([\d.]+)$', tag)
        level, method, D = int(m.group(1)), m.group(2), float(m.group(3))
        c = read_csv(csvp)
        n = len(c['frame']); r = D / 2
        (nL, nR, every), body = read_bin(os.path.join(GD, tag + '.bin'), b'SBX1', 3)
        Vrest, Fall = read_obj_faces(os.path.join(GD, tag + '_rest.obj'))
        FL = Fall[Fall.max(1) < nL]; FR = Fall[Fall.min(1) >= nL] - nL
        rec = {k: np.full(n, np.nan) for k in ('clear', 'crater', 'lateral', 'volL', 'volR', 'maxdisp', 'canal_min', 'interpen', 'gap_mid')}
        for k in ('clear', 'crater', 'lateral', 'volL', 'volR', 'maxdisp'):
            rec[k] = c[k].astype(float)
        rec_sz = 4 + (nL + nR) * 12
        R0 = cs.P['radii'][0]
        for off in range(0, len(body), rec_sz):
            fi = struct.unpack('<i', body[off:off + 4])[0]
            arr = np.frombuffer(body[off + 4:off + rec_sz], dtype='<f4').astype(float).reshape(-1, 3)
            PL, PR = arr[:nL], arr[nL:]
            depth = 0.0
            for Pa_, Pb_, Fb in ((PL, PR, FR), (PR, PL, FL)):
                lo = Pb_.min(0) - 0.01; hi = Pb_.max(0) + 0.01
                sel = np.all((Pa_ >= lo) & (Pa_ <= hi), 1)
                if sel.any():
                    wv, dv = cs.inside_depth(Pa_[sel], Pb_, Fb)
                    if (wv > 0.5).any():
                        depth = max(depth, float(dv[wv > 0.5].max()))
            rec['interpen'][fi] = depth / R0
            z = c['z'][fi]
            if z <= 0.10:
                zs = np.linspace(z, 0.14, 6)
                O = np.array([[-1.0, y, zz] for y in (-0.05, 0.0, 0.05) for zz in zs])
                _, xLmax = cs.ray_x(O, PL, FL); xRmin, _ = cs.ray_x(O, PR, FR)
                gap = np.where(np.isnan(xRmin - xLmax), np.inf, xRmin - xLmax)
                rec['canal_min'][fi] = float(gap.min()) / D
            if c['phase'][fi] == 'hold':
                O = np.array([[-1.0, 0.0, 0.07]])
                _, xL = cs.ray_x(O, PL, FL); xR, _ = cs.ray_x(O, PR, FR)
                rec['gap_mid'][fi] = float(xR[0] - xL[0])
        t = c['t']; zr = c['z']; phase = c['phase']; spd = c['speed']; cyc = c['cycle'].astype(int)
        recov = []
        for ci in range(int(cyc.max()) + 1):
            idx = np.nonzero((cyc == ci) & np.isin(phase, ['retract', 'wait']) & (zr - r >= 0.155))[0]
            if not len(idx):
                continue
            i0 = idx[0]
            after = np.nonzero(rec['maxdisp'][i0:] < 0.01)[0]
            recov.append(dict(cycle=ci, speed=float(spd[i0]), t_exit=float(t[i0]), recovery_s=float(after[0] / 60.0) if len(after) else float('inf')))
        bench = json.load(open(os.path.join(GD, tag + '_bench.json')))
        res = dict(method=method, D=D, level=level, clamp_hits=bench['clamp_hits'], recov=recov)
        summ = cs.summarize(res, rec, (t, zr, phase, spd), crit)
        fails = cs.verdict_run(summ, crit)
        # paridade com o espelho (mesmo método/diâmetro/nível)
        par = None
        mp = os.path.join(ROOT, 'results', 'mirror', mirror_name(level, method, D))
        if os.path.exists(mp):
            mr = np.load(mp)
            par = {}
            for k in ('crater', 'lateral', 'volL', 'volR', 'maxdisp'):
                par[k] = float(np.nanmax(np.abs(mr[k] - rec[k])))
            cl = np.minimum(mr['clear'], 0.05 / r)  # Godot limita a clearance longe do objeto
            par['clear'] = float(np.nanmax(np.abs(cl - rec['clear'])))
        runs.append(dict(method=method, D=D, level=level, summary=summ, fails=fails, parity_vs_mirror_maxabs=par,
                         step_ms_mean=float(c['step_us'].mean() / 1000), step_ms_p95=float(np.percentile(c['step_us'], 95) / 1000),
                         amp_loop_us_per_region=bench['amp_loop_us_per_region']))
        print(f'[contact] {tag}: fails={len(fails)} {fails[:3]}')
    return runs


def analyze_joint(crit):
    runs = []
    d = json.load(open(os.path.join(ROOT, 'results', 'mirror', 'joint_lut.json')))
    ref = js.RefCache()
    for csvp in sorted(glob.glob(os.path.join(GD, 'joint_*_T*.csv'))):
        tag = os.path.basename(csvp)[:-4]
        _, method, topo = tag.split('_', 2) if tag.count('_') == 2 else (None, tag[6:tag.rindex('_')], tag[tag.rindex('_') + 1:])
        c = read_csv(csvp)
        (nv, every), body = read_bin(os.path.join(GD, tag + '.bin'), b'SBJ1', 2)
        Prest, F = read_obj_faces(os.path.join(GD, tag + '_rest.obj'))
        geo = js.make_geo(Prest, F)
        rec = dict(t=[], theta=[], vol=[], dev=[], groove=[], protrude=[], kmax=[], kref=[], dihedral=[], flipped=[], nrm_err=[])
        rsz = 4 + nv * 12
        for off in range(0, len(body), rsz):
            fi = struct.unpack('<i', body[off:off + 4])[0]
            Q = np.frombuffer(body[off + 4:off + rsz], dtype='<f4').astype(float).reshape(-1, 3)
            th = js.theta_at(fi / 60.0)
            mt = js.sample_metrics(Q, F, th, fi // every, ref, geo)
            mt.pop('_mask'); mt.pop('_rmask')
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
                         summary=dict(dev_max=float(rec['dev'].max()), vol_max=float(rec['vol_all'].max()), flipped_max=int(rec['flipped'].max()),
                                      by_theta=js.by_theta(rec, crit)),
                         deform_ms_mean=float(c['deform_us'].mean() / 1000), deform_ms_p95=float(np.percentile(c['deform_us'], 95) / 1000)))
        print(f'[joint] {tag}: fails={len(fails)}')
    return runs


def main():
    cb = open(os.path.join(ROOT, 'criteria', 'criteria.json'), 'rb').read()
    crit = json.loads(cb); sha = hashlib.sha256(cb).hexdigest()
    meta = json.load(open(os.path.join(GD, 'run_meta.json'))) if os.path.exists(os.path.join(GD, 'run_meta.json')) else {}
    if meta.get('criteria_sha256') and meta['criteria_sha256'] != sha:
        print('AVISO: criteria.json mudou desde a execução no Godot (hash diferente). Veredito inválido pela regra R2.')
    out = dict(criteria_sha256=sha, godot_meta=meta, contact=analyze_contact(crit), joint=analyze_joint(crit))
    # C5 (proporcionalidade) e fronteira R2S, por método e nível
    c5 = crit['contact']; out['c5'] = []; out['r2_frontier'] = []
    keys = sorted({(r['level'], r['method']) for r in out['contact']})
    for lvl, m in keys:
        rs = [r for r in out['contact'] if r['level'] == lvl and r['method'] == m]
        Ds = np.array([r['D'] for r in rs]); G = np.array([r['summary']['gap_hold_mid_mean'] or np.nan for r in rs], float)
        ok = np.isfinite(G)
        if ok.sum() >= 3:
            a, b = np.polyfit(Ds[ok], G[ok], 1); pr = a * Ds[ok] + b
            r2 = 1 - ((G[ok] - pr) ** 2).sum() / ((G[ok] - G[ok].mean()) ** 2).sum()
            passed = r2 >= c5['C5_proportionality_r2_min'] and c5['C5_proportionality_slope_range'][0] <= a <= c5['C5_proportionality_slope_range'][1]
            out['c5'].append(dict(level=lvl, method=m, slope=float(a), intercept=float(b), r2=float(r2), passed=bool(passed)))
        else:
            out['c5'].append(dict(level=lvl, method=m, slope=float('nan'), intercept=float('nan'), r2=float('nan'), passed=False))
        cl = min(min(r['summary'][g]['clearance_min_over_r'] for g in r['summary'] if g.startswith('v')) for r in rs)
        cr = max(max(r['summary'][g]['crater_max_over_r'] for g in r['summary'] if g.startswith('v')) for r in rs)
        out['r2_frontier'].append(dict(level=lvl, method=m, clearance_min=cl, crater_max=cr, score=min(cl + 0.05, 0.25 - cr)))
    json.dump(out, open(os.path.join(GD, 'verdict.json'), 'w'), indent=1, default=float)
    with open(os.path.join(GD, 'VERDICT.md'), 'w') as fh:
        fh.write(f"# Veredito Godot (pela letra de criteria.json, sha256 {sha[:12]}…)\n\n")
        fh.write('| cenário | método | config | reprovações | step médio (ms) |\n|---|---|---|---|---|\n')
        for r in out['contact']:
            fh.write(f"| contato | {r['method']} | D={r['D']} | {len(r['fails'])}: {'; '.join(r['fails'][:4])} | {r['step_ms_mean']:.2f} |\n")
        fh.write('\n| nível | método | C5 inclinação | R² | C5 | folga mín/r | afundamento máx/r | score (regra R2S) |\n|---|---|---|---|---|---|---|---|\n')
        for c, f in zip(out['c5'], out['r2_frontier']):
            fh.write(f"| {c['level']} | {c['method']} | {c['slope']:.3f} | {c['r2']:.4f} | {'passa' if c['passed'] else 'REPROVA'} | {f['clearance_min']:.3f} | {f['crater_max']:.3f} | {f['score']:.3f} |\n")
        for r in out['joint']:
            fh.write(f"| silhueta | {r['method']} | {r['topo']} | {len(r['fails'])}: {'; '.join(r['fails'][:4])} | {r['deform_ms_mean']:.2f} |\n")
    print('ok ->', os.path.join(GD, 'VERDICT.md'))


if __name__ == '__main__':
    main()
