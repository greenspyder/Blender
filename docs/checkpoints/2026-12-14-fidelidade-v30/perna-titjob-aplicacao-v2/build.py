#!/usr/bin/env python3
"""P4 perna titjob v2 sobre GLB P0+P1+P2 verificado (92fb3573...).
Sonda: arestas >1,65 concentradas coxa alta/virilha y0,90-1,00; joelho
p99 1,388/max 2,043 e canela max 2,043 seguram o p99 da perna (1,656).
Aplicado: (1) AUX-knee alargado - transferencia autorada coxa/canela ->
AUX-knee.L/R, perfil peak 0,35 y rest 0,55-0,78 fade suave, top-4 so na
mascara (sem suavizacao de pesos); (2) morph protoPerna_rotula bulge
frontal 6mm gaussiano na patela; (3) morph corretivo de coxa unico
protoPerna_legfix (corrective-smooth posado bakado, mascara coxa alta
fora da linha media, cap 8mm) em dose 0 - variante p/ decisao do Lucas.
Descartados medidos: AUX-hip alargado (virilha max 4,64+), legfix
ingenuo c/ centro (max 3,79+), P0 re-blend (p99 piora), AUX-knee
peak>=0,45 (top-4/canela pioram). Mascara normativa = dominante
ORIGINAL V20 (mesma da aplicacao). H16/pre-tL/vestido: disp peito 0."""
import hashlib, json
import numpy as np
from scipy import sparse
from glblib import Cage, save_glb, acc_data, append_accessor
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
def shaped(stack, extra=None):
    mw = mwV()
    for k in STACK: mw[k] = mw.get(k,1)*stack
    p = rest.copy()
    for k,w in mw.items():
        if w and k in morphs: p = p + w*morphs[k]
    if extra is not None: p = p + extra
    return p
REF0 = shaped(0.0)
sm = c.skin_mats(dO)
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
def measure(posed, ref):
    rl = np.linalg.norm(ref[edges[:,0]]-ref[edges[:,1]],axis=1)
    cl = np.linalg.norm(posed[edges[:,0]]-posed[edges[:,1]],axis=1)
    st = cl/np.maximum(rl,1e-9); out = {}
    for nm,mk in [('virilha',virilha),('perna',legmask),('coxa',coxa),
                  ('joelho',joelho),('canela',canela)]:
        e = mk[edges[:,0]]&mk[edges[:,1]]; a = st[e]
        out[nm] = {'p95':round(float(np.percentile(a,95)),4),
                   'p99':round(float(np.percentile(a,99)),4),
                   'max':round(float(a.max()),4),
                   'n_gt165':int((a>1.65).sum())}
    out['largura_perna_m'] = round(float(posed[legmask,0].max()-posed[legmask,0].min()),3)
    return out
def sstep(a,b,x):
    t = np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)
def bump(y,y0,y1,f=0.06):
    return sstep(y0-f,y0+f,y)*(1-sstep(y1-f,y1+f,y))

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
def aux_widen(auxname,y0,y1,peak,src_prefixes,add_cap=None):
    Wd = dense(J,W); mask = np.zeros(len(rest),bool)
    for side in 'LR':
        ai = cidx[jn.index(f'{auxname}.{side}')]
        src = [cidx[jn.index(n)] for n in jn if n.startswith(src_prefixes)
               and (n.endswith('.'+side) or f'.{side}.' in n)]
        prof = peak*bump(rest[:,1],y0,y1)
        side_m = (rest[:,0]>0) if side=='L' else (rest[:,0]<0)
        sel = side_m & (prof>0.01) & legmask
        add = np.where(sel, np.maximum(prof-Wd[:,ai],0), 0)
        if add_cap: add = np.minimum(add, add_cap*bump(rest[:,1],y0,y1))
        src_tot = Wd[:,src].sum(1)
        frac = np.where(src_tot>1e-6, np.minimum(add/np.maximum(src_tot,1e-9),0.9), 0)
        for s_ in src: Wd[:,s_] *= (1-frac)
        Wd[:,ai] += add; mask |= sel
    Jn,Wn = top4(Wd, mask)
    return Jn,Wn,mask

posed_base = posed_of(J,W,REF0)
res = {'base_P012_stack0': measure(posed_base, REF0)}
print('base', res['base_P012_stack0'], flush=True)
# variantes descartadas/confirmadas (registro)
for lab,args in [('AUXknee_peak030',('AUX-knee',0.55,0.78,0.30,('DEF-thigh','DEF-shin'))),
                 ('AUXknee_peak035_cap015',None),
                 ('AUXknee_peak045',('AUX-knee',0.55,0.78,0.45,('DEF-thigh','DEF-shin'))),
                 ('AUXhip_diag_peak030',('AUX-hip',0.84,1.06,0.30,('DEF-thigh','DEF-ass','DEF-pelvis')))]:
    if args: Jn,Wn,_ = aux_widen(*args)
    else: Jn,Wn,_ = aux_widen('AUX-knee',0.55,0.78,0.35,('DEF-thigh','DEF-shin'),add_cap=0.15)
    res[lab] = measure(posed_of(Jn,Wn,REF0), REF0); print(lab, res[lab]['perna'], res[lab]['joelho'], flush=True)

