from build_v4 import *
import json,itertools
rows=[]
for fani,fanp,ciL,kx in itertools.product((15,30),(-10,-20),(0.1,0.35),(0.0,-0.006)):
    C={'f_index':(ciL,0.10),'f_middle':0.05,'f_ring':0.10,'f_pinky':0.25}
    kl=(0.012+kx,0.69,0.183); kr=(-0.014-kx,0.63,0.172)
    d=build_v4(kl,kr,(1,-0.55,0.05),medial=(0.25,0.25),back=(0,0),curls=C,
               thumbf=(0.8,1.05),fan={'f_index':fani,'f_pinky':fanp},twist=None,roll=(0.2,0.35))
    r=eval4('s5',d); r.update({'kl':kl,'kr':kr,'fani':fani,'fanp':fanp,'ciL':ciL,'kx':kx}); rows.append(r)
    print(fani,fanp,ciL,kx,'clip',r['hand_clip'],'cont',r['contact'],r['fingers_contact_ge1'],r['fingers_contact_ge3'],
          'cover',r['cover_front'],r['cover_hi'],'palm',r['palm_contact'],'score',round(r['score4']),flush=True)
    print(' per',{k:(v['contact'],v['inside'],v['mind_mm']) for k,v in r['per'].items()},flush=True)
    json.dump(rows,open('sweep5_v4.json','w'),indent=1)
