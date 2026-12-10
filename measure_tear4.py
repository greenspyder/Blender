#!/usr/bin/env python3
"""Corpo Redondo — agente medida 3: rasgo central, terceira rodada.

Novidade vs medida 2: o morph ButtockRoundness (ae412ab) NAO estava na
analise numerica do agente 2 — as malhas LBS dele nao incluem o morph
(o morph e aplicado no palco, em espaco local, antes do LBS; os renders
mostram o morph, as arestas medidas nao). O morph desloca ate 30 mm x
peso, com flip de sinal em x=0 (sgn) — candidato a esticar triangulos
na fenda. Este script replica o morph em Python (port fiel de
buttock_roundness.gd) e mede arestas/triangulos com e sem morph, por
pose, HEAD fd09626 (v6) vs 29fe74f (v7), pele + vestido.

Uso: python3 measure_tear3.py
Requer: measure3-out/meshes_head_*.npz + measure3-out/bones/*.json
(HEAD fd09626) e measure2-out/*.npz + bones (HEAD fd09626 (v6)), e o GLB
fd09626 (v6) extraido em measure4-out/glb_fd09626.bin (git show; NAO commitar).
"""
import json
import os
import sys

import numpy as np

sys.path.insert(0, "/home/hatch/workspace/rose-1.4.10/phase-2-2/scratch/corpo-redondo-measure")
import measure_whole_mesh as mwm  # noqa: E402

HERE = os.path.dirname(os.path.abspath(__file__))
GLB_NEW = os.path.join(HERE, "DynamicInteraction/game/assets/hibana.glb")
GLB_OLD = os.path.join(HERE, "measure4-out/glb_fd09626.bin")
OUT_V6 = os.path.join(HERE, "measure3-out")     # fd09626 (v6)
OUT4 = os.path.join(HERE, "measure4-out")     # 29fe74f (v7)
POSES = ["base", "ride", "ass", "amazon", "boner", "cum", "blow"]

# --- constantes do buttock_roundness.gd (ae412ab) ---
UNIT_MAX_MM = 0.030
XC = 0.0
HALF_W = 0.247588
ZBACK = -0.128837
A_RAW_MAX = 0.230956
B_RAW_MAX = 0.999
SIDE_L = {"center": np.array([-0.090226, 0.960714, 0.004845]),
          "y_top": 1.145021, "y_bot": 0.722741, "sign": -1.0}
SIDE_R = {"center": np.array([0.089247, 0.960453, 0.004376]),
          "y_top": 1.145283, "y_bot": 0.72288, "sign": 1.0}
POSE_WEIGHT = {"base": 0.5, "ass": 0.0, "ride": 0.0, "amazon": 0.5,
               "boner": 0.25, "cum": 1.0, "blow": 0.5}


