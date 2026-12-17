#!/usr/bin/env python3
"""Loop a1e0191: anus pequeno/coracao escuro no palco.
Escala modesta x1,25/y1,18 adicional base+morph e centro menos escuro
(anel rosa legivel, sem blob). Uso: editar_anus_legivel.py <glb>
"""
import json,struct,sys
import numpy as np
src=sys.argv[1];d=bytearray(open(src,'rb').read());ln=struct.unpack('<I',d[12:16])[0];g=json.loads(d[20:20+ln]);bs=20+ln+8
def acc(i):
 a=g['accessors'][i];bv=g['bufferViews'][a['bufferView']];dt={5126:np.float32,5123:np.uint16,5125:np.uint32,5121:np.uint8}[a['componentType']];n={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4}[a['type']];o=bs+bv.get('byteOffset',0)+a.get('byteOffset',0);return np.frombuffer(bytes(d),dtype=dt,count=a['count']*n,offset=o).reshape(-1,n).astype(np.float64),o,dt
def write(i,arr):
 _,o,dt=acc(i);raw=arr.astype(dt).tobytes();d[o:o+len(raw)]=raw
pr=g['meshes'][3]['primitives'][3];pos,_,_=acc(pr['attributes']['POSITION']);tgt,_,_=acc(pr['targets'][0]['POSITION']);col,_,_=acc(pr['attributes']['COLOR_0'])
y=pos[:,1];anus=(y>0.912)&(y<0.948)&(col[:,3]>0.15);op=pos+tgt
for arr in (pos,op):
 arr[anus,0]*=1.25;arr[anus,1]=0.930+(arr[anus,1]-0.930)*1.18
cen=anus&(np.abs(pos[:,0])<0.006)&(np.abs(pos[:,1]-0.930)<0.010)
col[cen,:3]=col[cen,:3]*0.55+np.array([0.62,0.30,0.30])*0.45
write(pr['attributes']['POSITION'],pos);write(pr['targets'][0]['POSITION'],op-pos);write(pr['attributes']['COLOR_0'],col)
open(src,'wb').write(d);print('anus aberto mm',round((op[anus,0].max()-op[anus,0].min())*1000,1),round((op[anus,1].max()-op[anus,1].min())*1000,1))
