#!/usr/bin/env python3
"""Barriga + patch vagina/anus sobre malha limpa v2 (4cb1194b), scratch.
- Cintura: alarga x gaussiano (pico +13% y=1.235), transicao cintura->quadril
  continua; y<1.0 intocado (volume nadegas preservado, assert).
- Barriga perfil: reduz bulge frontal y1.10-1.18 (zmax ~0.112 << peito H16 0.175).
- Umbigo: aprofunda/alarga depressao existente (y~1.174) + tint.
- Normais suaves recalculadas na faixa torso/pelve (faixa cintura = normal).
- Patch: relevo labios/sulco + anel anal (<=3.2mm, sem cratera) e prim
  duplicada com material rosado (interior) / tint umbigo, skinning copiado.
Uso: build_barriga_patch.py <in.glb> <out.glb>
"""
import json, struct, sys
import numpy as np

src, dst = sys.argv[1], sys.argv[2]
d = open(src, 'rb').read()
ln = struct.unpack('<I', d[12:16])[0]
g = json.loads(d[20:20+ln])
off = 20 + ln
bln = struct.unpack('<I', d[off:off+4])[0]
buf = bytearray(d[off+8:off+8+bln])

DT = {5126: 'f4', 5123: 'u2', 5125: 'u4', 5121: 'u1'}
NC = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4}

def acc_arr(i):
    a = g['accessors'][i]; bv = g['bufferViews'][a['bufferView']]
    s = bv.get('byteOffset', 0) + a.get('byteOffset', 0)
    return np.frombuffer(bytes(buf), dtype=DT[a['componentType']],
                         count=a['count']*NC[a['type']], offset=s).reshape(-1, NC[a['type']]).copy(), s

def write_acc(i, arr):
    a = g['accessors'][i]; bv = g['bufferViews'][a['bufferView']]
    s = bv.get('byteOffset', 0) + a.get('byteOffset', 0)
    raw = arr.astype(DT[a['componentType']]).tobytes()
    assert len(raw) == a['count']*NC[a['type']]*np.dtype(DT[a['componentType']]).itemsize
    buf[s:s+len(raw)] = raw
    if a['type'] == 'VEC3' and 'min' in a:
        a['min'] = arr.min(0).tolist(); a['max'] = arr.max(0).tolist()

def gauss(v, c, s): return np.exp(-0.5*((v-c)/s)**2)
def sstep(v, a, b):
    t = np.clip((v-a)/(b-a), 0, 1); return t*t*(3-2*t)

mesh = g['meshes'][3]  # body.011
prim0, prim1 = mesh['primitives'][0], mesh['primitives'][1]
pos, _ = acc_arr(prim0['attributes']['POSITION']); pos = pos.astype(np.float64)
nor, _ = acc_arr(prim0['attributes']['NORMAL']); nor = nor.astype(np.float64)
orig = pos.copy()
x, y, z = pos[:, 0], pos[:, 1], pos[:, 2]

# --- cintura (prim0+prim1): alarga, taper p/ nao tocar peito/braco/quadril baixo
def waist_factor(px, py):
    band = 0.13*gauss(py, 1.235, 0.085) + 0.045*gauss(py, 1.09, 0.065)
    band *= sstep(py, 1.005, 1.06) * (1 - sstep(py, 1.255, 1.29))
    band *= 1 - sstep(np.abs(px), 0.17, 0.25)   # bracos fora
    return 1 + band

pos[:, 0] = x * waist_factor(x, y)
x = pos[:, 0]

# --- barriga perfil + umbigo (so frontal)
front = sstep(nor[:, 2], 0.35, 0.75) * sstep(y, 0.99, 1.02) * sstep(z, 0.03, 0.06) * (1 - sstep(np.abs(x), 0.07, 0.11))
dz = (-0.0075*gauss(y, 1.165, 0.045) - 0.0040*gauss(y, 1.10, 0.05)
      + 0.0025*gauss(y, 1.03, 0.04)) * front
nav = np.exp(-(x/0.010)**2 - ((y-1.174)/0.013)**2)
rim = np.exp(-((np.sqrt((x/0.016)**2 + ((y-1.174)/0.020)**2) - 1)/0.45)**2)
dz += (-0.0028*nav + 0.0012*rim) * sstep(nor[:, 2], 0.3, 0.7)
pos[:, 2] += 0*dz  # barriga real e prim1 (casca torso); prim0 sem faces frontais

