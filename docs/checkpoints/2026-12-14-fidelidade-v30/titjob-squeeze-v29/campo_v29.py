#!/usr/bin/env python3
"""v29: re-autoria offline dos centros indent/strip/gates da camada dose
ancorados no apice H16 medido, sobre GLB coordenado candidato
corpo-unificado v11 (helper_domo_titjob=1 ja espremido: SEM shelf/bulge/
canal). Ordem glTF morph->skinning (LBS+morph). Eixo da peca re-medido
de penis_G.glb + transform declarado em render_v11.gd (PENIS_POS/rot/
escala) = eixo PROVISORIO nao validado em render titjob do v11; folga/
clip contra ele nao sao claim de peca real. Doses so comparacao
(dose/Q18/tdose nao decididos). Sem Godot/render nesta rodada."""
import json, struct, hashlib, math
from pathlib import Path
import numpy as np

SCR = Path.home() / "workspace/scratch"
V11 = SCR / "corpo-unificado-v11-2026-12-14"
CLAUSULA = ("Validação SEM ROUPA; V30 lado a lado com o jogo na mesma "
            "pose/enquadramento do vídeo ou declarar sem equivalente direto; "
            "print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.")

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

def smoothstep(a,b,x):
    t=np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)

# ---------- eixo da peca re-medido (provisorio) ----------
def penis_axis():
    """penis_G.glb + transform de render_v11.gd: PENIS_POS(0.019,-0.592,
    0.513), rotation_degrees(-24,0,0), scale 1.12. Vertices crus do GLB
    (node transforms internos aplicados), eixo = PCA; raio = percentis
    da distancia radial ao eixo no terco central."""
    g, buf, h = load_glb(V11/"proj/penis_G.glb")
    Gm = fk(g, None)
    joints = g['skins'][0]['joints']
    ibm = accessor(g, buf, g['skins'][0]['inverseBindMatrices']).reshape(-1,4,4).transpose(0,2,1)
    jm = np.stack([Gm[j] @ ibm[k] for k,j in enumerate(joints)])
    pts = []
    for i,n in enumerate(g['nodes']):
        if 'mesh' not in n: continue
        for pr in g['meshes'][n['mesh']]['primitives']:
            p = accessor(g, buf, pr['attributes']['POSITION'])
            ji = accessor(g, buf, pr['attributes']['JOINTS_0']).astype(int)
            w = accessor(g, buf, pr['attributes']['WEIGHTS_0'])
            ph = np.concatenate([p, np.ones((len(p),1))],1)
            acc = np.zeros((len(p),4))
            for k in range(4):
                acc += w[:,k:k+1]*np.einsum('nij,nj->ni', jm[ji[:,k]], ph)
            pts.append(acc[:,:3])
    P = np.concatenate(pts)
    raw_bbox = [np.round(P.min(0)*1000,1).tolist(), np.round(P.max(0)*1000,1).tolist()]
    # transform Godot declarado (rotacao X -24 graus, escala 1.12)
    th = math.radians(-24.0)
    Rx = np.array([[1,0,0],[0,math.cos(th),-math.sin(th)],[0,math.sin(th),math.cos(th)]])
    Q = 1.12*(P @ Rx.T) + np.array([0.019,-0.592,0.513])
    c = Q.mean(0); U,S,Vt = np.linalg.svd(Q-c, full_matrices=False)
    axis = Vt[0]
    if axis[1] < 0: axis = -axis
    t = (Q-c) @ axis
    radial = np.linalg.norm((Q-c) - np.outer(t,axis), axis=1)
    mid = (t > np.percentile(t,33)) & (t < np.percentile(t,67))
    A = c + axis*np.percentile(t,2); B = c + axis*np.percentile(t,98)
    return {"glb_sha256": h, "verts": int(len(P)), "bbox_cru_mm": raw_bbox,
            "transform_declarado": "PENIS_POS(19,-592,513)mm rotX-24 escala1.12 (render_v11.gd, dict OH/OJ bracos v2/v3)",
            "bbox_pos_transform_mm": [np.round(Q.min(0)*1000,1).tolist(),
                                      np.round(Q.max(0)*1000,1).tolist()],
            "eixo_A_mm": np.round(A*1000,1).tolist(), "eixo_B_mm": np.round(B*1000,1).tolist(),
            "comprimento_p2_p98_mm": round(float(np.percentile(t,98)-np.percentile(t,2))*1000,1),
            "raio_terco_central_mm": {"p50": round(float(np.percentile(radial[mid],50))*1000,1),
                                      "p90": round(float(np.percentile(radial[mid],90))*1000,1),
                                      "max": round(float(radial[mid].max())*1000,1)},
            "estado": "PROVISORIO: titjob do v11 ainda nao renderizado pela frente dona; "
                      "sem claim de peca real/folga final"}, A, B

