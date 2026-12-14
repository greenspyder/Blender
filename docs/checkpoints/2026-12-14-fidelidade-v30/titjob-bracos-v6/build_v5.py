"""v5 palma/dorso plano empilhado: alvo explicito de palma (distancia do
centroide/min ao plano de contato da haste + normal PCA vs camera),
dedos juntos (fan menor, curl controlado escalonado), polo/twist proprios
por lado (alto L separado), mao L visivel (punho fora do peito, cotovelo
fora), clip 0/contato, reduzir max_local/peito_in vs v4 alta.
Mao dela propria ligada ao braco (IK dois ossos), nunca flutuante.
So scratch; OH/OJ e alta/baixa abertos p/ Lucas, v5 comparavel a v3/v4.
Refs: polo define plano do cotovelo (rotacao em torno eixo ombro-punho);
twist/pronacao e do antebraco, nao do punho; dedos agrupados c/ curl
escalonado e curvatura nas juntas 1-2 leem naturais (ver RELATORIO)."""
from build_v4 import *
from build_v4 import _posed_idx
import json, copy

def build_v5(kl, kr, pole_l, pole_r, medial=(0.45,0.45), back=(0.0,0.0),
             tilt=(0.0,0.0), curls=None, thumbf=(0.8,0.8), fan=None,
             twist=None, roll=(0.3,0.35)):
    """Como build_v4 mas polo por lado (pole_l/pole_r ja com sinal do lado)
    e twist=(phiL,phiR) pronacao do antebraco compensada no punho."""
    curls = curls or {f:0.2 for f in FINGERS}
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
    for si,(side,kt,pole) in enumerate([('L',kl,pole_l),('R',kr,pole_r)]):
        sgn = 1 if side=='L' else -1; fr = FR0[side]
        a_des = np.array([-sgn*medial[si],-1.0,-back[si]]); a_des/=np.linalg.norm(a_des)
        b_des = np.array([sgn*1.0,tilt[si],roll[si]])
        b_des = b_des-a_des*(b_des@a_des); b_des/=np.linalg.norm(b_des)
        c_des = np.cross(a_des,b_des)
        Rd = np.column_stack([a_des,b_des,c_des])@np.column_stack([fr['a'],fr['b'],fr['c']]).T
        wrist = np.array(kt,float)-Rd@fr['a_vec']
        d,_e = ik_arm(d,side,wrist,tuple(pole),1.0)
        d = apply_world_rot(d,f'DEF-hand.{side}',Rd)
        for f,deg in fan.items():
            g = deg[si] if isinstance(deg,tuple) else deg
            if g:
                d = apply_world_rot(d,f'DEF-{f}.01.{side}',axis_rot(c_des,-g))
    if twist:
        for side,phi in [('L',twist[0]),('R',twist[1])]:
            if not phi: continue
            E = joint(d,f'DEF-forearm.{side}'); W = joint(d,f'DEF-hand.{side}')
            axis = (W-E)/np.linalg.norm(W-E); R = axis_rot(axis,phi)
            d = apply_world_rot(d,f'DEF-forearm.{side}',R)
            d = apply_world_rot(d,f'DEF-hand.{side}',R.T)
    return d

idx_palm = np.where(np.array([n.startswith(('DEF-palm','DEF-hand')) for n in dom]))[0]
pdom = dom[idx_palm]
# arestas braco+mao p/ proxy max_local no sweep (mesmas arestas do metrics)
idx_arm5 = np.unique(np.concatenate([idx_arm,idx_palm]))
_pos_in_arm = {int(v):i for i,v in enumerate(idx_arm5)}
_ea = np.array([( _pos_in_arm[a],_pos_in_arm[b]) for a,b in edges
                if a in _pos_in_arm and b in _pos_in_arm])
_rl_ea = np.linalg.norm(sim.rest[idx_arm5[_ea[:,0]]]-sim.rest[idx_arm5[_ea[:,1]]],axis=1)

