extends SceneTree
## Autoteste do comparador (Godot 4.7.2, headless). Espelho de python_mirror/selftest.py + verdict.py (v3).
## Uso:
##   godot --headless --path <projeto> --script res://tools/refcompare/refcompare_selftest.gd -- --conjunto=todos
## Conjuntos: dev | teste | teste2 | teste3 | todos. Saídas em res://results/godot/ .
## Critérios e casos congelados em CRITERIOS.md (na raiz do patch). Paridade com o espelho Python verificada
## contra res://results/python_mirror_v3/resumo_<conjunto>.json, se existir.

const Fig = preload("res://tools/refcompare/refcompare_figure.gd")
const Core = preload("res://tools/refcompare/refcompare_core.gd")

const CAM_D1 := [6.3, -3.8, 1.025, 1.2]
const CAM_T0a := [-9.1, 5.6, 0.97, -1.7]
const CAM_T0b := [0.37, -0.61, 1.0, 0.0]
const CAM_T0c := [18.0, -14.0, 0.92, 2.5]
const CAM_T8 := [3.3, 11.0, 1.06, -0.8]
const CAM_T13 := [-2.0, 14.0, 1.05, 0.6]
const CAM_T14 := [4.0, -16.0, 1.04, 1.0]
const FOLD_FRAC := 0.25
const EXPECT := {"vinco": "vinco", "massa": "massa_menor", "massa+": "massa_maior", "desloca": "massa_deslocada",
	"farpa": "farpa", "dobra": "dobra"}
const EXPECT_DIR := {"T16_menor_peitoD": "menor", "T17_multiplo": "menor", "T11_maior_barriga": "maior",
	"T12_multiplo": "mais baixo", "D3_menor_peitoE": "menor", "D4_desloca_nadegaD": "mais baixo",
	"T3_menor_coxaD": "menor", "T4_desloca_peitoD_fora": "mais separado", "T7_multiplo": "menor"}
# tolerâncias de paridade Godot × Python (declaradas antes de qualquer execução no Godot)
const PAR_EW := 0.002
const PAR_IMPACT_REL := 0.02
const PAR_ALIGN_PX := 0.05

var REF := {}
var _base_lab: PackedInt32Array
var out_root := ""


func _init() -> void:
	var which := "todos"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--conjunto="):
			which = a.substr(11)
	out_root = ProjectSettings.globalize_path("res://results/godot")
	DirAccess.make_dir_recursive_absolute(out_root)
	print("refcompare: Godot %s, conjunto=%s, saída=%s" % [Engine.get_version_info()["string"], which, out_root])
	var t0 := Time.get_ticks_msec()
	for v in ["frente", "costas"]:
		REF[v] = Fig.render(v, [], [0.0, 0.0, 1.0, 0.0])
	_base_lab = REF["frente"]["lab"]
	var sets := cases()
	var names: Array = ["dev", "teste", "teste2", "teste3"] if which == "todos" else [which]
	var order_case := {"teste": ["T7_multiplo", ["massa", "vinco", "farpa"]],
		"teste2": ["T12_multiplo", ["desloca", "vinco", "farpa"]], "teste3": ["T17_multiplo", ["oraculo"]],
		"dev": ["", []]}
	var all_ok := true
	for nm in names:
		if not sets.has(nm):
			push_error("conjunto desconhecido: " + nm)
			quit(2)
			return
		var results: Array = []
		for c in sets[nm]:
			var r := run_case(c[0], c[1], c[2])
			results.append(r)
			print(JSON.stringify(_brief(r)))
		_write_json(out_root.path_join("resumo_%s.json" % nm), results)
		var v := verdict(results, nm, order_case[nm][0], order_case[nm][1])
		var par := parity(results, nm)
		var f := FileAccess.open(out_root.path_join("VEREDITO_%s.md" % nm), FileAccess.WRITE)
		f.store_string(v["md"] + "\n\n" + par["md"] + "\n")
		f.close()
		print(v["md"])
		print(par["md"])
		all_ok = all_ok and par["ok"]
	print("refcompare: concluído em %.1f s" % ((Time.get_ticks_msec() - t0) / 1000.0))
	quit(0 if all_ok else 1)


