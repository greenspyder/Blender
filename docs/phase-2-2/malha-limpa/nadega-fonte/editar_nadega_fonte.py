#!/usr/bin/env python3
"""Nadega redondinha autorada na geometria (base limpa 6e8ea8b via 26b3604).
Uma deformacao simples, sem empilhar campo: topo cai p/ lados, bojo
esferico por banda, baixo sem asas (coxa afunila, dobra curva, fundo
pende no centro), patch folha vertical. Aplica em pele+roupa+panties
p/ nao vazar vestido; morph opening e delta relativo, carrega junto.
Uso: editar_nadega_fonte.py <hibana.glb> <forca>
"""
import json, struct, sys
import numpy as np
path, forca = sys.argv[1], float(sys.argv[2])
d = bytearray(open(path,'rb').read())
ln = struct.unpack('<I', d[12:16])[0]
j = json.loads(d[20:20+ln]); off = 20+ln
bln = struct.unpack('<I', d[off:off+4])[0]; b0 = off+8
DT={5126:'f4',5123:'u2',5125:'u4',5121:'u1'}; NC={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4}
def arr(i):
    a=j['accessors'][i]; bv=j['bufferViews'][a['bufferView']]
    assert 'byteStride' not in bv, 'stride nao suportado'
    o=b0+bv.get('byteOffset',0)+a.get('byteOffset',0)
    return np.frombuffer(d,dtype=DT[a['componentType']],count=a['count']*NC[a['type']],offset=o).reshape(-1,NC[a['type']])
def gauss(v,c,s): return np.exp(-0.5*((v-c)/s)**2)
def sstep(a,b,v):
    t=np.clip((v-a)/(b-a),0,1); return t*t*(3-2*t)
def desloca(v):
    x,y,z=v[:,0],v[:,1],v[:,2]; ax=np.abs(x); sx=np.sign(x)
    reg=(ax<0.30)&(y>0.72)&(y<1.18)&(z<0.04)
    # centro baixo intocado (patch/canal/engajamento)
    reg &= ~((ax<0.045)&(y<0.99))
    d=np.zeros_like(v)
    # topo: prateleira cai e recolhe p/ os lados; cintura afunila
    # topo da esfera: mais alto no centro da banda, cai suave p/
    # lateral e p/ o sulco (sem degrau de prateleira)
    topo=sstep(1.00,1.10,y)*(1-sstep(1.14,1.20,y))
    d[:,1]-=0.034*topo*np.clip(((ax-0.11)/0.15)**2,0,1.6)
    g=gauss(ax,0.20,0.09)*gauss(y,1.06,0.08)
    d[:,0]-=sx*0.016*g
    # bojo esferico por banda
    er2=((ax-0.115)/0.11)**2+((y-0.95)/0.11)**2
    prof=np.sqrt(np.clip(1-er2,0,1))*(er2<1)
    d[:,2]-=0.012*prof; d[:,0]+=sx*0.006*prof*(ax-0.115)/0.11
    # baixo: asa da coxa afunila e sobe na lateral
    asa=sstep(0.15,0.26,ax)*(1-sstep(0.88,0.98,y))*sstep(0.70,0.79,y)
    d[:,0]-=sx*0.046*asa; d[:,1]+=0.016*asa
    # dobra curva sob a esfera + fundo pendendo no centro da banda
    dobra=gauss(y,0.845+1.1*(ax-0.105)**2,0.028)*gauss(ax,0.12,0.09)
    d[:,2]+=0.010*dobra; d[:,1]+=0.005*dobra
    pend=gauss(ax,0.105,0.06)*gauss(y,0.86,0.05)
    d[:,1]-=0.014*pend; d[:,2]-=0.008*pend
    # sulco do topo raso (ref: esferas se juntam em cima, fenda
    # escura so embaixo perto do anus): preenche o centro alto
    d[:,2]-=0.020*gauss(x,0.0,0.022)*gauss(y,1.03,0.07)
    reg2=(ax<0.05)&(y>0.90)&(y<1.18)&(z<0.04)
    return d*np.maximum(reg,reg2)[:,None]*forca
total=0
for n in j['nodes']:
    if 'mesh' not in n: continue
    nome=n.get('name','')
    if nome not in ('body.011','body.010','dress.001','panties.001'): continue
    for pi,pr in enumerate(j['meshes'][n['mesh']]['primitives']):
        v=arr(pr['attributes']['POSITION']).astype(np.float64)
        mat=j['materials'][pr['material']].get('name','') if 'material' in pr else ''
        if mat=='patch.mesh.anatomica':
            # folha vertical: estreita, topo mais estreito, alonga
            f=(0.80-0.20*sstep(0.90,0.98,v[:,1]))**forca
            v[:,0]*=f; v[:,1]=0.90+(v[:,1]-0.90)*(1+0.06*forca)
            arr(pr['attributes']['POSITION'])[:]=v.astype('f4')
            if pr.get('targets'):
                t=arr(pr['targets'][0]['POSITION']).astype(np.float64); t[:,0]*=0.78**forca
                arr(pr['targets'][0]['POSITION'])[:]=t.astype('f4')
            total+=len(v); print(nome,pi,mat,'patch folha',len(v)); continue
        if mat=='canal.vaginal': continue
        dv=desloca(v); v2=v+dv
        arr(pr['attributes']['POSITION'])[:]=v2.astype('f4')
        total+=int((np.abs(dv).max(1)>0.0004).sum())
        print(nome,pi,mat,'movidos',int((np.abs(dv).max(1)>0.0004).sum()),'max mm',round(float(np.abs(dv).max())*1000,1))
open(path,'wb').write(d)
print('total',total,'forca',forca)
