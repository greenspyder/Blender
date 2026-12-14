#!/usr/bin/env python3
"""03_build saia v6 (scratch, dose NAO decidida, sem integracao/commit).
v6a: corretivo posado de cintura sobre v5b - estende corr_hip_flex_ride as
prims hip_ride delta-zero (hip_ride/hip_ass_x_hip_ride/torso_x_hip_ride/
torso_x_hip_ass_x_hip_ride + prims 1/2 da dress.001) e a cintura da prim
principal (fade y0.90-0.98 preserva o corretivo baixo v5b). D posado no ride
fecha pares de fronteira da cintura de volta a distancia bind (Dirichlet na
difusao, como v5); delta_bind=inv(blend skin ride).D. Sem ponte/membrana.
Driver ride/boner=1, amazon/base=0 -> base/amazon intactos por construcao.
v6b: dose menor de combo SO comparacao: pesos 0.15 comp7/8/9/11 (v5a era
0.30 e dobrava painel) + mesmo corretivo re-autorado sobre o posado com pesos.
Corpo e demais meshes intocados (so targets/pesos dress.001*)."""
import sys, json, hashlib
from pathlib import Path
import numpy as np
sys.path.insert(0, str(Path(__file__).resolve().parent))
from saia_v6_lib import (BASE, V5, CLAUSE, POSES, MW, GLB, Poser, load_parts,
                         waist_pairs, posed_union, pair_stats, front_central_sel)

def mask_fade(p):
    lo, hi = (0.90, 0.98) if (p["nm"] == "dress.001" and p["pi"] == 0) else (0.84, 0.90)
    return np.clip((p["pos"][:, 1] - lo) / (hi - lo), 0, 1)

def diffuse_part(D, p, mask, iters=3, lam=0.35):
    edges = np.array([(a, b) for a, nb in enumerate(p["adj"]) for b in nb], dtype=int)
    for _ in range(iters):
        acc = np.zeros_like(D); cnt = np.zeros(len(D))
        np.add.at(acc, edges[:, 0], D[edges[:, 1]]); np.add.at(cnt, edges[:, 0], 1)
        D = D + lam * mask[:, None] * (acc / np.maximum(cnt, 1)[:, None] - D)
    return D

def author_D(g, parts, pairs, U, weights=None):
    allpos, part_id, comp_id, bnd, key, offs = U
    posed0, _ = posed_union(g, parts, "ride", weights=weights)
    editable_v = np.concatenate([np.full(len(p["pos"]), p["editable"]) for p in parts])
    bind_d = np.linalg.norm(allpos[pairs[:, 0]] - allpos[pairs[:, 1]], axis=1)
    posed_d = np.linalg.norm(posed0[pairs[:, 0]] - posed0[pairs[:, 1]], axis=1)
    sel = (editable_v[pairs[:, 0]] | editable_v[pairs[:, 1]]) & (posed_d > bind_d + 0.002)
    pr, bd = pairs[sel], bind_d[sel]
    D = [np.zeros_like(p["pos"]) for p in parts]
    masks = [mask_fade(p) for p in parts]
    pair_verts = [np.unique(np.concatenate([pr[part_id[pr[:, 0]] == k, 0],
                                             pr[part_id[pr[:, 1]] == k, 1]]) - offs[k])
                  if ((part_id[pr[:, 0]] == k) | (part_id[pr[:, 1]] == k)).any()
                  else np.array([], dtype=int) for k in range(len(parts))]
    for _ in range(25):
        Du = np.vstack(D); P = posed0 + Du
        vec = P[pr[:, 1]] - P[pr[:, 0]]; dist = np.linalg.norm(vec, axis=1)
        excess = np.maximum(dist - bd, 0)
        share0 = np.where(editable_v[pr[:, 0]] & editable_v[pr[:, 1]], 0.5,
                          np.where(editable_v[pr[:, 0]], 1.0, 0.0))
        step = (excess / np.maximum(dist, 1e-9))[:, None] * vec
        acc = np.zeros_like(Du); cnt = np.zeros(len(Du))
        np.add.at(acc, pr[:, 0], share0[:, None] * step)
        np.add.at(acc, pr[:, 1], -(1 - share0)[:, None] * step)
        np.add.at(cnt, pr[:, 0], (share0 > 0).astype(float))
        np.add.at(cnt, pr[:, 1], (share0 < 1).astype(float))
        Du = Du + acc / np.maximum(cnt, 1)[:, None]
        for k, p in enumerate(parts):
            if not p["editable"]: continue
            Dk = Du[offs[k]:offs[k + 1]]
            pinned = Dk[pair_verts[k]].copy() if len(pair_verts[k]) else None
            Dk = diffuse_part(Dk, p, masks[k])
            if pinned is not None: Dk[pair_verts[k]] = pinned
            D[k] = Dk * masks[k][:, None]
    # cap 50mm
    for k in range(len(parts)):
        n = np.linalg.norm(D[k], axis=1)
        D[k] = D[k] * np.minimum(1.0, 0.050 / np.maximum(n, 1e-9))[:, None]
    return D, int(sel.sum()), posed0

