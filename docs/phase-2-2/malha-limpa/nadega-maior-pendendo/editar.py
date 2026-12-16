#!/usr/bin/env python3
"""Nadega maior igual referencias (Lucas 2026-12-16 00:05): gordura de
cima pende para baixo, maior para os lados, massa sobre a dobra.
Alarga lateral, desce massa superior, aprofunda coroas baixas,
preserva cintura/patch fechado/H16. Roupa acompanha."""
import os,sys
import numpy as np
sys.path.insert(0,os.path.expanduser('~/workspace/scratch/malha-limpa-2026-12-15/dobra'))
from reparar_dobra import Glb,smoothstep,edges_of
from collections import defaultdict
def gauss(v,c,s): return np.exp(-0.5*((v-c)/s)**2)
def welded(pos,idx):
    e=list(map(tuple,edges_of(idx))); groups=defaultdict(list)
    for i,p in enumerate(np.round(pos/0.0002).astype(int)): groups[tuple(p)].append(i)
    for g in groups.values():
        for a,b in zip(g,g[1:]): e.append((a,b))
    return np.array(e),groups
def diffuse(field,e,mask,iters,lam=0.45):
    deg=np.zeros(len(field)); np.add.at(deg,e[:,0],1); np.add.at(deg,e[:,1],1); deg[deg==0]=1
    f=field.copy()
    for _ in range(iters):
        s=np.zeros_like(f); np.add.at(s,e[:,0],f[e[:,1]]); np.add.at(s,e[:,1],f[e[:,0]])
        f=f+(lam*mask)[:,None]*(s/deg[:,None]-f)
    return f
def taubin(pos,e,mask,iters):
    deg=np.zeros(len(pos)); np.add.at(deg,e[:,0],1); np.add.at(deg,e[:,1],1); deg[deg==0]=1
    p=pos.copy()
    for _ in range(iters):
        for k in (0.5,-0.53):
            s=np.zeros_like(p); np.add.at(s,e[:,0],p[e[:,1]]); np.add.at(s,e[:,1],p[e[:,0]])
            p=p+(k*mask)[:,None]*(s/deg[:,None]-p)
    return p
GEOM={('body.011',0),('body.011',1),('body.010',0),('body.010',1),('body.010',2),('body.010',3),
      ('dress.001',0),('dress.001',1),('dress.001',2),('dress.001',3)}
def main():
    inp,out=sys.argv[1],sys.argv[2]
    glb=Glb(inp); data=bytearray(glb.data); gemeo={}
    for mi,pi,prim in glb.prims():
        nome=glb.mesh_node.get(mi)
        pos,nrm,joints,weights,idx=glb.prim_arrays(prim)
        orig=pos.copy(); x,y,z=orig[:,0],orig[:,1],orig[:,2]
        if nome=='body.011' and pi in (3,4):
            mae=0 if pi==3 else 1
            o0,p0,n0,j0,w0=gemeo[mae]
            d2=((orig[:,None,:]-o0[None,:,:])**2).sum(2); nn=d2.argmin(1)
            off=-0.0040 if pi==3 else 0.0012
            p2=p0[nn]+n0[nn]*off
            if pi==3: p2[:,0]*=0.55
            for attr,arr,dt in (('POSITION',p2,'<f4'),('NORMAL',n0[nn],'<f4'),('JOINTS_0',j0[nn],None),('WEIGHTS_0',w0[nn],'<f4')):
                offb,nb=glb.acc_range(prim['attributes'][attr])
                raw=arr.astype(glb.acc(prim['attributes'][attr]).dtype if dt is None else dt).tobytes()
                assert len(raw)==nb; data[offb:offb+nb]=raw
            continue
        if (nome,pi) not in GEOM: continue
        e,groups=welded(pos,idx)
        deg=np.zeros(len(pos)); np.add.at(deg,e[:,0],1); np.add.at(deg,e[:,1],1)
        post=np.clip((-nrm[:,2]-0.02)/0.40,0,1)
        post=np.maximum(post,1-smoothstep(-0.06,-0.01,z))
        side=smoothstep(0.25,0.65,np.abs(nrm[:,0]))
        surf=np.maximum(post,side*0.9)
        # banda nadega: nasce acima da dobra, morre antes da cintura
        yband=smoothstep(0.76,0.86,y)*(1-smoothstep(1.08,1.19,y))
        lat=smoothstep(0.035,0.10,np.abs(x))*(1-smoothstep(0.24,0.30,np.abs(x)))
        mg=surf*yband*(z<0.05)*(deg>=3)
        if nome=='body.011' and pi==1: mg*=0.5
        p2=orig.copy()
        # 1) maior para os lados: escala lateral com pico baixo (y~0.93)
        widen=0.13*gauss(y,0.935,0.105)*yband*lat*np.maximum(surf,0.35)
        p2[:,0]=x*(1+widen)
        # empurrao extra na silhueta lateral baixa
        p2[:,0]+=np.sign(x)*0.010*np.exp(-((np.abs(x)-0.20)/0.05)**2)*gauss(y,0.92,0.09)*surf
        # 2) gordura de cima pende para baixo: massa superior desce
        crown=np.exp(-((np.abs(x)-0.10)/0.065)**2)
        p2[:,1]+=-0.016*gauss(y,1.005,0.070)*crown*post
        p2[:,1]+=-0.010*gauss(y,0.955,0.055)*crown*post
        # 3) coroas mais para tras, massa baixa sobre a dobra (overhang)
        p2[:,2]+=-0.016*crown*gauss(y,0.945,0.085)*post
        p2[:,2]+=-0.010*np.exp(-((np.abs(x)-0.095)/0.060)**2)*gauss(y,0.885,0.045)*post
        # sulco preservado/aprofundado
        p2[:,2]+=0.013*np.exp(-(x/0.017)**2)*gauss(y,0.96,0.09)*post
        # suavizar mascara (sem saia/faceta)
        p2=taubin(p2,e,mg,65)
        for g in groups.values():
            if len(g)>1 and mg[g].max()>0: p2[g]=p2[g].mean(axis=0)
        d=np.linalg.norm(p2-orig,axis=1); over=d>0.048
        if over.any(): p2[over]=orig[over]+(p2[over]-orig[over])*(0.048/d[over])[:,None]
        nb=diffuse(nrm,e,np.maximum(mg,surf*yband*0.8),45)
        ln=np.linalg.norm(nb,axis=1,keepdims=True); nb=np.where(ln>0,nb/np.maximum(ln,1e-9),nrm)
        print(f'{nome} prim{pi} desloc max {d.max()*1000:.1f}mm p95 {np.percentile(d[d>0.001],95)*1000 if (d>0.001).any() else 0:.1f}mm')
        if nome=='body.011' and pi in (0,1): gemeo[pi]=(orig,p2,nb,joints,weights)
        for attr,arr in (('POSITION',p2),('NORMAL',nb)):
            offb,nbts=glb.acc_range(prim['attributes'][attr])
            raw=arr.astype('<f4').tobytes(); assert len(raw)==nbts
            data[offb:offb+nbts]=raw
    open(out,'wb').write(bytes(data)); print('escrito',out,len(data))
if __name__=='__main__': main()
