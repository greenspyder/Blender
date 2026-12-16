#!/usr/bin/env python3
"""Frente5 roupa: restaura o guarda-roupa D-N7 perdido na malha limpa.

- Casaco body.010: push-out ao longo da normal (quadril/costas 9 mm,
  torso 6 mm, mangas 3 mm) — a pele corrigida atravessava o casaco
  (buracos cor-de-pele nas costas/quadril nas 8 poses vestidas).
- Morph `shortened` no casaco: barra sobe p/ cintura (y~1,00), como
  o D-N7 (palco ja aplica por pose; faltava o target na malha limpa).
- Calcinha `panties.001`: faixa da casca da pelve (body.011 prim0)
  com offset 7 mm, pesos copiados, morphs pulled_down (+ variantes
  cum/blow/boner que o palco procura por nome).
"""
import sys, json, struct
import numpy as np

def ss(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)

def main():
    inp, out = sys.argv[1], sys.argv[2]
    d = open(inp, 'rb').read(); ln = struct.unpack('<I', d[12:16])[0]
    g = json.loads(d[20:20 + ln]); off = 20 + ln
    bln = struct.unpack('<I', d[off:off + 4])[0]; binario = bytearray(d[off + 8:off + 8 + bln])
    def acc_arr(i):
        a = g['accessors'][i]; bv = g['bufferViews'][a['bufferView']]
        dt = {5126: '<f4', 5123: '<u2', 5125: '<u4', 5121: '<u1'}[a['componentType']]
        nc = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4}[a['type']]
        return np.frombuffer(bytes(binario), dtype=dt, count=a['count'] * nc,
            offset=bv.get('byteOffset', 0) + a.get('byteOffset', 0)).reshape(a['count'], nc).copy()
    def append(dados, alvo=None):
        while len(binario) % 4: binario.append(0)
        o = len(binario); binario.extend(dados)
        bv = {'buffer': 0, 'byteOffset': o, 'byteLength': len(dados)}
        if alvo: bv['target'] = alvo
        g['bufferViews'].append(bv); return len(g['bufferViews']) - 1
    def accessor(arr, tipo, comp=5126, alvo=34962):
        arr = np.ascontiguousarray(arr)
        bv = append(arr.tobytes(), alvo)
        a = {'bufferView': bv, 'componentType': comp, 'count': len(arr), 'type': tipo}
        if tipo == 'VEC3' and comp == 5126:
            a['min'] = [float(v) for v in arr.min(0)]; a['max'] = [float(v) for v in arr.max(0)]
        g['accessors'].append(a); return len(g['accessors']) - 1
    nodes = {n.get('name'): n for n in g['nodes']}
    # ---- casaco: push-out + shortened ----
    coat = g['meshes'][nodes['body.010']['mesh']]
    coat.setdefault('extras', {})['targetNames'] = ['shortened']
    coat['weights'] = [0.0]
    for pi, prim in enumerate(coat['primitives']):
        pos = acc_arr(prim['attributes']['POSITION']).astype(float)
        nrm = acc_arr(prim['attributes']['NORMAL']).astype(float)
        x, y = pos[:, 0], pos[:, 1]
        push = 0.003 + 0.006 * (1 - ss(1.05, 1.30, y)) + 0.003 * (1 - ss(0.95, 1.10, y))
        push *= 1 - 0.55 * ss(0.24, 0.34, np.abs(x)) * ss(1.15, 1.35, y)  # mangas menos
        push += 0.009 * ss(-0.25, -0.7, nrm[:, 2]) * ss(0.85, 1.0, y) * (1 - ss(1.40, 1.55, y))  # costas
        pos2 = pos + nrm * push[:, None]
        prim['attributes']['POSITION'] = accessor(pos2.astype('<f4'), 'VEC3')
        # shortened: abaixo da cintura comprime p/ barra em y=1,005
        dy = np.zeros(len(pos))
        below = y < 1.005
        dy[below] = (1.005 + (y[below] - 0.778) * 0.06) - y[below]
        blend = ss(1.005, 1.10, y)
        dy = dy * (1 - blend) + np.where(below, dy, 0.0) * 0.0
        dp = np.zeros_like(pos); dp[:, 1] = dy
        prim['targets'] = [{'POSITION': accessor(dp.astype('<f4'), 'VEC3'),
                            'NORMAL': accessor(np.zeros_like(pos).astype('<f4'), 'VEC3')}]
        print('casaco prim', pi, 'push mm', round(float(push.max() * 1000), 1),
              'shortened verts', int((np.abs(dy) > 0.001).sum()))
    # ---- calcinha da faixa da pelve ----
    shell = g['meshes'][nodes['body.011']['mesh']]['primitives'][0]
    pos = acc_arr(shell['attributes']['POSITION']).astype(float)
    nrm = acc_arr(shell['attributes']['NORMAL']).astype(float)
    idx = acc_arr(shell['indices']).reshape(-1, 3)
    x, y, z = pos[:, 0], pos[:, 1], pos[:, 2]
    # faixa: cintura y<0,985; abertura da perna diagonal (mais alta no lado)
    y_low = 0.845 + 0.55 * np.maximum(np.abs(x) - 0.05, 0) ** 1.2 - 0.055 * ss(0.0, -0.08, z)
    inband = (y > y_low) & (y < 1.0) & (np.abs(x) < 0.27)
    tri_ok = inband[idx].all(1)
    tris = idx[tri_ok]
    used = np.unique(tris)
    remap = -np.ones(len(pos), dtype=int); remap[used] = np.arange(len(used))
    ppos = pos[used] + nrm[used] * 0.0095
    print('calcinha verts', len(used), 'tris', len(tris))
    def sub_attr(name, tipo, comp=5126):
        arr = acc_arr(shell['attributes'][name])[used]
        return accessor(arr.astype('<f4') if comp == 5126 else arr, tipo, comp=comp)
    g['materials'].append({'name': 'panties.white', 'doubleSided': True,
        'pbrMetallicRoughness': {'baseColorFactor': [0.93, 0.93, 0.95, 1.0],
                                 'roughnessFactor': 0.85, 'metallicFactor': 0.0}})
    def pulled_delta(down):
        yy = pos[used][:, 1]; xx = pos[used][:, 0]
        k = 1.0 - 0.35 * ss(0.90, 0.985, yy)
        dp = np.zeros_like(ppos)
        dp[:, 1] = -down * k
        dp[:, 0] = np.sign(xx) * 0.012 * k
        return dp
    targets = []
    for down in [0.17, 0.15, 0.15, 0.14]:
        targets.append({'POSITION': accessor(pulled_delta(down).astype('<f4'), 'VEC3'),
                        'NORMAL': accessor(np.zeros_like(ppos).astype('<f4'), 'VEC3')})
    prim = {'attributes': {
                'POSITION': accessor(ppos.astype('<f4'), 'VEC3'),
                'NORMAL': sub_attr('NORMAL', 'VEC3'),
                'TEXCOORD_0': sub_attr('TEXCOORD_0', 'VEC2'),
                'JOINTS_0': accessor(acc_arr(shell['attributes']['JOINTS_0'])[used], 'VEC4', comp=5123),
                'WEIGHTS_0': sub_attr('WEIGHTS_0', 'VEC4')},
            'indices': accessor(remap[tris].reshape(-1).astype('<u4'), 'SCALAR', comp=5125, alvo=34963),
            'material': len(g['materials']) - 1, 'targets': targets}
    g['meshes'].append({'name': 'panties.001', 'primitives': [prim],
        'extras': {'targetNames': ['pulled_down', 'pulled_down_cum',
                                  'pulled_down_blow', 'pulled_down_boner']},
        'weights': [0.0, 0.0, 0.0, 0.0]})
    body_node = nodes['body.011']
    g['nodes'].append({'name': 'panties.001', 'mesh': len(g['meshes']) - 1,
                       'skin': body_node.get('skin', 0)})
    # pendura no mesmo pai do body.011
    for n in g['nodes']:
        if 'children' in n and g['nodes'].index(body_node) in n['children']:
            n['children'].append(len(g['nodes']) - 1)
            break
    g['buffers'][0]['byteLength'] = len(binario)
    js = json.dumps(g).encode()
    while len(js) % 4: js += b' '
    while len(binario) % 4: binario.append(0)
    total = 12 + 8 + len(js) + 8 + len(binario)
    with open(out, 'wb') as f:
        f.write(struct.pack('<III', 0x46546C67, 2, total))
        f.write(struct.pack('<II', len(js), 0x4E4F534A)); f.write(js)
        f.write(struct.pack('<II', len(binario), 0x004E4942)); f.write(binario)
    print('ok', out, total)

if __name__ == '__main__':
    main()
