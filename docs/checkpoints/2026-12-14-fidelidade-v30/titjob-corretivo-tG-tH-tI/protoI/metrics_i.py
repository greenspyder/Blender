"""Metricas I vs H: grip dela (clip/contato/oclusao), maos dele (bbox,
distancia a superficie do peito aprox elipsoide, oclusao do bico),
max_local por variante, coxa raio secao, frente peito, rosto byte."""
from search_i import *
from harness import maxlocal
import json, hashlib
sim2=Sim('proj/cage.glb')
for label,path in [('H6c','proj/dicts/depoisH6c.json'),('I1','proj/dicts/depoisI1.json'),
                   ('I2','proj/dicts/depoisI2.json'),('I3','proj/dicts/depoisI3.json')]:
    r=sh.eval_h(json.load(open(path)))
    print(label,'clip in1',r['inside1'],'/920 in085',r['inside085'],'deep',r['deep'],
          'mind',round(r['mind'],1),'p10',round(r['p10'],1),'contact',r['contact'],
          'occ',r['occ'],'bcontact',r['bcontact'],'binside',r['binside'])
d=json.load(open('proj/dicts/depoisI1.json'))
pen=pen_posed('proj/penis_hibana.glb'); tree=cKDTree(np.vstack(pen))
for var,mw_extra in [('a',{'protoG_breast_a':1}),('b',{'protoG_breast_b':1}),
                     ('b2',{'protoH_breast_b2':1}),('c',{'protoG_breast_c':1})]:
    mw=dict(MW); mw.update({'protoG_thigh':1,'protoH_cap':1,'protoH_thigh2':1,
                            'protoI_squeeze':1,'protoI_thigh3':1}); mw.update(mw_extra)
    p,_=sim2.posed(d,mw)
    dist,_=tree.query(p)
    sel=(np.abs(sim2.rest[:,0])<0.12)&(sim2.rest[:,1]>1.24)&(sim2.rest[:,1]<1.48)&(p[:,2]>0.15)
    print('variante',var,'frontz',round(float(p[sel,2].max()),3),
          'gap peito-peca mm',round(float(dist[sel].min()*1000),1),maxlocal(sim2.rest,p,sim2.idx))
for label,mw_extra in [('H',{'protoH_breast_b2':1,'protoG_thigh':1,'protoH_cap':1,'protoH_thigh2':1}),
                       ('I',{'protoH_breast_b2':1,'protoG_thigh':1,'protoH_cap':1,'protoH_thigh2':1,
                             'protoI_squeeze':1,'protoI_thigh3':1})]:
    mw=dict(MW); mw.update(mw_extra); p,_=sim2.posed(d,mw)
    out=[]
    for side in (1,-1):
        hip=np.array([side*0.094,0.425,0.005]); knee=np.array([side*0.279,0.326,0.404])
        axis=knee-hip; L=np.linalg.norm(axis); u=axis/L
        rel=p-hip; t=(rel@u)/L
        proj=hip+np.outer(np.clip(t,0,1)*L,u); r=np.linalg.norm(p-proj,axis=1)
        m=(sim2.rest[:,1]>0.62)&(sim2.rest[:,1]<1.02)&(np.sign(sim2.rest[:,0])==side)
        for tt in (0.25,0.5):
            s=m&(np.abs(t-tt)<0.06)
            out.append(f's{side} t{tt} r_p95 {np.percentile(r[s],95)*1000:.0f}mm n{s.sum()}')
    print('coxa',label,' | '.join(out))
# maos dele: distancia ao elipsoide do peito e cobertura do bico (frontal)
hz=np.load('hands_pov.npz'); hp=hz['pos']
print('maos dele verts',len(hp),'bbox',np.round(hp.min(0),3),np.round(hp.max(0),3))
for side in (1,-1):
    sel=hp[np.sign(hp[:,0])==side]
    q=(sel-np.array([side*0.055,0.71,0.185]))/np.array([0.06,0.075,0.065])
    ee=np.linalg.norm(q,axis=1)
    nip=np.array([side*0.033,0.712,0.246])
    front=sel[sel[:,2]>nip[2]]
    dxy=np.linalg.norm(front[:,:2]-nip[:2],axis=1) if len(front) else np.array([9])
    print(f'mao dele s{side} verts{len(sel)} elipsoide e<0.8:{int((ee<0.8).sum())} '
          f'0.92-1.18:{int(((ee>0.92)&(ee<1.18)).sum())} emin{ee.min():.2f} '
          f'verts frente do bico:{len(front)} dist_xy_min_bico {dxy.min()*1000:.0f}mm')
for f in ['renders/H7b_face.png','renders/I6b2_face.png']:
    try: print(f,hashlib.sha256(open(f,'rb').read()).hexdigest())
    except FileNotFoundError: print(f,'ausente')
