extends SceneTree
## S25 feedback item 5: fade de tela nas trocas de pose (decidido em
## 2026-12-06 pelo V1, nunca implementado). O `select_position` fazia
## blend de camera de 2,4 s, nao fade — o re-assentamento ficava visivel.
## O teste troca de pose e amostra `fade_alpha` + `positions.id` por
## quadro de fisica: a tela tem de escurecer (>=0,99) com a pose antiga
## ainda ativa, e clarear (<0,05) com a pose nova; um segundo pedido no
## meio do fade substitui a pose pendente; voltar para "free" tambem
## passa pelo fade. A abertura nao pisca preto (fade desarmado no boot).
const Game=preload("res://gameplay/main.tscn")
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
func run()->void:
	DirAccess.remove_absolute("user://gameplay_ui.cfg")
	var g=Game.instantiate()
	var test_path:="user://s25-fade-test-%d"%OS.get_process_id()
	g.pose_library=preload("res://rig/active/pose_library.gd").new(test_path+"-poses.cfg")
	g.customizations.path=test_path+"-muscles.cfg"
	g.preferences.clear()
	root.add_child(g)
	current_scene=g
	await occupy(200)
	if str(g.profile.character_id)!="buburosto":
		g.select_character("buburosto")
		await occupy(30)
		g=current_scene
		await occupy(200)
	# Boot: sem flash preto e na pose livre.
	check(g.fade_alpha<0.05,"abertura sem flash preto (fade_alpha < 0,05)")
	check(g.positions.id=="free","boot na pose livre")
	# Troca free -> oral com fade.
	g.select_position("oral")
	var black_with_old:=false
	var clear_with_new:=false
	var max_alpha:=0.
	for i in 150:
		await physics_frame
		max_alpha=maxf(max_alpha,g.fade_alpha)
		if g.fade_alpha>=0.99 and g.positions.id=="free":
			black_with_old=true
		if g.fade_alpha<0.05 and g.positions.id=="oral":
			clear_with_new=true
	print("fade oral max_alpha ",snapped(max_alpha,0.01)," id ",g.positions.id)
	check(max_alpha>=0.99,"fade escurece ate o preto (>=0,99)")
	check(black_with_old,"tela preta com a pose antiga ainda ativa")
	check(clear_with_new,"tela clara com a pose nova aplicada")
	check(g.positions.id=="oral","pose nova aplicada apos o fade")
	# Segundo pedido no meio do fade substitui a pendente: oral -> rear
	# pedido durante o escurecer, e a troca final tem de ser para rear
	# (oral nunca chega a ser aplicada de novo).
	g.select_position("oral")
	await occupy(10)
	g.select_position("rear")
	var saw_oral:=false
	var black_with_oral:=false
	var clear_with_rear:=false
	for i in 150:
		await physics_frame
		if g.positions.id=="oral":
			saw_oral=true
		if g.fade_alpha>=0.99 and g.positions.id=="oral":
			black_with_oral=true
		if g.fade_alpha<0.05 and g.positions.id=="rear":
			clear_with_rear=true
	print("fade rear id ",g.positions.id," viu oral no meio: ",saw_oral)
	check(g.positions.id=="rear","segundo pedido substitui a pendente (rear)")
	check(clear_with_rear,"tela clara com rear apos o segundo fade")
	# Segundo pedido NA FASE 2 (no preto, com a primeira pendente ja
	# aplicada): o pedido nao pode se perder — a fase 2 so troca se
	# `_fade_switched` for false, e ele ja esta true para a primeira
	# pendente. Regressao S25: sem o reinicio da fase 1, a troca para
	# chair sumia e a suite postural media a pose antiga (rear).
	g.select_position("oral")
	var in_phase2:=false
	for i in 80:
		await physics_frame
		if g._fade_phase==2 and g.positions.id=="oral":
			in_phase2=true
			break
	check(in_phase2,"fade chegou a fase 2 com oral aplicada")
	g.select_position("chair")
	var clear_with_chair:=false
	for i in 200:
		await physics_frame
		if g.fade_alpha<0.05 and g.positions.id=="chair":
			clear_with_chair=true
	print("fade chair id ",g.positions.id)
	check(g.positions.id=="chair","pedido na fase 2 nao se perde (chair)")
	check(clear_with_chair,"tela clara com chair apos o fade da fase 2")
	# Voltar para free tambem passa pelo fade.
	g.select_position("free")
	var black_with_chair:=false
	var clear_with_free:=false
	for i in 150:
		await physics_frame
		if g.fade_alpha>=0.99 and g.positions.id=="chair":
			black_with_chair=true
		if g.fade_alpha<0.05 and g.positions.id=="free":
			clear_with_free=true
	check(black_with_chair,"volta para free escurece com chair ainda ativa")
	check(clear_with_free,"volta para free clareia com free ativa")
	check(g.positions.id=="free","free aplicada apos o fade")
	g.queue_free()
	await occupy(30)
	for suffix in ["-poses.cfg","-muscles.cfg"]:
		DirAccess.remove_absolute(test_path+suffix)
	DirAccess.remove_absolute("user://gameplay_ui.cfg")
	print("RESULT failures=",failures)
	quit(1 if failures>0 else 0)
