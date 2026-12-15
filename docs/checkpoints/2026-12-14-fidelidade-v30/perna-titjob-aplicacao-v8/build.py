#!/usr/bin/env python3
"""Perna titjob v8: refino rotulado em torno F10 hip50 canela+tor2eq yaw20 + controles matriz. Base v7 fechada REL 2f8407c1 MAN 409c5c19(406) ckpt a3f9d8a8 decisao fd8dbbe2 semcasaco f9bbde25 perfil bf843c0c. V7: largura yaw20 F5 1,010 F10 0,934 F12,5 0,895 F15 0,855 teto yaw<=25 joelho F10 hip50 canela+tor2eq+yaw20 0,349 -33mm pitch-7,4 largura0,934 p99 1,6124 unica via baixar sem perder contato/portoes; centro nao empilhar. V8 varre hip25/37,5/50/62,5/75 tor2eq, P3 7,5/8,75/10/11,25/12,5 hip50 tor2eq, yaw15/20/25, pitch alvo -12/-9,7/-7,4/-5, cauda0,5/1 so medida; controles quad90tor yaw20. Doses Lucas NAO presumidas P3/yaw/fracao/cauda Q34/Q35; stack0 rotula1 legfix0 canela1 cauda0 render; H16 disp0; portoes max_local p99<=1,65 virilha<3 pe n<0=0 peito0."""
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
def shaped(cauda=0.0, groin=1.0):
    mw = mwV(groin=groin)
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
REF = shaped()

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
    d = copy.deepcopy(d)
    for side, sgn in [('L',1),('R',-1)]:
        th = np.deg2rad(sgn*deg)/2
        qz = np.array([0,0,np.sin(th),np.cos(th)])
        q = qmul(qz, np.array(d[f'DEF-thigh.{side}']['rot'],float))
        d[f'DEF-thigh.{side}']['rot'] = (q/np.linalg.norm(q)).tolist()
    return d
def bone_world(d, bone, axis, deg_L, mirror=True):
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
def pitch_deg(d):
    g = c.global_mats(d)
    a = g[c.name2node['DEF-foot.L']][:3,3]; t = g[c.name2node['DEF-toe.L']][:3,3]
    return float(np.degrees(np.arctan2(t[1]-a[1], np.hypot(t[0]-a[0],t[2]-a[2]))))
_rl_cache = {}
def measure(ref, p, d):
    if id(ref) not in _rl_cache:
        _rl_cache[id(ref)] = np.linalg.norm(ref[edges[:,0]]-ref[edges[:,1]], axis=1)
    rl = _rl_cache[id(ref)]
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
        sgn = 1 if side=='L' else -1
        out[f'yaw_pe_fora_{side}_deg'] = round(float(np.degrees(
            np.arctan2(sgn*(t[0]-a[0]), t[2]-a[2]))),1)
    out['pitch_pe_deg'] = out['pitch_pe_L_deg']
    out['joelho_y_L'] = out['juntas_L']['joelho'][1]
    cen = virilha & (np.abs(p[:,0])<0.01)
    out['verts_centro_absx_lt10mm_virilha'] = int(cen.sum())
    # diamante: faixa x dos verts virilha proximos do centro na altura da virilha
    out['virilha_x_span_m'] = round(float(p[virilha,0].max()-p[virilha,0].min()),3)
    return out

base = json.load(open('proj/dicts/depoisO1.json'))
p_base = posed(REF, base); ALVO = float(p_base[pe,1].min())
res = {'alvo_pe_y_min_m': round(ALVO,4),
       'glb_p5_sha256': hashlib.sha256(open('proj/cage_perna_p5.glb','rb').read()).hexdigest(),
       'nota': 'stack0 rotula1 legfix0 canela1 cauda0 groin1 salvo varredura; doses Lucas nao presumidas',
       'base_v7': 'REL 2f8407c1808bd816b8a5a825f5e868fc93c5a999ba050b73522bf78dbdb80ac7 MAN 409c5c19815aec4d4b1eeab82d3b0f6fc489fa6f7c15b8a9862f560e4aeb69c7 406 ckpt a3f9d8a87e1b04747930752a7360da323b3d7d9a962faddcd8f8402752ef6c1a decisao fd8dbbe292167e55e1114e3e5ab749616edc8c66058f0203abda4e79b551af03 semcasaco f9bbde25d6798e080fc2ce6881f07625e244aadccae09d120d6a4334fe7a21d9 perfil bf843c0cd29b1dec33f0f632847ea29bafabbb9ebb02978ee73639f3d3f52339'}
