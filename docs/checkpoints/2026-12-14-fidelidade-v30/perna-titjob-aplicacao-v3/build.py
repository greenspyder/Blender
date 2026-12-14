#!/usr/bin/env python3
"""P5 perna titjob v3 sobre GLB P4 verificado (02add5e8...).
Sonda: canela rest max 110mm (y0,50) vs coxa 190mm, tornozelo 52-56mm;
stretch canela/pe ja ok (p99 1,451/1,236) - defeito e FORMA (canela fina,
tubo sem contraste tornozelo), nao stretch. Cauda da coxa: arestas piores
posterior-medial y0,92-0,96 x+-0,05 z-0,065 (dobra atras da virilha).
Aplicado: (1) morph protoPerna_canela expansao radial autorada amp0,16
y0,30-0,56 (profundidade x1,15, vies posterior 4mm) + taper tornozelo
-8% y0,06-0,20; (2) morph protoPerna_coxacauda corretivo-smooth posado
mascara posterior (y0,84-1,04, z<-0,01, |x|0,01-0,17, cap10mm) +
restauracao de volume radial +3% na mascara (delta-mush: smooth perde
volume); (3) AUX-knee extra +0,05 y0,50-0,84 (joelho p99/max melhora).
Descartados medidos: transferencia peso cauda->ass/pelvis (p99 1,67-2,03,
virilha max ate 5,11); corretivo cauda sem restauracao (gate p99 1,658
reabre, refForma max 2,819); AUX extra >=0,08 ou faixa estreita (canela
piora); canela amp0,28 (disp 22,9mm, canela max gate 1,645).
Metricas: gate = ref inclui morphs de forma+corretivos na dose;
refForma = ref inclui forma (canela/rotula) mas NAO corretivos
(legfix/coxacauda) - isola o efeito do corretivo sem penalizar forma.
Doses rotula/legfix/stack/canela/cauda medidas comparaveis, nao presumidas.
Pe virado = pose (P3 eixo, frente viva, nao empilhar); forma do pe sob
sapato nao le - tornozelo e a transicao legivel. H16/pre-tL/vestido: peito 0."""
import hashlib, json
import numpy as np
from scipy import sparse
from glblib import Cage, save_glb, acc_data, append_accessor
from base_v import sim, dO, mwV

rest, idx = sim.rest, sim.idx
c = Cage('proj/cage_perna_p4.glb')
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
def shaped(stack=0.0, rotula=1.0, legfix=0.0, extra=None):
    mw = mwV()
    for k in STACK: mw[k] = mw.get(k,1)*stack
    mw['protoPerna_rotula'] = rotula; mw['protoPerna_legfix'] = legfix
    p = rest.copy()
    for k,w in mw.items():
        if w and k in morphs: p = p + w*morphs[k]
    if extra is not None: p = p + extra
    return p
sm = c.skin_mats(dO)
dom0 = sim.joints[np.arange(len(rest)), np.argmax(sim.weights,axis=1)]
domname0 = np.array([jn[j] for j in dom0])
LEG = ('DEF-thigh','DEF-shin','DEF-foot','DEF-toe','DEF-ass','DEF-pelvis')
legmask = np.array([d.startswith(LEG) for d in domname0])
virilha = (rest[:,1]>.95)&(rest[:,1]<1.12)&(np.abs(rest[:,0])<.12)
joelho = (rest[:,1]>.52)&(rest[:,1]<.80)&legmask
canela = np.array([d.startswith('DEF-shin') for d in domname0])
coxa = np.array([d.startswith('DEF-thigh') for d in domname0])
pe = np.array([d.startswith(('DEF-foot','DEF-toe')) for d in domname0])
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
                  ('joelho',joelho),('canela',canela),('pe',pe)]:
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
def aux_extra(addpeak,y0,y1):
    Wd = dense(J,W); mask = np.zeros(len(rest),bool)
    for side in 'LR':
        ai = cidx[jn.index(f'AUX-knee.{side}')]
        src = [cidx[jn.index(n)] for n in jn if n.startswith(('DEF-thigh','DEF-shin'))
               and (n.endswith('.'+side) or f'.{side}.' in n)]
        prof = addpeak*bump(rest[:,1],y0,y1)
        side_m = (rest[:,0]>0) if side=='L' else (rest[:,0]<0)
        sel = side_m & (prof>0.005) & legmask
        add = np.where(sel,prof,0); src_tot = Wd[:,src].sum(1)
        frac = np.where(src_tot>1e-6, np.minimum(add/np.maximum(src_tot,1e-9),0.9), 0)
        for s_ in src: Wd[:,s_] *= (1-frac)
        Wd[:,ai] += add; mask |= sel
    return top4(Wd, mask)

