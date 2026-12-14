#!/usr/bin/env python3
"""P6-preparo perna titjob v4: comparacao cauda0/0,5/1 (render) + receita de
fusao P3long5/10 x P5 medida numericamente (sem empilhar GLB, sem render da
fusao: a frente fusao P3+P4 estava viva ao nascer a v4, nao duplicar).
GLB = P5 pinado 6151b589... (morphs canela/coxacauda + AUX-knee extra ja
dentro); P3 = dict depoisO1_p3long5/10 da v2 fechada (so DEF-thigh difere).
gate = ref inclui morphs na dose; refForma = ref sem coxacauda (isola cauda).
stack0 rotula1 legfix0 canela1 em tudo (Q34 stack / Q35 rotula-legfix abertos,
nao presumidos; legfix1/stack reabrem portao na base P5 - v3). Peito disp
contra base cauda1 tem de ser 0,0mm (H16 fechado, nao iterar)."""
import hashlib, json
import numpy as np
from scipy.spatial import cKDTree
from glblib import Cage, acc_data
from base_v import sim, mwV

rest, idx = sim.rest, sim.idx
def load_cage(path):
    c = Cage(path)
    for ni, name, pi, prim, m in c.meshes():
        if name == 'body.011': break
    J = acc_data(c.js, c.bin, prim['attributes']['JOINTS_0']).astype(np.int64)
    W = acc_data(c.js, c.bin, prim['attributes']['WEIGHTS_0']).astype(float)
    names_t = m['extras']['targetNames']
    morphs = {names_t[i]: acc_data(c.js, c.bin, t['POSITION']).astype(float)
              for i, t in enumerate(prim['targets'])}
    return c, J, W, morphs
c5, J5, W5, morphs5 = load_cage('proj/cage_perna_p5.glb')
c4, J4, W4, morphs4 = load_cage('proj/cage_perna_p4.glb')
jn = c5.joint_names
STACK = ['protoD_groin','protoG_thigh','protoH_thigh2','protoI_thigh3','protoJ_thigh4',
         'protoM_thigh6a','protoQ_thighslim','protoR_groinread','protoS_thighpose']
def shaped(morphs, cauda=1.0, canela=1.0, rotula=1.0, legfix=0.0, stack=0.0):
    mw = mwV()
    for k in STACK: mw[k] = mw.get(k, 1) * stack
    mw.update({'protoPerna_rotula': rotula, 'protoPerna_legfix': legfix,
               'protoPerna_canela': canela, 'protoPerna_coxacauda': cauda})
    p = rest.copy()
    for k, w in mw.items():
        if w and k in morphs: p = p + w * morphs[k]
    return p
dom0 = sim.joints[np.arange(len(rest)), np.argmax(sim.weights, axis=1)]
domname0 = np.array([jn[j] for j in dom0])
LEG = ('DEF-thigh','DEF-shin','DEF-foot','DEF-toe','DEF-ass','DEF-pelvis')
legmask = np.array([d.startswith(LEG) for d in domname0])
virilha = (rest[:,1]>.95)&(rest[:,1]<1.12)&(np.abs(rest[:,0])<.12)
joelho = (rest[:,1]>.52)&(rest[:,1]<.80)&legmask
canela_m = np.array([d.startswith('DEF-shin') for d in domname0])
coxa = np.array([d.startswith('DEF-thigh') for d in domname0])
pe = np.array([d.startswith(('DEF-foot','DEF-toe')) for d in domname0])
breast = (rest[:,1]>1.24)&(rest[:,1]<1.48)&(np.abs(rest[:,0])<0.13)
tri = idx.reshape(-1,3)
edges = np.unique(np.sort(np.vstack([tri[:,[0,1]],tri[:,[1,2]],tri[:,[2,0]]]),axis=1),axis=0)
DICTS = {'base': 'proj/dicts/depoisO1.json',
         'p3long5': 'proj/dicts/depoisO1_p3long5.json',
         'p3long10': 'proj/dicts/depoisO1_p3long10.json'}
dicts = {k: json.load(open(v)) for k, v in DICTS.items()}
# P3 so mexe DEF-thigh L/R vs base? (receita/dict, nao GLB empilhado)
diff = {k: sorted(n for n in set(d) | set(dicts['base'])
                  if d.get(n) != dicts['base'].get(n))
        for k, d in dicts.items() if k != 'base'}
