#!/usr/bin/env python3
"""Loop 9c4c4fc: sulco fenda + patch coracao (opening).

Diagnostico por isolamento de superficie no Godot real: a fenda
escura grossa no topo do sulco e o losango acima do anus eram o
canal.vaginal vazando pelo sulco (parede posterior z=-41mm,
y ate 1127mm), nao AO nem geometria da casca restaurada.
- Canal base: topo recolhe p/ dentro (+z ate 75mm, suave a partir
  de y=940mm, mais na parede posterior). Entrada intacta.
- Canal morph opening: estreita em x (-55%) e recolhe +35mm
  acima de y=945mm, senao o losango volta ao abrir.
- Patch morph opening: delta x * 0,45 (largura aberta 85->~69mm),
  folha vertical em vez de coracao de dois lobos.
Uso: python3 editar_canal_patch.py <hibana.glb> (edita no lugar).
"""
import json, struct, sys
import numpy as np

src = sys.argv[1]
d = bytearray(open(src, 'rb').read())
ln = struct.unpack('<I', d[12:16])[0]
g = json.loads(d[20:20+ln])
bstart = 20 + ln + 8

def acc(i):
    a = g['accessors'][i]; bv = g['bufferViews'][a['bufferView']]
    dt = {5126: np.float32, 5123: np.uint16, 5125: np.uint32, 5121: np.uint8}[a['componentType']]
    n = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4}[a['type']]
    o = bstart + bv.get('byteOffset', 0) + a.get('byteOffset', 0)
    return np.frombuffer(bytes(d), dtype=dt, count=a['count']*n, offset=o).reshape(-1, n).astype(np.float64), o, dt

def write(i, arr):
    _, o, dt = acc(i); raw = arr.astype(dt).tobytes(); d[o:o+len(raw)] = raw

def smooth(t):
    t = np.clip(t, 0, 1); return t*t*(3-2*t)

mesh = g['meshes'][3]  # body.011: skin, patch, canal
# canal.vaginal (primitiva 5)
pr = mesh['primitives'][5]
pos, _, _ = acc(pr['attributes']['POSITION'])
tgt, _, _ = acc(pr['targets'][0]['POSITION'])
t = smooth((pos[:, 1] - 0.940) / 0.08)
post = np.clip(-pos[:, 2] / 0.04, 0, 1)
pos[:, 2] += 0.075 * t * (0.35 + 0.65 * post)
write(pr['attributes']['POSITION'], pos)
t2 = smooth((pos[:, 1] - 0.945) / 0.06)
tgt[:, 0] += -0.55 * pos[:, 0] * t2
tgt[:, 2] += 0.035 * t2
write(pr['targets'][0]['POSITION'], tgt)
# patch.mesh.anatomica (primitiva 3): morph mais estreito
pr = mesh['primitives'][3]
tgt, _, _ = acc(pr['targets'][0]['POSITION'])
tgt[:, 0] *= 0.45
write(pr['targets'][0]['POSITION'], tgt)
open(src, 'wb').write(d)
print('canal recolhido/estreitado + patch morph estreito: ok')
