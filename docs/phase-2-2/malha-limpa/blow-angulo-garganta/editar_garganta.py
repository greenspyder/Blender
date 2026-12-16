#!/usr/bin/env python3
"""Garganta dentro de cabeca/pescoco (Lucas 2026-12-16: garganta nao
sair do rosto; peca dobra so inserida, fora reta e dura).

Tubo antigo: entrada (0,1.598,0.074) raio 50-57mm x+-63mm topo
y1.648 — lia saindo pelo rosto no raio-X. Novo: entrada na boca
(0,1.580,0.120) (labios repouso y1.575-1.586 z0.138-0.156), curva
p/ tras/baixo pelo pescoco ate (0,1.390,0.020), raio 30->43->34mm,
elipse x0.80 (largura max ~69mm). Pesos cabeca/mandibula -> pescoco
(spine.005) -> costas (spine.004): o tubo dobra junto com o pitch
do rosto p/ cima sem sair do pescoco. So substitui prim canal.garganta.
"""
import sys, json, struct, math, os
import numpy as np
import importlib.util
spec = importlib.util.spec_from_file_location(
    'ei', os.path.join(os.path.dirname(__file__), '..', 'interna', 'editar_interna.py'))
ei = importlib.util.module_from_spec(spec); spec.loader.exec_module(ei)

inp, out = sys.argv[1], sys.argv[2]
d = open(inp, 'rb').read(); ln = struct.unpack('<I', d[12:16])[0]
g = json.loads(d[20:20+ln]); off = 20+ln
bln = struct.unpack('<I', d[off:off+4])[0]
binario = bytearray(d[off+8:off+8+bln])

def append(dados, alvo=None):
    while len(binario) % 4: binario.append(0)
    o = len(binario); binario.extend(dados)
    bv = {'buffer': 0, 'byteOffset': o, 'byteLength': len(dados)}
    if alvo: bv['target'] = alvo
    g['bufferViews'].append(bv); return len(g['bufferViews'])-1

def accessor(arr, tipo, comp=5126, alvo=34962):
    arr = np.ascontiguousarray(arr)
    bv = append(arr.tobytes(), alvo)
    a = {'bufferView': bv, 'componentType': comp, 'count': len(arr), 'type': tipo}
    if tipo == 'VEC3' and comp == 5126:
        a['min'] = [float(v) for v in arr.min(0)]
        a['max'] = [float(v) for v in arr.max(0)]
    g['accessors'].append(a); return len(g['accessors'])-1

skin = g['skins'][0]
names = [g['nodes'][j].get('name') for j in skin['joints']]
def jidx(n): return names.index(n)

gar = ei.tube([(0,1.580,0.120),(0,1.575,0.070),(0,1.555,0.030),
               (0,1.520,0.010),(0,1.475,0.005),(0,1.430,0.010),
               (0,1.390,0.020)],
    radius_fn=lambda t: 0.030 + 0.013*math.sin(min(t*1.15,1)*math.pi)
                        - 0.006*max(0,t-0.85)/0.15,
    ellipse_fn=lambda t: (0.80, 1.0), rings=34, segs=22, rugae=0.05)
pos, nrm, col, uv, idx, depth, total = gar
print('garganta verts', len(pos), 'linha central m', round(float(total),4),
      'y', round(float(pos[:,1].min()),3), round(float(pos[:,1].max()),3),
      'x+-mm', round(float(np.abs(pos[:,0]).max())*1000),
      'z', round(float(pos[:,2].min()),3), round(float(pos[:,2].max()),3))

KEYS = [(0.0,  {'DEF-jaw_master':0.35,'DEF-spine.006':0.65}),
        (0.35, {'DEF-spine.006':0.35,'DEF-spine.005':0.65}),
        (0.70, {'DEF-spine.005':0.75,'DEF-spine.004':0.25}),
        (1.0,  {'DEF-spine.005':0.50,'DEF-spine.004':0.50})]
def gar_weights(t):
    for (t0,w0),(t1,w1) in zip(KEYS, KEYS[1:]):
        if t <= t1:
            k = (t-t0)/max(t1-t0,1e-6)
            bones = set(w0)|set(w1)
            return [(b, w0.get(b,0)*(1-k)+w1.get(b,0)*k) for b in bones]
    return list(KEYS[-1][1].items())

joints = np.zeros((len(pos),4), dtype=np.uint16)
weights = np.zeros((len(pos),4), dtype=np.float32)
for i,t in enumerate(depth):
    for k,(jn,w) in enumerate(gar_weights(float(t))[:4]):
        joints[i,k] = jidx(jn); weights[i,k] = w
    weights[i] /= max(weights[i].sum(), 1e-6)

done = False
for node in g['nodes']:
    if 'mesh' not in node: continue
    for prim in g['meshes'][node['mesh']]['primitives']:
        mat = g['materials'][prim['material']].get('name') if 'material' in prim else ''
        if mat == 'canal.garganta':
            prim['attributes'] = {
                'POSITION': accessor(pos.astype('<f4'),'VEC3'),
                'NORMAL': accessor(nrm.astype('<f4'),'VEC3'),
                'TEXCOORD_0': accessor(uv.astype('<f4'),'VEC2'),
                'COLOR_0': accessor(col.astype('<f4'),'VEC4'),
                'JOINTS_0': accessor(joints,'VEC4',comp=5123),
                'WEIGHTS_0': accessor(weights.astype('<f4'),'VEC4')}
            prim['indices'] = accessor(idx.astype('<u4'),'SCALAR',comp=5125,alvo=34963)
            prim.pop('targets', None)
            print('prim canal.garganta substituida em', node.get('name'))
            done = True
if not done:
    raise SystemExit('prim canal.garganta nao encontrada')

g['buffers'][0]['byteLength'] = len(binario)
js = json.dumps(g).encode()
while len(js)%4: js += b' '
while len(binario)%4: binario.append(0)
total_len = 12+8+len(js)+8+len(binario)
with open(out,'wb') as f:
    f.write(struct.pack('<III',0x46546C67,2,total_len))
    f.write(struct.pack('<II',len(js),0x4E4F534A)); f.write(js)
    f.write(struct.pack('<II',len(binario),0x004E4942)); f.write(binario)
print('ok', out, total_len)
