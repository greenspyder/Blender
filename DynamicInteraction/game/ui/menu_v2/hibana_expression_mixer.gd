class_name HibanaExpressionMixer
extends RefCounted
## Porte adaptado do mixer de expressão do facelab r1-r3 (Claude, sandbox
## genérico) para os morphs REAIS da Hibana no GLB da árvore
## (md5 236933674d7ca5a3c6724c37e8f934cf, ponta 7f95d7d4).
## Integrado 2026-12-22 sobre dd3b0733: pose_stage_core faz bind/step,
## _update_lip_ring (pose_stage.gd) aplica max(expressão, contato).
## lid_half/blink têm consumidor desde 2026-12-22: morph
## palpebra_semicerrada na fonte (olho assado tem peso zero nos
## ossos DEF-lid.*, osso não fecha olho assado). smile ganhou
## consumidor 2026-12-22 (cena neutra): morph sorriso na fonte
## (cantos da boca sobem/saem + maçã sobe, boca.fonte e Plane.011).
## brow/gaze seguem sinais sem consumidor (residual declarado).
##
## Inventário no GLB vigente: `boca_abre` + `sorriso` (mesh
## boca.fonte), `palpebra_semicerrada` + `bochecha_contato` +
## `sorriso` (mesh Plane.011). Não existe morph de sobrancelha —
## inventar preset sobre morph inexistente seria remendo de papel.
## Por isso:
##  - `boca_abre`, `palpebra_semicerrada` e `smile` (morph sorriso)
##    são dirigidos de verdade;
##  - `brow_raise`, `gaze_yaw/pitch` são SINAIS sem consumidor
##    ainda. Quem integra liga o sinal; este arquivo não finge que
##    o morph existe.
##
## Arbitragem com a física de contato (regra dura, não brigar):
## na blow_grossa quem manda em `boca_abre` é o contato
## (pose_stage.gd: mouth_phys -> set_blend_shape_value). O mixer
## NUNCA abaixa esse valor: final = max(expressão, contato).
## Fora de contato (menu, fala, bocejo) a expressão manda sozinha.
## Queixo nunca avança por aqui: só o morph da fonte abre.

const GAZE_LIMIT_DEG := 16.0 # olhar limitado (padrão provado v3/r3)
# Dose do morph de pálpebra: folha 2026-12-22, 0,35-0,55 semicerra
# com íris visível e grande; 0,75 apaga o olho (rejeitada). Sinal
# lid (expressão ou contato, máx ~0,70 na funda) escala por 0,85.
const LID_DOSE_SCALE := 0.85
const BLINK_DOSE := 0.9

# Presets combináveis: canal -> peso. Só canais declarados acima.
# Repouso semicerrado (Lucas 2026-12-27: rosto estranho por
# default; ninguem chamava set_expression no jogo, entao o
# default era palpebra 0 = olho redondo arregalado contra a
# referencia semicerrada). Neutra carrega o repouso e o mixer
# nasce nela; contato segue max por cima, surpresa abre.
const LID_REST := 0.50
const PRESETS := {
	"neutra": {"lid_half": LID_REST},
	"semicerrado": {"lid_half": 0.62},
	"sorriso": {"smile": 0.8, "lid_half": 0.25, "boca_abre": 0.03},
	"bocejo": {"boca_abre": 0.85, "lid_half": 0.55},
	# Cena neutra 4: pico 0,52 lia caverna vermelha com aba clara no
	# perfil e linha branca no topo (folha boca-bochecha-neutra4).
	# Fala e abertura pequena: preset 0,26 x envelope (0,45+0,75env)
	# = pico ~0,31, vale ~0,12; lingua le no fundo sem escancarar.
	"fala": {"boca_abre": 0.26, "smile": 0.15}, # + envelope em step()
	"vergonha": {"lid_half": 0.6, "smile": 0.3, "boca_abre": 0.05},
	"surpresa": {"boca_abre": 0.45, "brow_raise": 0.8, "lid_half": -0.3},
}

var transition_s: float = 0.25
var gaze_deg: Vector2 = Vector2.ZERO

