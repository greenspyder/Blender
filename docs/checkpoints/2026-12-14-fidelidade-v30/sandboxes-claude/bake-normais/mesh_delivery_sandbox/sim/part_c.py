"""Parte C — normais da Parte B através do bake/exportação/reimportação da Parte A + detecção."""
import os, json, time, math
import numpy as np, cv2
from core import *
from normals import technique, proxies, TECHNIQUES, region_weight
from bake import bake
import gltf_io
from part_a import build_scene, scene_prims, imported_prims, inventory_source, inventory_imported, inventory_diff
from render_util import render_prims, raster_corners

RES = 384
CRIT = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "criteria", "criteria.json")))
DET = CRIT["C2_detection"]


def lum_img(Pc, Nc, view, L=KEY_LIGHT, res=RES):
    _, o, tid = raster_corners(Pc, Nc, view, res)
    cov = tid >= 0
    Lk = np.where(cov, lambert(normalize(o), L), 0)
    return to8(srgb_encode(0.25 + 0.75 * Lk)).astype(np.float64) * cov, cov, normalize(o)


def imported_corners(imp, sc):
    """Reordena para a ordem de faces da fonte (primitivas escritas por índice de material)."""
    P = gltf_io.concat(imp, "pos"); N = gltf_io.concat(imp, "nrm")
    order = sc.order()
    Pc = np.empty_like(P); Nc = np.empty_like(N)
    Pc[order] = P; Nc[order] = N
    return Pc, Nc


