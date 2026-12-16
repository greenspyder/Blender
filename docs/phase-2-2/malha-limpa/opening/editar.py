#!/usr/bin/env python3
"""Morph target 'opening' (Lucas 2026-12-16, frente OPENING).

Acao: ela abre a propria bunda com as maos (refs b1dbcb3e/81209057).
Morph em espaco de repouso sobre body.011 (todas as prims, mesmo target):
- casca (prim0/1): bandas afastam LATERALMENTE (tanh(x) suave: sulco
  alarga, sem crater/afundamento localizado), leve puxao para tras;
- patch (prim3): labios afastam, interior/fenda alarga e aprofunda
  (cavidade), cristas protrudem; anus abre leve com centro recuado,
  acima da vagina, cada um na posicao anatomica do fechado (74ee32f).
Fechado (0.0) = GLB atual intacto; aberto (1.0) = interior detalhado.
Normais: delta aproximado pela inclinacao do campo (lateral)."""
import sys, json, struct, math
import numpy as np

def ss(a,b,x):
    t=np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)
def gauss(d,s): return np.exp(-0.5*(d/s)**2)

def delta_casca(p,n):
    x,y,z=p[:,0],p[:,1],p[:,2]
    # banda posterior: y da dobra ao topo, metade de tras (z<0.02)
    env_y=ss(0.74,0.84,y)*(1-ss(0.99,1.09,y))
    env_z=1-ss(-0.01,0.05,z)          # so posterior
    fall=1-ss(0.13,0.21,np.abs(x))    # lateral externa quase parada
    amp=0.050*env_y*env_z*(0.35+0.65*fall)
    dx=amp*np.tanh(x/0.022)
    dz=(-0.014*env_y*env_z*gauss(x,0.085)   # puxao p/ tras na banda
        +0.006*gauss(x,0.028)*ss(0.80,0.86,y)*(1-ss(0.94,1.00,y))*env_z)  # canal: fundo do sulco recua
    dy=0.004*env_y*env_z*gauss(np.abs(x)-0.07,0.05)
    d=np.stack([dx,dy,dz],1)
    dn=np.zeros_like(d); dn[:,0]=np.sign(x)*0.85*env_y*env_z*gauss(x,0.045)
    return d,dn

def delta_patch(p,n):
    x,y,z=p[:,0],p[:,1],p[:,2]; ax=np.abs(x)
    # vagina centro y=0.872 (fechado 74ee32f), anus y=0.925 acima
    tv=(y-0.872)/0.030; env_v=np.clip(1-tv*tv,0,None)**0.6
    # labios/interior afastam: fenda vira abertura ~22mm, labios ~34mm
    dx_v=0.013*np.tanh(x/0.007)*env_v
    # cavidade: interior aprofunda (+z p/ dentro), crista protrude (-z)
    dz_v=(-0.003*gauss(x,0.005)-0.008*gauss(ax-0.0095,0.0035)-0.0018*gauss(ax-0.0028,0.0012)-0.0012*gauss(ax-0.0055,0.0012))*env_v
    dy_v=0.002*np.sign(y-0.872)*env_v*gauss(x,0.006)
    # anus: abre leve, centro recua
    ta=(y-0.925)/0.010; env_a=np.clip(1-ta*ta,0,None)**0.7
    r=np.sqrt(x**2+(y-0.925)**2)
    dx_a=0.002*np.tanh(x/0.0022)*env_a
    dz_a=(-0.001*gauss(r,0.0025)-0.003*gauss(r-0.0055,0.002))*env_a
    # monte/perineo acompanham a casca (sem rasgar a cola)
    dc,_=delta_casca(p,n)
    w=ss(0.020,0.040,ax)  # longe do centro: segue a banda
    d=np.stack([dx_v+dx_a,dy_v,dz_v+dz_a],1)*(1-w[:,None])+dc*w[:,None]
    dn=np.zeros_like(d)
    dn[:,0]=np.sign(x)*(0.55*env_v*gauss(ax-0.006,0.005)+0.3*env_a)
    dn[:,2]=-0.45*env_v*gauss(x,0.005)
    return d,dn

