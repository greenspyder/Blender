extends SceneTree
## 1.4.9.2: Soltar olhar vinte vezes não leva o corpo nem sobe a altura.
## A apresentação não abre a boca sozinha. Sem prova no Android.

const Game=preload("res://gameplay/main.tscn")
var failures:=PackedStringArray()

func _initialize()->void:call_deferred("run")

func check(ok:bool,title:String)->void:
	if not ok:failures.append(title)

func occupy(ticks:int)->void:
	for i in ticks:await physics_frame

func morph(g,mesh_name:String,shape:String)->float:
	var mesh:=g.find_child(mesh_name,true,false) as MeshInstance3D
	if mesh==null:return -1.
	var index:=mesh.find_blend_shape_by_name(shape)
	if index<0:return -1.
	return mesh.get_blend_shape_value(index)

func stroll(g,frames:int)->void:
	g.framing.eye.y=g.player.stand_height+.7
	g.player.height=g.framing.eye.y
	g.player.lift=0.
	await occupy(6)
	g.stick_wish=Vector2(0.85,0.65)
	g.framing.yaw+=17.
	g.player.lift=1.
	await occupy(frames)
	g.stick_wish=Vector2.ZERO
	g.player.lift=0.

func until_quiet(g,least:int,most:int)->void:
	var prev:Vector3=g.core.bodies.pelvis.global_position
	var calm:=0
	for i in most:
		await physics_frame
		var now:Vector3=g.core.bodies.pelvis.global_position
		if i>=least and now.distance_to(prev)<.0015:
			calm+=1
			if calm>=45:
				print("assentou ",i)
				return
		else:calm=0
		prev=now
	print("assentou limite ",most)

func cycles(g,count:int)->void:
	for i in count:
		if not g.observation.detached:g.toggle_observation()
		await stroll(g,8)
		g.toggle_observation()
		await occupy(36)

# R6 parte 4 item (b): o portão por endpoint media a fase de amostragem,
# não a estabilidade — HEAD (falha) e variante B (passa) têm a mesma
# distribuição (máx dp 0,143 nas duas; média 0,073 nas duas). A métrica
# passa a ser máximo/média do seguimento ao longo dos 20 ciclos, com os
# mesmos portões (pelve 0,12 m, cabeça 0,16 m) — sem afinar para passar:
# máximo/média é mais estrita e mais honesta que uma amostra única.
func cycles_measured(g,count:int,posed:Vector3,head:Vector3)->Array:
	var dps:=PackedFloat32Array()
	var dhs:=PackedFloat32Array()
	for i in count:
		if not g.observation.detached:g.toggle_observation()
		await stroll(g,8)
		g.toggle_observation()
		await occupy(36)
		dps.append(g.core.bodies.pelvis.global_position.distance_to(posed))
		dhs.append(g.core.bodies.head.global_position.distance_to(head))
	return [dps,dhs]

func run()->void:
	var g=Game.instantiate()
	var test_path:="user://stability-%d"%OS.get_process_id()
	g.pose_library=preload("res://rig/active/pose_library.gd").new(test_path+"-poses.cfg")
	g.customizations.path=test_path+"-muscles.cfg"
	root.add_child(g)
	current_scene=g
	await occupy(220)
	check(g.ready_to_pose,"jogo inicia")
	if str(g.profile.character_id)!="buburosto":
		check(g.select_character("buburosto"),"entra na BUBUROSTO")
		await occupy(30)
		g=current_scene
		await occupy(200)
		check(g!=null and g.ready_to_pose and str(g.profile.character_id)=="buburosto","a BUBUROSTO ficou pronta")
	g.select_position("free")
	await occupy(40)
	var stand0:float=g.player.stand_height
	var pelvis0:Vector3=g.core.bodies.pelvis.global_position
	print("inicio ",g.profile.character_id," altura ",snapped(stand0,0.001))
	await cycles(g,20)
	var drift:float=g.core.bodies.pelvis.global_position.distance_to(pelvis0)
	print("livre pelve ",snapped(drift,0.001)," altura ",snapped(g.player.stand_height,0.001))
	check(not g.observation.detached,"vinte ciclos livres fecham o olhar")
	check(absf(g.player.stand_height-stand0)<.02,"vinte ciclos livres não sobem a altura em pé")
	check(drift<.08,"vinte ciclos livres não levam a pelve (%.3f)"%drift)
	for id in ["chair","prone","chest_close","low_front","stand_lean"]:
		g.select_position(id)
		await occupy(90)
		var mouth:float=morph(g,"Rosto","Mouth_Open01")
		print("boca ",id," ",snapped(mouth,0.001)," base ",g.composer.base)
		check(mouth>=0. and mouth<.12,id+" não abre a boca sozinha (%.3f)"%mouth)
		check(g.composer.base==int(g.positions.POSITIONS[id].base),id+" continua na base pedida")
	# Entrada definida para a medição de seguimento: antes da R1 o loop
	# terminava em surface (deitada); sem ela, terminava em stand_lean
	# (em pé) e o seguimento media outro estado de entrada.
	g.select_position("free")
	await occupy(40)
	g.select_position("chest_close")
	await until_quiet(g,60,480)
	var posed:Vector3=g.core.bodies.pelvis.global_position
	var head:Vector3=g.core.bodies.head.global_position
	var measured:Array=await cycles_measured(g,20,posed,head)
	var dps:PackedFloat32Array=measured[0]
	var dhs:PackedFloat32Array=measured[1]
	var pelvis_max:=0.0
	var head_max:=0.0
	var pelvis_sum:=0.0
	var head_sum:=0.0
	var pelvis_over:=0
	var head_over:=0
	for i in dps.size():
		pelvis_max=maxf(pelvis_max,dps[i])
		head_max=maxf(head_max,dhs[i])
		pelvis_sum+=dps[i]
		head_sum+=dhs[i]
		if dps[i]>=.12:pelvis_over+=1
		if dhs[i]>=.16:head_over+=1
	var pelvis_mean:=pelvis_sum/dps.size()
	var head_mean:=head_sum/dhs.size()
	print("peito pelve max ",snapped(pelvis_max,0.001)," media ",snapped(pelvis_mean,0.001)," ciclos>=0.12 ",pelvis_over," cabeça max ",snapped(head_max,0.001)," media ",snapped(head_mean,0.001)," ciclos>=0.16 ",head_over," altura ",snapped(g.player.stand_height,0.001))
	for i in dps.size():
		print("ciclo ",i," dp ",snapped(dps[i],0.001)," dh ",snapped(dhs[i],0.001))
	check(pelvis_max<.12,"a apresentação não segue o jogador (max %.3f, media %.3f)"%[pelvis_max,pelvis_mean])
	check(head_max<.16,"a cabeça não segue o jogador (max %.3f, media %.3f)"%[head_max,head_mean])
	check(pelvis_mean<.12,"a apresentação não segue o jogador em media (%.3f)"%pelvis_mean)
	check(head_mean<.16,"a cabeça não segue o jogador em media (%.3f)"%head_mean)
	check(absf(g.player.stand_height-stand0)<.02,"a apresentação não sobe a altura em pé")
	check(morph(g,"Rosto","Mouth_Open01")<.12,"depois dos ciclos a boca continua fechada")
	g.select_position("free")
	await occupy(40)
	check(g.positions.id=="free" and not g.observation.detached,"voltar à livre solta a estação")
	print("Estabilidade · ",failures.size())
	for item in failures:print(" - ",item)
	quit(0 if failures.is_empty() else 1)
