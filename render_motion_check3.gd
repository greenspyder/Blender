extends SceneTree
## Corpo Redondo (agente medida 3) — rasgo central, segunda rodada.
## O agente medida 2 nao reproduziu o rasgo headless; os closes em
## movimento dele ficaram frouxos (0,9 m, FOV padrao). Este script usa
## closes BEM mais apertados (0,5 m + superclose 0,32 m, FOV 30-35),
## 8 fases do ciclo (0,6 Hz), poses ride/amazon/cum, roupa OFF e ON
## (o vestido e suspeito: cobre a bunda na base e sobe na ride).
## Uso (sob Xvfb, no diretorio DynamicInteraction/game/):
##   xvfb-run -a <godot> --script <este arquivo> -- [pose_id ...]
## Saida: measure3-out/renders/<pose>_motion3_f<NN>_{close,super}_{off,on}.png
const OUT_DIR := "/home/hatch/workspace/rose-1.4.10/phase-2-2/scratch/corpo-redondo-measure3/measure3-out/renders"
const PoseRegistry := preload("res://ui/menu_v2/pose_registry.gd")
const ALL_POSES := ["ride", "amazon", "cum"]


func _init() -> void:
	_run.call_deferred()


func _pelvis_frame(skel: Skeleton3D) -> Array:
	var li := skel.find_bone("DEF-pelvis.L")
	var ri := skel.find_bone("DEF-pelvis.R")
	var pl := skel.get_bone_global_pose(li).origin
	var pr := skel.get_bone_global_pose(ri).origin
	var mid := (pl + pr) * 0.5
	var pel: Vector3 = skel.global_transform * mid
	var sl := skel.global_transform * skel.get_bone_global_pose(skel.find_bone("DEF-shoulder.L")).origin
	var sr := skel.global_transform * skel.get_bone_global_pose(skel.find_bone("DEF-shoulder.R")).origin
	var sp := skel.global_transform * skel.get_bone_global_pose(skel.find_bone("DEF-spine")).origin
	var sp6 := skel.global_transform * skel.get_bone_global_pose(skel.find_bone("DEF-spine.006")).origin
	var x := (sl - sr).normalized()
	var y := (sp6 - sp)
	y = (y - x * y.dot(x)).normalized()
	var z := x.cross(y).normalized()
	return [pel, z, x, y]


func _shot(vp: SubViewport, cam: Camera3D, pos: Vector3, look: Vector3, prefix: String) -> void:
	cam.position = pos
	cam.look_at(look, Vector3.UP)
	for i in 8:
		await process_frame
	var img: Image = vp.get_texture().get_image()
	print("[RenderMotion3] -> %s.png (err=%d)" % [prefix, img.save_png(OUT_DIR + "/" + prefix + ".png")])


func _run_pose(pose_id: String) -> void:
	var script_path := ""
	for pose in PoseRegistry.get_poses():
		if pose["id"] == pose_id:
			script_path = pose["script_path"]
	if script_path == "":
		print("[RenderMotion3] FAIL %s: nao encontrada" % pose_id)
		return
	var packed: PackedScene = load("res://ui/menu_v2/pose_stage.tscn")
	var stage: Node = packed.instantiate()
	stage.set_meta("pose_id", pose_id)
	stage.set_meta("pose_script_path", script_path)
	var vp := SubViewport.new()
	vp.size = Vector2i(960, 720)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp.transparent_bg = false
	root.add_child(vp)
	vp.add_child(stage)
	for i in 3:
		await process_frame
	var skel: Skeleton3D = stage.get("_skeleton")
	var cam: Camera3D = stage.get_node("Camera3D")
	var aff = stage.get("_affordances")
	if aff != null:
		aff.visible = false
	# roupa OFF primeiro
	stage._on_clothes_pressed()
	for i in 6:
		await process_frame
	stage.set_process(true)
	# 8 fases do ciclo de 0,6 Hz (~100 frames/ciclo a 60 fps): 12-13 frames/fase
	for k in 8:
		for i in 12:
			await process_frame
		var pf := _pelvis_frame(skel)
		var pel: Vector3 = pf[0]
		var fwd: Vector3 = pf[1]
		var up: Vector3 = pf[3]
		# close apertado: 0,5 m atras, FOV 35, mira no centro da fenda
		cam.fov = 35.0
		await _shot(vp, cam, pel - fwd * 0.5 + up * 0.06, pel + up * 0.02, "%s_motion3_f%02d_close_off" % [pose_id, k])
		# superclose: 0,32 m, FOV 30
		cam.fov = 30.0
		await _shot(vp, cam, pel - fwd * 0.32 + up * 0.04, pel, "%s_motion3_f%02d_super_off" % [pose_id, k])
	# roupa ON: mais 4 fases (0, 2, 4, 6) no close apertado
	stage.set_process(false)
	stage._on_clothes_pressed()
	for i in 6:
		await process_frame
	stage.set_process(true)
	for k in 4:
		for i in 25:
			await process_frame
		var pf2 := _pelvis_frame(skel)
		var pel2: Vector3 = pf2[0]
		var fwd2: Vector3 = pf2[1]
		var up2: Vector3 = pf2[3]
		cam.fov = 35.0
		await _shot(vp, cam, pel2 - fwd2 * 0.5 + up2 * 0.06, pel2 + up2 * 0.02, "%s_motion3_f%02d_close_on" % [pose_id, k * 2])
	vp.queue_free()
	for i in 2:
		await process_frame


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(OUT_DIR)
	var wanted: Array = OS.get_cmdline_user_args()
	if wanted.is_empty():
		wanted = ALL_POSES
	for pose_id in wanted:
		await _run_pose(pose_id)
	print("[RenderMotion3] done")
	quit()
