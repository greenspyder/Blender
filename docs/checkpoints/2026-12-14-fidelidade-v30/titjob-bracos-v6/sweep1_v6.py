"""Sweep1 v6: LHS semeado em torno da v5 (no L/R x/y/z, medial, roll,
curl escala, polo L y/z) com metrica oclusao+winding. Sem decurl
maos/squeeze empilhado: curl = escala do curl de braco v5."""
from build_v6 import *
import json, time
if __name__ == '__main__':
    rng=np.random.default_rng(20261214)
    rows=[]; t0=time.time()
    # ancora v5
    anchors=[dict(xl=0.006,yl=0.690,zl=0.184,xr=-0.014,yr=0.630,zr=0.177,medial=0.5,back=0.0,tilt=0.0,roll=0.30,curls=1.0,pole_ly=0.2,pole_lz=-0.6)]
    for i in range(39):
        anchors.append(dict(
            xl=float(rng.uniform(-0.01,0.06)), yl=float(rng.uniform(0.64,0.71)),
            zl=float(rng.uniform(0.180,0.225)),
            xr=float(rng.uniform(-0.07,0.0)), yr=float(rng.uniform(0.58,0.66)),
            zr=float(rng.uniform(0.173,0.218)),
            medial=float(rng.uniform(0.25,0.6)), back=float(rng.uniform(-0.15,0.25)),
            tilt=float(rng.uniform(-0.25,0.25)), roll=float(rng.uniform(0.1,0.7)),
            curls=float(rng.uniform(0.8,2.2)),
            pole_ly=float(rng.uniform(-0.3,0.25)), pole_lz=float(rng.uniform(-0.65,-0.2))))
    for i,p in enumerate(anchors):
        try: d=cand(p)
        except Exception as e: print(i,'FAIL',e,flush=True); continue
        r=eval6(f's1_{i}',d); r['params']={k:round(v,4) for k,v in p.items()}
        rows.append(r)
        print(i,'score6',round(r['score6'],1),'clip',r['hand_clip'],'wind',r['palm_wind_inside_L'],r['palm_wind_inside_R'],
              'cont',r['contact'],r['fingers_contact_ge1'],'coverhi',r['cover_hi'],
              'vis',r['occ_f080_palm_vis_L'],r['occ_f080_palm_vis_R'],r['occ_grip_palm_vis_L'],r['occ_grip_palm_vis_R'],
              'cells',r['occ_f080_palm_cells_L']+r['occ_f080_palm_cells_R']+r['occ_grip_palm_cells_L']+r['occ_grip_palm_cells_R'],
              'palmcont',r['palm_contact_L'],r['palm_contact_R'],'maxloc',r['maxloc_arm_proxy'],
              'breast',r['breast_in'],'t',round(time.time()-t0),flush=True)
    rows.sort(key=lambda r:r['score6'])
    json.dump(rows,open('out/sweep1_v6.json','w'),indent=1)
    print('BEST10')
    for r in rows[:10]: print(r['label'],round(r['score6'],1),r['params'])

