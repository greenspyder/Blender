extends SceneTree
## S25 feedback item 7: migrar a mao do Sketchfab para a ROSE. Verifica:
## (a) nenhuma pose mostra mao de apresentacao — prone (print do dono
## 2026-12-07: flutuantes sobre as nadegas liam como maos no ar) e
## chest_close (S25 round 4) tiveram os ramos removidos em
## `_presentation_hands()`; (b) os slots -50/-51 usam a malha importada
## (hands_vr.fbx) — uma so mao por slot, a outra colapsada, dedos na
## direcao certa e curl nos ossos — e as maos dela (-40/-41) nao criam
## slot (round 3: nenhuma mao dela e flutuante).
const Game=preload("res://gameplay/main.tscn")
const Hands=preload("res://gameplay/procedural_hands.gd")
var failures:=0
func _initialize()->void:call_deferred("run")
func occupy(frames:int)->void:
	for i in frames:
		await physics_frame
func check(cond:bool,label:String)->void:
	if cond:
		print("PASS ",label)
	else:
		failures+=1
		print("FAIL ",label)
func settle(g,pos:String)->void:
	g.select_position(pos)
	var win:Array=[]
	for i in 1800:
		await physics_frame
		win.append(g.core.bodies.pelvis.global_position)
		if win.size()>120:win.remove_at(0)
		if win.size()==120:
			var lo:=Vector3(1e9,1e9,1e9)
			var hi:=Vector3(-1e9,-1e9,-1e9)
			for v in win:
				lo=Vector3(minf(lo.x,v.x),minf(lo.y,v.y),minf(lo.z,v.z))
				hi=Vector3(maxf(hi.x,v.x),maxf(hi.y,v.y),maxf(hi.z,v.z))
			if hi.y-lo.y<0.004 and Vector2(hi.x-lo.x,hi.z-lo.z).length()<0.010:
				break
	await occupy(120)
func contact(id:int,side:String,mesh:String="")->Dictionary:
	var d:Dictionary={"id":id,"point":Vector3(0,1,0),"normal":Vector3.UP,"curl":0.4,"aperture":0.8,"slide":Vector3.ZERO,"tangent":Vector3.RIGHT,"on_surface":true,"pixel":Vector2.ZERO,"side":side}
	if mesh!="":d["mesh"]=mesh
	return d
