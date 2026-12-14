extends RefCounted
## Suítes auxiliares: autoteste do detector, detalhe pequeno, legibilidade de partes,
## round-trip glTF (export/import pelo próprio Godot).

const MX = preload("res://lib/mx.gd")
const SPEC = preload("res://lib/spec.gd")
const REF = preload("res://lib/ref.gd")
const RIG = preload("res://lib/rig.gd")
const MET = preload("res://lib/metrics.gd")
const RAS = preload("res://lib/raster.gd")
const SUITE = preload("res://lib/suite.gd")


static func _quantize(pos: PackedVector3Array, bbox_m: float, levels: int) -> PackedVector3Array:
	var step := bbox_m / float(levels - 1)
	var lo := -0.5 * bbox_m
	var out := PackedVector3Array()
	out.resize(pos.size())
	for i in pos.size():
		var p := pos[i]
		out[i] = Vector3(lo + round((p.x - lo) / step) * step,
			lo + round((p.y - lo) / step) * step,
			lo + round((p.z - lo) / step) * step)
	return out


# ============================================================ autoteste do detector
static func detector_selftest(C: Dictionary) -> Array:
	var knee: Dictionary = SUITE.specimens()[0]
	var cfg := SUITE.topo_cfg(knee, "gt")
	cfg["zones"] = [[0.12, 0.28, 0.0012]]
	var spec := SPEC.build(cfg)
	var pose := {"theta": deg_to_rad(90.0), "alpha": 0.0, "tau": 0.0}
	var clean: PackedVector3Array = REF.evaluate(spec, pose)["pos"]
	var idx: PackedInt32Array = spec["idx"]
	var vn := MET.vertex_normals(clean, idx)
	var sarr: PackedFloat32Array = spec["s"]
	var sig := float(C["detector"]["vinco_sigma_mm"]) / 1000.0
	var Rr: Dictionary = C["render"]
	var N: int = int(Rr["N"])
	var win: int = int(Rr["janela_px"])
	var cap: float = Rr["cap_silhueta_m"]
	var thr_d := float(Rr["prof_janela_max_mm"]) / 1000.0
	var thr_n := float(Rr["normal_janela_max_deg"])
	var rows: Array = []
	var cases: Array = [["limpo_q16", 0.0]]
	for dmm in C["detector"]["vinco_profundidades_mm"]:
		cases.append(["vinco_%smm" % str(dmm), float(dmm) / 1000.0])
	for view in ["frente", "lado"]:
		var vb := RAS.view_basis(view)
		var fr := RAS.frame_for([clean], vb, 0.08)
		var Rc := RAS.render(clean, idx, PackedInt32Array(), vb, fr, N, MET.vertex_normals(clean, idx))
		for cs in cases:
			var test: PackedVector3Array
			if float(cs[1]) == 0.0:
				test = _quantize(clean, float(C["detalhe"]["bbox_personagem_m"]), 65536)
			else:
				test = clean.duplicate()
				for i in test.size():
					var ds := sarr[i] - 0.20
					test[i] -= vn[i] * float(cs[1]) * exp(-ds * ds / (2.0 * sig * sig))
			var Rt := RAS.render(test, idx, PackedInt32Array(), vb, fr, N, MET.vertex_normals(test, idx))
			var cmp := RAS.compare(Rt, Rc, win, cap)
			var flag_win: bool = float(cmp["depth_win_max"]) > thr_d or float(cmp["nrm_win_max"]) > thr_n
			var flag_mean: bool = float(cmp["depth_mean"]) > thr_d or float(cmp["nrm_mean"]) > thr_n
			var flag_p95: bool = float(cmp["depth_p95"]) > thr_d or float(cmp["nrm_p95"]) > thr_n
			rows.append({"vista": view, "caso": cs[0], "prof_mm": float(cs[1]) * 1000.0,
				"px_mm": float(Rc["px_m"]) * 1000.0,
				"depth_mean_mm": float(cmp["depth_mean"]) * 1000.0, "depth_p95_mm": float(cmp["depth_p95"]) * 1000.0,
				"depth_win_mm": float(cmp["depth_win_max"]) * 1000.0,
				"nrm_mean": cmp["nrm_mean"], "nrm_p95": cmp["nrm_p95"], "nrm_win": cmp["nrm_win_max"],
				"reprova_janela": flag_win, "reprova_media": flag_mean, "reprova_p95": flag_p95})
	return rows


