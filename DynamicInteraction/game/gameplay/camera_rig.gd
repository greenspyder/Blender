extends RefCounted
## Primeira pessoa em posição fixa, ou a câmera orbital já existente.
const ORBITAL:=0
const FIRST:=1
const MIN_CLEARANCE:=0.48
var mode:=ORBITAL
var eye_height:=1.15
var distance:=1.15
var captured_near:=0.05
var captured_far:=40.

func first()->bool:
	return mode==FIRST

func set_mode(next:int)->void:
	mode=FIRST if next==FIRST else ORBITAL

func toggle()->void:
	set_mode(ORBITAL if first() else FIRST)

func reset_stand()->void:
	eye_height=1.15
	distance=1.15

func apply(camera:Camera3D,framing,look_at_point:Vector3)->void:
	if camera==null:return
	if not first():
		camera.projection=Camera3D.PROJECTION_ORTHOGONAL
		camera.near=captured_near
		camera.far=captured_far
		framing.apply(camera)
		return
	var yaw:=deg_to_rad(framing.yaw)
	var pitch:=deg_to_rad(clampf(framing.pitch,-35.,35.))
	var back:=Vector3(sin(yaw),0.,cos(yaw))
	var look:=look_at_point+Vector3(0.,sin(pitch)*0.12,0.)
	var eye:=Vector3(look.x,look_at_point.y+eye_height-look_at_point.y,look.z)+back*clampf(distance,0.55,2.2)
	eye=separate(eye,look_at_point,MIN_CLEARANCE)
	camera.projection=Camera3D.PROJECTION_PERSPECTIVE
	camera.fov=58.
	camera.near=0.08
	camera.far=maxf(captured_far,24.)
	camera.global_position=eye
	if eye.distance_squared_to(look)>0.0001:camera.look_at(look)

func separate(eye:Vector3,center:Vector3,clearance:float)->Vector3:
	var offset:=eye-center
	if offset.length()<clearance:
		if offset.length_squared()<0.000001:offset=Vector3(0.,0.,1.)
		return center+offset.normalized()*clearance
	return eye

func place_hand(camera:Camera3D,pixel:Vector2,surface:Vector3,use_surface:bool)->Vector3:
	if camera==null:return surface
	if first() or not use_surface:
		var origin:=camera.project_ray_origin(pixel)
		var direction:=camera.project_ray_normal(pixel)
		var depth:=0.38 if first() else 0.55
		var point:=origin+direction*depth
		return push_from_camera(camera,point,camera.near+0.14)
	var toward:=(camera.global_position-surface)
	if toward.length_squared()<0.0001:toward=-camera.global_basis.z
	return push_from_camera(camera,surface+toward.normalized()*0.07,camera.near+0.1)

func push_from_camera(camera:Camera3D,point:Vector3,minimum:float)->Vector3:
	var offset:=point-camera.global_position
	if offset.length()<minimum:
		if offset.length_squared()<0.000001:offset=-camera.global_basis.z
		return camera.global_position+offset.normalized()*minimum
	return point
