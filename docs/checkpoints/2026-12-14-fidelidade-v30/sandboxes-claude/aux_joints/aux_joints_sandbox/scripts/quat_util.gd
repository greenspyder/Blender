extends RefCounted
## Utilidades de quaternion usadas pelos drivers. Sem estado.


## Decomposição swing-twist em torno de `axis` (unitário, espaço local): q = swing * twist.
## Retorna [swing, twist]. Twist degenerado (rotação de 180° pura de swing) vira identidade.
static func swing_twist(q: Quaternion, axis: Vector3) -> Array:
	var v := Vector3(q.x, q.y, q.z)
	var p := axis * v.dot(axis)
	var tw := Quaternion(p.x, p.y, p.z, q.w)
	var n := tw.length()
	if n < 1e-9:
		tw = Quaternion.IDENTITY
	else:
		tw = Quaternion(tw.x / n, tw.y / n, tw.z / n, tw.w / n)
	var sw := q * tw.inverse()
	return [sw, tw]


## Ângulo (rad) de um twist puro em torno de `axis`, em (-PI, PI].
## Armadilha: acima de 180° o valor "vira" para o outro lado (flip) — inevitável com 1 quaternion.
static func twist_angle(tw: Quaternion, axis: Vector3) -> float:
	var a := 2.0 * atan2(Vector3(tw.x, tw.y, tw.z).dot(axis), tw.w)
	if a > PI and a - PI < 1e-4:
		a = PI  # float32: w<0 por ~1e-7 em exatamente 180 graus nao e flip genuino
	elif a > PI:
		a -= TAU
	if a <= -PI:
		a += TAU
	return a


## slerp(IDENTITY, q, f) pelo caminho curto, via eixo-ângulo (estável para f fora de [0,1]).
static func power_identity(q: Quaternion, f: float) -> Quaternion:
	if q.w < 0.0:
		q = Quaternion(-q.x, -q.y, -q.z, -q.w)
	var ang := 2.0 * acos(clampf(q.w, -1.0, 1.0))
	if ang < 1e-9:
		return Quaternion.IDENTITY
	var axis := Vector3(q.x, q.y, q.z) / sin(ang * 0.5)
	return Quaternion(axis.normalized(), ang * f)


## Interpolação linear por partes com extremos fixos (igual a numpy.interp).
static func interp(keys: PackedFloat64Array, vals: PackedFloat64Array, x: float) -> float:
	var n := keys.size()
	if n == 0:
		return 0.0
	if x <= keys[0]:
		return vals[0]
	if x >= keys[n - 1]:
		return vals[n - 1]
	for i in range(1, n):
		if x <= keys[i]:
			var t := (x - keys[i - 1]) / (keys[i] - keys[i - 1])
			return lerpf(vals[i - 1], vals[i], t)
	return vals[n - 1]


## Escala só nos dois eixos perpendiculares ao eixo do osso (escala "radial").
static func radial_scale(axis: Vector3, s: float) -> Vector3:
	var a := axis.abs()
	if a.x >= a.y and a.x >= a.z:
		return Vector3(1.0, s, s)
	if a.y >= a.z:
		return Vector3(s, 1.0, s)
	return Vector3(s, s, 1.0)
