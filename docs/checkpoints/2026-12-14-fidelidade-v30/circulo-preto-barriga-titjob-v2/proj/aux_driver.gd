## Driver AUX/twist por curva (12 regras) - SkeletonModifier3D.
## Gerado por build_aux_glb.py (constantes da base dicts_reparent_ISO).
## Ordem: 8 twist .001 (twist^0.5, swing 0, dist global restaurado) ->
## 4 AUX-knee/hip (swing^0.5 * twist^0.5 + escala radial com teto).
## Contrato: dict completo 931 antes do 1o frame; sem reset_bone_poses().
extends SkeletonModifier3D

const K_SCALE := 0.6
const CAP := 1.2
const TWIST_RULES := [
	{"prox": "DEF-upper_arm.L", "mid": "DEF-upper_arm.L.001", "dist": "DEF-forearm.L", "rp_base": Quaternion(-0.2227082, 0.68133675, 0.63946699, -0.27796269), "rd_base": Quaternion(-0.22675247, 0.67702939, 0.64152316, -0.28046847), "rmid_base": Quaternion(-0.22362299, 0.68103698, 0.63983922, -0.27710496), "axis": Vector3(0.66360148, -0.74757558, 0.02763741)},
	{"prox": "DEF-upper_arm.R", "mid": "DEF-upper_arm.R.001", "dist": "DEF-forearm.R", "rp_base": Quaternion(0.22284824, 0.68128823, 0.63941482, 0.27808937), "rd_base": Quaternion(0.22688373, 0.67698139, 0.64147029, 0.28059906), "rmid_base": Quaternion(0.2237596, 0.68098945, 0.63978634, 0.27723358), "axis": Vector3(-0.66390296, -0.74730813, 0.02762997)},
	{"prox": "DEF-forearm.L", "mid": "DEF-forearm.L.001", "dist": "DEF-hand.L", "rp_base": Quaternion(-0.22675247, 0.67702939, 0.64152316, -0.28046847), "rd_base": Quaternion(-0.56597297, -0.49035417, 0.05952726, 0.66006355), "rmid_base": Quaternion(0.19876876, 0.68576706, 0.3679567, -0.5956697), "axis": Vector3(0.67070472, -0.74146622, 0.01957095)},
	{"prox": "DEF-forearm.R", "mid": "DEF-forearm.R.001", "dist": "DEF-hand.R", "rp_base": Quaternion(0.22688373, 0.67698139, 0.64147029, 0.28059906), "rd_base": Quaternion(-0.5659731, 0.49035434, -0.05952802, 0.66006324), "rmid_base": Quaternion(-0.1986381, 0.68580104, 0.36783323, 0.59575041), "axis": Vector3(-0.67099904, -0.74120017, 0.01956006)},
	{"prox": "DEF-thigh.L", "mid": "DEF-thigh.L.001", "dist": "DEF-shin.L", "rp_base": Quaternion(0.70781602, 0.00603797, -0.00610932, -0.7063446), "rd_base": Quaternion(-0.70136133, -0.00206232, 0.00210899, 0.71279982), "rmid_base": Quaternion(0.70781551, 0.00609814, -0.00604929, -0.70634512), "axis": Vector3(0.01717834, -0.99985028, 0.00207996)},
	{"prox": "DEF-thigh.R", "mid": "DEF-thigh.R.001", "dist": "DEF-shin.R", "rp_base": Quaternion(0.70781596, -0.00604527, 0.00611725, -0.70634454), "rd_base": Quaternion(-0.70136169, 0.00220903, -0.00194529, 0.71279949), "rmid_base": Quaternion(0.70781477, -0.0061833, 0.00597951, -0.70634572), "axis": Vector3(-0.01719986, -0.99984991, 0.00207995)},
	{"prox": "DEF-shin.L", "mid": "DEF-shin.L.001", "dist": "DEF-foot.L", "rp_base": Quaternion(-0.70136133, -0.00206232, 0.00210899, 0.71279982), "rd_base": Quaternion(0.98021522, 8.7e-07, -3.44e-06, -0.19793465), "rmid_base": Quaternion(-0.70136294, -0.00141146, 0.00277047, 0.71279756), "axis": Vector3(0.00589837, -0.99985176, -0.01617607)},
	{"prox": "DEF-shin.R", "mid": "DEF-shin.R.001", "dist": "DEF-foot.R", "rp_base": Quaternion(-0.70136169, 0.00220903, -0.00194529, 0.71279949), "rd_base": Quaternion(0.98021568, -9.5e-07, 3.57e-06, -0.19793237), "rmid_base": Quaternion(-0.70136324, 0.00164514, -0.00251838, 0.7127977), "axis": Vector3(-0.0058779, -0.99985192, -0.01617381)},
]
const AUX_RULES := [
	{"aux": "AUX-knee.L", "prox": "DEF-thigh.L.001", "dist": "DEF-shin.L", "rp_base": Quaternion(0.70781551, 0.00609814, -0.00604929, -0.70634512), "rd_base": Quaternion(-0.70136133, -0.00206232, 0.00210899, 0.71279982), "rh_base": Quaternion(-0.70459856, -0.00408029, 0.0040792, 0.70958268), "axis": Vector3(0.01717834, -0.99985028, 0.00207996)},
	{"aux": "AUX-hip.L", "prox": "DEF-pelvis.L", "dist": "DEF-thigh.L", "rp_base": Quaternion(-0.16697213, 0.9451573, -0.17454171, -0.21984807), "rd_base": Quaternion(0.70781602, 0.00603797, -0.00610932, -0.7063446), "rh_base": Quaternion(0.37431088, 0.65830962, -0.12502619, -0.64100566), "axis": Vector3(0.80656914, 0.33662384, 0.48593272)},
	{"aux": "AUX-knee.R", "prox": "DEF-thigh.R.001", "dist": "DEF-shin.R", "rp_base": Quaternion(0.70781477, -0.0061833, 0.00597951, -0.70634572), "rd_base": Quaternion(-0.70136169, 0.00220903, -0.00194529, 0.71279949), "rh_base": Quaternion(-0.70459839, 0.00419622, -0.00396246, 0.70958284), "axis": Vector3(-0.01719986, -0.99984991, 0.00207995)},
	{"aux": "AUX-hip.R", "prox": "DEF-pelvis.R", "dist": "DEF-thigh.R", "rp_base": Quaternion(0.16697213, 0.9451573, -0.17454171, 0.21984807), "rd_base": Quaternion(0.70781596, -0.00604527, 0.00611725, -0.70634454), "rh_base": Quaternion(-0.37430935, 0.65831207, -0.12503117, 0.64100307), "axis": Vector3(-0.80656914, 0.33662384, 0.48593272)},
]

