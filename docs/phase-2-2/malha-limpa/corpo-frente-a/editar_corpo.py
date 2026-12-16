#!/usr/bin/env python3
"""Frente A corpo Hibana sobre GLB 007fe92 (nao commitar; scratch).

Alvos: 1 rolo cintura amazon/ride; 2 domo residual ride/boner + pontinha
ride; 3 linha dobra reta base + cunha; 4 prateleira ass; 5 patch/umbigo
mais legivel sem cratera. Preserva volume bandas, cintura aa270fe, H16,
rosto, cabelo.

Diagnostico medido no antes: prim1 (casca torso) zmin posterior salta
-0,120 (y1,10) -> -0,060 (y1,14); saltos de peso L1 ate 1,36 nas arestas
posteriores do quadril/cintura incluindo DEF-ass (fora do conjunto que a
difusao antiga da dobra cobria). Logo: (a) Taubin mascarado estendido
y0,80-1,24 posterior (x quase restaurado p/ nao estreitar cintura/quadril),
(b) difusao de pesos incluindo DEF-ass/spine.002 na mesma faixa,
(c) relevo patch/umbigo +dose sobre o campo ja autorado.
Patch prim3/umbigo prim4 copiam posicao/peso do vertice gemeo prim0/prim1.
Roupa (body.010/dress.001) acompanha geometria+pesos.
Uso: editar_corpo.py <in.glb> <out.glb> [iter_geom] [iter_peso] [dose_patch]
"""
import os, sys
import numpy as np
sys.path.insert(0, os.path.expanduser(
    '~/workspace/scratch/malha-limpa-2026-12-15/dobra'))
from reparar_dobra import Glb, smoothstep, edges_of
from collections import defaultdict

BONES = ['DEF-spine', 'DEF-spine.001', 'DEF-spine.002',
         'DEF-pelvis.L', 'DEF-pelvis.R', 'DEF-ass.L', 'DEF-ass.R',
         'DEF-thigh.L', 'DEF-thigh.R', 'DEF-thigh.L.001', 'DEF-thigh.R.001']
GEOM = {('body.011', 0), ('body.011', 1),
        ('body.010', 0), ('body.010', 1), ('body.010', 2), ('body.010', 3),
        ('dress.001', 0), ('dress.001', 1), ('dress.001', 2), ('dress.001', 3)}


def gauss(v, c, s):
    return np.exp(-0.5 * ((v - c) / s) ** 2)


def mask_geom(pos, nrm):
    post = np.clip((-nrm[:, 2] - 0.02) / 0.40, 0, 1)
    post = np.maximum(post, 1 - smoothstep(-0.06, -0.01, pos[:, 2]))
    y = smoothstep(0.79, 0.86, pos[:, 1]) * (1 - smoothstep(1.17, 1.245, pos[:, 1]))
    lat = 1 - smoothstep(0.20, 0.26, np.abs(pos[:, 0]))
    sulco = 0.15 + 0.85 * smoothstep(0.010, 0.042, np.abs(pos[:, 0]))
    return post * y * lat * sulco * (pos[:, 2] < 0.03)


def mask_peso(pos, nrm):
    y = smoothstep(0.77, 0.85, pos[:, 1]) * (1 - smoothstep(1.18, 1.26, pos[:, 1]))
    lat = 1 - smoothstep(0.21, 0.27, np.abs(pos[:, 0]))
    # frente central (patch) protegida; centro posterior atenuado (sulco)
    frente = 1 - 0.85 * smoothstep(0.0, 0.03, pos[:, 2]) * (1 - smoothstep(0.03, 0.07, np.abs(pos[:, 0])))
    centro = 0.35 + 0.65 * smoothstep(0.008, 0.04, np.abs(pos[:, 0]))
    medial = smoothstep(0.015, 0.055, np.abs(pos[:, 0])) + smoothstep(0.98, 1.06, pos[:, 1])
    return y * lat * frente * centro * np.clip(medial, 0, 1)


def welded_edges(pos, idx):
    e = list(map(tuple, edges_of(idx)))
    groups = defaultdict(list)
    for i, p in enumerate(np.round(pos / 0.0002).astype(int)):
        groups[tuple(p)].append(i)
    for g in groups.values():
        for a, b in zip(g, g[1:]):
            e.append((a, b))
    return np.array(e), groups


