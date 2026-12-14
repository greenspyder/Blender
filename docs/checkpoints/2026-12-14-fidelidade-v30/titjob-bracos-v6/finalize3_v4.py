from build_v4 import *
import json,hashlib
CLAUSE="Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."
C={'f_index':0.10,'f_middle':0.05,'f_ring':0.10,'f_pinky':0.25}
rows=json.load(open('metrics_v4.json'))
for name,pole in [('OHv4b',(1,-0.55,0.05)),('OJv4b',(1,-0.85,0.20))]:
    d=build_v4((0.006,0.62,0.174),(-0.014,0.65,0.180),pole,medial=(0.45,0.45),back=(0,0),curls=C,
        thumbf=(0.8,0.8),fan={'f_index':(24,25),'f_pinky':-10},twist=None,roll=(0.3,0.35))
    json.dump(d,open(f'proj/dicts/depois_bracos{name}.json','w'))
    r=eval4(name,d); r['full']=metrics(name,d); r['clausula']=CLAUSE
    r['params']={'kl':[0.006,0.62,0.174],'kr':[-0.014,0.65,0.180],'medial':[0.45,0.45],'curls':C,
                 'thumbf':[0.8,0.8],'fan':{'f_index':[24,25],'f_pinky':-10},'roll':[0.3,0.35],'pole':pole}
    rows.append(r)
    print(name,'clip',r['hand_clip'],'cont',r['contact'],r['fingers_contact_ge1'],r['fingers_contact_ge3'],
      'cover',r['cover_front'],r['cover_hi'],'breast',r['breast_in'],'trunk',r['trunk_mind_mm'],
      'elb',r['elbow_out_L'],r['elbow_out_R'],'maxloc',r['full']['max_local'],flush=True)
    print(' per',{k:(v['contact'],v['inside'],v['mind_mm']) for k,v in r['per'].items()},
      'kn',r['knuckle_L'],r['knuckle_R'],'wrist',r['wrist_L'],r['wrist_R'],'tips',r['tips'],flush=True)
json.dump(rows,open('metrics_v4.json','w'),indent=1,ensure_ascii=False)
for f in ('proj/dicts/depois_bracosOHv4b.json','proj/dicts/depois_bracosOJv4b.json','metrics_v4.json'):
    print(f,hashlib.sha256(open(f,'rb').read()).hexdigest())
