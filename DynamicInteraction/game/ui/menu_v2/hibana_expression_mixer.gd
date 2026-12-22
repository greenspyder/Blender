class_name HibanaExpressionMixer
extends RefCounted
## Porte adaptado do mixer de expressão do facelab r1-r3 (Claude, sandbox
## genérico) para os morphs REAIS da Hibana no GLB da árvore
## (md5 236933674d7ca5a3c6724c37e8f934cf, ponta 7f95d7d4).
## Integrado 2026-12-22 sobre dd3b0733: pose_stage_core faz bind/step,
## _update_lip_ring (pose_stage.gd) aplica max(expressão, contato).
## Sinais lid/smile/brow/blink/gaze ainda SEM consumidor runtime —
## sorriso/semicerrado não leem sem morph na fonte ou ligação no
## sistema de olho/pálpebra (residual declarado, não ganho visual).
##
## Inventário provado no arquivo: o ÚNICO morph facial é `boca_abre`
## (mesh boca.fonte, 2 primitivas). Rosto Plane.011 tem 0 morphs.
## Não existem morphs de pálpebra, sorriso ou sobrancelha — inventar
## preset sobre morph inexistente seria remendo de papel. Por isso:
##  - `boca_abre` é dirigido de verdade (blend shape);
##  - `lid_half`, `smile`, `brow_raise`, `blink`, `gaze_yaw/pitch`
##    são SINAIS (0..1 / -1..1) para o sistema runtime que já existe
##    (ossos DEF-lid.*/DEF-eye.* e olho procedural do pose_stage),
##    ou para morphs futuros da fonte. Quem integra liga o sinal;
##    este arquivo não finge que o morph existe.
##
## Arbitragem com a física de contato (regra dura, não brigar):
## na blow_grossa quem manda em `boca_abre` é o contato
## (pose_stage.gd: mouth_phys -> set_blend_shape_value). O mixer
## NUNCA abaixa esse valor: final = max(expressão, contato).
## Fora de contato (menu, fala, bocejo) a expressão manda sozinha.
## Queixo nunca avança por aqui: só o morph da fonte abre.

const GAZE_LIMIT_DEG := 16.0 # olhar limitado (padrão provado v3/r3)

# Presets combináveis: canal -> peso. Só canais declarados acima.
const PRESETS := {
	"neutra": {},
	"semicerrado": {"lid_half": 0.62},
	"sorriso": {"smile": 0.8, "lid_half": 0.25, "boca_abre": 0.08},
	"bocejo": {"boca_abre": 0.85, "lid_half": 0.55},
	"fala": {"boca_abre": 0.30, "smile": 0.15}, # + envelope em step()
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
var morphs_encontrados: PackedStringArray = []

func _init() -> void:
	_rng.seed = 12345

## Liga no modelo instanciado do GLB. Retorna os morphs achados
## (prova de inventário) e guarda o índice de boca_abre.
func bind(model: Node) -> PackedStringArray:
	morphs_encontrados.clear()
	_boca_mi = null
	_boca_idx = -1
	if model == null:
		return morphs_encontrados
	for node in model.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi.mesh == null:
			continue
		for b in mi.mesh.get_blend_shape_count():
			var nome := String(mi.mesh.get_blend_shape_name(b))
			morphs_encontrados.append(nome)
			if nome == "boca_abre":
				_boca_mi = mi
				_boca_idx = b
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
			float(out.get("boca_abre", 0.0)) * (0.35 + 0.9 * env), 0.0, 1.0)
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
func apply(sinais: Dictionary, contato_boca_abre: float = -1.0) -> float:
	if _boca_mi == null or _boca_idx < 0:
		return -1.0
	var expr := clampf(float(sinais.get("boca_abre", 0.0)), 0.0, 1.0)
	var final := expr
	if contato_boca_abre >= 0.0:
		final = maxf(expr, clampf(contato_boca_abre, 0.0, 1.0))
	_boca_mi.set_blend_shape_value(_boca_idx, final)
	return final

## Visibilidade da malha da boca.fonte (contenção na funda da
## blow_grossa, facelab r2: bolsa vira lasca >90 mm). Quem decide é
## o palco; o mixer só guarda a referência cacheada do bind.
func set_source_visible(v: bool) -> void:
	if _boca_mi != null:
		_boca_mi.visible = v
