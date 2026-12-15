#!/usr/bin/env python3
"""v24 PIVOT representacao: domos helper L/R como GEOMETRIA PROPRIA (loops
concentricos, cap elipsoide) ossos helper DEF-domo rigidos frame pelve60/ass40 rim coxa55 (peso direto pelvis=disco escala SVD1.5-2.6 rejeitado; DEF-ass gira c/ coxa=bola lateral rejeitado),
sobre pb v23 (dose PSD v7 inalterada Q26 aberta, H16 exato). pa=domos;
pb=domos+recolhimento controlado folha prim0/1/2 nos corr ass/ride (shrink
posado 65% ao centro do domo, cap200mm, smooth12) p/ folha nao ler atras.
Controles: renders v22b (antes v23) e v23 pb reutilizados. Scratch sem
integracao/commit/push/0.2.
Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."""
import json, struct, hashlib, copy, os, sys
import numpy as np
from pathlib import Path
BASE=Path(__file__).resolve().parent; sys.path.insert(0,str(BASE))
from diag import (parse,acc,acc_off,SKINM,FRAMES,JOINT_NAMES,PAR,NNAMES,
  skin_pts,skin_A,mask_of,max_local,POSE_W,fan_skin_matrices,ss,nbr_setup,smooth_disp,GLOBALS,REST_LOCAL)
V23=Path.home()/"workspace/scratch/nadegas-pose-deformacao-v23-2026-12-14"
SRC=V23/"proj/pb.glb"; SRC_SHA="679cb562daad078045153624c4a4049ba5c8e9de70d067d4f9f5b6759a9a901f"
H16="b6eb53c99271dd78d9791a7fcaf265a2bd04249a57e85f045414abe928980f95"
# domo rest: centro/radii (m). Posterior -126mm (prim0 rest -112), medial x=+-8mm
# (sulco 16mm), lateral 176mm, topo 1145, base 915.
C=np.array([0.092,1.040,-0.072]); RAD=np.array([0.092,0.108,0.068])
RINGS,SEG,ALPHA_MAX=16,56,1.62
def dome_geom(sgn):
    pts=[];nrm=[];col=[];uv=[];rim=[]
    for ri in range(RINGS+1):
        u=ri/RINGS; alpha=u*ALPHA_MAX
        shrink=1-0.22*ss(np.array([(u-0.78)/0.22]))[0]
        tuck=0.020*ss(np.array([(u-0.80)/0.20]))[0]
        for si in range(SEG):
            t=2*np.pi*si/SEG
            d=np.array([np.sin(alpha)*np.cos(t),np.sin(alpha)*np.sin(t),-np.cos(alpha)])
            p=np.array([sgn*(C[0]+d[0]*RAD[0]*shrink),C[1]+d[1]*RAD[1]*shrink,C[2]+d[2]*RAD[2]*shrink+tuck])
            n=np.array([sgn*d[0]/RAD[0],d[1]/RAD[1],d[2]/RAD[2]]); n/=np.linalg.norm(n)
            ao=1-0.20*np.exp(-(p[0]/0.028)**2)*ss(np.array([(-p[2]-0.02)/0.04]))[0]
            pts.append(p);nrm.append(n);col.append([1.0*ao]*3+[1.0]);uv.append([si/SEG,u]);rim.append(u)
    idx=[]
    for ri in range(RINGS):
        for si in range(SEG):
            a=ri*SEG+si;b=ri*SEG+(si+1)%SEG;c=(ri+1)*SEG+si;d2=(ri+1)*SEG+(si+1)%SEG
            idx += [a,b,c,b,d2,c] if sgn>0 else [a,c,b,b,c,d2]  # winding p/ fora (v24-2 invertido=escuro)
    return np.array(pts),np.array(nrm),np.array(col),np.array(uv),np.array(rim),np.array(idx,dtype='<u4')
def _rest_globals():
    G=[None]*len(REST_LOCAL)
    def comp(i):
        if G[i] is not None: return G[i]
        G[i]=comp(PAR[i])@REST_LOCAL[i] if i in PAR else REST_LOCAL[i]; return G[i]
    for i in range(len(REST_LOCAL)): comp(i)
    return G
