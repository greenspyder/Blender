extends SceneTree
## Rosto prioridade v2: prototipo D (morph expr_rosto_M w50/w100) vs A/C.
## Validacao SEM ROUPA: hide normativo somente dress_001*+panties_001*
## (e variantes com ponto), nunca body_010*. DIAG separado e rotulado:
## perfil DIAGsemcabelo esconde nos hair.* so para provar nariz/labio/queixo
## sem oclusao dos cards laterais - nao e validacao normativa.
const OUT_DIR := "/home/hatch/workspace/scratch/rosto-prioridade-v2-2026-12-14/renders"
const POSES := ["amazon", "ride", "boner", "base", "titjob", "cum", "ass", "blow"]
const MORPHS := ["corr_breast_titjob_l", "corr_breast_titjob_r", "corr_torso_titjob",
	"corr_hip_flex_ass", "corr_hip_flex_ride"]
const DriverScript := preload("res://aux_driver.gd")
const FACE := {
	"amazon": [Vector3(-0.635, 0.849, -0.087), Vector3(0.593, 0.262, -0.762), Vector3(-0.450, 0.892, -0.044)],
	"ride": [Vector3(-0.856, 0.762, 0.033), Vector3(-0.707, -0.700, 0.100), Vector3(-0.701, 0.713, 0.027)],
	"boner": [Vector3(-0.991, 0.702, 0.031), Vector3(-0.589, -0.802, 0.102), Vector3(-0.805, 0.593, 0.021)],
	"base": [Vector3(0.000, 1.662, 0.133), Vector3(0.000, -0.044, 0.999), Vector3(0.000, 0.999, 0.044)],
	"titjob": [Vector3(0.000, 0.985, 0.105), Vector3(0.000, -0.044, 0.999), Vector3(0.000, 0.999, 0.044)],
	"cum": [Vector3(0.042, 0.921, -0.062), Vector3(-0.995, -0.064, -0.080), Vector3(-0.060, 0.997, -0.052)],
}

var world: Node3D
var cam: Camera3D
var vp: SubViewport
var probe := {}
var table_iso: Dictionary
var base_iso: Dictionary

func _find_skel(n: Node) -> Skeleton3D:
	if n is Skeleton3D:
		return n
	for c in n.get_children():
		var r := _find_skel(c)
		if r:
			return r
	return null

func _find_mesh(n: Node, out: Array) -> void:
	if n is MeshInstance3D:
		out.append(n)
	for c in n.get_children():
		_find_mesh(c, out)

func _apply_dict(skel: Skeleton3D, path: String) -> int:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	var applied := 0
	for bone_name in d.keys():
		var i := skel.find_bone(bone_name)
		if i < 0:
			continue
		var e: Dictionary = d[bone_name]
		var p: Array = e["pos"]
		var r: Array = e["rot"]
		var s: Array = e["scale"]
		skel.set_bone_pose_position(i, Vector3(p[0], p[1], p[2]))
		skel.set_bone_pose_rotation(i, Quaternion(r[0], r[1], r[2], r[3]).normalized())
		skel.set_bone_pose_scale(i, Vector3(s[0], s[1], s[2]))
		applied += 1
	return applied

func _bone_global(skel: Skeleton3D, bone_name: String) -> Vector3:
	var i := skel.find_bone(bone_name)
	return skel.global_transform * skel.get_bone_global_pose_no_override(i).origin

func _driver_weights(skel: Skeleton3D) -> Dictionary:
	var out := {}
	for morph in MORPHS:
		var spec: Dictionary = table_iso[morph]
		var guides: Array = spec["guides"]
		var scale: float = spec["scale_deg"]
		var feat := []
		for gd in guides:
			var q := skel.get_bone_pose_rotation(skel.find_bone(gd))
			var br: Array = base_iso[gd]["rot"]
			var qb := Quaternion(br[0], br[1], br[2], br[3]).normalized()
			feat.append(rad_to_deg(q.angle_to(qb)))
		var total := 0.0
		var examples: Array = spec["examples"]
		var coef: Array = spec["rbf_coef"]
		for ei in examples.size():
			var ef: Array = examples[ei]["features_deg"]
			var d2 := 0.0
			for k in feat.size():
				var dd: float = (feat[k] - float(ef[k])) / scale
				d2 += dd * dd
			total += float(coef[ei]) * exp(-d2)
		out[morph] = clampf(total, 0.0, 1.0)
	return out

