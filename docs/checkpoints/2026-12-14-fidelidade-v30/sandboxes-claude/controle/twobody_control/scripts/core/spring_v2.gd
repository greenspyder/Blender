## Versão Vector2 da mola criticamente amortecida (ver spring_f.gd).
extends RefCounted

const LN2 := 0.6931471805599453

var x: Vector2 = Vector2.ZERO
var v: Vector2 = Vector2.ZERO


func _init(x0: Vector2 = Vector2.ZERO) -> void:
	x = x0


func step(goal: Vector2, halflife: float, dt: float) -> void:
	var y: float = 2.0 * LN2 / maxf(halflife, 0.00001)
	var j0: Vector2 = x - goal
	var j1: Vector2 = v + j0 * y
	var e: float = exp(-y * dt)
	x = (j0 + j1 * dt) * e + goal
	v = (v - j1 * (y * dt)) * e
