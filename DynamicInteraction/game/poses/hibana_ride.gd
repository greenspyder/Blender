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
	var w := sin(TAU * fposmod(t * 0.6, 1.0))
	return {"DEF-spine": {"rot": Vector3(0.10 * w, 0.0, 0.0), "pos": Vector3(0.0, 0.018 * w, 0.0)}}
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
	"DEF-ass.L": {"rot": Quaternion(-0.629614, 0.021809, -0.030040, -0.776021), "pos": Vector3(-0.000148, 0.002435, 0.001213), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ass.R": {"rot": Quaternion(-0.629613, -0.021809, 0.030040, -0.776021), "pos": Vector3(0.000148, 0.002435, 0.001213), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-breast.L": {"rot": Quaternion(0.173567, -0.001690, -0.005289, -0.984806), "pos": Vector3(-0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-breast.R": {"rot": Quaternion(0.173567, 0.001690, 0.005289, -0.984806), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.L": {"rot": Quaternion(0.056108, 0.552141, 0.519168, 0.649967), "pos": Vector3(0.123332, 0.062465, 0.147639), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.L.001": {"rot": Quaternion(-0.229537, 0.003129, 0.013927, 0.973195), "pos": Vector3(0.000000, 0.034678, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.L.002": {"rot": Quaternion(-0.258753, 0.007961, 0.051266, 0.964549), "pos": Vector3(-0.000000, 0.035312, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.L.003": {"rot": Quaternion(-0.197357, 0.004239, 0.070547, 0.977781), "pos": Vector3(0.000000, 0.020230, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.L.004": {"rot": Quaternion(-0.432644, 0.091367, 0.896761, 0.017061), "pos": Vector3(0.032513, 0.065057, 0.185100), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R": {"rot": Quaternion(0.056107, -0.552141, -0.519167, 0.649968), "pos": Vector3(-0.123332, 0.062465, 0.147639), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R.001": {"rot": Quaternion(-0.229538, -0.003130, -0.013930, 0.973195), "pos": Vector3(0.000000, 0.034678, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R.002": {"rot": Quaternion(-0.258758, -0.007962, -0.051270, 0.964548), "pos": Vector3(-0.000000, 0.035312, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R.003": {"rot": Quaternion(-0.197347, -0.004237, -0.070538, 0.977783), "pos": Vector3(-0.000000, 0.020230, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R.004": {"rot": Quaternion(-0.432645, -0.091368, -0.896760, 0.017061), "pos": Vector3(-0.032513, 0.065057, 0.185100), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.L": {"rot": Quaternion(-0.030893, -0.390394, -0.025538, 0.919775), "pos": Vector3(0.126827, 0.027034, 0.131023), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.661243, -0.317048, 0.182380, 0.654963), "pos": Vector3(0.131750, 0.096049, 0.128468), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.220136, -0.002710, 0.256121, 0.941241), "pos": Vector3(0.000000, 0.087774, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.L.003": {"rot": Quaternion(0.794665, -0.231151, 0.549652, 0.113843), "pos": Vector3(0.030207, 0.088443, 0.205163), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.R": {"rot": Quaternion(-0.030893, 0.390394, 0.025538, 0.919775), "pos": Vector3(-0.126827, 0.027034, 0.131023), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.R.001": {"rot": Quaternion(0.661244, 0.317047, -0.182380, 0.654962), "pos": Vector3(-0.131750, 0.096049, 0.128468), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.220135, 0.002710, -0.256121, 0.941241), "pos": Vector3(-0.000000, 0.087774, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.R.003": {"rot": Quaternion(0.794665, 0.231151, -0.549652, 0.113843), "pos": Vector3(-0.030208, 0.088443, 0.205163), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.B.L": {"rot": Quaternion(-0.548738, -0.287439, -0.349478, 0.702944), "pos": Vector3(0.033815, -0.068228, 0.191260), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.652891, 0.000207, 0.079145, 0.753305), "pos": Vector3(0.000000, 0.113509, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.B.R": {"rot": Quaternion(-0.548739, 0.287438, 0.349478, 0.702944), "pos": Vector3(-0.033815, -0.068228, 0.191260), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.652892, -0.000207, -0.079145, 0.753305), "pos": Vector3(0.000000, 0.113509, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.T.L": {"rot": Quaternion(0.814253, -0.352343, -0.425541, 0.178217), "pos": Vector3(0.126827, 0.027034, 0.131023), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.367915, 0.008668, 0.499027, 0.784561), "pos": Vector3(-0.000000, 0.074057, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.T.R": {"rot": Quaternion(0.814253, 0.352342, 0.425542, 0.178216), "pos": Vector3(-0.126827, 0.027034, 0.131023), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.367915, -0.008667, -0.499028, 0.784560), "pos": Vector3(-0.000000, 0.074057, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-chin": {"rot": Quaternion(-0.680287, 0.000000, -0.000000, 0.732946), "pos": Vector3(-0.000000, 0.178153, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-chin.001": {"rot": Quaternion(-0.531580, -0.000000, -0.000000, 0.847008), "pos": Vector3(0.000000, 0.022959, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-chin.L": {"rot": Quaternion(-0.487965, 0.002501, 0.271545, 0.829547), "pos": Vector3(-0.000000, 0.088358, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-chin.R": {"rot": Quaternion(-0.487964, -0.002501, -0.271545, 0.829547), "pos": Vector3(0.000000, 0.088358, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L.001": {"rot": Quaternion(-0.404866, -0.002722, -0.173841, 0.897694), "pos": Vector3(-0.000000, 0.045570, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L.002": {"rot": Quaternion(-0.873736, -0.008434, -0.371872, 0.313409), "pos": Vector3(0.009500, 0.064059, -0.021941), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L.003": {"rot": Quaternion(-0.535835, 0.003537, -0.193024, 0.821955), "pos": Vector3(0.000000, 0.041813, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L.004": {"rot": Quaternion(0.660273, 0.002945, 0.261801, 0.703911), "pos": Vector3(0.010693, 0.000264, -0.027301), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R": {"rot": Quaternion(0.000000, -0.000000, -0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R.001": {"rot": Quaternion(-0.404866, 0.002722, 0.173841, 0.897694), "pos": Vector3(0.000000, 0.045570, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R.002": {"rot": Quaternion(-0.873736, 0.008434, 0.371872, 0.313409), "pos": Vector3(-0.009500, 0.064059, -0.021941), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R.003": {"rot": Quaternion(-0.535836, -0.003538, 0.193024, 0.821954), "pos": Vector3(-0.000000, 0.041813, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R.004": {"rot": Quaternion(0.660273, -0.002946, -0.261801, 0.703911), "pos": Vector3(-0.010693, 0.000264, -0.027301), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye.L": {"rot": Quaternion(-0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye.R": {"rot": Quaternion(-0.000000, -0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_iris.L": {"rot": Quaternion(0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, 0.035797, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_iris.R": {"rot": Quaternion(0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(0.000000, 0.035797, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_master.L": {"rot": Quaternion(-0.000001, -0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, -0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_master.R": {"rot": Quaternion(-0.000001, -0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, -0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.128512, -0.011999, -0.044916, 0.990618), "pos": Vector3(-0.000688, 0.070384, 0.000216), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.128513, 0.012000, 0.044915, 0.990618), "pos": Vector3(0.000689, 0.070385, 0.000215), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_index.02.L": {"rot": Quaternion(-0.129235, 0.004590, -0.014416, 0.991499), "pos": Vector3(0.000000, 0.050267, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_index.02.R": {"rot": Quaternion(-0.129238, -0.004590, 0.014418, 0.991498), "pos": Vector3(0.000000, 0.050617, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_index.03.L": {"rot": Quaternion(-0.007838, 0.007365, 0.008967, 0.999902), "pos": Vector3(-0.000000, 0.027780, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_index.03.R": {"rot": Quaternion(-0.007835, -0.007365, -0.008969, 0.999902), "pos": Vector3(-0.000000, 0.027974, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.063700, -0.070811, 0.057247, 0.993806), "pos": Vector3(0.000114, 0.071180, -0.000438), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_middle.01.R": {"rot": Quaternion(0.063701, 0.070811, -0.057248, 0.993806), "pos": Vector3(-0.000114, 0.071180, -0.000438), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_middle.02.L": {"rot": Quaternion(-0.112142, 0.031156, -0.021043, 0.992981), "pos": Vector3(0.000000, 0.059844, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_middle.02.R": {"rot": Quaternion(-0.112146, -0.031156, 0.021046, 0.992980), "pos": Vector3(0.000000, 0.060260, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_middle.03.L": {"rot": Quaternion(-0.017635, -0.027135, 0.003595, 0.999470), "pos": Vector3(0.000000, 0.025074, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_middle.03.R": {"rot": Quaternion(-0.017632, 0.027135, -0.003598, 0.999470), "pos": Vector3(0.000000, 0.025249, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(0.032005, -0.063841, 0.147957, 0.986412), "pos": Vector3(0.000750, 0.072487, 0.000036), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(0.032006, 0.063840, -0.147958, 0.986412), "pos": Vector3(-0.000750, 0.072488, 0.000036), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(-0.121125, -0.039979, 0.042275, 0.990931), "pos": Vector3(-0.000000, 0.044292, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(-0.121128, 0.039979, -0.042273, 0.990930), "pos": Vector3(-0.000000, 0.044600, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(-0.026349, -0.034491, 0.013983, 0.998960), "pos": Vector3(0.000000, 0.019644, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(-0.026353, 0.034491, -0.013981, 0.998960), "pos": Vector3(-0.000000, 0.019781, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_ring.01.L": {"rot": Quaternion(0.041020, -0.007550, 0.118805, 0.992041), "pos": Vector3(0.000651, 0.072233, -0.000214), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_ring.01.R": {"rot": Quaternion(0.041020, 0.007550, -0.118805, 0.992041), "pos": Vector3(-0.000651, 0.072233, -0.000214), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_ring.02.L": {"rot": Quaternion(-0.121372, -0.001798, 0.006543, 0.992584), "pos": Vector3(-0.000000, 0.060174, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_ring.02.R": {"rot": Quaternion(-0.121367, 0.001798, -0.006546, 0.992584), "pos": Vector3(0.000000, 0.060593, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_ring.03.L": {"rot": Quaternion(-0.016408, -0.064040, 0.003849, 0.997805), "pos": Vector3(-0.000000, 0.023728, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_ring.03.R": {"rot": Quaternion(-0.016414, 0.064039, -0.003846, 0.997805), "pos": Vector3(0.000000, 0.023893, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-foot.L": {"rot": Quaternion(-0.725936, -0.000170, 0.003102, 0.687755), "pos": Vector3(-0.000000, 0.238056, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-foot.R": {"rot": Quaternion(-0.725938, 0.000485, -0.002966, 0.687754), "pos": Vector3(-0.000000, 0.238056, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forearm.L": {"rot": Quaternion(-0.003596, 0.001342, 0.005027, 0.999980), "pos": Vector3(-0.000000, 0.115659, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forearm.L.001": {"rot": Quaternion(-0.000000, -0.569007, -0.000000, 0.822332), "pos": Vector3(0.000000, 0.091738, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forearm.R": {"rot": Quaternion(-0.003598, -0.001338, -0.005025, 0.999980), "pos": Vector3(-0.000000, 0.115697, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forearm.R.001": {"rot": Quaternion(0.000001, 0.569014, -0.000001, 0.822328), "pos": Vector3(-0.000000, 0.091775, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.L": {"rot": Quaternion(0.706849, -0.028558, 0.704882, 0.051861), "pos": Vector3(0.035284, 0.132859, 0.203684), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.771849, -0.027702, 0.620559, 0.135606), "pos": Vector3(0.081553, 0.135743, 0.188066), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.937320, -0.056438, 0.343870, -0.000183), "pos": Vector3(0.135652, 0.132740, 0.129914), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.R": {"rot": Quaternion(0.706853, 0.028557, -0.704879, 0.051860), "pos": Vector3(-0.035284, 0.132859, 0.203684), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.R.001": {"rot": Quaternion(0.771849, 0.027703, -0.620558, 0.135605), "pos": Vector3(-0.081553, 0.135743, 0.188066), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.R.002": {"rot": Quaternion(0.937320, 0.056438, -0.343870, -0.000183), "pos": Vector3(-0.135652, 0.132740, 0.129914), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-hand.L": {"rot": Quaternion(0.015318, -0.568992, -0.059525, 0.820043), "pos": Vector3(0.000000, 0.091738, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-hand.R": {"rot": Quaternion(0.015128, 0.568999, 0.059465, 0.820046), "pos": Vector3(-0.000000, 0.091775, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw": {"rot": Quaternion(-0.410708, 0.000001, -0.000001, 0.911767), "pos": Vector3(0.000000, 0.135588, 0.048109), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw.L": {"rot": Quaternion(0.290804, -0.046983, 0.162035, 0.941791), "pos": Vector3(0.135877, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw.L.001": {"rot": Quaternion(-0.300644, 0.000699, 0.160882, 0.940069), "pos": Vector3(-0.000000, 0.068086, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw.R": {"rot": Quaternion(0.290804, 0.046983, -0.162035, 0.941791), "pos": Vector3(-0.135877, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw.R.001": {"rot": Quaternion(-0.300644, -0.000699, -0.160882, 0.940069), "pos": Vector3(0.000000, 0.068087, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw_master": {"rot": Quaternion(-0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000000, -0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.L": {"rot": Quaternion(0.233044, -0.550951, 0.640075, 0.482128), "pos": Vector3(0.018759, 0.040344, -0.007084), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.106858, -0.017446, -0.129253, 0.985683), "pos": Vector3(-0.000000, 0.009840, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.244340, -0.025415, -0.152416, 0.957299), "pos": Vector3(-0.000000, 0.012902, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.022240, -0.014026, -0.329861, 0.943663), "pos": Vector3(-0.000000, 0.014823, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.R": {"rot": Quaternion(0.233060, 0.550944, -0.640060, 0.482148), "pos": Vector3(-0.018759, 0.040344, -0.007084), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.106856, 0.017453, 0.129183, 0.985692), "pos": Vector3(-0.000000, 0.009839, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.244343, 0.025405, 0.152458, 0.957292), "pos": Vector3(-0.000000, 0.012903, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.022247, 0.014029, 0.329860, 0.943663), "pos": Vector3(-0.000000, 0.014823, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.L": {"rot": Quaternion(0.582974, 0.399804, 0.011827, 0.707219), "pos": Vector3(-0.022739, 0.033010, -0.000681), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.143594, 0.034849, -0.359327, 0.921439), "pos": Vector3(0.000000, 0.011555, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.170140, 0.033711, -0.199099, 0.964508), "pos": Vector3(0.000000, 0.016797, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.245828, 0.000161, -0.316576, 0.916159), "pos": Vector3(-0.000000, 0.011413, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.R": {"rot": Quaternion(0.582967, -0.399810, -0.011821, 0.707221), "pos": Vector3(0.022739, 0.033010, -0.000680), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.143595, -0.034845, 0.359302, 0.921449), "pos": Vector3(0.000000, 0.011555, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.170138, -0.033717, 0.199133, 0.964501), "pos": Vector3(-0.000000, 0.016797, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.245828, -0.000156, 0.316556, 0.916166), "pos": Vector3(0.000000, 0.011414, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.B.L": {"rot": Quaternion(-0.753345, -0.533308, 0.287678, -0.255528), "pos": Vector3(-0.000000, 0.153811, -0.063976), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.085829, 0.029629, 0.159585, 0.983000), "pos": Vector3(-0.000000, 0.018578, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.B.R": {"rot": Quaternion(-0.753345, 0.533309, -0.287678, -0.255528), "pos": Vector3(-0.000000, 0.153811, -0.063976), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.085828, -0.029629, -0.159587, 0.982999), "pos": Vector3(-0.000000, 0.018578, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.T.L": {"rot": Quaternion(-0.707251, -0.506507, 0.232482, -0.434971), "pos": Vector3(-0.000000, 0.143755, -0.081264), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.T.L.001": {"rot": Quaternion(0.000429, -0.081716, 0.194737, 0.977446), "pos": Vector3(0.000000, 0.019885, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.T.R": {"rot": Quaternion(-0.707250, 0.506507, -0.232482, -0.434971), "pos": Vector3(-0.000000, 0.143755, -0.081264), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.T.R.001": {"rot": Quaternion(0.000429, 0.081716, -0.194739, 0.977445), "pos": Vector3(-0.000000, 0.019885, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose": {"rot": Quaternion(0.980563, -0.000000, 0.000000, 0.196202), "pos": Vector3(-0.000000, 0.035254, 0.200675), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.001": {"rot": Quaternion(-0.143642, 0.000000, -0.000000, 0.989630), "pos": Vector3(0.000000, 0.028350, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.002": {"rot": Quaternion(0.000000, 0.494701, -0.869063, 0.000000), "pos": Vector3(-0.000000, 0.034063, 0.018345), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.003": {"rot": Quaternion(0.257607, 0.000000, -0.000000, 0.966250), "pos": Vector3(-0.000000, 0.019785, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.004": {"rot": Quaternion(0.997635, -0.000000, 0.000000, 0.068731), "pos": Vector3(-0.000000, -0.044889, 0.211953), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.L": {"rot": Quaternion(-0.000048, -0.177226, 0.008006, 0.984138), "pos": Vector3(-0.000000, 0.057657, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.L.001": {"rot": Quaternion(0.204330, -0.095089, -0.277872, 0.933807), "pos": Vector3(-0.021421, 0.000061, -0.001039), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.R": {"rot": Quaternion(-0.000048, 0.177226, -0.008006, 0.984138), "pos": Vector3(0.000000, 0.057657, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.R.001": {"rot": Quaternion(-0.204330, -0.095089, -0.277872, -0.933807), "pos": Vector3(0.021421, 0.000061, -0.001039), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.01.L": {"rot": Quaternion(-0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.01.R": {"rot": Quaternion(0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.02.L": {"rot": Quaternion(0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.02.R": {"rot": Quaternion(0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, -0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.03.L": {"rot": Quaternion(-0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.03.R": {"rot": Quaternion(0.000000, -0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.04.L": {"rot": Quaternion(0.000001, -0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, -0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.04.R": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-pelvis.L": {"rot": Quaternion(0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-pelvis.R": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shin.L": {"rot": Quaternion(0.701185, -0.003914, 0.004061, 0.712958), "pos": Vector3(0.000000, 0.230021, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shin.L.001": {"rot": Quaternion(0.000000, -0.000928, -0.000000, 1.000000), "pos": Vector3(-0.000000, 0.238056, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shin.R": {"rot": Quaternion(0.701182, 0.003852, -0.004154, 0.712960), "pos": Vector3(0.000000, 0.230021, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shin.R.001": {"rot": Quaternion(-0.000000, 0.000804, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.238056, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shoulder.L": {"rot": Quaternion(-0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shoulder.R": {"rot": Quaternion(-0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine": {"rot": Quaternion(0.958617, 0.000000, 0.000000, 0.284700), "pos": Vector3(-0.000000, 0.055563, 0.958798), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine.001": {"rot": Quaternion(-0.259937, -0.000021, -0.000093, 0.965626), "pos": Vector3(-0.000000, 0.148370, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine.002": {"rot": Quaternion(-0.159818, -0.000080, -0.000271, 0.987146), "pos": Vector3(0.000000, 0.140022, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine.003": {"rot": Quaternion(-0.091555, -0.000056, 0.000085, 0.995800), "pos": Vector3(-0.000000, 0.115109, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine.004": {"rot": Quaternion(0.238218, -0.000038, 0.000709, 0.971211), "pos": Vector3(-0.000000, 0.106381, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine.005": {"rot": Quaternion(-0.135298, -0.000036, -0.000445, 0.990805), "pos": Vector3(0.000000, 0.067645, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine.006": {"rot": Quaternion(-0.012174, 0.000000, -0.000000, 0.999926), "pos": Vector3(-0.000000, 0.067500, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-teeth.B": {"rot": Quaternion(0.000000, -0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-teeth.T": {"rot": Quaternion(0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-temple.L": {"rot": Quaternion(-0.993983, 0.093444, -0.008642, 0.056495), "pos": Vector3(0.149500, 0.082951, 0.074725), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-temple.R": {"rot": Quaternion(-0.993983, -0.093444, 0.008642, 0.056495), "pos": Vector3(-0.149500, 0.082951, 0.074725), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thigh.L": {"rot": Quaternion(0.501471, 0.224489, 0.048676, 0.834123), "pos": Vector3(0.096384, 0.067777, 0.019910), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thigh.L.001": {"rot": Quaternion(-0.000000, 0.000085, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.230021, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thigh.R": {"rot": Quaternion(0.501469, -0.224494, -0.048667, 0.834124), "pos": Vector3(-0.096384, 0.067777, 0.019910), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thigh.R.001": {"rot": Quaternion(-0.000000, -0.000195, 0.000000, 1.000000), "pos": Vector3(-0.000000, 0.230021, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.01.L": {"rot": Quaternion(-0.064849, 0.708030, 0.171975, 0.681845), "pos": Vector3(0.000174, -0.002335, 0.013870), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.01.R": {"rot": Quaternion(-0.064849, -0.708030, -0.171976, 0.681845), "pos": Vector3(-0.000174, -0.002334, 0.013870), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.041549, 0.012233, -0.027410, 0.998685), "pos": Vector3(0.000000, 0.084562, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.041548, -0.012233, 0.027409, 0.998686), "pos": Vector3(-0.000000, 0.085151, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.03.L": {"rot": Quaternion(-0.098440, -0.015687, -0.022151, 0.994773), "pos": Vector3(0.000000, 0.030633, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.03.R": {"rot": Quaternion(-0.098437, 0.015687, 0.022153, 0.994773), "pos": Vector3(0.000000, 0.030846, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-toe.L": {"rot": Quaternion(-0.000014, 0.982282, -0.187408, 0.000053), "pos": Vector3(0.000000, 0.126797, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-toe.R": {"rot": Quaternion(-0.000006, 0.982283, -0.187406, 0.000052), "pos": Vector3(0.000000, 0.126797, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-tongue": {"rot": Quaternion(0.928352, 0.000000, 0.000000, 0.371702), "pos": Vector3(-0.000000, 0.134071, -0.046123), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-tongue.001": {"rot": Quaternion(-0.179217, -0.000000, -0.000000, 0.983810), "pos": Vector3(-0.000000, 0.025104, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-tongue.002": {"rot": Quaternion(-0.355449, 0.000000, -0.000000, 0.934696), "pos": Vector3(0.000000, 0.033328, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-upper_arm.L": {"rot": Quaternion(-0.657561, 0.230104, 0.271872, 0.663891), "pos": Vector3(-0.000862, 0.115608, -0.031376), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(0.000000, 0.001342, 0.000001, 0.999999), "pos": Vector3(0.000000, 0.115660, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-upper_arm.R": {"rot": Quaternion(-0.657507, -0.230248, -0.271995, 0.663844), "pos": Vector3(0.000862, 0.115608, -0.031376), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(-0.000000, -0.001338, 0.000001, 0.999999), "pos": Vector3(-0.000000, 0.115697, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"MCH-eye.L": {"rot": Quaternion(0.002290, -0.000001, 0.022724, 0.999739), "pos": Vector3(0.000000, -0.036917, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"MCH-eye.R": {"rot": Quaternion(0.002290, 0.000001, -0.022724, 0.999739), "pos": Vector3(-0.000000, -0.036917, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"MCH-jaw_master_bottom": {"rot": Quaternion(0.956095, -0.000000, 0.000000, 0.293056), "pos": Vector3(-0.000000, 0.010986, 0.066326), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"MCH-jaw_master_top": {"rot": Quaternion(0.956096, -0.000000, 0.000000, 0.293055), "pos": Vector3(-0.000000, 0.010986, 0.066326), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"MCH-spine": {"rot": Quaternion(-0.785633, 0.000000, 0.000000, 0.618692), "pos": Vector3(0.000000, -0.105659, 0.003599), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"MCH-spine.001": {"rot": Quaternion(-0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000000, -0.065223, 0.126200), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"MCH-spine.002": {"rot": Quaternion(-0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000053, -0.065453, 0.145214), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"MCH-spine.003": {"rot": Quaternion(-0.641567, -0.000000, -0.000000, 0.767067), "pos": Vector3(0.000058, 0.114779, 0.000981), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"MCH-thigh_tweak.L": {"rot": Quaternion(0.943991, 0.002330, -0.000910, 0.329961), "pos": Vector3(0.102390, 0.069326, 0.018330), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"MCH-thigh_tweak.R": {"rot": Quaternion(0.943991, -0.002345, 0.000916, 0.329961), "pos": Vector3(-0.102390, 0.069326, 0.018330), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"MCH-torso.parent": {"rot": Quaternion(-0.707107, 0.000000, 0.000000, 0.707107), "pos": Vector3(0.000000, 1.123403, -0.006307), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-breast.L": {"rot": Quaternion(-0.024750, 0.404944, 0.913999, 0.003777), "pos": Vector3(0.090529, 0.101775, -0.048059), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-breast.R": {"rot": Quaternion(-0.024750, -0.404944, -0.913999, 0.003777), "pos": Vector3(-0.090529, 0.101775, -0.048059), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-ear.L": {"rot": Quaternion(0.013792, -0.098521, -0.078542, 0.991935), "pos": Vector3(0.136241, -0.016288, 0.054135), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-ear.R": {"rot": Quaternion(0.013792, 0.098521, 0.078542, 0.991935), "pos": Vector3(-0.136241, -0.016288, 0.054135), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-eye.L": {"rot": Quaternion(0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, -0.036917, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-eye.R": {"rot": Quaternion(0.000000, -0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, -0.036917, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-face": {"rot": Quaternion(-0.022897, -0.000000, -0.000000, 0.999738), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-jaw_master": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-nose_master": {"rot": Quaternion(-0.000000, 0.705846, 0.708365, 0.000000), "pos": Vector3(-0.000000, -0.038604, 0.201443), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-palm.01.L": {"rot": Quaternion(0.012483, 0.735519, 0.073815, 0.673355), "pos": Vector3(-0.002439, 0.022887, 0.013470), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-palm.01.R": {"rot": Quaternion(0.012482, -0.735520, -0.073815, 0.673355), "pos": Vector3(0.002439, 0.022887, 0.013470), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-palm.02.L": {"rot": Quaternion(-0.003358, 0.740178, -0.008756, 0.672345), "pos": Vector3(-0.005718, 0.026010, 0.000294), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-palm.02.R": {"rot": Quaternion(-0.003358, -0.740178, 0.008756, 0.672345), "pos": Vector3(0.005718, 0.026010, 0.000294), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-palm.03.L": {"rot": Quaternion(-0.026702, 0.705052, -0.051861, 0.706752), "pos": Vector3(-0.006327, 0.025457, -0.012324), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-palm.03.R": {"rot": Quaternion(-0.026702, -0.705052, 0.051861, 0.706752), "pos": Vector3(0.006327, 0.025457, -0.012324), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-palm.04.L": {"rot": Quaternion(-0.035085, 0.741244, -0.079435, 0.665594), "pos": Vector3(-0.005608, 0.023181, -0.024621), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-palm.04.R": {"rot": Quaternion(-0.035085, -0.741244, 0.079435, 0.665594), "pos": Vector3(0.005608, 0.023181, -0.024621), "scale": Vector3(1.000000, 1.000000, 1.000000)},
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
	"breast.L.002": {"rot": Quaternion(0.151275, 0.122594, 0.013618, 0.980766), "pos": Vector3(-0.000000, 0.110090, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.L.004": {"rot": Quaternion(-0.112942, -0.002858, 0.232457, 0.966023), "pos": Vector3(-0.000000, 0.185912, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.R.002": {"rot": Quaternion(0.151275, -0.122594, -0.013618, 0.980766), "pos": Vector3(0.000000, 0.110090, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.R.004": {"rot": Quaternion(-0.112942, 0.002858, -0.232457, 0.966023), "pos": Vector3(0.000000, 0.185912, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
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
## RE-DERIVADO sem shear (2026-12-12, frente corpo-dele): rotacoes globais ja
## eram as do Blender (polar p50 0,0 deg) e origens = Blender+translacao
## (+levantamentos deliberados); a doenca era so a anisotropia da base global
## (sv p50 1.56, shear p90 0.43). Base global alvo =
## magnitude_geometrica * polar(base antiga): sv -> 1,000, shear -> 0, origens
## e volume preservados, escala local uniforme. Ver
## scratch/corpo-dele-reconstrucao/CORPO_DELE_CLEAN_REPORT.md.
const MALE_BASE_POSE := {
	"DEF-breast.L": {"rot": Quaternion(0.088172, 0.073131, 0.644924, 0.755613), "pos": Vector3(0.712014, -0.111985, -0.905269), "scale": Vector3(1.244665, 1.244665, 1.244665)},
	"DEF-breast.R": {"rot": Quaternion(0.098327, 0.073131, 0.643454, 0.755613), "pos": Vector3(0.570261, 0.083923, -0.913508), "scale": Vector3(1.244666, 1.244666, 1.244666)},
	"DEF-brow.B.L": {"rot": Quaternion(0.384606, 0.912273, 0.130243, 0.053596), "pos": Vector3(-0.522851, -0.821097, -0.232208), "scale": Vector3(1.118334, 1.118334, 1.118334)},
	"DEF-brow.B.L.001": {"rot": Quaternion(-0.251233, 0.004432, 0.019262, 0.967725), "pos": Vector3(-0.000001, 0.026927, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.L.002": {"rot": Quaternion(-0.304000, 0.009497, 0.060814, 0.950682), "pos": Vector3(-0.000000, 0.025907, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.L.003": {"rot": Quaternion(-0.206725, 0.003954, 0.071039, 0.975809), "pos": Vector3(-0.000000, 0.015337, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.L.004": {"rot": Quaternion(0.372391, 0.252246, 0.892906, -0.020411), "pos": Vector3(-0.483163, -0.795620, -0.166595), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-brow.B.R": {"rot": Quaternion(-0.430756, 0.023106, -0.369069, 0.823227), "pos": Vector3(-0.502958, -0.758690, -0.032285), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-brow.B.R.001": {"rot": Quaternion(-0.251230, -0.004434, -0.019271, 0.967725), "pos": Vector3(0.000001, 0.026928, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R.002": {"rot": Quaternion(-0.304002, -0.009491, -0.060792, 0.950682), "pos": Vector3(-0.000000, 0.025906, -0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R.003": {"rot": Quaternion(-0.206732, -0.003958, -0.071067, 0.975805), "pos": Vector3(0.000000, 0.015337, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R.004": {"rot": Quaternion(0.958564, 0.106013, 0.263395, 0.023235), "pos": Vector3(-0.477201, -0.776915, -0.106674), "scale": Vector3(1.118334, 1.118334, 1.118334)},
	"DEF-brow.T.L": {"rot": Quaternion(-0.211215, 0.413586, -0.036969, 0.884855), "pos": Vector3(-0.535691, -0.853408, -0.223981), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.480100, 0.231713, -0.402729, 0.744058), "pos": Vector3(-0.542669, -0.795435, -0.249798), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.230458, 0.001449, 0.250760, 0.940216), "pos": Vector3(0.000000, 0.068701, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.L.003": {"rot": Quaternion(0.875619, -0.089461, -0.192877, 0.433690), "pos": Vector3(-0.465318, -0.780957, -0.170685), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-brow.T.R": {"rot": Quaternion(-0.067584, 0.942637, -0.065265, 0.320326), "pos": Vector3(-0.515234, -0.789232, -0.018393), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-brow.T.R.001": {"rot": Quaternion(-0.268579, -0.586568, 0.715037, -0.269306), "pos": Vector3(-0.520700, -0.726515, -0.029012), "scale": Vector3(1.118334, 1.118334, 1.118334)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.230460, -0.001449, -0.250759, 0.940216), "pos": Vector3(-0.000000, 0.068700, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.R.003": {"rot": Quaternion(-0.127032, -0.143929, 0.978986, 0.068807), "pos": Vector3(-0.459762, -0.763528, -0.114851), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-cheek.B.L": {"rot": Quaternion(-0.734999, 0.335815, 0.152942, 0.568870), "pos": Vector3(-0.471815, -0.907659, -0.132614), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.666127, 0.000000, 0.080985, 0.741428), "pos": Vector3(-0.000000, 0.085694, -0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.B.R": {"rot": Quaternion(-0.175458, 0.790380, 0.544177, 0.219964), "pos": Vector3(-0.465877, -0.889032, -0.072939), "scale": Vector3(1.118334, 1.118334, 1.118334)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.666127, -0.000000, -0.080985, 0.741428), "pos": Vector3(0.000001, 0.085694, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.T.L": {"rot": Quaternion(-0.171778, 0.217995, 0.857867, -0.432476), "pos": Vector3(-0.535691, -0.853408, -0.223981), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.371602, 0.000001, 0.522112, 0.767666), "pos": Vector3(0.000001, 0.058252, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.T.R": {"rot": Quaternion(0.863651, 0.339411, -0.372648, 0.006426), "pos": Vector3(-0.515234, -0.789232, -0.018393), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.371601, -0.000001, -0.522111, 0.767667), "pos": Vector3(-0.000001, 0.058251, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-chin": {"rot": Quaternion(0.554219, 0.236357, 0.701009, -0.381527), "pos": Vector3(-0.485235, 0.739862, 0.644529), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-chin.001": {"rot": Quaternion(-0.505829, -0.000001, -0.000001, 0.862634), "pos": Vector3(0.000000, 0.018715, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-chin.L": {"rot": Quaternion(-0.526525, -0.000001, 0.288905, 0.799566), "pos": Vector3(-0.000001, 0.069995, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-chin.R": {"rot": Quaternion(-0.526525, 0.000000, -0.288905, 0.799566), "pos": Vector3(0.000001, 0.069995, 0.000000), "scale": Vector3(0.999999, 0.999999, 0.999999)},
	"DEF-ear.L": {"rot": Quaternion(-0.244754, 0.705127, -0.071627, 0.661635), "pos": Vector3(-0.604187, -0.984533, -0.101037), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-ear.L.001": {"rot": Quaternion(-0.603247, 0.623161, 0.108475, 0.485795), "pos": Vector3(-0.614603, -0.948346, -0.118711), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-ear.L.002": {"rot": Quaternion(0.917231, -0.182061, -0.352132, 0.039287), "pos": Vector3(-0.637499, -0.941705, -0.130755), "scale": Vector3(1.118334, 1.118334, 1.118334)},
	"DEF-ear.L.003": {"rot": Quaternion(-0.517758, 0.000000, -0.192016, 0.833701), "pos": Vector3(0.000000, 0.033812, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L.004": {"rot": Quaternion(0.443235, 0.519928, -0.348253, 0.641823), "pos": Vector3(-0.627487, -0.993889, -0.106345), "scale": Vector3(1.118334, 1.118334, 1.118334)},
	"DEF-ear.R": {"rot": Quaternion(0.007534, 0.740119, -0.120021, 0.661636), "pos": Vector3(-0.575450, -0.737673, -0.118449), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-ear.R.001": {"rot": Quaternion(-0.135696, 0.713547, 0.298960, 0.618919), "pos": Vector3(-0.568379, -0.697278, -0.125425), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-ear.R.002": {"rot": Quaternion(-0.302730, 0.328280, 0.859671, 0.248098), "pos": Vector3(-0.583435, -0.676327, -0.118515), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-ear.R.003": {"rot": Quaternion(-0.517759, 0.000001, 0.192018, 0.833699), "pos": Vector3(0.000000, 0.033812, 0.000000), "scale": Vector3(0.999999, 0.999999, 0.999999)},
	"DEF-ear.R.004": {"rot": Quaternion(-0.251135, -0.441104, 0.741446, -0.438881), "pos": Vector3(-0.597836, -0.731883, -0.107320), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-eye.L": {"rot": Quaternion(0.121660, -0.109632, 0.731723, 0.661635), "pos": Vector3(0.600875, -0.248750, -0.868231), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-eye.R": {"rot": Quaternion(0.122956, -0.108030, 0.731744, 0.661635), "pos": Vector3(0.485498, -0.129246, -0.829584), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-eye_iris.L": {"rot": Quaternion(-0.000001, -0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000000, 0.043891, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_iris.R": {"rot": Quaternion(-0.000001, 0.000000, -0.000000, 1.000000), "pos": Vector3(0.000001, 0.043890, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_master.L": {"rot": Quaternion(0.122310, -0.088837, 0.734430, 0.661635), "pos": Vector3(0.602569, -0.268393, -0.861178), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-eye_master.R": {"rot": Quaternion(0.122311, -0.088837, 0.734429, 0.661635), "pos": Vector3(0.484566, -0.155001, -0.825707), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.124889, -0.028997, -0.042076, 0.990854), "pos": Vector3(-0.015252, 0.057609, 0.003483), "scale": Vector3(1.000217, 1.000217, 1.000217)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.114445, 0.025828, 0.044512, 0.992096), "pos": Vector3(0.009686, 0.060176, -0.003116), "scale": Vector3(0.999438, 0.999438, 0.999438)},
	"DEF-f_index.02.L": {"rot": Quaternion(-0.096704, 0.007662, -0.013573, 0.995191), "pos": Vector3(-0.008317, 0.043164, 0.003221), "scale": Vector3(0.999999, 0.999999, 0.999999)},
	"DEF-f_index.02.R": {"rot": Quaternion(-0.092671, -0.011301, 0.013779, 0.995537), "pos": Vector3(0.005235, 0.043748, 0.000208), "scale": Vector3(0.999597, 0.999597, 0.999597)},
	"DEF-f_index.03.L": {"rot": Quaternion(0.023782, 0.006081, 0.008572, 0.999662), "pos": Vector3(-0.003893, 0.023269, 0.000876), "scale": Vector3(0.999973, 0.999973, 0.999973)},
	"DEF-f_index.03.R": {"rot": Quaternion(0.021533, -0.004501, -0.009012, 0.999717), "pos": Vector3(0.002529, 0.024212, -0.000713), "scale": Vector3(0.999960, 0.999960, 0.999960)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.062775, -0.081574, 0.060782, 0.992830), "pos": Vector3(-0.012313, 0.055709, 0.002572), "scale": Vector3(1.000363, 1.000363, 1.000363)},
	"DEF-f_middle.01.R": {"rot": Quaternion(0.053118, 0.077977, -0.058084, 0.993843), "pos": Vector3(0.007701, 0.059185, -0.003803), "scale": Vector3(1.000188, 1.000188, 1.000188)},
	"DEF-f_middle.02.L": {"rot": Quaternion(-0.079989, 0.027330, -0.022582, 0.996165), "pos": Vector3(-0.009303, 0.051461, 0.004881), "scale": Vector3(0.999971, 0.999971, 0.999971)},
	"DEF-f_middle.02.R": {"rot": Quaternion(-0.078124, -0.028084, 0.021922, 0.996307), "pos": Vector3(0.006335, 0.052243, 0.000708), "scale": Vector3(0.999737, 0.999737, 0.999737)},
	"DEF-f_middle.03.L": {"rot": Quaternion(0.014270, -0.024445, 0.004702, 0.999588), "pos": Vector3(-0.003369, 0.020874, 0.001062), "scale": Vector3(0.999927, 0.999927, 0.999927)},
	"DEF-f_middle.03.R": {"rot": Quaternion(0.013256, 0.024145, -0.004925, 0.999608), "pos": Vector3(0.002299, 0.021727, -0.000416), "scale": Vector3(0.999879, 0.999879, 0.999879)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(0.032993, -0.070766, 0.152325, 0.985241), "pos": Vector3(-0.002968, 0.049593, 0.001293), "scale": Vector3(0.999567, 0.999567, 0.999567)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(0.023192, 0.070171, -0.148745, 0.986110), "pos": Vector3(0.000934, 0.053308, -0.003279), "scale": Vector3(0.999634, 0.999634, 0.999634)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(-0.089069, -0.041159, 0.040055, 0.994368), "pos": Vector3(-0.006070, 0.037125, 0.003669), "scale": Vector3(0.999863, 0.999863, 0.999863)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(-0.085931, 0.036502, -0.042429, 0.994728), "pos": Vector3(0.004133, 0.037806, 0.000648), "scale": Vector3(0.998730, 0.998730, 0.998730)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(0.005784, -0.033348, 0.015644, 0.999305), "pos": Vector3(-0.002580, 0.016423, 0.001348), "scale": Vector3(0.999882, 0.999882, 0.999882)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(0.003239, 0.035897, -0.015284, 0.999233), "pos": Vector3(0.001891, 0.017064, -0.000038), "scale": Vector3(0.999856, 0.999856, 0.999856)},
	"DEF-f_ring.01.L": {"rot": Quaternion(0.041409, -0.017552, 0.122421, 0.991459), "pos": Vector3(-0.007412, 0.052253, 0.002743), "scale": Vector3(1.000267, 1.000267, 1.000267)},
	"DEF-f_ring.01.R": {"rot": Quaternion(0.031411, 0.015190, -0.120038, 0.992156), "pos": Vector3(0.004722, 0.056004, -0.003147), "scale": Vector3(1.000113, 1.000113, 1.000113)},
	"DEF-f_ring.02.L": {"rot": Quaternion(-0.089038, -0.003755, 0.005013, 0.996009), "pos": Vector3(-0.009053, 0.051273, 0.004804), "scale": Vector3(0.999995, 0.999995, 0.999995)},
	"DEF-f_ring.02.R": {"rot": Quaternion(-0.086455, 0.001029, -0.006084, 0.996237), "pos": Vector3(0.006151, 0.052158, 0.000671), "scale": Vector3(0.999417, 0.999417, 0.999417)},
	"DEF-f_ring.03.L": {"rot": Quaternion(0.015478, -0.059753, 0.006819, 0.998070), "pos": Vector3(-0.003196, 0.019842, 0.001213), "scale": Vector3(0.999523, 0.999523, 0.999523)},
	"DEF-f_ring.03.R": {"rot": Quaternion(0.014212, 0.060145, -0.006492, 0.998067), "pos": Vector3(0.002254, 0.020660, -0.000294), "scale": Vector3(0.999206, 0.999206, 0.999206)},
	"DEF-foot.L": {"rot": Quaternion(-0.295539, 0.272196, 0.024942, 0.915393), "pos": Vector3(-0.003854, 0.203469, 0.006620), "scale": Vector3(1.033605, 1.033605, 1.033605)},
	"DEF-foot.R": {"rot": Quaternion(-0.224294, -0.216702, -0.014294, 0.950015), "pos": Vector3(-0.002478, 0.208102, -0.006959), "scale": Vector3(1.033706, 1.033706, 1.033706)},
	"DEF-forearm.L": {"rot": Quaternion(0.436602, 0.042731, -0.009463, 0.898590), "pos": Vector3(0.000360, 0.147690, 0.000701), "scale": Vector3(1.014953, 1.014953, 1.014953)},
	"DEF-forearm.L.001": {"rot": Quaternion(-0.000775, 0.097305, -0.000767, 0.995254), "pos": Vector3(0.001333, 0.127107, 0.001174), "scale": Vector3(1.060684, 1.060684, 1.060684)},
	"DEF-forearm.R": {"rot": Quaternion(0.271410, -0.021884, 0.002895, 0.962211), "pos": Vector3(-0.001468, 0.152304, 0.002157), "scale": Vector3(1.017081, 1.017081, 1.017081)},
	"DEF-forearm.R.001": {"rot": Quaternion(-0.007516, -0.125963, -0.009846, 0.991958), "pos": Vector3(0.000032, 0.128512, 0.000267), "scale": Vector3(1.092557, 1.092557, 1.092557)},
	"DEF-forehead.L": {"rot": Quaternion(0.985124, 0.046835, -0.056834, 0.155262), "pos": Vector3(-0.470571, -0.735670, -0.185052), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.962051, 0.087339, -0.172460, 0.192580), "pos": Vector3(-0.488183, -0.745342, -0.221809), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.876897, -0.055845, -0.458889, 0.131735), "pos": Vector3(-0.543435, -0.763447, -0.259213), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-forehead.R": {"rot": Quaternion(0.053034, 0.140257, 0.987591, -0.046685), "pos": Vector3(-0.464880, -0.717815, -0.127858), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-forehead.R.001": {"rot": Quaternion(-0.047012, 0.094119, 0.987668, -0.115947), "pos": Vector3(-0.475028, -0.704075, -0.089609), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-forehead.R.002": {"rot": Quaternion(-0.369730, 0.140218, 0.915781, -0.070600), "pos": Vector3(-0.521555, -0.694805, -0.039320), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-hand.L": {"rot": Quaternion(-0.160351, 0.094091, 0.480350, 0.857145), "pos": Vector3(0.000817, 0.119833, 0.001497), "scale": Vector3(1.057203, 1.057203, 1.057203)},
	"DEF-hand.R": {"rot": Quaternion(-0.065505, -0.126294, -0.390190, 0.909676), "pos": Vector3(-0.001984, 0.117584, 0.002275), "scale": Vector3(1.024214, 1.024214, 1.024214)},
	"DEF-jaw": {"rot": Quaternion(-0.386904, -0.465432, -0.575023, 0.550479), "pos": Vector3(-0.541641, 0.737629, 0.638322), "scale": Vector3(1.118334, 1.118334, 1.118334)},
	"DEF-jaw.L": {"rot": Quaternion(-0.042576, -0.731413, -0.016237, 0.680411), "pos": Vector3(-0.592310, 0.586882, 0.711392), "scale": Vector3(1.118334, 1.118334, 1.118334)},
	"DEF-jaw.L.001": {"rot": Quaternion(-0.298708, -0.000000, 0.157656, 0.941232), "pos": Vector3(0.000002, 0.055256, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw.R": {"rot": Quaternion(0.188097, -0.708952, -0.227993, 0.640333), "pos": Vector3(-0.570394, 0.650139, 0.489493), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-jaw.R.001": {"rot": Quaternion(-0.298708, 0.000000, -0.157656, 0.941232), "pos": Vector3(-0.000001, 0.055256, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw_master": {"rot": Quaternion(-0.122311, -0.662720, -0.328756, 0.661635), "pos": Vector3(-0.581352, 0.618511, 0.600444), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-lid.B.L": {"rot": Quaternion(0.558541, -0.305290, 0.734809, -0.234279), "pos": Vector3(0.544512, -0.245913, -0.859841), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.097243, -0.016502, -0.126262, 0.987081), "pos": Vector3(0.000000, 0.012512, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.224859, -0.023276, -0.148983, 0.962653), "pos": Vector3(-0.000000, 0.016664, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.022738, -0.014685, -0.315978, 0.948380), "pos": Vector3(0.000000, 0.019080, -0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.R": {"rot": Quaternion(-0.124481, 0.571442, 0.012889, 0.811044), "pos": Vector3(0.431662, -0.184294, -0.840567), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.097240, 0.016501, 0.126267, 0.987081), "pos": Vector3(-0.000001, 0.012512, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.224860, 0.023278, 0.148974, 0.962654), "pos": Vector3(0.000000, 0.016664, 0.000001), "scale": Vector3(0.999999, 0.999999, 0.999999)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.022743, 0.014687, 0.315993, 0.948375), "pos": Vector3(0.000000, 0.019080, -0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.L": {"rot": Quaternion(0.153829, 0.639613, 0.605501, 0.447883), "pos": Vector3(0.560660, -0.304459, -0.870548), "scale": Vector3(1.118334, 1.118334, 1.118334)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.145648, 0.031514, -0.342090, 0.927776), "pos": Vector3(0.000000, 0.013585, -0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.158859, 0.029528, -0.159887, 0.973821), "pos": Vector3(-0.000001, 0.021753, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.244101, -0.002719, -0.303548, 0.921013), "pos": Vector3(0.000000, 0.014574, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.R": {"rot": Quaternion(0.773122, 0.073516, 0.528517, 0.342853), "pos": Vector3(0.436400, -0.128190, -0.815408), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.145652, -0.031512, 0.342087, 0.927776), "pos": Vector3(0.000000, 0.013585, -0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.158855, -0.029530, 0.159899, 0.973820), "pos": Vector3(0.000001, 0.021753, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.244099, 0.002721, 0.303537, 0.921018), "pos": Vector3(-0.000000, 0.014574, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.B.L": {"rot": Quaternion(0.834541, -0.103954, 0.163334, 0.515807), "pos": Vector3(-0.454460, 0.684381, 0.631754), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.087988, 0.029608, 0.163550, 0.982157), "pos": Vector3(0.000000, 0.015501, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.B.R": {"rot": Quaternion(-0.105829, 0.731415, -0.673643, -0.006170), "pos": Vector3(-0.454460, 0.684381, 0.631754), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.087988, -0.029606, -0.163559, 0.982156), "pos": Vector3(0.000000, 0.015502, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.T.L": {"rot": Quaternion(0.729433, -0.218876, 0.111774, 0.638379), "pos": Vector3(-0.447283, 0.666454, 0.627352), "scale": Vector3(1.118334, 1.118334, 1.118334)},
	"DEF-lip.T.L.001": {"rot": Quaternion(-0.002949, -0.082348, 0.196994, 0.976936), "pos": Vector3(-0.000001, 0.016617, 0.000000), "scale": Vector3(1.000001, 1.000001, 1.000001)},
	"DEF-lip.T.R": {"rot": Quaternion(-0.097772, 0.830944, -0.534684, -0.118679), "pos": Vector3(-0.447283, 0.666454, 0.627352), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-lip.T.R.001": {"rot": Quaternion(-0.002944, 0.082347, -0.196992, 0.976936), "pos": Vector3(0.000001, 0.016616, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose": {"rot": Quaternion(-0.623789, -0.060334, 0.737318, -0.252208), "pos": Vector3(-0.464775, -0.811997, -0.130136), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-nose.001": {"rot": Quaternion(-0.148095, -0.000000, -0.000001, 0.988973), "pos": Vector3(0.000000, 0.021987, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.002": {"rot": Quaternion(-0.285518, 0.433155, -0.514876, 0.682465), "pos": Vector3(0.431138, -0.278275, -0.828385), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-nose.003": {"rot": Quaternion(0.262781, -0.000000, -0.000001, 0.964855), "pos": Vector3(0.000000, 0.015604, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.004": {"rot": Quaternion(-0.653094, 0.044114, 0.738467, -0.161831), "pos": Vector3(-0.450468, -0.877784, -0.111023), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-nose.L": {"rot": Quaternion(-0.023359, -0.176837, 0.035904, 0.983308), "pos": Vector3(0.000000, 0.045920, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.L.001": {"rot": Quaternion(0.341627, 0.034812, 0.512641, 0.786943), "pos": Vector3(0.461814, -0.287716, -0.850846), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-nose.R": {"rot": Quaternion(-0.023361, 0.176837, -0.035903, 0.983308), "pos": Vector3(0.000001, 0.045920, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.R.001": {"rot": Quaternion(0.153136, 0.093989, 0.897697, 0.402312), "pos": Vector3(0.458307, -0.252475, -0.839822), "scale": Vector3(1.118334, 1.118334, 1.118334)},
	"DEF-palm.01.L": {"rot": Quaternion(-0.002437, -0.018047, -0.000015, 0.999834), "pos": Vector3(-0.004428, -0.001100, 0.001624), "scale": Vector3(0.999518, 0.999518, 0.999518)},
	"DEF-palm.01.R": {"rot": Quaternion(-0.009805, 0.011242, -0.000702, 0.999888), "pos": Vector3(0.002775, -0.000549, -0.000399), "scale": Vector3(0.999882, 0.999882, 0.999882)},
	"DEF-palm.02.L": {"rot": Quaternion(-0.000199, -0.014741, 0.003252, 0.999886), "pos": Vector3(-0.002811, -0.003579, 0.000713), "scale": Vector3(1.000339, 1.000339, 1.000339)},
	"DEF-palm.02.R": {"rot": Quaternion(-0.009603, 0.013237, -0.000986, 0.999866), "pos": Vector3(0.001851, -0.002605, -0.000938), "scale": Vector3(1.000252, 1.000252, 1.000252)},
	"DEF-palm.03.L": {"rot": Quaternion(0.002697, -0.007266, 0.006133, 0.999951), "pos": Vector3(-0.000684, -0.004975, 0.000069), "scale": Vector3(0.998573, 0.998573, 0.998573)},
	"DEF-palm.03.R": {"rot": Quaternion(-0.007281, 0.007335, -0.002099, 0.999944), "pos": Vector3(0.000552, -0.003882, -0.001087), "scale": Vector3(0.999981, 0.999981, 0.999981)},
	"DEF-palm.04.L": {"rot": Quaternion(0.004818, -0.008792, 0.007504, 0.999922), "pos": Vector3(0.001516, -0.005682, -0.000730), "scale": Vector3(0.998054, 0.998054, 0.998054)},
	"DEF-palm.04.R": {"rot": Quaternion(-0.006125, 0.013883, -0.002284, 0.999882), "pos": Vector3(-0.001122, -0.004617, -0.001250), "scale": Vector3(0.999974, 0.999974, 0.999974)},
	"DEF-pelvis.L": {"rot": Quaternion(0.386819, 0.454582, 0.546396, 0.587518), "pos": Vector3(0.347567, -0.356660, -0.765832), "scale": Vector3(1.034000, 1.034000, 1.034000)},
	"DEF-pelvis.R": {"rot": Quaternion(0.257050, 0.726005, 0.248324, 0.587518), "pos": Vector3(-0.141559, -0.269817, -0.861201), "scale": Vector3(1.034000, 1.034000, 1.034000)},
	"DEF-shin.L": {"rot": Quaternion(0.719964, -0.158274, 0.160605, 0.656359), "pos": Vector3(0.000001, 0.191551, 0.000000), "scale": Vector3(1.027075, 1.027075, 1.027075)},
	"DEF-shin.L.001": {"rot": Quaternion(-0.008752, 0.274689, -0.002320, 0.961490), "pos": Vector3(0.000154, 0.203618, 0.003974), "scale": Vector3(1.000210, 1.000210, 1.000210)},
	"DEF-shin.R": {"rot": Quaternion(0.547140, 0.195581, -0.095830, 0.808209), "pos": Vector3(0.000001, 0.230292, -0.000001), "scale": Vector3(1.027719, 1.027719, 1.027719)},
	"DEF-shin.R.001": {"rot": Quaternion(-0.007309, -0.215718, 0.001069, 0.976428), "pos": Vector3(0.000905, 0.207997, -0.010421), "scale": Vector3(1.000132, 1.000132, 1.000132)},
	"DEF-shoulder.L": {"rot": Quaternion(0.107667, -0.093252, 0.639344, 0.755613), "pos": Vector3(-0.130763, -0.624137, -0.873969), "scale": Vector3(1.150803, 1.150803, 1.150803)},
	"DEF-shoulder.R": {"rot": Quaternion(-0.107667, 0.093252, 0.639344, 0.755613), "pos": Vector3(0.078215, 0.589928, -0.876296), "scale": Vector3(1.150803, 1.150803, 1.150803)},
	"DEF-spine": {"rot": Quaternion(0.366339, 0.333831, 0.631750, 0.596024), "pos": Vector3(-0.020517, -0.008014, 0.235631), "scale": Vector3(1.034000, 1.034000, 1.034000)},
	"DEF-spine.001": {"rot": Quaternion(-0.192813, -0.015378, -0.068351, 0.978731), "pos": Vector3(0.000000, 0.161688, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine.002": {"rot": Quaternion(0.026512, -0.022320, -0.037626, 0.998691), "pos": Vector3(0.000000, 0.191387, -0.000000), "scale": Vector3(1.028171, 1.028171, 1.028171)},
	"DEF-spine.003": {"rot": Quaternion(0.170138, 0.001664, 0.010213, 0.985366), "pos": Vector3(-0.000954, 0.176590, -0.000639), "scale": Vector3(1.096494, 1.096494, 1.096494)},
	"DEF-spine.004": {"rot": Quaternion(0.188083, 0.001864, 0.005999, 0.982133), "pos": Vector3(-0.000724, 0.108281, -0.004867), "scale": Vector3(0.892798, 0.892798, 0.892798)},
	"DEF-spine.005": {"rot": Quaternion(-0.013431, 0.086404, -0.002464, 0.996167), "pos": Vector3(0.000172, 0.086322, 0.002072), "scale": Vector3(1.000028, 1.000028, 1.000028)},
	"DEF-spine.006": {"rot": Quaternion(0.082839, 0.051946, -0.127529, 0.987003), "pos": Vector3(0.000005, 0.093112, -0.000380), "scale": Vector3(1.000420, 1.000420, 1.000420)},
	"DEF-teeth.B": {"rot": Quaternion(-0.122310, 0.088837, 0.734430, 0.661635), "pos": Vector3(-0.464234, 0.251600, -0.847963), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-teeth.T": {"rot": Quaternion(-0.122310, 0.088837, 0.734430, 0.661635), "pos": Vector3(-0.460157, 0.265515, -0.846121), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-temple.L": {"rot": Quaternion(-0.663541, 0.184838, 0.709178, -0.150383), "pos": Vector3(-0.590159, -0.812096, -0.251806), "scale": Vector3(1.118334, 1.118334, 1.118334)},
	"DEF-temple.R": {"rot": Quaternion(-0.666017, 0.071404, 0.742228, -0.020502), "pos": Vector3(-0.566045, -0.736447, -0.009465), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-thigh.L": {"rot": Quaternion(0.725201, 0.482870, -0.205007, 0.445973), "pos": Vector3(0.079649, 0.075817, 0.019652), "scale": Vector3(1.026480, 1.026480, 1.026480)},
	"DEF-thigh.L.001": {"rot": Quaternion(-0.000000, -0.196753, 0.000000, 0.980453), "pos": Vector3(-0.000000, 0.191551, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thigh.R": {"rot": Quaternion(0.816277, -0.281601, 0.094473, 0.495447), "pos": Vector3(-0.079649, 0.075817, 0.019652), "scale": Vector3(1.026480, 1.026480, 1.026480)},
	"DEF-thigh.R.001": {"rot": Quaternion(-0.000000, 0.221310, -0.000000, 0.975203), "pos": Vector3(0.000000, 0.230292, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.01.L": {"rot": Quaternion(-0.069795, 0.691603, 0.173429, 0.697665), "pos": Vector3(-0.005283, -0.001896, 0.014847), "scale": Vector3(0.994508, 0.994508, 0.994508)},
	"DEF-thumb.01.R": {"rot": Quaternion(-0.075695, -0.699514, -0.162513, 0.691765), "pos": Vector3(0.002728, -0.001694, 0.012507), "scale": Vector3(0.998732, 0.998732, 0.998732)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.192814, 0.017260, -0.031225, 0.980587), "pos": Vector3(-0.006287, 0.084473, -0.015540), "scale": Vector3(0.999454, 0.999454, 0.999454)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.195547, -0.013327, 0.025838, 0.980263), "pos": Vector3(0.000839, 0.082232, -0.009890), "scale": Vector3(1.000001, 1.000001, 1.000001)},
	"DEF-thumb.03.L": {"rot": Quaternion(0.059249, -0.018341, -0.018566, 0.997902), "pos": Vector3(-0.000833, 0.026384, -0.004495), "scale": Vector3(0.999825, 0.999825, 0.999825)},
	"DEF-thumb.03.R": {"rot": Quaternion(0.057911, 0.016507, 0.019502, 0.997995), "pos": Vector3(-0.000835, 0.027034, -0.002908), "scale": Vector3(0.999843, 0.999843, 0.999843)},
	"DEF-toe.L": {"rot": Quaternion(-0.014691, 0.999530, 0.026851, 0.001492), "pos": Vector3(-0.003033, 0.100207, 0.006530), "scale": Vector3(0.988763, 0.988763, 0.988763)},
	"DEF-toe.R": {"rot": Quaternion(0.010763, 0.997812, -0.065210, -0.001576), "pos": Vector3(-0.001909, 0.098511, 0.006874), "scale": Vector3(0.986862, 0.986862, 0.986862)},
	"DEF-tongue": {"rot": Quaternion(0.566890, -0.554093, 0.490163, 0.362432), "pos": Vector3(-0.476956, 0.684179, 0.629473), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-tongue.001": {"rot": Quaternion(-0.185164, 0.000000, -0.000001, 0.982708), "pos": Vector3(-0.000000, 0.019861, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-tongue.002": {"rot": Quaternion(-0.360015, 0.000001, 0.000001, 0.932946), "pos": Vector3(0.000001, 0.026375, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-upper_arm.L": {"rot": Quaternion(0.178446, -0.583610, 0.750112, -0.254734), "pos": Vector3(0.138518, 0.270340, 0.012352), "scale": Vector3(0.972601, 0.972601, 0.972601)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(0.000000, 0.044549, 0.000000, 0.999007), "pos": Vector3(0.000423, 0.147693, 0.000668), "scale": Vector3(1.000001, 1.000001, 1.000001)},
	"DEF-upper_arm.R": {"rot": Quaternion(-0.049504, -0.433479, 0.861560, 0.259537), "pos": Vector3(-0.146529, 0.260631, 0.013486), "scale": Vector3(0.972601, 0.972601, 0.972601)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(-0.000000, -0.021334, -0.000000, 0.999772), "pos": Vector3(-0.001559, 0.152306, 0.002093), "scale": Vector3(1.000001, 1.000001, 1.000001)},
	"breast.L.002": {"rot": Quaternion(0.141074, 0.035072, 0.122044, 0.981821), "pos": Vector3(-0.000083, 0.050599, 0.000003), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.L.004": {"rot": Quaternion(-0.061681, -0.033873, 0.812208, 0.579108), "pos": Vector3(0.541706, -0.084924, -0.864968), "scale": Vector3(1.244667, 1.244667, 1.244667)},
	"breast.R.002": {"rot": Quaternion(0.141074, -0.035071, -0.122044, 0.981821), "pos": Vector3(0.000099, 0.050623, -0.000006), "scale": Vector3(0.999999, 0.999999, 0.999999)},
	"breast.R.004": {"rot": Quaternion(-0.030936, -0.054751, 0.441959, 0.894828), "pos": Vector3(0.400608, 0.110984, -0.870526), "scale": Vector3(1.244668, 1.244668, 1.244668)},
	"butt.l": {"rot": Quaternion(0.115985, 0.935178, 0.330151, -0.054675), "pos": Vector3(-0.241913, 0.806520, 0.307866), "scale": Vector3(1.118334, 1.118334, 1.118334)},
	"butt.r": {"rot": Quaternion(0.023746, -0.325752, -0.191330, 0.925589), "pos": Vector3(-0.047424, 0.874058, 0.112915), "scale": Vector3(1.118335, 1.118335, 1.118335)},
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
