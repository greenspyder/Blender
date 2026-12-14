"""Proto U sobre T: cage_U20 = cage_T20 com patch bico/areola
SUBDIVIDIDO (split conforme de arestas, 3 niveis graduados por
distancia ao bico no posed T: raios 68/52/38mm; atributos e os 48
morphs interpolados no ponto medio, joints/weights fundidos top4)
+ protoU_nipdense/valleyfill autorados no posed denso e convertidos
p/ rest. Sem udose/vdose a forma e a do T (interpolacao linear)."""
from glblib import *
from harness import maxlocal
from base_u import sim, pT, dO
from deltas_u import make_deltas_u, NIP
import numpy as np

c2 = Cage('base_cage_T20.glb')
for ni,name,pi,prim,m in c2.meshes():
    if name=='body.011': break
names = m['extras']['targetNames']
A = prim['attributes']
pos = acc_data(c2.js,c2.bin,A['POSITION']).astype(np.float64)
nrm = acc_data(c2.js,c2.bin,A['NORMAL']).astype(np.float64)
uv  = acc_data(c2.js,c2.bin,A['TEXCOORD_0']).astype(np.float64)
jnt = acc_data(c2.js,c2.bin,A['JOINTS_0']).astype(np.int64)
wgt = acc_data(c2.js,c2.bin,A['WEIGHTS_0']).astype(np.float64)
col = acc_data(c2.js,c2.bin,A['COLOR_0']).astype(np.float64)
idx = acc_data(c2.js,c2.bin,prim['indices']).reshape(-1,3).astype(np.int64)
morph_p = [acc_data(c2.js,c2.bin,t['POSITION']).astype(np.float64) for t in prim['targets']]
morph_n = [acc_data(c2.js,c2.bin,t['NORMAL']).astype(np.float64) if 'NORMAL' in t else None
           for t in prim['targets']]
posed = pT.copy()
print('inicio verts',len(pos),'tris',len(idx),'morphs',len(morph_p),flush=True)

def merge_jw(j1,w1,j2,w2):
    d = {}
    for j,w in zip(j1,w1): d[j]=d.get(j,0)+0.5*w
    for j,w in zip(j2,w2): d[j]=d.get(j,0)+0.5*w
    items = sorted(d.items(),key=lambda kv:-kv[1])[:4]
    jj = np.zeros(4,np.int64); ww = np.zeros(4)
    for k,(j,w) in enumerate(items): jj[k]=j; ww[k]=w
    if ww.sum()>0: ww/=ww.sum()
    return jj,ww

for level,R in enumerate((0.068,0.052,0.038)):
    edges = {}
    for tri in idx:
        for a,b in ((tri[0],tri[1]),(tri[1],tri[2]),(tri[2],tri[0])):
            edges.setdefault((min(a,b),max(a,b)),None)
    new = {k:[] for k in ('pos','nrm','uv','jnt','wgt','col','posed')}
    new_mp = [[] for _ in morph_p]; new_mn = [[] for _ in morph_n]
    base = len(pos)
    for (a,b) in list(edges):
        mid = 0.5*(posed[a]+posed[b])
        d = min(np.linalg.norm(mid-NIP[1]),np.linalg.norm(mid-NIP[-1]))
        el = np.linalg.norm(posed[a]-posed[b])
        if d>=R or el<0.006: continue
        edges[(a,b)] = base+len(new['pos'])
        new['pos'].append(0.5*(pos[a]+pos[b])); new['posed'].append(mid)
        nn = 0.5*(nrm[a]+nrm[b]); new['nrm'].append(nn/max(np.linalg.norm(nn),1e-9))
        new['uv'].append(0.5*(uv[a]+uv[b])); new['col'].append(0.5*(col[a]+col[b]))
        jj,ww = merge_jw(jnt[a],wgt[a],jnt[b],wgt[b])
        new['jnt'].append(jj); new['wgt'].append(ww)
        for k in range(len(morph_p)): new_mp[k].append(0.5*(morph_p[k][a]+morph_p[k][b]))
        for k in range(len(morph_n)):
            if morph_n[k] is not None: new_mn[k].append(0.5*(morph_n[k][a]+morph_n[k][b]))
    def midx(a,b): return edges.get((min(a,b),max(a,b)))
    tris = []
    for v0,v1,v2 in idx:
        m01,m12,m20 = midx(v0,v1),midx(v1,v2),midx(v2,v0)
        bits = (m01 is not None)*1+(m12 is not None)*2+(m20 is not None)*4
        if bits==0: tris.append((v0,v1,v2))
        elif bits==1: tris += [(v0,m01,v2),(m01,v1,v2)]
        elif bits==2: tris += [(v1,m12,v0),(m12,v2,v0)]
        elif bits==4: tris += [(v2,m20,v1),(m20,v0,v1)]
        elif bits==3: tris += [(m01,v1,m12),(v0,m01,m12),(v0,m12,v2)]
        elif bits==6: tris += [(m12,v2,m20),(v0,v1,m12),(v0,m12,m20)]
        elif bits==5: tris += [(m20,v0,m01),(m01,v1,v2),(m01,v2,m20)]
        else: tris += [(v0,m01,m20),(m01,v1,m12),(m20,m12,v2),(m01,m12,m20)]
    if new['pos']:
        pos=np.vstack([pos,new['pos']]); nrm=np.vstack([nrm,new['nrm']])
        uv=np.vstack([uv,new['uv']]); col=np.vstack([col,new['col']])
        jnt=np.vstack([jnt,new['jnt']]); wgt=np.vstack([wgt,new['wgt']])
        posed=np.vstack([posed,new['posed']])
        morph_p=[np.vstack([morph_p[k],new_mp[k]]) for k in range(len(morph_p))]
        morph_n=[np.vstack([morph_n[k],new_mn[k]]) if morph_n[k] is not None else None
                 for k in range(len(morph_n))]
    idx = np.array(tris,np.int64)
    print(f'nivel{level} R{R*1000:.0f}mm +{len(new["pos"])} verts -> {len(pos)} verts {len(idx)} tris',flush=True)

