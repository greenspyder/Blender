class_name SkinMeshBuilder
extends RefCounted
## Gera, de forma procedural, malhas skinnadas (pesos por vértice) para:
##   - a massa macia (elipsoide em grade anéis x segmentos),
##   - a camada de roupa justa (MESMA topologia da massa, deslocada pela espessura
##     ao longo da normal, com os MESMOS pesos) + uma faixa que continua sobre o tronco,
##   - caixas do tronco (peso 1 num osso).
##
## Por que a mesma topologia e os mesmos pesos: roupa justa que segue o corpo é,
## na prática, uma cópia da pele empurrada para fora — assim os dois deformam com
## as mesmas matrizes e a distância entre eles só muda pelo efeito do blend
## (medido; ver README). Só os elementos soltos são simulados (LooseStrands).
##
## Convenção de winding: Godot usa sentido horário para faces frontais, por isso
## os triângulos são (a, b, c) / (b, d, c) com a grade crescendo do polo para a base.

const RINGS := 16
const SEGS := 24
## A roupa cobre os anéis 0..SHELL_RINGS (do ápice até o plano do tronco).
const SHELL_RINGS := 11
const BAND_RINGS := 3
const BAND_STEP := 0.2


## shape = Vector4(rx, ry, rz, c); c = deslocamento do centro ao longo de +Z do osso.
static func ellipsoid_point(shape: Vector4, ring: int, seg: int) -> Vector3:
	var th := PI * float(ring) / float(RINGS)
	var ph := TAU * float(seg) / float(SEGS)
	return Vector3(shape.x * sin(th) * cos(ph), shape.y * sin(th) * sin(ph), shape.w + shape.z * cos(th))


static func ellipsoid_normal(shape: Vector4, p: Vector3) -> Vector3:
	var n := Vector3(p.x / (shape.x * shape.x), p.y / (shape.y * shape.y), (p.z - shape.w) / (shape.z * shape.z))
	return n.normalized()


## Peso do osso de jiggle: 0 na base (presa ao tronco), 1 da metade para cima.
static func mass_weight(shape: Vector4, z_local: float) -> float:
	return smoothstep(0.0, shape.w + 0.25 * shape.z, z_local)


static func grid_indices(rings: int, segs: int) -> PackedInt32Array:
	var idx := PackedInt32Array()
	var w := segs + 1
	for i in rings:
		for j in segs:
			var a := i * w + j
			var b := a + 1
			var c := a + w
			var d := c + 1
			idx.append(a)
			idx.append(b)
			idx.append(c)
			idx.append(b)
			idx.append(d)
			idx.append(c)
	return idx


## Massa: devolve a malha e os dados de CPU usados pelas métricas.
static func build_mass(shape: Vector4, jiggle_bone: int, parent_bone: int, bone_global_rest: Transform3D) -> Dictionary:
	var local := PackedVector3Array()
	var rest := PackedVector3Array()
	var normals := PackedVector3Array()
	var weights := PackedFloat32Array()
	for i in RINGS + 1:
		for j in SEGS + 1:
			var p := ellipsoid_point(shape, i, j)
			local.append(p)
			rest.append(bone_global_rest * p)
			normals.append((bone_global_rest.basis * ellipsoid_normal(shape, p)).normalized())
			weights.append(mass_weight(shape, p.z))
	var indices := grid_indices(RINGS, SEGS)
	var mesh := _skinned_mesh(rest, normals, weights, indices, jiggle_bone, parent_bone)
	return {"mesh": mesh, "rest": rest, "local": local, "weights": weights, "indices": indices}


## Roupa justa sobre uma massa: casca (anéis 0..SHELL_RINGS) + faixa sobre o tronco.
static func build_cloth(shape: Vector4, jiggle_bone: int, parent_bone: int, bone_global_rest: Transform3D, thickness: float) -> Dictionary:
	var local := PackedVector3Array()
	var rest := PackedVector3Array()
	var normals := PackedVector3Array()
	var weights := PackedFloat32Array()
	for i in SHELL_RINGS + 1:
		for j in SEGS + 1:
			var p := ellipsoid_point(shape, i, j)
			var n := ellipsoid_normal(shape, p)
			var q := p + n * thickness
			local.append(q)
			rest.append(bone_global_rest * q)
			normals.append((bone_global_rest.basis * n).normalized())
			weights.append(mass_weight(shape, p.z))
	var shell_count := local.size()
	var thb := PI * float(SHELL_RINGS) / float(RINGS)
	var up := (bone_global_rest.basis * Vector3(0.0, 0.0, 1.0)).normalized()
	for r in range(1, BAND_RINGS + 1):
		var f := 1.0 + BAND_STEP * float(r)
		for j in SEGS + 1:
			var ph := TAU * float(j) / float(SEGS)
			var q := Vector3(shape.x * sin(thb) * cos(ph) * f, shape.y * sin(thb) * sin(ph) * f, thickness)
			local.append(q)
			rest.append(bone_global_rest * q)
			normals.append(up)
			weights.append(0.0)
	var indices := grid_indices(SHELL_RINGS + BAND_RINGS, SEGS)
	var mesh := _skinned_mesh(rest, normals, weights, indices, jiggle_bone, parent_bone)
	return {"mesh": mesh, "rest": rest, "local": local, "weights": weights, "indices": indices, "shell_count": shell_count}


## Caixa do tronco, rígida num osso. center_skel = centro em espaço do esqueleto.
static func build_box(half_extents: Vector3, center_skel: Vector3, bone: int) -> ArrayMesh:
	var box := BoxMesh.new()
	box.size = half_extents * 2.0
	var arrays := box.get_mesh_arrays()
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	for i in verts.size():
		verts[i] = verts[i] + center_skel
	arrays[Mesh.ARRAY_VERTEX] = verts
	var bones := PackedInt32Array()
	var wts := PackedFloat32Array()
	for i in verts.size():
		bones.append_array(PackedInt32Array([bone, 0, 0, 0]))
		wts.append_array(PackedFloat32Array([1.0, 0.0, 0.0, 0.0]))
	arrays[Mesh.ARRAY_BONES] = bones
	arrays[Mesh.ARRAY_WEIGHTS] = wts
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


## Um bind por osso, na ordem dos ossos: índice de bind == índice do osso.
static func make_skin(skeleton: Skeleton3D) -> Skin:
	var skin := Skin.new()
	for i in skeleton.get_bone_count():
		skin.add_bind(i, skeleton.get_bone_global_rest(i).affine_inverse())
	return skin


static func _skinned_mesh(rest: PackedVector3Array, normals: PackedVector3Array, weights: PackedFloat32Array, indices: PackedInt32Array, jiggle_bone: int, parent_bone: int) -> ArrayMesh:
	var bones := PackedInt32Array()
	var wts := PackedFloat32Array()
	for i in rest.size():
		var w := weights[i]
		bones.append_array(PackedInt32Array([jiggle_bone, parent_bone, 0, 0]))
		wts.append_array(PackedFloat32Array([w, 1.0 - w, 0.0, 0.0]))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = rest
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_BONES] = bones
	arrays[Mesh.ARRAY_WEIGHTS] = wts
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh
