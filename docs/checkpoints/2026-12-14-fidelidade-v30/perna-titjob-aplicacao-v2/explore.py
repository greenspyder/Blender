#!/usr/bin/env python3
"""Explora variantes P4 sobre GLB P0+P1+P2: AUX-knee, AUX-hip(diag),
corretivo coxa unico (delta-mush/corrective-smooth baked), rotula."""
import numpy as np
from scipy import sparse
from glblib import Cage, acc_data
from base_v import sim, dO, mwV

rest, idx = sim.rest, sim.idx
c = Cage('proj/cage_perna_p012.glb')
for ni, name, pi, prim, m in c.meshes():
    if name == 'body.011': break
jn = c.joint_names
J = acc_data(c.js, c.bin, prim['attributes']['JOINTS_0']).astype(np.int64)
W = acc_data(c.js, c.bin, prim['attributes']['WEIGHTS_0']).astype(float)
names_t = m['extras']['targetNames']
morphs = {names_t[i]: acc_data(c.js, c.bin, t['POSITION']).astype(float)
          for i, t in enumerate(prim['targets'])}
STACK = ['protoD_groin','protoG_thigh','protoH_thigh2','protoI_thigh3','protoJ_thigh4',
         'protoM_thigh6a','protoQ_thighslim','protoR_groinread','protoS_thighpose']
mw = mwV()
for k in STACK: mw[k] = mw.get(k,1)*0.0
REF0 = rest.copy()
for k,w in mw.items():
    if w and k in morphs: REF0 = REF0 + w*morphs[k]
sm = c.skin_mats(dO)
# mascara normativa: dominante ORIGINAL (V20), como no build da aplicacao
dom0 = sim.joints[np.arange(len(rest)), np.argmax(sim.weights,axis=1)]
domname0 = np.array([jn[j] for j in dom0])
LEG = ('DEF-thigh','DEF-shin','DEF-foot','DEF-toe','DEF-ass','DEF-pelvis')
legmask = np.array([d.startswith(LEG) for d in domname0])
virilha = (rest[:,1]>.95)&(rest[:,1]<1.12)&(np.abs(rest[:,0])<.12)
joelho = (rest[:,1]>.52)&(rest[:,1]<.80)&legmask
canela = np.array([d.startswith('DEF-shin') for d in domname0])
coxa = np.array([d.startswith('DEF-thigh') for d in domname0])
breast = (rest[:,1]>1.24)&(rest[:,1]<1.48)&(np.abs(rest[:,0])<0.13)
tri = idx.reshape(-1,3)
edges = np.unique(np.sort(np.vstack([tri[:,[0,1]],tri[:,[1,2]],tri[:,[2,0]]]),axis=1),axis=0)
A = sparse.coo_matrix((np.ones(len(tri)*6),
    (np.concatenate([tri[:,0],tri[:,1],tri[:,1],tri[:,2],tri[:,2],tri[:,0]]),
     np.concatenate([tri[:,1],tri[:,0],tri[:,2],tri[:,1],tri[:,0],tri[:,2]]))),
    shape=(len(rest),len(rest))).tocsr()
A.data[:] = 1; A = A.maximum(A.T)
An = sparse.diags(1/np.maximum(np.asarray(A.sum(1)).ravel(),1)) @ A

def posed_of(Jn,Wn,ref):
    ph = np.concatenate([ref,np.ones((len(ref),1))],axis=1)
    return np.einsum('nk,nkij,nj->ni',Wn,sm[Jn],ph)[:,:3]
def measure(posed, ref, label):
    rl = np.linalg.norm(ref[edges[:,0]]-ref[edges[:,1]],axis=1)
    cl = np.linalg.norm(posed[edges[:,0]]-posed[edges[:,1]],axis=1)
    st = cl/np.maximum(rl,1e-9)
    out = {}
    for nm,mk in [('virilha',virilha),('perna',legmask),('coxa',coxa),('joelho',joelho),('canela',canela)]:
        e = mk[edges[:,0]]&mk[edges[:,1]]; a = st[e]
        out[nm] = (round(float(np.percentile(a,99)),3), round(float(a.max()),3))
    print(label, ' '.join(f'{k} {v[0]}/{v[1]}' for k,v in out.items()), flush=True)
    return out

posed_base = posed_of(J,W,REF0)
measure(posed_base, REF0, 'base P012 (mascara orig)')

def sstep(a,b,x):
    t = np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)
def bump(y,y0,y1,f=0.06):
    return sstep(y0-f,y0+f,y)*(1-sstep(y1-f,y1+f,y))

# ---- variantes de peso AUX (transferencia autorada, top-4 so na mascara) ----
cols = [i for i,n in enumerate(jn) if n.startswith(
    ('DEF-spine','DEF-pelvis','DEF-ass','DEF-thigh','DEF-shin','DEF-foot','DEF-toe','AUX-'))]
cidx = {cc:i for i,cc in enumerate(cols)}
def dense(Jn,Wn):
    Wd = np.zeros((len(rest),len(cols)))
    for k in range(4):
        mk = np.array([j in cidx for j in Jn[:,k]])
        Wd[np.arange(len(rest))[mk],[cidx[j] for j in Jn[mk,k]]] += Wn[mk,k]
    return Wd
