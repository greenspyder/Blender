extends RefCounted
## Menu V2 pose: ass — Hibana em foco traseiro (nadegas / vaginal).
##
## Fonte: blender-models/hibana_ass.blend, acao kat.001, armature rig.002.
## Cena 50-169; frames de foco 60-100: um ciclo fundamental de 40 frames.
## Tudo keyframed (405 ossos de pose) — sem fisica, mola, driver, shape
## keys, soft body ou cloth em body.011. A replicacao no Godot e um
## movimento ciclico travado no quadril, como no ride.
##
## Ciclo: 40 frames a 24 fps = 0,6 Hz (periodo 1,667 s). O quadril (hips
## locZ) tem DOIS picos por ciclo de 40 frames — em f60, f75, f100, f115,
## f140, f155 (intervalos alternados 15/25 frames; o ciclo fundamental
## e 60->100->140). O modelo senoidal abaixo captura o pulso principal
## (pico na fase 0); o segundo pulso (fase 0,375) e um refinamento.
##
## Medido na matriz avaliada (pb.matrix), janela 60-75 (pico a pico):
## Quadril (DEF-spine): rotX 18,50 deg, locZ 155,5 mm (sobe/desce),
## locX 25,8 mm. A rotacao do quadril (rotX) chega ao pico junto com o
## locZ (f60, fase 0).
## Peitos (DEF-breast.L/R): rotX ~7 deg, locX ~18 mm, locZ ~50 mm;
## o pico de rotX cai ~9-10 frames DEPOIS do quadril (f69-70, fase
## ~0,23-0,25) — movimento secundario com atraso, menor que no ride.
## Nadegas (DEF-ass.L/R): locZ ~115-130 mm, locX ~11-15 mm; a rotacao
## medida (rotX 22,16 deg L / 13,45 deg R) e documentada aqui, mas as
## nadegas sao dirigidas so por translacao, como no ride (convenção
## uniforme das poses; a rotacao em Euler dos ossos de nadega nao e
## confiavel para dirigir).
## Pelve (DEF-pelvis.L/R): rotX 30,45 deg L / 17,14 deg R, locZ 155,5 mm
## (mesma translacao do quadril). Nao e um canal separado — a pelve segue
## o canal do quadril (DEF-spine) e o das nadegas; canal proprio
## duplicaria a translacao (a pelve e filha da espinha).
##
## Eixos: medicao do Blender em espaco de mundo, mapeada para o espaco do
## esqueleto do Godot (Blender X -> Godot X lateral; Blender Y -> Godot Z
## profundidade; Blender Z -> Godot Y altura), como no ride. O movimento
## dominante e vertical (sobe/desce) com balanco lateral.
##
## Peca: o penis novo do agente 2 (penis.001 do hibana_blow),
## res://assets/penis_hibana.glb. No source a peca esta PRESENTE mas
## ESTATICA: a acao dela (RIG-Armature.001Action) termina em f50 e a cena
## comeca em f50 — a ponta fica parada em (-0,48; -0,17; 0,13) no mundo
## durante todo o foco. Nao ha ciclo de vaivem da peca nesta pose; a
## peca e colocada na ancora vaginal e segura a posicao.
## Lineart: malha bakada do Line Art do agente 3, seguida pelo rig.
## Este arquivo nao carrega nenhum dos dois (sao verificados com
## ResourceLoader.exists); o Menu V2 os resolve na integracao.

const POSE_ID := "ass"
const POSE_NAME := "Ass (traseira)"
const PRIMARY_ZONE := "vaginal"
const CHARACTER := "hibana"

## Frames de foco no hibana_ass.blend (um ciclo fundamental de 40 frames).
const FOCUS_START := 60
const FOCUS_END := 100
const CYCLE_FRAMES := 40
const CYCLE_FPS := 24.0
const CYCLE_HZ := 0.6
const CYCLE_PERIOD := 1.0 / CYCLE_HZ

## Enquadramento da estacao traseira (mesmo da "rear" legada e do ride):
## base 6, zoom 1,00, reach 0,60, altura 0,10, chao 0,10, push 0,090,
## pull 0,50, shift 0,03, de costas. Reusado do ride — nao medido no ass.
const FRAMING := {"base": 6, "zoom": 1.0, "reach": 0.60, "height": 0.10, "floor": 0.10, "push": 0.090, "pull": 0.50, "shift": 0.03, "face": "back", "pose": "rear"}

const PENIS_PATH := "res://assets/penis_hibana.glb"
const LINEART_PATH := "res://assets/hibana_lineart.glb"
## Chave da ancora vaginal em adult_interaction.HIBANA_ANCHORS.
const ANCHOR_KIND := "vaginal"
## A peca nao tem vaivem nesta pose (estatica no source, acao ate f50).
const PIECE_THRUST := false

