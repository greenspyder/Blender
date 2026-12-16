#!/usr/bin/env python3
"""Adapta canais ao tamanho ORIGINAL da peca (Lucas 2026-12-16: nao
diminuir a peca; adaptar o canal). Peca autorada posada: haste
171-362 mm, diametro p50 60-110 mm. Canal vaginal antigo: raio
15,5-18,5 mm, linha central 204 mm. Garganta: raio 19-21,5 mm,
175 mm. Novo: vaginal raio ~48-56 mm, linha central ~250 mm fundo
y~1,10; garganta raio ~50-57 mm, linha central ~215 mm descendo o
pescoco. Substitui prims canal.vaginal/canal.garganta no hibana.glb
mantendo pesos (vaginal DEF-spine rigido; garganta cabeca->pescoco)
e morph opening do introito."""
import sys, json, struct, math
import numpy as np
import importlib.util
spec = importlib.util.spec_from_file_location(
    'ei', '/home/hatch/workspace/scratch/frente5-roupa-interna-2026-12-16/editar_interna.py')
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

def set_prim(mat_name, tube_data, weights_fn, morph=False):
    pos, nrm, col, uv, idx, depth, total = tube_data
    print(mat_name, 'verts', len(pos), 'linha central m', round(float(total), 4),
          'y', round(float(pos[:,1].min()),3), round(float(pos[:,1].max()),3),
          'raio x max mm', round(float(np.abs(pos[:,0]).max())*1000))
    joints = np.zeros((len(pos),4), dtype=np.uint16)
    weights = np.zeros((len(pos),4), dtype=np.float32)
    for i,(p,t) in enumerate(zip(pos,depth)):
        pairs = weights_fn(p,t)
        for k,(jn,w) in enumerate(pairs[:4]):
            joints[i,k] = jidx(jn); weights[i,k] = w
        weights[i] /= max(weights[i].sum(), 1e-6)
    for node in g['nodes']:
        if 'mesh' not in node: continue
        for prim in g['meshes'][node['mesh']]['primitives']:
            mat = g['materials'][prim['material']].get('name') if 'material' in prim else ''
            if mat == mat_name:
                prim['attributes'] = {
                    'POSITION': accessor(pos.astype('<f4'),'VEC3'),
                    'NORMAL': accessor(nrm.astype('<f4'),'VEC3'),
                    'TEXCOORD_0': accessor(uv.astype('<f4'),'VEC2'),
                    'COLOR_0': accessor(col.astype('<f4'),'VEC4'),
                    'JOINTS_0': accessor(joints,'VEC4',comp=5123),
                    'WEIGHTS_0': accessor(weights.astype('<f4'),'VEC4')}
                prim['indices'] = accessor(idx.astype('<u4'),'SCALAR',comp=5125,alvo=34963)
                if morph:
                    dp = np.zeros_like(pos); dn = np.zeros_like(pos)
                    fall = np.exp(-depth/0.12)
                    dp[:,0] = np.sign(pos[:,0])*0.020*fall*np.clip(np.abs(pos[:,0])/0.020,0,1)
                    dp[:,2] = -0.004*fall; dn[:,0] = np.sign(pos[:,0])*0.5*fall
                    prim['targets'] = [{'POSITION': accessor(dp.astype('<f4'),'VEC3'),
                                        'NORMAL': accessor(dn.astype('<f4'),'VEC3')}]
                print('prim', mat_name, 'substituida em', node.get('name'))
                return
    raise SystemExit('prim nao encontrada: ' + mat_name)

vag = ei.tube([(0,0.872,-0.004),(0,0.880,0.014),(0,0.905,0.034),
               (0,0.942,0.046),(0,0.978,0.047),(0,1.008,0.042),
               (0,1.032,0.035),(0,1.055,0.026),(0,1.078,0.016),
               (0,1.096,0.006)],
    radius_fn=lambda t: (0.048 + 0.008*math.sin(min(t*1.15,1)*math.pi)
                         - 0.008*max(0,t-0.85)/0.15) * (0.80+0.20*min(t/0.10,1)),
    ellipse_fn=lambda t: (0.78+0.22*min(t/0.3,1), 0.92+0.08*min(t/0.3,1)),
    rings=48, segs=24, rugae=0.10)
set_prim('canal.vaginal', vag, lambda p,t: [('DEF-spine',1.0)], morph=True)

gar = ei.tube([(0,1.598,0.074),(0,1.594,0.048),(0,1.578,0.022),
               (0,1.545,0.006),(0,1.505,0.000),(0,1.465,0.002),
               (0,1.428,0.006),(0,1.398,0.012)],
    radius_fn=lambda t: 0.050 + 0.007*math.sin(min(t*1.2,1)*math.pi) - 0.008*max(0,t-0.85)/0.15,
    ellipse_fn=lambda t: (1.05,0.95), rings=34, segs=22, rugae=0.06)
def gar_weights(p,t):
    w_neck = min(max((t-0.3)/0.6,0),1)*0.8
    return [('DEF-spine.006',(1-w_neck)*0.65),('DEF-jaw_master',(1-w_neck)*0.35),
            ('DEF-spine.005',w_neck)]
set_prim('canal.garganta', gar, gar_weights)

g['buffers'][0]['byteLength'] = len(binario)
js = json.dumps(g).encode()
while len(js)%4: js += b' '
while len(binario)%4: binario.append(0)
total_len = 12+8+len(js)+8+len(binario)
with open(out,'wb') as f:
    f.write(struct.pack('<III',0x46546C67,2,total_len))
    f.write(struct.pack('<II',len(js),0x4E4F534A)); f.write(js)
    f.write(struct.pack('<II',len(binario),0x004E4942)); f.write(binario)
print('ok',out,total_len)
