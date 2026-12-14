#!/usr/bin/env python3
"""Perna titjob aplicacao v6: estreitar pose/pes virados alem F10.
Base v5 fechada (61900c21): F10 largura1,024 quad-11,04/quad75tor fecha
pe+0,0046 p99 1,621/1,616 peito0; tornozelo puro satura. Delta v6:
(1) P3long 12,5/15 -- construcao identificada: rotacao Z espaco-do-pai
DEF-thigh.L +N / .R -N sobre depoisO1 (build confere reproducao 5/10) --
com comp quadril e quad75tor RE-SOLVIDAS p/ alvo pe_y_min base;
(2) yaw pes virados: rotacao Y MUNDIAL de DEF-foot espelhada (L -yaw,
R +yaw; preserva y rigido, contato medido) sobre F10/F12,5/F15 quad75tor,
e yaw de canela (DEF-shin) como contraste. Dose Lucas NAO presumida
(P3/cauda/via/Q34 stack/Q35 rotula-legfix abertos); stack0 rotula1
legfix0 canela1 fixos na medicao, cauda 0/0,5/1 medida. H16 disp0
exigido; externos fixos (sem raiz). Portoes max_local: perna p99<=1,65,
virilha max<3, aresta<=6, pe n<0=0. Diamante invariante=pelve."""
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
def qmul(a,b):
    x1,y1,z1,w1=a; x2,y2,z2,w2=b
    return np.array([w1*x2+x1*w2+y1*z2-z1*y2,w1*y2-x1*z2+y1*w2+z1*x2,
                     w1*z2+x1*y2-y1*x2+z1*w2,w1*w2-x1*x2-y1*y2-z1*z2])
def p3long(d, deg):
    """P3long N: Z espaco-do-pai, thigh.L +N, thigh.R -N (identificado v6)."""
    d = copy.deepcopy(d)
    for side, sgn in [('L',1),('R',-1)]:
        th = np.deg2rad(sgn*deg)/2
        qz = np.array([0,0,np.sin(th),np.cos(th)])
        q = qmul(qz, np.array(d[f'DEF-thigh.{side}']['rot'],float))
        d[f'DEF-thigh.{side}']['rot'] = (q/np.linalg.norm(q)).tolist()
    return d
def bone_world(d, bone, axis, deg_L, mirror=True):
    """Rotacao mundial <axis> de <bone>.L/R; mirror: R recebe -deg_L."""
    d = copy.deepcopy(d); g = c.global_mats(d)
    for side in 'LR':
        deg = deg_L if (side=='L' or not mirror) else -deg_L
        th = np.deg2rad(deg); co, si = np.cos(th), np.sin(th)
        if axis=='X': Rd = np.array([[1,0,0],[0,co,-si],[0,si,co]],float)
        elif axis=='Y': Rd = np.array([[co,0,si],[0,1,0],[-si,0,co]],float)
        else: Rd = np.array([[co,-si,0],[si,co,0],[0,0,1]],float)
        nm = f'{bone}.{side}'; node = c.name2node[nm]
        Rp = g[c.parent[node]][:3,:3]
        q = mat2q(Rp.T @ Rd @ Rp @ quat_mat(d[nm]['rot']))
        d[nm]['rot'] = (q/np.linalg.norm(q)).tolist()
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
    g = c.global_mats(d)
    for side in 'LR':
        out[f'juntas_{side}'] = {}
        for nm,bone in [('quadril','DEF-thigh'),('joelho','DEF-shin'),
                        ('tornozelo','DEF-foot'),('dedo','DEF-toe')]:
            out[f'juntas_{side}'][nm] = [round(float(v),3) for v in
                g[c.name2node[f'{bone}.{side}']][:3,3]]
        a = np.array(out[f'juntas_{side}']['tornozelo'])
        t = np.array(out[f'juntas_{side}']['dedo'])
        out[f'pitch_pe_{side}_deg'] = round(float(np.degrees(np.arctan2(
            t[1]-a[1], np.hypot(t[0]-a[0],t[2]-a[2])))),1)
        # yaw p/ fora positivo: L atan2(+dx,dz), R atan2(-dx,dz)
        sgn = 1 if side=='L' else -1
        out[f'yaw_pe_fora_{side}_deg'] = round(float(np.degrees(
            np.arctan2(sgn*(t[0]-a[0]), t[2]-a[2]))),1)
    out['pitch_pe_deg'] = out['pitch_pe_L_deg']
    out['joelho_y_L'] = out['juntas_L']['joelho'][1]
    cen = virilha & (np.abs(p[:,0])<0.01)
    out['verts_centro_absx_lt10mm_virilha'] = int(cen.sum())
    return out

