## Sandbox interativo + bench headless.
## Interativo: arraste no palco = posição relativa B−A; barra inferior = balanço α;
## painel direito = controles valor+faixa (ritmo, amplitude, firmeza).
## Bench: godot --headless --path . -- --bench [--config=1|2] [--out=DIR] [--fast]
extends Node2D

const Sim = preload("res://scripts/sim.gd")
const Scenario = preload("res://scripts/scenario.gd")
const Metrics = preload("res://scripts/metrics.gd")

# Linguagem visual da agência (ver README, "Desenho de UI"):
# quente e preenchido = você controla; frio e contornado = o corpo decide.
const COL_PLAYER := Color(1.0, 0.62, 0.2)
const COL_BODY := Color(0.3, 0.8, 0.78)
const COL_PASSIVE := Color(0.62, 0.66, 0.78)
const COL_TRACK := Color(1.0, 1.0, 1.0, 0.18)
const COL_TEXT := Color(1.0, 1.0, 1.0, 0.75)

const BAR_Y := 670.0
const BAR_X0 := 260.0
const BAR_X1 := 820.0
const PANEL_X0 := 960.0
const PANEL_X1 := 1240.0
const SLIDER_Y := {"freq": 140.0, "amp": 250.0, "firm": 360.0}
const PARAM_SPAN := {"freq": Vector2(0.0, 3.0), "amp": Vector2(0.0, 1.0), "firm": Vector2(0.0, 40.0)}
const PARAM_LABEL := {"freq": "ritmo", "amp": "amplitude", "firm": "firmeza"}
const HIT_R := 22.0

var sim: Sim
var config: int = 2
var bench: bool = false
var bench_fast: bool = false
var out_dir: String = "res://results"
var scenario: Scenario
var tick: int = 0
var rec: Dictionary = {}

var drag_kind: String = ""
var pointer: Vector2 = Vector2.ZERO
var grab_pending: bool = false
var alpha_cmd: float = 0.5


func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg == "--bench":
			bench = true
		elif arg == "--fast":
			bench_fast = true
		elif arg.begins_with("--config="):
			config = int(arg.substr(9))
		elif arg.begins_with("--out="):
			out_dir = arg.substr(6)
	var dt: float = 1.0 / float(Engine.physics_ticks_per_second)
	sim = Sim.new(false, dt, config)
	if bench:
		scenario = Scenario.new(dt)
		rec = Metrics.new_log()
		print("[bench] config=%d dt=%.5f ticks=%d fast=%s" % [config, dt, Scenario.TICKS, bench_fast])
		if bench_fast:
			for _i in range(Scenario.TICKS):
				_bench_tick()
			_finish_bench()
	else:
		alpha_cmd = 0.5
		sim.alpha.x = alpha_cmd


func _physics_process(_delta: float) -> void:
	if bench:
		if bench_fast or tick >= Scenario.TICKS:
			return
		_bench_tick()
		if tick >= Scenario.TICKS:
			_finish_bench()
		return
	var inp: Dictionary = {
		"dragging": drag_kind == "canvas",
		"grab": grab_pending,
		"pointer": pointer,
		"pointer_clean": pointer,
		"alpha_cmd": alpha_cmd,
	}
	grab_pending = false
	sim.step(inp)
	queue_redraw()


# ---------------- bench ----------------
func _bench_tick() -> void:
	var inp: Dictionary = scenario.next_input(tick)
	scenario.apply_envelopes(tick, sim)
	var t0: int = Time.get_ticks_usec()
	sim.step(inp)
	var t1: int = Time.get_ticks_usec()
	Metrics.record(rec, sim, float(t1 - t0))
	tick += 1


func _finish_bench() -> void:
	var naive: Sim = Sim.new(true, sim.dt, config)
	var sc2: Scenario = Scenario.new(sim.dt)
	var rec_n: Dictionary = Metrics.new_log()
	for i in range(Scenario.TICKS):
		var inp: Dictionary = sc2.next_input(i)
		sc2.apply_envelopes(i, naive)
		naive.step(inp)
		Metrics.record(rec_n, naive, 0.0)
	var m: Dictionary = Metrics.compute(rec, rec_n, sim.dt, true)
	m["source"] = "Godot %s bench (%s)" % [Engine.get_version_info()["string"], "fast loop" if bench_fast else "_physics_process tempo real"]
	m["config"] = config
	var dir: String = ProjectSettings.globalize_path(out_dir) if out_dir.begins_with("res://") else out_dir
	DirAccess.make_dir_recursive_absolute(dir)
	var prefix: String = dir.path_join("godot_config%d_" % config)
	var fj: FileAccess = FileAccess.open(prefix + "metrics.json", FileAccess.WRITE)
	fj.store_string(JSON.stringify(m, "  "))
	fj.close()
	_write_csv(prefix + "ticks_smooth.csv", rec)
	_write_csv(prefix + "ticks_naive.csv", rec_n)
	var crit: Dictionary = m["criteria"]
	for k in crit:
		print("[bench] %-26s value=%s pass=%s" % [k, str(crit[k]["value"]), str(crit[k]["pass"])])
	print("[bench] escrito em ", prefix + "*")
	get_tree().quit()


