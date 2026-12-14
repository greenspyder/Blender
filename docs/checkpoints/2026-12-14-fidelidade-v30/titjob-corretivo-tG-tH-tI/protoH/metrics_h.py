"""Metricas H vs G: clip/dist/contato/oclusao, max_local por variante,
coxa (raio secao), frente peito, rosto byte, custo morphs."""
from search_h import *
from harness import maxlocal
import json, hashlib
sim2=Sim('proj/cage.glb')
for label,path in [('G11','proj/dicts/depoisG11.json'),('H6c','proj/dicts/depoisH6c.json')]:
    r=eval_h(json.load(open(path)))
    print(label,'clip in1',r['inside1'],'/920 in085',r['inside085'],'deep',r['deep'],
          'mind',round(r['mind'],1),'p10',round(r['p10'],1),'contact',r['contact'],
          'occ',r['occ'],'bcontact',r['bcontact'],'binside',r['binside'])
    for s in 'LR':
        tips=np.array([r['joints'][s][fn][2] for fn in FINGERS])
        print(' ',s,'hand',np.round(r['hand'][s],3).tolist(),
              'thumbtip',np.round(r['joints'][s]['thumb'][2],3).tolist(),
              'ftips y-range',round(float(tips[:,1].max()-tips[:,1].min())*1000,1),'mm',
              'x-range',round(float(np.abs(tips[:,0]).max()-np.abs(tips[:,0]).min())*1000,1),'mm')
d=json.load(open('proj/dicts/depoisH6c.json'))
pen=pen_posed('proj/penis_hibana.glb'); tree=cKDTree(np.vstack(pen))
for var,mw_extra in [('a',{'protoG_breast_a':1}),('b',{'protoG_breast_b':1}),
                     ('b2',{'protoH_breast_b2':1}),('c',{'protoG_breast_c':1})]:
    mw=dict(MW); mw.update({'protoG_thigh':1,'protoH_cap':1,'protoH_thigh2':1}); mw.update(mw_extra)
    p,_=sim2.posed(d,mw)
    dist,_=tree.query(p)
    sel=(np.abs(sim2.rest[:,0])<0.12)&(sim2.rest[:,1]>1.24)&(sim2.rest[:,1]<1.48)&(p[:,2]>0.15)
    print('variante',var,'frontz',round(float(p[sel,2].max()),3),
          'gap peito-peca mm',round(float(dist[sel].min()*1000),1),maxlocal(sim2.rest,p,sim2.idx))
# coxa: raio p95 da secao ao redor do eixo femur em t=0.25/0.5, G vs H
for label,mw_extra in [('G',{'protoG_breast_b':1,'protoG_thigh':1}),
                       ('H',{'protoG_breast_b':1,'protoG_thigh':1,'protoH_cap':1,'protoH_thigh2':1})]:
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
for f in ['renders_G_ref/G11b_face.png','renders/H7b_face.png']:
    print(f,hashlib.sha256(open(f,'rb').read()).hexdigest())
print('probe H7b',open('probe_H7b.json').read()[:600])
