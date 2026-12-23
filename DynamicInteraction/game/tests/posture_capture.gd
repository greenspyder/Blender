extends SceneTree
## Capturas de diagnóstico postural, vestuário neutro. Não valida Android.
const Game=preload("res://gameplay/main.tscn")
func _initialize()->void:call_deferred("run")
func occupy(n:int)->void:
	for i in n:await physics_frame
func hide_outer(g)->void:
	for node in g.find_children("*","MeshInstance3D",true,false):
		if str(node.name) in ["Blusa","Calca","Calça"]:node.visible=false
func shot(folder:String,name:String)->void:
	if DisplayServer.get_name()=="headless":return
	await RenderingServer.frame_post_draw
	var image:Image=root.get_texture().get_image()
	if image==null:return
	image.save_png(folder.path_join(name+".png"))
func snap(g,local_offset:Vector3,file_name:String,folder:String)->void:
	var focus:Vector3=g.core.bodies.pelvis.global_position+Vector3.UP*.2
	var face:Vector3=g.sk.global_basis.z
	face.y=0.
	if face.length_squared()<.0001:face=Vector3.BACK
	face=face.normalized()
	var side:Vector3=Vector3.UP.cross(face)
	var eye:Vector3=focus+side*local_offset.x+Vector3.UP*local_offset.y+face*local_offset.z
	var to:Vector3=focus-eye
	if to.length_squared()<.0001:return
	g.set_physics_process(false)
	g.set_process(false)
	g.camera.global_transform=Transform3D(Basis.looking_at(to.normalized(),Vector3.UP),eye)
	await RenderingServer.frame_post_draw
	var image:Image=root.get_texture().get_image()
	if image!=null:image.save_png(folder.path_join(file_name+".png"))
	g.set_physics_process(true)
	g.set_process(true)
func support_line(g)->String:
	var parts:PackedStringArray=[]
	for role in g.core.active_support:
		var body=g.core.bodies[role]
		var who:String="chão"
		if body.support_body==g.seat:who="assento"
		parts.append("%s:%s"%[role,who])
	return ",".join(parts)
func run()->void:
	var args:=OS.get_cmdline_user_args()
	if args.is_empty():
		push_error("posture_capture: informe a pasta de saída após -- (diagnóstico, não é teste)")
		quit(2)
		return
	var folder:=args[0]
	DirAccess.make_dir_recursive_absolute(folder)
	root.size=Vector2i(640,760)
	var g=Game.instantiate()
	var path:="user://pcapture-%d"%OS.get_process_id()
	g.pose_library=preload("res://rig/active/pose_library.gd").new(path+"-poses.cfg")
	g.customizations.path=path+"-muscles.cfg"
	root.add_child(g)
	current_scene=g
	await occupy(220)
	if str(g.profile.character_id)!="buburosto":
		g.select_character("buburosto")
		await occupy(30)
		g=current_scene
		await occupy(180)
	g.interface.set_minimal(true)
	hide_outer(g)
	var file:=FileAccess.open(folder.path_join("apoios.txt"),FileAccess.WRITE)
	for id in ["chair","prone","chest_close","low_front","stand_lean"]:
		g.select_position(id)
		await occupy(780)
		hide_outer(g)
		var pel:Vector3=g.core.bodies.pelvis.global_position
		var chest:Vector3=g.core.bodies.chest.global_position
		var up:float=(chest-pel).normalized().dot(Vector3.UP)
		var line:="%s base %s tronco %.2f pelve_y %.3f apoios %s"%[id,g.composer.base,up,pel.y,support_line(g)]
		print(line)
		if file:file.store_line(line)
		await shot(folder,id+"_estacao")
		await snap(g,Vector3(0.,.32,.9),id+"_frente",folder)
		await snap(g,Vector3(.9,.28,.05),id+"_lado",folder)
		await snap(g,Vector3(.55,.36,.7),id+"_tres",folder)
		if g.observation.detached:g.toggle_observation()
		await occupy(10)
	if file:file.close()
	quit(0)
