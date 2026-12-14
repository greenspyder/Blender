"""Refino dirigido: clip residual do porte OH/OJ e' SO mindinho (metrics_explore).
Grade pequena: fator extra de curl do mindinho (quat_pow pos-build) x punho
(dy/dz/dx pequenos) x curl base. Tronco posed e' constante (spine intacta)
-> cache da KDTree. Mesmo criterio elipse/contato de build_v2.metrics."""
from search_v2 import fast, posed_sub, idx_trunk, idx_f, idx_arm, fdom
from build_v2 import *
import json, time, itertools

trunk0 = posed_sub(d0, idx_trunk)
trunk_tree = cKDTree(trunk0)

def fast2(label, d):
    f = posed_sub(d, idx_f)
    yi = np.clip(((f[:,1]-0.50)/0.01).astype(int),0,len(ys)-1)
    cx,cz,rx,rz = prof[yi,0],prof[yi,1],prof[yi,2],prof[yi,3]
    e = ((f[:,0]-cx)/rx)**2+((f[:,2]-cz)/rz)**2
    dist,_ = pentree.query(f)
    arm = posed_sub(d, idx_arm)
    breast_in = 0
    for sgn in (1,-1):
        q = (arm-np.array([sgn*0.055,0.71,0.185]))/np.array([0.06,0.075,0.065])
        breast_in += int((np.linalg.norm(q,axis=1)<0.80).sum())
    keep = ~((np.abs(arm[:,0])<0.17)&(arm[:,1]>0.76))
    dd,_ = trunk_tree.query(arm[keep])
    per = {}
    for fn in FINGERS+['thumb']:
        for s in 'LR':
            m = np.array([n.startswith(f'DEF-{fn}') and n.endswith('.'+s) for n in fdom])
            if m.sum():
                per[f'{fn}.{s}'] = {'inside':int((e[m]<1).sum()),
                    'contact':int(((dist[m]>0.0008)&(dist[m]<0.009)).sum())}
    out = {'label':label,'clip':int((e<1).sum()),'deep':int((e<0.45).sum()),
           'contact':int(((dist>0.0008)&(dist<0.009)).sum()),
           'mind_mm':round(float(dist.min()*1000),1),
           'occ':int(((f[:,2]>0.20)&(np.abs(f[:,0])<0.045)&(f[:,1]>0.55)&(f[:,1]<0.76)).sum()),
           'breast_in':breast_in,'trunk_mind_mm':round(float(dd.min()*1000),1),
           'trunk_lt5':int((dd<0.005).sum()),'per':per}
    for side in 'LR':
        S = joint(d,f'DEF-upper_arm.{side}'); E = joint(d,f'DEF-forearm.{side}'); W = joint(d,f'DEF-hand.{side}')
        ang = np.degrees(np.arccos(np.clip((S-E)@(W-E)/np.linalg.norm(S-E)/np.linalg.norm(W-E),-1,1)))
        band = trunk0[np.abs(trunk0[:,1]-E[1])<0.02]
        tw = float(np.abs(band[:,0]).max()) if len(band) else 0
        out[f'elbow_out_{side}'] = round((abs(E[0])-tw)*1000,1)
        out[f'angle_{side}'] = round(float(ang),1)
        out[f'elbow_{side}'] = np.round(E,3).tolist()
        out[f'wrist_{side}'] = np.round(W,3).tolist()
    return out

def pinky_scale(d, pf_l, pf_r):
    d = copy.deepcopy(d)
    for k in d:
        if k.startswith('DEF-f_pinky'):
            pf = pf_l if k.endswith('.L') else pf_r
            d[k]['rot'] = quat_pow(np.array(d[k]['rot'],float),pf).tolist()
    return d

if __name__ == '__main__':
    t0=time.time()
    # sanidade vs metrics_explore (OH clip44 contato73; OJ clip15 contato34)
    for name,args in HJ.items():
        print('base',name,fast2(name,build_variant(*args)),'t',round(time.time()-t0,1),flush=True)
    results={}
    for name,(wl0,wr0,pole,hz0,hx0,curl0) in HJ.items():
        cands=[]
        for pf in (1.0,0.85,0.7,0.55,0.4,1.15):
         for dy in (0.0,0.010,0.020):
          for dz in (0.0,0.010):
           for dx in (0.0,0.008):
            for dcurl in (0.0,-0.07):
                wl=(wl0[0]+dx,wl0[1]+dy,wl0[2]+dz)
                wr=(wr0[0]-dx*0.7,wr0[1]+dy*0.5,wr0[2]+dz)
                try: d=build_variant(wl,wr,pole,hz0,hx0,round(curl0+dcurl,2))
                except AssertionError: continue
                d=pinky_scale(d,pf,pf)
                r=fast2(name,d)
                r.update({'wl':wl,'wr':wr,'pole':pole,'hand_z':hz0,'hand_x':hx0,
                          'curl':round(curl0+dcurl,2),'pinky_factor':pf})
                cands.append(r)
        def score(r):
            return (r['clip']*1000+r['deep']*500-r['contact']*2
                    -min(r['elbow_out_L'],150)*0.5-min(r['elbow_out_R'],170)*0.5
                    +r['breast_in']*1.5+max(0,15-r['trunk_mind_mm'])*5)
        cands.sort(key=score)
        results[name]=cands[:25]
        print(f'== {name} {len(cands)} cands clip0={sum(1 for c in cands if c["clip"]==0)} t={time.time()-t0:.0f}s',flush=True)
        for r in cands[:12]:
            print(' ',{k:r[k] for k in ('clip','deep','contact','mind_mm','occ','breast_in',
                  'trunk_mind_mm','elbow_out_L','elbow_out_R','angle_L','angle_R','wl','wr','curl','pinky_factor')},r['per'],flush=True)
    json.dump(results,open('refine_v2.json','w'),indent=1)
