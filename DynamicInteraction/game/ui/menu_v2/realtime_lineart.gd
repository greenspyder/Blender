class_name RealtimeLineart
extends RefCounted
## Menu V2 — real-time, view-dependent lineart for the pose stage.
##
## Builds a fullscreen quad (child of the stage camera) running the
## screen-space depth-outline shader (realtime_lineart.gdshader).
## The outline is computed every frame from the current view (pose +
## camera), so it draws exactly what the user sees — any pose, any
## angle. It replaces the baked GPencil lineart (hibana_lineart.glb),
## which was correct only for the frontal frame-2 pose and floated off
## the surface in other poses (Lucas's print, 2026-12-09).
##
## The quad is view-independent: the shader overrides POSITION to
## clip space, so the quad covers the screen whatever the camera does.
## extra_cull_margin is huge so the quad is never frustum-culled.
## The material reads SCREEN_TEXTURE + DEPTH_TEXTURE, which moves it
## to the transparent pass (after the opaque character), and it draws
## over the 3D viewport only — the CanvasLayer UI renders on top.
## The outline covers everything in the viewport (Hibana, masculino,
## peça, patch da pelve), not just one character.

const SHADER_PATH := "res://ui/menu_v2/realtime_lineart.gdshader"


## Attaches the fullscreen outline quad to the stage camera.
## Returns the quad MeshInstance3D, or null when the shader is missing.
static func attach(camera: Camera3D) -> MeshInstance3D:
	if camera == null:
		push_warning("RealtimeLineart: no camera, cannot attach outline.")
		return null
	var shader := load(SHADER_PATH) as Shader
	if shader == null:
		push_warning("RealtimeLineart: could not load %s" % SHADER_PATH)
		return null
	var mat := ShaderMaterial.new()
	mat.shader = shader
	mat.set_shader_parameter("camera_near", camera.near)
	mat.set_shader_parameter("camera_far", camera.far)
	# Prioridade baixa: o quad le SCREEN_TEXTURE (copia do passe opaco) e
	# desenhava por ultimo no passe transparente, apagando blush/saliva/fluido.
	mat.render_priority = -10
	var quad := QuadMesh.new()
	quad.size = Vector2(2.0, 2.0)
	var mi := MeshInstance3D.new()
	mi.name = "RealtimeLineart"
	mi.mesh = quad
	mi.material_override = mat
	# The shader places the quad in clip space; without a huge margin
	# the renderer would cull it (its vertices sit at the camera).
	mi.extra_cull_margin = 16384.0
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	camera.add_child(mi)
	print("[RealtimeLineart] screen-space depth outline attached to %s" % camera.name)
	return mi
