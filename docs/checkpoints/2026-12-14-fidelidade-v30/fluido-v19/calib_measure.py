#!/usr/bin/env python3
"""Medicao rapida calib v16 t10: branco conta/ponta/boca, bege boca, banding."""
import json, sys
from pathlib import Path
from PIL import Image
import numpy as np
B = Path.home() / "workspace/scratch/fluido-v19-2026-12-14"; R = B / "renders"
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
BOCA=(280,680,300,560); PONTA=(380,570,430,720); CONTA=(400,550,590,720)
out={}
for v in sys.argv[1:]:
    p=R/f"{v}_blow_t10.00_frontal.png"
    out[v]={"branco_conta":frac(p,CONTA,"white"),"branco_ponta":frac(p,PONTA,"white"),
      "branco_boca":frac(p,BOCA,"white"),"bege_boca":frac(p,BOCA,"beige"),
      "rosy_boca":frac(p,BOCA,"rosy"),"warm_boca":frac(p,BOCA,"warm"),
      "band_boca":banding(p,BOCA),"band_ponta":banding(p,PONTA),"band_conta":banding(p,CONTA)}
print(json.dumps(out,indent=1))
