#!/usr/bin/env python3
"""Diagnostico v22: fan/helper REAL no rig (8 ossos DEF-fan-hip[-001]-lat/med
L/R, pesos repintados JOINTS_1/WEIGHTS_1 8 influencias, gate folha+juncao
suavizado laplaciano 15 it, f=0,5 do peso thigh/thigh.001, t lat0,65/med0,4
slerp rigido DEF-ass<->segmento, ativacao por flexao da coxa 5-60deg) sobre
pa/pb v20, substituindo o fan SIMULADO v21 (morph). Dose PSD v7 inalterada
Q26 aberta, f nao sobe (v21 ass0,5/ride0,7/amazon0,7 -> estatico 0,5),
dome-fit nao repetido. Variantes rejeitadas medidas: fan unico/segmento,
gate sm6, t0,5 unico, sacrificio de slot 4 influencias (base/max_local
explodem), slerp polar com escala (ass alarga).
PIVO Lucas 2026-12-15 05:55: tras le superficie reta unica, sem divisao
L/R; largura/flare/jratio/max_local mediam silhueta/juncao, NAO perfil
transversal/sulco (metrica errada p/ alvo). Novo alvo: duas bandas redondas
separadas pelo sulco de tras. Helper-domo por banda (morph novo
helper_domo_bandas_v22: geometria ao longo da normal rest A=20mm, dois domos
|x|=90mm, sulco protegido) + normal radial por banda (Normal Edit radial
https://docs.blender.org/manual/en/2.80/modeling/modifiers/modify/normal_edit.html)
+ AO estreito COLOR_0 no sulco (sigma18mm, -35% centro). Comparador tras:
perfil transversal profundidade picos-vale + contraste sulco no render.
Pesquisa: fan bones metade pelvis/coxa + helper bloqueia peso da coxa
https://blenderartists.org/t/how-do-you-create-a-leg-that-blends-smoothly-with-the-torso-when-it-moves/1381835
fan simples de-rotacao 5-30deg pesos compartilhados na junta
https://blenderartists.org/t/best-way-to-rig-support-bones-for-two-intersections-knee-elbow/1160630?page=3
helper pelvis ativacao mapeada por rotacao da coxa
https://tubegist.com/summary/7_3i_FXzyzs
glTF skin/joints/IBM https://github.khronos.org/glTF-Tutorials/gltfTutorial/gltfTutorial_020_Skins.html
JOINTS_1 8 influencias Godot 4.x le https://bitsoulhosting.com/marketplace/blog/gltf-4-bone-weight-limit-squashed-rig-fix
Validacao SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do video ou declarar sem equivalente direto; print isolado nao basta; portao `max_local`; Lucas/PC/S25 portao final."""
import json, struct, hashlib
import numpy as np
from pathlib import Path
BASE = Path(__file__).resolve().parent
V10 = Path.home()/"workspace/scratch/nadegas-pose-deformacao-v20-2026-12-14/proj"  # origem v20 (nome herdado)
EXP = {"ctrl":"858677a3c1971e2ccdc3a8ecb7955e21e477cfc26e487ec87bcfbda841e01376",
 "pa":"766180ec2e53adecd0f85a12f5bd84407f72da6dafc1010f9763e5c6c77730bf",
 "pb":"7cb091b82d83458ac8e3852e8beb8ab2b26a384d675879565a5af8fd313e8c3b"}
CORR = {"ass":"corr_hip_flex_ass","ride":"corr_hip_flex_ride","amazon":"corr_hip_flex_amazon_v7"}
BASE_W = {"corr_breast_titjob_l":0.0122,"corr_breast_titjob_r":0.0078,
 "helper_domo_nadegas":1.0,"protoV3_volume":1.0,"protoV6_sulco":1.0,
 "corr_hip_flex_ass":0.00047154149519504,"corr_hip_flex_ride":0.0,
 "corr_hip_flex_amazon_v7":0.0}
POSE_W = {"base":BASE_W,
 "ass":{**BASE_W,"corr_hip_flex_ass":1.0,"corr_breast_titjob_r":0.089},
 "ride":{**BASE_W,"corr_hip_flex_ride":1.0,"corr_torso_titjob":0.0822},
 "amazon":{**BASE_W,"corr_hip_flex_amazon_v7":1.0}}

def parse(d):
    ln=struct.unpack('<I',d[12:16])[0]; g=json.loads(d[20:20+ln]); off=20+ln
    bln=struct.unpack('<I',d[off:off+4])[0]
    return g, d[off+8:off+8+bln]  # bytes: frombuffer sem copiar o binario
def acc(g,binb,i):
    a=g['accessors'][i]; bv=g['bufferViews'][a['bufferView']]
    dt={5126:'f4',5123:'u2',5125:'u4',5121:'u1'}[a['componentType']]
    n={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4,'MAT4':16}[a['type']]
    return np.frombuffer(binb,dtype=dt,count=a['count']*n,
        offset=bv.get('byteOffset',0)+a.get('byteOffset',0)).reshape(a['count'],n).copy()
def acc_off(g,i):
    a=g['accessors'][i]; bv=g['bufferViews'][a['bufferView']]
    return bv.get('byteOffset',0)+a.get('byteOffset',0), a['count']*3*4
def node_mat(n):
    if 'matrix' in n: return np.array(n['matrix']).reshape(4,4).T
    M=np.eye(4); t=n.get('translation',[0,0,0]); q=n.get('rotation',[0,0,0,1]); s=n.get('scale',[1,1,1])
    x,y,z,w=q
    R=np.array([[1-2*(y*y+z*z),2*(x*y-z*w),2*(x*z+y*w)],
                [2*(x*y+z*w),1-2*(x*x+z*z),2*(y*z-x*w)],
                [2*(x*z-y*w),2*(y*z+x*w),1-2*(x*x+y*y)]])
    M[:3,:3]=R@np.diag(s); M[:3,3]=t; return M
def quat_mat(q):
    x,y,z,w=q; M=np.eye(4)
    M[:3,:3]=np.array([[1-2*(y*y+z*z),2*(x*y-z*w),2*(x*z+y*w)],
                       [2*(x*y+z*w),1-2*(x*x+z*z),2*(y*z-x*w)],
                       [2*(x*z-y*w),2*(y*z+x*w),1-2*(x*x+y*y)]])
    return M

CTRL=Path.home()/"workspace/scratch/nadegas-pose-deformacao-v10-2026-12-14/proj/ctrl.glb"
assert hashlib.sha256(CTRL.read_bytes()).hexdigest()==EXP["ctrl"]
for _c in ("pa","pb"):
    assert hashlib.sha256((V10/f"{_c}.glb").read_bytes()).hexdigest()==EXP[_c],_c
G0,BIN0=parse(CTRL.read_bytes())
PAR={}
for i,n in enumerate(G0['nodes']):
    for c in n.get('children',[]): PAR[c]=i
REST_LOCAL=[node_mat(n) for n in G0['nodes']]
SKIN=G0['skins'][0]; JOINTS=SKIN['joints']
IBM=acc(G0,BIN0,SKIN['inverseBindMatrices']).reshape(-1,4,4).transpose(0,2,1)
NJ=len(JOINTS); NNAMES=[n.get('name') for n in G0['nodes']]
def globals_pose(pose):
    dd=json.loads((BASE/f"proj/dicts931/{pose}.json").read_text()); G=[None]*len(G0['nodes'])
    def comp(i):
        if G[i] is not None: return G[i]
        name=NNAMES[i]; local=REST_LOCAL[i]
        if name in dd:
            e=dd[name]; P=quat_mat(e['rot']); P[:3,:3]=P[:3,:3]@np.diag(e['scale']); P[:3,3]=e['pos']; local=P
        G[i]=comp(PAR[i])@local if i in PAR else local; return G[i]
    for i in range(len(G0['nodes'])): comp(i)
    return G
