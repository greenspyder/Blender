#!/usr/bin/env python3
"""Perna titjob v2: P3 eixo certo + costura media sobre aplicacao P0-P2.
Base preferencial cage_perna_p012.glb 92fb3573 (sem empilhar GLBs de
prioridade/W). P3 = dict depoisO1 + rotacao DEF-thigh em torno do eixo
longitudinal da pelve (coluna Z do pai ORG-spine no mundo, aducao
horizontal com quadril fletido ~77deg), variantes 5/10deg, dose Lucas.
GLB derivado so acrescenta 2 morphs (normal da costura; rotula+canela)
ao p012; pesos/peito/bico/vestido intocados. H16 perfeito, pre-tL."""
import copy, hashlib, json
import numpy as np
from glblib import Cage, save_glb, acc_data, append_accessor
from harness import Sim
from base_v import mwV

sim = Sim('proj/cage_perna_p012.glb')
dO = json.load(open('proj/dicts/depoisO1.json'))
rest, idx = sim.rest, sim.idx
jn = sim.c.joint_names
prim = sim.prim; names = prim['_names']
morphs = {names[i]: acc_data(sim.c.js, sim.c.bin, t['POSITION']).astype(float)
          for i, t in enumerate(prim['targets'])}
STACK = ['protoD_groin','protoG_thigh','protoH_thigh2','protoI_thigh3',
         'protoJ_thigh4','protoM_thigh6a','protoQ_thighslim',
         'protoR_groinread','protoS_thighpose']
def shaped(stack):
    mw = mwV()
    for k in STACK: mw[k] = mw.get(k, 1) * stack
    p = rest.copy()
    for k, w in mw.items():
        if w and k in morphs: p = p + w * morphs[k]
    return p
REF = {s: shaped(s) for s in (0.0, 0.5, 1.0)}
J, W = sim.joints, sim.weights
dom = J[np.arange(len(rest)), np.argmax(W, axis=1)]
domname = np.array([jn[j] for j in dom])
LEG = [j for j in jn if j.startswith(('DEF-thigh','DEF-shin','DEF-foot',
                                      'DEF-toe','DEF-ass','DEF-pelvis'))]
legmask = np.array([d in LEG for d in domname])
# mascara perna da aplicacao (dom original) p/ comparar p99 publicado:
virilha = (rest[:,1] > .95) & (rest[:,1] < 1.12) & (np.abs(rest[:,0]) < .12)
tri = idx.reshape(-1, 3)
edges = np.unique(np.sort(np.vstack([tri[:,[0,1]], tri[:,[1,2]],
                                     tri[:,[2,0]]]), axis=1), axis=0)

def measure(d, stack=0.0):
    ref = REF[stack]; sm = sim.c.skin_mats(d)
    ph = np.concatenate([ref, np.ones((len(ref), 1))], axis=1)
    posed = np.einsum('nk,nkij,nj->ni', W, sm[J], ph)[:, :3]
    rl = np.linalg.norm(ref[edges[:,0]] - ref[edges[:,1]], axis=1)
    cl = np.linalg.norm(posed[edges[:,0]] - posed[edges[:,1]], axis=1)
    st = cl / np.maximum(rl, 1e-9)
    def reg(m):
        em = m[edges[:,0]] & m[edges[:,1]]; a = st[em]
        return {'p99': round(float(np.percentile(a, 99)), 3),
                'max': round(float(a.max()), 3)}
    out = {'virilha': reg(virilha), 'perna': reg(legmask),
           'largura_perna_m': round(float(posed[legmask,0].max()
                                          - posed[legmask,0].min()), 3)}
    for s in 'LR':
        hip = sim.joint_pos(d, f'DEF-thigh.{s}')
        knee = sim.joint_pos(d, f'DEF-shin.{s}')
        ank = sim.joint_pos(d, f'DEF-foot.{s}')
        dd = (knee - hip); dd /= np.linalg.norm(dd)
        sd = (ank - knee); sd /= np.linalg.norm(sd)
        out[s] = {'joelho': np.round(knee, 3).tolist(),
                  'tornozelo': np.round(ank, 3).tolist(),
                  'abd_desde_baixo_deg': round(float(np.degrees(
                      np.arccos(np.clip(-dd[1], -1, 1)))), 1),
                  'desvio_sagital_deg': round(float(np.degrees(
                      np.arcsin(np.clip(abs(dd[0]), -1, 1)))), 1),
                  'flexao_joelho_deg': round(float(np.degrees(
                      np.arccos(np.clip(dd @ sd, -1, 1)))), 1)}
    return out

