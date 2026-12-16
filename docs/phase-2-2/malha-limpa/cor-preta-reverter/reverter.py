#!/usr/bin/env python3
"""Reverter escurecimento COLOR_0 de c2a9900 (Lucas 2026-12-16: 'ficou preta').
Fator multiplicativo lados 0.66 x topo 0.82 = 0.54 no minimo, com
vertex_color_use_as_albedo ligado -> pele preta/marrom no perfil.
Restaura COLOR_0 prim0 do GLB pre-c2a9900 (b9b2c17, ~1.0, min 0.98) e
prim1 = 1.0. Mantem difusao de normais e especular baixo do pose_stage."""
import os, sys
import numpy as np
sys.path.insert(0, os.path.expanduser('~/workspace/scratch/malha-limpa-2026-12-15/dobra'))
from reparar_dobra import Glb

D = os.path.expanduser('~/workspace/scratch/cor-preta-reverter-2026-12-16')
g = Glb(f'{D}/atual.glb')
antes = Glb(f'{D}/antes_c2.glb')
data = bytearray(g.data)

prim = g.g['meshes'][3]['primitives'][0]
col_antes = antes.acc(antes.g['meshes'][3]['primitives'][0]['attributes']['COLOR_0'])
off, nb = g.acc_range(prim['attributes']['COLOR_0'])
b = col_antes.astype('<f4').tobytes()
assert len(b) == nb
data[off:off+nb] = b

prim1 = g.g['meshes'][3]['primitives'][1]
col1 = g.acc(prim1['attributes']['COLOR_0'])
off1, nb1 = g.acc_range(prim1['attributes']['COLOR_0'])
b1 = np.ones_like(col1, dtype='<f4').tobytes()
assert len(b1) == nb1
data[off1:off1+nb1] = b1

open(f'{D}/final.glb', 'wb').write(data)
c = col_antes.astype(float)
print(f"prim0 COLOR_0 restaurado min={c.min():.3f} med={np.median(c):.3f}; prim1=1.0; tam={len(data)}")
