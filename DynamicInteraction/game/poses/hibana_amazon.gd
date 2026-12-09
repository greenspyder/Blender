extends RefCounted
## Menu V2 pose: amazon — Hibana por cima (amazona / vaginal).
##
## Fonte: blender-models/hibana_amazon.blend, acao kat.001, armature rig.002.
## Frames de foco 680-699 (range de render da cena, 20 frames): um ciclo de
## balanco completo, medido na matriz avaliada (pb.matrix). Tudo keyframed —
## sem fisica, mola, driver, shape keys, soft body ou cloth em body.011.
## A replicacao no Godot e um movimento secundario travado no ciclo.
##
## A pose: ela por cima, tronco inclinado para frente, maos apoiadas abertas
## ao lado do corpo, pernas dobradas com os pes baixos, quadril em balanco
## vertical. A peca (penis.001, RIG-Armature.001) esta engajada e acompanha
## o balanco do quadril. A boca move junto com a cabeca; nao foi medido um
## angulo local de abertura de boca proprio desta pose (o valor de ~10 deg
## do blow nao se transfere para ca).
##
## Ciclo: 20 frames a 24 fps = 1,2 Hz (periodo 0,833 s). Picos de hips Z em
## f670 e f690. Na janela, o quadril sobe de 0,513 m (f680) a 0,624 m (f690)
## e volta a 0,518 m (f699) — balanco quase senoidal.
## Quadril (hips): rotX 31,3 deg, rotY 17,1 deg (rolagem lateral), locZ 111 mm
## (sobe/desce), locX 157 mm, locY 30 mm. Pico de locZ em f690, pico de rotX
## em f692.
## Peitos (DEF-breast.L/R): rotX ~28,6-28,7 deg, locX ~200-209 mm, locZ
## ~59-63 mm; o pico de locZ cai em f692 (+2 frames depois do quadril) e o
## pico de rotX em f682.
## Nadegas (DEF-ass.L/R): locZ L 130 mm / R 235 mm (assimetria medida no
## source — o lado R se move mais no balanco), locX ~138-156 mm; pico de
## locZ em f691 (+1 frame). A rotacao em Euler das nadegas nao e confiavel
## (volta de angulo), por isso as nadegas sao dirigidas so por translacao.
## Peca: ponta do penis.001 move 53 mm em X e 59 mm em Z na janela, em fase
## com o quadril (pico em f690), ~0,08 m abaixo do quadril — engajada.
##
## Eixos: medicao do Blender em espaco de mundo, mapeada para o espaco do
## esqueleto do Godot (Blender X -> Godot X lateral; Blender Y -> Godot Z
## profundidade; Blender Z -> Godot Y altura), mesma convencao do ride.
##
## Peca: o penis novo do agente 2 (penis.001 do hibana_blow),
## res://assets/penis_hibana.glb, engajado na ancora vaginal da Hibana
## (adult_interaction.HIBANA_ANCHORS["vaginal"]).
## Lineart: malha bakada do Line Art do agente 3, seguida pelo rig.
## Este arquivo nao carrega nenhum dos dois (sao verificados com
## ResourceLoader.exists); o Menu V2 os resolve na integracao.

const POSE_ID := "amazon"
const POSE_NAME := "Amazona (por cima)"
const PRIMARY_ZONE := "vaginal"
const CHARACTER := "hibana"

## Frames de foco no hibana_amazon.blend (um ciclo de balanco).
const FOCUS_START := 680
const FOCUS_END := 699
const CYCLE_FRAMES := 20
const CYCLE_FPS := 24.0
const CYCLE_HZ := 1.2
const CYCLE_PERIOD := 1.0 / CYCLE_HZ

## Enquadramento adaptado da estacao traseira ("rear" legada): base 6
## (ajoelhada), zoom 1,00, reach 0,60, altura 0,10, chao 0,10, push 0,090,
## pull 0,50, shift 0,03 — mas de frente (a camera do render esta na frente
## da personagem). Verificar no S25; o enquadramento exato do render nao
## foi medido em valores Godot.
const FRAMING := {"base": 6, "zoom": 1.0, "reach": 0.60, "height": 0.10, "floor": 0.10, "push": 0.090, "pull": 0.50, "shift": 0.03, "face": "front", "pose": "amazon"}

const PENIS_PATH := "res://assets/penis_hibana.glb"
const LINEART_PATH := "res://assets/hibana_lineart.glb"
## Chave da ancora vaginal em adult_interaction.HIBANA_ANCHORS.
const ANCHOR_KIND := "vaginal"

