#!/usr/bin/env python3
"""Peca de malha anatomica vagina/anus (Lucas 2026-12-16).

Substitui o decal texturizado (lia coracao/adesivo) por malha esculpida:
topologia da casca na regiao do patch, subdividida 3x, deslocada por
campo de altura analitico (monte, labios externos alongados convergindo
nas pontas, dobras internas, fenda recuada, anel do anus com centro
recuado) e cor por vertice pintada pelo mesmo campo (pele clara igual ao
corpo, rosas da ref 81, forma fechada levemente aberta da ref b1).
Alpha desvanece nas bordas para colar sem fronteira. Sem crater."""
import os, sys, json, struct, math
import numpy as np
sys.path.insert(0, os.path.expanduser('~/workspace/scratch/malha-limpa-2026-12-15/dobra'))
from reparar_dobra import Glb

def ss(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)

def gauss(d, s):
    return np.exp(-0.5 * (d / s) ** 2)

def campo(x, y):
    """Retorna altura (m), cor sRGB (n,3), alpha (n,)."""
    ax = np.abs(x)
    # --- vagina: eixo vertical, fechada levemente aberta (ref b1)
    cy, L = 0.872, 0.026
    t = (y - cy) / L
    env = np.clip(1 - t * t, 0, None) ** 0.65          # pontas afunilam
    converge = 0.30 + 0.70 * np.sqrt(np.clip(1 - t * t, 0, None))
    # labio externo: crista alongada, centro converge nas pontas
    xc = 0.0050 * converge
    lab_ext = gauss(ax - xc, 0.0032) * env
    # dobra interna rosada
    xc2 = 0.0022 * converge
    lab_int = gauss(ax - xc2, 0.0013) * env
    # interior estreito + fenda
    interior = gauss(x, 0.0012) * env
    fenda = gauss(x, 0.0007) * np.clip(1 - (t * 1.06) ** 2, 0, None) ** 0.5
    # monte palido acima, fundindo nos labios
    monte = gauss(np.sqrt((x / 0.0095) ** 2 + ((y - 0.893) / 0.013) ** 2), 0.62)
    # perineo
    peri = gauss(np.sqrt((x / 0.007) ** 2 + ((y - 0.908) / 0.006) ** 2), 0.7)
    # --- anus: anel rosado com rugas radiais e centro recuado (ref 81)
    ay = 0.9250
    r = np.sqrt(x ** 2 + (y - ay) ** 2)
    th = np.arctan2(y - ay, x + 1e-9)
    anel = gauss(r - 0.0042, 0.0016)
    rugas = np.full_like(r, 0.5)
    centro_anus = gauss(r, 0.0012)
    halo_anus = gauss(r, 0.0060)

    altura = (0.0035 * ss(0.892, 0.922, y) * gauss(x, 0.011)
              + 0.0022 * lab_ext + 0.0009 * lab_int + 0.0011 * monte
              + 0.0007 * peri + 0.0015 * anel * (0.75 + 0.25 * rugas)
              - 0.0011 * fenda - 0.0005 * interior - 0.0009 * centro_anus)

    # --- cor: pele clara do corpo, rosas suaves (b1) vivos no interior (81)
    pele = np.array([0.930, 0.780, 0.680])
    cor = np.tile(pele, (len(x), 1))
    def mistura(alvo, peso):
        nonlocal cor
        w = np.clip(peso, 0, 1)[:, None]
        cor = cor * (1 - w) + np.array(alvo) * w
    mistura([0.940, 0.805, 0.710], 0.55 * monte)                    # monte palido
    mistura([0.932, 0.765, 0.675], 0.35 * halo_anus)
    mistura([0.950, 0.810, 0.720], 0.55 * lab_ext)                  # labio externo
    mistura([0.945, 0.795, 0.700], 0.45 * lab_ext ** 2)             # crista clara
    mistura([0.935, 0.680, 0.630], 0.65 * lab_int)                  # dobra interna
    mistura([0.925, 0.630, 0.600], 0.70 * interior)                 # interior vivo
    mistura([0.680, 0.380, 0.400], 0.90 * fenda)                    # fenda
    mistura([0.935, 0.700, 0.650], 0.75 * anel * (0.7 + 0.3 * rugas))
    mistura([0.830, 0.560, 0.550], 0.75 * centro_anus)
    # alpha: uniao suave das regioes anatomicas, borda desvanecendo
    mascara = np.maximum.reduce([
        1.15 * lab_ext, 1.2 * lab_int, interior,
        1.3 * anel + centro_anus, 0.38 * monte])
    alpha = ss(0.05, 0.30, mascara)
    return altura, cor, alpha

