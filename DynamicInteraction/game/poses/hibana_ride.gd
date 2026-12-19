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
const CYCLE_HZ := 1.33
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
# malha62: lateral 3/4 direita como a ref V30 ato 2 (folha_ride):
# posterior aberto lia massa marrom dele cobrindo a bunda dela;
# lateral separa o par, bunda/coxa dela e mesa legiveis.
const CAMERA_EYE := Vector3(1.46, 0.98, -0.02) # 0.0.5dm lateral 3/4, par centrado e ele separado
const CAMERA_LOOK := Vector3(0.00, 0.62, 0.04) # 0.0.5di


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
		"amp_rot": Vector3(0.038252, 0.002976, 0.007812),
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
		"amp_scale": Vector3(0.14, -0.16, 0.08),
		"peak_scale": Vector3(0.5, 0.5, 0.5),
	},
	{
		"bone": "DEF-upper_arm.R", "label": "DEF-upper_arm.R",
		"amp_rot": Vector3(0.037821, 0.006576, 0.013420),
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
		"amp_scale": Vector3(0.14, -0.16, 0.08),
		"peak_scale": Vector3(0.5, 0.5, 0.5),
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
		"amp_rot": Vector3(0.019099, 0.000000, 0.000000),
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
		"amp_rot": Vector3(0.022279, 0.003462, 0.016038),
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
		"amp_rot": Vector3(0.005797, 0.007032, 0.005928),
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
		"amp_rot": Vector3(0.009593, 0.001449, 0.001814),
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
		"amp_rot": Vector3(0.000000, 0.006147, 0.000000),
		"peak_rot": Vector3(0.500000, 0.923000, 0.500000),
		"amp_pos": Vector3(0.000001, 0.000000, 0.000000),
		"peak_pos": Vector3(0.422557, 0.423668, 0.423414),
	},
	{
		"bone": "DEF-forearm.R.001", "label": "DEF-forearm.R.001",
		"amp_rot": Vector3(0.000000, 0.008928, 0.000000),
		"peak_rot": Vector3(0.500000, 0.226000, 0.500000),
		"amp_pos": Vector3(0.000001, 0.000000, 0.000000),
		"peak_pos": Vector3(0.725970, 0.228735, 0.226802),
	},
	{
		"bone": "DEF-upper_arm.R.001", "label": "DEF-upper_arm.R.001",
		"amp_rot": Vector3(0.000000, 0.003960, 0.000000),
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
	"DEF-ass.L": {"rot": Quaternion(-0.629614, 0.021809, -0.03004, -0.776021), "pos": Vector3(-0.000148, 0.002435, 0.001213), "scale": Vector3(1, 1, 1)},
	"DEF-ass.R": {"rot": Quaternion(-0.629613, -0.021809, 0.03004, -0.776021), "pos": Vector3(0.000148, 0.002435, 0.001213), "scale": Vector3(1, 1, 1)},
	"DEF-breast.L": {"rot": Quaternion(0.173567, -0.00169, -0.005289, -0.984806), "pos": Vector3(-0, -0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-breast.R": {"rot": Quaternion(0.173567, 0.00169, 0.005289, -0.984806), "pos": Vector3(0, -0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-brow.B.L": {"rot": Quaternion(0.056108, 0.552141, 0.519168, 0.649967), "pos": Vector3(0.123332, 0.062465, 0.147639), "scale": Vector3(1, 1, 1)},
	"DEF-brow.B.L.001": {"rot": Quaternion(-0.229537, 0.003129, 0.013927, 0.973195), "pos": Vector3(0, 0.034678, -0), "scale": Vector3(1, 1, 1)},
	"DEF-brow.B.L.002": {"rot": Quaternion(-0.258753, 0.007961, 0.051266, 0.964549), "pos": Vector3(-0, 0.035312, -0), "scale": Vector3(1, 1, 1)},
	"DEF-brow.B.L.003": {"rot": Quaternion(-0.197357, 0.004239, 0.070547, 0.977781), "pos": Vector3(0, 0.02023, -0), "scale": Vector3(1, 1, 1)},
	"DEF-brow.B.L.004": {"rot": Quaternion(-0.432644, 0.091367, 0.896761, 0.017061), "pos": Vector3(0.032513, 0.065057, 0.1851), "scale": Vector3(1, 1, 1)},
	"DEF-brow.B.R": {"rot": Quaternion(0.056107, -0.552141, -0.519167, 0.649968), "pos": Vector3(-0.123332, 0.062465, 0.147639), "scale": Vector3(1, 1, 1)},
	"DEF-brow.B.R.001": {"rot": Quaternion(-0.229538, -0.00313, -0.01393, 0.973195), "pos": Vector3(0, 0.034678, -0), "scale": Vector3(1, 1, 1)},
	"DEF-brow.B.R.002": {"rot": Quaternion(-0.258758, -0.007962, -0.05127, 0.964548), "pos": Vector3(-0, 0.035312, -0), "scale": Vector3(1, 1, 1)},
	"DEF-brow.B.R.003": {"rot": Quaternion(-0.197347, -0.004237, -0.070538, 0.977783), "pos": Vector3(-0, 0.02023, 0), "scale": Vector3(1, 1, 1)},
	"DEF-brow.B.R.004": {"rot": Quaternion(-0.432645, -0.091368, -0.89676, 0.017061), "pos": Vector3(-0.032513, 0.065057, 0.1851), "scale": Vector3(1, 1, 1)},
	"DEF-brow.T.L": {"rot": Quaternion(-0.030893, -0.390394, -0.025538, 0.919775), "pos": Vector3(0.126827, 0.027034, 0.131023), "scale": Vector3(1, 1, 1)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.661243, -0.317048, 0.18238, 0.654963), "pos": Vector3(0.13175, 0.096049, 0.128468), "scale": Vector3(1, 1, 1)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.220136, -0.00271, 0.256121, 0.941241), "pos": Vector3(0, 0.087774, 0), "scale": Vector3(1, 1, 1)},
	"DEF-brow.T.L.003": {"rot": Quaternion(0.794665, -0.231151, 0.549652, 0.113843), "pos": Vector3(0.030207, 0.088443, 0.205163), "scale": Vector3(1, 1, 1)},
	"DEF-brow.T.R": {"rot": Quaternion(-0.030893, 0.390394, 0.025538, 0.919775), "pos": Vector3(-0.126827, 0.027034, 0.131023), "scale": Vector3(1, 1, 1)},
	"DEF-brow.T.R.001": {"rot": Quaternion(0.661244, 0.317047, -0.18238, 0.654962), "pos": Vector3(-0.13175, 0.096049, 0.128468), "scale": Vector3(1, 1, 1)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.220135, 0.00271, -0.256121, 0.941241), "pos": Vector3(-0, 0.087774, -0), "scale": Vector3(1, 1, 1)},
	"DEF-brow.T.R.003": {"rot": Quaternion(0.794665, 0.231151, -0.549652, 0.113843), "pos": Vector3(-0.030208, 0.088443, 0.205163), "scale": Vector3(1, 1, 1)},
	"DEF-cheek.B.L": {"rot": Quaternion(-0.548738, -0.287439, -0.349478, 0.702944), "pos": Vector3(0.033815, -0.068228, 0.19126), "scale": Vector3(1, 1, 1)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.652891, 0.000207, 0.079145, 0.753305), "pos": Vector3(0, 0.113509, -0), "scale": Vector3(1, 1, 1)},
	"DEF-cheek.B.R": {"rot": Quaternion(-0.548739, 0.287438, 0.349478, 0.702944), "pos": Vector3(-0.033815, -0.068228, 0.19126), "scale": Vector3(1, 1, 1)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.652892, -0.000207, -0.079145, 0.753305), "pos": Vector3(0, 0.113509, -0), "scale": Vector3(1, 1, 1)},
	"DEF-cheek.T.L": {"rot": Quaternion(0.814253, -0.352343, -0.425541, 0.178217), "pos": Vector3(0.126827, 0.027034, 0.131023), "scale": Vector3(1, 1, 1)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.367915, 0.008668, 0.499027, 0.784561), "pos": Vector3(-0, 0.074057, 0), "scale": Vector3(1, 1, 1)},
	"DEF-cheek.T.R": {"rot": Quaternion(0.814253, 0.352342, 0.425542, 0.178216), "pos": Vector3(-0.126827, 0.027034, 0.131023), "scale": Vector3(1, 1, 1)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.367915, -0.008667, -0.499028, 0.78456), "pos": Vector3(-0, 0.074057, -0), "scale": Vector3(1, 1, 1)},
	"DEF-chin": {"rot": Quaternion(-0.680287, 0, -0, 0.732946), "pos": Vector3(-0, 0.178153, -0), "scale": Vector3(1, 1, 1)},
	"DEF-chin.001": {"rot": Quaternion(-0.53158, -0, -0, 0.847008), "pos": Vector3(0, 0.022959, 0), "scale": Vector3(1, 1, 1)},
	"DEF-chin.L": {"rot": Quaternion(-0.487965, 0.002501, 0.271545, 0.829547), "pos": Vector3(-0, 0.088358, -0), "scale": Vector3(1, 1, 1)},
	"DEF-chin.R": {"rot": Quaternion(-0.487964, -0.002501, -0.271545, 0.829547), "pos": Vector3(0, 0.088358, 0), "scale": Vector3(1, 1, 1)},
	"DEF-ear.L": {"rot": Quaternion(0, 0, 0, 1), "pos": Vector3(-0, 0, -0), "scale": Vector3(1, 1, 1)},
	"DEF-ear.L.001": {"rot": Quaternion(-0.404866, -0.002722, -0.173841, 0.897694), "pos": Vector3(-0, 0.04557, -0), "scale": Vector3(1, 1, 1)},
	"DEF-ear.L.002": {"rot": Quaternion(-0.873736, -0.008434, -0.371872, 0.313409), "pos": Vector3(0.0095, 0.064059, -0.021941), "scale": Vector3(1, 1, 1)},
	"DEF-ear.L.003": {"rot": Quaternion(-0.535835, 0.003537, -0.193024, 0.821955), "pos": Vector3(0, 0.041813, 0), "scale": Vector3(1, 1, 1)},
	"DEF-ear.L.004": {"rot": Quaternion(0.660273, 0.002945, 0.261801, 0.703911), "pos": Vector3(0.010693, 0.000264, -0.027301), "scale": Vector3(1, 1, 1)},
	"DEF-ear.R": {"rot": Quaternion(0, -0, -0, 1), "pos": Vector3(0, 0, -0), "scale": Vector3(1, 1, 1)},
	"DEF-ear.R.001": {"rot": Quaternion(-0.404866, 0.002722, 0.173841, 0.897694), "pos": Vector3(0, 0.04557, -0), "scale": Vector3(1, 1, 1)},
	"DEF-ear.R.002": {"rot": Quaternion(-0.873736, 0.008434, 0.371872, 0.313409), "pos": Vector3(-0.0095, 0.064059, -0.021941), "scale": Vector3(1, 1, 1)},
	"DEF-ear.R.003": {"rot": Quaternion(-0.535836, -0.003538, 0.193024, 0.821954), "pos": Vector3(-0, 0.041813, -0), "scale": Vector3(1, 1, 1)},
	"DEF-ear.R.004": {"rot": Quaternion(0.660273, -0.002946, -0.261801, 0.703911), "pos": Vector3(-0.010693, 0.000264, -0.027301), "scale": Vector3(1, 1, 1)},
	"DEF-eye.L": {"rot": Quaternion(-0, -0, 0, 1), "pos": Vector3(0, -0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-eye.R": {"rot": Quaternion(-0, -0, -0, 1), "pos": Vector3(-0, -0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-eye_iris.L": {"rot": Quaternion(0, 0, -0, 1), "pos": Vector3(-0, 0.035797, -0), "scale": Vector3(1, 1, 1)},
	"DEF-eye_iris.R": {"rot": Quaternion(0, 0, -0, 1), "pos": Vector3(0, 0.035797, -0), "scale": Vector3(1, 1, 1)},
	"DEF-eye_master.L": {"rot": Quaternion(-1e-06, -0, 0, 1), "pos": Vector3(0, -0, -0), "scale": Vector3(1, 1, 1)},
	"DEF-eye_master.R": {"rot": Quaternion(-1e-06, -0, -0, 1), "pos": Vector3(-0, -0, -0), "scale": Vector3(1, 1, 1)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.128512, -0.011999, -0.044916, 0.990618), "pos": Vector3(-0.000688, 0.070384, 0.000216), "scale": Vector3(1, 1, 1)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.128513, 0.012, 0.044915, 0.990618), "pos": Vector3(0.000689, 0.070385, 0.000215), "scale": Vector3(1, 1, 1)},
	"DEF-f_index.02.L": {"rot": Quaternion(-0.129235, 0.00459, -0.014416, 0.991499), "pos": Vector3(0, 0.050267, -0), "scale": Vector3(1, 1, 1)},
	"DEF-f_index.02.R": {"rot": Quaternion(-0.129238, -0.00459, 0.014418, 0.991498), "pos": Vector3(0, 0.050617, -0), "scale": Vector3(1, 1, 1)},
	"DEF-f_index.03.L": {"rot": Quaternion(-0.007838, 0.007365, 0.008967, 0.999902), "pos": Vector3(-0, 0.02778, -0), "scale": Vector3(1, 1, 1)},
	"DEF-f_index.03.R": {"rot": Quaternion(-0.007835, -0.007365, -0.008969, 0.999902), "pos": Vector3(-0, 0.027974, 0), "scale": Vector3(1, 1, 1)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.0637, -0.070811, 0.057247, 0.993806), "pos": Vector3(0.000114, 0.07118, -0.000438), "scale": Vector3(1, 1, 1)},
	"DEF-f_middle.01.R": {"rot": Quaternion(0.063701, 0.070811, -0.057248, 0.993806), "pos": Vector3(-0.000114, 0.07118, -0.000438), "scale": Vector3(1, 1, 1)},
	"DEF-f_middle.02.L": {"rot": Quaternion(-0.112142, 0.031156, -0.021043, 0.992981), "pos": Vector3(0, 0.059844, -0), "scale": Vector3(1, 1, 1)},
	"DEF-f_middle.02.R": {"rot": Quaternion(-0.112146, -0.031156, 0.021046, 0.99298), "pos": Vector3(0, 0.06026, 0), "scale": Vector3(1, 1, 1)},
	"DEF-f_middle.03.L": {"rot": Quaternion(-0.017635, -0.027135, 0.003595, 0.99947), "pos": Vector3(0, 0.025074, -0), "scale": Vector3(1, 1, 1)},
	"DEF-f_middle.03.R": {"rot": Quaternion(-0.017632, 0.027135, -0.003598, 0.99947), "pos": Vector3(0, 0.025249, -0), "scale": Vector3(1, 1, 1)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(0.032005, -0.063841, 0.147957, 0.986412), "pos": Vector3(0.00075, 0.072487, 3.6e-05), "scale": Vector3(1, 1, 1)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(0.032006, 0.06384, -0.147958, 0.986412), "pos": Vector3(-0.00075, 0.072488, 3.6e-05), "scale": Vector3(1, 1, 1)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(-0.121125, -0.039979, 0.042275, 0.990931), "pos": Vector3(-0, 0.044292, 0), "scale": Vector3(1, 1, 1)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(-0.121128, 0.039979, -0.042273, 0.99093), "pos": Vector3(-0, 0.0446, 0), "scale": Vector3(1, 1, 1)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(-0.026349, -0.034491, 0.013983, 0.99896), "pos": Vector3(0, 0.019644, -0), "scale": Vector3(1, 1, 1)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(-0.026353, 0.034491, -0.013981, 0.99896), "pos": Vector3(-0, 0.019781, -0), "scale": Vector3(1, 1, 1)},
	"DEF-f_ring.01.L": {"rot": Quaternion(0.04102, -0.00755, 0.118805, 0.992041), "pos": Vector3(0.000651, 0.072233, -0.000214), "scale": Vector3(1, 1, 1)},
	"DEF-f_ring.01.R": {"rot": Quaternion(0.04102, 0.00755, -0.118805, 0.992041), "pos": Vector3(-0.000651, 0.072233, -0.000214), "scale": Vector3(1, 1, 1)},
	"DEF-f_ring.02.L": {"rot": Quaternion(-0.121372, -0.001798, 0.006543, 0.992584), "pos": Vector3(-0, 0.060174, 0), "scale": Vector3(1, 1, 1)},
	"DEF-f_ring.02.R": {"rot": Quaternion(-0.121367, 0.001798, -0.006546, 0.992584), "pos": Vector3(0, 0.060593, 0), "scale": Vector3(1, 1, 1)},
	"DEF-f_ring.03.L": {"rot": Quaternion(-0.016408, -0.06404, 0.003849, 0.997805), "pos": Vector3(-0, 0.023728, -0), "scale": Vector3(1, 1, 1)},
	"DEF-f_ring.03.R": {"rot": Quaternion(-0.016414, 0.064039, -0.003846, 0.997805), "pos": Vector3(0, 0.023893, 0), "scale": Vector3(1, 1, 1)},
	"DEF-foot.L": {"rot": Quaternion(-0.725936, -0.00017, 0.003102, 0.687755), "pos": Vector3(-0, 0.238056, -0), "scale": Vector3(1, 1, 1)},
	"DEF-foot.R": {"rot": Quaternion(-0.725938, 0.000485, -0.002966, 0.687754), "pos": Vector3(-0, 0.238056, -0), "scale": Vector3(1, 1, 1)},
	"DEF-forearm.L": {"rot": Quaternion(0.030021, 0.051333, -0.745390, 0.663971), "pos": Vector3(0.000000, 0.115659, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forearm.L.001": {"rot": Quaternion(-0, -0.569007, -0, 0.822332), "pos": Vector3(0, 0.091738, 0), "scale": Vector3(1, 1, 1)},
	"DEF-forearm.R": {"rot": Quaternion(-0.189619, -0.121306, 0.747744, 0.624667), "pos": Vector3(-0.000000, 0.115697, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forearm.R.001": {"rot": Quaternion(1e-06, 0.569014, -1e-06, 0.822328), "pos": Vector3(-0, 0.091775, -0), "scale": Vector3(1, 1, 1)},
	"DEF-forehead.L": {"rot": Quaternion(0.706849, -0.028558, 0.704882, 0.051861), "pos": Vector3(0.035284, 0.132859, 0.203684), "scale": Vector3(1, 1, 1)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.771849, -0.027702, 0.620559, 0.135606), "pos": Vector3(0.081553, 0.135743, 0.188066), "scale": Vector3(1, 1, 1)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.93732, -0.056438, 0.34387, -0.000183), "pos": Vector3(0.135652, 0.13274, 0.129914), "scale": Vector3(1, 1, 1)},
	"DEF-forehead.R": {"rot": Quaternion(0.706853, 0.028557, -0.704879, 0.05186), "pos": Vector3(-0.035284, 0.132859, 0.203684), "scale": Vector3(1, 1, 1)},
	"DEF-forehead.R.001": {"rot": Quaternion(0.771849, 0.027703, -0.620558, 0.135605), "pos": Vector3(-0.081553, 0.135743, 0.188066), "scale": Vector3(1, 1, 1)},
	"DEF-forehead.R.002": {"rot": Quaternion(0.93732, 0.056438, -0.34387, -0.000183), "pos": Vector3(-0.135652, 0.13274, 0.129914), "scale": Vector3(1, 1, 1)},
	"DEF-hand.L": {"rot": Quaternion(0.376237, -0.547818, 0.094168, 0.741265), "pos": Vector3(0.000000, 0.091738, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-hand.R": {"rot": Quaternion(0.465131, 0.497091, 0.249075, 0.688851), "pos": Vector3(-0.000000, 0.091775, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw": {"rot": Quaternion(-0.410708, 1e-06, -1e-06, 0.911767), "pos": Vector3(0, 0.135588, 0.048109), "scale": Vector3(1, 1, 1)},
	"DEF-jaw.L": {"rot": Quaternion(0.290804, -0.046983, 0.162035, 0.941791), "pos": Vector3(0.135877, 0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-jaw.L.001": {"rot": Quaternion(-0.300644, 0.000699, 0.160882, 0.940069), "pos": Vector3(-0, 0.068086, -0), "scale": Vector3(1, 1, 1)},
	"DEF-jaw.R": {"rot": Quaternion(0.290804, 0.046983, -0.162035, 0.941791), "pos": Vector3(-0.135877, 0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-jaw.R.001": {"rot": Quaternion(-0.300644, -0.000699, -0.160882, 0.940069), "pos": Vector3(0, 0.068087, 0), "scale": Vector3(1, 1, 1)},
	"DEF-jaw_master": {"rot": Quaternion(-0, 0, 0, 1), "pos": Vector3(-0, -0, -0), "scale": Vector3(1, 1, 1)},
	"DEF-lid.B.L": {"rot": Quaternion(0.233044, -0.550951, 0.640075, 0.482128), "pos": Vector3(0.018759, 0.040344, -0.007084), "scale": Vector3(1, 1, 1)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.106858, -0.017446, -0.129253, 0.985683), "pos": Vector3(-0, 0.00984, -0), "scale": Vector3(1, 1, 1)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.24434, -0.025415, -0.152416, 0.957299), "pos": Vector3(-0, 0.012902, 0), "scale": Vector3(1, 1, 1)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.02224, -0.014026, -0.329861, 0.943663), "pos": Vector3(-0, 0.014823, -0), "scale": Vector3(1, 1, 1)},
	"DEF-lid.B.R": {"rot": Quaternion(0.23306, 0.550944, -0.64006, 0.482148), "pos": Vector3(-0.018759, 0.040344, -0.007084), "scale": Vector3(1, 1, 1)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.106856, 0.017453, 0.129183, 0.985692), "pos": Vector3(-0, 0.009839, -0), "scale": Vector3(1, 1, 1)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.244343, 0.025405, 0.152458, 0.957292), "pos": Vector3(-0, 0.012903, -0), "scale": Vector3(1, 1, 1)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.022247, 0.014029, 0.32986, 0.943663), "pos": Vector3(-0, 0.014823, -0), "scale": Vector3(1, 1, 1)},
	"DEF-lid.T.L": {"rot": Quaternion(0.582974, 0.399804, 0.011827, 0.707219), "pos": Vector3(-0.022739, 0.03301, -0.000681), "scale": Vector3(1, 1, 1)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.143594, 0.034849, -0.359327, 0.921439), "pos": Vector3(0, 0.011555, -0), "scale": Vector3(1, 1, 1)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.17014, 0.033711, -0.199099, 0.964508), "pos": Vector3(0, 0.016797, -0), "scale": Vector3(1, 1, 1)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.245828, 0.000161, -0.316576, 0.916159), "pos": Vector3(-0, 0.011413, 0), "scale": Vector3(1, 1, 1)},
	"DEF-lid.T.R": {"rot": Quaternion(0.582967, -0.39981, -0.011821, 0.707221), "pos": Vector3(0.022739, 0.03301, -0.00068), "scale": Vector3(1, 1, 1)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.143595, -0.034845, 0.359302, 0.921449), "pos": Vector3(0, 0.011555, 0), "scale": Vector3(1, 1, 1)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.170138, -0.033717, 0.199133, 0.964501), "pos": Vector3(-0, 0.016797, -0), "scale": Vector3(1, 1, 1)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.245828, -0.000156, 0.316556, 0.916166), "pos": Vector3(0, 0.011414, -0), "scale": Vector3(1, 1, 1)},
	"DEF-lip.B.L": {"rot": Quaternion(-0.753345, -0.533308, 0.287678, -0.255528), "pos": Vector3(-0, 0.153811, -0.063976), "scale": Vector3(1, 1, 1)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.085829, 0.029629, 0.159585, 0.983), "pos": Vector3(-0, 0.018578, -0), "scale": Vector3(1, 1, 1)},
	"DEF-lip.B.R": {"rot": Quaternion(-0.753345, 0.533309, -0.287678, -0.255528), "pos": Vector3(-0, 0.153811, -0.063976), "scale": Vector3(1, 1, 1)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.085828, -0.029629, -0.159587, 0.982999), "pos": Vector3(-0, 0.018578, 0), "scale": Vector3(1, 1, 1)},
	"DEF-lip.T.L": {"rot": Quaternion(-0.707251, -0.506507, 0.232482, -0.434971), "pos": Vector3(-0, 0.143755, -0.081264), "scale": Vector3(1, 1, 1)},
	"DEF-lip.T.L.001": {"rot": Quaternion(0.000429, -0.081716, 0.194737, 0.977446), "pos": Vector3(0, 0.019885, 0), "scale": Vector3(1, 1, 1)},
	"DEF-lip.T.R": {"rot": Quaternion(-0.70725, 0.506507, -0.232482, -0.434971), "pos": Vector3(-0, 0.143755, -0.081264), "scale": Vector3(1, 1, 1)},
	"DEF-lip.T.R.001": {"rot": Quaternion(0.000429, 0.081716, -0.194739, 0.977445), "pos": Vector3(-0, 0.019885, -0), "scale": Vector3(1, 1, 1)},
	"DEF-nose": {"rot": Quaternion(0.980563, -0, 0, 0.196202), "pos": Vector3(-0, 0.035254, 0.200675), "scale": Vector3(1, 1, 1)},
	"DEF-nose.001": {"rot": Quaternion(-0.143642, 0, -0, 0.98963), "pos": Vector3(0, 0.02835, 0), "scale": Vector3(1, 1, 1)},
	"DEF-nose.002": {"rot": Quaternion(0, 0.494701, -0.869063, 0), "pos": Vector3(-0, 0.034063, 0.018345), "scale": Vector3(1, 1, 1)},
	"DEF-nose.003": {"rot": Quaternion(0.257607, 0, -0, 0.96625), "pos": Vector3(-0, 0.019785, 0), "scale": Vector3(1, 1, 1)},
	"DEF-nose.004": {"rot": Quaternion(0.997635, -0, 0, 0.068731), "pos": Vector3(-0, -0.044889, 0.211953), "scale": Vector3(1, 1, 1)},
	"DEF-nose.L": {"rot": Quaternion(-4.8e-05, -0.177226, 0.008006, 0.984138), "pos": Vector3(-0, 0.057657, -0), "scale": Vector3(1, 1, 1)},
	"DEF-nose.L.001": {"rot": Quaternion(0.20433, -0.095089, -0.277872, 0.933807), "pos": Vector3(-0.021421, 6.1e-05, -0.001039), "scale": Vector3(1, 1, 1)},
	"DEF-nose.R": {"rot": Quaternion(-4.8e-05, 0.177226, -0.008006, 0.984138), "pos": Vector3(0, 0.057657, 0), "scale": Vector3(1, 1, 1)},
	"DEF-nose.R.001": {"rot": Quaternion(-0.20433, -0.095089, -0.277872, -0.933807), "pos": Vector3(0.021421, 6.1e-05, -0.001039), "scale": Vector3(1, 1, 1)},
	"DEF-palm.01.L": {"rot": Quaternion(-0, 0, -0, 1), "pos": Vector3(-0, 0, -0), "scale": Vector3(1, 1, 1)},
	"DEF-palm.01.R": {"rot": Quaternion(0, 0, -0, 1), "pos": Vector3(0, 0, -0), "scale": Vector3(1, 1, 1)},
	"DEF-palm.02.L": {"rot": Quaternion(0, 0, -0, 1), "pos": Vector3(-0, 0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-palm.02.R": {"rot": Quaternion(0, -0, 0, 1), "pos": Vector3(0, -0, -0), "scale": Vector3(1, 1, 1)},
	"DEF-palm.03.L": {"rot": Quaternion(-0, -0, 0, 1), "pos": Vector3(0, 0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-palm.03.R": {"rot": Quaternion(0, -0, -0, 1), "pos": Vector3(-0, 0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-palm.04.L": {"rot": Quaternion(1e-06, -0, 0, 1), "pos": Vector3(0, -0, -0), "scale": Vector3(1, 1, 1)},
	"DEF-palm.04.R": {"rot": Quaternion(0, 0, 0, 1), "pos": Vector3(0, -0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-pelvis.L": {"rot": Quaternion(0, -0, 0, 1), "pos": Vector3(0, 0, -0), "scale": Vector3(1, 1, 1)},
	"DEF-pelvis.R": {"rot": Quaternion(0, 0, 0, 1), "pos": Vector3(-0, 0, -0), "scale": Vector3(1, 1, 1)},
	"DEF-shin.L": {"rot": Quaternion(0.7421524, -0.002362595, 0.002834077, 0.670221), "pos": Vector3(-5.551115e-17, 0.230021, 0), "scale": Vector3(1, 1, 1)},
	"DEF-shin.L.001": {"rot": Quaternion(0, -0.000928, -0, 1), "pos": Vector3(-0, 0.238056, -0), "scale": Vector3(1, 1, 1)},
	"DEF-shin.R": {"rot": Quaternion(0.7421514, 0.00236975, -0.003005313, 0.6702214), "pos": Vector3(5.551115e-17, 0.230021, 1.110223e-16), "scale": Vector3(1, 1, 1)},
	"DEF-shin.R.001": {"rot": Quaternion(-0, 0.000804, 0, 1), "pos": Vector3(0, 0.238056, 0), "scale": Vector3(1, 1, 1)},
	"DEF-shoulder.L": {"rot": Quaternion(-0, 0, -0, 1), "pos": Vector3(-0, -0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-shoulder.R": {"rot": Quaternion(-0, -0, 0, 1), "pos": Vector3(0, -0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-spine": {"rot": Quaternion(0.9586167, 0, 0, 0.2846999), "pos": Vector3(0, 0.05556303, 0.393798), "scale": Vector3(1, 1, 1)},
	"DEF-spine.001": {"rot": Quaternion(-0.259937, -2.1e-05, -9.3e-05, 0.965626), "pos": Vector3(-0, 0.14837, -0), "scale": Vector3(1, 1, 1)},
	"DEF-spine.002": {"rot": Quaternion(-0.159818, -8e-05, -0.000271, 0.987146), "pos": Vector3(0, 0.140022, 0), "scale": Vector3(1, 1, 1)},
	"DEF-spine.003": {"rot": Quaternion(-0.091555, -5.6e-05, 8.5e-05, 0.9958), "pos": Vector3(-0, 0.115109, -0), "scale": Vector3(1, 1, 1)},
	"DEF-spine.004": {"rot": Quaternion(0.238218, -3.8e-05, 0.000709, 0.971211), "pos": Vector3(-0, 0.106381, -0), "scale": Vector3(1, 1, 1)},
	"DEF-spine.005": {"rot": Quaternion(-0.135298, -3.6e-05, -0.000445, 0.990805), "pos": Vector3(0, 0.067645, -0), "scale": Vector3(1, 1, 1)},
	"DEF-spine.006": {"rot": Quaternion(-0.012174, 0, -0, 0.999926), "pos": Vector3(-0, 0.0675, -0), "scale": Vector3(1, 1, 1)},
	"DEF-teeth.B": {"rot": Quaternion(0, -0, -0, 1), "pos": Vector3(-0, -0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-teeth.T": {"rot": Quaternion(0, 0, -0, 1), "pos": Vector3(-0, 0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-temple.L": {"rot": Quaternion(-0.993983, 0.093444, -0.008642, 0.056495), "pos": Vector3(0.1495, 0.082951, 0.074725), "scale": Vector3(1, 1, 1)},
	"DEF-temple.R": {"rot": Quaternion(-0.993983, -0.093444, 0.008642, 0.056495), "pos": Vector3(-0.1495, 0.082951, 0.074725), "scale": Vector3(1, 1, 1)},
	"DEF-thigh.L": {"rot": Quaternion(0.4587265, 0.2219325, 0.05962328, 0.8583478), "pos": Vector3(0.096384, 0.067777, 0.01991), "scale": Vector3(1, 1, 1)},
	"DEF-thigh.L.001": {"rot": Quaternion(-0, 8.5e-05, 0, 1), "pos": Vector3(0, 0.230021, -0), "scale": Vector3(1, 1, 1)},
	"DEF-thigh.R": {"rot": Quaternion(0.4587243, -0.2219386, -0.0596137, 0.8583481), "pos": Vector3(-0.096384, 0.067777, 0.01991), "scale": Vector3(1, 1, 1)},
	"DEF-thigh.R.001": {"rot": Quaternion(-0, -0.000195, 0, 1), "pos": Vector3(-0, 0.230021, -0), "scale": Vector3(1, 1, 1)},
	"DEF-thumb.01.L": {"rot": Quaternion(-0.064849, 0.70803, 0.171975, 0.681845), "pos": Vector3(0.000174, -0.002335, 0.01387), "scale": Vector3(1, 1, 1)},
	"DEF-thumb.01.R": {"rot": Quaternion(-0.064849, -0.70803, -0.171976, 0.681845), "pos": Vector3(-0.000174, -0.002334, 0.01387), "scale": Vector3(1, 1, 1)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.041549, 0.012233, -0.02741, 0.998685), "pos": Vector3(0, 0.084562, -0), "scale": Vector3(1, 1, 1)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.041548, -0.012233, 0.027409, 0.998686), "pos": Vector3(-0, 0.085151, -0), "scale": Vector3(1, 1, 1)},
	"DEF-thumb.03.L": {"rot": Quaternion(-0.09844, -0.015687, -0.022151, 0.994773), "pos": Vector3(0, 0.030633, 0), "scale": Vector3(1, 1, 1)},
	"DEF-thumb.03.R": {"rot": Quaternion(-0.098437, 0.015687, 0.022153, 0.994773), "pos": Vector3(0, 0.030846, -0), "scale": Vector3(1, 1, 1)},
	"DEF-toe.L": {"rot": Quaternion(-1.4e-05, 0.982282, -0.187408, 5.3e-05), "pos": Vector3(0, 0.126797, -0), "scale": Vector3(1, 1, 1)},
	"DEF-toe.R": {"rot": Quaternion(-6e-06, 0.982283, -0.187406, 5.2e-05), "pos": Vector3(0, 0.126797, 0), "scale": Vector3(1, 1, 1)},
	"DEF-tongue": {"rot": Quaternion(0.928352, 0, 0, 0.371702), "pos": Vector3(-0, 0.134071, -0.046123), "scale": Vector3(1, 1, 1)},
	"DEF-tongue.001": {"rot": Quaternion(-0.179217, -0, -0, 0.98381), "pos": Vector3(-0, 0.025104, 0), "scale": Vector3(1, 1, 1)},
	"DEF-tongue.002": {"rot": Quaternion(-0.355449, 0, -0, 0.934696), "pos": Vector3(0, 0.033328, 0), "scale": Vector3(1, 1, 1)},
	"DEF-upper_arm.L": {"rot": Quaternion(-0.367517, -0.346255, -0.249437, 0.826329), "pos": Vector3(-0.000862, 0.115608, -0.031376), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(0, 0.001342, 1e-06, 0.999999), "pos": Vector3(0, 0.11566, 0), "scale": Vector3(1, 1, 1)},
	"DEF-upper_arm.R": {"rot": Quaternion(-0.506413, 0.375737, 0.355925, 0.689699), "pos": Vector3(0.000862, 0.115608, -0.031376), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(-0, -0.001338, 1e-06, 0.999999), "pos": Vector3(-0, 0.115697, -0), "scale": Vector3(1, 1, 1)},
	"MCH-eye.L": {"rot": Quaternion(0.00229, -1e-06, 0.022724, 0.999739), "pos": Vector3(0, -0.036917, 0), "scale": Vector3(1, 1, 1)},
	"MCH-eye.R": {"rot": Quaternion(0.00229, 1e-06, -0.022724, 0.999739), "pos": Vector3(-0, -0.036917, 0), "scale": Vector3(1, 1, 1)},
	"MCH-jaw_master_bottom": {"rot": Quaternion(0.956095, -0, 0, 0.293056), "pos": Vector3(-0, 0.010986, 0.066326), "scale": Vector3(1, 1, 1)},
	"MCH-jaw_master_top": {"rot": Quaternion(0.956096, -0, 0, 0.293055), "pos": Vector3(-0, 0.010986, 0.066326), "scale": Vector3(1, 1, 1)},
	"MCH-spine": {"rot": Quaternion(-0.785633, 0, 0, 0.618692), "pos": Vector3(0, -0.105659, 0.003599), "scale": Vector3(1, 1, 1)},
	"MCH-spine.001": {"rot": Quaternion(-0, 0, 0, 1), "pos": Vector3(-0, -0.065223, 0.1262), "scale": Vector3(1, 1, 1)},
	"MCH-spine.002": {"rot": Quaternion(0.1564345, 3.707081e-07, -3.317972e-07, 0.9876883), "pos": Vector3(5.326651e-05, -0.1383809, 0.09732683), "scale": Vector3(1, 1, 1)},
	"MCH-spine.003": {"rot": Quaternion(-0.6415671, -1.478341e-07, -3.786242e-07, 0.7670669), "pos": Vector3(5.839985e-05, 0.1147786, 0.000981098), "scale": Vector3(1, 1, 1)},
	"MCH-thigh_tweak.L": {"rot": Quaternion(0.943991, 0.00233, -0.00091, 0.329961), "pos": Vector3(0.10239, 0.069326, 0.01833), "scale": Vector3(1, 1, 1)},
	"MCH-thigh_tweak.R": {"rot": Quaternion(0.943991, -0.002345, 0.000916, 0.329961), "pos": Vector3(-0.10239, 0.069326, 0.01833), "scale": Vector3(1, 1, 1)},
	"MCH-torso.parent": {"rot": Quaternion(-0.707107, 0, 0, 0.707107), "pos": Vector3(0, 1.123403, -0.006307), "scale": Vector3(1, 1, 1)},
	"ORG-breast.L": {"rot": Quaternion(-0.02475, 0.404944, 0.913999, 0.003777), "pos": Vector3(0.090529, 0.101775, -0.048059), "scale": Vector3(1, 1, 1)},
	"ORG-breast.R": {"rot": Quaternion(-0.02475, -0.404944, -0.913999, 0.003777), "pos": Vector3(-0.090529, 0.101775, -0.048059), "scale": Vector3(1, 1, 1)},
	"ORG-ear.L": {"rot": Quaternion(0.013792, -0.098521, -0.078542, 0.991935), "pos": Vector3(0.136241, -0.016288, 0.054135), "scale": Vector3(1, 1, 1)},
	"ORG-ear.R": {"rot": Quaternion(0.013792, 0.098521, 0.078542, 0.991935), "pos": Vector3(-0.136241, -0.016288, 0.054135), "scale": Vector3(1, 1, 1)},
	"ORG-eye.L": {"rot": Quaternion(0, -0, 0, 1), "pos": Vector3(0, -0.036917, 0), "scale": Vector3(1, 1, 1)},
	"ORG-eye.R": {"rot": Quaternion(0, -0, -0, 1), "pos": Vector3(-0, -0.036917, 0), "scale": Vector3(1, 1, 1)},
	"ORG-face": {"rot": Quaternion(-0.022897, -0, -0, 0.999738), "pos": Vector3(0, 0, 0), "scale": Vector3(1, 1, 1)},
	"ORG-jaw_master": {"rot": Quaternion(0, 0, 0, 1), "pos": Vector3(-0, -0, 0), "scale": Vector3(1, 1, 1)},
	"ORG-nose_master": {"rot": Quaternion(-0, 0.705846, 0.708365, 0), "pos": Vector3(-0, -0.038604, 0.201443), "scale": Vector3(1, 1, 1)},
	"ORG-palm.01.L": {"rot": Quaternion(0.012483, 0.735519, 0.073815, 0.673355), "pos": Vector3(-0.002439, 0.022887, 0.01347), "scale": Vector3(1, 1, 1)},
	"ORG-palm.01.R": {"rot": Quaternion(0.012482, -0.73552, -0.073815, 0.673355), "pos": Vector3(0.002439, 0.022887, 0.01347), "scale": Vector3(1, 1, 1)},
	"ORG-palm.02.L": {"rot": Quaternion(-0.003358, 0.740178, -0.008756, 0.672345), "pos": Vector3(-0.005718, 0.02601, 0.000294), "scale": Vector3(1, 1, 1)},
	"ORG-palm.02.R": {"rot": Quaternion(-0.003358, -0.740178, 0.008756, 0.672345), "pos": Vector3(0.005718, 0.02601, 0.000294), "scale": Vector3(1, 1, 1)},
	"ORG-palm.03.L": {"rot": Quaternion(-0.026702, 0.705052, -0.051861, 0.706752), "pos": Vector3(-0.006327, 0.025457, -0.012324), "scale": Vector3(1, 1, 1)},
	"ORG-palm.03.R": {"rot": Quaternion(-0.026702, -0.705052, 0.051861, 0.706752), "pos": Vector3(0.006327, 0.025457, -0.012324), "scale": Vector3(1, 1, 1)},
	"ORG-palm.04.L": {"rot": Quaternion(-0.035085, 0.741244, -0.079435, 0.665594), "pos": Vector3(-0.005608, 0.023181, -0.024621), "scale": Vector3(1, 1, 1)},
	"ORG-palm.04.R": {"rot": Quaternion(-0.035085, -0.741244, 0.079435, 0.665594), "pos": Vector3(0.005608, 0.023181, -0.024621), "scale": Vector3(1, 1, 1)},
	"ORG-pelvis.L": {"rot": Quaternion(-0.201099, -0.901563, -0.266767, 0.274917), "pos": Vector3(0, -0, 0), "scale": Vector3(1, 1, 1)},
	"ORG-pelvis.R": {"rot": Quaternion(-0.201099, 0.901563, 0.266767, 0.274916), "pos": Vector3(0, -0, 0), "scale": Vector3(1, 1, 1)},
	"ORG-shoulder.L": {"rot": Quaternion(-0.424921, -0.424921, -0.565192, 0.565192), "pos": Vector3(0.031147, 0.116327, 0.001456), "scale": Vector3(1, 1, 1)},
	"ORG-shoulder.R": {"rot": Quaternion(-0.424921, 0.424921, 0.565192, 0.565192), "pos": Vector3(-0.031147, 0.116327, 0.001455), "scale": Vector3(1, 1, 1)},
	"ORG-spine": {"rot": Quaternion(-0, 0, 0, 1), "pos": Vector3(0, -0, -0), "scale": Vector3(1, 1, 1)},
	"ORG-spine.003": {"rot": Quaternion(1e-07, -2.646978e-23, -2.812414e-23, 1), "pos": Vector3(0, 0, -2.775558e-17), "scale": Vector3(1, 1, 1)},
	"ORG-spine.004": {"rot": Quaternion(0.2305522, -0.0001000038, 0.0004338957, 0.9730599), "pos": Vector3(6.029989e-05, 0.1063675, -0.001677597), "scale": Vector3(1, 1, 1)},
	"ORG-spine.005": {"rot": Quaternion(-0.135298, -3.590695e-05, -0.0004449943, 0.9908048), "pos": Vector3(-5.289282e-13, 0.06764494, 4.962631e-08), "scale": Vector3(1, 1, 1)},
	"ORG-spine.006": {"rot": Quaternion(-0.0121739, -9.999999e-08, 9.552329e-15, 0.9999259), "pos": Vector3(-7.981348e-14, 0.0675001, -6.492029e-14), "scale": Vector3(1, 1, 1)},
	"ORG-teeth.B": {"rot": Quaternion(0.884117, 0, -0, 0.467266), "pos": Vector3(-0, 0.146239, -0.05498), "scale": Vector3(1, 1, 1)},
	"ORG-teeth.T": {"rot": Quaternion(-0.705847, -0, -0, 0.708365), "pos": Vector3(-0, -0.049155, 0.200425), "scale": Vector3(1, 1, 1)},
	"breast.L.002": {"rot": Quaternion(0.151275, 0.122594, 0.013618, 0.980766), "pos": Vector3(-0, 0.11009, -0), "scale": Vector3(1, 1, 1)},
	"breast.L.004": {"rot": Quaternion(-0.112942, -0.002858, 0.232457, 0.966023), "pos": Vector3(-0, 0.185912, 0), "scale": Vector3(1, 1, 1)},
	"breast.R.002": {"rot": Quaternion(0.151275, -0.122594, -0.013618, 0.980766), "pos": Vector3(0, 0.11009, 0), "scale": Vector3(1, 1, 1)},
	"breast.R.004": {"rot": Quaternion(-0.112942, 0.002858, -0.232457, 0.966023), "pos": Vector3(0, 0.185912, 0), "scale": Vector3(1, 1, 1)},
	"eye_master.L": {"rot": Quaternion(0.021752, 0.705442, 0.707958, 0.025959), "pos": Vector3(0.058004, 0.036022, 0.167555), "scale": Vector3(1, 1, 1)},
	"eye_master.R": {"rot": Quaternion(0.021752, -0.705442, -0.707958, 0.025958), "pos": Vector3(-0.058004, 0.036022, 0.167555), "scale": Vector3(1, 1, 1)},
	"jaw_master": {"rot": Quaternion(0.956095, -0, 0, 0.293056), "pos": Vector3(-0, 0.010987, 0.066326), "scale": Vector3(1, 1, 1)},
	"spine_fk": {"rot": Quaternion(0.902277, -0, -0, 0.431156), "pos": Vector3(0, 0, -0.016157), "scale": Vector3(1, 1, 1)},
	"spine_fk.001": {"rot": Quaternion(0.785633, -0, -0, 0.618692), "pos": Vector3(0, -0, 0), "scale": Vector3(1, 1, 1)},
	"spine_fk.002": {"rot": Quaternion(0.6415669, 1e-07, 1e-07, 0.7670671), "pos": Vector3(-6.776264e-21, 1.110223e-16, 0), "scale": Vector3(1, 1, 1)},
	"spine_fk.003": {"rot": Quaternion(0.5792129, 1e-07, 1e-07, 0.8151763), "pos": Vector3(-2.710505e-20, -5.551115e-17, 1e-07), "scale": Vector3(1, 1, 1)},
	"thigh_tweak.L": {"rot": Quaternion(0, -0, -0, 1), "pos": Vector3(-0.006017, 0.002165, -0.00027), "scale": Vector3(1, 1, 1)},
	"thigh_tweak.R": {"rot": Quaternion(0, 0, 0, 1), "pos": Vector3(0.006017, 0.002165, -0.00027), "scale": Vector3(1, 1, 1)},
	"torso": {"rot": Quaternion(0, 0, 0, 1), "pos": Vector3(0, 3.496769e-07, -0.5649997), "scale": Vector3(1, 1, 1)},
	"tweak_spine": {"rot": Quaternion(0, -0, -0, 1), "pos": Vector3(-0, -0.14837, -0), "scale": Vector3(1, 1, 1)},
	"tweak_spine.003": {"rot": Quaternion(0, 0, -5.872982e-23, 1), "pos": Vector3(1.355253e-20, -1e-07, -2.775558e-17), "scale": Vector3(1, 1, 1)},
}


## Postura base (dicionario osso -> {"rot","pos"}) para o palco aplicar.
func base_pose() -> Dictionary:
	return BASE_POSE


## Parceiro masculino AUTORADO POSE A POSE (F3 rodada 5, 2026-12-15;
## Lucas 18:24: "basicamente em todas o homem esta quebrado" — o supino
## rigido generico da rodada 4 tinha bracos mortos ao lado do tronco,
## pernas tortas e titjob flutuando). Corpo de verdade por pose sobre a
## mesma base: pelve (DEF-spine) e peca INTACTAS (base grudada na pelve
## dele, engajamento na pelve dela revalidado — nada se moveu), torso
## reclinado/levantado por spine.001-.004, bracos em IK de dois ossos
## com as maos segurando nela (cintura/quadril/nadegas; blow: mao na
## cabeca dela + mao na coxa; titjob: em pe, maos apertando os seios),
## dedos fechando ao agarrar, pernas em IK com pes plantados no chao
## (titjob: no nivel dos joelhos dela, a cama da cena) e joelhos
## dobrados de apoio. Twist .001 no meio-caminho pai->filho com
## compensacao da junta. male_shift, PENIS_BASE_POSE e BASE_POSE dela
## intactos. Cabeca dele segue escondida no palco (POV, V30).
## MASCULINO aa270fe (2026-12-15): tronco levantado (spine.001-.004,
## delta mundo distribuido) p/ peito/ombros lerem atras dela + bracos
## re-IK 2 ossos com maos no alvo (quadril/nadegas/cabeca/seios no
## titjob). Pelve/pernas/pes/peca/dedos intactos.
## RE-AUTORADO RIGIDO (2026-12-15): casca provada limpa (controle
## masculino-casca); a quebra era a MALE_BASE_POSE derivada. Base =
## locais de repouso do male.glb, root rigido ate a pelve anterior
## (pos+rot de DEF-spine preservadas: peca x pelve dele e engajamento
## intactos), coluna reclinada com apoio, IK bracos/pernas com pole,
## maos no alvo nela dedos fechando, pes plantados, escala 1.
## RIDE VIDEO 659ee4ae (Lucas 2026-12-16): homem yaw rigido -90
## em torno da pelve (so colo embaixo dela, tronco atras/baixo,
## pernas sob a mesa), maos espalmadas nas nadegas dedos leves
## no dict (palco soma o curl; 118+35 lia garra), pes sob a mesa.
## Bracos dela IK maos no tampo teclado/mouse + canais de braco
## do ciclo x0,15 (mao plantada). Pelve/peca/engajamento intactos.
## RIDE CENTRALIZAR (Lucas 2026-12-16): video sem mao sobre a
## nadega; ele centralizado embaixo dela (male_shift x +0,0205,
## pelve dele x=0) p/ peca inserida na vagina; maos IK p/ baixo
## ao lado das coxas dele, escondidas, dedos p/ baixo.
## FRENTE3 HOMEM (2026-12-16): eixo do corpo dele alinhado ao dela
## (rotacao rigida 90 graus em Y pela pelve; pelve/peca/engajamento
## intactos) / tronco sentado / maos no alvo sem garra, conforme a
## pose. Ver docs/phase-2-2/malha-limpa/frente3-homem/.
## HELPERS ORG (2026-12-16 frente1): DEF-shoulder/breast/rosto sao
## filhos de ORG nao-posados; a compensacao local ficou velha apos
## levantar/rotacionar o tronco e arrastava o tronco ~0,5 m p/ o lado
## (massa fundida). Locais recalculados pelo frame atual da coluna
## (spine.003 ombro/peito, spine.006 rosto); cadeia principal intacta.
## FRENTE6 MASCULINO POS-SOLVER (2026-12-16): tronco/maos/pernas
## re-autorados ao redor da pelve nova do aim (alvos em mundo
## final menos aim_delta; pelve/peca intactas), apoio plantado
## chao/cama/mesa, maos no alvo sem garra, helpers ORG
## recalculados (fix_helpers.py). Ver scratch frente6.
const MALE_BASE_POSE := {
	"root": {"rot": Quaternion(0.992265, -0.019465, -0.062126, 0.105696), "pos": Vector3(0.098757, 0.432626, 0.893059), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"MCH-torso.parent": {"rot": Quaternion(-0.500000, -0.500000, -0.500000, 0.500000), "pos": Vector3(-0.005888, 1.119846, 0.028530), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-breast.L": {"rot": Quaternion(-0.084603, -0.115584, 0.766664, 0.625866), "pos": Vector3(0.502472, 0.006318, -0.825164), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-breast.R": {"rot": Quaternion(-0.072509, -0.115584, 0.767903, 0.625866), "pos": Vector3(0.297997, 0.161894, -0.827638), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.L": {"rot": Quaternion(0.706101, 0.682986, 0.175271, 0.065049), "pos": Vector3(-0.099265, -0.946978, -0.164778), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.L.001": {"rot": Quaternion(-0.251231, 0.004435, 0.019274, 0.967725), "pos": Vector3(-0.000000, 0.026928, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.L.002": {"rot": Quaternion(-0.304009, 0.009494, 0.060805, 0.950679), "pos": Vector3(0.000000, 0.025906, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.L.003": {"rot": Quaternion(-0.206723, 0.003956, 0.071048, 0.975809), "pos": Vector3(-0.000000, 0.015337, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.L.004": {"rot": Quaternion(0.438864, 0.015752, 0.850543, 0.289355), "pos": Vector3(-0.061624, -0.965113, -0.105830), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R": {"rot": Quaternion(-0.319621, 0.217625, -0.650464, 0.653742), "pos": Vector3(-0.058295, -0.948415, 0.018819), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R.001": {"rot": Quaternion(-0.251228, -0.004434, -0.019271, 0.967726), "pos": Vector3(-0.000000, 0.026928, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R.002": {"rot": Quaternion(-0.304012, -0.009495, -0.060811, 0.950678), "pos": Vector3(-0.000000, 0.025906, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R.003": {"rot": Quaternion(-0.206722, -0.003955, -0.071043, 0.975809), "pos": Vector3(0.000000, 0.015337, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R.004": {"rot": Quaternion(0.925561, -0.289184, 0.240868, 0.041146), "pos": Vector3(-0.049345, -0.965543, -0.050802), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.L": {"rot": Quaternion(0.036934, 0.465980, -0.335760, 0.817780), "pos": Vector3(-0.128127, -0.960195, -0.161172), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.L.001": {"rot": Quaternion(-0.591926, -0.065779, 0.635518, -0.491339), "pos": Vector3(-0.094811, -0.916134, -0.175588), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.230464, 0.001450, 0.250759, 0.940215), "pos": Vector3(0.000000, 0.068701, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.L.003": {"rot": Quaternion(0.808336, -0.398671, -0.351764, 0.252818), "pos": Vector3(-0.040874, -0.966594, -0.108501), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.R": {"rot": Quaternion(0.323207, 0.899892, -0.102923, 0.274114), "pos": Vector3(-0.085996, -0.961673, 0.027628), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.R.001": {"rot": Quaternion(-0.491833, -0.498378, 0.712353, 0.047664), "pos": Vector3(-0.049566, -0.917721, 0.027168), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.230464, -0.001450, -0.250759, 0.940215), "pos": Vector3(0.000000, 0.068701, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.R.003": {"rot": Quaternion(-0.164220, -0.166092, 0.863586, 0.446837), "pos": Vector3(-0.029432, -0.966996, -0.057228), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.B.L": {"rot": Quaternion(-0.501167, 0.577206, -0.046171, 0.643065), "pos": Vector3(-0.126509, -1.046712, -0.091871), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.666127, 0.000000, 0.080985, 0.741428), "pos": Vector3(0.000000, 0.085693, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.B.R": {"rot": Quaternion(0.158618, 0.749489, 0.483980, 0.422931), "pos": Vector3(-0.114280, -1.047141, -0.037070), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.666128, 0.000000, -0.080985, 0.741428), "pos": Vector3(0.000000, 0.085693, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.T.L": {"rot": Quaternion(-0.109906, 0.193486, 0.973211, -0.057824), "pos": Vector3(-0.128127, -0.960195, -0.161172), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.371601, 0.000000, 0.522111, 0.767667), "pos": Vector3(-0.000000, 0.058252, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.T.R": {"rot": Quaternion(0.924408, 0.015135, -0.318775, -0.208864), "pos": Vector3(-0.085996, -0.961673, 0.027628), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.371600, -0.000000, -0.522111, 0.767667), "pos": Vector3(-0.000000, 0.058252, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-chin": {"rot": Quaternion(-0.256124, -0.414979, -0.660822, 0.570532), "pos": Vector3(-0.172510, 0.852956, 0.685344), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-chin.001": {"rot": Quaternion(-0.505838, -0.000000, -0.000000, 0.862629), "pos": Vector3(-0.000000, 0.018715, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-chin.L": {"rot": Quaternion(-0.526525, -0.000000, 0.288905, 0.799566), "pos": Vector3(0.000000, 0.069995, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-chin.R": {"rot": Quaternion(-0.526525, 0.000000, -0.288905, 0.799565), "pos": Vector3(0.000000, 0.069995, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L": {"rot": Quaternion(0.054222, 0.743934, -0.319158, 0.584603), "pos": Vector3(-0.189114, -0.975262, -0.121698), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L.001": {"rot": Quaternion(-0.309493, 0.807175, -0.086094, 0.495248), "pos": Vector3(-0.172233, -0.945862, -0.137003), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L.002": {"rot": Quaternion(0.774782, -0.522573, -0.339073, -0.107979), "pos": Vector3(-0.182129, -0.926908, -0.147644), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L.003": {"rot": Quaternion(-0.517760, -0.000000, -0.192017, 0.833699), "pos": Vector3(-0.000000, 0.033812, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L.004": {"rot": Quaternion(0.616084, 0.307360, -0.566152, 0.453257), "pos": Vector3(-0.209581, -0.966079, -0.126528), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R": {"rot": Quaternion(0.376614, 0.680380, -0.231265, 0.584603), "pos": Vector3(-0.183677, -0.919256, 0.010049), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R.001": {"rot": Quaternion(0.217719, 0.643018, 0.161976, 0.716164), "pos": Vector3(-0.154557, -0.896591, 0.014723), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R.002": {"rot": Quaternion(-0.145585, 0.270315, 0.746389, 0.590457), "pos": Vector3(-0.153411, -0.876224, 0.027146), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R.003": {"rot": Quaternion(-0.517760, 0.000000, 0.192017, 0.833699), "pos": Vector3(0.000000, 0.033812, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R.004": {"rot": Quaternion(-0.475922, -0.420441, 0.764267, -0.112351), "pos": Vector3(-0.196801, -0.905001, 0.022342), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye.L": {"rot": Quaternion(-0.223982, -0.290277, 0.723748, 0.584603), "pos": Vector3(0.172806, -0.180253, -0.981780), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye.R": {"rot": Quaternion(-0.220288, -0.293187, 0.723708, 0.584603), "pos": Vector3(0.044689, -0.074691, -0.979673), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_iris.L": {"rot": Quaternion(-0.000001, -0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, 0.043890, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_iris.R": {"rot": Quaternion(-0.000001, -0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000000, 0.043890, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_master.L": {"rot": Quaternion(-0.222140, -0.271892, 0.731415, 0.584603), "pos": Vector3(0.174071, -0.205826, -0.976515), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_master.R": {"rot": Quaternion(-0.222139, -0.271892, 0.731415, 0.584603), "pos": Vector3(0.044111, -0.101672, -0.977268), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.127672, -0.012001, -0.044622, 0.990740), "pos": Vector3(-0.000000, 0.065258, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.127672, 0.012001, 0.044622, 0.990739), "pos": Vector3(0.000000, 0.065258, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_index.02.L": {"rot": Quaternion(-0.096935, 0.004239, -0.014452, 0.995177), "pos": Vector3(0.000000, 0.048413, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_index.02.R": {"rot": Quaternion(-0.096935, -0.004239, 0.014452, 0.995177), "pos": Vector3(-0.000000, 0.048413, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_index.03.L": {"rot": Quaternion(0.023879, 0.007650, 0.008670, 0.999648), "pos": Vector3(0.000000, 0.026767, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_index.03.R": {"rot": Quaternion(0.023879, -0.007650, -0.008670, 0.999648), "pos": Vector3(0.000000, 0.026767, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.063270, -0.070814, 0.056860, 0.993856), "pos": Vector3(-0.000000, 0.069742, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_middle.01.R": {"rot": Quaternion(0.063270, 0.070814, -0.056860, 0.993856), "pos": Vector3(-0.000000, 0.069742, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_middle.02.L": {"rot": Quaternion(-0.079889, 0.030417, -0.021879, 0.996099), "pos": Vector3(0.000000, 0.057654, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_middle.02.R": {"rot": Quaternion(-0.079888, -0.030417, 0.021878, 0.996099), "pos": Vector3(-0.000000, 0.057654, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_middle.03.L": {"rot": Quaternion(0.014137, -0.027014, 0.004431, 0.999525), "pos": Vector3(0.000000, 0.024160, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_middle.03.R": {"rot": Quaternion(0.014137, 0.027014, -0.004431, 0.999525), "pos": Vector3(0.000000, 0.024160, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(0.031797, -0.063850, 0.147002, 0.986561), "pos": Vector3(-0.000000, 0.068304, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(0.031797, 0.063850, -0.147002, 0.986561), "pos": Vector3(0.000000, 0.068304, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(-0.088952, -0.038880, 0.043307, 0.994334), "pos": Vector3(0.000000, 0.042654, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(-0.088952, 0.038880, -0.043307, 0.994334), "pos": Vector3(-0.000000, 0.042654, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(0.005431, -0.034085, 0.015009, 0.999291), "pos": Vector3(-0.000000, 0.018910, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(0.005431, 0.034086, -0.015009, 0.999291), "pos": Vector3(0.000000, 0.018910, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_ring.01.L": {"rot": Quaternion(0.040750, -0.007551, 0.118022, 0.992146), "pos": Vector3(-0.000000, 0.069573, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_ring.01.R": {"rot": Quaternion(0.040750, 0.007550, -0.118022, 0.992146), "pos": Vector3(-0.000000, 0.069573, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_ring.02.L": {"rot": Quaternion(-0.089104, -0.001784, 0.006571, 0.995999), "pos": Vector3(0.000000, 0.057960, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_ring.02.R": {"rot": Quaternion(-0.089105, 0.001784, -0.006570, 0.995999), "pos": Vector3(0.000000, 0.057960, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_ring.03.L": {"rot": Quaternion(0.015288, -0.063911, 0.005856, 0.997821), "pos": Vector3(0.000000, 0.022851, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_ring.03.R": {"rot": Quaternion(0.015289, 0.063911, -0.005857, 0.997821), "pos": Vector3(-0.000000, 0.022851, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-foot.L": {"rot": Quaternion(-0.408266, 0.065511, 0.139993, 0.899683), "pos": Vector3(-0.000000, 0.268928, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-foot.R": {"rot": Quaternion(-0.421637, -0.075612, -0.153835, 0.890415), "pos": Vector3(-0.000000, 0.268929, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forearm.L": {"rot": Quaternion(0.095309, 0.007293, -0.087066, 0.991606), "pos": Vector3(-0.000000, 0.132381, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forearm.L.001": {"rot": Quaternion(-0.000000, -0.562822, 0.000000, 0.826578), "pos": Vector3(0.000000, 0.108935, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forearm.R": {"rot": Quaternion(0.122092, -0.084739, 0.041929, 0.988005), "pos": Vector3(0.000000, 0.132381, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forearm.R.001": {"rot": Quaternion(-0.000000, 0.562822, -0.000000, 0.826578), "pos": Vector3(-0.000000, 0.108934, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.L": {"rot": Quaternion(0.937978, -0.326727, -0.109297, 0.038750), "pos": Vector3(-0.015038, -0.933105, -0.114661), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.935059, -0.270888, -0.226550, 0.030975), "pos": Vector3(-0.030303, -0.922977, -0.147332), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.796527, -0.346465, -0.479021, -0.126670), "pos": Vector3(-0.074730, -0.894426, -0.179469), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.R": {"rot": Quaternion(0.100105, 0.026172, 0.938942, 0.328149), "pos": Vector3(-0.003317, -0.933516, -0.062137), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.R.001": {"rot": Quaternion(-0.015394, 0.021622, 0.961689, 0.272855), "pos": Vector3(-0.003212, -0.923928, -0.025928), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.R.002": {"rot": Quaternion(-0.291389, 0.192996, 0.882676, 0.314210), "pos": Vector3(-0.029668, -0.896007, 0.022468), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-hand.L": {"rot": Quaternion(-0.107877, -0.697057, 0.064994, 0.705868), "pos": Vector3(0.000000, 0.108935, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-hand.R": {"rot": Quaternion(-0.064818, 0.530745, 0.007376, 0.845017), "pos": Vector3(0.000000, 0.108935, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw": {"rot": Quaternion(-0.041687, -0.618917, -0.475220, 0.623995), "pos": Vector3(-0.205248, 0.825287, 0.658114), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw.L": {"rot": Quaternion(-0.253257, 0.828743, -0.130703, -0.481624), "pos": Vector3(-0.175732, 0.675843, 0.693995), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw.L.001": {"rot": Quaternion(-0.298708, 0.000000, 0.157656, 0.941232), "pos": Vector3(0.000000, 0.055256, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw.R": {"rot": Quaternion(-0.499716, 0.708710, 0.026668, -0.497296), "pos": Vector3(-0.130595, 0.788064, 0.525700), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw.R.001": {"rot": Quaternion(-0.298708, 0.000000, -0.157656, 0.941232), "pos": Vector3(-0.000000, 0.055256, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw_master": {"rot": Quaternion(0.222140, -0.760653, -0.174072, 0.584603), "pos": Vector3(-0.153164, 0.731954, 0.609847), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.L": {"rot": Quaternion(0.254858, -0.129551, 0.914487, -0.286317), "pos": Vector3(0.137578, -0.189285, -1.015184), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.097239, -0.016502, -0.126256, 0.987082), "pos": Vector3(0.000000, 0.012512, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.224860, -0.023276, -0.148983, 0.962653), "pos": Vector3(-0.000000, 0.016664, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.022743, -0.014688, -0.315970, 0.948383), "pos": Vector3(0.000000, 0.019080, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.R": {"rot": Quaternion(-0.188396, 0.218499, -0.082073, 0.953955), "pos": Vector3(0.018230, -0.132687, -1.015594), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.097240, 0.016502, 0.126257, 0.987082), "pos": Vector3(-0.000000, 0.012512, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.224860, 0.023276, 0.148983, 0.962653), "pos": Vector3(-0.000000, 0.016664, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.022744, 0.014688, 0.315968, 0.948384), "pos": Vector3(-0.000000, 0.019080, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.L": {"rot": Quaternion(-0.127303, 0.469569, 0.563310, 0.667817), "pos": Vector3(0.151363, -0.241404, -1.003592), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.145649, 0.031514, -0.342090, 0.927776), "pos": Vector3(0.000000, 0.013585, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.158857, 0.029529, -0.159893, 0.973821), "pos": Vector3(0.000000, 0.021753, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.244099, -0.002720, -0.303540, 0.921017), "pos": Vector3(0.000000, 0.014574, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.R": {"rot": Quaternion(0.482037, -0.017267, 0.775349, 0.407647), "pos": Vector3(0.008516, -0.079498, -1.004762), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.145648, -0.031514, 0.342094, 0.927774), "pos": Vector3(-0.000000, 0.013585, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.158855, -0.029527, 0.159879, 0.973823), "pos": Vector3(-0.000000, 0.021752, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.244100, 0.002719, 0.303549, 0.921013), "pos": Vector3(-0.000000, 0.014574, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.B.L": {"rot": Quaternion(0.810439, 0.046961, 0.480758, 0.331444), "pos": Vector3(-0.118410, 0.832428, 0.686166), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.087964, 0.029603, 0.163556, 0.982158), "pos": Vector3(0.000000, 0.015501, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.B.R": {"rot": Quaternion(-0.188456, 0.697739, -0.583332, 0.370632), "pos": Vector3(-0.118410, 0.832428, 0.686166), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.087964, -0.029603, -0.163557, 0.982158), "pos": Vector3(0.000000, 0.015501, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.T.L": {"rot": Quaternion(0.771203, -0.113671, 0.440445, 0.445346), "pos": Vector3(-0.102606, 0.824506, 0.685123), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.T.L.001": {"rot": Quaternion(-0.002952, -0.082348, 0.196999, 0.976935), "pos": Vector3(0.000000, 0.016616, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.T.R": {"rot": Quaternion(-0.251243, 0.803969, -0.481017, 0.243174), "pos": Vector3(-0.102606, 0.824506, 0.685123), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.T.R.001": {"rot": Quaternion(-0.002952, 0.082348, -0.196999, 0.976935), "pos": Vector3(-0.000000, 0.016616, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose": {"rot": Quaternion(-0.617226, 0.119603, 0.771095, 0.100690), "pos": Vector3(-0.062184, -0.991906, -0.077029), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.001": {"rot": Quaternion(-0.148094, 0.000000, -0.000000, 0.988973), "pos": Vector3(0.000000, 0.021988, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.002": {"rot": Quaternion(-0.124868, 0.095610, -0.618033, 0.770261), "pos": Vector3(0.069370, -0.234430, -1.013975), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.003": {"rot": Quaternion(0.262795, 0.000000, -0.000000, 0.964852), "pos": Vector3(0.000000, 0.015604, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.004": {"rot": Quaternion(-0.596893, 0.227012, 0.746564, 0.186617), "pos": Vector3(-0.095381, -1.044491, -0.070033), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.L": {"rot": Quaternion(-0.023361, -0.176837, 0.035902, 0.983308), "pos": Vector3(0.000000, 0.045921, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.L.001": {"rot": Quaternion(0.053552, -0.223934, 0.600464, 0.765786), "pos": Vector3(0.102426, -0.243999, -1.007428), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.R": {"rot": Quaternion(-0.023361, 0.176837, -0.035902, 0.983308), "pos": Vector3(0.000000, 0.045921, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.R.001": {"rot": Quaternion(-0.234452, 0.008898, 0.877780, 0.417678), "pos": Vector3(0.095202, -0.211628, -1.007662), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.01.L": {"rot": Quaternion(-0.000000, -0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.01.R": {"rot": Quaternion(-0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.02.L": {"rot": Quaternion(0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.02.R": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.03.L": {"rot": Quaternion(0.000000, -0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.03.R": {"rot": Quaternion(-0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.04.L": {"rot": Quaternion(0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.04.R": {"rot": Quaternion(-0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-pelvis.L": {"rot": Quaternion(0.601836, 0.487162, 0.488333, 0.402489), "pos": Vector3(0.224569, -0.251112, -0.661467), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-pelvis.R": {"rot": Quaternion(0.292608, 0.864216, 0.074260, 0.402489), "pos": Vector3(-0.189791, -0.236451, -0.677568), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shin.L": {"rot": Quaternion(0.721241, -0.007341, 0.118109, 0.682501), "pos": Vector3(0.000000, 0.198955, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shin.L.001": {"rot": Quaternion(0.000000, -0.001799, -0.000000, 0.999998), "pos": Vector3(0.000000, 0.268929, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shin.R": {"rot": Quaternion(0.740055, 0.004285, -0.093583, 0.665990), "pos": Vector3(-0.000000, 0.198956, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shin.R.001": {"rot": Quaternion(-0.000000, 0.001807, 0.000000, 0.999998), "pos": Vector3(0.000000, 0.268929, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shoulder.L": {"rot": Quaternion(-0.074156, 0.078558, 0.772413, 0.625866), "pos": Vector3(-0.045151, -0.359967, -0.842730), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shoulder.R": {"rot": Quaternion(0.074156, -0.078558, 0.772413, 0.625866), "pos": Vector3(0.003385, 0.308566, -0.843948), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine": {"rot": Quaternion(0.902278, -0.000000, -0.000000, 0.431156), "pos": Vector3(-0.000000, 0.056545, 0.924846), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine.001": {"rot": Quaternion(0.126434, 0.011290, 0.006955, 0.991886), "pos": Vector3(-0.000000, 0.161688, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine.002": {"rot": Quaternion(0.211500, 0.011345, 0.015685, 0.977186), "pos": Vector3(0.000000, 0.146198, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine.003": {"rot": Quaternion(0.179269, 0.009023, 0.015842, 0.983631), "pos": Vector3(-0.000000, 0.133355, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine.004": {"rot": Quaternion(0.488791, 0.013050, 0.010971, 0.872234), "pos": Vector3(-0.000000, 0.109956, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine.005": {"rot": Quaternion(-0.029295, 0.000000, 0.000000, 0.999571), "pos": Vector3(-0.000000, 0.083561, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine.006": {"rot": Quaternion(-0.072979, 0.000000, 0.000000, 0.997333), "pos": Vector3(-0.000000, 0.090111, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-teeth.B": {"rot": Quaternion(0.222140, 0.271891, 0.731415, 0.584603), "pos": Vector3(-0.126348, 0.215832, -0.994728), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-teeth.T": {"rot": Quaternion(0.222140, 0.271892, 0.731415, 0.584603), "pos": Vector3(-0.106655, 0.225329, -1.004240), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-temple.L": {"rot": Quaternion(-0.552054, 0.363065, 0.727039, 0.186641), "pos": Vector3(-0.135314, -0.896475, -0.176787), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-temple.R": {"rot": Quaternion(-0.586563, 0.257008, 0.698551, 0.319246), "pos": Vector3(-0.085651, -0.898217, 0.045765), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thigh.L": {"rot": Quaternion(0.822647, 0.314730, -0.147090, 0.450068), "pos": Vector3(0.079649, 0.075817, 0.019652), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thigh.L.001": {"rot": Quaternion(-0.000000, 0.000561, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.198956, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thigh.R": {"rot": Quaternion(0.769026, -0.422609, 0.203341, 0.434343), "pos": Vector3(-0.079649, 0.075817, 0.019652), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thigh.R.001": {"rot": Quaternion(-0.000000, -0.000560, 0.000000, 1.000000), "pos": Vector3(-0.000000, 0.198956, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.01.L": {"rot": Quaternion(-0.064445, 0.708184, 0.170903, 0.681993), "pos": Vector3(0.000930, -0.001006, 0.013027), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.01.R": {"rot": Quaternion(-0.064445, -0.708184, -0.170903, 0.681993), "pos": Vector3(-0.000930, -0.001006, 0.013027), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.195796, 0.007834, -0.028816, 0.980190), "pos": Vector3(0.000000, 0.081411, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.195796, -0.007834, 0.028816, 0.980190), "pos": Vector3(0.000000, 0.081412, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.03.L": {"rot": Quaternion(0.057633, -0.019001, -0.019288, 0.997971), "pos": Vector3(-0.000000, 0.029504, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.03.R": {"rot": Quaternion(0.057633, 0.019001, 0.019288, 0.997971), "pos": Vector3(-0.000000, 0.029504, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-toe.L": {"rot": Quaternion(0.000002, 0.982578, -0.185851, 0.000050), "pos": Vector3(0.000000, 0.103644, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-toe.R": {"rot": Quaternion(-0.000022, 0.982578, -0.185850, 0.000055), "pos": Vector3(-0.000000, 0.103644, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-tongue": {"rot": Quaternion(0.625221, -0.447667, 0.639130, 0.014327), "pos": Vector3(-0.131905, 0.821825, 0.675476), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-tongue.001": {"rot": Quaternion(-0.185166, 0.000000, 0.000000, 0.982707), "pos": Vector3(-0.000000, 0.019861, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-tongue.002": {"rot": Quaternion(-0.360012, 0.000000, -0.000000, 0.932948), "pos": Vector3(-0.000000, 0.026375, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-upper_arm.L": {"rot": Quaternion(-0.159940, 0.355025, 0.877066, -0.281304), "pos": Vector3(0.132790, 0.213997, -0.022851), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(0.000000, 0.000831, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.132381, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-upper_arm.R": {"rot": Quaternion(0.172780, 0.228336, 0.884117, 0.369253), "pos": Vector3(-0.132790, 0.213997, -0.022851), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(-0.000000, -0.000831, 0.000000, 1.000000), "pos": Vector3(-0.000000, 0.132381, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.L.002": {"rot": Quaternion(0.141074, 0.035072, 0.122047, 0.981821), "pos": Vector3(-0.000000, 0.050634, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.L.004": {"rot": Quaternion(-0.253543, -0.199984, 0.856042, 0.403626), "pos": Vector3(0.368520, -0.020735, -0.865507), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.R.002": {"rot": Quaternion(0.141074, -0.035072, -0.122047, 0.981821), "pos": Vector3(-0.000000, 0.050634, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.R.004": {"rot": Quaternion(-0.120155, -0.292095, 0.565250, 0.762060), "pos": Vector3(0.163425, 0.134841, -0.865864), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"butt.l": {"rot": Quaternion(-0.112234, -0.710430, -0.175163, 0.672318), "pos": Vector3(-0.166002, 0.694333, 0.258170), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"butt.r": {"rot": Quaternion(-0.027851, -0.715214, -0.269859, 0.644103), "pos": Vector3(0.032224, 0.728701, 0.094774), "scale": Vector3(1.000000, 1.000000, 1.000000)},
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
## CORRECAO MURCHO (Lucas 2026-12-16, sobre ecbb8fc): a escala do track
## acima encolhia a peca no ciclo (1,037 -> 0,614 na fase 0,5; haste
## entre ossos 159 -> 94 mm, diametro junto, escala uniforme do
## DEF-Bone) — lia murcha/encolhendo no fundo do quique, mesmo com a
## dobra rigida em 2,1 graus. Peca nao diminui (decisao do dono): a
## escala fica CONSTANTE no valor da fase de referencia t=0 (o aim do
## palco foi resolvido nela) e quem varia e a profundidade dentro do
## canal adaptado de 253 mm (ecbb8fc) — ela desce, entra mais fundo.
const TRACK_S_FIXED := 1.0373
const TRACK_RX := {"c": 0.0079, "amp": 0.0464, "peak": 0.4993, "amp2": 0.0074, "peak2": 0.9801}
const TRACK_RY := {"c": 0.0406, "amp": 0.0242, "peak": 0.4959, "amp2": 0.0041, "peak2": 0.9957}
const TRACK_RZ := {"c": 0.3282, "amp": 0.1930, "peak": 0.9957, "amp2": 0.0250, "peak2": 0.2414}


## Acompanhamento da peca no tempo t: {"scale": float, "rot": Vector3
## (vetor de rotacao em radianos, quadro mundo), "pos": Vector3 (m)}.
func penis_track(t: float) -> Dictionary:
	var phase: float = cycle_phase(t)
	var s: float = TRACK_S_FIXED
	var rot := Vector3(
		TRACK_RX["c"] + _chan(phase, TRACK_RX["amp"], TRACK_RX["peak"]) + _chan2(phase, TRACK_RX["amp2"], TRACK_RX["peak2"]),
		TRACK_RY["c"] + _chan(phase, TRACK_RY["amp"], TRACK_RY["peak"]) + _chan2(phase, TRACK_RY["amp2"], TRACK_RY["peak2"]),
		TRACK_RZ["c"] + _chan(phase, TRACK_RZ["amp"], TRACK_RZ["peak"]) + _chan2(phase, TRACK_RZ["amp2"], TRACK_RZ["peak2"])
	)
	return {"scale": s, "rot": rot, "pos": Vector3(-0.02, -0.03, 0.0)}

func penis_base_pose() -> Dictionary:
	return PENIS_BASE_POSE


## Ancora (frente 4): desloca masculino+peca juntos p/
## selar o engajamento medido (ver RELATORIO).
func male_shift() -> Vector3:
	return Vector3(0.0205, 0.045, 0.0)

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
