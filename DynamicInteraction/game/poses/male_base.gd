extends RefCounted
## Menu V2 — male partner reference pose (`male` / Sam).
##
## The visible male partner from `hibana_base.blend` (collection `male`,
## armature `rig.006`, action `sam`): standing, facing front, in the state
## the rig was authored. This is the viewer pose — the rest pose IS the
## reference pose (the GLB carries the frame-2 pose frozen as rest, root
## scale 1.0, like the Hibana bake `e800a7d`), so there are no keyframes
## to apply here and no motion.
##
## Measured data (do not copy from another character):
## - Height 1.80 m (mesh, root scale 1.0); leg length 0.865 m (pelvis to
##   foot); 924 bones; 171 DEF.
## - The mesh faces +Z (`front_sign = 1` explicit in the profile: the
##   pelvis-bone derivation would give -1, but the face is at +Z).
## - Clothes: upper `body_005` (shirt), lower `body_007` (pants); no shoes.
## - Hair: `hair_001` + `hair`, bone-parented to the head.
## - No piece of his own: `penis.001` is the global piece
##   (`penis_hibana.glb`), not part of this model.

const ID := "male"
const DISPLAY_NAME := "Male (Sam)"
const SOURCE_BLEND := "blender-models/hibana_base.blend"

## Profile and model of the character.
const PROFILE_PATH := "res://rig/male.tres"
const MODEL_PATH := "res://assets/male.glb"
const SKELETON_PATH := "rig_006/Skeleton3D"

## Measured character data (meters, post-bake GLB).
const HEIGHT_M := 1.80
const LEG_LENGTH_M := 0.865
const BONE_COUNT := 924
const DEF_BONE_COUNT := 171

## Reference framing: camera straight in front (+Z), at mid-body height,
## far enough for the whole body (1.80 m) to fit the frame.
const CAMERA_EYE := Vector3(0., 1.1, 2.7)
const CAMERA_LOOK := Vector3(0., 1.0, 0.)


func id() -> String:
	return ID


func display_name() -> String:
	return DISPLAY_NAME


func source_blend() -> String:
	return SOURCE_BLEND


func profile_path() -> String:
	return PROFILE_PATH


func model_path() -> String:
	return MODEL_PATH


func skeleton_path() -> String:
	return SKELETON_PATH


func piece_available() -> bool:
	return false


func lineart_available() -> bool:
	return false


## The reference pose has no motion: the GLB rest already is the pose.
func has_motion() -> bool:
	return false


func camera_eye() -> Vector3:
	return CAMERA_EYE


func camera_look() -> Vector3:
	return CAMERA_LOOK


## Places the character in the reference pose: at the origin, facing +Z
## (the mesh front), no rotation. The imported rest of the GLB already is
## the `hibana_base.blend` frame-2 pose, so no bones need repositioning.
func apply_to_character(model: Node3D) -> void:
	if model == null:
		return
	model.position = Vector3.ZERO
	model.rotation = Vector3.ZERO
	model.scale = Vector3.ONE
