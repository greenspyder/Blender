extends RefCounted
## Fisica de contato do motor (0.0.5, Lucas 2026-12-18): antes de
## qualquer alteracao, considerar se e papel da fisica do motor ou
## se e pose. Pose = alvo autorado. Contato = este sistema: canais
## mola-amortecedor (semi-implicit Euler, passo fixo 240 Hz com
## acumulador — Fiedler "Fix Your Timestep"; restricao geometrica
## estilo PBD/Jakobsen: alvo e limite anatomico projetados, nunca
## forma congelada) perseguidos a partir do contato MEDIDO
## (profundidade, diametro local, velocidade, lateral,
## lubrificacao, friccao, controles do jogador, velocidade do
## corpo). A referencia 2D e adaptada pro nosso 3D: o que decide e
## o contato no volume, nao o desenho literal.
##
## Canais (0..1 salvo nota): boca aberta/selo, bochecha, lingua,
## saliva, palpebra (reacao), nadega L/R, seio L/R, cabelo, roupa,
## apoio, mao-massa (agarre), fluido (gravidade), reacao (estimulo).
## Canal vaginal/garganta ja tem parede por contato (canal_wall.gd)
## e erecao por atrito+lubrificacao (erection_model.gd): este
## sistema alimenta e e alimentado por eles, nao os substitui.

const STEP := 1.0 / 240.0
const MAX_FRAME := 0.05 ## teto anti-espiral do acumulador

## nome -> [rigidez k, amortecimento c, min, max]
const CHANNELS := {
	"mouth_open": [180.0, 22.0, 0.0, 1.0],
	"cheek": [140.0, 20.0, -1.0, 1.0],
	"tongue": [160.0, 24.0, 0.0, 1.0],
	"saliva": [60.0, 10.0, 0.0, 1.0],
	"eyelid": [160.0, 24.0, 0.0, 1.0],
	"buttock_l": [120.0, 18.0, 0.0, 1.0],
	"buttock_r": [120.0, 18.0, 0.0, 1.0],
	"breast_l": [90.0, 14.0, 0.0, 1.0],
	"breast_r": [90.0, 14.0, 0.0, 1.0],
	"hair": [35.0, 3.0, -1.0, 1.0], ## 0.0.5j subamortecido: cabelo balanca e assenta
	"cloth": [40.0, 4.0, -1.0, 1.0], ## 0.0.5k subamortecido: roupa balanca e assenta
	"support": [200.0, 30.0, 0.0, 1.0],
	"hand_mass": [130.0, 20.0, 0.0, 1.0],
	"fluid": [35.0, 6.0, 0.0, 1.0],
	"reaction": [25.0, 8.0, 0.0, 1.0],
	"breast_jiggle": [90.0, 6.0, -1.0, 1.0], ## 0.0.5h subamortecido: balanco do seio
	"buttock_jiggle": [70.0, 5.0, -1.0, 1.0], ## 0.0.5i subamortecido: balanco da nadega
	"thigh_jiggle": [55.0, 5.0, -1.0, 1.0], ## 0.0.5l subamortecido: massa da coxa assenta
	"belly_jiggle": [60.0, 5.0, -1.0, 1.0], ## 0.0.5bk subamortecido: barriga assenta nas poses
	"arm_jiggle": [65.0, 5.0, -1.0, 1.0], ## 0.0.5bl subamortecido: braco assenta nas poses
	"calf_jiggle": [75.0, 5.0, -1.0, 1.0], ## 0.0.5bm subamortecido: panturrilha assenta nas poses
	"forearm_jiggle": [70.0, 5.0, -1.0, 1.0], ## 0.0.5bn subamortecido: antebraco assenta nas poses
	"shoulder_jiggle": [60.0, 5.0, -1.0, 1.0], ## 0.0.5bo subamortecido: ombro assenta nas poses
	"neck_jiggle": [80.0, 6.0, -1.0, 1.0], ## 0.0.5bp subamortecido: pescoco assenta nas poses
	"hip_jiggle": [55.0, 5.0, -1.0, 1.0], ## 0.0.5bq subamortecido: quadril assenta nas poses
	"hand_jiggle": [85.0, 6.0, -1.0, 1.0], ## 0.0.5bw subamortecido: mao assenta nas poses
	"throat_widen": [110.0, 18.0, 0.0, 1.0], ## 0.0.5ca garganta alarga pelo contato (profundidade+diametro)
	"lip_pull": [150.0, 20.0, -1.0, 1.0], ## 0.0.5cg peca arrasta labios: retirada puxa, avanco recolhe
	"trunk_jiggle": [50.0, 5.0, -1.0, 1.0], ## 0.0.5ch tronco assenta sem diagonal rigida
	"foot_jiggle": [80.0, 6.0, -1.0, 1.0], ## 0.0.5ci pe assenta nas poses
	"throat_bend": [260.0, 28.0, 0.0, 1.0], ## 0.0.5ch garganta entorta a peca inserida p/ baixo
}

