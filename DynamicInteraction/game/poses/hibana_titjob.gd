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
## - Cena: frames 100-148 (ciclo de bombeio, 48 fr @ 24 fps = 0,5 Hz ADOTADO;
##   sem período limpo medido no vídeo: autocorrelação dos dense_fluid_titjob
##   é plana — ver TITJOB_CHEST_REPORT.md).
## - Postura no frame base: quadril (0, 0,050, 0,390), cabeça (0, 0,007,
##   0,911), peito (0, -0,064, 0,587) (Blender, metros); seios L/R
##   (+-0,113, -0,018, 0,727), meio (0, -0,018, 0,727).
## - Peça: `penis.001` + `RIG-Armature.001`. Ponta (-0,006, 0,039, 0,657),
##   base (0, 0,038, 0,493) (Blender, metros; haste DEF, 163,7 mm).
##   Base->pelve dele 76,2 mm (pelve dele (0, 0,008, 0,423)).
## - Câmera: médio-fechado frontal do torso, cabeça fora do quadro
##   (f_080); olho (0, 1,45, -1,15), alvo (0, 1,39, 0) no palco.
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

## Câmera do par (Menu V2): olho e alvo em coordenadas do palco
## (centrado na raiz dela no frame 100), medidos a partir do peito
## (meio dos seios no palco) e do enquadramento do ato 5 do V30
## (médio-fechado frontal do torso, cabeça fora do quadro).
const CAMERA_EYE := Vector3(0.000000, 1.450000, 1.150000)
const CAMERA_LOOK := Vector3(0.000000, 1.394000, 0.000000)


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
const CYCLE_HZ := 0.5
const CYCLE_PERIOD := 1.0 / CYCLE_HZ
## TODO: postura medida no foco (mundo, metros).
const HIPS_POS := Vector3(0.000000, 1.050000, -0.069000)
const HEAD_POS := Vector3(0.000000, 1.581000, -0.025000)
const PENIS_TIP := Vector3(-0.005190, 1.324878, 0.121703)
const CAMERA_POS := Vector3(0.000000, 1.450000, 1.150000)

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
		"amp_pos": Vector3(0.00229, 0.01136, 0.01069),
		"peak_pos": Vector3(0.25000, 0.75000, 0.75000),
	},
	{
		"bone": "DEF-upper_arm.R", "label": "upper_arm_R",
		"amp_rot": Vector3(0.00000, 0.00000, 0.00000),
		"peak_rot": Vector3(0.50000, 0.50000, 0.50000),
		"amp_pos": Vector3(0.00697, 0.01263, 0.01249),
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
		"amp_rot": Vector3(0.36637, 0.24791, 0.05415),
		"peak_rot": Vector3(0.24978, 0.24939, 0.25557),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos": Vector3(0.50000, 0.50000, 0.50000),
	},
	{
		"bone": "DEF-hand.R", "label": "hand_R",
		"amp_rot": Vector3(0.07919, 0.39038, 0.23041),
		"peak_rot": Vector3(0.24588, 0.25062, 0.24871),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos": Vector3(0.50000, 0.50000, 0.50000),
	},
]


