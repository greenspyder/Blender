import json, numpy as np, os, sys
from scipy import sparse
def adj(edges,n):
 A=sparse.csr_matrix((np.ones(len(edges)),(edges[:,0],edges[:,1])),shape=(n,n))
 d=np.asarray(A.sum(1)).ravel(); d[d==0]=1; return sparse.diags(1/d)@A
def smooth(a,b,x):
 t=np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)
def vnorm(pos,tris):
 n=np.zeros_like(pos); a,b,c=pos[tris[:,0]],pos[tris[:,1]],pos[tris[:,2]]
 fn=np.cross(b-a,c-a)
 for k in range(3): np.add.at(n,tris[:,k],fn)
 return n/np.maximum(np.linalg.norm(n,axis=1,keepdims=True),1e-12)
pose,D,K,tag=sys.argv[1],int(sys.argv[2]),int(sys.argv[3]),sys.argv[4]
OUT="/home/hatch/workspace/scratch/nadegas-costura-v9-2026-12-14/out"
spec=json.load(open(f"{OUT}/spec_{pose}_d{D}.json"))
z=np.load(f"{OUT}/cache_{pose}.npz"); v,c,lat,post,up=z["v"],z["c"],z["lat"],z["post"],z["up"]
src=np.array(spec["src_ids"]); base=v[src]+np.array(spec["base_offsets"]); delta=np.array(spec["delta"]); openp=base+delta
tris=np.array(spec["tris_v9"]); total=len(base); n0=len(v)
total_old=n0+len(spec["split_verts"])+len(spec["strip_verts"])
rr=openp-c; x,y,zz=rr@lat,rr@up,rr@post
mask=(zz>0.02)&(np.abs(x)<0.15)&(y>-0.17)&(y<0.19)
w=np.where(np.arange(total)>=total_old,1.0,0.4)*mask*smooth(0.016,0.038,np.abs(x))*smooth(0.025,0.05,zz)
strip_ids=np.arange(n0+len(spec["split_verts"]),total_old); w[strip_ids]=0
chain_ids=set(spec["chain"])|set(n0+spec["split_verts"].index(ci) for ci in spec["chain"] if ci in spec["split_verts"])
w[list(chain_ids)]=0
e=np.unique(np.sort(np.vstack([tris[:,[0,1]],tris[:,[1,2]],tris[:,[2,0]]]),axis=1),axis=0)
el=np.linalg.norm(base[e[:,0]]-base[e[:,1]],axis=1); e=e[(el<0.045)&mask[e[:,0]]&mask[e[:,1]]]
A=adj(np.vstack([e,e[:,::-1]]),total)
orig=openp.copy(); sm=openp.copy()
for k in range(K):
 lam=0.5 if k%2==0 else -0.53
 sm=sm+lam*w[:,None]*(A@sm-sm)
# delta-mush parcial: restaura 25% do detalhe fora do flap
flap=np.exp(-(x/0.055)**2)*smooth(0.03,-0.01,y)
sm=sm+0.25*(1-flap)[:,None]*mask[:,None]*(orig-sm)
dmove=sm-orig; dn=np.linalg.norm(dmove,axis=1,keepdims=True)
sm=orig+dmove*np.minimum(1.0,0.0025/np.maximum(dn,1e-9))
sm[list(chain_ids)]=orig[list(chain_ids)]; sm[strip_ids]=orig[strip_ids]
# max_local regiao
ee=np.vstack([tris[:,[0,1]],tris[:,[1,2]],tris[:,[2,0]]])
l0=np.linalg.norm(base[ee[:,0]]-base[ee[:,1]],axis=1); l1=np.linalg.norm(sm[ee[:,0]]-sm[ee[:,1]],axis=1)
ratio=np.abs(l1-l0)/np.maximum(l0,1e-9); sel=mask[ee[:,0]]|mask[ee[:,1]]
print(tag,"max_local region",round(float(ratio[sel].max()),3),round(float(np.percentile(ratio[sel],95)),3),"move max mm",round(float(np.linalg.norm(sm-orig,axis=1).max())*1000,2))
# normais suaves + elipsoide
nb=vnorm(base,tris); no=vnorm(sm,tris)
for _ in range(8):
 avg=A@no; no[mask]=no[mask]+0.5*(avg[mask]-no[mask]); no/=np.maximum(np.linalg.norm(no,axis=1,keepdims=True),1e-12)
rx=(np.abs(x)-0.062)/0.072; ry=(y-0.005)/0.095; r=np.hypot(rx,ry)
dome_w=smooth(1.15,0.45,r)*smooth(0.012,0.030,np.abs(x))*smooth(0.02,0.06,zz)
core=dome_w>0.7; zc=float(np.median(zz[core])-0.085) if core.any() else 0.09
grad=np.stack([np.sign(x)*(np.abs(x)-0.062)/0.072**2,(y-0.005)/0.095**2,(zz-zc)/0.090**2],1)
grad/=np.maximum(np.linalg.norm(grad,axis=1,keepdims=True),1e-9)
n_ell=grad[:,0:1]*lat+grad[:,1:2]*up+grad[:,2:3]*post
bw=0.6*dome_w*np.maximum(no@post,0); no=no*(1-bw[:,None])+n_ell*bw[:,None]
no/=np.maximum(np.linalg.norm(no,axis=1,keepdims=True),1e-12)
spec["delta"]=(sm-base).round(6).tolist(); spec["normal_delta"]=(no-nb).round(6).tolist()
os.makedirs(f"{OUT}/{tag}",exist_ok=True)
json.dump(spec,open(f"{OUT}/{tag}/spec_{pose}_d{D}.json","w"))
print("written",tag)