# ------------------------------------------------------------------ casos (iguais a selftest.py)
func anchor(label: int, y: int, side: String) -> Array:
	var xs: Array = []
	for x in range(Fig.W):
		if _base_lab[y * Fig.W + x] == label:
			xs.append(x)
	if side == "esq":
		return [float(xs.min()), float(y) + 0.5]
	return [float(xs.max() + 1), float(y) + 0.5]


func farpa(label: int, y: int, side: String, length: float, base: float) -> Dictionary:
	var p := anchor(label, y, side)
	return {"kind": "farpa", "label": label, "x": p[0], "y": p[1], "ang": 180.0 if side == "esq" else 0.0,
		"length": length, "base": base, "z": 40.0}


func dobra(label: int, y: int, side: String, depth: float, width: float) -> Dictionary:
	var p := anchor(label, y, side)
	return {"kind": "dobra", "label": label, "x": p[0], "y": p[1], "ang": 0.0 if side == "esq" else 180.0,
		"depth": depth, "width": width}


func vinco(label: int, x0: float, y0: float, x1: float, y1: float) -> Dictionary:
	return {"kind": "vinco", "label": label, "x0": x0, "y0": y0, "x1": x1, "y1": y1, "sigma": 1.2, "depth": 0.35}


func massa(label: int, sx: float, sy: float, sz: float, kind := "massa") -> Dictionary:
	return {"kind": kind, "label": label, "sx": sx, "sy": sy, "sz": sz}


func desloca(label: int, dx: float, dy: float) -> Dictionary:
	return {"kind": "desloca", "label": label, "dx": dx, "dy": dy}


func cases() -> Dictionary:
	return {
		"dev": [
			["D1_limpo", CAM_D1, []],
			["D2_vinco40_barriga", CAM_D1, [vinco(5, 102, 215, 138, 234)]],
			["D3_menor_peitoE", CAM_D1, [massa(3, 0.85, 0.85, 0.85)]],
			["D4_desloca_nadegaD", CAM_D1, [desloca(7, 0.0, 10.0)]],
			["D5_farpa8_coxaE", CAM_D1, [farpa(8, 330, "dir", 8.0, 2.5)]],
			["D6_dobra6_bracoD", CAM_D1, [dobra(11, 185, "esq", 6.0, 2.5)]],
			["D7_vinco15_barriga", CAM_D1, [vinco(5, 125, 210, 139, 215.5)]],
		],
		"teste": [
			["T0a_limpo", CAM_T0a, []],
			["T0b_limpo_jitter", CAM_T0b, []],
			["T0c_limpo_camera_grande", CAM_T0c, []],
			["T1_vinco15_peitoD", CAM_T0a, [vinco(4, 93, 158, 107, 163.5)]],
			["T2_vinco120_coxaD", CAM_T0a, [vinco(9, 90, 282, 108, 401)]],
			["T3_menor_coxaD", CAM_T0a, [massa(9, 0.9, 1.0, 0.9)]],
			["T4_desloca_peitoD_fora", CAM_T0a, [desloca(4, -6.0, 0.0)]],
			["T5_farpa6_bracoE", CAM_T0a, [farpa(10, 190, "dir", 6.0, 2.0)]],
			["T6_dobra5_coxaE", CAM_T0a, [dobra(8, 360, "dir", 5.0, 2.5)]],
			["T7_multiplo", CAM_T0c, [massa(6, 0.88, 0.88, 0.88), vinco(5, 95, 226, 152, 245),
				farpa(1, 75, "esq", 5.0, 2.0)]],
		],
		"teste2": [
			["T8_limpo", CAM_T8, []],
			["T9_farpa4_cabeca_sobre_cabelo", CAM_T8, [farpa(1, 70, "dir", 4.0, 2.0)]],
			["T10_farpa6_antebracoD", CAM_T8, [farpa(11, 250, "esq", 6.0, 2.0)]],
			["T11_maior_barriga", CAM_T8, [massa(5, 1.08, 1.08, 1.08, "massa+")]],
			["T12_multiplo", CAM_T0c, [desloca(8, 0.0, 6.0), vinco(11, 58, 160, 64, 184.3),
				farpa(3, 175, "esq", 5.0, 2.0)]],
		],
		"teste3": [
			["T13_limpo_corte_pes", CAM_T13, []],
			["T14_limpo_corte_cabeca", CAM_T14, []],
			["T15_vinco30_barriga_corte", CAM_T13, [vinco(5, 100, 230, 129.5, 235.4)]],
			["T16_menor_peitoD", CAM_T8, [massa(4, 0.88, 0.88, 0.88)]],
			["T17_multiplo", CAM_T13, [farpa(9, 330, "esq", 6.0, 2.0), massa(10, 0.9, 1.0, 0.9),
				vinco(8, 134, 330, 140, 349.1)]],
		],
	}


