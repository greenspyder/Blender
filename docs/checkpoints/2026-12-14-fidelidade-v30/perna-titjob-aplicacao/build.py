#!/usr/bin/env python3
"""Aplicacao P0-P2 perna titjob (receita diag 0eec8e59, RELATORIO f7ff2ae3).
Base cage_V20_t10 (H16 perfeito, bico pre-tL, vestido ok) - pesos body.011
so na mascara perna+virilha dilatada; resto byte-identico em J/W.
P0 perfil simetrico linha media: partilha central (DEF-spine fundindo
pelvis.L/R, matrizes identicas na pose) + ass mesmo-lado vs coxa L/R com
split tanh(x), pelv_share suave em y, feather x/y.
P1 desempilhar: render legstack=0 (9 morphs coxa dose 0, grointopo mantido);
metricas tambem stack0.5/1 para dose do Lucas.
P2 suavizacao mascarada 25it lam0.5 entre dois P0; top-4 re-medido.
Sem empilhar GLB de W/prioridade: base e o cage V20 t10 fechado."""
import hashlib, json
import numpy as np
from scipy import sparse
from glblib import Cage, save_glb, acc_data, append_accessor
from base_v import sim, dO, mwV

rest, idx = sim.rest, sim.idx; jn = sim.c.joint_names
for ni, name, pi, prim0, m0 in sim.c.meshes():
    if name == 'body.011': break
J = acc_data(sim.c.js, sim.c.bin, prim0['attributes']['JOINTS_0']).astype(np.int64)
W = acc_data(sim.c.js, sim.c.bin, prim0['attributes']['WEIGHTS_0']).astype(float)
names_t = m0['extras']['targetNames']
morphs = {names_t[i]: acc_data(sim.c.js, sim.c.bin, t['POSITION']).astype(float)
          for i, t in enumerate(prim0['targets'])}
sm = sim.c.skin_mats(dO)
# verifica fusao pelvis->spine (matrizes identicas)
assert np.abs(sm[jn.index('DEF-pelvis.L')] - sm[jn.index('DEF-spine')]).max() < 1e-5
assert np.abs(sm[jn.index('DEF-pelvis.R')] - sm[jn.index('DEF-spine')]).max() < 1e-5
dom = J[np.arange(len(rest)), np.argmax(W, axis=1)]; domname = np.array([jn[j] for j in dom])
LEG = [j for j in jn if j.startswith(('DEF-thigh','DEF-shin','DEF-foot','DEF-toe','DEF-ass','DEF-pelvis'))]
legmask = np.array([d in LEG for d in domname])
virilha = (rest[:,1]>.95)&(rest[:,1]<1.12)&(np.abs(rest[:,0])<.12)
breast = (rest[:,1]>1.24)&(rest[:,1]<1.48)&(np.abs(rest[:,0])<0.13)
tri = idx.reshape(-1,3)
edges = np.unique(np.sort(np.vstack([tri[:,[0,1]],tri[:,[1,2]],tri[:,[2,0]]]),axis=1),axis=0)
A = sparse.coo_matrix((np.ones(len(tri)*6),
    (np.concatenate([tri[:,0],tri[:,1],tri[:,1],tri[:,2],tri[:,2],tri[:,0]]),
     np.concatenate([tri[:,1],tri[:,0],tri[:,2],tri[:,1],tri[:,0],tri[:,2]]))),
    shape=(len(rest),len(rest))).tocsr()
A.data[:] = 1; A = A.maximum(A.T)
An = sparse.diags(1/np.maximum(np.asarray(A.sum(1)).ravel(),1)) @ A
mask = legmask | virilha
md = mask.copy()
for _ in range(2): md = md | (np.asarray(A @ md.astype(float)).ravel() > 0)

STACK = ['protoD_groin','protoG_thigh','protoH_thigh2','protoI_thigh3','protoJ_thigh4',
         'protoM_thigh6a','protoQ_thighslim','protoR_groinread','protoS_thighpose']
