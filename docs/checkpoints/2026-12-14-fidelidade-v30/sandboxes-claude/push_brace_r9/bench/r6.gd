extends Node
## Rodada R6 — esferas grandes × dobradiças (240 Hz).
##   godot --headless --fixed-fps 240 --path . res://bench/r6.tscn -- --load_k=3118
## Roda TODOS os casos nomeados (sem portão guloso). Saída: results/r6_240hz.md + .csv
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


static func _asym(r: Dictionary) -> String:
	## razão entre o pé que mais desliza e o que menos desliza no empurrão, com o lado
	var l := float(r.slip_push_l_mm)
	var rr := float(r.slip_push_r_mm)
	var lo := maxf(minf(l, rr), 0.1)
	return "%.1f× (%s)" % [maxf(l, rr) / lo, "E" if l >= rr else "D"]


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
	var s25 := {"foot_contact": "spheres", "sole_r": 0.025}
	var s35 := {"foot_contact": "spheres", "sole_r": 0.035}
	var hg := {"hinge_lock": true}
	var big := _m(s25, hg)
	var big35 := _m(s35, hg)
	var rig := _m(big, {"rigid_ankle": true})   # tornozelo rígido + dobradiças em joelho/cotovelo + r=25
	var cases: Array = [
		# 1) referências de regressão (sem solver extra aqui; G4 roda no fim)
		["P2", "ref", "esferas r25 + ff 0.75 (=P2)", _m(s25, {"ff_frac": 0.75})],
		# 2) combinação principal
		["X1", "comb r25×dobr", "r25 + dobradiças, ff 0.85", _m(big, {"ff_frac": 0.85})],
		["X2", "comb r25×dobr", "r25 + dobradiças, ff 1.0", _m(big, {"ff_frac": 1.0})],
		["X3", "comb r25×dobr", "r25 + dobradiças, ff 1.15", _m(big, {"ff_frac": 1.15})],
		# 3) raio maior
		["Y1", "raio 35", "r35 + dobradiças, ff 0.85", _m(big35, {"ff_frac": 0.85})],
		["Y2", "raio 35", "r35 + dobradiças, ff 1.0", _m(big35, {"ff_frac": 1.0})],
		# 4) tornozelo rígido × esferas grandes
		["Z1", "rígido×r25", "rígido + r25, ff 0.85, k_lin ×1", _m(rig, {"ff_frac": 0.85})],
		["Z2", "rígido×r25", "rígido + r25, ff 1.0, k_lin ×1", _m(rig, {"ff_frac": 1.0})],
		["Z3", "rígido×r25", "rígido + r25, ff 0.85, k_lin ×2", _m(rig, {"ff_frac": 0.85, "k_lin": kl * 2.0})],
		["Z4", "rígido×r25", "rígido + r25, ff 1.0, k_lin ×2", _m(rig, {"ff_frac": 1.0, "k_lin": kl * 2.0})],
		# diagnóstico de assimetria: mesma config de X2, lados criados na ordem D→E
		["D1", "assimetria", "X2 com ordem de criação D→E", _m(big, {"ff_frac": 1.0, "build_order_rl": true})],
	]
	print("R6 | Godot %s | %s | %d Hz | load_k=%.0f" % [Engine.get_version_info().string,
		str(ProjectSettings.get_setting("physics/3d/physics_engine")), Engine.physics_ticks_per_second, load_k])
	for cs in cases:
		await _trial(cs[0], cs[1], cs[2], cs[3])

	# 5) solver 32 — SEMPRE por último (além da restauração em _exit_tree do sandbox)
	var best := _pick_best(["X1", "X2", "X3", "Y1", "Y2"])
	if not best.is_empty():
		var ov: Dictionary = _m(best.ov, {"solver_iter": 32})
		await _trial("S1", "solver", "%s + solver 32 (escolhido pela regra)" % best.id, ov)
	await _trial("G4", "ref", "dobradiças + ff 0.75 + solver 32 (=G4)", {"foot_contact": "spheres", "hinge_lock": true, "ff_frac": 0.75, "solver_iter": 32})
	await _trial("K0", "controle", "baseline após solver 32 (confere restauração)", {})
	_write()


func _pick_best(ids: Array) -> Dictionary:
	## Regra fixada antes de rodar: (a) passa e menor deslizamento; (b) senão, sem jitter/explosão
	## com desloc. >= 0,030 m e menor deslizamento; (c) senão, sem jitter/explosão com maior desloc.
	var pool: Array = []
	for r in rows:
		if ids.has(r.id) and not r.exploded and not r.jitter_v and not r.jitter_w:
			pool.append(r)
	var best: Dictionary = {}
	for r in pool:
		if r["pass"] and (best.is_empty() or float(r.slip_mm) < float(best.slip_mm)):
			best = r
	if best.is_empty():
		for r in pool:
			if float(r.disp) >= 0.03 and (best.is_empty() or float(r.slip_mm) < float(best.slip_mm)):
				best = r
	if best.is_empty():
		for r in pool:
			if best.is_empty() or float(r.disp) > float(best.disp):
				best = r
	return best


