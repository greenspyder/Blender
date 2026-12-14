#!/usr/bin/env python3
"""Sonda: onde moram as arestas do p99 perna no GLB P0+P1+P2 (92fb...)."""
import numpy as np
from glblib import Cage, acc_data
from base_v import sim, dO, mwV

c = Cage('proj/cage_perna_p012.glb')
for ni, name, pi, prim, m in c.meshes():
    if name == 'body.011': break
jn = c.joint_names
print('AUX joints:', [n for n in jn if n.startswith('AUX')])
names_t = m['extras']['targetNames']
print('morphs perna/rotula:', [n for n in names_t if 'erna' in n or 'otula' in n or 'thigh' in n or 'groin' in n])
rest, idx = sim.rest, sim.idx
J = acc_data(c.js, c.bin, prim['attributes']['JOINTS_0']).astype(np.int64)
W = acc_data(c.js, c.bin, prim['attributes']['WEIGHTS_0']).astype(float)
morphs = {names_t[i]: acc_data(c.js, c.bin, t['POSITION']).astype(float)
          for i, t in enumerate(prim['targets'])}
STACK = ['protoD_groin','protoG_thigh','protoH_thigh2','protoI_thigh3','protoJ_thigh4',
         'protoM_thigh6a','protoQ_thighslim','protoR_groinread','protoS_thighpose']
mw = mwV()
for k in STACK: mw[k] = mw.get(k,1)*0.0
ref = rest.copy()
for k,w in mw.items():
    if w and k in morphs: ref = ref + w*morphs[k]
sm = c.skin_mats(dO)
ph = np.concatenate([ref,np.ones((len(ref),1))],axis=1)
posed = np.einsum('nk,nkij,nj->ni',W,sm[J],ph)[:,:3]
tri = idx.reshape(-1,3)
edges = np.unique(np.sort(np.vstack([tri[:,[0,1]],tri[:,[1,2]],tri[:,[2,0]]]),axis=1),axis=0)
rl = np.linalg.norm(ref[edges[:,0]]-ref[edges[:,1]],axis=1)
cl = np.linalg.norm(posed[edges[:,0]]-posed[edges[:,1]],axis=1)
st = cl/np.maximum(rl,1e-9)
dom = J[np.arange(len(rest)), np.argmax(W,axis=1)]
domname = np.array([jn[j] for j in dom])
LEG = [j for j in jn if j.startswith(('DEF-thigh','DEF-shin','DEF-foot','DEF-toe','DEF-ass','DEF-pelvis'))]
legmask = np.array([d in LEG for d in domname])
em = legmask[edges[:,0]] & legmask[edges[:,1]]
print('perna p95/p99/max', np.percentile(st[em],[95,99]), st[em].max(), 'n_edges', em.sum())
# distribuicao das arestas acima de 1.65 por faixa de y rest e osso dominante
mid_y = rest[edges].mean(axis=1)[:,1]
mid_x = rest[edges].mean(axis=1)[:,0]
for thr in (1.5, 1.65, 2.0):
    sel = em & (st > thr)
    print(f'\n> {thr}: n={sel.sum()}')
    hist, bins = np.histogram(mid_y[sel], bins=np.arange(0,1.21,0.1))
    print(' y hist 0..1.2/0.1:', hist)
    from collections import Counter
    print(' dom0:', Counter(domname[edges[sel,0]]).most_common(8))
    print(' dom1:', Counter(domname[edges[sel,1]]).most_common(8))
# pesos AUX-knee atuais por faixa y
for side in 'LR':
    k = jn.index(f'AUX-knee.{side}')
    waux = np.where(J==k, W, 0).sum(axis=1)
    sel = waux > 0.01
    print(f'AUX-knee.{side}: verts w>0.01={sel.sum()} wmax={waux.max():.3f} '
          f'y[{rest[sel,1].min():.3f},{rest[sel,1].max():.3f}] x[{rest[sel,0].min():.3f},{rest[sel,0].max():.3f}]')
    k2 = jn.index(f'AUX-hip.{side}')
    waux2 = np.where(J==k2, W, 0).sum(axis=1)
    sel2 = waux2 > 0.01
    print(f'AUX-hip.{side}: verts={sel2.sum()} wmax={waux2.max():.3f} y[{rest[sel2,1].min():.3f},{rest[sel2,1].max():.3f}]')
# regioes nomeadas p99/max
def reg(label, m):
    e = m[edges[:,0]] & m[edges[:,1]]
    if e.sum(): print(f'{label}: n={e.sum()} p95={np.percentile(st[e],95):.3f} p99={np.percentile(st[e],99):.3f} max={st[e].max():.3f}')
thigh = np.array([d.startswith('DEF-thigh') for d in domname])
shin = np.array([d.startswith('DEF-shin') for d in domname])
foot = np.array([d.startswith(('DEF-foot','DEF-toe')) for d in domname])
virilha = (rest[:,1]>.95)&(rest[:,1]<1.12)&(np.abs(rest[:,0])<.12)
joelho = (rest[:,1]>.52)&(rest[:,1]<.80)&legmask
reg('virilha', virilha); reg('coxa(thigh dom)', thigh); reg('joelho y.52-.80', joelho)
reg('canela(shin dom)', shin); reg('pe', foot); reg('perna', legmask)
# top arestas
order = np.argsort(-st[em])[:15]
eidx = np.where(em)[0][order]
for e in eidx:
    a,b = edges[e]
    print(f'edge st={st[e]:.3f} y={mid_y[e]:.3f} x={mid_x[e]:.3f} dom={domname[a]}/{domname[b]} restlen={rl[e]*1000:.1f}mm')
np.savez('out/sonda.npz', st=st, edges=edges)
