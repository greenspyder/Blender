extends RefCounted
## Desloca o ponto de vista no plano, sem escrever no corpo.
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
	var intensity:=clampf(wish.length(),0.,1.)
	if intensity<0.001:return Vector3.ZERO
	return (right*wish.x+look*wish.y).normalized()*intensity

func from_screen(offset:Vector2,radius:float)->Vector2:
	if radius<=0.001:return Vector2.ZERO
	var clamped:=offset.limit_length(radius)
	# Y da tela cresce para baixo. Para cima avança, no mesmo sentido do W.
	return Vector2(clamped.x/radius,-clamped.y/radius)

func step(space,mask:int,wish:Vector2,yaw_degrees:float,dt:float)->bool:
	var desired:=planar(yaw_degrees,wish)*max_speed
	var rate:=acceleration if desired.length_squared()>0.0001 else deceleration
	velocity=velocity.move_toward(Vector3(desired.x,0.,desired.z),rate*dt)
	velocity.y=0.
	if velocity.length_squared()<0.000001:
		velocity=Vector3.ZERO
		return false
	var motion:=clip(space,mask,Vector3(velocity.x,0.,velocity.z)*dt)
	if motion.length_squared()<0.0000001:
		velocity=Vector3.ZERO
		return false
	position+=motion
	return true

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
