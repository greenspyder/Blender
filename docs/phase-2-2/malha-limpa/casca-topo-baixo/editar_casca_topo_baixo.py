#!/usr/bin/env python3
"""Casca topo/baixo da nadega na geometria (sobre 5cddde0, base boa).
Uma deformacao simples, sem empilhar campo (Lucas: so redondinha;
empilhar piorou, 26b3604 restaurou a base boa).
Medido no GLB 5cddde0 (posterior): topo zmin y1,06 -149 -> y1,10
-120 -> y1,14 -92 (prateleira); baixo zmin y0,86 -146 -> y0,82
-112 -> y0,78 -65 (plano diagonal/asa). Correcao: profundidade
posterior sobe suave p/ cintura e desce pendendo p/ dobra, cantos
externos topo/baixo recolhem — esfera continua, nao slab+asa.
Pele+roupa+panties juntos; patch/canal/centro baixo intocados;
morph opening e delta relativo e carrega a forma.
Uso: editar_casca_topo_baixo.py <hibana.glb> <forca>
"""
import json, struct, sys
import numpy as np
path, forca = sys.argv[1], float(sys.argv[2])
d = bytearray(open(path,'rb').read())
ln = struct.unpack('<I', d[12:16])[0]
j = json.loads(d[20:20+ln]); off = 20+ln
b0 = off+8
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
    reg=(ax<0.30)&(y>0.70)&(y<1.22)&(z<0.04)
    reg &= ~((ax<0.045)&(y<0.99))          # centro baixo/patch
    post=np.clip((-z-0.01)/0.08,0,1)        # so face posterior
    d=np.zeros_like(v)
    banda=gauss(ax,0.115,0.075)
    # topo: profundidade sobe suave p/ cintura (sem prateleira)
    d[:,2]-=0.020*gauss(y,1.10,0.045)*banda
    d[:,2]-=0.010*gauss(y,1.15,0.035)*banda
    # canto externo do topo recolhe (silhueta redonda, nao quadrada)
    canto_t=sstep(0.16,0.24,ax)*gauss(y,1.04,0.05)
    d[:,0]-=sx*0.018*canto_t; d[:,1]-=0.010*canto_t
    # baixo: fundo pende (profundidade desce p/ dobra, sem asa plana)
    d[:,2]-=0.022*gauss(y,0.825,0.040)*banda
    d[:,2]-=0.010*gauss(y,0.775,0.032)*banda
    d[:,1]-=0.008*gauss(y,0.83,0.04)*banda
    # canto externo de baixo sobe e recolhe p/ coxa (divisao sutil)
    canto_b=sstep(0.15,0.23,ax)*gauss(y,0.85,0.055)
    d[:,0]-=sx*0.020*canto_b; d[:,1]+=0.014*canto_b
    return d*(reg*post)[:,None]*forca
total=0
for n in j['nodes']:
    if 'mesh' not in n: continue
    nome=n.get('name','')
    if nome not in ('body.011','body.010','dress.001','panties.001'): continue
    for pi,pr in enumerate(j['meshes'][n['mesh']]['primitives']):
        mat=j['materials'][pr['material']].get('name','') if 'material' in pr else ''
        if mat in ('patch.mesh.anatomica','canal.vaginal'): continue
        v=arr(pr['attributes']['POSITION']).astype(np.float64)
        dv=desloca(v)
        arr(pr['attributes']['POSITION'])[:]= (v+dv).astype('f4')
        total+=int((np.abs(dv).max(1)>0.0004).sum())
        print(nome,pi,mat,'movidos',int((np.abs(dv).max(1)>0.0004).sum()),'max mm',round(float(np.abs(dv).max())*1000,1))
open(path,'wb').write(d)
print('total',total,'forca',forca)
