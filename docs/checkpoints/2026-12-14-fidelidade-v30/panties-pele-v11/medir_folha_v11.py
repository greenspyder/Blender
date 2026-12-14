#!/usr/bin/env python3
"""Metricas render v11 (mesmas definicoes v10 p/ comparabilidade).
Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.
"""
import json, os
import numpy as np
from PIL import Image
from scipy import ndimage
from mancha import max_local, mancha
B="/home/hatch/workspace/scratch/panties-pele-v11-2026-12-14"
CLAUSE="Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."
def comps(mask,min_px=40):
    lab,n=ndimage.label(mask,structure=np.array([[0,1,0],[1,1,1],[0,1,0]]))
    out=[]
    for i,sl in enumerate(ndimage.find_objects(lab),1):
        area=int((lab[sl]==i).sum())
        if area>=min_px:
            out.append(dict(px=area,bbox=[int(sl[1].start),int(sl[0].start),int(sl[1].stop),int(sl[0].stop)]))
    return sorted(out,key=lambda c:-c['px'])
def lateral(path):
    img=np.asarray(Image.open(path).convert('RGB')).astype(int)
    r,g,b=img[:,:,0],img[:,:,1],img[:,:,2]
    pele=(r>150)&(r-b>35)&(r-g>12)&(g-b>8)
    cs=comps(pele,40)
    lat=[c for c in cs if c['bbox'][2]<300 or c['bbox'][0]>430]
    cen=[c for c in cs if not (c['bbox'][2]<300 or c['bbox'][0]>430)]
    return dict(px_pele_total=int(pele.sum()),px_lateral=sum(c['px'] for c in lat),
                comps_laterais=lat[:8],px_central_maior=max([c['px'] for c in cen],default=0))
def diag(path):
    img=np.asarray(Image.open(path).convert('RGB')).astype(int)
    r,g,b=img[:,:,0],img[:,:,1],img[:,:,2]
    out={}
    for name,mask in [("dress_vermelho",(r>180)&(g<90)&(b<90)),("pele_azul",(b>180)&(r<110)&(g<160))]:
        cs=comps(mask,40); lat=[c for c in cs if c['bbox'][2]<300 or c['bbox'][0]>430]
        out[name]=dict(px_total=int(mask.sum()),px_lateral=sum(c['px'] for c in lat),comps_laterais=lat[:8])
    return out
tags=["v11h","v11i","v11j","v11k","v11l","v11m","v11n","v11o"]
# referencia render mesma camera: v11a-d/f base v8h (sem render v8h nesta frente;
# ref v9a/v10j/antes de ref_v10) -> max_local vs v10j e vs v9a declarados
M={"clausula":CLAUSE}
for view in ["hip_post","hip_below"]:
    M[f"ass_semroupa_{view}"]={}
    for t in ["antes","v9a","v10j"]:
        p=f"{B}/ref_v10/{t}_ass_semroupa_{view}.png"
        if os.path.exists(p): M[f"ass_semroupa_{view}"][t]=dict(manchas=lateral(p),fonte="ref_v10 mesma camera/luz")
    for t in tags:
        p=f"{B}/renders/{t}_ass_semroupa_{view}.png"
        e=dict(manchas=lateral(p))
        e["max_local_vs_v10j"]=max_local(f"{B}/ref_v10/v10j_ass_semroupa_{view}.png",p)
        e["max_local_vs_v9a"]=max_local(f"{B}/ref_v10/v9a_ass_semroupa_{view}.png",p)
        M[f"ass_semroupa_{view}"][t]=e
    M[f"diag_camadas_{view}"]={"v10j":diag(f"{B}/ref_v10/diag_v10j_ass_comroupa_{view}.png")}
    for t in ["v11h","v11m"]:
        M[f"diag_camadas_{view}"][t]=diag(f"{B}/renders_diag/diag_{t}_ass_comroupa_{view}.png")
    M[f"ass_comroupa_{view}"]={t:dict(cercada=mancha(f"{B}/renders/{t}_ass_comroupa_{view}.png")) for t in tags}
    M[f"ass_comroupa_{view}"]["v10j"]=dict(cercada=mancha(f"{B}/ref_v10/v10j_ass_comroupa_{view}.png"),fonte="ref_v10")
for pose in ["titjob","base"]:
    M[f"regressao_{pose}"]=dict(
        max_local_v9a_v11h=max_local(f"{B}/ref_v10/v9a_{pose}_semroupa_back.png",f"{B}/renders/v11h_{pose}_semroupa_back.png"),
        max_local_v9a_v11m=max_local(f"{B}/ref_v10/v9a_{pose}_semroupa_back.png",f"{B}/renders/v11m_{pose}_semroupa_back.png"))
json.dump(M,open(B+"/metricas_render.json","w"),indent=1,ensure_ascii=False)
for view in ["hip_post","hip_below"]:
    print(view,"mancha lateral px",{t:M[f"ass_semroupa_{view}"][t]["manchas"]["px_lateral"] for t in M[f"ass_semroupa_{view}"]})
    print(view,"central maior",{t:M[f"ass_semroupa_{view}"][t]["manchas"]["px_central_maior"] for t in M[f"ass_semroupa_{view}"]})
    print(view,"diag dress lat",{t:M[f"diag_camadas_{view}"][t]["dress_vermelho"]["px_lateral"] for t in M[f"diag_camadas_{view}"]})
    print(view,"max_local vs v10j",{t:M[f"ass_semroupa_{view}"][t].get("max_local_vs_v10j",{}).get("max_local") for t in tags})
print("reg",M["regressao_titjob"],M["regressao_base"])
