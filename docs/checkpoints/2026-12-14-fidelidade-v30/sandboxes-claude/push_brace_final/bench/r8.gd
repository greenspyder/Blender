extends Node
## Rodada R8 — validação final de S64z / S128z (240 Hz).
##   godot --headless --fixed-fps 240 --path . res://bench/r8.tscn -- --load_k=3118
## Rode SEM outra instância do Godot aberta: o runner conta processos no início e no fim
## e marca a medição de CPU como contaminada se houver mais de um.
## Critério intacto: desloc. >= 0,030 m, v_rms <= 0,010 m/s, ω_max <= 3,0 rad/s, desliz. <= 5,0 mm.
## Premissa declarada: o feedforward usa a rigidez da carga (conhecida no sandbox; no produto, força medida).

const Sandbox := preload("res://sandbox/sandbox.gd")

var load_k := 3118.0
var rows: Array[Dictionary] = []
var proc_start := -1
var proc_end := -1
var proc_raw := ""


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--load_k="):
			load_k = float(a.get_slice("=", 1))
	await get_tree().process_frame
	proc_start = _count_godot()
	await _run()
	proc_end = _count_godot()
	_write()
	get_tree().quit()


func _count_godot() -> int:
	## Conta processos do Godot (melhor esforço). Inclui esta instância. -1 = não foi possível.
	var out: Array = []
	var os_name := OS.get_name()
	if os_name == "Windows":
		var code := OS.execute("tasklist", ["/FO", "CSV", "/NH"], out)
		if code != 0 or out.is_empty():
			return -1
		var n := 0
		for line in String(out[0]).split("\n"):
			if line.to_lower().contains("godot"):
				n += 1
		proc_raw = "tasklist"
		return n
	var code2 := OS.execute("pgrep", ["-i", "godot"], out)   # sem -c: o pgrep do macOS não tem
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
	r["wall_ms_step"] = wall_us / 1000.0 / maxf(float(r.sim_s) * float(Engine.physics_ticks_per_second), 1.0)
	rows.append(r)
	print("%-6s %-46s solver=%.0f disp=%.7f slip=%.2f mm wall=%.4f ms %s" % [id, label, float(r.solver_iter_read),
		float(r.disp), float(r.slip_mm), float(r.wall_ms_step), _state(r)])
	return r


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


var z4: Dictionary = {}


func _run() -> void:
	var kl := float(Sandbox.DEFAULTS.k_lin)
	z4 = {"foot_contact": "spheres", "sole_r": 0.025, "hinge_lock": true, "rigid_ankle": true, "ff_frac": 1.0, "k_lin": kl * 2.0}
	print("R8 | Godot %s | %s | %d Hz | load_k=%.0f | processos Godot no início: %d" % [Engine.get_version_info().string,
		str(ProjectSettings.get_setting("physics/3d/physics_engine")), Engine.physics_ticks_per_second, load_k, proc_start])

	# 1) CPU: 3 repetições intercaladas por nível (16 / 64 / 128), trial padrão de 6 s
	for rep in 3:
		for lvl in [16, 64, 128]:
			var ov := z4.duplicate(true)
			if lvl != 16:
				ov["solver_iter"] = lvl
			await _trial("C%d_%d" % [lvl, rep + 1], "cpu", "Z4 solver %d (rep %d)" % [lvl, rep + 1], ov)

	# 2) 60 s contínuos
	var t60 := float(Sandbox.DEFAULTS.t_settle) + float(Sandbox.DEFAULTS.push_ramp) + 60.0
	for lvl in [64, 128]:
		await _trial("L%d" % lvl, "60 s", "Z4 + solver %d, 60 s" % lvl, _m(z4, {"solver_iter": lvl, "t_total": t60, "win": 10.0}))

	# 3) sensibilidade load_k ±10% (critério avaliado só no nominal)
	for lvl in [64, 128]:
		var base := _m(z4, {"solver_iter": lvl})
		await _trial("N%d" % lvl, "sens", "solver %d, load_k nominal" % lvl, base)
		for f in [0.9, 1.1]:
			var tag := "-10%" if f < 1.0 else "+10%"
			await _trial("M%d%s" % [lvl, tag], "sens", "solver %d, carga %s, ff no nominal (erro de modelo)" % [lvl, tag],
				_m(base, {"load_k": load_k * f, "ff_load_k": load_k}))
			await _trial("T%d%s" % [lvl, tag], "sens", "solver %d, carga %s, ff acompanha (modelo perfeito)" % [lvl, tag],
				_m(base, {"load_k": load_k * f}))

	# 4) controle de restauração do solver
	await _trial("K0", "controle", "baseline padrão após solver alterado", {})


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


static func _slip_at(samples: Array, t_rel: float, side_idx: int) -> float:
	## desliz. da amostra mais próxima de t_rel (s após t_settle)
	var best := -1.0
	var bd := 1.0e9
	for s in samples:
		var d := absf(float(s[0]) - t_rel)
		if d < bd:
			bd = d
			best = float(s[side_idx])
	return best


