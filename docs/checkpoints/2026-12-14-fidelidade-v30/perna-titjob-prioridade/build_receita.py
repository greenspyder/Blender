"""Receita perna P0-P4 (diagnostico f7ff2ae3/RECEITA 0eec8e59):
P0 partilha simetrica linha media virilha; P1 desempilhar morphs
(render legstack, mantem grointopo_a); P2 suavizacao pesos mascarada
perna+virilha 25it + top-4 re-medido; P3 dict estreitar -7deg so
teste medido offline; P4 AUX-knee faixa y.60-.72 + rotula 6mm.
GLB novo = cage_V20_t10 + pesos body.011 + morph rotula. Peito/
bico/vestido intocados (pesos so perna/virilha)."""
import hashlib, json, copy
import numpy as np
from glblib import Cage, save_glb, acc_data, append_accessor
from base_v import sim, dO, mwV

rest, idx = sim.rest, sim.idx
jn = sim.c.joint_names
for ni, name, pi, prim0, m0 in sim.c.meshes():
    if name == 'body.011': break
J = acc_data(sim.c.js, sim.c.bin, prim0['attributes']['JOINTS_0']).astype(np.int64)
W = acc_data(sim.c.js, sim.c.bin, prim0['attributes']['WEIGHTS_0']).astype(float)
names_t = m0['extras']['targetNames']
morphs = {names_t[i]: acc_data(sim.c.js, sim.c.bin, t['POSITION']).astype(float)
          for i, t in enumerate(prim0['targets'])}
sm = sim.c.skin_mats(dO)
dom = J[np.arange(len(rest)), np.argmax(W, axis=1)]
domname = np.array([jn[j] for j in dom])
LEGDEF = [j for j in jn if j.startswith(('DEF-thigh', 'DEF-shin', 'DEF-foot', 'DEF-toe', 'DEF-ass', 'DEF-pelvis'))]
legmask = np.array([d in LEGDEF for d in domname])
virilha = (rest[:, 1] > .95) & (rest[:, 1] < 1.12) & (np.abs(rest[:, 0]) < .12)
midline = (np.abs(rest[:, 0]) < .030) & (rest[:, 1] > .95) & (rest[:, 1] < 1.05)
print('leg verts', int(legmask.sum()), 'virilha', int(virilha.sum()), 'midline', int(midline.sum()))

# denso sobre juntas presentes na perna+virilha
cols = sorted(set(J[legmask | virilha].ravel().tolist()))
cidx = {c: i for i, c in enumerate(cols)}
Wd = np.zeros((len(rest), len(cols)))
for k in range(4):
    m = np.array([j in cidx for j in J[:, k]])
    Wd[np.arange(len(rest))[m], [cidx[j] for j in J[m, k]]] += W[m, k]
# juntas fora de cols (tronco etc) ficam como resto fixo
rest_w = 1.0 - Wd.sum(1)

def mirror_col(c):
    n = jn[c]
    for a, b in (('.L', '.R'), ('.R', '.L')):
        if n.endswith(a) or a + '.' in n:
            mn = n.replace(a, b, 1)
            return cidx.get(jn.index(mn)) if mn in jn else None
    return None

def symmetrize(Wd):
    Wd = Wd.copy()
    for i in np.where(midline)[0]:
        row = Wd[i].copy()
        for ci, c in enumerate(cols):
            mc = mirror_col(c)
            if mc is not None:
                avg = 0.5*(row[ci] + row[mc]); Wd[i, ci] = avg; Wd[i, mc] = avg
    return Wd

# adjacencia
tri = idx.reshape(-1, 3)
adj = [[] for _ in range(len(rest))]
for a, b, c in tri:
    adj[a] += [b, c]; adj[b] += [a, c]; adj[c] += [a, b]
adj = [sorted(set(a)) for a in adj]
mask_smooth = legmask | virilha
aux_cols = [cidx[c] for c in cols if jn[c].startswith('AUX-knee')]
Wd0 = Wd.copy()
Wd_p0 = symmetrize(Wd)
Wd_p2 = Wd_p0.copy()
for it in range(60):
    new = Wd_p2.copy()
    for i in np.where(mask_smooth)[0]:
        nb = adj[i]
        if nb: new[i] = 0.5*Wd_p2[i] + 0.5*Wd_p2[nb].mean(0)
    Wd_p2 = symmetrize(new)
