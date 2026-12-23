extends RefCounted
## Controles do jogador 0.2 (frente 6, noite 2026-12-16; integrado
## na frente 2 de 2026-12-16 sobre f5c69ef) — logica pura: quem
## chama e o pose_stage (bolinhas por lado, input, aplicacao pos-drive).
##
## Tres controles, todos no molde HyperDeep (eixo valor/faixa):
##   - cada controle e UM eixo 1D com valor 0..1, alvo, faixa (zona
##     onde a leitura muda) e taxa maxima (o valor persegue o alvo,
##     nunca salta — resistencia como estado, nao teleporte);
##   - o arraste na tela e PROJETADO no eixo do controle: so a
##     componente ao longo do eixo conta, a lateral e descartada
##     exatamente (mesma regra da peca em linha reta, Lucas
##     2026-12-16 01:21: sentido definido, com limite);
##   - soltar NAO reseta: o valor fica onde foi solto (apoio), como
##     a perna movida da expectativa do hibrido. So o arraste de
##     volta fecha.
##
## 1) Abrir as nadegas dela (jogador): bandas L/R SEPARADAS
##    (pegar por lado e requisito). Arrastar cada banda para FORA
##    (lateral) abre; para dentro fecha. Nunca afundar: a banda
##    rola/afasta lateral (DEF-ass.L/R) e o interior e o morph
##    "opening" ja autorado (bandas partem, labios afastam,
##    interior aprofunda — igual a referencia da pose opening).
##    O morph so le depois da faixa morta inicial e e dirigido
##    pelo lado MENOS aberto (min): abrir um lado so nao escancara
##    a vagina, como na referencia (duas maos).
## 2) Apertar os seios na titjob (maos DELE, squeeze deliberado):
##    arrastar cada seio para o CENTRO aumenta o aperto daquele
##    lado; DEF-breast.L/R gira para o centro e ganha volume
##    (escala), a mao dele acompanha para dentro e fecha (curl).
##    Distinto da V-VAL-26 (espremimento nao intencional): aqui e
##    affordance deliberada, com a peca no meio.
## 3) Peca em linha reta: profundidade ao longo do eixo da haste,
##    limites do palco (fora = comprimento da haste, dentro =
##    INSERT_PAST). Faixa de resistencia na entrada do canal
##    (ganho menor) e squeeze por grossura (HyperDeep: quanto
##    mais apertado o canal, menor o ganho do arraste) usando o
##    aperto medio do internal_anatomy.gd.

const DRAG_PX_FULL := 240.0 ## px de arraste p/ percorrer o eixo inteiro
const AXIS_RATE := 2.5 ## valor/s perseguindo o alvo (sem salto)
const OPENING_DEAD_BAND := 0.12 ## faixa morta: morph so apos isto
const SQUEEZE_CONTACT_BAND := 0.20 ## faixa de contato do aperto
const PIECE_MIN_M := -0.124 ## fora: comprimento da haste (palco)
const PIECE_MAX_M := 0.068 ## dentro: INSERT_PAST (palco)
const PIECE_ENTRY_BAND := 0.15 ## fracao inicial do canal = resistencia
const PIECE_ENTRY_GAIN := 0.45

## Estado por eixo: {value, target}. Lados separados onde a regra
## manda pegar por lado (nadega/seio L e R independentes).
var buttock := {"l": _axis(), "r": _axis()}
var breast := {"l": _axis(), "r": _axis()}
var piece := _axis() ## valor 0..1 mapeado p/ [PIECE_MIN_M, PIECE_MAX_M]
var piece_manual := false ## jogador pegou a peca (sai do engajado)
var opening_manual := false ## jogador pegou uma banda (sai do ciclo dela)


## Invariante de nascimento (frente final): a peca nasce ENGAJADA
## (0 mm), nao fora (-124 mm). Antes dependia de o palco chamar
## reset_piece_to_engaged() apos criar; se a ordem mudasse, o
## primeiro arraste saltava a peca para fora. Agora nao depende.
func _init() -> void:
	piece = {"value": piece_axis_at_engaged(),
		"target": piece_axis_at_engaged()}


static func _axis() -> Dictionary:
	return {"value": 0.0, "target": 0.0}


