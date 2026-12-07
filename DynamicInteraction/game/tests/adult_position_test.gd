extends SceneTree
## Posições sexuais, câmera por posição e reação principal. Direcionado.
## Não valida Android nem imagem final.

const Game=preload("res://gameplay/main.tscn")
var failures:=PackedStringArray()
func _initialize()->void:call_deferred("run")
func check(ok:bool,title:String)->void:
	if not ok:failures.append(title)
func occupy(ticks:int)->void:
	for i in ticks:await physics_frame
## S25 feedback item 5 (fade): a troca de pose so acontece no preto
## (~36 ticks, fase 1 de 0,30 s a 120 Hz). Esperar a troca mantem as
## assercoes — so a sincronizacao muda para o novo contrato do fade.
func wait_pose(g,pos:String,most:int=120)->void:
	for i in most:
		if g.positions.id==pos:return
		await physics_frame
func morph_value(g,channels:Array)->float:
	var best:=0.
	for mesh in g.get_node("Model").find_children("*","MeshInstance3D",true,false):
		if mesh.mesh==null:continue
		for channel in channels:
			var index:int=mesh.find_blend_shape_by_name(channel)
			if index>=0:best=maxf(best,mesh.get_blend_shape_value(index))
	return best
func run()->void:
	var g=Game.instantiate()
	var test_path:="user://adult-position-%d"%OS.get_process_id()
	g.pose_library=preload("res://rig/active/pose_library.gd").new(test_path+"-poses.cfg")
	g.customizations.path=test_path+"-muscles.cfg"
	root.add_child(g)
	await occupy(220)
	check(g.ready_to_pose,"jogo inicia")
	if g.positions.id!="free":
		g.select_position("free")
		await occupy(30)
	var adult:Node=g.adult
	check(adult.zone_mode=="" and g.positions.id=="free","o adulto começa livre")
	check(not g.framing.station,"a câmera começa sem estação")
	check(g.action_state().base>=0,"a base existe antes da posição")

	# Oral frontal ---------------------------------------------------------
	g.select_position("oral")
	await wait_pose(g,"oral")
	await occupy(300)
	check(g.positions.id=="oral","oral é a posição corrente")
	check(adult.zone_mode=="oral","o adulto conhece a zona da posição")
	check(g.composer.base==6,"oral usa a base ajoelhada")
	print("depurar base · ",g.composer.base," · estado corpo ",g.core.state," · subida ",g.rise_from_knees," · entrada chão ",g.floor_entry_time," · quadril ",g.core.bodies.pelvis.global_position," · giro modelo ",g.get_node("Model").rotation_degrees," · transição ",g.transition_from.size())
	check(g.framing.station,"a câmera entra na estação")
	check(g.positions.POSITIONS.has("rear"),"a posição traseira está registrada")
	var mouth:Vector3=adult.anchor("oral")
	var tip:Vector3=adult.tip.global_position
	var zone:Dictionary=adult._zone("oral")
	print("depurar oral · estado ",adult.state," · sensor ",adult.sensor.get_overlapping_bodies().size()," · lateral ",zone.lateral," · prof ",zone.depth," · dentro ",adult.oral_inside," · avanço ",adult.oral_advance()," · boca ",adult.oral_gape," · tip ",tip," · boca ",mouth," · olho ",g.camera.global_position," · cara ",(adult._bone_frame("head").basis.z.normalized().y))
	check(g.camera.global_position.distance_to(tip)<1.02,"a câmera enquadra o tip sem colar nele")
	check(g.camera.global_position.distance_to(mouth)>.30,"a câmera fica afastada da boca")
	check(tip.distance_to(mouth)<.12,"o tip cai na boca")
	check(tip.distance_to(mouth)>.02 and tip.distance_to(mouth)<.075,"o tip entra nos lábios, sem sumir")
	check(zone.lateral<adult._zone_radius("oral"),"o tip entra no raio favorecido da boca")
	check(zone.depth>-.12 and zone.depth<adult.ZONE_DEPTH+.02,"o tip fica na profundidade útil")
	check(zone.depth>adult.ORAL_ENTRY,"o tip passa dos lábios")
	check(adult.contact=="oral","há contato oral na posição")
	check(adult._real_contact("oral"),"a barra aceita o tip introduzido")
	check(adult.lean>.02,"a cabeça se inclina para o eixo")
	check(morph_value(g,["mouth_open","Mouth_Open01"])>.55,"a boca abre de forma visível no oral")
	var face_up:float=adult._bone_frame("head").basis.z.normalized().y
	check(face_up>.08,"o rosto aponta para cima, para o tip")
	check(g.adult.form.scale.z<1.20,"a ereção não incha a peça na tela")
	var before:float=adult.satisfaction
	var held:=0
	var widest:=0.
	for i in 60:
		await physics_frame
		if adult.contact=="oral":held+=1
		widest=maxf(widest,adult._zone("oral").lateral)
	check(held>=54,"o encaixe oral se mantém estável")
	check(widest<adult._zone_radius("oral"),"o encaixe não escapa do raio")
	check(adult.satisfaction>before,"a satisfação sobe no contato da posição")
	check(morph_value(g,["mouth_open","Mouth_Open01"])>.60,"a boca fica aberta com o tip dentro")
	check(g.core.ids.has("chest") and g.core.skin.get_bone_pose_scale(int(g.core.ids["chest"])).x>1.001,"o peito respira no oral")

	# Fora dos lábios a barra não sobe -----------------------------------
	for i in 26:
		adult.oral_feed=0.
		adult.oral_stroke=0.
		adult.satisfaction=0.
		await physics_frame
	var outside:Dictionary=adult._zone("oral")
	check(outside.depth<-.008,"o tip recua para fora dos lábios")
	check(not adult._real_contact("oral"),"fora dos lábios a barra não aceita")
	check(adult.satisfaction<.5,"a barra não sobe com o tip fora")
	for i in 40:await physics_frame
	check(adult.satisfaction>.8,"a barra volta a subir quando o tip entra")

	# O tip fica na boca, não na testa, e a base sai do quadro ------------
	var view:Vector2=g.get_viewport().get_visible_rect().size
	var tip_px:Vector2=g.camera.unproject_position(tip)
	var eye_px:Vector2=g.camera.unproject_position(adult._bone_point("head",Vector3(0.,.25,0.)*g.core.leg))
	# O osso `head` fica no meio do rosto; o queixo visível é ~5 cm abaixo da
	# boca, então o teste mede o queixo real e não a origem do osso.
	var chin_px:Vector2=g.camera.unproject_position(adult._bone_point("head",adult._jaw_local()+Vector3(0.,-.024,0.)*g.core.leg))
	check(tip_px.y>eye_px.y+view.y*.12,"o tip fica abaixo dos olhos")
	check(tip_px.y<chin_px.y,"o tip fica acima do queixo")
	check(g.camera.unproject_position(adult.pivot.global_position).y>view.y*.78,"a base fica baixa no quadro, presa no quadril")
	g.framing.station_pitch=g.framing.STATION_PITCH_DOWN
	await occupy(3)
	check(g.camera.unproject_position(adult.pivot.global_position).y<view.y,"olhar para baixo mostra a base")
	g.framing.station_pitch=0.
	await occupy(3)

	# Soltar a peça com a posição oral ativa ------------------------------
	var parked:Vector3=adult.pivot.global_position
	adult.toggle_attach()
	check(adult.state==adult.State.DETACHED,"soltar funciona na posição oral")
	check(adult.pivot.global_position.distance_to(parked)<.02,"soltar deixa a peça à frente da boca")
	await occupy(8)
	check(g.camera.global_position.distance_to(adult.pivot.global_position)>.20,"a peça solta sai de cima da câmera")
	adult.toggle_attach()
	await occupy(14)
	check(adult.state==adult.State.ATTACHED,"soltar de novo reata a peça na posição")
	check(adult.contact=="oral","o encaixe oral volta depois de reatar")
	g.framing.aim_view(Vector2(2000.,0.))
	check(is_equal_approx(g.framing.station_yaw,-g.framing.STATION_YAW),"o ajuste de mira é limitado")
	g.framing.aim_view(Vector2(-2000.,0.))
	check(is_equal_approx(g.framing.station_yaw,g.framing.STATION_YAW),"o ajuste volta ao outro limite")
	check(g.framing.station_pitch<=g.framing.STATION_PITCH_DOWN+.001,"o ajuste vertical é limitado")
	g.framing.aim_view(Vector2(0.,2000.))
	check(is_equal_approx(g.framing.station_pitch,g.framing.STATION_PITCH_DOWN),"arrastar para baixo olha para baixo")
	g.framing.aim_view(Vector2(0.,-4000.))
	check(is_equal_approx(g.framing.station_pitch,-g.framing.STATION_PITCH_UP),"o ajuste para cima é limitado")
	g.framing.station_pitch=0.
	g.framing.station_yaw=0.
	g.update_camera()

	# Outras âncoras continuam possíveis --------------------------------
	var kinds:Array=adult._contact_kinds()
	check(kinds[0]=="oral","a zona oral vem primeiro")
	check("vaginal" in kinds and "breast_l" in kinds,"as outras zonas continuam na lista")

	# Traseira ------------------------------------------------------------
	g.select_position("rear")
	await occupy(240)
	check(g.positions.id=="rear","traseira é a posição corrente")
	check(adult.zone_mode=="vaginal","o adulto troca para a zona vaginal")
	# Base 6 e o caminho de piso de ajoelhar (R6 parte 4 item (d)), o
	# mesmo do prone/chair_lean — a base 3 era do `rear` em pe.
	check(g.composer.base==6,"traseira usa a base de ajoelhar")
	check(g.framing.station,"a câmera fica na estação traseira")
	check(adult._zone_radius("vaginal")>adult._zone_radius("oral"),"a zona da posição fica mais larga")
	var hip:Vector3=(adult.anchor("glute_l")+adult.anchor("glute_r"))*.5
	var top:Vector3=adult.anchor("vaginal")
	var zone_rear:Dictionary=adult._zone("vaginal")
	var back:Vector3=adult.rear_horizontal()
	print("depurar traseira · estado ",adult.state," · lateral ",zone_rear.lateral," · prof ",zone_rear.depth," · tip ",adult.tip.global_position," · vagina ",top," · olho ",g.camera.global_position," · espalhar ",adult.spread)
	check((g.camera.global_position-hip).dot(back)>.25,"a câmera fica atrás das nádegas")
	check(g.camera.global_position.y>hip.y,"a câmera olha de cima")
	check(adult.tip.global_position.distance_to(top)<.12,"o tip cai na vagina")
	check(zone_rear.lateral<adult._zone_radius("vaginal"),"o tip entra no raio favorecido da vagina")
	check(adult.spread>.2,"as nádegas se abrem na posição")
	check(morph_value(g,["hip_press","Butt fix","GlutesSize"])>.15,"os morfos de nádega respondem")
	await occupy(70)
	check(adult.contact=="vaginal","há contato vaginal na traseira")
	var pelvis_scale:Vector3=g.core.skin.get_bone_pose_scale(int(g.core.ids.get("pelvis",0)))
	check(pelvis_scale.x>1.001,"o volume do quadril sobe")
	check(is_finite(g.core.rms) and g.core.bodies.size()==16,"o corpo continua íntegro")

	# Desprender continua funcionando -----------------------------------
	var held_point:Vector3=adult.pivot.global_position
	adult.detach()
	check(adult.state==adult.State.DETACHED,"a posição não quebra o detach")
	check(adult.pivot.global_position.distance_to(held_point)<.02,"soltar não joga a peça para o chão na posição")
	await occupy(6)
	check(adult.tip.global_position.distance_to(adult.anchor("vaginal"))<.20,"a peça solta continua no encaixe")
	print("depurar solta · estado ",adult.state," · dist vagina ",adult.tip.global_position.distance_to(adult.anchor("vaginal")))
	adult.reattach()
	await occupy(6)
	check(adult.state==adult.State.ATTACHED and adult.pivot.get_parent()==g.camera,"a posição permite reatar a peça")
	g.select_position("free")
	await wait_pose(g,"free")
	await occupy(6)
	check(adult.state==adult.State.ATTACHED,"voltar à posição livre reanexa a peça")
	check(g.positions.id=="free" and adult.zone_mode=="" and not g.framing.station,"livre limpa a estação e o modo")
	check(g.composer.base==6 or g.composer.base==3,"sair mantém a base para ajuste")
	var cam:Vector3=g.camera.global_position
	await occupy(30)
	check(g.camera.global_position.distance_to(cam)<.20,"a câmera para de perseguir ao sair")
	g.free()
	for suffix in ["-poses.cfg","-muscles.cfg"]:DirAccess.remove_absolute(test_path+suffix)
	print("Posições sexuais · falhas ",failures.size()," ",failures)
	for item in failures:print(" - ",item)
	quit(0 if failures.is_empty() else 1)
