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
## Camera do par (Menu V2): olho e alvo em coordenadas Godot, medidos a
## partir da Dolly_Camera do .blend (direcao do render) e dos limites do
## par no palco (Hibana + masculino no quadro, com margem).
const CAMERA_EYE := Vector3(1.485, 1.148, 1.375)
const CAMERA_LOOK := Vector3(-0.071, 0.333, 0.162)


func camera_eye() -> Vector3:
	return CAMERA_EYE


func camera_look() -> Vector3:
	return CAMERA_LOOK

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
## BASE_POSE re-derivada do rig certo rig.001/kat.002 (927 bones, casa com o GLB); o dump antigo era do rig.002/kat.001 (924) e errava o shin_r em ~43 deg (diagnostico shin_r 2026-12-09).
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
	"DEF-ass.L": {"rot": Quaternion(0.949697, 0.125462, -0.277561, -0.072767), "pos": Vector3(0.115179, 0.067952, 0.019475), "scale": Vector3(1.189191, 0.878836, 1.135476)},
	"DEF-ass.R": {"rot": Quaternion(0.883325, -0.214750, 0.416607, 0.007684), "pos": Vector3(-0.116282, 0.068560, 0.019118), "scale": Vector3(1.018899, 0.941796, 1.282424)},
	"DEF-breast.L": {"rot": Quaternion(-0.001586, 0.230671, 0.972951, -0.012476), "pos": Vector3(0.091932, 0.115005, -0.041993), "scale": Vector3(0.964010, 0.914951, 0.951554)},
	"DEF-breast.R": {"rot": Quaternion(0.024405, 0.240538, 0.970314, 0.006004), "pos": Vector3(-0.092543, 0.114016, -0.042913), "scale": Vector3(0.963817, 0.915922, 0.950781)},
	"DEF-brow.B.L": {"rot": Quaternion(0.041212, 0.563888, 0.506381, 0.651084), "pos": Vector3(0.123332, 0.069158, 0.144624), "scale": Vector3(0.999991, 1.000017, 0.999992)},
	"DEF-brow.B.L.001": {"rot": Quaternion(-0.229548, 0.003131, 0.013937, 0.973192), "pos": Vector3(-0.000000, 0.034677, -0.000001), "scale": Vector3(1.000010, 0.999986, 1.000004)},
	"DEF-brow.B.L.002": {"rot": Quaternion(-0.258749, 0.007959, 0.051260, 0.964551), "pos": Vector3(0.000000, 0.035312, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.L.003": {"rot": Quaternion(-0.197365, 0.004239, 0.070551, 0.977779), "pos": Vector3(0.000000, 0.020230, 0.000000), "scale": Vector3(0.999993, 1.000014, 0.999993)},
	"DEF-brow.B.L.004": {"rot": Quaternion(-0.432921, 0.111876, 0.894434, 0.007150), "pos": Vector3(0.032512, 0.073463, 0.181928), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-brow.B.R": {"rot": Quaternion(0.041212, -0.563888, -0.506381, 0.651084), "pos": Vector3(-0.123333, 0.069157, 0.144624), "scale": Vector3(0.999993, 1.000014, 0.999993)},
	"DEF-brow.B.R.001": {"rot": Quaternion(-0.229550, -0.003131, -0.013936, 0.973192), "pos": Vector3(0.000000, 0.034678, 0.000000), "scale": Vector3(1.000009, 0.999987, 1.000004)},
	"DEF-brow.B.R.002": {"rot": Quaternion(-0.258745, -0.007960, -0.051262, 0.964552), "pos": Vector3(-0.000000, 0.035312, -0.000001), "scale": Vector3(1.000001, 0.999997, 1.000002)},
	"DEF-brow.B.R.003": {"rot": Quaternion(-0.197363, -0.004238, -0.070548, 0.977780), "pos": Vector3(0.000000, 0.020230, 0.000001), "scale": Vector3(0.999990, 1.000019, 0.999992)},
	"DEF-brow.B.R.004": {"rot": Quaternion(0.432922, 0.111877, 0.894433, -0.007150), "pos": Vector3(-0.032513, 0.073462, 0.181928), "scale": Vector3(0.999999, 1.000000, 0.999999)},
	"DEF-brow.T.L": {"rot": Quaternion(-0.051945, -0.390876, -0.016592, 0.918826), "pos": Vector3(0.126826, 0.033004, 0.129647), "scale": Vector3(1.000001, 0.999997, 1.000001)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.646072, -0.312789, 0.189591, 0.669933), "pos": Vector3(0.131749, 0.101829, 0.123936), "scale": Vector3(0.999999, 1.000002, 0.999999)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.220141, -0.002709, 0.256122, 0.941240), "pos": Vector3(0.000001, 0.087774, -0.000000), "scale": Vector3(1.000001, 0.999998, 1.000000)},
	"DEF-brow.T.L.003": {"rot": Quaternion(0.791850, -0.218505, 0.554801, 0.132008), "pos": Vector3(0.030208, 0.097742, 0.200899), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-brow.T.R": {"rot": Quaternion(-0.051945, 0.390876, 0.016592, 0.918827), "pos": Vector3(-0.126828, 0.033004, 0.129647), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-brow.T.R.001": {"rot": Quaternion(0.646072, 0.312789, -0.189591, 0.669933), "pos": Vector3(-0.131750, 0.101829, 0.123936), "scale": Vector3(1.000000, 1.000001, 0.999999)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.220141, 0.002709, -0.256121, 0.941240), "pos": Vector3(-0.000001, 0.087774, -0.000000), "scale": Vector3(0.999999, 1.000003, 0.999999)},
	"DEF-brow.T.R.003": {"rot": Quaternion(0.791850, 0.218505, -0.554800, 0.132009), "pos": Vector3(-0.030208, 0.097742, 0.200899), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-cheek.B.L": {"rot": Quaternion(-0.564690, -0.295365, -0.342805, 0.690195), "pos": Vector3(0.033814, -0.059401, 0.194184), "scale": Vector3(0.999999, 1.000001, 1.000000)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.652891, 0.000207, 0.079146, 0.753305), "pos": Vector3(-0.000000, 0.113510, -0.000000), "scale": Vector3(0.999999, 1.000003, 0.999998)},
	"DEF-cheek.B.R": {"rot": Quaternion(-0.564691, 0.295365, 0.342805, 0.690195), "pos": Vector3(-0.033816, -0.059401, 0.194184), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.652891, -0.000207, -0.079146, 0.753305), "pos": Vector3(-0.000000, 0.113510, -0.000000), "scale": Vector3(0.999999, 1.000001, 0.999999)},
	"DEF-cheek.T.L": {"rot": Quaternion(0.809959, -0.361994, -0.417362, 0.196815), "pos": Vector3(0.126826, 0.033004, 0.129647), "scale": Vector3(0.999999, 1.000001, 1.000000)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.367915, 0.008668, 0.499025, 0.784562), "pos": Vector3(0.000000, 0.074058, -0.000001), "scale": Vector3(1.000000, 0.999999, 1.000001)},
	"DEF-cheek.T.R": {"rot": Quaternion(0.809959, 0.361994, 0.417362, 0.196815), "pos": Vector3(-0.126828, 0.033004, 0.129647), "scale": Vector3(1.000001, 0.999998, 1.000000)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.367915, -0.008668, -0.499026, 0.784561), "pos": Vector3(0.000001, 0.074057, -0.000000), "scale": Vector3(1.000001, 0.999997, 1.000000)},
	"DEF-chin": {"rot": Quaternion(-0.680292, 0.000000, -0.000000, 0.732941), "pos": Vector3(-0.000000, 0.178153, 0.000000), "scale": Vector3(0.999993, 1.000014, 0.999993)},
	"DEF-chin.001": {"rot": Quaternion(-0.531575, 0.000000, 0.000000, 0.847011), "pos": Vector3(0.000000, 0.022958, 0.000000), "scale": Vector3(1.000010, 0.999998, 0.999992)},
	"DEF-chin.L": {"rot": Quaternion(-0.487964, 0.002500, 0.271544, 0.829547), "pos": Vector3(-0.000001, 0.088358, -0.000001), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-chin.R": {"rot": Quaternion(-0.487965, -0.002500, -0.271545, 0.829547), "pos": Vector3(-0.000000, 0.088359, -0.000001), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-ear.L": {"rot": Quaternion(-0.008924, -0.100294, -0.076266, 0.991990), "pos": Vector3(0.136241, -0.013793, 0.054824), "scale": Vector3(0.999999, 1.000000, 1.000000)},
	"DEF-ear.L.001": {"rot": Quaternion(-0.404866, -0.002722, -0.173841, 0.897694), "pos": Vector3(0.000001, 0.045570, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L.002": {"rot": Quaternion(0.873736, 0.008434, 0.371872, -0.313408), "pos": Vector3(0.009500, 0.064059, -0.021940), "scale": Vector3(1.000001, 0.999997, 1.000001)},
	"DEF-ear.L.003": {"rot": Quaternion(-0.535833, 0.003537, -0.193023, 0.821957), "pos": Vector3(-0.000000, 0.041812, 0.000001), "scale": Vector3(0.999998, 1.000001, 1.000001)},
	"DEF-ear.L.004": {"rot": Quaternion(0.660273, 0.002945, 0.261801, 0.703911), "pos": Vector3(0.010693, 0.000265, -0.027301), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R": {"rot": Quaternion(-0.008924, 0.100293, 0.076266, 0.991991), "pos": Vector3(-0.136242, -0.013793, 0.054824), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R.001": {"rot": Quaternion(-0.404867, 0.002722, 0.173841, 0.897694), "pos": Vector3(0.000000, 0.045570, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R.002": {"rot": Quaternion(0.873736, -0.008433, -0.371871, -0.313411), "pos": Vector3(-0.009500, 0.064059, -0.021941), "scale": Vector3(1.000003, 0.999995, 1.000003)},
	"DEF-ear.R.003": {"rot": Quaternion(-0.535835, -0.003536, 0.193027, 0.821955), "pos": Vector3(0.000001, 0.041812, -0.000000), "scale": Vector3(0.999993, 1.000008, 0.999998)},
	"DEF-ear.R.004": {"rot": Quaternion(0.660273, -0.002945, -0.261801, 0.703912), "pos": Vector3(-0.010692, 0.000265, -0.027302), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye.L": {"rot": Quaternion(0.037433, 0.725519, 0.687098, 0.010859), "pos": Vector3(0.058234, 0.039425, 0.127799), "scale": Vector3(1.031514, 1.031513, 1.031514)},
	"DEF-eye.R": {"rot": Quaternion(-0.037434, 0.725519, 0.687098, -0.010859), "pos": Vector3(-0.058235, 0.039425, 0.127799), "scale": Vector3(1.031514, 1.031514, 1.031513)},
	"DEF-eye_iris.L": {"rot": Quaternion(0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, 0.035797, -0.000000), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-eye_iris.R": {"rot": Quaternion(0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000001, 0.035797, -0.000001), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-eye_master.L": {"rot": Quaternion(-0.006826, 0.000001, -0.022324, 0.999727), "pos": Vector3(0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_master.R": {"rot": Quaternion(-0.006826, -0.000001, 0.022324, 0.999727), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.127674, -0.012001, -0.044623, 0.990739), "pos": Vector3(-0.000000, 0.067723, -0.000000), "scale": Vector3(1.000001, 0.999999, 1.000005)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.127675, 0.012001, 0.044622, 0.990739), "pos": Vector3(-0.000000, 0.067724, -0.000001), "scale": Vector3(0.993088, 0.993088, 0.993093)},
	"DEF-f_index.02.L": {"rot": Quaternion(-0.096936, 0.004239, -0.014452, 0.995177), "pos": Vector3(0.000001, 0.050266, 0.000000), "scale": Vector3(1.000034, 1.000634, 0.999335)},
	"DEF-f_index.02.R": {"rot": Quaternion(-0.096937, -0.004239, 0.014454, 0.995177), "pos": Vector3(0.000000, 0.050616, 0.000001), "scale": Vector3(1.000033, 1.000632, 0.999336)},
	"DEF-f_index.03.L": {"rot": Quaternion(0.023879, 0.007650, 0.008671, 0.999648), "pos": Vector3(-0.000000, 0.027778, -0.000000), "scale": Vector3(0.999971, 1.000041, 0.999986)},
	"DEF-f_index.03.R": {"rot": Quaternion(0.023880, -0.007650, -0.008672, 0.999648), "pos": Vector3(-0.000001, 0.027972, -0.000001), "scale": Vector3(0.999971, 1.000041, 0.999986)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.063271, -0.070814, 0.056861, 0.993856), "pos": Vector3(0.000001, 0.072375, 0.000000), "scale": Vector3(1.000001, 0.999999, 1.000001)},
	"DEF-f_middle.01.R": {"rot": Quaternion(0.063272, 0.070814, -0.056862, 0.993856), "pos": Vector3(-0.000000, 0.072375, 0.000001), "scale": Vector3(0.993087, 0.993088, 0.993089)},
	"DEF-f_middle.02.L": {"rot": Quaternion(-0.079889, 0.030417, -0.021878, 0.996099), "pos": Vector3(0.000000, 0.059842, -0.000001), "scale": Vector3(0.999937, 1.000296, 0.999773)},
	"DEF-f_middle.02.R": {"rot": Quaternion(-0.079891, -0.030417, 0.021880, 0.996099), "pos": Vector3(-0.000000, 0.060258, -0.000000), "scale": Vector3(0.999938, 1.000291, 0.999772)},
	"DEF-f_middle.03.L": {"rot": Quaternion(0.014137, -0.027014, 0.004431, 0.999525), "pos": Vector3(-0.000001, 0.025073, -0.000001), "scale": Vector3(1.000008, 0.999945, 1.000046)},
	"DEF-f_middle.03.R": {"rot": Quaternion(0.014139, 0.027014, -0.004432, 0.999525), "pos": Vector3(0.000001, 0.025249, -0.000001), "scale": Vector3(1.000007, 0.999948, 1.000046)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(0.031799, -0.063850, 0.147006, 0.986560), "pos": Vector3(-0.000000, 0.070883, 0.000000), "scale": Vector3(1.000007, 0.999999, 1.000001)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(0.031800, 0.063850, -0.147007, 0.986560), "pos": Vector3(0.000000, 0.070884, -0.000000), "scale": Vector3(0.993094, 0.993088, 0.993087)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(-0.088955, -0.038880, 0.043306, 0.994334), "pos": Vector3(0.000001, 0.044291, -0.000000), "scale": Vector3(1.000324, 0.999821, 0.999863)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(-0.088956, 0.038879, -0.043306, 0.994334), "pos": Vector3(0.000001, 0.044599, -0.000000), "scale": Vector3(1.000323, 0.999812, 0.999862)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(0.005433, -0.034085, 0.015011, 0.999291), "pos": Vector3(-0.000000, 0.019642, -0.000000), "scale": Vector3(1.000184, 0.999783, 1.000033)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(0.005430, 0.034086, -0.015008, 0.999291), "pos": Vector3(-0.000000, 0.019780, -0.000001), "scale": Vector3(1.000185, 0.999785, 1.000034)},
	"DEF-f_ring.01.L": {"rot": Quaternion(0.040751, -0.007550, 0.118024, 0.992145), "pos": Vector3(0.000000, 0.072201, -0.000001), "scale": Vector3(1.000004, 1.000000, 1.000001)},
	"DEF-f_ring.01.R": {"rot": Quaternion(0.040750, 0.007550, -0.118024, 0.992146), "pos": Vector3(0.000000, 0.072200, 0.000000), "scale": Vector3(0.993092, 0.993087, 0.993088)},
	"DEF-f_ring.02.L": {"rot": Quaternion(-0.089107, -0.001784, 0.006569, 0.995999), "pos": Vector3(-0.000001, 0.060172, -0.000000), "scale": Vector3(1.000042, 1.000055, 0.999907)},
	"DEF-f_ring.02.R": {"rot": Quaternion(-0.089104, 0.001784, -0.006572, 0.995999), "pos": Vector3(0.000000, 0.060592, -0.000001), "scale": Vector3(1.000040, 1.000055, 0.999908)},
	"DEF-f_ring.03.L": {"rot": Quaternion(0.015290, -0.063911, 0.005858, 0.997821), "pos": Vector3(0.000001, 0.023726, -0.000001), "scale": Vector3(1.000100, 0.999915, 0.999986)},
	"DEF-f_ring.03.R": {"rot": Quaternion(0.015286, 0.063911, -0.005854, 0.997821), "pos": Vector3(-0.000001, 0.023892, 0.000001), "scale": Vector3(1.000100, 0.999914, 0.999985)},
	"DEF-foot.L": {"rot": Quaternion(-0.306437, 0.204620, 0.033399, 0.929038), "pos": Vector3(-0.000001, 0.238055, -0.000002), "scale": Vector3(1.068208, 1.009393, 1.039174)},
	"DEF-foot.R": {"rot": Quaternion(-0.307644, -0.205186, -0.051779, 0.927671), "pos": Vector3(0.000001, 0.238057, -0.000002), "scale": Vector3(1.067695, 1.010644, 1.038223)},
	"DEF-forearm.L": {"rot": Quaternion(0.704625, 0.028254, -0.025293, 0.708565), "pos": Vector3(-0.000000, 0.115674, -0.000025), "scale": Vector3(0.920227, 1.399946, 0.776232)},
	"DEF-forearm.L.001": {"rot": Quaternion(-0.000001, 0.209915, 0.000000, 0.977720), "pos": Vector3(0.000028, 0.091738, 0.000021), "scale": Vector3(1.035132, 1.000001, 1.035132)},
	"DEF-forearm.R": {"rot": Quaternion(0.687805, -0.034218, 0.029621, 0.724483), "pos": Vector3(-0.000000, 0.115711, -0.000023), "scale": Vector3(0.922399, 1.402573, 0.773081)},
	"DEF-forearm.R.001": {"rot": Quaternion(-0.000000, -0.216831, -0.000000, 0.976209), "pos": Vector3(-0.000028, 0.091775, 0.000022), "scale": Vector3(1.035132, 1.000001, 1.035132)},
	"DEF-forehead.L": {"rot": Quaternion(0.705476, -0.012410, 0.705351, 0.068032), "pos": Vector3(0.035283, 0.142045, 0.197388), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.768541, -0.013484, 0.621030, 0.153246), "pos": Vector3(0.081553, 0.144210, 0.181655), "scale": Vector3(1.000002, 0.999995, 1.000002)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.937078, -0.048550, 0.345072, 0.021279), "pos": Vector3(0.135651, 0.138548, 0.123702), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-forehead.R": {"rot": Quaternion(0.705480, 0.012410, -0.705348, 0.068031), "pos": Vector3(-0.035284, 0.142045, 0.197389), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-forehead.R.001": {"rot": Quaternion(0.768542, 0.013486, -0.621030, 0.153245), "pos": Vector3(-0.081553, 0.144210, 0.181655), "scale": Vector3(1.000006, 0.999987, 1.000006)},
	"DEF-forehead.R.002": {"rot": Quaternion(0.937078, 0.048549, -0.345072, 0.021279), "pos": Vector3(-0.135653, 0.138548, 0.123701), "scale": Vector3(1.000001, 0.999996, 1.000001)},
	"DEF-hand.L": {"rot": Quaternion(-0.339961, 0.208918, 0.192552, 0.896495), "pos": Vector3(0.000036, 0.091757, -0.000019), "scale": Vector3(1.141586, 0.999562, 0.995161)},
	"DEF-hand.R": {"rot": Quaternion(-0.343852, -0.215794, -0.201453, 0.891412), "pos": Vector3(-0.000036, 0.091792, -0.000019), "scale": Vector3(1.140613, 1.006080, 0.989740)},
	"DEF-jaw": {"rot": Quaternion(-0.410706, 0.000001, -0.000000, 0.911768), "pos": Vector3(-0.000000, 0.135588, 0.048109), "scale": Vector3(0.999999, 1.000001, 0.999999)},
	"DEF-jaw.L": {"rot": Quaternion(0.290803, -0.046983, 0.162034, 0.941791), "pos": Vector3(0.135876, -0.000000, 0.000000), "scale": Vector3(0.999999, 1.000002, 0.999999)},
	"DEF-jaw.L.001": {"rot": Quaternion(-0.300643, 0.000699, 0.160882, 0.940069), "pos": Vector3(0.000000, 0.068087, 0.000001), "scale": Vector3(1.000000, 0.999998, 1.000000)},
	"DEF-jaw.R": {"rot": Quaternion(0.290803, 0.046983, -0.162034, 0.941791), "pos": Vector3(-0.135877, 0.000000, -0.000000), "scale": Vector3(0.999999, 1.000002, 1.000000)},
	"DEF-jaw.R.001": {"rot": Quaternion(-0.300643, -0.000700, -0.160883, 0.940069), "pos": Vector3(-0.000000, 0.068087, 0.000001), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-jaw_master": {"rot": Quaternion(0.949135, -0.000000, 0.000000, 0.314870), "pos": Vector3(0.000000, 0.014012, 0.065754), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.L": {"rot": Quaternion(0.220734, -0.550273, 0.629888, 0.501714), "pos": Vector3(0.020539, 0.039366, -0.007628), "scale": Vector3(1.002824, 0.994378, 1.002824)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.106470, -0.017675, -0.126541, 0.986073), "pos": Vector3(0.000000, 0.009839, 0.000000), "scale": Vector3(0.998402, 1.003402, 0.998216)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.244450, -0.026648, -0.147486, 0.958009), "pos": Vector3(-0.000001, 0.012902, -0.000001), "scale": Vector3(0.999825, 1.000099, 1.000078)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.020706, -0.013523, -0.329207, 0.943934), "pos": Vector3(0.000000, 0.014824, -0.000000), "scale": Vector3(1.003691, 0.993030, 1.003317)},
	"DEF-lid.B.R": {"rot": Quaternion(0.220739, 0.550272, -0.629882, 0.501721), "pos": Vector3(-0.020541, 0.039365, -0.007628), "scale": Vector3(1.002800, 0.994424, 1.002799)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.106465, 0.017677, 0.126522, 0.986076), "pos": Vector3(-0.000000, 0.009840, -0.000000), "scale": Vector3(0.998434, 1.003339, 0.998249)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.244460, 0.026647, 0.147498, 0.958005), "pos": Vector3(-0.000000, 0.012903, 0.000000), "scale": Vector3(0.999808, 1.000128, 1.000067)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.020702, 0.013522, 0.329203, 0.943935), "pos": Vector3(0.000001, 0.014823, -0.000000), "scale": Vector3(1.003709, 0.992984, 1.003343)},
	"DEF-lid.T.L": {"rot": Quaternion(0.588386, 0.385268, -0.005204, 0.710875), "pos": Vector3(-0.021244, 0.033980, -0.001138), "scale": Vector3(0.997504, 1.005013, 0.997503)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.143928, 0.034532, -0.358043, 0.921899), "pos": Vector3(-0.000000, 0.011556, 0.000001), "scale": Vector3(0.998650, 1.000202, 1.001180)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.169971, 0.034422, -0.203211, 0.963655), "pos": Vector3(0.000000, 0.016797, -0.000001), "scale": Vector3(0.999985, 0.999972, 1.000044)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.246272, 0.000274, -0.317576, 0.915694), "pos": Vector3(-0.000000, 0.011414, 0.000000), "scale": Vector3(0.996514, 1.006846, 0.996678)},
	"DEF-lid.T.R": {"rot": Quaternion(0.588387, -0.385264, 0.005199, 0.710876), "pos": Vector3(0.021242, 0.033980, -0.001138), "scale": Vector3(0.997497, 1.005026, 0.997496)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.143930, -0.034532, 0.358044, 0.921898), "pos": Vector3(0.000001, 0.011554, 0.000000), "scale": Vector3(0.998650, 1.000196, 1.001187)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.169963, -0.034426, 0.203226, 0.963653), "pos": Vector3(-0.000000, 0.016797, 0.000000), "scale": Vector3(0.999984, 0.999978, 1.000041)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.246279, -0.000268, 0.317559, 0.915698), "pos": Vector3(0.000001, 0.011413, -0.000001), "scale": Vector3(0.996511, 1.006849, 0.996675)},
	"DEF-lip.B.L": {"rot": Quaternion(-0.479733, -0.440972, -0.415604, 0.634565), "pos": Vector3(-0.000000, -0.071062, 0.208979), "scale": Vector3(1.000004, 0.999992, 1.000004)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.085823, 0.029626, 0.159597, 0.982998), "pos": Vector3(-0.000000, 0.018578, -0.000000), "scale": Vector3(0.999991, 1.000018, 0.999990)},
	"DEF-lip.B.R": {"rot": Quaternion(-0.479737, 0.440970, 0.415611, 0.634559), "pos": Vector3(-0.000000, -0.071062, 0.208979), "scale": Vector3(1.000002, 0.999997, 1.000002)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.085843, -0.029629, -0.159608, 0.982995), "pos": Vector3(-0.000000, 0.018579, -0.000001), "scale": Vector3(0.999993, 1.000015, 0.999993)},
	"DEF-lip.T.L": {"rot": Quaternion(-0.635543, -0.380136, -0.407541, 0.534315), "pos": Vector3(-0.000000, -0.052667, 0.216828), "scale": Vector3(0.999993, 1.000014, 0.999993)},
	"DEF-lip.T.L.001": {"rot": Quaternion(0.000435, -0.081715, 0.194730, 0.977447), "pos": Vector3(0.000000, 0.019884, -0.000000), "scale": Vector3(1.000010, 0.999976, 1.000013)},
	"DEF-lip.T.R": {"rot": Quaternion(-0.635542, 0.380136, 0.407541, 0.534315), "pos": Vector3(-0.000000, -0.052667, 0.216828), "scale": Vector3(1.000001, 0.999998, 1.000001)},
	"DEF-lip.T.R.001": {"rot": Quaternion(0.000438, 0.081715, -0.194731, 0.977447), "pos": Vector3(-0.000001, 0.019885, -0.000000), "scale": Vector3(0.999999, 1.000002, 0.999999)},
	"DEF-nose": {"rot": Quaternion(0.975813, -0.000000, 0.000000, 0.218608), "pos": Vector3(-0.000000, 0.044404, 0.198851), "scale": Vector3(1.000006, 0.999987, 1.000006)},
	"DEF-nose.001": {"rot": Quaternion(-0.143633, 0.000000, -0.000000, 0.989631), "pos": Vector3(-0.000000, 0.028350, 0.000001), "scale": Vector3(0.999992, 1.000016, 0.999993)},
	"DEF-nose.002": {"rot": Quaternion(0.969703, -0.000001, 0.000000, -0.244285), "pos": Vector3(-0.000001, -0.009574, 0.236258), "scale": Vector3(1.000000, 1.000001, 0.999999)},
	"DEF-nose.003": {"rot": Quaternion(0.257620, 0.000000, -0.000001, 0.966246), "pos": Vector3(0.000000, 0.019785, 0.000000), "scale": Vector3(0.999998, 1.000003, 0.999998)},
	"DEF-nose.004": {"rot": Quaternion(0.995800, -0.000000, 0.000000, 0.091558), "pos": Vector3(0.000000, -0.035138, 0.213786), "scale": Vector3(0.999989, 1.000022, 0.999988)},
	"DEF-nose.L": {"rot": Quaternion(-0.000048, -0.177226, 0.008006, 0.984138), "pos": Vector3(0.000000, 0.057657, -0.000001), "scale": Vector3(0.999999, 1.000002, 0.999999)},
	"DEF-nose.L.001": {"rot": Quaternion(-0.134787, 0.815497, 0.498708, 0.260936), "pos": Vector3(0.021421, -0.030377, 0.203104), "scale": Vector3(0.999999, 1.000002, 0.999999)},
	"DEF-nose.R": {"rot": Quaternion(-0.000048, 0.177226, -0.008006, 0.984138), "pos": Vector3(-0.000000, 0.057655, -0.000000), "scale": Vector3(1.000001, 0.999999, 1.000001)},
	"DEF-nose.R.001": {"rot": Quaternion(0.134787, 0.815497, 0.498708, -0.260935), "pos": Vector3(-0.021421, -0.030377, 0.203104), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-palm.01.L": {"rot": Quaternion(0.012483, 0.735519, 0.073816, 0.673355), "pos": Vector3(-0.002439, 0.022886, 0.013470), "scale": Vector3(0.999905, 1.000156, 0.999942)},
	"DEF-palm.01.R": {"rot": Quaternion(0.012483, -0.735519, -0.073816, 0.673355), "pos": Vector3(0.002439, 0.022886, 0.013470), "scale": Vector3(0.999905, 1.000155, 0.999942)},
	"DEF-palm.02.L": {"rot": Quaternion(-0.024841, 0.732909, -0.033177, 0.679063), "pos": Vector3(-0.005711, 0.026031, 0.000340), "scale": Vector3(0.999955, 1.000048, 0.999999)},
	"DEF-palm.02.R": {"rot": Quaternion(-0.024841, -0.732908, 0.033177, 0.679064), "pos": Vector3(0.005712, 0.026032, 0.000340), "scale": Vector3(0.999955, 1.000047, 0.999998)},
	"DEF-palm.03.L": {"rot": Quaternion(-0.060792, 0.686594, -0.109195, 0.716219), "pos": Vector3(-0.006321, 0.025513, -0.012240), "scale": Vector3(0.999604, 1.000429, 0.999972)},
	"DEF-palm.03.R": {"rot": Quaternion(-0.060792, -0.686594, 0.109196, 0.716219), "pos": Vector3(0.006322, 0.025514, -0.012240), "scale": Vector3(0.999604, 1.000429, 0.999973)},
	"DEF-palm.04.L": {"rot": Quaternion(-0.080095, 0.710839, -0.173816, 0.676816), "pos": Vector3(-0.005583, 0.023278, -0.024508), "scale": Vector3(0.999161, 1.000985, 0.999867)},
	"DEF-palm.04.R": {"rot": Quaternion(-0.080095, -0.710839, 0.173816, 0.676816), "pos": Vector3(0.005583, 0.023278, -0.024508), "scale": Vector3(0.999160, 1.000985, 0.999868)},
	"DEF-pelvis.L": {"rot": Quaternion(0.201100, 0.901563, 0.266767, -0.274916), "pos": Vector3(0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-pelvis.R": {"rot": Quaternion(-0.201099, 0.901563, 0.266767, 0.274916), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-shin.L": {"rot": Quaternion(0.554975, -0.208991, 0.118905, 0.796358), "pos": Vector3(0.000006, 0.230030, -0.000010), "scale": Vector3(1.159505, 1.057473, 0.964297)},
	"DEF-shin.L.001": {"rot": Quaternion(-0.000000, 0.204628, -0.000000, 0.978840), "pos": Vector3(-0.000001, 0.238057, -0.000001), "scale": Vector3(0.854426, 1.000000, 0.854426)},
	"DEF-shin.R": {"rot": Quaternion(0.584464, 0.176261, -0.105083, 0.785042), "pos": Vector3(-0.000006, 0.230030, -0.000011), "scale": Vector3(1.149280, 1.054813, 0.970716)},
	"DEF-shin.R.001": {"rot": Quaternion(0.000000, -0.205617, 0.000000, 0.978633), "pos": Vector3(0.000000, 0.238056, -0.000001), "scale": Vector3(0.854425, 1.000001, 0.854426)},
	"DEF-shoulder.L": {"rot": Quaternion(-0.424736, -0.424827, -0.565237, 0.565357), "pos": Vector3(0.031841, 0.111319, 0.001485), "scale": Vector3(1.017405, 1.022305, 0.962049)},
	"DEF-shoulder.R": {"rot": Quaternion(-0.424826, 0.424736, 0.565357, 0.565237), "pos": Vector3(-0.031842, 0.111292, 0.001493), "scale": Vector3(1.017404, 1.022305, 0.962048)},
	"DEF-spine": {"rot": Quaternion(0.273746, 0.306703, 0.701797, 0.581788), "pos": Vector3(-0.347852, 0.026647, 0.026452), "scale": Vector3(0.743274, 1.149806, 1.149807)},
	"DEF-spine.001": {"rot": Quaternion(-0.216312, -0.015225, -0.067667, 0.973858), "pos": Vector3(0.000006, 0.148374, -0.000003), "scale": Vector3(2.092471, 1.200707, 2.024976)},
	"DEF-spine.002": {"rot": Quaternion(-0.422185, -0.017743, -0.033812, 0.905705), "pos": Vector3(0.000002, 0.140013, -0.000005), "scale": Vector3(0.676632, 0.640252, 0.738901)},
	"DEF-spine.003": {"rot": Quaternion(0.529940, 0.010180, -0.005159, 0.847958), "pos": Vector3(0.000000, 0.115082, 0.000021), "scale": Vector3(0.953483, 0.936651, 0.902675)},
	"DEF-spine.004": {"rot": Quaternion(0.182386, 0.004159, -0.012476, 0.983139), "pos": Vector3(0.000001, 0.106382, -0.000002), "scale": Vector3(1.058994, 0.995767, 1.038359)},
	"DEF-spine.005": {"rot": Quaternion(-0.003952, 0.030216, 0.055697, 0.997983), "pos": Vector3(-0.000004, 0.067649, 0.000002), "scale": Vector3(1.147795, 1.127486, 1.147895)},
	"DEF-spine.006": {"rot": Quaternion(-0.011091, 0.035664, -0.033992, 0.998724), "pos": Vector3(0.000002, 0.067500, -0.000000), "scale": Vector3(0.992030, 1.002692, 0.991983)},
	"DEF-teeth.B": {"rot": Quaternion(0.884117, -0.000000, -0.000000, 0.467265), "pos": Vector3(-0.000000, 0.146239, -0.054981), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-teeth.T": {"rot": Quaternion(-0.721881, -0.000000, -0.000000, 0.692017), "pos": Vector3(-0.000000, -0.039928, 0.202465), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-temple.L": {"rot": Quaternion(0.995016, -0.093222, 0.010780, -0.033722), "pos": Vector3(0.149499, 0.086285, 0.070849), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-temple.R": {"rot": Quaternion(0.995016, 0.093222, -0.010779, -0.033721), "pos": Vector3(-0.149501, 0.086285, 0.070849), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thigh.L": {"rot": Quaternion(0.850443, 0.192761, -0.069737, 0.484486), "pos": Vector3(0.113053, 0.069563, 0.018031), "scale": Vector3(1.315914, 0.964301, 0.891249)},
	"DEF-thigh.L.001": {"rot": Quaternion(0.000000, -0.222898, 0.000000, 0.974842), "pos": Vector3(-0.000000, 0.230022, -0.000000), "scale": Vector3(0.798457, 0.999999, 0.798456)},
	"DEF-thigh.R": {"rot": Quaternion(0.778188, -0.355517, 0.150119, 0.495475), "pos": Vector3(-0.113042, 0.069559, 0.018034), "scale": Vector3(1.165850, 1.123899, 0.905275)},
	"DEF-thigh.R.001": {"rot": Quaternion(0.000000, 0.190307, -0.000000, 0.981725), "pos": Vector3(0.000000, 0.230022, 0.000000), "scale": Vector3(0.798457, 1.000001, 0.798457)},
	"DEF-thumb.01.L": {"rot": Quaternion(-0.064446, 0.708183, 0.170906, 0.681993), "pos": Vector3(0.000972, -0.001044, 0.013613), "scale": Vector3(1.000001, 1.000000, 1.000009)},
	"DEF-thumb.01.R": {"rot": Quaternion(-0.064446, -0.708183, -0.170906, 0.681993), "pos": Vector3(-0.000971, -0.001043, 0.013613), "scale": Vector3(0.993089, 0.993086, 0.993095)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.195797, 0.007834, -0.028817, 0.980190), "pos": Vector3(0.000000, 0.084568, 0.000001), "scale": Vector3(0.999891, 1.001202, 0.998916)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.195797, -0.007834, 0.028817, 0.980190), "pos": Vector3(-0.000000, 0.085157, 0.000001), "scale": Vector3(0.999890, 1.001202, 0.998917)},
	"DEF-thumb.03.L": {"rot": Quaternion(0.057635, -0.019001, -0.019288, 0.997971), "pos": Vector3(0.000000, 0.030639, -0.000001), "scale": Vector3(0.999960, 0.999251, 1.000794)},
	"DEF-thumb.03.R": {"rot": Quaternion(0.057635, 0.019001, 0.019288, 0.997971), "pos": Vector3(-0.000000, 0.030852, 0.000000), "scale": Vector3(0.999961, 0.999244, 1.000795)},
	"DEF-toe.L": {"rot": Quaternion(0.000055, 0.982430, -0.186633, 0.000040), "pos": Vector3(0.000001, 0.126797, -0.000000), "scale": Vector3(0.999484, 1.000824, 0.999693)},
	"DEF-toe.R": {"rot": Quaternion(-0.000088, 0.982433, -0.186618, 0.000067), "pos": Vector3(-0.000000, 0.126797, 0.000000), "scale": Vector3(0.999455, 1.000870, 0.999677)},
	"DEF-tongue": {"rot": Quaternion(0.928353, -0.000000, 0.000000, 0.371699), "pos": Vector3(-0.000000, 0.134071, -0.046122), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-tongue.001": {"rot": Quaternion(-0.179220, -0.000000, -0.000000, 0.983809), "pos": Vector3(0.000000, 0.025104, -0.000000), "scale": Vector3(1.000001, 1.000000, 1.000001)},
	"DEF-tongue.002": {"rot": Quaternion(-0.355451, 0.000000, -0.000000, 0.934695), "pos": Vector3(-0.000001, 0.033329, 0.000001), "scale": Vector3(0.999997, 1.000004, 0.999998)},
	"DEF-upper_arm.L": {"rot": Quaternion(-0.610127, 0.637767, 0.126433, 0.452784), "pos": Vector3(-0.000842, 0.115617, -0.031382), "scale": Vector3(1.006972, 1.188524, 1.008260)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(0.000001, 0.029701, -0.000000, 0.999559), "pos": Vector3(0.000000, 0.115660, 0.000001), "scale": Vector3(1.000004, 1.000002, 1.000002)},
	"DEF-upper_arm.R": {"rot": Quaternion(0.614270, 0.632806, 0.092008, -0.462346), "pos": Vector3(0.000844, 0.115619, -0.031381), "scale": Vector3(1.005532, 1.194185, 1.004922)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(0.000000, -0.035618, 0.000000, 0.999365), "pos": Vector3(-0.000001, 0.115697, 0.000002), "scale": Vector3(1.000005, 0.999999, 1.000003)},
	"breast.L.002": {"rot": Quaternion(0.151275, 0.122594, 0.013618, 0.980766), "pos": Vector3(-0.000001, 0.110090, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.L.004": {"rot": Quaternion(-0.112942, -0.002858, 0.232457, 0.966023), "pos": Vector3(0.000001, 0.185915, -0.000003), "scale": Vector3(0.831443, 0.831443, 0.831443)},
	"breast.R.002": {"rot": Quaternion(0.151275, -0.122594, -0.013617, 0.980766), "pos": Vector3(0.000000, 0.110091, -0.000000), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"breast.R.004": {"rot": Quaternion(-0.112942, 0.002858, -0.232457, 0.966023), "pos": Vector3(-0.000001, 0.185915, -0.000003), "scale": Vector3(0.831443, 0.831442, 0.831443)},
}


## Postura base (dicionario osso -> {"rot","pos"}) para o palco aplicar.
func base_pose() -> Dictionary:
	return BASE_POSE


## Parceiro masculino na pose (delta sobre o repouso do male.glb,
## medido no hibana_ride.blend, frame base 231): 177 ossos (171 DEF + 6 nao-DEF
## com peso de pele). O no do modelo fica na identidade — o
## deslocamento relativo a Hibana esta nos locais dos ossos.
const MALE_BASE_POSE := {
	"DEF-breast.L": {"rot": Quaternion(0.088172, 0.073131, 0.644924, 0.755613), "pos": Vector3(0.712014, -0.111985, -0.905269), "scale": Vector3(1.248272, 1.242867, 1.242864)},
	"DEF-breast.R": {"rot": Quaternion(0.098327, 0.073131, 0.643454, 0.755613), "pos": Vector3(0.570261, 0.083923, -0.913508), "scale": Vector3(1.248262, 1.242868, 1.242875)},
	"DEF-brow.B.L": {"rot": Quaternion(0.384606, 0.912273, 0.130243, 0.053596), "pos": Vector3(-0.522851, -0.821097, -0.232208), "scale": Vector3(1.118339, 1.118326, 1.118338)},
	"DEF-brow.B.L.001": {"rot": Quaternion(-0.251233, 0.004432, 0.019262, 0.967725), "pos": Vector3(-0.000001, 0.026927, 0.000000), "scale": Vector3(0.999997, 1.000002, 1.000000)},
	"DEF-brow.B.L.002": {"rot": Quaternion(-0.304000, 0.009497, 0.060814, 0.950682), "pos": Vector3(0.000000, 0.025907, 0.000000), "scale": Vector3(1.000002, 0.999990, 1.000008)},
	"DEF-brow.B.L.003": {"rot": Quaternion(-0.206725, 0.003954, 0.071039, 0.975809), "pos": Vector3(0.000000, 0.015337, 0.000000), "scale": Vector3(0.999998, 1.000002, 1.000001)},
	"DEF-brow.B.L.004": {"rot": Quaternion(0.372391, 0.252246, 0.892906, -0.020411), "pos": Vector3(-0.483163, -0.795620, -0.166595), "scale": Vector3(1.118336, 1.118332, 1.118336)},
	"DEF-brow.B.R": {"rot": Quaternion(-0.430756, 0.023106, -0.369069, 0.823227), "pos": Vector3(-0.502958, -0.758690, -0.032285), "scale": Vector3(1.118333, 1.118338, 1.118334)},
	"DEF-brow.B.R.001": {"rot": Quaternion(-0.251230, -0.004434, -0.019271, 0.967725), "pos": Vector3(0.000001, 0.026928, 0.000000), "scale": Vector3(1.000003, 0.999995, 1.000001)},
	"DEF-brow.B.R.002": {"rot": Quaternion(-0.304002, -0.009491, -0.060792, 0.950682), "pos": Vector3(0.000000, 0.025906, -0.000001), "scale": Vector3(1.000005, 0.999991, 1.000004)},
	"DEF-brow.B.R.003": {"rot": Quaternion(-0.206732, -0.003958, -0.071067, 0.975805), "pos": Vector3(0.000000, 0.015337, 0.000000), "scale": Vector3(0.999990, 1.000014, 0.999995)},
	"DEF-brow.B.R.004": {"rot": Quaternion(0.958564, 0.106013, 0.263395, 0.023235), "pos": Vector3(-0.477201, -0.776915, -0.106674), "scale": Vector3(1.118334, 1.118334, 1.118335)},
	"DEF-brow.T.L": {"rot": Quaternion(-0.211215, 0.413586, -0.036969, 0.884855), "pos": Vector3(-0.535691, -0.853408, -0.223981), "scale": Vector3(1.118335, 1.118333, 1.118336)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.480100, 0.231713, -0.402729, 0.744058), "pos": Vector3(-0.542669, -0.795435, -0.249798), "scale": Vector3(1.118335, 1.118334, 1.118335)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.230458, 0.001449, 0.250760, 0.940216), "pos": Vector3(0.000000, 0.068701, 0.000000), "scale": Vector3(1.000001, 0.999998, 1.000002)},
	"DEF-brow.T.L.003": {"rot": Quaternion(0.875619, -0.089461, -0.192877, 0.433690), "pos": Vector3(-0.465318, -0.780957, -0.170685), "scale": Vector3(1.118335, 1.118336, 1.118334)},
	"DEF-brow.T.R": {"rot": Quaternion(-0.067584, 0.942637, -0.065265, 0.320326), "pos": Vector3(-0.515234, -0.789232, -0.018393), "scale": Vector3(1.118335, 1.118334, 1.118335)},
	"DEF-brow.T.R.001": {"rot": Quaternion(-0.268579, -0.586568, 0.715037, -0.269306), "pos": Vector3(-0.520700, -0.726515, -0.029012), "scale": Vector3(1.118334, 1.118334, 1.118335)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.230460, -0.001449, -0.250759, 0.940216), "pos": Vector3(0.000000, 0.068700, 0.000000), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-brow.T.R.003": {"rot": Quaternion(-0.127032, -0.143929, 0.978986, 0.068807), "pos": Vector3(-0.459762, -0.763528, -0.114851), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-cheek.B.L": {"rot": Quaternion(-0.734999, 0.335815, 0.152942, 0.568870), "pos": Vector3(-0.471815, -0.907659, -0.132614), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.666127, 0.000000, 0.080985, 0.741428), "pos": Vector3(0.000000, 0.085694, -0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.B.R": {"rot": Quaternion(-0.175458, 0.790380, 0.544177, 0.219964), "pos": Vector3(-0.465877, -0.889032, -0.072939), "scale": Vector3(1.118334, 1.118335, 1.118334)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.666127, 0.000000, -0.080985, 0.741428), "pos": Vector3(0.000001, 0.085694, 0.000000), "scale": Vector3(1.000002, 0.999998, 1.000001)},
	"DEF-cheek.T.L": {"rot": Quaternion(-0.171778, 0.217995, 0.857867, -0.432476), "pos": Vector3(-0.535691, -0.853408, -0.223981), "scale": Vector3(1.118334, 1.118336, 1.118334)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.371602, 0.000001, 0.522112, 0.767666), "pos": Vector3(0.000001, 0.058252, 0.000000), "scale": Vector3(0.999999, 1.000001, 1.000000)},
	"DEF-cheek.T.R": {"rot": Quaternion(0.863651, 0.339411, -0.372648, 0.006426), "pos": Vector3(-0.515234, -0.789232, -0.018393), "scale": Vector3(1.118334, 1.118336, 1.118335)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.371601, -0.000001, -0.522111, 0.767667), "pos": Vector3(-0.000001, 0.058251, 0.000000), "scale": Vector3(0.999999, 1.000000, 1.000000)},
	"DEF-chin": {"rot": Quaternion(0.554219, 0.236357, 0.701009, -0.381527), "pos": Vector3(-0.485235, 0.739862, 0.644529), "scale": Vector3(1.118328, 1.118347, 1.118329)},
	"DEF-chin.001": {"rot": Quaternion(-0.505829, -0.000001, -0.000001, 0.862634), "pos": Vector3(0.000000, 0.018715, 0.000000), "scale": Vector3(1.000014, 0.999984, 1.000001)},
	"DEF-chin.L": {"rot": Quaternion(-0.526525, -0.000001, 0.288905, 0.799566), "pos": Vector3(-0.000001, 0.069995, 0.000000), "scale": Vector3(0.999998, 1.000002, 0.999999)},
	"DEF-chin.R": {"rot": Quaternion(-0.526525, 0.000000, -0.288905, 0.799566), "pos": Vector3(0.000001, 0.069995, 0.000000), "scale": Vector3(0.999999, 1.000001, 0.999998)},
	"DEF-ear.L": {"rot": Quaternion(-0.244754, 0.705127, -0.071627, 0.661635), "pos": Vector3(-0.604187, -0.984533, -0.101037), "scale": Vector3(1.118334, 1.118335, 1.118335)},
	"DEF-ear.L.001": {"rot": Quaternion(-0.603247, 0.623161, 0.108475, 0.485795), "pos": Vector3(-0.614603, -0.948346, -0.118711), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-ear.L.002": {"rot": Quaternion(0.917232, -0.182061, -0.352132, 0.039287), "pos": Vector3(-0.637499, -0.941705, -0.130755), "scale": Vector3(1.118336, 1.118331, 1.118336)},
	"DEF-ear.L.003": {"rot": Quaternion(-0.517758, 0.000000, -0.192016, 0.833701), "pos": Vector3(0.000000, 0.033812, 0.000000), "scale": Vector3(0.999999, 1.000001, 1.000001)},
	"DEF-ear.L.004": {"rot": Quaternion(0.443235, 0.519928, -0.348253, 0.641823), "pos": Vector3(-0.627487, -0.993889, -0.106345), "scale": Vector3(1.118333, 1.118337, 1.118333)},
	"DEF-ear.R": {"rot": Quaternion(0.007534, 0.740119, -0.120021, 0.661636), "pos": Vector3(-0.575450, -0.737673, -0.118449), "scale": Vector3(1.118334, 1.118335, 1.118335)},
	"DEF-ear.R.001": {"rot": Quaternion(-0.135696, 0.713547, 0.298960, 0.618919), "pos": Vector3(-0.568379, -0.697278, -0.125425), "scale": Vector3(1.118336, 1.118333, 1.118336)},
	"DEF-ear.R.002": {"rot": Quaternion(-0.302730, 0.328280, 0.859671, 0.248098), "pos": Vector3(-0.583435, -0.676327, -0.118515), "scale": Vector3(1.118336, 1.118334, 1.118335)},
	"DEF-ear.R.003": {"rot": Quaternion(-0.517759, 0.000001, 0.192018, 0.833699), "pos": Vector3(0.000000, 0.033812, 0.000000), "scale": Vector3(0.999997, 1.000003, 0.999998)},
	"DEF-ear.R.004": {"rot": Quaternion(-0.251135, -0.441104, 0.741446, -0.438881), "pos": Vector3(-0.597836, -0.731883, -0.107320), "scale": Vector3(1.118335, 1.118334, 1.118335)},
	"DEF-eye.L": {"rot": Quaternion(0.121660, -0.109632, 0.731723, 0.661635), "pos": Vector3(0.600875, -0.248750, -0.868231), "scale": Vector3(1.118335, 1.118335, 1.118334)},
	"DEF-eye.R": {"rot": Quaternion(0.122956, -0.108030, 0.731744, 0.661635), "pos": Vector3(0.485498, -0.129246, -0.829584), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-eye_iris.L": {"rot": Quaternion(-0.000001, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.043891, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_iris.R": {"rot": Quaternion(-0.000001, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000001, 0.043890, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_master.L": {"rot": Quaternion(0.122310, -0.088837, 0.734430, 0.661635), "pos": Vector3(0.602569, -0.268393, -0.861178), "scale": Vector3(1.118334, 1.118335, 1.118335)},
	"DEF-eye_master.R": {"rot": Quaternion(0.122311, -0.088837, 0.734429, 0.661635), "pos": Vector3(0.484566, -0.155001, -0.825707), "scale": Vector3(1.118335, 1.118335, 1.118334)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.125368, -0.026751, -0.042082, 0.990856), "pos": Vector3(-0.009335, 0.068558, -0.005017), "scale": Vector3(0.980682, 0.997409, 1.023013)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.115870, 0.022802, 0.043985, 0.992028), "pos": Vector3(0.002368, 0.067405, -0.012357), "scale": Vector3(0.979248, 0.974814, 1.045812)},
	"DEF-f_index.02.L": {"rot": Quaternion(-0.096766, 0.007142, -0.013527, 0.995190), "pos": Vector3(-0.004212, 0.048226, -0.000940), "scale": Vector3(1.002848, 1.003733, 0.993449)},
	"DEF-f_index.02.R": {"rot": Quaternion(-0.093190, -0.010029, 0.014222, 0.995496), "pos": Vector3(0.000039, 0.048252, -0.003680), "scale": Vector3(0.997340, 1.028077, 0.974106)},
	"DEF-f_index.03.L": {"rot": Quaternion(0.023809, 0.006773, 0.008508, 0.999657), "pos": Vector3(-0.002905, 0.026606, -0.000437), "scale": Vector3(0.992980, 1.001401, 1.005580)},
	"DEF-f_index.03.R": {"rot": Quaternion(0.021710, -0.005306, -0.009044, 0.999709), "pos": Vector3(0.000781, 0.026690, -0.001986), "scale": Vector3(0.994918, 0.994313, 1.010736)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.062576, -0.083273, 0.060853, 0.992697), "pos": Vector3(-0.010807, 0.067788, -0.001584), "scale": Vector3(1.015264, 1.001436, 0.984624)},
	"DEF-f_middle.01.R": {"rot": Quaternion(0.053486, 0.079223, -0.059102, 0.993665), "pos": Vector3(0.003141, 0.069176, -0.008842), "scale": Vector3(1.022700, 0.980643, 0.997666)},
	"DEF-f_middle.02.L": {"rot": Quaternion(-0.079886, 0.028119, -0.022654, 0.996150), "pos": Vector3(-0.005112, 0.057419, -0.000570), "scale": Vector3(0.994827, 0.996234, 1.008913)},
	"DEF-f_middle.02.R": {"rot": Quaternion(-0.078530, -0.028343, 0.022538, 0.996254), "pos": Vector3(0.000967, 0.057434, -0.004839), "scale": Vector3(0.985464, 1.023106, 0.991052)},
	"DEF-f_middle.03.L": {"rot": Quaternion(0.014165, -0.025633, 0.004734, 0.999560), "pos": Vector3(-0.002642, 0.024014, -0.000260), "scale": Vector3(1.009903, 1.001098, 0.988892)},
	"DEF-f_middle.03.R": {"rot": Quaternion(0.013128, 0.025564, -0.005219, 0.999573), "pos": Vector3(0.000938, 0.024075, -0.001883), "scale": Vector3(1.015085, 0.996624, 0.988117)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(0.033397, -0.074609, 0.152889, 0.984857), "pos": Vector3(-0.007723, 0.060504, 0.005790), "scale": Vector3(1.043475, 0.983132, 0.973513)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(0.023814, 0.072624, -0.150296, 0.985682), "pos": Vector3(0.002158, 0.065559, -0.000457), "scale": Vector3(1.040024, 0.970781, 0.989368)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(-0.089312, -0.042477, 0.040103, 0.994289), "pos": Vector3(-0.003295, 0.042509, 0.000277), "scale": Vector3(1.004059, 1.015058, 0.980781)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(-0.087132, 0.040207, -0.042488, 0.994478), "pos": Vector3(0.000413, 0.042549, -0.002908), "scale": Vector3(1.018406, 1.030844, 0.948922)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(0.005553, -0.034703, 0.015649, 0.999260), "pos": Vector3(-0.001931, 0.018812, 0.000147), "scale": Vector3(1.009302, 1.006122, 0.984407)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(0.002835, 0.037792, -0.015529, 0.999161), "pos": Vector3(0.000768, 0.018845, -0.001478), "scale": Vector3(1.017871, 1.001726, 0.980326)},
	"DEF-f_ring.01.L": {"rot": Quaternion(0.041466, -0.019680, 0.122675, 0.991385), "pos": Vector3(-0.009455, 0.063968, 0.003217), "scale": Vector3(1.021731, 0.995975, 0.983474)},
	"DEF-f_ring.01.R": {"rot": Quaternion(0.031949, 0.016575, -0.121141, 0.991983), "pos": Vector3(0.003308, 0.067446, -0.004264), "scale": Vector3(1.025483, 0.978538, 0.996876)},
	"DEF-f_ring.02.L": {"rot": Quaternion(-0.089123, -0.004013, 0.005006, 0.996000), "pos": Vector3(-0.005028, 0.057729, -0.000333), "scale": Vector3(0.999069, 1.006389, 0.994564)},
	"DEF-f_ring.02.R": {"rot": Quaternion(-0.087280, 0.002765, -0.005784, 0.996163), "pos": Vector3(0.000893, 0.057763, -0.004602), "scale": Vector3(1.000789, 1.029074, 0.969284)},
	"DEF-f_ring.03.L": {"rot": Quaternion(0.015170, -0.062673, 0.006874, 0.997895), "pos": Vector3(-0.002526, 0.022713, -0.000115), "scale": Vector3(1.025121, 1.002315, 0.971850)},
	"DEF-f_ring.03.R": {"rot": Quaternion(0.013635, 0.063745, -0.007016, 0.997848), "pos": Vector3(0.000983, 0.022766, -0.001831), "scale": Vector3(1.036036, 0.996945, 0.965870)},
	"DEF-foot.L": {"rot": Quaternion(-0.287575, 0.273734, 0.028100, 0.917377), "pos": Vector3(-0.004674, 0.268769, 0.007945), "scale": Vector3(0.870415, 1.218458, 1.041182)},
	"DEF-foot.R": {"rot": Quaternion(-0.300894, -0.214974, -0.038547, 0.928312), "pos": Vector3(0.004538, 0.268661, 0.011147), "scale": Vector3(0.869381, 1.181597, 1.075255)},
	"DEF-forearm.L": {"rot": Quaternion(0.434370, 0.042482, -0.007891, 0.899698), "pos": Vector3(-0.003850, 0.168949, -0.007506), "scale": Vector3(1.007267, 1.053173, 0.985585)},
	"DEF-forearm.L.001": {"rot": Quaternion(-0.000775, 0.097305, -0.000767, 0.995254), "pos": Vector3(-0.013987, 0.108935, -0.017381), "scale": Vector3(1.060684, 1.060684, 1.060684)},
	"DEF-forearm.R": {"rot": Quaternion(0.267416, -0.020086, -0.002217, 0.963369), "pos": Vector3(0.011923, 0.164437, -0.017539), "scale": Vector3(0.965840, 1.109132, 0.982151)},
	"DEF-forearm.R.001": {"rot": Quaternion(-0.005419, -0.127425, -0.005753, 0.991817), "pos": Vector3(0.018552, 0.108936, -0.016427), "scale": Vector3(1.168728, 1.025542, 1.088092)},
	"DEF-forehead.L": {"rot": Quaternion(0.985124, 0.046835, -0.056834, 0.155262), "pos": Vector3(-0.470571, -0.735670, -0.185052), "scale": Vector3(1.118334, 1.118335, 1.118335)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.962051, 0.087339, -0.172460, 0.192580), "pos": Vector3(-0.488183, -0.745342, -0.221809), "scale": Vector3(1.118330, 1.118343, 1.118331)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.876897, -0.055845, -0.458889, 0.131735), "pos": Vector3(-0.543435, -0.763447, -0.259213), "scale": Vector3(1.118336, 1.118333, 1.118335)},
	"DEF-forehead.R": {"rot": Quaternion(0.053034, 0.140257, 0.987591, -0.046685), "pos": Vector3(-0.464880, -0.717815, -0.127858), "scale": Vector3(1.118335, 1.118336, 1.118334)},
	"DEF-forehead.R.001": {"rot": Quaternion(-0.047012, 0.094119, 0.987668, -0.115947), "pos": Vector3(-0.475028, -0.704075, -0.089609), "scale": Vector3(1.118333, 1.118339, 1.118332)},
	"DEF-forehead.R.002": {"rot": Quaternion(-0.369730, 0.140218, 0.915781, -0.070600), "pos": Vector3(-0.521555, -0.694805, -0.039320), "scale": Vector3(1.118335, 1.118333, 1.118336)},
	"DEF-hand.L": {"rot": Quaternion(-0.160351, 0.094091, 0.480350, 0.857145), "pos": Vector3(-0.009936, 0.102711, -0.018486), "scale": Vector3(1.057203, 1.057203, 1.057203)},
	"DEF-hand.R": {"rot": Quaternion(-0.065505, -0.126294, -0.390190, 0.909676), "pos": Vector3(0.010870, 0.106588, -0.017691), "scale": Vector3(1.024214, 1.024214, 1.024214)},
	"DEF-jaw": {"rot": Quaternion(-0.386904, -0.465432, -0.575023, 0.550479), "pos": Vector3(-0.541641, 0.737629, 0.638322), "scale": Vector3(1.118334, 1.118335, 1.118334)},
	"DEF-jaw.L": {"rot": Quaternion(-0.042576, -0.731413, -0.016237, 0.680411), "pos": Vector3(-0.592310, 0.586882, 0.711392), "scale": Vector3(1.118334, 1.118335, 1.118334)},
	"DEF-jaw.L.001": {"rot": Quaternion(-0.298708, 0.000000, 0.157656, 0.941232), "pos": Vector3(0.000002, 0.055256, 0.000001), "scale": Vector3(1.000001, 1.000000, 1.000000)},
	"DEF-jaw.R": {"rot": Quaternion(0.188097, -0.708952, -0.227993, 0.640333), "pos": Vector3(-0.570394, 0.650139, 0.489493), "scale": Vector3(1.118333, 1.118337, 1.118334)},
	"DEF-jaw.R.001": {"rot": Quaternion(-0.298708, 0.000000, -0.157656, 0.941232), "pos": Vector3(-0.000001, 0.055256, 0.000001), "scale": Vector3(1.000001, 0.999999, 1.000000)},
	"DEF-jaw_master": {"rot": Quaternion(-0.122311, -0.662720, -0.328756, 0.661635), "pos": Vector3(-0.581352, 0.618511, 0.600444), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-lid.B.L": {"rot": Quaternion(0.558541, -0.305290, 0.734809, -0.234279), "pos": Vector3(0.544512, -0.245913, -0.859841), "scale": Vector3(1.118329, 1.118347, 1.118329)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.097243, -0.016502, -0.126262, 0.987081), "pos": Vector3(0.000000, 0.012512, 0.000001), "scale": Vector3(1.000008, 0.999984, 1.000008)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.224859, -0.023276, -0.148983, 0.962653), "pos": Vector3(0.000000, 0.016664, 0.000001), "scale": Vector3(0.999990, 1.000018, 0.999992)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.022738, -0.014685, -0.315978, 0.948380), "pos": Vector3(0.000000, 0.019080, -0.000001), "scale": Vector3(1.000003, 0.999990, 1.000007)},
	"DEF-lid.B.R": {"rot": Quaternion(-0.124481, 0.571442, 0.012889, 0.811044), "pos": Vector3(0.431662, -0.184294, -0.840567), "scale": Vector3(1.118323, 1.118357, 1.118324)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.097240, 0.016501, 0.126267, 0.987081), "pos": Vector3(-0.000001, 0.012512, 0.000000), "scale": Vector3(1.000009, 0.999984, 1.000008)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.224860, 0.023278, 0.148974, 0.962654), "pos": Vector3(0.000000, 0.016664, 0.000001), "scale": Vector3(0.999996, 1.000005, 0.999997)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.022743, 0.014687, 0.315993, 0.948375), "pos": Vector3(0.000000, 0.019080, -0.000001), "scale": Vector3(0.999986, 1.000023, 0.999990)},
	"DEF-lid.T.L": {"rot": Quaternion(0.153829, 0.639613, 0.605501, 0.447883), "pos": Vector3(0.560660, -0.304459, -0.870548), "scale": Vector3(1.118338, 1.118327, 1.118338)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.145648, 0.031514, -0.342090, 0.927776), "pos": Vector3(0.000000, 0.013585, -0.000001), "scale": Vector3(1.000001, 1.000001, 0.999997)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.158859, 0.029528, -0.159887, 0.973822), "pos": Vector3(-0.000001, 0.021753, 0.000001), "scale": Vector3(1.000001, 0.999998, 1.000002)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.244101, -0.002719, -0.303548, 0.921013), "pos": Vector3(0.000000, 0.014574, 0.000000), "scale": Vector3(0.999996, 1.000011, 0.999993)},
	"DEF-lid.T.R": {"rot": Quaternion(0.773122, 0.073516, 0.528517, 0.342853), "pos": Vector3(0.436400, -0.128190, -0.815408), "scale": Vector3(1.118344, 1.118316, 1.118344)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.145652, -0.031512, 0.342087, 0.927776), "pos": Vector3(0.000000, 0.013585, -0.000001), "scale": Vector3(0.999997, 1.000014, 0.999990)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.158855, -0.029530, 0.159899, 0.973820), "pos": Vector3(0.000001, 0.021753, 0.000000), "scale": Vector3(1.000009, 0.999984, 1.000007)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.244099, 0.002721, 0.303537, 0.921018), "pos": Vector3(0.000000, 0.014574, 0.000000), "scale": Vector3(0.999999, 1.000008, 0.999993)},
	"DEF-lip.B.L": {"rot": Quaternion(0.834541, -0.103954, 0.163334, 0.515807), "pos": Vector3(-0.454460, 0.684381, 0.631754), "scale": Vector3(1.118338, 1.118327, 1.118339)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.087988, 0.029608, 0.163550, 0.982157), "pos": Vector3(0.000000, 0.015501, 0.000000), "scale": Vector3(0.999996, 1.000009, 0.999995)},
	"DEF-lip.B.R": {"rot": Quaternion(-0.105829, 0.731415, -0.673643, -0.006170), "pos": Vector3(-0.454460, 0.684381, 0.631754), "scale": Vector3(1.118337, 1.118330, 1.118338)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.087988, -0.029606, -0.163559, 0.982156), "pos": Vector3(0.000000, 0.015502, 0.000000), "scale": Vector3(0.999996, 1.000008, 0.999995)},
	"DEF-lip.T.L": {"rot": Quaternion(0.729433, -0.218876, 0.111774, 0.638379), "pos": Vector3(-0.447283, 0.666454, 0.627352), "scale": Vector3(1.118330, 1.118343, 1.118329)},
	"DEF-lip.T.L.001": {"rot": Quaternion(-0.002949, -0.082348, 0.196994, 0.976936), "pos": Vector3(-0.000001, 0.016617, 0.000000), "scale": Vector3(1.000005, 0.999989, 1.000008)},
	"DEF-lip.T.R": {"rot": Quaternion(-0.097772, 0.830944, -0.534684, -0.118679), "pos": Vector3(-0.447283, 0.666454, 0.627352), "scale": Vector3(1.118335, 1.118334, 1.118335)},
	"DEF-lip.T.R.001": {"rot": Quaternion(-0.002944, 0.082347, -0.196992, 0.976936), "pos": Vector3(0.000001, 0.016616, 0.000000), "scale": Vector3(1.000001, 0.999999, 1.000000)},
	"DEF-nose": {"rot": Quaternion(-0.623789, -0.060334, 0.737318, -0.252208), "pos": Vector3(-0.464775, -0.811997, -0.130136), "scale": Vector3(1.118333, 1.118339, 1.118333)},
	"DEF-nose.001": {"rot": Quaternion(-0.148095, 0.000000, -0.000001, 0.988973), "pos": Vector3(0.000000, 0.021987, 0.000000), "scale": Vector3(1.000003, 0.999995, 1.000002)},
	"DEF-nose.002": {"rot": Quaternion(-0.285518, 0.433155, -0.514876, 0.682465), "pos": Vector3(0.431138, -0.278275, -0.828385), "scale": Vector3(1.118345, 1.118314, 1.118345)},
	"DEF-nose.003": {"rot": Quaternion(0.262781, 0.000000, -0.000001, 0.964855), "pos": Vector3(0.000000, 0.015604, 0.000001), "scale": Vector3(0.999987, 1.000017, 0.999995)},
	"DEF-nose.004": {"rot": Quaternion(-0.653094, 0.044114, 0.738467, -0.161831), "pos": Vector3(-0.450468, -0.877784, -0.111023), "scale": Vector3(1.118337, 1.118331, 1.118337)},
	"DEF-nose.L": {"rot": Quaternion(-0.023359, -0.176837, 0.035904, 0.983308), "pos": Vector3(0.000000, 0.045920, 0.000001), "scale": Vector3(0.999997, 1.000005, 0.999997)},
	"DEF-nose.L.001": {"rot": Quaternion(0.341627, 0.034812, 0.512641, 0.786943), "pos": Vector3(0.461814, -0.287716, -0.850846), "scale": Vector3(1.118335, 1.118333, 1.118336)},
	"DEF-nose.R": {"rot": Quaternion(-0.023361, 0.176837, -0.035903, 0.983308), "pos": Vector3(0.000001, 0.045920, 0.000000), "scale": Vector3(0.999999, 1.000003, 0.999998)},
	"DEF-nose.R.001": {"rot": Quaternion(0.153136, 0.093989, 0.897698, 0.402312), "pos": Vector3(0.458307, -0.252475, -0.839822), "scale": Vector3(1.118335, 1.118333, 1.118335)},
	"DEF-palm.01.L": {"rot": Quaternion(-0.002636, -0.015010, -0.000738, 0.999884), "pos": Vector3(-0.002134, 0.001674, -0.002261), "scale": Vector3(0.956959, 1.031698, 1.011407)},
	"DEF-palm.01.R": {"rot": Quaternion(-0.010164, 0.009308, 0.000557, 0.999905), "pos": Vector3(0.000424, 0.000862, -0.004383), "scale": Vector3(0.967922, 1.027415, 1.005217)},
	"DEF-palm.02.L": {"rot": Quaternion(-0.000078, -0.014046, 0.003311, 0.999896), "pos": Vector3(-0.003209, -0.000333, -0.000673), "scale": Vector3(1.002904, 0.982909, 1.015475)},
	"DEF-palm.02.R": {"rot": Quaternion(-0.009350, 0.011350, -0.000817, 0.999892), "pos": Vector3(0.001371, 0.000108, -0.002627), "scale": Vector3(0.985157, 0.994661, 1.021288)},
	"DEF-palm.03.L": {"rot": Quaternion(0.002659, -0.011239, 0.005887, 0.999916), "pos": Vector3(-0.002958, -0.001940, 0.001538), "scale": Vector3(1.058633, 0.952236, 0.987756)},
	"DEF-palm.03.R": {"rot": Quaternion(-0.007212, 0.009446, -0.002693, 0.999926), "pos": Vector3(0.001712, -0.000461, -0.000327), "scale": Vector3(1.031077, 0.977962, 0.991659)},
	"DEF-palm.04.L": {"rot": Quaternion(0.004385, -0.011314, 0.006697, 0.999904), "pos": Vector3(-0.002389, -0.003057, 0.003224), "scale": Vector3(1.054827, 0.934583, 1.008470)},
	"DEF-palm.04.R": {"rot": Quaternion(-0.006148, 0.012707, -0.002503, 0.999897), "pos": Vector3(0.001615, -0.000727, 0.001770), "scale": Vector3(1.003525, 0.971050, 1.026117)},
	"DEF-pelvis.L": {"rot": Quaternion(0.386819, 0.454582, 0.546396, 0.587518), "pos": Vector3(0.347567, -0.356660, -0.765832), "scale": Vector3(1.118334, 1.118336, 1.118336)},
	"DEF-pelvis.R": {"rot": Quaternion(0.257050, 0.726005, 0.248324, 0.587518), "pos": Vector3(-0.141559, -0.269817, -0.861201), "scale": Vector3(1.118335, 1.118335, 1.118336)},
	"DEF-shin.L": {"rot": Quaternion(0.756591, -0.175709, 0.197400, 0.598105), "pos": Vector3(0.000001, 0.198956, 0.000000), "scale": Vector3(1.116506, 0.706164, 1.270540)},
	"DEF-shin.L.001": {"rot": Quaternion(-0.008762, 0.274749, -0.002312, 0.961473), "pos": Vector3(0.000161, 0.268814, 0.004367), "scale": Vector3(0.996687, 0.999704, 1.004253)},
	"DEF-shin.R": {"rot": Quaternion(0.571103, 0.206355, -0.123840, 0.784807), "pos": Vector3(0.000001, 0.198956, -0.000001), "scale": Vector3(1.218653, 0.765492, 1.075848)},
	"DEF-shin.R.001": {"rot": Quaternion(-0.007261, -0.215690, 0.001116, 0.976434), "pos": Vector3(-0.000291, 0.268690, 0.008057), "scale": Vector3(1.004276, 0.999561, 0.996575)},
	"DEF-shoulder.L": {"rot": Quaternion(0.107667, -0.093252, 0.639344, 0.755613), "pos": Vector3(-0.130763, -0.624137, -0.873969), "scale": Vector3(1.242867, 1.248268, 1.242869)},
	"DEF-shoulder.R": {"rot": Quaternion(-0.107667, 0.093252, 0.639344, 0.755613), "pos": Vector3(0.078215, 0.589928, -0.876296), "scale": Vector3(1.242867, 1.248267, 1.242869)},
	"DEF-spine": {"rot": Quaternion(0.366339, 0.333831, 0.631750, 0.596024), "pos": Vector3(-0.121528, -0.004157, 0.021489), "scale": Vector3(1.118336, 1.118334, 1.118335)},
	"DEF-spine.001": {"rot": Quaternion(-0.192813, -0.015378, -0.068351, 0.978731), "pos": Vector3(0.000000, 0.161688, 0.000000), "scale": Vector3(0.874009, 1.309085, 0.874009)},
	"DEF-spine.002": {"rot": Quaternion(0.026641, -0.022320, -0.037802, 0.998681), "pos": Vector3(0.000000, 0.146199, 0.000000), "scale": Vector3(1.020410, 1.044796, 1.019505)},
	"DEF-spine.003": {"rot": Quaternion(0.158793, 0.001324, 0.011944, 0.987239), "pos": Vector3(0.003998, 0.133271, 0.002688), "scale": Vector3(1.250637, 0.874491, 1.205404)},
	"DEF-spine.004": {"rot": Quaternion(0.194748, 0.002385, 0.005454, 0.980835), "pos": Vector3(0.001376, 0.108912, 0.010872), "scale": Vector3(0.878797, 1.032493, 0.784303)},
	"DEF-spine.005": {"rot": Quaternion(-0.013730, 0.086404, -0.002441, 0.996163), "pos": Vector3(0.001413, 0.083164, 0.010599), "scale": Vector3(1.004024, 0.991961, 1.004147)},
	"DEF-spine.006": {"rot": Quaternion(0.083162, 0.052279, -0.127526, 0.986959), "pos": Vector3(-0.000146, 0.089679, 0.008706), "scale": Vector3(1.026161, 0.993563, 0.982055)},
	"DEF-teeth.B": {"rot": Quaternion(-0.122310, 0.088837, 0.734430, 0.661635), "pos": Vector3(-0.464234, 0.251600, -0.847963), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-teeth.T": {"rot": Quaternion(-0.122310, 0.088837, 0.734430, 0.661635), "pos": Vector3(-0.460157, 0.265515, -0.846121), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-temple.L": {"rot": Quaternion(-0.663541, 0.184838, 0.709178, -0.150383), "pos": Vector3(-0.590159, -0.812096, -0.251806), "scale": Vector3(1.118335, 1.118332, 1.118336)},
	"DEF-temple.R": {"rot": Quaternion(-0.666017, 0.071404, 0.742228, -0.020502), "pos": Vector3(-0.566045, -0.736447, -0.009465), "scale": Vector3(1.118336, 1.118332, 1.118336)},
	"DEF-thigh.L": {"rot": Quaternion(0.647305, 0.525499, -0.218186, 0.507190), "pos": Vector3(0.079649, 0.075817, 0.019652), "scale": Vector3(1.046134, 0.913745, 1.046135)},
	"DEF-thigh.L.001": {"rot": Quaternion(0.000000, -0.196753, 0.000000, 0.980453), "pos": Vector3(0.000000, 0.198956, 0.000001), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-thigh.R": {"rot": Quaternion(0.766791, -0.299084, 0.108272, 0.557546), "pos": Vector3(-0.079649, 0.075817, 0.019652), "scale": Vector3(0.954090, 1.098553, 0.954090)},
	"DEF-thigh.R.001": {"rot": Quaternion(0.000000, 0.221310, 0.000000, 0.975203), "pos": Vector3(0.000000, 0.198956, 0.000001), "scale": Vector3(1.000000, 0.999999, 1.000001)},
	"DEF-thumb.01.L": {"rot": Quaternion(-0.067277, 0.697162, 0.168102, 0.693672), "pos": Vector3(-0.000205, 0.000185, 0.011036), "scale": Vector3(1.036031, 1.066290, 0.890382)},
	"DEF-thumb.01.R": {"rot": Quaternion(-0.073883, -0.702651, -0.161899, 0.688920), "pos": Vector3(-0.002052, -0.001215, 0.008842), "scale": Vector3(1.049969, 1.001351, 0.947512)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.190993, 0.015458, -0.031239, 0.980972), "pos": Vector3(0.005855, 0.081119, -0.004651), "scale": Vector3(0.998625, 0.967239, 1.033600)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.196071, -0.013290, 0.026132, 0.980151), "pos": Vector3(-0.010514, 0.080657, 0.000946), "scale": Vector3(0.992623, 1.013339, 0.994174)},
	"DEF-thumb.03.L": {"rot": Quaternion(0.058720, -0.020009, -0.018685, 0.997899), "pos": Vector3(0.000897, 0.029464, -0.001159), "scale": Vector3(0.989084, 0.991271, 1.019405)},
	"DEF-thumb.03.R": {"rot": Quaternion(0.057711, 0.018049, 0.019753, 0.997975), "pos": Vector3(-0.002626, 0.029391, 0.000067), "scale": Vector3(0.982756, 1.004259, 1.012755)},
	"DEF-toe.L": {"rot": Quaternion(-0.011746, 0.987153, -0.159300, 0.003688), "pos": Vector3(-0.009894, 0.101192, 0.024895), "scale": Vector3(0.998338, 0.857764, 1.128838)},
	"DEF-toe.R": {"rot": Quaternion(0.007227, 0.986298, -0.164781, -0.003294), "pos": Vector3(0.006932, 0.101123, 0.024327), "scale": Vector3(0.999327, 0.848868, 1.132978)},
	"DEF-tongue": {"rot": Quaternion(0.566890, -0.554093, 0.490163, 0.362432), "pos": Vector3(-0.476956, 0.684179, 0.629473), "scale": Vector3(1.118334, 1.118336, 1.118335)},
	"DEF-tongue.001": {"rot": Quaternion(-0.185164, 0.000000, -0.000001, 0.982708), "pos": Vector3(0.000000, 0.019861, 0.000001), "scale": Vector3(1.000001, 0.999998, 1.000000)},
	"DEF-tongue.002": {"rot": Quaternion(-0.360015, 0.000001, 0.000001, 0.932946), "pos": Vector3(0.000001, 0.026375, 0.000000), "scale": Vector3(0.999997, 1.000005, 0.999998)},
	"DEF-upper_arm.L": {"rot": Quaternion(0.178446, -0.583610, 0.750112, -0.254734), "pos": Vector3(0.167160, 0.208319, 0.019273), "scale": Vector3(0.972601, 0.972601, 0.972601)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(0.000000, 0.044549, 0.000000, 0.999007), "pos": Vector3(-0.004501, 0.168952, -0.007132), "scale": Vector3(1.000001, 1.000001, 1.000001)},
	"DEF-upper_arm.R": {"rot": Quaternion(-0.049504, -0.433479, 0.861560, 0.259537), "pos": Vector3(-0.161100, 0.192789, 0.020821), "scale": Vector3(0.972601, 0.972601, 0.972601)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(0.000000, -0.021334, 0.000000, 0.999772), "pos": Vector3(0.012660, 0.164439, -0.017014), "scale": Vector3(1.000001, 1.000001, 1.000001)},
	"breast.L.002": {"rot": Quaternion(0.141074, 0.035072, 0.122044, 0.981821), "pos": Vector3(-0.000083, 0.050635, 0.000003), "scale": Vector3(0.999214, 1.000761, 1.000025)},
	"breast.L.004": {"rot": Quaternion(-0.061681, -0.033873, 0.812208, 0.579108), "pos": Vector3(0.541706, -0.084924, -0.864968), "scale": Vector3(1.247367, 1.243776, 1.242864)},
	"breast.R.002": {"rot": Quaternion(0.141074, -0.035071, -0.122044, 0.981821), "pos": Vector3(0.000099, 0.050634, -0.000006), "scale": Vector3(0.999039, 1.000766, 1.000194)},
	"breast.R.004": {"rot": Quaternion(-0.030936, -0.054751, 0.441959, 0.894828), "pos": Vector3(0.400608, 0.110984, -0.870526), "scale": Vector3(1.246754, 1.244386, 1.242868)},
	"butt.l": {"rot": Quaternion(0.115985, 0.935178, 0.330151, -0.054675), "pos": Vector3(-0.241913, 0.806520, 0.307866), "scale": Vector3(1.118334, 1.118335, 1.118334)},
	"butt.r": {"rot": Quaternion(0.023746, -0.325752, -0.191330, 0.925589), "pos": Vector3(-0.047424, 0.874058, 0.112915), "scale": Vector3(1.118334, 1.118335, 1.118335)},
}

