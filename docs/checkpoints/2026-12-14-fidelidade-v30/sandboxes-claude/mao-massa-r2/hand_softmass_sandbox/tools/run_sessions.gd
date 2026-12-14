extends SceneTree
## Runner headless. Uso:
##   godot --headless --path <proj> --import
##   godot --headless --path <proj> -s res://tools/run_sessions.gd -- [--session=A|B|C] [--preset=r2|r1] [--trace] [--out=<dir>]
## Saídas: <out>/session_<X>_<preset>.json, cycles_<preset>.csv, verdict_<preset>.md, trace_<X>_<preset>.csv (com --trace)

func _initialize() -> void:
	var which: Array = ["A", "B", "C"]
	var out_dir := ProjectSettings.globalize_path("res://results")
	var preset_name := "r2"
	var trace := false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--session="):
			which = [a.substr(10)]
		elif a.begins_with("--out="):
			out_dir = a.substr(6)
		elif a.begins_with("--preset="):
			preset_name = a.substr(9)
		elif a == "--trace":
			trace = true
	DirAccess.make_dir_recursive_absolute(out_dir)
	var all := {}
	for w in which:
		print("[run] sessão %s: 60 s contínuos..." % w)
		var s := GraspSession.new(w, GraspSession.preset(preset_name), trace)
		var res := s.run_headless(60.0)
		res["preset"] = preset_name
		all[w] = res
		_write(out_dir.path_join("session_%s_%s.json" % [w, preset_name]), JSON.stringify(res, "  "))
		if trace:
			_write(out_dir.path_join("trace_%s_%s.csv" % [w, preset_name]), s.trace_csv())
		print("[run] sessão %s: step p95 = %.3f ms" % [w, float(res["cost_step"].get("p95_ms", -1.0))])
	_write(out_dir.path_join("cycles_%s.csv" % preset_name), _csv(all))
	_write(out_dir.path_join("verdict_%s.md" % preset_name), _verdict(all))
	print("[run] resultados em ", out_dir)
	quit(0)

func _write(path: String, text: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		push_error("não consegui escrever " + path)
		return
	f.store_string(text)
	f.close()

const CSV_KEYS := [
	"digits_in_contact", "close_time_s", "max_pen_close_hold_mm", "force_overshoot", "force_err_median",
	"vol_err_hold", "mean_indent_mm", "bulge_mm", "crater_ratio_max", "slip_mm", "lift_ratio",
	"edge_strain_max", "frac_strain_hi_max", "sag_ratio_max", "max_pen_move_mm", "jiggle_f_hz",
	"jiggle_zeta", "settle_s", "pop_ratio", "zero_crossings",
	"retained", "inside_events", "vol_err_cycle_max", "substeps_mean",
	"max_pen_close_hold_r1metric_mm", "max_pen_move_r1metric_mm",
]

func _csv(all: Dictionary) -> String:
	var lines := PackedStringArray()
	var head := "session,resolution,lane,size,cycle,target_force_N,speed"
	for k in CSV_KEYS:
		head += "," + k
	head += ",criteria_failed"
	lines.append(head)
	for sid in all.keys():
		var s: Dictionary = all[sid]
		for ln in s["lanes"]:
			for c in ln["cycles"]:
				var row := "%s,%s,%s,%s,%d,%.2f,%s" % [sid, s["resolution"], ln["lane"], ln["size"], int(c["cycle"]), float(c["target_force_N"]), c["speed"]]
				for k in CSV_KEYS:
					row += "," + str(c.get(k, ""))
				var failed := PackedStringArray()
				for crit in c["criteria"].keys():
					if not c["criteria"][crit]:
						failed.append(crit)
				row += ",\"" + " ".join(failed) + "\""
				lines.append(row)
	return "\n".join(lines) + "\n"

func _verdict(all: Dictionary) -> String:
	var totals := {}   # crit -> [pass, total]
	var run_crit := {"5a_volume_corrida": [0, 0], "5b_custo_desktop_p95": [0, 0], "5c_custo_celular_estimado": [0, 0]}
	for sid in all.keys():
		var s: Dictionary = all[sid]
		for ln in s["lanes"]:
			var vok: bool = float(ln["vol_err_run_max"]) <= GraspCriteria.MAX_VOL_ERR_RUN
			run_crit["5a_volume_corrida"][0] += int(vok)
			run_crit["5a_volume_corrida"][1] += 1
			for c in ln["cycles"]:
				for crit in c["criteria"].keys():
					if not totals.has(crit):
						totals[crit] = [0, 0]
					totals[crit][0] += int(bool(c["criteria"][crit]))
					totals[crit][1] += 1
		var p95 := float(s["cost_step"].get("p95_ms", INF))
		run_crit["5b_custo_desktop_p95"][0] += int(p95 <= GraspCriteria.MAX_COST_P95_MS_DESKTOP)
		run_crit["5b_custo_desktop_p95"][1] += 1
		run_crit["5c_custo_celular_estimado"][0] += int(p95 * GraspCriteria.MOBILE_FACTOR_ASSUMED <= GraspCriteria.MAX_COST_P95_MS_MOBILE_EST)
		run_crit["5c_custo_celular_estimado"][1] += 1
	var md := "# Veredito (pela letra: PASSA só se 100% dos casos passam)\n\n"
	md += "Preset: %s. Penetração avaliada com a métrica com sinal r2 (mais estrita que a r1; a r1 vai no CSV).\n\n" % str(all.values()[0].get("preset", "?"))
	md += "Critérios declarados em %s (CRITERIA.md / src/criteria.gd).\n\n" % GraspCriteria.DECLARED_ON
	md += "| Critério | Passou/Total | Veredito |\n|---|---|---|\n"
	var keys := totals.keys()
	keys.sort()
	for k in keys:
		var pt: Array = totals[k]
		md += "| %s | %d/%d | %s |\n" % [k, pt[0], pt[1], "PASSA" if pt[0] == pt[1] and pt[1] > 0 else "FALHA"]
	for k in run_crit.keys():
		var pt: Array = run_crit[k]
		md += "| %s | %d/%d | %s |\n" % [k, pt[0], pt[1], "PASSA" if pt[0] == pt[1] and pt[1] > 0 else "FALHA"]
	md += "\n5c usa fator celular/desktop = %.1f **assumido** (não medido em aparelho).\n" % GraspCriteria.MOBILE_FACTOR_ASSUMED
	md += "\n## Custo por sessão\n\n| Sessão | Resolução | step p50 | step p95 | step máx | arrays de malha p95 | medição p95 |\n|---|---|---|---|---|---|---|\n"
	for sid in all.keys():
		var s: Dictionary = all[sid]
		md += "| %s | %s | %.3f | %.3f | %.3f | %.3f | %.3f |\n" % [sid, s["resolution"],
			float(s["cost_step"].get("p50_ms", -1)), float(s["cost_step"].get("p95_ms", -1)), float(s["cost_step"].get("max_ms", -1)),
			float(s["cost_mesh_arrays"].get("p95_ms", -1)), float(s["cost_measure"].get("p95_ms", -1))]
	return md
