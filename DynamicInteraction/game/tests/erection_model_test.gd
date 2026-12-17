extends SceneTree
## Erecao por atrito + lubrificacao: modelo puro (curvas do
## scratch erecao-atrito-2026-12-16) e palco real (blow engajada
## dura desde o quadro no tamanho normal autorado — d6b9831: o
## h0 0,55 deixava dobra mole e a glande fora do eixo da garganta;
## ride ja dura e nao murcha no ciclo). O mecanismo de atrito
## continua provado no modelo puro partindo murcho (0,55).
const EM := preload("res://ui/menu_v2/erection_model.gd")
var failures := PackedStringArray()


func check(ok: bool, title: String) -> void:
	if not ok:
		failures.append(title)
	print(("PASS " if ok else "FAIL ") + title)


func _initialize() -> void:
	_run()


## Simula a pose com os parametros do modelo (velocidade do ciclo
## |sin| * v_pico), igual ao Python do scratch.
func _sim(pose_id: String, secs: float, h_start := -1.0) -> Dictionary:
	var m = EM.new()
	m.reset(pose_id)
	if h_start >= 0.0:
		m.hardness = h_start
	var params: Dictionary = EM.params_for(pose_id)
	var dt := 0.02
	var t95 := -1.0
	var t := 0.0
	while t < secs:
		var v := absf(sin(TAU * float(params["freq"]) * t)) \
			* float(params["v_peak"])
		m.step(dt, float(params["pressure"]), v,
			float(params["contact_frac"]))
		t += dt
		if t95 < 0.0 and m.hardness >= 0.95:
			t95 = t
	return {"model": m, "t95": t95}


func _run() -> void:
	# Geometria: teto = tamanho normal autorado, nunca acima.
	var g0: Dictionary = EM.geometry(0.0)
	var g1: Dictionary = EM.geometry(1.0)
	check(absf(float(g0["length_factor"]) - 0.72) < 0.001
		and absf(float(g0["diameter_factor"]) - 0.78) < 0.001,
		"murcho comp x0.72 diam x0.78")
	check(absf(float(g1["length_factor"]) - 1.0) < 0.001
		and absf(float(g1["diameter_factor"]) - 1.0) < 0.001
		and absf(float(g1["bend_deg"]) - 2.0) < 0.01,
		"duro = tamanho normal autorado, dobra 2deg")
	# Curvas por pose (scratch: blow 3,1 s; ride 1,4 s; amazon
	# 1,8 s; titjob 4,7 s p/ h>=0,95; boner gradual). Blow no
	# palco ja nasce dura (h0 1, d6b9831), entao o mecanismo de
	# atrito e provado partindo do murcho historico 0,55 — sem
	# isso o t95 seria 0,0 s trivial e nao provaria nada.
	var blow := _sim("blow", 20.0, 0.55)
	check(float(blow["t95"]) > 0.5 and float(blow["t95"]) < 5.0,
		"blow atrito murcho 0.55->duro h>=0.95 em %.1fs (<5s)" % float(blow["t95"]))
	check(blow["model"].hardness > 0.95
		and blow["model"].lubrication > 0.5,
		"blow fecha duro e lubrificado h=%.3f L=%.3f" % [
			blow["model"].hardness, blow["model"].lubrication])
	for pose_id in ["ride", "amazon"]:
		var r := _sim(pose_id, 20.0)
		check(float(r["t95"]) > 0.0 and float(r["t95"]) < 3.0
			and r["model"].hardness > 0.95,
			"%s dura no ciclo t95=%.1fs h=%.3f" % [
				pose_id, float(r["t95"]), r["model"].hardness])
	var tit := _sim("titjob", 20.0)
	check(float(tit["t95"]) > 0.0 and float(tit["t95"]) < 8.0,
		"titjob seios+maos t95=%.1fs (<8s)" % float(tit["t95"]))
	var bon := _sim("boner", 20.0)
	check(bon["model"].hardness > 0.40
		and bon["model"].hardness < 0.75,
		"boner gradual h(20s)=%.3f" % bon["model"].hardness)
	# Repouso sem atrito: decai lento, nao colapsa.
	var rest = EM.new()
	rest.reset("ride")
	rest.hardness = 1.0
	for i in 1500:
		rest.step(0.02, 0.0, 0.0, 0.0)
	check(rest.hardness > 0.35 and rest.hardness < 0.55,
		"repouso 30s decai lento h=%.3f" % rest.hardness)
	# Palco real: blow/blow_grossa engajadas duras desde o quadro
	# e sem murchar no ciclo; ride nao murcha. 6 s a 60 Hz
	# dirigindo motion+erecao+canal.
	for pose_id in ["blow", "blow_grossa", "ride"]:
		var packed := load("res://ui/menu_v2/pose_stage.tscn") as PackedScene
		var stage: Node3D = packed.instantiate()
		stage.set_meta("pose_id", pose_id)
		stage.set_meta("pose_script_path",
			"res://poses/hibana_%s.gd" % pose_id)
		stage.set("_motion_on", false)
		root.add_child(stage)
		await process_frame
		await process_frame
		stage.set_process(false)
		var st0: Dictionary = stage.call("erection_state")
		var skel: Skeleton3D = stage.get("_penis_skeleton")
		var def_idx := skel.find_bone("DEF-Bone")
		var scale0: Vector3 = skel.get_bone_pose_scale(def_idx)
		var h_min := 1.0
		for i in 360:
			stage.set("_time", float(i) / 60.0)
			stage.call("_drive_motion")
			stage.call("_update_erection", 1.0 / 60.0)
			stage.call("_update_canal", 1.0 / 60.0)
			h_min = minf(h_min,
				float(stage.call("erection_state")["hardness"]))
		var st1: Dictionary = stage.call("erection_state")
		var scale1: Vector3 = skel.get_bone_pose_scale(def_idx)
		print("ERECAO ", pose_id, " h0=", st0.get("hardness"),
			" h6s=", st1.get("hardness"), " L=", st1.get("lubrication"),
			" canal=", stage.call("canal_state"))
		if pose_id in ["blow", "blow_grossa"]:
			check(float(st0["hardness"]) >= 0.95
				and h_min > 0.90
				and float(st1["hardness"]) > 0.90,
				"palco %s dura desde o quadro %.2f, h_min %.2f, 6s %.2f" % [
					pose_id, float(st0["hardness"]), h_min,
					float(st1["hardness"])])
			check(absf(scale1.y - scale0.y) <= scale0.y * 0.02
				and float(st1["length_factor"]) > 0.99,
				"palco %s haste no teto autorado (escala Y %.3f->%.3f, comp x%.3f)" % [
					pose_id, scale0.y, scale1.y,
					float(st1["length_factor"])])
		else:
			check(h_min > 0.85 and float(st1["hardness"]) > 0.90,
				"palco ride nao murcha no ciclo h_min=%.2f h6s=%.2f" % [
					h_min, float(st1["hardness"])])
		root.remove_child(stage)
		stage.queue_free()
		await process_frame
		await process_frame
	print("RESULT ", "PASS" if failures.is_empty()
		else "FAIL %s" % str(failures))
	quit(0 if failures.is_empty() else 1)
