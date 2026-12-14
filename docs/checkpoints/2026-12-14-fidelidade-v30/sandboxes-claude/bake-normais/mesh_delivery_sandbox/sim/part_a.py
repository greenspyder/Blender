"""Parte A — bake com verificação pós-exportação, detalhe pequeno, round-trip em poses extremas."""
import os, json, time, math
import numpy as np, cv2
from core import *
from bake import bake, texel_density
from normals import technique, proxies
import gltf_io
from render_util import render_procedural, render_prims, Prims, raster_corners

RES = 384
CHOSEN_TECH = "region_sphere"


def build_scene(m, cn, baked=None, extra_unused_slot=False):
    """Cena-fonte por canto. baked: resultado de bake() (atribui textura aos materiais shader)."""
    T = len(m.tris)
    th, hh, isl = m.corner_theta_h()
    uv = uv_layout(th, hh, isl)
    mats = []
    for name, kind in zip(m.material_names, m.material_kind):
        mt = {"name": name, "kind": kind, "color": ACC_COLOR}
        if kind == "shader" and baked is not None:
            mt["texture"] = baked["tex8"]; mt["tex_name"] = "atlas_albedo"
        mats.append(mt)
    if extra_unused_slot:
        mats.append({"name": "Slot_Nao_Usado", "kind": "standard", "color": (1, 0, 1)})
    dpos = (m.pos_morph - m.pos)[m.tris]
    vn0 = vertex_normals_angle_weighted(m.pos, m.tris)
    vn1 = vertex_normals_angle_weighted(m.pos_morph, m.tris)
    sc = gltf_io.Scene(m.pos[m.tris], cn, uv, m.joints[m.tris], m.weights[m.tris], dpos, (vn1 - vn0)[m.tris],
                       m.face_mat.copy(), mats, m.skeleton)
    sc.theta_c, sc.h_c = th, hh
    sc.face_kind = np.array([1 if m.material_kind[i] == "standard" else 0 for i in m.face_mat])
    return sc


def scene_prims(sc):
    """Mesma estrutura do importador, a partir da fonte (assada) — referência 'antes de exportar'."""
    prims = []
    for mi in sorted(set(sc.face_mat.tolist())):
        sel = sc.face_mat == mi
        mt = sc.materials[mi]
        p = {"pos": sc.pos[sel], "nrm": sc.nrm[sel], "uv": sc.uv[sel], "joints": sc.joints[sel],
             "weights": sc.weights[sel], "morph_dpos": sc.morph_dpos[sel], "material": mt["name"]}
        if mt.get("texture") is not None:
            p["texture"] = mt["texture"]
        else:
            p["color"] = mt["color"]
        prims.append(p)
    return Prims(prims)


def inventory_source(sc, include_unused=True):
    used = sorted(set(sc.face_mat.tolist()))
    mats = [sc.materials[i]["name"] for i in range(len(sc.materials)) if include_unused or i in used]
    return {"materials": sorted(mats), "morphs": sorted(sc.morph_names),
            "bones": sorted(s[0] for s in sc.skeleton), "has_normals": True}


def inventory_imported(imp):
    return {"materials": sorted(imp["materials"]), "morphs": sorted(imp["morphs"]),
            "bones": sorted(imp["bones"]), "has_normals": not imp["normals_generated"]}


def inventory_diff(a, b):
    lost = []
    for k in ("materials", "morphs", "bones"):
        for x in a[k]:
            if x not in b[k]:
                lost.append(f"{k}:{x}")
    if a["has_normals"] and not b["has_normals"]:
        lost.append("atributo:NORMAL (normais geradas no import)")
    return lost


def imported_prims(imp):
    return Prims(imp["primitives"])


def skeleton_from_import(imp, src_skel):
    # pais pela fonte (nomes); repouso pelas IBM importadas
    name2rest = dict(zip(imp["bones"], imp["bone_rest"]))
    return [(n, p, name2rest[n]) for n, p, _ in src_skel]


