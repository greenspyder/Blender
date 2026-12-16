#!/usr/bin/env python3
"""Vagina/anus fechados levemente abertos igual ref esquerda (b1):
monte palido pequeno, labios curtos rosados, fenda fina levemente
aberta, anus pequeno rosado acima. Nadegas: bandas mais redondas,
sulco mais fundo, massa baixa continua, dobra suave. Sem crater."""
import os,sys,json,struct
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
def desenho(pos):
    x,y,z=pos[:,0],pos[:,1],pos[:,2]
    col=np.ones((len(pos),3))
    frente=smoothstep(-0.020,0.008,z)
    tras=1-smoothstep(-0.008,0.012,z)
    def pinta(mask,cor):
        nonlocal col
        m=np.clip(mask,0,1)[:,None]
        col=col*(1-m)+np.array(cor)[None,:]*m
    # monte palido pequeno e suave (ref esquerda: area clara discreta)
    pinta(0.35*gauss(x,0,0.016)*gauss(y,0.885,0.020)*frente,(1.0,0.80,0.78))
    # labios curtos, fechados, rosados suaves (nao streak longo)
    lab=np.exp(-((abs(x)-0.0085)/0.0048)**2)*gauss(y,0.852,0.026)*frente
    pinta(0.65*lab,(1.0,0.70,0.70))
    # interior levemente aberto: rosa estreito entre labios
    pinta(0.70*np.exp(-(x/0.0032)**2)*gauss(y,0.850,0.022)*frente,(0.98,0.60,0.64))
    # fenda fina central
    pinta(0.80*np.exp(-(x/0.0013)**2)*gauss(y,0.852,0.024)*frente,(0.60,0.32,0.36))
    # anus pequeno rosado acima, anel discreto + centro
    r=np.sqrt(x**2+(y-0.932)**2)
    pinta(0.70*np.exp(-((r-0.0080)/0.0038)**2)*tras,(1.0,0.62,0.62))
    pinta(0.85*np.exp(-(r/0.0026)**2)*tras,(0.58,0.30,0.34))
    print('desenho verts',int((np.abs(col-1).max(1)>0.05).sum()))
    return col.astype('<f4')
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
        # mascara nadega posterior
        ymask=smoothstep(0.80,0.90,y)*(1-smoothstep(1.14,1.24,y))
        lat=1-smoothstep(0.20,0.27,abs(x))
        mg=post*ymask*lat*(z<0.03)*(deg>=3)
        if nome=='body.011' and pi==1: mg*=0.5
        p2=taubin(pos,e,mg,55)
        for g in groups.values():
            if len(g)>1 and mg[g].max()>0: p2[g]=p2[g].mean(axis=0)
        # campo forma: coroas p/ tras, sulco p/ dentro, massa baixa
        dz=np.zeros(len(pos)); dx=np.zeros(len(pos))
        crown=np.exp(-((abs(x)-0.095)/0.055)**2)*gauss(y,0.985,0.075)
        dz+=-0.013*crown*post
        low=np.exp(-((abs(x)-0.090)/0.060)**2)*gauss(y,0.915,0.050)
        dz+=-0.008*low*post
        groove=np.exp(-(x/0.016)**2)*gauss(y,0.985,0.085)
        dz+=0.014*groove*post
        # arredondar lateral: empurra p/ fora no pico do quadril
        dx+=np.sign(x)*0.004*np.exp(-((abs(x)-0.20)/0.045)**2)*gauss(y,0.98,0.09)*post
        # relevo patch fechado: monte/labios suaves p/ frente, fenda leve p/ dentro
        frente=smoothstep(-0.020,0.008,z)
        if nome=='body.011':
            dz+=-0.0035*gauss(x,0,0.014)*gauss(y,0.878,0.020)*frente
            dz+=-0.0025*np.exp(-((abs(x)-0.0085)/0.005)**2)*gauss(y,0.852,0.026)*frente
            dz+=0.0020*np.exp(-(x/0.0035)**2)*gauss(y,0.850,0.024)*frente
        p2[:,2]+=dz; p2[:,0]+=dx
        # preservar x/y fora do campo lateral pequeno
        d=np.linalg.norm(p2-orig,axis=1); over=d>0.018
        if over.any(): p2[over]=orig[over]+(p2[over]-orig[over])*(0.018/d[over])[:,None]
        nb=diffuse(nrm,e,np.maximum(mg,post*ymask*lat*0.8),55)
        ln=np.linalg.norm(nb,axis=1,keepdims=True); nb=np.where(ln>0,nb/np.maximum(ln,1e-9),nrm)
        print(f'{nome} prim{pi} desloc max {d.max()*1000:.1f}mm')
        if nome=='body.011' and pi in (0,1): gemeo[pi]=(orig,p2,nb,joints,weights)
        for attr,arr in (('POSITION',p2),('NORMAL',nb)):
            offb,nbts=glb.acc_range(prim['attributes'][attr])
            raw=arr.astype('<f4').tobytes(); assert len(raw)==nbts
            data[offb:offb+nbts]=raw
        if nome=='body.011' and pi==0 and 'COLOR_0' in prim['attributes']:
            cores=desenho(p2)
            offb,nbts=glb.acc_range(prim['attributes']['COLOR_0'])
            raw=cores.tobytes(); assert len(raw)==nbts,(len(raw),nbts)
            data[offb:offb+nbts]=raw
    open(out,'wb').write(bytes(data)); print('escrito',out,len(data))
if __name__=='__main__': main()
