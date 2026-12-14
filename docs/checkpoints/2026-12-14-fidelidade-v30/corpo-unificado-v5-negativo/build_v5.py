#!/usr/bin/env python3
"""Corpo unificado v5 pos-corte: nadega dois domos/sulco + cap bico definido + cabelo depois8 + titjob I (sobre v4) (scratch, Hibana 0.0.10, NAO 0.1).
Variantes provisorias p/ Lucas julgar (sem decidir por ele):
 v15_amod   = barriga dose x1.5 + bico A moderado (0.5 A1 + 0.5 A3 + cor A2 meio)
 v20_amod   = barriga dose x2.0 + bico A moderado
 v20_acheio = barriga dose x2.0 + bico A cheio (1.0 A1 + 1.0 A3 + cor A2 cheia) [recomendada provisoria]
Todas: titjob E (protoE_wrap + grip depoisE9 no render + peca E), cabelo depois5,
rosto corr_head, pelve decal v3.1 por pose com ancora de frame (vag/anus/lateral
medidos na pele posada scratch; bind = inv(skin DEF-spine da pose) x posado,
rigido a DEF-spine so na propria pose). Corrige o decal2 da v1, que usava
verts do palco como bind (ass lia rabisco na coxa).
Sem commit/push/integracao; proj-hibana intocada."""
import json, hashlib, sys
from pathlib import Path
import numpy as np
from scipy.spatial import cKDTree
sys.path.insert(0, '/home/hatch/workspace/scratch/pelve-decal3-2026-12-13/tools_proto')
from glblib import Cage, acc_data, append_accessor, save_glb
from decal import closest_on_triangles
from decal2 import CTRL

HERE = Path(__file__).resolve().parent
SRC = {
 'cage': '/home/hatch/workspace/scratch/titjob-protoD-2026-12-14-0024/cage_orig.glb',
 'titD': '/home/hatch/workspace/scratch/titjob-protoD-2026-12-14-0024/proj/cage.glb',
 'titE': '/home/hatch/workspace/scratch/titjob-protoE-2026-12-14/proj/cage.glb',
 'cabelo5': '/home/hatch/workspace/scratch/cabelo-psd-poses-v2-2026-12-13/proj/depois5.glb',
 'rosto': '/home/hatch/workspace/scratch/rosto-varianteE-2026-12-13/proj/varianteE12.glb',
 'titF': '/home/hatch/workspace/scratch/titjob-protoF-2026-12-14/proj/cage.glb',
 'cabelo6': '/home/hatch/workspace/scratch/cabelo-psd-depois6-2026-12-13/proj/depois6.glb',
 'titG': '/home/hatch/workspace/scratch/titjob-protoG-2026-12-14/proj/cage.glb',
 'cabelo7': '/home/hatch/workspace/scratch/cabelo-psd-depois7-2026-12-13/proj/depois7.glb',
 'maosfix': '/home/hatch/workspace/scratch/maos-pesos-fix-2026-12-13/proj/cage_fix.glb',
 'antes35': '/home/hatch/workspace/rose-1.4.10/phase-2-2/scratch/barriga-tronco-v2-2026-12-13/proj/antes.glb',
 'A1': '/home/hatch/workspace/rose-1.4.10/phase-2-2/scratch/reconstrucao-malha/peito-bico-prototipo-a-variantes-2026-12-13/hibana_bico_A1_maior.glb',
 'A3': '/home/hatch/workspace/rose-1.4.10/phase-2-2/scratch/reconstrucao-malha/peito-bico-prototipo-a-variantes-2026-12-13/hibana_bico_A3_centrado.glb',
 'cabelo8': '/home/hatch/workspace/scratch/cabelo-psd-depois8-2026-12-14/proj/depois8.glb',
 'titI': '/home/hatch/workspace/scratch/titjob-protoI-2026-12-14/proj/cage.glb',
 'rostoF': '/home/hatch/workspace/scratch/rosto-varianteF-2026-12-13/proj/varianteF1234.glb',
}
VARIANTS = {
 'v15_amod':   {'dose': 1.5, 'bico_k': 0.5, 'cor_k': 0.5},
 'v20_amod':   {'dose': 2.0, 'bico_k': 0.5, 'cor_k': 0.5},
 'v20_acheio': {'dose': 2.0, 'bico_k': 1.0, 'cor_k': 1.0},
 'v20_acheio_f': {'dose': 2.0, 'bico_k': 1.0, 'cor_k': 1.0, 'rosto': 'F'},
}
C = {k: Cage(v) for k, v in SRC.items()}

def prim_of(c, name, pi=0):
    for ni, n, p, pr, m in c.meshes():
        if n == name and p == pi:
            return ni, pr, m
    raise KeyError((name, pi))

# --- pelve: ancora de frame por pose (medido na cage posada dict931) ---
cage0 = C['cage']
_, body_pr, _ = prim_of(cage0, 'body.011')
bpos, bidx, bjoints, bweights = cage0.prim_arrays(body_pr)
btree = cKDTree(bpos)
def donor_pose(Pbind, sm, k=16):
    dd, ii = btree.query(Pbind, k=k)
    gw = np.exp(-(dd / 0.01) ** 2); gw /= gw.sum()
    out = np.zeros(3)
    for a in range(k):
        i = ii[a]
        out += gw[a] * np.einsum('k,kij,j->i', bweights[i], sm[bjoints[i]], np.append(Pbind, 1))[:3]
    return out
