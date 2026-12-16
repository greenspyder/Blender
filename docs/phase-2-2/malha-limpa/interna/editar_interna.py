#!/usr/bin/env python3
"""Frente5: canais internos autorados no hibana.glb (93cb669 -> +interna).

- Canal vaginal: tubo com rugas (aneis de raio variavel) do introito
  (0, 0.872, -0.014) para dentro/frente/cima ate fundo de saco
  (0, 1.005, 0.038), ~13 cm, raio 19-24 mm (peca r=22-24 mm: aperto).
  Prim nova em body.011 com target 'opening' (anel de entrada alarga
  com os labios; fechado fica fenda fina atras do patch).
  Pesos DEF-ass.L/R na entrada -> DEF-spine no fundo.
- Garganta: tubo do fundo da boca (0, 1.598, 0.074) para tras/baixo
  ate (0, 1.465, 0.002), raio ~20 mm, prim nova em head.002.
  Pesos DEF-jaw_master/DEF-spine.006 -> DEF-spine.005.
Cor por vertice escurece com a profundidade (interior).
"""
import sys, json, struct, math
import numpy as np

def catmull(points, samples):
    p = [points[0]] + points + [points[-1]]
    out = []
    for i in range(len(p) - 3):
        for t in np.linspace(0, 1, samples, endpoint=False):
            t2, t3 = t * t, t * t * t
            out.append(0.5 * ((2 * p[i + 1]) + (-p[i] + p[i + 2]) * t +
                              (2 * p[i] - 5 * p[i + 1] + 4 * p[i + 2] - p[i + 3]) * t2 +
                              (-p[i] + 3 * p[i + 1] - 3 * p[i + 2] + p[i + 3]) * t3))
    out.append(points[-1])
    return np.array(out, dtype=float)

