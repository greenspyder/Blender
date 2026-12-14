from build_v3 import *
import time,json
t0=time.time(); cands=[]; pole=(1,-0.55,0.05)
def add(tag,kl,kr,curls,thumbf=1.0,medial=0.9,back=0.35,tilt=0.0):
    d=build_target_fast(kl,kr,pole,medial=medial,back=back,curls=curls,thumbf=thumbf,tilt=tilt)
    r=eval_fast('OH',d); r.update({'tag':tag,'kl':kl,'kr':kr,'curls':curls,'thumbf':thumbf,'medial':medial,'back':back,'tilt':tilt})
    cands.append(r); json.dump(sorted(cands,key=lambda x:x['score']),open('sweep8_v3.json','w'),indent=1)
    print(tag,'clip',r['clip'],'cont',r['contact'],r['fingers_contact_ge5'],'mind',r['mind_mm'],'breast',r['breast_in'],
          'elb',r['elbow_out_L'],r['elbow_out_R'],'trunk',r['trunk_mind_mm'],'occ',r['occ'],'down',r['fingers_down'],
          {k:(v['inside'],v['contact']) for k,v in r['per'].items() if v['inside'] or v['contact']},'t',round(time.time()-t0),flush=True)
C1={'f_index':0.62,'f_middle':0.62,'f_ring':0.55,'f_pinky':0.35}
C2={'f_index':0.68,'f_middle':0.68,'f_ring':0.6,'f_pinky':0.32}
C3={'f_index':0.55,'f_middle':0.58,'f_ring':0.52,'f_pinky':0.4}
for kz in (0.168,0.172,0.176):
 for ci,C in enumerate((C1,C2,C3)):
  for tf in (0.7,0.85):
    add(f'kz{kz}_C{ci+1}_tf{tf}',(0.024,0.618,kz),(-0.024,0.612,kz),C,thumbf=tf)
