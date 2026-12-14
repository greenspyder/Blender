extends Node
## Rodada R9 — âncora de atrito estático v2, TUDO em 60 s (240 Hz).
##   godot --headless --fixed-fps 240 --path . res://bench/r9.tscn -- --load_k=3118
## Feche o editor e outras instâncias do Godot (a CPU só vale com 1 processo).
## Critério intacto: desloc. médio nos últimos 10 s >= 0,030 m; desliz. máx <= 5,0 mm durante os 60 s;
## sem explosão; sem jitter nos últimos 10 s (v_rms <= 0,010 m/s, ω_max <= 3,0 rad/s).
## Juiz da âncora: auditoria pareada por passo — uma única violação invalida a linha.
## Premissa: o feedforward usa a rigidez conhecida da carga (no produto: força de contato medida).

const Sandbox := preload("res://sandbox/sandbox.gd")

var load_k := 3118.0
var rows: Array[Dictionary] = []
var proc_start := -1
var proc_end := -1
var proc_raw := ""
var ft_sign := 0
var probe_note := ""
var winner: Dictionary = {}
var t60 := 0.0


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--load_k="):
			load_k = float(a.get_slice("=", 1))
	t60 = float(Sandbox.DEFAULTS.t_settle) + float(Sandbox.DEFAULTS.push_ramp) + 60.0
	await get_tree().process_frame
	proc_start = _count_godot()
	await _run()
	proc_end = _count_godot()
	_write()
	get_tree().quit()


func _count_godot() -> int:
	var out: Array = []
	if OS.get_name() == "Windows":
		var code := OS.execute("tasklist", ["/FO", "CSV", "/NH"], out)
		if code != 0 or out.is_empty():
			return -1
		var n := 0
		for line in String(out[0]).split("\n"):
			if line.to_lower().contains("godot"):
				n += 1
		proc_raw = "tasklist"
		return n
	var code2 := OS.execute("pgrep", ["-i", "godot"], out)
	if out.is_empty():
		return -1
	proc_raw = "pgrep (exit %d)" % code2
	var n2 := 0
	for line in String(out[0]).split("\n"):
		if not line.strip_edges().is_empty():
			n2 += 1
	return n2


static func _m(a: Dictionary, b: Dictionary) -> Dictionary:
	var c := a.duplicate(true)
	c.merge(b, true)
	return c


func _long(ov: Dictionary) -> Dictionary:
	return _m(ov, {"t_total": t60, "win": 10.0})


func _trial(id: String, group: String, label: String, ov: Dictionary) -> Dictionary:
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
	r["load_k_true"] = float(c.get("load_k", load_k))
	r["anchor"] = float(c.get("anchor_k", 0.0)) > 0.0
	r["wall_ms_step"] = wall_us / 1000.0 / maxf(float(r.sim_s) * float(Engine.physics_ticks_per_second), 1.0)
	r["audit_ok"] = (not r.anchor) or int(r.audit_viol) == 0
	r["approved"] = bool(r["pass"]) and bool(r.audit_ok)
	var smp: Array = r.samples
	var t_end := float(smp[smp.size() - 1][0]) if not smp.is_empty() else 0.0
	r["late_creep_l"] = float(r.slip_end_l_mm) - _slip_at(smp, t_end - 30.0, 1)
	r["late_creep_r"] = float(r.slip_end_r_mm) - _slip_at(smp, t_end - 30.0, 2)
	rows.append(r)
	print("%-6s %-48s solver=%.0f disp=%.7f slip=%.2f viol=%d %s" % [id, label, float(r.solver_iter_read),
		float(r.disp), float(r.slip_mm), int(r.audit_viol), _state(r)])
	return r


static func _slip_at(samples: Array, t_rel: float, side_idx: int) -> float:
	var best := 0.0
	var bd := 1.0e9
	for s in samples:
		var d := absf(float(s[0]) - t_rel)
		if d < bd:
			bd = d
			best = float(s[side_idx])
	return best


