extends RefCounted
## Abertura da pele no tamanho da peça. Roda uma vez ao carregar o
## personagem: não é consulta de malha por tick.
##
## O morph em peso 1 afasta a pele até CLEAR_RADIUS do eixo do canal.
## O peso em runtime é (raio da peça + folga) / CLEAR_RADIUS, então a
## parede fica no raio da peça — nem mais, nem menos. A Burnice não tem
## shape; ganha `mouth_open` e `VaginaOpen` medidos na malha dela. A
## BUBUROSTO não é reescrita.

const GarmentProfile = preload("res://cloth/garment_profile.gd")
const CLEAR_RADIUS := 0.050
const MOUTH_DEPTH := 0.110
## Burnice: a garganta fecha antes dos 110 mm. Medido na malha posada
## (eixo da boca, folga do tip 37 mm / haste 31 mm).
const BURNICE_MOUTH_DEPTH := 0.100
const BURNICE_LOW_FRONT_DEPTH := 0.030
const HIP_DEPTH := 0.110
## BUBUROSTO de bruços: a base (47 mm atrás do pivot) caía na coxa,
## a −70 mm da âncora, num vértice que a pose fecha e o shape de
## configure não alcança. Inserir até a base passar desse estreitamento.
const BUBU_HIP_DEPTH := 0.160
## O trecho da haste que fica fora da âncora (ponta + 47 mm de base)
## também encosta. A abertura cobre esse trecho, não só o tip.
const CLEAR_BACK := 0.130
## Empurrão extra no alvo do shape. O peso em runtime é
## (raio da peça + folga) / (CLEAR + EXTRA), então o centro do canal
## abre exatamente no raio da peça. O extra só aumenta o delta dos
## vértices que já estavam fora do centro — a pose fechada (prone)
## traz esses vértices de volta e o delta curto não chegava na haste.
const EXTRA_PUSH := 0.028
const FIT_MARGIN := 0.003

static func install(adult) -> void:
	if adult == null or adult.core == null:
		return
	if not adult._is_burnice():
		return
	var skel: Skeleton3D = adult._phys_sk()
	if skel == null:
		return
	var model: Node = adult.game.get_node_or_null("Model")
	if model == null:
		return
	for node in model.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi == null or not (mi.mesh is ArrayMesh):
			continue
		if mi.has_meta("rose_openings"):
			continue
		var role := _role(mi.name)
		if role == "":
			continue
		_rebuild(adult, mi, skel, role)
		mi.set_meta("rose_openings", true)
	if adult._is_burnice():
		_measure_burnice(adult, skel)

static func _role(name: String) -> String:
	if name in ["head_002", "Rosto"]:
		return "mouth"
	if name in ["body_011", "Corpo", "Quadril"]:
		return "hip"
	return ""

