extends SceneTree
## Parede vaginal por contato (canal_wall.gd): tabela de raio por
## profundidade, ride deforma, blow/opening nao criam parede.
const CanalWall := preload("res://ui/menu_v2/canal_wall.gd")
var failures := PackedStringArray()

func check(ok: bool, title: String) -> void:
	if not ok:
		failures.append(title)
	print(("PASS " if ok else "FAIL ") + title)

func _initialize() -> void:
	_run()

func _run() -> void:
	check(CanalWall.radius_target(0.0) > 0.025
		and CanalWall.radius_target(0.0) < 0.040, "raio base na faixa da haste")
	check(CanalWall.radius_target(0.95) > CanalWall.radius_target(0.5),
		"glande pede parede mais larga que a haste")
	check(CanalWall.radius_target(2.0) == CanalWall.radius_target(1.0),
		"tabela satura fora da faixa")
	for pose_id in ["ride", "blow_grossa", "opening"]:
		var packed := load("res://ui/menu_v2/pose_stage.tscn") as PackedScene
		var stage: Node3D = packed.instantiate()
		stage.set_meta("pose_id", pose_id)
		stage.set_meta("pose_script_path", "res://poses/hibana_%s.gd" % pose_id)
		stage.set("_motion_on", false)
		root.add_child(stage)
		for _i in 4:
			await process_frame
		stage.set("_time", 0.25)
		stage._drive_motion()
		stage._update_canal(0.016)
		var wall = stage.get("_canal_wall")
		if pose_id == "ride":
			check(wall != null and wall.last_moved > 100,
				"ride parede abraca a haste (%d verts)" % (
					wall.last_moved if wall != null else -1))
			check(stage.get_node_or_null("CanalVaginalContato") != null,
				"copia deformavel no palco")
		else:
			check(wall == null, "%s sem parede vaginal" % pose_id)
		root.remove_child(stage)
		stage.queue_free()
		await process_frame
		await process_frame
	print("RESULT ", "PASS" if failures.is_empty() else "FAIL %s" % str(failures))
	quit(0 if failures.is_empty() else 1)
