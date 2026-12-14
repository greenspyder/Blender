extends Node3D
## Orquestra o sandbox: lê config/, roda o cenário de 60 s, grava CSV em results/godot/.
## Uso headless (ver tools/run_all.sh):
##   godot --headless --path . --fixed-fps 60 -- --config=C_F2_v5 --rate=60 [--scale=1] [--out=results/godot]
## Sem --headless e sem argumentos: modo visual interativo (teclas 1..8 trocam configuração, R reinicia).

const VISUAL_DEFAULT_CONFIG := "C_F2_v5"

var cfg_name := VISUAL_DEFAULT_CONFIG
var rate_label := 60
var strand_scale := 1
var out_dir := ""
var loop_mode := "physics"
var headless := false
var measuring := true
# paridade (parity/): escada de isolamento e rastro por passo — mesmas chaves da réplica C
var ov_collide := -1
var ov_guard := -1
var ov_inelastic := -1
var ov_mask := 0x1FF
var legacy_inelastic := false
var trace_path := ""
var trace_until := 0.0
var trace_lines := PackedStringArray()

var configs: Dictionary
var scenario: Dictionary
var body := BodyRig.new()
var hair: HairSim
var physics_hz := 60
var duration := 60.0

var tick_count := 0
var frame_count := 0
var sim_t := 0.0
var lines := PackedStringArray()
var finished := false

# visual
var prev_x := PackedVector3Array()
var mesh_inst: MeshInstance3D
var imesh: ImmediateMesh
var body_meshes: Array[MeshInstance3D] = []
var cam: Camera3D
var label: Label


func _ready() -> void:
	headless = DisplayServer.get_name() == "headless"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--config="):
			cfg_name = a.substr(9)
		elif a.begins_with("--rate="):
			rate_label = int(a.substr(7))
		elif a.begins_with("--scale="):
			strand_scale = int(a.substr(8))
		elif a.begins_with("--out="):
			out_dir = a.substr(6)
		elif a.begins_with("--collide="):
			ov_collide = int(a.substr(10))
		elif a.begins_with("--guard="):
			ov_guard = int(a.substr(8))
		elif a.begins_with("--inelastic="):
			ov_inelastic = int(a.substr(12))
		elif a.begins_with("--mask="):
			ov_mask = int(a.substr(7))
		elif a.begins_with("--legacy_inelastic="):
			legacy_inelastic = int(a.substr(19)) == 1
		elif a.begins_with("--trace="):
			trace_path = a.substr(8)
		elif a.begins_with("--trace_until="):
			trace_until = float(a.substr(14))
	if out_dir == "":
		out_dir = ProjectSettings.globalize_path("res://results/godot")
	elif not out_dir.is_absolute_path():
		out_dir = ProjectSettings.globalize_path("res://" + out_dir)
	configs = _load_json("res://config/configs.json")
	scenario = _load_json("res://config/scenario.json")
	physics_hz = int(scenario["physics_hz"])
	duration = float(scenario["duration"])
	Engine.physics_ticks_per_second = physics_hz
	measuring = headless or OS.get_cmdline_user_args().size() > 0
	if not headless:
		_build_visuals()
	_reset(cfg_name)


func _load_json(path: String) -> Dictionary:
	var txt := FileAccess.get_file_as_string(path)
	var d: Variant = JSON.parse_string(txt)
	if typeof(d) != TYPE_DICTIONARY:
		push_error("JSON inválido: " + path)
		get_tree().quit(2)
		return {}
	return d


func _reset(cfg: String) -> void:
	var all: Dictionary = configs["configs"]
	if not all.has(cfg):
		push_error("config desconhecida: " + cfg)
		get_tree().quit(2)
		return
	cfg_name = cfg
	var c: Dictionary = all[cfg]
	loop_mode = String(c.get("loop", "physics"))
	var long_m: Dictionary = configs["strand_models"][c["long"]]
	var bang_m: Dictionary = long_m
	if String(c["bangs"]) != "same":
		bang_m = configs["bang_models"][c["bangs"]]
	body.fillers_on = bool(long_m.get("crease_fillers", false))
	body.setup(scenario)
	hair = HairSim.new()
	hair.contact_gap = 0.013
	hair.build(long_m, bang_m, configs["common"], strand_scale, body)
	# paridade: escada de isolamento (aplicada depois do build, como na réplica)
	for s in hair.n_strands:
		if ov_collide == 0:
			hair.s_collide[s] = 0
		if ov_guard == 0:
			hair.s_guard[s] = 0
		if ov_inelastic == 0:
			hair.s_inel[s] = 0
	body.contact_mask = ov_mask
	hair.legacy_inelastic = legacy_inelastic
	trace_lines = PackedStringArray(["# real=godot_%s" % _real_name(), "tick,s,k,x,y,z,vx,vy,vz,cnx,cny,cnz,col,depth"])
	prev_x = hair.x.duplicate()
	tick_count = 0
	frame_count = 0
	sim_t = 0.0
	finished = false
	lines = PackedStringArray()
	var hdr := "t,dt,solve_us,max_pen_mm,max_kink_deg,max_free_tip_deg,eye_samples,max_dist_m,max_stretch_pct"
	for s in hair.n_strands:
		var tag := "b" if hair.is_bang[s] == 1 else "l"
		hdr += ",tip%d_%s_x,tip%d_%s_y,tip%d_%s_z" % [s, tag, s, tag, s, tag]
	lines.append(hdr)


