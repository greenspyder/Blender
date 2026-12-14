from build_v5 import *
import json, itertools, time
t0=time.time()
C={'f_index':0.28,'f_middle':0.22,'f_ring':0.30,'f_pinky':0.42}
rows=[]
for medial,back,z in itertools.product((0.35,0.50),(0.0,0.25,0.45),(0.184,0.192,0.200)):
    d=build_v5((0.012,0.680,z),(-0.014,0.628,z-0.004),
               (1,-0.55,0.05),(-1,-0.55,0.05),
               medial=(medial,medial),back=(back,back),curls=C,
               thumbf=(0.8,0.8),fan={'f_index':6,'f_ring':3,'f_pinky':-4},
               roll=(0.30,0.30))
    r=eval5('s2',d); r['params']={'medial':medial,'back':back,'z':z}
    rows.append(r)
    print(medial,back,z,'score',round(r['score5'],1),'clip',r['hand_clip'],
          'palmclip',r['palm_clip_e1_L'],r['palm_clip_e1_R'],'cont',r['contact'],
          r['fingers_contact_ge1'],'coverhi',r['cover_hi'],
          'palmcont',r['palm_contact_L'],r['palm_contact_R'],
          'palmmind',r['palm_mind_L_mm'],r['palm_mind_R_mm'],
          'fan',r['fan_max_deg_L'],r['fan_max_deg_R'],'elb',r['elbow_out_L'],r['elbow_out_R'],
          'breast',r['breast_in'],'trunk',r['trunk_mind_mm'],'maxloc',r['maxloc_arm_proxy'],
          'bend',r['wrist_bend_deg_L'],r['wrist_bend_deg_R'],'wrist',r['wrist_L'],r['wrist_R'],
          't',round(time.time()-t0),flush=True)
rows.sort(key=lambda r:r['score5'])
json.dump(rows,open('sweep2_v5.json','w'),indent=1)
print('BEST')
for r in rows[:8]: print(r['params'],round(r['score5'],1))