# ---------- campo v29 re-autorado ----------
# Ancora: apice H16 medido (script confere). Centros = apice + offset
# relativo herdado da interface cage (palma +10,-70,-11; dedos -22,-50,+4
# vs apice cage 90.4,709.9,206.3), assimetria L/R preservada via apices
# distintos. Gates largos: largura z 120-140mm (v27: 90), ax 30mm.
APEX_L = np.array([0.0943,0.6478,0.2760]); APEX_R = np.array([-0.0890,0.6553,0.2780])
PALMA_OFF = np.array([0.010,-0.070,-0.011]); DEDOS_OFF = np.array([-0.022,-0.050,0.004])
def centers():
    out = {}
    for lab, ap, sgn in [('L',APEX_L,1),('R',APEX_R,-1)]:
        out[lab] = {"apice_mm": np.round(ap*1000,1).tolist(),
                    "palma_mm": np.round((ap+PALMA_OFF*np.array([sgn,1,1]))*1000,1).tolist(),
                    "dedos_mm": np.round((ap+DEDOS_OFF*np.array([sgn,1,1]))*1000,1).tolist()}
    return out

def indent_v29(V, dose, gate_z=(0.14,0.28), depth=0.0085):
    ax=np.abs(V[:,0]); sgn=np.sign(V[:,0]); sgn[sgn==0]=1
    ap = np.where((sgn>0)[:,None], APEX_L, APEX_R)
    palma = ap + PALMA_OFF*np.stack([sgn,np.ones(len(V)),np.ones(len(V))],1)
    dedos = ap + DEDOS_OFF*np.stack([sgn,np.ones(len(V)),np.ones(len(V))],1)
    th=np.tanh(V[:,0]/0.055)*smoothstep(gate_z[0],gate_z[1],V[:,2])
    # mascara y ancorada no apice: apice_y-0.20 .. apice_y+0.07 (larga)
    mask=(1-smoothstep(ap[:,1]+0.02,ap[:,1]+0.12,V[:,1]))*smoothstep(0.04,0.16,V[:,2]) \
         *smoothstep(ap[:,1]-0.22,ap[:,1]-0.10,V[:,1])
    d1=np.linalg.norm((V-palma)*np.array([0.82,1.22,1.0]),axis=1); g1=np.exp(-0.5*(d1/0.060)**2)
    d2=np.linalg.norm((V-dedos)*np.array([0.85,1.25,1.0]),axis=1); g2=np.exp(-0.5*(d2/0.045)**2)
    in1=np.stack([-0.50*th,np.full(len(V),0.28),np.full(len(V),-0.82)],1)
    in1/=np.linalg.norm(in1,axis=1,keepdims=True)
    in2=np.stack([-0.32*th,np.full(len(V),0.48),np.full(len(V),-0.82)],1)
    in2/=np.linalg.norm(in2,axis=1,keepdims=True)
    ring=np.exp(-0.5*((d1-0.070)/0.035)**2)
    dcap=np.linalg.norm(V[:,:2]-ap[:,:2],axis=1)  # exclusao do cap/bico no apice
    mask_b=(1-smoothstep(ap[:,1]+0.08,ap[:,1]+0.18,V[:,1]))*smoothstep(0.04,0.16,V[:,2]) \
           *smoothstep(ap[:,1]-0.18,ap[:,1]-0.08,V[:,1])*smoothstep(0.032,0.060,dcap)
    outw=np.stack([-0.35*th,np.full(len(V),0.55),np.full(len(V),0.76)],1)
    outw/=np.linalg.norm(outw,axis=1,keepdims=True)
    return mask[:,None]*(depth*dose)*(g1[:,None]*in1+0.80*g2[:,None]*in2) \
           + mask_b[:,None]*(depth*dose)*0.90*ring[:,None]*outw