GLOBALS={pose:globals_pose(pose) for pose in ("base","ass","ride","amazon")}
SKINM={pose:np.stack([GLOBALS[pose][JOINTS[k]]@IBM[k] for k in range(NJ)]) for pose in GLOBALS}
def bone_pos(pose,name): return GLOBALS[pose][NNAMES.index(name)][:3,3]
def frame(pose):
    lat=bone_pos(pose,"DEF-thigh.L")-bone_pos(pose,"DEF-thigh.R"); lat/=np.linalg.norm(lat)
    post=GLOBALS[pose][NNAMES.index("DEF-spine")][:3,2].copy(); post/=np.linalg.norm(post)
    if pose=="amazon": post=-post  # mesma convencao do render v10/v11
    up=np.array([0.,1.,0.])
    dir_r=post+0.15*up; dir_r/=np.linalg.norm(dir_r)
    right_r=np.cross(up,dir_r); right_r/=np.linalg.norm(right_r); up_r=np.cross(dir_r,right_r)
    right_p=np.cross(up,lat); right_p/=np.linalg.norm(right_p); up_p=np.cross(lat,right_p)
    return {"lat":lat,"post":post,"right_rear":right_r,"up_rear":up_r,
            "right_profile":right_p,"up_profile":up_p}
FRAMES={pose:frame(pose) for pose in GLOBALS}
def skin_pts(skinM,pts,J,W):
    ph=np.concatenate([pts,np.ones((len(pts),1))],1); out=np.zeros((len(pts),3))
    for a in range(4): out+=W[:,a,None]*np.einsum('nij,nj->ni',skinM[J[:,a]],ph)[:,:3]
    return out
def skin_A(skinM,J,W):
    A=np.zeros((len(J),3,3))
    for a in range(4): A+=W[:,a,None,None]*skinM[J[:,a]][:,:3,:3]
    return A
def ss(x):
    x=np.clip(x,0,1); return x*x*(3-2*x)
def mask_of(p):
    post=ss((-p[:,2]-0.01)/0.05)*ss((p[:,1]-0.72)/0.10)*ss((1.28-p[:,1])/0.10)*ss((0.26-np.abs(p[:,0]))/0.06)
    lat=ss((np.abs(p[:,0])-0.10)/0.05)*ss((0.26-np.abs(p[:,0]))/0.06)*ss((p[:,1]-0.78)/0.10)*ss((1.30-p[:,1])/0.10)*ss((0.03-p[:,2])/0.06)
    return np.maximum(post,0.8*lat)*ss((np.abs(p[:,0])-0.008)/0.02)
def sheet_of(p,mask):
    # folha lateral/inferior do flare: lateral + baixa, sulco ja protegido na mascara
    return mask*ss((np.abs(p[:,0])-0.045)/0.055)*ss((1.16-p[:,1])/0.12)  # v13 folha expandida
def core_of(p,mask):
    return mask*ss((np.abs(p[:,0])-0.02)/0.03)*ss((0.13-np.abs(p[:,0]))/0.04)*ss((p[:,1]-0.92)/0.08)*ss((1.24-p[:,1])/0.08)*ss((-p[:,2]-0.02)/0.04)
def edges_of(idx):
    return np.unique(np.sort(np.concatenate([idx[:,[0,1]],idx[:,[1,2]],idx[:,[2,0]]]),axis=1),axis=0)
def nbr_setup(idx,n):
    e=edges_of(idx); src=np.concatenate([e[:,0],e[:,1]]); dst=np.concatenate([e[:,1],e[:,0]])
    return e,src,dst,np.bincount(src,minlength=n)
def nbr_avg(x,src,dst,cnt):
    n=len(x)
    return np.stack([np.bincount(src,weights=x[dst,c],minlength=n) for c in range(3)],axis=1)/np.maximum(cnt,1)[:,None]
def max_local(pos,disp,idx):
    e=np.concatenate([idx[:,[0,1]],idx[:,[1,2]],idx[:,[2,0]]])
    el=np.linalg.norm(pos[e[:,0]]-pos[e[:,1]],axis=1); dl=np.linalg.norm(disp[e[:,0]]-disp[e[:,1]],axis=1)
    r=dl[el>1e-6]/el[el>1e-6]
    return float(np.percentile(r,95)),float(r.max()),int((el>1e-6).sum())
def hull_area(pts2):
    pts=sorted(set(map(tuple,np.round(pts2,6))))
    if len(pts)<3: return 0.0
    def cross(o,a,b): return (a[0]-o[0])*(b[1]-o[1])-(a[1]-o[1])*(b[0]-o[0])
    lower=[]
    for p in pts:
        while len(lower)>=2 and cross(lower[-2],lower[-1],p)<=0: lower.pop()
        lower.append(p)
    upper=[]
    for p in reversed(pts):
        while len(upper)>=2 and cross(upper[-2],upper[-1],p)<=0: upper.pop()
        upper.append(p)
    hull=lower[:-1]+upper[:-1]
    return abs(sum(hull[i][0]*hull[(i+1)%len(hull)][1]-hull[(i+1)%len(hull)][0]*hull[i][1]
                   for i in range(len(hull))))/2
def extent(v): return float((np.percentile(v,99)-np.percentile(v,1))*1000)
def silhouette(p_rest,posed,idx,mask,pose):
    fr=FRAMES[pose]; m=mask>0.5; q=posed[m]
    sheet=sheet_of(p_rest,mask); core=core_of(p_rest,mask)
    centers={}
    for side,sgn in (("l",1),("r",-1)):
        sel=(core>0.3)&(np.sign(p_rest[:,0])==sgn)
        centers[side]=posed[sel].mean(0) if sel.sum() else posed[m].mean(0)
    # flare radial tangencial (plano perpendicular ao posterior) folha->centro do lado
    rad=[]
    for side,sgn in (("l",1),("r",-1)):
        sel=(sheet>0.5)&(np.sign(p_rest[:,0])==sgn)
        if sel.sum():
            rel=posed[sel]-centers[side]; rel=rel-np.outer(rel@fr["post"],fr["post"])
            rad.append(np.linalg.norm(rel,axis=1))
    rad=np.concatenate(rad) if rad else np.zeros(1)
    e,src,dst,cnt=nbr_setup(idx,len(p_rest))
    rl=np.linalg.norm(p_rest[e[:,0]]-p_rest[e[:,1]],axis=1)
    pl=np.linalg.norm(posed[e[:,0]]-posed[e[:,1]],axis=1); ratio=pl/np.maximum(rl,1e-9)
    mid=p_rest[e].mean(1); reg=(np.abs(mid[:,0])<0.25)&(mid[:,1]>0.70)&(mid[:,1]<1.25)
    rough=np.linalg.norm(posed-nbr_avg(posed,src,dst,cnt),axis=1)
    tri_m=mask[idx].min(1)>0.3
    area=0.5*np.linalg.norm(np.cross(posed[idx[tri_m,1]]-posed[idx[tri_m,0]],
                                     posed[idx[tri_m,2]]-posed[idx[tri_m,0]]),axis=1).sum()
    area_rest=0.5*np.linalg.norm(np.cross(p_rest[idx[tri_m,1]]-p_rest[idx[tri_m,0]],
                                     p_rest[idx[tri_m,2]]-p_rest[idx[tri_m,0]]),axis=1).sum()
    return {"rear_largura_p1p99_mm":round(extent(q@fr["right_rear"]),1),
      "rear_altura_p1p99_mm":round(extent(q@fr["up_rear"]),1),
      "rear_hull_cm2":round(hull_area(np.stack([q@fr["right_rear"],q@fr["up_rear"]],1))*1e4,1),
      "profile_profundidade_p1p99_mm":round(extent(q@fr["right_profile"]),1),
      "profile_altura_p1p99_mm":round(extent(q@fr["up_profile"]),1),
      "profile_hull_cm2":round(hull_area(np.stack([q@fr["right_profile"],q@fr["up_profile"]],1))*1e4,1),
      "flare_radial_p50_mm":round(float(np.percentile(rad,50)*1000),1),
      "flare_radial_p95_mm":round(float(np.percentile(rad,95)*1000),1),
      "area_mascara_cm2":round(float(area*1e4),1),
      "area_mascara_sobre_rest":round(float(area/max(area_rest,1e-12)),3),
      "profundidade_nucleo_mm":round(float((posed[core>0.5]@fr["post"]).mean()*1000),1),
      "ratio_p95":round(float(np.percentile(ratio[reg],95)),3),
      "ratio_p99":round(float(np.percentile(ratio[reg],99)),3),
      "posed_len_max_mm":round(float(pl[reg].max()*1000),1),
      "rugosidade_mascara_p95_mm":round(float(np.percentile(rough[m],95)*1000),2),
      "centros_domo":{k:[round(float(x),3) for x in v] for k,v in centers.items()}}