## Peca (penis_hibana.glb): postura base do esqueleto da peca
## (15 ossos, locais no espaco do esqueleto, medidos no hibana_ride.blend, frame
## base 231). O no do modelo fica na identidade — a peca e posada
## como um personagem (captura a dobra da haste, que um transform
## rigido do no nao captura).
const PENIS_BASE_POSE := {
	"Bone": {"rot": Quaternion(0.106102, 0.129582, 0.985815, -0.010904), "pos": Vector3(-0.015890, 0.001986, -0.025532), "scale": Vector3(1.259852, 0.829683, 1.191709)},
	"Bone.001": {"rot": Quaternion(-0.056578, -0.024395, 0.091553, 0.993892), "pos": Vector3(0.005590, 0.139135, -0.004967), "scale": Vector3(1.148128, 1.312626, 1.148244)},
	"Bone.002": {"rot": Quaternion(-0.035554, -0.060010, -0.014028, 0.997466), "pos": Vector3(0.006540, 0.130573, 0.007187), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-Bone": {"rot": Quaternion(0.100977, 0.172183, 0.979613, 0.022693), "pos": Vector3(-0.015890, 0.001986, -0.025531), "scale": Vector3(1.278381, 0.805956, 1.209559)},
	"DEF-Bone.001": {"rot": Quaternion(-0.045400, -0.036591, 0.186454, 0.980732), "pos": Vector3(-0.002323, 0.137781, 0.013143), "scale": Vector3(1.220820, 1.278494, 1.167553)},
	"DEF-Bone.002": {"rot": Quaternion(-0.120448, -0.067562, -0.018729, 0.990241), "pos": Vector3(-0.000062, 0.135223, 0.000007), "scale": Vector3(0.980703, 1.031260, 1.007706)},
	"ORG-Bone": {"rot": Quaternion(0.100977, 0.172183, 0.979613, 0.022693), "pos": Vector3(-0.015890, 0.001986, -0.025531), "scale": Vector3(1.278381, 0.805956, 1.209559)},
	"ORG-Bone.001": {"rot": Quaternion(-0.045400, -0.036591, 0.186454, 0.980732), "pos": Vector3(-0.002323, 0.137781, 0.013143), "scale": Vector3(1.220820, 1.278494, 1.167553)},
	"ORG-Bone.002": {"rot": Quaternion(-0.120448, -0.067562, -0.018729, 0.990241), "pos": Vector3(-0.000062, 0.135223, 0.000007), "scale": Vector3(0.980703, 1.031260, 1.007706)},
	"balls.bone": {"rot": Quaternion(0.998003, 0.000414, -0.001969, -0.063127), "pos": Vector3(0.000080, 0.007671, -0.065414), "scale": Vector3(1.000000, 1.000707, 1.000011)},
	"root": {"rot": Quaternion(-0.530435, 0.488656, 0.387596, 0.574128), "pos": Vector3(-0.071283, 0.878381, -0.064207), "scale": Vector3(1.778394, 1.649968, 1.650292)},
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
