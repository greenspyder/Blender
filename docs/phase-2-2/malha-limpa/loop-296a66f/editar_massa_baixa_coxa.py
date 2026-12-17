#!/usr/bin/env python3
"""Massa baixa menos derretida, coxa cheia, vao entre coxas fecha alto.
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
 post=np.clip((-z)/0.05,0,1)
 # massa baixa: levanta, estreita e vem pra frente (underside redondo)
 env=smooth(0.03,0.08,ax)*(1-smooth(0.24,0.30,ax))*smooth(0.68,0.76,y)*(1-smooth(0.92,1.00,y))*post
 low=gauss(y,0.80,0.07)*gauss(ax,0.13,0.10)*env*K
 p[:,0]=x*(1-0.10*low)
 p[:,2]=z*(1-0.18*low)
 p[:,1]=y+0.040*low
 x,y,z=p[:,0],p[:,1],p[:,2];ax=np.abs(x)
 # coxa cheia atras, transicao suave sob a banda (nao talo fino)
 envt=smooth(0.46,0.58,y)*(1-smooth(0.72,0.84,y))*smooth(0.04,0.09,ax)*(1-smooth(0.20,0.26,ax))*post*K
 p[:,0]=x*(1+0.07*envt)
 p[:,2]=z-0.018*envt*gauss(y,0.66,0.10)
 x,y,z=p[:,0],p[:,1],p[:,2];ax=np.abs(x)
 # borda interna da coxa fecha o vao mais alto (fio preto encurta)
 envi=smooth(0.52,0.62,y)*(1-smooth(0.76,0.84,y))*(1-smooth(0.05,0.10,ax))*post*K
 p[:,0]=x*(1-0.35*envi)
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
open(src,'wb').write(d);print('verts>1mm',tot,'max mm',round(mx*1000,1))
