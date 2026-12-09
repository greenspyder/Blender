class_name PoseRegistry
extends RefCounted
## Menu V2 pose registry (Hibana only).
##
## Discovers the new Hibana poses at runtime from res://poses/ and exposes
## them to ui/menu_v2/menu_v2.gd. Only files named hibana_<id>.gd are ever
## listed, so legacy V1 poses (rear, chair, prone, oral, stand_lean, ...)
## and legacy characters (Rosé, BUBUROSTO, Burnice) can never appear here.
##
## Pose-file contract (agents 4-10, game/poses/hibana_<id>.gd):
##   - File name defines the pose id: hibana_ride.gd -> id "ride".
##   - Optional constants, read when present:
##       const POSE_NAME := "Ride"            # display name
##       const POSE_DESCRIPTION := "..."      # one-line description
##   - When absent, the display name is derived from the id.
##
## Wiring (menu_v2.gd, agent 1):
##   var poses: Array = PoseRegistry.get_poses()
##   for pose in poses: build one selection button per pose using
##   pose["id"], pose["name"], pose["description"], pose["script_path"].
##
## V1 access (V2 settings, "Menu V1" item):
##   PoseRegistry.open_menu_v1()
## V1 is not deleted; it is only reachable from V2 settings.

const POSES_DIR := "res://poses"
const POSE_PREFIX := "hibana_"
const POSE_SUFFIX := ".gd"
const V1_SCENE := "res://gameplay/main.tscn"


## All Hibana poses found in res://poses/, sorted by id for stable order.
## Each entry: {"id": String, "name": String, "description": String,
## "script_path": String}. Returns an empty array when no pose file exists.
static func get_poses() -> Array:
	var poses: Array = []
	var dir := DirAccess.open(POSES_DIR)
	if dir == null:
		return poses
	dir.list_dir_begin()
	var file_name := dir.get_next()
	while file_name != "":
		if _is_pose_file(file_name):
			var pose := _read_pose(POSES_DIR + "/" + file_name)
			if not pose.is_empty():
				poses.append(pose)
		file_name = dir.get_next()
	dir.list_dir_end()
	poses.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["id"] < b["id"])
	return poses


## Pose ids only, sorted. Empty when no pose file exists.
static func get_pose_ids() -> PackedStringArray:
	var ids := PackedStringArray()
	for pose in get_poses():
		ids.append(pose["id"])
	return ids


## True when at least one Hibana pose file exists.
static func has_poses() -> bool:
	return not get_poses().is_empty()


## Opens the legacy Menu V1 (res://gameplay/main.tscn).
## Called by the "Menu V1" item in the V2 settings.
static func open_menu_v1() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		push_warning("PoseRegistry: no SceneTree, cannot open Menu V1.")
		return
	tree.change_scene_to_file(V1_SCENE)


static func _is_pose_file(file_name: String) -> bool:
	return (
		file_name.begins_with(POSE_PREFIX)
		and file_name.ends_with(POSE_SUFFIX)
		and not dir_is_directory(file_name)
	)


static func dir_is_directory(file_name: String) -> bool:
	return DirAccess.dir_exists_absolute(POSES_DIR + "/" + file_name)


static func _read_pose(script_path: String) -> Dictionary:
	var pose_id := script_path.get_file().trim_prefix(POSE_PREFIX).trim_suffix(POSE_SUFFIX)
	var display_name := _humanize_id(pose_id)
	var description := ""
	var script := load(script_path) as GDScript
	if script == null:
		push_warning("PoseRegistry: could not load pose script: %s" % script_path)
		return {}
	if script.has_method("get_script_constant_map"):
		var constants: Dictionary = script.get_script_constant_map()
		if constants.has("POSE_NAME"):
			display_name = str(constants["POSE_NAME"])
		if constants.has("POSE_DESCRIPTION"):
			description = str(constants["POSE_DESCRIPTION"])
	return {
		"id": pose_id,
		"name": display_name,
		"description": description,
		"script_path": script_path,
	}


static func _humanize_id(pose_id: String) -> String:
	var parts := pose_id.split("_")
	for i in parts.size():
		var part: String = parts[i]
		if not part.is_empty():
			parts[i] = part.substr(0, 1).to_upper() + part.substr(1)
	return " ".join(parts)
