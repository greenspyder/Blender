#!/usr/bin/env python3
"""Vagina/anus maiores e detalhados (Lucas 2026-12-16: decal anterior
pequeno/discreto demais, nao semelhante as refs lindas).

Decal conformado a casca (prim3 body.011) com textura 1024 pintada em
gradientes: monte palido grande, labios carnudos fechados levemente
abertos (ref b1 esquerda), interior estreito rosa vivo + fenda fina
(cor ref 81), anus em roseta rosada acima. Relevo real: vertices do
decal deslocados pela normal segundo mapa de altura pintado junto
(labios +3mm, monte +1,5mm, fenda/interior recuados) -- forma, nao
adesivo chapado. Sem formas geometricas, sem crater."""
import os, sys, json, struct, io, math
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
sys.path.insert(0, os.path.expanduser('~/workspace/scratch/malha-limpa-2026-12-15/dobra'))
from reparar_dobra import Glb

S = 1024
def U(x): return (x + 0.042) / 0.084 * S
def V(y): return (1 - (y - 0.79) / 0.19) * S
def PX(m): return m / 0.084 * S   # metros -> px horizontal
def PY(m): return m / 0.19 * S    # metros -> px vertical

def elipse(d, cx, cy, rx, ry, fill):
    d.ellipse([U(cx - rx), V(cy + ry), U(cx + rx), V(cy - ry)], fill=fill)

def gradiente(d, cx, cy, rx, ry, cor_borda, cor_centro, passos=14):
    for i in range(passos, 0, -1):
        t = i / passos
        cor = tuple(int(cor_centro[k] + (cor_borda[k] - cor_centro[k]) * t)
                    for k in range(3))
        if d.im.mode == 'RGBA':
            cor = cor + (255,)
        else:
            cor = cor[0]
        elipse(d, cx, cy, rx * t, ry * t, cor)

