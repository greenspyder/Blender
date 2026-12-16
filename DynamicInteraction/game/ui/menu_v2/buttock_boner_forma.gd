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

static func _gauss(v: float, c: float, s: float) -> float:
	var t := (v - c) / s
	return exp(-0.5 * t * t)

static func apply_to_model(model: Node3D, pose_id: String) -> int:
	if pose_id != "boner" or model == null:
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
		moved += _field_mesh(mi)
	print("[ButtockBonerForma] boner: %d vertices" % moved)
	return moved

static func _field_mesh(mi: MeshInstance3D) -> int:
	var mesh := mi.mesh as ArrayMesh
	if mesh == null:
		return 0
	var new_mesh := ArrayMesh.new()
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
			var crown := exp(-pow((absf(v.x) - 0.105) / 0.070, 2.0))
			var env := post * yband
			if env < 0.01:
				continue
			var d := Vector3.ZERO
			# topo/prateleira: recua (+z) e desce, fundindo na cintura
			var topo := _gauss(v.y, 1.07, 0.055) * crown
			d.z += 0.055 * topo
			d.y -= 0.040 * topo
			# coroa: desce e vai para tras (massa continua igual ride)
			# v2 Lucas 00:15: mais redonda e caida pela gravidade
			var coroa := _gauss(v.y, 0.94, 0.085) * crown
			d.z -= 0.048 * coroa
			d.y -= 0.058 * coroa
			# massa baixa pende sobre a dobra, abrindo p/ lados
			var baixa := _gauss(v.y, 0.83, 0.065) * crown
			d.z -= 0.030 * baixa
			d.y -= 0.042 * baixa
			d.x += signf(v.x) * 0.020 * baixa
			# lateral alta afunila (sem prateleira dos lados)
			var lat := smoothstep(0.16, 0.24, absf(v.x)) * _gauss(v.y, 1.02, 0.07)
			d.x -= signf(v.x) * 0.030 * lat
			d.x += signf(v.x) * 0.016 * _gauss(v.y, 0.88, 0.07) * crown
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
	return moved
