from build_v4 import *
import json,hashlib
CLAUSE="Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."
C={'f_index':0.10,'f_middle':0.05,'f_ring':0.10,'f_pinky':0.25}
PARAMS={'kl':[0.006,0.69,0.184],'kr':[-0.014,0.63,0.177],'medial':[0.45,0.45],'back':[0,0],
 'curls':C,'thumbf':[0.68,0.9],'fan':{'f_index':[24,15],'f_pinky':-10},'roll':[0.3,0.35],'twist':None}
rows=[]
for name,pole in [('OHv4',(1,-0.55,0.05)),('OJv4',(1,-0.85,0.20))]:
    d=build_v4(tuple(PARAMS['kl']),tuple(PARAMS['kr']),pole,medial=(0.45,0.45),back=(0,0),curls=C,
        thumbf=(0.68,0.9),fan={'f_index':(24,15),'f_pinky':-10},twist=None,roll=(0.3,0.35))
    json.dump(d,open(f'proj/dicts/depois_bracos{name}.json','w'))
    r=eval4(name,d); r['full']=metrics(name,d); r.update({'params':PARAMS,'pole':pole,'clausula':CLAUSE})
    rows.append(r)
    print(name,'clip',r['hand_clip'],r['clip'],'cont',r['contact'],r['fingers_contact_ge1'],r['fingers_contact_ge3'],
      'cover',r['cover_front'],r['cover_hi'],'palm',r['palm_contact'],'breast',r['breast_in'],'trunk',r['trunk_mind_mm'],
      'elb',r['elbow_out_L'],r['elbow_out_R'],'ang',r['angle_L'],r['angle_R'],'maxloc',r['full']['max_local'],
      'hand_breast_lt9',r['full']['hand_breast_contact_lt9mm'],flush=True)
    print(' per',{k:(v['contact'],v['inside'],v['mind_mm']) for k,v in r['per'].items()},
      'kn',r['knuckle_L'],r['knuckle_R'],'wrist',r['wrist_L'],r['wrist_R'],'elbpos',r['elbow_L'],r['elbow_R'],
      'c',r['dorsal_c_L'],r['dorsal_c_R'],'a',r['a_dir_L'],r['a_dir_R'],'tips',r['tips'],flush=True)
for name,path in [('OHv3','proj/dicts/depois_bracosOHv3.json'),('OJv3','proj/dicts/depois_bracosOJv3.json')]:
    d=json.load(open(path)); r=eval4(name,d); r['full']=metrics(name,d); r['clausula']=CLAUSE; rows.append(r)
    print(name,'clip',r['hand_clip'],'cont',r['contact'],r['fingers_contact_ge1'],r['fingers_contact_ge3'],
      'cover',r['cover_front'],r['cover_hi'],'palm',r['palm_contact'],'breast',r['breast_in'],'trunk',r['trunk_mind_mm'],
      'elb',r['elbow_out_L'],r['elbow_out_R'],'maxloc',r['full']['max_local'],flush=True)
json.dump(rows,open('metrics_v4.json','w'),indent=1,ensure_ascii=False)
for f in ('proj/dicts/depois_bracosOHv4.json','proj/dicts/depois_bracosOJv4.json','metrics_v4.json'):
    print(f,hashlib.sha256(open(f,'rb').read()).hexdigest())
