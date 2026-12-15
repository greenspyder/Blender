"""v9: cotovelo baixo AUTORADO, uma direcao (sem varredura).
Base v8 DONE (RELATORIO 53ef11a0..., folha b3cf4e74..., checkpoint
776fec29...): sem casaco antebraco 0,948 visivel, cotovelos fora,
T2 max_local 6,904, mas bracos palitos horizontais na altura do
peito (eixo antebraco 82,8/72,5 graus da vertical, upper L 58,6) e
mao feixe de dedos; no V30 f080/f083 os bracos descem VERTICAIS ao
lado do tronco e o dorso fica baixo ao lado da peca. A v8 provou que
twist/orientacao nao conserta: e geometria de polo.
v9 mexe SO no polo (plano do cotovelo): direcao autorada unica =
cotovelo baixo-fora-levemente-atras, espelhada, polo
(sgn*0,55,-1,0,-0,25), com doses t=0,5/0,75/1,0 interpolando o polo
v8 -> polo baixo (escada de dose numa direcao, nao varredura de
grade). No (knuckle ancora v6), orientacao da mao, curls/fan/thumb/
params OHv8 FIXOS, com UMA compensacao autorada de pronacao:
cotovelo baixo gira o plano do cotovelo e aumenta a dobra do punho L
(aresta pior forearm.001/palm.02.L, a mesma da v8: 6,904 -> 7,957 em
t=1 sem compensar, acima do gate proxy 7,8); twist_l = -70-60*t
(pronacao acompanha o plano, mao compensada no punho como na v8)
traz t=1 p/ 7,523. Mao dela propria ligada ao braco na mesma
posicao/orientacao (disp. punho 0, contato/cover/clip preservados
por construcao, conferido), sem decurl empilhado, sem squeeze novo.
H16 disp0: mesma cage_O20_taper e833be85.../breast b2, base intacta.
Q31/OH/OJ/alta-baixa ABERTOS: OHv9/OJv9 mantem a distincao herdada
(polo R OJ interpolado da sua origem), sem decidir; Lucas julga a
folha de manha. Sem roupa verdade body_010 oculto excecao rotulada
+ hide normativo dress_001*+panties_001*."""
from build_v8 import *
import json, copy

_m8 = {r['label']: r for r in json.load(open('metrics_v8_ref.json'))}
PARAMS_V8 = _m8['OHv8']['params']          # inclui twist T2 -70/+30
POLE_L_V8 = (1, ANCHOR['pole_ly'], ANCHOR['pole_lz'])   # (1,0.1772,-0.6339) alto/frente
POLE_R_OH = (-1, -0.55, 0.05)
POLE_R_OJ = (-1, -0.85, 0.20)
# direcao autorada unica: cotovelo baixo, fora do tronco, levemente
# atras do plano do tronco (hang natural: upper vertical ao lado do
# tronco, antebraco sobe p/ a mao no centro, tipo V30)
POLE_LOW_L = (0.55, -1.0, -0.25)
POLE_LOW_R = (-0.55, -1.0, -0.25)
DOSES_T = (0.5, 0.75, 1.0)

def _lerp(a, b, t):
    return tuple(a[i] + (b[i] - a[i]) * t for i in range(3))

def cand9(t, pole_r0=POLE_R_OH, params=None):
    """So o polo muda (dose t na direcao cotovelo-baixo); resto =
    cand7/OHv8 (no ancora, orientacao, curls, fan, thumb, twist)."""
    p = dict(params or PARAMS_V8)
    if params is None:
        p['twist_l'] = PARAMS_V8['twist_l'] - 60.0 * t  # pronacao acompanha
    pole_l = _lerp(POLE_L_V8, POLE_LOW_L, t)
    pole_r = _lerp(pole_r0, POLE_LOW_R, t)
    curls = {f: min(0.6, v * p['curls']) for f, v in MID_CURLS.items()}
    d = build_v5((ANCHOR['xl'], ANCHOR['yl'], ANCHOR['zl']),
        (ANCHOR['xr'], ANCHOR['yr'], ANCHOR['zr']),
        pole_l, pole_r,
        medial=(p['medial'], p.get('medial_r', p['medial'])),
        back=(p['back'], p['back']),
        tilt=(p['tilt'], p.get('tilt_r', p['tilt'])), curls=curls,
        thumbf=(p['thumb_l'], p['thumb_r']),
        fan={'f_index': (p['fan_index_l'], p['fan_index_r']),
             'f_middle': p.get('fan_middle', 0),
             'f_ring': p['fan_ring'], 'f_pinky': p['fan_pinky']},
        roll=(p['roll'], p['roll'] + p.get('roll_off', 0.05)),
        twist=(p['twist_l'], p['twist_r']))
    return d, p, pole_l, pole_r

def elbow_report(d, d_ref=None):
    """Posicao do cotovelo/punho e queda do cotovelo vs referencia."""
    out = {}
    for s in 'LR':
        S = joint(d, f'DEF-upper_arm.{s}'); E = joint(d, f'DEF-forearm.{s}')
        W = joint(d, f'DEF-hand.{s}')
        out[f'shoulder_{s}'] = np.round(S, 3).tolist()
        out[f'elbow_{s}'] = np.round(E, 3).tolist()
        out[f'wrist_{s}'] = np.round(W, 3).tolist()
        if d_ref is not None:
            E0 = joint(d_ref, f'DEF-forearm.{s}')
            W0 = joint(d_ref, f'DEF-hand.{s}')
            out[f'elbow_drop_mm_{s}'] = round(float((E0[1] - E[1]) * 1000), 1)
            out[f'wrist_disp_mm_{s}'] = round(float(np.linalg.norm(W - W0) * 1000), 3)
    return out

if __name__ == '__main__':
    d_ref = json.load(open('proj/dicts/depois_bracosOHv8.json'))
    print('OHv8 ref', elbow_report(d_ref), flush=True)
    for t in DOSES_T:
        d, _p, pl, pr = cand9(t)
        print(f't={t} pole_l={np.round(pl,3)} pole_r={np.round(pr,3)}',
              elbow_report(d, d_ref), flush=True)
    d, _p, pl, pr = cand9(1.0, pole_r0=POLE_R_OJ)
    print('t=1.0 OJ', elbow_report(d, d_ref), flush=True)
