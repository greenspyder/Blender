from build_v3 import *
import time,json,sys
t0=time.time(); out={}
base={'OH':((0.065,0.650,0.180),(-0.068,0.690,0.185),(1,-0.55,0.05)),
      'OJ':((0.068,0.650,0.185),(-0.068,0.690,0.190),(1,-0.85,0.20))}
for name,(wl,wr,pole) in base.items():
 cands=[]
 for hx in range(-105,46,15):
  for hy in range(-75,76,25):
    curls={f:0.5 for f in FINGERS}
    try: d=build_v3(wl,wr,pole,hx,hy,40,curls)
    except AssertionError: continue
    r=eval_fast(name,d); r.update({'wl':wl,'wr':wr,'pole':pole,'hx':hx,'hy':hy,'hz':40,'curl':0.5})
    cands.append(r)
    if len(cands)%20==0: print(name,len(cands),'t',round(time.time()-t0),flush=True)
 cands.sort(key=lambda r:r['score']); out[name]=cands[:30]
 json.dump(out,open('sweep1_v3.json','w'),indent=1)
 print('==',name,len(cands),'clip0',sum(c['clip']==0 for c in cands),'t',round(time.time()-t0),flush=True)
 for r in cands[:12]:
  print({k:r[k] for k in ('clip','deep','contact','contact_cap','fingers_contact_ge5','fingers_down','mind_mm','occ','breast_in','trunk_mind_mm','elbow_out_L','elbow_out_R','hx','hy','hz')},
        {k:v for k,v in r['per'].items() if v['contact'] or v['inside']},flush=True)
