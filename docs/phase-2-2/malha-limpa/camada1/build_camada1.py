#!/usr/bin/env python3
"""Camada 1 sobre a malha limpa v0 da Hibana (2026-12-15).

Sobre export/hibana_limpa.glb (sha 65dcf9e8...), adiciona medido:
 1. Patch H16 dos seios (forma julgada perfeita por Lucas 2026-12-14),
    transplantado de hibana_patch_h16.glb (retomada4-seios): corte da caixa
    historica no body.011 limpo, borda do patch assentada na superficie
    limpa restante com blend geodesico de 35 mm (posicao + pesos), pesos
    helper preservados no interior, areola/bico autorado verbatim,
    albedo do bico 0.86/0.30/0.40. Sem COLOR_0 (a limpa nao tem).
 2. Rosto: 4 texturas emit embutidas do GLB atual ce3b786 aplicadas como
    baseColorTexture nos materiais eye.white.002/eyelashes.002/
    skin.face.002/eyes.002. A UV limpa e INCOMPATIVEL direta (UV da fonte
    Blender); a UV emit e transplantada por correspondencia exata de
    posicao de canto de triangulo (conjuntos de tris por posicao identicos
    nos 4 prims, 0 conflitos medidos).
 3. hair_back.001 reconstruido: o verbatim do GLB atual explode sem o
    hair_front_corrective (folha controle ce3b786: laminas na base/perfil;
    harness roda com corretivos desligados). Em vez disso, folha
    hair.front.004 limpa espelhada em z sobre o plano z=0.045 (ancora:
    costas do cap head.002 p4 zmin=-0.043; folha espelhada z -0.085..-0.049,
    logo atras do cap), winding invertido, normais espelhadas, pesos
    rigidos DEF-spine.006 (regime do cap, 82% spine.006; nao rasga nem
    estica diferencialmente nas poses).

Juntas: ordem/nomes/IBM intactos (927, identicos nos 3 GLBs medidos).
Nao sobrescreve export/hibana_limpa.glb.

Uso:
  git -C ../harness/wt show HEAD:DynamicInteraction/game/assets/hibana.glb > /tmp/hibana_ce3b786.glb
  python3 build_camada1.py --atual /tmp/hibana_ce3b786.glb
Defaults: --limpa ../export/hibana_limpa.glb
          --patch ~/workspace/scratch/retomada4-seios-2026-12-15/hibana_patch_h16.glb
          --out hibana_limpa_v1.glb --metricas metricas_camada1.json
"""
import argparse, hashlib, heapq, json, struct, sys
from pathlib import Path
import numpy as np
from scipy.spatial import cKDTree

DT = {5126: 'f4', 5123: 'u2', 5125: 'u4', 5121: 'u1'}
NC = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4, 'MAT4': 16}
FACE_MATS = ['eye.white.002', 'eyelashes.002', 'skin.face.002', 'eyes.002']
BLEND_M = 0.035          # blend de borda do patch (historico: 35 mm)
MIRROR_Z = 0.045         # plano de espelho do hair_back (ancora no cap)
CUT = dict(y0=1.04, y1=1.52, xmax=0.26, zmin=-0.02)   # caixa historica H16


def load(p):
    d = Path(p).read_bytes()
    ln = struct.unpack('<I', d[12:16])[0]
    j = json.loads(d[20:20 + ln]); off = 20 + ln
    bln = struct.unpack('<I', d[off:off + 4])[0]
    return j, d[off + 8:off + 8 + bln]


def acc(j, b, i):
    a = j['accessors'][i]; dt = DT[a['componentType']]; n = NC[a['type']]
    if 'bufferView' not in a:
        return np.zeros((a['count'], n), dtype=np.float64)
    bv = j['bufferViews'][a['bufferView']]
    o = bv.get('byteOffset', 0) + a.get('byteOffset', 0)
    arr = np.frombuffer(b, dtype=dt, count=a['count'] * n, offset=o).reshape(-1, n)
    if 'sparse' in a:
        sp = a['sparse']; arr = arr.astype(np.float64)
        idx = np.frombuffer(b, dtype=DT[sp['indices']['componentType']], count=sp['count'],
                             offset=j['bufferViews'][sp['indices']['bufferView']].get('byteOffset', 0)
                             + sp['indices'].get('byteOffset', 0))
        vals = np.frombuffer(b, dtype=dt, count=sp['count'] * n,
                              offset=j['bufferViews'][sp['values']['bufferView']].get('byteOffset', 0)
                              + sp['values'].get('byteOffset', 0)).reshape(-1, n)
        arr[idx] = vals
    if a.get('normalized'):
        arr = arr.astype(np.float64) / np.iinfo(dt).max
    return arr


