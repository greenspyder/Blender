extends Control

## Menu V2 — pose selection shell (Hibana only, no character selection).
## Static pose list from the Hibana Blender files. Agent 11 wires the real
## poses later; selecting a pose currently only records the choice.

signal pose_selected(pose_id: String)

const POSES: Array[String] = [
	"ride",
	"blow",
	"amazon",
	"ass",
	"boner",
	"cum",
	"base",
]

const POSE_DISPLAY: Dictionary = {
	"ride": "Ride",
	"blow": "Blow",
	"amazon": "Amazon",
	"ass": "Ass",
	"boner": "Boner",
	"cum": "Cum",
	"base": "Base (referência)",
}

var selected_pose: String = ""

@onready var _pose_list: VBoxContainer = $Margin/VBox/PoseList
@onready var _status_label: Label = $Margin/VBox/StatusLabel


func _ready() -> void:
	_build_pose_buttons()


func _build_pose_buttons() -> void:
	for pose_id in POSES:
		var button := Button.new()
		button.text = String(POSE_DISPLAY.get(pose_id, pose_id.capitalize()))
		button.pressed.connect(_on_pose_pressed.bind(pose_id))
		_pose_list.add_child(button)


func _on_pose_pressed(pose_id: String) -> void:
	selected_pose = pose_id
	_status_label.text = "Pose escolhida: %s" % pose_id
	pose_selected.emit(pose_id)
	print("[MenuV2] pose selected: %s" % pose_id)
