extends SceneTree
## Circulo preto barriga titjob v2: re-medicao da receita navel_fill/
## navel_flat no candidato unificado v11 f18f018a (trio incompleto,
## base de re-medicao declarada, nao fonte fechada; barriga v9 nao
## empilhada). Pose titjob OH + morphs/luzes/peca do render_v11.
## SEM ROUPA normativo: hide SOMENTE dress_001* + panties_001*;
## body_010* so na variante diag_sem_body010 rotulada DIAG.
const OUT := "/home/hatch/workspace/scratch/circulo-preto-barriga-titjob-v2-2026-12-14/renders"
const MORPHS := ["corr_breast_titjob_l", "corr_breast_titjob_r", "corr_torso_titjob",
	"corr_hip_flex_ass", "corr_hip_flex_ride"]
const DriverScript := preload("res://aux_driver.gd")
const PENIS_POS := Vector3(0.019, -0.592, 0.513)
var vp: SubViewport
var probe := {}
var table_iso: Dictionary
var base_iso: Dictionary

func _find_skel(n: Node) -> Skeleton3D:
	if n is Skeleton3D: return n
	for c in n.get_children():
		var r := _find_skel(c)
		if r: return r
	return null

func _find_mesh(n: Node, out: Array) -> void:
	if n is MeshInstance3D: out.append(n)
	for c in n.get_children(): _find_mesh(c, out)

func _apply_dict(skel: Skeleton3D, path: String) -> int:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	var applied := 0
	for bone_name in d.keys():
		var i := skel.find_bone(bone_name)
		if i < 0: continue
		var e: Dictionary = d[bone_name]
		var p: Array = e["pos"]; var r: Array = e["rot"]; var s: Array = e["scale"]
		skel.set_bone_pose_position(i, Vector3(p[0], p[1], p[2]))
		skel.set_bone_pose_rotation(i, Quaternion(r[0], r[1], r[2], r[3]).normalized())
		skel.set_bone_pose_scale(i, Vector3(s[0], s[1], s[2]))
		applied += 1
	return applied

func _driver_weights(skel: Skeleton3D) -> Dictionary:
	var out := {}
	for morph in MORPHS:
		var spec: Dictionary = table_iso[morph]
		var guides: Array = spec["guides"]; var scale: float = spec["scale_deg"]
		var feat := []
		for gd in guides:
			var q := skel.get_bone_pose_rotation(skel.find_bone(gd))
			var br: Array = base_iso[gd]["rot"]
			var qb := Quaternion(br[0], br[1], br[2], br[3]).normalized()
			feat.append(rad_to_deg(q.angle_to(qb)))
		var total := 0.0
		var examples: Array = spec["examples"]; var coef: Array = spec["rbf_coef"]
		for ei in examples.size():
			var ef: Array = examples[ei]["features_deg"]
			var d2 := 0.0
			for k in feat.size():
				var dd: float = (feat[k] - float(ef[k])) / scale
				d2 += dd * dd
			total += float(coef[ei]) * exp(-d2)
		out[morph] = clampf(total, 0.0, 1.0)
	return out

func _shot(path: String) -> void:
	for i in 5: await process_frame
	var img: Image = vp.get_texture().get_image()
	print("[render] ", path, " err=", img.save_png(path))

