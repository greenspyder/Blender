extends SceneTree
## Tom do pescoço, sem o corpo inteiro.
## Round 3: a metade de articulacao das maos foi removida com a mao
## procedural — ela exercitava o `pose()` da mao geometrica
## (dedos de CapsuleMesh, `spread`, limites de junta), mecanismo
## descartado por decisao do dono. O curl da malha Sketchfab (o unico
## `pose()` que resta) e coberto por s25_partner_hands_test (c).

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
	print("Resposta adaptativa · ",failures.size())
	for item in failures:print(" - ",item)
	quit(0 if failures.is_empty() else 1)

func expect(failures:PackedStringArray,ok:bool,label:String)->void:
	if not ok:failures.append(label)
