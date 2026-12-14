from build_v2 import *
import json
for name,path in [('O1','proj/dicts/depoisO1.json'),('OH','proj/dicts/depois_bracosOH.json'),('OJ','proj/dicts/depois_bracosOJ.json')]:
 d=json.load(open(path)); print(name)
 for s in 'LR':
  print(s,'sh',np.round(joint(d,f'DEF-upper_arm.{s}'),3),'el',np.round(joint(d,f'DEF-forearm.{s}'),3),'wr',np.round(joint(d,f'DEF-hand.{s}'),3))
  for f in ['f_index','f_middle','f_ring','f_pinky','thumb']:
   pts=[np.round(joint(d,f'DEF-{f}.0{i}.{s}'),3) for i in (1,2,3)]
   print(' ',f,pts)
  g=sim.c.global_mats(d)[sim.c.name2node[f'DEF-hand.{s}']][:3,:3]
  print('  hand axes cols',np.round(g/np.linalg.norm(g,axis=0),2).tolist())
print('pen prof y cx cz rx rz')
for y,p in zip(ys,prof):
 if 0.55<=y<=0.83: print(round(y,2),np.round(p,3))
