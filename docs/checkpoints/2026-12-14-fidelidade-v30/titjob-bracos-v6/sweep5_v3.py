from build_v3 import *
import time,json
t0=time.time(); out={}
poles={'OH':(1,-0.55,0.05),'OJ':(1,-0.85,0.20)}
for name,pole in poles.items():
 cands=[]
 for kx in (0.012,0.028):
  for kz in (0.165,0.175,0.185):
   for curl in (0.45,0.6):
    for kyoff in (0.0,-0.03):
      kl=(kx,0.625+kyoff,kz+0.006); kr=(-kx,0.605+kyoff,kz)
      d=build_target_fast(kl,kr,pole,medial=0.9,back=0.35,curls={f:curl for f in FINGERS})
      r=eval_fast(name,d); r.update({'kl':kl,'kr':kr,'pole':pole,'medial':0.9,'curl':curl,'back':0.35,'kx':kx,'kz':kz,'kyoff':kyoff})
      cands.append(r); out[name]=sorted(cands,key=lambda x:x['score'])
      json.dump(out,open('sweep5_v3.json','w'),indent=1)
      print(name,'kx',kx,'kz',kz,'curl',curl,'kyoff',kyoff,'clip',r['clip'],'cont',r['contact'],r['fingers_contact_ge5'],'mind',r['mind_mm'],'breast',r['breast_in'],'elb',r['elbow_out_L'],r['elbow_out_R'],'trunk',r['trunk_mind_mm'],'t',round(time.time()-t0),flush=True)
 for r in out[name][:8]:
  print({k:r[k] for k in ('clip','contact','contact_cap','fingers_contact_ge5','fingers_down','mind_mm','occ','breast_in','trunk_mind_mm','elbow_out_L','elbow_out_R','kl','curl','wrist_L','wrist_R')},
        {k:v for k,v in r['per'].items() if v['contact'] or v['inside']},'tips',r['tips'],flush=True)
