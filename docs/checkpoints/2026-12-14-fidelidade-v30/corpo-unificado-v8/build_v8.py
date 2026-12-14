#!/usr/bin/env python3
"""Corpo unificado v8: UM GLB sobre v7 (cb4e9840...). Ataque: sulco base cleft
(parede sombreada, centro nao esvaziado, extensao inferior), decal pelve leitura
(SO material, geometria NAO reaplicada/refit), peito titjob (vale central no
helper_domo_titjob: v7 centro maxz posado 0.229 > domos 0.223 = fundido),
farpas inclinadas (despike hair.back + alphaCutoff cards13). Sem GLB paralelo,
sem decidir D2/H/J/dose. Scratch, sem commit/integracao."""
import json, hashlib
from pathlib import Path
import numpy as np
from glblib import Cage, acc_data, append_accessor, save_glb

HERE = Path(__file__).resolve().parent; HOME = Path.home()
SRC = HOME/'workspace/scratch/corpo-unificado-v7-2026-12-14/proj/v7_unificado.glb'
base = Cage(str(SRC)); js, binbuf = base.js, base.bin
receita = {'fonte_v7': {'path': str(SRC), 'bytes': SRC.stat().st_size,
    'sha256': hashlib.sha256(SRC.read_bytes()).hexdigest()}, 'notas': []}

