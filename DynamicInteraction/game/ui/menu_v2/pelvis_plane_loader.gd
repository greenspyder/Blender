class_name PelvisPlaneLoader
extends RefCounted
## Menu V2 — loads the Hibana pelvis patch (Plane.001) alongside the character.
##
## The pelvis drawing (anus/vagina) is NOT a texture on the skin: in
## hibana_ride.blend it is a separate mesh object, Plane.001, in the
## chars collection — a small curved patch (82 verts, 48 faces, ~18 cm)
## with flat colors (skin tone + pinkish openings + tan glare), bone-
## parented to the hips bone of rig.002. It exists ONLY in the ride
## file (not in base/ass/blow/boner/cum/amazon); it is the drawing the
## renders show on the pelvis.
##
## The patch is exported as res://assets/hibana_pelvis_plane.glb
## (materials converted to Principled BSDF flat colors, Subdivision
## level 2 applied, parent cleared, identity node transform).
##
## In the game the hips bone is a dead leaf (never posed by the stage;
## DEF-spine carries the pelvis), so the patch is attached to DEF-spine
## instead, with the transform measured in Blender at the ride base
## frame (231): T = DEF-spine_world^-1 x plane_world, converted to
## Godot space (same C matrix + 1.0205 scale as the delta method).
## T is constant over the cycle within ~4 mm / 0.2 deg (measured at
## frames 231/238/251), so the rigid attachment to DEF-spine is exact
## for practical purposes.

const PELVIS_PLANE_GLB := "res://assets/hibana_pelvis_plane.glb"
const ATTACH_BONE := "DEF-spine"

## Plane.001 transform relative to DEF-spine, Godot space, ride frame 231.
## Basis columns + origin, full precision from measure_plane001.py.
const ATTACH_TRANSFORM := Transform3D(
	Basis(
		Vector3(-0.13024623278175998, 0.22207077159203423, 0.7213961696126717),
		Vector3(-0.361696497792388, -0.5390375437102116, 0.005840591719843552),
		Vector3(0.31870336306265923, -0.5209989380529454, 0.30144560387082736)
	),
	Vector3(0.03551045422211777, 0.058239603959791976, -0.07642914893346218)
)


## True when the pelvis plane GLB exists in the project.
static func has_pelvis_plane() -> bool:
	return ResourceLoader.exists(PELVIS_PLANE_GLB)


## Loads the pelvis plane mesh and attaches it to the character skeleton
## via a BoneAttachment3D on DEF-spine.
## - character_skeleton: the character's Skeleton3D (ArmatureHibana/Skeleton3D).
## Returns the plane MeshInstance3D, or null when the GLB is missing or
## no mesh was found inside it. The caller owns the returned node (it is
## already parented under the BoneAttachment3D).
static func attach_pelvis_plane(character_skeleton: Skeleton3D) -> MeshInstance3D:
	if character_skeleton == null:
		push_warning("PelvisPlaneLoader: no character skeleton, cannot attach pelvis plane.")
		return null
	var packed := load(PELVIS_PLANE_GLB) as PackedScene
	if packed == null:
		push_warning("PelvisPlaneLoader: could not load %s" % PELVIS_PLANE_GLB)
		return null
	var instance := packed.instantiate()
	if instance == null:
		push_warning("PelvisPlaneLoader: could not instantiate %s" % PELVIS_PLANE_GLB)
		return null
	var mesh_instance := _find_mesh(instance)
	if mesh_instance == null:
		push_warning("PelvisPlaneLoader: no mesh found in %s" % PELVIS_PLANE_GLB)
		instance.queue_free()
		return null
	var bone_index := character_skeleton.find_bone(ATTACH_BONE)
	if bone_index < 0:
		push_warning("PelvisPlaneLoader: bone %s not found in character skeleton." % ATTACH_BONE)
		instance.queue_free()
		return null
	# Reparent under a BoneAttachment3D on DEF-spine so the patch follows
	# the pelvis through the base pose and the motion.
	# NOTE: the skeleton OVERWRITES a BoneAttachment3D's own transform
	# with the bone's global pose every update (verified empirically in
	# Godot 4.7.2: setting bone_name snaps it to the bone, and any offset
	# set on the attachment is lost on the next skeleton update). The
	# offset from the bone therefore goes on the MESH (child of the
	# attachment), not on the attachment itself.
	var old_parent := mesh_instance.get_parent()
	if old_parent != null:
		old_parent.remove_child(mesh_instance)
	var attachment := BoneAttachment3D.new()
	attachment.name = "PelvisPlaneAttachment"
	character_skeleton.add_child(attachment)
	attachment.bone_name = ATTACH_BONE
	attachment.add_child(mesh_instance)
	mesh_instance.transform = ATTACH_TRANSFORM
	# The patch is a thin decal: render both sides so it never vanishes
	# at grazing angles.
	_make_double_sided(mesh_instance)
	# The instantiated GLB root is no longer needed.
	instance.queue_free()
	print("[PelvisPlaneLoader] pelvis plane attached to %s" % ATTACH_BONE)
	return mesh_instance


## Finds the first MeshInstance3D with a mesh inside the GLB instance.
static func _find_mesh(root: Node) -> MeshInstance3D:
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		if node is MeshInstance3D:
			var mi := node as MeshInstance3D
			if mi.mesh != null:
				return mi
		for child in node.get_children():
			stack.append(child)
	return null


## Duplicates each surface material and disables backface culling, so the
## thin patch is visible from both sides. Instance-local overrides only;
## the imported GLB resources are never modified in place.
static func _make_double_sided(mesh_instance: MeshInstance3D) -> void:
	var mesh := mesh_instance.mesh
	if mesh == null:
		return
	for surface in mesh.get_surface_count():
		var mat := mesh.surface_get_material(surface)
		if mat == null:
			continue
		mat = mat.duplicate() as Material
		if mat is BaseMaterial3D:
			(mat as BaseMaterial3D).cull_mode = BaseMaterial3D.CULL_DISABLED
		mesh_instance.set_surface_override_material(surface, mat)
