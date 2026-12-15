"""Sonda v17 offline: forma/posicao/massa mao sobre AI (back_r0,30)
e AJ (0,45) v16. Um eixo por vez: forma GLB maos19 prop x comb
controle (maos18), posicao ancoras L/R (y=separacao empilhado,
x=deslocamento lateral), massa/leitura (curls menor = dedos mais
estendidos/dorso visivel, back L mao de cima). Mede contato por
dedo, dentro, max_local braco proxy, absz/bbox/cen duas maos,
uniao bbox frontal das duas maos."""
from build_v11 import _base_params
from build_v12 import *
from build_v9 import _lerp
from build_v7 import ANCHOR
from harness import Sim as SimH
from sonda_v15 import sim as sim_comb, tree, MW
import numpy as np
KR=(ANCHOR['xr'],ANCHOR['yr'],ANCHOR['zr']-0.02)
KL=(ANCHOR['xl'],ANCHOR['yl'],ANCHOR['zl'])
p0=_base_params()
sims={'comb':sim_comb,'prop':SimH('proj/cage_fundido_prop_massa.glb')}  # v21 quota: sem prop cru/saddleW (nao candidatos, Q31 nao presumir)
def build17(p,kl=KL,kr=KR,back_r=None):
    curls={f:min(0.6,v*p['curls']) for f,v in MID_CURLS.items()}
    return build_v5(kl,kr,_lerp(POLE_L_V8,POLE_LOW_L,0.5),
        _lerp(POLE_R_OH,POLE_LOW_R,0.5),
        medial=(p['medial'],p.get('medial_r',p['medial'])),
        back=(p['back'],p['back'] if back_r is None else back_r),
        tilt=(p['tilt'],p.get('tilt_r',p['tilt'])),curls=curls,
        thumbf=(p['thumb_l'],p['thumb_r']),
        fan={'f_index':(p['fan_index_l'],p['fan_index_r']),
             'f_middle':p.get('fan_middle',0),'f_ring':p['fan_ring'],
             'f_pinky':p['fan_pinky']},
        roll=(p['roll'],p['roll']+p.get('roll_off',0.05)),
        twist=(p['twist_l'],p['twist_r']))
def measure(simx,d):
    posed,_=simx.posed(d,MW)
    tris=simx.idx.reshape(-1,3)
    edges=np.unique(np.sort(np.vstack([tris[:,[0,1]],tris[:,[1,2]],tris[:,[2,0]]]),axis=1),axis=0)
    rl=np.linalg.norm(simx.rest[edges[:,0]]-simx.rest[edges[:,1]],axis=1)
    # max_local sem morph (metodo finalize v16)
    glob=simx.c.global_mats(d)
    sm=np.stack([glob[j]@simx.c.ibm[k] for k,j in enumerate(simx.c.joints)])
    ph=np.concatenate([simx.rest,np.ones((len(simx.rest),1))],axis=1)
    body=np.einsum('nk,nkij,nj->ni',simx.weights,sm[simx.joints],ph)[:,:3]
    ratio=np.linalg.norm(body[edges[:,0]]-body[edges[:,1]],axis=1)/np.maximum(rl,1e-9)
    dx=np.array([simx.c.joint_names[j] for j in simx.dom])
    arm=np.array([n.startswith(('DEF-upper_arm','DEF-forearm','DEF-hand','DEF-f_','DEF-thumb','DEF-palm')) for n in dx])
    ae=arm[edges[:,0]]|arm[edges[:,1]]
    f=posed[simx.fing_mask]; dist,_=tree.query(f)
    per={}
    for side in 'LR':
        for fn in ['f_index','f_middle','f_ring','f_pinky','thumb']:
            m=np.array([n.startswith(f'DEF-{fn}') and n.endswith('.'+side) for n in dx])
            dd,_=tree.query(posed[m])
            per[f'{side}.{fn}']=int(((dd>0.0008)&(dd<0.009)).sum())
    dorso={}; allpts=[]
    for side in 'LR':
        m=np.array([n.endswith('.'+side) and n.startswith(('DEF-hand','DEF-palm','DEF-f_')) for n in dx])
        pts=posed[m]; allpts.append(pts); c=pts.mean(0)
        u,s,vt=np.linalg.svd(pts-c,full_matrices=False)
        dorso[side]=dict(absz=round(float(abs(vt[2][2])),3),
            bbox=[round(float((pts[:,0].max()-pts[:,0].min())*1000),1),
                  round(float((pts[:,1].max()-pts[:,1].min())*1000),1)],
            cen=np.round(c,3).tolist())
    ap=np.vstack(allpts)
    uniao=[round(float((ap[:,0].max()-ap[:,0].min())*1000),1),
           round(float((ap[:,1].max()-ap[:,1].min())*1000),1)]
    return dict(contato=int(((dist>0.0008)&(dist<0.009)).sum()),
        dentro=int((dist<=0.0008).sum()),arm=round(float(ratio[ae].max()),3),
        glob=round(float(ratio.max()),3),per=per,dorso=dorso,uniao=uniao)
def run(label,base='comb',mod=None,kl=KL,kr=KR,back_r=0.45):
    p=dict(p0); p.update({'curls':2.0}); p.update(mod or {})
    d=build17(p,kl=kl,kr=kr,back_r=back_r); r=measure(sims[base],d)
    R=[r['per'][f'R.{fn}'] for fn in ['f_index','f_middle','f_ring','f_pinky','thumb']]
    L=[r['per'][f'L.{fn}'] for fn in ['f_index','f_middle','f_ring','f_pinky','thumb']]
    print(label,'| cont',r['contato'],'dentro',r['dentro'],'arm',r['arm'],'glob',r['glob'],
          'R',R,'L',L,'abszL/R',r['dorso']['L']['absz'],r['dorso']['R']['absz'],
          'bboxL',r['dorso']['L']['bbox'],'bboxR',r['dorso']['R']['bbox'],'uniao',r['uniao'],
          'cenL',r['dorso']['L']['cen'],'cenR',r['dorso']['R']['cen'],flush=True)
    return r
if __name__=='__main__':
    run('AI controle comb back_r0,30',back_r=0.30)
    run('AJ controle comb back_r0,45',back_r=0.45)
    run('AI prop maos19',base='prop',back_r=0.30)
    run('AJ prop maos19',base='prop',back_r=0.45)
    run('AJ saddleW',base='saddleW',back_r=0.45)
    for dy in (-0.015,-0.03,0.015):
        run(f'AJ ancoraR y{dy:+}',kr=(KR[0],KR[1]+dy,KR[2]))
    for dy in (0.015,0.03,-0.015):
        run(f'AJ ancoraL y{dy:+}',kl=(KL[0],KL[1]+dy,KL[2]))
    for dx in (-0.02,0.02):
        run(f'AJ ancoraR x{dx:+}',kr=(KR[0]+dx,KR[1],KR[2]))
    for dx in (-0.02,0.02):
        run(f'AJ ancoraL x{dx:+}',kl=(KL[0]+dx,KL[1],KL[2]))
    for c in (1.7,1.4,1.1):
        run(f'AJ curls{c}',mod={'curls':c})
    for b in (0.15,0.30,0.45):
        run(f'AJ backL{b}',mod={'back':b})
    for dz in (0.01,0.02):
        run(f'AJ ancoraR z{dz:+} (p/ camera)',kr=(KR[0],KR[1],KR[2]+dz))
    for dz in (0.01,0.02):
        run(f'AJ ancoraL z{dz:+} (p/ camera)',kl=(KL[0],KL[1],KL[2]+dz))
