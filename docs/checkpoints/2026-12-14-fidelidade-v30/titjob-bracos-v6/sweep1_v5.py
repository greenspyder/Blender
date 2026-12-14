from build_v5 import *
import json, itertools, time
t0=time.time()
CURLS={
 'v4':{'f_index':0.10,'f_middle':0.05,'f_ring':0.10,'f_pinky':0.25},
 'stag':{'f_index':0.18,'f_middle':0.14,'f_ring':0.20,'f_pinky':0.30},
 'stag2':{'f_index':0.28,'f_middle':0.22,'f_ring':0.30,'f_pinky':0.42},
}
rows=[]
for medial,roll,fan_i,curl_name in itertools.product(
        (0.15,0.25,0.35),(0.0,0.15,0.30),(0,6),CURLS):
    fan={'f_index':fan_i,'f_ring':3,'f_pinky':-4}
    d=build_v5((0.016,0.675,0.196),(-0.016,0.625,0.192),
               (1,-0.55,0.05),(-1,-0.55,0.05),
               medial=(medial,medial),curls=CURLS[curl_name],
               thumbf=(0.8,0.8),fan=fan,roll=(roll,roll))
    r=eval5('s1',d)
    r['params']={'medial':medial,'roll':roll,'fan_i':fan_i,'curl':curl_name}
    rows.append(r)
    print(medial,roll,fan_i,curl_name,'score',round(r['score5'],1),
          'clip',r['hand_clip'],'palmclip',r['palm_clip_e1_L'],r['palm_clip_e1_R'],
          'cont',r['contact'],r['fingers_contact_ge1'],'coverhi',r['cover_hi'],
          'palmcont',r['palm_contact_L'],r['palm_contact_R'],
          'fan',r['fan_max_deg_L'],r['fan_max_deg_R'],
          'elb',r['elbow_out_L'],r['elbow_out_R'],'breast',r['breast_in'],
          'maxloc',r['maxloc_arm_proxy'],'bend',r['wrist_bend_deg_L'],r['wrist_bend_deg_R'],
          't',round(time.time()-t0),flush=True)
rows.sort(key=lambda r:r['score5'])
json.dump(rows,open('sweep1_v5.json','w'),indent=1)
print('BEST')
for r in rows[:10]: print(r['params'],round(r['score5'],1))
