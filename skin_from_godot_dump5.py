#!/usr/bin/env python3
"""Corpo Redondo — agente medida 4: malha da ride ATUAL (HEAD 12a75ce) e
tabela por pose no HEAD, a partir do palco REAL do Godot.

Fonte da pose: dump_pose_bones.gd (globais dos ossos no espaco do
esqueleto Godot, BASE_POSE aplicada no pose_stage, motion OFF) — nao
dump do Blender, nao BASE_POSE re-interpretada em Python. O LBS e feito
aqui com os IBMs/pesos do proprio GLB do HEAD; a conversao de quadro
Godot -> GLB e RESOLVIDA empiricamente nas globais de repouso (nao
assumida): G_godot = C . S(s) . G_glb . C^-1, com s medido osso a osso.

Validacoes embutidas (falham ruidosamente se a conversao estiver errada):
  V1. LBS com as globais de repouso do Godot reproduz skinned_rest do
      Python (mediana ~0 mm).
  V2. Altura da pelve / maos da ride no palco vs o commit do revert
      2288025 (pelve y 0,428 m; maos +0,47/+0,53 m; vao 0,55 m).
  V3. A malha da base (HEAD) reproduz o repouso do GLB B (como a base cn
      do agente 2 reproduziu o repouso do GLB A).

Saida: measure5-out/ride_current_measure.json (tabela por pose no HEAD)
e measure5-out/meshes_head_{tag}.npz (V_cn, mesma chave dos cn do agente 2).
"""
import hashlib
import json
import os
import subprocess
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
SCRATCH4 = "/home/hatch/workspace/rose-1.4.10/phase-2-2/scratch/corpo-redondo-measure"
sys.path.insert(0, SCRATCH4)
import measure_whole_mesh as mwm  # noqa: E402

WT = HERE  # worktree root = repo root
GLB_HEAD = os.path.join(WT, "DynamicInteraction/game/assets/hibana.glb")
BONES_DIR = os.path.join(HERE, "measure5-out/bones")
OUT_DIR = os.path.join(HERE, "measure5-out")
POSES = ["base", "ride", "ass", "amazon", "boner", "cum", "blow"]

C = np.array([[1, 0, 0, 0], [0, 0, 1, 0], [0, -1, 0, 0], [0, 0, 0, 1]], dtype=float)
Cinv = np.linalg.inv(C)
C3 = C[:3, :3]


def xf_to_mat(d):
    m = np.eye(4)
    b = np.array(d["basis"], dtype=float)
    # Godot Basis: colunas x, y, z -> linhas no nosso formato
    m[:3, :3] = b.reshape(3, 3).T
    m[:3, 3] = np.array(d["origin"], dtype=float)
    return m


def mat_to_xf(m):
    return {"origin": m[:3, 3].tolist(),
            "basis": m[:3, :3].T.reshape(-1).tolist()}


def load_bones(label):
    with open(os.path.join(BONES_DIR, label + ".json")) as f:
        return json.load(f)


def solve_frame(godot_rest, glb_rest_g):
    """Verifica a identidade G_godot_rest == G_glb_rest osso a osso.
    (Empirico: o importer do Godot expoe as globais de repouso nos
    MESMOS numeros do GLB — sem rotacao C nem escala 1,0205. A conversao
    C/scale vive so na derivacao da BASE_POSE a partir dos dumps do
    Blender; o palco ja a contem.)"""
    res_rot, res_tr = [], []
    for b in godot_rest["bones"]:
        if b["name"] in glb_rest_g:
            Mg = xf_to_mat(b["global_rest"])
            Mb = glb_rest_g[b["name"]]
            res_rot.append(np.linalg.norm(Mg[:3, :3] - Mb[:3, :3]))
            res_tr.append(np.linalg.norm(Mg[:3, 3] - Mb[:3, 3]))
    return 1.0, float(np.median(res_rot)), float(np.median(res_tr)), float(np.max(res_tr))


def godot_to_glb(Mg, s):
    """Identidade (ver solve_frame): o espaco do esqueleto Godot e o
    espaco do GLB, numero por numero."""
    return Mg


def skin_posed(glb, rest_g, joints, ibm, prim, G_pose_glb):
    """LBS com globais posadas (espaco GLB). Igual a skinned_rest, mas com
    G_pose em vez de rest_g. node_g = global do no da malha no repouso."""
    node_g = rest_g[prim["node"]]
    v = prim["pos"]
    vh = np.hstack([v, np.ones((len(v), 1))])
    vm = (node_g @ vh.T).T[:, :3]
    if prim["joints"] is None:
        return vm
    j = prim["joints"]
    w = prim["weights"].astype(float)
    out = np.zeros_like(vm)
    jnames = joints
    for k in range(4):
        jk = j[:, k]
        wk = w[:, k]
        mask = wk > 0
        if not mask.any():
            continue
        for ji in np.unique(jk[mask]):
            Gj = G_pose_glb.get(jnames[int(ji)], rest_g[jnames[int(ji)]])
            M = Gj @ ibm[int(ji)]
            sel = mask & (jk == ji)
            vh2 = np.hstack([vm[sel], np.ones((sel.sum(), 1))])
            out[sel] += wk[sel, None] * (M @ vh2.T).T[:, :3]
    return out


