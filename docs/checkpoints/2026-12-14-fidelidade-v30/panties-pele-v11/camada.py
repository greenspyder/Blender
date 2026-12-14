#!/usr/bin/env python3
"""v9 pele x casaco: posar camadas (todos fragmentos/prims) com pesos driver
do probe v8 + corr_ass_costura_v8 t=1 so ass; frame quadril; clearance em
grade (L,U) Pmax por camada; costura pares coincidentes bind.
Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.
"""
import json
import numpy as np
from glb_lib import GLB, Poser
B="/home/hatch/workspace/scratch/panties-pele-v11-2026-12-14"
CLAUSE="Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."
DRIVER={
 "ass":{"corr_breast_titjob_l":0.0,"corr_breast_titjob_r":0.0890175648886284,
        "corr_hip_flex_ass":0.999941831214893,"corr_hip_flex_ride":0.000120662197137147,
        "corr_torso_titjob":0.00596971400384394,"corr_ass_costura_v8":1.0,
        "corr_ass_casaco_v9":1.0,"corr_ass_casaco_v10":1.0},
 "base":{"corr_breast_titjob_l":0.0122465974271826,"corr_breast_titjob_r":0.0077735715922671,
         "corr_hip_flex_ass":0.000471541495195044,"corr_hip_flex_ride":0.0,
         "corr_torso_titjob":0.0,"corr_ass_costura_v8":0.0,"corr_ass_casaco_v9":0.0,"corr_ass_casaco_v10":0.0},
 "titjob":{"corr_breast_titjob_l":0.466198087542573,"corr_breast_titjob_r":0.279216496207177,
           "corr_hip_flex_ass":0.199996854585707,"corr_hip_flex_ride":0.0,
           "corr_torso_titjob":0.681555605290381,"corr_ass_costura_v8":0.0,
           "corr_ass_casaco_v9":0.0,"corr_ass_casaco_v10":0.0},
}
FAM={"pele":"body.011_nova","casaco":"body.010","dress":"dress.001","panties":"panties.001"}
def fam_of(name):
    for k,f in FAM.items():
        if name==f or name.startswith(f+"_"): return k
    return None
def dict_dir(tag):
    if tag.startswith(("v8","v9","v10","v11")): return B+f"/proj/dicts_{tag}"
    return B+"/proj/dicts931"
def load_posed(tag,pose="ass",glb=None):
    """Retorna dict fam -> dict(bind,posed,idx_global_offset...) concatenado,
    mais frame (hip,lat,up,post) e lista de prims (mesh,prim,bind,posed,fam)."""
    glb=glb or GLB(B+f"/proj/{tag}.glb")
    poser=Poser(glb,B+"/proj/aux_driver.gd")
    d=json.load(open(dict_dir(tag)+f"/{pose}.json"))
    poser.global_poses(d)
    hip=(poser.by_name["DEF-thigh.L"][:3,3]+poser.by_name["DEF-thigh.R"][:3,3])/2
    up=poser.by_name["DEF-spine.003"][:3,3]-hip; up/=np.linalg.norm(up)
    lat=poser.by_name["DEF-thigh.L"][:3,3]-poser.by_name["DEF-thigh.R"][:3,3]; lat/=np.linalg.norm(lat)
    post=np.cross(up,lat); post/=np.linalg.norm(post)
    lat=np.cross(post,up); lat/=np.linalg.norm(lat)
    w=DRIVER[pose]; prims=[]; fams={}
    for m in glb.g['meshes']:
        fam=fam_of(m['name'])
        if not fam: continue
        tn=list((m.get('extras') or {}).get('targetNames') or [])
        for pi,pr in enumerate(m['primitives']):
            if 'JOINTS_0' not in pr['attributes']: continue
            pos=glb.acc(pr['attributes']['POSITION']).astype(float)
            J=glb.acc(pr['attributes']['JOINTS_0']).astype(int)
            W=glb.acc(pr['attributes']['WEIGHTS_0']).astype(float)
            delta=np.zeros_like(pos)
            for ti,name in enumerate(tn):
                if w.get(name,0) and pr.get('targets') and ti<len(pr['targets']):
                    delta+=w[name]*glb.acc(pr['targets'][ti]['POSITION']).astype(float)
            posed=poser.skin_verts(pos,J,W,delta)
            idx=glb.acc(pr['indices']).astype(int).reshape(-1,3) if 'indices' in pr else np.zeros((0,3),int)
            rec=dict(mesh=m['name'],prim=pi,fam=fam,bind=pos,posed=posed,idx=idx,J=J,W=W)
            prims.append(rec)
            f=fams.setdefault(fam,dict(bind=[],posed=[],idx=[]))
            off=sum(len(x) for x in f['bind'])
            f['bind'].append(pos); f['posed'].append(posed); f['idx'].append(idx+off)
    for f in fams.values():
        f['bind']=np.vstack(f['bind']); f['posed']=np.vstack(f['posed'])
        f['idx']=np.vstack(f['idx']) if f['idx'] else np.zeros((0,3),int)
    return dict(glb=glb,poser=poser,hip=hip,lat=lat,up=up,post=post,prims=prims,fams=fams)
