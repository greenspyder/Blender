#!/usr/bin/env python3
"""Nadega mais bonita + patch legivel sobre GLB bea743cc (2026-12-15 noite).
Campo: achata rolo lombar (y1,14 +z), arredonda topo das bandas (-z),
sulco central mais fundo (+z centro), Taubin mascarado + difusao normais.
Patch: relevo prim0 mais forte (labios/groove/anel anal), prim3 offset
normal +2,2mm e alargado x1,3 na parte vaginal, material interior mais
escuro/rosa. Preserva cintura (x intacto fora patch), H16/rosto (y>1,3
fora), homem (outra malha)."""
import os, sys, json, struct
import numpy as np
sys.path.insert(0, os.path.expanduser('~/workspace/scratch/malha-limpa-2026-12-15/dobra'))
from reparar_dobra import Glb, smoothstep, edges_of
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
    dose=float(sys.argv[3]) if len(sys.argv)>3 else 1.0
    glb=Glb(inp); data=bytearray(glb.data); gemeo={}
    for mi,pi,prim in glb.prims():
        nome=glb.mesh_node.get(mi)
        pos,nrm,joints,weights,idx=glb.prim_arrays(prim)
        orig=pos.copy(); x,y,z=orig[:,0],orig[:,1],orig[:,2]
        if nome=='body.011' and pi in (3,4):
            # gemeo: copia posicao/normal/pesos finais da prim mae (prim0/prim1)
            # pelo vertice mais proximo na posicao original; sem isso a difusao
            # de pesos antiga afunda o patch dentro da casca posada.
            mae=0 if pi==3 else 1
            o0,p0,n0,j0,w0=gemeo[mae]
            # busca vizinho (122/8 verts x prim mae, brute force ok)
            d2=((orig[:,None,:]-o0[None,:,:])**2).sum(2); nn=d2.argmin(1)
            off_mm=0.0009 if pi==3 else 0.0012
            p2=p0[nn]+n0[nn]*off_mm
            if pi==3:
                vag=1-smoothstep(0.88,0.92,y); p2[:,0]*=(1+0.10*vag)
            print(f'patch prim{pi} gemeo prim{mae} dist max {np.sqrt(d2.min(1)).max()*1000:.2f}mm offset {off_mm*1000:.1f}mm')
            for attr,arr,dt in (('POSITION',p2,'<f4'),('NORMAL',n0[nn],'<f4'),('JOINTS_0',j0[nn],None),('WEIGHTS_0',w0[nn],'<f4')):
                off,nb=glb.acc_range(prim['attributes'][attr])
                raw=arr.astype(glb.acc(prim['attributes'][attr]).dtype if dt is None else dt).tobytes()
                assert len(raw)==nb; data[off:off+nb]=raw
            continue
        if (nome,pi) not in GEOM: continue
        e,groups=welded(pos,idx)
        deg=np.zeros(len(pos)); np.add.at(deg,e[:,0],1); np.add.at(deg,e[:,1],1)
        post=np.clip((-nrm[:,2]-0.02)/0.40,0,1)
        post=np.maximum(post,1-smoothstep(-0.06,-0.01,z))
        ymask=smoothstep(0.79,0.86,y)*(1-smoothstep(1.20,1.27,y))
        lat=1-smoothstep(0.20,0.26,abs(x))
        sulco=0.20+0.80*smoothstep(0.010,0.042,abs(x))
        mg=post*ymask*lat*sulco*(z<0.03)*(deg>=3)
        if nome=='body.011' and pi==1: mg=mg*0.5
        p2=taubin(pos,e,mg,30)
        for g in groups.values():
            if len(g)>1 and mg[g].max()>0: p2[g]=p2[g].mean(axis=0)
        p2[:,0]=orig[:,0]  # largura/cintura intactas
        p2[:,1]=orig[:,1]+0.5*(p2[:,1]-orig[:,1])
        # campo de forma (so corpo + roupa acompanha)
        banda=gauss(abs(x),0.105,0.075)
        dz=np.zeros(len(pos))
        dz+=dose*0.011*gauss(y,1.145,0.034)*post*lat          # achata rolo lombar
        dz+=-dose*0.009*gauss(y,1.015,0.065)*banda*post        # topo banda redondo p/ tras
        dz+=-dose*0.006*gauss(y,0.93,0.055)*banda*post         # massa baixa
        dz+=dose*0.007*gauss(x,0,0.017)*gauss(y,1.00,0.13)*post # sulco
        dz+=-dose*0.005*gauss(y,0.86,0.030)*banda*post         # dobra menos reta: massa sobre dobra
        p2[:,2]+=dz
        # patch relevo prim0 dose forte
        if nome=='body.011' and pi==0:
            disp=np.zeros(len(pos)); vg=smoothstep(0.005,0.03,z)
            disp+=0.0032*np.exp(-((abs(x)-0.018)/0.009)**2)*gauss(y,0.855,0.045)*vg
            disp-=0.0030*np.exp(-(x/0.006)**2)*gauss(y,0.850,0.040)*vg
            disp+=0.0018*np.exp(-(x/0.030)**2)*gauss(y,0.905,0.030)*vg
            r=np.sqrt(x**2+(y-0.935)**2)
            back=(1-smoothstep(0.0,0.025,z))*smoothstep(-0.035,-0.02,z)
            disp+=(0.0022*np.exp(-((r-0.012)/0.006)**2)-0.0026*np.exp(-(r/0.007)**2))*back
            p2=p2+nrm*(dose*disp)[:,None]
            print(f'patch relevo max {abs(dose*disp).max()*1000:.1f}mm')
        d=np.linalg.norm(p2-orig,axis=1)
        over=d>0.020
        if over.any(): p2[over]=orig[over]+(p2[over]-orig[over])*(0.020/d[over])[:,None]
        nb=diffuse(nrm,e,np.maximum(mg,post*ymask*lat*0.8),50)
        ln=np.linalg.norm(nb,axis=1,keepdims=True); nb=np.where(ln>0,nb/np.maximum(ln,1e-9),nrm)
        print(f'{nome} prim{pi} desloc max {d.max()*1000:.1f}mm p95mask {(np.percentile(d[mg>0.5],95) if (mg>0.5).any() else 0)*1000:.1f}mm')
        if nome=='body.011' and pi in (0,1): gemeo[pi]=(orig,p2,nb,joints,weights)
        for attr,arr in (('POSITION',p2),('NORMAL',nb)):
            off,nbts=glb.acc_range(prim['attributes'][attr])
            raw=arr.astype('<f4').tobytes(); assert len(raw)==nbts
            data[off:off+nbts]=raw
    # material patch mais escuro/rosa (repack JSON)
    g=json.loads(bytes(data[20:20+struct.unpack('<I',data[12:16])[0]]))
    for m in g['materials']:
        if m.get('name')=='skin.patch.interior':
            m['pbrMetallicRoughness']['baseColorFactor']=[0.50,0.20,0.22,1.0]
            m['pbrMetallicRoughness']['roughnessFactor']=0.55
    js=json.dumps(g,separators=(',',':')).encode()
    js+=b' '*((4-len(js)%4)%4)
    bin_off=20+struct.unpack('<I',data[12:16])[0]+8
    bin_chunk=bytes(data[bin_off-8:])
    out_bytes=b'glTF'+struct.pack('<II',2,12+8+len(js)+len(bin_chunk))+struct.pack('<I',len(js))+b'JSON'+js+bin_chunk
    open(out,'wb').write(out_bytes)
    print('escrito',out,len(out_bytes))

if __name__=='__main__': main()
