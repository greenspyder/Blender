import struct, json, sys
import numpy as np

# Lucas 2026-12-17: vagina saiu do lugar apos mudancas da nadega.
# Medido no GLB: patch y0.835-0.985; faixa posterior y0.86-0.92 projeta
# zmin -0.110/-0.119 contra pele do centro -0.061/-0.071 (~48mm atras),
# pendendo entre as coxas longe do anus (y~0.97). Correcao: recolher a
# face posterior (+z) e subir (+y) a parte baixa, mais forte quanto mais
# baixo/posterior, para a vagina sentar logo abaixo do anus no sulco
# (refs b1/81), sem tocar canal/pele/morph (delta recalculado do aberto).
p = sys.argv[1]
strength = float(sys.argv[2]) if len(sys.argv) > 2 else 1.0
d = bytearray(open(p, 'rb').read())
ln = struct.unpack('<I', d[12:16])[0]
g = json.loads(d[20:20 + ln])
bin_off = 20 + ln + 8

def acc_view(i):
    a = g['accessors'][i]
    bv = g['bufferViews'][a['bufferView']]
    return np.frombuffer(d, dtype='f4', count=a['count'] * 3,
                         offset=bin_off + bv.get('byteOffset', 0) + a.get('byteOffset', 0)).reshape(-1, 3)

def smooth(t):
    t = np.clip(t, 0, 1)
    return t * t * (3 - 2 * t)

def transf(pos):
    pos = pos.astype(np.float64).copy()
    # baixo: 0 no anus (y>=0.965) -> 1 na ponta baixa (y<=0.85)
    low = smooth((0.965 - pos[:, 1]) / 0.115)
    # posterior: 0 na frente (z>=0) -> 1 atras (z<=-0.10)
    post = smooth(-pos[:, 2] / 0.10)
    # faixa inteira comprime p/ cima: anus fixo, ponta baixa sobe 55mm
    pos[:, 1] += 0.055 * (low ** 1.2) * strength
    w = low * post * strength
    pos[:, 2] += 0.042 * w          # recolhe posterior p/ dentro do sulco
    wf = low * (1 - post) * strength
    pos[:, 2] -= 0.030 * wf         # frente nao pende p/ fora
    return pos

for node in g['nodes']:
    if 'mesh' not in node:
        continue
    for prim in g['meshes'][node['mesh']]['primitives']:
        mat = g['materials'][prim['material']].get('name', '') if 'material' in prim else ''
        if 'patch' not in mat:
            continue
        base = acc_view(prim['attributes']['POSITION'])
        orig = base.copy().astype(np.float64)
        new = transf(orig)
        base[:] = new.astype('f4')
        for tgt in prim.get('targets', []):
            delta = acc_view(tgt['POSITION'])
            open_new = transf(orig + delta.astype(np.float64))
            delta[:] = (open_new - new).astype('f4')
        print('patch lugar strength', strength, 'y', round(float(new[:, 1].min()), 3),
              round(float(new[:, 1].max()), 3), 'zmin', round(float(new[:, 2].min()), 3))
        for y0 in [0.84, 0.88, 0.92, 0.96]:
            m = (new[:, 1] >= y0) & (new[:, 1] < y0 + 0.04)
            if m.sum():
                print(f'  y{y0:.2f} n{m.sum()} zmin{new[m, 2].min():.3f}')
open(p, 'wb').write(d)
