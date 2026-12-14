"""Etapa1: so fator mindinho sobre dict base OH/OJ (sem rebuild IK).
Etapa2 (se preciso): punho dy/dz/dx poucos valores x melhor pf."""
from refine_v2 import fast2, pinky_scale
from build_v2 import *
import json, time
t0=time.time(); out={}
bases={name:build_variant(*args) for name,args in HJ.items()}
for name,d0v in bases.items():
    rows=[]
    for pf in (1.0,0.9,0.8,0.7,0.6,0.5,0.4,0.3,1.1,1.2):
        r=fast2(name,pinky_scale(d0v,pf,pf)); r['pinky_factor']=pf; rows.append(r)
        print(name,'pf',pf,'clip',r['clip'],'deep',r['deep'],'contato',r['contact'],
              'mind',r['mind_mm'],'occ',r['occ'],'breast_in',r['breast_in'],r['per']['f_pinky.L'],r['per']['f_pinky.R'],'t',round(time.time()-t0),flush=True)
    out[name+'_pinky']=rows
json.dump(out,open('refine2_pinky.json','w'),indent=1)
# etapa2: punho pequeno x pf em volta do melhor clip0 / menor clip
for name,(wl0,wr0,pole,hz0,hx0,curl0) in HJ.items():
    rows=out[name+'_pinky']
    clip0=[r for r in rows if r['clip']==0]
    best_pf=(max(clip0,key=lambda r:r['contact']) if clip0 else min(rows,key=lambda r:(r['clip'],-r['contact'])))['pinky_factor']
    cands=[]
    for dy in (0.0,0.010,0.020):
     for dz in (0.0,0.010):
      for dx in (0.0,0.008):
       for pf in sorted({best_pf,round(best_pf-0.1,2),round(best_pf+0.1,2)}):
        wl=(wl0[0]+dx,wl0[1]+dy,wl0[2]+dz); wr=(wr0[0]-dx*0.7,wr0[1]+dy*0.5,wr0[2]+dz)
        try: d=build_variant(wl,wr,pole,hz0,hx0,curl0)
        except AssertionError: continue
        r=fast2(name,pinky_scale(d,pf,pf))
        r.update({'wl':wl,'wr':wr,'pole':pole,'hand_z':hz0,'hand_x':hx0,'curl':curl0,'pinky_factor':pf})
        cands.append(r)
        print(name,'dy',dy,'dz',dz,'dx',dx,'pf',pf,'clip',r['clip'],'deep',r['deep'],'contato',r['contact'],
              'occ',r['occ'],'breast_in',r['breast_in'],'elbow_out',r['elbow_out_L'],r['elbow_out_R'],'t',round(time.time()-t0),flush=True)
    def score(r):
        return (r['clip']*1000+r['deep']*500-r['contact']*2-min(r['elbow_out_L'],150)*0.5
                -min(r['elbow_out_R'],170)*0.5+r['breast_in']*1.5+max(0,15-r['trunk_mind_mm'])*5)
    cands.sort(key=score); out[name]=cands
    print('==',name,'clip0',sum(1 for c in cands if c['clip']==0),'best',cands[0],flush=True)
json.dump(out,open('refine2_v2.json','w'),indent=1)