def frame(vag, anus, lat):
    v = anus - vag; v = v / np.linalg.norm(v)
    u = lat - np.dot(lat, v) * v; u = u / np.linalg.norm(u)
    n = np.cross(u, v)
    return vag, np.stack([u, v, n], axis=1)
PELVE = {}
spine_joint = cage0.joint_names.index('DEF-spine')
for pose in ('base', 'ass', 'ride'):
    pd = json.load(open(HERE / f'proj/dicts931/{pose}.json'))
    sm = cage0.skin_mats(pd); glob = cage0.global_mats(pd)
    vag_s = donor_pose(np.array([0, 0.966, -0.030]), sm)
    anus_s = donor_pose(np.array([0, 0.994, -0.052]), sm)
    vdir = (anus_s - vag_s) / np.linalg.norm(anus_s - vag_s)
    lat_cands = []
    for a, b in [('DEF-pelvis.L', 'DEF-pelvis.R'), ('DEF-thigh.L', 'DEF-thigh.R'),
                 ('DEF-shoulder.L', 'DEF-shoulder.R'), ('DEF-ass.L', 'DEF-ass.R')]:
        if a in cage0.name2node and b in cage0.name2node:
            lat_cands.append(glob[cage0.name2node[a]][:3, 3] - glob[cage0.name2node[b]][:3, 3])
    lat_s = max(lat_cands, key=lambda L: np.linalg.norm(L - np.dot(L, vdir) * vdir))
    # sinal lateral: x do palco + = esquerda dela; garantir u com componente
    # no mesmo sentido do vetor pelvis/thigh L-R escolhido (ja e L-R)
    o_s, F_s = frame(vag_s, anus_s, lat_s)
    ctrl, vi, ai = CTRL[pose]
    vag_t = np.array([0, ctrl[vi][0] / 1000, ctrl[vi][1] / 1000])
    anus_t = np.array([0, ctrl[ai][0] / 1000, ctrl[ai][1] / 1000])
    o_t, F_t = frame(vag_t, anus_t, np.array([1., 0, 0]))
    d = json.load(open(f'/home/hatch/workspace/scratch/pelve-decal3-2026-12-13/data/decal3_{pose}.json'))
    prims_posed = []
    for p in d['prims']:
        verts = np.array(p['verts'], dtype=np.float64)
        local = (F_t.T @ (verts - o_t).T).T
        posed = o_s + (F_s @ (local * 1.35).T).T   # v5: escala 1.35 sobre ancora vag (leitura; provisorio, decisao Lucas vs 1.22 v4)
        prims_posed.append({'material': p['material'], 'color': p['color'],
                            'verts_posed': posed, 'indices': np.array(p['indices'], dtype=np.int64)})
    # gap vs pele cage posada (triangulos; buraco da cleft infla - declarado)
    M = sm[bjoints]; ph = np.concatenate([bpos, np.ones((len(bpos), 1))], 1)
    posed_skin = np.einsum('nk,nkij,nj->ni', bweights, M, ph)[:,:3]
    allv = np.vstack([p['verts_posed'] for p in prims_posed])
    _, _, dist = closest_on_triangles(allv, posed_skin, bidx.reshape(-1, 3))
    # v1 (decal2 raw como bind) centroide posado vs ancora vag, p/ quantificar rabisco
    d2 = json.load(open(f'/home/hatch/workspace/scratch/pelve-decal2-2026-12-13/data/decal_{pose}.json'))
    v2verts = np.vstack([np.array(p['verts']) for p in d2['prims']])
    v1_posed = (sm[spine_joint][:3, :3] @ v2verts.T).T + sm[spine_joint][:3, 3]
    PELVE[pose] = {'prims': prims_posed, 'sm_spine': sm[spine_joint],
                   'metrics': {'vag_anchor': vag_s.tolist(), 'anus_anchor': anus_s.tolist(),
                     'centroid_posed': allv.mean(0).tolist(),
                     'centroid_dist_vag_mm': round(float(np.linalg.norm(allv.mean(0) - vag_s) * 1000), 2),
                     'gap_cage_skin_med_p95_max_mm': [round(float(x * 1000), 2) for x in
                        (np.median(dist), np.percentile(dist, 95), dist.max())],
                     'gap_v31_palco_med_p95_max_mm': [round(d['aggregate'][k], 2) for k in
                        ('gap_med_mm', 'gap_p95_mm', 'gap_max_mm')],
                     'max_local_v31_mm': round(d['aggregate']['max_local_edge_mm'], 2),
                     'v1_decal2_centroid_dist_vag_mm': round(float(np.linalg.norm(v1_posed.mean(0) - vag_s) * 1000), 2)}}
    print(pose, PELVE[pose]['metrics'])

