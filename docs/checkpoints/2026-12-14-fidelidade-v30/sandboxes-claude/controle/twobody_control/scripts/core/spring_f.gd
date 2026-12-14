## Mola criticamente amortecida, integração exata (D. Holden, "Spring-It-On").
## halflife = tempo para a distância ao alvo cair pela metade.
## Espelhada 1:1 em tools/reference_sim.py (SpringF).
extends RefCounted

const LN2 := 0.6931471805599453

var x: float = 0.0
var v: float = 0.0


func _init(x0: float = 0.0) -> void:
	x = x0


func step(goal: float, halflife: float, dt: float) -> void:
	var y: float = 2.0 * LN2 / maxf(halflife, 0.00001)
	var j0: float = x - goal
	var j1: float = v + j0 * y
	var e: float = exp(-y * dt)
	x = e * (j0 + j1 * dt) + goal
	v = e * (v - j1 * y * dt)
