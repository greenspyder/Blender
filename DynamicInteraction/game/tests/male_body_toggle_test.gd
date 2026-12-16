extends SceneTree
## Corpo dele (Lucas 2026-12-16): toggle esconde so o corpo do
## homem, deixando maos (copia filtrada por peso de osso) e peca.
## Padrao ON, estado preservado entre poses/sessoes.
var failures := PackedStringArray()

func check(ok: bool, title: String) -> void:
	if not ok:
		failures.append(title)
	print(("PASS " if ok else "FAIL ") + title)

func _initialize() -> void: _run()

func _make_stage(pose_id: String, body_meta: int, frac: float = -1.0) -> Node3D:
	var packed := load("res://ui/menu_v2/pose_stage.tscn") as PackedScene
	var stage: Node3D = packed.instantiate()
	stage.set_meta("pose_id", pose_id)
	stage.set_meta("pose_script_path", "res://poses/hibana_%s.gd" % pose_id)
	if body_meta >= 0:
		stage.set_meta("male_body_on", body_meta == 1)
	if frac >= 0.0:
		stage.set_meta("body_sep_piece_frac", frac)
	stage.set("_motion_on", false)
	root.add_child(stage)
	await process_frame
	await process_frame
	return stage

func _pair_state(stage: Node) -> Dictionary:
	var pairs: Array = stage.get("_male_body_pairs")
	if pairs.is_empty():
		return {}
	var full := pairs[0]["full"] as MeshInstance3D
	var hands := pairs[0]["hands"] as MeshInstance3D
	return {"n": pairs.size(), "kept": int(pairs[0]["kept"]),
		"full": full.visible, "hands": hands.visible,
		"hands_name": String(hands.name)}

func _run() -> void:
	DirAccess.remove_absolute(
		ProjectSettings.globalize_path("user://menu_v2_stage.cfg"))
	# Padrao ON: corpo visivel, copia so-maos escondida.
	var stage := await _make_stage("amazon", -1)
	var btn := stage.get_node("CanvasLayer/MaleBodyButton") as Button
	check(btn != null and btn.text == "Corpo dele: ON",
		"botao corpo dele padrao ON (%s)" % (btn.text if btn else "sem botao"))
	var st := _pair_state(stage)
	check(int(st.get("n", 0)) == 1 and int(st.get("kept", 0)) > 1000,
		"copia so-maos construida (%s triangulos)" % str(st.get("kept", 0)))
	check(bool(st.get("full", false)) and not bool(st.get("hands", true)),
		"ON: corpo visivel, maos-copia escondida")
	# OFF pelo botao: corpo some, maos e peca ficam.
	stage.call("_on_male_body_pressed")
	st = _pair_state(stage)
	check(btn.text == "Corpo dele: OFF", "botao vira OFF")
	check(not bool(st.get("full", true)) and bool(st.get("hands", false)),
		"OFF: corpo escondido, maos visiveis")
	var penis := stage.get("_penis") as Node3D
	check(penis != null and penis.visible, "OFF: peca continua visivel")
	# Estado preservado na proxima pose (static + cfg).
	root.remove_child(stage); stage.queue_free()
	await process_frame; await process_frame
	var stage2 := await _make_stage("ride", -1)
	var btn2 := stage2.get_node("CanvasLayer/MaleBodyButton") as Button
	var st2 := _pair_state(stage2)
	check(btn2.text == "Corpo dele: OFF" and not bool(st2.get("full", true))
		and bool(st2.get("hands", false)),
		"estado OFF preservado entre poses")
	root.remove_child(stage2); stage2.queue_free()
	await process_frame; await process_frame
	# Meta sobrescreve sem salvar; amazon: peca fora do afastamento
	# engaja mais fundo e mais no eixo que acompanhando o corpo.
	var depths := {}
	var lats := {}
	for frac in [0.0, 1.0]:
		var s3 := await _make_stage("amazon", 1, frac)
		s3.set("_time", 0.0)
		for i in range(3):
			s3.call("_drive_motion"); await process_frame
		s3.call("_update_canal", 0.016)
		var cs: Dictionary = s3.call("canal_state")
		depths[frac] = float(cs.get("depth", 0.0)) * 1000.0
		lats[frac] = float(cs.get("lateral", 0.0)) * 1000.0
		root.remove_child(s3); s3.queue_free()
		await process_frame; await process_frame
	check(depths[0.0] > depths[1.0] + 20.0,
		"amazon peca na mira engaja mais (%.0f vs %.0f mm)" % [depths[0.0], depths[1.0]])
	check(lats[0.0] < lats[1.0],
		"amazon peca na mira mais no eixo (%.0f vs %.0f mm)" % [lats[0.0], lats[1.0]])
	print("RESULT ", "PASS" if failures.is_empty() else "FAIL %d" % failures.size())
	quit(0 if failures.is_empty() else 1)
