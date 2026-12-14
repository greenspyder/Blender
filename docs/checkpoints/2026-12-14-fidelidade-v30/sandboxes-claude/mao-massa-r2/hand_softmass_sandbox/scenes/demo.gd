extends Node3D
## Demo visual em tempo real da mesma sessão do runner (mesmo código, mesmo roteiro).
## F5 no editor. Teclas: 1/2/3 trocam a sessão (A/B/C); R reinicia.

@export var session_id: String = "A"

var session: GraspSession
var mass_meshes: Array[MeshInstance3D] = []
var cap_nodes: Array = []   # por mão: Array[MeshInstance3D]
var hud: Label

func _ready() -> void:
	Engine.physics_ticks_per_second = 60
	var cam := Camera3D.new()
	cam.position = Vector3(0, 0.38, 0.62)
	add_child(cam)
	cam.look_at(Vector3(0, 0.06, 0))
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, 30, 0)
	sun.shadow_enabled = true
	add_child(sun)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.13, 0.14, 0.16)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.55, 0.55, 0.6)
	add_child(env)
	var ground := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(1.4, 0.9)
	ground.mesh = pm
	add_child(ground)
	hud = Label.new()
	hud.position = Vector2(12, 8)
	var layer := CanvasLayer.new()
	layer.add_child(hud)
	add_child(layer)
	_reset()

func _reset() -> void:
	for m in mass_meshes:
		m.queue_free()
	for arr in cap_nodes:
		for c in arr:
			c.queue_free()
	mass_meshes.clear()
	cap_nodes.clear()
	session = GraspSession.new(session_id)
	var mat_mass := StandardMaterial3D.new()
	mat_mass.albedo_color = Color(0.93, 0.62, 0.55)
	mat_mass.roughness = 0.55
	var mat_hand := StandardMaterial3D.new()
	mat_hand.albedo_color = Color(0.85, 0.78, 0.68)
	for k in range(session.world.masses.size()):
		var mi := MeshInstance3D.new()
		mi.mesh = ArrayMesh.new()
		mi.material_override = mat_mass
		add_child(mi)
		mass_meshes.append(mi)
		var hand := session.world.hands[k]
		var arr := []
		for c in range(hand.cap_r.size()):
			var cm := CapsuleMesh.new()
			cm.radius = hand.cap_r[c]
			cm.height = 2.0 * hand.cap_r[c] + 0.01
			var node := MeshInstance3D.new()
			node.mesh = cm
			node.material_override = mat_hand
			add_child(node)
			arr.append(node)
		cap_nodes.append(arr)

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed:
		match e.keycode:
			KEY_1:
				session_id = "A"
				_reset()
			KEY_2:
				session_id = "B"
				_reset()
			KEY_3:
				session_id = "C"
				_reset()
			KEY_R:
				_reset()

func _physics_process(delta: float) -> void:
	session.step_frame(delta, false)

func _process(_delta: float) -> void:
	for k in range(session.world.masses.size()):
		var m := session.world.masses[k]
		var am: ArrayMesh = mass_meshes[k].mesh
		am.clear_surfaces()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, m.build_mesh_arrays())
		var hand := session.world.hands[k]
		for c in range(hand.cap_r.size()):
			var a := hand.cap_a[c]
			var b := hand.cap_b[c]
			var node: MeshInstance3D = cap_nodes[k][c]
			var cm: CapsuleMesh = node.mesh
			var seg_len := (b - a).length()
			cm.height = seg_len + 2.0 * hand.cap_r[c]
			var up := (b - a) / maxf(seg_len, 1e-6)
			var basis := Basis(_any_perp(up), up, _any_perp(up).cross(up)).orthonormalized()
			node.global_transform = Transform3D(basis, (a + b) * 0.5)
	var txt := "Sessão %s (%s)  t=%.1f s\n" % [session_id, session.res_name, session.t]
	for ln in session.lanes:
		txt += "%s %s: fase %s ciclo %d  F=%s\n" % [ln.label, ln.mass.size_label, GraspLane.Phase.keys()[ln.phase], ln.cycle, _fmt(ln.hand.force_f)]
	if session.step_us.size() > 0:
		txt += "step %.2f ms" % (float(session.step_us[session.step_us.size() - 1]) / 1000.0)
	hud.text = txt

static func _any_perp(u: Vector3) -> Vector3:
	var p := u.cross(Vector3.RIGHT if absf(u.x) < 0.9 else Vector3.FORWARD)
	return p.normalized()

static func _fmt(a: PackedFloat32Array) -> String:
	var parts := PackedStringArray()
	for f in a:
		parts.append("%.1f" % f)
	return "[" + ", ".join(parts) + "]"
