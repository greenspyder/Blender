#!/usr/bin/env python3
"""Comum helper domo titjob: accessor sparse-aware, posed LBS+morph do GLB."""
import json, struct, sys
from pathlib import Path
import numpy as np
HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
sys.path.insert(0, str(ROOT / "titjob-prateleira-iso"))
import prateleira_common as pc  # noqa

SRC_V3 = ROOT / "peito-bico-blender-borda-desenhada-2026-12-13/hibana_iso_bico_autorado.glb"
A_DIR = ROOT / "peito-bico-prototipo-a-variantes-2026-12-13"
TABLE = json.load(open(ROOT / "titjob-prateleira-iso/driver_table_prateleira.json"))
MORPHS = pc.MORPHS

def load_raw(p):
    d = Path(p).read_bytes()
    ln = struct.unpack('<I', d[12:16])[0]
    g = json.loads(d[20:20+ln])
    off = 20+ln; bln = struct.unpack('<I', d[off:off+4])[0]
    buf = bytearray(d[off+8:off+8+bln])
    return g, buf

def save_glb(g, buf, out):
    if 'buffers' in g and g['buffers']:
        g['buffers'][0]['byteLength'] = len(buf)
    js = json.dumps(g, separators=(',', ':')).encode()
    js += b' ' * ((4 - len(js) % 4) % 4)
    bb = bytes(buf); bb += b'\0' * ((4 - len(bb) % 4) % 4)
    total = 12 + 8 + len(js) + 8 + len(bb)
    with open(out, 'wb') as f:
        f.write(struct.pack('<III', 0x46546C67, 2, total))
        f.write(struct.pack('<II', len(js), 0x4E4F534A)); f.write(js)
        f.write(struct.pack('<II', len(bb), 0x004E4942)); f.write(bb)

def acc(g, buf, i):
    """Accessor denso ou sparse (morph do corpo e sparse sem bufferView)."""
    a = g['accessors'][i]
    n = {'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4,'MAT4':16}[a['type']]
    dt = {5126:'<f4',5123:'<u2',5125:'<u4',5121:'<u1'}[a['componentType']]
    if 'bufferView' in a:
        bv = g['bufferViews'][a['bufferView']]
        off = bv.get('byteOffset', 0) + a.get('byteOffset', 0)
        stride = bv.get('byteStride')
        if stride and stride != np.dtype(dt).itemsize * n:
            raw = np.frombuffer(buf, dtype=np.uint8, count=stride*a['count'], offset=off).reshape(a['count'], stride)
            out = raw[:, :np.dtype(dt).itemsize*n].copy().view(dt).reshape(a['count'], n)
        else:
            out = np.frombuffer(buf, dtype=dt, count=a['count']*n, offset=off).reshape(a['count'], n).copy()
    else:
        out = np.zeros((a['count'], n), dtype=dt)
    if 'sparse' in a:
        sp = a['sparse']
        ibv = g['bufferViews'][sp['indices']['bufferView']]
        idt = {5123:'<u2',5125:'<u4',5121:'<u1'}[sp['indices']['componentType']]
        idx = np.frombuffer(buf, dtype=idt, count=sp['count'],
                            offset=ibv.get('byteOffset',0)+sp['indices'].get('byteOffset',0))
        vbv = g['bufferViews'][sp['values']['bufferView']]
        vals = np.frombuffer(buf, dtype=dt, count=sp['count']*n,
                             offset=vbv.get('byteOffset',0)+sp['values'].get('byteOffset',0)).reshape(sp['count'], n)
        out[idx] = vals
    return out

def mesh_of(g, name):
    for n in g['nodes']:
        if 'mesh' in n and g['meshes'][n['mesh']].get('name') == name:
            return g['meshes'][n['mesh']]
    raise KeyError(name)

def posed(path, pose, mesh, helper_w=0.0, extra_weights=None):
    """Posed (LBS+morphs do driver; helper_domo_titjob com peso dado)."""
    g, buf, D, *_ = pc.glb_D(path, pc.D_ISO, pose)
    w = pc.driver_weights(TABLE, pc.D_ISO, pose)
    if extra_weights: w.update(extra_weights)
    w['helper_domo_titjob'] = helper_w
    names = mesh_of(g, mesh).get('extras', {}).get('targetNames', [])
    out = []
    for pr in pc.prims_of(g, mesh):
        extra = None
        for i, t in enumerate(pr.get('targets', [])):
            if i < len(names) and w.get(names[i]):
                d = w[names[i]] * acc(g, buf, t['POSITION']).astype(float)
                extra = d if extra is None else extra + d
        # skin_prim usa accessor proprio p/ POSITION/JOINTS/WEIGHTS (densos ok)
        out.append(pc.skin_prim(D, g, buf, pr, extra)[0])
    return out

def prim_A_list(path, pose, mesh):
    g, buf, D, *_ = pc.glb_D(path, pc.D_ISO, pose)
    return [pc.prim_A(D, g, buf, pr)[0] for pr in pc.prims_of(g, mesh)], g, buf
