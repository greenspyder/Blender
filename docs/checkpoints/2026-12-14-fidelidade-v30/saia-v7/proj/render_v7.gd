extends SceneTree
## Antes x depois saia/ass: poses ass/titjob/base, sem roupa (hide dress.001* +
## panties.001*, nunca body.010*) + complemento com roupa rotulado.
const OUT_DIR := "/home/hatch/workspace/scratch/saia-v7-2026-12-14/renders"
const POSES := ["ride", "boner", "amazon", "base"]
const MORPHS := ["corr_breast_titjob_l", "corr_breast_titjob_r", "corr_torso_titjob",
	"corr_hip_flex_ass", "corr_hip_flex_ride"]
const DriverScript := preload("res://aux_driver.gd")
var world: Node3D
var cam: Camera3D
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

func _bone_global(skel: Skeleton3D, bone_name: String) -> Vector3:
	var i := skel.find_bone(bone_name)
	return skel.global_transform * skel.get_bone_global_pose_no_override(i).origin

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
			var ef: Array = examples[ei]["features_deg"]; var d2 := 0.0
			for k in feat.size():
				var dd: float = (feat[k] - float(ef[k])) / scale
				d2 += dd * dd
			total += float(coef[ei]) * exp(-d2)
		out[morph] = clampf(total, 0.0, 1.0)
	return out

func _spawn(glb: String, pose: String) -> Array:
	var packed: PackedScene = load(glb)
	var inst: Node = packed.instantiate()
	world.add_child(inst)
	var skel := _find_skel(inst)
	var applied := _apply_dict(skel, "/home/hatch/workspace/scratch/saia-v7-2026-12-14/proj/dicts931/" + pose + ".json")
	var driver = DriverScript.new()
	skel.add_child(driver)
	var meshes: Array = []
	_find_mesh(inst, meshes)
	return [inst, skel, applied, meshes]

func _despawn(inst: Node) -> void:
	world.remove_child(inst); inst.queue_free()

func _apply_morphs(meshes: Array, w: Dictionary) -> void:
	for mi in meshes:
		var m := mi as MeshInstance3D
		for morph in MORPHS:
			var bi := m.find_blend_shape_by_name(morph)
			if bi >= 0: m.set_blend_shape_value(bi, w[morph])

func _shot(path: String) -> void:
	for i in 5: await process_frame
	var img: Image = vp.get_texture().get_image()
	print("[render] ", path, " err=", img.save_png(path))

