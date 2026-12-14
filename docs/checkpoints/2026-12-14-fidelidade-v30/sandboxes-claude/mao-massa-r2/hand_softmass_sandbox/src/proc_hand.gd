class_name ProcHand
extends RefCounted
## Mão procedural cinemática: palma (3 cápsulas) + polegar e 4 dedos (3 falanges cada).
## Referencial local: palma voltada para -Y, dedos para -Z, lateral X. side = +1 direita, -1 esquerda.
## Fechamento guiado por contato (por articulação, do proximal ao distal, como no Touch Hand Grab
## da Meta e no "trace" procedural de VR Hands Procedural Grab) + controle de força por dígito.

enum Mode { OPEN, CLOSE }

const FINGER_X := [-0.027, -0.009, 0.009, 0.027]          # indicador..mínimo (lado do polegar = -X na direita)
const FINGER_SPLAY := [-0.08, -0.02, 0.03, 0.09]
const FINGER_LEN := [[0.040, 0.024, 0.020], [0.044, 0.028, 0.022], [0.041, 0.026, 0.021], [0.033, 0.019, 0.018]]
const FINGER_R := [[0.0085, 0.0080, 0.0075], [0.0085, 0.0080, 0.0075], [0.0082, 0.0078, 0.0072], [0.0075, 0.0070, 0.0065]]
const THUMB_LEN := [0.040, 0.032, 0.028]
const THUMB_R := [0.0100, 0.0090, 0.0085]
const FINGER_MAX := [1.5, 1.7, 1.2]
const THUMB_MAX := [0.9, 0.9, 0.9]
const PALM_R := 0.012
const HEEL_R := 0.013
const HEEL_Y := -0.018
const HEEL_Z := 0.040
const THUMB_MAX_OPP := [0.8, 0.8, 0.7]
const PALM_X := [-0.022, 0.0, 0.022]
const PALM_Y := -0.004
const PALM_Z0 := 0.035
const PALM_Z1 := -0.035
const REST_FLEX := 0.12

var side: float = 1.0
var xform := Transform3D.IDENTITY        # pose atual (interpolada no subpasso)
var xform_target := Transform3D.IDENTITY # pose pedida pelo roteiro para o fim do frame
var xform_frame_start := Transform3D.IDENTITY
var mode: int = Mode.OPEN

# articulações: digit*3 + j ; dígito 0 = polegar, 1..4 = indicador..mínimo
var theta := PackedFloat32Array()
var target_force := PackedFloat32Array()
var force_f := PackedFloat32Array()     # força filtrada por dígito (N)
var force_frame := PackedFloat32Array() # média do frame (N)

# cápsulas
var cap_a := PackedVector3Array()
var cap_b := PackedVector3Array()
var cap_a_prev := PackedVector3Array()
var cap_b_prev := PackedVector3Array()
var cap_r := PackedFloat32Array()
var cap_digit := PackedInt32Array()   # -1 palma
var cap_phal := PackedInt32Array()
var cap_force := PackedFloat32Array()
var cap_gap := PackedFloat32Array()
var cap_sd := PackedFloat32Array()      # distância com sinal eixo x malha (diagnóstico / r2)
var cap_inside := PackedInt32Array()
var cap_maxpush := PackedFloat32Array()
var cap_behind := PackedInt32Array()     # empurrões "atrás da face" da r1 (diagnóstico)
var cand_off := PackedInt32Array()
var cand_idx := PackedInt32Array()

# controle
var close_speed: float = 4.0      # rad/s livre
var open_speed: float = 6.0
var force_gain: float = 1.5       # rad/(N s)
var max_ctrl_speed: float = 3.0   # rad/s
var slow_gap: float = 0.012       # m: desacelera perto da superfície
var force_tau: float = 0.02       # s
var contact_eps: float = 0.0005

# rodada 2 (flags; padrão = r1)
var thumb_mode: String = "r1"        # "r1" | "opposed" (polegar opõe os dedos + apoio da palma)
var force_est: String = "substep"    # "substep" (r1) | "frame" (média do frame anterior)
var inside_backoff: bool = false     # eixo dentro do corpo -> dígito recua em vez de seguir fechando
var force_frame_prev := PackedFloat32Array()
var n_palm: int = 3

var _digit_dir0: Array = []   # direções base por dígito (local)
var _digit_bend: Array = []   # direção para onde flexiona (local)
var _digit_base: Array = []