def main():
    inp,out=sys.argv[1],sys.argv[2]
    d=open(inp,'rb').read(); ln=struct.unpack('<I',d[12:16])[0]
    g=json.loads(d[20:20+ln]); off=20+ln
    bln=struct.unpack('<I',d[off:off+4])[0]; binario=bytearray(d[off+8:off+8+bln])
    def acc_arr(i):
        a=g['accessors'][i]; bv=g['bufferViews'][a['bufferView']]
        dt={5126:'<f4',5123:'<u2',5125:'<u4'}[a['componentType']]
        nc={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4}[a['type']]
        return np.frombuffer(bytes(binario),dtype=dt,count=a['count']*nc,
            offset=bv.get('byteOffset',0)+a.get('byteOffset',0)).reshape(a['count'],nc).copy()
    def append(dados,alvo=None):
        while len(binario)%4: binario.append(0)
        o=len(binario); binario.extend(dados)
        bv={'buffer':0,'byteOffset':o,'byteLength':len(dados)}
        if alvo: bv['target']=alvo
        g['bufferViews'].append(bv); return len(g['bufferViews'])-1
    def accessor(arr,alvo=34962):
        arr=np.ascontiguousarray(arr,dtype='<f4')
        bv=append(arr.tobytes(),alvo)
        g['accessors'].append({'bufferView':bv,'componentType':5126,
            'count':len(arr),'type':'VEC3',
            'min':[float(v) for v in arr.min(0)],'max':[float(v) for v in arr.max(0)]})
        return len(g['accessors'])-1
    for ni,node in enumerate(g['nodes']):
        if node.get('name')!='body.011': continue
        mesh=g['meshes'][node['mesh']]
        mesh.setdefault('extras',{})['targetNames']=['opening']
        mesh['weights']=[0.0]
        for pi,prim in enumerate(mesh['primitives']):
            pos=acc_arr(prim['attributes']['POSITION']).astype(np.float64)
            nrm=acc_arr(prim['attributes']['NORMAL']).astype(np.float64)
            if pi==3:
                dp,dn=delta_patch(pos,nrm)
                cor=acc_arr(prim['attributes']['COLOR_0']).astype(np.float64)
                x,y=pos[:,0],pos[:,1]
                tv=(y-0.872)/0.030; env_v=np.clip(1-tv*tv,0,None)**0.6
                xo=x+0.013*np.tanh(x/0.007)*env_v  # onde o vertice cai aberto
                def lin(c): return np.where(c<=0.04045,c/12.92,((c+0.055)/1.055)**2.4)
                for alvo,peso in [([0.940,0.700,0.660],0.88*gauss(xo,0.0075)*env_v),
                                  ([0.680,0.380,0.400],0.92*gauss(xo,0.0022)*env_v),
                                  ([0.935,0.680,0.630],0.55*gauss(np.abs(xo)-0.0095,0.0032)*env_v)]:
                    wgt=np.clip(peso,0,1)[:,None]
                    cor[:,:3]=cor[:,:3]*(1-wgt)+lin(np.array(alvo))[None,:]*wgt
                cor[:,3]=np.maximum(cor[:,3],np.clip(1.2*gauss(xo,0.010)*env_v,0,1))
                # COLOR_0 e VEC4: accessor proprio
                arr=np.ascontiguousarray(cor,dtype='<f4'); bv=append(arr.tobytes(),34962)
                g['accessors'].append({'bufferView':bv,'componentType':5126,'count':len(arr),'type':'VEC4'})
                prim['attributes']['COLOR_0']=len(g['accessors'])-1
            elif pi in (0,1):
                dp,dn=delta_casca(pos,nrm)
                if 'COLOR_0' in prim['attributes']:
                    cor=acc_arr(prim['attributes']['COLOR_0']).astype(np.float64)
                    x,y,z=pos[:,0],pos[:,1],pos[:,2]
                    sombra=gauss(x,0.020)*ss(0.79,0.85,y)*(1-ss(0.96,1.02,y))*(1-ss(-0.01,0.04,z))
                    cor[:,:3]*=(1-0.20*sombra)[:,None]
                    cor[:,0]*=(1+0.03*sombra); cor[:,2]*=(1-0.05*sombra)
                    arr=np.ascontiguousarray(cor,dtype='<f4'); bv=append(arr.tobytes(),34962)
                    g['accessors'].append({'bufferView':bv,'componentType':5126,'count':len(arr),'type':'VEC4'})
                    prim['attributes']['COLOR_0']=len(g['accessors'])-1
            else: dp=np.zeros_like(pos); dn=np.zeros_like(pos)
            prim['targets']=[{'POSITION':accessor(dp),'NORMAL':accessor(dn)}]
            print('prim',pi,'verts',len(pos),'|d|max mm',round(float(np.linalg.norm(dp,axis=1).max()*1000),1),
                  'movidos>1mm',int((np.linalg.norm(dp,axis=1)>0.001).sum()))
    g['buffers'][0]['byteLength']=len(binario)
    js=json.dumps(g).encode()
    while len(js)%4: js+=b' '
    while len(binario)%4: binario.append(0)
    total=12+8+len(js)+8+len(binario)
    with open(out,'wb') as f:
        f.write(struct.pack('<III',0x46546C67,2,total))
        f.write(struct.pack('<II',len(js),0x4E4F534A)); f.write(js)
        f.write(struct.pack('<II',len(binario),0x004E4942)); f.write(binario)
    print('ok',out,total)
if __name__=='__main__': main()