var _idx := {}
var _prev_twist := {}
var bench_usec_total := 0
var bench_calls := 0


func reset_state() -> void:
	# chamar ao trocar de pose por salto (fade+reload); em movimento
	# continuo o unwrap segue o frame anterior
	_prev_twist.clear()


func _ready() -> void:
	var skel := get_skeleton()
	if skel == null:
		return
	for r in TWIST_RULES:
		for key in ["prox", "mid", "dist"]:
			_idx[r[key]] = skel.find_bone(r[key])
	for r in AUX_RULES:
		for key in ["aux", "prox", "dist"]:
			_idx[r[key]] = skel.find_bone(r[key])


func _rigid_q(b: Basis) -> Quaternion:
	# parte rotacional (SVD nao existe em GDScript; ortonormaliza colunas)
	var x := b.x.normalized()
	var y := (b.y - x * x.dot(b.y)).normalized()
	var z := x.cross(y)
	return Basis(x, y, z).get_rotation_quaternion().normalized()


func _decompose(q: Quaternion, axis: Vector3) -> Array:
	# swing/twist assinado sobre axis: [swing_q, twist_rad em (-pi,pi]]
	var proj := Vector3(q.x, q.y, q.z).dot(axis)
	var tw := 2.0 * atan2(proj, q.w)
	tw = wrapf(tw, -PI, PI)
	var qt := Quaternion(axis, tw)
	var qs := (q * qt.inverse()).normalized()
	return [qs, tw]


