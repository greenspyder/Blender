extends SceneTree
## Affordances T1–T9. Headless não é aprovação no aparelho.
const Game=preload("res://gameplay/main.tscn")
var failures:=0
func _initialize()->void:call_deferred("run")
func occupy(frames:int)->void:
	for i in frames:await physics_frame
func check(cond:bool,label:String)->void:
	if cond:print("PASS ",label)
	else:
		failures+=1
		print("FAIL ",label)
func settle(g,pos:String)->void:
	g.select_position(pos)
	var win:Array=[]
	for i in 1800:
		await physics_frame
		if g.positions.id!=pos or g._fade_phase!=0:continue
		win.append(g.core.bodies.pelvis.global_position)
		if win.size()>120:win.remove_at(0)
		if win.size()==120:
			var lo:=Vector3(1e9,1e9,1e9)
			var hi:=Vector3(-1e9,-1e9,-1e9)
			for v in win:
				lo=Vector3(minf(lo.x,v.x),minf(lo.y,v.y),minf(lo.z,v.z))
				hi=Vector3(maxf(hi.x,v.x),maxf(hi.y,v.y),maxf(hi.z,v.z))
			if hi.y-lo.y<0.004 and Vector2(hi.x-lo.x,hi.z-lo.z).length()<0.010:break
	await occupy(30)
func bone_cloud(g)->PackedVector3Array:
	var sk:Skeleton3D=g.core.skin
	var pts:=PackedVector3Array()
	pts.resize(sk.get_bone_count())
	for i in sk.get_bone_count():
		pts[i]=sk.to_global(sk.get_bone_global_pose(i).origin)
	return pts
