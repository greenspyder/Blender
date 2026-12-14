"""Perna titjob: morph protoPerna_legfix sobre cage_V20_t10 (bico/
vestido/peito intocados, so delta de perna autorado em posed e
convertido p/ rest pelo metodo V/U: dr=solve(A,delta), dn adjunta).
Componentes dose1: (1) aducao suave pose larga: x puxado p/ linha
media 18% alem do quadril, taper no quadril; (2) taper coxa radial
p/ eixo quadril-joelho (10% meio, ate 14% pre-joelho) sem virilha;
(3) patela +4mm na frente do joelho + sulco -3mm ao redor;
(4) panturrilha +6% radial tras t.15-.45, tornozelo -10% t>.75.
Delta suavizado (Laplaciano) p/ nao estourar max_local. legdose
aberta 0/0.6/1.0 no render, sem decisao."""
import hashlib, json
import numpy as np
from glblib import Cage, save_glb, acc_data, append_accessor
from harness import maxlocal
from base_v import sim, dO, mwV

p, _ = sim.posed(dO, mwV())          # posed base (ud1vd1 x0)
rest, idx = sim.rest, sim.idx
dom = sim.dom
names = sim.c.joint_names
leg = np.array([names[j].startswith(('DEF-thigh', 'DEF-shin', 'DEF-foot', 'DEF-toe')) for j in dom])
delta = np.zeros_like(p)
def ss(a, b, x):
    t = np.clip((x-a)/(b-a), 0, 1); return t*t*(3-2*t)
def axis_t(P, A, B):
    AB = B-A; t = ((P-A) @ AB) / (AB @ AB)
    proj = A + np.clip(t, 0, 1)[:, None]*AB
    return t, P-proj, np.linalg.norm(P-proj, axis=1)

for side in ('L', 'R'):
    sgn = 1.0 if side == 'L' else -1.0
    hip = sim.joint_pos(dO, f'DEF-thigh.{side}')
    knee = sim.joint_pos(dO, f'DEF-shin.{side}')
    ank = sim.joint_pos(dO, f'DEF-foot.{side}')
    sel = leg & (np.sign(p[:, 0]) == sgn)
    P = p[sel]; d = np.zeros_like(P)
    t1, r1, rn1 = axis_t(P, hip, knee)      # coxa
    t2, r2, rn2 = axis_t(P, knee, ank)      # canela
    # (1) aducao: taper por distancia ao quadril ao longo da perna
    along = np.where(t1 < 1, t1*0.45, 0.45 + np.clip(t2, 0, 1)*0.55)
    d[:, 0] += -sgn * 0.18 * np.maximum(0, np.abs(P[:, 0])-0.10) * ss(0.05, 0.45, along)
    # (2) taper coxa (so verts da coxa: t1 em [0,1] e rn1<rn2+0.02)
    thigh_m = (t1 > 0.02) & (t1 < 1.02)
    frac = (0.10*np.sin(np.pi*np.clip(t1, 0, 1))**0.7 + 0.05*ss(0.65, 1.0, t1)) * thigh_m
    d -= r1 * frac[:, None]
    # (4) panturrilha/tornozelo (canela: t2 em [0,1], t1>=0.95)
    shin_m = (t2 > 0.0) & (t2 < 1.05) & (t1 > 0.9)
    back = ss(0.0, -0.5, r2[:, 2]/np.maximum(rn2, 1e-6))  # tras = -z radial
    calf = 0.06*np.exp(-0.5*((t2-0.30)/0.16)**2)*back*shin_m
    ank_t = -0.10*ss(0.72, 1.0, t2)*shin_m
    d += r2 * (calf+ank_t)[:, None]
    # (3) patela/sulco: frente do joelho = direcao radial media +z/+x
    front = np.array([sgn*0.45, 0.05, 1.0]); front /= np.linalg.norm(front)
    pat_c = knee + front*0.045
    dp = np.linalg.norm(P-pat_c, axis=1)
    d += front[None, :] * (0.004*np.exp(-0.5*(dp/0.035)**2))[:, None]
    dk = np.linalg.norm(P-knee, axis=1)
    ring = np.exp(-0.5*((dk-0.065)/0.022)**2) * (1-np.exp(-0.5*(dp/0.04)**2))
    radial_k = (P-knee)/np.maximum(dk, 1e-6)[:, None]
    d -= radial_k * (0.003*ring)[:, None]
    delta[sel] = d
    print(side, 'hip', np.round(hip, 3), 'knee', np.round(knee, 3), 'ank', np.round(ank, 3),
          'verts', int(sel.sum()))

