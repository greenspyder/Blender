extends Node3D
## Cena principal do sandbox: monta mundo, esqueleto, malhas skinnadas, driver
## de jiggle, franja solta, colisores GodotPhysics, UI e o executor de testes.
##
## Execução headless (relatório + sair):
##   godot --headless --path . --import            (1ª vez: gera o cache de classes)
##   godot --headless --path . --fixed-fps 60 -- --run-tests

const CLOTH_THICKNESS := 0.003
const STRAND_SUBSTEPS := 4
const FRILL_RING := 8
const FRILL_SEGS: Array[int] = [16, 17, 18, 19, 20]
const MASS_NAMES: Array[String] = ["chest.L", "chest.R", "pelvis.L", "pelvis.R"]
const CAMERA_OFFSET := Vector3(0.85, 1.3, 1.25)
const CAMERA_TARGET := Vector3(0.0, 1.12, 0.0)

var params := JiggleParams.new()
var skeleton: Skeleton3D
var driver: JiggleBoneDriver
var strands: LooseStrands
var probe := ClipProbe.new()
var metrics := JiggleMetrics.new()
var camera: Camera3D
var cloth_instance: MeshInstance3D
var mass_instances: Array[MeshInstance3D] = []
var colliders: Array[AnimatableBody3D] = []

var running_test: String = ""
var test_frame: int = 0
var test_queue: Array[String] = []
var results: Dictionary = {}
var headless_mode: bool = false
var measure_enabled: bool = true
var free_pos := Vector3.ZERO
var free_yaw: float = 0.0
var last_clip: Dictionary = {}

var _cost_window := PackedFloat32Array()
var _ui_counter: int = 0
var _lbl_derived: Label
var _lbl_stats: Label
var _lbl_report: Label
var _sliders: Dictionary = {}


func _ready() -> void:
	headless_mode = OS.get_cmdline_user_args().has("--run-tests")
	_build_world()
	_build_body()
	if not headless_mode:
		_build_ui()
	if headless_mode:
		print(_engine_info())
		test_queue = BodyMotion.TESTS.duplicate()
		_start_next_test()


# ------------------------------------------------------------------ montagem

func _build_world() -> void:
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.13, 0.14, 0.16)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.55, 0.57, 0.62)
	e.ambient_light_energy = 0.6
	env.environment = e
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-40.0, 35.0, 0.0)
	sun.shadow_enabled = true
	add_child(sun)
	camera = Camera3D.new()
	camera.fov = 40.0
	add_child(camera)
	camera.global_position = CAMERA_OFFSET
	camera.look_at(CAMERA_TARGET)
	# Chão (GodotPhysics).
	var floor_body := StaticBody3D.new()
	var floor_shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(20.0, 0.2, 20.0)
	floor_shape.shape = box
	floor_shape.position.y = -0.1
	floor_body.add_child(floor_shape)
	var floor_mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(20.0, 20.0)
	floor_mesh.mesh = plane
	var floor_mat := StandardMaterial3D.new()
	floor_mat.albedo_color = Color(0.3, 0.31, 0.33)
	floor_mesh.material_override = floor_mat
	floor_body.add_child(floor_mesh)
	add_child(floor_body)