func _unwrap_near(angle: float, prev: float) -> float:
	return angle + TAU * roundf((prev - angle) / TAU)


func _pow_q(q: Quaternion, f: float) -> Quaternion:
	var ang := q.get_angle()
	var ax := q.get_axis()
	if ang < 1e-9 or ax.length() < 1e-6:
		return Quaternion.IDENTITY
	return Quaternion(ax.normalized(), ang * f)


func _process_modification() -> void:
	var t0 := Time.get_ticks_usec()
	var skel := get_skeleton()
	if skel == null or _idx.is_empty():
		return
	# 8 twist existentes (.001): meia torcao, distal global invariante
	for r in TWIST_RULES:
		var gp := skel.get_bone_global_pose(_idx[r["prox"]])
		var gm := skel.get_bone_global_pose(_idx[r["mid"]])
		var gd := skel.get_bone_global_pose(_idx[r["dist"]])
		var a_p: Quaternion = (_rigid_q(gp.basis) * r["rp_base"].inverse()).normalized()
		var a_d: Quaternion = (_rigid_q(gd.basis) * r["rd_base"].inverse()).normalized()
		var q: Quaternion = (a_p.inverse() * a_d).normalized()
		var dec := _decompose(q, r["axis"])
		var key: String = r["mid"]
		if not _prev_twist.has(key):
			# 1o frame: unwrap vs twist autorado do .001 (total pode
			# passar de 180; quaternion sozinho nao distingue)
			var a_mid: Quaternion = (_rigid_q(gm.basis) * r["rmid_base"].inverse()).normalized()
			var q_mid: Quaternion = (a_p.inverse() * a_mid).normalized()
			_prev_twist[key] = 2.0 * _decompose(q_mid, r["axis"])[1]
		var tw_u := _unwrap_near(dec[1], _prev_twist[key])
		_prev_twist[key] = tw_u
		var a_m: Quaternion = (a_p * Quaternion(r["axis"], tw_u * 0.5)).normalized()
		var r_mid: Quaternion = (a_m * r["rmid_base"]).normalized()
		skel.set_bone_global_pose(_idx[r["mid"]], Transform3D(Basis(r_mid), gm.origin))
		skel.set_bone_global_pose(_idx[r["dist"]], gd)
	# 4 AUX novos (folhas): meia dobra/torcao + escala radial com teto
	for r in AUX_RULES:
		var gp := skel.get_bone_global_pose(_idx[r["prox"]])
		var gd := skel.get_bone_global_pose(_idx[r["dist"]])
		var a_p: Quaternion = (_rigid_q(gp.basis) * r["rp_base"].inverse()).normalized()
		var a_d: Quaternion = (_rigid_q(gd.basis) * r["rd_base"].inverse()).normalized()
		var q: Quaternion = (a_p.inverse() * a_d).normalized()
		var dec := _decompose(q, r["axis"])
		var swing_ang: float = dec[0].get_angle()
		var key: String = r["aux"]
		if not _prev_twist.has(key):
			_prev_twist[key] = dec[1]
		var tw_u := _unwrap_near(dec[1], _prev_twist[key])
		_prev_twist[key] = tw_u
		var qf: Quaternion = (_pow_q(dec[0], 0.5) * Quaternion(r["axis"], tw_u * 0.5)).normalized()
		var a_h: Quaternion = (a_p * qf).normalized()
		var r_h: Quaternion = (a_h * r["rh_base"]).normalized()
		var s := minf(1.0 + K_SCALE * (1.0 - cos(swing_ang * 0.5)), CAP)
		var a_axis: Vector3 = (a_h * r["axis"]).normalized()
		# S = I + (s-1)(I - a a^T), colunas
		var cols: Array[Vector3] = []
		for e in [Vector3.RIGHT, Vector3.UP, Vector3.BACK]:
			cols.append(e * s - a_axis * ((s - 1.0) * a_axis.dot(e)))
		var basis := Basis(cols[0], cols[1], cols[2]) * Basis(r_h)
		skel.set_bone_global_pose(_idx[r["aux"]], Transform3D(basis, gd.origin))
	bench_usec_total += Time.get_ticks_usec() - t0
	bench_calls += 1
