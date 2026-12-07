extends SceneTree
## Grava a pose local das mãos. Não depende de tela.
## Round 3: a mão procedural foi descartada — captura a malha do
## Sketchfab (posições dos ossos dos dedos), não mais os segmentos
## geométricos. O deslocamento em x separa as duas mãos no arquivo.

func _initialize()->void:
	var folder:String=OS.get_cmdline_user_args()[0] if OS.get_cmdline_user_args().size()>0 else "/tmp/rose-hands"
	DirAccess.make_dir_recursive_absolute(folder)
	var hands=load("res://gameplay/procedural_hands.gd").new()
	var lines:=PackedStringArray()
	var open_hand=hands.make_sketchfab_hand("l")
	var shut_hand=hands.make_sketchfab_hand("l")
	hands.pose(open_hand,.08,1.,1.)
	hands.pose(shut_hand,.92,.35,1.)
	bones(lines,"open",open_hand,Vector3(-.08,0,0))
	bones(lines,"shut",shut_hand,Vector3(.08,0,0))
	FileAccess.open(folder.path_join("hand_points.txt"),FileAccess.WRITE).store_string("\n".join(lines))
	var hold=load("res://rig/active/postural_hold.gd").new()
	var curve:=PackedStringArray()
	for i in 80:
		var gap:=Vector3(0,.8,0) if i<40 else Vector3.ZERO
		var pull:Vector3=hold.effort("head",gap,Vector3.ZERO,8.,.05)
		curve.append("%.3f %.4f %.3f"%[float(i)*.05,pull.length(),float(hold.tone["head"])])
	FileAccess.open(folder.path_join("neck_tone.txt"),FileAccess.WRITE).store_string("\n".join(curve))
	print("pontos ",lines.size()," tom ",curve.size())
	quit(0)

func bones(lines:PackedStringArray,label:String,hand:Node3D,offset:Vector3)->void:
	var sk:Skeleton3D=hand.get_meta("skeleton")
	for id in sk.get_bone_count():
		var p:Vector3=sk.get_bone_global_pose(id).origin+offset
		lines.append("%s %s %.4f %.4f %.4f"%[label,sk.get_bone_name(id),p.x,p.y,p.z])
