#!/usr/bin/env python3
"""03_build saia v7 (scratch, dose NAO decidida, sem integracao/commit).
Base v6a. Target NOVO corr_hip_flex_ride nos fragmentos torso/hip_ass que
nao o tinham (dress.001_hip_ass, dress.001_torso, dress.001_torso_x_hip_ass;
prim torso[2] y>1.37 delta-zero por completude do targetNames). D posado no
ride fecha os pares de fronteira da cintura restantes de volta a distancia
bind (Dirichlet na difusao, como v5/v6), SO os fragmentos novos movem -
deltas v6a e corpo bit-intocados. Mascara some acima da cintura (torso
fade y1.24-1.36; hip_ass/torso_x_hip_ass fade y1.16-1.24) p/ nao tocar
peito/vestido alto (H16). v7a cap D 50mm; v7b cap 25mm SO comparacao
(dose nao decidida). Driver ride/boner=1, amazon/base=0 por construcao.
Sem ponte/membrana, nenhuma geometria nova."""
import sys, json, hashlib
from pathlib import Path
import numpy as np
sys.path.insert(0, str(Path(__file__).resolve().parent))
from saia_v7_lib import (BASE, V5, V6, CLAUSE, POSES, MW, GLB, Poser,
                         load_parts, waist_pairs, posed_union, pair_stats,
                         front_central_sel)

def mask_fade(p):
    lo, hi = (1.24, 1.36) if p["nm"] == "dress.001_torso" else (1.16, 1.24)
    return np.clip((hi - p["pos"][:, 1]) / (hi - lo), 0, 1)

def diffuse_part(D, p, mask, iters=3, lam=0.35):
    edges = np.array([(a, b) for a, nb in enumerate(p["adj"]) for b in nb], dtype=int)
    for _ in range(iters):
        acc = np.zeros_like(D); cnt = np.zeros(len(D))
        np.add.at(acc, edges[:, 0], D[edges[:, 1]]); np.add.at(cnt, edges[:, 0], 1)
        D = D + lam * mask[:, None] * (acc / np.maximum(cnt, 1)[:, None] - D)
    return D

def author_D(g, parts, pairs, U, cap):
    allpos, part_id, comp_id, bnd, key, offs = U
    posed0, _ = posed_union(g, parts, "ride")
    novo_v = np.concatenate([np.full(len(p["pos"]), p["novo"]) for p in parts])
    bind_d = np.linalg.norm(allpos[pairs[:, 0]] - allpos[pairs[:, 1]], axis=1)
    posed_d = np.linalg.norm(posed0[pairs[:, 0]] - posed0[pairs[:, 1]], axis=1)
    sel = (novo_v[pairs[:, 0]] | novo_v[pairs[:, 1]]) & (posed_d > bind_d + 0.002)
    pr, bd = pairs[sel], bind_d[sel]
    D = [np.zeros_like(p["pos"]) for p in parts]
    masks = [mask_fade(p) for p in parts]
    pair_verts = []
    for k in range(len(parts)):
        m0 = part_id[pr[:, 0]] == k; m1 = part_id[pr[:, 1]] == k
        pair_verts.append(np.unique(np.concatenate([pr[m0, 0], pr[m1, 1]]) - offs[k])
                          if (m0 | m1).any() else np.array([], dtype=int))
    for _ in range(25):
        Du = np.vstack(D); P = posed0 + Du
        vec = P[pr[:, 1]] - P[pr[:, 0]]; dist = np.linalg.norm(vec, axis=1)
        excess = np.maximum(dist - bd, 0)
        share0 = np.where(novo_v[pr[:, 0]] & novo_v[pr[:, 1]], 0.5,
                          np.where(novo_v[pr[:, 0]], 1.0, 0.0))
        step = (excess / np.maximum(dist, 1e-9))[:, None] * vec
        acc = np.zeros_like(Du); cnt = np.zeros(len(Du))
        np.add.at(acc, pr[:, 0], share0[:, None] * step)
        np.add.at(acc, pr[:, 1], -(1 - share0)[:, None] * step)
        np.add.at(cnt, pr[:, 0], (share0 > 0).astype(float))
        np.add.at(cnt, pr[:, 1], (share0 < 1).astype(float))
        Du = Du + acc / np.maximum(cnt, 1)[:, None]
        for k, p in enumerate(parts):
            if not p["novo"]: continue
            Dk = Du[offs[k]:offs[k + 1]]
            pinned = Dk[pair_verts[k]].copy() if len(pair_verts[k]) else None
            Dk = diffuse_part(Dk, p, masks[k])
            if pinned is not None: Dk[pair_verts[k]] = pinned
            D[k] = Dk * masks[k][:, None]
    for k in range(len(parts)):
        n = np.linalg.norm(D[k], axis=1)
        D[k] = D[k] * np.minimum(1.0, cap / np.maximum(n, 1e-9))[:, None]
    return D, int(sel.sum())

def delta_bind(g, parts, D):
    poser = Poser(g, str(V5 / "proj/aux_driver.gd"))
    poser.global_poses(json.load(open(V5 / "proj/dicts931/ride.json")))
    out = []
    for k, p in enumerate(parts):
        if not p["novo"]:
            out.append(np.zeros_like(p["pos"])); continue
        A = poser.skin_matrix_blend(p["J"], p["W"])[:, :3, :3]
        out.append(np.linalg.solve(A, D[k][:, :, None])[:, :, 0])
    return out

