extends SceneTree
## Agachar conserva o plano e a visão.

func _initialize()->void:
	var failures:PackedStringArray=[]
	var player=load("res://gameplay/player_controller.gd").new()
	player.adopt(1.84)
	expect(failures,player.at_top() and not player.at_bottom(),"em pé o levantar fica indisponível")
	player.lift=-1.
	expect(failures,player.adjust_height(.35),"agachar responde")
	var mid:float=player.height
	expect(failures,mid<1.84-.2 and mid>player.crouch_height,"altura intermediária")
	player.lift=0.
	player.adjust_height(1.)
	expect(failures,is_equal_approx(player.height,mid),"soltar conserva a altura")
	var parked:Vector3=player.position
	player.step(null,1,Vector2(0,1),0.,.4)
	expect(failures,is_equal_approx(player.position.y,parked.y),"andar não levanta")
	player.lift=-1.
	for i in 30:player.adjust_height(.1)
	expect(failures,player.at_bottom() and not player.at_top(),"agachado o descer fica indisponível")
	player.lift=1.
	for i in 30:player.adjust_height(.1)
	expect(failures,player.at_top(),"voltar a ficar em pé")
	expect(failures,player.ground_y(null,1,Vector3.ZERO)==0.,"sem chão a referência é zero")
	call_deferred("_view",failures)

func _view(failures:PackedStringArray)->void:
	var viewport:=SubViewport.new()
	viewport.size=Vector2i(400,700)
	root.add_child(viewport)
	var camera:=Camera3D.new()
	viewport.add_child(camera)
	camera.fov=32.
	camera.current=true
	camera.position=Vector3(0,1.8,0)
	var adult=load("res://gameplay/adult_interaction.gd").new()
	adult.camera=camera
	viewport.add_child(adult)
	adult._build_mesh()
	adult.global_transform=camera.global_transform
	var view:=Vector2(viewport.size)
	var tip:Vector2=camera.unproject_position(adult.tip.global_position)
	var base:Vector2=camera.unproject_position(adult.pivot.global_position)
	expect(failures,tip.y>12. and tip.y<view.y-12. and base.y>12. and base.y<view.y-12.,"fixo, a base e a ponta cabem na visão")
	expect(failures,absf(tip.y-base.y)>view.y*.05,"a visão normal mostra mais que uma fatia")
	var before:float=adult.pivot.global_position.y
	# S25 round 4: sem detach — a peça fica presa à câmera e não cai.
	expect(failures,not adult.has_method("detach"),"sem detach()")
	expect(failures,adult.pivot.global_position.y>=before-.01,"engajada, a peça não cai da visão")
	print("Altura do jogador · ",failures.size())
	for item in failures:print(" - ",item)
	quit(0 if failures.is_empty() else 1)

func expect(failures:PackedStringArray,ok:bool,label:String)->void:
	if not ok:failures.append(label)