func _step(dt: float) -> void:
	if finished:
		return
	prev_x = hair.x.duplicate()
	var t0 := sim_t
	var us0 := Time.get_ticks_usec()
	hair.tick(t0, dt, body)
	var us := Time.get_ticks_usec() - us0
	sim_t = t0 + dt
	if loop_mode == "physics":
		sim_t = float(tick_count + 1) / float(physics_hz)
	tick_count += 1
	if trace_path != "" and sim_t <= trace_until + 1e-9:
		_trace_tick()
	var tips := hair.compute_metrics(body)
	if measuring:
		var row := "%.6f,%.6f,%d,%.4f,%.3f,%.3f,%d,%.5f,%.4f" % [sim_t, dt, us, hair.m_pen * 1000.0, hair.m_kink, hair.m_free_tip, hair.m_eye, hair.m_dist, hair.m_stretch]
		var parts := PackedStringArray([row])
		for p in tips:
			parts.append("%.6f,%.6f,%.6f" % [p.x, p.y, p.z])
		lines.append(",".join(parts))
	if sim_t >= duration - 1e-6:
		_finish()


static func _real_name() -> String:
	# Vector3 guarda real_t: float32 no build padrão, double com precision=double
	return "double" if Vector3(1e-8, 0, 0).x == 1e-8 else "float32"


static func _g(v: float) -> String:
	return String.num_scientific(v)


func _trace_tick() -> void:
	for s in hair.n_strands:
		var st := hair.starts[s]
		for k in hair.counts[s]:
			var i := st + k
			var p := hair.x[i]
			var vel := hair.v[i]
			var c := hair.cn[i]
			var col := hair.pc_col[i] if k > 0 else -1
			var dep := hair.pc_depth[i] if k > 0 else 0.0
			trace_lines.append("%d,%d,%d,%s,%s,%s,%s,%s,%s,%s,%s,%s,%d,%s" % [tick_count, s, k, _g(p.x), _g(p.y), _g(p.z), _g(vel.x), _g(vel.y), _g(vel.z), _g(c.x), _g(c.y), _g(c.z), col, _g(dep)])


func _physics_process(_delta: float) -> void:
	if loop_mode == "physics":
		_step(1.0 / float(physics_hz))


func _process(delta: float) -> void:
	frame_count += 1
	if loop_mode == "process":
		_step(delta)
	if not headless:
		_draw_hair()


func _finish() -> void:
	finished = true
	if not measuring:
		_reset(cfg_name)  # modo visual: repete o cenário
		return
	DirAccess.make_dir_recursive_absolute(out_dir)
	var base := "%s/%s_r%d_s%d" % [out_dir, cfg_name, rate_label, strand_scale]
	var f := FileAccess.open(base + ".csv", FileAccess.WRITE)
	if f == null:
		push_error("não consegui gravar " + base + ".csv")
		get_tree().quit(3)
		return
	f.store_string("\n".join(lines) + "\n")
	f.close()
	if trace_path != "":
		var tp := trace_path if trace_path.is_absolute_path() else ProjectSettings.globalize_path("res://" + trace_path)
		DirAccess.make_dir_recursive_absolute(tp.get_base_dir())
		var tf := FileAccess.open(tp, FileAccess.WRITE)
		tf.store_string("\n".join(trace_lines) + "\n")
		tf.close()
	var meta := {
		"source": "godot",
		"engine": Engine.get_version_info(),
		"config": cfg_name, "rate": rate_label, "scale": strand_scale, "loop": loop_mode,
		"physics_ticks": tick_count, "process_frames": frame_count,
		"physics_hz": physics_hz, "strands": hair.n_strands, "real_precision": _real_name(),
		"parity": {"collide": ov_collide, "guard": ov_guard, "inelastic": ov_inelastic, "mask": ov_mask, "legacy_inelastic": legacy_inelastic},
		"particles": hair.x.size(),
		"cpu": OS.get_processor_name(), "os": OS.get_name(),
	}
	var fm := FileAccess.open(base + ".meta.json", FileAccess.WRITE)
	fm.store_string(JSON.stringify(meta, "  "))
	fm.close()
	print("OK ", base, " ticks=", tick_count, " frames=", frame_count)
	get_tree().quit(0)


