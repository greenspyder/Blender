#!/usr/bin/env python3
"""Medicao calib v24: blow t10 (branco conta/ponta/boca, bege/warm,
banding, linha_h) + cum t13 close (branco/bege barriga, banding)."""
import json, sys
from pathlib import Path
from PIL import Image
import numpy as np
B = Path.home() / "workspace/scratch/fluido-v24-2026-12-14"; R = B / "renders"
def load(p): return np.asarray(Image.open(p).convert("RGB")).astype(float)
def frac(path, roi, kind):
    im = load(path); x0,x1,y0,y1 = roi; c = im[y0:y1,x0:x1]; r,g,b = c[...,0],c[...,1],c[...,2]
    if kind=="white": m=(c>235).all(axis=2)
    elif kind=="beige": m=(r>150)&(r<225)&(np.abs(r-g)<28)&(g-b>4)&(g-b<45)
    elif kind=="rosy": m=(r>160)&(r-b>22)&(g-b>8)&(r-g>3)
    elif kind=="warm": m=(c.mean(axis=2)>150)&(r-b>12)
    return round(float(m.mean())*100,2)
def banding(path, roi):
    im=load(path); x0,x1,y0,y1=roi; lum=im[y0:y1,x0:x1].mean(axis=2)
    mask=lum[:,:-1]>150; dx=np.abs(np.diff(lum,axis=1))[mask]
    step=float(((dx>=6)&(dx<=24)).mean()); nonflat=float((dx>=1).mean())
    return [round(step*100,2), round(step/max(nonflat,1e-9)*100,2)]
def linha_h(path, roi):
    im=load(path); x0,x1,y0,y1=roi; lum=im[y0:y1,x0:x1].mean(axis=2)
    mask=lum[:-1,:]>150; dy=np.abs(np.diff(lum,axis=0)); d=dy[mask]
    rowmean=np.where(mask,dy,0).sum(axis=1)/np.maximum(mask.sum(axis=1),1)
    return [round(float(((d>=6)&(d<=24)).mean())*100,2),
            round(float(rowmean.max()),2), int(rowmean.argmax())+y0]
BOCA=(280,680,300,560); PONTA=(380,570,430,720); CONTA=(400,550,590,720)
BARRIGA=(520,780,210,430)
out={"_clausula": "Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."}
for v in sys.argv[1:]:
    p=R/f"{v}_blow_t10.00_frontal.png"; q=R/f"{v}_cum_t13.00_close.png"
    d={"branco_conta":frac(p,CONTA,"white"),"branco_ponta":frac(p,PONTA,"white"),
      "branco_boca":frac(p,BOCA,"white"),"bege_boca":frac(p,BOCA,"beige"),
      "rosy_boca":frac(p,BOCA,"rosy"),"warm_boca":frac(p,BOCA,"warm"),
      "warm_conta":frac(p,CONTA,"warm"),"warm_ponta":frac(p,PONTA,"warm"),
      "band_boca":banding(p,BOCA),"band_ponta":banding(p,PONTA),"band_conta":banding(p,CONTA),
      "linha_h_ponta":linha_h(p,PONTA),"linha_h_conta":linha_h(p,CONTA)}
    if q.exists():
        d.update({"cum_branco_barriga":frac(q,BARRIGA,"white"),
          "cum_bege_barriga":frac(q,BARRIGA,"beige"),
          "cum_band_barriga":banding(q,BARRIGA)})
    out[v]=d
print(json.dumps(out,indent=1,ensure_ascii=False))