def sheet_pose(p,mask,pose):
    if pose=="ass":  # v16 folha expandida forte
        return sheet_of(p,mask)
    if pose=="ride":  # folha medial entre coxas + expandida fraca
        medial=mask*ss((0.15-np.abs(p[:,0]))/0.06)*ss((1.06-p[:,1])/0.12)*ss((np.abs(p[:,0])-0.008)/0.02)
        return np.maximum(medial,0.5*sheet_of(p,mask))
    return sheet_of(p,mask)
def gather_disp(p_rest,posed,mask,pose,alpha,cap,beta):
    fr=FRAMES[pose]; sheet=sheet_pose(p_rest,mask,pose); core=core_of(p_rest,mask)
    d=np.zeros_like(posed)
    for sgn in (1,-1):
        sel=(core>0.3)&(np.sign(p_rest[:,0])==sgn)
        center=posed[sel].mean(0) if sel.sum() else posed.mean(0)
        side=np.sign(p_rest[:,0])==sgn
        d[side]=(sheet[side]*alpha)[:,None]*(center-posed[side])
    d=d-np.outer(d@fr["post"],fr["post"])  # tangencial: nao afunda (nunca cratera)
    mag=np.linalg.norm(d,axis=1); d*=np.minimum(1.0,cap/np.maximum(mag,1e-12))[:,None]
    idx_cache=gather_disp.cache
    key=id(p_rest)
    if key not in idx_cache: idx_cache[key]=None
    return d,sheet,core
gather_disp.cache={}
def smooth_disp(d,mask,src,dst,cnt,iters=8,k=0.35):
    for _ in range(iters):
        d=d+(mask*k)[:,None]*(nbr_avg(d,src,dst,cnt)-d)
    return d
def candidate_a(p_rest,posed,idx,mask,pose,alpha,cap,beta):
    fr=FRAMES[pose]; e,src,dst,cnt=nbr_setup(idx,len(p_rest))
    if mask.max()<0.05: return np.zeros_like(posed)  # prim sem regiao: delta 0 exato
    d,sheet,core=gather_disp(p_rest,posed,mask,pose,alpha,cap,beta)
    mg=float(np.linalg.norm(d,axis=1)[sheet>0.5].mean()) if (sheet>0.5).any() else 0.0
    d=d+(core*beta*mg)[:,None]*fr["post"][None,:]  # volume: nucleo p/ posterior
    d=smooth_disp(d,mask,src,dst,cnt)
    mag=np.linalg.norm(d,axis=1); d*=np.minimum(1.0,(cap*1.15)/np.maximum(mag,1e-12))[:,None]
    d[np.abs(p_rest[:,0])<0.008]=0.0  # sulco protegido, explicito
    return d
def sphere_fit(pts):
    A=np.concatenate([2*pts,np.ones((len(pts),1))],1); b=(pts**2).sum(1)
    sol,*_=np.linalg.lstsq(A,b,rcond=None); c=sol[:3]; r=np.sqrt(max(sol[3]+(c**2).sum(),1e-9))
    return c,float(r)
def candidate_b_normals(p_rest,n_rest,mask,gamma):
    n_new=n_rest.copy(); info={}
    for side,sgn in (("l",1),("r",-1)):
        sel=(mask>0.3)&(np.sign(p_rest[:,0])==sgn)
        c,r=sphere_fit(p_rest[sel]); info[side]={"centro_rest":[round(float(x),3) for x in c],
            "raio_mm":round(r*1000,1),"verts":int(sel.sum())}
        sph=p_rest-c; sph/=np.maximum(np.linalg.norm(sph,axis=1,keepdims=True),1e-12)
        w=(mask*gamma)[:,None]*(np.sign(p_rest[:,0])==sgn)[:,None]
        blended=n_rest*(1-w)+sph*w
        blended/=np.maximum(np.linalg.norm(blended,axis=1,keepdims=True),1e-12)
        n_new=np.where((np.sign(p_rest[:,0])==sgn)[:,None],blended,n_new)
    return n_new,info
def load_prim0(code):
    g,binb=parse((V10/f"{code}.glb").read_bytes())
    names=list(g['meshes'][3]['extras']['targetNames']); pr=g['meshes'][3]['primitives'][0]
    p=acc(g,binb,pr['attributes']['POSITION']).astype(np.float64)
    n=acc(g,binb,pr['attributes']['NORMAL']).astype(np.float64)
    J=acc(g,binb,pr['attributes']['JOINTS_0']).astype(int)
    W=acc(g,binb,pr['attributes']['WEIGHTS_0']).astype(np.float64)
    idx=acc(g,binb,pr['indices']).ravel().reshape(-1,3)
    morphs={nm:acc(g,binb,pr['targets'][names.index(nm)]['POSITION']).astype(np.float64)
            for nm in names if names.index(nm)<len(pr['targets'])}
    target_attrs={nm:sorted(pr['targets'][names.index(nm)].keys()) for nm in
                  ("corr_hip_flex_ass","corr_hip_flex_ride","corr_hip_flex_amazon_v7",
                   "protoV3_volume","helper_domo_titjob","protoV6_sulco")}
    return g,names,p,n,J,W,idx,morphs,target_attrs
def rest_of(p,morphs,pose,extra=None):
    rest=p.copy()
    for nm,wt in POSE_W[pose].items():
        if nm in morphs: rest=rest+morphs[nm]*wt
    if extra is not None: rest=rest+extra
    return rest


JOINT_NAMES=[NNAMES[JOINTS[k]] for k in range(NJ)]
def weight_of(J,W,names):
    w=np.zeros(len(J))
    for nm in names:
        if nm in JOINT_NAMES:
            k=JOINT_NAMES.index(nm); w+=W[np.arange(len(J)),np.argmax(J==k,axis=1)]*((J==k).any(1))
    return w
def junction_of(p,J,W,mask):
    """Juncao quadril/coxa: banda lateral/anterior fora do domo posterior,
    onde pelvis/ass e thigh dividem peso (blend de skinning = onde a folha
    triangular estica, arestas ratio~5 em ass). Sulco e nucleo protegidos."""
    w_thigh=weight_of(J,W,["DEF-thigh.L","DEF-thigh.R","DEF-thigh.L.001","DEF-thigh.R.001"])
    w_pelvis=weight_of(J,W,["DEF-pelvis.L","DEF-pelvis.R","DEF-ass.L","DEF-ass.R","DEF-spine","DEF-spine.001"])
    blend=np.clip(4.0*np.minimum(w_thigh,w_pelvis),0,1)
    band=(ss((np.abs(p[:,0])-0.09)/0.05)*ss((0.28-np.abs(p[:,0]))/0.05)
          *ss((p[:,1]-0.76)/0.10)*ss((1.28-p[:,1])/0.10)
          *ss((0.11-p[:,2])/0.06)*ss((p[:,2]+0.07)/0.05))
    core=core_of(p,mask)
    j=band*(0.35+0.65*blend)*(1.0-ss((core-0.15)/0.2))
    j[np.abs(p[:,0])<0.02]=0.0
    return j,w_thigh,w_pelvis,blend