static func _state(r: Dictionary) -> String:
	if r.approved:
		return "APROVADO"
	var parts: PackedStringArray = []
	if r.anchor and not r.audit_ok:
		parts.append("INVÁLIDO (%d violações de Coulomb)" % int(r.audit_viol))
	if r.exploded:
		parts.append("explodiu")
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
	var s25 := {"foot_contact": "spheres", "sole_r": 0.025, "hinge_lock": true}
	var z4 := _m(s25, {"rigid_ankle": true, "ff_frac": 1.0, "k_lin": kl * 2.0})
	var x1 := _m(s25, {"ff_frac": 0.85})
	print("R9 | Godot %s | %s | %d Hz | load_k=%.0f | processos Godot: %d" % [Engine.get_version_info().string,
		str(ProjectSettings.get_setting("physics/3d/physics_engine")), Engine.physics_ticks_per_second, load_k, proc_start])

	# 1) sondagem do sinal do relato tangencial (60 s, sem âncora). Z4 e X1 têm força do chão
	#    de sinais opostos (R7: Z4 ≈ −36 N, X1 ≈ +71 N), o que torna a checagem forte.
	var pz := await _trial("P_Z4", "sondagem", "Z4, sem âncora, 60 s", _long(z4))
	var px := await _trial("P_X1", "sondagem", "X1, sem âncora, 60 s", _long(x1))
	var sz := _probe_sign(pz)
	var sx := _probe_sign(px)
	ft_sign = sz if sz == sx else 0
	probe_note = "Z4: ΣFt_x relatado %.1f N vs G %.1f N (sinal %d); X1: %.1f N vs %.1f N (sinal %d) → ft_sign = %d%s" % [
		float(pz.sft_x_signed_N), float(pz.g_signed_N), sz, float(px.sft_x_signed_N), float(px.g_signed_N), sx, ft_sign,
		"" if ft_sign != 0 else " (indeterminado: limite e auditoria usam o PIOR CASO, soma de módulos)"]
	print(probe_note)

	# 2) âncora v2, 60 s, solver 16
	var anc := {"anchor_k": 20000.0, "anchor_c": 300.0, "anchor_safety": 0.5, "anchor_fn_window": 8, "ft_sign": ft_sign}
	var cases: Array = [
		["V1", "Z4 + âncora k20000 c300, seg. 0,5, N=8", _m(z4, anc)],
		["V2", "Z4 + âncora k20000 c300, seg. 0,7, N=8", _m(z4, _m(anc, {"anchor_safety": 0.7}))],
		["V3", "Z4 + âncora k60000 c600, seg. 0,5, N=8", _m(z4, _m(anc, {"anchor_k": 60000.0, "anchor_c": 600.0}))],
		["V4", "Z4 + âncora k20000 c300, seg. 0,5, N=16", _m(z4, _m(anc, {"anchor_fn_window": 16}))],
		["V5", "X1 + âncora k20000 c300, seg. 0,5, N=8", _m(x1, anc)],
		# solver alterado: por último
		["V6", "Z4 + solver 64 + âncora k20000, seg. 0,5", _m(z4, _m(anc, {"solver_iter": 64}))],
	]
	for cs in cases:
		await _trial(cs[0], "âncora v2", cs[1], _long(cs[2]))

	# 3) vencedora: aprovada (válida + critério em 60 s) com menor deslizamento máximo
	for r in rows:
		if r.approved and (winner.is_empty() or float(r.slip_mm) < float(winner.slip_mm)):
			winner = r
	if not winner.is_empty():
		var wov: Dictionary = winner.ov
		var wov_off: Dictionary = wov.duplicate(true)
		wov_off["anchor_k"] = 0.0
		# CPU: 3 repetições intercaladas, com e sem âncora, 60 s
		for rep in 3:
			await _trial("CPU_on_%d" % (rep + 1), "cpu", "%s com âncora (rep %d)" % [winner.id, rep + 1], wov)
			await _trial("CPU_off_%d" % (rep + 1), "cpu", "%s sem âncora (rep %d)" % [winner.id, rep + 1], wov_off)
		# sensibilidade ±10%, 60 s
		for f in [0.9, 1.1]:
			var tag := "-10%" if f < 1.0 else "+10%"
			await _trial("M%s" % tag, "sens", "%s, carga %s, ff no nominal" % [winner.id, tag], _m(wov, {"load_k": load_k * f, "ff_load_k": load_k}))
			await _trial("T%s" % tag, "sens", "%s, carga %s, ff acompanha" % [winner.id, tag], _m(wov, {"load_k": load_k * f}))

	# 4) controle de restauração (6 s: compara com o T0 do R4, que era de 6 s)
	await _trial("K0", "controle", "baseline padrão, 6 s (restauração do solver)", {})


