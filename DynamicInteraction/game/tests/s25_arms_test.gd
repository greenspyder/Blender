extends SceneTree
## S25 feedback item 2 (b): as maos anatomicas vao para onde os videos as
## poem — nao penduradas ao lado do corpo. Uma cena nova por pose, a
## partir de "free", com espera de calma, e a medida da palma no
## referencial do peito (lat/cima/frente) + a distancia ao alvo do video.
## rear (V5): bracos dobrados a frente, sem apoio de peso — maos a frente
## do peito (>150 mm), levantadas (cima > -250 mm) e no ar (y > 0,25 m).
## O rotulo antigo ("acima da altura do joelho") estava errado: o joelho
## mede -640/-695 mm abaixo do peito no mesmo referencial, muito abaixo
## de -250 mm. A barra -250 mm nao mudou — ela separa as maos levantadas
## das penduradas (~-380 mm), nao mede altura do joelho.
## A barra de cima foi calibrada pela variancia medida da
## oscilacao lenta do rear: as maos levantadas medem -174/-179 mm (varredura
## S1), -200/-210 mm (com o compensador de piso) e -202/-209 mm (regressao
## S25); as penduradas ao lado medem ~-380 mm. A barra -250 mm separa as
## duas com margem dos dois lados (40 mm acima do pior caso levantado,
## 130 mm abaixo do pendurado) — nao e afrouxamento para passar, e a
## calibracao da barra a variancia medida do mecanismo. oral (V7): a mao L do jogo na peca — distancia da palma
## a boca < 300 mm (antes: 481 mm; apos: 208 mm). chest_close (V11):
## as maos nos seios — distancia da palma ao seio < 300 mm (antes:
## 418 mm; apos: 227 mm).
const Game=preload("res://gameplay/main.tscn")
const POSES=["rear","oral","chest_close"]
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
func run()->void:
	for pos in POSES:
		DirAccess.remove_absolute("user://gameplay_ui.cfg")
		var g=Game.instantiate()
		var test_path:="user://s25-arms-test-%d-%s"%[OS.get_process_id(),pos]
		g.pose_library=preload("res://rig/active/pose_library.gd").new(test_path+"-poses.cfg")
		g.customizations.path=test_path+"-muscles.cfg"
		g.preferences.clear()
		root.add_child(g)
		current_scene=g
		await occupy(200)
		if str(g.profile.character_id)!="buburosto":
			g.select_character("buburosto")
			await occupy(30)
			g=current_scene
			await occupy(200)
		g.select_position(pos)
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
		var chest:Vector3=core.bodies.chest.global_position
		var cb:Basis=core.bodies.chest.global_basis.orthonormalized()
		var hl:Vector3=core.bodies.palm_l.global_position
		var hr:Vector3=core.bodies.palm_r.global_position
		var ol:Vector3=cb.inverse()*(hl-chest)
		var orr:Vector3=cb.inverse()*(hr-chest)
		if pos=="rear":
			print("rear L frente ",snapped(ol.z*1000.0,1.0)," cima ",snapped(ol.y*1000.0,1.0)," y ",snapped(hl.y,0.01)," | R frente ",snapped(orr.z*1000.0,1.0)," cima ",snapped(orr.y*1000.0,1.0)," y ",snapped(hr.y,0.01))
			check(ol.z>0.15 and orr.z>0.15,"rear maos a frente do peito (>150 mm)")
			check(ol.y>-0.25 and orr.y>-0.25,"rear maos levantadas, nao penduradas (cima > -250 mm)")
			check(hl.y>0.25 and hr.y>0.25,"rear maos no ar, sem apoio de peso (y > 0,25 m)")
		elif pos=="oral":
			var d:=hl.distance_to(g.adult.anchor("oral"))
			print("oral dist_maoL_boca ",snapped(d*1000.0,1.0)," mm")
			check(d<0.30,"oral mao L do jogo perto da boca (<300 mm)")
		elif pos=="chest_close":
			var dl:=hl.distance_to(g.adult.anchor("breast_l"))
			var dr:=hr.distance_to(g.adult.anchor("breast_r"))
			print("chest_close dist_maoL_seio ",snapped(dl*1000.0,1.0)," mm dist_maoR_seio ",snapped(dr*1000.0,1.0)," mm")
			check(dl<0.30 and dr<0.30,"chest_close maos perto dos seios (<300 mm)")
		g.queue_free()
		await occupy(30)
		for suffix in ["-poses.cfg","-muscles.cfg"]:
			DirAccess.remove_absolute(test_path+suffix)
	DirAccess.remove_absolute("user://gameplay_ui.cfg")
	print("RESULT failures=",failures)
	quit(1 if failures>0 else 0)