REF0 = shaped(); posed_base = posed_of(J,W,REF0)
res = {'P4_base_stack0_rotula1_legfix0_gate': measure(posed_base, REF0)}
print('P4 base', res['P4_base_stack0_rotula1_legfix0_gate'], flush=True)

def calf_delta(amp=0.16, ankle=-0.08):
    d = np.zeros_like(rest)
    for sgn in (1,-1):
        cx, cz = sgn*0.082, -0.008
        prof = amp*bump(rest[:,1],0.30,0.56,0.10) + ankle*bump(rest[:,1],0.06,0.20,0.05)
        sel = canela & (np.sign(rest[:,0])==sgn)
        d[sel,0] = (rest[sel,0]-cx)*prof[sel]
        d[sel,2] = (rest[sel,2]-cz)*prof[sel]*1.15
        post = sel & (rest[:,2]<cz)
        d[post,2] -= 0.004*bump(rest[post,1],0.34,0.54,0.08)
    mw = np.where(canela,1.0,0.0)*bump(rest[:,1],0.04,0.62,0.05)
    for _ in range(2):
        avg = An@d; d = d + 0.5*mw[:,None]*(avg-d)
    return d*mw[:,None]
def cauda_delta(iters=3, lam=0.35, cap_mm=10.0, exp=0.03):
    ax = np.abs(rest[:,0])
    maskw = bump(rest[:,1],0.84,1.04,0.04)*(1-sstep(-0.01,0.05,rest[:,2])) \
        * sstep(0.01,0.04,ax)*(1-sstep(0.13,0.17,ax))*np.where(legmask,1.0,0.0)
    p = posed_base.copy()
    for _ in range(iters):
        avg = An@p; p = p + (lam*maskw)[:,None]*(avg-p)
    Amat = np.einsum('nk,nkij->nij',W,sm[J][:,:,:3,:3])
    drest = np.linalg.solve(Amat,(p-posed_base)[:,:,None])[:,:,0]
    n = np.linalg.norm(drest,axis=1,keepdims=True)
    drest = drest*np.minimum(1,(cap_mm/1000)/np.maximum(n,1e-9)); drest = drest*maskw[:,None]
    for _ in range(2):
        avg = An@drest; drest = drest + 0.5*maskw[:,None]*(avg-drest)
    expand = np.zeros_like(rest); cenx = np.sign(rest[:,0])*0.08
    expand[:,0] = (rest[:,0]-cenx)*exp*maskw
    expand[:,2] = (rest[:,2]+0.02)*exp*maskw
    expand[:,1] = (rest[:,1]-0.94)*exp*0.5*maskw
    return drest + expand, drest

dr_calf = calf_delta(); dr_cauda, dr_cauda_puro = cauda_delta()
Jn,Wn = aux_extra(0.05,0.50,0.84)
# descartados (registro numerico)
res['descartado_cauda_sem_restauracao_gate'] = measure(
    posed_of(J,W,shaped(extra=dr_calf+dr_cauda_puro)), shaped(extra=dr_calf+dr_cauda_puro))
res['descartado_canela_amp028_gate'] = measure(
    posed_of(Jn,Wn,shaped(extra=calf_delta(0.28)+dr_cauda)), shaped(extra=calf_delta(0.28)+dr_cauda))
VARIANTS = [
 ('P5_principal_canela1_cauda1_rotula1_legfix0_stack0', dr_calf+dr_cauda, {}),
 ('P5_canela0_cauda1', dr_cauda, {}),
 ('P5_canela1_cauda0', dr_calf, {}),
 ('P5_canela1_cauda05', dr_calf+0.5*dr_cauda, {}),
 ('P5_principal_legfix1', dr_calf+dr_cauda, {'legfix':1.0}),
 ('P5_principal_rotula0', dr_calf+dr_cauda, {'rotula':0.0}),
 ('P5_principal_stack05', dr_calf+dr_cauda, {'stack':0.5}),
 ('P5_principal_stack1', dr_calf+dr_cauda, {'stack':1.0}),
]
for lab,extra,kw in VARIANTS:
    ref = shaped(extra=extra, **kw)
    refF = shaped(extra=dr_calf, **{k:v for k,v in kw.items() if k=='stack'})
    res[lab+'_gate'] = measure(posed_of(Jn,Wn,ref), ref)
    res[lab+'_refForma'] = measure(posed_of(Jn,Wn,ref), refF)
    print(lab,'gate perna',res[lab+'_gate']['perna'],'virilha',res[lab+'_gate']['virilha'],
          'coxa',res[lab+'_gate']['coxa'],'joelho',res[lab+'_gate']['joelho'],
          'canela',res[lab+'_gate']['canela'],flush=True)