# ---------------------------------------------------------------- visual
func _build_visuals() -> void:
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.12, 0.12, 0.14)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.5, 0.5, 0.55)
	env.environment = e
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-45, 30, 0)
	add_child(sun)
	cam = Camera3D.new()
	cam.position = Vector3(1.4, 1.3, 1.2)
	add_child(cam)
	cam.look_at(Vector3(0, 1.1, 0))
	imesh = ImmediateMesh.new()
	mesh_inst = MeshInstance3D.new()
	mesh_inst.mesh = imesh
	var hm := StandardMaterial3D.new()
	hm.albedo_color = Color(0.85, 0.55, 0.25)
	hm.cull_mode = BaseMaterial3D.CULL_DISABLED
	hm.vertex_color_use_as_albedo = true
	mesh_inst.material_override = hm
	add_child(mesh_inst)
	var bm := StandardMaterial3D.new()
	bm.albedo_color = Color(0.7, 0.7, 0.75)
	for i in BodyRig.NCOL:
		var mi := MeshInstance3D.new()
		mi.material_override = bm
		add_child(mi)
		body_meshes.append(mi)
	label = Label.new()
	label.position = Vector2(10, 10)
	var layer := CanvasLayer.new()
	layer.add_child(label)
	add_child(layer)


func _unhandled_input(ev: InputEvent) -> void:
	if headless or not (ev is InputEventKey) or not ev.is_pressed():
		return
	var names: Array = (configs["configs"] as Dictionary).keys()
	var k: int = (ev as InputEventKey).keycode
	if k >= KEY_1 and k <= KEY_9:
		var idx := k - KEY_1
		if idx < names.size():
			_reset(String(names[idx]))
	elif k == KEY_R:
		_reset(cfg_name)


func _draw_hair() -> void:
	if hair == null:
		return
	var frac := Engine.get_physics_interpolation_fraction() if loop_mode == "physics" else 1.0
	var view := cam.global_position
	imesh.clear_surfaces()
	imesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for s in hair.n_strands:
		var st := hair.starts[s]
		var n := hair.counts[s]
		var col := Color(0.95, 0.35, 0.45) if hair.is_bang[s] == 1 else Color(0.85, 0.55, 0.25)
		for k in range(1, n):
			var a := prev_x[st + k - 1].lerp(hair.x[st + k - 1], frac)
			var b := prev_x[st + k].lerp(hair.x[st + k], frac)
			var side := (b - a).cross(view - a).normalized() * 0.008
			imesh.surface_set_color(col)
			imesh.surface_add_vertex(a - side)
			imesh.surface_add_vertex(a + side)
			imesh.surface_add_vertex(b + side)
			imesh.surface_add_vertex(a - side)
			imesh.surface_add_vertex(b + side)
			imesh.surface_add_vertex(b - side)
	imesh.surface_end()
	for i in BodyRig.NCOL:
		var mi := body_meshes[i]
		var r := body.col_r[i]
		if r <= 0.0:
			mi.visible = false
			continue
		if body.col_type[i] == 0:
			var sm := SphereMesh.new()
			sm.radius = r
			sm.height = 2.0 * r
			mi.mesh = sm
			mi.transform = Transform3D(Basis.IDENTITY, body.col_a[i])
		else:
			var a: Vector3 = body.col_a[i]
			var b: Vector3 = body.col_b[i]
			var cm := CapsuleMesh.new()
			cm.radius = r
			cm.height = (b - a).length() + 2.0 * r
			mi.mesh = cm
			var y := (b - a).normalized()
			var xx := y.cross(Vector3(0, 0, 1))
			if xx.length_squared() < 1e-6:
				xx = y.cross(Vector3(1, 0, 0))
			xx = xx.normalized()
			var z := xx.cross(y)
			mi.transform = Transform3D(Basis(xx, y, z), (a + b) * 0.5)
	label.text = "%s  t=%.2f s  pen=%.1f mm  dobra=%.0f°  farpa=%.0f°  olhos=%d   [1..9 troca, R reinicia]" % [cfg_name, sim_t, hair.m_pen * 1000.0, hair.m_kink, hair.m_free_tip, hair.m_eye]