res['P5base'] = measure(REF, p_base, base)
Jpe, Wpe, REFpe = J[pe], W[pe], REF[pe]
_uj = np.unique(Jpe); _remap = {int(j):i for i,j in enumerate(_uj)}
Jpe_r = np.vectorize(_remap.get)(Jpe)
PHpe = np.concatenate([REFpe, np.ones((len(REFpe),1))], axis=1)
def pe_min(d):
    glob = c.global_mats(d)
    sm = np.stack([glob[c.joints[k]] @ c.ibm[k] for k in _uj])
    return float(np.einsum('nk,nkij,nj->ni', Wpe, sm[Jpe_r], PHpe)[:,1].min())

def solve_deg(fn, alvo):
    best = None
    for sgn in (-1, 1):
        prev_deg = 0.0
        for step in range(1, 41):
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

_sem_cache = {}
def register(lab, dd, d_sem, extra, dict_name=None, ref=None):
    ref = REF if ref is None else ref
    p = posed(ref, dd)
    res[lab] = measure(ref, p, dd); res[lab].update(extra)
    key = (id(ref), id(d_sem))
    if key not in _sem_cache: _sem_cache[key] = posed(ref, d_sem)[breast]
    res[lab]['disp_peito_vs_sem_mm'] = round(float(
        np.linalg.norm(p[breast]-_sem_cache[key],axis=1).max()*1000),3)
    if dict_name:
        out_fn = f'proj/dicts/{dict_name}.json'
        json.dump(dd, open(out_fn,'w'))
        res[lab]['dict'] = out_fn
        res[lab]['dict_sha256'] = hashlib.sha256(open(out_fn,'rb').read()).hexdigest()
    v = res[lab]
    print(lab, 'larg', v['largura_perna_m'], 'pe_y', v['pe_y_min'], 'n<0', v['pe_n_y_lt0'],
          'p99', v['perna']['p99'], 'max', v['perna']['max'], 'margem', v['margem_p99'],
          'vir_max', v['virilha']['max'], 'joelho_y', v['joelho_y_L'],
          'pitch', v['pitch_pe_deg'], 'yawL/R', v['yaw_pe_fora_L_deg'], v['yaw_pe_fora_R_deg'],
          'centro', v['verts_centro_absx_lt10mm_virilha'],
          'peito_mm', v['disp_peito_vs_sem_mm'], extra, flush=True)
    return dd

def comp_quad90(d0):
    deg_quad = solve_deg(lambda dg: pe_min(bone_world(d0,'DEF-thigh','X',dg,mirror=False)), ALVO)
    quad90 = round(deg_quad*0.90,2)
    dq = bone_world(d0,'DEF-thigh','X',quad90,mirror=False)
    deg_tor = solve_deg(lambda dg: pe_min(bone_world(dq,'DEF-foot','X',dg,mirror=False)), ALVO)
    d = bone_world(dq,'DEF-foot','X',deg_tor,mirror=False) if deg_tor is not None else None
    return d, deg_quad, quad90, deg_tor


