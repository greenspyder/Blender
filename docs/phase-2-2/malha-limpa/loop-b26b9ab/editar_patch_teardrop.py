#!/usr/bin/env python3
"""Loop b26b9ab: patch teardrop (opening).
Perfil x por altura: topo/anus estreito, meio cheio, fundo
arredonda — folha teardrop em vez de dois lobos/coracao.
Anus achata e clareia; interior central aprofunda (era chama
palida). Base+morph juntos p/ fechada e aberta coerentes.
Uso: python3 editar_patch_teardrop.py <hibana.glb>
"""
import json, struct, sys
import numpy as np
src=sys.argv[1]; d=bytearray(open(src,'rb').read())
ln=struct.unpack('<I',d[12:16])[0]; g=json.loads(d[20:20+ln]); bs=20+ln+8
def acc(i):
 a=g['accessors'][i]; bv=g['bufferViews'][a['bufferView']]
 dt={5126:np.float32,5123:np.uint16,5125:np.uint32,5121:np.uint8}[a['componentType']]
 n={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4}[a['type']]
 o=bs+bv.get('byteOffset',0)+a.get('byteOffset',0)
 return np.frombuffer(bytes(d),dtype=dt,count=a['count']*n,offset=o).reshape(-1,n).astype(np.float64),o,dt
def write(i,arr):
 _,o,dt=acc(i); raw=arr.astype(dt).tobytes(); d[o:o+len(raw)]=raw
pr=g['meshes'][3]['primitives'][3]
pos,_,_=acc(pr['attributes']['POSITION']); tgt,_,_=acc(pr['targets'][0]['POSITION']); col,_,_=acc(pr['attributes']['COLOR_0'])
y=pos[:,1]
# perfil teardrop: (y, escala x)
prof=np.interp(y,[0.80,0.84,0.87,0.90,0.92,0.94,0.985],[0.86,0.97,1.00,0.92,0.78,0.62,0.58])
pos[:,0]*=prof; tgt[:,0]*=prof
# anus: faixa rosa acima da vagina achata/estreita/clareia
anus=(y>0.912)&(y<0.948)&(col[:,3]>0.15)
pos[anus,0]*=0.72; tgt[anus,0]*=0.72
pos[anus,1]=0.930+(pos[anus,1]-0.930)*0.78
tgt[anus,1]*=0.78
col[anus,:3]=col[anus,:3]*0.35+np.array([0.88,0.58,0.52])*0.65
# interior central: aprofunda o rosa (sem chama palida)
inner=(np.abs(pos[:,0])<0.009)&(y>0.842)&(y<0.905)&(col[:,3]>0.25)
col[inner,0]*=0.78; col[inner,1]*=0.58; col[inner,2]*=0.62
write(pr['attributes']['POSITION'],pos); write(pr['targets'][0]['POSITION'],tgt); write(pr['attributes']['COLOR_0'],col)
open(src,'wb').write(d)
op=pos+tgt
print('patch teardrop ok; aberto largura max mm',round((op[:,0].max()-op[:,0].min())*1000,1),'anus verts',int(anus.sum()),'inner verts',int(inner.sum()))