# --- patch relevo (ao longo da normal)
disp = np.zeros(len(pos))
vg = sstep(z, 0.005, 0.03)                                   # frente/perineo
disp += 0.0028*np.exp(-((np.abs(x)-0.017)/0.009)**2)*gauss(y, 0.855, 0.045)*vg   # labios
disp -= 0.0032*np.exp(-(x/0.006)**2)*gauss(y, 0.850, 0.040)*vg                  # sulco
disp += 0.0020*np.exp(-(x/0.030)**2)*gauss(y, 0.905, 0.030)*vg                  # monte
r_an = np.sqrt(x**2 + (y-0.935)**2)
back = (1 - sstep(z, 0.0, 0.025)) * sstep(z, -0.035, -0.02)
disp += (0.0018*np.exp(-((r_an-0.011)/0.006)**2)
         - 0.0022*np.exp(-(r_an/0.007)**2)) * back                              # anel anal
pos += nor * disp[:, None]

# guardas
butt = (orig[:, 1] < 1.0) & (orig[:, 2] < -0.03) & (np.abs(orig[:,0]) > 0.035)
assert np.abs(pos[butt] - orig[butt]).max() < 1e-9, "nadega tocada!"
breast = (orig[:, 1] > 1.28) & (orig[:, 2] > 0.10)
assert np.abs(pos[breast] - orig[breast]).max() < 0.002, "peito tocado"
print(f"max disp total {np.abs(pos-orig).max()*1000:.2f}mm  patch {np.abs(disp).max()*1000:.2f}mm")

# --- normais suaves faixa y0.74-1.46 |x|<0.27
idx, _ = acc_arr(prim0['indices']); faces = idx.reshape(-1, 3).astype(np.int64)
fn = np.cross(pos[faces[:, 1]]-pos[faces[:, 0]], pos[faces[:, 2]]-pos[faces[:, 0]])
vn = np.zeros_like(pos)
for k in range(3): np.add.at(vn, faces[:, k], fn)
vn /= np.maximum(np.linalg.norm(vn, axis=1, keepdims=True), 1e-12)
band = sstep(y, 0.74, 0.80) * (1 - sstep(y, 1.40, 1.46)) * (1 - sstep(np.abs(x), 0.22, 0.27))
band *= np.maximum(sstep(y, 0.98, 1.04), 1 - sstep(np.abs(x), 0.045, 0.07))  # integracao: preserva normais volume v5 nas bandas
new_nor = nor*(1-0.9*band[:, None]) + vn*(0.9*band[:, None])
new_nor /= np.linalg.norm(new_nor, axis=1, keepdims=True)
write_acc(prim0['attributes']['POSITION'], pos)
write_acc(prim0['attributes']['NORMAL'], new_nor)

# prim1 (casca H16/torso): mesma cintura p/ nao furar a pele
p1, _ = acc_arr(prim1['attributes']['POSITION']); p1 = p1.astype(np.float64)
n1, _ = acc_arr(prim1['attributes']['NORMAL']); n1 = n1.astype(np.float64)
p1o = p1.copy()
p1[:, 0] *= waist_factor(p1[:, 0], p1[:, 1])
x1, y1, z1 = p1[:,0], p1[:,1], p1[:,2]
fr1 = sstep(n1[:,2],0.35,0.75)*(1-sstep(np.abs(x1),0.07,0.11))*sstep(y1,0.99,1.02)*sstep(z1,0.02,0.05)
dz1 = (-0.0060*gauss(y1,1.165,0.045)-0.0035*gauss(y1,1.10,0.05)+0.0025*gauss(y1,1.03,0.04))*fr1
nav1 = np.exp(-(x1/0.010)**2-((y1-1.174)/0.013)**2)
rim1 = np.exp(-((np.sqrt((x1/0.016)**2+((y1-1.174)/0.020)**2)-1)/0.45)**2)
dz1 += (-0.0032*nav1+0.0014*rim1)*sstep(n1[:,2],0.3,0.7)
p1[:,2] += dz1
br1 = (p1o[:,1]>1.28)&(p1o[:,2]>0.10)
assert np.abs(p1[br1]-p1o[br1]).max() < 0.002, "peito H16 tocado"
idx1,_ = acc_arr(prim1['indices']); f1 = idx1.reshape(-1,3).astype(np.int64)
fn1 = np.cross(p1[f1[:,1]]-p1[f1[:,0]], p1[f1[:,2]]-p1[f1[:,0]])
vn1 = np.zeros_like(p1)
for k in range(3): np.add.at(vn1, f1[:,k], fn1)
vn1 /= np.maximum(np.linalg.norm(vn1,axis=1,keepdims=True),1e-12)
b1 = sstep(y1,0.98,1.04)*(1-sstep(y1,1.26,1.32))
nn1 = n1*(1-0.9*b1[:,None])+vn1*(0.9*b1[:,None]); nn1/=np.linalg.norm(nn1,axis=1,keepdims=True)
write_acc(prim1['attributes']['POSITION'], p1)
write_acc(prim1['attributes']['NORMAL'], nn1)
print(f"prim1 barriga zfront y1.05-1.25 max {p1[(np.abs(x1)<0.04)&(y1>1.05)&(y1<1.25),2].max():.3f} antes {p1o[(np.abs(x1)<0.04)&(y1>1.05)&(y1<1.25),2].max():.3f}")

