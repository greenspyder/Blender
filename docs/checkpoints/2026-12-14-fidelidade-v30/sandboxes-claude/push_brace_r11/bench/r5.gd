extends Node
## Rodada R5 — deslizamento em regime com contato por proxies (240 Hz).
##   godot --headless --fixed-fps 240 --path . res://bench/r5.tscn -- --load_k=3118
## Roda TODOS os casos nomeados (sem portão guloso). Saída: results/r5_240hz.md + .csv
## Critério intacto: desloc. >= 0,030 m, sem jitter, desliz. <= 5,0 mm.

const Sandbox := preload("res://sandbox/sandbox.gd")

var load_k := 3118.0
var rows: Array[Dictionary] = []


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--load_k="):
			load_k = float(a.get_slice("=", 1))
	await get_tree().process_frame
	await _run()
	get_tree().quit()


static func _m(a: Dictionary, b: Dictionary) -> Dictionary:
	var c := a.duplicate(true)
	c.merge(b, true)
	return c


func _trial(id: String, group: String, label: String, ov: Dictionary) -> void:
	var c := {"load_k": load_k}
	c.merge(ov, true)
	var sb := Sandbox.new()
	sb.setup(c)
	add_child(sb)
	var r: Dictionary = await sb.trial_finished
	sb.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
	r["id"] = id
	r["group"] = group
	r["label"] = label
	r["ov"] = ov
	rows.append(r)
	print("%-4s %-40s disp=%.4f push L/R=%.1f/%.1f settle L/R=%.1f/%.1f tilt=%.1f w=%.2f(%s) %s" % [
		id, label, float(r.disp), float(r.slip_push_l_mm), float(r.slip_push_r_mm),
		float(r.slip_settle_l_mm), float(r.slip_settle_r_mm), float(r.foot_tilt_deg),
		float(r.w_max), r.w_max_body, _state(r)])


static func _state(r: Dictionary) -> String:
	if r["pass"]:
		return "PASSA"
	if r.exploded:
		return "explodiu"
	var parts: PackedStringArray = []
	if r.jitter_v:
		parts.append("jitter-v")
	if r.jitter_w:
		parts.append("jitter-ω")
	if float(r.slip_mm) > 5.0:
		parts.append("deslizou")
	if float(r.disp) < 0.03:
		parts.append("< alvo")
	return " ".join(parts)