static func _rebuild(adult, mi: MeshInstance3D, skel: Skeleton3D, role: String) -> void:
	var src := mi.mesh as ArrayMesh
	var mouth := role == "mouth"
	var existing := -1
	var shape_name := "mouth_open" if mouth else "VaginaOpen"
	if not mouth:
		existing = _find_shape(src, "VaginaOpen")
	else:
		existing = _find_shape(src, "Mouth_Open01")
		if existing < 0:
			existing = _find_shape(src, "mouth_open")
			shape_name = "mouth_open"
		else:
			shape_name = "Mouth_Open01"
	var adding := existing < 0
	var out := ArrayMesh.new()
	out.blend_shape_mode = src.blend_shape_mode
	for i in src.get_blend_shape_count():
		out.add_blend_shape(src.get_blend_shape_name(i))
	if adding:
		out.add_blend_shape(shape_name)
	var soft_names: Array[String] = []
	if not mouth:
		for soft_name in ["breast_press_l", "breast_press_r", "hip_press", "breast_shear_l", "breast_shear_r", "breast_dent_l", "breast_dent_r", "contact_left", "contact_right", "glute_shear_l", "glute_shear_r"]:
			if _find_shape(src, soft_name) < 0:
				soft_names.append(soft_name)
				out.add_blend_shape(soft_name)
	var anchor := _anchor(adult, mouth)
	var inward := _inward(adult, mouth)
	var depth := _cover_depth(adult, mouth)
	var relative := src.blend_shape_mode == Mesh.BLEND_SHAPE_MODE_RELATIVE
	for s in src.get_surface_count():
		var arrays: Array = src.surface_get_arrays(s)
		var base: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		if base == null or base.is_empty():
			return
		var blends: Array = []
		var shaped: Array = src.surface_get_blend_shape_arrays(s)
		for i in shaped.size():
			var block: Array = shaped[i]
			var kept: PackedVector3Array = base
			if block.size() > Mesh.ARRAY_VERTEX and block[Mesh.ARRAY_VERTEX] is PackedVector3Array:
				kept = block[Mesh.ARRAY_VERTEX]
			blends.append(_blend_array(arrays, kept))
		var target := _targets(mi, skel, arrays, anchor, inward, depth)
		var base_v: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var moved := 0
		var peak := 0.0
		for i in target.size():
			var delta: float = target[i].distance_to(base_v[i])
			if delta > 0.0001:
				moved += 1
				peak = maxf(peak, delta)
		if s == 0:
			print("OPEN ", mi.name, " moved ", moved, " peak_mm ", snapped(peak * 1000.0, 0.1), " mode ", src.blend_shape_mode)
		var shape_verts := target
		if relative:
			shape_verts = PackedVector3Array()
			shape_verts.resize(target.size())
			for i in target.size():
				shape_verts[i] = target[i] - base_v[i]
		var shape := _blend_array(arrays, shape_verts)
		if adding:
			blends.append(shape)
		elif existing < blends.size():
			blends[existing] = shape
		else:
			return
		if not soft_names.is_empty():
			var soft := _soft_deltas(adult, mi, skel, arrays, relative)
			for soft_name in soft_names:
				var shaped_verts: PackedVector3Array = soft[soft_name]
				if s == 0:
					var soft_peak := 0.0
					var soft_moved := 0
					for j in shaped_verts.size():
						var d: float = shaped_verts[j].length() if relative else shaped_verts[j].distance_to(base_v[j])
						if d > 0.0001:
							soft_moved += 1
							soft_peak = maxf(soft_peak, d)
					print("SOFT ", mi.name, " ", soft_name, " moved ", soft_moved, " peak_mm ", snapped(soft_peak * 1000.0, 0.1))
				blends.append(_blend_array(arrays, shaped_verts))
		var before := out.get_surface_count()
		var flags: int = GarmentProfile.skin_and_attribute_flags(src, s)
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, blends, {}, flags)
		if out.get_surface_count() == before:
			print("OPEN FAIL ", mi.name, " surface ", s)
			return
		out.surface_set_material(out.get_surface_count() - 1, src.surface_get_material(s))
	if out.get_surface_count() != src.get_surface_count():
		return
	mi.mesh = out

static func _blend_array(base_arrays: Array, verts: PackedVector3Array) -> Array:
	# Só vértice, normal e tangente, e só se a base os tiver. Qualquer
	# outro slot (UV, ossos, custom) faz o Godot recusar a surface.
	var shape := []
	shape.resize(Mesh.ARRAY_MAX)
	shape[Mesh.ARRAY_VERTEX] = verts
	var normals = base_arrays[Mesh.ARRAY_NORMAL]
	if normals is PackedVector3Array and normals.size() == verts.size():
		shape[Mesh.ARRAY_NORMAL] = normals
	var tangents = base_arrays[Mesh.ARRAY_TANGENT]
	if tangents is PackedFloat32Array and tangents.size() == verts.size() * 4:
		shape[Mesh.ARRAY_TANGENT] = tangents
	elif tangents is PackedFloat64Array and tangents.size() == verts.size() * 4:
		shape[Mesh.ARRAY_TANGENT] = tangents
	return shape

