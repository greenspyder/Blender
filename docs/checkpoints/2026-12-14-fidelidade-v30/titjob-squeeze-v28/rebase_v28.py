#!/usr/bin/env python3
"""v28: prova offline de rebase da receita v27 sobre GLB coordenado candidato
corpo-unificado v11 (H16 helper_domo_titjob=1 + dict titjob_OH + areola
bico autorado), comparada a base explicita cage v27/depoisB.
Ordem glTF: morph antes do skinning. Campo v27 importado de medir_v27
(squeeze_extra/indent_disp); shelf NAO empilhado sobre H16 (fundacao ja
redonda/perfeita) - variantes A/B/C declaradas. Sem Godot/render."""
import json, struct, hashlib, math, sys
from pathlib import Path
import numpy as np
sys.path.insert(0, "/home/hatch/workspace/scratch/titjob-squeeze-v27-2026-12-14")
import importlib.util
spec = importlib.util.spec_from_file_location(
    "medir_v27", "/home/hatch/workspace/scratch/titjob-squeeze-v27-2026-12-14/medir_v27.py")
M = importlib.util.module_from_spec(spec); spec.loader.exec_module(M)

SCR = Path.home() / "workspace/scratch"
V11 = SCR / "corpo-unificado-v11-2026-12-14"
CAGE = SCR / "titjob-squeeze-v27-2026-12-14/proj/cage.glb"

def load_glb(p):
    d = Path(p).read_bytes(); ln = struct.unpack('<I', d[12:16])[0]
    g = json.loads(d[20:20+ln]); off = 20+ln
    bln = struct.unpack('<I', d[off:off+4])[0]; buf = d[off+8:off+8+bln]
    return g, buf, hashlib.sha256(d).hexdigest()