func _make_material(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.6
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


func _add_skinned(mesh: ArrayMesh, material: Material, skin: Skin) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = material
	skeleton.add_child(mi)
	mi.skin = skin
	mi.skeleton = NodePath("..")
	mi.extra_cull_margin = 2.0
	return mi


func _build_body() -> void:
	skeleton = Skeleton3D.new()
	skeleton.name = "Skeleton3D"
	add_child(skeleton)
	BodyRig.build(skeleton)
	var skin := SkinMeshBuilder.make_skin(skeleton)

	var torso_mat := _make_material(Color(0.62, 0.64, 0.68))
	for b in BodyRig.BOXES:
		_add_skinned(SkinMeshBuilder.build_box(b[1], b[2], b[0]), torso_mat, skin)

	var mass_mat := _make_material(Color(0.86, 0.66, 0.55))
	var probe_masses: Array[Dictionary] = []
	for i in BodyRig.JIGGLE.size():
		var bone := BodyRig.JIGGLE[i]
		var shape := BodyRig.shape_of(bone)
		var data := SkinMeshBuilder.build_mass(shape, bone, BodyRig.PARENT[bone], skeleton.get_bone_global_rest(bone))
		mass_instances.append(_add_skinned(data["mesh"], mass_mat, skin))
		probe_masses.append({"index": i, "bone": bone, "parent": BodyRig.PARENT[bone], "shape": shape, "data": data})

	var cloth := SkinMeshBuilder.build_cloth(BodyRig.SHAPE_CHEST, 4, BodyRig.CHEST, skeleton.get_bone_global_rest(4), CLOTH_THICKNESS)
	var cloth_mat := _make_material(Color(0.22, 0.42, 0.85))
	cloth_instance = _add_skinned(cloth["mesh"], cloth_mat, skin)

	driver = JiggleBoneDriver.new()
	driver.name = "JiggleBoneDriver"
	driver.params = params
	add_child(driver)
	var lengths := PackedFloat32Array()
	for bone in BodyRig.JIGGLE:
		lengths.append(BodyRig.rest_length_of(bone))
	driver.setup(skeleton, PackedInt32Array(BodyRig.JIGGLE), lengths)

	var roots := PackedVector3Array()
	var root_w := PackedFloat32Array()
	var cloth_local: PackedVector3Array = cloth["local"]
	var cloth_w: PackedFloat32Array = cloth["weights"]
	for j in FRILL_SEGS:
		var idx := FRILL_RING * (SkinMeshBuilder.SEGS + 1) + j
		roots.append(cloth_local[idx])
		root_w.append(cloth_w[idx])
	strands = LooseStrands.new()
	strands.name = "LooseStrands"
	add_child(strands)
	strands.setup(driver, 0, roots, root_w, BodyRig.SHAPE_CHEST, CLOTH_THICKNESS, Color(0.95, 0.85, 0.3))

	probe.setup(probe_masses, cloth, 0)

	# Colisores do tronco no GodotPhysics (seguem os ossos; interação com a cena).
	for b in BodyRig.BOXES:
		var body := AnimatableBody3D.new()
		body.sync_to_physics = false
		var cs := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = b[1] * 2.0
		cs.shape = shape
		body.add_child(cs)
		body.set_meta("bone", b[0])
		body.set_meta("offset", b[2] - skeleton.get_bone_global_rest(b[0]).origin)
		add_child(body)
		colliders.append(body)
	_sync_colliders()


func _sync_colliders() -> void:
	for body in colliders:
		var bone: int = body.get_meta("bone")
		var offset: Vector3 = body.get_meta("offset")
		body.global_transform = driver.bone_global(bone) * Transform3D(Basis.IDENTITY, offset)


# ------------------------------------------------------------------ loop

func _physics_process(dt: float) -> void:
	var pos := free_pos
	var yaw := free_yaw
	var impulse_now := false
	if running_test != "":
		var s := BodyMotion.sample(running_test, float(test_frame + 1) * dt)
		pos = s["pos"]
		yaw = s["yaw"]
		impulse_now = running_test == "impulse" and test_frame == int(BodyMotion.EVENT["impulse"] * Engine.physics_ticks_per_second)
	else:
		_free_control(dt)
		pos = free_pos
		yaw = free_yaw
	skeleton.set_bone_pose_position(BodyRig.ROOT, pos)
	skeleton.set_bone_pose_rotation(BodyRig.ROOT, Quaternion(Vector3.UP, yaw))
	if impulse_now:
		driver.add_impulse_all(BodyMotion.IMPULSE)

	var t0 := Time.get_ticks_usec()
	driver.step(dt)
	strands.step(dt, STRAND_SUBSTEPS)
	var cost := float(Time.get_ticks_usec() - t0)
	_sync_colliders()
	_cost_window.append(cost)
	if _cost_window.size() > 120:
		_cost_window.remove_at(0)

	if running_test != "":
		_record_test_frame(dt, cost)
	elif measure_enabled and not headless_mode:
		last_clip = probe.measure(driver, strands)

	if camera != null:
		camera.global_position = CAMERA_OFFSET + Vector3(pos.x, 0.0, pos.z)
		camera.look_at(CAMERA_TARGET + Vector3(pos.x, 0.0, pos.z))
	_ui_counter += 1
	if _lbl_stats != null and _ui_counter % 6 == 0:
		_refresh_stats()


func _free_control(dt: float) -> void:
	if headless_mode:
		return
	var v := Vector3.ZERO
	if Input.is_key_pressed(KEY_LEFT):
		v.x -= 1.0
	if Input.is_key_pressed(KEY_RIGHT):
		v.x += 1.0
	if Input.is_key_pressed(KEY_UP):
		v.z -= 1.0
	if Input.is_key_pressed(KEY_DOWN):
		v.z += 1.0
	free_pos += v * dt  # 1 m/s, começa e para instantaneamente ao soltar a tecla
	if Input.is_key_pressed(KEY_Q):
		free_yaw += 2.0 * dt
	if Input.is_key_pressed(KEY_E):
		free_yaw -= 2.0 * dt


# ------------------------------------------------------------------ testes

func _start_single(test: String) -> void:
	test_queue = [test]
	_start_next_test()


func _start_all() -> void:
	results.clear()
	test_queue = BodyMotion.TESTS.duplicate()
	_start_next_test()


func _start_next_test() -> void:
	if test_queue.is_empty():
		running_test = ""
		_on_all_done()
		return
	running_test = test_queue.pop_front()
	test_frame = 0
	var s := BodyMotion.sample(running_test, 0.0)
	skeleton.set_bone_pose_position(BodyRig.ROOT, s["pos"])
	skeleton.set_bone_pose_rotation(BodyRig.ROOT, Quaternion(Vector3.UP, s["yaw"]))
	free_pos = Vector3.ZERO
	free_yaw = 0.0
	driver.reset_all()
	strands.reset()
	metrics.begin(running_test, PackedStringArray(MASS_NAMES))


func _record_test_frame(dt: float, cost: float) -> void:
	var t := float(test_frame) * dt
	for i in driver.springs.size():
		var sp := driver.springs[i]
		var disp := sp.tip_local - sp.tip_rest_local()
		metrics.record(i, t, disp, sp.swing_degrees, sp.tip_local, sp.limit_hit)
	metrics.cost_us.append(cost)
	if measure_enabled:
		var m0 := Time.get_ticks_usec()
		last_clip = probe.measure(driver, strands)
		metrics.measure_us.append(float(Time.get_ticks_usec() - m0))
		metrics.add_clip(last_clip)
	test_frame += 1
	if test_frame >= int(BodyMotion.TEST_LEN[running_test] * Engine.physics_ticks_per_second):
		var summary := metrics.summary(BodyMotion.EVENT[running_test])
		results[running_test] = summary
		var text := _format_test(summary)
		print(text)
		if _lbl_report != null:
			_lbl_report.text = text
		_start_next_test()


func _on_all_done() -> void:
	if results.is_empty():
		return
	var md := _format_report()
	_save_text("user://jiggle_report.md", md)
	_save_text("user://jiggle_report.json", JSON.stringify({"engine": _engine_info(), "params": _params_dict(), "results": results}, "  "))
	print(md)
	print("Relatórios salvos em: ", ProjectSettings.globalize_path("user://"))
	if _lbl_report != null and results.size() > 1:
		_lbl_report.text = md
	if headless_mode:
		get_tree().quit()


func _save_text(path: String, text: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f != null:
		f.store_string(text)
		f.close()


# ------------------------------------------------------------------ relatório

func _engine_info() -> String:
	return "Godot %s | física 3D: %s | %d Hz | sub-passos jiggle: %.0f Hz" % [
		Engine.get_version_info().get("string", "?"),
		str(ProjectSettings.get_setting("physics/3d/physics_engine", "?")),
		Engine.physics_ticks_per_second, driver.substep_hz if driver != null else 0.0]


func _params_dict() -> Dictionary:
	return {
		"mass_kg": params.mass, "stiffness_N_m": params.stiffness, "damping_ratio": params.damping_ratio,
		"fn_hz": params.natural_frequency_hz(), "axial_multiplier": params.axial_multiplier,
		"gravity_scale": params.gravity_scale, "swing_rotation": params.swing_rotation,
		"max_displacement_m": params.max_displacement, "cone_deg": params.cone_degrees,
		"length_range": [params.length_min, params.length_max], "cloth_thickness_m": CLOTH_THICKNESS,
	}


func _fmt(x: Variant, digits: int = 2) -> String:
	if typeof(x) == TYPE_FLOAT:
		if is_nan(x):
			return "n/d"
		return String.num(x, digits)
	return str(x)


func _format_test(s: Dictionary) -> String:
	var lines := PackedStringArray()
	var test: String = s["test"]
	lines.append("== %s ==" % BodyMotion.LABEL.get(test, test))
	var masses: Dictionary = s["masses"]
	for mass_name in masses:
		var m: Dictionary = masses[mass_name]
		if test == "impulse":
			lines.append("  %s: f=%s Hz  zeta~%s  pico=%s mm  assenta(1mm)=%s s" % [mass_name, _fmt(m["freq_hz"], 3), _fmt(m["zeta_est"], 3), _fmt(m["peak_mm"], 1), _fmt(m["settle_1mm_s"], 2)])
		else:
			lines.append("  %s: lag=%s mm/%s°  overshoot=%s mm/%s°" % [mass_name, _fmt(m["lag_mm"], 1), _fmt(m["lag_deg"], 1), _fmt(m["overshoot_mm"], 1), _fmt(m["overshoot_deg"], 1)])
	lines.append("  inversões=%d  limites=%s" % [s["inversions"], str(s["limit_frames"])])
	lines.append("  clipping (soma em %d quadros): %s" % [s["clip_frames"], str(s["clip"])])
	lines.append("  folga mín. roupa=%s mm  franja=%s mm" % [_fmt(s["cloth_min_gap_mm"], 2), _fmt(s["frill_min_gap_mm"], 2)])
	var c: Dictionary = s["cost_solver_plus_strands"]
	lines.append("  CPU solver+franja: média %s ms  p95 %s ms  máx %s ms" % [_fmt(c["mean_ms"], 3), _fmt(c["p95_ms"], 3), _fmt(c["max_ms"], 3)])
	return "\n".join(lines)


func _format_report() -> String:
	var out := PackedStringArray()
	out.append("# Relatório do sandbox de jiggle")
	out.append(_engine_info())
	out.append("")
	out.append("Parâmetros: " + JSON.stringify(_params_dict()))
	out.append("")
	for test in BodyMotion.TESTS:
		if results.has(test):
			out.append(_format_test(results[test]))
			out.append("")
	return "\n".join(out)


# ------------------------------------------------------------------ UI

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(10, 10)
	layer.add_child(panel)
	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 8)
	panel.add_child(margin)
	var vb := VBoxContainer.new()
	vb.custom_minimum_size = Vector2(430, 0)
	margin.add_child(vb)
	var title := Label.new()
	title.text = "Jiggle + roupa justa  (setas: mover, Q/E: girar, Espaço: impulso)"
	vb.add_child(title)

	_add_slider(vb, "Rigidez (N/m)", 5.0, 300.0, 0.05, params.stiffness, func(v: float) -> void: params.stiffness = v)
	_add_slider(vb, "Amortecimento ζ", 0.0, 1.0, 0.01, params.damping_ratio, func(v: float) -> void: params.damping_ratio = v)
	_add_slider(vb, "Massa (kg)", 0.05, 2.0, 0.01, params.mass, func(v: float) -> void: params.mass = v)
	_add_slider(vb, "Rotação do balanço", 0.0, 1.0, 0.01, params.swing_rotation, func(v: float) -> void: params.swing_rotation = v)
	_add_slider(vb, "Gravidade", 0.0, 1.0, 0.01, params.gravity_scale, func(v: float) -> void: params.gravity_scale = v)
	_lbl_derived = Label.new()
	vb.add_child(_lbl_derived)
	var tune := Button.new()
	tune.text = "Ajustar rigidez para 1,75 Hz com a massa atual"
	tune.pressed.connect(func() -> void:
		params.stiffness = JiggleParams.stiffness_for(1.75, params.mass)
		var sl: HSlider = _sliders["Rigidez (N/m)"]
		sl.value = params.stiffness)
	vb.add_child(tune)

	var grid := GridContainer.new()
	grid.columns = 2
	vb.add_child(grid)
	for test in BodyMotion.TESTS:
		var b := Button.new()
		b.text = BodyMotion.LABEL[test]
		b.pressed.connect(_start_single.bind(test))
		grid.add_child(b)
	var all := Button.new()
	all.text = "Rodar TODOS os testes"
	all.pressed.connect(_start_all)
	grid.add_child(all)
	var rst := Button.new()
	rst.text = "Reset"
	rst.pressed.connect(func() -> void:
		running_test = ""
		test_queue.clear()
		free_pos = Vector3.ZERO
		free_yaw = 0.0
		skeleton.set_bone_pose_position(BodyRig.ROOT, Vector3.ZERO)
		skeleton.set_bone_pose_rotation(BodyRig.ROOT, Quaternion.IDENTITY)
		driver.reset_all()
		strands.reset())
	grid.add_child(rst)

	var cb_measure := CheckBox.new()
	cb_measure.text = "Medir clipping na CPU (fora do orçamento)"
	cb_measure.button_pressed = measure_enabled
	cb_measure.toggled.connect(func(on: bool) -> void: measure_enabled = on)
	vb.add_child(cb_measure)
	var cb_cloth := CheckBox.new()
	cb_cloth.text = "Mostrar roupa"
	cb_cloth.button_pressed = true
	cb_cloth.toggled.connect(func(on: bool) -> void:
		cloth_instance.visible = on
		strands.visible = on)
	vb.add_child(cb_cloth)

	_lbl_stats = Label.new()
	vb.add_child(_lbl_stats)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(430, 260)
	vb.add_child(scroll)
	_lbl_report = Label.new()
	_lbl_report.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lbl_report.custom_minimum_size = Vector2(410, 0)
	_lbl_report.add_theme_font_size_override("font_size", 12)
	scroll.add_child(_lbl_report)
	_refresh_derived()


func _add_slider(parent: Control, label: String, lo: float, hi: float, step: float, value: float, setter: Callable) -> void:
	var hb := HBoxContainer.new()
	parent.add_child(hb)
	var l := Label.new()
	l.text = label
	l.custom_minimum_size = Vector2(150, 0)
	hb.add_child(l)
	var s := HSlider.new()
	s.min_value = lo
	s.max_value = hi
	s.step = step
	s.value = value
	s.custom_minimum_size = Vector2(190, 0)
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hb.add_child(s)
	var v := Label.new()
	v.custom_minimum_size = Vector2(60, 0)
	v.text = String.num(value, 2)
	hb.add_child(v)
	s.value_changed.connect(func(x: float) -> void:
		setter.call(x)
		v.text = String.num(x, 2)
		_refresh_derived())
	_sliders[label] = s


func _refresh_derived() -> void:
	if _lbl_derived == null:
		return
	_lbl_derived.text = "fn = %.3f Hz | fd = %.3f Hz | c = %.2f N·s/m" % [
		params.natural_frequency_hz(), params.damped_frequency_hz(), params.damping_coefficient(params.stiffness)]


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE:
		driver.add_impulse_all(BodyMotion.IMPULSE)


func _refresh_stats() -> void:
	var sum := 0.0
	var mx := 0.0
	for c in _cost_window:
		sum += c
		mx = maxf(mx, c)
	var avg := sum / maxf(1.0, float(_cost_window.size()))
	var angles := PackedStringArray()
	for i in driver.springs.size():
		angles.append("%s %.1f°" % [MASS_NAMES[i], driver.springs[i].swing_degrees])
	var clip_txt := "medição desligada"
	if measure_enabled and not last_clip.is_empty():
		clip_txt = "roupa∈massa=%d  massa fura roupa=%d  franja∈massa=%d  massa∈tronco=%d  folga roupa=%.2f mm" % [
			last_clip["cloth_in_mass"], last_clip["mass_out_cloth"], last_clip["frill_in_mass"],
			last_clip["mass_in_torso"], last_clip["cloth_min_gap_mm"]]
	_lbl_stats.text = "CPU solver+franja: %.3f ms (máx %.3f, janela 2 s)\n%s\n%s\n%s" % [
		avg / 1000.0, mx / 1000.0, "  ".join(angles), clip_txt,
		("rodando: " + running_test) if running_test != "" else "modo livre"]
