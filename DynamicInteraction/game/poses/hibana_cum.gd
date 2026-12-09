extends RefCounted
## Menu V2 — pose `cum` (clímax, com fluido).
##
## A Hibana na posição do `hibana_cum.blend`: reclinada/supina, a peça
## (o pênis novo, `penis.001`) na pelve (zona vaginal), o corpo PARADO
## no foco e o fluido (`cum.001`) em TRÊS ONDAS. A personagem age
## exatamente como no render nos frames de foco (740–840).
##
## Dados medidos no `hibana_cum.blend` (não copiar de outra
## personagem nem de outra pose):
## - Cena: frames 740–840. Armature da personagem `rig.002` (924
##   ossos), ação `kat.001`, frames 1–775. `body.011`: 6533 v / 6670 f,
##   SEM shape keys.
## - Postura no foco (idêntica em f779 e f820 — o corpo NÃO se move):
##   quadril (0.144, 0.066, 0.540), rotX -46.4°; cabeça (0.156, 0.047,
##   0.860). Quadril a 0,54 m e cabeça a 0,86 m: reclinada/supina,
##   tronco quase horizontal, cabeça só 0,32 m acima do quadril.
## - Pênis: `penis.001` + `RIG-Armature.001` (15 ossos),
##   `RIG-Armature.001Action` frames 2–831. Ponta em f779 (-0.065,
##   0.017, 0.458) e em f820 (-0.061, -0.003, 0.451): quase parada
##   (~20 mm). Ponta→quadril 229–233 mm, ponta→cabeça 460–465 mm:
##   a peça está na PELVE (zona vaginal), não na boca.
## - Câmera: `Dolly_Camera` em (-0.544, -0.230, 0.946), PARADA,
##   vista frontal-esquerda, ~0,85 m da pelve.
## - Fluido (`cum.001`, Grease Pencil, origem (-0.0771, 0.0762,
##   0.5815), na pelve): TRÊS ONDAS, 1 traço cada, crescendo em
##   pontos e segurando:
##     onda 1: f779–796 (`GP_Layer`), 11 → 58 pontos (2 traços a
##       partir de f788), cheia em f788;
##     onda 2: f800–820 (`GP_Layer.002`), 11 → 36 pontos, cheia em
##       f814;
##     onda 3: f820–839 (`GP_Layer.001`), 9 → 41 pontos, cheia em
##       f835.
##   Total: f779–839, 60 frames, 2,5 s a 24 fps. A onda 2 começa 4
##   frames depois do fim da 1; a 3 começa junto com o fim da 2.
## - SACO: como no `hibana_blow`, NÃO há contração no source
##   (`balls.bone` sem keyframes; a ejaculação é só o fluido).
##   Não inventar contração aqui.
##
## Fluido — decisão do dono (2026-12-09): tem que ser IDÊNTICO E
## BONITO ao desenhado pelo amplected (Grease Pencil `cum` /
## material `CUM.002`, fluido branco desenhado à mão), com TODAS as
## funções de gozar dentro (vagina E boca). Pode usar a técnica
## híbrida (animação + simulação) e descartar o jato do Claude se
## ele não der o visual idêntico. O jato do Claude é uma simulação
## física (comportamento: voa, cai, escorre) — ele NÃO parece
## automaticamente com o desenho. O visual do amplected é o alvo:
## branco, opaco, em forma de depósito/poça, crescendo em ondas.
## O gozar dentro é estado do loop: o fluido entra, fica dentro,
## depois vaza/escorre por gravidade, faz poça e estrias (V6-D2:
## escorrimento sobre as coxas internas com a peça fora; V4:
## filete entre as nádegas até o lençol; V8/V15: gotejamento por
## gravidade, poça/estrias).
##
## Enquadramento: derivado da câmera do Blender (frontal-esquerda,
## ~0,85 m da pelve). A estação reusa a base de apoio no chão (base
## 8, como `prone`) porque o corpo está reclinado no chão/cama; os
## valores de quadro seguem a estação vaginal legada (`rear`) e
## devem ser confirmados no aparelho (S25).

const ID := "cum"
const DISPLAY_NAME := "Cum / Clímax"
const SOURCE_BLEND := "blender-models/hibana_cum.blend"

## Perfil e modelo da personagem (totalmente Hibana — sem escolha).
const PROFILE_PATH := "res://rig/hibana.tres"
const MODEL_PATH := "res://assets/hibana.glb"
const SKELETON_PATH := "ArmatureHibana/Skeleton3D"

## Peça global nova (agente 2) e lineart (agente 3).
const PIECE_PATH := "res://assets/penis_hibana.glb"
const LINEART_PATH := "res://assets/hibana_lineart.glb"

## Linha do tempo do source (frames do Blender, 24 fps).
const FPS := 24.0
const FOCUS_START_FRAME := 740
const FOCUS_END_FRAME := 840
const ACTION_END_CHARACTER_FRAME := 775
const ACTION_END_PENIS_FRAME := 831

## Postura medida no foco (mundo, metros; idêntica em f779 e f820).
const HIPS_POS := Vector3(0.144, 0.066, 0.540)
const HIPS_ROTX_DEG := -46.4
const HEAD_POS := Vector3(0.156, 0.047, 0.860)
const PENIS_TIP_F779 := Vector3(-0.065, 0.017, 0.458)
const PENIS_TIP_F820 := Vector3(-0.061, -0.003, 0.451)
const CAMERA_POS := Vector3(-0.544, -0.230, 0.946)
const CAMERA_TO_PELVIS_M := 0.85

## O corpo NÃO se move no foco (postura congelada; só o fluido anima).
const BODY_FROZEN := true