def c1(out, sph, bk, tmp):
    res = {}
    view = VIEWS["frente"]
    for t in TECHNIQUES:
        m = Torso(shape="round", groove=0.01)
        cn = technique(m, t, sph)
        sc = build_scene(m, cn, bk)
        A, ca, nA = lum_img(sc.pos, sc.nrm, view)
        row = {}
        paths = {"gltf_float32": dict(compress=False), "godot_compressao_oct16": dict(compress=True),
                 "normal_snorm8_(KHR_mesh_quantization)": dict(compress=False, normal_mode="snorm8")}
        p = os.path.join(tmp, f"c1_{t}.gltf")
        gltf_io.export(sc, p)
        for nm, kw in paths.items():
            imp = gltf_io.load(p, **kw)
            Pc, Nc = imported_corners(imp, sc)
            ang = angle_deg(sc.nrm.reshape(-1, 3), Nc.reshape(-1, 3))
            B, cb, nB = lum_img(Pc, Nc, view)
            mk = ca & cb
            gA = np.stack(np.gradient(A), -1); gB = np.stack(np.gradient(B), -1)
            row[nm] = {"p99_deg": float(np.percentile(ang, 99)), "max_deg": float(ang.max()),
                       "lum_max_err_255": float(np.abs(A - B)[mk].max()),
                       "grad_lum_max_desvio_255_px": float(np.abs(gA - gB)[mk].max())}
        p2 = os.path.join(tmp, f"c1_{t}_semnormal.gltf")
        gltf_io.export(sc, p2, export_normals=False)
        imp = gltf_io.load(p2, compress=True)
        Pc, Nc = imported_corners(imp, sc)
        ang = angle_deg(sc.nrm.reshape(-1, 3), Nc.reshape(-1, 3))
        B, cb, _ = lum_img(Pc, Nc, view)
        row["exportador_sem_normais(planas_pela_spec)"] = {
            "p99_deg": float(np.percentile(ang, 99)), "max_deg": float(ang.max()),
            "lum_max_err_255": float(np.abs(A - B)[ca & cb].max())}
        # LOD1 (subconjunto de vértices, normais preservadas nos vértices mantidos) — desvio por pixel
        mc = Torso(n_theta=m.n_theta // 2, n_h=m.n_h // 2, shape="round", groove=0.01)
        if t == "flat":
            cn_lod = np.repeat(face_normals(mc.pos, mc.tris)[:, None], 3, 1)
        else:
            vfine = np.zeros((len(m.pos), 3)); vfine[m.tris.ravel()] = cn.reshape(-1, 3)
            grid = vfine.reshape(m.n_h + 1, m.n_theta, 3)[::2, ::2].reshape(-1, 3)
            cn_lod = grid[mc.tris]
        _, cl, nL = lum_img(mc.pos[mc.tris], cn_lod, view)
        mw = render_mass_mask(m, view)
        sel = ca & cl & mw
        a = angle_deg(nA[sel], nL[sel])
        row["LOD1_por_pixel_regiao_massas"] = {"p95_deg": float(np.percentile(a, 95)), "max_deg": float(a.max())}
        res[t] = row
    return res


def render_mass_mask(m, view, res=RES):
    _, o, tid = raster_corners(m.pos[m.tris], m.mass_w[m.tris][..., None], view, res)
    return (tid >= 0) & (o[..., 0] > 0.5)


def rot_about(n, axis, deg):
    a = math.radians(deg)
    return n * math.cos(a) + np.cross(axis, n) * math.sin(a) + axis * (axis * n).sum(-1, keepdims=True) * (1 - math.cos(a))


def detector(sc, src_render, Pc, Nc, imp, prims_imp, L):
    ang = angle_deg(sc.nrm.reshape(-1, 3), Nc.reshape(-1, 3))
    f_vertex = bool(ang.max() > DET["detector_vertex_angle_flag_deg"])
    A, ca = src_render
    B, cb = render_prims(prims_imp, VIEWS["frente"], RES, L=L)
    e = err_stats(A, B, ca & cb)
    f_render = bool(e["max_local8"] > DET["detector_render_max_local8_flag_255"])
    f_inv = bool(inventory_diff(inventory_source(sc), inventory_imported(imp)))
    return {"vertice": f_vertex, "render": f_render, "inventario": f_inv,
            "qualquer": f_vertex or f_render or f_inv, "max_ang": float(ang.max()), "render_l8": e["max_local8"]}


def with_normals(imp, sc, Nc):
    """Devolve primitivas importadas com normais substituídas (Nc na ordem da fonte)."""
    order = sc.order()
    Nimp = Nc[order]
    prims = []; k = 0
    for p in imp["primitives"]:
        q = dict(p); n = len(p["pos"]); q["nrm"] = Nimp[k:k + n]; k += n
        prims.append(q)
    return gltf_io_prims(prims)


def gltf_io_prims(prims):
    from render_util import Prims
    return Prims(prims)


def c2(sph, bk, tmp, seed=7):
    rng = np.random.default_rng(seed)
    res = {}
    m = Torso(shape="round", groove=0.01)
    # ensaios limpos
    fp = 0; clean = []
    for i in range(DET["C2_clean_trials"]):
        t = TECHNIQUES[i % len(TECHNIQUES)]
        cn = technique(m, t, sph)
        sc = build_scene(m, cn, bk)
        p = os.path.join(tmp, f"c2_clean_{t}.gltf")
        if not os.path.exists(p):
            gltf_io.export(sc, p)
        imp = gltf_io.load(p, compress=bool(i % 2))
        L = normalize(np.array([rng.uniform(-0.8, 0.8), rng.uniform(-0.3, 0.8), 1.0]))
        src = render_prims(scene_prims(sc), VIEWS["frente"], RES, L=L)
        Pc, Nc = imported_corners(imp, sc)
        d = detector(sc, src, Pc, Nc, imp, imported_prims(imp), L)
        clean.append({"tecnica": t, "compressao": bool(i % 2), **d})
        fp += d["qualquer"]
    res["falsos_positivos"] = fp
    res["ensaios_limpos"] = clean
    # injeções sobre a técnica escolhida, caminho com compressão (import realista)
    cn = technique(m, "region_sphere", sph)
    sc = build_scene(m, cn, bk)
    p = os.path.join(tmp, "c2_region.gltf"); gltf_io.export(sc, p)
    imp = gltf_io.load(p, compress=True)
    Pc, Nc0 = imported_corners(imp, sc)
    vn = vertex_normals_angle_weighted(m.pos, m.tris)[m.tris]
    edit_ang = angle_deg(cn.reshape(-1, 3), vn.reshape(-1, 3)).reshape(cn.shape[:2])
    edited = np.argwhere(edit_ang > 0.5)              # cantos onde a edição é significativa
    region = np.argwhere(region_weight(m)[m.tris] > 0.2)
    L0 = KEY_LIGHT
    src0 = render_prims(scene_prims(sc), VIEWS["frente"], RES, L=L0)
    rot = {}
    for a in (0.1, 0.25, 0.5, 0.75, 1.0, 2.0, 5.0, 10.0):
        for f in (0.001, 0.01, 0.1):
            hits = {"qualquer": 0, "vertice": 0, "render": 0}
            for k in range(5):
                Nc = Nc0.copy()
                n = max(1, int(f * len(region)))
                pick = region[rng.choice(len(region), n, replace=False)]
                nn = Nc[pick[:, 0], pick[:, 1]]
                ax = normalize(np.cross(nn, rng.normal(size=nn.shape)))
                Nc[pick[:, 0], pick[:, 1]] = normalize(rot_about(nn, ax, a))
                d = detector(sc, src0, Pc, Nc, imp, with_normals(imp, sc, Nc), L0)
                for h in hits:
                    hits[h] += d[h]
            rot[f"{a}deg/f={f}"] = {h: v / 5 for h, v in hits.items()}
    res["rotacao_taxa_deteccao"] = rot
    lost = {}
    for f in (0.001, 0.005, 0.01, 0.05, 0.2):
        hits = {"qualquer": 0, "vertice": 0, "render": 0}
        for k in range(5):
            Nc = Nc0.copy()
            n = max(1, int(f * len(edited)))
            pick = edited[rng.choice(len(edited), n, replace=False)]
            Nc[pick[:, 0], pick[:, 1]] = vn[pick[:, 0], pick[:, 1]]
            d = detector(sc, src0, Pc, Nc, imp, with_normals(imp, sc, Nc), L0)
            for h in hits:
                hits[h] += d[h]
        lost[f"f={f}"] = {h: v / 5 for h, v in hits.items()}
    res["edicao_perdida_taxa_deteccao"] = lost
    res["n_cantos_editados"] = int(len(edited))
    # mínimos detectáveis (100% em todas as frações)
    def min_rot(key):
        for a in (0.1, 0.25, 0.5, 0.75, 1.0, 2.0, 5.0, 10.0):
            if all(rot[f"{a}deg/f={f}"][key] == 1.0 for f in (0.001, 0.01, 0.1)):
                return a
        return None
    def min_lost(key):
        for f in (0.001, 0.005, 0.01, 0.05, 0.2):
            if lost[f"f={f}"][key] == 1.0:
                return f
        return None
    res["min_rotacao_detectavel_deg"] = {k: min_rot(k) for k in ("qualquer", "vertice", "render")}
    res["min_fracao_perdida_detectavel"] = {k: min_lost(k) for k in ("qualquer", "vertice", "render")}
    return res


def run(out):
    t0 = time.time()
    tmp = os.path.join(out, "gltf"); os.makedirs(tmp, exist_ok=True)
    sph = proxies()
    bk = bake(Torso(shape="round", groove=0.01), 1024, 16)
    r = {"C1": c1(out, sph, bk, tmp), "C2": c2(sph, bk, tmp), "tempo_s": time.time() - t0}
    return r


if __name__ == "__main__":
    r = run("../results")
    print(json.dumps(r["C1"], indent=1))
    print({k: v for k, v in r["C2"].items() if k not in ("ensaios_limpos",)})