def posed_of(c, J, W, ref, d):
    sm = c.skin_mats(d)
    ph = np.concatenate([ref, np.ones((len(ref),1))], axis=1)
    return np.einsum('nk,nkij,nj->ni', W, sm[J], ph)[:, :3]
def measure(posed, ref):
    rl = np.linalg.norm(ref[edges[:,0]]-ref[edges[:,1]], axis=1)
    cl = np.linalg.norm(posed[edges[:,0]]-posed[edges[:,1]], axis=1)
    st = cl/np.maximum(rl, 1e-9); out = {}
    for nm, mk in [('virilha',virilha),('perna',legmask),('coxa',coxa),
                   ('joelho',joelho),('canela',canela_m),('pe',pe)]:
        e = mk[edges[:,0]] & mk[edges[:,1]]; a = st[e]
        out[nm] = {'p95': round(float(np.percentile(a,95)),4),
                   'p99': round(float(np.percentile(a,99)),4),
                   'max': round(float(a.max()),4),
                   'n_gt165': int((a>1.65).sum())}
    out['largura_perna_m'] = round(float(posed[legmask,0].max()-posed[legmask,0].min()),3)
    out['margem_p99'] = round(1.65 - out['perna']['p99'], 4)
    out['pe_y_min'] = round(float(posed[pe,1].min()),3)
    out['perna_y_min'] = round(float(posed[legmask,1].min()),3)
    return out
def juntas(c, d):
    glob = c.global_mats(d); out = {}
    for side in 'LR':
        out[side] = {nm: [round(float(v),3) for v in
                          glob[c.name2node[f'DEF-{bone}.{side}']][:3,3]]
                     for nm, bone in [('quadril','thigh'),('joelho','shin'),
                                      ('tornozelo','foot')]}
    return out
def centro(posed):
    """Diagnostico centro fundido/diamante: vao entre coxas internas por banda
    de y-rest, distancia minima L-R na virilha, verts no centro posado."""
    out = {}
    for y0, y1 in [(0.85,0.95),(0.95,1.05),(1.05,1.12)]:
        band = legmask & (rest[:,1]>=y0) & (rest[:,1]<y1)
        L = posed[band & (rest[:,0]>0.01)]; R = posed[band & (rest[:,0]<-0.01)]
        if len(L) and len(R):
            dmin = float(cKDTree(R).query(L)[0].min())
            out[f'yrest_{y0}_{y1}'] = {
                'interna_L_p5_x': round(float(np.percentile(L[:,0],5)),3),
                'interna_R_p95_x': round(float(np.percentile(R[:,0],95)),3),
                'vao_m': round(float(np.percentile(L[:,0],5)-np.percentile(R[:,0],95)),3),
                'dist_min_LR_m': round(dmin,4),
                'y_mediana': round(float(np.median(np.vstack([L,R])[:,1])),3)}
    cen = virilha & (np.abs(posed[:,0])<0.01)
    out['verts_centro_absx_lt10mm_virilha'] = int(cen.sum())
    if cen.sum():
        out['centro_y_range'] = [round(float(posed[cen,1].min()),3),
                                 round(float(posed[cen,1].max()),3)]
        out['centro_z_range'] = [round(float(posed[cen,2].min()),3),
                                 round(float(posed[cen,2].max()),3)]
    return out
def canela_bandas(posed):
    shinL = np.array([d.startswith('DEF-shin.L') for d in domname0])
    return {str(y0): [round(float(v),3) for v in
                      (posed[shinL&(rest[:,1]>=y0)&(rest[:,1]<y0+0.05)].max(0)
                       - posed[shinL&(rest[:,1]>=y0)&(rest[:,1]<y0+0.05)].min(0))]
            for y0 in (0.15,0.35,0.45,0.50)}

res = {'diff_bones_P3_vs_base': diff,
       'glb_p5_sha256': hashlib.sha256(open('proj/cage_perna_p5.glb','rb').read()).hexdigest(),
       'glb_p4_sha256': hashlib.sha256(open('proj/cage_perna_p4.glb','rb').read()).hexdigest(),
       'dict_sha256': {k: hashlib.sha256(open(v,'rb').read()).hexdigest()
                       for k, v in DICTS.items()}}
