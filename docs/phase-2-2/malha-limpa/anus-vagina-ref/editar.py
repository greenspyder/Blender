#!/usr/bin/env python3
"""Decal texturizado vagina/anus fechados levemente abertos (ref b1 esquerda
+ interior 81): prim3 vira decal conformado a casca (tris da regiao do
patch subdivididos, offset pela normal), textura pintada monte/labios/
fenda/interior estreito/anus pequeno rosado. COLOR_0 mancha antiga fora."""
import os, sys, json, struct, io
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
sys.path.insert(0, os.path.expanduser('~/workspace/scratch/malha-limpa-2026-12-15/dobra'))
from reparar_dobra import Glb

TESTE = os.environ.get('TESTE') == '1'

def textura():
    S = 512
    img = Image.new('RGBA', (S, S), (0, 255, 0, 200) if TESTE else (0, 0, 0, 0))
    if TESTE:
        buf = io.BytesIO(); img.save(buf, 'PNG'); return buf.getvalue()
    d = ImageDraw.Draw(img)
    # UV: u=(x+0.042)/0.084 ; v: arc s=(y-0.79)/0.19 invertido p/ imagem
    def U(x): return (x + 0.042) / 0.084 * S
    def V(y): return (1 - (y - 0.79) / 0.19) * S
    # monte palido suave (ref esquerda: area clara discreta acima dos labios)
    d.ellipse([U(-0.013), V(0.940), U(0.013), V(0.900)], fill=(252, 205, 195, 0))
    # labios fechados: dois lobos rosados curtos, levemente abertos
    for s in (-1, 1):
        cx = U(s * 0.0036)
        d.ellipse([cx - 0.0048 / 0.084 * S, V(0.917), cx + 0.0048 / 0.084 * S, V(0.877)],
                  fill=(240, 185, 178, 235))
        # brilho interno do labio
        d.ellipse([cx - 0.0024 / 0.084 * S, V(0.911), cx + 0.0024 / 0.084 * S, V(0.883)],
                  fill=(244, 190, 185, 210))
    # interior estreito levemente aberto (rosa mais vivo, ref 81)
    d.ellipse([U(-0.0019), V(0.915), U(0.0019), V(0.879)], fill=(238, 125, 140, 245))
    d.ellipse([U(-0.0012), V(0.913), U(0.0012), V(0.883)], fill=(228, 95, 115, 245))
    # fenda fina central
    d.line([U(0), V(0.925), U(0), V(0.871)], fill=(155, 70, 82, 255), width=3)
    # anus pequeno rosado acima: anel + centro (ref 81 estrela discreta)
    ay = 0.955
    d.ellipse([U(-0.0065), V(ay + 0.0065), U(0.0065), V(ay - 0.0065)], fill=(240, 145, 145, 230))
    d.ellipse([U(-0.0032), V(ay + 0.0032), U(0.0032), V(ay - 0.0032)], fill=(200, 95, 105, 245))
    d.ellipse([U(-0.0016), V(ay + 0.0016), U(0.0016), V(ay - 0.0016)], fill=(140, 55, 65, 255))
    img = img.filter(ImageFilter.GaussianBlur(2.2))
    # fenda de novo por cima, fina e legivel
    d = ImageDraw.Draw(img)
    d.line([U(0), V(0.923), U(0), V(0.873)], fill=(155, 70, 82, 230), width=2)
    buf = io.BytesIO(); img.save(buf, 'PNG'); return buf.getvalue()

def subdividir(pos, nrm, joints, weights, tris, niveis=2):
    pos, nrm = list(pos), list(nrm)
    joints, weights = list(joints), list(weights)
    for _ in range(niveis):
        cache = {}
        def meio(a, b):
            k = (min(a, b), max(a, b))
            if k in cache: return cache[k]
            p = (np.array(pos[a]) + np.array(pos[b])) / 2
            n = np.array(nrm[a]) + np.array(nrm[b]); n = n / (np.linalg.norm(n) + 1e-9)
            w = {}
            for jj, ww in zip(joints[a], weights[a]): w[int(jj)] = w.get(int(jj), 0) + ww / 2
            for jj, ww in zip(joints[b], weights[b]): w[int(jj)] = w.get(int(jj), 0) + ww / 2
            top = sorted(w.items(), key=lambda t: -t[1])[:4]
            s = sum(v for _, v in top) or 1
            pos.append(p); nrm.append(n)
            joints.append([t[0] for t in top] + [0] * (4 - len(top)))
            weights.append([t[1] / s for t in top] + [0] * (4 - len(top)))
            cache[k] = len(pos) - 1
            return cache[k]
        novos = []
        for a, b, c in tris:
            ab, bc, ca = meio(a, b), meio(b, c), meio(c, a)
            novos += [(a, ab, ca), (ab, b, bc), (ca, bc, c), (ab, bc, ca)]
        tris = novos
    return (np.array(pos, '<f4'), np.array(nrm, '<f4'),
            np.array(joints, '<u2'), np.array(weights, '<f4'),
            np.array(tris, '<u4').ravel())