## Canais de movimento. Cada canal: osso do esqueleto Godot, amplitude de
## rotacao (radianos, por eixo) e de translacao (metros, por eixo), e a
## fase de pico (em ciclos, 0-1) de cada eixo, medida a partir do inicio
## do ciclo (frame 60). O valor de um eixo e amp * cos(TAU * (fase - pico)):
## maximo na fase de pico medida, minimo meio ciclo depois.
## CORRIGIDO (2026-12-09): os valores sao DESVIOS LOCAIS em relacao a
## postura base (frame 80), ajustados por serie de Fourier de 2 harmonicos
## aos locais medidos no Blender a cada 2 frames no foco (60-100). Antes
## eram faixas GLOBAIS aplicadas como offsets locais — o que duplicava o
## movimento do pai e deixava de fora os ossos que realmente se movem. A
## ass tem DOIS picos por ciclo (fases 0 e 0,375), por isso um unico cosseno
## nao basta (residuo ate 74,6 mm / 20,2 deg na coluna); o 2o harmonico
## (amp2/peak2) captura o segundo pico (residuo <= 4,8 deg na maioria,
## exceto coluna 36,5 mm e DEF-spine.002 10,0 deg). Os canais cobrem todos
## os ossos com desvio local >3 deg ou >5 mm (21 ossos).
const CHANNELS := [
	{
		"bone": "DEF-spine", "label": "spine",
		"amp_rot": Vector3(0.05594, 0.00329, 0.01002),
		"peak_rot": Vector3(0.833, 0.911, 0.432),
		"amp_rot2": Vector3(0.08465, 0.00464, 0.01302),
		"peak_rot2": Vector3(0.943, 0.948, 0.200),
		"amp_pos": Vector3(0.00477, 0.00421, 0.02801),
		"peak_pos": Vector3(0.371, 0.447, 0.869),
		"amp_pos2": Vector3(0.00699, 0.00477, 0.04210),
		"peak_pos2": Vector3(0.197, 0.206, 0.945),
	},
	{
		"bone": "DEF-breast.L", "label": "breast_l",
		"amp_rot": Vector3.ZERO,
		"peak_rot": Vector3.ZERO,
		"amp_rot2": Vector3.ZERO,
		"peak_rot2": Vector3.ZERO,
		"amp_pos": Vector3.ZERO,
		"peak_pos": Vector3.ZERO,
		"amp_pos2": Vector3.ZERO,
		"peak_pos2": Vector3.ZERO,
	},
	{
		"bone": "DEF-spine.002", "label": "spine_002",
		"amp_rot": Vector3(0.06558, 0.02399, 0.00881),
		"peak_rot": Vector3(0.384, 0.450, 0.389),
		"amp_rot2": Vector3(0.09209, 0.02333, 0.01254),
		"peak_rot2": Vector3(0.199, 0.244, 0.197),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00602),
		"peak_pos": Vector3(0.992, 0.377, 0.870),
		"amp_pos2": Vector3(0.00000, 0.00000, 0.01052),
		"peak_pos2": Vector3(0.877, 0.113, 0.933),
	},
	{
		"bone": "DEF-shin.L", "label": "shin_l",
		"amp_rot": Vector3(0.04469, 0.01969, 0.00932),
		"peak_rot": Vector3(0.393, 0.691, 0.839),
		"amp_rot2": Vector3(0.06491, 0.01716, 0.01399),
		"peak_rot2": Vector3(0.197, 0.928, 0.943),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00370),
		"peak_pos": Vector3(0.921, 0.230, 0.374),
		"amp_pos2": Vector3(0.00000, 0.00000, 0.00554),
		"peak_pos2": Vector3(0.158, 0.902, 0.195),
	},
	{
		"bone": "DEF-spine.003", "label": "spine_003",
		"amp_rot": Vector3(0.05109, 0.01134, 0.00614),
		"peak_rot": Vector3(0.989, 0.036, 0.013),
		"amp_rot2": Vector3(0.04756, 0.00868, 0.00556),
		"peak_rot2": Vector3(0.041, 0.061, 0.060),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00837),
		"peak_pos": Vector3(0.709, 0.070, 0.515),
		"amp_pos2": Vector3(0.00000, 0.00000, 0.00764),
		"peak_pos2": Vector3(0.168, 0.121, 0.806),
	},
	{
		"bone": "DEF-upper_arm.L", "label": "upper_arm_l",
		"amp_rot": Vector3(0.00556, 0.00232, 0.00387),
		"peak_rot": Vector3(0.052, 0.732, 0.560),
		"amp_rot2": Vector3(0.03117, 0.01140, 0.01742),
		"peak_rot2": Vector3(0.084, 0.848, 0.834),
		"amp_pos": Vector3(0.00007, 0.00005, 0.00006),
		"peak_pos": Vector3(0.007, 0.499, 0.508),
		"amp_pos2": Vector3(0.00005, 0.00004, 0.00003),
		"peak_pos2": Vector3(0.022, 0.782, 0.752),
	},
	{
		"bone": "DEF-spine.006", "label": "spine_006",
		"amp_rot": Vector3(0.01781, 0.02739, 0.01164),
		"peak_rot": Vector3(0.626, 0.018, 0.516),
		"amp_rot2": Vector3(0.03202, 0.02682, 0.01190),
		"peak_rot2": Vector3(0.873, 0.069, 0.818),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00049),
		"peak_pos": Vector3(0.128, 0.035, 0.490),
		"amp_pos2": Vector3(0.00000, 0.00000, 0.00042),
		"peak_pos2": Vector3(0.938, 0.969, 0.776),
	},
	{
		"bone": "DEF-thigh.L", "label": "thigh_l",
		"amp_rot": Vector3(0.01168, 0.01150, 0.03712),
		"peak_rot": Vector3(0.198, 0.206, 0.123),
		"amp_rot2": Vector3(0.01052, 0.01116, 0.01257),
		"peak_rot2": Vector3(0.180, 0.181, 0.140),
		"amp_pos": Vector3(0.00070, 0.00141, 0.00345),
		"peak_pos": Vector3(0.423, 0.335, 0.298),
		"amp_pos2": Vector3(0.00093, 0.00209, 0.00501),
		"peak_pos2": Vector3(0.200, 0.194, 0.190),
	},
	{
		"bone": "DEF-shin.R", "label": "shin_r",
		"amp_rot": Vector3(0.02655, 0.01933, 0.00704),
		"peak_rot": Vector3(0.372, 0.039, 0.052),
		"amp_rot2": Vector3(0.03973, 0.01108, 0.00320),
		"peak_rot2": Vector3(0.196, 0.971, 0.983),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00153),
		"peak_pos": Vector3(0.134, 0.703, 0.364),
		"amp_pos2": Vector3(0.00000, 0.00000, 0.00232),
		"peak_pos2": Vector3(0.900, 0.189, 0.195),
	},
	{
		"bone": "DEF-ass.L", "label": "ass_l",
		"amp_rot": Vector3(0.01106, 0.03533, 0.00375),
		"peak_rot": Vector3(0.078, 0.120, 0.454),
		"amp_rot2": Vector3(0.00293, 0.01150, 0.00445),
		"peak_rot2": Vector3(0.016, 0.137, 0.202),
		"amp_pos": Vector3(0.00073, 0.00142, 0.00344),
		"peak_pos": Vector3(0.433, 0.330, 0.298),
		"amp_pos2": Vector3(0.00093, 0.00209, 0.00501),
		"peak_pos2": Vector3(0.201, 0.194, 0.190),
	},
	{
		"bone": "DEF-ass.R", "label": "ass_r",
		"amp_rot": Vector3(0.01354, 0.02418, 0.00686),
		"peak_rot": Vector3(0.337, 0.515, 0.247),
		"amp_rot2": Vector3(0.02117, 0.01947, 0.00886),
		"peak_rot2": Vector3(0.193, 0.215, 0.187),
		"amp_pos": Vector3(0.00028, 0.00200, 0.00212),
		"peak_pos": Vector3(0.475, 0.271, 0.307),
		"amp_pos2": Vector3(0.00031, 0.00266, 0.00317),
		"peak_pos2": Vector3(0.203, 0.189, 0.190),
	},
	{
		"bone": "DEF-forearm.L", "label": "forearm_l",
		"amp_rot": Vector3(0.00676, 0.00064, 0.00019),
		"peak_rot": Vector3(0.827, 0.310, 0.148),
		"amp_rot2": Vector3(0.03753, 0.00785, 0.00095),
		"peak_rot2": Vector3(0.851, 0.094, 0.096),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00010),
		"peak_pos": Vector3(0.804, 0.130, 0.830),
		"amp_pos2": Vector3(0.00000, 0.00000, 0.00055),
		"peak_pos2": Vector3(0.018, 0.906, 0.851),
	},
	{
		"bone": "DEF-thigh.R", "label": "thigh_r",
		"amp_rot": Vector3(0.01442, 0.01032, 0.02579),
		"peak_rot": Vector3(0.307, 0.732, 0.540),
		"amp_rot2": Vector3(0.02138, 0.01196, 0.01415),
		"peak_rot2": Vector3(0.191, 0.934, 0.224),
		"amp_pos": Vector3(0.00033, 0.00197, 0.00211),
		"peak_pos": Vector3(0.482, 0.271, 0.306),
		"amp_pos2": Vector3(0.00034, 0.00261, 0.00315),
		"peak_pos2": Vector3(0.205, 0.189, 0.190),
	},
	{
		"bone": "DEF-upper_arm.R", "label": "upper_arm_r",
		"amp_rot": Vector3(0.01047, 0.00206, 0.00687),
		"peak_rot": Vector3(0.985, 0.592, 0.990),
		"amp_rot2": Vector3(0.01878, 0.00053, 0.01103),
		"peak_rot2": Vector3(0.060, 0.811, 0.058),
		"amp_pos": Vector3(0.00002, 0.00006, 0.00000),
		"peak_pos": Vector3(0.004, 0.002, 0.590),
		"amp_pos2": Vector3(0.00003, 0.00004, 0.00001),
		"peak_pos2": Vector3(0.040, 0.024, 0.059),
	},
	{
		"bone": "DEF-forearm.R", "label": "forearm_r",
		"amp_rot": Vector3(0.00671, 0.00306, 0.00014),
		"peak_rot": Vector3(0.501, 0.507, 0.641),
		"amp_rot2": Vector3(0.02703, 0.00808, 0.00005),
		"peak_rot2": Vector3(0.827, 0.822, 0.958),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00009),
		"peak_pos": Vector3(0.614, 0.696, 0.502),
		"amp_pos2": Vector3(0.00000, 0.00000, 0.00038),
		"peak_pos2": Vector3(0.063, 0.755, 0.827),
	},
	{
		"bone": "DEF-foot.R", "label": "foot_r",
		"amp_rot": Vector3(0.00888, 0.01106, 0.01506),
		"peak_rot": Vector3(0.405, 0.425, 0.798),
		"amp_rot2": Vector3(0.01249, 0.01475, 0.02173),
		"peak_rot2": Vector3(0.198, 0.200, 0.940),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00019),
		"peak_pos": Vector3(0.919, 0.852, 0.395),
		"amp_pos2": Vector3(0.00000, 0.00000, 0.00027),
		"peak_pos2": Vector3(0.807, 0.078, 0.196),
	},
	{
		"bone": "DEF-teeth.T", "label": "teeth_t",
		"amp_rot": Vector3(0.00001, 0.00002, 0.00000),
		"peak_rot": Vector3(0.606, 0.109, 0.164),
		"amp_rot2": Vector3(0.00003, 0.00004, 0.00001),
		"peak_rot2": Vector3(0.871, 0.122, 0.127),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos": Vector3(0.571, 0.705, 0.001),
		"amp_pos2": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos2": Vector3(0.897, 0.055, 0.908),
	},
	{
		"bone": "DEF-hand.R", "label": "hand_r",
		"amp_rot": Vector3(0.00038, 0.00458, 0.00365),
		"peak_rot": Vector3(0.477, 0.935, 0.454),
		"amp_rot2": Vector3(0.00100, 0.02559, 0.00395),
		"peak_rot2": Vector3(0.825, 0.849, 0.778),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00001),
		"peak_pos": Vector3(0.994, 0.084, 0.501),
		"amp_pos2": Vector3(0.00000, 0.00000, 0.00002),
		"peak_pos2": Vector3(0.215, 0.221, 0.826),
	},
	{
		"bone": "DEF-hand.L", "label": "hand_l",
		"amp_rot": Vector3(0.00768, 0.00837, 0.00261),
		"peak_rot": Vector3(0.439, 0.428, 0.416),
		"amp_rot2": Vector3(0.00691, 0.02127, 0.00228),
		"peak_rot2": Vector3(0.172, 0.114, 0.196),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00001),
		"peak_pos": Vector3(0.068, 0.986, 0.886),
		"amp_pos2": Vector3(0.00000, 0.00000, 0.00006),
		"peak_pos2": Vector3(0.110, 0.963, 0.850),
	},
	{
		"bone": "DEF-shin.R.001", "label": "shin_r_001",
		"amp_rot": Vector3(0.00000, 0.00000, 0.01787),
		"peak_rot": Vector3(0.116, 0.392, 0.825),
		"amp_rot2": Vector3(0.00000, 0.00000, 0.02680),
		"peak_rot2": Vector3(0.866, 0.809, 0.942),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00019),
		"peak_pos": Vector3(0.957, 0.684, 0.394),
		"amp_pos2": Vector3(0.00000, 0.00000, 0.00027),
		"peak_pos2": Vector3(0.168, 0.229, 0.196),
	},
	{
		"bone": "DEF-thigh.L.001", "label": "thigh_l_001",
		"amp_rot": Vector3(0.00000, 0.00000, 0.01602),
		"peak_rot": Vector3(0.517, 0.591, 0.679),
		"amp_rot2": Vector3(0.00000, 0.00000, 0.01245),
		"peak_rot2": Vector3(0.097, 0.173, 0.925),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00370),
		"peak_pos": Vector3(0.357, 0.940, 0.374),
		"amp_pos2": Vector3(0.00000, 0.00000, 0.00554),
		"peak_pos2": Vector3(0.790, 0.085, 0.195),
	},
	{
		"bone": "DEF-breast.R", "label": "breast_r",
		"amp_rot": Vector3(0.01056, 0.00513, 0.00366),
		"peak_rot": Vector3(0.260, 0.023, 0.227),
		"amp_rot2": Vector3(0.01917, 0.00711, 0.00576),
		"peak_rot2": Vector3(0.120, 0.866, 0.120),
		"amp_pos": Vector3(0.00009, 0.00197, 0.00393),
		"peak_pos": Vector3(0.132, 0.171, 0.664),
		"amp_pos2": Vector3(0.00004, 0.00109, 0.00211),
		"peak_pos2": Vector3(0.123, 0.161, 0.904),
	},

]

