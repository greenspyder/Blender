extends SceneTree
## Teste headless do solver isolado (sem cena, sem Skeleton3D):
##   godot --headless --path . --import          (1ª vez)
##   godot --headless --path . -s res://tests/test_spring.gd
## Sai com código = número de falhas.

var failures: int = 0


func _check(ok: bool, msg: String) -> void:
	print(("[OK]   " if ok else "[FALHA] ") + msg)
	if not ok:
		failures += 1


func _impulse_frequency(params: JiggleParams, h: float) -> float:
	var sp := SpringPoint.new(0.0675, Basis.IDENTITY)
	var anchor := Transform3D.IDENTITY
	sp.reset(anchor)
	sp.add_velocity(Vector3(0.0, 0.35, 0.0))
	var t := 0.0
	var prev_y := 0.0
	var crossings := PackedFloat32Array()
	while t < 4.0:
		sp.step(anchor, anchor, h, params)
		t += h
		var y := (sp.position - anchor * sp.tip_rest_local()).y
		if t > 0.02 and (prev_y < 0.0) != (y < 0.0):
			crossings.append(t - h + (0.0 - prev_y) * h / (y - prev_y))
		prev_y = y
	if crossings.size() < 3:
		return NAN
	var n := mini(crossings.size(), 7)
	return 1.0 / ((crossings[n - 1] - crossings[0]) / float(n - 1) * 2.0)


func _initialize() -> void:
	var params := JiggleParams.new()
	print("fn teórica = %.3f Hz, fd = %.3f Hz" % [params.natural_frequency_hz(), params.damped_frequency_hz()])

	var f240 := _impulse_frequency(params, 1.0 / 240.0)
	_check(f240 >= 1.5 and f240 <= 2.0, "frequência medida após impulso = %.3f Hz (alvo 1,5–2,0)" % f240)
	var f60 := _impulse_frequency(params, 1.0 / 60.0)
	_check(absf(f60 - f240) / f240 < 0.03, "independência de passo: 60 Hz = %.3f Hz vs 240 Hz = %.3f Hz (<3%%)" % [f60, f240])

	# Limites sob velocidades absurdas: nunca inverte, nunca passa do cone/deslocamento.
	var sp := SpringPoint.new(0.0675, Basis.IDENTITY)
	var anchor := Transform3D(Basis(Vector3.UP, 0.3), Vector3(0.2, 1.0, 0.0))
	sp.reset(anchor)
	sp.add_velocity(Vector3(5.0, -20.0, -30.0))
	var worst_swing := 0.0
	var worst_disp := 0.0
	var min_z := INF
	for i in 480:
		sp.step(anchor, anchor, 1.0 / 240.0, params)
		sp.compute_pose(anchor, params)
		worst_swing = maxf(worst_swing, sp.swing_degrees)
		worst_disp = maxf(worst_disp, (sp.tip_local - sp.tip_rest_local()).length())
		min_z = minf(min_z, sp.tip_local.z)
	_check(min_z > 0.0, "sem inversão (z local mínimo = %.4f m)" % min_z)
	_check(worst_swing <= params.cone_degrees + 0.01, "ângulo máx %.2f° <= cone %.1f°" % [worst_swing, params.cone_degrees])
	_check(worst_disp <= params.max_displacement + 1e-5, "deslocamento máx %.4f m <= %.3f m" % [worst_disp, params.max_displacement])

	# Âncora em velocidade constante: sem arrasto permanente (amortecimento relativo).
	var sp2 := SpringPoint.new(0.0675, Basis.IDENTITY)
	var a0 := Transform3D.IDENTITY
	sp2.reset(a0)
	var a_prev := a0
	for i in 2400:
		var a_now := Transform3D(Basis.IDENTITY, Vector3(1.0 * float(i + 1) / 240.0, 0.0, 0.0))
		sp2.step(a_now, a_prev, 1.0 / 240.0, params)
		a_prev = a_now
	var drift := (a_prev.affine_inverse() * sp2.position - sp2.tip_rest_local()).length()
	_check(drift < 0.001, "andando a 1 m/s por 10 s: desvio final = %.2f mm (<1 mm)" % (drift * 1000.0))

	print("falhas: %d" % failures)
	quit(failures)