def pintar():
    img = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    alt = Image.new('L', (S, S), 0)
    d, h = ImageDraw.Draw(img), ImageDraw.Draw(alt)
    # --- monte palido grande (ref b1: area clara ampla acima dos labios)
    gradiente(d, 0, 0.900, 0.0145, 0.032, (242, 204, 190), (252, 221, 205))
    gradiente(h, 0, 0.900, 0.0145, 0.032, (40, 40, 40), (95, 95, 95))
    # --- labios externos carnudos, fechados levemente abertos
    for s in (-1, 1):
        cx = s * 0.0070
        # sombra de contato sob o lobo
        elipse(d, cx, 0.884, 0.0080, 0.0250, (226, 156, 148, 255))
        gradiente(d, cx, 0.890, 0.0074, 0.0240, (240, 172, 164), (251, 210, 200))
        gradiente(h, cx, 0.890, 0.0074, 0.0240, (90, 90, 90), (240, 240, 240))
        # contorno externo fino (linha da ref)
        d.ellipse([U(cx - 0.0074), V(0.890 + 0.0240), U(cx + 0.0074), V(0.890 - 0.0240)],
                  outline=(218, 142, 138, 255), width=2)
        # labio interno rosado, dobra visivel
        ix = s * 0.0035
        gradiente(d, ix, 0.889, 0.0038, 0.0175, (241, 148, 154), (249, 186, 182))
        gradiente(h, ix, 0.889, 0.0038, 0.0175, (120, 120, 120), (195, 195, 195))
        d.ellipse([U(ix - 0.0038), V(0.889 + 0.0175), U(ix + 0.0038), V(0.889 - 0.0175)],
                  outline=(222, 128, 136, 255), width=2)
    # --- interior estreito levemente aberto (rosa vivo ref 81)
    gradiente(d, 0, 0.887, 0.0022, 0.0150, (238, 132, 146), (228, 96, 116))
    gradiente(h, 0, 0.887, 0.0022, 0.0150, (70, 70, 70), (25, 25, 25))
    gradiente(d, 0, 0.886, 0.0012, 0.0110, (222, 100, 118), (202, 68, 90))
    # --- fenda fina central, longa, afunilando nas pontas
    for i in range(41):
        t = i / 40
        y = 0.918 - t * 0.050
        wdt = max(1, int(7 * math.sin(math.pi * min(1, max(0.06, t))) ** 0.7))
        d.line([U(0), V(y), U(0), V(y - 0.0016)], fill=(148, 52, 68, 255), width=wdt)
        h.line([U(0), V(y), U(0), V(y - 0.0016)], fill=0, width=wdt + 4)
    # --- perineo: ponte suave entre anus e labios
    gradiente(d, 0, 0.918, 0.0065, 0.006, (244, 192, 180), (250, 212, 200))
    # --- anus em roseta rosada acima (ref 81 estrela / b1 pequeno rosado)
    ay = 0.924
    gradiente(d, 0, ay, 0.0085, 0.0078, (244, 190, 180), (249, 205, 196))
    gradiente(h, 0, ay, 0.0085, 0.0078, (60, 60, 60), (120, 120, 120))
    d.ellipse([U(-0.0068), V(ay + 0.0062), U(0.0068), V(ay - 0.0062)],
              outline=(238, 152, 150, 255), width=4)
    gradiente(d, 0, ay, 0.0052, 0.0047, (236, 124, 132), (214, 88, 102))
    gradiente(h, 0, ay, 0.0052, 0.0047, (90, 90, 90), (35, 35, 35))
    # centro em estrela/fenda curta
    for k in range(5):
        a = k / 5 * 2 * math.pi + 0.4
        d.line([U(0), V(ay), U(math.cos(a) * 0.0030), V(ay + math.sin(a) * 0.0027)],
               fill=(158, 58, 74, 255), width=4)
    elipse(d, 0, ay, 0.0016, 0.0014, (150, 52, 68, 255))
    img = img.filter(ImageFilter.GaussianBlur(1.6))
    # fenda redesenhada fina e legivel por cima do blur
    d = ImageDraw.Draw(img)
    for i in range(41):
        t = i / 40
        y = 0.916 - t * 0.046
        wdt = max(1, int(5 * math.sin(math.pi * min(1, max(0.08, t))) ** 0.7))
        d.line([U(0), V(y), U(0), V(y - 0.0016)], fill=(148, 52, 68, 235), width=wdt)
    alt = alt.filter(ImageFilter.GaussianBlur(6))
    return img, alt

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
    img, alt = pintar()
    if len(sys.argv) > 3:
        img.save(sys.argv[3]); alt.save(sys.argv[3].replace('.png', '_altura.png'))
    g = Glb(inp)
    for mi, pi, prim in g.prims():
        if g.mesh_node.get(mi) == 'body.011' and pi == 0:
            pos, nrm, joints, weights, idx = g.prim_arrays(prim)
    tris = idx.reshape(-1, 3)
    c = pos[tris].mean(1); cn = nrm[tris].mean(1)
    sel = (np.abs(c[:, 0]) < 0.042) & (c[:, 1] > 0.79) & (c[:, 1] < 0.985) \
        & (c[:, 2] < 0.060) & (cn[:, 1] < 0.35)
    tris_sel = tris[sel]
    usados = np.unique(tris_sel)
    remap = {v: i for i, v in enumerate(usados)}
    tris_r = np.vectorize(remap.get)(tris_sel)
    p, n, j, w, ix = subdividir(pos[usados], nrm[usados], joints[usados],
                                weights[usados], [tuple(t) for t in tris_r], 2)
    uv = np.stack([(p[:, 0] + 0.042) / 0.084,
                   1 - (p[:, 1] - 0.79) / 0.19], 1).astype('<f4')
    # relevo pelo mapa de altura amostrado no UV de cada vertice
    alt_np = np.asarray(alt, dtype=np.float32) / 255.0
    uu = np.clip((uv[:, 0] * (S - 1)).astype(int), 0, S - 1)
    vv = np.clip((uv[:, 1] * (S - 1)).astype(int), 0, S - 1)
    altura = alt_np[vv, uu]
    p = p + n * (0.0006 + altura * 0.0028)[:, None]
    print('decal verts', len(p), 'tris', len(ix) // 3,
          'altura max mm', float(altura.max() * 2.8))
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
        acc = {'bufferView': bv, 'componentType': comp,
               'count': len(dados) // (ncomp * np.dtype({5126: '<f4', 5123: '<u2', 5125: '<u4'}[comp]).itemsize),
               'type': tipo}
        if minmax is not None:
            acc['min'] = [float(v) for v in minmax[0]]
            acc['max'] = [float(v) for v in minmax[1]]
        js['accessors'].append(acc)
        return len(js['accessors']) - 1
    buf = io.BytesIO(); img.save(buf, 'PNG')
    bv_img = append(buf.getvalue())
    js['images'].append({'bufferView': bv_img, 'mimeType': 'image/png',
                         'name': 'patch_vagina_anus'})
    js['textures'].append({'sampler': 0, 'source': len(js['images']) - 1})
    js['materials'].append({
        'name': 'skin.patch.decal', 'doubleSided': True,
        'alphaMode': 'MASK', 'alphaCutoff': 0.08,
        'pbrMetallicRoughness': {'baseColorTexture': {'index': len(js['textures']) - 1},
                                 'metallicFactor': 0.0, 'roughnessFactor': 0.9}})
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
            mesh['primitives'][3] = {'attributes': attrs, 'indices': ix_acc,
                                     'material': mat}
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
