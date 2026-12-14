class_name BodyRig
extends RefCounted
## Corpo cinemático procedural: quadril, tronco, pescoço, cabeça, ombros.
## Personagem olha para +Z, Y para cima. Inclinação positiva = tronco/cabeça para a frente.
## Colisores simples (esfera/cápsula), no estilo de SpringBoneCollision3D / VRM / KawaiiPhysics.

const HEAD_R := 0.105
const NECK_R := 0.05
const TORSO_R := 0.13
const SHOULDER_R := 0.06

var hip := Vector3.ZERO
var neck_base := Vector3.ZERO
var head_center := Vector3.ZERO
var R_torso := Basis.IDENTITY
var R_head := Basis.IDENTITY
var R_head_inv := Basis.IDENTITY

# colisores: tipo (0 esfera, 1 cápsula), a, b, raio
var col_type := PackedInt32Array()
var col_a := PackedVector3Array()
var col_b := PackedVector3Array()
var col_r := PackedFloat32Array()
var fillers_on := false  # v5: colisores de preenchimento de vinco (nuca, alto das costas, trapézio)
const NCOL := 9
var contact_mask := 0x1FF  # paridade: colisores que resolvem contato (métricas usam todos)
var last_col := -1         # paridade: resultado do último push_out (colisor mais fundo, profundidade, normal)
var last_depth := 0.0
var last_n := Vector3.ZERO

var scen: Dictionary = {}
var _keys: Array = []
var _poses: Dictionary = {}


func setup(scenario: Dictionary) -> void:
	scen = scenario
	_keys = scenario["keys"]
	_poses = scenario["poses"]
	col_type.resize(NCOL)
	col_a.resize(NCOL)
	col_b.resize(NCOL)
	col_r.resize(NCOL)
	set_time(0.0)


static func smoothstep01(u: float) -> float:
	u = clampf(u, 0.0, 1.0)
	return u * u * (3.0 - 2.0 * u)


## Retorna [torso_deg, head_deg, yaw_deg, hip_y] no instante t.
func sample(t: float) -> PackedFloat64Array:
	var n := _keys.size()
	var pa: Dictionary = _poses[_keys[0][1]]
	var pb: Dictionary = pa
	var u := 0.0
	if t >= float(_keys[n - 1][0]):
		pa = _poses[_keys[n - 1][1]]
		pb = pa
	else:
		for i in range(n - 1):
			var t0 := float(_keys[i][0])
			var t1 := float(_keys[i + 1][0])
			if t >= t0 and t < t1:
				pa = _poses[_keys[i][1]]
				pb = _poses[_keys[i + 1][1]]
				u = smoothstep01((t - t0) / (t1 - t0))
				break
	var torso := lerpf(float(pa["torso_deg"]), float(pb["torso_deg"]), u)
	var head := lerpf(float(pa["head_deg"]), float(pb["head_deg"]), u)
	var hy := lerpf(float(pa["hip_y"]), float(pb["hip_y"]), u)
	var yaw := 0.0
	var sh: Dictionary = scen["shake"]
	var s0 := float(sh["start"])
	var s1 := float(sh["end"])
	if t > s0 and t < s1:
		var ramp := float(sh["ramp"])
		var env := minf(smoothstep01((t - s0) / ramp), smoothstep01((s1 - t) / ramp))
		yaw = float(sh["yaw_deg"]) * sin(TAU * float(sh["hz"]) * (t - s0)) * env
	return PackedFloat64Array([torso, head, yaw, hy])


func set_time(t: float) -> void:
	var p := sample(t)
	set_pose(p[0], p[1], p[2], p[3])


