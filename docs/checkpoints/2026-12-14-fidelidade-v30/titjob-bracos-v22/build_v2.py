"""Titjob bracos v2: porta IK H/J (v1) p/ depoisO1 + cage_O20, funde taper
de dedos v8b (eixo da MALHA, feather por peso lido + distancia; NUNCA feather
osseo - cadeia ossea passa 19-32mm fora do tubo, diag8) sobre a cage_O20
(thumbtuck/indent3/underbulge do O intactos como morphs). So scratch:
cage_O20_taper.glb + dicts novos. Hide normativo no render:
dress_001*+panties_001*, nunca body_010* (DIAG rotulado opcional)."""
from harness import *
import json, copy, hashlib, itertools, numpy as np
from scipy.spatial import cKDTree

MW_O = dict(MW); MW_O.update({'protoH_breast_b2':1,'protoG_thigh':1,'protoH_cap':1,
  'protoH_thigh2':1,'protoI_squeeze':1,'protoI_thigh3':1,'protoJ_capdome':1,
  'protoJ_squeeze2':1,'protoJ_thigh4':1,'protoK_capdome2':1,'protoM_thigh6a':1,
  'protoM_fingervol':1,'protoN_grointopo_a':1,'protoN_fingershort':1,
  'protoN_indent2':0,'protoO_thumbtuck':1,'protoO_indent3':1,'protoO_underbulge':1})

# ---------- taper v8b sobre cage_O20 (receita build_v8.py:geom, slim 0.20) ----------
FINGERS = ["f_index","f_middle","f_ring","f_pinky"]
FFACT = {"f_index":1.15,"f_middle":0.80,"f_ring":1.0,"f_pinky":1.15}
def smooth(a,b,x):
    t = np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)

def taper_geom(sim, slim=0.20):
    pos0, Jn, Wn = sim.rest, sim.joints, sim.weights
    name2joint = {n:i for i,n in enumerate(sim.c.joint_names)}
    def joint_w(jid):
        w = np.zeros(len(pos0))
        for k in range(4):
            m = Jn[:,k]==jid; w[m] += Wn[m,k]
        return w
    pos = pos0.copy(); moved = np.zeros(len(pos)); prof = {}
    for f in FINGERS:
        for s in "LR":
            pts = []; wf = np.zeros(len(pos0))
            for i in (1,2,3):
                w = joint_w(name2joint[f"DEF-{f}.0{i}.{s}"]); wf += w
                wp = w**2; pts.append((pos0*wp[:,None]).sum(0)/wp.sum())
            pts.append(pts[2]+(pts[2]-pts[1])*0.9)
            segs = [(pts[i],pts[i+1]) for i in range(3)]
            lens = [np.linalg.norm(b-a) for a,b in segs]
            cum = [0,lens[0],lens[0]+lens[1],sum(lens)]
            best_d = np.full(len(pos0),1e9); best_s = np.zeros(len(pos0)); best_q = np.zeros_like(pos0)
            for (a,b),c0,L in zip(segs,cum,lens):
                ab = b-a; t = np.clip(((pos0-a)@ab)/(L*L),0,1); q = a+t[:,None]*ab
                d = np.linalg.norm(pos0-q,axis=1); m = d<best_d
                best_d[m] = d[m]; best_s[m] = c0+t[m]*L; best_q[m] = q[m]
            sf = best_s/cum[-1]
            amt = slim*FFACT[f]*(0.75*smooth(0.30,0.90,sf)+0.45*smooth(0.80,1.0,sf))
            amt = amt*smooth(0.25,0.60,wf)*(1-smooth(0.010,0.016,best_d))
            delta = -(pos0-best_q)*amt[:,None]
            pos += delta; moved = np.maximum(moved,np.linalg.norm(delta,axis=1))
            dom = Jn[np.arange(len(Jn)),np.argmax(Wn,1)]
            ids = [name2joint[f"DEF-{f}.0{i}.{s}"] for i in (1,2,3)]
            m = np.isin(dom,ids)
            for lo,hi in [(0.3,0.55),(0.75,1.01)]:
                mm = m&(sf>=lo)&(sf<hi)
                if mm.sum():
                    prof[f"{s}.{f}.{lo}-{hi}"] = {
                        "n":int(mm.sum()),
                        "rmean_O20_mm":round(float(best_d[mm].mean()*1000),2),
                        "rmean_taper_mm":round(float(np.linalg.norm(pos-best_q,axis=1)[mm].mean()*1000),2)}
    return pos, moved, prof

def normals(pos, tri):
    norm = np.zeros_like(pos)
    fn = np.cross(pos[tri[:,1]]-pos[tri[:,0]],pos[tri[:,2]]-pos[tri[:,0]])
    for k in range(3): np.add.at(norm,tri[:,k],fn)
    ln = np.linalg.norm(norm,axis=1,keepdims=True); ln[ln==0] = 1
    return norm/ln

