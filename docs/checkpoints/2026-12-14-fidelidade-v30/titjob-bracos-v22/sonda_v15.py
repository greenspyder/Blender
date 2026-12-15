"""Sonda v15 offline: ancora/palma mao R um eixo por vez sobre S
(curls2,0) e X (curls2+back0,06). Diagnostico: dedos R indice/medio/
anelar cen z 0,234-0,243 vs haste zmax 0,213 - mao R ~20-30mm a
frente da haste; so mindinho enrola ate ela. Eixos: back_r (dedos
p/ tras so R), ancora R z/y/x, roll_off, medial_r. Contato 0,8-9mm
por dedo + max_local braco proxy (sem morph, metodo sonda v14)."""
from build_v12 import *
from build_v11 import _base_params
from build_v9 import _lerp
from harness import Sim as SimH, pen_posed
import numpy as np
from scipy.spatial import cKDTree
MW = {'corr_breast_titjob_l':0.499467,'corr_breast_titjob_r':0.299708,
 'corr_torso_titjob':0.699323,'protoD_squeeze':1.0,'protoD_groin':1.0,
 'protoE_wrap':1.0,'protoG_thigh':1.0,'protoH_cap':1.0,'protoH_thigh2':1.0,
 'protoH_breast_b2':1.0,'protoI_squeeze':1.0,'protoJ_capdome':1.0,
 'protoJ_squeeze2':1.0,'protoJ_thigh4':1.0,'protoK_capdome2':1.0,
 'protoM_thigh6a':1.0,'protoN_grointopo_a':1.0,'protoO_indent3':1.0,
 'protoO_underbulge':1.0,'protoM_fingervol':1.0,'protoN_fingershort':1.0,
 'protoO_thumbtuck':1.0}
sim = SimH('proj/cage_fundido_comb_massa.glb')  # v21 quota: sem GLB comb cru (tree/MW iguais, sim nao usado a jusante)
pen = np.vstack(pen_posed()); tree = cKDTree(pen)
tris = sim.idx.reshape(-1,3)
edges = np.unique(np.sort(np.vstack([tris[:,[0,1]],tris[:,[1,2]],tris[:,[2,0]]]),axis=1),axis=0)
rl = np.linalg.norm(sim.rest[edges[:,0]]-sim.rest[edges[:,1]],axis=1)
domx = np.array([sim.c.joint_names[j] for j in sim.dom])
arm = np.array([n.startswith(('DEF-upper_arm','DEF-forearm','DEF-hand','DEF-f_','DEF-thumb','DEF-palm')) for n in domx])
ae = arm[edges[:,0]] | arm[edges[:,1]]

def build15(p, kr=None, back_r=None):
    kl=(ANCHOR['xl'],ANCHOR['yl'],ANCHOR['zl'])
    kr=kr or (ANCHOR['xr'],ANCHOR['yr'],ANCHOR['zr'])
    curls={f:min(0.6,v*p['curls']) for f,v in MID_CURLS.items()}
    return build_v5(kl,kr,_lerp(POLE_L_V8,POLE_LOW_L,0.5),
        _lerp(POLE_R_OH,POLE_LOW_R,0.5),
        medial=(p['medial'],p.get('medial_r',p['medial'])),
        back=(p['back'], p['back'] if back_r is None else back_r),
        tilt=(p['tilt'],p.get('tilt_r',p['tilt'])),curls=curls,
        thumbf=(p['thumb_l'],p['thumb_r']),
        fan={'f_index':(p['fan_index_l'],p['fan_index_r']),
             'f_middle':p.get('fan_middle',0),'f_ring':p['fan_ring'],
             'f_pinky':p['fan_pinky']},
        roll=(p['roll'],p['roll']+p.get('roll_off',0.05)),
        twist=(p['twist_l'],p['twist_r']))