# suaviza delta no grafo (so perna; fora fica 0)
tri = idx.reshape(-1, 3)
adj = [set() for _ in range(len(p))]
for a, b, c in tri:
    adj[a].update((b, c)); adj[b].update((a, c)); adj[c].update((a, b))
for it in range(6):
    nd = delta.copy()
    for i in np.where(leg)[0]:
        nb = list(adj[i])
        if nb: nd[i] = 0.55*delta[i] + 0.45*delta[nb].mean(0)
    delta = nd
delta[~leg] = 0
n = np.linalg.norm(delta, axis=1)
print('legfix disp max mm', round(float(n.max()*1000), 1), 'verts>2mm', int((n > 0.002).sum()),
      '>10mm', int((n > 0.01).sum()), 'peito disp max mm',
      round(float(n[(rest[:, 1] > 1.24) & (rest[:, 1] < 1.48)].max()*1000), 3))
for dose in (0.0, 0.6, 1.0, 1.3):
    print(f'maxlocal legdose{dose}', maxlocal(rest, p+dose*delta, idx), flush=True)
np.savez('deltas_perna.npz', protoPerna_legfix=delta)

# posed -> rest (metodo V)
for ni, name, pi, prim0, m0 in sim.c.meshes():
    if name == 'body.011': break
sm = sim.c.skin_mats(dO)
jnt = acc_data(sim.c.js, sim.c.bin, prim0['attributes']['JOINTS_0']).astype(np.int64)
wgt = acc_data(sim.c.js, sim.c.bin, prim0['attributes']['WEIGHTS_0']).astype(np.float64)
Amat = np.einsum('nk,nkij->nij', wgt, sm[jnt][:, :, :3, :3])
def vnorm(P):
    nn = np.zeros_like(P)
    fn = np.cross(P[tri[:, 1]]-P[tri[:, 0]], P[tri[:, 2]]-P[tri[:, 0]])
    for k in range(3): np.add.at(nn, tri[:, k], fn)
    return nn/np.maximum(np.linalg.norm(nn, axis=1, keepdims=True), 1e-12)
dr = np.linalg.solve(Amat, delta[:, :, None])[:, :, 0]
dn = vnorm(p+delta)-vnorm(p)
dn_rest = np.linalg.solve(np.transpose(Amat, (0, 2, 1)), dn[:, :, None])[:, :, 0]
c = Cage('../titjob-protoV-2026-12-14/proj/cage_V20_t10.glb')
for ni, name, pi, prim, m in c.meshes():
    if name == 'body.011': break
names_t = m['extras']['targetNames']
assert 'protoPerna_legfix' not in names_t
ai = append_accessor(c.js, c.bin, dr.astype(np.float32), 'VEC3')
ni_ = append_accessor(c.js, c.bin, dn_rest.astype(np.float32), 'VEC3')
prim['targets'].append({'POSITION': ai, 'NORMAL': ni_}); names_t.append('protoPerna_legfix')
save_glb('proj/cage_perna.glb', c.js, c.bin)
sha = hashlib.sha256(open('proj/cage_perna.glb', 'rb').read()).hexdigest()
print('saved proj/cage_perna.glb', sha, 'targets', len(names_t))
json.dump({'glb': 'proj/cage_perna.glb', 'sha256': sha, 'targets': len(names_t),
           'disp_max_mm': round(float(n.max()*1000), 2)}, open('out/build.json', 'w'), indent=1)
