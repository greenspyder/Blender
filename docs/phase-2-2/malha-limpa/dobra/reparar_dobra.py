#!/usr/bin/env python3
"""Reparo de pesos da dobra nadega x coxa, reaplicavel sobre GLB limpo.

Uso: reparar_dobra.py <entrada.glb> <saida.glb> [--limiar 0.12] [--medial]

Adaptacao fiel de retomada3-buracos-2026-12-15/scripts/fechar_buracos.py
(degraus.py + suavizar.py, commit 4154991), sem dependencia daquela pasta:
1. degraus: arestas com salto de peso L1 > limiar (padrao 0,12) na mascara
   da dobra (posterior, y 0,78-1,10, fora do sulco |x|<0,03-0,07) sao
   aproximadas ate o limiar, difusao espelhada L/R (vizinho do outro lado
   entra com L/R trocados, p/ o sulco nao misturar thigh.L com thigh.R);
2. (opt-in --medial) suavizacao laplaciana da faixa medial do perineo
   (|x|<0,04-0,08, y 0,74-1,00, z<0), 60 iteracoes lambda 0,5. DESLIGADO
   por padrao na malha limpa: medido 2026-12-15, ele reintroduz degraus
   (281 arestas L1>0,12 vs 40 so com o estagio 1) e desloca o perineo
   ate 17,5 mm ja na base; na malha velha fechava a teia entre as coxas,
   que a folha da limpa nao mostra. Ligar so se o render pedir.
Conjunto difundido: thigh/thigh.001/pelvis L/R + spine/spine.001 (DEF-).
Massa relativa por vertice preservada; influencias fora do conjunto intactas.
Vale p/ todas as primitivas com JOINTS_0 (pele + roupa, mesma formula).

So bytes de JOINTS_0/WEIGHTS_0 mudam: a saida e copia da entrada com esses
trechos sobrescritos no lugar (mesmo tamanho); posicao/normal/UV/COLOR_0
byte a byte — provado ao final comparando os intervalos de cada atributo.
Nunca sobrescreve a entrada nem escreve dentro de um diretorio export/.
"""
import argparse, hashlib, json, os, struct, sys
import numpy as np

REL = ['DEF-thigh.L', 'DEF-thigh.R', 'DEF-thigh.L.001', 'DEF-thigh.R.001',
       'DEF-pelvis.L', 'DEF-pelvis.R', 'DEF-spine', 'DEF-spine.001']
SWAP_PAIRS = [(0, 1), (2, 3), (4, 5)]  # L<->R dentro de REL
CT = {5121: 'u1', 5123: 'u2', 5125: 'u4', 5126: 'f4'}
NCOMP = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4, 'MAT4': 16}


