#!/usr/bin/env python3
"""Aplica patches v15 no harness v14 (asserts: cada replace unico)."""
import pathlib, sys
p = pathlib.Path(__file__).parent / "game/tools_proto15/harness.gd"
s = p.read_text()
def rep(old, new, n=1):
    global s
    c = s.count(old)
    assert c == n and old, f"count {c} != {n} para {old[:80]!r}"
    s = s.replace(old, new)
for a, b in [("proto14", "proto15"), ("CanalV14", "CanalV15"), ("DiagMarkersV14", "DiagMarkersV15")]:
    s = s.replace(a, b)
i0 = s.index('\tcombos.append(["amazon", "v14A_a0_g1185"')
i1 = s.index('\tif args.size() > 1', i0)
new_combos = '''\t# v15: R(s) local incl glande + bend curvatura (minimax corda + glande
\t# tangente + path-deform malha distal) + receita reancora patch ride
\t# (DIAG-only simulada). alpha/gap doses NAO decididas.
\tcombos.append(["amazon", "v15A_a0_g1185", "diagT", {"_gap_k": 1.185, "_alpha": 0.0}])
\tcombos.append(["amazon", "v15A_a1_g1185", "diagT", {"_gap_k": 1.185, "_alpha": 1.0}])
\tcombos.append(["amazon", "v15A_a1_g1185", "", {"_gap_k": 1.185, "_alpha": 1.0}])
\tcombos.append(["amazon", "v15A_a1_g100", "diagT", {"_gap_k": 1.0, "_alpha": 1.0}])
\tcombos.append(["amazon", "v15A_a1_g135", "diagT", {"_gap_k": 1.35, "_alpha": 1.0}])
\tcombos.append(["ass", "v15adv_a1_g1185", "diagT", {"_gap_k": 1.185, "_alpha": 1.0, "v10_advance_mm": 15.0, "v9_curl_ass": 100.0}])
\tcombos.append(["ass", "v15adv_a1_g1185", "", {"_gap_k": 1.185, "_alpha": 1.0, "v10_advance_mm": 15.0, "v9_curl_ass": 100.0}])
\tcombos.append(["ride", "v15_a0_g1185", "diagT", {"_gap_k": 1.185, "_alpha": 0.0}])
\tcombos.append(["ride", "v15_a1_g1185", "diagT", {"_gap_k": 1.185, "_alpha": 1.0}])
\tcombos.append(["ride", "v15_a1_g1185_reanc", "diagT", {"_gap_k": 1.185, "_alpha": 1.0, "_patch_reanchor": true}])
\tcombos.append(["ride", "v15_a1_g1185", "", {"_gap_k": 1.185, "_alpha": 1.0}])
'''
s = s[:i0] + new_combos + s[i1:]
rep('\tvar patch_orig := _capture_patch(stage)',
    '\tvar patch_orig := _capture_patch(stage)\n\tvar piece_orig := _capture_piece(stage)')
rep('\t\tvar align_info := _v14_align_distal(stage, float(metas.get("_alpha", 0.0)))',
    '\t\tvar align_info := _v14_align_distal(stage, float(metas.get("_alpha", 0.0)))\n\t\tvar bend_info := _v15_bend(stage, piece_orig, float(metas.get("_alpha", 0.0)), align_info)')
rep('\t\trow["v14_align"] = align_info',
    '\t\trow["v14_align"] = align_info\n\t\trow["v15_bend"] = bend_info')
rep('float(metas.get("_gap_k", 1.185)), diag)',
    'float(metas.get("_gap_k", 1.185)), diag, bend_info, bool(metas.get("_patch_reanchor", false)))')
