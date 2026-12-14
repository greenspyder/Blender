from build_v4 import *
import json,itertools
rows=[]
C={'f_index':0.10,'f_middle':0.05,'f_ring':0.10,'f_pinky':0.25}
for kzl,kzr,thL,rollL in itertools.product((0.183,0.187,0.191),(0.172,0.176),(0.65,0.8),(0.2,0.3)):
    kl=(0.006,0.69,kzl); kr=(-0.014,0.63,kzr)
    d=build_v4(kl,kr,(1,-0.55,0.05),medial=(0.25,0.25),back=(0,0),curls=C,
               thumbf=(thL,1.05),fan={'f_index':(30,15),'f_pinky':-10},twist=None,roll=(rollL,0.35))
    r=eval4('s6',d); r.update({'kl':kl,'kr':kr,'thL':thL,'rollL':rollL}); rows.append(r)
    print(kzl,kzr,thL,rollL,'clip',r['hand_clip'],'cont',r['contact'],r['fingers_contact_ge1'],r['fingers_contact_ge3'],
          'cover',r['cover_front'],r['cover_hi'],'palm',r['palm_contact'],'breast',r['breast_in'],'score',round(r['score4']),flush=True)
    print(' per',{k:(v['contact'],v['inside'],v['mind_mm']) for k,v in r['per'].items()},flush=True)
    json.dump(rows,open('sweep6_v4.json','w'),indent=1)