def smoothstep(a, b, x):
    t = np.clip((x - a) / (b - a), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def morph_offsets(pos_local, joints, weights, joint_names):
    """Port fiel de ButtockRoundness._morph_mesh. pos_local: Nx3 (espaco
    local da malha, i.e. `pos` do GLB). Retorna offsets Nx3 em metros."""
    jidx = {n: k for k, n in enumerate(joint_names)}
    pel = [jidx[b] for b in ("DEF-pelvis.L", "DEF-pelvis.R") if b in jidx]
    thi = [jidx[b] for b in ("DEF-thigh.L", "DEF-thigh.R") if b in jidx]
    w_pel = np.zeros(len(pos_local))
    w_thi = np.zeros(len(pos_local))
    for k in range(4):
        w = weights[:, k]
        j = joints[:, k]
        m = w > 0
        for ji in pel:
            w_pel[m & (j == ji)] = np.maximum(w_pel[m & (j == ji)], w[m & (j == ji)])
        for ji in thi:
            w_thi[m & (j == ji)] = np.maximum(w_thi[m & (j == ji)], w[m & (j == ji)])
    infl = smoothstep(0.05, 0.5, np.maximum(w_pel, w_thi))
    off = np.zeros_like(pos_local)
    sel = infl > 0
    p = pos_local[sel]
    is_L = p[:, 0] < XC
    for side, mask in ((SIDE_L, is_L), (SIDE_R, ~is_L)):
        pm = p[mask]
        if len(pm) == 0:
            continue
        c = side["center"]
        sgn = side["sign"]
        half_h = (side["y_top"] - side["y_bot"]) * 0.5
        outer = np.clip(np.abs(pm[:, 0] - XC) / HALF_W, 0.0, 1.0) ** 2
        upper = smoothstep(c[1], side["y_top"], pm[:, 1]) ** 2
        mid = np.clip(1.0 - np.abs(pm[:, 1] - c[1]) / max(half_h, 0.001), 0.0, 1.0)
        back = smoothstep(0.0, 0.6, np.clip((c[2] - pm[:, 2]) / max(c[2] - ZBACK, 0.001), 0.0, 1.0))
        topfade = 1.0 - smoothstep(side["y_top"], side["y_top"] + 0.03, pm[:, 1])
        w_a = infl[sel][mask] * outer * upper * topfade
        w_b = infl[sel][mask] * back * mid
        raw_a = np.stack([0.3 * sgn * w_a, w_a, np.zeros_like(w_a)], axis=1)
        raw_b = np.stack([0.3 * sgn * w_b, np.zeros_like(w_b), -w_b], axis=1)
        off[np.where(sel)[0][mask]] = raw_a / A_RAW_MAX + raw_b / B_RAW_MAX
    return off * UNIT_MAX_MM


def prim_indices(glb, mesh_name, mat_name):
    for mi, mesh in enumerate(glb.gltf["meshes"]):
        if mesh.get("name") != mesh_name:
            continue
        for prim in mesh["primitives"]:
            mat = glb.gltf["materials"][prim["material"]].get("name") if "material" in prim else None
            if mat == mat_name:
                return glb.read_accessor(prim["indices"]).astype(np.int64).reshape(-1, 3)
    raise ValueError("prim nao achado: %s/%s" % (mesh_name, mat_name))


def edge_stats(V_f, tris, label):
    """Arestas dos triangulos com os 3 vertices na banda das nadegas
    (y em [-120,120] mm, z < -20 mm no quadro da pelve). V_f em metros."""
    a, b, c = V_f[tris[:, 0]], V_f[tris[:, 1]], V_f[tris[:, 2]]
    inband = ((np.abs(a[:, 1]) < 0.12) & (a[:, 2] < -0.02)
              & (np.abs(b[:, 1]) < 0.12) & (b[:, 2] < -0.02)
              & (np.abs(c[:, 1]) < 0.12) & (c[:, 2] < -0.02))
    tris_b = tris[inband]
    if len(tris_b) == 0:
        print("%s: sem triangulos na banda" % label)
        return None
    e01 = np.linalg.norm(V_f[tris_b[:, 0]] - V_f[tris_b[:, 1]], axis=1)
    e12 = np.linalg.norm(V_f[tris_b[:, 1]] - V_f[tris_b[:, 2]], axis=1)
    e20 = np.linalg.norm(V_f[tris_b[:, 2]] - V_f[tris_b[:, 0]], axis=1)
    edges = np.concatenate([e01, e12, e20]) * 1000
    print("%s: tris=%d arestas=%d med=%.2f p50=%.2f p90=%.2f p99=%.2f max=%.1f | >30mm:%d >40mm:%d"
          % (label, len(tris_b), len(edges), edges.mean(), np.median(edges),
             np.percentile(edges, 90), np.percentile(edges, 99), edges.max(),
             int((edges > 30).sum()), int((edges > 40).sum())))
    # 5 maiores arestas com ponto medio
    all_e, all_i, all_j = [], [], []
    for k, (i, j) in enumerate([(0, 1), (1, 2), (2, 0)]):
        ee = [e01, e12, e20][k]
        all_e.append(ee)
        all_i.append(tris_b[:, i])
        all_j.append(tris_b[:, j])
    ee = np.concatenate(all_e)
    ii = np.concatenate(all_i)
    jj = np.concatenate(all_j)
    order = np.argsort(-ee)[:5]
    for o in order:
        mid = (V_f[ii[o]] + V_f[jj[o]]) / 2 * 1000
        print("     %.1f mm  mid=(%7.1f, %7.1f, %7.1f)" % (ee[o] * 1000, mid[0], mid[1], mid[2]))
    # arestas cruzando a linha media na banda
    cross = []
    for i, j in ((0, 1), (1, 2), (2, 0)):
        x1 = V_f[tris_b[:, i], 0]
        x2 = V_f[tris_b[:, j], 0]
        m = (x1 * x2 < 0) & (np.abs(x1 - x2) > 0.01)
        cross.append(np.linalg.norm(V_f[tris_b[m, i]] - V_f[tris_b[m, j]], axis=1) * 1000)
    cross = np.concatenate(cross) if cross else np.array([])
    print("     cruzando linha media na banda: %d; >10mm: %d; >20mm: %d; max=%.1f mm"
          % (len(cross), int((cross > 10).sum()), int((cross > 20).sum()),
             cross.max() if len(cross) else 0))
    # triangulos que ATRAVESSAM a fenda traseira (x=0, z<-20): algum vertice
    # de cada lado da linha media dentro do mesmo triangulo
    tri_cross = []
    for t in tris:
        xs = V_f[t, 0]
        zs = V_f[t, 2]
        if zs.min() < -0.02 and xs.min() < 0 < xs.max():
            tri_cross.append(t)
    print("     triangulos atravessando x=0 com z<-20mm: %d" % len(tri_cross))
    return edges


def pelvis_frame(V, rest, dom_names):
    """Mesma construcao do analyze_pose: Kabsch do bloco da pelve posado
    -> repouso, depois to_frame com O_p/R_p do repouso."""
    pelvis_block = np.isin(dom_names, ["DEF-pelvis.L", "DEF-pelvis.R"])
    Rm, t = mwm.kabsch_align(V[pelvis_block], rest["body_pos"][pelvis_block])
    return mwm.to_frame(V @ Rm + t, rest["O_p"], rest["R_p"])


def main():
    glb_new = mwm.GLB(GLB_NEW)
    glb_old = mwm.GLB(GLB_OLD)
    tris = prim_indices(glb_new, "Plane.017", "skin.001")
    tris_old = prim_indices(glb_old, "Plane.017", "skin.001")
    print("tris pele new=%d old=%d indices identicos=%s"
          % (len(tris), len(tris_old), bool(np.array_equal(tris, tris_old))))
    rest_new, info_new = mwm.analyze_rest(GLB_NEW, "v6")
    rest_old, info_old = mwm.analyze_rest(GLB_OLD, "fd09626 (v6)")
    d = np.linalg.norm(info_new["body_pos"] - info_old["body_pos"], axis=1) * 1000
    print("rest v6 vs fd09626 (v6): verts>1mm=%d >5mm=%d >10mm=%d max=%.1f mm med=%.3f"
          % (int((d > 1).sum()), int((d > 5).sum()), int((d > 10).sum()), d.max(), np.median(d)))
    # onde esta o deslocamento maximo (quadro da pelve)
    Vn_f = mwm.to_frame(info_new["body_pos"], info_new["O_p"], info_new["R_p"])
    Vo_f = mwm.to_frame(info_old["body_pos"], info_old["O_p"], info_old["R_p"])
    dd = np.linalg.norm(Vn_f - Vo_f, axis=1) * 1000
    top = np.argsort(-dd)[:8]
    for i in top:
        print("   d=%.1f mm em (x=%7.1f y=%7.1f z=%7.1f) mm" % (dd[i], Vn_f[i, 0] * 1000, Vn_f[i, 1] * 1000, Vn_f[i, 2] * 1000))
    # normais do GLB novo vs geometricas
    print("== normais GLB v6 ==")
    try:
        from collections import defaultdict
        import struct
        # normais armazenadas: accessor NORMAL da prim da pele
        for mi, mesh in enumerate(glb_new.gltf["meshes"]):
            if mesh.get("name") != "Plane.017":
                continue
            prim = mesh["primitives"][0]
            nrm = glb_new.read_accessor(prim["attributes"]["NORMAL"]).astype(float)
            # normais geometricas suaves (media das faces por vertice)
            V = info_new["body_pos"]
            fn = np.zeros_like(V)
            ab = V[tris[:, 1]] - V[tris[:, 0]]
            ac = V[tris[:, 2]] - V[tris[:, 0]]
            cr = np.cross(ab, ac)
            for k in range(3):
                np.add.at(fn, tris[:, k], cr)
            fn /= np.linalg.norm(fn, axis=1, keepdims=True) + 1e-12
            cos = np.clip(np.sum(fn * nrm, axis=1), -1, 1)
            ang = np.degrees(np.arccos(cos))
            print("   normais armazenadas vs geometricas: med=%.2f p90=%.2f max=%.1f graus"
                  % (np.median(ang), np.percentile(ang, 90), ang.max()))
    except Exception as e:
        print("   normais: erro", e)

    # --- arestas por pose, com e sem morph ---
    joints, ibm = glb_new.skin_data()
    joints_o, ibm_o = glb_old.skin_data()
    rest_g = glb_new.rest_globals()
    rest_g_o = glb_old.rest_globals()
    print("rest globals old==new: %s; ibm old==new: %s"
          % (all(np.allclose(rest_g[k], rest_g_o[k]) for k in rest_g),
             all(np.allclose(ibm[i], ibm_o[i]) for i in range(len(ibm)))))
    prims = glb_new.mesh_prims()
    prims_o = glb_old.mesh_prims()
    body_prim = next(p for p in prims if p["mesh"] == "Plane.017" and p["mat"] == "skin.001")
    body_prim_o = next(p for p in prims_o if p["mesh"] == "Plane.017" and p["mat"] == "skin.001")
    # morph offsets no espaco local (mesmos para todas as poses; peso varia)
    off_unit = morph_offsets(body_prim["pos"], body_prim["joints"],
                             body_prim["weights"].astype(float), joints)
    off_unit_o = morph_offsets(body_prim_o["pos"], body_prim_o["joints"],
                               body_prim_o["weights"].astype(float), joints_o)
    print("morph off old vs new: max |d| = %.2f mm"
          % (np.linalg.norm(off_unit - off_unit_o, axis=1).max() * 1000))
    print("morph (peso 1.0): |off| max=%.1f mm med=%.2f mm; verts com off>0: %d"
          % (np.linalg.norm(off_unit, axis=1).max() * 1000,
             np.median(np.linalg.norm(off_unit, axis=1)) * 1000,
             int((np.linalg.norm(off_unit, axis=1) > 0).sum())))
    # o morph move vertices ATRAVES da linha media? (x muda de sinal)
    for w in (0.5, 1.0):
        moved = body_prim["pos"] + off_unit * w
        flip = ((body_prim["pos"][:, 0] * moved[:, 0]) < 0)
        print("   peso %.1f: vertices que cruzam x=0 pelo morph: %d (max |x| entre eles: %.1f mm)"
              % (w, int(flip.sum()),
                 np.abs(body_prim["pos"][flip, 0]).max() * 1000 if flip.any() else 0))
    dom = info_new["dom_names"]
    for tag in POSES:
        w = POSE_WEIGHT.get(tag, 0.0)
        for label, outdir, rest_info in (("v6-fd09626", OUT_V6, info_old), ("v7-29fe74f", OUT4, info_new)):
            V = np.load(os.path.join(outdir, "meshes_head_%s.npz" % tag))["V_cn"]
            Vf = pelvis_frame(V, rest_info, dom)
            edge_stats(Vf, tris, "%s %s LBS" % (tag, label))
            if w > 0:
                # morph: aplicar no pos local ANTES do LBS — reconstruir a
                # malha morpada com as globais da pose (dump do Godot)
                dump = json.load(open(os.path.join(outdir, "bones", tag + ".json")))
                G = {}
                for b in dump["bones"]:
                    m = np.eye(4)
                    bb = np.array(b["global_pose"]["basis"], dtype=float).reshape(3, 3).T
                    m[:3, :3] = bb
                    m[:3, 3] = np.array(b["global_pose"]["origin"], dtype=float)
                    G[b["name"]] = m
                pr = dict(body_prim_o if label == "v6-fd09626" else body_prim)
                off = off_unit_o if label == "v6-fd09626" else off_unit
                pr["pos"] = pr["pos"] + off * w
                # LBS morpado (mesma rotina do skin_from_godot_dump)
                rg = rest_g_o if label == "v6-fd09626" else rest_g
                ib = ibm_o if label == "v6-fd09626" else ibm
                jn = joints_o if label == "v6-fd09626" else joints
                node_g = rg[pr["node"]]
                vh = np.hstack([pr["pos"], np.ones((len(pr["pos"]), 1))])
                vm = (node_g @ vh.T).T[:, :3]
                j = pr["joints"]
                ww = pr["weights"].astype(float)
                out = np.zeros_like(vm)
                for k in range(4):
                    jk = j[:, k]
                    wk = ww[:, k]
                    mask = wk > 0
                    for ji in np.unique(jk[mask]):
                        Gj = G.get(jn[int(ji)], rg[jn[int(ji)]])
                        M = Gj @ ib[int(ji)]
                        sel = mask & (jk == ji)
                        vh2 = np.hstack([vm[sel], np.ones((sel.sum(), 1))])
                        out[sel] += wk[sel, None] * (M @ vh2.T).T[:, :3]
                Vf_m = pelvis_frame(out, rest_info, dom)
                edge_stats(Vf_m, tris, "%s %s MORPH w=%.2f" % (tag, label, w))
    # --- leque do v12309 (suspeito do rasgo), por pose, com e sem morph ---
    print("== leque do v12309 ==")
    V12309 = 12309
    fan = set()
    for t in tris:
        if V12309 in t:
            fan.update(t.tolist())
    fan.discard(V12309)
    fan = sorted(fan)
    print("vizinhos diretos de v12309 nos triangulos: %s" % fan)
    # onde estao v19076/v19055 (leque citado pelo medida 3)?
    for vv in (19076, 19055):
        in_fan = vv in fan
        shares = [t for t in tris if vv in t and any(n in t for n in fan + [V12309])]
        print("  v%d: vizinho direto=%s; pos local=%s mm; tris compartilhados c/ leque=%d"
              % (vv, in_fan, np.round((body_prim["pos"][vv] if vv < len(body_prim["pos"]) else [0,0,0]) * 1000, 1), len(shares)))
    for tag in POSES:
        w = POSE_WEIGHT.get(tag, 0.0)
        for label, outdir, rest_info in (("v6-fd09626", OUT_V6, info_old), ("v7-29fe74f", OUT4, info_new)):
            V = np.load(os.path.join(outdir, "meshes_head_%s.npz" % tag))["V_cn"]
            Vf = pelvis_frame(V, rest_info, dom)
            e_fan = [float(np.linalg.norm(Vf[V12309] - Vf[n]) * 1000) for n in fan]
            print("  %s %s LBS  leque v12309: max=%.1f mm %s"
                  % (tag, label, max(e_fan),
                     " ".join("v%d:%.1f" % (n, e) for n, e in zip(fan, e_fan))))
            if w > 0:
                dump = json.load(open(os.path.join(outdir, "bones", tag + ".json")))
                G = {}
                for b in dump["bones"]:
                    m = np.eye(4)
                    bb = np.array(b["global_pose"]["basis"], dtype=float).reshape(3, 3).T
                    m[:3, :3] = bb
                    m[:3, 3] = np.array(b["global_pose"]["origin"], dtype=float)
                    G[b["name"]] = m
                pr = dict(body_prim_o if label == "v6-fd09626" else body_prim)
                off = off_unit_o if label == "v6-fd09626" else off_unit
                pr["pos"] = pr["pos"] + off * w
                rg = rest_g_o if label == "v6-fd09626" else rest_g
                ib = ibm_o if label == "v6-fd09626" else ibm
                jn = joints_o if label == "v6-fd09626" else joints
                node_g = rg[pr["node"]]
                vh = np.hstack([pr["pos"], np.ones((len(pr["pos"]), 1))])
                vm = (node_g @ vh.T).T[:, :3]
                j = pr["joints"]
                ww = pr["weights"].astype(float)
                out = np.zeros_like(vm)
                for k in range(4):
                    jk = j[:, k]
                    wk = ww[:, k]
                    mask = wk > 0
                    for ji in np.unique(jk[mask]):
                        Gj = G.get(jn[int(ji)], rg[jn[int(ji)]])
                        M = Gj @ ib[int(ji)]
                        sel = mask & (jk == ji)
                        vh2 = np.hstack([vm[sel], np.ones((sel.sum(), 1))])
                        out[sel] += wk[sel, None] * (M @ vh2.T).T[:, :3]
                Vf_m = pelvis_frame(out, rest_info, dom)
                e_fan_m = [float(np.linalg.norm(Vf_m[V12309] - Vf_m[n]) * 1000) for n in fan]
                print("  %s %s MORPH w=%.2f leque v12309: max=%.1f mm %s"
                      % (tag, label, w, max(e_fan_m),
                         " ".join("v%d:%.1f" % (n, e) for n, e in zip(fan, e_fan_m))))
    # --- vestido (Plane.010 prim0) em repouso e na ride, com/sem morph ---
    print("== vestido ==")
    dtris = prim_indices(glb_new, "Plane.010", "clothes.033")
    dprim = next(p for p in prims if p["mesh"] == "Plane.010" and p["mat"] == "clothes.033")
    off_d = morph_offsets(dprim["pos"], dprim["joints"],
                          dprim["weights"].astype(float), joints)
    print("vestido morph (peso 1.0): |off| max=%.1f mm; verts com off>0: %d / %d"
          % (np.linalg.norm(off_d, axis=1).max() * 1000,
             int((np.linalg.norm(off_d, axis=1) > 0).sum()), len(off_d)))
    # em repouso, quadro da pelve da pele
    Vd_rest = mwm.skinned_rest(glb_new, dprim, rest_g, joints, ibm)
    Vd_f = mwm.to_frame(Vd_rest, info_new["O_p"], info_new["R_p"])
    edge_stats(Vd_f, dtris, "vestido repouso LBS")
    Vd_m = mwm.skinned_rest(glb_new, dict(dprim, pos=dprim["pos"] + off_d * 0.5), rest_g, joints, ibm)
    edge_stats(mwm.to_frame(Vd_m, info_new["O_p"], info_new["R_p"]), dtris, "vestido repouso MORPH w=0.5")


if __name__ == "__main__":
    main()
