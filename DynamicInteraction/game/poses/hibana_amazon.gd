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
## "assumido" = sem pico medido para o eixo; usa o pico do canal principal
## do mesmo osso (rotX para os peitos, locZ para as nadegas e para o quadril).
const CHANNELS := [
	{
		"bone": "DEF-spine", "label": "hips",
		"amp_rot": Vector3(0.27323, 0.14896, 0.01597),
		"peak_rot": Vector3(0.6, 0.6, 0.6),
		"amp_pos": Vector3(0.0785, 0.0555, 0.0151),
		"peak_pos": Vector3(0.5, 0.5, 0.5),
	},
	{
		"bone": "DEF-breast.L", "label": "breast_l",
		"amp_rot": Vector3(0.24958, 0.02199, 0.02409),
		"peak_rot": Vector3(0.1, 0.1, 0.1),
		"amp_pos": Vector3(0.1047, 0.0296, 0.009),
		"peak_pos": Vector3(0.1, 0.6, 0.1),
	},
	{
		"bone": "DEF-breast.R", "label": "breast_r",
		"amp_rot": Vector3(0.2508, 0.00192, 0.03002),
		"peak_rot": Vector3(0.1, 0.1, 0.1),
		"amp_pos": Vector3(0.09985, 0.03165, 0.0085),
		"peak_pos": Vector3(0.1, 0.6, 0.1),
	},
	{
		"bone": "DEF-ass.L", "label": "ass_l",
		"amp_rot": Vector3.ZERO,
		"peak_rot": Vector3.ZERO,
		"amp_pos": Vector3(0.0779, 0.06515, 0.0141),
		"peak_pos": Vector3(0.55, 0.55, 0.55),
	},
	{
		"bone": "DEF-ass.R", "label": "ass_r",
		"amp_rot": Vector3.ZERO,
		"peak_rot": Vector3.ZERO,
		"amp_pos": Vector3(0.06895, 0.1175, 0.01735),
		"peak_pos": Vector3(0.55, 0.55, 0.55),
	},
]

## Fase do ciclo de balanco (0-1) para o tempo t em segundos.
func cycle_phase(t: float) -> float:
	return fposmod(t * CYCLE_HZ, 1.0)

func _chan(phase: float, amp: float, peak: float) -> float:
	return amp * cos(TAU * (phase - peak))

