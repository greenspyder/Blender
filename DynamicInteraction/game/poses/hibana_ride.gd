extends RefCounted
## Menu V2 pose: ride — Hibana cavalgando (traseira / vaginal).
##
## Fonte: blender-models/hibana_ride.blend, acao kat.001, armature rig.002.
## Frames de foco 221-261: um ciclo de thrust completo, medido na matriz
## avaliada (pb.matrix). Tudo keyframed — sem fisica, mola, driver, shape
## keys, soft body ou cloth em body.011. A replicacao no Godot e um
## movimento secundario com atraso, travado no ciclo de thrust.
##
## Ciclo: 40 frames a 24 fps = 0,6 Hz (periodo 1,667 s).
## Quadril (hips): rotX 13,9 deg, locZ 51 mm (sobe/desce), locX 31 mm.
## Peitos (DEF-breast.L/R): rotX ~13,6 deg, locX ~78 mm, locZ ~32 mm;
## o pico de rotX cai ~17 frames DEPOIS do quadril (lag de 0,425 ciclo).
## Nadegas (DEF-ass.L/R): locZ ~84-100 mm, locX ~20-26 mm. A rotacao
## em Euler das nadegas nao e confiavel (volta de angulo: 354/192 deg),
## por isso as nadegas sao dirigidas so por translacao.
##
## Eixos: medicao do Blender em espaco de mundo, mapeada para o espaco do
## esqueleto do Godot (Blender X -> Godot X lateral; Blender Y -> Godot Z
## profundidade; Blender Z -> Godot Y altura). Na cavalgada o movimento
## dominante e vertical (sobe/desce) com balanco lateral; quase nao ha
## avancado/recuo em profundidade.
##
## Peca: o penis novo do agente 2 (penis.001 do hibana_blow),
## res://assets/penis_hibana.glb, engajado na ancora vaginal da Hibana
## (adult_interaction.HIBANA_ANCHORS["vaginal"]).
## Lineart: malha bakada do Line Art do agente 3, seguida pelo rig.
## Este arquivo nao carrega nenhum dos dois (sao verificados com
## ResourceLoader.exists); o Menu V2 os resolve na integracao.

const POSE_ID := "ride"
const POSE_NAME := "Cavalgada (traseira)"
const PRIMARY_ZONE := "vaginal"
const CHARACTER := "hibana"

## Frames de foco no hibana_ride.blend (um ciclo de thrust).
const FOCUS_START := 221
const FOCUS_END := 261
const CYCLE_FRAMES := 40
const CYCLE_FPS := 24.0
const CYCLE_HZ := 0.6
const CYCLE_PERIOD := 1.0 / CYCLE_HZ

## Enquadramento da estacao traseira (mesmo da "rear" legada):
## base 6, zoom 1,00, reach 0,60, altura 0,10, chao 0,10, push 0,090,
## pull 0,50, shift 0,03, de costas.
const FRAMING := {"base": 6, "zoom": 1.0, "reach": 0.60, "height": 0.10, "floor": 0.10, "push": 0.090, "pull": 0.50, "shift": 0.03, "face": "back", "pose": "rear"}

const PENIS_PATH := "res://assets/penis_hibana.glb"
const LINEART_PATH := "res://assets/hibana_lineart.glb"
## Chave da ancora vaginal em adult_interaction.HIBANA_ANCHORS.
const ANCHOR_KIND := "vaginal"

