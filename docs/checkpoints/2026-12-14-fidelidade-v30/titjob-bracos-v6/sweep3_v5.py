from build_v5 import *
import json, itertools, time
t0=time.time()
CURLS={
 'v4':{'f_index':0.10,'f_middle':0.05,'f_ring':0.10,'f_pinky':0.25},
 'stag':{'f_index':0.18,'f_middle':0.14,'f_ring':0.20,'f_pinky':0.30},
 'mid':{'f_index':0.14,'f_middle':0.10,'f_ring':0.15,'f_pinky':0.22},
}
rows=[]
# base v4 alta: kl(.006,.69,.184) kr(-.014,.63,.177) medial.45 roll(.3,.35)
for curl_name,fan_i,dz,dx in itertools.product(CURLS,(6,12),(0.0,0.004),(0.0,0.008)):
    d=build_v5((0.006+dx,0.690,0.184+dz),(-0.014-dx,0.630,0.177+dz),
               (1,-0.55,0.05),(-1,-0.55,0.05),
               medial=(0.45,0.45),curls=CURLS[curl_name],
               thumbf=(0.68,0.9),fan={'f_index':fan_i,'f_ring':3,'f_pinky':-4},
               roll=(0.30,0.35))
    r=eval5('s3',d); r['params']={'curl':curl_name,'fan_i':fan_i,'dz':dz,'dx':dx}
    rows.append(r)
    print(curl_name,fan_i,dz,dx,'score',round(r['score5'],1),'clip',r['hand_clip'],
          'palmclip',r['palm_clip_e1_L'],r['palm_clip_e1_R'],'cont',r['contact'],
          r['fingers_contact_ge1'],'cover',r['cover_front'],r['cover_hi'],
          'palmcont',r['palm_contact_L'],r['palm_contact_R'],
          'fan',r['fan_max_deg_L'],r['fan_max_deg_R'],'tipx',r['tip_spread_x_mm_L'],r['tip_spread_x_mm_R'],
          'elb',r['elbow_out_L'],r['elbow_out_R'],'breast',r['breast_in'],'trunk',r['trunk_mind_mm'],
          'maxloc',r['maxloc_arm_proxy'],'bend',r['wrist_bend_deg_L'],r['wrist_bend_deg_R'],
          'per',{k:v['contact'] for k,v in r['per'].items()},'t',round(time.time()-t0),flush=True)
rows.sort(key=lambda r:r['score5'])
json.dump(rows,open('sweep3_v5.json','w'),indent=1)
print('BEST')
for r in rows[:8]: print(r['params'],round(r['score5'],1))