def qmul(a, b):
    x1,y1,z1,w1 = a; x2,y2,z2,w2 = b
    return np.array([w1*x2+x1*w2+y1*z2-z1*y2, w1*y2-x1*z2+y1*w2+z1*x2,
                     w1*z2+x1*y2-y1*x2+z1*w2, w1*w2-x1*x2-y1*y2-z1*z2])
def axis_q(axis, deg):
    a = np.array(axis, float); a /= np.linalg.norm(a)
    t = np.deg2rad(deg) / 2
    return np.array([*a * np.sin(t), np.cos(t)])

glob = sim.c.global_mats(dO)
ni = sim.c.name2node['DEF-thigh.L']; pi = sim.c.parent[ni]
Rp = glob[pi][:3, :3]          # pai ORG-spine no mundo (dict depoisO1)
eixo_long = Rp[:, 2]           # longitudinal da pelve (anti-coluna)
eixo_ap = Rp[:, 1]             # antero-posterior da pelve
print('pai', sim.c.nodes[pi].get('name'), 'eixo_long', np.round(eixo_long,3),
      'eixo_ap', np.round(eixo_ap,3), flush=True)

def world_rot(d, side, axis_world, deg):
    n_ = sim.c.name2node[f'DEF-thigh.{side}']
    Rp_ = glob[sim.c.parent[n_]][:3, :3]
    ap = Rp_.T @ np.array(axis_world, float)   # eixo no espaco do pai
    q = np.array(d[f'DEF-thigh.{side}']['rot'], float)
    d[f'DEF-thigh.{side}']['rot'] = qmul(axis_q(ap, deg), q).tolist()

def variant(axis, deg):
    d = copy.deepcopy(dO)
    for s, sgn in (('L', 1), ('R', -1)):
        world_rot(d, s, axis, sgn * deg)
    return d

res = {'base_glb': 'proj/cage_perna_p012.glb',
       'base_glb_sha256': '92fb357367d6ae4250862702e88d8ce4af02954e606dd432a57cfdd9c3cee20b',
       'eixo_longitudinal_pelve_mundo': np.round(eixo_long, 4).tolist(),
       'eixo_ap_pelve_mundo': np.round(eixo_ap, 4).tolist(),
       'nota_p99': 'legmask por dom do p012 (p99 base 1,645); aplicacao '
                   'publicou 1,656 com dom original - mesma malha'}
res['base_stack0'] = measure(dO, 0.0)
res['base_stack05'] = measure(dO, 0.5)
res['base_stack1'] = measure(dO, 1.0)
# candidatos de eixo (stack0) - rejeitados registrados
dirs = {}
for s in 'LR':
    hip = sim.joint_pos(dO, f'DEF-thigh.{s}')
    knee = sim.joint_pos(dO, f'DEF-shin.{s}')
    dirs[s] = (knee - hip) / np.linalg.norm(knee - hip)
cand = {}
for lab, ax, deg in [('mundoZ_-5', [0,0,1], -5), ('pelveAP_+5', eixo_ap, 5),
                     ('pelveAP_-5', eixo_ap, -5),
                     ('longitudinal_+5', eixo_long, 5),
                     ('longitudinal_+10', eixo_long, 10)]:
    cand[lab] = measure(variant(ax, deg), 0.0)
# swing p/ plano sagital (eixo por lado)
d = copy.deepcopy(dO)
for s, sgn in (('L', 1), ('R', 1)):
    proj = np.array([0, dirs[s][1], dirs[s][2]])
    ax = np.cross(dirs[s], proj / np.linalg.norm(proj))
    world_rot(d, s, ax, sgn * 5)
