"""Etapa3: contato OH/OJ e' SO mindinho; abrir mindinho zera clip e contato.
Buscar contato dos outros dedos: curl maior + hand_z/x + punho medial/baixo,
mindinho pf 0.7-0.85. Grade enxuta, score clip0>contato>cotovelo fora."""
from refine_v2 import fast2, pinky_scale
from build_v2 import *
import json, time
t0=time.time(); out={}
for name,(wl0,wr0,pole,hz0,hx0,curl0) in HJ.items():
    cands=[]
    for curl in (curl0, round(curl0+0.13,2), round(curl0+0.23,2), 1.0):
     for hz in (hz0-10,hz0,hz0+10):
      for hx in (hx0-12,hx0,hx0+12):
       for pf in (0.7,0.8):
        try: d=build_variant(wl0,wr0,pole,hz,hx,curl)
        except AssertionError: continue
        r=fast2(name,pinky_scale(d,pf,pf))
        r.update({'wl':wl0,'wr':wr0,'pole':pole,'hand_z':hz,'hand_x':hx,'curl':curl,'pinky_factor':pf})
        cands.append(r)
    print(name,'orient',len(cands),'clip0',sum(1 for c in cands if c['clip']==0),
          'maxcontato_clip0',max([c['contact'] for c in cands if c['clip']==0],default=None),'t',round(time.time()-t0),flush=True)
    # punho medial/baixo sobre as 6 melhores orientacoes
    def score(r):
        return (r['clip']*1000+r['deep']*500-r['contact']*2-min(r['elbow_out_L'],150)*0.5
                -min(r['elbow_out_R'],170)*0.5+r['breast_in']*1.5+max(0,15-r['trunk_mind_mm'])*5)
    top=sorted(cands,key=score)[:6]
    for b in top:
        for dx in (-0.012,-0.006,0.0):
         for dy in (-0.015,0.0,0.010):
          for dz in (-0.010,0.0):
            if dx==dy==dz==0: continue
            wl=(wl0[0]+dx,wl0[1]+dy,wl0[2]+dz); wr=(wr0[0]-dx*0.7,wr0[1]+dy*0.5,wr0[2]+dz)
            try: d=build_variant(wl,wr,pole,b['hand_z'],b['hand_x'],b['curl'])
            except AssertionError: continue
            r=fast2(name,pinky_scale(d,b['pinky_factor'],b['pinky_factor']))
            r.update({'wl':wl,'wr':wr,'pole':pole,'hand_z':b['hand_z'],'hand_x':b['hand_x'],
                      'curl':b['curl'],'pinky_factor':b['pinky_factor']})
            cands.append(r)
    cands.sort(key=score); out[name]=cands[:30]
    print('==',name,len(cands),'clip0',sum(1 for c in cands if c['clip']==0),'t',round(time.time()-t0),flush=True)
    for r in cands[:10]:
        print(' ',{k:r[k] for k in ('clip','deep','contact','mind_mm','occ','breast_in','trunk_mind_mm',
              'elbow_out_L','elbow_out_R','angle_L','angle_R','wl','wr','hand_z','hand_x','curl','pinky_factor')},
              {k:v for k,v in r['per'].items() if v['inside'] or v['contact']},flush=True)
    json.dump(out,open('refine3_v2.json','w'),indent=1)