ref_forma = shaped(morphs5, cauda=0.0)   # canela1, sem corretivo cauda
posed_base_cauda1 = None
for dname, d in dicts.items():
    for cauda in (0.0, 0.5, 1.0):
        lab = f'P5_{dname}_cauda{cauda:g}'
        ref = shaped(morphs5, cauda=cauda)
        posed = posed_of(c5, J5, W5, ref, d)
        if dname == 'base' and cauda == 1.0: posed_base_cauda1 = posed
        res[lab+'_gate'] = measure(posed, ref)
        res[lab+'_refForma'] = measure(posed, ref_forma)
        res[lab+'_gate']['juntas'] = juntas(c5, d)
        res[lab+'_gate']['centro'] = centro(posed)
        res[lab+'_gate']['canela_ext_bandas_L'] = canela_bandas(posed)
        print(lab, 'perna', res[lab+'_gate']['perna'],
              'virilha', res[lab+'_gate']['virilha'],
              'larg', res[lab+'_gate']['largura_perna_m'],
              'margem', res[lab+'_gate']['margem_p99'],
              'pe_y_min', res[lab+'_gate']['pe_y_min'], flush=True)
# controle P4 x P3 (cruza com a frente fusao P3+P4 viva, sem duplicar render)
ref4 = shaped(morphs4, cauda=0.0, canela=0.0)
for dname, d in dicts.items():
    lab = f'P4controle_{dname}'
    res[lab+'_gate'] = measure(posed_of(c4, J4, W4, ref4, d), ref4)
    print(lab, 'perna', res[lab+'_gate']['perna'],
          'virilha', res[lab+'_gate']['virilha'], flush=True)
# disp peito/fora-perna: cauda e P3 nao podem mexer peito (H16)
disp = {}
for dname, d in dicts.items():
    for cauda in (0.0, 0.5, 1.0):
        posed = posed_of(c5, J5, W5, shaped(morphs5, cauda=cauda), d)
        dd = np.linalg.norm(posed-posed_base_cauda1, axis=1)*1000
        disp[f'P5_{dname}_cauda{cauda:g}_vs_base_cauda1'] = {
            'peito_max_mm': round(float(dd[breast].max()),3),
            'virilha_max_mm': round(float(dd[virilha].max()),1),
            'perna_p95_mm': round(float(np.percentile(dd[legmask],95)),1)}
res['disp_mm'] = disp
res['portoes'] = {lab: {'perna_p99_le165': bool(v['perna']['p99']<=1.65),
                        'virilha_max_lt3': bool(v['virilha']['max']<3),
                        'nenhuma_aresta_perna_gt6': bool(v['perna']['max']<=6)}
                  for lab, v in res.items() if lab.endswith('_gate')}
json.dump(res, open('out/metricas.json','w'), indent=1, ensure_ascii=False)
receita = {
 "estado": "APLICADA na v4 apos fusao P3+P4 fechar 19:07 UTC (RELATORIO 87991536, "
           "manifesto 139 OK+2 estado vivo); render tags D_f5/D_f10 cauda0/0,5/1; dose Lucas",
 "glb": "proj/cage_perna_p5.glb", "glb_sha256": res['glb_p5_sha256'],
 "dicts": {k: {"arquivo": f"proj/dicts/{v.split('/')[-1]}",
               "sha256": res['dict_sha256'][k]} for k, v in DICTS.items()},
 "diff_bones_P3_vs_base": diff,
 "doses_fixadas_na_medicao": {"canela": 1.0, "rotula": 1.0, "legfix": 0.0,
                              "stack": 0.0, "cauda": [0.0, 0.5, 1.0]},
 "render_executado": [
   "bash run_godot.sh import (reimportar; conferir mtime render>.scn>GLB e OUT_DIR v4)",
   "tags D_f5_cauda0/05/1: cage_perna_p5.glb dict=depoisO1_p3long5 canela=1 cauda=0/0.5/1 rotula=1 legdose=0 legstack=0 xdose=0",
   "tags D_f10_cauda0/05/1: idem dict=depoisO1_p3long10",
   "hide somente dress_001*+panties_001*; declarar hidden_n; nunca body_010*",
   "folhas V30 lado a lado (f080 sem equiv. perna inteira; f080close parcial) + perfil + zoom groin",
   "re-medir max_local gate+refForma no print fundido antes de declarar portao"],
 "pendentes": ["Q34 dose stack 0/0,5/1 (stack0 medido; 0,5/1 reabrem na base P5)",
               "Q35 dose rotula/legfix 0x1 (rotula1/legfix0 medidos)",
               "dose cauda 0/0,5/1 e dose P3long5/10: Lucas decide no print"]}
json.dump(receita, open('out/receita_fusao.json','w'), indent=1, ensure_ascii=False)
print('saved out/metricas.json out/receita_fusao.json')
