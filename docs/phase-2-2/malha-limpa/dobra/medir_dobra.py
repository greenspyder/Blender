#!/usr/bin/env python3
"""Diagnostico da dobra nadega x coxa: degraus de peso + esticamento LBS.

Uso: medir_dobra.py <limpa.glb> <atual_ce3b786.glb> <variante.glb> [poses_dir]

- Degraus: arestas da mascara da dobra (mask_of de reparar_dobra, emask>0,05)
  com salto de peso L1 sobre o conjunto REL (espelhado L/R nas arestas que
  cruzam x=0), na prim0 de body.011 (pele) e somando todas as prims.
- Fora da mascara lateral: posterior y 0,78-1,10, |x| 0,18-0,32 — onde o
  babado lateral apareceria sem o reparo alcancar.
- Esticamento: LBS em python (BASE_POSE dos .gd do harness, sem corretivos,
  sem cola ORG=DEF — nao afeta a dobra) nos triangulos da dobra
  (z<-0,05, y 0,86-1,10, |x| 0,01-0,19, def. de retomada3/medir.py),
  poses base/ride/boner; razao de aresta posado/repouso.
"""
import os, re, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from reparar_dobra import Glb, REL, mask_of, rel_weights, edges_of, swap_vec, CT

POSES_PADRAO = ('/home/hatch/workspace/scratch/malha-limpa-2026-12-15/'
                'harness/wt/DynamicInteraction/game/poses')


def body_prim(glb):
    for mi, pi, prim in glb.prims():
        if glb.mesh_node.get(mi) == 'body.011' and pi == 0:
            return prim
    raise SystemExit('body.011 prim0 nao encontrada')


def l1_edges(pos, joints, weights, idx, rel_idx):
    W = rel_weights(joints, weights, rel_idx)
    edges = edges_of(idx)
    Wb = W[edges[:, 1]].copy()
    cross = (pos[edges[:, 0], 0] * pos[edges[:, 1], 0]) < 0
    Wb[cross] = Wb[cross][:, swap_vec()]
    return edges, np.abs(W[edges[:, 0]] - Wb).sum(1)


def degraus(glb, rotulo):
    print(f'== degraus {rotulo}  ({os.path.basename(glb.path)})')
    for escopo in ('body.011 prim0', 'todas as prims'):
        tot = {'e': 0, 'a12': 0, 'a25': 0, 'a50': 0, 'verts': set(), 'max': 0.0,
               'l1': []}
        for mi, pi, prim in glb.prims():
            if escopo == 'body.011 prim0' and not (
                    glb.mesh_node.get(mi) == 'body.011' and pi == 0):
                continue
            pos, nrm, joints, weights, idx = glb.prim_arrays(prim)
            mask = mask_of(pos, nrm)
            edges, l1 = l1_edges(pos, joints, weights, idx, glb.rel_idx)
            emask = np.minimum(mask[edges[:, 0]], mask[edges[:, 1]])
            sel = emask > 0.05
            e, v = edges[sel], l1[sel]
            tot['e'] += len(e); tot['l1'].append(v)
            tot['a12'] += int((v > 0.12).sum()); tot['a25'] += int((v > 0.25).sum())
            tot['a50'] += int((v > 0.50).sum()); tot['max'] = max(tot['max'], v.max(initial=0))
            for vert in e[v > 0.12].ravel():
                tot['verts'].add((mi, pi, int(vert)))
        v = np.concatenate(tot['l1']) if tot['l1'] else np.zeros(0)
        print(f"  {escopo:16s} arestas mascara {tot['e']:6d} | L1>0,12 {tot['a12']:5d} "
              f">0,25 {tot['a25']:5d} >0,50 {tot['a50']:4d} | verts env. {len(tot['verts']):5d} "
              f"| L1 p95 {np.percentile(v, 95):.3f} p99 {np.percentile(v, 99):.3f} max {tot['max']:.3f}")
    # massa por junta na mascara + fora da mascara lateral (so pele)
    pos, nrm, joints, weights, idx = glb.prim_arrays(body_prim(glb))
    mask = mask_of(pos, nrm)
    sel = mask > 0.5
    massa = {}
    for k in range(4):
        for j, w in zip(joints[sel, k], weights[sel, k]):
            massa[glb.joint_names[j]] = massa.get(glb.joint_names[j], 0) + w
    top = sorted(massa.items(), key=lambda kv: -kv[1])[:8]
    print(f"  mascara>0,5: {sel.sum()} verts; massa/junta " +
          ' '.join(f'{n}={v:.0f}' for n, v in top))
    edges, l1 = l1_edges(pos, joints, weights, idx, glb.rel_idx)
    emask = np.minimum(mask[edges[:, 0]], mask[edges[:, 1]])
    meio = (pos[edges[:, 0]] + pos[edges[:, 1]]) / 2
    lat = (emask <= 0.05) & (np.abs(meio[:, 0]) > 0.18) & (np.abs(meio[:, 0]) < 0.32) & \
          (meio[:, 1] > 0.78) & (meio[:, 1] < 1.10) & (meio[:, 2] < -0.03)
    v = l1[lat]
    print(f"  fora-mascara lateral (|x|0,18-0,32,post): arestas {lat.sum()} "
          f"L1>0,12 {(v > 0.12).sum()} >0,25 {(v > 0.25).sum()} max {v.max(initial=0):.3f}")
    fortes = (emask > 0.05) & (l1 > 0.25)
    if fortes.any():
        m = meio[fortes]
        print(f"  degraus fortes L1>0,25 na mascara: y med {np.median(m[:,1]):.3f} "
              f"(p10 {np.percentile(m[:,1],10):.3f} p90 {np.percentile(m[:,1],90):.3f}), "
              f"|x| med {np.median(np.abs(m[:,0])):.3f}, z med {np.median(m[:,2]):.3f}")