def diffuse(field, e, mask, iters, lam=0.45):
    deg = np.zeros(len(field)); np.add.at(deg, e[:, 0], 1); np.add.at(deg, e[:, 1], 1)
    deg[deg == 0] = 1
    f = field.copy()
    for _ in range(iters):
        s = np.zeros_like(f)
        np.add.at(s, e[:, 0], f[e[:, 1]]); np.add.at(s, e[:, 1], f[e[:, 0]])
        f = f + (lam * mask)[:, None] * (s / deg[:, None] - f)
    return f


def taubin(pos, e, mask, iters):
    deg = np.zeros(len(pos)); np.add.at(deg, e[:, 0], 1); np.add.at(deg, e[:, 1], 1)
    deg[deg == 0] = 1
    p = pos.copy()
    for _ in range(iters):
        for k in (0.5, -0.53):
            s = np.zeros_like(p)
            np.add.at(s, e[:, 0], p[e[:, 1]]); np.add.at(s, e[:, 1], p[e[:, 0]])
            p = p + (k * mask)[:, None] * (s / deg[:, None] - p)
    return p


def main():
    inp, out = sys.argv[1], sys.argv[2]
    it_g = int(sys.argv[3]) if len(sys.argv) > 3 else 80
    it_w = int(sys.argv[4]) if len(sys.argv) > 4 else 60
    dose = float(sys.argv[5]) if len(sys.argv) > 5 else 1.0
    lombar = float(sys.argv[6]) if len(sys.argv) > 6 else 0.0
    glb = Glb(inp); data = bytearray(glb.data)
    bone_idx = [glb.joint_names.index(n) for n in BONES]
    guardados = {}  # (nome,prim) -> (pos,nrm,joints,weights) p/ patch gemeo

    for mi, pi, prim in glb.prims():
        nome = glb.mesh_node.get(mi)
        if (nome, pi) not in GEOM:
            continue
        pos, nrm, joints, weights, idx = glb.prim_arrays(prim)
        orig = pos.copy()
        e, groups = welded_edges(pos, idx)
        deg = np.zeros(len(pos)); np.add.at(deg, e[:, 0], 1); np.add.at(deg, e[:, 1], 1)
        mg = mask_geom(pos, nrm) * (deg >= 3)
        if nome == 'body.011' and pi == 1:
            mg = mg * 0.45  # casca torso esparsa: dose menor, colapsava (v1 p95 12,6mm)
        # --- geometria
        p2 = taubin(pos, e, mg, it_g)
        for g in groups.values():
            if len(g) > 1 and mg[g].max() > 0:
                p2[g] = p2[g].mean(axis=0)
        # preserva largura (cintura aa270fe/quadril): x so 35% do deslocamento
        p2[:, 0] = orig[:, 0] + 0.35 * (p2[:, 0] - orig[:, 0])
        p2[:, 1] = orig[:, 1] + 0.65 * (p2[:, 1] - orig[:, 1])
        dvec = p2 - orig; dn = np.linalg.norm(dvec, axis=1)
        over = dn > 0.014
        p2[over] = orig[over] + dvec[over] * (0.014 / dn[over])[:, None]
        # --- patch/umbigo: dose extra sobre campo autorado (sem cratera)
        if nome == 'body.011' and pi == 0 and dose > 0:
            x, y, z = orig[:, 0], orig[:, 1], orig[:, 2]
            disp = np.zeros(len(pos))
            vg = smoothstep(0.005, 0.03, z)
            disp += 0.0016 * np.exp(-((np.abs(x) - 0.017) / 0.009) ** 2) * gauss(y, 0.855, 0.045) * vg
            disp -= 0.0016 * np.exp(-(x / 0.006) ** 2) * gauss(y, 0.850, 0.040) * vg
            disp += 0.0010 * np.exp(-(x / 0.030) ** 2) * gauss(y, 0.905, 0.030) * vg
            r_an = np.sqrt(x ** 2 + (y - 0.935) ** 2)
            back = (1 - smoothstep(0.0, 0.025, z)) * smoothstep(-0.035, -0.02, z)
            disp += (0.0011 * np.exp(-((r_an - 0.011) / 0.006) ** 2)
                     - 0.0013 * np.exp(-(r_an / 0.007) ** 2)) * back
            p2 = p2 + nrm * (dose * disp)[:, None]
            print(f'patch dose extra max {np.abs(dose*disp).max()*1000:.2f}mm')
        if nome == 'body.011' and pi == 1 and dose > 0:
            x, y, z = orig[:, 0], orig[:, 1], orig[:, 2]
            nav = np.exp(-(x / 0.010) ** 2 - ((y - 1.174) / 0.013) ** 2)
            rim = np.exp(-((np.sqrt((x / 0.016) ** 2 + ((y - 1.174) / 0.020) ** 2) - 1) / 0.45) ** 2)
            dz = dose * (-0.0018 * nav + 0.0008 * rim) * smoothstep(0.3, 0.7, nrm[:, 2])
            p2[:, 2] += dz
            print(f'umbigo dose extra max {np.abs(dz).max()*1000:.2f}mm')
        if lombar > 0:
            post = np.clip((-nrm[:, 2] - 0.02) / 0.40, 0, 1)
            campo = (lombar * gauss(orig[:, 1], 1.13, 0.045) * post
                     * (1 - smoothstep(0.10, 0.17, np.abs(orig[:, 0])))
                     * (orig[:, 2] < 0.0))
            p2[:, 2] += campo
        # --- normais: difusao no grafo soldado
        nb = diffuse(nrm, e, mg, 30)
        ln = np.linalg.norm(nb, axis=1, keepdims=True)
        nb = np.where(ln > 0, nb / np.maximum(ln, 1e-9), nrm)
        # --- pesos: difusao incluindo DEF-ass
        mw = mask_peso(orig, nrm) * (deg >= 3)
        W = np.zeros((len(pos), len(BONES)))
        for ci, jj in enumerate(bone_idx):
            for k in range(4):
                m = joints[:, k] == jj
                W[m, ci] += weights[m, k]
        tot = W.sum(1)
        W2 = diffuse(W, e, mw, it_w)
        W2 = np.clip(W2, 0, None)
        s2 = W2.sum(1)
        escala = np.where(s2 > 1e-9, tot / np.maximum(s2, 1e-9), 0)
        W2 = W2 * escala[:, None]
        # remonta influencias: fora do conjunto intactas + conjunto novo, top4
        outros = {}
        for k in range(4):
            for v in range(len(pos)):
                jj, ww = joints[v, k], weights[v, k]
                if ww > 0 and jj not in bone_idx:
                    outros.setdefault(v, []).append((jj, ww))
        j2 = np.zeros_like(joints); w2 = np.zeros_like(weights)
        tocados = mw > 0.01
        for v in range(len(pos)):
            if not tocados[v]:
                j2[v] = joints[v]; w2[v] = weights[v]; continue
            cand = outros.get(v, []) + [(bone_idx[ci], W2[v, ci])
                                         for ci in range(len(BONES)) if W2[v, ci] > 1e-4]
            cand.sort(key=lambda t: -t[1])
            cand = cand[:4]
            tt = sum(c[1] for c in cand) or 1.0
            for k, (jj, ww) in enumerate(cand):
                j2[v, k] = jj; w2[v, k] = ww / tt
        d = np.linalg.norm(p2 - orig, axis=1)
        dw = np.abs(W2 - W).sum(1)
        print(f'{nome} prim{pi}: geom mask>0.5={int((mg>0.5).sum())} '
              f'desloc max={d.max()*1000:.1f}mm p95mask='
              f'{(np.percentile(d[mg>0.5],95) if (mg>0.5).any() else 0)*1000:.1f}mm '
              f'peso dL1 max={dw.max():.2f} tocados={int(tocados.sum())}')
        if nome == 'body.011':
            guardados[pi] = (orig, p2, nb, j2, w2)
        for attr, arr, dt in (('POSITION', p2, '<f4'), ('NORMAL', nb, '<f4'),
                              ('JOINTS_0', j2, None), ('WEIGHTS_0', w2, '<f4')):
            off, nbts = glb.acc_range(prim['attributes'][attr])
            if dt is None:  # joints: dtype original
                raw = arr.astype(glb.acc(prim['attributes'][attr]).dtype).tobytes()
            else:
                raw = arr.astype(dt).tobytes()
            assert len(raw) == nbts, (nome, pi, attr, len(raw), nbts)
            data[off:off + nbts] = raw

    # patch prim3/umbigo prim4 intocados: dose so na superficie prim0/prim1
    open(out, 'wb').write(bytes(data))
    print('escrito', out, len(data))


if __name__ == '__main__':
    main()
