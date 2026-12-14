extends RefCounted
## Grade uniforme para consulta EXATA de ponto mais próximo (triângulos ou pontos).
## Para após a casca r se a melhor distância <= r*cell (garantia de exatidão).

static func closest_bary(p: Vector3, a: Vector3, b: Vector3, c: Vector3) -> Vector3:
	# Ericson, Real-Time Collision Detection, 5.1.5
	var ab := b - a
	var ac := c - a
	var ap := p - a
	var d1 := ab.dot(ap)
	var d2 := ac.dot(ap)
	if d1 <= 0.0 and d2 <= 0.0:
		return Vector3(1, 0, 0)
	var bp := p - b
	var d3 := ab.dot(bp)
	var d4 := ac.dot(bp)
	if d3 >= 0.0 and d4 <= d3:
		return Vector3(0, 1, 0)
	var vc := d1 * d4 - d3 * d2
	if vc <= 0.0 and d1 >= 0.0 and d3 <= 0.0:
		var v := d1 / (d1 - d3)
		return Vector3(1.0 - v, v, 0)
	var cp := p - c
	var d5 := ab.dot(cp)
	var d6 := ac.dot(cp)
	if d6 >= 0.0 and d5 <= d6:
		return Vector3(0, 0, 1)
	var vb := d5 * d2 - d1 * d6
	if vb <= 0.0 and d2 >= 0.0 and d6 <= 0.0:
		var w := d2 / (d2 - d6)
		return Vector3(1.0 - w, 0, w)
	var va := d3 * d6 - d5 * d4
	if va <= 0.0 and (d4 - d3) >= 0.0 and (d5 - d6) >= 0.0:
		var w := (d4 - d3) / ((d4 - d3) + (d5 - d6))
		return Vector3(0, 1.0 - w, w)
	var den := 1.0 / (va + vb + vc)
	var v2 := vb * den
	var w2 := vc * den
	return Vector3(1.0 - v2 - w2, v2, w2)



var cell := 0.03
var cells := {}
var pos: PackedVector3Array
var tris: PackedInt32Array
var tpart: PackedInt32Array
var stamp := PackedInt32Array()
var qid := 0
var points_mode := false

func _key(p: Vector3) -> Vector3i:
	return Vector3i(floori(p.x / cell), floori(p.y / cell), floori(p.z / cell))

func build_tris(mesh: Dictionary, cell_size: float) -> void:
	cell = cell_size
	pos = mesh["pos"]
	tris = mesh["tris"]
	var part: PackedInt32Array = mesh["part"]
	var nt := tris.size() / 3
	tpart.resize(nt)
	stamp.resize(nt)
	stamp.fill(-1)
	for t in nt:
		var a := pos[tris[3 * t]]
		var b := pos[tris[3 * t + 1]]
		var c := pos[tris[3 * t + 2]]
		tpart[t] = part[tris[3 * t]]
		var lo := _key(Vector3(minf(a.x, minf(b.x, c.x)), minf(a.y, minf(b.y, c.y)), minf(a.z, minf(b.z, c.z))))
		var hi := _key(Vector3(maxf(a.x, maxf(b.x, c.x)), maxf(a.y, maxf(b.y, c.y)), maxf(a.z, maxf(b.z, c.z))))
		for x in range(lo.x, hi.x + 1):
			for y in range(lo.y, hi.y + 1):
				for z in range(lo.z, hi.z + 1):
					var k := Vector3i(x, y, z)
					if not cells.has(k):
						cells[k] = PackedInt32Array()
					var arr: PackedInt32Array = cells[k]
					arr.append(t)
					cells[k] = arr

func build_points(mesh: Dictionary, cell_size: float) -> void:
	points_mode = true
	cell = cell_size
	pos = mesh["pos"]
	stamp.resize(pos.size())
	stamp.fill(-1)
	for i in pos.size():
		var k := _key(pos[i])
		if not cells.has(k):
			cells[k] = PackedInt32Array()
		var arr: PackedInt32Array = cells[k]
		arr.append(i)
		cells[k] = arr

## Retorna [indice, bary(Vector3), distancia]. part_filter < 0 = sem filtro.
func closest(p: Vector3, part_filter: int = -1) -> Array:
	qid += 1
	var c := _key(p)
	var best := INF
	var best_i := -1
	var best_bary := Vector3.ZERO
	for r in range(0, 400):
		for dx in range(-r, r + 1):
			for dy in range(-r, r + 1):
				for dz in range(-r, r + 1):
					if maxi(absi(dx), maxi(absi(dy), absi(dz))) != r:
						continue
					var k := Vector3i(c.x + dx, c.y + dy, c.z + dz)
					if not cells.has(k):
						continue
					var arr: PackedInt32Array = cells[k]
					for idx in arr:
						if stamp[idx] == qid:
							continue
						stamp[idx] = qid
						if points_mode:
							var dpt := p.distance_to(pos[idx])
							if dpt < best:
								best = dpt
								best_i = idx
						else:
							if part_filter >= 0 and tpart[idx] != part_filter:
								continue
							var a := pos[tris[3 * idx]]
							var b := pos[tris[3 * idx + 1]]
							var cc := pos[tris[3 * idx + 2]]
							var bc := closest_bary(p, a, b, cc)
							var q := a * bc.x + b * bc.y + cc * bc.z
							var dd := p.distance_to(q)
							if dd < best:
								best = dd
								best_i = idx
								best_bary = bc
		if best_i >= 0 and best <= r * cell:
			break
	return [best_i, best_bary, best]



## Möller–Trumbore: o segmento p0→p1 cruza o triângulo (a,b,c)? (0 < t < 1)
static func seg_tri(p0: Vector3, p1: Vector3, a: Vector3, b: Vector3, c: Vector3) -> bool:
	var d := p1 - p0
	var e1 := b - a
	var e2 := c - a
	var h := d.cross(e2)
	var det := e1.dot(h)
	if absf(det) <= 1e-12:
		return false
	var f := 1.0 / det
	var s := p0 - a
	var u := f * s.dot(h)
	if u < 0.0 or u > 1.0:
		return false
	var q := s.cross(e1)
	var v := f * d.dot(q)
	if v < 0.0 or u + v > 1.0:
		return false
	var t := f * e2.dot(q)
	return t > 0.0 and t < 1.0


## O segmento cruza algum triângulo da malha? Amostra a cada meia célula e testa a
## vizinhança 3x3x3 de cada amostra (cobre exatamente todo ponto do segmento).
func segment_hits(p0: Vector3, p1: Vector3) -> bool:
	qid += 1
	var L := p0.distance_to(p1)
	var n := maxi(1, int(ceil(L / (cell * 0.5))))
	var seen := {}
	for k in n + 1:
		var c := _key(p0.lerp(p1, float(k) / n))
		for dx in range(-1, 2):
			for dy in range(-1, 2):
				for dz in range(-1, 2):
					var key := Vector3i(c.x + dx, c.y + dy, c.z + dz)
					if seen.has(key) or not cells.has(key):
						continue
					seen[key] = true
					var arr: PackedInt32Array = cells[key]
					for idx in arr:
						if stamp[idx] == qid:
							continue
						stamp[idx] = qid
						if seg_tri(p0, p1, pos[tris[3 * idx]], pos[tris[3 * idx + 1]], pos[tris[3 * idx + 2]]):
							return true
	return false
