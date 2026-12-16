#!/usr/bin/env python3
"""Remodela geometria/morph opening (Lucas insatisfeito vagina/anus/bunda).

Diagnostico medido no GLB c1e99a6: morph opening deslocava a casca
~100 mm/lado (62 mm no teto 0,62) — bandas explodiam, face inferior
virava plano reto, patch espalhava em rosca/coracao e maos flutuavam
longe das bandas. Canal COLOR_0 ~1,11/0,96 lia dente branco no centro.

Reescreve o delta do morph (prims 0/1 casca, 3 patch, 5 canal) com
campo anatomico: parede interna parte max ~30 mm, silhueta ~10 mm,
face inferior arredonda p/ baixo/tras por banda (domo), labios do
patch partem ~7 mm com fenda aprofundando, anus parte ~3 mm.
Base do patch: saia do mound estreita (±48 -> ±36 mm) sem tocar o
rosa; cor do canal escurece. Amount 1,0 = abertura desenhada.
Uso: editar_morph_opening_v3.py <entrada.glb> <saida.glb>
"""
import json, struct, sys
import numpy as np

def ss(a,b,x):
    t=np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)
def gauss(d,s): return np.exp(-0.5*(d/s)**2)

src,dst=sys.argv[1],sys.argv[2]
d=bytearray(open(src,'rb').read()); ln=struct.unpack('<I',d[12:16])[0]
g=json.loads(d[20:20+ln]); off=20+ln; bln=struct.unpack('<I',d[off:off+4])[0]; buf=off+8
mesh=g['meshes'][3]
if mesh.get('extras',{}).get('openingV3'):
    print('ja aplicado'); sys.exit(0)
def view(ai):
    a=g['accessors'][ai]; bv=g['bufferViews'][a['bufferView']]
    dt={5126:'<f4',5123:'<u2',5125:'<u4'}[a['componentType']]
    nc={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4}[a['type']]
    o=buf+bv.get('byteOffset',0)+a.get('byteOffset',0)
    return np.frombuffer(d,dtype=dt,count=a['count']*nc,offset=o).reshape(-1,nc)

def body_field(pos):
    x,y,z=pos[:,0],pos[:,1],pos[:,2]; ax=np.abs(x); sx=np.sign(x)
    # envelope posterior/inferior da pelve
    env=ss(0.76,0.84,y)*(1-ss(1.00,1.09,y))*ss(0.30,0.20,ax)
    post=ss(0.02,-0.06,z)          # 1 na face traseira
    infer=ss(-0.02,-0.10,z)*0+ (1-ss(-0.11,-0.04,z))  # 1 na face inferior
    # parede interna parte mais, silhueta pouco, centro fica
    wall=gauss(ax-0.065,0.045)
    dx=sx*env*(0.030*wall*post + 0.020*gauss(ax-0.10,0.06)*infer + 0.008*ss(0.13,0.22,ax)*post)
    dx*=ss(0.004,0.025,ax)
    # domo inferior por banda: desce e protrude p/ tras ao abrir
    dome=gauss(ax-0.105,0.062)*gauss(y-0.865,0.075)*infer*env
    dy=-0.016*dome - 0.006*gauss(ax-0.11,0.07)*gauss(y-0.94,0.08)*post*env
    dz=-0.030*dome - 0.010*gauss(ax-0.105,0.065)*gauss(y-0.95,0.085)*post*env
    # sulco: fundo fica, paredes abrem (dz+ leve so no centro alto)
    dz+=0.008*gauss(x,0.020)*ss(0.92,0.98,y)*(1-ss(1.04,1.10,y))
    return np.stack([dx,dy,dz],1)

for pi in (0,1):
    pr=mesh['primitives'][pi]
    pos=view(pr['attributes']['POSITION']).astype(float)
    dp=body_field(pos)
    view(pr['targets'][0]['POSITION'])[:]=dp.astype('<f4')
    print('prim',pi,'dxmax mm',round(np.abs(dp[:,0]).max()*1000,1),'dzmin',round(dp[:,2].min()*1000,1))

