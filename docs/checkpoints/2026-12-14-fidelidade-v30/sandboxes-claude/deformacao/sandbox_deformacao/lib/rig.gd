extends RefCounted
## Rig procedural + skinning LBS em CPU (mesma matemática do skinning do Godot:
## blend shapes somados no espaço de repouso ANTES do skinning).
##
## Ossos (índices fixos):
##   0 A      — segmento proximal, fixo
##   1 B      — segmento distal, gira em torno do pivô (sem torção)
##   2 H      — helper de dobra: metade do swing + translação dirigida (opcional)
##   3 E      — extremidade (mão/pé): swing completo + torção completa
##   4..      — ossos de torção intermediários T_k (fração k/n da torção)

const MX = preload("res://lib/mx.gd")
const REF = preload("res://lib/ref.gd")

const BONE_A := 0
const BONE_B := 1
const BONE_H := 2
const BONE_E := 3
const BONE_T0 := 4


## opts: lo, hi (faixa de mistura A→B em s), helper(bool), helper_peak, twist_n (0 = sem cadeia),
##       hand_blend (largura de mistura B→E quando twist_n = 0), pivot (Vector3)
static func make_weights(spec: Dictionary, opts: Dictionary) -> Dictionary:
	var sarr: PackedFloat32Array = spec["s"]
	var n := sarr.size()
	var lo: float = opts["lo"]
	var hi: float = opts["hi"]
	var use_h: bool = opts.get("helper", false)
	var hpeak: float = opts.get("helper_peak", 0.85)
	var tn: int = opts.get("twist_n", 0)
	var s_hand: float = spec["s_hand"]
	var hb: float = opts.get("hand_blend", 0.04)
	var bi := PackedInt32Array()
	var bw := PackedFloat32Array()
	bi.resize(n * 4)
	bw.resize(n * 4)
	var nbones := BONE_T0 + maxi(0, tn - 1)
	for i in n:
		var s := sarr[i]
		var acc := {}
		var wB := MX.smooth01((s - lo) / (hi - lo))
		var wA := 1.0 - wB
		var wH := 0.0
		if use_h:
			var f := (s - lo) / (hi - lo)
			if f > 0.0 and f < 1.0:
				var sn := sin(PI * f)
				wH = hpeak * sn * sn
		_acc(acc, BONE_A, wA * (1.0 - wH))
		# parte distal distribuída entre B, T_k, E
		var dist := wB * (1.0 - wH)
		if dist > 0.0:
			if tn <= 0:
				var we := MX.smooth01((s - (s_hand - hb)) / hb)
				_acc(acc, BONE_B, dist * (1.0 - we))
				_acc(acc, BONE_E, dist * we)
			else:
				var x := clampf(s / s_hand, 0.0, 1.0) * float(tn)
				var k0 := mini(int(floor(x)), tn - 1)
				var fr := x - float(k0)
				_acc(acc, _chain_bone(k0, tn), dist * (1.0 - fr))
				_acc(acc, _chain_bone(k0 + 1, tn), dist * fr)
		if wH > 0.0:
			_acc(acc, BONE_H, wH)
		var top := _top4(acc)
		for k in 4:
			bi[i * 4 + k] = int(top[k])
			bw[i * 4 + k] = float(top[4 + k])
	return {"bi": bi, "bw": bw, "nbones": nbones, "opts": opts}


## nó k da cadeia de torção: 0 = B, tn = E, intermediários = T_(k)
static func _chain_bone(k: int, tn: int) -> int:
	if k <= 0:
		return BONE_B
	if k >= tn:
		return BONE_E
	return BONE_T0 + (k - 1)


static func _acc(acc: Dictionary, bone: int, w: float) -> void:
	if w <= 1e-7:
		return
	acc[bone] = float(acc.get(bone, 0.0)) + w


## Retorna [b0,b1,b2,b3,w0,w1,w2,w3] (4 maiores pesos, renormalizados).
## (Não escreve em arrays recebidos: evita depender da semântica de cópia de Packed*Array.)
static func _top4(acc: Dictionary) -> Array:
	var pairs: Array = []
	for kk in acc.keys():
		pairs.append([float(acc[kk]), int(kk)])
	pairs.sort_custom(func(x, y): return x[0] > y[0])
	var tot := 0.0
	for k in mini(4, pairs.size()):
		tot += float(pairs[k][0])
	var out: Array = [0, 0, 0, 0, 0.0, 0.0, 0.0, 0.0]
	for k in 4:
		if k < pairs.size() and tot > 0.0:
			out[k] = int(pairs[k][1])
			out[4 + k] = float(pairs[k][0]) / tot
	return out


## Matrizes de skinning (repouso -> pose) por osso.
## helper_t: translação do helper em espaço de mundo (dirigida pelo driver).
static func bone_mats(nbones: int, pose: Dictionary, pivot: Vector3, helper_t: Vector3, twist_n: int) -> Array:
	var theta: float = pose.get("theta", 0.0)
	var alpha: float = pose.get("alpha", 0.0)
	var tau: float = pose.get("tau", 0.0)
	var k := REF.bend_axis(alpha)
	var R := MX.rot(k, theta)
	var uB := R * MX.X
	var mats: Array = []
	mats.resize(maxi(nbones, BONE_T0))
	mats[BONE_A] = Transform3D()
	mats[BONE_B] = MX.about_pivot(R, pivot)
	var mh := MX.about_pivot(MX.rot(k, 0.5 * theta), pivot)
	mh.origin += helper_t
	mats[BONE_H] = mh
	mats[BONE_E] = MX.about_pivot(MX.rot(uB, tau) * R, pivot)
	for kk in range(1, maxi(twist_n, 1)):
		var fr := float(kk) / float(twist_n)
		mats[BONE_T0 + kk - 1] = MX.about_pivot(MX.rot(uB, tau * fr) * R, pivot)
	return mats


static func skin(rest: PackedVector3Array, W: Dictionary, mats: Array, delta: PackedVector3Array) -> PackedVector3Array:
	var bi: PackedInt32Array = W["bi"]
	var bw: PackedFloat32Array = W["bw"]
	var n := rest.size()
	var use_d := delta.size() == n
	var out := PackedVector3Array()
	out.resize(n)
	for i in n:
		var p := rest[i]
		if use_d:
			p += delta[i]
		var acc := Vector3.ZERO
		for k in 4:
			var w := bw[i * 4 + k]
			if w > 0.0:
				acc += (mats[bi[i * 4 + k]] as Transform3D) * p * w
		out[i] = acc
	return out


## Parte linear blendada A_i = Σ w·R (para converter delta pós-skinning em delta de repouso).
static func blended_basis(i: int, W: Dictionary, mats: Array) -> Basis:
	var bi: PackedInt32Array = W["bi"]
	var bw: PackedFloat32Array = W["bw"]
	var x := Vector3.ZERO
	var y := Vector3.ZERO
	var z := Vector3.ZERO
	for k in 4:
		var w := bw[i * 4 + k]
		if w > 0.0:
			var b: Basis = (mats[bi[i * 4 + k]] as Transform3D).basis
			x += b.x * w
			y += b.y * w
			z += b.z * w
	return Basis(x, y, z)


## Peso de um osso específico por vértice.
static func bone_weight(i: int, W: Dictionary, bone: int) -> float:
	var bi: PackedInt32Array = W["bi"]
	var bw: PackedFloat32Array = W["bw"]
	var acc := 0.0
	for k in 4:
		if bi[i * 4 + k] == bone:
			acc += bw[i * 4 + k]
	return acc
