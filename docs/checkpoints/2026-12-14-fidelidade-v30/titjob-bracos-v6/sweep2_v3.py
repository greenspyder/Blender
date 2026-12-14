from build_v3 import *
import time,json
t0=time.time(); out={}
poles={'OH':(1,-0.55,0.05),'OJ':(1,-0.85,0.20)}
# mao L mais baixa/frente (empilhada), R mais alta/atras -- e vice-versa testado via stagger sign
for name,pole in poles.items():
 cands=[]
 for ky in (0.64,0.67):
  for kz in (0.195,0.21):
   for medial in (0.15,0.4):
    for curl in (0.4,0.65,0.9):
     for stag in (0.035,-0.035):
      kl=(0.012,ky-stag/2,kz+0.012); kr=(-0.012,ky+stag/2,kz)
      try: d=build_target(kl,kr,pole,medial=medial,curls={f:curl for f in FINGERS})
      except AssertionError as ex: print('assert',ex); continue
      r=eval_fast(name,d); r.update({'kl':kl,'kr':kr,'pole':pole,'medial':medial,'curl':curl,'stag':stag})
      cands.append(r)
 cands.sort(key=lambda r:r['score']); out[name]=cands[:30]
 json.dump(out,open('sweep2_v3.json','w'),indent=1)
 print('==',name,len(cands),'clip0',sum(c['clip']==0 for c in cands),'t',round(time.time()-t0),flush=True)
 for r in cands[:12]:
  print({k:r[k] for k in ('clip','deep','contact','contact_cap','fingers_contact_ge5','fingers_down','mind_mm','occ','breast_in','trunk_mind_mm','elbow_out_L','elbow_out_R','angle_L','angle_R','kl','medial','curl','stag')},
        {k:v for k,v in r['per'].items() if v['contact'] or v['inside']},'tips',r['tips'],flush=True)