def main():
    inp, out = sys.argv[1], sys.argv[2]
    g = Glb(inp)
    # --- geometria decal a partir da casca prim0
    for mi, pi, prim in g.prims():
        if g.mesh_node.get(mi) == 'body.011' and pi == 0:
            pos, nrm, joints, weights, idx = g.prim_arrays(prim)
            prim0 = prim
    tris = idx.reshape(-1, 3)
    c = pos[tris].mean(1); cn = nrm[tris].mean(1)
    sel = (np.abs(c[:, 0]) < 0.040) & (c[:, 1] > 0.79) & (c[:, 1] < 0.98) \
        & (c[:, 2] < 0.060) & (cn[:, 1] < 0.35)
    tris_sel = tris[sel]
    usados = np.unique(tris_sel)
    remap = {v: i for i, v in enumerate(usados)}
    tris_r = np.vectorize(remap.get)(tris_sel)
    p, n, j, w, ix = subdividir(pos[usados], nrm[usados], joints[usados],
                                weights[usados], [tuple(t) for t in tris_r], 2)
    p = p + n * (0.006 if TESTE else 0.0008)
    uv = np.stack([(p[:, 0] + 0.042) / 0.084,
                   1 - (p[:, 1] - 0.79) / 0.19], 1).astype('<f4')
    print('decal verts', len(p), 'tris', len(ix) // 3, 'tris casca sel', sel.sum())
    # --- rebuild GLB: append buffers, prim3 = decal, material/textura novos
    js = json.loads(json.dumps(g.g))
    binario = bytearray(g.bin)
    def append(dados, alvo=None):
        while len(binario) % 4: binario.append(0)
        off = len(binario); binario.extend(dados)
        bv = {'buffer': 0, 'byteOffset': off, 'byteLength': len(dados)}
        if alvo: bv['target'] = alvo
        js['bufferViews'].append(bv)
        return len(js['bufferViews']) - 1
    def accessor(dados, tipo, comp, alvo=None, minmax=None):
        bv = append(dados, alvo)
        ncomp = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4}[tipo]
        acc = {'bufferView': bv, 'componentType': comp, 'count': len(dados) // (ncomp * np.dtype({5126: '<f4', 5123: '<u2', 5125: '<u4'}[comp]).itemsize), 'type': tipo}
        if minmax is not None:
            acc['min'] = [float(v) for v in minmax[0]]
            acc['max'] = [float(v) for v in minmax[1]]
        js['accessors'].append(acc)
        return len(js['accessors']) - 1
    png = textura()
    bv_img = append(png)
    js['images'].append({'bufferView': bv_img, 'mimeType': 'image/png', 'name': 'patch_vagina_anus'})
    js['textures'].append({'sampler': 0, 'source': len(js['images']) - 1})
    js['materials'].append({
        'name': 'skin.patch.decal', 'doubleSided': True, 'alphaMode': 'OPAQUE' if TESTE else 'MASK', 'alphaCutoff': 0.30,
        'pbrMetallicRoughness': {'baseColorTexture': {'index': len(js['textures']) - 1},
                                 'metallicFactor': 0.0, 'roughnessFactor': 0.55}})
    mat = len(js['materials']) - 1
    attrs = {
        'POSITION': accessor(p.tobytes(), 'VEC3', 5126, 34962, (p.min(0), p.max(0))),
        'NORMAL': accessor(n.tobytes(), 'VEC3', 5126, 34962),
        'TEXCOORD_0': accessor(uv.tobytes(), 'VEC2', 5126, 34962),
        'JOINTS_0': accessor(j.tobytes(), 'VEC4', 5123, 34962),
        'WEIGHTS_0': accessor(w.tobytes(), 'VEC4', 5126, 34962),
    }
    ix_acc = accessor(ix.tobytes(), 'SCALAR', 5125, 34963)
    for mi, mesh in enumerate(js['meshes']):
        if g.mesh_node.get(mi) == 'body.011':
            mesh['primitives'][3] = {'attributes': attrs, 'indices': ix_acc, 'material': mat}
    # COLOR_0: apagar mancha antiga do patch (decal e o desenho)
    col = g.acc(prim0['attributes']['COLOR_0']).copy()
    pint = np.abs(col[:, :3] - 1).max(1) > 0.02
    print('COLOR_0 verts apagados', int(pint.sum()))
    col[pint] = 1.0
    off, nb = g.acc_range(prim0['attributes']['COLOR_0'])
    rel = off - g.bin_off
    binario[rel:rel + nb] = col.astype('<f4').tobytes()
    js['buffers'][0]['byteLength'] = len(binario)
    js_b = json.dumps(js).encode()
    while len(js_b) % 4: js_b += b' '
    while len(binario) % 4: binario.append(0)
    total = 12 + 8 + len(js_b) + 8 + len(binario)
    with open(out, 'wb') as f:
        f.write(struct.pack('<III', 0x46546C67, 2, total))
        f.write(struct.pack('<II', len(js_b), 0x4E4F534A)); f.write(js_b)
        f.write(struct.pack('<II', len(binario), 0x004E4942)); f.write(binario)
    print('ok', out, total)

if __name__ == '__main__':
    main()
