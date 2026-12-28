#!/usr/bin/env python3
"""Migracao Hibana fonte: base hibana.base.glb intacta + funcional transplantado
do GLB vigente (boca.fonte/anel reposicionados, morphs cabeca/nadega/opening
por NN, delta de repouso peito H16/nadega mascarado). Env MIGRA_* variantes."""
import json, struct, os, sys, copy
import numpy as np
from scipy.spatial import cKDTree

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.environ.get("MIGRA_SRC", os.path.join(HERE, "hibana.base.glb"))
CUR = os.environ["MIGRA_CUR"]  # GLB vigente (saida do bake pre-migracao)
OUT = sys.argv[1]
E = lambda k, d: float(os.environ.get(k, d))

def load(p):
    d = open(p, 'rb').read(); ln = struct.unpack('<I', d[12:16])[0]
    g = json.loads(d[20:20+ln]); bo = 20+ln
    bl = struct.unpack('<I', d[bo:bo+4])[0]
    return g, bytearray(d[bo+8:bo+8+bl])

DT = {5126:'f4',5123:'u2',5125:'u4',5121:'u1',5120:'i1',5122:'i2'}
NC = {'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4}
def acc(g, b, i):
    a = g['accessors'][i]; bv = g['bufferViews'][a['bufferView']]
    return np.frombuffer(bytes(b), dtype=DT[a['componentType']],
        count=a['count']*NC[a['type']],
        offset=bv.get('byteOffset',0)+a.get('byteOffset',0)).reshape(-1, NC[a['type']]).copy()

g, binb = load(SRC)
cg, cbin = load(CUR)

def add_acc(values, typ):
    values = np.ascontiguousarray(values, dtype='f4')
    off = len(binb); binb.extend(values.tobytes())
    while len(binb) % 4: binb.append(0)
    g['bufferViews'].append({'buffer':0,'byteOffset':off,'byteLength':values.nbytes})
    a = {'bufferView':len(g['bufferViews'])-1,'componentType':5126,'count':len(values),'type':typ}
    if typ == 'VEC3':
        a['min'] = [float(x) for x in values.min(0)]; a['max'] = [float(x) for x in values.max(0)]
    g['accessors'].append(a)
    return len(g['accessors'])-1

def add_idx(values):
    values = np.ascontiguousarray(values.reshape(-1), dtype='u4')
    off = len(binb); binb.extend(values.tobytes())
    while len(binb) % 4: binb.append(0)
    g['bufferViews'].append({'buffer':0,'byteOffset':off,'byteLength':values.nbytes})
    g['accessors'].append({'bufferView':len(g['bufferViews'])-1,'componentType':5125,
                           'count':len(values),'type':'SCALAR'})
    return len(g['accessors'])-1

def write_pos(mesh_i, prim_j, pos):
    """substitui POSITION por novo accessor (min/max certos)"""
    g['meshes'][mesh_i]['primitives'][prim_j]['attributes']['POSITION'] = add_acc(pos, 'VEC3')

def pool(cmesh, morph=None):
    """verts (e delta do morph) de todas as prims do mesh vigente"""
    names = cg['meshes'][cmesh].get('extras',{}).get('targetNames',[])
    P, D = [], []
    for pr in cg['meshes'][cmesh]['primitives']:
        P.append(acc(cg, cbin, pr['attributes']['POSITION']))
        if morph:
            D.append(acc(cg, cbin, pr['targets'][names.index(morph)]['POSITION']))
    return np.vstack(P), (np.vstack(D) if morph else None)

def transfer(cmesh, morph, smesh, cap=0.06):
    """delta do morph vigente -> prims da fonte por NN; devolve lista por prim"""
    P, D = pool(cmesh, morph)
    tree = cKDTree(P)
    out = []
    for pr in g['meshes'][smesh]['primitives']:
        pos = acc(g, binb, pr['attributes']['POSITION'])
        dist, idx = tree.query(pos)
        d = D[idx].copy()
        d[dist > cap] = 0
        out.append(d)
    return out

def set_morphs(smesh, morph_deltas):
    """morph_deltas: {nome: [delta por prim]}; substitui targets do mesh"""
    names = list(morph_deltas)
    for j, pr in enumerate(g['meshes'][smesh]['primitives']):
        pr['targets'] = [{'POSITION': add_acc(morph_deltas[n][j], 'VEC3')} for n in names]
    g['meshes'][smesh].setdefault('extras', {})['targetNames'] = names
    # weights default zero no node
    for n in g['nodes']:
        if n.get('mesh') == smesh:
            n['weights'] = [0.0]*len(names)

# ---- 1. morphs cabeca (mesh7) ----
if E('MIGRA_HEAD_MORPH', 1):
    md = {m: transfer(7, m, 7) for m in
          ['palpebra_semicerrada','bochecha_contato','sorriso','boca_abre','boca_haste']}
    set_morphs(7, md)
    print("head morphs ok")

# ---- 2. morphs corpo mesh3 (opening vigente + nadega_massa) e dress mesh4 ----
if E('MIGRA_BODY_MORPH', 1):
    md = {'opening': transfer(3, 'opening', 3, cap=0.08),
          'nadega_massa': transfer(3, 'nadega_massa', 3, cap=0.08)}
    set_morphs(3, md)
    set_morphs(4, {'nadega_massa': transfer(4, 'nadega_massa', 4, cap=0.08)})
    print("body morphs ok")

# ---- 3. delta de repouso mascarado: peitos H16 + nadega ----
def rest_delta(smesh, mask_fn, dose, cap=0.05):
    P, _ = pool(smesh)
    tree = cKDTree(P)
    for j, pr in enumerate(g['meshes'][smesh]['primitives']):
        pos = acc(g, binb, pr['attributes']['POSITION'])
        dist, idx = tree.query(pos)
        delta = (P[idx] - pos)
        m = mask_fn(pos) * dose
        m[dist > cap] = 0
        if m.max() > 0:
            write_pos(smesh, j, pos + delta * m[:, None])
            print(f"rest_delta mesh{smesh} prim{j} maxmask={m.max():.2f} moved={int((m>0.01).sum())}")

def smooth(a, b, x):
    t = np.clip((x-a)/(b-a), 0, 1); return t*t*(3-2*t)

if E('MIGRA_BREAST', 1):
    # peito: y1.22-1.45, frente z>0.02, |x|<0.17
    rest_delta(3, lambda p: smooth(1.20,1.30,p[:,1])*(1-smooth(1.42,1.50,p[:,1]))
               * smooth(0.0,0.05,p[:,2])*(1-smooth(0.15,0.20,np.abs(p[:,0]))),
               E('MIGRA_BREAST', 1))
if E('MIGRA_BUTT', 1):
    # nadega: y0.72-1.08, tras z<-0.02
    rest_delta(3, lambda p: smooth(0.70,0.82,p[:,1])*(1-smooth(1.02,1.12,p[:,1]))
               * smooth(0.0,0.05,-p[:,2]),
               E('MIGRA_BUTT', 1))

# ---- 4. transplante boca.fonte/anel reposicionados na boca da fonte ----
# boca fonte: labios z max 0.156, centro y~1.580; boca vigente centro z~0.11
DZ = E('MIGRA_BOCA_DZ', 0.048); SX = E('MIGRA_BOCA_SX', 1.95)  # julgados na folha 2026-12-28
DY = E('MIGRA_BOCA_DY', 0.005); SY = E('MIGRA_BOCA_SY', 1.0)
mat_map = {}
def copy_mat(ci):
    if ci in mat_map: return mat_map[ci]
    g['materials'].append(copy.deepcopy(cg['materials'][ci]))
    mat_map[ci] = len(g['materials'])-1
    return mat_map[ci]

for cmesh in (11, 12):
    cm = cg['meshes'][cmesh]
    names = cm.get('extras',{}).get('targetNames',[])
    prims = []
    for pr in cm['primitives']:
        attrs = {}
        for k, ai in pr['attributes'].items():
            v = acc(cg, cbin, ai)
            if k == 'POSITION':
                v = v.copy(); v[:,0] *= SX; v[:,1] = 1.586 + (v[:,1]-1.586)*SY + DY; v[:,2] += DZ
                attrs[k] = add_acc(v, 'VEC3')
            elif k in ('NORMAL','COLOR_0'):
                attrs[k] = add_acc(v, 'VEC3' if v.shape[1]==3 else 'VEC4')
            elif k == 'JOINTS_0':
                off = len(binb); raw = np.ascontiguousarray(v, dtype='u1')
                binb.extend(raw.tobytes())
                while len(binb) % 4: binb.append(0)
                g['bufferViews'].append({'buffer':0,'byteOffset':off,'byteLength':raw.nbytes})
                g['accessors'].append({'bufferView':len(g['bufferViews'])-1,'componentType':5121,
                                       'count':len(v),'type':'VEC4'})
                attrs[k] = len(g['accessors'])-1
            elif k == 'WEIGHTS_0':
                attrs[k] = add_acc(v, 'VEC4')
        targets = []
        for t in pr.get('targets', []):
            d = acc(cg, cbin, t['POSITION']).copy(); d[:,0] *= SX; d[:,1] *= SY
            targets.append({'POSITION': add_acc(d, 'VEC3')})
        prims.append({'attributes':attrs,'indices':add_idx(acc(cg,cbin,pr['indices'])),
                      'material':copy_mat(pr['material']),'targets':targets})
    g['meshes'].append({'name':cm['name'],'primitives':prims,
                        'extras':{'targetNames':names}})
    node = {'name':cm['name'],'mesh':len(g['meshes'])-1,'skin':0,
            'weights':[0.0]*len(names)}
    g['nodes'].append(node)
    # pendura no mesmo pai dos nodes com mesh da fonte (raiz chars)
    root = g['scenes'][0]['nodes'][0]
    g['nodes'][root].setdefault('children', []).append(len(g['nodes'])-1)
    print("transplant", cm['name'])

# identidade opcional: cabelo preto / olho marrom sobre forma fonte
if E('MIGRA_HAIR_DARK',1):
    for m in g['materials']:
        if m.get('name','').startswith('hair.sam'):
            m.setdefault('pbrMetallicRoughness',{})['baseColorFactor']=[0.015,0.013,0.02,1.0]
if E('MIGRA_EYE_BROWN',1):
    for m in g['materials']:
        if m.get('name') in ('eyes.002','eye.white.002'):
            m.setdefault('pbrMetallicRoughness',{})['baseColorFactor']=[0.45,0.22,0.08,1.0]
g['buffers'][0]['byteLength'] = len(binb)
js = json.dumps(g, separators=(',',':')).encode()
js += b' ' * ((-len(js)) % 4)
with open(OUT,'wb') as f:
    f.write(b'glTF' + struct.pack('<II',2,12+8+len(js)+8+len(binb)))
    f.write(struct.pack('<I',len(js)) + b'JSON' + js)
    f.write(struct.pack('<I',len(binb)) + b'BIN\x00' + bytes(binb))
print("OUT", OUT, len(binb))
