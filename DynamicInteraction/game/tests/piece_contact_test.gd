extends SceneTree
## R5: contato da peca — consulta compartilhada, varredura e dent.
## Gates medidos na BUBUROSTO (r5-logs/R5_PROBE_RESULTS.md §9), nunca
## copiados do sandbox (os limites da S3 eram de corpo passivo):
## G1 arraste em rajada: passo do tip <= 26 mm/tick, 0 ticks > 37 mm.
## G2 parado 120q: passo do tip <= 26 mm/tick, 0 ticks > 37 mm.
## G3 haste vs consulta: 0,0 mm de penetracao em volume nao-alvo.
## G4 o clamp de 25 mm/tick atua no movimento continuo (nao e so sorte).
## G5 R5-C6 prone em regime permanente: pelve amp media <= 42 mm em 4
## corridas independentes (R6P5_4_G5_GATE.md). O portao por corrida
## (<= 40 mm) NAO discrimina: distribuicao medida n=38, media 36,3 mm,
## DP 6,0 mm, 12/38 (31,6%) violacoes — uma falha isolada nao e
## regressao. O portao media-de-4 tem falso-positivo 1,8% e poder 92%
## contra +10 mm (bootstrap da distribuicao medida). A metrica por
## corrida continua impressa (monitoramento); o portao vive no runner
## da regressao, que roda o contato 4x e aplica a media.
## G6 custo do resolvedor < 160 us/tick (media).
## G7 fisica identica com o dent ligado/desligado (<= 1e-6 m) — provada pela
## comparacao dos logs da regressao entre C3 (sem dent) e C4 (com dent),
## nao por este teste (a oscilacao lenta auto-sustentada impede o
## diferencial dentro de uma corrida). O teste verifica o funcionamento
## do dent (alvo e morph em chair assentada).
## Uma cena so. Nao valida Android.

const Game=preload("res://gameplay/main.tscn")
const ContactQuery=preload("res://gameplay/contact_query.gd")
const POSITIONS=["chair","low_front","prone","rear","stand_lean","oral"]
var failures:=PackedStringArray()

func _initialize()->void:call_deferred("run")
func check(ok:bool,title:String)->void:
	if not ok:failures.append(title)
func occupy(ticks:int)->void:
	for i in ticks:await physics_frame

func shaft_pen(adult:Node)->Dictionary:
	var axis:Vector3=-adult.pivot.global_transform.basis.z.normalized()
	var shapes:Dictionary=ContactQuery.build(adult,axis)
	var tip:Vector3=adult.tip.global_position
	var base:Vector3=adult.pivot.global_position
	var worst_mm:=0.0
	var worst_region:=""
	for i in 9:
		var p:Vector3=tip.lerp(base,float(i)/8.)
		var r:float=ContactQuery.TIP_RADIUS if i==0 else ContactQuery.SHAFT_RADIUS
		var hit:Dictionary=ContactQuery.query_point(p,r,shapes)
		if not hit.is_empty() and float(hit["penetration"])*1000.0>worst_mm:
			worst_mm=float(hit["penetration"])*1000.0
			worst_region=String(hit.get("region",""))
	return {"mm":worst_mm,"region":worst_region}

func drag_burst(g,adult:Node,steps:int)->Dictionary:
	var tip_px:Vector2=g.camera.unproject_position(adult.tip.global_position)
	var base_px:Vector2=g.camera.unproject_position(adult.pivot.global_position)
	var start:Vector2=(tip_px+base_px)*.5
	var axis:Vector2=adult._depth_axis()
	var max_step:=0.0
	var n_over:=0
	var clamped_before:int=adult.contact_resolve_clamped
	var prev_tip:Vector3=adult.tip.global_position
	if not adult.begin_penis_touch(91,start):
		return {"ok":false,"max_step":0.0,"n_over":0,"clamped":false}
	var px:=Vector2.ZERO
	for q in steps:
		var dir:Vector2=axis if q<steps/2 else -axis
		for k in 4:
			px+=dir*40.0
			adult.drag_penis(91,start+px)
		await physics_frame
		var tip_p:Vector3=adult.tip.global_position
		var step:=tip_p.distance_to(prev_tip)
		prev_tip=tip_p
		max_step=maxf(max_step,step)
		if step>0.037:n_over+=1
	adult.end_touch(91,true)
	return {"ok":true,"max_step":max_step,"n_over":n_over,
		"clamped":adult.contact_resolve_clamped>clamped_before}

