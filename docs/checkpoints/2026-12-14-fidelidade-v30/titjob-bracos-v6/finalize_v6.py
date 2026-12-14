"""Finalize v6: escolhe v6 (melhor viavel sweep1+sweep2) e v6b
(viavel distinto: yl difere >=0.02 ou pole_ly difere >=0.15), gera
dicts OH/OJ (polo R herdado, abertos) e metrics_v6.json com
winding de dedos + referencias v3/v4/v5 re-medidas na metrica v6."""
from build_v6 import *
import json, hashlib
CLAUSE = "Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."
pool = json.load(open('out/sweep1_v6.json')) + json.load(open('out/sweep2_v6.json')) + json.load(open('out/sweep3_v6.json'))
def feasible(r):
    return (r['hand_clip'] == 0 and r['contact'] >= 50 and r['fingers_contact_ge1'] >= 9
            and r['cover_hi'] >= 350 and r['maxloc_arm_proxy'] <= 7.8)
feas = sorted([r for r in pool if feasible(r)], key=lambda r: r['score6'])
print('viaveis', len(feas), 'de', len(pool), flush=True)
chosen = feas if feas else sorted(pool, key=lambda r: r['score6'])
v6 = chosen[0]
trade = sorted([r for r in pool if r['hand_clip'] == 0 and r['contact'] >= 35
                and r['fingers_contact_ge1'] >= 7 and r['cover_hi'] >= 350
                and r['maxloc_arm_proxy'] <= 7.8 and r['label'] != v6['label']],
               key=lambda r: r['score6'])
v6b = next((r for r in chosen[1:] if abs(r['params']['yl']-v6['params']['yl']) >= 0.02
            or abs(r['params']['pole_ly']-v6['params']['pole_ly']) >= 0.15),
           trade[0] if trade else chosen[min(1, len(chosen)-1)])
print('tradeoff pool', [(r['label'], round(r['score6'], 1), r['contact']) for r in trade[:5]])
print('v6', v6['label'], v6['params']); print('v6b', v6b['label'], v6b['params'])
rows = []
for name, src, pole_r in [('OHv6', v6, (-1, -0.55, 0.05)), ('OJv6', v6, (-1, -0.85, 0.20)),
                          ('OHv6b', v6b, (-1, -0.55, 0.05)), ('OJv6b', v6b, (-1, -0.85, 0.20))]:
    p = dict(src['params'])
    # cand usa polo R OH fixo; OJ troca polo R reconstruindo via build_v5 direto
    MID = {'f_index': 0.14, 'f_middle': 0.10, 'f_ring': 0.15, 'f_pinky': 0.22}
    curls = {f: min(0.6, v*p['curls']) for f, v in MID.items()}
    d = build_v5((p['xl'], p['yl'], p['zl']), (p['xr'], p['yr'], p['zr']),
                 (1, p['pole_ly'], p['pole_lz']), pole_r,
                 medial=(p['medial'], p['medial']), back=(p['back'], p['back']),
                 tilt=(p['tilt'], p['tilt']), curls=curls, thumbf=(0.68, 0.9),
                 fan={'f_index': (24, 12), 'f_ring': 3, 'f_pinky': -4},
                 roll=(p['roll'], p['roll']+0.05), twist=(-40, 0))
    json.dump(d, open(f'proj/dicts/depois_bracos{name}.json', 'w'))
    r = eval6(name, d, winding_fingers=True); r['full'] = metrics(name, d)
    r['clausula'] = CLAUSE; r['params'] = p; r['pole_r'] = pole_r; r['origem'] = src['label']
    rows.append(r)
    print(name, 'clip', r['hand_clip'], 'fingwind', r['finger_wind_inside'],
          'palmwind', r['palm_wind_inside_L'], r['palm_wind_inside_R'], 'cont', r['contact'],
          r['fingers_contact_ge1'], 'cover', r['cover_front'], r['cover_hi'],
          'vis', r['occ_f080_palm_vis_L'], r['occ_f080_palm_vis_R'], r['occ_grip_palm_vis_L'], r['occ_grip_palm_vis_R'],
          'cells', r['occ_f080_palm_cells_L'], r['occ_f080_palm_cells_R'], r['occ_grip_palm_cells_L'], r['occ_grip_palm_cells_R'],
          'palmcont', r['palm_contact_L'], r['palm_contact_R'], 'palmmind', r['palm_mind_L_mm'], r['palm_mind_R_mm'],
          'fan', r['fan_max_deg_L'], r['fan_max_deg_R'], 'elb', r['elbow_out_L'], r['elbow_out_R'],
          'breast', r['breast_in'], 'trunk', r['trunk_mind_mm'], 'maxloc', r['full']['max_local'],
          'bend', r['wrist_bend_deg_L'], r['wrist_bend_deg_R'], flush=True)
for name in ('OHv3', 'OHv4', 'OHv5', 'OJv5', 'OHv5b'):
    d = json.load(open(f'proj/dicts/depois_bracos{name}.json'))
    r = eval6(name, d, winding_fingers=True); r['full'] = metrics(name, d); r['clausula'] = CLAUSE
    rows.append(r)
    print(name, 'ref clip', r['hand_clip'], 'cont', r['contact'], 'coverhi', r['cover_hi'],
          'vis', r['occ_f080_palm_vis_L'], r['occ_f080_palm_vis_R'],
          'palmwind', r['palm_wind_inside_L'], r['palm_wind_inside_R'], 'maxloc', r['full']['max_local'], flush=True)
json.dump(rows, open('metrics_v6.json', 'w'), indent=1, ensure_ascii=False)
for name in ('OHv6', 'OJv6', 'OHv6b', 'OJv6b'):
    f = f'proj/dicts/depois_bracos{name}.json'
    print(f, hashlib.sha256(open(f, 'rb').read()).hexdigest())
print('metrics_v6.json', hashlib.sha256(open('metrics_v6.json', 'rb').read()).hexdigest())
