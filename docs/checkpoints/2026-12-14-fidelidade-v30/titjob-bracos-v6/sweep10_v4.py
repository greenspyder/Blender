from build_v4 import *
import json,itertools
rows=[]
C={'f_index':0.10,'f_middle':0.05,'f_ring':0.10,'f_pinky':0.25}
for kzl,kzr,th in itertools.product((0.184,0.186),(0.175,0.177),[(0.68,0.9),(0.85,0.75),(0.55,1.05)]):
    kl=(0.006,0.69,kzl); kr=(-0.014,0.63,kzr)
    d=build_v4(kl,kr,(1,-0.55,0.05),medial=(0.45,0.45),back=(0,0),curls=C,
               thumbf=th,fan={'f_index':(30,15),'f_pinky':-10},twist=None,roll=(0.3,0.35))
    r=eval4('s10',d); r.update({'kl':kl,'kr':kr,'th':th}); rows.append(r)
    print(kzl,kzr,th,'clip',r['hand_clip'],'cont',r['contact'],r['fingers_contact_ge1'],r['fingers_contact_ge3'],
          'cover',r['cover_front'],r['cover_hi'],'palm',r['palm_contact'],'breast',r['breast_in'],'trunk',r['trunk_mind_mm'],
          'elb',r['elbow_out_L'],r['elbow_out_R'],'score',round(r['score4']),flush=True)
    print(' per',{k:(v['contact'],v['inside'],v['mind_mm']) for k,v in r['per'].items()},flush=True)
    json.dump(rows,open('sweep10_v4.json','w'),indent=1)
