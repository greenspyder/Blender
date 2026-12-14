extends Node3D
## Sandbox interativo: três membros lado a lado (LBS | DQS | LBS + auxiliares) com a mesma pose.
## Controles ao vivo de ângulo e intensidade; métricas atualizadas a cada mudança.

const Cfg = preload("res://scripts/limb_config.gd")
const Builder = preload("res://scripts/limb_builder.gd")
const Metrics = preload("res://scripts/mesh_metrics.gd")
const Table = preload("res://scripts/aux_rig_table.gd")
const LimbRig = preload("res://scripts/limb_rig.gd")
const LimbView = preload("res://scripts/limb_view.gd")
const SweepRunner = preload("res://scripts/sweep_runner.gd")

var table = null
var mesh: Dictionary
var metrics = null
var views: Array = []
var aux_rig = null

var bend := 0.0
var az := 0.0
var twist := 0.0
var gain := 1.0
var dirty := true

var _out: Label
var _status: Label


func _ready() -> void:
	table = Table.new()
	if not table.load_file():
		push_error("tabela não carregou: " + table.load_error)
		return
	mesh = Builder.build_mesh()
	metrics = Metrics.new(mesh)
	_build_world()
	var specs := [
		["LBS (nativo)", LimbRig.SkinMode.LBS, false, 0],
		["DQS (CPU)", LimbRig.SkinMode.DQS, false, 0],
		["LBS + auxiliares", LimbRig.SkinMode.LBS, true, table.default_twist_count()],
	]
	var x := -1.3
	for s in specs:
		var rig = LimbRig.new(table, mesh, metrics, s[1], s[2], s[3])
		var v := LimbView.new()
		add_child(v)
		v.position = Vector3(x, 0, 0)
		v.setup(rig, s[0])
		views.append(v)
		x += 1.3
	aux_rig = views[2].rig
	_build_ui()


func _build_world() -> void:
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.11, 0.12, 0.14)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.5, 0.5, 0.55)
	env.environment = e
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-40, 35, 0)
	add_child(sun)
	var cam := Camera3D.new()
	cam.position = Vector3(0.9, 0.4, 4.6)
	add_child(cam)
	cam.look_at(Vector3(0, 0.2, 0))


func _slider(box: VBoxContainer, label: String, lo: float, hi: float, val: float, step: float, cb: Callable) -> void:
	var l := Label.new()
	l.text = "%s: %.1f" % [label, val]
	box.add_child(l)
	var s := HSlider.new()
	s.min_value = lo
	s.max_value = hi
	s.step = step
	s.value = val
	s.custom_minimum_size = Vector2(300, 0)
	s.value_changed.connect(func(v: float) -> void:
		l.text = "%s: %.1f" % [label, v]
		cb.call(v)
		dirty = true)
	box.add_child(s)


func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(10, 10)
	layer.add_child(panel)
	var box := VBoxContainer.new()
	panel.add_child(box)
	_slider(box, "Dobra do cotovelo (°)", 0, 165, bend, 1, func(v: float) -> void: bend = v)
	_slider(box, "Azimute da dobra (°)", 0, 360, az, 1, func(v: float) -> void: az = v)
	_slider(box, "Torção do punho (°)", 0, 180, twist, 1, func(v: float) -> void: twist = v)
	_slider(box, "Intensidade dos auxiliares", 0, 1, gain, 0.01, func(v: float) -> void: gain = v)
	var row := HBoxContainer.new()
	box.add_child(row)
	var tl := Label.new()
	tl.text = "Twist bones:"
	row.add_child(tl)
	var spin := SpinBox.new()
	spin.min_value = 0
	spin.max_value = 8
	spin.value = aux_rig.n_twist
	spin.value_changed.connect(func(v: float) -> void:
		aux_rig.set_twist_count(int(v))
		views[2].refresh_topology()
		dirty = true)
	row.add_child(spin)
	var opt := OptionButton.new()
	for m in ["curve", "rbf", "rot_only"]:
		opt.add_item(m)
	opt.item_selected.connect(func(i: int) -> void:
		aux_rig.solver.mode = opt.get_item_text(i)
		dirty = true)
	box.add_child(opt)
	var chk := CheckBox.new()
	chk.text = "Escala radial nos twist bones"
	chk.toggled.connect(func(on: bool) -> void:
		aux_rig.solver.twist_scale_enabled = on
		dirty = true)
	box.add_child(chk)
	var bsweep := Button.new()
	bsweep.text = "Varredura -> results/godot_*.csv"
	bsweep.pressed.connect(_run_sweep)
	box.add_child(bsweep)
	var bbench := Button.new()
	bbench.text = "Benchmark -> results/godot_bench.csv"
	bbench.pressed.connect(_run_bench)
	box.add_child(bbench)
	_status = Label.new()
	box.add_child(_status)
	_out = Label.new()
	var mono := SystemFont.new()
	mono.font_names = PackedStringArray(["DejaVu Sans Mono", "Consolas", "Menlo", "monospace"])
	_out.add_theme_font_override("font", mono)
	_out.add_theme_font_size_override("font_size", 13)
	var panel2 := PanelContainer.new()
	panel2.anchor_left = 1.0
	panel2.anchor_right = 1.0
	panel2.offset_left = -560
	panel2.offset_top = 10
	layer.add_child(panel2)
	panel2.add_child(_out)


