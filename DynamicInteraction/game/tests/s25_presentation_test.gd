extends SceneTree
## S25 feedback item 6 + round 3: remover as maos de apresentacao do ramo
## "low" de `_presentation_hands()` — duas maos no anchor oral, uma de
## cada lado da peca. Round 3: nenhuma mao DELA e flutuante — a mao real
## dela (esqueleto) vai ao alvo pelo seguidor `_follow_oral_grip`, e
## `hand_points()` nao emite mais nada na oral (nem engajada nem solta).
## O que este teste verifica agora na oral/low_front e a palma REAL dela
## no ponto do grip (sonda r3-verify-hands: 0,032-0,059 m engajada,
## 0,08-0,11 m solta), nao um slot flutuante.
## NOTA: o ramo "low" e a low_front, nao a oral — a oral nao tem chave
## "pose" e nunca passou por `_presentation_hands()`.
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
## Distancia da palma REAL dela (L do jogo) ao ponto do grip oral.
## -1 quando nao ha grip (fora da oral). O ponto se move com o vaivem
## e a alimentacao, e a palma o persegue com atraso — por isso mede-se
## o MINIMO numa janela de 300 quadros (5 s), nao um instante: o
## instante pega a fase ruim da oscilacao (0,123 m medido), o minimo
## mede se a palma chega ao ponto (0,032-0,069 m na sonda
## r3-verify-hands). Sem o seguidor o minimo ficaria em ~0,27 m.
func palm_gap(g)->float:
	var best:=9.
	for i in 300:
		await physics_frame
		var pt:Vector3=g.adult._oral_grip_point()
		if pt==Vector3.ZERO:continue
		best=minf(best,g.core.bodies["palm_l"].global_position.distance_to(pt))
	return best if best<9. else -1.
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
	print("present low_front hand_points().size() ",points.size())
	# Round 3: nenhuma mao flutuante na low_front — a mao REAL dela
	# segura a haste (V7), levada ao alvo pelo seguidor de braco.
	check(points.is_empty(),"nenhuma mao flutuante na low_front")
	var gap_low:float=await palm_gap(g)
	print("present low_front palma real -> grip %.3f m"%gap_low)
	check(gap_low>=0. and gap_low<.10,"a palma real dela chega ao grip na low_front")
	# oral: a mao real dela segura a haste; nenhuma flutuante.
	await settle(g,"oral")
	var points_oral:Array=g.adult.hand_points()
	print("present oral hand_points().size() ",points_oral.size())
	check(points_oral.is_empty(),"nenhuma mao flutuante na oral")
	var gap_oral:float=await palm_gap(g)
	print("present oral palma real -> grip %.3f m"%gap_oral)
	check(gap_oral>=0. and gap_oral<.10,"a palma real dela chega ao grip na oral")
	# Round 3: oral SOLTA nao tem par ladeando nem grip flutuante —
	# a mao real dela segue a haste solta. Nao e o que o dono viu desta
	# vez (a peca estava engajada), mas o par solto e apresentacao pelo
	# mesmo principio. A peca solta reengaja sozinha; o gap vale nos
	# dois estados (o ponto segue o estado).
	g.adult.detach()
	await occupy(30)
	var loose_oral:Array=g.adult.hand_points()
	print("present oral solta hand_points().size() ",loose_oral.size()," estado ",g.adult.state)
	check(loose_oral.is_empty(),"oral solta nao mostra mao flutuante")
	var gap_loose:float=await palm_gap(g)
	print("present oral solta palma real -> ponto %.3f m"%gap_loose)
	check(gap_loose>=0. and gap_loose<.15,"a palma real dela segue a haste solta")
	g.adult.reattach()
	await occupy(30)
	# Round 3: demais poses de estacao nao tem mao legada — nenhum
	# video mostra maos na peca em rear (V15/V5), chair ou stand_lean.
	for pos in ["rear","chair","stand_lean"]:
		await settle(g,pos)
		var pts:Array=g.adult.hand_points()
		print("present ",pos," hand_points().size() ",pts.size())
		check(pts.is_empty(),pos+" sem mao de apresentacao")
	# Round 3: prone com o parceiro on mostra as flutuantes DELE (V4,
	# ids -50/-51) — ficam. S25 round 4: chest_close NAO mostra maos
	# por padrao (decisao do dono — as duas do parceiro liam como
	# aleatorias); com o parceiro off nao ha maos em nenhuma das duas.
	for pos in ["prone"]:
		await settle(g,pos)
		var partner_pts:Array=g.adult.hand_points()
		var ids:Array=[]
		var meshes:Array=[]
		for p in partner_pts:
			ids.append(int(p.get("id",0)))
			meshes.append(str(p.get("mesh","")))
		print("present ",pos," partner_on ids ",ids," mesh ",meshes)
		check(partner_pts.size()==2,pos+" mostra as duas maos do parceiro")
		check(ids.has(-50) and ids.has(-51),pos+" usa os slots do parceiro (-50/-51)")
		check(meshes[0]=="sketchfab" and meshes[1]=="sketchfab",pos+" maos do parceiro usam a malha Sketchfab")
	await settle(g,"chest_close")
	var chest_pts:Array=g.adult.hand_points()
	print("present chest_close partner_on hand_points().size() ",chest_pts.size())
	check(chest_pts.is_empty(),"chest_close sem maos por padrão (S25 round 4)")
	g.adult.partner_hands=false
	for pos in ["prone","chest_close"]:
		await settle(g,pos)
		var off_pts:Array=g.adult.hand_points()
		print("present ",pos," partner_off hand_points().size() ",off_pts.size())
		check(off_pts.is_empty(),pos+" sem maos dela com partner_hands off")
	g.adult.partner_hands=true
	# Round 3: low_front solta, como a oral — nenhuma flutuante; a palma
	# real dela segue a haste solta.
	await settle(g,"low_front")
	g.adult.detach()
	await occupy(30)
	var loose_low:Array=g.adult.hand_points()
	print("present low_front solta hand_points().size() ",loose_low.size())
	check(loose_low.is_empty(),"low_front solta nao mostra mao flutuante")
	var gap_low_loose:float=await palm_gap(g)
	print("present low_front solta palma real -> ponto %.3f m"%gap_low_loose)
	check(gap_low_loose>=0. and gap_low_loose<.15,"a palma real dela segue a haste solta na low_front")
	g.adult.reattach()
	await occupy(30)
	# Fora de pose (livre) nao ha mais par generico: nenhuma mao DELA
	# e flutuante em nenhum estado.
	g.select_position("free")
	await occupy(60)
	g.adult.detach()
	await occupy(30)
	var loose_free:Array=g.adult.hand_points()
	print("present livre solta hand_points().size() ",loose_free.size())
	check(loose_free.is_empty(),"livre solta nao mostra mao flutuante")
	g.adult.reattach()
	await occupy(30)
	g.queue_free()
	await occupy(30)
	for suffix in ["-poses.cfg","-muscles.cfg"]:
		DirAccess.remove_absolute(test_path+suffix)
	DirAccess.remove_absolute("user://gameplay_ui.cfg")
	print("RESULT failures=",failures)
	quit(1 if failures>0 else 0)