## O saco NÃO contrai no source — declarado para ninguém inventar.
const BALLS_CONTRACT := false

## Fluido (`cum.001`): três ondas, 1 traço cada, crescendo em pontos.
const FLUID_START_FRAME := 779
const FLUID_END_FRAME := 839
const FLUID_WAVES := [
	{"start": 779, "full": 788, "end": 796, "points_start": 11, "points_full": 58},
	{"start": 800, "full": 814, "end": 820, "points_start": 11, "points_full": 36},
	{"start": 820, "full": 835, "end": 839, "points_start": 9, "points_full": 41},
]
const FLUID_WAVE_COUNT := 3
## Origem do objeto `cum.001` (na pelve), em metros.
const FLUID_ORIGIN := Vector3(-0.0771, 0.0762, 0.5815)

## Visual alvo do fluido: branco opaco, como o desenho do amplected
## (Grease Pencil `cum` / `CUM.002`). Não é o jato genérico do
## sandbox — é um depósito/poça branco, em ondas, com brilho leve.
const FLUID_COLOR := Color(1.0, 1.0, 1.0, 1.0)
const FLUID_GLOSS := 0.35

## Gozar dentro: o fluido entra e fica dentro como estado do loop,
## depois vaza/escorre por gravidade. Taxas em fração por segundo.
## (V6-D2, V4, V8/V15: escorrimento, filete, gotejamento, poça.)
const INSIDE_LEAK_RATE := 0.12
const INSIDE_DRIP_RATE := 0.08
const POOL_GROW_RATE := 0.10

## Enquadramento da estação (mesmas chaves do `POSITIONS` de
## `sex_positions.gd`). Base 8 = apoio no chão/cama (reclinada).
const STATION := {
	"name": "Cum / Clímax",
	"primary": "vaginal",
	"base": 8,
	"zoom": 1.00,
	"reach": 0.60,
	"height": 0.10,
	"floor": 0.04,
	"push": 0.085,
	"face": "front",
	"pose": "cum",
}


func id() -> String:
	return ID


func display_name() -> String:
	return DISPLAY_NAME


func source_blend() -> String:
	return SOURCE_BLEND


func profile_path() -> String:
	return PROFILE_PATH


func model_path() -> String:
	return MODEL_PATH


func skeleton_path() -> String:
	return SKELETON_PATH


func piece_path() -> String:
	return PIECE_PATH


func lineart_path() -> String:
	return LINEART_PATH


func piece_available() -> bool:
	return ResourceLoader.exists(PIECE_PATH)


func lineart_available() -> bool:
	return ResourceLoader.exists(LINEART_PATH)


## A pose tem movimento só no fluido (o corpo está parado no foco).
func has_motion() -> bool:
	return true


## O corpo não se move no foco; só o fluido anima.
func body_frozen() -> bool:
	return BODY_FROZEN


## A lineart alinha nesta pose; ela deve ser mostrada.
func lineart_visible() -> bool:
	return true


## A peça está na pelve (zona vaginal) nesta pose.
func primary_zone() -> String:
	return "vaginal"


## O saco não contrai no source; o valor fica aqui para o runtime não
## procurar (nem inventar) uma contração.
func balls_contract() -> bool:
	return BALLS_CONTRACT


## Enquadramento (mesmas chaves do `POSITIONS` de `sex_positions.gd`).
func station_spec() -> Dictionary:
	return STATION.duplicate()


## Coloca a personagem na pose: na origem, de frente para +Z (a frente
## da malha), sem rotação. A postura reclinada é a base 8 da estação
## (`sex_positions.gd`), aplicada pelo runtime — os ângulos de corpo
## do `hibana_cum` foram medidos só como referência de postura
## (quadril/cabeça), não como rotação osso a osso.
func apply_to_character(model: Node3D) -> void:
	if model == null:
		return
	model.position = Vector3.ZERO
	model.rotation = Vector3.ZERO
	model.scale = Vector3.ONE


## Postura medida no foco (referência do Blender, em metros).
func hips_pos() -> Vector3:
	return HIPS_POS


func hips_rotx_deg() -> float:
	return HIPS_ROTX_DEG


func head_pos() -> Vector3:
	return HEAD_POS


func penis_tip_f779() -> Vector3:
	return PENIS_TIP_F779


func penis_tip_f820() -> Vector3:
	return PENIS_TIP_F820


func camera_pos() -> Vector3:
	return CAMERA_POS


