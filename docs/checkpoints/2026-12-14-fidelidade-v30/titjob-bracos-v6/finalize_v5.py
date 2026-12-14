from build_v5 import *
import json, hashlib
CLAUSE="Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."
MID={'f_index':0.14,'f_middle':0.10,'f_ring':0.15,'f_pinky':0.22}
BASE=dict(kl=(0.006,0.690,0.184),kr=(-0.014,0.630,0.177),
          medial=(0.5,0.5),curls=MID,thumbf=(0.68,0.9),
          fan={'f_index':(24,12),'f_ring':3,'f_pinky':-4},roll=(0.30,0.35),
          twist=(-40,0))
# v5: polo L proprio alto (1,0.2,-0.6); v5b: polo L intermediario (1,0.1,-0.5)
# OH/OJ = polo R herdado, abertos p/ Lucas
VARIANTS={
 'OHv5':  dict(pole_l=(1,0.2,-0.6),pole_r=(-1,-0.55,0.05)),
 'OJv5':  dict(pole_l=(1,0.2,-0.6),pole_r=(-1,-0.85,0.20)),
 'OHv5b': dict(pole_l=(1,0.1,-0.5),pole_r=(-1,-0.55,0.05)),
 'OJv5b': dict(pole_l=(1,0.1,-0.5),pole_r=(-1,-0.85,0.20)),
}
rows=[]
for name,poles in VARIANTS.items():
    p=dict(BASE); p.update(poles)
    d=build_v5(p.pop('kl'),p.pop('kr'),p.pop('pole_l'),p.pop('pole_r'),**p)
    json.dump(d,open(f'proj/dicts/depois_bracos{name}.json','w'))
    r=eval5(name,d); r['full']=metrics(name,d); r['clausula']=CLAUSE
    r['params']={'kl':BASE['kl'],'kr':BASE['kr'],'medial':BASE['medial'],
                 'curls':MID,'thumbf':BASE['thumbf'],
                 'fan':{'f_index':[24,12],'f_ring':3,'f_pinky':-4},
                 'roll':BASE['roll'],'twist':BASE['twist'],
                 'pole_l':poles['pole_l'],'pole_r':poles['pole_r']}
    rows.append(r)
    print(name,'clip',r['hand_clip'],'palmclip',r['palm_clip_e1_L'],r['palm_clip_e1_R'],
          'cont',r['contact'],r['fingers_contact_ge1'],'cover',r['cover_front'],r['cover_hi'],
          'palmcont',r['palm_contact_L'],r['palm_contact_R'],
          'palmmind',r['palm_mind_L_mm'],r['palm_mind_R_mm'],
          'normalz',r['palm_normal_absz_L'],r['palm_normal_absz_R'],
          'fan',r['fan_max_deg_L'],r['fan_max_deg_R'],
          'elb',r['elbow_out_L'],r['elbow_out_R'],'breast',r['breast_in'],
          'trunk',r['trunk_mind_mm'],'maxloc',r['full']['max_local'],
          'bend',r['wrist_bend_deg_L'],r['wrist_bend_deg_R'],flush=True)
    print(' per',{k:(v['contact'],v['mind_mm']) for k,v in r['per'].items()},
          'kn',r['knuckle_L'],r['knuckle_R'],'wrist',r['wrist_L'],r['wrist_R'],
          'elbpos',r['elbow_L'],r['elbow_R'],'palmcen',r['palm_cen_L'],r['palm_cen_R'],flush=True)
for name in ('OHv3','OJv3','OHv4','OJv4'):
    d=json.load(open(f'proj/dicts/depois_bracos{name}.json'))
    r=eval5(name,d); r['full']=metrics(name,d); r['clausula']=CLAUSE; rows.append(r)
    print(name,'clip',r['hand_clip'],'cont',r['contact'],r['fingers_contact_ge1'],
          'coverhi',r['cover_hi'],'palmcont',r['palm_contact_L'],r['palm_contact_R'],
          'fan',r['fan_max_deg_L'],r['fan_max_deg_R'],'elb',r['elbow_out_L'],r['elbow_out_R'],
          'breast',r['breast_in'],'maxloc',r['full']['max_local'],flush=True)
json.dump(rows,open('metrics_v5.json','w'),indent=1,ensure_ascii=False)
for name in VARIANTS:
    f=f'proj/dicts/depois_bracos{name}.json'
    print(f,hashlib.sha256(open(f,'rb').read()).hexdigest())
print('metrics_v5.json',hashlib.sha256(open('metrics_v5.json','rb').read()).hexdigest())