def _finish_junction(p_rest,d,idx,mask,J,W,pose,cap):
    fr=FRAMES[pose]; e,src,dst,cnt=nbr_setup(idx,len(p_rest))
    junc,_,_,_=junction_of(p_rest,J,W,mask)
    d=d-np.outer(d@fr["post"],fr["post"])  # tangencial: nunca cratera
    mag=np.linalg.norm(d,axis=1); d*=np.minimum(1.0,cap/np.maximum(mag,1e-12))[:,None]
    d=smooth_disp(d,junc,src,dst,cnt,iters=6)
    d*=(0.2+0.8*junc)[:,None]  # gate: fora da juncao so 20% (max_local)
    d=d-np.outer(d@fr["post"],fr["post"])
    mag=np.linalg.norm(d,axis=1); d*=np.minimum(1.0,(cap*1.15)/np.maximum(mag,1e-12))[:,None]
    d[np.abs(p_rest[:,0])<0.008]=0.0  # sulco protegido
    return d
def candidate_junction(p_rest,posed,idx,mask,J,W,pose,lam=0.7,iters=20,cap=0.04,mode="lap_hip"):
    """PIVOT v18: corretivo intermediario de direcao na juncao quadril/coxa.
    Laplaciano pose-space (encurta triangulos esticados do blend
    pelvis/thigh) + puxada da juncao p/ o pivo do quadril (DEF-thigh,
    direcao helper: vertice de juncao acompanha o pivo em vez de ficar
    preso entre pelvis e coxa). Tangencial ao posterior, sulco/nucleo 0."""
    e,src,dst,cnt=nbr_setup(idx,len(p_rest))
    junc,_,_,_=junction_of(p_rest,J,W,mask)
    if junc.max()<0.05: return np.zeros_like(posed)
    d=np.zeros_like(posed)
    if mode in ("lap","lap_hip"):
        q=posed.copy()
        for _ in range(iters):
            q=q+(junc*lam)[:,None]*(nbr_avg(q,src,dst,cnt)-q)
        d=d+_finish_junction(p_rest,q-posed,idx,mask,J,W,pose,0.035)
    if mode in ("hip","lap_hip"):
        alpha=0.15 if mode=="lap_hip" else 0.25
        dh=np.zeros_like(posed)
        for sgn in (1,-1):
            center=bone_pos(pose,"DEF-thigh.L" if sgn>0 else "DEF-thigh.R")
            side=np.sign(p_rest[:,0])==sgn
            dh[side]=(junc[side]*alpha)[:,None]*(center-posed[side])
        d=d+_finish_junction(p_rest,dh,idx,mask,J,W,pose,0.035)
    return _finish_junction(p_rest,d,idx,mask,J,W,pose,cap)

def candidate_two_dir(p_rest,posed,idx,mask,J,W,pose,a_pivot=0.15,b_along=0.01,cap=0.04):
    """v19 ESCOLHIDO (medido vs pesos): corretivo intermediario DUAS direcoes
    na juncao quadril/coxa: (1) puxada ao pivo DEF-thigh (helper, vertice
    acompanha o pivo) + (2) deslocamento ao longo do eixo da coxa
    DEF-thigh->DEF-shin (alinha a folha triangular com a coxa em vez de
    deixa-la como saia lateral). Tangencial ao posterior (componente
    posterior 0, nunca cratera), sulco/nucleo protegidos, gate fora da
    juncao. Delta rest nos corr_hip_flex_* (dose PSD v7 inalterada)."""
    junc,_,_,_=junction_of(p_rest,J,W,mask)
    if junc.max()<0.05: return np.zeros_like(posed)
    d=np.zeros_like(posed)
    for sgn,side in ((1,"L"),(-1,"R")):
        pivot=bone_pos(pose,f"DEF-thigh.{side}"); shin=bone_pos(pose,f"DEF-shin.{side}")
        tdir=shin-pivot; tdir/=max(np.linalg.norm(tdir),1e-9)
        sel=np.sign(p_rest[:,0])==sgn
        d[sel]+=(junc[sel]*a_pivot)[:,None]*(pivot-posed[sel])
        d[sel]+=(junc[sel]*b_along)[:,None]*tdir[None,:]
    return _finish_junction(p_rest,d,idx,mask,J,W,pose,cap)
def candidate_domefit(p_rest,posed,idx,mask,J,W,pose,alpha=0.8,cap=0.05,scale_r=1.1,two_sided=False):
    """v20 DOME-FIT pose-space: alvo de silhueta = elipsoide por lado ajustado
    (centro do nucleo core, raios p95 nos eixos right_rear/up_rear/post dos
    verts da mascara do lado, x scale_r). Vertices folha+juncao FORA do alvo
    (q>1) recolhem alpha*gate em direcao a superficie do elipsoide; dentro
    (q<0.85, so two_sided) empurram p/ q=0.9 (volume). Tangencial ao
    posterior (componente posterior 0, nunca cratera), sulco/nucleo
    protegidos, gate fora da uniao folha+juncao. Delta rest nos
    corr_hip_flex_* (dose PSD v7 inalterada)."""
    fr=FRAMES[pose]; junc,_,_,_=junction_of(p_rest,J,W,mask)
    sheet=sheet_pose(p_rest,mask,pose); core=core_of(p_rest,mask)
    gate=np.maximum(junc,sheet)*(1.0-ss((core-0.15)/0.2))
    gate[np.abs(p_rest[:,0])<0.008]=0.0
    if gate.max()<0.05: return np.zeros_like(posed),{}
    axes=np.stack([fr["right_rear"],fr["up_rear"],fr["post"]],axis=1)  # colunas
    d=np.zeros_like(posed); info={}
    for sgn,side in ((1,"l"),(-1,"r")):
        sel_core=(core>0.3)&(np.sign(p_rest[:,0])==sgn)
        center=posed[sel_core].mean(0) if sel_core.sum() else posed.mean(0)
        sel_m=(mask>0.5)&(np.sign(p_rest[:,0])==sgn)
        u_m=(posed[sel_m]-center)@axes
        radii=np.maximum(np.percentile(np.abs(u_m),95,axis=0),0.02)*scale_r
        sel=np.sign(p_rest[:,0])==sgn
        u=(posed[sel]-center)@axes
        q=np.sqrt(((u/radii)**2).sum(1))
        target=u.copy()
        out=q>1.0; target[out]=u[out]/q[out,None]
        if two_sided:
            inn=q<0.85; target[inn]=u[inn]*(0.9/np.maximum(q[inn],1e-9))[:,None]
        d_full=(target-u)@axes.T
        d[sel]=(gate[sel]*alpha)[:,None]*d_full
        info[side]={"centro":[round(float(x),3) for x in center],
          "raios_mm":[round(float(x*1000),1) for x in radii],
          "fora_gate>0.5":int((out&(gate[sel]>0.5)).sum()),
          "q_p95_gate":round(float(np.percentile(q[gate[sel]>0.5],95)),3) if (gate[sel]>0.5).any() else None}
    # finish com gate da uniao (mesmo padrao _finish_junction)
    e,src,dst,cnt=nbr_setup(idx,len(p_rest))
    d=d-np.outer(d@fr["post"],fr["post"])
    mag=np.linalg.norm(d,axis=1); d*=np.minimum(1.0,cap/np.maximum(mag,1e-12))[:,None]
    d=smooth_disp(d,gate,src,dst,cnt,iters=6)
    d*=(0.2+0.8*gate)[:,None]
    d=d-np.outer(d@fr["post"],fr["post"])
    mag=np.linalg.norm(d,axis=1); d*=np.minimum(1.0,(cap*1.15)/np.maximum(mag,1e-12))[:,None]
    d[np.abs(p_rest[:,0])<0.008]=0.0
    return d,info