func _spawn(glb: String, pose: String, diag_sem_cabelo: bool) -> Array:
	var packed: PackedScene = load(glb)
	var inst: Node = packed.instantiate()
	world.add_child(inst)
	var skel := _find_skel(inst)
	var applied := _apply_dict(skel, "res://dicts931/" + pose + ".json")
	var driver = DriverScript.new()
	skel.add_child(driver)
	var meshes: Array = []
	_find_mesh(inst, meshes)
	var hidden := []
	var diag_hidden := []
	for mi in meshes:
		var n := String(mi.name)
		if n.begins_with("dress.001") or n.begins_with("panties.001") or n.begins_with("dress_001") or n.begins_with("panties_001"):
			mi.visible = false
			hidden.append(n)
		elif diag_sem_cabelo and (n.begins_with("hair.") or n.begins_with("hair_")):
			mi.visible = false
			diag_hidden.append(n)
	return [inst, skel, applied, meshes, hidden, diag_hidden]

func _despawn(inst: Node) -> void:
	world.remove_child(inst)
	inst.queue_free()

func _apply_morphs(meshes: Array, w: Dictionary, pose: String, expr_w: float) -> Dictionary:
	var applied := {}
	var expr := {"peso_pedido": expr_w, "encontrado_em": [], "valor_lido": null}
	for mi in meshes:
		var m := mi as MeshInstance3D
		for morph in MORPHS:
			var bi := m.find_blend_shape_by_name(morph)
			if bi >= 0:
				m.set_blend_shape_value(bi, w[morph])
				if not applied.has(m.name): applied[m.name] = []
				applied[m.name].append(morph)
		var hair_w := {}
		if pose in ["amazon", "ride", "boner"]:
			hair_w["corr_cabelo_tras_" + pose] = 1.0
			hair_w["corr_pescoco7_" + pose] = 1.0
			hair_w["corr_franja_amazon"] = 1.0
			if pose == "amazon":
				hair_w["corr_massa9_" + pose] = 1.0
			if pose in ["ride", "boner"]:
				hair_w["corr_massa8_" + pose] = 1.0
		if pose == "amazon": hair_w["corr_pescoco_amazon"] = 1.0
		if pose == "ride": hair_w["corr_fio_ride"] = 1.0
		for hn in hair_w:
			var hi := m.find_blend_shape_by_name(hn)
			if hi >= 0:
				m.set_blend_shape_value(hi, hair_w[hn])
				if not applied.has(m.name): applied[m.name] = []
				applied[m.name].append(hn + "=" + str(hair_w[hn]))
		var ei := m.find_blend_shape_by_name("expr_rosto_M")
		if ei >= 0:
			m.set_blend_shape_value(ei, expr_w)
			expr["encontrado_em"].append(String(m.name))
			expr["valor_lido"] = m.get_blend_shape_value(ei)
	return {"morph_applied": applied, "expr_rosto_M": expr}

