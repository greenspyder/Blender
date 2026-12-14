extends Node3D
## Cena interativa: controles ao vivo de todos os parâmetros usados nas rodadas R1–R14,
## leituras das métricas e preset da configuração vencedora (FG300ss) em um clique.
## Teclas: R = reiniciar, S = zerar referência de deslizamento dos pés.
## Parâmetros marcados com * reiniciam o teste ao mudar (mudam a construção do corpo ou do espaço).

const Sandbox := preload("res://sandbox/sandbox.gd")
const Final := preload("res://bench/final.gd")
const LOAD_K_CAL := 3118.0   # rigidez da carga calibrada no R1 (reproduz o sintoma de 0,0136 m)

## [chave, mín, máx, passo, reinicia?]
const SLIDERS := [
	["k_ang", 20.0, 3000.0, 10.0, false],
	["w_leg", 0.0, 3.0, 0.05, false],
	["w_arm", 0.0, 3.0, 0.05, false],
	["w_spine", 0.0, 4.0, 0.05, false],
	["torque_limit", 0.0, 2000.0, 10.0, false],
	["k_lin", 0.0, 12000.0, 50.0, false],
	["c_lin", 0.0, 2000.0, 10.0, false],
	["ff_frac", 0.0, 2.0, 0.05, false],
	["push_dist", 0.0, 0.2, 0.005, false],
	["load_k", 200.0, 30000.0, 1.0, false],
	["foot_friction", 0.0, 2.0, 0.05, false],
	["grip_limit", 0.0, 400.0, 5.0, false],
	["grip_k", 0.0, 120000.0, 1000.0, false],
	["grip_c", 0.0, 2000.0, 10.0, false],
	["fgrip_limit", 0.0, 600.0, 5.0, false],
	["fgrip_k", 0.0, 200000.0, 1000.0, false],
	["fgrip_c", 0.0, 2000.0, 10.0, false],
	["sole_r", 0.005, 0.035, 0.001, true],
	["solver_iter", 0.0, 128.0, 1.0, true],
	["pelvis_drop", 0.0, 0.15, 0.005, true],
	["stagger", 0.0, 0.4, 0.01, true],
]
const TOGGLES := [
	["spd", false], ["leg_ik", false], ["ff_arms", false], ["gravity_comp", false], ["foot_rough", false],
	["hinge_lock", true], ["rigid_ankle", true], ["diag", true], ["native_spring", true], ["joint_limits", true],
]
## [chave, opções, reinicia?]
const OPTIONS := [
	["foot_contact", ["box", "spheres", "spheres2", "capsules", "pads"], true],
	["grip_mode", ["", "fixed", "mu"], false],
]

var cfg: Dictionary = {}
var sb = null   # instância de sandbox.gd (sem tipo estático para acessar cfg/live/grip)
var readout: Label
var widgets: Dictionary = {}


func _ready() -> void:
	cfg = _base_cfg()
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


func _base_cfg() -> Dictionary:
	var c: Dictionary = Sandbox.DEFAULTS.duplicate(true)
	c["interactive"] = true
	c["t_total"] = 1.0e9
	c["load_k"] = LOAD_K_CAL
	return c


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