## Interior em arrays tipados (perf S25): dicionario por string em
## 29 canais x 4 subpassos/quadro custava ~0,14 ms/frame no proxy
## local. Mesma aritmetica e ordem dos canais; API publica igual.
var _names: Array = []
var _index := {} ## nome -> indice
var _k := PackedFloat64Array()
var _c := PackedFloat64Array()
var _lo := PackedFloat64Array()
var _hi := PackedFloat64Array()
var _x := PackedFloat64Array() ## valor fisico atual por canal
var _v := PackedFloat64Array() ## velocidade por canal
var _target := PackedFloat64Array()
var _acc := 0.0
var _born := false


func _init() -> void:
	for name in CHANNELS:
		var lim: Array = CHANNELS[name]
		_index[name] = _names.size()
		_names.append(name)
		_k.append(float(lim[0]))
		_c.append(float(lim[1]))
		_lo.append(float(lim[2]))
		_hi.append(float(lim[3]))
		_x.append(0.0)
		_v.append(0.0)
		_target.append(0.0)


## Abertura anatomica maxima da boca em mm: alvo em mm (diametro
## no plano da boca menos compressao do selo) normalizado por ela.
const MOUTH_APERTURE_MAX_MM := 60.0 # 0.0.5ie teto anatomico real da boca (105 saturava o canal)
const MOUTH_SEAL_COMPRESSION_MM := 3.0
const MOUTH_GAP_TARGET_MM := 1.5 ## vao labio-superficie desejado


