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
	"DEF-ass.L": {"rot": Quaternion(0.631210, 0.028975, 0.022832, 0.774734), "pos": Vector3(-0.000154, 0.000727, -0.002349), "scale": Vector3(0.999965, 1.071809, 0.923380)},
	"DEF-ass.R": {"rot": Quaternion(0.632139, -0.029364, -0.015277, 0.774148), "pos": Vector3(-0.000195, 0.000753, -0.002354), "scale": Vector3(1.019509, 1.061872, 0.913725)},
	"DEF-breast.L": {"rot": Quaternion(-0.131589, 0.003740, -0.002091, 0.991295), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 0.999999)},
	"DEF-breast.R": {"rot": Quaternion(-0.131589, -0.003741, 0.002091, 0.991295), "pos": Vector3(-0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000001, 0.999998)},
	"DEF-brow.B.L": {"rot": Quaternion(0.055806, 0.519081, -0.552248, 0.649972), "pos": Vector3(0.067239, 0.084914, -0.040312), "scale": Vector3(0.916679, 0.946978, 1.153682)},
	"DEF-brow.B.L.001": {"rot": Quaternion(-0.229195, 0.012786, -0.003515, 0.973290), "pos": Vector3(0.000357, 0.000971, -0.017322), "scale": Vector3(1.013699, 1.014140, 0.972404)},
	"DEF-brow.B.L.002": {"rot": Quaternion(-0.256073, 0.051614, -0.007982, 0.965246), "pos": Vector3(0.000047, -0.000789, -0.018121), "scale": Vector3(1.020051, 0.953043, 1.039256)},
	"DEF-brow.B.L.003": {"rot": Quaternion(-0.197836, 0.070349, -0.004056, 0.977699), "pos": Vector3(-0.000163, -0.001005, -0.010815), "scale": Vector3(0.986020, 0.921942, 1.100657)},
	"DEF-brow.B.L.004": {"rot": Quaternion(-0.432628, 0.896692, -0.092175, 0.016717), "pos": Vector3(0.017727, 0.106125, -0.042813), "scale": Vector3(0.929288, 0.929553, 1.160089)},
	"DEF-brow.B.R": {"rot": Quaternion(0.055808, -0.519075, 0.552245, 0.649978), "pos": Vector3(-0.067238, 0.084904, -0.040335), "scale": Vector3(0.916587, 0.947146, 1.153588)},
	"DEF-brow.B.R.001": {"rot": Quaternion(-0.229199, -0.012814, 0.003520, 0.973289), "pos": Vector3(-0.000352, 0.000970, -0.017322), "scale": Vector3(1.013685, 1.014125, 0.972447)},
	"DEF-brow.B.R.002": {"rot": Quaternion(-0.256070, -0.051613, 0.007990, 0.965246), "pos": Vector3(-0.000040, -0.000789, -0.018121), "scale": Vector3(1.019980, 0.953025, 1.039355)},
	"DEF-brow.B.R.003": {"rot": Quaternion(-0.197838, -0.070336, 0.004054, 0.977700), "pos": Vector3(0.000166, -0.001005, -0.010816), "scale": Vector3(0.985948, 0.921957, 1.100720)},
	"DEF-brow.B.R.004": {"rot": Quaternion(0.432630, 0.896691, -0.092178, -0.016718), "pos": Vector3(-0.017724, 0.106123, -0.042818), "scale": Vector3(0.929186, 0.929583, 1.160174)},
	"DEF-brow.T.L": {"rot": Quaternion(-0.031872, -0.025144, 0.390410, 0.919746), "pos": Vector3(0.069147, 0.074651, -0.019193), "scale": Vector3(0.949768, 0.955022, 1.103870)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.660509, 0.182631, 0.316875, 0.655716), "pos": Vector3(0.071824, 0.074927, -0.059417), "scale": Vector3(0.965402, 1.031857, 1.004139)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.220593, 0.256301, 0.003390, 0.941083), "pos": Vector3(0.000614, -0.001853, -0.048820), "scale": Vector3(0.990484, 1.013419, 0.994708)},
	"DEF-brow.T.L.003": {"rot": Quaternion(0.794583, 0.549759, 0.230781, 0.114639), "pos": Vector3(0.016469, 0.118034, -0.056990), "scale": Vector3(0.955548, 0.974643, 1.075550)},
	"DEF-brow.T.R": {"rot": Quaternion(-0.031872, 0.025144, -0.390412, 0.919745), "pos": Vector3(-0.069141, 0.074641, -0.019217), "scale": Vector3(0.949630, 0.955115, 1.103917)},
	"DEF-brow.T.R.001": {"rot": Quaternion(0.660509, -0.182635, -0.316877, 0.655715), "pos": Vector3(-0.071831, 0.074916, -0.059441), "scale": Vector3(0.965185, 1.031963, 1.004243)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.220586, -0.256297, -0.003399, 0.941085), "pos": Vector3(-0.000616, -0.001842, -0.048821), "scale": Vector3(0.990500, 1.013218, 0.994913)},
	"DEF-brow.T.R.003": {"rot": Quaternion(0.794581, -0.549759, -0.230785, 0.114646), "pos": Vector3(-0.016468, 0.118031, -0.056995), "scale": Vector3(0.955431, 0.974492, 1.075826)},
	"DEF-cheek.B.L": {"rot": Quaternion(-0.549550, -0.349140, 0.287848, 0.702310), "pos": Vector3(0.018450, 0.106287, 0.034839), "scale": Vector3(0.955190, 1.029466, 1.015427)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.653032, 0.078706, -0.001254, 0.753228), "pos": Vector3(-0.000489, -0.001072, -0.061246), "scale": Vector3(1.031430, 0.971567, 0.998991)},
	"DEF-cheek.B.R": {"rot": Quaternion(-0.549548, 0.349141, -0.287852, 0.702310), "pos": Vector3(-0.018421, 0.106284, 0.034832), "scale": Vector3(0.955000, 1.029455, 1.015645)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.653029, -0.078702, 0.001265, 0.753232), "pos": Vector3(0.000493, -0.001059, -0.061247), "scale": Vector3(1.031457, 0.971517, 0.999011)},
	"DEF-cheek.T.L": {"rot": Quaternion(0.814519, -0.424994, 0.352158, 0.178670), "pos": Vector3(0.069147, 0.074651, -0.019193), "scale": Vector3(1.048318, 0.974923, 0.977382)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.367328, 0.500138, -0.008186, 0.784133), "pos": Vector3(0.000804, 0.000253, -0.041631), "scale": Vector3(1.024185, 0.998118, 0.976548)},
	"DEF-cheek.T.R": {"rot": Quaternion(0.814518, 0.424991, -0.352164, 0.178670), "pos": Vector3(-0.069141, 0.074641, -0.019217), "scale": Vector3(1.048195, 0.974790, 0.977649)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.367324, -0.500135, 0.008180, 0.784137), "pos": Vector3(-0.000802, 0.000263, -0.041632), "scale": Vector3(1.024325, 0.998048, 0.976471)},
	"DEF-chin": {"rot": Quaternion(-0.686239, 0.000000, -0.000001, 0.727376), "pos": Vector3(0.000019, 0.001767, -0.102873), "scale": Vector3(0.980923, 1.044144, 0.977813)},
	"DEF-chin.001": {"rot": Quaternion(-0.531177, 0.000002, -0.000004, 0.847261), "pos": Vector3(-0.000000, -0.000405, -0.013371), "scale": Vector3(1.023986, 1.037857, 0.941797)},
	"DEF-chin.L": {"rot": Quaternion(-0.488038, 0.271665, -0.002480, 0.829464), "pos": Vector3(0.001151, 0.000640, -0.050019), "scale": Vector3(1.006444, 0.999447, 0.994135)},
	"DEF-chin.R": {"rot": Quaternion(-0.488036, -0.271661, 0.002481, 0.829466), "pos": Vector3(-0.001140, 0.000642, -0.050019), "scale": Vector3(1.006281, 0.999570, 0.994177)},
	"DEF-ear.L": {"rot": Quaternion(0.000094, -0.000024, 0.000004, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 0.999992, 1.000008)},
	"DEF-ear.L.001": {"rot": Quaternion(-0.405202, -0.178519, 0.000479, 0.896628), "pos": Vector3(0.000212, 0.001108, -0.026566), "scale": Vector3(0.972574, 1.059291, 0.967817)},
	"DEF-ear.L.002": {"rot": Quaternion(0.873866, 0.373548, -0.004651, -0.311125), "pos": Vector3(0.005490, -0.010815, -0.036716), "scale": Vector3(0.983574, 0.980774, 1.033738)},
	"DEF-ear.L.003": {"rot": Quaternion(-0.536213, -0.192556, -0.003151, 0.821820), "pos": Vector3(-0.000405, -0.000338, -0.024165), "scale": Vector3(1.011254, 1.007305, 0.982494)},
	"DEF-ear.L.004": {"rot": Quaternion(0.659674, 0.258385, 0.000155, 0.705739), "pos": Vector3(0.005845, -0.015389, 0.000621), "scale": Vector3(0.986537, 1.011301, 1.004253)},
	"DEF-ear.R": {"rot": Quaternion(0.000094, 0.000025, -0.000005, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 0.999992, 1.000008)},
	"DEF-ear.R.001": {"rot": Quaternion(-0.405200, 0.178525, -0.000480, 0.896628), "pos": Vector3(-0.000220, 0.001106, -0.026566), "scale": Vector3(0.972359, 1.059242, 0.968071)},
	"DEF-ear.R.002": {"rot": Quaternion(0.873865, -0.373553, 0.004648, -0.311121), "pos": Vector3(-0.005504, -0.010819, -0.036718), "scale": Vector3(0.983381, 0.981124, 1.033585)},
	"DEF-ear.R.003": {"rot": Quaternion(-0.536213, 0.192550, 0.003149, 0.821821), "pos": Vector3(0.000408, -0.000339, -0.024165), "scale": Vector3(1.011355, 1.007209, 0.982487)},
	"DEF-ear.R.004": {"rot": Quaternion(0.659676, -0.258381, -0.000161, 0.705739), "pos": Vector3(-0.005848, -0.015389, 0.000617), "scale": Vector3(0.986631, 1.011121, 1.004330)},
	"DEF-eye.L": {"rot": Quaternion(0.000014, -0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 0.999999, 1.000001)},
	"DEF-eye.R": {"rot": Quaternion(0.000014, 0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 0.999999, 1.000001)},
	"DEF-eye_iris.L": {"rot": Quaternion(0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(0.000004, 0.001506, -0.035241), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_iris.R": {"rot": Quaternion(0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000009, 0.001506, -0.035241), "scale": Vector3(0.999999, 1.000000, 1.000000)},
	"DEF-eye_master.L": {"rot": Quaternion(0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, -0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_master.R": {"rot": Quaternion(0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.078957, -0.016964, 0.010749, 0.996676), "pos": Vector3(-0.013009, -0.019967, -0.050624), "scale": Vector3(1.033370, 1.121699, 0.836347)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.093201, 0.047024, 0.013203, 0.994449), "pos": Vector3(0.001443, 0.009365, -0.052977), "scale": Vector3(1.005170, 0.904502, 1.107120)},
	"DEF-f_index.02.L": {"rot": Quaternion(0.133401, -0.027081, 0.000114, 0.990692), "pos": Vector3(-0.005208, -0.008027, -0.036581), "scale": Vector3(1.013544, 1.143384, 0.836924)},
	"DEF-f_index.02.R": {"rot": Quaternion(-0.097200, 0.013995, -0.010118, 0.995115), "pos": Vector3(-0.000890, 0.009881, -0.037812), "scale": Vector3(0.999690, 1.095421, 0.901413)},
	"DEF-f_index.03.L": {"rot": Quaternion(0.250612, -0.007566, -0.006496, 0.968036), "pos": Vector3(-0.002294, -0.003919, -0.020512), "scale": Vector3(0.988353, 1.217301, 0.754152)},
	"DEF-f_index.03.R": {"rot": Quaternion(-0.026634, -0.006684, 0.014768, 0.999514), "pos": Vector3(0.000435, 0.003580, -0.020928), "scale": Vector3(0.991381, 1.024673, 0.987398)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.058922, 0.064872, 0.066226, 0.993949), "pos": Vector3(-0.011149, -0.017318, -0.051204), "scale": Vector3(0.998020, 1.025798, 0.976705)},
	"DEF-f_middle.01.R": {"rot": Quaternion(0.040005, -0.057748, -0.047257, 0.996409), "pos": Vector3(0.000023, 0.011847, -0.052942), "scale": Vector3(1.064023, 0.905033, 1.047245)},
	"DEF-f_middle.02.L": {"rot": Quaternion(0.113631, -0.022859, -0.019842, 0.993062), "pos": Vector3(-0.009837, -0.012940, -0.042839), "scale": Vector3(1.000823, 1.157273, 0.814427)},
	"DEF-f_middle.02.R": {"rot": Quaternion(-0.083940, 0.021320, 0.009186, 0.996200), "pos": Vector3(-0.002003, 0.011990, -0.044826), "scale": Vector3(0.978730, 1.108182, 0.908351)},
	"DEF-f_middle.03.L": {"rot": Quaternion(0.246375, -0.007090, 0.027186, 0.968767), "pos": Vector3(-0.002694, -0.003510, -0.018347), "scale": Vector3(1.023917, 1.196414, 0.749595)},
	"DEF-f_middle.03.R": {"rot": Quaternion(-0.038436, -0.003779, -0.014923, 0.999142), "pos": Vector3(0.000043, 0.003495, -0.018822), "scale": Vector3(1.016202, 1.012165, 0.976377)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(0.055432, 0.135647, 0.062807, 0.987209), "pos": Vector3(-0.008627, -0.014125, -0.052383), "scale": Vector3(0.926440, 1.004994, 1.065831)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(0.020252, -0.148998, -0.045691, 0.987574), "pos": Vector3(-0.000492, 0.014607, -0.053643), "scale": Vector3(1.067645, 0.936832, 1.013307)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(0.095346, 0.065204, 0.027695, 0.992920), "pos": Vector3(-0.007445, -0.011159, -0.031752), "scale": Vector3(0.973785, 1.114741, 0.903228)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(-0.104196, -0.042050, -0.054122, 0.992192), "pos": Vector3(-0.000814, 0.008306, -0.033183), "scale": Vector3(1.045975, 1.054383, 0.894845)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(0.221375, 0.020197, 0.035381, 0.974337), "pos": Vector3(-0.002765, -0.003560, -0.014142), "scale": Vector3(1.012129, 1.194906, 0.751583)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(-0.042376, -0.012375, -0.031755, 0.998520), "pos": Vector3(0.000133, 0.002566, -0.014798), "scale": Vector3(1.028715, 0.999286, 0.973601)},
	"DEF-f_ring.01.L": {"rot": Quaternion(0.045037, 0.106466, 0.014921, 0.993184), "pos": Vector3(-0.010450, -0.015429, -0.051977), "scale": Vector3(0.902406, 1.045191, 1.045470)},
	"DEF-f_ring.01.R": {"rot": Quaternion(0.031376, -0.118520, 0.004013, 0.992448), "pos": Vector3(-0.002106, 0.014141, -0.053479), "scale": Vector3(1.037106, 0.967264, 1.015886)},
	"DEF-f_ring.02.L": {"rot": Quaternion(0.100337, 0.024011, -0.003941, 0.994656), "pos": Vector3(-0.010463, -0.014078, -0.043172), "scale": Vector3(0.987633, 1.135499, 0.862112)},
	"DEF-f_ring.02.R": {"rot": Quaternion(-0.105062, -0.007375, -0.014076, 0.994339), "pos": Vector3(-0.001791, 0.010880, -0.045085), "scale": Vector3(1.006343, 1.091791, 0.894025)},
	"DEF-f_ring.03.L": {"rot": Quaternion(0.239721, 0.010387, 0.063147, 0.968730), "pos": Vector3(-0.002804, -0.003904, -0.017216), "scale": Vector3(1.047605, 1.174177, 0.743564)},
	"DEF-f_ring.03.R": {"rot": Quaternion(-0.038593, -0.003529, -0.050637, 0.997965), "pos": Vector3(0.000155, 0.003097, -0.017857), "scale": Vector3(1.049405, 0.973694, 0.979364)},
	"DEF-foot.L": {"rot": Quaternion(0.840985, -0.030096, 0.208550, -0.498342), "pos": Vector3(0.038816, 0.026315, -0.302416), "scale": Vector3(0.631039, 1.497569, 1.147296)},
	"DEF-foot.R": {"rot": Quaternion(0.830865, -0.089419, -0.273312, -0.476412), "pos": Vector3(-0.047789, 0.035478, -0.299550), "scale": Vector3(0.786510, 1.329665, 1.148760)},
	"DEF-forearm.L": {"rot": Quaternion(0.652432, 0.010971, 0.003354, 0.757760), "pos": Vector3(0.002190, 0.002464, -0.111917), "scale": Vector3(0.970898, 1.389511, 0.603091)},
	"DEF-forearm.L.001": {"rot": Quaternion(0.032556, -0.015897, 0.219403, 0.974961), "pos": Vector3(-0.002238, -0.003805, -0.115420), "scale": Vector3(1.225484, 1.290201, 0.997374)},
	"DEF-forearm.R": {"rot": Quaternion(0.685228, -0.001058, 0.008931, 0.728274), "pos": Vector3(-0.003531, 0.002194, -0.111873), "scale": Vector3(0.967078, 1.417855, 0.589265)},
	"DEF-forearm.R.001": {"rot": Quaternion(0.023174, 0.004451, 0.049537, 0.998493), "pos": Vector3(0.001527, -0.002184, -0.115662), "scale": Vector3(1.340042, 1.321440, 0.998999)},
	"DEF-forehead.L": {"rot": Quaternion(0.706860, 0.704842, 0.028053, 0.052536), "pos": Vector3(0.019231, 0.118304, -0.082881), "scale": Vector3(1.097142, 1.056170, 0.863479)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.771857, 0.620425, 0.027481, 0.136215), "pos": Vector3(0.044456, 0.109560, -0.084152), "scale": Vector3(1.115170, 1.076362, 0.834530)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.937319, 0.343929, 0.056083, 0.000862), "pos": Vector3(0.073947, 0.076656, -0.080874), "scale": Vector3(1.081332, 1.097128, 0.843363)},
	"DEF-forehead.R": {"rot": Quaternion(0.706860, -0.704842, -0.028052, 0.052537), "pos": Vector3(-0.019240, 0.118302, -0.082887), "scale": Vector3(1.097140, 1.056085, 0.863542)},
	"DEF-forehead.R.001": {"rot": Quaternion(0.771858, -0.620424, -0.027484, 0.136213), "pos": Vector3(-0.044466, 0.109554, -0.084167), "scale": Vector3(1.115120, 1.076238, 0.834657)},
	"DEF-forehead.R.002": {"rot": Quaternion(0.937318, -0.343931, -0.056082, 0.000862), "pos": Vector3(-0.073963, 0.076645, -0.080899), "scale": Vector3(1.081127, 1.097255, 0.843416)},
	"DEF-hand.L": {"rot": Quaternion(-0.179118, -0.255081, 0.219208, 0.924553), "pos": Vector3(-0.007239, -0.006970, -0.115113), "scale": Vector3(1.185574, 1.063380, 1.559643)},
	"DEF-hand.R": {"rot": Quaternion(0.117800, -0.553558, 0.042256, 0.823354), "pos": Vector3(0.001541, -0.005845, -0.115532), "scale": Vector3(1.880485, 0.937025, 1.054639)},
	"DEF-jaw": {"rot": Quaternion(-0.417981, -0.000001, -0.000000, 0.908456), "pos": Vector3(0.000016, 0.028859, -0.079655), "scale": Vector3(0.966002, 1.052619, 0.982866)},
	"DEF-jaw.L": {"rot": Quaternion(0.283140, 0.162811, 0.045834, 0.944046), "pos": Vector3(0.074078, 0.000002, -0.000013), "scale": Vector3(0.988796, 0.998268, 1.014074)},
	"DEF-jaw.L.001": {"rot": Quaternion(-0.300475, 0.160243, -0.000861, 0.940232), "pos": Vector3(0.001082, 0.000316, -0.039485), "scale": Vector3(1.006387, 1.005367, 0.989355)},
	"DEF-jaw.R": {"rot": Quaternion(0.283141, -0.162815, -0.045835, 0.944045), "pos": Vector3(-0.074077, -0.000002, 0.000013), "scale": Vector3(0.988573, 0.998270, 1.014273)},
	"DEF-jaw.R.001": {"rot": Quaternion(-0.300476, -0.160247, 0.000862, 0.940231), "pos": Vector3(-0.001072, 0.000314, -0.039485), "scale": Vector3(1.006214, 1.005327, 0.989568)},
	"DEF-jaw_master": {"rot": Quaternion(-0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.L": {"rot": Quaternion(0.232508, 0.640305, 0.550704, 0.482363), "pos": Vector3(0.019692, -0.005424, -0.039442), "scale": Vector3(1.030515, 0.958358, 1.011197)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.107535, -0.129323, 0.016781, 0.985612), "pos": Vector3(0.000009, 0.000321, -0.010113), "scale": Vector3(1.004538, 0.994211, 1.000800)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.244540, -0.152570, 0.025287, 0.957227), "pos": Vector3(-0.000110, 0.000257, -0.013369), "scale": Vector3(1.011065, 0.996009, 0.993093)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.022129, -0.329609, 0.014007, 0.943754), "pos": Vector3(-0.000398, -0.000058, -0.015414), "scale": Vector3(1.036675, 0.998781, 0.965481)},
	"DEF-lid.B.R": {"rot": Quaternion(-0.232513, 0.640304, 0.550699, -0.482368), "pos": Vector3(-0.019701, -0.005432, -0.039445), "scale": Vector3(1.030697, 0.958473, 1.010906)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.107529, 0.129322, -0.016785, 0.985612), "pos": Vector3(-0.000010, 0.000323, -0.010113), "scale": Vector3(1.004479, 0.994132, 1.000928)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.244548, 0.152567, -0.025289, 0.957225), "pos": Vector3(0.000109, 0.000260, -0.013370), "scale": Vector3(1.010985, 0.995870, 0.993300)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.022124, 0.329599, -0.014005, 0.943758), "pos": Vector3(0.000396, -0.000058, -0.015413), "scale": Vector3(1.036565, 0.998770, 0.965602)},
	"DEF-lid.T.L": {"rot": Quaternion(0.582366, 0.011452, -0.399719, 0.707774), "pos": Vector3(-0.023686, 0.000596, -0.032399), "scale": Vector3(0.989175, 0.993540, 1.018132)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.143215, -0.359722, -0.034627, 0.921353), "pos": Vector3(0.000191, -0.000148, -0.011895), "scale": Vector3(0.989832, 1.015372, 0.993850)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.169967, -0.199247, -0.034243, 0.964489), "pos": Vector3(-0.000037, 0.000194, -0.017631), "scale": Vector3(0.993086, 0.991039, 1.015932)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.245901, -0.316358, -0.000458, 0.916215), "pos": Vector3(-0.000134, 0.000090, -0.011807), "scale": Vector3(0.999385, 0.975984, 1.024959)},
	"DEF-lid.T.R": {"rot": Quaternion(0.582369, -0.011454, 0.399725, 0.707768), "pos": Vector3(0.023681, 0.000603, -0.032395), "scale": Vector3(0.989538, 0.993413, 1.017902)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.143211, 0.359724, 0.034619, 0.921353), "pos": Vector3(-0.000190, -0.000150, -0.011895), "scale": Vector3(0.989836, 1.015468, 0.993760)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.169962, 0.199214, 0.034240, 0.964497), "pos": Vector3(0.000037, 0.000192, -0.017631), "scale": Vector3(0.993022, 0.991094, 1.015940)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.245907, 0.316382, 0.000464, 0.916205), "pos": Vector3(0.000133, 0.000089, -0.011807), "scale": Vector3(0.999279, 0.975950, 1.025100)},
	"DEF-lip.B.L": {"rot": Quaternion(0.751183, -0.292416, -0.530710, 0.261848), "pos": Vector3(0.000014, -0.035182, -0.086957), "scale": Vector3(1.009899, 1.078894, 0.917671)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.085018, 0.159811, -0.029694, 0.983031), "pos": Vector3(-0.000050, 0.000134, -0.011080), "scale": Vector3(1.013089, 1.004825, 0.982741)},
	"DEF-lip.B.R": {"rot": Quaternion(0.751186, 0.292414, 0.530704, 0.261852), "pos": Vector3(0.000014, -0.035182, -0.086957), "scale": Vector3(1.009792, 1.078794, 0.917869)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.085012, -0.159801, 0.029701, 0.983033), "pos": Vector3(0.000052, 0.000136, -0.011079), "scale": Vector3(1.012981, 1.004765, 0.982880)},
	"DEF-lip.T.L": {"rot": Quaternion(0.703312, -0.236805, -0.504475, 0.441340), "pos": Vector3(0.000013, -0.045161, -0.080648), "scale": Vector3(1.010351, 1.078968, 0.917310)},
	"DEF-lip.T.L.001": {"rot": Quaternion(0.001547, 0.194883, 0.081569, 0.977428), "pos": Vector3(-0.000085, -0.000134, -0.011877), "scale": Vector3(1.014311, 1.005258, 0.981623)},
	"DEF-lip.T.R": {"rot": Quaternion(0.703316, 0.236807, 0.504469, 0.441340), "pos": Vector3(0.000013, -0.045161, -0.080648), "scale": Vector3(1.010254, 1.079048, 0.917322)},
	"DEF-lip.T.R.001": {"rot": Quaternion(0.001529, -0.194877, -0.081560, 0.977429), "pos": Vector3(0.000086, -0.000130, -0.011877), "scale": Vector3(1.014289, 1.005190, 0.981701)},
	"DEF-nose": {"rot": Quaternion(0.980541, 0.000000, -0.000001, 0.196316), "pos": Vector3(0.000005, 0.114176, -0.025824), "scale": Vector3(0.956810, 1.028612, 1.016109)},
	"DEF-nose.001": {"rot": Quaternion(-0.143692, -0.000006, -0.000000, 0.989622), "pos": Vector3(0.000003, 0.000670, -0.015703), "scale": Vector3(0.999195, 1.019681, 0.979456)},
	"DEF-nose.002": {"rot": Quaternion(0.000001, 0.869524, 0.493890, -0.000001), "pos": Vector3(0.000000, 0.011536, -0.019718), "scale": Vector3(0.964857, 0.968431, 1.066360)},
	"DEF-nose.003": {"rot": Quaternion(0.257902, -0.000006, 0.000002, 0.966171), "pos": Vector3(0.000001, 0.000078, -0.011154), "scale": Vector3(0.997269, 0.991234, 1.011560)},
	"DEF-nose.004": {"rot": Quaternion(0.997592, 0.000000, -0.000001, 0.069357), "pos": Vector3(0.000013, 0.118549, 0.020669), "scale": Vector3(1.101842, 1.157160, 0.784938)},
	"DEF-nose.L": {"rot": Quaternion(-0.004640, 0.005246, 0.177075, 0.984172), "pos": Vector3(0.001188, -0.001238, -0.028596), "scale": Vector3(1.043178, 1.077673, 0.888965)},
	"DEF-nose.L.001": {"rot": Quaternion(0.203076, -0.278055, 0.095164, 0.934018), "pos": Vector3(-0.011678, -0.000607, -0.000008), "scale": Vector3(0.970729, 0.995925, 1.035526)},
	"DEF-nose.R": {"rot": Quaternion(-0.004616, -0.005214, -0.177076, 0.984172), "pos": Vector3(-0.001196, -0.001228, -0.028596), "scale": Vector3(1.043146, 1.077717, 0.888950)},
	"DEF-nose.R.001": {"rot": Quaternion(0.203082, 0.278055, -0.095168, 0.934016), "pos": Vector3(0.011678, -0.000603, -0.000006), "scale": Vector3(0.970570, 0.996123, 1.035483)},
	"DEF-palm.01.L": {"rot": Quaternion(-0.025614, 0.019275, -0.003123, 0.999481), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(0.992912, 0.986157, 1.030833)},
	"DEF-palm.01.R": {"rot": Quaternion(-0.022462, 0.000525, 0.019126, 0.999565), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(0.993159, 1.021951, 0.992026)},
	"DEF-palm.02.L": {"rot": Quaternion(-0.001638, 0.006681, -0.004897, 0.999964), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(0.995546, 1.000913, 1.004283)},
	"DEF-palm.02.R": {"rot": Quaternion(-0.014606, -0.000492, 0.014244, 0.999792), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(0.995528, 1.014807, 0.993131)},
	"DEF-palm.03.L": {"rot": Quaternion(0.003456, -0.005196, 0.002614, 0.999977), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.003852, 1.001144, 0.995472)},
	"DEF-palm.03.R": {"rot": Quaternion(-0.006726, 0.000114, 0.006855, 0.999954), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(0.997826, 1.006634, 0.996331)},
	"DEF-palm.04.L": {"rot": Quaternion(0.016075, -0.004708, -0.004473, 0.999850), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000004, 1.014048, 0.988869)},
	"DEF-palm.04.R": {"rot": Quaternion(-0.007326, -0.001005, 0.010533, 0.999917), "pos": Vector3(0.000000, 0.000000, -0.000000), "scale": Vector3(0.997426, 1.008026, 0.995879)},
	"DEF-pelvis.L": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-pelvis.R": {"rot": Quaternion(-0.000000, -0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shin.L": {"rot": Quaternion(0.911370, 0.256085, 0.099397, 0.306507), "pos": Vector3(-0.025111, -0.027348, -0.223687), "scale": Vector3(1.175140, 1.309323, 0.642355)},
	"DEF-shin.L.001": {"rot": Quaternion(-0.021337, 0.039518, -0.170573, 0.984321), "pos": Vector3(0.021668, 0.008396, -0.303585), "scale": Vector3(1.002534, 1.215436, 0.992933)},
	"DEF-shin.R": {"rot": Quaternion(0.846885, -0.411569, -0.181750, 0.283486), "pos": Vector3(0.016022, -0.038619, -0.222944), "scale": Vector3(1.274282, 1.238015, 0.639252)},
	"DEF-shin.R.001": {"rot": Quaternion(-0.028141, -0.056150, 0.209984, 0.975685), "pos": Vector3(-0.024952, 0.011347, -0.301780), "scale": Vector3(0.992050, 1.244769, 0.988202)},
	"DEF-shoulder.L": {"rot": Quaternion(-0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shoulder.R": {"rot": Quaternion(0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine": {"rot": Quaternion(-0.513124, 0.437555, -0.510398, 0.533613), "pos": Vector3(0.007983, 0.049698, 0.393464), "scale": Vector3(1.647040, 1.051925, 1.051925)},
	"DEF-spine.001": {"rot": Quaternion(-0.289051, -0.005645, 0.001446, 0.957296), "pos": Vector3(0.000000, 0.000000, -0.151457), "scale": Vector3(0.385833, 0.400540, 1.280054)},
	"DEF-spine.002": {"rot": Quaternion(-0.288811, 0.008774, 0.004240, 0.957337), "pos": Vector3(-0.001541, -0.000001, -0.094839), "scale": Vector3(0.620148, 0.691623, 1.335318)},
	"DEF-spine.003": {"rot": Quaternion(-0.174337, 0.002333, -0.000065, 0.984683), "pos": Vector3(-0.003386, -0.090912, -0.102848), "scale": Vector3(2.914875, 2.848609, 1.490505)},
	"DEF-spine.004": {"rot": Quaternion(0.305886, 0.000194, 0.003436, 0.952062), "pos": Vector3(-0.000526, -0.029461, -0.092774), "scale": Vector3(1.021183, 1.759645, 0.327283)},
	"DEF-spine.005": {"rot": Quaternion(0.240467, -0.014686, 0.001394, 0.970545), "pos": Vector3(-0.000580, -0.005002, -0.075430), "scale": Vector3(0.919851, 1.797687, 0.948555)},
	"DEF-spine.006": {"rot": Quaternion(0.129684, 0.002110, -0.001902, 0.991551), "pos": Vector3(-0.003128, -0.025249, -0.071852), "scale": Vector3(1.558929, 1.899668, 1.884013)},
	"DEF-teeth.B": {"rot": Quaternion(0.000108, -0.000001, 0.000001, 1.000000), "pos": Vector3(-0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000002, 0.999999)},
	"DEF-teeth.T": {"rot": Quaternion(0.000002, -0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000000, -0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-temple.L": {"rot": Quaternion(0.994018, 0.008595, 0.093678, -0.055479), "pos": Vector3(0.081500, 0.044259, -0.050365), "scale": Vector3(0.983633, 1.007242, 1.009147)},
	"DEF-temple.R": {"rot": Quaternion(0.994018, -0.008595, -0.093678, -0.055479), "pos": Vector3(-0.081509, 0.044247, -0.050392), "scale": Vector3(0.983505, 1.007251, 1.009252)},
	"DEF-thigh.L": {"rot": Quaternion(0.248299, -0.162368, -0.583885, 0.755687), "pos": Vector3(0.100087, 0.072153, -0.083229), "scale": Vector3(0.967465, 0.770261, 0.842469)},
	"DEF-thigh.L.001": {"rot": Quaternion(-0.010609, -0.004925, 0.184483, 0.982766), "pos": Vector3(-0.010430, -0.045490, -0.223680), "scale": Vector3(1.095543, 1.226095, 1.002932)},
	"DEF-thigh.R": {"rot": Quaternion(0.292225, 0.128408, 0.747978, 0.581932), "pos": Vector3(-0.084171, 0.017392, -0.068815), "scale": Vector3(0.974664, 0.769761, 0.835810)},
	"DEF-thigh.R.001": {"rot": Quaternion(-0.005152, -0.006805, -0.299812, 0.953960), "pos": Vector3(-0.006419, -0.049397, -0.223115), "scale": Vector3(1.210985, 1.110937, 1.003419)},
	"DEF-thumb.01.L": {"rot": Quaternion(-0.096777, 0.157554, -0.714700, 0.674548), "pos": Vector3(0.001845, 0.010691, 0.004419), "scale": Vector3(1.090156, 0.861720, 1.044094)},
	"DEF-thumb.01.R": {"rot": Quaternion(-0.078371, -0.155010, 0.725708, 0.665716), "pos": Vector3(-0.002826, 0.009837, -0.001042), "scale": Vector3(0.993771, 0.992070, 1.041249)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.025772, -0.016749, -0.011123, 0.999466), "pos": Vector3(0.020041, -0.011890, -0.060784), "scale": Vector3(0.973217, 1.018942, 1.009248)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.041586, 0.023194, 0.009544, 0.998820), "pos": Vector3(0.008601, 0.001392, -0.064496), "scale": Vector3(1.026962, 0.982457, 0.990230)},
	"DEF-thumb.03.L": {"rot": Quaternion(-0.092446, -0.018996, 0.014008, 0.995438), "pos": Vector3(0.007967, -0.003309, -0.022027), "scale": Vector3(0.966690, 0.942642, 1.084412)},
	"DEF-thumb.03.R": {"rot": Quaternion(-0.098848, 0.023994, -0.007799, 0.994783), "pos": Vector3(0.003387, 0.000017, -0.023304), "scale": Vector3(0.998018, 1.018396, 0.983742)},
	"DEF-toe.L": {"rot": Quaternion(-0.012182, 0.370022, 0.922503, -0.109198), "pos": Vector3(0.012440, -0.033210, -0.106428), "scale": Vector3(0.999896, 0.570315, 1.359575)},
	"DEF-toe.R": {"rot": Quaternion(0.022615, 0.122920, 0.989447, 0.073301), "pos": Vector3(-0.030001, -0.036873, -0.104925), "scale": Vector3(0.969378, 0.781658, 1.249950)},
	"DEF-tongue": {"rot": Quaternion(0.925389, 0.000001, 0.000000, 0.379020), "pos": Vector3(0.000014, -0.025049, -0.076112), "scale": Vector3(1.000000, 1.017094, 0.982680)},
	"DEF-tongue.001": {"rot": Quaternion(-0.179413, -0.000002, 0.000001, 0.983774), "pos": Vector3(-0.000001, 0.000080, -0.014198), "scale": Vector3(0.999999, 1.000200, 0.999806)},
	"DEF-tongue.002": {"rot": Quaternion(-0.355374, -0.000000, 0.000001, 0.934724), "pos": Vector3(-0.000001, -0.000115, -0.018853), "scale": Vector3(0.999998, 1.000705, 0.999747)},
	"DEF-upper_arm.L": {"rot": Quaternion(0.138367, -0.515757, -0.468856, 0.703579), "pos": Vector3(-0.000841, -0.030627, -0.102894), "scale": Vector3(0.937400, 0.928551, 0.798877)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(-0.002022, 0.001910, 0.003079, 0.999991), "pos": Vector3(0.002211, 0.002551, -0.111917), "scale": Vector3(1.212336, 1.213486, 0.999835)},
	"DEF-upper_arm.R": {"rot": Quaternion(-0.050696, 0.437024, 0.548887, 0.710748), "pos": Vector3(0.000843, -0.030627, -0.102894), "scale": Vector3(0.934691, 0.959309, 0.775463)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(-0.002502, -0.003561, 0.007187, 0.999965), "pos": Vector3(-0.003524, 0.002044, -0.111878), "scale": Vector3(1.214041, 1.212068, 0.999687)},
	"MCH-eye.L": {"rot": Quaternion(0.002280, 0.022631, -0.000053, 0.999741), "pos": Vector3(-0.000112, -0.001557, 0.036343), "scale": Vector3(1.000116, 0.999591, 1.000266)},
	"MCH-eye.R": {"rot": Quaternion(0.002279, -0.022624, 0.000037, 0.999741), "pos": Vector3(0.000118, -0.001555, 0.036344), "scale": Vector3(1.000128, 0.999591, 1.000253)},
	"MCH-jaw_master_bottom": {"rot": Quaternion(0.958260, -0.000001, -0.000001, 0.285897), "pos": Vector3(0.000002, 0.037720, -0.008147), "scale": Vector3(1.000000, 1.038536, 0.959918)},
	"MCH-jaw_master_top": {"rot": Quaternion(0.958260, -0.000001, -0.000001, 0.285897), "pos": Vector3(0.000002, 0.037720, -0.008147), "scale": Vector3(1.000000, 1.038536, 0.959919)},
	"MCH-spine": {"rot": Quaternion(-0.745447, 0.001253, -0.001578, 0.666562), "pos": Vector3(-0.001034, -0.003022, 0.095984), "scale": Vector3(1.304283, 1.061077, 1.061081)},
	"MCH-spine.001": {"rot": Quaternion(0.062472, 0.002046, 0.000008, 0.998045), "pos": Vector3(-0.001034, 0.150714, 0.066601), "scale": Vector3(1.304289, 1.061076, 1.061076)},
	"MCH-spine.002": {"rot": Quaternion(0.017121, 0.001148, 0.000078, 0.999853), "pos": Vector3(-0.000520, 0.164051, 0.069625), "scale": Vector3(1.096604, 1.047113, 1.047113)},
	"MCH-spine.003": {"rot": Quaternion(-0.628340, 0.000930, -0.000676, 0.777938), "pos": Vector3(-0.000520, 0.002108, -0.125889), "scale": Vector3(1.096603, 1.047113, 1.047114)},
	"MCH-thigh_tweak.L": {"rot": Quaternion(0.042764, -0.266756, -0.659528, 0.701452), "pos": Vector3(0.100276, 0.057403, -0.075972), "scale": Vector3(0.888143, 0.632614, 0.842941)},
	"MCH-thigh_tweak.R": {"rot": Quaternion(0.093458, 0.307785, 0.776704, 0.541540), "pos": Vector3(-0.084802, 0.022295, -0.069058), "scale": Vector3(0.848532, 0.702014, 0.828684)},
	"MCH-torso.parent": {"rot": Quaternion(0.029712, -0.659779, 0.009832, 0.750808), "pos": Vector3(-0.051381, 1.087451, -0.028036), "scale": Vector3(0.934307, 0.934307, 0.934307)},
	"ORG-breast.L": {"rot": Quaternion(-0.024189, 0.914025, -0.404928, 0.002727), "pos": Vector3(0.080573, -0.046912, -0.099346), "scale": Vector3(1.533573, 1.813130, 1.347361)},
	"ORG-breast.R": {"rot": Quaternion(0.024188, 0.914025, -0.404927, -0.002727), "pos": Vector3(-0.080573, -0.046913, -0.099347), "scale": Vector3(1.533571, 1.813131, 1.347361)},
	"ORG-ear.L": {"rot": Quaternion(0.013412, -0.073410, 0.098681, 0.992317), "pos": Vector3(0.074281, 0.030164, 0.008107), "scale": Vector3(0.997606, 0.998934, 1.003450)},
	"ORG-ear.R": {"rot": Quaternion(0.013412, 0.073409, -0.098680, 0.992317), "pos": Vector3(-0.074272, 0.030153, 0.008082), "scale": Vector3(0.997460, 0.998989, 1.003542)},
	"ORG-eye.L": {"rot": Quaternion(-0.000001, -0.000134, 0.000010, 1.000000), "pos": Vector3(-0.000112, -0.001557, 0.036343), "scale": Vector3(0.999999, 1.000000, 1.000001)},
	"ORG-eye.R": {"rot": Quaternion(-0.000002, 0.000141, -0.000026, 1.000000), "pos": Vector3(0.000118, -0.001555, 0.036344), "scale": Vector3(0.999999, 1.000000, 1.000001)},
	"ORG-face": {"rot": Quaternion(-0.016246, 0.000020, 0.000002, 0.999868), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.003431, 0.996829)},
	"ORG-jaw_master": {"rot": Quaternion(-0.000675, 0.000004, -0.000001, 1.000000), "pos": Vector3(-0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000025, 0.999979)},
	"ORG-nose_master": {"rot": Quaternion(0.000000, 0.707218, -0.706996, 0.000000), "pos": Vector3(0.000012, 0.112771, 0.017274), "scale": Vector3(1.000000, 1.000039, 0.999961)},
	"ORG-palm.01.L": {"rot": Quaternion(0.010630, 0.108758, -0.739044, 0.664735), "pos": Vector3(-0.009908, 0.015438, -0.018328), "scale": Vector3(0.901391, 0.956537, 1.148931)},
	"ORG-palm.01.R": {"rot": Quaternion(-0.025083, -0.108479, 0.768263, 0.630377), "pos": Vector3(0.000430, 0.009955, -0.016066), "scale": Vector3(0.957873, 1.158446, 0.933921)},
	"ORG-palm.02.L": {"rot": Quaternion(-0.010121, 0.041256, -0.743451, 0.667440), "pos": Vector3(-0.011605, 0.006909, -0.019754), "scale": Vector3(0.957969, 1.026384, 1.039086)},
	"ORG-palm.02.R": {"rot": Quaternion(-0.049897, -0.029939, 0.772254, 0.632644), "pos": Vector3(0.001746, 0.000711, -0.017782), "scale": Vector3(0.950710, 1.117666, 0.988553)},
	"ORG-palm.03.L": {"rot": Quaternion(-0.028686, 0.004851, -0.712000, 0.701577), "pos": Vector3(-0.010392, -0.002429, -0.018145), "scale": Vector3(1.038648, 1.006853, 0.979795)},
	"ORG-palm.03.R": {"rot": Quaternion(-0.075950, 0.005685, 0.739772, 0.668533), "pos": Vector3(0.001482, -0.008636, -0.017529), "scale": Vector3(0.980361, 1.068698, 1.013089)},
	"ORG-palm.04.L": {"rot": Quaternion(-0.044940, -0.017743, -0.745969, 0.664225), "pos": Vector3(-0.007764, -0.012114, -0.015106), "scale": Vector3(1.010693, 1.067785, 0.944368)},
	"ORG-palm.04.R": {"rot": Quaternion(-0.088877, 0.036050, 0.771601, 0.628835), "pos": Vector3(0.000425, -0.018004, -0.016374), "scale": Vector3(0.940737, 1.089219, 1.028470)},
	"ORG-pelvis.L": {"rot": Quaternion(-0.126373, -0.250025, 0.928049, 0.245444), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(0.999939, 0.999976, 1.000085)},
	"ORG-pelvis.R": {"rot": Quaternion(0.126373, -0.250025, 0.928049, -0.245444), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000061, 1.000024, 0.999916)},
	"ORG-shoulder.L": {"rot": Quaternion(-0.424921, -0.565192, 0.424921, 0.565192), "pos": Vector3(0.027722, 0.001421, -0.113551), "scale": Vector3(1.000000, 1.000000, 0.999999)},
	"ORG-shoulder.R": {"rot": Quaternion(-0.424921, 0.565192, -0.424921, 0.565192), "pos": Vector3(-0.027722, 0.001421, -0.113551), "scale": Vector3(1.000000, 1.000000, 0.999999)},
	"ORG-spine": {"rot": Quaternion(-0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-spine.003": {"rot": Quaternion(-0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-spine.004": {"rot": Quaternion(0.216870, 0.000256, 0.001230, 0.976200), "pos": Vector3(0.000053, -0.001476, -0.103776), "scale": Vector3(1.044101, 1.145127, 0.824788)},
	"ORG-spine.005": {"rot": Quaternion(-0.032360, -0.000458, -0.000015, 0.999476), "pos": Vector3(0.000006, -0.000000, -0.080100), "scale": Vector3(0.917721, 0.919325, 0.924589)},
	"ORG-spine.006": {"rot": Quaternion(-0.034170, -0.000023, 0.001151, 0.999415), "pos": Vector3(-0.000019, 0.001777, -0.086362), "scale": Vector3(1.558994, 1.512694, 1.996612)},
	"ORG-teeth.B": {"rot": Quaternion(0.879962, 0.000001, -0.000000, 0.475045), "pos": Vector3(0.000015, -0.029994, -0.082888), "scale": Vector3(1.000000, 1.015637, 0.984115)},
	"ORG-teeth.T": {"rot": Quaternion(-0.706996, -0.000000, -0.000000, 0.707218), "pos": Vector3(0.000013, 0.111934, 0.023461), "scale": Vector3(1.000000, 1.000039, 0.999961)},
	"breast.L.002": {"rot": Quaternion(0.118815, 0.003584, -0.132829, 0.983985), "pos": Vector3(-0.000000, 0.000000, -0.059653), "scale": Vector3(1.000003, 0.999996, 1.000001)},
	"breast.L.004": {"rot": Quaternion(-0.097057, 0.202908, -0.011520, 0.974308), "pos": Vector3(-0.000001, 0.000000, -0.131120), "scale": Vector3(1.196726, 1.300369, 1.206119)},
	"breast.R.002": {"rot": Quaternion(0.118816, -0.003584, 0.132829, 0.983985), "pos": Vector3(-0.000000, 0.000000, -0.059653), "scale": Vector3(0.999997, 1.000004, 0.999999)},
	"breast.R.004": {"rot": Quaternion(-0.097057, -0.202908, 0.011521, 0.974308), "pos": Vector3(-0.000000, -0.000000, -0.131120), "scale": Vector3(1.196733, 1.300368, 1.206113)},
	"eye_master.L": {"rot": Quaternion(0.021733, 0.706809, -0.706598, 0.025866), "pos": Vector3(0.031626, 0.095497, -0.025401), "scale": Vector3(0.521591, 0.573444, 0.573412)},
	"eye_master.R": {"rot": Quaternion(-0.021733, 0.706808, -0.706598, -0.025866), "pos": Vector3(-0.031619, 0.095493, -0.025412), "scale": Vector3(0.521568, 0.573469, 0.573413)},
	"jaw_master": {"rot": Quaternion(0.958260, -0.000001, -0.000001, 0.285897), "pos": Vector3(0.000002, 0.037720, -0.008147), "scale": Vector3(1.000000, 1.038536, 0.959918)},
	"spine_fk": {"rot": Quaternion(0.902278, 0.000001, 0.000013, 0.431156), "pos": Vector3(-0.000001, -0.016493, 0.000001), "scale": Vector3(1.036265, 0.999999, 1.000000)},
	"spine_fk.001": {"rot": Quaternion(0.785634, 0.000000, 0.000000, 0.618692), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 0.999999)},
	"spine_fk.002": {"rot": Quaternion(0.641567, 0.000000, -0.000000, 0.767067), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"spine_fk.003": {"rot": Quaternion(0.579213, 0.000000, 0.000000, 0.815176), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"thigh_tweak.L": {"rot": Quaternion(-0.023694, 0.000786, 0.030126, 0.999265), "pos": Vector3(-0.018340, -0.002048, -0.002148), "scale": Vector3(1.131799, 1.123608, 1.010617)},
	"thigh_tweak.R": {"rot": Quaternion(-0.013898, -0.000930, 0.018150, 0.999738), "pos": Vector3(-0.005542, 0.001060, -0.001634), "scale": Vector3(1.117747, 1.141896, 1.004707)},
	"torso": {"rot": Quaternion(0.330567, -0.003683, 0.042155, 0.942834), "pos": Vector3(0.002753, -0.707285, 0.101931), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"tweak_spine": {"rot": Quaternion(0.000000, 0.000002, 0.000001, 1.000000), "pos": Vector3(-0.000018, -0.000000, 0.151457), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"tweak_spine.003": {"rot": Quaternion(0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000000, -0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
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
	"DEF-spine": {"rot": Quaternion(0.366339, 0.333831, 0.631750, 0.596024), "pos": Vector3(-0.020517, -0.008014, 0.235631), "scale": Vector3(1.118336, 1.118334, 1.118335)},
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