func _row(parent: Control, label: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	var lab := Label.new()
	lab.text = label
	lab.custom_minimum_size = Vector2(130, 0)
	row.add_child(lab)
	parent.add_child(row)
	return row


func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(8, 8)
	layer.add_child(panel)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(400, 700)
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
	var b_base := Button.new()
	b_base.text = "Baseline"
	b_base.pressed.connect(_load_preset.bind({}))
	hb.add_child(b_base)
	var b_win := Button.new()
	b_win.text = "FG300ss (vencedora)"
	b_win.tooltip_text = "Esferas r=25 mm, dobradiças, tornozelo rígido, ff 1,0, k_lin ×2, pega de mão 150 N, pega de pé 300 N k=120000. Rode o projeto a 240 ticks/s."
	b_win.pressed.connect(_load_winner)
	hb.add_child(b_win)

	for o in OPTIONS:
		var key: String = o[0]
		var opts: Array = o[1]
		var needs: bool = o[2]
		var row := _row(vb, key + (" *" if needs else ""))
		var ob := OptionButton.new()
		for item in opts:
			ob.add_item("(desligado)" if String(item) == "" else String(item))
		ob.select(maxi(opts.find(String(cfg[key])), 0))
		ob.item_selected.connect(func(i: int) -> void: _set_param(key, opts[i], needs))
		row.add_child(ob)
		widgets[key] = ob
	for s in SLIDERS:
		var key: String = s[0]
		var needs: bool = s[4]
		var row := _row(vb, key + (" *" if needs else ""))
		var sl := HSlider.new()
		sl.min_value = s[1]
		sl.max_value = s[2]
		sl.step = s[3]
		sl.value = float(cfg[key])
		sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(sl)
		var val := Label.new()
		val.custom_minimum_size = Vector2(70, 0)
		val.text = str(snappedf(sl.value, sl.step))
		row.add_child(val)
		sl.value_changed.connect(func(v: float) -> void:
			val.text = str(snappedf(v, sl.step))
			_set_param(key, int(v) if key == "solver_iter" else v, needs))
		widgets[key] = sl
	for tg in TOGGLES:
		var key: String = tg[0]
		var needs: bool = tg[1]
		var cb := CheckBox.new()
		cb.text = key + (" *" if needs else "")
		cb.button_pressed = bool(cfg[key])
		cb.toggled.connect(func(on: bool) -> void: _set_param(key, on, needs))
		vb.add_child(cb)
		widgets[key] = cb
	var hint := Label.new()
	hint.text = "* = reinicia ao mudar. grip_limit/fgrip_limit 0 = pega desligada.\nS = zera ref. de deslizamento. solver_iter 0 = valor do projeto."
	vb.add_child(hint)


func _load_preset(p: Dictionary) -> void:
	cfg = _base_cfg()
	cfg.merge(p, true)
	cfg["interactive"] = true
	cfg["t_total"] = 1.0e9
	for key in widgets.keys():
		var w: Control = widgets[key]
		if w is HSlider:
			(w as HSlider).set_value_no_signal(float(cfg[key]))
		elif w is CheckBox:
			(w as CheckBox).set_pressed_no_signal(bool(cfg[key]))
		elif w is OptionButton:
			var opts: Array = []
			for o in OPTIONS:
				if o[0] == key:
					opts = o[1]
			(w as OptionButton).select(maxi(opts.find(String(cfg[key])), 0))
	_reset()


func _load_winner() -> void:
	if Engine.physics_ticks_per_second != 240:
		push_warning("A vencedora foi validada a 240 ticks/s; o projeto está a %d." % Engine.physics_ticks_per_second)
	_load_preset(Final.winner_overrides(float(Sandbox.DEFAULTS.k_lin), 1.0e9))


func _unhandled_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k and k.pressed and not k.echo:
		if k.keycode == KEY_R:
			_reset()
		elif k.keycode == KEY_S and sb:
			sb.reset_slip()


func _grip_text(d: Dictionary, label: String) -> String:
	if d.is_empty():
		return "%s: desligada" % label
	var parts: PackedStringArray = []
	for side in ["l", "r"]:
		if not d.has(side):
			continue
		var g: Dictionary = d[side]
		var st := "ROMPEU" if bool(g["broken"]) else ("solta" if bool(g["released"]) else ("ativa" if bool(g["engaged"]) else "aguardando"))
		parts.append("%s %.0f N (%s)" % ["E" if side == "l" else "D", (g["f_prev"] as Vector2).length(), st])
	return "%s: %s" % [label, "  ".join(parts)]


func _process(_delta: float) -> void:
	if not sb or not readout:
		return
	var L: Dictionary = sb.live
	if L.is_empty():
		return
	var target := float(cfg.target_disp)
	var d := float(L.disp)
	var viol := 0
	for k in (sb.caudit as Dictionary).keys():
		viol += int(sb.caudit[k]["viol"])
	readout.text = "t = %.1f s   alvo pelve: %.0f%%   %d ticks/s\ndesloc. útil: %.4f m  (alvo %.3f) %s\ndesliz. pés máx: %.2f mm  (limite 5,0)\nerro pelve: %.1f mm   erro juntas: %.2f°\nω_max: %.2f rad/s   sat. torque: %.0f%%\n%s\n%s\nviolações da auditoria por contato: %d\nCPU controle: %.3f ms   física: %.3f ms%s" % [
		float(L.t), float(sb.push_s) * 100.0, Engine.physics_ticks_per_second, d, target, "✔" if d >= target else "✘",
		float(L.slip) * 1000.0, float(L.perr) * 1000.0, rad_to_deg(float(L.jerr)), float(L.wmax), float(L.sat) * 100.0,
		_grip_text(sb.grip, "pega mão"), _grip_text(sb.fgrip, "pega pé"), viol,
		float(L.ctrl_ms), float(L.phys_ms), "\n*** EXPLOSÃO DETECTADA ***" if bool(L.exploded) else ""]
