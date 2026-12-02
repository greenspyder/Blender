extends RefCounted
## Anda no chão, relativo à guinada. A altura não entra no deslocamento.
var position:=Vector3.ZERO
var velocity:=Vector3.ZERO
var max_speed:=1.7
var acceleration:=7.
var deceleration:=9.
var radius:=0.28
var body_height:=0.85

func planar(yaw_degrees:float,wish:Vector2)->Vector3:
	var yaw:=deg_to_rad(yaw_degrees)
	var look:=Vector3(-sin(yaw),0.,-cos(yaw))
	var right:=Vector3(cos(yaw),0.,-sin(yaw))
	var command:=Vector3(right.x*wish.x+look.x*wish.y,0.,right.z*wish.x+look.z*wish.y)
	if command.length()>1.:command=command.normalized()
	return command

func step(space,mask:int,wish:Vector2,yaw_degrees:float,dt:float)->bool:
	var desired:=planar(yaw_degrees,wish)*max_speed
	var rate:=acceleration if wish.length_squared()>0.0001 else deceleration
	velocity=velocity.move_toward(Vector3(desired.x,0.,desired.z),rate*dt)
	velocity.y=0.
	if velocity.length_squared()<0.000001:
		velocity=Vector3.ZERO
		return false
	var height:=position.y
	var motion:=clip(space,mask,Vector3(velocity.x,0.,velocity.z)*dt)
	if motion.length_squared()<0.0000001:
		velocity=Vector3.ZERO
		return false
	position+=motion
	position.y=height
	return true

func from_screen(offset:Vector2,radius_px:float)->Vector2:
	if radius_px<=0.001:return Vector2.ZERO
	var clamped:=offset.limit_length(radius_px)
	return Vector2(clamped.x/radius_px,-clamped.y/radius_px)

func clip(space,mask:int,motion:Vector3)->Vector3:
	if space==null or motion.length_squared()<0.0000001:return motion
	var shape:=SphereShape3D.new()
	shape.radius=radius
	var params:=PhysicsShapeQueryParameters3D.new()
	params.shape=shape
	params.transform=Transform3D(Basis.IDENTITY,position+Vector3.UP*body_height)
	params.motion=motion
	params.collision_mask=mask
	params.collide_with_areas=false
	var hit:Array=space.cast_motion(params)
	if hit.is_empty():return motion
	var safe:float=hit[0]
	if safe>=1.:return motion
	if safe<=0.02:velocity=Vector3.ZERO
	return motion*maxf(safe,0.)
