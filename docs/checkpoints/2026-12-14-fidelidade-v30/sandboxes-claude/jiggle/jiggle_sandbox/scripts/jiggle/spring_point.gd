class_name SpringPoint
extends RefCounted
## Solver de mola/amortecedor para a ponta de UM osso de jiggle.
##
## - Estado (posição/velocidade) em espaço de mundo: a inércia aparece sozinha
##   quando a âncora (osso pai) acelera, gira ou para.
## - Integração Euler semi-implícita (velocidade antes da posição), a mesma da
##   maioria dos motores de física de jogos; estável para omega*h << 2.
## - Mola e amortecedor agem sobre o deslocamento/velocidade RELATIVOS ao alvo
##   (ponta na pose de repouso). Amortecer a velocidade absoluta criaria um
##   "arrasto" permanente quando o tronco anda em velocidade constante.
## - Componente axial (ao longo do osso) com rigidez maior: pouco estica.
## - Não depende de Node nem de Skeleton3D: portável para qualquer driver.

const GRAVITY := Vector3(0.0, -9.81, 0.0)
const AXIS_LOCAL := Vector3(0.0, 0.0, 1.0)

var rest_length: float = 0.1
var position: Vector3 = Vector3.ZERO
var velocity: Vector3 = Vector3.ZERO
var limit_hit: bool = false
## Inversa da base da âncora na pose de bind (para compensar a gravidade).
var bind_basis_inverse: Basis = Basis.IDENTITY

# Saída de compute_pose(), em espaço local da âncora (= repouso do osso).
var pose_rotation: Quaternion = Quaternion.IDENTITY
var pose_scale: Vector3 = Vector3.ONE
var pose_offset: Vector3 = Vector3.ZERO
var tip_local: Vector3 = Vector3.ZERO
var swing_degrees: float = 0.0


func _init(p_rest_length: float = 0.1, p_bind_basis: Basis = Basis.IDENTITY) -> void:
	rest_length = p_rest_length
	bind_basis_inverse = p_bind_basis.inverse()


func tip_rest_local() -> Vector3:
	return AXIS_LOCAL * rest_length


func reset(anchor: Transform3D) -> void:
	position = anchor * tip_rest_local()
	velocity = Vector3.ZERO
	limit_hit = false


func add_velocity(delta_v: Vector3) -> void:
	velocity += delta_v


## Um sub-passo de duração h. anchor_prev/anchor = âncora no início/fim do sub-passo.
func step(anchor: Transform3D, anchor_prev: Transform3D, h: float, params: JiggleParams) -> void:
	var m := params.mass
	var k := params.stiffness
	var ka := k * params.axial_multiplier
	var c := params.damping_coefficient(k)
	var ca := params.damping_coefficient(ka)

	var target := anchor * tip_rest_local()
	var target_prev := anchor_prev * tip_rest_local()
	var target_velocity := (target - target_prev) / h
	var axis := anchor.basis.z.normalized()

	var rel := position - target
	var vrel := velocity - target_velocity
	var rel_axial := axis * rel.dot(axis)
	var vrel_axial := axis * vrel.dot(axis)

	var force := -k * (rel - rel_axial) - ka * rel_axial - c * (vrel - vrel_axial) - ca * vrel_axial
	# Gravidade + compensação: na pose de bind as duas se anulam; ao inclinar o
	# tronco sobra a diferença, que puxa a massa para baixo de forma realista.
	var g := GRAVITY * (params.gravity_scale * m)
	force += g + anchor.basis * (-(bind_basis_inverse * g))

	velocity += force / m * h
	position += velocity * h
	JiggleLimits.apply(self, anchor, target_velocity, params)


## Converte a ponta simulada em pose local do osso: rotação parcial (swing_rotation)
## + escala que preserva volume + translação que faz a ponta cair exatamente em tip_local.
func compute_pose(anchor: Transform3D, params: JiggleParams) -> void:
	tip_local = anchor.affine_inverse() * position
	var length := tip_local.length()
	if length < 1e-6:
		pose_rotation = Quaternion.IDENTITY
		pose_scale = Vector3.ONE
		pose_offset = Vector3.ZERO
		swing_degrees = 0.0
		return
	var dir := tip_local / length
	swing_degrees = rad_to_deg(acos(clampf(dir.z, -1.0, 1.0)))
	var full := Quaternion(AXIS_LOCAL, dir)
	pose_rotation = Quaternion.IDENTITY.slerp(full, params.swing_rotation)
	var s := length / rest_length
	var inv_sqrt := 1.0 / sqrt(s)
	pose_scale = Vector3(inv_sqrt, inv_sqrt, s)
	pose_offset = tip_local - Basis(pose_rotation) * (pose_scale * tip_rest_local())