# ------------------------------------------------------------------ execução de um caso
func oracle(view: String, defect: Dictionary) -> Array:
	var R: Dictionary = REF[view]
	var C := Fig.render(view, [defect], [0.0, 0.0, 1.0, 0.0])
	var em := Core.error_map(R["y"], R["a"], C["y"], C["a"], Fig.W, Fig.H)
	var ew: PackedFloat64Array = em[1]
	var raw := PackedByteArray(); raw.resize(Fig.W * Fig.H)
	var imp := 0.0
	var mx := 0.0
	for idx in range(Fig.W * Fig.H):
		var d := absf(R["y"][idx] - C["y"][idx]) > 0.01 or absf(R["a"][idx] - C["a"][idx]) > 0.01
		raw[idx] = 1 if d else 0
		if ew[idx] > Core.TAU_VIS:
			imp += ew[idx]
		mx = maxf(mx, ew[idx])
	return [Core.dilate(raw, Fig.W, Fig.H, 4), imp, mx]


func run_case(name: String, cam: Array, defects: Array) -> Dictionary:
	var t0 := Time.get_ticks_msec()
	var vr := {}
	for view in ["frente", "costas"]:
		var R: Dictionary = REF[view]
		var C := Fig.render(view, defects, cam)
		vr[view] = Core.analyze_view(R["y"], R["a"], R["lab"], C["y"], C["a"], C["lab"], Fig.W, Fig.H)
	var disc := merge(vr)
	var truth: Array = []
	for k in range(defects.size()):
		var d: Dictionary = defects[k]
		var pv := {}
		var oi := 0.0
		for view in ["frente", "costas"]:
			pv[view] = oracle(view, d)
			oi = maxf(oi, pv[view][1])
		truth.append({"k": k, "kind": d["kind"], "label": d["label"], "expect": EXPECT[d["kind"]], "per_view": pv,
			"oracle_impact": oi})
	for d in disc:
		var hits := {}
		for it in d["_items"]:
			for b in it["blobs"]:
				for t in truth:
					var tm: PackedByteArray = t["per_view"][it["view"]][0]
					for idx in b["pix"]:
						if tm[idx] != 0:
							hits[t["k"]] = true
							break
		var ks := hits.keys()
		ks.sort()
		d["acerta"] = ks
	var found: Array = []
	for t in truth:
		var best = null
		for d in disc:
			if t["k"] in d["acerta"] and d["region_id"] == t["label"]:
				if Core._isnull(best) or d["impacto"] > best["impacto"]:
					best = d
		var ok: bool = not Core._isnull(best)
		found.append({"defeito": t["kind"], "regiao": Fig.LABELS[t["label"]], "esperado": t["expect"],
			"detectado": ok, "tipo": best["tipo"] if ok else null, "tipo_ok": ok and best["tipo"] == t["expect"],
			"impacto": best["impacto"] if ok else 0.0, "rank": best["rank"] if ok else null,
			"direcao": best["direcao"] if ok else [], "oracle_impact": snappedf(t["oracle_impact"], 0.01)})
	var fps: Array = []
	for d in disc:
		if (d["acerta"] as Array).is_empty():
			fps.append("%s/%s imp=%s" % [d["regiao"], d["tipo"], d["impacto"]])
	var cam_err := {}
	for view in vr.keys():
		var R: Dictionary = vr[view]
		var est: Array = R["camera_est"]
		var m: Array = R["align"]["mref"]
		var pe := _cam_map(est, m)
		var pt := _cam_map(cam, m)
		cam_err[view] = {"trans_px": snappedf(pe.distance_to(pt), 0.001),
			"escala_pct": snappedf(absf(est[2] / cam[2] - 1.0) * 100.0, 0.001),
			"rot_graus": snappedf(absf(est[3] - cam[3]), 0.001),
			"residuo_px": snappedf(R["align"]["residual_px"], 0.0001), "avaliacoes": R["align"]["evals"],
			"estimado": {"tx": snappedf(est[0], 0.001), "ty": snappedf(est[1], 0.001), "s": snappedf(est[2], 0.00001),
				"theta": snappedf(est[3], 0.001)}}
	write_outputs(name, vr, disc)
	var ewmax := {}
	var zero := true
	var fora := {}
	for view in vr.keys():
		ewmax[view] = snappedf(vr[view]["ew_max"], 0.0001)
		fora[view] = vr[view]["fora_do_quadro"]
		if vr[view]["ew_max"] > Core.TAU_VIS:
			zero = false
		for s in vr[view]["samples"]:
			if not Core._isnull(s["d"]) and absf(s["d"]) > Core.TAU_SIL:
				zero = false
	var res := {"caso": name, "camera": cam, "discrepancias": disc.size(), "falsos_positivos": fps.size(),
		"fp_detalhe": fps, "defeitos": found, "alinhamento": cam_err, "ew_max": ewmax, "zero_visivel": zero,
		"fora_do_quadro": fora, "segundos": snappedf((Time.get_ticks_msec() - t0) / 1000.0, 0.1),
		"lista": _public(disc)}
	if EXPECT_DIR.has(name):
		var exp: String = EXPECT_DIR[name]
		var tgt: Array = []
		for f in found:
			if f["esperado"] in ["massa_menor", "massa_maior", "massa_deslocada"]:
				tgt.append(f)
		res["direcao_esperada"] = exp
		res["direcao_ok"] = (not tgt.is_empty()) and (exp in tgt[0]["direcao"])
	return res