# preserva AUX-knee original (P2) depois alarga (P4)
for ci in aux_cols:
    Wd_p2[:, ci] = Wd0[:, ci]
# P4: AUX-knee faixa y .60-.72
Wd_p4 = Wd_p2.copy()
band = legmask & (rest[:, 1] > .58) & (rest[:, 1] < .74)
g = 0.22*np.exp(-0.5*((rest[:, 1]-0.66)/0.045)**2)
for side in ('L', 'R'):
    aux = [cidx[c] for c in cols if jn[c] == f'AUX-knee.{side}']
    if not aux: continue
    sel = band & (np.sign(rest[:, 0]) == (1 if side == 'L' else -1))
    add = np.maximum(0, g[sel] - Wd_p4[sel, aux[0]])
    scale = (Wd_p4[sel].sum(1) - add) / np.maximum(Wd_p4[sel].sum(1), 1e-9)
    Wd_p4[sel] *= scale[:, None]; Wd_p4[sel, aux[0]] += add
Wd_p4 = symmetrize(Wd_p4)

def top4(Wd):
    Jn = np.zeros((len(rest), 4), dtype=np.int64); Wn = np.zeros((len(rest), 4))
    for i in range(len(rest)):
        # candidatos: denso + originais fora de cols
        cand = [(Wd[i, ci], cols[ci]) for ci in np.where(Wd[i] > 1e-6)[0]]
        cand += [(W[i, k], J[i, k]) for k in range(4) if J[i, k] not in cidx and W[i, k] > 1e-6]
        cand.sort(reverse=True); cand = cand[:4]
        s = sum(c[0] for c in cand) or 1.0
        for k, (w, j) in enumerate(cand):
            Jn[i, k] = j; Wn[i, k] = w/s
    return Jn, Wn

def shaped(stack=1.0):
    mw = mwV(); leg_stack = ['protoD_groin', 'protoG_thigh', 'protoH_thigh2', 'protoI_thigh3',
                             'protoJ_thigh4', 'protoM_thigh6a', 'protoQ_thighslim',
                             'protoR_groinread', 'protoS_thighpose']
    for k in leg_stack: mw[k] = mw.get(k, 1)*stack
    p = rest.copy()
    for k, w in mw.items():
        if w and k in morphs: p = p + w*morphs[k]
    return p

edges = np.unique(np.sort(np.vstack([tri[:, [0, 1]], tri[:, [1, 2]], tri[:, [2, 0]]]), axis=1), axis=0)
def measure(Jn, Wn, stack=1.0, sm_=None, lab=''):
    ref = shaped(stack)
    ph = np.concatenate([ref, np.ones((len(ref), 1))], axis=1)
    posed = np.einsum('nk,nkij,nj->ni', Wn, (sm_ if sm_ is not None else sm)[Jn], ph)[:, :3]
    rl = np.linalg.norm(ref[edges[:, 0]]-ref[edges[:, 1]], axis=1)
    cl = np.linalg.norm(posed[edges[:, 0]]-posed[edges[:, 1]], axis=1)
    st = cl/np.maximum(rl, 1e-9)
    def reg(mask):
        m = mask[edges[:, 0]] & mask[edges[:, 1]]; a = st[m]
        return {'p99': round(float(np.percentile(a, 99)), 3), 'max': round(float(a.max()), 3)}
    r = {'virilha': reg(virilha), 'perna': reg(legmask),
         'largura_perna_m': round(float(posed[legmask, 0].max()-posed[legmask, 0].min()), 3)}
    print(lab, r, flush=True); return r

res = {}
res['base_stack1'] = measure(J, W, 1.0, lab='base stack1')
res['base_stack0_P1'] = measure(J, W, 0.0, lab='base stack0 (P1 so)')
for lab, Wd_ in (('P0', Wd_p0), ('P0P2', Wd_p2), ('P0P2P4', Wd_p4)):
    Jn, Wn = top4(Wd_)
    res[f'{lab}_stack1'] = measure(Jn, Wn, 1.0, lab=f'{lab} stack1')
    res[f'{lab}_stack0'] = measure(Jn, Wn, 0.0, lab=f'{lab} stack0 (P1)')
    res[f'{lab}_stack05'] = measure(Jn, Wn, 0.5, lab=f'{lab} stack0.5')

