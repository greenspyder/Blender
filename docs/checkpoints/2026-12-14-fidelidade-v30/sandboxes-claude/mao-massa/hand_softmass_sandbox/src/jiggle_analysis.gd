class_name JiggleAnalysis
extends RefCounted
## Frequência por cruzamentos por zero; ζ por decremento logarítmico de meio ciclo
## (δ_ciclo = 2·ln(a_k/a_{k+1}); ζ = δ/√(4π²+δ²)); assentamento a 10 % de s0.

static func analyze(s: PackedFloat32Array, dt: float) -> Dictionary:
	var out := {"jiggle_f_hz": NAN, "jiggle_zeta": NAN, "settle_s": INF, "zero_crossings": 0, "s0_mm": 0.0}
	var n := s.size()
	if n < 20:
		return out
	var tail := maxi(1, int(0.3 / dt))
	var base := 0.0
	for i in range(n - tail, n):
		base += s[i]
	base /= float(tail)
	var y := PackedFloat32Array()
	y.resize(n)
	var s0 := 0.0
	for i in range(n):
		y[i] = s[i] - base
		if absf(y[i]) > absf(s0):
			s0 = y[i]
	out["s0_mm"] = s0 * 1000.0
	if absf(s0) < 1e-5:
		return out
	# assentamento
	var last := -1
	for i in range(n):
		if absf(y[i]) > 0.1 * absf(s0):
			last = i
	out["settle_s"] = float(last + 1) * dt
	# cruzamentos (interpolados) e extremos entre cruzamentos
	var tc := PackedFloat32Array()
	var ic := PackedInt32Array()
	for i in range(1, n):
		if (y[i - 1] > 0.0 and y[i] <= 0.0) or (y[i - 1] < 0.0 and y[i] >= 0.0):
			var f := y[i - 1] / (y[i - 1] - y[i])
			tc.append((float(i - 1) + f) * dt)
			ic.append(i)
	out["zero_crossings"] = tc.size()
	if tc.size() >= 2:
		var half := (tc[tc.size() - 1] - tc[0]) / float(tc.size() - 1)
		if half > 1e-6:
			out["jiggle_f_hz"] = 1.0 / (2.0 * half)
	var amps := PackedFloat32Array()
	for k in range(ic.size() - 1):
		var a := 0.0
		for i in range(ic[k], ic[k + 1]):
			a = maxf(a, absf(y[i]))
		amps.append(a)
	if amps.size() >= 2:
		var acc := 0.0
		var cnt := 0
		for k in range(amps.size() - 1):
			if amps[k] > 1e-7 and amps[k + 1] > 1e-7:
				acc += log(amps[k] / amps[k + 1])
				cnt += 1
		if cnt > 0:
			var dcyc := 2.0 * acc / float(cnt)
			out["jiggle_zeta"] = dcyc / sqrt(4.0 * PI * PI + dcyc * dcyc)
	return out
