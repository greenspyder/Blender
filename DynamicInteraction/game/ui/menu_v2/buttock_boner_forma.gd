class_name ButtockBonerForma
extends RefCounted
## Menu V2 — forma das nadegas na boner igual a ride (Lucas
## 2026-12-16 00:11/00:12: so forma, posicao da boner mantida).
## No zoom posterior a ride le massa continua descendo com sulco;
## a boner le prateleira plana no topo e bandas separadas (menos
## flexao de coxa, massa senta alta). Campo analitico de repouso
## so na boner: topo recua/desce p/ cintura, coroa desce e vai
## para tras, lateral alta afunila. Nao toca osso/pose/peca:
## engajamento e erecao gradual intactos. Pele + vestido.

const DOSE := 1.0
const FIELD_ROLES := ["body_011", "dress_001"]
## Perf S25: campo de repouso deterministico por malha+pose; cache
## LRU pequeno evita reconstruir a malha a cada troca de pose.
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
	if model == null: # dobra selada em todas as poses (Lucas sem furos)
		return 0
	if model.has_meta("buttock_boner_forma_applied"):
		return 0
	model.set_meta("buttock_boner_forma_applied", true)
	var moved := 0
	for node in model.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		var hit := false
		for role in FIELD_ROLES:
			if String(mi.name).contains(role):
				hit = true
		if not hit:
			continue
		moved += _field_mesh(mi, pose_id)
	print("[ButtockBonerForma] %s: %d vertices" % [pose_id, moved])
	return moved

static func _field_mesh(mi: MeshInstance3D, pose_id: String) -> int:
	var mesh := mi.mesh as ArrayMesh
	if mesh == null:
		return 0
	var mesh_sig := _mesh_signature(mesh)
	var cache_key := "%s|%s|%s" % [mesh_sig, String(mi.name), pose_id]
	if _mesh_cache.has(cache_key):
		var hit: Array = _mesh_cache[cache_key]
		if String(hit[0]) == mesh_sig:
			_mesh_cache.erase(cache_key)
			_mesh_cache[cache_key] = hit
			mi.mesh = hit[1] as ArrayMesh
			return int(hit[2])
		_mesh_cache.erase(cache_key)
	var new_mesh := ArrayMesh.new()
	# Sem isto o morph "opening" (RELATIVE/delta) vira NORMALIZED
	# (absoluto) e a malha dobra de posicao ao abrir.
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
			var n := norms[i] if i < norms.size() else Vector3.ZERO
			var post := clampf((-n.z - 0.02) / 0.40, 0.0, 1.0)
			post = maxf(post, 1.0 - smoothstep(-0.06, -0.01, v.z))
			var yband := smoothstep(0.66, 0.80, v.y) * (1.0 - smoothstep(1.10, 1.24, v.y))
			var crown := exp(-pow((absf(v.x) - 0.110) / 0.100, 2.0))
			var env := maxf(post, smoothstep(0.10, 0.20, absf(v.x)) * 0.85) * yband
			if env < 0.01:
				continue
			var d := Vector3.ZERO
			# Lucas 00:17: boner triangular no posterior (ponta embaixo)
			# e perfil das duas com prateleira. Causa: doses p/ baixo no
			# centro da banda criavam ponta; campo vira arredondamento
			# esferico: topo recua, meio alarga/volta, ponta sobe.
			var topo := _gauss(v.y, 1.07, 0.055) * crown * (1.0 if pose_id in ["ride", "boner"] else 0.0)
			d.z += 0.045 * topo
			d.y -= 0.018 * topo
			# Lucas 00:21: zoom perfil ainda estranho (massa
			# horizontal/disco). Causa: recuo grande no meio achatava
			# a coroa e deixava a massa baixa como prateleira. Perfil
			# vira arco convexo continuo cintura->coroa->dobra:
			# topo desce p/ tras, coroa volta, fundo sobe p/ frente.
			var arco_dose := 1.25 if pose_id == "boner" else (1.0 if pose_id == "ride" else 0.0)
			var arco_topo := _gauss(v.y, 1.08, 0.050) * crown * arco_dose
			d.z += 0.025 * arco_topo
			d.y -= 0.090 * arco_topo
			var arco_coroa := _gauss(v.y, 0.96, 0.070) * crown * arco_dose
			d.z += 0.055 * arco_coroa
			d.y -= 0.030 * arco_coroa
			var arco_fundo := _gauss(v.y, 0.81, 0.055) * crown * arco_dose
			d.z += 0.110 * arco_fundo
			d.y += 0.080 * arco_fundo
			if pose_id == "boner":
				# coroa redonda: para tras, quase sem descer
				var coroa := _gauss(v.y, 0.95, 0.090) * crown
				d.z -= 0.028 * coroa
				d.y -= 0.012 * coroa
				# meio-lateral arredonda (banda larga no meio, nao triangulo)
				d.x += signf(v.x) * 0.028 * _gauss(v.y, 0.90, 0.075) * crown
				# ponta de baixo SOBE e abre: fundo curvo, sem bico
				var baixa := _gauss(v.y, 0.80, 0.060) * crown
				d.y += 0.045 * baixa
				d.x += signf(v.x) * 0.030 * baixa
				d.z += 0.010 * baixa
				# lateral alta afunila (sem prateleira dos lados)
				var lat := smoothstep(0.16, 0.24, absf(v.x)) * _gauss(v.y, 1.02, 0.07)
				d.x -= signf(v.x) * 0.022 * lat
			# Lucas 00:23: sem furos — selar dobra coxa/nadega
			# expandindo massa lateral da dobra (fecha vao perfil).
			# A dobra nao abre a massa para o lado: +35 mm em X, em toda
			# pose, era o empurrão que engrossava o salto da nádega.
			# O selo em Z fica; o lateral cai para 8 mm.
			var dobra := _gauss(v.y, 0.92, 0.10) * smoothstep(0.06, 0.16, absf(v.x))
			d.x += signf(v.x) * 0.008 * dobra
			d.z -= 0.020 * dobra
			# sulco leve preservado
			d.z += 0.006 * exp(-pow(v.x / 0.018, 2.0)) * _gauss(v.y, 0.96, 0.10)
			d *= env * DOSE
			if d.length() > 0.0005:
				verts[i] = v + d
				moved += 1
				if i < norms.size():
					var nn := n
					nn.z += 0.55 * topo * env
					nn.y -= 0.25 * topo * env
					norms[i] = nn.normalized()
		arrays[Mesh.ARRAY_VERTEX] = verts
		arrays[Mesh.ARRAY_NORMAL] = norms
		new_mesh.add_surface_from_arrays(mesh.surface_get_primitive_type(s), arrays, mesh.surface_get_blend_shape_arrays(s))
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
