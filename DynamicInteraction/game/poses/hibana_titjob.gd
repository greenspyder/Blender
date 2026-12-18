extends RefCounted
## Menu V2 — pose `titjob` (ato 5 do V30: mãos na peça com os seios + fluido).
## Medido no hibana_titjob_pose.blend (light6 do agente 02bf9ef6) com o
## contato fixo (agente titjob-chest): peça vertical 2,24 graus, ponta
## 70 mm abaixo do meio dos seios, base->pelve dele 76,2 mm.
##
## A Hibana ajoelhada de frente, peça VERTICAL entre os seios, as DUAS mãos
## dela na haste baixa bombeando devagar e de forma constante, fluido
## (evento 3 do V30) crescendo no peito por gravidade. O masculino nunca
## aparece no ato 5 (POV: só a peça); a pelve dele fica abaixo/fora do
## enquadramento, conectada à base da peça (padrão amazon, ~78 mm).
##
## Dados medidos no `hibana_titjob_pose.blend` (frame base 100):
## - Cena: frames 100-148 (ciclo de bombeio da fonte). A VELOCIDADE no
##   jogo segue a referencia V30 ato 5 (frente 7, 2026-12-16): maos dela
##   na haste a 2,40 Hz subindo p/ 3,00 Hz (rampa de 6 s, depois segura
##   3,00) — o 0,5 Hz adotado da fonte lia parado contra o video. A
##   amplitude foi reequilibrada p/ a frequencia nova: giro de punho
##   x0,45 (a 2,7 Hz o giro cheio virava batida de punho e soltava a
##   haste) e translacao do braco x1,9 (excursao da mao ~11 -> ~21 mm,
##   bombeio legivel sem sair do contato). Squeeze do jogador (0.2) e
##   seios H16 intactos: canais de seio seguem zero, sem aperto inicial.
## - Postura no frame base: quadril (0, 0,050, 0,390), cabeça (0, 0,007,
##   0,911), peito (0, -0,064, 0,587) (Blender, metros); seios L/R
##   (+-0,113, -0,018, 0,727), meio (0, -0,018, 0,727).
## - Peça: `penis.001` + `RIG-Armature.001`. Ponta (-0,006, 0,039, 0,657),
##   base (0, 0,038, 0,493) (Blender, metros; haste DEF, 163,7 mm).
##   Base->pelve dele 76,2 mm (pelve dele (0, 0,008, 0,423)).
## - Câmera: a frontal do ato 5 (f_080) ficou atrás do encosto da
##   cadeira dele no palco (tela marrom, nada julgável); adotada
##   lateral três-quartos do par, olho (-1,75, 1,45, 0,15), alvo
##   (0, 1,15, 0,05) — ela, ele, cadeira e apoio no quadro.
## - Fluido (evento 3, V30-C6): UM evento crescente (não ondas): filete fino
##   f148 -> dois filetes f172 -> grosso + gotejamento f244, depois vazamento
##   por gravidade (filete + gota + poça, taxas do cum). Sem jato, sem pulso.
## - SACO: não visível no ato 5 (V30-C10). Não inventar contração.
##
## Contato (agente titjob-chest): peça no decote sem afastamento (o defeito
## antigo do chest_close era 0,209 m), peito tocando a peça ao longo do decote.
##
## RE-AIM (ciclo 5, "Fidelidade V30", sobre o GLB reparado, 3803e24):
## a mira do 1c32d4f flutuava (haste->pele mín 104,7 mm no palco) porque
## foi posicionada contra o skinning quebrado do bind v3. Re-mirada no
## palco Godot (titjob_solve2.gd): ponta na fenda 70 mm abaixo do meio
## dos seios (-0,005, 1,325, 0,122), haste inclinada 42° para trás no
## plano sagital (base avança para a pelve dele; vertical é impossível:
## a haste atravessaria a barriga). Ponta erro 1,3 mm, direção 0,00°,
## base->pelve dele 55,5 mm, bolas na base (0,0 mm). Só o `root` do
## PENIS_BASE_POSE mudou (rot + pos); DEF-Bone escala e resto intactos.
##
## FUSÃO (ciclo 3, agente titjob-fusion): este arquivo funde o .gd do c22f1a2
## (peito + fluido, absoluto-v3) com o da pose2 (mãos corrigidas, delta).
## Os dois .gd NÃO eram a mesma pose em quadros diferentes — eram a mesma pose
## em DOIS MÉTODOS: c22 = locais absolutos v3 (compute_absolute_pose_v3.py,
## 228 ossos incl. ancestrais ORG/MCH); pose2 = delta vs repouso do GLB
## (177 ossos DEF). Método provado pelo render: o absoluto-v3 (chest22).
## A fusão re-derivou a BASE_POSE da pose2 com o método absoluto-v3 a partir
## do dump f100 do blend corrigido (hibana_titjob.blend): 179/228 ossos
## idênticos ao c22 (mediana 0,09° / 0,0 mm); 38 ossos da cadeia mão/braço/
## dedos tomados da re-derivação (método C + punho L+10/R-60 mm + curl nos
## controles; contato na malha 1,5-14,6 mm no f100, 19-41 mm do eixo estático
## no ciclo); 13 ossos degenerados mantidos do c22 (lábios/nariz/bochecha/
## spine.003 — valores substituídos do ride_abs_v3 pelo agente chest).
## CHANNELS: os 9 da pose2 (mãos mantidas, rmse <=3,8°; rotações dos braços
## zeradas, só translação; seios/coluna zero). Fluido, câmera, MALE e PENIS
## (idênticos nos dois) e a API de fluido: do c22, sem alteração.
## O aperto dos seios no titjob é DELIBERADO (affordance, com as mãos DELE),
## distinto da V-VAL-26 (defeito de espremimento não intencional).

const POSE_ID := "titjob"
const POSE_NAME := "Titjob (peito)"
const PRIMARY_ZONE := "chest"
const CHARACTER := "hibana"

## Enquadramento da estação (mesmo da "amazon", frontal): base 6, zoom
## 1,00, reach 0,60, altura 0,10, chão 0,10, push 0,090, pull 0,50,
## shift 0,03, de frente.
const FRAMING := {"base": 6, "zoom": 1.0, "reach": 0.60, "height": 0.10, "floor": 0.10, "push": 0.090, "pull": 0.50, "shift": 0.03, "face": "front", "pose": "titjob"}

const PENIS_PATH := "res://assets/penis_hibana.glb"
const LINEART_PATH := "res://assets/hibana_lineart.glb"

## Câmera do par (Menu V2, frente 7): FRONTAL julgavel do par —
## diagonal frontal tres-quartos alta (-1,55, 1,80, -0,85
## -> 0, 1,15, 0,10). Renderizadas e lidas as alternativas: frontal
## dela/POV dele e impossivel nesta geometria (encosto da cadeira
## atras, tronco dele curvado sobre ela na frente — a tela vira
## parede marrom/tronco, candidatas pov/alto da frente 7); a lateral
## antiga (-1,75, 1,45, 0,15) mostrava o contato mas as bolinhas dos
## seios colapsavam (7 px) e o aperto nao lia de frente. Nesta vista:
## par inteiro, apoio (plataforma dos joelhos dela, apoio de pes e
## assento dele), peca entre os seios, maos dela na haste e maos dele
## sem/com aperto; bolinhas dos seios separadas o bastante p/
## arrastar cada um p/ o centro. A vista de tras/frontal do par e a
## LATERAL de perfil ficam a uma orbita de distancia (alvo no centro
## do par) — folha frente 7 mostra frontal, perfil e forma.
## 2026-12-16: perfil lateral levemente frontal: peca vertical, maos dela e o
## vao rosto x peito dele legiveis. A antiga (-1,55/1,80/-0,85, costas
## dela) escondia a peca atras do tronco/braco e colava o rosto dela
## no peito dele na leitura; a frontal POV cai atras do encosto.
const CAMERA_EYE := Vector3(-1.800000, 1.840000, 0.980000) # 0.0.5y lateral braco/perfil # 0.0.5x lateral braco abre # 0.0.5u lateral braco abre mais # 0.0.5t lateral braco abre # 0.0.5s braco dela abre do peito # 0.0.5r espaco negativo braco/tronco # 0.0.5q cabeca inteira, zonas separadas # 0.0.5o perto # 0.0.5n perto, cadeira sai da borda # 0.0.5m perto, cadeira sai do centro # 0.0.5f ela maior, perna dele sai do centro # malha88 orbita frontal/alta: camadas separam, centro direito abre
const CAMERA_LOOK := Vector3(-0.040000, 1.060000, -0.140000) # 0.0.5s # 0.0.5r # 0.0.5q # 0.0.5o # 0.0.5n


func camera_eye() -> Vector3:
	return CAMERA_EYE


func camera_look() -> Vector3:
	return CAMERA_LOOK

## Chave da âncora do peito em adult_interaction.HIBANA_ANCHORS.
const ANCHOR_KIND := "breast"

## Linha do tempo do source (frames do Blender, 24 fps).
const FPS := 24.0
const FOCUS_START_FRAME := 100
const FOCUS_END_FRAME := 148
const CYCLE_FRAMES := 48
const CYCLE_FPS := 24.0
## Bombeio na velocidade da referencia (V30 ato 5): 2,40 -> 3,00 Hz.
const CYCLE_HZ_START := 2.40
const CYCLE_HZ_END := 3.00
const CYCLE_RAMP_S := 6.0
const CYCLE_HZ := CYCLE_HZ_END
const CYCLE_PERIOD := 1.0 / CYCLE_HZ
## TODO: postura medida no foco (mundo, metros).
const HIPS_POS := Vector3(0.000000, 1.050000, -0.069000)
const HEAD_POS := Vector3(0.000000, 1.581000, -0.025000)
const PENIS_TIP := Vector3(-0.005190, 1.324878, 0.121703)
const CAMERA_POS := Vector3(-1.750000, 1.550000, 0.550000)

## O corpo NÃO se move no foco (só as mãos bombeiam, via sample()).
const BODY_FROZEN := false

## O saco NÃO contrai no source — declarado para ninguém inventar.
const BALLS_CONTRACT := false

## Fluido (evento 3 do V30, um evento crescente — não ondas).
## Tempos no relógio do jogo (frame = 100 + 24*t): onset f148 (t=2,0 s),
## dois filetes f172 (t=3,0 s), cheio f244 (t=6,0 s); depois vazamento.
const FLUID_START_FRAME := 148
const FLUID_END_FRAME := 244
## Origem dos dados bakados: caminhos na superfície do peito (Blender world).
const FLUID_ORIGIN := Vector3(0.000000, 1.394000, 0.000000)
## Âncora do depósito no `.blend` (coords Godot): meio dos seios no
## `hibana_titjob_pose.blend` (média das cabeças de DEF-breast.L/R, frame
## 100) — o MESMO ponto anatómico que o palco ancora
## (`fluid_anchor_bones`). Blender (0, -0,018, 0,727) -> Godot (0, 0,742, 0,018).
const FLUID_ANCHOR_BLEND := Vector3(0.000000, 0.742000, 0.018000)

## Visual alvo do fluido: branco opaco, como o desenho do amplected.
const FLUID_COLOR := Color(1.0, 1.0, 1.0, 1.0)
const FLUID_GLOSS := 0.35

## Gozar fora (peito): o fluido é depositado na superfície e depois
## vaza/escorre por gravidade. Taxas em fração por segundo (as do cum).
const INSIDE_LEAK_RATE := 0.12
const INSIDE_DRIP_RATE := 0.08
const POOL_GROW_RATE := 0.10

