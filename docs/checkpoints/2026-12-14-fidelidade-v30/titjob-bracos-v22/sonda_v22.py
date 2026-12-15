"""Sonda v22 offline: orientacao/rotacao da mao dorso p/ camera
sobre BE/BF/BG v21 (palma1+juntaY0,02+zR-0,005, contato
200/182/188, max_local 2,937/2,940/2,935, uniao y 213/207/202;
frontal indistinguivel, close maos mais juntas palma larga mas
feixe dedos longos/finos, dorso plano V30 nao le). NAO mais
largura palma (palma=1 fixo). Um sub-eixo por vez sobre a base
AY (BE): roll/roll_off (giro em torno eixo dedos), tilt,
medial/medial_r (direcao dedos diagonal), back (dedos p/ tras/
frente), twist pronacao antebraco compensada punho. Mede
contato/dentro/max_local sem+com morph, palma-so e dorso
absz/bbox, uniao, cen, tipSpread/fanMax, palma x peca +
angulo direcao dedos vs vertical e area bbox dorso projetada.
Controles AY/AZ/BA BB/BC/BD BE/BF/BG no finalize (hash).
Interface maos22 sem DONE+hash+folha na coleta = maos21
rotulada, sem empilhar formaA/B. Sem presumir Q31/comb/saddleW.
"""
from sonda_v17 import build17, KR, KL
from sonda_v19 import BASES
from sonda_v20 import params20, CTRL
from sonda_v21 import SIMS_P, mw21, measure21
import numpy as np

DOSE21 = dict(palma=1.0, junta=0.02, dzr=-0.005)

def build22(base, mod=None):
    p = params20(base)
    if mod:
        for k, v in mod.items():
            if k.endswith('_delta'):
                p[k[:-6]] = p[k[:-6]] + v
            else:
                p[k] = v
    back_r = p.pop('back_r', 0.45)
    kl = (KL[0], KL[1] - DOSE21['junta'], KL[2])
    kr = (KR[0], KR[1] + DOSE21['junta'], KR[2] + DOSE21['dzr'])
    return build17(p, kl=kl, kr=kr, back_r=back_r), p

def extra22(simx, d):
    out = {}
    for side in 'LR':
        dirs, tips, kns = [], [], []
        for fn in ('f_index', 'f_middle', 'f_ring', 'f_pinky'):
            a = simx.joint_pos(d, f'DEF-{fn}.01.{side}')
            b = simx.joint_pos(d, f'DEF-{fn}.03.{side}')
            kns.append(a); tips.append(b)
            dirs.append((b - a) / np.linalg.norm(b - a))
        dirs = np.array(dirs); tips = np.array(tips); kns = np.array(kns)
        md = dirs.mean(0); md /= np.linalg.norm(md)
        out[side] = dict(
            dir_deg_vert=round(float(np.degrees(np.arccos(
                np.clip(-md[1], -1, 1)))), 1),
            dir_xyz=np.round(md, 3).tolist(),
            knuckle_x_mm=round(float((kns[:, 0].max() - kns[:, 0].min()) * 1000), 1),
            tip_x_mm=round(float((tips[:, 0].max() - tips[:, 0].min()) * 1000), 1))
    return out

def show22(label, base='AY', mod=None):
    simx = SIMS_P[BASES[CTRL[base]][0]]
    d, _p = build22(base, mod)
    r = measure21(simx, d, mw21(DOSE21['palma']))
    e = extra22(simx, d)
    area = {s: round(r['dorso'][s]['bbox'][0] * r['dorso'][s]['bbox'][1] / 1000, 1)
            for s in 'LR'}
    print(label, '| cont', r['contato'], 'dentro', r['dentro'],
          'arm', r['arm'], 'armMorph', r['arm_morph'],
          'palmaBboxL', r['palma_so']['L']['bbox'], 'R', r['palma_so']['R']['bbox'],
          'palmaAbszL/R', r['palma_so']['L']['absz'], r['palma_so']['R']['absz'],
          'dorsoAbszL/R', r['dorso']['L']['absz'], r['dorso']['R']['absz'],
          'dorsoBboxL', r['dorso']['L']['bbox'], 'R', r['dorso']['R']['bbox'],
          'areaL/R', area['L'], area['R'], 'uniao', r['uniao'],
          'cenL', r['dorso']['L']['cen'], 'cenR', r['dorso']['R']['cen'],
          'dirDegL/R', e['L']['dir_deg_vert'], e['R']['dir_deg_vert'],
          'dirL', e['L']['dir_xyz'], 'dirR', e['R']['dir_xyz'],
          'knX L/R', e['L']['knuckle_x_mm'], e['R']['knuckle_x_mm'],
          'tipSpreadL/R', r['agr']['L']['tip_spread_mm'],
          r['agr']['R']['tip_spread_mm'],
          'fanMaxL/R', r['agr']['L']['fan_max_deg'], r['agr']['R']['fan_max_deg'],
          'palmaXpeca', r['palma_peca'], flush=True)
    return r, e, d

if __name__ == '__main__':
    show22('BE controle v21 (AY palma1 junta0,02 zR-0,005)')
    for dv in (0.15, 0.30, -0.15, -0.30):
        show22(f'BE+roll{dv:+}', mod={'roll_delta': dv})
    for dv in (0.15, -0.15):
        show22(f'BE+roll_off{dv:+} (so R)', mod={'roll_off_delta': dv})
    for dv in (0.15, 0.30, -0.15):
        show22(f'BE+tilt{dv:+} L+R', mod={'tilt_delta': dv, 'tilt_r_delta': dv})
    for dv in (-0.15, -0.30, 0.15):
        show22(f'BE+medial{dv:+} L+R', mod={'medial_delta': dv, 'medial_r_delta': dv})
    for bv in (0.10, 0.30, 0.45):
        show22(f'BE+backL{bv} (AY -0,079)', mod={'back': bv})
    for tv in (-130.0, -70.0):
        show22(f'BE+twist_l{tv}', mod={'twist_l': tv})
    for tv in (0.0, 60.0):
        show22(f'BE+twist_r{tv}', mod={'twist_r': tv})
