#!/usr/bin/env python3
"""Suaviza facetas/protrusoes geometricas das nadegas (aa270fe).

Causa: campo de volume v5 (gaussiana por banda + alargamento lateral)
gravou cada banda como domo-ilha com anel de vinco, dobra reta e
prateleira lateral. Correcao: suavizacao de Taubin mascarada na regiao
posterior (preserva volume), normais suaves recalculadas por area e
misturadas pela mascara. Patch (body.011 prim3), H16, cintura aa270fe
(y>1,16) e sulco central preservados.
Uso: suavizar_nadega.py <in> <out> <iteracoes>
"""
import os, sys
import numpy as np
sys.path.insert(0, os.path.expanduser('~/workspace/scratch/malha-limpa-2026-12-15/dobra'))
from reparar_dobra import Glb, smoothstep, edges_of

TARGETS = {('body.011',0),('body.011',1),('body.010',0),('body.010',1),
           ('body.010',2),('body.010',3),('dress.001',0)}

def mask_of(pos, nrm):
    post = np.clip((-nrm[:,2]-0.02)/0.40, 0, 1)
    post = np.maximum(post, 1-smoothstep(-0.06, -0.01, pos[:,2]))
    y = smoothstep(0.78, 0.86, pos[:,1]) * (1-smoothstep(1.10, 1.17, pos[:,1]))
    lat = 1-smoothstep(0.20, 0.245, np.abs(pos[:,0]))
    sulco = 0.25 + 0.75*smoothstep(0.012, 0.045, np.abs(pos[:,0]))
    return post*y*lat*sulco*(pos[:,2]<0.03)

def welded_edges(pos, idx):
    e = list(map(tuple, edges_of(idx)))
    from collections import defaultdict
    groups = defaultdict(list)
    for i, p in enumerate(np.round(pos/0.0002).astype(int)):
        groups[tuple(p)].append(i)
    for g in groups.values():
        for a, b in zip(g, g[1:]): e.append((a, b))
    return np.array(e)

def taubin(pos, idx, mask, iters, lam=0.5, mu=-0.53):
    e = welded_edges(pos, idx)
    deg = np.zeros(len(pos)); np.add.at(deg, e[:,0], 1); np.add.at(deg, e[:,1], 1)
    deg[deg==0] = 1
    p = pos.copy()
    for it in range(iters):
        for k in (lam, mu):
            s = np.zeros_like(p)
            np.add.at(s, e[:,0], p[e[:,1]]); np.add.at(s, e[:,1], p[e[:,0]])
            lap = s/deg[:,None] - p
            p = p + (k*mask)[:,None]*lap
    return p

def smooth_normals(pos, idx):
    tris = idx.reshape(-1,3)
    a,b,c = pos[tris[:,0]], pos[tris[:,1]], pos[tris[:,2]]
    fn = np.cross(b-a, c-a)
    n = np.zeros_like(pos)
    for k in range(3): np.add.at(n, tris[:,k], fn)
    ln = np.linalg.norm(n,axis=1); ln[ln==0]=1
    return n/ln[:,None]

def main():
    inp, out, iters = sys.argv[1], sys.argv[2], int(sys.argv[3])
    glb = Glb(inp); data = bytearray(glb.data)
    for mi, pi, prim in glb.prims():
        nome = glb.mesh_node.get(mi)
        if (nome, pi) not in TARGETS: continue
        pos, nrm, joints, weights, idx = glb.prim_arrays(prim)
        m = mask_of(pos, nrm)
        if m.max() <= 0: continue
        e = edges_of(idx); deg = np.zeros(len(pos))
        np.add.at(deg, e[:,0], 1); np.add.at(deg, e[:,1], 1)
        m = m * (deg >= 3)
        if nome == 'body.011' and pi == 1: m = m * 0.35
        p2 = taubin(pos, idx, m, iters)
        # solda final: duplicados coincidentes recebem a mesma posicao media
        from collections import defaultdict
        groups = defaultdict(list)
        for i, p in enumerate(np.round(pos/0.0002).astype(int)):
            groups[tuple(p)].append(i)
        for g in groups.values():
            if len(g) > 1 and m[g].max() > 0:
                p2[g] = p2[g].mean(axis=0)
        dvec = p2 - pos; dn = np.linalg.norm(dvec, axis=1)
        over = dn > 0.020
        p2[over] = pos[over] + dvec[over] * (0.020/dn[over])[:,None]
        # difusao de normais no grafo soldado (sem recalculo por area:
        # costuras duras/duplicados abriam buracos pretos)
        e = welded_edges(pos, idx)
        deg2 = np.zeros(len(pos)); np.add.at(deg2, e[:,0], 1); np.add.at(deg2, e[:,1], 1)
        deg2[deg2==0] = 1
        nb = nrm.copy()
        for _ in range(30):
            ssum = np.zeros_like(nb)
            np.add.at(ssum, e[:,0], nb[e[:,1]]); np.add.at(ssum, e[:,1], nb[e[:,0]])
            nb = nb + (0.45*m)[:,None]*(ssum/deg2[:,None] - nb)
            ln = np.linalg.norm(nb,axis=1,keepdims=True)
            nb = np.where(ln>0, nb/np.maximum(ln,1e-9), nrm)
        ln=np.linalg.norm(nb,axis=1,keepdims=True); nb=np.where(ln>0, nb/np.maximum(ln,1e-9), nrm)
        d = np.linalg.norm(p2-pos,axis=1)
        print(f'{nome} prim{pi}: mask>0.5={int((m>0.5).sum())} '
              f'desloc max={d.max()*1000:.1f}mm p95mask={(np.percentile(d[m>0.5],95) if (m>0.5).any() else 0)*1000:.1f}mm')
        for attr, arr in (('POSITION',p2),('NORMAL',nb)):
            off, nbts = glb.acc_range(prim['attributes'][attr])
            raw = arr.astype('<f4').tobytes(); assert len(raw)==nbts
            data[off:off+nbts] = raw
    open(out,'wb').write(bytes(data))
    print('escrito', out, len(data))

if __name__ == '__main__':
    main()
