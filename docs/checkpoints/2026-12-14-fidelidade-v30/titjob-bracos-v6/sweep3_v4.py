from build_v4 import *
import json,itertools
rows=[]
C={'f_index':0.10,'f_middle':0.05,'f_ring':0.10,'f_pinky':0.25}
for roll,kzl,kzr,fanp in itertools.product((0.3,0.55),(0.175,0.182),(0.168,0.176),(0,15)):
    kl=(0.012,0.69,kzl); kr=(-0.014,0.63,kzr)
    d=build_v4(kl,kr,(1,-0.55,0.05),medial=(0.25,0.25),back=(0,0),curls=C,
               thumbf=(0.9,1.05),fan={'f_index':10,'f_pinky':fanp},twist=None,roll=(roll,roll))
    r=eval4('s3',d); r.update({'kl':kl,'kr':kr,'roll':roll,'fanp':fanp,'curls':C}); rows.append(r)
    print(roll,kzl,kzr,fanp,'clip',r['hand_clip'],'cont',r['contact'],r['fingers_contact_ge1'],r['fingers_contact_ge3'],
          'cover',r['cover_front'],r['cover_hi'],'palm',r['palm_contact'],'breast',r['breast_in'],'trunk',r['trunk_mind_mm'],
          'elb',r['elbow_out_L'],r['elbow_out_R'],'score',round(r['score4']),flush=True)
    print(' per',{k:(v['contact'],v['inside'],v['mind_mm']) for k,v in r['per'].items()},flush=True)
    json.dump(rows,open('sweep3_v4.json','w'),indent=1)
