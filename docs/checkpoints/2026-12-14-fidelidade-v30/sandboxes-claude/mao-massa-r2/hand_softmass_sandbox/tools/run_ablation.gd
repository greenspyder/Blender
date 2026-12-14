extends SceneTree
## Ablação: isola a causa de cada falha da rodada 1 ligando/desligando UMA correção por vez.
## Uso:
##   godot --headless --path <proj> -s res://tools/run_ablation.gd -- [--session=A] [--seconds=60] [--out=<dir>] [--only=v1,v2]
## Variantes:
##   r1            = rodada 1 exata (reproduz a falha)
##   r2            = todas as correções
##   r2-sem-<flag> = r2 com UMA correção revertida ao valor r1 (mostra se ela é necessária)
##   r1+<flag>     = r1 com UMA correção ligada (mostra se ela sozinha basta)
## Rastro por subpasso do primeiro agarre é gravado para r1 e r2 (trace_ablation_<variante>.csv).
## Saídas: ablation.csv, ablation.md, ablation_<variante>.json

const FLAGS := {
	"contact_sign": ["face_plane", "pseudonormal"],
	"thumb": ["r1", "opposed"],
	"max_corr_frac": [0.0, 0.5],
	"vol_max_dx": [0.0, 0.002],
	"volume_K": [0.0, 5.0e5],
	"strain_limit": [0.0, 0.30],
	"adaptive_substeps": [false, true],
	"force_est": ["substep", "frame"],
	"inside_backoff": [false, true],
}

func _variants() -> Dictionary:
	var v := {}
	v["r1"] = GraspSession.preset("r1")
	v["r2"] = GraspSession.preset("r2")
	for f in FLAGS.keys():
		var c := GraspSession.preset("r2")
		c[f] = FLAGS[f][0]
		if f == "thumb":
			c["hand_z_offset"] = 0.015
		v["r2-sem-" + f] = c
	for f in ["contact_sign", "thumb", "max_corr_frac"]:
		var c2 := GraspSession.preset("r1")
		c2[f] = FLAGS[f][1]
		if f == "thumb":
			c2["hand_z_offset"] = 0.0
		v["r1+" + f] = c2
	return v

func _initialize() -> void:
	var sid := "A"
	var seconds := 60.0
	var out_dir := ProjectSettings.globalize_path("res://results")
	var only := PackedStringArray()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--session="):
			sid = a.substr(10)
		elif a.begins_with("--seconds="):
			seconds = float(a.substr(10))
		elif a.begins_with("--out="):
			out_dir = a.substr(6)
		elif a.begins_with("--only="):
			only = a.substr(7).split(",")
	DirAccess.make_dir_recursive_absolute(out_dir)
	var vars := _variants()
	var rows := []
	for vname in vars.keys():
		if only.size() > 0 and not only.has(vname):
			continue
		var tr: bool = vname == "r1" or vname == "r2"
		print("[ablação] %s (%s, %.0f s contínuos)..." % [vname, sid, seconds])
		var s := GraspSession.new(sid, vars[vname], tr)
		var res := s.run_headless(seconds)
		res["variant"] = vname
		_write(out_dir.path_join("ablation_%s.json" % vname), JSON.stringify(res, "  "))
		if tr:
			_write(out_dir.path_join("trace_ablation_%s.csv" % vname), s.trace_csv())
		rows.append(_row(vname, res))
	_write(out_dir.path_join("ablation.csv"), _csv(rows))
	_write(out_dir.path_join("ablation.md"), _md(rows, sid, seconds))
	print("[ablação] resultados em ", out_dir)
	quit(0)

static func _med(a: Array) -> float:
	if a.is_empty():
		return NAN
	var b := a.duplicate()
	b.sort()
	return float(b[b.size() / 2])

