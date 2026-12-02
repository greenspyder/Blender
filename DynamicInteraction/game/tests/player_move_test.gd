extends SceneTree
## A visão gira no lugar. O stick anda no chão e a perspectiva aumenta a personagem.
var failures:PackedStringArray=[]
var framing
var rig

func _initialize()->void:
	framing=load("res://gameplay/camera_overlay.gd").new()
	rig=load("res://gameplay/camera_rig.gd").new()
	var player=load("res://gameplay/player_controller.gd").new()
	for yaw in [0.,26.,110.]:
		for pitch in [0.,12.,48.]:
			framing.yaw=float(yaw)
			framing.pitch=float(pitch)
			framing.target=Vector3(0,1.04,0)
			framing.distance=4.6
			framing.eye=framing.home_eye()
			var character:Vector3=framing.target
			var fov:float=framing.field_of_view()
			var before:float=framing.eye.distance_to(character)
			var parked:Vector3=framing.eye
			player.position=framing.eye
			player.velocity=Vector3.ZERO
			player.step(null,1,Vector2(0,1),float(yaw),0.7)
			expect(is_equal_approx(player.position.y,parked.y),"altura estável em yaw %.0f pitch %.0f"%[yaw,pitch])
			var walk:Vector3=Vector3(player.position.x-parked.x,0,player.position.z-parked.z)
			var look:=Vector3(-sin(deg_to_rad(float(yaw))),0,-cos(deg_to_rad(float(yaw))))
			expect(walk.normalized().dot(look)>0.99,"avança com a guinada %.0f"%yaw)
			framing.eye.x=player.position.x
			framing.eye.z=player.position.z
			expect(framing.eye.distance_to(character)<before-0.4,"aproxima a personagem")
			expect(is_equal_approx(framing.field_of_view(),fov),"o campo de visão não muda ao andar")
			expect(apparent(character)>apparent_at(fov,before),"a perspectiva aumenta a personagem")
	var stayed:Vector3=framing.eye
	var previous:Vector3=framing.look_direction()
	framing.orbit(Vector2(180,0))
	expect(framing.eye.is_equal_approx(stayed),"girar não desloca a câmera")
	expect(framing.look_direction().dot(previous)<0.95,"girar muda a própria visão")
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
	framing.reset()
	rig.apply(camera,framing,framing.target)
	var center:=Vector2(viewport.size)*0.5
	var direction:Vector3=camera.project_ray_normal(center)
	expect(camera.projection==Camera3D.PROJECTION_PERSPECTIVE,"projeção perspectiva")
	expect(direction.dot(framing.look_direction().normalized())>0.98,"o raio segue a visão, não um pivô")
	expect(framing.field_of_view()>24. and framing.field_of_view()<42.,"campo de visão natural")
	var buttons:Array[int]=[]
	add_fake_button(buttons,0)
	add_fake_button(buttons,1)
	expect(buttons.size()==2 and buttons[0]==0 and buttons[1]==1,"D não aciona E")
	print("Visão livre · ",failures.size())
	for item in failures:print(" - ",item)
	quit(0 if failures.is_empty() else 1)

func add_fake_button(found:Array[int],index:int)->void:
	var call:=Callable(self,"_record").bind(found,index)
	call.call()

func _record(found:Array[int],index:int)->void:
	found.append(index)

func apparent(character:Vector3)->float:
	return apparent_at(framing.field_of_view(),framing.eye.distance_to(character))

func apparent_at(fov:float,depth:float)->float:
	return 1./tan(deg_to_rad(fov)*.5)/depth

func expect(ok:bool,label:String)->void:
	if not ok:failures.append(label)