## Canais de movimento. Cada canal: osso do esqueleto Godot, amplitude de
## rotacao (radianos, por eixo) e de translacao (metros, por eixo), e a
## fase de pico (em ciclos, 0-1) de cada eixo, medida a partir do inicio
## do ciclo (frame 221). O valor de um eixo e amp * cos(TAU * (fase - pico)):
## maximo na fase de pico medida, minimo meio ciclo depois.
## CORRIGIDO (2026-12-09): os valores sao DESVIOS LOCAIS em relacao a
## postura base (frame 241), ajustados por cosseno aos locais medidos no
## Blender a cada 2 frames no foco (rmse <= 1,6 deg / <= 1,0 mm, exceto
## roty das nadegas, rmse <= 1,6 deg). Antes eram faixas GLOBAIS aplicadas
## como offsets locais — o que duplicava o movimento do pai: os seios
## quase nao se movem localmente (<= 0,8 deg / <= 0,6 mm; o balanco global
## deles vem da coluna) e as nadegas giram localmente ~15 deg (o arquivo
## anterior as dirigia so por translacao, o que estava errado). Por isso
## os canais dos seios sao zero e os das nadegas tem rotacao.
const CHANNELS := [
	{
		"bone": "DEF-spine", "label": "spine",
		"amp_rot": Vector3(0.12113, 0.00623, 0.00612),
		"peak_rot": Vector3(0.000, 0.500, 0.500),
		"amp_pos": Vector3(0.01505, 0.00473, 0.05132),
		"peak_pos": Vector3(0.500, 0.000, 0.000),
	},
	{
		"bone": "DEF-breast.L", "label": "breast_l",
		"amp_rot": Vector3.ZERO,
		"peak_rot": Vector3.ZERO,
		"amp_pos": Vector3.ZERO,
		"peak_pos": Vector3.ZERO,
	},
	{
		"bone": "DEF-breast.R", "label": "breast_r",
		"amp_rot": Vector3.ZERO,
		"peak_rot": Vector3.ZERO,
		"amp_pos": Vector3.ZERO,
		"peak_pos": Vector3.ZERO,
	},
	{
		"bone": "DEF-forearm.R", "label": "forearm_r",
		"amp_rot": Vector3(0.23335, 0.05003, 0.01256),
		"peak_rot": Vector3(0.695, 0.740, 0.260),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00305),
		"peak_pos": Vector3(0.395, 0.950, 0.693),
	},
	{
		"bone": "DEF-ass.R", "label": "ass_r",
		"amp_rot": Vector3(0.08714, 0.15680, 0.10333),
		"peak_rot": Vector3(0.995, 0.165, 0.065),
		"amp_pos": Vector3(0.00267, 0.02461, 0.00239),
		"peak_pos": Vector3(0.230, 0.735, 0.080),
	},
	{
		"bone": "DEF-upper_arm.R", "label": "upper_arm_r",
		"amp_rot": Vector3(0.25435, 0.10448, 0.06234),
		"peak_rot": Vector3(0.223, 0.745, 0.233),
		"amp_pos": Vector3(0.00002, 0.00001, 0.00000),
		"peak_pos": Vector3(0.925, 0.425, 0.853),
	},
	{
		"bone": "DEF-thigh.R", "label": "thigh_r",
		"amp_rot": Vector3(0.02086, 0.08327, 0.15880),
		"peak_rot": Vector3(0.953, 0.617, 0.172),
		"amp_pos": Vector3(0.00266, 0.02448, 0.00221),
		"peak_pos": Vector3(0.220, 0.735, 0.083),
	},
	{
		"bone": "DEF-ass.L", "label": "ass_l",
		"amp_rot": Vector3(0.08256, 0.16536, 0.07104),
		"peak_rot": Vector3(0.995, 0.360, 0.410),
		"amp_pos": Vector3(0.00261, 0.02582, 0.00543),
		"peak_pos": Vector3(0.473, 0.210, 0.550),
	},
	{
		"bone": "DEF-shin.L", "label": "shin_l",
		"amp_rot": Vector3(0.07487, 0.09527, 0.09967),
		"peak_rot": Vector3(0.400, 0.885, 0.440),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00971),
		"peak_pos": Vector3(0.627, 0.938, 0.438),
	},
	{
		"bone": "DEF-shin.R", "label": "shin_r",
		"amp_rot": Vector3(0.08757, 0.08483, 0.09215),
		"peak_rot": Vector3(0.593, 0.613, 0.093),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00989),
		"peak_pos": Vector3(0.007, 0.585, 0.537),
	},
	{
		"bone": "DEF-forearm.L", "label": "forearm_l",
		"amp_rot": Vector3(0.12452, 0.00362, 0.00046),
		"peak_rot": Vector3(0.925, 0.417, 0.927),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00178),
		"peak_pos": Vector3(0.438, 0.245, 0.925),
	},
	{
		"bone": "DEF-foot.R", "label": "foot_r",
		"amp_rot": Vector3(0.04685, 0.04141, 0.07170),
		"peak_rot": Vector3(0.500, 0.000, 0.000),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00034),
		"peak_pos": Vector3(0.970, 0.033, 0.500),
	},
	{
		"bone": "DEF-thigh.R.001", "label": "thigh_r_001",
		"amp_rot": Vector3(0.00000, 0.00000, 0.10821),
		"peak_rot": Vector3(0.068, 0.955, 0.613),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00989),
		"peak_pos": Vector3(0.320, 0.030, 0.537),
	},
	{
		"bone": "DEF-thigh.L", "label": "thigh_l",
		"amp_rot": Vector3(0.01890, 0.05549, 0.16579),
		"peak_rot": Vector3(0.965, 0.785, 0.343),
		"amp_pos": Vector3(0.00275, 0.02548, 0.00559),
		"peak_pos": Vector3(0.475, 0.207, 0.547),
	},
	{
		"bone": "DEF-hand.R", "label": "hand_r",
		"amp_rot": Vector3(0.16681, 0.11651, 0.04898),
		"peak_rot": Vector3(0.800, 0.355, 0.398),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00013),
		"peak_pos": Vector3(0.927, 0.400, 0.675),
	},
	{
		"bone": "DEF-thigh.L.001", "label": "thigh_l_001",
		"amp_rot": Vector3(0.00000, 0.00000, 0.10196),
		"peak_rot": Vector3(0.443, 0.375, 0.875),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00971),
		"peak_pos": Vector3(0.995, 0.860, 0.438),
	},
	{
		"bone": "DEF-foot.L", "label": "foot_l",
		"amp_rot": Vector3(0.03477, 0.02966, 0.05134),
		"peak_rot": Vector3(0.500, 0.500, 0.500),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00022),
		"peak_pos": Vector3(0.948, 0.497, 0.500),
	},
	{
		"bone": "DEF-hand.L", "label": "hand_l",
		"amp_rot": Vector3(0.03967, 0.04042, 0.04471),
		"peak_rot": Vector3(0.925, 0.927, 0.422),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00013),
		"peak_pos": Vector3(0.925, 0.972, 0.930),
	},
	{
		"bone": "DEF-spine.006", "label": "spine_006",
		"amp_rot": Vector3(0.07172, 0.00011, 0.00401),
		"peak_rot": Vector3(0.425, 0.425, 0.925),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00011),
		"peak_pos": Vector3(0.435, 0.450, 0.422),
	},
	{
		"bone": "DEF-spine.002", "label": "spine_002",
		"amp_rot": Vector3(0.06777, 0.01455, 0.00905),
		"peak_rot": Vector3(0.605, 0.960, 0.032),
		"amp_pos": Vector3(0.00000, 0.00000, 0.01536),
		"peak_pos": Vector3(0.223, 0.022, 0.030),
	},
	{
		"bone": "DEF-upper_arm.L", "label": "upper_arm_l",
		"amp_rot": Vector3(0.06414, 0.01072, 0.00900),
		"peak_rot": Vector3(0.425, 0.417, 0.920),
		"amp_pos": Vector3(0.00002, 0.00001, 0.00000),
		"peak_pos": Vector3(0.922, 0.925, 0.448),
	},
	{
		"bone": "DEF-spine.004", "label": "spine_004",
		"amp_rot": Vector3(0.05201, 0.00028, 0.00398),
		"peak_rot": Vector3(0.425, 0.925, 0.925),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00009),
		"peak_pos": Vector3(0.477, 0.978, 0.927),
	},
	{
		"bone": "DEF-spine.003", "label": "spine_003",
		"amp_rot": Vector3(0.04699, 0.00597, 0.00503),
		"peak_rot": Vector3(0.920, 0.390, 0.390),
		"amp_pos": Vector3(0.00000, 0.00000, 0.01570),
		"peak_pos": Vector3(0.022, 0.475, 0.390),
	},
	{
		"bone": "DEF-forearm.L.001", "label": "forearm_l_001",
		"amp_rot": Vector3(0.00000, 0.00000, 0.03979),
		"peak_rot": Vector3(0.510, 0.410, 0.422),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00013),
		"peak_pos": Vector3(0.932, 0.938, 0.930),
	},
	{
		"bone": "DEF-forearm.R.001", "label": "forearm_r_001",
		"amp_rot": Vector3(0.00000, 0.00000, 0.05803),
		"peak_rot": Vector3(0.490, 0.938, 0.720),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00013),
		"peak_pos": Vector3(0.945, 0.445, 0.675),
	},

]

