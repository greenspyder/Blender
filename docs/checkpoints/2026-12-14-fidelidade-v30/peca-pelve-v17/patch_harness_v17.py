#!/usr/bin/env python3
"""Patch harness v16->v17 com asserts (registro reproduzivel).
1) bend_w proporcional ao dot eixo/inward (ride k0/k2 dot~0,04 nao curva
   0,45 cheio; amazon dot>0,5 inalterado; ass dot<0 reto inalterado).
2) bend por centroide de bin de s skinado (u por y raw aposentado no
   bend/metrica; centroide real medido no mundo skinado calibrado).
3) writeback calibrado por vert (predito x delta), sem fator magico x3.
4) r_local por bin de s: p95 radial ao centroide do bin (mundo skinado).
"""
import pathlib
p = pathlib.Path(__file__).parent / "game/tools_proto17/harness.gd"
s = p.read_text()
def rep(old, new, n=1):
    global s
    assert s.count(old) == n, (old[:80], s.count(old))
    s = s.replace(old, new)

rep("""	# v17: capacidade170 + perfil sem taper onde ocupa + R envelope bojo
	# + bend cap25/minimax0,67/glande-tan25 + metrica verts skinados.
	# Dose fina alpha/gap so comparacao pos-caminho, NAO decidida.""",
"""	# v17: bend_w proporcional dot eixo/inward (ride k0/k2 fecha sem
	# regredir amazon/ass) + bend por centroide de bin de s skinado +
	# writeback calibrado sem x3 + r_local p95 radial ao centroide.
	# Skinning CPU calibrado contra render (bbox NDC probe, RELATORIO).
	# Dose fina alpha/gap so comparacao, NAO decidida (decisao Lucas).""")

# helper bend_w + 3 usos
rep("func _v13_smooth(a: float, b: float, x: float) -> float:",
"""func _v17_bend_w(axis: Vector3, inward: Vector3) -> float:
	# v17: curva so proporcional ao alinhamento eixo/inward. Ride k0/k2
	# dot~0,04 (spine perpendicular nao e direcao do canal) -> quase reto
	# como ride k1 dot<0 (4/4); amazon dot 0,67-0,81 -> 0,45 cheio
	# inalterado; ass dot<0 -> 0 inalterado. Estrutural, nao dose.
	return 0.45 * clampf(axis.dot(inward) / 0.5, 0.0, 1.0)

func _v13_smooth(a: float, b: float, x: float) -> float:""")
rep("\tvar bend_w := 0.45 if axis_inward_dot > 0.0 else 0.0 # v17 idem canal",
    "\tvar bend_w := _v17_bend_w(axis, inward) # v17 proporcional ao dot")
rep("\tvar bend_w := 0.45 if axis.dot(inward) > 0.0 else 0.0 # v17 curva centerline menor: radial corda cai",
    "\tvar bend_w := _v17_bend_w(axis, inward) # v17 proporcional ao dot", n=2)

