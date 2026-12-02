extends RefCounted
## Fundação facial da BUBUROSTO, aplicada no import depois dos morphs esparsos.
## A mandíbula é um deslocamento contínuo; dentes, língua e cavidade acompanham o mesmo canal.

const CHIN_DROP := 0.011
const CHIN_BACK := 0.0032
const LIP_ROLL := 0.0054
const LIP_BACK := 0.0016
const UPPER_LIFT := 0.0056
const UPPER_FORWARD := 0.0010

const ENAMEL := Color(0.83, 0.78, 0.72)
const GUM := Color(0.78, 0.48, 0.50)
const TONGUE := Color(0.80, 0.46, 0.50)
const TONGUE_BACK := Color(0.62, 0.32, 0.38)
const CAVITY := Color(0.29, 0.12, 0.14)
const THROAT := Color(0.12, 0.045, 0.055)

class Bag extends RefCounted:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var c := PackedColorArray()
	var b := PackedInt32Array()
	var w := PackedFloat32Array()
	var i := PackedInt32Array()
	var f := PackedFloat32Array()
	var head := 0
	var arrays: Array = []
	var follow := PackedFloat32Array()
	var vertices := 0

static func apply(face: MeshInstance3D) -> void:
	var source := face.mesh as ArrayMesh
	if source == null or source.get_blend_shape_count() < 1:
		return
	var open_i := -1
	var ah_i := -1
	var names := PackedStringArray()
	for i in source.get_blend_shape_count():
		var label := source.get_blend_shape_name(i)
		names.append(label)
		if label == "Mouth_Open01":
			open_i = i
		elif label == "Mouth_A01":
			ah_i = i
	if open_i < 0 or ah_i < 0:
		push_error("BUBUROSTO oral: Mouth_Open01 ou Mouth_A01 ausente")
		return
	var base_arrays: Array = source.surface_get_arrays(0)
	var base: PackedVector3Array = base_arrays[Mesh.ARRAY_VERTEX]
	var shapes: Array = source.surface_get_blend_shape_arrays(0)
	var authored: PackedVector3Array = shapes[ah_i][Mesh.ARRAY_VERTEX]
	var count := base.size()
	var delta_y := PackedFloat32Array()
	delta_y.resize(count)
	var ref := 0
	var ref_drop := 0.0
	for i in count:
		delta_y[i] = authored[i].y - base[i].y
		var point: Vector3 = base[i]
		if absf(point.x) < 0.003 and point.z > 0.064 and point.y > 1.372 and point.y < 1.388 and delta_y[i] < ref_drop:
			ref = i
			ref_drop = delta_y[i]
	var jaw := PackedVector3Array()
	jaw.resize(count)
	var weight := PackedFloat32Array()
	weight.resize(count)
	for i in count:
		var point: Vector3 = base[i]
		var mandible := _mandible(point, delta_y[i])
		weight[i] = mandible
		jaw[i] = _posed(point, delta_y[i], mandible)
	shapes[open_i][Mesh.ARRAY_VERTEX] = jaw
	var ah_fixed := authored.duplicate()
	for i in count:
		ah_fixed[i] = authored[i].lerp(jaw[i], weight[i])
	shapes[ah_i][Mesh.ARRAY_VERTEX] = ah_fixed
	var full_drop: float = base[ref].y - jaw[ref].y
	if full_drop < 0.008:
		push_error("BUBUROSTO oral: abertura da mandíbula ficou curta")
		return
	var oral := _build_oral(_head_bone(face))
	var oral_shapes: Array = []
	for s in names.size():
		var block: PackedVector3Array = shapes[s][Mesh.ARRAY_VERTEX]
		var scale := clampf((base[ref].y - block[ref].y) / full_drop, 0.0, 1.35)
		oral_shapes.append(_oral_shape(oral, scale))
	var mesh := ArrayMesh.new()
	mesh.blend_shape_mode = Mesh.BLEND_SHAPE_MODE_NORMALIZED
	for label in names:
		mesh.add_blend_shape(label)
	var flags: int = preload("res://cloth/garment_profile.gd").skin_and_attribute_flags(source, 0)
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, base_arrays, shapes, {}, flags)
	mesh.surface_set_material(0, source.surface_get_material(0))
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, oral.arrays, oral_shapes)
	mesh.surface_set_material(1, _oral_material())
	face.mesh = mesh
	print("BUBUROSTO oral ref ", ref, " queda_labio_mm ", snappedf((jaw[ref].y - base[ref].y) * 1000.0, 0.1), " verts_boca ", oral.vertices, " osso ", oral.head)

