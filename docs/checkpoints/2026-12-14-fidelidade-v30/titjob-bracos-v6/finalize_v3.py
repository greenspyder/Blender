from build_v3 import *
import json,hashlib
C={'f_index':0.55,'f_middle':0.57,'f_ring':0.53,'f_pinky':0.4}
variants={
 'OHv3':((0.018,0.618,0.168),(-0.02,0.612,0.172),(1,-0.55,0.05)),
 'OJv3':((0.018,0.618,0.168),(-0.02,0.612,0.172),(1,-0.85,0.20)),
 'OHv3b':((0.018,0.618,0.166),(-0.02,0.612,0.172),(1,-0.55,0.05)),
}
rows=[]
for name,(kl,kr,pole) in variants.items():
    d=build_target_fast(kl,kr,pole,medial=0.9,back=0.45,curls=C,thumbf=(0.8,0.9),tilt=0.15)
    if name!='OHv3b':
        json.dump(d,open(f'proj/dicts/depois_bracos{name}.json','w'))
    r=eval_fast(name,d); r.update({'kl':kl,'kr':kr,'pole':pole,'curls':C,'thumbf':[0.8,0.9],'medial':0.9,'back':0.45,'tilt':0.15})
    m=metrics(name,d)  # completo c/ max_local
    r['full']=m; rows.append(r)
    print(name,'clip',r['clip'],'cont',r['contact'],r['fingers_contact_ge5'],'mind',r['mind_mm'],'occ',r['occ'],
          'breast',r['breast_in'],'trunk',r['trunk_mind_mm'],'elb',r['elbow_out_L'],r['elbow_out_R'],
          'ang',r['angle_L'],r['angle_R'],'maxloc',m['max_local'],'hand_breast_lt9',m['hand_breast_contact_lt9mm'],flush=True)
    print(' per',{k:v for k,v in r['per'].items()},'tips',r['tips'],'wrist',r['wrist_L'],r['wrist_R'],flush=True)
# referencias v2/base no mesmo metodo
for name,path in [('O1base','proj/dicts/depoisO1.json'),('OHv2','proj/dicts/depois_bracosOH.json'),('OJv2','proj/dicts/depois_bracosOJ.json')]:
    d=json.load(open(path)); r=eval_fast(name,d); r['full']=metrics(name,d); rows.append(r)
    print(name,'clip',r['clip'],'cont',r['contact'],'mind',r['mind_mm'],'occ',r['occ'],'breast',r['breast_in'],
          'trunk',r['trunk_mind_mm'],'elb',r['elbow_out_L'],r['elbow_out_R'],'maxloc',r['full']['max_local'],flush=True)
json.dump(rows,open('metrics_v3.json','w'),indent=1,ensure_ascii=False)
for f in ('proj/dicts/depois_bracosOHv3.json','proj/dicts/depois_bracosOJv3.json','metrics_v3.json'):
    print(f,hashlib.sha256(open(f,'rb').read()).hexdigest())
