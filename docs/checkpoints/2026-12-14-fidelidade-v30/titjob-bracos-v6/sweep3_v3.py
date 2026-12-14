from build_v3 import *
import time,json
t0=time.time(); out={}
poles={'OH':(1,-0.55,0.05),'OJ':(1,-0.85,0.20)}
for name,pole in poles.items():
 cands=[]
 for ky in (0.60,0.63):
  for kz in (0.20,0.215):
   for medial in (0.6,0.9,1.2):
    for curl in (0.35,0.6):
     for stag in (0.03,-0.03):
      kl=(0.012,ky-stag/2,kz+0.012); kr=(-0.012,ky+stag/2,kz)
      try: d=build_target(kl,kr,pole,medial=medial,curls={f:curl for f in FINGERS})
      except AssertionError as ex: print('assert',ex); continue
      r=eval_fast(name,d); r.update({'kl':kl,'kr':kr,'pole':pole,'medial':medial,'curl':curl,'stag':stag})
      cands.append(r)
 cands.sort(key=lambda r:r['score']); out[name]=cands[:30]
 json.dump(out,open('sweep3_v3.json','w'),indent=1)
 print('==',name,len(cands),'clip0',sum(c['clip']==0 for c in cands),'t',round(time.time()-t0),flush=True)
 for r in cands[:12]:
  print({k:r[k] for k in ('clip','deep','contact','contact_cap','fingers_contact_ge5','fingers_down','mind_mm','occ','breast_in','trunk_mind_mm','elbow_out_L','elbow_out_R','angle_L','angle_R','kl','medial','curl','stag','wrist_L','wrist_R')},
        {k:v for k,v in r['per'].items() if v['contact'] or v['inside']},'tips',r['tips'],flush=True)
