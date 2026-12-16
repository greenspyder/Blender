#!/usr/bin/env python3
"""Contornos brancos restantes ride/boner (Lucas 2026-12-16, pos f9623e0).

Diag: prim1 (casca tronco) ainda cobre topo/lateral das bandas em flexao
(verde na folha prims); sem rim o contorno persiste menor; sem prim1 as
bandas leem limpas. A faixa anterior (y<1.26, blend 0.88, normais 0.92)
nao bastou: vertices mais altos descem sobre as bandas posados e o
residual mantem normais p/ cima que acendem diferente da prim0.

Correcao sem escurecer pele (albedo/COLOR_0 intactos):
- faixa posterior/lateral da prim1 estendida y0.93 -> fade 1.32-1.48;
- recolhimento 0.97 para 5 mm sob a prim0 vizinha (dist<70 mm);
- normais 100% da prim0 vizinha na faixa (mesma leitura de luz);
- frente barriga/peito intocada; lateral so y<1.30 (bracos fora).
"""
import os, sys
import numpy as np
from scipy.spatial import cKDTree
sys.path.insert(0, os.path.expanduser('~/workspace/scratch/malha-limpa-2026-12-15/dobra'))
from reparar_dobra import Glb

def ss(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)

def main():
    inp, out = sys.argv[1], sys.argv[2]
    g = Glb(inp)
    data = bytearray(g.data)
    prim0 = g.g['meshes'][3]['primitives'][0]
    prim1 = g.g['meshes'][3]['primitives'][1]
    assert g.g['materials'][prim1['material']]['name'] == 'skin.001'
    pos0 = g.acc(prim0['attributes']['POSITION']).astype(float)
    nrm0 = g.acc(prim0['attributes']['NORMAL']).astype(float)
    pos1 = g.acc(prim1['attributes']['POSITION']).astype(float)
    nrm1 = g.acc(prim1['attributes']['NORMAL']).astype(float)
    x, y, z = pos1[:, 0], pos1[:, 1], pos1[:, 2]
    faixa = ss(0.93, 0.99, y) * (1 - ss(1.50, 1.58, y))
    posterior = np.clip((0.08 - z) / 0.14, 0, 1)
    lateral = ss(0.10, 0.18, np.abs(x)) * (1 - ss(1.18, 1.30, y))
    frente = ss(0.02, 0.07, z) * (1 - ss(0.12, 0.18, np.abs(x)))
    mask = faixa * np.maximum(posterior, lateral * 0.9) * (1 - frente)
    dist, nn = cKDTree(pos0).query(pos1)
    perto = 1 - ss(0.06, 0.10, dist)
    k = (mask * perto)[:, None]
    alvo = pos0[nn] - nrm0[nn] * 0.005
    pos_new = pos1 * (1 - 0.97 * k) + alvo * (0.97 * k)
    nrm_new = nrm1 * (1 - 1.0 * k) + nrm0[nn] * (1.0 * k)
    nrm_new /= (np.linalg.norm(nrm_new, axis=1, keepdims=True) + 1e-9)
    desloc = np.linalg.norm(pos_new - pos1, axis=1)
    # Pesos: copiar JOINTS/WEIGHTS da prim0 vizinha onde k>0.5, senao a
    # faixa recolhida se separa posada (pesos do tronco vs coxa/ass).
    j0 = g.acc(prim0['attributes']['JOINTS_0'])
    w0 = g.acc(prim0['attributes']['WEIGHTS_0']).astype(float)
    j1 = g.acc(prim1['attributes']['JOINTS_0']).copy()
    w1 = g.acc(prim1['attributes']['WEIGHTS_0']).astype(float)
    hard = (k[:, 0] > 0.3)
    j1[hard] = j0[nn[hard]]
    w1[hard] = w0[nn[hard]]
    print(f"pesos copiados={hard.sum()}")
    for attr, arr in [('POSITION', pos_new), ('NORMAL', nrm_new),
                      ('JOINTS_0', j1), ('WEIGHTS_0', w1)]:
        off, nb = g.acc_range(prim1['attributes'][attr])
        b = arr.astype('<u2' if attr == 'JOINTS_0' else '<f4').tobytes()
        assert len(b) == nb
        data[off:off + nb] = b
    open(out, 'wb').write(data)
    m = mask > 0.5
    print(f"mask>0.5={m.sum()} desloc p50={np.percentile(desloc[m],50)*1000:.1f}mm "
          f"p95={np.percentile(desloc[m],95)*1000:.1f}mm max={desloc.max()*1000:.1f}mm tam={len(data)}")

if __name__ == '__main__':
    main()
