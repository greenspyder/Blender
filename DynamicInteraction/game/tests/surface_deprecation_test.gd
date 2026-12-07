extends SceneTree
## Surface depreciada (Fase 2.2, decisão D5): o registro continua completo,
## mas a posição não é jogável por nenhum caminho. Não valida Android.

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

func run()->void:
	var g=Game.instantiate()
	var test_path:="user://deprecation-%d"%OS.get_process_id()
	g.pose_library=preload("res://rig/active/pose_library.gd").new(test_path+"-poses.cfg")
	g.customizations.path=test_path+"-muscles.cfg"
	root.add_child(g)
	await occupy(220)
	check(g.ready_to_pose,"jogo inicia")
	# O boot pode restaurar a posição de um save anterior; partir de livre.
	g.select_position("free")
	await wait_pose(g,"free")
	check(g.positions.id=="free","o teste parte de livre")
	# Registro preservado: list() continua completo, com a surface.
	var keys:Array=g.positions.list()
	check(keys.size()==10,"o registro continua com as dez posições (oito jogáveis + surface e chair_lean depreciadas)")
	check(keys.has("surface"),"a surface continua no registro")
	check(g.positions.is_deprecated("surface"),"a surface está marcada como depreciada")
	for key in keys:
		if key not in ["surface","chair_lean"]:check(not g.positions.is_deprecated(key),key+" não está depreciada")
	var playable:Array=g.positions.list_playable()
	check(playable.size()==8,"a lista jogável tem oito posições (surface e chair_lean fora)")
	check(not playable.has("surface"),"a lista jogável exclui a surface")
	# Menu: o botão da surface existe, desabilitado e marcado.
	var buttons:Array=g.interface.actions.positions
	check(buttons.size()==10,"o menu tem os dez botões (nove + chair_lean)")
	var idx:int=keys.find("surface")
	check(idx>=0,"a surface tem botão no menu")
	if idx>=0 and buttons.size()>idx:
		var b:Button=buttons[idx]
		check(b.disabled,"o botão da surface está desabilitado")
		check(str(b.text).contains("depreciada"),"o botão da surface diz depreciada")
		for i in buttons.size():
			if keys[i] not in ["surface","chair_lean"]:check(not buttons[i].disabled,"o botão de "+str(keys[i])+" continua habilitado")
	# Seleção direta rejeitada nos dois níveis, sem perturbar a corrente.
	g.select_position("surface")
	check(g.positions.id=="free","select_position rejeita a surface")
	g.positions.select("surface")
	check(g.positions.id=="free","o registro rejeita a surface")
	g.select_position("chair")
	await wait_pose(g,"chair")
	check(g.positions.id=="chair","a cadeira continua selecionável")
	g.select_position("surface")
	check(g.positions.id=="chair","rejeitar a surface não troca a posição corrente")
	# Base 7 ("Deitada") sobrevive, independente da posição.
	g.select_base(7)
	check(g.composer.base==7,"a base 7 continua selecionável")
	# Save antigo com surface cai em "free" na restauração.
	var cfg:=ConfigFile.new()
	cfg.set_value("camera","position","surface")
	cfg.save("user://gameplay_ui.cfg")
	var g2=Game.instantiate()
	g2.pose_library=preload("res://rig/active/pose_library.gd").new(test_path+"-poses2.cfg")
	g2.customizations.path=test_path+"-muscles2.cfg"
	root.add_child(g2)
	await occupy(220)
	check(g2.ready_to_pose,"o segundo jogo inicia")
	check(g2.positions.id=="free","o save com surface restaura em livre")
	print("Depreciação · ",failures.size())
	for item in failures:print(" - ",item)
	quit(0 if failures.is_empty() else 1)
