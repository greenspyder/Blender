extends SceneTree
## Anda no mundo. A perspectiva aumenta a personagem sem mudar o campo de visão.
var failures:PackedStringArray=[]
var framing
var rig

func _initialize()->void:
	framing=load("res://gameplay/camera_overlay.gd").new()
	rig=load("res://gameplay/camera_rig.gd").new()
	var player=load("res://gameplay/player_controller.gd").new()
	player.position=Vector3(0,1.04,0)
	for yaw in [0.,26.,110.]:
		for pitch in [0.,12.,48.]:
			framing.yaw=float(yaw)
			framing.pitch=float(pitch)
			framing.target=Vector3(0,1.04,0)
			framing.distance=4.6
			var character:Vector3=framing.target
			var fov:float=framing.field_of_view()
			var before:float=framing.eye_position().distance_to(character)
			player.position=Vector3(character)
			player.velocity=Vector3.ZERO
			player.step(null,1,Vector2(0,1),float(yaw),0.7)
			expect(is_equal_approx(player.position.y,character.y),"altura estável em yaw %.0f pitch %.0f"%[yaw,pitch])
			var walk:Vector3=player.position-character
			var look:=Vector3(-sin(deg_to_rad(float(yaw))),0,-cos(deg_to_rad(float(yaw))))
			expect(walk.normalized().dot(look)>0.99,"avança com a guinada %.0f"%yaw)
			framing.target=player.position
			var after:float=framing.eye_position().distance_to(character)
			expect(after<before-0.4,"aproxima a personagem")
			expect(is_equal_approx(framing.field_of_view(),fov),"o campo de visão não fecha o zoom")
			expect(apparent(character)>apparent_at(fov,before),"a perspectiva aumenta a personagem")
	player.position=Vector3(0,1.04,0)
	player.velocity=Vector3.ZERO
	player.step(null,1,Vector2(0,-1),0.,0.7)
	expect(player.position.z>0.4,"recuar")
	var diagonal:Vector3=player.planar(0.,Vector2(0.6,0.6))
	expect(diagonal.length()<1.01 and diagonal.x>0.4 and diagonal.z<-0.4,"diagonal")
	call_deferred("_ray")

func _ray()->void:
	var viewport:=SubViewport.new()
	viewport.size=Vector2i(320,480)
	root.add_child(viewport)
	var camera:=Camera3D.new()
	viewport.add_child(camera)
	framing.yaw=26.
	framing.pitch=12.
	framing.target=Vector3(0,1.04,0)
	framing.distance=4.6
	rig.apply(camera,framing,framing.target)
	var center:=Vector2(viewport.size)*0.5
	var origin:Vector3=camera.project_ray_origin(center)
	var direction:Vector3=camera.project_ray_normal(center)
	var toward:Vector3=(framing.target-origin).normalized()
	expect(camera.projection==Camera3D.PROJECTION_PERSPECTIVE,"projeção perspectiva")
	expect(direction.dot(toward)>0.98,"o raio central aponta para o alvo")
	expect(framing.field_of_view()>24. and framing.field_of_view()<42.,"campo de visão natural")
	print("Navegação em perspectiva · ",failures.size())
	for item in failures:print(" - ",item)
	quit(0 if failures.is_empty() else 1)

func apparent(character:Vector3)->float:
	return apparent_at(framing.field_of_view(),framing.eye_position().distance_to(character))

func apparent_at(fov:float,depth:float)->float:
	return 1./tan(deg_to_rad(fov)*.5)/depth

func expect(ok:bool,label:String)->void:
	if not ok:failures.append(label)