def subdividir(pos, nrm, joints, weights, tris, niveis=3):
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
            np.array(tris, '<u4'))

def main():
    inp, out = sys.argv[1], sys.argv[2]
    g = Glb(inp)
    for mi, pi, prim in g.prims():
        if g.mesh_node.get(mi) == 'body.011' and pi == 0:
            pos, nrm, joints, weights, idx = g.prim_arrays(prim)
    tris = idx.reshape(-1, 3)
    c = pos[tris].mean(1); cn = nrm[tris].mean(1)
    sel = (np.abs(c[:, 0]) < 0.040) & (c[:, 1] > 0.825) & (c[:, 1] < 0.975) \
        & (c[:, 2] < 0.060) & (cn[:, 1] < 0.35)
    tris_sel = tris[sel]
    usados = np.unique(tris_sel)
    remap = {v: i for i, v in enumerate(usados)}
    tris_r = np.vectorize(remap.get)(tris_sel)
    p, n, j, w, tr = subdividir(pos[usados], nrm[usados], joints[usados],
                                weights[usados], [tuple(t) for t in tris_r], 3)
    remap_j = {315: 314, 316: 314, 322: 321, 323: 321}
    j2 = np.zeros_like(j); w2 = np.zeros_like(w)
    for i in range(len(j)):
        acc = {}
        for jj, ww in zip(j[i], w[i]):
            jj = remap_j.get(int(jj), int(jj)); acc[jj] = acc.get(jj, 0) + float(ww)
        top = sorted(acc.items(), key=lambda t: -t[1])[:4]; ssum = sum(v for _, v in top) or 1
        j2[i, :len(top)] = [t[0] for t in top]; w2[i, :len(top)] = [t[1] / ssum for t in top]
    j, w = j2, w2
    altura, cor_srgb, alpha = campo(p[:, 0].astype(np.float64),
                                    p[:, 1].astype(np.float64))
    # cola na casca: base 0.35mm fora, relevo por cima; borda alpha->0 cola
    p = (p + n * (0.00035 + altura)[:, None].astype('<f4')).astype('<f4')
    # normais da malha esculpida (media das faces)
    v0, v1, v2 = p[tr[:, 0]], p[tr[:, 1]], p[tr[:, 2]]
    fn = np.cross(v1 - v0, v2 - v0)
    nn = np.zeros_like(p, dtype=np.float64)
    for k in range(3):
        np.add.at(nn, tr[:, k], fn)
    ln = np.linalg.norm(nn, axis=1, keepdims=True)
    nn = np.where(ln > 1e-12, nn / np.maximum(ln, 1e-12), n)
    # orienta igual a casca
    flip = np.sum(nn * n, axis=1) < 0
    nn[flip] *= -1
    nn = nn * 0.35 + n.astype(np.float64) * 0.65
    nn = nn / np.maximum(np.linalg.norm(nn, axis=1, keepdims=True), 1e-12)
    n = nn.astype('<f4')
    cor_lin = np.where(cor_srgb <= 0.04045, cor_srgb / 12.92,
                       ((cor_srgb + 0.055) / 1.055) ** 2.4)
    cor = np.concatenate([cor_lin, alpha[:, None]], 1).astype('<f4')
    ix = tr.ravel().astype('<u4')
    print('mesh verts', len(p), 'tris', len(tr),
          'altura mm', float(altura.min() * 1000), float(altura.max() * 1000),
          'alpha>0.5', int((alpha > 0.5).sum()))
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
    js['materials'].append({
        'name': 'patch.mesh.anatomica', 'doubleSided': True,
        'alphaMode': 'MASK', 'alphaCutoff': 0.35,
        'extensions': {'KHR_materials_specular': {'specularFactor': 0.8}},
        'pbrMetallicRoughness': {'baseColorFactor': [1, 1, 1, 1],
                                 'metallicFactor': 0.0, 'roughnessFactor': 0.72}})
    mat = len(js['materials']) - 1
    attrs = {
        'POSITION': accessor(p.tobytes(), 'VEC3', 5126, 34962, (p.min(0), p.max(0))),
        'NORMAL': accessor(n.tobytes(), 'VEC3', 5126, 34962),
        'COLOR_0': accessor(cor.tobytes(), 'VEC4', 5126, 34962),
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