def delta_bind(g, parts, D, weights=None):
    poser = Poser(g, str(V5 / "proj/aux_driver.gd"))
    poser.global_poses(json.load(open(V5 / "proj/dicts931/ride.json")))
    out = []
    for k, p in enumerate(parts):
        if not p["editable"]:
            out.append(np.zeros_like(p["pos"])); continue
        J, W = weights[k] if weights else (p["J"], p["W"])
        A = poser.skin_matrix_blend(J, W)[:, :3, :3]
        out.append(np.linalg.solve(A, D[k][:, :, None])[:, :, 0])
    return out

def weights_015(g, parts):
    """Pesos dose menor: pelvis/spine->coxas forca 0.15, comp7/8/9/11, y<1.02."""
    jn = [g.g["nodes"][j].get("name") for j in g.g["skins"][0]["joints"]]
    p = parts[0]; pos, J, W, C = p["pos"], p["J"], p["W"], p["C"]
    dense = np.zeros((len(pos), len(jn)))
    for k in range(4): np.add.at(dense, (np.arange(len(pos)), J[:, k]), W[:, k])
    PELV = [i for i, n in enumerate(jn) if n.startswith("DEF-pelvis") or n.startswith("DEF-spine")]
    thL, thR = jn.index("DEF-thigh.L"), jn.index("DEF-thigh.R")
    mask = np.where(np.isin(C, [7, 8, 9, 11]),
                    np.clip((1.02 - pos[:, 1]) / 0.24, 0, 1) ** 1.5, 0.0)
    frac = 0.15 * mask; pelv = dense[:, PELV].sum(axis=1); move = frac * pelv
    dense[:, PELV] *= np.where(pelv > 1e-9, 1 - frac, 1.0)[:, None]
    s = 1 / (1 + np.exp(-pos[:, 0] / 0.0275))
    dense[:, thL] += move * s; dense[:, thR] += move * (1 - s)
    edges = np.array([(a, b) for a, nb in enumerate(p["adj"]) for b in nb], dtype=int)
    for _ in range(6):
        acc = np.zeros_like(dense); cnt = np.zeros(len(pos))
        np.add.at(acc, edges[:, 0], dense[edges[:, 1]]); np.add.at(cnt, edges[:, 0], 1)
        dense = dense + 0.30 * mask[:, None] * (acc / np.maximum(cnt, 1)[:, None] - dense)
    dense = np.clip(dense, 0, None); dense /= dense.sum(axis=1, keepdims=True)
    order = np.argsort(-dense, axis=1)[:, :4]
    Wn = np.take_along_axis(dense, order, axis=1)
    Wn = np.clip(Wn, 0, None); Wn /= Wn.sum(axis=1, keepdims=True)
    return [(order, Wn)] + [(q["J"], q["W"]) for q in parts[1:]]

def write_glb(name, parts, new_deltas, weights=None):
    g = GLB(str(V5 / "proj/v5b.glb"))
    for k, p in enumerate(parts):
        if not p["editable"]: continue
        prim = g.g["meshes"][p["mi"]]["primitives"][p["pi"]]
        prim["targets"][p["ti"]]["POSITION"] = g.add_accessor(
            new_deltas[k].astype(np.float32), 5126, "VEC3")
    if weights is not None:
        prim = g.g["meshes"][parts[0]["mi"]]["primitives"][0]
        prim["attributes"]["JOINTS_0"] = g.add_accessor(weights[0][0].astype(np.uint16), 5123, "VEC4")
        prim["attributes"]["WEIGHTS_0"] = g.add_accessor(weights[0][1].astype(np.float32), 5126, "VEC4")
    data = g.save(str(BASE / f"out/{name}.glb"))
    return hashlib.sha256(data).hexdigest(), len(data)