base = json.load(open('proj/dicts/depoisO1.json'))
refs = {ca: shaped(ca) for ca in (0.0, 0.5, 1.0)}
p_base = posed(refs[0.0], base); ALVO = float(p_base[pe,1].min())
res = {'alvo_pe_y_min_m': round(ALVO,4),
       'glb_p5_sha256': hashlib.sha256(open('proj/cage_perna_p5.glb','rb').read()).hexdigest(),
       'nota': 'stack0 rotula1 legfix0 canela1; doses P3/cauda/via/Q34/Q35 Lucas nao presumidas; render cauda0',
       'base_v5': 'aplicacao v5 RELATORIO 61900c21 MANIFESTO f06594a0 folha f2ef4531; decisao v6 RELATORIO 62378685 folha 51f5641b'}
# conferencia construcao P3long reproduz dicts pinados 5/10
res['p3long_construcao'] = {}
for deg in (5.0, 10.0):
    mine = p3long(base, deg)
    pin = json.load(open(f'proj/dicts/depoisO1_p3long{int(deg)}.json'))
    md = max(float(np.abs(np.array(mine[f'DEF-thigh.{s}']['rot']) -
             np.array(pin[f'DEF-thigh.{s}']['rot'])).max()) for s in 'LR')
    res['p3long_construcao'][f'F{int(deg)}_max_quat_diff_vs_pinado'] = md
    print('p3long reproduz F', deg, 'max_quat_diff', md, flush=True)
res['P5base_cauda0'] = measure(refs[0.0], p_base, base)

def solve_deg(fn, alvo, lo=-30.0, hi=30.0):
    best = None
    for sgn in (-1, 1):
        prev_deg = 0.0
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
            prev_deg = deg
    return best

def register(lab, dd, d_sem, extra, dict_name=None):
    for ca in (0.0, 0.5, 1.0):
        p = posed(refs[ca], dd)
        key = lab if ca == 0.0 else f'{lab}_cauda{ca:g}'
        res[key] = measure(refs[ca], p, dd); res[key].update(extra)
        res[key]['cauda'] = ca
        res[key]['disp_peito_vs_sem_mm'] = round(float(
            np.linalg.norm(p[breast]-posed(refs[ca],d_sem)[breast],axis=1).max()*1000),3)
    if dict_name:
        out_fn = f'proj/dicts/{dict_name}.json'
        json.dump(dd, open(out_fn,'w'))
        res[lab]['dict'] = out_fn
        res[lab]['dict_sha256'] = hashlib.sha256(open(out_fn,'rb').read()).hexdigest()
    v = res[lab]
    print(lab, 'larg', v['largura_perna_m'], 'pe_y', v['pe_y_min'], 'n<0', v['pe_n_y_lt0'],
          'p99', v['perna']['p99'], 'max', v['perna']['max'], 'margem', v['margem_p99'],
          'virilha_max', v['virilha']['max'], 'joelho_y', v['joelho_y_L'],
          'pitch', v['pitch_pe_deg'], 'yawL/R', v['yaw_pe_fora_L_deg'], v['yaw_pe_fora_R_deg'],
          'centro', v['verts_centro_absx_lt10mm_virilha'],
          'peito_mm', v['disp_peito_vs_sem_mm'], extra, flush=True)