func _shot(path: String) -> void:
	for i in 5:
		await process_frame
	var img: Image = vp.get_texture().get_image()
	print("[render] ", path, " err=", img.save_png(path))

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(OUT_DIR)
	table_iso = JSON.parse_string(FileAccess.get_file_as_string("res://driver_table_ISO.json"))
	base_iso = JSON.parse_string(FileAccess.get_file_as_string("res://dicts_reparent_ISO/base.json"))
	vp = SubViewport.new()
	vp.size = Vector2i(720, 960)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	world = Node3D.new()
	vp.add_child(world)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.16, 0.16, 0.18)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.85, 0.85, 0.88)
	e.ambient_light_energy = 1.0
	env.environment = e
	world.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-35, 30, 0)
	sun.light_energy = 0.8
	world.add_child(sun)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-10, -140, 0)
	fill.light_energy = 0.35
	world.add_child(fill)
	cam = Camera3D.new()
	cam.fov = 35.0
	world.add_child(cam)
	cam.current = true

	# cameras front (ass/blow) derivadas do esqueleto, como na v1
	var cameras := {}
	for pose in POSES:
		var sp := _spawn("res://rosto_A_mat.glb", pose, false)
		var skel: Skeleton3D = sp[1]
		for i in 4:
			await process_frame
		var lo := Vector3(1e9, 1e9, 1e9)
		var hi := Vector3(-1e9, -1e9, -1e9)
		for bi in skel.get_bone_count():
			if not skel.get_bone_name(bi).begins_with("DEF-"):
				continue
			var o := _bone_global(skel, skel.get_bone_name(bi))
			lo = lo.min(o)
			hi = hi.max(o)
		var center := (lo + hi) * 0.5
		var ext := hi - lo
		var size: float = maxf(maxf(ext.y, ext.x * 1.33), 0.6)
		var dist := size * 2.3
		cameras[pose] = [center + Vector3(0, 0, dist), center]
		_despawn(sp[0])
		for i in 2:
			await process_frame

	# [tag, glb, peso expr, poses, vistas, diag]
	var jobs := [
		["D_w50", "res://rosto_D_expr.glb", 0.5, POSES, ["close"], false],
		["D_w100", "res://rosto_D_expr.glb", 1.0, POSES, ["close"], false],
		["A_mat", "res://rosto_A_mat.glb", 0.0, ["base", "cum", "titjob"], ["tresquartos", "perfil"], false],
		["C_completa", "res://rosto_C_completa.glb", 0.0, ["base", "cum", "titjob"], ["tresquartos", "perfil"], false],
		["D_w100", "res://rosto_D_expr.glb", 1.0, ["base", "cum", "titjob"], ["tresquartos", "perfil"], false],
		["C_DIAGsemcabelo", "res://rosto_C_completa.glb", 0.0, ["base", "cum", "titjob"], ["perfil"], true],
		["D_w100_DIAGsemcabelo", "res://rosto_D_expr.glb", 1.0, ["base", "cum", "titjob"], ["perfil"], true],
	]
	for job in jobs:
		var tag: String = job[0]
		if not probe.has(tag): probe[tag] = {}
		for pose in job[3]:
			var sp := _spawn(job[1], pose, job[5])
			var skel: Skeleton3D = sp[1]
			for i in 4:
				await process_frame
			var w := _driver_weights(skel)
			var applied := _apply_morphs(sp[3], w, pose, job[2])
			for i in 4:
				await process_frame
			var key: String = pose + ("_diag" if job[5] else "")
			probe[tag][key] = {"applied_dict": sp[2], "hidden": sp[4],
				"diag_hidden": sp[5], "weights": w, "aplicado": applied}
			print("[probe] ", tag, " ", pose, " hidden=", sp[4].size(),
				" diag_hidden=", sp[5], " expr=", applied["expr_rosto_M"])
			for view in job[4]:
				var vname: String = view
				if view == "close":
					vname = "face" if FACE.has(pose) else "front"
					if FACE.has(pose):
						cam.position = FACE[pose][0] + FACE[pose][1] * 0.55
						cam.look_at(FACE[pose][0], FACE[pose][2])
					else:
						cam.position = cameras[pose][0]
						cam.look_at(cameras[pose][1], Vector3.UP)
				else:
					var eye_c: Vector3 = FACE[pose][0]
					var fwd: Vector3 = FACE[pose][1].normalized()
					var up: Vector3 = FACE[pose][2].normalized()
					var right: Vector3 = up.cross(fwd).normalized()
					if view == "perfil":
						cam.position = eye_c + right * 0.55
					else:  # tresquartos: 35 graus do frontal
						var dir := (fwd * cos(deg_to_rad(35.0)) + right * sin(deg_to_rad(35.0))).normalized()
						cam.position = eye_c + dir * 0.55
					cam.look_at(eye_c, up)
				await _shot(OUT_DIR + "/" + tag + "_" + pose + "_" + vname + ".png")
			_despawn(sp[0])
			for i in 2:
				await process_frame

	var f := FileAccess.open(OUT_DIR + "/../out/probe_godot.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(probe, "\t"))
	f.close()
	quit(0)
