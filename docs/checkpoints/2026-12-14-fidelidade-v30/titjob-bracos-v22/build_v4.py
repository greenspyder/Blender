"""v4 mao plana empilhada (palma/dorso) mais alta cobrindo haste, tipo V30
f080/f083: dorso p/ camera, dedos estendidos p/ baixo sobre a frente da
haste, maos empilhadas em alturas distintas, contato todos os dedos,
clip 0. Mao dela propria ligada ao braco (IK dois ossos), nunca flutuante.
So scratch; OH/OJ sem decidir."""
from build_v3 import *
import json, copy
from search_v2 import p_morph, idx_f, idx_arm, fdom
from refine_v2 import trunk_tree, trunk0

idx_hand = np.where(hand_mask)[0]
hdom = dom[idx_hand]

def build_v4(kl, kr, pole, medial=(0.3,0.3), back=(0.0,0.0), tilt=(0.0,0.0),
             curls=None, thumbf=(0.9,0.9), fan=None, twist=(-45,45), roll=(0.0,0.0)):
    """kl/kr alvo do no do medio; medial/back/tilt/thumbf/twist por lado (L,R);
    curls dict dedo->fator ou (L,R); fan dict dedo->graus (positivo = ponta
    p/ medial, rotacao em torno do eixo dorsal c)."""
    curls = curls or {f:0.35 for f in FINGERS}
    fan = fan or {}
    d = copy.deepcopy(d0)
    for k in d:
        side = k[-1] if k[-2:] in ('.L','.R') else None
        for f,cf in curls.items():
            if k.startswith(f'DEF-{f}'):
                c = cf[0] if (isinstance(cf,tuple) and side=='L') else cf[1] if isinstance(cf,tuple) else cf
                d[k]['rot'] = quat_pow(np.array(d[k]['rot'],float),c).tolist()
        if k.startswith('DEF-thumb'):
            tf = thumbf[0] if side=='L' else thumbf[1]
            if tf != 1.0:
                d[k]['rot'] = quat_pow(np.array(d[k]['rot'],float),tf).tolist()
    for si,(side,kt) in enumerate([('L',kl),('R',kr)]):
        sgn = 1 if side=='L' else -1; fr = FR0[side]
        a_des = np.array([-sgn*medial[si],-1.0,-back[si]]); a_des/=np.linalg.norm(a_des)
        b_des = np.array([sgn*1.0,tilt[si],roll[si]])  # roll>0: lado indice p/ frente, mindinho envolve a haste p/ tras  # b lateral: c_L=+z e c_R=-z, ambos dorso (c nao e dorso no R); polegar lateral nas duas
        b_des = b_des-a_des*(b_des@a_des); b_des/=np.linalg.norm(b_des)
        c_des = np.cross(a_des,b_des)
        Rd = np.column_stack([a_des,b_des,c_des])@np.column_stack([fr['a'],fr['b'],fr['c']]).T
        wrist = np.array(kt,float)-Rd@fr['a_vec']
        d,_e = ik_arm(d,side,wrist,(sgn*pole[0],pole[1],pole[2]),1.0)
        d = apply_world_rot(d,f'DEF-hand.{side}',Rd)
        # fan: gira cada dedo .01 em torno do eixo dorsal; positivo leva a
        # ponta p/ medial (-b p/ indice; sinal conferido na varredura)
        for f,deg in fan.items():
            g = deg[si] if isinstance(deg,tuple) else deg
            if g:
                d = apply_world_rot(d,f'DEF-{f}.01.{side}',axis_rot(c_des,-g))  # sinal medido sweep4: indice +g = ponta medial nas duas; mindinho usa -g
    if twist:
        for side,phi in [('L',twist[0]),('R',twist[1])]:
            if not phi: continue
            E = joint(d,f'DEF-forearm.{side}'); W = joint(d,f'DEF-hand.{side}')
            axis = (W-E)/np.linalg.norm(W-E); R = axis_rot(axis,phi)
            d = apply_world_rot(d,f'DEF-forearm.{side}',R)
            d = apply_world_rot(d,f'DEF-hand.{side}',R.T)
    return d

def _posed_idx(sm,idx):
    J,W = sim.joints[idx],sim.weights[idx]
    ph = np.concatenate([p_morph[idx],np.ones((len(idx),1))],axis=1)
    return np.einsum('nk,nkij,nj->ni',W,sm[J],ph)[:,:3]

def eval4(label,d):
    r = eval_fast(label,d)
    glob = sim.c.global_mats(d)
    sm = np.stack([glob[j]@sim.c.ibm[k] for k,j in enumerate(sim.c.joints)])
    h = _posed_idx(sm,idx_hand)
    yi = np.clip(((h[:,1]-0.50)/0.01).astype(int),0,len(ys)-1)
    cx,cz,rx,rz = prof[yi,0],prof[yi,1],prof[yi,2],prof[yi,3]
    e = ((h[:,0]-cx)/rx)**2+((h[:,2]-cz)/rz)**2
    dist,_ = pentree.query(h)
    palm = np.array([n.startswith('DEF-hand') for n in hdom])
    # cobertura frontal da haste: mao (palma+dedos) a frente do eixo, faixa util
    cover = int(((h[:,2]>0.195)&(np.abs(h[:,0])<0.05)&(h[:,1]>0.55)&(h[:,1]<0.78)).sum())
    cover_hi = int(((h[:,2]>0.195)&(np.abs(h[:,0])<0.05)&(h[:,1]>0.64)&(h[:,1]<0.78)).sum())
    r.update({'hand_clip':int((e<1).sum()),'hand_deep':int((e<0.45).sum()),
              'palm_contact':int(((dist[palm]>0.0008)&(dist[palm]<0.009)).sum()),
              'palm_mind_mm':round(float(dist[palm].min()*1000),1),
              'cover_front':cover,'cover_hi':cover_hi,
              'fingers_contact_ge1':sum(1 for v in r['per'].values() if v['contact']>=1),
              'fingers_contact_ge3':sum(1 for v in r['per'].values() if v['contact']>=3),
              'contact_min_finger':min(v['contact'] for v in r['per'].values())})
    for s in 'LR':
        fr = hand_frame(d,s)
        r[f'knuckle_{s}'] = np.round(fr['knuckles']['f_middle'],3).tolist()
        r[f'dorsal_c_{s}'] = np.round(fr['c'],3).tolist()
        r[f'a_dir_{s}'] = np.round(fr['a'],3).tolist()
    r['score4'] = score4(r)
    return r

def score4(r):
    return (r['hand_clip']*1000 + r['hand_deep']*500
            - r['contact_cap']*3 - r['fingers_contact_ge3']*60
            - r['fingers_contact_ge1']*40 - r['contact_min_finger']*30
            - r['cover_front']*0.6 - r['cover_hi']*0.8 - r['palm_contact']*1.0
            - r['fingers_down']*10
            - min(r['elbow_out_L'],140)*0.4 - min(r['elbow_out_R'],160)*0.4
            + r['breast_in']*0.7 + max(0,12-r['trunk_mind_mm'])*6
            + max(0,r['mind_mm']-4)*4
            - (r['knuckle_L'][1]+r['knuckle_R'][1])*120)