func run()->void:
	DirAccess.remove_absolute("user://gameplay_ui.cfg")
	var g=Game.instantiate()
	var test_path:="user://s25-partner-test-%d"%OS.get_process_id()
	g.pose_library=preload("res://rig/active/pose_library.gd").new(test_path+"-poses.cfg")
	g.customizations.path=test_path+"-muscles.cfg"
	g.preferences.clear()
	root.add_child(g)
	current_scene=g
	await occupy(200)
	if str(g.profile.character_id)!="buburosto":
		check(g.select_character("buburosto"),"entra na BUBUROSTO")
		await occupy(30)
		g=current_scene
		await occupy(200)
	check(g!=null and str(g.profile.character_id)=="buburosto","a suite roda na BUBUROSTO, nunca silenciosamente em outra")
	if g==null or str(g.profile.character_id)!="buburosto":
		print("RESULT failures=",failures)
		quit(1)
		return
	# (a) prone/chest_close sem maos de apresentacao (decisoes do dono
	# acima); o assert antigo de slots -50/-51 no prone era anterior a
	# remocao do ramo e reprovava a decisao, nao uma regressao.
	for pos in ["prone"]:
		await settle(g,pos)
		check(g.adult.pivot.get_parent()==g.camera,"peca engajada na "+pos+" para o teste valer")
		var shown:Array=g.adult._presentation_hands()
		print("partner ",pos," _presentation_hands ",shown)
		check(shown.is_empty(),pos+" sem maos de apresentacao (print do dono 2026-12-07)")
	await settle(g,"chest_close")
	var chest_shown:Array=g.adult._presentation_hands()
	print("partner chest_close _presentation_hands ids ",chest_shown)
	check(chest_shown.is_empty(),"chest_close sem maos por padrão (S25 round 4)")
	g.queue_free()
	await occupy(30)
	# (b) os slots -50/-51 usam a malha importada; -40 nao cria slot.
	# Sem o asset (sparse exclui assets/hands/**) o sync nao cria slot:
	# falhar nomeado e sair, nunca crashar em slots[-50] e virar TIMEOUT.
	if not ResourceLoader.exists("res://assets/hands/hands_vr.fbx"):
		check(false,"asset hands_vr.fbx presente para os slots -50/-51 (sparse exclui assets/hands/**)")
		print("RESULT failures=",failures)
		quit(1)
		return
	var hands:Node3D=Hands.new()
	root.add_child(hands)
	for i in 30:
		hands.sync(null,null,[contact(-50,"l","sketchfab"),contact(-51,"r","sketchfab"),contact(-40,"l")],1./60.)
		await physics_frame
	check(hands.slots.has(-50) and hands.slots.has(-51),"slots -50/-51 criados")
	check(not hands.slots.has(-40),"nenhum slot para a mao dela (-40)")
	for id in [-50,-51]:
		var hand:Node3D=hands.slots[id]
		var side:String="l" if id==-50 else "r"
		print("partner slot ",id," lado ",side," sketchfab ",hand.has_meta("sketchfab"))
		check(hand.has_meta("sketchfab"),"slot %d usa a malha do Sketchfab"%id)
		var model:Node3D=hand.get_child(0)
		var sk:Skeleton3D=model.get_node("Skeleton3D")
		var mesh_node:MeshInstance3D=sk.get_node("SM_HandsVR_Male")
		check(mesh_node!=null and mesh_node.mesh!=null,"slot %d tem a malha SM_HandsVR_Male"%id)
		check(mesh_node.material_override is StandardMaterial3D,"slot %d tem material proprio (tom de pele + fade)"%id)
		var keep:String="J_Right" if side=="l" else "J_Left"
		var drop:String="J_Left" if side=="l" else "J_Right"
		print("partner slot ",id," mao mantida ",keep," colapsada ",drop," escala ",sk.get_bone_pose_scale(sk.find_bone(drop)))
		check(sk.get_bone_pose_scale(sk.find_bone(drop))==Vector3.ZERO,"slot %d colapsa a outra mao (%s)"%[id,drop])
		var finger_dir:Vector3=(model.transform.basis*Vector3(0,-1,0)).normalized()
		print("partner slot ",id," direcao dos dedos na raiz ",finger_dir)
		check(finger_dir.distance_to(Vector3(0,0,-1))<0.01,"slot %d dedos apontam para -Z da raiz"%id)
		var palm_dir:Vector3=(model.transform.basis*(Vector3(1,0,0) if side=="l" else Vector3(-1,0,0))).normalized()
		print("partner slot ",id," direcao da palma na raiz ",palm_dir)
		check(palm_dir.distance_to(Vector3.UP)<0.01,"slot %d palma aponta para +Y da raiz"%id)
		var bone:int=int((hand.get_meta("finger_bones") as Array)[0])
		var ang:float=sk.get_bone_pose_rotation(bone).get_angle()
		print("partner slot ",id," angulo do osso do dedo (curl 0.4) ",rad_to_deg(ang)," deg")
		check(ang>deg_to_rad(5.),"slot %d curl dobra os ossos dos dedos"%id)
	hands.queue_free()
	await occupy(30)
	for suffix in ["-poses.cfg","-muscles.cfg"]:
		DirAccess.remove_absolute(test_path+suffix)
	DirAccess.remove_absolute("user://gameplay_ui.cfg")
	print("RESULT failures=",failures)
	quit(1 if failures>0 else 0)