def shaped(stack):
    mw = mwV()
    for k in STACK: mw[k] = mw.get(k,1)*stack
    p = rest.copy()
    for k,w in mw.items():
        if w and k in morphs: p = p + w*morphs[k]
    return p
REF = {s: shaped(s) for s in (0.0,0.5,1.0)}
def measure(Jn,Wn,stack):
    ref = REF[stack]; ph = np.concatenate([ref,np.ones((len(ref),1))],axis=1)
    posed = np.einsum('nk,nkij,nj->ni',Wn,sm[Jn],ph)[:,:3]
    rl = np.linalg.norm(ref[edges[:,0]]-ref[edges[:,1]],axis=1)
    cl = np.linalg.norm(posed[edges[:,0]]-posed[edges[:,1]],axis=1); st = cl/np.maximum(rl,1e-9)
    def reg(m):
        em = m[edges[:,0]]&m[edges[:,1]]; a = st[em]
        return {'p95':round(float(np.percentile(a,95)),3),'p99':round(float(np.percentile(a,99)),3),
                'max':round(float(a.max()),3),'n_gt3':int((a>3).sum()),'n_gt2':int((a>2).sum())}
    return {'virilha':reg(virilha),'perna':reg(legmask),
            'largura_perna_m':round(float(posed[legmask,0].max()-posed[legmask,0].min()),3)}, posed

cols = [i for i,n in enumerate(jn) if n.startswith(
    ('DEF-spine','DEF-pelvis','DEF-ass','DEF-thigh','DEF-shin','DEF-foot','DEF-toe','AUX-'))]
cidx = {c:i for i,c in enumerate(cols)}
def ci(n): return cidx[jn.index(n)]
Wd0 = np.zeros((len(rest),len(cols)))
for k in range(4):
    m = np.array([j in cidx for j in J[:,k]])
    Wd0[np.arange(len(rest))[m],[cidx[j] for j in J[m,k]]] += W[m,k]

def merge_pelvis(Wd):
    Wd = Wd.copy(); src = [ci('DEF-pelvis.L'),ci('DEF-pelvis.R')]
    Wd[:,ci('DEF-spine')] += Wd[:,src].sum(1); Wd[:,src] = 0
    return Wd

def profile_p0(Wd,xw=0.12,y0=0.86,y1=1.16,pelv_lo=0.05,pelv_hi=0.80,back=0.25,
               ass_share=0.35,xsplit=0.05):
    Wd = merge_pelvis(Wd)
    fx = np.clip(1-np.abs(rest[:,0])/xw,0,1); fx = fx*fx*(3-2*fx)
    fy = np.clip((rest[:,1]-y0)/0.05,0,1)*np.clip((y1-rest[:,1])/0.05,0,1)
    t = (fx*fy)[:,None]
    s = np.clip((rest[:,1]-0.90)/(1.14-0.90),0,1); s = s*s*(3-2*s)
    pelv = np.clip(pelv_lo+(pelv_hi-pelv_lo)*s+back/(1+np.exp(rest[:,2]/0.02))-back/2,0.02,0.92)
    split = 0.5+0.5*np.tanh(rest[:,0]/xsplit)
    total = Wd.sum(1); target = np.zeros_like(Wd); central = total*pelv
    target[:,ci('DEF-spine')] = central*(1-ass_share)
    target[:,ci('DEF-ass.L')] = central*ass_share*split
    target[:,ci('DEF-ass.R')] = central*ass_share*(1-split)
    th = total*(1-pelv)
    target[:,ci('DEF-thigh.L')] = th*split; target[:,ci('DEF-thigh.R')] = th*(1-split)
    return Wd*(1-t)+target*t

def smooth(Wd,iters,lam):
    for _ in range(iters):
        new = Wd.copy(); avg = An@Wd
        new[md] = (1-lam)*Wd[md]+lam*avg[md]; Wd = new
    return Wd

