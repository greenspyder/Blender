#!/usr/bin/env python3
# Mede em render: centroide boca vermelha / anel rosa / haste escura (px).
import sys, json
import numpy as np
from PIL import Image
def medir(path):
    im=np.array(Image.open(path).convert("RGB")).astype(int)
    r,g,b=im[:,:,0],im[:,:,1],im[:,:,2]
    masks={
      "red_mouth":(r>70)&(r<175)&(g<85)&(b<95)&(r-g>45),
      "pink_ring":(r>140)&(g>70)&(g<145)&(b>70)&(r-g>50),
      "dark_shaft":(r>25)&(r<115)&(g<75)&(b<70)&(r-g>18)&(r-b>22),
    }
    out={}
    for k,m in masks.items():
        ys,xs=np.where(m)
        out[k]={"n":int(len(xs)),
                "centroid":[round(float(xs.mean()),1),round(float(ys.mean()),1)] if len(xs) else None,
                "bbox":[int(xs.min()),int(xs.max()),int(ys.min()),int(ys.max())] if len(xs) else None}
    if out["dark_shaft"]["centroid"] and out["pink_ring"]["centroid"]:
        sc=out["dark_shaft"]["centroid"]; pc=out["pink_ring"]["centroid"]
        out["shaft_minus_ring_px"]=[round(sc[0]-pc[0],1),round(sc[1]-pc[1],1)]
    if out["red_mouth"]["centroid"] and out["pink_ring"]["centroid"]:
        rc=out["red_mouth"]["centroid"]; pc=out["pink_ring"]["centroid"]
        out["red_minus_ring_px"]=[round(rc[0]-pc[0],1),round(rc[1]-pc[1],1)]
    return out
if __name__=="__main__":
    print(json.dumps({p:medir(p) for p in sys.argv[1:]},indent=1))