def _quat_of(M):
    R=M[:3,:3]; U,S,Vt=np.linalg.svd(R); R=U@Vt
    if np.linalg.det(R)<0: U[:,-1]*=-1; R=U@Vt
    tr=np.trace(R)
    if tr>0:
        s=np.sqrt(tr+1)*2; q=np.array([(R[2,1]-R[1,2])/s,(R[0,2]-R[2,0])/s,(R[1,0]-R[0,1])/s,s/4])
    else:
        i=int(np.argmax(np.diag(R)))
        if i==0:
            s=np.sqrt(1+R[0,0]-R[1,1]-R[2,2])*2; q=np.array([s/4,(R[0,1]+R[1,0])/s,(R[0,2]+R[2,0])/s,(R[2,1]-R[1,2])/s])
        elif i==1:
            s=np.sqrt(1+R[1,1]-R[0,0]-R[2,2])*2; q=np.array([(R[0,1]+R[1,0])/s,s/4,(R[1,2]+R[2,1])/s,(R[0,2]-R[2,0])/s])
        else:
            s=np.sqrt(1+R[2,2]-R[0,0]-R[1,1])*2; q=np.array([(R[0,2]+R[2,0])/s,(R[1,2]+R[2,1])/s,s/4,(R[1,0]-R[0,1])/s])
    return q/np.linalg.norm(q)
def slerp_mat(A,B,t):
    qa,qb=_quat_of(A),_quat_of(B)
    if qa@qb<0: qb=-qb
    th=float(np.arccos(np.clip(qa@qb,-1,1)))
    q=qa.copy() if th<1e-6 else (np.sin((1-t)*th)*qa+np.sin(t*th)*qb)/np.sin(th)
    M=quat_mat(q); M[:3,3]=(1-t)*A[:3,3]+t*B[:3,3]; return M
FAN_F={"ass":0.5,"ride":0.7,"amazon":0.7}
def candidate_fan(p_rest,posed,rest,idx,mask,J,W,pose,t=0.5,f=None,lap_th=2.2,lap_iters=25,cap=0.08):
    """v21 ESCOLHIDO: helper/fan simulado. Vertices folha+juncao: fracao f do
    peso DEF-thigh(+.001) passa a seguir M_fan=slerp(DEF-ass,DEF-thigh,t=0,5)
    (fan classico: metade da rotacao pelvis/coxa, segura volume da juncao).
    Depois redistribuicao de area laplaciana pose-space SO onde stretch
    posado/rest>lap_th (triangulos esticados da folha), gate folha+juncao.
    Tangencial ao posterior (componente posterior 0, nunca cratera), sulco/
    nucleo protegidos. Sem osso novo no GLB (scratch, sem decisao de
    esqueleto): delta rest nos corr_hip_flex_*; dose PSD v7 inalterada."""
    if f is None: f=FAN_F[pose]
    junc,_,_,_=junction_of(p_rest,J,W,mask)
    gate=np.maximum(junc,sheet_pose(p_rest,mask,pose))*(1.0-ss((core_of(p_rest,mask)-0.15)/0.2))
    gate[np.abs(p_rest[:,0])<0.008]=0.0
    if gate.max()<0.05: return np.zeros_like(posed),{}
    ph=np.concatenate([rest,np.ones((len(p_rest),1))],1); d=np.zeros_like(posed)
    for side in ("L","R"):
        kass=JOINT_NAMES.index(f"DEF-ass.{side}")
        for suf in ("",".001"):
            kth=JOINT_NAMES.index(f"DEF-thigh.{side}{suf}")
            Mfan=slerp_mat(SKINM[pose][kass],SKINM[pose][kth],t)
            contrib=np.einsum('ij,nj->ni',Mfan-SKINM[pose][kth],ph)[:,:3]
            wslot=sum(np.where(J[:,a]==kth,W[:,a],0.0) for a in range(4))
            d+=(wslot*f*gate)[:,None]*contrib
    fr=FRAMES[pose]; e,src,dst,cnt=nbr_setup(idx,len(p_rest))
    def finish(dd):
        dd=dd-np.outer(dd@fr["post"],fr["post"])
        mag=np.linalg.norm(dd,axis=1); dd*=np.minimum(1.0,0.06/np.maximum(mag,1e-12))[:,None]
        dd=smooth_disp(dd,gate,src,dst,cnt,iters=6)
        dd*=(0.15+0.85*gate)[:,None]
        dd=dd-np.outer(dd@fr["post"],fr["post"]); dd[np.abs(p_rest[:,0])<0.008]=0.0
        return dd
    d=finish(d)
    if lap_iters:
        new0=posed+d
        rl=np.linalg.norm(p_rest[e[:,0]]-p_rest[e[:,1]],axis=1)
        pl=np.linalg.norm(new0[e[:,0]]-new0[e[:,1]],axis=1)
        ratio=pl/np.maximum(rl,1e-9); stretch=np.zeros(len(p_rest))
        np.maximum.at(stretch,e[:,0],ratio); np.maximum.at(stretch,e[:,1],ratio)
        gstr=gate*ss((stretch-lap_th)/0.7); q=new0.copy()
        for _ in range(lap_iters): q=q+(gstr*0.5)[:,None]*(nbr_avg(q,src,dst,cnt)-q)
        d=finish(q-posed)
    return d,{"t":t,"f":f,"lap_th":lap_th,"lap_iters":lap_iters}

def redistribuir_pesos(p_rest,J,W,mask,k=0.25):
    """Alternativa medida e REJEITADA v19: transferir fracao k*junc do peso
    pelvis/ass/spine p/ DEF-thigh do mesmo lado (so onde ha slot thigh ou
    slot zero; nunca substituir slot cheio). Muda skinning, nao morph."""
    junc,_,_,_=junction_of(p_rest,J,W,mask)
    Jn=J.copy(); Wn=W.copy(); moved=np.zeros(len(p_rest)); skipped=0
    for i in range(len(p_rest)):
        if junc[i]<0.01: continue
        side="L" if p_rest[i,0]>=0 else "R"
        dst_k=JOINT_NAMES.index(f"DEF-thigh.{side}"); slots=list(Jn[i])
        if dst_k in slots: ts=slots.index(dst_k)
        else:
            zero=[s for s in range(4) if Wn[i,s]<1e-6]
            if not zero: skipped+=1; continue
            ts=zero[0]; Jn[i,ts]=dst_k
        src_names=[f"DEF-pelvis.{side}",f"DEF-ass.{side}","DEF-spine","DEF-spine.001"]
        src=[s for s in range(4) if s!=ts and JOINT_NAMES[Jn[i,s]] in src_names]
        total=sum(Wn[i,s] for s in src); amt=k*junc[i]*total
        if total<=0 or amt<=0: continue
        for s in src: Wn[i,s]-=amt*(Wn[i,s]/total)
        Wn[i,ts]+=amt; moved[i]=amt
    return Jn,Wn,{"moved_mean_junc":round(float(moved[junc>0.5].mean()),3),
                  "moved_max":round(float(moved.max()),3),"skipped_sem_slot":int(skipped)}
def junction_metrics(p_rest,posed,idx,mask,J,W,pose):
    fr=FRAMES[pose]; junc,_,_,_=junction_of(p_rest,J,W,mask)
    e=edges_of(idx); mid_j=junc[e].mean(1)
    rl=np.linalg.norm(p_rest[e[:,0]]-p_rest[e[:,1]],axis=1)
    pl=np.linalg.norm(posed[e[:,0]]-posed[e[:,1]],axis=1); ratio=pl/np.maximum(rl,1e-9)
    sel=mid_j>0.3
    comb=(mask>0.5)|(junc>0.5); q=posed[comb]
    return {"junc_verts>0.5":int((junc>0.5).sum()),
      "junc_edge_ratio_p95":round(float(np.percentile(ratio[sel],95)),3) if sel.sum() else None,
      "junc_edge_ratio_max":round(float(ratio[sel].max()),3) if sel.sum() else None,
      "junc_edge_plen_p95_mm":round(float(np.percentile(pl[sel],95)*1000),1) if sel.sum() else None,
      "comb_rear_largura_mm":round(extent(q@fr["right_rear"]),1),
      "comb_rear_hull_cm2":round(hull_area(np.stack([q@fr["right_rear"],q@fr["up_rear"]],1))*1e4,1)}