## Fase do ciclo (0-1) para o tempo t em segundos.
func cycle_phase(t: float) -> float:
	return fposmod(t * CYCLE_HZ, 1.0)

## Fase da postura base (frame 80, meio do foco 60-100) dentro do ciclo.
## Os canais sao desvios em relacao a base: em cycle_phase == BASE_PHASE o
## desvio tem de ser zero, senao a base seria contada duas vezes.
const BASE_PHASE := 0.5

func _chan(phase: float, amp: float, peak: float) -> float:
	return amp * cos(TAU * (phase - peak))

func _chan_dev(phase: float, amp: float, peak: float) -> float:
	return _chan(phase, amp, peak) - _chan(BASE_PHASE, amp, peak)

## 2o harmonico (dois picos por ciclo): o dobro da frequencia.
func _chan2_dev(phase: float, amp: float, peak: float) -> float:
	return amp * cos(2.0 * TAU * (phase - peak)) - amp * cos(2.0 * TAU * (BASE_PHASE - peak))

## Amostra do movimento no tempo t (segundos): {nome do osso: {"rot": Vector3
## (radianos), "pos": Vector3 (metros)}}. Offsets em torno da pose base,
## no espaco do esqueleto. O integrador aplica com
## Skeleton3D.set_bone_pose_rotation/position (ou soma ao pose do Active Body).
func sample(t: float) -> Dictionary:
	var phase: float = cycle_phase(t)
	var out: Dictionary = {}
	for ch in CHANNELS:
		var rot := Vector3(
			_chan_dev(phase, ch["amp_rot"].x, ch["peak_rot"].x) + _chan2_dev(phase, ch["amp_rot2"].x, ch["peak_rot2"].x),
			_chan_dev(phase, ch["amp_rot"].y, ch["peak_rot"].y) + _chan2_dev(phase, ch["amp_rot2"].y, ch["peak_rot2"].y),
			_chan_dev(phase, ch["amp_rot"].z, ch["peak_rot"].z) + _chan2_dev(phase, ch["amp_rot2"].z, ch["peak_rot2"].z)
		)
		var pos := Vector3(
			_chan_dev(phase, ch["amp_pos"].x, ch["peak_pos"].x) + _chan2_dev(phase, ch["amp_pos2"].x, ch["peak_pos2"].x),
			_chan_dev(phase, ch["amp_pos"].y, ch["peak_pos"].y) + _chan2_dev(phase, ch["amp_pos2"].y, ch["peak_pos2"].y),
			_chan_dev(phase, ch["amp_pos"].z, ch["peak_pos"].z) + _chan2_dev(phase, ch["amp_pos2"].z, ch["peak_pos2"].z)
		)
		out[ch["bone"]] = {"rot": rot, "pos": pos}
	return out