def make_taper_glb():
    sim = Sim('proj/cage_O20.glb')
    pos, moved, prof = taper_geom(sim)
    js, binb = load_glb('proj/cage_O20.glb')
    node = [n for n in js['nodes'] if n.get('name')=='body.011'][0]
    prim = js['meshes'][node['mesh']]['primitives'][0]
    prim['attributes']['POSITION'] = append_accessor(js,binb,pos.astype(np.float32),'VEC3')
    prim['attributes']['NORMAL'] = append_accessor(
        js,binb,normals(pos,sim.idx.reshape(-1,3)).astype(np.float32),'VEC3')
    save_glb('proj/cage_O20_taper.glb',js,binb)
    h = hashlib.sha256(open('proj/cage_O20_taper.glb','rb').read()).hexdigest()
    info = {'slim':0.20,'verts_gt1mm':int((moved>0.001).sum()),
            'max_move_mm':round(float(moved.max()*1000),2),'sha256':h,'radius_profile':prof}
    print('cage_O20_taper',json.dumps(info,ensure_ascii=False))
    return info

# ---------- IK dois ossos (v1 build_bracos.py, mesmo metodo) ----------
import os
sim = Sim('proj/cage_O20_taper.glb' if os.path.exists('proj/cage_O20_taper.glb') else 'proj/cage_O20.glb')
d0 = json.load(open('proj/dicts/depoisO1.json'))

def mat_to_quat(R):
    t = np.trace(R)
    if t > 0:
        s = np.sqrt(t+1)*2; q = np.array([(R[2,1]-R[1,2])/s,(R[0,2]-R[2,0])/s,(R[1,0]-R[0,1])/s,0.25*s])
    else:
        i = int(np.argmax(np.diag(R))); j,k = (i+1)%3,(i+2)%3
        s = np.sqrt(1+R[i,i]-R[j,j]-R[k,k])*2
        q = np.zeros(4); q[i]=0.25*s; q[j]=(R[j,i]+R[i,j])/s; q[k]=(R[k,i]+R[i,k])/s; q[3]=(R[k,j]-R[j,k])/s
    return q/np.linalg.norm(q)

def rot_from_to(a,b):
    a = a/np.linalg.norm(a); b = b/np.linalg.norm(b)
    v = np.cross(a,b); c = float(np.clip(a@b,-1,1))
    if np.linalg.norm(v) < 1e-9:
        return np.eye(3) if c > 0 else np.diag([1,-1,-1]).astype(float)
    vx = np.array([[0,-v[2],v[1]],[v[2],0,-v[0]],[-v[1],v[0],0]])
    return np.eye(3)+vx+vx@vx/(1+c)

def apply_world_rot(d,bone,Rdelta):
    glob = sim.c.global_mats(d)
    i = sim.c.name2node[bone]; p = sim.c.parent[i]
    Rp = glob[p][:3,:3]; Rg = glob[i][:3,:3]
    Rp = Rp/np.linalg.norm(Rp,axis=0); Rg = Rg/np.linalg.norm(Rg,axis=0)
    d[bone]['rot'] = mat_to_quat(Rp.T@(Rdelta@Rg)).tolist()
    return d

def joint(d,name):
    return sim.c.global_mats(d)[sim.c.name2node[name]][:3,3]

def ik_arm(d,side,wrist_target,pole_dir,hand_restore=1.0):
    S = joint(d,f'DEF-upper_arm.{side}'); E0 = joint(d,f'DEF-forearm.{side}'); W0 = joint(d,f'DEF-hand.{side}')
    L1 = np.linalg.norm(E0-S); L2 = np.linalg.norm(W0-E0)
    W = np.array(wrist_target,float); v = W-S; dist = np.linalg.norm(v)
    assert dist < L1+L2-0.005,(side,dist,L1+L2)
    a = (L1*L1-L2*L2+dist*dist)/(2*dist); h = np.sqrt(max(L1*L1-a*a,0))
    u = v/dist; pole = np.array(pole_dir,float)
    perp = pole-u*(pole@u); perp /= np.linalg.norm(perp)
    E = S+a*u+h*perp
    glob0 = sim.c.global_mats(d); hi = sim.c.name2node[f'DEF-hand.{side}']
    Rhand0 = glob0[hi][:3,:3]; Rhand0 = Rhand0/np.linalg.norm(Rhand0,axis=0)
    d = apply_world_rot(d,f'DEF-upper_arm.{side}',rot_from_to(E0-S,E-S))
    E1 = joint(d,f'DEF-forearm.{side}'); W1 = joint(d,f'DEF-hand.{side}')
    d = apply_world_rot(d,f'DEF-forearm.{side}',rot_from_to(W1-E1,W-E1))
    if hand_restore > 0:
        glob1 = sim.c.global_mats(d); Rhand1 = glob1[hi][:3,:3]
        Rhand1 = Rhand1/np.linalg.norm(Rhand1,axis=0)
        Rd = Rhand0@Rhand1.T
        if hand_restore < 1.0:
            Rd = quat_mat(quat_pow(mat_to_quat(Rd),hand_restore))
        d = apply_world_rot(d,f'DEF-hand.{side}',Rd)
    return d,E

