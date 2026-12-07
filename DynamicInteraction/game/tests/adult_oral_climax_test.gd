extends SceneTree
## Oral dinâmico, respiração e climax da 1.4.3. Direcionado, headless.
## Não valida Android nem imagem final.

const Game=preload("res://gameplay/main.tscn")
var failures:=PackedStringArray()
func _initialize()->void:call_deferred("run")
func check(ok:bool,title:String)->void:
	if not ok:failures.append(title)
func occupy(ticks:int)->void:
	for i in ticks:await physics_frame
func morph_value(g,channel:String)->float:
	for mesh in g.get_node("Model").find_children("*","MeshInstance3D",true,false):
		if mesh.mesh==null:continue
		var index:int=mesh.find_blend_shape_by_name(channel)
		if index>=0:return mesh.get_blend_shape_value(index)
	return 0.
func mouth(g)->float:
	return maxf(morph_value(g,"mouth_open"),morph_value(g,"Mouth_Open01"))
func run()->void:
	var g=Game.instantiate()
	var test_path:="user://adult-oral-%d"%OS.get_process_id()
	g.pose_library=preload("res://rig/active/pose_library.gd").new(test_path+"-poses.cfg")
	g.customizations.path=test_path+"-muscles.cfg"
	root.add_child(g)
	await occupy(220)
	check(g.ready_to_pose,"jogo inicia")
	var adult:Node=g.adult
	var chest_id:int=int(g.core.ids.get("chest",-1))
	var rest_chest:float=adult._pose_scale("chest").x if chest_id>=0 else 1.
	# H-P4-4: o teste rodava sem zona (zone_mode=="", oral_inside nunca
	# escrito). A posição oral real estabelece a zona; o engajamento
	# encena o estado que o jogo produziria numa inserção real
	# (manual_insert>0,015 => _pose_engaged(); oral_inside == depth,
	# invariante que _oral_feeding mantém). A asserção não muda.
	g.select_position("oral")
	await occupy(300)
	check(adult.contact=="oral","o encaixe oral acontece")
	check(adult.oral_follow>0.,"a cabeça acompanha o eixo no oral")
	# S25 round 4 (fechamento): as secoes encenadas medem o canal do
	# humor (a boca vs profundidade/ritmo), nao o dent — com a peca
	# engajada o dent oral prende o morph da boca em ~0,9 e mascara
	# a variacao do humor. Limpar so o dent oral isola o canal
	# medido, como o `_resolve_reset` faz na saida do oral; as barras
	# (.12 / .02) nao mudam. O alvo tambem sai: sem ele o dent
	# re-infla a partir do alvo parado (DENT_IN_RATE) durante as
	# 80 chamadas encenadas — o `_resolve_piece` nao roda nelas.
	adult.dent_values.erase("oral")
	adult.dent_targets.erase("oral")
	adult.manual_insert=.05
	adult.manual_insert_target=.05
	# A boca cresce com a profundidade real do contato.
	adult.speed=.2
	adult.depth=.01
	adult.oral_inside=.01
	for i in 80:adult._reactions(1./60.)
	var shallow:=mouth(g)
	adult.depth=adult.ZONE_DEPTH
	adult.oral_inside=adult.ZONE_DEPTH
	for i in 80:adult._reactions(1./60.)
	var deep:=mouth(g)
	check(deep>shallow+.12,"a boca abre com a profundidade")
	# Com movimento, a abertura pulsa no ritmo da sucção. Em profundidade
	# máxima a boca fica presa no piso de abertura (.88, por desenho), sem
	# margem para pulsar — o pulso é encenado em profundidade moderada,
	# com oral_inside acompanhando (mesma invariante acima).
	adult.depth=.03
	adult.oral_inside=.03
	adult.speed=.9
	var low:=1.
	var high:=0.
	for i in 150:
		adult._reactions(1./60.)
		var value:=mouth(g)
		low=minf(low,value)
		high=maxf(high,value)
	check(high-low>.02,"a boca varia no ritmo da sucção")
	check(high<=1.001,"a boca não estoura")
	adult.speed=0.
	# Fim do encenado: a boca volta ao estado medido pelo jogo, para as
	# seções seguintes (respiração, climax, relaxar) não lerem o piso
	# da medição de profundidade nem o engajamento encenado.
	adult.oral_inside=0.
	adult.depth=0.
	adult.manual_insert=0.
	adult.manual_insert_target=0.
	# Respiração: o peito incha, oscila e a boca entreabre com a barra alta.
	adult.satisfaction=80.
	var small:=10.
	var large:=0.
	for i in 100:
		adult.step(1./60.)
		await physics_frame
		var swell:float=g.core.skin.get_bone_pose_scale(chest_id).x
		small=minf(small,swell)
		large=maxf(large,swell)
	check(adult.breath>0. and adult.breath_value>=0.,"a respiração está ativa")
	check(large>rest_chest*1.008,"o peito expande")
	check(large-small>rest_chest*.008,"a respiração oscila")
	check(is_finite(g.core.rms) and g.core.bodies.size()==16,"o corpo continua íntegro")
	# Climax.
	adult.ejaculation=0.
	adult.climax=0.
	adult.satisfaction=0.
	adult.contact="oral"
	adult._ejaculate()
	check(adult.climax>0. and adult.shudder>0.,"o climax arma expressão e tremor")
	check(adult.spray.emitting,"o jato de partículas liga")
	var marks:=0
	for drop in adult.cum_drops:
		if drop.node.visible:marks+=1
	check(marks>6,"há manchas de climax no corpo")
	var low_marks:=0
	for i in 70:adult._reactions(1./60.)
	check(mouth(g)>.7,"a boca escancara no climax")
	var before_pelvis:Vector3=g.core.bodies.pelvis.global_position
	for i in 40:
		adult.step(1./60.)
		await physics_frame
	check(g.core.bodies.pelvis.global_position.distance_to(before_pelvis)<.6,"o tremor não arremessa o corpo")
	check(is_finite(g.core.rms),"o corpo segue finito no climax")
	for i in 250:
		adult.step(1./60.)
		await physics_frame
	check(adult.climax<=0. and adult.ejaculation<=0.,"o climax termina")
	var left:=0
	for drop in adult.cum_drops:
		if drop.node.visible:left+=1
	check(left==0,"as manchas somem")
	# Com a posição oral real, o climax termina com a peça recolocada em
	# contato oral real — e a boca fica aberta por desenho. O relaxar é
	# medido com a peça fora do contato: sair da posição encerra o
	# contato oral, e só então medir.
	g.select_position("free")
	await occupy(20)
	await occupy(30)
	check(mouth(g)<.62,"a boca relaxa depois")
	# S25 round 4 (decisão do dono): o botão Adulto e o `set_enabled`
	# sumiram — o produto é só adulto; a camada adulta não desliga.
	check(not adult.has_method("set_enabled"),"sem set_enabled")
	check(adult.get("mode_button")==null,"sem botão Adulto")
	check(adult.pivot.visible,"a peça continua visível sem desligar")
	# A escala do peito volta ao repouso ao sair da posição, sem desligar.
	await occupy(30)
	check(absf(g.core.skin.get_bone_pose_scale(chest_id).x-rest_chest)<.01,"a escala do peito volta ao repouso sem desligar")
	check(is_finite(g.core.rms) and g.core.bodies.size()==16,"o corpo termina íntegro")
	g.free()
	for suffix in ["-poses.cfg","-muscles.cfg"]:DirAccess.remove_absolute(test_path+suffix)
	print("Oral e climax · falhas ",failures.size()," ",failures)
	for item in failures:print(" - ",item)
	quit(0 if failures.is_empty() else 1)
