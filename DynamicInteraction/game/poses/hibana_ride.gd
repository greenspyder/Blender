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
## postura base (frame 231), ajustados por cosseno aos locais medidos no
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

## Fase do ciclo em que a postura base foi medida (frame 231, neutro do
## foco 221-261): o sample devolve o DESVIO em relacao a essa fase, para
## o palco somar por cima da base sem duplicar o movimento que ja esta
## nela. Antes o sample era o desvio em relacao a media do ciclo, e na
## fase da base ele valia -amp: o combinado ficava 7 deg / 88 mm fora do
## Blender no quadro da base (DEF-spine 29,9 mm / 7,0 deg, testa 88 mm).
const BASE_PHASE := 0.25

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

## Postura base medida no Blender (frame 231, neutro do foco 221-261),
## no espaco do esqueleto Godot (rot como Quaternion, pos como Vector3).
## Conversao CORRIGIDA (v2): local = G[pai Godot]^-1 * G[osso], com o offset
## de cena removido so por translacao (a raiz do Blender move com a
## personagem) e a raiz Godot em repouso como pai do DEF-spine. O palco
## aplica antes do movimento; o movimento (sample) soma POR CIMA desta
## postura (nao por cima da T-pose). Um unico frame (nao media) para a
## hierarquia ficar consistente.
const BASE_POSE := {
	"DEF-ass.L": {"rot": Quaternion(0.477695, -0.585414, -0.331844, 0.564781), "pos": Vector3(0.166971, 0.075638, -0.089468)},
	"DEF-ass.R": {"rot": Quaternion(0.414505, 0.715584, 0.427293, 0.365440), "pos": Vector3(-0.140774, 0.017095, -0.073482)},
	"DEF-breast.L": {"rot": Quaternion(-0.017681, -0.961298, 0.273409, 0.029003), "pos": Vector3(0.090465, -0.046596, -0.102489)},
	"DEF-breast.R": {"rot": Quaternion(-0.062070, -0.961211, 0.268357, 0.014348), "pos": Vector3(-0.090589, -0.046616, -0.102403)},
	"DEF-brow.B.L": {"rot": Quaternion(0.041211, 0.506382, -0.563887, 0.651084), "pos": Vector3(0.112850, 0.132333, -0.063281)},
	"DEF-brow.B.L.001": {"rot": Quaternion(-0.229546, 0.013939, -0.003131, 0.973193), "pos": Vector3(-0.000000, 0.000000, -0.031731)},
	"DEF-brow.B.L.002": {"rot": Quaternion(-0.258752, 0.051259, -0.007959, 0.964550), "pos": Vector3(-0.000000, -0.000000, -0.032311)},
	"DEF-brow.B.L.003": {"rot": Quaternion(-0.197358, 0.070546, -0.004239, 0.977781), "pos": Vector3(-0.000000, -0.000000, -0.018510)},
	"DEF-brow.B.L.004": {"rot": Quaternion(-0.432922, 0.894434, -0.111876, 0.007149), "pos": Vector3(0.029750, 0.166466, -0.067220)},
	"DEF-brow.B.R": {"rot": Quaternion(0.041209, -0.506384, 0.563885, 0.651085), "pos": Vector3(-0.112850, 0.132333, -0.063281)},
	"DEF-brow.B.R.001": {"rot": Quaternion(-0.229543, -0.013936, 0.003131, 0.973194), "pos": Vector3(-0.000000, -0.000000, -0.031731)},
	"DEF-brow.B.R.002": {"rot": Quaternion(-0.258750, -0.051271, 0.007962, 0.964550), "pos": Vector3(-0.000000, -0.000000, -0.032311)},
	"DEF-brow.B.R.003": {"rot": Quaternion(-0.197356, -0.070535, 0.004237, 0.977782), "pos": Vector3(0.000000, -0.000000, -0.018511)},
	"DEF-brow.B.R.004": {"rot": Quaternion(-0.432921, -0.894434, 0.111878, 0.007149), "pos": Vector3(-0.029750, 0.166466, -0.067220)},
	"DEF-brow.T.L": {"rot": Quaternion(-0.051945, -0.016592, 0.390876, 0.918827), "pos": Vector3(0.116048, 0.118629, -0.030199)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.646072, 0.189591, 0.312789, 0.669933), "pos": Vector3(0.120553, 0.113404, -0.093176)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.220142, 0.256121, 0.002708, 0.941240), "pos": Vector3(0.000000, 0.000000, -0.080314)},
	"DEF-brow.T.L.003": {"rot": Quaternion(0.791850, 0.554801, 0.218505, 0.132008), "pos": Vector3(0.027640, 0.183825, -0.089436)},
	"DEF-brow.T.R": {"rot": Quaternion(-0.051945, 0.016592, -0.390876, 0.918827), "pos": Vector3(-0.116048, 0.118629, -0.030199)},
	"DEF-brow.T.R.001": {"rot": Quaternion(0.646072, -0.189591, -0.312789, 0.669932), "pos": Vector3(-0.120553, 0.113404, -0.093176)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.220139, -0.256119, -0.002709, 0.941241), "pos": Vector3(-0.000000, 0.000000, -0.080314)},
	"DEF-brow.T.R.003": {"rot": Quaternion(0.791850, -0.554800, -0.218505, 0.132009), "pos": Vector3(-0.027640, 0.183825, -0.089436)},
	"DEF-cheek.B.L": {"rot": Quaternion(-0.564691, -0.342805, 0.295365, 0.690195), "pos": Vector3(0.030941, 0.177681, 0.054353)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.652892, 0.079146, -0.000207, 0.753305), "pos": Vector3(0.000000, 0.000000, -0.103863)},
	"DEF-cheek.B.R": {"rot": Quaternion(-0.564691, 0.342805, -0.295364, 0.690195), "pos": Vector3(-0.030942, 0.177681, 0.054353)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.652892, -0.079146, 0.000207, 0.753305), "pos": Vector3(0.000000, 0.000000, -0.103863)},
	"DEF-cheek.T.L": {"rot": Quaternion(0.809959, -0.417362, 0.361994, 0.196814), "pos": Vector3(0.116048, 0.118629, -0.030199)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.367915, 0.499026, -0.008668, 0.784561), "pos": Vector3(0.000000, 0.000000, -0.067764)},
	"DEF-cheek.T.R": {"rot": Quaternion(0.809959, 0.417363, -0.361993, 0.196814), "pos": Vector3(-0.116048, 0.118629, -0.030199)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.367915, -0.499026, 0.008667, 0.784561), "pos": Vector3(-0.000000, 0.000000, -0.067764)},
	"DEF-chin": {"rot": Quaternion(-0.686127, -0.000265, 0.011274, 0.727394), "pos": Vector3(-0.002415, -0.002645, -0.162973)},
	"DEF-chin.001": {"rot": Quaternion(-0.531577, -0.000000, 0.000000, 0.847010), "pos": Vector3(0.000000, -0.000000, -0.021008)},
	"DEF-chin.L": {"rot": Quaternion(-0.487964, 0.271544, -0.002500, 0.829548), "pos": Vector3(-0.000000, 0.000000, -0.080848)},
	"DEF-chin.R": {"rot": Quaternion(-0.487963, -0.271544, 0.002500, 0.829548), "pos": Vector3(-0.000000, -0.000000, -0.080849)},
	"DEF-ear.L": {"rot": Quaternion(-0.002767, -0.072483, 0.098250, 0.992515), "pos": Vector3(0.124663, 0.050165, 0.012620)},
	"DEF-ear.L.001": {"rot": Quaternion(-0.410114, -0.177705, 0.004790, 0.894541), "pos": Vector3(0.000268, -0.000528, -0.041693)},
	"DEF-ear.L.002": {"rot": Quaternion(-0.874788, -0.375006, 0.008787, 0.306659), "pos": Vector3(0.009168, -0.020772, -0.058299)},
	"DEF-ear.L.003": {"rot": Quaternion(-0.535837, -0.193028, -0.003536, 0.821953), "pos": Vector3(0.000000, -0.000000, -0.038259)},
	"DEF-ear.L.004": {"rot": Quaternion(0.655146, 0.261189, -0.000725, 0.708918), "pos": Vector3(0.009910, -0.024932, 0.000138)},
	"DEF-ear.R": {"rot": Quaternion(-0.001833, 0.072237, -0.098563, 0.992504), "pos": Vector3(-0.124663, 0.050165, 0.012620)},
	"DEF-ear.R.001": {"rot": Quaternion(-0.411030, 0.177734, -0.004681, 0.894116), "pos": Vector3(-0.000280, -0.000609, -0.041692)},
	"DEF-ear.R.002": {"rot": Quaternion(-0.875180, 0.374829, -0.008945, 0.305751), "pos": Vector3(-0.009176, -0.020890, -0.058255)},
	"DEF-ear.R.003": {"rot": Quaternion(-0.535837, 0.193027, 0.003536, 0.821953), "pos": Vector3(-0.000000, -0.000000, -0.038259)},
	"DEF-ear.R.004": {"rot": Quaternion(0.654519, -0.260920, 0.001054, 0.709595), "pos": Vector3(-0.009898, -0.024937, 0.000189)},
	"DEF-eye.L": {"rot": Quaternion(0.037611, 0.691243, -0.721551, 0.011542), "pos": Vector3(0.053279, 0.117897, -0.038512)},
	"DEF-eye.R": {"rot": Quaternion(0.036371, -0.688239, 0.724492, 0.010758), "pos": Vector3(-0.053279, 0.117897, -0.038512)},
	"DEF-eye_iris.L": {"rot": Quaternion(-0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000036, 0.000080, -0.032755)},
	"DEF-eye_iris.R": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000068, -0.000196, -0.032754)},
	"DEF-eye_master.L": {"rot": Quaternion(-0.002411, -0.022762, -0.000027, 0.999738), "pos": Vector3(0.000000, 0.000000, -0.000000)},
	"DEF-eye_master.R": {"rot": Quaternion(-0.002358, 0.022695, -0.000171, 0.999740), "pos": Vector3(-0.000000, 0.000000, -0.000000)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.128513, -0.044916, 0.011999, 0.990618), "pos": Vector3(-0.000688, 0.000216, -0.070383)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.128512, 0.044916, -0.011999, 0.990618), "pos": Vector3(0.000738, 0.000231, -0.075409)},
	"DEF-f_index.02.L": {"rot": Quaternion(0.111573, -0.015073, -0.001198, 0.993641), "pos": Vector3(0.000000, -0.000000, -0.050266)},
	"DEF-f_index.02.R": {"rot": Quaternion(-0.129237, 0.014416, 0.004590, 0.991498), "pos": Vector3(0.000000, -0.000000, -0.054231)},
	"DEF-f_index.03.L": {"rot": Quaternion(0.230359, 0.007036, -0.009427, 0.973035), "pos": Vector3(0.000000, -0.000000, -0.027820)},
	"DEF-f_index.03.R": {"rot": Quaternion(-0.007840, -0.008968, 0.007365, 0.999902), "pos": Vector3(-0.000000, -0.000000, -0.029971)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.063701, 0.057248, 0.070811, 0.993806), "pos": Vector3(0.000114, -0.000437, -0.071178)},
	"DEF-f_middle.01.R": {"rot": Quaternion(0.063701, -0.057248, -0.070811, 0.993806), "pos": Vector3(-0.000122, -0.000469, -0.076262)},
	"DEF-f_middle.02.L": {"rot": Quaternion(0.128645, -0.027892, -0.025115, 0.990980), "pos": Vector3(-0.000000, -0.000000, -0.059842)},
	"DEF-f_middle.02.R": {"rot": Quaternion(-0.112122, 0.021047, 0.031156, 0.992983), "pos": Vector3(0.000000, -0.000000, -0.064562)},
	"DEF-f_middle.03.L": {"rot": Quaternion(0.221077, 0.009914, 0.025555, 0.974871), "pos": Vector3(-0.000000, 0.000000, -0.025097)},
	"DEF-f_middle.03.R": {"rot": Quaternion(-0.017656, -0.003599, -0.027135, 0.999469), "pos": Vector3(0.000000, -0.000001, -0.027052)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(0.032004, 0.147956, 0.063841, 0.986412), "pos": Vector3(0.000750, 0.000036, -0.072485)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(0.032004, -0.147956, -0.063841, 0.986412), "pos": Vector3(-0.000803, 0.000039, -0.077662)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(0.119286, 0.050610, 0.029263, 0.991137), "pos": Vector3(-0.000000, 0.000000, -0.044291)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(-0.121124, -0.042276, -0.039979, 0.990930), "pos": Vector3(0.000000, -0.000000, -0.047784)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(0.212473, 0.021523, 0.030600, 0.976451), "pos": Vector3(-0.000000, 0.000000, -0.019656)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(-0.026354, -0.013979, -0.034491, 0.998960), "pos": Vector3(0.000000, 0.000000, -0.021193)},
	"DEF-f_ring.01.L": {"rot": Quaternion(0.041021, 0.118805, 0.007549, 0.992041), "pos": Vector3(0.000651, -0.000213, -0.072231)},
	"DEF-f_ring.01.R": {"rot": Quaternion(0.041020, -0.118805, -0.007550, 0.992041), "pos": Vector3(-0.000697, -0.000229, -0.077389)},
	"DEF-f_ring.02.L": {"rot": Quaternion(0.119550, 0.006799, 0.000565, 0.992805), "pos": Vector3(-0.000000, -0.000000, -0.060173)},
	"DEF-f_ring.02.R": {"rot": Quaternion(-0.121370, -0.006543, -0.001798, 0.992584), "pos": Vector3(0.000000, -0.000000, -0.064919)},
	"DEF-f_ring.03.L": {"rot": Quaternion(0.221933, 0.018840, 0.061553, 0.972935), "pos": Vector3(0.000000, -0.000000, -0.023739)},
	"DEF-f_ring.03.R": {"rot": Quaternion(-0.016410, -0.003849, -0.064039, 0.997805), "pos": Vector3(0.000000, 0.000000, -0.025599)},
	"DEF-foot.L": {"rot": Quaternion(-0.835160, 0.055172, -0.162781, 0.522461), "pos": Vector3(0.000000, 0.000000, -0.192469)},
	"DEF-foot.R": {"rot": Quaternion(-0.843310, 0.068393, 0.213846, 0.488284), "pos": Vector3(0.000000, 0.000000, -0.202576)},
	"DEF-forearm.L": {"rot": Quaternion(0.657363, 0.009162, 0.005645, 0.753498), "pos": Vector3(0.000000, 0.000000, -0.093115)},
	"DEF-forearm.L.001": {"rot": Quaternion(-0.000000, 0.000000, 0.214006, 0.976832), "pos": Vector3(-0.000000, 0.000000, -0.082113)},
	"DEF-forearm.R": {"rot": Quaternion(0.688337, 0.001720, 0.005966, 0.725365), "pos": Vector3(0.000000, 0.000000, -0.091915)},
	"DEF-forearm.R.001": {"rot": Quaternion(0.000001, -0.000000, 0.058052, 0.998314), "pos": Vector3(0.000000, 0.000000, -0.082096)},
	"DEF-forehead.L": {"rot": Quaternion(0.705477, 0.705351, 0.012410, 0.068031), "pos": Vector3(0.032285, 0.180613, -0.129973)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.768541, 0.621030, 0.013484, 0.153246), "pos": Vector3(0.074622, 0.166216, -0.131955)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.937075, 0.345079, 0.048548, 0.021279), "pos": Vector3(0.124123, 0.113188, -0.126773)},
	"DEF-forehead.R": {"rot": Quaternion(0.705477, -0.705351, -0.012410, 0.068031), "pos": Vector3(-0.032285, 0.180613, -0.129973)},
	"DEF-forehead.R.001": {"rot": Quaternion(0.768542, -0.621030, -0.013486, 0.153243), "pos": Vector3(-0.074622, 0.166216, -0.131955)},
	"DEF-forehead.R.002": {"rot": Quaternion(0.937076, -0.345079, -0.048549, 0.021279), "pos": Vector3(-0.124123, 0.113188, -0.126773)},
	"DEF-hand.L": {"rot": Quaternion(-0.163555, -0.239274, 0.213990, 0.932848), "pos": Vector3(0.000000, -0.000000, -0.082113)},
	"DEF-hand.R": {"rot": Quaternion(0.106479, -0.581616, 0.058064, 0.804372), "pos": Vector3(0.000000, 0.000000, -0.082096)},
	"DEF-jaw": {"rot": Quaternion(-0.418007, 0.003348, 0.010767, 0.908374), "pos": Vector3(-0.002586, 0.041995, -0.124738)},
	"DEF-jaw.L": {"rot": Quaternion(0.282177, 0.171893, 0.051452, 0.942434), "pos": Vector3(0.124298, 0.002084, -0.001876)},
	"DEF-jaw.L.001": {"rot": Quaternion(-0.300644, 0.160883, -0.000700, 0.940069), "pos": Vector3(0.000000, 0.000000, -0.062300)},
	"DEF-jaw.R": {"rot": Quaternion(0.284211, -0.152902, -0.039896, 0.945650), "pos": Vector3(-0.124298, -0.002084, 0.001876)},
	"DEF-jaw.R.001": {"rot": Quaternion(-0.300645, -0.160883, 0.000699, 0.940069), "pos": Vector3(0.000000, -0.000000, -0.062300)},
	"DEF-jaw_master": {"rot": Quaternion(0.951578, 0.005660, -0.009754, 0.307199), "pos": Vector3(-0.000000, 0.060165, -0.012821)},
	"DEF-lid.B.L": {"rot": Quaternion(0.220671, 0.629658, 0.554979, 0.496823), "pos": Vector3(0.018776, -0.006584, -0.036104)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.106858, -0.129190, 0.017453, 0.985691), "pos": Vector3(0.000000, 0.000000, -0.009003)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.244337, -0.152459, 0.025404, 0.957293), "pos": Vector3(-0.000000, -0.000000, -0.011806)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.022251, -0.329846, 0.014030, 0.943668), "pos": Vector3(-0.000000, 0.000000, -0.013564)},
	"DEF-lid.B.R": {"rot": Quaternion(0.218009, -0.632534, -0.552874, 0.496693), "pos": Vector3(-0.018758, -0.006837, -0.036066)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.106855, 0.129191, -0.017452, 0.985691), "pos": Vector3(-0.000000, 0.000000, -0.009003)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.244341, 0.152454, -0.025406, 0.957293), "pos": Vector3(-0.000000, 0.000000, -0.011806)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.022246, 0.329840, -0.014029, 0.943671), "pos": Vector3(-0.000000, 0.000000, -0.013564)},
	"DEF-lid.T.L": {"rot": Quaternion(0.590942, -0.004657, -0.387237, 0.707682), "pos": Vector3(-0.019448, -0.000663, -0.031097)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.143593, -0.359358, -0.034854, 0.921427), "pos": Vector3(-0.000000, 0.000000, -0.010574)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.170144, -0.199070, -0.033706, 0.964513), "pos": Vector3(-0.000000, -0.000000, -0.015369)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.245822, -0.316580, -0.000164, 0.916160), "pos": Vector3(0.000000, 0.000000, -0.010444)},
	"DEF-lid.T.R": {"rot": Quaternion(0.587770, 0.005141, 0.386555, 0.710687), "pos": Vector3(0.019476, -0.000977, -0.031070)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.143588, 0.359367, 0.034857, 0.921424), "pos": Vector3(-0.000000, -0.000000, -0.010574)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.170141, 0.199036, 0.033700, 0.964521), "pos": Vector3(-0.000000, -0.000000, -0.015369)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.245829, 0.316603, 0.000168, 0.916150), "pos": Vector3(-0.000000, -0.000000, -0.010443)},
	"DEF-lip.B.L": {"rot": Quaternion(-0.479749, -0.415609, 0.440961, 0.634558), "pos": Vector3(-0.000000, 0.191219, 0.065023)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.085859, 0.159587, -0.029633, 0.982997), "pos": Vector3(0.000000, 0.000000, -0.016999)},
	"DEF-lip.B.R": {"rot": Quaternion(-0.479754, 0.415608, -0.440956, 0.634558), "pos": Vector3(-0.000000, 0.191219, 0.065023)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.085869, -0.159581, 0.029635, 0.982996), "pos": Vector3(0.000000, -0.000000, -0.016999)},
	"DEF-lip.T.L": {"rot": Quaternion(-0.635542, -0.407551, 0.380140, 0.534304), "pos": Vector3(-0.000000, 0.198401, 0.048191)},
	"DEF-lip.T.L.001": {"rot": Quaternion(0.000450, 0.194750, 0.081712, 0.977443), "pos": Vector3(-0.000000, -0.000000, -0.018195)},
	"DEF-lip.T.R": {"rot": Quaternion(-0.635544, 0.407551, -0.380138, 0.534304), "pos": Vector3(-0.000000, 0.198401, 0.048191)},
	"DEF-lip.T.R.001": {"rot": Quaternion(0.000455, -0.194746, -0.081711, 0.977444), "pos": Vector3(-0.000000, -0.000000, -0.018195)},
	"DEF-nose": {"rot": Quaternion(0.975813, 0.000000, 0.000000, 0.218606), "pos": Vector3(-0.000000, 0.181951, -0.040631)},
	"DEF-nose.001": {"rot": Quaternion(-0.143636, -0.000000, -0.000000, 0.989631), "pos": Vector3(0.000000, 0.000000, -0.025941)},
	"DEF-nose.002": {"rot": Quaternion(-0.969703, -0.000000, 0.000000, 0.244289), "pos": Vector3(-0.000000, 0.216178, 0.008760)},
	"DEF-nose.003": {"rot": Quaternion(0.257620, -0.000001, -0.000000, 0.966246), "pos": Vector3(-0.000000, -0.000000, -0.018104)},
	"DEF-nose.004": {"rot": Quaternion(0.995800, 0.000000, -0.000001, 0.091550), "pos": Vector3(-0.000000, 0.195617, 0.032151)},
	"DEF-nose.L": {"rot": Quaternion(-0.000048, 0.008006, 0.177226, 0.984138), "pos": Vector3(0.000000, -0.000000, -0.052757)},
	"DEF-nose.L.001": {"rot": Quaternion(-0.134787, 0.498706, -0.815498, 0.260936), "pos": Vector3(0.019600, 0.185843, 0.027795)},
	"DEF-nose.R": {"rot": Quaternion(-0.000049, -0.008005, -0.177226, 0.984138), "pos": Vector3(-0.000000, 0.000000, -0.052757)},
	"DEF-nose.R.001": {"rot": Quaternion(-0.134787, -0.498706, 0.815498, 0.260936), "pos": Vector3(-0.019600, 0.185843, 0.027795)},
	"DEF-palm.01.L": {"rot": Quaternion(0.012482, 0.073815, -0.735519, 0.673355), "pos": Vector3(-0.002439, 0.013470, -0.022886)},
	"DEF-palm.01.R": {"rot": Quaternion(0.012482, -0.073815, 0.735519, 0.673355), "pos": Vector3(0.002613, 0.014432, -0.024521)},
	"DEF-palm.02.L": {"rot": Quaternion(-0.003358, -0.008756, -0.740178, 0.672346), "pos": Vector3(-0.005717, 0.000294, -0.026009)},
	"DEF-palm.02.R": {"rot": Quaternion(-0.003358, 0.008756, 0.740178, 0.672345), "pos": Vector3(0.006126, 0.000315, -0.027866)},
	"DEF-palm.03.L": {"rot": Quaternion(-0.026702, -0.051861, -0.705052, 0.706752), "pos": Vector3(-0.006327, -0.012324, -0.025456)},
	"DEF-palm.03.R": {"rot": Quaternion(-0.026702, 0.051861, 0.705052, 0.706752), "pos": Vector3(0.006779, -0.013204, -0.027274)},
	"DEF-palm.04.L": {"rot": Quaternion(-0.035085, -0.079435, -0.741244, 0.665595), "pos": Vector3(-0.005608, -0.024621, -0.023180)},
	"DEF-palm.04.R": {"rot": Quaternion(-0.035085, 0.079435, 0.741244, 0.665594), "pos": Vector3(0.006008, -0.026379, -0.024836)},
	"DEF-pelvis.L": {"rot": Quaternion(-0.140099, -0.155187, 0.946702, 0.245041), "pos": Vector3(0.000000, 0.000000, 0.000000)},
	"DEF-pelvis.R": {"rot": Quaternion(-0.140078, 0.141348, -0.950104, 0.240213), "pos": Vector3(-0.000000, 0.000000, 0.000000)},
	"DEF-shin.L": {"rot": Quaternion(0.910580, 0.253351, 0.088236, 0.314440), "pos": Vector3(-0.000000, -0.000000, -0.220724)},
	"DEF-shin.L.001": {"rot": Quaternion(0.000000, -0.000000, -0.168023, 0.985783), "pos": Vector3(0.000000, 0.000000, -0.192469)},
	"DEF-shin.R": {"rot": Quaternion(0.849210, -0.411019, -0.174679, 0.281768), "pos": Vector3(-0.000000, -0.000000, -0.223344)},
	"DEF-shin.R.001": {"rot": Quaternion(0.000000, 0.000000, 0.217086, 0.976153), "pos": Vector3(-0.000000, 0.000000, -0.202576)},
	"DEF-shoulder.L": {"rot": Quaternion(-0.420796, -0.568061, 0.420988, 0.568336), "pos": Vector3(0.031082, 0.003113, -0.116307)},
	"DEF-shoulder.R": {"rot": Quaternion(-0.420988, 0.568336, -0.420796, 0.568061), "pos": Vector3(-0.031211, 0.003106, -0.116277)},
	"DEF-spine": {"rot": Quaternion(-0.513124, 0.437555, -0.510398, 0.533613), "pos": Vector3(0.007983, -0.011319, 0.371962)},
	"DEF-spine.001": {"rot": Quaternion(-0.289052, -0.005122, 0.001312, 0.957299), "pos": Vector3(0.000000, 0.000000, -0.159321)},
	"DEF-spine.002": {"rot": Quaternion(-0.231483, 0.006311, 0.003947, 0.972810), "pos": Vector3(0.000000, 0.000000, -0.127709)},
	"DEF-spine.003": {"rot": Quaternion(-0.078217, -0.001150, -0.000742, 0.996935), "pos": Vector3(-0.000000, -0.000000, -0.120057)},
	"DEF-spine.004": {"rot": Quaternion(0.223806, 0.000497, 0.001176, 0.974633), "pos": Vector3(-0.000000, 0.000000, -0.106322)},
	"DEF-spine.005": {"rot": Quaternion(-0.030711, -0.000445, -0.000010, 0.999528), "pos": Vector3(0.000000, -0.000000, -0.067679)},
	"DEF-spine.006": {"rot": Quaternion(-0.032653, -0.000022, 0.001150, 0.999466), "pos": Vector3(-0.000000, -0.000000, -0.067542)},
	"DEF-teeth.B": {"rot": Quaternion(0.879914, 0.011670, -0.002728, 0.474981), "pos": Vector3(-0.001127, -0.052465, -0.132974)},
	"DEF-teeth.T": {"rot": Quaternion(-0.722389, -0.000287, -0.000654, 0.691486), "pos": Vector3(-0.000000, 0.185258, 0.036534)},
	"DEF-temple.L": {"rot": Quaternion(-0.995016, -0.010780, -0.093222, 0.033720), "pos": Vector3(0.136795, 0.064828, -0.078952)},
	"DEF-temple.R": {"rot": Quaternion(-0.995016, 0.010780, 0.093222, 0.033720), "pos": Vector3(-0.136795, 0.064828, -0.078952)},
	"DEF-thigh.L": {"rot": Quaternion(0.242639, -0.157158, -0.589338, 0.754393), "pos": Vector3(0.164877, 0.076004, -0.087764)},
	"DEF-thigh.L.001": {"rot": Quaternion(0.000000, 0.000000, 0.197120, 0.980379), "pos": Vector3(-0.000000, -0.000000, -0.220724)},
	"DEF-thigh.R": {"rot": Quaternion(0.288886, 0.123907, 0.746684, 0.586221), "pos": Vector3(-0.138636, 0.018206, -0.072210)},
	"DEF-thigh.R.001": {"rot": Quaternion(0.000000, -0.000000, -0.293852, 0.955851), "pos": Vector3(-0.000000, 0.000000, -0.223344)},
	"DEF-thumb.01.L": {"rot": Quaternion(-0.064850, 0.171975, -0.708030, 0.681845), "pos": Vector3(0.000174, 0.013870, 0.002334)},
	"DEF-thumb.01.R": {"rot": Quaternion(-0.064849, -0.171975, 0.708030, 0.681845), "pos": Vector3(-0.000186, 0.014860, 0.002501)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.041549, -0.027409, -0.012233, 0.998686), "pos": Vector3(-0.000000, -0.000000, -0.084560)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.041548, 0.027410, 0.012233, 0.998686), "pos": Vector3(0.000000, 0.000000, -0.091230)},
	"DEF-thumb.03.L": {"rot": Quaternion(-0.098441, -0.022152, 0.015687, 0.994773), "pos": Vector3(-0.000000, -0.000000, -0.030632)},
	"DEF-thumb.03.R": {"rot": Quaternion(-0.098439, 0.022152, -0.015687, 0.994773), "pos": Vector3(0.000000, -0.000000, -0.033049)},
	"DEF-toe.L": {"rot": Quaternion(-0.008345, -0.426065, -0.904467, 0.018382), "pos": Vector3(-0.000000, -0.000000, -0.132319)},
	"DEF-toe.R": {"rot": Quaternion(0.000181, -0.186229, -0.982506, 0.000074), "pos": Vector3(0.000000, 0.000000, -0.126747)},
	"DEF-tongue": {"rot": Quaternion(0.925272, 0.010617, -0.003802, 0.379136), "pos": Vector3(-0.001100, -0.044182, -0.121974)},
	"DEF-tongue.001": {"rot": Quaternion(-0.179221, -0.000000, 0.000000, 0.983809), "pos": Vector3(-0.000000, 0.000000, -0.022971)},
	"DEF-tongue.002": {"rot": Quaternion(-0.355451, -0.000000, -0.000000, 0.934695), "pos": Vector3(0.000000, 0.000000, -0.030496)},
	"DEF-upper_arm.L": {"rot": Quaternion(0.138504, -0.515878, -0.468856, 0.703463), "pos": Vector3(-0.000848, -0.031371, -0.115607)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(0.000001, 0.000001, 0.003264, 0.999995), "pos": Vector3(0.000000, -0.000000, -0.093115)},
	"DEF-upper_arm.R": {"rot": Quaternion(-0.050902, 0.437018, 0.548802, 0.710803), "pos": Vector3(0.000876, -0.031379, -0.115604)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(0.000000, -0.000000, 0.007530, 0.999972), "pos": Vector3(-0.000000, 0.000000, -0.091915)},
	# Non-DEF, mas com peso de malha: breast.L/R .002/.004 carregam 763 de
	# peso em body_011 (1.181 verts) e 844 em dress_001 (1.109 verts). No
	# Blender eles se movem com a pose (constraints do rig); no Godot o
	# palco so posava os 173 DEF, entao esses vertices ficavam em repouso
	# e o peito/vestido rasgavam. Medidos no frame 231 como os DEF.
	"breast.L.002": {"rot": Quaternion(0.118816, 0.003584, -0.132829, 0.983985), "pos": Vector3(0.000000, -0.000000, -0.059653)},
	"breast.L.004": {"rot": Quaternion(-0.097057, 0.202908, -0.011521, 0.974308), "pos": Vector3(0.000000, -0.000000, -0.131120)},
	"breast.R.002": {"rot": Quaternion(0.118816, -0.003584, 0.132829, 0.983985), "pos": Vector3(0.000000, 0.000000, -0.059653)},
	"breast.R.004": {"rot": Quaternion(-0.097057, -0.202908, 0.011521, 0.974308), "pos": Vector3(-0.000000, -0.000000, -0.131120)},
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