static func detector_verdict(rows: Array, C: Dictionary) -> Dictionary:
	var req := float(C["detector"]["exigido_detectar_mm"])
	var clean_ok := true
	var req_ok := false
	var min_det := INF
	var mean_caught := false
	for r in rows:
		if String(r["caso"]) == "limpo_q16":
			if r["reprova_janela"]:
				clean_ok = false
		else:
			if r["reprova_janela"]:
				min_det = minf(min_det, float(r["prof_mm"]))
				if absf(float(r["prof_mm"]) - req) < 1e-6:
					req_ok = true
			if absf(float(r["prof_mm"]) - req) < 1e-6 and (r["reprova_media"] or r["reprova_p95"]):
				mean_caught = true
	return {"valido": clean_ok and req_ok, "limpo_nao_reprova": clean_ok, "detecta_exigido": req_ok,
		"menor_detectado_mm": min_det if min_det < INF else -1.0,
		"media_ou_p95_pegaria_exigido": mean_caught}


# ============================================================ detalhe pequeno
static func _patch(e: float, sig: float, h: float, half: float) -> Dictionary:
	var n := int(round(2.0 * half / e)) + 1
	var pos := PackedVector3Array()
	# centro do detalhe no MEIO entre vértices (pior caso de amostragem)
	var x0: float = -half + (floor(half / e) + 0.5) * e
	var y0: float = x0
	for j in n:
		for i in n:
			var x := -half + float(i) * e
			var y := -half + float(j) * e
			var r2: float = (x - x0) * (x - x0) + (y - y0) * (y - y0)
			pos.append(Vector3(x, y, h * exp(-r2 / (2.0 * sig * sig))))
	var idx := PackedInt32Array()
	for j in n - 1:
		for i in n - 1:
			var v00 := j * n + i
			var v10 := j * n + i + 1
			var v01 := (j + 1) * n + i
			var v11 := (j + 1) * n + i + 1
			idx.append(v00); idx.append(v10); idx.append(v01)
			idx.append(v10); idx.append(v11); idx.append(v01)
	return {"pos": pos, "idx": idx, "n": n}


static func _max_z(pos: PackedVector3Array) -> float:
	var m := -INF
	for p in pos:
		m = maxf(m, p.z)
	return m


static func detail_suite(C: Dictionary) -> Dictionary:
	var D: Dictionary = C["detalhe"]
	var h := float(D["altura_mm"]) / 1000.0
	var bbox: float = D["bbox_personagem_m"]
	var half := 0.03
	var rows: Array = []
	var lod_rows: Array = []
	var L := Vector3(1, 0, 1).normalized()
	var flat_shade := Vector3(0, 0, 1).dot(L)
	for sg in D["sigmas_mm"]:
		var sig := float(sg) / 1000.0
		for em in D["arestas_mm"]:
			var e := float(em) / 1000.0
			var P := _patch(e, sig, h, half)
			var pos: PackedVector3Array = P["pos"]
			var idx: PackedInt32Array = P["idx"]
			var tess_ret := _max_z(pos) / h
			var q16 := _quantize(pos, bbox, 65536)
			var q8 := _quantize(pos, bbox, 256)
			var q16_ret := (_max_z(q16) - _max_z(_quantize(PackedVector3Array([Vector3(0, 0, 0)]), bbox, 65536))) / h
			var q8_ret := (_max_z(q8) - _max_z(_quantize(PackedVector3Array([Vector3(0, 0, 0)]), bbox, 256))) / h
			# LOD automático do Godot (meshoptimizer) via ImporterMesh
			var vn := MET.vertex_normals(pos, idx)
			var im := ImporterMesh.new()
			var arr: Array = []
			arr.resize(Mesh.ARRAY_MAX)
			arr[Mesh.ARRAY_VERTEX] = pos
			arr[Mesh.ARRAY_NORMAL] = vn
			arr[Mesh.ARRAY_INDEX] = idx
			im.add_surface(Mesh.PRIMITIVE_TRIANGLES, arr)
			im.call("generate_lods", 25.0, 60.0, [])
			var nl: int = im.get_surface_lod_count(0)
			for l in nl:
				var li: PackedInt32Array = im.get_surface_lod_indices(0, l)
				var used := -INF
				for k in li:
					used = maxf(used, pos[k].z)
				lod_rows.append({"sigma_mm": sg, "aresta_mm": em, "lod": l, "tris": li.size() / 3,
					"lod_size": im.get_surface_lod_size(0, l), "retencao": used / h})
			# render com sombreamento suave
			for pxm in D["pixels_mm"]:
				var px := float(pxm) / 1000.0
				var N := maxi(4, int(round(2.0 * half / px)))
				var vb := RAS.view_basis("frente")
				var R := RAS.render(q16, idx, PackedInt32Array(), vb, {"c": Vector2.ZERO, "half": half}, N, MET.vertex_normals(q16, idx))
				var nrm: PackedVector3Array = R["nrm"]
				var depth: PackedFloat32Array = R["depth"]
				var cnt := 0
				var cmax := 0.0
				for k in nrm.size():
					if depth[k] <= RAS.EMPTY * 0.5:
						continue
					var c := absf(maxf(0.0, nrm[k].dot(L)) - flat_shade)
					cmax = maxf(cmax, c)
					if c >= float(D["contraste_min"]):
						cnt += 1
				var reads: bool = cnt >= int(D["area_min_px"]) and q16_ret >= float(D["retencao_altura_min"])
				rows.append({"sigma_mm": sg, "aresta_mm": em, "pixel_mm": pxm, "verts": pos.size(),
					"ret_tess": tess_ret, "ret_q16": q16_ret, "ret_q8": q8_ret,
					"px_contraste": cnt, "contraste_max": cmax, "le": reads})
	return {"rows": rows, "lods": lod_rows}