## Alvos derivados do contato medido. inp (todos opcionais):
## pose_id, canal ("garganta"/"vaginal"/""), depth_m, shaft_r_m,
## lateral_m, speed_mps (assinada: + aprofunda, - retira),
## lubrication 0..1, friction, buttock_l/r 0..1 (controle),
## breast_l/r 0..1 (controle), body_speed_mps, support 0..1,
## hand_pressure 0..1, fluid_amount 0..1.
## Sensor de aproximacao (0.0.5fr): signed_dist_m (positivo antes
## do plano da boca, negativo inserido), approach_speed_mps
## (fechamento positivo), mouth_was_open (histerese),
## gap_p10_mm (vao medido; fora de -10..20 mm e metrica invalida
## e nao realimenta).
static func targets_from_contact(inp: Dictionary) -> Dictionary:
	var pose_id := String(inp.get("pose_id", ""))
	var canal := String(inp.get("canal", ""))
	var depth := maxf(float(inp.get("depth_m", 0.0)), 0.0)
	var shaft_r := clampf(float(inp.get("shaft_r_m", 0.040)), 0.010, 0.075)
	var lateral := maxf(float(inp.get("lateral_m", 0.0)), 0.0)
	var speed := float(inp.get("speed_mps", 0.0))
	var lub := clampf(float(inp.get("lubrication", 0.15)), 0.0, 1.0)
	var fric := maxf(float(inp.get("friction", 0.0)), 0.0)
	var body_speed := float(inp.get("body_speed_mps", 0.0))
	# Estimulo = magnitude (comprimento + grossura), nao tempo.
	var stim := clampf(depth / 0.140, 0.0, 1.0) * 0.65 \
		+ clampf((shaft_r - 0.030) / 0.035, 0.0, 1.0) * 0.35
	if canal == "":
		stim *= 0.35
	var align := clampf(1.0 - lateral / 0.060, 0.0, 1.0)
	var engaged := clampf(depth / 0.050, 0.0, 1.0) * align
	# Boca: abre pelo DIAMETRO que precisa passar (contato), nao
	# pela fase autorada; retirada suga (fecha um pouco e projeta),
	# avanco recolhe. Limite anatomico = clamp do canal.
	# HyperDeep (referencia tecnica): boca ANTECIPATORIA — abre e
	# prepara selo/bochecha/lingua/saliva pela APROXIMACAO medida,
	# antes do contato; retirada suga. Adaptado pro 3D: quem decide
	# e distancia+tempo-ate-contato+alinhamento, nao fase autorada.
	# 0.0.5fr sensor: distancia com sinal + tempo-ate-contato +
	# gating por alinhamento + histerese. Parado a 2 cm abre pouco;
	# lento abre tarde/perto; rapido abre antes; fora do eixo abre
	# parcial e alem de 45 mm nao abre (bloqueia, nao sela no vazio).
	var signed_dist := float(inp.get("signed_dist_m", -depth))
	var closing := float(inp.get("approach_speed_mps",
		maxf(speed, 0.0) if depth > 0.0 else 0.0))
	var was_open := bool(inp.get("mouth_was_open", false))
	var dist_mm := signed_dist * 1000.0
	var ttc := dist_mm / 1000.0 / closing if closing > 0.01 and dist_mm > 0.0 else 99.0
	var prox_range := 70.0 if was_open else 45.0 ## histerese abrir/fechar
	var closeness := clampf(1.0 - dist_mm / prox_range, 0.0, 1.0) \
		if dist_mm > 0.0 else 1.0
	var time_factor := clampf(1.0 - ttc / 0.45, 0.0, 1.0) \
		if dist_mm > 0.0 else 1.0
	var align_gate := clampf(1.0 - lateral / 0.045, 0.0, 1.0)
	var anticip := 0.0
	if canal == "garganta":
		# Sensor so antes do plano; inserido, antecipacao e o
		# avanco medido (senao parado fundo antecipa igual rapido).
		anticip = maxf(closeness * 0.35, time_factor) * align_gate \
			if dist_mm > 0.0 else clampf(speed, 0.0, 0.30) / 0.30 \
			* align_gate
	# Alvo em mm: diametro no plano da boca menos compressao do
	# selo, clamp anatomico; normalizado p/ o canal/morph.
	var aperture_mm := clampf(shaft_r * 2000.0 \
		- MOUTH_SEAL_COMPRESSION_MM, 0.0, MOUTH_APERTURE_MAX_MM)
	var mouth := 0.0
	if canal == "garganta":
		mouth = aperture_mm / MOUTH_APERTURE_MAX_MM \
			* clampf(0.25 + engaged + anticip * 0.45, 0.0, 1.0) \
			if depth > 0.0 else aperture_mm / MOUTH_APERTURE_MAX_MM \
			* anticip * 0.85
		mouth += clampf(-speed, 0.0, 0.30) * 0.35 ## succao na retirada
		# Vao realimentado: folga demais fecha um pouco (compressao),
		# labio pressionado abre um pouco; teto pequeno, so engajado
		# e so com metrica sa (0.0.5fs: mediana de setor do rim na
		# linha central + morph; fora da faixa nao alimenta).
		var gap_mm := float(inp.get("gap_p10_mm", 999.0))
		if engaged > 0.1 and gap_mm >= -6.0 and gap_mm <= 12.0:
			mouth += clampf((MOUTH_GAP_TARGET_MM - gap_mm) \
				/ MOUTH_APERTURE_MAX_MM, -0.03, 0.03)
	var cheek := 0.0
	if canal == "garganta":
		cheek = clampf(engaged * 0.8 + anticip * 0.25 + clampf(-speed, 0.0, 0.3), -1.0, 1.0)
	# Arrasto labial por atrito: sem avanco autorado do queixo/
	# labios. Retirada (speed<0) puxa pra fora (+), avanco
	# empurra/recolhe (-), parado fica no plano da boca.
	var lip_pull := 0.0
	if canal == "garganta":
		lip_pull = engaged * clampf(-speed / 0.22, -1.0, 1.0) \
			* (0.55 + 0.45 * clampf(fric / 3.0, 0.0, 1.0)) \
			* (1.0 - lub * 0.35)
	# Nadega: bandas partem LATERAL pelo diametro no ponto +
	# controle do jogador por lado; nunca afundar (alvo >= 0).
	var spread := 0.0
	if canal == "vaginal":
		spread = engaged * clampf(shaft_r / 0.055, 0.0, 1.0)
	var butt_l := clampf(maxf(spread, float(inp.get("buttock_l", 0.0))), 0.0, 1.0)
	var butt_r := clampf(maxf(spread, float(inp.get("buttock_r", 0.0))), 0.0, 1.0)
	# Seio: aperto deliberado do jogador; na titjob a peca entre os
	# seios pressiona o centro (contato), sem aperto inicial forcado.
	var breast_press := 0.0
	if pose_id == "titjob":
		breast_press = 0.0 ## contato registra, aperto e deliberado do jogador
	var br_l := clampf(maxf(breast_press, float(inp.get("breast_l", 0.0))), 0.0, 1.0)
	var br_r := clampf(maxf(breast_press, float(inp.get("breast_r", 0.0))), 0.0, 1.0)
	return {
		"_mouth_aperture_mm": aperture_mm,
		"_mouth_prox": anticip,
		"_mouth_ttc_s": ttc,
		"_mouth_signed_dist_mm": dist_mm,
		"mouth_open": clampf(mouth, 0.0, 1.0),
		"cheek": cheek,
		"lip_pull": clampf(lip_pull, -1.0, 1.0),
		"tongue": clampf(engaged + anticip * 0.30, 0.0, 1.0) if canal == "garganta" else 0.0,
		"saliva": clampf(lub * 0.7 + engaged * 0.3 + anticip * 0.15, 0.0, 1.0),
		# Palpebra: semicerrada pela reacao, nunca apagada (olho
		# visivel e regra): teto 0,72 do fechamento.
		# migra-v43 (HyperDeep): fecha so no fundo do curso por
		# limiar de profundidade, reabre na retirada; teto 0,72
		# do teste (olho nao apaga fora da funda). LID_DEEP_PHYS=0 volta.
		"eyelid": clampf(0.16 + stim * 0.34 + (smoothstep(0.090, 0.110, depth) * 0.36 * (float(OS.get_environment("LID_DEEP_PHYS")) if OS.get_environment("LID_DEEP_PHYS") != "" else 1.0) if canal == "garganta" else 0.0), 0.0, 0.72),
		"buttock_l": butt_l,
		"buttock_r": butt_r,
		"breast_l": br_l,
		"breast_r": br_r,
		# Cabelo/roupa: lag contra a velocidade do corpo (secundario).
		"hair": clampf(-body_speed * 1.6, -1.0, 1.0),
		"cloth": clampf(-body_speed * 1.2, -1.0, 1.0),
		"support": clampf(float(inp.get("support", 1.0)), 0.0, 1.0),
		"hand_mass": clampf(maxf(float(inp.get("hand_pressure", 0.0)),
			maxf(butt_l, maxf(butt_r, maxf(br_l, br_r)))), 0.0, 1.0),
		# Fluido: gravidade manda no escorrimento apos o deposito.
		"fluid": clampf(float(inp.get("fluid_amount", 0.0)), 0.0, 1.0),
		"breast_jiggle": clampf(body_speed * 2.2, -1.0, 1.0), # alvo pela velocidade; mola oscila e assenta
		"buttock_jiggle": clampf(body_speed * 2.0, -1.0, 1.0), # 0.0.5i idem nadega
		"thigh_jiggle": clampf(body_speed * 1.7, -1.0, 1.0), # 0.0.5l coxa segue velocidade do corpo
		"belly_jiggle": clampf(body_speed * 1.9, -1.0, 1.0), # 0.0.5bk barriga segue velocidade do corpo
		"arm_jiggle": clampf(body_speed * 1.8, -1.0, 1.0), # 0.0.5bl braco segue velocidade do corpo
		"calf_jiggle": clampf(body_speed * 1.6, -1.0, 1.0), # 0.0.5bm panturrilha segue velocidade do corpo
		"forearm_jiggle": clampf(body_speed * 1.7, -1.0, 1.0), # 0.0.5bn antebraco segue velocidade do corpo
		"shoulder_jiggle": clampf(body_speed * 1.6, -1.0, 1.0), # 0.0.5bo ombro segue velocidade do corpo
		"neck_jiggle": clampf(body_speed * 1.4, -1.0, 1.0), # 0.0.5bp pescoco segue velocidade do corpo
		"hip_jiggle": clampf(body_speed * 1.8, -1.0, 1.0), # 0.0.5bq quadril segue velocidade do corpo
		"hand_jiggle": clampf(body_speed * 1.5, -1.0, 1.0), # 0.0.5bw mao segue velocidade do corpo
		"throat_widen": clampf(pow(clampf(depth / 0.060, 0.0, 1.0), 1.15) * clampf(shaft_r / 0.055, 0.0, 1.0), 0.0, 1.0) if canal == "garganta" else 0.0, # 0.0.5ca alarga entrando, recolhe saindo
		"throat_bend": clampf(smoothstep(0.045, 0.135, depth) * clampf(shaft_r / 0.045, 0.0, 1.0), 0.0, 1.0) if canal == "garganta" else 0.0, # 0.0.5ch curva baixo na penetracao inteira
		"trunk_jiggle": clampf(body_speed * 1.7, -1.0, 1.0), # 0.0.5ch tronco segue velocidade do corpo
		"foot_jiggle": clampf(body_speed * 1.4, -1.0, 1.0), # 0.0.5ci pe segue velocidade do corpo
		"reaction": clampf(stim * (0.6 + 0.4 * clampf(fric / 4.0, 0.0, 1.0)), 0.0, 1.0),
	}


