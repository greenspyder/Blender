extends Control

## Menu V2 — pose selection shell (Hibana only, no character selection).
## Static pose list from the Hibana Blender files. Agent 11 wires the real
## poses later; selecting a pose currently only records the choice.

signal pose_selected(pose_id: String)

const STAGE_SCENE := "res://ui/menu_v2/pose_stage.tscn"

const POSES: Array[String] = [
	"ride",
	"blow",
	"blow_grossa",
	"amazon",
	"ass",
	"boner",
	"cum",
	"titjob",
	"opening",
	"base",
]

const POSE_DISPLAY: Dictionary = {
	"ride": "Ride",
	"blow": "Blow",
	"blow_grossa": "Blow (grossura)",
	"amazon": "Amazon",
	"ass": "Ass",
	"boner": "Boner",
	"cum": "Cum",
	"titjob": "Titjob",
	"opening": "Opening (tilt)",
	"base": "Base (referência)",
}

var selected_pose: String = ""

@onready var _pose_list: VBoxContainer = $Margin/VBox/PoseList
@onready var _status_label: Label = $Margin/VBox/StatusLabel


func _ready() -> void:
	_build_pose_buttons()
	_build_male_button()
	_build_menu_v1_button()


func _build_pose_buttons() -> void:
	for pose_id in POSES:
		var button := Button.new()
		button.text = String(POSE_DISPLAY.get(pose_id, pose_id.capitalize()))
		button.pressed.connect(_on_pose_pressed.bind(pose_id))
		_pose_list.add_child(button)


## Male partner viewer (Sam, from hibana_base.blend): a separate entry,
## not a Hibana pose — the registry only ever lists hibana_* poses.
func _build_male_button() -> void:
	var button := Button.new()
	button.text = "Male (Sam)"
	button.pressed.connect(_on_male_pressed)
	_pose_list.add_child(button)


## Legacy Menu V1 (gameplay/main.tscn): not deleted, kept reachable from
## Menu V2. There is no settings screen yet, so the entry lives in the
## main menu, after the poses. The registry owns the scene change.
func _build_menu_v1_button() -> void:
	var button := Button.new()
	button.text = "Menu V1"
	button.pressed.connect(_on_menu_v1_pressed)
	_pose_list.add_child(button)


func _on_menu_v1_pressed() -> void:
	_status_label.text = "Abrindo Menu V1..."
	print("[MenuV2] opening Menu V1")
	PoseRegistry.open_menu_v1()


func _on_male_pressed() -> void:
	selected_pose = "male"
	_status_label.text = "Pose escolhida: Male (Sam)"
	pose_selected.emit("male")
	print("[MenuV2] male viewer selected")
	_open_stage("male", "res://poses/male_base.gd")


func _on_pose_pressed(pose_id: String) -> void:
	selected_pose = pose_id
	_status_label.text = "Pose escolhida: %s" % pose_id
	pose_selected.emit(pose_id)
	print("[MenuV2] pose selected: %s" % pose_id)
	# Entrar na pose: o script vem do registro (não da lista estática),
	# e o palco recebe pose_id + script_path por metadata.
	var script_path := _script_path_for(pose_id)
	if script_path.is_empty():
		_status_label.text = "Pose indisponível: %s" % pose_id
		push_warning("[MenuV2] pose %s not found in registry." % pose_id)
		return
	_open_stage(pose_id, script_path)


func _open_stage(pose_id: String, script_path: String) -> void:
	var stage_scene := load(STAGE_SCENE) as PackedScene
	if stage_scene == null:
		_status_label.text = "Palco da pose indisponível."
		push_warning("[MenuV2] could not load pose_stage.tscn.")
		return
	var stage := stage_scene.instantiate() as Node3D
	if stage == null:
		_status_label.text = "Palco da pose indisponível."
		return
	stage.set_meta("pose_id", pose_id)
	stage.set_meta("pose_script_path", script_path)
	get_tree().change_scene_to_node(stage)


func _script_path_for(pose_id: String) -> String:
	for pose in PoseRegistry.get_poses():
		if str(pose.get("id", "")) == pose_id:
			return str(pose.get("script_path", ""))
	return ""
