from build_v5 import *
import json, time
t0=time.time()
MID={'f_index':0.14,'f_middle':0.10,'f_ring':0.15,'f_pinky':0.22}
def make(label,**kw):
    p=dict(kl=(0.006,0.690,0.184),kr=(-0.014,0.630,0.177),
           pole_l=(1,0.2,-0.6),pole_r=(-1,-0.55,0.05),
           medial=(0.45,0.45),curls=MID,thumbf=(0.68,0.9),
           fan={'f_index':(24,12),'f_ring':3,'f_pinky':-4},roll=(0.30,0.35),twist=None)
    p.update(kw)
    d=build_v5(p.pop('kl'),p.pop('kr'),p.pop('pole_l'),p.pop('pole_r'),**p)
    r=eval5(label,d); r['params']={k:str(v) for k,v in kw.items()}
    print(label,'score',round(r['score5'],1),'clip',r['hand_clip'],
          'palmclip',r['palm_clip_e1_L'],r['palm_clip_e1_R'],'cont',r['contact'],
          r['fingers_contact_ge1'],'cover',r['cover_front'],r['cover_hi'],
          'palmcont',r['palm_contact_L'],r['palm_contact_R'],
          'palmmind',r['palm_mind_L_mm'],r['palm_mind_R_mm'],
          'normalz',r['palm_normal_absz_L'],r['palm_normal_absz_R'],
          'fan',r['fan_max_deg_L'],r['fan_max_deg_R'],
          'elb',r['elbow_out_L'],r['elbow_out_R'],r['elbow_L'],r['elbow_R'],
          'breast',r['breast_in'],'trunk',r['trunk_mind_mm'],'maxloc',r['maxloc_arm_proxy'],
          r['maxloc_arm_p99_proxy'],'bend',r['wrist_bend_deg_L'],r['wrist_bend_deg_R'],
          'per',{k:v['contact'] for k,v in r['per'].items()},'t',round(time.time()-t0),flush=True)
    return r
rows=[]
rows.append(make('A_poleL1_idx24'))
rows.append(make('B_A_twist-40',twist=(-40,0)))
rows.append(make('C_poleL_0_-05',pole_l=(1,0.0,-0.5)))
rows.append(make('D_poleL_01_-05',pole_l=(1,0.1,-0.5)))
rows.append(make('E_A_poleR_up',pole_r=(-1,0.2,-0.6)))
rows.append(make('F_A_poleR_mid',pole_r=(-1,-0.2,-0.4)))
rows.append(make('G_A_dz2',kl=(0.006,0.690,0.186),kr=(-0.014,0.630,0.179)))
rows.append(make('H_A_klmid',kl=(0.010,0.684,0.186)))
rows.append(make('I_A_medial5',medial=(0.5,0.5)))
rows.append(make('J_A_roll45',roll=(0.45,0.45)))
json.dump(rows,open('sweep5_v5.json','w'),indent=1)
rows.sort(key=lambda r:r['score5'])
print('BEST')
for r in rows: print(r['label'],round(r['score5'],1))
