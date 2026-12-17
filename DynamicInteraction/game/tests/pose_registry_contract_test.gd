extends SceneTree
## Contrato do registro de poses do Menu V2.
## Nao instancia o palco. Lista no disco == PoseRegistry.get_poses(),
## e cada id do menu estatico resolve para um script hibana_*.gd.
const Registry = preload("res://ui/menu_v2/pose_registry.gd")


func _initialize() -> void:
	_run()


func _run() -> void:
	var failures: PackedStringArray = PackedStringArray()
	var poses: Array = Registry.get_poses()
	var registered := {}
	for pose in poses:
		var id := str(pose["id"])
		var path := str(pose["script_path"])
		var expect := "res://poses/hibana_%s.gd" % id
		if path != expect:
			failures.append("caminho %s != %s" % [path, expect])
		if not FileAccess.file_exists(path):
			failures.append("script ausente %s" % path)
		if registered.has(id):
			failures.append("id duplicado %s" % id)
		if id == "male" or path.ends_with("/male_base.gd"):
			failures.append("male_base entrou no registro")
		registered[id] = true
	var dir := DirAccess.open("res://poses")
	if dir == null:
		failures.append("res://poses nao abre")
	else:
		dir.list_dir_begin()
		var file_name := dir.get_next()
		var disk := {}
		while file_name != "":
			if file_name.begins_with("hibana_") and file_name.ends_with(".gd"):
				var disk_id := file_name.trim_prefix("hibana_").trim_suffix(".gd")
				disk[disk_id] = true
				if not registered.has(disk_id):
					failures.append("arquivo fora do registro %s" % file_name)
			file_name = dir.get_next()
		dir.list_dir_end()
		for extra in registered.keys():
			if not disk.has(str(extra)):
				failures.append("registro inventou %s" % str(extra))
	var menu_script := load("res://ui/menu_v2/menu_v2.gd") as GDScript
	if menu_script == null:
		failures.append("menu_v2.gd nao carrega")
		_finish(failures, 0)
		return
	var constants: Dictionary = menu_script.get_script_constant_map()
	var listed: Array = constants["POSES"]
	if listed.is_empty():
		failures.append("menu sem POSES")
	for item in listed:
		var menu_id := str(item)
		if not registered.has(menu_id):
			failures.append("botao sem registro %s" % menu_id)
	_finish(failures, listed.size())


func _finish(failures: PackedStringArray, menu_n: int) -> void:
	print("REGISTRY_CONTRACT menu_ids ", menu_n)
	if failures.is_empty():
		print("PASS pose_registry_contract")
		quit(0)
		return
	for item in failures:
		print("FAIL ", item)
	quit(1)
