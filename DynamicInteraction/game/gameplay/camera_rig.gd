extends RefCounted
## A perspectiva do jogador é a orbital. O afastamento mínimo continua disponível.
const ORBITAL:=0
const FIRST:=1
const MIN_CLEARANCE:=0.48
var mode:=ORBITAL
var captured_near:=0.05
var captured_far:=40.

func first()->bool:
	return false

func set_mode(_next:int)->void:
	mode=ORBITAL

func toggle()->void:
	mode=ORBITAL

func apply(camera:Camera3D,framing,_look_at_point:Vector3)->void:
	if camera==null:return
	camera.projection=Camera3D.PROJECTION_PERSPECTIVE
	camera.keep_aspect=Camera3D.KEEP_HEIGHT
	camera.near=captured_near
	camera.far=captured_far
	framing.apply(camera)

func separate(eye:Vector3,center:Vector3,clearance:float)->Vector3:
	var offset:=eye-center
	if offset.length()<clearance:
		if offset.length_squared()<0.000001:offset=Vector3(0.,0.,1.)
		return center+offset.normalized()*clearance
	return eye

func push_from_camera(camera:Camera3D,point:Vector3,minimum:float)->Vector3:
	var offset:=point-camera.global_position
	if offset.length()<minimum:
		if offset.length_squared()<0.000001:offset=-camera.global_basis.z
		return camera.global_position+offset.normalized()*minimum
	return point
