"""v3 reorientacao mao dela: Euler mundo (x,y,z) pos-IK + curl por dedo.
Objetivo V30: dedos p/ baixo ao longo haste, palma encostada, contato
indice/medio/anelar/polegar, clip0, cotovelos fora. So scratch."""
from refine_v2 import fast2
from build_v2 import *
import json, copy

def build_v3(wl,wr,pole,hx,hy,hz,curls,thumbf=1.0):
    # curls dict finger->factor (escala rotacao base O1); polegar thumbf
    d=copy.deepcopy(d0)
    for k in d:
        for f,cf in curls.items():
            if k.startswith(f'DEF-{f}'):
                d[k]['rot']=quat_pow(np.array(d[k]['rot'],float),cf).tolist()
        if k.startswith('DEF-thumb') and thumbf!=1.0:
            d[k]['rot']=quat_pow(np.array(d[k]['rot'],float),thumbf).tolist()
    for side,w in [('L',wl),('R',wr)]:
        sgn=1 if side=='L' else -1
        d,_=ik_arm(d,side,w,(sgn*pole[0],pole[1],pole[2]),1.0)
        R=axis_rot([0,0,1],-hz*sgn)@axis_rot([0,1,0],hy*sgn)@axis_rot([1,0,0],hx)
        d=apply_world_rot(d,f'DEF-hand.{side}',R)
    return d

def eval3(label,d):
    r=fast2(label,d)
    # contato diversificado: cap 40/dedo (10 dedos), bonus dedos c/ contato>=5
    caps=sum(min(v['contact'],40) for v in r['per'].values())
    nf=sum(1 for v in r['per'].values() if v['contact']>=5)
    tips={}
    down=0
    for s in 'LR':
        for f in ['f_index','f_middle','f_ring','f_pinky','thumb']:
            a=joint(d,f'DEF-{f}.01.{s}'); b=joint(d,f'DEF-{f}.03.{s}')
            tips[f'{f}.{s}']=[round(float(x),3) for x in b]
            if f!='thumb' and b[1]<a[1]-0.01: down+=1
    r.update({'contact_cap':caps,'fingers_contact_ge5':nf,'tips':tips,'fingers_down':down})
    return r

def score3(r):
    return (r['clip']*1000+r['deep']*500-r['contact_cap']*3-r['fingers_contact_ge5']*25
            -r['fingers_down']*15-min(r['elbow_out_L'],140)*0.4-min(r['elbow_out_R'],160)*0.4
            +r['breast_in']*1.0+max(0,12-r['trunk_mind_mm'])*6+max(0,r['mind_mm']-4)*4)

# --- eval rapido: 1 global_mats por candidato ---
from search_v2 import p_morph, idx_f, idx_arm, fdom
from refine_v2 import trunk_tree, trunk0
def _posed_idx(sm,idx):
    J,W=sim.joints[idx],sim.weights[idx]
    ph=np.concatenate([p_morph[idx],np.ones((len(idx),1))],axis=1)
    return np.einsum('nk,nkij,nj->ni',W,sm[J],ph)[:,:3]