# patch: base saia estreita + morph labios/fenda/anus
pr=mesh['primitives'][3]
pos=view(pr['attributes']['POSITION']).astype(float)
col=view(pr['attributes']['COLOR_0']).astype(float)
x,y,z=pos[:,0],pos[:,1],pos[:,2]; ax=np.abs(x); sx=np.sign(x)
vis=ss(0.20,0.70,col[:,3]); pink=np.clip((col[:,0]-col[:,1])/0.28,0,1)*vis
pos_new=pos.copy()
pos_new[:,0]*=1.0-(1-vis)*0.26*ss(0.015,0.048,ax)   # saia ±48->±36
# mound protrude leve no centro inferior (face inferior nao plana)
pos_new[:,2]-=0.006*gauss(ax,0.020)*gauss(y-0.875,0.045)*(1-vis*0.5)
view(pr['attributes']['POSITION'])[:]=pos_new.astype('<f4')
anus=ss(0.905,0.925,y); vag=(1-anus)*ss(0.83,0.85,y)
env=ss(0.80,0.85,y)*(1-ss(0.96,1.00,y))
# saia acompanha parede interna; rosa parte pouco; centro abre fenda
dx=sx*env*((1-vis)*0.020*gauss(ax-0.035,0.022) + pink*vag*0.0075*gauss(ax-0.007,0.006)
           + pink*anus*0.0032*gauss(ax-0.004,0.004))
dx*=ss(0.0015,0.006,ax)
tv=(y-0.872)/0.032; env_v=np.clip(1-tv*tv,0,None)**0.6
ta=(y-0.925)/0.011; env_a=np.clip(1-ta*ta,0,None)**0.7
dz=(-0.007*gauss(ax-0.008,0.0035)*env_v*vag      # crista labio protrude
    +0.013*gauss(x,0.0032)*env_v*vag            # fenda aprofunda
    -0.004*gauss(ax-0.005,0.0025)*env_a         # anel anus
    +0.007*gauss(x,0.0022)*env_a)               # centro anus recua
dz*=vis
dy=-0.004*env_v*vag*gauss(ax-0.010,0.008)
dp=np.stack([dx,dy,dz],1)
view(pr['targets'][0]['POSITION'])[:]=dp.astype('<f4')
print('patch dxmax mm',round(np.abs(dp[:,0]).max()*1000,1))
# cor: interior mais escuro/profundo, sem dente palido
new=col.copy()
deep=np.array([0.38,0.16,0.18]); inner=np.array([0.78,0.44,0.42])
slit=gauss(x,0.0026)*env_v*vag+gauss(x,0.0018)*env_a
w=(vis*np.clip(pink*1.2,0,1))[:,None]
new[:,:3]=new[:,:3]*(1-0.35*w)+inner[None,:]*(0.35*w)
new[:,:3]=new[:,:3]*(1-0.9*slit[:,None]*vis[:,None])+deep[None,:]*(0.9*slit[:,None]*vis[:,None])
view(pr['attributes']['COLOR_0'])[:]=new.astype('<f4')

# canal: parte pouco com labios, cor escura (sem branco)
pr5=mesh['primitives'][5]
p5=view(pr5['attributes']['POSITION']).astype(float)
c5=view(pr5['attributes']['COLOR_0']).astype(float)
dp5=np.zeros_like(p5); dp5[:,0]=np.sign(p5[:,0])*0.004*ss(0.95,0.99,p5[:,1])*(1-ss(1.02,1.08,p5[:,1]))
view(pr5['targets'][0]['POSITION'])[:]=dp5.astype('<f4')
c5[:,:3]=np.array([0.52,0.27,0.29])
view(pr5['attributes']['COLOR_0'])[:]=c5.astype('<f4')

mesh.setdefault('extras',{})['openingV3']='pelve-geometria'
binario=bytes(d[buf:buf+bln]); js=json.dumps(g).encode()
while len(js)%4: js+=b' '
total=12+8+len(js)+8+len(binario)
with open(dst,'wb') as fh:
    fh.write(struct.pack('<III',0x46546C67,2,total))
    fh.write(struct.pack('<II',len(js),0x4E4F534A)); fh.write(js)
    fh.write(struct.pack('<II',len(binario),0x004E4942)); fh.write(binario)
print('ok',dst,total)
