extends Node
## Rodada R7 — contato por pé, âncora de atrito estático auditada, dose-resposta do solver (240 Hz).
##   godot --headless --fixed-fps 240 --path . res://bench/r7.tscn -- --load_k=3118
## Todos os casos rodam (sem portão guloso). Casos com solver alterado rodam por último;
## o sandbox restaura o valor do espaço em _exit_tree e K0 confere.
## Critério intacto: desloc. >= 0,030 m, v_rms <= 0,010 m/s, ω_max <= 3,0 rad/s, desliz. <= 5,0 mm.
## Um caso com âncora só conta como aprovado se a auditoria de Coulomb não tiver violação.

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
	var w0 := Time.get_ticks_usec()
	add_child(sb)
	var r: Dictionary = await sb.trial_finished
	var wall_us := float(Time.get_ticks_usec() - w0)
	sb.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
	r["id"] = id
	r["group"] = group
	r["label"] = label
	r["ov"] = ov
	r["anchor"] = float(c.get("anchor_k", 0.0)) > 0.0
	var steps := maxf(float(r.sim_s) * float(Engine.physics_ticks_per_second), 1.0)
	r["wall_ms_step"] = wall_us / 1000.0 / steps
	r["audit_ok"] = (not r.anchor) or (int(r.audit_viol) == 0 and float(r.audit_max_l) <= 1.0 and float(r.audit_max_r) <= 1.0)
	r["valid_pass"] = bool(r["pass"]) and bool(r.audit_ok) and float(r.audit_tot_max) <= 1.0
	rows.append(r)
	print("%-4s %-44s solver=%.0f disp=%.4f push E/D=%.1f/%.1f util E/D=%.2f/%.2f audit=%s wall=%.3f ms %s" % [
		id, label, float(r.solver_iter_read), float(r.disp), float(r.slip_push_l_mm), float(r.slip_push_r_mm),
		float(r.util_l), float(r.util_r), "ok" if r.audit_ok else "VIOLOU", float(r.wall_ms_step), _state(r)])


static func _state(r: Dictionary) -> String:
	if r.valid_pass:
		return "PASSA"
	if r["pass"] and not r.audit_ok:
		return "inválido (âncora excedeu Coulomb)"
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
	if r.anchor and not r.audit_ok:
		parts.append("auditoria violada")
	return " ".join(parts)


func _run() -> void:
	var kl := float(Sandbox.DEFAULTS.k_lin)
	var s25 := {"foot_contact": "spheres", "sole_r": 0.025, "hinge_lock": true}
	var x1 := _m(s25, {"ff_frac": 0.85})
	var z4 := _m(s25, {"rigid_ankle": true, "ff_frac": 1.0, "k_lin": kl * 2.0})
	var cases: Array = [
		# 1) referências com medição de contato por pé (solver 16)
		["X1", "ref", "r25 + dobradiças, ff 0.85 (=X1 R6)", x1],
		["Z4", "ref", "rígido + r25, ff 1.0, k_lin ×2 (=Z4 R6)", z4],
		# 2) âncora de atrito estático (hipótese declarada, força externa limitada a μ·Fn medido)
		["A1", "âncora", "Z4 + âncora k 5000, c 100", _m(z4, {"anchor_k": 5000.0, "anchor_c": 100.0})],
		["A2", "âncora", "Z4 + âncora k 20000, c 300", _m(z4, {"anchor_k": 20000.0, "anchor_c": 300.0})],
		["A3", "âncora", "Z4 + âncora k 60000, c 600", _m(z4, {"anchor_k": 60000.0, "anchor_c": 600.0})],
		["A4", "âncora", "X1 + âncora k 20000, c 300", _m(x1, {"anchor_k": 20000.0, "anchor_c": 300.0})],
		# 3) dose-resposta do solver (por último; restaurado ao fim de cada trial)
		["S32z", "solver", "Z4 + solver 32", _m(z4, {"solver_iter": 32})],
		["S64z", "solver", "Z4 + solver 64", _m(z4, {"solver_iter": 64})],
		["S128z", "solver", "Z4 + solver 128", _m(z4, {"solver_iter": 128})],
		["S32x", "solver", "X1 + solver 32", _m(x1, {"solver_iter": 32})],
		["S64x", "solver", "X1 + solver 64", _m(x1, {"solver_iter": 64})],
		["S128x", "solver", "X1 + solver 128", _m(x1, {"solver_iter": 128})],
		# 4) combinação nomeada
		["AS", "âncora×solver", "Z4 + âncora k 20000 + solver 32", _m(z4, {"anchor_k": 20000.0, "anchor_c": 300.0, "solver_iter": 32})],
		# 5) controle de restauração
		["K0", "controle", "baseline padrão após solver alterado", {}],
	]
	print("R7 | Godot %s | %s | %d Hz | load_k=%.0f | %d casos" % [Engine.get_version_info().string,
		str(ProjectSettings.get_setting("physics/3d/physics_engine")), Engine.physics_ticks_per_second, load_k, cases.size()])
	for cs in cases:
		await _trial(cs[0], cs[1], cs[2], cs[3])
	_write()


