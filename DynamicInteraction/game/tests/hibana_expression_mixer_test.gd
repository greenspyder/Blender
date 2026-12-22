extends SceneTree
## Mixer de expressao (facelab r3, Claude) sobre o GLB real da arvore.
## Morphs faciais reais: boca_abre + palpebra_semicerrada + sorriso
## (smile com consumidor desde 2026-12-22 cena neutra); brow/gaze
## seguem sinais sem consumidor (residual declarado). Arbitragem com
## contato: max(expressao, contato) -- expressao nunca abaixa a boca
## que a fisica de contato abriu na blow_grossa.
const Mixer = preload("res://ui/menu_v2/hibana_expression_mixer.gd")


func _initialize() -> void:
	_run()


func _run() -> void:
	var failures: PackedStringArray = PackedStringArray()
	var cena: PackedScene = load("res://assets/hibana.glb")
	if cena == null:
		print("FAIL hibana_glb_importa")
		print("FAILURES 1")
		quit(1)
		return
	var modelo := cena.instantiate()
	root.add_child(modelo)
	var m = Mixer.new()
	var morphs: PackedStringArray = m.bind(modelo)
	print("morphs no GLB: ", morphs)
	if morphs.has("boca_abre"):
		print("PASS boca_abre_existe")
	else:
		failures.append("boca_abre_ausente")
		print("FAIL boca_abre_existe")

	if morphs.has("sorriso"):
		print("PASS sorriso_existe")
	else:
		failures.append("sorriso_ausente")
		print("FAIL sorriso_existe")

	# Bocejo manda sozinho fora de contato.
	m.set_expression("bocejo")
	var sinais: Dictionary = {}
	for i in 120:
		sinais = m.step(1.0 / 60.0)
	var final: float = m.apply(sinais)
	print("bocejo boca_abre=", final, " lid_half(sinal)=", sinais.get("lid_half"))
	if absf(final - 0.85) <= 0.02:
		print("PASS bocejo_abre_morph_real")
	else:
		failures.append("bocejo")
		print("FAIL bocejo_abre_morph_real")

	# Contato maior que a expressao: contato vence, mixer nao abaixa.
	m.set_expression("sorriso")
	for i in 120:
		sinais = m.step(1.0 / 60.0)
	final = m.apply(sinais, 0.70)
	print("sorriso+contato0.70 boca_abre=", final)
	if absf(final - 0.70) <= 0.001:
		print("PASS contato_vence_expressao")
	else:
		failures.append("contato_vence")
		print("FAIL contato_vence_expressao")

	# Contato menor: expressao pode abrir mais (bocejo na retirada).
	m.set_expression("bocejo")
	for i in 120:
		sinais = m.step(1.0 / 60.0)
	final = m.apply(sinais, 0.10)
	if absf(final - 0.85) <= 0.02:
		print("PASS expressao_abre_sobre_contato_menor")
	else:
		failures.append("expressao_sobre_contato")
		print("FAIL expressao_abre_sobre_contato_menor")

	# Neutra (padrao do palco) nao mexe na boca da fisica.
	m.set_expression("neutra")
	for i in 120:
		sinais = m.step(1.0 / 60.0)
	final = m.apply(sinais, 0.70)
	if absf(final - 0.70) <= 0.001:
		print("PASS neutra_preserva_contato")
	else:
		failures.append("neutra_preserva")
		print("FAIL neutra_preserva_contato")

	# Gaze limitado a 16 graus.
	m.set_gaze(40.0, -40.0)
	sinais = m.step(1.0 / 60.0)
	print("gaze_yaw=", sinais["gaze_yaw"], " gaze_pitch=", sinais["gaze_pitch"])
	if absf(float(sinais["gaze_yaw"]) - 1.0) <= 0.001 \
			and absf(float(sinais["gaze_pitch"]) + 1.0) <= 0.001:
		print("PASS gaze_limitado_16deg")
	else:
		failures.append("gaze")
		print("FAIL gaze_limitado_16deg")

	# Piscar acontece e fala oscila (sinais; sem morph ainda).
	m.set_expression("fala")
	var blink_max := 0.0
	var fala_min := 1.0
	var fala_max := 0.0
	for i in 600:
		sinais = m.step(1.0 / 60.0)
		blink_max = maxf(blink_max, float(sinais["blink"]))
		var b := float(sinais.get("boca_abre", 0.0))
		fala_min = minf(fala_min, b)
		fala_max = maxf(fala_max, b)
	print("blink_max=", blink_max, " fala boca_abre ", fala_min, "..", fala_max)
	if blink_max >= 0.9:
		print("PASS piscar_sinal")
	else:
		failures.append("piscar")
		print("FAIL piscar_sinal")
	if fala_max - fala_min >= 0.05:
		print("PASS fala_envelope")
	else:
		failures.append("fala")
		print("FAIL fala_envelope")

	# Palpebra: morph existe e contato semicerra sem expressao abrir.
	if morphs.has("palpebra_semicerrada"):
		print("PASS palpebra_semicerrada_existe")
	else:
		failures.append("palpebra_ausente")
		print("FAIL palpebra_semicerrada_existe")
	var lid_mi: MeshInstance3D = null
	var lid_idx := -1
	for node in modelo.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi.mesh is ArrayMesh:
			for b in mi.mesh.get_blend_shape_count():
				if String(mi.mesh.get_blend_shape_name(b)) == "palpebra_semicerrada":
					lid_mi = mi
					lid_idx = b
	m.set_expression("neutra")
	for i in 120:
		sinais = m.step(1.0 / 60.0)
	sinais["blink"] = 0.0
	m.apply(sinais, 0.70, 0.70)
	var lid_contato := lid_mi.get_blend_shape_value(lid_idx) if lid_mi else -1.0
	print("palpebra contato0.70=", lid_contato)
	if absf(lid_contato - 0.85 * 0.70) <= 0.001:
		print("PASS palpebra_contato_semicerra")
	else:
		failures.append("palpebra_contato")
		print("FAIL palpebra_contato_semicerra")
	m.set_expression("semicerrado")
	for i in 120:
		sinais = m.step(1.0 / 60.0)
	sinais["blink"] = 0.0
	m.apply(sinais, -1.0, 0.10)
	var lid_expr := lid_mi.get_blend_shape_value(lid_idx) if lid_mi else -1.0
	print("palpebra semicerrado+contato0.10=", lid_expr)
	if absf(lid_expr - 0.85 * 0.62) <= 0.02:
		print("PASS palpebra_expressao_sobre_contato_menor")
	else:
		failures.append("palpebra_expressao")
		print("FAIL palpebra_expressao_sobre_contato_menor")

	# Custo: step+apply, 6000 passos.
	m.blend_expressions({"sorriso": 1.0, "semicerrado": 1.0})
	var t0 := Time.get_ticks_usec()
	for i in 6000:
		sinais = m.step(1.0 / 60.0)
		m.apply(sinais, 0.5)
	var ms := float(Time.get_ticks_usec() - t0) / 6000.0 / 1000.0
	print("custo_ms_passo=", ms)
	if ms <= 0.1:
		print("PASS custo_por_passo")
	else:
		failures.append("custo")
		print("FAIL custo_por_passo")

	print("FAILURES ", failures.size())
	quit(0 if failures.is_empty() else 1)
