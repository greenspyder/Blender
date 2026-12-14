from build_v5 import *
import json, time, itertools
t0=time.time()
MID={'f_index':0.14,'f_middle':0.10,'f_ring':0.15,'f_pinky':0.22}
rows=[]
for (yl,yr),z,medial,back in itertools.product(
        [(0.645,0.590),(0.660,0.605),(0.630,0.580)],(0.188,0.194),(0.35,0.5),(0.0,0.2)):
    d=build_v5((0.010,yl,z),(-0.014,yr,z-0.004),
               (1,0.1,-0.5),(-1,-0.55,0.05),
               medial=(medial,medial),back=(back,back),curls=MID,
               thumbf=(0.68,0.9),fan={'f_index':(24,12),'f_ring':3,'f_pinky':-4},
               roll=(0.30,0.35),twist=(-40,0))
    r=eval5('s6',d); r['params']={'yl':yl,'yr':yr,'z':z,'medial':medial,'back':back}
    rows.append(r)
    print(yl,yr,z,medial,back,'score',round(r['score5'],1),'clip',r['hand_clip'],
          'palmclip',r['palm_clip_e1_L'],r['palm_clip_e1_R'],'cont',r['contact'],
          r['fingers_contact_ge1'],'cover',r['cover_front'],r['cover_hi'],
          'palmcont',r['palm_contact_L'],r['palm_contact_R'],
          'palmmind',r['palm_mind_L_mm'],r['palm_mind_R_mm'],
          'palmcen',r['palm_cen_L'],r['palm_cen_R'],
          'elb',r['elbow_out_L'],r['elbow_out_R'],'breast',r['breast_in'],
          'trunk',r['trunk_mind_mm'],'maxloc',r['maxloc_arm_proxy'],
          'bend',r['wrist_bend_deg_L'],r['wrist_bend_deg_R'],
          'per',{k:v['contact'] for k,v in r['per'].items()},'t',round(time.time()-t0),flush=True)
rows.sort(key=lambda r:r['score5'])
json.dump(rows,open('sweep6_v5.json','w'),indent=1)
print('BEST')
for r in rows[:8]: print(r['params'],round(r['score5'],1))
