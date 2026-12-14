import numpy as np, json
from glblib import Cage, acc_data
from base_v import sim, dO, mwV
rest, idx = sim.rest, sim.idx
c = Cage('proj/cage_perna_p4.glb')
for ni,name,pi,prim,m in c.meshes():
    if name=='body.011': break
jn=c.joint_names
print('leg joints:',[n for n in jn if any(k in n for k in ('thigh','shin','foot','toe','AUX'))])
J=acc_data(c.js,c.bin,prim['attributes']['JOINTS_0']).astype(np.int64)
W=acc_data(c.js,c.bin,prim['attributes']['WEIGHTS_0']).astype(float)
names_t=m['extras']['targetNames']
morphs={names_t[i]:acc_data(c.js,c.bin,t['POSITION']).astype(float) for i,t in enumerate(prim['targets'])}
print('morphs perna:',[n for n in names_t if 'Perna' in n])
STACK=['protoD_groin','protoG_thigh','protoH_thigh2','protoI_thigh3','protoJ_thigh4','protoM_thigh6a','protoQ_thighslim','protoR_groinread','protoS_thighpose']
def shaped(stack=0.0,extra=None):
    mw=mwV()
    for k in STACK: mw[k]=mw.get(k,1)*stack
    mw['protoPerna_rotula']=1.0; mw['protoPerna_legfix']=0.0
    p=rest.copy()
    for k,w in mw.items():
        if w and k in morphs: p=p+w*morphs[k]
    if extra is not None: p=p+extra
    return p
REF=shaped()
sm=c.skin_mats(dO)
ph=np.concatenate([REF,np.ones((len(REF),1))],axis=1)
posed=np.einsum('nk,nkij,nj->ni',W,sm[J],ph)[:,:3]
dom0=sim.joints[np.arange(len(rest)),np.argmax(sim.weights,axis=1)]
domname0=np.array([jn[j] for j in dom0])
for pref in ('DEF-thigh','DEF-shin','DEF-foot','DEF-toe'):
    mk=np.array([d.startswith(pref) for d in domname0])
    print(pref,'n',mk.sum(),'rest y',np.round([rest[mk,1].min(),rest[mk,1].max()],3),
          'x',np.round([rest[mk,0].min(),rest[mk,0].max()],3),'z',np.round([rest[mk,2].min(),rest[mk,2].max()],3))
# rest cross-section L side by y band: width x, depth z, center
print('rest L bands y: n width depth cx cz')
for y0 in np.arange(0.0,1.05,0.05):
    mk=(rest[:,0]>0.01)&(rest[:,1]>=y0)&(rest[:,1]<y0+0.05)&(np.abs(rest[:,0])<0.25)
    if mk.sum()>5:
        print(f"{y0:.2f} n={mk.sum()} w={rest[mk,0].max()-rest[mk,0].min():.3f} d={rest[mk,2].max()-rest[mk,2].min():.3f} cx={rest[mk,0].mean():.3f} cz={rest[mk,2].mean():.3f} zmax={rest[mk,2].max():.3f} zmin={rest[mk,2].min():.3f}")
# posed shin/foot L: bbox, ankle/foot joint pos
for nm in ('DEF-shin.L','DEF-foot.L','DEF-toe.L','DEF-thigh.L','AUX-knee.L'):
    if nm in c.name2node:
        g=c.global_mats(dO); print('posed joint',nm,np.round(g[c.name2node[nm]][:3,3],3))
for pref in ('DEF-shin.L','DEF-foot.L','DEF-toe.L'):
    mk=domname0==pref
    print('posed',pref,'bbox min',np.round(posed[mk].min(0),3),'max',np.round(posed[mk].max(0),3))
# stretch by subregion
tri=idx.reshape(-1,3)
edges=np.unique(np.sort(np.vstack([tri[:,[0,1]],tri[:,[1,2]],tri[:,[2,0]]]),axis=1),axis=0)
rl=np.linalg.norm(REF[edges[:,0]]-REF[edges[:,1]],axis=1)
cl=np.linalg.norm(posed[edges[:,0]]-posed[edges[:,1]],axis=1); st=cl/np.maximum(rl,1e-9)
def reg(nm,mk):
    e=mk[edges[:,0]]&mk[edges[:,1]]; a=st[e]
    print(nm,'p95/p99/max',np.round([np.percentile(a,95),np.percentile(a,99),a.max()],3),'n>1.65',(a>1.65).sum(),'/',len(a))
for pref in ('DEF-thigh','DEF-shin','DEF-foot','DEF-toe'):
    reg(pref,np.array([d.startswith(pref) for d in domname0]))
reg('tornozelo y0.05-0.22 leg', (rest[:,1]>0.05)&(rest[:,1]<0.22)&np.array([d.startswith(('DEF-shin','DEF-foot')) for d in domname0]))
reg('canela y0.22-0.55', (rest[:,1]>0.22)&(rest[:,1]<0.55)&np.array([d.startswith('DEF-shin') for d in domname0]))
# thigh tail worst edges location
coxa=np.array([d.startswith('DEF-thigh') for d in domname0])
e=np.where(coxa[edges[:,0]]&coxa[edges[:,1]])[0]
worst=e[np.argsort(-st[e])[:15]]
for i in worst:
    a,b=edges[i]; print('tail edge st',round(float(st[i]),3),'rest mid',np.round((rest[a]+rest[b])/2,3),'dom',domname0[a],domname0[b])
# calf posed thickness: shin verts distance along posed shin axis? simple: posed bbox extents per rest-y band L
print('posed L shin bands (rest y): extents xyz')
shinL=domname0=='DEF-shin.L'
for y0 in np.arange(0.1,0.75,0.05):
    mk=shinL&(rest[:,1]>=y0)&(rest[:,1]<y0+0.05)
    if mk.sum()>5: print(f"{y0:.2f} n={mk.sum()} ext={np.round(posed[mk].max(0)-posed[mk].min(0),3)} cen={np.round(posed[mk].mean(0),3)}")
