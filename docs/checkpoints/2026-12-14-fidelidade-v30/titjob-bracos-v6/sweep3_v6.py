"""Sweep3 v6: interpolacao ancora v5 -> candidatos de visibilidade
(s2_5, s2_3) em t=0.35/0.5/0.65/0.8: contato cai rapido quando a
palma sai de tras do peito; achar o joelho contato x visibilidade."""
from build_v6 import *
import json, time
pool = json.load(open('out/sweep1_v6.json')) + json.load(open('out/sweep2_v6.json'))
by = {r['label']: r for r in pool}
anchor = by['s1_0']['params']
rows = []; t0 = time.time()
for target in ('s2_5', 's2_3'):
    tp = by[target]['params']
    for t in (0.35, 0.5, 0.65, 0.8):
        p = {k: anchor[k] + t*(tp[k]-anchor[k]) for k in anchor}
        d = cand(p)
        r = eval6(f's3_{target}_{t}', d); r['params'] = {k: round(v, 4) for k, v in p.items()}
        rows.append(r)
        print(target, t, 'score6', round(r['score6'], 1), 'clip', r['hand_clip'],
              'wind', r['palm_wind_inside_L'], r['palm_wind_inside_R'], 'cont', r['contact'],
              r['fingers_contact_ge1'], 'coverhi', r['cover_hi'],
              'vis', r['occ_f080_palm_vis_L'], r['occ_f080_palm_vis_R'], r['occ_grip_palm_vis_L'], r['occ_grip_palm_vis_R'],
              'palmcont', r['palm_contact_L'], r['palm_contact_R'], 'maxloc', r['maxloc_arm_proxy'],
              'breast', r['breast_in'], 't', round(time.time()-t0), flush=True)
rows.sort(key=lambda r: r['score6'])
json.dump(rows, open('out/sweep3_v6.json', 'w'), indent=1)
print('BEST', [(r['label'], round(r['score6'], 1)) for r in rows[:4]])
