extends SceneTree
## Teste SceneTree dos controles 0.2 (frente 6, integrado frente 2
## 2026-12-16): logica pura, sem palco.
## Encerra sozinho com codigo 0 (passou) / 1 (falhou).

const Controles := preload("res://ui/menu_v2/controles_02.gd")

var _fails := 0


func _check(nome: String, cond: bool) -> void:
	if cond:
		print("PASS ", nome)
	else:
		_fails += 1
		print("FAIL ", nome)


func _init() -> void:
	var c = Controles.new()
	c.reset_piece_to_engaged()

	# Projecao: arraste lateral ao eixo nao move nada.
	_check("lateral descartado",
		absf(Controles.drag_delta(Vector2(0, 240), Vector2.RIGHT)) < 0.0001)
	_check("eixo cheio = 1",
		absf(Controles.drag_delta(Vector2(240, 0), Vector2.RIGHT) - 1.0) < 0.0001)

	# Nadegas por lado: um lado so nao escancara o morph (min).
	c.drag_buttock("l", Vector2(240, 0), Vector2.RIGHT)
	c.update(10.0)
	_check("banda L aberta, R fechada", c.buttock["l"]["value"] == 1.0
		and c.buttock["r"]["value"] == 0.0)
	_check("morph fechado com um lado so", c.opening_morph() == 0.0)
	c.drag_buttock("r", Vector2(240, 0), Vector2.RIGHT)
	c.update(10.0)
	_check("morph aberto com os dois lados", c.opening_morph() == 1.0)
	_check("rolamento espelhado sem afundar",
		c.buttock_roll("l") < 0.0 and c.buttock_roll("r") > 0.0)

	# Taxa: valor persegue o alvo, nao salta.
	var c2 = Controles.new()
	c2.drag_buttock("l", Vector2(240, 0), Vector2.RIGHT)
	c2.update(0.04) # 2,5/s * 0,04 = 0,1
	_check("taxa limita o salto", absf(c2.buttock["l"]["value"] - 0.1) < 0.001)
	# Soltar nao reseta: sem arraste, valor fica.
	c2.update(0.0)
	_check("soltar mantem valor", absf(c2.buttock["l"]["value"] - 0.1) < 0.001)

	# Seios: faixa de contato, giro p/ centro espelhado, volume.
	var c3 = Controles.new()
	c3.drag_breast("l", Vector2(24, 0), Vector2.RIGHT) # 0,1 < faixa 0,2
	c3.update(10.0)
	_check("aperto dentro da faixa nao le", c3.breast_squeeze("l") == 0.0)
	c3.drag_breast("l", Vector2(240, 0), Vector2.RIGHT)
	c3.drag_breast("r", Vector2(240, 0), Vector2.RIGHT)
	c3.update(10.0)
	_check("aperto cheio dos dois lados",
		c3.breast_squeeze("l") == 1.0 and c3.breast_squeeze("r") == 1.0)
	_check("giro espelhado p/ centro",
		c3.breast_turn("l") > 0.0 and c3.breast_turn("r") < 0.0)
	_check("volume cresce no aperto", c3.breast_scale("l").x > 1.0)
	_check("mao dele vai p/ dentro e fecha",
		c3.male_hand_offset("breast", "l").x < 0.0
		and c3.male_hand_curl("breast", "l") > 0.0)

	# Peca: parte engajada, limites duros, resistencia na entrada.
	_check("peca parte engajada (0 mm)", absf(c.piece_depth_m()) < 0.0001)
	c.drag_piece(Vector2(2400, 0), Vector2.RIGHT)
	c.update(10.0)
	_check("limite dentro +68 mm", absf(c.piece_depth_m() - 0.068) < 0.0001)
	c.drag_piece(Vector2(-4800, 0), Vector2.RIGHT)
	c.update(10.0)
	_check("limite fora -124 mm", absf(c.piece_depth_m() + 0.124) < 0.0001)
	var livre = Controles.new()
	livre.reset_piece_to_engaged()
	livre.drag_piece(Vector2(120, 0), Vector2.RIGHT, 0.0, 1.0)
	var entrada = Controles.new()
	entrada.reset_piece_to_engaged()
	entrada.drag_piece(Vector2(120, 0), Vector2.RIGHT, 6.0, 0.0)
	_check("entrada+grossura resistem (ganho menor)",
		entrada.piece["target"] < livre.piece["target"])

	# Frente final: nascimento engajado sem reset do palco +
	# toque sem arraste nao rouba ciclo/manual.
	var novo = Controles.new()
	_check("nasce engajada sem reset", absf(novo.piece_depth_m()) < 0.0001
		and absf(float(novo.piece["value"]) - novo.piece_axis_at_engaged()) < 0.0001)
	novo.drag_buttock("l", Vector2.ZERO, Vector2.RIGHT)
	novo.drag_piece(Vector2(0, 240), Vector2.RIGHT) # so lateral
	_check("toque sem arraste nao vira manual",
		not novo.opening_manual and not novo.piece_manual)
	novo.drag_buttock("x", Vector2(240, 0), Vector2.RIGHT)
	_check("lado invalido ignorado", not novo.opening_manual)

	# Contato macio/agarre: mao dele acompanha a banda p/ fora e
	# fecha ao abrir (espelhado por lado); fechada, sem offset/curl.
	_check("mao dele abre com a banda e fecha",
		c.male_hand_offset("buttock", "l").x > 0.0
		and c.male_hand_offset("buttock", "r").x < 0.0
		and c.male_hand_curl("buttock", "l") > 0.0)
	var fechado = Controles.new()
	_check("sem abertura mao dele nao mexe",
		fechado.male_hand_offset("buttock", "l") == Vector3.ZERO
		and fechado.male_hand_curl("buttock", "l") == 0.0)

	print("controles_02: %d falhas" % _fails)
	quit(1 if _fails > 0 else 0)