def tor2eq(d0, f, pitch_alvo=-7.4):
    """hip f (fracao do deg_quad total) + canela s + tornozelo a:
    pe_min=ALVO E pitch=pitch_alvo. Retorna (d, hip, s, a, scan) ou
    (None, hip, None, None, scan) se pitch alvo fora do alcance."""
    deg_quad = solve_deg(lambda dg: pe_min(bone_world(d0,'DEF-thigh','X',dg,mirror=False)), ALVO)
    hip = round(deg_quad*f,2)
    dh = bone_world(d0,'DEF-thigh','X',hip,mirror=False) if hip else copy.deepcopy(d0)
    def solve_ankle(s):
        ds = bone_world(dh,'DEF-shin','X',s,mirror=False)
        fn = lambda dg: pe_min(bone_world(ds,'DEF-foot','X',dg,mirror=False))
        if fn(0.0) >= ALVO: return ds, 0.0
        if fn(-40.0) < ALVO: return ds, None
        lo, hi = -40.0, 0.0
        for _ in range(14):
            mid = (lo+hi)/2
            if fn(mid) >= ALVO: lo = mid
            else: hi = mid
        return ds, round(lo,2)
    scan = []
    for s in range(-30, 31, 5):
        ds, a = solve_ankle(float(s))
        if a is not None:
            scan.append((float(s), a, round(pitch_deg(bone_world(ds,'DEF-foot','X',a,mirror=False)),1)))
    sol = None
    for (s1,a1,p1),(s2,a2,p2) in zip(scan, scan[1:]):
        if (p1-pitch_alvo)*(p2-pitch_alvo) <= 0 and p1 != p2:
            lo, hi, pp1 = s1, s2, p1
            for _ in range(12):
                mid = (lo+hi)/2
                ds, a = solve_ankle(mid)
                if a is None: break
                pm = pitch_deg(bone_world(ds,'DEF-foot','X',a,mirror=False))
                if (pm-pitch_alvo)*(pp1-pitch_alvo) <= 0: hi = mid
                else: lo, pp1 = mid, pm
            s_sol = round((lo+hi)/2,2)
            ds, a = solve_ankle(s_sol)
            if a is not None: sol = (s_sol, a)
            break
    if sol is None:
        return None, hip, None, None, scan
    s_sol, a_sol = sol
    d = bone_world(bone_world(dh,'DEF-shin','X',s_sol,mirror=False),
                   'DEF-foot','X',a_sol,mirror=False)
    return d, hip, s_sol, a_sol, scan

def reg_tor2eq(lab, deg_p3, f, yaw=20.0, pitch_alvo=-7.4, dict_name=None):
    d0 = p3long(base, deg_p3)
    d, hip, s, a, scan = tor2eq(d0, f, pitch_alvo)
    res[lab+'_scan_pitch'] = scan
    print(lab, 'scan s/a/pitch', scan, flush=True)
    if d is None:
        res[lab] = {'atinge_alvo': False, 'p3long_deg': deg_p3,
                    'fracao_quadril': f, 'deg_quadril': hip,
                    'pitch_alvo': pitch_alvo, 'yaw_tornozelo_deg': yaw}
        print(lab, 'tor2eq SEM solucao pitch', pitch_alvo, flush=True)
        return None
    dy = bone_world(d,'DEF-foot','Y',-yaw,mirror=True) if yaw else d
    register(lab, dy, d0,
             {'p3long_deg':deg_p3,'fracao_quadril':f,'deg_quadril':hip,
              'deg_canela':s,'deg_tornozelo':a,'pitch_alvo':pitch_alvo,
              'yaw_tornozelo_deg':yaw,'atinge_alvo':True},
             dict_name)
    return dy

# ---- controles matriz quad90tor yaw20 (v7: 1,010/0,934/0,895/0,855) ----
for dose, deg_p3 in [('F5',5.0),('F10',10.0),('F125',12.5),('F15',15.0)]:
    d0 = p3long(base, deg_p3)
    d_q90, deg_quad, quad90, deg_tor = comp_quad90(d0)
    tag = str(deg_p3).replace('.','_')
    register(f'{dose}_quad90tor_yaw20', bone_world(d_q90,'DEF-foot','Y',-20.0,mirror=True), d0,
             {'p3long_deg':deg_p3,'deg_quadril_total':deg_quad,'deg_quadril90':quad90,
              'deg_tornozelo':deg_tor,'yaw_tornozelo_deg':20.0,'atinge_alvo':True,
              'papel':'controle matriz v7'},
             f'depoisO1_p3long{tag}_quad90tor_yaw20_v8')
