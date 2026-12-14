extends RefCounted
## Núcleo mensurável de um membro: Skeleton3D + pesos + auxiliares (tabela) + skinning CPU + métricas.
## Sem dependência de cena: usado pela UI (limb_view.gd) e pelos testes headless (tools/).

const Cfg = preload("res://scripts/limb_config.gd")
const Builder = preload("res://scripts/limb_builder.gd")
const Skinner = preload("res://scripts/cpu_skinner.gd")
const Solver = preload("res://scripts/aux_rig_solver.gd")

enum SkinMode { LBS, DQS }

var skin_mode: int = SkinMode.LBS
var use_helper := false
var n_twist := 0
var table = null
var mesh: Dictionary
var metrics = null
var skeleton: Skeleton3D = null
var solver = null
var names := PackedStringArray()
var w_bones := PackedInt32Array()
var w_weights := PackedFloat64Array()
var deformed := PackedVector3Array()
var last_solve_usec := 0
var last_skin_usec := 0

var _bend_deg := 0.0
var _az_deg := 0.0
var _twist_deg := 0.0


func _init(p_table, p_mesh: Dictionary, p_metrics, p_mode: int, p_helper: bool, p_twist: int) -> void:
	table = p_table
	mesh = p_mesh
	metrics = p_metrics
	skin_mode = p_mode
	use_helper = p_helper
	n_twist = p_twist
	skeleton = Skeleton3D.new()
	skeleton.name = "Skeleton3D"
	solver = Solver.new()
	rebuild()


func rebuild() -> void:
	var zone: Vector2 = table.twist_zone()
	skeleton.clear_bones()
	for b in Builder.bone_layout(n_twist, use_helper, zone):
		skeleton.add_bone(b["name"])
		var i := skeleton.find_bone(b["name"])
		if String(b["parent"]) != "":
			skeleton.set_bone_parent(i, skeleton.find_bone(b["parent"]))
		skeleton.set_bone_rest(i, Transform3D(Basis.IDENTITY, b["offset"]))
		skeleton.reset_bone_pose(i)
	var w := Builder.build_weights(mesh["rest"], n_twist, use_helper, zone)
	names = w["names"]
	w_bones = w["bones"]
	w_weights = w["weights"]
	solver.setup(table.build_rules(n_twist, use_helper), skeleton)
	set_pose(_bend_deg, _az_deg, _twist_deg)


func set_twist_count(n: int) -> void:
	if n != n_twist:
		n_twist = n
		rebuild()


## Dobra do cotovelo (D) em torno de um eixo no plano XZ com azimute `az_deg`; torção do punho (E) em Y.
func set_pose(bend_deg: float, az_deg: float, twist_deg: float) -> void:
	_bend_deg = bend_deg
	_az_deg = az_deg
	_twist_deg = twist_deg
	var a := deg_to_rad(az_deg)
	var axis := Vector3(cos(a), 0.0, sin(a))
	skeleton.set_bone_pose_rotation(skeleton.find_bone("D"), Quaternion(axis, deg_to_rad(bend_deg)))
	skeleton.set_bone_pose_rotation(skeleton.find_bone("E"), Quaternion(Vector3.UP, deg_to_rad(twist_deg)))


func update() -> void:
	var t0 := Time.get_ticks_usec()
	if solver.rules.size() > 0:
		solver.solve(skeleton)
	var t1 := Time.get_ticks_usec()
	var mats := Skinner.skin_matrices(skeleton)
	if skin_mode == SkinMode.DQS:
		deformed = Skinner.skin_dqs(mesh["rest"], w_bones, w_weights, mats)
	else:
		deformed = Skinner.skin_lbs(mesh["rest"], w_bones, w_weights, mats)
	var t2 := Time.get_ticks_usec()
	last_solve_usec = t1 - t0
	last_skin_usec = t2 - t1


func evaluate(region: Vector2) -> Dictionary:
	return metrics.evaluate(deformed, region)


func bone_global_position(bone_name: String) -> Vector3:
	var i := skeleton.find_bone(bone_name)
	if i < 0:
		return Vector3.ZERO
	var t := Transform3D.IDENTITY
	while i >= 0:
		var pose := Transform3D(Basis(skeleton.get_bone_pose_rotation(i)), skeleton.get_bone_pose_position(i))
		t = pose * t
		i = skeleton.get_bone_parent(i)
	return t.origin


func dispose() -> void:
	if is_instance_valid(skeleton) and not skeleton.is_inside_tree():
		skeleton.free()