def axis_rot(axis,deg):
    return quat_mat(axis_quat(np.array(axis,float),deg))

def build_variant(wl,wr,pole,hand_z,hand_x,curl,thumb_curl=False):
    """curl escala so os 4 dedos (polegar O preservado: tc+thumbtuck);
    thumb_curl=True = porte literal v1 (escala polegar tb, p/ comparar)."""
    d = copy.deepcopy(d0)
    for k in d:
        if k.startswith('DEF-f_') or (thumb_curl and k.startswith('DEF-thumb')):
            d[k]['rot'] = quat_pow(np.array(d[k]['rot'],float),curl).tolist()
    for side,w in [('L',wl),('R',wr)]:
        sgn = 1 if side=='L' else -1
        d,_ = ik_arm(d,side,w,(sgn*pole[0],pole[1],pole[2]),1.0)
        R = axis_rot([0,0,1],-hand_z*sgn)@axis_rot([1,0,0],hand_x)
        d = apply_world_rot(d,f'DEF-hand.{side}',R)
    return d

# H/J v1 (VARIANTS3): punho L, punho R, polo, hand_z, hand_x, curl
HJ = {
 'OH': (( 0.075,0.625,0.180),(-0.075,0.665,0.185),(1,-0.55,0.05),30,-8,0.72),
 'OJ': (( 0.068,0.610,0.185),(-0.068,0.655,0.190),(1,-0.85,0.20),35,-12,0.75),
}

# ---------- metricas (v1, mesmo metodo; + clip por dedo) ----------
pen = np.vstack(pen_posed('proj/penis_hibana.glb')); pentree = cKDTree(pen)
ys = np.arange(0.50,0.84,0.01); prof = []
for y in ys:
    s = pen[np.abs(pen[:,1]-y)<0.015]
    prof.append([(s[:,0].min()+s[:,0].max())/2,(s[:,2].min()+s[:,2].max())/2,
                 max((s[:,0].max()-s[:,0].min())/2,0.005),max((s[:,2].max()-s[:,2].min())/2,0.005)]
                if len(s)>20 else [0,0.18,0.005,0.005])
prof = np.array(prof)
dom = np.array([sim.c.joint_names[j] for j in sim.dom])
arm_mask = np.array([n.startswith(('DEF-upper_arm','DEF-forearm')) for n in dom])
hand_mask = np.array([n.startswith(('DEF-hand','DEF-f_','DEF-thumb')) for n in dom])
trunk_mask = np.array([n.startswith(('DEF-spine','DEF-breast','DEF-pelvis')) for n in dom])
tris = sim.idx.reshape(-1,3)
edges = np.unique(np.sort(np.vstack([tris[:,[0,1]],tris[:,[1,2]],tris[:,[2,0]]]),axis=1),axis=0)
rl = np.linalg.norm(sim.rest[edges[:,0]]-sim.rest[edges[:,1]],axis=1)