## Frame de Blender correspondente a `seconds` dentro do foco.
## Postura base medida no Blender (media nos frames de foco, frames 740-780 (corpo congelado, reclinada)),
## relativa ao osso "root" (remove o posicionamento da personagem na cena),
## em espaco do esqueleto Godot (rot como Quaternion, pos como Vector3).
## O palco aplica antes do movimento; o movimento (sample/mandibula/quadril)
## soma POR CIMA desta postura (nao por cima da T-pose).
const BASE_POSE := {
	"DEF-ass.L": {"rot": Quaternion(0.661225, -0.484342, 0.110343, -0.562155), "pos": Vector3(0.258248, 0.320014, 0.400811)},
	"DEF-ass.R": {"rot": Quaternion(0.695824, -0.605604, -0.264452, 0.281316), "pos": Vector3(-0.077266, 0.291679, 0.296427)},
	"DEF-breast.L": {"rot": Quaternion(0.050909, 0.006310, -0.980216, 0.191166), "pos": Vector3(0.124170, 0.707462, 0.505819)},
	"DEF-breast.R": {"rot": Quaternion(0.022509, 0.010553, 0.985521, -0.167723), "pos": Vector3(-0.065213, 0.693992, 0.513119)},
	"DEF-brow.B.L": {"rot": Quaternion(0.499379, 0.468222, 0.727737, -0.042275), "pos": Vector3(0.122141, 0.932541, 0.287448)},
	"DEF-brow.B.L.001": {"rot": Quaternion(0.583422, 0.338085, 0.706991, -0.213263), "pos": Vector3(0.093076, 0.947933, 0.268586)},
	"DEF-brow.B.L.002": {"rot": Quaternion(0.615623, 0.158291, 0.659310, -0.401576), "pos": Vector3(0.055673, 0.951517, 0.259781)},
	"DEF-brow.B.L.003": {"rot": Quaternion(0.588305, 0.001982, 0.609479, -0.531440), "pos": Vector3(0.034915, 0.944122, 0.261560)},
	"DEF-brow.B.L.004": {"rot": Quaternion(0.366382, -0.379728, 0.651683, -0.544868), "pos": Vector3(0.016609, 0.927703, 0.268100)},
	"DEF-brow.B.R": {"rot": Quaternion(0.338625, 0.521309, -0.777564, -0.094686), "pos": Vector3(-0.140669, 0.911817, 0.343550)},
	"DEF-brow.B.R.001": {"rot": Quaternion(0.438041, 0.428432, -0.784843, 0.092668), "pos": Vector3(-0.124442, 0.930780, 0.315019)},
	"DEF-brow.B.R.002": {"rot": Quaternion(0.493850, 0.288671, -0.758884, 0.311248), "pos": Vector3(-0.094839, 0.939648, 0.291911)},
	"DEF-brow.B.R.003": {"rot": Quaternion(0.487577, 0.159470, -0.716630, 0.472525), "pos": Vector3(-0.074295, 0.935511, 0.284873)},
	"DEF-brow.B.R.004": {"rot": Quaternion(0.263436, -0.206671, -0.740922, 0.582171), "pos": Vector3(-0.052674, 0.922239, 0.282889)},
	"DEF-brow.T.L": {"rot": Quaternion(0.629487, 0.606429, -0.337747, -0.349165), "pos": Vector3(0.132583, 0.894199, 0.303830)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.024531, -0.891582, 0.057285, 0.448552), "pos": Vector3(0.132716, 0.969903, 0.306584)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.206132, -0.718658, -0.036324, 0.663115), "pos": Vector3(0.055692, 0.970635, 0.249383)},
	"DEF-brow.T.L.003": {"rot": Quaternion(0.473794, -0.573475, -0.301187, 0.596600), "pos": Vector3(0.007641, 0.953001, 0.247563)},
	"DEF-brow.T.R": {"rot": Quaternion(0.710967, 0.638035, 0.244872, 0.165759), "pos": Vector3(-0.137675, 0.872888, 0.361522)},
	"DEF-brow.T.R.001": {"rot": Quaternion(0.022506, 0.958338, 0.129531, 0.253582), "pos": Vector3(-0.148032, 0.947765, 0.366514)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.157557, -0.841609, -0.062775, -0.512767), "pos": Vector3(-0.101948, 0.958204, 0.283035)},
	"DEF-brow.T.R.003": {"rot": Quaternion(0.478811, -0.706567, 0.150905, -0.498729), "pos": Vector3(-0.056728, 0.947925, 0.261304)},
	"DEF-cheek.B.L": {"rot": Quaternion(0.834466, 0.127107, -0.536190, -0.003420), "pos": Vector3(0.027589, 0.782406, 0.259011)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.588108, 0.640360, -0.335643, -0.362507), "pos": Vector3(0.138512, 0.809170, 0.307707)},
	"DEF-cheek.B.R": {"rot": Quaternion(0.925565, 0.083412, 0.358815, -0.087308), "pos": Vector3(-0.044469, 0.776724, 0.274394)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.671209, 0.674059, 0.254047, 0.174884), "pos": Vector3(-0.128690, 0.788099, 0.364746)},
	"DEF-cheek.T.L": {"rot": Quaternion(0.500167, -0.725580, 0.472570, 0.006635), "pos": Vector3(0.132583, 0.894199, 0.303830)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.423148, -0.385639, 0.611822, 0.545804), "pos": Vector3(0.093503, 0.835934, 0.263378)},
	"DEF-cheek.T.R": {"rot": Quaternion(0.388769, -0.672515, -0.620735, 0.106162), "pos": Vector3(-0.137675, 0.872888, 0.361522)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.243208, -0.442624, -0.714332, -0.484421), "pos": Vector3(-0.110141, 0.819875, 0.306850)},
	"DEF-chin": {"rot": Quaternion(0.259309, 0.959314, 0.010014, -0.111243), "pos": Vector3(0.002932, 0.705040, 0.292406)},
	"DEF-chin.001": {"rot": Quaternion(0.729410, 0.674897, -0.050627, -0.099561), "pos": Vector3(-0.002559, 0.717474, 0.271300)},
	"DEF-chin.L": {"rot": Quaternion(0.075634, 0.841242, -0.398731, -0.357220), "pos": Vector3(0.081610, 0.741253, 0.332242)},
	"DEF-chin.R": {"rot": Quaternion(0.184251, 0.863976, 0.437727, 0.167308), "pos": Vector3(-0.057240, 0.730304, 0.361882)},
	"DEF-ear.L": {"rot": Quaternion(0.675454, 0.708800, -0.165916, -0.117624), "pos": Vector3(0.163746, 0.847805, 0.383169)},
	"DEF-ear.L.001": {"rot": Quaternion(0.863711, 0.381145, -0.318376, 0.085841), "pos": Vector3(0.167021, 0.897469, 0.380239)},
	"DEF-ear.L.002": {"rot": Quaternion(0.765969, -0.327749, -0.411539, 0.369470), "pos": Vector3(0.187364, 0.917416, 0.396981)},
	"DEF-ear.L.003": {"rot": Quaternion(0.373682, -0.749451, -0.289560, 0.463509), "pos": Vector3(0.205130, 0.880546, 0.417398)},
	"DEF-ear.L.004": {"rot": Quaternion(0.053640, 0.914816, 0.136095, -0.376448), "pos": Vector3(0.186297, 0.847944, 0.405946)},
	"DEF-ear.R": {"rot": Quaternion(0.704033, 0.701523, 0.076202, -0.079980), "pos": Vector3(-0.126573, 0.824912, 0.445143)},
	"DEF-ear.R.001": {"rot": Quaternion(0.901859, 0.329274, 0.159883, -0.229493), "pos": Vector3(-0.138165, 0.873404, 0.445387)},
	"DEF-ear.R.002": {"rot": Quaternion(0.804143, -0.428160, 0.216558, -0.350907), "pos": Vector3(-0.152694, 0.890601, 0.469572)},
	"DEF-ear.R.003": {"rot": Quaternion(0.389011, -0.849542, 0.146883, -0.324615), "pos": Vector3(-0.154882, 0.852157, 0.494249)},
	"DEF-ear.R.004": {"rot": Quaternion(0.052911, 0.980849, -0.073516, 0.172427), "pos": Vector3(-0.137668, 0.822397, 0.475102)},
	"DEF-eye.L": {"rot": Quaternion(0.085106, -0.004652, 0.996360, 0.001103), "pos": Vector3(0.058829, 0.898376, 0.319994)},
	"DEF-eye.R": {"rot": Quaternion(0.124579, -0.071647, 0.989594, 0.007113), "pos": Vector3(-0.065249, 0.888592, 0.346481)},
	"DEF-eye_iris.L": {"rot": Quaternion(0.085106, -0.004652, 0.996360, 0.001103), "pos": Vector3(0.052185, 0.898389, 0.281430)},
	"DEF-eye_iris.R": {"rot": Quaternion(0.124579, -0.071647, 0.989594, 0.007113), "pos": Vector3(-0.074930, 0.888365, 0.308565)},
	"DEF-eye_master.L": {"rot": Quaternion(0.107809, -0.004837, 0.994159, -0.001352), "pos": Vector3(0.058829, 0.898376, 0.319994)},
	"DEF-eye_master.R": {"rot": Quaternion(0.101799, -0.071820, 0.992188, 0.006431), "pos": Vector3(-0.065249, 0.888592, 0.346481)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.273911, -0.848684, 0.268389, 0.364246), "pos": Vector3(0.085645, 0.393380, 0.146859)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.365387, -0.804268, -0.318791, -0.343536), "pos": Vector3(-0.013404, 0.477757, 0.152023)},
	"DEF-f_index.02.L": {"rot": Quaternion(0.370467, -0.818539, 0.220897, 0.379411), "pos": Vector3(0.052143, 0.381595, 0.121238)},
	"DEF-f_index.02.R": {"rot": Quaternion(0.557127, -0.696178, -0.209786, -0.401168), "pos": Vector3(0.026433, 0.459063, 0.126810)},
	"DEF-f_index.03.L": {"rot": Quaternion(0.543905, -0.710538, 0.122430, 0.429318), "pos": Vector3(0.033128, 0.370965, 0.110626)},
	"DEF-f_index.03.R": {"rot": Quaternion(0.766339, -0.446641, -0.046065, -0.459472), "pos": Vector3(0.048722, 0.441974, 0.125201)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.270054, -0.821077, 0.333562, 0.376351), "pos": Vector3(0.094082, 0.376694, 0.136494)},
	"DEF-f_middle.01.R": {"rot": Quaternion(0.355784, -0.779735, -0.376159, -0.352046), "pos": Vector3(-0.027540, 0.461376, 0.150774)},
	"DEF-f_middle.02.L": {"rot": Quaternion(0.373095, -0.797805, 0.253985, 0.399748), "pos": Vector3(0.052482, 0.366679, 0.106706)},
	"DEF-f_middle.02.R": {"rot": Quaternion(0.554982, -0.674725, -0.241792, -0.422230), "pos": Vector3(0.021757, 0.443877, 0.120638)},
	"DEF-f_middle.03.L": {"rot": Quaternion(0.547795, -0.684820, 0.183313, 0.444228), "pos": Vector3(0.034398, 0.358107, 0.097912)},
	"DEF-f_middle.03.R": {"rot": Quaternion(0.764423, -0.423252, -0.100221, -0.475891), "pos": Vector3(0.043028, 0.430050, 0.119946)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(0.258599, -0.817492, 0.333603, 0.391844), "pos": Vector3(0.112623, 0.352526, 0.127180)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(0.342181, -0.778923, -0.374417, -0.368786), "pos": Vector3(-0.036738, 0.428418, 0.136234)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(0.348406, -0.749806, 0.320915, 0.461971), "pos": Vector3(0.081255, 0.346310, 0.105584)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(0.519467, -0.632875, -0.306345, -0.485568), "pos": Vector3(0.000375, 0.416945, 0.114161)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(0.506744, -0.638359, 0.245644, 0.524755), "pos": Vector3(0.065567, 0.342444, 0.099923)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(0.711310, -0.393437, -0.149567, -0.562916), "pos": Vector3(0.018910, 0.409791, 0.114387)},
	"DEF-f_ring.01.L": {"rot": Quaternion(0.250777, -0.821244, 0.331961, 0.390475), "pos": Vector3(0.103569, 0.363448, 0.130255)},
	"DEF-f_ring.01.R": {"rot": Quaternion(0.334708, -0.783604, -0.372523, -0.367644), "pos": Vector3(-0.040039, 0.444993, 0.148473)},
	"DEF-f_ring.02.L": {"rot": Quaternion(0.345117, -0.782512, 0.285060, 0.432794), "pos": Vector3(0.061234, 0.355460, 0.100384)},
	"DEF-f_ring.02.R": {"rot": Quaternion(0.524248, -0.666004, -0.271859, -0.455735), "pos": Vector3(0.010066, 0.429787, 0.117769)},
	"DEF-f_ring.03.L": {"rot": Quaternion(0.530710, -0.659041, 0.235963, 0.477843), "pos": Vector3(0.043162, 0.349397, 0.092372)},
	"DEF-f_ring.03.R": {"rot": Quaternion(0.744284, -0.407540, -0.145019, -0.508844), "pos": Vector3(0.031476, 0.418973, 0.116933)},
	"DEF-foot.L": {"rot": Quaternion(0.754865, -0.461013, -0.212083, -0.415532), "pos": Vector3(0.349542, 0.027227, 0.584445)},
	"DEF-foot.R": {"rot": Quaternion(0.695589, -0.542924, 0.233121, 0.408710), "pos": Vector3(-0.159903, 0.087360, 0.513125)},
	"DEF-forearm.L": {"rot": Quaternion(0.233495, -0.241092, 0.914521, -0.225847), "pos": Vector3(0.231985, 0.522824, 0.401370)},
	"DEF-forearm.L.001": {"rot": Quaternion(0.260413, -0.354698, 0.876677, -0.194453), "pos": Vector3(0.191167, 0.455381, 0.300177)},
	"DEF-forearm.R": {"rot": Quaternion(0.301503, -0.388815, -0.860793, 0.130207), "pos": Vector3(-0.162382, 0.558243, 0.374382)},
	"DEF-forearm.R.001": {"rot": Quaternion(0.300533, -0.380826, -0.864281, 0.132926), "pos": Vector3(-0.125261, 0.517480, 0.304727)},
	"DEF-forehead.L": {"rot": Quaternion(0.428090, -0.461991, -0.546286, 0.552155), "pos": Vector3(0.009722, 1.001883, 0.248724)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.418498, -0.575000, -0.490094, 0.504025), "pos": Vector3(0.062348, 1.008931, 0.254945)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.645926, -0.623376, -0.297999, 0.324621), "pos": Vector3(0.133515, 1.010255, 0.304758)},
	"DEF-forehead.R": {"rot": Quaternion(0.488705, -0.607458, 0.407979, -0.475095), "pos": Vector3(-0.065465, 0.995954, 0.264774)},
	"DEF-forehead.R.001": {"rot": Quaternion(0.471353, -0.703303, 0.346497, -0.403895), "pos": Vector3(-0.111434, 0.995227, 0.292042)},
	"DEF-forehead.R.002": {"rot": Quaternion(0.666901, -0.698339, 0.108114, -0.236383), "pos": Vector3(-0.155548, 0.987461, 0.366463)},
	"DEF-hand.L": {"rot": Quaternion(0.381158, -0.378382, 0.840390, 0.072732), "pos": Vector3(0.150349, 0.387937, 0.198985)},
	"DEF-hand.R": {"rot": Quaternion(0.314678, -0.332256, -0.889145, -0.002343), "pos": Vector3(-0.088140, 0.476717, 0.235072)},
	"DEF-jaw": {"rot": Quaternion(0.060759, -0.991883, -0.045030, 0.102215), "pos": Vector3(0.016793, 0.714150, 0.360639)},
	"DEF-jaw.L": {"rot": Quaternion(0.708538, -0.685504, 0.016216, 0.166720), "pos": Vector3(0.158323, 0.877515, 0.370670)},
	"DEF-jaw.L.001": {"rot": Quaternion(0.457314, -0.830626, 0.178827, 0.262574), "pos": Vector3(0.139575, 0.805566, 0.375112)},
	"DEF-jaw.R": {"rot": Quaternion(0.674660, -0.701871, -0.216077, -0.074299), "pos": Vector3(-0.131219, 0.854683, 0.432478)},
	"DEF-jaw.R.001": {"rot": Quaternion(0.388472, -0.850827, -0.333477, -0.118221), "pos": Vector3(-0.101721, 0.786539, 0.426622)},
	"DEF-jaw_master": {"rot": Quaternion(0.469743, -0.875605, -0.083853, 0.075002), "pos": Vector3(0.013552, 0.866099, 0.401574)},
	"DEF-lid.B.L": {"rot": Quaternion(0.584259, -0.569448, -0.551353, -0.174300), "pos": Vector3(0.029427, 0.890227, 0.281334)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.562447, -0.485875, -0.590424, -0.314609), "pos": Vector3(0.038493, 0.885139, 0.278576)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.559060, -0.294432, -0.561751, -0.534038), "pos": Vector3(0.052170, 0.882672, 0.276189)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.341134, -0.096917, -0.698542, -0.621509), "pos": Vector3(0.067440, 0.887057, 0.279354)},
	"DEF-lid.B.R": {"rot": Quaternion(0.697905, -0.561349, 0.372127, 0.243593), "pos": Vector3(-0.053229, 0.883709, 0.298978)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.695560, -0.453642, 0.421203, 0.364683), "pos": Vector3(-0.061760, 0.877233, 0.299977)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.703161, -0.219076, 0.408675, 0.539032), "pos": Vector3(-0.074688, 0.872668, 0.303269)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.525886, -0.018795, 0.602622, 0.599948), "pos": Vector3(-0.087825, 0.874813, 0.312498)},
	"DEF-lid.T.L": {"rot": Quaternion(0.067864, -0.337908, 0.703527, 0.621500), "pos": Vector3(0.075363, 0.897695, 0.279424)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.342239, -0.549577, 0.522836, 0.554509), "pos": Vector3(0.068844, 0.908168, 0.276665)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.509226, -0.599927, 0.323001, 0.525782), "pos": Vector3(0.051086, 0.911904, 0.273899)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.716233, -0.590988, 0.005138, 0.371103), "pos": Vector3(0.039114, 0.908521, 0.274791)},
	"DEF-lid.T.R": {"rot": Quaternion(0.128129, 0.404795, 0.726093, 0.540844), "pos": Vector3(-0.096535, 0.884140, 0.316119)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.182174, -0.611124, -0.623327, -0.452551), "pos": Vector3(-0.093350, 0.895378, 0.311289)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.388827, -0.669614, -0.467117, -0.426886), "pos": Vector3(-0.079027, 0.901644, 0.301674)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.668753, -0.653123, -0.199619, -0.293858), "pos": Vector3(-0.067365, 0.900125, 0.297521)},
	"DEF-lip.B.L": {"rot": Quaternion(0.717103, 0.146906, -0.679499, -0.049638), "pos": Vector3(-0.010675, 0.766104, 0.251269)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.802258, 0.218222, -0.544790, -0.109385), "pos": Vector3(0.008815, 0.771749, 0.251946)},
	"DEF-lip.B.R": {"rot": Quaternion(0.844528, 0.101326, 0.524511, -0.037338), "pos": Vector3(-0.010675, 0.766104, 0.251269)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.904102, 0.193653, 0.380917, -0.000486), "pos": Vector3(-0.028816, 0.768782, 0.259980)},
	"DEF-lip.T.L": {"rot": Quaternion(0.766213, -0.030528, -0.641849, 0.003932), "pos": Vector3(-0.014145, 0.785750, 0.242284)},
	"DEF-lip.T.L.001": {"rot": Quaternion(0.874285, -0.081264, -0.475611, -0.053058), "pos": Vector3(0.007225, 0.784625, 0.246067)},
	"DEF-lip.T.R": {"rot": Quaternion(0.880453, -0.079945, 0.463930, -0.056401), "pos": Vector3(-0.014145, 0.785750, 0.242284)},
	"DEF-lip.T.R.001": {"rot": Quaternion(0.955595, -0.104764, 0.275428, 0.001420), "pos": Vector3(-0.031703, 0.781555, 0.254377)},
	"DEF-nose": {"rot": Quaternion(0.548313, -0.828781, -0.090083, 0.066034), "pos": Vector3(-0.019129, 0.892445, 0.258351)},
	"DEF-nose.001": {"rot": Quaternion(0.423630, -0.898923, -0.079669, 0.078284), "pos": Vector3(-0.019461, 0.863888, 0.246256)},
	"DEF-nose.002": {"rot": Quaternion(0.862631, -0.493348, -0.110163, 0.018427), "pos": Vector3(-0.022507, 0.831720, 0.220125)},
	"DEF-nose.003": {"rot": Quaternion(0.960606, -0.254482, -0.111192, -0.010573), "pos": Vector3(-0.018785, 0.813211, 0.230707)},
	"DEF-nose.004": {"rot": Quaternion(0.650079, -0.751613, -0.097808, 0.053935), "pos": Vector3(-0.015091, 0.805007, 0.244967)},
	"DEF-nose.L": {"rot": Quaternion(0.258779, -0.262581, 0.711548, -0.598150), "pos": Vector3(0.012586, 0.865352, 0.259409)},
	"DEF-nose.L.001": {"rot": Quaternion(0.381899, 0.079578, 0.902139, 0.184297), "pos": Vector3(0.009686, 0.812539, 0.251357)},
	"DEF-nose.R": {"rot": Quaternion(0.150149, -0.076748, -0.767877, 0.618005), "pos": Vector3(-0.043225, 0.860951, 0.271323)},
	"DEF-nose.R.001": {"rot": Quaternion(0.170334, 0.108593, -0.953038, -0.225640), "pos": Vector3(-0.035960, 0.808939, 0.261101)},
	"DEF-palm.01.L": {"rot": Quaternion(0.145849, -0.862782, 0.314801, 0.367743), "pos": Vector3(0.130571, 0.394347, 0.188611)},
	"DEF-palm.01.R": {"rot": Quaternion(0.148681, -0.873609, -0.377528, -0.268654), "pos": Vector3(-0.068759, 0.483978, 0.218202)},
	"DEF-palm.02.L": {"rot": Quaternion(0.208523, -0.878359, 0.281869, 0.324890), "pos": Vector3(0.136549, 0.387805, 0.180317)},
	"DEF-palm.02.R": {"rot": Quaternion(0.216507, -0.882594, -0.349136, -0.228598), "pos": Vector3(-0.076685, 0.475007, 0.211049)},
	"DEF-palm.03.L": {"rot": Quaternion(0.251585, -0.873891, 0.309343, 0.278076), "pos": Vector3(0.143488, 0.380527, 0.175827)},
	"DEF-palm.03.R": {"rot": Quaternion(0.257987, -0.870240, -0.377890, -0.182547), "pos": Vector3(-0.084793, 0.465641, 0.208460)},
	"DEF-palm.04.L": {"rot": Quaternion(0.253266, -0.893934, 0.251160, 0.271399), "pos": Vector3(0.150820, 0.372893, 0.173180)},
	"DEF-palm.04.R": {"rot": Quaternion(0.266683, -0.891448, -0.320612, -0.177224), "pos": Vector3(-0.092907, 0.456091, 0.208065)},
	"DEF-pelvis.L": {"rot": Quaternion(0.295150, 0.216638, -0.776066, -0.513494), "pos": Vector3(0.059111, 0.223837, 0.333459)},
	"DEF-pelvis.R": {"rot": Quaternion(0.255634, 0.053633, 0.827200, 0.497509), "pos": Vector3(0.059111, 0.223837, 0.333459)},
	"DEF-shin.L": {"rot": Quaternion(0.864548, 0.036514, 0.260954, -0.427932), "pos": Vector3(0.608161, 0.113170, 0.122814)},
	"DEF-shin.L.001": {"rot": Quaternion(0.886356, 0.022365, 0.262546, -0.380713), "pos": Vector3(0.478851, 0.070199, 0.353629)},
	"DEF-shin.R": {"rot": Quaternion(0.913497, 0.188091, -0.245124, 0.264684), "pos": Vector3(-0.395352, -0.004621, 0.165116)},
	"DEF-shin.R.001": {"rot": Quaternion(0.893952, 0.203914, -0.232078, 0.324665), "pos": Vector3(-0.277628, 0.041370, 0.339121)},
	"DEF-shoulder.L": {"rot": Quaternion(0.674410, -0.113864, -0.712015, -0.158871), "pos": Vector3(0.057146, 0.752047, 0.477506)},
	"DEF-shoulder.R": {"rot": Quaternion(0.712015, -0.158871, 0.674410, 0.113864), "pos": Vector3(-0.036119, 0.763059, 0.529809)},
	"DEF-spine": {"rot": Quaternion(0.764962, 0.636834, 0.095876, -0.009105), "pos": Vector3(0.059111, 0.223837, 0.333459)},
	"DEF-spine.001": {"rot": Quaternion(0.820078, 0.571327, 0.017772, 0.027242), "pos": Vector3(0.028402, 0.412442, 0.366520)},
	"DEF-spine.002": {"rot": Quaternion(0.610588, 0.791927, 0.004438, 0.003722), "pos": Vector3(0.028740, 0.572057, 0.425494)},
	"DEF-spine.003": {"rot": Quaternion(0.901328, 0.431120, -0.001490, -0.041725), "pos": Vector3(0.028783, 0.653562, 0.404051)},
	"DEF-spine.004": {"rot": Quaternion(0.694044, 0.719582, -0.022299, 0.002602), "pos": Vector3(0.025080, 0.739970, 0.473894)},
	"DEF-spine.005": {"rot": Quaternion(0.709439, 0.700509, -0.067873, -0.037106), "pos": Vector3(0.027072, 0.797204, 0.471782)},
	"DEF-spine.006": {"rot": Quaternion(0.688996, 0.716107, -0.044761, -0.102332), "pos": Vector3(0.029604, 0.854178, 0.472298)},
	"DEF-teeth.B": {"rot": Quaternion(0.993745, -0.002538, -0.104848, -0.038351), "pos": Vector3(-0.008107, 0.767459, 0.263791)},
	"DEF-teeth.T": {"rot": Quaternion(0.993745, -0.002538, -0.104848, -0.038351), "pos": Vector3(-0.012106, 0.800364, 0.257221)},
	"DEF-temple.L": {"rot": Quaternion(0.744804, -0.656178, -0.044122, 0.112924), "pos": Vector3(0.164981, 0.957158, 0.359784)},
	"DEF-temple.R": {"rot": Quaternion(0.726724, -0.666714, -0.162542, -0.030742), "pos": Vector3(-0.153591, 0.932037, 0.427789)},
	"DEF-thigh.L": {"rot": Quaternion(0.322114, -0.861291, -0.198598, -0.339086), "pos": Vector3(0.255705, 0.321284, 0.401098)},
	"DEF-thigh.L.001": {"rot": Quaternion(0.273001, -0.880281, -0.079421, -0.379828), "pos": Vector3(0.431933, 0.217227, 0.261956)},
	"DEF-thigh.R": {"rot": Quaternion(0.374966, -0.801300, -0.056280, 0.462764), "pos": Vector3(-0.075771, 0.293741, 0.297721)},
	"DEF-thigh.R.001": {"rot": Quaternion(0.408614, -0.803233, 0.003903, 0.433400), "pos": Vector3(-0.235562, 0.144560, 0.231418)},
	"DEF-thumb.01.L": {"rot": Quaternion(0.115584, 0.591389, 0.436660, -0.668003), "pos": Vector3(0.126906, 0.369516, 0.195396)},
	"DEF-thumb.01.R": {"rot": Quaternion(0.024548, 0.618386, -0.398152, 0.677106), "pos": Vector3(-0.090860, 0.492708, 0.244019)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.200269, 0.549229, 0.536375, -0.608722), "pos": Vector3(0.061119, 0.336532, 0.189440)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.173464, 0.589710, -0.628445, 0.476664), "pos": Vector3(-0.017565, 0.449185, 0.237026)},
	"DEF-thumb.03.L": {"rot": Quaternion(0.255658, 0.548511, 0.460855, -0.649144), "pos": Vector3(0.037494, 0.324952, 0.184662)},
	"DEF-thumb.03.R": {"rot": Quaternion(0.042812, -0.579073, 0.742970, -0.332922), "pos": Vector3(0.022128, 0.429117, 0.212320)},
	"DEF-toe.L": {"rot": Quaternion(0.295461, 0.354008, -0.746041, 0.480421), "pos": Vector3(0.447137, -0.044895, 0.651741)},
	"DEF-toe.R": {"rot": Quaternion(0.358005, 0.305209, 0.663040, -0.582287), "pos": Vector3(-0.262003, 0.012293, 0.553238)},
	"DEF-tongue": {"rot": Quaternion(0.988414, 0.102777, -0.100213, -0.049323), "pos": Vector3(-0.005296, 0.773051, 0.279008)},
	"DEF-tongue.001": {"rot": Quaternion(0.990817, -0.076192, -0.107435, -0.030547), "pos": Vector3(-0.000136, 0.778898, 0.305320)},
	"DEF-tongue.002": {"rot": Quaternion(0.898973, -0.423524, -0.111276, 0.009651), "pos": Vector3(0.007794, 0.773636, 0.340489)},
	"DEF-upper_arm.L": {"rot": Quaternion(0.131007, 0.022659, -0.796334, 0.590064), "pos": Vector3(0.179805, 0.729970, 0.461147)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(0.024130, 0.163731, -0.779646, 0.603955), "pos": Vector3(0.205895, 0.626397, 0.431259)},
	"DEF-upper_arm.R": {"rot": Quaternion(0.012614, 0.012435, 0.912808, -0.408004), "pos": Vector3(-0.155118, 0.723794, 0.522765)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(0.088525, -0.237546, -0.881459, 0.398453), "pos": Vector3(-0.158750, 0.641019, 0.448574)},
}

