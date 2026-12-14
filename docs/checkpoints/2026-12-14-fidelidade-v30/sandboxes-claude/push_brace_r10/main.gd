extends Node3D
## Cena interativa: controles ao vivo dos parâmetros principais e leituras das métricas.
## Teclas: R = reiniciar teste, S = zerar referência de deslizamento dos pés.

const Sandbox := preload("res://sandbox/sandbox.gd")

## [chave, mín, máx, passo, reinicia?]
const SLIDERS := [
	["k_ang", 20.0, 3000.0, 10.0, false],
	["w_leg", 0.0, 3.0, 0.05, false],
	["w_arm", 0.0, 3.0, 0.05, false],
	["w_spine", 0.0, 4.0, 0.05, false],
	["torque_limit", 0.0, 2000.0, 10.0, false],
	["k_lin", 0.0, 12000.0, 50.0, false],
	["c_lin", 0.0, 2000.0, 10.0, false],
	["lin_torso_share", 0.0, 1.0, 0.05, false],
	["ff_frac", 0.0, 2.0, 0.05, false],
	["com_gain", 0.0, 4000.0, 50.0, false],
	["com_damp", 0.0, 600.0, 10.0, false],
	["com_offset", -0.1, 0.2, 0.005, false],
	["brace_lean_deg", 0.0, 25.0, 0.5, false],
	["push_dist", 0.0, 0.2, 0.005, false],
	["foot_friction", 0.0, 2.0, 0.05, false],
	["load_k", 200.0, 30000.0, 100.0, false],
	["stagger", 0.0, 0.4, 0.01, true],
	["pelvis_drop", 0.0, 0.15, 0.005, true],
]
const TOGGLES := [
	["spd", false], ["lin_spd", false], ["leg_ik", false], ["ff_arms", false],
	["gravity_comp", false], ["foot_rough", false], ["native_spring", true], ["joint_limits", true],
]

var cfg: Dictionary = {}
var sb = null   # instância de sandbox.gd (sem tipo estático para acessar cfg/live)
var readout: Label
var widgets: Dictionary = {}


func _ready() -> void:
	cfg = Sandbox.DEFAULTS.duplicate(true)
	cfg["interactive"] = true
	cfg["t_total"] = 1.0e9

	var cam := Camera3D.new()
	cam.position = Vector3(0.7, 1.1, 3.0)
	add_child(cam)
	cam.look_at(Vector3(0.35, 0.85, 0.0))
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 30, 0)
	sun.shadow_enabled = true
	add_child(sun)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.12, 0.13, 0.15)
	env.environment.ambient_light_color = Color(0.6, 0.6, 0.65)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	add_child(env)

	_build_ui()
	_reset()


func _reset() -> void:
	if sb:
		sb.queue_free()
		sb = null
	sb = Sandbox.new()
	sb.setup(cfg)
	add_child(sb)


func _set_param(key: String, v: Variant, needs_reset: bool) -> void:
	cfg[key] = v
	if needs_reset:
		_reset()
	elif sb:
		sb.cfg[key] = v
		sb.apply_live()


func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(8, 8)
	panel.custom_minimum_size = Vector2(380, 0)
	layer.add_child(panel)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(380, 680)
	panel.add_child(scroll)
	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(vb)

	readout = Label.new()
	readout.add_theme_font_size_override("font_size", 13)
	vb.add_child(readout)

	var hb := HBoxContainer.new()
	vb.add_child(hb)
	var b_reset := Button.new()
	b_reset.text = "Reiniciar (R)"
	b_reset.pressed.connect(_reset)
	hb.add_child(b_reset)
	var b_def := Button.new()
	b_def.text = "Baseline"
	b_def.pressed.connect(_load_preset.bind({}))
	hb.add_child(b_def)
	var b_win := Button.new()
	b_win.text = "Vencedora"
	b_win.pressed.connect(_load_winner)
	hb.add_child(b_win)

	for s in SLIDERS:
		var key: String = s[0]
		var row := HBoxContainer.new()
		var lab := Label.new()
		lab.text = key + (" *" if s[4] else "")
		lab.custom_minimum_size = Vector2(130, 0)
		row.add_child(lab)
		var sl := HSlider.new()
		sl.min_value = s[1]
		sl.max_value = s[2]
		sl.step = s[3]
		sl.value = float(cfg[key])
		sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(sl)
		var val := Label.new()
		val.custom_minimum_size = Vector2(70, 0)
		val.text = str(snappedf(sl.value, s[3]))
		row.add_child(val)
		var needs: bool = s[4]
		sl.value_changed.connect(func(v: float) -> void:
			val.text = str(snappedf(v, sl.step))
			_set_param(key, v, needs))
		vb.add_child(row)
		widgets[key] = sl
	for tg in TOGGLES:
		var key: String = tg[0]
		var cb := CheckBox.new()
		cb.text = key + (" *" if tg[1] else "")
		cb.button_pressed = bool(cfg[key])
		var needs: bool = tg[1]
		cb.toggled.connect(func(on: bool) -> void: _set_param(key, on, needs))
		vb.add_child(cb)
		widgets[key] = cb
	var hint := Label.new()
	hint.text = "* = reinicia o teste ao mudar. S = zera ref. de deslizamento."
	vb.add_child(hint)


func _load_preset(p: Dictionary) -> void:
	cfg = Sandbox.DEFAULTS.duplicate(true)
	cfg["interactive"] = true
	cfg["t_total"] = 1.0e9
	cfg.merge(p, true)
	for key in widgets.keys():
		var w: Control = widgets[key]
		if w is HSlider:
			(w as HSlider).set_value_no_signal(float(cfg[key]))
		elif w is CheckBox:
			(w as CheckBox).set_pressed_no_signal(bool(cfg[key]))
	_reset()


func _load_winner() -> void:
	for path in ["res://results/winner.json", "user://results/winner.json"]:
		if FileAccess.file_exists(path):
			var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
			if data is Dictionary:
				_load_preset(data)
				return
	push_warning("winner.json não encontrado: rode o benchmark primeiro.")


func _unhandled_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k and k.pressed and not k.echo:
		if k.keycode == KEY_R:
			_reset()
		elif k.keycode == KEY_S and sb:
			sb.reset_slip()


func _process(_delta: float) -> void:
	if not sb or not readout:
		return
	var L: Dictionary = sb.live
	if L.is_empty():
		return
	var target := float(cfg.target_disp)
	var d := float(L.disp)
	readout.text = "t = %.1f s   alvo pelve: %.0f%%\ndesloc. útil: %.4f m  (alvo %.3f) %s\ndesliz. pés: %.1f mm\nerro pelve: %.1f mm   erro juntas: %.2f°\nsat. torque: %.0f%%   ω_max: %.2f rad/s\nCPU controle: %.3f ms   física: %.3f ms%s" % [
		float(L.t), float(sb.push_s) * 100.0, d, target, "✔" if d >= target else "✘",
		float(L.slip) * 1000.0, float(L.perr) * 1000.0, rad_to_deg(float(L.jerr)),
		float(L.sat) * 100.0, float(L.wmax), float(L.ctrl_ms), float(L.phys_ms),
		"\n*** EXPLOSÃO DETECTADA ***" if bool(L.exploded) else ""]