# ---- v22 fan REAL ----
FAN_F=0.5; FAN_T_LAT=0.65; FAN_T_MED=0.4; FAN_GATE_ITERS=15
FAN_DEFS=[]  # (nome, lado, segmento_suf, regiao, t)
for _side in ("L","R"):
    for _suf,_tag in (("",""),(".001","001")):
        for _reg,_t in (("lat",FAN_T_LAT),("med",FAN_T_MED)):
            FAN_DEFS.append((f"DEF-fan-hip{_tag}-{_reg}.{_side}",_side,_suf,_reg,_t))
def gate_static(p,J,W,mask,idx):
    gates=[]
    for pose in ("ass","ride","amazon"):
        junc,_,_,_=junction_of(p,J,W,mask)
        gt=np.maximum(junc,sheet_pose(p,mask,pose))*(1-ss((core_of(p,mask)-0.15)/0.2))
        gt[np.abs(p[:,0])<0.008]=0; gates.append(gt)
    gate=np.maximum.reduce(gates)
    e,src,dst,cnt=nbr_setup(idx,len(p)); protect=(np.abs(p[:,0])<0.008)|(core_of(p,mask)>0.5)
    f=gate.copy()
    for _ in range(FAN_GATE_ITERS):
        avg=np.bincount(src,weights=f[dst],minlength=len(f))/np.maximum(cnt,1)
        f=f+0.5*(avg-f); f[protect]=0
    return np.clip(f,0,1),gate
def fan_activation(pose,side):
    kth0=JOINT_NAMES.index(f"DEF-thigh.{side}")
    dth=SKINM[pose][kth0]@np.linalg.inv(SKINM["base"][kth0])
    ang=float(np.degrees(2*np.arccos(min(1,abs(_quat_of(dth)[3])))))
    act=float(np.clip((ang-5)/55,0,1)); return act*act*(3-2*act),ang
def fan_skin_matrices(pose):
    """Skin matrix de cada fan (ordem FAN_DEFS, indices 931..938)."""
    out=[]
    for name,side,suf,reg,t in FAN_DEFS:
        kk=JOINT_NAMES.index(f"DEF-thigh.{side}{suf}"); kass=JOINT_NAMES.index(f"DEF-ass.{side}")
        act,_ang=fan_activation(pose,side)
        Mt=slerp_mat(SKINM[pose][kass],SKINM[pose][kk],t)
        out.append((1-act)*SKINM[pose][kk]+act*Mt)
    return out
def fan_weights(p,J,W,gate):
    """Pesos fan por vertice: dict nome->amt (f*gate_regiao*peso_segmento)."""
    lat=ss((np.abs(p[:,0])-0.085)/0.04); out={}
    for name,side,suf,reg,t in FAN_DEFS:
        kk=JOINT_NAMES.index(f"DEF-thigh.{side}{suf}")
        wslot=sum(np.where(J[:,a]==kk,W[:,a],0.0) for a in range(4))
        gg=gate*(lat if reg=="lat" else (1-lat))
        side_mask=(p[:,0]>=0) if side=="L" else (p[:,0]<0)
        out[name]=FAN_F*gg*wslot*side_mask
    return out
def fan_posed(p,J,W,idx,mask,morphs,pose,gate):
    rest=rest_of(p,morphs,pose); ph=np.concatenate([rest,np.ones((len(p),1))],1)
    posed0=skin_pts(SKINM[pose],rest,J,W); d=np.zeros_like(posed0)
    fw=fan_weights(p,J,W,gate); mats=fan_skin_matrices(pose)
    for (name,side,suf,reg,t),Mfan in zip(FAN_DEFS,mats):
        kk=JOINT_NAMES.index(f"DEF-thigh.{side}{suf}")
        d+=fw[name][:,None]*(np.einsum('ij,nj->ni',Mfan-SKINM[pose][kk],ph)[:,:3])
    return posed0+d,d,fw

# ---- v22 pivô bandas/sulco ----
# v23: base divisao fraca (sem corretivo de pose na base) -> morph rest reforca
# separacao LATERAL das bandas (B 18->30mm, canal abre sem cratera) + sulco
# recuado mais estreito/fundo (14->20mm @|x|22 sigma18) + AO 0.38/s20->0.45/s26
# (prim0 so 14 verts AO<0.9 em v22b: sigma maior p/ ler; sem mancha larga s42).
# A (projecao perfil) inalterado: perfil base aprovado nao regride.
BANDA_A=0.020; BANDA_B=0.030; SULCO_AO=0.45; SULCO_GROOVE=0.020
def banda_w(p_):
    return (ss((-p_[:,2]-0.02)/0.04)*ss((p_[:,1]-0.84)/0.08)*ss((1.26-p_[:,1])/0.08)
      *np.exp(-((np.abs(p_[:,0])-0.09)/0.055)**2)*np.exp(-((p_[:,1]-1.04)/0.11)**2))
def banda_delta_rest(p_,n_):
    w=banda_w(p_)
    medial=(ss((0.09-np.abs(p_[:,0]))/0.05)*ss((np.abs(p_[:,0])-0.008)/0.02)
      *ss((-p_[:,2]-0.02)/0.04)*ss((p_[:,1]-0.86)/0.08)*ss((1.24-p_[:,1])/0.08))
    groove=(np.exp(-((np.abs(p_[:,0])-0.022)/0.018)**2)*ss((-p_[:,2]-0.02)/0.04)
      *ss((p_[:,1]-0.86)/0.08)*ss((1.24-p_[:,1])/0.08)*ss((np.abs(p_[:,0])-0.008)/0.015))
    d=((BANDA_A*w-SULCO_GROOVE*groove)[:,None]*n_
       +(BANDA_B*medial*np.sign(p_[:,0]))[:,None]*np.array([1.,0,0])[None,:])
    d[np.abs(p_[:,0])<0.004]=0
    return d,w,medial
def banda_normal_delta(p_,n_):
    # normal radial por banda: centro do domo rest (±90,1040,-20)mm
    center=np.stack([np.sign(p_[:,0])*0.09,np.full(len(p_),1.04),np.full(len(p_),-0.02)],1)
    radial=p_-center; radial/=np.maximum(np.linalg.norm(radial,axis=1,keepdims=True),1e-12)
    w=(ss((-p_[:,2]-0.01)/0.04)*ss((p_[:,1]-0.84)/0.08)*ss((1.26-p_[:,1])/0.08)
       *ss((0.20-np.abs(p_[:,0]))/0.05))
    desired=n_*(1-0.90*w[:,None])+radial*(0.90*w[:,None])
    desired/=np.maximum(np.linalg.norm(desired,axis=1,keepdims=True),1e-12)
    return desired-n_,w
def sulco_ao_factor(p_):
    return 1.0-SULCO_AO*np.exp(-(p_[:,0]/0.026)**2)*ss((-p_[:,2]-0.005)/0.035)*ss((p_[:,1]-0.86)/0.08)*ss((1.24-p_[:,1])/0.08)
