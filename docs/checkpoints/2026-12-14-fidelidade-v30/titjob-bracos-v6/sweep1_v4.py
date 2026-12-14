from build_v4 import *
import json,itertools
rows=[]
for kz,med,back,curl in itertools.product((0.155,0.165,0.175,0.185),(0.15,0.35),(-0.15,0.15),(0.2,0.45)):
    kl=(0.012,0.69,kz); kr=(-0.014,0.63,kz+0.006)
    d=build_v4(kl,kr,(1,-0.55,0.05),medial=(med,med),back=(back,back),
               curls={f:curl for f in FINGERS},thumbf=(0.9,0.9),twist=None)
    r=eval4('s1',d); r.update({'kl':kl,'kr':kr,'med':med,'back':back,'curl':curl}); rows.append(r)
    print(kz,med,back,curl,'clip',r['hand_clip'],'cont',r['contact'],r['fingers_contact_ge1'],r['fingers_contact_ge3'],
          'cover',r['cover_front'],r['cover_hi'],'palm',r['palm_contact'],'mind',r['mind_mm'],
          'elb',r['elbow_out_L'],r['elbow_out_R'],'score',round(r['score4']),flush=True)
    json.dump(rows,open('sweep1_v4.json','w'),indent=1)
rows.sort(key=lambda r:r['score4'])
for r in rows[:10]:
    print('TOP',{k:r.get(k) for k in ('hand_clip','contact','fingers_contact_ge1','fingers_contact_ge3','cover_front','cover_hi','palm_contact','breast_in','trunk_mind_mm','kl','kr','med','back','curl','score4')})
    print(' per',{k:v['contact'] for k,v in r['per'].items()},'c',r['dorsal_c_L'],r['dorsal_c_R'],'tips',r['tips'])