## Projecao do arraste no eixo (tela): devolve o delta de valor.
## A componente perpendicular e descartada por construcao.
static func drag_delta(drag_px: Vector2, axis_screen: Vector2) -> float:
	if axis_screen.length_squared() < 0.0001:
		return 0.0
	return drag_px.dot(axis_screen.normalized()) / DRAG_PX_FULL


func _push(axis: Dictionary, delta: float) -> void:
	axis["target"] = clampf(float(axis["target"]) + delta, 0.0, 1.0)


## Arrastar banda: axis_screen aponta do centro p/ fora daquele lado
## (o palco calcula a partir das bolinhas/centro na tela).
func drag_buttock(side: String, drag_px: Vector2, axis_screen: Vector2) -> void:
	if not buttock.has(side):
		return
	var delta := drag_delta(drag_px, axis_screen)
	if absf(delta) < 0.0001:
		return ## toque sem arraste: nao rouba o ciclo dela
	opening_manual = true
	_push(buttock[side], delta)


## Arrastar seio: axis_screen aponta do seio p/ o centro (para dentro
## aumenta o aperto deliberado).
func drag_breast(side: String, drag_px: Vector2, axis_screen: Vector2) -> void:
	if not breast.has(side):
		return
	_push(breast[side], drag_delta(drag_px, axis_screen))


## Arrastar peca: axis_screen = eixo da haste na tela (base->ponta,
## aprofundar positivo). squeeze_mm = aperto medio do canal
## (internal_anatomy.mean_squeeze * 1000); depth01 = profundidade
## atual no canal (0 fora). Resistencia: entrada + grossura.
func drag_piece(drag_px: Vector2, axis_screen: Vector2,
		squeeze_mm: float = 0.0, depth01: float = 1.0) -> void:
	if absf(drag_delta(drag_px, axis_screen)) < 0.0001:
		return ## toque sem arraste: peca segue engajada no ciclo
	piece_manual = true
	var gain := 1.0 / (1.0 + maxf(squeeze_mm, 0.0) * 0.08)
	if depth01 < PIECE_ENTRY_BAND:
		gain *= PIECE_ENTRY_GAIN
	# O eixo da peca tem curso total (max-min); o delta de valor e
	# proporcional, entao o mesmo arraste le igual nas tres frentes.
	_push(piece, drag_delta(drag_px, axis_screen) * gain)


## Avanca todos os eixos em direcao ao alvo com taxa limitada.
func update(delta: float) -> void:
	var step := AXIS_RATE * maxf(delta, 0.0)
	for group in [buttock, breast]:
		for side in group.keys():
			_advance(group[side], step)
	_advance(piece, step)


func _advance(axis: Dictionary, step: float) -> void:
	var v := float(axis["value"])
	var t := float(axis["target"])
	axis["value"] = clampf(t, v - step, v + step)


## Morph "opening" do jogador: dirigido pelo lado menos aberto,
## apos a faixa morta. 0 = fechada, 1 = aberta como a referencia.
func opening_morph() -> float:
	var m := minf(float(buttock["l"]["value"]), float(buttock["r"]["value"]))
	return clampf((m - OPENING_DEAD_BAND) / (1.0 - OPENING_DEAD_BAND), 0.0, 1.0)


## Rolamento lateral de cada banda (rad, DEF-ass): para fora, sem
## afundar. Sinal MEDIDO na sonda de eixos (frente 2, 2026-12-16):
## DEF-ass.L fica em +x e o Y local dele aponta ~-Z no mundo, entao
## angulo positivo move a massa abaixo do osso para -x (para DENTRO
## no lado L). Para a banda rolar para fora: L negativo, R positivo
## (o patch da frente 6 tinha o sinal invertido).
func buttock_roll(side: String, phys_value := -1.0, amp := 1.0) -> float:
	var sign := -1.0 if side == "l" else 1.0
	# 0.0.5: valor fisico (mola de contato) quando o palco passa.
	var v := phys_value if phys_value >= 0.0 else float(buttock[side]["value"])
	return sign * 0.10 * amp * clampf(v, 0.0, 1.0)


## Aperto de cada seio apos a faixa de contato (0..1).
func breast_squeeze(side: String, phys_value := -1.0) -> float:
	var v := phys_value if phys_value >= 0.0 else float(breast[side]["value"])
	return clampf((v - SQUEEZE_CONTACT_BAND) / (1.0 - SQUEEZE_CONTACT_BAND), 0.0, 1.0)