def eval_fast(label,d):
    glob=sim.c.global_mats(d)
    sm=np.stack([glob[j]@sim.c.ibm[k] for k,j in enumerate(sim.c.joints)])
    def J(name): return glob[sim.c.name2node[name]][:3,3]
    f=_posed_idx(sm,idx_f)
    yi=np.clip(((f[:,1]-0.50)/0.01).astype(int),0,len(ys)-1)
    cx,cz,rx,rz=prof[yi,0],prof[yi,1],prof[yi,2],prof[yi,3]
    e=((f[:,0]-cx)/rx)**2+((f[:,2]-cz)/rz)**2
    dist,_=pentree.query(f)
    arm=_posed_idx(sm,idx_arm)
    breast_in=sum(int((np.linalg.norm((arm-np.array([sgn*0.055,0.71,0.185]))/np.array([0.06,0.075,0.065]),axis=1)<0.80).sum()) for sgn in (1,-1))
    keep=~((np.abs(arm[:,0])<0.17)&(arm[:,1]>0.76))
    dd,_=trunk_tree.query(arm[keep])
    per={}
    for fn in FINGERS+['thumb']:
        for s in 'LR':
            m=np.array([n.startswith(f'DEF-{fn}') and n.endswith('.'+s) for n in fdom])
            per[f'{fn}.{s}']={'inside':int((e[m]<1).sum()),'contact':int(((dist[m]>0.0008)&(dist[m]<0.009)).sum()),
                              'mind_mm':round(float(dist[m].min()*1000),1)}
    out={'label':label,'clip':int((e<1).sum()),'deep':int((e<0.45).sum()),
         'contact':int(((dist>0.0008)&(dist<0.009)).sum()),'mind_mm':round(float(dist.min()*1000),1),
         'occ':int(((f[:,2]>0.20)&(np.abs(f[:,0])<0.045)&(f[:,1]>0.55)&(f[:,1]<0.76)).sum()),
         'breast_in':breast_in,'trunk_mind_mm':round(float(dd.min()*1000),1),
         'trunk_lt5':int((dd<0.005).sum()),'per':per}
    tips={}; down=0
    for s in 'LR':
        S,E,W=J(f'DEF-upper_arm.{s}'),J(f'DEF-forearm.{s}'),J(f'DEF-hand.{s}')
        ang=np.degrees(np.arccos(np.clip((S-E)@(W-E)/np.linalg.norm(S-E)/np.linalg.norm(W-E),-1,1)))
        band=trunk0[np.abs(trunk0[:,1]-E[1])<0.02]; tw=float(np.abs(band[:,0]).max()) if len(band) else 0
        out[f'elbow_out_{s}']=round((abs(E[0])-tw)*1000,1); out[f'angle_{s}']=round(float(ang),1)
        out[f'elbow_{s}']=np.round(E,3).tolist(); out[f'wrist_{s}']=np.round(W,3).tolist()
        for fn in FINGERS+['thumb']:
            a,b=J(f'DEF-{fn}.01.{s}'),J(f'DEF-{fn}.03.{s}')
            tips[f'{fn}.{s}']=[round(float(x),3) for x in b]
            if fn!='thumb' and b[1]<a[1]-0.01: down+=1
    out.update({'contact_cap':sum(min(v['contact'],40) for v in per.values()),
                'fingers_contact_ge5':sum(1 for v in per.values() if v['contact']>=5),
                'tips':tips,'fingers_down':down})
    out['score']=score3(out)
    return out

# --- orientacao-alvo: frame local da mao (a=punho->no medio, b=indicador-mindinho, c=a x b) ---
def hand_frame(d,side):
    glob=sim.c.global_mats(d)
    def J(n): return glob[sim.c.name2node[n]][:3,3]
    W=J(f'DEF-hand.{side}'); a=J(f'DEF-f_middle.01.{side}')-W
    b=J(f'DEF-f_index.01.{side}')-J(f'DEF-f_pinky.01.{side}')
    a_n=a/np.linalg.norm(a); b_n=b-a_n*(b@a_n); b_n/=np.linalg.norm(b_n)
    c=np.cross(a_n,b_n)
    Rhand=glob[sim.c.name2node[f'DEF-hand.{side}']][:3,:3]
    Rhand=Rhand/np.linalg.norm(Rhand,axis=0)
    return {'W':W,'a_vec':a,'a':a_n,'b':b_n,'c':c,'Rhand':Rhand,
            'knuckles':{f:J(f'DEF-{f}.01.{side}') for f in FINGERS+['thumb']}}
for _s in 'LR':
    _f=hand_frame(d0,_s)
    print('frame O1',_s,'a',np.round(_f['a'],2),'b',np.round(_f['b'],2),'c',np.round(_f['c'],2),
          'a_len',round(float(np.linalg.norm(_f['a_vec'])),3),'W',np.round(_f['W'],3))