def eval5(label,d):
    r = eval4(label,d)
    glob = sim.c.global_mats(d)
    sm = np.stack([glob[j]@sim.c.ibm[k] for k,j in enumerate(sim.c.joints)])
    h = _posed_idx(sm,idx_hand)
    palm_all = _posed_idx(sm,idx_palm)
    arm = _posed_idx(sm,idx_arm5)
    ratio = np.linalg.norm(arm[_ea[:,0]]-arm[_ea[:,1]],axis=1)/np.maximum(_rl_ea,1e-9)
    r['maxloc_arm_proxy'] = round(float(ratio.max()),3)
    r['maxloc_arm_p99_proxy'] = round(float(np.percentile(ratio,99)),3)
    for s in 'LR':
        palm = palm_all[np.array([n.endswith('.'+s) for n in pdom])]
        cen = palm.mean(0)
        _u,sv,vt = np.linalg.svd(palm-cen,full_matrices=False)
        dist,_ = pentree.query(palm)
        yi = int(np.clip(round((cen[1]-0.50)/0.01),0,len(ys)-1))
        front_z = float(prof[yi,1]+prof[yi,3])
        r[f'palm_cen_{s}'] = np.round(cen,3).tolist()
        r[f'palm_mind_{s}_mm'] = round(float(dist.min()*1000),1)
        r[f'palm_contact_{s}'] = int(((dist>0.0008)&(dist<0.009)).sum())
        r[f'palm_normal_absz_{s}'] = round(float(abs(vt[2][2])),3)
        r[f'palm_plane_rms_mm_{s}'] = round(float(sv[2]/np.sqrt(len(palm))*1000),1)
        r[f'palm_cen_gap_front_mm_{s}'] = round(float((cen[2]-front_z)*1000),1)
        yi2 = np.clip(((palm[:,1]-0.50)/0.01).astype(int),0,len(ys)-1)
        ep = ((palm[:,0]-prof[yi2,0])/prof[yi2,2])**2+((palm[:,2]-prof[yi2,1])/prof[yi2,3])**2
        r[f'palm_clip_e1_{s}'] = int((ep<1).sum())
        E=joint(d,f'DEF-forearm.{s}'); W=joint(d,f'DEF-hand.{s}')
        fa=(W-E)/np.linalg.norm(W-E); ha=np.array(r[f'a_dir_{s}'],float)
        r[f'wrist_bend_deg_{s}'] = round(float(np.degrees(np.arccos(np.clip(fa@ha,-1,1)))),1)
        # dedos juntos: dispersao pontas/no, angulo max entre direcoes
        dirs=[]; tips=[]; kns=[]
        for f in FINGERS:
            a=joint(d,f'DEF-{f}.01.{s}'); b=joint(d,f'DEF-{f}.03.{s}')
            dirs.append((b-a)/np.linalg.norm(b-a)); tips.append(b); kns.append(a)
        dirs=np.array(dirs); tips=np.array(tips); kns=np.array(kns)
        angs=[np.degrees(np.arccos(np.clip(dirs[i]@dirs[j],-1,1)))
              for i in range(4) for j in range(i+1,4)]
        r[f'fan_max_deg_{s}'] = round(float(max(angs)),1)
        r[f'tip_spread_x_mm_{s}'] = round(float((tips[:,0].max()-tips[:,0].min())*1000),1)
        r[f'knuckle_spread_x_mm_{s}'] = round(float((kns[:,0].max()-kns[:,0].min())*1000),1)
        # visibilidade/peito por lado: verts mao+braco no elipsoide do lado
        sgn = 1 if s=='L' else -1
        q=(arm-np.array([sgn*0.055,0.71,0.185]))/np.array([0.06,0.075,0.065])
        r[f'breast_in_{s}'] = int((np.linalg.norm(q,axis=1)<0.80).sum())
        hand_s = np.vstack([h[np.array([n.endswith('.'+s) for n in hdom])],palm])
        r[f'hand_zmax_{s}'] = round(float(hand_s[:,2].max()),3)
        r[f'hand_front_frac_{s}'] = round(float((hand_s[:,2]>0.20).mean()),3)
    r['score5'] = score5(r)
    return r

def score5(r):
    # clip 0 duro; palma encostada+plana, dedos juntos, contato, cotovelo
    # fora, peito_in/max_local baixos. Sem afrouxar criterio v4.
    return (r['hand_clip']*2000 + r['hand_deep']*1000
            - r['contact_cap']*2 - r['fingers_contact_ge1']*50
            - r['cover_hi']*0.5 - r['cover_front']*0.3
            - (r['palm_contact_L']+r['palm_contact_R'])*3
            + max(0,r['palm_mind_L_mm']-3)*25 + max(0,r['palm_mind_R_mm']-3)*25
            + (1-r['palm_normal_absz_L'])*300 + (1-r['palm_normal_absz_R'])*300
            + r['fan_max_deg_L']*4 + r['fan_max_deg_R']*4
            - min(r['elbow_out_L'],150)*0.8 - min(r['elbow_out_R'],160)*0.4
            + r['breast_in']*1.2 + max(0,12-r['trunk_mind_mm'])*8
            + max(0,r['maxloc_arm_proxy']-7.1)*120
            + max(0,r['mind_mm']-4)*4
            + (r['palm_clip_e1_L']+r['palm_clip_e1_R'])*6
            + max(0,r['wrist_bend_deg_L']-75)*3 + max(0,r['wrist_bend_deg_R']-75)*3
            - (r['knuckle_L'][1]+r['knuckle_R'][1])*60)
