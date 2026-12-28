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
	var lip_peak := 0.0
	for i in range(37):
		lip_peak = maxf(lip_peak, pose.lip_gap_mm(630.0 + float(i) * 0.5))
	check(lip_peak > 90.0 and lip_peak <= 96.0,
		"boca alvo 96 mm rosto intacto (pico %.0f mm)" % lip_peak)
	check(IA.canal_for_pose("blow_grossa") == "garganta", "grossa mira garganta")
	var em = EM.new()
	em.reset("blow_grossa")
	check(em.hardness >= 0.99, "grossa dura do quadro (h=%.2f)" % em.hardness)
	# Loop continuo (Lucas 2026-12-16): a mae para em f684 (~2,73 s)
	# com engajamento/labios travados em 1; a grossa nao para.
	var period := 18.0 / 19.8
	var eng_late_a: float = pose.engagement_fraction(pose.frame_for_time(3.227))
	var eng_late_b: float = pose.engagement_fraction(pose.frame_for_time(3.682))
	check(absf(eng_late_a - eng_late_b) > 0.5,
		"grossa segue animando apos a parada herdada (eng %.2f -> %.2f)"
		% [eng_late_a, eng_late_b])
	check(pose.lip_fraction(pose.frame_for_time(3.682)) < 0.5,
		"labios nao travam em 1 apos f684 (%.2f)"
		% pose.lip_fraction(pose.frame_for_time(3.682)))
	check(not pose.is_frozen(pose.frame_for_time(10.0)),
		"grossa nunca congela")
	var rot_a: Vector3 = pose.sample(3.227)["DEF-spine.006"]["rot"]
	var rot_b: Vector3 = pose.sample(3.227 + period)["DEF-spine.006"]["rot"]
	var rot_c: Vector3 = pose.sample(3.682)["DEF-spine.006"]["rot"]
	check(rot_a.distance_to(rot_b) < 0.0001,
		"sample repete apos um periodo de %.3f s" % period)
	check(rot_a.distance_to(rot_c) > 0.01,
		"corpo varia entre fases apos a parada herdada")
	# Menu lista a pose.
	var menu_src := FileAccess.get_file_as_string("res://ui/menu_v2/menu_v2.gd")
	check(menu_src.contains("\"blow_grossa\""), "menu lista blow_grossa")
	# Palco: canal mede profundidade, raio-X padrao OFF.
	DirAccess.remove_absolute(
		ProjectSettings.globalize_path("user://menu_v2_stage.cfg"))
	var stage := await _make_stage("blow_grossa", -1)
	# Lucas 2026-12-27: comeca parada e fora p/ testar a entrada;
	# ligar Animacao solta o hold com rampa.
	check(stage.get("_motion_on") == false and stage.get("_blow_entry_hold") == true,
		"blow_grossa comeca parada (animacao OFF, hold de entrada)")
	stage.call("_drive_motion")
	stage.call("_update_canal", 0.016)
	var st0: Dictionary = stage.call("canal_state")
	check(float(st0.get("depth", 1.0)) <= 0.001,
		"blow_grossa comeca fora da boca (%.1f mm)" % (float(st0.get("depth", 0.0)) * 1000.0))
	check(float(stage.get("_saliva_wet")) == 0.0,
		"sem baba antes da primeira entrada")
	stage.call("_on_anim_pressed")
	check(stage.get("_motion_on") == true and stage.get("_blow_entry_hold") == false,
		"ligar Animacao solta a entrada")
	stage.set("_motion_on", false)
	stage.set("_blow_entry_ramp", 1.0)
	stage.set("_time", 0.25)
	stage.call("_drive_motion")
	stage.call("_update_canal", 0.016)
	var st: Dictionary = stage.call("canal_state")
	check(float(st.get("depth", 0.0)) > 0.02 and float(st.get("depth", 0.0)) <= 0.136,
		"grossa glande na garganta (%.0f mm)" % (float(st.get("depth", 0.0)) * 1000.0))
	# Velocidade do palco escala o avanco do relogio (sem pausa
	# propria do loop): 0,4 s reais a 0,25x avancam 0,1 s de pose.
	stage.set("_time", 3.0)
	stage.set("_motion_speed", 0.25)
	stage.set("_motion_on", true)
	stage.call("_process", 0.4)
	check(absf(float(stage.get("_time")) - 3.1) < 0.001,
		"velocidade 0,25x avanca o loop (t=%.3f)" % float(stage.get("_time")))
	stage.set("_motion_on", false)
	var btn := stage.get_node("CanvasLayer/RaioXButton") as Button
	check(btn != null and btn.text == "Raio-X: OFF",
		"botao raio-X padrao OFF (%s)" % (btn.text if btn else "sem botao"))
	check(_throat_alpha(stage) == 0.0, "garganta invisivel com raio-X OFF")
	# Liga pelo botao: tubo visivel e estado salvo.
	stage.call("_on_xray_pressed")
	check(btn.text == "Raio-X: ON", "botao vira ON")
	# Banda julgada na folha 2026-12-27: alfa 0,03 le contorno
	# tenue; 0,10 empilhava veu/estrela magenta sobre a peca.
	check(_throat_alpha(stage) > 0.02 and _throat_alpha(stage) < 0.05, "garganta visivel sem veu com raio-X ON")
	# Peca visivel dentro (Lucas 2026-12-27): raio-X mostra a
	# peca MESMO (duplicado irmao compartilhando a malha real
	# deformada), nao cordao procedural; some ao desligar.
	var ghost := stage.find_child("XrayPieceGhost", true, false) as MeshInstance3D
	check(ghost != null, "overlay da peca presente com raio-X ON")
	if ghost != null:
		var src_id := int(ghost.get_meta("xray_source_id", 0))
		var src_mi: MeshInstance3D = null
		for node in stage.find_children("*", "MeshInstance3D", true, false):
			if node.get_instance_id() == src_id:
				src_mi = node as MeshInstance3D
		check(src_mi != null and ghost.get_parent() == src_mi.get_parent(),
			"raio-X duplicado irmao da peca real")
		stage.set("_time", 1.4)
		stage.call("_drive_motion")
		stage.call("_update_canal", 0.016)
		check(src_mi != null and ghost.mesh == src_mi.mesh,
			"raio-X compartilha a malha deformada da peca")
	# Endpoint maximo (Lucas 2026-12-27): funda nao vai ate as
	# bolas; media/retirada preservadas.
	for spec in [[0.95, 36.0, 47.0], [1.17, 90.0, 100.0], [1.4, 104.0, 114.0]]: # Lucas 15:17 entrada max 110 peca original
		for i in 6:
			stage.set("_time", float(spec[0]))
			stage.call("_drive_motion")
			stage.call("_update_canal", 0.016)
		var dmm := float(stage.call("canal_state").get("depth", 0.0)) * 1000.0
		check(dmm >= float(spec[1]) and dmm <= float(spec[2]),
			"profundidade t=%.2f em %.0f-%.0f mm (%.1f)" % [float(spec[0]), float(spec[1]), float(spec[2]), dmm])
	# Camada de baba ao redor da peca apos remocao (Lucas
	# 2026-12-27): duplicata irma da malha real, visivel na
	# retirada depois da funda, estado molhado de contato.
	for spec2 in [[1.4, 6], [0.95, 6]]:
		for i in int(spec2[1]):
			stage.set("_time", float(spec2[0]))
			stage.call("_drive_motion")
			stage.call("_update_canal", 0.016)
	var shell := stage.find_child("SalivaShell", true, false) as MeshInstance3D
	check(shell != null and shell.visible,
		"camada de baba visivel na retirada apos funda")
	# Lucas 2026-12-28: camada aparece aos poucos por
	# penetracao (1a pouco visivel, cada outra mais) e some
	# fora da boca bem mais lento que aparecer.
	var wet1 := float(stage.get("_saliva_wet"))
	check(wet1 > 0.03 and wet1 < 0.5,
		"baba 1a penetracao pouco visivel (wet=%.2f)" % wet1)
	for spec3 in [[1.4, 60], [0.95, 6]]:
		for i in int(spec3[1]):
			stage.set("_time", float(spec3[0]))
			stage.call("_drive_motion")
			stage.call("_update_canal", 0.016)
	var wet2 := float(stage.get("_saliva_wet"))
	check(wet2 > wet1 + 0.15,
		"baba acumula com penetracoes (wet %.2f -> %.2f)" % [wet1, wet2])
	var coat0 := float(stage.get("_saliva_coat"))
	for i in 30:
		stage.call("_update_saliva_shell", 1.0, 0.0,
			{"entry": Vector3.ZERO, "axis": Vector3(0, 0, 1)})
	var coat30 := float(stage.get("_saliva_coat"))
	check(coat30 > coat0 - 0.30 and coat30 > 0.05,
		"baba some devagar fora da boca (coat %.2f -> %.2f em 30 s)" % [coat0, coat30])
	if shell != null:
		var shell_src: MeshInstance3D = null
		for node in stage.find_children("*", "MeshInstance3D", true, false):
			if node.get_instance_id() == int(shell.get_meta("saliva_source_id", 0)):
				shell_src = node as MeshInstance3D
		check(shell_src != null and shell.get_parent() == shell_src.get_parent()
			and shell.mesh == shell_src.mesh,
			"baba compartilha a malha deformada da peca")
	root.remove_child(stage)
	stage.queue_free()
	await process_frame
	# Outra pose, sem meta: estado preservado (static + ConfigFile).
	var stage2 := await _make_stage("blow", -1)
	var btn2 := stage2.get_node("CanvasLayer/RaioXButton") as Button
	check(btn2.text == "Raio-X: ON",
		"estado preservado na blow (%s)" % btn2.text)
	check(_throat_alpha(stage2) > 0.02 and _throat_alpha(stage2) < 0.05, "garganta da blow visivel sem veu (preservado)")
	stage2.call("_on_xray_pressed")
	check(btn2.text == "Raio-X: OFF" and _throat_alpha(stage2) == 0.0,
		"desliga de volta na blow")
	await process_frame
	check(stage2.find_child("XrayPieceGhost", true, false) == null,
		"overlay da peca removido com raio-X OFF")
	root.remove_child(stage2)
	stage2.queue_free()
	await process_frame
	print("FAILURES ", failures.size())
	quit(1 if failures.size() > 0 else 0)
