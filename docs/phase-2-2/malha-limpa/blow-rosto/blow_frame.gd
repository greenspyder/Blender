extends SceneTree
const IA = preload("res://ui/menu_v2/internal_anatomy.gd")
## Blow quadro real. Arg: outdir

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
	stage.set("_motion_on", false)
	root.add_child(stage)
	for _i in 6:
		await process_frame
	var erection = stage.get("_erection")
	print("HARD ", erection.hardness if erection != null else -1)
	var penis := stage.get("_penis") as Node3D
	var pskel := stage.get("_penis_skeleton") as Skeleton3D
	var her := stage.get("_skeleton") as Skeleton3D
	var model := stage.get("_model") as Node3D
	var male := stage.get("_male_model") as Node3D
	var mskel := stage.get("_male_skeleton") as Skeleton3D
	for ph in [0.0, 0.25, 0.5, 0.75]:
		stage.set("_time", ph)
		stage._drive_motion()
		stage._update_canal(0.016)
		stage._apply_inserted_bend()
		pskel.force_update_all_bone_transforms()
		her.force_update_all_bone_transforms()
		if mskel != null:
			mskel.force_update_all_bone_transforms()
		var tag := "%02d" % int(ph * 100)
		var b0: Vector3 = stage._piece_bone_world("DEF-Bone")
		var b2: Vector3 = stage._piece_bone_world("DEF-Bone.001")
		var mesh := _skinned(penis, pskel, "", true)
		var glans := _glans(mesh["pos"], b0, (b2 - b0).normalized())
		var skin: Dictionary = stage._canal_skin_target("garganta")
		var rel: Vector3 = glans - skin["entry"]
		var ax: Vector3 = skin["axis"]
		var along := rel.dot(ax)
		var lat := (rel - ax * along).length()
		var b1: Vector3 = stage._piece_bone_world("DEF-Bone.002")
		var bend := rad_to_deg((b1 - b0).normalized().angle_to((b2 - b1).normalized()))
		print("GLANDE ph ", ph, " prof_mm ", snapped(along * 1000.0, 0.1), " lat_mm ", snapped(lat * 1000.0, 0.1), " dobra ", snapped(bend, 0.1), " nvert ", mesh["pos"].size(), " nidx ", mesh["idx"].size())
		_write("%s/peca_%s.bin" % [outdir, tag], mesh["pos"], mesh["idx"])
		_dump_head(model, her, "%s/cabeca_%s" % [outdir, tag])
		if male != null and mskel != null:
			var arm := _skinned(male, mskel, "arm", false)
			_write("%s/braco_%s.bin" % [outdir, tag], arm["pos"], arm["idx"])
			print("BRACO ph ", ph, " nvert ", arm["pos"].size(), " nidx ", arm["idx"].size())
			_hands(mskel, her)
	print("FRAME_DONE")
	quit(0)

func _hands(mskel: Skeleton3D, her: Skeleton3D) -> void:
	var hi := her.find_bone("DEF-spine.006")
	var head: Vector3 = her.to_global(her.get_bone_global_pose(hi).origin)
	var hb: Basis = her.global_transform.basis * her.get_bone_global_pose(hi).basis
	print("  HEAD ", head, " y ", hb.y.normalized(), " z ", hb.z.normalized())
	for side in ["L", "R"]:
		var hand := _bw(mskel, "DEF-hand." + side)
		var fore := _bw(mskel, "DEF-forearm." + side)
		var up := _bw(mskel, "DEF-upper_arm." + side)
		var mid := _bw(mskel, "DEF-f_middle.03." + side)
		print("  ", side, " mao_cabeca_mm ", snapped(hand.distance_to(head) * 1000.0, 1.0), " antebraco_cabeca_mm ", snapped(fore.distance_to(head) * 1000.0, 1.0), " braco_cabeca_mm ", snapped(up.distance_to(head) * 1000.0, 1.0), " ponta_dedo_cabeca_mm ", snapped(mid.distance_to(head) * 1000.0, 1.0))
		print("    hand ", hand, " fore ", fore)

func _bw(skel: Skeleton3D, name: String) -> Vector3:
	var i := skel.find_bone(name)
	if i < 0:
		return Vector3.ZERO
	return skel.to_global(skel.get_bone_global_pose(i).origin)

func _glans(pos: PackedVector3Array, base_b: Vector3, paxis: Vector3) -> Vector3:
	var max_s := -1e9
	for p in pos:
		max_s = maxf(max_s, (p - base_b).dot(paxis))
	var acc := Vector3.ZERO
	var n := 0
	for p in pos:
		if (p - base_b).dot(paxis) > max_s - 0.008:
			acc += p
			n += 1
	return acc / float(maxi(n, 1))

func _dump_head(model: Node3D, skel: Skeleton3D, prefix: String) -> void:
	var want := {"skin.face.003": true, "skin.lips": true, "mouth": true, "canal.garganta": true, "eyelashes.002": true}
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