## Avanca o sistema: alvos novos + passo fixo 240 Hz.
func step(delta: float, targets: Dictionary) -> void:
	for name in targets:
		var i: int = int(_index.get(name, -1))
		if i >= 0:
			_target[i] = clampf(float(targets[name]), _lo[i], _hi[i])
	if not _born:
		# Nasce no alvo (sem salto no primeiro quadro); a fisica
		# aparece na MUDANCA de contato, nao no nascimento.
		for i in _x.size():
			_x[i] = _target[i]
		_born = true
	_acc += minf(maxf(delta, 0.0), MAX_FRAME)
	while _acc >= STEP:
		_acc -= STEP
		for i in _x.size():
			var acc := _k[i] * (_target[i] - _x[i]) - _c[i] * _v[i]
			_v[i] = _v[i] + acc * STEP
			_x[i] = clampf(_x[i] + _v[i] * STEP, _lo[i], _hi[i])


func value(name: String) -> float:
	var i: int = int(_index.get(name, -1))
	return _x[i] if i >= 0 else 0.0


func velocity(name: String) -> float:
	var i: int = int(_index.get(name, -1))
	return _v[i] if i >= 0 else 0.0


func state() -> Dictionary:
	var out := {}
	for i in _names.size():
		out[_names[i]] = _x[i]
	return out
