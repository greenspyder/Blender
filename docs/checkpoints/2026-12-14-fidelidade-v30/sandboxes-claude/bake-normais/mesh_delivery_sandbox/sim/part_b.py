"""Parte B — normais e sombreamento redondo."""
import math, json, os, time
import numpy as np, cv2
from scipy import ndimage
from core import *
from normals import technique, proxies, TECHNIQUES, sphere_normals, region_weight, GROOVE_BAND_RAD

RES = 384


def render_normals(m, cn, view="frente", res=RES, pos=None):
    P = m.pos if pos is None else pos
    extra = np.stack([m.mass_w, m.theta, m.pos[:, 0]], -1)[m.tris]   # (T,3,3)
    attr = np.concatenate([cn, extra], -1)
    d, o, tid = render_corners(P, m.tris, attr, VIEWS[view], res)
    cov = tid >= 0
    n = normalize(o[..., :3])
    return dict(depth=d, n=n, mw=o[..., 3], theta=o[..., 4], x=o[..., 5], cov=cov)


def lum(r, L):
    return np.where(r["cov"], lambert(r["n"], L), 0.0)


def mass_mask(r, erode=2):
    m = r["cov"] & (r["mw"] > 0.5)
    return ndimage.binary_erosion(m, iterations=erode) if erode else m


def roundness(r, ref):
    mk = mass_mask(r) & mass_mask(ref)
    cs = []
    for L in LIGHTS8:
        a, b = lum(r, L)[mk], lum(ref, L)[mk]
        if a.std() < 1e-9 or b.std() < 1e-9:
            cs.append(0.0)
        else:
            cs.append(float(np.corrcoef(a, b)[0, 1]))
    return float(np.mean(cs)), cs


def plateau(r):
    mk = mass_mask(r, 3)
    Lk = lum(r, KEY_LIGHT)
    gy, gx = np.gradient(Lk)
    g = np.hypot(gx, gy)
    sel = mk & (Lk > 0)
    return float(((g < 0.002) & sel).sum() / max(sel.sum(), 1))


def anova2(table):
    """table: dict[(g,t)] -> valor. Retorna frações de soma de quadrados."""
    gs = sorted({k[0] for k in table}); ts = sorted({k[1] for k in table})
    Y = np.array([[table[(g, t)] for t in ts] for g in gs])
    mu = Y.mean()
    ss_t = ((Y - mu) ** 2).sum()
    ss_g = len(ts) * ((Y.mean(1) - mu) ** 2).sum()
    ss_n = len(gs) * ((Y.mean(0) - mu) ** 2).sum()
    ss_i = ss_t - ss_g - ss_n
    if ss_t == 0:
        return {"geometria": 0, "normal": 0, "interacao": 0}
    return {"geometria": ss_g / ss_t, "normal": ss_n / ss_t, "interacao": ss_i / ss_t}


def b1(out_dir, sph):
    res = {}
    renders = {}
    geos = {g: Torso(shape=g, groove=0.01) for g in ("round", "shelf")}
    ref = render_normals(geos["round"], technique(geos["round"], "transfer_sphere", sph))
    for g, m in geos.items():
        for t in TECHNIQUES:
            cn = technique(m, t, sph)
            r = render_normals(m, cn)
            side = render_normals(m, cn, "lado")
            R, per_light = roundness(r, ref)
            renders[(g, t)] = (r, side)
            res[f"{g}/{t}"] = {"roundness_R": R, "plateau_fraction": plateau(r)}
    # silhueta: mesma geometria, normais diferentes -> deve ser idêntica
    sil = {}
    for g in geos:
        base = renders[(g, "smooth")][1]["cov"]
        sil[g] = {t: iou(base, renders[(g, t)][1]["cov"]) for t in TECHNIQUES}
    sil_geo = iou(renders[("round", "smooth")][1]["cov"], renders[("shelf", "smooth")][1]["cov"])
    sh = anova2({(g, t): res[f"{g}/{t}"]["roundness_R"] for g in geos for t in TECHNIQUES})
    shp = anova2({(g, t): res[f"{g}/{t}"]["plateau_fraction"] for g in geos for t in TECHNIQUES})
    # figura
    rows = []
    for g in geos:
        row = []
        for t in TECHNIQUES:
            r = renders[(g, t)][0]
            img = to8(srgb_encode(0.25 + 0.75 * lum(r, KEY_LIGHT))) * r["cov"]
            img = cv2.putText(cv2.cvtColor(img, cv2.COLOR_GRAY2BGR), f"{g}/{t}", (6, 18),
                              cv2.FONT_HERSHEY_SIMPLEX, 0.45, (0, 0, 255), 1)
            row.append(img)
        rows.append(np.hstack(row))
    cv2.imwrite(os.path.join(out_dir, "B1_geometria_x_normal.png"), np.vstack(rows))
    return {"tabela": res, "silhueta_iou_mesma_geometria": sil,
            "silhueta_iou_round_vs_shelf": sil_geo,
            "decomposicao_R_soma_quadrados": sh, "decomposicao_plato_soma_quadrados": shp}


