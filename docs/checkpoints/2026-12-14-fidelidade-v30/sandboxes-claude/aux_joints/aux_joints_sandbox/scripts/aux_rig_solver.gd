extends RefCounted
## Aplica as regras da tabela num Skeleton3D: lê a pose local dos ossos driver e escreve a pose
## dos ossos auxiliares. Mesmo código roda no sandbox (chamado direto) e no SkeletonModifier3D
## (scripts/aux_rig_modifier.gd) para uso com skinning de GPU.

const QU = preload("res://scripts/quat_util.gd")

## Intensidade global dos auxiliares (0 = desligados, 1 = calibrado).
var gain := 1.0
## "curve" (ângulo de swing -> curva), "rbf" (direção de swing -> RBF), "rot_only" (só fração de rotação).
var mode := "curve"
## Ativa a curva de escala radial dos twist bones (compensa a perda residual entre twist bones).
var twist_scale_enabled := false

var rules: Array = []
var _bone: PackedInt32Array = PackedInt32Array()
var _driver: PackedInt32Array = PackedInt32Array()


func setup(p_rules: Array, skeleton: Skeleton3D) -> void:
	rules = []
	_bone = PackedInt32Array()
	_driver = PackedInt32Array()
	for r in p_rules:
		var b := skeleton.find_bone(r.bone)
		var d := skeleton.find_bone(r.driver_bone)
		if b < 0 or d < 0:
			push_warning("regra ignorada: osso %s ou driver %s ausente" % [r.bone, r.driver_bone])
			continue
		rules.append(r)
		_bone.append(b)
		_driver.append(d)


func solve(skeleton: Skeleton3D) -> void:
	for i in rules.size():
		var r = rules[i]
		var q := skeleton.get_bone_pose_rotation(_driver[i])
		var st := QU.swing_twist(q, r.twist_axis)
		var sw: Quaternion = st[0]
		var tw: Quaternion = st[1]
		var b := _bone[i]
		if r.kind == "twist_bone":
			var ang := QU.twist_angle(tw, r.twist_axis)
			var rot := Quaternion(r.twist_axis, ang * r.twist_fraction * gain)
			var s := 1.0
			if twist_scale_enabled and r.twist_scale_keys.size() > 0:
				s = QU.interp(r.twist_scale_keys, r.twist_scale_vals, absf(rad_to_deg(ang)))
				s = 1.0 + (s - 1.0) * gain
			skeleton.set_bone_pose_position(b, r.rest_offset)
			skeleton.set_bone_pose_rotation(b, rot)
			skeleton.set_bone_pose_scale(b, QU.radial_scale(r.twist_axis, s))
		else:
			var axis: Vector3 = r.twist_axis
			var d := sw * axis
			var phi := rad_to_deg(acos(clampf(d.dot(axis), -1.0, 1.0)))
			var push := 0.0
			var scl := 1.0
			if mode == "curve":
				push = QU.interp(r.curve_keys, r.curve_push, phi)
				scl = QU.interp(r.curve_keys, r.curve_scale, phi)
			elif mode == "rbf" and r.has_rbf:
				var o: Vector2 = r.rbf_eval(d)
				push = o.x
				scl = 1.0 + o.y
			# direção para onde o membro dobra (no plano perpendicular ao eixo); lado externo = oposto
			var horiz := d - axis * d.dot(axis)
			var outer := Vector3.ZERO
			if horiz.length() > 1e-6:
				outer = -horiz.normalized()
			push *= gain
			scl = 1.0 + (scl - 1.0) * gain
			var rot := QU.power_identity(sw, r.swing_fraction * gain)
			skeleton.set_bone_pose_position(b, r.rest_offset + outer * push * r.push_radius)
			skeleton.set_bone_pose_rotation(b, rot)
			skeleton.set_bone_pose_scale(b, QU.radial_scale(axis, scl))
