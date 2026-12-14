from build_v4 import *
import json,itertools
rows=[]
C={'f_index':0.10,'f_middle':0.05,'f_ring':0.10,'f_pinky':0.25}
# maos mais baixas que v4a (punho fora do peito), R alta / L baixa empilhadas
for kyl,kyr,kzl,kzr in itertools.product((0.60,0.62),(0.65,0.67),(0.168,0.174),(0.172,0.178)):
    kl=(0.006,kyl,kzl); kr=(-0.014,kyr,kzr)
    d=build_v4(kl,kr,(1,-0.55,0.05),medial=(0.45,0.45),back=(0,0),curls=C,
               thumbf=(0.68,0.9),fan={'f_index':(24,15),'f_pinky':-10},twist=None,roll=(0.3,0.35))
    r=eval4('s12',d); r.update({'kl':kl,'kr':kr}); rows.append(r)
    print(kl,kr,'clip',r['hand_clip'],'cont',r['contact'],r['fingers_contact_ge1'],r['fingers_contact_ge3'],
          'cover',r['cover_front'],r['cover_hi'],'breast',r['breast_in'],'trunk',r['trunk_mind_mm'],
          'elb',r['elbow_out_L'],r['elbow_out_R'],'wrist',r['wrist_L'],r['wrist_R'],'score',round(r['score4']),flush=True)
    print(' per',{k:(v['contact'],v['inside'],v['mind_mm']) for k,v in r['per'].items()},flush=True)
    json.dump(rows,open('sweep12_v4.json','w'),indent=1)