func run()->void:
	var pref_backup:String=""
	if FileAccess.file_exists("user://gameplay_ui.cfg"):
		pref_backup=FileAccess.get_file_as_string("user://gameplay_ui.cfg")
	var g=Game.instantiate()
	var test_path:="user://piece-contact-%d"%OS.get_process_id()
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
		print("Contato da peca · falhas ",failures.size()," ",failures)
		quit(1)
		return
	var adult:Node=g.adult

	# G1/G2/G3/G6: assentada + parado + arraste por posicao.
	var clamped_seen:=false
	for pos in POSITIONS:
		g.select_position(pos)
		await occupy(400)
		adult.contact_us_sum=0
		adult.contact_us_count=0
		adult.contact_resolve_clamped=0
		var worst_pen:=0.0
		var worst_region:=""
		var max_idle:=0.0
		var prev_tip:Vector3=adult.tip.global_position
		for q in 120:
			await physics_frame
			var tip_p:Vector3=adult.tip.global_position
			max_idle=maxf(max_idle,tip_p.distance_to(prev_tip))
			prev_tip=tip_p
			var s:Dictionary=shaft_pen(adult)
			if float(s["mm"])>worst_pen:
				worst_pen=float(s["mm"])
				worst_region=String(s["region"])
		var mean_us:float=float(adult.contact_us_sum)/maxf(1.0,float(adult.contact_us_count))
		print("CONTATO ",pos," parado max_passo=",snapped(max_idle*1000.0,0.1),"mm pen=",snapped(worst_pen,0.1),"mm(",worst_region,") custo=",snapped(mean_us,0.1),"us")
		check(max_idle<=0.026,pos+" G2 parado: passo do tip %.1f mm/tick"%[max_idle*1000.0])
		check(worst_pen<=0.001,pos+" G3 assentada: penetracao %.1f mm em %s"%[worst_pen,worst_region])
		check(mean_us<160.0,pos+" G6 custo %.1f us/tick"%[mean_us])
		var drag:Dictionary=await drag_burst(g,adult,20)
		check(bool(drag["ok"]),pos+" G1 arraste: toque na haste")
		var max_drag:float=float(drag["max_step"])
		var n_over:int=int(drag["n_over"])
		var pen_drag:Dictionary=shaft_pen(adult)
		print("CONTATO ",pos," arraste max_passo=",snapped(max_drag*1000.0,0.1),"mm n>37mm=",n_over," pen=",snapped(float(pen_drag["mm"]),0.1),"mm clamp=",bool(drag["clamped"]))
		check(max_drag<=0.026,pos+" G1 arraste: passo do tip %.1f mm/tick"%[max_drag*1000.0])
		check(n_over==0,pos+" G1 arraste: %d ticks acima de 37 mm"%[n_over])
		check(float(pen_drag["mm"])<=0.001,pos+" G3 arraste: penetracao %.1f mm em %s"%[float(pen_drag["mm"]),String(pen_drag["region"])])
		if bool(drag["clamped"]):clamped_seen=true
	# G4: o clamp atuou em ao menos uma rajada (o orcamento e aplicado,
	# nao so observado).
	check(clamped_seen,"G4 o clamp de 25 mm/tick atuou em ao menos uma rajada")

	# G5: R5-C6 prone em regime permanente (assentar 1200q, medir 480q).
	g.select_position("prone")
	await occupy(1200)
	var pel_min:=INF
	var pel_max:=-INF
	var dep_min:=INF
	var dep_max:=-INF
	for q in 480:
		await physics_frame
		var y:float=g.core.bodies.pelvis.global_position.y
		var d:float=float(adult._zone("vaginal").get("depth",0.))
		pel_min=minf(pel_min,y)
		pel_max=maxf(pel_max,y)
		dep_min=minf(dep_min,d)
		dep_max=maxf(dep_max,d)
	var pel_amp:float=(pel_max-pel_min)*1000.0
	var dep_amp:float=(dep_max-dep_min)*1000.0
	print("CONTATO prone regime pelve_amp=",snapped(pel_amp,0.1),"mm depth_amp=",snapped(dep_amp,0.1),"mm depth=[",snapped(dep_min*1000.0,0.1),",",snapped(dep_max*1000.0,0.1),"]mm")
	# G5 e metrica de monitoramento nesta corrida: o portao (media de 4
	# corridas <= 42 mm) vive no runner da regressao, nao aqui — o portao
	# por corrida (<= 40 mm) tinha 31,6% de falso-positivo (n=38).
	check(dep_amp>=20.0,"G5 prone: depth amp %.1f mm"%[dep_amp])

	# G7: fisica identica com o dent ligado/desligado. Nao cabe num teste de
	# uma so corrida: o corpo tem uma oscilacao lenta auto-sustentada com
	# fase que depende do historico (R3) — duas passagens nunca batem a
	# 1e-6 por assentamento. A prova e a comparacao dos logs da regressao
	# entre o commit sem dent (C3) e com dent (C4): byte-identicos
	# (R5_IMPLEMENTATION.md). Aqui so o funcionamento do dent: em chair
	# assentada o alvo vaginal chega ao cap e o morph abre.
	g.select_position("chair")
	await occupy(800)
	var dent_v:float=float(adult.dent_values.get("vaginal",0.))*1000.0
	var vag_morph:=0.0
	var vag_values:Array=adult.morph_cache.get("VaginaOpen",[])
	if not vag_values.is_empty():
		var item:Dictionary=vag_values[0]
		vag_morph=float(item["mesh"].get_blend_shape_value(int(item["index"])))
	print("CONTATO dent vaginal=",snapped(dent_v,0.1),"mm VaginaOpen=",snapped(vag_morph,0.01)," depth=",snapped(float(adult._zone("vaginal").get("depth",0.)),0.001))
	check(dent_v>=15.0,"dent vaginal atinge o estiramento da haste (%.1f mm)"%dent_v)
	check(vag_morph>=0.5,"dent abre o VaginaOpen (%.2f)"%vag_morph)

	g.select_position("free")
	g.free()
	for suffix in ["-poses.cfg","-muscles.cfg"]:DirAccess.remove_absolute(test_path+suffix)
	if pref_backup!="":
		var f:=FileAccess.open("user://gameplay_ui.cfg",FileAccess.WRITE)
		if f!=null:f.store_string(pref_backup)
	print("Contato da peca · falhas ",failures.size()," ",failures)
	for item in failures:print(" - ",item)
	quit(0 if failures.is_empty() else 1)