func _cam_map(c: Array, m: Array) -> Vector2:
	var a := deg_to_rad(float(c[3]))
	var ca := cos(a)
	var sa := sin(a)
	return Vector2(c[2] * (ca * (m[0] - 120.0) - sa * (m[1] - 240.0)) + 120.0 + c[0],
		c[2] * (sa * (m[0] - 120.0) + ca * (m[1] - 240.0)) + 240.0 + c[1])


## Une blobs por (região, tipo) em cada vista; une as vistas (impacto = máximo entre vistas);
## v2: entrada da mesma região vinda de outra vista com impacto < 25 % da maior é dobrada nela.
func merge(vr: Dictionary) -> Array:
	var per_key := {}
	var key_order: Array = []
	for view in vr.keys():
		var groups := {}
		var gorder: Array = []
		for b in vr[view]["blobs"]:
			var key := "%d|%s" % [b["region"], b["type"]]
			if not groups.has(key):
				groups[key] = []
				gorder.append(key)
			groups[key].append(b)
		for key in gorder:
			var bl: Array = groups[key]
			var imp := 0.0
			var pk := 0.0
			var ar := 0
			var tc := 0.0
			var dc := -INF
			var bestb: Dictionary = bl[0]
			for b in bl:
				imp += b["mass"]
				pk = maxf(pk, b["peak"])
				ar += b["area"]
				tc = maxf(tc, b["type_conf"])
				dc = maxf(dc, b["det_conf"])
				if b["mass"] > bestb["mass"]:
					bestb = b
			if not per_key.has(key):
				per_key[key] = []
				key_order.append(key)
			per_key[key].append({"view": view, "impact": imp, "peak": pk, "area": ar, "blobs": bl,
				"type_conf": tc, "det_conf": dc, "why": bestb["why"]})
	var entries: Array = []
	for key in key_order:
		var items: Array = per_key[key]
		var best: Dictionary = items[0]
		for it in items:
			if it["impact"] > best["impact"]:
				best = it
		var parts: PackedStringArray = key.split("|")
		entries.append({"reg": int(parts[0]), "typ": parts[1], "items": items, "best": best, "folded": [], "dead": false})
	var regs := {}
	for e in entries:
		regs[e["reg"]] = true
	for reg in regs.keys():
		var group: Array = []
		for e in entries:
			if e["reg"] == reg:
				group.append(e)
		group = Core._stable_sort(group, func(a, b): return a["best"]["impact"] > b["best"]["impact"])
		var main: Dictionary = group[0]
		for n in range(1, group.size()):
			var e: Dictionary = group[n]
			if e["best"]["view"] != main["best"]["view"] and e["best"]["impact"] < FOLD_FRAC * main["best"]["impact"]:
				main["folded"].append(e)
				e["dead"] = true
	var out: Array = []
	for e in entries:
		if e["dead"]:
			continue
		var items: Array = (e["items"] as Array).duplicate()
		var also: Array = []
		for f in e["folded"]:
			items += f["items"]
			also.append("%s na vista %s (impacto %.1f)" % [f["typ"], f["best"]["view"], f["best"]["impact"]])
		var best: Dictionary = e["best"]
		var R: Dictionary = vr[best["view"]]
		var reg_name: String = Fig.LABELS[e["reg"]]
		var rinfo := {}
		for r in R["regions"]:
			if r["regiao"] == reg_name:
				rinfo = r
		var segs: Array = []
		for s in R["segments"]:
			if s["regiao"] == reg_name and segs.size() < 3:
				segs.append(s)
		var views := {}
		for it in items:
			views[it["view"]] = true
		var vl := views.keys()
		vl.sort()
		out.append({"regiao": reg_name, "region_id": e["reg"], "tipo": e["typ"],
			"impacto": snappedf(best["impact"], 0.01), "erro_local_max": snappedf(best["peak"], 0.0001),
			"area_px": best["area"], "direcao": rinfo.get("direcao", []), "vista": best["view"], "vistas": vl,
			"tambem_visivel": also,
			"confianca": snappedf(0.5 * best["det_conf"] + 0.5 * best["type_conf"], 0.01),
			"conf_deteccao": snappedf(best["det_conf"], 0.01), "conf_tipo": snappedf(best["type_conf"], 0.01),
			"motivo": best["why"], "silhueta": segs, "_items": items})
	out = Core._stable_sort(out, func(a, b): return a["impacto"] > b["impacto"])
	for k in range(out.size()):
		out[k]["rank"] = k + 1
		out[k]["sugestao"] = suggest(out[k])
	return out