# --------------------------------------------------------------------------- A1
def a1(out, m, cn):
    res = {}
    t0 = time.time()
    bk = bake(m, 1024, 16)
    sc = build_scene(m, cn, bk)
    res["bake_1024_s"] = bk["seconds"]
    res["densidade_texel_por_mm"] = texel_density(m, bk["uv"], 1024)
    # memória
    def mib(r):
        return 4 * r * r * 4 / 3 / 2 ** 20
    res["memoria_MiB_rgba8_mips"] = {str(r): mib(r) for r in (512, 1024, 2048)}
    res["custo_bake_s"] = {}
    for r in (512, 2048):
        res["custo_bake_s"][str(r)] = bake(m, r, 16)["seconds"]
    res["custo_bake_s"]["1024"] = bk["seconds"]
    # render antes (procedural, SS 4x) vs depois (assado, trilinear)
    before, cb = render_procedural(sc.pos, sc.nrm, sc.theta_c, sc.h_c, VIEWS["corpo"], RES, face_kind=sc.face_kind, std_color=ACC_COLOR)
    after, ca = render_prims(scene_prims(sc), VIEWS["corpo"], RES)
    mk = cb & ca
    e = err_stats(before, after, mk)
    res["render_antes_vs_assado"] = {k: v for k, v in e.items() if k != "diff"}
    # diagnóstico (NÃO é o critério): 'depois' também com SS 4x, isolando o erro do bake do
    # serrilhado de rasterização em bordas de material/silhueta
    after_ss, cs = render_prims(scene_prims(sc), VIEWS["corpo"], RES, ss=4)
    e2 = err_stats(before, after_ss, cb & cs)
    res["diagnostico_ss_igual_antes_vs_assado"] = {k: v for k, v in e2.items() if k != "diff"}
    cv2.imwrite(os.path.join(out, "A1_antes_procedural.png"), before[..., ::-1])
    cv2.imwrite(os.path.join(out, "A1_depois_assado.png"), after[..., ::-1])
    cv2.imwrite(os.path.join(out, "A1_mapa_erro_x8.png"), np.clip(e["diff"] * 8, 0, 255).astype(np.uint8))
    cv2.imwrite(os.path.join(out, "A1_atlas_1024.png"), cv2.cvtColor(bk["tex8"], cv2.COLOR_RGBA2BGRA))
    # costuras: contaminação por mip para várias margens de padding
    th, hh, isl = m.corner_theta_h()
    uv = bk["uv"]
    edge = np.isclose(np.abs(np.where(isl[:, None] == 0, th, th - math.pi)), math.pi / 2, atol=1e-9)
    pts = uv[edge]
    hpts = hh[edge]
    sel = (hpts > 0.02) & (hpts < 0.98)
    pts = pts[sel]
    seam = {}
    for pad in (0, 2, 4, 8, 16, 32, np.inf):
        b2 = bake(m, 1024, pad)
        a = b2["tex8"][..., 3:4].astype(float) / 255.0
        mips = mip_chain(a)
        row = []
        for k in range(0, 6):
            s = sample_bilinear(mips[k], pts)[:, 0]
            row.append(float((1 - s).max()))
        seam["inf" if pad == np.inf else str(pad)] = row
    res["contaminacao_costura_max_por_mip(0..5)"] = seam
    # espaço de cor: rampa escura 0..0.2 linear
    x = np.linspace(0, 0.2, 4001)
    true_disp = srgb_encode(x) * 255
    s8 = np.round(srgb_encode(x) * 255) / 255
    l8 = np.round(x * 255) / 255
    res["erro_exibicao_255"] = {
        "srgb8": float(np.abs(srgb_encode(srgb_decode(s8)) * 255 - true_disp).max()),
        "linear8": float(np.abs(srgb_encode(l8) * 255 - true_disp).max())}
    res["tempo_s"] = time.time() - t0
    return res, bk, sc


