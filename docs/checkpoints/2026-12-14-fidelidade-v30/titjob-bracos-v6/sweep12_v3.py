from build_v3 import *
import time,json
t0=time.time(); cands=[]; pole=(1,-0.55,0.05)
def add(tag,kl,kr,curls,thumbf=(0.8,0.9),medial=0.9,back=0.45,tilt=0.15):
    d=build_target_fast(kl,kr,pole,medial=medial,back=back,curls=curls,thumbf=thumbf,tilt=tilt)
    r=eval_fast('OH',d); r.update({'tag':tag,'kl':kl,'kr':kr,'curls':curls,'thumbf':thumbf,'medial':medial,'back':back,'tilt':tilt})
    cands.append(r); json.dump(sorted(cands,key=lambda x:x['score']),open('sweep12_v3.json','w'),indent=1)
    print(tag,'clip',r['clip'],'cont',r['contact'],r['fingers_contact_ge5'],'mind',r['mind_mm'],'breast',r['breast_in'],
          'elb',r['elbow_out_L'],r['elbow_out_R'],'trunk',r['trunk_mind_mm'],'occ',r['occ'],
          {k:(v['inside'],v['contact']) for k,v in r['per'].items() if v['inside'] or v['contact']},'t',round(time.time()-t0),flush=True)
base={'f_index':0.55,'f_middle':0.57,'f_ring':0.53,'f_pinky':0.4}
add('best11',(0.02,0.618,0.168),(-0.02,0.612,0.172),base)
add('kxl018',(0.018,0.618,0.168),(-0.02,0.612,0.172),base)
add('kyl610',(0.02,0.61,0.168),(-0.02,0.612,0.172),base)
add('idx65',(0.02,0.618,0.168),(-0.02,0.612,0.172),{**base,'f_index':0.65,'f_middle':0.63})
add('pinky5',(0.02,0.618,0.168),(-0.02,0.612,0.172),{**base,'f_pinky':0.5})
add('med07',(0.02,0.618,0.168),(-0.02,0.612,0.172),base,medial=0.7)
add('back35',(0.02,0.618,0.168),(-0.02,0.612,0.172),base,back=0.35)
add('tilt0',(0.02,0.618,0.168),(-0.02,0.612,0.172),base,tilt=0.0)
add('tilt30',(0.02,0.618,0.168),(-0.02,0.612,0.172),base,tilt=0.3)
add('kzl166',(0.02,0.618,0.166),(-0.02,0.612,0.172),base)
