extends Node
## Fechamento — CPU por frame do FG300ss e do H2 (custo incremental da pega de pé) + métricas da vencedora.
##   godot --headless --fixed-fps 240 --path . res://bench/final.tscn -- --load_k=3118
## Rode com o editor FECHADO e sem outra instância do Godot: a CPU só é reportada como válida com 1 processo.
## 5 repetições intercaladas de 60 s (FG300ss, H2, FG300ss, H2, ...).

const Sandbox := preload("res://sandbox/sandbox.gd")
const REPS := 5

var load_k := 3118.0
var rows: Array[Dictionary] = []
var t60 := 0.0
var proc_start := -1
var proc_end := -1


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
		if OS.execute("tasklist", ["/FO", "CSV", "/NH"], out) != 0 or out.is_empty():
			return -1
		var n := 0
		for line in String(out[0]).split("\n"):
			if line.to_lower().contains("godot"):
				n += 1
		return n
	# Conta só binários do Godot: nome do executável contém "godot", sem scripts de shell (*.sh) que também casam.
	if OS.execute("ps", ["-eo", "comm="], out) != 0 or out.is_empty():
		return -1
	var n2 := 0
	for line in String(out[0]).split("\n"):
		var name := line.strip_edges().to_lower()
		if name.contains("godot") and not name.ends_with(".sh"):
			n2 += 1
	return n2


static func _m(a: Dictionary, b: Dictionary) -> Dictionary:
	var c := a.duplicate(true)
	c.merge(b, true)
	return c


static func winner_overrides(kl: float, t_total: float) -> Dictionary:
	## Configuração vencedora (R14, FG300ss). Mesma usada pelo preset da interface.
	return {"foot_contact": "spheres", "sole_r": 0.025, "hinge_lock": true, "rigid_ankle": true, "ff_frac": 1.0,
		"k_lin": kl * 2.0, "diag": true, "t_total": t_total, "win": 10.0,
		"grip_mode": "fixed", "grip_limit": 150.0, "grip_k": 40000.0, "grip_c": 400.0, "hand_ft_sign": 0,
		"fgrip_limit": 300.0, "fgrip_k": 120000.0, "fgrip_c": 900.0}


func _trial(id: String, label: String, ov: Dictionary) -> Dictionary:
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
	r["label"] = label
	r["wall_ms_step"] = wall_us / 1000.0 / maxf(float(r.sim_s) * float(Engine.physics_ticks_per_second), 1.0)
	rows.append(r)
	print("%-8s %-40s disp=%.7f slip=%.2f wall=%.4f ms/passo" % [id, label, float(r.disp), float(r.slip_mm), float(r.wall_ms_step)])
	return r


func _run() -> void:
	var kl := float(Sandbox.DEFAULTS.k_lin)
	var fg := winner_overrides(kl, t60)
	var h2 := fg.duplicate(true)
	h2["fgrip_limit"] = 0.0
	print("FINAL | Godot %s | %s | %d Hz | load_k=%.0f | processos Godot: %d" % [Engine.get_version_info().string,
		str(ProjectSettings.get_setting("physics/3d/physics_engine")), Engine.physics_ticks_per_second, load_k, proc_start])
	for rep in REPS:
		await _trial("FG_%d" % (rep + 1), "FG300ss (rep %d)" % (rep + 1), fg)
		await _trial("H2_%d" % (rep + 1), "H2, sem pega de pé (rep %d)" % (rep + 1), h2)
	await _trial("K0", "baseline padrão, 6 s (controle)", {})


func _row(id: String) -> Dictionary:
	for r in rows:
		if r.id == id:
			return r
	return {}


static func _median(a: Array) -> float:
	if a.is_empty():
		return 0.0
	var b := a.duplicate()
	b.sort()
	var n := b.size()
	return float(b[n / 2]) if n % 2 == 1 else (float(b[n / 2 - 1]) + float(b[n / 2])) * 0.5


static func _at(diag: Array, t_rel: float) -> Dictionary:
	var best: Dictionary = {}
	var bd := 1.0e9
	for s in diag:
		var d := absf(float(s.t) - t_rel)
		if d < bd:
			bd = d
			best = s
	return best


static func _slip_at(samples: Array, t_rel: float, idx: int) -> float:
	var best := 0.0
	var bd := 1.0e9
	for s in samples:
		var d := absf(float(s[0]) - t_rel)
		if d < bd:
			bd = d
			best = float(s[idx])
	return best


static func _grips_valid(r: Dictionary) -> bool:
	for key in ["grip", "fgrip"]:
		var g: Dictionary = r.get(key, {})
		for side in g.keys():
			if int(g[side].viol) > 0:
				return false
	var ca: Dictionary = r.get("contact_audit", {})
	for k in ca.keys():
		if int(ca[k].viol) > 0:
			return false
	return true


