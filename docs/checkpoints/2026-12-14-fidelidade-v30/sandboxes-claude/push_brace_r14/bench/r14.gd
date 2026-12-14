extends Node
## Rodada R14 — pega de pé de 300 N com rigidez maior + fechamento do critério completo (240 Hz, 60 s).
##   godot --headless --fixed-fps 240 --path . res://bench/r14.tscn -- --load_k=3118
## Critério completo intacto e reportado; os pés são problema separado (decisão do projeto).
## Métrica de decisão desta rodada: "mecanismo das mãos fechado" (regras no README_R14).
## Decomposição telescópica (exata) da posição X da face da carga:
##   face_x = pés + (pelve − pés) + (ombros − pelve) + (mãos − ombros) + (face − mãos)
## Casos: H2, FG300 (k 20000), FG300s (k 60000), FG300ss (k 120000), FG300s_i (k 60000, forma implícita — diagnóstico declarado), K0.
## Feche o editor e outras instâncias do Godot: CPU/sensibilidade só rodam se houver aprovado e 1 processo.

const Sandbox := preload("res://sandbox/sandbox.gd")
const COMPS := ["c_foot", "c_legs", "c_spine", "c_arm", "c_contact"]
const COMP_NAMES := {"c_foot": "pés (desliz.)", "c_legs": "pernas (pelve − pés)", "c_spine": "tronco (ombros − pelve)",
	"c_arm": "braços (mãos − ombros)", "c_contact": "contato (face − mãos)"}

var load_k := 3118.0
var rows: Array[Dictionary] = []
var t60 := 0.0


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--load_k="):
			load_k = float(a.get_slice("=", 1))
	t60 = float(Sandbox.DEFAULTS.t_settle) + float(Sandbox.DEFAULTS.push_ramp) + 60.0
	await get_tree().process_frame
	await _run()
	_write()
	get_tree().quit()


static func _m(a: Dictionary, b: Dictionary) -> Dictionary:
	var c := a.duplicate(true)
	c.merge(b, true)
	return c


func _trial(id: String, label: String, ov: Dictionary) -> Dictionary:
	var c := {"load_k": load_k}
	c.merge(ov, true)
	var sb := Sandbox.new()
	sb.setup(c)
	var w0 := Time.get_ticks_usec()
	add_child(sb)
	var r: Dictionary = await sb.trial_finished
	r["wall_ms_step"] = float(Time.get_ticks_usec() - w0) / 1000.0 / maxf(float(r.sim_s) * float(Engine.physics_ticks_per_second), 1.0)
	sb.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
	r["id"] = id
	r["label"] = label
	r["ov"] = ov
	rows.append(r)
	print("%-6s %-44s solver=%.0f disp=%.7f slip=%.2f amostras=%d" % [id, label, float(r.solver_iter_read), float(r.disp),
		float(r.slip_mm), (r.diag as Array).size()])
	return r


var proc_start := -1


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
	OS.execute("pgrep", ["-i", "godot"], out)
	if out.is_empty():
		return -1
	var n2 := 0
	for line in String(out[0]).split("\n"):
		if not line.strip_edges().is_empty():
			n2 += 1
	return n2


func _run() -> void:
	proc_start = _count_godot()
	var kl := float(Sandbox.DEFAULTS.k_lin)
	var z4 := {"foot_contact": "spheres", "sole_r": 0.025, "hinge_lock": true, "rigid_ankle": true, "ff_frac": 1.0,
		"k_lin": kl * 2.0, "diag": true, "t_total": t60, "win": 10.0}
	print("R12 | Godot %s | %s | %d Hz | load_k=%.0f | processos Godot: %d" % [Engine.get_version_info().string,
		str(ProjectSettings.get_setting("physics/3d/physics_engine")), Engine.physics_ticks_per_second, load_k, proc_start])
	var g2 := _m(z4, {"grip_mode": "fixed", "grip_limit": 150.0, "grip_k": 40000.0, "grip_c": 400.0, "hand_ft_sign": 0})
	await _trial("H2", "G2 nas mãos, sem pega de pé (regressão)", g2)
	await _trial("FG300", "G2 + pé 300 N, k 20000, c 300 (regressão R13)", _m(g2, {"fgrip_limit": 300.0, "fgrip_k": 20000.0, "fgrip_c": 300.0}))
	await _trial("FG300s", "G2 + pé 300 N, k 60000, c 600", _m(g2, {"fgrip_limit": 300.0, "fgrip_k": 60000.0, "fgrip_c": 600.0}))
	await _trial("FG300ss", "G2 + pé 300 N, k 120000, c 900", _m(g2, {"fgrip_limit": 300.0, "fgrip_k": 120000.0, "fgrip_c": 900.0}))
	await _trial("FG300s_i", "G2 + pé 300 N, k 60000, c 600, forma implícita (diagnóstico)", _m(g2, {"fgrip_limit": 300.0, "fgrip_k": 60000.0, "fgrip_c": 600.0, "fgrip_implicit": true}))
	# aprovado = critério completo + grip válido (se houver grip)
	var best: Dictionary = {}
	for r in rows:
		if r["pass"] and _grip_valid(r) and r.id != "FG300s_i" and (best.is_empty() or float(r.slip_mm) < float(best.slip_mm)):
			best = r
	if not best.is_empty():
		var wov: Dictionary = best.ov
		for f in [0.9, 1.1]:
			var tag := "-10%" if f < 1.0 else "+10%"
			await _trial("M%s" % tag, "%s, carga %s, ff no nominal" % [best.id, tag], _m(wov, {"load_k": load_k * f, "ff_load_k": load_k}))
			await _trial("T%s" % tag, "%s, carga %s, ff acompanha" % [best.id, tag], _m(wov, {"load_k": load_k * f}))
		if proc_start == 1:
			for rep in 3:
				await _trial("CPU_on_%d" % (rep + 1), "%s (rep %d, CPU, com pega de pé)" % [best.id, rep + 1], wov)
				await _trial("CPU_off_%d" % (rep + 1), "H2 (rep %d, CPU, sem pega de pé)" % (rep + 1), g2)
	await _trial("K0", "baseline padrão, 6 s (controle)", {})


