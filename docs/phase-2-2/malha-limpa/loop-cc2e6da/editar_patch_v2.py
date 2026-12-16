#!/usr/bin/env python3
"""Loop cc2e6da: patch opening sem coracao (Lucas insatisfeito).

One-shot sobre hibana.glb (marca extras.patchV2 impede reaplicar).
Diagnostico medido: rosa fechado 12,8 mm -> aberto 30,0 mm de largura
em ~46 mm de altura vaginal (razao 1,5; ref 81 ~2,5-3), cor uniforme
saturada pela escala do palco. Correcao so no delta do morph opening
e na cor COLOR_0 do patch (prim 3, mesh 3):
- morph: centro rosa estreita (largura aberta ~19 mm), segmento
  vaginal alonga 12% em Y, anus (y>0,905) quase intacto e menor;
- relevo no morph: cristas dos labios internos protrudem (-z),
  fenda central recua (+z), anel do anus protrude leve, centro recua;
- cor: borda externa palida pele-rosada, labio interno rosa,
  fenda central escura, anus anel palido + centro escuro pequeno.
  Fechado le discreto (fenda fina), aberto le folha vertical.
Uso: editar_patch_v2.py <entrada.glb> <saida.glb>
"""
import json, struct, sys
import numpy as np

def ss(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
def gauss(d, s): return np.exp(-0.5 * (d / s) ** 2)

src, dst = sys.argv[1], sys.argv[2]
d = bytearray(open(src, 'rb').read()); ln = struct.unpack('<I', d[12:16])[0]
g = json.loads(d[20:20 + ln]); off = 20 + ln; bln = struct.unpack('<I', d[off:off + 4])[0]
buf = off + 8
mesh = g['meshes'][3]
if mesh.get('extras', {}).get('patchV2'):
    print('ja aplicado'); sys.exit(0)
def view(ai):
    a = g['accessors'][ai]; bv = g['bufferViews'][a['bufferView']]
    dt = {5126: '<f4', 5123: '<u2', 5125: '<u4'}[a['componentType']]
    nc = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4}[a['type']]
    o = buf + bv.get('byteOffset', 0) + a.get('byteOffset', 0)
    return np.frombuffer(d, dtype=dt, count=a['count'] * nc, offset=o).reshape(-1, nc)

prim = mesh['primitives'][3]
pos = view(prim['attributes']['POSITION']).astype(float)
col = view(prim['attributes']['COLOR_0']).astype(float)
dp = view(prim['targets'][0]['POSITION']).astype(float)
dn = view(prim['targets'][0]['NORMAL']).astype(float)
q = pos + dp
x, y = pos[:, 0], pos[:, 1]; ax = np.abs(x)
pink = np.clip((col[:, 0] - col[:, 1]) / 0.28, 0, 1) * ss(0.25, 0.75, col[:, 3])
vis = ss(0.20, 0.70, col[:, 3])
anus = ss(0.905, 0.925, y)
vag = (1 - anus) * ss(0.83, 0.85, y)

# --- base: mound coracao -> folha vertical (todas as poses) ---
pos_new = pos.copy()
kx_base = 1.0 - vis * (0.38 * pink * vag + 0.30 * pink * anus + 0.12 * (1 - pink))
pos_new[:, 0] *= kx_base
pos_new[:, 1] = 0.867 + (pos_new[:, 1] - 0.867) * (1.0 + vis * pink * vag * 0.10)
# --- morph: estreita centro rosa, alonga vagina, anus menor ---
kx = 1.0 - vis * (0.50 * pink * vag + 0.45 * pink * anus)
q[:, 0] *= kx
# alonga segmento vaginal em torno de y=0,867 (so rosa/visivel)
stretch = 1.0 + vis * pink * vag * 0.08
q[:, 1] = 0.867 + (q[:, 1] - 0.867) * stretch
# relevo: crista interna protrude, fenda recua; anus anel/centro
tv = (y - 0.867) / 0.030; env_v = np.clip(1 - tv * tv, 0, None) ** 0.6
ta = (y - 0.925) / 0.011; env_a = np.clip(1 - ta * ta, 0, None) ** 0.7
relief = (-0.006 * gauss(ax - 0.0055, 0.0022)
          + 0.008 * gauss(x, 0.0028)) * env_v * vag \
         + (-0.003 * gauss(ax - 0.0045, 0.0018)
            + 0.004 * gauss(x, 0.0020)) * env_a
q[:, 2] += relief * vis
view(prim['attributes']['POSITION'])[:] = pos_new.astype('<f4')
view(prim['targets'][0]['POSITION'])[:] = (q - pos_new).astype('<f4')
dn[:, 0] *= 0.6
dn[:, 2] += (-0.20 * env_v * gauss(ax - 0.0055, 0.003)
             + 0.25 * env_v * gauss(x, 0.003)) * vis
view(prim['targets'][0]['NORMAL'])[:] = dn.astype('<f4')

# --- cor: palido fora, rosa dentro, fenda escura, anus discreto ---
new = col.copy()
outer = np.array([0.93, 0.70, 0.62])   # pele rosada palida
inner = np.array([0.86, 0.56, 0.53])   # labio interno rosa
deep  = np.array([0.45, 0.20, 0.22])   # fenda/interior escuro
# base por distancia ao centro (fechado) e pink
t_in = np.clip(pink * 1.15, 0, 1)[:, None]
base = outer[None, :] * (1 - t_in) + inner[None, :] * t_in
# fenda central vaginal escura e fina
slit = gauss(x, 0.0022) * env_v * vag
base = base * (1 - 0.85 * slit[:, None]) + deep[None, :] * (0.85 * slit[:, None])
# anus: anel palido, centro escuro pequeno
aring = gauss(ax - 0.0045, 0.0025) * env_a
acent = gauss(x, 0.0018) * env_a
base = base * (1 - 0.55 * aring[:, None]) + outer[None, :] * (0.55 * aring[:, None])
base = base * (1 - 0.80 * acent[:, None]) + deep[None, :] * (0.80 * acent[:, None])
w = vis[:, None]
new[:, :3] = col[:, :3] * (1 - w) + base * w
view(prim['attributes']['COLOR_0'])[:] = new.astype('<f4')

# medidas aberto 0,88
qq = pos_new + (q - pos_new) * 0.62
rosa = (col[:, 3] > 0.35) & (col[:, 0] > 0.08) & (col[:, 0] > col[:, 1] * 1.5)
for nome, m in [('rosa', rosa), ('rosa_vag', rosa & (y < 0.905)), ('rosa_anus', rosa & (y >= 0.905))]:
    if m.sum():
        print(nome, 'aberto0.62 w mm %.1f h mm %.1f' % (
            (qq[m, 0].max() - qq[m, 0].min()) * 1000,
            (qq[m, 1].max() - qq[m, 1].min()) * 1000))
mesh.setdefault('extras', {})['patchV2'] = 'cc2e6da'
binario = bytes(d[buf:buf + bln])
js = json.dumps(g).encode()
while len(js) % 4: js += b' '
total = 12 + 8 + len(js) + 8 + len(binario)
with open(dst, 'wb') as fh:
    fh.write(struct.pack('<III', 0x46546C67, 2, total))
    fh.write(struct.pack('<II', len(js), 0x4E4F534A)); fh.write(js)
    fh.write(struct.pack('<II', len(binario), 0x004E4942)); fh.write(binario)
print('ok', dst, total)
