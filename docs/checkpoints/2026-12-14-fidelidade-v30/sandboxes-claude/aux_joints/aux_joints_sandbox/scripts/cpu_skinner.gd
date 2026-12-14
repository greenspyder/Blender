extends RefCounted
## Skinning em CPU para medir (o skinning de GPU do Godot não devolve vértices).
## LBS = o que o Godot faz nativamente; DQS = Kavan et al. 2007, com checagem de antipodalidade.


## Matrizes de skin: M_b = PoseGlobal_b * RestGlobal_b^-1, calculadas da pose local do Skeleton3D.
## Calculadas à mão (pai antes do filho) para não depender do cache de pose global do esqueleto.
static func skin_matrices(skeleton: Skeleton3D) -> Array[Transform3D]:
	var n := skeleton.get_bone_count()
	var g: Array[Transform3D] = []
	var rg: Array[Transform3D] = []
	g.resize(n)
	rg.resize(n)
	for i in n:
		var pose := Transform3D(
			Basis(skeleton.get_bone_pose_rotation(i)) * Basis.from_scale(skeleton.get_bone_pose_scale(i)),
			skeleton.get_bone_pose_position(i))
		var rest := skeleton.get_bone_rest(i)
		var p := skeleton.get_bone_parent(i)
		if p >= 0:
			g[i] = g[p] * pose
			rg[i] = rg[p] * rest
		else:
			g[i] = pose
			rg[i] = rest
	var out: Array[Transform3D] = []
	out.resize(n)
	for i in n:
		out[i] = g[i] * rg[i].affine_inverse()
	return out


static func skin_lbs(rest: PackedVector3Array, bones: PackedInt32Array, weights: PackedFloat64Array,
		mats: Array[Transform3D]) -> PackedVector3Array:
	var out := PackedVector3Array()
	out.resize(rest.size())
	for v in rest.size():
		var p := rest[v]
		var acc := Vector3.ZERO
		var base := v * 4
		for s in 4:
			var w := weights[base + s]
			if w <= 0.0:
				break
			acc += (mats[bones[base + s]] * p) * w
		out[v] = acc
	return out


static func _to_dq(m: Transform3D) -> Array:
	var q0 := m.basis.get_rotation_quaternion()
	var t := m.origin
	var qe := (Quaternion(t.x, t.y, t.z, 0.0) * q0) * 0.5
	return [q0, qe]


## DQS. Não suporta escala (por isso os helpers com escala usam LBS) — limitação conhecida do método.
static func skin_dqs(rest: PackedVector3Array, bones: PackedInt32Array, weights: PackedFloat64Array,
		mats: Array[Transform3D]) -> PackedVector3Array:
	var q0s: Array[Quaternion] = []
	var qes: Array[Quaternion] = []
	for m in mats:
		var dq := _to_dq(m)
		q0s.append(dq[0])
		qes.append(dq[1])
	var out := PackedVector3Array()
	out.resize(rest.size())
	for v in rest.size():
		var base := v * 4
		var pivot := q0s[bones[base]]   # slot 0 = maior peso
		var b0 := Quaternion(0.0, 0.0, 0.0, 0.0)
		var be := Quaternion(0.0, 0.0, 0.0, 0.0)
		for s in 4:
			var w := weights[base + s]
			if w <= 0.0:
				break
			var bi := bones[base + s]
			var sgn := 1.0 if q0s[bi].dot(pivot) >= -1e-6 else -1.0   # antipodalidade (epsilon: dot ~ -4e-8 em exatamente 180 graus e ruido float32)
			b0 += q0s[bi] * (w * sgn)
			be += qes[bi] * (w * sgn)
		var n := b0.length()
		b0 = b0 / n
		be = be / n
		var tq := be * b0.inverse()
		var p := rest[v]
		out[v] = b0 * p + Vector3(tq.x, tq.y, tq.z) * 2.0
	return out
