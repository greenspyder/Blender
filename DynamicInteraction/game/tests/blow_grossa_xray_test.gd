extends SceneTree
## blow_grossa (Lucas 2026-12-16): pose especifica p/ haste de
## 80-122 mm sem encolher a peca + toggle de raio-X da garganta
## (padrao OFF, estado preservado entre poses e sessoes).
const IA := preload("res://ui/menu_v2/internal_anatomy.gd")
const EM := preload("res://ui/menu_v2/erection_model.gd")
var failures := PackedStringArray()


func check(ok: bool, title: String) -> void:
	if not ok:
		failures.append(title)
	print(("PASS " if ok else "FAIL ") + title)


func _initialize() -> void:
	_run()


func _make_stage(pose_id: String, xray_meta: int) -> Node3D:
	var packed := load("res://ui/menu_v2/pose_stage.tscn") as PackedScene
	var stage: Node3D = packed.instantiate()
	stage.set_meta("pose_id", pose_id)
	stage.set_meta("pose_script_path", "res://poses/hibana_%s.gd" % pose_id)
	if xray_meta >= 0:
		stage.set_meta("xray_on", xray_meta == 1)
	stage.set("_motion_on", false)
	root.add_child(stage)
	await process_frame
	await process_frame
	return stage


func _throat_alpha(stage: Node) -> float:
	for node in stage.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi.mesh == null:
			continue
		for s in mi.mesh.get_surface_count():
			var smat := mi.mesh.surface_get_material(s)
			if smat != null and String(smat.resource_name) == "canal.garganta":
				var over := mi.get_surface_override_material(s) as StandardMaterial3D
				if over == null:
					return -1.0
				return over.albedo_color.a
	return -2.0


func _run() -> void:
	# Pose registrada e autorada para a grossura.
	var pose_script: GDScript = load("res://poses/hibana_blow_grossa.gd")
	check(pose_script != null, "hibana_blow_grossa.gd carrega")
	var pose = pose_script.new()
	check(pose.id() == "blow_grossa", "id blow_grossa")
	check(pose.lip_gap_mm(655.0) > 90.0 and pose.lip_gap_mm(655.0) <= 96.0,
		"boca alvo 96 mm rosto intacto (%.0f mm)" % pose.lip_gap_mm(655.0))
	check(IA.canal_for_pose("blow_grossa") == "garganta", "grossa mira garganta")
	var em = EM.new()
	em.reset("blow_grossa")
	check(em.hardness >= 0.99, "grossa dura do quadro (h=%.2f)" % em.hardness)
	# Menu lista a pose.
	var menu_src := FileAccess.get_file_as_string("res://ui/menu_v2/menu_v2.gd")
	check(menu_src.contains("\"blow_grossa\""), "menu lista blow_grossa")
	# Palco: canal mede profundidade, raio-X padrao OFF.
	DirAccess.remove_absolute(
		ProjectSettings.globalize_path("user://menu_v2_stage.cfg"))
	var stage := await _make_stage("blow_grossa", -1)
	stage.set("_time", 0.25)
	stage.call("_drive_motion")
	stage.call("_update_canal", 0.016)
	var st: Dictionary = stage.call("canal_state")
	check(float(st.get("depth", 0.0)) > 0.02 and float(st.get("depth", 0.0)) <= 0.061,
		"grossa glande na garganta (%.0f mm)" % (float(st.get("depth", 0.0)) * 1000.0))
	var btn := stage.get_node("CanvasLayer/RaioXButton") as Button
	check(btn != null and btn.text == "Raio-X: OFF",
		"botao raio-X padrao OFF (%s)" % (btn.text if btn else "sem botao"))
	check(_throat_alpha(stage) == 0.0, "garganta invisivel com raio-X OFF")
	# Liga pelo botao: tubo visivel e estado salvo.
	stage.call("_on_xray_pressed")
	check(btn.text == "Raio-X: ON", "botao vira ON")
	check(_throat_alpha(stage) > 0.3, "garganta visivel com raio-X ON")
	root.remove_child(stage)
	stage.queue_free()
	await process_frame
	# Outra pose, sem meta: estado preservado (static + ConfigFile).
	var stage2 := await _make_stage("blow", -1)
	var btn2 := stage2.get_node("CanvasLayer/RaioXButton") as Button
	check(btn2.text == "Raio-X: ON",
		"estado preservado na blow (%s)" % btn2.text)
	check(_throat_alpha(stage2) > 0.3, "garganta da blow visivel (preservado)")
	stage2.call("_on_xray_pressed")
	check(btn2.text == "Raio-X: OFF" and _throat_alpha(stage2) == 0.0,
		"desliga de volta na blow")
	root.remove_child(stage2)
	stage2.queue_free()
	await process_frame
	print("FAILURES ", failures.size())
	quit(1 if failures.size() > 0 else 0)
