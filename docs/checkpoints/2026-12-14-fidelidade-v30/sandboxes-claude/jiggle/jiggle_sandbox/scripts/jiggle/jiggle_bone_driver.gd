class_name JiggleBoneDriver
extends Node
## Liga SpringPoints a ossos de um Skeleton3D.
##
## - Sub-passos fixos (substep_hz) independentes do tick de física: o resultado
##   não muda com 30/60/144 Hz (ver README, tabela de independência de passo).
## - A âncora é interpolada (posição lerp + rotação slerp) dentro do quadro,
##   senão o alvo "teleporta" no 1º sub-passo e gera tremor.
## - Lê a cadeia de poses manualmente (get_bone_pose de cada pai) para não
##   depender de quando o Skeleton3D recalcula as poses globais.
## - Escreve a pose do osso de jiggle (posição/rotação/escala); a malha
##   skinnada na GPU segue sem custo de CPU.

@export var params: JiggleParams
@export var substep_hz: float = 240.0
## Se a âncora pular mais que isto num quadro, reinicia (evita "chicote" ao teletransportar).
@export var teleport_distance: float = 1.0

var skeleton: Skeleton3D
var bone_ids: PackedInt32Array = PackedInt32Array()
var springs: Array[SpringPoint] = []
## Âncoras (mundo) do último quadro — usadas também pelas métricas e pela roupa.
var anchors: Array[Transform3D] = []
var _rest: Array[Transform3D] = []


func setup(p_skeleton: Skeleton3D, p_bones: PackedInt32Array, p_rest_lengths: PackedFloat32Array) -> void:
	skeleton = p_skeleton
	bone_ids = p_bones
	springs.clear()
	anchors.clear()
	_rest.clear()
	for i in p_bones.size():
		var b := p_bones[i]
		_rest.append(skeleton.get_bone_rest(b))
		var bind_basis := (skeleton.global_transform.basis * skeleton.get_bone_global_rest(b).basis).orthonormalized()
		springs.append(SpringPoint.new(p_rest_lengths[i], bind_basis))
		anchors.append(Transform3D.IDENTITY)
	reset_all()


## Pose global (mundo) de um osso, compondo get_bone_pose ao longo da cadeia.
func bone_global(bone: int) -> Transform3D:
	var t := skeleton.get_bone_pose(bone)
	var p := skeleton.get_bone_parent(bone)
	while p >= 0:
		t = skeleton.get_bone_pose(p) * t
		p = skeleton.get_bone_parent(p)
	return skeleton.global_transform * t


## Âncora = osso pai na pose atual * repouso do osso de jiggle.
func anchor_of(index: int) -> Transform3D:
	var b := bone_ids[index]
	return bone_global(skeleton.get_bone_parent(b)) * _rest[index]


func reset_all() -> void:
	for i in springs.size():
		anchors[i] = anchor_of(i)
		springs[i].reset(anchors[i])
		_write_pose(i)


func add_impulse_all(delta_v: Vector3) -> void:
	for sp in springs:
		sp.add_velocity(delta_v)


func step(dt: float) -> void:
	var n := maxi(1, ceili(dt * substep_hz - 1e-4))
	var h := dt / float(n)
	for i in springs.size():
		var now := anchor_of(i)
		var prev := anchors[i]
		if now.origin.distance_to(prev.origin) > teleport_distance:
			springs[i].reset(now)
		else:
			for s in n:
				var a0 := prev.interpolate_with(now, float(s) / float(n))
				var a1 := prev.interpolate_with(now, float(s + 1) / float(n))
				springs[i].step(a1, a0, h, params)
		anchors[i] = now
		_write_pose(i)


func _write_pose(i: int) -> void:
	var sp := springs[i]
	sp.compute_pose(anchors[i], params)
	var rest := _rest[i]
	var b := bone_ids[i]
	skeleton.set_bone_pose_position(b, rest.origin + rest.basis * sp.pose_offset)
	skeleton.set_bone_pose_rotation(b, rest.basis.get_rotation_quaternion() * sp.pose_rotation)
	skeleton.set_bone_pose_scale(b, sp.pose_scale)
