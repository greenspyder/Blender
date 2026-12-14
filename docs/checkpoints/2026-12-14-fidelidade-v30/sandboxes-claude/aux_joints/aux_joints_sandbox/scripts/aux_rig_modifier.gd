extends SkeletonModifier3D
## Caminho de produção (skinning de GPU): coloque como filho do Skeleton3D do personagem.
## Os ossos auxiliares precisam existir no esqueleto com os nomes da tabela (H, T1..Tn ...).
## Requer Godot >= 4.5 (_process_modification_with_delta). Em 4.3/4.4 renomeie para
## _process_modification() sem argumento.

const Solver = preload("res://scripts/aux_rig_solver.gd")
const Table = preload("res://scripts/aux_rig_table.gd")

@export_file("*.json") var table_path := "res://data/aux_rig_table.json"
@export_range(0.0, 1.0) var gain := 1.0
@export_enum("curve", "rbf", "rot_only") var driver_mode := "curve"
@export_range(0, 16) var twist_bone_count := 3
@export var include_volume_helper := true
@export var twist_scale_enabled := false

var _solver = null


func _ready() -> void:
	_rebuild()


func _rebuild() -> void:
	var sk := get_skeleton()
	if sk == null:
		return
	var table = Table.new()
	if not table.load_file(table_path):
		return
	_solver = Solver.new()
	_solver.setup(table.build_rules(twist_bone_count, include_volume_helper), sk)


func _skeleton_changed(_old: Skeleton3D, _new: Skeleton3D) -> void:
	_rebuild()


func _process_modification_with_delta(_delta: float) -> void:
	var sk := get_skeleton()
	if sk == null or _solver == null:
		return
	_solver.gain = gain
	_solver.mode = driver_mode
	_solver.twist_scale_enabled = twist_scale_enabled
	_solver.solve(sk)