# minimax + glande tangente no align
rep('\tvar target_dir: Vector3 = (alvo - tip_w).normalized()',
'''\t# v15 minimax corda: desloca alvo p/ interior da curva (0,75*desvio do
\t# meio) p/ radial max do segmento reto cair; ass reto desvio~0.
\tvar s_mid: float = (s_tip + s_alvo) * 0.5
\tvar center_mid: Vector3 = alvo
\tvar bd2 := 1e9
\tfor sm2 in samples:
\t\tif absf(float(sm2["s"]) - s_mid) < bd2:
\t\t\tbd2 = absf(float(sm2["s"]) - s_mid)
\t\t\tcenter_mid = sm2["pos"]
\tvar dev_vec: Vector3 = center_mid - (tip_w + alvo) * 0.5
\tvar alvo_shift: Vector3 = alvo + dev_vec * 0.75
\tinfo["dev_meio_mm"] = dev_vec.length() * 1000.0
\tinfo["minimax_fator"] = 0.75
\tvar target_dir: Vector3 = (alvo_shift - tip_w).normalized()''')
rep('\tvar n_over := 0', '\tvar n_over := 0\n\tvar desired_map := {}')
rep('''\t\tskel.set_bone_global_pose_override(i, skel_inv * desired, 1.0, true)
\t\tn_over += 1''',
'''\t\tskel.set_bone_global_pose_override(i, skel_inv * desired, 1.0, true)
\t\tdesired_map[i] = desired
\t\tn_over += 1
\t# v15 glande segue tangente: roda .001+descendentes em torno do fim
\tvar idx_end := skel.find_bone("DEF-Bone.001")
\tvar end_new: Vector3 = tip_w + q_a * (end_w - tip_w)
\tvar tan_alvo: Vector3 = axis
\tvar bd3 := 1e9
\tfor sm3 in samples:
\t\tif absf(float(sm3["s"]) - s_alvo) < bd3:
\t\t\tbd3 = absf(float(sm3["s"]) - s_alvo)
\t\t\ttan_alvo = sm3["tan"]
\tvar distal_new: Vector3 = (q_a * distal_dir).normalized()
\tvar q_g := Quaternion.IDENTITY.slerp(Quaternion(distal_new, tan_alvo.normalized()), alpha)
\tinfo["glande_tan_deg"] = rad_to_deg(distal_new.angle_to(tan_alvo.normalized()))
\tfor i in desired_map.keys():
\t\tvar cur := i
\t\tvar is_desc := false
\t\twhile cur >= 0:
\t\t\tif cur == idx_end:
\t\t\t\tis_desc = true
\t\t\t\tbreak
\t\t\tcur = skel.get_bone_parent(cur)
\t\tif not is_desc:
\t\t\tcontinue
\t\tvar cw2: Transform3D = desired_map[i]
\t\tvar desired2 := Transform3D(Basis(q_g) * cw2.basis, end_new + q_g * (cw2.origin - end_new))
\t\tskel.set_bone_global_pose_override(i, skel_inv * desired2, 1.0, true)''')
# canal: assinatura + tubo R(s) local
rep('func _update_canal(canal: Dictionary, patch_orig: Dictionary, stage, root_w: Vector3, tip_w: Vector3, tip2_w: Vector3, anchor: Vector3, last: Dictionary, gap_k: float, diag: String) -> Dictionary:',
    'func _update_canal(canal: Dictionary, patch_orig: Dictionary, stage, root_w: Vector3, tip_w: Vector3, tip2_w: Vector3, anchor: Vector3, last: Dictionary, gap_k: float, diag: String, bend_info: Dictionary = {}, patch_reanchor: bool = false) -> Dictionary:')
i0 = s.index('\t# tubo: aneis sobre a centerline curva')
i1 = s.index('\tvar im := ImmediateMesh.new()', i0)
assert i1 > i0
new_tube = '''\t# v15 tubo R(s) local: aneis s=-10..120 passo10, R=gap*r_local(u(s))*perfil
\tvar bins: Array = bend_info.get("bins", [])
\tvar shaft_len_mm: float = float(bend_info.get("shaft_len_mm", 0.0))
\tvar s_tip_mm: float = float(bend_info.get("s_tip_mm", 0.0))
\tvar ring_R: Array = []
\tvar ring_pts: Array = []
\tfor s_ring_i in range(-10, 121, 10):
\t\tvar s_ring := float(s_ring_i)
\t\tvar c: Vector3 = anchor
\t\tvar tan: Vector3 = axis
\t\tvar bd := 1e9
\t\tfor sm in samples:
\t\t\tif absf(float(sm["s"]) - s_ring) < bd:
\t\t\t\tbd = absf(float(sm["s"]) - s_ring)
\t\t\t\tc = sm["pos"]
\t\t\t\ttan = sm["tan"]
\t\tvar ru := tan.cross(Vector3.UP)
\t\tif ru.length() < 0.001:
\t\t\tru = tan.cross(Vector3.RIGHT)
\t\tru = ru.normalized()
\t\tvar rv := tan.cross(ru).normalized()
\t\tvar r_loc: float = _v15_r_local(bins, shaft_len_mm + (s_ring - s_tip_mm), r_med)
\t\tvar rr_mm: float = gap_k * r_loc * _v13_profile(s_ring)
\t\tring_R.append({"s_mm": s_ring, "R_mm": rr_mm, "r_local_mm": r_loc})
\t\tvar pts: Array = []
\t\tfor j in V13_SEG:
\t\t\tvar a := TAU * float(j) / float(V13_SEG)
\t\t\tpts.append(c + (ru * cos(a) + rv * sin(a)) * rr_mm / 1000.0)
\t\tring_pts.append(pts)
'''
s = s[:i0] + new_tube + s[i1:]
rep('"tube_tris": (V13_RINGS.size() - 1) * V13_SEG * 2,',
    '"tube_tris": (ring_pts.size() - 1) * V13_SEG * 2, "ring_R": ring_R, "r_local_bins": bins,')
