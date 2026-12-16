#!/usr/bin/env python3
"""Patch opening v5 (loop 7f32365).

Residual lido no zoom traseiro de 7f32365: patch rosa aberto
39,6 x 95,8 mm lendo dois lobos/coracao, anus losango escuro
largo e centro palido. Referencias b1/81: folha vertical estreita,
anus pequeno acima, vagina abaixo com fenda central.

Transforma base e posicao aberta (base+morph) do prim3 com o
mesmo fator por altura, recalculando o delta do morph:
- estreita lobos superiores e meio sem fechar a fenda;
- anus mais estreito/achatado, centro rosado, anel discreto;
- labios externos protrudem pouco e a fenda central recua no
  morph, sem crater e sem tocar casca/canal/osso.
Uso: editar_patch_opening_v5.py <entrada.glb> <saida.glb>
"""
import json, struct, sys
import numpy as np

def ss(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)

def gauss(d, s):
    return np.exp(-0.5 * (d / s) ** 2)

src, dst = sys.argv[1], sys.argv[2]
d = bytearray(open(src, 'rb').read())
ln = struct.unpack('<I', d[12:16])[0]
g = json.loads(d[20:20 + ln])
off = 20 + ln
bln = struct.unpack('<I', d[off:off + 4])[0]
buf = off + 8
mesh = g['meshes'][3]
if mesh.get('extras', {}).get('openingV5'):
    print('ja aplicado'); sys.exit(0)

def view(ai):
    a = g['accessors'][ai]; bv = g['bufferViews'][a['bufferView']]
    dt = {5126: '<f4', 5123: '<u2', 5125: '<u4', 5121: 'u1', 5120: 'i1'}[a['componentType']]
    nc = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4}[a['type']]
    o = buf + bv.get('byteOffset', 0) + a.get('byteOffset', 0)
    return np.frombuffer(d, dtype=dt, count=a['count'] * nc, offset=o).reshape(-1, nc)

pr = mesh['primitives'][3]
base = view(pr['attributes']['POSITION']).astype(float)
dp = view(pr['targets'][0]['POSITION']).astype(float)
opened = base + dp
col = view(pr['attributes']['COLOR_0']).astype(float)
vis = ss(0.20, 0.70, col[:, 3])

def transform(P, is_open):
    Q = P.copy()
    x, y = P[:, 0], P[:, 1]
    ax = np.abs(x)
    anus = gauss(y - 0.925, 0.012)
    upper = gauss(y - 0.900, 0.018)
    mid = gauss(y - 0.875, 0.022)
    lower = gauss(y - 0.852, 0.018)
    narrow = 0.24 * anus + 0.32 * upper + 0.22 * mid + 0.13 * lower
    Q[:, 0] = x * (1.0 - vis * np.clip(narrow, 0, 0.36))
    Q[:, 1] = y + (0.925 - y) * 0.20 * anus * vis
    if is_open:
        # Labios externos um pouco a frente; fenda central recua.
        Q[:, 2] -= 0.0025 * gauss(ax - 0.0085, 0.0038) * gauss(y - 0.878, 0.038) * vis
        Q[:, 2] += 0.0025 * gauss(x, 0.0028) * gauss(y - 0.878, 0.040) * vis
        # Anel do anus discreto, centro recuado sem losango escuro.
        Q[:, 2] -= 0.0018 * gauss(ax - 0.0058, 0.0026) * gauss(y - 0.925, 0.009) * vis
        Q[:, 2] += 0.0018 * gauss(x, 0.0022) * gauss(y - 0.925, 0.009) * vis
    return Q

def measure(label, P):
    m = col[:, 3] > 0.5
    print(label, 'rosa mm x', round((P[m, 0].max() - P[m, 0].min()) * 1000, 1),
          'y', round((P[m, 1].max() - P[m, 1].min()) * 1000, 1))
    for name, y0, y1 in [('anus', .915, .94), ('topo', .89, .915),
                         ('meio', .86, .89), ('baixo', .83, .86)]:
        mm = m & (P[:, 1] >= y0) & (P[:, 1] < y1)
        if mm.sum():
            print(' ', name, 'largura mm', round((P[mm, 0].max() - P[mm, 0].min()) * 1000, 1))

measure('antes aberto', opened)
new_base = transform(base, False)
new_open = transform(opened, True)
measure('depois aberto', new_open)
view(pr['attributes']['POSITION'])[:] = new_base.astype('<f4')
view(pr['targets'][0]['POSITION'])[:] = (new_open - new_base).astype('<f4')

# Cor: centro do anus rosado (nao losango marrom); lobos externos
# superiores menos saturados, para a folha nao ler coracao rosa.
col2 = view(pr['attributes']['COLOR_0']).astype(float)
y = base[:, 1]; ax = np.abs(base[:, 0])
aw = gauss(y - 0.925, 0.011) * vis
col2[:, :3] = col2[:, :3] * (1 - 0.58 * aw[:, None]) + np.array([0.78, 0.50, 0.47]) * (0.58 * aw[:, None])
lobe = ss(0.007, 0.014, ax) * gauss(y - 0.902, 0.020) * vis
col2[:, :3] = col2[:, :3] * (1 - 0.38 * lobe[:, None]) + np.array([0.88, 0.63, 0.56]) * (0.38 * lobe[:, None])
view(pr['attributes']['COLOR_0'])[:] = col2.astype('<f4')

# Normais do patch apontavam p/ baixo e o anus lia losango escuro
# mesmo com a cor clareada. Gira p/ tras/cima, com componente
# lateral nos labios/anel, sem tocar posicao.
nrm = view(pr['attributes']['NORMAL']).astype(float)
sx = np.sign(base[:, 0])
target = np.stack([sx * 0.32 * ss(0.003, 0.010, ax),
                   np.full(len(base), 0.22),
                   np.full(len(base), -0.94)], 1)
target /= np.linalg.norm(target, axis=1, keepdims=True)
blend = (0.68 * vis)[:, None]
nn = nrm * (1 - blend) + target * blend
nn /= np.linalg.norm(nn, axis=1, keepdims=True)
view(pr['attributes']['NORMAL'])[:] = nn.astype('<f4')

# Canal: topo vazava fenda/losango escuro pelo sulco (fechada e
# aberta). Recolhe base e aberto p/ dentro; delta do morph fica
# igual, X-ray continua mostrando o tubo.
pr5 = mesh['primitives'][5]
p5 = view(pr5['attributes']['POSITION']).astype(float)
top5 = ss(0.96, 1.05, p5[:, 1])
p5[:, 2] += 0.045 * top5
p5[:, 1] -= 0.010 * top5
view(pr5['attributes']['POSITION'])[:] = p5.astype('<f4')
print('canal topo recolhe base mm', round(0.045 * top5.max() * 1000, 1))

mesh.setdefault('extras', {})['openingV5'] = 'loop-7f32365'
binario = bytes(d[buf:buf + bln]); js = json.dumps(g).encode()
while len(js) % 4:
    js += b' '
total = 12 + 8 + len(js) + 8 + len(binario)
with open(dst, 'wb') as fh:
    fh.write(struct.pack('<III', 0x46546C67, 2, total))
    fh.write(struct.pack('<II', len(js), 0x4E4F534A)); fh.write(js)
    fh.write(struct.pack('<II', len(binario), 0x004E4942)); fh.write(binario)
print('ok', dst, total)
