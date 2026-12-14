## Controle valor+faixa: UM controle com três alças (min, valor, max).
## - valor = ponto de repouso e o que vale quando o jogador segura a alça (manual);
## - [min,max] = envelope dentro do qual o automático do corpo varia;
## - min == max == valor => automático desligado (trava manual), sem modo separado.
## Desvio automático d ∈ [-1,1]: d>0 anda de valor até max, d<0 de valor até min.
extends RefCounted

const SpringF = preload("res://scripts/core/spring_f.gd")

var id: String = ""
var lo: float = 0.0
var value: float = 0.0
var hi: float = 1.0
var held: bool = false
var out: SpringF
var manual_w: SpringF
var hl_auto: float = 0.4
var hl_manual: float = 0.06
var hl_blend: float = 0.08
var clamp_events: int = 0


func _init(p_id: String, p_lo: float, p_value: float, p_hi: float) -> void:
	id = p_id
	set_envelope(p_lo, p_value, p_hi)
	out = SpringF.new(value)
	manual_w = SpringF.new(0.0)


func set_envelope(p_lo: float, p_value: float, p_hi: float) -> void:
	lo = minf(p_lo, p_hi)
	hi = maxf(p_lo, p_hi)
	value = clampf(p_value, lo, hi)


func auto_target(d: float) -> float:
	var dd: float = clampf(d, -1.0, 1.0)
	if dd >= 0.0:
		return value + dd * (hi - value)
	return value + dd * (value - lo)


func step(d: float, dt: float) -> float:
	manual_w.step(1.0 if held else 0.0, hl_blend, dt)
	var w: float = clampf(manual_w.x, 0.0, 1.0)
	var goal: float = lerpf(auto_target(d), value, w)
	var hl: float = lerpf(hl_auto, hl_manual, w)
	out.step(goal, hl, dt)
	if out.x < lo or out.x > hi:
		out.x = clampf(out.x, lo, hi)
		out.v = 0.0
		clamp_events += 1
	return out.x


func manual_weight() -> float:
	return clampf(manual_w.x, 0.0, 1.0)
