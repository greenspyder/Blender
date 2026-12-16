extends SceneTree
## Frente 5: canais internos como alvo da peca + friccao.
## Modelo puro (monotonia, lubrificacao, perfil) e palco real
## (ride/blow medem profundidade no canal da pose).
const IA := preload("res://ui/menu_v2/internal_anatomy.gd")
var failures := PackedStringArray()

func check(ok: bool, title: String) -> void:
	if not ok:
		failures.append(title)
	print(("PASS " if ok else "FAIL ") + title)

func _initialize() -> void:
	_run()

func _run() -> void:
	check(IA.canal_for_pose("blow") == "garganta", "blow mira garganta")
	check(IA.canal_for_pose("ride") == "vaginal", "ride mira vaginal")
	check(IA.canal_for_pose("titjob") == "", "titjob sem canal")
	check(IA.radius_at("vaginal", 0.0) < IA.PIECE_TIP_RADIUS, "introito aperta a ponta")
	var f0 := IA.friction_force("vaginal", 0.0, IA.PIECE_SHAFT_RADIUS)
	var f1 := IA.friction_force("vaginal", 0.05, IA.PIECE_SHAFT_RADIUS)
	var f2 := IA.friction_force("vaginal", 0.12, IA.PIECE_SHAFT_RADIUS)
	check(f0 == 0.0 and f1 > 0.0 and f2 > f1, "friccao cresce com profundidade %.2f<%.2f" % [f1, f2])
	check(IA.friction_force("vaginal", 0.12, IA.PIECE_SHAFT_RADIUS, 1.0) < f2,
		"lubrificacao reduz friccao")
	check(IA.friction_force("garganta", 0.10, IA.PIECE_SHAFT_RADIUS) > 0.0, "garganta tem friccao")
	check(IA.satisfaction_rate("vaginal", 0.12, IA.PIECE_SHAFT_RADIUS, 0.0) == 0.0,
		"sem vaivem, sem satisfacao")
	for pose_id in ["ride", "blow"]:
		var packed := load("res://ui/menu_v2/pose_stage.tscn") as PackedScene
		var stage: Node3D = packed.instantiate()
		stage.set_meta("pose_id", pose_id)
		stage.set_meta("pose_script_path", "res://poses/hibana_%s.gd" % pose_id)
		stage.set("_motion_on", false)
		root.add_child(stage)
		await process_frame
		await process_frame
		var best := {}
		for t in [0.0, 0.5, 1.0, 1.5, 2.0, 3.0]:
			stage.set("_time", t)
			if stage.has_method("_drive_motion"):
				stage.call("_drive_motion")
			stage.call("_update_canal", 0.016)
			var st: Dictionary = stage.call("canal_state")
			print("CANAL ", pose_id, " t=", t, " ", st)
			if best.is_empty() or float(st.get("depth", 0.0)) > float(best.get("depth", 0.0)):
				best = st
		if pose_id == "ride":
			check(not best.is_empty() and float(best["depth"]) > 0.0,
				"ride ponta dentro do canal (%.0f mm, lateral %.0f mm)" % [
					float(best.get("depth", 0.0)) * 1000.0, float(best.get("lateral", 0.0)) * 1000.0])
		else:
			# Frente 4 (2026-12-16): aim peca x garganta resolvido no
			# palco (glande na pele do tubo, eixo alinhado) — antes a
			# ponta ficava 19-32 cm fora do eixo (residual da frente 5).
			# Agora: profundidade 40-62 mm no ciclo, lateral <= 34 mm.
			check(not best.is_empty() and float(best["depth"]) > 0.03
				and float(best["lateral"]) < 0.04,
				"blow glande dentro da garganta (%.0f mm, lateral %.0f mm)" % [
					float(best.get("depth", 0.0)) * 1000.0,
					float(best.get("lateral", 0.0)) * 1000.0])
		root.remove_child(stage)
		stage.queue_free()
		await process_frame
	print("RESULT ", "PASS" if failures.is_empty() else "FAIL %s" % str(failures))
	quit(0 if failures.is_empty() else 1)