## Fase do ciclo de thrust (0-1) para o tempo t em segundos.
func cycle_phase(t: float) -> float:
	return fposmod(t * CYCLE_HZ, 1.0)

func _chan(phase: float, amp: float, peak: float) -> float:
	return amp * cos(TAU * (phase - peak))

## Fase do ciclo em que a postura base foi medida (frame 241, meio do
## foco 221-261): o sample devolve o DESVIO em relacao a essa fase, para
## o palco somar por cima da base sem duplicar o movimento que ja esta
## nela. Antes o sample era o desvio em relacao a media do ciclo, e na
## fase da base ele valia -amp: o combinado ficava 7 deg / 88 mm fora do
## Blender no quadro da base (DEF-spine 29,9 mm / 7,0 deg, testa 88 mm).
const BASE_PHASE := 0.5

## Desvio de um canal em relacao ao valor na fase da base.
func _chan_dev(phase: float, amp: float, peak: float) -> float:
	return _chan(phase, amp, peak) - _chan(BASE_PHASE, amp, peak)

## Amostra do movimento no tempo t (segundos): {nome do osso: {"rot": Vector3
## (radianos), "pos": Vector3 (metros)}}. Offsets em torno da pose base da
## cavalgada, no espaco do esqueleto. O integrador aplica com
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