def main_low_metrics(parts, posed_main, pose):
    p = parts[0]; pos, C = p["pos"], p["C"]
    from scipy.spatial import cKDTree
    low = np.where(pos[:, 1] < 1.02)[0]
    tree = cKDTree(pos[low]); pr = []
    for ii, jj in tree.query_pairs(0.010):
        i, j = int(low[ii]), int(low[jj])
        if C[i] != C[j] and np.linalg.norm(pos[i] - pos[j]) > 0.002: pr.append((i, j))
    pr = np.array(sorted(pr))
    dd = np.linalg.norm(posed_main[pr[:, 0]] - posed_main[pr[:, 1]], axis=1) * 1000
    hem = (pos[:, 1] < 0.75) & np.isin(C, [7, 9, 11])
    return dict(fenda_baixa_n=int(len(pr)), fenda_med_mm=round(float(np.median(dd)), 1),
                fenda_p90_mm=round(float(np.percentile(dd, 90)), 1),
                fenda_gt20=int((dd > 20).sum()),
                hem_frontal=[round(float(v), 3) for v in posed_main[hem].mean(axis=0)])

def main():
    (BASE / "out").mkdir(exist_ok=True)
    g, parts = load_parts(V5 / "proj/v5b.glb")
    pairs, U = waist_pairs(parts)
    allpos, part_id, comp_id, bnd, key, offs = U
    fc = front_central_sel(pairs, allpos)
    variants = {}
    # v6a
    D, nsel, posed0 = author_D(g, parts, pairs, U)
    db = delta_bind(g, parts, D)
    deltas_a = [parts[k]["delta"] + db[k] for k in range(len(parts))]
    variants["v6a"] = dict(deltas=deltas_a, D=D, weights=None, pares_autorados=nsel)
    # v6b dose menor combo
    wts = weights_015(g, parts)
    Db, nselb, _ = author_D(g, parts, pairs, U, weights=wts)
    dbb = delta_bind(g, parts, Db, weights=wts)
    deltas_b = [parts[k]["delta"] + dbb[k] for k in range(len(parts))]
    variants["v6b"] = dict(deltas=deltas_b, D=Db, weights=wts, pares_autorados=nselb)
    res = {"clause": CLAUSE, "dose": "NAO decidida (v6b dose menor so comparacao)",
           "base_v5b_sha256": "3a06daa83bfa0e7e24ed69a81c9d987077b111d58c312f115e8c9df103275969",
           "variantes": {}}
    posed_ref = {}
    for pose in POSES:
        posed_ref[pose], _ = posed_union(g, parts, pose)
    for name, v in variants.items():
        sha, nbytes = write_glb(name, parts, v["deltas"], v["weights"])
        e = dict(sha256=sha, bytes=nbytes, pares_autorados=v["pares_autorados"],
                 D_por_prim=[dict(mesh=parts[k]["nm"], prim=parts[k]["pi"],
                                  D_max_mm=round(float(np.linalg.norm(v["D"][k], axis=1).max()) * 1000, 1),
                                  movidos=int((np.linalg.norm(v["D"][k], axis=1) > 1e-5).sum()))
                             for k in range(len(parts)) if parts[k]["editable"]],
                 poses={})
        for pose in POSES:
            posed, _ = posed_union(g, parts, pose, deltas=v["deltas"], weights=v["weights"])
            disp = np.linalg.norm(posed - posed_ref[pose], axis=1) * 1000
            e["poses"][pose] = dict(
                cintura=pair_stats(pairs, allpos, posed, key),
                centro_frontal=pair_stats(pairs, allpos, posed, key, fc),
                disp_vs_v5b_mm=dict(med=round(float(np.median(disp)), 2),
                                    p90=round(float(np.percentile(disp, 90)), 1),
                                    max=round(float(disp.max()), 1)),
                principal=main_low_metrics(parts, posed[:len(parts[0]["pos"])], pose))
        res["variantes"][name] = e
        print(name, sha, {pose: (e["poses"][pose]["cintura"]["med_mm"],
                                 e["poses"][pose]["cintura"]["p90_mm"],
                                 e["poses"][pose]["cintura"]["gt20"],
                                 e["poses"][pose]["disp_vs_v5b_mm"]["max"])
                          for pose in POSES}, flush=True)
    # referencia v5b nas mesmas metricas
    ref = {}
    for pose in POSES:
        ref[pose] = dict(cintura=pair_stats(pairs, allpos, posed_ref[pose], key),
                         centro_frontal=pair_stats(pairs, allpos, posed_ref[pose], key, fc),
                         principal=main_low_metrics(parts, posed_ref[pose][:len(parts[0]["pos"])], pose))
    res["referencia_v5b"] = ref
    (BASE / "out/build.json").write_text(json.dumps(res, indent=1, ensure_ascii=False) + "\n")
    (BASE / "out/metricas.json").write_text(json.dumps(
        {"clause": CLAUSE, "referencia_v5b": ref,
         **{n: res["variantes"][n]["poses"] for n in variants}}, indent=1, ensure_ascii=False) + "\n")
    print("build ok")

if __name__ == "__main__":
    main()