func _build(cfg: Dictionary) -> Dictionary:
	var world := Node3D.new(); vp.add_child(world)
	var env := WorldEnvironment.new(); var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.16, 0.16, 0.18)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.85, 0.85, 0.88); e.ambient_light_energy = 1.0
	env.environment = e; world.add_child(env)
	var amb: bool = cfg.get("ambiente_so", false)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-35, 30, 0)
	sun.light_energy = 0.0 if amb else 0.8
	world.add_child(sun)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-10, -140, 0)
	fill.light_energy = 0.0 if amb else 0.35
	world.add_child(fill)
	var cam := Camera3D.new(); cam.fov = 35.0; world.add_child(cam); cam.current = true
	var inst: Node = (load("res://v11_unificado.glb") as PackedScene).instantiate()
	world.add_child(inst)
	var skel := _find_skel(inst)
	var applied := _apply_dict(skel, "res://dicts931/titjob_OH.json")
	var driver = DriverScript.new(); skel.add_child(driver)
	var meshes: Array = []; _find_mesh(inst, meshes)
	var hidden := []
	for mi_v in meshes:
		var m := mi_v as MeshInstance3D
		var n := String(m.name)
		if n.begins_with("dress_001") or n.begins_with("panties_001"):
			m.visible = false; hidden.append(n)
		elif cfg.get("diag_sem_body010", false) and n.begins_with("body_010"):
			m.visible = false; hidden.append(n + " (DIAG)")
		elif n.begins_with("pelve_decal_") and n != "pelve_decal_titjob":
			m.visible = false; hidden.append(n + " (outra pose)")
	var pp: PackedScene = load("res://penis_G.glb")
	var pinst: Node3D = pp.instantiate()
	pinst.position = PENIS_POS
	pinst.rotation_degrees = Vector3(-24.0, 0, 0)
	pinst.scale = Vector3.ONE * 1.12
	world.add_child(pinst)
	# morphs do render_v11 titjob (H16: helper_domo 1, protoV3 0)
	var w := _driver_weights(skel)
	w["protoV3_volume"] = 0.0
	w["protoV6_sulco"] = 1.0
	w["helper_domo_titjob"] = 1.0
	w["protoG_thigh"] = 1.0
	var applied_morphs := {}
	for mi_v in meshes:
		var m := mi_v as MeshInstance3D
		for morph in w.keys():
			var bi := m.find_blend_shape_by_name(morph)
			if bi >= 0:
				m.set_blend_shape_value(bi, w[morph])
				if not applied_morphs.has(m.name): applied_morphs[m.name] = []
				applied_morphs[m.name].append(morph + "=" + str(snappedf(w[morph], 0.001)))
	if not cfg.get("sem_shader", false):
		for mi_v in meshes:
			var m := mi_v as MeshInstance3D
			if not m.name.begins_with("body_011"): continue
			for surf in m.mesh.get_surface_count():
				var orig := m.get_surface_override_material(surf)
				if orig == null: orig = m.mesh.surface_get_material(surf)
				var smat := ShaderMaterial.new()
				smat.shader = load("res://navel_v2.gdshader")
				if orig is StandardMaterial3D:
					var om := orig as StandardMaterial3D
					print("[canal] ", m.name, " surf=", surf, " albedo=", om.albedo_color,
						" tex=", om.albedo_texture != null, " vcolor=", om.vertex_color_use_as_albedo)
					smat.set_shader_parameter("albedo_color", om.albedo_color)
					smat.set_shader_parameter("roughness_u", om.roughness)
					if om.albedo_texture != null:
						smat.set_shader_parameter("albedo_tex", om.albedo_texture)
						smat.set_shader_parameter("use_tex", 1.0)
				smat.set_shader_parameter("navel_fill", cfg.get("navel_fill", 0.0))
				smat.set_shader_parameter("navel_flat", cfg.get("navel_flat", 0.0))
				m.set_surface_override_material(surf, smat)
	return {"world": world, "cam": cam, "hidden": hidden, "applied": applied,
		"weights": w, "morph_applied": applied_morphs}

func _init() -> void: _run.call_deferred()

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(OUT)
	table_iso = JSON.parse_string(FileAccess.get_file_as_string("res://driver_table_ISO.json"))
	base_iso = JSON.parse_string(FileAccess.get_file_as_string("res://dicts_reparent_ISO/base.json"))
	vp = SubViewport.new(); vp.size = Vector2i(720, 960)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var views := {
		"frontal": [Vector3(0, 0.55, 1.95), Vector3(0, 0.50, 0)],
		"barriga": [Vector3(0, 0.45, 0.85), Vector3(0, 0.43, 0)],
		"perfil": [Vector3(1.60, 0.50, 0.09), Vector3(0, 0.48, 0.09)],
	}
	var variants := [
		["antes", {}],
		["antes_material", {"sem_shader": true}],
		["fill10", {"navel_fill": 0.010}],
		["fill10_flat05", {"navel_fill": 0.010, "navel_flat": 0.5}],
		["fill7_flat07", {"navel_fill": 0.007, "navel_flat": 0.7}],
		["flat07", {"navel_flat": 0.7}],
		["diag_ambiente_so", {"ambiente_so": true}],
		["diag_sem_body010", {"diag_sem_body010": true}],
	]
	probe["variantes"] = []
	for v in variants:
		var built := _build(v[1])
		for i in 4: await process_frame
		var cam := built["cam"] as Camera3D
		for view in views:
			cam.position = views[view][0]
			cam.look_at(views[view][1], Vector3.UP)
			await _shot(OUT + "/" + v[0] + "_" + view + ".png")
		probe["variantes"].append({"nome": v[0], "cfg": str(v[1]),
			"hidden": built["hidden"], "applied": built["applied"],
			"weights": built["weights"], "morph_applied": built["morph_applied"]})
		(built["world"] as Node).queue_free()
		for i in 4: await process_frame
	probe["base"] = "candidato unificado v11 f18f018a titjob OH morphs/luzes/peca render_v11; trio incompleto, re-medicao declarada"
	probe["hide_normativo"] = "somente dress_001*+panties_001*; body_010* so diag_sem_body010 rotulado DIAG"
	var f := FileAccess.open(OUT + "/../out/probe.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(probe, "\t")); f.close()
	print("[done] render v2")
	quit()