var _current: Dictionary = {}
var _target: Dictionary = {}
var _fala_ativa: bool = false
var _tempo: float = 0.0
var _blink_t: float = 2.4
var _blink_phase: float = -1.0
var _rng := RandomNumberGenerator.new()

# Cache do blend shape real (bind uma vez; pose_stage hoje varre
# find_children a cada quadro — integrar com este cache).
var _boca_mi: MeshInstance3D = null
var _boca_idx: int = -1
var _haste_idx: int = -1 ## boca_haste na boca.fonte; -1 se o GLB nao tem
var _haste_mis: Array = [] # [MeshInstance3D, idx] boca.fonte + pele (Plane.011)
var _lid_mi: MeshInstance3D = null
var _lid_idx: int = -1
var _cheek_mi: MeshInstance3D = null
var _cheek_idx: int = -1
var _smile_mis: Array = [] # [MeshInstance3D, idx] boca.fonte + Plane.011
var _boca_mis: Array = [] # boca.fonte + Plane.011 (pele acompanha a boca)
var morphs_encontrados: PackedStringArray = []

func _init() -> void:
	_rng.seed = 12345
	_current = {"lid_half": LID_REST}
	_target = {"lid_half": LID_REST}

## Liga no modelo instanciado do GLB. Retorna os morphs achados
## (prova de inventário) e guarda o índice de boca_abre.
func bind(model: Node) -> PackedStringArray:
	morphs_encontrados.clear()
	_boca_mi = null
	_boca_idx = -1
	_haste_idx = -1
	_haste_mis.clear()
	_lid_mi = null
	_lid_idx = -1
	_cheek_mi = null
	_cheek_idx = -1
	_smile_mis.clear()
	_boca_mis.clear()
	if model == null:
		return morphs_encontrados
	for node in model.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi.mesh == null:
			continue
		var nomes_mesh: Array = []
		for b in mi.mesh.get_blend_shape_count():
			nomes_mesh.append(String(mi.mesh.get_blend_shape_name(b)))
		for b in mi.mesh.get_blend_shape_count():
			var nome := String(mi.mesh.get_blend_shape_name(b))
			morphs_encontrados.append(nome)
			if nome == "boca_abre":
				# Plane.011 (pele) tem palpebra_semicerrada; boca.fonte nao.
				var eh_pele := nomes_mesh.has("palpebra_semicerrada")
				_boca_mis.append([mi, b, eh_pele])
				# _boca_mi e a boca.fonte (contencao na funda esconde
				# ela); nunca a Plane.011, senao some o rosto inteiro.
				if not eh_pele and _boca_mi == null:
					_boca_mi = mi
					_boca_idx = b
			elif nome == "boca_haste":
				# boca.fonte (selo) + pele (borda do buraco/bochecha
				# acompanham); _haste_idx e so o da fonte.
				_haste_mis.append([mi, b])
				if not nomes_mesh.has("palpebra_semicerrada"):
					_haste_idx = b
					if _boca_mi == null:
						_boca_mi = mi
			elif nome == "palpebra_semicerrada":
				_lid_mi = mi
				_lid_idx = b
			elif nome == "bochecha_contato":
				_cheek_mi = mi
				_cheek_idx = b
			elif nome == "sorriso":
				_smile_mis.append([mi, b])
	return morphs_encontrados

func set_expression(nome: String, intensidade: float = 1.0) -> void:
	blend_expressions({nome: intensidade})

## mix: preset -> intensidade. Soma clampada por canal (combinável).
func blend_expressions(mix: Dictionary) -> void:
	_target.clear()
	_fala_ativa = float(mix.get("fala", 0.0)) > 0.0
	for nome in mix:
		if not PRESETS.has(nome):
			continue
		var preset: Dictionary = PRESETS[nome]
		for canal in preset:
			var v := float(_target.get(canal, 0.0)) \
				+ float(preset[canal]) * float(mix[nome])
			_target[canal] = clampf(v, -1.0, 1.0)