def top4(Wd, mask):
    Jn,Wn = J.copy(), W.copy()
    for i in np.where(mask)[0]:
        cand = [(Wd[i,cc],cols[cc]) for cc in np.where(Wd[i]>1e-6)[0]]
        cand += [(W[i,k],J[i,k]) for k in range(4) if J[i,k] not in cidx and W[i,k]>1e-6]
        cand.sort(reverse=True); cand = cand[:4]; s = sum(x[0] for x in cand) or 1.0
        Jn[i]=0; Wn[i]=0
        for k,(w,j) in enumerate(cand): Jn[i,k]=j; Wn[i,k]=w/s
    return Jn,Wn
def aux_widen(auxname, y0,y1,peak,src_prefixes):
    Wd = dense(J,W); mask = np.zeros(len(rest),bool)
    for side in 'LR':
        ai = cidx[jn.index(f'{auxname}.{side}')]
        src = [cidx[jn.index(n)] for n in jn if n.startswith(src_prefixes) and n.endswith('.'+side) or
               (n.startswith(src_prefixes) and f'.{side}.' in n)]
        prof = peak*bump(rest[:,1],y0,y1)
        side_m = (rest[:,0]>0) if side=='L' else (rest[:,0]<0)
        # nota: x>0 = L neste cage (AUX-knee.L x[0.004,0.183])
        sel = side_m & (prof>0.01) & legmask
        cur = Wd[:,ai]
        want = np.maximum(cur, prof)
        add = np.where(sel, want-cur, 0)
        src_tot = Wd[:,src].sum(1)
        frac = np.where(src_tot>1e-6, np.minimum(add/np.maximum(src_tot,1e-9),0.9), 0)
        for s_ in src: Wd[:,s_] *= (1-frac)
        Wd[:,ai] += add
        mask |= sel
    Jn,Wn = top4(Wd, mask)
    return Jn,Wn,mask

for peak in (0.35,0.45,0.55):
    Jn,Wn,mk = aux_widen('AUX-knee',0.55,0.78,peak,('DEF-thigh','DEF-shin'))
    measure(posed_of(Jn,Wn,REF0), REF0, f'AUX-knee y.55-.78 peak{peak} (mask{mk.sum()})')
for peak in (0.30,0.40,0.50):
    Jn,Wn,mk = aux_widen('AUX-hip',0.84,1.06,peak,('DEF-thigh','DEF-ass','DEF-pelvis'))
    measure(posed_of(Jn,Wn,REF0), REF0, f'AUX-hip DIAG y.84-1.06 peak{peak} (mask{mk.sum()})')

# ---- corretivo coxa unico: corrective-smooth posed -> delta rest ----
def delta_to_rest(posed_delta, Jn, Wn):
    Amat = np.einsum('nk,nkij->nij',Wn,sm[Jn][:,:,:3,:3])
    return np.linalg.solve(Amat, posed_delta[:,:,None])[:,:,0]
def legfix(y0,y1,iters,lam,xmax=0.22):
    maskw = bump(rest[:,1],y0,y1,0.05)*(1-sstep(xmax-0.04,xmax+0.04,np.abs(rest[:,0])))
    maskw = maskw*np.where(legmask|virilha,1.0,0.0)
    p = posed_base.copy()
    for _ in range(iters):
        avg = An@p
        p = p + (lam*maskw)[:,None]*(avg-p)
    dposed = p-posed_base
    drest = delta_to_rest(dposed, J, W)
    drest = drest*np.where(maskw>0,1,0)[:,None]
    return drest, dposed, maskw
for (y0,y1,it,lam) in [(0.82,1.06,3,0.5),(0.82,1.06,5,0.5),(0.85,1.04,3,0.5),
                       (0.80,1.08,8,0.5),(0.82,1.06,3,0.8),(0.75,1.06,5,0.5)]:
    drest,dposed,mw_ = legfix(y0,y1,it,lam)
    ref = REF0+drest
    posed = posed_of(J,W,ref)
    disp = np.linalg.norm(posed-posed_base,axis=1)*1000
    print(f'-- legfix y{y0}-{y1} it{it} lam{lam} disp med{np.median(disp[mw_>0.5]):.1f} p95{np.percentile(disp[mw_>0.5],95):.1f} max{disp.max():.1f}mm peito{disp[breast].max():.3f}')
    measure(posed, ref, '   gate(ref c/ corretivo)')
    measure(posed, REF0, '   ref-original')

# ---- rotula: bulge frontal joelho ----
# centro patela rest: verts joelho frente (z max por lado)
for amp in (0.004,0.006,0.008):
    drest = np.zeros_like(rest)
    for side,sgn in [('L',1),('R',-1)]:
        sel = legmask & (np.sign(rest[:,0])==sgn) & (rest[:,1]>0.58)&(rest[:,1]<0.74)
        # centro: media dos 30 verts mais frontais (z maior)
        cand = np.where(sel)[0]; front = cand[np.argsort(-rest[cand,2])[:30]]
        cen = rest[front].mean(0)
        d = np.linalg.norm((rest-cen)*np.array([1.4,1.0,0.6]),axis=1)
        g = np.exp(-(d/0.045)**2)
        drest[:,2] += amp*g
        drest[:,0] += sgn*amp*0.25*g
    ref = REF0+drest; posed = posed_of(J,W,ref)
    disp = np.linalg.norm(posed-posed_base,axis=1)*1000
    print(f'-- rotula amp{amp*1000:.0f}mm disp max{disp.max():.1f}mm')
    measure(posed, ref, '   gate'); measure(posed, REF0, '   ref-orig')
