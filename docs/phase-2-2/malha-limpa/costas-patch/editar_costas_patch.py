#!/usr/bin/env python3
"""Costas: suaviza elevacao y1,24-1,30 + transicao cintura.
Patch: desenho autorado em COLOR_0 na casca (labios rosados, fenda,
monte, anus pequeno rosado acima) igual videos; prim interior estreita
e rosa suave, recuada p/ nao ler forma roxa geometrica. Sem crater."""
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
def desenho(pos,nrm):
    x,y,z=pos[:,0],pos[:,1],pos[:,2]
    col=np.ones((len(pos),3))
    frente=smoothstep(-0.025,0.005,z)  # perineo/vagina
    tras=1-smoothstep(-0.005,0.015,z)  # anus posterior
    def pinta(mask,cor):
        nonlocal col
        m=np.clip(mask,0,1)[:,None]
        col=col*(1-m)+np.array(cor)[None,:]*m
    # monte suave rosado claro
    pinta(0.45*gauss(x,0,0.020)*gauss(y,0.898,0.026)*frente,(1.0,0.72,0.72))
    # labios: duas bandas alongadas rosadas
    lab=np.exp(-((abs(x)-0.0105)/0.0060)**2)*gauss(y,0.848,0.040)*frente
    pinta(0.55*lab,(1.0,0.66,0.68))
    # interior entre labios, rosa mais vivo estreito
    pinta(0.60*np.exp(-(x/0.0045)**2)*gauss(y,0.845,0.034)*frente,(0.97,0.55,0.60))
    # fenda central escura fina
    pinta(0.75*np.exp(-(x/0.0018)**2)*gauss(y,0.848,0.036)*frente,(0.62,0.34,0.38))
    # anus pequeno rosado acima: anel + centro
    r=np.sqrt(x**2+(y-0.935)**2)
    pinta(0.85*np.exp(-((r-0.0105)/0.0050)**2)*tras,(1.0,0.55,0.58))
    pinta(0.90*np.exp(-(r/0.0035)**2)*tras,(0.55,0.26,0.30))
    n=int((np.abs(col-1).max(1)>0.05).sum())
    print(f'desenho COLOR_0 verts pintados {n}')
    return col.astype('<f4')
def main():
    inp,out=sys.argv[1],sys.argv[2]
    glb=Glb(inp); data=bytearray(glb.data); gemeo={}; cores=None
    for mi,pi,prim in glb.prims():
        nome=glb.mesh_node.get(mi)
        pos,nrm,joints,weights,idx=glb.prim_arrays(prim)
        orig=pos.copy(); x,y,z=orig[:,0],orig[:,1],orig[:,2]
        if nome=='body.011' and pi in (3,4):
            mae=0 if pi==3 else 1
            o0,p0,n0,j0,w0=gemeo[mae]
            d2=((orig[:,None,:]-o0[None,:,:])**2).sum(2); nn=d2.argmin(1)
            off=-0.0040 if pi==3 else 0.0012  # interior recuado sob desenho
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
        lat=1-smoothstep(0.17,0.24,abs(x))
        ymask=smoothstep(1.02,1.10,y)*(1-smoothstep(1.30,1.38,y))
        mg=post*ymask*lat*(z<0.02)*(deg>=3)
        if nome=='body.011' and pi==1: mg*=0.5
        p2=taubin(pos,e,mg,45)
        for g in groups.values():
            if len(g)>1 and mg[g].max()>0: p2[g]=p2[g].mean(axis=0)
        p2[:,0]=orig[:,0]
        p2[:,1]=orig[:,1]+0.5*(p2[:,1]-orig[:,1])
        dz=np.zeros(len(pos))
        dz+=0.009*gauss(y,1.275,0.042)*post*lat          # elevação costas p/ dentro
        dz+=0.005*gauss(y,1.225,0.030)*post*lat          # ombro da elevação
        dz+=-0.004*gauss(y,1.165,0.032)*post*lat         # preenche vale cintura
        dz+=0.004*gauss(y,1.125,0.028)*post*lat          # rolo lombar residual
        p2[:,2]+=dz
        d=np.linalg.norm(p2-orig,axis=1)
        over=d>0.016
        if over.any(): p2[over]=orig[over]+(p2[over]-orig[over])*(0.016/d[over])[:,None]
        nb=diffuse(nrm,e,np.maximum(mg,post*ymask*lat*0.8),50)
        ln=np.linalg.norm(nb,axis=1,keepdims=True); nb=np.where(ln>0,nb/np.maximum(ln,1e-9),nrm)
        print(f'{nome} prim{pi} costas desloc max {d.max()*1000:.1f}mm')
        if nome=='body.011' and pi in (0,1): gemeo[pi]=(orig,p2,nb,joints,weights)
        if nome=='body.011' and pi==0: cores=desenho(p2,nb)
        for attr,arr in (('POSITION',p2),('NORMAL',nb)):
            offb,nbts=glb.acc_range(prim['attributes'][attr])
            raw=arr.astype('<f4').tobytes(); assert len(raw)==nbts
            data[offb:offb+nbts]=raw
    # repack: material patch rosa suave + COLOR_0 novo na prim0 body.011
    ln0=struct.unpack('<I',data[12:16])[0]
    g=json.loads(bytes(data[20:20+ln0]))
    for m in g['materials']:
        if m.get('name')=='skin.patch.interior':
            m['pbrMetallicRoughness']['baseColorFactor']=[0.92,0.46,0.50,0.0]
            m['alphaMode']='BLEND'
            m['pbrMetallicRoughness']['roughnessFactor']=0.5
    bin_off=20+ln0+8
    bin_chunk=bytearray(data[bin_off:])
    # alinhar 4
    while len(bin_chunk)%4: bin_chunk.append(0)
    cores_bytes=cores.tobytes()
    bv=len(g['bufferViews'])
    g['bufferViews'].append({'buffer':0,'byteOffset':len(bin_chunk),'byteLength':len(cores_bytes)})
    acc=len(g['accessors'])
    g['accessors'].append({'bufferView':bv,'componentType':5126,'count':len(cores),'type':'VEC3',
                           'min':[float(v) for v in cores.min(0)],'max':[float(v) for v in cores.max(0)]})
    bin_chunk+=cores_bytes
    g['buffers'][0]['byteLength']=len(bin_chunk)
    for n in g['nodes']:
        if n.get('name')=='body.011':
            g['meshes'][n['mesh']]['primitives'][0]['attributes']['COLOR_0']=acc
    js=json.dumps(g,separators=(',',':')).encode(); js+=b' '*((4-len(js)%4)%4)
    out_bytes=(b'glTF'+struct.pack('<II',2,12+8+len(js)+8+len(bin_chunk))
               +struct.pack('<I',len(js))+b'JSON'+js
               +struct.pack('<I',len(bin_chunk))+b'BIN\x00'+bytes(bin_chunk))
    open(out,'wb').write(out_bytes)
    print('escrito',out,len(out_bytes))
if __name__=='__main__': main()