func _run() -> void:
	var kl := float(Sandbox.DEFAULTS.k_lin)
	var sph := {"foot_contact": "spheres"}
	var ff75 := {"ff_frac": 0.75}
	var rig := _m(sph, {"rigid_ankle": true})
	var hg := _m(sph, {"hinge_lock": true})
	var anc := {"settle_anchor": true}
	var cases: Array = [
		# referências da rodada anterior
		["B1", "ref", "baseline esferas (=T1)", sph],
		["P0", "ref", "esferas + ff 0.75 (=T2)", _m(sph, ff75)],
		# H1 — proxy / rolamento / atrito do contato (todos com ff 0.75 para comparar com P0)
		["P1", "H1 proxy", "2 esferas (calcanhar+ponta)", _m({"foot_contact": "spheres2"}, ff75)],
		["P2", "H1 proxy", "4 esferas r=25 mm", _m(_m(sph, ff75), {"sole_r": 0.025})],
		["P3", "H1 proxy", "2 cápsulas nas bordas", _m({"foot_contact": "capsules"}, ff75)],
		["P4", "H1 proxy", "4 pads (caixinhas)", _m({"foot_contact": "pads"}, ff75)],
		["P5", "H1 proxy", "esferas, atrito 1.0 rough", _m(_m(sph, ff75), {"foot_friction": 1.0, "foot_rough": true})],
		["P6", "H1 proxy", "esferas, atrito 1.5 rough", _m(_m(sph, ff75), {"foot_friction": 1.5, "foot_rough": true})],
		# H2 — tornozelo rígido: grade ff × k_lin
		["R1", "H2 tornozelo rígido", "ff 0.75, k_lin ×1", _m(rig, {"ff_frac": 0.75})],
		["R2", "H2 tornozelo rígido", "ff 0.85, k_lin ×1", _m(rig, {"ff_frac": 0.85})],
		["R3", "H2 tornozelo rígido", "ff 1.0, k_lin ×1", _m(rig, {"ff_frac": 1.0})],
		["R4", "H2 tornozelo rígido", "ff 0.75, k_lin ×2", _m(rig, {"ff_frac": 0.75, "k_lin": kl * 2.0})],
		["R5", "H2 tornozelo rígido", "ff 0.85, k_lin ×2", _m(rig, {"ff_frac": 0.85, "k_lin": kl * 2.0})],
		["R6", "H2 tornozelo rígido", "ff 1.0, k_lin ×2", _m(rig, {"ff_frac": 1.0, "k_lin": kl * 2.0})],
		["R7", "H2 tornozelo rígido", "ff 0.75, k_lin ×4", _m(rig, {"ff_frac": 0.75, "k_lin": kl * 4.0})],
		["R8", "H2 tornozelo rígido", "ff 0.85, k_lin ×4", _m(rig, {"ff_frac": 0.85, "k_lin": kl * 4.0})],
		["R9", "H2 tornozelo rígido", "ff 1.0, k_lin ×4", _m(rig, {"ff_frac": 1.0, "k_lin": kl * 4.0})],
		# H3 — acomodação ancorada (pés travados em X/Z até t_settle)
		["A1", "H3 âncora acomodação", "baseline esferas + âncora", _m(sph, anc)],
		["A2", "H3 âncora acomodação", "esferas + ff 0.75 + âncora", _m(_m(sph, ff75), anc)],
		["A3", "H3 âncora acomodação", "rígido + ff 1.0 + âncora", _m(rig, _m(anc, {"ff_frac": 1.0}))],
		# H4 — CoM seguidor isolado, ganho baixo, alvo coerente (desenho mudou: segue o alvo da pelve)
		["C1", "H4 CoM", "CoM seguidor 300/60, sem ff", _m(sph, {"com_gain": 300.0, "com_damp": 60.0, "com_offset": 0.0, "com_follow": true})],
		["C2", "H4 CoM", "CoM seguidor 300/60 + dobradiças, sem ff", _m(hg, {"com_gain": 300.0, "com_damp": 60.0, "com_offset": 0.0, "com_follow": true})],
		# H5 — rolamento do pé no eixo de baixa inércia (dobradiças no tornozelo/joelho/cotovelo)
		["G1", "H5 dobradiças", "dobradiças + ff 0.75", _m(hg, ff75)],
		["G2", "H5 dobradiças", "dobradiças + ff 0.85", _m(hg, {"ff_frac": 0.85})],
		["G3", "H5 dobradiças", "dobradiças + ff 0.75 + âncora", _m(_m(hg, ff75), anc)],
		["G4", "H5 dobradiças", "dobradiças + ff 0.75 + solver 32", _m(_m(hg, ff75), {"solver_iter": 32})],
	]
	print("R5 | Godot %s | %s | %d Hz | load_k=%.0f | %d casos" % [Engine.get_version_info().string,
		str(ProjectSettings.get_setting("physics/3d/physics_engine")), Engine.physics_ticks_per_second, load_k, cases.size()])
	for cs in cases:
		await _trial(cs[0], cs[1], cs[2], cs[3])
	_write()


