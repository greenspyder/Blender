## Cenário de silhueta (porte 1:1 de tools/mirror/joint_sim.py :: deform/run).
## Membro redondo (cápsula R) com dois ossos; dobra 0->150->0 graus, período 10 s.
extends RefCounted

const SoftMath = preload("res://scripts/soft_math.gd")
const JointLUT = preload("res://generated/joint_lut.gd")

const DT: float = 1.0 / 60.0
const J := {"R": 0.12, "L1": 0.35, "L2": 0.35, "k0_rel": 0.8, "nseg": 32, "period": 10.0, "theta_max_deg": 150.0}
const TOPOS := {
	"T2": {"density": 2.0}, "T4": {"density": 4.0}, "T8": {"density": 8.0},
	"T4J": {"density": 4.0, "joint_density": 12.0}, "T4H": {"density": 4.0, "tilt_deg": 30.0},
}
const PSD_KEYS_DEG: Array = [50.0, 100.0, 150.0]

var method: String
var topo: String
var Pr: PackedVector3Array
var F: Array
var V0: float
var psd_deltas: Array = []  # Array[PackedVector3Array], uma por chave
var frame: int = 0
var n_frames: int
var Q := PackedVector3Array()
var theta: float = 0.0


func _init(method_: String, topo_: String, duration: float = 60.0) -> void:
	method = method_
	topo = topo_
	var tp: Dictionary = TOPOS[topo]
	var m: Dictionary = SoftMath.limb_mesh(J["R"], J["L1"], J["L2"], tp["density"], J["nseg"],
		tp.get("joint_density", -1.0), 1.5, tp.get("tilt_deg", 0.0), 6)
	Pr = m["p"]
	F = m["f"]
	V0 = SoftMath.mesh_volume(Pr, F)
	n_frames = int(round(duration / DT))
	if method == "PSD":
		_build_psd()


static func theta_at(t: float) -> float:
	return deg_to_rad(J["theta_max_deg"]) * 0.5 * (1.0 - cos(TAU * t / J["period"]))


func deform_vertex(p: Vector3, th: float) -> Vector3:
	var R: float = J["R"]
	var k0: float = J["k0_rel"] * R
	match method:
		"LBS":
			return SoftMath.deform_lbs_v(p, th, R)
		"DQS":
			return SoftMath.deform_dqs_v(p, th, R)
		"IMP":
			return SoftMath.deform_implicit_v(p, th, R, J["L1"], J["L2"], k0)
		"IMP_V":
			return SoftMath.deform_implicit_v(p, th, R, J["L1"], J["L2"], k0, JointLUT.eval_eps(th))
	push_error("método desconhecido " + method)
	return p


func _build_psd() -> void:
	var R: float = J["R"]
	var k0: float = J["k0_rel"] * R
	for kd in PSD_KEYS_DEG:
		var th: float = deg_to_rad(kd)
		var c: float = cos(th)
		var s: float = sin(th)
		var dl := PackedVector3Array()
		dl.resize(Pr.size())
		for i in range(Pr.size()):
			var tgt: Vector3 = SoftMath.deform_implicit_v(Pr[i], th, R, J["L1"], J["L2"], k0, JointLUT.eval_eps(th))
			var w: float = SoftMath.lbs_weight(Pr[i].y, R)
			var a: float = (1.0 - w) + w * c
			var b: float = w * s
			var det: float = a * a + b * b
			var x: float = (a * tgt.x + b * tgt.y) / det
			var y: float = (-b * tgt.x + a * tgt.y) / det
			dl[i] = Vector3(x, y, tgt.z) - Pr[i]
		psd_deltas.append(dl)


func _psd_weights(th: float) -> Array:
	var td: float = rad_to_deg(th)
	var kn: Array = [0.0] + PSD_KEYS_DEG
	var out: Array = []
	for i in range(kn.size()):
		var h: float = 0.0
		if i > 0 and td >= kn[i - 1] and td <= kn[i]:
			h = (td - kn[i - 1]) / (kn[i] - kn[i - 1])
		elif i + 1 < kn.size() and td >= kn[i] and td <= kn[i + 1]:
			h = (kn[i + 1] - td) / (kn[i + 1] - kn[i])
		elif td == kn[i]:
			h = 1.0
		out.append(h)
	return out  # out[0] é o peso da pose neutra (delta zero)


func step() -> void:
	theta = theta_at(frame * DT)
	deform_all(theta)
	frame += 1


func deform_all(th: float) -> void:
	Q.resize(Pr.size())
	if method == "PSD":
		var hw: Array = _psd_weights(th)
		var R: float = J["R"]
		for i in range(Pr.size()):
			var shape: Vector3 = Pr[i]
			for kk in range(PSD_KEYS_DEG.size()):
				if hw[kk + 1] != 0.0:
					shape += psd_deltas[kk][i] * hw[kk + 1]
			var w: float = SoftMath.lbs_weight(Pr[i].y, R)
			Q[i] = shape * (1.0 - w) + SoftMath.rotz(shape, th) * w
	else:
		for i in range(Pr.size()):
			Q[i] = deform_vertex(Pr[i], th)


func volume_err() -> float:
	return absf(SoftMath.mesh_volume(Q, F) - V0) / V0