def extra_v29(V, dose, amount, A0, AB, gate_z=(0.14,0.28),
              close=0.008, pillow=0.016, udx=0.0075, udz=0.017, udy=0.0065,
              escala=1.0, sig_pil=(0.060,0.150), sig_upil=0.060, usy=0.160, ugate_ax=(0.020,0.075)):
    """close+pillow+upil re-centrados: pillow ax54/y673 (apice-40,+25),
    upil cax59/ucy753 (apice-35,+105), gates z largos, ugate ax 28-62."""
    if dose<=0 or amount<=0: return np.zeros_like(V)
    ax=np.abs(V[:,0])
    t=np.clip(((V-A0)@AB)/(AB@AB),0,1)
    dist=np.linalg.norm(V-(A0+t[:,None]*AB),axis=1)
    g=np.exp(-0.5*(dist/0.090)**2)*np.clip(1-ax/0.18,0,1)
    g*=smoothstep(0.50,0.60,V[:,1])*(1-smoothstep(0.82,0.94,V[:,1]))*smoothstep(0.04,0.16,V[:,2])
    dx=-np.tanh(V[:,0]/0.095)*close*dose*g*smoothstep(gate_z[0],gate_z[1],V[:,2])
    pil=np.exp(-0.5*((ax-0.054)/sig_pil[0])**2)*np.exp(-0.5*((V[:,1]-0.673)/sig_pil[1])**2) \
        *smoothstep(0.18,0.32,V[:,2])
    ugate=smoothstep(ugate_ax[0],ugate_ax[1],ax)*smoothstep(gate_z[0],gate_z[1],V[:,2])
    uy=np.exp(-0.5*((V[:,1]-0.753)/usy)**2)
    upil=np.exp(-0.5*((ax-0.059)/sig_upil)**2)*uy*ugate
    udx_d=-np.tanh(V[:,0]/0.095)*udx*dose*uy*ugate*np.clip(1-ax/0.17,0,1)
    return escala*np.stack([dx+udx_d, 0.003*dose*pil+udy*dose*upil,
                     pillow*dose*pil+udz*dose*upil],1)

def strip_ao_v29(V, dose):
    """AO faixa medial re-autorada: ax32 sigma26 amp0.6 (v27 receita sigma14/
    shader v25 sigma17 amp0.60; sigma17 media gradiente 0.82/aresta na
    malha H16 esparsa), y gates deslocados -62mm do apice (558/638/818/898)."""
    ax=np.abs(V[:,0])
    return 0.6*dose*np.exp(-0.5*((ax-0.032)/0.026)**2) \
        *smoothstep(0.558,0.638,V[:,1])*(1-smoothstep(0.818,0.898,V[:,1])) \
        *smoothstep(0.10,0.24,V[:,2])

