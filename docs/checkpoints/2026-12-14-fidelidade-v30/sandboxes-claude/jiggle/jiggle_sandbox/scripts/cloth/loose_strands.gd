class_name LooseStrands
extends MeshInstance3D
## Elementos SOLTOS da roupa (franja/barra): são os únicos que balançam sozinhos.
##
## Verlet + restrição de distância (PBD, filho se move, raiz é "pesada") +
## restrição de distância máxima até a pose skinnada (o "max distance" dos
## sistemas de cloth de motores comerciais: 0 = colado, >0 = solto) +
## colisores proxy (elipsoide da massa no espaço do osso + plano do tronco),
## como os colisores próprios do SpringBoneSimulator3D/VRM, sem PhysicsServer.

const GRAVITY := Vector3(0.0, -9.81, 0.0)

@export var segment_length: float = 0.014
@export var segments: int = 4
@export var damping: float = 0.06
@export var iterations: int = 3
@export var max_distance: float = 0.03
@export var width: float = 0.006

var driver: JiggleBoneDriver
var jiggle_index: int = 0
var jiggle_bone: int = 0
var parent_bone: int = 0
var shape: Vector4 = Vector4.ONE
var thickness: float = 0.003
var strand_count: int = 0

var _rest_skel := PackedVector3Array()   # (segments+1) por fio, espaço do esqueleto
var _root_w := PackedFloat32Array()
var _p := PackedVector3Array()
var _pp := PackedVector3Array()
var _imesh := ImmediateMesh.new()
var _material := StandardMaterial3D.new()


func setup(p_driver: JiggleBoneDriver, p_jiggle_index: int, roots_local: PackedVector3Array, root_weights: PackedFloat32Array, p_shape: Vector4, p_thickness: float, color: Color) -> void:
	driver = p_driver
	jiggle_index = p_jiggle_index
	jiggle_bone = driver.bone_ids[p_jiggle_index]
	parent_bone = driver.skeleton.get_bone_parent(jiggle_bone)
	shape = p_shape
	thickness = p_thickness
	strand_count = roots_local.size()
	_root_w = root_weights
	var jr := driver.skeleton.get_bone_global_rest(jiggle_bone)
	var down_local := jr.basis.inverse() * Vector3.DOWN
	_rest_skel = PackedVector3Array()
	for s in strand_count:
		for k in segments + 1:
			_rest_skel.append(jr * (roots_local[s] + down_local * segment_length * float(k)))
	top_level = true
	global_transform = Transform3D.IDENTITY
	mesh = _imesh
	_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	_material.albedo_color = color
	extra_cull_margin = 4.0
	reset()


func stride() -> int:
	return segments + 1


func positions() -> PackedVector3Array:
	return _p


func _targets() -> PackedVector3Array:
	var mj := CpuSkinning.skin_matrix(driver, jiggle_bone)
	var mp := CpuSkinning.skin_matrix(driver, parent_bone)
	var out := PackedVector3Array()
	out.resize(_rest_skel.size())
	var st := stride()
	for s in strand_count:
		var w := _root_w[s]
		for k in st:
			var r := _rest_skel[s * st + k]
			out[s * st + k] = (mj * r) * w + (mp * r) * (1.0 - w)
	return out


func reset() -> void:
	_p = _targets()
	_pp = _p.duplicate()
	_rebuild_mesh()


func step(dt: float, substeps: int) -> void:
	var h := dt / float(substeps)
	var target := _targets()
	var jworld := driver.bone_global(jiggle_bone)
	var aworld := driver.anchors[jiggle_index]
	var ji := jworld.affine_inverse()
	var ai := aworld.affine_inverse()
	var infl := thickness + 0.002
	var st := stride()
	for _sub in substeps:
		for i in _p.size():
			var vel := (_p[i] - _pp[i]) * (1.0 - damping)
			_pp[i] = _p[i]
			_p[i] = _p[i] + vel + GRAVITY * h * h
		_pin_roots(target)
		for _it in iterations:
			for s in strand_count:
				for k in range(1, st):
					var i := s * st + k
					var d := _p[i] - _p[i - 1]
					var ln := maxf(d.length(), 1e-9)
					_p[i] = _p[i] - d * ((ln - segment_length) / ln)
			for i in _p.size():
				var d := _p[i] - target[i]
				var ln := d.length()
				if ln > max_distance:
					_p[i] = target[i] + d / ln * max_distance
			_pin_roots(target)
			for i in _p.size():
				var q := ji * _p[i]
				var e := Vector3(q.x / (shape.x + infl), q.y / (shape.y + infl), (q.z - shape.w) / (shape.z + infl))
				var en := e.length()
				if en < 1.0:
					e = e / maxf(en, 1e-9)
					_p[i] = jworld * Vector3(e.x * (shape.x + infl), e.y * (shape.y + infl), e.z * (shape.z + infl) + shape.w)
				var a := ai * _p[i]
				a.z = maxf(a.z, thickness)
				_p[i] = aworld * a
			_pin_roots(target)
	_rebuild_mesh()


func _pin_roots(target: PackedVector3Array) -> void:
	var st := stride()
	for s in strand_count:
		_p[s * st] = target[s * st]


func _rebuild_mesh() -> void:
	_imesh.clear_surfaces()
	if strand_count == 0 or driver == null:
		return
	var a := driver.anchors[jiggle_index]
	var side := a.basis.x.normalized() * (width * 0.5)
	var nrm := a.basis.z.normalized()
	var st := stride()
	_imesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES, _material)
	for s in strand_count:
		for k in range(1, st):
			var p0 := _p[s * st + k - 1]
			var p1 := _p[s * st + k]
			_imesh.surface_set_normal(nrm)
			_imesh.surface_add_vertex(p0 - side)
			_imesh.surface_add_vertex(p0 + side)
			_imesh.surface_add_vertex(p1 - side)
			_imesh.surface_add_vertex(p0 + side)
			_imesh.surface_add_vertex(p1 + side)
			_imesh.surface_add_vertex(p1 - side)
	_imesh.surface_end()