static func _head_bone(face: MeshInstance3D) -> int:
	if face.skin == null:
		return 0
	for i in face.skin.get_bind_count():
		if face.skin.get_bind_name(i) == "Bip001_Head":
			return i
	return 0

static func _mandible(point: Vector3, a01_dy: float) -> float:
	var chin := smoothstep(1.398, 1.370, point.y)
	chin *= smoothstep(0.072, 0.034, absf(point.x))
	chin *= smoothstep(-0.012, 0.016, point.z)
	var lip := clampf(-a01_dy / 0.006, 0.0, 1.0)
	if a01_dy > 0.0015:
		chin *= 0.15
		lip = 0.0
	var weight := clampf(maxf(chin, lip), 0.0, 1.0)
	# A costura com o pescoço fica. O queixo da frente desce.
	var seam := smoothstep(0.050, 0.028, point.z) * smoothstep(1.372, 1.350, point.y)
	return clampf(weight * (1.0 - 0.9 * seam), 0.0, 1.0)

static func _upper(point: Vector3, a01_dy: float) -> float:
	if a01_dy < -0.0015:
		return 0.0
	var authored := clampf(a01_dy / 0.0052, 0.0, 1.0)
	var band := smoothstep(0.020, 0.003, point.y - 1.383)
	band *= smoothstep(-0.007, 0.001, point.y - 1.383)
	band *= smoothstep(0.052, 0.067, point.z)
	band *= 1.0 - smoothstep(0.010, 0.030, absf(point.x))
	return clampf(maxf(authored, band * 0.85), 0.0, 1.0)

static func _posed(point: Vector3, a01_dy: float, mandible: float) -> Vector3:
	var roll := mandible * smoothstep(0.055, 0.068, point.z) * smoothstep(1.393, 1.373, point.y)
	var upper := _upper(point, a01_dy)
	var spread := 0.0
	if absf(point.x) > 0.005:
		spread = signf(point.x) * 0.001 * mandible * smoothstep(0.005, 0.016, absf(point.x)) * (1.0 - smoothstep(0.024, 0.040, absf(point.x)))
	return Vector3(
		point.x + spread,
		point.y - CHIN_DROP * mandible - LIP_ROLL * roll + UPPER_LIFT * upper,
		point.z - CHIN_BACK * mandible - LIP_BACK * roll + UPPER_FORWARD * upper)

static func _oral_material() -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.albedo_color = Color.WHITE
	material.roughness = 0.72
	material.metallic = 0.0
	material.metallic_specular = 0.06
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED
	return material

static func _build_oral(head: int) -> Bag:
	var bag := Bag.new()
	bag.head = head
	_teeth(bag)
	_tongue(bag)
	_cavity(bag)
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = bag.v
	arrays[Mesh.ARRAY_NORMAL] = bag.n
	arrays[Mesh.ARRAY_COLOR] = bag.c
	arrays[Mesh.ARRAY_BONES] = bag.b
	arrays[Mesh.ARRAY_WEIGHTS] = bag.w
	arrays[Mesh.ARRAY_INDEX] = bag.i
	bag.arrays = arrays
	bag.follow = bag.f
	bag.vertices = bag.v.size()
	return bag

static func _oral_shape(oral: Bag, scale: float) -> Array:
	var rest: PackedVector3Array = oral.arrays[Mesh.ARRAY_VERTEX]
	var posed := PackedVector3Array()
	posed.resize(rest.size())
	var shift := Vector3(0.0, -CHIN_DROP, -CHIN_BACK) * scale
	for i in rest.size():
		posed[i] = rest[i] + shift * oral.follow[i]
	var shape: Array = []
	shape.resize(Mesh.ARRAY_MAX)
	shape[Mesh.ARRAY_VERTEX] = posed
	shape[Mesh.ARRAY_NORMAL] = oral.arrays[Mesh.ARRAY_NORMAL]
	return shape