cand['swing_sagital_5'] = measure(d, 0.0)
# eixo local antigo (reproducao do rejeitado)
for deg in (5, 10):
    d = copy.deepcopy(dO)
    for s, sgn in (('L', 1), ('R', -1)):
        q = np.array(d[f'DEF-thigh.{s}']['rot'], float)
        d[f'DEF-thigh.{s}']['rot'] = qmul(q, axis_q([0,0,1], -sgn*deg)).tolist()
    cand[f'localZ_antigo_-{deg}'] = measure(d, 0.0)
res['candidatos_eixo_stack0'] = cand
for lab, m in cand.items():
    print(lab, 'larg', m['largura_perna_m'], 'vir', m['virilha'],
          'perna', m['perna'], 'joelhoL', m['L']['joelho'],
          'tornozL', m['L']['tornozelo'], flush=True)
# variantes P3 entregues (dicts) x stack
for deg in (5, 10):
    d = variant(eixo_long, deg)
    json.dump(d, open(f'proj/dicts/depoisO1_p3long{deg}.json', 'w'))
    for stack, lab in ((0.0,'stack0'), (0.5,'stack05'), (1.0,'stack1')):
        res[f'P3long{deg}_{lab}'] = measure(d, stack)
    print(f'P3long{deg}', res[f'P3long{deg}_stack0'], flush=True)

# ---- morphs costura (normal) + joelho/canela sobre o p012 ----
mw0 = mwV()
for k in STACK: mw0[k] = 0
p_base, sm = sim.posed(dO, mw0)
nor = acc_data(sim.c.js, sim.c.bin, prim['attributes']['NORMAL']).astype(float)
A = np.einsum('nk,nkij->nij', W, sm[J][:, :, :3, :3])
pn = np.einsum('nij,nj->ni', A, nor)
pn /= np.maximum(np.linalg.norm(pn, axis=1, keepdims=True), 1e-9)
def vnorm(P):
    nn = np.zeros_like(P)
    fn = np.cross(P[tri[:,1]]-P[tri[:,0]], P[tri[:,2]]-P[tri[:,0]])
    for k in range(3): np.add.at(nn, tri[:,k], fn)
    return nn / np.maximum(np.linalg.norm(nn, axis=1, keepdims=True), 1e-12)
gn = vnorm(p_base)
# suaviza normal geometrica na vizinhanca (2 iter)
adj = [[] for _ in range(len(rest))]
for a, b, cc in tri:
    adj[a] += [b, cc]; adj[b] += [a, cc]; adj[cc] += [a, b]
adj = [sorted(set(a)) for a in adj]
gns = gn.copy()
for _ in range(2):
    new = gns.copy()
    for i in range(len(rest)):
        if adj[i]: new[i] = 0.5*gns[i] + 0.5*gns[adj[i]].mean(0)
    gns = new / np.maximum(np.linalg.norm(new, axis=1, keepdims=True), 1e-12)
groin_mask = (np.abs(rest[:,0]) < 0.09) & (rest[:,1] > 0.88) & (rest[:,1] < 1.16)
feather = np.clip(1 - np.abs(rest[:,0]) / 0.09, 0, 1)
feather = feather * feather * (3 - 2 * feather)
feather *= np.clip((rest[:,1]-0.88)/0.04, 0, 1) * np.clip((1.16-rest[:,1])/0.04, 0, 1)
desired = pn + (0.75 * feather)[:, None] * (gns - pn)
desired /= np.maximum(np.linalg.norm(desired, axis=1, keepdims=True), 1e-12)
dn_posed = (desired - pn) * groin_mask[:, None]
dn_rest = np.linalg.solve(np.transpose(A, (0,2,1)), dn_posed[:, :, None])[:, :, 0]
Ldir = np.array([0.4, 0.8, 0.45]); Ldir /= np.linalg.norm(Ldir)
res['costura_normal'] = {
    'verts_mascara': int(groin_mask.sum()),
    'shade_proxy_antes': round(float((pn[groin_mask] @ Ldir).mean()), 3),
    'shade_proxy_depois': round(float((desired[groin_mask] @ Ldir).mean()), 3),
    'agree_face_antes': round(float(np.einsum('ij,ij->i',
        pn[tri].mean(1)/np.maximum(np.linalg.norm(pn[tri].mean(1),axis=1,keepdims=True),1e-9),
        vnorm(p_base)[tri].mean(1)/np.maximum(np.linalg.norm(vnorm(p_base)[tri].mean(1),axis=1,keepdims=True),1e-9)
        )[(np.abs(rest[tri].mean(1)[:,0])<0.06)&(rest[tri].mean(1)[:,1]>0.9)&(rest[tri].mean(1)[:,1]<1.15)].mean()), 3)}