## Amostra do movimento no tempo t (segundos): {nome do osso: {"rot": Vector3
## (radianos), "pos": Vector3 (metros)}}. Offsets em torno da pose base da
## amazona, no espaco do esqueleto. O integrador aplica com
## Skeleton3D.set_bone_pose_rotation/position (ou soma ao pose do Active Body).
func sample(t: float) -> Dictionary:
	var phase: float = cycle_phase(t)
	var out: Dictionary = {}
	for ch in CHANNELS:
		var rot := Vector3(
			_chan(phase, ch["amp_rot"].x, ch["peak_rot"].x),
			_chan(phase, ch["amp_rot"].y, ch["peak_rot"].y),
			_chan(phase, ch["amp_rot"].z, ch["peak_rot"].z)
		)
		var pos := Vector3(
			_chan(phase, ch["amp_pos"].x, ch["peak_pos"].x),
			_chan(phase, ch["amp_pos"].y, ch["peak_pos"].y),
			_chan(phase, ch["amp_pos"].z, ch["peak_pos"].z)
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

## Especificacao completa da pose para o Menu V2 consumir.
## Postura base medida no Blender (media nos frames de foco, frames 680-699 (1 ciclo, 1,2 Hz)),
## relativa ao osso "root" (remove o posicionamento da personagem na cena),
## em espaco do esqueleto Godot (rot como Quaternion, pos como Vector3).
## O palco aplica antes do movimento; o movimento (sample/mandibula/quadril)
## soma POR CIMA desta postura (nao por cima da T-pose).
const BASE_POSE := {
	"DEF-ass.L": {"rot": Quaternion(0.859630, -0.184175, -0.302764, -0.368035), "pos": Vector3(0.236729, 0.459264, 0.096940)},
	"DEF-ass.R": {"rot": Quaternion(0.901884, -0.199622, 0.043678, 0.380589), "pos": Vector3(-0.100809, 0.437100, 0.112424)},
	"DEF-breast.L": {"rot": Quaternion(0.011063, -0.045380, 0.667066, -0.743533), "pos": Vector3(0.106879, 0.715247, -0.202314)},
	"DEF-breast.R": {"rot": Quaternion(0.027731, 0.013727, -0.668629, 0.742952), "pos": Vector3(-0.082617, 0.705513, -0.196537)},
	"DEF-brow.B.L": {"rot": Quaternion(0.786198, 0.385138, -0.246134, -0.415909), "pos": Vector3(-0.204831, 0.856059, -0.424807)},
	"DEF-brow.B.L.001": {"rot": Quaternion(0.858260, 0.189322, -0.322844, -0.351167), "pos": Vector3(-0.202241, 0.886571, -0.402852)},
	"DEF-brow.B.L.002": {"rot": Quaternion(0.896168, -0.054899, -0.356759, -0.258055), "pos": Vector3(-0.185991, 0.907685, -0.375154)},
	"DEF-brow.B.L.003": {"rot": Quaternion(0.891683, -0.247237, -0.336772, -0.174241), "pos": Vector3(-0.171267, 0.909526, -0.358827)},
	"DEF-brow.B.L.004": {"rot": Quaternion(0.892772, -0.437446, -0.042746, 0.098849), "pos": Vector3(-0.153858, 0.901293, -0.342265)},
	"DEF-brow.B.R": {"rot": Quaternion(0.590584, -0.006616, 0.744127, 0.312157), "pos": Vector3(0.003326, 0.932805, -0.273353)},
	"DEF-brow.B.R.001": {"rot": Quaternion(0.584578, -0.144023, 0.787626, 0.131041), "pos": Vector3(-0.029957, 0.950091, -0.277498)},
	"DEF-brow.B.R.002": {"rot": Quaternion(0.568011, -0.290627, 0.764787, -0.089444), "pos": Vector3(-0.066778, 0.951638, -0.288416)},
	"DEF-brow.B.R.003": {"rot": Quaternion(0.551605, -0.386719, 0.691304, -0.261301), "pos": Vector3(-0.084767, 0.941418, -0.295890)},
	"DEF-brow.B.R.004": {"rot": Quaternion(0.639114, -0.295624, 0.409257, -0.580214), "pos": Vector3(-0.098983, 0.921525, -0.302338)},
	"DEF-brow.T.L": {"rot": Quaternion(0.042110, 0.043532, 0.870997, 0.487540), "pos": Vector3(-0.196415, 0.814300, -0.421674)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.083438, 0.041115, 0.261030, 0.960839), "pos": Vector3(-0.198779, 0.878503, -0.461153)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.005232, 0.303865, 0.055432, 0.951087), "pos": Vector3(-0.195164, 0.926931, -0.378898)},
	"DEF-brow.T.L.003": {"rot": Quaternion(0.121053, -0.283766, 0.328496, -0.892700), "pos": Vector3(-0.165646, 0.932369, -0.337517)},
	"DEF-brow.T.R": {"rot": Quaternion(0.382065, 0.559261, -0.638557, -0.365375), "pos": Vector3(0.017641, 0.893221, -0.265928)},
	"DEF-brow.T.R.001": {"rot": Quaternion(0.065625, -0.647754, 0.143428, 0.745344), "pos": Vector3(0.023586, 0.960488, -0.299361)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.239081, -0.786532, -0.047642, 0.567396), "pos": Vector3(-0.070306, 0.972966, -0.288052)},
	"DEF-brow.T.R.003": {"rot": Quaternion(0.536095, -0.627372, -0.268240, 0.497045), "pos": Vector3(-0.114663, 0.951166, -0.300421)},
	"DEF-cheek.B.L": {"rot": Quaternion(0.141842, -0.045416, 0.978005, -0.146028), "pos": Vector3(-0.159257, 0.774412, -0.271738)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.059128, 0.046635, 0.843293, 0.532152), "pos": Vector3(-0.192150, 0.737746, -0.385228)},
	"DEF-cheek.B.R": {"rot": Quaternion(0.702280, 0.164739, -0.691003, 0.046670), "pos": Vector3(-0.102184, 0.795454, -0.230212)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.366794, 0.578776, -0.606623, -0.403100), "pos": Vector3(0.019486, 0.815775, -0.231242)},
	"DEF-cheek.T.L": {"rot": Quaternion(0.716922, -0.119128, -0.080809, 0.682129), "pos": Vector3(-0.196415, 0.814300, -0.421674)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.640713, 0.511402, 0.042365, 0.571104), "pos": Vector3(-0.200011, 0.791636, -0.344219)},
	"DEF-cheek.T.R": {"rot": Quaternion(0.313222, 0.268193, 0.431619, -0.802290), "pos": Vector3(0.017641, 0.893221, -0.265928)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.355504, 0.729757, 0.475175, -0.339528), "pos": Vector3(-0.038716, 0.851105, -0.226861)},
	"DEF-chin": {"rot": Quaternion(0.008056, 0.335499, -0.449728, -0.827720), "pos": Vector3(-0.113561, 0.709170, -0.235585)},
	"DEF-chin.001": {"rot": Quaternion(0.185166, 0.279889, -0.820920, -0.462024), "pos": Vector3(-0.127204, 0.727901, -0.226369)},
	"DEF-chin.L": {"rot": Quaternion(0.354040, 0.043801, 0.465153, 0.810166), "pos": Vector3(-0.133797, 0.696514, -0.327666)},
	"DEF-chin.R": {"rot": Quaternion(0.302332, 0.623935, -0.148546, -0.705149), "pos": Vector3(-0.023822, 0.737061, -0.247649)},
	"DEF-ear.L": {"rot": Quaternion(0.062905, 0.239809, -0.833141, -0.494380), "pos": Vector3(-0.151700, 0.739788, -0.463398)},
	"DEF-ear.L.001": {"rot": Quaternion(0.005699, 0.280276, -0.957869, -0.062444), "pos": Vector3(-0.158898, 0.781867, -0.488737)},
	"DEF-ear.L.002": {"rot": Quaternion(0.080938, -0.202179, 0.715162, -0.664165), "pos": Vector3(-0.159762, 0.785926, -0.521446)},
	"DEF-ear.L.003": {"rot": Quaternion(0.098586, -0.083880, 0.215612, -0.967862), "pos": Vector3(-0.152866, 0.741268, -0.526117)},
	"DEF-ear.L.004": {"rot": Quaternion(0.098344, 0.084934, -0.245016, -0.960772), "pos": Vector3(-0.148111, 0.724268, -0.491037)},
	"DEF-ear.R": {"rot": Quaternion(0.277553, 0.333604, -0.748596, -0.501276), "pos": Vector3(0.078246, 0.824568, -0.296091)},
	"DEF-ear.R.001": {"rot": Quaternion(0.516513, 0.094269, -0.826157, -0.204431), "pos": Vector3(0.082823, 0.870989, -0.312861)},
	"DEF-ear.R.002": {"rot": Quaternion(0.656655, -0.324051, -0.566848, 0.377463), "pos": Vector3(0.109579, 0.885231, -0.325475)},
	"DEF-ear.R.003": {"rot": Quaternion(0.476853, -0.547360, -0.135769, 0.674221), "pos": Vector3(0.132280, 0.846400, -0.318646)},
	"DEF-ear.R.004": {"rot": Quaternion(0.215451, -0.545440, 0.269657, 0.763781), "pos": Vector3(0.108484, 0.818873, -0.304339)},
	"DEF-eye.L": {"rot": Quaternion(0.905271, 0.232003, 0.337430, -0.113136), "pos": Vector3(-0.138257, 0.844304, -0.384401)},
	"DEF-eye.R": {"rot": Quaternion(0.924867, 0.212637, 0.312470, -0.042052), "pos": Vector3(-0.044098, 0.881796, -0.310013)},
	"DEF-eye_iris.L": {"rot": Quaternion(0.905271, 0.232003, 0.337430, -0.113136), "pos": Vector3(-0.163963, 0.857616, -0.358430)},
	"DEF-eye_iris.R": {"rot": Quaternion(0.924867, 0.212637, 0.312470, -0.042052), "pos": Vector3(-0.065558, 0.894815, -0.284389)},
	"DEF-eye_master.L": {"rot": Quaternion(0.913236, 0.232424, 0.316485, -0.108705), "pos": Vector3(-0.138257, 0.844304, -0.384401)},
	"DEF-eye_master.R": {"rot": Quaternion(0.917352, 0.208487, 0.335632, -0.048475), "pos": Vector3(-0.044098, 0.881796, -0.310013)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.205119, -0.970293, -0.123242, -0.035619), "pos": Vector3(0.106657, 0.350693, -0.403830)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.356878, 0.328726, 0.442027, -0.754447), "pos": Vector3(-0.350576, 0.615729, 0.042775)},
	"DEF-f_index.02.L": {"rot": Quaternion(0.310257, -0.940553, -0.122739, -0.063522), "pos": Vector3(0.112968, 0.330178, -0.451962)},
	"DEF-f_index.02.R": {"rot": Quaternion(0.302678, 0.372655, 0.594612, -0.644943), "pos": Vector3(-0.393260, 0.593007, 0.063383)},
	"DEF-f_index.03.L": {"rot": Quaternion(0.520019, -0.843010, -0.111480, -0.080541), "pos": Vector3(0.118678, 0.313609, -0.475279)},
	"DEF-f_index.03.R": {"rot": Quaternion(0.168550, 0.458449, 0.760515, -0.427823), "pos": Vector3(-0.417756, 0.577255, 0.063845)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.191635, -0.979653, -0.059180, -0.007376), "pos": Vector3(0.132217, 0.352164, -0.406508)},
	"DEF-f_middle.01.R": {"rot": Quaternion(0.421788, 0.325002, 0.432007, -0.727900), "pos": Vector3(-0.341864, 0.592112, 0.044376)},
	"DEF-f_middle.02.L": {"rot": Quaternion(0.314467, -0.944472, -0.087647, -0.037434), "pos": Vector3(0.134550, 0.328661, -0.464633)},
	"DEF-f_middle.02.R": {"rot": Quaternion(0.337435, 0.387530, 0.590115, -0.622674), "pos": Vector3(-0.394302, 0.569894, 0.070304)},
	"DEF-f_middle.03.L": {"rot": Quaternion(0.515280, -0.853827, -0.049915, -0.054543), "pos": Vector3(0.137864, 0.313203, -0.485668)},
	"DEF-f_middle.03.R": {"rot": Quaternion(0.226413, 0.464365, 0.756311, -0.401367), "pos": Vector3(-0.417451, 0.557464, 0.070409)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(0.189494, -0.979796, -0.062880, 0.011749), "pos": Vector3(0.169862, 0.356161, -0.400339)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(0.425150, 0.339288, 0.418796, -0.727146), "pos": Vector3(-0.323878, 0.559196, 0.041937)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(0.308217, -0.949754, -0.025462, 0.048187), "pos": Vector3(0.169901, 0.338850, -0.443427)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(0.411217, 0.437026, 0.549561, -0.581284), "pos": Vector3(-0.363239, 0.544328, 0.061288)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(0.504778, -0.861642, 0.000596, 0.052652), "pos": Vector3(0.168339, 0.326734, -0.460024)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(0.293553, 0.536572, 0.698810, -0.370920), "pos": Vector3(-0.382989, 0.538564, 0.061591)},
	"DEF-f_ring.01.L": {"rot": Quaternion(0.182366, -0.980788, -0.068067, 0.012810), "pos": Vector3(0.153022, 0.354457, -0.404701)},
	"DEF-f_ring.01.R": {"rot": Quaternion(0.423290, 0.337869, 0.412119, -0.732685), "pos": Vector3(-0.332607, 0.573627, 0.044099)},
	"DEF-f_ring.02.L": {"rot": Quaternion(0.298778, -0.951881, -0.067314, 0.011145), "pos": Vector3(0.153006, 0.331779, -0.463571)},
	"DEF-f_ring.02.R": {"rot": Quaternion(0.372900, 0.414038, 0.557696, -0.615218), "pos": Vector3(-0.385735, 0.553596, 0.071205)},
	"DEF-f_ring.03.L": {"rot": Quaternion(0.503897, -0.863743, -0.003746, -0.004553), "pos": Vector3(0.153481, 0.317584, -0.484010)},
	"DEF-f_ring.03.R": {"rot": Quaternion(0.278721, 0.488234, 0.732844, -0.383252), "pos": Vector3(-0.408732, 0.544212, 0.072093)},
	"DEF-foot.L": {"rot": Quaternion(0.754868, -0.461091, -0.212028, -0.415468), "pos": Vector3(0.328029, 0.150162, 0.440274)},
	"DEF-foot.R": {"rot": Quaternion(0.695643, -0.542834, 0.233096, 0.408752), "pos": Vector3(-0.164277, 0.109333, 0.457035)},
	"DEF-forearm.L": {"rot": Quaternion(0.260516, -0.122755, 0.877128, -0.384329), "pos": Vector3(0.194903, 0.516778, -0.193569)},
	"DEF-forearm.L.001": {"rot": Quaternion(0.369678, -0.399224, 0.790803, -0.280336), "pos": Vector3(0.158083, 0.443227, -0.250063)},
	"DEF-forearm.R": {"rot": Quaternion(0.482334, 0.296957, 0.576735, -0.588682), "pos": Vector3(-0.103646, 0.698426, -0.049862)},
	"DEF-forearm.R.001": {"rot": Quaternion(0.634065, 0.116087, 0.637826, -0.421501), "pos": Vector3(-0.179391, 0.666015, -0.036352)},
	"DEF-forehead.L": {"rot": Quaternion(0.359561, -0.230146, 0.420436, -0.800614), "pos": Vector3(-0.168891, 0.973159, -0.363972)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.288241, -0.152725, 0.370457, -0.869686), "pos": Vector3(-0.197233, 0.955518, -0.405531)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.019499, 0.049955, -0.504143, 0.861954), "pos": Vector3(-0.203041, 0.913318, -0.480828)},
	"DEF-forehead.R": {"rot": Quaternion(0.746048, -0.507500, -0.189810, 0.387077), "pos": Vector3(-0.109340, 0.995115, -0.320643)},
	"DEF-forehead.R.001": {"rot": Quaternion(0.682595, -0.500796, -0.168887, 0.504722), "pos": Vector3(-0.059590, 1.006266, -0.305382)},
	"DEF-forehead.R.002": {"rot": Quaternion(0.517160, -0.378266, -0.415965, 0.645316), "pos": Vector3(0.025910, 0.997731, -0.314245)},
	"DEF-hand.L": {"rot": Quaternion(0.054578, -0.763021, 0.633623, -0.115509), "pos": Vector3(0.121263, 0.369677, -0.306557)},
	"DEF-hand.R": {"rot": Quaternion(0.843133, -0.087336, 0.457539, -0.268620), "pos": Vector3(-0.255135, 0.633605, -0.022841)},
	"DEF-jaw": {"rot": Quaternion(0.099471, -0.320515, 0.161950, 0.927980), "pos": Vector3(-0.069908, 0.692584, -0.287477)},
	"DEF-jaw.L": {"rot": Quaternion(0.363201, -0.035187, -0.437432, 0.821888), "pos": Vector3(-0.159729, 0.770979, -0.467688)},
	"DEF-jaw.L.001": {"rot": Quaternion(0.400656, -0.009739, -0.105713, 0.910058), "pos": Vector3(-0.140433, 0.715817, -0.421898)},
	"DEF-jaw.R": {"rot": Quaternion(0.201787, -0.309000, -0.533105, 0.761315), "pos": Vector3(0.069601, 0.855531, -0.300828)},
	"DEF-jaw.R.001": {"rot": Quaternion(0.011560, -0.474003, -0.304518, 0.826109), "pos": Vector3(0.050684, 0.786282, -0.282842)},
	"DEF-jaw_master": {"rot": Quaternion(0.225843, -0.251926, -0.240654, 0.909733), "pos": Vector3(-0.045064, 0.813255, -0.384258)},
	"DEF-lid.B.L": {"rot": Quaternion(0.124379, 0.428414, 0.635219, -0.630466), "pos": Vector3(-0.149407, 0.860143, -0.339360)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.147884, 0.528110, 0.669951, -0.500396), "pos": Vector3(-0.156886, 0.852737, -0.341222)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.101955, 0.634998, 0.727644, -0.238573), "pos": Vector3(-0.167099, 0.845553, -0.347629)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.318743, 0.690397, 0.649426, -0.000929), "pos": Vector3(-0.174408, 0.842073, -0.361620)},
	"DEF-lid.B.R": {"rot": Quaternion(0.636127, 0.161611, -0.297521, 0.693329), "pos": Vector3(-0.084697, 0.885003, -0.290545)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.635741, 0.321601, -0.283116, 0.642069), "pos": Vector3(-0.078732, 0.882954, -0.282893)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.556419, 0.567837, -0.323490, 0.513141), "pos": Vector3(-0.068719, 0.883543, -0.274642)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.612497, 0.721720, -0.124720, 0.297341), "pos": Vector3(-0.054739, 0.888027, -0.272426)},
	"DEF-lid.T.L": {"rot": Quaternion(0.551423, 0.568632, 0.390236, 0.469368), "pos": Vector3(-0.179904, 0.847877, -0.372180)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.550321, 0.420858, 0.113835, 0.712087), "pos": Vector3(-0.178593, 0.860348, -0.371590)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.457848, 0.353979, -0.106719, 0.808508), "pos": Vector3(-0.169901, 0.871734, -0.360249)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.298519, 0.180894, -0.441415, 0.826630), "pos": Vector3(-0.161564, 0.873589, -0.351198)},
	"DEF-lid.T.R": {"rot": Quaternion(0.511505, 0.817422, 0.171463, -0.201951), "pos": Vector3(-0.047721, 0.897873, -0.273288)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.285426, 0.759954, 0.342233, -0.473158), "pos": Vector3(-0.053620, 0.906755, -0.277899)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.061544, 0.698401, 0.441882, -0.559632), "pos": Vector3(-0.069018, 0.908579, -0.284517)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.255257, -0.477986, -0.561987, 0.624935), "pos": Vector3(-0.078576, 0.903887, -0.288752)},
	"DEF-lip.B.L": {"rot": Quaternion(0.307681, 0.034770, 0.945195, -0.103581), "pos": Vector3(-0.140490, 0.778519, -0.234129)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.151692, 0.016054, 0.988149, -0.017118), "pos": Vector3(-0.152422, 0.775036, -0.250126)},
	"DEF-lip.B.R": {"rot": Quaternion(0.800062, 0.241283, -0.549146, 0.011068), "pos": Vector3(-0.140490, 0.778519, -0.234129)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.678436, 0.287820, -0.675592, -0.021457), "pos": Vector3(-0.122617, 0.786025, -0.228439)},
	"DEF-lip.T.L": {"rot": Quaternion(0.242027, 0.046013, 0.926013, -0.286018), "pos": Vector3(-0.146430, 0.799291, -0.236638)},
	"DEF-lip.T.L.001": {"rot": Quaternion(0.032844, 0.065050, 0.948624, -0.307900), "pos": Vector3(-0.156733, 0.788361, -0.252225)},
	"DEF-lip.T.R": {"rot": Quaternion(0.791023, 0.141814, -0.567983, 0.177672), "pos": Vector3(-0.146430, 0.799291, -0.236638)},
	"DEF-lip.T.R.001": {"rot": Quaternion(0.647992, 0.150772, -0.697705, 0.265674), "pos": Vector3(-0.125901, 0.799729, -0.229791)},
	"DEF-nose": {"rot": Quaternion(0.246304, -0.227945, -0.323351, 0.884771), "pos": Vector3(-0.137111, 0.888614, -0.295712)},
	"DEF-nose.001": {"rot": Quaternion(0.211008, -0.260960, -0.192914, 0.922041), "pos": Vector3(-0.144602, 0.867530, -0.274439)},
	"DEF-nose.002": {"rot": Quaternion(0.322571, -0.092593, -0.687169, 0.644339), "pos": Vector3(-0.161056, 0.848308, -0.241714)},
	"DEF-nose.003": {"rot": Quaternion(0.335533, -0.006370, -0.829970, 0.445564), "pos": Vector3(-0.154103, 0.827971, -0.240833)},
	"DEF-nose.004": {"rot": Quaternion(0.273523, -0.194447, -0.434235, 0.835952), "pos": Vector3(-0.144887, 0.815491, -0.247148)},
	"DEF-nose.L": {"rot": Quaternion(0.896450, -0.437335, 0.042612, -0.057437), "pos": Vector3(-0.154447, 0.851803, -0.303581)},
	"DEF-nose.L.001": {"rot": Quaternion(0.893465, 0.445611, 0.045276, -0.033188), "pos": Vector3(-0.155798, 0.809859, -0.270760)},
	"DEF-nose.R": {"rot": Quaternion(0.735067, -0.358851, 0.345229, -0.460129), "pos": Vector3(-0.110243, 0.868101, -0.271418)},
	"DEF-nose.R.001": {"rot": Quaternion(0.727259, 0.339624, 0.596154, 0.018729), "pos": Vector3(-0.119644, 0.823189, -0.244455)},
	"DEF-palm.01.L": {"rot": Quaternion(0.084462, -0.987671, -0.129093, 0.026596), "pos": Vector3(0.109561, 0.363908, -0.331287)},
	"DEF-palm.01.R": {"rot": Quaternion(0.405015, 0.308073, 0.313441, -0.801753), "pos": Vector3(-0.278691, 0.636902, -0.008743)},
	"DEF-palm.02.L": {"rot": Quaternion(0.125178, -0.981179, -0.139624, -0.046073), "pos": Vector3(0.122862, 0.369076, -0.334426)},
	"DEF-palm.02.R": {"rot": Quaternion(0.363750, 0.274757, 0.378749, -0.805446), "pos": Vector3(-0.272292, 0.625454, -0.002801)},
	"DEF-palm.03.L": {"rot": Quaternion(0.132499, -0.981471, -0.096070, -0.099646), "pos": Vector3(0.135653, 0.372346, -0.333188)},
	"DEF-palm.03.R": {"rot": Quaternion(0.380434, 0.224420, 0.421496, -0.791989), "pos": Vector3(-0.264643, 0.614958, -0.001325)},
	"DEF-palm.04.L": {"rot": Quaternion(0.145508, -0.970271, -0.152237, -0.119268), "pos": Vector3(0.148159, 0.374637, -0.329882)},
	"DEF-palm.04.R": {"rot": Quaternion(0.322662, 0.230099, 0.426823, -0.812875), "pos": Vector3(-0.256476, 0.604931, -0.002016)},
	"DEF-pelvis.L": {"rot": Quaternion(0.135311, 0.274747, -0.930757, 0.199742), "pos": Vector3(0.032996, 0.491600, 0.174764)},
	"DEF-pelvis.R": {"rot": Quaternion(0.198454, 0.226346, 0.925733, -0.228914), "pos": Vector3(0.032996, 0.491600, 0.174764)},
	"DEF-shin.L": {"rot": Quaternion(0.943390, 0.081562, 0.075577, -0.312492), "pos": Vector3(0.427752, 0.095414, -0.044969)},
	"DEF-shin.L.001": {"rot": Quaternion(0.917700, 0.086513, 0.069909, -0.381385), "pos": Vector3(0.377890, 0.122788, 0.197652)},
	"DEF-shin.R": {"rot": Quaternion(0.890011, 0.175918, -0.322532, 0.270010), "pos": Vector3(-0.392593, 0.061937, 0.208473)},
	"DEF-shin.R.001": {"rot": Quaternion(0.882471, 0.185706, -0.311403, 0.299643), "pos": Vector3(-0.278435, 0.085635, 0.332754)},
	"DEF-shoulder.L": {"rot": Quaternion(0.627169, 0.344087, -0.630331, 0.301573), "pos": Vector3(0.044231, 0.692183, -0.249911)},
	"DEF-shoulder.R": {"rot": Quaternion(0.630331, 0.301573, 0.627169, -0.344087), "pos": Vector3(-0.052635, 0.738062, -0.252937)},
	"DEF-spine": {"rot": Quaternion(0.017566, 0.998952, 0.015360, -0.039380), "pos": Vector3(0.032996, 0.491600, 0.174764)},
	"DEF-spine.001": {"rot": Quaternion(0.140499, 0.990037, 0.000774, -0.009325), "pos": Vector3(0.015938, 0.498122, -0.014339)},
	"DEF-spine.002": {"rot": Quaternion(0.424998, 0.904418, -0.013834, 0.034836), "pos": Vector3(0.014264, 0.538585, -0.119708)},
	"DEF-spine.003": {"rot": Quaternion(0.441277, 0.896917, 0.015720, -0.023802), "pos": Vector3(0.018826, 0.597165, -0.173434)},
	"DEF-spine.004": {"rot": Quaternion(0.221804, 0.974300, 0.032686, -0.021776), "pos": Vector3(0.012429, 0.683987, -0.240294)},
	"DEF-spine.005": {"rot": Quaternion(0.179996, 0.811911, -0.533948, -0.152647), "pos": Vector3(0.006484, 0.728654, -0.333869)},
	"DEF-spine.006": {"rot": Quaternion(0.168589, 0.290177, -0.792685, -0.508946), "pos": Vector3(0.000378, 0.777013, -0.428469)},
	"DEF-teeth.B": {"rot": Quaternion(0.326196, 0.078613, -0.915830, 0.220617), "pos": Vector3(-0.132476, 0.775192, -0.243510)},
	"DEF-teeth.T": {"rot": Quaternion(0.326196, 0.078613, -0.915830, 0.220617), "pos": Vector3(-0.136989, 0.806913, -0.253653)},
	"DEF-temple.L": {"rot": Quaternion(0.333315, -0.078581, -0.507906, 0.790416), "pos": Vector3(-0.176938, 0.839557, -0.505776)},
	"DEF-temple.R": {"rot": Quaternion(0.255515, -0.237346, -0.558374, 0.752727), "pos": Vector3(0.075385, 0.932588, -0.322187)},
	"DEF-thigh.L": {"rot": Quaternion(0.584739, -0.692296, -0.421055, 0.038978), "pos": Vector3(0.234388, 0.460821, 0.096733)},
	"DEF-thigh.L.001": {"rot": Quaternion(0.578113, -0.770563, -0.250681, -0.095794), "pos": Vector3(0.331070, 0.278118, 0.025882)},
	"DEF-thigh.R": {"rot": Quaternion(0.731981, -0.599408, 0.205030, 0.250751), "pos": Vector3(-0.098927, 0.439023, 0.111616)},
	"DEF-thigh.R.001": {"rot": Quaternion(0.701485, -0.617168, 0.141667, 0.327035), "pos": Vector3(-0.245760, 0.250480, 0.160045)},
	"DEF-thumb.01.L": {"rot": Quaternion(0.003090, 0.582940, 0.771072, -0.256163), "pos": Vector3(0.113588, 0.350529, -0.326565)},
	"DEF-thumb.01.R": {"rot": Quaternion(0.173568, -0.767213, 0.160878, 0.596135), "pos": Vector3(-0.284391, 0.628672, -0.046451)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.003134, 0.579891, 0.787748, -0.207774), "pos": Vector3(0.086682, 0.315827, -0.403583)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.343518, -0.607325, 0.242869, 0.673918), "pos": Vector3(-0.370447, 0.621935, -0.066609)},
	"DEF-thumb.03.L": {"rot": Quaternion(0.074392, 0.593511, 0.754011, -0.271437), "pos": Vector3(0.078783, 0.305431, -0.432925)},
	"DEF-thumb.03.R": {"rot": Quaternion(0.496007, -0.555772, 0.039041, 0.666011), "pos": Vector3(-0.421805, 0.617170, -0.059077)},
	"DEF-toe.L": {"rot": Quaternion(0.295461, 0.354008, -0.746041, 0.480421), "pos": Vector3(0.425597, 0.078024, 0.507547)},
	"DEF-toe.R": {"rot": Quaternion(0.358005, 0.305209, 0.663040, -0.582287), "pos": Vector3(-0.266351, 0.034290, 0.497169)},
	"DEF-tongue": {"rot": Quaternion(0.316012, 0.112966, -0.934010, 0.122477), "pos": Vector3(-0.122774, 0.774668, -0.256678)},
	"DEF-tongue.001": {"rot": Quaternion(0.331141, 0.054500, -0.896936, 0.287890), "pos": Vector3(-0.105962, 0.770353, -0.277734)},
	"DEF-tongue.002": {"rot": Quaternion(0.328888, -0.066763, -0.736031, 0.587906), "pos": Vector3(-0.083370, 0.752926, -0.300018)},
	"DEF-upper_arm.L": {"rot": Quaternion(0.080822, -0.169913, 0.611533, -0.768521), "pos": Vector3(0.167001, 0.680268, -0.226752)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(0.116072, -0.198048, 0.602981, -0.764014), "pos": Vector3(0.180952, 0.598523, -0.210161)},
	"DEF-upper_arm.R": {"rot": Quaternion(0.130549, -0.192440, 0.016948, -0.972438), "pos": Vector3(-0.171856, 0.713716, -0.222402)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(0.291103, -0.192637, -0.015206, -0.936973), "pos": Vector3(-0.137751, 0.706071, -0.136132)},
}

## Postura base da pose: {osso: {"rot": Quaternion, "pos": Vector3}} em
## espaco do esqueleto. O palco converte para pose local (via matriz de
## mundo -> pose local, usando a hierarquia do Godot) e aplica com
## set_bone_pose_rotation/position.
func base_pose() -> Dictionary:
	return BASE_POSE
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
