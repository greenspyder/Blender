"""Dicts finais + metricas completas (build_v2.metrics, LBS sem AUX)."""
from refine_v2 import pinky_scale
from build_v2 import *
import json, hashlib
best=json.load(open('refine4_v2.json'))
rows=[]; dicts={}
# base O1 taper + porte literal
rows.append(metrics('O1_base_O20_taper',d0))
for name,args in HJ.items():
    d=build_variant(*args); dicts[name+'porte']=d
    rows.append(metrics(name+'_porte_literal',d))
for name in ('OH','OJ'):
    b=best[name][0]
    d=build_variant(tuple(b['wl']),tuple(b['wr']),tuple(b['pole']),b['hand_z'],b['hand_x'],b['curl'])
    d=pinky_scale(d,b['pinky_factor'],b['pinky_factor'])
    dicts[name]=d
    r=metrics(name+'_refinado_clip0',d); r['params']={k:b[k] for k in
        ('wl','wr','pole','hand_z','hand_x','curl','pinky_factor')}
    rows.append(r)
for name,d in dicts.items():
    p=f'proj/dicts/depois_bracos{name}.json'
    json.dump(d,open(p,'w'))
    print(name,p,hashlib.sha256(open(p,'rb').read()).hexdigest(),flush=True)
json.dump(rows,open('metrics_v2.json','w'),indent=1,ensure_ascii=False)
for r in rows:
    print(r['label'],'clip',r['finger']['inside_e1'],'deep',r['finger']['deep_e045'],
          'contato',r['finger']['contact_1_9mm'],'mind',r['finger']['mind_mm'],'occ',r['finger']['occ_front'],
          'peito_in',r['arm_vs_trunk']['inside_breast_ellipsoid'],'tronco_mind',r['arm_vs_trunk']['mind_mm'],
          'cot_fora',r['L']['elbow_outside_trunk_mm'],r['R']['elbow_outside_trunk_mm'],
          'ang',r['L']['elbow_angle_deg'],r['R']['elbow_angle_deg'],'maxloc',r['max_local'],flush=True)
    print('  per',{k:v for k,v in r['finger']['per_finger'].items() if v['inside'] or v['contact_1_9mm']})