func _init(p_side: float, cfg: Dictionary = {}) -> void:
	side = p_side
	thumb_mode = cfg.get("thumb", "r1")
	force_est = cfg.get("force_est", "substep")
	inside_backoff = bool(cfg.get("inside_backoff", false))
	force_frame_prev.resize(5)
	force_frame_prev.fill(0.0)
	theta.resize(15)
	theta.fill(REST_FLEX)
	target_force.resize(5)
	target_force.fill(0.0)
	force_f.resize(5)
	force_f.fill(0.0)
	force_frame.resize(5)
	force_frame.fill(0.0)
	# palma (+ apoio/"heel" passivo na rodada 2: segura a reação do aperto dos dedos)
	n_palm = 4 if thumb_mode == "opposed" else 3
	for k in range(n_palm):
		_add_cap(HEEL_R if k == 3 else PALM_R, -1, 0)
	# polegar
	for j in range(3):
		_add_cap(THUMB_R[j], 0, j)
	# dedos
	for f in range(4):
		for j in range(3):
			_add_cap(FINGER_R[f][j], f + 1, j)
	var nc := cap_r.size()
	cap_a.resize(nc); cap_b.resize(nc); cap_a_prev.resize(nc); cap_b_prev.resize(nc)
	cap_force.resize(nc); cap_force.fill(0.0)
	cap_gap.resize(nc); cap_gap.fill(1e9)
	cand_off.resize(nc + 1); cand_off.fill(0)
	cap_sd.resize(nc); cap_sd.fill(1e9)
	cap_inside.resize(nc); cap_inside.fill(0)
	cap_maxpush.resize(nc); cap_maxpush.fill(0.0)
	cap_behind.resize(nc); cap_behind.fill(0)
	# direções
	var d0 := Vector3(side * -0.62, -0.30, -0.72).normalized()
	var tt := Vector3(side * 0.55, -0.80, -0.25).normalized()
	var tb := Vector3(side * -0.032, -0.006, 0.010)
	if thumb_mode == "opposed":
		# base atrás (+Z, lado do punho); fecha para -Z, contra os dedos (oposição real)
		# geometria escolhida por varredura offline (tools/offline_check_reach.py): toca S/M/L
		# só depois de começar a fechar (>15 %) e pelo lado de trás (z > 0)
		d0 = Vector3(side * -0.30, -0.70, 0.60).normalized()
		tt = Vector3(side * 0.25, -0.35, -0.90).normalized()
		tb = Vector3(side * -0.035, -0.010, 0.050)
	var u := (tt - d0 * tt.dot(d0)).normalized()
	_digit_base.append(tb)
	_digit_dir0.append(d0)
	_digit_bend.append(u)
	for f in range(4):
		var ps: float = side * float(FINGER_SPLAY[f])
		_digit_base.append(Vector3(side * float(FINGER_X[f]), -0.002, -0.045))
		_digit_dir0.append(Vector3(sin(ps), 0.0, -cos(ps)))
		_digit_bend.append(Vector3(0, -1, 0))
	compute_capsules()
	for c in range(nc):
		cap_a_prev[c] = cap_a[c]
		cap_b_prev[c] = cap_b[c]

func _add_cap(r: float, digit: int, phal: int) -> void:
	cap_r.append(r)
	cap_digit.append(digit)
	cap_phal.append(phal)

## Escrita via método: PackedArrays têm cópia-na-escrita; escrever em obj.arr de fora não persiste.
func set_target_force(f: float) -> void:
	target_force.fill(f)

func joint_max(d: int, j: int) -> float:
	if d == 0:
		return float(THUMB_MAX_OPP[j]) if thumb_mode == "opposed" else float(THUMB_MAX[j])
	return float(FINGER_MAX[j])

func phal_len(d: int, j: int) -> float:
	return float(THUMB_LEN[j]) if d == 0 else float(FINGER_LEN[d - 1][j])

func compute_capsules() -> void:
	var c := 0
	for k in range(3):
		cap_a[c] = xform * Vector3(PALM_X[k], PALM_Y, PALM_Z0)
		cap_b[c] = xform * Vector3(PALM_X[k], PALM_Y, PALM_Z1)
		c += 1
	if n_palm == 4:
		cap_a[c] = xform * Vector3(-0.030, HEEL_Y, HEEL_Z)
		cap_b[c] = xform * Vector3(0.030, HEEL_Y, HEEL_Z)
		c += 1
	for d in range(5):
		var p: Vector3 = _digit_base[d]
		var d0: Vector3 = _digit_dir0[d]
		var bend: Vector3 = _digit_bend[d]
		var phi := 0.0
		for j in range(3):
			phi += theta[d * 3 + j]
			var dir := d0 * cos(phi) + bend * sin(phi)
			var p2 := p + dir * phal_len(d, j)
			cap_a[c] = xform * p
			cap_b[c] = xform * p2
			p = p2
			c += 1

