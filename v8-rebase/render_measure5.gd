extends SceneTree
## Corpo Redondo (agente medida 2) — verificacao visual no Godot (HEAD 12a75ce).
## Renders pelo caminho REAL do palco (PoseRegistry -> pose_stage.tscn),
## motion OFF, cameras miradas na pelve (DEF-pelvis.L/R media, espaco do
## palco): frente (+Z), traseira (-Z), lado (+X) + close traseiro;
## roupa ON e OFF (toggle proprio do palco).
## Uso (sob Xvfb, no diretorio DynamicInteraction/game/):
##   xvfb-run -a <godot> --script <este arquivo> -- [pose_id ...]
## Saida: measure2-out/renders/<pose>_{front,rear,side,rearclose}_{on,off}.png
const OUT_DIR := "/home/hatch/workspace/rose-1.4.10/phase-2-2/scratch/corpo-redondo-measure5-v8/measure5-out/renders"
const PoseRegistry := preload("res://ui/menu_v2/pose_registry.gd")
const ALL_POSES := ["base", "ride", "ass", "amazon", "boner", "cum", "blow"]


func _init() -> void:
	_run.call_deferred()


func _pelvis_pos(skel: Skeleton3D) -> Vector3:
	var li := skel.find_bone("DEF-pelvis.L")
	var ri := skel.find_bone("DEF-pelvis.R")
	var pl := skel.get_bone_global_pose(li).origin
	var pr := skel.get_bone_global_pose(ri).origin
	var mid := (pl + pr) * 0.5
	return skel.global_transform * mid


## Quadro da pelve (mesma construcao da medicao): X = eixo transverso
## dos ombros, Y = eixo do tronco, Z = X x Y (frente da personagem).
## Devolve (pelve, frente, esquerda) no espaco do palco.
func _pelvis_frame(skel: Skeleton3D) -> Array:
	var sl := skel.global_transform * skel.get_bone_global_pose(skel.find_bone("DEF-shoulder.L")).origin
	var sr := skel.global_transform * skel.get_bone_global_pose(skel.find_bone("DEF-shoulder.R")).origin
	var sp := skel.global_transform * skel.get_bone_global_pose(skel.find_bone("DEF-spine")).origin
	var sp6 := skel.global_transform * skel.get_bone_global_pose(skel.find_bone("DEF-spine.006")).origin
	var x := (sl - sr).normalized()
	var y := (sp6 - sp)
	y = (y - x * y.dot(x)).normalized()
	var z := x.cross(y).normalized()
	return [_pelvis_pos(skel), z, x]


func _shot(vp: SubViewport, cam: Camera3D, pos: Vector3, look: Vector3, prefix: String) -> void:
	cam.position = pos
	cam.look_at(look, Vector3.UP)
	for i in 12:
		await process_frame
	var img: Image = vp.get_texture().get_image()
	print("[RenderM2] -> %s.png (err=%d)" % [prefix, img.save_png(OUT_DIR + "/" + prefix + ".png")])


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(OUT_DIR)
	var wanted: Array = OS.get_cmdline_user_args()
	if wanted.is_empty():
		wanted = ALL_POSES
	for pose_id in wanted:
		var script_path := ""
		for pose in PoseRegistry.get_poses():
			if pose["id"] == pose_id:
				script_path = pose["script_path"]
		if script_path == "":
			print("[RenderM2] FAIL %s: nao encontrada" % pose_id)
			continue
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
		var pf := _pelvis_frame(skel)
		var pel: Vector3 = pf[0]
		var fwd: Vector3 = pf[1]
		var left: Vector3 = pf[2]
		print("[RenderM2] %s pelve no palco: %s frente: %s" % [pose_id, str(pel), str(fwd)])
		var aff = stage.get("_affordances")
		if aff != null:
			aff.visible = false
		# --- roupa ON ---
		await _shot(vp, cam, pel - fwd * 2.4 + Vector3(0, 0.15, 0), pel, "%s_rear_on" % pose_id)
		await _shot(vp, cam, pel + fwd * 2.4 + Vector3(0, 0.15, 0), pel, "%s_front_on" % pose_id)
		if pose_id == "ride" or pose_id == "base":
			await _shot(vp, cam, pel + left * 2.4 + Vector3(0, 0.15, 0), pel, "%s_side_on" % pose_id)
			await _shot(vp, cam, pel - fwd * 0.9 + Vector3(0, 0.10, 0), pel + Vector3(0, 0.02, 0), "%s_rearclose_on" % pose_id)
		# --- roupa OFF (toggle proprio do palco) ---
		stage._on_clothes_pressed()
		for i in 6:
			await process_frame
		await _shot(vp, cam, pel - fwd * 2.4 + Vector3(0, 0.15, 0), pel, "%s_rear_off" % pose_id)
		await _shot(vp, cam, pel + fwd * 2.4 + Vector3(0, 0.15, 0), pel, "%s_front_off" % pose_id)
		if pose_id == "ride" or pose_id == "base":
			await _shot(vp, cam, pel + left * 2.4 + Vector3(0, 0.15, 0), pel, "%s_side_off" % pose_id)
			await _shot(vp, cam, pel - fwd * 0.9 + Vector3(0, 0.10, 0), pel + Vector3(0, 0.02, 0), "%s_rearclose_off" % pose_id)
		vp.queue_free()
		for i in 2:
			await process_frame
	print("[RenderM2] done")
	quit()
