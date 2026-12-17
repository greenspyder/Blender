#!/usr/bin/env python3
"""Restaura a casca da melhor base julgada sem regredir o resto.

Uso: restaurar_casca_base_boa.py <hibana_base_boa.glb> <hibana.glb>
Copia POSITION/NORMAL de body.010/body.011/dress.001/panties.001
da base boa (26b3604, restauracao de 6e8ea8b) para o GLB atual,
preservando patch/canal atuais. As deformacoes 5cddde0/cd044c9/
0651f9a estreitaram/aprofundaram a casca e a folha leu slab com
cantos quadrados; nao empilhar campo novo sobre ela.
"""
import json,struct,sys
import numpy as np
DT={5126:'f4',5123:'u2',5125:'u4',5121:'u1'};NC={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4}
def load(p):
 d=bytearray(open(p,'rb').read());ln=struct.unpack('<I',d[12:16])[0];j=json.loads(d[20:20+ln]);b0=20+ln+8
 def arr(i):
  a=j['accessors'][i];bv=j['bufferViews'][a['bufferView']];o=b0+bv.get('byteOffset',0)+a.get('byteOffset',0)
  return np.frombuffer(d,dtype=DT[a['componentType']],count=a['count']*NC[a['type']],offset=o).reshape(-1,NC[a['type']])
 return d,j,arr
src=sys.argv[1];dst=sys.argv[2]
ds,js,ars=load(src);dd,jd,ard=load(dst)
for ns,nd in zip(js['nodes'],jd['nodes']):
 if ns.get('name') not in ('body.010','body.011','dress.001','panties.001'):continue
 for ps,pd in zip(js['meshes'][ns['mesh']]['primitives'],jd['meshes'][nd['mesh']]['primitives']):
  mat=jd['materials'][pd['material']].get('name','') if 'material' in pd else ''
  if mat in ('patch.mesh.anatomica','canal.vaginal','canal.garganta'):continue
  for attr in ('POSITION','NORMAL'):
   if attr in ps['attributes'] and attr in pd['attributes']:
    ard(pd['attributes'][attr])[:]=ars(ps['attributes'][attr])
    print(ns['name'],mat,attr)
open(dst,'wb').write(dd)
