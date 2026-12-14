extends Node
## Rodada R11 — hipóteses de mecanismo das mãos, uma de cada vez, em 60 s (240 Hz).
##   godot --headless --fixed-fps 240 --path . res://bench/r11.tscn -- --load_k=3118
## Critério completo intacto e reportado; os pés são problema separado (decisão do projeto).
## Métrica de decisão desta rodada: "mecanismo das mãos fechado" (regras no README_R11).
## Decomposição telescópica (exata) da posição X da face da carga:
##   face_x = pés + (pelve − pés) + (ombros − pelve) + (mãos − ombros) + (face − mãos)
## Casos: R0 (=P_Z4), A arm_world, B arm_ik_hold, C1/C2 descarga tangencial 0,5/1,0, D palma, E atrito 1,5 rough. K0.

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
	add_child(sb)
	var r: Dictionary = await sb.trial_finished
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


func _run() -> void:
	var kl := float(Sandbox.DEFAULTS.k_lin)
	var z4 := {"foot_contact": "spheres", "sole_r": 0.025, "hinge_lock": true, "rigid_ankle": true, "ff_frac": 1.0,
		"k_lin": kl * 2.0, "diag": true, "t_total": t60, "win": 10.0}
	print("R11 | Godot %s | %s | %d Hz | load_k=%.0f" % [Engine.get_version_info().string,
		str(ProjectSettings.get_setting("physics/3d/physics_engine")), Engine.physics_ticks_per_second, load_k])
	await _trial("R0", "referência (=P_Z4 do R10)", z4)
	await _trial("A", "(a) alvo do braço no mundo", _m(z4, {"arm_world": true}))
	await _trial("B", "(b) IK do braço mantendo a altura da mão", _m(z4, {"arm_ik_hold": true}))
	await _trial("C1", "(c) descarga tangencial, ganho 0,5", _m(z4, {"hand_tan_gain": 0.5}))
	await _trial("C2", "(c) descarga tangencial, ganho 1,0", _m(z4, {"hand_tan_gain": 1.0}))
	await _trial("D", "(d) palma plana (4 esferas)", _m(z4, {"palm": true}))
	await _trial("E", "(e) atrito da mão 1,5 rough (premissa)", _m(z4, {"hand_friction": 1.5, "hand_rough": true}))
	await _trial("K0", "baseline padrão, 6 s (controle)", {})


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
	md.append("# R11 — mecanismo das mãos, uma hipótese por vez, 60 s (%d Hz, load_k=%.0f N/m)" % [Engine.physics_ticks_per_second, load_k])
	md.append("")
	md.append("- Godot %s, motor `%s`. Critério completo intacto e reportado; pés = problema separado. Decisão desta rodada: mecanismo das mãos fechado (ver README_R11)." % [
		Engine.get_version_info().string, str(ProjectSettings.get_setting("physics/3d/physics_engine"))])
	md.append("- Premissa do sandbox: feedforward com rigidez conhecida da carga.")
	md.append("- Referência da deriva: amostra de t = 5 s após o início do empurrão (pico do transitório nas rodadas R8/R9) → t = 60 s.")
	md.append("")
	var ids := ["R0", "A", "B", "C1", "C2", "D", "E"]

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
	md.append("### Regras do R11")
	md.append("")
	md.append("| id | desloc. últimos 10 s (m) | queda 5→60 s (mm) | redução da queda vs R0 | escorreg. máx da mão (mm) | util mão 60 s | 2 mãos em contato | jitter | mecanismo das mãos | critério completo |")
	md.append("|---|---|---|---|---|---|---|---|---|---|")
	var r0 := _row("R0")
	var drop0 := -float(r0.dec.dface) if r0.has("dec") else 0.0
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
		var closed := float(r.disp) >= 0.03 and hs < 10.0 and hu < 0.8 and both and not jit
		var verdict := "**FECHADO**" if closed else ("parcial (queda −%.0f%%)" % (red * 100.0) if red >= 0.5 else ("morto" if red < 0.2 else "inconclusivo (queda −%.0f%%)" % (red * 100.0)))
		if id == "R0":
			verdict = "referência"
		md.append("| %s | %.7f | %.2f | %s | %.1f | %.2f | %s | %s | %s | %s |" % [id, float(r.disp), drop,
			"—" if id == "R0" else "%.0f%%" % (red * 100.0), hs, hu, "sim" if both else "NÃO", "sim" if jit else "não", verdict,
			"PASSA" if r["pass"] else "reprova (desliz. pés %.1f mm)" % float(r.slip_mm) if float(r.slip_mm) > 5.0 else "reprova"])
	md.append("")
	md.append("- Fechado = desloc. médio nos últimos 10 s ≥ 0,030 m, escorregamento da mão < 10 mm (5→60 s), util da mão < 0,8 aos 60 s, as duas mãos em contato, sem jitter/explosão. O critério completo (com os pés) é reportado à parte, sem afrouxar.")
	var k0 := _row("K0")
	if not k0.is_empty():
		md.append("- K0: solver lido %.0f, desloc. %.4f m, desliz. %.1f mm (esperado: 16; 0,0132 m; 24,5 mm)." % [float(k0.solver_iter_read), float(k0.disp), float(k0.slip_mm)])

	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://results"))
	var f := FileAccess.open("res://results/r11_%dhz.md" % Engine.physics_ticks_per_second, FileAccess.WRITE)
	f.store_string("\n".join(md) + "\n")
	f.close()
	var jf := FileAccess.open("res://results/r11_%dhz_series.json" % Engine.physics_ticks_per_second, FileAccess.WRITE)
	var dump := {}
	for id in ids:
		var r := _row(id)
		if not r.is_empty():
			dump[id] = r.diag
	jf.store_string(JSON.stringify(dump, "  "))
	jf.close()
	print("ok: results/r11_%dhz.md" % Engine.physics_ticks_per_second)
