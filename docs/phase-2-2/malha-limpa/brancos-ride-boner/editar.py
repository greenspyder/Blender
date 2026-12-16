#!/usr/bin/env python3
"""Desenhos brancos ride/boner posterior (Lucas 2026-12-16).

Diagnostico (folha_diag/diag2): o branco e a prim1 do body_011 (casca do
tronco, y0.97-1.54) sobreposta ao topo/lados das nadegas em flexao.
As normais dela apontam p/ cima/tras, a luz rim traseira (1.0) + ambiente
1.15 + albedo claro clipam p/ branco-creme com borda serrilhada da franja
da casca. Sem rim some o clip; sem lineart nao muda; prims coloridas
mostram o branco = verde (prim1) exatamente. Esconder a prim1 nao serve:
ela e o tronco (costas/braco somem).

Correcao sem escurecer a pele (albedo/COLOR_0 intactos):
1) franja inferior posterior/lateral da prim1 (y0.94-1.24) recolhida
   p/ 3 mm abaixo da superficie da prim0 (shrinkwrap no vizinho mais
   proximo) — a borda serrilhada mergulha sob a casca principal;
2) normais dessa faixa igualadas as da prim0 vizinha — mesma leitura
   de luz/textura nas duas cascas, sem fronteira;
3) rim traseiro 1.0 -> 0.55 no pose_stage (feito fora daqui): para de
   clipar o topo das bandas em flexao sem escurecer albedo/ambiente.
Frente da barriga (z>0.05, |x|<0.15) intocada. Mesmo tamanho de arquivo.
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
    faixa = ss(0.93, 0.99, y) * (1 - ss(1.12, 1.26, y))
    posterior = np.clip((0.10 - z) / 0.16, 0, 1)          # z<0.10 entra, frente fora
    lateral = ss(0.10, 0.18, np.abs(x))
    frente_barriga = ss(0.03, 0.08, z) * (1 - ss(0.12, 0.18, np.abs(x)))
    mask = faixa * np.maximum(posterior, lateral * 0.85) * (1 - frente_barriga)
    dist, nn = cKDTree(pos0).query(pos1)
    perto = 1 - ss(0.035, 0.075, dist)
    k = (mask * perto)[:, None]
    alvo = pos0[nn] - nrm0[nn] * 0.003                    # 3 mm sob a prim0
    pos_new = pos1 * (1 - 0.88 * k) + alvo * (0.88 * k)
    nrm_new = nrm1 * (1 - 0.92 * k) + nrm0[nn] * (0.92 * k)
    nrm_new /= (np.linalg.norm(nrm_new, axis=1, keepdims=True) + 1e-9)
    desloc = np.linalg.norm(pos_new - pos1, axis=1)
    ang = np.degrees(np.arccos(np.clip((nrm1 * nrm_new).sum(1), -1, 1)))
    for attr, arr in [('POSITION', pos_new), ('NORMAL', nrm_new)]:
        off, nb = g.acc_range(prim1['attributes'][attr])
        b = arr.astype('<f4').tobytes()
        assert len(b) == nb, (attr, len(b), nb)
        data[off:off + nb] = b
    open(out, 'wb').write(data)
    m = mask > 0.5
    print(f"prim1 faixa mask>0.5: {m.sum()} desloc p50={np.percentile(desloc[m],50)*1000:.1f}mm "
          f"p95={np.percentile(desloc[m],95)*1000:.1f}mm max={desloc.max()*1000:.1f}mm "
          f"ang normal p95={np.percentile(ang[m],95):.1f} tam={len(data)}")

if __name__ == '__main__':
    main()
