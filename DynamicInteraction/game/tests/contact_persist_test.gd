extends SceneTree
## O cadeado decide se o contato solto continua. Não usa o corpo.

func _initialize()->void:
	var failures:PackedStringArray=[]
	var lock=load("res://gameplay/contact_persist.gd").new()
	expect(failures,not lock.retain(true),"aberto solta o contato")
	expect(failures,lock.toggle(),"primeiro toque fecha")
	expect(failures,lock.retain(true),"fechado segura o contato")
	expect(failures,not lock.retain(false),"toque cancelado não fica preso")
	expect(failures,not lock.toggle(),"novo toque abre e libera")
	expect(failures,not lock.armed,"liberado volta ao gesto comum")
	lock.toggle()
	lock.disarm()
	expect(failures,not lock.armed,"troca de personagem desarma")
	var player=load("res://gameplay/player_controller.gd").new()
	var up:Vector2=player.from_screen(Vector2(0,-1),1)
	var forward:Vector3=player.planar(0,Vector2(0,1))
	var stick:Vector3=player.planar(0,up)
	expect(failures,is_equal_approx(up.x,0.) and up.y>0.9,"joystick para cima avança")
	expect(failures,stick.dot(forward)>0.99,"o avanço acompanha o W")
	var down:Vector2=player.from_screen(Vector2(0,1),1)
	expect(failures,down.y<-0.9,"joystick para baixo recua")
	var right:Vector2=player.from_screen(Vector2(1,0),1)
	expect(failures,is_equal_approx(right.x,1.) and is_equal_approx(right.y,0.),"horizontal preservado")
	print("Contato persistente · ",failures.size())
	for item in failures:print(" - ",item)
	quit(0 if failures.is_empty() else 1)

func expect(failures:PackedStringArray,ok:bool,label:String)->void:
	if not ok:failures.append(label)
