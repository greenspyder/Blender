## Corpo articulado procedural simples: cadeia Verlet/PBD com raiz cinemática.
## A raiz é o que o jogador move (relação entre corpos); os ângulos das juntas são
## o que o corpo faz consigo mesmo (ritmo próprio) — o jogador não toca nas juntas.
extends RefCounted

var n: int = 6
var seg: float = 26.0
var base_dir: Vector2 = Vector2.DOWN
var radius: float = 11.0
var pts: PackedVector2Array = PackedVector2Array()
var prev: PackedVector2Array = PackedVector2Array()


func _init(root: Vector2, p_n: int, p_seg: float, p_dir: Vector2) -> void:
	n = p_n
	seg = p_seg
	base_dir = p_dir.normalized()
	pts.resize(n + 1)
	prev.resize(n + 1)
	for i in range(n + 1):
		pts[i] = root + base_dir * (seg * float(i))
		prev[i] = pts[i]


## angles: ângulo de repouso de cada junta relativo ao elo pai (n valores).
## firmness_rate (1/s): quão forte o corpo segura a própria pose.
func step(root: Vector2, dt: float, angles: Array, firmness_rate: float, gravity: Vector2, other) -> void:
	pts[0] = root
	prev[0] = root
	var g: Vector2 = gravity * (dt * dt)
	for i in range(1, n + 1):
		var vel: Vector2 = (pts[i] - prev[i]) * 0.985
		prev[i] = pts[i]
		pts[i] = pts[i] + vel + g
	var k: float = 1.0 - exp(-firmness_rate * dt)
	var parent_dir: Vector2 = base_dir
	for i in range(1, n + 1):
		var dir: Vector2 = parent_dir.rotated(float(angles[i - 1]))
		var desired: Vector2 = pts[i - 1] + dir * seg
		pts[i] = pts[i].lerp(desired, k)
		var link: Vector2 = pts[i] - pts[i - 1]
		if link.length_squared() > 1e-12:
			parent_dir = link.normalized()
		else:
			parent_dir = dir
	for _it in range(4):
		for i in range(1, n + 1):
			var dvec: Vector2 = pts[i] - pts[i - 1]
			var l: float = dvec.length()
			if l < 1e-6:
				continue
			var corr: Vector2 = dvec * (1.0 - seg / l)
			if i == 1:
				pts[i] = pts[i] - corr
			else:
				pts[i - 1] = pts[i - 1] + corr * 0.5
				pts[i] = pts[i] - corr * 0.5
	if other != null:
		var rr: float = radius + float(other.radius)
		for i in range(1, n + 1):
			for j in range(int(other.n) + 1):
				var q: Vector2 = other.pts[j]
				var dv: Vector2 = pts[i] - q
				var dist: float = dv.length()
				if dist < rr and dist > 1e-6:
					pts[i] = q + dv / dist * rr


func tip() -> Vector2:
	return pts[n]