const SOFT_PUSH := 0.010
const SOFT_BREAST_R := 0.055
const SOFT_GLUTE_R := 0.070
const JOIN_PUSH := 0.042
const JOIN_R := 0.085
const DENT_PUSH := 0.024
const DENT_R := 0.070
const OPEN_PUSH := 0.042
const OPEN_SHEAR := 0.018
const OPEN_R := 0.095

static func _soft_deltas(adult, mi: MeshInstance3D, skel: Skeleton3D, arrays: Array, relative: bool) -> Dictionary:
	var base: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
	var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
	var left := _blank_shape(base, relative)
	var right := _blank_shape(base, relative)
	var hip := _blank_shape(base, relative)
	var shear_l := _blank_shape(base, relative)
	var shear_r := _blank_shape(base, relative)
	var dent_l := _blank_shape(base, relative)
	var dent_r := _blank_shape(base, relative)
	var open_l := _blank_shape(base, relative)
	var open_r := _blank_shape(base, relative)
	var gshear_l := _blank_shape(base, relative)
	var gshear_r := _blank_shape(base, relative)
	var empty := {
		"breast_press_l": left, "breast_press_r": right, "hip_press": hip,
		"breast_shear_l": shear_l, "breast_shear_r": shear_r,
		"breast_dent_l": dent_l, "breast_dent_r": dent_r,
		"contact_left": open_l, "contact_right": open_r,
		"glute_shear_l": gshear_l, "glute_shear_r": gshear_r,
	}
	if bones == null or bones.is_empty() or weights == null:
		return empty
	var chest_origin: Vector3 = adult._bone_point("chest", Vector3.ZERO)
	var pelvis_origin: Vector3 = adult._bone_point("pelvis", Vector3.ZERO)
	var breast_l: Vector3 = adult.anchor("breast_l")
	var breast_r: Vector3 = adult.anchor("breast_r")
	var glute_l: Vector3 = adult.anchor("glute_l")
	var glute_r: Vector3 = adult.anchor("glute_r")
	var out_l := _unit(breast_l - chest_origin)
	var out_r := _unit(breast_r - chest_origin)
	var out_gl := _unit(glute_l - pelvis_origin)
	var out_gr := _unit(glute_r - pelvis_origin)
	var nb := skel.get_bone_count()
	var binds: Array[Transform3D] = []
	var poses: Array[Transform3D] = []
	binds.resize(nb)
	poses.resize(nb)
	for b in nb:
		binds[b] = skel.get_bone_global_rest(b).affine_inverse()
		poses[b] = skel.get_bone_global_pose(b)
	var stride := 4
	if weights.size() >= base.size() * 8:
		stride = 8
	var xform: Transform3D = mi.global_transform
	for i in base.size():
		var acc := Vector3.ZERO
		var lin_x := Vector3.ZERO
		var lin_y := Vector3.ZERO
		var lin_z := Vector3.ZERO
		var sum_w := 0.0
		var start := i * stride
		for k in stride:
			var w := weights[start + k]
			if w <= 0.0:
				continue
			var bone: int = bones[start + k]
			if bone < 0 or bone >= nb:
				continue
			var bone_xform: Transform3D = poses[bone] * binds[bone]
			acc += bone_xform * base[i] * w
			lin_x += bone_xform.basis.x * w
			lin_y += bone_xform.basis.y * w
			lin_z += bone_xform.basis.z * w
			sum_w += w
		if sum_w <= 0.0:
			continue
		var world: Vector3 = xform * acc
		var skin: Basis = xform.basis * Basis(lin_x, lin_y, lin_z)
		if absf(skin.determinant()) < 1e-8:
			continue
		var inv: Basis = skin.inverse()
		var fall_l := 1.0 - smoothstep(0.0, SOFT_BREAST_R, world.distance_to(breast_l))
		var fall_r := 1.0 - smoothstep(0.0, SOFT_BREAST_R, world.distance_to(breast_r))
		var join_l := 1.0 - smoothstep(0.0, JOIN_R, world.distance_to(breast_l))
		var join_r := 1.0 - smoothstep(0.0, JOIN_R, world.distance_to(breast_r))
		var dent_fl := 1.0 - smoothstep(0.0, DENT_R, world.distance_to(breast_l))
		var dent_fr := 1.0 - smoothstep(0.0, DENT_R, world.distance_to(breast_r))
		if fall_l > 0.0:
			var local_l: Vector3 = inv * (out_l * SOFT_PUSH * fall_l)
			left[i] = local_l if relative else base[i] + local_l
		if fall_r > 0.0:
			var local_r: Vector3 = inv * (out_r * SOFT_PUSH * fall_r)
			right[i] = local_r if relative else base[i] + local_r
		var mid_b: Vector3 = (breast_l + breast_r) * 0.5
		if join_l > 0.0:
			var local_js: Vector3 = inv * (_unit(mid_b - breast_l) * JOIN_PUSH * join_l)
			shear_l[i] = local_js if relative else base[i] + local_js
		if join_r > 0.0:
			var local_js2: Vector3 = inv * (_unit(mid_b - breast_r) * JOIN_PUSH * join_r)
			shear_r[i] = local_js2 if relative else base[i] + local_js2
		if dent_fl > 0.0:
			var local_d: Vector3 = inv * (_unit(chest_origin - breast_l) * DENT_PUSH * dent_fl)
			dent_l[i] = local_d if relative else base[i] + local_d
		if dent_fr > 0.0:
			var local_d2: Vector3 = inv * (_unit(chest_origin - breast_r) * DENT_PUSH * dent_fr)
			dent_r[i] = local_d2 if relative else base[i] + local_d2
		var glut_l := 1.0 - smoothstep(0.0, SOFT_GLUTE_R, world.distance_to(glute_l))
		var glut_r := 1.0 - smoothstep(0.0, SOFT_GLUTE_R, world.distance_to(glute_r))
		if glut_l > 0.0 or glut_r > 0.0:
			var outward: Vector3 = out_gl if glut_l >= glut_r else out_gr
			var local_h: Vector3 = inv * (outward * SOFT_PUSH * maxf(glut_l, glut_r))
			hip[i] = local_h if relative else base[i] + local_h
		var open_fl := 1.0 - smoothstep(0.0, OPEN_R, world.distance_to(glute_l))
		var open_fr := 1.0 - smoothstep(0.0, OPEN_R, world.distance_to(glute_r))
		var mid_g: Vector3 = (glute_l + glute_r) * 0.5
		if open_fl > 0.0:
			var lat_l: Vector3 = _unit(glute_l - mid_g)
			var local_ol: Vector3 = inv * (lat_l * OPEN_PUSH * open_fl)
			var local_sl: Vector3 = inv * (lat_l * OPEN_SHEAR * open_fl)
			open_l[i] = local_ol if relative else base[i] + local_ol
			gshear_l[i] = local_sl if relative else base[i] + local_sl
		if open_fr > 0.0:
			var lat_r: Vector3 = _unit(glute_r - mid_g)
			var local_or: Vector3 = inv * (lat_r * OPEN_PUSH * open_fr)
			var local_sr: Vector3 = inv * (lat_r * OPEN_SHEAR * open_fr)
			open_r[i] = local_or if relative else base[i] + local_or
			gshear_r[i] = local_sr if relative else base[i] + local_sr
	return {
		"breast_press_l": left, "breast_press_r": right, "hip_press": hip,
		"breast_shear_l": shear_l, "breast_shear_r": shear_r,
		"breast_dent_l": dent_l, "breast_dent_r": dent_r,
		"contact_left": open_l, "contact_right": open_r,
		"glute_shear_l": gshear_l, "glute_shear_r": gshear_r,
	}