## Canais de bombeio: braços/mãos no ciclo 100-148, 1 harmônico, medidos
## no Blender (desvio local vs frame 100, fase 0). DEF-hand.L e
## DEF-forearm.L.001 FORA: o Euler local deles gira ~180-340 graus no
## ciclo (giro do punho/antebraço) e o ajuste de 1 harmônico falha
## (RMSE 58/66 graus); a mão esquerda anda com o antebraço (canal
## DEF-forearm.L mantido, RMSE 3,1 graus).
const BASE_PHASE := 0.0
const CHANNELS := [
	{
		"bone": "DEF-spine", "label": "spine",
		"amp_rot": Vector3(0.00000, 0.00000, 0.00000),
		"peak_rot": Vector3(0.50000, 0.50000, 0.50000),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos": Vector3(0.50000, 0.50000, 0.50000),
	},
	{
		"bone": "DEF-breast.L", "label": "breast_L",
		"amp_rot": Vector3(0.00000, 0.00000, 0.00000),
		"peak_rot": Vector3(0.50000, 0.50000, 0.50000),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos": Vector3(0.50000, 0.50000, 0.50000),
	},
	{
		"bone": "DEF-breast.R", "label": "breast_R",
		"amp_rot": Vector3(0.00000, 0.00000, 0.00000),
		"peak_rot": Vector3(0.50000, 0.50000, 0.50000),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos": Vector3(0.50000, 0.50000, 0.50000),
	},
	{
		"bone": "DEF-upper_arm.L", "label": "upper_arm_L",
		"amp_rot": Vector3(0.00000, 0.00000, 0.00000),
		"peak_rot": Vector3(0.50000, 0.50000, 0.50000),
		"amp_pos": Vector3(0.00435, 0.02158, 0.02031),
		"peak_pos": Vector3(0.25000, 0.75000, 0.75000),
	},
	{
		"bone": "DEF-upper_arm.R", "label": "upper_arm_R",
		"amp_rot": Vector3(0.00000, 0.00000, 0.00000),
		"peak_rot": Vector3(0.50000, 0.50000, 0.50000),
		"amp_pos": Vector3(0.01324, 0.02400, 0.02373),
		"peak_pos": Vector3(0.75000, 0.75000, 0.75000),
	},
	{
		"bone": "DEF-forearm.L", "label": "forearm_L",
		"amp_rot": Vector3(0.00000, 0.00000, 0.00000),
		"peak_rot": Vector3(0.50000, 0.50000, 0.50000),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos": Vector3(0.50000, 0.50000, 0.50000),
	},
	{
		"bone": "DEF-forearm.R", "label": "forearm_R",
		"amp_rot": Vector3(0.00000, 0.00000, 0.00000),
		"peak_rot": Vector3(0.50000, 0.50000, 0.50000),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos": Vector3(0.50000, 0.50000, 0.50000),
	},
	{
		"bone": "DEF-hand.L", "label": "hand_L",
		"amp_rot": Vector3(0.16487, 0.11156, 0.02437),
		"peak_rot": Vector3(0.24978, 0.24939, 0.25557),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos": Vector3(0.50000, 0.50000, 0.50000),
	},
	{
		"bone": "DEF-hand.R", "label": "hand_R",
		"amp_rot": Vector3(0.03564, 0.17567, 0.10368),
		"peak_rot": Vector3(0.24588, 0.25062, 0.24871),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos": Vector3(0.50000, 0.50000, 0.50000),
	},
]


## Frequencia instantanea do bombeio (Hz): rampa 2,40 -> 3,00 em 6 s.
func cycle_hz(t: float) -> float:
	var k := clampf(t / CYCLE_RAMP_S, 0.0, 1.0)
	return lerpf(CYCLE_HZ_START, CYCLE_HZ_END, k)


## Fase do ciclo de bombeio (0-1) para o tempo t: integral da rampa
## (sem salto de fase quando a frequencia sobe).
func cycle_phase(t: float) -> float:
	var tt := maxf(t, 0.0)
	var slope := (CYCLE_HZ_END - CYCLE_HZ_START) / CYCLE_RAMP_S
	var cycles: float
	if tt <= CYCLE_RAMP_S:
		cycles = CYCLE_HZ_START * tt + 0.5 * slope * tt * tt
	else:
		cycles = CYCLE_HZ_START * CYCLE_RAMP_S \
			+ 0.5 * slope * CYCLE_RAMP_S * CYCLE_RAMP_S \
			+ CYCLE_HZ_END * (tt - CYCLE_RAMP_S)
	return fposmod(cycles, 1.0)


func _chan(phase: float, amp: float, peak: float) -> float:
	return amp * cos(TAU * (phase - peak))


## Desvio de um canal em relação ao valor na fase da base.
func _chan_dev(phase: float, amp: float, peak: float) -> float:
	return _chan(phase, amp, peak) - _chan(BASE_PHASE, amp, peak)


## Amostra do movimento no tempo t (segundos): {nome do osso: {"rot": Vector3
## (radianos), "pos": Vector3 (metros)}}. Offsets em torno da pose base.
func sample(t: float) -> Dictionary:
	var phase: float = cycle_phase(t)
	var out: Dictionary = {}
	for ch in CHANNELS:
		var rot := Vector3(
			_chan_dev(phase, ch["amp_rot"].x, ch["peak_rot"].x),
			_chan_dev(phase, ch["amp_rot"].y, ch["peak_rot"].y),
			_chan_dev(phase, ch["amp_rot"].z, ch["peak_rot"].z)
		)
		var pos := Vector3(
			_chan_dev(phase, ch["amp_pos"].x, ch["peak_pos"].x),
			_chan_dev(phase, ch["amp_pos"].y, ch["peak_pos"].y),
			_chan_dev(phase, ch["amp_pos"].z, ch["peak_pos"].z)
		)
		var scale := Vector3(
			1.0 + _chan_dev(phase, ch.get("amp_scale", Vector3.ZERO).x, ch.get("peak_scale", Vector3(0.5, 0.5, 0.5)).x),
			1.0 + _chan_dev(phase, ch.get("amp_scale", Vector3.ZERO).y, ch.get("peak_scale", Vector3(0.5, 0.5, 0.5)).y),
			1.0 + _chan_dev(phase, ch.get("amp_scale", Vector3.ZERO).z, ch.get("peak_scale", Vector3(0.5, 0.5, 0.5)).z)
		)
		out[ch["bone"]] = {"rot": rot, "pos": pos, "scale": scale}
	# Sem aperto inicial (Lucas, 2026-12-15): seios em repouso H16.
	# O aperto e dever do jogador no 0.2 e feature futura da vida
	# propria dela; nenhum squeeze estatico nem pulso aqui.
	return out


## Ossos dirigidos por esta pose, na ordem dos canais.
func bone_names() -> Array:
	var out: Array = []
	for ch in CHANNELS:
		out.append(ch["bone"])
	return out


func penis_available() -> bool:
	return ResourceLoader.exists(PENIS_PATH)


func lineart_available() -> bool:
	return ResourceLoader.exists(LINEART_PATH)


