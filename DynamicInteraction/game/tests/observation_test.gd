extends SceneTree
## Soltar o olhar não interrompe a ação nem a estação.
var framing
var player
var positions
var composer
var core=null

func _initialize()->void:
	var failures:PackedStringArray=[]
	framing=load("res://gameplay/camera_overlay.gd").new()
	var game_script=load("res://gameplay/gameplay.gd")
	expect(failures,game_script!=null,"a cena de jogo continua compilando")
	player=load("res://gameplay/player_controller.gd").new()
	positions=load("res://gameplay/sex_positions.gd").new()
	composer=load("res://gameplay/action_composer.gd").new()
	player.adopt(1.7)
	var obs=load("res://gameplay/observation.gd").new()
	expect(failures,composer.enable("squat",true),"agachar autônomo entra")
	composer.actions.squat.phase=1.2
	var home:Vector3=framing.eye
	expect(failures,obs.release(self),"soltar o olhar livre")
	expect(failures,obs.detached and framing.view_free,"a câmera fica solta")
	expect(failures,is_equal_approx(composer.actions.squat.phase,1.2) and composer.actions.squat.enabled,"a ação não foi interrompida")
	framing.eye+=Vector3(1.4,0.,.6)
	expect(failures,obs.restore(self),"voltar é diferente de interromper")
	for i in 40:obs.step(self,.05)
	expect(failures,not obs.detached and not framing.view_free,"o retorno termina")
	expect(failures,framing.eye.distance_to(home)<.05,"o quadro livre volta")
	expect(failures,composer.actions.squat.enabled and is_equal_approx(composer.actions.squat.phase,1.2),"a fase do agachar permanece")
	positions.id="oral"
	framing.station=true
	framing.station_gap=.022
	framing.station_eye=Vector3(0.,1.2,.4)
	framing.station_look=Vector3(0.,1.0,0.)
	expect(failures,obs.release(self),"soltar durante a estação")
	expect(failures,positions.id=="oral" and framing.station and is_equal_approx(framing.station_gap,.022),"a estação e o vão continuam")
	expect(failures,framing.view_free,"o olhar saiu sem apagar a estação")
	framing.eye=Vector3(3.,1.2,2.)
	expect(failures,obs.restore(self) and not framing.view_free and positions.id=="oral","voltar à estação não troca a posição")
	framing.view_free=false
	framing.station_yaw=0.
	var yaw_before:float=framing.yaw
	framing.aim_view(Vector2(80.,0.))
	expect(failures,absf(framing.station_yaw)>.01 and is_equal_approx(framing.yaw,yaw_before),"presa, a mira não gira o passeio")
	var stand0:float=player.stand_height
	var orbit_yaw:float=framing.yaw
	var orbit_eye:Vector3=framing.eye
	for cycle in 20:
		expect(failures,obs.release(self),"ciclo %d solta"%cycle)
		framing.eye+=Vector3(.35,.55,-.25)
		framing.yaw+=28.
		player.position=framing.eye
		player.height=framing.eye.y
		expect(failures,obs.restore(self),"ciclo %d volta"%cycle)
		expect(failures,is_equal_approx(player.stand_height,stand0),"ciclo %d não sobe a altura em pé"%cycle)
		expect(failures,is_equal_approx(framing.yaw,orbit_yaw),"ciclo %d devolve o yaw"%cycle)
		expect(failures,not obs.detached and not framing.view_free,"ciclo %d fecha o passeio"%cycle)
	framing.station=false
	positions.id="free"
	obs.bind(self)
	framing.eye=orbit_eye
	framing.yaw=orbit_yaw
	for cycle in 20:
		var before:Vector3=framing.eye
		var before_yaw:float=framing.yaw
		expect(failures,obs.release(self),"livre %d solta"%cycle)
		framing.eye+=Vector3(.2,.4,.15)
		framing.yaw-=22.
		player.height=3.4
		expect(failures,obs.restore(self),"livre %d volta"%cycle)
		for _i in 40:obs.step(self,.05)
		expect(failures,not obs.detached and framing.eye.distance_to(before)<.05,"livre %d volta ao quadro"%cycle)
		expect(failures,absf(wrapf(framing.yaw-before_yaw,-180.,180.))<1.,"livre %d devolve o giro"%cycle)
		expect(failures,is_equal_approx(player.stand_height,stand0),"livre %d conserva a altura"%cycle)
	print("Observação · ",failures.size())
	for item in failures:print(" - ",item)
	quit(0 if failures.is_empty() else 1)

func expect(failures:PackedStringArray,ok:bool,label:String)->void:
	if not ok:failures.append(label)
