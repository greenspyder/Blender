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
	var adult:Node=g.adult
	check(adult.zone_mode=="" and g.positions.id=="free","o adulto começa livre")
	check(not g.framing.station,"a câmera começa sem estação")
	check(g.action_state().base>=0,"a base existe antes da posição")

	# Oral frontal ---------------------------------------------------------
	g.select_position("oral")
	await occupy(240)
	check(g.positions.id=="oral","oral é a posição corrente")
	check(adult.zone_mode=="oral","o adulto conhece a zona da posição")
	check(g.composer.base==6,"oral usa a base ajoelhada")
	print("depurar base · ",g.composer.base," · estado corpo ",g.core.state," · subida ",g.rise_from_knees," · entrada chão ",g.floor_entry_time," · quadril ",g.core.bodies.pelvis.global_position," · giro modelo ",g.get_node("Model").rotation_degrees," · transição ",g.transition_from.size())
	check(g.framing.station,"a câmera entra na estação")
	check(g.positions.POSITIONS.has("rear"),"a posição traseira está registrada")
	var mouth:Vector3=adult.anchor("oral")
	var tip:Vector3=adult.tip.global_position
	var zone:Dictionary=adult._zone("oral")
	print("depurar oral · estado ",adult.state," · sensor ",adult.sensor.get_overlapping_bodies().size()," · lateral ",zone.lateral," · prof ",zone.depth," · tip ",tip," · boca ",mouth," · olho ",g.camera.global_position)
	check(g.camera.global_position.distance_to(tip)<.70,"a câmera enquadra o tip")
	check(tip.distance_to(mouth)<.12,"o tip cai na boca")
	check(zone.lateral<adult._zone_radius("oral"),"o tip entra no raio favorecido da boca")
	check(zone.depth>-.12 and zone.depth<adult.ZONE_DEPTH+.02,"o tip fica na profundidade útil")
	check(adult.contact=="oral","há contato oral na posição")
	check(adult.lean>.02,"a cabeça se inclina para o eixo")
	check(morph_value(g,["mouth_open","Mouth_Open01"])>.08,"a boca abre no oral")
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
	check(g.core.ids.has("chest") and g.sk.get_bone_pose_scale(int(g.core.ids["chest"])).x>1.001,"o peito respira no oral")
	g.framing.aim_view(Vector2(2000.,0.))
	check(is_equal_approx(g.framing.station_yaw,-g.framing.STATION_YAW),"o ajuste de mira é limitado")
	g.framing.aim_view(Vector2(-2000.,0.))
	check(is_equal_approx(g.framing.station_yaw,g.framing.STATION_YAW),"o ajuste volta ao outro limite")
	check(g.framing.station_pitch<=g.framing.STATION_PITCH+.001,"o ajuste vertical é limitado")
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
	check(g.composer.base==3,"traseira usa a base inclinada")
	check(g.framing.station,"a câmera fica na estação traseira")
	check(adult._zone_radius("vaginal")>adult._zone_radius("oral"),"a zona da posição fica mais larga")
	var hip:Vector3=(adult.anchor("glute_l")+adult.anchor("glute_r"))*.5
	var top:Vector3=adult.anchor("vaginal")
	var zone_rear:Dictionary=adult._zone("vaginal")
	var back:Vector3=g.sk.global_basis.z.normalized()
	print("depurar traseira · estado ",adult.state," · lateral ",zone_rear.lateral," · prof ",zone_rear.depth," · tip ",adult.tip.global_position," · vagina ",top," · olho ",g.camera.global_position," · espalhar ",adult.spread)
	check((g.camera.global_position-hip).dot(back)>.25,"a câmera fica atrás das nádegas")
	check(g.camera.global_position.y>hip.y,"a câmera olha de cima")
	check(adult.tip.global_position.distance_to(top)<.12,"o tip cai na vagina")
	check(zone_rear.lateral<adult._zone_radius("vaginal"),"o tip entra no raio favorecido da vagina")
	check(adult.spread>.2,"as nádegas se abrem na posição")
	check(morph_value(g,["hip_press","Butt fix","GlutesSize"])>.15,"os morfos de nádega respondem")
	await occupy(70)
	check(adult.contact=="vaginal","há contato vaginal na traseira")
	var pelvis_scale:Vector3=g.sk.get_bone_pose_scale(int(g.core.ids.get("pelvis",0)))
	check(pelvis_scale.x>1.001,"o volume do quadril sobe")
	check(is_finite(g.core.rms) and g.core.bodies.size()==16,"o corpo continua íntegro")

	# Desprender continua funcionando -----------------------------------
	adult.detach()
	check(adult.state==adult.State.DETACHED,"a posição não quebra o detach")
	g.select_position("free")
	await occupy(4)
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