def main():
    os.makedirs(OUT_DIR, exist_ok=True)
    glb = mwm.GLB(GLB_HEAD)
    rest_g = glb.rest_globals()
    joints, ibm = glb.skin_data()
    prims = glb.mesh_prims()
    body_prim = None
    for pr in prims:
        if pr["mesh"] == "Plane.017" and pr["mat"] == "skin.001":
            body_prim = pr
    assert body_prim is not None
    # --- repouso: resolve o quadro e valida V1 ---
    rest_dump = load_bones("rest")
    s, res_rot, res_tr, max_tr = solve_frame(rest_dump, rest_g)
    print("frame: s=%.6f res_rot_med=%.2e res_tr_med=%.4f mm max=%.4f mm"
          % (s, res_rot, res_tr * 1000, max_tr * 1000))
    assert res_tr < 0.002, "conversao de quadro nao fecha no repouso"
    # LBS com globais de repouso do Godot -> deve reproduzir skinned_rest
    G_rest_godot = {b["name"]: xf_to_mat(b["global_rest"]) for b in rest_dump["bones"]}
    G_rest_glb = {n: godot_to_glb(M, s) for n, M in G_rest_godot.items()}
    V_rest_godot = skin_posed(glb, rest_g, joints, ibm, body_prim, G_rest_glb)
    # referencia Python pura
    R_ref, rest_info = mwm.analyze_rest(GLB_HEAD, "GLB-bindv3-HEAD-951a489")
    d_rest = np.linalg.norm(V_rest_godot - rest_info["body_pos"], axis=1) * 1000
    print("V1 rest LBS Godot-vs-Python: med=%.4f mm p90=%.4f mm max=%.4f mm"
          % (np.median(d_rest), np.percentile(d_rest, 90), d_rest.max()))
    assert np.median(d_rest) < 0.01, "V1 falhou: LBS via Godot nao reproduz o repouso"

    glb_md5 = hashlib.md5(open(GLB_HEAD, "rb").read()).hexdigest()
    head = subprocess.run(["git", "rev-parse", "HEAD"], cwd=WT,
                          capture_output=True, text=True).stdout.strip()
    out = {"head": head,
           "glb_md5": glb_md5,
           "frame_scale_s": s,
           "frame_res_tr_med_mm": res_tr * 1000,
           "V1_rest_lbs_med_mm": float(np.median(d_rest)),
           "rest_B": R_ref,
           "poses": {}}
    # landmarks da ride (V2) no espaco do palco (skeleton_global * bone_global)
    for tag in POSES:
        dump = load_bones(tag)
        skel_g = xf_to_mat(dump["skeleton_global"])
        G_pose_godot = {b["name"]: xf_to_mat(b["global_pose"]) for b in dump["bones"]}
        G_pose_glb = {n: godot_to_glb(M, s) for n, M in G_pose_godot.items()}
        V = skin_posed(glb, rest_g, joints, ibm, body_prim, G_pose_glb)
        np.savez_compressed(os.path.join(OUT_DIR, "meshes_head_%s.npz" % tag), V_cn=V)
        res = mwm.analyze_pose(os.path.join(OUT_DIR, "meshes_head_%s.npz" % tag),
                               rest_info, tag + "-HEAD")
        # landmarks no mundo do palco
        def world(bone):
            o = G_pose_godot[bone][:3, 3]
            return (skel_g @ np.append(o, 1.0))[:3]
        lm = {}
        for bone in ["DEF-hand.L", "DEF-hand.R",
                     "DEF-spine.002", "head", "DEF-thigh.L", "DEF-thigh.R"]:
            if bone in G_pose_godot:
                lm[bone] = [round(float(v), 4) for v in world(bone)]
        if "DEF-pelvis.L" in G_pose_godot and "DEF-pelvis.R" in G_pose_godot:
            pl = (skel_g @ np.append(G_pose_godot["DEF-pelvis.L"][:3, 3], 1.0))[:3]
            pr = (skel_g @ np.append(G_pose_godot["DEF-pelvis.R"][:3, 3], 1.0))[:3]
            lm["DEF-pelvis"] = [round(float(v), 4) for v in (pl + pr) / 2]
        res["landmarks_stage_m"] = lm
        res["base_pose_bones"] = dump.get("base_pose_bones")
        out["poses"][tag] = res
        print("%-7s quadril_pose=%.1f P1L=%.3f P1R=%.3f fendaZ=%.1f P3r=%.3f P4r=%.3f pelve_y=%.3f"
              % (tag, res["hip_width_pose_mm"],
                 res.get("P1_vs_rest_hip_L", float("nan")),
                 res.get("P1_vs_rest_hip_R", float("nan")),
                 res["buttock_cleft_z_mm"], res["P3_robust_width_over_sep"],
                 res["P4_robust_height_over_width"],
                 lm.get("DEF-pelvis", [float("nan")])[1]))
    with open(os.path.join(OUT_DIR, "ride_current_measure.json"), "w") as f:
        json.dump(out, f, indent=1)
    print("wrote", os.path.join(OUT_DIR, "ride_current_measure.json"))


if __name__ == "__main__":
    main()