func suggest(d: Dictionary) -> String:
	var r: String = d["regiao"]
	var dirs: String = ""
	if not (d["direcao"] as Array).is_empty():
		dirs = " (" + ", ".join(PackedStringArray(d["direcao"])) + ")"
	match d["tipo"]:
		"farpa": return "remover saliência em %s: vértice/osso de skin puxando para fora" % r
		"dobra": return "desfazer entalhe em %s: pesos de skin ou corretivo colapsando a borda" % r
		"vinco": return "suavizar vinco em %s: normais/sombreamento ou corretivo marcando linha" % r
		"massa_menor": return "aumentar volume de %s%s" % [r, dirs]
		"massa_maior": return "reduzir volume de %s%s" % [r, dirs]
		"massa_deslocada": return "reposicionar %s%s" % [r, dirs]
	return "revisar tom/sombreamento em %s" % r


func _public(disc: Array) -> Array:
	var out: Array = []
	for d in disc:
		var c := {}
		for k in d.keys():
			if not String(k).begins_with("_"):
				c[k] = d[k]
		out.append(c)
	return out


func _brief(r: Dictionary) -> Dictionary:
	var b := r.duplicate()
	b.erase("lista")
	return b


# ------------------------------------------------------------------ saídas
func _write_json(path: String, data) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(JSON.stringify(data, " "))
	f.close()