def prim(j, b, mesh_name, pi):
    node = next(n for n in j['nodes'] if n.get('name') == mesh_name and 'mesh' in n)
    pr = j['meshes'][node['mesh']]['primitives'][pi]
    d = {k: acc(j, b, v) for k, v in pr['attributes'].items()}
    d['idx'] = acc(j, b, pr['indices']).astype(int).reshape(-1, 3)
    d['mat'] = j['materials'][pr['material']]['name']
    return d


def joint_names(j):
    return [j['nodes'][n].get('name') for n in j['skins'][0]['joints']]


def boundary_verts(idx):
    e = np.vstack([idx[:, [0, 1]], idx[:, [1, 2]], idx[:, [2, 0]]])
    e = np.sort(e, axis=1)
    u, c = np.unique(e, axis=0, return_counts=True)
    return np.unique(u[c == 1].ravel())


def geodesic_to_border(pos, idx, border):
    adj = [[] for _ in range(len(pos))]
    e = np.vstack([idx[:, [0, 1]], idx[:, [1, 2]], idx[:, [2, 0]]])
    e = np.unique(np.sort(e, axis=1), axis=0)
    w = np.linalg.norm(pos[e[:, 0]] - pos[e[:, 1]], axis=1)
    for (a, bb), ww in zip(e, w):
        adj[a].append((bb, ww)); adj[bb].append((a, ww))
    dist = np.full(len(pos), np.inf); dist[border] = 0.0
    pq = [(0.0, int(v)) for v in border]; heapq.heapify(pq)
    while pq:
        d, v = heapq.heappop(pq)
        if d > dist[v]:
            continue
        for nb, ww in adj[v]:
            nd = d + ww
            if nd < dist[nb]:
                dist[nb] = nd; heapq.heappush(pq, (nd, nb))
    return dist


def closest_on_tris(points, tris_pos):
    """Ponto mais proximo em cada triangulo (bruto, vetorizado em blocos)."""
    a, b, c = tris_pos[:, 0], tris_pos[:, 1], tris_pos[:, 2]
    ab, ac = b - a, c - a
    out = np.empty_like(points); best = np.full(len(points), np.inf)
    for s in range(0, len(points), 64):
        p = points[s:s + 64]                                   # (m,3)
        ap = p[:, None, :] - a[None]                           # (m,T,3)
        d1 = np.einsum('mtj,tj->mt', ap, ab); d2 = np.einsum('mtj,tj->mt', ap, ac)
        # projecao baricentrica via sistema 2x2, clamp ao triangulo por
        # candidatos: interior + 3 arestas (suficiente p/ ponto mais proximo)
        aa = np.einsum('tj,tj->t', ab, ab); bb = np.einsum('tj,tj->t', ab, ac)
        cc = np.einsum('tj,tj->t', ac, ac)
        det = aa * cc - bb * bb
        u = np.clip((d1 * cc - d2 * bb) / np.maximum(det, 1e-18), 0, 1)
        v = np.clip((d2 * aa - d1 * bb) / np.maximum(det, 1e-18), 0, 1)
        over = u + v > 1
        u = np.where(over, u / np.maximum(u + v, 1e-18), u)
        v = np.where(over, v / np.maximum(u + v, 1e-18), v)
        cand = [a[None] + u[..., None] * ab[None] + v[..., None] * ac[None]]
        for p0, p1 in [(a, b), (b, c), (c, a)]:
            seg = p1 - p0
            t = np.clip(np.einsum('mtj,tj->mt', p[:, None, :] - p0[None], seg)
                        / np.maximum(np.einsum('tj,tj->t', seg, seg), 1e-18), 0, 1)
            cand.append(p0[None] + t[..., None] * seg[None])
        for cd in cand:
            dd = np.linalg.norm(cd - p[:, None, :], axis=2)
            k = np.argmin(dd, axis=1)
            rows = np.arange(len(p))
            better = dd[rows, k] < best[s:s + 64]
            out[s:s + 64][better] = cd[rows, k][better]
            best[s:s + 64][better] = dd[rows, k][better]
    return out, best