# controle yaw0 candidato-via (separar yaw do refino)
d0_10 = p3long(base, 10.0)
d_q90_10, _, q90_10, tor_10 = comp_quad90(d0_10)
register('F10_quad90tor_yaw0', d_q90_10, d0_10,
         {'p3long_deg':10.0,'deg_quadril90':q90_10,'deg_tornozelo':tor_10,
          'yaw_tornozelo_deg':0.0,'atinge_alvo':True,'papel':'controle yaw0'},
         'depoisO1_p3long10_0_quad90tor_v8')

# ---- candidato central + yaw15/25 (teto <=25 v7) ----
cand = reg_tor2eq('F10_hip50_tor2eq_yaw20', 10.0, 0.5, 20.0, -7.4,
                  'depoisO1_p3long10_0_hip50canelator2eq_yaw20_v8')
reg_tor2eq('F10_hip50_tor2eq_yaw15', 10.0, 0.5, 15.0, -7.4,
           'depoisO1_p3long10_0_hip50canelator2eq_yaw15_v8')
reg_tor2eq('F10_hip50_tor2eq_yaw25', 10.0, 0.5, 25.0, -7.4,
           'depoisO1_p3long10_0_hip50canelator2eq_yaw25_v8')

# ---- fracao quadril em torno de 50 (tor2eq pitch-7,4 yaw20) ----
for f in (0.25, 0.375, 0.625, 0.75):
    lab = f'F10_hip{int(f*1000)//10 if f*100==int(f*100) else str(f*100).replace(".","_")}_tor2eq_yaw20'
    # rotulos estaveis: hip25 hip37_5 hip62_5 hip75
    lab = 'F10_hip' + str(f*100).replace('.0','').replace('.','_') + '_tor2eq_yaw20'
    dname = 'depoisO1_p3long10_0_hip' + str(f*100).replace('.0','').replace('.','_') + 'canelator2eq_yaw20_v8'
    reg_tor2eq(lab, 10.0, f, 20.0, -7.4, dname)

# ---- P3long em torno de 10 (hip50 tor2eq yaw20) ----
for deg_p3 in (7.5, 8.75, 11.25, 12.5):
    lab = 'F' + str(deg_p3).replace('.0','').replace('.','_') + '_hip50_tor2eq_yaw20'
    dname = 'depoisO1_p3long' + str(deg_p3).replace('.','_') + '_hip50canelator2eq_yaw20_v8'
    reg_tor2eq(lab, deg_p3, 0.5, 20.0, -7.4, dname)

# ---- pitch alvo sensibilidade (F10 hip50 yaw20; -9,7=quad90, -7,4=candidato) ----
for pa in (-12.0, -9.7, -5.0):
    lab = 'F10_hip50_tor2eq_yaw20_pitch' + str(abs(pa)).replace('.0','').replace('.','_')
    dname = 'depoisO1_p3long10_0_hip50canelator2eq_yaw20_pitch' + str(abs(pa)).replace('.','_') + '_v8'
    reg_tor2eq(lab, 10.0, 0.5, 20.0, pa, dname)

# ---- cauda sensibilidade SO medida sobre candidato (Q pendente, nao render presumido) ----
if cand is not None:
    for ca in (0.5, 1.0):
        register(f'F10_hip50_tor2eq_yaw20_cauda{str(ca).replace(".","_")}', cand, d0_10,
                 {'p3long_deg':10.0,'fracao_quadril':0.5,'yaw_tornozelo_deg':20.0,
                  'cauda':ca,'nota':'sensibilidade cauda so medida; dose Lucas nao presumida'},
                 ref=shaped(cauda=ca))

res['portoes'] = {lab:{'perna_p99_le165':v['perna']['p99']<=1.65,
                       'virilha_max_lt3':v['virilha']['max']<3,
                       'nenhuma_aresta_perna_gt6':v['perna']['max']<=6,
                       'pe_sem_penetrar':v['pe_n_y_lt0']==0,
                       'peito_disp0':v.get('disp_peito_vs_sem_mm',0)==0}
                  for lab,v in res.items() if isinstance(v,dict) and 'perna' in v}
json.dump(res, open('out/metricas.json','w'), indent=1, ensure_ascii=False)
print(json.dumps(res['portoes'],indent=1))