func _write() -> void:
	var md: PackedStringArray = []
	md.append("# R6 — esferas grandes × dobradiças (%d Hz, load_k=%.0f N/m)" % [Engine.physics_ticks_per_second, load_k])
	md.append("")
	md.append("- Godot %s, motor `%s`. Critério: desloc. ≥ 0,030 m, v_rms carga ≤ 0,010 m/s, ω_max ≤ 3,0 rad/s (janela final), desliz. ≤ 5,0 mm." % [
		Engine.get_version_info().string, str(ProjectSettings.get_setting("physics/3d/physics_engine"))])
	md.append("- Casos com solver 32 rodam por último; o sandbox restaura o valor do espaço em _exit_tree e a coluna 'solver' mostra o valor lido no início de cada trial (K0 confere a restauração).")
	md.append("- Desliz. empurrão = máx. deslocamento horizontal do pé após t_settle; acomodação = 0,5 s → t_settle. Creep = parte que acumula depois do fim da rampa.")
	md.append("")
	md.append("| id | hipótese | mudança | desloc. (m) | empurrão E/D (mm) | acomod. E/D (mm) | assim. E/D | creep (mm) | incl. pé (°) | solver | v_rms carga | ω_max | corpo ω_max | F_cpl (N) | F_carga (N) | F_abs (N) | sat % | estado |")
	md.append("|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|")
	var csv: PackedStringArray = ["id;grupo;mudanca;disp_m;push_l_mm;push_r_mm;settle_l_mm;settle_r_mm;asym_push;solver_iter;creep_mm;tilt_deg;v_rms;w_max;w_body;f_cpl;f_load;f_abs;sat_pct;max_sep_mm;estado"]
	for r in rows:
		md.append("| %s | %s | %s | %.4f | %.1f / %.1f | %.1f / %.1f | %s | %+.1f | %.1f | %.0f | %.4f | %.2f | %s | %.0f | %.0f | %.0f | %.0f | %s |" % [
			r.id, r.group, r.label, float(r.disp), float(r.slip_push_l_mm), float(r.slip_push_r_mm),
			float(r.slip_settle_l_mm), float(r.slip_settle_r_mm), _asym(r), float(r.creep_mm), float(r.foot_tilt_deg),
			float(r.solver_iter_read),
			float(r.v_rms), float(r.w_max), r.w_max_body, float(r.f_cpl_N), float(r.f_load_N), float(r.f_absorbed_N),
			float(r.sat_pct), _state(r)])
		csv.append("%s;%s;%s;%.5f;%.2f;%.2f;%.2f;%.2f;%s;%.0f;%.2f;%.2f;%.4f;%.3f;%s;%.1f;%.1f;%.1f;%.1f;%.2f;%s" % [
			r.id, r.group, r.label, float(r.disp), float(r.slip_push_l_mm), float(r.slip_push_r_mm),
			float(r.slip_settle_l_mm), float(r.slip_settle_r_mm), _asym(r), float(r.solver_iter_read), float(r.creep_mm), float(r.foot_tilt_deg),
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
	md.append("")
	md.append("### Assimetria entre os pés (empurrão)")
	md.append("")
	var x2: Dictionary = {}
	var d1: Dictionary = {}
	for r in rows:
		var l := float(r.slip_push_l_mm)
		var rr := float(r.slip_push_r_mm)
		if maxf(l, rr) / maxf(minf(l, rr), 0.1) >= 2.0:
			md.append("- %s: E %.1f mm / D %.1f mm (%s)" % [r.id, l, rr, _asym(r)])
		if r.id == "X2":
			x2 = r
		if r.id == "D1":
			d1 = r
	if not x2.is_empty() and not d1.is_empty():
		md.append("- Ordem de criação: X2 (E→D) pior lado %s; D1 (D→E) pior lado %s. Lado trocou junto com a ordem → viés de ordem do solver; lado igual → causa geométrica/de controle." % [_asym(x2), _asym(d1)])
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://results"))
	var f := FileAccess.open("res://results/r6_%dhz.md" % Engine.physics_ticks_per_second, FileAccess.WRITE)
	f.store_string("\n".join(md) + "\n")
	f.close()
	var fc := FileAccess.open("res://results/r6_%dhz.csv" % Engine.physics_ticks_per_second, FileAccess.WRITE)
	fc.store_string("\n".join(csv) + "\n")
	fc.close()
	print("ok: results/r6_%dhz.md" % Engine.physics_ticks_per_second)
