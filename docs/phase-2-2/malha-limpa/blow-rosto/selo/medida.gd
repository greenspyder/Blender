extends SceneTree
## Quadros do blow nos frames do d6b9831 (t* a 24 fps) e nas fases
## 0/0,25/0,5/0,75 do ciclo uniforme (c*, f646+). FPS do jogo 19,8.

func _initialize() -> void:
	_run()

func _run() -> void:
	var outdir := OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(outdir)
	root.size = Vector2i(8, 8)
	var packed := load("res://ui/menu_v2/pose_stage.tscn") as PackedScene
	var stage: Node3D = packed.instantiate()
	stage.set_meta("pose_id", "blow")
	stage.set_meta("pose_script_path", "res://poses/hibana_blow.gd")
	stage.set_meta("seal_log", true)
	stage.set("_motion_on", false)
	root.add_child(stage)
	for _i in 6:
		await process_frame
	var pose = stage.get("_pose")
	var fps: float = pose.FPS
	var penis := stage.get("_penis") as Node3D
	var pskel := stage.get("_penis_skeleton") as Skeleton3D
	var her := stage.get("_skeleton") as Skeleton3D
	var model := stage.get("_model") as Node3D
	var male := stage.get("_male_model") as Node3D
	var mskel := stage.get("_male_skeleton") as Skeleton3D
	var shots := [
		{"tag": "t00", "frame": 630.0},
		{"tag": "t25", "frame": 636.0},
		{"tag": "t50", "frame": 642.0},
		{"tag": "t75", "frame": 648.0},
		{"tag": "c00", "frame": 646.0},
		{"tag": "c25", "frame": 650.5},
		{"tag": "c50", "frame": 655.0},
		{"tag": "c75", "frame": 659.5},
	]
	for shot in shots:
		var frame: float = shot["frame"]
		var ph: float = (frame - 630.0) / fps
		stage.set("_time", ph)
		stage._drive_motion()
		stage._update_canal(0.016)
		stage._apply_inserted_bend()
		pskel.force_update_all_bone_transforms()
		her.force_update_all_bone_transforms()
		if mskel != null:
			mskel.force_update_all_bone_transforms()
		var tag: String = shot["tag"]
		var b0: Vector3 = stage._piece_bone_world("DEF-Bone")
		var axis: Vector3 = stage.get("_piece_axis")
		var glans: Vector3 = stage._piece_glans_world(axis, b0)
		var skin: Dictionary = stage._canal_skin_target("garganta")
		var along := 0.0
		var lat := 0.0
		if not skin.is_empty():
			var rel: Vector3 = glans - skin["entry"]
			var ax: Vector3 = skin["axis"]
			along = rel.dot(ax)
			lat = (rel - ax * along).length()
		var b2: Vector3 = stage._piece_bone_world("DEF-Bone.001")
		var b1: Vector3 = stage._piece_bone_world("DEF-Bone.002")
		var bend := rad_to_deg((b1 - b0).normalized().angle_to((b2 - b1).normalized()))
		print("GLANDE ", tag, " frame ", frame, " fase ", snapped(pose._loop_phase(frame), 0.01), " frac ", snapped(pose.lip_fraction(frame), 0.01), " prof_mm ", snapped(along * 1000.0, 0.1), " lat_mm ", snapped(lat * 1000.0, 0.1), " dobra ", snapped(bend, 0.1))
		var mesh := _skinned(penis, pskel, "", true)
		_write("%s/peca_%s.bin" % [outdir, tag], mesh["pos"], mesh["idx"])
		_dump_head(model, her, "%s/cabeca_%s" % [outdir, tag])
		if male != null and mskel != null:
			var arm := _skinned(male, mskel, "arm", false)
			_write("%s/braco_%s.bin" % [outdir, tag], arm["pos"], arm["idx"])
	print("MEDIDA_DONE")
	quit(0)

func _dump_head(model: Node3D, skel: Skeleton3D, prefix: String) -> void:
	var want := {"skin.face.003": true, "skin.lips": true, "canal.garganta": true}
	for node in model.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi.mesh == null or mi.skin == null or not String(mi.name).contains("head"):
			continue
		var mesh := mi.mesh as ArrayMesh
		if mesh == null:
			continue
		var bone_of := {}
		for i in skel.get_bone_count():
			bone_of[skel.get_bone_name(i)] = i
		var xf: Array = []
		xf.resize(mi.skin.get_bind_count())
		for b in mi.skin.get_bind_count():
			var bi: int = bone_of.get(mi.skin.get_bind_name(b), -1)
			xf[b] = Transform3D.IDENTITY if bi < 0 else skel.global_transform * skel.get_bone_global_pose(bi) * mi.skin.get_bind_pose(b)
		for s in mesh.get_surface_count():
			var mat := mesh.surface_get_material(s)
			var nm := String(mat.resource_name) if mat != null else ""
			if not want.has(nm):
				continue
			var built := _surface(mesh, s, xf)
			_write("%s_%s.bin" % [prefix, nm.replace(".", "_")], built["pos"], built["idx"])