RG=_rest_globals()
def _rigidM(M):
    U,S,Vt=np.linalg.svd(M[:3,:3]); R=U@Vt
    if np.linalg.det(R)<0: U[:,-1]*=-1; R=U@Vt
    out=np.eye(4); out[:3,:3]=R; out[:3,3]=M[:3,3]; return out
def dome_center_posed(pose,sgn):
    side="L" if sgn>0 else "R"; c=np.array([sgn*C[0],C[1],C[2],1.]); out=np.zeros(3)
    for bone,w in ((f"DEF-pelvis.{side}",0.6),(f"DEF-ass.{side}",0.4)):
        i=NNAMES.index(bone); out+=w*(_rigidM(GLOBALS[pose][i])@(np.linalg.inv(RG[i])@c))[:3]
    return out
def variant(code,suppress):
    data=SRC.read_bytes(); assert hashlib.sha256(data).hexdigest()==SRC_SHA
    g0,bin0=parse(data); g=copy.deepcopy(g0); binb=bytearray(bin0)
    def append_bytes(raw):
        while len(binb)%4: binb.append(0)
        off=len(binb); binb.extend(raw); return off
    def add_accessor(raw,comp_type,count,typ,mn=None,mx=None):
        off=append_bytes(raw)
        g['bufferViews'].append({"buffer":0,"byteOffset":off,"byteLength":len(raw)})
        a={"bufferView":len(g['bufferViews'])-1,"componentType":comp_type,"count":count,"type":typ}
        if mn is not None: a['min']=mn; a['max']=mx
        g['accessors'].append(a); return len(g['accessors'])-1
    stats={"supressao":suppress,"poses":{}}
    # --- supressao folha (pb) antes de append domos (offsets originais) ---
    if suppress:
        names=list(g['meshes'][3]['extras']['targetNames'])
        for pi,pr in enumerate(g['meshes'][3]['primitives'][:3]):
            p=acc(g0,bin0,pr['attributes']['POSITION']).astype(np.float64)
            J=acc(g0,bin0,pr['attributes']['JOINTS_0']).astype(int)
            W=acc(g0,bin0,pr['attributes']['WEIGHTS_0']).astype(np.float64)
            idx=acc(g0,bin0,pr['indices']).ravel().reshape(-1,3)
            morphs={nm:acc(g0,bin0,pr['targets'][names.index(nm)]['POSITION']).astype(np.float64)
                    for nm in names if names.index(nm)<len(pr['targets'])}
            if pi==0:
                wreg=(ss((1.16-p[:,1])/0.10)*ss((p[:,1]-0.66)/0.08)*ss((np.abs(p[:,0])-0.025)/0.04)
                      *ss((0.27-np.abs(p[:,0]))/0.05)*ss((-p[:,2]+0.03)/0.05))
                wreg=np.maximum(wreg,ss((np.abs(p[:,0])-0.13)/0.05)*ss((1.05-p[:,1])/0.10)*ss((p[:,1]-0.66)/0.08)*0.9)
            else:
                wreg=np.full(len(p),0.88)  # patches sulco prim1/2 recolhem sob domos
            for pose,corr in (("ass","corr_hip_flex_ass"),("ride","corr_hip_flex_ride")):
                rest=p.copy(); wts=dict(POSE_W[pose]); wts["helper_domo_bandas_v23"]=1.0
                for nm,wt in wts.items():
                    if nm in morphs: rest+=morphs[nm]*wt
                mats=np.array(list(SKINM[pose])+fan_skin_matrices(pose))
                posed=skin_pts(mats,rest,J,W)
                if 'JOINTS_1' in pr['attributes']:
                    J1=acc(g0,bin0,pr['attributes']['JOINTS_1']).astype(int)
                    W1=acc(g0,bin0,pr['attributes']['WEIGHTS_1']).astype(np.float64)
                    posed=posed+skin_pts(mats,rest,J1,W1)
                disp=np.zeros_like(posed)
                for sgn in (1,-1):
                    sel=np.sign(p[:,0])==sgn; ctr=dome_center_posed(pose,sgn)
                    disp[sel]=((ctr+(posed[sel]-ctr)*0.18)-posed[sel])*(wreg[sel]*1.0)[:,None]
                e,src,dst,cnt=nbr_setup(idx,len(p))
                disp=smooth_disp(disp,np.clip(wreg+0.15,0,1),src,dst,cnt,iters=12,k=0.4)
                disp*=wreg[:,None]**0.5
                mag=np.linalg.norm(disp,axis=1); disp*=np.minimum(1,0.26/np.maximum(mag,1e-12))[:,None]
                A=skin_A(SKINM[pose],J,W)
                Ainv=np.linalg.inv(A+1e-6*np.eye(3)[None])
                rest_add=np.einsum('nij,nj->ni',Ainv,disp)
                mag=np.linalg.norm(rest_add,axis=1); rest_add*=np.minimum(1,0.22/np.maximum(mag,1e-12))[:,None]
                acci=pr['targets'][names.index(corr)]['POSITION']
                old=acc(g0,bin0,acci).astype(np.float64)
                o,_=acc_off(g,acci); arr=(old+rest_add).astype('<f4')
                assert arr.nbytes==old.size*4; binb[o:o+arr.nbytes]=arr.tobytes()
                if pi==0:
                    ml=max_local(p,disp,idx)
                    stats["poses"][pose]={"disp_p95_mm":round(float(np.percentile(np.linalg.norm(disp,axis=1)*1000,95)),1),
                      "disp_max_mm":round(float(np.linalg.norm(disp,axis=1).max()*1000),1),
                      "max_local_disp":[round(ml[0],4),round(ml[1],3)],
                      "verts_w>0.5":int((wreg>0.5).sum())}
    # --- domos geometria propria ---
    # ossos helper DEF-domo.L/R (copia DEF-ass, IBM copia; driver rigido pelve/ass)
    name_to_node={n.get('name'):i for i,n in enumerate(g['nodes'])}
    ibm_old=acc(g0,bin0,g0['skins'][0]['inverseBindMatrices']).reshape(-1,16)
    ibm_new=np.zeros((len(ibm_old)+2,16),dtype='<f4'); ibm_new[:len(ibm_old)]=ibm_old
    domo_joint={}
    for k,side in enumerate(("L","R")):
        src_node=name_to_node[f"DEF-ass.{side}"]; parent=PAR[src_node]
        g['nodes'].append({"name":f"DEF-domo.{side}","matrix":copy.deepcopy(g['nodes'][src_node]['matrix'])})
        ni=len(g['nodes'])-1; g['nodes'][parent].setdefault('children',[]).append(ni)
        g['skins'][0]['joints']=list(g['skins'][0]['joints'])+[ni]
        ibm_new[len(ibm_old)+k]=ibm_old[JOINT_NAMES.index(f"DEF-ass.{side}")]
        domo_joint[side]=len(ibm_old)+k
    g['skins'][0]['inverseBindMatrices']=add_accessor(ibm_new.tobytes(),5126,len(ibm_new),"MAT4")
    stats["domo_joints"]=domo_joint
    prims=[]
    for sgn,side in ((1,"L"),(-1,"R")):
        pts,nrm,col,uv,rim,idx=dome_geom(sgn); n=len(pts)
        J=np.zeros((n,4),dtype='<u2'); W=np.zeros((n,4),dtype='<f4')
        wt=0.18+0.37*ss((rim-0.75)/0.25)
        J[:,0]=domo_joint[side];                      W[:,0]=1-wt
        J[:,1]=JOINT_NAMES.index(f"DEF-thigh.{side}");  W[:,1]=0
        J[:,2]=JOINT_NAMES.index(f"DEF-thigh.{side}");  W[:,2]=wt
        prims.append({"attributes":{
            "POSITION":add_accessor(pts.astype('<f4').tobytes(),5126,n,"VEC3",pts.min(0).tolist(),pts.max(0).tolist()),
            "NORMAL":add_accessor(nrm.astype('<f4').tobytes(),5126,n,"VEC3"),
            "TEXCOORD_0":add_accessor(uv.astype('<f4').tobytes(),5126,n,"VEC2"),
            "COLOR_0":add_accessor(col.astype('<f4').tobytes(),5126,n,"VEC4"),
            "JOINTS_0":add_accessor(J.tobytes(),5123,n,"VEC4"),
            "WEIGHTS_0":add_accessor(W.tobytes(),5126,n,"VEC4")},
          "indices":add_accessor(idx.tobytes(),5125,len(idx),"SCALAR"),
          "material":g0['meshes'][3]['primitives'][0]['material'],"mode":4})
        stats[f"domo_{side}"]={"verts":int(n),"tris":int(len(idx)//3),
          "rest_bbox_min":pts.min(0).round(3).tolist(),"rest_bbox_max":pts.max(0).tolist()}
    g['meshes'].append({"name":"domos_helper_v24","primitives":prims})
    body_node=[i for i,nd in enumerate(g['nodes']) if nd.get('name')=="body.011"][0]
    parent=PAR[body_node]
    g['nodes'].append({"name":"domos_helper_v24","mesh":len(g['meshes'])-1,"skin":0})
    g['nodes'][parent].setdefault('children',[]).append(len(g['nodes'])-1)
    stats["domo_node"]=len(g['nodes'])-1; stats["domo_parent"]=int(parent)
    g['buffers'][0]['byteLength']=len(binb)
    js=json.dumps(g,separators=(",",":")).encode(); js+=b" "*((4-len(js)%4)%4)
    glb=b"glTF"+struct.pack("<II",2,12+8+len(js)+8+len(binb))
    glb+=struct.pack("<I",len(js))+b"JSON"+js
    glb+=struct.pack("<I",len(binb))+b"BIN\x00"+bytes(binb)
    return glb,stats
def h16_of(data):
    g,binb=parse(data); names=g['meshes'][3]['extras']['targetNames']
    pr=g['meshes'][3]['primitives'][0]
    o,sz=acc_off(g,pr['targets'][names.index('helper_domo_titjob')]['POSITION'])
    return hashlib.sha256(binb[o:o+sz]).hexdigest()
assert h16_of(SRC.read_bytes())==H16
for d in ("proj","out","renders","sheets"): (BASE/d).mkdir(exist_ok=True)
reuse={}
for src_code,dst_code in (("antes","v22b"),("pb","v23")):
    for pose in ("base","ass","ride","amazon"):
        for view in ("rear","profile"):
            src=V23/f"renders/{src_code}_{pose}_{view}.png"; dst=BASE/f"renders/{dst_code}_{pose}_{view}.png"
            if dst.exists(): dst.unlink()
            try: os.link(src,dst)
            except OSError:
                import shutil; shutil.copyfile(src,dst)
            reuse[dst.name]=hashlib.sha256(dst.read_bytes()).hexdigest()
m={"origem_v23_pb_sha256":SRC_SHA,"h16_morph_prim0_sha256":H16,
 "renders_controle_reutilizados_sha256":reuse,
 "metodo":"v24 pivot: domos helper L/R geometria propria loops concentricos 16x56 cap elipsoide centro(+-92,1040,-72)mm radii(92,108,68) achatado posterior-140 medial0 sulco0, ossos DEF-domo rigidos pelve60/ass40 (driver) rim feather coxa55, AO medial COLOR_0; pa=domos, pb=domos+recolhimento folha prim0/1/2 corr ass/ride shrink posado82% centro domo cap260 smooth12; dose PSD v7 inalterada Q26 aberta H16 exato; base/amazon corr inalterados",
 "portao_visual_preregistrado":"1 tras duas bandas separadas sulco base/ass/ride (amazon rear oclusa nao conta); 2 perfil ride arco redondo sem cauda; 3 perfis base/ass/amazon sem regressao; max_local contado, metrica sem ganho visual nao conta",
 "variantes":{}}
for code,supp in (("pa",False),("pb",True)):
    glb,st=variant(code,supp); (BASE/f"proj/{code}.glb").write_bytes(glb)
    assert h16_of(glb)==H16; st["sha256"]=hashlib.sha256(glb).hexdigest()
    m["variantes"][code]=st; print(code,st["sha256"],st["poses"])
try: os.link(BASE/"proj/pb.glb",BASE/"out/modelo.glb")
except FileExistsError:
    os.remove(BASE/"out/modelo.glb"); os.link(BASE/"proj/pb.glb",BASE/"out/modelo.glb")
(BASE/"out/metricas.json").write_text(json.dumps(m,indent=1)+"\n")
print("metricas ok")
