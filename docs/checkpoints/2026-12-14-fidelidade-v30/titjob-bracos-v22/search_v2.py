"""Busca dose OH/OJ clip 0: grade em punho L/R + hand_z/x + curl, polo H/J
preservado. Metrica rapida (subset LBS, morphs pre-aplicados) = mesmo
criterio de build_v2.metrics (elipse por faixa y, contato 1-9mm)."""
from build_v2 import *
import json, itertools, time

# rest com morphs MW_O pre-aplicados
p_morph = sim.rest.copy()
names = sim.prim['_names']
for ti,t in enumerate(sim.prim['targets']):
    w = MW_O.get(names[ti],0.0)
    if w and 'POSITION' in t:
        p_morph = p_morph + w*acc_data(sim.c.js,sim.c.bin,t['POSITION']).astype(float)

idx_f = np.where(sim.fing_mask)[0]
idx_arm = np.where(arm_mask|hand_mask)[0]
idx_trunk = np.where(trunk_mask)[0]
fdom = dom[idx_f]

def posed_sub(d, idx):
    sm = sim.c.skin_mats(d)
    J, W = sim.joints[idx], sim.weights[idx]
    M = sm[J]
    ph = np.concatenate([p_morph[idx],np.ones((len(idx),1))],axis=1)
    return np.einsum('nk,nkij,nj->ni',W,M,ph)[:,:3]

def fast(label, d):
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
    trunk = posed_sub(d, idx_trunk)
    keep = ~((np.abs(arm[:,0])<0.17)&(arm[:,1]>0.76))
    dd,_ = cKDTree(trunk).query(arm[keep])
    out = {'label':label,'clip':int((e<1).sum()),'deep':int((e<0.45).sum()),
           'contact':int(((dist>0.0008)&(dist<0.009)).sum()),
           'mind_mm':round(float(dist.min()*1000),1),
           'occ':int(((f[:,2]>0.20)&(np.abs(f[:,0])<0.045)&(f[:,1]>0.55)&(f[:,1]<0.76)).sum()),
           'breast_in':breast_in,'trunk_mind_mm':round(float(dd.min()*1000),1),
           'trunk_lt5':int((dd<0.005).sum())}
    for side in 'LR':
        S = joint(d,f'DEF-upper_arm.{side}'); E = joint(d,f'DEF-forearm.{side}'); W = joint(d,f'DEF-hand.{side}')
        ang = np.degrees(np.arccos(np.clip((S-E)@(W-E)/np.linalg.norm(S-E)/np.linalg.norm(W-E),-1,1)))
        band = trunk[np.abs(trunk[:,1]-E[1])<0.02]
        tw = float(np.abs(band[:,0]).max()) if len(band) else 0
        out[f'elbow_out_{side}'] = round((abs(E[0])-tw)*1000,1)
        out[f'angle_{side}'] = round(float(ang),1)
        out[f'elbow_{side}'] = np.round(E,3).tolist()
    return out

if __name__ == '__main__':
    t0 = time.time()
    # sanidade fast vs metrics completo
    d = build_variant(*HJ['OH'])
    print('fast OH', fast('OH',d), 't', round(time.time()-t0,2))
    results = {}
    for name,(wl0,wr0,pole,hz0,hx0,curl0) in HJ.items():
        cands = []
        # grade: deslocamentos do punho L (lado do clip) e R, hand_z/x, curl
        for dxl in (0.0,0.008,0.016):
         for dyl in (0.0,0.015,0.030,0.045):
          for dzl in (0.0,0.010,0.020):
           for hz in (hz0, hz0+8):
            for hx in (hx0, hx0-10, hx0+8):
             for curl in (curl0, curl0+0.08, curl0-0.07):
                wl = (wl0[0]+dxl, wl0[1]+dyl, wl0[2]+dzl)
                wr = (wr0[0]-dxl*0.7, wr0[1]+dyl*0.5, wr0[2]+dzl)
                try:
                    d = build_variant(wl,wr,pole,hz,hx,curl)
                except AssertionError:
                    continue
                r = fast(name,d)
                r.update({'wl':wl,'wr':wr,'pole':pole,'hand_z':hz,'hand_x':hx,'curl':round(curl,2)})
                cands.append(r)
        # score: clip 0 primeiro, contato, cotovelo fora, peito dentro baixo
        def score(r):
            return (r['clip']*1000 + r['deep']*500 - r['contact']*2
                    - min(r['elbow_out_L'],150)*0.5 - min(r['elbow_out_R'],170)*0.5
                    + r['breast_in']*1.5 + max(0,15-r['trunk_mind_mm'])*5)
        cands.sort(key=score)
        results[name] = cands[:25]
        print(f'== {name} {len(cands)} cands, clip0={sum(1 for c in cands if c["clip"]==0)} t={time.time()-t0:.0f}s')
        for r in cands[:12]:
            print(' ', {k:r[k] for k in ('clip','deep','contact','mind_mm','occ','breast_in',
                  'trunk_mind_mm','elbow_out_L','elbow_out_R','angle_L','angle_R','wl','wr','hand_z','hand_x','curl')})
    json.dump(results,open('search_v2.json','w'),indent=1)