def recompute_normals(pos, idx):
    accn = np.zeros_like(pos)
    cr = np.cross(pos[idx[:, 1]] - pos[idx[:, 0]], pos[idx[:, 2]] - pos[idx[:, 0]])
    for ii in (idx[:, 0], idx[:, 1], idx[:, 2]):
        np.add.at(accn, ii, cr)
    ln = np.linalg.norm(accn, axis=1, keepdims=True)
    return accn / np.maximum(ln, 1e-12)


def blend_weights(joints_a, w_a, joints_b, w_b, t):
    """(1-t)*b + t*a por vertice, top-4 renormalizado."""
    out_j = np.zeros_like(joints_a); out_w = np.zeros_like(w_a)
    for i in range(len(joints_a)):
        d = {}
        for jj, ww in zip(joints_a[i], w_a[i]):
            d[int(jj)] = d.get(int(jj), 0.0) + t[i] * float(ww)
        for jj, ww in zip(joints_b[i], w_b[i]):
            d[int(jj)] = d.get(int(jj), 0.0) + (1 - t[i]) * float(ww)
        top = sorted(d.items(), key=lambda kv: -kv[1])[:4]
        s = sum(v for _, v in top) or 1.0
        for k, (jj, ww) in enumerate(top):
            out_j[i, k] = jj; out_w[i, k] = ww / s
    return out_j, out_w


def face_uv(limpa_prim, atual_prim):
    """UV emit transplantada por posicao exata de canto de triangulo."""
    def key(p):
        return tuple(np.round(p, 5))
    amap = {}
    for t in atual_prim['idx']:
        k = tuple(sorted(key(atual_prim['POSITION'][i]) for i in t))
        assert k not in amap, 'tri duplicado no atual'
        amap[k] = t
    uv = np.full((len(limpa_prim['POSITION']), 2), np.nan)
    for t in limpa_prim['idx']:
        k = tuple(sorted(key(limpa_prim['POSITION'][i]) for i in t))
        assert k in amap, 'tri limpo sem correspondente no atual'
        pos2uv = {}
        for i in amap[k]:
            kk = key(atual_prim['POSITION'][i])
            if kk in pos2uv:
                assert np.allclose(pos2uv[kk], atual_prim['TEXCOORD_0'][i]), 'canto ambiguo'
            pos2uv[kk] = atual_prim['TEXCOORD_0'][i]
        for i in t:
            u = pos2uv[key(limpa_prim['POSITION'][i])]
            if np.isnan(uv[i, 0]):
                uv[i] = u
            else:
                assert np.allclose(uv[i], u, atol=1e-6), 'conflito de UV em vertice'
    assert not np.isnan(uv).any()
    return uv


