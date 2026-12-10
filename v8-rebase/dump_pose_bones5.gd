extends SceneTree
## Corpo Redondo (agente medida 2) — dump das globais dos ossos da Hibana
## no palco REAL (PoseRegistry -> pose_stage.tscn, BASE_POSE aplicada,
## motion OFF), por pose + repouso direto do GLB.
##
## Uso (no diretorio DynamicInteraction/game/):
##   <godot> --headless --script <este arquivo>
## Saida: measure2-out/bones/<pose>.json com, por osso: nome, pai,
## global_pose e global_rest (espaco do esqueleto Godot), mais a
## transform global do esqueleto e, no rest, os bind poses do Skin e
## os primeiros vertices/pesos da superficie 0 do body_011.
const PoseRegistry := preload("res://ui/menu_v2/pose_registry.gd")
const OUT_DIR := "/home/hatch/workspace/rose-1.4.10/phase-2-2/scratch/corpo-redondo-measure5-v8/measure5-out/bones"
const POSES := ["base", "ride", "ass", "amazon", "boner", "cum", "blow"]


func _init() -> void:
	_run.call_deferred()


func _xf(t: Transform3D) -> Dictionary:
	var b := t.basis
	return {
		"origin": [t.origin.x, t.origin.y, t.origin.z],
		"basis": [b.x.x, b.x.y, b.x.z, b.y.x, b.y.y, b.y.z, b.z.x, b.z.y, b.z.z],
	}


func _find_skeleton(n: Node) -> Skeleton3D:
	var stack: Array[Node] = [n]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is Skeleton3D:
			return cur
		for c in cur.get_children():
			stack.append(c)
	return null


func _find_mi(n: Node, wanted: String) -> MeshInstance3D:
	var stack: Array[Node] = [n]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is MeshInstance3D and (cur as MeshInstance3D).name == wanted:
			return cur
		for c in cur.get_children():
			stack.append(c)
	return null


func _dump_bones(skel: Skeleton3D, label: String, extra: Dictionary) -> void:
	if skel == null:
		print("[DumpBones] FAIL %s: sem esqueleto" % label)
		return
	var bones: Array = []
	var n := skel.get_bone_count()
	for i in n:
		bones.append({
			"name": skel.get_bone_name(i),
			"parent": skel.get_bone_parent(i),
			"global_pose": _xf(skel.get_bone_global_pose(i)),
			"global_rest": _xf(skel.get_bone_global_rest(i)),
		})
	var out := {
		"label": label,
		"bone_count": n,
		"skeleton_global": _xf(skel.global_transform),
		"bones": bones,
	}
	for k in extra.keys():
		out[k] = extra[k]
	var path := OUT_DIR + "/" + label + ".json"
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(JSON.stringify(out))
	f.close()
	print("[DumpBones] %s: %d ossos -> %s" % [label, n, path])


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(OUT_DIR)
	# --- repouso direto do GLB (sem palco) ---
	var glb := load("res://assets/hibana.glb") as PackedScene
	if glb == null:
		print("[DumpBones] FAIL: hibana.glb nao carregou")
		quit()
		return
	var inst := glb.instantiate()
	root.add_child(inst)
	for i in 3:
		await process_frame
	var skel0 := _find_skeleton(inst)
	var extra0: Dictionary = {}
	var mi0 := _find_mi(inst, "body_011")
	if mi0 != null:
		extra0["body_011_global"] = _xf(mi0.global_transform)
		extra0["body_011_local_to_skeleton"] = _xf(skel0.global_transform.affine_inverse() * mi0.global_transform)
		var mesh := mi0.mesh as ArrayMesh
		extra0["body_surfaces"] = mesh.get_surface_count()
		var a0 := mesh.surface_get_arrays(0)
		var verts: PackedVector3Array = a0[Mesh.ARRAY_VERTEX]
		var bones_arr: PackedInt32Array = a0[Mesh.ARRAY_BONES]
		var wts: PackedFloat32Array = a0[Mesh.ARRAY_WEIGHTS]
		extra0["surf0_nverts"] = verts.size()
		var first_v: Array = []
		for k in mini(3, verts.size()):
			first_v.append([verts[k].x, verts[k].y, verts[k].z])
		extra0["surf0_first_verts"] = first_v
		var first_b: Array = []
		for k in mini(12, bones_arr.size()):
			first_b.append(bones_arr[k])
		extra0["surf0_first_bones"] = first_b
		var first_w: Array = []
		for k in mini(12, wts.size()):
			first_w.append(wts[k])
		extra0["surf0_first_weights"] = first_w
		var skin := mi0.skin as Skin
		if skin != null:
			extra0["skin_bind_count"] = skin.get_bind_count()
			var binds: Array = []
			for bi in skin.get_bind_count():
				binds.append({
					"bone": skin.get_bind_bone(bi),
					"name": skin.get_bind_name(bi),
					"pose": _xf(skin.get_bind_pose(bi)),
				})
			extra0["skin_binds"] = binds
		else:
			extra0["skin_bind_count"] = -1
	_dump_bones(skel0, "rest", extra0)
	inst.queue_free()
	for i in 2:
		await process_frame
	# --- poses no palco real ---
	for pose_id in POSES:
		var script_path := ""
		for pose in PoseRegistry.get_poses():
			if pose["id"] == pose_id:
				script_path = pose["script_path"]
		if script_path == "":
			print("[DumpBones] FAIL %s: nao encontrada no PoseRegistry" % pose_id)
			continue
		var packed: PackedScene = load("res://ui/menu_v2/pose_stage.tscn")
		var stage: Node = packed.instantiate()
		stage.set_meta("pose_id", pose_id)
		stage.set_meta("pose_script_path", script_path)
		stage.set_process(false)
		var vp := SubViewport.new()
		vp.size = Vector2i(640, 480)
		vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		root.add_child(vp)
		vp.add_child(stage)
		stage.set_process(false)
		for i in 3:
			await process_frame
		var skel: Skeleton3D = stage.get("_skeleton")
		var extra: Dictionary = {}
		if skel != null:
			var mi := _find_mi(stage, "body_011")
			if mi != null:
				extra["body_011_global"] = _xf(mi.global_transform)
			var base: Dictionary = stage.get("_base_pose")
			extra["base_pose_bones"] = base.size()
		_dump_bones(skel, pose_id, extra)
		vp.queue_free()
		for i in 2:
			await process_frame
	print("[DumpBones] done")
	quit()