static func _quad(bag: Bag, a: Vector3, b: Vector3, c: Vector3, d: Vector3, color: Color, follow_w: float) -> void:
	var normal := (b - a).cross(d - a)
	if normal.length_squared() < 0.0000001:
		normal = Vector3.FORWARD
	else:
		normal = normal.normalized()
	var start := bag.v.size()
	for point in [a, b, c, d]:
		bag.v.append(point)
		bag.n.append(normal)
		bag.c.append(color)
		bag.f.append(follow_w)
		bag.b.append_array([bag.head, 0, 0, 0])
		bag.w.append_array([1.0, 0.0, 0.0, 0.0])
	bag.i.append_array([start, start + 1, start + 2, start, start + 2, start + 3])

static func _box(bag: Bag, center: Vector3, size: Vector3, color: Color, follow_w: float) -> void:
	var h := size * 0.5
	var x0 := center.x - h.x
	var x1 := center.x + h.x
	var y0 := center.y - h.y
	var y1 := center.y + h.y
	var z0 := center.z - h.z
	var z1 := center.z + h.z
	var shade := color.lerp(Color(0.72, 0.68, 0.64), 0.18)
	_quad(bag, Vector3(x0, y0, z1), Vector3(x1, y0, z1), Vector3(x1, y1, z1), Vector3(x0, y1, z1), color, follow_w)
	_quad(bag, Vector3(x1, y0, z0), Vector3(x0, y0, z0), Vector3(x0, y1, z0), Vector3(x1, y1, z0), shade, follow_w)
	_quad(bag, Vector3(x0, y0, z0), Vector3(x0, y0, z1), Vector3(x0, y1, z1), Vector3(x0, y1, z0), shade, follow_w)
	_quad(bag, Vector3(x1, y0, z1), Vector3(x1, y0, z0), Vector3(x1, y1, z0), Vector3(x1, y1, z1), shade, follow_w)
	_quad(bag, Vector3(x0, y1, z1), Vector3(x1, y1, z1), Vector3(x1, y1, z0), Vector3(x0, y1, z0), color.lerp(Color.WHITE, 0.08), follow_w)
	_quad(bag, Vector3(x0, y0, z0), Vector3(x1, y0, z0), Vector3(x1, y0, z1), Vector3(x0, y0, z1), shade, follow_w)

static func _arch_z(x: float, front: float) -> float:
	return front - x * x * 7.5

static func _teeth(bag: Bag) -> void:
	# A coroa fica logo atrás do lábio fechado e entra no vão quando a boca abre.
	var upper: Array[float] = [-0.0104, -0.0062, -0.00205, 0.00205, 0.0062, 0.0104]
	var upper_w: Array[float] = [0.0035, 0.0037, 0.0042, 0.0042, 0.0037, 0.0035]
	for i in upper.size():
		var x := upper[i]
		_box(bag, Vector3(x, 1.3856, _arch_z(x, 0.0654)), Vector3(upper_w[i], 0.0080, 0.0028), ENAMEL, 0.0)
	_quad(bag, Vector3(-0.013, 1.3902, 0.060), Vector3(0.013, 1.3902, 0.060), Vector3(0.013, 1.3952, 0.054), Vector3(-0.013, 1.3952, 0.054), GUM, 0.0)
	var lower: Array[float] = [-0.0094, -0.0056, -0.0018, 0.0018, 0.0056, 0.0094]
	var lower_w: Array[float] = [0.0032, 0.0034, 0.0038, 0.0038, 0.0034, 0.0032]
	for i in lower.size():
		var x := lower[i]
		_box(bag, Vector3(x, 1.3742, _arch_z(x, 0.0634)), Vector3(lower_w[i], 0.0064, 0.0028), ENAMEL.lerp(Color(0.76, 0.71, 0.66), 0.18), 1.0)
	_quad(bag, Vector3(-0.0115, 1.3710, 0.055), Vector3(0.0115, 1.3710, 0.055), Vector3(0.0115, 1.3734, 0.0615), Vector3(-0.0115, 1.3734, 0.0615), GUM, 1.0)

static func _tongue(bag: Bag) -> void:
	var cols := 7
	var rows := 9
	var ids: Array[int] = []
	for j in rows:
		var along := float(j) / float(rows - 1)
		var wide := 0.0075 + sin(along * PI) * 0.006
		var z := lerpf(0.026, 0.054, along)
		var thick := 0.0016 + sin(along * PI) * 0.0032
		for i in cols:
			var across := float(i) / float(cols - 1)
			var x := lerpf(-wide, wide, across)
			var y := 1.3692 + thick * sin(across * PI)
			var normal := Vector3(lerpf(-0.35, 0.35, across), 0.85, 0.45).normalized()
			ids.append(_push(bag, Vector3(x, y, z), normal, TONGUE_BACK.lerp(TONGUE, along), 0.42))
	for j in rows - 1:
		for i in cols - 1:
			var a := ids[j * cols + i]
			var b := ids[j * cols + i + 1]
			var d := ids[(j + 1) * cols + i]
			var c := ids[(j + 1) * cols + i + 1]
			bag.i.append_array([a, d, c, a, c, b])