## Canais de movimento. Cada canal: osso do esqueleto Godot, amplitude de
## rotacao (radianos, por eixo) e de translacao (metros, por eixo), e a
## fase de pico (em ciclos, 0-1) de cada eixo, medida a partir do inicio
## do ciclo (frame 680). O valor de um eixo e amp * cos(TAU * (fase - pico)):
## maximo na fase de pico medida, minimo meio ciclo depois.
## CORRIGIDO (2026-12-09): os valores sao DESVIOS LOCAIS em relacao a
## postura base (frame 690), ajustados por cosseno aos locais medidos no
## Blender em todos os frames do foco (680-699). Antes eram faixas GLOBAIS
## aplicadas como offsets locais — o que duplicava o movimento do pai e
## deixava de fora os ossos que realmente se movem (pernas, bracos, cadeia
## da coluna). Os canais agora cobrem todos os ossos com desvio local
## >4 deg ou >20 mm (30 ossos); o resíduo do ajuste cosseno e <= 2,5 deg
## na maioria, exceto a coluna (DEF-spine 9,9 deg, DEF-spine.001 6,8 deg,
## DEF-spine.002 5,8 deg — o balanco da amazona nao e um cosseno puro).
const CHANNELS := [
	{
		"bone": "DEF-spine", "label": "spine",
		"amp_rot": Vector3(0.26685, 0.01469, 0.15086),
		"peak_rot": Vector3(0.600, 0.603, 0.600),
		"amp_pos": Vector3(0.08090, 0.01909, 0.11724),
		"peak_pos": Vector3(0.013, 0.003, 0.560),
	},
	{
		"bone": "DEF-forearm.R", "label": "forearm_r",
		"amp_rot": Vector3(0.41162, 0.10191, 0.00480),
		"peak_rot": Vector3(0.018, 0.555, 0.033),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00557),
		"peak_pos": Vector3(0.877, 0.237, 0.018),
	},
	{
		"bone": "DEF-shin.R", "label": "shin_r",
		"amp_rot": Vector3(0.40521, 0.14206, 0.00674),
		"peak_rot": Vector3(0.020, 0.120, 0.703),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00571),
		"peak_pos": Vector3(0.395, 0.190, 0.177),
	},
	{
		"bone": "DEF-shin.L", "label": "shin_l",
		"amp_rot": Vector3(0.37317, 0.15785, 0.09629),
		"peak_rot": Vector3(0.015, 0.512, 0.010),
		"amp_pos": Vector3(0.00000, 0.00000, 0.02420),
		"peak_pos": Vector3(0.083, 0.370, 0.497),
	},
	{
		"bone": "DEF-foot.R", "label": "foot_r",
		"amp_rot": Vector3(0.26414, 0.04634, 0.26126),
		"peak_rot": Vector3(0.520, 0.877, 0.580),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00145),
		"peak_pos": Vector3(0.443, 0.968, 0.135),
	},
	{
		"bone": "DEF-hand.R", "label": "hand_r",
		"amp_rot": Vector3(0.19361, 0.24229, 0.04493),
		"peak_rot": Vector3(0.540, 0.502, 0.892),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00030),
		"peak_pos": Vector3(0.435, 0.000, 0.015),
	},
	{
		"bone": "DEF-hand.L", "label": "hand_l",
		"amp_rot": Vector3(0.02171, 0.29582, 0.07526),
		"peak_rot": Vector3(0.100, 0.600, 0.600),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00045),
		"peak_pos": Vector3(0.440, 0.522, 0.098),
	},
	{
		"bone": "DEF-spine.002", "label": "spine_002",
		"amp_rot": Vector3(0.25854, 0.12965, 0.08444),
		"peak_rot": Vector3(0.945, 0.680, 0.062),
		"amp_pos": Vector3(0.00000, 0.00000, 0.04877),
		"peak_pos": Vector3(0.922, 0.560, 0.470),
	},
	{
		"bone": "DEF-upper_arm.R", "label": "upper_arm_r",
		"amp_rot": Vector3(0.21574, 0.09790, 0.08849),
		"peak_rot": Vector3(0.565, 0.075, 0.562),
		"amp_pos": Vector3(0.00008, 0.00012, 0.00000),
		"peak_pos": Vector3(0.102, 0.598, 0.107),
	},
	{
		"bone": "DEF-thigh.R", "label": "thigh_r",
		"amp_rot": Vector3(0.17477, 0.18138, 0.00246),
		"peak_rot": Vector3(0.147, 0.075, 0.583),
		"amp_pos": Vector3(0.00468, 0.00395, 0.00287),
		"peak_pos": Vector3(0.540, 0.733, 0.065),
	},
	{
		"bone": "DEF-spine.001", "label": "spine_001",
		"amp_rot": Vector3(0.21789, 0.08135, 0.01532),
		"peak_rot": Vector3(0.427, 0.505, 0.022),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00005),
		"peak_pos": Vector3(0.265, 0.725, 0.095),
	},
	{
		"bone": "DEF-foot.L", "label": "foot_l",
		"amp_rot": Vector3(0.14948, 0.11681, 0.08086),
		"peak_rot": Vector3(0.575, 0.995, 0.897),
		"amp_pos": Vector3(0.00000, 0.00000, 0.01709),
		"peak_pos": Vector3(0.158, 0.537, 0.490),
	},
	{
		"bone": "DEF-forearm.L", "label": "forearm_l",
		"amp_rot": Vector3(0.18726, 0.01438, 0.01165),
		"peak_rot": Vector3(0.098, 0.598, 0.598),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00126),
		"peak_pos": Vector3(0.907, 0.980, 0.098),
	},
	{
		"bone": "DEF-ass.R", "label": "ass_r",
		"amp_rot": Vector3(0.10382, 0.08698, 0.12273),
		"peak_rot": Vector3(0.375, 0.077, 0.532),
		"amp_pos": Vector3(0.00499, 0.00411, 0.00278),
		"peak_pos": Vector3(0.537, 0.725, 0.080),
	},
	{
		"bone": "DEF-thigh.R.001", "label": "thigh_r_001",
		"amp_rot": Vector3(0.00000, 0.00000, 0.13780),
		"peak_rot": Vector3(0.547, 0.025, 0.095),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00571),
		"peak_pos": Vector3(0.040, 0.550, 0.177),
	},
	{
		"bone": "DEF-shin.R.001", "label": "shin_r_001",
		"amp_rot": Vector3(0.00000, 0.00000, 0.11883),
		"peak_rot": Vector3(0.498, 0.562, 0.573),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00145),
		"peak_pos": Vector3(0.645, 0.575, 0.135),
	},
	{
		"bone": "DEF-thigh.L", "label": "thigh_l",
		"amp_rot": Vector3(0.13495, 0.09752, 0.04502),
		"peak_rot": Vector3(0.320, 0.190, 0.502),
		"amp_pos": Vector3(0.00177, 0.00971, 0.00913),
		"peak_pos": Vector3(0.573, 0.542, 0.118),
	},
	{
		"bone": "DEF-spine.004", "label": "spine_004",
		"amp_rot": Vector3(0.11208, 0.02480, 0.01249),
		"peak_rot": Vector3(0.098, 0.157, 0.100),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00011),
		"peak_pos": Vector3(0.537, 0.955, 0.603),
	},
	{
		"bone": "DEF-spine.003", "label": "spine_003",
		"amp_rot": Vector3(0.02608, 0.07558, 0.01129),
		"peak_rot": Vector3(0.340, 0.107, 0.110),
		"amp_pos": Vector3(0.00000, 0.00000, 0.03359),
		"peak_pos": Vector3(0.420, 0.547, 0.157),
	},
	{
		"bone": "DEF-ass.L", "label": "ass_l",
		"amp_rot": Vector3(0.11178, 0.04727, 0.09064),
		"peak_rot": Vector3(0.252, 0.552, 0.845),
		"amp_pos": Vector3(0.00170, 0.00986, 0.00930),
		"peak_pos": Vector3(0.583, 0.542, 0.122),
	},
	{
		"bone": "DEF-thigh.L.001", "label": "thigh_l_001",
		"amp_rot": Vector3(0.00000, 0.00000, 0.02388),
		"peak_rot": Vector3(0.470, 0.900, 0.907),
		"amp_pos": Vector3(0.00000, 0.00000, 0.02420),
		"peak_pos": Vector3(0.500, 0.490, 0.497),
	},
	{
		"bone": "DEF-spine.006", "label": "spine_006",
		"amp_rot": Vector3(0.04372, 0.08341, 0.05306),
		"peak_rot": Vector3(0.453, 0.640, 0.705),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00133),
		"peak_pos": Vector3(0.733, 0.583, 0.137),
	},
	{
		"bone": "DEF-breast.L", "label": "breast_l",
		"amp_rot": Vector3(0.00018, 0.01596, 0.08361),
		"peak_rot": Vector3(0.405, 0.098, 0.107),
		"amp_pos": Vector3(0.00006, 0.00051, 0.00024),
		"peak_pos": Vector3(0.600, 0.100, 0.600),
	},
	{
		"bone": "DEF-breast.R", "label": "breast_r",
		"amp_rot": Vector3(0.00728, 0.00845, 0.07549),
		"peak_rot": Vector3(0.603, 0.087, 0.105),
		"amp_pos": Vector3(0.00006, 0.00035, 0.00015),
		"peak_pos": Vector3(0.600, 0.100, 0.600),
	},
	{
		"bone": "DEF-shin.L.001", "label": "shin_l_001",
		"amp_rot": Vector3(0.00000, 0.00000, 0.05111),
		"peak_rot": Vector3(0.522, 0.532, 0.705),
		"amp_pos": Vector3(0.00000, 0.00000, 0.01709),
		"peak_pos": Vector3(0.090, 0.720, 0.490),
	},
	{
		"bone": "DEF-upper_arm.L", "label": "upper_arm_l",
		"amp_rot": Vector3(0.07240, 0.01369, 0.01431),
		"peak_rot": Vector3(0.595, 0.105, 0.087),
		"amp_pos": Vector3(0.00008, 0.00011, 0.00001),
		"peak_pos": Vector3(0.102, 0.098, 0.598),
	},
	{
		"bone": "DEF-pelvis.R", "label": "pelvis_r",
		"amp_rot": Vector3(0.04255, 0.02331, 0.01814),
		"peak_rot": Vector3(0.600, 0.100, 0.100),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos": Vector3(0.250, 0.512, 0.812),
	},
	{
		"bone": "DEF-pelvis.L", "label": "pelvis_l",
		"amp_rot": Vector3(0.01994, 0.03757, 0.01976),
		"peak_rot": Vector3(0.603, 0.600, 0.600),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos": Vector3(0.442, 0.527, 0.905),
	},
	{
		"bone": "DEF-spine.005", "label": "spine_005",
		"amp_rot": Vector3(0.00090, 0.00035, 0.05986),
		"peak_rot": Vector3(0.167, 0.365, 0.698),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00124),
		"peak_pos": Vector3(0.917, 0.943, 0.135),
	},
	{
		"bone": "DEF-forearm.R.001", "label": "forearm_r_001",
		"amp_rot": Vector3(0.00000, 0.00000, 0.04227),
		"peak_rot": Vector3(0.285, 0.670, 0.868),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00030),
		"peak_pos": Vector3(0.328, 0.527, 0.015),
	},

]

