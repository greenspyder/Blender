extends RefCounted
## Repouso da BUBUROSTO. Some em posição, contato, agarre, clímax e peça apresentada.
## O sorriso e a sobrancelha entram depois do humor adulto, nos canais que ele já zera.
## O corpo só pede apply_grip. O olhar compõe o osso facial sobre o repouso importado.

const YAW := .13
const PITCH := .08

var phase := 0.
var eye_rest := {}

func resting(game) -> bool:
	if game == null or game.profile == null: return false
	if str(game.profile.character_id) != "buburosto": return false
	if game.positions != null and game.positions.active(): return false
	var adult = game.adult
	if adult == null: return true
	if str(adult.contact) != "": return false
	if bool(adult.grip_active): return false
	if str(adult.present_kind) != "": return false
	if float(adult.ejaculation) > 0.: return false
	if float(adult.climax) > 0.: return false
	if str(adult.zone_mode) != "": return false
	return true

func expression(time: float) -> Dictionary:
	return {
		"smile": .22 + .16 * sin(time * .31),
		"brow_l": .16 + .10 * sin(time * .23 + .8),
		"brow_r": .10 + .08 * sin(time * .19 + 1.7),
		"tired": .04 + .02 * sin(time * .17),
	}

func glance(time: float) -> Vector2:
	return Vector2(sin(time * .41) * YAW, sin(time * .27 + 1.1) * PITCH)

func step(game, dt: float) -> void:
	if game == null or game.profile == null: return
	if str(game.profile.character_id) != "buburosto": return
	# A câmera livre não alimenta sorriso, olhar nem balanço. O osso do olho volta ao repouso.
	if game.get("observation") != null and bool(game.observation.detached):
		_eyes(game, Vector2.ZERO)
		return
	if not resting(game):
		_eyes(game, Vector2.ZERO)
		return
	phase += dt
	var mood := expression(phase)
	_shape(game, "Rosto", "Mouth_Smile01", float(mood.smile))
	_shape(game, "Rosto", "Eye_Tired", float(mood.tired))
	_shape(game, "Sobrancelhas", "Brow_Up_L", float(mood.brow_l))
	_shape(game, "Sobrancelhas", "Brow_Up_R", float(mood.brow_r))
	_eyes(game, glance(phase))
	_body(game, dt)

func _root(game) -> Node:
	var sk: Skeleton3D = game.sk
	if sk == null: return null
	var node: Node = sk
	while node.get_parent() != null and node.get_parent() != game:
		node = node.get_parent()
	return node

func _shape(game, mesh_name: String, shape: String, value: float) -> void:
	var root := _root(game)
	if root == null: return
	var mesh := root.find_child(mesh_name, true, false) as MeshInstance3D
	if mesh == null: return
	var index := mesh.find_blend_shape_by_name(shape)
	if index >= 0: mesh.set_blend_shape_value(index, value)

func _eyes(game, aim: Vector2) -> void:
	var sk: Skeleton3D = game.sk
	if sk == null: return
	var spin := Basis.from_euler(Vector3(aim.x, 0., aim.y)).get_rotation_quaternion()
	for bone in ["EyeBone_L_A01", "EyeBone_R_A01"]:
		var id := sk.find_bone(bone)
		if id < 0: continue
		if not eye_rest.has(bone): eye_rest[bone] = sk.get_bone_pose_rotation(id)
		sk.set_bone_pose_rotation(id, eye_rest[bone] * spin)

func _body(game, dt: float) -> void:
	if game.core == null or game.sk == null: return
	if game.core.bodies.is_empty(): return
	if game.composer != null and float(game.composer.actions.head.weight) > .2: return
	var id: int = int(game.core.ids.get("pelvis", -1))
	if id < 0: return
	var leg: float = game.core.leg
	var local := Vector3(0., .05, 0.) * leg
	var point: Vector3 = game.sk.global_transform * game.sk.get_bone_global_pose(id) * local
	var side: Vector3 = game.sk.global_basis.x.normalized() * sin(phase * .5) * .007 * leg
	game.core.apply_grip("pelvis", local, point + side, dt * .045)