## Postura base ABSOLUTA (metodo bind): locais absolutos do Blender
## (frame da pose) sobre a malha de bind do GLB novo; 228 ossos
## (177 DEF + 4 breast + ORG/MCH ancestrais da cadeia Blender; ass: +root).
const BASE_POSE := {
	"DEF-ass.L": {"rot": Quaternion(-0.629614, 0.021809, -0.03004, -0.776021), "pos": Vector3(-0.000148, 0.002435, 0.001213), "scale": Vector3(1, 1, 1)},
	"DEF-ass.R": {"rot": Quaternion(-0.629613, -0.021809, 0.03004, -0.776021), "pos": Vector3(0.000148, 0.002435, 0.001213), "scale": Vector3(1, 1, 1)},
	"DEF-breast.L": {"rot": Quaternion(0.173567, -0.00169, -0.005289, -0.984806), "pos": Vector3(-1.387779e-17, -2.220446e-16, 0), "scale": Vector3(1, 1, 1)},
	"DEF-breast.R": {"rot": Quaternion(0.173567, 0.00169, 0.005289, -0.984806), "pos": Vector3(0, -1.110223e-16, 0), "scale": Vector3(1, 1, 1)},
	"DEF-brow.B.L": {"rot": Quaternion(0.056108, 0.552141, 0.519168, 0.649967), "pos": Vector3(0.123332, 0.062465, 0.147639), "scale": Vector3(1, 1, 1)},
	"DEF-brow.B.L.001": {"rot": Quaternion(-0.229537, 0.003129, 0.013927, 0.973195), "pos": Vector3(0, 0.034678, -0), "scale": Vector3(1, 1, 1)},
	"DEF-brow.B.L.002": {"rot": Quaternion(-0.258753, 0.007961, 0.051266, 0.964549), "pos": Vector3(-0, 0.035312, -0), "scale": Vector3(1, 1, 1)},
	"DEF-brow.B.L.003": {"rot": Quaternion(-0.197357, 0.004239, 0.070547, 0.977781), "pos": Vector3(0, 0.02023, -0), "scale": Vector3(1, 1, 1)},
	"DEF-brow.B.L.004": {"rot": Quaternion(-0.432644, 0.091367, 0.896761, 0.017061), "pos": Vector3(0.032513, 0.065057, 0.1851), "scale": Vector3(1, 1, 1)},
	"DEF-brow.B.R": {"rot": Quaternion(0.056107, -0.552141, -0.519167, 0.649968), "pos": Vector3(-0.123332, 0.062465, 0.147639), "scale": Vector3(1, 1, 1)},
	"DEF-brow.B.R.001": {"rot": Quaternion(-0.229538, -0.00313, -0.01393, 0.973195), "pos": Vector3(0, 0.034678, -0), "scale": Vector3(1, 1, 1)},
	"DEF-brow.B.R.002": {"rot": Quaternion(-0.258758, -0.007962, -0.05127, 0.964548), "pos": Vector3(-0, 0.035312, -0), "scale": Vector3(1, 1, 1)},
	"DEF-brow.B.R.003": {"rot": Quaternion(-0.197347, -0.004237, -0.070538, 0.977783), "pos": Vector3(-0, 0.02023, 0), "scale": Vector3(1, 1, 1)},
	"DEF-brow.B.R.004": {"rot": Quaternion(-0.432645, -0.091368, -0.89676, 0.017061), "pos": Vector3(-0.032513, 0.065057, 0.1851), "scale": Vector3(1, 1, 1)},
	"DEF-brow.T.L": {"rot": Quaternion(-0.030893, -0.390394, -0.025538, 0.919775), "pos": Vector3(0.126827, 0.027034, 0.131023), "scale": Vector3(1, 1, 1)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.661243, -0.317048, 0.18238, 0.654963), "pos": Vector3(0.13175, 0.096049, 0.128468), "scale": Vector3(1, 1, 1)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.220136, -0.00271, 0.256121, 0.941241), "pos": Vector3(0, 0.087774, 0), "scale": Vector3(1, 1, 1)},
	"DEF-brow.T.L.003": {"rot": Quaternion(0.794665, -0.231151, 0.549652, 0.113843), "pos": Vector3(0.030207, 0.088443, 0.205163), "scale": Vector3(1, 1, 1)},
	"DEF-brow.T.R": {"rot": Quaternion(-0.030893, 0.390394, 0.025538, 0.919775), "pos": Vector3(-0.126827, 0.027034, 0.131023), "scale": Vector3(1, 1, 1)},
	"DEF-brow.T.R.001": {"rot": Quaternion(0.661244, 0.317047, -0.18238, 0.654962), "pos": Vector3(-0.13175, 0.096049, 0.128468), "scale": Vector3(1, 1, 1)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.220135, 0.00271, -0.256121, 0.941241), "pos": Vector3(-0, 0.087774, -0), "scale": Vector3(1, 1, 1)},
	"DEF-brow.T.R.003": {"rot": Quaternion(0.794665, 0.231151, -0.549652, 0.113843), "pos": Vector3(-0.030208, 0.088443, 0.205163), "scale": Vector3(1, 1, 1)},
	"DEF-cheek.B.L": {"rot": Quaternion(-0.548738, -0.287439, -0.349478, 0.702944), "pos": Vector3(0.033815, -0.068228, 0.19126), "scale": Vector3(1, 1, 1)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.652891, 0.000207, 0.079145, 0.753305), "pos": Vector3(0, 0.113509, -0), "scale": Vector3(1, 1, 1)},
	"DEF-cheek.B.R": {"rot": Quaternion(-0.548739, 0.287438, 0.349478, 0.702944), "pos": Vector3(-0.033815, -0.068228, 0.19126), "scale": Vector3(1, 1, 1)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.652892, -0.000207, -0.079145, 0.753305), "pos": Vector3(0, 0.113509, -0), "scale": Vector3(1, 1, 1)},
	"DEF-cheek.T.L": {"rot": Quaternion(0.814253, -0.352343, -0.425541, 0.178217), "pos": Vector3(0.126827, 0.027034, 0.131023), "scale": Vector3(1, 1, 1)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.367915, 0.008668, 0.499027, 0.784561), "pos": Vector3(-0, 0.074057, 0), "scale": Vector3(1, 1, 1)},
	"DEF-cheek.T.R": {"rot": Quaternion(0.814253, 0.352342, 0.425542, 0.178216), "pos": Vector3(-0.126827, 0.027034, 0.131023), "scale": Vector3(1, 1, 1)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.367915, -0.008667, -0.499028, 0.78456), "pos": Vector3(-0, 0.074057, -0), "scale": Vector3(1, 1, 1)},
	"DEF-chin": {"rot": Quaternion(-0.680287, 0, -0, 0.732946), "pos": Vector3(-0, 0.178153, -0), "scale": Vector3(1, 1, 1)},
	"DEF-chin.001": {"rot": Quaternion(-0.53158, -0, -0, 0.847008), "pos": Vector3(0, 0.022959, 0), "scale": Vector3(1, 1, 1)},
	"DEF-chin.L": {"rot": Quaternion(-0.487965, 0.002501, 0.271545, 0.829547), "pos": Vector3(-0, 0.088358, -0), "scale": Vector3(1, 1, 1)},
	"DEF-chin.R": {"rot": Quaternion(-0.487964, -0.002501, -0.271545, 0.829547), "pos": Vector3(0, 0.088358, 0), "scale": Vector3(1, 1, 1)},
	"DEF-ear.L": {"rot": Quaternion(0, 0, 0, 1), "pos": Vector3(-0, 0, -0), "scale": Vector3(1, 1, 1)},
	"DEF-ear.L.001": {"rot": Quaternion(-0.404866, -0.002722, -0.173841, 0.897694), "pos": Vector3(-0, 0.04557, -0), "scale": Vector3(1, 1, 1)},
	"DEF-ear.L.002": {"rot": Quaternion(-0.873736, -0.008434, -0.371872, 0.313409), "pos": Vector3(0.0095, 0.064059, -0.021941), "scale": Vector3(1, 1, 1)},
	"DEF-ear.L.003": {"rot": Quaternion(-0.535835, 0.003537, -0.193024, 0.821955), "pos": Vector3(0, 0.041813, 0), "scale": Vector3(1, 1, 1)},
	"DEF-ear.L.004": {"rot": Quaternion(0.660273, 0.002945, 0.261801, 0.703911), "pos": Vector3(0.010693, 0.000264, -0.027301), "scale": Vector3(1, 1, 1)},
	"DEF-ear.R": {"rot": Quaternion(0, -0, -0, 1), "pos": Vector3(0, 0, -0), "scale": Vector3(1, 1, 1)},
	"DEF-ear.R.001": {"rot": Quaternion(-0.404866, 0.002722, 0.173841, 0.897694), "pos": Vector3(0, 0.04557, -0), "scale": Vector3(1, 1, 1)},
	"DEF-ear.R.002": {"rot": Quaternion(-0.873736, 0.008434, 0.371872, 0.313409), "pos": Vector3(-0.0095, 0.064059, -0.021941), "scale": Vector3(1, 1, 1)},
	"DEF-ear.R.003": {"rot": Quaternion(-0.535836, -0.003538, 0.193024, 0.821954), "pos": Vector3(-0, 0.041813, -0), "scale": Vector3(1, 1, 1)},
	"DEF-ear.R.004": {"rot": Quaternion(0.660273, -0.002946, -0.261801, 0.703911), "pos": Vector3(-0.010693, 0.000264, -0.027301), "scale": Vector3(1, 1, 1)},
	"DEF-eye.L": {"rot": Quaternion(-0, -0, 0, 1), "pos": Vector3(0, -0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-eye.R": {"rot": Quaternion(-0, -0, -0, 1), "pos": Vector3(-0, -0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-eye_iris.L": {"rot": Quaternion(0, 0, -0, 1), "pos": Vector3(-0, 0.035797, -0), "scale": Vector3(1, 1, 1)},
	"DEF-eye_iris.R": {"rot": Quaternion(0, 0, -0, 1), "pos": Vector3(0, 0.035797, -0), "scale": Vector3(1, 1, 1)},
	"DEF-eye_master.L": {"rot": Quaternion(-1e-06, -0, 0, 1), "pos": Vector3(0, -0, -0), "scale": Vector3(1, 1, 1)},
	"DEF-eye_master.R": {"rot": Quaternion(-1e-06, -0, -0, 1), "pos": Vector3(-0, -0, -0), "scale": Vector3(1, 1, 1)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.128512, -0.011999, -0.044916, 0.990618), "pos": Vector3(-0.000688, 0.070384, 0.000216), "scale": Vector3(1, 1, 1)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.128513, 0.012, 0.044915, 0.990618), "pos": Vector3(0.000689, 0.070385, 0.000215), "scale": Vector3(1, 1, 1)},
	"DEF-f_index.02.L": {"rot": Quaternion(-0.129235, 0.00459, -0.014416, 0.991499), "pos": Vector3(0, 0.050267, -0), "scale": Vector3(1, 1, 1)},
	"DEF-f_index.02.R": {"rot": Quaternion(-0.129238, -0.00459, 0.014418, 0.991498), "pos": Vector3(0, 0.050617, -0), "scale": Vector3(1, 1, 1)},
	"DEF-f_index.03.L": {"rot": Quaternion(-0.007838, 0.007365, 0.008967, 0.999902), "pos": Vector3(-0, 0.02778, -0), "scale": Vector3(1, 1, 1)},
	"DEF-f_index.03.R": {"rot": Quaternion(-0.007835, -0.007365, -0.008969, 0.999902), "pos": Vector3(-0, 0.027974, 0), "scale": Vector3(1, 1, 1)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.0637, -0.070811, 0.057247, 0.993806), "pos": Vector3(0.000114, 0.07118, -0.000438), "scale": Vector3(1, 1, 1)},
	"DEF-f_middle.01.R": {"rot": Quaternion(0.063701, 0.070811, -0.057248, 0.993806), "pos": Vector3(-0.000114, 0.07118, -0.000438), "scale": Vector3(1, 1, 1)},
	"DEF-f_middle.02.L": {"rot": Quaternion(-0.112142, 0.031156, -0.021043, 0.992981), "pos": Vector3(0, 0.059844, -0), "scale": Vector3(1, 1, 1)},
	"DEF-f_middle.02.R": {"rot": Quaternion(-0.112146, -0.031156, 0.021046, 0.99298), "pos": Vector3(0, 0.06026, 0), "scale": Vector3(1, 1, 1)},
	"DEF-f_middle.03.L": {"rot": Quaternion(-0.017635, -0.027135, 0.003595, 0.99947), "pos": Vector3(0, 0.025074, -0), "scale": Vector3(1, 1, 1)},
	"DEF-f_middle.03.R": {"rot": Quaternion(-0.017632, 0.027135, -0.003598, 0.99947), "pos": Vector3(0, 0.025249, -0), "scale": Vector3(1, 1, 1)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(0.032005, -0.063841, 0.147957, 0.986412), "pos": Vector3(0.00075, 0.072487, 3.6e-05), "scale": Vector3(1, 1, 1)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(0.032006, 0.06384, -0.147958, 0.986412), "pos": Vector3(-0.00075, 0.072488, 3.6e-05), "scale": Vector3(1, 1, 1)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(-0.121125, -0.039979, 0.042275, 0.990931), "pos": Vector3(-0, 0.044292, 0), "scale": Vector3(1, 1, 1)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(-0.121128, 0.039979, -0.042273, 0.99093), "pos": Vector3(-0, 0.0446, 0), "scale": Vector3(1, 1, 1)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(-0.026349, -0.034491, 0.013983, 0.99896), "pos": Vector3(0, 0.019644, -0), "scale": Vector3(1, 1, 1)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(-0.026353, 0.034491, -0.013981, 0.99896), "pos": Vector3(-0, 0.019781, -0), "scale": Vector3(1, 1, 1)},
	"DEF-f_ring.01.L": {"rot": Quaternion(0.04102, -0.00755, 0.118805, 0.992041), "pos": Vector3(0.000651, 0.072233, -0.000214), "scale": Vector3(1, 1, 1)},
	"DEF-f_ring.01.R": {"rot": Quaternion(0.04102, 0.00755, -0.118805, 0.992041), "pos": Vector3(-0.000651, 0.072233, -0.000214), "scale": Vector3(1, 1, 1)},
	"DEF-f_ring.02.L": {"rot": Quaternion(-0.121372, -0.001798, 0.006543, 0.992584), "pos": Vector3(-0, 0.060174, 0), "scale": Vector3(1, 1, 1)},
	"DEF-f_ring.02.R": {"rot": Quaternion(-0.121367, 0.001798, -0.006546, 0.992584), "pos": Vector3(0, 0.060593, 0), "scale": Vector3(1, 1, 1)},
	"DEF-f_ring.03.L": {"rot": Quaternion(-0.016408, -0.06404, 0.003849, 0.997805), "pos": Vector3(-0, 0.023728, -0), "scale": Vector3(1, 1, 1)},
	"DEF-f_ring.03.R": {"rot": Quaternion(-0.016414, 0.064039, -0.003846, 0.997805), "pos": Vector3(0, 0.023893, 0), "scale": Vector3(1, 1, 1)},
	"DEF-foot.L": {"rot": Quaternion(-0.559871, -0.000837, 0.002992, 0.828574), "pos": Vector3(-0, 0.238056, -0), "scale": Vector3(1, 1, 1)},
	"DEF-foot.R": {"rot": Quaternion(-0.559873, 0.001116, -0.002791, 0.828573), "pos": Vector3(-0, 0.238056, -0), "scale": Vector3(1, 1, 1)},
	"DEF-forearm.L": {"rot": Quaternion(0.8972544, -0.1661762, 0.07360093, 0.4023715), "pos": Vector3(0, 0.115659, 1.110223e-16), "scale": Vector3(1, 1, 1)},
	"DEF-forearm.L.001": {"rot": Quaternion(-0, -0.569007, -0, 0.822332), "pos": Vector3(0, 0.091738, 0), "scale": Vector3(1, 1, 1)},
	"DEF-forearm.R": {"rot": Quaternion(0.8974331, 0.1665686, -0.07363675, 0.401804), "pos": Vector3(2.220446e-16, 0.115697, -5.551115e-17), "scale": Vector3(1, 1, 1)},
	"DEF-forearm.R.001": {"rot": Quaternion(1e-06, 0.569014, -1e-06, 0.822328), "pos": Vector3(-0, 0.091775, -0), "scale": Vector3(1, 1, 1)},
	"DEF-forehead.L": {"rot": Quaternion(0.706849, -0.028558, 0.704882, 0.051861), "pos": Vector3(0.035284, 0.132859, 0.203684), "scale": Vector3(1, 1, 1)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.771849, -0.027702, 0.620559, 0.135606), "pos": Vector3(0.081553, 0.135743, 0.188066), "scale": Vector3(1, 1, 1)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.93732, -0.056438, 0.34387, -0.000183), "pos": Vector3(0.135652, 0.13274, 0.129914), "scale": Vector3(1, 1, 1)},
	"DEF-forehead.R": {"rot": Quaternion(0.706853, 0.028557, -0.704879, 0.05186), "pos": Vector3(-0.035284, 0.132859, 0.203684), "scale": Vector3(1, 1, 1)},
	"DEF-forehead.R.001": {"rot": Quaternion(0.771849, 0.027703, -0.620558, 0.135605), "pos": Vector3(-0.081553, 0.135743, 0.188066), "scale": Vector3(1, 1, 1)},
	"DEF-forehead.R.002": {"rot": Quaternion(0.93732, 0.056438, -0.34387, -0.000183), "pos": Vector3(-0.135652, 0.13274, 0.129914), "scale": Vector3(1, 1, 1)},
	"DEF-hand.L": {"rot": Quaternion(-0.2562386, -0.750586, -0.05248923, 0.6068009), "pos": Vector3(-2.220446e-16, 0.091738, -1.110223e-16), "scale": Vector3(1, 1, 1)},
	"DEF-hand.R": {"rot": Quaternion(-0.256255, 0.7507051, 0.0519155, 0.606696), "pos": Vector3(1.110223e-16, 0.091775, -2.220446e-16), "scale": Vector3(1, 1, 1)},
	"DEF-jaw": {"rot": Quaternion(-0.410708, 1e-06, -1e-06, 0.911767), "pos": Vector3(0, 0.135588, 0.048109), "scale": Vector3(1, 1, 1)},
	"DEF-jaw.L": {"rot": Quaternion(0.290804, -0.046983, 0.162035, 0.941791), "pos": Vector3(0.135877, 0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-jaw.L.001": {"rot": Quaternion(-0.300644, 0.000699, 0.160882, 0.940069), "pos": Vector3(-0, 0.068086, -0), "scale": Vector3(1, 1, 1)},
	"DEF-jaw.R": {"rot": Quaternion(0.290804, 0.046983, -0.162035, 0.941791), "pos": Vector3(-0.135877, 0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-jaw.R.001": {"rot": Quaternion(-0.300644, -0.000699, -0.160882, 0.940069), "pos": Vector3(0, 0.068087, 0), "scale": Vector3(1, 1, 1)},
	"DEF-jaw_master": {"rot": Quaternion(-0, 0, 0, 1), "pos": Vector3(-0, -0, -0), "scale": Vector3(1, 1, 1)},
	"DEF-lid.B.L": {"rot": Quaternion(0.233044, -0.550951, 0.640075, 0.482128), "pos": Vector3(0.018759, 0.040344, -0.007084), "scale": Vector3(1, 1, 1)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.106858, -0.017446, -0.129253, 0.985683), "pos": Vector3(-0, 0.00984, -0), "scale": Vector3(1, 1, 1)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.24434, -0.025415, -0.152416, 0.957299), "pos": Vector3(-0, 0.012902, 0), "scale": Vector3(1, 1, 1)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.02224, -0.014026, -0.329861, 0.943663), "pos": Vector3(-0, 0.014823, -0), "scale": Vector3(1, 1, 1)},
	"DEF-lid.B.R": {"rot": Quaternion(0.23306, 0.550944, -0.64006, 0.482148), "pos": Vector3(-0.018759, 0.040344, -0.007084), "scale": Vector3(1, 1, 1)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.106856, 0.017453, 0.129183, 0.985692), "pos": Vector3(-0, 0.009839, -0), "scale": Vector3(1, 1, 1)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.244343, 0.025405, 0.152458, 0.957292), "pos": Vector3(-0, 0.012903, -0), "scale": Vector3(1, 1, 1)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.022247, 0.014029, 0.32986, 0.943663), "pos": Vector3(-0, 0.014823, -0), "scale": Vector3(1, 1, 1)},
	"DEF-lid.T.L": {"rot": Quaternion(0.582974, 0.399804, 0.011827, 0.707219), "pos": Vector3(-0.022739, 0.03301, -0.000681), "scale": Vector3(1, 1, 1)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.143594, 0.034849, -0.359327, 0.921439), "pos": Vector3(0, 0.011555, -0), "scale": Vector3(1, 1, 1)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.17014, 0.033711, -0.199099, 0.964508), "pos": Vector3(0, 0.016797, -0), "scale": Vector3(1, 1, 1)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.245828, 0.000161, -0.316576, 0.916159), "pos": Vector3(-0, 0.011413, 0), "scale": Vector3(1, 1, 1)},
	"DEF-lid.T.R": {"rot": Quaternion(0.582967, -0.39981, -0.011821, 0.707221), "pos": Vector3(0.022739, 0.03301, -0.00068), "scale": Vector3(1, 1, 1)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.143595, -0.034845, 0.359302, 0.921449), "pos": Vector3(0, 0.011555, 0), "scale": Vector3(1, 1, 1)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.170138, -0.033717, 0.199133, 0.964501), "pos": Vector3(-0, 0.016797, -0), "scale": Vector3(1, 1, 1)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.245828, -0.000156, 0.316556, 0.916166), "pos": Vector3(0, 0.011414, -0), "scale": Vector3(1, 1, 1)},
	"DEF-lip.B.L": {"rot": Quaternion(-0.753345, -0.533308, 0.287678, -0.255528), "pos": Vector3(-0, 0.153811, -0.063976), "scale": Vector3(1, 1, 1)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.085829, 0.029629, 0.159585, 0.983), "pos": Vector3(-0, 0.018578, -0), "scale": Vector3(1, 1, 1)},
	"DEF-lip.B.R": {"rot": Quaternion(-0.753345, 0.533309, -0.287678, -0.255528), "pos": Vector3(-0, 0.153811, -0.063976), "scale": Vector3(1, 1, 1)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.085828, -0.029629, -0.159587, 0.982999), "pos": Vector3(-0, 0.018578, 0), "scale": Vector3(1, 1, 1)},
	"DEF-lip.T.L": {"rot": Quaternion(-0.707251, -0.506507, 0.232482, -0.434971), "pos": Vector3(-0, 0.143755, -0.081264), "scale": Vector3(1, 1, 1)},
	"DEF-lip.T.L.001": {"rot": Quaternion(0.000429, -0.081716, 0.194737, 0.977446), "pos": Vector3(0, 0.019885, 0), "scale": Vector3(1, 1, 1)},
	"DEF-lip.T.R": {"rot": Quaternion(-0.70725, 0.506507, -0.232482, -0.434971), "pos": Vector3(-0, 0.143755, -0.081264), "scale": Vector3(1, 1, 1)},
	"DEF-lip.T.R.001": {"rot": Quaternion(0.000429, 0.081716, -0.194739, 0.977445), "pos": Vector3(-0, 0.019885, -0), "scale": Vector3(1, 1, 1)},
	"DEF-nose": {"rot": Quaternion(0.980563, -0, 0, 0.196202), "pos": Vector3(-0, 0.035254, 0.200675), "scale": Vector3(1, 1, 1)},
	"DEF-nose.001": {"rot": Quaternion(-0.143642, 0, -0, 0.98963), "pos": Vector3(0, 0.02835, 0), "scale": Vector3(1, 1, 1)},
	"DEF-nose.002": {"rot": Quaternion(0, 0.494701, -0.869063, 0), "pos": Vector3(-0, 0.034063, 0.018345), "scale": Vector3(1, 1, 1)},
	"DEF-nose.003": {"rot": Quaternion(0.257607, 0, -0, 0.96625), "pos": Vector3(-0, 0.019785, 0), "scale": Vector3(1, 1, 1)},
	"DEF-nose.004": {"rot": Quaternion(0.997635, -0, 0, 0.068731), "pos": Vector3(-0, -0.044889, 0.211953), "scale": Vector3(1, 1, 1)},
	"DEF-nose.L": {"rot": Quaternion(-4.8e-05, -0.177226, 0.008006, 0.984138), "pos": Vector3(-0, 0.057657, -0), "scale": Vector3(1, 1, 1)},
	"DEF-nose.L.001": {"rot": Quaternion(0.20433, -0.095089, -0.277872, 0.933807), "pos": Vector3(-0.021421, 6.1e-05, -0.001039), "scale": Vector3(1, 1, 1)},
	"DEF-nose.R": {"rot": Quaternion(-4.8e-05, 0.177226, -0.008006, 0.984138), "pos": Vector3(0, 0.057657, 0), "scale": Vector3(1, 1, 1)},
	"DEF-nose.R.001": {"rot": Quaternion(-0.20433, -0.095089, -0.277872, -0.933807), "pos": Vector3(0.021421, 6.1e-05, -0.001039), "scale": Vector3(1, 1, 1)},
	"DEF-palm.01.L": {"rot": Quaternion(-0, 0, -0, 1), "pos": Vector3(-0, 0, -0), "scale": Vector3(1, 1, 1)},
	"DEF-palm.01.R": {"rot": Quaternion(0, 0, -0, 1), "pos": Vector3(0, 0, -0), "scale": Vector3(1, 1, 1)},
	"DEF-palm.02.L": {"rot": Quaternion(0, 0, -0, 1), "pos": Vector3(-0, 0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-palm.02.R": {"rot": Quaternion(0, -0, 0, 1), "pos": Vector3(0, -0, -0), "scale": Vector3(1, 1, 1)},
	"DEF-palm.03.L": {"rot": Quaternion(-0, -0, 0, 1), "pos": Vector3(0, 0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-palm.03.R": {"rot": Quaternion(0, -0, -0, 1), "pos": Vector3(-0, 0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-palm.04.L": {"rot": Quaternion(1e-06, -0, 0, 1), "pos": Vector3(0, -0, -0), "scale": Vector3(1, 1, 1)},
	"DEF-palm.04.R": {"rot": Quaternion(0, 0, 0, 1), "pos": Vector3(0, -0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-pelvis.L": {"rot": Quaternion(0, -0, 0, 1), "pos": Vector3(0, 0, -0), "scale": Vector3(1, 1, 1)},
	"DEF-pelvis.R": {"rot": Quaternion(0, 0, 0, 1), "pos": Vector3(-0, 0, -0), "scale": Vector3(1, 1, 1)},
	"DEF-shin.L": {"rot": Quaternion(0.7362658, 0.1383317, -0.06759012, 0.658945), "pos": Vector3(5.551115e-17, 0.230021, 1.665335e-16), "scale": Vector3(1, 1, 1)},
	"DEF-shin.L.001": {"rot": Quaternion(0, -0.000928, -0, 1), "pos": Vector3(-0, 0.238056, -0), "scale": Vector3(1, 1, 1)},
	"DEF-shin.R": {"rot": Quaternion(0.7362771, -0.1383113, 0.06746683, 0.6589493), "pos": Vector3(0, 0.230021, 5.551115e-17), "scale": Vector3(1, 1, 1)},
	"DEF-shin.R.001": {"rot": Quaternion(-0, 0.000804, 0, 1), "pos": Vector3(0, 0.238056, 0), "scale": Vector3(1, 1, 1)},
	"DEF-shoulder.L": {"rot": Quaternion(-0, 0, -0, 1), "pos": Vector3(-0, -0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-shoulder.R": {"rot": Quaternion(-0, -0, 0, 1), "pos": Vector3(0, -0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-spine": {"rot": Quaternion(0.942403, 0, 0, 0.33448), "pos": Vector3(-0, 0.055563, 0.958798), "scale": Vector3(1, 1, 1)},
	"DEF-spine.001": {"rot": Quaternion(-0.259937, -2.1e-05, -9.3e-05, 0.965626), "pos": Vector3(-0, 0.14837, -0), "scale": Vector3(1, 1, 1)},
	"DEF-spine.002": {"rot": Quaternion(-0.159818, -8e-05, -0.000271, 0.987146), "pos": Vector3(0, 0.140022, 0), "scale": Vector3(1, 1, 1)},
	"DEF-spine.003": {"rot": Quaternion(-0.091555, -5.6e-05, 8.5e-05, 0.9958), "pos": Vector3(-0, 0.115109, -0), "scale": Vector3(1, 1, 1)},
	"DEF-spine.004": {"rot": Quaternion(0.238218, -3.8e-05, 0.000709, 0.971211), "pos": Vector3(-0, 0.106381, -0), "scale": Vector3(1, 1, 1)},
	"DEF-spine.005": {"rot": Quaternion(-0.03099, 1.1e-05, -0.000446, 0.99952), "pos": Vector3(0, 0.067645, -0), "scale": Vector3(1, 1, 1)},
	"DEF-spine.006": {"rot": Quaternion(-0.012174, 0, -0, 0.999926), "pos": Vector3(-0, 0.0675, -0), "scale": Vector3(1, 1, 1)},
	"DEF-teeth.B": {"rot": Quaternion(0, -0, -0, 1), "pos": Vector3(-0, -0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-teeth.T": {"rot": Quaternion(0, 0, -0, 1), "pos": Vector3(-0, 0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-temple.L": {"rot": Quaternion(-0.993983, 0.093444, -0.008642, 0.056495), "pos": Vector3(0.1495, 0.082951, 0.074725), "scale": Vector3(1, 1, 1)},
	"DEF-temple.R": {"rot": Quaternion(-0.993983, -0.093444, 0.008642, 0.056495), "pos": Vector3(-0.1495, 0.082951, 0.074725), "scale": Vector3(1, 1, 1)},
	"DEF-thigh.L": {"rot": Quaternion(0.8826728, -0.003951848, -0.1691623, 0.4384715), "pos": Vector3(0.096384, 0.067777, 0.01991), "scale": Vector3(1, 1, 1)},
	"DEF-thigh.L.001": {"rot": Quaternion(-0, 8.5e-05, 0, 1), "pos": Vector3(0, 0.230021, -0), "scale": Vector3(1, 1, 1)},
	"DEF-thigh.R": {"rot": Quaternion(0.882671, 0.003956562, 0.1691717, 0.4384715), "pos": Vector3(-0.096384, 0.067777, 0.01991), "scale": Vector3(1, 1, 1)},
	"DEF-thigh.R.001": {"rot": Quaternion(-0, -0.000195, 0, 1), "pos": Vector3(-0, 0.230021, -0), "scale": Vector3(1, 1, 1)},
	"DEF-thumb.01.L": {"rot": Quaternion(-0.064849, 0.70803, 0.171975, 0.681845), "pos": Vector3(0.000174, -0.002335, 0.01387), "scale": Vector3(1, 1, 1)},
	"DEF-thumb.01.R": {"rot": Quaternion(-0.064849, -0.70803, -0.171976, 0.681845), "pos": Vector3(-0.000174, -0.002334, 0.01387), "scale": Vector3(1, 1, 1)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.041549, 0.012233, -0.02741, 0.998685), "pos": Vector3(0, 0.084562, -0), "scale": Vector3(1, 1, 1)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.041548, -0.012233, 0.027409, 0.998686), "pos": Vector3(-0, 0.085151, -0), "scale": Vector3(1, 1, 1)},
	"DEF-thumb.03.L": {"rot": Quaternion(-0.09844, -0.015687, -0.022151, 0.994773), "pos": Vector3(0, 0.030633, 0), "scale": Vector3(1, 1, 1)},
	"DEF-thumb.03.R": {"rot": Quaternion(-0.098437, 0.015687, 0.022153, 0.994773), "pos": Vector3(0, 0.030846, -0), "scale": Vector3(1, 1, 1)},
	"DEF-toe.L": {"rot": Quaternion(-1.4e-05, 0.982282, -0.187408, 5.3e-05), "pos": Vector3(0, 0.126797, -0), "scale": Vector3(1, 1, 1)},
	"DEF-toe.R": {"rot": Quaternion(-6e-06, 0.982283, -0.187406, 5.2e-05), "pos": Vector3(0, 0.126797, 0), "scale": Vector3(1, 1, 1)},
	"DEF-tongue": {"rot": Quaternion(0.928352, 0, 0, 0.371702), "pos": Vector3(-0, 0.134071, -0.046123), "scale": Vector3(1, 1, 1)},
	"DEF-tongue.001": {"rot": Quaternion(-0.179217, -0, -0, 0.98381), "pos": Vector3(-0, 0.025104, 0), "scale": Vector3(1, 1, 1)},
	"DEF-tongue.002": {"rot": Quaternion(-0.355449, 0, -0, 0.934696), "pos": Vector3(0, 0.033328, 0), "scale": Vector3(1, 1, 1)},
	"DEF-upper_arm.L": {"rot": Quaternion(0.07284367, 0.7073473, -0.6271829, 0.3177974), "pos": Vector3(-0.000862, 0.115608, -0.031376), "scale": Vector3(1, 1, 1)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(0, 0.001342, 1e-06, 0.999999), "pos": Vector3(0, 0.11566, 0), "scale": Vector3(1, 1, 1)},
	"DEF-upper_arm.R": {"rot": Quaternion(-0.07239827, 0.7075624, -0.6271008, -0.3175823), "pos": Vector3(0.000862, 0.115608, -0.031376), "scale": Vector3(1, 1, 1)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(-0, -0.001338, 1e-06, 0.999999), "pos": Vector3(-0, 0.115697, -0), "scale": Vector3(1, 1, 1)},
	"MCH-eye.L": {"rot": Quaternion(0.00229, -1e-06, 0.022724, 0.999739), "pos": Vector3(0, -0.036917, 0), "scale": Vector3(1, 1, 1)},
	"MCH-eye.R": {"rot": Quaternion(0.00229, 1e-06, -0.022724, 0.999739), "pos": Vector3(-0, -0.036917, 0), "scale": Vector3(1, 1, 1)},
	"MCH-jaw_master_bottom": {"rot": Quaternion(0.956095, -0, 0, 0.293056), "pos": Vector3(-0, 0.010986, 0.066326), "scale": Vector3(1, 1, 1)},
	"MCH-jaw_master_top": {"rot": Quaternion(0.956096, -0, 0, 0.293055), "pos": Vector3(-0, 0.010986, 0.066326), "scale": Vector3(1, 1, 1)},
	"MCH-spine": {"rot": Quaternion(-0.785633, 0, 0, 0.618692), "pos": Vector3(0, -0.105659, 0.003599), "scale": Vector3(1, 1, 1)},
	"MCH-spine.001": {"rot": Quaternion(-0, 0, 0, 1), "pos": Vector3(-0, -0.065223, 0.1262), "scale": Vector3(1, 1, 1)},
	"MCH-spine.002": {"rot": Quaternion(0.1045282, 3.528337e-07, -3.507436e-07, 0.9945219), "pos": Vector3(5.326651e-05, -0.1157905, 0.1158101), "scale": Vector3(1, 1, 1)},
	"MCH-spine.003": {"rot": Quaternion(-0.6415671, -1.478341e-07, -3.786242e-07, 0.7670669), "pos": Vector3(5.839985e-05, 0.1147786, 0.000981098), "scale": Vector3(1, 1, 1)},
	"MCH-thigh_tweak.L": {"rot": Quaternion(0.943991, 0.00233, -0.00091, 0.329961), "pos": Vector3(0.10239, 0.069326, 0.01833), "scale": Vector3(1, 1, 1)},
	"MCH-thigh_tweak.R": {"rot": Quaternion(0.943991, -0.002345, 0.000916, 0.329961), "pos": Vector3(-0.10239, 0.069326, 0.01833), "scale": Vector3(1, 1, 1)},
	"MCH-torso.parent": {"rot": Quaternion(-0.707107, 0, 0, 0.707107), "pos": Vector3(0, 1.123403, -0.006307), "scale": Vector3(1, 1, 1)},
	"ORG-breast.L": {"rot": Quaternion(-0.02475, 0.404944, 0.913999, 0.003777), "pos": Vector3(0.090529, 0.101775, -0.048059), "scale": Vector3(1, 1, 1)},
	"ORG-breast.R": {"rot": Quaternion(-0.02475, -0.404944, -0.913999, 0.003777), "pos": Vector3(-0.090529, 0.101775, -0.048059), "scale": Vector3(1, 1, 1)},
	"ORG-ear.L": {"rot": Quaternion(0.013792, -0.098521, -0.078542, 0.991935), "pos": Vector3(0.136241, -0.016288, 0.054135), "scale": Vector3(1, 1, 1)},
	"ORG-ear.R": {"rot": Quaternion(0.013792, 0.098521, 0.078542, 0.991935), "pos": Vector3(-0.136241, -0.016288, 0.054135), "scale": Vector3(1, 1, 1)},
	"ORG-eye.L": {"rot": Quaternion(0, -0, 0, 1), "pos": Vector3(0, -0.036917, 0), "scale": Vector3(1, 1, 1)},
	"ORG-eye.R": {"rot": Quaternion(0, -0, -0, 1), "pos": Vector3(-0, -0.036917, 0), "scale": Vector3(1, 1, 1)},
	"ORG-face": {"rot": Quaternion(-0.022897, -0, -0, 0.999738), "pos": Vector3(0, 0, 0), "scale": Vector3(1, 1, 1)},
	"ORG-jaw_master": {"rot": Quaternion(0, 0, 0, 1), "pos": Vector3(-0, -0, 0), "scale": Vector3(1, 1, 1)},
	"ORG-nose_master": {"rot": Quaternion(-0, 0.705846, 0.708365, 0), "pos": Vector3(-0, -0.038604, 0.201443), "scale": Vector3(1, 1, 1)},
	"ORG-palm.01.L": {"rot": Quaternion(0.012483, 0.735519, 0.073815, 0.673355), "pos": Vector3(-0.002439, 0.022887, 0.01347), "scale": Vector3(1, 1, 1)},
	"ORG-palm.01.R": {"rot": Quaternion(0.012482, -0.73552, -0.073815, 0.673355), "pos": Vector3(0.002439, 0.022887, 0.01347), "scale": Vector3(1, 1, 1)},
	"ORG-palm.02.L": {"rot": Quaternion(-0.003358, 0.740178, -0.008756, 0.672345), "pos": Vector3(-0.005718, 0.02601, 0.000294), "scale": Vector3(1, 1, 1)},
	"ORG-palm.02.R": {"rot": Quaternion(-0.003358, -0.740178, 0.008756, 0.672345), "pos": Vector3(0.005718, 0.02601, 0.000294), "scale": Vector3(1, 1, 1)},
	"ORG-palm.03.L": {"rot": Quaternion(-0.026702, 0.705052, -0.051861, 0.706752), "pos": Vector3(-0.006327, 0.025457, -0.012324), "scale": Vector3(1, 1, 1)},
	"ORG-palm.03.R": {"rot": Quaternion(-0.026702, -0.705052, 0.051861, 0.706752), "pos": Vector3(0.006327, 0.025457, -0.012324), "scale": Vector3(1, 1, 1)},
	"ORG-palm.04.L": {"rot": Quaternion(-0.035085, 0.741244, -0.079435, 0.665594), "pos": Vector3(-0.005608, 0.023181, -0.024621), "scale": Vector3(1, 1, 1)},
	"ORG-palm.04.R": {"rot": Quaternion(-0.035085, -0.741244, 0.079435, 0.665594), "pos": Vector3(0.005608, 0.023181, -0.024621), "scale": Vector3(1, 1, 1)},
	"ORG-pelvis.L": {"rot": Quaternion(-0.201099, -0.901563, -0.266767, 0.274917), "pos": Vector3(0, -0, 0), "scale": Vector3(1, 1, 1)},
	"ORG-pelvis.R": {"rot": Quaternion(-0.201099, 0.901563, 0.266767, 0.274916), "pos": Vector3(0, -0, 0), "scale": Vector3(1, 1, 1)},
	"ORG-shoulder.L": {"rot": Quaternion(-0.424921, -0.424921, -0.565192, 0.565192), "pos": Vector3(0.031147, 0.116327, 0.001456), "scale": Vector3(1, 1, 1)},
	"ORG-shoulder.R": {"rot": Quaternion(-0.424921, 0.424921, 0.565192, 0.565192), "pos": Vector3(-0.031147, 0.116327, 0.001455), "scale": Vector3(1, 1, 1)},
	"ORG-spine": {"rot": Quaternion(-0, 0, 0, 1), "pos": Vector3(0, -0, -0), "scale": Vector3(1, 1, 1)},
	"ORG-spine.003": {"rot": Quaternion(1e-07, -2.646978e-23, -9.264423e-23, 1), "pos": Vector3(0, 0, 0), "scale": Vector3(1, 1, 1)},
	"ORG-spine.004": {"rot": Quaternion(0.2305522, -0.0001000038, 0.0004338957, 0.9730599), "pos": Vector3(6.029989e-05, 0.1063675, -0.001677597), "scale": Vector3(1, 1, 1)},
	"ORG-spine.005": {"rot": Quaternion(-0.03099001, 1.11e-05, -0.0004460002, 0.9995196), "pos": Vector3(-2.587752e-13, 0.0676449, 7.827072e-15), "scale": Vector3(1, 1, 1)},
	"ORG-spine.006": {"rot": Quaternion(-0.0121739, -9.999999e-08, 9.552331e-15, 0.9999259), "pos": Vector3(-7.98135e-14, 0.0675001, -6.483702e-14), "scale": Vector3(1, 1, 1)},
	"ORG-teeth.B": {"rot": Quaternion(0.884117, 0, -0, 0.467266), "pos": Vector3(-0, 0.146239, -0.05498), "scale": Vector3(1, 1, 1)},
	"ORG-teeth.T": {"rot": Quaternion(-0.705847, -0, -0, 0.708365), "pos": Vector3(-0, -0.049155, 0.200425), "scale": Vector3(1, 1, 1)},
	"breast.L.002": {"rot": Quaternion(0.151275, 0.122594, 0.013618, 0.980766), "pos": Vector3(-0, 0.11009, -0), "scale": Vector3(1, 1, 1)},
	"breast.L.004": {"rot": Quaternion(-0.112942, -0.002858, 0.232457, 0.966023), "pos": Vector3(-0, 0.185912, 0), "scale": Vector3(1, 1, 1)},
	"breast.R.002": {"rot": Quaternion(0.151275, -0.122594, -0.013618, 0.980766), "pos": Vector3(0, 0.11009, 0), "scale": Vector3(1, 1, 1)},
	"breast.R.004": {"rot": Quaternion(-0.112942, 0.002858, -0.232457, 0.966023), "pos": Vector3(0, 0.185912, 0), "scale": Vector3(1, 1, 1)},
	"eye_master.L": {"rot": Quaternion(0.021752, 0.705442, 0.707958, 0.025959), "pos": Vector3(0.058004, 0.036022, 0.167555), "scale": Vector3(1, 1, 1)},
	"eye_master.R": {"rot": Quaternion(0.021752, -0.705442, -0.707958, 0.025958), "pos": Vector3(-0.058004, 0.036022, 0.167555), "scale": Vector3(1, 1, 1)},
	"jaw_master": {"rot": Quaternion(0.956095, -0, 0, 0.293056), "pos": Vector3(-0, 0.010987, 0.066326), "scale": Vector3(1, 1, 1)},
	"spine_fk": {"rot": Quaternion(0.902277, -0, -0, 0.431156), "pos": Vector3(0, 0, -0.016157), "scale": Vector3(1, 1, 1)},
	"spine_fk.001": {"rot": Quaternion(0.785633, -0, -0, 0.618692), "pos": Vector3(0, -0, 0), "scale": Vector3(1, 1, 1)},
	"spine_fk.002": {"rot": Quaternion(0.6415669, 1e-07, 1e-07, 0.7670671), "pos": Vector3(-6.776264e-21, -2.775558e-17, -2.220446e-16), "scale": Vector3(1, 1, 1)},
	"spine_fk.003": {"rot": Quaternion(0.5792129, 1e-07, 1e-07, 0.8151763), "pos": Vector3(-1.355253e-20, 0, 1e-07), "scale": Vector3(1, 1, 1)},
	"thigh_tweak.L": {"rot": Quaternion(0, -0, -0, 1), "pos": Vector3(-0.006017, 0.002165, -0.00027), "scale": Vector3(1, 1, 1)},
	"thigh_tweak.R": {"rot": Quaternion(0, 0, 0, 1), "pos": Vector3(0.006017, 0.002165, -0.00027), "scale": Vector3(1, 1, 1)},
	"torso": {"rot": Quaternion(-0, 0, 0, 1), "pos": Vector3(0, 0, 0), "scale": Vector3(1, 1, 1)},
	"tweak_spine": {"rot": Quaternion(0, -0, -0, 1), "pos": Vector3(-0, -0.14837, -0), "scale": Vector3(1, 1, 1)},
	"tweak_spine.003": {"rot": Quaternion(-6.938894e-18, 2.646978e-23, -6.948317e-23, 1), "pos": Vector3(1.355253e-20, -1e-07, -5.551115e-17), "scale": Vector3(1, 1, 1)},
}


## Parceiro masculino AUTORADO POSE A POSE (F3 rodada 5, 2026-12-15;
## Lucas 18:24: "basicamente em todas o homem esta quebrado" — o supino
## rigido generico da rodada 4 tinha bracos mortos ao lado do tronco,
## pernas tortas e titjob flutuando). Corpo de verdade por pose sobre a
## mesma base: pelve (DEF-spine) e peca INTACTAS (base grudada na pelve
## dele, engajamento na pelve dela revalidado — nada se moveu), torso
## reclinado/levantado por spine.001-.004, bracos em IK de dois ossos
## com as maos segurando nela (cintura/quadril/nadegas; blow: mao na
## cabeca dela + mao na coxa; titjob: em pe, maos apertando os seios),
## dedos fechando ao agarrar, pernas em IK com pes plantados no chao
## (titjob: no nivel dos joelhos dela, a cama da cena) e joelhos
## dobrados de apoio. Twist .001 no meio-caminho pai->filho com
## compensacao da junta. male_shift, PENIS_BASE_POSE e BASE_POSE dela
## intactos. Cabeca dele segue escondida no palco (POV, V30).
## MASCULINO aa270fe (2026-12-15): tronco levantado (spine.001-.004,
## delta mundo distribuido) p/ peito/ombros lerem atras dela + bracos
## re-IK 2 ossos com maos no alvo (quadril/nadegas/cabeca/seios no
## titjob). Pelve/pernas/pes/peca/dedos intactos.
## RE-AUTORADO RIGIDO (2026-12-15): casca provada limpa (controle
## masculino-casca); a quebra era a MALE_BASE_POSE derivada. Base =
## locais de repouso do male.glb, root rigido ate a pelve anterior
## (pos+rot de DEF-spine preservadas: peca x pelve dele e engajamento
## intactos), coluna reclinada com apoio, IK bracos/pernas com pole,
## maos no alvo nela dedos fechando, pes plantados, escala 1.
## TITJOB CADEIRA SEM APERTO (2026-12-15, Lucas): ele sentado em
## cadeira de frente para ela ajoelhada, sem clipping, maos dele em
## repouso nos bracos da cadeira; pelve preservada (base da peca
## conectada, ponta entre/encostada nos seios em repouso H16, sem
## deformacao de aperto). Cadeira no palco (pose_stage, so titjob).
## FRENTE3 HOMEM (2026-12-16): eixo do corpo dele alinhado ao dela
## (rotacao rigida 90 graus em Y pela pelve; pelve/peca/engajamento
## intactos) / tronco sentado / maos no alvo sem garra, conforme a
## pose. Ver docs/phase-2-2/malha-limpa/frente3-homem/.
## HELPERS ORG (2026-12-16 frente1): DEF-shoulder/breast/rosto sao
## filhos de ORG nao-posados; a compensacao local ficou velha apos
## levantar/rotacionar o tronco e arrastava o tronco ~0,5 m p/ o lado
## (massa fundida). Locais recalculados pelo frame atual da coluna
## (spine.003 ombro/peito, spine.006 rosto); cadeia principal intacta.
const MALE_BASE_POSE := {
	"root": {"rot": Quaternion(-0.000000, 0.707107, 0.707107, 0.000000), "pos": Vector3(-0.000000, 0.235154, 0.353455), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"MCH-torso.parent": {"rot": Quaternion(-0.707107, 0.000000, 0.000000, 0.707107), "pos": Vector3(0.000000, 1.119846, -0.006614), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-breast.L": {"rot": Quaternion(-0.007813, 0.131564, 0.991277, 0.000000), "pos": Vector3(0.157333, 0.468066, 0.208836), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-breast.R": {"rot": Quaternion(0.007813, 0.131564, 0.991277, 0.000000), "pos": Vector3(-0.157333, 0.468066, 0.208836), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.L": {"rot": Quaternion(-0.387520, -0.652237, -0.017924, 0.651225), "pos": Vector3(-0.094059, 0.305171, 0.281336), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.L.001": {"rot": Quaternion(-0.251231, 0.004435, 0.019274, 0.967725), "pos": Vector3(-0.000000, 0.026928, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.L.002": {"rot": Quaternion(-0.304009, 0.009494, 0.060805, 0.950679), "pos": Vector3(0.000000, 0.025906, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.L.003": {"rot": Quaternion(-0.206723, 0.003956, 0.071048, 0.975809), "pos": Vector3(-0.000000, 0.015337, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.L.004": {"rot": Quaternion(0.865677, -0.021484, 0.436269, -0.244562), "pos": Vector3(-0.028192, 0.316639, 0.253940), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R": {"rot": Quaternion(-0.387521, 0.652236, 0.017924, 0.651225), "pos": Vector3(0.094059, 0.305171, 0.281336), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R.001": {"rot": Quaternion(-0.251228, -0.004434, -0.019271, 0.967726), "pos": Vector3(-0.000000, 0.026928, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R.002": {"rot": Quaternion(-0.304012, -0.009495, -0.060811, 0.950678), "pos": Vector3(-0.000000, 0.025906, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R.003": {"rot": Quaternion(-0.206722, -0.003955, -0.071043, 0.975809), "pos": Vector3(0.000000, 0.015337, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R.004": {"rot": Quaternion(0.865677, 0.021485, -0.436270, -0.244562), "pos": Vector3(0.028192, 0.316639, 0.253940), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.L": {"rot": Quaternion(0.011146, 0.900506, 0.184620, 0.393548), "pos": Vector3(-0.096725, 0.273525, 0.284827), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.225384, 0.738834, -0.575089, 0.269443), "pos": Vector3(-0.103874, 0.326708, 0.304310), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.230464, 0.001450, 0.250759, 0.940215), "pos": Vector3(0.000000, 0.068701, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.L.003": {"rot": Quaternion(-0.579627, -0.252351, 0.751657, -0.188052), "pos": Vector3(-0.026268, 0.333769, 0.241993), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.R": {"rot": Quaternion(-0.011146, 0.900506, 0.184620, -0.393548), "pos": Vector3(0.096725, 0.273525, 0.284827), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.R.001": {"rot": Quaternion(-0.225383, 0.738834, -0.575089, -0.269443), "pos": Vector3(0.103874, 0.326708, 0.304310), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.230464, -0.001450, -0.250759, 0.940215), "pos": Vector3(0.000000, 0.068701, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.R.003": {"rot": Quaternion(0.579626, -0.252351, 0.751657, 0.188052), "pos": Vector3(0.026268, 0.333769, 0.241993), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.B.L": {"rot": Quaternion(-0.299124, 0.603000, 0.661636, 0.330384), "pos": Vector3(-0.028075, 0.217808, 0.217944), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.666127, 0.000000, 0.080985, 0.741428), "pos": Vector3(0.000000, 0.085693, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.B.R": {"rot": Quaternion(0.299124, 0.603000, 0.661636, -0.330384), "pos": Vector3(0.028075, 0.217808, 0.217944), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.666128, 0.000000, -0.080985, 0.741428), "pos": Vector3(0.000000, 0.085693, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.T.L": {"rot": Quaternion(0.370861, -0.306725, 0.777389, -0.405029), "pos": Vector3(-0.096725, 0.273525, 0.284827), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.371601, 0.000000, 0.522111, 0.767667), "pos": Vector3(-0.000000, 0.058252, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.T.R": {"rot": Quaternion(-0.370861, -0.306725, 0.777389, 0.405029), "pos": Vector3(0.096725, 0.273525, 0.284827), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.371600, -0.000000, -0.522111, 0.767667), "pos": Vector3(-0.000000, 0.058252, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-chin": {"rot": Quaternion(-0.000000, 0.047734, 0.998860, -0.000000), "pos": Vector3(0.000000, -0.031839, -0.217627), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-chin.001": {"rot": Quaternion(-0.505838, -0.000000, -0.000000, 0.862629), "pos": Vector3(-0.000000, 0.018715, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-chin.L": {"rot": Quaternion(-0.526525, -0.000000, 0.288905, 0.799566), "pos": Vector3(0.000000, 0.069995, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-chin.R": {"rot": Quaternion(-0.526525, 0.000000, -0.288905, 0.799565), "pos": Vector3(0.000000, 0.069995, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L": {"rot": Quaternion(-0.116138, 0.983093, 0.141565, 0.000000), "pos": Vector3(-0.180645, 0.213242, 0.323801), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L.001": {"rot": Quaternion(-0.268072, 0.809347, 0.522074, -0.023073), "pos": Vector3(-0.189139, 0.247944, 0.334155), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L.002": {"rot": Quaternion(-0.400252, 0.129079, 0.906121, -0.045621), "pos": Vector3(-0.198927, 0.255375, 0.354634), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L.003": {"rot": Quaternion(-0.517760, -0.000000, -0.192017, 0.833699), "pos": Vector3(-0.000000, 0.033812, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L.004": {"rot": Quaternion(0.167643, 0.818663, -0.548323, 0.032071), "pos": Vector3(-0.187751, 0.205383, 0.344156), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R": {"rot": Quaternion(0.116138, 0.983093, 0.141565, 0.000000), "pos": Vector3(0.180645, 0.213242, 0.323802), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R.001": {"rot": Quaternion(0.268072, 0.809347, 0.522074, 0.023073), "pos": Vector3(0.189139, 0.247944, 0.334155), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R.002": {"rot": Quaternion(0.400252, 0.129079, 0.906121, 0.045621), "pos": Vector3(0.198927, 0.255376, 0.354634), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R.003": {"rot": Quaternion(-0.517760, 0.000000, 0.192017, 0.833699), "pos": Vector3(0.000000, 0.033812, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R.004": {"rot": Quaternion(-0.167643, 0.818663, -0.548323, -0.032071), "pos": Vector3(0.187751, 0.205383, 0.344156), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye.L": {"rot": Quaternion(0.000936, 0.129436, 0.991587, 0.000000), "pos": Vector3(0.108106, 0.208116, 0.251533), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye.R": {"rot": Quaternion(-0.000937, 0.129436, 0.991587, 0.000000), "pos": Vector3(-0.108106, 0.208116, 0.251533), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_iris.L": {"rot": Quaternion(-0.000001, -0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, 0.043890, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_iris.R": {"rot": Quaternion(-0.000001, -0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000000, 0.043890, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_master.L": {"rot": Quaternion(-0.000000, 0.156434, 0.987688, 0.000000), "pos": Vector3(0.106718, 0.215603, 0.245754), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_master.R": {"rot": Quaternion(0.000000, 0.156434, 0.987688, 0.000000), "pos": Vector3(-0.106718, 0.215603, 0.245754), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.127672, -0.012001, -0.044622, 0.990740), "pos": Vector3(-0.000000, 0.065258, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.127672, 0.012001, 0.044622, 0.990739), "pos": Vector3(0.000000, 0.065258, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_index.02.L": {"rot": Quaternion(-0.096935, 0.004239, -0.014452, 0.995177), "pos": Vector3(0.000000, 0.048413, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_index.02.R": {"rot": Quaternion(-0.096935, -0.004239, 0.014452, 0.995177), "pos": Vector3(-0.000000, 0.048413, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_index.03.L": {"rot": Quaternion(0.023879, 0.007650, 0.008670, 0.999648), "pos": Vector3(0.000000, 0.026767, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_index.03.R": {"rot": Quaternion(0.023879, -0.007650, -0.008670, 0.999648), "pos": Vector3(-0.000000, 0.026767, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.063270, -0.070814, 0.056860, 0.993856), "pos": Vector3(0.000000, 0.069742, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_middle.01.R": {"rot": Quaternion(0.063270, 0.070814, -0.056860, 0.993856), "pos": Vector3(0.000000, 0.069742, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_middle.02.L": {"rot": Quaternion(-0.079889, 0.030417, -0.021879, 0.996099), "pos": Vector3(-0.000000, 0.057654, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_middle.02.R": {"rot": Quaternion(-0.079888, -0.030417, 0.021878, 0.996099), "pos": Vector3(-0.000000, 0.057654, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_middle.03.L": {"rot": Quaternion(0.014137, -0.027014, 0.004431, 0.999525), "pos": Vector3(0.000000, 0.024160, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_middle.03.R": {"rot": Quaternion(0.014137, 0.027014, -0.004431, 0.999525), "pos": Vector3(-0.000000, 0.024160, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(0.031797, -0.063850, 0.147002, 0.986561), "pos": Vector3(0.000000, 0.068304, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(0.031797, 0.063850, -0.147002, 0.986561), "pos": Vector3(0.000000, 0.068304, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(-0.088952, -0.038880, 0.043307, 0.994334), "pos": Vector3(-0.000000, 0.042654, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(-0.088952, 0.038880, -0.043307, 0.994334), "pos": Vector3(0.000000, 0.042654, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(0.005431, -0.034085, 0.015009, 0.999291), "pos": Vector3(0.000000, 0.018910, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(0.005431, 0.034086, -0.015009, 0.999291), "pos": Vector3(0.000000, 0.018910, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_ring.01.L": {"rot": Quaternion(0.040750, -0.007551, 0.118022, 0.992146), "pos": Vector3(-0.000000, 0.069573, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_ring.01.R": {"rot": Quaternion(0.040750, 0.007550, -0.118022, 0.992146), "pos": Vector3(0.000000, 0.069573, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_ring.02.L": {"rot": Quaternion(-0.089104, -0.001784, 0.006571, 0.995999), "pos": Vector3(0.000000, 0.057960, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_ring.02.R": {"rot": Quaternion(-0.089105, 0.001784, -0.006570, 0.995999), "pos": Vector3(-0.000000, 0.057960, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_ring.03.L": {"rot": Quaternion(0.015288, -0.063911, 0.005856, 0.997821), "pos": Vector3(0.000000, 0.022851, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_ring.03.R": {"rot": Quaternion(0.015289, 0.063911, -0.005857, 0.997821), "pos": Vector3(-0.000000, 0.022851, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-foot.L": {"rot": Quaternion(-0.744040, 0.079787, 0.106510, 0.654747), "pos": Vector3(0.000000, 0.268928, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-foot.R": {"rot": Quaternion(-0.744054, -0.079662, -0.106416, 0.654762), "pos": Vector3(0.000000, 0.268929, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forearm.L": {"rot": Quaternion(0.306281, 0.066547, -0.369864, 0.874622), "pos": Vector3(-0.000000, 0.132381, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forearm.L.001": {"rot": Quaternion(-0.000000, -0.562822, -0.000000, 0.826578), "pos": Vector3(0.000000, 0.108935, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forearm.R": {"rot": Quaternion(0.306279, -0.066547, 0.369862, 0.874624), "pos": Vector3(-0.000000, 0.132381, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forearm.R.001": {"rot": Quaternion(-0.000000, 0.562822, 0.000000, 0.826578), "pos": Vector3(0.000000, 0.108934, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.L": {"rot": Quaternion(-0.694931, -0.132625, 0.696198, 0.121615), "pos": Vector3(-0.026909, 0.373745, 0.257111), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.L.001": {"rot": Quaternion(-0.608986, -0.210366, 0.755368, 0.119587), "pos": Vector3(-0.062196, 0.372121, 0.269566), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.L.002": {"rot": Quaternion(-0.340990, -0.127044, 0.929867, 0.054151), "pos": Vector3(-0.103455, 0.355396, 0.312458), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.R": {"rot": Quaternion(0.694930, -0.132625, 0.696199, -0.121615), "pos": Vector3(0.026909, 0.373745, 0.257111), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.R.001": {"rot": Quaternion(0.608986, -0.210366, 0.755369, -0.119586), "pos": Vector3(0.062196, 0.372121, 0.269566), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.R.002": {"rot": Quaternion(0.340989, -0.127044, 0.929868, -0.054151), "pos": Vector3(0.103455, 0.355396, 0.312458), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-hand.L": {"rot": Quaternion(0.106888, -0.628972, -0.368552, 0.676120), "pos": Vector3(0.000000, 0.108935, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-hand.R": {"rot": Quaternion(0.106887, 0.628972, 0.368552, 0.676120), "pos": Vector3(-0.000000, 0.108935, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw": {"rot": Quaternion(-0.000001, 0.392181, 0.919888, -0.000001), "pos": Vector3(0.000000, 0.003321, -0.254267), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw.L": {"rot": Quaternion(0.142523, 0.891060, 0.425408, -0.068756), "pos": Vector3(-0.103627, -0.045476, -0.360908), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw.L.001": {"rot": Quaternion(-0.298708, 0.000000, 0.157656, 0.941232), "pos": Vector3(0.000000, 0.055256, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw.R": {"rot": Quaternion(-0.142524, 0.891060, 0.425408, 0.068756), "pos": Vector3(0.103627, -0.045476, -0.360908), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw.R.001": {"rot": Quaternion(-0.298708, 0.000000, -0.157656, 0.941232), "pos": Vector3(-0.000000, 0.055256, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw_master": {"rot": Quaternion(-0.000000, 0.739846, 0.672776, -0.000000), "pos": Vector3(0.000000, -0.045476, -0.360908), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.L": {"rot": Quaternion(-0.637496, -0.311432, -0.436756, 0.553039), "pos": Vector3(0.082355, 0.166129, 0.253460), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.097239, -0.016502, -0.126256, 0.987082), "pos": Vector3(0.000000, 0.012512, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.224860, -0.023276, -0.148983, 0.962653), "pos": Vector3(-0.000000, 0.016664, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.022743, -0.014688, -0.315970, 0.948383), "pos": Vector3(0.000000, 0.019080, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.R": {"rot": Quaternion(-0.637497, 0.311431, 0.436756, 0.553039), "pos": Vector3(-0.082355, 0.166129, 0.253460), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.097240, 0.016502, 0.126257, 0.987082), "pos": Vector3(-0.000000, 0.012512, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.224860, 0.023276, 0.148983, 0.962653), "pos": Vector3(-0.000000, 0.016664, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.022744, 0.014688, 0.315968, 0.948384), "pos": Vector3(-0.000000, 0.019080, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.L": {"rot": Quaternion(-0.422005, 0.673490, 0.605122, -0.046371), "pos": Vector3(0.136305, 0.176830, 0.257412), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.145649, 0.031514, -0.342090, 0.927776), "pos": Vector3(0.000000, 0.013585, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.158857, 0.029529, -0.159893, 0.973821), "pos": Vector3(0.000000, 0.021753, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.244099, -0.002720, -0.303540, 0.921017), "pos": Vector3(0.000000, 0.014574, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.R": {"rot": Quaternion(0.422005, 0.673490, 0.605122, 0.046372), "pos": Vector3(-0.136305, 0.176830, 0.257412), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.145648, -0.031514, 0.342094, 0.927774), "pos": Vector3(-0.000000, 0.013585, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.158855, -0.029527, 0.159879, 0.973823), "pos": Vector3(-0.000000, 0.021752, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.244100, 0.002719, 0.303549, 0.921013), "pos": Vector3(-0.000000, 0.014574, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.B.L": {"rot": Quaternion(-0.568031, 0.697952, -0.389417, -0.196363), "pos": Vector3(0.000000, -0.086499, -0.236632), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.087964, 0.029603, 0.163556, 0.982158), "pos": Vector3(0.000000, 0.015501, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.B.R": {"rot": Quaternion(0.568031, 0.697952, -0.389417, 0.196363), "pos": Vector3(0.000000, -0.086499, -0.236632), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.087964, -0.029603, -0.163557, 0.982158), "pos": Vector3(0.000000, 0.015501, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.T.L": {"rot": Quaternion(-0.506810, 0.802084, -0.225868, -0.220879), "pos": Vector3(0.000000, -0.102366, -0.244496), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.T.L.001": {"rot": Quaternion(-0.002952, -0.082348, 0.196999, 0.976935), "pos": Vector3(0.000000, 0.016616, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.T.R": {"rot": Quaternion(0.506810, 0.802085, -0.225868, 0.220879), "pos": Vector3(0.000000, -0.102366, -0.244496), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.T.R.001": {"rot": Quaternion(-0.002952, 0.082348, -0.196999, 0.976935), "pos": Vector3(-0.000000, 0.016616, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose": {"rot": Quaternion(-0.000000, -0.351434, 0.936213, -0.000000), "pos": Vector3(-0.000000, 0.297150, 0.234624), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.001": {"rot": Quaternion(-0.148094, 0.000000, -0.000000, 0.988973), "pos": Vector3(0.000000, 0.021988, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.002": {"rot": Quaternion(-0.623879, 0.000000, -0.000000, 0.781521), "pos": Vector3(-0.000000, 0.035761, 0.293505), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.003": {"rot": Quaternion(0.262795, 0.000000, -0.000000, 0.964852), "pos": Vector3(0.000000, 0.015604, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.004": {"rot": Quaternion(-0.000000, -0.216074, 0.976377, 0.000000), "pos": Vector3(-0.000000, 0.241052, 0.206889), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.L": {"rot": Quaternion(-0.023361, -0.176837, 0.035902, 0.983308), "pos": Vector3(0.000000, 0.045921, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.L.001": {"rot": Quaternion(0.051319, 0.344818, 0.892911, 0.284915), "pos": Vector3(0.016584, 0.056773, 0.270910), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.R": {"rot": Quaternion(-0.023361, 0.176837, -0.035902, 0.983308), "pos": Vector3(0.000000, 0.045921, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.R.001": {"rot": Quaternion(-0.051319, 0.344818, 0.892911, -0.284915), "pos": Vector3(-0.016584, 0.056773, 0.270910), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.01.L": {"rot": Quaternion(-0.000000, -0.000000, -0.000000, 1.000000), "pos": Vector3(0.000000, -0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.01.R": {"rot": Quaternion(-0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, -0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.02.L": {"rot": Quaternion(0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.02.R": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.03.L": {"rot": Quaternion(0.000000, -0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.03.R": {"rot": Quaternion(-0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.04.L": {"rot": Quaternion(0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.04.R": {"rot": Quaternion(-0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-pelvis.L": {"rot": Quaternion(-0.238885, 0.403356, 0.883311, 0.000000), "pos": Vector3(0.164907, 0.487870, 0.088035), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-pelvis.R": {"rot": Quaternion(0.238885, 0.403355, 0.883311, -0.000000), "pos": Vector3(-0.164907, 0.487870, 0.088036), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shin.L": {"rot": Quaternion(0.542630, -0.022430, 0.098062, 0.833927), "pos": Vector3(-0.000000, 0.198955, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shin.L.001": {"rot": Quaternion(-0.000000, -0.001799, -0.000000, 0.999998), "pos": Vector3(0.000000, 0.268929, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shin.R": {"rot": Quaternion(0.542617, 0.022275, -0.098143, 0.833930), "pos": Vector3(-0.000000, 0.198956, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shin.R.001": {"rot": Quaternion(-0.000000, 0.001807, 0.000000, 0.999998), "pos": Vector3(-0.000000, 0.268929, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shoulder.L": {"rot": Quaternion(0.184680, -0.000000, 0.982799, 0.000000), "pos": Vector3(0.406196, -0.042683, 0.195716), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shoulder.R": {"rot": Quaternion(-0.184680, -0.000000, 0.982799, 0.000000), "pos": Vector3(-0.406196, -0.042683, 0.195716), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine": {"rot": Quaternion(0.902278, -0.000000, -0.000000, 0.431156), "pos": Vector3(-0.000000, 0.056545, 0.924846), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine.001": {"rot": Quaternion(-0.305946, 0.000000, 0.000000, 0.952049), "pos": Vector3(-0.000000, 0.161688, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine.002": {"rot": Quaternion(-0.206566, 0.000000, -0.000000, 0.978433), "pos": Vector3(0.000000, 0.146198, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine.003": {"rot": Quaternion(-0.119921, -0.000000, -0.000000, 0.992783), "pos": Vector3(-0.000000, 0.133355, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine.004": {"rot": Quaternion(0.263536, -0.000000, 0.000000, 0.964650), "pos": Vector3(-0.000000, 0.109956, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine.005": {"rot": Quaternion(-0.029295, -0.000000, -0.000000, 0.999571), "pos": Vector3(0.000000, 0.083561, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine.006": {"rot": Quaternion(-0.072979, 0.000000, -0.000000, 0.997333), "pos": Vector3(-0.000000, 0.090111, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-teeth.B": {"rot": Quaternion(0.000000, -0.156435, 0.987688, 0.000000), "pos": Vector3(0.000000, -0.057373, 0.270815), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-teeth.T": {"rot": Quaternion(0.000000, -0.156434, 0.987688, 0.000000), "pos": Vector3(0.000000, -0.054831, 0.271217), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-temple.L": {"rot": Quaternion(-0.022435, -0.102132, 0.990889, -0.084884), "pos": Vector3(-0.114016, 0.303047, 0.341265), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-temple.R": {"rot": Quaternion(0.022435, -0.102132, 0.990889, 0.084884), "pos": Vector3(0.114016, 0.303047, 0.341265), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thigh.L": {"rot": Quaternion(0.683401, 0.213856, -0.104178, 0.690200), "pos": Vector3(0.079649, 0.075817, 0.019652), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thigh.L.001": {"rot": Quaternion(-0.000000, 0.000561, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.198956, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thigh.R": {"rot": Quaternion(0.683398, -0.213843, 0.104190, 0.690205), "pos": Vector3(-0.079649, 0.075817, 0.019652), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thigh.R.001": {"rot": Quaternion(-0.000000, -0.000560, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.198956, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.01.L": {"rot": Quaternion(-0.064445, 0.708184, 0.170903, 0.681993), "pos": Vector3(0.000930, -0.001006, 0.013027), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.01.R": {"rot": Quaternion(-0.064445, -0.708184, -0.170903, 0.681993), "pos": Vector3(-0.000930, -0.001006, 0.013027), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.195796, 0.007834, -0.028816, 0.980190), "pos": Vector3(-0.000000, 0.081411, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.195796, -0.007834, 0.028816, 0.980190), "pos": Vector3(-0.000000, 0.081412, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.03.L": {"rot": Quaternion(0.057633, -0.019001, -0.019288, 0.997971), "pos": Vector3(-0.000000, 0.029504, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.03.R": {"rot": Quaternion(0.057633, 0.019001, 0.019288, 0.997971), "pos": Vector3(-0.000000, 0.029504, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-toe.L": {"rot": Quaternion(0.000002, 0.982578, -0.185851, 0.000050), "pos": Vector3(-0.000000, 0.103644, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-toe.R": {"rot": Quaternion(-0.000022, 0.982578, -0.185850, 0.000055), "pos": Vector3(0.000000, 0.103644, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-tongue": {"rot": Quaternion(-0.000000, 0.901835, -0.432080, 0.000000), "pos": Vector3(0.000000, -0.072047, -0.250772), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-tongue.001": {"rot": Quaternion(-0.185166, 0.000000, 0.000000, 0.982707), "pos": Vector3(-0.000000, 0.019861, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-tongue.002": {"rot": Quaternion(-0.360012, 0.000000, -0.000000, 0.932948), "pos": Vector3(0.000000, 0.026375, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-upper_arm.L": {"rot": Quaternion(0.092080, 0.043261, 0.943954, -0.314007), "pos": Vector3(0.132790, 0.213997, -0.022851), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(-0.000000, 0.000831, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.132381, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-upper_arm.R": {"rot": Quaternion(-0.092080, 0.043262, 0.943955, 0.314005), "pos": Vector3(-0.132790, 0.213997, -0.022851), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(0.000000, -0.000831, -0.000000, 1.000000), "pos": Vector3(-0.000000, 0.132381, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.L.002": {"rot": Quaternion(0.141074, 0.035072, 0.122047, 0.981821), "pos": Vector3(-0.000000, 0.050634, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.L.004": {"rot": Quaternion(-0.019113, -0.050043, 0.968360, -0.243740), "pos": Vector3(0.157040, 0.330511, 0.246002), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.R.002": {"rot": Quaternion(0.141074, -0.035072, -0.122047, 0.981821), "pos": Vector3(-0.000000, 0.050634, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.R.004": {"rot": Quaternion(0.019113, -0.050043, 0.968360, 0.243740), "pos": Vector3(-0.157040, 0.330511, 0.246002), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"butt.l": {"rot": Quaternion(0.048771, 0.843529, -0.533327, 0.040520), "pos": Vector3(-0.161444, -0.133830, -0.388079), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"butt.r": {"rot": Quaternion(-0.048827, 0.843527, -0.533331, -0.040462), "pos": Vector3(0.161457, -0.133816, -0.388077), "scale": Vector3(1.000000, 1.000000, 1.000000)},
}


const PENIS_BASE_POSE := {
	"Bone": {"rot": Quaternion(-0.144680, 0.985375, 0.082863, 0.035178), "pos": Vector3(0.157182, -0.293934, 0.110876), "scale": Vector3(1.326723, 1.248993, 1.159567)},
	"Bone.001": {"rot": Quaternion(0.000000, -0.044433, 0.000000, 0.999012), "pos": Vector3(0.000000, 0.088194, 0.000000), "scale": Vector3(1.146067, 1.310497, 1.153413)},
	"Bone.002": {"rot": Quaternion(0.000000, -0.039141, 0.000000, 0.999234), "pos": Vector3(0.000000, 0.143812, 0.000000), "scale": Vector3(1.000903, 0.999058, 1.000038)},
	"DEF-Bone": {"rot": Quaternion(-0.144208, 0.985160, 0.083682, 0.040764), "pos": Vector3(0.157182, -0.293934, 0.110876), "scale": Vector3(1.282069, 1.338003, 1.120579)},
	"DEF-Bone.001": {"rot": Quaternion(0.000000, -0.041011, 0.000000, 0.999159), "pos": Vector3(0.000000, 0.113794, 0.000000), "scale": Vector3(1.107371, 1.669326, 0.993004)},
	"DEF-Bone.002": {"rot": Quaternion(0.000000, 0.016629, 0.000000, 0.999862), "pos": Vector3(0.000000, 0.134245, 0.000000), "scale": Vector3(1.212426, 0.722792, 1.161218)},
	"ORG-Bone": {"rot": Quaternion(-0.144208, 0.985160, 0.083682, 0.040764), "pos": Vector3(0.157182, -0.293934, 0.110876), "scale": Vector3(1.282069, 1.338003, 1.120579)},
	"ORG-Bone.001": {"rot": Quaternion(0.000000, -0.041011, 0.000000, 0.999159), "pos": Vector3(0.000000, 0.113794, 0.000000), "scale": Vector3(1.107371, 1.669326, 0.993004)},
	"ORG-Bone.002": {"rot": Quaternion(0.000000, 0.016629, 0.000000, 0.999862), "pos": Vector3(0.000000, 0.134245, 0.000000), "scale": Vector3(1.212426, 0.722792, 1.161218)},
	"balls.bone": {"rot": Quaternion(0.998003, -0.000289, -0.002233, -0.063125), "pos": Vector3(0.183978, -0.388981, 0.077113), "scale": Vector3(1.000017, 1.000491, 1.000211)},
	"root": {"rot": Quaternion(-0.497405, -0.137371, -0.116133, 0.848664), "pos": Vector3(-0.053116, 3.075080, 0.397898), "scale": Vector3(1.134708, 1.024325, 1.022447)}, ## re-mirada 2026-12-15 recuo sem clipping: ponta no alvo, base na pelve dele
	"tweak_Bone": {"rot": Quaternion(0.000007, 0.000345, -0.000210, 1.000000), "pos": Vector3(-0.000000, -0.000000, -0.000000), "scale": Vector3(0.999950, 0.999950, 0.999950)},
	"tweak_Bone.001": {"rot": Quaternion(0.000097, 0.000000, 0.000556, 1.000000), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(0.999992, 1.000011, 1.000000)},
	"tweak_Bone.002": {"rot": Quaternion(-0.000000, 0.000001, -0.000008, 1.000000), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(0.999950, 0.999950, 0.999950)},
	"tweak_Bone.003": {"rot": Quaternion(0.000097, 0.000000, 0.000556, 1.000000), "pos": Vector3(-0.001309, 0.138599, 0.000238), "scale": Vector3(0.999992, 1.000011, 1.000000)},
}

func penis_base_pose() -> Dictionary:
	return PENIS_BASE_POSE


## Ancora (frente 4): desloca masculino+peca juntos p/
## selar o engajamento medido (ver RELATORIO).
func male_shift() -> Vector3:
	return Vector3(0.0, 0.04, -0.01)

func male_base_pose() -> Dictionary:
	return MALE_BASE_POSE


func base_pose() -> Dictionary:
	return BASE_POSE


func spec() -> Dictionary:
	return {
		"id": POSE_ID,
		"name": POSE_NAME,
		"character": CHARACTER,
		"primary": PRIMARY_ZONE,
		"anchor": ANCHOR_KIND,
		"framing": FRAMING,
		"penis": PENIS_PATH,
		"lineart": LINEART_PATH,
		"focus_frames": Vector2i(FOCUS_START_FRAME, FOCUS_END_FRAME),
		"cycle_hz": CYCLE_HZ,
		"cycle_period": CYCLE_PERIOD,
		"bones": bone_names(),
	}

## Parceiro masculino na pose (delta sobre o repouso do male.glb,
## medido no hibana_titjob_pose.blend, frame base 100): 177 ossos.
## O nó do modelo fica na identidade — o deslocamento relativo à
## Hibana está nos locais dos ossos.


func hips_pos() -> Vector3:
	return HIPS_POS


func head_pos() -> Vector3:
	return HEAD_POS


func penis_tip() -> Vector3:
	return PENIS_TIP


func camera_pos() -> Vector3:
	return CAMERA_POS


## Frame de Blender correspondente a `seconds` dentro do foco.
## Linear (sem módulo): o ciclo repete via sample(), o fluido usa o relógio.
func frame_for_time(seconds: float) -> float:
	return FOCUS_START_FRAME + seconds * FPS


## O fluido existe de f148 a f244, em UM evento crescente.
func is_ejaculating(frame: float) -> bool:
	return frame >= FLUID_START_FRAME and frame <= FLUID_END_FRAME


## O evento de fluido (V30-C6): um só, crescente, f148–244.
func fluid_event() -> Dictionary:
	return {"start": FLUID_START_FRAME, "end": FLUID_END_FRAME}


## Âncora do depósito no `.blend` (coords Godot): meio dos seios.
func fluid_anchor_blend() -> Vector3:
	return FLUID_ANCHOR_BLEND


func fluid_anchor_bones() -> Array:
	return ["DEF-breast.L", "DEF-breast.R"]


## Quantidade total de fluido (0..1): rampa única e contínua de f148 a
## f244 — sem degraus, sem pausas entre ondas. O depósito cresce junto.
func fluid_amount(frame: float) -> float:
	return clampf((frame - float(FLUID_START_FRAME)) / float(FLUID_END_FRAME - FLUID_START_FRAME), 0.0, 1.0)


func fluid_color() -> Color:
	return FLUID_COLOR


func fluid_gloss() -> float:
	return FLUID_GLOSS


## Zona do fluido: peito (fora). O renderer usa as taxas de vazamento
## do ramo não-oral (mesmas do vaginal); a zona só escolhe as taxas.
func primary_zone() -> String:
	return "chest"


func inside_vaginal_leak_rate() -> float:
	return INSIDE_LEAK_RATE


func inside_vaginal_drip_rate() -> float:
	return INSIDE_DRIP_RATE


func pool_grow_rate() -> float:
	return POOL_GROW_RATE


func inside_oral_leak_rate() -> float:
	return INSIDE_LEAK_RATE


func inside_oral_drip_rate() -> float:
	return INSIDE_DRIP_RATE


## Modo do fluido: "outside" (peça fora de zona — depósito na superfície).
func fluid_mode(zone: String, piece_engaged: bool) -> String:
	if piece_engaged and (zone == "vaginal" or zone == "oral"):
		return "inside"
	return "outside"


func describe() -> String:
	return "titjob: ajoelhada, peça vertical entre os seios, duas mãos bombeando 2,40-3,00 Hz, fluido crescente no peito f148-244, saco sem contracao"