def write_glb(name, parts, new_deltas):
    """GLB a partir do v6a: acrescenta target corr_hip_flex_ride (POSITION +
    NORMAL zero, como os targets existentes dessas meshes) so nas meshes
    NOVAS; resto intocado."""
    g = GLB(str(V6 / "out/v6a.glb"))
    done_meshes = set()
    for k, p in enumerate(parts):
        if not p["novo"]: continue
        mesh = g.g["meshes"][p["mi"]]
        if p["mi"] not in done_meshes:
            tn = mesh.setdefault("extras", {}).setdefault("targetNames", [])
            assert "corr_hip_flex_ride" not in tn, (p["nm"], tn)
            tn.append("corr_hip_flex_ride")
            done_meshes.add(p["mi"])
        prim = mesh["primitives"][p["pi"]]
        assert len(prim.get("targets", [])) == len(mesh["extras"]["targetNames"]) - 1
        prim.setdefault("targets", []).append({
            "POSITION": g.add_accessor(new_deltas[k].astype(np.float32), 5126, "VEC3"),
            "NORMAL": g.add_accessor(np.zeros_like(new_deltas[k], dtype=np.float32), 5126, "VEC3")})
    data = g.save(str(BASE / f"out/{name}.glb"))
    return hashlib.sha256(data).hexdigest(), len(data)

def main_low_metrics(parts, posed_main):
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
    g, parts = load_parts(V6 / "out/v6a.glb")
    pairs, U = waist_pairs(parts)
    allpos, part_id, comp_id, bnd, key, offs = U
    fc = front_central_sel(pairs, allpos)
    posed_ref = {pose: posed_union(g, parts, pose)[0] for pose in POSES}
    res = {"clause": CLAUSE, "dose": "NAO decidida (v7b cap 25mm so comparacao)",
           "base_v6a_sha256": "e0923ecbe5e05d2bed9ab7c9f24ba47dbfc52259c8e10785136d1122654a5e00",
           "variantes": {}}
    ref = {}
    for pose in POSES:
        ref[pose] = dict(cintura=pair_stats(pairs, allpos, posed_ref[pose], key),
                         centro_frontal=pair_stats(pairs, allpos, posed_ref[pose], key, fc),
                         principal=main_low_metrics(parts, posed_ref[pose][:len(parts[0]["pos"])]))
    res["referencia_v6a"] = ref
    for name, cap in [("v7a", 0.050), ("v7b", 0.025)]:
        D, nsel = author_D(g, parts, pairs, U, cap)
        db = delta_bind(g, parts, D)
        deltas = [parts[k]["delta"] + db[k] for k in range(len(parts))]
        sha, nbytes = write_glb(name, parts, db)
        e = dict(sha256=sha, bytes=nbytes, cap_mm=cap * 1000, pares_autorados=nsel,
                 D_por_prim=[dict(mesh=parts[k]["nm"], prim=parts[k]["pi"],
                                  D_max_mm=round(float(np.linalg.norm(D[k], axis=1).max()) * 1000, 1),
                                  D_p99_mm=round(float(np.percentile(np.linalg.norm(D[k], axis=1), 99)) * 1000, 1),
                                  movidos=int((np.linalg.norm(D[k], axis=1) > 1e-5).sum()),
                                  delta_bind_max_mm=round(float(np.linalg.norm(db[k], axis=1).max()) * 1000, 1))
                             for k in range(len(parts)) if parts[k]["novo"]],
                 poses={})
        for pose in POSES:
            posed, _ = posed_union(g, parts, pose, deltas=deltas)
            disp = np.linalg.norm(posed - posed_ref[pose], axis=1) * 1000
            e["poses"][pose] = dict(
                cintura=pair_stats(pairs, allpos, posed, key),
                centro_frontal=pair_stats(pairs, allpos, posed, key, fc),
                disp_vs_v6a_mm=dict(med=round(float(np.median(disp)), 2),
                                    p90=round(float(np.percentile(disp, 90)), 1),
                                    max=round(float(disp.max()), 1)),
                principal=main_low_metrics(parts, posed[:len(parts[0]["pos"])]))
        res["variantes"][name] = e
        print(name, sha, {pose: (e["poses"][pose]["cintura"]["med_mm"],
                                 e["poses"][pose]["cintura"]["p90_mm"],
                                 e["poses"][pose]["cintura"]["gt20"],
                                 e["poses"][pose]["disp_vs_v6a_mm"]["max"])
                          for pose in POSES}, flush=True)
    (BASE / "out/build.json").write_text(json.dumps(res, indent=1, ensure_ascii=False) + "\n")
    (BASE / "out/metricas.json").write_text(json.dumps(
        {"clause": CLAUSE, "referencia_v6a": ref,
         **{n: res["variantes"][n]["poses"] for n in res["variantes"]}},
        indent=1, ensure_ascii=False) + "\n")
    print("build ok")

if __name__ == "__main__":
    main()
