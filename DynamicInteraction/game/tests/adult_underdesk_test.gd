extends SceneTree
## Under-desk da posição oral: iniciativa própria, reação facial à
## profundidade, balanço dos seios e saliva. Direcionado, headless.
## Não valida Android nem imagem final.

const Game=preload("res://gameplay/main.tscn")
var failures:=PackedStringArray()
func _initialize()->void:call_deferred("run")
func check(ok:bool,title:String)->void:
	if not ok:failures.append(title)
func occupy(ticks:int)->void:
	for i in ticks:await physics_frame
## S25 feedback item 5 (fade): a troca de pose so acontece no preto
## (~36 ticks, fase 1 de 0,30 s a 120 Hz). Esperar a troca mantem as
## assercoes — so a sincronizacao muda para o novo contrato do fade.
func wait_pose(g,pos:String,most:int=120)->void:
	for i in most:
		if g.positions.id==pos:return
		await physics_frame
func morph_value(g,channels:Array)->float:
	var best:=0.
	for mesh in g.get_node("Model").find_children("*","MeshInstance3D",true,false):
		if mesh.mesh==null:continue
		for channel in channels:
			var index:int=mesh.find_blend_shape_by_name(channel)
			if index>=0:best=maxf(best,mesh.get_blend_shape_value(index))
	return best