func _probe_sign(r: Dictionary) -> int:
	var g := float(r.g_signed_N)
	if absf(g) < 10.0:
		return 0
	var ratio := float(r.sft_x_signed_N) / g
	if ratio >= 0.5:
		return 1
	if ratio <= -0.5:
		return -1
	return 0


func _row(id: String) -> Dictionary:
	for r in rows:
		if r.id == id:
			return r
	return {}


static func _median(a: Array) -> float:
	var b := a.duplicate()
	b.sort()
	if b.is_empty():
		return 0.0
	return float(b[b.size() / 2]) if b.size() % 2 == 1 else (float(b[b.size() / 2 - 1]) + float(b[b.size() / 2])) * 0.5


func _write() -> void:
	var md: PackedStringArray = []
	var contaminated := proc_start != 1 or proc_end != 1
	md.append("# R9 — âncora de atrito estático v2, validação em 60 s (%d Hz, load_k=%.0f N/m)" % [Engine.physics_ticks_per_second, load_k])
	md.append("")
	md.append("- Godot %s, motor `%s`. Critério intacto (avaliado nos 60 s). Juiz da âncora: zero violações na auditoria pareada por passo." % [
		Engine.get_version_info().string, str(ProjectSettings.get_setting("physics/3d/physics_engine"))])
	md.append("- **Premissa:** feedforward com a rigidez conhecida da carga (no produto: força de contato medida). **Âncora:** força externa do chão sobre o pé, hipótese declarada.")
	md.append("- Processos Godot (%s): início %d, fim %d → CPU %s." % [proc_raw, proc_start, proc_end, "**CONTAMINADA**" if contaminated else "limpa"])
	md.append("- Sondagem de sinal: %s." % probe_note)
	md.append("")
	md.append("## 1. Resultados em 60 s")
	md.append("")
	md.append("| id | mudança | solver | desloc. últimos 10 s (m) | desliz. máx E/D (mm) | desliz. fim E/D (mm) | creep tardio 30 s E/D (mm) | erro pelve (mm) | erro juntas (°) | v_rms | ω_max (corpo) | estado |")
	md.append("|---|---|---|---|---|---|---|---|---|---|---|---|")
	for r in rows:
		if r.group == "controle" or r.group == "cpu":
			continue
		md.append("| %s | %s | %.0f | %.7f | %.2f / %.2f | %.2f / %.2f | %+.2f / %+.2f | %.1f | %.2f | %.4f | %.2f (%s) | %s |" % [
			r.id, r.label, float(r.solver_iter_read), float(r.disp), float(r.slip_push_l_mm), float(r.slip_push_r_mm),
			float(r.slip_end_l_mm), float(r.slip_end_r_mm), float(r.late_creep_l), float(r.late_creep_r),
			float(r.perr_mm), float(r.jerr_deg), float(r.v_rms), float(r.w_max), r.w_max_body, _state(r)])
	md.append("")
	md.append("## 2. Auditoria da âncora (juiz: |s·Ft_motor + F_âncora| ≤ μ·Fn no mesmo passo)")
	md.append("")
	md.append("| id | k / c / seg. / N | F âncora média E/D (N) | μ·Fn médio E/D (N) | passos no limite | razão máx. vetorial E/D | razão máx. soma de módulos (R7) | violações / passos | válido |")
	md.append("|---|---|---|---|---|---|---|---|---|")
	for r in rows:
		if not r.anchor or r.group == "cpu":
			continue
		var ov: Dictionary = r.ov
		md.append("| %s | %.0f / %.0f / %.2f / %d | %.1f / %.1f | %.0f / %.0f | %.2f | %.3f / %.3f | %.3f | %d / %d | %s |" % [
			r.id, float(ov.get("anchor_k", 0.0)), float(ov.get("anchor_c", 0.0)), float(ov.get("anchor_safety", 0.0)),
			int(ov.get("anchor_fn_window", 0)), float(r.anc_l_N), float(r.anc_r_N),
			float(r.mu_eff) * float(r.fn_l_N), float(r.mu_eff) * float(r.fn_r_N), float(r.anc_capped_frac),
			float(r.audit_max_l), float(r.audit_max_r), float(r.audit_mod_max), int(r.audit_viol), int(r.audit_steps),
			"sim" if r.audit_ok else "**NÃO**"])
	md.append("")
	md.append("## 3. Série temporal (a cada 5 s após o início do empurrão): desliz. E/D (mm) | desloc. (m)")
	md.append("")
	var series_ids: Array = []
	for r in rows:
		if r.group == "sondagem" or r.group == "âncora v2":
			series_ids.append(r.id)
	var head := "| t (s) |"
	var sep := "|---|"
	for id in series_ids:
		head += " %s |" % id
		sep += "---|"
	md.append(head)
	md.append(sep)
	var n_s := 0
	for id in series_ids:
		n_s = maxi(n_s, (_row(id).samples as Array).size())
	for i in n_s:
		var line := "| %.0f |" % (5.0 * i)
		for id in series_ids:
			var smp: Array = _row(id).samples
			if i < smp.size():
				line += " %.2f / %.2f · %.5f |" % [float(smp[i][1]), float(smp[i][2]), float(smp[i][3])]
			else:
				line += " — |"
		md.append(line)
	md.append("")
	if not winner.is_empty():
		md.append("## 4. Custo de CPU da âncora (%s; 3 repetições intercaladas de 60 s, com × sem âncora)" % winner.id)
		md.append("")
		if contaminated:
			md.append("> **Atenção:** havia outra instância do Godot. Números contaminados.")
			md.append("")
		md.append("| variante | parede ms/passo (mediana) | mínimo | reps | dispersão | script da âncora ms/frame (mediana) | leitura de contato ms/frame (mediana) | controle ms/frame (mediana) |")
		md.append("|---|---|---|---|---|---|---|---|")
		for tag in ["on", "off"]:
			var walls: Array = []
			var anc_ms: Array = []
			var con_ms: Array = []
			var ctl_ms: Array = []
			for rep in 3:
				var r := _row("CPU_%s_%d" % [tag, rep + 1])
				if r.is_empty():
					continue
				walls.append(float(r.wall_ms_step))
				anc_ms.append(float(r.anchor_ms))
				con_ms.append(float(r.contact_ms))
				ctl_ms.append(float(r.ctrl_ms))
			var med := _median(walls)
			var spread := 0.0 if walls.is_empty() or med <= 0.0 else (float(walls.max()) - float(walls.min())) / med
			var reps_s: PackedStringArray = []
			for w in walls:
				reps_s.append("%.4f" % float(w))
			md.append("| %s | %.4f | %.4f | %s | %.0f%%%s | %.4f | %.4f | %.4f |" % ["com âncora" if tag == "on" else "sem âncora",
				med, float(walls.min()) if not walls.is_empty() else 0.0, ", ".join(reps_s), spread * 100.0,
				" (ruidosa)" if spread > 0.2 else "", _median(anc_ms), _median(con_ms), _median(ctl_ms)])
		md.append("")
		md.append("## 5. Sensibilidade a load_k ±10%% (%s, 60 s; informativa — critério avaliado no nominal)" % winner.id)
		md.append("")
		md.append("| id | carga real (N/m) | ff assume (N/m) | desloc. últimos 10 s (m) | margem vs 0,030 (mm) | desliz. máx (mm) | violações | estado |")
		md.append("|---|---|---|---|---|---|---|---|")
		md.append("| %s (nominal) | %.0f | %.0f | %.7f | %+.4f | %.2f | %d | %s |" % [winner.id, load_k, load_k, float(winner.disp),
			(float(winner.disp) - 0.03) * 1000.0, float(winner.slip_mm), int(winner.audit_viol), _state(winner)])
		for r in rows:
			if r.group != "sens":
				continue
			var ov2: Dictionary = r.ov
			var assumed := float(ov2.get("ff_load_k", 0.0))
			if assumed <= 0.0:
				assumed = float(r.load_k_true)
			md.append("| %s | %.0f | %.0f | %.7f | %+.4f | %.2f | %d | %s |" % [r.id, float(r.load_k_true), assumed, float(r.disp),
				(float(r.disp) - 0.03) * 1000.0, float(r.slip_mm), int(r.audit_viol), _state(r)])
		md.append("")
	md.append("## 6. Veredito pelas regras (escritas antes de rodar)")
	md.append("")
	if winner.is_empty():
		var top: Dictionary = {}
		for r in rows:
			if r.group in ["sondagem", "âncora v2"] and bool(r.audit_ok) and not r.exploded and not r.jitter_v and not r.jitter_w:
				if top.is_empty() or float(r.disp) > float(top.disp):
					top = r
		md.append("- **Nenhuma linha aprovada em 60 s.**")
		if not top.is_empty():
			md.append("- Teto sustentado válido: %.7f m em %s (%s), desliz. máx %.2f mm." % [float(top.disp), top.id, top.label, float(top.slip_mm)])
	else:
		md.append("- **Aprovada: %s** (%s) — desloc. %.7f m, desliz. máx %.2f mm, zero violações em %d passos auditados." % [
			winner.id, winner.label, float(winner.disp), float(winner.slip_mm), int(winner.audit_steps)])
		md.append("- Overrides: `%s`" % JSON.stringify(winner.ov))
	for r in rows:
		if r.group != "âncora v2":
			continue
		var late := maxf(float(r.late_creep_l), float(r.late_creep_r))
		var worst_end := maxf(float(r.slip_end_l_mm), float(r.slip_end_r_mm))
		var s := "- %s: %s; creep tardio máx %.2f mm/30 s" % [r.id, _state(r), late]
		if late >= 1.0:
			var rate := late / 30.0
			if worst_end >= 5.0:
				s += " → creep tardio presente; **já acima de 5 mm** no fim"
			else:
				s += " → creep tardio presente; cruzaria 5 mm em ~%.0f s após o fim (extrapolação linear)" % ((5.0 - worst_end) / rate)
		var cf := float(r.anc_capped_frac)
		if r.audit_ok and not r["pass"]:
			if cf > 0.8:
				s += "; âncora no limite em %.0f%% dos passos → orçamento de atrito esgotado" % (cf * 100.0)
			elif cf < 0.2:
				s += "; âncora no limite em só %.0f%% dos passos → ganhos insuficientes" % (cf * 100.0)
		md.append(s + ".")
	var k0 := _row("K0")
	if not k0.is_empty():
		md.append("- K0: solver lido %.0f, desloc. %.4f m, desliz. %.1f mm (esperado: 16; 0,0132 m; 24,5 mm)." % [float(k0.solver_iter_read), float(k0.disp), float(k0.slip_mm)])
	var lo := _row("M-10%")
	var hi := _row("M+10%")
	if not lo.is_empty() and not hi.is_empty():
		var frag: bool = float(lo.disp) < 0.03 or float(hi.disp) < 0.03 or not lo.audit_ok or not hi.audit_ok
		md.append("- Erro de modelo ±10%%: desloc. %.7f / %.7f m → %s." % [float(lo.disp), float(hi.disp), "**frágil**" if frag else "robusto dentro de ±10%"])
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://results"))
	var f := FileAccess.open("res://results/r9_%dhz.md" % Engine.physics_ticks_per_second, FileAccess.WRITE)
	f.store_string("\n".join(md) + "\n")
	f.close()
	var keys: Array = ["id", "group", "label", "solver_iter_read", "load_k_true", "disp", "slip_mm", "slip_push_l_mm", "slip_push_r_mm",
		"slip_end_l_mm", "slip_end_r_mm", "late_creep_l", "late_creep_r", "perr_mm", "jerr_deg", "v_rms", "w_max", "w_max_body",
		"max_sep_mm", "exploded", "mu_eff", "fn_l_N", "fn_r_N", "ft_l_N", "ft_r_N", "sft_x_signed_N", "g_signed_N",
		"anc_l_N", "anc_r_N", "anc_capped_frac", "audit_max_l", "audit_max_r", "audit_mod_max", "audit_viol", "audit_steps",
		"audit_ok", "anchor_ms", "contact_ms", "ctrl_ms", "wall_ms_step", "pass", "approved"]
	var csv: PackedStringArray = [";".join(PackedStringArray(keys))]
	for r in rows:
		var vals: PackedStringArray = []
		for k in keys:
			var v: Variant = r.get(k, "")
			vals.append(("%.7f" % float(v)) if k == "disp" else str(v))
		csv.append(";".join(vals))
	var fc := FileAccess.open("res://results/r9_%dhz.csv" % Engine.physics_ticks_per_second, FileAccess.WRITE)
	fc.store_string("\n".join(csv) + "\n")
	fc.close()
	print("ok: results/r9_%dhz.md" % Engine.physics_ticks_per_second)