# substitui _v17_bend inteiro (ultima funcao do arquivo)
idx = s.index("func _v17_bend(")
head = s[:idx]
new_bend = '''func _v17_bend(stage, piece_orig: Dictionary, alpha: float, align_info: Dictionary, gap_k: float = 1.185) -> Dictionary:
	# v17: centroide/u/writeback calibrados contra o render.
	# - u por y raw aposentado: bin por s do vert SKINADO (mundo) vs
	#   centerline; centroide do bin medido no mundo skinado.
	# - delta do bin = componente radial (centro(s)-centroide), cap25,
	#   suavizado entre bins, fade entrada s-10..15 / fundo 155..180.
	# - writeback calibrado por vert: local = dom_basis^-1 * delta,
	#   reescalado p/ predito (soma w*basis_j*local) projetar = delta.
	#   Sem fator magico x3 (v16 inflava render+metrica ~3x o delta).
	# - r_local(bin) = p95 da distancia radial ao centroide do bin
	#   (mundo skinado), nao secao raw x/z x escala.
	# Skinning CPU = render: bbox NDC CPU x print so-peca confere
	# ~0,006 NDC (probe v17, run_probe3.log). Metrica honesta.
	var info := {"alpha": alpha, "bins": [], "verts_deformados": 0, "max_delta_mm": 0.0}
	if stage._penis_skeleton == null or piece_orig.is_empty():
		return info
	var skel: Skeleton3D = stage._penis_skeleton
	var root_w := bone_world(skel, "DEF-Bone")
	var tip_w := bone_world(skel, "DEF-Bone.002")
	var end_w := bone_world(skel, "DEF-Bone.001")
	var anchor: Vector3 = stage.piece_anchor_world()
	var axis: Vector3 = (tip_w - root_w).normalized()
	var shaft_mm: float = root_w.distance_to(tip_w) * 1000.0
	var distal_mm: float = tip_w.distance_to(end_w) * 1000.0
	var s_tip: float = (tip_w - anchor).dot(axis) * 1000.0
	info["shaft_len_mm"] = shaft_mm
	info["distal_len_mm"] = distal_mm
	info["s_tip_mm"] = s_tip
	var mi: MeshInstance3D = piece_orig["mi"]
	var spine_w := bone_world(stage._skeleton, "DEF-spine")
	var inward: Vector3 = (spine_w - anchor).normalized() if spine_w != Vector3.INF else axis
	var bend_w := _v17_bend_w(axis, inward)
	info["bend_w"] = bend_w
	info["axis_inward_dot"] = axis.dot(inward)
	var samples := _v13_centerline(anchor, axis, inward, bend_w)
	var skin_mats: Array = []
	for bi in mi.skin.get_bind_count():
		var bname := mi.skin.get_bind_name(bi)
		var bidx := skel.find_bone(bname) if bname != "" else -1
		if bidx >= 0:
			skin_mats.append(skel.global_transform * skel.get_bone_global_pose(bidx) * mi.skin.get_bind_pose(bi))
		else:
			skin_mats.append(Transform3D.IDENTITY)
	# passe 1: verts skinados pre-bend, s/radial, bins de s
	var per_surf: Array = []
	var sbins := {}
	for sf in piece_orig["surfs"].size():
		var arrays: Array = piece_orig["surfs"][sf]["arrays"]
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var bones_arr: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
		var weights_arr: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
		var per := bones_arr.size() / maxi(verts.size(), 1)
		var recs: Array = []
		for vi in verts.size():
			var dom := _dom_bone_name(mi, bones_arr, weights_arr, vi, per)
			if dom == "balls.bone" or dom == "":
				recs.append({})
				continue
			var wp := Vector3.ZERO
			var dom_bind := -1
			var best_w := -1.0
			for j in per:
				var bj: int = bones_arr[vi * per + j]
				var wj: float = weights_arr[vi * per + j]
				if bj >= 0 and bj < skin_mats.size() and wj > 0.0:
					wp += ((skin_mats[bj] as Transform3D) * verts[vi]) * wj
				if wj > best_w:
					best_w = wj
					dom_bind = bj
			var near_v := _v13_nearest(samples, wp)
			var s_v: float = near_v["s_mm"]
			recs.append({"wp": wp, "s": s_v, "dom": dom, "dom_bind": dom_bind, "surf": sf})
			var bk := int(floor(s_v / 10.0))
			if not sbins.has(bk):
				sbins[bk] = {"n": 0, "sum": Vector3.ZERO, "pts": []}
			sbins[bk]["n"] = int(sbins[bk]["n"]) + 1
			sbins[bk]["sum"] = (sbins[bk]["sum"] as Vector3) + wp
			(sbins[bk]["pts"] as Array).append(wp)
		per_surf.append(recs)
	# bins: centroide, r_local p95 radial ao centroide, delta radial cap25
	var bin_keys: Array = sbins.keys()
	bin_keys.sort()
	var bin_delta := {}
	var bins: Array = []
	for bk in bin_keys:
		var b: Dictionary = sbins[bk]
		var cen: Vector3 = (b["sum"] as Vector3) / float(b["n"])
		var s_cen := float(bk) * 10.0 + 5.0
		var center: Vector3 = _v17_center_at(samples, s_cen)
		var tan_c: Vector3 = (_v13_nearest(samples, center)["tan"] as Vector3).normalized()
		var rads: Array = []
		for wp2 in b["pts"]:
			var rel: Vector3 = wp2 - cen
			rads.append((rel - tan_c * rel.dot(tan_c)).length() * 1000.0)
		rads.sort()
		var r_p95: float = rads[mini(rads.size() - 1, int(ceil(0.95 * rads.size())) - 1)]
		var r_med: float = rads[rads.size() / 2]
		var dvec: Vector3 = center - cen
		dvec = dvec - tan_c * dvec.dot(tan_c)
		if dvec.length() > 0.025:
			dvec = dvec.normalized() * 0.025
		bin_delta[bk] = {"delta": dvec, "centroid": cen, "s": s_cen,
			"centroid_radial_mm": float(_v13_nearest(samples, cen)["radial_mm"])}
		if int(b["n"]) >= 8:
			# u compativel com _v17_R/canal: u = shaft + (s - s_tip)
			bins.append([shaft_mm + (s_cen - s_tip), r_p95, r_med, int(b["n"]), s_cen])
	# suaviza delta entre bins vizinhos (0,25/0,5/0,25)
	var smooth_delta := {}
	for bk in bin_keys:
		var acc: Vector3 = (bin_delta[bk]["delta"] as Vector3) * 0.5
		var wsum := 0.5
		for dk in [-1, 1]:
			if bin_delta.has(bk + dk):
				acc += (bin_delta[bk + dk]["delta"] as Vector3) * 0.25
				wsum += 0.25
		smooth_delta[bk] = acc / wsum
	info["bins"] = bins
	var rmax := 0.0
	var umax := 0.0
	for bn in bins:
		if float(bn[1]) > rmax:
			rmax = float(bn[1])
			umax = float(bn[0])
	info["r_local_max_mm"] = rmax
	info["r_local_max_u_mm"] = umax
	info["bin_centroids"] = []
	for bk in bin_keys:
		info["bin_centroids"].append({"s_mm": float(bk) * 10.0 + 5.0, "n": int(sbins[bk]["n"]),
			"centroid_radial_mm": float(bin_delta[bk]["centroid_radial_mm"]),
			"delta_mm": (smooth_delta[bk] as Vector3).length() * 1000.0})
	# passe 2: writeback calibrado
	var wb_factors: Array = []
	var new_mesh := ArrayMesh.new()
	for sf in piece_orig["surfs"].size():
		var arrays: Array = (piece_orig["surfs"][sf]["arrays"] as Array).duplicate()
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var bones_arr: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
		var weights_arr: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
		var per := bones_arr.size() / maxi(verts.size(), 1)
		var out := PackedVector3Array()
		out.resize(verts.size())
		for vi in verts.size():
			out[vi] = verts[vi]
			var rec: Dictionary = per_surf[sf][vi]
			if rec.is_empty() or alpha <= 0.001:
				continue
			var s_v: float = rec["s"]
			var bk := int(floor(s_v / 10.0))
			if not smooth_delta.has(bk):
				continue
			var w_in: float = _v13_smooth(-10.0, 15.0, s_v)
			var w_cap: float = 1.0 - _v13_smooth(155.0, 180.0, s_v)
			var delta: Vector3 = (smooth_delta[bk] as Vector3) * alpha * w_in * w_cap
			if delta.length() < 0.00001:
				continue
			var dom_bind: int = rec["dom_bind"]
			if dom_bind < 0 or dom_bind >= skin_mats.size():
				continue
			var local_disp: Vector3 = (skin_mats[dom_bind] as Transform3D).basis.inverse() * delta
			var pred := Vector3.ZERO
			for j in per:
				var bj: int = bones_arr[vi * per + j]
				var wj: float = weights_arr[vi * per + j]
				if bj >= 0 and bj < skin_mats.size() and wj > 0.0:
					pred += ((skin_mats[bj] as Transform3D).basis * local_disp) * wj
			var denom: float = pred.dot(delta)
			var fator := 1.0
			if denom > 1e-9:
				fator = delta.length_squared() / denom
				local_disp *= fator
			wb_factors.append(fator)
			out[vi] = verts[vi] + local_disp
			info["verts_deformados"] = int(info["verts_deformados"]) + 1
			info["max_delta_mm"] = maxf(float(info["max_delta_mm"]), delta.length() * 1000.0)
		arrays[Mesh.ARRAY_VERTEX] = out
		new_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		if piece_orig["surfs"][sf]["mat"] != null:
			new_mesh.surface_set_material(new_mesh.get_surface_count() - 1, piece_orig["surfs"][sf]["mat"])
	mi.mesh = new_mesh
	for sf in piece_orig["surfs"].size():
		if piece_orig["surfs"][sf]["override"] != null:
			mi.set_surface_override_material(sf, piece_orig["surfs"][sf]["override"])
	if not wb_factors.is_empty():
		wb_factors.sort()
		info["writeback_fator_med"] = float(wb_factors[wb_factors.size() / 2])
		info["writeback_fator_p5"] = float(wb_factors[int(0.05 * wb_factors.size())])
		info["writeback_fator_p95"] = float(wb_factors[mini(wb_factors.size() - 1, int(0.95 * wb_factors.size()))])
	# metrica de verts pos-bend (skinada, calibrada vs render no probe)
	var vm := {"distal": {"n": 0, "dentro": 0, "cruza": 0, "fora": 0, "alem": 0, "min_clear_mm": 999.0},
		"haste": {"n": 0, "dentro": 0, "cruza": 0, "fora": 0, "alem": 0, "min_clear_mm": 999.0}}
	var vbins := {}
	var s_max := -999.0
	var glande_s_max := -999.0
	for sf2 in piece_orig["surfs"].size():
		var arrays2: Array = piece_orig["surfs"][sf2]["arrays"]
		var out_verts: PackedVector3Array = new_mesh.surface_get_arrays(sf2)[Mesh.ARRAY_VERTEX]
		var bones2: PackedInt32Array = arrays2[Mesh.ARRAY_BONES]
		var weights2: PackedFloat32Array = arrays2[Mesh.ARRAY_WEIGHTS]
		var per2 := bones2.size() / maxi(out_verts.size(), 1)
		for vi2 in out_verts.size():
			var dom2 := _dom_bone_name(mi, bones2, weights2, vi2, per2)
			if dom2 == "balls.bone" or dom2 == "":
				continue
			var wp2 := Vector3.ZERO
			for j2 in per2:
				var bj2: int = bones2[vi2 * per2 + j2]
				var wj2: float = weights2[vi2 * per2 + j2]
				if bj2 >= 0 and bj2 < skin_mats.size() and wj2 > 0.0:
					wp2 += ((skin_mats[bj2] as Transform3D) * out_verts[vi2]) * wj2
			var near_v := _v13_nearest(samples, wp2)
			var s_v: float = near_v["s_mm"]
			var radial_v: float = near_v["radial_mm"]
			var clear_v: float = _v17_R(s_v, gap_k, bins, shaft_mm, s_tip, 16.0) - radial_v
			var s_axis_v: float = (wp2 - anchor).dot(axis) * 1000.0
			var seg_v := "haste" if s_v < s_tip else "distal"
			var st_v := "dentro"
			if s_axis_v < -10.0:
				st_v = "fora"
			elif s_v > V13_DEPTH_MM:
				st_v = "alem"
			elif clear_v < 0.0:
				st_v = "cruza"
			vm[seg_v]["n"] = int(vm[seg_v]["n"]) + 1
			vm[seg_v][st_v] = int(vm[seg_v][st_v]) + 1
			if st_v in ["dentro", "cruza"]:
				vm[seg_v]["min_clear_mm"] = minf(float(vm[seg_v]["min_clear_mm"]), clear_v)
			if seg_v == "distal":
				s_max = maxf(s_max, s_v)
			if sf2 == 1:
				glande_s_max = maxf(glande_s_max, s_v)
			var bk := int(floor(s_v / 10.0))
			if not vbins.has(bk):
				vbins[bk] = {"n": 0, "dentro": 0, "sum": Vector3.ZERO, "radials": [], "min_clear_mm": 999.0}
			vbins[bk]["n"] = int(vbins[bk]["n"]) + 1
			if st_v == "dentro":
				vbins[bk]["dentro"] = int(vbins[bk]["dentro"]) + 1
			vbins[bk]["sum"] = (vbins[bk]["sum"] as Vector3) + wp2
			(vbins[bk]["radials"] as Array).append(radial_v)
			if st_v in ["dentro", "cruza"]:
				vbins[bk]["min_clear_mm"] = minf(float(vbins[bk]["min_clear_mm"]), clear_v)
	var vbin_list: Array = []
	var bk_keys: Array = vbins.keys()
	bk_keys.sort()
	for bk2 in bk_keys:
		var vb: Dictionary = vbins[bk2]
		var cen_v: Vector3 = (vb["sum"] as Vector3) / float(vb["n"])
		var rads: Array = vb["radials"]
		rads.sort()
		vbin_list.append({"u_mm": shaft_mm + (float(bk2) * 10.0 + 5.0 - s_tip),
			"s_mm": float(bk2) * 10.0 + 5.0, "n": vb["n"], "dentro": vb["dentro"],
			"centroid_radial_mm": float(_v13_nearest(samples, cen_v)["radial_mm"]),
			"centroid_s_mm": float(_v13_nearest(samples, cen_v)["s_mm"]),
			"p95_radial_mm": float(rads[mini(rads.size() - 1, int(ceil(0.95 * rads.size())) - 1)]),
			"min_clear_mm": vb["min_clear_mm"]})
	info["vert_metric"] = vm
	info["vert_bins"] = vbin_list
	info["glande_s_max_mm"] = glande_s_max
	info["distal_s_max_mm"] = s_max
	info["depth_mm"] = V13_DEPTH_MM
	return info
'''
s = head + new_bend
p.write_text(s)
print("patch ok", len(s.splitlines()), "linhas")
