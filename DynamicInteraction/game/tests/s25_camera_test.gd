extends SceneTree
## S25 feedback item 4: a camera presa na estacao. O ALCANCE nao muda
## (Q1: yaw +-14 deg, pitch -12/+58 deg) — o defeito e o CONTROLE.
## Antes: ganhos 0,12/0,10 deg/px (~2,5x mais lentos que a orbita livre;
## uma varredura de yaw pedia ~233 px) e um segundo dedo nao virava
## camera enquanto o primeiro segurava a peca/corpo (em close a
## personagem enche a tela e nao ha fundo vazio para agarrar).
## Depois: ganhos 0,30/0,25 deg/px (os da orbita livre) e o segundo dedo
## vira camera quando erra peca/corpo com um arraste ativo.
## O teste comanda os gestos diretamente (start_gesture + _input) numa
## cena nova, na oral, e mede station_yaw/station_pitch.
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
func drag(g,id:float,from:Vector2,to:Vector2)->void:
	var ev:=InputEventScreenDrag.new()
	ev.index=int(id)
	ev.position=to
	g._input(ev)
func release(g,id:int,pos:Vector2)->void:
	var ev:=InputEventScreenTouch.new()
	ev.index=id
	ev.position=pos
	ev.pressed=false
	g._input(ev)
func run()->void:
	DirAccess.remove_absolute("user://gameplay_ui.cfg")
	var g=Game.instantiate()
	var test_path:="user://s25-camera-test-%d"%OS.get_process_id()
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
	g.select_position("oral")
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
	var f=g.framing
	check(f.station,"camera na estacao (oral)")
	print("camera yaw0 ",snapped(f.station_yaw,0.01)," pitch0 ",snapped(f.station_pitch,0.01))
	# 1. Arraste no fundo vazio vira camera e move com o ganho novo.
	var corner:=Vector2(20.,20.)
	g.start_gesture(0,corner)
	check(g.camera_gestures.has(0),"toque no fundo vazio vira gesto de camera")
	drag(g,0,corner,Vector2(50.,20.))
	print("camera apos 30 px p/ direita: yaw ",snapped(f.station_yaw,0.01)," (esperado ~-9 deg)")
	check(absf(f.station_yaw-(-9.0))<1.0,"ganho de yaw 0,30 deg/px (30 px -> -9 deg)")
	drag(g,0,Vector2(50.,20.),Vector2(50.,60.))
	print("camera apos 40 px p/ baixo: pitch ",snapped(f.station_pitch,0.01)," (esperado ~10 deg)")
	check(absf(f.station_pitch-10.0)<1.0,"ganho de pitch 0,25 deg/px (40 px -> +10 deg)")
	# 2. Arraste grande nao passa do alcance Q1.
	drag(g,0,Vector2(50.,60.),Vector2(550.,60.))
	print("camera apos 500 px p/ direita: yaw ",snapped(f.station_yaw,0.01)," (limite -14 deg)")
	check(absf(f.station_yaw-(-14.0))<0.5,"yaw trava em -14 deg (Q1)")
	drag(g,0,Vector2(550.,60.),Vector2(550.,560.))
	print("camera apos 500 px p/ baixo: pitch ",snapped(f.station_pitch,0.01)," (limite +58 deg)")
	check(absf(f.station_pitch-58.0)<0.5,"pitch trava em +58 deg (Q1)")
	drag(g,0,Vector2(550.,560.),Vector2(550.,60.))
	print("camera apos 500 px p/ cima: pitch ",snapped(f.station_pitch,0.01)," (limite -12 deg)")
	check(absf(f.station_pitch-(-12.0))<0.5,"pitch trava em -12 deg (Q1)")
	release(g,0,Vector2(550.,60.))
	check(not g.camera_gestures.has(0),"gesto de camera solto")
	# 3. Segundo dedo vira camera enquanto o primeiro segura a peca.
	var tip_px:Vector2=g.camera.unproject_position(g.adult.tip.global_position)
	g.start_gesture(0,tip_px)
	var held:bool=g.adult.has_touch(0) or g.drag_id==0
	print("camera peca segurada: has_touch ",g.adult.has_touch(0)," drag_id ",g.drag_id)
	check(held,"primeiro dedo segura a peca")
	var yaw_before:float=f.station_yaw
	g.start_gesture(1,corner)
	check(g.camera_gestures.has(1),"segundo dedo vira camera com a peca segurada")
	# O yaw ja esta no limite -14 deg (passo 2): o segundo dedo arrasta
	# para a ESQUERDA, voltando para -5 deg (+9 deg).
	drag(g,1,corner,Vector2(-10.,20.))
	print("camera segundo dedo 30 px p/ esquerda: yaw ",snapped(f.station_yaw,0.01)," (antes ",snapped(yaw_before,0.01),")")
	check(absf((f.station_yaw-yaw_before)-9.0)<1.0,"segundo dedo move a camera com o ganho novo")
	release(g,1,Vector2(-10.,20.))
	release(g,0,tip_px)
	g.queue_free()
	await occupy(30)
	for suffix in ["-poses.cfg","-muscles.cfg"]:
		DirAccess.remove_absolute(test_path+suffix)
	DirAccess.remove_absolute("user://gameplay_ui.cfg")
	print("RESULT failures=",failures)
	quit(1 if failures>0 else 0)
