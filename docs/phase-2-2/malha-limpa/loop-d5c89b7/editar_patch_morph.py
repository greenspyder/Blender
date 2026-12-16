#!/usr/bin/env python3
"""Loop d5c89b7: morph opening do patch sem coracao/gravata.

One-shot sobre o hibana.glb de d5c89b7 (marca extras.patchMorphLoop
impede reaplicar). Fechado intacto; so o delta do target opening das
prims patch (3) e canal (5) muda:
- patch aberto verticaliza: largura rosa 68 -> ~32 mm no centro,
  afunilando topo/base (folha vertical da ref 81209057), altura
  rosa x1,10, sulco central recuado e cristas internas protrusas;
- borda transparente segue a casca (cola com as bandas preservada);
- entrada do canal estreita no morph p/ nao ler disco largo atras
  da folha estreita.
Uso: editar_patch_morph.py <entrada.glb> <saida.glb>
"""
import json, struct, sys
import numpy as np

def ss(a,b,x):
    t=np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)
def gauss(d,s): return np.exp(-0.5*(d/s)**2)

src,dst=sys.argv[1],sys.argv[2]
d=bytearray(open(src,'rb').read()); ln=struct.unpack('<I',d[12:16])[0]
g=json.loads(d[20:20+ln]); off=20+ln; bln=struct.unpack('<I',d[off:off+4])[0]
buf=off+8
mesh=g['meshes'][3]
if mesh.get('extras',{}).get('patchMorphLoop'):
    print('ja aplicado'); sys.exit(0)
def view(ai):
    a=g['accessors'][ai]; bv=g['bufferViews'][a['bufferView']]
    dt={5126:'<f4',5123:'<u2',5125:'<u4'}[a['componentType']]
    nc={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4}[a['type']]
    o=buf+bv.get('byteOffset',0)+a.get('byteOffset',0)
    return np.frombuffer(d,dtype=dt,count=a['count']*nc,offset=o).reshape(-1,nc)

# --- patch prim3 ---
prim=mesh['primitives'][3]
pos=view(prim['attributes']['POSITION']).astype(float)
col=view(prim['attributes']['COLOR_0']).astype(float)
dp=view(prim['targets'][0]['POSITION']).astype(float)
dn=view(prim['targets'][0]['NORMAL']).astype(float)
q=pos+dp
x,y=pos[:,0],pos[:,1]; ax=np.abs(x)
pink=np.clip((col[:,0]-col[:,1])/0.28,0,1)*ss(0.25,0.75,col[:,3])
w=ss(0.20,0.70,col[:,3])*(0.78+0.22*pink)
prof=np.interp(y,[0.83,0.84,0.855,0.87,0.885,0.90,0.915,0.93,0.95],
                 [0.40,0.42,0.48,0.58,0.56,0.46,0.55,0.62,0.70])
kx=prof*(1.0-0.18*pink)
qx=np.sign(q[:,0])*np.abs(q[:,0])*kx
q[:,0]=q[:,0]*(1-w)+qx*w
# altura: folha rosa alonga; anus (y>0,91) quase nao
stretch=1.0+w*(0.03+0.07*pink)*(1-ss(0.905,0.925,y))
q[:,1]=0.872+(q[:,1]-0.872)*stretch
# relevo: sulco central recua (+z), cristas protrudem (-z, p/ camera)
tv=(y-0.872)/0.032; env_v=np.clip(1-tv*tv,0,None)**0.6
ta=(y-0.925)/0.011; env_a=np.clip(1-ta*ta,0,None)**0.7
relief=(0.010*gauss(x,0.0035)-0.007*gauss(ax-0.0065,0.0022)
        -0.004*gauss(ax-0.013,0.0035))*env_v \
       +(0.004*gauss(x,0.0025)-0.003*gauss(ax-0.0055,0.002))*env_a
q[:,2]+=relief*w
dp_new=q-pos
view(prim['targets'][0]['POSITION'])[:]=dp_new.astype('<f4')
dn[:,0]*=0.55
dn[:,2]+=(-0.25*env_v*gauss(ax-0.006,0.004)+0.20*env_v*gauss(x,0.004))*w
view(prim['targets'][0]['NORMAL'])[:]=dn.astype('<f4')
vis=col[:,3]>0.35; rosa=vis&(col[:,0]>0.08)&(col[:,0]>col[:,1]*1.5)
for nome,m in [('visivel',vis),('rosa',rosa)]:
    print(nome,'aberto xy mm',np.round((q[m].max(0)-q[m].min(0))[:2]*1000,1))
for y0 in np.arange(0.85,0.941,0.01):
    m=rosa&(y>=y0)&(y<y0+0.01)
    if m.sum(): print(' rosa y %.2f largura aberta mm %.1f'%(y0,(q[m,0].max()-q[m,0].min())*1000))

# --- canal prim5: entrada do morph estreita ---
prim=mesh['primitives'][5]
pos=view(prim['attributes']['POSITION']).astype(float)
dp=view(prim['targets'][0]['POSITION']).astype(float)
q=pos+dp
f=0.52+0.48*ss(0.97,1.05,pos[:,1])
q[:,0]*=f
view(prim['targets'][0]['POSITION'])[:]=(q-pos).astype('<f4')
print('canal entrada largura aberta mm',round(float((q[pos[:,1]<0.99,0].max()-q[pos[:,1]<0.99,0].min())*1000),1))

mesh.setdefault('extras',{})['patchMorphLoop']='d5c89b7'
# regrava JSON (pode crescer: reconstrói o GLB)
binario=bytes(d[buf:buf+bln])
js=json.dumps(g).encode()
while len(js)%4: js+=b' '
total=12+8+len(js)+8+len(binario)
with open(dst,'wb') as fh:
    fh.write(struct.pack('<III',0x46546C67,2,total))
    fh.write(struct.pack('<II',len(js),0x4E4F534A)); fh.write(js)
    fh.write(struct.pack('<II',len(binario),0x004E4942)); fh.write(binario)
print('ok',dst,total)