# --------------------------------------------------------------------------- A2 + A4
def a2_a4(out, m, cn, bk):
    res = {"cenarios": {}}
    tmp = os.path.join(out, "gltf"); os.makedirs(tmp, exist_ok=True)
    before_proc = None
    scenarios = {
        "limpo_assado": dict(baked=True, slot=False, normals=True, morphs=True),
        "sem_bake": dict(baked=False, slot=False, normals=True, morphs=True),
        "slot_nao_usado": dict(baked=True, slot=True, normals=True, morphs=True),
        "morph_desligado": dict(baked=True, slot=False, normals=True, morphs=False),
        "normais_nao_exportadas": dict(baked=True, slot=False, normals=False, morphs=True),
        "tudo_junto": dict(baked=False, slot=True, normals=False, morphs=False),
    }
    truth = {
        "limpo_assado": [],
        "sem_bake": ["materials:Pele_Procedural", "materials:Detalhe_Rampa"],
        "slot_nao_usado": ["materials:Slot_Nao_Usado"],
        "morph_desligado": ["morphs:respira"],
        "normais_nao_exportadas": ["atributo:NORMAL (normais geradas no import)"],
        "tudo_junto": ["materials:Pele_Procedural", "materials:Detalhe_Rampa", "materials:Slot_Nao_Usado",
                       "morphs:respira", "atributo:NORMAL (normais geradas no import)"],
    }
    tp = fn_ = 0
    for name, cfg in scenarios.items():
        sc = build_scene(m, cn, bk if cfg["baked"] else None, cfg["slot"])
        if before_proc is None:
            before_proc, cb = render_procedural(sc.pos, sc.nrm, sc.theta_c, sc.h_c, VIEWS["corpo"], RES, face_kind=sc.face_kind, std_color=ACC_COLOR)
        path = os.path.join(tmp, f"{name}.gltf")
        rep = gltf_io.export(sc, path, export_normals=cfg["normals"], export_morphs=cfg["morphs"],
                             bake_shaders=cfg["baked"])
        imp = gltf_io.load(path, compress=True)
        inv_a = inventory_source(sc); inv_b = inventory_imported(imp)
        lost = inventory_diff(inv_a, inv_b)
        after, ca = render_prims(imported_prims(imp), VIEWS["corpo"], RES)
        e = err_stats(before_proc, after, cb & ca)
        hit = [t for t in truth[name] if t in lost]
        tp += len(hit); fn_ += len(truth[name]) - len(hit)
        res["cenarios"][name] = {"perdido_detectado": lost, "verdade_injetada": truth[name],
                                 "exportador_relatou": [list(x) for x in rep["dropped"]],
                                 "render_max_local8": e["max_local8"], "render_p99": e["p99_abs"],
                                 "inventario_antes": inv_a, "inventario_depois": inv_b}
        cv2.imwrite(os.path.join(out, f"A2_depois_{name}.png"), after[..., ::-1])
        if name == "limpo_assado":
            clean_imp, clean_sc = imp, sc
            a_ss, css = render_prims(imported_prims(imp), VIEWS["corpo"], RES, ss=4)
            e2 = err_stats(before_proc, a_ss, cb & css)
            res["cenarios"][name]["diagnostico_ss_igual"] = {"max_local8": e2["max_local8"], "p99": e2["p99_abs"]}
    res["recall_perdas"] = tp / max(tp + fn_, 1)
    # A4 — round-trip em poses extremas (fonte assada vs importada com compressão)
    a4 = {}
    src = scene_prims(clean_sc)
    skel_imp = skeleton_from_import(clean_imp, clean_sc.skeleton)
    impP = imported_prims(clean_imp)
    W = gltf_io.concat(clean_imp, "weights")
    a4["desvio_soma_pesos_max"] = float(np.abs(W.sum(-1) - 1).max())
    a4["ossos_iguais"] = sorted(clean_imp["bones"]) == sorted(s[0] for s in clean_sc.skeleton)
    a4["morphs_iguais"] = sorted(clean_imp["morphs"]) == sorted(clean_sc.morph_names)
    a4["materiais_iguais"] = sorted(clean_imp["materials"]) == sorted(x["name"] for x in clean_sc.materials)
    a4["poses"] = {}
    figs = []
    for pname, pose in POSES.items():
        for morph in (0.0, 1.0):
            A, c1 = render_prims(src, VIEWS["corpo"], RES, skeleton=clean_sc.skeleton, pose=pose, morph=morph)
            B, c2 = render_prims(impP, VIEWS["corpo"], RES, skeleton=skel_imp, pose=pose, morph=morph)
            e = err_stats(A, B, c1 | c2)
            sil = iou(c1, c2)
            a4["poses"][f"{pname}/morph={morph}"] = {"max_local8": e["max_local8"], "p99": e["p99_abs"],
                                                     "silhueta_iou": sil}
            if morph == 0.0:
                figs.append(np.hstack([A, B])[..., ::-1])
    cv2.imwrite(os.path.join(out, "A4_poses_fonte_vs_importado.png"),
                np.vstack([np.hstack(figs[i:i + 3]) for i in range(0, len(figs), 3)]))
    res["A4"] = a4
    return res