func _row(vname: String, res: Dictionary) -> Dictionary:
	var pen := []
	var pen_r1 := []
	var ovs := []
	var vol := []
	var strain := []
	var slip := []
	var jf := []
	var retained := 0
	var cycles := 0
	var crit_pass := 0
	var crit_total := 0
	var first := {}
	var vol_run := 0.0
	var inside := 0
	for ln in res["lanes"]:
		vol_run = maxf(vol_run, float(ln["vol_err_run_max"]))
		for c in ln["cycles"]:
			cycles += 1
			pen.append(float(c.get("max_pen_close_hold_mm", INF)))
			pen_r1.append(float(c.get("max_pen_close_hold_r1metric_mm", INF)))
			ovs.append(float(c.get("force_overshoot", INF)))
			vol.append(float(c.get("vol_err_hold", INF)))
			strain.append(float(c.get("edge_strain_max", INF)))
			slip.append(float(c.get("slip_mm", INF)))
			jf.append(float(c.get("jiggle_f_hz", NAN)))
			inside += int(c.get("inside_events", 0))
			if bool(c.get("retained", false)):
				retained += 1
			for k in c["criteria"].keys():
				crit_total += 1
				crit_pass += int(bool(c["criteria"][k]))
			if int(c["cycle"]) == 0:
				first[ln["lane"]] = "pen %.1f mm, ov %.2f, vol %.1f%%, slip %.0f mm" % [
					float(c.get("max_pen_close_hold_mm", INF)), float(c.get("force_overshoot", INF)),
					100.0 * float(c.get("vol_err_hold", INF)), float(c.get("slip_mm", INF))]
	return {
		"variant": vname, "cycles": cycles, "retained": retained,
		"pen_med_mm": _med(pen), "pen_max_mm": (pen.max() if not pen.is_empty() else NAN),
		"pen_r1metric_med_mm": _med(pen_r1), "overshoot_med": _med(ovs),
		"vol_hold_med": _med(vol), "vol_hold_max": (vol.max() if not vol.is_empty() else NAN), "vol_run_max": vol_run,
		"strain_med": _med(strain), "slip_med_mm": _med(slip), "jiggle_f_med": _med(jf),
		"inside_events": inside, "criteria_pass": crit_pass, "criteria_total": crit_total,
		"step_p95_ms": float(res["cost_step"].get("p95_ms", NAN)), "substeps_mean": float(res.get("substeps_mean", NAN)),
		"first_grasp": str(first),
	}

func _csv(rows: Array) -> String:
	if rows.is_empty():
		return ""
	var keys: Array = rows[0].keys()
	var lines := PackedStringArray([",".join(PackedStringArray(keys))])
	for r in rows:
		var vals := PackedStringArray()
		for k in keys:
			vals.append("\"" + str(r[k]).replace("\"", "'") + "\"")
		lines.append(",".join(vals))
	return "\n".join(lines) + "\n"

func _md(rows: Array, sid: String, seconds: float) -> String:
	var md := "# Ablação — sessão %s, %.0f s contínuos por variante\n\n" % [sid, seconds]
	md += "| variante | retidos | pen med/máx (mm) | pen r1-métrica med | overshoot med | vol segurar med/máx | vol corrida máx | strain med | slip med (mm) | jiggle f med | eixo dentro (eventos) | critérios | step p95 (ms) | subpassos |\n"
	md += "|---|---|---|---|---|---|---|---|---|---|---|---|---|---|\n"
	for r in rows:
		md += "| %s | %d/%d | %.2f / %.2f | %.2f | %.2f | %.1f%% / %.1f%% | %.1f%% | %.3f | %.1f | %.2f | %d | %d/%d | %.2f | %.1f |\n" % [
			r["variant"], r["retained"], r["cycles"], r["pen_med_mm"], r["pen_max_mm"], r["pen_r1metric_med_mm"],
			r["overshoot_med"], 100.0 * r["vol_hold_med"], 100.0 * r["vol_hold_max"], 100.0 * r["vol_run_max"],
			r["strain_med"], r["slip_med_mm"], r["jiggle_f_med"], r["inside_events"], r["criteria_pass"], r["criteria_total"],
			r["step_p95_ms"], r["substeps_mean"]]
	md += "\nLeitura: uma correção é **necessária** se `r2-sem-X` volta a falhar; é **suficiente** se `r1+X` sozinha resolve.\n"
	md += "\nPrimeiro agarre por variante:\n\n"
	for r in rows:
		md += "- %s: %s\n" % [r["variant"], r["first_grasp"]]
	return md

func _write(path: String, text: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		push_error("não consegui escrever " + path)
		return
	f.store_string(text)
	f.close()
