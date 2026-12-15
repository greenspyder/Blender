#!/usr/bin/env python3
"""GLBs v20 (receita v19: normais, unha regenerada, manga B/C sem decidir). (receita v17: normais, unha regenerada, manga B/C sem decidir). Origem v15 a partir de v15_<variant>.npz: normais receita v13/v14, unha
regenerada sobre a posicao nova, manga B/C (doses nao decididas)."""
import sys, json, struct, hashlib
sys.path.insert(0,'/home/hatch/workspace/scratch/maos-v22-2026-12-14')
sys.path.insert(0,'/home/hatch/workspace/scratch/maos-v15-2026-12-14')
from lib22 import *
from fingers15 import joint_w
from glb_lib import GLB
bp_,_,_=bone_pos()
def normals(P,tri):
    n=np.zeros_like(P); fn=np.cross(P[tri[:,1]]-P[tri[:,0]],P[tri[:,2]]-P[tri[:,0]])
    for k in range(3): np.add.at(n,tri[:,k],fn)
    ln=np.linalg.norm(n,axis=1,keepdims=True); ln[ln==0]=1; return n/ln
def smooth_normals(P,tri,mask,iters=6,alpha=0.5):
    n=normals(P,tri); e=edges_of(tri); mw=mask.astype(float); m2=mw.copy()
    for a,b in e:
        if mw[a]>0 and mw[b]==0: m2[b]=max(m2[b],0.4)
        if mw[b]>0 and mw[a]==0: m2[a]=max(m2[a],0.4)
    for _ in range(iters):
        acc=np.zeros_like(P); cnt=np.zeros(len(P))
        np.add.at(acc,e[:,0],n[e[:,1]]); np.add.at(acc,e[:,1],n[e[:,0]])
        np.add.at(cnt,e[:,0],1); np.add.at(cnt,e[:,1],1)
        avg=acc/np.maximum(cnt,1)[:,None]
        n=n+(alpha*m2)[:,None]*(avg-n)
        ln=np.linalg.norm(n,axis=1,keepdims=True); ln[ln==0]=1; n=n/ln
    return n
def nail_plate(P,J,W):
    verts=[]; tris=[]; info={}
    for f in ["f_index","f_middle","f_ring","f_pinky","thumb"]:
        for s in "LR":
            pts=[]; wf=np.zeros(len(P))
            for i in (1,2,3):
                w=joint_w(J,W,R.name2joint[f"DEF-{f}.0{i}.{s}"]); wf+=w; wp=w**2
                pts.append((P*wp[:,None]).sum(0)/wp.sum())
            pts.append(pts[2]+(pts[2]-pts[1])*0.9)
            segs=[(pts[i],pts[i+1]) for i in range(3)]
            lens=[np.linalg.norm(b-a) for a,b in segs]; cum=np.array([0,lens[0],lens[0]+lens[1],sum(lens)])
            best_d=np.full(len(P),1e9); best_s=np.zeros(len(P))
            for i,(a,b) in enumerate(segs):
                ab=b-a; L=lens[i]; t=np.clip(((P-a)@ab)/(L*L),0,1); q=a+t[:,None]*ab
                d=np.linalg.norm(P-q,axis=1); m=d<best_d
                best_d[m]=d[m]; best_s[m]=(cum[i]+t[m]*L)/cum[-1]
            base=len(verts); mf=(wf>0.4)&(best_d<0.02); fingertip_s=float(best_s[mf].max())
            len_mm=float(cum[-1]*1000); tip_s=min(0.92,fingertip_s-2.2/len_mm)
            stations=[tip_s-0.155,tip_s-0.105,tip_s-0.06,tip_s-0.028,tip_s]
            wfac=[0.60,0.84,0.90,0.72,0.36]; us=[-1,-0.5,0,0.5,1]
            for si,sf in enumerate(stations):
                d_ =sf*cum[-1]
                for i in range(3):
                    if d_<=cum[i+1] or i==2:
                        t=np.clip((d_-cum[i])/(cum[i+1]-cum[i]),0,1)
                        q=pts[i]+t*(pts[i+1]-pts[i]); dirv=(pts[i+1]-pts[i])/np.linalg.norm(pts[i+1]-pts[i]); break
                dors=np.array([0,0,-1.0]); dors=dors-(dors@dirv)*dirv; dors/=np.linalg.norm(dors)
                lat=np.cross(dirv,dors); lat/=np.linalg.norm(lat)
                mm=(wf>0.4)&(np.abs(best_s-sf)<0.06)&(best_d<0.016)
                r=float(np.percentile(best_d[mm],85)) if mm.sum()>3 else 0.006
                width=0.90*r*wfac[si]
                for u in us:
                    off=np.sqrt(max(r*r-(u*width/2)**2,(0.35*r)**2))+0.0004
                    if si==len(stations)-1: off*=0.60
                    if si==0: off*=0.92
                    verts.append(q+dors*off+lat*(u*width/2))
            for i in range(len(stations)-1):
                for j in range(len(us)-1):
                    a=base+i*len(us)+j; b=a+1; c=a+len(us); d=c+1
                    tris.append([a,c,b]); tris.append([b,c,d])
            info[f"{f}.{s}"]={"tip_s":round(tip_s,3)}
    V=np.array(verts); T=np.array(tris)
    idx=np.array([np.argmin(np.linalg.norm(P-v,axis=1)) for v in V])
    return V,T,J[idx],W[idx],info
