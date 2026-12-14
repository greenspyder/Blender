"""Metricas P vs O: maos dele (nos/frente/contato malha P/elipsoide/bico),
max_local separado (coxa-isolada K1 cage_P20, dict O1/O2), coxa p95
grointopo a/b, UV spot (split preservado), volume b/b2/c cap r20, hashes,
deslocamento P, clip peca. Grip dela = dicts O1/O2 inalterados."""
from explore_p import metrics, mw_of, sim, breast, pP, pO, base, deltas
from harness import maxlocal, pen_posed, Sim
from glblib import acc_data
import json, hashlib, numpy as np
from scipy.spatial import cKDTree

sim2=Sim('proj/cage_P20.glb')
def mwP(var='b2',thigh='a',dose=1.0,indent=1.0,under=1.0,medial=1.0,fvol=1.0,groin=1.0,fshort=1.0,tuck=1.0):
    mw=mw_of(var,thigh)
    mw.update({'protoM_fingervol':fvol,'protoN_grointopo_a':groin if thigh=='a' else 0,
      'protoN_grointopo_b':groin if thigh=='b' else 0,'protoN_fingershort':fshort,
      'protoO_thumbtuck':tuck,'protoP_indent4':indent*dose,
      'protoP_underbulge2':under*dose,'protoP_medialchannel':medial*dose})
    return mw
dO=json.load(open('proj/dicts/depoisO1.json')); dO2=json.load(open('proj/dicts/depoisO2.json'))
dK=json.load(open('proj/dicts/depoisK1.json'))
pen=pen_posed('proj/penis_hibana.glb'); tree2=cKDTree(np.vstack(pen))
for var in ('b','b2','c'):
    p,_=sim2.posed(dO,mwP(var)); dist,_=tree2.query(p)
    sel=(np.abs(sim2.rest[:,0])<0.12)&(sim2.rest[:,1]>1.24)&(sim2.rest[:,1]<1.48)&(p[:,2]>0.15)
    print('variante',var,'frontz',round(float(p[sel,2].max()),3),
          'gap_peca mm',round(float(dist[sel].min()*1000),1),'dictO1',maxlocal(sim2.rest,p,sim2.idx))
for dose in (0.7,1.0,1.3):
    p,_=sim2.posed(dO,mwP('b2','a',dose=dose))
    print(f'dose {dose} dictO1',maxlocal(sim2.rest,p,sim2.idx))
for thigh,lab in [('a','thigh6a+grointopo_a'),('b','thigh6b+grointopo_b')]:
    p,_=sim2.posed(dK,mwP('b2',thigh,dose=0,fvol=0,fshort=0,tuck=0))
    print('coxa-isolada',lab,maxlocal(sim2.rest,p,sim2.idx),'(alvo glob6.621 leg5.184)')
p,_=sim2.posed(dO,mwP('b2','a')); print('combo dictO1 completo a',maxlocal(sim2.rest,p,sim2.idx))
p,_=sim2.posed(dO,mwP('b2','b')); print('combo dictO1 completo b',maxlocal(sim2.rest,p,sim2.idx))
p,_=sim2.posed(dO2,mwP('b2','a')); print('combo dictO2 completo a',maxlocal(sim2.rest,p,sim2.idx))
def thigh_p95(p):
    out=[]
    for side in (1,-1):
        hip=np.array([side*0.094,0.425,0.005]); knee=np.array([side*0.279,0.326,0.404])
        axis=knee-hip; L=np.linalg.norm(axis); u=axis/L
        rel=p-hip; t=(rel@u)/L; proj=hip+np.outer(np.clip(t,0,1)*L,u); r=np.linalg.norm(p-proj,axis=1)
        m=(sim2.rest[:,1]>0.62)&(sim2.rest[:,1]<1.02)&(np.sign(sim2.rest[:,0])==side)
        for tt in (0.25,0.5):
            s=m&(np.abs(t-tt)<0.06); out.append(f's{side} t{tt} r_p95 {np.percentile(r[s],95)*1000:.0f}mm')
    return ' | '.join(out)
for thigh,lab in [('a','grointopo_a'),('b','grointopo_b')]:
    p,_=sim2.posed(dO,mwP('b2',thigh)); print('coxa',lab,thigh_p95(p))
uv=acc_data(sim2.c.js,sim2.c.bin,sim2.prim['attributes']['TEXCOORD_0']).astype(float)
tris=sim2.idx.reshape(-1,3); SPOTS=[(0.059,0.716,0.020,0.029),(0.941,0.716,0.020,0.029)]
T=np.clip(uv,0,1)[tris]
def in_spot(p):
    out=np.zeros(len(p),bool)
    for cx,cy,rx,ry in SPOTS: out|=(((p[:,0]-cx)/(rx*1.15))**2+((p[:,1]-cy)/(ry*1.15))**2<1)
    return out
cand=np.zeros(len(tris),bool)
for k in range(3): cand|=in_spot(T[:,k])
cand|=in_spot(T.mean(1))
for a,b in [(0,1),(1,2),(2,0)]:
    for t in np.arange(0.05,1.0,0.05): cand|=in_spot(T[:,a]*(1-t)+T[:,b]*t)
cent=sim2.rest[np.minimum(tris,len(sim2.rest)-1)].mean(1)
breast_c=(cent[:,1]>1.30)&(cent[:,1]<1.45)&(np.abs(cent[:,0])<0.10)
print('UV cage_P20 tris cruzando spot: nao-peito',int((cand&~breast_c).sum()),
      'peito(areola)',int((cand&breast_c).sum()),'verts',len(sim2.rest))
for f in ('hands_pov_O.npz','hands_pov_altO.npz','hands_pov_P.npz','hands_pov_altP.npz','hands_pov_altP2.npz','hands_pov_P23.npz','hands_pov_P26.npz','hands_pov_P28.npz'):
    try: metrics(f,f)
    except FileNotFoundError: print(f,'ausente')
dd=np.linalg.norm(pP-base,axis=1)
print('P dose1 desloc mm max',round(float(dd.max()*1000),1),
      'verts>2mm',int((dd>0.002).sum()),'verts>4mm',int((dd>0.004).sum()))
# arco inferior: y minimo do peito por faixa |x| (prateleira = plano)
for lab,pp in [('O',pO),('P',pP)]:
    row=[]
    for lo,hi in [(0.0,0.03),(0.03,0.06),(0.06,0.09),(0.09,0.12)]:
        s=breast&(np.abs(pp[:,0])>=lo)&(np.abs(pp[:,0])<hi)&(pp[:,2]>0.14)
        row.append(f'|x|{lo}-{hi} ymin{pp[s,1].min():.3f} zmax{pp[s,2].max():.3f}')
    print('arco',lab,' | '.join(row))
for f in ['proj/hands_pov_P.glb','proj/hands_pov_altP.glb','proj/hands_pov_P23.glb','proj/hands_pov_P26.glb','proj/hands_pov_P28.glb','proj/cage_P20.glb',
          'proj/dicts/depoisO1.json','proj/dicts/depoisO2.json','renders/P28b2_face.png','renders/O3b2_face.png']:
    try: print(f,hashlib.sha256(open(f,'rb').read()).hexdigest())
    except FileNotFoundError: print(f,'ausente')