# P3 dict estreitar teste: rotacao local z -7deg DEF-thigh espelhada
def quat_mul(a, b):
    x1, y1, z1, w1 = a; x2, y2, z2, w2 = b
    return [w1*x2+x1*w2+y1*z2-z1*y2, w1*y2-x1*z2+y1*w2+z1*x2,
            w1*z2+x1*y2-y1*x2+z1*w2, w1*w2-x1*x2-y1*y2-z1*z2]
Jn, Wn = top4(Wd_p4)
for deg in (5, 10):
    d2 = copy.deepcopy(dO)
    for side, sgn in (('L', 1), ('R', -1)):
        th = np.deg2rad(-sgn*deg)
        qz = [0, 0, np.sin(th/2), np.cos(th/2)]
        d2[f'DEF-thigh.{side}']['rot'] = quat_mul(d2[f'DEF-thigh.{side}']['rot'], qz)
    sm2 = sim.c.skin_mats(d2)
    res[f'P3_dict_menos{deg}deg_stack0'] = measure(Jn, Wn, 0.0, sm2, lab=f'P3 dict -{deg} stack0')
    json.dump(d2, open(f'proj/dicts/depoisO1_estreita{deg}.json', 'w'))

# rotula morph 6mm (posed->rest como build_perna)
p_base, _ = sim.posed(dO, mwV())
delta = np.zeros_like(p_base)
for side, sgn in (('L', 1), ('R', -1)):
    knee = sim.joint_pos(dO, f'DEF-shin.{side}')
    front = np.array([sgn*0.45, 0.05, 1.0]); front /= np.linalg.norm(front)
    pat = knee + front*0.045
    dp = np.linalg.norm(p_base-pat, axis=1)
    delta += front[None, :]*(0.006*np.exp(-0.5*(dp/0.035)**2))[:, None]
delta[~legmask] = 0
print('rotula disp max mm', round(float(np.linalg.norm(delta, axis=1).max()*1000), 2))
sm_ = sm
jnt = J; wgt = Wn
Amat = np.einsum('nk,nkij->nij', wgt, sm_[jnt][:, :, :3, :3])
dr = np.linalg.solve(Amat, delta[:, :, None])[:, :, 0]
def vnorm(P):
    nn = np.zeros_like(P)
    fn = np.cross(P[tri[:, 1]]-P[tri[:, 0]], P[tri[:, 2]]-P[tri[:, 0]])
    for k in range(3): np.add.at(nn, tri[:, k], fn)
    return nn/np.maximum(np.linalg.norm(nn, axis=1, keepdims=True), 1e-12)
dn = vnorm(p_base+delta)-vnorm(p_base)
dn_rest = np.linalg.solve(np.transpose(Amat, (0, 2, 1)), dn[:, :, None])[:, :, 0]

c = Cage('../titjob-protoV-2026-12-14/proj/cage_V20_t10.glb')
for ni, name, pi, prim, m in c.meshes():
    if name == 'body.011': break
prim['attributes']['JOINTS_0'] = append_accessor(c.js, c.bin, Jn.astype(np.uint16), 'VEC4')
prim['attributes']['WEIGHTS_0'] = append_accessor(c.js, c.bin, Wn.astype(np.float32), 'VEC4')
names2 = m['extras']['targetNames']
ai = append_accessor(c.js, c.bin, dr.astype(np.float32), 'VEC3')
ni_ = append_accessor(c.js, c.bin, dn_rest.astype(np.float32), 'VEC3')
prim['targets'].append({'POSITION': ai, 'NORMAL': ni_}); names2.append('protoPerna_rotula')
save_glb('proj/cage_perna_receita.glb', c.js, c.bin)
sha = hashlib.sha256(open('proj/cage_perna_receita.glb', 'rb').read()).hexdigest()
print('saved proj/cage_perna_receita.glb', sha)
res['glb_sha256'] = sha
json.dump(res, open('out/receita_metricas.json', 'w'), indent=1)
json.dump({'glb': 'proj/cage_perna_receita.glb', 'sha256': sha}, open('out/build.json', 'w'), indent=1)
