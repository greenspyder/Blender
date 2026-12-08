extends SceneTree
## Estado inicial da peça (fora, alinhada ao volume alvo), inserção manual e
## automática pela personagem, e trava de satisfação fora da cavidade.

const Game=preload("res://gameplay/main.tscn")
var failures:=PackedStringArray()

func _initialize()->void:call_deferred("run")

func check(ok:bool,title:String)->void:
	if not ok:failures.append(title)

func occupy(ticks:int)->void:
	for i in ticks:await physics_frame

## S25 feedback item 5 (fade): a troca de pose agora passa pelo fade e
## so acontece no preto (~36 ticks, fase 1 de 0,30 s a 120 Hz). Os
## `occupy(24)` originais mediam antes da troca (a pose antiga ainda
## ativa) e reprovavam. Esperar a troca (positions.id == alvo) mantem as
## assercoes — so a sincronizacao muda para o novo contrato do fade.
func wait_pose(g,pos:String,most:int=120)->void:
	for i in most:
		if g.positions.id==pos:return
		await physics_frame

func drag_attached(g,adult,pixels:Vector2,steps:int)->void:
	var tip_px:Vector2=g.camera.unproject_position(adult.tip.global_position)
	var base_px:Vector2=g.camera.unproject_position(adult.pivot.global_position)
	var start:Vector2=(tip_px+base_px)*.5
	if not adult.begin_penis_touch(91,start):
		failures.append("toque na haste falhou em "+g.positions.id)
		return
	for i in steps:
		adult.drag_penis(91,start.lerp(start+pixels,float(i+1)/steps))
		await physics_frame
	adult.end_touch(91,true)

