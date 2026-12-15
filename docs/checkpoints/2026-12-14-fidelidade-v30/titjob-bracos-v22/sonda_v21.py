"""Sonda v21 offline: palma/dorso fonte (delta autorado
protoP_palmadorso, build_palma_glb.py, sobre GLBs dedos v20) +
posicao empilhada (ancoras KL/KR alem da juntaY0,01 da v20)
sobre BB/BC/BD (contato180/149/158, dorso nao le). Um sub-eixo
por vez: palma 0/0,5/1/1,5; juntaY total 0,015/0,02; zL camera;
xAlign; combos. Mede contato/dentro/max_local sem morph
(comparavel v20) e com morph, palma-so bbox/absz (dorso sem
dedos), uniao, cen, palma x peca. Controles AY/AZ/BA BB/BC/BD
no finalize. maos21rec sem DONE na coleta = maos20 rotulada,
sem empilhar GLB retopo. Sem presumir Q31.
measure21 = measure20 (sonda_v20) com cache de arestas/mascaras
por sim (load alto, quota CPU; numeros identicos, conferido na
linha BB controle 180/2/2,938 vs rodada lenta parcial)."""
from sonda_v17 import build17, KR, KL
from sonda_v19 import BASES
from sonda_v20 import params20, mw, CTRL
from sonda_v15 import tree
from harness import Sim as SimH
import numpy as np

SIMS_P = {'prop_massa': SimH('proj/cage_fundido_prop_massa_dedos_palma.glb'),
          'comb_massa': SimH('proj/cage_fundido_comb_massa_dedos_palma.glb')}
_CACHE = {}

def _cache(simx):
    k = id(simx)
    if k not in _CACHE:
        tris = simx.idx.reshape(-1, 3)
        edges = np.unique(np.sort(np.vstack(
            [tris[:, [0, 1]], tris[:, [1, 2]], tris[:, [2, 0]]]), axis=1), axis=0)
        rl = np.linalg.norm(simx.rest[edges[:, 0]] - simx.rest[edges[:, 1]], axis=1)
        dx = np.array([simx.c.joint_names[j] for j in simx.dom])
        arm = np.array([n.startswith(('DEF-upper_arm', 'DEF-forearm', 'DEF-hand',
                        'DEF-f_', 'DEF-thumb', 'DEF-palm')) for n in dx])
        per_m = {}
        for side in 'LR':
            for fn in ['f_index', 'f_middle', 'f_ring', 'f_pinky', 'thumb']:
                per_m[f'{side}.{fn}'] = np.array(
                    [n.startswith(f'DEF-{fn}') and n.endswith('.' + side) for n in dx])
        dorso_m = {side: np.array([n.endswith('.' + side) and
                   n.startswith(('DEF-hand', 'DEF-palm', 'DEF-f_')) for n in dx])
                   for side in 'LR'}
        palma_m = {side: np.array([n.endswith('.' + side) and
                   n.startswith(('DEF-hand', 'DEF-palm')) for n in dx])
                   for side in 'LR'}
        palma_all = np.array([n.startswith(('DEF-hand', 'DEF-palm')) for n in dx])
        _CACHE[k] = dict(edges=edges, rl=rl, ae=arm[edges[:, 0]] | arm[edges[:, 1]],
                         per_m=per_m, dorso_m=dorso_m, palma_m=palma_m,
                         palma_all=palma_all)
    return _CACHE[k]

def mw21(palma=0.0):
    w = mw(1.0, 0.5)  # dose dedos v20 BB/BC/BD
    w['protoP_palmadorso'] = palma
    return w