print('costura', res['costura_normal'], flush=True)

# rotula 6mm + canela 5mm (P4/P5 parcial, dose Lucas via render)
delta = np.zeros_like(p_base)
shinmask = np.array([d.startswith('DEF-shin') for d in domname])
for side, sgn in (('L', 1), ('R', -1)):
    knee = sim.joint_pos(dO, f'DEF-shin.{side}')
    ank = sim.joint_pos(dO, f'DEF-foot.{side}')
    front = np.array([sgn*0.45, 0.05, 1.0]); front /= np.linalg.norm(front)
    pat = knee + front * 0.045
    dp = np.linalg.norm(p_base - pat, axis=1)
    delta += front[None,:] * (0.006*np.exp(-0.5*(dp/0.035)**2))[:, None]
    calf_c = knee + (ank - knee) * 0.32 + np.array([sgn*0.01, 0.01, -0.045])
    back = np.array([sgn*0.25, 0.1, -1.0]); back /= np.linalg.norm(back)
    dc = np.linalg.norm(p_base - calf_c, axis=1)
    delta += back[None,:] * (0.005*np.exp(-0.5*(dc/0.055)**2))[:, None] \
        * shinmask[:, None]
delta[~legmask] = 0
print('knee/calf disp max mm', round(float(np.linalg.norm(delta,axis=1).max()*1000),2))
dr = np.linalg.solve(A, delta[:, :, None])[:, :, 0]
dn2 = vnorm(p_base + delta) - vnorm(p_base)
dn2_rest = np.linalg.solve(np.transpose(A, (0,2,1)), dn2[:, :, None])[:, :, 0]

c = Cage('proj/cage_perna_p012.glb')
for ni_, name, pi_, prim2, m2 in c.meshes():
    if name == 'body.011': break
names2 = m2['extras']['targetNames']
for nm, dpos, dnor in [('protoPerna_seamnormal', np.zeros_like(dr), dn_rest),
                       ('protoPerna_v2knee', dr, dn2_rest)]:
    ai = append_accessor(c.js, c.bin, dpos.astype(np.float32), 'VEC3')
    ni2 = append_accessor(c.js, c.bin, dnor.astype(np.float32), 'VEC3')
    prim2['targets'].append({'POSITION': ai, 'NORMAL': ni2})
    names2.append(nm)
save_glb('proj/cage_perna_v2.glb', c.js, c.bin)
sha = hashlib.sha256(open('proj/cage_perna_v2.glb','rb').read()).hexdigest()
res['glb_v2'] = 'proj/cage_perna_v2.glb'; res['glb_v2_sha256'] = sha
res['portoes_P3long5_stack0'] = {
    'virilha_max_lt3': bool(res['P3long5_stack0']['virilha']['max'] < 3),
    'perna_p99_le1.65': bool(res['P3long5_stack0']['perna']['p99'] <= 1.65),
    'largura_menor_que_base': bool(res['P3long5_stack0']['largura_perna_m']
                                   < res['base_stack0']['largura_perna_m'])}
json.dump(res, open('out/metricas.json', 'w'), indent=1, ensure_ascii=False)
print('saved', sha, res['portoes_P3long5_stack0'])