# ============================================================ legibilidade de partes
static func _sphere(c: Vector3, r: float, nu: int, nv: int, part: int, base: int) -> Dictionary:
	var pos := PackedVector3Array()
	var idx := PackedInt32Array()
	var parts := PackedInt32Array()
	for j in nv + 1:
		var th := PI * float(j) / float(nv)
		for i in nu:
			var ph := TAU * float(i) / float(nu)
			pos.append(c + Vector3(sin(th) * cos(ph), cos(th), sin(th) * sin(ph)) * r)
	for j in nv:
		for i in nu:
			var i1 := (i + 1) % nu
			var a := base + j * nu + i
			var b := base + j * nu + i1
			var cc := base + (j + 1) * nu + i
			var d := base + (j + 1) * nu + i1
			idx.append(a); idx.append(cc); idx.append(b)
			idx.append(b); idx.append(cc); idx.append(d)
			parts.append(part); parts.append(part)
	return {"pos": pos, "idx": idx, "parts": parts}


static func _cyl(c: Vector3, r: float, hgt: float, nu: int, part: int, base: int) -> Dictionary:
	var pos := PackedVector3Array()
	var idx := PackedInt32Array()
	var parts := PackedInt32Array()
	for j in 2:
		for i in nu:
			var ph := TAU * float(i) / float(nu)
			pos.append(c + Vector3(cos(ph) * r, (float(j) - 0.5) * hgt, sin(ph) * r))
	for i in nu:
		var i1 := (i + 1) % nu
		idx.append(base + i); idx.append(base + nu + i); idx.append(base + i1)
		idx.append(base + i1); idx.append(base + nu + i); idx.append(base + nu + i1)
		parts.append(part); parts.append(part)
	return {"pos": pos, "idx": idx, "parts": parts}


static func legibility_suite(C: Dictionary) -> Array:
	var Lg: Dictionary = C["legibilidade"]
	var rows: Array = []
	var N := 256
	var vb := RAS.view_basis("frente")
	var L := Vector3(-0.4, 0.6, 0.7).normalized()
	var hand_dir := Vector3(0.3, -0.45, 1.0).normalized()
	for gap in [-0.02, 0.0, 0.005, 0.02]:
		for armx in [0.10, 0.16, 0.22]:
			var pos := PackedVector3Array()
			var idx := PackedInt32Array()
			var parts := PackedInt32Array()
			var hc := hand_dir * (0.15 + float(gap) + 0.045)
			var g0 := _sphere(Vector3.ZERO, 0.15, 48, 24, 0, pos.size())
			pos.append_array(g0["pos"]); idx.append_array(g0["idx"]); parts.append_array(g0["parts"])
			var g1 := _sphere(hc, 0.045, 24, 12, 1, pos.size())
			pos.append_array(g1["pos"]); idx.append_array(g1["idx"]); parts.append_array(g1["parts"])
			var g2 := _cyl(Vector3(float(armx), -0.02, -0.06), 0.035, 0.36, 24, 2, pos.size())
			pos.append_array(g2["pos"]); idx.append_array(g2["idx"]); parts.append_array(g2["parts"])
			var fr := {"c": Vector2(0.03, 0.0), "half": 0.24}
			var R := RAS.render(pos, idx, parts, vb, fr, N, MET.vertex_normals(pos, idx))
			var pid: PackedInt32Array = R["pid"]
			var depth: PackedFloat32Array = R["depth"]
			var nrm: PackedVector3Array = R["nrm"]
			var row := {"gap_mm": float(gap) * 1000.0, "braco_x_mm": float(armx) * 1000.0}
			for part in [1, 2]:
				# render isolado da parte para saber a área total projetada
				var gi: Dictionary
				if part == 1:
					gi = _sphere(hc, 0.045, 24, 12, 1, 0)
				else:
					gi = _cyl(Vector3(float(armx), -0.02, -0.06), 0.035, 0.36, 24, 2, 0)
				var Ri := RAS.render(gi["pos"], gi["idx"], gi["parts"], vb, fr, N)
				var tot := 0
				for v in (Ri["pid"] as PackedInt32Array):
					if v == part:
						tot += 1
				var vis := 0
				var border := 0
				var border_ok := 0
				for y in range(1, N - 1):
					for x in range(1, N - 1):
						var k := y * N + x
						if pid[k] != part:
							continue
						vis += 1
						var is_border := false
						var ok := false
						for nb in [k - 1, k + 1, k - N, k + N]:
							if pid[nb] != part and pid[nb] >= 0:
								is_border = true
								var s0 := clampf(nrm[k].dot(L), 0.0, 1.0)
								var s1 := clampf(nrm[nb].dot(L), 0.0, 1.0)
								if absf(s0 - s1) >= float(Lg["contraste_borda_min"]) or absf(depth[k] - depth[nb]) * 1000.0 >= float(Lg["degrau_prof_min_mm"]):
									ok = true
						if is_border:
							border += 1
							if ok:
								border_ok += 1
				var vr := float(vis) / float(maxi(tot, 1))
				var br := float(border_ok) / float(maxi(border, 1)) if border > 0 else 1.0
				var nm := "mao" if part == 1 else "braco"
				row[nm + "_visivel"] = vr
				row[nm + "_borda_legivel"] = br
				row[nm + "_le"] = vr >= float(Lg["visivel_min"]) and br >= float(Lg["borda_legivel_min"])
			rows.append(row)
	return rows