static func _cavity(bag: Bag) -> void:
	var x0 := -0.016
	var x1 := 0.016
	var z_back := 0.018
	var z_front := 0.058
	var y_floor := 1.3585
	var y_roof := 1.3975
	_wall(bag, Vector3(x0, y_floor, z_back), Vector3(x1 - x0, 0, 0), Vector3(0, y_roof - y_floor, 0), 4, 4, THROAT, true)
	_arched(bag, Vector3(x0, y_roof, z_back), Vector3(x1 - x0, 0, 0), Vector3(0, 0, z_front - z_back), 4, 4, CAVITY, 0.0, 0.004)
	_arched(bag, Vector3(x0, y_floor, z_front), Vector3(x1 - x0, 0, 0), Vector3(0, 0, z_back - z_front), 4, 3, CAVITY.darkened(0.15), 1.0, -0.001)
	_side(bag, x0, y_floor, y_roof, z_back, z_front, true)
	_side(bag, x1, y_floor, y_roof, z_back, z_front, false)

static func _push(bag: Bag, point: Vector3, normal: Vector3, color: Color, follow_w: float) -> int:
	var index := bag.v.size()
	bag.v.append(point)
	bag.n.append(normal)
	bag.c.append(color)
	bag.f.append(follow_w)
	bag.b.append_array([bag.head, 0, 0, 0])
	bag.w.append_array([1.0, 0.0, 0.0, 0.0])
	return index

static func _wall(bag: Bag, origin: Vector3, axis_u: Vector3, axis_v: Vector3, nu: int, nv: int, color: Color, jaw_bottom: bool) -> void:
	var ids: Array[int] = []
	for j in nv:
		var tv := float(j) / float(nv - 1)
		for i in nu:
			var tu := float(i) / float(nu - 1)
			var follow_w := (1.0 - tv) if jaw_bottom else 0.0
			ids.append(_push(bag, origin + axis_u * tu + axis_v * tv, Vector3(0, 0, 1), color.lerp(THROAT, 1.0 - tv), follow_w))
	_stitch(bag, ids, nu, nv, false)

static func _arched(bag: Bag, origin: Vector3, axis_u: Vector3, axis_v: Vector3, nu: int, nv: int, color: Color, follow_w: float, dome: float) -> void:
	var ids: Array[int] = []
	var normal := Vector3(0, -1 if dome > 0.0 else 1, 0)
	for j in nv:
		var tv := float(j) / float(nv - 1)
		for i in nu:
			var tu := float(i) / float(nu - 1)
			var point := origin + axis_u * tu + axis_v * tv
			point.y += sin(tu * PI) * sin(tv * PI) * dome
			ids.append(_push(bag, point, normal, color, follow_w))
	_stitch(bag, ids, nu, nv, dome < 0.0)

static func _side(bag: Bag, x: float, y0: float, y1: float, z0: float, z1: float, left: bool) -> void:
	var rows := 4
	var cols := 4
	var ids: Array[int] = []
	var normal := Vector3(1, 0, 0) if left else Vector3(-1, 0, 0)
	for j in rows:
		var tv := float(j) / float(rows - 1)
		for i in cols:
			var tu := float(i) / float(cols - 1)
			ids.append(_push(bag, Vector3(x, lerpf(y0, y1, tv), lerpf(z0, z1, tu)), normal, CAVITY, 1.0 - tv))
	_stitch(bag, ids, cols, rows, not left)

static func _stitch(bag: Bag, ids: Array[int], nu: int, nv: int, flip: bool) -> void:
	for j in nv - 1:
		for i in nu - 1:
			var a := ids[j * nu + i]
			var b := ids[j * nu + i + 1]
			var d := ids[(j + 1) * nu + i]
			var c := ids[(j + 1) * nu + i + 1]
			if flip:
				bag.i.append_array([a, c, d, a, b, c])
			else:
				bag.i.append_array([a, d, c, a, c, b])
