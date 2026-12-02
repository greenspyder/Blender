extends SceneTree
## Contratos da 1.3.6 que não dependem do corpo físico.

func _initialize()->void:
	var failures:PackedStringArray=[]
	var input=load("res://gameplay/input_contract.gd").new()
	var touch:=InputEventScreenTouch.new()
	touch.pressed=true
	touch.index=3
	touch.position=Vector2(12,40)
	var began:Dictionary=input.translate(touch)
	expect(failures,began.phase=="begin" and began.id==3 and began.device=="touch","toque vira contrato")
	touch.pressed=false
	touch.canceled=true
	var ended:Dictionary=input.translate(touch)
	expect(failures,ended.phase=="end" and ended.canceled,"cancelamento de toque")
	var wheel:=InputEventMouseButton.new()
	wheel.button_index=MOUSE_BUTTON_WHEEL_UP
	wheel.pressed=true
	expect(failures,input.translate(wheel).phase=="wheel","roda do mouse")
	var rig=load("res://gameplay/camera_rig.gd").new()
	var center:=Vector3(0,1.0,0)
	var crowded:Vector3=rig.separate(center+Vector3(0.1,0,0),center,0.48)
	expect(failures,crowded.distance_to(center)>=0.479,"câmera não entra no volume")
	var far:Vector3=rig.separate(center+Vector3(0,0,2),center,0.48)
	expect(failures,is_equal_approx(far.z,2.),"afastamento válido preservado")
	rig.set_mode(rig.FIRST)
	expect(failures,rig.mode==rig.ORBITAL and not rig.first(),"primeira pessoa fora da perspectiva do jogador")
	rig.toggle()
	expect(failures,rig.mode==rig.ORBITAL,"alternância não reabre a primeira pessoa")
	var intent=load("res://gameplay/behavioral_intent.gd").new()
	var blocked:Dictionary=intent.evaluate({"role":"head","supports":0,"recovering":true,"falling":true})
	var allowed:Dictionary=intent.evaluate({"role":"chest","supports":2,"recovering":false,"falling":false})
	expect(failures,blocked.refuse and not allowed.refuse,"recusa não depende de força")
	var platform=load("res://gameplay/platform_profile.gd")
	var phone:Dictionary=platform.recommend("Android")
	var desk:Dictionary=platform.recommend("Linux")
	expect(failures,phone.graphics==0 and phone.physics==0 and desk.graphics==1,"perfis sem bifurcação")
	var kinds=load("res://gameplay/gesture_kind.gd").new()
	expect(failures,kinds.classify(false,1,4.)==kinds.CAMERA,"gesto de câmera")
	expect(failures,kinds.classify(false,2,20.)==kinds.PINCH,"gesto de pinça")
	expect(failures,kinds.classify(true,1,4.)==kinds.PRESS and kinds.classify(true,1,30.)==kinds.DRAG,"toque curto e arraste")
	for path in ["res://gameplay/gameplay.gd","res://gameplay/procedural_hands.gd","res://gameplay/gesture_kind.gd","res://gameplay/gameplay_ui_controller.gd","res://gameplay/ui/player_options.gd","res://gameplay/camera_rig.gd"]:
		var script=load(path)
		expect(failures,script!=null,"script "+path)
	print("Contratos imersivos · ",failures.size())
	for item in failures:print(" - ",item)
	quit(0 if failures.is_empty() else 1)

func expect(failures:PackedStringArray,ok:bool,label:String)->void:
	if not ok:failures.append(label)