static func _blank_shape(base: PackedVector3Array, relative: bool) -> PackedVector3Array:
	if not relative:
		return base.duplicate()
	var blank := PackedVector3Array()
	blank.resize(base.size())
	return blank

static func _unit(v: Vector3) -> Vector3:
	if v.length_squared() < 1e-8:
		return Vector3.UP
	return v.normalized()

static func _find_shape(mesh: ArrayMesh, name: String) -> int:
	for i in mesh.get_blend_shape_count():
		if mesh.get_blend_shape_name(i) == name:
			return i
	return -1

static func _dominant_hint(adult, mouth: bool) -> int:
	var role := "head" if mouth else "pelvis"
	return int(adult.core.ids.get(role, -1))

static func _cover_depth(adult, mouth: bool) -> float:
	if mouth:
		if adult._is_burnice():
			return BURNICE_MOUTH_DEPTH
		return MOUTH_DEPTH
	if adult._is_buburosto():
		return BUBU_HIP_DEPTH
	return HIP_DEPTH

static func _anchor(adult, mouth: bool) -> Vector3:
	if mouth and adult._is_burnice():
		# Lábios no perfil da head_002 (y do vão, z da borda). Unidades
		# de perna, medidas na malha dela — não é a âncora da BUBUROSTO.
		return adult._bone_point("head", Vector3(0.0, -0.074, 0.125) * adult.core.leg)
	if mouth:
		return adult.anchor("oral")
	return adult.anchor("vaginal")

