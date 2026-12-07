extends SceneTree
## S25 feedback item 6: remover as maos de apresentacao do ramo "low"
## de `_presentation_hands()` — duas maos no anchor oral, uma de cada
## lado da peca. O ramo "low" e a pose low_front (Frontal baixa, contato
## oral): nenhum video mostra duas maos na peca na oral (V7: uma mao,
## dela; V10: nenhuma). Removido o ramo, a low_front cai no ramo de
## contato oral de `hand_points()` — o grip de uma mao dela (L do jogo,
## curl ate 0,82 por `auto_hold`) continua.
## NOTA: o ramo "low" e a low_front, nao a oral — a oral nao tem chave
## "pose" e nunca passou por `_presentation_hands()`; as duas maos da
## captura 1 (oral) vem do ramo contato=="oral" de `hand_points()` (L
## grip + R em repouso na base da haste), que este item NAO remove — a
## decisao sobre a mao R da oral e do dono.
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
func settle(g,pos:String)->void:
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
func run()->void:
	DirAccess.remove_absolute("user://gameplay_ui.cfg")
	var g=Game.instantiate()
	var test_path:="user://s25-present-test-%d"%OS.get_process_id()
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
	# low_front: o ramo "low" nao produz mais maos.
	await settle(g,"low_front")
	print("present low_front estado peca ",g.adult.state," (ATTACHED=0)")
	check(g.adult.state==0,"peca engajada na low_front para o teste valer")
	var shown:Array=g.adult._presentation_hands()
	print("present low_front _presentation_hands().size() ",shown.size())
	check(shown.is_empty(),"ramo low nao produz mais maos de apresentacao")
	var points:Array=g.adult.hand_points()
	var has_l_grip:=false
	for p in points:
		if str(p.get("side",""))=="l":
			has_l_grip=true
	print("present low_front hand_points().size() ",points.size()," grip L: ",has_l_grip)
	# Round 2: so o grip L — a mao R em repouso na base (id -41) foi
	# removida do ramo oral de hand_points() (V7: uma mao; V10: nenhuma).
	check(points.size()==1,"so uma mao na low_front (grip L, sem rest R)")
	check(has_l_grip,"grip L do jogo (a mao dela, V7) continua")
	# oral: o grip de uma mao dela continua (o ramo contato=="oral" nao
	# foi tocado).
	await settle(g,"oral")
	var points_oral:Array=g.adult.hand_points()
	var has_l_oral:=false
	for p in points_oral:
		if str(p.get("side",""))=="l":
			has_l_oral=true
	print("present oral hand_points().size() ",points_oral.size()," grip L: ",has_l_oral)
	check(points_oral.size()==1,"so uma mao na oral (grip L, sem rest R)")
	check(has_l_oral,"grip L do jogo continua na oral")
	# Round 3: oral SOLTA nao tem par ladeando (V7: uma mao; V10:
	# nenhuma) — so o grip L dela fica na haste solta. Nao e o que o
	# dono viu desta vez (a peca estava engajada), mas o par solto e
	# apresentacao pelo mesmo principio.
	g.adult.detach()
	await occupy(30)
	var loose_oral:Array=g.adult.hand_points()
	var has_l_loose:=false
	for p in loose_oral:
		if str(p.get("side",""))=="l":
			has_l_loose=true
	print("present oral solta hand_points().size() ",loose_oral.size()," grip L: ",has_l_loose)
	check(loose_oral.size()==1,"oral solta mostra so o grip L (sem par ladeando)")
	check(has_l_loose,"grip L do jogo continua na oral solta")
	g.adult.reattach()
	await occupy(30)
	# Round 3: demais poses de estacao nao tem mao legada — nenhum
	# video mostra maos na peca em rear (V15/V5), chair, stand_lean
	# ou chair_lean (V2 mostra UMA mao dela no encosto, que so existe
	# com o braco alcancando — item aberto).
	for pos in ["rear","chair","stand_lean","chair_lean"]:
		await settle(g,pos)
		var pts:Array=g.adult.hand_points()
		print("present ",pos," hand_points().size() ",pts.size())
		check(pts.is_empty(),pos+" sem mao de apresentacao")
	# Round 3: prone e chest_close com o parceiro on mostram as
	# flutuantes DELE (V4/V11, ids -50/-51) — ficam; com o parceiro
	# off nao ha maos (as dela liam como apresentacao).
	for pos in ["prone","chest_close"]:
		await settle(g,pos)
		var partner_pts:Array=g.adult.hand_points()
		var ids:Array=[]
		for p in partner_pts:
			ids.append(int(p.get("id",0)))
		print("present ",pos," partner_on ids ",ids)
		check(partner_pts.size()==2,pos+" mostra as duas maos do parceiro")
		check(ids.has(-50) and ids.has(-51),pos+" usa os slots do parceiro (-50/-51)")
	g.adult.partner_hands=false
	for pos in ["prone","chest_close"]:
		await settle(g,pos)
		var off_pts:Array=g.adult.hand_points()
		print("present ",pos," partner_off hand_points().size() ",off_pts.size())
		check(off_pts.is_empty(),pos+" sem maos dela com partner_hands off")
	g.adult.partner_hands=true
	# Round 3: low_front solta, como a oral — so o grip L.
	await settle(g,"low_front")
	g.adult.detach()
	await occupy(30)
	var loose_low:Array=g.adult.hand_points()
	print("present low_front solta hand_points().size() ",loose_low.size())
	check(loose_low.size()==1,"low_front solta mostra so o grip L")
	g.adult.reattach()
	await occupy(30)
	# Fora de pose (livre) o par generico da peca solta fica.
	g.select_position("free")
	await occupy(60)
	g.adult.detach()
	await occupy(30)
	var loose_free:Array=g.adult.hand_points()
	print("present livre solta hand_points().size() ",loose_free.size())
	check(loose_free.size()==2,"livre solta mantem o par generico")
	g.adult.reattach()
	await occupy(30)
	g.queue_free()
	await occupy(30)
	for suffix in ["-poses.cfg","-muscles.cfg"]:
		DirAccess.remove_absolute(test_path+suffix)
	DirAccess.remove_absolute("user://gameplay_ui.cfg")
	print("RESULT failures=",failures)
	quit(1 if failures>0 else 0)