func run()->void:
	var pref_backup:String=""
	if FileAccess.file_exists("user://gameplay_ui.cfg"):
		pref_backup=FileAccess.get_file_as_string("user://gameplay_ui.cfg")
	var g=Game.instantiate()
	var test_path:="user://piece-entry-%d"%OS.get_process_id()
	g.pose_library=preload("res://rig/active/pose_library.gd").new(test_path+"-poses.cfg")
	g.customizations.path=test_path+"-muscles.cfg"
	g.preferences.clear()
	root.add_child(g)
	await occupy(220)
	check(g.ready_to_pose,"jogo inicia")
	if g.positions.id!="free":
		g.select_position("free")
		await occupy(20)
	var adult:Node=g.adult

	# 1. Estado inicial não inserido, alinhado ao alvo e sem satisfação ----
	check(adult.model_scene!=null,"peça usa geometria customizada (penis_burnice.glb)")
	check(adult.form.get_child_count()>0,"malha da peça foi instanciada em Form")
	for pos in ["oral","low_front","rear","chair","stand_lean","prone"]:
		adult.satisfaction=0.
		g.select_position(pos)
		await wait_pose(g,pos)
		await occupy(6)
		var kind:String=g.positions.primary()
		var z:Dictionary=adult._zone(kind)
		var target:Vector3=adult.anchor(kind)
		var tip_p:Vector3=adult.tip.global_position
		var dir:Vector3=-adult.pivot.global_basis.z.normalized()
		var to_target:Vector3=(target-tip_p).normalized()
		var dot_aim:float=dir.dot(to_target)
		var entry:float=adult.ORAL_ENTRY if kind=="oral" else adult.VAGINAL_ENTRY
		print("INICIAL ",pos," kind=",kind," depth=",snapped(float(z.depth),0.001)," lat=",snapped(float(z.lateral),0.001)," dot=",snapped(dot_aim,0.001)," real=",adult._real_contact(kind)," sat=",snapped(adult.satisfaction,0.01))
		check(float(z.depth)<entry,pos+" começa fora da cavidade (depth %.3f)"%float(z.depth))
		check(not adult._real_contact(kind),pos+" não começa com contato efetivo dentro")
		check(adult.satisfaction==0.,pos+" não contabiliza satisfação antes da inserção")
		if pos=="oral":
			check(float(z.lateral)<.05,pos+" começa alinhada na entrada oral")
		else:
			check(dot_aim>.95,pos+" começa apontando diretamente para o volume alvo (dot %.3f)"%dot_aim)

	# 2. Inserção manual pelo jogador (ATTACHED) e trava fora da cavidade ---
	for pos in ["rear","chair","oral","low_front"]:
		adult.satisfaction=0.
		g.select_position(pos)
		await wait_pose(g,pos)
		await occupy(6)
		var kind:String=g.positions.primary()
		check(not adult._real_contact(kind),pos+" manual: começa fora")
		check(adult.satisfaction==0.,pos+" manual: satisfação zerada antes")
		var axis:Vector2=adult._depth_axis()
		await drag_attached(g,adult,axis*220.,28)
		await occupy(12)
		var z_in:Dictionary=adult._zone(kind)
		print("MANUAL IN ",pos," depth=",snapped(float(z_in.depth),0.001)," real=",adult._real_contact(kind)," sat=",snapped(adult.satisfaction,0.01))
		check(adult._real_contact(kind),pos+" manual: arrastar insere no volume alvo")
		check(adult.satisfaction>0.5,pos+" manual: satisfação só sobe depois de inserir (%.2f)"%adult.satisfaction)
		await drag_attached(g,adult,-axis*240.,20)
		await occupy(6)
		var sat_after_out:float=adult.satisfaction
		await occupy(30)
		print("MANUAL OUT ",pos," depth=",snapped(float(adult._zone(kind).depth),0.001)," real=",adult._real_contact(kind)," sat=",snapped(sat_after_out,0.01),"->",snapped(adult.satisfaction,0.01))
		check(not adult._real_contact(kind),pos+" manual: puxar para fora sai da cavidade")
		check(adult.satisfaction<=sat_after_out+.001,pos+" manual: satisfação não sobe após sair")
	# 3. Sem peça solta (S25 round 4): não há mais estado DETACHED --------
	check(not adult.has_method("detach"),"sem detach()")
	check(not adult.has_method("reattach"),"sem reattach()")
	check(not adult.has_method("toggle_attach"),"sem toggle_attach()")
	# A inserção manual engajada na cadeira já é a seção 2; aqui só o
	# fato de o agarrar não dar salto: o tip fica onde estava ao agarrar.
	adult.satisfaction=0.
	g.select_position("chair")
	await wait_pose(g,"chair")
	await occupy(6)
	var tip_px:Vector2=g.camera.unproject_position(adult.tip.global_position)
	var base_px:Vector2=g.camera.unproject_position(adult.pivot.global_position)
	var grab_px:Vector2=(tip_px+base_px)*.5
	var before_tip:Vector3=adult.tip.global_position
	check(adult.begin_penis_touch(92,grab_px),"agarrar a haste engajada na cadeira")
	check(adult.aim_grab,"o agarrar engajado é mira, não grip solto")
	await occupy(4)
	check(adult.tip.global_position.distance_to(before_tip)<.04,"agarrar a haste engajada não dá salto")
	adult.end_touch(92,true)
	await occupy(10)

	# 4. Inserção automática pela ação da personagem (composer e autonomia) -
	adult.satisfaction=0.
	g.select_position("chair")
	await wait_pose(g,"chair")
	await occupy(100)
	check(not adult._real_contact("vaginal"),"cadeira após transição ainda espera fora antes da ação")
	check(adult.satisfaction==0.,"satisfação segue zero antes da ação da personagem")
	var act:Dictionary=g.request_action("flex",true)
	check(bool(act.get("accepted",false)),"ação cíclica aceita na cadeira")
	await occupy(140)
	var z_act:Dictionary=adult._zone("vaginal")
	print("AUTO ACAO chair depth=",snapped(float(z_act.depth),0.001)," real=",adult._real_contact("vaginal")," sat=",snapped(adult.satisfaction,0.01))
	check(adult._real_contact("vaginal"),"ação da personagem insere automaticamente na cavidade genital")
	check(adult.satisfaction>0.5,"ação da personagem contabiliza satisfação depois da inserção")
	g.request_action("flex",false)

	# Autonomia parada na oral
	adult.satisfaction=0.
	g.select_position("oral")
	await wait_pose(g,"oral")
	await occupy(6)
	# S25 round 2: a satisfação é zerada DEPOIS da troca — durante o
	# fade-out a pose antiga (chair, peça inserida pelo flex) continua
	# ativa e a satisfação dela ainda rende (~3,5) até a troca no
	# preto; zerar antes da troca media o resíduo da chair, não o
	# início da oral. O que a oral tem de garantir é começar fora
	# (sem contato real); a contagem da autonomia vem depois.
	adult.satisfaction=0.
	check(not adult._real_contact("oral") and adult.satisfaction==0.,"oral começa fora e sem satisfação")
	await occupy(280)
	print("AUTO ORAL depth=",snapped(float(adult._zone("oral").depth),0.001)," real=",adult._real_contact("oral")," sat=",snapped(adult.satisfaction,0.01))
	check(adult._real_contact("oral"),"autonomia oral insere automaticamente")
	check(adult.satisfaction>0.5,"autonomia oral contabiliza satisfação após entrar")

	# 5. Bloqueio de região dos olhos/nariz na oral (não aceita contato/satisfação acima da boca)
	# S25 round 4: sem peça solta, o bloqueio é medido na geometria da
	# zona — o tip acima da boca, na região dos olhos, cai fora da caixa
	# oral e não conta como penetração nem acumula satisfação.
	adult.satisfaction=0.
	g.select_position("free")
	await wait_pose(g,"free")
	await occupy(6)
	var mouth_point:Vector3=adult.anchor("oral")
	var head_up:Vector3=adult._bone_frame("head").basis.y.normalized()
	var eye_point:Vector3=mouth_point+head_up*.12*float(g.core.leg)
	var forward:Vector3=-adult.pivot.global_basis.z.normalized()
	adult.pivot.global_position=eye_point-forward*adult.tip.position.length()
	var z_eye:Dictionary=adult._zone("oral")
	print("EYE REGION TEST up=",snapped(float(z_eye.get("up",0.)),0.001)," depth=",snapped(float(z_eye.depth),0.001)," contact=",adult.contact," real=",adult._real_contact("oral")," sat=",snapped(adult.satisfaction,0.01))
	check(float(z_eye.get("up",0.))>adult.ORAL_UP_LIMIT,"o tip está na região dos olhos")
	check(not adult._oral_box_ok(z_eye,1.0),"região dos olhos cai fora da caixa oral")
	check(not adult._real_contact("oral"),"região dos olhos não conta como penetração oral")
	check(adult.contact!="oral","região dos olhos não ativa contato oral")
	# S25 round 4 (fechamento): a satisfacao acumulada na transicao
	# oral->livre (a peca fica em contato oral ~20 ticks apos sair da
	# posicao) nao pertence a regiao dos olhos — zerar aqui isola a
	# medida dos 35 ticks seguintes; a barra (== 0) nao muda.
	adult.satisfaction=0.
	await occupy(35)
	check(adult.satisfaction==0.,"região dos olhos não acumula satisfação")
	await occupy(10)

	g.select_position("free")
	g.free()
	for suffix in ["-poses.cfg","-muscles.cfg"]:DirAccess.remove_absolute(test_path+suffix)
	if pref_backup!="":
		var f:=FileAccess.open("user://gameplay_ui.cfg",FileAccess.WRITE)
		if f!=null:f.store_string(pref_backup)
	print("Inserção inicial · falhas ",failures.size()," ",failures)
	for item in failures:print(" - ",item)
	quit(0 if failures.is_empty() else 1)
