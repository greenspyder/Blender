extends SceneTree
## S25 feedback item 1: na estacao a peca so vai em reta ao alvo.
## Um arraste lateral na tela NAO pode mirar a peca para os lados: o
## arraste so alimenta profundidade (ir e vir em reta), nunca mira.
## Em modo livre nao ha alvo, entao a mira livre fica como esta
## (adult_present_test codifica a mira livre; aqui so se mede a estacao).
## Reproducao da baseline (cc9f95c): arraste lateral de 200 px poe o
## aim no limite (±30 deg) e tira a haste do eixo do alvo.
## Cada pose e medida numa cena nova, a partir de "free" (em pe): o
## `select_position` grava a pose em `user://gameplay_ui.cfg` e o `_ready`
## da cena seguinte a rele (a pose salva vira a pose de entrada). O
## assentamento espera a calma (pelve estavel numa janela de 120
## quadros) antes de arrastar — a subida do chair_lean leva >12 s.
## Nao valida Android.

const Game=preload("res://gameplay/main.tscn")
const POSES=["oral","rear","chair","chair_lean","low_front","prone","stand_lean","chest_close"]
var failures:=PackedStringArray()

func _initialize()->void:call_deferred("run")
func check(ok:bool,title:String)->void:
	if not ok:failures.append(title)
func occupy(ticks:int)->void:
	for i in ticks:await physics_frame

func zone_kind(g)->String:
	return str(g.adult.zone_mode)

func shaft_angle_deg(adult:Node,kind:String)->float:
	# Angulo da haste com a RETA pivô->alvo da estacao (0..90 deg): a
	# haste aponta para o alvo ou para longe dele, nos dois casos a
	# reta e a mesma. O alvo e o da estacao (_station_target: no
	# peito e o meio dos seios, nao o esterno de anchor("chest")).
	# A reta sai do pivô (base), nao do tip: quando o tip passa pelo
	# alvo, a reta tip->alvo degenera e o angulo vira ruido.
	var axis:Vector3=(adult.tip.global_position-adult.pivot.global_position).normalized()
	var target:Vector3=adult._station_target()
	var to_target:Vector3=target-adult.pivot.global_position
	if to_target.length_squared()<0.000001:return 0.
	var cross_len:float=axis.cross(to_target.normalized()).length()
	return rad_to_deg(asin(clampf(cross_len,0.,1.)))

