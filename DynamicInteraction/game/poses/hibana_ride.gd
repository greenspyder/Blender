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
		"amp_rot": Vector3(0.12007, 0.00000, 0.00000),
		"peak_rot": Vector3(1.000, 0.500, 0.500),
		"amp_pos": Vector3(0.01573, 0.00464, 0.05068),
		"peak_pos": Vector3(0.492, 0.002, 0.001),
	},
	{
		"bone": "DEF-breast.L", "label": "breast_l",
		"amp_rot": Vector3(0.00000, 0.00000, 0.00000),
		"peak_rot": Vector3(0.500, 0.500, 0.500),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos": Vector3(0.500, 0.500, 0.500),
	},
	{
		"bone": "DEF-breast.R", "label": "breast_r",
		"amp_rot": Vector3(0.00000, 0.00000, 0.00000),
		"peak_rot": Vector3(0.500, 0.500, 0.500),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos": Vector3(0.500, 0.500, 0.500),
	},
	{
		"bone": "DEF-forearm.R", "label": "forearm_r",
		"amp_rot": Vector3(0.25501, 0.01984, 0.05208),
		"peak_rot": Vector3(0.704, 0.697, 0.718),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos": Vector3(0.500, 0.500, 0.500),
	},
	{
		"bone": "DEF-ass.R", "label": "ass_r",
		"amp_rot": Vector3(0.06493, 0.10204, 0.16379),
		"peak_rot": Vector3(0.011, 0.554, 0.188),
		"amp_pos": Vector3(0.00245, 0.00207, 0.02307),
		"peak_pos": Vector3(0.210, 0.605, 0.734),
	},
	{
		"bone": "DEF-upper_arm.R", "label": "upper_arm_r",
		"amp_rot": Vector3(0.25214, 0.04384, 0.08947),
		"peak_rot": Vector3(0.214, 0.731, 0.734),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos": Vector3(0.500, 0.500, 0.500),
	},
	{
		"bone": "DEF-thigh.R", "label": "thigh_r",
		"amp_rot": Vector3(0.02135, 0.16377, 0.08146),
		"peak_rot": Vector3(0.045, 0.693, 0.625),
		"amp_pos": Vector3(0.00246, 0.00192, 0.02293),
		"peak_pos": Vector3(0.202, 0.608, 0.734),
	},
	{
		"bone": "DEF-ass.L", "label": "ass_l",
		"amp_rot": Vector3(0.08122, 0.04875, 0.14287),
		"peak_rot": Vector3(0.999, 0.915, 0.348),
		"amp_pos": Vector3(0.00210, 0.00496, 0.02429),
		"peak_pos": Vector3(0.474, 0.054, 0.210),
	},
	{
		"bone": "DEF-shin.L", "label": "shin_l",
		"amp_rot": Vector3(0.08086, 0.08089, 0.08090),
		"peak_rot": Vector3(0.397, 0.952, 0.882),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos": Vector3(0.500, 0.500, 0.500),
	},
	{
		"bone": "DEF-shin.R", "label": "shin_r",
		"amp_rot": Vector3(0.08125, 0.09437, 0.08750),
		"peak_rot": Vector3(0.591, 0.613, 0.631),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos": Vector3(0.500, 0.500, 0.500),
	},
	{
		"bone": "DEF-forearm.L", "label": "forearm_l",
		"amp_rot": Vector3(0.12733, 0.00000, 0.00000),
		"peak_rot": Vector3(0.928, 0.500, 0.500),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos": Vector3(0.500, 0.500, 0.500),
	},
	{
		"bone": "DEF-foot.R", "label": "foot_r",
		"amp_rot": Vector3(0.04392, 0.06521, 0.03829),
		"peak_rot": Vector3(0.507, 0.510, 0.007),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos": Vector3(0.500, 0.500, 0.500),
	},
	{
		"bone": "DEF-thigh.R.001", "label": "thigh_r_001",
		"amp_rot": Vector3(0.00000, 0.10704, 0.00000),
		"peak_rot": Vector3(0.500, 0.126, 0.500),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos": Vector3(0.500, 0.500, 0.500),
	},
	{
		"bone": "DEF-thigh.L", "label": "thigh_l",
		"amp_rot": Vector3(0.01289, 0.14535, 0.05294),
		"peak_rot": Vector3(0.075, 0.835, 0.781),
		"amp_pos": Vector3(0.00223, 0.00509, 0.02416),
		"peak_pos": Vector3(0.476, 0.051, 0.210),
	},
	{
		"bone": "DEF-hand.R", "label": "hand_r",
		"amp_rot": Vector3(0.14853, 0.02308, 0.10692),
		"peak_rot": Vector3(0.788, 0.946, 0.355),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos": Vector3(0.500, 0.500, 0.500),
	},
	{
		"bone": "DEF-thigh.L.001", "label": "thigh_l_001",
		"amp_rot": Vector3(0.00000, 0.09374, 0.00000),
		"peak_rot": Vector3(0.500, 0.373, 0.500),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos": Vector3(0.500, 0.500, 0.500),
	},
	{
		"bone": "DEF-foot.L", "label": "foot_l",
		"amp_rot": Vector3(0.03212, 0.04788, 0.02676),
		"peak_rot": Vector3(0.509, 0.011, 0.509),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos": Vector3(0.500, 0.500, 0.500),
	},
	{
		"bone": "DEF-hand.L", "label": "hand_l",
		"amp_rot": Vector3(0.03865, 0.04688, 0.03952),
		"peak_rot": Vector3(0.926, 0.922, 0.929),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos": Vector3(0.500, 0.500, 0.500),
	},
	{
		"bone": "DEF-spine.006", "label": "spine_006",
		"amp_rot": Vector3(0.07141, 0.00000, 0.00000),
		"peak_rot": Vector3(0.426, 0.500, 0.500),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos": Vector3(0.500, 0.500, 0.500),
	},
	{
		"bone": "DEF-spine.002", "label": "spine_002",
		"amp_rot": Vector3(0.07404, 0.00959, 0.01548),
		"peak_rot": Vector3(0.586, 0.520, 0.958),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos": Vector3(0.500, 0.500, 0.500),
		"amp_scale": Vector3(0.10365, 0.20499, 0.05950),
		"peak_scale": Vector3(0.462, 0.943, 0.399),
	},
	{
		"bone": "DEF-upper_arm.L", "label": "upper_arm_l",
		"amp_rot": Vector3(0.06395, 0.00966, 0.01209),
		"peak_rot": Vector3(0.426, 0.415, 0.413),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos": Vector3(0.500, 0.500, 0.500),
	},
	{
		"bone": "DEF-spine.004", "label": "spine_004",
		"amp_rot": Vector3(0.05186, 0.00000, 0.00000),
		"peak_rot": Vector3(0.426, 0.500, 0.500),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos": Vector3(0.500, 0.500, 0.500),
	},
	{
		"bone": "DEF-spine.003", "label": "spine_003",
		"amp_rot": Vector3(0.04448, 0.00000, 0.00000),
		"peak_rot": Vector3(0.922, 0.500, 0.500),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos": Vector3(0.500, 0.500, 0.500),
		"amp_scale": Vector3(0.06293, 0.11044, 0.06182),
		"peak_scale": Vector3(0.893, 0.394, 0.893),
	},
	{
		"bone": "DEF-forearm.L.001", "label": "forearm_l_001",
		"amp_rot": Vector3(0.00000, 0.04098, 0.00000),
		"peak_rot": Vector3(0.500, 0.923, 0.500),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos": Vector3(0.500, 0.500, 0.500),
	},
	{
		"bone": "DEF-forearm.R.001", "label": "forearm_r_001",
		"amp_rot": Vector3(0.00000, 0.05952, 0.00000),
		"peak_rot": Vector3(0.500, 0.226, 0.500),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos": Vector3(0.500, 0.500, 0.500),
	},
	{
		"bone": "DEF-upper_arm.R.001", "label": "upper_arm_r_001",
		"amp_rot": Vector3(0.00000, 0.02640, 0.00000),
		"peak_rot": Vector3(0.500, 0.228, 0.500),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos": Vector3(0.500, 0.500, 0.500),
	},
	{
		"bone": "DEF-spine.001", "label": "spine_001",
		"amp_rot": Vector3(0.00000, 0.00000, 0.00000),
		"peak_rot": Vector3(0.500, 0.500, 0.500),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos": Vector3(0.500, 0.500, 0.500),
		"amp_scale": Vector3(0.05733, 0.11823, 0.05733),
		"peak_scale": Vector3(0.028, 0.532, 0.028),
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
## CORRIGIDO (tentativa 3, 2026-12-09, ideia do Lucas): a postura aqui NAO
## e a pose ABSOLUTA do Blender — e o DELTA (pose - repouso) composto por
## cima do repouso do GLB, com escala por osso. Motivo medido: o bake
## e800a7d congelou a forma do frame 2 na malha do GLB, entao a pose
## absoluta aplicava a deformacao do frame 2 DUAS vezes (torcao das coxas;
## vertices deformados ate 139 mm fora do Blender mesmo com os ossos
## certos). Com o delta a mediana cai para ~4 mm (via escala; ~12 mm via
## locais). A escala importa porque o shear da composicao sobrevive ao
## set_bone_pose_scale, mas o set_bone_pose_rotation/position descarta
## o shear — por isso cada osso carrega "scale" (o palco aplica via
## set_bone_pose_scale; poses sem "scale" nao mudam).
const BASE_POSE := {
	"DEF-ass.L": {"rot": Quaternion(0.488344, 0.317974, -0.584118, 0.564995), "pos": Vector3(0.153616, 0.083281, 0.070457), "scale": Vector3(0.931096, 0.920720, 0.930749)},
	"DEF-ass.R": {"rot": Quaternion(0.422114, -0.411532, 0.718150, 0.369760), "pos": Vector3(-0.129510, 0.068396, 0.015941), "scale": Vector3(0.929722, 0.922630, 0.930231)},
	"DEF-breast.L": {"rot": Quaternion(-0.024537, 0.233377, 0.972057, -0.006171), "pos": Vector3(0.090443, 0.102547, -0.046586), "scale": Vector3(0.999740, 1.000370, 0.999889)},
	"DEF-breast.R": {"rot": Quaternion(0.024413, 0.233390, 0.972060, 0.005671), "pos": Vector3(-0.090567, 0.102461, -0.046605), "scale": Vector3(0.999725, 1.000370, 0.999905)},
	"DEF-brow.B.L": {"rot": Quaternion(0.041211, 0.563886, 0.506382, 0.651084), "pos": Vector3(0.123332, 0.069157, 0.144625), "scale": Vector3(0.999995, 1.000010, 0.999996)},
	"DEF-brow.B.L.001": {"rot": Quaternion(-0.229547, 0.003132, 0.013939, 0.973193), "pos": Vector3(0.000000, 0.034678, -0.000000), "scale": Vector3(1.000004, 0.999993, 1.000001)},
	"DEF-brow.B.L.002": {"rot": Quaternion(-0.258750, 0.007959, 0.051256, 0.964551), "pos": Vector3(0.000000, 0.035311, 0.000000), "scale": Vector3(1.000001, 0.999997, 1.000001)},
	"DEF-brow.B.L.003": {"rot": Quaternion(-0.197359, 0.004239, 0.070548, 0.977780), "pos": Vector3(0.000000, 0.020231, 0.000001), "scale": Vector3(0.999999, 1.000002, 0.999999)},
	"DEF-brow.B.L.004": {"rot": Quaternion(-0.432921, 0.111876, 0.894434, 0.007151), "pos": Vector3(0.032513, 0.073462, 0.181929), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R": {"rot": Quaternion(0.041209, -0.563885, -0.506384, 0.651085), "pos": Vector3(-0.123332, 0.069157, 0.144624), "scale": Vector3(0.999998, 1.000004, 0.999998)},
	"DEF-brow.B.R.001": {"rot": Quaternion(-0.229544, -0.003131, -0.013937, 0.973193), "pos": Vector3(-0.000001, 0.034678, -0.000000), "scale": Vector3(1.000003, 0.999995, 1.000002)},
	"DEF-brow.B.R.002": {"rot": Quaternion(-0.258748, -0.007962, -0.051268, 0.964550), "pos": Vector3(0.000001, 0.035311, -0.000001), "scale": Vector3(0.999999, 1.000001, 1.000000)},
	"DEF-brow.B.R.003": {"rot": Quaternion(-0.197358, -0.004237, -0.070538, 0.977781), "pos": Vector3(-0.000001, 0.020230, 0.000001), "scale": Vector3(0.999996, 1.000008, 0.999997)},
	"DEF-brow.B.R.004": {"rot": Quaternion(0.432922, 0.111878, 0.894433, -0.007149), "pos": Vector3(-0.032514, 0.073462, 0.181928), "scale": Vector3(0.999998, 1.000003, 0.999998)},
	"DEF-brow.T.L": {"rot": Quaternion(-0.051945, -0.390876, -0.016592, 0.918826), "pos": Vector3(0.126827, 0.033004, 0.129647), "scale": Vector3(1.000000, 0.999999, 1.000001)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.646072, -0.312789, 0.189591, 0.669933), "pos": Vector3(0.131749, 0.101829, 0.123936), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.220142, -0.002708, 0.256121, 0.941240), "pos": Vector3(0.000001, 0.087774, -0.000000), "scale": Vector3(1.000000, 1.000000, 0.999999)},
	"DEF-brow.T.L.003": {"rot": Quaternion(0.791849, -0.218505, 0.554801, 0.132008), "pos": Vector3(0.030208, 0.097743, 0.200900), "scale": Vector3(1.000001, 0.999999, 1.000001)},
	"DEF-brow.T.R": {"rot": Quaternion(-0.051945, 0.390876, 0.016592, 0.918827), "pos": Vector3(-0.126828, 0.033004, 0.129647), "scale": Vector3(1.000001, 0.999997, 1.000001)},
	"DEF-brow.T.R.001": {"rot": Quaternion(0.646073, 0.312788, -0.189592, 0.669932), "pos": Vector3(-0.131750, 0.101830, 0.123936), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.220139, 0.002709, -0.256119, 0.941241), "pos": Vector3(-0.000000, 0.087774, 0.000000), "scale": Vector3(0.999999, 1.000003, 0.999998)},
	"DEF-brow.T.R.003": {"rot": Quaternion(0.791850, 0.218505, -0.554800, 0.132009), "pos": Vector3(-0.030207, 0.097742, 0.200899), "scale": Vector3(1.000001, 0.999998, 1.000001)},
	"DEF-cheek.B.L": {"rot": Quaternion(-0.564690, -0.295365, -0.342805, 0.690195), "pos": Vector3(0.033815, -0.059402, 0.194184), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.652892, 0.000207, 0.079146, 0.753305), "pos": Vector3(-0.000001, 0.113509, 0.000001), "scale": Vector3(0.999998, 1.000005, 0.999997)},
	"DEF-cheek.B.R": {"rot": Quaternion(-0.564691, 0.295364, 0.342805, 0.690195), "pos": Vector3(-0.033816, -0.059401, 0.194185), "scale": Vector3(0.999999, 1.000001, 1.000000)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.652892, -0.000207, -0.079145, 0.753305), "pos": Vector3(0.000001, 0.113510, -0.000000), "scale": Vector3(0.999998, 1.000004, 0.999997)},
	"DEF-cheek.T.L": {"rot": Quaternion(0.809959, -0.361994, -0.417362, 0.196814), "pos": Vector3(0.126827, 0.033004, 0.129647), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.367915, 0.008668, 0.499027, 0.784561), "pos": Vector3(-0.000000, 0.074058, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.T.R": {"rot": Quaternion(0.809959, 0.361993, 0.417363, 0.196814), "pos": Vector3(-0.126828, 0.033004, 0.129647), "scale": Vector3(1.000000, 1.000001, 0.999999)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.367915, -0.008667, -0.499027, 0.784561), "pos": Vector3(0.000001, 0.074058, 0.000000), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-chin": {"rot": Quaternion(-0.680291, 0.000000, -0.000000, 0.732942), "pos": Vector3(0.000001, 0.178153, -0.000000), "scale": Vector3(0.999996, 1.000007, 0.999997)},
	"DEF-chin.001": {"rot": Quaternion(-0.531579, 0.000000, -0.000000, 0.847009), "pos": Vector3(-0.000000, 0.022957, -0.000001), "scale": Vector3(1.000006, 0.999997, 0.999997)},
	"DEF-chin.L": {"rot": Quaternion(-0.487964, 0.002501, 0.271544, 0.829547), "pos": Vector3(-0.000001, 0.088359, -0.000002), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-chin.R": {"rot": Quaternion(-0.487964, -0.002501, -0.271545, 0.829547), "pos": Vector3(-0.000001, 0.088359, 0.000000), "scale": Vector3(1.000001, 1.000000, 1.000000)},
	"DEF-ear.L": {"rot": Quaternion(-0.008924, -0.100294, -0.076266, 0.991990), "pos": Vector3(0.136242, -0.013793, 0.054824), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L.001": {"rot": Quaternion(-0.404866, -0.002722, -0.173842, 0.897694), "pos": Vector3(0.000000, 0.045571, -0.000001), "scale": Vector3(1.000000, 0.999999, 1.000001)},
	"DEF-ear.L.002": {"rot": Quaternion(0.873736, 0.008433, 0.371871, -0.313411), "pos": Vector3(0.009500, 0.064059, -0.021941), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L.003": {"rot": Quaternion(-0.535837, 0.003536, -0.193027, 0.821953), "pos": Vector3(-0.000001, 0.041812, 0.000000), "scale": Vector3(0.999997, 1.000005, 0.999998)},
	"DEF-ear.L.004": {"rot": Quaternion(0.660273, 0.002946, 0.261801, 0.703911), "pos": Vector3(0.010692, 0.000264, -0.027302), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-ear.R": {"rot": Quaternion(-0.008924, 0.100293, 0.076266, 0.991991), "pos": Vector3(-0.136241, -0.013793, 0.054824), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R.001": {"rot": Quaternion(-0.404866, 0.002722, 0.173841, 0.897695), "pos": Vector3(0.000001, 0.045570, -0.000000), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-ear.R.002": {"rot": Quaternion(0.873736, -0.008433, -0.371871, -0.313410), "pos": Vector3(-0.009500, 0.064058, -0.021941), "scale": Vector3(0.999999, 1.000002, 0.999999)},
	"DEF-ear.R.003": {"rot": Quaternion(-0.535838, -0.003537, 0.193026, 0.821953), "pos": Vector3(0.000000, 0.041811, 0.000000), "scale": Vector3(0.999999, 1.000004, 0.999996)},
	"DEF-ear.R.004": {"rot": Quaternion(0.660273, -0.002946, -0.261801, 0.703911), "pos": Vector3(-0.010694, 0.000265, -0.027301), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye.L": {"rot": Quaternion(0.037602, 0.722382, 0.690388, 0.010679), "pos": Vector3(0.058227, 0.042088, 0.128847), "scale": Vector3(1.000000, 0.999999, 1.000001)},
	"DEF-eye.R": {"rot": Quaternion(-0.037602, 0.722382, 0.690388, -0.010679), "pos": Vector3(-0.058227, 0.042088, 0.128847), "scale": Vector3(1.000001, 1.000001, 1.000000)},
	"DEF-eye_iris.L": {"rot": Quaternion(0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000001, 0.035797, 0.000001), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-eye_iris.R": {"rot": Quaternion(0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, 0.035797, 0.000000), "scale": Vector3(0.999999, 1.000000, 1.000000)},
	"DEF-eye_master.L": {"rot": Quaternion(-0.002291, 0.000001, -0.022724, 0.999739), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_master.R": {"rot": Quaternion(-0.002291, -0.000001, 0.022724, 0.999739), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.128512, -0.011999, -0.044916, 0.990618), "pos": Vector3(-0.000689, 0.070385, 0.000216), "scale": Vector3(1.000000, 0.999999, 0.999999)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.128512, 0.011999, 0.044916, 0.990618), "pos": Vector3(0.000689, 0.070384, 0.000216), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-f_index.02.L": {"rot": Quaternion(0.111573, 0.001199, -0.015073, 0.993641), "pos": Vector3(0.000000, 0.050258, -0.000004), "scale": Vector3(1.000000, 1.001466, 0.998536)},
	"DEF-f_index.02.R": {"rot": Quaternion(-0.129237, -0.004590, 0.014417, 0.991498), "pos": Vector3(0.000000, 0.050618, 0.000001), "scale": Vector3(1.000000, 0.999998, 1.000000)},
	"DEF-f_index.03.L": {"rot": Quaternion(0.230359, 0.009427, 0.007036, 0.973035), "pos": Vector3(-0.000000, 0.027771, -0.000006), "scale": Vector3(1.000006, 1.003646, 0.996361)},
	"DEF-f_index.03.R": {"rot": Quaternion(-0.007834, -0.007365, -0.008968, 0.999902), "pos": Vector3(-0.000001, 0.027973, -0.000001), "scale": Vector3(1.000000, 0.999997, 1.000000)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.063700, -0.070811, 0.057247, 0.993806), "pos": Vector3(0.000115, 0.071179, -0.000438), "scale": Vector3(0.999999, 0.999999, 1.000000)},
	"DEF-f_middle.01.R": {"rot": Quaternion(0.063701, 0.070811, -0.057248, 0.993806), "pos": Vector3(-0.000114, 0.071180, -0.000437), "scale": Vector3(0.999999, 1.000001, 1.000000)},
	"DEF-f_middle.02.L": {"rot": Quaternion(0.128646, 0.025115, -0.027891, 0.990980), "pos": Vector3(-0.000001, 0.059835, -0.000004), "scale": Vector3(1.000000, 1.000929, 0.999075)},
	"DEF-f_middle.02.R": {"rot": Quaternion(-0.112145, -0.031156, 0.021046, 0.992980), "pos": Vector3(-0.000001, 0.060259, 0.000001), "scale": Vector3(1.000001, 0.999998, 1.000000)},
	"DEF-f_middle.03.L": {"rot": Quaternion(0.221076, -0.025555, 0.009913, 0.974871), "pos": Vector3(0.000000, 0.025066, -0.000007), "scale": Vector3(1.000021, 1.003101, 0.996885)},
	"DEF-f_middle.03.R": {"rot": Quaternion(-0.017632, 0.027135, -0.003598, 0.999470), "pos": Vector3(0.000001, 0.025250, -0.000001), "scale": Vector3(1.000000, 1.000001, 0.999999)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(0.032004, -0.063840, 0.147957, 0.986412), "pos": Vector3(0.000749, 0.072487, 0.000036), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(0.032005, 0.063841, -0.147957, 0.986412), "pos": Vector3(-0.000750, 0.072487, 0.000035), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(0.119286, -0.029264, 0.050610, 0.991137), "pos": Vector3(0.000002, 0.044281, -0.000004), "scale": Vector3(1.000001, 1.000613, 0.999389)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(-0.121126, 0.039979, -0.042275, 0.990930), "pos": Vector3(-0.000001, 0.044601, -0.000000), "scale": Vector3(1.000000, 0.999993, 1.000000)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(0.212475, -0.030600, 0.021524, 0.976450), "pos": Vector3(0.000001, 0.019635, -0.000007), "scale": Vector3(1.000173, 1.002433, 0.997403)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(-0.026354, 0.034491, -0.013980, 0.998960), "pos": Vector3(0.000000, 0.019780, 0.000000), "scale": Vector3(1.000000, 1.000009, 1.000000)},
	"DEF-f_ring.01.L": {"rot": Quaternion(0.041020, -0.007550, 0.118805, 0.992041), "pos": Vector3(0.000652, 0.072232, -0.000213), "scale": Vector3(0.999999, 0.999999, 1.000000)},
	"DEF-f_ring.01.R": {"rot": Quaternion(0.041020, 0.007550, -0.118805, 0.992041), "pos": Vector3(-0.000651, 0.072232, -0.000213), "scale": Vector3(1.000000, 0.999998, 1.000000)},
	"DEF-f_ring.02.L": {"rot": Quaternion(0.119550, -0.000565, 0.006798, 0.992805), "pos": Vector3(-0.000000, 0.060165, -0.000005), "scale": Vector3(1.000001, 1.000510, 0.999492)},
	"DEF-f_ring.02.R": {"rot": Quaternion(-0.121369, 0.001798, -0.006544, 0.992584), "pos": Vector3(0.000000, 0.060592, -0.000001), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-f_ring.03.L": {"rot": Quaternion(0.221933, -0.061553, 0.018840, 0.972935), "pos": Vector3(0.000002, 0.023717, -0.000006), "scale": Vector3(1.000209, 1.002754, 0.997043)},
	"DEF-f_ring.03.R": {"rot": Quaternion(-0.016412, 0.064039, -0.003847, 0.997805), "pos": Vector3(-0.000000, 0.023894, 0.000002), "scale": Vector3(1.000000, 1.000002, 1.000000)},
	"DEF-foot.L": {"rot": Quaternion(-0.838269, 0.164702, 0.053129, 0.517065), "pos": Vector3(-0.000000, 0.238056, 0.000001), "scale": Vector3(0.898046, 1.003421, 1.150207)},
	"DEF-foot.R": {"rot": Quaternion(0.844264, 0.215129, -0.069827, -0.485862), "pos": Vector3(0.000000, 0.238055, 0.000001), "scale": Vector3(0.973734, 0.974187, 1.088919)},
	"DEF-forearm.L": {"rot": Quaternion(0.654767, -0.005551, 0.009253, 0.755754), "pos": Vector3(0.000001, 0.115670, -0.000017), "scale": Vector3(0.948404, 0.809880, 1.307062)},
	"DEF-forearm.L.001": {"rot": Quaternion(-0.000000, -0.214006, -0.000000, 0.976832), "pos": Vector3(0.000009, 0.091738, 0.000016), "scale": Vector3(1.000001, 1.000001, 0.999999)},
	"DEF-forearm.R": {"rot": Quaternion(0.687202, -0.006093, 0.001592, 0.726439), "pos": Vector3(-0.000002, 0.115709, -0.000016), "scale": Vector3(0.942409, 0.798419, 1.329916)},
	"DEF-forearm.R.001": {"rot": Quaternion(0.000000, -0.058052, -0.000001, 0.998314), "pos": Vector3(-0.000020, 0.091775, 0.000022), "scale": Vector3(1.061572, 1.000001, 1.061571)},
	"DEF-forehead.L": {"rot": Quaternion(0.705477, -0.012410, 0.705351, 0.068031), "pos": Vector3(0.035284, 0.142045, 0.197388), "scale": Vector3(1.000001, 1.000001, 1.000001)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.768541, -0.013485, 0.621030, 0.153246), "pos": Vector3(0.081553, 0.144210, 0.181655), "scale": Vector3(1.000006, 0.999989, 1.000006)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.937078, -0.048549, 0.345072, 0.021279), "pos": Vector3(0.135651, 0.138548, 0.123702), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-forehead.R": {"rot": Quaternion(0.705480, 0.012410, -0.705348, 0.068031), "pos": Vector3(-0.035283, 0.142045, 0.197389), "scale": Vector3(0.999999, 1.000002, 0.999999)},
	"DEF-forehead.R.001": {"rot": Quaternion(0.768542, 0.013487, -0.621030, 0.153242), "pos": Vector3(-0.081552, 0.144210, 0.181655), "scale": Vector3(1.000004, 0.999993, 1.000004)},
	"DEF-forehead.R.002": {"rot": Quaternion(0.937078, 0.048549, -0.345072, 0.021279), "pos": Vector3(-0.135653, 0.138548, 0.123701), "scale": Vector3(1.000001, 0.999999, 1.000001)},
	"DEF-hand.L": {"rot": Quaternion(-0.164455, -0.213862, -0.240680, 0.932358), "pos": Vector3(0.000013, 0.091738, -0.000001), "scale": Vector3(0.972172, 1.067457, 0.976594)},
	"DEF-hand.R": {"rot": Quaternion(0.107005, -0.057480, -0.579108, 0.806151), "pos": Vector3(-0.000025, 0.091806, -0.000013), "scale": Vector3(1.175398, 0.979063, 0.957527)},
	"DEF-jaw": {"rot": Quaternion(-0.410707, 0.000001, -0.000000, 0.911767), "pos": Vector3(0.000001, 0.135588, 0.048108), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw.L": {"rot": Quaternion(0.290803, -0.046983, 0.162035, 0.941791), "pos": Vector3(0.135876, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000002, 1.000000)},
	"DEF-jaw.L.001": {"rot": Quaternion(-0.300643, 0.000699, 0.160882, 0.940069), "pos": Vector3(0.000000, 0.068087, 0.000001), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-jaw.R": {"rot": Quaternion(0.290804, 0.046983, -0.162035, 0.941791), "pos": Vector3(-0.135876, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000002, 1.000000)},
	"DEF-jaw.R.001": {"rot": Quaternion(-0.300645, -0.000699, -0.160883, 0.940069), "pos": Vector3(-0.000000, 0.068086, 0.000002), "scale": Vector3(1.000000, 0.999999, 0.999999)},
	"DEF-jaw_master": {"rot": Quaternion(0.949135, -0.000000, 0.000000, 0.314870), "pos": Vector3(-0.000000, 0.014012, 0.065754), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.L": {"rot": Quaternion(0.219377, -0.554631, 0.630198, 0.497101), "pos": Vector3(0.020571, 0.039416, -0.007266), "scale": Vector3(1.000024, 0.999955, 1.000024)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.106858, -0.017453, -0.129190, 0.985691), "pos": Vector3(0.000000, 0.009840, -0.000000), "scale": Vector3(0.999970, 1.000059, 0.999970)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.244337, -0.025404, -0.152460, 0.957293), "pos": Vector3(-0.000001, 0.012901, -0.000001), "scale": Vector3(1.000006, 0.999992, 1.000001)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.022250, -0.014030, -0.329846, 0.943668), "pos": Vector3(0.000000, 0.014825, -0.000000), "scale": Vector3(1.000002, 0.999993, 1.000005)},
	"DEF-lid.B.R": {"rot": Quaternion(-0.219381, -0.554629, 0.630195, -0.497105), "pos": Vector3(-0.020573, 0.039416, -0.007267), "scale": Vector3(1.000000, 1.000001, 0.999999)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.106855, 0.017452, 0.129192, 0.985691), "pos": Vector3(-0.000000, 0.009839, 0.000000), "scale": Vector3(1.000005, 0.999988, 1.000006)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.244342, 0.025406, 0.152454, 0.957293), "pos": Vector3(-0.000000, 0.012903, 0.000000), "scale": Vector3(0.999993, 1.000014, 0.999995)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.022245, 0.014029, 0.329840, 0.943671), "pos": Vector3(-0.000000, 0.014823, -0.000001), "scale": Vector3(1.000017, 0.999961, 1.000020)},
	"DEF-lid.T.L": {"rot": Quaternion(0.590291, 0.386478, -0.005162, 0.708636), "pos": Vector3(-0.021216, 0.034007, -0.000833), "scale": Vector3(0.999978, 1.000044, 0.999978)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.143592, 0.034854, -0.359356, 0.921428), "pos": Vector3(0.000000, 0.011555, 0.000001), "scale": Vector3(1.000003, 0.999970, 1.000026)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.170144, 0.033705, -0.199070, 0.964513), "pos": Vector3(-0.000000, 0.016796, 0.000000), "scale": Vector3(0.999992, 1.000015, 0.999992)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.245823, 0.000164, -0.316581, 0.916159), "pos": Vector3(-0.000000, 0.011414, 0.000000), "scale": Vector3(1.000004, 0.999992, 1.000005)},
	"DEF-lid.T.R": {"rot": Quaternion(0.590295, -0.386476, 0.005161, 0.708634), "pos": Vector3(0.021215, 0.034006, -0.000833), "scale": Vector3(0.999970, 1.000060, 0.999970)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.143587, -0.034858, 0.359366, 0.921425), "pos": Vector3(0.000001, 0.011554, -0.000000), "scale": Vector3(1.000005, 0.999958, 1.000038)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.170141, -0.033701, 0.199036, 0.964521), "pos": Vector3(-0.000000, 0.016797, 0.000000), "scale": Vector3(1.000007, 0.999989, 1.000004)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.245830, -0.000169, 0.316603, 0.916150), "pos": Vector3(0.000000, 0.011413, -0.000001), "scale": Vector3(0.999989, 1.000030, 0.999982)},
	"DEF-lip.B.L": {"rot": Quaternion(-0.479747, -0.440962, -0.415608, 0.634559), "pos": Vector3(-0.000000, -0.071062, 0.208980), "scale": Vector3(1.000006, 0.999989, 1.000006)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.085858, 0.029633, 0.159587, 0.982997), "pos": Vector3(0.000000, 0.018578, -0.000001), "scale": Vector3(0.999988, 1.000024, 0.999987)},
	"DEF-lip.B.R": {"rot": Quaternion(-0.479753, 0.440957, 0.415607, 0.634558), "pos": Vector3(-0.000000, -0.071062, 0.208980), "scale": Vector3(1.000002, 0.999998, 1.000001)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.085868, -0.029636, -0.159581, 0.982997), "pos": Vector3(0.000000, 0.018578, -0.000001), "scale": Vector3(0.999995, 1.000010, 0.999996)},
	"DEF-lip.T.L": {"rot": Quaternion(-0.635543, -0.380140, -0.407551, 0.534304), "pos": Vector3(0.000001, -0.052668, 0.216828), "scale": Vector3(0.999999, 1.000002, 0.999999)},
	"DEF-lip.T.L.001": {"rot": Quaternion(0.000450, -0.081712, 0.194750, 0.977443), "pos": Vector3(0.000000, 0.019884, -0.000000), "scale": Vector3(0.999998, 1.000002, 0.999999)},
	"DEF-lip.T.R": {"rot": Quaternion(-0.635544, 0.380138, 0.407551, 0.534304), "pos": Vector3(0.000001, -0.052668, 0.216828), "scale": Vector3(1.000003, 0.999994, 1.000003)},
	"DEF-lip.T.R.001": {"rot": Quaternion(0.000455, 0.081711, -0.194746, 0.977444), "pos": Vector3(-0.000001, 0.019886, 0.000001), "scale": Vector3(0.999993, 1.000014, 0.999993)},
	"DEF-nose": {"rot": Quaternion(0.975813, -0.000000, 0.000000, 0.218606), "pos": Vector3(0.000001, 0.044404, 0.198851), "scale": Vector3(1.000005, 0.999989, 1.000005)},
	"DEF-nose.001": {"rot": Quaternion(-0.143636, 0.000000, -0.000000, 0.989631), "pos": Vector3(-0.000000, 0.028349, 0.000001), "scale": Vector3(0.999993, 1.000014, 0.999993)},
	"DEF-nose.002": {"rot": Quaternion(0.969702, -0.000000, 0.000000, -0.244289), "pos": Vector3(0.000001, -0.009574, 0.236257), "scale": Vector3(0.999994, 1.000014, 0.999993)},
	"DEF-nose.003": {"rot": Quaternion(0.257617, 0.000000, -0.000001, 0.966247), "pos": Vector3(-0.000000, 0.019784, 0.000000), "scale": Vector3(1.000012, 0.999979, 1.000008)},
	"DEF-nose.004": {"rot": Quaternion(0.995800, 0.000001, 0.000000, 0.091550), "pos": Vector3(0.000000, -0.035138, 0.213788), "scale": Vector3(0.999995, 1.000011, 0.999995)},
	"DEF-nose.L": {"rot": Quaternion(-0.000047, -0.177226, 0.008007, 0.984138), "pos": Vector3(0.000001, 0.057656, -0.000001), "scale": Vector3(0.999997, 1.000004, 0.999998)},
	"DEF-nose.L.001": {"rot": Quaternion(-0.134787, 0.815498, 0.498707, 0.260936), "pos": Vector3(0.021421, -0.030377, 0.203104), "scale": Vector3(0.999999, 1.000002, 0.999999)},
	"DEF-nose.R": {"rot": Quaternion(-0.000049, 0.177226, -0.008005, 0.984138), "pos": Vector3(-0.000002, 0.057656, 0.000000), "scale": Vector3(1.000003, 0.999994, 1.000003)},
	"DEF-nose.R.001": {"rot": Quaternion(0.134787, 0.815498, 0.498707, -0.260935), "pos": Vector3(-0.021421, -0.030377, 0.203104), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.01.L": {"rot": Quaternion(0.012483, 0.735519, 0.073815, 0.673355), "pos": Vector3(-0.002439, 0.022886, 0.013470), "scale": Vector3(1.000000, 1.000001, 1.000001)},
	"DEF-palm.01.R": {"rot": Quaternion(0.012483, -0.735519, -0.073815, 0.673355), "pos": Vector3(0.002439, 0.022886, 0.013470), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.02.L": {"rot": Quaternion(-0.003358, 0.740178, -0.008756, 0.672345), "pos": Vector3(-0.005718, 0.026008, 0.000295), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-palm.02.R": {"rot": Quaternion(-0.003358, -0.740178, 0.008756, 0.672345), "pos": Vector3(0.005718, 0.026010, 0.000295), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-palm.03.L": {"rot": Quaternion(-0.026702, 0.705052, -0.051861, 0.706752), "pos": Vector3(-0.006327, 0.025456, -0.012323), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.03.R": {"rot": Quaternion(-0.026702, -0.705052, 0.051861, 0.706752), "pos": Vector3(0.006327, 0.025457, -0.012324), "scale": Vector3(0.999999, 1.000000, 1.000000)},
	"DEF-palm.04.L": {"rot": Quaternion(-0.035085, 0.741244, -0.079435, 0.665595), "pos": Vector3(-0.005608, 0.023180, -0.024621), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.04.R": {"rot": Quaternion(-0.035085, -0.741244, 0.079435, 0.665594), "pos": Vector3(0.005608, 0.023180, -0.024621), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-pelvis.L": {"rot": Quaternion(0.200787, 0.901634, 0.266671, -0.275004), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(0.999159, 1.000800, 1.000043)},
	"DEF-pelvis.R": {"rot": Quaternion(-0.201413, 0.901493, 0.266860, 0.274827), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(1.000845, 0.999205, 0.999951)},
	"DEF-shin.L": {"rot": Quaternion(0.910545, -0.088265, 0.253341, 0.314541), "pos": Vector3(0.000003, 0.230042, -0.000005), "scale": Vector3(1.089432, 0.823663, 1.116436)},
	"DEF-shin.L.001": {"rot": Quaternion(0.000000, 0.168023, -0.000000, 0.985783), "pos": Vector3(-0.000000, 0.238056, -0.000002), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-shin.R": {"rot": Quaternion(0.849195, 0.174716, -0.411008, 0.281805), "pos": Vector3(-0.000005, 0.230043, -0.000001), "scale": Vector3(1.068400, 0.861783, 1.087111)},
	"DEF-shin.R.001": {"rot": Quaternion(0.000000, -0.217085, 0.000000, 0.976153), "pos": Vector3(0.000001, 0.238055, -0.000000), "scale": Vector3(0.999999, 1.000001, 0.999999)},
	"DEF-shoulder.L": {"rot": Quaternion(-0.420783, -0.421002, -0.568053, 0.568344), "pos": Vector3(0.031075, 0.116372, 0.003112), "scale": Vector3(0.999800, 0.999732, 1.000468)},
	"DEF-shoulder.R": {"rot": Quaternion(-0.421002, 0.420783, 0.568344, 0.568053), "pos": Vector3(-0.031203, 0.116342, 0.003105), "scale": Vector3(0.999800, 0.999732, 1.000468)},
	"DEF-spine": {"rot": Quaternion(0.740155, -0.670304, 0.051508, -0.014488), "pos": Vector3(0.007964, -0.011320, 0.372027), "scale": Vector3(1.086875, 1.073832, 1.073832)},
	"DEF-spine.001": {"rot": Quaternion(-0.289051, -0.001312, -0.005122, 0.957299), "pos": Vector3(0.000000, 0.148366, 0.000001), "scale": Vector3(1.085055, 0.849369, 1.085055)},
	"DEF-spine.002": {"rot": Quaternion(-0.234918, -0.003959, 0.006473, 0.971986), "pos": Vector3(-0.000000, 0.140026, -0.000003), "scale": Vector3(0.856738, 1.097678, 0.916700)},
	"DEF-spine.003": {"rot": Quaternion(-0.078265, 0.000743, -0.001150, 0.996932), "pos": Vector3(-0.000000, 0.115107, 0.000001), "scale": Vector3(0.990072, 0.959137, 0.993836)},
	"DEF-spine.004": {"rot": Quaternion(0.223806, -0.001176, 0.000497, 0.974633), "pos": Vector3(0.000000, 0.106382, -0.000001), "scale": Vector3(0.999467, 1.000916, 0.999618)},
	"DEF-spine.005": {"rot": Quaternion(-0.030711, 0.000010, -0.000445, 0.999528), "pos": Vector3(0.000001, 0.067644, -0.000000), "scale": Vector3(0.999938, 1.000123, 0.999937)},
	"DEF-spine.006": {"rot": Quaternion(-0.032653, -0.001150, -0.000022, 0.999466), "pos": Vector3(-0.000001, 0.067497, -0.000001), "scale": Vector3(0.915334, 0.914441, 0.915329)},
	"DEF-teeth.B": {"rot": Quaternion(0.884117, 0.000000, 0.000000, 0.467266), "pos": Vector3(0.000001, 0.146238, -0.054980), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-teeth.T": {"rot": Quaternion(-0.721881, -0.000000, -0.000000, 0.692017), "pos": Vector3(0.000000, -0.039928, 0.202465), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-temple.L": {"rot": Quaternion(0.995016, -0.093222, 0.010779, -0.033721), "pos": Vector3(0.149499, 0.086285, 0.070850), "scale": Vector3(1.000001, 0.999999, 1.000001)},
	"DEF-temple.R": {"rot": Quaternion(0.995016, 0.093222, -0.010779, -0.033721), "pos": Vector3(-0.149500, 0.086285, 0.070849), "scale": Vector3(1.000001, 0.999999, 1.000000)},
	"DEF-thigh.L": {"rot": Quaternion(0.242643, 0.589333, -0.157162, 0.754394), "pos": Vector3(0.151687, 0.081696, 0.070788), "scale": Vector3(0.949902, 0.890702, 0.943121)},
	"DEF-thigh.L.001": {"rot": Quaternion(0.000000, -0.197120, 0.000000, 0.980379), "pos": Vector3(0.000000, 0.230023, 0.000001), "scale": Vector3(1.000001, 1.000000, 0.999999)},
	"DEF-thigh.R": {"rot": Quaternion(0.288889, -0.746685, 0.123911, 0.586217), "pos": Vector3(-0.127542, 0.067212, 0.016965), "scale": Vector3(0.944813, 0.900638, 0.937739)},
	"DEF-thigh.R.001": {"rot": Quaternion(0.000000, 0.293853, -0.000000, 0.955851), "pos": Vector3(0.000001, 0.230021, 0.000002), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-thumb.01.L": {"rot": Quaternion(-0.064850, 0.708030, 0.171975, 0.681845), "pos": Vector3(0.000174, -0.002334, 0.013870), "scale": Vector3(0.999999, 1.000000, 1.000000)},
	"DEF-thumb.01.R": {"rot": Quaternion(-0.064849, -0.708030, -0.171975, 0.681845), "pos": Vector3(-0.000173, -0.002334, 0.013870), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.041549, 0.012233, -0.027410, 0.998686), "pos": Vector3(0.000000, 0.084561, -0.000001), "scale": Vector3(1.000000, 1.000001, 1.000002)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.041548, -0.012233, 0.027410, 0.998686), "pos": Vector3(0.000000, 0.085151, -0.000001), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-thumb.03.L": {"rot": Quaternion(-0.098441, -0.015687, -0.022152, 0.994773), "pos": Vector3(-0.000000, 0.030633, 0.000001), "scale": Vector3(1.000000, 1.000003, 0.999999)},
	"DEF-thumb.03.R": {"rot": Quaternion(-0.098439, 0.015687, 0.022152, 0.994773), "pos": Vector3(0.000001, 0.030846, 0.000001), "scale": Vector3(1.000000, 0.999999, 1.000001)},
	"DEF-toe.L": {"rot": Quaternion(-0.008360, 0.904507, -0.425979, 0.018391), "pos": Vector3(0.000001, 0.126795, -0.000001), "scale": Vector3(1.021495, 0.996368, 0.984471)},
	"DEF-toe.R": {"rot": Quaternion(0.000181, 0.982506, -0.186229, 0.000074), "pos": Vector3(-0.000000, 0.126796, -0.000000), "scale": Vector3(0.999816, 1.000294, 0.999891)},
	"DEF-tongue": {"rot": Quaternion(0.928353, 0.000000, 0.000000, 0.371700), "pos": Vector3(0.000001, 0.134071, -0.046123), "scale": Vector3(0.999999, 1.000001, 1.000000)},
	"DEF-tongue.001": {"rot": Quaternion(-0.179218, -0.000000, -0.000000, 0.983809), "pos": Vector3(0.000000, 0.025104, -0.000001), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-tongue.002": {"rot": Quaternion(-0.355452, 0.000000, -0.000000, 0.934695), "pos": Vector3(-0.000001, 0.033328, -0.000000), "scale": Vector3(0.999996, 1.000006, 0.999997)},
	"DEF-upper_arm.L": {"rot": Quaternion(0.138488, 0.468845, -0.515887, 0.703467), "pos": Vector3(-0.000879, 0.115610, -0.031380), "scale": Vector3(1.114507, 0.805024, 1.114573)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(0.000000, -0.003264, 0.000000, 0.999995), "pos": Vector3(-0.000000, 0.115660, -0.000000), "scale": Vector3(1.000004, 1.000001, 1.000002)},
	"DEF-upper_arm.R": {"rot": Quaternion(-0.050885, -0.548812, 0.437007, 0.710803), "pos": Vector3(0.000872, 0.115611, -0.031377), "scale": Vector3(1.121910, 0.794531, 1.121842)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(0.000000, -0.007530, -0.000000, 0.999972), "pos": Vector3(-0.000001, 0.115697, 0.000000), "scale": Vector3(1.000005, 0.999998, 1.000004)},
	"breast.L.002": {"rot": Quaternion(0.151275, 0.122594, 0.013618, 0.980766), "pos": Vector3(-0.000000, 0.110090, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.L.004": {"rot": Quaternion(-0.112942, -0.002858, 0.232457, 0.966023), "pos": Vector3(0.000000, 0.185913, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.R.002": {"rot": Quaternion(0.151275, -0.122593, -0.013617, 0.980766), "pos": Vector3(-0.000000, 0.110089, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.R.004": {"rot": Quaternion(-0.112942, 0.002858, -0.232457, 0.966023), "pos": Vector3(0.000000, 0.185912, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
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
