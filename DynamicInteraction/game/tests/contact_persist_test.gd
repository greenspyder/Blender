extends SceneTree
## Aproxima de verdade e não troca a identidade de um contato.

func _initialize()->void:
	var failures:PackedStringArray=[]
	var framing=load("res://gameplay/camera_overlay.gd").new()
	var player=load("res://gameplay/player_controller.gd").new()
	player.position=Vector3(framing.target)
	player.distance=framing.distance
	var reference:Vector3=framing.target
	var far_eye:Vector3=framing.eye_position()
	var far_span:float=far_eye.distance_to(reference)
	var size_before:float=framing.zoom
	var yaw_before:float=framing.yaw
	var pitch_before:float=framing.pitch
	player.step(null,1,player.from_screen(Vector2(0,-1),1),framing.yaw,0.8)
	framing.distance=player.distance
	var near_eye:Vector3=framing.eye_position()
	expect(failures,near_eye.distance_to(reference)<far_span-0.5,"para cima aproxima a câmera do alvo")
	expect(failures,player.position.is_equal_approx(Vector3(reference.x,player.position.y,reference.z)),"aproximar não empurra o pivô")
	expect(failures,is_equal_approx(framing.target.y,reference.y),"a altura do alvo permanece")
	expect(failures,is_equal_approx(framing.zoom,size_before) and is_equal_approx(framing.yaw,yaw_before) and is_equal_approx(framing.pitch,pitch_before),"não usa zoom nem gira a câmera")
	expect(failures,framing.target.is_equal_approx(reference),"o alvo não escorrega na tela")
	player.approach=0.
	player.distance=4.6
	framing.distance=4.6
	player.step(null,1,player.from_screen(Vector2(0,1),1),framing.yaw,0.8)
	framing.distance=player.distance
	expect(failures,framing.eye_position().distance_to(reference)>far_span+0.5,"para baixo afasta")
	player.slide=0.
	player.approach=0.
	player.position=Vector3(reference)
	player.step(null,1,player.from_screen(Vector2(1,0),1),0.,0.7)
	expect(failures,player.position.x>0.4 and is_equal_approx(player.position.y,reference.y),"a lateral não muda a altura")
	var lock=load("res://gameplay/contact_persist.gd").new()
	var left:int=lock.claim(4,-1)
	var right:int=lock.claim(9,-1)
	expect(failures,left==0 and right==1,"contatos simultâneos recebem E e D")
	expect(failures,lock.claim(4,1)==0,"mexer o contato não troca a identidade")
	lock.release_contact(4)
	expect(failures,lock.identity_of(9)==1 and lock.identity_of(4)<0,"soltar E preserva D")
	var again:int=lock.claim(4,1)
	expect(failures,again==0,"a vaga livre continua sendo E, não a posição")
	print("Identidade e aproximação · ",failures.size())
	for item in failures:print(" - ",item)
	quit(0 if failures.is_empty() else 1)

func expect(failures:PackedStringArray,ok:bool,label:String)->void:
	if not ok:failures.append(label)