CT = {5120:'b',5121:'B',5122:'h',5123:'H',5125:'I',5126:'f'}
NC = {'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4,'MAT4':16}
def _read(g, buf, bv_i, off0, comp, ncomp, count):
    bv = g['bufferViews'][bv_i]; dt = np.dtype(CT[comp])
    off = bv.get('byteOffset',0) + off0
    stride = bv.get('byteStride', dt.itemsize*ncomp)
    raw = np.frombuffer(buf, dtype=np.uint8, count=count*stride, offset=off)
    raw = raw.reshape(count, stride)[:, :dt.itemsize*ncomp]
    return raw.copy().view(dt).reshape(count, ncomp).astype(float)
def accessor(g, buf, i):
    a = g['accessors'][i]; n = NC[a['type']]
    if 'bufferView' in a:
        arr = _read(g, buf, a['bufferView'], a.get('byteOffset',0),
                    a['componentType'], n, a['count'])
    else:
        arr = np.zeros((a['count'], n))
    if a.get('normalized'):
        mx = {5121:255,5123:65535,5120:127,5122:32767}[a['componentType']]
        arr = np.maximum(arr/mx, -1.0) if a['componentType'] in (5120,5122) else arr/mx
    if 'sparse' in a:
        sp = a['sparse']
        idx = _read(g, buf, sp['indices']['bufferView'],
                    sp['indices'].get('byteOffset',0),
                    sp['indices']['componentType'], 1, sp['count']).astype(int).ravel()
        arr[idx] = _read(g, buf, sp['values']['bufferView'],
                         sp['values'].get('byteOffset',0),
                         a['componentType'], n, sp['count'])
    return arr

def qmat(q):
    x,y,z,w = [v/math.sqrt(sum(c*c for c in q)) for v in q]
    return np.array([[1-2*(y*y+z*z),2*(x*y-z*w),2*(x*z+y*w)],
                     [2*(x*y+z*w),1-2*(x*x+z*z),2*(y*z-x*w)],
                     [2*(x*z-y*w),2*(y*z+x*w),1-2*(x*x+y*y)]])

def fk(g, pose):
    parent = {}
    for i,n in enumerate(g['nodes']):
        for c in n.get('children',[]): parent[c]=i
    G = [None]*len(g['nodes'])
    def glob(i):
        if G[i] is not None: return G[i]
        n = g['nodes'][i]; nm = n.get('name')
        if pose and nm in pose:
            e = pose[nm]; L = np.eye(4)
            L[:3,:3] = qmat(e['rot']) @ np.diag(e['scale']); L[:3,3] = e['pos']
        elif 'matrix' in n:
            L = np.array(n['matrix']).reshape(4,4).T
        else:
            L = np.eye(4)
            L[:3,:3] = qmat(n.get('rotation',[0,0,0,1])) @ np.diag(n.get('scale',[1,1,1]))
            L[:3,3] = n.get('translation',[0,0,0])
        G[i] = (glob(parent[i]) @ L) if i in parent else L
        return G[i]
    for i in range(len(g['nodes'])): glob(i)
    return G

def driver_weights(pose):
    table = json.load(open(V11/"proj/driver_table_ISO.json"))
    base = json.load(open(V11/"proj/dicts_reparent_ISO/base.json"))
    out = {}
    for morph, sp in table.items():
        feat = []
        for gd in sp['guides']:
            q = np.array(pose[gd]['rot'],float); q/=np.linalg.norm(q)
            qb = np.array(base[gd]['rot'],float); qb/=np.linalg.norm(qb)
            feat.append(math.degrees(2*math.acos(min(1.0,abs(float(q@qb))))))
        tot = 0.0
        for ex, coef in zip(sp['examples'], sp['rbf_coef']):
            d2 = sum(((f-e)/sp['scale_deg'])**2 for f,e in zip(feat, ex['features_deg']))
            tot += coef*math.exp(-d2)
        out[morph] = min(1.0, max(0.0, tot))
    return out

def posed_meshes(glb_path, pose, weights):
    g, buf, h = load_glb(glb_path)
    Gm = fk(g, pose)
    joints = g['skins'][0]['joints']
    jnames = [g['nodes'][j].get('name') for j in joints]
    ibm = accessor(g, buf, g['skins'][0]['inverseBindMatrices']).reshape(-1,4,4).transpose(0,2,1)
    jm = np.stack([Gm[j] @ ibm[k] for k,j in enumerate(joints)])
    meshes = []
    for m in g['meshes']:
        nm = m.get('name','')
        if nm.startswith(('dress.001','panties.001')): continue
        tnames = m.get('extras',{}).get('targetNames',[])
        for pr in m['primitives']:
            if 'JOINTS_0' not in pr['attributes'] or 'indices' not in pr: continue
            p = accessor(g, buf, pr['attributes']['POSITION']).copy()
            for ti, t in enumerate(pr.get('targets',[])):
                if ti < len(tnames) and weights.get(tnames[ti],0) and 'POSITION' in t:
                    p += weights[tnames[ti]] * accessor(g, buf, t['POSITION'])
            ji = accessor(g, buf, pr['attributes']['JOINTS_0']).astype(int)
            w = accessor(g, buf, pr['attributes']['WEIGHTS_0'])
            ph = np.concatenate([p, np.ones((len(p),1))],1)
            acc = np.zeros((len(p),4))
            for k in range(4):
                acc += w[:,k:k+1]*np.einsum('nij,nj->ni', jm[ji[:,k]], ph)
            wl = np.zeros(len(p)); wr = np.zeros(len(p))
            for k in range(4):
                names = np.array([jnames[x] for x in ji[:,k]])
                wl += np.where(names=='DEF-breast.L', w[:,k], 0)
                wr += np.where(names=='DEF-breast.R', w[:,k], 0)
            idx = accessor(g, buf, pr['indices']).astype(int).reshape(-1,3)
            edges = np.unique(np.sort(np.concatenate(
                [idx[:,[0,1]],idx[:,[1,2]],idx[:,[2,0]]]),axis=1),axis=0)
            meshes.append((nm, acc[:,:3], wl, wr, edges))
    return meshes, h, g

BL = np.array([0.089,0.826,-0.008]); BR = np.array([-0.089,0.826,-0.008])
A0 = np.array([0,0.56,0.194]); B0 = np.array([0,0.87,0.158]); AB = B0-A0
AXIS = AB/np.linalg.norm(AB)

def field(V, wl, wr, nm, dose, amount, variant):
    """variantes: A=campo v27 sem shelf (bulge osso+canal+indent+extra);
    B=so camada dose (indent+extra); C=B+canal medial."""
    disp = np.zeros_like(V)
    t = np.clip(((V-A0)@AB)/(AB@AB),0,1)
    dist = np.linalg.norm(V-(A0+t[:,None]*AB),axis=1)
    if variant == 'A':
        for w,org,sgn in [(wl,BL,-1),(wr,BR,1)]:
            disp += w[:,None]*amount*(np.array([sgn*0.009,0.002,0.007])+0.03*(V-org))
    if variant in ('A','C') and nm.startswith('body.011'):
        g = np.exp(-0.5*(dist/0.052)**2)*np.clip(1-np.abs(V[:,0])/0.09,0,1)
        g *= M.smoothstep(0.60,0.68,V[:,1])*(1-M.smoothstep(0.90,0.98,V[:,1]))
        g *= M.smoothstep(0.0,0.08,V[:,2])
        disp[:,0] += -np.tanh(V[:,0]/0.016)*0.006*g*amount
    if dose and nm.startswith('body.011'):
        disp += M.indent_disp(V,dose) + M.squeeze_extra(V,dose,amount,A0,AB)
    return disp

def evaluate(meshes, dose, amount, variant, r_mm=21):
    worst=0.0; fol=1e9; clip=contact=0; apex={}; medial=1e9
    def segdist(P):
        t=np.clip(((P-A0)@AB)/(AB@AB),0,1)
        return np.linalg.norm(P-(A0+t[:,None]*AB),axis=1)-r_mm/1000.0
    for nm,V,wl,wr,edges in meshes:
        disp = field(V,wl,wr,nm,dose,amount,variant)
        dd = np.linalg.norm(disp[edges[:,0]]-disp[edges[:,1]],axis=1)
        if len(dd): worst=max(worst,float(dd.max()))
        P = V+disp
        sel = (wl+wr>0.3)&(P[:,1]>0.64)&(P[:,1]<0.90)
        if sel.any():
            d = segdist(P[sel]); fol=min(fol,float(d.min()))
            contact += int(((d>=0)&(d<0.002)).sum()); clip += int((d<0).sum())
        if nm.startswith(('body.011','areola')):
            for sgn,lab in [(1,'L'),(-1,'R')]:
                m = (np.sign(P[:,0])==sgn)&(np.abs(P[:,0])>0.03)&(np.abs(P[:,0])<0.13)&(P[:,1]>0.62)&(P[:,1]<0.86)
                if m.any():
                    i = np.argmax(P[m,2]); apex[lab] = [round(float(x*1000),1) for x in P[m][i]]
            m = (np.abs(P[:,0])<0.04)&(P[:,1]>0.66)&(P[:,1]<0.84)&(P[:,2]>0.10)
            if m.any(): medial = min(medial, float(np.abs(P[m,0]).min()))
    return {"dose":dose,"amount":amount,"variante":variant,
            "max_local_mm":round(worst*1000,2),"folga_mm":round(fol*1000,1),
            "clipping_verts":clip,"contato_0_2mm":contact,
            "apice_L_mm":apex.get('L'),"apice_R_mm":apex.get('R'),
            "parede_medial_min_absx_mm":round(medial*1000,1)}

def main():
    out = {"clausula":"Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.",
           "metodo":"offline LBS+morph (morph antes skinning); sem render nesta frente (render depois prioridades); shelf v27 nao empilhado sobre H16"}
    # base cage v27 (sem morphs, depoisB) - referencia/reproducao
    pose_b = json.load(open(SCR/"titjob-squeeze-v27-2026-12-14/proj/dicts/depoisB.json"))
    meshes_cage, h_cage, _ = posed_meshes(CAGE, pose_b, {})
    out['base_cage_v27'] = {"glb_sha256":h_cage, "dict":"depoisB",
        "sem_campo": evaluate(meshes_cage,0,0,'B'),
        "A_dose1_amount1": evaluate(meshes_cage,1.0,1.0,'A')}
    # candidato coordenado v11
    pose_oh = json.load(open(V11/"proj/dicts931/titjob_OH.json"))
    w = driver_weights(pose_oh)
    w.update({"protoV3_volume":0.0,"protoV6_sulco":1.0,"helper_domo_titjob":1.0,"protoG_thigh":1.0})
    meshes_v11, h_v11, g11 = posed_meshes(V11/"proj/v11_unificado.glb", pose_oh, w)
    receita = json.load(open(V11/"receita.json"))
    out['candidato_v11'] = {"glb_sha256":h_v11, "receita_glb_sha256":receita['glb']['sha256'],
        "hash_confere_receita": h_v11==receita['glb']['sha256'],
        "dict":"titjob_OH", "pesos_morph": {k:round(v,4) for k,v in sorted(w.items())},
        "meshes_posadas": sorted({nm for nm,*_ in meshes_v11}),
        "sem_campo": evaluate(meshes_v11,0,0,'B')}
    for variant in 'ABC':
        for dose in (0.5,1.0):
            out['candidato_v11'][f"{variant}_dose{dose}"] = evaluate(meshes_v11,dose,1.0,variant)
    # frame shift: centros v27 avaliados em V-delta (re-medicao de centros)
    global field
    _orig = field
    for lab, delta in [('shift_apice',[0.004,-0.062,0.070]),('shift_z70',[0,0,0.070])]:
        d = np.array(delta)
        field = lambda V,wl,wr,nm,dose,amount,variant,d=d: _orig(V-d,wl,wr,nm,dose,amount,variant)
        out['candidato_v11'][f"B_{lab}_dose1"] = evaluate(meshes_v11,1.0,1.0,'B')
        out['candidato_v11'][f"B_{lab}_dose05"] = evaluate(meshes_v11,0.5,1.0,'B')
    field = _orig
    out['candidato_v11']['B_dose1_amount055_f05'] = evaluate(meshes_v11,1.0,0.55,'B',r_mm=24)
    out['candidato_v11']['B_dose1_amount122_f0'] = evaluate(meshes_v11,1.0,1.22,'B',r_mm=19)
    # compatibilidade estrutural
    gc,_,_ = load_glb(CAGE)
    jc = [gc['nodes'][j].get('name') for j in gc['skins'][0]['joints']]
    j11 = [g11['nodes'][j].get('name') for j in g11['skins'][0]['joints']]
    out['compat'] = {"joints_cage":len(jc),"joints_v11":len(j11),
        "joints_mesma_ordem": jc==j11,
        "dict_OH_vs_depoisB_pos_diff_gt1mm": sorted(
            k for k in pose_oh if max(abs(x-y) for x,y in zip(pose_oh[k]['pos'],pose_b[k]['pos']))>1e-3),
        "body011_targets_v11": [m.get('extras',{}).get('targetNames') for m in g11['meshes'] if m['name']=='body.011_nova'][0],
        "weights_len_body011_v11": [len(m.get('weights',[])) for m in g11['meshes'] if m['name']=='body.011_nova'][0]}
    Path("out").mkdir(exist_ok=True)
    json.dump(out, open("out/rebase_v28.json","w"), indent=1, ensure_ascii=False)
    print(json.dumps(out, indent=1, ensure_ascii=False))

if __name__ == "__main__":
    main()
