extends SceneTree
## Diagnostico rapido: qual direcao e a traseira da `cum` com motion OFF?
## Tira 4 shots estaticos do quadro da pelve: -fwd (rear), +fwd (front),
## -fwd por baixo (camera abaixo da pelve olhando para cima) e topo.
## Uso (sob Xvfb, no diretorio DynamicInteraction/game/):
##   xvfb-run -a <godot> --script <este arquivo>
const OUT_DIR := "/home/hatch/workspace/rose-1.4.10/phase-2-2/scratch/corpo-redondo-measure3/measure3-out/renders"
const PoseRegistry := preload("res://ui/menu_v2/pose_registry.gd")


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
	for i in 10:
		await process_frame
	var img: Image = vp.get_texture().get_image()
	print("[DiagCum] -> %s.png (err=%d)" % [prefix, img.save_png(OUT_DIR + "/" + prefix + ".png")])


func _run() -> void:
	var pose_id := "cum"
	var script_path := ""
	for pose in PoseRegistry.get_poses():
		if pose["id"] == pose_id:
			script_path = pose["script_path"]
	var packed: PackedScene = load("res://ui/menu_v2/pose_stage.tscn")
	var stage: Node = packed.instantiate()
	stage.set_meta("pose_id", pose_id)
	stage.set_meta("pose_script_path", script_path)
	stage.set_process(false)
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
	stage._on_clothes_pressed()
	for i in 6:
		await process_frame
	var pf := _pelvis_frame(skel)
	var pel: Vector3 = pf[0]
	var fwd: Vector3 = pf[1]
	var left: Vector3 = pf[2]
	var up: Vector3 = pf[3]
	print("[DiagCum] pel=%s fwd=%s left=%s up=%s" % [str(pel), str(fwd), str(left), str(up)])
	cam.fov = 35.0
	await _shot(vp, cam, pel - fwd * 0.5 + up * 0.06, pel, "cum_diag_minusfwd_close")
	await _shot(vp, cam, pel + fwd * 0.5 + up * 0.06, pel, "cum_diag_plusfwd_close")
	await _shot(vp, cam, pel - fwd * 0.5 + Vector3(0, -0.35, 0), pel + Vector3(0, -0.05, 0), "cum_diag_lowrear_close")
	await _shot(vp, cam, pel + Vector3(0, 0.6, 0), pel, "cum_diag_top_close")
	print("[DiagCum] done")
	quit()