class Writer:
    """Reconstroi o GLB da limpa copiando accessors verbatim + novos."""
    def __init__(self, j, b):
        self.j = json.loads(json.dumps(j)); self.bin = bytearray(); self.bvs = []
        for a in self.j['accessors']:
            raw = self._acc_bytes(j, b, a)
            a['bufferView'] = self._add_bv(raw)
            a.pop('byteOffset', None); a.pop('sparse', None)
    @staticmethod
    def _acc_bytes(j, b, a):
        bv = j['bufferViews'][a['bufferView']]
        o = bv.get('byteOffset', 0) + a.get('byteOffset', 0)
        n = a['count'] * NC[a['type']] * np.dtype(DT[a['componentType']]).itemsize
        assert 'sparse' not in a, 'sparse nao esperado na limpa'
        return b[o:o + n]
    def _add_bv(self, raw):
        while len(self.bin) % 4:
            self.bin.append(0)
        off = len(self.bin); self.bin.extend(raw)
        self.bvs.append({'buffer': 0, 'byteOffset': off, 'byteLength': len(raw)})
        return len(self.bvs) - 1
    def add_acc(self, arr, comp_type, typ):
        arr = np.asarray(arr)
        a = {'bufferView': self._add_bv(arr.tobytes()), 'componentType': comp_type,
             'count': len(arr), 'type': typ}
        if typ == 'VEC3' and comp_type == 5126:
            a['min'] = arr.min(0).astype(float).tolist()
            a['max'] = arr.max(0).astype(float).tolist()
        self.j['accessors'].append(a)
        return len(self.j['accessors']) - 1
    def add_image(self, raw, name):
        bv = self._add_bv(raw)
        self.j.setdefault('images', []).append(
            {'bufferView': bv, 'mimeType': 'image/png', 'name': name})
        return len(self.j['images']) - 1
    def finish(self, out):
        self.j['bufferViews'] = self.bvs
        self.j['buffers'] = [{'byteLength': len(self.bin)}]
        jb = json.dumps(self.j, separators=(',', ':')).encode()
        jb += b' ' * ((4 - len(jb) % 4) % 4)
        bb = bytes(self.bin); bb += b'\x00' * ((4 - len(bb) % 4) % 4)
        data = (struct.pack('<III', 0x46546C67, 2, 12 + 8 + len(jb) + 8 + len(bb))
                + struct.pack('<I', len(jb)) + b'JSON' + jb
                + struct.pack('<I', len(bb)) + b'BIN\x00' + bb)
        Path(out).write_bytes(data)
        return len(data), hashlib.sha256(data).hexdigest()


def make_prim(w, pos, nor, uv, joints, weights, idx, mat):
    return {'attributes': {
        'POSITION': w.add_acc(pos.astype(np.float32), 5126, 'VEC3'),
        'NORMAL': w.add_acc(nor.astype(np.float32), 5126, 'VEC3'),
        'TEXCOORD_0': w.add_acc(uv.astype(np.float32), 5126, 'VEC2'),
        'TEXCOORD_1': w.add_acc(uv.astype(np.float32), 5126, 'VEC2'),
        'JOINTS_0': w.add_acc(joints.astype(np.uint16), 5123, 'VEC4'),
        'WEIGHTS_0': w.add_acc(weights.astype(np.float32), 5126, 'VEC4')},
        'indices': w.add_acc(idx.astype(np.uint32).ravel(), 5125, 'SCALAR'),
        'material': mat, 'mode': 4}