## Fase do ciclo de balanco (0-1) para o tempo t em segundos.
func cycle_phase(t: float) -> float:
	return fposmod(t * CYCLE_HZ, 1.0)

## Fase da postura base (frame 690, meio do foco 680-699) dentro do ciclo.
## Os canais sao desvios em relacao a base: em cycle_phase == BASE_PHASE o
## desvio tem de ser zero, senao a base seria contada duas vezes.
const BASE_PHASE := 0.5

func _chan(phase: float, amp: float, peak: float) -> float:
	return amp * cos(TAU * (phase - peak))

func _chan_dev(phase: float, amp: float, peak: float) -> float:
	return _chan(phase, amp, peak) - _chan(BASE_PHASE, amp, peak)

## Amostra do movimento no tempo t (segundos): {nome do osso: {"rot": Vector3
## (radianos), "pos": Vector3 (metros)}}. Offsets em torno da pose base da
## amazona, no espaco do esqueleto. O integrador aplica com
## Skeleton3D.set_bone_pose_rotation/position (ou soma ao pose do Active Body).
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
		out[ch["bone"]] = {"rot": rot, "pos": pos}
	return out

## Ossos dirigidos por esta pose, na ordem dos canais.
func bone_names() -> Array:
	var out: Array = []
	for ch in CHANNELS:
		out.append(ch["bone"])
	return out

## A peca nova (agente 2) ja esta no projeto?
func penis_available() -> bool:
	return ResourceLoader.exists(PENIS_PATH)

## A lineart bakada (agente 3) ja esta no projeto?
func lineart_available() -> bool:
	return ResourceLoader.exists(LINEART_PATH)