VARIANTS={"mangaB":{"delta":0.23,"rhem":35.0},"mangaC":{"delta":0.36,"rhem":34.0}}
T_PTS=np.array([0.25,0.5,0.65,0.8,1.0,1.21]); R_ORIG=np.array([66,58,51,49,56,60.0])
def sleeve_transform(p0,JJ,WW,var):
    p=p0.copy(); dom=JJ[np.arange(len(JJ)),np.argmax(WW,1)]
    r_tgt=np.array([52,44,41,38.5,var["rhem"]+1,var["rhem"]])
    for s in "LR":
        a=bp_(f"DEF-forearm.{s}"); h=bp_(f"DEF-hand.{s}"); ab=h-a; L=np.linalg.norm(ab); u=ab/L
        ids=[R.name2joint[f"DEF-forearm.{s}.001"],R.name2joint[f"DEF-forearm.{s}"]]
        idx=np.where(np.isin(dom,ids))[0]
        rel=p0[idx]-a; t=(rel@u)/L; q=a+t[:,None]*L*u; radial=p0[idx]-q
        f=np.minimum(1.0,np.interp(t,T_PTS,r_tgt)/np.interp(t,T_PTS,R_ORIG))
        f=1-(1-f)*smoothstep(0.25,0.5,t); dt=-var["delta"]*smoothstep(0.35,0.65,t)
        new=a+(t+dt)[:,None]*L*u+radial*f[:,None]
        mm=(t>=0.2)&(t<=1.3); p[idx[mm]]=new[mm]
    return p
