import json,struct,math
import numpy as np
def load(p):
    d=open(p,'rb').read(); ln=struct.unpack('<I',d[12:16])[0]; g=json.loads(d[20:20+ln])
    off=20+ln; bln=struct.unpack('<I',d[off:off+4])[0]; buf=d[off+8:off+8+bln]
    return g,buf
def acc(g,buf,i):
    a=g['accessors'][i]; bv=g['bufferViews'][a['bufferView']]
    dt={5126:'f4',5123:'u2',5125:'u4',5121:'u1'}[a['componentType']]
    n={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4,'MAT4':16}[a['type']]
    return np.frombuffer(buf,dtype=dt,count=a['count']*n,offset=bv.get('byteOffset',0)+a.get('byteOffset',0)).reshape(-1,n)
def globals_(g):
    def mat(n):
        t=n.get('translation',[0,0,0]); q=n.get('rotation',[0,0,0,1]); s=n.get('scale',[1,1,1])
        x,y,z,w=q; R=np.array([[1-2*(y*y+z*z),2*(x*y-z*w),2*(x*z+y*w)],[2*(x*y+z*w),1-2*(x*x+z*z),2*(y*z-x*w)],[2*(x*z-y*w),2*(y*z+x*w),1-2*(x*x+y*y)]])
        M=np.eye(4); M[:3,:3]=R@np.diag(s); M[:3,3]=t; return M
    parents={}
    for i,n in enumerate(g['nodes']):
        for c in n.get('children',[]): parents[c]=i
    glob={}
    def walk(i,P):
        glob[i]=P@mat(g['nodes'][i])
        for c in g['nodes'][i].get('children',[]): walk(c,glob[i])
    for r in g['scenes'][0]['nodes']: walk(r,np.eye(4))
    return glob
ref,rb=load("/home/hatch/workspace/scratch/prova-v1-hibana-2026-12-15/wt/DynamicInteraction/game/assets/hibana.glb")
new,nb=load("/home/hatch/workspace/scratch/malha-limpa-2026-12-15/export/hibana_limpa.glb")
rjn=[ref['nodes'][j]['name'] for j in ref['skins'][0]['joints']]
njn=[new['nodes'][j]['name'] for j in new['skins'][0]['joints']]
print("juntas",len(njn),"nomes+ordem iguais ref:",rjn==njn)
rg,ng=globals_(ref),globals_(new)
errs=[np.abs(ng[new['skins'][0]['joints'][k]]-rg[ref['skins'][0]['joints'][k]]).max() for k in range(927)]
print("global junta diff max vs ref:",max(errs))
print("escala juntas todas [1,1,1]:",all(new['nodes'][j].get('scale')==[1,1,1] for j in new['skins'][0]['joints']))
ibm=acc(new,nb,new['skins'][0]['inverseBindMatrices']).reshape(-1,4,4).transpose(0,2,1)
print("IBM*global-I max:",max(np.abs(ibm[k]@ng[new['skins'][0]['joints'][k]]-np.eye(4)).max() for k in range(927)))
print("COLOR_0 presente:",any('COLOR_0' in pr['attributes'] for m in new['meshes'] for pr in m['primitives']),
      "animacoes:",len(new.get('animations',[])),"imagens:",len(new.get('images',[])),
      "morphs:",sum(len(pr.get('targets',[])) for m in new['meshes'] for pr in m['primitives']))
# AABB por mesh vs ref (mesmo nome)
def aabbs(g,buf):
    out={}
    for n in g['nodes']:
        if 'mesh' in n:
            ps=[acc(g,buf,pr['attributes']['POSITION']) for pr in g['meshes'][n['mesh']]['primitives']]
            P=np.vstack(ps); out[n['name']]=(P.min(0),P.max(0),sum(len(p) for p in ps),
                sum(g['accessors'][pr['indices']]['count']//3 for pr in g['meshes'][n['mesh']]['primitives']))
    return out
ra,na=aabbs(ref,rb),aabbs(new,nb)
for name in na:
    d=np.abs(np.array(na[name][:2])-np.array(ra[name][:2])).max() if name in ra else None
    print(f"{name}: verts {na[name][2]} (ref {ra[name][2] if name in ra else '-'}) tris {na[name][3]} (ref {ra[name][3] if name in ra else '-'}) aabb_diff_max {d:.4f}" if d is not None else name)
print("meshes ref sem equivalente novo:",[k for k in ra if k not in na])
# pesos/normais/indices
werr=0; nerr=0
for m in new['meshes']:
    for pr in m['primitives']:
        W=acc(new,nb,pr['attributes']['WEIGHTS_0']); werr=max(werr,np.abs(W.sum(1)-1).max())
        N=acc(new,nb,pr['attributes']['NORMAL']); nerr=max(nerr,np.abs(np.linalg.norm(N,axis=1)-1).max())
        I=acc(new,nb,pr['indices']); assert I.max()<len(acc(new,nb,pr['attributes']['POSITION']))
print("peso soma-1 max:",werr,"normal |n|-1 max:",nerr)
# materiais vs ref
rm={m['name']:m['pbrMetallicRoughness'].get('baseColorFactor') for m in ref['materials']}
for m in new['materials']:
    c=m['pbrMetallicRoughness']['baseColorFactor']
    print("mat",m['name'],[round(x,4) for x in c],"ref",[round(x,4) for x in rm[m['name']]] if rm.get(m['name']) else "textura/sem cor")
