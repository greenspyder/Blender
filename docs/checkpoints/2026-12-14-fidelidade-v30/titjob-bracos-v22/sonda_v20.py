"""Sonda v20 offline: forma/comprimento dedos fonte (morphs
protoN_fingershort/protoM_fingervol, peso hoje 1,0) + posicao
empilhada (ancoras KL/KR) sobre AY/AZ/BA v19 (fan1,75+roll/tilt
sobre AV/AW/AX massa). Um sub-eixo por vez. Mede contato/dentro/
max_local sem morph (comparavel v19) e com morph (arestas
posadas/rest braco/mao), absz/bbox/cen, uniao, tipSpread/fanMax,
palma x peca. maos21 sem DONE = maos20/19 rotuladas, sem empilhar
GLB retopo. Sem presumir Q31/comb/saddleW."""
from sonda_v17 import build17, KR, KL
from sonda_v19 import SIMS, BASES, params, fan_scale
from sonda_v15 import MW, tree
import numpy as np

CTRL = {'AY': 'AV', 'AZ': 'AW', 'BA': 'AX'}

def params20(base):
    p = fan_scale(params(CTRL[base]), 1.75)
    p['roll'] += 0.15; p['tilt'] += 0.15; p['tilt_r'] += 0.15
    return p

def mw(fshort=1.0, fvol=1.0):
    w = dict(MW); w['protoN_fingershort'] = fshort
    w['protoM_fingervol'] = fvol
    return w

def measure20(simx, d, w):
    posed, _ = simx.posed(d, w)
    tris = simx.idx.reshape(-1, 3)
    edges = np.unique(np.sort(np.vstack(
        [tris[:, [0, 1]], tris[:, [1, 2]], tris[:, [2, 0]]]), axis=1), axis=0)
    rl = np.linalg.norm(simx.rest[edges[:, 0]] - simx.rest[edges[:, 1]], axis=1)
    glob = simx.c.global_mats(d)
    sm = np.stack([glob[j] @ simx.c.ibm[k] for k, j in enumerate(simx.c.joints)])
    ph = np.concatenate([simx.rest, np.ones((len(simx.rest), 1))], axis=1)
    body = np.einsum('nk,nkij,nj->ni', simx.weights, sm[simx.joints], ph)[:, :3]
    dx = np.array([simx.c.joint_names[j] for j in simx.dom])
    arm = np.array([n.startswith(('DEF-upper_arm', 'DEF-forearm', 'DEF-hand',
                    'DEF-f_', 'DEF-thumb', 'DEF-palm')) for n in dx])
    ae = arm[edges[:, 0]] | arm[edges[:, 1]]
    ratio = np.linalg.norm(body[edges[:, 0]] - body[edges[:, 1]], axis=1) / np.maximum(rl, 1e-9)
    ratio_m = np.linalg.norm(posed[edges[:, 0]] - posed[edges[:, 1]], axis=1) / np.maximum(rl, 1e-9)
    f = posed[simx.fing_mask]; dist, _ = tree.query(f)
    per = {}
    for side in 'LR':
        for fn in ['f_index', 'f_middle', 'f_ring', 'f_pinky', 'thumb']:
            m = np.array([n.startswith(f'DEF-{fn}') and n.endswith('.' + side) for n in dx])
            dd, _ = tree.query(posed[m])
            per[f'{side}.{fn}'] = int(((dd > 0.0008) & (dd < 0.009)).sum())
    dorso = {}; allpts = []; agr = {}
    for side in 'LR':
        m = np.array([n.endswith('.' + side) and
                      n.startswith(('DEF-hand', 'DEF-palm', 'DEF-f_')) for n in dx])
        pts = posed[m]; allpts.append(pts); c = pts.mean(0)
        _u, _s, vt = np.linalg.svd(pts - c, full_matrices=False)
        dorso[side] = dict(absz=round(float(abs(vt[2][2])), 3),
            bbox=[round(float((pts[:, 0].max() - pts[:, 0].min()) * 1000), 1),
                  round(float((pts[:, 1].max() - pts[:, 1].min()) * 1000), 1)],
            cen=np.round(c, 3).tolist())
        tips, dirs = [], []
        for fn in ('f_index', 'f_middle', 'f_ring', 'f_pinky'):
            a = simx.joint_pos(d, f'DEF-{fn}.01.{side}')
            b = simx.joint_pos(d, f'DEF-{fn}.03.{side}')
            tips.append(b); dirs.append((b - a) / np.linalg.norm(b - a))
        tips = np.array(tips); dirs = np.array(dirs)
        angs = [np.degrees(np.arccos(np.clip(dirs[i] @ dirs[j], -1, 1)))
                for i in range(4) for j in range(i + 1, 4)]
        agr[side] = dict(tip_spread_mm=round(float(np.linalg.norm(
                tips.max(0) - tips.min(0)) * 1000), 1),
            fan_max_deg=round(float(max(angs)), 1))
    ap = np.vstack(allpts)
    uniao = [round(float((ap[:, 0].max() - ap[:, 0].min()) * 1000), 1),
             round(float((ap[:, 1].max() - ap[:, 1].min()) * 1000), 1)]
    m = np.array([n.startswith(('DEF-hand', 'DEF-palm')) for n in dx])
    pd, _ = tree.query(posed[m])
    palma = [round(float(pd.min() * 1000), 2), int((pd < 0.002).sum()),
             int((pd < 0.005).sum())]
    return dict(contato=int(((dist > 0.0008) & (dist < 0.009)).sum()),
        dentro=int((dist <= 0.0008).sum()),
        arm=round(float(ratio[ae].max()), 3),
        arm_morph=round(float(ratio_m[ae].max()), 3),
        glob=round(float(ratio.max()), 3), per=per, dorso=dorso,
        uniao=uniao, agr=agr, palma_peca=palma)