# densidade resultante no patch
edges = np.unique(np.sort(np.vstack([idx[:,[0,1]],idx[:,[1,2]],idx[:,[2,0]]]),axis=1),axis=0)
el = np.linalg.norm(posed[edges[:,0]]-posed[edges[:,1]],axis=1)
for side in (1,-1):
    d = np.linalg.norm(posed-NIP[side],axis=1)
    for r in (0.01,0.02,0.03,0.045):
        print(f's{side} verts<{int(r*1000)}mm bico: {int((d<r).sum())}',end='  ')
    print()
    mid = 0.5*(posed[edges[:,0]]+posed[edges[:,1]])
    dm = np.linalg.norm(mid-NIP[side],axis=1)
    for r in (0.02,0.035,0.05):
        e = el[dm<r]; print(f's{side} arestas mid<{int(r*1000)}mm n{len(e)} med{np.median(e)*1000:.1f}mm max{e.max()*1000:.1f}mm')

print('dense ud0 vd0 baseline',maxlocal(pos,posed,idx.reshape(-1)),flush=True)
deltas = make_deltas_u(posed, pos, idx.reshape(-1))
for name,dl in deltas.items():
    n = np.linalg.norm(dl,axis=1)
    print(name,'disp max mm',round(float(n.max()*1000),1),'verts>1mm',int((n>0.001).sum()),
          '>2mm',int((n>0.002).sum()),maxlocal(pos,posed+dl,idx.reshape(-1)),flush=True)
print('combo U ud1 vd1 sobre T',maxlocal(pos,posed+sum(deltas.values()),idx.reshape(-1)),flush=True)
np.savez('deltas_u.npz',**deltas,posed_dense=posed,rest_dense=pos,idx_dense=idx)

# grava atributos subdivididos (accessors novos; antigos ficam orfaos no bin)
A['POSITION'] = append_accessor(c2.js,c2.bin,pos.astype(np.float32),'VEC3')
A['NORMAL'] = append_accessor(c2.js,c2.bin,nrm.astype(np.float32),'VEC3')
A['TEXCOORD_0'] = append_accessor(c2.js,c2.bin,uv.astype(np.float32),'VEC2')
A['JOINTS_0'] = append_accessor(c2.js,c2.bin,jnt.astype(np.uint16),'VEC4')
A['WEIGHTS_0'] = append_accessor(c2.js,c2.bin,wgt.astype(np.float32),'VEC4')
A['COLOR_0'] = append_accessor(c2.js,c2.bin,col.astype(np.float32),'VEC4')
prim['indices'] = append_accessor(c2.js,c2.bin,idx.reshape(-1).astype(np.uint32),'SCALAR')
for k,t in enumerate(prim['targets']):
    t['POSITION'] = append_accessor(c2.js,c2.bin,morph_p[k].astype(np.float32),'VEC3')
    if morph_n[k] is not None:
        t['NORMAL'] = append_accessor(c2.js,c2.bin,morph_n[k].astype(np.float32),'VEC3')

