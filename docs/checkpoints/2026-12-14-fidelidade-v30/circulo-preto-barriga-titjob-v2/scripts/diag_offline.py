#!/usr/bin/env python3
"""Diag offline v2: nomes reais dos nos (padroes com *), dent rest
cage/v11/zM, centro posado do umbigo no titjob OH do v11 (skinning
offline), receita navel_fill/navel_flat re-medida. Sem Godot."""
import fnmatch, hashlib, json, struct
from pathlib import Path
import numpy as np
BASE = Path(__file__).resolve().parent.parent; SCR = BASE.parent

def load(p):
    d = Path(p).read_bytes(); ln = struct.unpack('<I', d[12:16])[0]
    g = json.loads(d[20:20+ln]); off = 20+ln
    bln = struct.unpack('<I', d[off:off+4])[0]
    return g, d[off+8:off+8+bln], hashlib.sha256(d).hexdigest()

def acc(g, buf, i):
    a = g['accessors'][i]; bv = g['bufferViews'][a['bufferView']]
    dt = {5126:'f4',5123:'u2',5125:'u4',5121:'u1'}[a['componentType']]
    n = {'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4,'MAT4':16}[a['type']]
    o = bv.get('byteOffset',0)+a.get('byteOffset',0)
    return np.frombuffer(buf, dtype=dt, count=a['count']*n, offset=o).reshape(-1,n).astype(float)

def body011(g, buf):
    node = [n for n in g['nodes'] if n.get('name')=='body.011'][0]
    mesh = g['meshes'][node['mesh']]; pr = mesh['primitives'][0]
    return mesh, pr, acc(g,buf,pr['attributes']['POSITION']), acc(g,buf,pr['attributes']['NORMAL'])

def audit(p):
    g, buf, h = load(p)
    mesh_nodes = [n.get('name','') for n in g['nodes'] if 'mesh' in n]
    pats = {}
    for pat in ["dress_001*","panties_001*","body_010*","dress.001*","panties.001*","body.010*","body.011*","pelve_decal_*"]:
        m = [x for x in mesh_nodes if fnmatch.fnmatchcase(x, pat)]
        pats[pat] = {"n": len(m), "nomes": m}
    mesh, pr, pos, nor = body011(g, buf)
    strip = {}
    for y0 in [1.06,1.08,1.10,1.12,1.14]:
        m = (abs(pos[:,0])<0.012)&(pos[:,1]>=y0)&(pos[:,1]<y0+0.02)&(pos[:,2]>0.02)
        strip[f"y{y0:.2f}"] = {"n": int(m.sum()), "zmax_mm": round(float(pos[m,2].max())*1000,1) if m.sum() else None}
    m = (abs(pos[:,0])<0.06)&(pos[:,1]>1.10)&(pos[:,1]<1.30)&(nor[:,2]>0.3)
    ang = np.degrees(np.arccos(np.clip(nor[m,2]/np.linalg.norm(nor[m],axis=1),-1,1)))
    return {"sha256": h, "mesh_nodes": len(mesh_nodes), "padroes": pats,
            "body011_prims": len(mesh['primitives']),
            "body011_prim0_mat": g['materials'][pr['material']].get('name'),
            "body011_prim0_attrs": list(pr['attributes'].keys()),
            "body011_targets": (mesh.get('extras') or {}).get('targetNames'),
            "strip_centro_rest": strip,
            "normal_barriga_rest_graus_vs_z": {"n": int(m.sum()), "mediana": round(float(np.median(ang)),1),
                                               "p90": round(float(np.percentile(ang,90)),1), "max": round(float(ang.max()),1)}}

def quat_m(q):
    x,y,z,w = q/np.linalg.norm(q)
    return np.array([[1-2*(y*y+z*z),2*(x*y-z*w),2*(x*z+y*w)],
                     [2*(x*y+z*w),1-2*(x*x+z*z),2*(y*z-x*w)],
                     [2*(x*z-y*w),2*(y*z+x*w),1-2*(x*x+y*y)]])

def posed_navel():
    g, buf, _ = load(BASE/"proj/v11_unificado.glb")
    pose = json.loads((BASE/"proj/dicts931/titjob_OH.json").read_text())
    parent = {}
    for i,n in enumerate(g['nodes']):
        for c in n.get('children',[]): parent[c]=i
    glob = {}
    def trs(p,q,s):
        M=np.eye(4); M[:3,:3]=quat_m(np.array(q,float))@np.diag(s); M[:3,3]=p; return M
    def G(i):
        if i in glob: return glob[i]
        n=g['nodes'][i]; name=n.get('name','')
        if name in pose:
            e=pose[name]; L=trs(e['pos'],e['rot'],e['scale'])
        elif 'matrix' in n: L=np.array(n['matrix']).reshape(4,4).T
        else: L=trs(n.get('translation',[0,0,0]),n.get('rotation',[0,0,0,1]),n.get('scale',[1,1,1]))
        glob[i]=(G(parent[i])@L) if i in parent else L
        return glob[i]
    skin=g['skins'][0]; joints=skin['joints']
    ibm=acc(g,buf,skin['inverseBindMatrices']).reshape(-1,4,4).transpose(0,2,1)
    SM=np.stack([G(j)@ibm[k] for k,j in enumerate(joints)])
    mesh,pr,pos,nor = body011(g,buf)
    names=(mesh.get('extras') or {}).get('targetNames') or []
    for nm,w in [('helper_domo_titjob',1.0),('protoV6_sulco',1.0)]:
        if nm in names:
            pos=pos+w*acc(g,buf,pr['targets'][names.index(nm)]['POSITION'])
    J=acc(g,buf,pr['attributes']['JOINTS_0']).astype(int)
    W=acc(g,buf,pr['attributes']['WEIGHTS_0'])
    ph=np.concatenate([pos,np.ones((len(pos),1))],axis=1)
    posed=np.zeros((len(pos),3)); pn=np.zeros_like(nor)
    for k in range(4):
        posed+=W[:,k:k+1]*np.einsum('nij,nj->ni',SM[J[:,k]],ph)[:,:3]
        pn+=W[:,k:k+1]*np.einsum('nij,nj->ni',SM[J[:,k],:3,:3],nor)
    pn/=np.linalg.norm(pn,axis=1,keepdims=True)
    out={}
    for label,m in [("umbigo_rest_y1.09-1.12",(abs(pos[:,0])<0.02)&(pos[:,1]>1.09)&(pos[:,1]<1.12)&(pos[:,2]>0.05)),
                    ("barriga_rest_y1.02-1.18",(abs(pos[:,0])<0.05)&(pos[:,1]>1.02)&(pos[:,1]<1.18)&(pos[:,2]>0.05)),
                    ("peito_rest_y1.30-1.40_z>0.08",(pos[:,1]>1.30)&(pos[:,1]<1.40)&(pos[:,2]>0.08))]:
        out[label]={"n":int(m.sum()),"centroide_posado":[round(float(v),4) for v in posed[m].mean(0)],
                    "min_posado":[round(float(v),4) for v in posed[m].min(0)],
                    "max_posado":[round(float(v),4) for v in posed[m].max(0)]}
    m=(abs(pos[:,0])<0.06)&(pos[:,1]>1.04)&(pos[:,1]<1.18)&(nor[:,2]>0.3)
    out["normal_media_barriga_posada"]=[round(float(v),4) for v in pn[m].mean(0)]
    return out

res = {
 "clausula":"Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.",
 "hide_normativo":"somente dress_001* + panties_001* (nomes Godot); nunca body_010* normativo (DIAG rotulado)",
 "equivalencia_nomes":"GLB usa ponto (dress.001* 10 + panties.001* 1 + body.010* 10); Godot sanitiza '.'->'_' (dress_001* 10 + panties_001* 1 = 11 ocultos no probe v1/v11; body_010* 10 so DIAG). Padroes com underscore casam 0 no GLB cru e 11/10 no Godot; padroes com ponto casam 11/10 no GLB cru e 0 no Godot. v1 escreveu dress.001*/panties.001*/body.010 = nomes GLB, equivalentes aos normativos Godot, sem divergencia de conjunto.",
 "bases":{
   "cage_v1": audit(SCR/"circulo-preto-barriga-titjob-2026-12-14/proj/cage.glb"),
   "unificado_v11_candidato": audit(BASE/"proj/v11_unificado.glb"),
   "barriga_v9_zM": audit(SCR/"barriga-umbigo-v9-2026-12-14/proj/zM.glb")},
 "posado_titjob_OH_v11": posed_navel(),
 "receita_re_medida":{
   "centro_posado":[0.0,0.415,0.093],"sigma_mm":[42,50],
   "gate":"z smoothstep(0.03,0.07) * (1-smoothstep(0.50,0.54,y)); peito posado y>=0.57 fora do gate",
   "navel_fill":"disp +z * fill (m), gaussiana centro/sigma acima",
   "navel_flat":"blend da normal p/ normalize(0,-0.08,1), clamp 0.92",
   "variantes":["antes(shader dose0)","antes_material(sem override)","fill10","fill10+flat0.5","fill7+flat0.7","flat0.7","ambiente_so DIAG","diag_sem_body010 DIAG"],
   "dose":"NAO decidida: flat0.5 x flat0.7 x nenhuma x patch/fenda barriga v9 no unificado"}}
(BASE/"out/diag_offline.json").write_text(json.dumps(res,indent=1,ensure_ascii=False)+"\n")
print(json.dumps({k:res[k] for k in ["posado_titjob_OH_v11","receita_re_medida"]},indent=1,ensure_ascii=False))
for k,v in res["bases"].items():
    print(k, v["sha256"][:12], {p:d["n"] for p,d in v["padroes"].items()},
          v["strip_centro_rest"], v["normal_barriga_rest_graus_vs_z"])
