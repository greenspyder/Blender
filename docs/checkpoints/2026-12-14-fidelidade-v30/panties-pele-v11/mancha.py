import numpy as np
from PIL import Image
from scipy import ndimage
def mancha(path):
 img=np.asarray(Image.open(path).convert('RGB')).astype(int)
 r,g,b=img[:,:,0],img[:,:,1],img[:,:,2]
 pele=(r>150)&(r-b>35)&(r-g>12)&(g-b>8)
 tec=(r>200)&(g>200)&(b>200)
 lab,n=ndimage.label(pele,structure=np.array([[0,1,0],[1,1,1],[0,1,0]]))
 sizes=np.bincount(lab.ravel(),minlength=n+1)
 # perimeter: dilated pele minus pele, label of nearest? approx: boundary pixels of each comp
 # per-pixel: non-pele neighbor count via shifts; perimeter adjacency to tecido
 cercada_px=0; comps=[]
 if n:
  border_labels=set(np.unique(np.concatenate([lab[0],lab[-1],lab[:,0],lab[:,-1]])))-{0}
  # pixels not pele adjacent to a comp: dilate each? vectorized: shift lab
  per_count=np.zeros(n+1); per_tec=np.zeros(n+1)
  for dy,dx in ((1,0),(-1,0),(0,1),(0,-1)):
   shifted=np.roll(lab,(dy,dx),axis=(0,1))
   # mask where shifted is comp and current not pele (perimeter pixel)
   m=(shifted>0)&(~pele)
   # zero wrapped edges
   if dy==1: m[0]=False
   if dy==-1: m[-1]=False
   if dx==1: m[:,0]=False
   if dx==-1: m[:,-1]=False
   np.add.at(per_count,shifted[m],1)
   np.add.at(per_tec,shifted[m&tec],1)
  for i in range(1,n+1):
   if sizes[i]<20 or i in border_labels: continue
   frac=float(per_tec[i]/max(per_count[i],1))
   if frac>=0.5:
    cercada_px+=int(sizes[i]); comps.append((int(sizes[i]),round(frac,2)))
 return {'bruta':round(float(pele.sum()/max(tec.sum(),1)),6),'px_pele':int(pele.sum()),
         'px_tecido':int(tec.sum()),'cercada':round(float(cercada_px/max(tec.sum(),1)),6),
         'px_cercada':int(cercada_px),'comps_cercada':sorted(comps,reverse=True)[:6]}
def max_local(a_path,b_path):
 a=np.asarray(Image.open(a_path).convert('RGB')).astype(float)
 b=np.asarray(Image.open(b_path).convert('RGB')).astype(float)
 d=np.abs(a-b).mean(axis=2)/255.0
 p=np.pad(d,((2,3),(2,3)),mode='edge'); s=p.cumsum(0).cumsum(1); s=np.pad(s,((1,0),(1,0)))
 win=(s[5:,5:]-s[:-5,5:]-s[5:,:-5]+s[:-5,:-5])/25.0
 bg=np.array([41,41,46])
 sa=np.abs(a-bg).max(axis=2)>18; sb=np.abs(b-bg).max(axis=2)>18
 return {'max_local':round(float(win.max()),4),'erro_medio':round(float(d.mean()),4),
         'silhueta_iou':round(float((sa&sb).sum()/max((sa|sb).sum(),1)),4)}
if __name__=='__main__':
 import sys
 for p in sys.argv[1:]: print(p,mancha(p))
