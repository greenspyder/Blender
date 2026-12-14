from glblib import *
import json, numpy as np, copy
from scipy.spatial import cKDTree

MW={'corr_breast_titjob_l':0.499467,'corr_breast_titjob_r':0.299708,'corr_torso_titjob':0.699323,
    'protoD_squeeze':1.0,'protoD_groin':1.0,'protoE_wrap':1.0}
PEN_POS=np.array([0.019,-0.592,0.513]); PEN_ROT=-24.0; PEN_SCALE=1.12

def pen_posed(path='proj/penis_hibana.glb',pos=PEN_POS,rot=PEN_ROT,scale=PEN_SCALE):
    js,binb=load_glb(path)
    th=np.deg2rad(rot); R=np.array([[1,0,0],[0,np.cos(th),-np.sin(th)],[0,np.sin(th),np.cos(th)]])
    sc=np.array(scale,float) if np.ndim(scale) else np.array([scale]*3,float)
    prims=[(R@(acc_data(js,binb,pr['attributes']['POSITION']).astype(float)*sc).T).T+pos
           for pr in js['meshes'][0]['primitives']]
    return prims

class Sim:
    def __init__(self,cage='proj/cage.glb'):
        self.c=Cage(cage)
        for ni,name,pi,prim,m in self.c.meshes():
            if name=='body.011':
                self.prim=dict(prim); self.prim['_names']=(m.get('extras') or {}).get('targetNames') or []
                self.rest,self.idx,self.joints,self.weights=self.c.prim_arrays(prim)
        self.jname={n:i for i,n in enumerate(self.c.joint_names)}
        # finger/hand vertex mask: dominant joint is DEF-f_*/DEF-thumb*/DEF-hand*
        dom=self.joints[np.arange(len(self.rest)),np.argmax(self.weights,axis=1)]
        self.dom=dom
        self.fing_mask=np.array([self.c.joint_names[j].startswith(('DEF-f_','DEF-thumb')) for j in dom])
        self.hand_mask=np.array([self.c.joint_names[j].startswith(('DEF-f_','DEF-thumb','DEF-hand')) for j in dom])
    def posed(self,dict_,mw=None):
        sm=self.c.skin_mats(dict_)
        return self.c.posed(self.prim,sm,mw or MW),sm
    def joint_pos(self,dict_,name):
        glob=self.c.global_mats(dict_)
        return glob[self.c.name2node[name]][:3,3]

def finger_report(sim,dict_,pen,label=''):
    p,_=sim.posed(dict_)
    tree=cKDTree(np.vstack(pen))
    f=p[sim.fing_mask]
    dist,_=tree.query(f)
    # inside approx: shaft ellipse per y band from pen prim0
    shaft=pen[0]
    inside=0; near=0
    for v in f:
        s=shaft[np.abs(shaft[:,1]-v[1])<0.02]
        if len(s)<20: continue
        cx,cz=s[:,0].mean(),s[:,2].mean()
        rx=max((s[:,0].max()-s[:,0].min())/2,1e-4); rz=max((s[:,2].max()-s[:,2].min())/2,1e-4)
        e=((v[0]-cx)/rx)**2+((v[2]-cz)/rz)**2
        if e<0.85: inside+=1
        if e<1.6: near+=1
    print(f"{label} fingverts={len(f)} dist_to_pen min{dist.min()*1000:.1f}mm p10{np.percentile(dist,10)*1000:.1f} "
          f"inside_ellipse={inside} near={near} fingbbox y[{f[:,1].min():.3f},{f[:,1].max():.3f}] z[{f[:,2].min():.3f},{f[:,2].max():.3f}] x[{f[:,0].min():.3f},{f[:,0].max():.3f}]")
    for side in 'LR':
        tips=[]
        for fn in ['f_index','f_middle','f_ring','f_pinky','thumb']:
            tips.append(tuple(np.round(sim.joint_pos(dict_,f'DEF-{fn}.03.{side}'),3)))
        print(f"  {side} tips.03 {tips} hand {np.round(sim.joint_pos(dict_,f'DEF-hand.{side}'),3)}")
    return p

def maxlocal(rest,posed,idx):
    tris=idx.reshape(-1,3)
    edges=np.unique(np.sort(np.vstack([tris[:,[0,1]],tris[:,[1,2]],tris[:,[2,0]]]),axis=1),axis=0)
    rl=np.linalg.norm(rest[edges[:,0]]-rest[edges[:,1]],axis=1)
    cl=np.linalg.norm(posed[edges[:,0]]-posed[edges[:,1]],axis=1); ratio=cl/np.maximum(rl,1e-9)
    leg=(rest[edges[:,0],1]<1.12)&(rest[edges[:,1],1]<1.12); torso=~leg
    return (f"glob{ratio.max():.3f}/{np.percentile(ratio,99):.3f} "
            f"leg{ratio[leg].max():.3f}/{np.percentile(ratio,99):.3f} "
            f"torso{ratio[torso].max():.3f}/{np.percentile(ratio[torso],99):.3f}")

def quat_mul(a,b):
    x1,y1,z1,w1=a; x2,y2,z2,w2=b
    return np.array([w1*x2+x1*w2+y1*z2-z1*y2, w1*y2-x1*z2+y1*w2+z1*x2,
                     w1*z2+x1*y2-y1*x2+z1*w2, w1*w2-x1*x2-y1*y2-z1*z2])
def quat_pow(q,f):
    q=np.array(q,float); q/=np.linalg.norm(q)
    if q[3]<0: q=-q
    ang=2*np.arccos(np.clip(q[3],-1,1)); s=np.sqrt(max(1-q[3]**2,0))
    if s<1e-8: return np.array([0,0,0,1.0])
    axis=q[:3]/s; a=ang*f/2
    return np.array([*(axis*np.sin(a)),np.cos(a)])
def axis_quat(axis,deg):
    a=np.array(axis,float); a/=np.linalg.norm(a); t=np.deg2rad(deg)/2
    return np.array([*(a*np.sin(t)),np.cos(t)])
