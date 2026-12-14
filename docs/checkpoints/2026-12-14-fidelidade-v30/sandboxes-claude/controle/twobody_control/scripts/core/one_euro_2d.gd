## Filtro 1€ (Casiez, Roussel, Vogel, CHI 2012) em 2D.
## Corte adaptativo pela velocidade: parado = pouco tremor, rápido = pouco atraso.
## dx_hat (derivada filtrada) é reaproveitada como estimativa de velocidade do arraste.
extends RefCounted

var min_cutoff: float = 1.0
var beta: float = 0.05
var d_cutoff: float = 1.0
var x_hat: Vector2 = Vector2.ZERO
var dx_hat: Vector2 = Vector2.ZERO
var initialized: bool = false


func _init(p_min_cutoff: float = 1.0, p_beta: float = 0.05, p_d_cutoff: float = 1.0) -> void:
	min_cutoff = p_min_cutoff
	beta = p_beta
	d_cutoff = p_d_cutoff


static func smoothing(cutoff: float, dt: float) -> float:
	var tau: float = 1.0 / (TAU * cutoff)
	return 1.0 / (1.0 + tau / dt)


func reset(x: Vector2) -> void:
	x_hat = x
	dx_hat = Vector2.ZERO
	initialized = true


func filter(x: Vector2, dt: float) -> Vector2:
	if not initialized:
		reset(x)
		return x_hat
	var dx: Vector2 = (x - x_hat) / dt
	dx_hat = dx_hat.lerp(dx, smoothing(d_cutoff, dt))
	var cutoff: float = min_cutoff + beta * dx_hat.length()
	x_hat = x_hat.lerp(x, smoothing(cutoff, dt))
	return x_hat