func _write() -> void:
	var md: PackedStringArray = []
	md.append("# R5 — deslizamento em regime com contato por proxies (%d Hz, load_k=%.0f N/m)" % [Engine.physics_ticks_per_second, load_k])
	md.append("")
	md.append("- Godot %s, motor `%s`. Critério: desloc. ≥ 0,030 m, v_rms carga ≤ 0,010 m/s, ω_max ≤ 3,0 rad/s (janela final), desliz. ≤ 5,0 mm." % [
		Engine.get_version_info().string, str(ProjectSettings.get_setting("physics/3d/physics_engine"))])
	md.append("- Desliz. empurrão = máx. deslocamento horizontal do pé após t_settle; acomodação = 0,5 s → t_settle. Creep = parte que acumula depois do fim da rampa.")
	md.append("")
	md.append("| id | hipótese | mudança | desloc. (m) | empurrão E/D (mm) | acomod. E/D (mm) | creep (mm) | incl. pé (°) | v_rms carga | ω_max | corpo ω_max | F_cpl (N) | F_carga (N) | F_abs (N) | sat % | estado |")
	md.append("|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|")
	var csv: PackedStringArray = ["id;grupo;mudanca;disp_m;push_l_mm;push_r_mm;settle_l_mm;settle_r_mm;creep_mm;tilt_deg;v_rms;w_max;w_body;f_cpl;f_load;f_abs;sat_pct;max_sep_mm;estado"]
	for r in rows:
		md.append("| %s | %s | %s | %.4f | %.1f / %.1f | %.1f / %.1f | %+.1f | %.1f | %.4f | %.2f | %s | %.0f | %.0f | %.0f | %.0f | %s |" % [
			r.id, r.group, r.label, float(r.disp), float(r.slip_push_l_mm), float(r.slip_push_r_mm),
			float(r.slip_settle_l_mm), float(r.slip_settle_r_mm), float(r.creep_mm), float(r.foot_tilt_deg),
			float(r.v_rms), float(r.w_max), r.w_max_body, float(r.f_cpl_N), float(r.f_load_N), float(r.f_absorbed_N),
			float(r.sat_pct), _state(r)])
		csv.append("%s;%s;%s;%.5f;%.2f;%.2f;%.2f;%.2f;%.2f;%.2f;%.4f;%.3f;%s;%.1f;%.1f;%.1f;%.1f;%.2f;%s" % [
			r.id, r.group, r.label, float(r.disp), float(r.slip_push_l_mm), float(r.slip_push_r_mm),
			float(r.slip_settle_l_mm), float(r.slip_settle_r_mm), float(r.creep_mm), float(r.foot_tilt_deg),
			float(r.v_rms), float(r.w_max), r.w_max_body, float(r.f_cpl_N), float(r.f_load_N), float(r.f_absorbed_N),
			float(r.sat_pct), float(r.max_sep_mm), _state(r)])
	md.append("")
	# resumo: passou? senão teto sem jitter/explosão, e melhor caso por hipótese
	var winner: Dictionary = {}
	var ceiling: Dictionary = {}
	var best_slip: Dictionary = {}
	for r in rows:
		if r["pass"] and (winner.is_empty() or float(r.slip_mm) < float(winner.slip_mm)):
			winner = r
		var clean: bool = not r.exploded and not r.jitter_v and not r.jitter_w
		if clean and (ceiling.is_empty() or float(r.disp) > float(ceiling.disp)):
			ceiling = r
		if clean and float(r.disp) >= 0.03 and (best_slip.is_empty() or float(r.slip_mm) < float(best_slip.slip_mm)):
			best_slip = r
	if not winner.is_empty():
		md.append("## Vencedora: %s (%s)" % [winner.id, winner.label])
		md.append("")
		md.append("Overrides: `%s` — desloc. %.4f m, desliz. %.1f mm, ω_max %.2f rad/s." % [JSON.stringify(winner.ov), float(winner.disp), float(winner.slip_mm), float(winner.w_max)])
	else:
		md.append("## Nenhum caso passou")
		md.append("")
		if not ceiling.is_empty():
			md.append("- Teto de deslocamento sem jitter/explosão: **%.4f m** em %s (%s), desliz. %.1f mm." % [float(ceiling.disp), ceiling.id, ceiling.label, float(ceiling.slip_mm)])
		if not best_slip.is_empty():
			md.append("- Menor deslizamento entre os casos sem jitter com desloc. ≥ 0,030 m: **%.1f mm** em %s (%s)." % [float(best_slip.slip_mm), best_slip.id, best_slip.label])
	md.append("")
	md.append("### Melhor caso por hipótese (sem jitter/explosão; menor deslizamento)")
	md.append("")
	var groups: Dictionary = {}
	for r in rows:
		var clean: bool = not r.exploded and not r.jitter_v and not r.jitter_w
		var g := String(r.group)
		if clean and (not groups.has(g) or float(r.slip_mm) < float(groups[g].slip_mm)):
			groups[g] = r
	for g in groups.keys():
		var r: Dictionary = groups[g]
		md.append("- %s: %s — desloc. %.4f m, desliz. %.1f mm, incl. pé %.1f°" % [g, r.id, float(r.disp), float(r.slip_mm), float(r.foot_tilt_deg)])
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://results"))
	var f := FileAccess.open("res://results/r5_%dhz.md" % Engine.physics_ticks_per_second, FileAccess.WRITE)
	f.store_string("\n".join(md) + "\n")
	f.close()
	var fc := FileAccess.open("res://results/r5_%dhz.csv" % Engine.physics_ticks_per_second, FileAccess.WRITE)
	fc.store_string("\n".join(csv) + "\n")
	fc.close()
	print("ok: results/r5_%dhz.md" % Engine.physics_ticks_per_second)