static func _inward(adult, mouth: bool) -> Vector3:
	var frame: Transform3D = adult._bone_frame("head" if mouth else "pelvis")
	if mouth:
		return -frame.basis.z.normalized()
	if adult._is_burnice():
		# Canal real: ancora -> origem da pelve alinha com +pelvis.y.
		return frame.basis.y.normalized()
	if adult._is_buburosto():
		return -frame.basis.y.normalized()
	return -frame.basis.z.normalized()

static func _targets(mi: MeshInstance3D, skel: Skeleton3D, arrays: Array, anchor: Vector3, inward: Vector3, depth: float) -> PackedVector3Array:
	var base: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
	var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
	var out := base.duplicate()
	if bones == null or bones.is_empty() or weights == null:
		return out
	var nb := skel.get_bone_count()
	var binds: Array[Transform3D] = []
	var poses: Array[Transform3D] = []
	binds.resize(nb)
	poses.resize(nb)
	for b in nb:
		binds[b] = skel.get_bone_global_rest(b).affine_inverse()
		poses[b] = skel.get_bone_global_pose(b)
	var stride := 4
	if weights.size() >= base.size() * 8:
		stride = 8
	var xform := mi.global_transform
	for i in base.size():
		var acc := Vector3.ZERO
		var lin_x := Vector3.ZERO
		var lin_y := Vector3.ZERO
		var lin_z := Vector3.ZERO
		var sum_w := 0.0
		var start := i * stride
		for k in stride:
			var w := weights[start + k]
			if w <= 0.0:
				continue
			var b := bones[start + k]
			if b < 0 or b >= nb:
				continue
			var bone_xform: Transform3D = poses[b] * binds[b]
			acc += bone_xform * base[i] * w
			lin_x += bone_xform.basis.x * w
			lin_y += bone_xform.basis.y * w
			lin_z += bone_xform.basis.z * w
			sum_w += w
		if sum_w <= 0.0:
			continue
		var world: Vector3 = xform * acc
		var rel := world - anchor
		var axial := rel.dot(inward)
		if axial < -CLEAR_BACK or axial > depth + 0.012:
			continue
		var radial := rel - inward * axial
		var dist := radial.length()
		var wall := CLEAR_RADIUS + EXTRA_PUSH
		if dist >= wall:
			continue
		var dir := radial / dist if dist > 0.0008 else xform.basis.x.normalized()
		var desired: Vector3 = anchor + inward * axial + dir * wall
		var linear := Basis(lin_x, lin_y, lin_z)
		var mapped: Basis = xform.basis * linear
		if absf(mapped.determinant()) < 1e-8:
			continue
		out[i] = base[i] + mapped.inverse() * (desired - world)
	return out