## Fase do ciclo de bombeio (0-1) para o tempo t em segundos.
func cycle_phase(t: float) -> float:
	return fposmod(t * CYCLE_HZ, 1.0)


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
	# Aperto (frente 4): os canais medidos de DEF-breast sao zero;
	# a deformacao estatica esta no BASE_POSE (yaw p/ centro +
	# pitch p/ cima) e aqui pulsa no ciclo. Eixos locais do seio:
	# +X local ~ levanta, +-Y local ~ fecha p/ centro (L/R espelho).
	var sq := 0.5 + 0.5 * cos(TAU * phase)
	out["DEF-breast.L"] = {"rot": Vector3(0.10 * sq, 0.13 * sq, 0.0), "pos": Vector3.ZERO}
	out["DEF-breast.R"] = {"rot": Vector3(0.10 * sq, -0.13 * sq, 0.0), "pos": Vector3.ZERO}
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
	"DEF-breast.L": {"rot": Quaternion(-0.1189881, 0.08008338, -0.06215985, 0.9877068), "pos": Vector3(-1.387779e-17, -2.220446e-16, 0), "scale": Vector3(1, 1, 1)},
	"DEF-breast.R": {"rot": Quaternion(-0.1189879, -0.08008325, 0.06215981, 0.9877068), "pos": Vector3(0, -1.110223e-16, 0), "scale": Vector3(1, 1, 1)},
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
const MALE_BASE_POSE := {
	"DEF-breast.L": {"rot": Quaternion(0.487265, -0.002035, -0.704237, 0.516351), "pos": Vector3(0.163430, -0.004623, 0.189517), "scale": Vector3(1.047689, 1.047689, 1.047689)},
	"DEF-breast.R": {"rot": Quaternion(0.487265, 0.002035, 0.704237, 0.516351), "pos": Vector3(-0.163752, -0.004623, 0.189519), "scale": Vector3(1.047689, 1.047689, 1.047689)},
	"DEF-brow.B.L": {"rot": Quaternion(-0.403332, -0.689237, 0.080710, 0.596458), "pos": Vector3(-0.097541, 0.264335, -0.304401), "scale": Vector3(1.073936, 1.073936, 1.073936)},
	"DEF-brow.B.L.001": {"rot": Quaternion(-0.326671, 0.037207, 0.120689, 0.936662), "pos": Vector3(0.000298, 0.027599, 0.004649), "scale": Vector3(1.006803, 1.006803, 1.006803)},
	"DEF-brow.B.L.002": {"rot": Quaternion(-0.145432, -0.016496, -0.115494, 0.982465), "pos": Vector3(0.003447, 0.039754, -0.002921), "scale": Vector3(0.998145, 0.998145, 0.998145)},
	"DEF-brow.B.L.003": {"rot": Quaternion(-0.445529, 0.039485, 0.281472, 0.848951), "pos": Vector3(-0.004612, 0.000630, -0.002056), "scale": Vector3(1.001993, 1.001993, 1.001993)},
	"DEF-brow.B.L.004": {"rot": Quaternion(0.899602, 0.011697, 0.435129, -0.035236), "pos": Vector3(-0.027537, 0.184757, -0.340128), "scale": Vector3(1.070921, 1.070921, 1.070921)},
	"DEF-brow.B.R": {"rot": Quaternion(-0.403333, 0.689236, -0.080710, 0.596458), "pos": Vector3(0.097861, 0.264335, -0.304401), "scale": Vector3(1.073937, 1.073937, 1.073937)},
	"DEF-brow.B.R.001": {"rot": Quaternion(-0.326671, -0.037209, -0.120688, 0.936662), "pos": Vector3(-0.000298, 0.027599, 0.004649), "scale": Vector3(1.006804, 1.006804, 1.006804)},
	"DEF-brow.B.R.002": {"rot": Quaternion(-0.145459, 0.016490, 0.115465, 0.982465), "pos": Vector3(-0.003447, 0.039753, -0.002922), "scale": Vector3(0.998144, 0.998144, 0.998144)},
	"DEF-brow.B.R.003": {"rot": Quaternion(-0.445497, -0.039482, -0.281443, 0.848978), "pos": Vector3(0.004612, 0.000633, -0.002057), "scale": Vector3(1.001993, 1.001993, 1.001993)},
	"DEF-brow.B.R.004": {"rot": Quaternion(0.899602, -0.011696, -0.435129, -0.035237), "pos": Vector3(0.027859, 0.184757, -0.340128), "scale": Vector3(1.070921, 1.070921, 1.070921)},
	"DEF-brow.T.L": {"rot": Quaternion(-0.050560, 0.918317, 0.041470, 0.390408), "pos": Vector3(-0.103222, 0.233373, -0.289147), "scale": Vector3(1.069324, 1.069324, 1.069324)},
	"DEF-brow.T.L.001": {"rot": Quaternion(-0.178676, -0.648560, 0.675434, -0.302050), "pos": Vector3(-0.110458, 0.293953, -0.287692), "scale": Vector3(1.068920, 1.068920, 1.068920)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.259604, 0.011316, 0.254130, 0.931609), "pos": Vector3(0.001052, 0.067587, -0.000267), "scale": Vector3(1.000228, 1.000228, 1.000228)},
	"DEF-brow.T.L.003": {"rot": Quaternion(-0.538911, -0.130177, 0.784756, -0.277104), "pos": Vector3(-0.027946, 0.280475, -0.352340), "scale": Vector3(1.068946, 1.068946, 1.068946)},
	"DEF-brow.T.R": {"rot": Quaternion(0.050560, 0.918317, 0.041469, -0.390408), "pos": Vector3(0.103543, 0.233373, -0.289147), "scale": Vector3(1.069324, 1.069324, 1.069324)},
	"DEF-brow.T.R.001": {"rot": Quaternion(0.178676, -0.648559, 0.675434, 0.302050), "pos": Vector3(0.110780, 0.293953, -0.287692), "scale": Vector3(1.068921, 1.068921, 1.068921)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.259602, -0.011316, -0.254131, 0.931609), "pos": Vector3(-0.001051, 0.067587, -0.000267), "scale": Vector3(1.000228, 1.000228, 1.000228)},
	"DEF-brow.T.R.003": {"rot": Quaternion(0.538911, -0.130177, 0.784756, 0.277104), "pos": Vector3(0.028268, 0.280475, -0.352340), "scale": Vector3(1.068944, 1.068944, 1.068944)},
	"DEF-cheek.B.L": {"rot": Quaternion(-0.347124, 0.699079, 0.559159, 0.279524), "pos": Vector3(-0.029850, 0.154638, -0.338734), "scale": Vector3(1.068910, 1.068910, 1.068910)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.666127, -0.000000, 0.080985, 0.741429), "pos": Vector3(-0.000001, 0.085694, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.B.R": {"rot": Quaternion(0.347125, 0.699079, 0.559160, -0.279523), "pos": Vector3(0.030171, 0.154638, -0.338734), "scale": Vector3(1.068910, 1.068910, 1.068910)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.666127, -0.000000, -0.080985, 0.741428), "pos": Vector3(0.000001, 0.085694, -0.000001), "scale": Vector3(1.000001, 1.000001, 1.000001)},
	"DEF-cheek.T.L": {"rot": Quaternion(0.429655, -0.181339, 0.815800, -0.342027), "pos": Vector3(-0.103229, 0.233372, -0.289146), "scale": Vector3(1.068910, 1.068910, 1.068910)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.202630, 0.191460, -0.110822, 0.953941), "pos": Vector3(-0.010526, 0.013548, -0.020780), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.T.R": {"rot": Quaternion(-0.429656, -0.181339, 0.815800, 0.342027), "pos": Vector3(0.103550, 0.233372, -0.289146), "scale": Vector3(1.068910, 1.068910, 1.068910)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.202630, -0.191459, 0.110823, 0.953941), "pos": Vector3(0.010526, 0.013548, -0.020780), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-chin": {"rot": Quaternion(0.000000, 0.203398, 0.979096, 0.000000), "pos": Vector3(0.000160, -0.271722, 0.265996), "scale": Vector3(1.068910, 1.068910, 1.068910)},
	"DEF-chin.001": {"rot": Quaternion(-0.505835, -0.000000, -0.000000, 0.862630), "pos": Vector3(0.000000, 0.018714, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-chin.L": {"rot": Quaternion(-0.526524, -0.000001, 0.288905, 0.799566), "pos": Vector3(-0.000001, 0.069995, -0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-chin.R": {"rot": Quaternion(-0.526524, 0.000001, -0.288905, 0.799566), "pos": Vector3(0.000001, 0.069995, -0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L": {"rot": Quaternion(-0.148301, 0.988871, -0.011913, -0.000000), "pos": Vector3(-0.291793, 0.164534, -0.220711), "scale": Vector3(1.068910, 1.068910, 1.068910)},
	"DEF-ear.L.001": {"rot": Quaternion(-0.298002, 0.870802, 0.386155, -0.061501), "pos": Vector3(-0.303455, 0.202533, -0.221647), "scale": Vector3(1.068910, 1.068910, 1.068910)},
	"DEF-ear.L.002": {"rot": Quaternion(-0.412676, 0.253582, 0.865015, -0.130931), "pos": Vector3(-0.315492, 0.215914, -0.203543), "scale": Vector3(1.068910, 1.068910, 1.068910)},
	"DEF-ear.L.003": {"rot": Quaternion(-0.517759, -0.000001, -0.192016, 0.833700), "pos": Vector3(0.000000, 0.033812, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L.004": {"rot": Quaternion(0.147648, 0.729874, -0.661019, 0.092397), "pos": Vector3(-0.300077, 0.162509, -0.197712), "scale": Vector3(1.068910, 1.068910, 1.068910)},
	"DEF-ear.R": {"rot": Quaternion(0.148301, 0.988871, -0.011913, -0.000000), "pos": Vector3(0.292105, 0.164488, -0.220648), "scale": Vector3(1.068910, 1.068910, 1.068910)},
	"DEF-ear.R.001": {"rot": Quaternion(0.298003, 0.870802, 0.386156, 0.061502), "pos": Vector3(0.303766, 0.202488, -0.221584), "scale": Vector3(1.068910, 1.068910, 1.068910)},
	"DEF-ear.R.002": {"rot": Quaternion(0.412675, 0.253583, 0.865015, 0.130932), "pos": Vector3(0.315804, 0.215869, -0.203479), "scale": Vector3(1.068910, 1.068910, 1.068910)},
	"DEF-ear.R.003": {"rot": Quaternion(-0.517759, 0.000001, 0.192017, 0.833699), "pos": Vector3(-0.000000, 0.033812, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R.004": {"rot": Quaternion(-0.147648, 0.729875, -0.661019, -0.092397), "pos": Vector3(0.300388, 0.162464, -0.197649), "scale": Vector3(1.068910, 1.068910, 1.068910)},
	"DEF-eye.L": {"rot": Quaternion(-0.000118, -0.646553, 0.762691, -0.016471), "pos": Vector3(0.103976, -0.350736, 0.239491), "scale": Vector3(1.068924, 1.068924, 1.068924)},
	"DEF-eye.R": {"rot": Quaternion(0.000117, -0.646553, 0.762691, 0.016471), "pos": Vector3(-0.104297, -0.350738, 0.239492), "scale": Vector3(1.068923, 1.068923, 1.068923)},
	"DEF-eye_iris.L": {"rot": Quaternion(0.000322, -0.000001, -0.000038, 1.000000), "pos": Vector3(-0.000029, 0.039398, -0.000117), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_iris.R": {"rot": Quaternion(0.000322, 0.000001, 0.000038, 1.000000), "pos": Vector3(0.000028, 0.039397, -0.000117), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_master.L": {"rot": Quaternion(0.000000, -0.000002, 1.000000, 0.000000), "pos": Vector3(0.107059, -0.380267, 0.216473), "scale": Vector3(1.068911, 1.068911, 1.068911)},
	"DEF-eye_master.R": {"rot": Quaternion(0.000000, -0.000002, 1.000000, 0.000000), "pos": Vector3(-0.107380, -0.380267, 0.216474), "scale": Vector3(1.068910, 1.068910, 1.068910)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.112772, -0.002653, 0.180446, 0.977095), "pos": Vector3(0.000188, 0.064570, 0.000083), "scale": Vector3(0.999857, 0.999857, 0.999857)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.112773, 0.002652, -0.180451, 0.977094), "pos": Vector3(-0.000188, 0.064570, 0.000083), "scale": Vector3(0.999857, 0.999857, 0.999857)},
	"DEF-f_index.02.L": {"rot": Quaternion(-0.112225, 0.021563, 0.235480, 0.965137), "pos": Vector3(-0.000113, 0.048038, 0.000029), "scale": Vector3(0.999832, 0.999832, 0.999832)},
	"DEF-f_index.02.R": {"rot": Quaternion(-0.112225, -0.021562, -0.235480, 0.965137), "pos": Vector3(0.000113, 0.048039, 0.000029), "scale": Vector3(0.999832, 0.999832, 0.999832)},
	"DEF-f_index.03.L": {"rot": Quaternion(0.005688, 0.007072, 0.200531, 0.979645), "pos": Vector3(0.000052, 0.026565, -0.000023), "scale": Vector3(0.999984, 0.999984, 0.999984)},
	"DEF-f_index.03.R": {"rot": Quaternion(0.005688, -0.007072, -0.200530, 0.979646), "pos": Vector3(-0.000053, 0.026563, -0.000024), "scale": Vector3(0.999984, 0.999984, 0.999984)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.059434, -0.047509, 0.328177, 0.941547), "pos": Vector3(0.000122, 0.069005, 0.000177), "scale": Vector3(0.999772, 0.999772, 0.999772)},
	"DEF-f_middle.01.R": {"rot": Quaternion(0.059434, 0.047509, -0.328177, 0.941547), "pos": Vector3(-0.000120, 0.069006, 0.000177), "scale": Vector3(0.999772, 0.999772, 0.999772)},
	"DEF-f_middle.02.L": {"rot": Quaternion(-0.065595, 0.042976, 0.228194, 0.970452), "pos": Vector3(-0.000059, 0.057212, 0.000085), "scale": Vector3(0.999726, 0.999726, 0.999726)},
	"DEF-f_middle.02.R": {"rot": Quaternion(-0.065594, -0.042976, -0.228195, 0.970452), "pos": Vector3(0.000058, 0.057212, 0.000084), "scale": Vector3(0.999726, 0.999726, 0.999726)},
	"DEF-f_middle.03.L": {"rot": Quaternion(0.020520, -0.027155, 0.197501, 0.979712), "pos": Vector3(0.000046, 0.023981, -0.000035), "scale": Vector3(0.999978, 0.999978, 0.999978)},
	"DEF-f_middle.03.R": {"rot": Quaternion(0.020520, 0.027154, -0.197501, 0.979712), "pos": Vector3(-0.000046, 0.023981, -0.000034), "scale": Vector3(0.999978, 0.999978, 0.999978)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(0.013935, -0.003065, 0.512462, 0.858591), "pos": Vector3(-0.000024, 0.067543, 0.000265), "scale": Vector3(0.999514, 0.999514, 0.999514)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(0.013932, 0.003064, -0.512467, 0.858589), "pos": Vector3(0.000024, 0.067543, 0.000266), "scale": Vector3(0.999514, 0.999514, 0.999514)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(-0.048425, -0.017300, 0.285998, 0.956850), "pos": Vector3(0.000064, 0.042337, 0.000067), "scale": Vector3(0.999958, 0.999958, 0.999958)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(-0.048425, 0.017301, -0.285998, 0.956850), "pos": Vector3(-0.000064, 0.042337, 0.000067), "scale": Vector3(0.999958, 0.999958, 0.999958)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(0.047516, -0.033611, 0.203999, 0.977239), "pos": Vector3(-0.000000, 0.018772, -0.000014), "scale": Vector3(0.999967, 0.999967, 0.999967)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(0.047517, 0.033611, -0.203999, 0.977239), "pos": Vector3(0.000000, 0.018770, -0.000014), "scale": Vector3(0.999967, 0.999967, 0.999967)},
	"DEF-f_ring.01.L": {"rot": Quaternion(0.046214, 0.025545, 0.426319, 0.903031), "pos": Vector3(0.000073, 0.068825, 0.000225), "scale": Vector3(0.999779, 0.999779, 0.999779)},
	"DEF-f_ring.01.R": {"rot": Quaternion(0.046215, -0.025545, -0.426320, 0.903030), "pos": Vector3(-0.000073, 0.068825, 0.000225), "scale": Vector3(0.999778, 0.999778, 0.999778)},
	"DEF-f_ring.02.L": {"rot": Quaternion(-0.065678, 0.010470, 0.254531, 0.964775), "pos": Vector3(-0.000015, 0.057515, 0.000081), "scale": Vector3(0.999855, 0.999855, 0.999855)},
	"DEF-f_ring.02.R": {"rot": Quaternion(-0.065680, -0.010469, -0.254530, 0.964775), "pos": Vector3(0.000015, 0.057515, 0.000081), "scale": Vector3(0.999855, 0.999855, 0.999855)},
	"DEF-f_ring.03.L": {"rot": Quaternion(0.041726, -0.065838, 0.197633, 0.977172), "pos": Vector3(0.000024, 0.022680, -0.000027), "scale": Vector3(0.999887, 0.999887, 0.999887)},
	"DEF-f_ring.03.R": {"rot": Quaternion(0.041727, 0.065838, -0.197633, 0.977172), "pos": Vector3(-0.000024, 0.022680, -0.000027), "scale": Vector3(0.999887, 0.999887, 0.999887)},
	"DEF-foot.L": {"rot": Quaternion(0.553708, -0.003974, -0.021857, 0.832414), "pos": Vector3(-0.010207, 0.099903, -0.240636), "scale": Vector3(1.017393, 1.017393, 1.017393)},
	"DEF-foot.R": {"rot": Quaternion(0.553723, 0.003956, 0.021761, 0.832407), "pos": Vector3(0.010162, 0.099898, -0.240641), "scale": Vector3(1.017394, 1.017394, 1.017394)},
	"DEF-forearm.L": {"rot": Quaternion(-0.086374, -0.186446, 0.041352, 0.977787), "pos": Vector3(0.030481, 0.129278, -0.061759), "scale": Vector3(1.002486, 1.002486, 1.002486)},
	"DEF-forearm.L.001": {"rot": Quaternion(0.309505, -0.123333, 0.535059, 0.776342), "pos": Vector3(-0.002417, 0.113719, -0.056479), "scale": Vector3(1.018982, 1.018982, 1.018982)},
	"DEF-forearm.R": {"rot": Quaternion(-0.086381, 0.186446, -0.041356, 0.977786), "pos": Vector3(-0.030481, 0.129277, -0.061761), "scale": Vector3(1.002486, 1.002486, 1.002486)},
	"DEF-forearm.R.001": {"rot": Quaternion(0.309505, 0.123333, -0.535058, 0.776343), "pos": Vector3(0.002415, 0.113718, -0.056479), "scale": Vector3(1.018983, 1.018983, 1.018983)},
	"DEF-forehead.L": {"rot": Quaternion(-0.705379, -0.022094, 0.708395, 0.011407), "pos": Vector3(-0.028602, 0.326100, -0.350426), "scale": Vector3(1.068911, 1.068911, 1.068911)},
	"DEF-forehead.L.001": {"rot": Quaternion(-0.619312, -0.101942, 0.777994, 0.028029), "pos": Vector3(-0.066208, 0.330015, -0.337638), "scale": Vector3(1.068989, 1.068989, 1.068989)},
	"DEF-forehead.L.002": {"rot": Quaternion(-0.345262, 0.019973, 0.938294, 0.000146), "pos": Vector3(-0.110423, 0.325727, -0.288100), "scale": Vector3(1.068976, 1.068976, 1.068976)},
	"DEF-forehead.R": {"rot": Quaternion(0.705378, -0.022094, 0.708395, -0.011407), "pos": Vector3(0.028923, 0.326100, -0.350426), "scale": Vector3(1.068910, 1.068910, 1.068910)},
	"DEF-forehead.R.001": {"rot": Quaternion(0.619312, -0.101941, 0.777995, -0.028028), "pos": Vector3(0.066529, 0.330015, -0.337639), "scale": Vector3(1.068989, 1.068989, 1.068989)},
	"DEF-forehead.R.002": {"rot": Quaternion(0.345261, 0.019973, 0.938294, -0.000146), "pos": Vector3(0.110744, 0.325727, -0.288100), "scale": Vector3(1.068976, 1.068976, 1.068976)},
	"DEF-hand.L": {"rot": Quaternion(0.041039, -0.658568, 0.439414, 0.609523), "pos": Vector3(0.086920, 0.059917, -0.020468), "scale": Vector3(1.015344, 1.015344, 1.015344)},
	"DEF-hand.R": {"rot": Quaternion(0.041038, 0.658574, -0.439409, 0.609521), "pos": Vector3(-0.086922, 0.059918, -0.020468), "scale": Vector3(1.015344, 1.015344, 1.015344)},
	"DEF-jaw": {"rot": Quaternion(-0.000001, 0.531255, 0.847212, -0.000001), "pos": Vector3(0.000160, -0.248081, 0.217133), "scale": Vector3(1.068910, 1.068910, 1.068910)},
	"DEF-jaw.L": {"rot": Quaternion(0.151525, 0.946638, 0.280778, -0.045613), "pos": Vector3(-0.110606, -0.332913, 0.124842), "scale": Vector3(1.068910, 1.068910, 1.068910)},
	"DEF-jaw.L.001": {"rot": Quaternion(-0.298708, -0.000000, 0.157657, 0.941232), "pos": Vector3(0.000001, 0.055257, 0.000001), "scale": Vector3(1.000001, 1.000001, 1.000001)},
	"DEF-jaw.R": {"rot": Quaternion(-0.151525, 0.946638, 0.280778, 0.045613), "pos": Vector3(0.110928, -0.332913, 0.124842), "scale": Vector3(1.068910, 1.068910, 1.068910)},
	"DEF-jaw.R.001": {"rot": Quaternion(-0.298708, 0.000000, -0.157657, 0.941232), "pos": Vector3(-0.000001, 0.055257, 0.000001), "scale": Vector3(1.000001, 1.000001, 1.000001)},
	"DEF-jaw_master": {"rot": Quaternion(0.000000, 0.835983, 0.548756, 0.000000), "pos": Vector3(0.000160, -0.332913, 0.124842), "scale": Vector3(1.068910, 1.068910, 1.068910)},
	"DEF-lid.B.L": {"rot": Quaternion(-0.581768, -0.056880, -0.258185, 0.769189), "pos": Vector3(0.074547, -0.424233, 0.214044), "scale": Vector3(1.069140, 1.069140, 1.069140)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.168698, -0.013906, -0.257956, 0.951213), "pos": Vector3(-0.002028, 0.016117, 0.001625), "scale": Vector3(1.090834, 1.090834, 1.090834)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.233570, 0.085810, -0.467842, 0.848060), "pos": Vector3(0.003713, 0.034140, 0.007098), "scale": Vector3(0.990471, 0.990471, 0.990471)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.147778, -0.073218, -0.255414, 0.952662), "pos": Vector3(-0.004714, 0.003065, -0.011703), "scale": Vector3(0.972878, 0.972878, 0.972878)},
	"DEF-lid.B.R": {"rot": Quaternion(-0.581765, 0.056867, 0.258178, 0.769194), "pos": Vector3(-0.074869, -0.424232, 0.214046), "scale": Vector3(1.069140, 1.069140, 1.069140)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.168700, 0.013904, 0.258002, 0.951200), "pos": Vector3(0.002029, 0.016120, 0.001625), "scale": Vector3(1.090867, 1.090867, 1.090867)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.233569, -0.085810, 0.467796, 0.848086), "pos": Vector3(-0.003712, 0.034136, 0.007096), "scale": Vector3(0.990451, 0.990451, 0.990451)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.147774, 0.073230, 0.255438, 0.952655), "pos": Vector3(0.004716, 0.003067, -0.011702), "scale": Vector3(0.972877, 0.972877, 0.972877)},
	"DEF-lid.T.L": {"rot": Quaternion(-0.614248, 0.366025, 0.650895, 0.255069), "pos": Vector3(0.146607, -0.410843, 0.227676), "scale": Vector3(1.070259, 1.070259, 1.070259)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.217342, 0.032284, -0.354083, 0.909036), "pos": Vector3(-0.006119, -0.001728, -0.002272), "scale": Vector3(1.112659, 1.112659, 1.112659)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.093167, -0.081468, 0.250234, 0.960243), "pos": Vector3(-0.008573, 0.043680, 0.003922), "scale": Vector3(0.984653, 0.984653, 0.984653)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.170238, -0.087941, 0.122373, 0.973812), "pos": Vector3(-0.011979, 0.019446, 0.003011), "scale": Vector3(1.003998, 1.003998, 1.003998)},
	"DEF-lid.T.R": {"rot": Quaternion(0.614237, 0.366044, 0.650907, -0.255038), "pos": Vector3(-0.146925, -0.410845, 0.227675), "scale": Vector3(1.070261, 1.070261, 1.070261)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.217345, -0.032281, 0.354099, 0.909028), "pos": Vector3(0.006120, -0.001729, -0.002272), "scale": Vector3(1.112685, 1.112685, 1.112685)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.093166, 0.081481, -0.250222, 0.960245), "pos": Vector3(0.008572, 0.043679, 0.003921), "scale": Vector3(0.984650, 0.984650, 0.984650)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.170223, 0.087903, -0.122327, 0.973824), "pos": Vector3(0.011976, 0.019444, 0.003010), "scale": Vector3(1.003998, 1.003998, 1.003998)},
	"DEF-lip.B.L": {"rot": Quaternion(0.203070, -0.701126, -0.208537, 0.650920), "pos": Vector3(0.010030, -0.726430, 0.007943), "scale": Vector3(1.068908, 1.068908, 1.068908)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.513276, 0.022661, 0.857502, 0.026915), "pos": Vector3(0.002817, 2.243074, -0.016772), "scale": Vector3(2.532744, 2.532744, 2.532744)},
	"DEF-lip.B.R": {"rot": Quaternion(0.203004, 0.701149, 0.208463, 0.650940), "pos": Vector3(-0.009709, -0.726430, 0.007943), "scale": Vector3(1.068908, 1.068908, 1.068908)},
	"DEF-lip.B.R.001": {"rot": Quaternion(-0.513278, 0.022414, 0.857505, -0.026993), "pos": Vector3(-0.003281, 2.243074, -0.016814), "scale": Vector3(2.535340, 2.535340, 2.535340)},
	"DEF-lip.T.L": {"rot": Quaternion(0.167804, -0.793801, -0.236258, 0.534700), "pos": Vector3(-0.001612, -0.036807, 0.479543), "scale": Vector3(1.068909, 1.068909, 1.068909)},
	"DEF-lip.T.L.001": {"rot": Quaternion(0.061895, 0.033329, 0.997474, 0.010197), "pos": Vector3(-0.002510, 0.268175, 0.013793), "scale": Vector3(2.556679, 2.556679, 2.556679)},
	"DEF-lip.T.R": {"rot": Quaternion(0.167852, 0.793782, 0.236318, 0.534686), "pos": Vector3(0.001932, -0.036806, 0.479544), "scale": Vector3(1.068909, 1.068909, 1.068909)},
	"DEF-lip.T.R.001": {"rot": Quaternion(-0.061897, 0.033453, 0.997471, -0.010075), "pos": Vector3(0.002551, 0.268176, 0.013807), "scale": Vector3(2.554451, 2.554451, 2.554451)},
	"DEF-nose": {"rot": Quaternion(-0.000001, -0.200650, 0.979663, -0.000000), "pos": Vector3(0.000160, 0.240806, -0.347985), "scale": Vector3(1.068910, 1.068910, 1.068910)},
	"DEF-nose.001": {"rot": Quaternion(-0.148095, 0.000000, -0.000000, 0.988973), "pos": Vector3(-0.000000, 0.021987, -0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.002": {"rot": Quaternion(-0.493938, -0.000000, -0.000000, 0.869497), "pos": Vector3(-0.000160, -0.536869, 0.223247), "scale": Vector3(1.068910, 1.068910, 1.068910)},
	"DEF-nose.003": {"rot": Quaternion(0.262780, 0.000000, 0.000000, 0.964856), "pos": Vector3(0.000000, 0.015603, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.004": {"rot": Quaternion(-0.000001, -0.060678, 0.998157, -0.000000), "pos": Vector3(0.000160, 0.174616, -0.357651), "scale": Vector3(1.068910, 1.068910, 1.068910)},
	"DEF-nose.L": {"rot": Quaternion(-0.025974, -0.175668, 0.028525, 0.983693), "pos": Vector3(-0.001088, 0.168313, -0.001378), "scale": Vector3(1.004622, 1.004622, 1.004622)},
	"DEF-nose.L.001": {"rot": Quaternion(0.206486, 0.628376, 0.713394, 0.231467), "pos": Vector3(0.019636, -0.512257, -0.117158), "scale": Vector3(1.068910, 1.068910, 1.068910)},
	"DEF-nose.R": {"rot": Quaternion(-0.025976, 0.175668, -0.028522, 0.983693), "pos": Vector3(0.001087, 0.168313, -0.001378), "scale": Vector3(1.004621, 1.004621, 1.004621)},
	"DEF-nose.R.001": {"rot": Quaternion(-0.206486, 0.628376, 0.713394, -0.231467), "pos": Vector3(-0.019958, -0.512257, -0.117158), "scale": Vector3(1.068910, 1.068910, 1.068910)},
	"DEF-palm.01.L": {"rot": Quaternion(0.000496, -0.001937, -0.002762, 0.999994), "pos": Vector3(0.000111, -0.000174, 0.000015), "scale": Vector3(0.999540, 0.999540, 0.999540)},
	"DEF-palm.01.R": {"rot": Quaternion(0.000497, 0.001937, 0.002761, 0.999994), "pos": Vector3(-0.000110, -0.000173, 0.000015), "scale": Vector3(0.999540, 0.999540, 0.999540)},
	"DEF-palm.02.L": {"rot": Quaternion(0.001073, -0.000928, 0.000465, 0.999999), "pos": Vector3(0.000052, -0.000186, 0.000077), "scale": Vector3(0.999907, 0.999907, 0.999907)},
	"DEF-palm.02.R": {"rot": Quaternion(0.001073, 0.000928, -0.000466, 0.999999), "pos": Vector3(-0.000051, -0.000186, 0.000077), "scale": Vector3(0.999907, 0.999907, 0.999907)},
	"DEF-palm.03.L": {"rot": Quaternion(0.001366, 0.000267, 0.002400, 0.999996), "pos": Vector3(-0.000000, -0.000199, 0.000116), "scale": Vector3(0.998906, 0.998906, 0.998906)},
	"DEF-palm.03.R": {"rot": Quaternion(0.001366, -0.000267, -0.002400, 0.999996), "pos": Vector3(0.000000, -0.000200, 0.000115), "scale": Vector3(0.998906, 0.998906, 0.998906)},
	"DEF-palm.04.L": {"rot": Quaternion(0.001855, 0.000626, 0.002912, 0.999994), "pos": Vector3(-0.000079, -0.000222, 0.000138), "scale": Vector3(0.998279, 0.998279, 0.998279)},
	"DEF-palm.04.R": {"rot": Quaternion(0.001855, -0.000626, -0.002912, 0.999994), "pos": Vector3(0.000079, -0.000222, 0.000138), "scale": Vector3(0.998278, 0.998278, 0.998278)},
	"DEF-pelvis.L": {"rot": Quaternion(-0.238885, 0.403356, 0.883311, -0.000000), "pos": Vector3(-0.019596, 0.080318, 0.115057), "scale": Vector3(1.061647, 1.061647, 1.061647)},
	"DEF-pelvis.R": {"rot": Quaternion(0.238885, 0.403355, 0.883311, 0.000000), "pos": Vector3(0.019324, 0.080203, 0.115183), "scale": Vector3(1.061647, 1.061647, 1.061647)},
	"DEF-shin.L": {"rot": Quaternion(-0.360662, 0.004025, -0.015355, 0.932561), "pos": Vector3(-0.006026, 0.135057, 0.131467), "scale": Vector3(1.000027, 1.000027, 1.000027)},
	"DEF-shin.L.001": {"rot": Quaternion(0.553708, -0.003974, -0.021857, 0.832414), "pos": Vector3(-0.000051, 0.265634, 0.000061), "scale": Vector3(1.016230, 1.016230, 1.016230)},
	"DEF-shin.R": {"rot": Quaternion(-0.360690, -0.004005, 0.015281, 0.932552), "pos": Vector3(0.005994, 0.135050, 0.131475), "scale": Vector3(1.000028, 1.000028, 1.000028)},
	"DEF-shin.R.001": {"rot": Quaternion(0.553723, 0.003956, 0.021761, 0.832407), "pos": Vector3(0.000049, 0.265635, 0.000060), "scale": Vector3(1.016228, 1.016228, 1.016228)},
	"DEF-shoulder.L": {"rot": Quaternion(0.119646, -0.165907, 0.966050, -0.157818), "pos": Vector3(-0.091930, -0.106342, 0.197722), "scale": Vector3(1.047688, 1.047688, 1.047688)},
	"DEF-shoulder.R": {"rot": Quaternion(-0.119646, -0.165907, 0.966050, 0.157819), "pos": Vector3(0.091930, -0.106342, 0.197722), "scale": Vector3(1.047688, 1.047688, 1.047688)},
	"DEF-spine": {"rot": Quaternion(0.000000, 0.902278, 0.431156, 0.000000), "pos": Vector3(-0.005190, -0.261245, 1.169903), "scale": Vector3(1.061647, 1.061647, 1.061647)},
	"DEF-spine.001": {"rot": Quaternion(-0.275328, 0.000000, 0.000000, 0.961350), "pos": Vector3(-0.005039, 0.256561, 0.276444), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine.002": {"rot": Quaternion(-0.038952, 0.000000, 0.000000, 0.999241), "pos": Vector3(0.000000, 0.140181, -0.003276), "scale": Vector3(1.011783, 1.011783, 1.011783)},
	"DEF-spine.003": {"rot": Quaternion(-0.056409, 0.000000, 0.000000, 0.998408), "pos": Vector3(-0.000000, 0.157695, -0.000625), "scale": Vector3(0.976076, 0.976076, 0.976076)},
	"DEF-spine.004": {"rot": Quaternion(0.255388, 0.000000, 0.000000, 0.966839), "pos": Vector3(0.000000, 0.103898, 0.003806), "scale": Vector3(1.020213, 1.020213, 1.020213)},
	"DEF-spine.005": {"rot": Quaternion(-0.026843, 0.000000, 0.000000, 0.999640), "pos": Vector3(0.000000, 0.080653, -0.000005), "scale": Vector3(0.999976, 0.999976, 0.999976)},
	"DEF-spine.006": {"rot": Quaternion(-0.054347, 0.000000, 0.000000, 0.998522), "pos": Vector3(0.000000, 0.098112, -0.001429), "scale": Vector3(1.000452, 1.000452, 1.000452)},
	"DEF-teeth.B": {"rot": Quaternion(0.000000, 0.000000, 1.000000, 0.000000), "pos": Vector3(0.000160, 0.495621, 0.204740), "scale": Vector3(1.068910, 1.068910, 1.068910)},
	"DEF-teeth.T": {"rot": Quaternion(0.000000, -0.000000, 1.000000, 0.000000), "pos": Vector3(0.000160, 0.506405, 0.206441), "scale": Vector3(1.068910, 1.068910, 1.068910)},
	"DEF-temple.L": {"rot": Quaternion(-0.008880, 0.054135, 0.994666, -0.087349), "pos": Vector3(-0.121713, 0.282026, -0.241522), "scale": Vector3(1.068910, 1.068910, 1.068910)},
	"DEF-temple.R": {"rot": Quaternion(0.008880, 0.054135, 0.994666, 0.087349), "pos": Vector3(0.122034, 0.282026, -0.241522), "scale": Vector3(1.068910, 1.068910, 1.068910)},
	"DEF-thigh.L": {"rot": Quaternion(0.006557, 0.547280, 0.834299, -0.066231), "pos": Vector3(0.081383, 0.185782, 0.294622), "scale": Vector3(0.973846, 0.973846, 0.973846)},
	"DEF-thigh.L.001": {"rot": Quaternion(-0.360662, 0.004025, -0.015355, 0.932561), "pos": Vector3(-0.000031, 0.195718, -0.000011), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thigh.R": {"rot": Quaternion(-0.006525, 0.547314, 0.834301, 0.065928), "pos": Vector3(-0.091460, 0.185782, 0.294622), "scale": Vector3(0.973846, 0.973846, 0.973846)},
	"DEF-thigh.R.001": {"rot": Quaternion(-0.360690, -0.004005, 0.015281, 0.932552), "pos": Vector3(0.000029, 0.195718, -0.000011), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.01.L": {"rot": Quaternion(-0.189621, 0.679787, 0.267337, 0.656098), "pos": Vector3(0.001004, -0.001186, 0.012940), "scale": Vector3(0.995834, 0.995834, 0.995834)},
	"DEF-thumb.01.R": {"rot": Quaternion(-0.189621, -0.679787, -0.267338, 0.656097), "pos": Vector3(-0.001003, -0.001186, 0.012940), "scale": Vector3(0.995834, 0.995834, 0.995834)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.053517, 0.018326, -0.049099, 0.997191), "pos": Vector3(-0.000005, 0.081105, -0.000649), "scale": Vector3(0.999137, 0.999137, 0.999137)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.053516, -0.018325, 0.049099, 0.997191), "pos": Vector3(0.000005, 0.081106, -0.000649), "scale": Vector3(0.999137, 0.999137, 0.999137)},
	"DEF-thumb.03.L": {"rot": Quaternion(-0.051866, -0.023175, -0.035128, 0.997767), "pos": Vector3(0.000022, 0.029420, 0.000085), "scale": Vector3(0.999909, 0.999909, 0.999909)},
	"DEF-thumb.03.R": {"rot": Quaternion(-0.051867, 0.023175, 0.035127, 0.997767), "pos": Vector3(-0.000023, 0.029419, 0.000085), "scale": Vector3(0.999910, 0.999910, 0.999910)},
	"DEF-toe.L": {"rot": Quaternion(-0.060026, -0.000000, -0.000000, 0.998197), "pos": Vector3(-0.000403, 0.169328, -0.001709), "scale": Vector3(1.054180, 1.054180, 1.054180)},
	"DEF-toe.R": {"rot": Quaternion(-0.060026, -0.000000, 0.000000, 0.998197), "pos": Vector3(0.000406, 0.169332, -0.001708), "scale": Vector3(1.054182, 1.054182, 1.054182)},
	"DEF-tongue": {"rot": Quaternion(0.000000, 0.823140, -0.567838, -0.000000), "pos": Vector3(0.000160, -0.323545, 0.245582), "scale": Vector3(1.068910, 1.068910, 1.068910)},
	"DEF-tongue.001": {"rot": Quaternion(-0.185162, 0.000000, -0.000000, 0.982708), "pos": Vector3(0.000000, 0.019861, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-tongue.002": {"rot": Quaternion(-0.360019, 0.000000, 0.000000, 0.932945), "pos": Vector3(-0.000000, 0.026375, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-upper_arm.L": {"rot": Quaternion(0.864209, 0.002379, 0.258660, -0.431547), "pos": Vector3(0.123967, 0.238971, -0.014469), "scale": Vector3(0.966994, 0.966994, 0.966994)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(0.162898, -0.085092, 0.141138, 0.972782), "pos": Vector3(-0.000027, 0.108890, -0.000304), "scale": Vector3(1.000070, 1.000070, 1.000070)},
	"DEF-upper_arm.R": {"rot": Quaternion(0.864208, -0.002380, -0.258660, -0.431549), "pos": Vector3(-0.123669, 0.238971, -0.014469), "scale": Vector3(0.966993, 0.966993, 0.966993)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(0.162898, 0.085092, -0.141139, 0.972781), "pos": Vector3(0.000027, 0.108890, -0.000303), "scale": Vector3(1.000071, 1.000071, 1.000071)},
	"breast.L.002": {"rot": Quaternion(0.141079, 0.035044, 0.121820, 0.981850), "pos": Vector3(-0.000865, 0.050405, -0.000005), "scale": Vector3(0.999959, 0.999959, 0.999959)},
	"breast.L.004": {"rot": Quaternion(-0.050979, -0.177020, 0.953083, -0.240204), "pos": Vector3(0.163430, -0.151873, 0.189517), "scale": Vector3(1.047894, 1.047894, 1.047894)},
	"breast.R.002": {"rot": Quaternion(0.141079, -0.035044, -0.121820, 0.981850), "pos": Vector3(0.000864, 0.050405, -0.000005), "scale": Vector3(0.999960, 0.999960, 0.999960)},
	"breast.R.004": {"rot": Quaternion(0.050980, -0.177020, 0.953083, 0.240204), "pos": Vector3(-0.163752, -0.151872, 0.189519), "scale": Vector3(1.047894, 1.047894, 1.047894)},
	"butt.l": {"rot": Quaternion(0.053963, 0.998525, -0.004380, 0.004006), "pos": Vector3(-0.173647, -0.175405, 0.082218), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"butt.r": {"rot": Quaternion(-0.054048, 0.998521, -0.004385, -0.003929), "pos": Vector3(0.173978, -0.175396, 0.082220), "scale": Vector3(1.033881, 1.033881, 1.033881)},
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
	"root": {"rot": Quaternion(-0.403329, -0.120708, -0.122189, 0.898791), "pos": Vector3(-0.071574, 3.097297, 0.319457), "scale": Vector3(1.134708, 1.024325, 1.022447)},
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
	return "titjob: ajoelhada, peça vertical entre os seios, duas mãos bombeando 0,5 Hz, fluido crescente no peito f148-244, saco sem contracao"
