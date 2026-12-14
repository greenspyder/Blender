#!/usr/bin/env python3
"""v26 diag: pior aresta f0/D1 v25, canal superior, apice domo, interface maos dela."""
import json, numpy as np
from pathlib import Path
import medir_v26 as M
B=Path(__file__).parent
def disp_full(V,wl,wr,amount,indent,stroke=0):
    off=M.AXIS*(stroke/1000.0); Ac=M.A0+off; abc=M.AB
    d=np.zeros_like(V)
    for w,org,sgn in [(wl,M.BL,-1),(wr,M.BR,1)]:
        d+=w[:,None]*amount*(np.array([sgn*0.009,0.002,0.007])+0.03*(V-org))
    t=np.clip(((V-Ac)@abc)/(abc@abc),0,1); dist=np.linalg.norm(V-(Ac+t[:,None]*abc),axis=1)
    g=np.exp(-0.5*(dist/0.052)**2)*np.clip(1-np.abs(V[:,0])/0.09,0,1)
    g*=M.smoothstep(0.60,0.68,V[:,1])*(1-M.smoothstep(0.90,0.98,V[:,1]))*M.smoothstep(0.0,0.08,V[:,2])
    d[:,0]+=-np.tanh(V[:,0]/0.016)*0.006*g*amount
    d+=M.shelf_disp(V)*max(0.08,1-1.4*amount-0.5*indent)
    if indent: d+=M.indent_disp(V,indent)+M.squeeze_extra(V,indent,amount,Ac,abc)
    return d
out={}
for lab,amount,indent,stroke in [("D1",1.0,1.0,0),("f0",1.22,1.0,-35)]:
    worst=(0,None)
    for nm,V,wl,wr,edges in M.meshes:
        if not nm.startswith('body.011'): continue
        d=disp_full(V,wl,wr,amount,indent,stroke)
        dd=np.linalg.norm(d[edges[:,0]]-d[edges[:,1]],axis=1)
        i=int(dd.argmax())
        if dd[i]>worst[0]: worst=(float(dd[i]),(nm,V[edges[i,0]],V[edges[i,1]],d[edges[i,0]],d[edges[i,1]],float(np.linalg.norm(V[edges[i,0]]-V[edges[i,1]]))))
    nm,a,b,da,db,el=worst[1]
    out[lab]={"max_local_mm":round(worst[0]*1000,3),"mesh":nm,"edge_len_mm":round(el*1000,1),
      "va_mm":[round(float(x*1000),1) for x in a],"vb_mm":[round(float(x*1000),1) for x in b],
      "disp_a_mm":[round(float(x*1000),2) for x in da],"disp_b_mm":[round(float(x*1000),2) for x in db]}
    print(lab,out[lab])
# canal superior: verts body.011 posados+disp D1, faixa y, menor |x| com z>0.16 e dist eixo
Vb=[(V,wl,wr) for nm,V,wl,wr,e in M.meshes if nm.startswith('body.011')][0]
V,wl,wr=Vb
for lab,amount,indent in [("OFF",0,0),("D0",1.0,0),("D075",1.0,0.75),("D1",1.0,1.0)]:
    P=V+disp_full(V,wl,wr,amount,indent)
    bands={}
    for y0,y1 in [(0.70,0.76),(0.76,0.82),(0.82,0.88)]:
        m=(P[:,1]>=y0)&(P[:,1]<y1)&(P[:,2]>0.16)
        bands[f"y{y0}-{y1}"]={"min_ax_mm":round(float(np.abs(P[m,0]).min()*1000),1) if m.any() else None,
          "n_ax_lt32mm":int((np.abs(P[m,0])<0.032).sum()),"zmax_centro_mm":round(float(P[m&(np.abs(P[:,0])<0.02),2].max()*1000),1) if (m&(np.abs(P[:,0])<0.02)).any() else None}
    out[f"canal_{lab}"]=bands; print(lab,bands)
# apice domo por lado (z max, ax 40-130, y 640-800) sem disp e D1
for lab,amount,indent in [("OFF",0,0),("D1",1.0,1.0)]:
    P=V+disp_full(V,wl,wr,amount,indent)
    for s,sgn in [("xplus",1),("xminus",-1)]:
        m=(np.sign(P[:,0])==sgn)&(np.abs(P[:,0])>0.04)&(np.abs(P[:,0])<0.13)&(P[:,1]>0.64)&(P[:,1]<0.80)
        i=np.where(m)[0][np.argmax(P[m,2])]
        out[f"apice_{lab}_{s}_mm"]=[round(float(x*1000),1) for x in P[i]]
    print(lab,out[f"apice_{lab}_xplus_mm"],out[f"apice_{lab}_xminus_mm"])
out["interface_maos_dela"]={"bracos_v5_ref_nos_medio_L_mm":[6,690,184],"R_mm":[-14,630,177],
 "bracos_v6":"sem RELATORIO final ao conferir (build_v6 em curso); maos_v15 sem relatorio final (build em curso)",
 "indent_dele_palma_mm":[100,640,195],"dedos_mm":[68,660,210],
 "nota":"centros dela centrais (ax<15mm) vs indent dele lateral (ax68-100): sem sobreposicao direta; strip medial ax32 e o unico termo que cruza a zona dos dedos dela"}
(B/"out").mkdir(exist_ok=True)
(B/"out/diag_v26.json").write_text(json.dumps(out,indent=1,ensure_ascii=False))
print("ok")