func _process(_delta: float) -> void:
	if not dirty or views.is_empty():
		return
	dirty = false
	aux_rig.solver.gain = gain
	var txt := "%-18s %8s %8s %8s %8s %7s %7s\n" % ["config", "vol.cot", "vol.tor", "vol.tot", "diedro", "r.min", "ms"]
	for v in views:
		var r = v.rig
		r.set_pose(bend, az, twist)
		r.update()
		var me: Dictionary = r.evaluate(Cfg.ELBOW_REGION)
		var mt: Dictionary = r.evaluate(Cfg.TWIST_REGION)
		v.redraw()
		txt += "%-18s %8.3f %8.3f %8.3f %7.1f° %7.3f %7.2f\n" % [v.title, me["vol_region"], mt["vol_region"],
			me["vol_total"], me["dihedral_max"], me["min_ring_radius"],
			float(r.last_solve_usec + r.last_skin_usec) / 1000.0]
	txt += "\nvol.cot/vol.tor = volume relativo (1,0 = repouso) da região do cotovelo / da zona de torção."
	txt += "\nms = solver dos auxiliares + skinning CPU (o skinning de GPU do Godot não entra aqui)."
	txt += "\nCor: azul = anel encolheu, vermelho = inchou."
	var cost: Array = table.authoring_cost(aux_rig.n_twist)
	txt += "\n\nCusto de autoria (auxiliares):"
	for c in cost:
		txt += "\n  %s: %d osso(s), %d regra(s), %d chaves de curva, %d poses RBF" % [c["joint"], c["bones"],
			c["rules"], c["curve_keys"], c["rbf_poses"]]
	_out.text = txt


func _run_sweep() -> void:
	_status.text = "rodando varredura..."
	await get_tree().process_frame
	var sr = SweepRunner.new()
	var tw: Array = sr.run_twist()
	var bd: Array = sr.run_bend()
	SweepRunner.write_csv("res://results/godot_twist.csv", tw, SweepRunner.COLS)
	SweepRunner.write_csv("res://results/godot_bend.csv", bd, SweepRunner.COLS)
	var c1: Dictionary = SweepRunner.compare_with_reference(tw, "res://results/reference_twist.csv")
	var c2: Dictionary = SweepRunner.compare_with_reference(bd, "res://results/reference_bend.csv")
	sr.dispose()
	_status.text = "torção vs referência: %s | dobra vs referência: %s" % [
		"OK" if c1["ok"] else "DIVERGE %s" % str(c1["worst"]),
		"OK" if c2["ok"] else "DIVERGE %s" % str(c2["worst"])]


func _run_bench() -> void:
	_status.text = "rodando benchmark..."
	await get_tree().process_frame
	var sr = SweepRunner.new()
	var rows: Array = sr.bench([1, 4, 16, 64], 2000)
	SweepRunner.write_csv("res://results/godot_bench.csv", rows, ["what", "aux_bones", "ms_per_frame"])
	sr.dispose()
	_status.text = "benchmark salvo em results/godot_bench.csv"
