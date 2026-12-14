from build_v3 import *
import time,json
t0=time.time(); cands=[]; pole=(1,-0.55,0.05)
def add(tag,kl,kr,curls,thumbf=0.75,medial=0.9,back=0.35,tilt=0.0):
    d=build_target_fast(kl,kr,pole,medial=medial,back=back,curls=curls,thumbf=thumbf,tilt=tilt)
    r=eval_fast('OH',d); r.update({'tag':tag,'kl':kl,'kr':kr,'curls':curls,'thumbf':thumbf,'medial':medial,'back':back,'tilt':tilt})
    cands.append(r); json.dump(sorted(cands,key=lambda x:x['score']),open('sweep9_v3.json','w'),indent=1)
    print(tag,'clip',r['clip'],'cont',r['contact'],r['fingers_contact_ge5'],'mind',r['mind_mm'],'breast',r['breast_in'],
          'elb',r['elbow_out_L'],r['elbow_out_R'],'trunk',r['trunk_mind_mm'],'occ',r['occ'],
          {k:(v['inside'],v['contact']) for k,v in r['per'].items() if v['inside'] or v['contact']},'t',round(time.time()-t0),flush=True)
C={'f_index':0.58,'f_middle':0.6,'f_ring':0.55,'f_pinky':0.38}
for medial in (0.5,0.7,0.9):
 for back in (0.2,0.5):
  for tilt in (-0.3,0.3):
    add(f'm{medial}_b{back}_t{tilt}',(0.024,0.618,0.17),(-0.024,0.612,0.17),C,medial=medial,back=back,tilt=tilt)
for kx in (0.018,0.03):
 for kz in (0.166,0.17):
    add(f'kx{kx}_kz{kz}',(kx,0.618,kz),(-kx,0.612,kz),C)