func set_pose(torso_deg: float, head_deg: float, yaw_deg: float, hip_y: float) -> void:
	hip = Vector3(0.0, hip_y, 0.0)
	R_torso = Basis(Vector3(1, 0, 0), deg_to_rad(torso_deg))
	var R_neck := R_torso * Basis(Vector3(1, 0, 0), deg_to_rad(head_deg))
	R_head = R_neck * Basis(Vector3(0, 1, 0), deg_to_rad(yaw_deg))
	R_head_inv = R_head.transposed()
	neck_base = hip + R_torso * Vector3(0.0, 0.50, 0.0)
	head_center = neck_base + R_neck * Vector3(0.0, 0.17, 0.0)
	# 0 cabeça (esfera)
	col_type[0] = 0; col_a[0] = head_center; col_b[0] = head_center; col_r[0] = HEAD_R
	# 1 pescoço
	col_type[1] = 1; col_a[1] = neck_base; col_b[1] = neck_base + R_neck * Vector3(0.0, 0.09, 0.0); col_r[1] = NECK_R
	# 2 tronco/costas
	col_type[2] = 1; col_a[2] = hip + R_torso * Vector3(0.0, 0.05, 0.0); col_b[2] = neck_base + R_torso * Vector3(0.0, -0.06, 0.0); col_r[2] = TORSO_R
	# 3 ombros (uma cápsula de ombro a ombro)
	col_type[3] = 1; col_a[3] = neck_base + R_torso * Vector3(-0.17, -0.03, 0.0); col_b[3] = neck_base + R_torso * Vector3(0.17, -0.03, 0.0); col_r[3] = SHOULDER_R
	# 4 (reservado: igual à cabeça, mantém 5 colisores fixos para custo comparável)
	col_type[4] = 0; col_a[4] = head_center; col_b[4] = head_center; col_r[4] = 0.0
	# 5..8 (v5) preenchimento de vincos côncavos; raio 0 = desligado
	var fr := 1.0 if fillers_on else 0.0
	col_type[5] = 0; col_a[5] = neck_base + R_neck * Vector3(0.0, 0.06, -0.035); col_b[5] = col_a[5]; col_r[5] = 0.07 * fr
	col_type[6] = 0; col_a[6] = neck_base + R_torso * Vector3(0.0, 0.0, -0.04); col_b[6] = col_a[6]; col_r[6] = 0.09 * fr
	col_type[7] = 1; col_a[7] = neck_base + R_torso * Vector3(-0.05, 0.08, -0.01); col_b[7] = neck_base + R_torso * Vector3(-0.17, 0.0, 0.0); col_r[7] = 0.045 * fr
	col_type[8] = 1; col_a[8] = neck_base + R_torso * Vector3(0.05, 0.08, -0.01); col_b[8] = neck_base + R_torso * Vector3(0.17, 0.0, 0.0); col_r[8] = 0.045 * fr


func _closest(i: int, p: Vector3) -> Vector3:
	if col_type[i] == 0:
		return col_a[i]
	var a := col_a[i]
	var ab := col_b[i] - a
	var t := clampf((p - a).dot(ab) / ab.dot(ab), 0.0, 1.0)
	return a + ab * t


## Empurra p para fora de todos os colisores (raio do colisor + r_hit).
func push_out(p: Vector3, r_hit: float) -> Vector3:
	last_col = -1
	last_depth = 0.0
	for i in col_type.size():
		if col_r[i] <= 0.0 or ((contact_mask >> i) & 1) == 0:
			continue
		var c := _closest(i, p)
		var d := p - c
		var dist := d.length()
		var rr := col_r[i] + r_hit
		if dist < rr:
			if dist < 1e-9:
				d = R_head * Vector3.UP
				dist = 1.0
			if rr - dist > last_depth:
				last_depth = rr - dist
				last_col = i
				last_n = d / dist
			p = c + d * (rr / dist)
	return p


## Penetração (m) do ponto contra o pior colisor, com meia espessura visível r_vis.
func penetration(p: Vector3, r_vis: float) -> float:
	var worst := 0.0
	for i in col_type.size():
		if col_r[i] <= 0.0:
			continue
		var pen := col_r[i] + r_vis - (p - _closest(i, p)).length()
		if pen > worst:
			worst = pen
	return worst


## Menor folga (m) entre o ponto e a superfície dos colisores.
func min_gap(p: Vector3) -> float:
	var g := 1e9
	for i in col_type.size():
		if col_r[i] <= 0.0:
			continue
		var gap := (p - _closest(i, p)).length() - col_r[i]
		if gap < g:
			g = gap
	return g