func _heat(t: float) -> Color:
	# rampa tipo "inferno" (5 paradas)
	var stops := [Color(0, 0, 0.02), Color(0.34, 0.06, 0.43), Color(0.73, 0.21, 0.33), Color(0.98, 0.56, 0.04), Color(0.99, 1.0, 0.64)]
	t = clampf(t, 0.0, 1.0) * 4.0
	var i := mini(int(t), 3)
	return (stops[i] as Color).lerp(stops[i + 1], t - i)


func write_outputs(name: String, vr: Dictionary, disc: Array) -> void:
	var od := out_root.path_join(name)
	DirAccess.make_dir_recursive_absolute(od)
	var rep := {"caso": name, "limiares": {"tau_vis": Core.TAU_VIS, "tau_sil_px": Core.TAU_SIL, "janela": "5x5"},
		"zero_visivel_definicao": "max e_w <= tau_vis e |desvio silhueta| <= tau_sil",
		"discrepancias": _public(disc), "vistas": {}}
	var txt := "Caso %s\n" % name
	if disc.is_empty():
		txt += "Nenhuma diferença visível (pelos limiares declarados).\n"
	for d in disc:
		txt += "%d. [%s] %s — impacto %s, erro local máx %s, área %d px, vista %s, conf %s\n" % [d["rank"], d["tipo"],
			d["regiao"], d["impacto"], d["erro_local_max"], d["area_px"], d["vista"], d["confianca"]]
		var dirs := "—" if (d["direcao"] as Array).is_empty() else ", ".join(PackedStringArray(d["direcao"]))
		txt += "   direção: %s; motivo: %s\n   corrigir: %s\n" % [dirs, d["motivo"], d["sugestao"]]
	for view in vr.keys():
		var R: Dictionary = vr[view]
		rep["vistas"][view] = {"fora_do_quadro": R["fora_do_quadro"],
			"alinhamento": {"camera_estimada": R["camera_est"], "residuo_px": R["align"]["residual_px"]},
			"erro_local_max": R["ew_max"], "mm_por_px": R["mm_per_px"], "regioes": R["regions"],
			"silhueta_trechos": R["segments"]}
		var csv := "y,altura_mm,desvio_esq_px,desvio_dir_px\n"
		for r in R["profile"]:
			csv += "%d,%s,%s,%s\n" % [r["y"], r["altura_mm"], "" if Core._isnull(r["esq_px"]) else str(r["esq_px"]),
				"" if Core._isnull(r["dir_px"]) else str(r["dir_px"])]
		var f := FileAccess.open(od.path_join("perfil_silhueta_%s.csv" % view), FileAccess.WRITE)
		f.store_string(csv)
		f.close()
		# painel: referência | candidata alinhada | mapa de erro local | caixas das discrepâncias
		var W := Fig.W
		var H := Fig.H
		var img := Image.create_empty(W * 4, H, false, Image.FORMAT_RGB8)
		var YR: PackedFloat64Array = REF[view]["y"]
		var YC: PackedFloat64Array = R["YCw"]
		var ew: PackedFloat64Array = R["ew"]
		for j in range(H):
			for i in range(W):
				var idx := j * W + i
				var g := clampf(YR[idx], 0.0, 1.0)
				img.set_pixel(i, j, Color(g, g, g))
				img.set_pixel(W * 3 + i, j, Color(g, g, g))
				var gc := clampf(YC[idx], 0.0, 1.0)
				img.set_pixel(W + i, j, Color(gc, gc, gc))
				img.set_pixel(W * 2 + i, j, _heat(ew[idx] / (4.0 * Core.TAU_VIS)))
		for b in R["blobs"]:
			var bb: Array = b["bbox"]
			for x in range(bb[0] - 2, bb[2] + 3):
				for y in [bb[1] - 2, bb[3] + 2]:
					if x >= 0 and x < W and y >= 0 and y < H:
						img.set_pixel(W * 3 + x, y, Color(1, 0, 0))
			for y in range(bb[1] - 2, bb[3] + 3):
				for x in [bb[0] - 2, bb[2] + 2]:
					if x >= 0 and x < W and y >= 0 and y < H:
						img.set_pixel(W * 3 + x, y, Color(1, 0, 0))
		img.save_png(od.path_join("painel_%s.png" % view))
	_write_json(od.path_join("relatorio.json"), rep)
	var ft := FileAccess.open(od.path_join("relatorio.txt"), FileAccess.WRITE)
	ft.store_string(txt)
	ft.close()


