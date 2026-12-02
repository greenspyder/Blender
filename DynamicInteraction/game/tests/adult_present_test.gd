extends SceneTree
## Controle da peça solta e apresentada, profundidade, ereção e reação.
## Direcionado: não valida Android nem imagem final.

const Game=preload("res://gameplay/main.tscn")
var failures:=PackedStringArray()
func _initialize()->void:call_deferred("run")
func check(ok:bool,title:String)->void:
	if not ok:failures.append(title)
func occupy(ticks:int)->void:
	for i in ticks:await physics_frame
func morph_value(g,channel:String)->float:
	for mesh in g.get_node("Model").find_children("*","MeshInstance3D",true,false):
		if mesh.mesh==null:continue
		var index:int=mesh.find_blend_shape_by_name(channel)
		if index>=0:return mesh.get_blend_shape_value(index)
	return 0.
func run()->void:
	var g=Game.instantiate()
	var test_path:="user://adult-present-%d"%OS.get_process_id()
	g.pose_library=preload("res://rig/active/pose_library.gd").new(test_path+"-poses.cfg")
	g.customizations.path=test_path+"-muscles.cfg"
	root.add_child(g)
	await occupy(220)
	check(g.ready_to_pose,"jogo inicia")
	var adult:Node=g.adult
	check(adult.present_button.text=="Apresentar" and not adult.depth_bar.visible,"HUD começa presa à câmera")
	adult.present("oral")
	await occupy(60)
	check(adult.state==adult.State.PRESENTED,"apresentar deixa a peça presa")
	check(adult.pivot.get_parent()==root,"a peça apresentada fica na cena")
	check(adult.pivot.visible,"a peça apresentada aparece")
	check(adult.present_button.text=="Trocar" and adult.depth_bar.visible,"HUD avisa o modo apresentado")
	var zone:Dictionary=adult._zone("oral")
	print("depurar apresentado · estado ",adult.state," · visível ",adult.pivot.visible," · lateral ",zone.lateral," · prof ",zone.depth," · tip ",adult.tip.global_position," · alvo ",adult._present_point("oral"))
	check(absf(zone.lateral)<adult.ZONE_RADIUS*.7,"a peça fica centrada na boca")
	check(zone.depth>-.09 and zone.depth<adult.ZONE_DEPTH*.9,"a peça fica à frente da boca")
	var mouth_px:Vector2=g.camera.unproject_position(adult.anchor("oral"))
	var tip_px:Vector2=g.camera.unproject_position(adult.tip.global_position)
	var base_px:Vector2=g.camera.unproject_position(adult.pivot.global_position)
	var press:Vector2=(base_px+tip_px)*.5
	check(adult.begin_penis_touch(41,press),"agarrar a haste pela tela")
	check(adult.grip_active and not adult.aim_grab,"solta, o gesto controla a peça")
	var before_pull:float=adult.grip_pull
	var pull_to:Vector2=mouth_px+(mouth_px-press).normalized()*70.
	for i in 26:
		adult.drag_penis(41,press.lerp(pull_to,float(i+1)/26.))
		await physics_frame
	check(adult.grip_pull>before_pull+.4,"arrastar em direção à boca aprofunda")
	for i in 14:await physics_frame
	check(adult.contact=="oral","o encaixe oral acontece com a peça solta")
	check(adult.depth>0. and adult.depth_bar.value>1.,"a profundidade é medida e mostrada")
	check(adult.lean>.02,"a cabeça se inclina para o eixo")
	check(morph_value(g,"mouth_open")>.1 or morph_value(g,"Mouth_Open01")>.1,"a boca abre no encaixe oral")
	adult.end_touch(41,true)
	await occupy(30)
	check(adult.state==adult.State.PRESENTED,"soltar o dedo mantém a apresentação")
	check(absf(adult._zone("oral").lateral)<adult.ZONE_RADIUS,"o encaixe não escapa ao soltar")
	adult.satisfaction=60.
	var length_before:float=adult.form.scale.z
	var tip_before:float=adult.tip.position.length()
	for i in 40:adult.step(1./30.)
	check(adult.erection>.2,"a satisfação erige a peça")
	check(adult.form.scale.z>length_before and adult.tip.position.length()>tip_before,"a ereção alonga a peça e leva o tip")
	adult.present("chest")
	await occupy(60)
	var best:=INF
	for kind in ["breast_l","breast_r"]:best=minf(best,adult._zone(kind).lateral)
	print("depurar seios · estado ",adult.state," · modo ",adult.present_kind," · ejac ",adult.ejaculation," · lateral ",best," · satisf ",adult.satisfaction)
	# O peito respira e separa os seios; 1,5 raio ainda é o miolo entre eles.
	check(best<adult.ZONE_RADIUS*1.5,"a peça é entregue entre os seios")
	check(adult.contact in ["breast_l","breast_r"],"há contato de seios na apresentação")
	check(adult.erection<=1.001,"a ereção não estoura")
	var parked:Vector3=adult.pivot.global_position
	adult.leave_present()
	check(adult.state==adult.State.DETACHED and adult.present_kind=="","sair da apresentação solta a peça")
	check(adult.pivot.global_position.distance_to(parked)<.06,"sair não reposiciona a peça")
	check(not adult.depth_bar.visible,"a barra some fora do modo")
	var free_px:Vector2=g.camera.unproject_position(adult.tip.global_position)
	var start:Vector3=adult.tip.global_position
	var side_px:Vector2=g.camera.unproject_position(adult.tip.global_position+g.camera.global_basis.x*.08)
	check(adult.begin_penis_touch(52,free_px),"agarrar a peça solta no espaço")
	for i in 14:
		adult.drag_penis(52,free_px.lerp(side_px,float(i+1)/14.))
		await physics_frame
	check(adult.tip.global_position.distance_to(start)>.015,"arrastar move a peça no espaço")
	check(adult.state==adult.State.DETACHED,"a peça move sem dono automático")
	adult.end_touch(52,true)
	adult.present("oral")
	await occupy(30)
	adult.reattach()
	await occupy(4)
	check(adult.state==adult.State.ATTACHED and adult.pivot.get_parent()==g.camera,"voltar reanexa à câmera")
	check(not adult.depth_bar.visible and adult.present_button.text=="Apresentar","o HUD volta ao normal")
	var aim_px:Vector2=g.camera.unproject_position(adult.tip.global_position)
	check(adult.begin_penis_touch(61,aim_px),"agarrar a haste presa mira")
	adult.drag_penis(61,aim_px+Vector2(90.,0.))
	check(adult.aim_target.x>adult.aim.x,"a mira chega suavizada")
	for i in 60:adult.step(1./60.)
	check(absf(adult.aim.x-adult.aim_target.x)<.05,"a mira alcança o alvo")
	check(adult.aim.x<=adult.AIM_LIMIT.x+.001,"a mira é limitada")
	adult.end_touch(61,true)
	check(is_finite(g.core.rms) and g.core.bodies.size()==16,"o corpo continua íntegro")
	g.free()
	for suffix in ["-poses.cfg","-muscles.cfg"]:DirAccess.remove_absolute(test_path+suffix)
	print("Adulto apresentado · falhas ",failures.size()," ",failures)
	for item in failures:print(" - ",item)
	quit(0 if failures.is_empty() else 1)
