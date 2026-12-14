#!/usr/bin/env python3
"""H12 arco H11A/D estendido a base/rest + driver 8 poses + crease + cunha
(scratch novo, sem commit/push/integracao, protegidos intocados, forca nao
decidida). Lucas aprovou peito/domo H10/H11; defeito: base sem correcao
(cap blob baixo/lateral, prateleira fundida, perfil conico), perfil
alongado/cunha, crease piorou H11.
Mecanismo (nao e driver-all: helper peso1 na base colapsa bicos 167->20mm,
medido): BAKE no rest - POSITION bind += A_base^-1*disp_base (arco autorado
em coords base posadas) e morph helper -= mesmo delta_bind, logo titjob
w=1 preservado EXATO nas variantes puras (H12C/D) e base/outras poses w=0
herdam o arco transportado pelo LBS. Normal idem (bind novo, morph compensa
p/ normal titjob exata). H12A/B somam extra titjob: fairing Taubin dirigido
ao crease (mascara estreita; larga piora, medido) + tuck direcional novo da
cunha body.010 sob o domo (shrinkwrap/coluna/relax testados e piores).
Hide render somente dress_001*/panties_001*, nunca body_010* (DIAG rotulado).
"""
import hashlib, json, sys
from pathlib import Path
import numpy as np
from scipy.spatial import cKDTree
import helper_common as hc
sys.path.insert(0, str(hc.ROOT / "helper-domo-h11-2026-12-14"))
import gerar_h11 as g11
g10 = g11.g10; g9 = g11.g9; g7 = g11.g7; g5 = g11.g5; g3 = g11.g3

H11DIR = hc.ROOT / "helper-domo-h11-2026-12-14"
SRC = {
 "H11A": (H11DIR / "hibana_H11A_moderado_perfil.glb",
          "dcefe834c91af5ed75a066bcf1ab5dad28ea6eaba6906cc25958fa366059d1b1"),
 "H11D": (H11DIR / "hibana_H11D_underside_arco.glb",
          "c5cf5bac1c029ce978ff0dead63ea63d644649a79f43c25dec5bc2c5ee1c4c3a"),
}
PAR_A = dict(medial=8, lift=4, top=5, shelf_retract=6, shelf_lift=4,
             back_fill=4, back_drop=2, widen=3, pole_retract=2, fair=18,
             cap_scale=0.72, axisym=0.4, cap_fair=14, despike=0.3,
             offset=1.6, seat=0.4)
PAR_D = dict(medial=12, lift=6, top=8, shelf_retract=9, shelf_lift=6,
             back_fill=6, back_drop=3, widen=5, pole_retract=3.5, fair=26,
             cap_scale=0.65, axisym=0.5, cap_fair=18, despike=0.5,
             offset=1.4, seat=0.5)
VARIANTS = {
 "H12A_mod_base_crease_cunha": dict(src="H11A", par=PAR_A, extra=True,
    crease=dict(mask="zona", iters=25, lam=0.45)),
 "H12B_forte_base_crease_cunha": dict(src="H11D", par=PAR_D, extra=True,
    crease=dict(mask="media", iters=50, lam=0.40)),
 "H12C_mod_base_puro": dict(src="H11A", par=PAR_A, extra=False, crease=None),
 "H12D_forte_base_puro": dict(src="H11D", par=PAR_D, extra=False, crease=None),
}
MESHES = {"body": "body.011_nova", "cap": "areola_bico_autorado",
          "dress": "dress.001", "b010": "body.010"}

