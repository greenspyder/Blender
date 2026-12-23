extends SceneTree
## S25 feedback item 3: no prone a cabeca deita no chao (V4) — virada de
## lado, com os bracos estendidos para a frente, ao lado da cabeca.
## Antes: cabeca_y 0,13-0,14 m pendurada, rosto visivel, bracos retos para
## baixo sob os ombros escorando o peito. Depois: cabeca_y ~0,128 m,
## rosto de lado (rosto_up ~0,08), maos 30 cm em direcao a cabeca, no
## chao. A cabeca ficar a 2-3 cm do chao (e nao encostada) e o piso
## geometrico desta pose: o peito a 0,26 m (tronco -0,53, banda ate -0,55)
## + o pescoco pendurado; o peito na cama (V4) pediria tronco ~-0,77,
## fora da banda postural. A pose continua valida na suite postural.
const Game=preload("res://gameplay/main.tscn")
var failures:=0
func _initialize()->void:call_deferred("run")
func occupy(frames:int)->void:
	for i in frames:
		await physics_frame
func check(cond:bool,label:String)->void:
	if cond:
		print("PASS ",label)
	else:
		failures+=1
		print("FAIL ",label)
func knee_angle_deg(g,role:String)->float:
	var core=g.core
	var side:String=role.right(1)
	var thigh=core.bodies.get("thigh_"+side,null)
	var shin=core.bodies.get(role,null)
	if thigh==null or shin==null or not core.joints.has(role):
		return NAN
	var rel:Basis=(shin.global_basis*thigh.global_basis.inverse()).orthonormalized()
	var q:Quaternion=rel.get_rotation_quaternion()
	if q.w<0.:q=-q
	var v:=Vector3(q.x,q.y,q.z)
	if v.length()<0.000001:return 0.
	var ang:float=2.*atan2(v.length(),q.w)
	var joint=core.joints[role]
	if not joint.has_meta("axis_in_parent"):
		return rad_to_deg(ang)
	var meta_v:Vector3=joint.get_meta("axis_in_parent")
	var hinge_axis:Vector3=(thigh.global_basis*meta_v).normalized()
	return rad_to_deg(ang*signf(v.dot(hinge_axis)))
func run()->void:
	DirAccess.remove_absolute("user://gameplay_ui.cfg")
	var g=Game.instantiate()
	var test_path:="user://s25-prone-test-%d"%OS.get_process_id()
	g.pose_library=preload("res://rig/active/pose_library.gd").new(test_path+"-poses.cfg")
	g.customizations.path=test_path+"-muscles.cfg"
	g.preferences.clear()
	root.add_child(g)
	current_scene=g
	await occupy(200)
	if str(g.profile.character_id)!="buburosto":
		check(g.select_character("buburosto"),"entra na BUBUROSTO")
		await occupy(30)
		g=current_scene
		await occupy(200)
	check(g!=null and str(g.profile.character_id)=="buburosto","a suite roda na BUBUROSTO, nunca silenciosamente em outra")
	if g==null or str(g.profile.character_id)!="buburosto":
		print("RESULT failures=",failures)
		quit(1)
		return
	g.select_position("prone")
	var win:Array=[]
	for i in 1800:
		await physics_frame
		win.append(g.core.bodies.pelvis.global_position)
		if win.size()>120:win.remove_at(0)
		if win.size()==120:
			var lo:=Vector3(1e9,1e9,1e9)
			var hi:=Vector3(-1e9,-1e9,-1e9)
			for v in win:
				lo=Vector3(minf(lo.x,v.x),minf(lo.y,v.y),minf(lo.z,v.z))
				hi=Vector3(maxf(hi.x,v.x),maxf(hi.y,v.y),maxf(hi.z,v.z))
			if hi.y-lo.y<0.004 and Vector2(hi.x-lo.x,hi.z-lo.z).length()<0.010:
				break
	await occupy(120)
	var core:Node=g.core
	var pel:Vector3=core.bodies.pelvis.global_position
	var chest:Vector3=core.bodies.chest.global_position
	var head:Vector3=core.bodies.head.global_position
	var trunk:float=(chest-pel).normalized().dot(Vector3.UP)
	var chest_up:float=core.bodies.chest.global_basis.y.dot(Vector3.UP)
	var feet:=0
	var hands:=0
	var seat:=false
	for role in core.active_support:
		var body=core.bodies[role]
		var nm:=str(role)
		if nm.begins_with("thigh") and body.support_body==g.seat:seat=true
		if nm.begins_with("foot"):feet+=1
		if nm.begins_with("palm") or nm.begins_with("fore"):hands+=1
	var kl:=knee_angle_deg(g,"shin_l")
	var kr:=knee_angle_deg(g,"shin_r")
	var knee_y:float=minf(core.bodies.shin_l.global_position.y,core.bodies.shin_r.global_position.y)
	var ok:bool=(not seat and g.composer.base==8 and pel.y>0.38 and pel.y<0.52 and trunk>-0.55 and trunk<-0.10 and chest_up<-0.40 and feet>=1 and hands>=1 and kl>85. and kl<120. and kr>85. and kr<120. and knee_y<0.20)
	var cb:Basis=core.bodies.chest.global_basis.orthonormalized()
	var hl:Vector3=core.bodies.palm_l.global_position
	var hr:Vector3=core.bodies.palm_r.global_position
	var ol:Vector3=cb.inverse()*(hl-chest)
	var orr:Vector3=cb.inverse()*(hr-chest)
	var face_up:float=core.bodies.head.global_basis.z.dot(Vector3.UP)
	print("prone cabeca_y ",snapped(head.y,0.001)," rosto_up ",snapped(face_up,0.01)," maos cima ",snapped(ol.y*1000.0,1.0),"/",snapped(orr.y*1000.0,1.0)," maos_y ",snapped(hl.y,0.01),"/",snapped(hr.y,0.01)," tronco ",snapped(trunk,0.01)," pose_ok ",ok)
	check(head.y<=0.15,"prone cabeca perto do chao (cabeca_y <= 0,15 m)")
	check(face_up<0.30,"prone rosto virado de lado, nao visivel de frente (rosto_up < 0,30)")
	check(ol.y>0.20 and orr.y>0.20,"prone bracos estendidos para a frente, ao lado da cabeca (maos > 200 mm em direcao a cabeca)")
	check(hl.y<0.05 and hr.y<0.05,"prone maos no chao (y < 0,05 m)")
	check(ok,"prone continua valido na suite postural")
	g.queue_free()
	await occupy(30)
	for suffix in ["-poses.cfg","-muscles.cfg"]:
		DirAccess.remove_absolute(test_path+suffix)
	DirAccess.remove_absolute("user://gameplay_ui.cfg")
	print("RESULT failures=",failures)
	quit(1 if failures>0 else 0)
