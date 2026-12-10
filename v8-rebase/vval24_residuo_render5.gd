extends SceneTree
## Renders residuo V-VAL-24 (Fidelidade V30) — HEAD bd32208, reposicao.
## Fases residuais ph 0.0 e ph 0.5, peca ON vs OFF (controle), closes
## mirando a PONTA DA MALHA (mesmo enquadramento do render residuo).
## v2: drive inline (padrao do render residuo que funcionou), 3 frames
## por shot e viewport 640x480 (llvmpipe sob carga de ~25 agentes).
## Uso (sob Xvfb, --path wt46):
##   xvfb-run -a <godot> --path <wt46> --script <este arquivo> -- ride vval24_ph
const OUT_DIR := "/home/hatch/workspace/rose-1.4.10/phase-2-2/scratch/corpo-redondo-measure5-v8/measure5-out/renders"
const PoseRegistry := preload("res://ui/menu_v2/pose_registry.gd")

var _pose_id := "ride"
var _prefix := "vval24_ph"

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() >= 1:
		_pose_id = args[0]
	if args.size() >= 2:
		_prefix = args[1]
	_run.call_deferred()

func _load_stage(pose_id: String) -> Node:
	var script_path := ""
	for pose in PoseRegistry.get_poses():
		if pose["id"] == pose_id:
			script_path = pose["script_path"]
	assert(script_path != "", pose_id + " nao encontrada no PoseRegistry")
	var packed: PackedScene = load("res://ui/menu_v2/pose_stage.tscn")
	var stage: Node = packed.instantiate()
	stage.set_meta("pose_id", pose_id)
	stage.set_meta("pose_script_path", script_path)
	stage.set_process(false)
	var vp := SubViewport.new()
	vp.size = Vector2i(640, 480)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp.transparent_bg = false
	root.add_child(vp)
	vp.add_child(stage)
	stage.set_process(false)
	return stage

func _vp_of(stage: Node) -> SubViewport:
	return stage.get_parent() as SubViewport

func _shot(stage: Node, cam: Camera3D, eye: Vector3, target: Vector3, tag: String) -> void:
	cam.position = eye
	cam.look_at(target, Vector3.UP)
	for i in 3:
		await process_frame
	var vp := _vp_of(stage)
	var img: Image = vp.get_texture().get_image()
	var err := img.save_png(OUT_DIR + "/" + _prefix + "_" + tag + ".png")
	print("[ResPh0] -> %s_%s.png (err=%d)" % [_prefix, tag, err])

func _bw(skel: Skeleton3D, b: String) -> Vector3:
	var idx := skel.find_bone(b)
	if idx < 0:
		return Vector3.INF
	return skel.global_transform * skel.get_bone_global_pose(idx).origin

func _meshtip(stage: Node) -> Vector3:
	var penis: Node = stage.get("_penis")
	var pskel: Skeleton3D = stage.get("_penis_skeleton")
	if penis == null or pskel == null:
		return Vector3.INF
	var base := _bw(pskel, "DEF-Bone")
	var b001 := _bw(pskel, "Bone.001")
	var axis := (b001 - base).normalized()
	var best := Vector3.INF
	var best_along := -1e9
	for mi in penis.find_children("*", "MeshInstance3D", true, false):
		var mesh: ArrayMesh = mi.mesh as ArrayMesh
		var skin: Skin = mi.skin
		if mesh == null or skin == null:
			continue
		for s in mesh.get_surface_count():
			var arrays: Array = mesh.surface_get_arrays(s)
			if arrays.is_empty():
				continue
			var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
			var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
			if verts.is_empty() or bones.is_empty():
				continue
			for vi in verts.size():
				var p := Vector3.ZERO
				for k in 4:
					var w: float = weights[vi * 4 + k]
					if w <= 0.0:
						continue
					var j: int = bones[vi * 4 + k]
					p += (pskel.get_bone_global_pose(j) * skin.get_bind_pose(j)) * verts[vi] * w
				var w := pskel.global_transform * p
				var along := (w - base).dot(axis) * 1000.0
				if along > best_along:
					best_along = along
					best = w
	return best

func _closes(stage: Node, cam: Camera3D, tip: Vector3, tag: String) -> void:
	await _shot(stage, cam, tip + Vector3(0.55, 0.10, 0.0), tip, tag + "_close_side")
	await _shot(stage, cam, tip + Vector3(0.0, 0.15, -0.55), tip, tag + "_close_rear")
	await _shot(stage, cam, tip + Vector3(0.45, -0.25, 0.45), tip, tag + "_close_low34")

func _run() -> void:
	var stage := _load_stage(_pose_id)
	for i in 3:
		await process_frame
	stage.call("_on_affordance_pressed")
	var cam: Camera3D = stage.get_node("Camera3D")
	for i in 3:
		await process_frame
	stage.call("_on_clothes_pressed")
	for i in 3:
		await process_frame
	print("[ResPh0] roupa OFF, _clothes_on=%s" % str(stage.get("_clothes_on")))
	var period := 1.0 / 0.6
	# ph 0.0, peca ON (pico do residuo: +13,4 mm).
	print("[ResPh0] drive ph0.0 ...")
	stage.set_process(false)
	stage.set("_time", 0.0 * period)
	stage.call("_drive_motion")
	for i in 3:
		await process_frame
	var tip0 := _meshtip(stage)
	print("[ResPh0] tip ph0.0=%s" % str(tip0))
	await _closes(stage, cam, tip0, "ph0_on")
	# ph 0.0, peca OFF (controle).
	(stage.get("_penis") as Node3D).visible = false
	await _closes(stage, cam, tip0, "ph0_off")
	(stage.get("_penis") as Node3D).visible = true
	# ph 0.5, peca OFF (controle do segundo residuo: +7,3 mm).
	print("[ResPh0] drive ph0.5 ...")
	stage.set("_time", 0.5 * period)
	stage.call("_drive_motion")
	for i in 3:
		await process_frame
	var tip5 := _meshtip(stage)
	print("[ResPh0] tip ph0.5=%s" % str(tip5))
	(stage.get("_penis") as Node3D).visible = false
	await _closes(stage, cam, tip5, "ph5_off")
	# ph 0.5, peca ON (segundo residuo com a peca visivel — fecha os 12 closes).
	(stage.get("_penis") as Node3D).visible = true
	await _closes(stage, cam, tip5, "ph5_on")
	print("[ResPh0] done %s" % _pose_id)
	quit()