func _skinned(model: Node3D, skel: Skeleton3D, mode: String, _all: bool) -> Dictionary:
	var pos := PackedVector3Array()
	var idx := PackedInt32Array()
	var bone_of := {}
	for i in skel.get_bone_count():
		bone_of[skel.get_bone_name(i)] = i
	for node in model.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi.mesh == null or mi.skin == null or not (mi.mesh is ArrayMesh):
			continue
		if mode == "arm" and not String(mi.name).contains("body"):
			continue
		var mesh := mi.mesh as ArrayMesh
		var xf: Array = []
		xf.resize(mi.skin.get_bind_count())
		var bind_name: Array = []
		for b in mi.skin.get_bind_count():
			var bname := mi.skin.get_bind_name(b)
			bind_name.append(bname)
			var bi: int = bone_of.get(bname, -1)
			xf[b] = Transform3D.IDENTITY if bi < 0 else skel.global_transform * skel.get_bone_global_pose(bi) * mi.skin.get_bind_pose(b)
		for s in mesh.get_surface_count():
			if mode == "arm":
				var mat := mesh.surface_get_material(s)
				var nm := String(mat.resource_name) if mat != null else ""
				if nm != "skin.sam.001":
					continue
			var arr: Array = mesh.surface_get_arrays(s)
			var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var bones: PackedInt32Array = arr[Mesh.ARRAY_BONES]
			var weights: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS]
			var indices: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
			var map := PackedInt32Array()
			map.resize(verts.size())
			for i in verts.size():
				map[i] = -1
				var p := Vector3.ZERO
				var wsum := 0.0
				var keep := mode != "arm"
				var best_w := 0.0
				var best_n := ""
				for k in 4:
					var w: float = weights[i * 4 + k]
					if w < 0.001:
						continue
					var bi: int = bones[i * 4 + k]
					p += (xf[bi] * verts[i]) * w
					wsum += w
					if mode == "arm" and w > best_w:
						best_w = w
						best_n = String(bind_name[bi])
				if mode == "arm":
					keep = _arm_bone(best_n)
				if not keep:
					continue
				map[i] = pos.size()
				pos.append(p / wsum if wsum > 0.0 else verts[i])
			if indices.size() == 0:
				continue
			for j in range(0, indices.size(), 3):
				var a := map[indices[j]]
				var b := map[indices[j + 1]]
				var c := map[indices[j + 2]]
				if a >= 0 and b >= 0 and c >= 0:
					idx.append(a)
					idx.append(b)
					idx.append(c)
	return {"pos": pos, "idx": idx}

func _arm_bone(n: String) -> bool:
	return n.contains("upper_arm") or n.contains("forearm") or n.contains("hand") or n.contains("f_index") or n.contains("f_middle") or n.contains("f_ring") or n.contains("f_pinky") or n.contains("thumb") or n.contains("shoulder")

func _surface(mesh: ArrayMesh, s: int, xf: Array) -> Dictionary:
	var arr: Array = mesh.surface_get_arrays(s)
	var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var bones: PackedInt32Array = arr[Mesh.ARRAY_BONES]
	var weights: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS]
	var indices: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
	var pos := PackedVector3Array()
	for i in verts.size():
		var p := Vector3.ZERO
		var wsum := 0.0
		for k in 4:
			var w: float = weights[i * 4 + k]
			if w < 0.001:
				continue
			p += (xf[bones[i * 4 + k]] * verts[i]) * w
			wsum += w
		pos.append(p / wsum if wsum > 0.0 else verts[i])
	return {"pos": pos, "idx": indices}

func _write(path: String, pos: PackedVector3Array, idx: PackedInt32Array) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_32(pos.size())
	for p in pos:
		f.store_float(p.x)
		f.store_float(p.y)
		f.store_float(p.z)
	f.store_32(idx.size())
	for i in idx:
		f.store_32(i)
	f.close()
