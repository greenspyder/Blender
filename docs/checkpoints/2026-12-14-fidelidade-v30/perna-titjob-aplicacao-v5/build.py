#!/usr/bin/env python3
"""Perna titjob aplicacao v5: compensacao contato pe F5/F10 sobre fusao
P5+P3 (aplicacao v4 fechada bedd5f64), sem presumir dose P3/cauda/stack/
rotula/legfix (stack0 rotula1 legfix0 canela1 fixados na medicao).
Coordenacao: perna-titjob-v4 contato/diamante VIVA ao nascer a v5 fazendo
raiz/tornozelo/mix sobre P4 + diamante -- NAO duplicada. Delta v5: (1) base
P5 (canela+coxacauda) x cauda0/0,5/1; (2) via nova QUADRIL: pitch mundial X
de DEF-thigh.L/R (levanta perna sem mover tronco/peito, disp0 esperado) e
quad+tor; raiz+tor so como custo de referencia (peito disp>0).
Alvo pe_y_min = base P5 dict depoisO1. Portoes max_local: perna p99<=1,65,
virilha max<3, nenhuma aresta perna>6, pe sem penetrar, peito disp0 nas
vias tor/quad. H16 fechado nao iterado; tL/vestido intocados."""
import copy, hashlib, json
import numpy as np
from glblib import Cage, acc_data, quat_mat
from base_v import sim, mwV

rest, idx = sim.rest, sim.idx
c = Cage('proj/cage_perna_p5.glb')
for ni, name, pi, prim, m in c.meshes():
    if name == 'body.011': break
J = acc_data(c.js, c.bin, prim['attributes']['JOINTS_0']).astype(np.int64)
W = acc_data(c.js, c.bin, prim['attributes']['WEIGHTS_0']).astype(float)
names_t = m['extras']['targetNames']
morphs = {names_t[i]: acc_data(c.js, c.bin, t['POSITION']).astype(float)
          for i, t in enumerate(prim['targets'])}
STACK = ['protoD_groin','protoG_thigh','protoH_thigh2','protoI_thigh3','protoJ_thigh4',
         'protoM_thigh6a','protoQ_thighslim','protoR_groinread','protoS_thighpose']
def shaped(cauda):
    mw = mwV()
    for k in STACK: mw[k] = mw.get(k, 1) * 0.0
    mw.update({'protoPerna_rotula': 1.0, 'protoPerna_legfix': 0.0,
               'protoPerna_canela': 1.0, 'protoPerna_coxacauda': cauda})
    p = rest.copy()
    for k, w in mw.items():
        if w and k in morphs: p = p + w * morphs[k]
    return p
dom0 = sim.joints[np.arange(len(rest)), np.argmax(sim.weights, axis=1)]
domname0 = np.array([c.joint_names[j] for j in dom0])
LEG = ('DEF-thigh','DEF-shin','DEF-foot','DEF-toe','DEF-ass','DEF-pelvis')
legmask = np.array([d.startswith(LEG) for d in domname0])
virilha = (rest[:,1]>.95)&(rest[:,1]<1.12)&(np.abs(rest[:,0])<.12)
coxa = np.array([d.startswith('DEF-thigh') for d in domname0])
joelho = (rest[:,1]>.52)&(rest[:,1]<.80)&legmask
canela_m = np.array([d.startswith('DEF-shin') for d in domname0])
pe = np.array([d.startswith(('DEF-foot','DEF-toe')) for d in domname0])
breast = (rest[:,1]>1.24)&(rest[:,1]<1.48)&(np.abs(rest[:,0])<0.13)
tri = idx.reshape(-1,3)
edges = np.unique(np.sort(np.vstack([tri[:,[0,1]],tri[:,[1,2]],tri[:,[2,0]]]),axis=1),axis=0)

def posed(ref, d):
    sm = c.skin_mats(d)
    ph = np.concatenate([ref, np.ones((len(ref),1))], axis=1)
    return np.einsum('nk,nkij,nj->ni', W, sm[J], ph)[:, :3]
def mat2q(R):
    t = np.trace(R)
    if t > 0:
        s = np.sqrt(t+1)*2
        return np.array([(R[2,1]-R[1,2])/s,(R[0,2]-R[2,0])/s,(R[1,0]-R[0,1])/s,0.25*s])
    i = int(np.argmax(np.diag(R))); j,k = (i+1)%3,(i+2)%3
    s = np.sqrt(1+R[i,i]-R[j,j]-R[k,k])*2; q = np.zeros(4)
    q[i]=0.25*s; q[j]=(R[i,j]+R[j,i])/s; q[k]=(R[i,k]+R[k,i])/s; q[3]=(R[k,j]-R[j,k])/s
    return q
def bone_pitch(d, bone, deg):
    """Pitch mundial X de <bone>.L/R no dict (espaco do pai)."""
    d = copy.deepcopy(d); g = c.global_mats(d); th = np.deg2rad(deg)
    Rd = np.array([[1,0,0],[0,np.cos(th),-np.sin(th)],[0,np.sin(th),np.cos(th)]],float)
    for side in 'LR':
        nm = f'{bone}.{side}'; node = c.name2node[nm]
        Rp = g[c.parent[node]][:3,:3]
        q = mat2q(Rp.T @ Rd @ Rp @ quat_mat(d[nm]['rot']))
        d[nm]['rot'] = (q/np.linalg.norm(q)).tolist()
    return d