static func _state_short(r: Dictionary) -> String:
	var p: PackedStringArray = []
	if r.exploded:
		p.append("explodiu")
	if r.jitter_v or r.jitter_w:
		p.append("jitter (v_rms %.4f, ω_max %.2f em %s)" % [float(r.v_rms), float(r.w_max), r.w_max_body])
	if float(r.slip_mm) > 5.0:
		p.append("desliz. pés %.2f mm" % float(r.slip_mm))
	if float(r.disp) < 0.03:
		p.append("desloc. %.5f m" % float(r.disp))
	if not _grip_valid(r):
		p.append("pega inválida")
	return ", ".join(p) if not p.is_empty() else "—"


static func _grip_valid(r: Dictionary) -> bool:
	## válido = zero violações no limite de cada pega (mão e pé) E na auditoria por contato (regra do R13)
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


static func _has_grip(r: Dictionary) -> bool:
	return not (r.get("grip", {}) as Dictionary).is_empty() or not (r.get("fgrip", {}) as Dictionary).is_empty()


static func _mu_hand(ov: Dictionary) -> float:
	var hf := float(ov.get("hand_friction", 0.0))
	if hf <= 0.0:
		return 1.0
	return hf if bool(ov.get("hand_rough", false)) else minf(hf, 1.0)


func _row(id: String) -> Dictionary:
	for r in rows:
		if r.id == id:
			return r
	return {}


static func _slip_at(samples: Array, t_rel: float, side_idx: int) -> float:
	var best := 0.0
	var bd := 1.0e9
	for sm in samples:
		var d := absf(float(sm[0]) - t_rel)
		if d < bd:
			bd = d
			best = float(sm[side_idx])
	return best


static func _at(diag: Array, t_rel: float) -> Dictionary:
	var best: Dictionary = {}
	var bd := 1.0e9
	for s in diag:
		var d := absf(float(s.t) - t_rel)
		if d < bd:
			bd = d
			best = s
	return best


