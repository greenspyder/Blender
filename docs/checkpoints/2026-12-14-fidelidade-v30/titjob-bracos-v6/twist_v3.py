from build_v3 import *
import json
C={'f_index':0.55,'f_middle':0.57,'f_ring':0.53,'f_pinky':0.4}
def build(pole):
    return build_target_fast((0.018,0.618,0.168),(-0.02,0.612,0.172),pole,medial=0.9,back=0.45,curls=C,thumbf=(0.8,0.9),tilt=0.15)
def twist(d,phi_l,phi_r):
    d=copy.deepcopy(d)
    for side,phi in [('L',phi_l),('R',phi_r)]:
        E=joint(d,f'DEF-forearm.{side}'); W=joint(d,f'DEF-hand.{side}')
        axis=(W-E)/np.linalg.norm(W-E)
        R=axis_rot(axis,phi)
        d=apply_world_rot(d,f'DEF-forearm.{side}',R)
        d=apply_world_rot(d,f'DEF-hand.{side}',R.T)
    return d
d0v=build((1,-0.55,0.05))
for phi in range(-90,91,15):
    d=twist(d0v,phi,-phi)
    m=metrics('tw',d); r=eval_fast('tw',d)
    print('phi',phi,'maxloc',m['max_local'],'clip',r['clip'],'cont',r['contact'],'trunk',r['trunk_mind_mm'],'breast',r['breast_in'],flush=True)
