extends Node
## Benchmark headless: calibra a carga para reproduzir o sintoma, testa as hipóteses
## uma de cada vez, combina as que ajudam (seleção gulosa) e roda 60 s de estabilidade.
##
## Uso:
##   godot --headless --fixed-fps 120 --path . res://bench/bench.tscn
##   opções (depois de "--"): --quick  --no-calibrate  --load_k=4500  --symptom=0.0136
##
## --fixed-fps 120 desliga a sincronização com o relógio real: 1 passo de física por frame,
## a simulação roda o mais rápido possível e o resultado é determinístico.

const Sandbox := preload("res://sandbox/sandbox.gd")

var rows: Array[Dictionary] = []
var base: Dictionary = {}
var opts: Dictionary = {"quick": false, "calibrate": true, "load_k": -1.0, "symptom": 0.0136}


func _ready() -> void:
	_parse_args()
	await get_tree().process_frame
	await _run_all()
	get_tree().quit()


func _parse_args() -> void:
	for a in OS.get_cmdline_user_args():
		if a == "--quick":
			opts["quick"] = true
		elif a == "--no-calibrate":
			opts["calibrate"] = false
		elif a.begins_with("--load_k="):
			opts["load_k"] = float(a.get_slice("=", 1))
			opts["calibrate"] = false
		elif a.begins_with("--symptom="):
			opts["symptom"] = float(a.get_slice("=", 1))


func run_trial(overrides: Dictionary) -> Dictionary:
	var c := base.duplicate(true)
	c.merge(overrides, true)
	var sb := Sandbox.new()
	sb.setup(c)
	add_child(sb)
	var res: Dictionary = await sb.trial_finished
	sb.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
	return res


func _log(s: String) -> void:
	print(s)


func _record(id: String, group: String, label: String, ov: Dictionary, r: Dictionary) -> Dictionary:
	var row := {"id": id, "group": group, "label": label, "ov": ov.duplicate(true)}
	row.merge(r, true)
	rows.append(row)
	_log("%-5s %-28s disp=%.4f m  slip=%.1f mm  perr=%.1f mm  jerr=%.2f°  sat=%.0f%%  %s" % [
		id, label, float(r.disp), float(r.slip_mm), float(r.perr_mm), float(r.jerr_deg), float(r.sat_pct),
		"PASS" if r["pass"] else ("EXPLODIU" if r.exploded else ("JITTER" if r.jitter else ("SLIP" if not r.stable else "ok")))])
	return row