def b2(sph):
    m = Torso(shape="round", groove=0.01)
    vn_rest = vertex_normals_angle_weighted(m.pos, m.tris)
    w = region_weight(m)
    tn_rest = sphere_normals(m.pos, m.mass_id, sph)
    n_rest = normalize(vn_rest * (1 - w[:, None]) + tn_rest * w[:, None])
    sel = w > 0.05
    out = {}
    for pname, pose in POSES.items():
        mats = bone_matrices(m.skeleton, pose)
        P, n_lbs = lbs(m.pos, n_rest, m.joints, m.weights, mats)
        vn_posed = vertex_normals_angle_weighted(P, m.tris)
        Rc, tc = mats[2]   # proxies presos ao osso "peito"
        sph_p = [(Rc @ c + tc, r) for c, r in sph]
        tn_p = sphere_normals(P, m.mass_id, sph_p)
        ideal = normalize(vn_posed * (1 - w[:, None]) + tn_p * w[:, None])
        _, vn_lbs = lbs(m.pos, vn_rest, m.joints, m.weights, mats)
        runtime = normalize(vn_lbs * (1 - w[:, None]) + tn_p * w[:, None])
        def st(a):
            e = angle_deg(a[sel], ideal[sel])
            return {"p95_deg": float(np.percentile(e, 95)), "max_deg": float(e.max())}
        out[pname] = {"transfer_at_rest_then_LBS": st(n_lbs),
                      "runtime_proxy_do_osso": st(runtime),
                      "recalculo_suave_posado (perde a edicao)": st(vn_posed)}
    return out


def b3(out_dir, sph):
    out = {}
    res = RES
    s = VIEWS["frente"]["half"] * 2 / res
    xw = (np.arange(res) + 0.5 - res / 2) * s + VIEWS["frente"]["center"][0]
    yw = VIEWS["frente"]["center"][1] - (np.arange(res) + 0.5 - res / 2) * s
    rows = (np.abs(yw - 0.64) < 0.6 * 0.13)
    central = np.abs(xw) < 0.01
    lateral = (np.abs(xw) > 0.04) & (np.abs(xw) < 0.08)
    central_g = np.abs(xw) < 0.015
    configs = [("smooth", 0), ("transfer_sphere", 0), ("transfer_capsule", 0),
               ("region_sphere", 0.03), ("region_sphere", 0.06), ("region_sphere", 0.10)]
    depth0 = None
    figs = []
    for G in (0.0, 0.005, 0.01, 0.02):
        m = Torso(shape="round", groove=G)
        row = []
        for t, band in configs:
            cn = technique(m, t, sph, groove_band=band)
            r = render_normals(m, cn)
            Lk = lum(r, KEY_LIGHT)
            cov = r["cov"]
            blk = Lk[rows][:, lateral][cov[rows][:, lateral]].mean()
            cen = Lk[rows][:, central][cov[rows][:, central]].mean()
            Cg = float((blk - cen) / blk)
            gx = np.abs(np.diff(Lk, axis=1))
            gmax = float(gx[rows][:, central_g[:-1]].max())
            d = np.where(cov, r["depth"], np.nan)
            lap = np.abs(ndimage.laplace(np.nan_to_num(d, nan=0.0)))
            crease = float(np.nanmax(np.where(cov[rows][:, central], lap[rows][:, central], np.nan)))
            key = f"{t}" + (f"(faixa={band})" if t == "region_sphere" else "")
            out[f"G={G}/{key}"] = {"contraste_sulco_Cg": Cg, "grad_lum_max_linha_central": gmax,
                                    "vinco_profundidade": crease}
            img = (to8(srgb_encode(0.25 + 0.75 * Lk)) * cov)[60:320, 40:344]
            img = cv2.putText(cv2.cvtColor(np.ascontiguousarray(img), cv2.COLOR_GRAY2BGR), f"G={G} {key}"[:34],
                              (4, 14), cv2.FONT_HERSHEY_SIMPLEX, 0.36, (0, 0, 255), 1)
            row.append(img)
        figs.append(np.hstack(row))
    cv2.imwrite(os.path.join(out_dir, "B3_sulco.png"), np.vstack(figs))
    return out


