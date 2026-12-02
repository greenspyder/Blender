extends SceneTree
## E e D são independentes. O avanço do stick muda o mundo, não a altura.

func _initialize()->void:
	var failures:PackedStringArray=[]
	var lock=load("res://gameplay/contact_persist.gd").new()
	expect(failures,lock.toggle(0) and not lock.armed[1],"E fecha sem prender D")
	expect(failures,lock.retain(0,true) and not lock.retain(1,true),"só o lado armado segura")
	expect(failures,lock.toggle(1) and lock.armed[0],"D não abre o E")
	expect(failures,not lock.retain(0,false),"toque cancelado não fica preso")
	expect(failures,not lock.toggle(0) and lock.armed[1],"soltar E preserva D")
	lock.disarm()
	expect(failures,not lock.armed[0] and not lock.armed[1],"interrupção solta os dois")
	var player=load("res://gameplay/player_controller.gd").new()
	player.position=Vector3(0,1.4,0)
	var moved:bool=player.step(null,1,player.from_screen(Vector2(0,-1),1),35.,0.6)
	var delta:Vector3=player.position-Vector3(0,1.4,0)
	var yaw:=deg_to_rad(35.)
	var depth:=Vector3(-sin(yaw),0,-cos(yaw))
	expect(failures,moved and delta.length()>0.4,"para cima avança no mundo")
	expect(failures,is_equal_approx(player.position.y,1.4),"a altura não muda")
	expect(failures,delta.normalized().dot(depth)>0.99,"o avanço segue a guinada, não a tela")
	player.position=Vector3.ZERO
	player.velocity=Vector3.ZERO
	player.step(null,1,player.from_screen(Vector2(0,1),1),35.,0.6)
	var back:Vector3=player.position
	expect(failures,back.normalized().dot(depth)<-0.99,"para baixo recua")
	player.position=Vector3.ZERO
	player.velocity=Vector3.ZERO
	player.step(null,1,player.from_screen(Vector2(1,0),1),0.,0.6)
	expect(failures,player.position.x>0.4 and is_equal_approx(player.position.z,0.),"a lateral não vira profundidade")
	print("Refino de movimento e contato · ",failures.size())
	for item in failures:print(" - ",item)
	quit(0 if failures.is_empty() else 1)

func expect(failures:PackedStringArray,ok:bool,label:String)->void:
	if not ok:failures.append(label)
