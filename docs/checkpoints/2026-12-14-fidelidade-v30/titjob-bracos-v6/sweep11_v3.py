from build_v3 import *
import time,json
t0=time.time(); cands=[]; pole=(1,-0.55,0.05)
def add(tag,kl,kr,curls,thumbf=(0.8,0.9),medial=0.9,back=0.45,tilt=0.15):
    d=build_target_fast(kl,kr,pole,medial=medial,back=back,curls=curls,thumbf=thumbf,tilt=tilt)
    r=eval_fast('OH',d); r.update({'tag':tag,'kl':kl,'kr':kr,'curls':curls,'thumbf':thumbf,'medial':medial,'back':back,'tilt':tilt})
    cands.append(r); json.dump(sorted(cands,key=lambda x:x['score']),open('sweep11_v3.json','w'),indent=1)
    print(tag,'clip',r['clip'],'cont',r['contact'],r['fingers_contact_ge5'],'mind',r['mind_mm'],'breast',r['breast_in'],
          'elb',r['elbow_out_L'],r['elbow_out_R'],'trunk',r['trunk_mind_mm'],'occ',r['occ'],
          {k:(v['inside'],v['contact']) for k,v in r['per'].items() if v['inside'] or v['contact']},'t',round(time.time()-t0),flush=True)
C={'f_index':0.55,'f_middle':0.57,'f_ring':0.53,'f_pinky':0.4}
for kzl,kzr in ((0.168,0.172),(0.17,0.172),(0.168,0.17),(0.17,0.17)):
 for kx in (0.02,0.022):
  for tf in ((0.8,0.9),(0.75,0.85)):
    add(f'kx{kx}_kzl{kzl}_kzr{kzr}_tf{tf}',(kx,0.618,kzl),(-kx,0.612,kzr),C,thumbf=tf)
