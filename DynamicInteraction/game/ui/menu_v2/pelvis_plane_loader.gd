class_name PelvisPlaneLoader
extends RefCounted
## Menu V2 — loads the Hibana pelvis patch alongside the character.
##
## The pelvis drawing (anus/vagina) is NOT a texture on the skin: in the
## Hibana pose .blend files it is a separate mesh object in the chars
## collection — a small curved patch with flat colors (skin tone + pinkish
## openings + tan glare), bone-parented to the hips bone of rig.002.
##
## One patch per pose file, each with its OWN mesh and its OWN transform:
## - ride:   Plane.001 (82 verts, 48 faces) — hibana_pelvis_plane.glb
## - amazon: pussy    (63 verts, 30 faces) — hibana_pelvis_amazon.glb
## - cum:    pussy    (36 verts, 26 faces) — hibana_pelvis_cum.glb
## base/ass/blow/boner have NO such object in their .blend files, so the
## patch is hidden there (showing the ride patch there put it ~10 cm off
## the cleft, on the lower back — the pelvis sits differently relative to
## DEF-spine in each pose, so a transform measured for one pose does not
## transfer to another).
##
## The patches are exported with materials converted to Principled BSDF
## flat colors (measured output-linked RGB per file), Subdivision applied,
## parent cleared, identity node transform.
##
## Trim 2026-12-23 (nadegas perfil rodada 3): the ride/amazon patch GLBs
## are clipped to the core around the vaginal anchor in DEF-spine space
## (ride r=20 mm about (-0.02,-0.165,0), 268/1432 tris kept; amazon
## r=22 mm about (0.007,-0.034,0.046), 400/944 kept; materials, node
## names and transforms untouched). Island-coloring probe proved the
## full patches were invisible in front/back/low views (diff 0 vs
## patch-off) and only leaked below the buttock in profile (ride: tab
## of islands 0/1/2 + detached island 3; amazon: island 3 teardrop +
## island 0 sliver). The visible central drawing is the canal's, not
## the patch's. Cum patch untrimmed (not probed this round).
##
## In the game the hips bone is a dead leaf (never posed by the stage;
## DEF-spine carries the pelvis), so each patch is attached to DEF-spine
## instead, with the transform measured in Blender at the pose's base
## frame: T = DEF-spine_world^-1 x patch_world, converted to Godot space
## (same C matrix + 1.0205 scale as the delta method). T is constant over
## the cycle within ~4 mm / 0.2 deg (ride, frames 231/238/251) and ~12 mm
## (amazon, frames 686/690/696); the cum body is frozen, T constant
## within 0.1 mm (frames 760/770). The rigid attachment to DEF-spine is
## exact for practical purposes.
##
## The pose is read from the stage (ancestor with meta "pose_id"), or
## passed explicitly. Poses without a patch entry get no patch at all.

const ATTACH_BONE := "DEF-spine"

## Per-pose patch: GLB path + transform relative to DEF-spine, Godot
## space, at the pose base frame (ride 231, amazon 686, cum 760).
## Basis ROWS + origin (in Godot's multiplication the Basis vectors
## are the matrix rows — verified 0.1 mm in-game; reading them as
## columns, as M9 did, puts the pink on the anchor on paper while
## the game puts it 100-250 mm away). Origin re-solved 2026-12-10
## (Fidelidade V30, V-VAL-16): the Blender-measured origin put the
## pink on the lower back, not on the cleft — the new origin moves
## the pink's vaginal blob onto the vaginal anchor (0.00 mm by
## construction, clip5_solve_patch.py); rotation/scale untouched.
const PATCHES := {
	"ride": {
		"glb": "res://assets/hibana_pelvis_plane.glb",
		"transform": Transform3D(
			Basis(
				Vector3(-0.13024623278175998, 0.22207077159203423, 0.7213961696126717),
				Vector3(-0.361696497792388, -0.5390375437102116, 0.005840591719843552),
				Vector3(0.31870336306265923, -0.5209989380529454, 0.30144560387082736)
			),
			Vector3(0.079303, -0.102106, 0.032051)
		),
	},
	"amazon": {
		"glb": "res://assets/hibana_pelvis_amazon.glb",
		"transform": Transform3D(
			Basis(
				Vector3(0.04220980503299482, -0.1300406249740636, 0.7908947579857433),
				Vector3(0.038608155329955665, -0.7904050411416819, -0.13527813692935337),
				Vector3(0.4987570931905405, 0.0721895498910136, -0.05646164812657597)
			),
			Vector3(-0.003217, -0.057616, 0.051589)
		),
	},
	"cum": {
		"glb": "res://assets/hibana_pelvis_cum.glb",
		"transform": Transform3D(
			Basis(
				Vector3(0.11185281461949667, -0.15736188831789344, 0.7808482372384311),
				Vector3(0.02542397249994815, -0.7995628450677678, -0.1693411502637224),
				Vector3(0.5014902946375489, 0.07563343917651336, -0.16557595914029954)
			),
			Vector3(0.019261, -0.120374, 0.141871)
		),
	},
}


## True when this pose has a pelvis patch in its source .blend file.
static func has_pelvis_patch(pose_id: String) -> bool:
	return PATCHES.has(pose_id)


## Loads the pelvis patch for this pose and attaches it to the character
## skeleton via a BoneAttachment3D on DEF-spine.
## - character_skeleton: the character's Skeleton3D (ArmatureHibana/Skeleton3D).
## - pose_id: the pose id; when empty, it is read from the stage (the
##   ancestor node carrying meta "pose_id").
## Returns the patch MeshInstance3D, or null when the pose has no patch,
## the GLB is missing, or no mesh was found inside it. The caller owns
## the returned node (it is already parented under the BoneAttachment3D).
static func attach_pelvis_plane(character_skeleton: Skeleton3D, pose_id: String = "") -> MeshInstance3D:
	if character_skeleton == null:
		push_warning("PelvisPlaneLoader: no character skeleton, cannot attach pelvis patch.")
		return null
	if pose_id.is_empty():
		pose_id = _pose_id_from_skeleton(character_skeleton)
	if not PATCHES.has(pose_id):
		print("[PelvisPlaneLoader] pose %s has no pelvis patch in its source file, skipping." % pose_id)
		return null
	var entry: Dictionary = PATCHES[pose_id]
	var glb_path: String = entry["glb"]
	var packed := load(glb_path) as PackedScene
	if packed == null:
		push_warning("PelvisPlaneLoader: could not load %s" % glb_path)
		return null
	var instance := packed.instantiate()
	if instance == null:
		push_warning("PelvisPlaneLoader: could not instantiate %s" % glb_path)
		return null
	var mesh_instance := _find_mesh(instance)
	if mesh_instance == null:
		push_warning("PelvisPlaneLoader: no mesh found in %s" % glb_path)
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
	mesh_instance.transform = entry["transform"]
	# The patch is a thin decal: render both sides so it never vanishes
	# at grazing angles.
	_make_double_sided(mesh_instance)
	# The instantiated GLB root is no longer needed.
	instance.queue_free()
	print("[PelvisPlaneLoader] pelvis patch attached for pose %s to %s" % [pose_id, ATTACH_BONE])
	return mesh_instance


## Walks up from the skeleton to the stage root and reads its pose_id
## metadata (set by the menu when the stage is instantiated).
static func _pose_id_from_skeleton(character_skeleton: Skeleton3D) -> String:
	var node: Node = character_skeleton
	while node != null:
		if node.has_meta("pose_id"):
			return str(node.get_meta("pose_id", ""))
		node = node.get_parent()
	return ""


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