def base_field(P, par):
    """Arco de perfil em coords BASE (centro domo y1323, bicos x+-83 z188)."""
    sgn = np.sign(P[:, 0]); sgn[sgn == 0] = 1
    ax = np.abs(P[:, 0]) * 1000; y = P[:, 1] * 1000; z = P[:, 2] * 1000
    gx = np.exp(-(((ax - 80) / 58) ** 2)) * g3.quintic((ax - 10) / 28)
    gy = np.exp(-(((y - 1323) / 78) ** 2))
    disp = np.zeros_like(P)
    pole = g3.quintic((z - 138) / 38) * gx * gy * g3.quintic((ax - 32) / 30)
    disp[:, 0] -= sgn * par['medial'] / 1000 * pole
    disp[:, 1] += par['lift'] / 1000 * np.exp(-(((y - 1305) / 62) ** 2)) * gx * g3.quintic((z - 85) / 55)
    top = np.exp(-(((y - 1372) / 46) ** 2)) * np.exp(-(((z - 138) / 48) ** 2)) * gx
    disp[:, 2] += par['top'] / 1000 * top
    shelf = np.exp(-(((y - 1278) / 40) ** 2)) * g3.quintic((z - 125) / 45) * gx
    disp[:, 2] -= par['shelf_retract'] / 1000 * shelf
    disp[:, 1] += par['shelf_lift'] / 1000 * shelf
    back = np.exp(-(((y - 1286) / 42) ** 2)) * np.exp(-(((z - 108) / 42) ** 2)) * gx
    disp[:, 2] += par['back_fill'] / 1000 * back
    disp[:, 1] -= par['back_drop'] / 1000 * back
    flank = (g3.quintic((ax - 78) / 38) * (1 - g3.quintic((ax - 132) / 30))
             * np.exp(-(((y - 1320) / 58) ** 2)) * g3.quintic((z - 80) / 55))
    disp[:, 0] += sgn * par['widen'] / 1000 * flank
    disp[:, 2] -= par['pole_retract'] / 1000 * g3.quintic((z - 158) / 32) * gx * gy
    mask = (g3.quintic((z - 55) / 60)
            * g3.quintic((0.24 - np.abs(np.abs(P[:, 0]) - 0.080)) / 0.10)
            * g3.quintic((0.24 - np.abs(P[:, 1] - 1.323)) / 0.10))
    return disp, mask

def body_base(P, idx, par):
    disp, mask = base_field(P, par)
    src, dst = g3.adjacency(idx, len(P))
    disp = g3.lap_smooth(disp, src, dst,
                         np.maximum(mask, 0.3 * g3.quintic((P[:, 2] - 0.06) / 0.06)),
                         iters=6, lam=0.4)
    Q = P + disp
    w = g3.quintic((mask - 0.12) / 0.7) * g3.quintic((np.abs(P[:, 0]) * 1000 - 4) / 20)
    Q = g3.lap_smooth(Q, src, dst, w, iters=par['fair'], lam=0.34)
    disp = Q - P
    disp[mask < 0.003] = 0
    disp[np.abs(P[:, 0]) < 0.002, 0] = 0
    return disp, P + disp, mask

def cap_base(P, idx, par, body_Q):
    par_c = dict(par, widen=0, medial=par['medial'] * 0.85)
    d, mask = base_field(P, par_c)
    Q = P + d * 0.92
    tip = Q[0].copy()
    r = np.linalg.norm(Q[:, :2] - tip[:2], axis=1) * 1000
    s = par['cap_scale']
    f = np.interp(r, [0, 6, 12, 20, 30, 45], [1, 1, s, s, s, 0.90])
    fy = np.interp(r, [0, 6, 12, 20, 30, 45],
                   [1, 1, np.sqrt(s), np.sqrt(s), np.sqrt(s), 0.95])
    Q[:, 0] = tip[0] + (Q[:, 0] - tip[0]) * f
    Q[:, 1] = tip[1] + (Q[:, 1] - tip[1]) * fy
    Q[:, 2] = tip[2] + (Q[:, 2] - tip[2]) * np.interp(r, [0, 8, 20, 45], [1, 0.92, 0.88, 0.94])
    src, dst = g3.adjacency(idx, len(P))
    for strength in (1.0, 0.55):
        r = np.linalg.norm(Q[:, :2] - Q[0, :2], axis=1) * 1000
        zfit, _n, _c = g10.fit_surface(Q)
        w = par['axisym'] * strength * g3.quintic((r - 3) / 3.5) * (1 - g3.quintic((r - 15) / 4))
        Q[:, 2] += w * (zfit - Q[:, 2])
        if strength == 1.0:
            wf = g3.quintic((r - 2.5) / 4) * (1 - g3.quintic((r - 15) / 3.5)) * 0.95
            Q = g3.lap_smooth(Q, src, dst, wf, iters=par['cap_fair'], lam=0.32)
    r = np.linalg.norm(Q[:, :2] - Q[0, :2], axis=1) * 1000
    Q[:, 2] -= par['despike'] / 1000 * np.exp(-((r / 5.5) ** 2))
    dist, nn = cKDTree(body_Q).query(Q)
    near = body_Q[nn]; away = Q - near
    ln = np.linalg.norm(away, axis=1, keepdims=True); ln[ln == 0] = 1
    off = (par['offset'] * (0.55 + 0.45 * g3.quintic((15 - r) / 8))) / 1000
    target = near + away / ln * off[:, None]
    wseat = par['seat'] * 0.65 * g3.quintic((r - 11) / 5)
    Q += wseat[:, None] * (target - Q)
    return Q - P, Q, np.ones(len(P))