def prims(name): return [(pi, pr, m) for ni, n, pi, pr, m in base.meshes() if n == name]
def smooth(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
def laplacian_smooth(delta, indices, iters=10, lam=0.5, blend=0.7):
    tri = indices.reshape(-1, 3)
    edges = np.unique(np.sort(np.vstack([tri[:, [0,1]], tri[:, [1,2]], tri[:, [2,0]]]), axis=1), axis=0)
    n = len(delta); out = delta.copy()
    deg = np.zeros(n); np.add.at(deg, edges[:,0], 1); np.add.at(deg, edges[:,1], 1); deg[deg==0] = 1
    for _ in range(iters):
        acc = np.zeros_like(out)
        np.add.at(acc, edges[:,0], out[edges[:,1]]); np.add.at(acc, edges[:,1], out[edges[:,0]])
        out = out + lam * (acc / deg[:,None] - out)
    return blend * out + (1 - blend) * delta

# ---------- 1) sulco v8 cleft (substitui delta protoV6_sulco, mesmo nome/peso) ----------
# Diagnostico v7 posado base y1.02: centro z-0.034 vs domo -0.170 (profundo), mas
# empurrao lateral esvaziou o centro (0 verts |x|<0.02) e o shade COLOR sigma
# 0.024 nao alcanca as paredes x+-0.04..0.06 -> le linha, nao cleft; wy comecava
# em y0.79 e o cleft inferior sumia. v8: menos empurrao lateral, centro mais
# largo, shade sigma 0.045 nas paredes, extensao inferior ate y0.72.
def groove8(pos):
    x, y, z = pos[:,0], pos[:,1], pos[:,2]
    wy = smooth(0.72, 0.84, y) * (1 - smooth(1.10, 1.20, y))
    wz = smooth(0.030, 0.070, -z)
    w = wy * wz
    center = np.exp(-(x/0.020)**2)
    wall = np.exp(-(x/0.038)**2)
    dome = np.exp(-((np.abs(x)-0.098)/0.052)**2)
    d = np.zeros_like(pos)
    d[:,2] = (0.026*center - 0.016*dome) * w
    d[:,0] = np.sign(x) * (0.010*wall + 0.010*dome) * w
    d[:,1] = -0.006*dome*w
    return d, center*w, dome*w, w

# ---------- 2) vale central titjob no helper (campo analitico sobre o delta) ----------
def valley_field(pos):
    x, y, z = pos[:,0], pos[:,1], pos[:,2]
    wy = smooth(1.20, 1.28, y) * (1 - smooth(1.34, 1.42, y))
    wz = smooth(-0.02, 0.05, z)
    w = wy * wz
    valley = np.exp(-(x/0.032)**2)
    dome = np.exp(-((np.abs(x)-0.088)/0.046)**2)
    d = np.zeros_like(pos)
    d[:,2] = (-0.022*valley + 0.014*dome) * w
    d[:,0] = np.sign(x) * 0.010 * dome * w
    d[:,1] = -0.005 * dome * w
    return d

sulco_max = valley_max = 0.0
for ni, name, pi, pr, mesh in base.meshes():
    names = mesh.get('extras', {}).get('targetNames', []) or []
    if 'protoV6_sulco' not in names and 'helper_domo_titjob' not in names:
        continue
    pos = acc_data(js, binbuf, pr['attributes']['POSITION']).astype(np.float64)
    if 'protoV6_sulco' in names and (name == 'body.011' or name.startswith('body.010') or name.startswith('dress.001')):
        gd, gcenter, gdome, gw = groove8(pos)
        if name != 'body.011':
            idx = acc_data(js, binbuf, pr['indices']).reshape(-1).astype(np.int64)
            gd = laplacian_smooth(gd, idx)
        t = pr['targets'][names.index('protoV6_sulco')]
        t['POSITION'] = append_accessor(js, binbuf, gd.astype(np.float32), 'VEC3')
        if name == 'body.011':
            sulco_max = float(np.linalg.norm(gd, axis=1).max()*1000)
            nor = acc_data(js, binbuf, pr['attributes']['NORMAL']).astype(np.float64)
            gn = nor.copy()
            gn[:,0] += np.sign(pos[:,0]) * 1.5 * np.exp(-(pos[:,0]/0.040)**2) * gw
            gn[:,2] += 0.55 * gcenter
            gn /= np.linalg.norm(gn, axis=1, keepdims=True)
            t['NORMAL'] = append_accessor(js, binbuf, (gn-nor).astype(np.float32), 'VEC3')
            col = np.ones((len(pos), 4), np.float32)
            shade = 1 - 0.58*np.exp(-(pos[:,0]/0.045)**2)*gw \
                      - 0.10*gdome*smooth(0.84,0.90,pos[:,1])*(1-smooth(0.92,0.99,pos[:,1]))
            col[:, :3] = np.clip(shade, 0.05, 1)[:,None]
            pr['attributes']['COLOR_0'] = append_accessor(js, binbuf, col, 'VEC4')
    if 'helper_domo_titjob' in names:
        ht = pr['targets'][names.index('helper_domo_titjob')]
        hd = acc_data(js, binbuf, ht['POSITION']).astype(np.float64)
        vf = valley_field(pos)
        if name == 'areola_bico_autorado':
            vf = vf.copy()
            vf[:,0] += np.sign(pos[:,0]) * 0.020
            vf[:,1] += 0.015
            vf[:,2] += 0.008
        if np.linalg.norm(vf, axis=1).max() > 0.0005:
            ht['POSITION'] = append_accessor(js, binbuf, (hd+vf).astype(np.float32), 'VEC3')
            valley_max = max(valley_max, float(np.linalg.norm(vf, axis=1).max()*1000))
receita['sulco8_max_mm'] = round(sulco_max, 2)
receita['helper_vale_max_mm'] = round(valley_max, 2)
receita['notas'].append('sulco8: centro 26mm sigma20, domo -16mm, lateral 10+10mm, wy 0.72-1.20, shade sigma45 -0.58 nas paredes')
receita['notas'].append('helper vale: -22mm z sigma32 centro wy1.22-1.48 (carve -50mm virou buraco triangular no esterno, revertido), domo +14mm z/+10mm x/-5mm y; vale material x0.68 por campo; areola +20mm x fora/+15mm y no helper; so peso titjob=1')

# ---------- 3) decal pelve: SO leitura/material (geometria intocada) ----------
DECAL_NEW = {'pelve_decal31_Material.004': [0.80, 0.52, 0.50, 1.0],
             'pelve_decal31_Material.005': [0.88, 0.60, 0.57, 1.0],
             'pelve_decal31_slit': [0.38, 0.20, 0.22, 1.0]}
decal_log = []
for m in js['materials']:
    if m.get('name') in DECAL_NEW:
        pbr = m['pbrMetallicRoughness']
        decal_log.append([m['name'], pbr.get('baseColorFactor'), DECAL_NEW[m['name']]])
        pbr['baseColorFactor'] = DECAL_NEW[m['name']]
        pbr['roughnessFactor'] = 0.85
receita['decal_materiais_antes_depois'] = decal_log
receita['notas'].append('decal: dessaturado p/ rosa-pele + roughness 0.85; geometria/posicao NAO reaplicadas (distancia a pele base med 29-37mm medida, resíduo declarado)')

# ---------- 4) farpas: despike hair.back rest + alphaCutoff cards13 ----------
despike_log = []
for pi, pr, mesh in prims('hair.back.001'):
    pos = acc_data(js, binbuf, pr['attributes']['POSITION']).astype(np.float64)
    idx = acc_data(js, binbuf, pr['indices']).reshape(-1,3).astype(np.int64)
    edges = np.unique(np.sort(np.vstack([idx[:,[0,1]],idx[:,[1,2]],idx[:,[2,0]]]),axis=1),axis=0)
    orig = pos.copy(); moved_total = np.zeros(len(pos))
    for _ in range(2):
        L = np.linalg.norm(pos[edges[:,0]]-pos[edges[:,1]], axis=1)
        long_e = edges[L > 0.045]
        if len(long_e) == 0: break
        deg = np.zeros(len(pos)); acc = np.zeros_like(pos)
        np.add.at(deg, edges[:,0], 1); np.add.at(deg, edges[:,1], 1)
        np.add.at(acc, edges[:,0], pos[edges[:,1]]); np.add.at(acc, edges[:,1], pos[edges[:,0]])
        centroid = acc / np.maximum(deg,1)[:,None]
        spike = np.zeros(len(pos), bool)
        spike[np.unique(long_e.reshape(-1))] = True
        step = np.zeros_like(pos)
        step[spike] = 0.35 * (centroid[spike] - pos[spike])
        mag = np.linalg.norm(step, axis=1)
        step *= np.minimum(1.0, 0.006/np.maximum(mag,1e-9))[:,None]  # cap 6mm/iter
        pos = pos + step
    moved = np.linalg.norm(pos-orig, axis=1)
    if moved.max() > 0.0005:
        pr['attributes']['POSITION'] = append_accessor(js, binbuf, pos.astype(np.float32), 'VEC3')
    despike_log.append([pi, int((moved>0.001).sum()), round(float(moved.max()*1000),2)])
receita['hair_back_despike_prim_verts_maxmm'] = despike_log
cut = 0
for m in js['materials']:
    if m.get('name','').startswith('hair.mecha13') and m.get('alphaMode') == 'MASK':
        m['alphaCutoff'] = 0.55; cut += 1
receita['notas'].append(f'farpas: despike hair.back arestas>45mm 2iter cap6mm/iter; alphaCutoff mecha13 0.4->0.55 em {cut} materiais')

# ---------- 5) cleft leitura: split material canal (COLOR_0 nao rende no Godot) ----------
# Pixel centro rearwide v7=v8 identico: shade COLOR_0 ignorado pelo importador e
# geometria funda nao le de frente com ambient dominante. Faces do canal ganham
# material pele escurecido (nucleo x0.50, banda x0.74), targets preservados.
import copy as _copy
for ni, name, pi, pr, mesh in list(base.meshes()):
    if name != 'body.011' or pi != 0:
        continue
    pos = acc_data(js, binbuf, pr['attributes']['POSITION']).astype(np.float64)
    idx = acc_data(js, binbuf, pr['indices']).reshape(-1, 3).astype(np.int64)
    cen = pos[idx].mean(axis=1)
    gd_all, _, _, _ = groove8(pos)
    gdz = gd_all[idx][:, :, 2].mean(axis=1)  # avanco do canal identifica a face
    region = (cen[:,1] > 0.98) & (cen[:,1] < 1.20) & (cen[:,2] < -0.03)
    core = region & (np.abs(cen[:,0]) < 0.040)
    band = region & ~core & (np.abs(cen[:,0]) < 0.065)
    vf_all = valley_field(pos)
    vfz = vf_all[idx][:, :, 2].mean(axis=1)
    vale = (vfz < -0.010) & (cen[:,2] > 0.02)
    groups = [('pele', ~(core | band | vale), None), ('banda', band, 0.82), ('nucleo', core, 0.62), ('vale', vale, 0.68)]
    skin_mat = js['materials'][pr['material']]
    new_prims = []
    split_log = []
    for gname, fmask, factor in groups:
        faces = idx[fmask]
        verts, inv = np.unique(faces.reshape(-1), return_inverse=True)
        new_idx = inv.reshape(-1, 3).astype(np.uint32)
        np_ = {'attributes': {}}
        for attr, ai in pr['attributes'].items():
            arr = acc_data(js, binbuf, ai)
            atype = js['accessors'][ai]['type']
            sub = np.ascontiguousarray(arr[verts])
            if sub.dtype == np.float64: sub = sub.astype(np.float32)
            np_['attributes'][attr] = append_accessor(js, binbuf, sub, atype,
                normalized=bool(js['accessors'][ai].get('normalized')))
        np_['indices'] = append_accessor(js, binbuf, new_idx.reshape(-1), 'SCALAR')
        if factor is None:
            np_['material'] = pr['material']
        else:
            m = _copy.deepcopy(skin_mat)
            m['name'] = f'skin.sulco8.{gname}'
            bc = m['pbrMetallicRoughness']['baseColorFactor']
            m['pbrMetallicRoughness']['baseColorFactor'] = [bc[0]*factor, bc[1]*factor, bc[2]*factor, 1.0]
            js['materials'].append(m)
            np_['material'] = len(js['materials']) - 1
        if 'targets' in pr:
            np_['targets'] = []
            for t in pr['targets']:
                nt = {}
                for attr, ai in t.items():
                    arr = acc_data(js, binbuf, ai).astype(np.float32)
                    nt[attr] = append_accessor(js, binbuf, np.ascontiguousarray(arr[verts]), 'VEC3')
                np_['targets'].append(nt)
        new_prims.append(np_)
        split_log.append([gname, int(fmask.sum()), int(len(verts))])
    mesh['primitives'] = new_prims + mesh['primitives'][1:]
    receita['sulco8_split_material_faces_verts'] = split_log
    receita['notas'].append('cleft: split body.011 parede interna |x|<40mm nucleo pele x0.62, |x|<65mm banda x0.82, rest y0.98-1.20 z<-30mm (verts do canal rest y med 1.118; cap y1.08 excluía) (COLOR_0 ignorado no Godot, pixel centro v7=v8)')

out = HERE/'proj'/'v8_unificado.glb'
save_glb(str(out), js, binbuf)
b = out.read_bytes()
receita['glb'] = {'path': str(out), 'bytes': len(b), 'sha256': hashlib.sha256(b).hexdigest()}
(HERE/'receita.json').write_text(json.dumps(receita, indent=1, ensure_ascii=False))
print(json.dumps(receita, indent=1, ensure_ascii=False))