# morphs U: posed -> rest com joints/weights densos
sm = sim.c.skin_mats(dO)
M = sm[jnt]
Amat = np.einsum('nk,nkij->nij',wgt,M[:,:,:3,:3])
def vertex_normals(P):
    tri = idx; n = np.zeros_like(P)
    fn = np.cross(P[tri[:,1]]-P[tri[:,0]], P[tri[:,2]]-P[tri[:,0]])
    for k in range(3): np.add.at(n, tri[:,k], fn)
    return n/np.maximum(np.linalg.norm(n,axis=1,keepdims=True),1e-12)
n0 = vertex_normals(posed)
for mname,dl in deltas.items():
    if mname in names: print('ja existe',mname); continue
    dr = np.linalg.solve(Amat,dl[:,:,None])[:,:,0]
    # delta de NORMAL autorado (morph com normal zero nao sombreia o
    # sulco/ombro): dn posed -> rest via adjunta de A (aprox.)
    dn = vertex_normals(posed+dl)-n0
    dn_rest = np.linalg.solve(np.transpose(Amat,(0,2,1)),dn[:,:,None])[:,:,0]
    print(mname,'dn posed max',round(float(np.linalg.norm(dn,axis=1).max()),3),
          'dn_rest max',round(float(np.linalg.norm(dn_rest,axis=1).max()),3))
    ai = append_accessor(c2.js,c2.bin,dr.astype(np.float32),'VEC3')
    ni_ = append_accessor(c2.js,c2.bin,dn_rest.astype(np.float32),'VEC3')
    prim['targets'].append({'POSITION':ai,'NORMAL':ni_}); names.append(mname)
    print(mname,'rest max mm',round(float(np.linalg.norm(dr,axis=1).max()*1000),1))
print('targets',names[-4:],'verts',len(pos),'tris',len(idx))

# compacta: drop accessors/bufferViews orfaos (atributos/morphs antigos
# do T) p/ GLB nao inchar (47MB -> ~33MB; import Godot estourou RAM)
def compact(js, binbuf):
    refs=set()
    def walk(o):
        if isinstance(o,dict):
            for k,v in o.items():
                if k in ('indices','inverseBindMatrices','input','output') and isinstance(v,int): refs.add(v)
                elif k in ('attributes',) and isinstance(v,dict): refs.update(v.values())
                elif k=='targets' and isinstance(v,list):
                    for t in v: refs.update(t.values())
                elif k!='accessors': walk(v)
        elif isinstance(o,list):
            for v in o: walk(v)
    walk({k:v for k,v in js.items() if k!='accessors'})
    remap={old:i for i,old in enumerate(sorted(refs))}
    def walk2(o):
        if isinstance(o,dict):
            for k,v in o.items():
                if k in ('indices','inverseBindMatrices','input','output') and isinstance(v,int): o[k]=remap[v]
                elif k=='attributes' and isinstance(v,dict):
                    for kk in v: v[kk]=remap[v[kk]]
                elif k=='targets' and isinstance(v,list):
                    for t in v:
                        for kk in t: t[kk]=remap[t[kk]]
                elif k!='accessors': walk2(v)
        elif isinstance(o,list):
            for v in o: walk2(v)
    walk2({k:v for k,v in js.items() if k!='accessors'})
    js['accessors']=[js['accessors'][old] for old in sorted(refs)]
    bvrefs=sorted({a['bufferView'] for a in js['accessors'] if 'bufferView' in a}
                  | {im['bufferView'] for im in js.get('images',[]) if 'bufferView' in im})
    bvremap={old:i for i,old in enumerate(bvrefs)}
    newbin=bytearray(); newbvs=[]
    for old in bvrefs:
        bv=dict(js['bufferViews'][old])
        while len(newbin)%4: newbin.append(0)
        off=bv.get('byteOffset',0); ln=bv['byteLength']
        bv['byteOffset']=len(newbin); newbin.extend(binbuf[off:off+ln]); newbvs.append(bv)
    for a in js['accessors']:
        if 'bufferView' in a: a['bufferView']=bvremap[a['bufferView']]
    for im in js.get('images',[]):
        if 'bufferView' in im: im['bufferView']=bvremap[im['bufferView']]
    js['bufferViews']=newbvs
    print('compact accessors',len(refs),'bufferViews',len(newbvs),'bin MB',round(len(newbin)/1e6,1))
    return newbin
c2.bin = compact(c2.js, c2.bin)
save_glb('proj/cage_U20.glb',c2.js,c2.bin)
print('saved proj/cage_U20.glb (cap r20, split UV preservado)')
