extends SceneTree
## Harness completo. Uso:
##   godot --headless --path <projeto> -s res://harness/run_all.gd -- [--out=<dir>] [--rapido] [--so=<corpo>]
## --rapido: 5 Hz e N=160 — NÃO OFICIAL (só para checar que roda). Veredito oficial = sem flags.

const MX = preload("res://lib/mx.gd")
const SPEC = preload("res://lib/spec.gd")
const REF = preload("res://lib/ref.gd")
const RAS = preload("res://lib/raster.gd")
const SUITE = preload("res://lib/suite.gd")
const EXTRAS = preload("res://lib/extras.gd")
const MET = preload("res://lib/metrics.gd")

var C: Dictionary = {}
var out_dir := ""
var rapido := false
var only := ""
var t_wall0 := 0
var stats := {}          # "corpo|variante" -> {cyc:[[],[],[]], raster:[], info}
var main_vp := {}        # corpo -> vp principal (para glTF)


func _initialize() -> void:
	t_wall0 = Time.get_ticks_msec()
	_parse_args()
	C = _load_json("res://criterios.json")
	if C.is_empty():
		push_error("criterios.json ausente ou inválido")
		quit(2)
		return
	if rapido:
		C["amostragem"]["hz"] = 5.0
		C["render"]["N"] = 160
	DirAccess.make_dir_recursive_absolute(out_dir + "/img")
	_save_text(out_dir + "/criterios_usados.json", JSON.stringify(C, "  "))
	var meta := {"godot": Engine.get_version_info(), "inicio": Time.get_datetime_string_from_system(),
		"oficial": not rapido, "so": only}
	_log("== sandbox_deformacao  oficial=%s  saida=%s" % [str(not rapido), out_dir])

	# 1) pré-condição: o detector precisa pegar vinco pequeno
	_log("[1/6] autoteste do detector")
	var det_rows := EXTRAS.detector_selftest(C)
	_write_csv(out_dir + "/detector.csv", det_rows)
	var det := EXTRAS.detector_verdict(det_rows, C)
	_log("      detector válido=%s  menor vinco detectado=%.2f mm  média/p95 pegariam 2 mm=%s" % [
		str(det["valido"]), float(det["menor_detectado_mm"]), str(det["media_ou_p95_pegaria_exigido"])])

	# 2) linha do tempo contínua de 60 s
	_log("[2/6] linha do tempo 60 s")
	_run_timeline()

	# 3) bind
	_log("[3/6] análise de pose de bind")
	var bind := _bind_analysis()

	# 4) detalhe pequeno
	_log("[4/6] detalhe pequeno (tesselação, quantização, LOD, pixel)")
	var det_small := EXTRAS.detail_suite(C)
	_write_csv(out_dir + "/detalhe.csv", det_small["rows"])
	_write_csv(out_dir + "/detalhe_lod.csv", det_small["lods"])

	# 5) legibilidade de partes
	_log("[5/6] legibilidade (mão sobre barriga, braço atrás do tronco)")
	var leg := EXTRAS.legibility_suite(C)
	_write_csv(out_dir + "/legibilidade.csv", leg)

	# 6) round-trip glTF da variante principal do joelho
	_log("[6/6] round-trip glTF")
	var rt := {"executado": false, "erro": "variante principal do joelho não preparada"}
	if main_vp.has("joelho"):
		rt = EXTRAS.gltf_roundtrip(main_vp["joelho"], out_dir + "/roundtrip_joelho.glb", C)
	_save_text(out_dir + "/gltf_roundtrip.json", JSON.stringify(_clean(rt), "  "))

	var verdict := _verdicts(det, bind, rt, det_small, leg)
	meta["fim"] = Time.get_datetime_string_from_system()
	meta["segundos"] = (Time.get_ticks_msec() - t_wall0) / 1000.0
	verdict["meta"] = meta
	_save_text(out_dir + "/veredito.json", JSON.stringify(_clean(verdict), "  "))
	_write_report(verdict, det, bind, rt, det_small, leg)
	_log("== fim em %.1f s. Ver %s/RESULTADOS.md" % [float(meta["segundos"]), out_dir])
	quit(0)


