extends RefCounted
## Olho vivo genérico (padrão r4 facelab, adaptado — sem mixer de expressão,
## que já existe no destino; isto é só o comportamento do olhar/piscar).
##
## - Atraso de olhar: o olho reage ao alvo como ele era há `gaze_delay`
##   segundos (histórico interpolado, independe do fps).
## - Salto grande vira sacada (reação + duração por grau); alvo andando
##   devagar é perseguido com constante de tempo `pursuit_tau`.
## - Micro-sacadas fracas entre fixações.
## - Piscar automático com intervalo sorteado, profundidade parcial às
##   vezes, piscada dupla às vezes e assimetria ocasional entre os lados
##   (defasagem <= asym_lag). Semente fixa = sequência repetível.
## - Pálpebra acompanha o olhar vertical: olhar para baixo fecha um pouco
##   (lid_follow), olhar para cima abre (lid_wide), pálpebra inferior segue.
##
## Saída é só número (graus e pesos 0..1); quem aplica em morph/osso/shader
## é o chamador, com os nomes que o projeto dele tiver.
##
## Uso:
##   const EyeLive = preload("res://eye_live.gd")
##   var eye = EyeLive.new(12345)            # semente
##   eye.look(yaw_deg, pitch_deg)            # alvo, x=esquerda da personagem, y=cima
##   var out := eye.step(dt)
##   # out.gaze: Vector2 graus | out.blink_l/r, out.lid_close_l/r,
##   # out.lid_wide_l/r, out.low_down_l/r: pesos 0..1

const DEFAULTS := {
	&"blink_min": 1.2, &"blink_mean_extra": 2.8, &"blink_max": 9.0,
	&"blink_close": 0.08, &"blink_hold": 0.03, &"blink_open": 0.16,
	&"double_chance": 0.12, &"blink_var": 0.35,
	&"asym_chance": 0.18, &"asym_lag": 0.045,
	&"partial_chance": 0.10, &"partial": 0.72,
	&"saccade_base": 0.037, &"saccade_per_deg": 0.0027,
	&"saccade_min_deg": 2.2, &"saccade_react": 0.10,
	&"gaze_delay": 0.10, &"pursuit_tau": 0.045,
	&"micro_deg": 0.28, &"micro_min": 0.7, &"micro_max": 2.2,
	&"limit": Vector2(18.0, 12.0),  # graus (yaw, pitch)
	&"lid_follow": 0.75,  # fração do olhar p/ baixo que vira fechamento...
	&"lid_range": 48.0,   # ...nesta faixa de graus (0,75/48 por grau p/ baixo)
	&"micro": true, &"auto_blink": true,
}

var gaze := Vector2.ZERO      # graus, já com micro-sacada e limite
var blink := 0.0              # max(blink_l, blink_r) do último passo
var lid_close := Vector2.ZERO # piscar + acompanhamento do olhar p/ baixo

var _cfg: Dictionary
var _seed := 1
var _time := 0.0
var _target := Vector2.ZERO
var _g := Vector2.ZERO
var _g0 := Vector2.ZERO
var _g1 := Vector2.ZERO
var _g_time := 1e9
var _g_dur := 1.0
var _saccade := false
var _m := Vector2.ZERO
var _m0 := Vector2.ZERO
var _m1 := Vector2.ZERO
var _m_time := 0.0
var _m_dur := 0.05
var _m_next := 1.0
var _history: Array[Vector3] = [Vector3.ZERO]  # x=tempo, yz=alvo
var _react := 0.0
var _lids := Vector2.ZERO
var _lag := Vector2.ZERO
var _pace := 1.0
var _depth := 1.0
var _blink_time := -1.0
var _blink_wait := 0.0


func _init(random_seed := 1, config: Dictionary = {}) -> void:
	_cfg = DEFAULTS.duplicate()
	for k in config:
		_cfg[k] = config[k]
	_seed = random_seed & 0x7fffffff
	if _seed == 0:
		_seed = 1
	_blink_wait = _gap()


func look(yaw_deg: float, pitch_deg: float) -> void:
	_target = Vector2(yaw_deg, pitch_deg)


## Alvo no mundo. head = transform global da cabeça sem a rotação de
## repouso; eye_point = ponto entre os olhos no mesmo espaço do head.
func look_at_point(head: Transform3D, eye_point: Vector3, point: Vector3) -> void:
	var d := head.basis.orthonormalized().inverse() * (point - head * eye_point)
	look(rad_to_deg(atan2(d.x, maxf(d.z, 0.0001))),
		rad_to_deg(atan2(d.y, Vector2(d.x, d.z).length())))


## blink_base: fechamento já pedido por fora (expressão), 0..1 por lado;
## o piscar automático soma por cima sem passar de 1.
func step(dt: float, blink_base := Vector2.ZERO) -> Dictionary:
	_time += dt
	_step_gaze(dt)
	gaze = (_g + _m).clamp(-_limit(), _limit())
	_step_blink(dt)
	var gy := gaze.y
	var follow := maxf(0.0, -gy) * float(_cfg[&"lid_follow"]) / float(_cfg[&"lid_range"])
	var out := {}
	for i in 2:
		var side := "l" if i == 0 else "r"
		var b := clampf(blink_base[i], 0.0, 1.0)
		var bl := b + (1.0 - b) * _lids[i]
		var closed := minf(1.0, bl + follow)
		lid_close[i] = closed
		out["blink_" + side] = bl
		out["lid_close_" + side] = closed
		out["lid_wide_" + side] = minf(1.0, maxf(0.0, gy) / 12.0) * (1.0 - closed)
		out["low_down_" + side] = minf(1.0, maxf(0.0, -gy) / 12.0 * 0.8) * (1.0 - bl)
	out["gaze"] = gaze
	return out


