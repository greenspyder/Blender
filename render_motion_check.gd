extends SceneTree
## Corpo Redondo (agente medida 2) — rasgo central do 2fd5d1d em MOVIMENTO.
## O Lucas viu a bunda "rasgada na regiao central" no PC; nos renders
## estaticos (base pose) o rasgo nao aparece. Este script roda o ciclo
## da ride (0,6 Hz, periodo 1,667 s) e tira close traseiro em 4 fases,
## para ver se o rasgo aparece no meio do ciclo (quando a fenda abre).
## Uso (sob Xvfb, no diretorio DynamicInteraction/game/):
##   xvfb-run -a <godot> --script <este arquivo> -- [pose_id]
## Saida: measure2-out/renders/<pose>_motion_f<NN>_rearclose_off.png
const OUT_DIR := "/home/hatch/workspace/rose-1.4.10/phase-2-2/scratch/corpo-redondo-measure2/measure2-out/renders"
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
	return [pel, z, x]


func _shot(vp: SubViewport, cam: Camera3D, pos: Vector3, look: Vector3, prefix: String) -> void:
	cam.position = pos
	cam.look_at(look, Vector3.UP)
	for i in 6:
		await process_frame
	var img: Image = vp.get_texture().get_image()
	print("[RenderMotion] -> %s.png (err=%d)" % [prefix, img.save_png(OUT_DIR + "/" + prefix + ".png")])


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(OUT_DIR)
	var pose_id := "ride"
	var args := OS.get_cmdline_user_args()
	if args.size() >= 1:
		pose_id = args[0]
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
	# motion ON (o _process do palco roda o ciclo); close traseiro em 4 fases
	# do ciclo de 0,6 Hz (~100 frames/ciclo a 60 fps).
	stage.set_process(true)
	var pf := _pelvis_frame(skel)
	var pel: Vector3 = pf[0]
	var fwd: Vector3 = pf[1]
	for k in 4:
		for i in 25:
			await process_frame
		pf = _pelvis_frame(skel)
		pel = pf[0]
		fwd = pf[1]
		await _shot(vp, cam, pel - fwd * 0.9 + Vector3(0, 0.10, 0), pel + Vector3(0, 0.02, 0), "%s_motion_f%02d_rearclose_off" % [pose_id, k])
	print("[RenderMotion] done")
	quit()
