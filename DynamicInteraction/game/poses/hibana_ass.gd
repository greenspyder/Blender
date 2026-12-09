extends RefCounted
## Menu V2 pose: ass — Hibana em foco traseiro (nadegas / vaginal).
##
## Fonte: blender-models/hibana_ass.blend, acao kat.001, armature rig.002.
## Cena 50-169; frames de foco 60-100: um ciclo fundamental de 40 frames.
## Tudo keyframed (405 ossos de pose) — sem fisica, mola, driver, shape
## keys, soft body ou cloth em body.011. A replicacao no Godot e um
## movimento ciclico travado no quadril, como no ride.
##
## Ciclo: 40 frames a 24 fps = 0,6 Hz (periodo 1,667 s). O quadril (hips
## locZ) tem DOIS picos por ciclo de 40 frames — em f60, f75, f100, f115,
## f140, f155 (intervalos alternados 15/25 frames; o ciclo fundamental
## e 60->100->140). O modelo senoidal abaixo captura o pulso principal
## (pico na fase 0); o segundo pulso (fase 0,375) e um refinamento.
##
## Medido na matriz avaliada (pb.matrix), janela 60-75 (pico a pico):
## Quadril (DEF-spine): rotX 18,50 deg, locZ 155,5 mm (sobe/desce),
## locX 25,8 mm. A rotacao do quadril (rotX) chega ao pico junto com o
## locZ (f60, fase 0).
## Peitos (DEF-breast.L/R): rotX ~7 deg, locX ~18 mm, locZ ~50 mm;
## o pico de rotX cai ~9-10 frames DEPOIS do quadril (f69-70, fase
## ~0,23-0,25) — movimento secundario com atraso, menor que no ride.
## Nadegas (DEF-ass.L/R): locZ ~115-130 mm, locX ~11-15 mm; a rotacao
## medida (rotX 22,16 deg L / 13,45 deg R) e documentada aqui, mas as
## nadegas sao dirigidas so por translacao, como no ride (convenção
## uniforme das poses; a rotacao em Euler dos ossos de nadega nao e
## confiavel para dirigir).
## Pelve (DEF-pelvis.L/R): rotX 30,45 deg L / 17,14 deg R, locZ 155,5 mm
## (mesma translacao do quadril). Nao e um canal separado — a pelve segue
## o canal do quadril (DEF-spine) e o das nadegas; canal proprio
## duplicaria a translacao (a pelve e filha da espinha).
##
## Eixos: medicao do Blender em espaco de mundo, mapeada para o espaco do
## esqueleto do Godot (Blender X -> Godot X lateral; Blender Y -> Godot Z
## profundidade; Blender Z -> Godot Y altura), como no ride. O movimento
## dominante e vertical (sobe/desce) com balanco lateral.
##
## Peca: o penis novo do agente 2 (penis.001 do hibana_blow),
## res://assets/penis_hibana.glb. No source a peca esta PRESENTE mas
## ESTATICA: a acao dela (RIG-Armature.001Action) termina em f50 e a cena
## comeca em f50 — a ponta fica parada em (-0,48; -0,17; 0,13) no mundo
## durante todo o foco. Nao ha ciclo de vaivem da peca nesta pose; a
## peca e colocada na ancora vaginal e segura a posicao.
## Lineart: malha bakada do Line Art do agente 3, seguida pelo rig.
## Este arquivo nao carrega nenhum dos dois (sao verificados com
## ResourceLoader.exists); o Menu V2 os resolve na integracao.

const POSE_ID := "ass"
const POSE_NAME := "Ass (traseira)"
const PRIMARY_ZONE := "vaginal"
const CHARACTER := "hibana"

## Frames de foco no hibana_ass.blend (um ciclo fundamental de 40 frames).
const FOCUS_START := 60
const FOCUS_END := 100
const CYCLE_FRAMES := 40
const CYCLE_FPS := 24.0
const CYCLE_HZ := 0.6
const CYCLE_PERIOD := 1.0 / CYCLE_HZ

## Enquadramento da estacao traseira (mesmo da "rear" legada e do ride):
## base 6, zoom 1,00, reach 0,60, altura 0,10, chao 0,10, push 0,090,
## pull 0,50, shift 0,03, de costas. Reusado do ride — nao medido no ass.
const FRAMING := {"base": 6, "zoom": 1.0, "reach": 0.60, "height": 0.10, "floor": 0.10, "push": 0.090, "pull": 0.50, "shift": 0.03, "face": "back", "pose": "rear"}

const PENIS_PATH := "res://assets/penis_hibana.glb"
const LINEART_PATH := "res://assets/hibana_lineart.glb"
## Chave da ancora vaginal em adult_interaction.HIBANA_ANCHORS.
const ANCHOR_KIND := "vaginal"
## A peca nao tem vaivem nesta pose (estatica no source, acao ate f50).
const PIECE_THRUST := false

