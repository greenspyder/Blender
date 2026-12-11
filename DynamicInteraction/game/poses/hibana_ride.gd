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
## Canais de movimento no QUADRO ABSOLUTO (convertidos do quadro delta):
## rotacao por transferencia direta; posicao por conjugacao D . Off . D^-1
## (D = inv(Mbake) . G_rest). Ver convert_channels.py (hibrido).
const CHANNELS := [
	{
		"bone": "DEF-spine", "label": "DEF-spine",
		"amp_rot": Vector3(0.120070, 0.000000, 0.000000),
		"peak_rot": Vector3(1.000000, 0.500000, 0.500000),
		"amp_pos": Vector3(0.015944, 0.003575, 0.051804),
		"peak_pos": Vector3(0.491955, 0.003226, 0.000996),
	},
	{
		"bone": "DEF-breast.L", "label": "DEF-breast.L",
		"amp_rot": Vector3(0.000000, 0.000000, 0.000000),
		"peak_rot": Vector3(0.500000, 0.500000, 0.500000),
		"amp_pos": Vector3(0.000000, 0.000000, 0.000000),
		"peak_pos": Vector3(0.251545, 0.251545, 0.251545),
	},
	{
		"bone": "DEF-breast.R", "label": "DEF-breast.R",
		"amp_rot": Vector3(0.000000, 0.000000, 0.000000),
		"peak_rot": Vector3(0.500000, 0.500000, 0.500000),
		"amp_pos": Vector3(0.000000, 0.000000, 0.000000),
		"peak_pos": Vector3(0.751545, 0.251545, 0.251545),
	},
	{
		"bone": "DEF-forearm.R", "label": "DEF-forearm.R",
		"amp_rot": Vector3(0.255010, 0.019840, 0.052080),
		"peak_rot": Vector3(0.704000, 0.697000, 0.718000),
		"amp_pos": Vector3(0.000001, 0.000002, 0.000004),
		"peak_pos": Vector3(0.220741, 0.212822, 0.703586),
	},
	{
		"bone": "DEF-ass.R", "label": "DEF-ass.R",
		"amp_rot": Vector3(0.064930, 0.102040, 0.163790),
		"peak_rot": Vector3(0.011000, 0.554000, 0.188000),
		"amp_pos": Vector3(0.020554, 0.005026, 0.006967),
		"peak_pos": Vector3(0.730951, 0.218064, 0.768156),
	},
	{
		"bone": "DEF-upper_arm.R", "label": "DEF-upper_arm.R",
		"amp_rot": Vector3(0.252140, 0.043840, 0.089470),
		"peak_rot": Vector3(0.214000, 0.731000, 0.734000),
		"amp_pos": Vector3(0.000005, 0.000001, 0.000003),
		"peak_pos": Vector3(0.714091, 0.217018, 0.738269),
	},
	{
		"bone": "DEF-thigh.R", "label": "DEF-thigh.R",
		"amp_rot": Vector3(0.021350, 0.163770, 0.081460),
		"peak_rot": Vector3(0.045000, 0.693000, 0.625000),
		"amp_pos": Vector3(0.002675, 0.022535, 0.001896),
		"peak_pos": Vector3(0.203918, 0.734031, 0.108258),
	},
	{
		"bone": "DEF-ass.L", "label": "DEF-ass.L",
		"amp_rot": Vector3(0.081220, 0.048750, 0.142870),
		"peak_rot": Vector3(0.999000, 0.915000, 0.348000),
		"amp_pos": Vector3(0.022535, 0.004184, 0.006051),
		"peak_pos": Vector3(0.700045, 0.346249, 0.292378),
	},
	{
		"bone": "DEF-shin.L", "label": "DEF-shin.L",
		"amp_rot": Vector3(0.080860, 0.080890, 0.080900),
		"peak_rot": Vector3(0.397000, 0.952000, 0.882000),
		"amp_pos": Vector3(0.000001, 0.000000, 0.000001),
		"peak_pos": Vector3(0.385134, 0.389488, 0.383277),
	},
	{
		"bone": "DEF-shin.R", "label": "DEF-shin.R",
		"amp_rot": Vector3(0.081250, 0.094370, 0.087500),
		"peak_rot": Vector3(0.591000, 0.613000, 0.631000),
		"amp_pos": Vector3(0.000001, 0.000000, 0.000001),
		"peak_pos": Vector3(0.109978, 0.702258, 0.602434),
	},
	{
		"bone": "DEF-forearm.L", "label": "DEF-forearm.L",
		"amp_rot": Vector3(0.127330, 0.000000, 0.000000),
		"peak_rot": Vector3(0.928000, 0.500000, 0.500000),
		"amp_pos": Vector3(0.000000, 0.000001, 0.000002),
		"peak_pos": Vector3(0.918314, 0.936210, 0.927307),
	},
	{
		"bone": "DEF-foot.R", "label": "DEF-foot.R",
		"amp_rot": Vector3(0.043920, 0.065210, 0.038290),
		"peak_rot": Vector3(0.507000, 0.510000, 0.007000),
		"amp_pos": Vector3(0.000000, 0.000000, 0.000000),
		"peak_pos": Vector3(0.511452, 0.509407, 0.992841),
	},
	{
		"bone": "DEF-thigh.R.001", "label": "DEF-thigh.R.001",
		"amp_rot": Vector3(0.000000, 0.107040, 0.000000),
		"peak_rot": Vector3(0.500000, 0.126000, 0.500000),
		"amp_pos": Vector3(0.000000, 0.000000, 0.000000),
		"peak_pos": Vector3(0.626060, 0.626004, 0.125940),
	},
	{
		"bone": "DEF-thigh.L", "label": "DEF-thigh.L",
		"amp_rot": Vector3(0.012890, 0.145350, 0.052940),
		"peak_rot": Vector3(0.075000, 0.835000, 0.781000),
		"amp_pos": Vector3(0.002134, 0.023769, 0.005070),
		"peak_pos": Vector3(0.487305, 0.210103, 0.551248),
	},
	{
		"bone": "DEF-hand.R", "label": "DEF-hand.R",
		"amp_rot": Vector3(0.148530, 0.023080, 0.106920),
		"peak_rot": Vector3(0.788000, 0.946000, 0.355000),
		"amp_pos": Vector3(0.000001, 0.000001, 0.000001),
		"peak_pos": Vector3(0.485637, 0.672078, 0.851738),
	},
	{
		"bone": "DEF-thigh.L.001", "label": "DEF-thigh.L.001",
		"amp_rot": Vector3(0.000000, 0.093740, 0.000000),
		"peak_rot": Vector3(0.500000, 0.373000, 0.500000),
		"amp_pos": Vector3(0.000000, 0.000000, 0.000000),
		"peak_pos": Vector3(0.873055, 0.372957, 0.872986),
	},
	{
		"bone": "DEF-foot.L", "label": "DEF-foot.L",
		"amp_rot": Vector3(0.032120, 0.047880, 0.026760),
		"peak_rot": Vector3(0.509000, 0.011000, 0.509000),
		"amp_pos": Vector3(0.000000, 0.000000, 0.000000),
		"peak_pos": Vector3(0.010315, 0.510514, 0.542744),
	},
	{
		"bone": "DEF-hand.L", "label": "DEF-hand.L",
		"amp_rot": Vector3(0.038650, 0.046880, 0.039520),
		"peak_rot": Vector3(0.926000, 0.922000, 0.929000),
		"amp_pos": Vector3(0.000001, 0.000001, 0.000001),
		"peak_pos": Vector3(0.426141, 0.921644, 0.421276),
	},
	{
		"bone": "DEF-spine.006", "label": "DEF-spine.006",
		"amp_rot": Vector3(0.071410, 0.000000, 0.000000),
		"peak_rot": Vector3(0.426000, 0.500000, 0.500000),
		"amp_pos": Vector3(0.000000, 0.000001, 0.000000),
		"peak_pos": Vector3(0.926998, 0.925773, 0.931421),
	},
	{
		"bone": "DEF-spine.002", "label": "DEF-spine.002",
		"amp_rot": Vector3(0.074040, 0.009590, 0.015480),
		"peak_rot": Vector3(0.586000, 0.520000, 0.958000),
		"amp_pos": Vector3(0.000001, 0.000006, 0.000003),
		"peak_pos": Vector3(0.962147, 0.085844, 0.584311),
	},
	{
		"bone": "DEF-upper_arm.L", "label": "DEF-upper_arm.L",
		"amp_rot": Vector3(0.063950, 0.009660, 0.012090),
		"peak_rot": Vector3(0.426000, 0.415000, 0.413000),
		"amp_pos": Vector3(0.000001, 0.000001, 0.000000),
		"peak_pos": Vector3(0.424071, 0.425589, 0.441403),
	},
	{
		"bone": "DEF-spine.004", "label": "DEF-spine.004",
		"amp_rot": Vector3(0.051860, 0.000000, 0.000000),
		"peak_rot": Vector3(0.426000, 0.500000, 0.500000),
		"amp_pos": Vector3(0.000000, 0.000001, 0.000001),
		"peak_pos": Vector3(0.425739, 0.925466, 0.928242),
	},
	{
		"bone": "DEF-spine.003", "label": "DEF-spine.003",
		"amp_rot": Vector3(0.044480, 0.000000, 0.000000),
		"peak_rot": Vector3(0.922000, 0.500000, 0.500000),
		"amp_pos": Vector3(0.000000, 0.000001, 0.000000),
		"peak_pos": Vector3(0.419861, 0.422008, 0.414038),
	},
	{
		"bone": "DEF-forearm.L.001", "label": "DEF-forearm.L.001",
		"amp_rot": Vector3(0.000000, 0.040980, 0.000000),
		"peak_rot": Vector3(0.500000, 0.923000, 0.500000),
		"amp_pos": Vector3(0.000001, 0.000000, 0.000000),
		"peak_pos": Vector3(0.422557, 0.423668, 0.423414),
	},
	{
		"bone": "DEF-forearm.R.001", "label": "DEF-forearm.R.001",
		"amp_rot": Vector3(0.000000, 0.059520, 0.000000),
		"peak_rot": Vector3(0.500000, 0.226000, 0.500000),
		"amp_pos": Vector3(0.000001, 0.000000, 0.000000),
		"peak_pos": Vector3(0.725970, 0.228735, 0.226802),
	},
	{
		"bone": "DEF-upper_arm.R.001", "label": "DEF-upper_arm.R.001",
		"amp_rot": Vector3(0.000000, 0.026400, 0.000000),
		"peak_rot": Vector3(0.500000, 0.228000, 0.500000),
		"amp_pos": Vector3(0.000000, 0.000001, 0.000000),
		"peak_pos": Vector3(0.727289, 0.228020, 0.727877),
	},
	{
		"bone": "DEF-spine.001", "label": "DEF-spine.001",
		"amp_rot": Vector3(0.000000, 0.000000, 0.000000),
		"peak_rot": Vector3(0.500000, 0.500000, 0.500000),
		"amp_pos": Vector3(0.000000, 0.000000, 0.000000),
		"peak_pos": Vector3(0.251545, 0.751545, 0.751545),
	},
]

