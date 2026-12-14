import sys,json
sys.path.insert(0,'/home/hatch/workspace/scratch/corpo-unificado-v8-2026-12-14')
from glblib import *
import numpy as np
p='/home/hatch/workspace/scratch/corpo-unificado-v7-2026-12-14/proj/v7_unificado.glb'
c=Cage(p); js=c.js
for ni,n,pi,pr,m in c.meshes():
    if n.startswith(('body.010_breast_l_x','body.010_breast_r_x')) or 'pelve' in n or 'hair.' in n or n in('body.011',):
        pos=acc_data(js,c.bin,pr['attributes']['POSITION']).astype(float)
        print(n,pi,'verts',len(pos),'mat',js['materials'][pr['material']].get('name') if 'material' in pr else None,
          'bbox min',np.round(pos.min(0),3),'max',np.round(pos.max(0),3),
          'targets',m.get('extras',{}).get('targetNames'))
print('--- all node names mesh')
print(sorted(set(n for _,n,_,_,_ in c.meshes())))
print('--- mats pelve/hair/skin')
for i,m in enumerate(js['materials']):
    nm=m.get('name','')
    if any(k in nm for k in ('pelve','hair','skin','nipple','areola','bico')):
        print(i,nm,json.dumps(m)[:500])
# body.011 morph stats in chest / butt regions (rest)
for ni,n,pi,pr,m in c.meshes():
    if n!='body.011': continue
    pos=acc_data(js,c.bin,pr['attributes']['POSITION']).astype(float)
    names=m['extras']['targetNames']
    print('body011 bbox',pos.min(0),pos.max(0))
    for tname in names:
        t=pr['targets'][names.index(tname)]
        if 'POSITION' not in t: continue
        d=acc_data(js,c.bin,t['POSITION']).astype(float)
        mag=np.linalg.norm(d,axis=1)
        print(tname,'maxmm',round(mag.max()*1000,1),'n>5mm',int((mag>0.005).sum()),
              'centroid>5mm',np.round(pos[mag>0.005].mean(0),3) if (mag>0.005).any() else None)
    # butt profile: verts near x=0, y bins, min z (back is -z?)
    print('centerline back: y, minz(|x|<0.01), minz(0.07<|x|<0.13), maxz front center')
    for y0 in np.arange(0.75,1.26,0.05):
        sel=(np.abs(pos[:,1]-y0)<0.025)
        cen=sel&(np.abs(pos[:,0])<0.012); dome=sel&(np.abs(pos[:,0])>0.07)&(np.abs(pos[:,0])<0.14)
        if cen.sum() and dome.sum():
            print(round(y0,2),round(pos[cen,2].min(),3),round(pos[dome,2].min(),3),round(pos[cen,2].max(),3),int(cen.sum()),int(dome.sum()))
    print('chest: y, maxz center, maxz dome x .05-.12, width')
    for y0 in np.arange(1.15,1.56,0.05):
        sel=(np.abs(pos[:,1]-y0)<0.025)
        cen=sel&(np.abs(pos[:,0])<0.02); dome=sel&(np.abs(pos[:,0])>0.04)&(np.abs(pos[:,0])<0.13)
        if sel.sum():
            print(round(y0,2), round(pos[cen,2].max(),3) if cen.sum() else None,
                  round(pos[dome,2].max(),3) if dome.sum() else None, round(pos[sel,0].max()-pos[sel,0].min(),3))
