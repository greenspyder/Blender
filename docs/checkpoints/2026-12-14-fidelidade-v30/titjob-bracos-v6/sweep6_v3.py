from build_v3 import *
import time,json
t0=time.time(); cands=[]
pole=(1,-0.55,0.05)
def add(tag,kl,kr,curls,thumbf=1.0,medial=0.9,back=0.35):
    d=build_target_fast(kl,kr,pole,medial=medial,back=back,curls=curls,thumbf=thumbf)
    r=eval_fast('OH',d); r.update({'tag':tag,'kl':kl,'kr':kr,'curls':curls,'thumbf':thumbf,'medial':medial,'back':back})
    cands.append(r); json.dump(sorted(cands,key=lambda x:x['score']),open('sweep6_v3.json','w'),indent=1)
    print(tag,'clip',r['clip'],'deep',r['deep'],'cont',r['contact'],r['fingers_contact_ge5'],'mind',r['mind_mm'],
          'breast',r['breast_in'],'elb',r['elbow_out_L'],r['elbow_out_R'],'trunk',r['trunk_mind_mm'],
          {k:(v['inside'],v['contact']) for k,v in r['per'].items() if v['inside'] or v['contact']},'t',round(time.time()-t0),flush=True)
    return r
# fino kx/kz/curl
for kx in (0.02,0.028):
 for kz in (0.16,0.168,0.175):
  for curl in (0.5,0.58):
    add(f'kx{kx}_kz{kz}_c{curl}',(kx,0.625,kz+0.006),(-kx,0.605,kz),{f:curl for f in FINGERS})
