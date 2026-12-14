"""Etapa4 enxuta (contencao CPU): orientacao 18/variante + punho medial/baixo
nas 3 melhores. Salva JSON a cada candidato."""
from refine_v2 import fast2, pinky_scale
from build_v2 import *
import json, time
t0=time.time(); out={}
def score(r):
    return (r['clip']*1000+r['deep']*500-r['contact']*2-min(r['elbow_out_L'],150)*0.5
            -min(r['elbow_out_R'],170)*0.5+r['breast_in']*1.5+max(0,15-r['trunk_mind_mm'])*5)
for name,(wl0,wr0,pole,hz0,hx0,curl0) in HJ.items():
    cands=[]
    def add(wl,wr,hz,hx,curl,pf):
        try: d=build_variant(wl,wr,pole,hz,hx,curl)
        except AssertionError: return
        r=fast2(name,pinky_scale(d,pf,pf))
        r.update({'wl':wl,'wr':wr,'pole':pole,'hand_z':hz,'hand_x':hx,'curl':curl,'pinky_factor':pf})
        cands.append(r); out[name]=sorted(cands,key=score)
        json.dump(out,open('refine4_v2.json','w'),indent=1)
        print(name,'clip',r['clip'],'deep',r['deep'],'contato',r['contact'],'mind',r['mind_mm'],'occ',r['occ'],
              'breast_in',r['breast_in'],'elbow_out',r['elbow_out_L'],r['elbow_out_R'],
              'wl',wl,'hz',hz,'hx',hx,'curl',curl,'pf',pf,'t',round(time.time()-t0),flush=True)
    for curl in (curl0, round(curl0+0.18,2)):
     for hz in (hz0-10,hz0,hz0+10):
      for hx in (hx0-12,hx0,hx0+12):
        add(wl0,wr0,hz,hx,curl,0.75)
    for b in sorted(cands,key=score)[:3]:
        for dx,dy,dz in ((-0.010,0,0),(0,-0.015,0),(-0.010,-0.015,0),(-0.006,0,-0.010)):
            wl=(wl0[0]+dx,wl0[1]+dy,wl0[2]+dz); wr=(wr0[0]-dx*0.7,wr0[1]+dy*0.5,wr0[2]+dz)
            add(wl,wr,b['hand_z'],b['hand_x'],b['curl'],b['pinky_factor'])
    print('==',name,len(cands),'clip0',sum(1 for c in cands if c['clip']==0),'best',out[name][0],flush=True)
