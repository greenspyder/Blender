from build_v5 import *
import json, time
t0=time.time()
MID={'f_index':0.14,'f_middle':0.10,'f_ring':0.15,'f_pinky':0.22}
def make(label,**kw):
    p=dict(kl=(0.006,0.690,0.184),kr=(-0.014,0.630,0.177),
           pole_l=(1,-0.55,0.05),pole_r=(-1,-0.55,0.05),
           medial=(0.45,0.45),curls=MID,thumbf=(0.68,0.9),
           fan={'f_index':12,'f_ring':3,'f_pinky':-4},roll=(0.30,0.35),twist=None)
    p.update(kw)
    d=build_v5(p.pop('kl'),p.pop('kr'),p.pop('pole_l'),p.pop('pole_r'),**p)
    r=eval5(label,d); r['params']={k:str(v) for k,v in kw.items()}
    print(label,'score',round(r['score5'],1),'clip',r['hand_clip'],
          'palmclip',r['palm_clip_e1_L'],r['palm_clip_e1_R'],'cont',r['contact'],
          r['fingers_contact_ge1'],'coverhi',r['cover_hi'],
          'palmcont',r['palm_contact_L'],r['palm_contact_R'],
          'fan',r['fan_max_deg_L'],r['fan_max_deg_R'],
          'elb',r['elbow_out_L'],r['elbow_out_R'],r['elbow_L'],r['elbow_R'],
          'breast',r['breast_in'],'trunk',r['trunk_mind_mm'],'maxloc',r['maxloc_arm_proxy'],
          r['maxloc_arm_p99_proxy'],'bend',r['wrist_bend_deg_L'],r['wrist_bend_deg_R'],
          'per',{k:v['contact'] for k,v in r['per'].items()},'t',round(time.time()-t0),flush=True)
    return r
rows=[]
rows.append(make('base_mid12'))
rows.append(make('idxfan18L',fan={'f_index':(18,12),'f_ring':3,'f_pinky':-4}))
rows.append(make('idxfan24L',fan={'f_index':(24,12),'f_ring':3,'f_pinky':-4}))
c=dict(MID); c['f_index']=(0.30,0.14)
rows.append(make('idxcurl30L',curls=c))
for i,pole in enumerate([(1,-0.2,-0.4),(1,0.2,-0.6),(1.4,-0.3,-0.3),(0.7,-0.9,-0.2),(1,-0.85,0.2),(1.2,-0.55,-0.5)]):
    rows.append(make(f'poleL{i}',pole_l=pole))
for tw in (-40,-20,20,40):
    rows.append(make(f'twistL{tw}',twist=(tw,0)))
rows.append(make('kl_down',kl=(0.008,0.678,0.186)))
rows.append(make('kl_down_out',kl=(0.014,0.678,0.186)))
json.dump(rows,open('sweep4_v5.json','w'),indent=1)
rows.sort(key=lambda r:r['score5'])
print('BEST')
for r in rows[:8]: print(r['label'],r['params'],round(r['score5'],1))