## Postura base da pose: {osso: {"rot": Quaternion, "pos": Vector3}} em
## espaco do esqueleto. O palco converte para pose local (via matriz de
## mundo -> pose local, usando a hierarquia do Godot) e aplica com
## set_bone_pose_rotation/position.
func base_pose() -> Dictionary:
	return BASE_POSE
func frame_for_time(seconds: float) -> float:
	return FOCUS_START_FRAME + seconds * FPS


## O corpo está parado em todo o foco; só o fluido anima.
func is_frozen(_frame: float) -> bool:
	return true


## O fluido (`cum.001`) existe de f779 a f839, em três ondas.
func is_ejaculating(frame: float) -> bool:
	return frame >= FLUID_START_FRAME and frame <= FLUID_END_FRAME


func fluid_waves() -> Array:
	return FLUID_WAVES.duplicate(true)


func fluid_wave_count() -> int:
	return FLUID_WAVE_COUNT


## Fração de uma onda (0..1): 0 antes do início, cresce até cheia
## (`full`), segura em 1 até o fim.
func wave_amount(wave_index: int, frame: float) -> float:
	if wave_index < 0 or wave_index >= FLUID_WAVES.size():
		return 0.0
	var w: Dictionary = FLUID_WAVES[wave_index]
	var start: float = float(w["start"])
	var full: float = float(w["full"])
	var end: float = float(w["end"])
	if frame < start:
		return 0.0
	if frame >= end:
		return 1.0
	if frame < full:
		return clampf((frame - start) / maxf(full - start, 1.0), 0.0, 1.0)
	return 1.0


