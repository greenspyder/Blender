extends SceneTree
## A vitalidade da BUBUROSTO vive no repouso e sai numa posição ou no contato.
var failures:PackedStringArray=[]

func _initialize()->void:
	var model:Node=load("res://assets/buburosto.glb").instantiate()
	root.add_child(model)
	var sk:=model.find_child("Skeleton3D",true,false) as Skeleton3D
	var face:=model.find_child("Rosto",true,false) as MeshInstance3D
	var smile:=face.find_blend_shape_by_name("Mouth_Smile01")
	var life=load("res://gameplay/buburosto_vitality.gd").new()
	var game:=_game(sk,"buburosto")
	expect(life.resting(game),"repouso livre é vida")
	life.step(game,.4)
	var posed:float=face.get_blend_shape_value(smile)
	expect(posed>.12 and posed<.5,"o sorriso de repouso fica entre 0,12 e 0,5: %.3f"%posed)
	var left:=sk.find_bone("EyeBone_L_A01")
	expect(not sk.get_bone_pose_rotation(left).is_equal_approx(life.eye_rest["EyeBone_L_A01"]),"o olhar sai do repouso")
	expect(game.core.grips.size()==1 and game.core.grips[0]=="pelvis","o corpo pede grip na pelve")
	game.positions.id="oral"
	game.core.grips.clear()
	face.set_blend_shape_value(smile,.73)
	life.step(game,.4)
	expect(is_equal_approx(face.get_blend_shape_value(smile),.73),"a posição não apaga o sorriso adulto")
	expect(sk.get_bone_pose_rotation(left).is_equal_approx(life.eye_rest["EyeBone_L_A01"]),"o olhar volta no oral")
	expect(game.core.grips.is_empty(),"a pelve não recebe grip numa posição")
	game.positions.id="free"
	game.adult.contact="oral"
	face.set_blend_shape_value(smile,.41)
	life.step(game,.2)
	expect(is_equal_approx(face.get_blend_shape_value(smile),.41),"contato oral conserva a expressão")
	game.adult.contact=""
	game.profile=game.profile.duplicate()
	game.profile.character_id="rose"
	face.set_blend_shape_value(smile,.33)
	life.step(game,.2)
	expect(is_equal_approx(face.get_blend_shape_value(smile),.33),"Rosé não recebe a vitalidade")
	expect(load("res://gameplay/gameplay.gd")!=null,"a cena de jogo continua compilando")
	print("Vitalidade · ",failures.size())
	for item in failures:print(" - ",item)
	quit(0 if failures.is_empty() else 1)

func _game(sk:Skeleton3D,who:String)->Node:
	var game:=Node.new()
	game.set_script(load("res://tests/vitality_stub.gd"))
	root.add_child(game)
	game.profile=load("res://rig/buburosto.tres").duplicate()
	game.profile.character_id=who
	game.positions=load("res://gameplay/sex_positions.gd").new()
	game.adult=Node.new()
	game.adult.set_script(load("res://tests/vitality_stub.gd"))
	game.add_child(game.adult)
	game.sk=sk
	game.core=Node.new()
	game.core.set_script(load("res://tests/vitality_stub.gd"))
	game.add_child(game.core)
	game.core.bodies={"pelvis":true}
	game.core.ids={"pelvis":sk.find_bone("root_x")}
	game.core.leg=1.
	game.composer=load("res://gameplay/action_composer.gd").new()
	return game

func expect(ok:bool,label:String)->void:
	if not ok:failures.append(label)
