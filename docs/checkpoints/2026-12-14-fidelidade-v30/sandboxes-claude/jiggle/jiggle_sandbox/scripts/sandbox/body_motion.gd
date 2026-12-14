class_name BodyMotion
extends RefCounted
## Movimentos roteirizados do tronco (raiz do esqueleto). Idênticos aos do
## modelo de referência em Python (tools/refsim.py), para comparar números.
## Todos começam parados; o "evento" (impulso/parada/primeiro pouso) ocorre em EVENT[test].

const TESTS: Array[String] = ["impulse", "stop_x", "stop_z", "twist", "hop", "shake", "stop_x_hard", "twist_hard"]
const TEST_LEN := {
	"impulse": 6.0, "stop_x": 4.8, "stop_z": 4.8, "twist": 4.8, "hop": 4.5, "shake": 6.0,
	"stop_x_hard": 4.8, "twist_hard": 4.6,
}
const EVENT := {
	"impulse": 1.0, "stop_x": 1.8, "stop_z": 1.8, "twist": 1.8, "hop": 1.0, "shake": 1.0,
	"stop_x_hard": 1.8, "twist_hard": 1.6,
}
const LABEL := {
	"impulse": "Impulso (+0,35 m/s p/ cima)",
	"stop_x": "Parada brusca lateral (0,25 m/s)",
	"stop_z": "Parada brusca frontal (0,25 m/s)",
	"twist": "Giro + parada (1,5 rad/s)",
	"hop": "Pulos (6 cm, 2,2 Hz)",
	"shake": "Chacoalhar na ressonância (3 cm, 1,75 Hz)",
	"stop_x_hard": "Parada lateral FORTE (1,5 m/s)",
	"twist_hard": "Giro FORTE (4 rad/s)",
}
const T0 := 1.0
const IMPULSE := Vector3(0.0, 0.35, 0.0)


## Integral de v = vmax * smoothstep(0, ramp, t), seguida de velocidade constante.
static func _ramp_integral(tt: float, vmax: float, ramp: float) -> float:
	if tt < ramp:
		var u := tt / ramp
		return vmax * ramp * (u * u * u - 0.5 * u * u * u * u)
	return vmax * ramp * 0.5 + vmax * (tt - ramp)


## Devolve {"pos": Vector3, "yaw": float} no tempo t (s).
static func sample(test: String, t: float) -> Dictionary:
	var pos := Vector3.ZERO
	var yaw := 0.0
	var tt := t - T0
	match test:
		"stop_x", "stop_z", "stop_x_hard":
			var vmax := 1.5 if test == "stop_x_hard" else 0.25
			var ramp := 0.3 if test == "stop_x_hard" else 0.5
			var cruise := 0.5 if test == "stop_x_hard" else 0.3
			if tt > 0.0:
				var x := _ramp_integral(minf(tt, ramp + cruise), vmax, ramp)
				if test == "stop_z":
					pos.z = x
				else:
					pos.x = x
		"twist", "twist_hard":
			var wmax := 4.0 if test == "twist_hard" else 1.5
			var ramp := 0.25 if test == "twist_hard" else 0.4
			var hold := 0.35 if test == "twist_hard" else 0.4
			if tt > 0.0:
				yaw = _ramp_integral(minf(tt, ramp + hold), wmax, ramp)
		"hop":
			var f := 2.2
			if tt > 0.0 and tt < 3.0 / f:
				pos.y = 0.06 * absf(sin(PI * f * tt))
		"shake":
			if tt > 0.0 and tt < 4.0:
				pos.y = 0.03 * sin(TAU * 1.75 * tt)
	return {"pos": pos, "yaw": yaw}
