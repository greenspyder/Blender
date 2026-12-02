extends SceneTree
## Sonda do enquadramento oral: projeta boca, queixo, tip e base, mede a
## distância do tip aos lábios, a abertura da boca e o pulo do detach.
## Não faz parte da bateria de regressão; salva um quadro em `user://`.

const Game=preload("res://gameplay/main.tscn")
func _initialize()->void:call_deferred("run")
func occupy(ticks:int)->void:
	for i in ticks:await physics_frame
func frac(g,point:Vector3)->float:
	var view:Vector2=g.get_viewport().get_visible_rect().size
	return g.camera.unproject_position(point).y/view.y
func face_up(g)->float:
	return rad_to_deg(asin(clampf(g.adult._bone_frame("head").basis.z.normalized().y,-1.,1.)))
func mouth_value(g)->float:
	var value:=0.
	for mesh in g.get_node("Model").find_children("*","MeshInstance3D",true,false):
		if mesh.mesh==null:continue
		for channel in ["mouth_open","Mouth_Open01"]:
			var index:int=mesh.find_blend_shape_by_name(channel)
			if index>=0:value=maxf(value,mesh.get_blend_shape_value(index))
	return value
func run()->void:
	var g=Game.instantiate()
	var test_path:="user://oral-frame-%d"%OS.get_process_id()
	g.pose_library=preload("res://rig/active/pose_library.gd").new(test_path+"-poses.cfg")
	g.customizations.path=test_path+"-muscles.cfg"
	root.add_child(g)
	await occupy(200)
	g.select_position("free")
	await occupy(10)
	g.select_position("oral")
	await occupy(200)
	var adult:Node=g.adult
	var mouth:Vector3=adult.anchor("oral")
	var tip:Vector3=adult.tip.global_position
	var eye:Vector3=g.camera.global_position
	var head:Vector3=adult._bone_point("head",Vector3.ZERO)
	var crown:Vector3=adult._bone_point("head",Vector3(0.,.25,0.)*g.core.leg)
	var base:Vector3=adult.pivot.global_position
	var zone:Dictionary=adult._zone("oral")
	print("tela ",g.get_viewport().get_visible_rect().size)
	print("câmera→boca ",eye.distance_to(mouth)," · câmera→tip ",eye.distance_to(tip)," · fov ",g.camera.fov)
	print("pitch ",g.framing.station_pitch," · shift ",g.framing.station_shift," · push ",g.framing.station_push)
	print("tip→lábios mm ",tip.distance_to(mouth)*1000.," · lateral mm ",zone.lateral*1000.," · prof mm ",zone.depth*1000.)
	print("quadro · crânio ",frac(g,crown)," · boca ",frac(g,mouth)," · queixo ósseo ",frac(g,head)," · tip ",frac(g,tip)," · base ",frac(g,base))
	print("horiz olho→boca ",Vector2(eye.x,eye.z).distance_to(Vector2(mouth.x,mouth.z))," · rosto para cima ",face_up(g),"°")
	print("mira · look→boca mm ",mouth.distance_to(g.framing.station_look)*1000.," · look→tip mm ",tip.distance_to(g.framing.station_look)*1000.," · olho→boca ",eye.distance_to(mouth)," · olho→tip ",eye.distance_to(tip))
	var head_fwd:Vector3=adult._bone_frame("head").basis.z.normalized()
	var cam_fwd:Vector3=(mouth-eye).normalized()
	print("yaw cabeça→lente ° ",rad_to_deg(Vector2(head_fwd.x,head_fwd.z).angle_to(Vector2(cam_fwd.x,cam_fwd.z))))
	print("ereção ",adult.erection," · escala z ",adult.form.scale.z," · contato ",adult.contact)
	print("avanço mm ",adult.oral_advance()*1000.," · feed mm ",adult.oral_feed*1000.," · vaivém mm ",adult.oral_stroke*1000.," · dentro ",adult.oral_inside*1000.," · boca alvo ",adult.oral_gape)
	var lo:=1.
	var hi:=0.
	for i in 150:
		await physics_frame
		var now:=mouth_value(g)
		lo=minf(lo,now)
		hi=maxf(hi,now)
	print("boca ",lo," .. ",hi)
	var parked:Vector3=adult.pivot.global_position
	var eye_before:Vector3=g.camera.global_position
	adult.toggle_attach()
	await occupy(6)
	print("detach · pulo da câmera mm ",g.camera.global_position.distance_to(eye_before)*1000.," · peça deslocada mm ",adult.pivot.global_position.distance_to(parked)*1000.)
	adult.toggle_attach()
	await occupy(10)
	print("reatach · estado ",adult.state," · contato ",adult.contact)
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		var img:=g.get_viewport().get_texture().get_image()
		var path:=ProjectSettings.globalize_path("user://oral_frame.png")
		img.save_png(path)
		print("quadro salvo em ",path)
	for suffix in ["-poses.cfg","-muscles.cfg"]:DirAccess.remove_absolute(test_path+suffix)
	quit(0)
