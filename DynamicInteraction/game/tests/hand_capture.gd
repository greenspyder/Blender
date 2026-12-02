extends SceneTree
## Grava a pose local das mãos. Não depende de tela.

func _initialize()->void:
	var folder:String=OS.get_cmdline_user_args()[0] if OS.get_cmdline_user_args().size()>0 else "/tmp/rose-hands"
	DirAccess.make_dir_recursive_absolute(folder)
	var hands=load("res://gameplay/procedural_hands.gd").new()
	var lines:=PackedStringArray()
	var open_hand=hands.make_hand()
	var shut_hand=hands.make_hand()
	hands.pose(open_hand,.08,1.,1.)
	hands.pose(shut_hand,.92,.35,1.)
	chain(lines,"open",open_hand,Vector3(-.08,0,0),Basis.IDENTITY,"")
	chain(lines,"shut",shut_hand,Vector3(.08,0,0),Basis.IDENTITY,"")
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

func chain(lines:PackedStringArray,label:String,node:Node,origin:Vector3,basis:Basis,path:String)->void:
	var next_origin:=origin
	var next_basis:=basis
	var next_path:=path
	if node is Node3D:
		var body:=node as Node3D
		next_basis=basis*body.transform.basis
		next_origin=origin+basis*body.position
		next_path=path+"/"+str(body.name)
		if node is MeshInstance3D:
			lines.append("%s %s %.4f %.4f %.4f"%[label,next_path,next_origin.x,next_origin.y,next_origin.z])
	for child in node.get_children():
		chain(lines,label,child,next_origin,next_basis,next_path)
