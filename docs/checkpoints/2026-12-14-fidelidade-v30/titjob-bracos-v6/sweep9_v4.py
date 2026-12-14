from build_v4 import *
import json,itertools
rows=[]
C={'f_index':0.10,'f_middle':0.05,'f_ring':0.10,'f_pinky':0.25}
for med,kzl,kzr,thR in itertools.product((0.4,0.5),(0.187,0.191),(0.178,0.182),(1.05,1.25)):
    kl=(0.006,0.69,kzl); kr=(-0.014,0.63,kzr)
    d=build_v4(kl,kr,(1,-0.55,0.05),medial=(med,med),back=(0,0),curls=C,
               thumbf=(0.68,thR),fan={'f_index':(30,15),'f_pinky':-10},twist=None,roll=(0.3,0.35))
    r=eval4('s9',d); r.update({'kl':kl,'kr':kr,'med':med,'thR':thR}); rows.append(r)
    print(med,kzl,kzr,thR,'clip',r['hand_clip'],'cont',r['contact'],r['fingers_contact_ge1'],r['fingers_contact_ge3'],
          'cover',r['cover_front'],r['cover_hi'],'palm',r['palm_contact'],'breast',r['breast_in'],'trunk',r['trunk_mind_mm'],
          'elb',r['elbow_out_L'],r['elbow_out_R'],'score',round(r['score4']),flush=True)
    print(' per',{k:(v['contact'],v['inside'],v['mind_mm']) for k,v in r['per'].items()},flush=True)
    json.dump(rows,open('sweep9_v4.json','w'),indent=1)