func _run_all() -> void:
	var t0 := Time.get_ticks_msec()
	if bool(opts.quick):
		base["t_total"] = 4.5
	_log("Godot %s | motor 3D: %s | ticks=%d | solver_iter=%s" % [
		Engine.get_version_info().string, str(ProjectSettings.get_setting("physics/3d/physics_engine")),
		Engine.physics_ticks_per_second, str(ProjectSettings.get_setting("physics/3d/solver/solver_iterations"))])

	# ---------------- 0) calibração da resistência para reproduzir o sintoma
	var symptom := float(opts.symptom)
	var k := float(Sandbox.DEFAULTS.load_k)
	if float(opts.load_k) > 0.0:
		k = float(opts.load_k)
	var calib_note := "load_k fixo = %.0f N/m" % k
	if bool(opts.calibrate):
		for it in 8:
			var r := await run_trial({"load_k": k})
			_log("calibração %d: load_k=%.0f -> disp=%.5f m" % [it, k, float(r.disp)])
			if bool(r.exploded) or float(r.disp) <= 1e-4:
				calib_note = "calibração abortada (baseline sem contato/instável) em load_k=%.0f" % k
				break
			if absf(float(r.disp) - symptom) / symptom < 0.03:
				calib_note = "load_k calibrado = %.0f N/m (baseline = %.4f m, alvo %.4f m)" % [k, float(r.disp), symptom]
				break
			k = clampf(k * float(r.disp) / symptom, 200.0, 200000.0)
			calib_note = "load_k após %d iterações = %.0f N/m (não convergiu a 3%%)" % [it + 1, k]
	base["load_k"] = k
	_log(calib_note)

	# ---------------- 1) baseline + varredura de rigidez angular (reproduzir insensibilidade)
	var b := _record("B0", "base", "baseline", {}, await run_trial({}))
	var kb := float(Sandbox.DEFAULTS.k_ang)
	for f in [0.5, 2.0, 4.0, 8.0]:
		var ov := {"k_ang": kb * f}
		_record("K%s" % str(f), "H0 rigidez angular", "k_ang ×%s" % str(f), ov, await run_trial(ov))

	# ---------------- 2) hipóteses, uma de cada vez
	var kl := float(Sandbox.DEFAULTS.k_lin)
	var cl := float(Sandbox.DEFAULTS.c_lin)
	var hyp: Array = [
		["H1a", "H1 distribuição", "pernas mais macias (w_leg 0.3)", {"w_leg": 0.3}],
		["H1b", "H1 distribuição", "braços mais rígidos (w_arm 1.0, tl_arm 1.0)", {"w_arm": 1.0, "tl_arm": 1.0}],
		["H1c", "H1 distribuição", "coluna mais rígida (w_spine 3)", {"w_spine": 3.0}],
		["H1d", "H1 distribuição", "pernas macias + braços rígidos", {"w_leg": 0.3, "w_arm": 1.0, "tl_arm": 1.0}],
		["H2a", "H2 CoM", "CoM PD 800, offset 5 cm", {"com_gain": 800.0, "com_damp": 120.0, "com_offset": 0.05}],
		["H2b", "H2 CoM", "CoM PD 1500, offset 8 cm", {"com_gain": 1500.0, "com_damp": 200.0, "com_offset": 0.08}],
		["H3a", "H3 acoplamento linear", "k_lin ×4", {"k_lin": kl * 4.0}],
		["H3b", "H3 acoplamento linear", "k_lin ×4 + SPD linear", {"k_lin": kl * 4.0, "lin_spd": true}],
		["H3c", "H3 acoplamento linear", "c_lin ×4 (mais amortecido)", {"c_lin": cl * 4.0}],
		["H3d", "H3 acoplamento linear", "c_lin ×0.25 (menos amortecido)", {"c_lin": cl * 0.25}],
		["H3e", "H3 acoplamento linear", "50% do acoplamento no tronco", {"lin_torso_share": 0.5}],
		["H4a", "H4 feedforward", "ff 0.5×F_req (JT pernas+braços)", {"ff_frac": 0.5}],
		["H4b", "H4 feedforward", "ff 1.0×F_req", {"ff_frac": 1.0}],
		["H4c", "H4 feedforward", "ff 1.5×F_req", {"ff_frac": 1.5}],
		["H4d", "H4 feedforward", "ff 1.0×F_req só pernas", {"ff_frac": 1.0, "ff_arms": false}],
		["H5a", "H5 limite de torque", "limite 75 Nm", {"torque_limit": 75.0}],
		["H5b", "H5 limite de torque", "limite 300 Nm", {"torque_limit": 300.0}],
		["H5c", "H5 limite de torque", "limite 1000 Nm", {"torque_limit": 1000.0}],
		["H5d", "H5 limite de torque", "sem limite", {"torque_limit": 0.0}],
		["H6a", "H6 postura pernas", "alvo das pernas por IK (coerente)", {"leg_ik": true}],
		["H6b", "H6 postura pernas", "escora 10° (sem IK)", {"brace_lean_deg": 10.0}],
		["H6c", "H6 postura pernas", "escora 10° + IK", {"brace_lean_deg": 10.0, "leg_ik": true}],
		["H6d", "H6 postura pernas", "tesoura 20 cm + IK + agachar 8 cm", {"stagger": 0.2, "leg_ik": true, "pelvis_drop": 0.08}],
		["H6e", "H6 postura pernas", "escora 15° + tesoura + IK", {"brace_lean_deg": 15.0, "stagger": 0.2, "leg_ik": true, "pelvis_drop": 0.08}],
		["H7a", "H7 atrito dos pés", "atrito 0.4", {"foot_friction": 0.4}],
		["H7b", "H7 atrito dos pés", "atrito 1.0", {"foot_friction": 1.0}],
		["H7c", "H7 atrito dos pés", "atrito 1.0 rough", {"foot_friction": 1.0, "foot_rough": true}],
		["H7d", "H7 atrito dos pés", "atrito 1.5 rough", {"foot_friction": 1.5, "foot_rough": true}],
		["P1", "P armadilha", "molas nativas 6DOF (GodotPhysics)", {"native_spring": true}],
		["P2", "P armadilha", "molas nativas 6DOF, k_ang ×4", {"native_spring": true, "k_ang": kb * 4.0}],
		["P3", "P armadilha", "PD explícito (sem SPD), k_ang ×4", {"spd": false, "k_ang": kb * 4.0}],
	]
	for h in hyp:
		_record(h[0], h[1], h[2], h[3], await run_trial(h[3]))

	# ---------------- 3) combinação gulosa das melhores variantes estáveis de cada grupo
	var base_disp := float(b.disp)
	var best_by_group: Dictionary = {}
	for r in rows:
		var g := String(r.group)
		if not g.begins_with("H") or g.begins_with("H0"):
			continue
		if not bool(r.stable) or float(r.disp) <= base_disp:
			continue
		if not best_by_group.has(g) or float(r.disp) > float(best_by_group[g].disp):
			best_by_group[g] = r
	var cands: Array = best_by_group.values()
	cands.sort_custom(func(x, y): return float(x.disp) > float(y.disp))
	var acc: Dictionary = {}
	var cur := base_disp
	var ci := 0
	for cnd in cands:
		var trial: Dictionary = acc.duplicate(true)
		trial.merge(cnd.ov, true)
		ci += 1
		var r := _record("C%d" % ci, "combinação", "+ " + String(cnd.label), trial, await run_trial(trial))
		if bool(r.stable) and float(r.disp) > cur:
			acc = trial
			cur = float(r.disp)

	# ---------------- 4) vencedora + 60 s de estabilidade
	var winner: Dictionary = {}
	for r in rows:
		if bool(r["pass"]) and (winner.is_empty() or _score(r) > _score(winner)):
			winner = r
	var ceiling: Dictionary = {}
	for r in rows:
		if bool(r.stable) and (ceiling.is_empty() or float(r.disp) > float(ceiling.disp)):
			ceiling = r
	var chosen: Dictionary = winner if not winner.is_empty() else ceiling
	var stab: Dictionary = {}
	if not chosen.is_empty():
		var ov: Dictionary = (chosen.ov as Dictionary).duplicate(true)
		ov["t_total"] = float(Sandbox.DEFAULTS.t_settle) + float(Sandbox.DEFAULTS.push_ramp) + 60.0
		ov["win"] = 10.0
		_log("estabilidade 60 s em %s..." % String(chosen.id))
		stab = await run_trial(ov)
		stab["id"] = chosen.id

	_write_outputs(calib_note, winner, ceiling, stab, (Time.get_ticks_msec() - t0) / 1000.0)


