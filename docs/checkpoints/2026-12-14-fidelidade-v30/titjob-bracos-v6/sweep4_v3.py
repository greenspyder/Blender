from build_v3 import *
import time,json,sys
t0=time.time(); out={}
poles={'OH':(1,-0.55,0.05),'OJ':(1,-0.85,0.20)}
for name,pole in poles.items():
 cands=[]
 for kz in (0.145,0.16,0.175):
  for medial in (0.6,0.9):
   for curl in (0.5,0.8):
    for back in (0.15,0.35):
      kl=(0.012,0.63,kz+0.012); kr=(-0.012,0.60,kz)
      try: d=build_target_fast(kl,kr,pole,medial=medial,back=back,curls={f:curl for f in FINGERS})
      except AssertionError as ex: print('assert',ex,flush=True); continue
      r=eval_fast(name,d); r.update({'kl':kl,'kr':kr,'pole':pole,'medial':medial,'curl':curl,'back':back})
      cands.append(r); out[name]=sorted(cands,key=lambda x:x['score'])
      json.dump(out,open('sweep4_v3.json','w'),indent=1)
      print(name,'kz',kz,'med',medial,'curl',curl,'back',back,'clip',r['clip'],'cont',r['contact'],r['fingers_contact_ge5'],'mind',r['mind_mm'],'breast',r['breast_in'],'elb',r['elbow_out_L'],r['elbow_out_R'],'trunk',r['trunk_mind_mm'],'t',round(time.time()-t0),flush=True)
 print('==',name,'clip0',sum(c['clip']==0 for c in cands),flush=True)
 for r in out[name][:8]:
  print({k:r[k] for k in ('clip','contact','contact_cap','fingers_contact_ge5','fingers_down','mind_mm','occ','breast_in','trunk_mind_mm','elbow_out_L','elbow_out_R','kl','medial','curl','back','wrist_L','wrist_R')},
        {k:v for k,v in r['per'].items() if v['contact'] or v['inside']},'tips',r['tips'],flush=True)