def metrics(label,d,simx=None,mw=None):
    sx = simx or sim
    posed,_ = sx.posed(d,mw or MW_O)
    out = {'label':label}
    for side in 'LR':
        S = joint(d,f'DEF-upper_arm.{side}'); E = joint(d,f'DEF-forearm.{side}'); W = joint(d,f'DEF-hand.{side}')
        ang = np.degrees(np.arccos(np.clip((S-E)@(W-E)/np.linalg.norm(S-E)/np.linalg.norm(W-E),-1,1)))
        band = posed[trunk_mask&(np.abs(posed[:,1]-E[1])<0.02)]
        tw = float(np.abs(band[:,0]).max()) if len(band) else 0
        out[side] = {'shoulder':np.round(S,3).tolist(),'elbow':np.round(E,3).tolist(),
                     'wrist':np.round(W,3).tolist(),'elbow_angle_deg':round(float(ang),1),
                     'elbow_outside_trunk_mm':round((abs(E[0])-tw)*1000,1),
                     'trunk_halfwidth_mm':round(tw*1000,1)}
    f = posed[sx.fing_mask]; fdom = dom[sx.fing_mask]
    yi = np.clip(((f[:,1]-0.50)/0.01).astype(int),0,len(ys)-1)
    cx,cz,rx,rz = prof[yi,0],prof[yi,1],prof[yi,2],prof[yi,3]
    e = ((f[:,0]-cx)/rx)**2+((f[:,2]-cz)/rz)**2
    dist,_ = pentree.query(f)
    per = {}
    for fn in FINGERS+['thumb']:
        for s in 'LR':
            m = np.array([n.startswith(f'DEF-{fn}') and n.endswith('.'+s) for n in fdom])
            if m.sum():
                per[f'{fn}.{s}'] = {'inside':int((e[m]<1).sum()),'deep':int((e[m]<0.45).sum()),
                                     'contact_1_9mm':int(((dist[m]>0.0008)&(dist[m]<0.009)).sum())}
    out['finger'] = {'inside_e1':int((e<1).sum()),'deep_e045':int((e<0.45).sum()),
        'mind_mm':round(float(dist.min()*1000),1),
        'contact_1_9mm':int(((dist>0.0008)&(dist<0.009)).sum()),
        'occ_front':int(((f[:,2]>0.20)&(np.abs(f[:,0])<0.045)&(f[:,1]>0.55)&(f[:,1]<0.76)).sum()),
        'per_finger':per}
    arm = posed[arm_mask|hand_mask]
    keep = ~((np.abs(arm[:,0])<0.17)&(arm[:,1]>0.76))
    trunk = posed[trunk_mask]
    dd,_ = cKDTree(trunk).query(arm[keep])
    breast_in = 0
    for sgn in (1,-1):
        q = (arm-np.array([sgn*0.055,0.71,0.185]))/np.array([0.06,0.075,0.065])
        breast_in += int((np.linalg.norm(q,axis=1)<0.80).sum())
    out['arm_vs_trunk'] = {'mind_mm':round(float(dd.min()*1000),1),
        'verts_lt2mm':int((dd<0.002).sum()),'verts_lt5mm':int((dd<0.005).sum()),
        'inside_breast_ellipsoid':breast_in}
    # contato mao dela x peito (verts mao <9mm do tronco, exclui ombro)
    hd = posed[hand_mask]
    dh,_ = cKDTree(trunk).query(hd)
    out['hand_breast_contact_lt9mm'] = int((dh<0.009).sum())
    cl = np.linalg.norm(posed[edges[:,0]]-posed[edges[:,1]],axis=1)
    ratio = cl/np.maximum(rl,1e-9)
    leg = (sx.rest[edges[:,0],1]<1.12)&(sx.rest[edges[:,1],1]<1.12)
    armedge = arm_mask[edges[:,0]]|arm_mask[edges[:,1]]|hand_mask[edges[:,0]]|hand_mask[edges[:,1]]
    out['max_local'] = {'global':round(float(ratio.max()),3),
        'global_p99':round(float(np.percentile(ratio,99)),3),
        'leg':round(float(ratio[leg].max()),3),
        'arm_hand_edges':round(float(ratio[armedge].max()),3),
        'arm_hand_p99':round(float(np.percentile(ratio[armedge],99)),3)}
    return out

if __name__ == '__main__':
    import sys
    if len(sys.argv)>1 and sys.argv[1]=='taper':
        json.dump(make_taper_glb(),open('taper_info.json','w'),indent=1)
    elif len(sys.argv)>1 and sys.argv[1]=='explore':
        sim_o20 = Sim('proj/cage_O20.glb')
        rows = []
        rows.append(metrics('O1_base_O20_sem_taper',d0,simx=sim_o20))
        rows.append(metrics('O1_base_O20_taper',d0))
        for name,args in HJ.items():
            rows.append(metrics(name+'_literal_thumbcurl',build_variant(*args,thumb_curl=True)))
            rows.append(metrics(name+'_porte',build_variant(*args)))
        for r in rows:
            print(r['label'],'clip',r['finger']['inside_e1'],'deep',r['finger']['deep_e045'],
                  'contato',r['finger']['contact_1_9mm'],'mind',r['finger']['mind_mm'],
                  'occ',r['finger']['occ_front'],'peito_in',r['arm_vs_trunk']['inside_breast_ellipsoid'],
                  'tronco_mind',r['arm_vs_trunk']['mind_mm'],
                  'cot_fora',r['L']['elbow_outside_trunk_mm'],r['R']['elbow_outside_trunk_mm'],
                  'ang',r['L']['elbow_angle_deg'],r['R']['elbow_angle_deg'],
                  'maxloc',r['max_local'])
            print('  per', {k:v for k,v in r['finger']['per_finger'].items() if v['inside'] or v['contact_1_9mm']})
        json.dump(rows,open('metrics_explore.json','w'),indent=1,ensure_ascii=False)
