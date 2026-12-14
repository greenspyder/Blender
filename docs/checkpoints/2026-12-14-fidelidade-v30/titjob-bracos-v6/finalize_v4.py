from build_v4 import *
import json,hashlib,itertools
C={'f_index':0.10,'f_middle':0.05,'f_ring':0.10,'f_pinky':0.25}
def build(pole,faniL=30,thL=0.68,twist=(-45,45)):
    return build_v4((0.006,0.69,0.184),(-0.014,0.63,0.177),pole,medial=(0.45,0.45),back=(0,0),
        curls=C,thumbf=(thL,0.9),fan={'f_index':(faniL,15),'f_pinky':-10},twist=twist,roll=(0.3,0.35))
rows=[]
for faniL,thL,tw in itertools.product((24,30),(0.68,0.74),[None,(-45,45),(-30,30)]):
    d=build((1,-0.55,0.05),faniL,thL,tw); r=eval4('micro',d)
    r.update({'faniL':faniL,'thL':thL,'twist':tw}); rows.append(r)
    print(faniL,thL,tw,'clip',r['hand_clip'],'cont',r['contact'],r['fingers_contact_ge1'],r['fingers_contact_ge3'],
          'cover',r['cover_front'],r['cover_hi'],'breast',r['breast_in'],'trunk',r['trunk_mind_mm'],
          'elb',r['elbow_out_L'],r['elbow_out_R'],'score',round(r['score4']),flush=True)
    print(' per',{k:(v['contact'],v['inside']) for k,v in r['per'].items()},flush=True)
json.dump(rows,open('micro_v4.json','w'),indent=1)