def toon_bands(Lk, thr):
    return np.digitize(Lk, thr)


def b4(out_dir, sph):
    out = {}
    thr2 = [0.3]; thr3 = [0.15, 0.6]
    ref = None
    figs = []
    for g in ("round", "shelf"):
        m = Torso(shape=g, groove=0.01)
        row = []
        for t in TECHNIQUES:
            cn = technique(m, t, sph)
            r = render_normals(m, cn)
            Lk = lum(r, KEY_LIGHT)
            mk = mass_mask(r, 1)
            res_t = {}
            for nm, thr in (("2_bandas", thr2), ("3_bandas", thr3)):
                b = toon_bands(Lk, thr)
                isl = []; isl4 = []
                for side in (r["x"] < 0, r["x"] >= 0):
                    reg = mk & side
                    for k in range(len(thr) + 1):
                        lab, n = ndimage.label((b == k) & reg, structure=np.ones((3, 3)))
                        n4 = 0
                        if n:
                            sizes = ndimage.sum(np.ones_like(lab), lab, range(1, n + 1))
                            n4 = int((sizes >= 4).sum())
                        isl.append(int(n)); isl4.append(n4)
                bd = ((b[:, 1:] != b[:, :-1]) & mk[:, 1:] & mk[:, :-1]).sum() + \
                     ((b[1:] != b[:-1]) & mk[1:] & mk[:-1]).sum()
                res_t[nm] = {"max_ilhas_por_banda_por_massa": int(max(isl)),
                             "diag_max_ilhas_ignorando_<4px (nao_e_criterio)": int(max(isl4)),
                             "perimetro_px": int(bd)}
            # rachaduras de contorno (casco invertido): vértices soldados com normais de canto distintas
            T = m.tris.ravel(); C = cn.reshape(-1, 3)
            ref_n = np.zeros((len(m.pos), 3)); ref_n[T] = C
            ang = angle_deg(C, ref_n[T])
            cracks = int(len(np.unique(T[ang > 0.01])))
            res_t["rachaduras_contorno_vertices"] = cracks
            res_t["bytes_extra_por_vertice"] = 0 if cracks == 0 else 4
            out[f"{g}/{t}"] = res_t
            b = toon_bands(Lk, thr3)
            col = np.array([[60, 60, 90], [140, 150, 200], [230, 235, 250]], np.uint8)[b]
            col = col * r["cov"][..., None]
            col = cv2.putText(np.ascontiguousarray(col), f"{g}/{t}", (6, 18), cv2.FONT_HERSHEY_SIMPLEX,
                              0.45, (0, 0, 255), 1)
            row.append(col)
        figs.append(np.hstack(row))
    cv2.imwrite(os.path.join(out_dir, "B4_toon.png"), np.vstack(figs))
    # serrilhado relativo à referência (geometria redonda + transferência de esfera)
    for nm in ("2_bandas", "3_bandas"):
        for k in out:   # referência = mesma geometria com normais de esfera-proxy
            refp = out[k.split("/")[0] + "/transfer_sphere"][nm]["perimetro_px"]
            out[k][nm]["serrilhado_rel_ref"] = out[k][nm]["perimetro_px"] / max(refp, 1)
    out["_custo"] = {
        "cel_fragmento": "1 dot + 1-2 step/smoothstep + 1 lookup de rampa ~ 4-6 ALU (estimativa analítica, NÃO medido em celular)",
        "contorno_casco_invertido": "+1 draw call por malha, 2x vértices processados, cull de frente; 0 bytes extras se as normais de sombreamento forem soldadas, 4 bytes (oct16) se precisar de normal de contorno separada",
        "normal_transferida_runtime": "+1 uniform vec3 por massa e 1 normalize por fragmento/vértice"}
    return out


def run(out_dir):
    t0 = time.time()
    sph = proxies()
    r = {"proxies": [{"centro": c.tolist(), "raio": rad} for c, rad in sph]}
    r["B1"] = b1(out_dir, sph)
    r["B2"] = b2(sph)
    r["B3"] = b3(out_dir, sph)
    r["B4"] = b4(out_dir, sph)
    r["tempo_s"] = time.time() - t0
    return r


if __name__ == "__main__":
    os.makedirs("../results", exist_ok=True)
    r = run("../results")
    print(json.dumps(r, indent=1, default=float)[:6000])
