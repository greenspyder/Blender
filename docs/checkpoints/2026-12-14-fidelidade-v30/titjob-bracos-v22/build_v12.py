"""v12: re-medir F/J + dose twist_l -140 nas bases declaradas, sem
presumir Q31/OH/OJ/A/B/D nem F/J. Base v11 DONE (RELATORIO
65799259..., folha principal e80c0009..., manifesto 257096a1...
181/181, checkpoint 617cd718...=DONE): A t0,5/D cotoveloR baixa/E OJ
controles; F twist_l=-130 e J F-sobre-D ganham max_local 7,424->7,183
e dorso sil 4,92->5,46 sem custo visual visivel, clip0 contato61
cover490 palma10/42; G/H falhas, I tradeoff; sonda twist -140->7,137.
Interface maos: v17 RELATORIO sem DONE, GLB semloop mangaB
1c467c93... (pesos novos, body.011 12010v so 5 morphs corr_* — SEM
proto*/H16 b2, logo nao renderiza titjob comparavel; re-medida
numerica LBS apenas); maos18 viva sem GLB proprio na coleta —
coordenacao por hash, sem empilhar GLB/decurl, curls/fan/thumb
intocados. Mao dela propria ligada ao braco (IK dois ossos), nunca
flutuante/procedural; grip dele contato e 0.2 (limite declarado).
H16/base intactos nos renders: mesma cage_O20_taper/breast b2.
Variantes UM EIXO cada, nenhuma escolhida:
 A/D/E controles v11 (dicts identicos, hash conferido)
 F A+twist_l-130 | J D+twist_l-130 (re-medidas)
 K A+twist_l-140 | L D+twist_l-140 (dose; sonda v11 7,137)
 M A+back 0,0 (meio-termo do I v11 back+0,06: palma x dedos/cover;
   mao MOVE, disp declarado — tradeoff, nao ganho de graca)
Sem roupa verdade body_010 oculto excecao rotulada + hide normativo
dress_001*+panties_001*; V30 f080/f083 equivalencia PARCIAL."""
from build_v11 import *
from build_v11 import _base_params
from build_v10 import _build
from build_v9 import _lerp
import json

def cand12(variant):
    if variant in 'ADE':
        d, p, pl, pr, desc = cand11(variant)
        return d, p, pl, pr, 'controle v11 ' + desc
    if variant in 'FJ':
        d, p, pl, pr, desc = cand11(variant)
        return d, p, pl, pr, 're-medida v11 ' + desc
    kl = (ANCHOR['xl'], ANCHOR['yl'], ANCHOR['zl'])
    kr = (ANCHOR['xr'], ANCHOR['yr'], ANCHOR['zr'])
    p = _base_params()
    pl = _lerp(POLE_L_V8, POLE_LOW_L, 0.5)
    pr = _lerp(POLE_R_OH, POLE_LOW_R, 0.5)
    if variant == 'K':
        p['twist_l'] = -140.0
        desc = 'A + twist_l -140 (dose alem do F)'
    elif variant == 'L':
        p['twist_l'] = -140.0
        pr = _lerp(POLE_R_OH, POLE_LOW_R, 1.0)
        desc = 'D + twist_l -140 (dose sobre D)'
    elif variant == 'M':
        p['back'] = 0.0
        desc = 'A + back 0,0 (meio-termo I: palma x contato)'
    else:
        raise ValueError(variant)
    return _build(kl, kr, pl, pr, p), p, pl, pr, desc

VARIANTS12 = 'ADEFJKLM'