# ---------- LBS ----------
def quat_m(q):
    x, y, z, w = q
    return np.array([[1-2*(y*y+z*z), 2*(x*y-z*w), 2*(x*z+y*w)],
                     [2*(x*y+z*w), 1-2*(x*x+z*z), 2*(y*z-x*w)],
                     [2*(x*z-y*w), 2*(y*z+x*w), 1-2*(x*x+y*y)]])


def trs(t, r, s):
    M = np.eye(4); M[:3, :3] = quat_m(r) @ np.diag(s); M[:3, 3] = t
    return M


class Rig:
    def __init__(self, glb):
        self.glb = glb
        nodes = glb.g['nodes']
        self.parent = {}
        for i, n in enumerate(nodes):
            for c in n.get('children', []):
                self.parent[c] = i
        self.name2idx = {n.get('name'): i for i, n in enumerate(nodes)}
        self.rest_local = {}
        for i, n in enumerate(nodes):
            self.rest_local[i] = (np.array(n['matrix'], float).reshape(4, 4).T
                                  if 'matrix' in n else
                                  trs(n.get('translation', [0, 0, 0]),
                                      n.get('rotation', [0, 0, 0, 1]),
                                      n.get('scale', [1, 1, 1])))
        ibm = glb.acc(glb.g['skins'][0]['inverseBindMatrices']).reshape(-1, 4, 4)
        self.inv_bind = ibm.transpose(0, 2, 1).astype(float)  # por indice de junta

    def skin_mats(self, pose_id, poses_dir):
        t = open(os.path.join(poses_dir, f'hibana_{pose_id}.gd')).read()
        bloco = re.search(r'const BASE_POSE := \{(.*?)\n\}', t, re.S).group(1)
        locals_ = dict(self.rest_local)
        for name, rot, pos, sc in re.findall(
                r'"([^"]+)": \{"rot": Quaternion\(([^)]+)\), "pos": Vector3\(([^)]+)\), '
                r'"scale": Vector3\(([^)]+)\)\}', bloco):
            if name in self.name2idx:
                locals_[self.name2idx[name]] = trs(
                    [float(x) for x in pos.split(',')],
                    [float(x) for x in rot.split(',')],
                    [float(x) for x in sc.split(',')])
        G = {}
        def rec(i):
            if i not in G:
                G[i] = (rec(self.parent[i]) @ locals_[i]) if i in self.parent else locals_[i]
            return G[i]
        for i in locals_:
            rec(i)
        joints = self.glb.g['skins'][0]['joints']
        return np.stack([G[joints[k]] @ self.inv_bind[k] for k in range(len(joints))])


