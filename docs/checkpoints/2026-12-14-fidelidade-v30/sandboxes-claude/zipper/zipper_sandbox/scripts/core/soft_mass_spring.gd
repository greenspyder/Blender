class_name SoftMassSpring
extends RefCounted
## Osso de massa macia: mola-amortecedor 3D no referencial do tronco.
##
##   d'' + 2*zeta*w*d' + w^2*d = w^2*alvo - a_tronco
##
## Integração analítica exata por passo (Ryan Juckett, "Damped Springs"), tratando
## a forçante como constante durante o passo: equilíbrio deslocado x_eq = alvo - a/w^2.
## Resultado independe do dt (sem explosão nem perda de energia numérica), o que
## importa para medir frequência e overshoot de forma limpa.
##
## Limites no referencial da massa (n = normal para fora, up, lat):
##   n   in [-lim_in_frac * altura_domo, lim_out]  -> nunca entra no tronco nem inverte o domo
##   up  in [-lim_tan, lim_tan], lat idem
## Ao bater no limite a componente de velocidade que empurra para fora do intervalo é zerada.

var freq_hz := 1.75
var zeta := 0.18
var contain_w_gain := 1.5    ## contido: w = w0 * (1 + gain*c)  (tecido acrescenta rigidez)
var contain_z_gain := 0.4    ## contido: zeta = zeta0 + gain*c   (atrito do tecido)
var compress_n := -0.008     ## alvo contido: domo achatado 8 mm para dentro...
var compress_up := -0.004    ## ...e 4 mm para baixo
var dome_height := 0.055
var lim_in_frac := 0.45
var lim_out := 0.015
var lim_tan := 0.020

var n := Vector3.FORWARD
var up := Vector3.UP
var lat := Vector3.RIGHT
var d := Vector3.ZERO
var v := Vector3.ZERO
var clamp_events := 0


func setup(frame: Dictionary) -> void:
	n = frame["n"]
	up = frame["up"]
	lat = frame["lat"]


## c = contenção em [0,1] (1 = totalmente coberta pelo tecido). a_local = aceleração do tronco.
func step(dt: float, c: float, a_local: Vector3) -> void:
	var w := TAU * freq_hz * (1.0 + contain_w_gain * c)
	var z := minf(zeta + contain_z_gain * c, 0.99)
	var target := (n * compress_n + up * compress_up) * c
	var x_eq := target - a_local / (w * w)
	var y := d - x_eq
	var wd := w * sqrt(1.0 - z * z)
	var e := exp(-z * w * dt)
	var co := cos(wd * dt)
	var si := sin(wd * dt)
	var y_new := (y * (co + z * w / wd * si) + v * (si / wd)) * e
	var v_new := (y * (-w * w / wd * si) + v * (co - z * w / wd * si)) * e
	d = x_eq + y_new
	v = v_new
	_limit(n, -lim_in_frac * dome_height, lim_out)
	_limit(up, -lim_tan, lim_tan)
	_limit(lat, -lim_tan, lim_tan)


func _limit(axis: Vector3, lo: float, hi: float) -> void:
	var comp := d.dot(axis)
	if comp >= lo and comp <= hi:
		return
	var cl := clampf(comp, lo, hi)
	d += axis * (cl - comp)
	var vc := v.dot(axis)
	if (comp < lo and vc < 0.0) or (comp > hi and vc > 0.0):
		v -= axis * vc
	clamp_events += 1


## Componente normal do deslocamento (m) — o que os gráficos/medições usam.
func normal_disp() -> float:
	return d.dot(n)