def tube(curve_pts, radius_fn, ellipse_fn, rings=28, segs=20, rugae=0.0):
    centers = catmull([np.array(c, float) for c in curve_pts], max(2, rings // (len(curve_pts) - 1)))
    # reamostra uniforme por comprimento de arco
    seg = np.linalg.norm(np.diff(centers, axis=0), axis=1)
    s = np.concatenate([[0], np.cumsum(seg)]); total = s[-1]
    ts = np.linspace(0, total, rings)
    centers = np.stack([np.interp(ts, s, centers[:, k]) for k in range(3)], 1)
    pos, nrm, col, uv, depth = [], [], [], [], []
    for i, c in enumerate(centers):
        t = i / (rings - 1)
        tang = centers[min(i + 1, rings - 1)] - centers[max(i - 1, 0)]
        tang /= np.linalg.norm(tang)
        side = np.cross(tang, [0, 1, 0])
        if np.linalg.norm(side) < 1e-4:
            side = np.array([1.0, 0, 0])
        side /= np.linalg.norm(side)
        up = np.cross(side, tang)
        r = radius_fn(t) * (1.0 + rugae * math.sin(t * math.pi * 14))
        ex, ey = ellipse_fn(t)
        for j in range(segs):
            a = 2 * math.pi * j / segs
            dirv = side * (math.cos(a) * ex) + up * (math.sin(a) * ey)
            p = c + dirv * r
            pos.append(p)
            n = -dirv / max(np.linalg.norm(dirv), 1e-6)  # normal p/ dentro do tubo
            nrm.append(n)
            shade = 1.0 - 0.55 * max(0.0, t - 0.35) / 0.65
            col.append([shade, shade * (1 - 0.15 * t), shade * (1 - 0.1 * t), 1.0])
            uv.append([j / segs, t])
            depth.append(t)
    # fundo de saco: anel final colapsa p/ centro avancado
    tang = centers[-1] - centers[-2]; tang /= np.linalg.norm(tang)
    dome_c = centers[-1] + tang * radius_fn(1.0) * 0.9
    pos.append(dome_c); nrm.append(-tang); col.append([0.4, 0.32, 0.34, 1.0]); uv.append([0.5, 1.0]); depth.append(1.0)
    idx = []
    for i in range(rings - 1):
        for j in range(segs):
            a, b = i * segs + j, i * segs + (j + 1) % segs
            c2, d2 = a + segs, b + segs
            idx += [a, c2, b, b, c2, d2]
    base = (rings - 1) * segs; dome = rings * segs
    for j in range(segs):
        idx += [base + j, dome, base + (j + 1) % segs]
    return (np.array(pos), np.array(nrm), np.array(col), np.array(uv),
            np.array(idx, dtype=np.uint32), np.array(depth), total)

def main():
    inp, out = sys.argv[1], sys.argv[2]
    d = open(inp, 'rb').read(); ln = struct.unpack('<I', d[12:16])[0]
    g = json.loads(d[20:20 + ln]); off = 20 + ln
    bln = struct.unpack('<I', d[off:off + 4])[0]; binario = bytearray(d[off + 8:off + 8 + bln])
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
        if tipo in ('VEC3',) and comp == 5126:
            a['min'] = [float(v) for v in arr.min(0)]; a['max'] = [float(v) for v in arr.max(0)]
        g['accessors'].append(a); return len(g['accessors']) - 1
    skin = g['skins'][0]; names = [g['nodes'][j].get('name') for j in skin['joints']]
    def jidx(n): return names.index(n)
    def prim_canal(tubo, mat_name, base_color, weights_fn, morph_fn=None):
        pos, nrm, col, uv, idx, depth, total = tubo
        joints = np.zeros((len(pos), 4), dtype=np.uint16)
        weights = np.zeros((len(pos), 4), dtype=np.float32)
        for i, (p, t) in enumerate(zip(pos, depth)):
            pairs = weights_fn(p, t)
            for k, (jn, w) in enumerate(pairs[:4]):
                joints[i, k] = jidx(jn); weights[i, k] = w
            weights[i] /= max(weights[i].sum(), 1e-6)
        g['materials'].append({'name': mat_name, 'doubleSided': True,
            'pbrMetallicRoughness': {'baseColorFactor': base_color, 'roughnessFactor': 0.88, 'metallicFactor': 0.0}})
        prim = {'attributes': {
                    'POSITION': accessor(pos.astype('<f4'), 'VEC3'),
                    'NORMAL': accessor(nrm.astype('<f4'), 'VEC3'),
                    'TEXCOORD_0': accessor(uv.astype('<f4'), 'VEC2'),
                    'COLOR_0': accessor(col.astype('<f4'), 'VEC4'),
                    'JOINTS_0': accessor(joints, 'VEC4', comp=5123),
                    'WEIGHTS_0': accessor(weights.astype('<f4'), 'VEC4')},
                'indices': accessor(idx.astype('<u4'), 'SCALAR', comp=5125, alvo=34963),
                'material': len(g['materials']) - 1}
        if morph_fn is not None:
            dp, dn = morph_fn(pos, depth)
            prim['targets'] = [{'POSITION': accessor(dp.astype('<f4'), 'VEC3'),
                                'NORMAL': accessor(dn.astype('<f4'), 'VEC3')}]
        print(mat_name, 'verts', len(pos), 'tris', len(idx) // 3, 'comprimento m', round(float(total), 3))
        return prim
    # --- canal vaginal ---
    vag = tube([(0, 0.872, -0.004), (0, 0.880, 0.014), (0, 0.905, 0.034),
                (0, 0.942, 0.046), (0, 0.978, 0.047), (0, 1.002, 0.040)],
               radius_fn=lambda t: (0.0155 + 0.0030 * math.sin(min(t * 1.15, 1) * math.pi) - 0.003 * max(0, t - 0.85) / 0.15) * (0.72 + 0.28 * min(t / 0.10, 1)),
               ellipse_fn=lambda t: (0.42 + 0.58 * min(t / 0.3, 1), 0.82 + 0.18 * min(t / 0.3, 1)),
               rings=30, segs=22, rugae=0.10)
    def vag_weights(p, t):
        side = 'DEF-ass.L' if p[0] >= 0 else 'DEF-ass.R'
        other = 'DEF-ass.R' if p[0] >= 0 else 'DEF-ass.L'
        w_spine = min(max((t - 0.25) / 0.6, 0), 1) * 0.85
        return [(side, (1 - w_spine) * 0.8), (other, (1 - w_spine) * 0.2), ('DEF-spine', w_spine)]
    def vag_morph(pos, depth):
        # abertura: anel de entrada alarga em x (labios afastam), decai c/ profundidade
        dp = np.zeros_like(pos); dn = np.zeros_like(pos)
        fall = np.exp(-depth / 0.18)
        dp[:, 0] = np.sign(pos[:, 0]) * 0.016 * fall * np.clip(np.abs(pos[:, 0]) / 0.012, 0, 1)
        dp[:, 2] = -0.004 * fall
        dn[:, 0] = np.sign(pos[:, 0]) * 0.5 * fall
        return dp, dn
    # --- garganta ---
    gar = tube([(0, 1.598, 0.074), (0, 1.594, 0.048), (0, 1.578, 0.022),
                (0, 1.545, 0.006), (0, 1.505, 0.000), (0, 1.465, 0.002)],
               radius_fn=lambda t: 0.019 + 0.0025 * math.sin(min(t * 1.2, 1) * math.pi) - 0.003 * max(0, t - 0.85) / 0.15,
               ellipse_fn=lambda t: (1.05, 0.95),
               rings=26, segs=20, rugae=0.06)
    def gar_weights(p, t):
        w_neck = min(max((t - 0.3) / 0.6, 0), 1) * 0.8
        return [('DEF-spine.006', (1 - w_neck) * 0.65), ('DEF-jaw_master', (1 - w_neck) * 0.35),
                ('DEF-spine.005', w_neck)]
    for node in g['nodes']:
        if node.get('name') == 'body.011':
            mesh = g['meshes'][node['mesh']]
            mesh['primitives'].append(
                prim_canal(vag, 'canal.vaginal', [0.52, 0.21, 0.25, 1.0], vag_weights, vag_morph))
            # furo real no patch (prim3) no introito: sem ele o patch
            # solido cobre o canal e o opening so estica a superficie.
            patch = mesh['primitives'][3]
            def acc_arr(i):
                a = g['accessors'][i]; bv = g['bufferViews'][a['bufferView']]
                dt = {5126: '<f4', 5123: '<u2', 5125: '<u4'}[a['componentType']]
                nc = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4}[a['type']]
                return np.frombuffer(bytes(binario), dtype=dt, count=a['count'] * nc,
                    offset=bv.get('byteOffset', 0) + a.get('byteOffset', 0)).reshape(a['count'], nc).copy()
            ppos = acc_arr(patch['attributes']['POSITION']).astype(float)
            pidx = acc_arr(patch['indices']).reshape(-1, 3)
            cent = ppos[pidx].mean(1)
            hole = ((cent[:, 0] / 0.0055) ** 2 + ((cent[:, 1] - 0.872) / 0.0115) ** 2 < 1) & (cent[:, 2] < 0.01)
            keep = pidx[~hole].reshape(-1)
            patch['indices'] = accessor(keep.astype('<u4'), 'SCALAR', comp=5125, alvo=34963)
            print('patch: tris removidos no introito', int(hole.sum()), 'de', len(pidx))
        if node.get('name') == 'head.002':
            g['meshes'][node['mesh']]['primitives'].append(
                prim_canal(gar, 'canal.garganta', [0.40, 0.14, 0.16, 1.0], gar_weights))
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