def smoothstep(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def mask_of(pos, nrm):
    """Mascara da dobra (identica a suavizar.mask_of original)."""
    post = np.clip((-nrm[:, 2] - 0.05) / 0.35, 0, 1)
    post = post * post * (3 - 2 * post)
    y = smoothstep(0.78, 0.88, pos[:, 1]) * (1 - smoothstep(1.04, 1.10, pos[:, 1]))
    lat = 1 - smoothstep(0.18, 0.24, np.abs(pos[:, 0]))
    medial = 0.5 * (1 - smoothstep(0.05, 0.09, np.abs(pos[:, 0]))) * \
        smoothstep(0.76, 0.84, pos[:, 1]) * (1 - smoothstep(0.98, 1.04, pos[:, 1])) * \
        (1 - smoothstep(-0.02, 0.03, pos[:, 2]))
    sulco = smoothstep(0.03, 0.07, np.abs(pos[:, 0]))
    return np.maximum(post * y * lat * sulco,
                      medial * (1 - smoothstep(0.90, 0.96, pos[:, 1])))


def medial_mask(pos):
    return (1 - smoothstep(0.04, 0.08, np.abs(pos[:, 0]))) * \
        smoothstep(0.74, 0.82, pos[:, 1]) * (1 - smoothstep(0.94, 1.00, pos[:, 1])) * \
        (1 - smoothstep(-0.02, 0.03, pos[:, 2]))


class Glb:
    def __init__(self, path):
        self.path = path
        self.data = open(path, 'rb').read()
        assert self.data[:4] == b'glTF', 'nao e GLB'
        ln = struct.unpack('<I', self.data[12:16])[0]
        self.g = json.loads(self.data[20:20 + ln])
        self.bin_off = 20 + ln + 8
        bln = struct.unpack('<I', self.data[20 + ln:24 + ln])[0]
        self.bin = self.data[self.bin_off:self.bin_off + bln]
        self.joint_names = [self.g['nodes'][j].get('name')
                            for j in self.g['skins'][0]['joints']]
        self.rel_idx = [self.joint_names.index(n) for n in REL]
        # nome do no dono de cada mesh (body.011 etc.)
        self.mesh_node = {}
        for n in self.g['nodes']:
            if 'mesh' in n:
                self.mesh_node[n['mesh']] = n.get('name')

    def acc_range(self, i):
        """(offset absoluto no arquivo, nbytes) do accessor i, sem stride."""
        a = self.g['accessors'][i]
        bv = self.g['bufferViews'][a['bufferView']]
        assert 'byteStride' not in bv, f'accessor {i} com byteStride nao suportado'
        nbytes = a['count'] * NCOMP[a['type']] * np.dtype(CT[a['componentType']]).itemsize
        return self.bin_off + bv.get('byteOffset', 0) + a.get('byteOffset', 0), nbytes

    def acc(self, i):
        a = self.g['accessors'][i]
        bv = self.g['bufferViews'][a['bufferView']]
        assert 'byteStride' not in bv, f'accessor {i} com byteStride nao suportado'
        return np.frombuffer(self.bin, dtype=CT[a['componentType']],
                             count=a['count'] * NCOMP[a['type']],
                             offset=bv.get('byteOffset', 0) + a.get('byteOffset', 0)
                             ).reshape(-1, NCOMP[a['type']])

    def prims(self):
        for mi, mesh in enumerate(self.g['meshes']):
            for pi, prim in enumerate(mesh['primitives']):
                if 'JOINTS_0' in prim['attributes'] and 'indices' in prim:
                    yield mi, pi, prim

    def prim_arrays(self, prim):
        a = prim['attributes']
        return (self.acc(a['POSITION']).astype(float),
                self.acc(a['NORMAL']).astype(float),
                self.acc(a['JOINTS_0']).astype(int),
                self.acc(a['WEIGHTS_0']).astype(float),
                self.acc(prim['indices']).reshape(-1).astype(int))


def rel_weights(joints, weights, rel_idx):
    # Acumula (+=), nao atribui: o original usava '=' e um slot de padding
    # peso 0 com a mesma junta depois do slot real zerava o peso lido
    # (28 verts no ce3b786; a propria repack antiga criava esse padding).
    W = np.zeros((len(joints), len(rel_idx)))
    for ci, jj in enumerate(rel_idx):
        for k in range(4):
            m = joints[:, k] == jj
            W[m, ci] += weights[m, k]
    return W


def edges_of(idx):
    tris = idx.reshape(-1, 3)
    return np.unique(np.sort(np.concatenate(
        [tris[:, [0, 1]], tris[:, [1, 2]], tris[:, [2, 0]]]), 1), axis=0)


def swap_vec():
    swap = np.arange(len(REL))
    for a, b in SWAP_PAIRS:
        swap[a], swap[b] = b, a
    return swap


def repack(joints, weights, rel_idx, W, W0):
    """Grava W de volta em top-4 JOINTS/WEIGHTS so nos verts tocados."""
    relset = set(rel_idx)
    new_j, new_w = joints.copy(), weights.copy()
    touched = np.where(np.abs(W - W0).max(1) > 0.005)[0]
    for i in touched:
        d = {}
        for k in range(4):
            if joints[i, k] not in relset and weights[i, k] > 0:
                d[int(joints[i, k])] = d.get(int(joints[i, k]), 0) + float(weights[i, k])
        for ci, jj in enumerate(rel_idx):
            if W[i, ci] > 1e-5:
                d[jj] = d.get(jj, 0) + float(W[i, ci])
        top = sorted(d.items(), key=lambda kv: -kv[1])[:4]
        s = sum(v for _, v in top)
        for k in range(4):
            if k < len(top):
                new_j[i, k] = top[k][0]; new_w[i, k] = top[k][1] / s
            else:
                # padding junta 0 (root), nao top[0] como no original:
                # mesmo peso 0, sem duplicar junta nos slots do vertice
                new_j[i, k] = 0; new_w[i, k] = 0.0
    return new_j, new_w, len(touched)


def repair_degrees(pos, nrm, joints, weights, idx, rel_idx, thresh=0.12,
                   iters=300, rate=0.08):
    """Estagio 1 (degraus.repair_prim): so arestas acima do limiar difundem."""
    W = rel_weights(joints, weights, rel_idx)
    mask = mask_of(pos, nrm)
    if mask.max() <= 0.01:
        return joints, weights, 0
    edges = edges_of(idx)
    emask = np.minimum(mask[edges[:, 0]], mask[edges[:, 1]])
    edges, emask = edges[emask > 0.05], emask[emask > 0.05]
    swap = swap_vec()
    cross = (pos[edges[:, 0], 0] * pos[edges[:, 1], 0]) < 0
    mass = W.sum(1, keepdims=True)
    W0 = W.copy()
    for _ in range(iters):
        Wa = W[edges[:, 0]]
        Wb = W[edges[:, 1]].copy()
        Wb[cross] = Wb[cross][:, swap]
        act = np.abs(Wa - Wb).sum(1) > thresh
        if not act.any():
            break
        pull = np.zeros_like(W)
        delta = (Wb - Wa) * (rate * emask)[:, None]
        delta[~act] = 0
        np.add.at(pull, edges[:, 0], delta)
        delta_b = delta.copy()
        delta_b[cross] = delta_b[cross][:, swap]
        np.add.at(pull, edges[:, 1], -delta_b)
        W = np.clip(W + pull, 0, None)
        s = W.sum(1, keepdims=True)
        W = np.where(s > 1e-9, W / np.maximum(s, 1e-9) * mass, W)
    return repack(joints, weights, rel_idx, W, W0)


def smooth_medial(pos, joints, weights, idx, rel_idx, iters=60, lam=0.5):
    """Estagio 2 (suavizar.smooth_prim com mascara medial do perineo)."""
    W = rel_weights(joints, weights, rel_idx)
    mask = medial_mask(pos)
    if mask.max() <= 0.01 or W.sum() <= 0:
        return joints, weights, 0
    edges = edges_of(idx)
    deg = np.zeros(len(pos))
    np.add.at(deg, edges[:, 0], 1); np.add.at(deg, edges[:, 1], 1)
    mass = W.sum(1, keepdims=True)
    W0 = W.copy()
    swap = swap_vec()
    cross = (pos[edges[:, 0], 0] * pos[edges[:, 1], 0]) < 0
    for _ in range(iters):
        acc = np.zeros_like(W)
        src1 = W[edges[:, 1]].copy(); src0 = W[edges[:, 0]].copy()
        src1[cross] = src1[cross][:, swap]
        src0[cross] = src0[cross][:, swap]
        np.add.at(acc, edges[:, 0], src1)
        np.add.at(acc, edges[:, 1], src0)
        avg = acc / np.maximum(deg, 1)[:, None]
        W = W + (lam * mask)[:, None] * (avg - W)
        W = np.clip(W, 0, None)
        s = W.sum(1, keepdims=True)
        W = np.where(s > 1e-9, W / np.maximum(s, 1e-9) * mass, W)
    return repack(joints, weights, rel_idx, W, W0)


def main():
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument('entrada'); ap.add_argument('saida')
    ap.add_argument('--limiar', type=float, default=0.12)
    ap.add_argument('--medial', action='store_true', help='estagio 2 medial (ver docstring)')
    args = ap.parse_args()
    src, out = os.path.abspath(args.entrada), os.path.abspath(args.saida)
    if src == out:
        sys.exit('ERRO: saida = entrada; nunca sobrescrever a fonte')
    if os.path.basename(os.path.dirname(out)) == 'export':
        sys.exit('ERRO: saida dentro de export/ proibida (fonte limpa intacta)')

    glb = Glb(src)
    data = bytearray(glb.data)
    seen_acc = set()
    total = 0
    for mi, pi, prim in glb.prims():
        a = prim['attributes']
        for attr in ('JOINTS_0', 'WEIGHTS_0'):
            assert a[attr] not in seen_acc, f'accessor {attr} compartilhado'
            seen_acc.add(a[attr])
        pos, nrm, joints, weights, idx = glb.prim_arrays(prim)
        joints, weights, t1 = repair_degrees(pos, nrm, joints, weights, idx,
                                             glb.rel_idx, args.limiar)
        t2 = 0
        if args.medial:
            joints, weights, t2 = smooth_medial(pos, joints, weights, idx, glb.rel_idx)
        if not (t1 or t2):
            continue
        total += t1 + t2
        for attr, arr in (('JOINTS_0', joints), ('WEIGHTS_0', weights)):
            acc = glb.g['accessors'][a[attr]]
            off, nbytes = glb.acc_range(a[attr])
            raw = arr.astype(CT[acc['componentType']]).tobytes()
            assert len(raw) == nbytes
            data[off:off + nbytes] = raw
        print(f"{glb.mesh_node.get(mi)} prim{pi}: degraus {t1} verts, medial {t2} verts")
    open(out, 'wb').write(data)
    print(f'verts tocados (soma estagios): {total}')
    print(f'sha256 entrada {hashlib.sha256(glb.data).hexdigest()}')
    print(f'sha256 saida   {hashlib.sha256(bytes(data)).hexdigest()}  -> {out}')
    verificar(glb, bytes(data))


def verificar(glb, out_data):
    """Prova: mesmo tamanho; bytes diferentes so dentro de JOINTS_0/WEIGHTS_0;
    POSITION/NORMAL/TEXCOORD_*/COLOR_0 byte a byte identicos."""
    assert len(out_data) == len(glb.data), 'tamanho mudou'
    allowed = np.zeros(len(glb.data), bool)
    for mi, pi, prim in glb.prims():
        for attr in ('JOINTS_0', 'WEIGHTS_0'):
            off, n = glb.acc_range(prim['attributes'][attr])
            allowed[off:off + n] = True
    diff = np.frombuffer(glb.data, 'u1') != np.frombuffer(out_data, 'u1')
    fora = int((diff & ~allowed).sum())
    print(f'bytes diferentes: {int(diff.sum())} (fora de JOINTS/WEIGHTS: {fora})')
    assert fora == 0
    for mi, pi, prim in glb.prims():
        for attr, ai in prim['attributes'].items():
            if attr in ('JOINTS_0', 'WEIGHTS_0'):
                continue
            off, n = glb.acc_range(ai)
            assert glb.data[off:off + n] == out_data[off:off + n], \
                f'{glb.mesh_node.get(mi)} prim{pi} {attr} mudou!'
    print('prova byte a byte: POSITION/NORMAL/UV/COLOR_0 identicos em todas as prims')


if __name__ == '__main__':
    main()