def root_lift(d, dy):
    d = copy.deepcopy(d)
    d['root']['pos'][1] += dy; d['MCH-torso.parent']['pos'][1] += dy
    return d
def measure(ref, p, d):
    rl = np.linalg.norm(ref[edges[:,0]]-ref[edges[:,1]], axis=1)
    cl = np.linalg.norm(p[edges[:,0]]-p[edges[:,1]], axis=1)
    st = cl/np.maximum(rl, 1e-9); out = {}
    for nm, mk in [('virilha',virilha),('perna',legmask),('coxa',coxa),
                   ('joelho',joelho),('canela',canela_m)]:
        a = st[mk[edges[:,0]]&mk[edges[:,1]]]
        out[nm] = {'p99':round(float(np.percentile(a,99)),4),
                   'max':round(float(a.max()),4),'n_gt165':int((a>1.65).sum())}
    out['largura_perna_m'] = round(float(p[legmask,0].max()-p[legmask,0].min()),3)
    out['margem_p99'] = round(1.65-out['perna']['p99'],4)
    out['pe_y_min'] = round(float(p[pe,1].min()),4)
    out['pe_n_y_lt0'] = int((p[pe,1]<0).sum())
    sole = pe & (rest[:,1]<0.03)
    out['calcanhar_y_min'] = round(float(p[sole&(rest[:,2]<0),1].min()),4)
    out['dedos_y_min'] = round(float(p[sole&(rest[:,2]>0.08),1].min()),4)
    g = c.global_mats(d); out['juntas_L'] = {}
    for nm,bone in [('quadril','DEF-thigh.L'),('joelho','DEF-shin.L'),
                    ('tornozelo','DEF-foot.L'),('dedo','DEF-toe.L')]:
        out['juntas_L'][nm] = [round(float(v),3) for v in g[c.name2node[bone]][:3,3]]
    a = np.array(out['juntas_L']['tornozelo']); t = np.array(out['juntas_L']['dedo'])
    out['pitch_pe_deg'] = round(float(np.degrees(np.arctan2(t[1]-a[1],
        np.hypot(t[0]-a[0],t[2]-a[2])))),1)
    cen = virilha & (np.abs(p[:,0])<0.01)
    out['verts_centro_absx_lt10mm_virilha'] = int(cen.sum())
    return out

base = json.load(open('proj/dicts/depoisO1.json'))
refs = {ca: shaped(ca) for ca in (0.0, 0.5, 1.0)}
p_base = posed(refs[0.0], base); ALVO = float(p_base[pe,1].min())
res = {'alvo_pe_y_min_m': round(ALVO,4),
       'glb_p5_sha256': hashlib.sha256(open('proj/cage_perna_p5.glb','rb').read()).hexdigest(),
       'nota': 'stack0 rotula1 legfix0 canela1; doses P3/cauda/stack/rotula/legfix Lucas nao presumidas',
       'base_v4': 'aplicacao v4 RELATORIO bedd5f64 MANIFESTO d15263ff folha ddba41d5 metricas 8bc570d8 receita dc3b8ac4 checkpoint 9ed5f5e9',
       'coordenacao': 'perna-titjob-v4 contato/diamante viva (P4 raiz/tor/mix+diamante) nao duplicada; delta v5=P5+cauda+via quadril'}
res['P5base_cauda0'] = measure(refs[0.0], p_base, base)
print('P5base pe_y_min', res['P5base_cauda0']['pe_y_min'], 'p99', res['P5base_cauda0']['perna']['p99'], flush=True)

def solve_deg(fn, alvo, lo=-30.0, hi=30.0):
    """Menor |deg| com fn(deg)>=alvo, varredura+bisseccao nos dois sinais."""
    best = None
    for sgn in (-1, 1):
        prev_deg, prev_v = 0.0, fn(0.0)
        for step in range(1, 31):
            deg = sgn*float(step); v = fn(deg)
            if v >= alvo:
                a, b = prev_deg, deg
                for _ in range(24):
                    mid = (a+b)/2
                    if fn(mid) >= alvo: b = mid
                    else: a = mid
                cand = round(b,2)
                if best is None or abs(cand) < abs(best): best = cand
                break
            prev_deg, prev_v = deg, v
    return best