rep('\t\tvar r_mouth: float = gap_k * r_med * _v13_profile(0.0)',
    '\t\tvar r_mouth: float = gap_k * _v15_r_local(bins, shaft_len_mm + (0.0 - s_tip_mm), r_med) * _v13_profile(0.0)')
rep('"r_boca_mm": gap_k * r_med * _v13_profile(0.0),',
    '"r_boca_mm": gap_k * _v15_r_local(bins, shaft_len_mm + (0.0 - s_tip_mm), r_med) * _v13_profile(0.0),')
rep('''\t\tpatch_stats["s_closest_mm"] = s_closest
\t\tpatch_stats["offset_closest_mm"] = best_d * 1000.0''',
'''\t\tpatch_stats["s_closest_mm"] = s_closest
\t\tpatch_stats["offset_closest_mm"] = best_d * 1000.0
\t\t# v15 receita reancora: vetor ancora-vert_mais_proximo (mundo e local pai)
\t\tvar closest_wp := Vector3.ZERO
\t\tfor surf1 in patch_orig["surfs"]:
\t\t\tvar verts1: PackedVector3Array = surf1["arrays"][Mesh.ARRAY_VERTEX]
\t\t\tfor vi1 in verts1.size():
\t\t\t\tvar wp1: Vector3 = gt * verts1[vi1]
\t\t\t\tif wp1.distance_to(anchor) <= best_d + 0.000001:
\t\t\t\t\tclosest_wp = wp1
\t\tvar reanc_vec: Vector3 = anchor - closest_wp
\t\tpatch_stats["closest_vert_mm"] = [closest_wp.x * 1000, closest_wp.y * 1000, closest_wp.z * 1000]
\t\tpatch_stats["reancora_vec_mm"] = [reanc_vec.x * 1000, reanc_vec.y * 1000, reanc_vec.z * 1000]
\t\tvar parent_node: Node3D = mi.get_parent() as Node3D
\t\tif parent_node != null:
\t\t\tvar lv: Vector3 = parent_node.global_transform.basis.inverse() * reanc_vec
\t\t\tpatch_stats["reancora_vec_parent_local_mm"] = [lv.x * 1000, lv.y * 1000, lv.z * 1000]
\t\tpatch_stats["reancora_diag_simulada"] = patch_reanchor and diag == "diagT"''')
rep('''\t\t\t\tvar wp_orig: Vector3 = wp
\t\t\t\tcentroid += wp''',
'''\t\t\t\tif patch_reanchor and diag == "diagT":
\t\t\t\t\twp += reanc_vec
\t\t\t\tvar wp_orig: Vector3 = wp
\t\t\t\tcentroid += wp''')
rep('''\t\t\tentry["state_" + tag] = state
\t\t\tentry["clearance_" + tag + "_mm"] = clr''',
'''\t\t\tentry["state_" + tag] = state
\t\t\tentry["clearance_" + tag + "_mm"] = clr
\t\tvar u_pt: float = shaft_len_mm * float(pts[i][1]) if pts[i][0] == "shaft" else shaft_len_mm + float(bend_info.get("distal_len_mm", 0.0)) * float(pts[i][1])
\t\tvar r_loc_pt: float = _v15_r_local(bins, u_pt, r_med)
\t\tvar clr_loc: float = gap_k * r_loc_pt * _v13_profile(clampf(s2, -10.0, V13_DEPTH_MM)) - radial2 - r_loc_pt
\t\tvar state_loc := "dentro_canal_sem_clip" if clr_loc >= 0.0 else "cruza_parede_canal"
\t\tif s_axis < -10.0:
\t\t\tstate_loc = "fora_da_boca"
\t\telif s2 > V13_DEPTH_MM:
\t\t\tstate_loc = "alem_da_capacidade"
\t\tentry["u_mm"] = u_pt
\t\tentry["r_local_mm"] = r_loc_pt
\t\tentry["clearance_local_mm"] = clr_loc
\t\tentry["state_local"] = state_loc''')
p.write_text(s)
print("patch ok linhas", s.count("\n"))