## Postura base medida no Blender (frame 690, meio do foco 680-699),
## no espaco do esqueleto Godot (rot como Quaternion, pos como Vector3).
## Conversao CORRIGIDA: local = G[pai Godot]^-1 * G[osso], com o offset
## de cena removido so por translacao e a raiz Godot em repouso como pai
## do DEF-spine; um unico frame (nao media) para a hierarquia ficar
## consistente; ordem (w,x,y,z) do construtor mathutils corrigida.
## O palco aplica antes do movimento; o movimento (sample) soma POR CIMA
## desta postura (nao por cima da T-pose).
const BASE_POSE := {
	"DEF-ass.L": {"rot": Quaternion(0.890949, -0.338185, -0.255755, 0.162575), "pos": Vector3(0.202611, 0.048706, -0.069039)},
	"DEF-ass.R": {"rot": Quaternion(0.927193, 0.328068, 0.049159, 0.173978), "pos": Vector3(-0.118707, 0.051426, -0.070664)},
	"DEF-breast.L": {"rot": Quaternion(0.053065, -0.960630, 0.269907, 0.039050), "pos": Vector3(0.090414, -0.047412, -0.102490)},
	"DEF-breast.R": {"rot": Quaternion(0.001347, -0.961830, 0.272171, 0.028368), "pos": Vector3(-0.090618, -0.047182, -0.101793)},
	"DEF-brow.B.L": {"rot": Quaternion(0.041209, 0.506386, -0.563884, 0.651084), "pos": Vector3(0.129346, 0.151677, -0.072531)},
	"DEF-brow.B.L.001": {"rot": Quaternion(-0.229541, 0.013934, -0.003130, 0.973194), "pos": Vector3(0.000000, 0.000000, -0.036369)},
	"DEF-brow.B.L.002": {"rot": Quaternion(-0.258753, 0.051261, -0.007959, 0.964550), "pos": Vector3(-0.000000, -0.000000, -0.037034)},
	"DEF-brow.B.L.003": {"rot": Quaternion(-0.197361, 0.070552, -0.004239, 0.977780), "pos": Vector3(0.000000, -0.000000, -0.021216)},
	"DEF-brow.B.L.004": {"rot": Quaternion(-0.432921, 0.894433, -0.111879, 0.007151), "pos": Vector3(0.034099, 0.190799, -0.077045)},
	"DEF-brow.B.R": {"rot": Quaternion(0.041211, -0.506385, 0.563886, 0.651083), "pos": Vector3(-0.129346, 0.151677, -0.072531)},
	"DEF-brow.B.R.001": {"rot": Quaternion(-0.229543, -0.013932, 0.003130, 0.973194), "pos": Vector3(0.000000, -0.000000, -0.036369)},
	"DEF-brow.B.R.002": {"rot": Quaternion(-0.258753, -0.051269, 0.007961, 0.964549), "pos": Vector3(-0.000000, 0.000000, -0.037034)},
	"DEF-brow.B.R.003": {"rot": Quaternion(-0.197356, -0.070540, 0.004237, 0.977782), "pos": Vector3(-0.000000, -0.000000, -0.021216)},
	"DEF-brow.B.R.004": {"rot": Quaternion(-0.432921, -0.894434, 0.111877, 0.007149), "pos": Vector3(-0.034099, 0.190799, -0.077045)},
	"DEF-brow.T.L": {"rot": Quaternion(-0.051945, -0.016592, 0.390876, 0.918827), "pos": Vector3(0.133011, 0.135970, -0.034614)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.646071, 0.189591, 0.312789, 0.669933), "pos": Vector3(0.138174, 0.129980, -0.106795)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.220143, 0.256121, 0.002708, 0.941240), "pos": Vector3(0.000000, -0.000000, -0.092054)},
	"DEF-brow.T.L.003": {"rot": Quaternion(0.791850, 0.554800, 0.218505, 0.132009), "pos": Vector3(0.031680, 0.210695, -0.102509)},
	"DEF-brow.T.R": {"rot": Quaternion(-0.051945, 0.016593, -0.390876, 0.918827), "pos": Vector3(-0.133011, 0.135970, -0.034614)},
	"DEF-brow.T.R.001": {"rot": Quaternion(0.646072, -0.189591, -0.312789, 0.669932), "pos": Vector3(-0.138174, 0.129980, -0.106795)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.220139, -0.256120, -0.002709, 0.941241), "pos": Vector3(0.000000, 0.000000, -0.092054)},
	"DEF-brow.T.R.003": {"rot": Quaternion(0.791850, -0.554800, -0.218504, 0.132009), "pos": Vector3(-0.031681, 0.210695, -0.102509)},
	"DEF-cheek.B.L": {"rot": Quaternion(-0.564690, -0.342805, 0.295365, 0.690195), "pos": Vector3(0.035464, 0.203653, 0.062297)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.652891, 0.079145, -0.000207, 0.753305), "pos": Vector3(0.000000, 0.000000, -0.119045)},
	"DEF-cheek.B.R": {"rot": Quaternion(-0.564690, 0.342805, -0.295365, 0.690196), "pos": Vector3(-0.035465, 0.203653, 0.062297)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.652891, -0.079147, 0.000206, 0.753305), "pos": Vector3(0.000000, -0.000000, -0.119045)},
	"DEF-cheek.T.L": {"rot": Quaternion(0.809959, -0.417362, 0.361994, 0.196814), "pos": Vector3(0.133011, 0.135970, -0.034614)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.367914, 0.499026, -0.008667, 0.784562), "pos": Vector3(0.000000, -0.000000, -0.077669)},
	"DEF-cheek.T.R": {"rot": Quaternion(0.809958, 0.417363, -0.361994, 0.196816), "pos": Vector3(-0.133011, 0.135970, -0.034614)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.367915, -0.499023, 0.008669, 0.784563), "pos": Vector3(0.000000, -0.000000, -0.077668)},
	"DEF-chin": {"rot": Quaternion(-0.686112, -0.002610, 0.003150, 0.727484), "pos": Vector3(-0.000074, -0.002982, -0.186816)},
	"DEF-chin.001": {"rot": Quaternion(-0.531576, 0.000001, -0.000001, 0.847011), "pos": Vector3(0.000000, 0.000000, -0.024078)},
	"DEF-chin.L": {"rot": Quaternion(-0.487963, 0.271544, -0.002501, 0.829548), "pos": Vector3(-0.000000, -0.000000, -0.092666)},
	"DEF-chin.R": {"rot": Quaternion(-0.487965, -0.271544, 0.002500, 0.829547), "pos": Vector3(-0.000000, 0.000000, -0.092666)},
	"DEF-ear.L": {"rot": Quaternion(-0.008589, -0.069600, 0.100236, 0.992489), "pos": Vector3(0.142885, 0.057497, 0.014465)},
	"DEF-ear.L.001": {"rot": Quaternion(-0.405762, -0.179805, 0.000283, 0.896118), "pos": Vector3(0.000632, -0.000095, -0.047788)},
	"DEF-ear.L.002": {"rot": Quaternion(-0.874058, -0.373992, 0.003046, 0.310068), "pos": Vector3(0.010854, -0.023143, -0.066999)},
	"DEF-ear.L.003": {"rot": Quaternion(-0.535835, -0.193026, -0.003536, 0.821955), "pos": Vector3(0.000000, 0.000000, -0.043851)},
	"DEF-ear.L.004": {"rot": Quaternion(0.659553, 0.257182, 0.001213, 0.706290), "pos": Vector3(0.011221, -0.028631, -0.000071)},
	"DEF-ear.R": {"rot": Quaternion(-0.007892, 0.068789, -0.103385, 0.992228), "pos": Vector3(-0.142885, 0.057497, 0.014465)},
	"DEF-ear.R.001": {"rot": Quaternion(-0.407207, 0.179160, 0.002606, 0.895588), "pos": Vector3(-0.000698, -0.000194, -0.047787)},
	"DEF-ear.R.002": {"rot": Quaternion(-0.875526, 0.371483, -0.001851, 0.308952), "pos": Vector3(-0.010802, -0.023343, -0.066938)},
	"DEF-ear.R.003": {"rot": Quaternion(-0.535838, 0.193024, 0.003538, 0.821953), "pos": Vector3(-0.000000, -0.000000, -0.043851)},
	"DEF-ear.R.004": {"rot": Quaternion(0.659650, -0.254644, 0.000783, 0.707119), "pos": Vector3(-0.011043, -0.028701, 0.000001)},
	"DEF-eye.L": {"rot": Quaternion(0.037970, 0.690509, -0.722246, 0.010761), "pos": Vector3(0.061067, 0.135130, -0.044141)},
	"DEF-eye.R": {"rot": Quaternion(0.040332, -0.688314, 0.724251, 0.007579), "pos": Vector3(-0.059313, 0.141235, -0.043843)},
	"DEF-eye_iris.L": {"rot": Quaternion(-0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(0.000016, 0.000013, -0.037543)},
	"DEF-eye_iris.R": {"rot": Quaternion(-0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000048, -0.000118, -0.033832)},
	"DEF-eye_master.L": {"rot": Quaternion(-0.002370, -0.022707, 0.000010, 0.999739), "pos": Vector3(-0.000000, 0.000000, 0.000000)},
	"DEF-eye_master.R": {"rot": Quaternion(-0.003534, 0.026067, -0.000106, 0.999654), "pos": Vector3(-0.000000, 0.000000, -0.000000)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.128512, -0.044916, 0.011999, 0.990618), "pos": Vector3(-0.000689, 0.000216, -0.070383)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.141117, 0.036036, -0.013706, 0.989242), "pos": Vector3(0.004242, 0.003760, -0.086606)},
	"DEF-f_index.02.L": {"rot": Quaternion(0.111573, -0.015073, -0.001199, 0.993641), "pos": Vector3(0.000000, -0.000000, -0.050266)},
	"DEF-f_index.02.R": {"rot": Quaternion(0.197015, 0.009273, -0.028929, 0.979930), "pos": Vector3(-0.000000, 0.000000, -0.050133)},
	"DEF-f_index.03.L": {"rot": Quaternion(0.230359, 0.007036, -0.009427, 0.973035), "pos": Vector3(0.000000, -0.000000, -0.027820)},
	"DEF-f_index.03.R": {"rot": Quaternion(0.312052, -0.006274, 0.009976, 0.949992), "pos": Vector3(0.000000, -0.000000, -0.027778)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.063702, 0.057248, 0.070811, 0.993806), "pos": Vector3(0.000114, -0.000437, -0.071178)},
	"DEF-f_middle.01.R": {"rot": Quaternion(0.074597, -0.064385, -0.070557, 0.992629), "pos": Vector3(0.005967, 0.002743, -0.086032)},
	"DEF-f_middle.02.L": {"rot": Quaternion(0.128644, -0.027892, -0.025115, 0.990980), "pos": Vector3(0.000000, -0.000000, -0.059842)},
	"DEF-f_middle.02.R": {"rot": Quaternion(0.214333, 0.023415, -0.007356, 0.976452), "pos": Vector3(-0.000000, 0.000000, -0.059683)},
	"DEF-f_middle.03.L": {"rot": Quaternion(0.221078, 0.009914, 0.025555, 0.974871), "pos": Vector3(0.000000, -0.000000, -0.025097)},
	"DEF-f_middle.03.R": {"rot": Quaternion(0.303034, -0.012008, -0.024610, 0.952586), "pos": Vector3(-0.000000, 0.000000, -0.025058)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(0.032004, 0.147956, 0.063841, 0.986412), "pos": Vector3(0.000750, 0.000036, -0.072485)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(0.041715, -0.154817, -0.062520, 0.985080), "pos": Vector3(0.008420, 0.004310, -0.087798)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(0.119286, 0.050610, 0.029263, 0.991137), "pos": Vector3(-0.000000, -0.000000, -0.044291)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(0.202453, -0.059129, -0.055316, 0.975939), "pos": Vector3(-0.000000, 0.000000, -0.044174)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(0.212473, 0.021523, 0.030600, 0.976450), "pos": Vector3(-0.000000, -0.000000, -0.019656)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(0.294721, -0.023763, -0.028629, 0.954859), "pos": Vector3(0.000000, -0.000000, -0.019622)},
	"DEF-f_ring.01.L": {"rot": Quaternion(0.041020, 0.118805, 0.007549, 0.992041), "pos": Vector3(0.000651, -0.000213, -0.072231)},
	"DEF-f_ring.01.R": {"rot": Quaternion(0.051112, -0.124791, -0.006580, 0.990844), "pos": Vector3(0.006752, 0.004345, -0.087027)},
	"DEF-f_ring.02.L": {"rot": Quaternion(0.119551, 0.006799, 0.000565, 0.992805), "pos": Vector3(-0.000000, 0.000000, -0.060173)},
	"DEF-f_ring.02.R": {"rot": Quaternion(0.204340, -0.013109, -0.030598, 0.978334), "pos": Vector3(-0.000000, 0.000000, -0.060013)},
	"DEF-f_ring.03.L": {"rot": Quaternion(0.221932, 0.018840, 0.061553, 0.972935), "pos": Vector3(-0.000000, -0.000000, -0.023740)},
	"DEF-f_ring.03.R": {"rot": Quaternion(0.303781, -0.023853, -0.059699, 0.950570), "pos": Vector3(0.000000, -0.000000, -0.023699)},
	"DEF-foot.L": {"rot": Quaternion(-0.532999, -0.101724, 0.090431, 0.835097), "pos": Vector3(-0.000000, 0.000000, -0.221440)},
	"DEF-foot.R": {"rot": Quaternion(-0.691515, 0.260932, 0.030918, 0.672878), "pos": Vector3(0.000000, -0.000000, -0.169407)},
	"DEF-forearm.L": {"rot": Quaternion(0.403927, -0.030428, -0.046782, 0.913087), "pos": Vector3(-0.000000, -0.000000, -0.082354)},
	"DEF-forearm.L.001": {"rot": Quaternion(-0.000000, -0.000000, -0.312375, 0.949959), "pos": Vector3(0.000000, 0.000000, -0.098234)},
	"DEF-forearm.R": {"rot": Quaternion(0.584805, -0.138922, -0.179012, 0.778883), "pos": Vector3(-0.000000, 0.000000, -0.095199)},
	"DEF-forearm.R.001": {"rot": Quaternion(0.000001, -0.000000, -0.307476, 0.951556), "pos": Vector3(0.000000, 0.000000, -0.082219)},
	"DEF-forehead.L": {"rot": Quaternion(0.705477, 0.705351, 0.012410, 0.068031), "pos": Vector3(0.037004, 0.207013, -0.148972)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.768541, 0.621030, 0.013486, 0.153246), "pos": Vector3(0.085530, 0.190513, -0.151243)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.937076, 0.345079, 0.048548, 0.021278), "pos": Vector3(0.142267, 0.129733, -0.145304)},
	"DEF-forehead.R": {"rot": Quaternion(0.705478, -0.705350, -0.012410, 0.068031), "pos": Vector3(-0.037004, 0.207013, -0.148972)},
	"DEF-forehead.R.001": {"rot": Quaternion(0.768542, -0.621030, -0.013485, 0.153244), "pos": Vector3(-0.085530, 0.190512, -0.151243)},
	"DEF-forehead.R.002": {"rot": Quaternion(0.937076, -0.345079, -0.048549, 0.021278), "pos": Vector3(-0.142267, 0.129733, -0.145304)},
	"DEF-hand.L": {"rot": Quaternion(-0.128750, 0.471480, -0.311695, 0.814847), "pos": Vector3(0.000000, 0.000000, -0.098234)},
	"DEF-hand.R": {"rot": Quaternion(0.003951, -0.090859, -0.307461, 0.947205), "pos": Vector3(0.000000, -0.000000, -0.082219)},
	"DEF-jaw": {"rot": Quaternion(-0.417963, -0.001469, 0.003818, 0.908455), "pos": Vector3(-0.000468, 0.048177, -0.142986)},
	"DEF-jaw.L": {"rot": Quaternion(0.282628, 0.163807, 0.049469, 0.943844), "pos": Vector3(0.142498, 0.001164, -0.000075)},
	"DEF-jaw.L.001": {"rot": Quaternion(-0.300645, 0.160883, -0.000699, 0.940069), "pos": Vector3(-0.000000, -0.000000, -0.071407)},
	"DEF-jaw.R": {"rot": Quaternion(0.283929, -0.160999, -0.041908, 0.944303), "pos": Vector3(-0.142498, -0.001163, 0.000075)},
	"DEF-jaw.R.001": {"rot": Quaternion(-0.300644, -0.160883, 0.000700, 0.940069), "pos": Vector3(0.000000, -0.000000, -0.071407)},
	"DEF-jaw_master": {"rot": Quaternion(0.951609, 0.003805, -0.001504, 0.307285), "pos": Vector3(0.000000, 0.068960, -0.014695)},
	"DEF-lid.B.L": {"rot": Quaternion(0.219550, 0.629921, 0.554632, 0.497374), "pos": Vector3(0.021589, -0.007620, -0.041332)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.106852, -0.129176, 0.017453, 0.985693), "pos": Vector3(0.000000, -0.000000, -0.010319)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.244338, -0.152466, 0.025402, 0.957292), "pos": Vector3(0.000000, -0.000000, -0.013532)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.022251, -0.329834, 0.014030, 0.943672), "pos": Vector3(-0.000000, 0.000000, -0.015546)},
	"DEF-lid.B.R": {"rot": Quaternion(0.216711, -0.628759, -0.553335, 0.501516), "pos": Vector3(-0.019746, -0.007074, -0.037055)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.107204, 0.127986, -0.017622, 0.985807), "pos": Vector3(0.000000, 0.000000, -0.009310)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.244537, 0.151140, -0.025760, 0.957442), "pos": Vector3(-0.000000, -0.000000, -0.012210)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.021413, 0.330373, -0.013725, 0.943508), "pos": Vector3(0.000000, -0.000000, -0.013991)},
	"DEF-lid.T.L": {"rot": Quaternion(0.590502, -0.005429, -0.386571, 0.708407), "pos": Vector3(-0.022235, -0.000848, -0.035674)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.143591, -0.359360, -0.034855, 0.921427), "pos": Vector3(-0.000000, 0.000000, -0.012120)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.170144, -0.199060, -0.033704, 0.964515), "pos": Vector3(0.000000, 0.000000, -0.017615)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.245821, -0.316586, -0.000166, 0.916158), "pos": Vector3(-0.000000, 0.000000, -0.011970)},
	"DEF-lid.T.R": {"rot": Quaternion(0.590280, 0.008120, 0.383136, 0.710429), "pos": Vector3(0.019792, -0.000989, -0.032295)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.143341, 0.359434, 0.034963, 0.921433), "pos": Vector3(-0.000000, -0.000000, -0.010925)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.170146, 0.200126, 0.033879, 0.964288), "pos": Vector3(0.000000, 0.000000, -0.015855)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.246110, 0.316282, -0.000015, 0.916185), "pos": Vector3(0.000000, 0.000000, -0.010797)},
	"DEF-lip.B.L": {"rot": Quaternion(-0.479736, -0.415607, 0.440970, 0.634562), "pos": Vector3(-0.000000, 0.219169, 0.074527)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.085832, 0.159599, -0.029627, 0.982997), "pos": Vector3(-0.000000, -0.000000, -0.019484)},
	"DEF-lip.B.R": {"rot": Quaternion(-0.479735, 0.415605, -0.440971, 0.634564), "pos": Vector3(-0.000000, 0.219169, 0.074527)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.085827, -0.159596, 0.029627, 0.982998), "pos": Vector3(-0.000000, 0.000000, -0.019484)},
	"DEF-lip.T.L": {"rot": Quaternion(-0.635535, -0.407545, 0.380145, 0.534314), "pos": Vector3(-0.000000, 0.227402, 0.055235)},
	"DEF-lip.T.L.001": {"rot": Quaternion(0.000428, 0.194750, 0.081716, 0.977443), "pos": Vector3(-0.000000, -0.000000, -0.020854)},
	"DEF-lip.T.R": {"rot": Quaternion(-0.635536, 0.407545, -0.380145, 0.534314), "pos": Vector3(-0.000000, 0.227402, 0.055235)},
	"DEF-lip.T.R.001": {"rot": Quaternion(0.000431, -0.194750, -0.081716, 0.977443), "pos": Vector3(0.000000, -0.000000, -0.020854)},
	"DEF-nose": {"rot": Quaternion(0.975813, 0.000001, 0.000002, 0.218606), "pos": Vector3(-0.000000, 0.208547, -0.046570)},
	"DEF-nose.001": {"rot": Quaternion(-0.143635, -0.000003, 0.000000, 0.989631), "pos": Vector3(0.000000, -0.000000, -0.029732)},
	"DEF-nose.002": {"rot": Quaternion(-0.969703, 0.000001, -0.000003, 0.244288), "pos": Vector3(-0.000000, 0.247777, 0.010040)},
	"DEF-nose.003": {"rot": Quaternion(0.257620, -0.000006, -0.000002, 0.966246), "pos": Vector3(0.000000, -0.000000, -0.020750)},
	"DEF-nose.004": {"rot": Quaternion(0.995800, 0.000001, 0.000003, 0.091558), "pos": Vector3(-0.000000, 0.224211, 0.036851)},
	"DEF-nose.L": {"rot": Quaternion(-0.000050, 0.008007, 0.177226, 0.984138), "pos": Vector3(-0.000000, -0.000000, -0.060468)},
	"DEF-nose.L.001": {"rot": Quaternion(-0.134787, 0.498707, -0.815498, 0.260936), "pos": Vector3(0.022465, 0.213008, 0.031858)},
	"DEF-nose.R": {"rot": Quaternion(-0.000047, -0.008006, -0.177226, 0.984138), "pos": Vector3(0.000000, 0.000000, -0.060469)},
	"DEF-nose.R.001": {"rot": Quaternion(-0.134788, -0.498707, 0.815497, 0.260936), "pos": Vector3(-0.022466, 0.213008, 0.031858)},
	"DEF-palm.01.L": {"rot": Quaternion(0.012482, 0.073815, -0.735519, 0.673355), "pos": Vector3(-0.002439, 0.013470, -0.022886)},
	"DEF-palm.01.R": {"rot": Quaternion(0.012482, -0.073815, 0.735520, 0.673355), "pos": Vector3(0.002415, 0.013340, -0.022666)},
	"DEF-palm.02.L": {"rot": Quaternion(-0.003358, -0.008756, -0.740178, 0.672346), "pos": Vector3(-0.005717, 0.000294, -0.026009)},
	"DEF-palm.02.R": {"rot": Quaternion(-0.003358, 0.008756, 0.740178, 0.672345), "pos": Vector3(0.005662, 0.000291, -0.025759)},
	"DEF-palm.03.L": {"rot": Quaternion(-0.026702, -0.051861, -0.705052, 0.706752), "pos": Vector3(-0.006327, -0.012324, -0.025456)},
	"DEF-palm.03.R": {"rot": Quaternion(-0.026702, 0.051861, 0.705052, 0.706752), "pos": Vector3(0.006266, -0.012205, -0.025212)},
	"DEF-palm.04.L": {"rot": Quaternion(-0.035085, -0.079435, -0.741244, 0.665595), "pos": Vector3(-0.005608, -0.024621, -0.023180)},
	"DEF-palm.04.R": {"rot": Quaternion(-0.035085, 0.079435, 0.741244, 0.665594), "pos": Vector3(0.005554, -0.024384, -0.022958)},
	"DEF-pelvis.L": {"rot": Quaternion(-0.155234, -0.142703, 0.947065, 0.242089), "pos": Vector3(0.000000, 0.000000, -0.000000)},
	"DEF-pelvis.R": {"rot": Quaternion(-0.142473, 0.120688, -0.953316, 0.237329), "pos": Vector3(-0.000000, -0.000000, -0.000000)},
	"DEF-shin.L": {"rot": Quaternion(0.726465, 0.088378, 0.175385, 0.658542), "pos": Vector3(0.000000, 0.000000, -0.185627)},
	"DEF-shin.L.001": {"rot": Quaternion(0.000000, 0.000000, 0.080108, 0.996786), "pos": Vector3(-0.000000, 0.000000, -0.221440)},
	"DEF-shin.R": {"rot": Quaternion(0.671899, -0.139910, -0.140417, 0.713625), "pos": Vector3(-0.000000, -0.000000, -0.235295)},
	"DEF-shin.R.001": {"rot": Quaternion(0.000000, 0.000000, 0.022883, 0.999738), "pos": Vector3(0.000000, 0.000000, -0.169408)},
	"DEF-shoulder.L": {"rot": Quaternion(-0.421812, -0.565922, 0.423787, 0.567636), "pos": Vector3(0.030953, 0.002288, -0.116435)},
	"DEF-shoulder.R": {"rot": Quaternion(-0.423787, 0.567636, -0.421812, 0.565922), "pos": Vector3(-0.058926, -0.023177, -0.158426)},
	"DEF-spine": {"rot": Quaternion(-0.411317, 0.457156, -0.513715, 0.598267), "pos": Vector3(0.056574, -0.045528, 0.535904)},
	"DEF-spine.001": {"rot": Quaternion(-0.005182, 0.010918, -0.002862, 0.999923), "pos": Vector3(0.000000, -0.000000, -0.184580)},
	"DEF-spine.002": {"rot": Quaternion(-0.422429, -0.038376, -0.053050, 0.904028), "pos": Vector3(-0.000000, -0.000000, -0.059406)},
	"DEF-spine.003": {"rot": Quaternion(-0.010583, 0.035046, -0.003282, 0.999324), "pos": Vector3(0.000000, -0.000000, -0.095630)},
	"DEF-spine.004": {"rot": Quaternion(0.184435, 0.002009, -0.015805, 0.982716), "pos": Vector3(0.000000, -0.000000, -0.106155)},
	"DEF-spine.005": {"rot": Quaternion(-0.011661, 0.007390, 0.584657, 0.811163), "pos": Vector3(-0.000000, 0.000000, -0.100288)},
	"DEF-spine.006": {"rot": Quaternion(0.070982, 0.348385, 0.554918, 0.752101), "pos": Vector3(0.000000, 0.000000, -0.102785)},
	"DEF-teeth.B": {"rot": Quaternion(0.880003, 0.003897, 0.001392, 0.474949), "pos": Vector3(0.000411, -0.060100, -0.152430)},
	"DEF-teeth.T": {"rot": Quaternion(-0.722389, -0.000356, -0.000074, 0.691487), "pos": Vector3(-0.000000, 0.212338, 0.041874)},
	"DEF-temple.L": {"rot": Quaternion(-0.995016, -0.010780, -0.093221, 0.033721), "pos": Vector3(0.156790, 0.074304, -0.090493)},
	"DEF-temple.R": {"rot": Quaternion(-0.995016, 0.010780, 0.093223, 0.033721), "pos": Vector3(-0.156790, 0.074304, -0.090493)},
	"DEF-thigh.L": {"rot": Quaternion(0.630231, -0.012179, -0.379679, 0.677130), "pos": Vector3(0.200557, 0.046981, -0.069521)},
	"DEF-thigh.L.001": {"rot": Quaternion(0.000000, -0.000000, 0.218627, 0.975809), "pos": Vector3(0.000000, 0.000000, -0.185627)},
	"DEF-thigh.R": {"rot": Quaternion(0.714291, 0.168724, 0.199942, 0.649110), "pos": Vector3(-0.117146, 0.049384, -0.071568)},
	"DEF-thigh.R.001": {"rot": Quaternion(0.000000, -0.000000, -0.163858, 0.986484), "pos": Vector3(-0.000000, 0.000000, -0.235295)},
	"DEF-thumb.01.L": {"rot": Quaternion(-0.064849, 0.171975, -0.708030, 0.681845), "pos": Vector3(0.000173, 0.013870, 0.002334)},
	"DEF-thumb.01.R": {"rot": Quaternion(0.048367, -0.442216, 0.670641, 0.593588), "pos": Vector3(0.004664, 0.033417, 0.016104)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.041548, -0.027409, -0.012233, 0.998686), "pos": Vector3(-0.000000, -0.000000, -0.084560)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.121775, 0.141880, 0.176439, 0.966390), "pos": Vector3(0.000000, 0.000000, -0.084625)},
	"DEF-thumb.03.L": {"rot": Quaternion(-0.098439, -0.022151, 0.015687, 0.994773), "pos": Vector3(0.000000, -0.000000, -0.030633)},
	"DEF-thumb.03.R": {"rot": Quaternion(0.245763, -0.077112, -0.005788, 0.966241), "pos": Vector3(0.000000, -0.000000, -0.049726)},
	"DEF-toe.L": {"rot": Quaternion(-0.008343, -0.426205, -0.904401, 0.018381), "pos": Vector3(0.000000, -0.000000, -0.132278)},
	"DEF-toe.R": {"rot": Quaternion(0.000169, -0.186447, -0.982465, 0.000077), "pos": Vector3(0.000000, 0.000000, -0.126678)},
	"DEF-tongue": {"rot": Quaternion(0.925351, 0.003878, 0.001305, 0.379089), "pos": Vector3(0.000340, -0.050608, -0.139820)},
	"DEF-tongue.001": {"rot": Quaternion(-0.179220, -0.000000, 0.000000, 0.983809), "pos": Vector3(-0.000000, -0.000000, -0.026329)},
	"DEF-tongue.002": {"rot": Quaternion(-0.355451, -0.000000, 0.000000, 0.934695), "pos": Vector3(0.000000, -0.000000, -0.034953)},
	"DEF-upper_arm.L": {"rot": Quaternion(-0.142395, -0.664366, -0.386253, 0.623819), "pos": Vector3(-0.001099, -0.031418, -0.115537)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(-0.000000, 0.000000, -0.042567, 0.999094), "pos": Vector3(0.000000, -0.000000, -0.082354)},
	"DEF-upper_arm.R": {"rot": Quaternion(-0.687114, 0.347128, 0.458367, 0.444157), "pos": Vector3(0.000626, -0.031334, -0.115647)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(-0.000000, -0.000000, -0.177350, 0.984148), "pos": Vector3(-0.000000, 0.000000, -0.095199)},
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
		"bones": bone_names(),
	}