def main():
    ap = argparse.ArgumentParser()
    here = Path(__file__).resolve().parent
    ap.add_argument('--limpa', default=str(here / '../export/hibana_limpa.glb'))
    ap.add_argument('--patch', default=str(Path.home() /
                    'workspace/scratch/retomada4-seios-2026-12-15/hibana_patch_h16.glb'))
    ap.add_argument('--atual', required=True, help='GLB ce3b786 (git show da wt)')
    ap.add_argument('--out', default=str(here / 'hibana_limpa_v1.glb'))
    ap.add_argument('--metricas', default=str(here / 'metricas_camada1.json'))
    args = ap.parse_args()
    assert Path(args.out).resolve() != Path(args.limpa).resolve(), 'nao sobrescrever a v0'
    M = {}
    jl, bl = load(args.limpa); jp, bp = load(args.patch); ja, ba = load(args.atual)
    for nm, p in [('limpa', args.limpa), ('patch', args.patch), ('atual', args.atual)]:
        M[nm + '_sha256'] = hashlib.sha256(Path(p).read_bytes()).hexdigest()
    jn = joint_names(jl)
    assert jn == joint_names(jp) == joint_names(ja), 'ordem de juntas difere'
    M['juntas'] = len(jn)
    w = Writer(jl, bl)
    mat_idx = {m['name']: i for i, m in enumerate(w.j['materials'])}

    # ---------- 1. patch H16 sobre body.011 limpo ----------
    body = prim(jl, bl, 'body.011', 0)
    pos, idx = body['POSITION'], body['idx']
    cen = pos[idx].mean(1)
    cut = ((cen[:, 1] > CUT['y0']) & (cen[:, 1] < CUT['y1'])
           & (np.abs(cen[:, 0]) < CUT['xmax']) & (cen[:, 2] > CUT['zmin']))
    kept = idx[~cut]
    M['body011_tris'] = {'limpa': int(len(idx)), 'cortados': int(cut.sum()),
                         'ficam': int(len(kept))}
    patch = prim(jp, bp, 'body.011', 1)      # superficie H16 (skin.001)
    areola = prim(jp, bp, 'body.011', 2)     # areola/bico autorado
    assert patch['mat'] == 'skin.001' and areola['mat'] == 'skin.nipple.005'
    pp = patch['POSITION'].copy()
    border = boundary_verts(patch['idx'])
    geo = geodesic_to_border(pp, patch['idx'], border)
    band = geo < BLEND_M
    # alvo: superficie limpa restante perto do peito
    kc = pos[kept].mean(1)
    near = kept[(kc[:, 1] > 0.88) & (kc[:, 1] < 1.62)
                & (np.abs(kc[:, 0]) < 0.42) & (kc[:, 2] > -0.16)]
    target, tdist = closest_on_tris(pp[band], pos[near])
    t = np.clip(geo[band] / BLEND_M, 0, 1); t = t * t * (3 - 2 * t)
    seated = pp.copy()
    seated[band] = (1 - t)[:, None] * target + t[:, None] * pp[band]
    disp = np.linalg.norm(seated - pp, axis=1)
    M['patch'] = {'verts': int(len(pp)), 'tris': int(len(patch['idx'])),
                  'borda_verts': int(len(border)), 'banda_blend_verts': int(band.sum()),
                  'borda_dist_limpa_mm': {k: round(float(v), 1) for k, v in zip(
                      ['med', 'p95', 'max'],
                      np.percentile(tdist[geo[band] == 0] * 1000, [50, 95, 100]))},
                  'deslocamento_mm': {k: round(float(v), 1) for k, v in zip(
                      ['med_banda', 'p95_banda', 'max'],
                      [np.median(disp[band]) * 1000, np.percentile(disp[band], 95) * 1000,
                       disp.max() * 1000])},
                  'interior_intacto_verts': int((~band).sum())}
    # pesos: blend na banda p/ vertice limpo restante mais proximo
    kept_verts = np.unique(kept.ravel())
    _, nn = cKDTree(pos[kept_verts]).query(pp[band])
    src_v = kept_verts[nn]
    pj, pw = patch['JOINTS_0'].copy(), patch['WEIGHTS_0'].copy()
    bj, bw = blend_weights(patch['JOINTS_0'][band], patch['WEIGHTS_0'][band],
                           body['JOINTS_0'][src_v], body['WEIGHTS_0'][src_v], t)
    pj[band], pw[band] = bj, bw
    pnor = recompute_normals(seated, patch['idx'])
    node = next(n for n in w.j['nodes'] if n.get('name') == 'body.011')
    mesh = w.j['meshes'][node['mesh']]
    prim0 = mesh['primitives'][0]
    prim0['indices'] = w.add_acc(kept.astype(np.uint32).ravel(), 5125, 'SCALAR')
    mesh['primitives'] = [prim0,
                          make_prim(w, seated, pnor, patch['TEXCOORD_0'], pj, pw,
                                    patch['idx'], mat_idx['skin.001']),
                          make_prim(w, areola['POSITION'], areola['NORMAL'],
                                    areola['TEXCOORD_0'], areola['JOINTS_0'],
                                    areola['WEIGHTS_0'], areola['idx'],
                                    mat_idx['skin.nipple.005'])]
    M['areola'] = {'verts': int(len(areola['POSITION'])), 'tris': int(len(areola['idx'])),
                   'verbatim': True}
    nip = w.j['materials'][mat_idx['skin.nipple.005']]['pbrMetallicRoughness']
    nip['baseColorFactor'] = [0.86, 0.30, 0.40, 1.0]

    # ---------- 2. rosto emit ----------
    w.j['samplers'] = ja.get('samplers', [{'magFilter': 9729, 'minFilter': 9987}])
    w.j['textures'] = []
    tex_of_mat = {}
    for m in ja['materials']:
        if m['name'] in FACE_MATS:
            tex_of_mat[m['name']] = m['pbrMetallicRoughness']['baseColorTexture']['index']
    img_of_tex = {i: t['source'] for i, t in enumerate(ja['textures'])}
    M['rosto'] = {}
    for name in FACE_MATS:
        img = ja['images'][img_of_tex[tex_of_mat[name]]]
        bv = ja['bufferViews'][img['bufferView']]
        raw = ba[bv.get('byteOffset', 0):bv.get('byteOffset', 0) + bv['byteLength']]
        assert raw[:8] == b'\x89PNG\r\n\x1a\n'
        ii = w.add_image(raw, img['name'])
        w.j['textures'].append({'sampler': 0, 'source': ii})
        pbr = w.j['materials'][mat_idx[name]]['pbrMetallicRoughness']
        pbr.pop('baseColorFactor', None)
        pbr['baseColorTexture'] = {'index': len(w.j['textures']) - 1}
        M['rosto'][name] = {'imagem': img['name'], 'bytes': len(raw),
                            'sha256': hashlib.sha256(raw).hexdigest()}
    # UV transplantada nos prims do head.002 com esses materiais
    head_node = next(n for n in w.j['nodes'] if n.get('name') == 'head.002')
    for pi, pr in enumerate(w.j['meshes'][head_node['mesh']]['primitives']):
        name = w.j['materials'][pr['material']]['name']
        if name not in FACE_MATS:
            continue
        uv = face_uv(prim(jl, bl, 'head.002', pi), prim(ja, ba, 'head.002', pi))
        pr['attributes']['TEXCOORD_0'] = w.add_acc(uv.astype(np.float32), 5126, 'VEC2')
        pr['attributes']['TEXCOORD_1'] = w.add_acc(uv.astype(np.float32), 5126, 'VEC2')
        M['rosto'][name]['uv_verts'] = int(len(uv))
        M['rosto'][name]['uv_range'] = [np.round(uv.min(0), 3).tolist(),
                                        np.round(uv.max(0), 3).tolist()]

    # ---------- 3. hair_back espelhado ----------
    spine006 = jn.index('DEF-spine.006')
    hb_prims = []
    M['hair_back'] = {'metodo': 'hair.front.004 limpa espelhada z=2*0.045-z, '
                                'pesos rigidos DEF-spine.006', 'prims': []}
    for pi in (0, 1):
        f = prim(jl, bl, 'hair.front.004', pi)
        mp = f['POSITION'].copy(); mp[:, 2] = 2 * MIRROR_Z - mp[:, 2]
        mn = f['NORMAL'].copy(); mn[:, 2] *= -1
        midx = f['idx'][:, [0, 2, 1]]                    # winding invertido
        mj = np.zeros((len(mp), 4), dtype=np.uint16); mj[:, 0] = spine006
        mw = np.zeros((len(mp), 4)); mw[:, 0] = 1.0
        hb_prims.append(make_prim(w, mp, mn, f['TEXCOORD_0'], mj, mw, midx,
                                  mat_idx[f['mat']]))
        M['hair_back']['prims'].append(
            {'mat': f['mat'], 'verts': int(len(mp)), 'tris': int(len(midx)),
             'bbox_min': np.round(mp.min(0), 3).tolist(),
             'bbox_max': np.round(mp.max(0), 3).tolist()})
    w.j['meshes'].append({'name': 'hair.back.001', 'primitives': hb_prims})
    w.j['nodes'].append({'name': 'hair.back.001', 'mesh': len(w.j['meshes']) - 1,
                         'skin': 0})
    arm = next(n for n in w.j['nodes'] if n.get('name') == 'ArmatureHibana')
    arm.setdefault('children', []).append(len(w.j['nodes']) - 1)

    size, sha = w.finish(args.out)
    M['out'] = {'path': args.out, 'bytes': size, 'sha256': sha}
    Path(args.metricas).write_text(json.dumps(M, indent=1, ensure_ascii=False))
    print(json.dumps(M, indent=1, ensure_ascii=False))


if __name__ == '__main__':
    main()