func _write() -> void:
	var md: PackedStringArray = []
	var contaminated := proc_start != 1 or proc_end != 1
	md.append("# R8 — validação final S64z / S128z (%d Hz, load_k=%.0f N/m)" % [Engine.physics_ticks_per_second, load_k])
	md.append("")
	md.append("- Godot %s, motor `%s`. Critério intacto: desloc. ≥ 0,030 m, v_rms ≤ 0,010 m/s, ω_max ≤ 3,0 rad/s, desliz. ≤ 5,0 mm." % [
		Engine.get_version_info().string, str(ProjectSettings.get_setting("physics/3d/physics_engine"))])
	md.append("- Configuração Z4: esferas r=25 mm na sola, tornozelo travado pelo solver, dobradiças em joelho/cotovelo, ff 1,0, k_lin ×2.")
	md.append("- **Premissa do sandbox:** o feedforward usa a rigidez da carga, conhecida aqui. No produto: força de contato medida.")
	md.append("- Processos Godot detectados (%s): início %d, fim %d → medição de CPU %s." % [proc_raw, proc_start, proc_end,
		"**CONTAMINADA (havia outra instância)**" if contaminated else "limpa"])
	md.append("")

	# --- 1. 60 s
	md.append("## 1. 60 s contínuos")
	md.append("")
	md.append("| id | desloc. últimos 10 s (m) | desliz. máx E/D (mm) | desliz. no fim E/D (mm) | creep tardio (últimos 30 s) E/D (mm) | erro pelve (mm) | erro juntas (°) | v_rms | ω_max (corpo) | sep. máx junta (mm) | explodiu | ms/passo (parede) | estado 60 s |")
	md.append("|---|---|---|---|---|---|---|---|---|---|---|---|---|")
	for id in ["L64", "L128"]:
		var r := _row(id)
		if r.is_empty():
			continue
		var smp: Array = r.samples
		var t_end := float(smp[smp.size() - 1][0]) if not smp.is_empty() else 0.0
		var cl := float(r.slip_end_l_mm) - _slip_at(smp, t_end - 30.0, 1)
		var cr := float(r.slip_end_r_mm) - _slip_at(smp, t_end - 30.0, 2)
		r["late_creep_l"] = cl
		r["late_creep_r"] = cr
		md.append("| %s | %.7f | %.2f / %.2f | %.2f / %.2f | %+.2f / %+.2f | %.1f | %.2f | %.4f | %.2f (%s) | %.2f | %s | %.4f | %s |" % [
			id, float(r.disp), float(r.slip_push_l_mm), float(r.slip_push_r_mm), float(r.slip_end_l_mm), float(r.slip_end_r_mm),
			cl, cr, float(r.perr_mm), float(r.jerr_deg), float(r.v_rms), float(r.w_max), r.w_max_body, float(r.max_sep_mm),
			str(r.exploded), float(r.wall_ms_step), _state(r)])
	md.append("")
	md.append("Série temporal (a cada 5 s após o início do empurrão): desliz. atual E/D (mm) e deslocamento da carga (m).")
	md.append("")
	md.append("| t (s) | L64 E/D (mm) | L64 desloc. (m) | L128 E/D (mm) | L128 desloc. (m) |")
	md.append("|---|---|---|---|---|")
	var a64: Array = _row("L64").get("samples", [])
	var a128: Array = _row("L128").get("samples", [])
	for i in maxi(a64.size(), a128.size()):
		var c64 := "—"
		var d64 := "—"
		var c128 := "—"
		var d128 := "—"
		var tt := 0.0
		if i < a64.size():
			tt = float(a64[i][0])
			c64 = "%.2f / %.2f" % [float(a64[i][1]), float(a64[i][2])]
			d64 = "%.7f" % float(a64[i][3])
		if i < a128.size():
			tt = float(a128[i][0])
			c128 = "%.2f / %.2f" % [float(a128[i][1]), float(a128[i][2])]
			d128 = "%.7f" % float(a128[i][3])
		md.append("| %.1f | %s | %s | %s | %s |" % [tt, c64, d64, c128, d128])
	md.append("")

	# --- 2. CPU
	md.append("## 2. Custo de CPU por frame (mediana de 3 repetições intercaladas, trial de 6 s)")
	md.append("")
	if contaminated:
		md.append("> **Atenção:** havia outra instância do Godot no início ou no fim. Números marcados como contaminados.")
		md.append("")
	md.append("| solver | parede ms/passo (mediana) | mínimo | reps (ms/passo) | dispersão | física ms/frame (mediana, monitor) | controle ms/frame (mediana) | custo vs 16 |")
	md.append("|---|---|---|---|---|---|---|---|")
	var base_med := 0.0
	for lvl in [16, 64, 128]:
		var walls: Array = []
		var phys: Array = []
		var ctrl: Array = []
		for rep in 3:
			var r := _row("C%d_%d" % [lvl, rep + 1])
			if r.is_empty():
				continue
			walls.append(float(r.wall_ms_step))
			phys.append(float(r.phys_ms))
			ctrl.append(float(r.ctrl_ms))
		var med := _median(walls)
		if lvl == 16:
			base_med = med
		var spread := 0.0
		if not walls.is_empty() and med > 0.0:
			spread = (float(walls.max()) - float(walls.min())) / med
		var reps_s: PackedStringArray = []
		for w in walls:
			reps_s.append("%.4f" % float(w))
		md.append("| %d | %.4f | %.4f | %s | %.0f%%%s | %.4f | %.4f | %s |" % [lvl, med, float(walls.min()) if not walls.is_empty() else 0.0, ", ".join(reps_s), spread * 100.0,
			" (ruidosa)" if spread > 0.2 else "", _median(phys), _median(ctrl),
			("%.2f×" % (med / base_med)) if base_med > 0.0 else "—"])
	md.append("")

	# --- 3. sensibilidade
	md.append("## 3. Sensibilidade a load_k ±10% (informativa; critério avaliado só no nominal)")
	md.append("")
	md.append("| id | solver | carga real (N/m) | ff assume (N/m) | desloc. (m) | margem vs 0,030 (mm) | desliz. máx (mm) | estado no critério |")
	md.append("|---|---|---|---|---|---|---|---|")
	for r in rows:
		if r.group != "sens":
			continue
		var ov: Dictionary = r.ov
		var assumed := float(ov.get("ff_load_k", 0.0))
		if assumed <= 0.0:
			assumed = float(r.load_k_true)
		md.append("| %s | %.0f | %.0f | %.0f | %.7f | %+.4f | %.2f | %s |" % [r.id, float(r.solver_iter_read), float(r.load_k_true),
			assumed, float(r.disp), (float(r.disp) - 0.03) * 1000.0, float(r.slip_mm), _state(r)])
	md.append("")

	# --- 4. veredito automático pelas regras
	md.append("## 4. Veredito pelas regras (escritas antes de rodar)")
	md.append("")
	for id in ["L64", "L128"]:
		var r := _row(id)
		if r.is_empty():
			continue
		var late := maxf(float(r.get("late_creep_l", 0.0)), float(r.get("late_creep_r", 0.0)))
		var line := "- %s: 60 s %s; creep tardio máx %.2f mm em 30 s" % [id, "**PASSA**" if r["pass"] else "**NÃO passa** (" + _state(r) + ")", late]
		if late >= 1.0:
			var rate := late / 30.0
			var worst_end := maxf(float(r.slip_end_l_mm), float(r.slip_end_r_mm))
			var t_cross := (5.0 - worst_end) / rate if rate > 0.0 and worst_end < 5.0 else 0.0
			line += " → **creep tardio presente** (%.3f mm/s; cruza 5 mm em ~%.0f s após o fim do teste por extrapolação linear)" % [rate, t_cross]
		else:
			line += " → sem creep tardio relevante (< 1,0 mm em 30 s)"
		md.append(line + ".")
	var k0 := _row("K0")
	if not k0.is_empty():
		md.append("- K0: solver lido %.0f, desloc. %.4f m, desliz. %.1f mm (esperado: 16; 0,0132 m; 24,5 mm)." % [float(k0.solver_iter_read), float(k0.disp), float(k0.slip_mm)])
	for lvl in [64, 128]:
		var lo := _row("M%d-10%%" % lvl)
		var hi := _row("M%d+10%%" % lvl)
		if not lo.is_empty() and not hi.is_empty():
			var frag := float(hi.disp) < 0.03 or float(lo.disp) < 0.03
			md.append("- Solver %d com erro de modelo de ±10%%: desloc. %.7f / %.7f m → %s." % [lvl, float(lo.disp), float(hi.disp),
				"**frágil** (cai abaixo de 0,030 m)" if frag else "robusto dentro de ±10%"])

	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://results"))
	var f := FileAccess.open("res://results/r8_%dhz.md" % Engine.physics_ticks_per_second, FileAccess.WRITE)
	f.store_string("\n".join(md) + "\n")
	f.close()
	var csv: PackedStringArray = []
	var keys: Array = ["id", "group", "label", "solver_iter_read", "load_k_true", "disp", "slip_mm", "slip_push_l_mm", "slip_push_r_mm",
		"slip_end_l_mm", "slip_end_r_mm", "late_creep_l", "late_creep_r", "creep_mm", "perr_mm", "jerr_deg", "v_rms", "w_max",
		"w_max_body", "max_sep_mm", "exploded", "jitter_v", "jitter_w", "phys_ms", "ctrl_ms", "wall_ms_step", "pass"]
	csv.append(";".join(PackedStringArray(keys)))
	for r in rows:
		var vals: PackedStringArray = []
		for k in keys:
			var v: Variant = r.get(k, "")
			vals.append(("%.7f" % float(v)) if k == "disp" else str(v))
		csv.append(";".join(vals))
	var fc := FileAccess.open("res://results/r8_%dhz.csv" % Engine.physics_ticks_per_second, FileAccess.WRITE)
	fc.store_string("\n".join(csv) + "\n")
	fc.close()
	print("ok: results/r8_%dhz.md" % Engine.physics_ticks_per_second)
