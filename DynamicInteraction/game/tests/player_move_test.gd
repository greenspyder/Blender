extends SceneTree
## A lateral acelera no chão. Aproximar muda a distância, não a altura.

func _initialize()->void:
	var failures:PackedStringArray=[]
	var player=load("res://gameplay/player_controller.gd").new()
	player.position=Vector3(0,1.04,0)
	var height:float=player.position.y
	var span:float=player.distance
	expect(failures,player.step(null,1,Vector2(0,1),26.,0.5),"aproximar responde")
	expect(failures,player.distance<span-0.3,"a distância diminui")
	expect(failures,is_equal_approx(player.position.y,height) and is_equal_approx(player.position.x,0.),"não sobe nem desvia")
	player.step(null,1,Vector2.ZERO,26.,2.)
	expect(failures,absf(player.approach)<0.001,"a aproximação freia")
	player.slide=0.
	player.position=Vector3(0,height,0)
	expect(failures,player.step(null,1,Vector2(1,0),0.,0.45),"a lateral arranca")
	expect(failures,player.position.x>0.3 and is_equal_approx(player.position.y,height),"a lateral preserva a altura")
	player.step(null,1,Vector2.ZERO,0.,2.)
	var stayed:Vector3=player.position
	var stayed_span:float=player.distance
	expect(failures,not player.step(null,1,Vector2.ZERO,0.,0.05),"parado não reescreve")
	expect(failures,player.position.is_equal_approx(stayed) and is_equal_approx(player.distance,stayed_span),"estado estável")
	print("Movimento do jogador · ",failures.size())
	for item in failures:print(" - ",item)
	quit(0 if failures.is_empty() else 1)

func expect(failures:PackedStringArray,ok:bool,label:String)->void:
	if not ok:failures.append(label)
