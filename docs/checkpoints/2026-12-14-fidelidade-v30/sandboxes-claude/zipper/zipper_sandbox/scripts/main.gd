extends Node3D
## Cena do sandbox: cria câmera, luz, tronco procedural, malhas e UI em código.
## Controles: slider de abertura 0..1, auto abrir/fechar, sentido do zíper,
## impulso no tronco, balanço contínuo, métricas de clipping ao vivo.

const RigScript := preload("res://scripts/core/zipper_rig.gd")
const MetricsScript := preload("res://scripts/core/clip_metrics.gd")
const SpringScript := preload("res://scripts/core/soft_mass_spring.gd")

const AUTO_OPEN_TIME := 1.6     # s para ir de 0 a 1
const AUTO_HOLD_TIME := 2.5     # s parado em cada extremo
const METRICS_EVERY := 6        # frames entre medições ao vivo (custam caro em GDScript)

var rig: RigScript = RigScript.new()
var torso: Node3D
var body_mesh := ArrayMesh.new()
var cloth_mesh := ArrayMesh.new()
var body_arrays: Array = []
var cloth_arrays: Array = []
var zipper_pull: MeshInstance3D

var progress := 0.0
var auto_mode := false
var auto_target := 1.0
var auto_hold := 0.0
var sway := false
var t_accum := 0.0
var torso_off := Vector3.ZERO
var torso_vel := Vector3.ZERO
var metrics_on := false
var frame_count := 0
var last_metrics := {}
var cpu_ms_ema := 0.0
var cpu_ms_max := 0.0

var slider: HSlider
var info: Label


func _ready() -> void:
	rig.build()
	rig.settle(600, 1.0 / 60.0)
	_build_world()
	_build_meshes()
	_build_ui()


# ---------------------------------------------------------------- mundo
func _build_world() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.09, 0.10, 0.12)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.55, 0.58, 0.65)
	env.ambient_light_energy = 0.6
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-35.0, 25.0, 0.0)
	sun.light_energy = 1.2
	add_child(sun)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-10.0, -140.0, 0.0)
	fill.light_energy = 0.35
	add_child(fill)

	torso = Node3D.new()
	torso.name = "Torso"
	add_child(torso)

	var cam := Camera3D.new()
	cam.fov = 40.0
	add_child(cam)
	cam.look_at_from_position(Vector3(0.25, 0.42, 0.95), Vector3(0.0, 0.30, 0.0), Vector3.UP)
	cam.current = true


func _build_meshes() -> void:
	var s := rig.surface
	var body_mat := StandardMaterial3D.new()
	body_mat.albedo_color = Color(0.80, 0.76, 0.72)   # argila neutra
	body_mat.roughness = 0.75
	body_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var body_mi := MeshInstance3D.new()
	body_mi.mesh = body_mesh
	body_mi.material_override = body_mat
	torso.add_child(body_mi)

	var cloth_mat := StandardMaterial3D.new()
	cloth_mat.vertex_color_use_as_albedo = true
	cloth_mat.roughness = 0.9
	cloth_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var cloth_mi := MeshInstance3D.new()
	cloth_mi.mesh = cloth_mesh
	cloth_mi.material_override = cloth_mat
	torso.add_child(cloth_mi)

	body_arrays.resize(Mesh.ARRAY_MAX)
	body_arrays[Mesh.ARRAY_INDEX] = s.indices
	cloth_arrays.resize(Mesh.ARRAY_MAX)
	cloth_arrays[Mesh.ARRAY_INDEX] = rig.opening.indices
	cloth_arrays[Mesh.ARRAY_COLOR] = rig.opening.cloth_colors
	cloth_arrays[Mesh.ARRAY_TEX_UV] = rig.opening.cloth_uv

	zipper_pull = MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.012, 0.022, 0.006)
	zipper_pull.mesh = box
	var zm := StandardMaterial3D.new()
	zm.albedo_color = Color(0.85, 0.80, 0.55)
	zm.metallic = 0.8
	zm.roughness = 0.3
	zipper_pull.material_override = zm
	torso.add_child(zipper_pull)
	_commit_meshes()


func _commit_meshes() -> void:
	var s := rig.surface
	body_arrays[Mesh.ARRAY_VERTEX] = s.pos
	body_arrays[Mesh.ARRAY_NORMAL] = s.nrm
	body_mesh.clear_surfaces()
	body_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, body_arrays)

	var op := rig.opening
	cloth_arrays[Mesh.ARRAY_VERTEX] = op.cloth_pos
	cloth_arrays[Mesh.ARRAY_NORMAL] = op.cloth_nrm
	cloth_mesh.clear_surfaces()
	cloth_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, cloth_arrays)

	var y := op.slider_y(progress)
	var z := s.radius_z * s.row_scale(y) + op.offset + 0.004
	zipper_pull.position = Vector3(0.0, y, z)
	zipper_pull.visible = progress < 0.999


