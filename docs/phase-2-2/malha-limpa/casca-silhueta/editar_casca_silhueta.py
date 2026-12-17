#!/usr/bin/env python3
"""Silhueta da nadega na geometria (sobre cd044c9, base boa).

Lucas: so redondinha, sem empilhar campo. Residual de cd044c9:
topo largo/prateleira de tras, baixo asa curta na fechada.
Medido no GLB (posterior, z<-40mm): xmax salta 193mm em y0,90
-> 232 em y0,94 -> 224 em y0,98 -> 188 em y1,06 (degrau de
quadril = prateleira); baixo xmax 176 em y0,82 com canto para
fora (asa). Correcao simples de silhueta: recolhe o x externo
no degrau do topo e no canto de baixo, fundo sobe um pouco —
curva continua, sem tocar profundidade nem centro/patch/canal.
Pele+roupa+panties juntos; morph opening e delta relativo e
carrega a forma.
Uso: editar_casca_silhueta.py <hibana.glb> <forca>
"""
import json, struct, sys
import numpy as np
path, forca = sys.argv[1], float(sys.argv[2])
d = bytearray(open(path, 'rb').read())
ln = struct.unpack('<I', d[12:16])[0]
j = json.loads(d[20:20 + ln]); off = 20 + ln
b0 = off + 8
DT = {5126: 'f4', 5123: 'u2', 5125: 'u4', 5121: 'u1'}
NC = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4}

def arr(i):
    a = j['accessors'][i]; bv = j['bufferViews'][a['bufferView']]
    assert 'byteStride' not in bv, 'stride nao suportado'
    o = b0 + bv.get('byteOffset', 0) + a.get('byteOffset', 0)
    return np.frombuffer(d, dtype=DT[a['componentType']],
                         count=a['count'] * NC[a['type']],
                         offset=o).reshape(-1, NC[a['type']])

def gauss(v, c, s):
    return np.exp(-0.5 * ((v - c) / s) ** 2)

def sstep(a, b, v):
    t = np.clip((v - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)

def desloca(v):
    x, y, z = v[:, 0], v[:, 1], v[:, 2]
    ax = np.abs(x); sx = np.sign(x)
    reg = (ax < 0.30) & (y > 0.72) & (y < 1.16) & (z < 0.04)
    reg &= ~((ax < 0.045) & (y < 0.99))          # centro baixo/patch
    post = np.clip((-z + 0.05) / 0.08, 0, 1)      # posterior + silhueta lateral
    d = np.zeros_like(v)
    # degrau do topo/quadril: x externo recolhe, silhueta redonda
    topo = sstep(0.15, 0.23, ax) * gauss(y, 0.97, 0.055)
    d[:, 0] -= sx * 0.016 * topo
    d[:, 1] -= 0.004 * topo
    # canto de baixo (asa): recolhe e sobe p/ coxa, divisao sutil
    baixo = sstep(0.13, 0.20, ax) * gauss(y, 0.83, 0.045)
    d[:, 0] -= sx * 0.014 * baixo
    d[:, 1] += 0.010 * baixo
    return d * (reg * post)[:, None] * forca

total = 0
for n in j['nodes']:
    if 'mesh' not in n:
        continue
    nome = n.get('name', '')
    if nome not in ('body.011', 'body.010', 'dress.001', 'panties.001'):
        continue
    for pi, pr in enumerate(j['meshes'][n['mesh']]['primitives']):
        mat = j['materials'][pr['material']].get('name', '') if 'material' in pr else ''
        if mat in ('patch.mesh.anatomica', 'canal.vaginal'):
            continue
        v = arr(pr['attributes']['POSITION']).astype(np.float64)
        dv = desloca(v)
        arr(pr['attributes']['POSITION'])[:] = (v + dv).astype('f4')
        total += int((np.abs(dv).max(1) > 0.0004).sum())
        print(nome, pi, mat, 'movidos',
              int((np.abs(dv).max(1) > 0.0004).sum()),
              'max mm', round(float(np.abs(dv).max()) * 1000, 1))
open(path, 'wb').write(d)
print('total', total, 'forca', forca)