func set_gaze(yaw_deg: float, pitch_deg: float) -> void:
	gaze_deg = Vector2(
		clampf(yaw_deg, -GAZE_LIMIT_DEG, GAZE_LIMIT_DEG),
		clampf(pitch_deg, -GAZE_LIMIT_DEG, GAZE_LIMIT_DEG))

## Avança transição/piscar/fala e devolve os sinais do quadro.
func step(delta: float) -> Dictionary:
	_tempo += delta
	var a := 1.0 if transition_s <= 0.0 \
		else clampf(delta / transition_s, 0.0, 1.0)
	var canais: Dictionary = {}
	for k in _current: canais[k] = true
	for k in _target: canais[k] = true
	for k in canais:
		var c := float(_current.get(k, 0.0))
		var t := float(_target.get(k, 0.0))
		_current[k] = c + (t - c) * a
	var out: Dictionary = _current.duplicate()
	# Fala: envelope determinístico sobre a base do preset
	# (sílabas ~4-6 Hz com pausa), sem morph novo.
	if _fala_ativa:
		var env := 0.5 + 0.5 * sin(_tempo * 31.0) * sin(_tempo * 7.3)
		out["boca_abre"] = clampf(
			float(out.get("boca_abre", 0.0)) * (0.45 + 0.75 * env), 0.0, 1.0)
	# Piscar: fecha em 0,07 s, abre em 0,12 s, intervalo 2-5 s.
	_blink_t -= delta
	if _blink_t <= 0.0 and _blink_phase < 0.0:
		_blink_phase = 0.0
		_blink_t = _rng.randf_range(2.0, 5.0)
	var blink := 0.0
	if _blink_phase >= 0.0:
		_blink_phase += delta
		if _blink_phase < 0.07:
			blink = _blink_phase / 0.07
		elif _blink_phase < 0.19:
			blink = 1.0 - (_blink_phase - 0.07) / 0.12
		else:
			_blink_phase = -1.0
	out["blink"] = clampf(maxf(float(out.get("blink", 0.0)), blink), 0.0, 1.0)
	out["gaze_yaw"] = gaze_deg.x / GAZE_LIMIT_DEG
	out["gaze_pitch"] = gaze_deg.y / GAZE_LIMIT_DEG
	return out