## Quantidade total de fluido (0..1): soma das três ondas, cada uma
## 0..1, normalizada por 3. Cresce em três degraus (f779–796,
## f800–820, f820–839), como no desenho.
func fluid_amount(frame: float) -> float:
	var total := 0.0
	for i in FLUID_WAVES.size():
		total += wave_amount(i, frame)
	return total / float(FLUID_WAVE_COUNT)


## Quantas ondas já começaram neste frame.
func waves_started(frame: float) -> int:
	var n := 0
	for w in FLUID_WAVES:
		if frame >= float(w["start"]):
			n += 1
	return n


## Cor alvo do fluido: branco opaco, como o desenho do amplected.
func fluid_color() -> Color:
	return FLUID_COLOR


func fluid_gloss() -> float:
	return FLUID_GLOSS


## Gozar dentro (vaginal): o fluido entra na vagina, fica dentro
## como estado do loop e depois vaza/escorre por gravidade (coxas
## internas, lençol), fazendo poça e estrias. Frações por segundo.
func inside_vaginal_leak_rate() -> float:
	return INSIDE_LEAK_RATE


func inside_vaginal_drip_rate() -> float:
	return INSIDE_DRIP_RATE


func pool_grow_rate() -> float:
	return POOL_GROW_RATE


## Gozar dentro (oral): o mesmo estado do loop na boca — o fluido
## entra, fica dentro e depois escorre/goteja (boca, queixo, peito).
## Usa as mesmas taxas do vaginal; a zona muda só o ponto de
## vazamento (âncora oral em vez da vaginal).
func inside_oral_leak_rate() -> float:
	return INSIDE_LEAK_RATE


func inside_oral_drip_rate() -> float:
	return INSIDE_DRIP_RATE


## Modo do fluido para uma zona e um engajamento da peça:
## "inside" (peça engajada na zona — o fluido vai para dentro e
## depois vaza por gravidade) ou "outside" (peça fora — o fluido é
## depositado na superfície, faz poça e estrias).
func fluid_mode(zone: String, piece_engaged: bool) -> String:
	if piece_engaged and (zone == "vaginal" or zone == "oral"):
		return "inside"
	return "outside"


func describe() -> String:
	return "cum: reclinada/supina vaginal (f740-840), corpo parado, fluido em 3 ondas f779-839, saco sem contracao"
