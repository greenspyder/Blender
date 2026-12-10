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
## Camera do par (Menu V2): olho e alvo em coordenadas Godot, medidos a
## partir da Dolly_Camera do .blend (direcao do render) e dos limites do
## par no palco (Hibana + masculino no quadro, com margem).
const CAMERA_EYE := Vector3(1.895, 0.950, 0.504)
const CAMERA_LOOK := Vector3(-0.002, 0.418, 0.091)


func camera_eye() -> Vector3:
	return CAMERA_EYE


func camera_look() -> Vector3:
	return CAMERA_LOOK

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

## Fase da postura base (frame 686, neutro do ciclo 680-699) dentro do ciclo.
## Os canais sao desvios em relacao a base: em cycle_phase == BASE_PHASE o
## desvio tem de ser zero, senao a base seria contada duas vezes.
const BASE_PHASE := 0.3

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

## Postura base medida no Blender (frame 686, neutro do ciclo 680-699),
## Delta sobre o repouso do GLB (tentativa delta): a malha do GLB e a forma do frame 2; a pose absoluta aplicava a deformacao duas vezes. BASE_PHASE 0.3 = fase do frame 686 no ciclo 680-699.
## no espaco do esqueleto Godot (rot como Quaternion, pos como Vector3).
## Conversao CORRIGIDA: local = G[pai Godot]^-1 * G[osso], com o offset
## de cena removido so por translacao e a raiz Godot em repouso como pai
## do DEF-spine; um unico frame (nao media) para a hierarquia ficar
## consistente; ordem (w,x,y,z) do construtor mathutils corrigida.
## O palco aplica antes do movimento; o movimento (sample) soma POR CIMA
## desta postura (nao por cima da T-pose).
const BASE_POSE := {
	"DEF-ass.L": {"rot": Quaternion(0.899754, 0.263184, -0.337898, 0.083674), "pos": Vector3(0.155341, 0.046461, 0.033152), "scale": Vector3(0.793083, 0.796425, 0.795354)},
	"DEF-ass.R": {"rot": Quaternion(0.902372, -0.094570, 0.397044, 0.138337), "pos": Vector3(-0.096788, 0.053305, 0.039737), "scale": Vector3(0.791860, 0.801976, 0.790985)},
	"DEF-breast.L": {"rot": Quaternion(-0.024850, 0.234317, 0.971814, -0.007465), "pos": Vector3(0.090312, 0.102874, -0.046815), "scale": Vector3(0.999483, 1.000776, 0.999744)},
	"DEF-breast.R": {"rot": Quaternion(0.024089, 0.234393, 0.971833, 0.004425), "pos": Vector3(-0.090646, 0.102064, -0.046760), "scale": Vector3(0.999420, 1.000777, 0.999809)},
	"DEF-brow.B.L": {"rot": Quaternion(0.041209, 0.563884, 0.506385, 0.651084), "pos": Vector3(0.123331, 0.069157, 0.144624), "scale": Vector3(0.999995, 1.000009, 0.999995)},
	"DEF-brow.B.L.001": {"rot": Quaternion(-0.229542, 0.003131, 0.013936, 0.973194), "pos": Vector3(-0.000000, 0.034678, -0.000001), "scale": Vector3(1.000004, 0.999995, 1.000000)},
	"DEF-brow.B.L.002": {"rot": Quaternion(-0.258751, 0.007960, 0.051262, 0.964550), "pos": Vector3(-0.000000, 0.035311, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.L.003": {"rot": Quaternion(-0.197360, 0.004238, 0.070547, 0.977780), "pos": Vector3(0.000001, 0.020230, 0.000001), "scale": Vector3(1.000004, 0.999993, 1.000002)},
	"DEF-brow.B.L.004": {"rot": Quaternion(-0.432921, 0.111876, 0.894434, 0.007150), "pos": Vector3(0.032512, 0.073462, 0.181927), "scale": Vector3(0.999999, 1.000002, 0.999999)},
	"DEF-brow.B.R": {"rot": Quaternion(0.041212, -0.563887, -0.506382, 0.651083), "pos": Vector3(-0.123332, 0.069157, 0.144624), "scale": Vector3(0.999996, 1.000007, 0.999996)},
	"DEF-brow.B.R.001": {"rot": Quaternion(-0.229550, -0.003131, -0.013936, 0.973192), "pos": Vector3(-0.000000, 0.034677, 0.000000), "scale": Vector3(1.000005, 0.999993, 1.000003)},
	"DEF-brow.B.R.002": {"rot": Quaternion(-0.258746, -0.007960, -0.051264, 0.964551), "pos": Vector3(-0.000000, 0.035312, -0.000001), "scale": Vector3(1.000004, 0.999990, 1.000005)},
	"DEF-brow.B.R.003": {"rot": Quaternion(-0.197358, -0.004237, -0.070539, 0.977781), "pos": Vector3(0.000001, 0.020229, 0.000001), "scale": Vector3(0.999985, 1.000026, 0.999988)},
	"DEF-brow.B.R.004": {"rot": Quaternion(0.432921, 0.111877, 0.894434, -0.007149), "pos": Vector3(-0.032513, 0.073462, 0.181927), "scale": Vector3(0.999999, 0.999999, 0.999999)},
	"DEF-brow.T.L": {"rot": Quaternion(-0.051944, -0.390876, -0.016592, 0.918826), "pos": Vector3(0.126826, 0.033004, 0.129647), "scale": Vector3(1.000001, 0.999997, 1.000001)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.646073, -0.312789, 0.189591, 0.669931), "pos": Vector3(0.131749, 0.101829, 0.123936), "scale": Vector3(0.999999, 1.000001, 0.999999)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.220136, -0.002710, 0.256121, 0.941241), "pos": Vector3(0.000000, 0.087773, -0.000000), "scale": Vector3(1.000002, 0.999996, 1.000002)},
	"DEF-brow.T.L.003": {"rot": Quaternion(0.791850, -0.218505, 0.554800, 0.132008), "pos": Vector3(0.030207, 0.097742, 0.200899), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-brow.T.R": {"rot": Quaternion(-0.051945, 0.390876, 0.016593, 0.918827), "pos": Vector3(-0.126828, 0.033003, 0.129647), "scale": Vector3(1.000000, 0.999998, 1.000001)},
	"DEF-brow.T.R.001": {"rot": Quaternion(0.646072, 0.312789, -0.189591, 0.669933), "pos": Vector3(-0.131750, 0.101829, 0.123936), "scale": Vector3(1.000000, 1.000001, 0.999999)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.220142, 0.002709, -0.256121, 0.941240), "pos": Vector3(-0.000001, 0.087774, -0.000000), "scale": Vector3(0.999997, 1.000004, 0.999998)},
	"DEF-brow.T.R.003": {"rot": Quaternion(0.791850, 0.218505, -0.554800, 0.132009), "pos": Vector3(-0.030207, 0.097741, 0.200899), "scale": Vector3(1.000000, 0.999998, 1.000000)},
	"DEF-cheek.B.L": {"rot": Quaternion(-0.564691, -0.295365, -0.342806, 0.690195), "pos": Vector3(0.033814, -0.059402, 0.194184), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.652891, 0.000207, 0.079146, 0.753306), "pos": Vector3(-0.000001, 0.113510, -0.000000), "scale": Vector3(0.999997, 1.000006, 0.999997)},
	"DEF-cheek.B.R": {"rot": Quaternion(-0.564690, 0.295365, 0.342805, 0.690195), "pos": Vector3(-0.033816, -0.059402, 0.194183), "scale": Vector3(0.999999, 1.000000, 0.999999)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.652892, -0.000206, -0.079146, 0.753305), "pos": Vector3(-0.000000, 0.113509, 0.000000), "scale": Vector3(0.999999, 1.000003, 0.999998)},
	"DEF-cheek.T.L": {"rot": Quaternion(0.809959, -0.361994, -0.417362, 0.196813), "pos": Vector3(0.126826, 0.033004, 0.129647), "scale": Vector3(0.999998, 1.000003, 0.999998)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.367915, 0.008668, 0.499026, 0.784561), "pos": Vector3(0.000000, 0.074059, -0.000000), "scale": Vector3(0.999999, 1.000000, 1.000001)},
	"DEF-cheek.T.R": {"rot": Quaternion(0.809959, 0.361993, 0.417363, 0.196815), "pos": Vector3(-0.126828, 0.033003, 0.129647), "scale": Vector3(1.000000, 0.999998, 1.000001)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.367915, -0.008668, -0.499026, 0.784561), "pos": Vector3(0.000001, 0.074058, -0.000000), "scale": Vector3(1.000001, 0.999998, 1.000000)},
	"DEF-chin": {"rot": Quaternion(-0.680291, 0.000002, 0.000002, 0.732942), "pos": Vector3(-0.000000, 0.178153, -0.000001), "scale": Vector3(0.999995, 1.000011, 0.999994)},
	"DEF-chin.001": {"rot": Quaternion(-0.531576, -0.000002, -0.000004, 0.847010), "pos": Vector3(0.000000, 0.022958, 0.000001), "scale": Vector3(1.000009, 0.999996, 0.999995)},
	"DEF-chin.L": {"rot": Quaternion(-0.487964, 0.002501, 0.271545, 0.829547), "pos": Vector3(-0.000000, 0.088358, -0.000001), "scale": Vector3(0.999999, 1.000002, 0.999999)},
	"DEF-chin.R": {"rot": Quaternion(-0.487965, -0.002500, -0.271544, 0.829547), "pos": Vector3(0.000000, 0.088359, -0.000000), "scale": Vector3(1.000000, 1.000001, 0.999999)},
	"DEF-ear.L": {"rot": Quaternion(-0.008924, -0.100294, -0.076266, 0.991990), "pos": Vector3(0.136241, -0.013793, 0.054824), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-ear.L.001": {"rot": Quaternion(-0.404866, -0.002722, -0.173840, 0.897695), "pos": Vector3(0.000001, 0.045571, -0.000001), "scale": Vector3(1.000001, 0.999999, 1.000000)},
	"DEF-ear.L.002": {"rot": Quaternion(0.873736, 0.008434, 0.371872, -0.313411), "pos": Vector3(0.009500, 0.064059, -0.021941), "scale": Vector3(1.000001, 0.999998, 1.000001)},
	"DEF-ear.L.003": {"rot": Quaternion(-0.535835, 0.003536, -0.193026, 0.821955), "pos": Vector3(-0.000000, 0.041811, 0.000000), "scale": Vector3(0.999994, 1.000008, 0.999997)},
	"DEF-ear.L.004": {"rot": Quaternion(0.660273, 0.002945, 0.261801, 0.703911), "pos": Vector3(0.010693, 0.000265, -0.027301), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-ear.R": {"rot": Quaternion(-0.008924, 0.100293, 0.076266, 0.991991), "pos": Vector3(-0.136243, -0.013793, 0.054824), "scale": Vector3(0.999999, 0.999999, 1.000000)},
	"DEF-ear.R.001": {"rot": Quaternion(-0.404866, 0.002722, 0.173841, 0.897694), "pos": Vector3(0.000001, 0.045571, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R.002": {"rot": Quaternion(0.873735, -0.008436, -0.371872, -0.313411), "pos": Vector3(-0.009499, 0.064059, -0.021941), "scale": Vector3(1.000004, 0.999992, 1.000004)},
	"DEF-ear.R.003": {"rot": Quaternion(-0.535836, -0.003539, 0.193021, 0.821955), "pos": Vector3(-0.000000, 0.041812, 0.000000), "scale": Vector3(0.999992, 1.000009, 1.000000)},
	"DEF-ear.R.004": {"rot": Quaternion(0.660273, -0.002946, -0.261801, 0.703911), "pos": Vector3(-0.010692, 0.000264, -0.027302), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-eye.L": {"rot": Quaternion(0.037602, 0.722382, 0.690388, 0.010679), "pos": Vector3(0.058227, 0.042088, 0.128847), "scale": Vector3(1.000000, 0.999999, 0.999999)},
	"DEF-eye.R": {"rot": Quaternion(-0.037985, 0.722492, 0.690258, -0.010313), "pos": Vector3(-0.057960, 0.042041, 0.129781), "scale": Vector3(0.984139, 0.984139, 0.984138)},
	"DEF-eye_iris.L": {"rot": Quaternion(0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, 0.035797, -0.000001), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-eye_iris.R": {"rot": Quaternion(0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(0.000000, 0.035797, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_master.L": {"rot": Quaternion(-0.002291, 0.000001, -0.022724, 0.999739), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-eye_master.R": {"rot": Quaternion(-0.002478, -0.000001, 0.023247, 0.999727), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(0.999999, 1.000000, 1.000001)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.128512, -0.011999, -0.044916, 0.990618), "pos": Vector3(-0.000688, 0.070384, 0.000215), "scale": Vector3(1.000000, 0.999999, 0.999999)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.141117, 0.013706, 0.036036, 0.989242), "pos": Vector3(0.004282, 0.087448, 0.003796), "scale": Vector3(1.000000, 1.000072, 0.999929)},
	"DEF-f_index.02.L": {"rot": Quaternion(0.111572, 0.001199, -0.015072, 0.993641), "pos": Vector3(-0.000000, 0.050258, -0.000004), "scale": Vector3(1.000000, 1.001467, 0.998537)},
	"DEF-f_index.02.R": {"rot": Quaternion(0.197014, 0.028929, 0.009274, 0.979930), "pos": Vector3(0.000001, 0.050605, -0.000007), "scale": Vector3(1.000001, 1.002612, 0.997391)},
	"DEF-f_index.03.L": {"rot": Quaternion(0.230360, 0.009427, 0.007036, 0.973034), "pos": Vector3(-0.000000, 0.027772, -0.000005), "scale": Vector3(1.000007, 1.003645, 0.996360)},
	"DEF-f_index.03.R": {"rot": Quaternion(0.312053, -0.009977, -0.006274, 0.949992), "pos": Vector3(0.000001, 0.027963, -0.000010), "scale": Vector3(1.000007, 1.005639, 0.994398)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.063701, -0.070811, 0.057247, 0.993806), "pos": Vector3(0.000115, 0.071179, -0.000438), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-f_middle.01.R": {"rot": Quaternion(0.074596, 0.070557, -0.064385, 0.992629), "pos": Vector3(0.006024, 0.086868, 0.002770), "scale": Vector3(0.999995, 1.000065, 0.999941)},
	"DEF-f_middle.02.L": {"rot": Quaternion(0.128644, 0.025115, -0.027891, 0.990980), "pos": Vector3(-0.000000, 0.059834, -0.000004), "scale": Vector3(1.000000, 1.000929, 0.999075)},
	"DEF-f_middle.02.R": {"rot": Quaternion(0.214333, 0.007356, 0.023418, 0.976452), "pos": Vector3(0.000001, 0.060247, -0.000007), "scale": Vector3(1.000000, 1.002033, 0.997968)},
	"DEF-f_middle.03.L": {"rot": Quaternion(0.221077, -0.025555, 0.009913, 0.974871), "pos": Vector3(-0.000001, 0.025066, -0.000007), "scale": Vector3(1.000021, 1.003102, 0.996885)},
	"DEF-f_middle.03.R": {"rot": Quaternion(0.303036, 0.024610, -0.012011, 0.952586), "pos": Vector3(0.000000, 0.025239, -0.000010), "scale": Vector3(1.000033, 1.005245, 0.994758)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(0.032004, -0.063840, 0.147957, 0.986412), "pos": Vector3(0.000750, 0.072487, 0.000037), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(0.041717, 0.062520, -0.154819, 0.985080), "pos": Vector3(0.008502, 0.088650, 0.004352), "scale": Vector3(0.999980, 1.000074, 0.999948)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(0.119286, -0.029263, 0.050610, 0.991137), "pos": Vector3(0.000001, 0.044282, -0.000005), "scale": Vector3(1.000001, 1.000612, 0.999389)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(0.202451, 0.055316, -0.059127, 0.975939), "pos": Vector3(-0.000001, 0.044588, -0.000007), "scale": Vector3(1.000011, 1.001570, 0.998414)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(0.212475, -0.030600, 0.021524, 0.976450), "pos": Vector3(0.000001, 0.019635, -0.000007), "scale": Vector3(1.000174, 1.002434, 0.997404)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(0.294722, 0.028629, -0.023763, 0.954858), "pos": Vector3(-0.000001, 0.019769, -0.000009), "scale": Vector3(1.000254, 1.004265, 0.995508)},
	"DEF-f_ring.01.L": {"rot": Quaternion(0.041020, -0.007550, 0.118804, 0.992041), "pos": Vector3(0.000652, 0.072232, -0.000214), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-f_ring.01.R": {"rot": Quaternion(0.051112, 0.006580, -0.124791, 0.990844), "pos": Vector3(0.006818, 0.087872, 0.004387), "scale": Vector3(0.999985, 1.000063, 0.999953)},
	"DEF-f_ring.02.L": {"rot": Quaternion(0.119551, -0.000565, 0.006798, 0.992805), "pos": Vector3(-0.000000, 0.060164, -0.000004), "scale": Vector3(1.000000, 1.000509, 0.999492)},
	"DEF-f_ring.02.R": {"rot": Quaternion(0.204341, 0.030598, -0.013109, 0.978334), "pos": Vector3(0.000001, 0.060581, -0.000009), "scale": Vector3(1.000000, 1.001497, 0.998506)},
	"DEF-f_ring.03.L": {"rot": Quaternion(0.221931, -0.061553, 0.018841, 0.972935), "pos": Vector3(0.000001, 0.023718, -0.000007), "scale": Vector3(1.000208, 1.002755, 0.997043)},
	"DEF-f_ring.03.R": {"rot": Quaternion(0.303780, 0.059699, -0.023852, 0.950571), "pos": Vector3(-0.000002, 0.023882, -0.000007), "scale": Vector3(1.000299, 1.004786, 0.994943)},
	"DEF-foot.L": {"rot": Quaternion(-0.598918, -0.064663, -0.071918, 0.794949), "pos": Vector3(0.000000, 0.238055, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-foot.R": {"rot": Quaternion(-0.788086, 0.031851, 0.179990, 0.587801), "pos": Vector3(0.000001, 0.238055, 0.000002), "scale": Vector3(0.999999, 0.999999, 0.999999)},
	"DEF-forearm.L": {"rot": Quaternion(0.497293, 0.053766, -0.040129, 0.864985), "pos": Vector3(0.000003, 0.115660, -0.000013), "scale": Vector3(0.999998, 0.999998, 0.999998)},
	"DEF-forearm.L.001": {"rot": Quaternion(-0.000000, 0.327783, -0.000000, 0.944753), "pos": Vector3(-0.000415, 0.096019, -0.023932), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forearm.R": {"rot": Quaternion(0.700621, 0.176055, -0.189401, 0.665028), "pos": Vector3(-0.000011, 0.115711, -0.000025), "scale": Vector3(0.935711, 0.790153, 1.353709)},
	"DEF-forearm.R.001": {"rot": Quaternion(-0.002564, 0.311533, -0.000836, 0.950232), "pos": Vector3(0.000005, 0.091744, 0.001423), "scale": Vector3(0.990017, 0.999774, 0.993822)},
	"DEF-forehead.L": {"rot": Quaternion(0.705476, -0.012410, 0.705352, 0.068031), "pos": Vector3(0.035283, 0.142044, 0.197388), "scale": Vector3(1.000000, 0.999999, 1.000001)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.768541, -0.013486, 0.621031, 0.153245), "pos": Vector3(0.081553, 0.144210, 0.181655), "scale": Vector3(0.999998, 1.000002, 0.999999)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.937078, -0.048550, 0.345072, 0.021279), "pos": Vector3(0.135652, 0.138548, 0.123701), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.R": {"rot": Quaternion(0.705480, 0.012410, -0.705348, 0.068032), "pos": Vector3(-0.035284, 0.142045, 0.197388), "scale": Vector3(1.000000, 0.999998, 1.000000)},
	"DEF-forehead.R.001": {"rot": Quaternion(0.768542, 0.013486, -0.621030, 0.153244), "pos": Vector3(-0.081553, 0.144210, 0.181655), "scale": Vector3(1.000005, 0.999988, 1.000006)},
	"DEF-forehead.R.002": {"rot": Quaternion(0.937078, 0.048549, -0.345072, 0.021279), "pos": Vector3(-0.135653, 0.138547, 0.123702), "scale": Vector3(1.000000, 0.999998, 1.000000)},
	"DEF-hand.L": {"rot": Quaternion(-0.184399, 0.325086, 0.327537, 0.867776), "pos": Vector3(0.014531, 0.096059, -0.019124), "scale": Vector3(1.429461, 0.840065, 0.835649)},
	"DEF-hand.R": {"rot": Quaternion(-0.097824, 0.311401, -0.146871, 0.933750), "pos": Vector3(-0.001145, 0.091766, 0.001551), "scale": Vector3(0.976831, 1.077668, 0.946459)},
	"DEF-jaw": {"rot": Quaternion(-0.410707, 0.000001, -0.000001, 0.911768), "pos": Vector3(-0.000000, 0.135587, 0.048108), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw.L": {"rot": Quaternion(0.290803, -0.046984, 0.162035, 0.941791), "pos": Vector3(0.135876, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-jaw.L.001": {"rot": Quaternion(-0.300643, 0.000699, 0.160882, 0.940069), "pos": Vector3(0.000001, 0.068086, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw.R": {"rot": Quaternion(0.290804, 0.046983, -0.162035, 0.941791), "pos": Vector3(-0.135878, 0.000001, 0.000000), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-jaw.R.001": {"rot": Quaternion(-0.300644, -0.000700, -0.160883, 0.940069), "pos": Vector3(-0.000000, 0.068086, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw_master": {"rot": Quaternion(0.949135, -0.000000, 0.000000, 0.314870), "pos": Vector3(0.000000, 0.014011, 0.065754), "scale": Vector3(1.000000, 1.000000, 0.999999)},
	"DEF-lid.B.L": {"rot": Quaternion(0.219385, -0.554625, 0.630195, 0.497107), "pos": Vector3(0.020572, 0.039417, -0.007268), "scale": Vector3(1.000037, 0.999927, 1.000037)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.106852, -0.017454, -0.129166, 0.985695), "pos": Vector3(0.000000, 0.009840, 0.000000), "scale": Vector3(0.999948, 1.000107, 0.999945)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.244342, -0.025402, -0.152467, 0.957291), "pos": Vector3(-0.000001, 0.012902, 0.000000), "scale": Vector3(1.000016, 0.999974, 1.000009)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.022249, -0.014029, -0.329859, 0.943664), "pos": Vector3(0.000001, 0.014825, -0.000001), "scale": Vector3(0.999996, 1.000007, 0.999996)},
	"DEF-lid.B.R": {"rot": Quaternion(-0.219196, -0.554545, 0.629859, -0.497705), "pos": Vector3(-0.020614, 0.039392, -0.007281), "scale": Vector3(0.999924, 1.000150, 0.999924)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.106907, 0.017481, 0.128980, 0.985713), "pos": Vector3(-0.000001, 0.009839, 0.000000), "scale": Vector3(0.999961, 1.000073, 0.999966)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.244372, 0.025459, 0.152255, 0.957315), "pos": Vector3(0.000000, 0.012903, -0.000000), "scale": Vector3(1.000180, 0.999676, 1.000145)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.022115, 0.013981, 0.329922, 0.943646), "pos": Vector3(0.000001, 0.014823, -0.000000), "scale": Vector3(1.000304, 0.999516, 1.000179)},
	"DEF-lid.T.L": {"rot": Quaternion(0.590293, 0.386476, -0.005160, 0.708635), "pos": Vector3(-0.021217, 0.034007, -0.000834), "scale": Vector3(0.999988, 1.000026, 0.999988)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.143592, 0.034852, -0.359345, 0.921432), "pos": Vector3(0.000000, 0.011555, 0.000000), "scale": Vector3(1.000004, 0.999979, 1.000016)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.170142, 0.033708, -0.199084, 0.964511), "pos": Vector3(-0.000001, 0.016797, 0.000000), "scale": Vector3(0.999984, 1.000032, 0.999984)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.245826, 0.000164, -0.316585, 0.916157), "pos": Vector3(0.000000, 0.011415, -0.000000), "scale": Vector3(0.999996, 1.000003, 1.000001)},
	"DEF-lid.T.R": {"rot": Quaternion(0.590448, -0.386052, 0.005474, 0.708735), "pos": Vector3(0.021180, 0.034028, -0.000847), "scale": Vector3(0.999932, 1.000135, 0.999932)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.143547, -0.034874, 0.359370, 0.921429), "pos": Vector3(0.000001, 0.011554, 0.000000), "scale": Vector3(1.000094, 0.999742, 1.000165)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.170147, -0.033727, 0.199204, 0.964484), "pos": Vector3(0.000000, 0.016798, 0.000000), "scale": Vector3(0.999869, 1.000270, 0.999861)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.245870, -0.000146, 0.316572, 0.916150), "pos": Vector3(0.000000, 0.011413, -0.000001), "scale": Vector3(0.999750, 1.000476, 0.999774)},
	"DEF-lip.B.L": {"rot": Quaternion(-0.479739, -0.440968, -0.415606, 0.634563), "pos": Vector3(0.000000, -0.071062, 0.208979), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.085840, 0.029630, 0.159596, 0.982997), "pos": Vector3(0.000000, 0.018577, 0.000000), "scale": Vector3(0.999997, 1.000006, 0.999997)},
	"DEF-lip.B.R": {"rot": Quaternion(-0.479740, 0.440966, 0.415601, 0.634566), "pos": Vector3(0.000000, -0.071062, 0.208979), "scale": Vector3(1.000006, 0.999989, 1.000006)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.085834, -0.029630, -0.159584, 0.982999), "pos": Vector3(-0.000000, 0.018579, -0.000001), "scale": Vector3(0.999989, 1.000022, 0.999988)},
	"DEF-lip.T.L": {"rot": Quaternion(-0.635541, -0.380140, -0.407547, 0.534310), "pos": Vector3(-0.000000, -0.052668, 0.216828), "scale": Vector3(0.999996, 1.000007, 0.999995)},
	"DEF-lip.T.L.001": {"rot": Quaternion(0.000444, -0.081713, 0.194747, 0.977444), "pos": Vector3(0.000000, 0.019884, 0.000000), "scale": Vector3(1.000005, 0.999989, 1.000006)},
	"DEF-lip.T.R": {"rot": Quaternion(-0.635540, 0.380142, 0.407549, 0.534308), "pos": Vector3(-0.000000, -0.052668, 0.216828), "scale": Vector3(0.999998, 1.000002, 0.999998)},
	"DEF-lip.T.R.001": {"rot": Quaternion(0.000445, 0.081713, -0.194750, 0.977443), "pos": Vector3(-0.000001, 0.019885, 0.000000), "scale": Vector3(0.999998, 1.000004, 0.999999)},
	"DEF-nose": {"rot": Quaternion(0.975813, -0.000000, 0.000001, 0.218608), "pos": Vector3(-0.000000, 0.044404, 0.198851), "scale": Vector3(1.000006, 0.999988, 1.000005)},
	"DEF-nose.001": {"rot": Quaternion(-0.143631, 0.000000, -0.000000, 0.989631), "pos": Vector3(0.000000, 0.028350, 0.000001), "scale": Vector3(0.999992, 1.000016, 0.999994)},
	"DEF-nose.002": {"rot": Quaternion(0.969702, 0.000000, 0.000000, -0.244289), "pos": Vector3(-0.000000, -0.009575, 0.236257), "scale": Vector3(0.999998, 1.000003, 0.999998)},
	"DEF-nose.003": {"rot": Quaternion(0.257616, 0.000000, -0.000000, 0.966247), "pos": Vector3(-0.000000, 0.019785, 0.000000), "scale": Vector3(1.000005, 0.999990, 1.000004)},
	"DEF-nose.004": {"rot": Quaternion(0.995800, -0.000004, 0.000001, 0.091557), "pos": Vector3(0.000000, -0.035138, 0.213786), "scale": Vector3(0.999979, 1.000041, 0.999978)},
	"DEF-nose.L": {"rot": Quaternion(-0.000048, -0.177226, 0.008007, 0.984138), "pos": Vector3(-0.000000, 0.057657, 0.000000), "scale": Vector3(1.000002, 0.999996, 1.000003)},
	"DEF-nose.L.001": {"rot": Quaternion(-0.134788, 0.815497, 0.498708, 0.260936), "pos": Vector3(0.021421, -0.030377, 0.203104), "scale": Vector3(1.000000, 1.000000, 0.999999)},
	"DEF-nose.R": {"rot": Quaternion(-0.000048, 0.177226, -0.008007, 0.984138), "pos": Vector3(-0.000000, 0.057656, 0.000001), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-nose.R.001": {"rot": Quaternion(0.134789, 0.815497, 0.498707, -0.260936), "pos": Vector3(-0.021420, -0.030377, 0.203104), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-palm.01.L": {"rot": Quaternion(0.012483, 0.735519, 0.073815, 0.673355), "pos": Vector3(-0.002438, 0.022887, 0.013471), "scale": Vector3(0.999999, 1.000000, 1.000001)},
	"DEF-palm.01.R": {"rot": Quaternion(0.012482, -0.735519, -0.073815, 0.673355), "pos": Vector3(0.002438, 0.022886, 0.013470), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-palm.02.L": {"rot": Quaternion(-0.003358, 0.740178, -0.008757, 0.672345), "pos": Vector3(-0.005717, 0.026010, 0.000295), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-palm.02.R": {"rot": Quaternion(-0.003358, -0.740178, 0.008756, 0.672345), "pos": Vector3(0.005718, 0.026010, 0.000294), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-palm.03.L": {"rot": Quaternion(-0.026702, 0.705052, -0.051861, 0.706752), "pos": Vector3(-0.006326, 0.025456, -0.012323), "scale": Vector3(0.999999, 1.000000, 1.000001)},
	"DEF-palm.03.R": {"rot": Quaternion(-0.026702, -0.705052, 0.051861, 0.706752), "pos": Vector3(0.006326, 0.025457, -0.012324), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.04.L": {"rot": Quaternion(-0.035085, 0.741244, -0.079435, 0.665595), "pos": Vector3(-0.005608, 0.023180, -0.024621), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.04.R": {"rot": Quaternion(-0.035085, -0.741244, 0.079435, 0.665594), "pos": Vector3(0.005607, 0.023180, -0.024622), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-pelvis.L": {"rot": Quaternion(0.202496, 0.901251, 0.267113, -0.274579), "pos": Vector3(0.000000, 0.000000, -0.000000), "scale": Vector3(1.005604, 0.995831, 0.998606)},
	"DEF-pelvis.R": {"rot": Quaternion(-0.199727, 0.901905, 0.266317, 0.275229), "pos": Vector3(0.000000, 0.000000, -0.000000), "scale": Vector3(0.994497, 1.004319, 1.001226)},
	"DEF-shin.L": {"rot": Quaternion(0.836158, -0.137952, 0.050572, 0.528442), "pos": Vector3(0.000003, 0.230038, -0.000010), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shin.L.001": {"rot": Quaternion(0.000000, -0.056316, -0.000000, 0.998413), "pos": Vector3(-0.000001, 0.238056, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shin.R": {"rot": Quaternion(0.796896, 0.064960, -0.123114, 0.587861), "pos": Vector3(-0.000003, 0.230038, -0.000008), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shin.R.001": {"rot": Quaternion(-0.000000, 0.038388, 0.000000, 0.999263), "pos": Vector3(-0.000001, 0.238056, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shoulder.L": {"rot": Quaternion(-0.420791, -0.422128, -0.566893, 0.568661), "pos": Vector3(0.030920, 0.116568, 0.002864), "scale": Vector3(0.999596, 0.999451, 1.000959)},
	"DEF-shoulder.R": {"rot": Quaternion(-0.422128, 0.420791, 0.568661, 0.566893), "pos": Vector3(-0.058954, 0.158664, -0.022472), "scale": Vector3(0.999596, 0.999451, 1.000958)},
	"DEF-spine": {"rot": Quaternion(0.724908, -0.688080, -0.001352, 0.032442), "pos": Vector3(0.126937, -0.028346, 0.424845), "scale": Vector3(1.258273, 1.258273, 1.258273)},
	"DEF-spine.001": {"rot": Quaternion(-0.079903, -0.004820, -0.023834, 0.996506), "pos": Vector3(0.000001, 0.148362, 0.000008), "scale": Vector3(1.000001, 1.000001, 1.000001)},
	"DEF-spine.002": {"rot": Quaternion(-0.458122, -0.020639, -0.095269, 0.883528), "pos": Vector3(0.000001, 0.140022, 0.000003), "scale": Vector3(0.843944, 0.843944, 0.843944)},
	"DEF-spine.003": {"rot": Quaternion(-0.006934, -0.001966, 0.069929, 0.997526), "pos": Vector3(-0.000002, 0.115137, 0.000001), "scale": Vector3(0.941697, 0.941697, 0.941697)},
	"DEF-spine.004": {"rot": Quaternion(0.245172, 0.006526, 0.013862, 0.969358), "pos": Vector3(-0.000001, 0.106395, 0.000008), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine.005": {"rot": Quaternion(-0.013561, -0.555948, 0.008615, 0.831062), "pos": Vector3(0.000002, 0.067645, 0.000002), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine.006": {"rot": Quaternion(0.084607, -0.529480, 0.312638, 0.784060), "pos": Vector3(-0.000025, 0.067484, -0.000007), "scale": Vector3(1.020578, 1.020578, 1.020578)},
	"DEF-teeth.B": {"rot": Quaternion(0.884117, -0.000000, 0.000000, 0.467265), "pos": Vector3(-0.000000, 0.146239, -0.054981), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-teeth.T": {"rot": Quaternion(-0.721881, -0.000000, -0.000000, 0.692017), "pos": Vector3(-0.000000, -0.039928, 0.202464), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-temple.L": {"rot": Quaternion(0.995016, -0.093221, 0.010779, -0.033722), "pos": Vector3(0.149499, 0.086285, 0.070849), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-temple.R": {"rot": Quaternion(0.995016, 0.093222, -0.010779, -0.033721), "pos": Vector3(-0.149501, 0.086285, 0.070849), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-thigh.L": {"rot": Quaternion(0.661882, 0.364365, 0.023335, 0.654679), "pos": Vector3(0.153722, 0.047058, 0.031881), "scale": Vector3(0.794740, 0.794740, 0.794740)},
	"DEF-thigh.L.001": {"rot": Quaternion(-0.000000, -0.221668, -0.000000, 0.975122), "pos": Vector3(-0.000000, 0.230022, 0.000001), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-thigh.R": {"rot": Quaternion(0.747707, -0.260891, 0.239599, 0.561660), "pos": Vector3(-0.095284, 0.054040, 0.038382), "scale": Vector3(0.794741, 0.794741, 0.794741)},
	"DEF-thigh.R.001": {"rot": Quaternion(0.000000, 0.097716, -0.000000, 0.995214), "pos": Vector3(0.000000, 0.230021, 0.000001), "scale": Vector3(0.999999, 1.000001, 0.999999)},
	"DEF-thumb.01.L": {"rot": Quaternion(-0.064849, 0.708030, 0.171975, 0.681845), "pos": Vector3(0.000174, -0.002335, 0.013870), "scale": Vector3(1.000000, 1.000001, 0.999999)},
	"DEF-thumb.01.R": {"rot": Quaternion(0.048368, -0.670641, -0.442217, 0.593587), "pos": Vector3(0.004702, -0.016272, 0.033734), "scale": Vector3(0.998978, 1.003499, 0.997552)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.041548, 0.012233, -0.027410, 0.998686), "pos": Vector3(-0.000001, 0.084562, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.121818, -0.176436, 0.141920, 0.966380), "pos": Vector3(0.000014, 0.085161, 0.000003), "scale": Vector3(1.482472, 1.482472, 1.482472)},
	"DEF-thumb.03.L": {"rot": Quaternion(-0.098439, -0.015687, -0.022151, 0.994773), "pos": Vector3(0.000000, 0.030633, -0.000001), "scale": Vector3(0.999999, 1.000001, 1.000000)},
	"DEF-thumb.03.R": {"rot": Quaternion(0.245737, 0.005785, -0.077115, 0.966247), "pos": Vector3(0.000001, 0.030854, 0.000002), "scale": Vector3(0.954790, 0.954790, 0.954790)},
	"DEF-toe.L": {"rot": Quaternion(-0.008348, 0.904439, -0.426126, 0.018383), "pos": Vector3(0.000000, 0.126795, -0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-toe.R": {"rot": Quaternion(0.000054, 0.982446, -0.186548, 0.000102), "pos": Vector3(0.000000, 0.126797, 0.000000), "scale": Vector3(0.999686, 1.000501, 0.999813)},
	"DEF-tongue": {"rot": Quaternion(0.928353, -0.000001, 0.000001, 0.371699), "pos": Vector3(0.000000, 0.134071, -0.046122), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-tongue.001": {"rot": Quaternion(-0.179221, -0.000000, -0.000002, 0.983809), "pos": Vector3(-0.000000, 0.025104, -0.000000), "scale": Vector3(1.000000, 1.000002, 1.000000)},
	"DEF-tongue.002": {"rot": Quaternion(-0.355449, 0.000000, 0.000001, 0.934696), "pos": Vector3(0.000000, 0.033328, 0.000000), "scale": Vector3(0.999999, 1.000001, 0.999999)},
	"DEF-upper_arm.L": {"rot": Quaternion(-0.177875, 0.410964, -0.640070, 0.624324), "pos": Vector3(-0.001034, 0.116523, -0.031107), "scale": Vector3(1.196685, 0.698298, 1.196686)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(-0.000000, 0.048151, -0.000001, 0.998840), "pos": Vector3(0.000001, 0.115660, 0.000003), "scale": Vector3(1.000005, 1.000000, 1.000003)},
	"DEF-upper_arm.R": {"rot": Quaternion(0.775180, 0.436514, -0.276470, -0.363477), "pos": Vector3(0.000809, 0.114653, -0.031497), "scale": Vector3(1.131304, 0.781344, 1.131304)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(-0.000000, 0.173749, 0.000000, 0.984790), "pos": Vector3(-0.000001, 0.115696, -0.000008), "scale": Vector3(1.000005, 0.999999, 1.000004)},
	"breast.L.002": {"rot": Quaternion(0.151275, 0.122594, 0.013618, 0.980766), "pos": Vector3(-0.000000, 0.110090, 0.000000), "scale": Vector3(0.999999, 1.000000, 1.000000)},
	"breast.L.004": {"rot": Quaternion(-0.112942, -0.002858, 0.232457, 0.966023), "pos": Vector3(0.000001, 0.185912, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.R.002": {"rot": Quaternion(0.151275, -0.122594, -0.013617, 0.980766), "pos": Vector3(0.000001, 0.110090, -0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.R.004": {"rot": Quaternion(-0.112942, 0.002858, -0.232457, 0.966023), "pos": Vector3(-0.000001, 0.185912, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
}


## Postura base (dicionario osso -> {"rot","pos"}) para o palco aplicar.
func base_pose() -> Dictionary:
	return BASE_POSE


## Parceiro masculino na pose (delta sobre o repouso do male.glb,
## medido no hibana_amazon.blend, frame base 686): 177 ossos (171 DEF + 6 nao-DEF
## com peso de pele). O no do modelo fica na identidade — o
## deslocamento relativo a Hibana esta nos locais dos ossos.
## DESVIO DELIBERADO (2026-12-10, Fidelidade V30, V-VAL-11): o DEF-spine dele foi
## levantado (+0,074 m em Y no mundo, +0,035 m em X) porque na fonte a pelve dele esta
## 82 mm abaixo da base da peca — a peca flutua, sem conexao com ele (medido no HEAD
## 2f65863, apos o V-VAL-15). Padrao do fix da ride (12a75ce, +0,214 m). Sem re-aim
## da peca: o eixo ja passa a 34,7 mm da ancora vaginal, dentro do raio da haste.
## A BASE_POSE dela nao foi tocada.
const MALE_BASE_POSE := {
	"DEF-breast.L": {"rot": Quaternion(0.330025, 0.386790, 0.577057, 0.639126), "pos": Vector3(0.479251, 0.081267, -1.202700), "scale": Vector3(1.033535, 1.034094, 1.034022)},
	"DEF-breast.R": {"rot": Quaternion(0.339079, 0.386790, 0.571784, 0.639126), "pos": Vector3(0.307891, 0.244482, -1.226583), "scale": Vector3(1.033583, 1.034094, 1.033974)},
	"DEF-brow.B.L": {"rot": Quaternion(0.059706, 0.936462, 0.321197, -0.127695), "pos": Vector3(-0.601512, -1.127090, 0.081715), "scale": Vector3(1.033885, 1.033874, 1.033885)},
	"DEF-brow.B.L.001": {"rot": Quaternion(-0.251231, 0.004436, 0.019276, 0.967725), "pos": Vector3(-0.000001, 0.026927, 0.000000), "scale": Vector3(0.999996, 1.000007, 0.999998)},
	"DEF-brow.B.L.002": {"rot": Quaternion(-0.304004, 0.009492, 0.060796, 0.950682), "pos": Vector3(0.000000, 0.025907, 0.000000), "scale": Vector3(1.000005, 0.999986, 1.000008)},
	"DEF-brow.B.L.003": {"rot": Quaternion(-0.206722, 0.003956, 0.071053, 0.975808), "pos": Vector3(0.000000, 0.015337, 0.000000), "scale": Vector3(0.999999, 1.000002, 1.000000)},
	"DEF-brow.B.L.004": {"rot": Quaternion(0.294987, 0.156075, 0.845012, -0.417825), "pos": Vector3(-0.572691, -1.110376, 0.148576), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-brow.B.R": {"rot": Quaternion(-0.235731, -0.000817, -0.030071, 0.971353), "pos": Vector3(-0.576678, -1.145576, 0.273727), "scale": Vector3(1.033887, 1.033870, 1.033887)},
	"DEF-brow.B.R.001": {"rot": Quaternion(-0.251221, -0.004434, -0.019267, 0.967728), "pos": Vector3(0.000000, 0.026927, 0.000001), "scale": Vector3(0.999994, 1.000008, 0.999997)},
	"DEF-brow.B.R.002": {"rot": Quaternion(-0.304013, -0.009494, -0.060808, 0.950678), "pos": Vector3(0.000000, 0.025907, 0.000000), "scale": Vector3(1.000002, 0.999990, 1.000009)},
	"DEF-brow.B.R.003": {"rot": Quaternion(-0.206717, -0.003955, -0.071043, 0.975810), "pos": Vector3(0.000001, 0.015337, 0.000000), "scale": Vector3(1.000004, 0.999990, 1.000006)},
	"DEF-brow.B.R.004": {"rot": Quaternion(0.857073, 0.364534, 0.223036, -0.287744), "pos": Vector3(-0.565248, -1.115916, 0.206126), "scale": Vector3(1.033879, 1.033883, 1.033879)},
	"DEF-brow.T.L": {"rot": Quaternion(-0.137351, 0.358907, 0.369857, 0.845888), "pos": Vector3(-0.590899, -1.157555, 0.074619), "scale": Vector3(1.033882, 1.033880, 1.033882)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.504988, 0.502247, -0.087452, 0.696482), "pos": Vector3(-0.633650, -1.116906, 0.076573), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.230457, 0.001448, 0.250761, 0.940216), "pos": Vector3(-0.000001, 0.068701, 0.000000), "scale": Vector3(1.000001, 0.999997, 1.000002)},
	"DEF-brow.T.L.003": {"rot": Quaternion(0.916219, 0.280867, -0.093276, 0.270105), "pos": Vector3(-0.569097, -1.089293, 0.152155), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-brow.T.R": {"rot": Quaternion(-0.313493, 0.867878, 0.263219, 0.281470), "pos": Vector3(-0.565361, -1.176562, 0.272072), "scale": Vector3(1.033881, 1.033880, 1.033882)},
	"DEF-brow.T.R.001": {"rot": Quaternion(0.069588, 0.799727, -0.443523, 0.398599), "pos": Vector3(-0.606224, -1.137319, 0.288623), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.230460, -0.001449, -0.250760, 0.940216), "pos": Vector3(0.000000, 0.068700, 0.000000), "scale": Vector3(1.000001, 0.999997, 1.000001)},
	"DEF-brow.T.R.003": {"rot": Quaternion(-0.001788, -0.389601, 0.890777, -0.233932), "pos": Vector3(-0.562161, -1.094455, 0.205778), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-cheek.B.L": {"rot": Quaternion(-0.649683, 0.051600, 0.445121, 0.614098), "pos": Vector3(-0.495179, -1.184716, 0.131516), "scale": Vector3(1.033880, 1.033882, 1.033880)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.666128, 0.000001, 0.080984, 0.741427), "pos": Vector3(0.000000, 0.085693, 0.000000), "scale": Vector3(1.000000, 1.000002, 0.999998)},
	"DEF-cheek.B.R": {"rot": Quaternion(-0.351584, 0.551113, 0.756600, 0.014831), "pos": Vector3(-0.487766, -1.190232, 0.188829), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.666128, 0.000000, -0.080985, 0.741428), "pos": Vector3(0.000000, 0.085693, -0.000001), "scale": Vector3(0.999998, 1.000002, 0.999999)},
	"DEF-cheek.T.L": {"rot": Quaternion(0.283635, 0.073099, -0.693199, 0.658546), "pos": Vector3(-0.590899, -1.157555, 0.074619), "scale": Vector3(1.033880, 1.033883, 1.033880)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.371600, -0.000001, 0.522112, 0.767667), "pos": Vector3(0.000001, 0.058251, -0.000001), "scale": Vector3(0.999999, 1.000001, 1.000000)},
	"DEF-cheek.T.R": {"rot": Quaternion(0.655091, 0.686440, -0.305945, -0.077803), "pos": Vector3(-0.565361, -1.176562, 0.272072), "scale": Vector3(1.033879, 1.033885, 1.033879)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.371602, -0.000001, -0.522112, 0.767666), "pos": Vector3(-0.000001, 0.058252, 0.000000), "scale": Vector3(0.999998, 1.000002, 1.000000)},
	"DEF-chin": {"rot": Quaternion(0.594728, -0.168579, 0.731728, -0.287148), "pos": Vector3(-0.462462, 1.102626, 0.605083), "scale": Vector3(1.033874, 1.033894, 1.033875)},
	"DEF-chin.001": {"rot": Quaternion(-0.505840, 0.000000, -0.000001, 0.862627), "pos": Vector3(0.000000, 0.018714, 0.000000), "scale": Vector3(1.000010, 0.999995, 0.999995)},
	"DEF-chin.L": {"rot": Quaternion(-0.526525, -0.000001, 0.288905, 0.799566), "pos": Vector3(0.000000, 0.069996, 0.000000), "scale": Vector3(0.999999, 1.000001, 1.000000)},
	"DEF-chin.R": {"rot": Quaternion(-0.526525, 0.000001, -0.288905, 0.799566), "pos": Vector3(0.000001, 0.069994, 0.000001), "scale": Vector3(0.999999, 1.000000, 1.000000)},
	"DEF-ear.L": {"rot": Quaternion(-0.251387, 0.656247, 0.342601, 0.623514), "pos": Vector3(-0.513398, -1.303836, 0.178224), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-ear.L.001": {"rot": Quaternion(-0.585794, 0.411780, 0.468292, 0.517673), "pos": Vector3(-0.542516, -1.279268, 0.183461), "scale": Vector3(1.033882, 1.033880, 1.033882)},
	"DEF-ear.L.002": {"rot": Quaternion(0.866041, 0.198630, -0.448385, -0.097316), "pos": Vector3(-0.566401, -1.282352, 0.178007), "scale": Vector3(1.033880, 1.033884, 1.033880)},
	"DEF-ear.L.003": {"rot": Quaternion(-0.517760, -0.000001, -0.192017, 0.833699), "pos": Vector3(0.000000, 0.033813, 0.000000), "scale": Vector3(1.000001, 1.000001, 0.999998)},
	"DEF-ear.L.004": {"rot": Quaternion(0.397461, 0.759547, -0.032685, 0.513853), "pos": Vector3(-0.528519, -1.320014, 0.169710), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-ear.R": {"rot": Quaternion(-0.170805, 0.718525, 0.256472, 0.623514), "pos": Vector3(-0.697522, -1.143194, 0.149318), "scale": Vector3(1.033881, 1.033882, 1.033881)},
	"DEF-ear.R.001": {"rot": Quaternion(-0.284619, 0.572644, 0.623063, 0.450403), "pos": Vector3(-0.719262, -1.112041, 0.155301), "scale": Vector3(1.033880, 1.033883, 1.033881)},
	"DEF-ear.R.002": {"rot": Quaternion(-0.332499, 0.057477, 0.939440, -0.059944), "pos": Vector3(-0.741169, -1.110521, 0.166591), "scale": Vector3(1.033881, 1.033882, 1.033881)},
	"DEF-ear.R.003": {"rot": Quaternion(-0.517758, 0.000000, 0.192015, 0.833701), "pos": Vector3(0.000000, 0.033812, 0.000000), "scale": Vector3(1.000001, 0.999998, 1.000000)},
	"DEF-ear.R.004": {"rot": Quaternion(0.108493, 0.628587, -0.449532, 0.625323), "pos": Vector3(-0.714097, -1.156772, 0.159508), "scale": Vector3(1.033881, 1.033882, 1.033881)},
	"DEF-eye.L": {"rot": Quaternion(0.219674, 0.293736, 0.690430, 0.623513), "pos": Vector3(0.660480, 0.062530, -1.197904), "scale": Vector3(1.033882, 1.033881, 1.033882)},
	"DEF-eye.R": {"rot": Quaternion(0.215683, 0.296589, 0.690468, 0.623514), "pos": Vector3(0.538299, 0.179564, -1.205242), "scale": Vector3(1.033882, 1.033882, 1.033881)},
	"DEF-eye_iris.L": {"rot": Quaternion(-0.000001, 0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000001, 0.043891, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_iris.R": {"rot": Quaternion(-0.000001, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000001, 0.043890, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-eye_master.L": {"rot": Quaternion(0.217683, 0.313889, 0.682143, 0.623514), "pos": Vector3(0.660163, 0.034164, -1.199223), "scale": Vector3(1.033880, 1.033881, 1.033881)},
	"DEF-eye_master.R": {"rot": Quaternion(0.217683, 0.313889, 0.682142, 0.623514), "pos": Vector3(0.539357, 0.143097, -1.209643), "scale": Vector3(1.033880, 1.033881, 1.033881)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.092475, -0.008240, -0.047184, 0.994562), "pos": Vector3(0.004651, 0.065380, -0.006364), "scale": Vector3(0.995891, 0.996725, 1.007421)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.125483, 0.012671, 0.042809, 0.991091), "pos": Vector3(-0.006596, 0.061579, 0.003613), "scale": Vector3(1.008166, 1.008299, 0.983384)},
	"DEF-f_index.02.L": {"rot": Quaternion(0.068103, 0.001967, -0.014956, 0.997564), "pos": Vector3(0.001716, 0.048381, -0.000431), "scale": Vector3(0.997506, 1.000137, 1.002351)},
	"DEF-f_index.02.R": {"rot": Quaternion(-0.096178, -0.004815, 0.014553, 0.995246), "pos": Vector3(-0.003691, 0.048233, 0.002022), "scale": Vector3(0.995989, 0.989606, 1.014247)},
	"DEF-f_index.03.L": {"rot": Quaternion(0.187960, 0.009033, 0.007150, 0.982109), "pos": Vector3(0.001070, 0.026745, -0.000205), "scale": Vector3(1.000516, 0.994090, 1.005361)},
	"DEF-f_index.03.R": {"rot": Quaternion(0.023350, -0.007390, -0.008880, 0.999661), "pos": Vector3(-0.002189, 0.026656, 0.000981), "scale": Vector3(1.003516, 1.000688, 0.995782)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.027642, -0.070525, 0.051991, 0.995771), "pos": Vector3(0.004795, 0.070810, -0.005605), "scale": Vector3(1.006612, 0.997073, 0.996362)},
	"DEF-f_middle.01.R": {"rot": Quaternion(0.061475, 0.071417, -0.058935, 0.993804), "pos": Vector3(-0.007491, 0.070300, 0.003478), "scale": Vector3(1.000649, 1.003741, 0.995649)},
	"DEF-f_middle.02.L": {"rot": Quaternion(0.085000, 0.026117, -0.026355, 0.995690), "pos": Vector3(0.001848, 0.057618, -0.000827), "scale": Vector3(0.992753, 0.999763, 1.007431)},
	"DEF-f_middle.02.R": {"rot": Quaternion(-0.079686, -0.030586, 0.021967, 0.996109), "pos": Vector3(-0.004798, 0.057429, 0.001740), "scale": Vector3(0.996069, 0.997726, 1.006178)},
	"DEF-f_middle.03.L": {"rot": Quaternion(0.178342, -0.025701, 0.008494, 0.983596), "pos": Vector3(0.000940, 0.024140, -0.000238), "scale": Vector3(1.003818, 0.991378, 1.004749)},
	"DEF-f_middle.03.R": {"rot": Quaternion(0.013996, 0.027129, -0.004390, 0.999524), "pos": Vector3(-0.002080, 0.024058, 0.000781), "scale": Vector3(0.998996, 1.000140, 1.000862)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(-0.004013, -0.067076, 0.142276, 0.987544), "pos": Vector3(0.003796, 0.071008, -0.004507), "scale": Vector3(1.002478, 1.002982, 0.994596)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(0.030042, 0.064404, -0.149931, 0.986139), "pos": Vector3(-0.004724, 0.074566, 0.001199), "scale": Vector3(0.980762, 1.021747, 0.997121)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(0.075689, -0.031277, 0.048915, 0.995440), "pos": Vector3(0.001434, 0.042626, -0.000516), "scale": Vector3(1.010898, 0.988821, 1.000159)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(-0.088599, 0.039129, -0.040961, 0.994455), "pos": Vector3(-0.003579, 0.042505, 0.000951), "scale": Vector3(1.009174, 0.979461, 1.011072)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(0.169727, -0.031211, 0.020610, 0.984781), "pos": Vector3(0.000677, 0.018895, -0.000312), "scale": Vector3(1.005955, 0.985307, 1.008578)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(0.005253, 0.034093, -0.016161, 0.999274), "pos": Vector3(-0.001600, 0.018836, 0.000266), "scale": Vector3(1.002275, 0.994780, 1.002940)},
	"DEF-f_ring.01.L": {"rot": Quaternion(0.004853, -0.009593, 0.115356, 0.993266), "pos": Vector3(0.003855, 0.071542, -0.005429), "scale": Vector3(1.004900, 0.998887, 0.996273)},
	"DEF-f_ring.01.R": {"rot": Quaternion(0.039105, 0.008204, -0.120429, 0.991918), "pos": Vector3(-0.006711, 0.073492, 0.001772), "scale": Vector3(0.995454, 1.008794, 0.995749)},
	"DEF-f_ring.02.L": {"rot": Quaternion(0.075872, -0.000845, 0.006828, 0.997094), "pos": Vector3(0.001884, 0.057923, -0.000776), "scale": Vector3(1.001057, 0.995144, 1.003778)},
	"DEF-f_ring.02.R": {"rot": Quaternion(-0.088769, 0.001725, -0.005712, 0.996034), "pos": Vector3(-0.004857, 0.057739, 0.001665), "scale": Vector3(1.001936, 0.988460, 1.009495)},
	"DEF-f_ring.03.L": {"rot": Quaternion(0.179197, -0.061962, 0.016152, 0.981727), "pos": Vector3(0.000860, 0.022833, -0.000299), "scale": Vector3(1.008356, 0.986688, 1.004822)},
	"DEF-f_ring.03.R": {"rot": Quaternion(0.015060, 0.063942, -0.006527, 0.997819), "pos": Vector3(-0.001990, 0.022754, 0.000582), "scale": Vector3(0.996886, 0.998996, 1.004108)},
	"DEF-foot.L": {"rot": Quaternion(-0.386581, 0.169744, 0.011533, 0.906426), "pos": Vector3(-0.009659, 0.263856, 0.043889), "scale": Vector3(0.854864, 1.143217, 1.815801)},
	"DEF-foot.R": {"rot": Quaternion(-0.351931, -0.179606, 0.053111, 0.917096), "pos": Vector3(0.007445, 0.266758, 0.029158), "scale": Vector3(0.917448, 1.420448, 1.590941)},
	"DEF-forearm.L": {"rot": Quaternion(0.565231, 0.234394, -0.166927, 0.773116), "pos": Vector3(0.001579, 0.163230, 0.005160), "scale": Vector3(1.048352, 0.972759, 1.025531)},
	"DEF-forearm.L.001": {"rot": Quaternion(0.006098, 0.086311, -0.000634, 0.996249), "pos": Vector3(-0.002635, 0.107669, -0.015474), "scale": Vector3(1.114937, 0.998827, 1.120339)},
	"DEF-forearm.R": {"rot": Quaternion(0.779070, -0.211100, 0.325822, 0.492266), "pos": Vector3(-0.009721, 0.142794, 0.011608), "scale": Vector3(1.073881, 0.890245, 1.050061)},
	"DEF-forearm.R.001": {"rot": Quaternion(-0.002157, -0.243680, 0.000647, 0.969853), "pos": Vector3(0.000143, 0.108820, 0.004220), "scale": Vector3(1.038802, 0.999704, 1.060110)},
	"DEF-forehead.L": {"rot": Quaternion(0.914577, 0.397818, -0.038841, -0.061490), "pos": Vector3(-0.601043, -1.059422, 0.158491), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.882222, 0.454662, -0.121429, 0.014906), "pos": Vector3(-0.616461, -1.063194, 0.123167), "scale": Vector3(1.033875, 1.033892, 1.033876)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.824977, 0.356007, -0.431032, 0.082967), "pos": Vector3(-0.653968, -1.094313, 0.081816), "scale": Vector3(1.033882, 1.033879, 1.033882)},
	"DEF-forehead.R": {"rot": Quaternion(0.040628, -0.077011, 0.913720, -0.396905), "pos": Vector3(-0.593938, -1.064711, 0.213423), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-forehead.R.001": {"rot": Quaternion(-0.050441, -0.156616, 0.885063, -0.435421), "pos": Vector3(-0.600038, -1.075417, 0.250136), "scale": Vector3(1.033879, 1.033885, 1.033879)},
	"DEF-forehead.R.002": {"rot": Quaternion(-0.354030, -0.205771, 0.861612, -0.299908), "pos": Vector3(-0.626653, -1.114643, 0.293009), "scale": Vector3(1.033883, 1.033878, 1.033883)},
	"DEF-hand.L": {"rot": Quaternion(-0.448053, 0.084917, 0.158013, 0.875825), "pos": Vector3(0.000037, 0.107593, -0.015189), "scale": Vector3(1.110258, 1.184978, 0.859939)},
	"DEF-hand.R": {"rot": Quaternion(-0.278835, -0.244205, -0.049671, 0.927441), "pos": Vector3(0.002284, 0.108833, 0.003842), "scale": Vector3(1.083430, 0.946214, 1.061516)},
	"DEF-jaw": {"rot": Quaternion(0.457714, 0.096460, 0.744675, -0.476080), "pos": Vector3(-0.504325, 1.130351, 0.620422), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-jaw.L": {"rot": Quaternion(-0.117309, -0.552655, -0.384282, 0.730163), "pos": Vector3(-0.620083, 1.022079, 0.652929), "scale": Vector3(1.033880, 1.033882, 1.033880)},
	"DEF-jaw.L.001": {"rot": Quaternion(-0.298707, 0.000000, 0.157657, 0.941232), "pos": Vector3(0.000001, 0.055257, 0.000000), "scale": Vector3(1.000001, 0.999999, 1.000001)},
	"DEF-jaw.R": {"rot": Quaternion(0.060778, -0.562562, -0.593059, 0.572810), "pos": Vector3(-0.592722, 1.155089, 0.487179), "scale": Vector3(1.033880, 1.033883, 1.033880)},
	"DEF-jaw.R.001": {"rot": Quaternion(-0.298707, 0.000000, -0.157656, 0.941232), "pos": Vector3(-0.000001, 0.055256, 0.000000), "scale": Vector3(1.000001, 0.999999, 1.000000)},
	"DEF-jaw_master": {"rot": Quaternion(-0.217683, -0.398011, -0.636735, 0.623514), "pos": Vector3(-0.606402, 1.088584, 0.570054), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-lid.B.L": {"rot": Quaternion(0.826952, -0.165352, 0.536921, -0.022892), "pos": Vector3(0.614791, 0.056444, -1.171669), "scale": Vector3(1.033881, 1.033882, 1.033880)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.097238, -0.016501, -0.126258, 0.987082), "pos": Vector3(0.000000, 0.012511, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.224861, -0.023277, -0.148981, 0.962653), "pos": Vector3(-0.000001, 0.016664, 0.000000), "scale": Vector3(1.000000, 0.999999, 1.000001)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.022742, -0.014687, -0.315980, 0.948380), "pos": Vector3(0.000001, 0.019080, -0.000001), "scale": Vector3(0.999993, 1.000015, 0.999993)},
	"DEF-lid.B.R": {"rot": Quaternion(-0.319554, 0.793181, -0.032143, 0.517412), "pos": Vector3(0.500417, 0.115640, -1.177332), "scale": Vector3(1.033878, 1.033887, 1.033879)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.097239, 0.016502, 0.126256, 0.987082), "pos": Vector3(-0.000001, 0.012512, 0.000000), "scale": Vector3(1.000005, 0.999991, 1.000004)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.224859, 0.023275, 0.148986, 0.962653), "pos": Vector3(0.000000, 0.016664, 0.000000), "scale": Vector3(0.999998, 1.000003, 0.999999)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.022745, 0.014688, 0.315967, 0.948384), "pos": Vector3(0.000000, 0.019080, -0.000001), "scale": Vector3(0.999999, 1.000003, 0.999998)},
	"DEF-lid.T.L": {"rot": Quaternion(0.213160, 0.878671, 0.380186, 0.194831), "pos": Vector3(0.633554, 0.002754, -1.167708), "scale": Vector3(1.033876, 1.033891, 1.033877)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.145648, 0.031516, -0.342099, 0.927772), "pos": Vector3(0.000001, 0.013586, -0.000001), "scale": Vector3(1.000002, 0.999993, 1.000005)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.158857, 0.029526, -0.159875, 0.973824), "pos": Vector3(-0.000001, 0.021752, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.244099, -0.002717, -0.303551, 0.921013), "pos": Vector3(0.000001, 0.014575, 0.000000), "scale": Vector3(0.999995, 1.000009, 0.999996)},
	"DEF-lid.T.R": {"rot": Quaternion(0.804389, 0.341058, 0.220769, 0.433472), "pos": Vector3(0.504935, 0.172091, -1.183907), "scale": Vector3(1.033872, 1.033899, 1.033872)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.145647, -0.031517, 0.342105, 0.927770), "pos": Vector3(0.000000, 0.013585, 0.000000), "scale": Vector3(0.999999, 0.999995, 1.000007)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.158856, -0.029528, 0.159885, 0.973822), "pos": Vector3(0.000000, 0.021753, 0.000000), "scale": Vector3(0.999995, 1.000007, 0.999997)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.244101, 0.002722, 0.303535, 0.921018), "pos": Vector3(-0.000001, 0.014574, 0.000001), "scale": Vector3(0.999997, 1.000002, 1.000002)},
	"DEF-lip.B.L": {"rot": Quaternion(0.867565, -0.317548, -0.154894, 0.350003), "pos": Vector3(-0.474643, 1.057938, 0.567211), "scale": Vector3(1.033881, 1.033879, 1.033882)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.087973, 0.029605, 0.163553, 0.982158), "pos": Vector3(0.000000, 0.015502, 0.000000), "scale": Vector3(0.999999, 1.000004, 0.999998)},
	"DEF-lip.B.R": {"rot": Quaternion(0.033481, 0.849830, -0.434053, -0.297095), "pos": Vector3(-0.474643, 1.057938, 0.567211), "scale": Vector3(1.033881, 1.033882, 1.033881)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.087983, -0.029606, -0.163557, 0.982157), "pos": Vector3(0.000000, 0.015502, 0.000001), "scale": Vector3(0.999999, 1.000002, 0.999999)},
	"DEF-lip.T.L": {"rot": Quaternion(0.755806, -0.360493, -0.250741, 0.485727), "pos": Vector3(-0.480565, 1.044915, 0.555784), "scale": Vector3(1.033876, 1.033891, 1.033876)},
	"DEF-lip.T.L.001": {"rot": Quaternion(-0.002942, -0.082346, 0.196989, 0.976937), "pos": Vector3(-0.000001, 0.016617, 0.000000), "scale": Vector3(1.000008, 0.999982, 1.000010)},
	"DEF-lip.T.R": {"rot": Quaternion(0.066695, 0.890927, -0.251118, -0.372480), "pos": Vector3(-0.480565, 1.044915, 0.555784), "scale": Vector3(1.033877, 1.033888, 1.033878)},
	"DEF-lip.T.R.001": {"rot": Quaternion(-0.002938, 0.082346, -0.196992, 0.976936), "pos": Vector3(0.000001, 0.016617, 0.000001), "scale": Vector3(1.000005, 0.999989, 1.000006)},
	"DEF-nose": {"rot": Quaternion(-0.567358, -0.444377, 0.605288, -0.338024), "pos": Vector3(-0.542420, -1.122168, 0.173048), "scale": Vector3(1.033875, 1.033893, 1.033875)},
	"DEF-nose.001": {"rot": Quaternion(-0.148098, 0.000000, 0.000000, 0.988973), "pos": Vector3(0.000000, 0.021988, -0.000001), "scale": Vector3(1.000010, 0.999983, 1.000008)},
	"DEF-nose.002": {"rot": Quaternion(0.609864, -0.497254, 0.434619, -0.438077), "pos": Vector3(0.491645, 0.006837, -1.105064), "scale": Vector3(1.033888, 1.033868, 1.033888)},
	"DEF-nose.003": {"rot": Quaternion(0.262793, 0.000000, -0.000001, 0.964852), "pos": Vector3(0.000000, 0.015604, 0.000000), "scale": Vector3(0.999988, 1.000017, 0.999993)},
	"DEF-nose.004": {"rot": Quaternion(-0.609308, -0.354705, 0.661838, -0.254753), "pos": Vector3(-0.491695, -1.160989, 0.162750), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-nose.L": {"rot": Quaternion(-0.023362, -0.176838, 0.035902, 0.983308), "pos": Vector3(0.000000, 0.045920, 0.000000), "scale": Vector3(0.999999, 1.000002, 0.999998)},
	"DEF-nose.L.001": {"rot": Quaternion(0.308147, 0.430908, 0.384140, 0.756175), "pos": Vector3(0.503067, -0.011812, -1.133931), "scale": Vector3(1.033881, 1.033880, 1.033882)},
	"DEF-nose.R": {"rot": Quaternion(-0.023359, 0.176837, -0.035904, 0.983308), "pos": Vector3(0.000001, 0.045920, 0.000001), "scale": Vector3(1.000001, 0.999999, 1.000000)},
	"DEF-nose.R.001": {"rot": Quaternion(0.349811, 0.430676, 0.766524, 0.323407), "pos": Vector3(0.498689, 0.022042, -1.137170), "scale": Vector3(1.033881, 1.033880, 1.033882)},
	"DEF-palm.01.L": {"rot": Quaternion(0.000306, 0.002391, -0.001979, 0.999995), "pos": Vector3(0.000710, -0.000357, -0.000659), "scale": Vector3(1.000055, 0.994966, 1.005032)},
	"DEF-palm.01.R": {"rot": Quaternion(-0.001628, 0.000651, -0.000740, 0.999998), "pos": Vector3(-0.001623, -0.001631, 0.001037), "scale": Vector3(1.023091, 0.972423, 1.003888)},
	"DEF-palm.02.L": {"rot": Quaternion(-0.000149, 0.002069, -0.002064, 0.999996), "pos": Vector3(0.000664, 0.000089, -0.000246), "scale": Vector3(0.988704, 1.005061, 1.006217)},
	"DEF-palm.02.R": {"rot": Quaternion(-0.002014, 0.000737, -0.002324, 0.999995), "pos": Vector3(-0.002124, -0.000159, 0.000981), "scale": Vector3(0.990583, 1.013839, 0.995483)},
	"DEF-palm.03.L": {"rot": Quaternion(-0.000725, 0.001920, -0.002091, 0.999996), "pos": Vector3(0.000490, 0.000504, 0.000071), "scale": Vector3(0.988029, 1.014011, 0.997867)},
	"DEF-palm.03.R": {"rot": Quaternion(-0.001721, 0.000505, -0.003650, 0.999992), "pos": Vector3(-0.001885, 0.001214, 0.000365), "scale": Vector3(0.958243, 1.041397, 0.998686)},
	"DEF-palm.04.L": {"rot": Quaternion(-0.000770, 0.001523, -0.002130, 0.999996), "pos": Vector3(0.000223, 0.000879, 0.000463), "scale": Vector3(0.973745, 1.021118, 1.004637)},
	"DEF-palm.04.R": {"rot": Quaternion(-0.001921, 0.000475, -0.003596, 0.999992), "pos": Vector3(-0.001106, 0.002331, -0.000036), "scale": Vector3(0.948824, 1.059028, 0.989093)},
	"DEF-pelvis.L": {"rot": Quaternion(0.620833, 0.484270, 0.478314, 0.388927), "pos": Vector3(0.120659, -0.157989, -0.680001), "scale": Vector3(1.033880, 1.033881, 1.033881)},
	"DEF-pelvis.R": {"rot": Quaternion(0.295993, 0.870759, 0.053879, 0.388927), "pos": Vector3(-0.303903, -0.235236, -0.595169), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-shin.L": {"rot": Quaternion(0.494504, -0.283713, 0.127472, 0.811618), "pos": Vector3(0.000001, 0.198955, 0.000000), "scale": Vector3(1.503041, 0.622861, 1.130663)},
	"DEF-shin.L.001": {"rot": Quaternion(-0.051588, 0.155801, -0.001099, 0.986440), "pos": Vector3(0.001307, 0.265269, 0.024290), "scale": Vector3(1.144927, 0.990537, 1.145854)},
	"DEF-shin.R": {"rot": Quaternion(0.542661, 0.278430, -0.150129, 0.778111), "pos": Vector3(0.000000, 0.198955, 0.000000), "scale": Vector3(1.466510, 0.622733, 1.121815)},
	"DEF-shin.R.001": {"rot": Quaternion(-0.033616, -0.168679, 0.001694, 0.985096), "pos": Vector3(-0.000782, 0.267371, 0.016012), "scale": Vector3(1.142705, 0.995993, 1.127723)},
	"DEF-shoulder.L": {"rot": Quaternion(0.417120, -0.334563, 0.552808, 0.639126), "pos": Vector3(0.035394, -0.462771, -1.213817), "scale": Vector3(1.034110, 1.033559, 1.033981)},
	"DEF-shoulder.R": {"rot": Quaternion(-0.417120, 0.334563, 0.552808, 0.639126), "pos": Vector3(-0.078896, 0.421905, -1.220913), "scale": Vector3(1.034110, 1.033559, 1.033981)},
	"DEF-spine": {"rot": Quaternion(0.117728, 0.173810, 0.725261, 0.655688), "pos": Vector3(0.142600, -0.035875, 0.305544), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-spine.001": {"rot": Quaternion(-0.105024, -0.000944, -0.004193, 0.994460), "pos": Vector3(0.000001, 0.161688, 0.000000), "scale": Vector3(0.852300, 1.376623, 0.852300)},
	"DEF-spine.002": {"rot": Quaternion(0.069181, -0.030999, 0.164868, 0.983398), "pos": Vector3(0.000000, 0.146198, 0.000000), "scale": Vector3(1.034714, 0.955804, 1.057947)},
	"DEF-spine.003": {"rot": Quaternion(-0.111542, -0.063517, -0.216013, 0.967917), "pos": Vector3(-0.016568, 0.131896, 0.007293), "scale": Vector3(1.141440, 0.752486, 1.114344)},
	"DEF-spine.004": {"rot": Quaternion(0.229470, -0.014034, 0.171620, 0.957963), "pos": Vector3(0.001778, 0.109919, -0.000530), "scale": Vector3(0.865218, 1.348791, 0.856636)},
	"DEF-spine.005": {"rot": Quaternion(-0.019529, 0.006095, -0.003085, 0.999786), "pos": Vector3(0.001739, 0.083554, 0.000394), "scale": Vector3(1.000396, 1.000846, 0.999252)},
	"DEF-spine.006": {"rot": Quaternion(0.146924, 0.015993, -0.112079, 0.982647), "pos": Vector3(0.001407, 0.090090, -0.001309), "scale": Vector3(1.155198, 0.786139, 1.151092)},
	"DEF-teeth.B": {"rot": Quaternion(-0.217683, -0.313889, 0.682142, 0.623514), "pos": Vector3(-0.479707, -0.005446, -1.130259), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-teeth.T": {"rot": Quaternion(-0.217683, -0.313889, 0.682142, 0.623514), "pos": Vector3(-0.493426, -0.004098, -1.133099), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-temple.L": {"rot": Quaternion(-0.665557, -0.222743, 0.670977, -0.239187), "pos": Vector3(-0.658465, -1.154725, 0.065521), "scale": Vector3(1.033881, 1.033880, 1.033881)},
	"DEF-temple.R": {"rot": Quaternion(-0.598606, -0.327832, 0.720016, -0.125592), "pos": Vector3(-0.628361, -1.177131, 0.298275), "scale": Vector3(1.033882, 1.033879, 1.033882)},
	"DEF-thigh.L": {"rot": Quaternion(0.409729, 0.522683, -0.108897, 0.739639), "pos": Vector3(0.079650, 0.075816, 0.019651), "scale": Vector3(0.872921, 1.312355, 0.872921)},
	"DEF-thigh.L.001": {"rot": Quaternion(0.000000, -0.311623, 0.000000, 0.950206), "pos": Vector3(-0.000001, 0.198956, 0.000000), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-thigh.R": {"rot": Quaternion(0.248831, -0.703479, 0.180212, 0.640877), "pos": Vector3(-0.079649, 0.075817, 0.019652), "scale": Vector3(0.897293, 1.242030, 0.897292)},
	"DEF-thigh.R.001": {"rot": Quaternion(0.000000, 0.312048, 0.000000, 0.950066), "pos": Vector3(0.000000, 0.198956, 0.000001), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-thumb.01.L": {"rot": Quaternion(-0.062374, 0.709966, 0.169609, 0.680655), "pos": Vector3(0.002184, -0.001524, 0.012464), "scale": Vector3(1.012706, 0.970611, 1.016119)},
	"DEF-thumb.01.R": {"rot": Quaternion(-0.065689, -0.708233, -0.170145, 0.682012), "pos": Vector3(-0.002322, -0.001914, 0.014049), "scale": Vector3(0.988857, 0.942551, 1.064834)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.195041, 0.007691, -0.028376, 0.980354), "pos": Vector3(0.001595, 0.081367, 0.002036), "scale": Vector3(0.999469, 1.018996, 0.981183)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.192544, -0.007952, 0.030415, 0.980785), "pos": Vector3(0.004427, 0.081194, 0.003297), "scale": Vector3(1.006250, 1.025664, 0.967279)},
	"DEF-thumb.03.L": {"rot": Quaternion(0.057921, -0.018647, -0.019373, 0.997959), "pos": Vector3(0.000195, 0.029500, 0.000503), "scale": Vector3(0.996915, 1.003889, 0.999182)},
	"DEF-thumb.03.R": {"rot": Quaternion(0.058550, 0.019315, 0.018756, 0.997921), "pos": Vector3(0.001575, 0.029445, 0.001084), "scale": Vector3(1.005665, 1.004396, 0.989876)},
	"DEF-toe.L": {"rot": Quaternion(-0.006126, 0.972655, -0.227965, 0.044009), "pos": Vector3(-0.018343, 0.095207, 0.024301), "scale": Vector3(0.986503, 0.649862, 1.343573)},
	"DEF-toe.R": {"rot": Quaternion(0.032370, 0.985637, -0.161081, -0.039038), "pos": Vector3(0.029910, 0.093411, 0.036196), "scale": Vector3(0.976648, 0.692230, 1.286913)},
	"DEF-tongue": {"rot": Quaternion(-0.495663, 0.739737, -0.128972, -0.436432), "pos": Vector3(-0.490915, 1.069354, 0.573686), "scale": Vector3(1.033881, 1.033880, 1.033882)},
	"DEF-tongue.001": {"rot": Quaternion(-0.185162, 0.000000, 0.000000, 0.982708), "pos": Vector3(0.000000, 0.019860, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-tongue.002": {"rot": Quaternion(-0.360017, 0.000000, 0.000000, 0.932946), "pos": Vector3(0.000000, 0.026375, 0.000001), "scale": Vector3(0.999997, 1.000006, 0.999998)},
	"DEF-upper_arm.L": {"rot": Quaternion(0.038519, -0.316810, 0.812321, -0.488142), "pos": Vector3(0.147184, 0.131854, 0.009391), "scale": Vector3(0.985029, 0.985029, 0.985029)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(0.000000, 0.233563, 0.000000, 0.972342), "pos": Vector3(0.003751, 0.163230, 0.003880), "scale": Vector3(1.000001, 1.000001, 1.000001)},
	"DEF-upper_arm.R": {"rot": Quaternion(-0.331639, -0.395742, 0.461008, 0.721717), "pos": Vector3(-0.116787, 0.244210, -0.035402), "scale": Vector3(0.985029, 0.985029, 0.985029)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(0.000000, -0.212740, 0.000000, 0.977109), "pos": Vector3(-0.013667, 0.142796, 0.006514), "scale": Vector3(1.000001, 1.000001, 1.000001)},
	"breast.L.002": {"rot": Quaternion(0.141074, 0.035071, 0.122047, 0.981821), "pos": Vector3(0.000046, 0.050634, -0.000044), "scale": Vector3(1.000325, 0.998901, 1.000772)},
	"breast.L.004": {"rot": Quaternion(0.267582, 0.214543, 0.786316, 0.513885), "pos": Vector3(0.408214, 0.098677, -1.074788), "scale": Vector3(1.034778, 1.032735, 1.034138)},
	"breast.R.002": {"rot": Quaternion(0.141074, -0.035070, -0.122047, 0.981821), "pos": Vector3(0.000030, 0.050635, 0.000056), "scale": Vector3(0.999824, 1.001072, 0.999104)},
	"breast.R.004": {"rot": Quaternion(0.141471, 0.319669, 0.447088, 0.823353), "pos": Vector3(0.238880, 0.261892, -1.097568), "scale": Vector3(1.032523, 1.035030, 1.034096)},
	"butt.l": {"rot": Quaternion(0.566655, 0.670496, 0.470199, 0.090828), "pos": Vector3(-0.002847, 0.854198, 0.272587), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"butt.r": {"rot": Quaternion(-0.216057, 0.406467, -0.535601, 0.707980), "pos": Vector3(0.197086, 0.892584, 0.091753), "scale": Vector3(1.033880, 1.033881, 1.033881)},
}

## Peca (penis_hibana.glb): postura base do esqueleto da peca
## (15 ossos, locais no espaco do esqueleto, medidos no hibana_amazon.blend, frame
## base 686). O no do modelo fica na identidade — a peca e posada
## como um personagem (captura a dobra da haste, que um transform
## rigido do no nao captura).
## DESVIO DELIBERADO (2026-12-10, Fidelidade V30, V-VAL-15): as posicoes locais de
## Bone/Bone.002/Bone.001 foram escaladas por k=0,616 para normalizar o comprimento
## da peca (244,2 mm) ao canonico da ride/ass/boner (150,4 mm, medido no HEAD
## 2f65863). Rotacoes e escalas dos ossos nao mudam: a dobra e o diametro da haste
## (~105 mm) ficam intactos; so o comprimento muda. A BASE_POSE dela nao foi tocada.
const PENIS_BASE_POSE := {
	"Bone": {"rot": Quaternion(-0.145091, 0.876801, 0.458367, 0.008307), "pos": Vector3(-0.013005, 0.036801, 0.006784), "scale": Vector3(1.320044, 1.125270, 1.248524)},
	"Bone.001": {"rot": Quaternion(0.123270, -0.029390, 0.062632, 0.989959), "pos": Vector3(0.003442, 0.085682, -0.003059), "scale": Vector3(1.148128, 1.312626, 1.148243)},
	"Bone.002": {"rot": Quaternion(0.174506, -0.045567, -0.031059, 0.983111), "pos": Vector3(0.004027, 0.080409, 0.004425), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-Bone": {"rot": Quaternion(-0.180930, 0.884108, 0.429655, 0.031858), "pos": Vector3(-0.021118, 0.059759, 0.011017), "scale": Vector3(1.344132, 1.090465, 1.266905)},
	"DEF-Bone.001": {"rot": Quaternion(0.150021, -0.022149, 0.105550, 0.982783), "pos": Vector3(-0.006135, 0.138174, -0.005577), "scale": Vector3(1.146719, 1.295868, 1.163343)},
	"DEF-Bone.002": {"rot": Quaternion(0.144279, -0.032862, -0.034518, 0.988389), "pos": Vector3(-0.002655, 0.135184, -0.000279), "scale": Vector3(0.983295, 1.041027, 0.982241)},
	"ORG-Bone": {"rot": Quaternion(-0.180930, 0.884108, 0.429655, 0.031858), "pos": Vector3(-0.021118, 0.059759, 0.011017), "scale": Vector3(1.344132, 1.090465, 1.266905)},
	"ORG-Bone.001": {"rot": Quaternion(0.150021, -0.022149, 0.105550, 0.982783), "pos": Vector3(-0.006135, 0.138174, -0.005577), "scale": Vector3(1.146719, 1.295868, 1.163343)},
	"ORG-Bone.002": {"rot": Quaternion(0.144279, -0.032862, -0.034518, 0.988389), "pos": Vector3(-0.002655, 0.135184, -0.000279), "scale": Vector3(0.983295, 1.041027, 0.982241)},
	"balls.bone": {"rot": Quaternion(0.998003, 0.000414, -0.001969, -0.063127), "pos": Vector3(0.000080, 0.007671, -0.065414), "scale": Vector3(1.000000, 1.000707, 1.000010)},
	"root": {"rot": Quaternion(-0.395596, 0.599164, 0.295174, 0.630380), "pos": Vector3(0.389878, 0.845655, 0.102842), "scale": Vector3(1.742631, 1.616788, 1.617105)},
	"tweak_Bone": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"tweak_Bone.001": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"tweak_Bone.002": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"tweak_Bone.003": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.138604, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
}


func penis_base_pose() -> Dictionary:
	return PENIS_BASE_POSE


func male_base_pose() -> Dictionary:
	return MALE_BASE_POSE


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