## Aplica o morph real. contato_boca_abre >= 0 é o valor da física
## de contato (mouth_phys): o resultado nunca fica abaixo dele.
## Retorna o valor final gravado, ou -1 se bind() não achou o morph.
func apply(sinais: Dictionary, contato_boca_abre: float = -1.0,
		contato_lid: float = -1.0, contato_bochecha: float = -1.0,
		pele_cap: float = 0.22) -> float:
	# Bochecha de contato (2026-12-22): morph na fonte dirigido pela
	# profundidade/contato da pose (quem chama calcula), nunca por
	# fase autorada. Sem sinal de expressao p/ bochecha: contato manda
	# sozinho; -1 = sem contato, morph recolhe a 0.
	if _cheek_mi != null and _cheek_idx >= 0:
		_cheek_mi.set_blend_shape_value(_cheek_idx,
			clampf(contato_bochecha, 0.0, 1.0) if contato_bochecha >= 0.0 else 0.0)
	# Sorriso: morph na fonte dirigido pelo sinal smile (expressão;
	# contato não usa este canal, sem briga com a física).
	var smile_v := clampf(float(sinais.get("smile", 0.0)), 0.0, 1.0)
	for par in _smile_mis:
		(par[0] as MeshInstance3D).set_blend_shape_value(int(par[1]), smile_v)
	# Pálpebra: max(expressão, contato) como a boca — física manda,
	# expressão nunca abre o olho que o contato semicerrou. Blink
	# fecha por cima de tudo, momentâneo.
	if _lid_mi != null and _lid_idx >= 0:
		# Piso de repouso: expressao sem palpebra (fala) ou sinais
		# velhos do drive nao reabrem o olho arregalado; so sinal
		# negativo explicito (surpresa) abre alem do repouso.
		var lid_sinal_expr := float(sinais.get("lid_half", LID_REST))
		var lid_expr := lid_sinal_expr if lid_sinal_expr < 0.0 \
			else maxf(lid_sinal_expr, LID_REST)
		var lid_sinal := lid_expr
		if contato_lid >= 0.0:
			lid_sinal = maxf(lid_sinal, clampf(contato_lid, 0.0, 1.0))
		# migra-v61: morph em dose 0,85 derretia o topo da iris e
		# lascava branco no perfil; 0,45 mantem semicerrado com
		# iris redonda (folha doses). LID_DOSE_V61=0.85 volta.
		var lid_scale := float(OS.get_environment("LID_DOSE_V61")) \
			if OS.get_environment("LID_DOSE_V61") != "" else 0.45
		var lid_final := maxf(lid_scale * lid_sinal,
			BLINK_DOSE * clampf(float(sinais.get("blink", 0.0)), 0.0, 1.0))
		_lid_mi.set_blend_shape_value(_lid_idx, clampf(lid_final, 0.0, 1.0))
	if _boca_mi == null or _boca_idx < 0:
		return -1.0
	var expr := clampf(float(sinais.get("boca_abre", 0.0)), 0.0, 1.0)
	var final := expr
	if contato_boca_abre >= 0.0:
		final = maxf(expr, clampf(contato_boca_abre, 0.0, 1.0))
	# boca_haste e o selo no raio da haste (morph separado). Somar
	# com boca_abre rasga: em contato a fonte abre so pela haste,
	# e a fala continua em boca_abre. Sem o morph, o contato segue
	# em boca_abre como antes. O retorno continua o final da fala
	# (testes do mixer), nao o peso da haste.
	var haste_on := _haste_idx >= 0 and _boca_mi != null and contato_boca_abre >= 0.0
	if haste_on:
		# Peso do selo: contato funda ~1,0 / retirada ~0,71
		# (aperture/60 do contact_physics); x1,15 poe a margem
		# molhada no raio da haste nas duas fases sem somar
		# boca_abre (somar rasga). Alvo do morph = selo real.
		# ANTICIP_V23: x1,15 desfazia o squeeze v22 (0,85x1,15=0,98
		# na media = donut alem da haste); dose 1,0 baixa p/ x1,0.
		var _v23 := float(OS.get_environment("ANTICIP_V23")) \
			if OS.get_environment("ANTICIP_V23") != "" else 1.0
		# migra-v45: selo e o morph radial na pele (placa/anel
		# aposentados no bake) e a peca e 70% do diametro; a dose
		# antiga (mouth_phys ~0,63 media) punha o loop labial
		# dentro da haste (so tick rosa). x1,45 poe o loop ~28mm
		# abraçando o raio 24mm media/funda. HASTE_W_SCALE=1 volta.
		var _hws := float(OS.get_environment("HASTE_W_SCALE")) if OS.get_environment("HASTE_W_SCALE") != "" else 1.45
		var haste_w := clampf(contato_boca_abre * _hws * lerpf(1.15, 1.0,
			clampf(_v23, 0.0, 1.4)), 0.0, 1.0)
		for par in _haste_mis:
			(par[0] as MeshInstance3D).set_blend_shape_value(int(par[1]), haste_w)
	for par in _boca_mis:
		# Pele acompanha a boca na expressao (fala: buraco abre e o
		# interior escuro le). Em contato (blow) quem le o selo e
		# a boca.fonte no raio da haste: pele abrindo cheio expunha
		# anel vermelho ao redor da haste na funda, entao a dose da
		# pele fica contida quando o contato manda.
		var dose := final
		if haste_on and not bool(par[2]):
			dose = expr
		elif bool(par[2]) and contato_boca_abre >= 0.0:
			dose = minf(final, pele_cap)
		(par[0] as MeshInstance3D).set_blend_shape_value(int(par[1]), dose)
	return final

## Visibilidade da malha da boca.fonte (contenção na funda da
## blow_grossa, facelab r2: bolsa vira lasca >90 mm). Quem decide é
## o palco; o mixer só guarda a referência cacheada do bind.
func set_source_visible(v: bool) -> void:
	if _boca_mi != null:
		_boca_mi.visible = v