def measure(d):
    posed,_=sim.posed(d,MW)
    f=posed[sim.fing_mask]; dist,_=tree.query(f)
    cl=np.linalg.norm(posed[edges[:,0]]-posed[edges[:,1]],axis=1)
    ratio=cl/np.maximum(rl,1e-9)
    per={}
    for side in 'LR':
        for fn in ['f_index','f_middle','f_ring','f_pinky','thumb']:
            m=np.array([n.startswith(f'DEF-{fn}') and n.endswith('.'+side) for n in domx])
            dd,_=tree.query(posed[m])
            per[f'{side}.{fn[2:] if fn.startswith("f_") else fn}']=(int(((dd>0.0008)&(dd<0.009)).sum()),round(float(dd.min()*1000),1))
    # dorso: verts palm/hand R, normal proxy via plano PCA da mao R (dedos+palma)
    mh=np.array([n.endswith('.R') and n.startswith(('DEF-hand','DEF-palm','DEF-f_')) for n in domx])
    pts=posed[mh]; c=pts.mean(0); u,s,vt=np.linalg.svd(pts-c,full_matrices=False)
    return dict(contato=int(((dist>0.0008)&(dist<0.009)).sum()),
        dentro=int((dist<=0.0008).sum()),arm=round(float(ratio[ae].max()),3),
        glob=round(float(ratio.max()),3),per=per,
        maoR_cen=np.round(c,3).tolist(),maoR_plano_s=np.round(s,3).tolist(),
        maoR_normal=np.round(vt[2],3).tolist())

if __name__=='__main__':
    p0=_base_params()
    def run(label,mod=None,kr=None,back_r=None):
        p=dict(p0); p.update(mod or {})
        r=measure(build15(p,kr=kr,back_r=back_r))
        print(label,'contato',r['contato'],'dentro',r['dentro'],'arm',r['arm'],
              'R',{k:v for k,v in r['per'].items() if k[0]=='R'},
              'Lpink',r['per']['L.pinky'],'normalR',r['maoR_normal'],flush=True)
        return r
    run('S controle curls2',{'curls':2.0})
    run('X controle curls2+back.06',{'curls':2.0,'back':0.06})
    for br in (0.06,0.12,0.18,0.25):
        run(f'S+back_r={br}',{'curls':2.0},back_r=br)
    for dz in (-0.01,-0.02,-0.03):
        run(f'S+ancoraR z{dz}',{'curls':2.0},kr=(ANCHOR['xr'],ANCHOR['yr'],ANCHOR['zr']+dz))
    for dy in (0.02,-0.02):
        run(f'S+ancoraR y{dy:+}',{'curls':2.0},kr=(ANCHOR['xr'],ANCHOR['yr']+dy,ANCHOR['zr']))
    for dx in (0.02,-0.02):
        run(f'S+ancoraR x{dx:+}',{'curls':2.0},kr=(ANCHOR['xr']+dx,ANCHOR['yr'],ANCHOR['zr']))
    for ro in (-0.1,0.0,0.25,0.4):
        run(f'S+roll_off={ro}',{'curls':2.0,'roll_off':ro})
    for mr in (0.3,0.45,0.85):
        run(f'S+medial_r={mr}',{'curls':2.0,'medial_r':mr})

def extra():
    p0=_base_params()
    for dz in (0,-0.01,-0.015,-0.02,-0.025,-0.03):
        p=dict(p0); p['curls']=2.0
        d=build15(p,kr=(ANCHOR['xr'],ANCHOR['yr'],ANCHOR['zr']+dz))
        posed,_=sim.posed(d,MW); r=measure(d)
        tm=np.array([n.startswith(('DEF-spine','DEF-breast','DEF-hips','DEF-pelvis')) for n in domx])
        mh=np.array([n.endswith('.R') and n.startswith(('DEF-hand','DEF-palm','DEF-f_','DEF-thumb')) for n in domx])
        dt,_=cKDTree(posed[tm]).query(posed[mh])
        print(f'extra z{dz} contato{r["contato"]} dentro{r["dentro"]} arm{r["arm"]} maoR-tronco mind{dt.min()*1000:.1f}mm lt5mm{int((dt<0.005).sum())} cen{r["maoR_cen"]}',flush=True)
    # X + ancora z-20 (combo declarado)
    p=dict(p0); p.update({'curls':2.0,'back':0.06})
    d=build15(p,kr=(ANCHOR['xr'],ANCHOR['yr'],ANCHOR['zr']-0.02)); r=measure(d)
    print('extra X+z-20 contato',r['contato'],'dentro',r['dentro'],'arm',r['arm'],'R',{k:v for k,v in r['per'].items() if k[0]=='R'},flush=True)