for dose, deg_p3 in [('F10',10.0),('F125',12.5),('F15',15.0)]:
    d0 = p3long(base, deg_p3)
    ref0 = refs[0.0]
    pe_min = lambda d: float(posed(ref0, d)[pe,1].min())
    res[f'{dose}_curva_quadril'] = [[dg, round(pe_min(bone_world(d0,'DEF-thigh','X',float(dg),mirror=False)),4)]
                                    for dg in range(-20,1,4)]
    deg_quad = solve_deg(lambda dg: pe_min(bone_world(d0,'DEF-thigh','X',dg,mirror=False)), ALVO)
    quad75 = round(deg_quad*0.75,2) if deg_quad is not None else None
    deg_tor_q75 = None
    if quad75 is not None:
        dq = bone_world(d0,'DEF-thigh','X',quad75,mirror=False)
        deg_tor_q75 = solve_deg(lambda dg: pe_min(bone_world(dq,'DEF-foot','X',dg,mirror=False)), ALVO)
    d_quad = bone_world(d0,'DEF-thigh','X',deg_quad,mirror=False) if deg_quad is not None else None
    d_q75 = (bone_world(bone_world(d0,'DEF-thigh','X',quad75,mirror=False),
             'DEF-foot','X',deg_tor_q75,mirror=False)
             if (quad75 is not None and deg_tor_q75 is not None) else None)
    register(f'{dose}_sem', d0, d0, {'p3long_deg':deg_p3},
             f'depoisO1_p3long{str(deg_p3).replace(".","_")}' if dose!='F10' else None)
    if d_quad is not None:
        register(f'{dose}_quad', d_quad, d0,
                 {'p3long_deg':deg_p3,'deg_quadril':deg_quad,'atinge_alvo':True},
                 f'depoisO1_p3long{str(deg_p3).replace(".","_")}_quad' if dose!='F10' else None)
    else:
        res[f'{dose}_quad'] = {'atinge_alvo':False,'p3long_deg':deg_p3}
        print(dose,'quad NAO ATINGE', flush=True)
    if d_q75 is not None:
        register(f'{dose}_quad75tor', d_q75, d0,
                 {'p3long_deg':deg_p3,'deg_quadril':quad75,'deg_tornozelo':deg_tor_q75,'atinge_alvo':True},
                 f'depoisO1_p3long{str(deg_p3).replace(".","_")}_quad75tor' if dose!='F10' else None)
        # yaw tornozelo (pes virados) sobre quad75tor: L -yaw / R +yaw
        for yaw in (10.0, 20.0):
            dy_ = bone_world(d_q75,'DEF-foot','Y',-yaw,mirror=True)
            register(f'{dose}_quad75tor_yaw{int(yaw)}', dy_, d0,
                     {'p3long_deg':deg_p3,'deg_quadril':quad75,'deg_tornozelo':deg_tor_q75,
                      'yaw_tornozelo_deg':yaw,'atinge_alvo':True},
                     f'depoisO1_p3long{str(deg_p3).replace(".","_")}_quad75tor_yaw{int(yaw)}')
        # contraste yaw canela 10 (gira shin+pe, joelho torce)
        dc = bone_world(d_q75,'DEF-shin','Y',-10.0,mirror=True)
        register(f'{dose}_quad75tor_canelayaw10', dc, d0,
                 {'p3long_deg':deg_p3,'yaw_canela_deg':10.0,'atinge_alvo':True},
                 f'depoisO1_p3long{str(deg_p3).replace(".","_")}_quad75tor_canelayaw10')
    else:
        res[f'{dose}_quad75tor'] = {'atinge_alvo':False,'p3long_deg':deg_p3,
                                    'deg_quadril75':quad75,'deg_tornozelo':deg_tor_q75}
        print(dose,'quad75tor NAO ATINGE tor=',deg_tor_q75, flush=True)
    # quad90tor: fracao maior no quadril p/ tornozelo nao saturar (F125 q75
    # exigiu tor -22,66 pitch+6; F15 q75 nao atinge) + yaw sobre ele
    if dose in ('F125','F15') and deg_quad is not None:
        quad90 = round(deg_quad*0.90,2)
        dq9 = bone_world(d0,'DEF-thigh','X',quad90,mirror=False)
        deg_tor_q90 = solve_deg(lambda dg: pe_min(bone_world(dq9,'DEF-foot','X',dg,mirror=False)), ALVO)
        if deg_tor_q90 is not None:
            d_q90 = bone_world(dq9,'DEF-foot','X',deg_tor_q90,mirror=False)
            tag = str(deg_p3).replace('.','_')
            register(f'{dose}_quad90tor', d_q90, d0,
                     {'p3long_deg':deg_p3,'deg_quadril':quad90,'deg_tornozelo':deg_tor_q90,'atinge_alvo':True},
                     f'depoisO1_p3long{tag}_quad90tor')
            for yaw in (10.0, 20.0):
                register(f'{dose}_quad90tor_yaw{int(yaw)}',
                         bone_world(d_q90,'DEF-foot','Y',-yaw,mirror=True), d0,
                         {'p3long_deg':deg_p3,'deg_quadril':quad90,'deg_tornozelo':deg_tor_q90,
                          'yaw_tornozelo_deg':yaw,'atinge_alvo':True},
                         f'depoisO1_p3long{tag}_quad90tor_yaw{int(yaw)}')
        else:
            res[f'{dose}_quad90tor'] = {'atinge_alvo':False,'p3long_deg':deg_p3,'deg_quadril90':quad90}
            print(dose,'quad90tor NAO ATINGE', flush=True)

res['portoes'] = {lab:{'perna_p99_le165':v['perna']['p99']<=1.65,
                       'virilha_max_lt3':v['virilha']['max']<3,
                       'nenhuma_aresta_perna_gt6':v['perna']['max']<=6,
                       'pe_sem_penetrar':v['pe_n_y_lt0']==0,
                       'peito_disp0':v.get('disp_peito_vs_sem_mm',0)==0}
                  for lab,v in res.items() if isinstance(v,dict) and 'perna' in v}
json.dump(res, open('out/metricas.json','w'), indent=1, ensure_ascii=False)
print(json.dumps(res['portoes'],indent=1))