def lbs(M, pos, joints, weights):
    ph = np.concatenate([pos, np.ones((len(pos), 1))], 1)
    out = np.zeros((len(pos), 3))
    for k in range(4):
        out += weights[:, k:k+1] * np.einsum('nij,nj->ni', M[joints[:, k]], ph)[:, :3]
    return out


def stretch(glb, rotulo, poses_dir):
    rig = Rig(glb)
    pos, nrm, joints, weights, idx = glb.prim_arrays(body_prim(glb))
    tris = idx.reshape(-1, 3)
    crease = (pos[:, 2] < -0.05) & (pos[:, 1] > 0.86) & (pos[:, 1] < 1.10) & \
             (np.abs(pos[:, 0]) > 0.01) & (np.abs(pos[:, 0]) < 0.19)
    ct = tris[crease[tris].all(1)]
    centro = pos[ct].mean(1)
    lat = np.abs(centro[:, 0]) > 0.10
    def elens(p, t):
        return np.stack([np.linalg.norm(p[t[:, 0]] - p[t[:, 1]], axis=1),
                         np.linalg.norm(p[t[:, 1]] - p[t[:, 2]], axis=1),
                         np.linalg.norm(p[t[:, 2]] - p[t[:, 0]], axis=1)], 1)
    print(f'== esticamento dobra {rotulo} (tris {len(ct)}, laterais |x|>0,10: {lat.sum()})')
    posed = {}
    for pose in ('base', 'ride', 'boner'):
        p = lbs(rig.skin_mats(pose, poses_dir), pos, joints, weights)
        posed[pose] = p
        r = elens(p, ct) / np.maximum(elens(pos, ct), 1e-9)
        rl = r[lat]
        area = np.linalg.norm(np.cross(p[ct[:,1]]-p[ct[:,0]], p[ct[:,2]]-p[ct[:,0]]), axis=1) / \
               np.maximum(np.linalg.norm(np.cross(pos[ct[:,1]]-pos[ct[:,0]],
                                                  pos[ct[:,2]]-pos[ct[:,0]]), axis=1), 1e-12)
        n0 = np.cross(pos[ct[:,1]]-pos[ct[:,0]], pos[ct[:,2]]-pos[ct[:,0]])
        n1 = np.cross(p[ct[:,1]]-p[ct[:,0]], p[ct[:,2]]-p[ct[:,0]])
        cos = (n0*n1).sum(1) / (np.linalg.norm(n0, axis=1)*np.linalg.norm(n1, axis=1) + 1e-12)
        print(f'  {pose:6s} aresta p50 {np.percentile(r,50):.2f} p95 {np.percentile(r,95):.2f} '
              f'p99 {np.percentile(r,99):.2f} max {r.max():.2f} | >2x {(r>2).sum()} '
              f'| lateral p95 {np.percentile(rl,95):.2f} max {rl.max():.2f} '
              f'| area<0,2 {(area<0.2).sum()} flips {(cos<0).sum()}')
    return posed, pos


def main():
    limpa, atual, variante = (Glb(p) for p in sys.argv[1:4])
    poses_dir = sys.argv[4] if len(sys.argv) > 4 else POSES_PADRAO
    for glb, rot in ((limpa, 'LIMPA v0 (fonte, sem reparo)'),
                     (atual, 'ATUAL ce3b786 (com reparo 4154991)'),
                     (variante, 'VARIANTE limpa+dobra')):
        degraus(glb, rot)
    antes, pos = stretch(limpa, 'LIMPA v0', poses_dir)
    stretch(atual, 'ATUAL ce3b786', poses_dir)
    depois, _ = stretch(variante, 'VARIANTE limpa+dobra', poses_dir)
    print('== deslocamento variante vs limpa (mesma pose, LBS)')
    reg = (pos[:, 2] < -0.03) & (pos[:, 1] > 0.74) & (pos[:, 1] < 1.25) & (np.abs(pos[:, 0]) < 0.24)
    for pose in antes:
        d = np.linalg.norm(depois[pose] - antes[pose], axis=1) * 1000
        print(f'  {pose:6s} regiao dobra p50 {np.percentile(d[reg],50):.1f}mm '
              f'p95 {np.percentile(d[reg],95):.1f}mm max {d[reg].max():.1f}mm | '
              f'fora max {d[~reg].max():.2f}mm')


if __name__ == '__main__':
    main()