func _write() -> void:
	var md: PackedStringArray = []
	var clean := proc_start == 1 and proc_end == 1
	md.append("# Fechamento — CPU por frame e métricas da configuração vencedora (%d Hz, load_k=%.0f N/m)" % [Engine.physics_ticks_per_second, load_k])
	md.append("")
	md.append("- Godot %s, motor `%s`, %d ticks/s%s." % [Engine.get_version_info().string, str(ProjectSettings.get_setting("physics/3d/physics_engine")),
		Engine.physics_ticks_per_second, "" if Engine.physics_ticks_per_second == 240 else " — **ATENÇÃO: o projeto validado usa 240 ticks/s**"])
	md.append("- Processos Godot no início/fim: %d / %d → CPU %s." % [proc_start, proc_end, "**válida**" if clean else "**CONTAMINADA (não usar)**"])
	md.append("- Premissas: pega de mão 150 N (alça/borda), pega de pé 300 N com k = 120 000 N/m (cravos), feedforward com a rigidez conhecida da carga.")
	md.append("")

	# 1. CPU
	md.append("## 1. CPU por frame (%d repetições intercaladas de 60 s; --fixed-fps 240 → 1 passo por frame)" % REPS)
	md.append("")
	md.append("| variante | parede ms/passo (mediana) | mínimo | dispersão | reps | script de controle ms/frame | leitura de contatos ms/frame | pegas + auditoria ms/frame |")
	md.append("|---|---|---|---|---|---|---|---|")
	var med := {}
	for tag in ["FG", "H2"]:
		var walls: Array = []
		var ctrl: Array = []
		var con: Array = []
		var anc: Array = []
		for rep in REPS:
			var r := _row("%s_%d" % [tag, rep + 1])
			if r.is_empty():
				continue
			walls.append(float(r.wall_ms_step))
			ctrl.append(float(r.ctrl_ms))
			con.append(float(r.contact_ms))
			anc.append(float(r.anchor_ms))
		var mw := _median(walls)
		med[tag] = {"wall": mw, "grip": _median(anc), "min": float(walls.min()) if not walls.is_empty() else 0.0}
		var spread := 0.0 if walls.is_empty() or mw <= 0.0 else (float(walls.max()) - float(walls.min())) / mw
		var reps_s: PackedStringArray = []
		for w in walls:
			reps_s.append("%.4f" % float(w))
		md.append("| %s | %.4f | %.4f | %.0f%%%s | %s | %.4f | %.4f | %.4f |" % ["FG300ss (vencedora)" if tag == "FG" else "H2 (sem pega de pé)",
			mw, float(med[tag]["min"]), spread * 100.0, " (ruidosa)" if spread > 0.2 else "", ", ".join(reps_s),
			_median(ctrl), _median(con), _median(anc)])
	md.append("")
	if med.has("FG") and med.has("H2") and float(med["H2"]["wall"]) > 0.0:
		md.append("- Custo incremental da pega de pé (parede, medianas): %+.4f ms/passo (%.2f×). Pelos mínimos: %+.4f ms/passo. Script das pegas + auditoria: %+.4f ms/frame." % [
			float(med["FG"]["wall"]) - float(med["H2"]["wall"]), float(med["FG"]["wall"]) / float(med["H2"]["wall"]),
			float(med["FG"]["min"]) - float(med["H2"]["min"]), float(med["FG"]["grip"]) - float(med["H2"]["grip"])])
		md.append("- Orçamento de referência: a 240 Hz, cada passo tem 4,167 ms de tempo real. Mediana do FG300ss = %.1f%% desse orçamento." % (float(med["FG"]["wall"]) / 4.1667 * 100.0))
	md.append("")

	# 2. determinismo
	var d_fg: Array = []
	for rep in REPS:
		var r := _row("FG_%d" % (rep + 1))
		if not r.is_empty():
			d_fg.append(float(r.disp))
	if not d_fg.is_empty():
		md.append("## 2. Determinismo entre repetições (FG300ss)")
		md.append("")
		md.append("- Deslocamento: mín %.7f m, máx %.7f m (diferença %.7f m)." % [float(d_fg.min()), float(d_fg.max()), float(d_fg.max()) - float(d_fg.min())])
		md.append("")

	# 3. métricas da vencedora (rep 1)
	var w := _row("FG_1")
	if not w.is_empty():
		md.append("## 3. Configuração vencedora FG300ss — métricas em 60 s (repetição 1)")
		md.append("")
		var smp: Array = w.samples
		var t_end := float(smp[smp.size() - 1][0]) if not smp.is_empty() else 0.0
		var cl := float(w.slip_end_l_mm) - _slip_at(smp, t_end - 30.0, 1)
		var cr := float(w.slip_end_r_mm) - _slip_at(smp, t_end - 30.0, 2)
		md.append("| métrica | valor |")
		md.append("|---|---|")
		md.append("| deslocamento útil (média dos últimos 10 s) | %.7f m |" % float(w.disp))
		md.append("| deslizamento dos pés máx E/D (= deflexão da mola da pega) | %.2f / %.2f mm |" % [float(w.slip_push_l_mm), float(w.slip_push_r_mm)])
		md.append("| deslizamento no fim E/D | %.2f / %.2f mm |" % [float(w.slip_end_l_mm), float(w.slip_end_r_mm)])
		md.append("| creep tardio (últimos 30 s) E/D | %+.2f / %+.2f mm |" % [cl, cr])
		md.append("| erro de perseguição da pelve (média dos últimos 10 s) | %.1f mm |" % float(w.perr_mm))
		md.append("| erro angular médio das juntas (últimos 10 s) | %.2f° |" % float(w.jerr_deg))
		md.append("| v_rms da carga / ω_max (corpo) | %.4f m/s / %.2f rad/s (%s) |" % [float(w.v_rms), float(w.w_max), w.w_max_body])
		md.append("| separação máx. de junta / explodiu | %.2f mm / %s |" % [float(w.max_sep_mm), str(w.exploded)])
		md.append("| critério completo | %s |" % ("PASSA" if (w["pass"] and _grips_valid(w)) else "reprova"))
		md.append("| pegas válidas (auditoria por contato) | %s |" % ("sim" if _grips_valid(w) else "NÃO"))
		md.append("")
		var b := _at(w.diag, 60.0)
		var jj: Dictionary = b.get("joints", {})
		if not jj.is_empty():
			md.append("Erro de perseguição sagital por junta aos 60 s (° vs alvo; juntas rígidas não têm alvo de PD):")
			md.append("")
			md.append("| junta | erro sagital (°) | deriva dos eixos travados (°) |")
			md.append("|---|---|---|")
			for jn in jj.keys():
				var j: Dictionary = jj[jn]
				var lock := "—"
				if j.rigid:
					lock = "%.2f" % sqrt(pow(float(j.offaxis_deg), 2) + pow(float(j.spawn_z_deg), 2))
				elif j.hinge:
					lock = "%.2f" % float(j.offaxis_deg)
				md.append("| %s | %s | %s |" % [jn, "—" if j.rigid else "%+.2f" % float(j.track_z_deg), lock])
			md.append("")
		md.append("Pegas (60 s):")
		md.append("")
		md.append("| pega | lado | F média / máx (N) | rompeu | tempo ativo | razão máx. no limite |")
		md.append("|---|---|---|---|---|---|")
		for key in ["grip", "fgrip"]:
			var g: Dictionary = w.get(key, {})
			for side in ["l", "r"]:
				if not g.has(side):
					continue
				var gs: Dictionary = g[side]
				md.append("| %s | %s | %.1f / %.1f | %s | %.0f%% | %.3f |" % ["mão (150 N)" if key == "grip" else "pé (300 N)", "E" if side == "l" else "D",
					float(gs.f_mean), float(gs.f_max), "sim" if gs.broken else "não", float(gs.active_frac) * 100.0, float(gs.audit_max)])
		md.append("")
		var ca: Dictionary = w.get("contact_audit", {})
		md.append("Auditoria por contato (|tangencial do motor + pega| ≤ capacidade + μ·Fn, mesmo passo):")
		md.append("")
		md.append("| contato | passos | razão máx. | violações |")
		md.append("|---|---|---|---|")
		for k in ca.keys():
			md.append("| %s | %d | %.3f | %d |" % [k, int(ca[k].n), float(ca[k].max), int(ca[k].viol)])
		md.append("")
	var k0 := _row("K0")
	if not k0.is_empty():
		md.append("- K0: solver lido %.0f, desloc. %.4f m, desliz. %.1f mm (esperado: 16; 0,0132 m; 24,5 mm)." % [float(k0.solver_iter_read), float(k0.disp), float(k0.slip_mm)])

	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://results"))
	var f := FileAccess.open("res://results/final_%dhz.md" % Engine.physics_ticks_per_second, FileAccess.WRITE)
	f.store_string("\n".join(md) + "\n")
	f.close()
	var csv: PackedStringArray = ["id;caso;disp_m;slip_max_mm;perr_mm;jerr_deg;v_rms;w_max;wall_ms_step;ctrl_ms;contact_ms;grips_audit_ms;grips_valid;pass"]
	for r in rows:
		csv.append("%s;%s;%.7f;%.2f;%.1f;%.2f;%.4f;%.3f;%.4f;%.4f;%.4f;%.4f;%s;%s" % [r.id, r.label, float(r.disp), float(r.slip_mm),
			float(r.perr_mm), float(r.jerr_deg), float(r.v_rms), float(r.w_max), float(r.wall_ms_step), float(r.ctrl_ms),
			float(r.contact_ms), float(r.anchor_ms), str(_grips_valid(r)), str(r["pass"])])
	var fc := FileAccess.open("res://results/final_%dhz.csv" % Engine.physics_ticks_per_second, FileAccess.WRITE)
	fc.store_string("\n".join(csv) + "\n")
	fc.close()
	print("ok: results/final_%dhz.md" % Engine.physics_ticks_per_second)
