"""v10: folha de OPCOES rotuladas p/ Lucas, sem presumir Q31/OH/OJ/
alta-baixa. Base v9 DONE (folha f3d82cb9..., RELATORIO 528d014d...,
checkpoint 7361f890..., manifesto 122 = 120 OK + 2 auto): t=0,5
vencedora (eixo medio 62,1->34,6, cotovelo L99/R30,3mm, gap
19,7/41,2, legibilidade 4,601, clip0, contato61, max_local
6,904->7,424 gate7,8, dorso 5,17->4,92); mao feixe de dedos/dorso
plano nao le, antebraco R 60,6 diagonal, palma 10/42 nao fecha.
Um eixo novo: verticalizar o antebraco R pelas duas pontas, opcoes
lado a lado p/ julgamento (nenhuma escolhida aqui):
 A = v9 t=0,5 vencedora (referencia, dict identico ao OHv9)
 B = t=0,75 (dose maior, ja medida na v9: eixo 26,9, leg. 4,354)
 C = t=0,5 + mao R ALTA: no R +35mm (metade da assimetria
     alta/baixa de 70mm entre os nos L/R) - antebraco R sobe mais
     vertical; contato/clip medidos, nao presumidos
 D = t=0,5 + cotovelo R BAIXA: polo R na dose t=1,0 (L fica 0,5)
     - cotovelo R desce, antebraco R verticaliza pela outra ponta
 E = OJv9 t=0,5 (distincao OH/OJ herdada, dict identico ao OJv9)
Naturalidade da dobra = angulo do cotovelo (angle_L/R) + dobra do
punho (wrist_bend) reportados por opcao. Coordenacao maos-v17:
interface viva sem RELATORIO/folha na coleta - NENHUM decurl
empilhado neste dict; mao dela propria ligada ao braco (IK dois
ossos), nunca flutuante/procedural; maos dele POV grip intactas.
H16/base intactos: mesma cage_O20_taper/breast b2, disp. peito 0.
Sem roupa verdade body_010 oculto excecao rotulada + hide normativo
dress_001*+panties_001*; V30 f080/f083 equivalencia PARCIAL."""
from build_v9 import *
from build_v9 import _lerp
import json

POLE_LOW_R_OJ = (-0.40, -1.0, -0.05)

def _build(kl, kr, pole_l, pole_r, p):
    curls = {f: min(0.6, v * p['curls']) for f, v in MID_CURLS.items()}
    return build_v5(kl, kr, pole_l, pole_r,
        medial=(p['medial'], p.get('medial_r', p['medial'])),
        back=(p['back'], p['back']),
        tilt=(p['tilt'], p.get('tilt_r', p['tilt'])), curls=curls,
        thumbf=(p['thumb_l'], p['thumb_r']),
        fan={'f_index': (p['fan_index_l'], p['fan_index_r']),
             'f_middle': p.get('fan_middle', 0),
             'f_ring': p['fan_ring'], 'f_pinky': p['fan_pinky']},
        roll=(p['roll'], p['roll'] + p.get('roll_off', 0.05)),
        twist=(p['twist_l'], p['twist_r']))

def cand10(variant):
    """Retorna (dict, params, pole_l, pole_r, descricao)."""
    kl = (ANCHOR['xl'], ANCHOR['yl'], ANCHOR['zl'])
    kr = (ANCHOR['xr'], ANCHOR['yr'], ANCHOR['zr'])
    if variant == 'B':
        d, p, pl, pr = cand9(0.75)
        return d, p, pl, pr, 't=0,75 dose maior cotovelo baixo'
    # A/C/D/E partem de t=0,5 (twist_l compensado -100)
    p = dict(PARAMS_V8); p['twist_l'] = PARAMS_V8['twist_l'] - 60.0 * 0.5
    pl = _lerp(POLE_L_V8, POLE_LOW_L, 0.5)
    pr = _lerp(POLE_R_OH, POLE_LOW_R, 0.5)
    if variant == 'A':
        return _build(kl, kr, pl, pr, p), p, pl, pr, 'v9 t=0,5 vencedora'
    if variant == 'C':
        kr = (kr[0], kr[1] + 0.035, kr[2])
        return _build(kl, kr, pl, pr, p), p, pl, pr, \
            't=0,5 + mao R alta (no R +35mm)'
    if variant == 'D':
        pr = _lerp(POLE_R_OH, POLE_LOW_R, 1.0)
        return _build(kl, kr, pl, pr, p), p, pl, pr, \
            't=0,5 + cotovelo R baixa (polo R t=1,0)'
    if variant == 'E':
        pr = _lerp(POLE_R_OJ, POLE_LOW_R_OJ, 0.5)
        return _build(kl, kr, pl, pr, p), p, pl, pr, 'OJv9 t=0,5 herdado'
    raise ValueError(variant)