def measure21(simx, d, w):
    c = _cache(simx); edges, rl = c['edges'], c['rl']
    posed, _ = simx.posed(d, w)
    glob = simx.c.global_mats(d)
    sm = np.stack([glob[j] @ simx.c.ibm[k] for k, j in enumerate(simx.c.joints)])
    ph = np.concatenate([simx.rest, np.ones((len(simx.rest), 1))], axis=1)
    body = np.einsum('nk,nkij,nj->ni', simx.weights, sm[simx.joints], ph)[:, :3]
    ratio = np.linalg.norm(body[edges[:, 0]] - body[edges[:, 1]], axis=1) / np.maximum(rl, 1e-9)
    ratio_m = np.linalg.norm(posed[edges[:, 0]] - posed[edges[:, 1]], axis=1) / np.maximum(rl, 1e-9)
    f = posed[simx.fing_mask]; dist, _ = tree.query(f)
    per = {}
    for key, m in c['per_m'].items():
        dd, _ = tree.query(posed[m])
        per[key] = int(((dd > 0.0008) & (dd < 0.009)).sum())
    dorso = {}; palma = {}; allpts = []; agr = {}
    for side in 'LR':
        pts = posed[c['dorso_m'][side]]; allpts.append(pts); cen = pts.mean(0)
        _u, _s, vt = np.linalg.svd(pts - cen, full_matrices=False)
        dorso[side] = dict(absz=round(float(abs(vt[2][2])), 3),
            bbox=[round(float((pts[:, 0].max() - pts[:, 0].min()) * 1000), 1),
                  round(float((pts[:, 1].max() - pts[:, 1].min()) * 1000), 1)],
            cen=np.round(cen, 3).tolist())
        pp = posed[c['palma_m'][side]]; pc = pp.mean(0)
        _u, _s, vt = np.linalg.svd(pp - pc, full_matrices=False)
        palma[side] = dict(absz=round(float(abs(vt[2][2])), 3),
            bbox=[round(float((pp[:, 0].max() - pp[:, 0].min()) * 1000), 1),
                  round(float((pp[:, 1].max() - pp[:, 1].min()) * 1000), 1)])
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
    pd, _ = tree.query(posed[c['palma_all']])
    palma_peca = [round(float(pd.min() * 1000), 2), int((pd < 0.002).sum()),
                  int((pd < 0.005).sum())]
    return dict(contato=int(((dist > 0.0008) & (dist < 0.009)).sum()),
        dentro=int((dist <= 0.0008).sum()),
        arm=round(float(ratio[c['ae']].max()), 3),
        arm_morph=round(float(ratio_m[c['ae']].max()), 3),
        glob=round(float(ratio.max()), 3), per=per, dorso=dorso,
        palma_so=palma, uniao=uniao, agr=agr, palma_peca=palma_peca)

def palma_extra(simx, d, w):
    return measure21(simx, d, w)['palma_so']

def show(label, base, palma=0.0, junta=0.01, dzl=0.0, dxl=0.0, dzr=0.0):
    simx = SIMS_P[BASES[CTRL[base]][0]]
    kl = (KL[0] + dxl, KL[1] - junta, KL[2] + dzl)
    kr = (KR[0], KR[1] + junta, KR[2] + dzr)
    d = build17(params20(base), kl=kl, kr=kr, back_r=0.45)
    r = measure21(simx, d, mw21(palma)); e = r['palma_so']
    print(label, '| cont', r['contato'], 'dentro', r['dentro'], 'arm', r['arm'],
          'armMorph', r['arm_morph'],
          'palmaBboxL', e['L']['bbox'], 'R', e['R']['bbox'],
          'palmaAbszL/R', e['L']['absz'], e['R']['absz'],
          'uniao', r['uniao'], 'cenL', r['dorso']['L']['cen'],
          'cenR', r['dorso']['R']['cen'],
          'tipSpreadL/R', r['agr']['L']['tip_spread_mm'],
          r['agr']['R']['tip_spread_mm'], 'palmaXpeca', r['palma_peca'],
          flush=True)
    return r, e, d

if __name__ == '__main__':
    for b, bb in [('AY', 'BB'), ('AZ', 'BC'), ('BA', 'BD')]:
        show(f'{bb} controle v20 (palma0 junta0,01)', b)
        for s in (0.5, 1.0, 1.5):
            show(f'{bb}+palma{s}', b, palma=s)
        show(f'{bb}+junta0,015', b, junta=0.015)
        show(f'{bb}+junta0,02', b, junta=0.02)
        show(f'{bb}+zL+0,01 camera', b, dzl=0.01)
        show(f'{bb}+zR-0,01 tras', b, dzr=-0.01)
        show(f'{bb}+xAlignL-0,012', b, dxl=-0.012)
        show(f'{bb}+palma1+junta0,015', b, palma=1.0, junta=0.015)
        show(f'{bb}+palma1+junta0,015+zL0,01', b, palma=1.0, junta=0.015, dzl=0.01)
        show(f'{bb}+palma0,5+junta0,015', b, palma=0.5, junta=0.015)
        show(f'{bb}+palma1,5+junta0,015', b, palma=1.5, junta=0.015)