def crease_disp(B, idx, cfg):
    if cfg["mask"] == "zona":
        w = (g3.quintic((B[:, 1] - 0.64) / 0.05) * g3.quintic((B[:, 2] - 0.15) / 0.06)
             * g3.quintic((0.18 - np.abs(B[:, 0])) / 0.05)
             * g3.quintic((np.abs(B[:, 0]) - 0.015) / 0.03))
    else:
        w = (g3.quintic((B[:, 1] - 0.66) / 0.04) * g3.quintic((B[:, 2] - 0.17) / 0.05)
             * g3.quintic((0.18 - np.abs(B[:, 0])) / 0.04)
             * g3.quintic((np.abs(B[:, 0]) - 0.015) / 0.03))
    src, dst = g3.adjacency(idx, len(B))
    Q = g3.lap_smooth(B, src, dst, w, iters=cfg["iters"], lam=cfg["lam"])
    zone = (Q[:, 2] > 0.24) & (np.abs(Q[:, 1] - 0.670) < 0.06) & (np.abs(Q[:, 0]) < 0.0014)
    sgn = np.sign(B[:, 0]); sgn[sgn == 0] = 1
    Q[zone, 0] = sgn[zone] * 0.0014
    return Q - B, Q

def wedge_tuck(P, bind, idx, dx=4, dy=6, dz=8):
    sgn = np.sign(P[:, 0]); sgn[sgn == 0] = 1
    w = (g3.quintic((P[:, 1] - 0.50) / 0.06) * g3.quintic((0.72 - P[:, 1]) / 0.06)
         * g3.quintic((P[:, 2] - 0.0) / 0.05) * g3.quintic((0.22 - P[:, 2]) / 0.05)
         * g3.quintic((np.abs(P[:, 0]) - 0.035) / 0.035)
         * g3.quintic((0.15 - np.abs(P[:, 0])) / 0.04))
    disp = np.column_stack([-sgn * dx, -np.ones(len(P)) * dy,
                            -np.ones(len(P)) * dz]) / 1000 * w[:, None]
    _, inv = np.unique(np.round(bind, 6), axis=0, return_inverse=True)
    inv = inv.ravel(); nu = inv.max() + 1
    cnt = np.bincount(inv, minlength=nu).astype(float)
    du = np.zeros((nu, 3)); wu = np.bincount(inv, weights=w, minlength=nu) / cnt
    for k in range(3):
        du[:, k] = np.bincount(inv, weights=disp[:, k], minlength=nu) / cnt
    src, dst = g3.adjacency(inv[idx], nu)
    du = g3.lap_smooth(du, src, dst, g3.quintic((wu - 0.05) / 0.6), iters=14, lam=0.35)
    return du[inv]

def desired_base_normal(mk, P, Q, idx, mask, par):
    """Normal desejada posada base (unitaria) + peso feather."""
    src, dst = g3.adjacency(idx, len(P))
    if mk == "cap":
        _z, n_fit, _c = g10.fit_surface(Q)
        n_g = g10.vertex_normals(Q, idx)
        n_g = g3.lap_smooth(n_g, src, dst, np.ones(len(Q)) * 0.9, iters=10, lam=0.35)
        n_g /= np.maximum(np.linalg.norm(n_g, axis=1, keepdims=True), 1e-9)
        r = np.linalg.norm(Q[:, :2] - Q[0, :2], axis=1) * 1000
        w_fit = g3.quintic((r - 2.0) / 3.0) * (1 - g3.quintic((r - 13.0) / 4.0))
        n_des = w_fit[:, None] * n_fit + (1 - w_fit[:, None]) * n_g
        n_des /= np.maximum(np.linalg.norm(n_des, axis=1, keepdims=True), 1e-9)
        w_fix = 0.95 * (1 - 0.75 * g3.quintic((r - 15.0) / 4.0))
        return n_des, w_fix
    n_geo = g10.vertex_normals(Q, idx)
    w_zone = g3.quintic((mask - 0.05) / 0.7) if mk == "body" else mask
    n_des = g3.lap_smooth(n_geo, src, dst, np.maximum(w_zone, 0.25), iters=8, lam=0.35)
    n_des /= np.maximum(np.linalg.norm(n_des, axis=1, keepdims=True), 1e-9)
    w_fix = (0.9 if mk == "body" else 0.7) * w_zone
    return n_des, w_fix