def transverse_profile(p_,mask_,posed,pose):
    fr=FRAMES[pose]; core=core_of(p_,mask_); origin=posed[core>0.3].mean(0); rel=posed-origin
    x=rel@fr["lat"]; z=rel@fr["post"]
    sel=((mask_>0.05)|((np.abs(p_[:,0])<0.035)&(p_[:,1]>0.88)&(p_[:,1]<1.24)&(p_[:,2]<-0.02)&(p_[:,2]>-0.08)))&(p_[:,1]>0.82)&(p_[:,1]<1.28)&(np.abs(p_[:,0])<0.18)
    bins=np.linspace(-0.18,0.18,19); prof=[]
    for i in range(len(bins)-1):
        s_2=sel&(x>=bins[i])&(x<bins[i+1])
        prof.append(float(np.percentile(z[s_2],90)*1000) if s_2.sum()>=4 else None)
    centers=(bins[:-1]+bins[1:])/2*1000
    arr=np.array([np.nan if v is None else v for v in prof])
    li=np.nanargmax(np.where((centers>-140)&(centers<-35),arr,-1e9)); ri=np.nanargmax(np.where((centers>35)&(centers<140),arr,-1e9))
    valley=float(np.nanmean(arr[np.abs(centers)<=20]))
    return {"profundidade_vale_mm":round(float(min(arr[li],arr[ri])-valley),1),
      "pico_L_mm":round(float(arr[li]),1),"pico_R_mm":round(float(arr[ri]),1),"vale_mm":round(valley,1),
      "picos_x_mm":[round(float(centers[li])),round(float(centers[ri]))],
      "perfil_mm":[None if v is None else round(v,1) for v in prof]}

def main():
    g,names,p,n,J,W,idx,morphs,target_attrs=load_prim0("pb")
    mask=mask_of(p); sheet=sheet_of(p,mask)
    junc,w_thigh,w_pelvis,blend=junction_of(p,J,W,mask)
    gate,gate_raw=gate_static(p,J,W,mask,idx)
    # referencia v21 (fan simulado morph sobre pb v20)
    def load_morphs(path):
        d=Path(path).read_bytes(); gg,bb=parse(d); nm=list(gg['meshes'][3]['extras']['targetNames'])
        pr=gg['meshes'][3]['primitives'][0]
        return {x:acc(gg,bb,pr['targets'][nm.index(x)]['POSITION']).astype(np.float64)
                for x in nm if nm.index(x)<len(pr['targets'])}
    morphs21=load_morphs(Path.home()/"workspace/scratch/nadegas-pose-deformacao-v21-2026-12-14/proj/pb.glb")
    out={"origem_v20_pb":EXP["pb"],"mascara_verts>0.5":int((mask>0.5).sum()),
      "folha_verts>0.5":int((sheet>0.5).sum()),"juncao_verts>0.5":int((junc>0.5).sum()),
      "gate_sm15_>0.5":int((gate>0.5).sum()),"gate_sm15_>0.1":int((gate>0.1).sum()),
      "fan_defs":[d[0] for d in FAN_DEFS],"f":FAN_F,"t_lat":FAN_T_LAT,"t_med":FAN_T_MED,
      "baseline_v20_pb":{},"referencia_v21_pb":{},"v22_fan_real":{}}
    for pose in POSE_W:
        posed0=skin_pts(SKINM[pose],rest_of(p,morphs,pose),J,W)
        out["baseline_v20_pb"][pose]={**silhouette(p,posed0,idx,mask,pose),
                                      **junction_metrics(p,posed0,idx,mask,J,W,pose)}
        posed21=skin_pts(SKINM[pose],rest_of(p,morphs21,pose),J,W)
        out["referencia_v21_pb"][pose]={**silhouette(p,posed21,idx,mask,pose),
                                      **junction_metrics(p,posed21,idx,mask,J,W,pose)}
        new,d,fw=fan_posed(p,J,W,idx,mask,morphs,pose,gate)
        ml=max_local(p,d,idx); post=d@FRAMES[pose]["post"]*1000
        r={**silhouette(p,new,idx,mask,pose),**junction_metrics(p,new,idx,mask,J,W,pose),
          "disp_max_mm":round(float(np.linalg.norm(d,axis=1).max()*1000),2),
          "disp_p95_mm":round(float(np.percentile(np.linalg.norm(d,axis=1)*1000,95)),2),
          "max_local_disp":[round(ml[0],4),round(ml[1],4)],
          "componente_posterior_min_mm":round(float(post.min()),2),
          "componente_posterior_max_mm":round(float(post.max()),2),
          "sulco_disp_max_mm":round(float(np.linalg.norm(d[np.abs(p[:,0])<0.008],axis=1).max()*1000),4),
          "ativacao":{side:[round(fan_activation(pose,side)[0],3),round(fan_activation(pose,side)[1],1)] for side in "LR"},
          "peso_fan_total_max":round(float(sum(fw.values()).max()),3),
          "verts_peso_fan>0.002":int((sum(fw.values())>0.002).sum())}
        out["v22_fan_real"][pose]=r
        # pivô bandas: fan + morph banda (aprox posed via skin_A)
        from diag import skin_A as _skin_A
        _d_rest,_bw,_med=banda_delta_rest(p,n)
        _d_posed=np.einsum('nij,nj->ni',_skin_A(SKINM[pose],J,W),_d_rest)
        _new_b=new+_d_posed; _ml=max_local(p,_d_posed,idx)
        out.setdefault("transversal_tras",{})[pose]={
          "v20":transverse_profile(p,mask,skin_pts(SKINM[pose],rest_of(p,morphs,pose),J,W),pose),
          "v21_simulado":transverse_profile(p,mask,skin_pts(SKINM[pose],rest_of(p,morphs21,pose),J,W),pose),
          "v22_fan":transverse_profile(p,mask,new,pose),
          "v22_fan_bandas":transverse_profile(p,mask,_new_b,pose),
          "banda_disp_max_mm":round(float(np.linalg.norm(_d_posed,axis=1).max()*1000),1),
          "banda_max_local":[round(_ml[0],4),round(_ml[1],4)],
          "banda_largura_mm":silhouette(p,_new_b,idx,mask,pose)["rear_largura_p1p99_mm"]}
        print(pose,"transversal vale v21/v22fan/bandas",
          out["transversal_tras"][pose]["v21_simulado"]["profundidade_vale_mm"],
          out["transversal_tras"][pose]["v22_fan"]["profundidade_vale_mm"],
          out["transversal_tras"][pose]["v22_fan_bandas"]["profundidade_vale_mm"])
        print(pose,"v20 larg",out["baseline_v20_pb"][pose]["rear_largura_p1p99_mm"],
              "v21",out["referencia_v21_pb"][pose]["rear_largura_p1p99_mm"],"v22",r["rear_largura_p1p99_mm"],
              "comb",out["baseline_v20_pb"][pose]["comb_rear_largura_mm"],out["referencia_v21_pb"][pose]["comb_rear_largura_mm"],r["comb_rear_largura_mm"],
              "flare",out["baseline_v20_pb"][pose]["flare_radial_p95_mm"],out["referencia_v21_pb"][pose]["flare_radial_p95_mm"],r["flare_radial_p95_mm"],
              "jr",out["baseline_v20_pb"][pose]["junc_edge_ratio_p95"],out["referencia_v21_pb"][pose]["junc_edge_ratio_p95"],r["junc_edge_ratio_p95"],
              "max_local",r["max_local_disp"],"dispmax",r["disp_max_mm"])
    (BASE/"out").mkdir(exist_ok=True)
    (BASE/"out/diag.json").write_text(json.dumps(out,indent=1)+"\n")
    print("diag ok")
if __name__=="__main__":
    main()

def sheet_pull_rest(p_,pose):
    """Recolhe folha inferior (juncao coxa) p/ domo: so corr ass/ride, nao base/amazon."""
    amp={"ride":1.0,"ass":0.55}.get(pose,0.0)
    if amp==0: return np.zeros_like(p_)
    w=(ss((-p_[:,2]-0.01)/0.04)*ss((1.04-p_[:,1])/0.06)*ss((p_[:,1]-0.68)/0.06)
       *ss((np.abs(p_[:,0])-0.04)/0.04)*ss((0.24-np.abs(p_[:,0]))/0.05))
    d=np.stack([-np.sign(p_[:,0])*0.045*w,0.045*w,0.014*w],1)*amp  # v23 recolhe cauda/borda
    return d