# --- prim patch: faces duplicadas +0.7mm, material interior / tint umbigo
cent = pos[faces].mean(1)
sel_v = (np.abs(cent[:, 0]) < 0.019) & (cent[:, 1] > 0.810) & (cent[:, 1] < 0.895) & (cent[:, 2] > 0.015)
sel_a = (np.abs(cent[:, 0]) < 0.014) & (cent[:, 1] > 0.915) & (cent[:, 1] < 0.955) & (cent[:, 2] < 0.015)
cent1 = p1[f1].mean(1)
sel_n = (np.abs(cent1[:, 0]) < 0.009) & (cent1[:, 1] > 1.163) & (cent1[:, 1] < 1.186) & (cent1[:, 2] > 0.05)
print(f"patch faces vagina={sel_v.sum()} anus={sel_a.sum()} umbigo={sel_n.sum()}")

attrs_src = {k: acc_arr(v)[0] for k, v in prim0['attributes'].items()}

def append_prim(sel, mat_idx, faces_=None, pos_=None, nor_=None, attrs_=None):
    faces_ = faces if faces_ is None else faces_
    pos_ = pos if pos_ is None else pos_
    nor_ = new_nor if nor_ is None else nor_
    attrs_ = attrs_src if attrs_ is None else attrs_
    f = faces_[sel]
    verts, inv = np.unique(f.ravel(), return_inverse=True)
    new_faces = inv.reshape(-1, 3).astype(np.uint32)
    prim = {'attributes': {}, 'indices': None, 'material': mat_idx, 'mode': 4}
    for name, arr in attrs_.items():
        sub = arr[verts].copy()
        if name == 'POSITION':
            sub = (pos_[verts] + nor_[verts]*0.0007).astype(np.float32)
        elif name == 'NORMAL':
            sub = nor_[verts].astype(np.float32)
        raw = sub.tobytes()
        while len(buf) % 4: buf.append(0)
        g['bufferViews'].append({'buffer': 0, 'byteOffset': len(buf), 'byteLength': len(raw)})
        buf.extend(raw)
        a = {'bufferView': len(g['bufferViews'])-1, 'componentType': {np.dtype('float32'):5126, np.dtype('uint16'):5123, np.dtype('uint8'):5121}[sub.dtype],
             'count': len(sub), 'type': {1: 'SCALAR', 2: 'VEC2', 3: 'VEC3', 4: 'VEC4'}[sub.shape[1]]}
        if name == 'POSITION':
            a['min'] = sub.min(0).tolist(); a['max'] = sub.max(0).tolist()
        g['accessors'].append(a)
        prim['attributes'][name] = len(g['accessors'])-1
    raw = new_faces.tobytes()
    while len(buf) % 4: buf.append(0)
    g['bufferViews'].append({'buffer': 0, 'byteOffset': len(buf), 'byteLength': len(raw)})
    buf.extend(raw)
    g['accessors'].append({'bufferView': len(g['bufferViews'])-1, 'componentType': 5125,
                           'count': new_faces.size, 'type': 'SCALAR'})
    prim['indices'] = len(g['accessors'])-1
    mesh['primitives'].append(prim)
    return len(verts), len(f)