# ------------------------------------------------------------------ veredito (C1–C7) e paridade
func verdict(res: Array, label: String, order_case: String, order_exp: Array) -> Dictionary:
	var clean: Array = []
	var defs: Array = []
	for r in res:
		if "limpo" in r["caso"]:
			clean.append(r)
		for d in r["defeitos"]:
			defs.append([r["caso"], d])
	var fn: Array = []
	var tok := 0
	for cd in defs:
		if not cd[1]["detectado"]:
			fn.append("%s:%s@%s" % [cd[0], cd[1]["defeito"], cd[1]["regiao"]])
		if cd[1]["tipo_ok"]:
			tok += 1
	var fp := 0
	for r in res:
		fp += r["falsos_positivos"]
	var rows: Array = []
	rows.append(["C1 falso negativo = 0", fn.is_empty(), "%d/%d detectados; FN: %s" % [defs.size() - fn.size(), defs.size(), str(fn)]])
	rows.append(["C2 falso positivo = 0", fp == 0, "FP = %d" % fp])
	for r in res:
		if r["caso"] == order_case:
			var got: Array = []
			for d in r["defeitos"]:
				if d["detectado"]:
					got.append(d)
			got = Core._stable_sort(got, func(a, b): return a["rank"] < b["rank"])
			var go: Array = []
			for d in got:
				go.append(d["defeito"])
			var orc_l: Array = Core._stable_sort(r["defeitos"], func(a, b): return a["oracle_impact"] > b["oracle_impact"])
			var orc: Array = []
			for d in orc_l:
				orc.append(d["defeito"])
			var exp: Array = orc if order_exp == ["oraculo"] else order_exp
			rows.append(["C3 ordenação", go == exp and orc == exp, "obtida %s, oráculo %s, esperada %s" % [go, orc, exp]])
	if not clean.is_empty():
		var wt := 0.0
		var ws := 0.0
		var wr := 0.0
		for r in clean:
			for a in r["alinhamento"].values():
				wt = maxf(wt, a["trans_px"])
				ws = maxf(ws, a["escala_pct"])
				wr = maxf(wr, a["rot_graus"])
		rows.append(["C4 alinhamento", wt <= 0.5 and ws <= 0.5 and wr <= 0.2,
			"pior: trans %.3f px, escala %.3f %%, rot %.3f°" % [wt, ws, wr]])
	if not defs.is_empty():
		rows.append(["C5 tipo ≥ 80 %", float(tok) / defs.size() >= 0.8, "%d/%d" % [tok, defs.size()]])
	var dr: Array = []
	var dok := true
	for r in res:
		if r.has("direcao_ok"):
			dr.append([r["caso"], r["direcao_ok"]])
			dok = dok and r["direcao_ok"]
	rows.append(["C6 direção", dok, str(dr)])
	var allok := true
	var md := "# Veredito Godot — conjunto %s\n\n| Critério | Resultado | Detalhe |\n|---|---|---|\n" % label
	for row in rows:
		md += "| %s | %s | %s |\n" % [row[0], "PASSA" if row[1] else "NÃO PASSA", row[2]]
		allok = allok and row[1]
	if not clean.is_empty():
		var cm := 0.0
		for r in clean:
			for v in r["ew_max"].values():
				cm = maxf(cm, v)
		md += "| margem caso limpo (max e_w ≤ 0,02) | %s | max e_w limpo = %.4f |\n" % ["OK" if cm <= 0.02 else "LIMIAR INVÁLIDO", cm]
		allok = allok and cm <= 0.02
	md += "\n**Veredito: %s** (pela letra)\n" % ("PASSA" if allok else "NÃO PASSA")
	return {"ok": allok, "md": md}


