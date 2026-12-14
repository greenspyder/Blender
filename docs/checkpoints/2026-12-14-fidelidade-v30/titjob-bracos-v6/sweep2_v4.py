from build_v4 import *
import json,itertools
rows=[]
for kz,med,curl in itertools.product((0.16,0.17,0.18,0.19),(0.15,0.35),(0.05,0.2,0.35)):
    kl=(0.012,0.69,kz); kr=(-0.014,0.63,kz+0.006)
    d=build_v4(kl,kr,(1,-0.55,0.05),medial=(med,med),back=(0.0,0.0),
               curls={f:curl for f in FINGERS},thumbf=(0.9,0.9),twist=None)
    r=eval4('s2',d); r.update({'kl':kl,'kr':kr,'med':med,'curl':curl}); rows.append(r)
    print(kz,med,curl,'clip',r['hand_clip'],r['hand_deep'],'cont',r['contact'],r['fingers_contact_ge1'],r['fingers_contact_ge3'],
          'cover',r['cover_front'],r['cover_hi'],'palm',r['palm_contact'],'mind',r['mind_mm'],'breast',r['breast_in'],
          'trunk',r['trunk_mind_mm'],'elb',r['elbow_out_L'],r['elbow_out_R'],'score',round(r['score4']),flush=True)
    json.dump(rows,open('sweep2_v4.json','w'),indent=1)
rows.sort(key=lambda r:r['score4'])
for r in rows[:8]:
    print('TOP',{k:r.get(k) for k in ('hand_clip','contact','fingers_contact_ge1','fingers_contact_ge3','cover_front','cover_hi','palm_contact','kl','kr','med','curl','score4')})
    print(' per',{k:(v['contact'],v['inside']) for k,v in r['per'].items()},'c',r['dorsal_c_L'],r['dorsal_c_R'],'tips',r['tips'])
