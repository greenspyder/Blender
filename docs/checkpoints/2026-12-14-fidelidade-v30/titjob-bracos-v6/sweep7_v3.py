from build_v3 import *
import time,json
t0=time.time(); cands=[]; pole=(1,-0.55,0.05)
def add(tag,kl,kr,curls,thumbf=1.0,medial=0.9,back=0.35):
    d=build_target_fast(kl,kr,pole,medial=medial,back=back,curls=curls,thumbf=thumbf)
    r=eval_fast('OH',d); r.update({'tag':tag,'kl':kl,'kr':kr,'curls':curls,'thumbf':thumbf,'medial':medial,'back':back})
    cands.append(r); json.dump(sorted(cands,key=lambda x:x['score']),open('sweep7_v3.json','w'),indent=1)
    print(tag,'clip',r['clip'],'cont',r['contact'],r['fingers_contact_ge5'],'mind',r['mind_mm'],'breast',r['breast_in'],
          'elb',r['elbow_out_L'],r['elbow_out_R'],'trunk',r['trunk_mind_mm'],'occ',r['occ'],
          {k:(v['inside'],v['contact']) for k,v in r['per'].items() if v['inside'] or v['contact']},'t',round(time.time()-t0),flush=True)
for kx in (0.02,0.024):
 for kz in (0.162,0.168):
  for curl in (0.5,0.55):
    add(f'eq_kx{kx}_kz{kz}_c{curl}',(kx,0.618,kz),(-kx,0.612,kz),{f:curl for f in FINGERS})
# curl por dedo: mindinho abre, indice/medio/anelar fecham
for kz in (0.162,0.168):
  add(f'pf_kz{kz}',(0.022,0.618,kz),(-0.022,0.612,kz),
      {'f_index':0.62,'f_middle':0.62,'f_ring':0.58,'f_pinky':0.35})
  add(f'pf2_kz{kz}',(0.022,0.618,kz),(-0.022,0.612,kz),
      {'f_index':0.7,'f_middle':0.7,'f_ring':0.62,'f_pinky':0.3},thumbf=0.7)
  add(f'pf3_kz{kz}',(0.022,0.618,kz),(-0.022,0.612,kz),
      {'f_index':0.62,'f_middle':0.62,'f_ring':0.58,'f_pinky':0.35},thumbf=1.3)