def evaluate(meshes, dose, amount, A0, AB, r_mm, mode="v29", gate_z=(0.14,0.28), escala_extra=1.0, depth=0.0085):
    worst=0.0; worst_info=None; fol=1e9; clip=contact=0; apex={}; medial=1e9
    ao_max=0.0; ao_grad=0.0
    def segdist(P):
        t=np.clip(((P-A0)@AB)/(AB@AB),0,1)
        return np.linalg.norm(P-(A0+t[:,None]*AB),axis=1)-r_mm/1000.0
    for nm,V,wl,wr,edges in meshes:
        disp=np.zeros_like(V)
        if dose and nm.startswith('body.011'):
            if mode in ("v29","indent"): disp += indent_v29(V,dose,gate_z,depth=depth)
            if mode in ("v29","extra"): disp += extra_v29(V,dose,amount,A0,AB,gate_z,escala=escala_extra)
            ao = strip_ao_v29(V,dose); ao_max=max(ao_max,float(ao.max()))
            if len(edges): ao_grad=max(ao_grad,float(np.abs(ao[edges[:,0]]-ao[edges[:,1]]).max()))
        dd=np.linalg.norm(disp[edges[:,0]]-disp[edges[:,1]],axis=1)
        if len(dd) and dd.max()>worst:
            worst=float(dd.max()); e=edges[int(dd.argmax())]
            worst_info={"mesh":nm,"aresta_mm":round(float(np.linalg.norm(V[e[0]]-V[e[1]])*1000),1),
                        "p0_mm":np.round(V[e[0]]*1000).astype(int).tolist(),
                        "p1_mm":np.round(V[e[1]]*1000).astype(int).tolist()}
        P=V+disp
        sel=(wl+wr>0.3)&(P[:,1]>0.56)&(P[:,1]<0.86)
        if sel.any():
            d=segdist(P[sel]); fol=min(fol,float(d.min()))
            contact+=int(((d>=0)&(d<0.002)).sum()); clip+=int((d<0).sum())
        if nm.startswith(('body.011','areola')):
            for sgn,lab in [(1,'L'),(-1,'R')]:
                m=(np.sign(P[:,0])==sgn)&(np.abs(P[:,0])>0.03)&(np.abs(P[:,0])<0.13) \
                  &(P[:,1]>0.56)&(P[:,1]<0.80)
                if m.any():
                    i=np.argmax(P[m,2]); apex[lab]=[round(float(x*1000),1) for x in P[m][i]]
            m=(np.abs(P[:,0])<0.04)&(P[:,1]>0.60)&(P[:,1]<0.80)&(P[:,2]>0.10)
            if m.any(): medial=min(medial,float(np.abs(P[m,0]).min()))
    return {"dose":dose,"amount":amount,"modo":mode,"escala_extra":escala_extra,"indent_depth_mm":depth*1000,"gate_z_mm":[int(gate_z[0]*1000),int(gate_z[1]*1000)],
            "max_local_mm":round(worst*1000,2),"pior_aresta":worst_info,
            "folga_eixo_provisorio_mm":round(fol*1000,1),"clipping_verts":clip,
            "contato_0_2mm":contact,"apice_L_mm":apex.get('L'),"apice_R_mm":apex.get('R'),
            "parede_medial_min_absx_mm":round(medial*1000,1),
            "strip_ao_max":round(ao_max,3),"strip_ao_grad_max_aresta":round(ao_grad,3)}

def trio_estado():
    out={}
    for nome, d in [("bracos_v7","titjob-bracos-v7-2026-12-14"),
                    ("maos_v16","maos-v16-2026-12-14"),
                    ("unificado_v11","corpo-unificado-v11-2026-12-14")]:
        p=SCR/d
        rel=sorted(x.name for x in p.glob("RELATORIO*.md"))
        out[nome]={"relatorios":rel,"out":sorted(x.name for x in (p/"out").glob("*")) if (p/"out").exists() else []}
    return out

