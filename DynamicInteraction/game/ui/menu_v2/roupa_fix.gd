class_name RoupaFix
extends RefCounted
## Menu V2 — roupa sem fenda/slit (frente 8, 2026-12-16).
## Diagnostico lido em render (base posterior + ride palco):
## - fenda de pele no centro das costas do casaco (body_010): os
##   paineis L/R se separam no skinning e a faixa central de pele
##   aparece, alargando para a barra;
## - slits horizontais de pele no quadril/cintura (ride): a pele
##   corrigida pelo sulco atravessa o casaco na dobra;
## - patch rosa vazando sob a borda frontal da calcinha (base).
## Campo analitico de repouso (molde buttock_sulco), so roupa:
## - casaco costas centro: verts da faixa central puxam p/ x=0 e
##   recuam um pouco, dando margem de sobreposicao aos paineis;
## - casaco quadril: folga ao longo da normal na banda da dobra;
## - calcinha frente centro: folga p/ frente e barra desce um
##   pouco so na base (nas poses de engajamento ela esta abaixada).
## Nao toca pele, osso, pose, peca, patch nem canal. Blend shapes
## (shortened/pulled_down) preservados: delta de repouso compoe.

## Perf S25: campo de repouso deterministico por malha+tipo+pose;
## cache LRU pequeno evita reconstruir a roupa a cada troca de pose.
static var _mesh_cache := {}

static func _mesh_signature(mesh: ArrayMesh) -> String:
	var parts := [str(mesh.get_surface_count()),
		str(mesh.get_blend_shape_count()),
		str(mesh.get_aabb().position), str(mesh.get_aabb().size)]
	for s in mesh.get_surface_count():
		parts.append(str(mesh.surface_get_array_len(s)))
		parts.append(str(mesh.surface_get_array_index_len(s)))
		parts.append(mesh.surface_get_name(s))
	for b in mesh.get_blend_shape_count():
		parts.append(String(mesh.get_blend_shape_name(b)))
	return "|".join(parts)

static func _gauss(v: float, c: float, s: float) -> float:
	var t := (v - c) / s
	return exp(-0.5 * t * t)

static func apply_to_model(model: Node3D, pose_id: String) -> int:
	if model == null:
		return 0
	if model.has_meta("roupa_fix_applied"):
		return 0
	model.set_meta("roupa_fix_applied", true)
	var moved := 0
	for node in model.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		var nm := String(mi.name)
		if nm.contains("body_010"):
			moved += _field_mesh(mi, "coat", pose_id)
		elif nm.contains("panties_001"):
			moved += _field_mesh(mi, "panties", pose_id)
	print("[RoupaFix] %s: %d vertices" % [pose_id, moved])
	return moved

static func _field_mesh(mi: MeshInstance3D, kind: String, pose_id: String) -> int:
	var mesh := mi.mesh as ArrayMesh
	if mesh == null:
		return 0
	var mesh_sig := _mesh_signature(mesh)
	var cache_key := "%s|%s|%s|%s" % [
		mesh_sig, String(mi.name), kind, pose_id]
	if _mesh_cache.has(cache_key):
		var hit: Array = _mesh_cache[cache_key]
		if String(hit[0]) == mesh_sig:
			_mesh_cache.erase(cache_key)
			_mesh_cache[cache_key] = hit
			mi.mesh = hit[1] as ArrayMesh
			return int(hit[2])
		_mesh_cache.erase(cache_key)
	var new_mesh := ArrayMesh.new()
	# Sem isto o morph (RELATIVE/delta) vira NORMALIZED (absoluto).
	new_mesh.blend_shape_mode = mesh.blend_shape_mode
	for b in mesh.get_blend_shape_count():
		new_mesh.add_blend_shape(mesh.get_blend_shape_name(b))
	var moved := 0
	for s in mesh.get_surface_count():
		var arrays: Array = mesh.surface_get_arrays(s)
		if arrays.is_empty():
			continue
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var norms: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		for i in verts.size():
			var v := verts[i]
			var ax := absf(v.x)
			var d := Vector3.ZERO
			if kind == "coat":
				# Fenda centro costas: faixa central fecha p/ x=0.
				var back := clampf((0.02 - v.z) / 0.05, 0.0, 1.0)
				var yband := smoothstep(0.76, 0.88, v.y) \
					* (1.0 - smoothstep(1.42, 1.56, v.y))
				var center := _gauss(v.x, 0.0, 0.070) * back * yband
				if center > 0.01:
					# Cruza o centro: paineis sobrepoem no skinning
					# (pesos L/R separam as bordas na flexao).
					d.x -= v.x * 0.95 * center \
						+ signf(v.x) * 0.035 * center
					d.z -= 0.035 * center
				# Slits do quadril: folga ao longo da normal.
				var hip := _gauss(v.y, 0.92, 0.11) * _gauss(ax, 0.17, 0.11) \
					* clampf((0.06 - v.z) / 0.08, 0.0, 1.0)
				if hip > 0.01 and i < norms.size():
					d += norms[i] * (0.034 * hip)
					d.z -= 0.020 * hip
				# Slit horizontal da dobra: bordas sobrepoem em y.
				var slit_side := _gauss(ax, 0.17, 0.11) \
					* clampf((0.06 - v.z) / 0.08, 0.0, 1.0)
				d.y -= 0.034 * _gauss(v.y, 0.97, 0.045) * slit_side
				d.y += 0.034 * _gauss(v.y, 0.87, 0.045) * slit_side
			else:
				# Calcinha frente centro: cobre o patch.
				var front := clampf((v.z - 0.01) / 0.05, 0.0, 1.0)
				var fc := _gauss(v.x, 0.0, 0.055) * _gauss(v.y, 0.90, 0.08) * front
				if fc > 0.01:
					d.z += 0.028 * fc
					if pose_id == "base":
						d.y -= 0.045 * fc * (1.0 - smoothstep(0.86, 0.96, v.y))
				# Borda traseira: folga p/ nao cortar a banda.
				var bk := _gauss(v.y, 0.92, 0.08) * _gauss(ax, 0.12, 0.09) \
					* clampf((-v.z - 0.02) / 0.06, 0.0, 1.0)
				if bk > 0.01 and i < norms.size():
					d += norms[i] * (0.008 * bk)
			if d.length() > 0.0004:
				verts[i] = v + d
				moved += 1
		arrays[Mesh.ARRAY_VERTEX] = verts
		new_mesh.add_surface_from_arrays(mesh.surface_get_primitive_type(s),
			arrays, mesh.surface_get_blend_shape_arrays(s))
		var ns := new_mesh.get_surface_count() - 1
		new_mesh.surface_set_material(ns, mesh.surface_get_material(s))
		var nm := mesh.surface_get_name(s)
		if nm != "":
			new_mesh.surface_set_name(ns, nm)
	mi.mesh = new_mesh
	_mesh_cache[cache_key] = [mesh_sig, new_mesh, moved]
	while _mesh_cache.size() > 8:
		_mesh_cache.erase(_mesh_cache.keys()[0])
	return moved
