extends SceneTree
## Cinco aberturas, três ângulos. Sem ragdoll e sem cabelo cobrindo a boca.
func _initialize()->void:call_deferred("run")
func run()->void:
	var folder:String=OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(folder)
	root.size=Vector2i(640,760)
	var model:Node=load("res://assets/buburosto.glb").instantiate()
	root.add_child(model)
	for hidden in ["Blusa","Calca","Forro","Sutia","hair11_002"]:
		var piece:=model.find_child(hidden,true,false)
		if piece!=null:piece.visible=false
	var face:MeshInstance3D=model.find_child("Rosto",true,false)
	var open_i:int=face.find_blend_shape_by_name("Mouth_Open01")
	var ah_i:int=face.find_blend_shape_by_name("Mouth_A01")
	var camera:=Camera3D.new()
	camera.current=true
	camera.fov=30.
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
	var views:Array=[["frente",Vector3(0,1.47,0.42)],["lado",Vector3(0.36,1.46,0.03)],["tres_quartos",Vector3(0.22,1.50,0.32)]]
	for level in [0.,.25,.5,.75,1.]:
		face.set_blend_shape_value(open_i,level)
		face.set_blend_shape_value(ah_i,0.)
		for view in views:
			camera.position=view[1]
			camera.look_at(focus,Vector3.UP)
			await process_frame
			await RenderingServer.frame_post_draw
			var image:Image=root.get_texture().get_image()
			var name:String="open_%02d_%s.png"%[roundi(level*100.),view[0]]
			image.save_png(folder+"/"+name)
			print(name," ", image.get_width(), " brilho ", snapped(_brightness(image),.01))
	for level in [0.,.25,.5,.75,1.]:
		face.set_blend_shape_value(open_i,0.)
		face.set_blend_shape_value(ah_i,level)
		for view in views:
			camera.position=view[1]
			camera.look_at(focus,Vector3.UP)
			await process_frame
			await RenderingServer.frame_post_draw
			var image:Image=root.get_texture().get_image()
			var name:String="a01_%02d_%s.png"%[roundi(level*100.),view[0]]
			image.save_png(folder+"/"+name)
	_lips(face)
	quit()

func _brightness(image:Image)->float:
	var total:=0.
	var n:=0
	for y in range(0,image.get_height(),16):
		for x in range(0,image.get_width(),16):
			total+=image.get_pixel(x,y).get_luminance()
			n+=1
	return total/maxf(n,1)

func _lips(face:MeshInstance3D)->void:
	var mesh:ArrayMesh=face.mesh
	var base:PackedVector3Array=mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var arrays:Array=mesh.surface_get_blend_shape_arrays(0)
	for shape in ["Mouth_Open01","Mouth_A01"]:
		var delta:PackedVector3Array=arrays[face.find_blend_shape_by_name(shape)][Mesh.ARRAY_VERTEX]
		var down:=0.
		var up:=0.
		for i in base.size():
			if base[i].z<.05 or absf(base[i].x)>.03:continue
			if base[i].y<1.36 or base[i].y>1.44:continue
			var moved:Vector3=delta[i]-base[i]
			down=minf(down,moved.y)
			up=maxf(up,moved.y)
		print(shape," separacao_mm ", snapped((up-down)*1000.,.1), " cima ", snapped(up*1000.,.1), " baixo ", snapped(down*1000.,.1))
