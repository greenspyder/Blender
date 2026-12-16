#!/usr/bin/env python3
"""Juntar as duas massas da nadega (Lucas 2026-12-16 00:10): dobra no
meio da bunda sobre outra camada no perfil. Regulariza o perfil de
profundidade posterior (curva unica suave em y) + Taubin forte
mascarado, mantendo maior para os lados, pendendo suave, sulco e patch."""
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
FORCA=float(os.environ.get('FORCA','1.0'))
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
        # banda larga: da dobra ate acima da coroa, sem degrau de mascara
        yband=smoothstep(0.72,0.84,y)*(1-smoothstep(1.10,1.22,y))
        lat=smoothstep(0.02,0.07,np.abs(x))*(1-smoothstep(0.26,0.33,np.abs(x)))
        mg=surf*yband*(z<0.05)*(deg>=3)
        if nome=='body.011' and pi==1: mg*=0.5
        p2=orig.copy()
        # 1) regularizar perfil de profundidade: z medio por faixa (x,y)
        #    suavizado em y -> superficie unica, sem camada/dobra
        sel=(nome=='body.011')&(post>0.5)&(y>0.76)&(y<1.14)&(np.abs(x)>0.03)&(np.abs(x)<0.26)
        if sel.sum()>200:
            yb=np.linspace(0.76,1.14,20); xb=np.linspace(0.03,0.26,9)
            yi=np.clip(np.digitize(y,yb)-1,0,len(yb)-2)
            xi=np.clip(np.digitize(np.abs(x),xb)-1,0,len(xb)-2)
            grid=np.full((len(xb)-1,len(yb)-1),np.nan)
            for a in range(len(xb)-1):
                for b in range(len(yb)-1):
                    m=sel&(xi==a)&(yi==b)
                    if m.sum()>=3: grid[a,b]=np.median(z[m])
            # preencher buracos e suavizar forte em y (curva unica)
            for a in range(grid.shape[0]):
                row=grid[a]; ok=~np.isnan(row)
                if ok.sum()>=2: row[:]=np.interp(np.arange(len(row)),np.where(ok)[0],row[ok])
                for _ in range(60):
                    row[1:-1]+=0.45*(0.5*(row[:-2]+row[2:])-row[1:-1])
                grid[a]=row
            alvo=grid[xi,yi]
            w=0.55*FORCA*post*yband*lat
            p2[:,2]=z+(alvo-z)*np.clip(w,0,0.85)
        # 2) Taubin forte mascarado: derrete a dobra restante
        p2=taubin(p2,e,mg,round((110 if nome=='body.011' else 45)*FORCA))
        for g in groups.values():
            if len(g)>1 and mg[g].max()>0: p2[g]=p2[g].mean(axis=0)
        # sulco preservado (leve, sem recriar camada)
        p2[:,2]+=0.008*np.exp(-(x/0.017)**2)*gauss(y,0.96,0.10)*post
        d=np.linalg.norm(p2-orig,axis=1); over=d>0.040
        if over.any(): p2[over]=orig[over]+(p2[over]-orig[over])*(0.040/d[over])[:,None]
        nb=diffuse(nrm,e,np.maximum(mg,surf*yband*0.9),70)
        ln=np.linalg.norm(nb,axis=1,keepdims=True); nb=np.where(ln>0,nb/np.maximum(ln,1e-9),nrm)
        mhip=(y>0.88)&(y<1.0); hip=np.abs(orig[mhip,0]).max()*2 if mhip.any() else 0; hip2=np.abs(p2[mhip,0]).max()*2 if mhip.any() else 0
        print(f'{nome} prim{pi} desloc max {d.max()*1000:.1f}mm quadril {hip:.3f}->{hip2:.3f}')
        if nome=='body.011' and pi in (0,1): gemeo[pi]=(orig,p2,nb,joints,weights)
        for attr,arr in (('POSITION',p2),('NORMAL',nb)):
            offb,nbts=glb.acc_range(prim['attributes'][attr])
            raw=arr.astype('<f4').tobytes(); assert len(raw)==nbts
            data[offb:offb+nbts]=raw
    open(out,'wb').write(bytes(data)); print('escrito',out,len(data))
if __name__=='__main__': main()
