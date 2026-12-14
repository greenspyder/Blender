class_name CpuSkinning
extends RefCounted
## Réplica em CPU do skinning linear (LBS) que a GPU faz, mais testes de
## interpenetração. Usado só no modo de medição (custo NÃO contado no orçamento).


## Matriz de skin (mundo) de um osso: pose global atual * inversa do repouso global.
static func skin_matrix(driver: JiggleBoneDriver, bone: int) -> Transform3D:
	return driver.bone_global(bone) * driver.skeleton.get_bone_global_rest(bone).affine_inverse()


static func skin(rest: PackedVector3Array, weights: PackedFloat32Array, mj: Transform3D, mp: Transform3D) -> PackedVector3Array:
	var out := PackedVector3Array()
	out.resize(rest.size())
	for i in rest.size():
		var p := rest[i]
		var w := weights[i]
		out[i] = (mj * p) * w + (mp * p) * (1.0 - w)
	return out


## Normais por vértice (soma das normais de face), soldando costura e polos.
## Winding Godot (a,b,c): normal externa = (p2 - p0) x (p1 - p0).
static func vertex_normals(p: PackedVector3Array, indices: PackedInt32Array, rings: int, segs: int, weld_south_pole: bool) -> PackedVector3Array:
	var n := PackedVector3Array()
	n.resize(p.size())
	for t in range(0, indices.size(), 3):
		var i0 := indices[t]
		var i1 := indices[t + 1]
		var i2 := indices[t + 2]
		var fn := (p[i2] - p[i0]).cross(p[i1] - p[i0])
		n[i0] = n[i0] + fn
		n[i1] = n[i1] + fn
		n[i2] = n[i2] + fn
	var w := segs + 1
	for r in rings + 1:
		var a := r * w
		var b := a + segs
		var s := n[a] + n[b]
		n[a] = s
		n[b] = s
	_weld_ring(n, 0, w)
	if weld_south_pole:
		_weld_ring(n, rings, w)
	for i in n.size():
		n[i] = n[i].normalized()
	return n


static func _weld_ring(n: PackedVector3Array, ring: int, w: int) -> void:
	var s := Vector3.ZERO
	for j in w:
		s += n[ring * w + j]
	for j in w:
		n[ring * w + j] = s


## Para cada vértice (anel r, segmento s) de uma grade, lista (2*radius+1)^2
## vizinhos candidatos na grade destino (anel limitado a 0..dst_max_ring).
static func grid_neighbourhood(src_rings: PackedInt32Array, segs: int, dst_max_ring: int, radius: int) -> PackedInt32Array:
	var out := PackedInt32Array()
	var w := segs + 1
	for r in src_rings:
		for s in segs + 1:
			for dr in range(-radius, radius + 1):
				var rr := clampi(r + dr, 0, dst_max_ring)
				for ds in range(-radius, radius + 1):
					var ss := posmod(s + ds, segs)
					out.append(rr * w + ss)
	return out


## Distância com sinal do ponto à superfície (P, N) usando o vértice mais próximo
## entre `count` candidatos a partir de `offset`. Negativo = dentro.
static func signed_distance(point: Vector3, p: PackedVector3Array, n: PackedVector3Array, candidates: PackedInt32Array, offset: int, count: int) -> float:
	var best := INF
	var bi := candidates[offset]
	for k in count:
		var idx := candidates[offset + k]
		var d2 := point.distance_squared_to(p[idx])
		if d2 < best:
			best = d2
			bi = idx
	return (point - p[bi]).dot(n[bi])


## Mesma coisa, contra todos os vértices.
static func signed_distance_all(point: Vector3, p: PackedVector3Array, n: PackedVector3Array) -> float:
	var best := INF
	var bi := 0
	for i in p.size():
		var d2 := point.distance_squared_to(p[i])
		if d2 < best:
			best = d2
			bi = i
	return (point - p[bi]).dot(n[bi])


## Teste rápido contra um elipsoide analítico no espaço de um osso (proxy).
static func inside_ellipsoid(point: Vector3, bone_world: Transform3D, shape: Vector4, inflate: float) -> bool:
	var q := bone_world.affine_inverse() * point
	var e := Vector3(q.x / (shape.x + inflate), q.y / (shape.y + inflate), (q.z - shape.w) / (shape.z + inflate))
	return e.length_squared() < 1.0