# morphs autorados
def rotula_delta(amp=0.006):
    drest = np.zeros_like(rest); cens = {}
    for side,sgn in [('L',1),('R',-1)]:
        sel = legmask & (np.sign(rest[:,0])==sgn) & (rest[:,1]>0.58)&(rest[:,1]<0.74)
        cand = np.where(sel)[0]; front = cand[np.argsort(-rest[cand,2])[:30]]
        cen = rest[front].mean(0); cens[side] = [round(float(v),4) for v in cen]
        d = np.linalg.norm((rest-cen)*np.array([1.4,1.0,0.6]),axis=1)
        g = np.exp(-(d/0.045)**2)
        drest[:,2] += amp*g; drest[:,0] += sgn*amp*0.25*g
    return drest, cens
def legfix_delta(y0=0.82,y1=1.04,iters=2,lam=0.3,cap_mm=8.0):
    ax = np.abs(rest[:,0])
    maskw = bump(rest[:,1],y0,y1,0.04)*sstep(0.025,0.055,ax)*(1-sstep(0.16,0.21,ax))
    maskw = maskw*np.where(legmask,1.0,0.0)
    p = posed_base.copy()
    for _ in range(iters):
        avg = An@p; p = p + (lam*maskw)[:,None]*(avg-p)
    Amat = np.einsum('nk,nkij->nij',W,sm[J][:,:,:3,:3])
    drest = np.linalg.solve(Amat,(p-posed_base)[:,:,None])[:,:,0]
    n = np.linalg.norm(drest,axis=1,keepdims=True)
    drest = drest*np.minimum(1,(cap_mm/1000)/np.maximum(n,1e-9))
    drest = drest*maskw[:,None]
    for _ in range(2):
        avg = An@drest; drest = drest + 0.5*maskw[:,None]*(avg-drest)
    return drest, maskw
dr_rot, cens = rotula_delta()
dr_leg, leg_maskw = legfix_delta()

# final: AUX-knee peak0,35 + rotula dose1 (legfix dose0 no print principal)
Jn,Wn,aux_mask = aux_widen('AUX-knee',0.55,0.78,0.35,('DEF-thigh','DEF-shin'))
for lab,stack,extra in [('P4_stack0_rotula1_legfix0',0.0,dr_rot),
                        ('P4_stack05_rotula1_legfix0',0.5,dr_rot),
                        ('P4_stack1_rotula1_legfix0',1.0,dr_rot),
                        ('P4_stack0_rotula0_legfix0',0.0,None),
                        ('P4_stack0_rotula1_legfix1',0.0,dr_rot+dr_leg)]:
    ref = shaped(stack, extra); posed = posed_of(Jn,Wn,ref)
    res[lab+'_gate'] = measure(posed, ref)
    res[lab+'_refOriginal'] = measure(posed, shaped(stack))
    print(lab, 'gate perna', res[lab+'_gate']['perna'], 'virilha', res[lab+'_gate']['virilha'],
          'joelho', res[lab+'_gate']['joelho'], flush=True)
posed_final = posed_of(Jn,Wn,shaped(0.0,dr_rot))
disp = np.linalg.norm(posed_final-posed_base,axis=1)*1000
res['disp_mm'] = {'perna_mediana':round(float(np.median(disp[legmask])),1),
    'perna_p95':round(float(np.percentile(disp[legmask],95)),1),
    'perna_max':round(float(disp.max()),1),
    'mascara_aux_verts':int(aux_mask.sum()),
    'mascara_aux_disp_p95':round(float(np.percentile(disp[aux_mask],95)),1),
    'peito_max':round(float(disp[breast].max()),3),
    'fora_perna_max':round(float(disp[~legmask].max()),3)}
res['rotula_centros_rest'] = cens
g = res['P4_stack0_rotula1_legfix0_gate']
res['portoes'] = {'virilha_max_lt3':bool(g['virilha']['max']<3),
    'perna_p99_le1.65_gate':bool(g['perna']['p99']<=1.65),
    'perna_p99_le1.65_refOriginal':bool(res['P4_stack0_rotula1_legfix0_refOriginal']['perna']['p99']<=1.65),
    'nenhuma_aresta_perna_gt6':bool(g['perna']['max']<=6),
    'peito_disp0':bool(res['disp_mm']['peito_max']==0.0)}
print('disp',res['disp_mm'],'portoes',res['portoes'],flush=True)

# GLB: pesos AUX + 2 morphs novos (targetNames/weights estendidos)
prim['attributes']['JOINTS_0'] = append_accessor(c.js,c.bin,Jn.astype(np.uint16),'VEC4')
prim['attributes']['WEIGHTS_0'] = append_accessor(c.js,c.bin,Wn.astype(np.float32),'VEC4')
for nm,dr in [('protoPerna_rotula',dr_rot),('protoPerna_legfix',dr_leg)]:
    assert nm not in names_t
    prim['targets'].append({'POSITION': append_accessor(c.js,c.bin,dr.astype(np.float32),'VEC3')})
    names_t.append(nm)
m['extras']['targetNames'] = names_t
if 'weights' in m:
    m['weights'] = list(m['weights']) + [0.0,0.0]
save_glb('proj/cage_perna_p4.glb',c.js,c.bin)
sha = hashlib.sha256(open('proj/cage_perna_p4.glb','rb').read()).hexdigest()
res['glb'] = 'proj/cage_perna_p4.glb'; res['glb_sha256'] = sha
res['morphs_novos'] = ['protoPerna_rotula','protoPerna_legfix']
json.dump(res,open('out/metricas.json','w'),indent=1,ensure_ascii=False)
print('saved',sha)
