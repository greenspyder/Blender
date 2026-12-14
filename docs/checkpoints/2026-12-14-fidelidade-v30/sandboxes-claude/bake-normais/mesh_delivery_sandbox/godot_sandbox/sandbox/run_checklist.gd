## Checklist único no Godot (porta da simulação). Uso (precisa de GPU/janela; não roda --headless):
##   godot --path godot_sandbox -s res://sandbox/run_checklist.gd
## Saídas em ../results/godot/. Critérios lidos de ../criteria/criteria.json (os mesmos da simulação).
extends SceneTree

const TECHS := ["smooth", "flat", "transfer_sphere", "transfer_capsule", "region_sphere"]
const CHOSEN := "region_sphere"
const VIEW_CENTER := Vector2(0.0, 0.5)
const VIEW_HALF := 0.52
const RES := 384

var crit: Dictionary
var out_dir: String
var res_json := {}
var items := []
var pipe: MeshPipeline
var baker: Baker
var proxies: Array


func _initialize() -> void:
	_main.call_deferred()


func _abs(rel: String) -> String:
	return ProjectSettings.globalize_path("res://").path_join(rel).simplify_path()


func item(code: String, desc: String, ok: bool, measured, rule: String) -> void:
	items.append({"item": code, "descricao": desc, "veredito": "PASSA" if ok else "FALHA", "medido": measured, "regra": rule})


func baked_materials(img: Image) -> Array:
	var tex := ImageTexture.create_from_image(img)
	var out := []
	for i in 2:
		var m := StandardMaterial3D.new()
		m.resource_name = ProcChar.MATERIAL_NAMES[i]
		m.albedo_texture = tex
		m.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
		m.diffuse_mode = BaseMaterial3D.DIFFUSE_LAMBERT
		m.roughness = 1.0
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		out.append(m)
	out.append(ProcChar.authored_materials()[2])
	return out


func scene_for(tech: String, materials: Array, ch: ProcChar = null) -> Node3D:
	if ch == null:
		ch = ProcChar.new("round", 0.01)
	return ProcChar.build_scene(ch.build_mesh(tech, proxies), materials)


