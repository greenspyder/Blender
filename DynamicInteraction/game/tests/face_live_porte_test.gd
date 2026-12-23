extends SceneTree
## Porte r4 facelab (Claude, sandbox generico) ligado no palco
## 2026-12-22: modulos em ui/menu_v2/{eye_live,mouth_contact,
## saliva_bridge}.gd byte-identicos ao porte provado 30/30 em
## scratch; este teste prova os modulos no repo. Geometria
## sintetica -- leitura visual e a folha, nao este teste.
## Sai 0 se tudo passa, 1 se algo falha. Geometria sintética genérica —
## nenhum dado de personagem; os obstáculos/sondas são inventados aqui.

const SalivaBridge = preload("res://ui/menu_v2/saliva_bridge.gd")
const EyeLive = preload("res://ui/menu_v2/eye_live.gd")
const MouthContact = preload("res://ui/menu_v2/mouth_contact.gd")

var _fail := 0
var _pass := 0


func check(cond: bool, label: String, detail := "") -> void:
	if cond:
		_pass += 1
		print("PASS  ", label, "  ", detail)
	else:
		_fail += 1
		print("FAIL  ", label, "  ", detail)


func _init() -> void:
	_test_saliva()
	_test_eye()
	_test_mouth()
	_bench()
	print("RESULTADO: %d passaram, %d falharam" % [_pass, _fail])
	print("FAILURES ", _fail)
	quit(1 if _fail > 0 else 0)


# ---------------------------------------------------------------- saliva

func _saliva_run(fps: float, speed: float) -> Dictionary:
	# Enche em contato 1,5 s e depois separa a `speed` mm/s até romper.
	var s = SalivaBridge.new()
	s.add_bridge("teste")
	var dt := 1.0 / fps
	var total0: float = s.total()
	var max_err := 0.0
	var radius_early := 0.0
	var radius_late := 0.0
	var t := 0.0
	while t < 4.0 and s.breaks.is_empty():
		var gap := 0.5 if t < 1.5 else 0.5 + speed * (t - 1.5)
		s.step(PackedVector3Array([Vector3.ZERO]),
			PackedVector3Array([Vector3(0, -gap, 0)]), dt, Vector3.DOWN)
		max_err = maxf(max_err, absf(s.total() - total0))
		if gap > 3.0 and radius_early == 0.0:
			radius_early = s.thinnest[0]
		if s.modes[0] == SalivaBridge.Mode.JOINED:
			radius_late = s.thinnest[0]
		t += dt
	# Recolhimento: segura separado até voltar a FREE.
	var t2 := 0.0
	while t2 < 2.0 and s.modes[0] != SalivaBridge.Mode.FREE:
		s.step(PackedVector3Array([Vector3.ZERO]),
			PackedVector3Array([Vector3(0, -30, 0)]), dt, Vector3.DOWN)
		max_err = maxf(max_err, absf(s.total() - total0))
		t2 += dt
	return {"breaks": s.breaks.duplicate(), "err": max_err, "mode": s.modes[0],
		"r_early": radius_early, "r_late": radius_late, "total": s.total(),
		"film": s.film(0)}


