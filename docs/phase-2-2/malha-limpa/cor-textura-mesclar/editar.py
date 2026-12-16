#!/usr/bin/env python3
"""Mesclar cor/normais nadegas x costas/coxas (Lucas 2026-12-16):
material ja e o mesmo (skin.001) e COLOR_0 ~1; a fronteira visivel e
normal editada da regiao + lados mais claros que o centro (normal p/ luz).
1) difusao de normais em grafo soldado na faixa costas-cintura-nadega-coxa;
2) compensacao COLOR_0 escurecendo lados gradualmente (sem degrau).
Patch (centro |x|<0.05, y0.78-0.98) e sulco preservados. Mesmo tamanho."""
import os, sys, json, struct
import numpy as np
sys.path.insert(0, os.path.expanduser('~/workspace/scratch/malha-limpa-2026-12-15/dobra'))
from reparar_dobra import Glb, edges_of

DOSE = float(os.environ.get('DOSE', '1.0'))

def ss(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)

def main():
    inp, out = sys.argv[1], sys.argv[2]
    g = Glb(inp)
    data = bytearray(g.data)
    prim = g.g['meshes'][3]['primitives'][0]
    assert g.g['materials'][prim['material']]['name'] == 'skin.001'
    pos = g.acc(prim['attributes']['POSITION']).astype(float)
    nrm = g.acc(prim['attributes']['NORMAL']).astype(float)
    col = g.acc(prim['attributes']['COLOR_0']).astype(float)
    idx = g.acc(prim['indices']).reshape(-1).astype(int)
    x, y, z = pos[:, 0], pos[:, 1], pos[:, 2]
    post = np.clip((-nrm[:, 2] + 0.15) / 0.55, 0, 1)
    patch = (1 - ss(0.035, 0.06, np.abs(x))) * ss(0.74, 0.80, y) * (1 - ss(0.96, 1.02, y))
    sulco = 1 - 0.75 * (1 - ss(0.015, 0.045, np.abs(x))) * ss(0.80, 0.90, y) * (1 - ss(1.10, 1.20, y))
    valid = (np.linalg.norm(nrm, axis=1) > 0.5).astype(float)
    faixa = ss(0.58, 0.74, y) * (1 - ss(1.28, 1.44, y))
    mask = faixa * np.maximum(post, ss(0.14, 0.22, np.abs(x)) * 0.8) * sulco * (1 - patch) * (1 - ss(0.26, 0.32, np.abs(x))) * valid
    # grafo soldado por posicao quantizada
    key = np.round(pos / 1e-5).astype(np.int64)
    _, weld = np.unique(key, axis=0, return_inverse=True)
    e = edges_of(idx)
    ew = np.unique(np.sort(weld[e], 1), axis=0)
    ew = ew[ew[:, 0] != ew[:, 1]]
    n_w = weld.max() + 1
    # normais medias por no soldado
    nw = np.zeros((n_w, 3)); np.add.at(nw, weld, nrm)
    nw /= (np.linalg.norm(nw, axis=1, keepdims=True) + 1e-9)
    mw = np.zeros(n_w); np.add.at(mw, weld, mask)
    cnt = np.bincount(weld, minlength=n_w)
    mw /= np.maximum(cnt, 1)
    deg = np.bincount(ew.ravel(), minlength=n_w).astype(float)
    for _ in range(int(60 * DOSE)):
        acc = np.zeros_like(nw)
        np.add.at(acc, ew[:, 0], nw[ew[:, 1]])
        np.add.at(acc, ew[:, 1], nw[ew[:, 0]])
        mean = acc / np.maximum(deg, 1)[:, None]
        lam = (0.32 * mw)[:, None]
        nw = nw * (1 - lam) + mean * lam
        nw /= (np.linalg.norm(nw, axis=1, keepdims=True) + 1e-9)
    k = (0.88 * mask)[:, None]
    nrm_new = nrm * (1 - k) + nw[weld] * k
    nrm_new /= (np.linalg.norm(nrm_new, axis=1, keepdims=True) + 1e-9)
    nrm_new[valid < 0.5] = nrm[valid < 0.5]
    ang = np.degrees(np.arccos(np.clip((nrm * nrm_new).sum(1), -1, 1)))
    # COLOR_0: lados mais claros -> escurecer gradual
    side = ss(0.085, 0.205, np.abs(x))
    band = ss(0.70, 0.84, y) * (1 - ss(1.10, 1.26, y))
    # compensacao do degrau do ramp: normal p/ baixo (massa baixa) escurece,
    # normal p/ cima (topo/costas) clareia; COLOR cancela o salto na linha.
    # igualar no tom da massa baixa: escurece topo/costas/lados claros
    topo = ss(0.94, 1.03, y) * (1 - ss(1.08, 1.22, y)) * post * (1 - patch)
    fator = (1 - 0.34 * DOSE * side * band * post * (1 - patch)) * (1 - 0.18 * DOSE * topo)
    col_new = col.copy(); col_new[:, :3] *= fator[:, None]
    for attr, arr in [('NORMAL', nrm_new), ('COLOR_0', col_new)]:
        off, nb = g.acc_range(prim['attributes'][attr])
        b = arr.astype('<f4').tobytes()
        assert len(b) == nb, (attr, len(b), nb)
        data[off:off + nb] = b
    # prim1 (tronco sobreposto, sem COLOR_0) le mais clara e termina em
    # y~0.97: fronteira horizontal. COLOR_0 novo: escurece gradual perto
    # da fronteira + lados, funde nas costas.
    prim1 = g.g['meshes'][3]['primitives'][1]
    pos1 = g.acc(prim1['attributes']['POSITION']).astype(float)
    nrm1 = g.acc(prim1['attributes']['NORMAL']).astype(float)
    x1, y1 = pos1[:, 0], pos1[:, 1]
    post1 = np.clip((-nrm1[:, 2] + 0.15) / 0.55, 0, 1)
    escurece = 1 - 0.18 * DOSE * ss(0.94, 1.03, y1) * (1 - ss(1.08, 1.22, y1)) * post1
    lado1 = 1 - 0.34 * DOSE * ss(0.085, 0.205, np.abs(x1)) * (1 - ss(1.10, 1.26, y1)) * post1
    col1 = np.ones((len(pos1), 3), dtype='<f4') * (escurece * lado1)[:, None].astype('<f4')
    gj = json.loads(json.dumps(g.g))
    binb = bytearray(g.bin)
    while len(binb) % 4: binb.append(0)
    off = len(binb); binb += col1.tobytes()
    gj['bufferViews'].append({'buffer': 0, 'byteOffset': off, 'byteLength': len(col1.tobytes())})
    gj['accessors'].append({'bufferView': len(gj['bufferViews']) - 1, 'componentType': 5126,
                            'count': len(pos1), 'type': 'VEC3',
                            'min': col1.min(0).tolist(), 'max': col1.max(0).tolist()})
    gj['meshes'][3]['primitives'][1]['attributes']['COLOR_0'] = len(gj['accessors']) - 1
    gj['buffers'][0]['byteLength'] = len(binb)
    # reaplicar edicoes prim0 sobre o bin novo (mesmos offsets)
    for attr, arr in [('NORMAL', nrm_new), ('COLOR_0', col_new)]:
        o, nb = g.acc_range(prim['attributes'][attr])
        binb[o - g.bin_off:o - g.bin_off + nb] = arr.astype('<f4').tobytes()
    js = json.dumps(gj).encode()
    while len(js) % 4: js += b' '
    total = 12 + 8 + len(js) + 8 + len(binb)
    data = bytearray(struct.pack('<III', 0x46546C67, 2, total)
                     + struct.pack('<II', len(js), 0x4E4F534A) + js
                     + struct.pack('<II', len(binb), 0x004E4942) + binb)
    open(out, 'wb').write(data)
    print(f"mask>0.5: {(mask>0.5).sum()} ang p50={np.percentile(ang[mask>0.5],50):.2f} "
          f"p95={np.percentile(ang[mask>0.5],95):.2f} max={ang.max():.2f} "
          f"cor fator min={fator.min():.3f} verts<0.97: {(fator<0.97).sum()} tam={len(data)}")

if __name__ == '__main__':
    main()
