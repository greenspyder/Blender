extends Node3D
## Exibição de um LimbRig: malha deformada (cor = raio relativo do anel), rótulo e marcadores
## dos ossos auxiliares.

const Cfg = preload("res://scripts/limb_config.gd")

var rig = null
var title := ""
var _mi: MeshInstance3D
var _label: Label3D
var _markers := {}
var _mat: StandardMaterial3D
var _display_idx := PackedInt32Array()


func setup(p_rig, p_title: String) -> void:
	rig = p_rig
	title = p_title
	add_child(rig.skeleton)
	_mi = MeshInstance3D.new()
	add_child(_mi)
	_mat = StandardMaterial3D.new()
	_mat.vertex_color_use_as_albedo = true
	_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mat.roughness = 0.6
	_label = Label3D.new()
	_label.text = title
	_label.font_size = 48
	_label.position = Vector3(0, Cfg.Y1 + 0.35, 0)
	_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(_label)
	# Godot trata horário como frente; os índices de medição são anti-horários vistos de fora.
	var idx: PackedInt32Array = rig.mesh["indices"]
	_display_idx = idx.duplicate()
	for t in range(0, _display_idx.size(), 3):
		var tmp := _display_idx[t + 1]
		_display_idx[t + 1] = _display_idx[t + 2]
		_display_idx[t + 2] = tmp
	_rebuild_markers()


func _rebuild_markers() -> void:
	for m in _markers.values():
		m.queue_free()
	_markers.clear()
	var sphere := SphereMesh.new()
	sphere.radius = 0.035
	sphere.height = 0.07
	var mm := StandardMaterial3D.new()
	mm.albedo_color = Color(1.0, 0.85, 0.2)
	mm.no_depth_test = true
	mm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for n in rig.names:
		if n == "H" or n.begins_with("T"):
			var mk := MeshInstance3D.new()
			mk.mesh = sphere
			mk.material_override = mm
			add_child(mk)
			_markers[n] = mk


func refresh_topology() -> void:
	_rebuild_markers()


func redraw() -> void:
	var p: PackedVector3Array = rig.deformed
	var idx: PackedInt32Array = rig.mesh["indices"]
	var normals := PackedVector3Array()
	normals.resize(p.size())
	for t in range(0, idx.size(), 3):
		var a := p[idx[t]]
		var fn := (p[idx[t + 1]] - a).cross(p[idx[t + 2]] - a)
		normals[idx[t]] += fn
		normals[idx[t + 1]] += fn
		normals[idx[t + 2]] += fn
	for i in normals.size():
		normals[i] = normals[i].normalized() if normals[i].length() > 1e-12 else Vector3.UP
	# cor por raio relativo do anel: azul = perdeu volume, branco = repouso, vermelho = inchou
	var radii: PackedFloat64Array = rig.metrics.ring_radii(p)
	var colors := PackedColorArray()
	colors.resize(p.size())
	for i in p.size():
		var ring := mini(i / Cfg.SEGS, Cfg.RINGS - 1)
		if i >= Cfg.RINGS * Cfg.SEGS:
			ring = 0 if i == Cfg.RINGS * Cfg.SEGS else Cfg.RINGS - 1
		var r := radii[ring]
		var c := Color(0.92, 0.92, 0.92)
		if r < 1.0:
			c = c.lerp(Color(0.15, 0.35, 1.0), clampf((1.0 - r) / 0.5, 0.0, 1.0))
		else:
			c = c.lerp(Color(1.0, 0.25, 0.15), clampf((r - 1.0) / 0.25, 0.0, 1.0))
		colors[i] = c
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = p
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = _display_idx
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	am.surface_set_material(0, _mat)
	_mi.mesh = am
	for n in _markers:
		_markers[n].position = rig.bone_global_position(n)
