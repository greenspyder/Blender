"""Sonda v20 rodada 2: rodada 1 provou delta morph zerado nos
GLBs massa (fshort/fvol sem efeito) e juntaY (L-0,01/R+0,01)
sobe contato/encolhe uniao; sepY/zCam/xDentro derrubam contato,
xFora alarga uniao+cobra max_local/dentro. Agora GLBs dedos com
delta autorado (build_dedos_glb.py): fshort/fvol 0/0,5/1/1,5 um
por vez + combos com juntaY sobre AY/AZ/BA."""
from sonda_v17 import build17, KR, KL
from sonda_v20 import params20, mw, measure20, CTRL
from sonda_v19 import BASES
from harness import Sim as SimH

SIMS_D = {'prop_massa': SimH('proj/cage_fundido_prop_massa_dedos.glb'),
          'comb_massa': SimH('proj/cage_fundido_comb_massa_dedos.glb')}

def show(label, base, fshort=0.0, fvol=0.0, junta=0.0):
    simx = SIMS_D[BASES[CTRL[base]][0]]
    kl = (KL[0], KL[1] - junta, KL[2]); kr = (KR[0], KR[1] + junta, KR[2])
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
        show(f'{b} dedos fshort0 fvol0 (=controle)', b)
        for s in (0.5, 1.0, 1.5):
            show(f'{b}+fshort{s}', b, fshort=s)
        for s in (0.5, 1.0, 1.5):
            show(f'{b}+fvol{s}', b, fvol=s)
        show(f'{b}+fshort1+fvol1', b, fshort=1.0, fvol=1.0)
        show(f'{b}+fshort1+fvol0,5', b, fshort=1.0, fvol=0.5)
        show(f'{b}+fshort0,5+fvol1', b, fshort=0.5, fvol=1.0)
        show(f'{b}+juntaY0,01', b, junta=0.01)
        show(f'{b}+fshort1+fvol1+juntaY0,01', b, fshort=1.0, fvol=1.0, junta=0.01)
        show(f'{b}+fshort1+fvol0,5+juntaY0,01', b, fshort=1.0, fvol=0.5, junta=0.01)
        show(f'{b}+fshort1,5+fvol1+juntaY0,01', b, fshort=1.5, fvol=1.0, junta=0.01)
        show(f'{b}+fshort1+fvol1+juntaY0,015', b, fshort=1.0, fvol=1.0, junta=0.015)