# ============================================================ round-trip glTF
static func gltf_roundtrip(vp: Dictionary, out_path: String, C: Dictionary) -> Dictionary:
	var spec: Dictionary = vp["spec"]
	var W: Dictionary = vp["W"]
	var pos: PackedVector3Array = spec["pos"]
	var idx: PackedInt32Array = spec["idx"]
	var deltas: Array = vp["deltas"]
	var nb: int = int(W["nbones"])
	var res := {"executado": false}
	var root := Node3D.new()
	root.name = "Raiz"
	var skel := Skeleton3D.new()
	skel.name = "Esqueleto"
	root.add_child(skel)
	skel.owner = root
	var names: Array = []
	for b in nb:
		var nm := "osso_%d" % b
		names.append(nm)
		skel.add_bone(nm)
		skel.set_bone_rest(b, Transform3D())
	for b in range(1, nb):
		skel.set_bone_parent(b, 0)
	var vn := MET.vertex_normals(pos, idx)
	var mesh := ArrayMesh.new()
	mesh.blend_shape_mode = Mesh.BLEND_SHAPE_MODE_RELATIVE
	for k in deltas.size():
		mesh.add_blend_shape("corretivo_%d" % k)
	var arr: Array = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = pos
	arr[Mesh.ARRAY_NORMAL] = vn
	arr[Mesh.ARRAY_INDEX] = idx
	arr[Mesh.ARRAY_BONES] = W["bi"]
	arr[Mesh.ARRAY_WEIGHTS] = W["bw"]
	var blends: Array[Array] = []
	for k in deltas.size():
		var dk: PackedVector3Array = deltas[k]
		var bp := PackedVector3Array()
		bp.resize(pos.size())
		for i in pos.size():
			bp[i] = pos[i] + dk[i]   # Godot (modo relativo) recebe alvos absolutos
		var ba: Array = []
		ba.resize(Mesh.ARRAY_MAX)
		ba[Mesh.ARRAY_VERTEX] = bp
		ba[Mesh.ARRAY_NORMAL] = vn
		blends.append(ba)
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, blends)
	var mi := MeshInstance3D.new()
	mi.name = "Malha"
	mi.mesh = mesh
	skel.add_child(mi)
	mi.owner = root
	var sk := Skin.new()
	for b in nb:
		sk.add_named_bind(names[b], Transform3D())
	mi.skin = sk
	mi.skeleton = NodePath("..")
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	var err := doc.append_from_scene(root, st)
	if err != OK:
		res["erro"] = "append_from_scene=%d" % err
		root.free()
		return res
	err = doc.write_to_filesystem(st, out_path)
	root.free()
	if err != OK:
		res["erro"] = "write_to_filesystem=%d" % err
		return res
	var doc2 := GLTFDocument.new()
	var st2 := GLTFState.new()
	err = doc2.append_from_file(out_path, st2)
	if err != OK:
		res["erro"] = "append_from_file=%d" % err
		return res
	var scene := doc2.generate_scene(st2)
	var found: MeshInstance3D = _find_mesh(scene)
	if found == null or found.mesh == null:
		res["erro"] = "sem MeshInstance3D importado"
		if scene:
			scene.free()
		return res
	var m2: Mesh = found.mesh
	var a2: Array = m2.surface_get_arrays(0)
	var p2: PackedVector3Array = a2[Mesh.ARRAY_VERTEX]
	var w2: PackedFloat32Array = a2[Mesh.ARRAY_WEIGHTS] if a2[Mesh.ARRAY_WEIGHTS] != null else PackedFloat32Array()
	var bs2: Array = m2.surface_get_blend_shape_arrays(0)
	var skel2 := _find_skel(scene)
	res["executado"] = true
	res["ossos_original"] = nb
	res["ossos_importado"] = skel2.get_bone_count() if skel2 else -1
	res["verts_original"] = pos.size()
	res["verts_importado"] = p2.size()
	res["blend_shapes_original"] = deltas.size()
	res["blend_shapes_importado"] = bs2.size()
	# correspondência por posição (hash espacial 1 mm)
	var grid := {}
	for j in p2.size():
		var key := Vector3i(floori(p2[j].x * 1000.0), floori(p2[j].y * 1000.0), floori(p2[j].z * 1000.0))
		if not grid.has(key):
			grid[key] = PackedInt32Array()
		(grid[key] as PackedInt32Array).append(j)
	var map := PackedInt32Array()
	map.resize(pos.size())
	var pos_err := 0.0
	var unmatched := 0
	for i in pos.size():
		var p := pos[i]
		var kc := Vector3i(floori(p.x * 1000.0), floori(p.y * 1000.0), floori(p.z * 1000.0))
		var best := -1
		var bd := INF
		for dx in [-1, 0, 1]:
			for dy in [-1, 0, 1]:
				for dz in [-1, 0, 1]:
					var kk := kc + Vector3i(dx, dy, dz)
					if grid.has(kk):
						for j in (grid[kk] as PackedInt32Array):
							var dd := p.distance_to(p2[j])
							if dd < bd:
								bd = dd
								best = j
		map[i] = best
		if best < 0:
			unmatched += 1
		else:
			pos_err = maxf(pos_err, bd)
	res["sem_correspondencia"] = unmatched
	res["pos_max_mm"] = pos_err * 1000.0
	# deltas: testa as duas convenções (absoluta e relativa) e registra qual vale
	var err_abs := 0.0
	var err_rel := 0.0
	for k in mini(deltas.size(), bs2.size()):
		var bv: PackedVector3Array = (bs2[k] as Array)[Mesh.ARRAY_VERTEX]
		var dk: PackedVector3Array = deltas[k]
		for i in pos.size():
			var j := map[i]
			if j < 0:
				continue
			err_abs = maxf(err_abs, ((bv[j] - p2[j]) - dk[i]).length())
			err_rel = maxf(err_rel, (bv[j] - dk[i]).length())
	res["delta_max_mm_conv_absoluta"] = err_abs * 1000.0
	res["delta_max_mm_conv_relativa"] = err_rel * 1000.0
	res["delta_max_mm"] = minf(err_abs, err_rel) * 1000.0
	var wsum_err := 0.0
	if w2.size() >= p2.size() * 4:
		var per := w2.size() / p2.size()
		for j in p2.size():
			var s := 0.0
			for k in per:
				s += w2[j * per + k]
			wsum_err = maxf(wsum_err, absf(s - 1.0))
	res["peso_soma_err"] = wsum_err
	var G: Dictionary = C["gltf"]
	res["passa"] = unmatched == 0 and float(res["pos_max_mm"]) <= float(G["pos_max_mm"]) \
		and float(res["delta_max_mm"]) <= float(G["delta_max_mm"]) and wsum_err <= float(G["peso_soma_tol"]) \
		and int(res["blend_shapes_importado"]) == deltas.size()
	scene.free()
	return res


static func _find_mesh(n: Node) -> MeshInstance3D:
	if n == null:
		return null
	if n is MeshInstance3D:
		return n as MeshInstance3D
	for c in n.get_children():
		var r := _find_mesh(c)
		if r != null:
			return r
	return null


static func _find_skel(n: Node) -> Skeleton3D:
	if n == null:
		return null
	if n is Skeleton3D:
		return n as Skeleton3D
	for c in n.get_children():
		var r := _find_skel(c)
		if r != null:
			return r
	return null