## Canais de movimento. Cada canal: osso do esqueleto Godot, amplitude de
## rotacao (radianos, por eixo) e de translacao (metros, por eixo), e a
## fase de pico (em ciclos, 0-1) de cada eixo, medida a partir do inicio
## do ciclo (frame 60). O valor de um eixo e amp * cos(TAU * (fase - pico)):
## maximo na fase de pico medida, minimo meio ciclo depois.
## "assumido" = sem pico medido para o eixo; usa o pico do canal principal
## do mesmo osso (rotX para os peitos, locZ para as nadegas, 0 para o quadril).
const CHANNELS := [
	{
		"bone": "DEF-spine", "label": "hips",
		"amp_rot": Vector3(0.16144, 0.01946, 0.01641),
		"peak_rot": Vector3(0.0, 0.0, 0.0),
		"amp_pos": Vector3(0.0129, 0.07775, 0.00845),
		"peak_pos": Vector3(0.0, 0.0, 0.0),
	},
	{
		"bone": "DEF-breast.L", "label": "breast_l",
		"amp_rot": Vector3(0.06039, 0.00463, 0.00497),
		"peak_rot": Vector3(0.25, 0.25, 0.25),
		"amp_pos": Vector3(0.00905, 0.0249, 0.0115),
		"peak_pos": Vector3(0.25, 0.05, 0.25),
	},
	{
		"bone": "DEF-breast.R", "label": "breast_r",
		"amp_rot": Vector3(0.06275, 0.00663, 0.00628),
		"peak_rot": Vector3(0.225, 0.225, 0.225),
		"amp_pos": Vector3(0.0091, 0.0251, 0.01135),
		"peak_pos": Vector3(0.225, 0.05, 0.225),
	},
	{
		"bone": "DEF-ass.L", "label": "ass_l",
		"amp_rot": Vector3.ZERO,
		"peak_rot": Vector3.ZERO,
		"amp_pos": Vector3(0.00735, 0.0651, 0.0041),
		"peak_pos": Vector3(0.0, 0.0, 0.0),
	},
	{
		"bone": "DEF-ass.R", "label": "ass_r",
		"amp_rot": Vector3.ZERO,
		"peak_rot": Vector3.ZERO,
		"amp_pos": Vector3(0.00555, 0.0573, 0.00355),
		"peak_pos": Vector3(0.0, 0.0, 0.0),
	},
]

## Fase do ciclo (0-1) para o tempo t em segundos.
func cycle_phase(t: float) -> float:
	return fposmod(t * CYCLE_HZ, 1.0)

func _chan(phase: float, amp: float, peak: float) -> float:
	return amp * cos(TAU * (phase - peak))

## Amostra do movimento no tempo t (segundos): {nome do osso: {"rot": Vector3
## (radianos), "pos": Vector3 (metros)}}. Offsets em torno da pose base,
## no espaco do esqueleto. O integrador aplica com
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

## A peca tem vaivem nesta pose? Nao — estatica no source.
func piece_thrust() -> bool:
	return PIECE_THRUST

## A peca nova (agente 2) ja esta no projeto?
func penis_available() -> bool:
	return ResourceLoader.exists(PENIS_PATH)

## A lineart bakada (agente 3) ja esta no projeto?
func lineart_available() -> bool:
	return ResourceLoader.exists(LINEART_PATH)