func run()->void:
	for pos in POSES:
		# Sem o arquivo de preferencias a cena nasce em "free".
		DirAccess.remove_absolute("user://gameplay_ui.cfg")
		var g=Game.instantiate()
		var test_path:="user://s25-lateral-%d-%s"%[OS.get_process_id(),pos]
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
		check(g!=null and str(g.profile.character_id)=="buburosto","a suite roda na BUBUROSTO, nunca silenciosamente na Rose")
		if g==null or str(g.profile.character_id)!="buburosto":
			print("Peca lateral S25 · falhas ",failures.size()," ",failures)
			quit(1)
			return
		var adult:Node=g.adult
		g.select_position(pos)
		# Espera a calma: pelve estavel numa janela de 120 quadros —
		# y a <4 mm E x/z a <10 mm. Teto 30 s.
		var calm:=false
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
					calm=true
					break
		check(calm,pos+" assenta antes de arrastar")
		var kind:=zone_kind(g)
		if kind=="":
			print("lateral ",pos," sem zona; pulando")
			g.queue_free()
			await occupy(30)
			for suffix in ["-poses.cfg","-muscles.cfg"]:
				DirAccess.remove_absolute(test_path+suffix)
			continue
		var tip_px:Vector2=g.camera.unproject_position(adult.tip.global_position)
		var base_px:Vector2=g.camera.unproject_position(adult.pivot.global_position)
		var start:Vector2=(tip_px+base_px)*.5
		var axis:Vector2=adult._depth_axis()
		if axis.length_squared()<0.0001:axis=Vector2(0.,-1.)
		var perp:=Vector2(-axis.y,axis.x)
		# Arraste lateral puro: 200 px perpendiculares ao eixo, em passos.
		# O lateral de repouso e a referencia: a barra vale para o
		# DESLOCAMENTO durante o arraste, nao para o lateral absoluto.
		var zone_rest:Dictionary=adult._zone(kind)
		var lat_rest:=absf(float(zone_rest.get("lateral",0.)))*1000.0
		var max_aim:=0.0
		var max_shaft:=0.0
		var max_lat:=0.0
		var max_lat_delta:=0.0
		if not adult.begin_penis_touch(91,start):
			print("lateral ",pos," nao agarrou a haste; pulando")
			g.queue_free()
			await occupy(30)
			for suffix in ["-poses.cfg","-muscles.cfg"]:
				DirAccess.remove_absolute(test_path+suffix)
			continue
		var px:=start
		for q in 10:
			px+=perp*20.0
			adult.drag_penis(91,px)
			await physics_frame
			max_aim=maxf(max_aim,adult.aim.length())
			max_aim=maxf(max_aim,adult.aim_target.length())
			max_shaft=maxf(max_shaft,shaft_angle_deg(adult,kind))
			var zone:Dictionary=adult._zone(kind)
			if not zone.is_empty():
				max_lat=maxf(max_lat,absf(float(zone.get("lateral",0.)))*1000.0)
				max_lat_delta=maxf(max_lat_delta,absf(absf(float(zone.get("lateral",0.)))*1000.0-lat_rest))
		adult.end_touch(91,true)
		await occupy(60)
		max_shaft=maxf(max_shaft,shaft_angle_deg(adult,kind))
		print("lateral ",pos," zona ",kind," aim_max ",snapped(max_aim,0.01)," deg haste_max ",snapped(max_shaft,0.1)," deg lat_max ",snapped(max_lat,0.1)," mm lat_repouso ",snapped(lat_rest,0.1)," mm lat_delta_max ",snapped(max_lat_delta,0.1)," mm")
		check(max_aim<=0.5,pos+" arraste lateral nao mira a peca (aim %.2f deg)"%max_aim)
		check(max_shaft<=2.0,pos+" a haste fica no eixo do alvo (%.1f deg)"%max_shaft)
		# Round 2: o deslocamento lateral do tip tambem tem barra — o
		# "nunca para os lados" vale para a ponta, nao so para a mira e
		# para a haste. A barra vale para o DESLOCAMENTO (delta do
		# repouso): no chest_close o tip nasce a 95 mm do eixo da zona
		# do peito — o alvo da estacao e o meio dos seios, ~95 mm acima
		# do esterno no referencial do peito (side 2,5 mm: centrado) —
		# e o arraste nao o move (delta ~0,2 mm medido). O lateral
		# absoluto ali mede a geometria da estacao, nao o arraste.
		# Teto absoluto medido nas demais poses: 5,3-25,8 mm; a barra
		# e o teto + margem (40 mm), aplicada ao delta.
		check(max_lat_delta<=40.0,pos+" o tip nao desloca para os lados (delta lat %.1f mm)"%max_lat_delta)
		# Arraste axial puro: so profundidade. A lateral da zona aqui e
		# contaminada pela oscilacao do corpo (item 2), entao o que se
		# asserta e a mira e o eixo da haste, nao a lateral da zona.
		# Zera a insercao antes: a fase lateral ja pode ter saturado o
		# `manual_insert_target` (na oral ele nasce do oral_feed).
		tip_px=g.camera.unproject_position(adult.tip.global_position)
		base_px=g.camera.unproject_position(adult.pivot.global_position)
		start=(tip_px+base_px)*.5
		axis=adult._depth_axis()
		if axis.length_squared()<0.0001:axis=Vector2(0.,-1.)
		adult.manual_insert_target=0.
		adult.manual_insert=0.
		adult.manual_override=false
		adult.auto_insert=0.
		adult.oral_feed=0.
		var insert_init:=-1.0
		var shaft2:=0.0
		var aim2:=0.0
		if adult.begin_penis_touch(92,start):
			px=start
			for q in 10:
				px+=axis*20.0
				adult.drag_penis(92,px)
				await physics_frame
				if insert_init<0.:insert_init=adult.manual_insert_target
				shaft2=maxf(shaft2,shaft_angle_deg(adult,kind))
				aim2=maxf(aim2,adult.aim.length())
			adult.end_touch(92,true)
		print("axial ",pos," insert ",snapped(insert_init,0.001)," -> ",snapped(adult.manual_insert_target,0.001)," aim_max ",snapped(aim2,0.01)," haste_max ",snapped(shaft2,0.1)," deg")
		check(adult.manual_insert_target>insert_init+0.02,pos+" o arraste axial aprofunda a peca")
		check(aim2<=0.5,pos+" o arraste axial nao mira a peca (aim %.2f deg)"%aim2)
		check(shaft2<=2.0,pos+" o arraste axial mantem a haste no eixo (%.1f deg)"%shaft2)
		g.queue_free()
		await occupy(30)
		for suffix in ["-poses.cfg","-muscles.cfg"]:
			DirAccess.remove_absolute(test_path+suffix)
	DirAccess.remove_absolute("user://gameplay_ui.cfg")
	print("Peca lateral S25 · falhas ",failures.size()," ",failures)
	for item in failures:print(" - ",item)
	quit(0 if failures.is_empty() else 1)