func _write_csv(path: String, r: Dictionary) -> void:
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	f.store_line(",".join(PackedStringArray(Metrics.COLS)))
	var n: int = r["t"].size()
	for i in range(n):
		var row: PackedStringArray = PackedStringArray()
		for c in Metrics.COLS:
			row.append("%.6f" % float(r[c][i]))
		f.store_line(",".join(row))
	f.close()


# ---------------- input ----------------
func _unhandled_input(event: InputEvent) -> void:
	if bench:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		pointer = event.position
		if event.pressed:
			drag_kind = _hit_test(pointer)
			if drag_kind == "canvas":
				grab_pending = true
			_apply_drag(pointer)
		else:
			for key in sim.params:
				sim.params[key].held = false
			drag_kind = ""
	elif event is InputEventMouseMotion:
		pointer = event.position
		if drag_kind != "":
			_apply_drag(pointer)


func _hit_test(p: Vector2) -> String:
	for key in SLIDER_Y:
		var vr = sim.params[key]
		var y: float = SLIDER_Y[key]
		# valor primeiro: é a alça mais usada e fica entre as outras duas
		for part in ["value", "lo", "hi"]:
			var x: float = _to_x(key, float(vr.get(part)))
			if p.distance_to(Vector2(x, y)) <= HIT_R:
				return "%s:%s" % [key, part]
	if absf(p.y - BAR_Y) <= HIT_R and p.x >= BAR_X0 - HIT_R and p.x <= BAR_X1 + HIT_R:
		return "alpha"
	if p.x < PANEL_X0 - 20.0 and p.y < BAR_Y - 40.0:
		return "canvas"
	return ""


func _apply_drag(p: Vector2) -> void:
	if drag_kind == "alpha":
		alpha_cmd = clampf((p.x - BAR_X0) / (BAR_X1 - BAR_X0), 0.0, 1.0)
	elif drag_kind.contains(":"):
		var parts: PackedStringArray = drag_kind.split(":")
		var key: String = parts[0]
		var vr = sim.params[key]
		var v: float = _from_x(key, p.x)
		if parts[1] == "value":
			vr.held = true
			vr.set_envelope(vr.lo, v, vr.hi)
			# arrastar o valor para fora da faixa empurra a faixa junto
			if v < vr.lo or v > vr.hi:
				vr.set_envelope(minf(vr.lo, v), v, maxf(vr.hi, v))
		elif parts[1] == "lo":
			vr.set_envelope(minf(v, vr.value), vr.value, vr.hi)
		else:
			vr.set_envelope(vr.lo, vr.value, maxf(v, vr.value))


func _to_x(key: String, v: float) -> float:
	var span: Vector2 = PARAM_SPAN[key]
	return lerpf(PANEL_X0, PANEL_X1, (v - span.x) / (span.y - span.x))


func _from_x(key: String, x: float) -> float:
	var span: Vector2 = PARAM_SPAN[key]
	return lerpf(span.x, span.y, clampf((x - PANEL_X0) / (PANEL_X1 - PANEL_X0), 0.0, 1.0))


# ---------------- desenho ----------------
func _draw() -> void:
	if bench:
		return
	var font: Font = ThemeDB.fallback_font
	draw_rect(Rect2(0, 0, 1280, 720), Color(0.09, 0.1, 0.13))
	_draw_chain(sim.chain_a, COL_PASSIVE, false)
	_draw_chain(sim.chain_b, COL_BODY, true)
	# raízes: o que o jogador move (disco quente); alfinete = quem está parado
	var al: float = sim.alpha_eff
	_draw_root(sim.a.x, 1.0 - al, al)
	_draw_root(sim.b.x, al, 1.0 - al)
	if drag_kind == "canvas":
		var ghost: Vector2 = sim.a.x + sim.r_target
		draw_arc(ghost, 16.0, 0.0, TAU, 32, Color(COL_PLAYER, 0.6), 2.0)
		draw_line(sim.a.x, ghost, Color(COL_PLAYER, 0.25), 1.0)
	_draw_tier_meter(sim.b.x + Vector2(-18, -34), sim.schmitt.tier)
	_draw_alpha_bar(font)
	for key in SLIDER_Y:
		_draw_value_range(font, key)