def lup(P,posed):
    rel=posed-P['hip']
    return rel@P['lat'],rel@P['up'],rel@P['post']
def clearance_grid(P,inner="pele",outer="casaco",cell=0.02):
    """Grade (L,U) celula 20mm na regiao posterior do bind do inner:
    poke = Pmax_inner - Pmax_outer >0 nas celulas com outer presente.
    Retorna resumo + piores celulas (L,U mm, poke mm)."""
    bi=P['fams'][inner]['bind']; Li,Ui,Pi=lup(P,P['fams'][inner]['posed'])
    bo=P['fams'][outer]['bind']; Lo,Uo,Po=lup(P,P['fams'][outer]['posed'])
    # regiao: bind posterior quadril (mesma janela v8 ampliada inferior/lateral)
    mi=(bi[:,2]<-0.01)&(bi[:,1]>0.78)&(bi[:,1]<1.20)&(np.abs(bi[:,0])<0.30)
    mo=(bo[:,2]<-0.01)&(bo[:,1]>0.78)&(bo[:,1]<1.20)&(np.abs(bo[:,0])<0.30)
    def grid(L,U,Pv,m):
        g={}
        keys=np.stack([np.floor(L[m]/cell),np.floor(U[m]/cell)],1).astype(int)
        for k,v in zip(map(tuple,keys),Pv[m]):
            if k not in g or v>g[k]: g[k]=v
        return g
    gi=grid(Li,Ui,Pi,mi); go=grid(Lo,Uo,Po,mo)
    cells=[]
    for k in gi:
        if k in go:
            cells.append((k[0]*cell*1000,k[1]*cell*1000,(gi[k]-go[k])*1000))
    cells.sort(key=lambda c:-c[2])
    poke=[c for c in cells if c[2]>2.0]
    return dict(celulas_com_outer=len(cells),celulas_poke_gt2mm=len(poke),
                poke_max_mm=round(cells[0][2],1) if cells else None,
                poke_p95_mm=round(float(np.percentile([c[2] for c in cells],95)),1) if cells else None,
                gap_med_mm=round(float(np.median([-c[2] for c in cells])),1) if cells else None,
                piores=[[round(a),round(b),round(c,1)] for a,b,c in cells[:8]])
def seam(P):
    """Pares coincidentes no bind entre fragmentos casaco/dress (v8: 2332),
    separacao posada. Hash bind arredondado 1e-6."""
    pts={}
    for r in P['prims']:
        if r['fam'] not in ("casaco","dress"): continue
        for i,p in enumerate(r['bind']):
            key=tuple(np.round(p,6))
            pts.setdefault(key,[]).append(r['posed'][i])
    seps=[]
    for v in pts.values():
        if len(v)>1:
            v=np.array(v); seps.append(np.linalg.norm(v-v[0],axis=1).max())
    seps=np.array(seps)*1000
    return dict(pares=int(len(seps)),med_mm=round(float(np.median(seps)),3) if len(seps) else None,
                p90_mm=round(float(np.percentile(seps,90)),3) if len(seps) else None,
                max_mm=round(float(seps.max()),3) if len(seps) else None)
def sulco_edge(P,fam="pele"):
    f=P['fams'][fam]; pos=f['bind']; L,U,Pv=lup(P,f['posed'])
    reg=(pos[:,2]<-0.02)&(pos[:,1]>0.93)&(pos[:,1]<1.10)&(np.abs(pos[:,0])<0.17)
    cen=reg&(np.abs(pos[:,0])<0.02); dom=reg&(np.abs(pos[:,0])>0.055)&(np.abs(pos[:,0])<0.115)
    idx=f['idx']; tri=np.array([t for t in idx if reg[t].all()]) if reg.sum() else np.zeros((0,3),int)
    es=None
    if len(tri):
        sp=f['posed']
        ep=np.linalg.norm(sp[tri[:,0]]-sp[tri[:,1]],axis=1); eb=np.linalg.norm(pos[tri[:,0]]-pos[tri[:,1]],axis=1)
        es=round(float(np.percentile(ep/np.maximum(eb,1e-9),95)),2)
    # relevo casaco: P95 domo - P95 centro (se houver centro) e largura cunha:
    return dict(Pcen_mm=round(float(np.percentile(Pv[cen],95)*1000),1) if cen.sum()>3 else None,
                Pdom_mm=round(float(np.percentile(Pv[dom],95)*1000),1) if dom.sum()>3 else None,
                sulco_mm=round(float((np.percentile(Pv[dom],95)-np.percentile(Pv[cen],95))*1000),1) if cen.sum()>3 and dom.sum()>3 else None,
                n_cen=int(cen.sum()),n_dom=int(dom.sum()),edge_p95=es)