def write_dense(g, buf, acc_i, arr):
    a = g['accessors'][acc_i]; bv = g['bufferViews'][a['bufferView']]
    assert 'sparse' not in a and bv['byteLength'] == len(arr) * 12, (acc_i, bv)
    off = bv.get('byteOffset', 0) + a.get('byteOffset', 0)
    b = arr.astype('<f4').tobytes(); buf[off:off + len(b)] = b
    a['min'] = [float(x) for x in arr.min(0)]; a['max'] = [float(x) for x in arr.max(0)]

def write_sparse_new(g, buf, target, key, arr):
    nz = np.where(np.linalg.norm(arr, axis=1) > 1e-7)[0].astype('<u4')
    while len(buf) % 4: buf.append(0)
    ioff = len(buf); ib = nz.tobytes(); buf.extend(ib)
    g['bufferViews'].append({'buffer': 0, 'byteOffset': ioff, 'byteLength': len(ib)})
    ibv = len(g['bufferViews']) - 1
    while len(buf) % 4: buf.append(0)
    voff = len(buf); vb = arr[nz].astype('<f4').tobytes(); buf.extend(vb)
    g['bufferViews'].append({'buffer': 0, 'byteOffset': voff, 'byteLength': len(vb)})
    vbv = len(g['bufferViews']) - 1
    g['accessors'].append({'componentType': 5126, 'count': len(arr), 'type': 'VEC3',
        'min': [float(x) for x in arr.min(0)], 'max': [float(x) for x in arr.max(0)],
        'sparse': {'count': int(len(nz)),
                   'indices': {'bufferView': ibv, 'componentType': 5125},
                   'values': {'bufferView': vbv}}})
    target[key] = len(g['accessors']) - 1
    return {'sparse_nz': int(len(nz)), 'bytes_sparse': len(ib) + len(vb)}

