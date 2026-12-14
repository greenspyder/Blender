"""Proto P sobre O: cage_P20 = cage_O20 (split UV 37->0, thumbtuck, cap r20
preservados) + morphs protoP_indent4/underbulge2/medialchannel (canal/
indent/underbulge medial+inferior). Render usa P no lugar de indent3/
underbulge O. Volume b/b2/c, grip O1/O2, grointopo a/b sem decisao."""
from glblib import *
from harness import MW, maxlocal, Sim
from deltas_p import make_deltas
from explore_p import mw_of
import json, numpy as np

sim=Sim('proj/cage_O20.glb'); dO=json.load(open('proj/dicts/depoisO1.json'))
sm=sim.c.skin_mats(dO)
base,_=sim.posed(dO,mw_of())
deltas=make_deltas(sim.rest,base,sim.idx)
for name,dl in deltas.items():
    print(name,'disp max mm',round(float(np.linalg.norm(dl,axis=1).max()*1000),1),
          'verts>2mm',int((np.linalg.norm(dl,axis=1)>0.002).sum()),maxlocal(sim.rest,base+dl,sim.idx))
combo=base+sum(deltas.values())
print('combo P dose1 (dictO1,b2,grointopo_a)',maxlocal(sim.rest,combo,sim.idx))
np.savez('deltas_p.npz',**deltas)

c2=Cage('proj/cage_O20.glb')
for ni,name,pi,prim,m in c2.meshes():
    if name!='body.011': continue
    names=m['extras']['targetNames']
    for mname,dl in deltas.items():
        if mname in names: print('ja existe',mname); continue
        dr=c2.delta_to_rest(prim,sm,dl)
        ai=append_accessor(c2.js,c2.bin,dr.astype(np.float32),'VEC3')
        ni_=append_accessor(c2.js,c2.bin,np.zeros_like(dr,dtype=np.float32),'VEC3')
        prim.setdefault('targets',[]).append({'POSITION':ai,'NORMAL':ni_})
        names.append(mname)
        print(mname,'rest max mm',round(float(np.linalg.norm(dr,axis=1).max()*1000),1))
    print('targets',names[-6:])
save_glb('proj/cage_P20.glb',c2.js,c2.bin)
print('saved proj/cage_P20.glb (cap r20, split UV preservado)')
