#!/usr/bin/env python3
"""Laterais das bandas redondas, sem ponta (Lucas 2026-12-17).
Redistribui o canto lateral posterior: puxa a ponta (ax alto,
y~0,93) para dentro e enche um pouco acima/abaixo, virando arco.
Casca+roupa, fora patch/canal/centro. Uso: <glb> <forca>"""
import json,struct,sys
import numpy as np
src=sys.argv[1];K=float(sys.argv[2]) if len(sys.argv)>2 else 1.0
d=bytearray(open(src,'rb').read());ln=struct.unpack('<I',d[12:16])[0]
g=json.loads(d[20:20+ln]);bs=20+ln+8
def acc(i):
 a=g['accessors'][i];bv=g['bufferViews'][a['bufferView']]
 dt={5126:np.float32,5123:np.uint16,5125:np.uint32,5121:np.uint8}[a['componentType']]
 n={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4}[a['type']]
 o=bs+bv.get('byteOffset',0)+a.get('byteOffset',0)
 return np.frombuffer(bytes(d),dtype=dt,count=a['count']*n,offset=o).reshape(-1,n).astype(np.float64),o,dt
def write(i,arr):
 _,o,dt=acc(i);raw=arr.astype(dt).tobytes();d[o:o+len(raw)]=raw
def gauss(v,c,s): return np.exp(-0.5*((v-c)/s)**2)
def smooth(a,b,x):
 t=np.clip((x-a)/(b-a),0,1);return t*t*(3-2*t)
def deform(pos):
 p=pos.copy();x,y,z=p[:,0],p[:,1],p[:,2];ax=np.abs(x)
 post=np.clip((-z)/0.04,0,1)
 lat=smooth(0.13,0.21,ax)*(1-smooth(0.26,0.32,ax))*post
 # ponta lateral: puxa p/ dentro no miolo da altura da banda
 tip=gauss(y,0.84,0.09)*lat*K
 p[:,0]=x*(1-0.13*tip)
 # arco: enche acima e abaixo da ponta (silhueta vira curva)
 arc=(gauss(y,0.97,0.05)+gauss(y,0.72,0.05))*lat*K
 p[:,0]=p[:,0]*(1+0.045*arc)
 # canto inferior sobe um pouco (menos asa/ponta baixa)
 low=gauss(y,0.78,0.06)*lat*K
 p[:,1]=y+0.018*low
 return p
targets=[(3,0),(3,1),(2,0),(2,1),(2,2),(2,3),(4,0),(4,1),(4,2),(4,3),(10,0)]
tot=0;mx=0
for mi,pi in targets:
 pr=g['meshes'][mi]['primitives'][pi]
 if 'POSITION' not in pr['attributes']: continue
 pos,_,_=acc(pr['attributes']['POSITION'])
 new=deform(pos);disp=np.linalg.norm(new-pos,axis=1)
 tot+=int((disp>0.001).sum());mx=max(mx,float(disp.max()))
 write(pr['attributes']['POSITION'],new)
 if pr.get('targets'):
  tgt,_,_=acc(pr['targets'][0]['POSITION']);op=pos+tgt;newop=deform(op)
  write(pr['targets'][0]['POSITION'],newop-new)
# patch (mesh3 prim3) mais estreito: fecha o vao central que a
# escala menor da coxa abria entre os lobos
pr=g['meshes'][3]['primitives'][3]
pos,_,_=acc(pr['attributes']['POSITION']);new=pos.copy();new[:,0]*=0.80
write(pr['attributes']['POSITION'],new)
if pr.get('targets'):
 tgt,_,_=acc(pr['targets'][0]['POSITION']);op=pos+tgt;newop=op.copy();newop[:,0]*=0.80
 write(pr['targets'][0]['POSITION'],newop-new)
open(src,'wb').write(d);print('verts>1mm',tot,'max mm',round(mx*1000,1))