## Giro do seio p/ o centro (rad, DEF-breast) + escala de volume.
## Sinal MEDIDO na sonda (frente 2): DEF-breast.L em +x, Y local
## ~baixo/frente; angulo positivo move a massa da frente para -x
## (centro no lado L). L positivo, R negativo — invertido vs patch.
func breast_turn(side: String, phys_value := -1.0) -> float:
	var sign := 1.0 if side == "l" else -1.0
	return sign * 0.20 * breast_squeeze(side, phys_value)


func breast_scale(side: String, phys_value := -1.0) -> Vector3:
	var s := breast_squeeze(side, phys_value)
	# Amplitude julgada no render (frente 2): 0,12 rad/8% nao lia
	# como aperto deliberado; 0,20 rad + volume maior le sem cratera.
	return Vector3(1.0 + 0.14 * s, 1.0 - 0.06 * s, 1.0 + 0.10 * s)


## Mao dele acompanha: deslocamento (m, espaco do palco) e curl
## extra (rad) por controle. Nadega: mao para fora com a banda.
## Seio: mao para dentro com o aperto. Fechar ao agarrar (regra
## das maos: ao agarrar, fecham como no Menu V1).
func male_hand_offset(control: String, side: String) -> Vector3:
	var sign := 1.0 if side == "l" else -1.0
	if control == "buttock":
		return Vector3(sign * 0.06 * float(buttock[side]["value"]), 0.0, 0.0)
	if control == "breast":
		# Frente 7 (render medido): maos dele nasciam a +-233 mm,
		# 95 mm abaixo do osso do seio (+-91 mm) — longe demais e o
		# aperto cheio (+-148 mm, so em x) so encostava parcial.
		# Agora nascem perto (35 mm p/ dentro, 15 mm p/ cima, sem
		# aperto: seio em repouso H16, mao sem deformar) e o aperto
		# leva a mao p/ dentro/cima/frente ate o contato na lateral
		# do seio (total 105/45/25 mm, punho a +-128 mm no cheio).
		# malha65/71: punho nasce mais baixo/largo/recuado
		# (+-390 mm, y 0,96, sem aperto, antebraco nao cruza os
		# seios dela); aperto cheio sobe +470 mm e avanca a
		# +-105 mm/y 1,445 = contato na
		# lateral do seio (osso +-91 mm, y 1,449 medidos no palco).
		var sq := breast_squeeze(side)
		# malha84: punho nasce 40mm mais largo/baixo (titjob centro alto);
		# aperto compensa +40/+40 p/ mesmo contato cheio.
		return Vector3(-sign * (0.035 + 0.290 * sq),
			0.015 + 0.510 * sq, 0.005 - 0.060 * sq)
	return Vector3.ZERO


func male_hand_curl(control: String, side: String) -> float:
	if control == "buttock":
		return 0.35 * float(buttock[side]["value"])
	if control == "breast":
		return 0.20 * breast_squeeze(side) # base em concha no palco (frente 7) + este fechamento = agarre sem garra
	return 0.0


## Profundidade da peca (m) p/ set_piece_depth do palco: valor do
## eixo mapeado nos limites duros. Fora do manual, 0 (engajada).
func piece_depth_m() -> float:
	if not piece_manual:
		return 0.0
	return lerpf(PIECE_MIN_M, PIECE_MAX_M, float(piece["value"]))


## Valor inicial do eixo da peca = profundidade 0 (engajada), para
## o primeiro arraste partir do engajamento, nao de fora.
func piece_axis_at_engaged() -> float:
	return -PIECE_MIN_M / (PIECE_MAX_M - PIECE_MIN_M)


func reset_piece_to_engaged() -> void:
	piece["value"] = piece_axis_at_engaged()
	piece["target"] = piece_axis_at_engaged()
	piece_manual = false


## Rotulo de estado p/ a linha de status do palco (pt-BR).
func status_text() -> String:
	var parts: Array = []
	if opening_manual:
		parts.append("abertura %d%%" % roundi(opening_morph() * 100.0))
	var sq := maxf(breast_squeeze("l"), breast_squeeze("r"))
	if sq > 0.0:
		parts.append("aperto %d%%" % roundi(sq * 100.0))
	if piece_manual:
		parts.append("peca %+.0f mm" % (piece_depth_m() * 1000.0))
	return " · ".join(parts)