func _limit() -> Vector2:
	return _cfg[&"limit"]


## Alvo como o olho o via há gaze_delay segundos (interpolado).
func _seen(t: float) -> Vector2:
	while _history.size() > 2 and _history[1].x <= t:
		_history.pop_front()
	var a := _history[0]
	var b := _history[mini(1, _history.size() - 1)]
	var u := 0.0 if b.x <= a.x else clampf((t - a.x) / (b.x - a.x), 0.0, 1.0)
	return Vector2(lerpf(a.y, b.y, u), lerpf(a.z, b.z, u))


func _step_gaze(dt: float) -> void:
	_history.append(Vector3(_time, _target.x, _target.y))
	var goal := _seen(_time - float(_cfg[&"gaze_delay"])).clamp(-_limit(), _limit())
	if _saccade:
		_g_time += dt
		_g = _g0 + (_g1 - _g0) * _ease(_g_time / _g_dur)
		if _g_time >= _g_dur:
			_saccade = false
	else:
		var e := goal - _g
		var far := e.length() > float(_cfg[&"saccade_min_deg"])
		_react = _react + dt if far else 0.0
		if _react >= float(_cfg[&"saccade_react"]) - 1e-9:
			_saccade = true
			_react = 0.0
			_g0 = _g
			_g1 = goal
			_g_dur = float(_cfg[&"saccade_base"]) + float(_cfg[&"saccade_per_deg"]) * e.length()
			_g_time = 0.0
		elif not far:
			_g += e * (1.0 - exp(-dt / float(_cfg[&"pursuit_tau"])))
	if bool(_cfg[&"micro"]):
		_m_time += dt
		_m = _m0 + (_m1 - _m0) * _ease(_m_time / _m_dur)
		if _m_time > _m_next:
			_m0 = _m1
			var a := TAU * _random()
			var r := float(_cfg[&"micro_deg"]) * sqrt(_random())
			_m1 = Vector2(r * cos(a), r * sin(a))
			_m_dur = float(_cfg[&"saccade_base"]) + float(_cfg[&"saccade_per_deg"]) * r * 2.0
			_m_time = 0.0
			_m_next = float(_cfg[&"micro_min"]) \
				+ (float(_cfg[&"micro_max"]) - float(_cfg[&"micro_min"])) * _random()


func _step_blink(dt: float) -> void:
	_lids = Vector2.ZERO
	blink = 0.0
	if not bool(_cfg[&"auto_blink"]):
		return
	if _blink_time < 0.0:
		_blink_wait -= dt
		if _blink_wait <= 0.0:
			_blink_time = 0.0
			_pace = 1.0 + float(_cfg[&"blink_var"]) * (_random() - 0.4)
			_lag = Vector2.ZERO
			_depth = float(_cfg[&"partial"]) if _random() < float(_cfg[&"partial_chance"]) else 1.0
			if _random() < float(_cfg[&"asym_chance"]):
				var q := _random()
				_lag[1 if q < 0.5 else 0] = float(_cfg[&"asym_lag"]) * (0.3 + 0.7 * absf(2.0 * q - 1.0))
	if _blink_time >= 0.0:
		_blink_time += dt
		_lids = Vector2(_lid_at(_blink_time - _lag.x), _lid_at(_blink_time - _lag.y)) * _depth
		var length := (float(_cfg[&"blink_close"]) + float(_cfg[&"blink_hold"])
			+ float(_cfg[&"blink_open"])) * _pace
		if _blink_time >= length + maxf(_lag.x, _lag.y):
			_lids = Vector2.ZERO
			_blink_time = -1.0
			_blink_wait = 0.12 if _random() < float(_cfg[&"double_chance"]) else _gap()
	blink = maxf(_lids.x, _lids.y)


func _lid_at(x: float) -> float:
	var close := float(_cfg[&"blink_close"]) * _pace
	var hold := close + float(_cfg[&"blink_hold"]) * _pace
	if x <= 0.0:
		return 0.0
	return _ease(x / close) if x < close else \
		(1.0 if x < hold else 1.0 - _ease((x - hold) / (float(_cfg[&"blink_open"]) * _pace)))


static func _ease(u: float) -> float:
	var x := clampf(u, 0.0, 1.0)
	return x * x * x * (x * (6.0 * x - 15.0) + 10.0)


func _random() -> float:
	_seed = (_seed * 1103515245 + 12345) & 0x7fffffff
	return _seed / 2147483648.0


func _gap() -> float:
	return minf(float(_cfg[&"blink_max"]), float(_cfg[&"blink_min"])
		- log(1.0 - _random() * 0.999) * float(_cfg[&"blink_mean_extra"]))