func run()->void:
	DirAccess.remove_absolute("user://gameplay_ui.cfg")
	var g=Game.instantiate()
	var test_path:="user://s25-affordance-%d"%OS.get_process_id()
	g.pose_library=preload("res://rig/active/pose_library.gd").new(test_path+"-poses.cfg")
	g.customizations.path=test_path+"-muscles.cfg"
	g.preferences.clear()
	root.add_child(g)
	current_scene=g
	await occupy(200)
	var ui=g.interface
	ui.layout()
	await occupy(5)
	# T1
	check(ui.eye!=null,"T1 olho existe")
	check(ui.eye.size.is_equal_approx(Vector2(44,44)),"T1 olho 44x44")
	check(ui.center.size.is_equal_approx(Vector2(44,44)),"T1 center 44x44")
	check(ui.eye.position.x>ui.center.position.x,"T1 olho à direita do center")
	check(is_equal_approx(ui.eye.position.x,ui.center.position.x+52.),"T1 vão de 8 px")
	check(is_equal_approx(ui.eye.position.y,ui.center.position.y),"T1 mesma altura")
	check(ui.eye.icon==preload("res://gameplay/ui/icons.gd").get_icon("eye_open"),"T1 glifo olho aberto")
	# T2
	check(ui.side_buttons.is_empty(),"T2 side_buttons vazio")
	check(not ui.has_method("add_side_button") and not ui.has_method("refresh_lock") and not ui.has_method("place_sides"),"T2 métodos E/D removidos")
	var letters:=0
	for child in ui.hud.get_children():
		if child is Button and str(child.text) in ["E","D"]:letters+=1
	check(letters==0,"T2 nenhum botão E/D")
	# T3 / T4 em chest_close
	await settle(g,"chest_close")
	ui.layout()
	await occupy(5)
	g.affordances.visible=false
	ui.sync_eye()
	await occupy(2)
	var hidden:=true
	for form_id in ui.affordance_buttons:
		if ui.affordance_buttons[form_id].visible:hidden=false
	check(hidden and not ui.affordance_line.shown,"T3 olho fechado esconde ícones e linha")
	var tip_px:Vector2=g.camera.unproject_position(g.adult.tip.global_position)
	var base_px:Vector2=g.camera.unproject_position(g.adult.pivot.global_position)
	var mid_px:Vector2=(tip_px+base_px)*.5
	check(g.adult.begin_penis_touch(7,mid_px),"T3 grab da peça ignora o olho")
	g.adult.end_touch(7)
	var breast_px:Vector2=g.camera.unproject_position(g.adult.anchor("breast_l"))
	check(g.adult.begin_touch(8,breast_px),"T3 grab do peito ignora o olho")
	g.adult.end_touch(8)
	g.affordances.visible=true
	ui.sync_eye()
	await occupy(3)
	var icons:Array=g.affordances.icons()
	print("chest icons ",icons)
	check(icons.has("F2") and icons.has("F4"),"T4 F2 e F4 visíveis")
	check(not icons.has("F3"),"T4 F3 não aparece no peito")
	g.affordances.select("F2")
	await occupy(2)
	check(not ui.affordance_buttons["F4"].visible,"T4 escolher F2 esconde F4")
	check(ui.affordance_line.shown,"T4 linha da F2 visível")
	check(ui.affordance_text.visible and ui.affordance_text.text.find("centro")>=0,"T4 instrução da F2")
	# T5 F1 em rear, F3 em oral
	await settle(g,"rear")
	check(g.affordances.active=="","T8 pré: troca para rear solta a forma")
	g.affordances.select("F1")
	await occupy(3)
	var hands:Array=g.hand_contacts()
	var sides:Array=[]
	var near:=true
	var count:=0
	for item in hands:
		if int(item.get("id",0))>=-61 and int(item.get("id",0))<=-60:
			count+=1
			sides.append(str(item.get("side","")))
			var part:="glute_l" if str(item.get("side",""))=="l" else "glute_r"
			if Vector3(item.point).distance_to(g.adult.anchor(part))>.02:near=false
	check(count==2 and sides.has("l") and sides.has("r") and near,"T5 F1 mãos nos dois lados do quadril")
	g.affordances.release()
	await settle(g,"oral")
	g.affordances.select("F3")
	await occupy(3)
	var head_hit:=false
	for item in g.hand_contacts():
		if int(item.get("id",0))==-60 and Vector3(item.point).distance_to(g.adult.anchor("oral"))<.03:head_hit=true
	check(head_hit,"T5 F3 mão na cabeça")
	# T6 soltar, trocar, arraste direto
	await settle(g,"rear")
	g.affordances.select("F1")
	await occupy(2)
	ui.affordance_release.pressed.emit()
	await occupy(2)
	var leftover:=false
	for item in g.hand_contacts():
		if int(item.get("id",0))==-60 or int(item.get("id",0))==-61:leftover=true
	check(g.affordances.active=="" and not leftover,"T6 soltar devolve e tira as mãos da forma")
	check(g.affordances.icons().has("F1") and g.affordances.icons().has("F4"),"T6 ícones voltam")
	g.affordances.select("F1")
	g.affordances.select("F5")
	check(g.affordances.active=="F5","T6 troca direta F1 para F5")
	var piece_px:Vector2=(g.camera.unproject_position(g.adult.tip.global_position)+g.camera.unproject_position(g.adult.pivot.global_position))*.5
	g.start_gesture(11,piece_px)
	check(g.affordances.active=="","T6 arraste direto solta a forma")
	check(g.adult.touch_id==11,"T6 o arraste assume")
	g.adult.end_touch(11)
	# T7 linha = limite real
	g.affordances.select("F4")
	await occupy(3)
	g.adult.manual_insert=0.
	g.adult.manual_insert_target=0.
	g.adult.auto_insert=0.
	g.adult.auto_stroke=0.
	g.adult._place_attached()
	var tip0:Vector3=g.adult.tip.global_position
	g.adult.manual_insert=g.adult._max_insert()
	g.adult.manual_insert_target=g.adult.manual_insert
	g.adult._place_attached()
	var tip1:Vector3=g.adult.tip.global_position
	var ends:Array=g.affordances.line_world()
	check(ends.size()==2,"T7 F4 tem dois extremos")
	if ends.size()==2:
		var d0:float=minf(Vector3(ends[0]).distance_to(tip0),Vector3(ends[1]).distance_to(tip0))
		var d1:float=minf(Vector3(ends[0]).distance_to(tip1),Vector3(ends[1]).distance_to(tip1))
		print("T7 tip0 ",snappedf(d0,.0001)," tip1 ",snappedf(d1,.0001))
		check(d0<.004 and d1<.004,"T7 extremos batem com o tip em 0 e no máximo")
		ui.place_affordances()
		var pa:Vector2=g.camera.unproject_position(ends[0])
		var pb:Vector2=g.camera.unproject_position(ends[1])
		check(ui.affordance_line.a.distance_to(pa)<2. and ui.affordance_line.b.distance_to(pb)<2.,"T7 pixels da linha")
	g.adult.manual_insert=0.
	g.adult.manual_insert_target=0.
	g.affordances.release()
	await settle(g,"chest_close")
	g.affordances.select("F2")
	await occupy(2)
	var chest_ends:Array=g.affordances.line_world()
	var vertical:=false
	var through:=false
	if chest_ends.size()==2:
		var ca:Vector2=g.camera.unproject_position(chest_ends[0])
		var cb:Vector2=g.camera.unproject_position(chest_ends[1])
		vertical=absf(ca.x-cb.x)<absf(ca.y-cb.y)*.35
		var mid:Vector2=g.camera.unproject_position((g.adult.anchor("breast_l")+g.adult.anchor("breast_r"))*.5)
		var ab:=cb-ca
		var t:=clampf((mid-ca).dot(ab)/maxf(ab.length_squared(),.001),0.,1.)
		through=ca.lerp(cb,t).distance_to(mid)<18.
		print("T7 F2 dx ",snappedf(absf(ca.x-cb.x),.1)," dy ",snappedf(absf(ca.y-cb.y),.1)," through ",snappedf(ca.lerp(cb,t).distance_to(mid),.1))
	check(vertical and through,"T7 F2 linha vertical pelo meio do peito")
	await settle(g,"rear")
	g.affordances.select("F5")
	await occupy(2)
	var hip_ends:Array=g.affordances.line_world()
	var hip_ok:=false
	if hip_ends.size()==2:
		var gl:Vector3=g.affordances.hip_goal("glute_l",1.)
		var gr:Vector3=g.affordances.hip_goal("glute_r",1.)
		hip_ok=Vector3(hip_ends[0]).distance_to(gl)<.001 and Vector3(hip_ends[1]).distance_to(gr)<.001
		var ha:Vector2=g.camera.unproject_position(hip_ends[0])
		var hb:Vector2=g.camera.unproject_position(hip_ends[1])
		var hm:Vector2=g.camera.unproject_position((g.adult.anchor("glute_l")+g.adult.anchor("glute_r"))*.5)
		var hab:=hb-ha
		var ht:=clampf((hm-ha).dot(hab)/maxf(hab.length_squared(),.001),0.,1.)
		var pass_mid:bool=ha.lerp(hb,ht).distance_to(hm)<24.
		print("T7 F5 mid ",snappedf(ha.lerp(hb,ht).distance_to(hm),.1))
		hip_ok=hip_ok and pass_mid and absf(ha.y-hb.y)<absf(ha.x-hb.x)+8.
	check(hip_ok,"T7 F5 linha da abertura máxima")
	# T8
	g.affordances.select("F1")
	g.select_position("prone")
	for i in 400:
		await physics_frame
		if g.positions.id=="prone" and g._fade_phase==0:break
	await occupy(20)
	check(g.affordances.active=="","T8 troca de pose solta a forma")
	var prone_icons:Array=g.affordances.icons()
	print("prone icons ",prone_icons)
	check(prone_icons.has("F1") and prone_icons.has("F5") and prone_icons.has("F4"),"T8 opções de prone")
	# T9 — a forma parada não move o corpo. A janela de 120 quadros é a
	# mesma do assentamento; as duas capturas são os ossos no fim de cada
	# janela quieta (sem forma, depois com F1).
	await settle(g,"rear")
	var before:=bone_cloud(g)
	var pelvis_before:Vector3=g.core.bodies.pelvis.global_position
	g.affordances.select("F1")
	var win:Array=[]
	var quiet:=false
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
				quiet=true
				break
	check(quiet,"T9 pelve quieta com a forma")
	var after:=bone_cloud(g)
	var worst:=0.
	var n:int=mini(before.size(),after.size())
	for i in n:
		worst=maxf(worst,before[i].distance_to(after[i]))
	worst=maxf(worst,pelvis_before.distance_to(g.core.bodies.pelvis.global_position))
	print("T9 bone delta ",snappedf(worst,.0001))
	check(worst<0.010,"T9 ossos não divergem com a forma parada")
	var src:=FileAccess.get_file_as_string("res://gameplay/affordances.gd")
	check(src.find("Skeleton3D")<0 and src.find("set_bone_")<0 and src.find("set_blend_shape_")<0,"T9 affordances.gd não escreve ossos")
	for suffix in ["-poses.cfg","-muscles.cfg"]:
		DirAccess.remove_absolute(test_path+suffix)
	DirAccess.remove_absolute("user://gameplay_ui.cfg")
	print("RESULT failures=",failures)
	quit(1 if failures>0 else 0)
