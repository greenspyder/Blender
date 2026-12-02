extends SceneTree
## Rostos de repouso da 1.4.9: material, sorriso, piscada e olhar. Sem ragdoll.
const Life=preload("res://gameplay/buburosto_vitality.gd")

func _initialize()->void:
	call_deferred("run")

func run()->void:
	var folder:String=OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(folder)
	root.size=Vector2i(640,760)
	var model:Node=load("res://assets/buburosto.glb").instantiate()
	root.add_child(model)
	for hidden in ["Blusa","Calca","Forro","Sutia"]:
		var piece:=model.find_child(hidden,true,false)
		if piece!=null:piece.visible=false
	var hair:=model.find_child("hair11_002",true,false)
	var face:MeshInstance3D=model.find_child("Rosto",true,false)
	var brows:MeshInstance3D=model.find_child("Sobrancelhas",true,false)
	var sk:Skeleton3D=model.find_child("Skeleton3D",true,false)
	var life=Life.new()
	_stage(face,brows,sk,life,1.6,0.)
	var camera:=Camera3D.new()
	camera.current=true
	camera.fov=28.
	root.add_child(camera)
	var sun:=DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-38,28,0)
	root.add_child(sun)
	var fill:=DirectionalLight3D.new()
	fill.rotation_degrees=Vector3(-20,-140,0)
	fill.light_energy=.45
	root.add_child(fill)
	var world:=WorldEnvironment.new()
	var env:=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color(.8,.8,.82)
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color(.75,.75,.77)
	env.ambient_light_energy=.9
	world.environment=env
	root.add_child(world)
	var focus:=Vector3(0,1.45,0.03)
	var views:Array=[
		["frente",Vector3(0,1.47,0.48)],
		["lado",Vector3(0.40,1.46,0.08)],
		["tres_quartos",Vector3(0.24,1.50,0.36)],
	]
	if hair!=null:hair.visible=false
	for view in views:
		camera.fov=28.
		camera.position=view[1]
		camera.look_at(focus,Vector3.UP)
		await _shot(folder+"/repouso_%s.png"%view[0])
	_blink(face,1.)
	camera.position=views[0][1]
	camera.look_at(focus,Vector3.UP)
	await _shot(folder+"/piscada_frente.png")
	_blink(face,0.)
	_stage(face,brows,sk,life,2.4,0.)
	var aim:Vector2=life.glance(2.4)
	aim.x=Life.YAW
	_aim(sk,life,aim)
	await _shot(folder+"/olhar_frente.png")
	if hair!=null:hair.visible=true
	for hidden in ["Blusa","Calca","Forro","Sutia"]:
		var piece:=model.find_child(hidden,true,false)
		if piece!=null:piece.visible=true
	camera.fov=34.
	camera.position=Vector3(0.55,1.15,1.35)
	camera.look_at(Vector3(0,0.95,0),Vector3.UP)
	await _shot(folder+"/corpo_tres_quartos.png")
	_sheet(folder)
	quit()

func _stage(face:MeshInstance3D,brows:MeshInstance3D,sk:Skeleton3D,life,time:float,blink:float)->void:
	var mood:Dictionary=life.expression(time)
	_put(face,"Mouth_Smile01",float(mood.smile))
	_put(face,"Eye_Tired",float(mood.tired))
	_put(face,"Mouth_Open01",0.)
	_put(brows,"Brow_Up_L",float(mood.brow_l))
	_put(brows,"Brow_Up_R",float(mood.brow_r))
	_blink(face,blink)
	_aim(sk,life,life.glance(time))

func _aim(sk:Skeleton3D,life,aim:Vector2)->void:
	var spin:=Basis.from_euler(Vector3(aim.x,0.,aim.y)).get_rotation_quaternion()
	for bone in ["EyeBone_L_A01","EyeBone_R_A01"]:
		var id:=sk.find_bone(bone)
		if id<0:continue
		if not life.eye_rest.has(bone):life.eye_rest[bone]=sk.get_bone_pose_rotation(id)
		sk.set_bone_pose_rotation(id,life.eye_rest[bone]*spin)

func _blink(face:MeshInstance3D,value:float)->void:
	_put(face,"Eye_WinkA_L",value)
	_put(face,"Eye_WinkA_R",value)

func _put(mesh:MeshInstance3D,shape:String,value:float)->void:
	var index:=mesh.find_blend_shape_by_name(shape)
	if index>=0:mesh.set_blend_shape_value(index,value)

func _shot(path:String)->void:
	await process_frame
	await RenderingServer.frame_post_draw
	var image:Image=root.get_texture().get_image()
	image.save_png(path)
	print(path.get_file()," ",image.get_width())

func _sheet(folder:String)->void:
	var names:PackedStringArray=["repouso_frente","repouso_lado","repouso_tres_quartos","piscada_frente","olhar_frente","corpo_tres_quartos"]
	var sheet:=Image.create(640*3,760*2,false,Image.FORMAT_RGB8)
	sheet.fill(Color(.15,.15,.16))
	for i in names.size():
		var image:=Image.load_from_file(folder+"/"+names[i]+".png")
		if image==null:continue
		image.convert(Image.FORMAT_RGB8)
		sheet.blit_rect(image,Rect2i(0,0,640,760),Vector2i((i%3)*640,int(i/3)*760))
	sheet.save_jpg(folder+"/sheet_presence.jpg",.82)