for dose, fn in [('F5','depoisO1_p3long5'),('F10','depoisO1_p3long10')]:
    d0 = json.load(open(f'proj/dicts/{fn}.json'))
    ref0 = refs[0.0]
    pe_min = lambda d: float(posed(ref0, d)[pe,1].min())
    # curvas (cauda0; cauda conferida depois nas variantes)
    res[f'{dose}_curva_tornozelo'] = [[deg, round(pe_min(bone_pitch(d0,'DEF-foot',float(deg))),4)] for deg in range(-24,1,4)]
    res[f'{dose}_curva_quadril'] = [[deg, round(pe_min(bone_pitch(d0,'DEF-thigh',float(deg))),4)] for deg in range(-16,17,4)]
    deg_tor = solve_deg(lambda dg: pe_min(bone_pitch(d0,'DEF-foot',dg)), ALVO)
    deg_quad = solve_deg(lambda dg: pe_min(bone_pitch(d0,'DEF-thigh',dg)), ALVO)
    # quad+tor: metade do quadril (ou teto) + tornozelo resolve o resto
    quad_half = round(deg_quad/2,2) if deg_quad is not None else None
    deg_tor_qt = None
    if quad_half is not None:
        dq = bone_pitch(d0,'DEF-thigh',quad_half)
        deg_tor_qt = solve_deg(lambda dg: pe_min(bone_pitch(dq,'DEF-foot',dg)), ALVO)
    quad75 = round(deg_quad*0.75,2) if deg_quad is not None else None
    deg_tor_q75 = None
    if quad75 is not None:
        dq = bone_pitch(d0,'DEF-thigh',quad75)
        deg_tor_q75 = solve_deg(lambda dg: pe_min(bone_pitch(dq,'DEF-foot',dg)), ALVO)
    # mix raiz: tornozelo -8 + raiz resto (custo peito, referencia v4-contato)
    dy_mix = ALVO - pe_min(bone_pitch(d0,'DEF-foot',-8.0))
    variantes = [(f'{dose}_sem', d0, {}),
                 (f'{dose}_tor', bone_pitch(d0,'DEF-foot',deg_tor) if deg_tor is not None else None,
                  {'deg_tornozelo':deg_tor,'atinge_alvo':deg_tor is not None}),
                 (f'{dose}_quad', bone_pitch(d0,'DEF-thigh',deg_quad) if deg_quad is not None else None,
                  {'deg_quadril':deg_quad,'atinge_alvo':deg_quad is not None}),
                 (f'{dose}_quadtor', bone_pitch(bone_pitch(d0,'DEF-thigh',quad_half),'DEF-foot',deg_tor_qt)
                  if (quad_half is not None and deg_tor_qt is not None) else None,
                  {'deg_quadril':quad_half,'deg_tornozelo':deg_tor_qt,
                   'atinge_alvo':deg_tor_qt is not None}),
                 (f'{dose}_quad75tor', bone_pitch(bone_pitch(d0,'DEF-thigh',quad75),'DEF-foot',deg_tor_q75)
                  if (quad75 is not None and deg_tor_q75 is not None) else None,
                  {'deg_quadril':quad75,'deg_tornozelo':deg_tor_q75,
                   'atinge_alvo':deg_tor_q75 is not None}),
                 (f'{dose}_mixraiz', root_lift(bone_pitch(d0,'DEF-foot',-8.0),dy_mix),
                  {'dy_raiz_m':round(dy_mix,4),'deg_tornozelo':-8.0,'atinge_alvo':True})]
    p0 = posed(ref0, d0)
    for lab, dd, extra in variantes:
        if dd is None:
            res[lab] = {'atinge_alvo': False, **extra}
            print(lab, 'NAO ATINGE', extra, flush=True); continue
        for ca in (0.0, 0.5, 1.0):
            p = posed(refs[ca], dd)
            key = lab if ca == 0.0 else f'{lab}_cauda{ca:g}'
            res[key] = measure(refs[ca], p, dd); res[key].update(extra)
            res[key]['cauda'] = ca
            res[key]['disp_peito_vs_sem_mm'] = round(float(
                np.linalg.norm(p[breast]-posed(refs[ca],d0)[breast],axis=1).max()*1000),3)
        out_fn = f'proj/dicts/{fn}_{lab.split("_")[1]}.json'
        if lab != f'{dose}_sem':
            json.dump(dd, open(out_fn,'w'))
            res[lab]['dict'] = out_fn
            res[lab]['dict_sha256'] = hashlib.sha256(open(out_fn,'rb').read()).hexdigest()
        print(lab, 'pe_y_min', res[lab]['pe_y_min'], 'n<0', res[lab]['pe_n_y_lt0'],
              'p99', res[lab]['perna']['p99'], 'margem', res[lab]['margem_p99'],
              'virilha_max', res[lab]['virilha']['max'], 'larg', res[lab]['largura_perna_m'],
              'pitch', res[lab]['pitch_pe_deg'], 'peito_disp_mm', res[lab]['disp_peito_vs_sem_mm'],
              extra, flush=True)
res['portoes'] = {lab:{'perna_p99_le165':v['perna']['p99']<=1.65,
                       'virilha_max_lt3':v['virilha']['max']<3,
                       'nenhuma_aresta_perna_gt6':v['perna']['max']<=6,
                       'pe_sem_penetrar':v['pe_n_y_lt0']==0,
                       'peito_disp0':v.get('disp_peito_vs_sem_mm',0)==0}
                  for lab,v in res.items() if isinstance(v,dict) and 'perna' in v}
json.dump(res, open('out/metricas.json','w'), indent=1, ensure_ascii=False)
print(json.dumps(res['portoes'],indent=1))