def top4_masked(Wd):
    """top-4 so na mascara dilatada; fora dela J/W originais intactos."""
    Jn, Wn = J.copy(), W.copy()
    for i in np.where(md)[0]:
        cand = [(Wd[i,c],cols[c]) for c in np.where(Wd[i]>1e-6)[0]]
        cand += [(W[i,k],J[i,k]) for k in range(4) if J[i,k] not in cidx and W[i,k]>1e-6]
        cand.sort(reverse=True); cand = cand[:4]; s = sum(c[0] for c in cand) or 1.0
        Jn[i] = 0; Wn[i] = 0
        for k,(w,j) in enumerate(cand): Jn[i,k] = j; Wn[i,k] = w/s
    return Jn, Wn

res = {}
for lab,stack in [('base_stack1',1.0),('base_stack0_P1',0.0)]:
    res[lab],_ = measure(J,W,stack); print(lab,res[lab],flush=True)
Wd = profile_p0(Wd0)
Jn,Wn = top4_masked(Wd); res['P0_stack0'],_ = measure(Jn,Wn,0.0); print('P0',res['P0_stack0'],flush=True)
Wd = smooth(merge_pelvis(Wd),25,0.5)
Jn,Wn = top4_masked(Wd); res['P0P2_stack0'],_ = measure(Jn,Wn,0.0); print('P0P2',res['P0P2_stack0'],flush=True)
Wd_reprofile = profile_p0(Wd)
Wd = 0.5*Wd + 0.5*Wd_reprofile  # blend: virilha max<3 e perna p99 minimo conjunto
Jn,Wn = top4_masked(Wd)
for stack in (0.0,0.5,1.0):
    res[f'P0P2blend_stack{stack}'],posed = measure(Jn,Wn,stack)
    print(f'final stack{stack}',res[f'P0P2blend_stack{stack}'],flush=True)
# deslocamento vs base posada (stack0) e peito/nonleg intactos
_,posed_base = measure(J,W,0.0)
_,posed_new = measure(Jn,Wn,0.0)
disp = np.linalg.norm(posed_new-posed_base,axis=1)*1000
res['disp_mm'] = {'perna_mediana':round(float(np.median(disp[legmask])),1),
    'perna_p95':round(float(np.percentile(disp[legmask],95)),1),
    'perna_max':round(float(disp[legmask].max()),1),
    'peito_max':round(float(disp[breast].max()),3),
    'fora_mascara_max':round(float(disp[~md].max()),3),
    'verts_mascara':int(md.sum())}
# coxa: deslocamento mediano da pilha (P1) para registrar desempilhar
ref1,ref0 = REF[1.0],REF[0.0]
thigh = np.array([d.startswith('DEF-thigh') for d in domname])
res['pilha_coxa_disp_mm'] = {'mediana':round(float(np.median(np.linalg.norm(ref1-ref0,axis=1)[thigh])*1000),1),
    'max':round(float(np.linalg.norm(ref1-ref0,axis=1)[thigh].max()*1000),1)}
res['portoes'] = {'virilha_max_lt3':bool(res['P0P2blend_stack0.0']['virilha']['max']<3),
    'perna_p99_le1.65':bool(res['P0P2blend_stack0.0']['perna']['p99']<=1.65),
    'nenhuma_aresta_perna_gt6':bool(res['P0P2blend_stack0.0']['perna']['max']<=6)}
print('disp',res['disp_mm'],'portoes',res['portoes'],flush=True)

c = Cage('../titjob-protoV-2026-12-14/proj/cage_V20_t10.glb')
for ni,name,pi,prim,m in c.meshes():
    if name == 'body.011': break
prim['attributes']['JOINTS_0'] = append_accessor(c.js,c.bin,Jn.astype(np.uint16),'VEC4')
prim['attributes']['WEIGHTS_0'] = append_accessor(c.js,c.bin,Wn.astype(np.float32),'VEC4')
save_glb('proj/cage_perna_p012.glb',c.js,c.bin)
sha = hashlib.sha256(open('proj/cage_perna_p012.glb','rb').read()).hexdigest()
res['glb'] = 'proj/cage_perna_p012.glb'; res['glb_sha256'] = sha
json.dump(res,open('out/metricas.json','w'),indent=1,ensure_ascii=False)
print('saved',sha)