func _draw_chain(c, col: Color, self_driven: bool) -> void:
	for i in range(c.n):
		draw_line(c.pts[i], c.pts[i + 1], col, 6.0)
	for i in range(1, c.n + 1):
		# juntas contornadas e sem alça: sinal de "não é seu para pegar"
		draw_arc(c.pts[i], 5.0, 0.0, TAU, 16, col, 2.0 if self_driven else 1.0)


func _draw_root(p: Vector2, moving: float, pinned: float) -> void:
	draw_circle(p, 12.0, Color(COL_PLAYER, 0.35 + 0.65 * moving))
	if pinned > 0.05:
		draw_line(p + Vector2(0, -12), p + Vector2(0, -30), Color(1, 1, 1, pinned), 3.0)
		draw_circle(p + Vector2(0, -32), 5.0, Color(1, 1, 1, pinned))


func _draw_tier_meter(p: Vector2, tier: int) -> void:
	for i in range(3):
		var c: Vector2 = p + Vector2(i * 18.0, 0.0)
		if i <= tier:
			draw_arc(c, 6.0, 0.0, TAU, 16, COL_BODY, 3.0)
		else:
			draw_arc(c, 6.0, 0.0, TAU, 16, Color(COL_BODY, 0.25), 1.0)


func _draw_alpha_bar(font: Font) -> void:
	draw_line(Vector2(BAR_X0, BAR_Y), Vector2(BAR_X1, BAR_Y), COL_TRACK, 6.0)
	draw_string(font, Vector2(BAR_X0 - 150, BAR_Y + 5), "A se move", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, COL_TEXT)
	draw_string(font, Vector2(BAR_X1 + 20, BAR_Y + 5), "B se move", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, COL_TEXT)
	var x_cmd: float = lerpf(BAR_X0, BAR_X1, alpha_cmd)
	var x_eff: float = lerpf(BAR_X0, BAR_X1, sim.alpha_eff)
	draw_circle(Vector2(x_cmd, BAR_Y), 13.0, COL_PLAYER)
	draw_arc(Vector2(x_eff, BAR_Y), 18.0, 0.0, TAU, 24, Color(1, 1, 1, 0.5), 1.5)


func _draw_value_range(font: Font, key: String) -> void:
	var vr = sim.params[key]
	var y: float = SLIDER_Y[key]
	var x_lo: float = _to_x(key, vr.lo)
	var x_hi: float = _to_x(key, vr.hi)
	var x_v: float = _to_x(key, vr.value)
	var x_out: float = _to_x(key, vr.out.x)
	draw_string(font, Vector2(PANEL_X0, y - 30), PARAM_LABEL[key], HORIZONTAL_ALIGNMENT_LEFT, -1, 16, COL_TEXT)
	draw_line(Vector2(PANEL_X0, y), Vector2(PANEL_X1, y), COL_TRACK, 4.0)
	# faixa = território do corpo (frio, translúcido)
	draw_rect(Rect2(x_lo, y - 8, maxf(x_hi - x_lo, 1.0), 16), Color(COL_BODY, 0.22))
	# alças min/max em forma de colchete, diferentes da alça de valor
	for xb in [x_lo, x_hi]:
		var s: float = -1.0 if xb == x_lo else 1.0
		draw_line(Vector2(xb, y - 14), Vector2(xb, y + 14), COL_BODY, 3.0)
		draw_line(Vector2(xb, y - 14), Vector2(xb - 7.0 * s, y - 14), COL_BODY, 3.0)
		draw_line(Vector2(xb, y + 14), Vector2(xb - 7.0 * s, y + 14), COL_BODY, 3.0)
	# valor = seu (quente, sólido)
	draw_circle(Vector2(x_v, y), 10.0, COL_PLAYER)
	# marcador vivo do que o corpo está fazendo agora
	var tri: PackedVector2Array = PackedVector2Array([Vector2(x_out, y + 12), Vector2(x_out - 6, y + 22), Vector2(x_out + 6, y + 22)])
	draw_colored_polygon(tri, COL_BODY)
	if x_hi - x_lo < 1.0:
		draw_string(font, Vector2(x_v + 14, y - 12), "fixo", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, COL_PLAYER)
