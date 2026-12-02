extends SceneTree
## Tom do pescoço e articulação das mãos, sem o corpo inteiro.

func _initialize()->void:
	var failures:PackedStringArray=[]
	var hold=load("res://rig/active/postural_hold.gd").new()
	var quiet:Vector3=hold.effort("head",Vector3(0,.05,0),Vector3.ZERO,8.,1.)
	expect(failures,quiet.length()<0.05,"erro pequeno não enrijece")
	var first:Vector3=hold.effort("head",Vector3(0,.8,0),Vector3.ZERO,8.,0.05)
	expect(failures,first.length()>0.05 and first.length()<8.*.48,"a primeira correção não estala")
	for i in 40:hold.effort("head",Vector3(0,.8,0),Vector3.ZERO,8.,0.05)
	var held:float=hold.effort("head",Vector3(0,.8,0),Vector3.ZERO,8.,0.05).length()
	expect(failures,held>first.length() and held<=8.*.48+0.001,"o tom sobe e respeita o limite")
	var chest:float=hold.effort("chest",Vector3(0,.8,0),Vector3.ZERO,8.,0.05).length()
	expect(failures,chest<held,"o tronco corrige menos que a cabeça")
	for i in 40:hold.effort("head",Vector3.ZERO,Vector3.ZERO,8.,0.05)
	expect(failures,hold.tone["head"]<0.15,"a recuperação afrouxa")
	expect(failures,hold.air_share("head")>0.4,"sem chão o pescoço não desliga")
	var hands=load("res://gameplay/procedural_hands.gd").new()
	root.add_child(hands)
	var hand=hands.make_hand()
	root.add_child(hand)
	hands.pose(hand,0.05,1.,1.)
	var open_index:float=hand.get_node("finger1").rotation.x
	var open_pinky:float=hand.get_node("finger3").rotation.x
	hands.pose(hand,1.,0.3,1.)
	var shut_index:float=hand.get_node("finger1").rotation.x
	var shut_middle:float=hand.get_node("finger1/middle").rotation.x
	var shut_pinky:float=hand.get_node("finger3").rotation.x
	expect(failures,shut_index<open_index-0.4,"fecha o indicador")
	expect(failures,absf(shut_index-shut_pinky)>0.02,"os dedos não dobram iguais")
	expect(failures,shut_middle<deg_to_rad(-40.),"a falange do meio articula")
	expect(failures,shut_index>deg_to_rad(-95.) and shut_middle>deg_to_rad(-95.),"não passa do limite")
	hands.pose(hand,0.2,1.,1.)
	var wide:float=absf(hand.get_node("finger0").rotation.y-hand.get_node("finger3").rotation.y)
	hands.pose(hand,0.2,0.3,1.)
	var narrow:float=absf(hand.get_node("finger0").rotation.y-hand.get_node("finger3").rotation.y)
	expect(failures,wide>narrow+0.05,"a abertura segue o tamanho")
	expect(failures,hand.get_node_or_null("finger1")!=null and not hand.has_meta("contact_id"),"a malha não guarda o contato")
	print("Resposta adaptativa · ",failures.size())
	for item in failures:print(" - ",item)
	quit(0 if failures.is_empty() else 1)

func expect(failures:PackedStringArray,ok:bool,label:String)->void:
	if not ok:failures.append(label)