## Ossos dirigidos por esta pose, na ordem dos canais.
func bone_names() -> Array:
	var out: Array = []
	for ch in CHANNELS:
		out.append(ch["bone"])
	return out

## A peca tem vaivem nesta pose? Nao — estatica no source.
func piece_thrust() -> bool:
	return PIECE_THRUST

## A peca nova (agente 2) ja esta no projeto?
func penis_available() -> bool:
	return ResourceLoader.exists(PENIS_PATH)

## A lineart bakada (agente 3) ja esta no projeto?
func lineart_available() -> bool:
	return ResourceLoader.exists(LINEART_PATH)

## Postura base medida no Blender (frame 80, meio do foco 60-100),
## no espaco do esqueleto Godot (rot como Quaternion, pos como Vector3).
## Conversao CORRIGIDA: local = G[pai Godot]^-1 * G[osso], com o offset
## de cena removido so por translacao e a raiz Godot em repouso como pai
## do DEF-spine; um unico frame (nao media) para a hierarquia ficar
## consistente; ordem (w,x,y,z) do construtor mathutils corrigida.
## O palco aplica antes do movimento; o movimento (sample) soma POR CIMA
## desta postura (nao por cima da T-pose).
const BASE_POSE := {
	"DEF-ass.L": {"rot": Quaternion(0.498579, -0.203608, -0.122810, 0.833595), "pos": Vector3(0.145450, 0.117226, -0.150060)},
	"DEF-ass.R": {"rot": Quaternion(0.557945, 0.185173, 0.109273, 0.801541), "pos": Vector3(-0.099834, 0.067709, -0.169485)},
	"DEF-breast.L": {"rot": Quaternion(0.015236, -0.963026, 0.268553, 0.015103), "pos": Vector3(0.091082, -0.047240, -0.102131)},
	"DEF-breast.R": {"rot": Quaternion(0.032502, 0.961110, -0.274240, 0.001790), "pos": Vector3(-0.088886, -0.045312, -0.103303)},
	"DEF-brow.B.L": {"rot": Quaternion(0.041147, 0.506498, -0.563806, 0.651068), "pos": Vector3(0.116769, 0.136875, -0.065428)},
	"DEF-brow.B.L.001": {"rot": Quaternion(-0.229496, 0.013887, -0.003119, 0.973205), "pos": Vector3(0.000000, 0.000000, -0.032822)},
	"DEF-brow.B.L.002": {"rot": Quaternion(-0.258613, 0.051203, -0.007948, 0.964590), "pos": Vector3(0.000000, 0.000000, -0.033430)},
	"DEF-brow.B.L.003": {"rot": Quaternion(-0.197274, 0.070488, -0.004232, 0.977802), "pos": Vector3(0.000000, 0.000000, -0.019152)},
	"DEF-brow.B.L.004": {"rot": Quaternion(-0.432921, 0.894427, -0.111927, 0.007170), "pos": Vector3(0.030783, 0.172179, -0.069500)},
	"DEF-brow.B.R": {"rot": Quaternion(0.041148, -0.506497, 0.563807, 0.651068), "pos": Vector3(-0.116769, 0.136875, -0.065428)},
	"DEF-brow.B.R.001": {"rot": Quaternion(-0.229495, -0.013889, 0.003119, 0.973206), "pos": Vector3(-0.000000, 0.000000, -0.032821)},
	"DEF-brow.B.R.002": {"rot": Quaternion(-0.258608, -0.051193, 0.007945, 0.964592), "pos": Vector3(0.000000, 0.000000, -0.033430)},
	"DEF-brow.B.R.003": {"rot": Quaternion(-0.197293, -0.070502, 0.004233, 0.977797), "pos": Vector3(0.000000, 0.000000, -0.019152)},
	"DEF-brow.B.R.004": {"rot": Quaternion(-0.432921, -0.894428, 0.111926, 0.007171), "pos": Vector3(-0.030783, 0.172179, -0.069500)},
	"DEF-brow.T.L": {"rot": Quaternion(-0.051969, -0.016612, 0.390876, 0.918825), "pos": Vector3(0.120078, 0.122701, -0.031224)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.646070, 0.189669, 0.312836, 0.669890), "pos": Vector3(0.124739, 0.117296, -0.096337)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.220012, 0.256101, 0.002739, 0.941275), "pos": Vector3(-0.000000, -0.000000, -0.083084)},
	"DEF-brow.T.L.003": {"rot": Quaternion(0.791814, 0.554778, 0.218638, 0.132097), "pos": Vector3(0.028600, 0.190134, -0.092470)},
	"DEF-brow.T.R": {"rot": Quaternion(-0.051970, 0.016611, -0.390876, 0.918825), "pos": Vector3(-0.120078, 0.122701, -0.031224)},
	"DEF-brow.T.R.001": {"rot": Quaternion(0.646069, -0.189668, -0.312836, 0.669891), "pos": Vector3(-0.124739, 0.117295, -0.096337)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.220014, -0.256101, -0.002738, 0.941275), "pos": Vector3(0.000000, 0.000000, -0.083084)},
	"DEF-brow.T.R.003": {"rot": Quaternion(0.791814, -0.554778, -0.218637, 0.132096), "pos": Vector3(-0.028600, 0.190134, -0.092470)},
	"DEF-cheek.B.L": {"rot": Quaternion(-0.564684, -0.342874, 0.295415, 0.690145), "pos": Vector3(0.032016, 0.183779, 0.056197)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.652916, 0.079146, -0.000209, 0.753283), "pos": Vector3(0.000000, -0.000000, -0.107454)},
	"DEF-cheek.B.R": {"rot": Quaternion(-0.564684, 0.342874, -0.295415, 0.690144), "pos": Vector3(-0.032016, 0.183778, 0.056197)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.652918, -0.079147, 0.000209, 0.753282), "pos": Vector3(-0.000000, -0.000000, -0.107454)},
	"DEF-cheek.T.L": {"rot": Quaternion(0.809928, -0.417310, 0.362123, 0.196815), "pos": Vector3(0.120078, 0.122701, -0.031224)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.367871, 0.498822, -0.008737, 0.784711), "pos": Vector3(0.000000, 0.000000, -0.070083)},
	"DEF-cheek.T.R": {"rot": Quaternion(0.809927, 0.417311, -0.362122, 0.196816), "pos": Vector3(-0.120078, 0.122701, -0.031224)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.367873, -0.498822, 0.008739, 0.784710), "pos": Vector3(0.000000, -0.000000, -0.070082)},
	"DEF-chin": {"rot": Quaternion(-0.686012, 0.007707, 0.001769, 0.727547), "pos": Vector3(-0.002321, -0.002702, -0.168528)},
	"DEF-chin.001": {"rot": Quaternion(-0.531664, -0.000005, 0.000003, 0.846955), "pos": Vector3(-0.000000, 0.000000, -0.021726)},
	"DEF-chin.L": {"rot": Quaternion(-0.487802, 0.271480, -0.002516, 0.829664), "pos": Vector3(-0.000000, 0.000000, -0.083622)},
	"DEF-chin.R": {"rot": Quaternion(-0.487802, -0.271479, 0.002516, 0.829664), "pos": Vector3(-0.000000, 0.000000, -0.083622)},
	"DEF-ear.L": {"rot": Quaternion(-0.000533, -0.071837, 0.099524, 0.992438), "pos": Vector3(0.128992, 0.051886, 0.013048)},
	"DEF-ear.L.001": {"rot": Quaternion(-0.412484, -0.177741, 0.004058, 0.893448), "pos": Vector3(0.000316, -0.000752, -0.043105)},
	"DEF-ear.L.002": {"rot": Quaternion(-0.875891, -0.374156, 0.008985, 0.304535), "pos": Vector3(0.009496, -0.021794, -0.060168)},
	"DEF-ear.L.003": {"rot": Quaternion(-0.536038, -0.193036, -0.003577, 0.821820), "pos": Vector3(0.000000, -0.000000, -0.039562)},
	"DEF-ear.L.004": {"rot": Quaternion(0.653762, 0.260196, -0.001768, 0.710556), "pos": Vector3(0.010198, -0.025811, 0.000272)},
	"DEF-ear.R": {"rot": Quaternion(-0.015010, 0.072661, -0.099086, 0.992309), "pos": Vector3(-0.128992, 0.051886, 0.013048)},
	"DEF-ear.R.001": {"rot": Quaternion(-0.399615, 0.178074, -0.000678, 0.899220), "pos": Vector3(-0.000369, 0.000496, -0.043108)},
	"DEF-ear.R.002": {"rot": Quaternion(-0.871626, 0.373891, -0.002838, 0.316964), "pos": Vector3(-0.009545, -0.020054, -0.060763)},
	"DEF-ear.R.003": {"rot": Quaternion(-0.536038, 0.193039, 0.003575, 0.821819), "pos": Vector3(0.000000, 0.000000, -0.039562)},
	"DEF-ear.R.004": {"rot": Quaternion(0.664144, -0.259355, -0.001963, 0.701174), "pos": Vector3(-0.010166, -0.025820, -0.000463)},
	"DEF-eye.L": {"rot": Quaternion(0.036837, 0.688596, -0.724131, 0.010567), "pos": Vector3(0.055129, 0.121943, -0.039818)},
	"DEF-eye.R": {"rot": Quaternion(0.037941, -0.690952, 0.721820, 0.011050), "pos": Vector3(-0.055129, 0.121943, -0.039818)},
	"DEF-eye_iris.L": {"rot": Quaternion(-0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000035, -0.000170, -0.033879)},
	"DEF-eye_iris.R": {"rot": Quaternion(-0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000004, 0.000054, -0.033879)},
	"DEF-eye_master.L": {"rot": Quaternion(-0.002347, -0.022662, 0.000141, 0.999740), "pos": Vector3(0.000000, 0.000000, -0.000000)},
	"DEF-eye_master.R": {"rot": Quaternion(-0.002387, 0.022711, 0.000015, 0.999739), "pos": Vector3(-0.000000, 0.000000, 0.000000)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.177288, 0.005236, 0.020636, 0.983929), "pos": Vector3(-0.000728, 0.000250, -0.070365)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.177289, -0.005236, -0.020636, 0.983929), "pos": Vector3(0.000728, 0.000250, -0.070365)},
	"DEF-f_index.02.L": {"rot": Quaternion(0.085245, -0.015651, -0.008378, 0.996202), "pos": Vector3(0.000000, -0.000000, -0.050283)},
	"DEF-f_index.02.R": {"rot": Quaternion(0.085244, 0.015649, 0.008378, 0.996202), "pos": Vector3(-0.000000, -0.000000, -0.050633)},
	"DEF-f_index.03.L": {"rot": Quaternion(0.204745, 0.007168, -0.009128, 0.978747), "pos": Vector3(-0.000000, 0.000000, -0.027826)},
	"DEF-f_index.03.R": {"rot": Quaternion(0.204746, -0.007164, 0.009128, 0.978746), "pos": Vector3(0.000000, -0.000000, -0.028019)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.115775, 0.104932, 0.070255, 0.985216), "pos": Vector3(0.000070, -0.000396, -0.071172)},
	"DEF-f_middle.01.R": {"rot": Quaternion(0.115775, -0.104931, -0.070255, 0.985216), "pos": Vector3(-0.000070, -0.000396, -0.071172)},
	"DEF-f_middle.02.L": {"rot": Quaternion(0.102411, -0.027351, -0.027005, 0.993999), "pos": Vector3(0.000000, 0.000000, -0.059869)},
	"DEF-f_middle.02.R": {"rot": Quaternion(0.102410, 0.027351, 0.027005, 0.993999), "pos": Vector3(-0.000000, -0.000000, -0.060286)},
	"DEF-f_middle.03.L": {"rot": Quaternion(0.195353, 0.009171, 0.025894, 0.980348), "pos": Vector3(0.000000, -0.000000, -0.025107)},
	"DEF-f_middle.03.R": {"rot": Quaternion(0.195352, -0.009170, -0.025894, 0.980348), "pos": Vector3(-0.000000, -0.000000, -0.025282)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(0.083243, 0.195512, 0.056992, 0.975499), "pos": Vector3(0.000704, 0.000076, -0.072497)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(0.083243, -0.195511, -0.056992, 0.975499), "pos": Vector3(-0.000703, 0.000076, -0.072496)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(0.093015, 0.049856, 0.031555, 0.993915), "pos": Vector3(-0.000000, -0.000000, -0.044316)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(0.093016, -0.049856, -0.031555, 0.993915), "pos": Vector3(-0.000000, -0.000000, -0.044625)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(0.186665, 0.020679, 0.031152, 0.981712), "pos": Vector3(-0.000000, -0.000000, -0.019668)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(0.186665, -0.020680, -0.031152, 0.981712), "pos": Vector3(-0.000000, -0.000000, -0.019805)},
	"DEF-f_ring.01.L": {"rot": Quaternion(0.094585, 0.164200, 0.002934, 0.981878), "pos": Vector3(0.000611, -0.000168, -0.072234)},
	"DEF-f_ring.01.R": {"rot": Quaternion(0.094586, -0.164201, -0.002934, 0.981877), "pos": Vector3(-0.000610, -0.000168, -0.072234)},
	"DEF-f_ring.02.L": {"rot": Quaternion(0.093290, 0.006914, 0.002369, 0.995612), "pos": Vector3(-0.000000, 0.000000, -0.060204)},
	"DEF-f_ring.02.R": {"rot": Quaternion(0.093288, -0.006915, -0.002369, 0.995612), "pos": Vector3(0.000000, -0.000000, -0.060624)},
	"DEF-f_ring.03.L": {"rot": Quaternion(0.196211, 0.017167, 0.062072, 0.978444), "pos": Vector3(0.000000, 0.000000, -0.023753)},
	"DEF-f_ring.03.R": {"rot": Quaternion(0.196213, -0.017166, -0.062072, 0.978444), "pos": Vector3(-0.000000, 0.000000, -0.023918)},
	"DEF-foot.L": {"rot": Quaternion(-0.588039, 0.013646, 0.068351, 0.805824), "pos": Vector3(0.000000, -0.000000, -0.216158)},
	"DEF-foot.R": {"rot": Quaternion(-0.193394, 0.269037, 0.187756, 0.924643), "pos": Vector3(0.000000, 0.000000, -0.226804)},
	"DEF-forearm.L": {"rot": Quaternion(0.649458, -0.078436, -0.094516, 0.750412), "pos": Vector3(0.000000, -0.000000, -0.113815)},
	"DEF-forearm.L.001": {"rot": Quaternion(0.000001, -0.000000, -0.241927, 0.970294), "pos": Vector3(-0.000000, -0.000000, -0.103225)},
	"DEF-forearm.R": {"rot": Quaternion(0.696814, 0.094648, 0.098901, 0.704067), "pos": Vector3(0.000000, 0.000000, -0.111899)},
	"DEF-forearm.R.001": {"rot": Quaternion(0.000000, -0.000001, 0.420344, 0.907365), "pos": Vector3(-0.000000, 0.000000, -0.103025)},
	"DEF-forehead.L": {"rot": Quaternion(0.705474, 0.705350, 0.012429, 0.068073), "pos": Vector3(0.033406, 0.186811, -0.134383)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.768527, 0.621028, 0.013521, 0.153323), "pos": Vector3(0.077213, 0.171921, -0.136432)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.937073, 0.345079, 0.048585, 0.021297), "pos": Vector3(0.128433, 0.117073, -0.131074)},
	"DEF-forehead.R": {"rot": Quaternion(0.705474, -0.705350, -0.012429, 0.068073), "pos": Vector3(-0.033406, 0.186812, -0.134383)},
	"DEF-forehead.R.001": {"rot": Quaternion(0.768527, -0.621028, -0.013523, 0.153322), "pos": Vector3(-0.077213, 0.171921, -0.136432)},
	"DEF-forehead.R.002": {"rot": Quaternion(0.937073, -0.345079, -0.048586, 0.021294), "pos": Vector3(-0.128433, 0.117073, -0.131074)},
	"DEF-hand.L": {"rot": Quaternion(0.201028, 0.372929, -0.241939, 0.872913), "pos": Vector3(0.000000, 0.000000, -0.103225)},
	"DEF-hand.R": {"rot": Quaternion(-0.069080, 0.118781, 0.420354, 0.896895), "pos": Vector3(-0.000000, -0.000000, -0.103025)},
	"DEF-jaw": {"rot": Quaternion(-0.417945, 0.007866, -0.000781, 0.908438), "pos": Vector3(-0.001412, 0.043461, -0.128981)},
	"DEF-jaw.L": {"rot": Quaternion(0.284239, 0.167828, 0.039994, 0.943102), "pos": Vector3(0.128630, -0.001028, -0.001755)},
	"DEF-jaw.L.001": {"rot": Quaternion(-0.300665, 0.160914, -0.000706, 0.940057), "pos": Vector3(-0.000000, -0.000000, -0.064419)},
	"DEF-jaw.R": {"rot": Quaternion(0.282317, -0.157213, -0.051404, 0.944954), "pos": Vector3(-0.128630, 0.001028, 0.001755)},
	"DEF-jaw.R.001": {"rot": Quaternion(-0.300664, -0.160915, 0.000706, 0.940057), "pos": Vector3(0.000000, -0.000000, -0.064419)},
	"DEF-jaw_master": {"rot": Quaternion(0.951579, -0.005899, -0.005263, 0.307303), "pos": Vector3(-0.000000, 0.062230, -0.013256)},
	"DEF-lid.B.L": {"rot": Quaternion(0.218207, 0.631949, 0.553127, 0.497068), "pos": Vector3(0.019443, -0.007041, -0.037292)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.106805, -0.129143, 0.017451, 0.985703), "pos": Vector3(-0.000000, -0.000000, -0.009314)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.244232, -0.152326, 0.025420, 0.957341), "pos": Vector3(-0.000000, 0.000000, -0.012215)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.022195, -0.329730, 0.014015, 0.943710), "pos": Vector3(0.000000, 0.000000, -0.014033)},
	"DEF-lid.B.R": {"rot": Quaternion(0.220193, -0.629596, -0.554817, 0.497295), "pos": Vector3(-0.019472, -0.006835, -0.037315)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.106807, 0.129124, -0.017453, 0.985705), "pos": Vector3(0.000000, 0.000000, -0.009314)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.244236, 0.152343, -0.025417, 0.957337), "pos": Vector3(0.000000, -0.000000, -0.012215)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.022208, 0.329727, -0.014020, 0.943711), "pos": Vector3(0.000000, -0.000000, -0.014034)},
	"DEF-lid.T.L": {"rot": Quaternion(0.588285, -0.005527, -0.386481, 0.710298), "pos": Vector3(-0.020122, -0.000972, -0.032158)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.143611, -0.359293, -0.034837, 0.921450), "pos": Vector3(0.000000, -0.000000, -0.010934)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.170076, -0.198952, -0.033700, 0.964550), "pos": Vector3(-0.000000, -0.000000, -0.015901)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.245793, -0.316469, -0.000145, 0.916206), "pos": Vector3(-0.000000, -0.000000, -0.010806)},
	"DEF-lid.T.R": {"rot": Quaternion(0.590836, 0.005275, 0.386905, 0.707948), "pos": Vector3(0.020087, -0.000717, -0.032186)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.143621, 0.359291, 0.034833, 0.921450), "pos": Vector3(0.000000, 0.000000, -0.010934)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.170054, 0.198912, 0.033698, 0.964562), "pos": Vector3(0.000000, 0.000000, -0.015901)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.245806, 0.316513, 0.000152, 0.916187), "pos": Vector3(-0.000000, -0.000000, -0.010806)},
	"DEF-lip.B.L": {"rot": Quaternion(-0.479803, -0.415624, 0.441012, 0.634471), "pos": Vector3(-0.000000, 0.197781, 0.067229)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.085826, 0.159529, -0.029633, 0.983009), "pos": Vector3(0.000000, -0.000000, -0.017589)},
	"DEF-lip.B.R": {"rot": Quaternion(-0.479802, 0.415619, -0.441013, 0.634475), "pos": Vector3(-0.000000, 0.197781, 0.067229)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.085820, -0.159530, 0.029632, 0.983009), "pos": Vector3(0.000000, 0.000000, -0.017589)},
	"DEF-lip.T.L": {"rot": Quaternion(-0.635532, -0.407513, 0.380239, 0.534276), "pos": Vector3(-0.000000, 0.205210, 0.049826)},
	"DEF-lip.T.L.001": {"rot": Quaternion(0.000499, 0.194700, 0.081703, 0.977454), "pos": Vector3(0.000000, 0.000000, -0.018825)},
	"DEF-lip.T.R": {"rot": Quaternion(-0.635526, 0.407511, -0.380245, 0.534281), "pos": Vector3(-0.000000, 0.205210, 0.049826)},
	"DEF-lip.T.R.001": {"rot": Quaternion(0.000482, -0.194712, -0.081706, 0.977451), "pos": Vector3(-0.000000, 0.000000, -0.018825)},
	"DEF-nose": {"rot": Quaternion(0.975797, -0.000000, -0.000002, 0.218677), "pos": Vector3(-0.000000, 0.188196, -0.042009)},
	"DEF-nose.001": {"rot": Quaternion(-0.143655, 0.000003, -0.000001, 0.989628), "pos": Vector3(0.000000, -0.000000, -0.026823)},
	"DEF-nose.002": {"rot": Quaternion(-0.969683, 0.000001, -0.000003, 0.244365), "pos": Vector3(-0.000000, 0.223598, 0.009057)},
	"DEF-nose.003": {"rot": Quaternion(0.257626, -0.000005, -0.000001, 0.966245), "pos": Vector3(-0.000000, 0.000000, -0.018719)},
	"DEF-nose.004": {"rot": Quaternion(0.995796, 0.000001, 0.000004, 0.091597), "pos": Vector3(-0.000000, 0.202331, 0.033243)},
	"DEF-nose.L": {"rot": Quaternion(-0.000049, 0.008011, 0.177226, 0.984138), "pos": Vector3(0.000000, -0.000000, -0.054548)},
	"DEF-nose.L.001": {"rot": Quaternion(-0.134873, 0.498773, -0.815434, 0.260963), "pos": Vector3(0.020281, 0.192221, 0.028738)},
	"DEF-nose.R": {"rot": Quaternion(-0.000050, -0.008009, -0.177225, 0.984138), "pos": Vector3(0.000000, 0.000000, -0.054548)},
	"DEF-nose.R.001": {"rot": Quaternion(-0.134872, -0.498774, 0.815434, 0.260962), "pos": Vector3(-0.020281, 0.192221, 0.028738)},
	"DEF-palm.01.L": {"rot": Quaternion(0.012482, 0.073815, -0.735519, 0.673355), "pos": Vector3(-0.002439, 0.013469, -0.022886)},
	"DEF-palm.01.R": {"rot": Quaternion(0.012482, -0.073815, 0.735519, 0.673355), "pos": Vector3(0.002439, 0.013470, -0.022886)},
	"DEF-palm.02.L": {"rot": Quaternion(-0.003358, -0.008756, -0.740178, 0.672345), "pos": Vector3(-0.005717, 0.000294, -0.026009)},
	"DEF-palm.02.R": {"rot": Quaternion(-0.003358, 0.008756, 0.740178, 0.672345), "pos": Vector3(0.005717, 0.000294, -0.026009)},
	"DEF-palm.03.L": {"rot": Quaternion(-0.026702, -0.051861, -0.705052, 0.706752), "pos": Vector3(-0.006327, -0.012324, -0.025456)},
	"DEF-palm.03.R": {"rot": Quaternion(-0.026702, 0.051861, 0.705052, 0.706752), "pos": Vector3(0.006327, -0.012324, -0.025456)},
	"DEF-palm.04.L": {"rot": Quaternion(-0.035085, -0.079435, -0.741244, 0.665595), "pos": Vector3(-0.005608, -0.024621, -0.023180)},
	"DEF-palm.04.R": {"rot": Quaternion(-0.035085, 0.079435, 0.741244, 0.665594), "pos": Vector3(0.005608, -0.024620, -0.023180)},
	"DEF-pelvis.L": {"rot": Quaternion(-0.205480, -0.213097, 0.923160, 0.245240), "pos": Vector3(0.000000, 0.000000, -0.000000)},
	"DEF-pelvis.R": {"rot": Quaternion(-0.157785, 0.224842, -0.930623, 0.241849), "pos": Vector3(-0.000000, 0.000000, -0.000000)},
	"DEF-shin.L": {"rot": Quaternion(0.655953, -0.032029, 0.166551, 0.735501), "pos": Vector3(-0.000000, 0.000000, -0.237293)},
	"DEF-shin.L.001": {"rot": Quaternion(0.000000, -0.000000, 0.068946, 0.997620), "pos": Vector3(-0.000000, 0.000000, -0.216158)},
	"DEF-shin.R": {"rot": Quaternion(0.552345, -0.188437, -0.313669, 0.749012), "pos": Vector3(-0.000000, 0.000000, -0.245053)},
	"DEF-shin.R.001": {"rot": Quaternion(-0.000000, 0.000000, 0.188343, 0.982103), "pos": Vector3(0.000000, -0.000000, -0.226804)},
	"DEF-shoulder.L": {"rot": Quaternion(-0.419731, -0.570614, 0.417924, 0.568828), "pos": Vector3(0.031613, 0.003481, -0.116074)},
	"DEF-shoulder.R": {"rot": Quaternion(-0.417924, 0.568828, -0.419730, 0.570614), "pos": Vector3(-0.024920, 0.009462, -0.089972)},
	"DEF-spine": {"rot": Quaternion(-0.590703, -0.030493, -0.157253, 0.790830), "pos": Vector3(0.022900, 0.509540, 0.628011)},
	"DEF-spine.001": {"rot": Quaternion(-0.474479, -0.066268, 0.007386, 0.877738), "pos": Vector3(0.000000, -0.000000, -0.241954)},
	"DEF-spine.002": {"rot": Quaternion(-0.210689, 0.113834, -0.015902, 0.970772), "pos": Vector3(-0.000000, -0.000000, -0.157281)},
	"DEF-spine.003": {"rot": Quaternion(-0.152009, -0.041210, 0.140902, 0.977416), "pos": Vector3(-0.000000, 0.000000, -0.107208)},
	"DEF-spine.004": {"rot": Quaternion(0.428010, -0.061838, -0.108999, 0.895043), "pos": Vector3(-0.000000, 0.000000, -0.106622)},
	"DEF-spine.005": {"rot": Quaternion(-0.017590, 0.008575, 0.443678, 0.895973), "pos": Vector3(-0.000000, 0.000000, -0.067408)},
	"DEF-spine.006": {"rot": Quaternion(0.089873, 0.362980, 0.300482, 0.877427), "pos": Vector3(-0.000000, 0.000000, -0.067707)},
	"DEF-teeth.B": {"rot": Quaternion(0.879993, -0.000878, -0.007931, 0.474919), "pos": Vector3(-0.002310, -0.054238, -0.137518)},
	"DEF-teeth.T": {"rot": Quaternion(-0.722389, 0.000155, 0.000581, 0.691486), "pos": Vector3(-0.000000, 0.191616, 0.037774)},
	"DEF-temple.L": {"rot": Quaternion(-0.995009, -0.010780, -0.093291, 0.033732), "pos": Vector3(0.141544, 0.067052, -0.081631)},
	"DEF-temple.R": {"rot": Quaternion(-0.995009, 0.010780, 0.093291, 0.033732), "pos": Vector3(-0.141544, 0.067053, -0.081631)},
	"DEF-thigh.L": {"rot": Quaternion(-0.070738, 0.083829, -0.267286, 0.957354), "pos": Vector3(0.144665, 0.116834, -0.147481)},
	"DEF-thigh.L.001": {"rot": Quaternion(-0.000000, 0.000000, 0.249421, 0.968395), "pos": Vector3(-0.000000, 0.000000, -0.237294)},
	"DEF-thigh.R": {"rot": Quaternion(-0.044936, -0.014704, 0.244666, 0.968454), "pos": Vector3(-0.099036, 0.066949, -0.166993)},
	"DEF-thigh.R.001": {"rot": Quaternion(-0.000000, -0.000000, -0.337537, 0.941312), "pos": Vector3(0.000000, 0.000000, -0.245053)},
	"DEF-thumb.01.L": {"rot": Quaternion(-0.029086, 0.137754, -0.715894, 0.683866), "pos": Vector3(0.000176, 0.013891, 0.002320)},
	"DEF-thumb.01.R": {"rot": Quaternion(-0.029086, -0.137754, 0.715894, 0.683867), "pos": Vector3(-0.000176, 0.013891, 0.002319)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.120067, -0.034640, -0.061799, 0.990235), "pos": Vector3(0.000000, -0.000000, -0.084529)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.120069, 0.034639, 0.061799, 0.990235), "pos": Vector3(-0.000000, 0.000000, -0.085118)},
	"DEF-thumb.03.L": {"rot": Quaternion(-0.018314, -0.020819, 0.017475, 0.999463), "pos": Vector3(-0.000000, -0.000000, -0.030618)},
	"DEF-thumb.03.R": {"rot": Quaternion(-0.018315, 0.020816, -0.017475, 0.999463), "pos": Vector3(-0.000000, -0.000000, -0.030831)},
	"DEF-toe.L": {"rot": Quaternion(-0.000118, -0.186329, -0.982487, 0.000073), "pos": Vector3(0.000000, 0.000000, -0.126640)},
	"DEF-toe.R": {"rot": Quaternion(0.000031, -0.186711, -0.982415, 0.000045), "pos": Vector3(-0.000000, -0.000000, -0.126673)},
	"DEF-tongue": {"rot": Quaternion(0.925328, -0.001112, -0.007826, 0.379084), "pos": Vector3(-0.002086, -0.045672, -0.126140)},
	"DEF-tongue.001": {"rot": Quaternion(-0.179159, -0.000001, -0.000000, 0.983820), "pos": Vector3(-0.000000, -0.000000, -0.023759)},
	"DEF-tongue.002": {"rot": Quaternion(-0.355395, -0.000002, 0.000000, 0.934716), "pos": Vector3(-0.000000, -0.000000, -0.031542)},
	"DEF-upper_arm.L": {"rot": Quaternion(-0.657006, -0.234849, -0.521461, 0.491189), "pos": Vector3(-0.001883, -0.032048, -0.114957)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(-0.000000, -0.000000, -0.095918, 0.995389), "pos": Vector3(0.000000, 0.000000, -0.113815)},
	"DEF-upper_arm.R": {"rot": Quaternion(-0.506068, 0.524880, 0.425816, 0.535796), "pos": Vector3(-0.000133, -0.030747, -0.114874)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(0.000001, 0.000000, 0.100508, 0.994936), "pos": Vector3(0.000000, -0.000000, -0.111899)},
}


## Postura base (dicionario osso -> {"rot","pos"}) para o palco aplicar.
func base_pose() -> Dictionary:
	return BASE_POSE


## Especificacao completa da pose para o Menu V2 consumir.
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
		"focus_frames": Vector2i(FOCUS_START, FOCUS_END),
		"cycle_hz": CYCLE_HZ,
		"cycle_period": CYCLE_PERIOD,
		"piece_thrust": PIECE_THRUST,
		"bones": bone_names(),
	}