def build_target(knuckle_l,knuckle_r,pole,medial=0.35,back=0.15,curls=None,thumbf=1.0,tilt=0.0):
    """knuckle_* = alvo do no do dedo medio (.01). Dedos p/ baixo+medial,
    palma p/ tras (c p/ frente/dorso camera se c=dorso; conferir sinal no print)."""
    curls=curls or {f:0.6 for f in FINGERS}
    d=copy.deepcopy(d0)
    for k in d:
        for f,cf in curls.items():
            if k.startswith(f'DEF-{f}'):
                d[k]['rot']=quat_pow(np.array(d[k]['rot'],float),cf).tolist()
        if k.startswith('DEF-thumb') and thumbf!=1.0:
            d[k]['rot']=quat_pow(np.array(d[k]['rot'],float),thumbf).tolist()
    for side,kt in [('L',knuckle_l),('R',knuckle_r)]:
        sgn=1 if side=='L' else -1
        fr=hand_frame(d,side)  # frame atual (pos-curl, pre-IK; orientacao O1)
        a_des=np.array([-sgn*medial,-1.0,-back]); a_des/=np.linalg.norm(a_des)
        b_des=np.array([sgn*1.0,tilt,0.0])  # polegar/indicador lateral, dorso p/ camera; b_des=b_des-a_des*(b_des@a_des); b_des/=np.linalg.norm(b_des)
        c_des=np.cross(a_des,b_des)
        # rotacao mundo que leva frame atual -> desejado
        F_cur=np.column_stack([fr['a'],fr['b'],fr['c']])
        F_des=np.column_stack([a_des,b_des,c_des])
        Rd=F_des@F_cur.T
        # punho alvo: no medio - a_vec rotacionado
        wrist=np.array(kt,float)-Rd@fr['a_vec']
        for _ in range(2):
            d,_e=ik_arm(d,side,wrist,(sgn*pole[0],pole[1],pole[2]),1.0)
            # apos IK orientacao restaurada p/ O1; aplica Rd (recalcula frame p/ seguranca)
            fr2=hand_frame(d,side)
            F_cur2=np.column_stack([fr2['a'],fr2['b'],fr2['c']])
            Rd2=F_des@F_cur2.T
            d=apply_world_rot(d,f'DEF-hand.{side}',Rd2)
            fr3=hand_frame(d,side)
            err=np.array(kt,float)-fr3['knuckles']['f_middle']
            if np.linalg.norm(err)<0.002: break
            wrist=wrist+err
    return d

FR0={s:hand_frame(d0,s) for s in 'LR'}
def build_target_fast(kl,kr,pole,medial=0.6,back=0.25,curls=None,thumbf=1.0,tilt=0.0):
    curls=curls or {f:0.6 for f in FINGERS}
    d=copy.deepcopy(d0)
    for k in d:
        for f,cf in curls.items():
            if k.startswith(f'DEF-{f}'):
                d[k]['rot']=quat_pow(np.array(d[k]['rot'],float),cf).tolist()
        if k.startswith('DEF-thumb'):
            tf=thumbf[0] if (isinstance(thumbf,tuple) and k.endswith('.L')) else thumbf[1] if isinstance(thumbf,tuple) else thumbf
            if tf!=1.0: d[k]['rot']=quat_pow(np.array(d[k]['rot'],float),tf).tolist()
    for side,kt in [('L',kl),('R',kr)]:
        sgn=1 if side=='L' else -1; fr=FR0[side]
        a_des=np.array([-sgn*medial,-1.0,-back]); a_des/=np.linalg.norm(a_des)
        b_des=np.array([sgn*1.0,tilt,0.0]); b_des=b_des-a_des*(b_des@a_des); b_des/=np.linalg.norm(b_des)
        c_des=np.cross(a_des,b_des)
        Rd=np.column_stack([a_des,b_des,c_des])@np.column_stack([fr['a'],fr['b'],fr['c']]).T
        wrist=np.array(kt,float)-Rd@fr['a_vec']
        d,_e=ik_arm(d,side,wrist,(sgn*pole[0],pole[1],pole[2]),1.0)
        d=apply_world_rot(d,f'DEF-hand.{side}',Rd)
    return d
