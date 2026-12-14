extends RefCounted
## Utilidades matemáticas (estáticas). Sem estado.

const X := Vector3(1, 0, 0)
const Y := Vector3(0, 1, 0)
const Z := Vector3(0, 0, 1)


static func smooth01(x: float) -> float:
	var t := clampf(x, 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


static func rot(axis: Vector3, ang: float) -> Basis:
	if absf(ang) < 1e-12:
		return Basis()
	return Basis(axis.normalized(), ang)


## x' = b * (x - pivot) + pivot
static func about_pivot(b: Basis, pivot: Vector3) -> Transform3D:
	return Transform3D(b, pivot - b * pivot)


static func wrap_pi(a: float) -> float:
	return wrapf(a, -PI, PI)


## Decomposição swing-twist: q = swing * twist, twist em torno de `axis`.
static func swing_twist(q: Quaternion, axis: Vector3) -> Dictionary:
	var a := axis.normalized()
	var v := Vector3(q.x, q.y, q.z)
	var p := a * v.dot(a)
	var tw := Quaternion(p.x, p.y, p.z, q.w)
	if tw.length_squared() < 1e-14:
		tw = Quaternion()
	else:
		tw = tw.normalized()
	var sw := q * tw.inverse()
	if sw.w < 0.0:
		sw = -sw   # mesmo giro; garante ângulo em [0, π] e eixo consistente
	var tw_ang := 2.0 * atan2(Vector3(tw.x, tw.y, tw.z).dot(a), tw.w)
	var sw_ang := sw.get_angle()
	var sw_axis := Vector3.ZERO
	if sw_ang > 1e-9:
		sw_axis = sw.get_axis()
	return {"swing": sw, "twist": tw, "twist_angle": wrap_pi(tw_ang),
		"swing_angle": sw_ang, "swing_axis": sw_axis}


## Resolve A·X = B (A n×n, B n×m) por eliminação de Gauss com pivoteamento.
## A e B: Array de Array[float]. Retorna X (Array de Array) ou [] se singular.
static func solve(A_in: Array, B_in: Array) -> Array:
	var n := A_in.size()
	var A: Array = []
	var B: Array = []
	for i in n:
		A.append((A_in[i] as Array).duplicate())
		B.append((B_in[i] as Array).duplicate())
	var m := (B[0] as Array).size()
	for c in n:
		var piv := c
		for r in range(c + 1, n):
			if absf(A[r][c]) > absf(A[piv][c]):
				piv = r
		if absf(A[piv][c]) < 1e-12:
			return []
		if piv != c:
			var tA = A[c]; A[c] = A[piv]; A[piv] = tA
			var tB = B[c]; B[c] = B[piv]; B[piv] = tB
		for r in range(c + 1, n):
			var f: float = A[r][c] / A[c][c]
			if f == 0.0:
				continue
			for k in range(c, n):
				A[r][k] -= f * A[c][k]
			for k in m:
				B[r][k] -= f * B[c][k]
	var X: Array = []
	X.resize(n)
	for i in range(n - 1, -1, -1):
		var row: Array = []
		row.resize(m)
		for k in m:
			var acc: float = B[i][k]
			for j in range(i + 1, n):
				acc -= A[i][j] * X[j][k]
			row[k] = acc / A[i][i]
		X[i] = row
	return X


static func percentile(values: PackedFloat32Array, p: float) -> float:
	if values.is_empty():
		return 0.0
	var v := values.duplicate()
	v.sort()
	var idx := clampi(int(round(p * float(v.size() - 1))), 0, v.size() - 1)
	return v[idx]


static func mean(values: PackedFloat32Array) -> float:
	if values.is_empty():
		return 0.0
	var acc := 0.0
	for x in values:
		acc += x
	return acc / float(values.size())
