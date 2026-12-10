extends SceneTree
## Corpo Redondo (agente medida 3) — correcao do close da `cum` em movimento.
## O render_motion_check3.gd recalculava o quadro da pelve a cada fase;
## na `cum` o quadro gira com o movimento e a camera foi parar na FRENTE
## dela (peito/peca), nao na fenda. Aqui a direcao traseira e fixada no
## quadro com motion OFF (o mesmo do render estatico, que enquadra a
## traseira corretamente) e so a POSICAO da pelve e seguida por fase.
## Uso (sob Xvfb, no diretorio DynamicInteraction/game/):
##   xvfb-run -a <godot> --script <este arquivo>
## Saida: measure3-out/renders/cum_motion3fix_f<NN>_{close,super}_off.png
const OUT_DIR := "/home/hatch/workspace/rose-1.4.10/phase-2-2/scratch/corpo-redondo-measure3/measure3-out/renders"
const PoseRegistry := preload("res://ui/menu_v2/pose_registry.gd")


func _init() -> void:
	_run.call_deferred()


func _pelvis_pos(skel: Skeleton3D) -> Vector3:
	var li := skel.find_bone("DEF-pelvis.L")
	var ri := skel.find_bone("DEF-pelvis.R")
	var pl := skel.get_bone_global_pose(li).origin
	var pr := skel.get_bone_global_pose(ri).origin
	var mid := (pl + pr) * 0.5
	return skel.global_transform * mid


func _pelvis_frame(skel: Skeleton3D) -> Array:
	var pel := _pelvis_pos(skel)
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
	print("[RenderMotionFix] -> %s.png (err=%d)" % [prefix, img.save_png(OUT_DIR + "/" + prefix + ".png")])


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(OUT_DIR)
	var pose_id := "cum"
	var script_path := ""
	for pose in PoseRegistry.get_poses():
		if pose["id"] == pose_id:
			script_path = pose["script_path"]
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
	stage.set_process(false)
	for i in 3:
		await process_frame
	var skel: Skeleton3D = stage.get("_skeleton")
	var cam: Camera3D = stage.get_node("Camera3D")
	var aff = stage.get("_affordances")
	if aff != null:
		aff.visible = false
	# quadro FIXO com motion OFF (direcao traseira correta do estatico)
	var pf0 := _pelvis_frame(skel)
	var fwd0: Vector3 = pf0[1]
	var up0: Vector3 = pf0[3]
	print("[RenderMotionFix] cum quadro fixo: fwd=%s up=%s" % [str(fwd0), str(up0)])
	stage._on_clothes_pressed()
	for i in 6:
		await process_frame
	stage.set_process(true)
	for k in 8:
		for i in 12:
			await process_frame
		var pel: Vector3 = _pelvis_pos(skel)
		cam.fov = 35.0
		await _shot(vp, cam, pel - fwd0 * 0.5 + up0 * 0.06, pel + up0 * 0.02, "cum_motion3fix_f%02d_close_off" % k)
		cam.fov = 30.0
		await _shot(vp, cam, pel - fwd0 * 0.32 + up0 * 0.04, pel, "cum_motion3fix_f%02d_super_off" % k)
	vp.queue_free()
	for i in 2:
		await process_frame
	print("[RenderMotionFix] done")
	quit()
