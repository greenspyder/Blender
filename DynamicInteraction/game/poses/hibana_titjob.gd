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
	"DEF-ass.L": {"rot": Quaternion(0.619389, 0.028667, 0.022758, 0.784231), "pos": Vector3(-0.000178, 0.001147, -0.002609), "scale": Vector3(0.999625, 1.000143, 1.000242)},
	"DEF-ass.R": {"rot": Quaternion(0.619389, -0.028666, -0.022759, 0.784231), "pos": Vector3(0.000177, 0.001147, -0.002609), "scale": Vector3(0.999624, 1.000142, 1.000242)},
	"DEF-breast.L": {"rot": Quaternion(-0.131589, 0.003740, -0.002091, 0.991295), "pos": Vector3(0.000000, -0.000000, -0.000000), "scale": Vector3(1.000000, 0.999999, 0.999999)},
	"DEF-breast.R": {"rot": Quaternion(-0.131589, -0.003740, 0.002091, 0.991295), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 0.999999)},
	"DEF-brow.B.L": {"rot": Quaternion(0.027891, 0.447273, -0.522993, 0.725015), "pos": Vector3(0.069538, 0.085099, -0.039604), "scale": Vector3(0.806370, 0.906006, 1.396972)},
	"DEF-brow.B.L.001": {"rot": Quaternion(-0.250161, 0.135652, -0.033953, 0.958053), "pos": Vector3(-0.000490, 0.001305, -0.017319), "scale": Vector3(1.093371, 1.031914, 0.948162)},
	"DEF-brow.B.L.002": {"rot": Quaternion(-0.156948, -0.076869, -0.000730, 0.984611), "pos": Vector3(-0.001737, -0.002188, -0.017871), "scale": Vector3(1.030975, 0.906412, 1.084873)},
	"DEF-brow.B.L.003": {"rot": Quaternion(-0.432052, 0.329258, -0.045126, 0.838382), "pos": Vector3(-0.000728, -0.002228, -0.010672), "scale": Vector3(0.913268, 0.716874, 1.498147)},
	"DEF-brow.B.L.004": {"rot": Quaternion(-0.432628, 0.896692, -0.092175, 0.016717), "pos": Vector3(0.017727, 0.106125, -0.042813), "scale": Vector3(0.929288, 0.929553, 1.160089)},
	"DEF-brow.B.R": {"rot": Quaternion(0.027903, -0.447242, 0.523000, 0.725029), "pos": Vector3(-0.069570, 0.085096, -0.039673), "scale": Vector3(0.806422, 0.906557, 1.396084)},
	"DEF-brow.B.R.001": {"rot": Quaternion(-0.250190, -0.135780, 0.033990, 0.958026), "pos": Vector3(0.000502, 0.001309, -0.017319), "scale": Vector3(1.093083, 1.032028, 0.948520)},
	"DEF-brow.B.R.002": {"rot": Quaternion(-0.156952, 0.076912, 0.000714, 0.984607), "pos": Vector3(0.001748, -0.002189, -0.017869), "scale": Vector3(1.031147, 0.906420, 1.084624)},
	"DEF-brow.B.R.003": {"rot": Quaternion(-0.432062, -0.329247, 0.045137, 0.838380), "pos": Vector3(0.000735, -0.002229, -0.010672), "scale": Vector3(0.912769, 0.716994, 1.498782)},
	"DEF-brow.B.R.004": {"rot": Quaternion(0.432630, 0.896691, -0.092178, -0.016718), "pos": Vector3(-0.017724, 0.106123, -0.042818), "scale": Vector3(0.929186, 0.929583, 1.160174)},
	"DEF-brow.T.L": {"rot": Quaternion(-0.030999, -0.027938, 0.388571, 0.920473), "pos": Vector3(0.071519, 0.074678, -0.019148), "scale": Vector3(0.949677, 0.987741, 1.069020)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.624902, 0.194034, 0.357020, 0.666622), "pos": Vector3(0.074359, 0.075295, -0.058081), "scale": Vector3(0.942088, 0.993453, 1.070639)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.330395, 0.196322, -0.034739, 0.922546), "pos": Vector3(0.001739, -0.002224, -0.048793), "scale": Vector3(1.040565, 0.997054, 0.964756)},
	"DEF-brow.T.L.003": {"rot": Quaternion(0.793780, 0.547511, 0.236578, 0.119064), "pos": Vector3(0.017097, 0.118309, -0.056144), "scale": Vector3(0.970095, 0.977132, 1.060843)},
	"DEF-brow.T.R": {"rot": Quaternion(-0.031006, 0.027945, -0.388572, 0.920472), "pos": Vector3(-0.071530, 0.074675, -0.019220), "scale": Vector3(0.949624, 0.987654, 1.069176)},
	"DEF-brow.T.R.001": {"rot": Quaternion(0.624891, -0.194034, -0.357024, 0.666630), "pos": Vector3(-0.074410, 0.075292, -0.058156), "scale": Vector3(0.941837, 0.993886, 1.070454)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.330411, -0.196309, 0.034703, 0.922544), "pos": Vector3(-0.001752, -0.002189, -0.048794), "scale": Vector3(1.040678, 0.996267, 0.965492)},
	"DEF-brow.T.R.003": {"rot": Quaternion(0.793781, -0.547503, -0.236584, 0.119082), "pos": Vector3(-0.017142, 0.118309, -0.056161), "scale": Vector3(0.969953, 0.976457, 1.061735)},
	"DEF-cheek.B.L": {"rot": Quaternion(-0.570671, -0.351097, 0.284254, 0.685759), "pos": Vector3(0.020090, 0.109596, 0.030620), "scale": Vector3(0.968599, 1.008270, 1.027488)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.657836, 0.080144, -0.001423, 0.748883), "pos": Vector3(-0.001483, -0.002087, -0.061207), "scale": Vector3(1.033435, 0.960031, 1.009234)},
	"DEF-cheek.B.R": {"rot": Quaternion(-0.570668, 0.351098, -0.284259, 0.685758), "pos": Vector3(-0.020049, 0.109595, 0.030600), "scale": Vector3(0.968406, 1.008290, 1.027676)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.657834, -0.080136, 0.001445, 0.748886), "pos": Vector3(0.001489, -0.002039, -0.061209), "scale": Vector3(1.033549, 0.959864, 1.009283)},
	"DEF-cheek.T.L": {"rot": Quaternion(0.813624, -0.430323, 0.349889, 0.174399), "pos": Vector3(0.071519, 0.074678, -0.019148), "scale": Vector3(1.022548, 0.996929, 0.978933)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.367328, 0.500138, -0.008186, 0.784133), "pos": Vector3(0.000804, 0.000253, -0.041631), "scale": Vector3(1.024185, 0.998118, 0.976548)},
	"DEF-cheek.T.R": {"rot": Quaternion(0.813629, 0.430320, -0.349887, 0.174389), "pos": Vector3(-0.071530, 0.074675, -0.019220), "scale": Vector3(1.022052, 0.996871, 0.979554)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.367324, -0.500135, 0.008180, 0.784137), "pos": Vector3(-0.000802, 0.000263, -0.041632), "scale": Vector3(1.024325, 0.998048, 0.976471)},
	"DEF-chin": {"rot": Quaternion(-0.727649, -0.000001, 0.000002, 0.685950), "pos": Vector3(0.000047, 0.003528, -0.104858), "scale": Vector3(0.902713, 0.943822, 1.173240)},
	"DEF-chin.001": {"rot": Quaternion(-0.450503, 0.000030, -0.000003, 0.892775), "pos": Vector3(-0.000005, -0.000079, -0.013378), "scale": Vector3(1.101132, 0.889139, 1.046493)},
	"DEF-chin.L": {"rot": Quaternion(-0.529247, 0.295324, -0.007857, 0.795374), "pos": Vector3(-0.000490, -0.000638, -0.050030), "scale": Vector3(0.960637, 0.943537, 1.103192)},
	"DEF-chin.R": {"rot": Quaternion(-0.529247, -0.295320, 0.007870, 0.795375), "pos": Vector3(0.000517, -0.000630, -0.050030), "scale": Vector3(0.960360, 0.944009, 1.102983)},
	"DEF-ear.L": {"rot": Quaternion(0.000140, -0.000035, 0.000007, 1.000000), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(0.999999, 0.999986, 1.000015)},
	"DEF-ear.L.001": {"rot": Quaternion(-0.398895, -0.182713, 0.012049, 0.898528), "pos": Vector3(0.000380, 0.001341, -0.025677), "scale": Vector3(0.952909, 1.084833, 0.963008)},
	"DEF-ear.L.002": {"rot": Quaternion(0.876299, 0.372096, -0.010678, -0.305827), "pos": Vector3(0.005952, -0.010576, -0.035541), "scale": Vector3(0.990425, 0.991222, 1.017353)},
	"DEF-ear.L.003": {"rot": Quaternion(-0.530274, -0.185079, -0.013535, 0.827268), "pos": Vector3(-0.001057, 0.000193, -0.024148), "scale": Vector3(1.042918, 1.012857, 0.946899)},
	"DEF-ear.L.004": {"rot": Quaternion(0.660990, 0.264981, 0.013806, 0.701917), "pos": Vector3(0.006111, -0.015488, 0.000551), "scale": Vector3(0.982959, 1.003287, 1.015575)},
	"DEF-ear.R": {"rot": Quaternion(0.000147, 0.000041, -0.000008, 1.000000), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(0.999999, 0.999985, 1.000016)},
	"DEF-ear.R.001": {"rot": Quaternion(-0.398902, 0.182733, -0.012061, 0.898521), "pos": Vector3(-0.000404, 0.001336, -0.025679), "scale": Vector3(0.952392, 1.084804, 0.963549)},
	"DEF-ear.R.002": {"rot": Quaternion(0.876292, -0.372104, 0.010671, -0.305838), "pos": Vector3(-0.005986, -0.010583, -0.035549), "scale": Vector3(0.990207, 0.992028, 1.016833)},
	"DEF-ear.R.003": {"rot": Quaternion(-0.530298, 0.185068, 0.013526, 0.827255), "pos": Vector3(0.001069, 0.000184, -0.024148), "scale": Vector3(1.043325, 1.012416, 0.946936)},
	"DEF-ear.R.004": {"rot": Quaternion(0.661016, -0.264968, -0.013818, 0.701896), "pos": Vector3(-0.006112, -0.015488, 0.000540), "scale": Vector3(0.983438, 1.002754, 1.015579)},
	"DEF-eye.L": {"rot": Quaternion(0.001889, 0.000038, 0.000168, 0.999998), "pos": Vector3(0.000000, 0.000000, -0.000000), "scale": Vector3(0.999997, 1.000195, 0.999837)},
	"DEF-eye.R": {"rot": Quaternion(0.001891, -0.000059, -0.000167, 0.999998), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(0.999998, 1.000195, 0.999836)},
	"DEF-eye_iris.L": {"rot": Quaternion(0.000008, 0.000000, 0.000001, 1.000000), "pos": Vector3(0.000074, -0.001655, -0.035234), "scale": Vector3(1.000000, 1.000001, 0.999998)},
	"DEF-eye_iris.R": {"rot": Quaternion(0.000008, -0.000000, -0.000001, 1.000000), "pos": Vector3(-0.000109, -0.001656, -0.035235), "scale": Vector3(1.000000, 1.000001, 0.999999)},
	"DEF-eye_master.L": {"rot": Quaternion(-0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000000, -0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_master.R": {"rot": Quaternion(-0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.177074, 0.665542, 0.086293, 0.719897), "pos": Vector3(0.008179, 0.006901, -0.051602), "scale": Vector3(1.169876, 0.896740, 0.923657)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.170919, -0.586947, -0.094000, 0.785776), "pos": Vector3(0.005983, 0.004189, -0.052871), "scale": Vector3(0.990526, 0.950435, 1.093252)},
	"DEF-f_index.02.L": {"rot": Quaternion(-0.014662, 0.682451, -0.196281, 0.703931), "pos": Vector3(-0.006182, -0.004410, -0.037628), "scale": Vector3(1.081188, 0.972565, 0.934295)},
	"DEF-f_index.02.R": {"rot": Quaternion(-0.042492, -0.637400, 0.190850, 0.745313), "pos": Vector3(-0.004527, 0.000594, -0.038450), "scale": Vector3(0.993791, 1.042606, 0.947224)},
	"DEF-f_index.03.L": {"rot": Quaternion(-0.082709, 0.722754, 0.031183, 0.685429), "pos": Vector3(0.003693, -0.001481, -0.020892), "scale": Vector3(1.001326, 1.037848, 0.960617)},
	"DEF-f_index.03.R": {"rot": Quaternion(-0.084488, -0.648275, -0.034068, 0.755937), "pos": Vector3(0.001655, -0.001280, -0.021263), "scale": Vector3(0.981785, 0.979612, 1.036720)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.200501, 0.707649, 0.076404, 0.673197), "pos": Vector3(0.012604, 0.009800, -0.051692), "scale": Vector3(1.130978, 0.876004, 0.989021)},
	"DEF-f_middle.01.R": {"rot": Quaternion(0.175676, -0.653184, -0.083665, 0.731771), "pos": Vector3(0.004934, 0.002923, -0.053285), "scale": Vector3(1.020573, 0.960102, 1.052549)},
	"DEF-f_middle.02.L": {"rot": Quaternion(0.068523, 0.671527, -0.266442, 0.688015), "pos": Vector3(-0.008468, -0.004330, -0.044859), "scale": Vector3(1.078951, 1.047556, 0.854915)},
	"DEF-f_middle.02.R": {"rot": Quaternion(0.041258, -0.627626, 0.259344, 0.732887), "pos": Vector3(-0.005583, -0.000163, -0.045733), "scale": Vector3(1.003726, 1.052836, 0.928983)},
	"DEF-f_middle.03.L": {"rot": Quaternion(-0.022275, 0.721542, 0.025204, 0.691553), "pos": Vector3(0.002774, -0.000952, -0.018943), "scale": Vector3(0.992348, 1.026666, 0.982216)},
	"DEF-f_middle.03.R": {"rot": Quaternion(-0.029568, -0.642421, -0.026038, 0.765338), "pos": Vector3(0.001656, -0.000715, -0.019199), "scale": Vector3(0.966403, 0.992456, 1.038012)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(0.279287, 0.633449, 0.044538, 0.720248), "pos": Vector3(0.015223, 0.011199, -0.053631), "scale": Vector3(1.177135, 0.860139, 0.961111)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(0.273017, -0.647184, -0.026750, 0.711266), "pos": Vector3(0.004065, 0.003303, -0.054572), "scale": Vector3(1.015708, 0.977067, 1.042204)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(0.217056, 0.583309, -0.402093, 0.671535), "pos": Vector3(-0.003432, 0.000940, -0.033801), "scale": Vector3(0.987144, 1.100766, 0.896891)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(0.225979, -0.587971, 0.417086, 0.655182), "pos": Vector3(-0.003800, -0.001070, -0.033854), "scale": Vector3(0.994532, 1.033138, 0.960606)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(0.108230, 0.626666, -0.069804, 0.768573), "pos": Vector3(0.001584, 0.000508, -0.014990), "scale": Vector3(1.043664, 0.929820, 1.020033)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(0.120131, -0.620316, 0.072465, 0.771703), "pos": Vector3(0.001267, -0.000019, -0.015047), "scale": Vector3(0.960590, 1.035018, 0.999683)},
	"DEF-f_ring.01.L": {"rot": Quaternion(0.237748, 0.663130, 0.015188, 0.709580), "pos": Vector3(0.015616, 0.010636, -0.052884), "scale": Vector3(1.158969, 0.905742, 0.933214)},
	"DEF-f_ring.01.R": {"rot": Quaternion(0.236017, -0.667342, -0.004702, 0.706349), "pos": Vector3(0.004052, 0.003645, -0.054231), "scale": Vector3(1.027847, 0.959202, 1.047550)},
	"DEF-f_ring.02.L": {"rot": Quaternion(0.091947, 0.615585, -0.296937, 0.724175), "pos": Vector3(-0.006327, -0.001204, -0.045611), "scale": Vector3(0.998331, 1.110478, 0.873081)},
	"DEF-f_ring.02.R": {"rot": Quaternion(0.107195, -0.630742, 0.313733, 0.701602), "pos": Vector3(-0.005566, -0.000528, -0.045971), "scale": Vector3(0.993666, 1.046280, 0.945343)},
	"DEF-f_ring.03.L": {"rot": Quaternion(0.051769, 0.646007, 0.025464, 0.761148), "pos": Vector3(0.003001, -0.000890, -0.017892), "scale": Vector3(1.047730, 1.006037, 0.942893)},
	"DEF-f_ring.03.R": {"rot": Quaternion(0.050915, -0.631931, -0.016902, 0.773165), "pos": Vector3(0.001697, -0.000350, -0.018162), "scale": Vector3(0.957296, 1.008337, 1.031234)},
	"DEF-foot.L": {"rot": Quaternion(0.271732, 0.165547, 0.041521, 0.947118), "pos": Vector3(0.000540, -0.006226, -0.306570), "scale": Vector3(0.719668, 0.795309, 0.939732)},
	"DEF-foot.R": {"rot": Quaternion(0.271706, -0.165179, -0.041771, 0.947179), "pos": Vector3(-0.000543, -0.006224, -0.306571), "scale": Vector3(0.719538, 0.795336, 0.939975)},
	"DEF-forearm.L": {"rot": Quaternion(0.861134, -0.444433, 0.112052, -0.219938), "pos": Vector3(0.003334, 0.002034, -0.111886), "scale": Vector3(0.921537, 0.984926, 0.958592)},
	"DEF-forearm.L.001": {"rot": Quaternion(0.002413, -0.001423, 0.496978, 0.867759), "pos": Vector3(-0.000898, -0.022471, -0.113481), "scale": Vector3(1.008336, 1.017754, 0.998953)},
	"DEF-forearm.R": {"rot": Quaternion(0.793561, -0.558399, -0.141286, 0.196186), "pos": Vector3(0.003091, -0.001035, -0.111920), "scale": Vector3(0.859809, 1.099541, 0.937156)},
	"DEF-forearm.R.001": {"rot": Quaternion(-0.002418, 0.004178, 0.265779, 0.964022), "pos": Vector3(-0.005422, 0.023414, -0.113115), "scale": Vector3(0.991260, 1.034948, 0.998543)},
	"DEF-forehead.L": {"rot": Quaternion(0.705871, 0.705827, 0.029700, 0.051703), "pos": Vector3(0.019863, 0.118788, -0.080965), "scale": Vector3(1.119055, 1.078685, 0.828312)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.748960, 0.617487, 0.100268, 0.218440), "pos": Vector3(0.045957, 0.110068, -0.082103), "scale": Vector3(1.247570, 1.210735, 0.665464)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.935983, 0.347508, 0.056340, 0.000524), "pos": Vector3(0.076466, 0.077192, -0.078638), "scale": Vector3(1.082495, 1.144069, 0.809110)},
	"DEF-forehead.R": {"rot": Quaternion(0.705870, -0.705827, -0.029698, 0.051704), "pos": Vector3(-0.019933, 0.118787, -0.080985), "scale": Vector3(1.119055, 1.078431, 0.828495)},
	"DEF-forehead.R.001": {"rot": Quaternion(0.748962, -0.617479, -0.100277, 0.218448), "pos": Vector3(-0.046027, 0.110066, -0.082149), "scale": Vector3(1.247615, 1.209774, 0.665970)},
	"DEF-forehead.R.002": {"rot": Quaternion(0.935981, -0.347511, -0.056342, 0.000531), "pos": Vector3(-0.076536, 0.077189, -0.078715), "scale": Vector3(1.082305, 1.144033, 0.809273)},
	"DEF-hand.L": {"rot": Quaternion(0.137975, 0.644962, 0.491395, 0.568786), "pos": Vector3(-0.020219, -0.010719, -0.113471), "scale": Vector3(1.039385, 1.155258, 0.959449)},
	"DEF-hand.R": {"rot": Quaternion(0.831211, 0.160500, 0.239488, 0.475367), "pos": Vector3(0.007613, 0.024362, -0.112870), "scale": Vector3(0.816439, 1.406773, 0.827270)},
	"DEF-jaw": {"rot": Quaternion(-0.420598, 0.000000, 0.000001, 0.907247), "pos": Vector3(0.000043, 0.031006, -0.081879), "scale": Vector3(0.955832, 1.059988, 0.986725)},
	"DEF-jaw.L": {"rot": Quaternion(0.288568, 0.156079, 0.052724, 0.943180), "pos": Vector3(0.076628, 0.000236, -0.000311), "scale": Vector3(0.938105, 1.018793, 1.046479)},
	"DEF-jaw.L.001": {"rot": Quaternion(-0.284411, 0.166412, -0.007133, 0.944122), "pos": Vector3(0.000766, 0.000262, -0.039494), "scale": Vector3(1.029123, 0.982256, 0.989132)},
	"DEF-jaw.R": {"rot": Quaternion(0.288567, -0.156084, -0.052725, 0.943179), "pos": Vector3(-0.076628, 0.000197, -0.000243), "scale": Vector3(0.937504, 1.018792, 1.047096)},
	"DEF-jaw.R.001": {"rot": Quaternion(-0.284406, -0.166439, 0.007129, 0.944119), "pos": Vector3(-0.000732, 0.000261, -0.039494), "scale": Vector3(1.028662, 0.982297, 0.989593)},
	"DEF-jaw_master": {"rot": Quaternion(-0.000001, 0.000000, -0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.L": {"rot": Quaternion(0.059178, 0.767590, 0.582161, 0.261519), "pos": Vector3(0.020149, -0.003848, -0.039301), "scale": Vector3(0.784808, 0.726647, 1.752583)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.188535, -0.231889, 0.014605, 0.954185), "pos": Vector3(0.000054, 0.001171, -0.010106), "scale": Vector3(1.100972, 1.136848, 1.060553)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.224664, -0.466635, -0.053913, 0.853740), "pos": Vector3(0.003192, 0.002744, -0.012618), "scale": Vector3(0.837792, 0.906204, 1.348395)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.121405, -0.258850, 0.057016, 0.956560), "pos": Vector3(-0.001667, -0.001596, -0.015347), "scale": Vector3(0.795538, 0.929935, 1.231959)},
	"DEF-lid.B.R": {"rot": Quaternion(-0.059191, 0.767600, 0.582152, -0.261507), "pos": Vector3(-0.020156, -0.003870, -0.039303), "scale": Vector3(0.785295, 0.726785, 1.751101)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.188524, 0.231816, -0.014619, 0.954204), "pos": Vector3(-0.000041, 0.001168, -0.010106), "scale": Vector3(1.101200, 1.136788, 1.060207)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.224555, 0.466615, 0.053884, 0.853781), "pos": Vector3(-0.003189, 0.002746, -0.012618), "scale": Vector3(0.837774, 0.905803, 1.348836)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.121492, 0.258877, -0.056954, 0.956545), "pos": Vector3(0.001670, -0.001584, -0.015347), "scale": Vector3(0.795629, 0.929702, 1.232356)},
	"DEF-lid.T.L": {"rot": Quaternion(0.301230, -0.265000, -0.602335, 0.690092), "pos": Vector3(-0.024160, 0.001968, -0.032202), "scale": Vector3(1.287583, 1.297789, 0.598599)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.169597, -0.339110, -0.040231, 0.924458), "pos": Vector3(-0.000149, 0.000070, -0.011893), "scale": Vector3(1.138001, 0.842613, 1.517018)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.154458, 0.253003, 0.079100, 0.951775), "pos": Vector3(-0.007799, -0.005110, -0.016389), "scale": Vector3(0.832192, 1.186053, 0.999968)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.253787, 0.075326, 0.058110, 0.962570), "pos": Vector3(-0.003705, -0.001845, -0.011187), "scale": Vector3(1.337441, 1.422116, 0.528014)},
	"DEF-lid.T.R": {"rot": Quaternion(0.301245, 0.264997, 0.602341, 0.690082), "pos": Vector3(0.024159, 0.001991, -0.032201), "scale": Vector3(1.287934, 1.297562, 0.598554)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.169618, 0.339112, 0.040251, 0.924452), "pos": Vector3(0.000144, 0.000069, -0.011892), "scale": Vector3(1.136911, 0.842767, 1.518036)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.154476, -0.253230, -0.079015, 0.951719), "pos": Vector3(0.007808, -0.005112, -0.016390), "scale": Vector3(0.832214, 1.186123, 0.999990)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.253779, -0.075323, -0.058114, 0.962572), "pos": Vector3(0.003702, -0.001847, -0.011187), "scale": Vector3(1.337654, 1.422435, 0.527754)},
	"DEF-lip.B.L": {"rot": Quaternion(0.751183, -0.292416, -0.530710, 0.261848), "pos": Vector3(0.000014, -0.035182, -0.086957), "scale": Vector3(1.009899, 1.078894, 0.917671)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.085018, 0.159811, -0.029694, 0.983031), "pos": Vector3(-0.000050, 0.000134, -0.011080), "scale": Vector3(1.013089, 1.004825, 0.982741)},
	"DEF-lip.B.R": {"rot": Quaternion(0.751186, 0.292414, 0.530704, 0.261852), "pos": Vector3(0.000014, -0.035182, -0.086957), "scale": Vector3(1.009792, 1.078794, 0.917869)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.085012, -0.159801, 0.029701, 0.983033), "pos": Vector3(0.000052, 0.000136, -0.011079), "scale": Vector3(1.012981, 1.004765, 0.982880)},
	"DEF-lip.T.L": {"rot": Quaternion(0.703312, -0.236805, -0.504475, 0.441340), "pos": Vector3(0.000013, -0.045161, -0.080648), "scale": Vector3(1.010351, 1.078968, 0.917310)},
	"DEF-lip.T.L.001": {"rot": Quaternion(0.001547, 0.194883, 0.081569, 0.977428), "pos": Vector3(-0.000085, -0.000134, -0.011877), "scale": Vector3(1.014311, 1.005258, 0.981623)},
	"DEF-lip.T.R": {"rot": Quaternion(0.703316, 0.236807, 0.504469, 0.441340), "pos": Vector3(0.000013, -0.045161, -0.080648), "scale": Vector3(1.010254, 1.079048, 0.917322)},
	"DEF-lip.T.R.001": {"rot": Quaternion(0.001529, -0.194877, -0.081560, 0.977429), "pos": Vector3(0.000086, -0.000130, -0.011877), "scale": Vector3(1.014289, 1.005190, 0.981701)},
	"DEF-nose": {"rot": Quaternion(0.986627, -0.000003, -0.000002, 0.162996), "pos": Vector3(-0.000007, 0.114192, -0.025918), "scale": Vector3(0.948891, 1.086603, 0.966369)},
	"DEF-nose.001": {"rot": Quaternion(-0.176984, -0.000006, -0.000009, 0.984214), "pos": Vector3(0.000008, 0.000431, -0.015710), "scale": Vector3(1.073866, 1.059166, 0.879498)},
	"DEF-nose.002": {"rot": Quaternion(-0.000001, 0.867100, 0.498134, -0.000006), "pos": Vector3(0.000005, 0.011664, -0.019443), "scale": Vector3(0.936939, 1.020463, 1.043334)},
	"DEF-nose.003": {"rot": Quaternion(0.247354, -0.000021, 0.000022, 0.968925), "pos": Vector3(0.000005, 0.000455, -0.011146), "scale": Vector3(1.077452, 0.983033, 0.941160)},
	"DEF-nose.004": {"rot": Quaternion(0.953915, -0.000006, -0.000002, 0.300078), "pos": Vector3(0.000014, 0.116677, 0.016846), "scale": Vector3(0.805445, 0.923005, 1.344283)},
	"DEF-nose.L": {"rot": Quaternion(-0.128165, -0.070495, 0.173969, 0.973827), "pos": Vector3(0.014637, -0.012041, -0.028593), "scale": Vector3(1.004300, 1.026256, 1.171572)},
	"DEF-nose.L.001": {"rot": Quaternion(0.203076, -0.278055, 0.095164, 0.934018), "pos": Vector3(-0.011678, -0.000607, -0.000008), "scale": Vector3(0.970729, 0.995925, 1.035526)},
	"DEF-nose.R": {"rot": Quaternion(-0.126374, 0.072688, -0.173967, 0.973900), "pos": Vector3(-0.014866, -0.011752, -0.028593), "scale": Vector3(1.004271, 1.026289, 1.170261)},
	"DEF-nose.R.001": {"rot": Quaternion(0.203082, 0.278055, -0.095168, 0.934016), "pos": Vector3(0.011678, -0.000603, -0.000006), "scale": Vector3(0.970570, 0.996123, 1.035483)},
	"DEF-palm.01.L": {"rot": Quaternion(0.001945, 0.006254, 0.000531, 0.999978), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(0.996867, 0.999782, 1.003743)},
	"DEF-palm.01.R": {"rot": Quaternion(-0.009895, -0.000403, 0.007000, 0.999926), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.002365, 0.994285, 1.004648)},
	"DEF-palm.02.L": {"rot": Quaternion(0.000996, -0.010602, -0.008230, 0.999909), "pos": Vector3(-0.000000, 0.000000, 0.000000), "scale": Vector3(1.009107, 0.997579, 0.994926)},
	"DEF-palm.02.R": {"rot": Quaternion(0.000831, -0.000550, 0.000528, 0.999999), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000215, 1.000286, 0.999511)},
	"DEF-palm.03.L": {"rot": Quaternion(-0.000338, -0.018120, -0.007520, 0.999807), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.013669, 0.998236, 0.991501)},
	"DEF-palm.03.R": {"rot": Quaternion(0.015801, -0.000394, -0.003971, 0.999867), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(0.999415, 1.009657, 0.993168)},
	"DEF-palm.04.L": {"rot": Quaternion(-0.000267, -0.031636, -0.009106, 0.999458), "pos": Vector3(0.000000, 0.000000, -0.000000), "scale": Vector3(1.023405, 0.998701, 0.987235)},
	"DEF-palm.04.R": {"rot": Quaternion(0.025977, -0.002275, -0.004280, 0.999651), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(0.999797, 1.015680, 0.990425)},
	"DEF-pelvis.L": {"rot": Quaternion(0.000000, -0.000000, -0.000000, 1.000000), "pos": Vector3(0.000000, -0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-pelvis.R": {"rot": Quaternion(-0.000000, -0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shin.L": {"rot": Quaternion(-0.715323, -0.032147, 0.040733, 0.696864), "pos": Vector3(-0.003550, 0.000149, -0.227791), "scale": Vector3(1.043458, 1.639549, 0.578728)},
	"DEF-shin.L.001": {"rot": Quaternion(0.008225, 0.000631, 0.048103, 0.998808), "pos": Vector3(0.000561, -0.001434, -0.306612), "scale": Vector3(1.044637, 1.050143, 0.999919)},
	"DEF-shin.R": {"rot": Quaternion(-0.715328, 0.032063, -0.040690, 0.696866), "pos": Vector3(0.003555, 0.000150, -0.227792), "scale": Vector3(1.043455, 1.639551, 0.578729)},
	"DEF-shin.R.001": {"rot": Quaternion(0.008224, -0.000633, -0.047947, 0.998816), "pos": Vector3(-0.000561, -0.001434, -0.306612), "scale": Vector3(1.044646, 1.050136, 0.999918)},
	"DEF-shoulder.L": {"rot": Quaternion(-0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shoulder.R": {"rot": Quaternion(-0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine": {"rot": Quaternion(0.942880, 0.000000, 0.000000, -0.333134), "pos": Vector3(0.000000, 0.069315, 0.994127), "scale": Vector3(1.019817, 0.936781, 0.936781)},
	"DEF-spine.001": {"rot": Quaternion(-0.191234, -0.000128, 0.000028, 0.981545), "pos": Vector3(0.000000, -0.000000, -0.151457), "scale": Vector3(0.987915, 0.778057, 1.062432)},
	"DEF-spine.002": {"rot": Quaternion(-0.288811, 0.008774, 0.004240, 0.957337), "pos": Vector3(-0.001541, -0.000001, -0.094839), "scale": Vector3(0.620148, 0.691623, 1.335318)},
	"DEF-spine.003": {"rot": Quaternion(-0.174337, 0.002333, -0.000065, 0.984683), "pos": Vector3(-0.003386, -0.090912, -0.102848), "scale": Vector3(2.914875, 2.848609, 1.490505)},
	"DEF-spine.004": {"rot": Quaternion(0.240656, 0.000283, 0.000188, 0.970610), "pos": Vector3(-0.000044, -0.019385, -0.104423), "scale": Vector3(1.024868, 1.436340, 0.516717)},
	"DEF-spine.005": {"rot": Quaternion(0.068330, -0.001202, -0.000087, 0.997662), "pos": Vector3(-0.000070, -0.005517, -0.078620), "scale": Vector3(0.762168, 0.797506, 1.354595)},
	"DEF-spine.006": {"rot": Quaternion(-0.002471, 0.000782, -0.000062, 0.999997), "pos": Vector3(-0.000402, -0.036357, -0.083686), "scale": Vector3(1.948761, 1.922569, 1.789216)},
	"DEF-teeth.B": {"rot": Quaternion(0.000167, -0.000000, 0.000005, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000003, 0.999997)},
	"DEF-teeth.T": {"rot": Quaternion(0.000002, -0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-temple.L": {"rot": Quaternion(0.993757, 0.008535, 0.096804, -0.054794), "pos": Vector3(0.084289, 0.044597, -0.048929), "scale": Vector3(0.965263, 1.059287, 0.978501)},
	"DEF-temple.R": {"rot": Quaternion(0.993758, -0.008534, -0.096801, -0.054790), "pos": Vector3(-0.084333, 0.044593, -0.049014), "scale": Vector3(0.964885, 1.059294, 0.978844)},
	"DEF-thigh.L": {"rot": Quaternion(0.957225, -0.010692, -0.108701, 0.267937), "pos": Vector3(0.067262, 0.019698, -0.065569), "scale": Vector3(1.103608, 1.196137, 0.883805)},
	"DEF-thigh.L.001": {"rot": Quaternion(0.000026, -0.001985, 0.040339, 0.999184), "pos": Vector3(-0.003227, -0.000110, -0.227793), "scale": Vector3(1.163067, 1.164122, 0.999944)},
	"DEF-thigh.R": {"rot": Quaternion(0.957217, 0.010715, 0.108835, 0.267911), "pos": Vector3(-0.067263, 0.019698, -0.065567), "scale": Vector3(1.103619, 1.196136, 0.883797)},
	"DEF-thigh.R.001": {"rot": Quaternion(0.000026, 0.001988, -0.040293, 0.999186), "pos": Vector3(0.003230, -0.000111, -0.227793), "scale": Vector3(1.163067, 1.164122, 0.999942)},
	"DEF-thumb.01.L": {"rot": Quaternion(-0.465703, 0.467995, -0.515330, 0.546385), "pos": Vector3(0.002955, 0.010405, -0.000383), "scale": Vector3(0.969937, 1.075960, 0.925671)},
	"DEF-thumb.01.R": {"rot": Quaternion(-0.451574, -0.466524, 0.512456, 0.561983), "pos": Vector3(-0.000799, 0.010541, 0.001086), "scale": Vector3(1.000514, 0.984281, 1.008519)},
	"DEF-thumb.02.L": {"rot": Quaternion(-0.592346, -0.071407, -0.076001, 0.798906), "pos": Vector3(0.010624, -0.010431, -0.062912), "scale": Vector3(0.929264, 0.967001, 1.189021)},
	"DEF-thumb.02.R": {"rot": Quaternion(-0.597204, 0.077117, 0.078897, 0.794466), "pos": Vector3(0.003213, 0.006491, -0.064642), "scale": Vector3(1.030297, 1.044972, 1.007613)},
	"DEF-thumb.03.L": {"rot": Quaternion(-0.776813, -0.138843, -0.019834, 0.613915), "pos": Vector3(0.004895, 0.005788, -0.022773), "scale": Vector3(0.979940, 0.917678, 1.047360)},
	"DEF-thumb.03.R": {"rot": Quaternion(-0.789287, 0.125304, 0.001197, 0.601101), "pos": Vector3(-0.001732, -0.001490, -0.023449), "scale": Vector3(0.950069, 1.015683, 0.976209)},
	"DEF-toe.L": {"rot": Quaternion(-0.000014, 0.982282, -0.187407, 0.000053), "pos": Vector3(0.010199, -0.016238, -0.110219), "scale": Vector3(0.996012, 0.867455, 1.238488)},
	"DEF-toe.R": {"rot": Quaternion(-0.000006, 0.982283, -0.187406, 0.000052), "pos": Vector3(-0.010175, -0.016241, -0.110222), "scale": Vector3(0.996076, 0.867366, 1.238632)},
	"DEF-tongue": {"rot": Quaternion(0.927472, 0.000003, -0.000001, 0.373894), "pos": Vector3(0.000027, -0.024727, -0.075996), "scale": Vector3(1.000000, 1.021170, 0.978427)},
	"DEF-tongue.001": {"rot": Quaternion(-0.191246, -0.000001, 0.000005, 0.981542), "pos": Vector3(-0.000002, -0.000069, -0.014197), "scale": Vector3(0.999999, 1.000613, 0.999442)},
	"DEF-tongue.002": {"rot": Quaternion(-0.364295, -0.000000, -0.000002, 0.931284), "pos": Vector3(0.000001, 0.000137, -0.018854), "scale": Vector3(0.999999, 1.001054, 0.999351)},
	"DEF-upper_arm.L": {"rot": Quaternion(-0.111717, -0.567820, -0.405120, 0.707798), "pos": Vector3(-0.059522, -0.233878, 0.052499), "scale": Vector3(0.944266, 1.036594, 0.731217)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(-0.003603, 0.010847, -0.161495, 0.986807), "pos": Vector3(0.005203, 0.000583, -0.111745), "scale": Vector3(1.221502, 1.206992, 0.998926)},
	"DEF-upper_arm.R": {"rot": Quaternion(0.310207, 0.729843, 0.121203, 0.597002), "pos": Vector3(0.080479, -0.246692, 0.033091), "scale": Vector3(0.970719, 1.014475, 0.728916)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(0.000250, 0.008801, -0.055466, 0.998422), "pos": Vector3(0.004563, -0.000245, -0.111814), "scale": Vector3(1.212728, 1.214842, 0.999282)},
	"MCH-eye.L": {"rot": Quaternion(-0.682729, 0.040029, 0.011710, 0.729481), "pos": Vector3(-0.001739, -0.001422, 0.036337), "scale": Vector3(0.999462, 1.040913, 0.960137)},
	"MCH-eye.R": {"rot": Quaternion(-0.682733, -0.039873, -0.011742, 0.729485), "pos": Vector3(0.001740, -0.001418, 0.036337), "scale": Vector3(0.999550, 1.040910, 0.960068)},
	"MCH-jaw_master_bottom": {"rot": Quaternion(0.958283, -0.000005, -0.000003, 0.285821), "pos": Vector3(-0.000002, 0.037768, -0.008536), "scale": Vector3(1.000000, 1.047552, 0.950071)},
	"MCH-jaw_master_top": {"rot": Quaternion(0.958283, -0.000005, -0.000003, 0.285822), "pos": Vector3(-0.000002, 0.037768, -0.008536), "scale": Vector3(1.000000, 1.047552, 0.950071)},
	"MCH-spine": {"rot": Quaternion(-0.785633, 0.000000, 0.000000, 0.618692), "pos": Vector3(0.000000, 0.001275, 0.102474), "scale": Vector3(1.061784, 1.035928, 1.035928)},
	"MCH-spine.001": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.138721, 0.067300), "scale": Vector3(1.061784, 1.035928, 1.035928)},
	"MCH-spine.002": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000085, 0.146894, 0.065244), "scale": Vector3(1.144905, 1.070670, 1.070670)},
	"MCH-spine.003": {"rot": Quaternion(-0.641567, 0.000000, 0.000000, 0.767067), "pos": Vector3(0.000086, -0.002846, -0.111285), "scale": Vector3(1.144904, 1.070669, 1.070669)},
	"MCH-thigh_tweak.L": {"rot": Quaternion(0.976331, -0.013401, -0.088745, 0.196781), "pos": Vector3(0.072696, 0.018139, -0.068638), "scale": Vector3(0.918906, 0.997349, 0.994961)},
	"MCH-thigh_tweak.R": {"rot": Quaternion(0.976322, 0.013441, 0.088901, 0.196751), "pos": Vector3(-0.072696, 0.018138, -0.068638), "scale": Vector3(0.918915, 0.997350, 0.994952)},
	"MCH-torso.parent": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 1.119723, -0.006307), "scale": Vector3(0.872929, 0.872929, 0.872929)},
	"ORG-breast.L": {"rot": Quaternion(0.019341, 0.851894, -0.523355, 0.001434), "pos": Vector3(0.100342, -0.013597, -0.051082), "scale": Vector3(1.445898, 1.424754, 1.583024)},
	"ORG-breast.R": {"rot": Quaternion(-0.019341, 0.851894, -0.523355, -0.001434), "pos": Vector3(-0.100341, -0.013597, -0.051082), "scale": Vector3(1.445898, 1.424753, 1.583024)},
	"ORG-ear.L": {"rot": Quaternion(0.013287, -0.073398, 0.098685, 0.992319), "pos": Vector3(0.073719, 0.029837, 0.007734), "scale": Vector3(0.997089, 0.998718, 1.004179)},
	"ORG-ear.R": {"rot": Quaternion(0.013283, 0.073392, -0.098684, 0.992320), "pos": Vector3(-0.073708, 0.029834, 0.007660), "scale": Vector3(0.996794, 0.998729, 1.004460)},
	"ORG-eye.L": {"rot": Quaternion(-0.000002, -0.000022, 0.000147, 1.000000), "pos": Vector3(-0.000016, -0.001930, 0.036325), "scale": Vector3(0.999999, 1.000001, 1.000000)},
	"ORG-eye.R": {"rot": Quaternion(-0.000002, 0.000025, -0.000195, 1.000000), "pos": Vector3(0.000016, -0.001927, 0.036325), "scale": Vector3(0.999999, 1.000002, 1.000000)},
	"ORG-face": {"rot": Quaternion(-0.020847, -0.000010, 0.000002, 0.999783), "pos": Vector3(-0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.004583, 0.995407)},
	"ORG-jaw_master": {"rot": Quaternion(-0.001039, 0.000011, -0.000006, 0.999999), "pos": Vector3(-0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000049, 0.999960)},
	"ORG-nose_master": {"rot": Quaternion(0.000001, 0.707145, -0.707068, 0.000001), "pos": Vector3(0.000013, 0.110686, 0.014265), "scale": Vector3(1.000000, 1.000038, 0.999963)},
	"ORG-palm.01.L": {"rot": Quaternion(0.010671, 0.065710, -0.743484, 0.665432), "pos": Vector3(0.002147, 0.013685, -0.019405), "scale": Vector3(0.977988, 0.986211, 1.035832)},
	"ORG-palm.01.R": {"rot": Quaternion(-0.008757, -0.081590, 0.727393, 0.681297), "pos": Vector3(0.005622, 0.008593, -0.017122), "scale": Vector3(1.040703, 0.931308, 1.030839)},
	"ORG-palm.02.L": {"rot": Quaternion(0.005449, -0.050688, -0.746888, 0.662993), "pos": Vector3(-0.004528, 0.003317, -0.017628), "scale": Vector3(1.071351, 0.946346, 0.979914)},
	"ORG-palm.02.R": {"rot": Quaternion(-0.022705, 0.036744, 0.734932, 0.676764), "pos": Vector3(0.011892, -0.002561, -0.019676), "scale": Vector3(1.011776, 1.001293, 0.993877)},
	"ORG-palm.03.L": {"rot": Quaternion(0.006767, -0.136043, -0.701861, 0.699169), "pos": Vector3(-0.008661, -0.007378, -0.013023), "scale": Vector3(1.096061, 0.956732, 0.942295)},
	"ORG-palm.03.R": {"rot": Quaternion(-0.026289, 0.117868, 0.691450, 0.712259), "pos": Vector3(0.014393, -0.013037, -0.018568), "scale": Vector3(0.973197, 1.084557, 0.944475)},
	"ORG-palm.04.L": {"rot": Quaternion(0.027833, -0.191824, -0.710756, 0.676206), "pos": Vector3(-0.003083, -0.019820, -0.017509), "scale": Vector3(0.851831, 0.881741, 1.223858)},
	"ORG-palm.04.R": {"rot": Quaternion(-0.016834, 0.208413, 0.706131, 0.676505), "pos": Vector3(0.014965, -0.021602, -0.016711), "scale": Vector3(0.972738, 1.132771, 0.887401)},
	"ORG-pelvis.L": {"rot": Quaternion(-0.126373, -0.250025, 0.928049, 0.245444), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-pelvis.R": {"rot": Quaternion(0.126373, -0.250025, 0.928049, -0.245444), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-shoulder.L": {"rot": Quaternion(-0.424921, -0.565192, 0.424921, 0.565192), "pos": Vector3(0.021919, 0.006891, -0.112078), "scale": Vector3(0.999999, 0.999999, 1.000000)},
	"ORG-shoulder.R": {"rot": Quaternion(-0.424921, 0.565192, -0.424921, 0.565192), "pos": Vector3(-0.021918, 0.006891, -0.112078), "scale": Vector3(0.999999, 0.999999, 1.000000)},
	"ORG-spine": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-spine.003": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-spine.004": {"rot": Quaternion(0.155241, 0.000504, 0.000116, 0.987876), "pos": Vector3(0.000049, -0.010709, -0.107223), "scale": Vector3(1.028529, 1.175951, 0.684335)},
	"ORG-spine.005": {"rot": Quaternion(-0.046072, -0.000557, -0.000058, 0.998938), "pos": Vector3(0.000007, -0.000000, -0.080101), "scale": Vector3(0.762158, 0.767008, 1.338712)},
	"ORG-spine.006": {"rot": Quaternion(0.086511, 0.000125, -0.000009, 0.996251), "pos": Vector3(-0.000066, 0.006834, -0.086291), "scale": Vector3(1.948765, 1.788845, 1.868978)},
	"ORG-teeth.B": {"rot": Quaternion(0.879947, 0.000002, -0.000001, 0.475071), "pos": Vector3(0.000029, -0.029643, -0.082750), "scale": Vector3(1.000000, 1.019398, 0.980218)},
	"ORG-teeth.T": {"rot": Quaternion(-0.707068, -0.000001, -0.000001, 0.707145), "pos": Vector3(0.000017, 0.111591, 0.022259), "scale": Vector3(1.000000, 1.000038, 0.999962)},
	"breast.L.002": {"rot": Quaternion(0.112380, 0.033062, -0.134354, 0.983985), "pos": Vector3(-0.000000, 0.000000, -0.059654), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.L.004": {"rot": Quaternion(-0.109208, 0.193232, 0.036474, 0.974374), "pos": Vector3(0.000000, -0.000000, -0.131120), "scale": Vector3(0.996380, 1.080358, 1.002349)},
	"breast.R.002": {"rot": Quaternion(0.112380, -0.033062, 0.134354, 0.983985), "pos": Vector3(-0.000000, -0.000000, -0.059653), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.R.004": {"rot": Quaternion(-0.109208, -0.193232, -0.036474, 0.974374), "pos": Vector3(0.000000, -0.000000, -0.131120), "scale": Vector3(0.996379, 1.080357, 1.002349)},
	"eye_master.L": {"rot": Quaternion(-0.021742, 0.706747, -0.706659, 0.025858), "pos": Vector3(0.029238, 0.106913, -0.065192), "scale": Vector3(0.538015, 0.591527, 0.591484)},
	"eye_master.R": {"rot": Quaternion(0.021744, 0.706747, -0.706659, -0.025857), "pos": Vector3(-0.029293, 0.106912, -0.065221), "scale": Vector3(0.538008, 0.591534, 0.591484)},
	"jaw_master": {"rot": Quaternion(0.958283, -0.000005, -0.000003, 0.285821), "pos": Vector3(-0.000002, 0.037768, -0.008536), "scale": Vector3(1.000000, 1.047552, 0.950071)},
	"spine_fk": {"rot": Quaternion(0.902278, 0.000000, 0.000000, 0.431156), "pos": Vector3(0.000000, 0.010361, -0.012833), "scale": Vector3(1.036266, 0.999999, 1.000000)},
	"spine_fk.001": {"rot": Quaternion(0.785633, 0.000000, 0.000000, 0.618692), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"spine_fk.002": {"rot": Quaternion(0.641567, 0.000000, 0.000000, 0.767067), "pos": Vector3(0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000001, 1.000001)},
	"spine_fk.003": {"rot": Quaternion(0.579213, 0.000000, 0.000000, 0.815176), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000001, 1.000001)},
	"thigh_tweak.L": {"rot": Quaternion(0.000000, 0.000691, -0.000070, 1.000000), "pos": Vector3(-0.006483, -0.000299, -0.002420), "scale": Vector3(1.131086, 1.131112, 1.000026)},
	"thigh_tweak.R": {"rot": Quaternion(0.000000, -0.000692, 0.000070, 1.000000), "pos": Vector3(0.006483, -0.000300, -0.002421), "scale": Vector3(1.131087, 1.131112, 1.000026)},
	"torso": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"tweak_spine": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.151457), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"tweak_spine.003": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
}


## RE-DERIVADO sem shear (2026-12-12, frente corpo-dele): rotacoes globais ja
## eram as do Blender (polar p50 0,0 deg) e origens = Blender+translacao
## (+levantamentos deliberados); a doenca era so a anisotropia da base global
## (sv p50 1.22, shear p90 0.45). Base global alvo =
## magnitude_geometrica * polar(base antiga): sv -> 1,000, shear -> 0, origens
## e volume preservados, escala local uniforme. Ver
## scratch/corpo-dele-reconstrucao/CORPO_DELE_CLEAN_REPORT.md.
## TITJOB: DEF-spine -> base da peca (0 mm); ombros re-posados
## (colapsados 0,047 m tambem no source -> 0,266 m), bracos IK comprimentos
## rest (0,265/0,218) maos na cintura dela (+-0,27/1,17/0,02), claviculas
## abertas; bolas afastadas da base (0 -> 45 mm) no PENIS_BASE_POSE.
const MALE_BASE_POSE := {
	"DEF-breast.L": {"rot": Quaternion(-0.007885, 0.000000, 0.999969, 0.000000), "pos": Vector3(0.163430, -0.004623, 0.189517), "scale": Vector3(1.047689, 1.047689, 1.047689)},
	"DEF-breast.R": {"rot": Quaternion(0.007885, -0.000000, 0.999969, 0.000000), "pos": Vector3(-0.163752, -0.004623, 0.189519), "scale": Vector3(1.047689, 1.047689, 1.047689)},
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
	"DEF-f_index.01.L": {"rot": Quaternion(0.127931, -0.013140, -0.046303, 0.990614), "pos": Vector3(0.000188, 0.064570, 0.000083), "scale": Vector3(0.999857, 0.999857, 0.999857)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.127931, 0.013139, 0.046302, 0.990614), "pos": Vector3(-0.000188, 0.064570, 0.000083), "scale": Vector3(0.999857, 0.999857, 0.999857)},
	"DEF-f_index.02.L": {"rot": Quaternion(-0.096215, 0.004237, -0.012247, 0.995276), "pos": Vector3(-0.000113, 0.048038, 0.000029), "scale": Vector3(0.999832, 0.999832, 0.999832)},
	"DEF-f_index.02.R": {"rot": Quaternion(-0.096215, -0.004237, 0.012247, 0.995276), "pos": Vector3(0.000113, 0.048039, 0.000029), "scale": Vector3(0.999832, 0.999832, 0.999832)},
	"DEF-f_index.03.L": {"rot": Quaternion(0.023367, 0.007785, 0.007203, 0.999671), "pos": Vector3(0.000052, 0.026565, -0.000023), "scale": Vector3(0.999984, 0.999984, 0.999984)},
	"DEF-f_index.03.R": {"rot": Quaternion(0.023368, -0.007785, -0.007202, 0.999671), "pos": Vector3(-0.000053, 0.026563, -0.000024), "scale": Vector3(0.999984, 0.999984, 0.999984)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.063150, -0.071167, 0.055849, 0.993895), "pos": Vector3(0.000122, 0.069005, 0.000177), "scale": Vector3(0.999772, 0.999772, 0.999772)},
	"DEF-f_middle.01.R": {"rot": Quaternion(0.063150, 0.071167, -0.055849, 0.993895), "pos": Vector3(-0.000120, 0.069006, 0.000177), "scale": Vector3(0.999772, 0.999772, 0.999772)},
	"DEF-f_middle.02.L": {"rot": Quaternion(-0.078418, 0.029362, -0.020436, 0.996278), "pos": Vector3(-0.000059, 0.057212, 0.000085), "scale": Vector3(0.999726, 0.999726, 0.999726)},
	"DEF-f_middle.02.R": {"rot": Quaternion(-0.078417, -0.029362, 0.020435, 0.996279), "pos": Vector3(0.000058, 0.057212, 0.000084), "scale": Vector3(0.999726, 0.999726, 0.999726)},
	"DEF-f_middle.03.L": {"rot": Quaternion(0.013187, -0.026374, 0.003487, 0.999559), "pos": Vector3(0.000046, 0.023981, -0.000035), "scale": Vector3(0.999978, 0.999978, 0.999978)},
	"DEF-f_middle.03.R": {"rot": Quaternion(0.013187, 0.026373, -0.003487, 0.999559), "pos": Vector3(-0.000046, 0.023981, -0.000034), "scale": Vector3(0.999978, 0.999978, 0.999978)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(0.031537, -0.063486, 0.147307, 0.986547), "pos": Vector3(-0.000024, 0.067543, 0.000265), "scale": Vector3(0.999514, 0.999514, 0.999514)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(0.031537, 0.063486, -0.147307, 0.986547), "pos": Vector3(0.000024, 0.067543, 0.000266), "scale": Vector3(0.999514, 0.999514, 0.999514)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(-0.087864, -0.040625, 0.042432, 0.994399), "pos": Vector3(0.000064, 0.042337, 0.000067), "scale": Vector3(0.999958, 0.999958, 0.999958)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(-0.087864, 0.040626, -0.042432, 0.994399), "pos": Vector3(-0.000064, 0.042337, 0.000067), "scale": Vector3(0.999958, 0.999958, 0.999958)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(0.004700, -0.033505, 0.014872, 0.999317), "pos": Vector3(-0.000000, 0.018772, -0.000014), "scale": Vector3(0.999967, 0.999967, 0.999967)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(0.004701, 0.033505, -0.014872, 0.999317), "pos": Vector3(0.000000, 0.018770, -0.000014), "scale": Vector3(0.999967, 0.999967, 0.999967)},
	"DEF-f_ring.01.L": {"rot": Quaternion(0.040634, -0.007768, 0.117421, 0.992220), "pos": Vector3(0.000073, 0.068825, 0.000225), "scale": Vector3(0.999779, 0.999779, 0.999779)},
	"DEF-f_ring.01.R": {"rot": Quaternion(0.040634, 0.007768, -0.117421, 0.992220), "pos": Vector3(-0.000073, 0.068825, 0.000225), "scale": Vector3(0.999778, 0.999778, 0.999778)},
	"DEF-f_ring.02.L": {"rot": Quaternion(-0.087809, -0.002975, 0.007182, 0.996107), "pos": Vector3(-0.000015, 0.057515, 0.000081), "scale": Vector3(0.999855, 0.999855, 0.999855)},
	"DEF-f_ring.02.R": {"rot": Quaternion(-0.087811, 0.002975, -0.007181, 0.996107), "pos": Vector3(0.000015, 0.057515, 0.000081), "scale": Vector3(0.999855, 0.999855, 0.999855)},
	"DEF-f_ring.03.L": {"rot": Quaternion(0.014157, -0.063003, 0.005560, 0.997897), "pos": Vector3(0.000024, 0.022680, -0.000027), "scale": Vector3(0.999887, 0.999887, 0.999887)},
	"DEF-f_ring.03.R": {"rot": Quaternion(0.014158, 0.063003, -0.005560, 0.997897), "pos": Vector3(-0.000024, 0.022680, -0.000027), "scale": Vector3(0.999887, 0.999887, 0.999887)},
	"DEF-foot.L": {"rot": Quaternion(-0.819325, 0.000057, 0.002957, 0.573322), "pos": Vector3(0.000420, 0.260748, -0.000827), "scale": Vector3(1.017393, 1.017393, 1.017393)},
	"DEF-foot.R": {"rot": Quaternion(-0.819325, -0.000032, -0.003234, 0.573320), "pos": Vector3(-0.000418, 0.260749, -0.000826), "scale": Vector3(1.017394, 1.017394, 1.017394)},
	"DEF-forearm.L": {"rot": Quaternion(-0.175560, -0.184834, -0.233915, 0.938243), "pos": Vector3(-0.002725, 0.145883, -0.012911), "scale": Vector3(1.002486, 1.002486, 1.002486)},
	"DEF-forearm.L.001": {"rot": Quaternion(0.008096, -0.436223, -0.003352, 0.899796), "pos": Vector3(-0.002417, 0.113719, -0.056479), "scale": Vector3(1.018982, 1.018982, 1.018982)},
	"DEF-forearm.R": {"rot": Quaternion(-0.175566, 0.184836, 0.233908, 0.938243), "pos": Vector3(0.002725, 0.145883, -0.012914), "scale": Vector3(1.002486, 1.002486, 1.002486)},
	"DEF-forearm.R.001": {"rot": Quaternion(0.008096, 0.436223, 0.003352, 0.899796), "pos": Vector3(0.002415, 0.113718, -0.056479), "scale": Vector3(1.018983, 1.018983, 1.018983)},
	"DEF-forehead.L": {"rot": Quaternion(-0.705379, -0.022094, 0.708395, 0.011407), "pos": Vector3(-0.028602, 0.326100, -0.350426), "scale": Vector3(1.068911, 1.068911, 1.068911)},
	"DEF-forehead.L.001": {"rot": Quaternion(-0.619312, -0.101942, 0.777994, 0.028029), "pos": Vector3(-0.066208, 0.330015, -0.337638), "scale": Vector3(1.068989, 1.068989, 1.068989)},
	"DEF-forehead.L.002": {"rot": Quaternion(-0.345262, 0.019973, 0.938294, 0.000146), "pos": Vector3(-0.110423, 0.325727, -0.288100), "scale": Vector3(1.068976, 1.068976, 1.068976)},
	"DEF-forehead.R": {"rot": Quaternion(0.705378, -0.022094, 0.708395, -0.011407), "pos": Vector3(0.028923, 0.326100, -0.350426), "scale": Vector3(1.068910, 1.068910, 1.068910)},
	"DEF-forehead.R.001": {"rot": Quaternion(0.619312, -0.101941, 0.777995, -0.028028), "pos": Vector3(0.066529, 0.330015, -0.337639), "scale": Vector3(1.068989, 1.068989, 1.068989)},
	"DEF-forehead.R.002": {"rot": Quaternion(0.345261, 0.019973, 0.938294, -0.000146), "pos": Vector3(0.110744, 0.325727, -0.288100), "scale": Vector3(1.068976, 1.068976, 1.068976)},
	"DEF-hand.L": {"rot": Quaternion(0.660940, -0.434313, 0.147022, 0.594066), "pos": Vector3(0.024288, 0.093135, 0.047960), "scale": Vector3(1.015344, 1.015344, 1.015344)},
	"DEF-hand.R": {"rot": Quaternion(0.660940, 0.434313, -0.147022, 0.594067), "pos": Vector3(-0.024289, 0.093136, 0.047960), "scale": Vector3(1.015344, 1.015344, 1.015344)},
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
	"DEF-shin.L": {"rot": Quaternion(0.602171, -0.002524, 0.001886, 0.798361), "pos": Vector3(-0.000073, 0.188466, 0.006373), "scale": Vector3(1.000027, 1.000027, 1.000027)},
	"DEF-shin.L.001": {"rot": Quaternion(0.000089, 0.002738, -0.000000, 0.999996), "pos": Vector3(-0.000051, 0.265634, 0.000061), "scale": Vector3(1.016230, 1.016230, 1.016230)},
	"DEF-shin.R": {"rot": Quaternion(0.602172, 0.002320, -0.001769, 0.798361), "pos": Vector3(0.000070, 0.188466, 0.006373), "scale": Vector3(1.000028, 1.000028, 1.000028)},
	"DEF-shin.R.001": {"rot": Quaternion(0.000089, -0.002724, 0.000000, 0.999996), "pos": Vector3(0.000049, 0.265635, 0.000060), "scale": Vector3(1.016228, 1.016228, 1.016228)},
	"DEF-shoulder.L": {"rot": Quaternion(0.053774, 0.000000, 0.998553, 0.000000), "pos": Vector3(-0.091930, -0.106342, 0.197722), "scale": Vector3(1.047688, 1.047688, 1.047688)},
	"DEF-shoulder.R": {"rot": Quaternion(-0.053774, 0.000000, 0.998553, 0.000000), "pos": Vector3(0.091930, -0.106342, 0.197722), "scale": Vector3(1.047688, 1.047688, 1.047688)},
	"DEF-spine": {"rot": Quaternion(0.000000, 0.902278, 0.431156, 0.000000), "pos": Vector3(-0.005190, -0.261245, 1.169903), "scale": Vector3(1.061647, 1.061647, 1.061647)},
	"DEF-spine.001": {"rot": Quaternion(-0.310371, 0.000000, 0.000000, 0.950616), "pos": Vector3(-0.005039, 0.256561, 0.276444), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine.002": {"rot": Quaternion(-0.075542, 0.000000, 0.000000, 0.997143), "pos": Vector3(0.000000, 0.140181, -0.003276), "scale": Vector3(1.011783, 1.011783, 1.011783)},
	"DEF-spine.003": {"rot": Quaternion(-0.086873, 0.000000, 0.000000, 0.996219), "pos": Vector3(-0.000000, 0.157695, -0.000625), "scale": Vector3(0.976076, 0.976076, 0.976076)},
	"DEF-spine.004": {"rot": Quaternion(0.237628, 0.000000, 0.000000, 0.971356), "pos": Vector3(0.000000, 0.103898, 0.003806), "scale": Vector3(1.020213, 1.020213, 1.020213)},
	"DEF-spine.005": {"rot": Quaternion(-0.026843, 0.000000, 0.000000, 0.999640), "pos": Vector3(0.000000, 0.080653, -0.000005), "scale": Vector3(0.999976, 0.999976, 0.999976)},
	"DEF-spine.006": {"rot": Quaternion(-0.054347, 0.000000, 0.000000, 0.998522), "pos": Vector3(0.000000, 0.098112, -0.001429), "scale": Vector3(1.000452, 1.000452, 1.000452)},
	"DEF-teeth.B": {"rot": Quaternion(0.000000, 0.000000, 1.000000, 0.000000), "pos": Vector3(0.000160, 0.495621, 0.204740), "scale": Vector3(1.068910, 1.068910, 1.068910)},
	"DEF-teeth.T": {"rot": Quaternion(0.000000, -0.000000, 1.000000, 0.000000), "pos": Vector3(0.000160, 0.506405, 0.206441), "scale": Vector3(1.068910, 1.068910, 1.068910)},
	"DEF-temple.L": {"rot": Quaternion(-0.008880, 0.054135, 0.994666, -0.087349), "pos": Vector3(-0.121713, 0.282026, -0.241522), "scale": Vector3(1.068910, 1.068910, 1.068910)},
	"DEF-temple.R": {"rot": Quaternion(0.008880, 0.054135, 0.994666, 0.087349), "pos": Vector3(0.122034, 0.282026, -0.241522), "scale": Vector3(1.068910, 1.068910, 1.068910)},
	"DEF-thigh.L": {"rot": Quaternion(0.520058, 0.008344, -0.003495, 0.854083), "pos": Vector3(0.081383, 0.185782, 0.294622), "scale": Vector3(0.973846, 0.973846, 0.973846)},
	"DEF-thigh.L.001": {"rot": Quaternion(0.000000, -0.002425, 0.000000, 0.999997), "pos": Vector3(-0.000031, 0.195718, -0.000011), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thigh.R": {"rot": Quaternion(0.520058, -0.008266, 0.003460, 0.854084), "pos": Vector3(-0.091460, 0.185782, 0.294622), "scale": Vector3(0.973846, 0.973846, 0.973846)},
	"DEF-thigh.R.001": {"rot": Quaternion(-0.000000, 0.002419, 0.000000, 0.999997), "pos": Vector3(0.000029, 0.195718, -0.000011), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.01.L": {"rot": Quaternion(-0.060688, 0.706376, 0.168103, 0.684903), "pos": Vector3(0.001004, -0.001186, 0.012940), "scale": Vector3(0.995834, 0.995834, 0.995834)},
	"DEF-thumb.01.R": {"rot": Quaternion(-0.060688, -0.706376, -0.168104, 0.684902), "pos": Vector3(-0.001003, -0.001186, 0.012940), "scale": Vector3(0.995834, 0.995834, 0.995834)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.190416, 0.010978, -0.028764, 0.981221), "pos": Vector3(-0.000005, 0.081105, -0.000649), "scale": Vector3(0.999137, 0.999137, 0.999137)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.190415, -0.010977, 0.028764, 0.981221), "pos": Vector3(0.000005, 0.081106, -0.000649), "scale": Vector3(0.999137, 0.999137, 0.999137)},
	"DEF-thumb.03.L": {"rot": Quaternion(0.058620, -0.019477, -0.019529, 0.997899), "pos": Vector3(0.000022, 0.029420, 0.000085), "scale": Vector3(0.999909, 0.999909, 0.999909)},
	"DEF-thumb.03.R": {"rot": Quaternion(0.058619, 0.019477, 0.019528, 0.997899), "pos": Vector3(-0.000023, 0.029419, 0.000085), "scale": Vector3(0.999910, 0.999910, 0.999910)},
	"DEF-toe.L": {"rot": Quaternion(-0.002516, 0.959719, 0.280950, 0.000364), "pos": Vector3(-0.000403, 0.169328, -0.001709), "scale": Vector3(1.054180, 1.054180, 1.054180)},
	"DEF-toe.R": {"rot": Quaternion(0.002091, 0.959719, 0.280954, -0.000200), "pos": Vector3(0.000406, 0.169332, -0.001708), "scale": Vector3(1.054182, 1.054182, 1.054182)},
	"DEF-tongue": {"rot": Quaternion(0.000000, 0.823140, -0.567838, -0.000000), "pos": Vector3(0.000160, -0.323545, 0.245582), "scale": Vector3(1.068910, 1.068910, 1.068910)},
	"DEF-tongue.001": {"rot": Quaternion(-0.185162, 0.000000, -0.000000, 0.982708), "pos": Vector3(0.000000, 0.019861, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-tongue.002": {"rot": Quaternion(-0.360019, 0.000000, 0.000000, 0.932945), "pos": Vector3(-0.000000, 0.026375, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-upper_arm.L": {"rot": Quaternion(-0.088732, -0.093428, 0.966603, -0.221534), "pos": Vector3(0.123967, 0.238971, -0.014469), "scale": Vector3(0.966994, 0.966994, 0.966994)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(-0.001397, 0.008206, -0.000231, 0.999965), "pos": Vector3(-0.000027, 0.108890, -0.000304), "scale": Vector3(1.000070, 1.000070, 1.000070)},
	"DEF-upper_arm.R": {"rot": Quaternion(0.088731, -0.093425, 0.966603, 0.221534), "pos": Vector3(-0.123669, 0.238971, -0.014469), "scale": Vector3(0.966993, 0.966993, 0.966993)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(-0.001396, -0.008206, 0.000231, 0.999965), "pos": Vector3(0.000027, 0.108890, -0.000303), "scale": Vector3(1.000071, 1.000071, 1.000071)},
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
