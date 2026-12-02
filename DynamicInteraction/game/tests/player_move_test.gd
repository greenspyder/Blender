extends SceneTree
## Direção, aceleração e parada do deslocamento. Não usa o corpo.

func _initialize()->void:
	var failures:PackedStringArray=[]
	var player=load("res://gameplay/player_controller.gd").new()
	var ahead:Vector3=player.planar(0.,Vector2(0.,1.))
	expect(failures,is_equal_approx(ahead.x,0.) and is_equal_approx(ahead.z,-1.),"frente segue o olhar da câmera")
	var side:Vector3=player.planar(0.,Vector2(1.,0.))
	expect(failures,is_equal_approx(side.x,1.) and is_equal_approx(side.z,0.),"lateral à direita")
	var turned:Vector3=player.planar(90.,Vector2(0.,1.))
	expect(failures,is_equal_approx(turned.x,-1.) and is_equal_approx(turned.z,0.),"frente acompanha a guinada")
	var half:Vector3=player.planar(0.,Vector2(0.,0.5))
	expect(failures,is_equal_approx(half.length(),0.5),"intensidade do joystick")
	expect(failures,player.step(null,1,Vector2(0.,1.),0.,0.4),"arranca com aceleração")
	expect(failures,player.velocity.length()>1. and player.velocity.length()<player.max_speed+0.001,"não ultrapassa a velocidade")
	player.step(null,1,Vector2.ZERO,0.,2.)
	expect(failures,player.velocity.length()<0.001,"desacelera até parar")
	var stayed:Vector3=player.position
	expect(failures,not player.step(null,1,Vector2.ZERO,0.,0.05),"parado não reescreve o enquadramento")
	expect(failures,player.position.is_equal_approx(stayed),"posição estável sem comando")
	print("Movimento do jogador · ",failures.size())
	for item in failures:print(" - ",item)
	quit(0 if failures.is_empty() else 1)

func expect(failures:PackedStringArray,ok:bool,label:String)->void:
	if not ok:failures.append(label)