def main():
    pose=json.load(open(V11/"proj/dicts931/titjob_OH.json"))
    w=driver_weights(pose)
    w.update({"protoV3_volume":0.0,"protoV6_sulco":1.0,"helper_domo_titjob":1.0,"protoG_thigh":1.0})
    meshes,h,g11=posed_meshes(V11/"proj/v11_unificado.glb",pose,w)
    eixo,A0,B0=penis_axis(); AB=B0-A0
    r_ref=eixo["raio_terco_central_mm"]["p50"]  # p90 inclui base/bolas; p50 ~ haste
    # eixo cage provisorio v28 p/ comparacao declarada
    A_cage=np.array([0,0.56,0.194]); B_cage=np.array([0,0.87,0.158])
    out={"clausula":CLAUSULA,
         "metodo":"offline LBS+morph (morph antes skinning, ordem glTF); sem render nesta rodada "
                  "(render depois das prioridades); shelf/bulge/canal NAO empilhados sobre helper_domo H16",
         "glb_v11_sha256":h,"dict":"titjob_OH",
         "pesos_morph":{k:round(v,4) for k,v in sorted(w.items())},
         "centros_reautorados":centers(),
         "eixo_peca_remedido_provisorio":eixo,"raio_ref_p90_mm":r_ref,
         "trio_estado_ao_conferir":trio_estado(),
         "sem_campo_eixo_remedido":evaluate(meshes,0,0,A0,AB,r_ref),
         "sem_campo_eixo_cage_v28_r21":evaluate(meshes,0,0,A_cage,B_cage-A_cage,21)}
    # sweep escala do extra (amplitude re-autorada p/ fundacao H16 ja
    # espremida; NAO e decisao de dose: dose segue multiplicador aberto)
    out["sweep_escala_extra_dose1"]={f"esc{e}":evaluate(meshes,1.0,1.0,A0,AB,r_ref,escala_extra=e)
                                     for e in (1.0,0.7,0.55,0.45)}
    ESC=0.7  # maior escala com max_local<=10 (9.69); esc1.0=13.76 estoura
    out["vencedor"]={"escala_extra":ESC,"criterio":"maior escala do extra com max_local<=10 em dose1 comparacao"}
    for dose in (0.5,1.0):
        out[f"v29_dose{dose}"]=evaluate(meshes,dose,1.0,A0,AB,r_ref,escala_extra=ESC)
    out["v29_dose1_indent_so"]=evaluate(meshes,1.0,1.0,A0,AB,r_ref,mode="indent",escala_extra=ESC)
    out["v29_dose1_extra_so"]=evaluate(meshes,1.0,1.0,A0,AB,r_ref,mode="extra",escala_extra=ESC)
    out["v29_dose1_gate_estreito_120_210"]=evaluate(meshes,1.0,1.0,A0,AB,r_ref,gate_z=(0.12,0.21),escala_extra=ESC)
    out["v29_dose1_gate_muito_largo_100_320"]=evaluate(meshes,1.0,1.0,A0,AB,r_ref,gate_z=(0.10,0.32),escala_extra=ESC)
    out["v29_dose1_amount055_r_mais3"]=evaluate(meshes,1.0,0.55,A0,AB,r_ref+3,escala_extra=ESC)
    out["v29_dose1_amount122_r_menos2"]=evaluate(meshes,1.0,1.22,A0,AB,r_ref-2,escala_extra=ESC)
    out["v29_dose1_eixo_cage_v28_r21"]=evaluate(meshes,1.0,1.0,A_cage,B_cage-A_cage,21,escala_extra=ESC)
    out["sem_campo_eixo_remedido_r21"]=evaluate(meshes,0,0,A0,AB,21)
    out["v29_dose1_eixo_remedido_r21"]=evaluate(meshes,1.0,1.0,A0,AB,21,escala_extra=ESC)
    # superficie nova: z max por faixa (body.011) sem/com campo dose1
    Vb=[v for nm,v,wl,wr,e in meshes if nm.startswith('body.011')][0]
    Pb=Vb+indent_v29(Vb,1.0)+extra_v29(Vb,1.0,1.0,A0,AB,escala=ESC)
    def zprof(P,x0,x1,y0,y1):
        m=(np.abs(P[:,0])>=x0)&(np.abs(P[:,0])<x1)&(P[:,1]>=y0)&(P[:,1]<y1)
        return round(float(P[m,2].max())*1000,1) if m.any() else None
    out["superficie_z_mm"]={lab:{"domo_y060_068":zprof(P,0.05,0.10,0.60,0.68),
        "centro_y060_068":zprof(P,0.0,0.015,0.60,0.68),
        "topo_y070_078":zprof(P,0.05,0.10,0.70,0.78),
        "underside_y052_058":zprof(P,0.05,0.10,0.52,0.58)}
        for lab,P in [("sem_campo",Vb),("v29_dose1",Pb)]}
    apb={}
    for sgn,lab in [(1,'L'),(-1,'R')]:
        m=(np.sign(Vb[:,0])==sgn)&(np.abs(Vb[:,0])>0.03)&(np.abs(Vb[:,0])<0.13)&(Vb[:,1]>0.56)&(Vb[:,1]<0.80)
        i=np.where(m)[0][np.argmax(Vb[m,2])]
        apb[lab]={"sem_mm":np.round(Vb[i]*1000,1).tolist(),"com_v29_dose1_mm":np.round(Pb[i]*1000,1).tolist(),
                  "disp_mm":np.round((Pb[i]-Vb[i])*1000,1).tolist()}
    out["apice_body011"]={"nota":"areola_bico_autorado (pre-tL) nao recebe campo; apice areola imovel e preservacao, nao centro errado (v28)","L":apb['L'],"R":apb['R']}
    Path("out").mkdir(exist_ok=True)
    json.dump(out,open("out/campo_v29.json","w"),indent=1,ensure_ascii=False)
    print(json.dumps(out,indent=1,ensure_ascii=False))

if __name__=="__main__":
    main()
