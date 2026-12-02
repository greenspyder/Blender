extends RefCounted
## Aproxima no raio da órbita. A lateral anda no chão. A altura fica.
var position:=Vector3.ZERO
var velocity:=Vector3.ZERO
var distance:=4.6
var slide:=0.
var approach:=0.
var max_speed:=1.7
var acceleration:=7.
var deceleration:=9.
var min_distance:=1.35
var max_distance:=9.
var radius:=0.28
var body_height:=0.85

func right_axis(yaw_degrees:float)->Vector3:
	var yaw:=deg_to_rad(yaw_degrees)
	return Vector3(cos(yaw),0.,-sin(yaw))

func step(space,mask:int,wish:Vector2,yaw_degrees:float,dt:float)->bool:
	var lateral:=clampf(wish.x,-1.,1.)*max_speed
	var closing:=clampf(wish.y,-1.,1.)*max_speed
	var rate:=acceleration if wish.length_squared()>0.0001 else deceleration
	slide=move_toward(slide,lateral,rate*dt)
	approach=move_toward(approach,closing,rate*dt)
	var moved:=false
	var height:=position.y
	var motion:=clip(space,mask,right_axis(yaw_degrees)*slide*dt)
	if motion.length_squared()>0.0000001:
		position+=motion
		position.y=height
		moved=true
	elif absf(slide)<0.0001:
		slide=0.
	var next:=clampf(distance-approach*dt,min_distance,max_distance)
	if absf(next-distance)>0.000001:
		distance=next
		moved=true
	elif absf(approach)<0.0001:
		approach=0.
	else:
		approach=0.
	velocity=right_axis(yaw_degrees)*slide
	return moved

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
	if safe<=0.02:slide=0.
	return motion*maxf(safe,0.)