func _test_saliva() -> void:
	var r := _saliva_run(60.0, 20.0)
	check(r.breaks.size() == 1, "saliva: rompe ao separar",
		"ruptura em %.2f mm" % (r.breaks[0][1] if r.breaks.size() else -1.0))
	check(r.err < 1e-6, "saliva: volume conservado", "erro max %s mm3" % str(r.err))
	check(r.r_late > 0.0 and r.r_late < r.r_early and r.r_late < 0.05,
		"saliva: afina antes de romper",
		"raio %.3f -> %.3f mm" % [r.r_early, r.r_late])
	check(r.mode == SalivaBridge.Mode.FREE, "saliva: recolhe e volta a FREE",
		"filme final (%.3f, %.3f) mm3" % [r.film.x, r.film.y])

	# Determinismo: mesma entrada, mesmo comprimento de ruptura.
	var r2 := _saliva_run(60.0, 20.0)
	check(r.breaks == r2.breaks, "saliva: ruptura repetível",
		"%s vs %s" % [str(r.breaks), str(r2.breaks)])

	# Dispersão entre fps (critério r4: <= 5%).
	var lens := []
	for fps in [30.0, 60.0, 120.0]:
		var rr := _saliva_run(fps, 20.0)
		lens.append(rr.breaks[0][1] if rr.breaks.size() else -1.0)
	var spread: float = (lens.max() - lens.min()) / lens[1] * 100.0
	check(spread <= 5.0, "saliva: ruptura estável entre 30/60/120 fps",
		"%.2f/%.2f/%.2f mm, dispersão %.2f%%" % [lens[0], lens[1], lens[2], spread])

	# Sem contato, nenhuma ponte nasce (tempo não é gatilho).
	var s = SalivaBridge.new()
	s.add_bridge("longe")
	for i in 240:
		s.step(PackedVector3Array([Vector3.ZERO]),
			PackedVector3Array([Vector3(0, -10, 0)]), 1.0 / 60.0)
	check(s.breaks.is_empty() and s.modes[0] == SalivaBridge.Mode.FREE,
		"saliva: sem contato, sem ponte", "4 s a 10 mm")

	# Malha do tubo + excesso coletado sem quebrar a conservação.
	var s2 = SalivaBridge.new()
	s2.add_bridge("malha")
	for i in 90:
		s2.step(PackedVector3Array([Vector3.ZERO]),
			PackedVector3Array([Vector3(0, -0.5, 0)]), 1.0 / 60.0)
	for i in 30:
		s2.step(PackedVector3Array([Vector3.ZERO]),
			PackedVector3Array([Vector3(0, -6, 0)]), 1.0 / 60.0)
	var mesh := ImmediateMesh.new()
	s2.build(mesh, Transform3D(Basis.from_scale(Vector3.ONE * 0.001), Vector3.ZERO))
	var verts := 0
	if mesh.get_surface_count() > 0:
		verts = (mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	check(verts > 0, "saliva: build gera tubo", "%d vértices" % verts)
	var before: float = s2.total()
	var got: float = s2.collect_excess(0, 1, 0.1)
	check(absf(s2.total() - before) < 1e-9, "saliva: collect_excess conserva",
		"coletado %.3f mm3" % got)


# ------------------------------------------------------------------- olho

func _test_eye() -> void:
	# Atraso + sacada: salto de 15 graus.
	var eye = EyeLive.new(7, {&"micro": false})
	var dt := 1.0 / 240.0
	for i in 240:
		eye.step(dt)
	eye.look(15.0, 0.0)
	var t := 0.0
	var at_90ms := -1.0
	var t50 := -1.0
	while t < 1.0:
		eye.step(dt)
		t += dt
		if at_90ms < 0.0 and t >= 0.09:
			at_90ms = eye.gaze.x
		if t50 < 0.0 and eye.gaze.x >= 7.5:
			t50 = t
	check(absf(at_90ms) < 0.5, "olho: atraso antes de reagir",
		"gaze aos 90 ms = %.2f graus" % at_90ms)
	check(t50 > 0.12 and t50 < 0.35, "olho: sacada chega (t50)",
		"t50 = %.0f ms" % (t50 * 1000.0))
	check(absf(eye.gaze.x - 15.0) < 0.5, "olho: assenta no alvo",
		"gaze = %.2f graus" % eye.gaze.x)

	# Perseguição: alvo a 10 graus/s, erro <= 2 graus (critério r4).
	var eye2 = EyeLive.new(7, {&"micro": false, &"auto_blink": false})
	var max_err := 0.0
	var t2 := 0.0
	while t2 < 2.0:
		t2 += dt
		eye2.look(minf(10.0 * t2, 17.0), 0.0)
		eye2.step(dt)
		if t2 > 1.0 and t2 < 1.6:
			max_err = maxf(max_err, absf(10.0 * t2 - eye2.gaze.x))
	check(max_err <= 2.0, "olho: perseguição a 10 graus/s",
		"erro max %.2f graus" % max_err)

	# Pálpebra acompanha o olhar vertical.
	var eye3 = EyeLive.new(7, {&"micro": false, &"auto_blink": false})
	var closes := []
	for pitch in [0.0, -6.0, -12.0]:
		eye3.look(0.0, pitch)
		var out := {}
		for i in 480:
			out = eye3.step(dt)
		closes.append(out["lid_close_l"])
	check(closes[0] < closes[1] and closes[1] < closes[2],
		"olho: pálpebra fecha ao olhar p/ baixo",
		"0/%.3f/%.3f" % [closes[1], closes[2]])
	eye3.look(0.0, 12.0)
	var out_up := {}
	for i in 480:
		out_up = eye3.step(dt)
	check(out_up["lid_wide_l"] > 0.5 and out_up["low_down_l"] < 0.05,
		"olho: olhar p/ cima abre", "lid_wide %.2f" % out_up["lid_wide_l"])

	# Estatística do piscar em 600 s simulados (dt 1/120).
	var stats := _blink_stats(42)
	check(stats.per_min > 8.0 and stats.per_min < 30.0, "olho: ritmo de piscar",
		"%.1f/min em %d piscadas" % [stats.per_min, stats.n])
	check(stats.asym_pct > 0.0 and stats.asym_pct <= 35.0,
		"olho: piscar assimétrico existe e é minoria",
		"%.1f%% assimétricas" % stats.asym_pct)
	check(stats.max_lag <= 0.06, "olho: defasagem assimétrica limitada",
		"max %.0f ms" % (stats.max_lag * 1000.0))
	check(stats.partial_pct > 0.0, "olho: piscada parcial existe",
		"%.1f%% parciais" % stats.partial_pct)
	var stats2 := _blink_stats(42)
	check(stats.n == stats2.n and is_equal_approx(stats.checksum, stats2.checksum),
		"olho: mesma semente, mesma sequência", "n=%d" % stats.n)


func _blink_stats(seed_value: int) -> Dictionary:
	var eye = EyeLive.new(seed_value, {&"micro": false})
	var dt := 1.0 / 120.0
	var n := 0
	var asym := 0
	var partial := 0
	var max_lag := 0.0
	var checksum := 0.0
	var in_blink := false
	var onset := Vector2(-1, -1)
	var peak := 0.0
	var t := 0.0
	while t < 600.0:
		var out: Dictionary = eye.step(dt)
		t += dt
		var bl := Vector2(out["blink_l"], out["blink_r"])
		checksum += bl.x + bl.y
		if not in_blink and maxf(bl.x, bl.y) > 0.05:
			in_blink = true
			onset = Vector2(t if bl.x > 0.05 else -1.0, t if bl.y > 0.05 else -1.0)
			peak = maxf(bl.x, bl.y)
		elif in_blink:
			if onset.x < 0.0 and bl.x > 0.05:
				onset.x = t
			if onset.y < 0.0 and bl.y > 0.05:
				onset.y = t
			peak = maxf(peak, maxf(bl.x, bl.y))
			if maxf(bl.x, bl.y) <= 0.05:
				in_blink = false
				n += 1
				var lag := absf(onset.x - onset.y) \
					if onset.x >= 0.0 and onset.y >= 0.0 else 0.0
				if lag > dt + 0.001:
					asym += 1
					max_lag = maxf(max_lag, lag)
				if peak < 0.9:
					partial += 1
	return {"n": n, "per_min": n / 10.0, "asym_pct": 100.0 * asym / maxf(n, 1),
		"partial_pct": 100.0 * partial / maxf(n, 1), "max_lag": max_lag,
		"checksum": checksum}


# ------------------------------------------------------------------- boca

func _mouth_fixture() -> Dictionary:
	# Sondas genéricas em grade; deltas inventados (não é forma de ninguém).
	var base := PackedVector3Array()
	var deltas := []
	for zi in 5:
		for xi in 5:
			var px := -12.0 + 6.0 * xi
			var pz := 6.0 * zi
			base.append(Vector3(px, 0, pz))
			var tip := pz / 24.0
			deltas.append({
				"tongue_up": Vector3(0, 12.0 * tip, 0),
				"tongue_out": Vector3(0, 0, 10.0),
				"tongue_side_l": Vector3(-8, 0, 0),
				"tongue_side_r": Vector3(8, 0, 0),
				"tongue_curl": Vector3(0, 8.0 * tip * tip, -4.0 * tip),
			})
	var obstacles := []
	for xi in 5:
		var px := -12.0 + 6.0 * xi
		obstacles.append({&"c": Vector3(px, 10, 26), &"e": Vector3(2.8, 5, 3),
			&"ax": [Vector3.RIGHT, Vector3.UP, Vector3.BACK], &"sy": -1.0})
		obstacles.append({&"c": Vector3(px, -10, 26), &"e": Vector3(2.8, 5, 3),
			&"ax": [Vector3.RIGHT, Vector3.UP, Vector3.BACK], &"sy": 1.0})
	var lip_up := PackedVector3Array()
	var lip_low := PackedVector3Array()
	for xi in 7:
		lip_up.append(Vector3(-18.0 + 6.0 * xi, 6, 30))
		lip_low.append(Vector3(-18.0 + 6.0 * xi, -6, 30))
	return {"base": base, "deltas": deltas, "obstacles": obstacles,
		"ctx": {&"base_points": base, &"obstacles": obstacles,
			&"lip_up": lip_up, &"lip_low": lip_low,
			&"palate": func(_x: float, _z: float) -> float: return 15.0,
			&"palate_min": 15.0}}


func _penetration(base: PackedVector3Array, deltas: Array, w: Dictionary,
		obstacles: Array) -> float:
	# Medição independente: profundidade dentro da caixa SEM folga.
	var worst := 0.0
	for i in base.size():
		var p := base[i]
		for ch in deltas[i]:
			p += (deltas[i][ch] as Vector3) * float(w.get(ch, 0.0))
		for t in obstacles:
			var ax: Array = t[&"ax"]
			var r: Vector3 = p - (t[&"c"] as Vector3)
			var l := Vector3(absf(r.dot(ax[0])), absf(r.dot(ax[1])), absf(r.dot(ax[2])))
			var e: Vector3 = t[&"e"]
			if l.x < e.x and l.y < e.y and l.z < e.z:
				worst = maxf(worst, minf(e.x - l.x, minf(e.y - l.y, e.z - l.z)))
	return worst


func _test_mouth() -> void:
	var fx := _mouth_fixture()
	var dt := 1.0 / 60.0

	# Controle: sem solver, o alvo cru atravessa o dente.
	var raw := {"tongue_up": 1.0, "tongue_out": 0.92}
	var pen_raw := _penetration(fx.base, fx.deltas, raw, fx.obstacles)
	check(pen_raw > 0.5, "boca: controle sem contato atravessa (sonda válida)",
		"penetração crua %.2f mm" % pen_raw)

	# Com solver: mesma intenção, sem atravessar, e a língua ainda se move.
	var mouth = MouthContact.new()
	mouth.set_tongue_deltas(fx.deltas)
	var w := {}
	for i in 180:
		mouth.jaw(0.6, dt)
		w = mouth.step({"tongue_up": 1.0, "tongue_out": 1.0}, fx.ctx, dt)
	var pen := _penetration(fx.base, fx.deltas, w, fx.obstacles)
	check(pen <= 0.5, "boca: contato tira a língua do dente",
		"penetração %.3f mm (up %.2f, out %.2f)" % [pen, w["tongue_up"], w["tongue_out"]])
	check(w["tongue_out"] > 0.1 or w["tongue_up"] > 0.1,
		"boca: língua não congela no contato",
		"up %.2f out %.2f" % [w["tongue_up"], w["tongue_out"]])

	# Teto por abertura: boca fechada, língua não sai; abrindo, sai.
	var m2 = MouthContact.new()
	m2.set_tongue_deltas(fx.deltas)
	var w2 := {}
	for i in 120:
		m2.jaw(0.0, dt)
		w2 = m2.step({"tongue_out": 1.0}, fx.ctx, dt)
	check(w2["tongue_out"] <= 0.01, "boca: fechada, teto segura a ponta",
		"out %.3f" % w2["tongue_out"])
	var max_step := 0.0
	var prev: float = w2["tongue_out"]
	for i in 180:
		m2.jaw(1.0, dt)
		w2 = m2.step({"tongue_out": 1.0}, fx.ctx, dt)
		max_step = maxf(max_step, absf(w2["tongue_out"] - prev))
		prev = w2["tongue_out"]
	check(w2["tongue_out"] > 0.5, "boca: abrindo, a ponta sai",
		"out %.2f, maior passo/quadro %.3f" % [w2["tongue_out"], max_step])
	check(max_step < 0.35, "boca: saída sem salto", "maior passo %.3f" % max_step)

	# Mandíbula: mola exata, sem passar do alvo, igual em fps diferente.
	var finals := []
	var overshoot := 0.0
	for fps in [30.0, 240.0]:
		var m3 = MouthContact.new()
		var steps := int(0.2 * fps)
		for i in steps:
			overshoot = maxf(overshoot, m3.jaw(1.0, 1.0 / fps) - 1.0)
		finals.append(m3.jaw_open)
	check(overshoot <= 0.0 and absf(finals[0] - finals[1]) < 1e-3,
		"boca: mandíbula sem overshoot e estável entre fps",
		"30fps %.6f vs 240fps %.6f" % [finals[0], finals[1]])

	# Bochecha acompanha a abertura.
	var m4 = MouthContact.new()
	var w4 := {}
	for i in 180:
		m4.jaw(1.0, dt)
		w4 = m4.step({}, {&"base_points": PackedVector3Array()}, dt)
	check(w4["cheek_hollow"] > 0.3 and w4["cheek_hollow"] <= 0.62,
		"boca: bochecha afunda ao abrir", "cheek_hollow %.2f" % w4["cheek_hollow"])

	# Sugar limitado pelo molar (caixa com eixo z apontando p/ fora).
	var m5 = MouthContact.new()
	var molar := [{&"c": Vector3(16, 0, 26), &"e": Vector3(3, 5, 3),
		&"ax": [Vector3.BACK, Vector3.UP, Vector3.RIGHT], &"sy": -1.0}]
	var ctx5 := {&"base_points": PackedVector3Array(), &"obstacles": molar,
		&"cheek_base": PackedVector3Array([Vector3(22, 0, 26)]),
		&"cheek_delta": PackedVector3Array([Vector3(-6, 0, 0)])}
	var w5 := {}
	for i in 60:
		m5.jaw(0.5, dt)
		w5 = m5.step({"cheek_suck": 1.0}, ctx5, dt)
	var cheek_x := 22.0 - 6.0 * float(w5["cheek_suck"])
	check(w5["cheek_suck"] < 0.6 and cheek_x >= 18.9,
		"boca: sugar não puxa o forro p/ dentro do molar",
		"suck %.2f, ponto em x=%.2f (caixa até 19)" % [w5["cheek_suck"], cheek_x])


# ------------------------------------------------------------------ custo

func _bench() -> void:
	var dt := 1.0 / 60.0
	# Saliva: 8 pontes oscilando entre contato e separação.
	var s = SalivaBridge.new()
	for i in 8:
		s.add_bridge("p%d" % i)
	var a := PackedVector3Array()
	var b := PackedVector3Array()
	a.resize(8)
	b.resize(8)
	var t0 := Time.get_ticks_usec()
	for step_i in 3600:
		var gap := 4.0 + 4.0 * sin(step_i * 0.05)
		for i in 8:
			a[i] = Vector3(i * 4.0, 0, 0)
			b[i] = Vector3(i * 4.0, -gap, 0)
		s.step(a, b, dt)
	var saliva_ms := (Time.get_ticks_usec() - t0) / 1000.0 / 3600.0

	# Olho: 1 instância, alvo andando + piscar.
	var eye = EyeLive.new(99)
	t0 = Time.get_ticks_usec()
	for step_i in 36000:
		eye.look(10.0 * sin(step_i * 0.01), 6.0 * cos(step_i * 0.013))
		eye.step(dt)
	var eye_ms := (Time.get_ticks_usec() - t0) / 1000.0 / 36000.0

	# Boca: 25 sondas, 10 caixas, contato ativo todo passo.
	var fx := _mouth_fixture()
	var mouth = MouthContact.new()
	mouth.set_tongue_deltas(fx.deltas)
	t0 = Time.get_ticks_usec()
	for step_i in 1200:
		mouth.jaw(0.6, dt)
		mouth.step({"tongue_up": 1.0, "tongue_out": 1.0}, fx.ctx, dt)
	var mouth_ms := (Time.get_ticks_usec() - t0) / 1000.0 / 1200.0

	print("CUSTO ms/passo (headless, esta máquina): saliva(8 pontes)=%.4f olho=%.4f boca(25 sondas/10 caixas, hits=%d)=%.4f total=%.4f"
		% [saliva_ms, eye_ms, mouth.last_hits, mouth_ms, saliva_ms + eye_ms + mouth_ms])
	check(saliva_ms + eye_ms + mouth_ms < 2.0, "custo: soma abaixo de 2 ms/passo",
		"%.4f ms" % (saliva_ms + eye_ms + mouth_ms))