func _init() -> void: _run.call_deferred()

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(OUT_DIR)
	table_iso = JSON.parse_string(FileAccess.get_file_as_string("/home/hatch/workspace/scratch/saia-v7-2026-12-14/proj/driver_table_ISO.json"))
	base_iso = JSON.parse_string(FileAccess.get_file_as_string("/home/hatch/workspace/scratch/saia-v7-2026-12-14/proj/dicts_reparent_ISO/base.json"))
	vp = SubViewport.new(); vp.size = Vector2i(720, 960)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	world = Node3D.new(); vp.add_child(world)
	var env := WorldEnvironment.new(); var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.16, 0.16, 0.18)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.85, 0.85, 0.88); e.ambient_light_energy = 1.0
	env.environment = e; world.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-35, 30, 0); sun.light_energy = 0.8
	world.add_child(sun)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-10, -140, 0); fill.light_energy = 0.35
	world.add_child(fill)
	cam = Camera3D.new(); cam.fov = 35.0; world.add_child(cam); cam.current = true

	var cameras := {}
	var poses_list: Array = POSES.duplicate()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("poses="): poses_list = a.trim_prefix("poses=").split(",")
	for pose in poses_list:
		var sp := _spawn("res://v6a.glb", pose)
		var skel: Skeleton3D = sp[1]
		for i in 4: await process_frame
		var lo := Vector3(1e9,1e9,1e9); var hi := Vector3(-1e9,-1e9,-1e9)
		for bi in skel.get_bone_count():
			if not skel.get_bone_name(bi).begins_with("DEF-"): continue
			var o := _bone_global(skel, skel.get_bone_name(bi))
			lo = lo.min(o); hi = hi.max(o)
		var center := (lo+hi)*0.5; var ext := hi-lo
		var size: float = maxf(maxf(ext.y, ext.x*1.33), 0.6)
		var dist := size*2.3
		var hip_mid := (_bone_global(skel,"DEF-thigh.L")+_bone_global(skel,"DEF-thigh.R"))*0.5
		# v4 cameras hip: v3 dist 0.62 mirava hip_mid -> amazon dentro da saia
		# (whiteout), base so coxas (barra fora do quadro). Agora dist>=1.0,
		# alvo rebaixado p/ incluir barra; amazon mais longe e de cima.
		var hip_t := hip_mid + Vector3(0,-0.10,0)
		var hd := 1.05
		var hup := 0.10
		if pose == "amazon": hd = 1.30; hup = 0.42
		if pose == "base": hd = 1.10; hup = 0.05
		cameras[pose] = {
			"front": [center+Vector3(0,0,dist), center],
			"side": [center+Vector3(dist,0,0), center],
			"back": [center+Vector3(0,0,-dist), center],
			"hip_back": [hip_t+Vector3(0,hup,-hd), hip_t],
			"hip_front": [hip_t+Vector3(0,hup,hd), hip_t],
			"hip_side": [hip_t+Vector3(hd,hup,0), hip_t],
			"hip_back34": [hip_t+Vector3(hd*0.66,hup+0.08,-hd*0.75), hip_t],
		}
		print("[cam] ", pose, " hip_mid=", hip_mid, " hip_t=", hip_t, " hd=", hd, " center=", center, " dist=", dist)
		_despawn(sp[0])
		for i in 2: await process_frame

	var variants := [["v6a","res://v6a.glb"],["v7a","res://v7a.glb"],["v7b","res://v7b.glb"]]
	var only := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("only="): only = a.trim_prefix("only=")
	for variant in variants:
		if only != "" and not only.split(",").has(variant[0]): continue
		probe[variant[0]] = {"clause": "Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."}
		for pose in poses_list:
			var sp := _spawn(variant[1], pose)
			var skel: Skeleton3D = sp[1]
			for i in 4: await process_frame
			var w := _driver_weights(skel)
			_apply_morphs(sp[3], w)
			var ride_meshes := []
			for mi in sp[3]:
				if (mi as MeshInstance3D).find_blend_shape_by_name("corr_hip_flex_ride") >= 0: ride_meshes.append((mi as MeshInstance3D).name)
			probe[variant[0]][pose] = {"applied_dict": sp[2], "weights": w, "mesh_names": sp[3].map(func(m): return m.name), "ride_blend_meshes": ride_meshes}
			print("[probe] ", variant[0], " ", pose, " w=", w)
			for mode in ["semroupa", "comroupa", "diag"]:
				var hidden := []
				for mi in sp[3]:
					var nm: String = (mi as MeshInstance3D).name
					var hide: bool = (mode == "semroupa" and (nm.begins_with("dress_001") or nm.begins_with("panties_001") or nm.begins_with("dress.001") or nm.begins_with("panties.001"))) or (mode == "diag" and (nm.begins_with("body_010") or nm.begins_with("body.010")))
					(mi as MeshInstance3D).visible = not hide
					if hide: hidden.append(nm)
				probe[variant[0]][pose][mode+"_hidden"] = hidden
				var views: Array = ["front","side"] if mode=="semroupa" else (["hip_front","hip_side"] if mode=="diag" else ["hip_front","hip_side","hip_back34"])
				if mode=="diag" and pose!="ride": views = []
				for view in views:
					cam.position = cameras[pose][view][0]
					cam.look_at(cameras[pose][view][1], Vector3.UP)
					await _shot(OUT_DIR+"/"+variant[0]+"_"+pose+"_"+mode+"_"+view+".png")
			_despawn(sp[0])
			for i in 2: await process_frame
	var f := FileAccess.open(OUT_DIR+"/../probe_godot"+("_"+only.replace(",","_") if only!="" else "")+".json", FileAccess.WRITE)
	f.store_string(JSON.stringify(probe, "\t")); f.close()
	quit(0)
