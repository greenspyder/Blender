extends RefCounted
## Corretivos por pose (PSD): autoria a partir de alvo pós-skinning, conversão para
## delta de repouso (inverse skinning), drivers (in-between swing-twist / cone / RBF), máscara.

const MX = preload("res://lib/mx.gd")
const RIG = preload("res://lib/rig.gd")
const REF = preload("res://lib/ref.gd")


# ---------------------------------------------------------------- leitura do esqueleto
## Lê o estado do driver a partir das MATRIZES DOS OSSOS (não dos parâmetros da pose),
## como um driver real faria: swing do osso B em relação a A e torção de E em relação a B.
static func read_driver_inputs(mats: Array) -> Dictionary:
	var mB: Transform3D = mats[RIG.BONE_B]
	var mE: Transform3D = mats[RIG.BONE_E]
	var qB := mB.basis.get_rotation_quaternion()
	var st := MX.swing_twist(qB, MX.X)
	var ang: float = st["swing_angle"]
	var ax: Vector3 = st["swing_axis"]
	# azimute: eixo de dobra k = Z girado por alpha em torno de X -> k = (0, -sin a, cos a)
	var alpha := 0.0
	if ang > 1e-6:
		alpha = atan2(-ax.y, ax.z)
	var local_E := mB.basis.inverse() * mE.basis
	var stE := MX.swing_twist(local_E.get_rotation_quaternion(), MX.X)
	return {"swing": ang, "alpha": alpha, "twist": stE["twist_angle"],
		"feat": Vector2(ang * cos(alpha), ang * sin(alpha))}


# ---------------------------------------------------------------- drivers
## In-between ao longo de um eixo escalar: samples crescentes (>0). Último mantém 1 além.
static func inbetween_weights(x: float, samples: PackedFloat32Array) -> PackedFloat32Array:
	var n := samples.size()
	var w := PackedFloat32Array()
	w.resize(n)
	for k in n:
		var x0 := 0.0 if k == 0 else samples[k - 1]
		var x1 := samples[k]
		var v := 0.0
		if x > x0 and x <= x1:
			v = (x - x0) / (x1 - x0)
		elif x > x1:
			if k == n - 1:
				v = 1.0
			else:
				var x2 := samples[k + 1]
				v = maxf(0.0, 1.0 - (x - x1) / (x2 - x1))
		w[k] = v
	return w


## Driver "cone" swing-twist para junta esférica: direções alphas × in-betweens em ângulo.
## Pesos de direção g_j = max(0, cos(Δα)), normalizados quando somam > 1.
static func cone_weights(inp: Dictionary, alphas: PackedFloat32Array, samples: PackedFloat32Array) -> PackedFloat32Array:
	var nA := alphas.size()
	var nS := samples.size()
	var g := PackedFloat32Array()
	g.resize(nA)
	var gs := 0.0
	for j in nA:
		g[j] = maxf(0.0, cos(MX.wrap_pi(float(inp["alpha"]) - alphas[j])))
		gs += g[j]
	if gs > 1.0:
		for j in nA:
			g[j] /= gs
	var ib := inbetween_weights(float(inp["swing"]), samples)
	var w := PackedFloat32Array()
	w.resize(nA * nS)
	for j in nA:
		for k in nS:
			w[j * nS + k] = g[j] * ib[k]
	return w


## RBF gaussiano (estilo Pose Driver): amostra 0 = repouso (corretivo nulo).
## feats: Array[Vector2] incluindo o repouso no índice 0. Retorna estrutura do solver.
static func rbf_setup(feats: Array, sigma: float) -> Dictionary:
	var n := feats.size()
	var A: Array = []
	var B: Array = []
	for i in n:
		var row: Array = []
		for j in n:
			var r := (feats[i] as Vector2).distance_to(feats[j] as Vector2)
			row.append(exp(-(r * r) / (sigma * sigma)))
		A.append(row)
		var yrow: Array = []
		for t in n - 1:
			yrow.append(1.0 if (i - 1) == t else 0.0)
		B.append(yrow)
	var Wm := MX.solve(A, B)
	return {"feats": feats, "sigma": sigma, "W": Wm, "ok": not Wm.is_empty()}


static func rbf_weights(rbf: Dictionary, x: Vector2) -> PackedFloat32Array:
	var feats: Array = rbf["feats"]
	var Wm: Array = rbf["W"]
	var sigma: float = rbf["sigma"]
	var n := feats.size()
	var out := PackedFloat32Array()
	out.resize(n - 1)
	if Wm.is_empty():
		return out
	for i in n:
		var r := x.distance_to(feats[i] as Vector2)
		var ph := exp(-(r * r) / (sigma * sigma))
		for t in n - 1:
			out[t] += ph * float(Wm[i][t])
	return out


# ---------------------------------------------------------------- autoria
## Delta pós-skinning -> delta de repouso: d = A⁻¹ (alvo − skinned). Exato para LBS.
## space = "rest" (correto) ou "posed" (armadilha: grava delta de pose como se fosse de repouso).
static func author_delta(spec: Dictionary, W: Dictionary, mats: Array, base_delta: PackedVector3Array,
		target: PackedVector3Array, space: String, mask: PackedFloat32Array) -> Dictionary:
	var rest: PackedVector3Array = spec["pos"]
	var S := RIG.skin(rest, W, mats, base_delta)
	var n := rest.size()
	var out := PackedVector3Array()
	out.resize(n)
	var singular := 0
	var max_len := 0.0
	for i in n:
		var r := target[i] - S[i]
		var dlt := r
		if space == "rest":
			var A := RIG.blended_basis(i, W, mats)
			var det := A.determinant()
			if absf(det) < 1e-3:
				singular += 1
				# A quase singular (colapso candy-wrapper): delta explode; limita o ganho.
				if absf(det) > 1e-9:
					dlt = A.inverse() * r
					if dlt.length() > 10.0 * r.length() + 1e-6:
						dlt = dlt.normalized() * 10.0 * r.length()
				else:
					dlt = r
			else:
				dlt = A.inverse() * r
		if mask.size() == n:
			dlt *= mask[i]
		out[i] = dlt
		max_len = maxf(max_len, dlt.length())
	return {"delta": out, "singular": singular, "max_len": max_len}


## Ajuste da translação do helper por mínimos quadrados: t = Σ w_H (alvo − S) / Σ w_H².
static func fit_helper_t(spec: Dictionary, W: Dictionary, mats: Array, target: PackedVector3Array) -> Vector3:
	var rest: PackedVector3Array = spec["pos"]
	var S := RIG.skin(rest, W, mats, PackedVector3Array())
	var num := Vector3.ZERO
	var den := 0.0
	for i in rest.size():
		var wh := RIG.bone_weight(i, W, RIG.BONE_H)
		if wh <= 0.0:
			continue
		num += (target[i] - S[i]) * wh
		den += wh * wh
	if den <= 0.0:
		return Vector3.ZERO
	return num / den


## Soma ponderada de deltas.
static func combine(deltas: Array, w: PackedFloat32Array, n: int) -> PackedVector3Array:
	var out := PackedVector3Array()
	out.resize(n)
	for k in deltas.size():
		var wk := w[k]
		if absf(wk) < 1e-6:
			continue
		var dk: PackedVector3Array = deltas[k]
		for i in n:
			out[i] += dk[i] * wk
	return out