# ------------------------------------------------------------------ args / io
func _parse_args() -> void:
	out_dir = ProjectSettings.globalize_path("res://results")
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.substr(6)
		elif a == "--rapido":
			rapido = true
		elif a.begins_with("--so="):
			only = a.substr(5)


func _load_json(path: String) -> Dictionary:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {}
	var v = JSON.parse_string(f.get_as_text())
	return v if v is Dictionary else {}


func _save_text(path: String, txt: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f:
		f.store_string(txt)


func _write_csv(path: String, rows: Array) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null or rows.is_empty():
		return
	var keys: Array = []
	for r in rows:
		for k in (r as Dictionary).keys():
			if not keys.has(k):
				keys.append(k)
	f.store_line(",".join(PackedStringArray(keys)))
	for r in rows:
		var vals := PackedStringArray()
		for k in keys:
			vals.append(_fmt((r as Dictionary).get(k, "")))
		f.store_line(",".join(vals))


## Substitui inf/nan por -1 (JSON não aceita inf).
func _clean(v):
	if v is float:
		return -1.0 if (is_inf(v) or is_nan(v)) else v
	if v is Dictionary:
		var o := {}
		for k in v.keys():
			o[k] = _clean(v[k])
		return o
	if v is Array:
		var a: Array = []
		for x in v:
			a.append(_clean(x))
		return a
	return v


func _fmt(v) -> String:
	if v is float:
		return "%.5f" % v
	if v is Array:
		return "|".join(PackedStringArray(v))
	return str(v)


func _log(s: String) -> void:
	print(s)


# ------------------------------------------------------------------ linha do tempo
func _run_timeline() -> void:
	var hz: float = C["amostragem"]["hz"]
	var nfr := int(round(60.0 * hz))
	var N: int = int(C["render"]["N"])
	var win: int = int(C["render"]["janela_px"])
	var cap: float = C["render"]["cap_silhueta_m"]
	var cps := {}
	for t in C["amostragem"]["checkpoints_s"]:
		cps[int(round(float(t) * hz))] = float(t)
	var peaks := [10.0, 30.0, 50.0]
	var P: Array = []
	for sd in SUITE.specimens():
		if only != "" and String(sd["name"]) != only:
			continue
		var vps: Array = []
		for vd in SUITE.variants(sd):
			var vp := SUITE.prepare(sd, vd)
			vps.append(vp)
			var key := "%s|%s" % [sd["name"], vd["name"]]
			stats[key] = {"cyc": [[], [], []], "raster": [], "sd": sd, "vd": vd,
				"verts": (vp["spec"]["pos"] as PackedVector3Array).size(), "tris": vp["spec"]["ntri"],
				"author": vp["author_info"],
				"worst": {"vol_regiao_min": INF, "vol_regiao_max": -INF, "diedro_excesso": 0.0, "err_win_mm": 0.0,
					"err_mean_mm": 0.0, "err_p95_mm": 0.0, "torcao": 0.0, "sulco": INF, "massa": INF, "far_mm": 0.0}}
			if String(vd["role"]) == "main":
				main_vp[String(sd["name"])] = vp
		var gt := SPEC.build(SUITE.topo_cfg(sd, "gt"))
		P.append({"sd": sd, "vps": vps, "gt": gt})
		_log("      preparado %s: %d variantes, GT %d vértices  (%.1f s)" % [sd["name"], vps.size(),
			(gt["pos"] as PackedVector3Array).size(), (Time.get_ticks_msec() - t_wall0) / 1000.0])
	var ff := FileAccess.open(out_dir + "/frames.csv", FileAccess.WRITE)
	ff.store_line("t,corpo,variante,papel,ciclo,u,amp_deg,vol_total,vol_regiao,diedro_excesso,diedro_abs,err_mean_mm,err_p95_mm,err_max_mm,err_win_mm,torcao_meio,torcao_fim,sulco_razao,massa_razao_min,far_mm,passa,falhas")
	var fr_csv := FileAccess.open(out_dir + "/raster.csv", FileAccess.WRITE)
	fr_csv.store_line("t,corpo,variante,papel,ciclo,amp_deg,vista,px_mm,iou,prof_media_mm,prof_p95_mm,prof_janela_mm,normal_media,normal_p95,normal_janela,passa")
	var Rr: Dictionary = C["render"]
	for f in nfr + 1:
		var t := float(f) / hz
		var cycle := mini(int(floor(t / 20.0)), 2)
		var loc := t - 20.0 * float(cycle)
		var u := loc / 10.0 if loc <= 10.0 else (20.0 - loc) / 10.0
		var is_cp := cps.has(f)
		var is_peak := false
		for pk in peaks:
			if absf(t - float(pk)) < 1e-6:
				is_peak = true
		for e in P:
			var sd: Dictionary = e["sd"]
			var pose := SUITE.pose_for(sd, cycle, u)
			var amp := float(sd["amp_deg"]) * u
			var gtr := {}
			if is_cp:
				var gspec: Dictionary = e["gt"]
				var gpos: PackedVector3Array = REF.evaluate(gspec, pose)["pos"]
				var gvn := MET.vertex_normals(gpos, gspec["idx"])
				for view in ["frente", "lado", "topo"]:
					var vb := RAS.view_basis(view)
					var frm := RAS.frame_for([gpos], vb, 0.15)
					var Rg := RAS.render(gpos, gspec["idx"], PackedInt32Array(), vb, frm, N, gvn)
					gtr[view] = {"R": Rg, "fr": frm, "vb": vb}
					if is_peak:
						RAS.shade_image(Rg).save_png("%s/img/%s_REF_%s_t%02d.png" % [out_dir, sd["name"], view, int(t)])
			for vp in e["vps"]:
				var vd: Dictionary = vp["vd"]
				if not is_cp and (f % int(vd["div"])) != 0:
					continue
				var m := SUITE.eval_frame(vp, pose, C)
				var key := "%s|%s" % [sd["name"], vd["name"]]
				var stt: Dictionary = stats[key]
				(stt["cyc"][cycle] as Array).append([amp, m["pass"], m["fails"]])
				var wv: Dictionary = stt["worst"]
				wv["vol_regiao_min"] = minf(wv["vol_regiao_min"], m["vol_regiao"])
				wv["vol_regiao_max"] = maxf(wv["vol_regiao_max"], m["vol_regiao"])
				wv["diedro_excesso"] = maxf(wv["diedro_excesso"], m["diedro_excesso"])
				wv["err_win_mm"] = maxf(wv["err_win_mm"], m["err_win_mm"])
				wv["err_mean_mm"] = maxf(wv["err_mean_mm"], m["err_mean_mm"])
				wv["err_p95_mm"] = maxf(wv["err_p95_mm"], m["err_p95_mm"])
				wv["torcao"] = maxf(wv["torcao"], maxf(m["torcao_meio"], m["torcao_fim"]))
				wv["sulco"] = minf(wv["sulco"], m["sulco_razao"])
				wv["massa"] = minf(wv["massa"], m["massa_razao_min"])
				wv["far_mm"] = maxf(wv["far_mm"], m["far_mm"])
				ff.store_line("%.3f,%s,%s,%s,%d,%.4f,%.2f,%.5f,%.5f,%.3f,%.3f,%.4f,%.4f,%.4f,%.4f,%.3f,%.3f,%.4f,%.4f,%.5f,%s,%s" % [
					t, sd["name"], vd["name"], vd["role"], cycle, u, amp, m["vol_total"], m["vol_regiao"],
					m["diedro_excesso"], m["diedro_abs"], m["err_mean_mm"], m["err_p95_mm"], m["err_max_mm"],
					m["err_win_mm"], m["torcao_meio"], m["torcao_fim"], m["sulco_razao"], m["massa_razao_min"],
					m["far_mm"], str(m["pass"]), "|".join(PackedStringArray(m["fails"]))])
				if is_cp and vd["raster"]:
					var vspec: Dictionary = vp["spec"]
					var vvn := MET.vertex_normals(m["pos"], vspec["idx"])
					for view in vd["views"]:
						var g: Dictionary = gtr[view]
						var Rv := RAS.render(m["pos"], vspec["idx"], PackedInt32Array(), g["vb"], g["fr"], N, vvn)
						var cmp := RAS.compare(Rv, g["R"], win, cap)
						var ok: bool = float(cmp["iou"]) >= float(Rr["iou_min"]) \
							and float(cmp["depth_win_max"]) * 1000.0 <= float(Rr["prof_janela_max_mm"]) \
							and float(cmp["nrm_win_max"]) <= float(Rr["normal_janela_max_deg"])
						(stt["raster"] as Array).append({"t": t, "ciclo": cycle, "amp": amp, "vista": view, "iou": cmp["iou"],
							"prof_win_mm": float(cmp["depth_win_max"]) * 1000.0, "nrm_win": cmp["nrm_win_max"],
							"nrm_mean": cmp["nrm_mean"], "nrm_p95": cmp["nrm_p95"], "passa": ok})
						fr_csv.store_line("%.3f,%s,%s,%s,%d,%.2f,%s,%.3f,%.5f,%.4f,%.4f,%.4f,%.3f,%.3f,%.3f,%s" % [
							t, sd["name"], vd["name"], vd["role"], cycle, amp, view, float(Rv["px_m"]) * 1000.0,
							cmp["iou"], float(cmp["depth_mean"]) * 1000.0, float(cmp["depth_p95"]) * 1000.0,
							float(cmp["depth_win_max"]) * 1000.0, cmp["nrm_mean"], cmp["nrm_p95"], cmp["nrm_win_max"], str(ok)])
						if is_peak and String(vd["role"]) != "sweep" and String(vd["role"]) != "bind" and view != "topo":
							var base := "%s/img/%s_%s_%s_t%02d" % [out_dir, sd["name"], vd["name"], view, int(t)]
							RAS.shade_image(Rv).save_png(base + ".png")
							RAS.heat_image(cmp["err_nrm"], N, 30.0).save_png(base + "_erroNormal.png")
		if f % int(hz) == 0:
			_log("      t=%4.1f s  (relógio %.0f s)" % [t, (Time.get_ticks_msec() - t_wall0) / 1000.0])
	ff.close()
	fr_csv.close()


# ------------------------------------------------------------------ tetos
## Maior amplitude A tal que todo quadro com amplitude <= A passa.
func _ceiling(entries: Array) -> Dictionary:
	if entries.is_empty():
		return {"teto": -1.0, "falha": "sem dados", "amp_falha": -1.0}
	var arr := entries.duplicate()
	arr.sort_custom(func(x, y): return float(x[0]) < float(y[0]))
	var teto := -1.0
	for e in arr:
		if not e[1]:
			return {"teto": teto, "falha": "|".join(PackedStringArray(e[2])), "amp_falha": float(e[0])}
		teto = float(e[0])
	return {"teto": teto, "falha": "", "amp_falha": -1.0}


func _raster_ceiling(rows: Array, cycle: int) -> Dictionary:
	var arr: Array = []
	for r in rows:
		if int(r["ciclo"]) == cycle:
			arr.append([float(r["amp"]), r["passa"], ["render_" + String(r["vista"])]])
	return _ceiling(arr)


func _variant_summary(key: String) -> Dictionary:
	var stt: Dictionary = stats[key]
	var sd: Dictionary = stt["sd"]
	var amp: float = sd["amp_deg"]
	var out := {"corpo": sd["name"], "variante": stt["vd"]["name"], "papel": stt["vd"]["role"],
		"verts": stt["verts"], "tris": stt["tris"], "amp_alvo": amp}
	var teto_g := INF
	var teto_r := INF
	var first_fail := ""
	for c in 3:
		var cg := _ceiling(stt["cyc"][c])
		out["teto_geom_c%d" % c] = cg["teto"]
		if float(cg["teto"]) < teto_g:
			teto_g = cg["teto"]
			if cg["falha"] != "":
				first_fail = "c%d:%s@%.1f°" % [c, cg["falha"], float(cg["amp_falha"])]
		if not (stt["raster"] as Array).is_empty():
			var cr := _raster_ceiling(stt["raster"], c)
			out["teto_render_c%d" % c] = cr["teto"]
			teto_r = minf(teto_r, cr["teto"])
	out["teto_geom"] = teto_g
	out["teto_render"] = teto_r if teto_r < INF else -1.0
	out["primeira_falha_geom"] = first_fail
	var wv: Dictionary = stt["worst"]
	for k in wv.keys():
		out["pior_" + String(k)] = wv[k]
	var worst_iou := 1.0
	var worst_nrm := 0.0
	var worst_dep := 0.0
	for r in stt["raster"]:
		worst_iou = minf(worst_iou, r["iou"])
		worst_nrm = maxf(worst_nrm, r["nrm_win"])
		worst_dep = maxf(worst_dep, r["prof_win_mm"])
	out["pior_iou"] = worst_iou
	out["pior_normal_janela"] = worst_nrm
	out["pior_prof_janela_mm"] = worst_dep
	var geom_ok := teto_g >= amp - 1e-6
	var rend_ok := (stt["raster"] as Array).is_empty() or float(out["teto_render"]) >= amp - 1e-6
	out["passa"] = geom_ok and rend_ok
	var sing := 0
	var dmax := 0.0
	for ai in stt["author"]:
		sing += int(ai["singular"])
		dmax = maxf(dmax, float(ai["max_len_mm"]))
	out["autoria_vertices_singulares"] = sing
	out["autoria_delta_max_mm"] = dmax
	return out


# ------------------------------------------------------------------ bind
func _bind_analysis() -> Dictionary:
	var B: Dictionary = C["bind"]
	var sd: Dictionary = {}
	for s in SUITE.specimens():
		if String(s["name"]) == "ombro_quadril":
			sd = s
	var vd: Dictionary = {}
	for v in SUITE.variants(sd):
		if String(v["name"]) == "deform_helper":
			vd = v
	var vp := SUITE.prepare(sd, vd)
	# curva estática 0..175° (análise determinística, não é ensaio dinâmico)
	var curve: Array = []
	for deg in range(0, 176):
		var m := SUITE.eval_frame(vp, {"theta": deg_to_rad(float(deg)), "alpha": 0.0, "tau": 0.0}, C)
		curve.append({"rot_deg": deg, "err_win_mm": m["err_win_mm"], "diedro_excesso": m["diedro_excesso"], "vol_regiao": m["vol_regiao"]})
	_write_csv(out_dir + "/bind_curva_ombro.csv", curve)
	var rows: Array = []
	var best := -1.0
	var best_w := INF
	var best_m := INF
	for beta in B["binds_deg"]:
		var worst := 0.0
		var acc := 0.0
		var cnt := 0
		var detail := PackedStringArray()
		for g in B["elevacoes_braco_deg"]:
			var r := absf(float(g) - float(beta))
			var e: float = curve[clampi(int(round(r)), 0, 175)]["err_win_mm"]
			worst = maxf(worst, e)
			acc += e
			cnt += 1
			detail.append("%d°→%.2fmm" % [int(r), e])
		var mean := acc / float(maxi(cnt, 1))
		rows.append({"bind_deg": beta, "pior_err_win_mm": worst, "media_err_win_mm": mean, "detalhe": " ".join(detail)})
		if worst < best_w - 1e-9 or (absf(worst - best_w) <= 1e-9 and mean < best_m):
			best = beta
			best_w = worst
			best_m = mean
	_write_csv(out_dir + "/bind.csv", rows)
	return {"rows": rows, "escolhido_deg": best, "nota": "modelo de tubo é simétrico: a análise mede só a distância de rotação ao bind, não a anatomia axila/topo do ombro"}


# ------------------------------------------------------------------ vereditos
func _verdicts(det: Dictionary, bind: Dictionary, rt: Dictionary, small: Dictionary, leg: Array) -> Dictionary:
	var summ: Array = []
	for key in stats.keys():
		summ.append(_variant_summary(key))
	_write_csv(out_dir + "/tetos.csv", summ)
	var per: Dictionary = {}
	for s in summ:
		if String(s["papel"]) == "main":
			per[s["corpo"]] = {"variante": s["variante"], "passa": s["passa"], "teto_geom": s["teto_geom"],
				"teto_render": s["teto_render"], "amp_alvo": s["amp_alvo"], "primeira_falha": s["primeira_falha_geom"]}
	var iso := {}
	for s in summ:
		if String(s["papel"]) == "iso":
			iso["%s|%s" % [s["corpo"], s["variante"]]] = {"far_max_mm": s["pior_far_mm"]}
	return {"oficial": not rapido, "detector": det, "render_valido": det["valido"], "principal": per,
		"isolamento": iso, "bind_escolhido_deg": bind["escolhido_deg"], "gltf": rt, "resumo": summ}


func _write_report(V: Dictionary, det: Dictionary, bind: Dictionary, rt: Dictionary, small: Dictionary, leg: Array) -> void:
	var L := PackedStringArray()
	L.append("# RESULTADOS — sandbox_deformacao")
	L.append("")
	L.append("Oficial: **%s**  ·  Godot %s  ·  duração %.0f s" % [str(V["oficial"]), str(Engine.get_version_info()["string"]), float(V["meta"]["segundos"])])
	L.append("Critérios: `criterios_usados.json` (declarados antes da execução). Veredito pela letra.")
	L.append("")
	L.append("## Pré-condição — detector")
	L.append("Válido: **%s** · menor vinco detectado: %.2f mm · média/p95 pegariam o de 2 mm: %s" % [str(det["valido"]), float(det["menor_detectado_mm"]), str(det["media_ou_p95_pegaria_exigido"])])
	if not det["valido"]:
		L.append("> Detector INVÁLIDO: vereditos de render abaixo NÃO valem.")
	L.append("")
	L.append("## Veredito por corpo de prova (variante principal)")
	L.append("| corpo | variante | alvo (°) | teto geom (°) | teto render (°) | veredito | 1ª falha |")
	L.append("|---|---|---|---|---|---|---|")
	for k in (V["principal"] as Dictionary).keys():
		var p: Dictionary = V["principal"][k]
		L.append("| %s | %s | %.0f | %.1f | %.1f | **%s** | %s |" % [k, p["variante"], float(p["amp_alvo"]), float(p["teto_geom"]), float(p["teto_render"]), "PASSA" if p["passa"] else "FALHA", p["primeira_falha"]])
	L.append("")
	L.append("## Todas as variantes (exceto varredura)")
	L.append("| corpo | variante | verts | teto geom | teto render | vol reg [min,max] | diedro exc | janela vért mm | média mm | p95 mm | IoU min | normal jan ° | prof jan mm | torção ° | sulco | massa | 1ª falha |")
	L.append("|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|")
	var summ: Array = V["resumo"]
	summ.sort_custom(func(x, y): return String(x["corpo"]) + String(x["variante"]) < String(y["corpo"]) + String(y["variante"]))
	for s in summ:
		if String(s["papel"]) == "sweep":
			continue
		L.append("| %s | %s | %d | %.1f | %.1f | [%.3f, %.3f] | %.1f | %.2f | %.2f | %.2f | %.3f | %.1f | %.2f | %.1f | %s | %s | %s |" % [
			s["corpo"], s["variante"], int(s["verts"]), float(s["teto_geom"]), float(s["teto_render"]),
			float(s["pior_vol_regiao_min"]), float(s["pior_vol_regiao_max"]), float(s["pior_diedro_excesso"]),
			float(s["pior_err_win_mm"]), float(s["pior_err_mean_mm"]), float(s["pior_err_p95_mm"]),
			float(s["pior_iou"]), float(s["pior_normal_janela"]), float(s["pior_prof_janela_mm"]), float(s["pior_torcao"]),
			"%.3f" % float(s["pior_sulco"]) if float(s["pior_sulco"]) < INF else "-",
			"%.3f" % float(s["pior_massa"]) if float(s["pior_massa"]) < INF else "-",
			s["primeira_falha_geom"]])
	L.append("")
	L.append("## Densidade mínima (varredura de loops na zona de dobra)")
	L.append("| corpo | variante | verts | teto geom (°) | teto render (°) | IoU min | normal jan ° |")
	L.append("|---|---|---|---|---|---|---|")
	for s in summ:
		if String(s["papel"]) != "sweep":
			continue
		L.append("| %s | %s | %d | %.1f | %.1f | %.3f | %.1f |" % [s["corpo"], s["variante"], int(s["verts"]), float(s["teto_geom"]), float(s["teto_render"]), float(s["pior_iou"]), float(s["pior_normal_janela"])])
	L.append("")
	L.append("## Bind")
	L.append("Escolhido pela regra: **%.0f°**. (%s)" % [float(bind["escolhido_deg"]), bind["nota"]])
	for r in bind["rows"]:
		L.append("- bind %.0f°: pior %.2f mm · média %.2f mm · %s" % [float(r["bind_deg"]), float(r["pior_err_win_mm"]), float(r["media_err_win_mm"]), r["detalhe"]])
	L.append("")
	L.append("## Isolamento de corretivos (região distante)")
	for k in (V["isolamento"] as Dictionary).keys():
		L.append("- %s: deslocamento máx. da região distante = %.4f mm (limite %.3f)" % [k, float(V["isolamento"][k]["far_max_mm"]), float(C["geom"]["isolamento_max_mm"])])
	L.append("")
	L.append("## Round-trip glTF")
	L.append("```")
	L.append(JSON.stringify(_clean(rt), "  "))
	L.append("```")
	L.append("")
	L.append("## Detalhe pequeno (lê? por σ × aresta × pixel)")
	L.append("| σ mm | aresta mm | pixel mm | ret. tess | ret. q16 | ret. q8 | px contraste | lê |")
	L.append("|---|---|---|---|---|---|---|---|")
	for r in small["rows"]:
		L.append("| %s | %s | %s | %.2f | %.2f | %.2f | %d | %s |" % [str(r["sigma_mm"]), str(r["aresta_mm"]), str(r["pixel_mm"]), float(r["ret_tess"]), float(r["ret_q16"]), float(r["ret_q8"]), int(r["px_contraste"]), "sim" if r["le"] else "NÃO"])
	L.append("")
	L.append("LOD automático (ImporterMesh.generate_lods): ver `detalhe_lod.csv`.")
	L.append("")
	L.append("## Legibilidade de partes")
	L.append("| gap mão mm | braço x mm | mão visível | mão borda legível | mão lê | braço visível | braço lê |")
	L.append("|---|---|---|---|---|---|---|")
	for r in leg:
		L.append("| %.0f | %.0f | %.2f | %.2f | %s | %.2f | %s |" % [float(r["gap_mm"]), float(r["braco_x_mm"]), float(r["mao_visivel"]), float(r["mao_borda_legivel"]), "sim" if r["mao_le"] else "NÃO", float(r["braco_visivel"]), "sim" if r["braco_le"] else "NÃO"])
	_save_text(out_dir + "/RESULTADOS.md", "\n".join(L))