## Especificacao completa da pose para o Menu V2 consumir.
## Postura base medida no Blender (media nos frames de foco, frames 60-100 (1 ciclo, 0,6 Hz)),
## relativa ao osso "root" (remove o posicionamento da personagem na cena),
## em espaco do esqueleto Godot (rot como Quaternion, pos como Vector3).
## O palco aplica antes do movimento; o movimento (sample/mandibula/quadril)
## soma POR CIMA desta postura (nao por cima da T-pose).
const BASE_POSE := {
	"DEF-ass.L": {"rot": Quaternion(0.558764, -0.747851, -0.338847, -0.116981), "pos": Vector3(0.228107, 0.605836, 0.356366)},
	"DEF-ass.R": {"rot": Quaternion(0.694882, -0.687674, -0.074506, 0.196703), "pos": Vector3(-0.027660, 0.584991, 0.412889)},
	"DEF-breast.L": {"rot": Quaternion(0.167427, -0.277276, 0.776489, -0.540509), "pos": Vector3(-0.009118, 0.981635, 0.116998)},
	"DEF-breast.R": {"rot": Quaternion(0.139128, -0.239518, 0.789410, -0.547820), "pos": Vector3(-0.164933, 0.943379, 0.216465)},
	"DEF-brow.B.L": {"rot": Quaternion(0.660164, 0.313220, 0.087768, -0.677033), "pos": Vector3(-0.353109, 0.946948, -0.022821)},
	"DEF-brow.B.L.001": {"rot": Quaternion(0.715251, 0.143643, -0.059819, -0.681325), "pos": Vector3(-0.371688, 0.957091, 0.004318)},
	"DEF-brow.B.L.002": {"rot": Quaternion(0.735550, -0.080822, -0.196136, -0.643402), "pos": Vector3(-0.375550, 0.967151, 0.037682)},
	"DEF-brow.B.L.003": {"rot": Quaternion(0.719826, -0.268668, -0.267200, -0.581612), "pos": Vector3(-0.367669, 0.969833, 0.055961)},
	"DEF-brow.B.L.004": {"rot": Quaternion(0.751632, -0.576155, -0.130291, -0.293460), "pos": Vector3(-0.351568, 0.968080, 0.072432)},
	"DEF-brow.B.R": {"rot": Quaternion(0.569711, -0.436583, 0.660834, 0.219372), "pos": Vector3(-0.272358, 1.047233, 0.185514)},
	"DEF-brow.B.R.001": {"rot": Quaternion(0.464110, -0.556618, 0.686922, 0.053994), "pos": Vector3(-0.304854, 1.040092, 0.176750)},
	"DEF-brow.B.R.002": {"rot": Quaternion(0.339329, -0.654238, 0.657224, -0.157750), "pos": Vector3(-0.329303, 1.024584, 0.156997)},
	"DEF-brow.B.R.003": {"rot": Quaternion(0.248390, -0.692755, 0.590360, -0.331464), "pos": Vector3(-0.334114, 1.011506, 0.142534)},
	"DEF-brow.B.R.004": {"rot": Quaternion(0.257316, -0.493026, 0.446312, -0.701084), "pos": Vector3(-0.330280, 0.994517, 0.127354)},
	"DEF-brow.T.L": {"rot": Quaternion(0.138727, -0.340131, 0.700999, 0.611283), "pos": Vector3(-0.320832, 0.926130, -0.029400)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.411562, -0.173913, 0.055638, 0.892903), "pos": Vector3(-0.362739, 0.978495, -0.044107)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.413852, 0.155677, -0.038205, 0.896120), "pos": Vector3(-0.393779, 0.974689, 0.037220)},
	"DEF-brow.T.L.003": {"rot": Quaternion(0.313371, 0.311668, -0.391414, 0.807129), "pos": Vector3(-0.379333, 0.977501, 0.081361)},
	"DEF-brow.T.R": {"rot": Quaternion(0.391644, 0.694828, -0.252553, -0.547765), "pos": Vector3(-0.237793, 1.029256, 0.184840)},
	"DEF-brow.T.R.001": {"rot": Quaternion(0.182609, -0.724879, -0.260474, 0.611030), "pos": Vector3(-0.276477, 1.085625, 0.178448)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.262989, -0.797906, -0.428365, 0.332696), "pos": Vector3(-0.345342, 1.034842, 0.162185)},
	"DEF-brow.T.R.003": {"rot": Quaternion(0.560112, -0.629012, -0.523304, 0.129507), "pos": Vector3(-0.359555, 1.002064, 0.132388)},
	"DEF-cheek.B.L": {"rot": Quaternion(0.034633, 0.416568, -0.908264, -0.018092), "pos": Vector3(-0.275044, 0.861971, 0.092326)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.174006, -0.335164, 0.669539, 0.639613), "pos": Vector3(-0.269653, 0.868912, -0.020026)},
	"DEF-cheek.B.R": {"rot": Quaternion(0.753693, 0.249960, -0.499682, -0.346098), "pos": Vector3(-0.252904, 0.889467, 0.149448)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.364920, 0.707679, -0.210134, -0.567334), "pos": Vector3(-0.187553, 0.970873, 0.191792)},
	"DEF-cheek.T.L": {"rot": Quaternion(0.879503, -0.297565, -0.187998, 0.320290), "pos": Vector3(-0.320832, 0.926130, -0.029400)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.890600, 0.251452, 0.170766, 0.338293), "pos": Vector3(-0.310542, 0.878835, 0.025885)},
	"DEF-cheek.T.R": {"rot": Quaternion(-0.000952, 0.097267, 0.688210, -0.718962), "pos": Vector3(-0.237793, 1.029256, 0.184840)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.300483, 0.440624, 0.804156, -0.262475), "pos": Vector3(-0.247971, 0.956542, 0.187318)},
	"DEF-chin": {"rot": Quaternion(0.181661, -0.549599, 0.105326, 0.808608), "pos": Vector3(-0.204447, 0.835006, 0.117397)},
	"DEF-chin.001": {"rot": Quaternion(0.138341, 0.562070, -0.519115, -0.628855), "pos": Vector3(-0.225562, 0.834339, 0.125913)},
	"DEF-chin.L": {"rot": Quaternion(0.579510, -0.288638, 0.299369, 0.700881), "pos": Vector3(-0.206939, 0.854253, 0.033020)},
	"DEF-chin.R": {"rot": Quaternion(0.158744, 0.623531, 0.275935, -0.714051), "pos": Vector3(-0.164276, 0.907236, 0.143089)},
	"DEF-ear.L": {"rot": Quaternion(0.011222, 0.566210, -0.548225, -0.615410), "pos": Vector3(-0.242867, 0.925448, -0.070319)},
	"DEF-ear.L.001": {"rot": Quaternion(0.138067, 0.610429, -0.744653, -0.231963), "pos": Vector3(-0.273989, 0.956336, -0.081264)},
	"DEF-ear.L.002": {"rot": Quaternion(0.286983, 0.395521, -0.717235, 0.496768), "pos": Vector3(-0.276315, 0.971746, -0.106891)},
	"DEF-ear.L.003": {"rot": Quaternion(0.307633, 0.077882, -0.377137, 0.870094), "pos": Vector3(-0.242945, 0.951607, -0.121072)},
	"DEF-ear.L.004": {"rot": Quaternion(0.223068, -0.243048, -0.023570, 0.943723), "pos": Vector3(-0.229826, 0.929894, -0.095955)},
	"DEF-ear.R": {"rot": Quaternion(0.205736, 0.562899, -0.417612, -0.682948), "pos": Vector3(-0.153664, 1.036230, 0.159824)},
	"DEF-ear.R.001": {"rot": Quaternion(0.492819, 0.300911, -0.613083, -0.539176), "pos": Vector3(-0.180218, 1.072790, 0.160664)},
	"DEF-ear.R.002": {"rot": Quaternion(0.718834, -0.259251, -0.642683, -0.055002), "pos": Vector3(-0.171829, 1.101507, 0.162681)},
	"DEF-ear.R.003": {"rot": Quaternion(0.575649, -0.611295, -0.417964, 0.346775), "pos": Vector3(-0.132328, 1.088982, 0.164318)},
	"DEF-ear.R.004": {"rot": Quaternion(0.332973, -0.712857, -0.097964, 0.609398), "pos": Vector3(-0.130285, 1.053515, 0.160859)},
	"DEF-eye.L": {"rot": Quaternion(0.788258, -0.094506, 0.503803, -0.340441), "pos": Vector3(-0.303661, 0.961220, 0.027124)},
	"DEF-eye.R": {"rot": Quaternion(0.828159, -0.117039, 0.464163, -0.291562), "pos": Vector3(-0.265537, 1.008566, 0.125483)},
	"DEF-eye_iris.L": {"rot": Quaternion(0.788258, -0.094506, 0.503803, -0.340441), "pos": Vector3(-0.329491, 0.943608, 0.043980)},
	"DEF-eye_iris.R": {"rot": Quaternion(0.828159, -0.117039, 0.464163, -0.291562), "pos": Vector3(-0.290441, 0.992104, 0.144728)},
	"DEF-eye_master.L": {"rot": Quaternion(0.799207, -0.088547, 0.485021, -0.343777), "pos": Vector3(-0.303661, 0.961220, 0.027124)},
	"DEF-eye_master.R": {"rot": Quaternion(0.817121, -0.125596, 0.482157, -0.289937), "pos": Vector3(-0.265537, 1.008566, 0.125483)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.271157, -0.939388, 0.000215, 0.209820), "pos": Vector3(0.098693, 0.640220, 0.031661)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.395689, -0.908378, -0.133552, -0.021044), "pos": Vector3(-0.117935, 0.568978, -0.035948)},
	"DEF-f_index.02.L": {"rot": Quaternion(0.348450, -0.915991, -0.029786, 0.196611), "pos": Vector3(0.077916, 0.613380, -0.008647)},
	"DEF-f_index.02.R": {"rot": Quaternion(0.473534, -0.872646, -0.117448, -0.021448), "pos": Vector3(-0.110285, 0.531133, -0.072358)},
	"DEF-f_index.03.L": {"rot": Quaternion(0.527007, -0.823499, -0.075272, 0.196080), "pos": Vector3(0.068018, 0.594423, -0.028473)},
	"DEF-f_index.03.R": {"rot": Quaternion(0.641103, -0.758064, -0.105987, -0.055613), "pos": Vector3(-0.105913, 0.507014, -0.088530)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.266608, -0.933295, 0.063354, 0.232092), "pos": Vector3(0.121129, 0.633401, 0.021056)},
	"DEF-f_middle.01.R": {"rot": Quaternion(0.376230, -0.904779, -0.196668, -0.033894), "pos": Vector3(-0.141359, 0.558509, -0.033957)},
	"DEF-f_middle.02.L": {"rot": Quaternion(0.356053, -0.908450, 0.006710, 0.218861), "pos": Vector3(0.091828, 0.604023, -0.026008)},
	"DEF-f_middle.02.R": {"rot": Quaternion(0.471094, -0.867058, -0.157293, -0.039246), "pos": Vector3(-0.128115, 0.516341, -0.079119)},
	"DEF-f_middle.03.L": {"rot": Quaternion(0.532129, -0.818861, -0.009389, 0.214982), "pos": Vector3(0.081239, 0.587079, -0.043127)},
	"DEF-f_middle.03.R": {"rot": Quaternion(0.630792, -0.753557, -0.173307, -0.064954), "pos": Vector3(-0.122379, 0.495025, -0.093777)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(0.260127, -0.930441, 0.059959, 0.251035), "pos": Vector3(0.158085, 0.625359, 0.014719)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(0.369331, -0.907102, -0.194819, -0.052976), "pos": Vector3(-0.176160, 0.547805, -0.021903)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(0.350022, -0.886175, 0.078573, 0.293264), "pos": Vector3(0.134939, 0.604276, -0.019584)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(0.443418, -0.858439, -0.235743, -0.104345), "pos": Vector3(-0.164920, 0.517438, -0.055660)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(0.516548, -0.796120, 0.057239, 0.309990), "pos": Vector3(0.123089, 0.592438, -0.031598)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(0.593924, -0.750468, -0.247866, -0.150381), "pos": Vector3(-0.156855, 0.502659, -0.067807)},
	"DEF-f_ring.01.L": {"rot": Quaternion(0.251990, -0.932720, 0.056149, 0.251758), "pos": Vector3(0.141044, 0.628995, 0.016034)},
	"DEF-f_ring.01.R": {"rot": Quaternion(0.362582, -0.910881, -0.189679, -0.053396), "pos": Vector3(-0.160719, 0.552163, -0.028835)},
	"DEF-f_ring.02.L": {"rot": Quaternion(0.338105, -0.903246, 0.036368, 0.261743), "pos": Vector3(0.109626, 0.601120, -0.031049)},
	"DEF-f_ring.02.R": {"rot": Quaternion(0.444781, -0.872241, -0.188530, -0.076296), "pos": Vector3(-0.145779, 0.511488, -0.075316)},
	"DEF-f_ring.03.L": {"rot": Quaternion(0.523667, -0.810685, 0.046098, 0.257756), "pos": Vector3(0.097242, 0.586390, -0.046838)},
	"DEF-f_ring.03.R": {"rot": Quaternion(0.607838, -0.753156, -0.231273, -0.099008), "pos": Vector3(-0.138231, 0.492762, -0.090178)},
	"DEF-foot.L": {"rot": Quaternion(0.196966, -0.980410, -0.000015, -0.000075), "pos": Vector3(0.046666, 0.016078, -0.025644)},
	"DEF-foot.R": {"rot": Quaternion(0.349209, -0.913992, -0.199124, -0.054961), "pos": Vector3(0.230247, 0.263251, -0.280025)},
	"DEF-forearm.L": {"rot": Quaternion(0.200609, -0.254469, 0.802180, -0.501507), "pos": Vector3(0.164146, 0.852196, 0.206424)},
	"DEF-forearm.L.001": {"rot": Quaternion(0.316312, -0.441548, 0.716440, -0.437831), "pos": Vector3(0.156952, 0.754125, 0.161370)},
	"DEF-forearm.R": {"rot": Quaternion(0.082806, -0.217350, 0.963834, -0.130097), "pos": Vector3(-0.112104, 0.671163, 0.259922)},
	"DEF-forearm.R.001": {"rot": Quaternion(0.020684, 0.206623, 0.966187, -0.152842), "pos": Vector3(-0.123219, 0.640207, 0.157096)},
	"DEF-forehead.L": {"rot": Quaternion(0.062775, 0.356957, -0.498685, 0.787372), "pos": Vector3(-0.407046, 1.010349, 0.070367)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.131008, 0.246831, -0.489596, 0.825958), "pos": Vector3(-0.412859, 1.001175, 0.023023)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.396850, 0.139531, -0.615038, 0.666910), "pos": Vector3(-0.387431, 1.004481, -0.051598)},
	"DEF-forehead.R": {"rot": Quaternion(0.725926, -0.583212, -0.364094, -0.018165), "pos": Vector3(-0.383944, 1.039039, 0.129969)},
	"DEF-forehead.R.001": {"rot": Quaternion(0.711490, -0.583427, -0.374030, 0.116176), "pos": Vector3(-0.359463, 1.067488, 0.160784)},
	"DEF-forehead.R.002": {"rot": Quaternion(0.665351, -0.361377, -0.597576, 0.263854), "pos": Vector3(-0.298614, 1.114783, 0.177549)},
	"DEF-hand.L": {"rot": Quaternion(0.205984, -0.659759, 0.722689, -0.003177), "pos": Vector3(0.149757, 0.656054, 0.116316)},
	"DEF-hand.R": {"rot": Quaternion(0.150587, -0.569798, -0.771210, 0.240599), "pos": Vector3(-0.134333, 0.609251, 0.054271)},
	"DEF-jaw": {"rot": Quaternion(0.347563, -0.462882, -0.158247, 0.799936), "pos": Vector3(-0.164264, 0.871643, 0.084156)},
	"DEF-jaw.L": {"rot": Quaternion(0.666595, -0.030083, -0.543148, 0.509644), "pos": Vector3(-0.268048, 0.940813, -0.067522)},
	"DEF-jaw.L.001": {"rot": Quaternion(0.704633, -0.146308, -0.250114, 0.647711), "pos": Vector3(-0.221221, 0.900722, -0.039950)},
	"DEF-jaw.R": {"rot": Quaternion(0.450812, -0.201105, -0.733826, 0.466718), "pos": Vector3(-0.179084, 1.051298, 0.162005)},
	"DEF-jaw.R.001": {"rot": Quaternion(0.245569, -0.400213, -0.621913, 0.626697), "pos": Vector3(-0.147081, 0.992797, 0.151331)},
	"DEF-jaw_master": {"rot": Quaternion(0.510879, -0.279030, -0.478201, 0.657623), "pos": Vector3(-0.223566, 0.996056, 0.047241)},
	"DEF-lid.B.L": {"rot": Quaternion(0.094238, -0.188780, -0.875077, 0.435570), "pos": Vector3(-0.322234, 0.945457, 0.064619)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.007637, -0.247540, -0.917964, 0.309851), "pos": Vector3(-0.322229, 0.937666, 0.058730)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.064193, 0.305649, 0.949350, -0.034539), "pos": Vector3(-0.324013, 0.930333, 0.048380)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.366334, 0.314568, 0.871227, 0.088369), "pos": Vector3(-0.326116, 0.929944, 0.033818)},
	"DEF-lid.B.R": {"rot": Quaternion(0.891611, 0.050195, -0.291488, 0.342850), "pos": Vector3(-0.296837, 0.976997, 0.130142)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.905157, 0.194078, -0.207935, 0.315892), "pos": Vector3(-0.291426, 0.975920, 0.138201)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.842792, 0.460270, -0.133387, 0.245072), "pos": Vector3(-0.285036, 0.978738, 0.148939)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.825678, 0.535752, 0.153028, 0.088363), "pos": Vector3(-0.278410, 0.989190, 0.156898)},
	"DEF-lid.T.L": {"rot": Quaternion(0.749732, 0.203831, 0.517263, 0.358879), "pos": Vector3(-0.333129, 0.934570, 0.025197)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.834915, 0.148531, 0.162809, 0.504331), "pos": Vector3(-0.340343, 0.942329, 0.029576)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.795456, 0.179454, -0.089802, 0.571823), "pos": Vector3(-0.342377, 0.949202, 0.044634)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.656175, 0.178962, -0.474559, 0.558749), "pos": Vector3(-0.338435, 0.951274, 0.055054)},
	"DEF-lid.T.R": {"rot": Quaternion(0.540305, 0.584336, 0.550528, -0.252072), "pos": Vector3(-0.280312, 1.000164, 0.161464)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.207347, 0.544638, 0.717264, -0.381980), "pos": Vector3(-0.290507, 1.004220, 0.158150)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.048159, -0.508791, -0.779696, 0.361782), "pos": Vector3(-0.302401, 0.998850, 0.147773)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.416019, -0.339925, -0.787954, 0.300845), "pos": Vector3(-0.305720, 0.991903, 0.139459)},
	"DEF-lip.B.L": {"rot": Quaternion(0.150399, -0.371565, 0.916136, -0.003708), "pos": Vector3(-0.266572, 0.859460, 0.129727)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.033670, -0.380080, 0.913873, 0.138715), "pos": Vector3(-0.271602, 0.857273, 0.112115)},
	"DEF-lip.B.R": {"rot": Quaternion(0.830355, 0.249488, -0.326471, -0.376409), "pos": Vector3(-0.266572, 0.859460, 0.129727)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.731593, 0.366890, -0.428490, -0.382830), "pos": Vector3(-0.260039, 0.871632, 0.141946)},
	"DEF-lip.T.L": {"rot": Quaternion(0.028430, -0.322055, 0.934896, -0.146433), "pos": Vector3(-0.283733, 0.869213, 0.131689)},
	"DEF-lip.T.L.001": {"rot": Quaternion(0.166055, 0.266906, -0.945735, 0.082291), "pos": Vector3(-0.282920, 0.863447, 0.112823)},
	"DEF-lip.T.R": {"rot": Quaternion(0.864532, 0.152110, -0.416114, -0.237267), "pos": Vector3(-0.283733, 0.869213, 0.131689)},
	"DEF-lip.T.R.001": {"rot": Quaternion(0.783321, 0.229295, -0.562534, -0.131858), "pos": Vector3(-0.270959, 0.878301, 0.143682)},
	"DEF-nose": {"rot": Quaternion(0.532329, -0.227348, -0.536710, 0.613907), "pos": Vector3(-0.333803, 0.950949, 0.111749)},
	"DEF-nose.001": {"rot": Quaternion(0.494147, -0.301463, -0.442951, 0.684641), "pos": Vector3(-0.325585, 0.925615, 0.120762)},
	"DEF-nose.002": {"rot": Quaternion(0.577673, 0.036844, -0.755726, 0.306292), "pos": Vector3(-0.324644, 0.891530, 0.136816)},
	"DEF-nose.003": {"rot": Quaternion(0.548679, 0.184420, -0.809127, 0.101264), "pos": Vector3(-0.307067, 0.883280, 0.133968)},
	"DEF-nose.004": {"rot": Quaternion(0.557110, -0.157126, -0.611085, 0.539921), "pos": Vector3(-0.292913, 0.883869, 0.128192)},
	"DEF-nose.L": {"rot": Quaternion(0.688716, -0.592495, -0.020108, -0.417392), "pos": Vector3(-0.321032, 0.922928, 0.089712)},
	"DEF-nose.L.001": {"rot": Quaternion(0.881059, 0.198912, 0.302262, -0.304644), "pos": Vector3(-0.295702, 0.884163, 0.104124)},
	"DEF-nose.R": {"rot": Quaternion(0.381035, -0.558701, 0.349761, -0.648331), "pos": Vector3(-0.303884, 0.944225, 0.133954)},
	"DEF-nose.R.001": {"rot": Quaternion(0.672500, -0.069706, 0.731146, -0.091166), "pos": Vector3(-0.281677, 0.901581, 0.140308)},
	"DEF-palm.01.L": {"rot": Quaternion(0.095928, -0.973467, 0.016605, 0.207087), "pos": Vector3(0.129347, 0.653685, 0.097370)},
	"DEF-palm.01.R": {"rot": Quaternion(0.228550, -0.966797, -0.114319, -0.000438), "pos": Vector3(-0.122675, 0.601613, 0.030030)},
	"DEF-palm.02.L": {"rot": Quaternion(0.144957, -0.979168, -0.004257, 0.142125), "pos": Vector3(0.141734, 0.654267, 0.089642)},
	"DEF-palm.02.R": {"rot": Quaternion(0.284172, -0.952333, -0.094641, 0.057883), "pos": Vector3(-0.137004, 0.599363, 0.028305)},
	"DEF-palm.03.L": {"rot": Quaternion(0.167682, -0.981155, 0.034830, 0.089471), "pos": Vector3(0.154568, 0.653326, 0.086440)},
	"DEF-palm.03.R": {"rot": Quaternion(0.300844, -0.937993, -0.129083, 0.114015), "pos": Vector3(-0.149763, 0.597086, 0.031110)},
	"DEF-palm.04.L": {"rot": Quaternion(0.173717, -0.981795, -0.024498, 0.072806), "pos": Vector3(0.167547, 0.651600, 0.085402)},
	"DEF-palm.04.R": {"rot": Quaternion(0.319843, -0.937081, -0.070550, 0.120839), "pos": Vector3(-0.161700, 0.594744, 0.036069)},
	"DEF-pelvis.L": {"rot": Quaternion(0.050741, 0.432509, -0.861360, 0.261572), "pos": Vector3(0.089817, 0.731708, 0.523597)},
	"DEF-pelvis.R": {"rot": Quaternion(0.228173, 0.084987, 0.876233, -0.415849), "pos": Vector3(0.089817, 0.731708, 0.523597)},
	"DEF-shin.L": {"rot": Quaternion(0.733958, -0.667670, -0.115022, 0.047879), "pos": Vector3(-0.000899, 0.465765, -0.062831)},
	"DEF-shin.L.001": {"rot": Quaternion(0.735511, -0.673960, -0.069261, -0.002217), "pos": Vector3(0.022883, 0.240922, -0.044237)},
	"DEF-shin.R": {"rot": Quaternion(0.501116, -0.627615, -0.570120, -0.173047), "pos": Vector3(-0.145100, 0.468830, -0.071693)},
	"DEF-shin.R.001": {"rot": Quaternion(0.458947, -0.724856, -0.439859, -0.265471), "pos": Vector3(0.042573, 0.366040, -0.175859)},
	"DEF-shoulder.L": {"rot": Quaternion(0.476244, 0.294274, -0.827650, 0.039870), "pos": Vector3(-0.090437, 0.968287, 0.105184)},
	"DEF-shoulder.R": {"rot": Quaternion(0.827650, 0.039870, 0.476244, -0.294274), "pos": Vector3(-0.132800, 0.928053, 0.134964)},
	"DEF-spine": {"rot": Quaternion(0.140901, -0.967109, -0.146469, 0.152950), "pos": Vector3(0.089817, 0.731708, 0.523597)},
	"DEF-spine.001": {"rot": Quaternion(0.336465, 0.929721, 0.059796, -0.137238), "pos": Vector3(0.025649, 0.651546, 0.292706)},
	"DEF-spine.002": {"rot": Quaternion(0.533782, 0.807158, 0.076173, -0.240354), "pos": Vector3(-0.021408, 0.750189, 0.175446)},
	"DEF-spine.003": {"rot": Quaternion(0.602762, 0.736070, -0.092637, -0.293765), "pos": Vector3(-0.076535, 0.847446, 0.138470)},
	"DEF-spine.004": {"rot": Quaternion(0.255233, 0.944289, 0.082353, -0.190767), "pos": Vector3(-0.112374, 0.952649, 0.127220)},
	"DEF-spine.005": {"rot": Quaternion(0.159692, 0.876456, -0.346538, -0.293658), "pos": Vector3(-0.140930, 0.984622, 0.070649)},
	"DEF-spine.006": {"rot": Quaternion(0.105438, 0.569161, -0.481682, -0.657967), "pos": Vector3(-0.169751, 1.019090, 0.015262)},
	"DEF-teeth.B": {"rot": Quaternion(0.483781, 0.317071, -0.808668, -0.107136), "pos": Vector3(-0.259017, 0.865962, 0.123663)},
	"DEF-teeth.T": {"rot": Quaternion(0.483781, 0.317071, -0.808668, -0.107136), "pos": Vector3(-0.282122, 0.886057, 0.122950)},
	"DEF-temple.L": {"rot": Quaternion(0.626067, -0.033683, -0.618970, 0.473055), "pos": Vector3(-0.322384, 0.986712, -0.084449)},
	"DEF-temple.R": {"rot": Quaternion(0.513687, -0.137742, -0.722893, 0.441111), "pos": Vector3(-0.224500, 1.108274, 0.168090)},
	"DEF-thigh.L": {"rot": Quaternion(0.044449, -0.888128, -0.364730, 0.276091), "pos": Vector3(0.227931, 0.606920, 0.358992)},
	"DEF-thigh.L.001": {"rot": Quaternion(0.110840, -0.950543, -0.135546, 0.256533), "pos": Vector3(0.113516, 0.536343, 0.148081)},
	"DEF-thigh.R": {"rot": Quaternion(0.126029, -0.982313, 0.088361, 0.106627), "pos": Vector3(-0.026534, 0.586745, 0.414831)},
	"DEF-thigh.R.001": {"rot": Quaternion(0.083601, -0.956144, -0.241986, 0.142273), "pos": Vector3(-0.085817, 0.527787, 0.171569)},
	"DEF-thumb.01.L": {"rot": Quaternion(0.113252, 0.651872, 0.666306, -0.343910), "pos": Vector3(0.130609, 0.639827, 0.102294)},
	"DEF-thumb.01.R": {"rot": Quaternion(0.112116, -0.749588, 0.582449, -0.293772), "pos": Vector3(-0.119772, 0.589989, 0.038653)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.078212, 0.629840, 0.737453, -0.230970), "pos": Vector3(0.077515, 0.612308, 0.036940)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.162693, -0.702987, 0.662241, -0.201933), "pos": Vector3(-0.092100, 0.544476, -0.032936)},
	"DEF-thumb.03.L": {"rot": Quaternion(0.101021, 0.645765, 0.720192, -0.232608), "pos": Vector3(0.064480, 0.604539, 0.008666)},
	"DEF-thumb.03.R": {"rot": Quaternion(0.139474, -0.721366, 0.649289, -0.196476), "pos": Vector3(-0.089879, 0.528445, -0.060909)},
	"DEF-toe.L": {"rot": Quaternion(0.000001, -0.000053, -0.999942, 0.010727), "pos": Vector3(0.046686, -0.035228, -0.148181)},
	"DEF-toe.R": {"rot": Quaternion(0.016877, 0.205866, -0.963128, 0.172389), "pos": Vector3(0.262064, 0.181370, -0.379652)},
	"DEF-tongue": {"rot": Quaternion(0.447745, 0.366861, -0.792513, -0.191991), "pos": Vector3(-0.252083, 0.876622, 0.115838)},
	"DEF-tongue.001": {"rot": Quaternion(0.506224, 0.280710, -0.814088, -0.046902), "pos": Vector3(-0.237916, 0.892382, 0.102749)},
	"DEF-tongue.002": {"rot": Quaternion(0.572939, 0.082473, -0.777609, 0.245485), "pos": Vector3(-0.211534, 0.904302, 0.086769)},
	"DEF-upper_arm.L": {"rot": Quaternion(0.214569, 0.253782, -0.336317, 0.881162), "pos": Vector3(0.023279, 0.967442, 0.052832)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(0.128686, 0.284989, -0.310307, 0.897736), "pos": Vector3(0.093712, 0.909819, 0.129628)},
	"DEF-upper_arm.R": {"rot": Quaternion(0.088593, -0.347841, 0.525077, -0.771656), "pos": Vector3(-0.216187, 0.875680, 0.211458)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(0.010748, -0.293408, 0.557320, -0.776653), "pos": Vector3(-0.164146, 0.773421, 0.235690)},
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
		"piece_thrust": PIECE_THRUST,
		"bones": bone_names(),
	}