func _write() -> void:
	var md: PackedStringArray = []
	md.append("# R14 — pega de pé 300 N com rigidez maior, 60 s (%d Hz, load_k=%.0f N/m)" % [Engine.physics_ticks_per_second, load_k])
	md.append("")
	md.append("- Godot %s, motor `%s`. Critério completo intacto e reportado; pés = problema separado. Regra nova pré-registrada para casos com pega (ver README_R13). Premissas declaradas: pega de mão 150 N (alça/borda) e pega de pé (cravos)." % [
		Engine.get_version_info().string, str(ProjectSettings.get_setting("physics/3d/physics_engine"))])
	md.append("- Premissa do sandbox: feedforward com rigidez conhecida da carga.")
	md.append("- Referência da deriva: amostra de t = 5 s após o início do empurrão (pico do transitório nas rodadas R8/R9) → t = 60 s.")
	md.append("")
	var ids := ["H2", "FG300", "FG300s", "FG300ss", "FG300s_i"]

	# 1. resumo
	md.append("## 1. Resumo")
	md.append("")
	md.append("| id | caso | solver | desloc. 5 s (m) | desloc. 60 s (m) | queda 5→60 s (mm) | desliz. máx E/D (mm) |")
	md.append("|---|---|---|---|---|---|---|")
	for id in ids:
		var r := _row(id)
		if r.is_empty():
			continue
		var a := _at(r.diag, 5.0)
		var b := _at(r.diag, 60.0)
		md.append("| %s | %s | %.0f | %.5f | %.5f | %.2f | %.2f / %.2f |" % [id, r.label, float(r.solver_iter_read), float(a.disp), float(b.disp),
			(float(a.disp) - float(b.disp)) * 1000.0, float(r.slip_push_l_mm), float(r.slip_push_r_mm)])
	md.append("")

	# 2. decomposição
	md.append("## 2. Decomposição da variação da face da carga em X (mm; positivo = para a frente)")
	md.append("")
	md.append("| id | intervalo | Δ face | pés | pernas | tronco | braços | contato | soma das partes | maior contribuição para a queda |")
	md.append("|---|---|---|---|---|---|---|---|---|---|")
	var verdicts: PackedStringArray = []
	for id in ids:
		var r := _row(id)
		if r.is_empty():
			continue
		var d0 := _at(r.diag, 0.0)
		var d5 := _at(r.diag, 5.0)
		var d60 := _at(r.diag, 60.0)
		for pair in [[d0, d5, "0→5 s"], [d5, d60, "5→60 s"]]:
			var a: Dictionary = pair[0]
			var b: Dictionary = pair[1]
			var dface := (float(b.face_x) - float(a.face_x)) * 1000.0
			var parts := {}
			var ssum := 0.0
			for c in COMPS:
				parts[c] = (float(b[c]) - float(a[c])) * 1000.0
				ssum += float(parts[c])
			var top := ""
			var share := 0.0
			if pair[2] == "5→60 s" and dface < 0.0:
				for c in COMPS:
					var sh := float(parts[c]) / dface   # dface < 0 aqui: parte negativa → fração positiva
					if sh > share:
						share = sh
						top = c
			md.append("| %s | %s | %+.2f | %+.2f | %+.2f | %+.2f | %+.2f | %+.2f | %+.2f | %s |" % [id, pair[2], dface,
				float(parts.c_foot), float(parts.c_legs), float(parts.c_spine), float(parts.c_arm), float(parts.c_contact), ssum,
				("%s (%.0f%%)" % [COMP_NAMES[top], share * 100.0]) if top != "" else "—"])
			if pair[2] == "5→60 s":
				r["dec"] = {"dface": dface, "parts": parts, "top": top, "share": share, "sum": ssum}
	md.append("")

	# 3. mãos
	md.append("## 3. Mãos na face da carga (5 → 60 s)")
	md.append("")
	md.append("| id | Δy mão E/D (mm) | Δz mão E/D (mm) | Fn mão E/D 5 s (N) | Fn mão E/D 60 s (N) | Ft mão E/D 60 s (N) | util mão E/D 60 s (μ do caso) |")
	md.append("|---|---|---|---|---|---|---|")
	for id in ids:
		var r := _row(id)
		if r.is_empty():
			continue
		var a := _at(r.diag, 5.0)
		var b := _at(r.diag, 60.0)
		var dyl := (float(b.hand_l_y) - float(a.hand_l_y)) * 1000.0
		var dyr := (float(b.hand_r_y) - float(a.hand_r_y)) * 1000.0
		var dzl := (float(b.hand_l_z) - float(a.hand_l_z)) * 1000.0
		var dzr := (float(b.hand_r_z) - float(a.hand_r_z)) * 1000.0
		r["hand_slide"] = maxf(maxf(absf(dyl), absf(dyr)), maxf(absf(dzl), absf(dzr)))
		var mu := _mu_hand(r.ov)
		var ul := float(b.hft_l) / (mu * float(b.hfn_l)) if float(b.hfn_l) > 1.0 else 0.0
		var ur := float(b.hft_r) / (mu * float(b.hfn_r)) if float(b.hfn_r) > 1.0 else 0.0
		r["hand_util"] = maxf(ul, ur)
		r["hand_contact_both"] = float(b.hfn_l) > 1.0 and float(b.hfn_r) > 1.0
		md.append("| %s | %+.2f / %+.2f | %+.2f / %+.2f | %.1f / %.1f | %.1f / %.1f | %.1f / %.1f | %.2f / %.2f |" % [id, dyl, dyr, dzl, dzr,
			float(a.hfn_l), float(a.hfn_r), float(b.hfn_l), float(b.hfn_r), float(b.hft_l), float(b.hft_r), ul, ur])
	md.append("")

	# 4. juntas
	md.append("## 4. Juntas (5 → 60 s): erro de perseguição sagital (vs alvo) e deriva dos eixos travados (vs pose inicial)")
	md.append("")
	for id in ids:
		var r := _row(id)
		if r.is_empty():
			continue
		var a := _at(r.diag, 5.0)
		var b := _at(r.diag, 60.0)
		md.append("### %s" % id)
		md.append("")
		md.append("| junta | tipo | erro sagital 5 s (°) | erro sagital 60 s (°) | Δ (°) | deriva eixos travados 5 s (°) | 60 s (°) | Δ (°) |")
		md.append("|---|---|---|---|---|---|---|---|")
		var worst_track := 0.0
		var worst_track_j := ""
		var worst_lock := 0.0
		var worst_lock_j := ""
		for jn in (b.joints as Dictionary).keys():
			var ja: Dictionary = a.joints[jn]
			var jb: Dictionary = b.joints[jn]
			var kind := "rígida" if jb.rigid else ("dobradiça" if jb.hinge else "PD 3 eixos")
			# rígida: tudo é travado (desvio total vs pose inicial); dobradiça: eixos fora do sagital
			var la := sqrt(pow(float(ja.offaxis_deg), 2) + pow(float(ja.spawn_z_deg), 2)) if ja.rigid else float(ja.offaxis_deg)
			var lb := sqrt(pow(float(jb.offaxis_deg), 2) + pow(float(jb.spawn_z_deg), 2)) if jb.rigid else float(jb.offaxis_deg)
			var lock_a := "%.2f" % la if (ja.rigid or ja.hinge) else "—"
			var lock_b := "%.2f" % lb if (jb.rigid or jb.hinge) else "—"
			var lock_d := "%+.2f" % (lb - la) if (jb.rigid or jb.hinge) else "—"
			var trk_d := float(jb.track_z_deg) - float(ja.track_z_deg)
			md.append("| %s | %s | %s | %s | %s | %s | %s | %s |" % [jn, kind,
				"—" if jb.rigid else "%+.2f" % float(ja.track_z_deg), "—" if jb.rigid else "%+.2f" % float(jb.track_z_deg),
				"—" if jb.rigid else "%+.2f" % trk_d, lock_a, lock_b, lock_d])
			if not jb.rigid and absf(trk_d) > absf(worst_track):
				worst_track = trk_d
				worst_track_j = jn
			if (jb.rigid or jb.hinge) and absf(lb - la) > absf(worst_lock):
				worst_lock = lb - la
				worst_lock_j = jn
		r["worst_track"] = [worst_track_j, worst_track]
		r["worst_lock"] = [worst_lock_j, worst_lock]
		md.append("")

	# 5. séries
	md.append("## 5. Séries a cada 5 s: forças (médias do intervalo) e posições")
	md.append("")
	for id in ids:
		var r := _row(id)
		if r.is_empty():
			continue
		md.append("### %s" % id)
		md.append("")
		md.append("| t (s) | desloc. (m) | F_cpl (N) | F_carga (N) | ff (N) | G = F_carga − F_cpl (N) | ΣFn mãos (N) | ΣFn pés (N) | pelve x (mm) | tronco x (mm) | pelve y (mm) | incl. pelve (°) | incl. tronco (°) |")
		md.append("|---|---|---|---|---|---|---|---|---|---|---|---|---|")
		for s in r.diag:
			md.append("| %.0f | %.5f | %.1f | %.1f | %.1f | %+.1f | %.1f | %.0f | %+.2f | %+.2f | %.2f | %+.2f | %+.2f |" % [float(s.t), float(s.disp),
				float(s.f_cpl), float(s.f_load), float(s.ff), float(s.f_load) - float(s.f_cpl), float(s.hfn_l) + float(s.hfn_r),
				float(s.ffn_l) + float(s.ffn_r), float(s.pel_x) * 1000.0, float(s.tor_x) * 1000.0, float(s.pel_y) * 1000.0,
				float(s.pel_pitch_deg), float(s.tor_pitch_deg)])
		md.append("")

	# 6. veredito
	md.append("## 5b. Grip — auditoria por passo (juiz: |F_grip aplicada| ≤ limite medido no mesmo passo)")
	md.append("")
	md.append("| id | mão | engatou | rompeu (t s / desloc. na ruptura m / força exigida N) | soltou sem contato | F média / máx (N) | tempo ativo | ≥ 90% do limite | razão máx. | violações / passos auditados | válido |")
	md.append("|---|---|---|---|---|---|---|---|---|---|---|")
	for id in ["H2", "FG300", "FG300s", "FG300ss", "FG300s_i"]:
		var r := _row(id)
		if r.is_empty():
			continue
		var g: Dictionary = r.get("grip", {})
		for side in ["l", "r"]:
			if not g.has(side):
				md.append("| %s | %s | — | — | — | — | — | — | — | — | — |" % [id, side])
				continue
			var gs: Dictionary = g[side]
			var brk := "não" if not gs.broken else "%.2f / %.5f / %.1f" % [float(gs.break_t), float(gs.break_disp), float(gs.demand_at_break)]
			md.append("| %s | %s | %s | %s | %s | %.1f / %.1f | %.0f%% | %.0f%% | %.3f | %d / %d | %s |" % [id, "E" if side == "l" else "D",
				"sim" if gs.engaged else "não", brk, "sim" if gs.released else "não", float(gs.f_mean), float(gs.f_max),
				float(gs.active_frac) * 100.0, float(gs.near_frac) * 100.0, float(gs.audit_max), int(gs.viol), int(gs.audit_n),
				"sim" if int(gs.viol) == 0 else "**NÃO**"])
	md.append("")
	md.append("## 5b'. Pega de pé — auditoria do limite declarado (por construção: a força nunca é aplicada acima do limite)")
	md.append("")
	md.append("| id | pé | engatou | rompeu (t s / desloc. carga m / desliz. pé mm / força exigida N) | soltou sem contato | F média / máx (N) | tempo ativo | ≥ 90% do limite | razão máx. | violações / passos | válido |")
	md.append("|---|---|---|---|---|---|---|---|---|---|---|")
	for id in ["FG300", "FG300s", "FG300ss", "FG300s_i"]:
		var r := _row(id)
		if r.is_empty():
			continue
		var g: Dictionary = r.get("fgrip", {})
		for side in ["l", "r"]:
			if not g.has(side):
				md.append("| %s | %s | — | — | — | — | — | — | — | — | — |" % [id, side])
				continue
			var gs: Dictionary = g[side]
			var brk := "não" if not gs.broken else "%.2f / %.5f / %.1f / %.1f" % [float(gs.break_t), float(gs.break_disp), float(gs.break_slip_mm), float(gs.demand_at_break)]
			md.append("| %s | %s | %s | %s | %s | %.1f / %.1f | %.0f%% | %.0f%% | %.3f | %d / %d | %s |" % [id, "E" if side == "l" else "D",
				"sim" if gs.engaged else "não", brk, "sim" if gs.released else "não", float(gs.f_mean), float(gs.f_max),
				float(gs.active_frac) * 100.0, float(gs.near_frac) * 100.0, float(gs.audit_max), int(gs.viol), int(gs.audit_n),
				"sim" if int(gs.viol) == 0 else "**NÃO**"])
	md.append("")
	md.append("## 5b''. Deflexão da mola da pega × creep (separação obrigatória)")
	md.append("")
	md.append("| id | k (N/m) | pé | F da pega no fim (N) | deflexão medida no fim (mm) | F/k (mm) | deflexão máx (mm) | creep tardio 30 s (mm) | desliz. máx (critério, mm) | leitura |")
	md.append("|---|---|---|---|---|---|---|---|---|---|")
	for id in ["FG300", "FG300s", "FG300ss", "FG300s_i"]:
		var r := _row(id)
		if r.is_empty():
			continue
		var g: Dictionary = r.get("fgrip", {})
		var kk := float((r.ov as Dictionary).get("fgrip_k", 0.0))
		var smp: Array = r.samples
		var t_end := float(smp[smp.size() - 1][0]) if not smp.is_empty() else 0.0
		for side in ["l", "r"]:
			if not g.has(side):
				continue
			var gs: Dictionary = g[side]
			var idx := 1 if side == "l" else 2
			var slip_end := float(r.slip_end_l_mm) if side == "l" else float(r.slip_end_r_mm)
			var creep := slip_end - _slip_at(smp, t_end - 30.0, idx)
			var fk := float(gs.f_end) / kk * 1000.0 if kk > 0.0 else 0.0
			var slip_max := float(r.slip_push_l_mm) if side == "l" else float(r.slip_push_r_mm)
			var reading := "rompeu" if gs.broken else ("deflexão de mola (creep < 1 mm)" if absf(creep) < 1.0 else "deflexão + creep tardio")
			md.append("| %s | %.0f | %s | %.1f | %.2f | %.2f | %.2f | %+.2f | %.2f | %s |" % [id, kk, "E" if side == "l" else "D",
				float(gs.f_end), float(gs.defl_end_mm), fk, float(gs.defl_max_mm), creep, slip_max, reading])
	md.append("")
	md.append("## 5c. Auditoria por contato — regra pré-registrada (|tangencial do motor + pega| ≤ capacidade declarada + μ·Fn, mesmo passo)")
	md.append("")
	md.append("| id | contato | passos auditados | razão máx. | violações | passos em pior caso (antes da sondagem) | válido |")
	md.append("|---|---|---|---|---|---|---|")
	for id in ids:
		var r := _row(id)
		if r.is_empty():
			continue
		var ca: Dictionary = r.get("contact_audit", {})
		if ca.is_empty():
			md.append("| %s | — (sem pega) | — | — | — | — | — |" % id)
			continue
		for k in ["mao_l", "mao_r", "pe_l", "pe_r"]:
			if not ca.has(k):
				continue
			var a: Dictionary = ca[k]
			md.append("| %s | %s | %d | %.3f | %d | %d | %s |" % [id, k, int(a.n), float(a.max), int(a.viol), int(a.worst_case_steps),
				"sim" if int(a.viol) == 0 else "**NÃO**"])
	md.append("")
	md.append("## 5c'. Sondagem do sinal no próprio caso (normal com sinal: carga→mão aponta −X; chão→pé aponta +Y)")
	md.append("")
	md.append("| id | mão: média normal relatada (N) | sinal mão | pé: média normal relatada (N) | sinal pé |")
	md.append("|---|---|---|---|---|")
	for id in ids:
		var r := _row(id)
		if r.is_empty():
			continue
		md.append("| %s | %+.1f | %+d | %+.1f | %+d |" % [id, float(r.hand_probe_mean_x), int(r.hand_probe_sign), float(r.foot_probe_mean_y), int(r.foot_probe_sign)])
	md.append("")
	md.append("## 5d. Métricas por caso (60 s)")
	md.append("")
	md.append("| id | desliz. pés máx E/D (mm) | creep tardio pés 30 s E/D (mm) | erro pelve (mm) | erro sagital 60 s ombro E/D (°) | cotovelo E/D (°) | v_rms | ω_max (corpo) | explodiu |")
	md.append("|---|---|---|---|---|---|---|---|---|")
	for id in ids:
		var r := _row(id)
		if r.is_empty():
			continue
		var smp: Array = r.samples
		var t_end := float(smp[smp.size() - 1][0]) if not smp.is_empty() else 0.0
		var cl := float(r.slip_end_l_mm) - _slip_at(smp, t_end - 30.0, 1)
		var cr := float(r.slip_end_r_mm) - _slip_at(smp, t_end - 30.0, 2)
		var b := _at(r.diag, 60.0)
		var jj: Dictionary = b.get("joints", {})
		md.append("| %s | %.2f / %.2f | %+.2f / %+.2f | %.1f | %+.2f / %+.2f | %+.2f / %+.2f | %.4f | %.2f (%s) | %s |" % [id,
			float(r.slip_push_l_mm), float(r.slip_push_r_mm), cl, cr, float(r.perr_mm),
			float(jj.shoulder_l.track_z_deg), float(jj.shoulder_r.track_z_deg), float(jj.elbow_l.track_z_deg), float(jj.elbow_r.track_z_deg),
			float(r.v_rms), float(r.w_max), r.w_max_body, str(r.exploded)])
	md.append("")
	var sens_ids: Array = []
	for r in rows:
		if String(r.id).begins_with("M") or String(r.id).begins_with("T"):
			sens_ids.append(r.id)
	if not sens_ids.is_empty():
		md.append("## 5e. Aprovado no nominal: sensibilidade a load_k ±10% (60 s)")
		md.append("")
		md.append("| id | caso | desloc. últimos 10 s (m) | margem vs 0,030 (mm) | desliz. máx (mm) | pegas válidas | estado |")
		md.append("|---|---|---|---|---|---|---|")
		for id in sens_ids:
			var r := _row(id)
			md.append("| %s | %s | %.7f | %+.4f | %.2f | %s | %s |" % [id, r.label, float(r.disp), (float(r.disp) - 0.03) * 1000.0,
				float(r.slip_mm), "sim" if _grip_valid(r) else "NÃO", "PASSA" if (r["pass"] and _grip_valid(r)) else _state_short(r)])
		md.append("")
		md.append("## 5f. CPU (3 repetições intercaladas de 60 s: com × sem pega de pé)")
		md.append("")
		if proc_start != 1:
			md.append("> CPU não medida: havia %d processos Godot no início." % proc_start)
		else:
			md.append("| variante | parede ms/passo (mediana) | mínimo | reps | dispersão |")
			md.append("|---|---|---|---|---|")
			for tag in ["on", "off"]:
				var walls: Array = []
				for rep in 3:
					var r := _row("CPU_%s_%d" % [tag, rep + 1])
					if not r.is_empty():
						walls.append(float(r.wall_ms_step))
				walls.sort()
				var med := float(walls[walls.size() / 2]) if not walls.is_empty() else 0.0
				var spread := 0.0 if walls.is_empty() or med <= 0.0 else (float(walls.max()) - float(walls.min())) / med
				var reps_s: PackedStringArray = []
				for w in walls:
					reps_s.append("%.4f" % float(w))
				md.append("| %s | %.4f | %.4f | %s | %.0f%%%s |" % ["com pega de pé" if tag == "on" else "sem pega de pé (H2)", med,
					float(walls.min()) if not walls.is_empty() else 0.0, ", ".join(reps_s), spread * 100.0, " (ruidosa)" if spread > 0.2 else ""])
		md.append("")
	md.append("## 6. Veredito pelas regras (escritas antes de rodar)")
	md.append("")
	for id in ids:
		var r := _row(id)
		if r.is_empty() or not r.has("dec"):
			continue
		var dec: Dictionary = r.dec
		var ok := absf(float(dec.sum) - float(dec.dface)) <= 0.5
		var line := "- %s: queda 5→60 s de %.2f mm; soma das partes %s (%+.2f vs %+.2f mm)" % [id, -float(dec.dface),
			"confere" if ok else "**NÃO confere — medição inconsistente**", float(dec.sum), float(dec.dface)]
		if float(dec.dface) >= 0.0:
			line += "; sem queda no intervalo"
		elif float(dec.share) >= 0.5:
			line += "; **causa principal: %s (%.0f%%)**" % [COMP_NAMES[dec.top], float(dec.share) * 100.0]
			if dec.top == "c_arm":
				var hs := float(r.get("hand_slide", 0.0))
				if hs >= 10.0:
					line += " → mãos escorregam na face (%.1f mm)" % hs
				elif hs < 2.0:
					line += " → mãos paradas na face (%.1f mm): deriva nas juntas dos braços ou no controle" % hs
				else:
					line += " → escorregamento da mão ambíguo (%.1f mm)" % hs
		else:
			var parts: Dictionary = dec.parts
			var keys := COMPS.duplicate()
			keys.sort_custom(func(x, y): return float(parts[x]) < float(parts[y]))
			line += "; sem componente ≥ 50%%: as duas maiores são %s (%+.2f) e %s (%+.2f)" % [COMP_NAMES[keys[0]], float(parts[keys[0]]),
				COMP_NAMES[keys[1]], float(parts[keys[1]])]
		var wt: Array = r.get("worst_track", ["", 0.0])
		var wl: Array = r.get("worst_lock", ["", 0.0])
		if absf(float(wt[1])) >= 2.0:
			line += "; deriva de controle: %s %+.2f° no erro sagital" % [wt[0], float(wt[1])]
		if absf(float(wl[1])) >= 2.0:
			line += "; deriva de restrição: %s %+.2f° nos eixos travados" % [wl[0], float(wl[1])]
		md.append(line + ".")
	md.append("")
	md.append("### Regras do R14 (pré-registradas; regra de pega do R13 mantida)")
	md.append("")
	md.append("| id | desloc. últimos 10 s (m) | queda 5→60 s (mm) | redução da queda vs R0 (12,25 mm, R10–R13) | escorreg. máx da mão (mm) | util mão 60 s | 2 mãos em contato | jitter | mecanismo das mãos | critério completo |")
	md.append("|---|---|---|---|---|---|---|---|---|---|")
	var r0 := _row("R0")
	var drop0 := -float(r0.dec.dface) if r0.has("dec") else 12.25   # sem R0 nesta rodada: queda medida no R10–R13
	for id in ids:
		var r := _row(id)
		if r.is_empty() or not r.has("dec"):
			continue
		var drop := -float(r.dec.dface)
		var red := 1.0 - drop / drop0 if drop0 > 0.0 else 0.0
		var hs := float(r.get("hand_slide", 999.0))
		var hu := float(r.get("hand_util", 1.0))
		var both := bool(r.get("hand_contact_both", false))
		var jit := bool(r.jitter_v) or bool(r.jitter_w) or bool(r.exploded)
		var gv := _grip_valid(r)
		var closed := float(r.disp) >= 0.03 and hs < 10.0 and both and not jit and gv
		if not _has_grip(r):
			closed = closed and hu < 0.8   # sem pega, a cláusula de util continua valendo
		var verdict := "**FECHADO**" if closed else ("parcial (queda −%.0f%%)" % (red * 100.0) if red >= 0.5 else ("morto" if red < 0.2 else "inconclusivo (queda −%.0f%%)" % (red * 100.0)))
		if id == "R0":
			verdict = "referência"
		if not gv:
			verdict = "**INVÁLIDO (pega/auditoria por contato violada)** — " + verdict
		md.append("| %s | %.7f | %.2f | %s | %.1f | %.2f | %s | %s | %s | %s |" % [id, float(r.disp), drop,
			"—" if id == "R0" else "%.0f%%" % (red * 100.0), hs, hu, "sim" if both else "NÃO", "sim" if jit else "não", verdict,
			("**PASSA**" if gv else "passaria, mas pega inválida") if r["pass"] else ("reprova (desliz. pés %.1f mm)" % float(r.slip_mm) if float(r.slip_mm) > 5.0 else "reprova")])
	md.append("")
	md.append("- Fechado (casos com pega — regra pré-registrada no R13, mantida): desloc. médio nos últimos 10 s ≥ 0,030 m, escorregamento da mão < 10 mm (5→60 s), duas mãos em contato aos 60 s, sem jitter/explosão e auditoria por contato sem violação. Sem pega: vale também util < 0,8. O critério completo é reportado à parte, sem afrouxar.")
	md.append("")
	var h2 := _row("H2")
	if not h2.is_empty():
		md.append("- Regressão H2: desloc. últimos 10 s %.7f m (R12/R13: 0,0343500 m)." % float(h2.disp))
	var fr := _row("FG300")
	if not fr.is_empty():
		md.append("- Regressão FG300: desliz. máx %.2f mm, desloc. %.7f m (R13: 13,87 mm; 0,03426 m)." % [float(fr.slip_mm), float(fr.disp)])
	for id in ["FG300", "FG300s", "FG300ss", "FG300s_i"]:
		var r := _row(id)
		if r.is_empty():
			continue
		var kk := float((r.ov as Dictionary).get("fgrip_k", 0.0))
		var g: Dictionary = r.get("fgrip", {})
		var broke := false
		for side in g.keys():
			broke = broke or bool(g[side].broken)
		var line := "- %s: " % id
		if r["pass"] and _grip_valid(r):
			line += "**PASSA no critério completo com pega de pé de 300 N e rigidez k=%.0f N/m** (e pega de mão de 150 N). Deslizamento máx. %.2f mm = deflexão da mola da pega (ver 5b''), não o pé parando de deslizar sozinho" % [kk, float(r.slip_mm)]
		elif r["pass"]:
			line += "passaria no critério, mas a auditoria/pega é **inválida** → não conta"
		else:
			line += "reprova (%s)" % _state_short(r)
		if broke:
			line += "; houve ruptura de pega de pé"
		if id == "FG300s_i":
			line += " — **diagnóstico declarado** (forma implícita da mola), não candidato"
		md.append(line + ".")
	var k0 := _row("K0")
	if not k0.is_empty():
		md.append("- K0: solver lido %.0f, desloc. %.4f m, desliz. %.1f mm (esperado: 16; 0,0132 m; 24,5 mm)." % [float(k0.solver_iter_read), float(k0.disp), float(k0.slip_mm)])

	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://results"))
	var f := FileAccess.open("res://results/r14_%dhz.md" % Engine.physics_ticks_per_second, FileAccess.WRITE)
	f.store_string("\n".join(md) + "\n")
	f.close()
	var csv: PackedStringArray = ["id;caso;disp_m;slip_max_mm;slip_l_mm;slip_r_mm;perr_mm;v_rms;w_max;w_body;exploded;pass;grip_valid;grip_broken_l;grip_broken_r;grip_break_t_l;grip_break_t_r;hand_probe_sign;hand_sign_used;wall_ms_step;fgrip_broken_l;fgrip_broken_r;foot_probe_sign"]
	for r in rows:
		var g: Dictionary = r.get("grip", {})
		var bl: Variant = g["l"].broken if g.has("l") else ""
		var br: Variant = g["r"].broken if g.has("r") else ""
		var tl: Variant = g["l"].break_t if g.has("l") else ""
		var tr: Variant = g["r"].break_t if g.has("r") else ""
		csv.append("%s;%s;%.7f;%.2f;%.2f;%.2f;%.1f;%.4f;%.3f;%s;%s;%s;%s;%s;%s;%s;%s;%d;%d;%.4f;%s;%s;%d" % [r.id, r.label, float(r.disp), float(r.slip_mm),
			float(r.slip_push_l_mm), float(r.slip_push_r_mm), float(r.perr_mm), float(r.v_rms), float(r.w_max), r.w_max_body,
			str(r.exploded), str(r["pass"]), str(_grip_valid(r)), str(bl), str(br), str(tl), str(tr),
			int(r.get("hand_probe_sign", 0)), int(r.get("hand_sign_used", 0)), float(r.get("wall_ms_step", 0.0)),
			str((r.get("fgrip", {}) as Dictionary).get("l", {}).get("broken", "")), str((r.get("fgrip", {}) as Dictionary).get("r", {}).get("broken", "")),
			int(r.get("foot_probe_sign", 0))])
	var fc := FileAccess.open("res://results/r14_%dhz.csv" % Engine.physics_ticks_per_second, FileAccess.WRITE)
	fc.store_string("\n".join(csv) + "\n")
	fc.close()
	var jf := FileAccess.open("res://results/r14_%dhz_series.json" % Engine.physics_ticks_per_second, FileAccess.WRITE)
	var dump := {}
	for id in ids:
		var r := _row(id)
		if not r.is_empty():
			dump[id] = r.diag
	jf.store_string(JSON.stringify(dump, "  "))
	jf.close()
	print("ok: results/r14_%dhz.md" % Engine.physics_ticks_per_second)