func _score(r: Dictionary) -> float:
	# entre as que passam, preferir menos deslizamento e menor erro de perseguição
	return -float(r.slip_mm) - 0.1 * float(r.perr_mm)


func _fmt_ov(ov: Dictionary) -> String:
	var parts: PackedStringArray = []
	for k in ov.keys():
		parts.append("%s=%s" % [k, str(ov[k])])
	return ", ".join(parts)


func _write_outputs(calib_note: String, winner: Dictionary, ceiling: Dictionary, stab: Dictionary, wall_s: float) -> void:
	var dir := "res://results"
	if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir)) != OK:
		dir = "user://results"
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))

	var csv := FileAccess.open(dir + "/results.csv", FileAccess.WRITE)
	csv.store_line("id;grupo;mudanca;disp_m;delta_vs_base_m;slip_mm;perr_mm;jerr_deg;v_rms;w_max;sat_pct;max_sep_mm;exploded;jitter;stable;pass;ctrl_ms;phys_ms;overrides")
	var b_disp := float(rows[0].disp)
	for r in rows:
		csv.store_line("%s;%s;%s;%.5f;%+.5f;%.2f;%.2f;%.3f;%.4f;%.3f;%.1f;%.2f;%s;%s;%s;%s;%.4f;%.4f;%s" % [
			r.id, r.group, r.label, float(r.disp), float(r.disp) - b_disp, float(r.slip_mm), float(r.perr_mm),
			float(r.jerr_deg), float(r.v_rms), float(r.w_max), float(r.sat_pct), float(r.max_sep_mm),
			str(r.exploded), str(r.jitter), str(r.stable), str(r["pass"]), float(r.ctrl_ms), float(r.phys_ms), _fmt_ov(r.ov)])
	csv.close()

	var md: PackedStringArray = []
	md.append("# Resultados medidos (gerado por bench/bench.gd)")
	md.append("")
	md.append("- Data: %s" % Time.get_datetime_string_from_system())
	md.append("- Godot %s, motor 3D `%s`, %d ticks/s, solver_iterations=%s" % [Engine.get_version_info().string,
		str(ProjectSettings.get_setting("physics/3d/physics_engine")), Engine.physics_ticks_per_second,
		str(ProjectSettings.get_setting("physics/3d/solver/solver_iterations"))])
	md.append("- %s" % calib_note)
	md.append("- Critério: deslocamento útil ≥ %.3f m, sem explosão, sem jitter (v_rms carga ≤ %.3f m/s e ω_max ≤ %.1f rad/s na janela final), deslizamento dos pés ≤ %.1f mm" % [
		float(Sandbox.DEFAULTS.target_disp), float(Sandbox.DEFAULTS.jitter_v_rms), float(Sandbox.DEFAULTS.jitter_w_max), float(Sandbox.DEFAULTS.slip_tol_mm)])
	md.append("- Tempo total do benchmark: %.1f s" % wall_s)
	md.append("")
	md.append("| id | hipótese | mudança | desloc. útil (m) | Δ vs base (m) | desliz. pés (mm) | erro pelve (mm) | erro juntas (°) | sat. torque (%) | estado |")
	md.append("|---|---|---|---|---|---|---|---|---|---|")
	for r in rows:
		var st := "PASSA" if r["pass"] else ("explodiu" if r.exploded else ("jitter" if r.jitter else ("deslizou" if not r.stable else "estável, < alvo")))
		md.append("| %s | %s | %s | %.4f | %+.4f | %.1f | %.1f | %.2f | %.0f | %s |" % [r.id, r.group, r.label,
			float(r.disp), float(r.disp) - b_disp, float(r.slip_mm), float(r.perr_mm), float(r.jerr_deg), float(r.sat_pct), st])
	md.append("")
	if not winner.is_empty():
		md.append("## Configuração vencedora: %s (%s)" % [winner.id, winner.label])
		md.append("")
		md.append("Overrides sobre os DEFAULTS: `%s`" % _fmt_ov(winner.ov))
		md.append("")
		md.append("- Deslocamento útil: **%.4f m**" % float(winner.disp))
		md.append("- Deslizamento dos pés: %.2f mm" % float(winner.slip_mm))
		md.append("- Erro de perseguição: pelve %.1f mm, juntas %.2f° (média na janela final)" % [float(winner.perr_mm), float(winner.jerr_deg)])
	else:
		md.append("## Nenhuma configuração atingiu o critério")
		md.append("")
		if not ceiling.is_empty():
			md.append("Teto estável medido: **%.4f m** em %s (%s). Saturação de torque %.0f%%, deslizamento %.1f mm, erro de pelve %.1f mm — ver README, seção 'Se nada passar'." % [
				float(ceiling.disp), ceiling.id, ceiling.label, float(ceiling.sat_pct), float(ceiling.slip_mm), float(ceiling.perr_mm)])
	if not stab.is_empty():
		md.append("")
		md.append("## Estabilidade (60 s contínuos, config %s)" % stab.id)
		md.append("")
		md.append("- Explodiu: %s | jitter (últimos 10 s): %s | separação máx. de junta: %.2f mm" % [str(stab.exploded), str(stab.jitter), float(stab.max_sep_mm)])
		md.append("- Deslocamento médio últimos 10 s: %.4f m | deslizamento dos pés: %.2f mm" % [float(stab.disp), float(stab.slip_mm)])
		md.append("- CPU: controle em script %.3f ms/frame (máx %.3f) | passo de física (monitor TIME_PHYSICS_PROCESS) %.3f ms/frame" % [
			float(stab.ctrl_ms), float(stab.ctrl_ms_max), float(stab.phys_ms)])
	var f := FileAccess.open(dir + "/results.md", FileAccess.WRITE)
	f.store_string("\n".join(md) + "\n")
	f.close()

	var w := FileAccess.open(dir + "/winner.json", FileAccess.WRITE)
	var preset: Dictionary = {"load_k": base.get("load_k", Sandbox.DEFAULTS.load_k)}
	var src: Dictionary = winner if not winner.is_empty() else ceiling
	if not src.is_empty():
		preset.merge(src.ov, true)
	w.store_string(JSON.stringify(preset, "  "))
	w.close()
	_log("resultados em %s/results.md" % ProjectSettings.globalize_path(dir))
