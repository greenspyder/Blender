"""Sonda v19 offline: orientacao dorso + agrupamento dedos sobre
AV/AW/AX (massa kw1,25 v18), controles AP/AQ/AR como referencia.
NAO inflacao. Um sub-eixo por vez: fan (adducao/escala), roll, tilt,
medial, curls, thumb. Mede contato/dentro/max_local/absz/uniao
(measure v17) + palma x peca + dispersao pontas/angulo fan (juntas)
+ bbox palma-so (dorso sem dedos) p/ agrupamento nao ser so numero
de contato. maos20 sem DONE/RELATORIO na coleta = maos19 prop
(AP/AV) e maos18 comb (AQ/AR/AW/AX) rotuladas, sem empilhar."""
from sonda_v17 import build17, measure, p0, KR, KL
from sonda_v15 import MW, tree
from harness import Sim as SimH
import numpy as np

SIMS = {'prop_massa': SimH('proj/cage_fundido_prop_massa.glb'),
        'comb_massa': SimH('proj/cage_fundido_comb_massa.glb')}  # v21 quota: sem prop/comb crus
# base -> (sim, back_L) ; back_r=0,45 sempre (AJ)
BASES = {'AP': ('prop', None), 'AQ': ('comb', 0.30), 'AR': ('comb', 0.45),
         'AV': ('prop_massa', None), 'AW': ('comb_massa', 0.30),
         'AX': ('comb_massa', 0.45)}

def params(base, mod=None):
    p = dict(p0); p.update({'curls': 2.0})
    _sim, back = BASES[base]
    if back is not None: p['back'] = back
    if mod: p.update(mod)
    return p

def fan_scale(p, s):
    q = dict(p)
    for k in ('fan_index_l', 'fan_index_r', 'fan_middle', 'fan_ring', 'fan_pinky'):
        q[k] = p[k] * s
    return q

def extra(simx, d):
    posed, _ = simx.posed(d, MW)
    dx = np.array([simx.c.joint_names[j] for j in simx.dom])
    out = {}
    for side in 'LR':
        tips, dirs = [], []
        for fn in ('f_index', 'f_middle', 'f_ring', 'f_pinky'):
            a = simx.joint_pos(d, f'DEF-{fn}.01.{side}')
            b = simx.joint_pos(d, f'DEF-{fn}.03.{side}')
            tips.append(b); dirs.append((b - a) / np.linalg.norm(b - a))
        tips = np.array(tips); dirs = np.array(dirs)
        angs = [np.degrees(np.arccos(np.clip(dirs[i] @ dirs[j], -1, 1)))
                for i in range(4) for j in range(i + 1, 4)]
        m = np.array([n.endswith('.' + side) and
                      n.startswith(('DEF-hand', 'DEF-palm')) for n in dx])
        pts = posed[m]; c = pts.mean(0)
        _u, _s, vt = np.linalg.svd(pts - c, full_matrices=False)
        out[side] = dict(
            tip_spread_mm=round(float(np.linalg.norm(
                tips.max(0) - tips.min(0)) * 1000), 1),
            tip_x_mm=round(float((tips[:, 0].max() - tips[:, 0].min()) * 1000), 1),
            fan_max_deg=round(float(max(angs)), 1),
            palma_absz=round(float(abs(vt[2][2])), 3),
            palma_bbox=[round(float((pts[:, 0].max() - pts[:, 0].min()) * 1000), 1),
                        round(float((pts[:, 1].max() - pts[:, 1].min()) * 1000), 1)])
    m = np.array([n.startswith(('DEF-hand', 'DEF-palm')) for n in dx])
    dist, _ = tree.query(posed[m])
    out['palma_peca'] = [round(float(dist.min() * 1000), 2),
                         int((dist < 0.002).sum()), int((dist < 0.005).sum())]
    return out

def show(label, base, p):
    simx = SIMS[BASES[base][0]]
    d = build17(p, kl=KL, kr=KR, back_r=0.45)
    r = measure(simx, d); e = extra(simx, d)
    R = [r['per'][f'R.{fn}'] for fn in ('f_index', 'f_middle', 'f_ring', 'f_pinky', 'thumb')]
    L = [r['per'][f'L.{fn}'] for fn in ('f_index', 'f_middle', 'f_ring', 'f_pinky', 'thumb')]
    print(label, '| cont', r['contato'], 'dentro', r['dentro'], 'arm', r['arm'],
          'glob', r['glob'], 'R', R, 'L', L,
          'abszL/R', r['dorso']['L']['absz'], r['dorso']['R']['absz'],
          'palmaAbszL/R', e['L']['palma_absz'], e['R']['palma_absz'],
          'palmaBboxL', e['L']['palma_bbox'], 'R', e['R']['palma_bbox'],
          'uniao', r['uniao'],
          'tipSpreadL/R', e['L']['tip_spread_mm'], e['R']['tip_spread_mm'],
          'fanMaxL/R', e['L']['fan_max_deg'], e['R']['fan_max_deg'],
          'palmaXpeca', e['palma_peca'], flush=True)
    return r, e, d

if __name__ == '__main__':
    for b in ('AP', 'AQ', 'AR', 'AV', 'AW', 'AX'):
        show(f'{b} controle', b, params(b))
    for b in ('AV', 'AW', 'AX'):
        p = params(b)
        for s in (0.75, 0.5, 0.25, 0.0):
            show(f'{b}+fan{s}', b, fan_scale(p, s))
        for dr in (0.15, 0.30, -0.15):
            q = dict(p); q['roll'] = p['roll'] + dr
            show(f'{b}+roll{dr:+}', b, q)
        for dt in (0.15, -0.15):
            q = dict(p); q['tilt'] = p['tilt'] + dt; q['tilt_r'] = p['tilt_r'] + dt
            show(f'{b}+tilt{dt:+}', b, q)
        for dm in (0.15, -0.15):
            q = dict(p); q['medial'] = p['medial'] + dm
            q['medial_r'] = p['medial_r'] + dm
            show(f'{b}+medial{dm:+}', b, q)
        for c in (2.3, 2.6, 1.85):
            q = dict(p); q['curls'] = c
            show(f'{b}+curls{c}', b, q)