func _main() -> void:
	var t0 := Time.get_ticks_msec()
	crit = JSON.parse_string(FileAccess.get_file_as_string(_abs("../criteria/criteria.json")))
	out_dir = _abs("../results/godot")
	DirAccess.make_dir_recursive_absolute(out_dir.path_join("gltf"))
	res_json["engine"] = Engine.get_version_info()
	res_json["executado_em_godot"] = true
	pipe = MeshPipeline.new(root)
	baker = Baker.new(root)
	proxies = ProcChar.fit_proxies()
	var ch := ProcChar.new("round", 0.01)
	var mesh_bake := ch.build_mesh(CHOSEN, proxies)

	# ---------------- A1: autotestes, bake, costura, memória
	var st := await baker.self_test(mesh_bake)
	res_json["autoteste"] = st
	var flip: bool = st.get("flip_y", true)
	var bk := await baker.bake(mesh_bake, 1024, int(crit["A1_bake"]["A1b_production_margin_px"]), flip)
	(bk["image"] as Image).save_png(out_dir.path_join("atlas_1024.png"))
	res_json["bake_ms"] = bk["ms"]
	var edge := PackedVector2Array()
	for i in range(2, ch.n_h - 1):
		var h := float(i) / ch.n_h
		for t in [-PI / 2.0, PI / 2.0]:
			edge.append(ProcChar.uv_layout(t, h, 0))
			edge.append(ProcChar.uv_layout(fposmod(t, TAU) if t < 0 else t, h, 1))
	var seam := {}
	for pad in [0, 4, 16]:
		var b2 := await baker.bake(mesh_bake, 1024, pad, flip)
		seam[str(pad)] = Baker.seam_contamination(b2["raw"] if pad == 0 else b2["image"], edge)
	res_json["costura"] = seam
	var s16: Array = seam[str(int(crit["A1_bake"]["A1b_production_margin_px"]))]
	var smax := 0.0
	for k in int(crit["A1_bake"]["A1b_mips_checked"]) + 1:
		smax = maxf(smax, s16[k])
	item("A1b", "Costura (Godot)", smax <= crit["A1_bake"]["A1b_seam_contamination_max"], seam, "<= 0.01 mips 0..4")
	item("A1c", "Leitura do bake codificada em sRGB (autoteste)", st.get("calibracao_ok_srgb", false), st, "linear 0.5 -> 188±2")
	var mib := 4.0 * 1024 * 1024 * 4.0 / 3.0 / 1048576.0
	item("A1d", "Memória atlas 1024 RGBA8+mips", mib <= crit["A1_bake"]["A1d_baked_set_memory_max_MiB_rgba8_with_mips"], mib, "<= 8 MiB")

	var bmats := baked_materials(bk["image"])
	var src_auth := scene_for(CHOSEN, ProcChar.authored_materials(), ch)
	var src_baked := scene_for(CHOSEN, bmats, ch)
	var before_ss := MeshPipeline.box_down(await pipe.render(src_auth, RES * 4, VIEW_CENTER, VIEW_HALF), 4)
	var after := await pipe.render(src_baked, RES, VIEW_CENTER, VIEW_HALF)
	var after_ss := MeshPipeline.box_down(await pipe.render(src_baked, RES * 4, VIEW_CENTER, VIEW_HALF), 4)
	before_ss.save_png(out_dir.path_join("A1_antes.png")); after.save_png(out_dir.path_join("A1_depois.png"))
	var e1 := MeshPipeline.err_stats(before_ss, after)
	var e1d := MeshPipeline.err_stats(before_ss, after_ss)
	var ca: Dictionary = crit["A1_bake"]
	item("A1a", "Render procedural (SS4) vs assado", e1["p99_abs"] <= ca["A1a_render_p99_abs_err_max_255"] and e1["max_local8"] <= ca["A1a_render_max_local8_err_max_255"],
		{"oficial": e1, "diagnostico_ss_igual": e1d}, "p99<=4, max_local8<=3")

	# ---------------- A2: exportar/importar, inventário, perdas
	var p_clean := out_dir.path_join("gltf/limpo.gltf")
	var p_dirty := out_dir.path_join("gltf/sem_bake.gltf")
	res_json["export_err"] = [MeshPipeline.export_gltf(src_baked, p_clean), MeshPipeline.export_gltf(src_auth, p_dirty)]
	DirAccess.make_dir_recursive_absolute(_abs("_import"))
	MeshPipeline.export_gltf(src_baked, _abs("_import/limpo.gltf"))   # p/ teste de LOD via importador do editor
	var inv_src := MeshPipeline.inventory(src_baked)
	var inv_auth := MeshPipeline.inventory(src_auth)
	var a2 := {}
	var imported := {}
	for flags in [0, MeshPipeline.IMPORT_FLAG_FORCE_DISABLE_MESH_COMPRESSION]:
		var ic := MeshPipeline.import_gltf(p_clean, flags)
		var idt := MeshPipeline.import_gltf(p_dirty, flags)
		imported[flags] = ic
		a2["flags=%d" % flags] = {
			"limpo_perdido": MeshPipeline.inventory_diff(inv_src, MeshPipeline.inventory(ic)),
			"sem_bake_perdido": MeshPipeline.inventory_diff(inv_auth, MeshPipeline.inventory(idt)),
			"inventario_importado_limpo": MeshPipeline.inventory(ic),
			"inventario_importado_sem_bake": MeshPipeline.inventory(idt)}
	res_json["A2"] = a2
	var lost_clean: Array = a2["flags=0"]["limpo_perdido"]
	item("A2a", "Inventário preservado (limpo, flags=0)", lost_clean.is_empty(), lost_clean, "nada perdido")
	var lost_dirty: Array = a2["flags=0"]["sem_bake_perdido"]
	var hits := 0
	for nm in ["Pele_Procedural", "Detalhe_Rampa"]:
		for l in lost_dirty:
			if nm in String(l):
				hits += 1
				break
	item("A2b", "Recall: materiais procedurais não assados detectados", hits == 2, lost_dirty, "recall = 1.0 (2/2)")
	var imp0: Node3D = imported[0]
	var after_imp := await pipe.render(imp0, RES, VIEW_CENTER, VIEW_HALF)
	after_imp.save_png(out_dir.path_join("A2_depois_importado.png"))
	var e2 := MeshPipeline.err_stats(before_ss, after_imp)
	item("A2c", "Render autorado vs importado (limpo)", e2["max_local8"] <= crit["A2_verify"]["A2c_clean_baked_render_max_local8_err_max_255"], e2, "max_local8<=3")

	# ---------------- A4: poses extremas + morph
	var worst := 0.0
	var a4 := {}
	for pname in ProcChar.POSES:
		for morph in [0.0, 1.0]:
			ProcChar.apply_pose(src_baked, ProcChar.POSES[pname])
			ProcChar.apply_pose(imp0, ProcChar.POSES[pname])
			for mi in ProcChar.find_meshes(src_baked) + ProcChar.find_meshes(imp0):
				if mi.mesh is ArrayMesh and (mi.mesh as ArrayMesh).get_blend_shape_count() > 0:
					mi.set_blend_shape_value(0, morph)
			var A := await pipe.render(src_baked, RES, VIEW_CENTER, VIEW_HALF)
			var B := await pipe.render(imp0, RES, VIEW_CENTER, VIEW_HALF)
			var e := MeshPipeline.err_stats(A, B)
			a4["%s/morph=%s" % [pname, morph]] = e
			worst = maxf(worst, e["max_local8"])
	ProcChar.apply_pose(src_baked, {}); ProcChar.apply_pose(imp0, {})
	res_json["A4"] = a4
	item("A4", "Round-trip em poses extremas + morph", worst <= crit["A4_roundtrip"]["A4_pose_render_max_local8_err_max_255"], {"pior": worst}, "max_local8<=3")

	# ---------------- C1: normais por técnica sobrevivem?
	var c1 := {}
	var cc: Dictionary = crit["C1_normals_survive"]
	for t in TECHS:
		var s := scene_for(t, bmats)
		var p := out_dir.path_join("gltf/c1_%s.gltf" % t)
		MeshPipeline.export_gltf(s, p)
		var row := {}
		for flags in [0, MeshPipeline.IMPORT_FLAG_FORCE_DISABLE_MESH_COMPRESSION]:
			var imp := MeshPipeline.import_gltf(p, flags)
			var dev := MeshPipeline.normal_deviation(s, imp)
			var la := await pipe.render(s, RES, VIEW_CENTER, VIEW_HALF)
			var lb := await pipe.render(imp, RES, VIEW_CENTER, VIEW_HALF)
			dev["render"] = MeshPipeline.err_stats(la, lb)
			row["flags=%d" % flags] = dev
			imp.free()
		c1[t] = row
		var r0: Dictionary = row["flags=0"]
		item("C1-" + t, "Normal '%s' sobrevive (Godot, flags=0)" % t,
			r0["p99_deg"] <= cc["C1_clean_p99_angle_max_deg"] and r0["max_deg"] <= cc["C1_clean_max_angle_max_deg"]
			and r0["sem_correspondencia"] == 0,
			r0, "p99<=0.1°, max<=0.5°, todos os vértices casados")
		s.free()
	res_json["C1"] = c1

	# ---------------- C1-LOD: precisa do importador do editor (rodar --import antes)
	if ResourceLoader.exists("res://_import/limpo.gltf"):
		var ps := load("res://_import/limpo.gltf") as PackedScene
		var inst := ps.instantiate() as Node3D
		var nv := ShaderMaterial.new(); nv.shader = load("res://shaders/normal_view.gdshader")
		var full := await pipe.render(inst, RES, VIEW_CENTER, VIEW_HALF, nv, 0.0)
		var lod := await pipe.render(inst, RES, VIEW_CENTER, VIEW_HALF, nv, 1000.0)
		var angs := []
		for y in RES:
			for x in RES:
				var a := full.get_pixel(x, y); var b := lod.get_pixel(x, y)
				if a.a > 0.99 and b.a > 0.99:
					var na := Vector3(a.r, a.g, a.b) * 2.0 - Vector3.ONE
					var nb := Vector3(b.r, b.g, b.b) * 2.0 - Vector3.ONE
					angs.append(rad_to_deg(na.normalized().angle_to(nb.normalized())))
		angs.sort()
		var p95: float = angs[int(0.95 * (angs.size() - 1))] if angs.size() else -1.0
		res_json["C1_LOD"] = {"p95_deg_corpo_inteiro": p95, "nota": "corpo inteiro, sem máscara de massas; lod_threshold 0 vs 1000"}
		item("C1-LOD", "LOD automático do importador (p95 por pixel)", p95 >= 0.0 and p95 <= cc["C1_lod1_p95_angle_max_deg"], p95, "p95<=5°")
	else:
		res_json["C1_LOD"] = "NAO_EXECUTADO: rode 'godot --headless --path godot_sandbox --import' e repita"

	# ---------------- C2: detecção (vértice), falso positivo zero
	var det: float = crit["C2_detection"]["detector_vertex_angle_flag_deg"]
	var fp := 0
	var trials := 0
	for t in TECHS:
		var s := scene_for(t, bmats)
		var p := out_dir.path_join("gltf/c1_%s.gltf" % t)
		for flags in [0, MeshPipeline.IMPORT_FLAG_FORCE_DISABLE_MESH_COMPRESSION]:
			var imp := MeshPipeline.import_gltf(p, flags)
			var d := MeshPipeline.normal_deviation(s, imp)
			trials += 1
			if d["max_deg"] > det or not MeshPipeline.inventory_diff(MeshPipeline.inventory(s), MeshPipeline.inventory(imp)).is_empty():
				fp += 1
			imp.free()
		s.free()
	var sC := scene_for(CHOSEN, bmats)
	var impC := MeshPipeline.import_gltf(out_dir.path_join("gltf/c1_%s.gltf" % CHOSEN), 0)
	var rot := {}
	var min_rot = null
	for a in [0.25, 0.5, 0.75, 1.0, 2.0]:
		var hit := 0
		for sd in 3:
			var d := MeshPipeline.normal_deviation(sC, impC, a, 0.01, sd + 1)
			hit += int(d["max_deg"] > det)
		rot[str(a)] = hit / 3.0
		if min_rot == null and hit == 3:
			min_rot = a
	res_json["C2"] = {"falsos_positivos": fp, "ensaios_limpos": trials, "rotacao_taxa": rot, "min_rotacao": min_rot}
	var c2c: Dictionary = crit["C2_detection"]
	item("C2", "Detecção de normal degradada; FP=0 (Godot)", fp <= c2c["C2_false_positive_max"] and min_rot != null and min_rot <= c2c["C2_min_detectable_rotation_deg_max"],
		res_json["C2"], "FP=0, rotação<=1°")

	res_json["tempo_s"] = (Time.get_ticks_msec() - t0) / 1000.0
	_write()
	quit()


func _write() -> void:
	var f := FileAccess.open(out_dir.path_join("godot_medicoes.json"), FileAccess.WRITE)
	f.store_string(JSON.stringify(res_json, " "))
	f = FileAccess.open(out_dir.path_join("godot_checklist.json"), FileAccess.WRITE)
	f.store_string(JSON.stringify({"engine": res_json["engine"], "itens": items}, " "))
	var md := "# Checklist (Godot)\n\n| Item | Descrição | Veredito | Regra |\n|---|---|---|---|\n"
	var n := 0
	for it in items:
		md += "| %s | %s | **%s** | %s |\n" % [it["item"], it["descricao"], it["veredito"], it["regra"]]
		n += int(it["veredito"] == "PASSA")
	md += "\n%d/%d PASSA\n" % [n, items.size()]
	f = FileAccess.open(out_dir.path_join("godot_checklist.md"), FileAccess.WRITE)
	f.store_string(md)
	print(md)
