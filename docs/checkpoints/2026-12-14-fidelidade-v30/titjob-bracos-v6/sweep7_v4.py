from build_v4 import *
import json,itertools
rows=[]
for pole,kzr,crR,thL in itertools.product(
    [(1,-0.55,0.05),(1,-0.85,0.20),(1.4,-0.25,-0.25),(0.7,-1.1,0.35)],
    (0.172,0.174),(0.0,0.10),(0.72,)):
    C={'f_index':0.10,'f_middle':0.05,'f_ring':(0.10,crR),'f_pinky':0.25}
    kl=(0.006,0.69,0.183); kr=(-0.014,0.63,kzr)
    d=build_v4(kl,kr,pole,medial=(0.25,0.25),back=(0,0),curls=C,
               thumbf=(thL,1.05),fan={'f_index':(30,15),'f_pinky':-10},twist=None,roll=(0.3,0.35))
    r=eval4('s7',d); r.update({'kl':kl,'kr':kr,'pole':pole,'crR':crR,'thL':thL}); rows.append(r)
    print(pole,kzr,crR,'clip',r['hand_clip'],'cont',r['contact'],r['fingers_contact_ge1'],r['fingers_contact_ge3'],
          'cover',r['cover_front'],r['cover_hi'],'palm',r['palm_contact'],'breast',r['breast_in'],'trunk',r['trunk_mind_mm'],
          'elb',r['elbow_out_L'],r['elbow_out_R'],'ang',r['angle_L'],r['angle_R'],'score',round(r['score4']),flush=True)
    print(' per',{k:(v['contact'],v['inside'],v['mind_mm']) for k,v in r['per'].items()},'elbpos',r['elbow_L'],r['elbow_R'],'wrist',r['wrist_L'],r['wrist_R'],flush=True)
    json.dump(rows,open('sweep7_v4.json','w'),indent=1)