static func _measure_burnice(adult, skel: Skeleton3D) -> void:
	var model: Node = adult.game.get_node_or_null("Model")
	if model == null:
		return
	var body: MeshInstance3D = null
	var head: MeshInstance3D = null
	for node in model.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi == null:
			continue
		if mi.name == "body_011":
			body = mi
		elif mi.name == "head_002":
			head = mi
	var leg: float = maxf(adult.core.leg, 0.01)
	var portals := {
		"oral": {"role": "head", "radius": _rest_radius(adult, head, skel, true), "depth": MOUTH_DEPTH},
		"vaginal": {"role": "pelvis", "radius": _rest_radius(adult, body, skel, false), "depth": HIP_DEPTH},
	}
	var regions := {}
	if body != null:
		regions["breast_l"] = _region(adult, body, skel, "chest", adult._anchor_local("breast_l"), "chest")
		regions["breast_r"] = _region(adult, body, skel, "chest", adult._anchor_local("breast_r"), "chest")
		regions["glute_l"] = _region(adult, body, skel, "pelvis", adult._anchor_local("glute_l"), "pelvis")
		regions["glute_r"] = _region(adult, body, skel, "pelvis", adult._anchor_local("glute_r"), "pelvis")
	adult.authored_contact = {"portals": portals, "regions": regions, "clear_radius": CLEAR_RADIUS, "leg": leg}

static func _rest_radius(adult, mi: MeshInstance3D, skel: Skeleton3D, mouth: bool) -> float:
	if mi == null:
		return 0.010
	var anchor := _anchor(adult, mouth)
	var inward := _inward(adult, mouth)
	var best := 0.040
	var found := false
	for s in mi.mesh.get_surface_count():
		var arrays: Array = mi.mesh.surface_get_arrays(s)
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
		var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
		if verts == null or bones == null or bones.is_empty():
			continue
		var nb := skel.get_bone_count()
		var hint := _dominant_hint(adult, mouth)
		var pose: Transform3D = skel.get_bone_global_pose(hint) if hint >= 0 and hint < nb else Transform3D.IDENTITY
		var bind: Transform3D = skel.get_bone_global_rest(hint).affine_inverse() if hint >= 0 and hint < nb else Transform3D.IDENTITY
		var xform := mi.global_transform
		for i in verts.size():
			var world: Vector3 = xform * (pose * bind * verts[i])
			var rel := world - anchor
			var axial := rel.dot(inward)
			if axial < 0.0 or axial > 0.020:
				continue
			var dist := (rel - inward * axial).length()
			if dist < 0.004 or dist > 0.045:
				continue
			best = minf(best, dist)
			found = true
	if not found:
		return 0.010
	return clampf(best, 0.006, 0.030)

static func _region(adult, mi: MeshInstance3D, skel: Skeleton3D, bone_role: String, local_leg: Vector3, role: String) -> Dictionary:
	var id: int = int(adult.core.ids.get(bone_role, -1))
	var frame: Transform3D = adult._bone_frame(bone_role)
	var center: Vector3 = frame * (local_leg * adult.core.leg)
	var min_l := Vector3(1e9, 1e9, 1e9)
	var max_l := Vector3(-1e9, -1e9, -1e9)
	var n := 0
	var inv := frame.affine_inverse()
	var hint := id
	var nb := skel.get_bone_count()
	if hint < 0 or hint >= nb:
		return {"role": role, "center": local_leg, "radii": Vector3(0.04, 0.04, 0.03)}
	var pose: Transform3D = skel.get_bone_global_pose(hint)
	var bind: Transform3D = skel.get_bone_global_rest(hint).affine_inverse()
	for s in mi.mesh.get_surface_count():
		var arrays: Array = mi.mesh.surface_get_arrays(s)
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		if verts == null:
			continue
		var xform := mi.global_transform
		for i in verts.size():
			var world: Vector3 = xform * (pose * bind * verts[i])
			if world.distance_to(center) > 0.09:
				continue
			var local: Vector3 = inv * world
			min_l = min_l.min(local)
			max_l = max_l.max(local)
			n += 1
	var leg: float = maxf(adult.core.leg, 0.01)
	if n < 12:
		return {"role": role, "center": local_leg, "radii": Vector3(0.045, 0.04, 0.03)}
	var radii := (max_l - min_l) * 0.5
	radii = radii.max(Vector3(0.02, 0.02, 0.015))
	return {"role": role, "center": local_leg, "radii": radii / leg}
