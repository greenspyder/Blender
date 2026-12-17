#!/usr/bin/env python3
"""Reduz massa derretida e arredonda bandas: casca+roupa, fora patch/canal.
Uso: editar_massa_redonda.py <glb> <forca>"""
import json,struct,sys
import numpy as np
src=sys.argv[1];K=float(sys.argv[2]) if len(sys.argv)>2 else 1.0
d=bytearray(open(src,'rb').read());ln=struct.unpack('<I',d[12:16])[0];g=json.loads(d[20:20+ln]);bs=20+ln+8
def acc(i):
 a=g['accessors'][i];bv=g['bufferViews'][a['bufferView']];dt={5126:np.float32,5123:np.uint16,5125:np.uint32,5121:np.uint8}[a['componentType']];n={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4}[a['type']];o=bs+bv.get('byteOffset',0)+a.get('byteOffset',0);return np.frombuffer(bytes(d),dtype=dt,count=a['count']*n,offset=o).reshape(-1,n).astype(np.float64),o,dt
def write(i,arr):
 _,o,dt=acc(i);raw=arr.astype(dt).tobytes();d[o:o+len(raw)]=raw
def gauss(v,c,s): return np.exp(-0.5*((v-c)/s)**2)
def smooth(a,b,x):
 t=np.clip((x-a)/(b-a),0,1);return t*t*(3-2*t)
def deform(pos):
 p=pos.copy();x,y,z=p[:,0],p[:,1],p[:,2];ax=np.abs(x)
 # envelope posterior, fora do centro baixo (patch/canal intocados)
 env=smooth(0.025,0.07,ax)*(1-smooth(0.24,0.30,ax))*smooth(0.72,0.80,y)*(1-smooth(1.10,1.18,y))*smooth(0.0,-0.06,z) if False else smooth(0.025,0.07,ax)*(1-smooth(0.24,0.30,ax))*smooth(0.72,0.80,y)*(1-smooth(1.10,1.18,y))*np.clip((-z)/0.06,0,1)
 # lateral: mais estreito embaixo (saia derretida) e no topo, coroa mantem
 kx=(0.05+0.10*gauss(y,0.82,0.09)+0.06*gauss(y,1.08,0.07))*K
 p[:,0]=x*(1-kx*env)
 # profundidade: prateleira topo e face inferior vem pra frente, coroa (y~0.95) mantem
 kz=(0.04+0.16*gauss(y,1.09,0.06)+0.14*gauss(y,0.80,0.08))*K
 p[:,2]=z*(1-kz*env)
 # levanta a massa baixa pendurada: underside redondo, nao derrete na coxa
 lift=0.028*gauss(y,0.82,0.07)*gauss(ax,0.13,0.09)*K
 p[:,1]=y+lift*env
 return p
targets=[(3,0),(3,1),(2,0),(2,1),(2,2),(2,3),(4,0),(4,1),(4,2),(4,3),(10,0)]
tot=0;mx=0
for mi,pi in targets:
 pr=g['meshes'][mi]['primitives'][pi]
 if 'POSITION' not in pr['attributes']: continue
 pos,_,_=acc(pr['attributes']['POSITION'])
 new=deform(pos);disp=np.linalg.norm(new-pos,axis=1);tot+=int((disp>0.001).sum());mx=max(mx,float(disp.max()))
 write(pr['attributes']['POSITION'],new)
 if pr.get('targets'):
  tgt,_,_=acc(pr['targets'][0]['POSITION']);op=pos+tgt;newop=deform(op)
  write(pr['targets'][0]['POSITION'],newop-new)
open(src,'wb').write(d);print('verts>1mm',tot,'max mm',round(mx*1000,1))