func _row(id: String) -> Dictionary:
	for r in rows:
		if r.id == id:
			return r
	return {}


func _write() -> void:
	var md: PackedStringArray = []
	md.append("# R7 — contato por pé, âncora auditada, dose-resposta do solver (%d Hz, load_k=%.0f N/m)" % [Engine.physics_ticks_per_second, load_k])
	md.append("")
	md.append("- Godot %s, motor `%s`. Critério: desloc. ≥ 0,030 m, v_rms ≤ 0,010 m/s, ω_max ≤ 3,0 rad/s, desliz. ≤ 5,0 mm. Com âncora, só passa se a auditoria de Coulomb não tiver violação." % [
		Engine.get_version_info().string, str(ProjectSettings.get_setting("physics/3d/physics_engine"))])
	md.append("- Forças de contato = impulsos do motor (contact_monitor) ÷ dt, médias na janela final. util = |Ft| / (μ·Fn).")
	md.append("")
	md.append("## 1. Resultado principal")
	md.append("")
	md.append("| id | grupo | mudança | solver | desloc. (m) | empurrão E/D (mm) | acomod. E/D (mm) | creep (mm) | assim. | v_rms | ω_max (corpo) | estado |")
	md.append("|---|---|---|---|---|---|---|---|---|---|---|---|")
	for r in rows:
		md.append("| %s | %s | %s | %.0f | %.4f | %.1f / %.1f | %.1f / %.1f | %+.1f | %s | %.4f | %.2f (%s) | %s |" % [
			r.id, r.group, r.label, float(r.solver_iter_read), float(r.disp), float(r.slip_push_l_mm), float(r.slip_push_r_mm),
			float(r.slip_settle_l_mm), float(r.slip_settle_r_mm), float(r.creep_mm), _asym(r), float(r.v_rms),
			float(r.w_max), r.w_max_body, _state(r)])
	md.append("")
	md.append("## 2. Contato por pé (janela final)")
	md.append("")
	md.append("| id | μ efetivo | Fn E/D (N) | Ft motor E/D (N) | util média E/D | util máx E/D | Σ|Ft_x| motor+âncora (N) | |F_carga−F_cpl| (N) | auditoria total média/máx | guinada máx (°) | |z| pelve máx (mm) |")
	md.append("|---|---|---|---|---|---|---|---|---|---|---|")
	for r in rows:
		md.append("| %s | %.2f | %.0f / %.0f | %.1f / %.1f | %.2f / %.2f | %.2f / %.2f | %.1f | %.1f | %.2f / %.2f | %.2f | %.1f |" % [
			r.id, float(r.mu_eff), float(r.fn_l_N), float(r.fn_r_N), float(r.ft_l_N), float(r.ft_r_N),
			float(r.util_l), float(r.util_r), float(r.util_max_l), float(r.util_max_r),
			float(r.sum_ft_x_N), float(r.need_ground_N), float(r.audit_tot_mean), float(r.audit_tot_max),
			float(r.yaw_max_deg), float(r.pel_z_max_mm)])
	md.append("")
	md.append("## 3. Auditoria da âncora (limite μ·Fn medido por pé)")
	md.append("")
	md.append("| id | k / c | F âncora média E/D (N) | μ·Fn médio E/D (N) | fração de passos no limite | razão máx. (|Ft|+|F_a|)/(μ·Fn) E/D | violações / passos | válido |")
	md.append("|---|---|---|---|---|---|---|---|")
	for r in rows:
		if not r.anchor:
			continue
		var ov: Dictionary = r.ov
		md.append("| %s | %.0f / %.0f | %.1f / %.1f | %.0f / %.0f | %.2f | %.3f / %.3f | %d / %d | %s |" % [
			r.id, float(ov.get("anchor_k", 0.0)), float(ov.get("anchor_c", 0.0)), float(r.anc_l_N), float(r.anc_r_N),
			float(r.mu_eff) * float(r.fn_l_N), float(r.mu_eff) * float(r.fn_r_N), float(r.anc_capped_frac),
			float(r.audit_max_l), float(r.audit_max_r), int(r.audit_viol), int(r.audit_steps), "sim" if r.audit_ok else "NÃO"])
	md.append("")
	md.append("## 4. Custo de CPU por frame (dose-resposta do solver)")
	md.append("")
	md.append("| id | solver | física (ms/frame, monitor) | controle em script (ms/frame) | parede (ms/passo) | custo vs solver 16 |")
	md.append("|---|---|---|---|---|---|")
	var base_wall := {"z": float(_row("Z4").get("wall_ms_step", 0.0)), "x": float(_row("X1").get("wall_ms_step", 0.0))}
	for r in rows:
		if not ["X1", "Z4", "S32z", "S64z", "S128z", "S32x", "S64x", "S128x", "AS"].has(r.id):
			continue
		var fam := "x" if String(r.id).ends_with("x") or r.id == "X1" else "z"
		var b := float(base_wall[fam])
		md.append("| %s | %.0f | %.3f | %.3f | %.3f | %s |" % [r.id, float(r.solver_iter_read), float(r.phys_ms),
			float(r.ctrl_ms), float(r.wall_ms_step), ("%.2f×" % (float(r.wall_ms_step) / b)) if b > 0.0 else "—"])
	md.append("")
	# resumo
	var winner: Dictionary = {}
	var ceiling: Dictionary = {}
	var best_slip: Dictionary = {}
	for r in rows:
		if r.valid_pass and (winner.is_empty() or float(r.wall_ms_step) < float(winner.wall_ms_step)):
			winner = r
		var clean: bool = not r.exploded and not r.jitter_v and not r.jitter_w and bool(r.audit_ok)
		if clean and (ceiling.is_empty() or float(r.disp) > float(ceiling.disp)):
			ceiling = r
		if clean and float(r.disp) >= 0.03 and (best_slip.is_empty() or float(r.slip_mm) < float(best_slip.slip_mm)):
			best_slip = r
	if not winner.is_empty():
		md.append("## Vencedora (mais barata entre as válidas): %s — %s" % [winner.id, winner.label])
		md.append("")
		md.append("Overrides: `%s` — desloc. %.4f m, desliz. %.1f mm, ω_max %.2f rad/s, solver %.0f, %.3f ms/passo." % [
			JSON.stringify(winner.ov), float(winner.disp), float(winner.slip_mm), float(winner.w_max), float(winner.solver_iter_read), float(winner.wall_ms_step)])
	else:
		md.append("## Nenhum caso válido passou")
		md.append("")
		if not ceiling.is_empty():
			md.append("- Teto de deslocamento sem jitter/explosão (e auditoria ok): **%.4f m** em %s (%s), desliz. %.1f mm." % [float(ceiling.disp), ceiling.id, ceiling.label, float(ceiling.slip_mm)])
		if not best_slip.is_empty():
			md.append("- Menor deslizamento com desloc. ≥ 0,030 m: **%.1f mm** em %s (%s)." % [float(best_slip.slip_mm), best_slip.id, best_slip.label])
	md.append("")
	md.append("## Checagens automáticas das regras")
	md.append("")
	for id in ["X1", "Z4"]:
		var r := _row(id)
		if r.is_empty():
			continue
		var rep_ok := float(r.need_ground_N) < 20.0 or float(r.sum_ft_x_N) > 0.5 * float(r.need_ground_N)
		md.append("- %s: relato tangencial do motor %s (Σ|Ft_x| %.1f N vs necessário %.1f N); util média E/D %.2f / %.2f; Fn E/D %.0f / %.0f N." % [
			id, "consistente" if rep_ok else "INCONSISTENTE (motor parece relatar só a normal; util por pé não auditável)",
			float(r.sum_ft_x_N), float(r.need_ground_N), float(r.util_l), float(r.util_r), float(r.fn_l_N), float(r.fn_r_N)])
	var k0 := _row("K0")
	if not k0.is_empty():
		md.append("- K0: solver lido %.0f, desloc. %.4f m, desliz. %.1f mm (esperado: 16; 0,0132 m; 24,5 mm)." % [float(k0.solver_iter_read), float(k0.disp), float(k0.slip_mm)])
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://results"))
	var f := FileAccess.open("res://results/r7_%dhz.md" % Engine.physics_ticks_per_second, FileAccess.WRITE)
	f.store_string("\n".join(md) + "\n")
	f.close()
	var csv: PackedStringArray = []
	var keys: Array = ["id", "group", "label", "solver_iter_read", "disp", "slip_mm", "slip_push_l_mm", "slip_push_r_mm",
		"slip_settle_l_mm", "slip_settle_r_mm", "creep_mm", "foot_tilt_deg", "v_rms", "w_max", "w_max_body", "f_cpl_N", "f_load_N",
		"f_absorbed_N", "mu_eff", "fn_l_N", "fn_r_N", "ft_l_N", "ft_r_N", "util_l", "util_r", "util_max_l", "util_max_r",
		"sum_ft_x_N", "need_ground_N", "audit_tot_mean", "audit_tot_max", "anc_l_N", "anc_r_N", "anc_capped_frac",
		"audit_max_l", "audit_max_r", "audit_viol", "audit_steps", "audit_ok", "yaw_max_deg", "pel_z_max_mm",
		"phys_ms", "ctrl_ms", "wall_ms_step", "valid_pass"]
	csv.append(";".join(PackedStringArray(keys)))
	for r in rows:
		var vals: PackedStringArray = []
		for k in keys:
			vals.append(str(r.get(k, "")))
		csv.append(";".join(vals))
	var fc := FileAccess.open("res://results/r7_%dhz.csv" % Engine.physics_ticks_per_second, FileAccess.WRITE)
	fc.store_string("\n".join(csv) + "\n")
	fc.close()
	print("ok: results/r7_%dhz.md" % Engine.physics_ticks_per_second)


static func _asym(r: Dictionary) -> String:
	var l := float(r.slip_push_l_mm)
	var rr := float(r.slip_push_r_mm)
	var lo := maxf(minf(l, rr), 0.1)
	return "%.1f× (%s)" % [maxf(l, rr) / lo, "E" if l >= rr else "D"]