# --------------------------------------------------------------------------- A3
def a3_texture(m, cn):
    out = {}
    view = dict(center=(0.0, 0.47), half=0.18, axis="front")
    res = 1536
    xs = np.linspace(-0.16, 0.16, len(DOT_SIZES_MM))
    mid = (xs[:-1] + xs[1:]) / 2
    def pix(s):
        p = surface(np.array([s / R_ARC]), np.array([0.47]), "round", 0.01)
        q = project(p, view, res)[0]
        return int(q[1]), int(q[0])
    lum_ = lambda c: c @ np.array([0.2126, 0.7152, 0.0722])
    true_dot = lum_(np.array([0.08, 0.05, 0.05]))
    for R in (256, 512, 1024, 2048):
        bk = bake(m, R, 16)
        sc = build_scene(m, cn, bk)
        alb, cov = render_prims(scene_prims(sc), view, res, return_albedo=True)
        row = {}
        for i, (x0, d) in enumerate(zip(xs, DOT_SIZES_MM)):
            y, x = pix(x0)
            yb, xb = pix(mid[min(i, len(mid) - 1)])
            base_true = lum_(albedo_procedural(np.array([mid[min(i, len(mid) - 1)] / R_ARC]), np.array([0.47]))[0])
            meas = (lum_(alb[yb, xb]) - lum_(alb[y, x])) / (base_true - true_dot)
            row[f"{d}mm"] = float(meas)
        out[str(R)] = row
    return out


def bump_patch(delta_mm, sizes=(2, 4, 6, 8, 12, 16, 24, 32)):
    d = delta_mm / 1000
    xs = np.arange(-0.22, 0.22 + 1e-9, d); ys = np.arange(-0.03, 0.03 + 1e-9, d)
    X, Y = np.meshgrid(xs, ys)
    cx = np.linspace(-0.19, 0.19, len(sizes))
    def height(X, Y):
        Z = np.zeros_like(X)
        for c, s in zip(cx, sizes):
            r = np.hypot(X - c, Y) / (s / 1000)
            Z += np.where(r < 0.5, 0.25 * s / 1000 * np.cos(math.pi * r) ** 2, 0)
        return Z
    P = np.stack([X, Y, height(X, Y)], -1).reshape(-1, 3)
    ny, nx = X.shape
    tris = []
    for i in range(ny - 1):
        for j in range(nx - 1):
            a = i * nx + j; b = a + 1; c = a + nx; e = c + 1
            tris += [(a, b, e), (a, e, c)]
    return P, np.array(tris, np.int32), (ny, nx), cx, sizes, height