posed_final = posed_of(Jn,Wn,shaped(extra=dr_calf+dr_cauda))
disp = np.linalg.norm(posed_final-posed_base,axis=1)*1000
res['disp_mm'] = {'perna_p95':round(float(np.percentile(disp[legmask],95)),1),
    'perna_max':round(float(disp[legmask].max()),1),
    'canela_morph_max':round(float(np.linalg.norm(dr_calf,axis=1).max()*1000),1),
    'cauda_morph_max':round(float(np.linalg.norm(dr_cauda,axis=1).max()*1000),1),
    'peito_max':round(float(disp[breast].max()),3),
    'fora_perna_max':round(float(disp[~legmask].max()),3)}
# largura canela posada por banda (forma)
shinL = np.array([d.startswith('DEF-shin.L') for d in domname0])
res['canela_ext_bandas_L'] = {}
for lab,p in [('P4',posed_base),('P5',posed_final)]:
    res['canela_ext_bandas_L'][lab] = {
        str(y0): [round(float(v),3) for v in
                  (p[shinL&(rest[:,1]>=y0)&(rest[:,1]<y0+0.05)].max(0)
                   -p[shinL&(rest[:,1]>=y0)&(rest[:,1]<y0+0.05)].min(0))]
        for y0 in (0.15,0.35,0.45,0.50)}
g = res['P5_principal_canela1_cauda1_rotula1_legfix0_stack0_gate']
res['portoes'] = {'virilha_max_lt3_gate':bool(g['virilha']['max']<3),
    'perna_p99_le1.65_gate':bool(g['perna']['p99']<=1.65),
    'margem_p99':round(1.65-g['perna']['p99'],4),
    'nenhuma_aresta_perna_gt6_gate':bool(g['perna']['max']<=6),
    'peito_disp0':bool(res['disp_mm']['peito_max']==0.0)}
res['receita_fusao_P3'] = (
 'P3 (perna-titjob-v2, viva, sem RELATORIO ao fechar P5; hashes observados em '
 'out/fontes.json) mexe no EIXO/pose do quadril; P5 mexe em pesos AUX-knee '
 'extra + morphs canela/coxacauda sobre o GLB P4. Fusao: aplicar eixo P3 '
 'sobre o GLB P5 (nao empilhar GLBs), re-medir max_local gate+refForma '
 'ANTES de declarar portao (margem P5 0,0027), re-renderizar sem roupa '
 'V30 lado a lado; doses rotula/legfix/stack/canela/cauda re-julgadas no '
 'print fundido. Se P3 mudar largura/pose, canela amp e cauda mascara '
 'podem precisar re-dose - nao presumir.')
print('disp',res['disp_mm'],'portoes',res['portoes'],flush=True)

prim['attributes']['JOINTS_0'] = append_accessor(c.js,c.bin,Jn.astype(np.uint16),'VEC4')
prim['attributes']['WEIGHTS_0'] = append_accessor(c.js,c.bin,Wn.astype(np.float32),'VEC4')
for nm,dr in [('protoPerna_canela',dr_calf),('protoPerna_coxacauda',dr_cauda)]:
    assert nm not in names_t
    prim['targets'].append({'POSITION': append_accessor(c.js,c.bin,dr.astype(np.float32),'VEC3')})
    names_t.append(nm)
m['extras']['targetNames'] = names_t
if 'weights' in m:
    m['weights'] = list(m['weights']) + [0.0,0.0]
save_glb('proj/cage_perna_p5.glb',c.js,c.bin)
sha = hashlib.sha256(open('proj/cage_perna_p5.glb','rb').read()).hexdigest()
res['glb'] = 'proj/cage_perna_p5.glb'; res['glb_sha256'] = sha
res['morphs_novos'] = ['protoPerna_canela','protoPerna_coxacauda']
json.dump(res,open('out/metricas.json','w'),indent=1,ensure_ascii=False)
print('saved',sha)
