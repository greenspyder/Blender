extends SceneTree
## Chair_lean depreciada (S25 round 4, decisão do dono, ZIP e94a5d2):
## o registro continua completo, mas a posição não é jogável por nenhum
## caminho. Mesmo padrão da D5/Surface (surface_deprecation_test).
## Não valida Android.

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
	var test_path:="user://chairlean-deprecation-%d"%OS.get_process_id()
	g.pose_library=preload("res://rig/active/pose_library.gd").new(test_path+"-poses.cfg")
	g.customizations.path=test_path+"-muscles.cfg"
	root.add_child(g)
	await occupy(220)
	check(g.ready_to_pose,"jogo inicia")
	# O boot pode restaurar a posição de um save anterior; partir de livre.
	g.select_position("free")
	await wait_pose(g,"free")
	check(g.positions.id=="free","o teste parte de livre")
	# Registro preservado: list() continua completo, com a chair_lean.
	var keys:Array=g.positions.list()
	check(keys.size()==10,"o registro continua com as dez posições (nove + chair_lean, variante N3/R6)")
	check(keys.has("chair_lean"),"a chair_lean continua no registro")
	check(g.positions.is_deprecated("chair_lean"),"a chair_lean está marcada como depreciada")
	for key in keys:
		if key not in ["surface","chair_lean"]:check(not g.positions.is_deprecated(key),key+" não está depreciada")
	var playable:Array=g.positions.list_playable()
	check(playable.size()==8,"a lista jogável tem oito posições (surface e chair_lean fora)")
	check(not playable.has("chair_lean"),"a lista jogável exclui a chair_lean")
	check(not playable.has("surface"),"a lista jogável exclui a surface")
	# Menu: o botão da chair_lean existe, desabilitado e marcado.
	var buttons:Array=g.interface.actions.positions
	check(buttons.size()==10,"o menu tem os dez botões")
	var idx:int=keys.find("chair_lean")
	check(idx>=0,"a chair_lean tem botão no menu")
	if idx>=0 and buttons.size()>idx:
		var b:Button=buttons[idx]
		check(b.disabled,"o botão da chair_lean está desabilitado")
		check(str(b.text).contains("depreciada"),"o botão da chair_lean diz depreciada")
		for i in buttons.size():
			if keys[i] not in ["surface","chair_lean"]:check(not buttons[i].disabled,"o botão de "+str(keys[i])+" continua habilitado")
	# Seleção direta rejeitada nos dois níveis, sem perturbar a corrente.
	g.select_position("chair_lean")
	check(g.positions.id=="free","select_position rejeita a chair_lean")
	g.positions.select("chair_lean")
	check(g.positions.id=="free","o registro rejeita a chair_lean")
	g.select_position("chair")
	await wait_pose(g,"chair")
	check(g.positions.id=="chair","a cadeira continua selecionável")
	g.select_position("chair_lean")
	check(g.positions.id=="chair","rejeitar a chair_lean não troca a posição corrente")
	# Base 6 ("Ajoelhada", a da variante) sobrevive, independente da posição.
	g.select_base(6)
	check(g.composer.base==6,"a base 6 continua selecionável")
	# Save antigo com chair_lean cai em "free" na restauração.
	var cfg:=ConfigFile.new()
	cfg.set_value("camera","position","chair_lean")
	cfg.save("user://gameplay_ui.cfg")
	var g2=Game.instantiate()
	g2.pose_library=preload("res://rig/active/pose_library.gd").new(test_path+"-poses2.cfg")
	g2.customizations.path=test_path+"-muscles2.cfg"
	root.add_child(g2)
	await occupy(220)
	check(g2.ready_to_pose,"o segundo jogo inicia")
	check(g2.positions.id=="free","o save com chair_lean restaura em livre")
	print("Depreciação chair_lean · ",failures.size())
	for item in failures:print(" - ",item)
	quit(0 if failures.is_empty() else 1)