# ---------------------------------------------------------------- UI
func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(12, 12)
	layer.add_child(panel)
	var box := VBoxContainer.new()
	box.custom_minimum_size = Vector2(300, 0)
	panel.add_child(box)

	var title := Label.new()
	title.text = "Abertura (0 = fechado, 1 = aberto)"
	box.add_child(title)
	slider = HSlider.new()
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.001
	slider.value_changed.connect(_on_slider)
	box.add_child(slider)

	var auto_btn := CheckButton.new()
	auto_btn.text = "Animação automática abrir/fechar"
	auto_btn.toggled.connect(_on_auto)
	box.add_child(auto_btn)

	var dir := OptionButton.new()
	dir.add_item("Zíper de cima para baixo")
	dir.add_item("Zíper de baixo para cima")
	dir.item_selected.connect(_on_dir)
	box.add_child(dir)

	var kick := Button.new()
	kick.text = "Impulso no tronco"
	kick.pressed.connect(_on_kick)
	box.add_child(kick)

	var sway_btn := CheckButton.new()
	sway_btn.text = "Balanço contínuo do tronco"
	sway_btn.toggled.connect(_on_sway)
	box.add_child(sway_btn)

	var met := CheckButton.new()
	met.text = "Métricas de clipping ao vivo (lento)"
	met.toggled.connect(_on_metrics)
	box.add_child(met)

	info = Label.new()
	info.add_theme_font_size_override("font_size", 13)
	box.add_child(info)


func _on_slider(v: float) -> void:
	if not auto_mode:
		progress = v


func _on_auto(on: bool) -> void:
	auto_mode = on
	auto_target = 0.0 if progress > 0.5 else 1.0
	auto_hold = 0.0


func _on_dir(i: int) -> void:
	rig.opening.top_down = (i == 0)


func _on_kick() -> void:
	torso_vel += Vector3(0.0, 0.6, 0.3)


func _on_sway(on: bool) -> void:
	sway = on


func _on_metrics(on: bool) -> void:
	metrics_on = on
	last_metrics = {}


# ---------------------------------------------------------------- loop
func _physics_process(delta: float) -> void:
	t_accum += delta
	_update_auto(delta)

	# tronco: mola criticamente amortecida até o alvo (balanço opcional) + impulsos
	var target := Vector3.ZERO
	if sway:
		target = Vector3(0.03 * sin(TAU * 0.8 * t_accum), 0.02 * sin(TAU * 1.6 * t_accum), 0.0)
	var w := 12.0
	var v_old := torso_vel
	torso_vel += (w * w * (target - torso_off) - 2.0 * w * torso_vel) * delta
	torso_off += torso_vel * delta
	torso.position = torso_off
	var a_world := (torso_vel - v_old) / delta
	var a_local := torso.global_transform.basis.inverse() * a_world

	var t0 := Time.get_ticks_usec()
	rig.step(delta, progress, a_local)
	_commit_meshes()
	var ms := float(Time.get_ticks_usec() - t0) / 1000.0
	cpu_ms_ema = lerpf(cpu_ms_ema, ms, 0.05)
	cpu_ms_max = maxf(cpu_ms_max * 0.999, ms)

	frame_count += 1
	if metrics_on and frame_count % METRICS_EVERY == 0:
		last_metrics = MetricsScript.measure(rig.surface, rig.opening, 1.9, false)
	_update_info()


func _update_auto(delta: float) -> void:
	if not auto_mode:
		return
	if auto_hold > 0.0:
		auto_hold -= delta
		return
	progress = move_toward(progress, auto_target, delta / AUTO_OPEN_TIME)
	if is_equal_approx(progress, auto_target):
		auto_target = 1.0 - auto_target
		auto_hold = AUTO_HOLD_TIME
	slider.set_value_no_signal(progress)


func _update_info() -> void:
	var s0: SpringScript = rig.spring(0)
	var s1: SpringScript = rig.spring(1)
	var txt := "progresso %.3f\n" % progress
	txt += "contenção  E %.2f  D %.2f\n" % [rig.contain[0], rig.contain[1]]
	txt += "desloc. normal  E %+.1f mm  D %+.1f mm\n" % [s0.normal_disp() * 1000.0, s1.normal_disp() * 1000.0]
	txt += "limites atingidos  %d / %d\n" % [s0.clamp_events, s1.clamp_events]
	txt += "CPU sistema  %.2f ms (máx %.2f)\n" % [cpu_ms_ema, cpu_ms_max]
	if not last_metrics.is_empty():
		txt += "vértices dentro: %d\nfolga mín %.2f mm | borda %.2f mm" % [
			int(last_metrics["inside"]), float(last_metrics["min_mm"]), float(last_metrics["edge_min_mm"])]
	info.text = txt
