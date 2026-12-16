#!/usr/bin/env python3
"""Geometria casca superior/inferior opening (loop 6e8ea8b).

Residual pos-6e8ea8b lido no zoom traseiro: prateleira plana larga
em cima, sulco fenda escura desconectada do anus, face inferior
plano diagonal reto, anus diamante/coracao pequeno, patch coracao.
Nao e campo: soma delta ao morph opening (so nesta pose, amount 1)
e remodela a base do anus no patch.
- casca superior: cantos do topo recolhem p/ dentro/baixo, cintura
  acima da coroa afunila (sem prateleira);
- sulco: canal central estreito aprofunda continuo do topo ate o
  anus, paredes partem lateral;
- casca inferior: domo por banda desce/protrude, dobra central
  sobe, sino inferior pinca e canto externo sobe (fundo curvo,
  sem diagonal reta);
- anus: base oval mais larga e achatada, anel protrude, centro
  recua no morph (sem diamante).
Uso: editar_morph_opening_v4.py <entrada.glb> <saida.glb>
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
if mesh.get('extras', {}).get('openingV4'):
    print('ja aplicado'); sys.exit(0)

def view(ai):
    a = g['accessors'][ai]; bv = g['bufferViews'][a['bufferView']]
    dt = {5126: '<f4', 5123: '<u2', 5125: '<u4', 5121: 'u1', 5120: 'i1'}[a['componentType']]
    nc = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4}[a['type']]
    o = buf + bv.get('byteOffset', 0) + a.get('byteOffset', 0)
    return np.frombuffer(d, dtype=dt, count=a['count'] * nc, offset=o).reshape(-1, nc)

def shell_delta(pos, dose):
    x, y, z = pos[:, 0], pos[:, 1], pos[:, 2]
    ax = np.abs(x); sx = np.sign(x)
    post = 1 - ss(0.01, 0.09, z)          # face traseira/inferior
    # --- casca superior: prateleira arredonda, cintura afunila
    top = ss(1.01, 1.09, y) * (1 - ss(1.13, 1.20, y)) * post
    corner = ss(0.10, 0.20, ax)
    dx = -sx * 0.040 * corner * top
    dy = -0.020 * corner * top
    dz = -0.007 * gauss(ax - 0.155, 0.070) * top
    waist = gauss(y - 1.105, 0.050) * post
    dx -= sx * 0.008 * ss(0.13, 0.24, ax) * waist
    dy -= 0.008 * ss(0.15, 0.26, ax) * waist
    # --- sulco continuo ate o anus (canal estreito + paredes)
    chan = gauss(x, 0.013) * ss(0.895, 0.940, y) * (1 - ss(1.045, 1.105, y))
    dz += 0.018 * chan
    wall = gauss(ax - 0.034, 0.024) * ss(0.90, 0.96, y) * (1 - ss(1.03, 1.09, y))
    dx += sx * 0.011 * wall * post
    dz -= 0.006 * wall * post
    # --- casca inferior: domo por banda, sem plano diagonal
    infer = 1 - ss(-0.10, -0.02, z)        # 1 na face inferior
    dome = gauss(ax - 0.105, 0.066) * gauss(y - 0.852, 0.072)
    dy -= 0.028 * dome * infer
    dz -= 0.020 * dome * (1 - ss(-0.12, -0.04, z))
    dx += sx * 0.008 * dome * infer * (ax - 0.105) / 0.066
    # dobra central sobe (curva sob cada esfera, nao reta)
    dy += 0.014 * gauss(x, 0.052) * gauss(y - 0.832, 0.046) * infer
    dz += 0.008 * gauss(x, 0.040) * gauss(y - 0.845, 0.050) * infer
    # sino inferior pinca + canto externo sobe (silhueta redonda)
    dx -= sx * 0.036 * ss(0.14, 0.24, ax) * gauss(y - 0.852, 0.062) * post
    dy += 0.024 * gauss(ax - 0.205, 0.060) * gauss(y - 0.820, 0.052) * post
    return np.stack([dx, dy, dz], 1) * dose

for pi, dose in ((0, 1.0), (1, 0.7)):
    pr = mesh['primitives'][pi]
    pos = view(pr['attributes']['POSITION']).astype(float)
    dp = view(pr['targets'][0]['POSITION']).astype(float)
    add = shell_delta(pos, dose)
    joints = view(pr['attributes']['JOINTS_0']).astype(int)
    weights = view(pr['attributes']['WEIGHTS_0']).astype(float)
    names = [g['nodes'][j].get('name', '') for j in g['skins'][0]['joints']]
    arm = np.array([any(k in names[j] for k in
                    ('DEF-hand', 'DEF-f_', 'DEF-thumb', 'forearm', 'upper_arm'))
                    for j in range(len(names))])
    arm_w = (weights * arm[joints]).sum(1)
    add *= (1 - ss(0.05, 0.35, arm_w))[:, None]
    # 35% na base (bunda redonda em toda pose), 65% no morph opening
    view(pr['attributes']['POSITION'])[:] = (pos + add * 0.35).astype('<f4')
    view(pr['targets'][0]['POSITION'])[:] = (dp + add * 0.65).astype('<f4')
    print('prim', pi, 'add max mm', np.round(np.abs(add).max(0) * 1000, 1))

# --- patch: anus oval na base + morph; topo vaginal estreita
pr = mesh['primitives'][3]
pos = view(pr['attributes']['POSITION']).astype(float)
col = view(pr['attributes']['COLOR_0']).astype(float)
x, y, z = pos[:, 0], pos[:, 1], pos[:, 2]
ax = np.abs(x); sx = np.sign(x)
vis = ss(0.20, 0.70, col[:, 3])
anus_w = gauss(y - 0.925, 0.020) * vis
new = pos.copy()
new[:, 0] *= 1.0 + 0.70 * anus_w * ss(0.002, 0.010, ax)   # anus mais largo
new[:, 1] = y + (0.925 - y) * 0.32 * anus_w               # achata (oval)
new[:, 2] -= 0.005 * gauss(ax - 0.0075, 0.0032) * gauss(y - 0.925, 0.011) * vis  # anel
new[:, 0] *= 1.0 - 0.10 * gauss(y - 0.898, 0.020) * vis   # topo sem coracao
view(pr['attributes']['POSITION'])[:] = new.astype('<f4')
dp = view(pr['targets'][0]['POSITION']).astype(float)
add = np.zeros_like(pos)
add[:, 0] = sx * 0.0022 * gauss(ax - 0.005, 0.004) * gauss(y - 0.925, 0.012) * vis
add[:, 2] = (0.005 * gauss(x, 0.0024) * gauss(y - 0.925, 0.011)
             - 0.003 * gauss(ax - 0.008, 0.003) * gauss(y - 0.925, 0.011)) * vis
view(pr['targets'][0]['POSITION'])[:] = (dp + add).astype('<f4')
# cor do anus: centro menos escuro/largo (diamante marrom -> rosa)
col2 = view(pr['attributes']['COLOR_0']).astype(float)
aw = gauss(y - 0.925, 0.013) * vis
col2[:, :3] = col2[:, :3] * (1 - 0.45 * aw[:, None]) + np.array([0.72, 0.42, 0.40]) * (0.45 * aw[:, None])
view(pr['attributes']['COLOR_0'])[:] = col2.astype('<f4')
print('patch anus x max mm', round(np.abs(new[:, 0]).max() * 1000, 1))

# canal: topo recolhe p/ dentro no morph (vazava fenda escura
# pelo sulco acima do anus, lido no zoom traseiro)
pr5 = mesh['primitives'][5]
p5 = view(pr5['attributes']['POSITION']).astype(float)
dp5 = view(pr5['targets'][0]['POSITION']).astype(float)
top5 = ss(0.97, 1.07, p5[:, 1])
dp5[:, 2] += 0.055 * top5
dp5[:, 1] -= 0.018 * top5
view(pr5['targets'][0]['POSITION'])[:] = dp5.astype('<f4')
print('canal topo recolhe mm', round(0.055 * top5.max() * 1000, 1))

mesh.setdefault('extras', {})['openingV4'] = 'loop-6e8ea8b'
binario = bytes(d[buf:buf + bln]); js = json.dumps(g).encode()
while len(js) % 4:
    js += b' '
total = 12 + 8 + len(js) + 8 + len(binario)
with open(dst, 'wb') as fh:
    fh.write(struct.pack('<III', 0x46546C67, 2, total))
    fh.write(struct.pack('<II', len(js), 0x4E4F534A)); fh.write(js)
    fh.write(struct.pack('<II', len(binario), 0x004E4942)); fh.write(binario)
print('ok', dst, total)