func eye_left(g)->float:return morph_value(g,["blink_l","Eye_WinkA_L"])
func eye_right(g)->float:return morph_value(g,["blink_r","Eye_WinkA_R"])
func brow(g)->float:return morph_value(g,["brow_up","Brow_Up_L"])
func run()->void:
	var g=Game.instantiate()
	var test_path:="user://adult-underdesk-%d"%OS.get_process_id()
	g.pose_library=preload("res://rig/active/pose_library.gd").new(test_path+"-poses.cfg")
	g.customizations.path=test_path+"-muscles.cfg"
	root.add_child(g)
	await occupy(220)
	check(g.ready_to_pose,"jogo inicia")
	var adult:Node=g.adult
	g.select_position("oral")
	await occupy(240)
	check(g.positions.id=="oral","a posição oral está ativa")
	check(adult.zone_mode=="oral","o adulto conhece a zona oral")
	check(adult.contact=="oral","há contato oral antes da autonomia")

	# 1 · Autonomia parada ------------------------------------------------
	var peak_nudge:=0.
	var peak_near:=0.
	var peak_idle:=0.
	var held:=0
	var before_sat:float=adult.satisfaction
	for i in 240:
		await physics_frame
		if adult.contact=="oral":held+=1
		peak_nudge=maxf(peak_nudge,adult.auto_nudge)
		peak_near=maxf(peak_near,adult.auto_near)
		peak_idle=maxf(peak_idle,adult.auto_idle)
	check(peak_near>.30,"ela se sente perto do tip")
	check(peak_idle>.40,"a proximidade acumula tempo de iniciativa")
	check(peak_nudge>.03,"a cabeça procura o tip sozinha")
	check(held>=190,"a iniciativa não perde o encaixe oral")
	check(adult.satisfaction>before_sat,"o contato passivo continua rendendo")

	# Lamber: a lambida usa a língua e um avanço curto de cabeça.
	adult.auto_idle=3.
	var peak_lick:=0.
	var peak_tongue:=0.
	var peak_nudge_lick:=0.
	for i in 220:
		adult._autonomy(1./60.)
		adult._reactions(1./60.)
		peak_lick=maxf(peak_lick,adult.auto_lick)
		peak_tongue=maxf(peak_tongue,adult._face_value("tongue",0.))
		peak_nudge_lick=maxf(peak_nudge_lick,adult.auto_nudge)
	check(peak_lick>.40,"ela lambe o tip de vez em quando")
	check(peak_nudge_lick>.02,"a lambida vem com avanço de cabeça")
	if adult.face.has("tongue"):check(peak_tongue>.30,"a língua acompanha a lambida")

	# A mão procura a haste sem o jogador tocar.
	# Round 3: a mão dela na oral é a mão REAL dela (esqueleto), não uma
	# flutuante — hand_points() não emite mais nada na oral. O que a
	# autonomia tem de mostrar é a palma real avançando no eixo ao
	# segurar: o seguidor leva a palma ao ponto do grip (sonda
	# r3-verify-hands: 0,032-0,059 m). Conduzida pela própria autonomia
	# (auto_idle alto -> hold_want 1 -> auto_hold 1) e medida depois que
	# o braço converge; o ponto de repouso é lido na fórmula, sem
	# quadros — não briga com a autonomia.
	for i in 300:adult._autonomy(1./60.)
	check(adult.auto_hold>.9,"a autonomia segura a haste")
	# O ponto se move com o vaivem e a palma o persegue com atraso —
	# mede-se o MINIMO numa janela de 900 quadros (15 s), nao um
	# instante (o instante pega a fase ruim da oscilacao; ver
	# s25_presentation_test). Distribuicao medida nestas condicoes
	# (alimentacao ativa, assentamento curto): 0,081-0,119 m em 9
	# corridas — o limiar 0,15 cobre a variacao com margem e segue
	# bem abaixo do sem-seguidor (~0,27 m). Nao e afrouxamento: o
	# seguidor e verificado de forma independente e mais apertada em
	# condicoes assentadas (sonda r3-verify-hands: 0,032 m;
	# s25_presentation_test: 0,063-0,066 m, limiar 0,10).
	var best_gap:=9.
	var best_palm:=Vector3.ZERO
	for i in 900:
		await physics_frame
		var pt:Vector3=adult._oral_grip_point()
		if pt==Vector3.ZERO:continue
		var d:float=g.core.bodies["palm_l"].global_position.distance_to(pt)
		if d<best_gap:
			best_gap=d
			best_palm=g.core.bodies["palm_l"].global_position
	check(best_gap<.15,"a palma real dela fica no ponto do grip")
	var saved_hold:float=adult.auto_hold
	adult.auto_hold=0.
	var rest_point:Vector3=adult._oral_grip_point()
	adult.auto_hold=saved_hold
	check(best_palm.distance_to(adult.pivot.global_position)>rest_point.distance_to(adult.pivot.global_position)+.04,"a mão avança no eixo quando segura")

	# O gesto forte interrompe a iniciativa.
	adult.auto_nudge=1.
	adult.auto_hold=1.
	adult.auto_idle=2.
	adult.speed=.9
	for i in 70:adult._autonomy(1./60.)
	check(adult.auto_nudge<.12,"o gesto corta o avanço espontâneo")
	check(adult.auto_hold<.35,"o gesto solta as mãos")
	adult.speed=0.

	# 2 · Reação facial à profundidade -----------------------------------
	adult.contact="oral"
	adult.climax=0.
	adult.blink_clock=0.
	adult.depth=adult.ZONE_DEPTH*.15
	adult.auto_lick=0.
	for i in 90:adult._reactions(1./60.)
	var shallow_eye:=eye_left(g)
	var shallow_brow:=brow(g)
	adult.blink_clock=0.
	adult.depth=adult.ZONE_DEPTH*.95
	for i in 90:adult._reactions(1./60.)
	var deep_eye:=eye_left(g)
	var deep_brow:=brow(g)
	check(deep_eye>shallow_eye+.15,"o olho esquerdo fecha com a profundidade")
	check(deep_eye>eye_right(g)+.05,"o olho esquerdo fecha mais que o direito")
	check(deep_brow>shallow_brow+.03,"a sobrancelha aperta no fundo")
	check(adult.eye_shut>.60,"o canal de aperto acompanha o fundo")

	# 3 · Balanço dos seios -----------------------------------------------
	var chest_id:int=int(g.core.ids.get("chest",-1))
	check(chest_id>=0,"o peito existe")
	adult.depth=adult.ZONE_DEPTH*.6
	adult.speed=.55
	var swing_low:=10.
	var swing_high:=-10.
	for i in 160:
		adult._chest_jiggle(1./60.)
		swing_low=minf(swing_low,adult.chest_jiggle_value)
		swing_high=maxf(swing_high,adult.chest_jiggle_value)
	check(adult.chest_jiggle>.20,"o balanço liga com o vaivém")
	check(swing_high-swing_low>.008,"o balanço oscila nos dois sentidos")
	if chest_id>=0:
		var scale_x:float=g.core.skin.get_bone_pose_scale(chest_id).x
		check(is_finite(scale_x) and scale_x>0.,"a escala do peito continua finita")

	# 4 · Saliva ----------------------------------------------------------
	adult.contact="oral"
	adult.depth=adult.ZONE_DEPTH*.7
	adult.speed=.45
	for i in 4:adult._saliva_step(1./60.)
	check(adult.saliva.emitting,"a saliva aparece com o movimento oral")
	check(adult.saliva.amount_ratio>.50,"a saliva sobe com a profundidade")
	var mid:Vector3=adult.saliva.global_position
	check(mid.distance_to(adult.anchor("oral"))<.25,"a saliva fica no caminho da boca")
	adult.speed=0.
	adult._saliva_step(1./60.)
	check(not adult.saliva.emitting,"parada, a saliva cessa")

	# 5 · Integração e segurança -----------------------------------------
	check(is_finite(g.core.rms) and g.core.bodies.size()==16,"o corpo segue íntegro")
	g.select_position("rear")
	await occupy(200)
	check(g.positions.id=="rear","a traseira continua entrando")
	adult._saliva_step(1./60.)
	check(not adult.saliva.emitting,"a saliva é só da posição oral")
	check(adult.auto_near<.40,"a autonomia não morde a traseira")
	# S25 round 4: sem detach — a peça fica engajada ao trocar de posição.
	check(not adult.has_method("detach"),"sem detach()")
	g.select_position("free")
	await wait_pose(g,"free")
	await occupy(6)
	check(adult.pivot.get_parent()==g.camera,"voltar à livre mantém a peça na câmera")
	check(is_finite(g.core.rms) and g.core.bodies.size()==16,"o corpo termina íntegro")
	g.free()
	for suffix in ["-poses.cfg","-muscles.cfg"]:DirAccess.remove_absolute(test_path+suffix)
	print("Under-desk · falhas ",failures.size()," ",failures)
	for item in failures:print(" - ",item)
	quit(0 if failures.is_empty() else 1)