def build(name, cfg, caches):
    src_path, src_sha = SRC[cfg["src"]]
    assert hashlib.sha256(Path(src_path).read_bytes()).hexdigest() == src_sha
    cache = caches[cfg["src"]]; par = cfg["par"]
    g, buf = hc.load_raw(src_path)
    info = {"src": str(src_path), "src_sha256": src_sha,
            "params": {k: v for k, v in cfg.items() if k != "par"}, "par": par,
            "meshes": {}}
    # disp base corpo primeiro (cap assenta nele)
    B0 = cache['body_base_0']; idx_b = cache['body_idx_0']
    disp_body, body_Q, mask_body = body_base(B0, idx_b, par)
    # extra titjob corpo (crease) + arvore p/ cap/dress seguirem
    extra_body = np.zeros_like(B0); body_tit_Q = cache['body_tit_0']
    if cfg["extra"]:
        extra_body, body_tit_Q = crease_disp(cache['body_tit_0'], idx_b, cfg["crease"])
    tree_tit = cKDTree(cache['body_tit_0'])
    for mk, mn in MESHES.items():
        mesh = hc.mesh_of(g, mn)
        ti = mesh['extras']['targetNames'].index('helper_domo_titjob')
        stats = []
        for pi, pr in enumerate(mesh['primitives']):
            P = cache[f'{mk}_base_{pi}']; idx = cache[f'{mk}_idx_{pi}']
            A_base = cache[f'{mk}_Abase_{pi}']; A_tit = cache[f'{mk}_Atitjob_{pi}']
            if mk == "body":
                disp, Q, mask = disp_body, body_Q, mask_body
            elif mk == "cap":
                disp, Q, mask = cap_base(P, idx, par, body_Q)
            else:
                d, mask = base_field(P, par)
                disp = d * (1.05 if mk == "dress" else 0.85)
                disp[mask < 0.003] = 0
                Q = P + disp
            delta_bind = np.einsum('vij,vj->vi', np.linalg.inv(A_base), disp)
            # extra titjob
            disp_tit = np.zeros_like(P)
            if cfg["extra"]:
                Pt = cache[f'{mk}_tit_{pi}']
                if mk == "body":
                    disp_tit = extra_body
                elif mk == "b010":
                    disp_tit = wedge_tuck(Pt, cache[f'b010_bindpos_{pi}'], idx)
                else:
                    _dist, nn = tree_tit.query(Pt)
                    disp_tit = extra_body[nn] * (0.8 if mk == "cap" else 1.0)
                    disp_tit[np.linalg.norm(Pt - cache['body_tit_0'][nn], axis=1) > 0.05] = 0
            delta_extra = np.einsum('vij,vj->vi', np.linalg.inv(A_tit), disp_tit)
            bind_pos = cache[f'{mk}_bindpos_{pi}']
            help_pos = cache[f'{mk}_helppos_{pi}']
            write_dense(g, buf, pr['attributes']['POSITION'], bind_pos + delta_bind)
            new_help = help_pos - delta_bind + delta_extra
            if 'sparse' in g['accessors'][pr['targets'][ti]['POSITION']]:
                st = write_sparse_new(g, buf, pr['targets'][ti], 'POSITION', new_help)
            else:
                write_dense(g, buf, pr['targets'][ti]['POSITION'], new_help); st = {}
            # normais: bind novo p/ desejada base; morph compensa + extra tit
            bind_nrm = cache[f'{mk}_bindnrm_{pi}']
            help_nrm = cache[f'{mk}_helpnrm_{pi}']
            n_des, w_fix = desired_base_normal(mk, P, Q, idx, mask, par)
            n_eff0 = np.einsum('vij,vj->vi', A_base, bind_nrm)
            mag = np.linalg.norm(n_eff0, axis=1, keepdims=True); mag[mag == 0] = 1
            n_cur = n_eff0 / mag
            n_want = w_fix[:, None] * n_des + (1 - w_fix[:, None]) * n_cur
            n_want /= np.maximum(np.linalg.norm(n_want, axis=1, keepdims=True), 1e-9)
            bind_nrm_new = np.einsum('vij,vj->vi', np.linalg.inv(A_base), n_want * mag)
            dn_extra = np.zeros_like(P)
            if cfg["extra"] and np.abs(disp_tit).max() > 0:
                Pt = cache[f'{mk}_tit_{pi}']
                n0 = g10.vertex_normals(Pt, idx); n1 = g10.vertex_normals(Pt + disp_tit, idx)
                dn_extra = (0.9 if mk == "body" else 0.55) * np.einsum('vji,vj->vi', A_tit, n1 - n0)
                m_ = np.linalg.norm(dn_extra, axis=1)
                dn_extra[m_ > 0.5] *= (0.5 / m_[m_ > 0.5])[:, None]
                dn_extra[np.linalg.norm(disp_tit, axis=1) < 1e-5] = 0
            new_help_nrm = (bind_nrm + help_nrm) - bind_nrm_new + dn_extra
            write_dense(g, buf, pr['attributes']['NORMAL'], bind_nrm_new)
            if 'sparse' in g['accessors'][pr['targets'][ti]['NORMAL']]:
                st_n = write_sparse_new(g, buf, pr['targets'][ti], 'NORMAL', new_help_nrm)
            else:
                write_dense(g, buf, pr['targets'][ti]['NORMAL'], new_help_nrm); st_n = {}
            dmm = np.linalg.norm(disp, axis=1) * 1000
            emm = np.linalg.norm(disp_tit, axis=1) * 1000
            stats.append({'prim': pi, 'verts': len(P),
                          'disp_base_max_mm': round(float(dmm.max()), 1),
                          'disp_base_gt1mm': int((dmm > 1).sum()),
                          'disp_tit_extra_max_mm': round(float(emm.max()), 1),
                          'sparse_pos': st, 'sparse_nrm': st_n})
        info["meshes"][mn] = stats
        print(name, mn, stats[0], flush=True)
    g, buf, cstats = g7.compact_sparse(g, buf)
    info["compactacao_sparse"] = cstats
    out = hc.HERE / f"hibana_{name}.glb"
    hc.save_glb(g, buf, out)
    info.update({"file": out.name, "bytes": out.stat().st_size,
                 "sha256": hashlib.sha256(out.read_bytes()).hexdigest()})
    print(name, info["sha256"][:12], info["bytes"], cstats, flush=True)
    return info

if __name__ == "__main__":
    wanted = sys.argv[1:] or list(VARIANTS)
    caches = {lab: np.load(hc.HERE / f"cache_{lab}.npz")
              for lab in {VARIANTS[n]["src"] for n in wanted}}
    report_path = hc.HERE / "h12_report.json"
    report = json.loads(report_path.read_text()) if report_path.exists() else {"variants": {}}
    for n in wanted:
        report["variants"][n] = build(n, VARIANTS[n], caches)
    report_path.write_text(json.dumps(report, indent=1, ensure_ascii=False))
    print("done", wanted)
