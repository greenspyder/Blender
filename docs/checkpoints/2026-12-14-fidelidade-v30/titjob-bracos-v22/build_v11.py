"""v11: forma mao/dorso plano + max_local na interface maos17, sem
presumir Q31/OH/OJ/A/B/D. Base v10 DONE (RELATORIO 0873f44d...,
folha principal 3e828006..., checkpoint ca6feebd... = DONE,
manifesto 144/144): A t0,5 antebracoR 60,6 eixo34,6 clip0 contato61
leg4,601 dorso(sil)4,92 max_local7,424 palma10/42; D cotoveloR baixa
48,4/28,8 clip0 contato61 leg4,541 punho disp0 cotoveloR-19mm custo
punho85,1->94,3 gap41,2->33; E OJ 61,1/34,9 leg4,607; B/C falhas
rotuladas nao repetidas. Mao feixe de dedos/dorso plano nao le,
max_local 7,424 > v8 6,904 (pior aresta forearm.001/palm.02.L,
interface punho L, dobra punho L 104,9 graus).
Coordenacao maos17: frente VIVA sem DONE/RELATORIO/folha na coleta
(sheets/out vazios) - interface declarada, NENHUM decurl empilhado,
curls/fan/thumb INTOCADOS nesta frente; so orientacao da mao
(medial/roll/back) e pronacao do antebraco (twist), que sao desta
frente. Mao dela propria ligada ao braco (IK dois ossos), nunca
flutuante/procedural; maos dele POV grip intactas. H16/base
intactos: mesma cage_O20_taper/breast b2, disp. peito 0.
Controles preservados rotulados: A/D/E = cand10 (dicts identicos
aos da v10, hash conferido no finalize). Variantes UM EIXO cada
sobre A (t0,5 OH), sem escolher nenhuma:
 F twist_l -100->-130: pronacao compensada mais forte na interface
   punho L (sonda v10: -115->7,286, -125->7,213, -140->7,137 vs
   7,424; mao contra-girada, contato/clip/dorso preservados por
   construcao, conferir; custo possivel: pele do antebraco L gira
   mais, p99 sobe)
 G medial 0,658->0,46 / medial_r 0,620->0,43: dedos mais verticais
   tipo V30 (eixo sil R 64,3 graus e o pior), no fixo, punho move;
   dobra do punho/cotovelo, contato/clip/palma medidos
 H roll 0,240->0,42 (roll_r 0,369->0,549): dorso plano gira em
   torno do eixo dos dedos p/ camera, palma R dentro 42 atacar;
   hipotese de direcao declarada, falha vai rotulada
 I back -0,079->+0,06: dedos apontam levemente p/ tras (hoje p/
   frente), palma empilha na haste, dorso plano p/ camera
 J = eixo F sobre D (twist_l -130 + polo R t1,0): portabilidade do
   ganho de max_local p/ a candidata D, sem presumir D
Sem roupa verdade body_010 oculto excecao rotulada + hide normativo
dress_001*+panties_001*; V30 f080/f083 equivalencia PARCIAL."""
from build_v10 import *
from build_v10 import _build
from build_v9 import _lerp
import json

def _base_params():
    p = dict(PARAMS_V8); p['twist_l'] = PARAMS_V8['twist_l'] - 60.0 * 0.5
    return p

def cand11(variant):
    """Retorna (dict, params, pole_l, pole_r, descricao)."""
    if variant in 'ADE':
        d, p, pl, pr, desc = cand10(variant)
        return d, p, pl, pr, 'controle v10 ' + desc
    kl = (ANCHOR['xl'], ANCHOR['yl'], ANCHOR['zl'])
    kr = (ANCHOR['xr'], ANCHOR['yr'], ANCHOR['zr'])
    p = _base_params()
    pl = _lerp(POLE_L_V8, POLE_LOW_L, 0.5)
    pr = _lerp(POLE_R_OH, POLE_LOW_R, 0.5)
    if variant == 'F':
        p['twist_l'] = -130.0
        desc = 'A + twist_l -130 (pronacao interface punho L)'
    elif variant == 'G':
        p['medial'] = 0.46; p['medial_r'] = 0.43
        desc = 'A + medial menor (dedos mais verticais)'
    elif variant == 'H':
        p['roll'] = 0.42
        desc = 'A + roll maior (dorso plano gira p/ camera)'
    elif variant == 'I':
        p['back'] = 0.06
        desc = 'A + back positivo (dedos p/ tras, palma empilha)'
    elif variant == 'J':
        p['twist_l'] = -130.0
        pr = _lerp(POLE_R_OH, POLE_LOW_R, 1.0)
        desc = 'D + twist_l -130 (eixo F sobre D)'
    else:
        raise ValueError(variant)
    return _build(kl, kr, pl, pr, p), p, pl, pr, desc

VARIANTS11 = 'ADEF GHIJ'.replace(' ', '')