def smoothstep(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
def band(y, lo0, lo1, hi1, hi0):
    return smoothstep(lo0, lo1, y) * (1 - smoothstep(hi1, hi0, y))
def field(P):
    x, y, z = P[:, 0], P[:, 1], P[:, 2]; ax = np.abs(x); d = np.zeros_like(P)
    arm = 1 - smoothstep(0.15, 0.26, ax)
    sx = (0.11 * band(y, 1.08, 1.16, 1.24, 1.34) + 0.03 * band(y, 0.96, 1.04, 1.10, 1.18)
          + 0.025 * band(y, 1.22, 1.28, 1.36, 1.44))
    d[:, 0] += x * sx * arm
    front = smoothstep(0.0, 0.05, z); center = 1 - smoothstep(0.07, 0.14, ax)
    belly = 0.007 * np.exp(-((y - 1.08) / 0.075) ** 2) + 0.0035 * np.exp(-((y - 1.18) / 0.05) ** 2)
    d[:, 2] += belly * front * (0.35 + 0.65 * center) * band(y, 0.94, 1.00, 1.22, 1.28)
    cleav = 0.30 + 0.70 * smoothstep(0.02, 0.055, ax)
    for s in (1, -1):
        g1 = np.exp(-(((x - s * 0.090) / 0.058) ** 2 + ((y - 1.332) / 0.072) ** 2))
        g2 = np.exp(-(((x - s * 0.085) / 0.062) ** 2 + ((y - 1.272) / 0.045) ** 2))
        d[:, 2] += (0.007 * g1 + 0.005 * g2) * cleav * smoothstep(0.03, 0.09, z)
        d[:, 0] += s * 0.003 * g1 * cleav
    return d

def volume_field(P):
    """v3 domo/nadegas/perfil em espaco posed base (morph protoV3_volume, dial pB).
    Domo: dois gaussianos separados + vale do decote + dobra inferior (anti-prateleira).
    Nadegas: dois gaussianos + sulco central. Perfil: barriga/lombar."""
    x, y, z = P[:, 0], P[:, 1], P[:, 2]; ax = np.abs(x); d = np.zeros_like(P)
    front = smoothstep(0.02, 0.10, z); back = smoothstep(0.02, 0.09, -z)
    cleav = 0.15 + 0.85 * smoothstep(0.015, 0.05, ax)
    for sgn in (1, -1):
        g = np.exp(-(((x - sgn * 0.088) / 0.055) ** 2 + ((y - 1.315) / 0.075) ** 2))
        glow = np.exp(-(((x - sgn * 0.088) / 0.06) ** 2 + ((y - 1.255) / 0.05) ** 2))
        gup = np.exp(-(((x - sgn * 0.080) / 0.06) ** 2 + ((y - 1.40) / 0.05) ** 2))
        d[:, 2] += (0.028 * g + 0.008 * gup) * cleav * front
        d[:, 0] += sgn * 0.010 * g * front
        d[:, 1] -= 0.008 * glow * front
        gb = np.exp(-(((x - sgn * 0.092) / 0.042) ** 2 + ((y - 0.985) / 0.080) ** 2))
        gblow = np.exp(-(((x - sgn * 0.100) / 0.055) ** 2 + ((y - 0.925) / 0.05) ** 2))
        d[:, 2] -= 0.040 * gb * back
        d[:, 0] += sgn * 0.016 * gb * back
        d[:, 1] -= 0.010 * gblow * back
    # vale do decote (separa domos) + dobra sob o peito
    d[:, 2] -= 0.010 * np.exp(-(x / 0.018) ** 2) * band(y, 1.24, 1.30, 1.38, 1.44) * front
    d[:, 2] -= 0.006 * band(y, 1.19, 1.215, 1.24, 1.27) * (1 - smoothstep(0.10, 0.16, ax)) * front
    # sulco entre nadegas + dobra inferior
    d[:, 2] += 0.028 * np.exp(-(x / 0.014) ** 2) * band(y, 0.88, 0.95, 1.03, 1.10) * back
    d[:, 2] += 0.012 * band(y, 0.84, 0.87, 0.90, 0.93) * (1 - smoothstep(0.12, 0.18, ax)) * back
    # perfil: barriga a frente, lombar atras
    center = 1 - smoothstep(0.07, 0.14, ax)
    d[:, 2] += 0.010 * np.exp(-((y - 1.08) / 0.07) ** 2) * center * front
    d[:, 2] -= 0.006 * np.exp(-((y - 1.14) / 0.06) ** 2) * center * back
    return d

receita_all = {'base': 'cage 5d7bb3dd',
  'coletados_dentro': ['titjobG protoG_breast_a/b/c+protoG_thigh+grip depoisG11+peca G',
    'titjobI protoH_cap/protoH_thigh2/protoH_breast_b2/protoI_squeeze/protoI_thigh3 (body.011 0,0mm) + grip depoisI1 + hands_pov no render variante I',
    'cabelo depois8 corr_fio8_ride/boner+corr_massa8_amazon/ride/boner+depois7 (0,0mm)',
    'rosto E12 (rec) / F1234 (variante decisao: head+hair posicoes indices iguais, materiais F3/F4)',
    'maos fix pesos body.011 cage_fix'],
  'fora_declarado': ['squeeze v7 b3e2b4a4 / v8: shader+IK mecanismo, nao GLB 0mm; conflita grip G/I',
    'fluido v10 7bd7c3d5 / v11: renderer+bake mecanismo, nao GLB do corpo',
    'helper H5 182567cd / H6: body.011 pos diff 49,3mm e body.010/dress subdivididos (63200/13400 verts) vs cage - sem correspondencia 0mm, fora; cap-pose H6 virou referencia do bico definido autorado v5',
    'areola v2 23338642 / v3: cap indices iguais mas posicoes sao a variante (23,8mm vs antes) e helper embutido; fora como transplante, referencia de perfil',
    'pelve v5 hibrido skinned 8-pesos e nadega costura v5 canal PSD: mecanismos fora; v5 usa decal x1,35 + campo sulco',
    'COLOR_0 areola G: fora (difuso, duplicaria cap)'], 'fontes_sha256':
    {k: hashlib.sha256(Path(v).read_bytes()).hexdigest() for k, v in SRC.items()},
  'pelve_v31_frame': {p: PELVE[p]['metrics'] for p in PELVE}, 'variantes': {}}

for vname, cfg in VARIANTS.items():
    base = Cage(SRC['cage']); js, binbuf = base.js, base.bin
    receita = {'cfg': cfg, 'correspondencia': {}, 'transplantes': [], 'campo': {}}
    def check_same(csrc, name, pi=0):
        _, prb, _ = prim_of(base, name, pi); _, prs, _ = prim_of(csrc, name, pi)
        pb, ib, _, _ = base.prim_arrays(prb); ps, isx, _, _ = csrc.prim_arrays(prs)
        r = {'pos_maxdiff_mm': round(float(np.abs(pb - ps).max() * 1000), 4),
             'indices_iguais': bool(np.array_equal(ib, isx)), 'nverts': int(len(pb))}
        receita['correspondencia'][f'{name}#{pi}'] = r
        assert r['indices_iguais'] and r['pos_maxdiff_mm'] < 0.01, (name, pi, r)
    def append_morphs(csrc, name, pi_list, new_names):
        for pi in pi_list:
            check_same(csrc, name, pi)
            _, prb, mb = prim_of(base, name, pi); _, prs, ms = prim_of(csrc, name, pi)
            names_s = ms.get('extras', {}).get('targetNames') or []
            names_b = mb.setdefault('extras', {}).setdefault('targetNames', [])
            for nm in new_names:
                ti = names_s.index(nm)
                delta = acc_data(csrc.js, csrc.bin, prs['targets'][ti]['POSITION']).astype(np.float32)
                prb.setdefault('targets', []).append({'POSITION': append_accessor(js, binbuf, delta, 'VEC3')})
                if pi == pi_list[0]:
                    names_b.append(nm)
            if 'weights' in mb:
                mb['weights'] = [0.0] * len(names_b)
        receita['transplantes'].append({'mesh': name, 'morphs': new_names})
    append_morphs(C['titD'], 'body.011', [0], ['protoD_squeeze', 'protoD_groin'])
    append_morphs(C['titE'], 'body.011', [0], ['protoE_wrap'])
    append_morphs(C['titF'], 'body.011', [0], ['protoF_breast'])
    append_morphs(C['titG'], 'body.011', [0], ['protoG_breast_a', 'protoG_breast_b', 'protoG_breast_c', 'protoG_thigh'])
    append_morphs(C['titI'], 'body.011', [0], ['protoH_cap', 'protoH_thigh2', 'protoH_breast_b2', 'protoI_squeeze', 'protoI_thigh3'])
    append_morphs(C['cabelo8'], 'hair.front.004', [0, 1], ['corr_franja_amazon', 'corr_fio_ride', 'corr_fio8_ride', 'corr_fio8_boner'])
    append_morphs(C['cabelo8'], 'hair.front.005', [0, 1], ['corr_franja_amazon', 'corr_fio8_ride', 'corr_fio8_boner'])
    append_morphs(C['cabelo8'], 'hair.back.001', [0, 1],
                  ['corr_cabelo_tras_amazon', 'corr_cabelo_tras_ride', 'corr_cabelo_tras_boner',
                   'corr_pescoco_amazon', 'corr_pescoco7_amazon', 'corr_pescoco7_ride',
                   'corr_massa8_amazon', 'corr_massa8_ride', 'corr_massa8_boner'])
    # pesos transplantados 0mm (posicoes identicas conferidas em check_same):
    # maos fix (body.011) + pesos soldados cabelo depois5/6 (hair.back, omitidos na v2)
    def transplant_weights(csrc, name, pi_list, fonte):
        for pi in pi_list:
            check_same(csrc, name, pi)
            _, prb, _ = prim_of(base, name, pi); _, prs, _ = prim_of(csrc, name, pi)
            for attr in ('JOINTS_0', 'WEIGHTS_0'):
                arr = acc_data(csrc.js, csrc.bin, prs['attributes'][attr])
                prb['attributes'][attr] = append_accessor(js, binbuf, arr,
                    'VEC4')
            receita['transplantes'].append({'mesh': f'{name}#{pi}', 'pesos': fonte})
    transplant_weights(C['maosfix'], 'body.011', [0], 'maos-pesos-fix cage_fix 8f710a6a')
    transplant_weights(C['cabelo8'], 'hair.back.001', [0, 1], 'cabelo depois8 (pesos depois5/6)')
    # rosto E12 (rec) ou F1234 (variante decisao): prims pos/normal/COLOR_0 + materiais vc/lips
    rosto_src = C['rostoF'] if cfg.get('rosto') == 'F' else C['rosto']
    rosto_prims = list(range(12)) if cfg.get('rosto') == 'F' else (0, 5, 6, 7, 8)
    for pi in rosto_prims:
        _, prb, _ = prim_of(base, 'head.002', pi); _, prs, _ = prim_of(rosto_src, 'head.002', pi)
        pb, ib, _, _ = base.prim_arrays(prb); ps, isx, _, _ = rosto_src.prim_arrays(prs)
        assert np.array_equal(ib, isx) and len(pb) == len(ps)
        for attr in ('POSITION', 'NORMAL', 'COLOR_0'):
            if attr in prs['attributes']:
                arr = acc_data(rosto_src.js, rosto_src.bin, prs['attributes'][attr])
                prb['attributes'][attr] = append_accessor(js, binbuf, arr.astype(np.float32),
                    'VEC3' if attr == 'NORMAL' else ('VEC4' if arr.shape[1] == 4 else 'VEC3'))
        receita['transplantes'].append({'mesh': f'head.002#{pi}', 'rosto': cfg.get('rosto', 'E12'),
            'pos_maxdiff_vs_cage_mm': round(float(np.abs(pb - ps).max() * 1000), 3)})
    for mat in js['materials']:
        if mat.get('name') == 'skin.face.003':
            mat['name'] = 'skin.face.003.vc'
            mat['pbrMetallicRoughness'] = {'baseColorFactor': [0.7040610909461975, 0.4672467112541199, 0.30644574761390686, 1], 'metallicFactor': 0.0, 'roughnessFactor': 0.72}
            mat['doubleSided'] = True
        if mat.get('name') == 'skin.lips':
            mat['pbrMetallicRoughness'] = {'baseColorFactor': [0.6382832153523972, 0.147318999244498, 0.147318999244498, 1.0], 'metallicFactor': 0.0, 'roughnessFactor': 0.45}
            mat['doubleSided'] = True
    if cfg.get('rosto') == 'F':
        # F1/F2 warp cabelo + F3/F4 materiais (indices iguais; posicoes sao a variante)
        for hname, hpis in [('hair.front.004', [0, 1]), ('hair.front.005', [0, 1]), ('hair.back.001', [0, 1])]:
            for pi in hpis:
                _, prb, _ = prim_of(base, hname, pi); _, prs, _ = prim_of(C['rostoF'], hname, pi)
                pb, ib, _, _ = base.prim_arrays(prb); ps, isx, _, _ = C['rostoF'].prim_arrays(prs)
                assert np.array_equal(ib, isx) and len(pb) == len(ps)
                for attr in ('POSITION', 'NORMAL'):
                    arr = acc_data(C['rostoF'].js, C['rostoF'].bin, prs['attributes'][attr])
                    prb['attributes'][attr] = append_accessor(js, binbuf, arr.astype(np.float32), 'VEC3')
                receita['transplantes'].append({'mesh': f'{hname}#{pi}', 'rostoF_warp_mm': round(float(np.abs(pb - ps).max() * 1000), 3)})
        f_mats = {m.get('name'): m for m in C['rostoF'].js['materials']}
        for mat in js['materials']:
            nm = mat.get('name')
            key = 'skin.face.003.vc' if nm == 'skin.face.003.vc' else nm
            if key in ('skin.001', 'hair.sam.007', 'hair.sam.009', 'skin.face.003.vc', 'skin.face.004') and key in f_mats:
                mat['pbrMetallicRoughness']['baseColorFactor'] = f_mats[key]['pbrMetallicRoughness']['baseColorFactor']
    append_morphs(rosto_src, 'head.002', list(range(12)), ['corr_head_amazon', 'corr_head_ass'])
    # cap bico
    a35 = C['antes35']
    joint_remap = {i: base.joint_names.index(n) for i, n in enumerate(a35.joint_names)
                   if n in base.joint_names}
    cap_prims = []
    for pi in range(2):
        _, prs, _ = prim_of(a35, 'areola_bico_autorado', pi)
        pos0 = acc_data(a35.js, a35.bin, prs['attributes']['POSITION']).astype(np.float64)
        pos = pos0.copy()
        for k in ('A1', 'A3'):
            _, prk, _ = prim_of(C[k], 'areola_bico_autorado', pi)
            pk = acc_data(C[k].js, C[k].bin, prk['attributes']['POSITION']).astype(np.float64)
            pos = pos + cfg['bico_k'] * (pk - pos0)
        # v5 bico definido: protuberancia radial + sulco anular + COLOR_0 radial
        # (perfil H6/areola-v3 como referencia; autorado no cap A, nao transplante)
        tip = pos[np.argmax(pos[:, 2])].copy()
        r = np.linalg.norm(pos[:, :2] - tip[:2], axis=1)
        bump = 0.007 * np.exp(-(r / 0.0055) ** 2) - 0.002 * np.exp(-((r - 0.010) / 0.003) ** 2)
        pos = pos.copy(); pos[:, 2] += bump
        idx_cap = acc_data(a35.js, a35.bin, prs['indices']).reshape(-1, 3).astype(np.int64)
        tri = pos[idx_cap]
        fn = np.cross(tri[:, 1] - tri[:, 0], tri[:, 2] - tri[:, 0])
        nor_cap = np.zeros_like(pos)
        for kk in range(3):
            np.add.at(nor_cap, idx_cap[:, kk], fn)
        nor_cap /= np.maximum(np.linalg.norm(nor_cap, axis=1, keepdims=True), 1e-12)
        vc = np.ones((len(pos), 4), dtype=np.float32)
        centro = np.exp(-(r / 0.006) ** 2); anel = np.exp(-((r - 0.011) / 0.004) ** 2)
        vc[:, 0] = 1.0 - 0.18 * centro - 0.05 * anel
        vc[:, 1] = 1.0 - 0.42 * centro - 0.12 * anel
        vc[:, 2] = 1.0 - 0.35 * centro - 0.08 * anel
        attrs = {'POSITION': append_accessor(js, binbuf, pos.astype(np.float32), 'VEC3'),
                 'NORMAL': append_accessor(js, binbuf, nor_cap.astype(np.float32), 'VEC3'),
                 'COLOR_0': append_accessor(js, binbuf, vc, 'VEC4')}
        for attr, atype in (('TEXCOORD_0', 'VEC2'), ('WEIGHTS_0', 'VEC4')):
            arr = acc_data(a35.js, a35.bin, prs['attributes'][attr])
            attrs[attr] = append_accessor(js, binbuf, arr.astype(np.float32), atype)
        joints = acc_data(a35.js, a35.bin, prs['attributes']['JOINTS_0']).astype(np.int64)
        joints_r = np.vectorize(lambda j: joint_remap.get(int(j), 0))(joints).astype(np.uint16)
        attrs['JOINTS_0'] = append_accessor(js, binbuf, joints_r, 'VEC4')
        idx = acc_data(a35.js, a35.bin, prs['indices']).reshape(-1).astype(np.uint32)
        targets = [{'POSITION': append_accessor(js, binbuf,
                    acc_data(a35.js, a35.bin, t['POSITION']).astype(np.float32), 'VEC3')}
                   for t in prs['targets']]
        cap_prims.append({'attributes': attrs,
                          'indices': append_accessor(js, binbuf, idx.reshape(-1, 1), 'SCALAR'),
                          'material': 7, 'targets': targets})
        receita['transplantes'].append({'mesh': f'areola_bico_autorado#{pi}', 'nverts': int(len(pos)),
                                        'bbox_mm': [round(float(x * 1000), 1) for x in (pos.max(0) - pos.min(0))]})
    js['meshes'].append({'name': 'areola_bico_autorado', 'primitives': cap_prims,
        'extras': {'targetNames': ['corr_breast_titjob_l', 'corr_breast_titjob_r',
                   'corr_torso_titjob', 'corr_hip_flex_ass', 'corr_hip_flex_ride']},
        'weights': [0.0] * 5})
    cap_node = len(js['nodes'])
    js['nodes'].append({'name': 'areola_bico_autorado', 'mesh': len(js['meshes']) - 1, 'skin': 0})
    js['nodes'][936].setdefault('children', []).append(cap_node)
    mat = js['materials'][7]
    assert mat.get('name') == 'skin.nipple.005', mat
    orig = mat['pbrMetallicRoughness']['baseColorFactor']
    full = [0.90, 0.32, 0.42, 1.0]
    col = [o + cfg['cor_k'] * (n - o) for o, n in zip(orig, full)]
    mat['pbrMetallicRoughness']['baseColorFactor'] = col
    receita['bico_cor'] = {'antes': orig, 'cheio': full, 'usado': col}
    # pelve v3.1 frame-mapped, bind = inv(skin_spine_pose) x posado
    for pose in ('base', 'ass', 'ride'):
        inv = np.linalg.inv(PELVE[pose]['sm_spine'])
        prims = []
        for p in PELVE[pose]['prims']:
            posed = p['verts_posed']; idx = p['indices']
            verts = (inv[:3, :3] @ posed.T).T + inv[:3, 3]
            tri = posed[idx]
            n = np.cross(tri[:, 1] - tri[:, 0], tri[:, 2] - tri[:, 0])
            nor = np.zeros_like(posed)
            for kk in range(3):
                np.add.at(nor, idx[:, kk], n)
            nor /= np.maximum(np.linalg.norm(nor, axis=1, keepdims=True), 1e-12)
            nor_bind = (inv[:3, :3] @ nor.T).T
            nor_bind /= np.maximum(np.linalg.norm(nor_bind, axis=1, keepdims=True), 1e-12)
            js['materials'].append({'name': f"pelve_decal31_{p['material']}",
                'pbrMetallicRoughness': {'baseColorFactor': p['color'], 'roughnessFactor': 0.6,
                                         'metallicFactor': 0.0}, 'doubleSided': True})
            prims.append({'attributes': {
                'POSITION': append_accessor(js, binbuf, verts.astype(np.float32), 'VEC3'),
                'NORMAL': append_accessor(js, binbuf, nor_bind.astype(np.float32), 'VEC3'),
                'JOINTS_0': append_accessor(js, binbuf, np.tile([spine_joint, 0, 0, 0], (len(verts), 1)).astype(np.uint16), 'VEC4'),
                'WEIGHTS_0': append_accessor(js, binbuf, np.tile([1.0, 0, 0, 0], (len(verts), 1)).astype(np.float32), 'VEC4')},
                'indices': append_accessor(js, binbuf, idx.reshape(-1, 1).astype(np.uint32), 'SCALAR'),
                'material': len(js['materials']) - 1})
        js['meshes'].append({'name': f'pelve_decal_{pose}', 'primitives': prims})
        node_i = len(js['nodes'])
        js['nodes'].append({'name': f'pelve_decal_{pose}', 'mesh': len(js['meshes']) - 1, 'skin': 0})
        js['nodes'][936]['children'].append(node_i)
        receita['transplantes'].append({'mesh': f'pelve_decal_{pose}', 'fonte': 'decal3 v3.1 frame vag/anus'})
    # campo barriga dose
    pose_base = json.load(open(HERE / 'proj/dicts931/base.json'))
    skin_mats = base.skin_mats(pose_base)
    def apply_field(name, prim):
        if 'JOINTS_0' not in prim['attributes']:
            return None
        pos, idx, joints, weights = base.prim_arrays(prim)
        M = skin_mats[joints]
        ph = np.concatenate([pos, np.ones((len(pos), 1))], axis=1)
        posed = np.einsum('nk,nkij,nj->ni', weights, M, ph)[:, :3]
        A = np.einsum('nk,nkij->nij', weights, M[:, :, :3, :3])
        d = field(posed) * cfg['dose']
        idx3 = idx.reshape(-1, 3)
        edges = np.vstack([idx3[:, [0, 1]], idx3[:, [1, 2]], idx3[:, [2, 0]]])
        for _ in range(3):
            acc = np.zeros_like(d); cnt = np.zeros(len(d))
            np.add.at(acc, edges[:, 0], d[edges[:, 1]]); np.add.at(acc, edges[:, 1], d[edges[:, 0]])
            np.add.at(cnt, edges[:, 0], 1); np.add.at(cnt, edges[:, 1], 1)
            d = 0.5 * d + 0.5 * (acc / np.maximum(cnt, 1)[:, None])
        Ainv = np.linalg.inv(A)
        d_bind = np.einsum('nij,nj->ni', Ainv, d)
        prim['attributes']['POSITION'] = append_accessor(js, binbuf, (pos + d_bind).astype(np.float32), 'VEC3')
        new_posed = posed + d
        tri = new_posed[idx3]
        fn = np.cross(tri[:, 1] - tri[:, 0], tri[:, 2] - tri[:, 0])
        nor = np.zeros_like(pos)
        for kk in range(3):
            np.add.at(nor, idx3[:, kk], fn)
        nor /= np.maximum(np.linalg.norm(nor, axis=1, keepdims=True), 1e-12)
        n_bind = np.einsum('nij,nj->ni', Ainv, nor)
        n_bind /= np.maximum(np.linalg.norm(n_bind, axis=1, keepdims=True), 1e-12)
        old_n = acc_data(js, binbuf, prim['attributes']['NORMAL']).astype(np.float64)
        moved = np.linalg.norm(d, axis=1) > 0.0002
        ring = moved.copy()
        if moved.any():
            ring[idx3[np.any(moved[idx3], axis=1)].ravel()] = True
        old_n[ring] = n_bind[ring]
        prim['attributes']['NORMAL'] = append_accessor(js, binbuf, old_n.astype(np.float32), 'VEC3')
        def flips(P):
            t = P[idx3]; return np.cross(t[:, 1] - t[:, 0], t[:, 2] - t[:, 0])
        fl = int((np.einsum('ij,ij->i', flips(posed), flips(new_posed)) < 0).sum())
        return {'nverts': int(len(pos)), 'movidos': int(moved.sum()),
                'max_disp_mm': round(float(np.linalg.norm(d, axis=1).max() * 1000), 2),
                'flips_posed_base': fl, 'tris': int(len(idx3))}
    receita['volume'] = {}
    for ni, n in enumerate(js['nodes']):
        if 'mesh' not in n:
            continue
        name = n.get('name', '')
        if name == 'body.011' or name == 'areola_bico_autorado' or \
           name.startswith('body.010') or name.startswith('dress.001'):
            mesh = js['meshes'][n['mesh']]
            added = False
            for pi, prim in enumerate(mesh['primitives']):
                r = apply_field(name, prim)
                if r:
                    receita['campo'][f'{name}#{pi}'] = r
                # morph protoV3_volume (delta posed base -> bind, normais idem)
                if 'JOINTS_0' not in prim['attributes']:
                    continue
                pos, idx, joints, weights = base.prim_arrays(prim)
                M = skin_mats[joints]
                ph = np.concatenate([pos, np.ones((len(pos), 1))], axis=1)
                posed = np.einsum('nk,nkij,nj->ni', weights, M, ph)[:, :3]
                A = np.einsum('nk,nkij->nij', weights, M[:, :, :3, :3])
                d = volume_field(posed)
                idx3 = idx.reshape(-1, 3)
                edges = np.vstack([idx3[:, [0, 1]], idx3[:, [1, 2]], idx3[:, [2, 0]]])
                for _ in range(3):
                    acc = np.zeros_like(d); cnt = np.zeros(len(d))
                    np.add.at(acc, edges[:, 0], d[edges[:, 1]]); np.add.at(acc, edges[:, 1], d[edges[:, 0]])
                    np.add.at(cnt, edges[:, 0], 1); np.add.at(cnt, edges[:, 1], 1)
                    d = 0.5 * d + 0.5 * (acc / np.maximum(cnt, 1)[:, None])
                Ainv = np.linalg.inv(A)
                d_bind = np.einsum('nij,nj->ni', Ainv, d)
                def vnorm(P):
                    t = P[idx3]; fn = np.cross(t[:, 1] - t[:, 0], t[:, 2] - t[:, 0])
                    nor = np.zeros_like(P)
                    for kk in range(3):
                        np.add.at(nor, idx3[:, kk], fn)
                    return nor / np.maximum(np.linalg.norm(nor, axis=1, keepdims=True), 1e-12)
                dn_posed = vnorm(posed + d) - vnorm(posed)
                dn_bind = np.einsum('nij,nj->ni', Ainv, dn_posed)
                prim.setdefault('targets', []).append({
                    'POSITION': append_accessor(js, binbuf, d_bind.astype(np.float32), 'VEC3'),
                    'NORMAL': append_accessor(js, binbuf, dn_bind.astype(np.float32), 'VEC3')})
                added = True
                if name == 'body.011':
                    def flips(P):
                        t = P[idx3]; return np.cross(t[:, 1] - t[:, 0], t[:, 2] - t[:, 0])
                    fl = int((np.einsum('ij,ij->i', flips(posed), flips(posed + d)) < 0).sum())
                    e0 = np.linalg.norm(posed[edges[:, 0]] - posed[edges[:, 1]], axis=1)
                    e1 = np.linalg.norm((posed + d)[edges[:, 0]] - (posed + d)[edges[:, 1]], axis=1)
                    stretch = e1 / np.maximum(e0, 1e-9)
                    breast = (np.abs(posed[:, 0]) > 0.02) & (np.abs(posed[:, 0]) < 0.16) & (posed[:, 1] > 1.2) & (posed[:, 1] < 1.45)
                    butt = (np.abs(posed[:, 0]) > 0.02) & (posed[:, 1] > 0.82) & (posed[:, 1] < 1.08)
                    receita['volume']['body.011'] = {
                        'max_disp_mm': round(float(np.linalg.norm(d, axis=1).max() * 1000), 2),
                        'flips_posed_base': fl,
                        'max_local_stretch': round(float(stretch.max()), 3),
                        'p99_stretch': round(float(np.percentile(stretch, 99)), 3),
                        'breast_front_z_mm': [round(float(posed[breast, 2].max() * 1000), 1),
                                              round(float((posed + d)[breast, 2].max() * 1000), 1)],
                        'butt_groove_z_mm': [round(float(posed[(np.abs(posed[:,0])<0.02)&(posed[:,1]>0.92)&(posed[:,1]<1.05),2].min()*1000),1), round(float((posed+d)[(np.abs(posed[:,0])<0.02)&(posed[:,1]>0.92)&(posed[:,1]<1.05),2].min()*1000),1)], 'butt_back_z_mm': [round(float(posed[butt, 2].min() * 1000), 1),
                                           round(float((posed + d)[butt, 2].min() * 1000), 1)]}
            if added:
                names = mesh.setdefault('extras', {}).setdefault('targetNames', [])
                names.append('protoV3_volume')
                mesh['weights'] = [0.0] * len(names)
                receita['volume'][name] = receita['volume'].get(name, 'morph protoV3_volume')
    # v4 bico torso: cap enterrado 13-24mm atras da massa na titjob (medido v3);
    # morph empurra cap +30mm z posed titjob (delta posed->bind por vertice)
    pose_tj = json.load(open(HERE / 'proj/dicts/depoisG11.json'))
    sm_tj = base.skin_mats(pose_tj)
    for ni, n in enumerate(js['nodes']):
        if n.get('name') != 'areola_bico_autorado' or 'mesh' not in n:
            continue
        mesh = js['meshes'][n['mesh']]
        for prim in mesh['primitives']:
            pos, idx, joints, weights = base.prim_arrays(prim)
            M = sm_tj[joints]
            A = np.einsum('nk,nkij->nij', weights, M[:, :, :3, :3])
            sgn = 1.0 if pos[:, 0].mean() >= 0 else -1.0
            d_posed = np.tile(np.array([-sgn * 0.008, -0.004, 0.030]), (len(pos), 1))  # v5: medial+baixo (excentricidade H6), nao lateral
            d_bind = np.einsum('nij,nj->ni', np.linalg.inv(A), d_posed)
            prim.setdefault('targets', []).append(
                {'POSITION': append_accessor(js, binbuf, d_bind.astype(np.float32), 'VEC3')})
        mesh['extras']['targetNames'].append('protoV4_bico_titjob')
        mesh['weights'] = [0.0] * len(mesh['extras']['targetNames'])
        receita['bico_titjob'] = 'protoV4_bico_titjob +30mm z, -8mm medial, -4mm baixo posed titjob (v5)'
    out = HERE / f'proj/v5_{vname}.glb'
    save_glb(str(out), js, binbuf)
    receita['glb'] = {'path': str(out), 'bytes': out.stat().st_size,
                      'sha256': hashlib.sha256(out.read_bytes()).hexdigest(),
                      'flips_total': sum(v['flips_posed_base'] for v in receita['campo'].values()),
                      'campo_prims': len(receita['campo']),
                      'body_max_disp_mm': receita['campo'].get('body.011#0', {}).get('max_disp_mm')}
    receita_all['variantes'][vname] = receita
    print(vname, receita['glb'])
(HERE / 'receita.json').write_text(json.dumps(receita_all, indent=1, ensure_ascii=False))
print('receita sha', hashlib.sha256((HERE / 'receita.json').read_bytes()).hexdigest())