## Início do subpasso: guarda cápsulas anteriores e move a mão para a pose interpolada.
func begin_substep(alpha: float) -> void:
	for c in range(cap_r.size()):
		cap_a_prev[c] = cap_a[c]
		cap_b_prev[c] = cap_b[c]
	xform = xform_frame_start.interpolate_with(xform_target, alpha)
	compute_capsules()

func begin_frame() -> void:
	xform_frame_start = xform
	force_frame_prev = force_frame.duplicate()
	force_frame.fill(0.0)

## Controlador por subpasso (usa forças/gaps do subpasso que acabou de rodar).
func control(h: float, inv_substeps: float) -> void:
	var raw := PackedFloat32Array()
	raw.resize(5)
	raw.fill(0.0)
	var deepest := PackedInt32Array()
	deepest.resize(5)
	deepest.fill(-1)
	var gap_j := PackedFloat32Array()
	gap_j.resize(15)
	gap_j.fill(1e9)
	for c in range(cap_r.size()):
		var d := cap_digit[c]
		if d < 0:
			continue
		raw[d] += cap_force[c]
		var j := cap_phal[c]
		gap_j[d * 3 + j] = cap_gap[c]
		if cap_gap[c] < contact_eps:
			deepest[d] = maxi(deepest[d], j)
	var inside := PackedInt32Array()
	inside.resize(5)
	inside.fill(0)
	for c in range(cap_r.size()):
		if cap_digit[c] >= 0 and cap_inside[c] != 0:
			inside[cap_digit[c]] = 1
	var a := minf(1.0, h / force_tau)
	for d in range(5):
		var meas := force_frame_prev[d] if force_est == "frame" else raw[d]
		force_f[d] += (meas - force_f[d]) * a
		force_frame[d] += raw[d] * inv_substeps
		if mode == Mode.CLOSE and inside_backoff and inside[d] != 0:
			for j in range(3):
				theta[d * 3 + j] = maxf(theta[d * 3 + j] - max_ctrl_speed * h, 0.0)
			continue
		if mode == Mode.OPEN:
			for j in range(3):
				theta[d * 3 + j] = move_toward(theta[d * 3 + j], REST_FLEX, open_speed * h)
			continue
		var k := deepest[d]
		# articulações distais ao contato mais profundo fecham livremente, desacelerando perto da superfície
		for j in range(k + 1, 3):
			var g := 1e9
			for jj in range(j, 3):
				g = minf(g, gap_j[d * 3 + jj])
			var sp := close_speed * clampf(g / slow_gap, 0.15, 1.0)
			theta[d * 3 + j] = minf(theta[d * 3 + j] + sp * h, joint_max(d, j))
		# articulações até o contato: controle de força (admitância)
		if k >= 0:
			var e := target_force[d] - force_f[d]
			var dth := clampf(force_gain * e * h, -max_ctrl_speed * h, max_ctrl_speed * h)
			for j in range(0, k + 1):
				theta[d * 3 + j] = clampf(theta[d * 3 + j] + dth / float(k + 1), 0.0, joint_max(d, j))

func palm_force_frame() -> float:
	var f := 0.0
	for c in range(cap_r.size()):
		if cap_digit[c] < 0:
			f += cap_force[c]
	return f

func palm_touching(tol: float) -> bool:
	for c in range(cap_r.size()):
		if cap_digit[c] < 0 and cap_gap[c] < tol:
			return true
	return false

## Travessia máxima de cápsula entre duas poses (para subpassos adaptativos).
func max_capsule_travel(from: Transform3D, to: Transform3D) -> float:
	var m := 0.0
	for c in range(cap_r.size()):
		var la := xform.affine_inverse() * cap_a[c]
		var lb := xform.affine_inverse() * cap_b[c]
		m = maxf(m, ((to * la) - (from * la)).length())
		m = maxf(m, ((to * lb) - (from * lb)).length())
	return m

func min_radius() -> float:
	var m := 1e9
	for r in cap_r:
		m = minf(m, r)
	return m

func digits_in_contact() -> int:
	var cnt := 0
	for d in range(5):
		var touching := false
		for c in range(cap_r.size()):
			if cap_digit[c] == d and cap_gap[c] < contact_eps:
				touching = true
		if touching:
			cnt += 1
	return cnt