def lod_subset(P, N, shape, k):
    ny, nx = shape
    iy = np.arange(0, ny, k); ix = np.arange(0, nx, k)
    keep = (iy[:, None] * nx + ix[None, :]).ravel()
    P2, N2 = P[keep], N[keep]
    ny2, nx2 = len(iy), len(ix)
    tris = []
    for i in range(ny2 - 1):
        for j in range(nx2 - 1):
            a = i * nx2 + j; b = a + 1; c = a + nx2; e = c + 1
            tris += [(a, b, e), (a, e, c)]
    return P2, N2, np.array(tris, np.int32)


def a3_geometry():
    view = dict(center=(0.0, 0.0), half=0.23, axis="front")
    res = 1024
    L = (1.0, 0.0, 0.35)
    s = view["half"] * 2 / res
    def profile(P, tris, Nv):
        Nc = Nv[tris]
        T = len(tris)
        sv = project(P[tris].reshape(-1, 3), view, res)
        _, o, tid = raster(sv, Nc.reshape(-1, 3), np.arange(T * 3).reshape(T, 3), res, res)
        Lk = lambert(normalize(o), L)
        row = res // 2
        return Lk[row - 1:row + 2].mean(0)
    xs_px = (np.arange(res) + 0.5 - res / 2) * s
    Pr, tr, shr, cx, sizes, hf = bump_patch(0.5)
    ref = profile(Pr, tr, vertex_normals_angle_weighted(Pr, tr))
    def pp(prof, c, sz):
        sel = np.abs(xs_px - c) < sz / 2000
        return prof[sel].max() - prof[sel].min()
    ref_pp = [pp(ref, c, sz) for c, sz in zip(cx, sizes)]
    out = {}
    configs = []
    for dmm in (1.25, 2.5, 5, 10, 20):
        configs.append((f"tess_{dmm}mm/pos16+oct16", dmm, 16, "oct16", 1))
    configs += [("tess_5mm/pos8+oct16", 5, 8, "oct16", 1), ("tess_5mm/pos16+snorm8", 5, 16, "snorm8", 1),
                ("tess_5mm/LOD1", 5, 16, "oct16", 2), ("tess_5mm/LOD2", 5, 16, "oct16", 4),
                ("tess_2.5mm/LOD1", 2.5, 16, "oct16", 2)]
    for nm, dmm, pbits, nmode, lodk in configs:
        P, tris, shp, _, _, _ = bump_patch(dmm)
        N = vertex_normals_angle_weighted(P, tris)
        if lodk > 1:
            P, N, tris = lod_subset(P, N, shp, lodk)
        P = quant_pos_aabb(P, pbits, box=((-0.5, -0.5, -0.5), (0.5, 0.5, 0.5)))  # AABB de personagem (1 m)
        N = quant_normal_oct(N, 16) if nmode == "oct16" else quant_normal_snorm(N, 8)
        prof = profile(P, tris, N)
        out[nm] = {f"{sz}mm": float(pp(prof, c, sz) / max(r, 1e-9)) for c, sz, r in zip(cx, sizes, ref_pp)}
    return out


def min_surviving(row, thr):
    keys = sorted(row, key=lambda k: float(k[:-2]))
    ok = [row[k] >= thr for k in keys]
    for i in range(len(keys)):
        if all(ok[i:]):
            return float(keys[i][:-2])
    return None


def run(out):
    t0 = time.time()
    sph = proxies()
    m = Torso(shape="round", groove=0.01)
    cn = technique(m, CHOSEN_TECH, sph)
    r = {}
    r["A1"], bk, sc = a1(out, m, cn)
    r["A2_A4"] = a2_a4(out, m, cn, bk)
    r["A3_textura_contraste_retido"] = a3_texture(m, cn)
    r["A3_geometria_contraste_retido"] = a3_geometry()
    r["tempo_s"] = time.time() - t0
    return r


if __name__ == "__main__":
    out = "../results"; os.makedirs(out, exist_ok=True)
    r = run(out)
    print(json.dumps(r, indent=1, default=lambda o: o if not isinstance(o, np.generic) else o.item())[:8000])