## Compara com os números do espelho Python (mesmo algoritmo v3). Tolerâncias declaradas no topo do arquivo.
func parity(res: Array, nm: String) -> Dictionary:
	var path := "res://results/python_mirror_v3/resumo_%s.json" % nm
	if not FileAccess.file_exists(path):
		return {"ok": true, "md": "Paridade: referência Python ausente (%s); não verificada." % path}
	var py = JSON.parse_string(FileAccess.get_file_as_string(path))
	var bycase := {}
	for r in py:
		bycase[r["caso"]] = r
	var bad: Array = []
	for r in res:
		if not bycase.has(r["caso"]):
			bad.append("%s: ausente no Python" % r["caso"])
			continue
		var p: Dictionary = bycase[r["caso"]]
		for v in ["frente", "costas"]:
			if absf(float(r["ew_max"][v]) - float(p["ew_max"][v])) > PAR_EW:
				bad.append("%s/%s ew_max %.4f × %.4f" % [r["caso"], v, r["ew_max"][v], p["ew_max"][v]])
			for k in ["tx", "ty"]:
				if absf(float(r["alinhamento"][v]["estimado"][k]) - float(p["alinhamento"][v]["estimado"][k])) > PAR_ALIGN_PX:
					bad.append("%s/%s alinhamento %s" % [r["caso"], v, k])
		if int(r["discrepancias"]) != int(p["discrepancias"]):
			bad.append("%s: %d discrepâncias × %d" % [r["caso"], r["discrepancias"], p["discrepancias"]])
		for k in range(r["defeitos"].size()):
			var a: Dictionary = r["defeitos"][k]
			var b: Dictionary = p["defeitos"][k]
			if a["detectado"] != b["detectado"] or str(a["tipo"]) != str(b["tipo"]):
				bad.append("%s: defeito %d detectado/tipo %s/%s × %s/%s" % [r["caso"], k, a["detectado"], a["tipo"], b["detectado"], b["tipo"]])
			elif a["detectado"] and absf(float(a["impacto"]) - float(b["impacto"])) > PAR_IMPACT_REL * maxf(float(b["impacto"]), 1.0):
				bad.append("%s: defeito %d impacto %.2f × %.2f" % [r["caso"], k, a["impacto"], b["impacto"]])
	var md := "Paridade Godot × Python (%s): %s" % [nm, "OK" if bad.is_empty() else "DIVERGE"]
	for b in bad:
		md += "\n- " + b
	return {"ok": bad.is_empty(), "md": md}
