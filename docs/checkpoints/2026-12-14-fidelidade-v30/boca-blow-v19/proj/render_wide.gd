extends SceneTree
func _init() -> void:
	_run.call_deferred()
func _run() -> void:
	var packed: PackedScene = load("res://ui/menu_v2/pose_stage.tscn")
	var stage: Node = packed.instantiate()
	stage.set_meta("pose_id", "base")
	stage.set_meta("pose_script_path", "res://poses/hibana_base.gd")
	stage.set_process(false)
	var vp := SubViewport.new()
	vp.size = Vector2i(720, 720)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	vp.add_child(stage)
	stage.set_process(false)
	for i in 10:
		await process_frame
	stage.get_node("CanvasLayer").visible = false
	var male = stage.get("_male_model")
	if male != null:
		male.visible = false
	var model: Node = stage.get("_model")
	for n in model.find_children("*", "MeshInstance3D", true, false):
		var nm := String(n.name).to_lower()
		if nm.contains("dress") or nm.contains("panties"):
			n.visible = false
	stage.set("_time", 1.25)
	stage.call("_drive_motion")
	var hyb = stage.get("_hybrid")
	if hyb != null:
		hyb.sync_skin()
	var cam: Camera3D = stage.get_node("Camera3D")
	cam.fov = 45.0
	var views := {"front": Vector3(0, 0.9, 2.8), "back": Vector3(0, 0.9, -2.8), "side": Vector3(2.8, 0.9, 0), "side2": Vector3(-2.8, 0.9, 0), "topfront": Vector3(1.2, 2.0, 2.2)}
	for vname in views:
		cam.position = views[vname]
		cam.look_at(Vector3(0.2, 0.45, -0.2), Vector3.UP)
		for i in 4:
			await process_frame
		var img: Image = vp.get_texture().get_image()
		print("[wide] ", vname, " err=", img.save_png("/home/hatch/workspace/scratch/boca-blow-prototipo-2026-12-13/renders/wide_" + vname + ".png"))
	print("[wide] done")
	quit()