def show(label, base, fshort=1.0, fvol=1.0, kl=KL, kr=KR):
    simx = SIMS[BASES[CTRL[base]][0]]
    d = build17(params20(base), kl=kl, kr=kr, back_r=0.45)
    r = measure20(simx, d, mw(fshort, fvol))
    R = [r['per'][f'R.{fn}'] for fn in ('f_index', 'f_middle', 'f_ring', 'f_pinky', 'thumb')]
    L = [r['per'][f'L.{fn}'] for fn in ('f_index', 'f_middle', 'f_ring', 'f_pinky', 'thumb')]
    print(label, '| cont', r['contato'], 'dentro', r['dentro'], 'arm', r['arm'],
          'armMorph', r['arm_morph'], 'R', R, 'L', L,
          'abszL/R', r['dorso']['L']['absz'], r['dorso']['R']['absz'],
          'bboxL', r['dorso']['L']['bbox'], 'bboxR', r['dorso']['R']['bbox'],
          'uniao', r['uniao'], 'cenL', r['dorso']['L']['cen'],
          'cenR', r['dorso']['R']['cen'],
          'tipSpreadL/R', r['agr']['L']['tip_spread_mm'], r['agr']['R']['tip_spread_mm'],
          'palmaXpeca', r['palma_peca'], flush=True)
    return r, d

if __name__ == '__main__':
    for b in ('AY', 'AZ', 'BA'):
        show(f'{b} controle v19', b)
    for b in ('AY', 'AZ', 'BA'):
        for s in (1.25, 1.5, 1.75, 2.0):
            show(f'{b}+fshort{s}', b, fshort=s)
        for s in (1.25, 1.5, 2.0):
            show(f'{b}+fvol{s}', b, fvol=s)
    for b in ('AY', 'AZ', 'BA'):
        show(f'{b}+sepY L+0,01 R-0,01', b,
             kl=(KL[0], KL[1] + 0.01, KL[2]), kr=(KR[0], KR[1] - 0.01, KR[2]))
        show(f'{b}+sepY L+0,02 R-0,02', b,
             kl=(KL[0], KL[1] + 0.02, KL[2]), kr=(KR[0], KR[1] - 0.02, KR[2]))
        show(f'{b}+juntaY L-0,01 R+0,01', b,
             kl=(KL[0], KL[1] - 0.01, KL[2]), kr=(KR[0], KR[1] + 0.01, KR[2]))
        show(f'{b}+zCam L/R+0,01', b,
             kl=(KL[0], KL[1], KL[2] + 0.01), kr=(KR[0], KR[1], KR[2] + 0.01))
        show(f'{b}+zCam L+0,015', b, kl=(KL[0], KL[1], KL[2] + 0.015))
        show(f'{b}+xFora L+0,01 R-0,01', b,
             kl=(KL[0] + 0.01, KL[1], KL[2]), kr=(KR[0] - 0.01, KR[1], KR[2]))
        show(f'{b}+xDentro L-0,01 R+0,01', b,
             kl=(KL[0] - 0.01, KL[1], KL[2]), kr=(KR[0] + 0.01, KR[1], KR[2]))