def make_glb(variant,manga,outname,niters=6,nalpha=0.5):
    z=np.load(f"{B22}/v22_{variant}.npz"); P,J,W,tri,UV=z["pos"],z["Jn"],z["Wn"],z["tri"],z["uv"]; mask=z["mask"] if "mask" in z else band_mask(P,J,W)[0]
    if len(mask)!=len(P): mask=np.concatenate([mask,np.ones(len(P)-len(mask),bool)])
    # morphs: interpola splits a partir do v14 (novos verts no fim, ordem do build)
    g14=GLB(f"{B14}/proj/cage_v14_mangaB_curta.glb")
    node011=[n for n in g14.g["nodes"] if n.get("name")=="body.011"][0]
    prim011=g14.g["meshes"][node011["mesh"]]["primitives"][0]
    morphs0=[g14.acc(tg["POSITION"]).astype(float) for tg in prim011.get("targets",[])]
    # morph dos splits: vizinho mais proximo no rest v14 (delta suave, banda mao)
    MORPHS=[]
    for m0 in morphs0:
        m=np.zeros((len(P),3)); m[:len(P0)]=m0
        if len(P)>len(P0):
            for i0 in range(len(P0),len(P),128):
                d=np.linalg.norm(P[i0:i0+128,None,:]-P0[None,:,:],axis=2)
                m[i0:i0+128]=m0[np.argmin(d,axis=1)]
        MORPHS.append(m)
    NORM=smooth_normals(P,tri,mask,niters,nalpha)
    V,T,NJ,NW,ninfo=nail_plate(P,J,W)
    glb=R.glb; g=json.loads(json.dumps(glb.g)); bin_data=bytearray(glb.bin)
    def append_acc(arr,comp,typ):
        nonlocal bin_data
        while len(bin_data)%4: bin_data.append(0)
        off=len(bin_data); raw=arr.tobytes(); bin_data+=raw
        g["bufferViews"].append({"buffer":0,"byteOffset":off,"byteLength":len(raw)})
        acc={"bufferView":len(g["bufferViews"])-1,"componentType":comp,"count":len(arr),"type":typ}
        if typ=="VEC3": acc["min"]=arr.min(0).tolist(); acc["max"]=arr.max(0).tolist()
        g["accessors"].append(acc); return len(g["accessors"])-1
    node=[n for n in g["nodes"] if n.get("name")=="body.011"][0]
    prim=g["meshes"][node["mesh"]]["primitives"][0]
    prim["attributes"]["POSITION"]=append_acc(P.astype(np.float32),5126,"VEC3")
    prim["attributes"]["NORMAL"]=append_acc(NORM.astype(np.float32),5126,"VEC3")
    prim["attributes"]["TEXCOORD_0"]=append_acc(UV.astype(np.float32),5126,"VEC2")
    prim["attributes"]["JOINTS_0"]=append_acc(J.astype(np.uint16),5123,"VEC4")
    prim["attributes"]["WEIGHTS_0"]=append_acc(W.astype(np.float32),5126,"VEC4")
    prim["indices"]=append_acc(tri.reshape(-1).astype(np.uint32),5125,"SCALAR")
    prim["targets"]=[{"POSITION":append_acc(mm.astype(np.float32),5126,"VEC3")} for mm in MORPHS]
    var=VARIANTS[manga]
    for n in g["nodes"]:
        if n.get("name")!="body.010": continue
        for pr in g["meshes"][n["mesh"]]["primitives"]:
            p0=glb.acc(pr["attributes"]["POSITION"]).astype(float)
            JJ=glb.acc(pr["attributes"]["JOINTS_0"]).astype(int); WW=glb.acc(pr["attributes"]["WEIGHTS_0"]).astype(float)
            ttri=glb.acc(pr["indices"]).astype(int).reshape(-1,3)
            p=sleeve_transform(p0,JJ,WW,var)
            pr["attributes"]["POSITION"]=append_acc(p.astype(np.float32),5126,"VEC3")
            pr["attributes"]["NORMAL"]=append_acc(normals(p,ttri).astype(np.float32),5126,"VEC3")
    g["materials"].append({"name":"unha_placa_v22","doubleSided":True,
        "pbrMetallicRoughness":{"baseColorFactor":[0.80,0.55,0.56,1.0],"metallicFactor":0.0,"roughnessFactor":0.36}})
    nail_prim={"attributes":{"POSITION":append_acc(V.astype(np.float32),5126,"VEC3"),
        "NORMAL":append_acc(normals(V,T).astype(np.float32),5126,"VEC3"),
        "JOINTS_0":append_acc(NJ.astype(np.uint16),5123,"VEC4"),
        "WEIGHTS_0":append_acc(NW.astype(np.float32),5126,"VEC4")},
        "indices":append_acc(T.reshape(-1).astype(np.uint32),5125,"SCALAR"),
        "material":len(g["materials"])-1}
    g["meshes"].append({"name":"unha_placa_v22","primitives":[nail_prim]})
    g["nodes"].append({"name":"unha_placa_v22","mesh":len(g["meshes"])-1,"skin":0})
    root=g["scenes"][0]["nodes"][0]
    g["nodes"][root].setdefault("children",[]).append(len(g["nodes"])-1)
    g["buffers"][0]["byteLength"]=len(bin_data)
    js=json.dumps(g).encode()
    while len(js)%4: js+=b" "
    while len(bin_data)%4: bin_data.append(0)
    out=struct.pack("<III",0x46546C67,2,12+8+len(js)+8+len(bin_data))
    out+=struct.pack("<II",len(js),0x4E4F534A)+js
    out+=struct.pack("<II",len(bin_data),0x004E4942)+bytes(bin_data)
    open(f"{B22}/proj/{outname}","wb").write(out)
    print(outname,len(out),hashlib.sha256(out).hexdigest(),flush=True)
    return {"sha256":hashlib.sha256(out).hexdigest(),"nail":ninfo,"verts":int(len(P)),"tris":int(len(tri))}
if __name__=="__main__":
    import shutil
    for v in ["controle_prop","retopoA","banda_blow","formaA","formaB"]:
        src=f"{B21}/proj/cage_v21_{v}_mangaB.glb"; dst=f"{B22}/proj/cage_v22_{v}_mangaB.glb"
        shutil.copy(src,dst)
        print(dst,"copia hash-identica v21",hashlib.sha256(open(dst,'rb').read()).hexdigest(),flush=True)
    out={}
    for v,m,o in [("thumbA75","mangaB","cage_v22_thumbA75_mangaB.glb"),
                  ("thumbA","mangaB","cage_v22_thumbA_mangaB.glb"),
                  ("thumbB","mangaB","cage_v22_thumbB_mangaB.glb"),
                  ("thumbA","mangaC","cage_v22_thumbA_mangaC.glb")]:
        out[o]=make_glb(v,m,o)
    json.dump(out,open(f"{B22}/glbs_v22.json","w"),indent=1)