# ---- v22b pivô Lucas 2026-12-15 manhã: trás reto/folha única, ride perfil
# pontudo. Causa: morph rest (bandas A20) + AO (só 24 verts prim0) não lê
# em pose flexionada — superfície esticada pelo skinning, shading plano,
# transversal antiga media eixo errado. Pivô: corretivo POSE-SPACE por pose
# (campo de altura parabólico por banda + normal esculpida do gradiente +
# sulco recuado/aberto), gravado nos corr_hip_flex_* via A^-1 (dose PSD v7
# inalterada, Q26 aberta). Base intocada (perfil aprovado não regride).
# v23: regiao expandida p/ borda inferior/cauda (y>0.72, mask>0.05), gather
# tangencial ride 40->75/ass 60mm, cap maior, depth/groove +, normal esculpida
# LIGADA nw=0.5 (v22b nw=0 isolava variavel; REL pedia retestar c/ AO estreito).
POSE_DOME={"ass":dict(alpha=0.80,cap=0.050,depth=0.088,groove=0.024,nw=0.25,gather=0.055),
           "ride":dict(alpha=0.90,cap=0.065,depth=0.110,groove=0.030,nw=0.25,gather=0.070),
           "amazon":dict(alpha=0.55,cap=0.026,depth=0.055,groove=0.014,nw=0.0,gather=0.040)}
def pose_dome_corrective(pose,p_,n_,J_,W_,idx_,mask_,morphs_):
    par=POSE_DOME[pose]; core=core_of(p_,mask_)
    gate,_=gate_static(p_,J_,W_,mask_,idx_)
    posed,_,_=fan_posed(p_,J_,W_,idx_,mask_,morphs_,pose,gate)
    d_rest,_,_=banda_delta_rest(p_,n_); A=skin_A(SKINM[pose],J_,W_)
    posed=posed+np.einsum('nij,nj->ni',A,d_rest)
    fr=FRAMES[pose]
    # posterior anatomico: rotacao DEF-ass L/R sobre -Z rest (core-spine
    # invertia em ride/ass: vetor curto/ruidoso -> cratera escura v22b-1)
    pd=np.zeros(3)
    for _s in "LR":
        pd+=SKINM[pose][JOINT_NAMES.index(f"DEF-ass.{_s}")][:3,:3]@np.array([0,0,-1.])
    pd=pd-(pd@fr["lat"])*fr["lat"]; pd/=max(np.linalg.norm(pd),1e-9)
    # v22b-4: camera de tras ve a folha inferior; esculpir ao longo do eixo
    # da camera (frame post) no plano right_rear/up_rear (ass/ride). Amazon
    # rear oclusa/perfil aprovado: mantem anatomico fraco.
    if pose in ("ass","ride"):
        pd=fr["post"]/np.linalg.norm(fr["post"])
    lat_ax=fr["right_rear"] if pose in ("ass","ride") else fr["lat"]
    up=fr["up_rear"] if pose in ("ass","ride") else np.cross(fr["lat"],pd)
    up=up/np.linalg.norm(up)
    if up[1]<0 and pose=="amazon": up=-up
    disp=np.zeros_like(posed); desired=np.zeros_like(posed); nw=np.zeros(len(p_))
    reg=(p_[:,2]<-0.012)&(p_[:,1]>0.72)&(p_[:,1]<1.30)&(np.abs(p_[:,0])<0.25)&(mask_>0.05)
    for sgn in (1,-1):
        sel_core=(core>0.3)&(np.sign(p_[:,0])==sgn)
        if sel_core.sum()<5: continue
        center=posed[sel_core].mean(0); peak=np.percentile(posed[sel_core]@pd,92)
        sel=reg&(np.sign(p_[:,0])==sgn)
        rel=posed[sel]-center; dl=rel@lat_ax; du=rel@up; cur=posed[sel]@pd
        target=peak-par["depth"]*((dl/0.088)**2+(du/0.098)**2)
        step=np.clip(target-cur,-0.008,par["cap"])*par["alpha"]
        wgt=np.clip(mask_[sel]*1.7,0,1)*ss((0.25-np.abs(p_[sel,0]))/0.05)*ss((p_[sel,1]-0.72)/0.08)
        disp[sel]+=(step*wgt)[:,None]*pd[None,:]
        # folha (longe do centro): recolhe tangencial, arredonda perfil
        far=np.clip((np.sqrt((dl/0.088)**2+(du/0.098)**2)-0.95)/0.7,0,1)
        tang=-(dl[:,None]*lat_ax[None,:]+du[:,None]*up[None,:])
        tang/=np.maximum(np.linalg.norm(tang,axis=1,keepdims=True),1e-9)
        disp[sel]+=(par["gather"]*(far**1.5)*wgt)[:,None]*tang  # v23b gather so borda
        gx=2*par["depth"]*dl/0.088**2; gy=2*par["depth"]*du/0.098**2
        dn=pd[None,:]+gx[:,None]*lat_ax[None,:]+gy[:,None]*up[None,:]
        dn/=np.maximum(np.linalg.norm(dn,axis=1,keepdims=True),1e-9)
        desired[sel]=dn; nw[sel]=par["nw"]*wgt
    sul=(np.abs(p_[:,0])<0.05)&(p_[:,2]<-0.003)&(p_[:,1]>0.84)&(p_[:,1]<1.26)
    if sul.any():
        gw=np.exp(-(p_[sul,0]/0.024)**2)*ss((p_[sul,1]-0.84)/0.07)*ss((1.26-p_[sul,1])/0.07)
        disp[sul]+=(-par["groove"]*gw)[:,None]*pd[None,:]
        disp[sul]+=(np.sign(p_[sul,0])*0.008*gw)[:,None]*lat_ax[None,:]
        # normal do sulco: inclina p/ fora de cada banda (sombra da divisão)
        dn=pd[None,:]+(np.sign(p_[sul,0])*0.7*gw)[:,None]*fr["lat"][None,:]
        dn/=np.linalg.norm(dn,axis=1,keepdims=True)
        m=nw[sul]<0.85*gw; idxs=np.where(sul)[0][m]
        desired[idxs]=dn[m]; nw[idxs]=par["nw"]*0.85*gw[m]
    e,src,dst,cnt=nbr_setup(idx_,len(p_)); regw=np.clip(mask_*1.5+sul,0,1)
    disp=smooth_disp(disp,regw,src,dst,cnt,iters=10,k=0.35)
    mag=np.linalg.norm(disp,axis=1); disp*=np.minimum(1,par["cap"]/np.maximum(mag,1e-12))[:,None]
    return posed,disp,desired,nw,pd,A
def transversal_v22b(p_,mask_,posed,pd,pose):
    fr=FRAMES[pose]
    sel=((mask_>0.2)|((np.abs(p_[:,0])<0.04)&(p_[:,2]<-0.003)))&(p_[:,1]>0.82)&(p_[:,1]<1.28)
    x=posed[sel]@fr["lat"]; z=posed[sel]@pd; x=x-np.median(x)
    bins=np.linspace(-0.20,0.20,21); prof=[]
    for i in range(20):
        s=(x>=bins[i])&(x<bins[i+1])
        prof.append(round(float(np.percentile(z[s],90)*1000),1) if s.sum()>=4 else None)
    arr=np.array([np.nan if v is None else v for v in prof]); cen=(bins[:-1]+bins[1:])/2*1000
    li=np.nanargmax(np.where((cen>-160)&(cen<-40),arr,-1e9)); ri=np.nanargmax(np.where((cen>40)&(cen<160),arr,-1e9))
    valley=float(np.nanmean(arr[np.abs(cen)<=30]))
    return {"vale_mm":round(float(min(arr[li],arr[ri])-valley),1),
            "picos_x_mm":[round(float(cen[li])),round(float(cen[ri]))],"perfil_mm":prof}
