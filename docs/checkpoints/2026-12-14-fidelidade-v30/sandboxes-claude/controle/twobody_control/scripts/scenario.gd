## Roteiro determinístico de 60 s (3600 ticks a 60 Hz) para o bench.
## Fases e critérios em results/criteria_predeclared.md. Espelhado em tools/reference_sim.py.
extends RefCounted

const XorShift = preload("res://scripts/core/xorshift.gd")

const TICKS := 3600
const RADIUS := 60.0
const NOISE := 1.2
const START := Vector2(640.0, 260.0)

var dt: float = 1.0 / 60.0
var rng: XorShift
var ang: float = 0.0
var seg_speed: float = 120.0
var seg_ticks: int = 0


func _init(p_dt: float = 1.0 / 60.0) -> void:
	dt = p_dt
	rng = XorShift.new(2463534242)


func _speed(tick: int) -> float:
	if tick < 720:
		return 110.0
	if tick < 1320:
		return 420.0
	if tick < 1440:
		return 110.0
	if tick < 2040:
		if seg_ticks <= 0:
			seg_speed = rng.range_f(95.0, 145.0)
			seg_ticks = 15
		seg_ticks -= 1
		return seg_speed
	if tick < 2760:
		return 0.0
	if tick < 3000:
		return 420.0
	return 110.0


static func dragging_at(tick: int) -> bool:
	return tick < 2400 or (tick >= 2760 and tick < 3540)


static func alpha_at(tick: int) -> float:
	if tick < 600:
		return 0.0
	if tick < 1320:
		return 1.0
	if tick < 3000:
		return 0.5
	return 0.0


func next_input(tick: int) -> Dictionary:
	var spd: float = _speed(tick)
	var center: Vector2 = START - Vector2(RADIUS, 0.0)
	var clean: Vector2 = center + Vector2(cos(ang), sin(ang)) * RADIUS
	ang += spd / RADIUS * dt
	var nx: float = rng.range_f(-NOISE, NOISE)
	var ny: float = rng.range_f(-NOISE, NOISE)
	return {
		"dragging": dragging_at(tick),
		"grab": tick == 0 or tick == 2760,
		"pointer": clean + Vector2(nx, ny),
		"pointer_clean": clean,
		"alpha_cmd": alpha_at(tick),
	}


## Eventos do jogador no controle valor+faixa de "ritmo" (freq).
func apply_envelopes(tick: int, sim) -> void:
	var lo: float = 0.4
	var val: float = 1.0
	var hi: float = 2.2
	if tick >= 2400:
		val = lerpf(1.0, 1.6, minf(float(tick - 2400) / 30.0, 1.0))
	if tick >= 2760:
		var f: float = minf(float(tick - 2760) / 120.0, 1.0)
		lo = lerpf(0.4, 0.8, f)
		hi = lerpf(2.2, 1.0, f)
	var p = sim.params["freq"]
	p.set_envelope(lo, val, hi)
	p.held = tick >= 2400 and tick < 2580
