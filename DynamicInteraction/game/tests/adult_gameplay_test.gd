extends SceneTree
## Teste direcionado do sistema adulto. Não valida Android nem visual final.
const Game=preload("res://gameplay/main.tscn")
var failures:=PackedStringArray()
func _initialize()->void:call_deferred("run")
func check(ok:bool,title:String)->void:
	if not ok:failures.append(title)
func occupy(ticks:int)->void:
	for i in ticks:await physics_frame
func morph_value(game,channel:String)->float:
	for mesh in game.get_node("Model").find_children("*","MeshInstance3D",true,false):
		if mesh.mesh==null:continue
		var index:int=mesh.find_blend_shape_by_name(channel)
		if index>=0:return mesh.get_blend_shape_value(index)
	return 0.
func run()->void:
	var g=Game.instantiate()
	var test_path:="user://adult-test-%d"%OS.get_process_id()
	g.pose_library=preload("res://rig/active/pose_library.gd").new(test_path+"-poses.cfg")
	g.customizations.path=test_path+"-muscles.cfg"
	root.add_child(g)
	await occupy(220)
	check(g.ready_to_pose and g.core.bodies.size()==16,"jogo inicia com corpo articulado")
	var adult:Node=g.adult
	check(adult!=null and adult.pivot.get_parent()==g.camera,"pênis anexado à câmera")
	var attached:Transform3D=adult.pivot.global_transform
	adult.detach()
	check(adult.state==adult.State.DETACHED and adult.pivot.get_parent()==root,"desprender move para a raiz")
	check(absf(adult.pivot.global_position.x-attached.origin.x)<.02 and absf(adult.pivot.global_position.z-attached.origin.z)<.02,"desprender conserva o plano")
	check(adult.pivot.global_position.y<attached.origin.y-.45,"desprender desce da altura da visão")
	g.framing.eye+=Vector3(.8,0.,.6)
	g.update_camera()
	await occupy(3)
	var before:Vector3=g.camera.global_position
	adult.reattach()
	await occupy(2)
	check(adult.pivot.get_parent()==g.camera,"reanexar devolve à câmera")
	check(g.camera.global_position.distance_to(adult.pivot.global_position)<.8,"reanexar traz a câmera para junto do ponto solto")
	check(g.camera.global_position.distance_to(before)>.05,"câmera realmente se deslocou no retorno")
	g.framing.pitch=-60.
	g.update_camera()
	adult.step(.016)
	check(not adult.pivot.visible,"olhar para cima esconde o pênis")
	g.framing.pitch=10.
	g.update_camera()
	adult.step(.016)
	check(adult.pivot.visible,"olhar à frente mantém o pênis visível")
	var view:Vector2=g.camera.get_viewport().get_visible_rect().size
	var tip_px:Vector2=g.camera.unproject_position(adult.tip.global_position)
	var base_px:Vector2=g.camera.unproject_position(adult.pivot.global_position)
	print("depurar visão · tip ",tip_px," · base ",base_px," · view ",view," · escala ",adult.form.scale)
	check(tip_px.y>8. and tip_px.y<view.y-8. and base_px.y>8. and base_px.y<view.y-8.,"objeto inteiro entra na visão normal")
	check(absf(tip_px.y-base_px.y)>view.y*.06,"não resta só uma fatia na tela")
	var anchor:Vector3=adult.anchor("breast_l")
	g.framing.yaw=180.
	g.framing.pitch=10.
	g.framing.zoom=2.
	g.framing.target=g.core.bodies.chest.global_position
	g.framing.eye=g.framing.home_eye()
	g.update_camera()
	await occupy(4)
	var pixel:Vector2=g.camera.unproject_position(anchor)
	var started:bool=adult.begin_touch(77,pixel)
	check(started and adult.touch_part=="breast_l","toque alcança o seio esquerdo")
	if started:
		adult.drag_touch(77,pixel+Vector2(80.,10.))
		for i in 24:
			adult.drag_touch(77,pixel+Vector2(80.,10.))
			await physics_frame
		print("depurar seio · morfo ",morph_value(g,"Breast fix")," · escala ",g.core.skin.get_bone_pose_scale(int(g.core.ids.chest)).x)
		check(morph_value(g,"chest_press")>.05 or morph_value(g,"Breast fix")>.05 or g.core.skin.get_bone_pose_scale(int(g.core.ids.chest)).x>1.005,"segurar o seio aciona o formato ou o volume")
		adult.end_touch(77,true)
	var pelvis_before:Vector3=g.core.bodies.pelvis.global_position
	for i in 900:adult.stimulate("vaginal",.15,1./60.)
	check(adult.satisfaction>=100. and adult.ejaculation>0.,"satisfação máxima dispara ejaculação")
	check(adult.spray.emitting,"partículas de ejaculação ligadas")
	for i in 100:
		adult.step(1./60.)
		await physics_frame
	check(adult.satisfaction<=0. and adult.ejaculation<=0.,"ejaculação devolve a barra ao início")
	check(g.core.bodies.pelvis.global_position.distance_to(pelvis_before)<.5,"personagem não é arremessada pela reação")
	check(is_finite(g.core.rms) and g.core.bodies.size()==16,"corpo continua íntegro")
	g.free()
	for suffix in ["-poses.cfg","-muscles.cfg"]:DirAccess.remove_absolute(test_path+suffix)
	print("Adulto · falhas ",failures.size()," ",failures)
	quit(0 if failures.is_empty() else 1)