## Fase do ciclo de thrust (0-1) para o tempo t em segundos.
func cycle_phase(t: float) -> float:
	return fposmod(t * CYCLE_HZ, 1.0)

func _chan(phase: float, amp: float, peak: float) -> float:
	return amp * cos(TAU * (phase - peak))

## 2o harmonico do ciclo (V-VAL-17b): periodo 0,5 de fase.
func _chan2(phase: float, amp: float, peak: float) -> float:
	return amp * cos(TAU * 2.0 * (phase - peak))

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
## Postura base ABSOLUTA (metodo bind): locais absolutos do Blender
## (frame da pose) sobre a malha de bind do GLB novo; 228 ossos
## (177 DEF + 4 breast + ORG/MCH ancestrais da cadeia Blender; ass: +root).
const BASE_POSE := {
	"DEF-ass.L": {"rot": Quaternion(-0.469724, 0.369280, -0.476482, 0.644947), "pos": Vector3(-0.157274, 0.698776, -0.192043), "scale": Vector3(0.931096, 0.920720, 0.930749)},
	"DEF-ass.R": {"rot": Quaternion(0.582346, 0.522647, 0.538233, 0.313079), "pos": Vector3(0.022991, 0.659367, 0.118409), "scale": Vector3(0.929722, 0.922630, 0.930231)},
	"DEF-breast.L": {"rot": Quaternion(0.372242, -0.563871, 0.373475, -0.635612), "pos": Vector3(0.414763, 0.449130, -0.613305), "scale": Vector3(0.999740, 1.000370, 0.999889)},
	"DEF-breast.R": {"rot": Quaternion(0.390764, -0.568959, 0.355266, -0.630377), "pos": Vector3(0.213911, 0.270099, -0.719104), "scale": Vector3(0.999725, 1.000370, 0.999905)},
	"DEF-brow.B.L": {"rot": Quaternion(-0.267392, -0.133701, 0.695771, 0.653092), "pos": Vector3(-0.570436, -0.885165, 0.143549), "scale": Vector3(0.999995, 1.000010, 0.999996)},
	"DEF-brow.B.L.001": {"rot": Quaternion(-0.229547, 0.003132, 0.013939, 0.973193), "pos": Vector3(-0.000995, 0.030499, -0.001254), "scale": Vector3(1.000004, 0.999993, 1.000001)},
	"DEF-brow.B.L.002": {"rot": Quaternion(-0.258750, 0.007959, 0.051256, 0.964551), "pos": Vector3(-0.000893, 0.032147, -0.000791), "scale": Vector3(1.000001, 0.999997, 1.000001)},
	"DEF-brow.B.L.003": {"rot": Quaternion(-0.197359, 0.004239, 0.070548, 0.977780), "pos": Vector3(-0.000423, 0.018589, 0.000344), "scale": Vector3(0.999999, 1.000002, 0.999999)},
	"DEF-brow.B.L.004": {"rot": Quaternion(-0.881295, -0.274626, 0.380916, -0.052938), "pos": Vector3(-0.603955, -0.912780, 0.064347), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R": {"rot": Quaternion(0.661656, -0.650804, -0.296312, 0.225532), "pos": Vector3(-0.591321, -0.895710, -0.080950), "scale": Vector3(0.999998, 1.000004, 0.999998)},
	"DEF-brow.B.R.001": {"rot": Quaternion(-0.229544, -0.003131, -0.013937, 0.973193), "pos": Vector3(0.001099, 0.030329, -0.001230), "scale": Vector3(1.000003, 0.999995, 1.000002)},
	"DEF-brow.B.R.002": {"rot": Quaternion(-0.258748, -0.007962, -0.051268, 0.964551), "pos": Vector3(0.001031, 0.032040, -0.000933), "scale": Vector3(0.999999, 1.000001, 1.000000)},
	"DEF-brow.B.R.003": {"rot": Quaternion(-0.197358, -0.004237, -0.070538, 0.977781), "pos": Vector3(0.000490, 0.018649, 0.000242), "scale": Vector3(0.999996, 1.000008, 0.999997)},
	"DEF-brow.B.R.004": {"rot": Quaternion(-0.286587, -0.034101, 0.913389, -0.287099), "pos": Vector3(-0.609461, -0.915559, 0.005163), "scale": Vector3(0.999998, 1.000003, 0.999998)},
	"DEF-brow.T.L": {"rot": Quaternion(0.316962, -0.848865, 0.100951, 0.410819), "pos": Vector3(-0.540364, -0.899891, 0.144915), "scale": Vector3(1.000000, 0.999999, 1.000001)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.586312, -0.507378, 0.629432, 0.051193), "pos": Vector3(-0.575161, -0.846789, 0.149730), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.220142, -0.002708, 0.256121, 0.941240), "pos": Vector3(0.002032, 0.081296, 0.005228), "scale": Vector3(1.000000, 1.000000, 0.999999)},
	"DEF-brow.T.L.003": {"rot": Quaternion(0.296289, -0.164624, 0.852630, -0.397661), "pos": Vector3(-0.629739, -0.909286, 0.064282), "scale": Vector3(1.000001, 0.999999, 1.000001)},
	"DEF-brow.T.R": {"rot": Quaternion(0.087243, -0.317166, 0.326383, 0.886154), "pos": Vector3(-0.561842, -0.910735, -0.085947), "scale": Vector3(1.000001, 0.999997, 1.000001)},
	"DEF-brow.T.R.001": {"rot": Quaternion(0.653797, 0.023199, 0.529410, 0.540126), "pos": Vector3(-0.597473, -0.858054, -0.090092), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.220139, 0.002709, -0.256119, 0.941241), "pos": Vector3(-0.002141, 0.081122, 0.005593), "scale": Vector3(0.999999, 1.000003, 0.999998)},
	"DEF-brow.T.R.003": {"rot": Quaternion(0.866645, 0.424827, 0.198948, 0.169906), "pos": Vector3(-0.634853, -0.911869, 0.009295), "scale": Vector3(1.000001, 0.999998, 1.000001)},
	"DEF-cheek.B.L": {"rot": Quaternion(0.079865, -0.693932, -0.478530, 0.532061), "pos": Vector3(-0.536638, -1.015712, 0.064998), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.652892, 0.000207, 0.079146, 0.753305), "pos": Vector3(-0.003730, 0.106690, 0.004138), "scale": Vector3(0.999998, 1.000005, 0.999997)},
	"DEF-cheek.B.R": {"rot": Quaternion(-0.502855, -0.463254, 0.148333, 0.714514), "pos": Vector3(-0.542366, -1.018603, 0.003444), "scale": Vector3(0.999999, 1.000001, 1.000000)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.652892, -0.000207, -0.079145, 0.753305), "pos": Vector3(0.003720, 0.106726, 0.004766), "scale": Vector3(0.999998, 1.000004, 0.999997)},
	"DEF-cheek.T.L": {"rot": Quaternion(0.966137, -0.047270, 0.172125, -0.186327), "pos": Vector3(-0.540364, -0.899891, 0.144915), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.367915, 0.008668, 0.499027, 0.784561), "pos": Vector3(-0.000776, 0.073392, -0.003439), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.T.R": {"rot": Quaternion(0.255402, 0.236883, 0.936565, 0.038768), "pos": Vector3(-0.561842, -0.910735, -0.085947), "scale": Vector3(1.000000, 1.000001, 0.999999)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.367915, -0.008667, -0.499027, 0.784561), "pos": Vector3(0.000707, 0.073627, -0.003188), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-chin": {"rot": Quaternion(-0.295877, 0.387989, 0.552000, 0.676179), "pos": Vector3(-0.486605, 0.859657, 0.623857), "scale": Vector3(0.999996, 1.000007, 0.999997)},
	"DEF-chin.001": {"rot": Quaternion(-0.531579, -0.000000, 0.000000, 0.847009), "pos": Vector3(-0.000053, 0.019833, 0.001352), "scale": Vector3(1.000006, 0.999997, 0.999997)},
	"DEF-chin.L": {"rot": Quaternion(-0.487964, 0.002501, 0.271544, 0.829547), "pos": Vector3(0.003005, 0.086640, -0.003342), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-chin.R": {"rot": Quaternion(-0.487964, -0.002501, -0.271545, 0.829547), "pos": Vector3(-0.002957, 0.086964, -0.003040), "scale": Vector3(1.000001, 1.000000, 1.000000)},
	"DEF-ear.L": {"rot": Quaternion(0.383520, -0.569331, 0.207678, 0.696882), "pos": Vector3(-0.428827, -0.939985, 0.219440), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L.001": {"rot": Quaternion(0.161678, -0.530392, -0.166263, 0.815415), "pos": Vector3(-0.456555, -0.911583, 0.230705), "scale": Vector3(1.000000, 0.999999, 1.000001)},
	"DEF-ear.L.002": {"rot": Quaternion(0.275223, 0.223147, 0.694741, -0.625934), "pos": Vector3(-0.453674, -0.884411, 0.242522), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L.003": {"rot": Quaternion(-0.535837, 0.003536, -0.193027, 0.821953), "pos": Vector3(0.001137, 0.035476, 0.000177), "scale": Vector3(0.999997, 1.000005, 0.999998)},
	"DEF-ear.L.004": {"rot": Quaternion(0.580433, -0.361987, 0.705675, 0.184623), "pos": Vector3(-0.411682, -0.920164, 0.227534), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-ear.R": {"rot": Quaternion(0.087315, -0.643779, 0.303775, 0.696882), "pos": Vector3(-0.450312, -0.815813, -0.212350), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R.001": {"rot": Quaternion(-0.316504, -0.714188, 0.133437, 0.609882), "pos": Vector3(-0.469249, -0.780793, -0.223530), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-ear.R.002": {"rot": Quaternion(0.823490, 0.493780, 0.207400, -0.187164), "pos": Vector3(-0.460341, -0.757266, -0.239621), "scale": Vector3(0.999999, 1.000002, 0.999999)},
	"DEF-ear.R.003": {"rot": Quaternion(-0.535838, -0.003537, 0.193026, 0.821953), "pos": Vector3(-0.000985, 0.035357, -0.000014), "scale": Vector3(0.999999, 1.000004, 0.999996)},
	"DEF-ear.R.004": {"rot": Quaternion(0.691031, -0.231783, 0.456200, 0.510524), "pos": Vector3(-0.429780, -0.803669, -0.225811), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye.L": {"rot": Quaternion(0.274464, -0.263888, 0.607773, -0.696882), "pos": Vector3(0.542504, -0.070465, -0.970816), "scale": Vector3(1.000000, 0.999999, 1.000001)},
	"DEF-eye.R": {"rot": Quaternion(0.210324, -0.244641, 0.640523, -0.696883), "pos": Vector3(0.570077, -0.132370, -0.900841), "scale": Vector3(1.000001, 1.000001, 1.000000)},
	"DEF-eye_iris.L": {"rot": Quaternion(0.000000, -0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000135, 0.033889, -0.003044), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-eye_iris.R": {"rot": Quaternion(-0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(0.000186, 0.033893, -0.003032), "scale": Vector3(0.999999, 1.000000, 1.000000)},
	"DEF-eye_master.L": {"rot": Quaternion(-0.286233, 0.253925, -0.606587, 0.696882), "pos": Vector3(0.545047, -0.041298, -0.971071), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_master.R": {"rot": Quaternion(-0.198927, 0.256875, -0.639373, 0.696882), "pos": Vector3(0.563565, -0.154010, -0.901499), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.128512, -0.012000, -0.044916, 0.990618), "pos": Vector3(0.002710, 0.070288, 0.001155), "scale": Vector3(1.000000, 0.999999, 0.999999)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.128513, 0.012000, 0.044915, 0.990618), "pos": Vector3(0.003914, 0.070827, -0.006006), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-f_index.02.L": {"rot": Quaternion(0.111573, 0.001199, -0.015073, 0.993641), "pos": Vector3(0.001880, 0.050681, -0.000393), "scale": Vector3(1.000000, 1.001466, 0.998536)},
	"DEF-f_index.02.R": {"rot": Quaternion(-0.129237, -0.004590, 0.014417, 0.991498), "pos": Vector3(0.001677, 0.048418, -0.003641), "scale": Vector3(1.000000, 0.999998, 1.000000)},
	"DEF-f_index.03.L": {"rot": Quaternion(0.230330, 0.009482, 0.007008, 0.973041), "pos": Vector3(0.000595, 0.027873, -0.000591), "scale": Vector3(1.000006, 1.003646, 0.996361)},
	"DEF-f_index.03.R": {"rot": Quaternion(-0.007834, -0.007365, -0.008968, 0.999902), "pos": Vector3(0.001194, 0.027849, -0.002343), "scale": Vector3(1.000000, 0.999997, 1.000000)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.063700, -0.070811, 0.057247, 0.993806), "pos": Vector3(0.003806, 0.072177, -0.000491), "scale": Vector3(0.999999, 0.999999, 1.000000)},
	"DEF-f_middle.01.R": {"rot": Quaternion(0.063701, 0.070811, -0.057248, 0.993806), "pos": Vector3(0.002498, 0.069626, -0.006201), "scale": Vector3(0.999999, 1.000001, 1.000000)},
	"DEF-f_middle.02.L": {"rot": Quaternion(0.128646, 0.025115, -0.027891, 0.990980), "pos": Vector3(0.002101, 0.060023, -0.000253), "scale": Vector3(1.000000, 1.000929, 0.999075)},
	"DEF-f_middle.02.R": {"rot": Quaternion(-0.112145, -0.031156, 0.021046, 0.992980), "pos": Vector3(0.002927, 0.058312, -0.004415), "scale": Vector3(1.000001, 0.999998, 1.000000)},
	"DEF-f_middle.03.L": {"rot": Quaternion(0.221062, -0.025517, 0.009898, 0.974876), "pos": Vector3(0.000398, 0.025088, -0.000406), "scale": Vector3(1.000021, 1.003101, 0.996885)},
	"DEF-f_middle.03.R": {"rot": Quaternion(-0.017632, 0.027135, -0.003598, 0.999470), "pos": Vector3(0.001275, 0.025221, -0.002064), "scale": Vector3(1.000000, 1.000001, 0.999999)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(0.032004, -0.063840, 0.147957, 0.986412), "pos": Vector3(0.004594, 0.074546, -0.001055), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(0.032005, 0.063841, -0.147957, 0.986412), "pos": Vector3(0.000872, 0.069554, -0.004987), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(0.119286, -0.029264, 0.050610, 0.991137), "pos": Vector3(0.001499, 0.044312, -0.000021), "scale": Vector3(1.000001, 1.000613, 0.999389)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(-0.121126, 0.039979, -0.042275, 0.990930), "pos": Vector3(0.002228, 0.043361, -0.003384), "scale": Vector3(1.000000, 0.999993, 1.000000)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(0.212477, -0.030573, 0.021516, 0.976451), "pos": Vector3(0.000126, 0.019573, 0.000041), "scale": Vector3(1.000173, 1.002433, 0.997403)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(-0.026354, 0.034491, -0.013980, 0.998960), "pos": Vector3(0.001306, 0.020180, -0.001512), "scale": Vector3(1.000000, 1.000009, 1.000000)},
	"DEF-f_ring.01.L": {"rot": Quaternion(0.041020, -0.007550, 0.118805, 0.992041), "pos": Vector3(0.004405, 0.073927, -0.001320), "scale": Vector3(0.999999, 0.999999, 1.000000)},
	"DEF-f_ring.01.R": {"rot": Quaternion(0.041020, 0.007550, -0.118805, 0.992041), "pos": Vector3(0.001932, 0.069762, -0.005313), "scale": Vector3(1.000000, 0.999998, 1.000000)},
	"DEF-f_ring.02.L": {"rot": Quaternion(0.119550, -0.000565, 0.006798, 0.992805), "pos": Vector3(0.002110, 0.060210, 0.000016), "scale": Vector3(1.000001, 1.000510, 0.999492)},
	"DEF-f_ring.02.R": {"rot": Quaternion(-0.121369, 0.001798, -0.006544, 0.992584), "pos": Vector3(0.003011, 0.059036, -0.004676), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-f_ring.03.L": {"rot": Quaternion(0.221931, -0.061532, 0.018832, 0.972937), "pos": Vector3(0.000318, 0.023688, -0.000141), "scale": Vector3(1.000209, 1.002754, 0.997043)},
	"DEF-f_ring.03.R": {"rot": Quaternion(-0.016412, 0.064039, -0.003847, 0.997805), "pos": Vector3(0.001393, 0.024251, -0.001926), "scale": Vector3(1.000000, 1.000002, 1.000000)},
	"DEF-foot.L": {"rot": Quaternion(0.927762, -0.139395, -0.100020, -0.331396), "pos": Vector3(-0.000741, 0.255816, 0.000192), "scale": Vector3(0.984643, 1.145630, 1.050668)},
	"DEF-foot.R": {"rot": Quaternion(0.897754, 0.217918, -0.042503, -0.380450), "pos": Vector3(0.001086, 0.256065, 0.000199), "scale": Vector3(1.037985, 1.092046, 1.064960)},
	"DEF-forearm.L": {"rot": Quaternion(0.659819, -0.000970, 0.011405, 0.751337), "pos": Vector3(0.000782, 0.123759, -0.000174), "scale": Vector3(0.950278, 0.819650, 1.306764)},
	"DEF-forearm.L.001": {"rot": Quaternion(0.006771, -0.219566, 0.000493, 0.975574), "pos": Vector3(-0.000119, 0.087230, -0.004269), "scale": Vector3(1.042136, 0.998088, 0.958005)},
	"DEF-forearm.R": {"rot": Quaternion(0.685022, -0.009598, 0.001528, 0.728458), "pos": Vector3(-0.000422, 0.123256, 0.000657), "scale": Vector3(0.948831, 0.795222, 1.338081)},
	"DEF-forearm.R.001": {"rot": Quaternion(0.010500, -0.054846, -0.002563, 0.998436), "pos": Vector3(0.000292, 0.088475, -0.001142), "scale": Vector3(1.037318, 1.037318, 1.037318)},
	"DEF-forehead.L": {"rot": Quaternion(0.071629, -0.044664, 0.939448, -0.332132), "pos": Vector3(-0.652079, -0.875141, 0.069132), "scale": Vector3(1.000001, 1.000001, 1.000001)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.189804, -0.059474, 0.942755, -0.267677), "pos": Vector3(-0.639511, -0.860332, 0.109835), "scale": Vector3(1.000006, 0.999989, 1.000006)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.452411, 0.114607, 0.812030, -0.350423), "pos": Vector3(-0.595382, -0.820424, 0.153716), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-forehead.R": {"rot": Quaternion(0.938771, 0.337903, -0.029101, 0.060688), "pos": Vector3(-0.658054, -0.878159, 0.004906), "scale": Vector3(0.999999, 1.000002, 0.999999)},
	"DEF-forehead.R.001": {"rot": Quaternion(0.951913, 0.280900, 0.091312, 0.081352), "pos": Vector3(-0.653322, -0.867305, -0.038613), "scale": Vector3(1.000004, 0.999993, 1.000004)},
	"DEF-forehead.R.002": {"rot": Quaternion(0.853903, 0.360483, 0.360201, -0.105626), "pos": Vector3(-0.618354, -0.832022, -0.093209), "scale": Vector3(1.000001, 0.999999, 1.000001)},
	"DEF-hand.L": {"rot": Quaternion(-0.164730, -0.215116, -0.236000, 0.933217), "pos": Vector3(-0.002027, 0.087334, -0.005195), "scale": Vector3(0.995298, 0.995298, 0.995298)},
	"DEF-hand.R": {"rot": Quaternion(0.106997, -0.057915, -0.584506, 0.802216), "pos": Vector3(-0.000375, 0.085277, -0.002890), "scale": Vector3(1.029580, 1.029580, 1.029580)},
	"DEF-jaw": {"rot": Quaternion(-0.064530, 0.543909, 0.399253, 0.735252), "pos": Vector3(-0.449475, 0.815205, 0.600749), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw.L": {"rot": Quaternion(0.545174, 0.590242, 0.042049, 0.593828), "pos": Vector3(-0.488809, 0.772516, 0.425168), "scale": Vector3(1.000000, 1.000002, 1.000000)},
	"DEF-jaw.L.001": {"rot": Quaternion(-0.300643, 0.000699, 0.160882, 0.940069), "pos": Vector3(0.000078, 0.061781, -0.005469), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-jaw.R": {"rot": Quaternion(0.318107, 0.734519, -0.160944, 0.577397), "pos": Vector3(-0.511819, 0.643538, 0.636528), "scale": Vector3(1.000000, 1.000002, 1.000000)},
	"DEF-jaw.R.001": {"rot": Quaternion(-0.300645, -0.000699, -0.160883, 0.940068), "pos": Vector3(0.000279, 0.062067, -0.005437), "scale": Vector3(1.000000, 0.999999, 0.999999)},
	"DEF-jaw_master": {"rot": Quaternion(0.243137, 0.659894, 0.140638, 0.696882), "pos": Vector3(-0.500314, 0.708027, 0.530848), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.L": {"rot": Quaternion(-0.147259, -0.219681, 0.252100, 0.930860), "pos": Vector3(0.567570, -0.055092, -1.005478), "scale": Vector3(1.000024, 0.999955, 1.000024)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.106860, -0.017453, -0.129189, 0.985691), "pos": Vector3(0.000130, 0.009088, -0.000447), "scale": Vector3(0.999970, 1.000059, 0.999970)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.244336, -0.025404, -0.152460, 0.957293), "pos": Vector3(0.000098, 0.011803, -0.000232), "scale": Vector3(1.000006, 0.999992, 1.000001)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.022250, -0.014030, -0.329846, 0.943668), "pos": Vector3(0.000247, 0.013820, 0.000506), "scale": Vector3(1.000002, 0.999993, 1.000005)},
	"DEF-lid.B.R": {"rot": Quaternion(-0.254350, -0.231455, 0.923785, 0.168393), "pos": Vector3(0.587153, -0.132706, -0.931005), "scale": Vector3(1.000000, 1.000001, 0.999999)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.106855, 0.017452, 0.129192, 0.985691), "pos": Vector3(-0.000162, 0.009029, -0.000452), "scale": Vector3(1.000005, 0.999988, 1.000006)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.244342, 0.025406, 0.152454, 0.957293), "pos": Vector3(-0.000176, 0.011762, -0.000222), "scale": Vector3(0.999993, 1.000014, 0.999995)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.022245, 0.014029, 0.329840, 0.943670), "pos": Vector3(-0.000337, 0.013839, 0.000509), "scale": Vector3(1.000017, 0.999961, 1.000020)},
	"DEF-lid.T.L": {"rot": Quaternion(0.449357, 0.107953, -0.683215, 0.565369), "pos": Vector3(0.561769, -0.017664, -0.995631), "scale": Vector3(0.999978, 1.000044, 0.999978)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.143594, 0.034855, -0.359356, 0.921428), "pos": Vector3(-0.000142, 0.010050, 0.000602), "scale": Vector3(1.000003, 0.999970, 1.000026)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.170144, 0.033704, -0.199069, 0.964514), "pos": Vector3(0.000395, 0.015190, 0.000272), "scale": Vector3(0.999992, 1.000015, 0.999992)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.245823, 0.000164, -0.316581, 0.916159), "pos": Vector3(0.000135, 0.010486, -0.000216), "scale": Vector3(1.000004, 0.999992, 1.000005)},
	"DEF-lid.T.R": {"rot": Quaternion(0.006926, -0.472044, -0.530640, 0.703951), "pos": Vector3(0.587407, -0.171464, -0.925377), "scale": Vector3(0.999970, 1.000060, 0.999970)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.143589, -0.034859, 0.359365, 0.921425), "pos": Vector3(0.000183, 0.009992, 0.000564), "scale": Vector3(1.000005, 0.999958, 1.000038)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.170140, -0.033700, 0.199035, 0.964521), "pos": Vector3(-0.000477, 0.015120, 0.000295), "scale": Vector3(1.000007, 0.999989, 1.000004)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.245830, -0.000169, 0.316603, 0.916150), "pos": Vector3(-0.000199, 0.010510, -0.000180), "scale": Vector3(0.999989, 1.000030, 0.999982)},
	"DEF-lip.B.L": {"rot": Quaternion(-0.322285, -0.716179, 0.531989, 0.316556), "pos": Vector3(-0.542211, 0.849875, 0.612328), "scale": Vector3(1.000006, 0.999989, 1.000006)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.085858, 0.029633, 0.159587, 0.982997), "pos": Vector3(-0.000496, 0.017161, 0.000188), "scale": Vector3(0.999988, 1.000024, 0.999987)},
	"DEF-lip.B.R": {"rot": Quaternion(-0.851956, 0.167015, 0.390385, -0.306392), "pos": Vector3(-0.542211, 0.849875, 0.612328), "scale": Vector3(1.000002, 0.999998, 1.000001)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.085868, -0.029636, -0.159581, 0.982997), "pos": Vector3(0.000484, 0.017197, 0.000304), "scale": Vector3(0.999995, 1.000010, 0.999996)},
	"DEF-lip.T.L": {"rot": Quaternion(-0.373976, -0.796012, 0.444386, 0.170378), "pos": Vector3(-0.557503, 0.844273, 0.607394), "scale": Vector3(0.999999, 1.000002, 0.999999)},
	"DEF-lip.T.L.001": {"rot": Quaternion(0.000450, -0.081712, 0.194750, 0.977443), "pos": Vector3(-0.000028, 0.018150, 0.000586), "scale": Vector3(0.999998, 1.000002, 0.999999)},
	"DEF-lip.T.R": {"rot": Quaternion(-0.823269, 0.022999, 0.366673, -0.432725), "pos": Vector3(-0.557503, 0.844273, 0.607394), "scale": Vector3(1.000003, 0.999994, 1.000003)},
	"DEF-lip.T.R.001": {"rot": Quaternion(0.000455, 0.081711, -0.194746, 0.977444), "pos": Vector3(0.000012, 0.018102, 0.000704), "scale": Vector3(0.999993, 1.000014, 0.999993)},
	"DEF-nose": {"rot": Quaternion(0.731042, 0.125685, 0.662905, -0.101679), "pos": Vector3(-0.600944, -0.946919, 0.035939), "scale": Vector3(1.000005, 0.999989, 1.000005)},
	"DEF-nose.001": {"rot": Quaternion(-0.143635, -0.000000, 0.000000, 0.989631), "pos": Vector3(0.000080, 0.027657, -0.002068), "scale": Vector3(0.999993, 1.000014, 0.999993)},
	"DEF-nose.002": {"rot": Quaternion(0.086844, 0.133450, -0.725915, -0.669102), "pos": Vector3(0.593984, -0.159294, -0.974012), "scale": Vector3(0.999994, 1.000014, 0.999993)},
	"DEF-nose.003": {"rot": Quaternion(0.257617, -0.000000, -0.000001, 0.966247), "pos": Vector3(0.000064, 0.016705, -0.000475), "scale": Vector3(1.000012, 0.999979, 1.000008)},
	"DEF-nose.004": {"rot": Quaternion(0.711944, 0.209732, 0.641290, -0.194668), "pos": Vector3(-0.565477, -1.014032, 0.036311), "scale": Vector3(0.999995, 1.000011, 0.999995)},
	"DEF-nose.L": {"rot": Quaternion(-0.000047, -0.177226, 0.008007, 0.984138), "pos": Vector3(-0.004066, 0.053897, 0.002889), "scale": Vector3(0.999997, 1.000004, 0.999998)},
	"DEF-nose.L.001": {"rot": Quaternion(0.215032, 0.022803, 0.805856, -0.551214), "pos": Vector3(0.559645, -0.143117, -0.963983), "scale": Vector3(0.999999, 1.000002, 0.999999)},
	"DEF-nose.R": {"rot": Quaternion(-0.000049, 0.177226, -0.008005, 0.984138), "pos": Vector3(0.003826, 0.053978, 0.003161), "scale": Vector3(1.000003, 0.999994, 1.000003)},
	"DEF-nose.R.001": {"rot": Quaternion(-0.045737, -0.244850, 0.464808, -0.849653), "pos": Vector3(0.563273, -0.182102, -0.965953), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.01.L": {"rot": Quaternion(-0.000000, -0.000001, 0.000000, 1.000000), "pos": Vector3(-0.000000, -0.000001, -0.000000), "scale": Vector3(1.000000, 1.000001, 1.000001)},
	"DEF-palm.01.R": {"rot": Quaternion(0.000001, 0.000001, -0.000001, 1.000000), "pos": Vector3(0.000000, -0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.02.L": {"rot": Quaternion(-0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000001, -0.000002, -0.000000), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-palm.02.R": {"rot": Quaternion(-0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(0.000001, 0.000000, -0.000000), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-palm.03.L": {"rot": Quaternion(-0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000001, -0.000001, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.03.R": {"rot": Quaternion(-0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(0.999999, 1.000000, 1.000000)},
	"DEF-palm.04.L": {"rot": Quaternion(0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000000, -0.000001, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.04.R": {"rot": Quaternion(0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(0.000000, -0.000001, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-pelvis.L": {"rot": Quaternion(-0.070780, -0.213007, 0.715695, -0.661361), "pos": Vector3(0.158032, -0.162108, -0.545513), "scale": Vector3(0.999159, 1.000800, 1.000043)},
	"DEF-pelvis.R": {"rot": Quaternion(-0.580877, -0.125271, -0.457701, 0.661362), "pos": Vector3(-0.170264, -0.170220, -0.539326), "scale": Vector3(1.000845, 0.999205, 0.999951)},
	"DEF-shin.L": {"rot": Quaternion(0.920750, -0.068866, 0.252444, 0.289394), "pos": Vector3(0.000868, 0.247847, 0.001017), "scale": Vector3(1.089432, 0.823663, 1.116436)},
	"DEF-shin.L.001": {"rot": Quaternion(-0.000185, 0.167960, -0.000374, 0.985794), "pos": Vector3(-0.000463, 0.255816, 0.000299), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-shin.R": {"rot": Quaternion(0.854935, 0.162939, -0.412791, 0.268591), "pos": Vector3(-0.000578, 0.248025, 0.001292), "scale": Vector3(1.068400, 0.861783, 1.087111)},
	"DEF-shin.R.001": {"rot": Quaternion(-0.000197, -0.217044, 0.000424, 0.976162), "pos": Vector3(0.000711, 0.256066, 0.000494), "scale": Vector3(0.999999, 1.000001, 0.999999)},
	"DEF-shoulder.L": {"rot": Quaternion(0.243117, 0.266175, -0.628155, 0.689541), "pos": Vector3(0.017942, -0.393854, -0.797885), "scale": Vector3(0.999800, 0.999732, 1.000468)},
	"DEF-shoulder.R": {"rot": Quaternion(-0.243117, -0.266175, -0.628155, 0.689541), "pos": Vector3(0.044071, 0.337505, -0.797824), "scale": Vector3(0.999800, 0.999732, 1.000468)},
	"DEF-spine": {"rot": Quaternion(0.740155, -0.670304, 0.051508, -0.014488), "pos": Vector3(0.007964, -0.011320, 0.372027), "scale": Vector3(1.086875, 1.073832, 1.073832)},
	"DEF-spine.001": {"rot": Quaternion(-0.289051, -0.001312, -0.005122, 0.957299), "pos": Vector3(-0.000000, 0.148366, 0.000001), "scale": Vector3(1.085055, 0.849369, 1.085055)},
	"DEF-spine.002": {"rot": Quaternion(-0.234918, -0.003959, 0.006473, 0.971986), "pos": Vector3(-0.000000, 0.140026, -0.000003), "scale": Vector3(0.856738, 1.097678, 0.916700)},
	"DEF-spine.003": {"rot": Quaternion(-0.078265, 0.000743, -0.001150, 0.996932), "pos": Vector3(-0.000000, 0.115107, 0.000001), "scale": Vector3(0.990072, 0.959137, 0.993836)},
	"DEF-spine.004": {"rot": Quaternion(0.223806, -0.001176, 0.000497, 0.974633), "pos": Vector3(-0.000000, 0.106382, -0.000001), "scale": Vector3(0.999467, 1.000916, 0.999618)},
	"DEF-spine.005": {"rot": Quaternion(-0.030711, 0.000010, -0.000445, 0.999528), "pos": Vector3(0.000001, 0.067644, 0.000000), "scale": Vector3(0.999938, 1.000123, 0.999937)},
	"DEF-spine.006": {"rot": Quaternion(-0.032653, -0.001150, -0.000022, 0.999466), "pos": Vector3(-0.000001, 0.067497, -0.000001), "scale": Vector3(0.915334, 0.914441, 0.915329)},
	"DEF-teeth.B": {"rot": Quaternion(0.243137, -0.255535, -0.624453, 0.696882), "pos": Vector3(-0.535237, 0.156069, -0.948363), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-teeth.T": {"rot": Quaternion(0.243137, -0.255533, -0.624453, 0.696882), "pos": Vector3(-0.555674, 0.161786, -0.960726), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-temple.L": {"rot": Quaternion(0.697219, 0.219893, 0.590588, -0.341670), "pos": Vector3(-0.531592, -0.818935, 0.160850), "scale": Vector3(1.000001, 0.999999, 1.000001)},
	"DEF-temple.R": {"rot": Quaternion(0.660687, 0.354334, 0.623984, -0.220419), "pos": Vector3(-0.556909, -0.831717, -0.111282), "scale": Vector3(1.000001, 0.999999, 1.000000)},
	"DEF-thigh.L": {"rot": Quaternion(0.064754, 0.413837, 0.616312, 0.666862), "pos": Vector3(-0.055841, -0.361450, 0.604412), "scale": Vector3(0.949902, 0.890702, 0.943121)},
	"DEF-thigh.L.001": {"rot": Quaternion(-0.000134, -0.197129, 0.000080, 0.980378), "pos": Vector3(0.000377, 0.247827, 0.001206), "scale": Vector3(1.000001, 1.000000, 0.999999)},
	"DEF-thigh.R": {"rot": Quaternion(0.819836, -0.503726, 0.270787, 0.028335), "pos": Vector3(-0.075119, -0.521238, 0.340248), "scale": Vector3(0.944813, 0.900638, 0.937739)},
	"DEF-thigh.R.001": {"rot": Quaternion(-0.000115, 0.293848, -0.000010, 0.955852), "pos": Vector3(0.000241, 0.248002, 0.001338), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-thumb.01.L": {"rot": Quaternion(-0.064850, 0.708030, 0.171975, 0.681845), "pos": Vector3(-0.000788, -0.002145, 0.013180), "scale": Vector3(0.999999, 1.000000, 1.000000)},
	"DEF-thumb.01.R": {"rot": Quaternion(-0.064849, -0.708029, -0.171976, 0.681846), "pos": Vector3(-0.000723, -0.003579, 0.014136), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.041549, 0.012233, -0.027410, 0.998685), "pos": Vector3(-0.002325, 0.083406, 0.000436), "scale": Vector3(1.000000, 1.000001, 1.000002)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.041548, -0.012233, 0.027410, 0.998686), "pos": Vector3(-0.008045, 0.085721, -0.003273), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-thumb.03.L": {"rot": Quaternion(-0.098441, -0.015687, -0.022152, 0.994773), "pos": Vector3(-0.000788, 0.030182, 0.000523), "scale": Vector3(1.000000, 1.000003, 0.999999)},
	"DEF-thumb.03.R": {"rot": Quaternion(-0.098439, 0.015687, 0.022152, 0.994773), "pos": Vector3(-0.002953, 0.031179, -0.001168), "scale": Vector3(1.000000, 0.999999, 1.000001)},
	"DEF-toe.L": {"rot": Quaternion(-0.000014, 0.982282, -0.187407, 0.000053), "pos": Vector3(-0.000003, 0.136155, 0.000001), "scale": Vector3(0.999415, 1.120372, 0.912702)},
	"DEF-toe.R": {"rot": Quaternion(-0.000006, 0.982283, -0.187406, 0.000052), "pos": Vector3(-0.000061, 0.136158, 0.000008), "scale": Vector3(0.999543, 1.068000, 0.943883)},
	"DEF-tongue": {"rot": Quaternion(0.737327, 0.375845, -0.560339, 0.033314), "pos": Vector3(-0.528735, 0.830022, 0.601691), "scale": Vector3(0.999999, 1.000001, 1.000000)},
	"DEF-tongue.001": {"rot": Quaternion(-0.179218, -0.000000, -0.000000, 0.983809), "pos": Vector3(0.000000, 0.024607, 0.001751), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-tongue.002": {"rot": Quaternion(-0.355452, -0.000000, 0.000000, 0.934694), "pos": Vector3(0.000040, 0.030701, 0.002894), "scale": Vector3(0.999996, 1.000006, 0.999997)},
	"DEF-upper_arm.L": {"rot": Quaternion(0.420965, 0.551722, -0.719994, -0.000642), "pos": Vector3(0.131062, -0.361493, -0.820426), "scale": Vector3(1.129052, 0.755380, 1.163465)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(0.001267, -0.002940, 0.006493, 0.999974), "pos": Vector3(-0.000822, 0.123265, 0.000140), "scale": Vector3(0.996098, 0.996098, 0.996098)},
	"DEF-upper_arm.R": {"rot": Quaternion(-0.668033, -0.427607, -0.022063, 0.608603), "pos": Vector3(0.161180, 0.326551, -0.820553), "scale": Vector3(1.128844, 0.748808, 1.174374)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(-0.004927, -0.008097, -0.003591, 0.999949), "pos": Vector3(0.000460, 0.122746, -0.000555), "scale": Vector3(0.995962, 0.995962, 0.995962)},
	"MCH-eye.L": {"rot": Quaternion(0.002290, -0.000001, 0.022724, 0.999739), "pos": Vector3(0.000000, -0.036917, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"MCH-eye.R": {"rot": Quaternion(0.002290, 0.000001, -0.022724, 0.999739), "pos": Vector3(-0.000000, -0.036917, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"MCH-jaw_master_bottom": {"rot": Quaternion(0.956095, -0.000000, 0.000000, 0.293056), "pos": Vector3(-0.000000, 0.010986, 0.066326), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"MCH-jaw_master_top": {"rot": Quaternion(0.956095, -0.000000, 0.000000, 0.293055), "pos": Vector3(-0.000000, 0.010986, 0.066326), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"MCH-spine": {"rot": Quaternion(-0.785633, 0.000000, 0.000000, 0.618692), "pos": Vector3(0.000000, -0.105659, 0.003599), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"MCH-spine.001": {"rot": Quaternion(-0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000000, -0.065223, 0.126200), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"MCH-spine.002": {"rot": Quaternion(-0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000053, -0.065453, 0.145214), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"MCH-spine.003": {"rot": Quaternion(-0.641567, -0.000000, -0.000000, 0.767067), "pos": Vector3(0.000058, 0.114779, 0.000981), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"MCH-thigh_tweak.L": {"rot": Quaternion(0.943991, 0.002330, -0.000910, 0.329961), "pos": Vector3(0.102390, 0.069326, 0.018330), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"MCH-thigh_tweak.R": {"rot": Quaternion(0.943991, -0.002345, 0.000916, 0.329961), "pos": Vector3(-0.102390, 0.069326, 0.018330), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"MCH-torso.parent": {"rot": Quaternion(-0.707107, 0.000000, 0.000000, 0.707107), "pos": Vector3(0.000000, 1.123403, -0.006307), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-breast.L": {"rot": Quaternion(-0.024750, 0.404944, 0.913998, 0.003777), "pos": Vector3(0.090529, 0.101775, -0.048059), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-breast.R": {"rot": Quaternion(-0.024750, -0.404944, -0.913999, 0.003777), "pos": Vector3(-0.090529, 0.101775, -0.048059), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-ear.L": {"rot": Quaternion(0.013792, -0.098521, -0.078542, 0.991935), "pos": Vector3(0.136241, -0.016288, 0.054135), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-ear.R": {"rot": Quaternion(0.013792, 0.098521, 0.078542, 0.991935), "pos": Vector3(-0.136241, -0.016288, 0.054135), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-eye.L": {"rot": Quaternion(0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, -0.036917, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-eye.R": {"rot": Quaternion(0.000000, -0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, -0.036917, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-face": {"rot": Quaternion(-0.022897, -0.000000, -0.000000, 0.999738), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-jaw_master": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-nose_master": {"rot": Quaternion(-0.000000, 0.705846, 0.708365, 0.000000), "pos": Vector3(-0.000000, -0.038604, 0.201443), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-palm.01.L": {"rot": Quaternion(0.012483, 0.735519, 0.073815, 0.673355), "pos": Vector3(-0.001420, 0.022492, 0.012831), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-palm.01.R": {"rot": Quaternion(0.012482, -0.735520, -0.073815, 0.673355), "pos": Vector3(0.004848, 0.023238, 0.015129), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-palm.02.L": {"rot": Quaternion(-0.003358, 0.740178, -0.008756, 0.672345), "pos": Vector3(-0.005603, 0.026337, -0.001451), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-palm.02.R": {"rot": Quaternion(-0.003358, -0.740178, 0.008756, 0.672345), "pos": Vector3(0.007829, 0.025958, 0.001737), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-palm.03.L": {"rot": Quaternion(-0.026702, 0.705052, -0.051861, 0.706752), "pos": Vector3(-0.007151, 0.026422, -0.014753), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-palm.03.R": {"rot": Quaternion(-0.026702, -0.705052, 0.051861, 0.706752), "pos": Vector3(0.007846, 0.024891, -0.011359), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-palm.04.L": {"rot": Quaternion(-0.035085, 0.741244, -0.079435, 0.665594), "pos": Vector3(-0.007387, 0.024741, -0.027529), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-palm.04.R": {"rot": Quaternion(-0.035085, -0.741244, 0.079435, 0.665594), "pos": Vector3(0.006398, 0.022046, -0.024260), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-pelvis.L": {"rot": Quaternion(-0.201099, -0.901563, -0.266767, 0.274917), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-pelvis.R": {"rot": Quaternion(-0.201099, 0.901563, 0.266767, 0.274916), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-shoulder.L": {"rot": Quaternion(-0.424921, -0.424921, -0.565192, 0.565192), "pos": Vector3(0.031147, 0.116327, 0.001456), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-shoulder.R": {"rot": Quaternion(-0.424921, 0.424921, 0.565192, 0.565192), "pos": Vector3(-0.031147, 0.116327, 0.001455), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-spine": {"rot": Quaternion(-0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, -0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-spine.003": {"rot": Quaternion(0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-spine.004": {"rot": Quaternion(0.230553, -0.000100, 0.000434, 0.973060), "pos": Vector3(0.000060, 0.106368, -0.001678), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-spine.005": {"rot": Quaternion(-0.030990, 0.000011, -0.000446, 0.999520), "pos": Vector3(0.000000, 0.067644, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-spine.006": {"rot": Quaternion(-0.012174, 0.000000, -0.000000, 0.999926), "pos": Vector3(-0.000000, 0.067500, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-teeth.B": {"rot": Quaternion(0.884117, 0.000000, -0.000000, 0.467266), "pos": Vector3(-0.000000, 0.146239, -0.054980), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-teeth.T": {"rot": Quaternion(-0.705847, -0.000000, -0.000000, 0.708365), "pos": Vector3(-0.000000, -0.049155, 0.200425), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.L.002": {"rot": Quaternion(0.151275, 0.122594, 0.013618, 0.980766), "pos": Vector3(0.003724, 0.117702, 0.006071), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.L.004": {"rot": Quaternion(-0.112936, -0.002859, 0.232458, 0.966023), "pos": Vector3(-0.000563, 0.205566, 0.004971), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.R.002": {"rot": Quaternion(0.151275, -0.122593, -0.013617, 0.980766), "pos": Vector3(-0.004019, 0.117289, 0.006321), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.R.004": {"rot": Quaternion(-0.112936, 0.002859, -0.232457, 0.966023), "pos": Vector3(-0.000064, 0.205565, 0.005002), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"eye_master.L": {"rot": Quaternion(0.021752, 0.705442, 0.707958, 0.025959), "pos": Vector3(0.058004, 0.036022, 0.167555), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"eye_master.R": {"rot": Quaternion(0.021752, -0.705442, -0.707958, 0.025958), "pos": Vector3(-0.058004, 0.036022, 0.167555), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"jaw_master": {"rot": Quaternion(0.956095, -0.000000, 0.000000, 0.293056), "pos": Vector3(-0.000000, 0.010987, 0.066326), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"spine_fk": {"rot": Quaternion(0.902277, -0.000000, -0.000000, 0.431156), "pos": Vector3(0.000000, 0.000000, -0.016157), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"spine_fk.001": {"rot": Quaternion(0.785633, -0.000000, -0.000000, 0.618692), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"spine_fk.002": {"rot": Quaternion(0.641567, 0.000000, 0.000000, 0.767067), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"spine_fk.003": {"rot": Quaternion(0.579213, 0.000000, 0.000000, 0.815176), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"thigh_tweak.L": {"rot": Quaternion(0.000000, -0.000000, -0.000000, 1.000000), "pos": Vector3(-0.006017, 0.002165, -0.000270), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"thigh_tweak.R": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.006017, 0.002165, -0.000270), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"torso": {"rot": Quaternion(-0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"tweak_spine": {"rot": Quaternion(0.000000, -0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, -0.148370, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"tweak_spine.003": {"rot": Quaternion(-0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
}


## Postura base (dicionario osso -> {"rot","pos"}) para o palco aplicar.
func base_pose() -> Dictionary:
	return BASE_POSE


## Parceiro masculino na pose (delta sobre o repouso do male.glb,
## medido no hibana_ride.blend, frame base 231): 177 ossos (171 DEF + 6 nao-DEF
## com peso de pele). O no do modelo fica na identidade — o
## deslocamento relativo a Hibana esta nos locais dos ossos.
## DESVIO DELIBERADO (2026-12-10, Fidelidade V30): o DEF-spine dele foi
## levantado (+0,214 m em Y, +0,101 m em X, rotacao intacta) porque na
## fonte a pelve dele esta 393 mm da ancora vaginal e a peca (237 mm)
## nao alcanca os dois lados — sem isso a peca nao conecta nele nem
## entra nela (base->pelve 279 mm, ponta a 242 mm da ancora). Padrao do
## fix da amazon (be832c2, +0,200 m). A BASE_POSE dela nao foi tocada.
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
	"DEF-foot.R": {"rot": Quaternion(-0.218841, -0.217516, -0.019664, 0.951004), "pos": Vector3(0.004538, 0.268661, 0.011147), "scale": Vector3(0.869381, 1.181597, 1.075255)},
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
	"DEF-pelvis.L": {"rot": Quaternion(0.386819, 0.454582, 0.546396, 0.587518), "pos": Vector3(0.347567, -0.356660, -0.765832), "scale": Vector3(1.034000, 1.034000, 1.034000)},
	"DEF-pelvis.R": {"rot": Quaternion(0.257050, 0.726005, 0.248324, 0.587518), "pos": Vector3(-0.141559, -0.269817, -0.861201), "scale": Vector3(1.034000, 1.034000, 1.034000)},
	"DEF-shin.L": {"rot": Quaternion(0.719552, -0.158359, 0.160535, 0.656808), "pos": Vector3(0.000001, 0.198956, 0.000000), "scale": Vector3(1.116506, 0.763761, 1.270540)},
	"DEF-shin.L.001": {"rot": Quaternion(-0.008762, 0.274749, -0.002312, 0.961473), "pos": Vector3(0.000161, 0.268814, 0.004367), "scale": Vector3(0.996687, 0.999704, 1.004253)},
	"DEF-shin.R": {"rot": Quaternion(0.542905, 0.196028, -0.095420, 0.811001), "pos": Vector3(0.000001, 0.198956, -0.000001), "scale": Vector3(1.218653, 0.827928, 1.075848)},
	"DEF-shin.R.001": {"rot": Quaternion(-0.007261, -0.215690, 0.001116, 0.976434), "pos": Vector3(-0.000291, 0.268690, 0.008057), "scale": Vector3(1.004276, 0.999561, 0.996575)},
	"DEF-shoulder.L": {"rot": Quaternion(0.107667, -0.093252, 0.639344, 0.755613), "pos": Vector3(-0.130763, -0.624137, -0.873969), "scale": Vector3(1.149140, 1.154134, 1.149142)},
	"DEF-shoulder.R": {"rot": Quaternion(-0.107667, 0.093252, 0.639344, 0.755613), "pos": Vector3(0.078215, 0.589928, -0.876296), "scale": Vector3(1.149140, 1.154133, 1.149142)},
	"DEF-spine": {"rot": Quaternion(0.366339, 0.333831, 0.631750, 0.596024), "pos": Vector3(-0.020517, -0.008014, 0.235631), "scale": Vector3(1.034000, 1.034000, 1.034000)},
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
	"DEF-thigh.L": {"rot": Quaternion(0.725201, 0.482870, -0.205007, 0.445973), "pos": Vector3(0.079649, 0.075817, 0.019652), "scale": Vector3(1.046134, 0.988273, 1.046135)},
	"DEF-thigh.L.001": {"rot": Quaternion(0.000000, -0.196753, 0.000000, 0.980453), "pos": Vector3(0.000000, 0.198956, 0.000001), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-thigh.R": {"rot": Quaternion(0.816277, -0.281601, 0.094473, 0.495447), "pos": Vector3(-0.079649, 0.075817, 0.019652), "scale": Vector3(0.954090, 1.188154, 0.954090)},
	"DEF-thigh.R.001": {"rot": Quaternion(0.000000, 0.221310, 0.000000, 0.975203), "pos": Vector3(0.000000, 0.198956, 0.000001), "scale": Vector3(1.000000, 0.999999, 1.000001)},
	"DEF-thumb.01.L": {"rot": Quaternion(-0.067277, 0.697162, 0.168102, 0.693672), "pos": Vector3(-0.000205, 0.000185, 0.011036), "scale": Vector3(1.036031, 1.066290, 0.890382)},
	"DEF-thumb.01.R": {"rot": Quaternion(-0.073883, -0.702651, -0.161899, 0.688920), "pos": Vector3(-0.002052, -0.001215, 0.008842), "scale": Vector3(1.049969, 1.001351, 0.947512)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.190993, 0.015458, -0.031239, 0.980972), "pos": Vector3(0.005855, 0.081119, -0.004651), "scale": Vector3(0.998625, 0.967239, 1.033600)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.196071, -0.013290, 0.026132, 0.980151), "pos": Vector3(-0.010514, 0.080657, 0.000946), "scale": Vector3(0.992623, 1.013339, 0.994174)},
	"DEF-thumb.03.L": {"rot": Quaternion(0.058720, -0.020009, -0.018685, 0.997899), "pos": Vector3(0.000897, 0.029464, -0.001159), "scale": Vector3(0.989084, 0.991271, 1.019405)},
	"DEF-thumb.03.R": {"rot": Quaternion(0.057711, 0.018049, 0.019753, 0.997975), "pos": Vector3(-0.002626, 0.029391, 0.000067), "scale": Vector3(0.982756, 1.004259, 1.012755)},
	"DEF-toe.L": {"rot": Quaternion(-0.012208, 0.999819, 0.014537, 0.001592), "pos": Vector3(-0.009894, 0.101192, 0.024895), "scale": Vector3(0.998338, 0.857764, 1.128838)},
	"DEF-toe.R": {"rot": Quaternion(0.007487, 0.996907, -0.078192, -0.002652), "pos": Vector3(0.006932, 0.101123, 0.024327), "scale": Vector3(0.999327, 0.848868, 1.132978)},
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
## DESVIO DELIBERADO (2026-12-10, Fidelidade V30): o "root" foi
## re-mirado (59,4 deg) para o eixo passar pela ancora vaginal — na
## fonte a peca aponta para o lado (+X, horizontal), fora dela em
## todas as fases do ciclo. A escala (ereta) e a dobra da haste nao
## foram tocadas; so rotacao + posicao do root. A BASE_POSE dela nao
## foi tocada.
## DESVIO DELIBERADO (2026-12-10, Fidelidade V30, V-VAL-24): a rotacao
## de "DEF-Bone.001" foi girada 94,1 deg para a glande seguir a direcao
## f25 = slerp(canal, tronco, 0,25) em t0: (-0,652; 0,758; 0,020). A
## varredura de direcoes fixas (vval24_sweep3.gd, HEAD 2f65863, GLB v7)
## mostrou que f25 poe o apex DENTRO em 3 das 4 fases (ph 0,25/0,5/0,75)
## e apex+meio DENTRO nos dois quadros neutros (ph 0,25/0,75) — o unico
## candidato com os dois pontos dentro nos neutros — com pior apex
## +17,4 mm em ph 0,0 (topo do quique, onde a haste tambem sai:
## V-VAL-17, nao V-VAL-24) e menor soma de saidas (32,4 mm) entre os 8
## candidatos. O quaternio foi resolvido por iteracao em malha fechada
## (vval24_rot.gd, erro final 0,48 deg): a cadeia tem escalas
## nao-uniformes (G_pai 0,92/0,59/0,83) e a composicao analitica por
## quaternio erra ~8 deg e por bases ~21 deg — a iteracao anterior
## (meio-termo, 98 deg, nao commitada) media +3,4 mm onde previa -9,4.
## A glande (prim1, 990 verts, 100% DEF-Bone.001) e rigida a esse osso:
## girar a rotacao local gira a glande como corpo rigido em torno da
## origem do osso — a haste (DEF-Bone->.002->.001), a base, a escala e
## todos os numeros de engajamento do fix 12a75ce ficam intactos. So a
## rotacao de DEF-Bone.001 muda; "Bone.001"/"ORG-Bone.001" nao carregam
## malha. O fix estrutural continua sendo o V-VAL-16 (canal desenho+rig).
const PENIS_BASE_POSE := {
	"Bone": {"rot": Quaternion(0.106102, 0.129582, 0.985815, -0.010904), "pos": Vector3(-0.015890, 0.001986, -0.025532), "scale": Vector3(1.259852, 0.829683, 1.191709)},
	"Bone.001": {"rot": Quaternion(-0.056578, -0.024395, 0.091553, 0.993892), "pos": Vector3(0.005590, 0.139135, -0.004967), "scale": Vector3(1.148128, 1.312626, 1.148244)},
	"Bone.002": {"rot": Quaternion(-0.035554, -0.060010, -0.014028, 0.997466), "pos": Vector3(0.006540, 0.130573, 0.007187), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-Bone": {"rot": Quaternion(0.100977, 0.172183, 0.979613, 0.022693), "pos": Vector3(-0.015890, 0.001986, -0.025531), "scale": Vector3(1.278381, 0.805956, 1.209559)},
	"DEF-Bone.001": {"rot": Quaternion(0.557561, 0.195254, -0.287969, 0.753708), "pos": Vector3(-0.002323, 0.137781, 0.013143), "scale": Vector3(1.220820, 1.278494, 1.167553)},
	"DEF-Bone.002": {"rot": Quaternion(-0.120448, -0.067562, -0.018729, 0.990241), "pos": Vector3(-0.000062, 0.135223, 0.000007), "scale": Vector3(0.980703, 1.031260, 1.007706)},
	"ORG-Bone": {"rot": Quaternion(0.100977, 0.172183, 0.979613, 0.022693), "pos": Vector3(-0.015890, 0.001986, -0.025531), "scale": Vector3(1.278381, 0.805956, 1.209559)},
	"ORG-Bone.001": {"rot": Quaternion(-0.045400, -0.036591, 0.186454, 0.980732), "pos": Vector3(-0.002323, 0.137781, 0.013143), "scale": Vector3(1.220820, 1.278494, 1.167553)},
	"ORG-Bone.002": {"rot": Quaternion(-0.120448, -0.067562, -0.018729, 0.990241), "pos": Vector3(-0.000062, 0.135223, 0.000007), "scale": Vector3(0.980703, 1.031260, 1.007706)},
	"balls.bone": {"rot": Quaternion(0.998003, 0.000414, -0.001969, -0.063127), "pos": Vector3(0.000080, 0.007671, -0.065414), "scale": Vector3(1.000000, 1.000707, 1.000011)},
	"root": {"rot": Quaternion(0.749065, -0.260952, -0.569960, -0.214365), "pos": Vector3(-0.072609, 0.744287, 0.011169), "scale": Vector3(1.778394, 1.649968, 1.650292)},
	"tweak_Bone": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"tweak_Bone.001": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"tweak_Bone.002": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"tweak_Bone.003": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.138604, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
}


## Acompanhamento por fase da peca (V-VAL-17 re-solve2 sobre o Fix A
## 7e38a14, ciclo 3 Fidelidade V30): o Fix A desceu a pelve dela ~105 mm
## e moveu a ancora verdadeira 124,0 mm (ride t=0 [33,8; 541,3; -59,6] ->
## [32,0; 436,3; 6,3]); as constantes re-aim antigas miravam um alvo que
## nao existe mais ali (ponta travada 114-116 mm da abertura). Re-solve em
## malha fechada por fase (clipr_solve.gd, alvo = ancora verdadeira + 15 mm
## ao longo do canal, erro <0,5 deg e <2 mm em 5 fases-sonda): rotacao MUNDO
## do root + escala do DEF-Bone, ajuste 1o+2o harmonicos (residuo 0 nas
## fases-sonda por construcao; 1o harmonico so deixava residuo ate 0,029 rad
## em RZ). ABSOLUTO (via _chan/_chan2), como o amztrack: a PENIS_BASE_POSE
## nao e a mira neutra. Grade densa verificada: s em [0.614; 1.037], sem batida no clamp
## [0,5; 1,7]. O masculino nao se move. Escala < 1 no meio do ciclo: a
## ancora vem ate a peca quando ela desce no quique (ride s 0,62 em t=0,8;
## ass s 0,70 em t=0,667/1,0) — a peca encurta em vez de engrossar.
const TRACK_S := {"c": 0.8120, "amp": 0.2117, "peak": 0.0034, "amp2": 0.0138, "peak2": 0.9886}
const TRACK_RX := {"c": 0.0079, "amp": 0.0464, "peak": 0.4993, "amp2": 0.0074, "peak2": 0.9801}
const TRACK_RY := {"c": 0.0406, "amp": 0.0242, "peak": 0.4959, "amp2": 0.0041, "peak2": 0.9957}
const TRACK_RZ := {"c": -0.3418, "amp": 0.1930, "peak": 0.9957, "amp2": 0.0250, "peak2": 0.2414}


## Acompanhamento da peca no tempo t: {"scale": float, "rot": Vector3
## (vetor de rotacao em radianos, quadro mundo), "pos": Vector3 (m)}.
func penis_track(t: float) -> Dictionary:
	var phase: float = cycle_phase(t)
	var s: float = clampf(TRACK_S["c"] + _chan(phase, TRACK_S["amp"], TRACK_S["peak"]) + _chan2(phase, TRACK_S["amp2"], TRACK_S["peak2"]), 0.5, 1.7)
	var rot := Vector3(
		TRACK_RX["c"] + _chan(phase, TRACK_RX["amp"], TRACK_RX["peak"]) + _chan2(phase, TRACK_RX["amp2"], TRACK_RX["peak2"]),
		TRACK_RY["c"] + _chan(phase, TRACK_RY["amp"], TRACK_RY["peak"]) + _chan2(phase, TRACK_RY["amp2"], TRACK_RY["peak2"]),
		TRACK_RZ["c"] + _chan(phase, TRACK_RZ["amp"], TRACK_RZ["peak"]) + _chan2(phase, TRACK_RZ["amp2"], TRACK_RZ["peak2"])
	)
	return {"scale": s, "rot": rot, "pos": Vector3.ZERO}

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