## Postura base medida no Blender (frame 241, meio do foco 221-261),
## no espaco do esqueleto Godot (rot como Quaternion, pos como Vector3).
## Conversao CORRIGIDA (v2): local = G[pai Godot]^-1 * G[osso], com o offset
## de cena removido so por translacao (a raiz do Blender move com a
## personagem) e a raiz Godot em repouso como pai do DEF-spine. O palco
## aplica antes do movimento; o movimento (sample) soma POR CIMA desta
## postura (nao por cima da T-pose). Um unico frame (nao media) para a
## hierarquia ficar consistente.
const BASE_POSE := {
	"DEF-ass.L": {"rot": Quaternion(0.444195, -0.573763, -0.349272, 0.592871), "pos": Vector3(0.169367, 0.043493, -0.082430)},
	"DEF-ass.R": {"rot": Quaternion(0.392065, 0.671997, 0.380128, 0.500208), "pos": Vector3(-0.143489, 0.044031, -0.077230)},
	"DEF-breast.L": {"rot": Quaternion(-0.017354, -0.961539, 0.272744, 0.027412), "pos": Vector3(0.090468, -0.046480, -0.102548)},
	"DEF-breast.R": {"rot": Quaternion(-0.061980, -0.961403, 0.267758, 0.013007), "pos": Vector3(-0.090582, -0.046484, -0.102455)},
	"DEF-brow.B.L": {"rot": Quaternion(0.041210, 0.506384, -0.563885, 0.651084), "pos": Vector3(0.112850, 0.132333, -0.063281)},
	"DEF-brow.B.L.001": {"rot": Quaternion(-0.229543, 0.013936, -0.003131, 0.973194), "pos": Vector3(0.000000, -0.000000, -0.031731)},
	"DEF-brow.B.L.002": {"rot": Quaternion(-0.258754, 0.051264, -0.007960, 0.964549), "pos": Vector3(-0.000000, 0.000000, -0.032311)},
	"DEF-brow.B.L.003": {"rot": Quaternion(-0.197352, 0.070545, -0.004239, 0.977782), "pos": Vector3(0.000000, -0.000000, -0.018510)},
	"DEF-brow.B.L.004": {"rot": Quaternion(-0.432921, 0.894434, -0.111878, 0.007149), "pos": Vector3(0.029750, 0.166466, -0.067219)},
	"DEF-brow.B.R": {"rot": Quaternion(0.041210, -0.506385, 0.563885, 0.651083), "pos": Vector3(-0.112850, 0.132333, -0.063281)},
	"DEF-brow.B.R.001": {"rot": Quaternion(-0.229541, -0.013933, 0.003130, 0.973194), "pos": Vector3(0.000000, -0.000000, -0.031731)},
	"DEF-brow.B.R.002": {"rot": Quaternion(-0.258750, -0.051271, 0.007962, 0.964550), "pos": Vector3(-0.000000, -0.000000, -0.032311)},
	"DEF-brow.B.R.003": {"rot": Quaternion(-0.197364, -0.070537, 0.004237, 0.977780), "pos": Vector3(0.000000, -0.000000, -0.018511)},
	"DEF-brow.B.R.004": {"rot": Quaternion(-0.432921, -0.894434, 0.111877, 0.007149), "pos": Vector3(-0.029750, 0.166466, -0.067220)},
	"DEF-brow.T.L": {"rot": Quaternion(-0.051946, -0.016592, 0.390876, 0.918827), "pos": Vector3(0.116048, 0.118630, -0.030199)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.646072, 0.189591, 0.312789, 0.669932), "pos": Vector3(0.120553, 0.113404, -0.093176)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.220140, 0.256119, 0.002708, 0.941241), "pos": Vector3(-0.000000, 0.000000, -0.080314)},
	"DEF-brow.T.L.003": {"rot": Quaternion(0.791850, 0.554800, 0.218505, 0.132009), "pos": Vector3(0.027640, 0.183825, -0.089436)},
	"DEF-brow.T.R": {"rot": Quaternion(-0.051945, 0.016593, -0.390876, 0.918827), "pos": Vector3(-0.116048, 0.118629, -0.030199)},
	"DEF-brow.T.R.001": {"rot": Quaternion(0.646072, -0.189591, -0.312788, 0.669932), "pos": Vector3(-0.120553, 0.113404, -0.093175)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.220139, -0.256121, -0.002709, 0.941240), "pos": Vector3(0.000000, -0.000000, -0.080314)},
	"DEF-brow.T.R.003": {"rot": Quaternion(0.791850, -0.554800, -0.218505, 0.132009), "pos": Vector3(-0.027640, 0.183825, -0.089436)},
	"DEF-cheek.B.L": {"rot": Quaternion(-0.564690, -0.342805, 0.295365, 0.690195), "pos": Vector3(0.030941, 0.177681, 0.054353)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.652892, 0.079145, -0.000207, 0.753305), "pos": Vector3(-0.000000, -0.000000, -0.103863)},
	"DEF-cheek.B.R": {"rot": Quaternion(-0.564691, 0.342805, -0.295365, 0.690195), "pos": Vector3(-0.030942, 0.177681, 0.054353)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.652893, -0.079145, 0.000208, 0.753304), "pos": Vector3(-0.000000, -0.000000, -0.103863)},
	"DEF-cheek.T.L": {"rot": Quaternion(0.809959, -0.417362, 0.361994, 0.196814), "pos": Vector3(0.116048, 0.118630, -0.030199)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.367914, 0.499025, -0.008667, 0.784562), "pos": Vector3(0.000000, 0.000000, -0.067763)},
	"DEF-cheek.T.R": {"rot": Quaternion(0.809959, 0.417363, -0.361993, 0.196814), "pos": Vector3(-0.116048, 0.118629, -0.030199)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.367915, -0.499027, 0.008667, 0.784561), "pos": Vector3(-0.000000, 0.000000, -0.067764)},
	"DEF-chin": {"rot": Quaternion(-0.686126, -0.000265, 0.011274, 0.727395), "pos": Vector3(-0.002415, -0.002645, -0.162973)},
	"DEF-chin.001": {"rot": Quaternion(-0.531574, 0.000000, -0.000000, 0.847012), "pos": Vector3(0.000000, 0.000000, -0.021008)},
	"DEF-chin.L": {"rot": Quaternion(-0.487964, 0.271544, -0.002500, 0.829547), "pos": Vector3(0.000000, 0.000000, -0.080849)},
	"DEF-chin.R": {"rot": Quaternion(-0.487964, -0.271544, 0.002501, 0.829547), "pos": Vector3(-0.000000, -0.000000, -0.080849)},
	"DEF-ear.L": {"rot": Quaternion(-0.002767, -0.072483, 0.098250, 0.992515), "pos": Vector3(0.124663, 0.050165, 0.012620)},
	"DEF-ear.L.001": {"rot": Quaternion(-0.410114, -0.177705, 0.004790, 0.894541), "pos": Vector3(0.000268, -0.000528, -0.041693)},
	"DEF-ear.L.002": {"rot": Quaternion(-0.874788, -0.375006, 0.008788, 0.306658), "pos": Vector3(0.009169, -0.020772, -0.058299)},
	"DEF-ear.L.003": {"rot": Quaternion(-0.535835, -0.193025, -0.003537, 0.821955), "pos": Vector3(0.000000, -0.000000, -0.038259)},
	"DEF-ear.L.004": {"rot": Quaternion(0.655146, 0.261189, -0.000725, 0.708917), "pos": Vector3(0.009910, -0.024932, 0.000138)},
	"DEF-ear.R": {"rot": Quaternion(-0.001833, 0.072237, -0.098563, 0.992504), "pos": Vector3(-0.124663, 0.050165, 0.012620)},
	"DEF-ear.R.001": {"rot": Quaternion(-0.411030, 0.177735, -0.004681, 0.894116), "pos": Vector3(-0.000280, -0.000609, -0.041692)},
	"DEF-ear.R.002": {"rot": Quaternion(-0.875180, 0.374829, -0.008945, 0.305751), "pos": Vector3(-0.009176, -0.020890, -0.058256)},
	"DEF-ear.R.003": {"rot": Quaternion(-0.535837, 0.193027, 0.003536, 0.821953), "pos": Vector3(0.000000, -0.000000, -0.038259)},
	"DEF-ear.R.004": {"rot": Quaternion(0.654518, -0.260920, 0.001054, 0.709595), "pos": Vector3(-0.009898, -0.024937, 0.000189)},
	"DEF-eye.L": {"rot": Quaternion(0.037610, 0.691243, -0.721551, 0.011542), "pos": Vector3(0.053279, 0.117897, -0.038511)},
	"DEF-eye.R": {"rot": Quaternion(0.036371, -0.688239, 0.724492, 0.010758), "pos": Vector3(-0.053279, 0.117897, -0.038511)},
	"DEF-eye_iris.L": {"rot": Quaternion(0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000036, 0.000080, -0.032755)},
	"DEF-eye_iris.R": {"rot": Quaternion(0.000000, -0.000000, -0.000000, 1.000000), "pos": Vector3(0.000068, -0.000196, -0.032754)},
	"DEF-eye_master.L": {"rot": Quaternion(-0.002411, -0.022761, -0.000027, 0.999738), "pos": Vector3(-0.000000, 0.000000, -0.000000)},
	"DEF-eye_master.R": {"rot": Quaternion(-0.002358, 0.022695, -0.000171, 0.999740), "pos": Vector3(-0.000000, 0.000000, -0.000000)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.128513, -0.044916, 0.011999, 0.990618), "pos": Vector3(-0.000688, 0.000216, -0.070383)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.128512, 0.044915, -0.011999, 0.990618), "pos": Vector3(0.000738, 0.000231, -0.075409)},
	"DEF-f_index.02.L": {"rot": Quaternion(0.111572, -0.015072, -0.001198, 0.993641), "pos": Vector3(0.000000, -0.000000, -0.050266)},
	"DEF-f_index.02.R": {"rot": Quaternion(-0.129236, 0.014417, 0.004590, 0.991499), "pos": Vector3(0.000000, -0.000000, -0.054231)},
	"DEF-f_index.03.L": {"rot": Quaternion(0.230360, 0.007035, -0.009427, 0.973034), "pos": Vector3(-0.000000, -0.000000, -0.027820)},
	"DEF-f_index.03.R": {"rot": Quaternion(-0.007841, -0.008969, 0.007365, 0.999902), "pos": Vector3(-0.000000, 0.000000, -0.029971)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.063701, 0.057247, 0.070811, 0.993806), "pos": Vector3(0.000114, -0.000438, -0.071179)},
	"DEF-f_middle.01.R": {"rot": Quaternion(0.063701, -0.057248, -0.070811, 0.993806), "pos": Vector3(-0.000122, -0.000469, -0.076262)},
	"DEF-f_middle.02.L": {"rot": Quaternion(0.128643, -0.027891, -0.025115, 0.990980), "pos": Vector3(-0.000000, 0.000000, -0.059842)},
	"DEF-f_middle.02.R": {"rot": Quaternion(-0.112141, 0.021023, 0.031159, 0.992981), "pos": Vector3(-0.000000, -0.000000, -0.064562)},
	"DEF-f_middle.03.L": {"rot": Quaternion(0.221079, 0.009913, 0.025555, 0.974871), "pos": Vector3(0.000000, 0.000000, -0.025097)},
	"DEF-f_middle.03.R": {"rot": Quaternion(-0.017636, -0.003576, -0.027135, 0.999470), "pos": Vector3(-0.000001, -0.000000, -0.027052)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(0.032004, 0.147957, 0.063841, 0.986412), "pos": Vector3(0.000750, 0.000036, -0.072486)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(0.032004, -0.147956, -0.063841, 0.986412), "pos": Vector3(-0.000803, 0.000039, -0.077662)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(0.119286, 0.050610, 0.029263, 0.991137), "pos": Vector3(-0.000000, -0.000000, -0.044291)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(-0.121124, -0.042276, -0.039979, 0.990931), "pos": Vector3(0.000000, 0.000000, -0.047784)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(0.212473, 0.021523, 0.030600, 0.976451), "pos": Vector3(-0.000000, 0.000000, -0.019656)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(-0.026354, -0.013979, -0.034491, 0.998960), "pos": Vector3(0.000000, -0.000000, -0.021193)},
	"DEF-f_ring.01.L": {"rot": Quaternion(0.041021, 0.118805, 0.007549, 0.992041), "pos": Vector3(0.000651, -0.000213, -0.072231)},
	"DEF-f_ring.01.R": {"rot": Quaternion(0.041021, -0.118805, -0.007550, 0.992041), "pos": Vector3(-0.000697, -0.000229, -0.077389)},
	"DEF-f_ring.02.L": {"rot": Quaternion(0.119550, 0.006799, 0.000565, 0.992805), "pos": Vector3(0.000000, -0.000000, -0.060173)},
	"DEF-f_ring.02.R": {"rot": Quaternion(-0.121370, -0.006544, -0.001798, 0.992584), "pos": Vector3(-0.000000, 0.000000, -0.064919)},
	"DEF-f_ring.03.L": {"rot": Quaternion(0.221932, 0.018839, 0.061553, 0.972935), "pos": Vector3(0.000000, 0.000000, -0.023739)},
	"DEF-f_ring.03.R": {"rot": Quaternion(-0.016411, -0.003848, -0.064039, 0.997805), "pos": Vector3(0.000000, -0.000000, -0.025599)},
	"DEF-foot.L": {"rot": Quaternion(-0.820241, 0.085206, -0.162504, 0.541791), "pos": Vector3(-0.000000, -0.000000, -0.192257)},
	"DEF-foot.R": {"rot": Quaternion(-0.827709, 0.028050, 0.211487, 0.519022), "pos": Vector3(-0.000000, -0.000000, -0.202194)},
	"DEF-forearm.L": {"rot": Quaternion(0.634427, 0.009310, 0.006008, 0.772903), "pos": Vector3(0.000000, -0.000000, -0.093997)},
	"DEF-forearm.L.001": {"rot": Quaternion(0.000001, 0.000001, 0.221385, 0.975187), "pos": Vector3(-0.000000, -0.000000, -0.082197)},
	"DEF-forearm.R": {"rot": Quaternion(0.795430, 0.020570, 0.018512, 0.605413), "pos": Vector3(0.000000, -0.000000, -0.087583)},
	"DEF-forearm.R.001": {"rot": Quaternion(0.000001, -0.000001, 0.093455, 0.995624), "pos": Vector3(-0.000000, 0.000000, -0.081892)},
	"DEF-forehead.L": {"rot": Quaternion(0.705477, 0.705351, 0.012410, 0.068031), "pos": Vector3(0.032285, 0.180613, -0.129973)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.768541, 0.621030, 0.013486, 0.153244), "pos": Vector3(0.074622, 0.166217, -0.131955)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.937075, 0.345079, 0.048549, 0.021279), "pos": Vector3(0.124123, 0.113188, -0.126773)},
	"DEF-forehead.R": {"rot": Quaternion(0.705477, -0.705351, -0.012410, 0.068031), "pos": Vector3(-0.032285, 0.180613, -0.129973)},
	"DEF-forehead.R.001": {"rot": Quaternion(0.768542, -0.621030, -0.013485, 0.153244), "pos": Vector3(-0.074622, 0.166217, -0.131955)},
	"DEF-forehead.R.002": {"rot": Quaternion(0.937076, -0.345079, -0.048549, 0.021278), "pos": Vector3(-0.124123, 0.113188, -0.126773)},
	"DEF-hand.L": {"rot": Quaternion(-0.171383, -0.249572, 0.221369, 0.927005), "pos": Vector3(-0.000000, -0.000000, -0.082197)},
	"DEF-hand.R": {"rot": Quaternion(0.124236, -0.585773, 0.093467, 0.795424), "pos": Vector3(-0.000000, 0.000000, -0.081892)},
	"DEF-jaw": {"rot": Quaternion(-0.418006, 0.003348, 0.010767, 0.908374), "pos": Vector3(-0.002586, 0.041995, -0.124738)},
	"DEF-jaw.L": {"rot": Quaternion(0.282177, 0.171893, 0.051452, 0.942434), "pos": Vector3(0.124298, 0.002085, -0.001876)},
	"DEF-jaw.L.001": {"rot": Quaternion(-0.300643, 0.160882, -0.000699, 0.940069), "pos": Vector3(0.000000, -0.000000, -0.062300)},
	"DEF-jaw.R": {"rot": Quaternion(0.284211, -0.152902, -0.039897, 0.945650), "pos": Vector3(-0.124298, -0.002084, 0.001875)},
	"DEF-jaw.R.001": {"rot": Quaternion(-0.300644, -0.160883, 0.000700, 0.940069), "pos": Vector3(0.000000, -0.000000, -0.062300)},
	"DEF-jaw_master": {"rot": Quaternion(0.951578, 0.005660, -0.009754, 0.307199), "pos": Vector3(-0.000000, 0.060165, -0.012821)},
	"DEF-lid.B.L": {"rot": Quaternion(0.220672, 0.629666, 0.554975, 0.496817), "pos": Vector3(0.018776, -0.006584, -0.036104)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.106850, -0.129205, 0.017450, 0.985690), "pos": Vector3(0.000000, -0.000000, -0.009003)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.244340, -0.152433, 0.025411, 0.957296), "pos": Vector3(-0.000000, 0.000000, -0.011806)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.022249, -0.329869, 0.014029, 0.943660), "pos": Vector3(-0.000000, -0.000000, -0.013564)},
	"DEF-lid.B.R": {"rot": Quaternion(0.218004, -0.632537, -0.552877, 0.496687), "pos": Vector3(-0.018758, -0.006837, -0.036066)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.106855, 0.129204, -0.017451, 0.985690), "pos": Vector3(-0.000000, 0.000000, -0.009003)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.244342, 0.152458, -0.025405, 0.957292), "pos": Vector3(0.000000, 0.000000, -0.011806)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.022247, 0.329817, -0.014030, 0.943678), "pos": Vector3(-0.000000, 0.000000, -0.013564)},
	"DEF-lid.T.L": {"rot": Quaternion(0.590943, -0.004652, -0.387234, 0.707683), "pos": Vector3(-0.019448, -0.000663, -0.031096)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.143593, -0.359359, -0.034854, 0.921427), "pos": Vector3(0.000000, -0.000000, -0.010574)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.170143, -0.199079, -0.033707, 0.964512), "pos": Vector3(-0.000000, 0.000000, -0.015369)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.245822, -0.316577, -0.000164, 0.916161), "pos": Vector3(-0.000000, 0.000000, -0.010443)},
	"DEF-lid.T.R": {"rot": Quaternion(0.587774, 0.005134, 0.386548, 0.710687), "pos": Vector3(0.019476, -0.000978, -0.031070)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.143589, 0.359369, 0.034857, 0.921424), "pos": Vector3(-0.000000, -0.000000, -0.010574)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.170144, 0.199046, 0.033701, 0.964518), "pos": Vector3(0.000000, 0.000000, -0.015369)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.245829, 0.316603, 0.000168, 0.916150), "pos": Vector3(-0.000000, -0.000000, -0.010443)},
	"DEF-lip.B.L": {"rot": Quaternion(-0.479746, -0.415606, 0.440962, 0.634561), "pos": Vector3(-0.000000, 0.191218, 0.065023)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.085849, 0.159581, -0.029632, 0.982998), "pos": Vector3(-0.000000, 0.000000, -0.016999)},
	"DEF-lip.B.R": {"rot": Quaternion(-0.479747, 0.415617, -0.440964, 0.634552), "pos": Vector3(-0.000000, 0.191218, 0.065023)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.085867, -0.159607, 0.029632, 0.982993), "pos": Vector3(0.000000, -0.000000, -0.016999)},
	"DEF-lip.T.L": {"rot": Quaternion(-0.635546, -0.407549, 0.380135, 0.534306), "pos": Vector3(-0.000000, 0.198401, 0.048191)},
	"DEF-lip.T.L.001": {"rot": Quaternion(0.000456, 0.194739, 0.081711, 0.977446), "pos": Vector3(-0.000000, 0.000000, -0.018195)},
	"DEF-lip.T.R": {"rot": Quaternion(-0.635539, 0.407542, -0.380139, 0.534316), "pos": Vector3(-0.000000, 0.198401, 0.048191)},
	"DEF-lip.T.R.001": {"rot": Quaternion(0.000431, -0.194737, -0.081716, 0.977446), "pos": Vector3(0.000000, 0.000000, -0.018195)},
	"DEF-nose": {"rot": Quaternion(0.975813, 0.000000, 0.000000, 0.218606), "pos": Vector3(-0.000000, 0.181951, -0.040631)},
	"DEF-nose.001": {"rot": Quaternion(-0.143634, -0.000000, -0.000000, 0.989631), "pos": Vector3(-0.000000, -0.000000, -0.025941)},
	"DEF-nose.002": {"rot": Quaternion(-0.969702, -0.000000, 0.000000, 0.244291), "pos": Vector3(-0.000000, 0.216178, 0.008760)},
	"DEF-nose.003": {"rot": Quaternion(0.257615, -0.000001, -0.000000, 0.966248), "pos": Vector3(-0.000000, 0.000000, -0.018103)},
	"DEF-nose.004": {"rot": Quaternion(0.995799, 0.000000, 0.000001, 0.091561), "pos": Vector3(-0.000000, 0.195617, 0.032152)},
	"DEF-nose.L": {"rot": Quaternion(-0.000050, 0.008004, 0.177226, 0.984138), "pos": Vector3(0.000000, -0.000000, -0.052757)},
	"DEF-nose.L.001": {"rot": Quaternion(-0.134787, 0.498706, -0.815498, 0.260936), "pos": Vector3(0.019600, 0.185843, 0.027795)},
	"DEF-nose.R": {"rot": Quaternion(-0.000049, -0.008006, -0.177226, 0.984138), "pos": Vector3(-0.000000, 0.000000, -0.052757)},
	"DEF-nose.R.001": {"rot": Quaternion(-0.134787, -0.498707, 0.815498, 0.260935), "pos": Vector3(-0.019600, 0.185843, 0.027795)},
	"DEF-palm.01.L": {"rot": Quaternion(0.012482, 0.073815, -0.735519, 0.673355), "pos": Vector3(-0.002439, 0.013469, -0.022886)},
	"DEF-palm.01.R": {"rot": Quaternion(0.012482, -0.073815, 0.735519, 0.673355), "pos": Vector3(0.002613, 0.014432, -0.024521)},
	"DEF-palm.02.L": {"rot": Quaternion(-0.003358, -0.008756, -0.740178, 0.672346), "pos": Vector3(-0.005717, 0.000294, -0.026009)},
	"DEF-palm.02.R": {"rot": Quaternion(-0.003359, 0.008756, 0.740178, 0.672345), "pos": Vector3(0.006126, 0.000315, -0.027866)},
	"DEF-palm.03.L": {"rot": Quaternion(-0.026702, -0.051861, -0.705052, 0.706752), "pos": Vector3(-0.006327, -0.012324, -0.025456)},
	"DEF-palm.03.R": {"rot": Quaternion(-0.026702, 0.051861, 0.705052, 0.706752), "pos": Vector3(0.006779, -0.013204, -0.027274)},
	"DEF-palm.04.L": {"rot": Quaternion(-0.035085, -0.079435, -0.741244, 0.665595), "pos": Vector3(-0.005608, -0.024621, -0.023180)},
	"DEF-palm.04.R": {"rot": Quaternion(-0.035085, 0.079435, 0.741244, 0.665594), "pos": Vector3(0.006008, -0.026379, -0.024836)},
	"DEF-pelvis.L": {"rot": Quaternion(-0.135201, -0.163364, 0.945582, 0.246793), "pos": Vector3(0.000000, -0.000000, -0.000000)},
	"DEF-pelvis.R": {"rot": Quaternion(-0.134658, 0.151145, -0.948891, 0.242135), "pos": Vector3(-0.000000, -0.000000, -0.000000)},
	"DEF-shin.L": {"rot": Quaternion(0.922854, 0.215605, 0.089388, 0.306372), "pos": Vector3(-0.000000, -0.000000, -0.215098)},
	"DEF-shin.L.001": {"rot": Quaternion(0.000000, -0.000000, -0.165342, 0.986236), "pos": Vector3(0.000000, -0.000000, -0.192257)},
	"DEF-shin.R": {"rot": Quaternion(0.901897, -0.338252, -0.113405, 0.243531), "pos": Vector3(0.000000, 0.000000, -0.211017)},
	"DEF-shin.R.001": {"rot": Quaternion(0.000000, 0.000000, 0.215755, 0.976448), "pos": Vector3(-0.000000, -0.000000, -0.202194)},
	"DEF-shoulder.L": {"rot": Quaternion(-0.420443, -0.568301, 0.420662, 0.568600), "pos": Vector3(0.031082, 0.003249, -0.116303)},
	"DEF-shoulder.R": {"rot": Quaternion(-0.420662, 0.568600, -0.420443, 0.568301), "pos": Vector3(-0.031210, 0.003247, -0.116271)},
	"DEF-spine": {"rot": Quaternion(-0.541677, 0.470991, -0.482824, 0.501632), "pos": Vector3(0.021562, -0.016166, 0.320042)},
	"DEF-spine.001": {"rot": Quaternion(-0.290815, 0.000106, -0.000024, 0.956779), "pos": Vector3(0.000000, -0.000000, -0.159320)},
	"DEF-spine.002": {"rot": Quaternion(-0.187981, 0.000348, -0.000237, 0.982172), "pos": Vector3(0.000000, 0.000000, -0.146013)},
	"DEF-spine.003": {"rot": Quaternion(-0.087512, -0.000602, -0.000385, 0.996163), "pos": Vector3(0.000000, 0.000000, -0.117679)},
	"DEF-spine.004": {"rot": Quaternion(0.235097, 0.000657, 0.000288, 0.971972), "pos": Vector3(0.000002, -0.000003, -0.106366)},
	"DEF-spine.005": {"rot": Quaternion(-0.030931, -0.000445, -0.000012, 0.999521), "pos": Vector3(0.000000, 0.000001, -0.067649)},
	"DEF-spine.006": {"rot": Quaternion(-0.016567, -0.000007, 0.000259, 0.999863), "pos": Vector3(0.000000, 0.000001, -0.067506)},
	"DEF-teeth.B": {"rot": Quaternion(0.879914, 0.011670, -0.002728, 0.474981), "pos": Vector3(-0.001127, -0.052465, -0.132975)},
	"DEF-teeth.T": {"rot": Quaternion(-0.722389, -0.000287, -0.000654, 0.691486), "pos": Vector3(-0.000000, 0.185258, 0.036534)},
	"DEF-temple.L": {"rot": Quaternion(-0.995016, -0.010780, -0.093221, 0.033720), "pos": Vector3(0.136794, 0.064828, -0.078952)},
	"DEF-temple.R": {"rot": Quaternion(-0.995016, 0.010780, 0.093222, 0.033720), "pos": Vector3(-0.136795, 0.064828, -0.078952)},
	"DEF-thigh.L": {"rot": Quaternion(0.248505, -0.134016, -0.592433, 0.754525), "pos": Vector3(0.167437, 0.043986, -0.080571)},
	"DEF-thigh.L.001": {"rot": Quaternion(-0.000000, 0.000000, 0.191870, 0.981420), "pos": Vector3(-0.000000, -0.000000, -0.215098)},
	"DEF-thigh.R": {"rot": Quaternion(0.219191, 0.187614, 0.687676, 0.666227), "pos": Vector3(-0.141476, 0.045044, -0.075699)},
	"DEF-thigh.R.001": {"rot": Quaternion(-0.000000, 0.000000, -0.214007, 0.976832), "pos": Vector3(0.000000, -0.000000, -0.211017)},
	"DEF-thumb.01.L": {"rot": Quaternion(-0.064849, 0.171975, -0.708030, 0.681845), "pos": Vector3(0.000174, 0.013870, 0.002334)},
	"DEF-thumb.01.R": {"rot": Quaternion(-0.064849, -0.171975, 0.708030, 0.681845), "pos": Vector3(-0.000186, 0.014861, 0.002502)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.041547, -0.027410, -0.012233, 0.998686), "pos": Vector3(0.000000, 0.000000, -0.084560)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.041548, 0.027410, 0.012233, 0.998686), "pos": Vector3(0.000000, 0.000000, -0.091230)},
	"DEF-thumb.03.L": {"rot": Quaternion(-0.098440, -0.022152, 0.015687, 0.994773), "pos": Vector3(-0.000000, 0.000000, -0.030633)},
	"DEF-thumb.03.R": {"rot": Quaternion(-0.098439, 0.022152, -0.015687, 0.994773), "pos": Vector3(0.000000, 0.000000, -0.033049)},
	"DEF-toe.L": {"rot": Quaternion(-0.008342, -0.425921, -0.904535, 0.018383), "pos": Vector3(0.000000, 0.000000, -0.132320)},
	"DEF-toe.R": {"rot": Quaternion(0.000081, -0.186423, -0.982470, 0.000096), "pos": Vector3(-0.000000, 0.000000, -0.126726)},
	"DEF-tongue": {"rot": Quaternion(0.925273, 0.010617, -0.003802, 0.379135), "pos": Vector3(-0.001100, -0.044182, -0.121974)},
	"DEF-tongue.001": {"rot": Quaternion(-0.179222, -0.000000, 0.000000, 0.983809), "pos": Vector3(0.000000, -0.000000, -0.022971)},
	"DEF-tongue.002": {"rot": Quaternion(-0.355451, 0.000000, -0.000000, 0.934695), "pos": Vector3(0.000000, -0.000000, -0.030496)},
	"DEF-upper_arm.L": {"rot": Quaternion(0.149520, -0.521828, -0.461909, 0.701413), "pos": Vector3(-0.000858, -0.031375, -0.115603)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(0.000001, 0.000000, 0.003701, 0.999993), "pos": Vector3(-0.000000, -0.000000, -0.093997)},
	"DEF-upper_arm.R": {"rot": Quaternion(-0.187730, 0.387094, 0.578984, 0.692599), "pos": Vector3(0.000865, -0.031375, -0.115602)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(0.000001, -0.000001, 0.020321, 0.999794), "pos": Vector3(-0.000000, 0.000000, -0.087584)},
	# Non-DEF, mas com peso de malha: breast.L/R .002/.004 carregam 763 de
	# peso em body_011 (1.181 verts) e 844 em dress_001 (1.109 verts). No
	# Blender eles se movem com a pose (constraints do rig); no Godot o
	# palco so posava os 173 DEF, entao esses vertices ficavam em repouso
	# e o peito/vestido rasgavam. Medidos no frame 241 como os DEF.
	"breast.L.002": {"rot": Quaternion(0.071212, -0.039600, -0.185386, 0.979282), "pos": Vector3(0.001175, -0.015912, -0.108926)},
	"breast.L.004": {"rot": Quaternion(-0.061205, 0.219061, -0.005428, 0.973775), "pos": Vector3(0.011124, -0.015454, -0.184880)},
	"breast.R.002": {"rot": Quaternion(0.124026, -0.052009, 0.156416, 0.978492), "pos": Vector3(0.013809, -0.002853, -0.109177)},
	"breast.R.004": {"rot": Quaternion(-0.137684, -0.195615, -0.046426, 0.969857), "pos": Vector3(0.009185, -0.014099, -0.185094)},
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
