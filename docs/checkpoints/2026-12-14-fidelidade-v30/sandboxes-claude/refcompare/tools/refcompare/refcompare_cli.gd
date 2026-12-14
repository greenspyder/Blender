extends SceneTree
## Compara uma imagem candidata com uma referência (uso real, fora do autoteste).
## godot --headless --path <projeto> --script res://tools/refcompare/refcompare_cli.gd -- \
##   --ref=<ref.png> --ref_ids=<ref_ids.png> --cand=<cand.png> [--cand_ids=<cand_ids.png>] [--out=<pasta>] [--vista=frente]
## Convenções:
## - ref.png / cand.png: RGBA com fundo transparente (alfa = cobertura). Luminância Rec.709, premultiplicada.
## - *_ids.png: passe de ID, valor inteiro no canal R (0..12) = rótulos de refcompare_figure.gd LABELS.
## - Mesmo tamanho nas duas imagens (o enquadramento dentro do quadro pode diferir: o alinhamento resolve).
## Saída: <out>/relatorio.json, relatorio.txt, perfil_silhueta_<vista>.csv, painel_<vista>.png

const Fig = preload("res://tools/refcompare/refcompare_figure.gd")
const Core = preload("res://tools/refcompare/refcompare_core.gd")


func _init() -> void:
	var args := {}
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--") and "=" in a:
			var kv := a.substr(2).split("=", true, 1)
			args[kv[0]] = kv[1]
	for k in ["ref", "ref_ids", "cand"]:
		if not args.has(k):
			push_error("falta --%s=<arquivo>" % k)
			quit(2)
			return
	var out: String = args.get("out", ProjectSettings.globalize_path("res://results/cli"))
	var view: String = args.get("vista", "frente")
	DirAccess.make_dir_recursive_absolute(out)
	var R := _load_rgba(args["ref"])
	var C := _load_rgba(args["cand"])
	if R.is_empty() or C.is_empty():
		quit(2)
		return
	if R["w"] != C["w"] or R["h"] != C["h"]:
		push_error("referência %dx%d e candidata %dx%d precisam ter o mesmo tamanho" % [R["w"], R["h"], C["w"], C["h"]])
		quit(2)
		return
	var w: int = R["w"]
	var h: int = R["h"]
	var labR := _load_ids(args["ref_ids"], w, h)
	var labC = null
	if args.has("cand_ids"):
		labC = _load_ids(args["cand_ids"], w, h)
	var t0 := Time.get_ticks_msec()
	var V := Core.analyze_view(R["y"], R["a"], labR, C["y"], C["a"], labC, w, h)
	# lista ordenada (uma vista): agrupa por (região, tipo)
	var groups := {}
	var order: Array = []
	for b in V["blobs"]:
		var key := "%d|%s" % [b["region"], b["type"]]
		if not groups.has(key):
			groups[key] = {"regiao": Fig.LABELS[b["region"]], "tipo": b["type"], "impacto": 0.0, "erro_local_max": 0.0,
				"area_px": 0, "conf_deteccao": 0.0, "conf_tipo": 0.0, "motivo": b["why"], "_m": -1.0}
			order.append(key)
		var g: Dictionary = groups[key]
		g["impacto"] += b["mass"]
		g["erro_local_max"] = maxf(g["erro_local_max"], b["peak"])
		g["area_px"] += b["area"]
		g["conf_deteccao"] = maxf(g["conf_deteccao"], b["det_conf"])
		g["conf_tipo"] = maxf(g["conf_tipo"], b["type_conf"])
		if b["mass"] > g["_m"]:
			g["_m"] = b["mass"]
			g["motivo"] = b["why"]
	var lst: Array = []
	for key in order:
		var g: Dictionary = groups[key]
		g.erase("_m")
		g["impacto"] = snappedf(g["impacto"], 0.01)
		g["confianca"] = snappedf(0.5 * g["conf_deteccao"] + 0.5 * g["conf_tipo"], 0.01)
		for r in V["regions"]:
			if r["regiao"] == g["regiao"]:
				g["direcao"] = r.get("direcao", [])
		lst.append(g)
	lst = Core._stable_sort(lst, func(a, b): return a["impacto"] > b["impacto"])
	for k in range(lst.size()):
		lst[k]["rank"] = k + 1
	var rep := {"limiares": {"tau_vis": Core.TAU_VIS, "tau_sil_px": Core.TAU_SIL, "janela": "5x5"},
		"zero_visivel": lst.is_empty(), "discrepancias": lst, "vista": view,
		"fora_do_quadro": V["fora_do_quadro"],
		"alinhamento": {"camera_estimada_tx_ty_s_theta": V["camera_est"], "residuo_px": V["align"]["residual_px"]},
		"erro_local_max": V["ew_max"], "mm_por_px": V["mm_per_px"], "regioes": V["regions"],
		"silhueta_trechos": V["segments"], "passe_id_candidata": not Core._isnull(labC),
		"segundos": (Time.get_ticks_msec() - t0) / 1000.0}
	var f := FileAccess.open(out.path_join("relatorio.json"), FileAccess.WRITE)
	f.store_string(JSON.stringify(rep, " "))
	f.close()
	var txt := ""
	if lst.is_empty():
		txt = "Nenhuma diferença visível (pelos limiares declarados).\n"
	for d in lst:
		txt += "%d. [%s] %s — impacto %s, erro local máx %.4f, área %d px, conf %s; %s\n" % [d["rank"], d["tipo"],
			d["regiao"], d["impacto"], d["erro_local_max"], d["area_px"], d["confianca"], d["motivo"]]
	if V["fora_do_quadro"]["px"] > 0:
		txt += "AVISO: %d px do corpo de referência ficaram fora do quadro da candidata (não comparados): %s\n" % [
			V["fora_do_quadro"]["px"], str(V["fora_do_quadro"]["regioes"])]
	if Core._isnull(labC):
		txt += "AVISO: sem passe de ID da candidata — massa interna (sem mudança de silhueta) sai como 'sombreamento'.\n"
	var ft := FileAccess.open(out.path_join("relatorio.txt"), FileAccess.WRITE)
	ft.store_string(txt)
	ft.close()
	var csv := "y,altura_mm,desvio_esq_px,desvio_dir_px\n"
	for r in V["profile"]:
		csv += "%d,%s,%s,%s\n" % [r["y"], r["altura_mm"], "" if Core._isnull(r["esq_px"]) else str(r["esq_px"]),
			"" if Core._isnull(r["dir_px"]) else str(r["dir_px"])]
	var fc := FileAccess.open(out.path_join("perfil_silhueta_%s.csv" % view), FileAccess.WRITE)
	fc.store_string(csv)
	fc.close()
	print(txt)
	quit(0)


func _load_rgba(path: String) -> Dictionary:
	var img := Image.load_from_file(path)
	if img == null or img.is_empty():
		push_error("não consegui abrir " + path)
		return {}
	img.convert(Image.FORMAT_RGBAF)
	var w := img.get_width()
	var h := img.get_height()
	var Y := PackedFloat64Array(); Y.resize(w * h)
	var A := PackedFloat64Array(); A.resize(w * h)
	for j in range(h):
		for i in range(w):
			var c := img.get_pixel(i, j)
			A[j * w + i] = c.a
			Y[j * w + i] = (0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b) * c.a
	return {"y": Y, "a": A, "w": w, "h": h}


func _load_ids(path: String, w: int, h: int) -> PackedInt32Array:
	var img := Image.load_from_file(path)
	var L := PackedInt32Array(); L.resize(w * h)
	if img == null or img.is_empty() or img.get_width() != w or img.get_height() != h:
		push_error("passe de ID inválido ou de tamanho diferente: " + path)
		return L
	img.convert(Image.FORMAT_RGBA8)
	for j in range(h):
		for i in range(w):
			L[j * w + i] = clampi(int(round(img.get_pixel(i, j).r * 255.0)), 0, 12)
	return L
