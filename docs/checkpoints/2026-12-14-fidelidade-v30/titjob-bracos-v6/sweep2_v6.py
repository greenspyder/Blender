"""Sweep2 v6: refinamento semeado em torno dos melhores viaveis do
sweep1 (clip0, contato>=50, dedos>=9, cover_hi>=350, maxloc<=7.8);
se nenhum viavel, em torno dos melhores por score6 (declarado)."""
from build_v6 import *
import json, time
rows1 = json.load(open('out/sweep1_v6.json'))
def feasible(r):
    return (r['hand_clip'] == 0 and r['contact'] >= 50 and r['fingers_contact_ge1'] >= 9
            and r['cover_hi'] >= 350 and r['maxloc_arm_proxy'] <= 7.8)
pool = [r for r in rows1 if feasible(r)] or rows1
print('pool', len(pool), 'viaveis' if pool is not rows1 else 'SEM viavel, top score6', flush=True)
seeds = pool[:5]
rng = np.random.default_rng(20261215)
scale = dict(xl=0.008, yl=0.008, zl=0.006, xr=0.008, yr=0.008, zr=0.006,
             medial=0.05, back=0.05, tilt=0.05, roll=0.07, curls=0.18,
             pole_ly=0.10, pole_lz=0.08)
rows = []; t0 = time.time()
for i in range(16):
    base = dict(seeds[i % len(seeds)]['params'])
    p = {k: float(v + rng.normal(0, scale[k])) for k, v in base.items()}
    p['zl'] = float(np.clip(p['zl'], 0.175, 0.235)); p['zr'] = float(np.clip(p['zr'], 0.168, 0.228))
    p['yl'] = float(np.clip(p['yl'], 0.62, 0.72)); p['yr'] = float(np.clip(p['yr'], 0.56, 0.68))
    p['curls'] = float(np.clip(p['curls'], 0.6, 2.6))
    try: d = cand(p)
    except Exception as e: print(i, 'FAIL', e, flush=True); continue
    r = eval6(f's2_{i}', d); r['params'] = {k: round(v, 4) for k, v in p.items()}
    r['seed_label'] = seeds[i % len(seeds)]['label']
    rows.append(r)
    print(i, 'score6', round(r['score6'], 1), 'clip', r['hand_clip'], 'wind', r['palm_wind_inside_L'], r['palm_wind_inside_R'],
          'cont', r['contact'], r['fingers_contact_ge1'], 'coverhi', r['cover_hi'],
          'vis', r['occ_f080_palm_vis_L'], r['occ_f080_palm_vis_R'], r['occ_grip_palm_vis_L'], r['occ_grip_palm_vis_R'],
          'palmcont', r['palm_contact_L'], r['palm_contact_R'], 'maxloc', r['maxloc_arm_proxy'],
          'breast', r['breast_in'], 't', round(time.time()-t0), flush=True)
rows.sort(key=lambda r: r['score6'])
json.dump(rows, open('out/sweep2_v6.json', 'w'), indent=1)
print('BEST10')
for r in rows[:10]: print(r['label'], round(r['score6'], 1), r['params'])
