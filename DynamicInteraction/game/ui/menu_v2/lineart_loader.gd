class_name LineartLoader
extends RefCounted
## Menu V2 — loads the baked Hibana lineart mesh alongside the character.
##
## The lineart is baked in Blender from the GPencil Line Art modifiers
## (front view, reference frame) into a thin-tube mesh, skinned to the
## Hibana rig (rig.002) with the skin weights transferred from body.011.
## It is exported as res://assets/hibana_lineart.glb (agent 3).
##
## The GLB carries its own skeleton (the exported rig.002). This loader
## reparents the lineart mesh under the character's Skeleton3D
## (ArmatureHibana/Skeleton3D) and remaps its Skin by bone NAME, so the
## lineart deforms with the character's pose even though the two skeletons
## have different bone orders (rig.002 has 924 bones, the game GLB 927).
## The mesh is rendered with an unshaded black material so the lines read
## as pure black regardless of scene lighting.

const LINEART_GLB := "res://assets/hibana_lineart.glb"


## True when the baked lineart GLB exists in the project.
static func has_lineart() -> bool:
	return ResourceLoader.exists(LINEART_GLB)


## Loads the lineart mesh and attaches it to the character skeleton.
## - character_root: the instantiated Hibana character scene root.
## - character_skeleton: the character's Skeleton3D (ArmatureHibana/Skeleton3D).
## Returns the lineart MeshInstance3D, or null when the GLB is missing or
## no skinned mesh was found inside it. The caller owns the returned node
## (it is already parented under character_skeleton).
static func attach_lineart(character_root: Node, character_skeleton: Skeleton3D) -> MeshInstance3D:
	if character_skeleton == null:
		push_warning("LineartLoader: no character skeleton, cannot attach lineart.")
		return null
	var packed := load(LINEART_GLB) as PackedScene
	if packed == null:
		push_warning("LineartLoader: could not load %s" % LINEART_GLB)
		return null
	var instance := packed.instantiate()
	if instance == null:
		push_warning("LineartLoader: could not instantiate %s" % LINEART_GLB)
		return null
	var mesh_instance := _find_skinned_mesh(instance)
	if mesh_instance == null:
		push_warning("LineartLoader: no skinned mesh found in %s" % LINEART_GLB)
		instance.queue_free()
		return null
	_remap_skin_to_skeleton(mesh_instance, character_skeleton)
	# Reparent under the character skeleton so it deforms with the pose.
	var old_parent := mesh_instance.get_parent()
	if old_parent != null:
		old_parent.remove_child(mesh_instance)
	character_skeleton.add_child(mesh_instance)
	mesh_instance.skeleton = mesh_instance.get_path_to(character_skeleton)
	_apply_unshaded_black(mesh_instance)
	# The instantiated GLB root (its own skeleton) is no longer needed.
	instance.queue_free()
	# Keep the mesh transform neutral relative to the skeleton.
	mesh_instance.transform = Transform3D.IDENTITY
	if character_root != null:
		print("[LineartLoader] lineart attached to %s" % character_skeleton.name)
	return mesh_instance


## Finds the first MeshInstance3D with a Skin (the skinned lineart mesh).
static func _find_skinned_mesh(root: Node) -> MeshInstance3D:
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		if node is MeshInstance3D:
			var mi := node as MeshInstance3D
			if mi.skin != null and mi.mesh != null:
				return mi
		for child in node.get_children():
			stack.append(child)
	return null


## Remaps the mesh Skin so each bind points at the same-named bone in the
## character skeleton. The Skin is duplicated first so the imported
## resource is never modified in place.
static func _remap_skin_to_skeleton(mesh_instance: MeshInstance3D, character_skeleton: Skeleton3D) -> void:
	var skin := mesh_instance.skin
	if skin == null:
		return
	skin = skin.duplicate() as Skin
	mesh_instance.skin = skin
	var remapped := 0
	var missing := 0
	for bind_index in skin.get_bind_count():
		var bone_name := skin.get_bind_name(bind_index)
		var target_index := character_skeleton.find_bone(bone_name)
		if target_index < 0:
			missing += 1
			continue
		skin.set_bind_bone(bind_index, target_index)
		remapped += 1
	if missing > 0:
		push_warning("LineartLoader: %d lineart bones not found in character skeleton." % missing)
	print("[LineartLoader] skin remapped: %d binds -> character skeleton (%d missing)" % [remapped, missing])


## Renders the lineart as pure black lines regardless of lighting.
static func _apply_unshaded_black(mesh_instance: MeshInstance3D) -> void:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(0.0, 0.0, 0.0, 1.0)
	mesh_instance.material_override = mat