def add_mat(name, rgb):
    g['materials'].append({'name': name, 'pbrMetallicRoughness':
                           {'baseColorFactor': [*rgb, 1.0], 'metallicFactor': 0.0, 'roughnessFactor': 0.65},
                           'doubleSided': True})
    return len(g['materials'])-1

m_in = add_mat('skin.patch.interior', [0.57, 0.25, 0.28])
m_nav = add_mat('skin.navel.tint', [0.62, 0.41, 0.31])
print("prim vagina+anus", append_prim(sel_v | sel_a, m_in))
attrs1 = {k: acc_arr(v)[0] for k, v in prim1["attributes"].items()}
print("prim umbigo", append_prim(sel_n, m_nav, f1, p1, nn1, attrs1))


# --- integracao: campo da cintura tambem na roupa (dress.001 mesh4, body.010 mesh2)
for mi_roupa in (4, 2):
    for prim_r in g['meshes'][mi_roupa]['primitives']:
        if 'POSITION' not in prim_r['attributes']: continue
        pr_, _ = acc_arr(prim_r['attributes']['POSITION']); pr_ = pr_.astype(np.float64)
        pr_o = pr_.copy()
        pr_[:, 0] *= waist_factor(pr_[:, 0], pr_[:, 1])
        if np.abs(pr_-pr_o).max() < 1e-9: continue
        write_acc(prim_r['attributes']['POSITION'], pr_)
        if 'NORMAL' in prim_r['attributes'] and 'indices' in prim_r:
            nr_, _ = acc_arr(prim_r['attributes']['NORMAL']); nr_ = nr_.astype(np.float64)
            idxr, _ = acc_arr(prim_r['indices']); fr_ = idxr.reshape(-1, 3).astype(np.int64)
            fnr = np.cross(pr_[fr_[:,1]]-pr_[fr_[:,0]], pr_[fr_[:,2]]-pr_[fr_[:,0]])
            vnr = np.zeros_like(pr_)
            for k in range(3): np.add.at(vnr, fr_[:,k], fnr)
            vnr /= np.maximum(np.linalg.norm(vnr, axis=1, keepdims=True), 1e-12)
            br_ = sstep(pr_[:,1], 0.98, 1.04) * (1 - sstep(pr_[:,1], 1.26, 1.32)) * (1 - sstep(np.abs(pr_[:,0]), 0.22, 0.27))
            nnr = nr_*(1-0.9*br_[:,None]) + vnr*(0.9*br_[:,None])
            nnr /= np.linalg.norm(nnr, axis=1, keepdims=True)
            write_acc(prim_r['attributes']['NORMAL'], nnr)
        print(f"roupa mesh{mi_roupa} cintura dmax {np.abs(pr_-pr_o).max()*1000:.1f}mm")

g['buffers'][0]['byteLength'] = len(buf)
js = json.dumps(g, separators=(',', ':')).encode()
js += b' ' * ((4 - len(js) % 4) % 4)
bin_chunk = bytes(buf) + b'\x00' * ((4 - len(buf) % 4) % 4)
out = (b'glTF' + struct.pack('<II', 2, 12 + 8 + len(js) + 8 + len(bin_chunk))
       + struct.pack('<I', len(js)) + b'JSON' + js
       + struct.pack('<I', len(bin_chunk)) + b'BIN\x00' + bin_chunk)
open(dst, 'wb').write(out)
import hashlib
print(dst, len(out), hashlib.sha256(out).hexdigest())
# metricas
for yy in (0.95, 1.05, 1.15, 1.235, 1.30):
    m = np.abs(pos[:, 1]-yy) < 0.012
    print(f" y={yy} halfW {np.abs(pos[m & (np.abs(pos[:,0])<0.26),0]).max():.3f} "
          f"(antes {np.abs(orig[m & (np.abs(orig[:,0])<0.26),0]).max():.3f})")
mid = np.abs(pos[:, 0]) < 0.04
print(f"barriga zfront max y1.05-1.25: {pos[mid & (y>1.05) & (y<1.25),2].max():.3f} (antes {orig[mid & (y>1.05) & (y<1.25),2].max():.3f}); peito H16 z=0.175")
