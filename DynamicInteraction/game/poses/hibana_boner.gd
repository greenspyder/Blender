extends RefCounted
## Menu V2 — pose `boner` (erecao / thrust vaginal).
##
## A Hibana na posicao do `hibana_boner.blend`: quadril em thrust com
## ciclo de 40 frames e o penis ereto (`penis.001`) balancando com a
## haste. A personagem age exatamente como no render nos frames de
## foco (200–400).
##
## Dados medidos no `hibana_boner.blend` (nao copiar de outra
## personagem nem de outra pose):
## - Cena: frames 200–400 (atual 275). Marcadores: F_200 (200),
##   F_210 (220), F_240 (240). Acao da personagem `kat.001` (rig.002,
##   927 ossos, 405 ossos com keyframes), range 1–410.
## - `body.011`: armature `rig.002`, SEM shape keys.
## - Ciclo de thrust: picos do quadril em 220, 260, 300, 340, 380 —
##   periodo de 40 frames (0,6 Hz a 24 fps, periodo 1,667 s), o mesmo
##   do ride. O thrust e dirigido pelo quadril.
## - Quadril (`hips`, F-Curve local): rotX 13,94 deg, locZ 61,3 mm,
##   locY 12,6 mm, locX 4,1 mm. Assinatura de thrust quase identica a
##   do ride (rotX 13,9 deg, locZ 51 mm) — por isso o enquadramento
##   reusa a estacao traseira/vaginal do ride.
## - Peitos (`DEF-breast.L/R`), nadegas (`DEF-ass.L/R`), maxilar
##   (`jaw_master`, `DEF-jaw`) e pelve (`DEF-pelvis.L/R`): SEM
##   keyframes neste arquivo (0,00 em todos os canais). Nao ha jiggle
##   independente keyframed aqui — peitos e nadegas so acompanham o
##   corpo passivamente (via constraints). Diferente do ride, onde
##   `DEF-breast`/`DEF-ass` sao keyframed com balanco proprio. Nao
##   inventar jiggle nesta pose.
## - Penis: `penis.001` presente, `RIG-Armature.001`, acao
##   `RIG-Armature.001Action` (2–401). Ossos keyframed: `Bone`,
##   `Bone.001`, `Bone.002`, `root`, `tweak_Bone`, `tweak_Bone.001`,
##   `tweak_Bone.002`, `tweak_Bone.003`. Haste (rotX, F-Curve local):
##   `Bone` 51,71 deg, `Bone.002` 37,40 deg, `Bone.001` 25,98 deg —
##   a haste balanca bastante (base ~52 deg, afinando para ~26 deg
##   na ponta). `root` e os `tweak_*` estao parados no foco (0,00).
##   O pico de fase do balanco da haste nao foi medido separadamente;
##   ele e dirigido em fase com o thrust (pico em 220), melhor leitura
##   disponivel — o penis e a personagem compartilham a mesma janela
##   de acao e o mesmo ciclo.
## - Fluido: `cum.001` AUSENTE neste arquivo — nao ha fluido no boner.
##   Nao inventar fluido aqui.
## - Lineart: objeto `GPencil` presente na colecao `lineart` (0 tracos
##   guardados; os modificadores Line Art geram ao vivo, como no base).
##   A lineart bakada do agente 3 segue o rig.
## - Ha um segundo penis no arquivo (`penis.005` + `RIG-Armature.003`)
##   que NAO e o do boner. O do boner e `penis.001`/`RIG-Armature.001`.
##
## Enquadramento: a pose reusa a estacao traseira legada (mesma do ride,
## `sex_positions.gd` "rear") — o thrust e vaginal e a assinatura do
## quadril bate com a do ride. A postura-base do corpo (em pe, ajoelhada,
## deitada) nao foi medida osso a osso; so os canais desta pose (quadril,
## haste) foram medidos. A estacao e o enquadramento de thrust, nao uma
## camera medida no arquivo.

const ID := "boner"
const DISPLAY_NAME := "Boner"
const SOURCE_BLEND := "blender-models/hibana_boner.blend"

## Perfil e modelo da personagem (totalmente Hibana — sem escolha).
const PROFILE_PATH := "res://rig/hibana.tres"
const MODEL_PATH := "res://assets/hibana.glb"
const SKELETON_PATH := "ArmatureHibana/Skeleton3D"

## Peca global nova (agente 2) e lineart (agente 3).
const PIECE_PATH := "res://assets/penis_hibana.glb"
const LINEART_PATH := "res://assets/hibana_lineart.glb"
## Camera do par (Menu V2): olho e alvo em coordenadas Godot, medidos a
## partir da Dolly_Camera do .blend (direcao do render) e dos limites do
## par no palco (Hibana + masculino no quadro, com margem).
const CAMERA_EYE := Vector3(1.529, 1.102, 1.373)
const CAMERA_LOOK := Vector3(-0.129, 0.367, 0.128)


func camera_eye() -> Vector3:
	return CAMERA_EYE


func camera_look() -> Vector3:
	return CAMERA_LOOK


## Linha do tempo do source (frames do Blender, 24 fps).
const FPS := 24.0
const FOCUS_START_FRAME := 200
const FOCUS_END_FRAME := 400
const CYCLE_FRAMES := 40.0
const CYCLE_HZ := 0.6
const CYCLE_PERIOD := 1.0 / CYCLE_HZ
## Primeiro pico do ciclo medido (quadril locZ e rotQ-X).
const CYCLE_PEAK_FRAME := 220.0

## Quadril (faixa medida, F-Curve local de `hips`, frames 200–400).
## Amplitude = metade da faixa (o valor senoidal oscila em torno da media).
const HIPS_ROTX_RANGE_DEG := 13.94
const HIPS_LOCZ_RANGE_MM := 61.3
const HIPS_LOCY_RANGE_MM := 12.6
const HIPS_LOCX_RANGE_MM := 4.1

## Haste do penis (faixa medida, F-Curve local, frames 200–400).
const SHAFT_BONE_ROTX_RANGE_DEG := 51.71
const SHAFT_BONE_002_ROTX_RANGE_DEG := 37.40
const SHAFT_BONE_001_ROTX_RANGE_DEG := 25.98

## Crescimento da peca (erecao): escala do osso `root` da peca medida no
## `hibana_boner.blend` (acao `RIG-Armature.001Action`, F-curves
## `pose.bones["root"].scale`). A peca cresce de murcha para ereta nos
## frames 1-200 (8,29 s a 24 fps) e fica ereta depois (frames 200-401,
## escala constante). Valores absolutos no Blender (root): f1 (1.142719,
## 1.060197, 1.060405); f200 (1.616018, 1.499318, 1.499611) — crescimento
## de ~41% em todas as dimensoes. Escala de repouso do `root` no GLB:
## 0,92734 (uniforme; = Blender f230 / PENIS_BASE_POSE). Abaixo, a escala
## DELTA (Blender / 0,92734), que e a que o palco aplica. Chave:
## [tempo_s, sx, sy, sz]; tempo = (frame - 1) / 24.
const PIECE_GROWTH_KEYS := [
	[0.000, 1.23226, 1.14327, 1.14349],
	[0.375, 1.23469, 1.14553, 1.14575],
	[1.208, 1.25999, 1.16900, 1.16923],
	[2.042, 1.30770, 1.21326, 1.21350],
	[3.292, 1.40747, 1.30583, 1.30609],
	[4.125, 1.48359, 1.37644, 1.37671],
	[4.958, 1.56002, 1.44735, 1.44763],
	[6.208, 1.66144, 1.54146, 1.54176],
	[7.458, 1.72808, 1.60328, 1.60359],
	[8.292, 1.74264, 1.61679, 1.61711],
]
const PIECE_GROWTH_DURATION := 8.292

## Peitos, nadegas e maxilar NAO tem keyframes neste arquivo — seguem o
## corpo passivamente. Declarado para ninguem inventar jiggle ou boca aqui.
const BREAST_JIGGLE := false
const ASS_JIGGLE := false
const JAW_MOTION := false

## Sem fluido neste arquivo (`cum.001` ausente).
const HAS_FLUID := false

## Ancora da zona de thrust (vaginal, como no ride).
const ANCHOR_KIND := "vaginal"

## Enquadramento da estacao traseira legada (S25, `sex_positions.gd`).
const STATION := {
	"name": "Boner",
	"primary": "vaginal",
	"base": 6,
	"zoom": 1.0,
	"reach": 0.60,
	"height": 0.10,
	"floor": 0.10,
	"push": 0.090,
	"pull": 0.50,
	"shift": 0.03,
	"face": "back",
	"pose": "rear",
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


## A pose tem movimento (thrust do quadril + balanco da haste).
func has_motion() -> bool:
	return true


## A lineart alinha nesta pose; ela deve ser mostrada.
func lineart_visible() -> bool:
	return true


## Peitos, nadegas e maxilar nao tem movimento proprio nesta pose.
func breast_jiggle() -> bool:
	return BREAST_JIGGLE


func ass_jiggle() -> bool:
	return ASS_JIGGLE


func jaw_motion() -> bool:
	return JAW_MOTION


## Sem fluido neste arquivo.
func has_fluid() -> bool:
	return HAS_FLUID


## Enquadramento (mesmas chaves do `POSITIONS` de `sex_positions.gd`).
func station_spec() -> Dictionary:
	return STATION.duplicate()


## Coloca a personagem na pose: na origem, de frente para +Z (a frente
## da malha), sem rotacao. A postura-base do corpo do `hibana_boner`
## nao foi medida osso a osso — so os canais desta pose (quadril, haste)
## foram medidos; o runtime aplica a base da estacao (`sex_positions.gd`).
## Postura base medida no Blender (frame 230, meio do foco 220-260),
## Delta sobre o repouso do GLB (tentativa delta): a malha do GLB e a forma do frame 2; a pose absoluta aplicava a deformacao duas vezes. Frame 230 = neutro do ciclo (fase 0,25, cos=0: os canais de movimento sao zero na base, entao base+movimento reproduz o Blender).
## no espaco do esqueleto Godot (rot como Quaternion, pos como Vector3).
## Conversao CORRIGIDA: local = G[pai Godot]^-1 * G[osso], com o offset
## de cena removido so por translacao e a raiz Godot em repouso como pai
## do DEF-spine; um unico frame (nao media) para a hierarquia ficar
## consistente; ordem (w,x,y,z) do construtor mathutils corrigida.
## O palco aplica antes do movimento; o quadril soma POR CIMA desta
## postura (nao por cima da T-pose).
## Postura base ABSOLUTA (metodo bind): locais absolutos do Blender
## (frame da pose) sobre a malha de bind do GLB novo; 228 ossos
## (177 DEF + 4 breast + ORG/MCH ancestrais da cadeia Blender; ass: +root).
const BASE_POSE := {
	"DEF-ass.L": {"rot": Quaternion(-0.353865, 0.419029, -0.555676, 0.624835), "pos": Vector3(-0.217479, 0.668850, -0.188774), "scale": Vector3(0.930736, 0.921721, 0.930120)},
	"DEF-ass.R": {"rot": Quaternion(0.617122, 0.516932, 0.421761, 0.417205), "pos": Vector3(-0.047609, 0.632605, 0.118776), "scale": Vector3(0.930953, 0.921976, 0.929652)},
	"DEF-breast.L": {"rot": Quaternion(0.431726, -0.605509, 0.310028, -0.592328), "pos": Vector3(0.554228, 0.456661, -0.619588), "scale": Vector3(0.999557, 1.000631, 0.999812)},
	"DEF-breast.R": {"rot": Quaternion(0.442933, -0.612444, 0.285504, -0.589245), "pos": Vector3(0.350447, 0.271753, -0.740600), "scale": Vector3(0.999530, 1.000631, 0.999840)},
	"DEF-brow.B.L": {"rot": Quaternion(-0.258995, -0.153814, 0.745137, 0.595007), "pos": Vector3(-0.719070, -0.941940, 0.142236), "scale": Vector3(0.999993, 1.000013, 0.999994)},
	"DEF-brow.B.L.001": {"rot": Quaternion(-0.229550, 0.003133, 0.013944, 0.973192), "pos": Vector3(-0.000393, 0.030899, -0.000834), "scale": Vector3(1.000007, 0.999989, 1.000004)},
	"DEF-brow.B.L.002": {"rot": Quaternion(-0.258750, 0.007960, 0.051261, 0.964550), "pos": Vector3(-0.000410, 0.032176, -0.000530), "scale": Vector3(0.999997, 1.000005, 0.999997)},
	"DEF-brow.B.L.003": {"rot": Quaternion(-0.197354, 0.004238, 0.070542, 0.977782), "pos": Vector3(-0.000260, 0.018549, 0.000207), "scale": Vector3(1.000004, 0.999994, 1.000003)},
	"DEF-brow.B.L.004": {"rot": Quaternion(-0.857354, -0.342415, 0.374618, -0.085776), "pos": Vector3(-0.747987, -0.973577, 0.063036), "scale": Vector3(1.000001, 0.999998, 1.000001)},
	"DEF-brow.B.R": {"rot": Quaternion(0.711046, -0.597588, -0.274570, 0.248823), "pos": Vector3(-0.737227, -0.956556, -0.082284), "scale": Vector3(0.999997, 1.000007, 0.999996)},
	"DEF-brow.B.R.001": {"rot": Quaternion(-0.229538, -0.003130, -0.013934, 0.973195), "pos": Vector3(0.000539, 0.030712, -0.000813), "scale": Vector3(1.000003, 0.999997, 1.000001)},
	"DEF-brow.B.R.002": {"rot": Quaternion(-0.258766, -0.007961, -0.051269, 0.964546), "pos": Vector3(0.000606, 0.032070, -0.000697), "scale": Vector3(0.999999, 1.000002, 0.999999)},
	"DEF-brow.B.R.003": {"rot": Quaternion(-0.197347, -0.004238, -0.070541, 0.977783), "pos": Vector3(0.000361, 0.018632, 0.000093), "scale": Vector3(0.999997, 1.000006, 0.999997)},
	"DEF-brow.B.R.004": {"rot": Quaternion(-0.283924, -0.053722, 0.887348, -0.359325), "pos": Vector3(-0.752775, -0.977429, 0.003848), "scale": Vector3(0.999998, 1.000002, 0.999998)},
	"DEF-brow.T.L": {"rot": Quaternion(0.381883, -0.821602, 0.135997, 0.400799), "pos": Vector3(-0.685953, -0.951699, 0.143724), "scale": Vector3(1.000000, 0.999999, 1.000001)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.623326, -0.457796, 0.633944, 0.001820), "pos": Vector3(-0.730494, -0.905998, 0.148284), "scale": Vector3(0.999999, 1.000001, 1.000000)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.220140, -0.002709, 0.256121, 0.941240), "pos": Vector3(0.000905, 0.080533, 0.003277), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.L.003": {"rot": Quaternion(0.307860, -0.137649, 0.819460, -0.463423), "pos": Vector3(-0.774822, -0.973906, 0.062895), "scale": Vector3(1.000001, 0.999998, 1.000001)},
	"DEF-brow.T.R": {"rot": Quaternion(0.109115, -0.310045, 0.396508, 0.857174), "pos": Vector3(-0.704625, -0.966729, -0.087159), "scale": Vector3(1.000001, 0.999998, 1.000001)},
	"DEF-brow.T.R.001": {"rot": Quaternion(0.647486, 0.075280, 0.571657, 0.498300), "pos": Vector3(-0.749890, -0.921610, -0.091560), "scale": Vector3(0.999999, 1.000001, 0.999999)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.220140, 0.002709, -0.256122, 0.941240), "pos": Vector3(-0.001036, 0.080410, 0.003751), "scale": Vector3(0.999999, 1.000002, 0.999999)},
	"DEF-brow.T.R.003": {"rot": Quaternion(0.829471, 0.492307, 0.212256, 0.156715), "pos": Vector3(-0.779268, -0.977485, 0.007902), "scale": Vector3(1.000002, 0.999997, 1.000001)},
	"DEF-cheek.B.L": {"rot": Quaternion(0.134022, -0.687689, -0.432917, 0.567190), "pos": Vector3(-0.661843, -1.062110, 0.064180), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.652891, 0.000207, 0.079146, 0.753306), "pos": Vector3(-0.001981, 0.105332, 0.002752), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-cheek.B.R": {"rot": Quaternion(-0.466776, -0.502538, 0.204723, 0.698330), "pos": Vector3(-0.666821, -1.066117, 0.002621), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.652891, -0.000207, -0.079145, 0.753306), "pos": Vector3(0.002006, 0.105494, 0.003532), "scale": Vector3(1.000000, 1.000001, 0.999999)},
	"DEF-cheek.T.L": {"rot": Quaternion(0.967017, 0.030160, 0.158757, -0.196890), "pos": Vector3(-0.685953, -0.951699, 0.143724), "scale": Vector3(1.000002, 0.999996, 1.000002)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.367914, 0.008668, 0.499024, 0.784563), "pos": Vector3(-0.000019, 0.071356, -0.002105), "scale": Vector3(1.000002, 0.999997, 1.000001)},
	"DEF-cheek.T.R": {"rot": Quaternion(0.234003, 0.258770, 0.936536, -0.034372), "pos": Vector3(-0.704625, -0.966729, -0.087159), "scale": Vector3(1.000001, 0.999999, 1.000001)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.367915, -0.008668, -0.499026, 0.784561), "pos": Vector3(-0.000032, 0.071698, -0.001763), "scale": Vector3(1.000001, 0.999996, 1.000001)},
	"DEF-chin": {"rot": Quaternion(-0.246376, 0.438359, 0.519190, 0.691073), "pos": Vector3(-0.604754, 0.890719, 0.645578), "scale": Vector3(0.999997, 1.000006, 0.999997)},
	"DEF-chin.001": {"rot": Quaternion(-0.531572, -0.000000, -0.000001, 0.847013), "pos": Vector3(-0.000057, 0.020139, 0.000719), "scale": Vector3(1.000008, 0.999991, 1.000001)},
	"DEF-chin.L": {"rot": Quaternion(-0.487964, 0.002501, 0.271545, 0.829547), "pos": Vector3(0.002184, 0.084488, -0.001692), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-chin.R": {"rot": Quaternion(-0.487964, -0.002500, -0.271545, 0.829547), "pos": Vector3(-0.002081, 0.084965, -0.001336), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-ear.L": {"rot": Quaternion(0.436116, -0.539478, 0.253623, 0.674123), "pos": Vector3(-0.565525, -1.004407, 0.248117), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L.001": {"rot": Quaternion(0.213042, -0.512990, -0.109118, 0.824346), "pos": Vector3(-0.598316, -0.981848, 0.260469), "scale": Vector3(0.999999, 1.000000, 0.999999)},
	"DEF-ear.L.002": {"rot": Quaternion(0.249567, 0.234183, 0.646240, -0.682091), "pos": Vector3(-0.599722, -0.955844, 0.273110), "scale": Vector3(1.000002, 0.999993, 1.000003)},
	"DEF-ear.L.003": {"rot": Quaternion(-0.535832, 0.003537, -0.193023, 0.821957), "pos": Vector3(0.001014, 0.036600, -0.000021), "scale": Vector3(0.999997, 1.000000, 1.000003)},
	"DEF-ear.L.004": {"rot": Quaternion(0.610108, -0.324475, 0.712502, 0.121757), "pos": Vector3(-0.551218, -0.983156, 0.256701), "scale": Vector3(1.000001, 0.999997, 1.000001)},
	"DEF-ear.R": {"rot": Quaternion(0.124605, -0.628140, 0.368066, 0.674123), "pos": Vector3(-0.597787, -0.839853, -0.241496), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R.001": {"rot": Quaternion(-0.271272, -0.732721, 0.193629, 0.593329), "pos": Vector3(-0.623190, -0.809085, -0.253935), "scale": Vector3(1.000001, 0.999997, 1.000001)},
	"DEF-ear.R.002": {"rot": Quaternion(0.786643, 0.559111, 0.181735, -0.188572), "pos": Vector3(-0.618431, -0.785942, -0.270900), "scale": Vector3(1.000001, 0.999999, 1.000000)},
	"DEF-ear.R.003": {"rot": Quaternion(-0.535836, -0.003536, 0.193027, 0.821954), "pos": Vector3(-0.000824, 0.036460, -0.000240), "scale": Vector3(0.999998, 1.000005, 0.999998)},
	"DEF-ear.R.004": {"rot": Quaternion(0.698348, -0.168495, 0.496977, 0.486759), "pos": Vector3(-0.579247, -0.826043, -0.255432), "scale": Vector3(0.999999, 1.000002, 0.999999)},
	"DEF-eye.L": {"rot": Quaternion(0.317114, -0.322123, 0.584152, -0.674123), "pos": Vector3(0.684492, -0.077378, -1.034459), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-eye.R": {"rot": Quaternion(0.260223, -0.299202, 0.623154, -0.674123), "pos": Vector3(0.718269, -0.127775, -0.946805), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-eye_iris.L": {"rot": Quaternion(0.000000, -0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000103, 0.033181, -0.001977), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-eye_iris.R": {"rot": Quaternion(-0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(0.000128, 0.033184, -0.001964), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-eye_master.L": {"rot": Quaternion(-0.331483, 0.310054, -0.582704, 0.674123), "pos": Vector3(0.687196, -0.041461, -1.034729), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_master.R": {"rot": Quaternion(-0.246297, 0.313567, -0.621749, 0.674123), "pos": Vector3(0.711818, -0.155942, -0.947457), "scale": Vector3(1.000001, 1.000000, 1.000001)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.128512, -0.012000, -0.044916, 0.990618), "pos": Vector3(0.001145, 0.070070, 0.001136), "scale": Vector3(1.000001, 0.999999, 1.000000)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.128512, 0.012001, 0.044915, 0.990618), "pos": Vector3(0.000872, 0.067607, -0.002400), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-f_index.02.L": {"rot": Quaternion(0.111573, 0.001199, -0.015073, 0.993641), "pos": Vector3(0.001122, 0.050431, -0.000056), "scale": Vector3(1.000000, 1.001466, 0.998536)},
	"DEF-f_index.02.R": {"rot": Quaternion(-0.129236, -0.004590, 0.014418, 0.991498), "pos": Vector3(-0.000332, 0.048035, -0.000418), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-f_index.03.L": {"rot": Quaternion(0.230344, 0.009457, 0.007019, 0.973038), "pos": Vector3(0.000394, 0.027819, -0.000323), "scale": Vector3(1.000007, 1.003646, 0.996361)},
	"DEF-f_index.03.R": {"rot": Quaternion(-0.007836, -0.007365, -0.008969, 0.999902), "pos": Vector3(-0.000077, 0.026873, -0.000973), "scale": Vector3(1.000001, 0.999998, 1.000000)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.063700, -0.070811, 0.057247, 0.993806), "pos": Vector3(0.002315, 0.071561, -0.000096), "scale": Vector3(1.000000, 0.999998, 1.000000)},
	"DEF-f_middle.01.R": {"rot": Quaternion(0.063701, 0.070811, -0.057247, 0.993806), "pos": Vector3(-0.000531, 0.067975, -0.002209), "scale": Vector3(0.999999, 1.000000, 1.000001)},
	"DEF-f_middle.02.L": {"rot": Quaternion(0.128645, 0.025115, -0.027891, 0.990980), "pos": Vector3(0.001203, 0.059841, 0.000071), "scale": Vector3(1.000001, 1.000929, 0.999075)},
	"DEF-f_middle.02.R": {"rot": Quaternion(-0.112145, -0.031156, 0.021045, 0.992980), "pos": Vector3(0.000009, 0.057198, -0.000848), "scale": Vector3(1.000001, 1.000000, 0.999999)},
	"DEF-f_middle.03.L": {"rot": Quaternion(0.221069, -0.025533, 0.009905, 0.974873), "pos": Vector3(0.000247, 0.025064, -0.000224), "scale": Vector3(1.000021, 1.003101, 0.996885)},
	"DEF-f_middle.03.R": {"rot": Quaternion(-0.017633, 0.027135, -0.003598, 0.999470), "pos": Vector3(0.000046, 0.024249, -0.000897), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(0.032005, -0.063840, 0.147957, 0.986412), "pos": Vector3(0.003229, 0.073574, -0.000229), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(0.032005, 0.063840, -0.147957, 0.986412), "pos": Vector3(-0.001794, 0.069255, -0.001015), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(0.119283, -0.029264, 0.050610, 0.991138), "pos": Vector3(0.000829, 0.044223, 0.000151), "scale": Vector3(1.000001, 1.000614, 0.999389)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(-0.121127, 0.039979, -0.042275, 0.990930), "pos": Vector3(0.000103, 0.042348, -0.000701), "scale": Vector3(1.000000, 0.999993, 1.000000)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(0.212480, -0.030584, 0.021520, 0.976450), "pos": Vector3(0.000027, 0.019593, 0.000039), "scale": Vector3(1.000173, 1.002433, 0.997404)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(-0.026354, 0.034491, -0.013980, 0.998960), "pos": Vector3(0.000304, 0.019085, -0.000787), "scale": Vector3(1.000000, 1.000006, 0.999999)},
	"DEF-f_ring.01.L": {"rot": Quaternion(0.041020, -0.007550, 0.118805, 0.992041), "pos": Vector3(0.003051, 0.073068, -0.000504), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-f_ring.01.R": {"rot": Quaternion(0.041020, 0.007550, -0.118805, 0.992041), "pos": Vector3(-0.001326, 0.068974, -0.001624), "scale": Vector3(1.000001, 0.999998, 1.000000)},
	"DEF-f_ring.02.L": {"rot": Quaternion(0.119551, -0.000565, 0.006797, 0.992805), "pos": Vector3(0.001166, 0.060080, 0.000240), "scale": Vector3(1.000001, 1.000508, 0.999493)},
	"DEF-f_ring.02.R": {"rot": Quaternion(-0.121369, 0.001798, -0.006545, 0.992584), "pos": Vector3(0.000149, 0.057561, -0.001048), "scale": Vector3(0.999999, 1.000004, 1.000000)},
	"DEF-f_ring.03.L": {"rot": Quaternion(0.221930, -0.061541, 0.018837, 0.972936), "pos": Vector3(0.000163, 0.023686, -0.000061), "scale": Vector3(1.000209, 1.002754, 0.997043)},
	"DEF-f_ring.03.R": {"rot": Quaternion(-0.016412, 0.064039, -0.003846, 0.997805), "pos": Vector3(0.000214, 0.023044, -0.000969), "scale": Vector3(1.000001, 0.999998, 0.999999)},
	"DEF-foot.L": {"rot": Quaternion(0.950063, -0.154716, -0.089322, -0.255862), "pos": Vector3(-0.000942, 0.255925, 0.000176), "scale": Vector3(0.986521, 1.171660, 1.036518)},
	"DEF-foot.R": {"rot": Quaternion(0.927394, 0.235562, -0.055482, -0.285258), "pos": Vector3(0.001229, 0.256200, 0.000154), "scale": Vector3(1.041079, 1.112113, 1.046899)},
	"DEF-forearm.L": {"rot": Quaternion(0.733133, 0.001656, 0.006925, 0.680048), "pos": Vector3(0.000462, 0.121284, -0.000010), "scale": Vector3(0.934938, 0.792201, 1.357761)},
	"DEF-forearm.L.001": {"rot": Quaternion(-0.005306, -0.201874, 0.002165, 0.979395), "pos": Vector3(-0.000312, 0.089139, 0.002386), "scale": Vector3(1.024661, 0.999471, 0.975259)},
	"DEF-forearm.R": {"rot": Quaternion(0.054363, -0.010629, -0.004142, 0.998456), "pos": Vector3(0.000010, 0.122593, 0.000220), "scale": Vector3(0.999998, 0.999998, 0.999998)},
	"DEF-forearm.R.001": {"rot": Quaternion(0.000000, -0.104241, -0.000000, 0.994552), "pos": Vector3(-0.000141, 0.096079, -0.001568), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.L": {"rot": Quaternion(0.074073, -0.035743, 0.910456, -0.405347), "pos": Vector3(-0.803438, -0.944503, 0.067582), "scale": Vector3(1.000000, 1.000002, 1.000000)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.192871, -0.041261, 0.919113, -0.341070), "pos": Vector3(-0.793423, -0.928316, 0.108270), "scale": Vector3(1.000003, 0.999993, 1.000004)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.441337, 0.152867, 0.782276, -0.412186), "pos": Vector3(-0.755614, -0.883713, 0.152137), "scale": Vector3(1.000000, 0.999999, 1.000001)},
	"DEF-forehead.R": {"rot": Quaternion(0.908966, 0.410963, -0.023356, 0.065922), "pos": Vector3(-0.808633, -0.948683, 0.003349), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.R.001": {"rot": Quaternion(0.926301, 0.355457, 0.098490, 0.076919), "pos": Vector3(-0.805430, -0.937981, -0.040193), "scale": Vector3(1.000004, 0.999992, 1.000004)},
	"DEF-forehead.R.002": {"rot": Quaternion(0.822294, 0.428098, 0.351338, -0.130870), "pos": Vector3(-0.775585, -0.899788, -0.094810), "scale": Vector3(1.000001, 0.999999, 1.000001)},
	"DEF-hand.L": {"rot": Quaternion(-0.163524, -0.197126, -0.211453, 0.943233), "pos": Vector3(0.001197, 0.089155, 0.003243), "scale": Vector3(0.998531, 0.998531, 0.998531)},
	"DEF-hand.R": {"rot": Quaternion(0.512583, -0.104683, -0.636786, 0.566395), "pos": Vector3(-0.000462, 0.096110, -0.001505), "scale": Vector3(0.992103, 1.019343, 0.994484)},
	"DEF-jaw": {"rot": Quaternion(-0.012860, 0.581171, 0.352077, 0.733564), "pos": Vector3(-0.575473, 0.843844, 0.620906), "scale": Vector3(1.000000, 1.000000, 0.999999)},
	"DEF-jaw.L": {"rot": Quaternion(0.581896, 0.580580, -0.022988, 0.569030), "pos": Vector3(-0.639128, 0.809981, 0.451922), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw.L.001": {"rot": Quaternion(-0.300644, 0.000699, 0.160882, 0.940069), "pos": Vector3(0.000320, 0.062320, -0.003547), "scale": Vector3(0.999999, 0.999999, 1.000000)},
	"DEF-jaw.R": {"rot": Quaternion(0.355578, 0.737761, -0.214243, 0.532329), "pos": Vector3(-0.659133, 0.684704, 0.665816), "scale": Vector3(1.000000, 1.000001, 0.999999)},
	"DEF-jaw.R.001": {"rot": Quaternion(-0.300644, -0.000699, -0.160883, 0.940069), "pos": Vector3(0.000137, 0.062689, -0.003533), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-jaw_master": {"rot": Quaternion(0.289554, 0.674492, 0.082322, 0.674123), "pos": Vector3(-0.649131, 0.747343, 0.558869), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.L": {"rot": Quaternion(-0.125300, -0.145548, 0.260910, 0.946066), "pos": Vector3(0.704327, -0.055240, -1.070839), "scale": Vector3(1.000023, 0.999956, 1.000023)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.106858, -0.017451, -0.129197, 0.985690), "pos": Vector3(0.000043, 0.009097, -0.000296), "scale": Vector3(0.999966, 1.000069, 0.999965)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.244340, -0.025402, -0.152471, 0.957291), "pos": Vector3(0.000021, 0.011824, -0.000172), "scale": Vector3(1.000006, 0.999992, 1.000001)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.022247, -0.014029, -0.329845, 0.943669), "pos": Vector3(0.000173, 0.013703, 0.000286), "scale": Vector3(1.000002, 0.999990, 1.000009)},
	"DEF-lid.B.R": {"rot": Quaternion(-0.180208, -0.220042, 0.940029, 0.188287), "pos": Vector3(0.730679, -0.134560, -0.978708), "scale": Vector3(0.999991, 1.000021, 0.999989)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.106857, 0.017453, 0.129184, 0.985692), "pos": Vector3(-0.000080, 0.009022, -0.000295), "scale": Vector3(1.000014, 0.999970, 1.000014)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.244349, 0.025401, 0.152476, 0.957287), "pos": Vector3(-0.000117, 0.011772, -0.000146), "scale": Vector3(0.999988, 1.000022, 0.999991)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.022238, 0.014026, 0.329831, 0.943674), "pos": Vector3(-0.000282, 0.013739, 0.000301), "scale": Vector3(1.000019, 0.999954, 1.000027)},
	"DEF-lid.T.L": {"rot": Quaternion(0.395206, 0.153001, -0.717403, 0.552934), "pos": Vector3(0.700271, -0.017816, -1.060395), "scale": Vector3(0.999978, 1.000047, 0.999978)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.143591, 0.034859, -0.359381, 0.921418), "pos": Vector3(-0.000134, 0.010304, 0.000432), "scale": Vector3(1.000003, 0.999968, 1.000028)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.170141, 0.033699, -0.199030, 0.964523), "pos": Vector3(0.000181, 0.015261, 0.000216), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.245829, 0.000165, -0.316593, 0.916153), "pos": Vector3(0.000079, 0.010464, -0.000129), "scale": Vector3(1.000011, 0.999980, 1.000008)},
	"DEF-lid.T.R": {"rot": Quaternion(-0.033465, -0.413138, -0.532025, 0.738341), "pos": Vector3(0.731749, -0.173340, -0.973697), "scale": Vector3(0.999954, 1.000091, 0.999955)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.143590, -0.034860, 0.359378, 0.921420), "pos": Vector3(0.000181, 0.010233, 0.000383), "scale": Vector3(1.000000, 0.999951, 1.000048)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.170139, -0.033700, 0.199037, 0.964521), "pos": Vector3(-0.000292, 0.015184, 0.000232), "scale": Vector3(1.000002, 0.999997, 1.000001)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.245834, -0.000165, 0.316594, 0.916152), "pos": Vector3(-0.000162, 0.010498, -0.000095), "scale": Vector3(0.999994, 1.000019, 0.999988)},
	"DEF-lip.B.L": {"rot": Quaternion(-0.343888, -0.677182, 0.526599, 0.381914), "pos": Vector3(-0.663856, 0.887911, 0.638989), "scale": Vector3(1.000005, 0.999990, 1.000005)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.085819, 0.029626, 0.159599, 0.982998), "pos": Vector3(-0.000285, 0.017086, 0.000122), "scale": Vector3(0.999989, 1.000023, 0.999988)},
	"DEF-lip.B.R": {"rot": Quaternion(-0.819774, 0.208449, 0.447579, -0.290158), "pos": Vector3(-0.663856, 0.887911, 0.638989), "scale": Vector3(0.999999, 1.000003, 0.999999)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.085832, -0.029628, -0.159598, 0.982997), "pos": Vector3(0.000287, 0.017143, 0.000267), "scale": Vector3(1.000000, 0.999998, 1.000001)},
	"DEF-lip.T.L": {"rot": Quaternion(-0.404215, -0.760375, 0.451282, 0.234059), "pos": Vector3(-0.680693, 0.884353, 0.635514), "scale": Vector3(0.999996, 1.000009, 0.999995)},
	"DEF-lip.T.L.001": {"rot": Quaternion(0.000440, -0.081714, 0.194742, 0.977445), "pos": Vector3(0.000046, 0.018153, 0.000320), "scale": Vector3(1.000008, 0.999981, 1.000010)},
	"DEF-lip.T.R": {"rot": Quaternion(-0.801220, 0.057153, 0.431166, -0.410946), "pos": Vector3(-0.680693, 0.884353, 0.635514), "scale": Vector3(1.000005, 0.999991, 1.000005)},
	"DEF-lip.T.R.001": {"rot": Quaternion(0.000453, 0.081712, -0.194736, 0.977446), "pos": Vector3(-0.000049, 0.018105, 0.000473), "scale": Vector3(0.999996, 1.000009, 0.999995)},
	"DEF-nose": {"rot": Quaternion(0.717831, 0.185110, 0.653798, -0.151662), "pos": Vector3(-0.738907, -1.005884, 0.034742), "scale": Vector3(1.000002, 0.999996, 1.000001)},
	"DEF-nose.001": {"rot": Quaternion(-0.143641, -0.000000, 0.000000, 0.989630), "pos": Vector3(0.000109, 0.027197, -0.001180), "scale": Vector3(0.999998, 1.000006, 0.999998)},
	"DEF-nose.002": {"rot": Quaternion(0.027539, 0.081852, -0.729098, -0.678939), "pos": Vector3(0.720673, -0.160073, -1.028908), "scale": Vector3(0.999999, 1.000003, 0.999999)},
	"DEF-nose.003": {"rot": Quaternion(0.257620, -0.000000, -0.000001, 0.966246), "pos": Vector3(0.000076, 0.017260, -0.000449), "scale": Vector3(1.000000, 1.000001, 0.999999)},
	"DEF-nose.004": {"rot": Quaternion(0.692430, 0.267488, 0.624634, -0.242535), "pos": Vector3(-0.691311, -1.064804, 0.035415), "scale": Vector3(0.999992, 1.000017, 0.999991)},
	"DEF-nose.L": {"rot": Quaternion(-0.000047, -0.177226, 0.008007, 0.984138), "pos": Vector3(-0.002635, 0.053870, 0.001662), "scale": Vector3(0.999997, 1.000005, 0.999998)},
	"DEF-nose.L.001": {"rot": Quaternion(0.276725, -0.023386, 0.787230, -0.550586), "pos": Vector3(0.687534, -0.143855, -1.014362), "scale": Vector3(0.999999, 1.000001, 0.999999)},
	"DEF-nose.R": {"rot": Quaternion(-0.000047, 0.177226, -0.008007, 0.984138), "pos": Vector3(0.002327, 0.053976, 0.002022), "scale": Vector3(1.000003, 0.999996, 1.000003)},
	"DEF-nose.R.001": {"rot": Quaternion(-0.011439, -0.312506, 0.467657, -0.826744), "pos": Vector3(0.690688, -0.182842, -1.017038), "scale": Vector3(1.000001, 0.999999, 1.000001)},
	"DEF-palm.01.L": {"rot": Quaternion(-0.000000, -0.000001, 0.000000, 1.000000), "pos": Vector3(0.000001, -0.000001, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-palm.01.R": {"rot": Quaternion(0.000000, 0.000001, -0.000000, 1.000000), "pos": Vector3(0.000000, -0.000000, -0.000000), "scale": Vector3(0.999999, 1.000000, 1.000000)},
	"DEF-palm.02.L": {"rot": Quaternion(-0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000000, -0.000001, -0.000000), "scale": Vector3(1.000001, 1.000000, 1.000001)},
	"DEF-palm.02.R": {"rot": Quaternion(-0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, -0.000000), "scale": Vector3(0.999999, 0.999999, 1.000000)},
	"DEF-palm.03.L": {"rot": Quaternion(-0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000000, -0.000001, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.03.R": {"rot": Quaternion(-0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, -0.000001), "scale": Vector3(0.999999, 1.000000, 1.000000)},
	"DEF-palm.04.L": {"rot": Quaternion(0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(0.000001, -0.000001, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.04.R": {"rot": Quaternion(0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(0.000000, -0.000000, -0.000001), "scale": Vector3(0.999999, 1.000000, 1.000001)},
	"DEF-pelvis.L": {"rot": Quaternion(-0.064450, -0.286594, 0.716555, -0.632660), "pos": Vector3(0.209587, -0.185497, -0.478113), "scale": Vector3(0.999159, 1.000800, 1.000044)},
	"DEF-pelvis.R": {"rot": Quaternion(-0.640089, -0.095149, -0.425410, 0.632660), "pos": Vector3(-0.102505, -0.114483, -0.532273), "scale": Vector3(1.000845, 0.999205, 0.999952)},
	"DEF-shin.L": {"rot": Quaternion(0.910917, -0.079055, 0.236828, 0.328472), "pos": Vector3(0.001057, 0.247959, 0.000901), "scale": Vector3(1.112050, 0.810358, 1.109694)},
	"DEF-shin.L.001": {"rot": Quaternion(-0.000201, 0.178923, -0.000533, 0.983863), "pos": Vector3(-0.000569, 0.255928, 0.000343), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shin.R": {"rot": Quaternion(0.866046, 0.163046, -0.355780, 0.311129), "pos": Vector3(-0.000882, 0.248132, 0.001148), "scale": Vector3(1.087534, 0.849366, 1.082643)},
	"DEF-shin.R.001": {"rot": Quaternion(-0.000199, -0.232762, 0.000546, 0.972534), "pos": Vector3(0.000780, 0.256204, 0.000526), "scale": Vector3(0.999999, 1.000000, 0.999999)},
	"DEF-shoulder.L": {"rot": Quaternion(0.316811, 0.328558, -0.599318, 0.657646), "pos": Vector3(0.015671, -0.530434, -0.820607), "scale": Vector3(0.999659, 0.999542, 1.000799)},
	"DEF-shoulder.R": {"rot": Quaternion(-0.316810, -0.328559, -0.599319, 0.657646), "pos": Vector3(0.046393, 0.473397, -0.821883), "scale": Vector3(0.999658, 0.999542, 1.000799)},
	"DEF-spine": {"rot": Quaternion(0.732656, -0.668170, 0.111778, -0.065345), "pos": Vector3(-0.069719, -0.012346, 0.413404), "scale": Vector3(1.086874, 1.073831, 1.073831)},
	"DEF-spine.001": {"rot": Quaternion(-0.292998, -0.001113, -0.004234, 0.956103), "pos": Vector3(0.000000, 0.148367, 0.000000), "scale": Vector3(1.072849, 0.868807, 1.072849)},
	"DEF-spine.002": {"rot": Quaternion(-0.214086, -0.002640, 0.008179, 0.976777), "pos": Vector3(0.000000, 0.140028, -0.000003), "scale": Vector3(0.833576, 1.171906, 0.876542)},
	"DEF-spine.003": {"rot": Quaternion(-0.068273, 0.002182, -0.003327, 0.997659), "pos": Vector3(0.000001, 0.115105, 0.000001), "scale": Vector3(1.029360, 0.889368, 1.031691)},
	"DEF-spine.004": {"rot": Quaternion(0.212565, -0.002059, 0.000342, 0.977145), "pos": Vector3(-0.000001, 0.106382, -0.000002), "scale": Vector3(0.998985, 1.001800, 0.999218)},
	"DEF-spine.005": {"rot": Quaternion(-0.030486, 0.000009, -0.000444, 0.999535), "pos": Vector3(0.000001, 0.067644, 0.000001), "scale": Vector3(0.999886, 1.000232, 0.999881)},
	"DEF-spine.006": {"rot": Quaternion(-0.048528, -0.002042, -0.000037, 0.998820), "pos": Vector3(-0.000001, 0.067497, -0.000002), "scale": Vector3(0.915650, 0.913821, 0.915633)},
	"DEF-teeth.B": {"rot": Quaternion(0.289554, -0.311942, -0.603663, 0.674123), "pos": Vector3(-0.658284, 0.156684, -0.994249), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-teeth.T": {"rot": Quaternion(0.289554, -0.311940, -0.603664, 0.674123), "pos": Vector3(-0.682141, 0.162494, -1.010341), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-temple.L": {"rot": Quaternion(0.677429, 0.276596, 0.562400, -0.385086), "pos": Vector3(-0.691000, -0.873195, 0.159425), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-temple.R": {"rot": Quaternion(0.629986, 0.407587, 0.604862, -0.266707), "pos": Vector3(-0.713010, -0.890911, -0.112731), "scale": Vector3(1.000001, 1.000000, 1.000000)},
	"DEF-thigh.L": {"rot": Quaternion(0.149982, 0.457157, 0.665144, 0.571048), "pos": Vector3(-0.116437, -0.339901, 0.582893), "scale": Vector3(0.928254, 0.930755, 0.923599)},
	"DEF-thigh.L.001": {"rot": Quaternion(0.000018, -0.199128, -0.000007, 0.979973), "pos": Vector3(0.000616, 0.247939, 0.001256), "scale": Vector3(1.000001, 1.000000, 1.000000)},
	"DEF-thigh.R": {"rot": Quaternion(0.872128, -0.370177, 0.309385, 0.081503), "pos": Vector3(-0.145615, -0.499496, 0.322690), "scale": Vector3(0.927967, 0.933587, 0.921069)},
	"DEF-thigh.R.001": {"rot": Quaternion(0.000037, 0.274546, 0.000012, 0.961574), "pos": Vector3(-0.000136, 0.248108, 0.001461), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-thumb.01.L": {"rot": Quaternion(-0.064850, 0.708030, 0.171975, 0.681845), "pos": Vector3(-0.000323, -0.002142, 0.013320), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.01.R": {"rot": Quaternion(-0.064850, -0.708029, -0.171975, 0.681846), "pos": Vector3(-0.000427, -0.002758, 0.014679), "scale": Vector3(1.000001, 0.999999, 0.999999)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.041549, 0.012233, -0.027409, 0.998686), "pos": Vector3(-0.001530, 0.083924, -0.000267), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.041548, -0.012233, 0.027410, 0.998686), "pos": Vector3(-0.002222, 0.081453, -0.001245), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.03.L": {"rot": Quaternion(-0.098439, -0.015687, -0.022151, 0.994773), "pos": Vector3(-0.000552, 0.030344, 0.000131), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-thumb.03.R": {"rot": Quaternion(-0.098439, 0.015687, 0.022151, 0.994773), "pos": Vector3(-0.000975, 0.029539, -0.000331), "scale": Vector3(1.000000, 0.999998, 1.000001)},
	"DEF-toe.L": {"rot": Quaternion(-0.000014, 0.982282, -0.187407, 0.000053), "pos": Vector3(-0.000011, 0.136151, 0.000006), "scale": Vector3(0.999324, 1.101741, 0.922695)},
	"DEF-toe.R": {"rot": Quaternion(-0.000006, 0.982283, -0.187406, 0.000052), "pos": Vector3(-0.000064, 0.136153, 0.000014), "scale": Vector3(0.999696, 1.063485, 0.946943)},
	"DEF-tongue": {"rot": Quaternion(0.733451, 0.327133, -0.595568, -0.018236), "pos": Vector3(-0.653971, 0.867342, 0.627913), "scale": Vector3(0.999998, 1.000004, 0.999999)},
	"DEF-tongue.001": {"rot": Quaternion(-0.179217, -0.000000, 0.000000, 0.983810), "pos": Vector3(-0.000015, 0.023833, 0.001220), "scale": Vector3(1.000003, 0.999996, 1.000002)},
	"DEF-tongue.002": {"rot": Quaternion(-0.355450, 0.000000, 0.000000, 0.934695), "pos": Vector3(0.000033, 0.030353, 0.001799), "scale": Vector3(0.999997, 1.000004, 0.999999)},
	"DEF-upper_arm.L": {"rot": Quaternion(0.408030, 0.669265, -0.620595, -0.021371), "pos": Vector3(0.129173, -0.495153, -0.835576), "scale": Vector3(1.142178, 0.744198, 1.165814)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(0.000040, 0.001169, 0.004054, 0.999991), "pos": Vector3(-0.000520, 0.121092, -0.000000), "scale": Vector3(0.998538, 0.998538, 0.998538)},
	"DEF-upper_arm.R": {"rot": Quaternion(-0.802205, -0.120953, 0.115682, 0.573110), "pos": Vector3(0.163314, 0.456796, -0.842112), "scale": Vector3(1.027674, 0.897344, 1.072206)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(-0.001402, -0.010875, 0.000053, 0.999940), "pos": Vector3(-0.000005, 0.122502, -0.000124), "scale": Vector3(0.999272, 0.999272, 0.999272)},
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
	"ORG-palm.01.L": {"rot": Quaternion(0.012483, 0.735519, 0.073815, 0.673355), "pos": Vector3(-0.001717, 0.022566, 0.013277), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-palm.01.R": {"rot": Quaternion(0.012196, -0.735506, -0.074026, 0.673351), "pos": Vector3(0.003530, 0.021886, 0.013590), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-palm.02.L": {"rot": Quaternion(-0.003358, 0.740178, -0.008756, 0.672345), "pos": Vector3(-0.005454, 0.026096, -0.000734), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-palm.02.R": {"rot": Quaternion(-0.003643, -0.740157, 0.008546, 0.672370), "pos": Vector3(0.006729, 0.024985, 0.000376), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-palm.03.L": {"rot": Quaternion(-0.026702, 0.705052, -0.051861, 0.706752), "pos": Vector3(-0.006592, 0.025924, -0.013934), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-palm.03.R": {"rot": Quaternion(-0.026974, -0.705020, 0.051638, 0.706791), "pos": Vector3(0.007031, 0.024503, -0.012334), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-palm.04.L": {"rot": Quaternion(-0.035085, 0.741244, -0.079435, 0.665594), "pos": Vector3(-0.006434, 0.024016, -0.026689), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-palm.04.R": {"rot": Quaternion(-0.035368, -0.741209, 0.079228, 0.665643), "pos": Vector3(0.005896, 0.022341, -0.024751), "scale": Vector3(1.000000, 1.000000, 1.000000)},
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
	"breast.L.002": {"rot": Quaternion(0.151275, 0.122594, 0.013618, 0.980766), "pos": Vector3(0.002263, 0.115197, 0.003695), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.L.004": {"rot": Quaternion(-0.112936, -0.002859, 0.232459, 0.966023), "pos": Vector3(-0.000672, 0.198445, 0.002810), "scale": Vector3(0.999999, 1.000000, 1.000000)},
	"breast.R.002": {"rot": Quaternion(0.151275, -0.122594, -0.013617, 0.980766), "pos": Vector3(-0.002707, 0.114573, 0.003937), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.R.004": {"rot": Quaternion(-0.112936, 0.002859, -0.232456, 0.966024), "pos": Vector3(-0.000388, 0.198445, 0.002864), "scale": Vector3(1.000000, 1.000000, 1.000000)},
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
## medido no hibana_boner.blend, frame base 230): 177 ossos (171 DEF + 6 nao-DEF
## com peso de pele). O no do modelo fica na identidade — o
## deslocamento relativo a Hibana esta nos locais dos ossos.
## DESVIO DELIBERADO (2026-12-10, Fidelidade V30, V-VAL-11): o DEF-spine dele foi
## levantado (+0,238 m em Y no mundo, +0,055 m em X) porque na fonte a pelve dele esta
## 245 mm abaixo da base da peca — a peca flutua, sem conexao com ele (base->pelve
## 245,2 mm, medido no HEAD 2f65863). Padrao do fix da amazon (be832c2, +0,200 m) e
## da ride (12a75ce, +0,214 m). A BASE_POSE dela nao foi tocada.
## RE-DERIVADO sem shear (2026-12-12, frente corpo-dele): rotacoes globais ja
## eram as do Blender (polar p50 0,0 deg) e origens = Blender+translacao
## (+levantamentos deliberados); a doenca era so a anisotropia da base global
## (sv p50 1.26, shear p90 0.23). Base global alvo =
## magnitude_geometrica * polar(base antiga): sv -> 1,000, shear -> 0, origens
## e volume preservados, escala local uniforme. Ver
## scratch/corpo-dele-reconstrucao/CORPO_DELE_CLEAN_REPORT.md.
const MALE_BASE_POSE := {
	"DEF-breast.L": {"rot": Quaternion(0.202759, 0.199836, 0.673689, 0.681980), "pos": Vector3(0.690450, -0.026888, -1.046028), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-breast.R": {"rot": Quaternion(0.213352, 0.199836, 0.670410, 0.681980), "pos": Vector3(0.517633, 0.137445, -1.054390), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-brow.B.L": {"rot": Quaternion(0.102958, 0.952179, 0.286859, -0.021586), "pos": Vector3(-0.615144, -0.920947, -0.126725), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-brow.B.L.001": {"rot": Quaternion(-0.251230, 0.004435, 0.019273, 0.967725), "pos": Vector3(-0.000000, 0.026927, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.L.002": {"rot": Quaternion(-0.304007, 0.009491, 0.060794, 0.950681), "pos": Vector3(-0.000000, 0.025907, -0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.L.003": {"rot": Quaternion(-0.206718, 0.003958, 0.071058, 0.975809), "pos": Vector3(0.000000, 0.015336, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.L.004": {"rot": Quaternion(0.251958, 0.211663, 0.885345, -0.328451), "pos": Vector3(-0.595468, -0.900891, -0.057508), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-brow.B.R": {"rot": Quaternion(-0.279158, -0.068945, -0.117225, 0.950566), "pos": Vector3(-0.624871, -0.921395, 0.067524), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-brow.B.R.001": {"rot": Quaternion(-0.251224, -0.004434, -0.019270, 0.967727), "pos": Vector3(0.000001, 0.026927, 0.000000), "scale": Vector3(0.999999, 0.999999, 0.999999)},
	"DEF-brow.B.R.002": {"rot": Quaternion(-0.304009, -0.009493, -0.060803, 0.950679), "pos": Vector3(-0.000001, 0.025907, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R.003": {"rot": Quaternion(-0.206724, -0.003956, -0.071052, 0.975808), "pos": Vector3(-0.000000, 0.015337, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R.004": {"rot": Quaternion(0.871145, 0.338047, 0.296678, -0.197009), "pos": Vector3(-0.598384, -0.901024, 0.000712), "scale": Vector3(1.033880, 1.033880, 1.033880)},
	"DEF-brow.T.L": {"rot": Quaternion(-0.184594, 0.311687, 0.279235, 0.889272), "pos": Vector3(-0.608076, -0.953118, -0.129203), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.509397, 0.399823, -0.116553, 0.753042), "pos": Vector3(-0.644181, -0.907321, -0.138308), "scale": Vector3(1.033880, 1.033880, 1.033880)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.230459, 0.001449, 0.250759, 0.940216), "pos": Vector3(0.000000, 0.068701, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.L.003": {"rot": Quaternion(0.923720, 0.187713, -0.046810, 0.330627), "pos": Vector3(-0.589468, -0.880185, -0.055169), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-brow.T.R": {"rot": Quaternion(-0.287400, 0.872142, 0.172444, 0.356416), "pos": Vector3(-0.618080, -0.953578, 0.070549), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-brow.T.R.001": {"rot": Quaternion(0.142806, 0.733273, -0.501195, 0.436717), "pos": Vector3(-0.654924, -0.907816, 0.076211), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.230456, -0.001448, -0.250760, 0.940217), "pos": Vector3(0.000001, 0.068701, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.R.003": {"rot": Quaternion(-0.093383, -0.322951, 0.919459, -0.203906), "pos": Vector3(-0.592184, -0.880309, -0.000921), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-cheek.B.L": {"rot": Quaternion(-0.709538, 0.065597, 0.341313, 0.612991), "pos": Vector3(-0.527898, -0.986032, -0.054200), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.666127, -0.000000, 0.080985, 0.741428), "pos": Vector3(-0.000001, 0.085694, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.B.R": {"rot": Quaternion(-0.376221, 0.607307, 0.692989, 0.096959), "pos": Vector3(-0.530802, -0.986166, 0.003780), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.666127, 0.000000, -0.080985, 0.741428), "pos": Vector3(0.000001, 0.085693, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.T.L": {"rot": Quaternion(0.313544, -0.037350, -0.713119, 0.625904), "pos": Vector3(-0.608076, -0.953118, -0.129203), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.371601, 0.000001, 0.522111, 0.767667), "pos": Vector3(0.000001, 0.058250, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.T.R": {"rot": Quaternion(0.727821, 0.627709, -0.276042, -0.007641), "pos": Vector3(-0.618080, -0.953578, 0.070549), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.371601, 0.000000, -0.522112, 0.767666), "pos": Vector3(0.000000, 0.058252, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-chin": {"rot": Quaternion(0.646647, -0.078764, 0.684682, -0.326888), "pos": Vector3(-0.507887, 0.841456, 0.643342), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-chin.001": {"rot": Quaternion(-0.505829, 0.000000, 0.000000, 0.862634), "pos": Vector3(-0.000001, 0.018714, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-chin.L": {"rot": Quaternion(-0.526524, 0.000000, 0.288905, 0.799566), "pos": Vector3(-0.000001, 0.069995, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-chin.R": {"rot": Quaternion(-0.526525, 0.000000, -0.288905, 0.799566), "pos": Vector3(0.000001, 0.069996, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L": {"rot": Quaternion(-0.274541, 0.623542, 0.249062, 0.688325), "pos": Vector3(-0.607023, -1.110718, -0.017786), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-ear.L.001": {"rot": Quaternion(-0.627222, 0.416015, 0.360137, 0.551203), "pos": Vector3(-0.633375, -1.082829, -0.020376), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-ear.L.002": {"rot": Quaternion(0.918099, 0.135239, -0.367433, -0.061620), "pos": Vector3(-0.656065, -1.083970, -0.030052), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-ear.L.003": {"rot": Quaternion(-0.517759, -0.000001, -0.192017, 0.833700), "pos": Vector3(-0.000000, 0.033812, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L.004": {"rot": Quaternion(0.416201, 0.681247, -0.060991, 0.599133), "pos": Vector3(-0.622210, -1.126046, -0.027647), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-ear.R": {"rot": Quaternion(-0.164383, 0.688288, 0.159519, 0.688325), "pos": Vector3(-0.685902, -0.917720, -0.061747), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-ear.R.001": {"rot": Quaternion(-0.309874, 0.583254, 0.534379, 0.527477), "pos": Vector3(-0.703049, -0.883298, -0.062005), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-ear.R.002": {"rot": Quaternion(-0.398343, 0.131316, 0.907787, 0.001429), "pos": Vector3(-0.725894, -0.877450, -0.054684), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-ear.R.003": {"rot": Quaternion(-0.517758, 0.000000, 0.192016, 0.833700), "pos": Vector3(-0.000000, 0.033812, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R.004": {"rot": Quaternion(0.162632, 0.544423, -0.514835, 0.641950), "pos": Vector3(-0.705784, -0.927612, -0.053401), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-eye.L": {"rot": Quaternion(0.227664, 0.196964, 0.659987, 0.688325), "pos": Vector3(0.684254, -0.150577, -0.992065), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-eye.R": {"rot": Quaternion(0.224946, 0.199930, 0.660027, 0.688325), "pos": Vector3(0.584426, -0.032102, -0.989135), "scale": Vector3(1.033882, 1.033882, 1.033882)},
	"DEF-eye_iris.L": {"rot": Quaternion(-0.000001, 0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000001, 0.043890, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_iris.R": {"rot": Quaternion(-0.000001, 0.000000, -0.000000, 1.000000), "pos": Vector3(0.000000, 0.043890, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_master.L": {"rot": Quaternion(0.226309, 0.216378, 0.654350, 0.688325), "pos": Vector3(0.685315, -0.173090, -0.987651), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-eye_master.R": {"rot": Quaternion(0.226310, 0.216377, 0.654349, 0.688325), "pos": Vector3(0.584115, -0.062894, -0.987839), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.119035, -0.014873, -0.048235, 0.991606), "pos": Vector3(-0.000516, 0.065194, -0.004462), "scale": Vector3(0.999149, 0.999149, 0.999149)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.119742, 0.014157, 0.048584, 0.991515), "pos": Vector3(-0.000054, 0.064810, -0.003628), "scale": Vector3(0.999216, 0.999216, 0.999216)},
	"DEF-f_index.02.L": {"rot": Quaternion(-0.092318, 0.008729, -0.013062, 0.995606), "pos": Vector3(-0.000495, 0.047259, -0.001443), "scale": Vector3(0.999496, 0.999496, 0.999496)},
	"DEF-f_index.02.R": {"rot": Quaternion(-0.092721, -0.008435, 0.013104, 0.995570), "pos": Vector3(0.000301, 0.047298, -0.001163), "scale": Vector3(0.999545, 0.999545, 0.999545)},
	"DEF-f_index.03.L": {"rot": Quaternion(0.021251, 0.005650, 0.007868, 0.999727), "pos": Vector3(-0.000314, 0.026499, -0.001072), "scale": Vector3(0.999965, 0.999965, 0.999965)},
	"DEF-f_index.03.R": {"rot": Quaternion(0.021510, -0.005810, -0.007831, 0.999721), "pos": Vector3(0.000149, 0.026458, -0.000900), "scale": Vector3(0.999967, 0.999967, 0.999967)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.055800, -0.071129, 0.053480, 0.994468), "pos": Vector3(-0.000796, 0.068305, -0.004296), "scale": Vector3(0.999792, 0.999792, 0.999792)},
	"DEF-f_middle.01.R": {"rot": Quaternion(0.056332, 0.070390, -0.053049, 0.994514), "pos": Vector3(0.000106, 0.068278, -0.003711), "scale": Vector3(0.999802, 0.999802, 0.999802)},
	"DEF-f_middle.02.L": {"rot": Quaternion(-0.076967, 0.029656, -0.020162, 0.996389), "pos": Vector3(-0.000991, 0.056391, -0.001799), "scale": Vector3(0.999579, 0.999579, 0.999579)},
	"DEF-f_middle.02.R": {"rot": Quaternion(-0.077195, -0.029601, 0.020110, 0.996374), "pos": Vector3(0.000691, 0.056409, -0.001484), "scale": Vector3(0.999606, 0.999606, 0.999606)},
	"DEF-f_middle.03.L": {"rot": Quaternion(0.012472, -0.025678, 0.003525, 0.999586), "pos": Vector3(-0.000369, 0.023873, -0.000898), "scale": Vector3(0.999921, 0.999921, 0.999921)},
	"DEF-f_middle.03.R": {"rot": Quaternion(0.012636, 0.025613, -0.003446, 0.999586), "pos": Vector3(0.000203, 0.023848, -0.000766), "scale": Vector3(0.999922, 0.999922, 0.999922)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(0.024734, -0.065201, 0.143888, 0.987134), "pos": Vector3(-0.000374, 0.065249, -0.002743), "scale": Vector3(0.999775, 0.999775, 0.999775)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(0.025142, 0.064480, -0.143457, 0.987234), "pos": Vector3(-0.000139, 0.065630, -0.002792), "scale": Vector3(0.999819, 0.999819, 0.999819)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(-0.085234, -0.036230, 0.044053, 0.994727), "pos": Vector3(-0.000688, 0.041475, -0.001210), "scale": Vector3(0.998839, 0.998839, 0.998839)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(-0.085567, 0.036136, -0.044006, 0.994704), "pos": Vector3(0.000484, 0.041548, -0.001037), "scale": Vector3(0.998929, 0.998929, 0.998929)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(0.002494, -0.036557, 0.014890, 0.999218), "pos": Vector3(-0.000417, 0.018686, -0.000696), "scale": Vector3(0.999912, 0.999912, 0.999912)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(0.002762, 0.036368, -0.014891, 0.999224), "pos": Vector3(0.000276, 0.018663, -0.000609), "scale": Vector3(0.999908, 0.999908, 0.999908)},
	"DEF-f_ring.01.L": {"rot": Quaternion(0.033258, -0.008603, 0.115193, 0.992749), "pos": Vector3(-0.001041, 0.067154, -0.003498), "scale": Vector3(0.999822, 0.999822, 0.999822)},
	"DEF-f_ring.01.R": {"rot": Quaternion(0.033703, 0.007850, -0.114728, 0.992794), "pos": Vector3(0.000380, 0.067383, -0.003298), "scale": Vector3(0.999839, 0.999839, 0.999839)},
	"DEF-f_ring.02.L": {"rot": Quaternion(-0.085585, -0.000548, 0.007706, 0.996301), "pos": Vector3(-0.000974, 0.056615, -0.001777), "scale": Vector3(0.999374, 0.999374, 0.999374)},
	"DEF-f_ring.02.R": {"rot": Quaternion(-0.085868, 0.000561, -0.007722, 0.996276), "pos": Vector3(0.000675, 0.056653, -0.001481), "scale": Vector3(0.999437, 0.999437, 0.999437)},
	"DEF-f_ring.03.L": {"rot": Quaternion(0.013372, -0.063017, 0.005359, 0.997908), "pos": Vector3(-0.000422, 0.022623, -0.000860), "scale": Vector3(0.999508, 0.999508, 0.999508)},
	"DEF-f_ring.03.R": {"rot": Quaternion(0.013591, 0.062884, -0.005296, 0.997914), "pos": Vector3(0.000255, 0.022587, -0.000741), "scale": Vector3(0.999526, 0.999526, 0.999526)},
	"DEF-foot.L": {"rot": Quaternion(-0.185834, 0.208126, 0.001446, 0.960285), "pos": Vector3(0.000105, 0.202554, -0.001794), "scale": Vector3(1.034585, 1.034585, 1.034585)},
	"DEF-foot.R": {"rot": Quaternion(-0.189027, -0.210855, -0.021704, 0.958821), "pos": Vector3(-0.000427, 0.201446, -0.002158), "scale": Vector3(1.033431, 1.033431, 1.033431)},
	"DEF-forearm.L": {"rot": Quaternion(0.620043, 0.034012, -0.014893, 0.783689), "pos": Vector3(0.000263, 0.140739, 0.000340), "scale": Vector3(1.006270, 1.006270, 1.006270)},
	"DEF-forearm.L.001": {"rot": Quaternion(-0.001679, 0.197173, 0.008620, 0.980329), "pos": Vector3(-0.000270, 0.126470, -0.000051), "scale": Vector3(1.083407, 1.083407, 1.083407)},
	"DEF-forearm.R": {"rot": Quaternion(0.617270, -0.035913, 0.015515, 0.785778), "pos": Vector3(-0.000268, 0.140851, 0.000306), "scale": Vector3(1.014247, 1.014247, 1.014247)},
	"DEF-forearm.R.001": {"rot": Quaternion(-0.001395, -0.201854, -0.007319, 0.979387), "pos": Vector3(-0.000195, 0.125490, -0.000069), "scale": Vector3(1.076536, 1.076536, 1.076536)},
	"DEF-forehead.L": {"rot": Quaternion(0.941809, 0.334927, 0.024317, 0.015126), "pos": Vector3(-0.617314, -0.845927, -0.057147), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.916934, 0.383018, -0.068514, 0.088514), "pos": Vector3(-0.627157, -0.851512, -0.094183), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.876384, 0.268041, -0.380628, 0.123400), "pos": Vector3(-0.661565, -0.881856, -0.138685), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-forehead.R": {"rot": Quaternion(-0.023589, -0.000525, 0.941809, -0.335319), "pos": Vector3(-0.620096, -0.846054, -0.001576), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-forehead.R.001": {"rot": Quaternion(-0.115172, -0.071359, 0.912153, -0.386807), "pos": Vector3(-0.633590, -0.851808, 0.034265), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-forehead.R.002": {"rot": Quaternion(-0.424601, -0.111857, 0.855963, -0.273000), "pos": Vector3(-0.672264, -0.882349, 0.074967), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-hand.L": {"rot": Quaternion(-0.277139, 0.197119, 0.237719, 0.909850), "pos": Vector3(0.001684, 0.116719, 0.000642), "scale": Vector3(1.054720, 1.054720, 1.054720)},
	"DEF-hand.R": {"rot": Quaternion(-0.275329, -0.201666, -0.235907, 0.909875), "pos": Vector3(-0.001795, 0.116552, 0.000677), "scale": Vector3(1.054262, 1.054262, 1.054262)},
	"DEF-jaw": {"rot": Quaternion(-0.492565, -0.164307, -0.669325, 0.531401), "pos": Vector3(-0.553734, 0.861472, 0.659279), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-jaw.L": {"rot": Quaternion(-0.107246, -0.555333, -0.273949, 0.777853), "pos": Vector3(-0.641988, 0.735795, 0.710229), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-jaw.L.001": {"rot": Quaternion(-0.298708, -0.000000, 0.157656, 0.941232), "pos": Vector3(0.000001, 0.055257, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw.R": {"rot": Quaternion(0.071314, -0.562023, -0.503167, 0.652585), "pos": Vector3(-0.652705, 0.853538, 0.531524), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-jaw.R.001": {"rot": Quaternion(-0.298707, -0.000000, -0.157656, 0.941233), "pos": Vector3(-0.000001, 0.055256, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw_master": {"rot": Quaternion(-0.226310, -0.428286, -0.539966, 0.688325), "pos": Vector3(-0.647347, 0.794666, 0.620876), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-lid.B.L": {"rot": Quaternion(0.768518, -0.259591, 0.584089, -0.028848), "pos": Vector3(0.640652, -0.145592, -0.963914), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.097240, -0.016502, -0.126255, 0.987082), "pos": Vector3(0.000001, 0.012512, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.224860, -0.023274, -0.148992, 0.962651), "pos": Vector3(-0.000001, 0.016664, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.022744, -0.014688, -0.315968, 0.948383), "pos": Vector3(-0.000000, 0.019079, -0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.R": {"rot": Quaternion(-0.221833, 0.780487, -0.059339, 0.581471), "pos": Vector3(0.536933, -0.085711, -0.964016), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.097244, 0.016501, 0.126268, 0.987080), "pos": Vector3(-0.000000, 0.012511, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.224860, 0.023275, 0.148985, 0.962652), "pos": Vector3(0.000000, 0.016664, -0.000000), "scale": Vector3(0.999999, 0.999999, 0.999999)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.022745, 0.014688, 0.315974, 0.948381), "pos": Vector3(0.000000, 0.019080, -0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.L": {"rot": Quaternion(0.269956, 0.821918, 0.418630, 0.276265), "pos": Vector3(0.649637, -0.201890, -0.963454), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.145651, 0.031513, -0.342087, 0.927776), "pos": Vector3(0.000001, 0.013585, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.158859, 0.029530, -0.159900, 0.973819), "pos": Vector3(-0.000001, 0.021752, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.244098, -0.002720, -0.303537, 0.921018), "pos": Vector3(0.000001, 0.014575, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.R": {"rot": Quaternion(0.833675, 0.228977, 0.254524, 0.433327), "pos": Vector3(0.551497, -0.030592, -0.963747), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.145652, -0.031511, 0.342077, 0.927780), "pos": Vector3(-0.000000, 0.013585, -0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.158853, -0.029529, 0.159893, 0.973821), "pos": Vector3(-0.000000, 0.021754, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.244102, 0.002718, 0.303552, 0.921012), "pos": Vector3(-0.000000, 0.014573, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.B.L": {"rot": Quaternion(0.872150, -0.220230, -0.130567, 0.416900), "pos": Vector3(-0.512460, 0.791516, 0.610713), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.088016, 0.029612, 0.163552, 0.982154), "pos": Vector3(-0.000000, 0.015501, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.B.R": {"rot": Quaternion(-0.055744, 0.815913, -0.504832, -0.276266), "pos": Vector3(-0.512460, 0.791516, 0.610713), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.087988, -0.029606, -0.163557, 0.982156), "pos": Vector3(-0.000000, 0.015502, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.T.L": {"rot": Quaternion(0.755843, -0.274725, -0.205650, 0.557616), "pos": Vector3(-0.516130, 0.776437, 0.600998), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-lip.T.L.001": {"rot": Quaternion(-0.002925, -0.082343, 0.196996, 0.976936), "pos": Vector3(-0.000000, 0.016616, 0.000000), "scale": Vector3(1.000001, 1.000001, 1.000001)},
	"DEF-lip.T.R": {"rot": Quaternion(-0.017253, 0.866639, -0.334262, -0.370012), "pos": Vector3(-0.516130, 0.776437, 0.600998), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-lip.T.R.001": {"rot": Quaternion(-0.002945, 0.082347, -0.197001, 0.976934), "pos": Vector3(-0.000000, 0.016616, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose": {"rot": Quaternion(0.629133, 0.343273, -0.597625, 0.359444), "pos": Vector3(-0.571634, -0.913748, -0.027161), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-nose.001": {"rot": Quaternion(-0.148096, -0.000000, -0.000000, 0.988973), "pos": Vector3(0.000000, 0.021987, -0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.002": {"rot": Quaternion(-0.511348, 0.536766, -0.486713, 0.462077), "pos": Vector3(0.522490, -0.183419, -0.903987), "scale": Vector3(1.033882, 1.033882, 1.033882)},
	"DEF-nose.003": {"rot": Quaternion(0.262787, 0.000000, -0.000000, 0.964854), "pos": Vector3(0.000001, 0.015604, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.004": {"rot": Quaternion(0.673487, 0.255679, -0.640016, 0.267251), "pos": Vector3(-0.526124, -0.959684, -0.024987), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-nose.L": {"rot": Quaternion(-0.023359, -0.176837, 0.035904, 0.983308), "pos": Vector3(0.000000, 0.045921, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.L.001": {"rot": Quaternion(0.353250, 0.330252, 0.359180, 0.798209), "pos": Vector3(0.534806, -0.201252, -0.933003), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-nose.R": {"rot": Quaternion(-0.023361, 0.176837, -0.035903, 0.983308), "pos": Vector3(0.000000, 0.045921, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.R.001": {"rot": Quaternion(0.346893, 0.337650, 0.778643, 0.399215), "pos": Vector3(0.536521, -0.167005, -0.933061), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-palm.01.L": {"rot": Quaternion(-0.005751, -0.000459, -0.002290, 0.999981), "pos": Vector3(-0.000010, 0.000161, -0.001266), "scale": Vector3(0.999994, 0.999994, 0.999994)},
	"DEF-palm.01.R": {"rot": Quaternion(-0.005269, -0.000256, 0.002639, 0.999983), "pos": Vector3(-0.000120, 0.000016, -0.000964), "scale": Vector3(1.000008, 1.000008, 1.000008)},
	"DEF-palm.02.L": {"rot": Quaternion(-0.006527, -0.003492, -0.002101, 0.999970), "pos": Vector3(-0.000296, -0.000244, -0.001108), "scale": Vector3(0.999809, 0.999809, 0.999809)},
	"DEF-palm.02.R": {"rot": Quaternion(-0.006040, 0.002779, 0.002434, 0.999975), "pos": Vector3(0.000070, -0.000281, -0.000934), "scale": Vector3(0.999793, 0.999793, 0.999793)},
	"DEF-palm.03.L": {"rot": Quaternion(-0.005954, -0.002167, -0.001811, 0.999978), "pos": Vector3(-0.000460, -0.000625, -0.000733), "scale": Vector3(1.000103, 1.000103, 1.000103)},
	"DEF-palm.03.R": {"rot": Quaternion(-0.005630, 0.001533, 0.002157, 0.999981), "pos": Vector3(0.000224, -0.000567, -0.000744), "scale": Vector3(1.000079, 1.000079, 1.000079)},
	"DEF-palm.04.L": {"rot": Quaternion(-0.005866, -0.006898, -0.001309, 0.999958), "pos": Vector3(-0.000349, -0.000940, -0.000368), "scale": Vector3(0.999418, 0.999418, 0.999418)},
	"DEF-palm.04.R": {"rot": Quaternion(-0.005567, 0.006252, 0.001633, 0.999964), "pos": Vector3(0.000145, -0.000816, -0.000526), "scale": Vector3(0.999339, 0.999339, 0.999339)},
	"DEF-pelvis.L": {"rot": Quaternion(0.440709, 0.510244, 0.543759, 0.499752), "pos": Vector3(0.305080, -0.345168, -0.763539), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-pelvis.R": {"rot": Quaternion(0.245120, 0.799356, 0.226262, 0.499752), "pos": Vector3(-0.165551, -0.286349, -0.828132), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-shin.L": {"rot": Quaternion(0.501396, -0.195809, 0.074516, 0.839469), "pos": Vector3(0.000001, 0.220851, -0.000000), "scale": Vector3(1.001760, 1.001760, 1.001760)},
	"DEF-shin.L.001": {"rot": Quaternion(-0.008653, 0.204577, -0.001153, 0.978811), "pos": Vector3(-0.000885, 0.202531, -0.005212), "scale": Vector3(1.000190, 1.000190, 1.000190)},
	"DEF-shin.R": {"rot": Quaternion(0.527865, 0.159928, -0.060378, 0.831947), "pos": Vector3(0.000001, 0.216621, -0.000000), "scale": Vector3(1.000841, 1.000841, 1.000841)},
	"DEF-shin.R.001": {"rot": Quaternion(-0.006227, -0.205758, 0.000887, 0.978583), "pos": Vector3(0.000643, 0.201421, -0.004677), "scale": Vector3(1.000096, 1.000096, 1.000096)},
	"DEF-shoulder.L": {"rot": Quaternion(0.235687, -0.208062, 0.660352, 0.681980), "pos": Vector3(-0.070826, -0.629267, -1.032443), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-shoulder.R": {"rot": Quaternion(-0.235687, 0.208062, 0.660352, 0.681980), "pos": Vector3(0.026751, 0.587313, -1.034505), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-spine": {"rot": Quaternion(0.276477, 0.308852, 0.700835, 0.580518), "pos": Vector3(-0.027711, 0.026484, 0.276499), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-spine.001": {"rot": Quaternion(-0.158224, -0.014008, -0.062261, 0.985339), "pos": Vector3(-0.000000, 0.161688, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine.002": {"rot": Quaternion(-0.102832, -0.025914, -0.031345, 0.993867), "pos": Vector3(0.000000, 0.199464, -0.000000), "scale": Vector3(1.005204, 1.005204, 1.005204)},
	"DEF-spine.003": {"rot": Quaternion(0.160457, 0.000335, -0.002819, 0.987039), "pos": Vector3(-0.001160, 0.157004, 0.004077), "scale": Vector3(0.995266, 0.995266, 0.995266)},
	"DEF-spine.004": {"rot": Quaternion(0.263324, 0.003324, 0.004718, 0.964690), "pos": Vector3(-0.000825, 0.109903, -0.000041), "scale": Vector3(1.000037, 1.000037, 1.000037)},
	"DEF-spine.005": {"rot": Quaternion(-0.028018, -0.009652, -0.000220, 0.999561), "pos": Vector3(0.000042, 0.086051, 0.000001), "scale": Vector3(1.000002, 1.000002, 1.000002)},
	"DEF-spine.006": {"rot": Quaternion(-0.075082, -0.009534, -0.004373, 0.997122), "pos": Vector3(-0.000045, 0.092796, 0.000005), "scale": Vector3(1.000061, 1.000061, 1.000061)},
	"DEF-teeth.B": {"rot": Quaternion(-0.226310, -0.216378, 0.654350, 0.688325), "pos": Vector3(-0.518554, 0.177324, -0.930650), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-teeth.T": {"rot": Quaternion(-0.226310, -0.216378, 0.654350, 0.688325), "pos": Vector3(-0.529387, 0.183038, -0.931612), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-temple.L": {"rot": Quaternion(0.721728, 0.121670, -0.636727, 0.242658), "pos": Vector3(-0.672114, -0.942598, -0.150287), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-temple.R": {"rot": Quaternion(-0.672307, -0.237930, 0.688418, -0.132188), "pos": Vector3(-0.683905, -0.943141, 0.085177), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-thigh.L": {"rot": Quaternion(0.910445, 0.145121, -0.030228, 0.386155), "pos": Vector3(0.079649, 0.075817, 0.019651), "scale": Vector3(1.000001, 1.000001, 1.000001)},
	"DEF-thigh.L.001": {"rot": Quaternion(0.000000, -0.223532, 0.000000, 0.974697), "pos": Vector3(-0.000001, 0.220851, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thigh.R": {"rot": Quaternion(0.851125, -0.318525, 0.141023, 0.392735), "pos": Vector3(-0.079649, 0.075817, 0.019651), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thigh.R.001": {"rot": Quaternion(0.000000, 0.191025, -0.000000, 0.981585), "pos": Vector3(-0.000000, 0.216622, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.01.L": {"rot": Quaternion(-0.068684, 0.708698, 0.160812, 0.683498), "pos": Vector3(0.001150, -0.001230, 0.011541), "scale": Vector3(0.998842, 0.998842, 0.998842)},
	"DEF-thumb.01.R": {"rot": Quaternion(-0.067894, -0.709196, -0.160898, 0.683040), "pos": Vector3(-0.001163, -0.001274, 0.011838), "scale": Vector3(0.998772, 0.998772, 0.998772)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.193319, 0.008779, -0.022460, 0.980840), "pos": Vector3(0.002660, 0.080776, -0.000527), "scale": Vector3(0.999303, 0.999303, 0.999303)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.193136, -0.008453, 0.022627, 0.980875), "pos": Vector3(-0.001805, 0.080510, -0.000446), "scale": Vector3(0.999246, 0.999246, 0.999246)},
	"DEF-thumb.03.L": {"rot": Quaternion(0.058577, -0.016807, -0.020563, 0.997930), "pos": Vector3(0.001250, 0.029237, -0.000221), "scale": Vector3(0.999900, 0.999900, 0.999900)},
	"DEF-thumb.03.R": {"rot": Quaternion(0.058642, 0.016776, 0.020513, 0.997927), "pos": Vector3(-0.001032, 0.029185, -0.000065), "scale": Vector3(0.999909, 0.999909, 0.999909)},
	"DEF-toe.L": {"rot": Quaternion(-0.008255, 0.970585, -0.240609, 0.002151), "pos": Vector3(-0.000386, 0.091848, 0.008426), "scale": Vector3(0.986316, 0.986316, 0.986316)},
	"DEF-toe.R": {"rot": Quaternion(0.005296, 0.971012, -0.238968, -0.001257), "pos": Vector3(-0.000104, 0.091657, 0.009063), "scale": Vector3(0.986460, 0.986460, 0.986460)},
	"DEF-tongue": {"rot": Quaternion(-0.552457, 0.661489, -0.193456, -0.468827), "pos": Vector3(-0.530386, 0.799972, 0.617359), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-tongue.001": {"rot": Quaternion(-0.185163, -0.000000, 0.000000, 0.982708), "pos": Vector3(-0.000000, 0.019861, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-tongue.002": {"rot": Quaternion(-0.360018, -0.000000, 0.000000, 0.932945), "pos": Vector3(-0.000000, 0.026374, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-upper_arm.L": {"rot": Quaternion(-0.167283, 0.651432, -0.646416, 0.360275), "pos": Vector3(0.128669, 0.242288, 0.019464), "scale": Vector3(0.994823, 0.994823, 0.994823)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(0.000000, 0.031689, -0.000000, 0.999498), "pos": Vector3(0.000286, 0.140741, 0.000324), "scale": Vector3(1.000001, 1.000001, 1.000001)},
	"DEF-upper_arm.R": {"rot": Quaternion(-0.167809, -0.647541, 0.656857, 0.347950), "pos": Vector3(-0.131392, 0.241580, 0.019033), "scale": Vector3(0.994822, 0.994822, 0.994822)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(0.000000, -0.034612, -0.000000, 0.999401), "pos": Vector3(-0.000290, 0.140852, 0.000287), "scale": Vector3(1.000001, 1.000001, 1.000001)},
	"breast.L.002": {"rot": Quaternion(0.141074, 0.035072, 0.122047, 0.981821), "pos": Vector3(0.000006, 0.050624, 0.000002), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.L.004": {"rot": Quaternion(0.089745, 0.051239, 0.849705, 0.517032), "pos": Vector3(0.567023, -0.025378, -0.965622), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"breast.R.002": {"rot": Quaternion(0.141074, -0.035072, -0.122047, 0.981821), "pos": Vector3(0.000007, 0.050645, -0.000003), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.R.004": {"rot": Quaternion(0.062839, 0.091894, 0.502910, 0.857139), "pos": Vector3(0.395488, 0.138955, -0.972048), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"butt.l": {"rot": Quaternion(0.077349, 0.892754, 0.205694, -0.393317), "pos": Vector3(-0.216683, 0.806901, 0.306761), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"butt.r": {"rot": Quaternion(0.016909, -0.319934, -0.244888, 0.915088), "pos": Vector3(-0.006992, 0.860372, 0.127714), "scale": Vector3(1.033881, 1.033881, 1.033881)},
}

## Peca (penis_hibana.glb): postura base do esqueleto da peca
## (15 ossos, locais no espaco do esqueleto, medidos no hibana_boner.blend, frame
## base 230). O no do modelo fica na identidade — a peca e posada
## como um personagem (captura a dobra da haste, que um transform
## rigido do no nao captura).
## DESVIO DELIBERADO (2026-12-10, Fidelidade V30, V-VAL-11): o "root" foi
## re-mirado (79,1 deg) para o eixo passar pela ancora vaginal — na fonte a peca
## aponta para o lado (+X, horizontal), 150 mm ao lado da ancora, sem tocar nela
## em nenhum ponto (medido no HEAD 2f65863). A escala (ereta) e a dobra da haste
## nao foram tocadas; so rotacao + posicao do root. A BASE_POSE dela nao foi tocada.
const PENIS_BASE_POSE := {
	"Bone": {"rot": Quaternion(0.106102, 0.129582, 0.985815, -0.010904), "pos": Vector3(-0.015890, 0.001986, -0.025532), "scale": Vector3(1.259852, 0.829683, 1.191709)},
	"Bone.001": {"rot": Quaternion(-0.055096, -0.024440, 0.091326, 0.993995), "pos": Vector3(0.005590, 0.139134, -0.004967), "scale": Vector3(1.148128, 1.312626, 1.148244)},
	"Bone.002": {"rot": Quaternion(-0.033966, -0.059952, -0.014141, 0.997523), "pos": Vector3(0.006541, 0.130573, 0.007186), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-Bone": {"rot": Quaternion(0.100977, 0.172183, 0.979613, 0.022693), "pos": Vector3(-0.015890, 0.001986, -0.025532), "scale": Vector3(1.278382, 0.805956, 1.209559)},
	"DEF-Bone.001": {"rot": Quaternion(-0.043442, -0.036346, 0.186429, 0.980834), "pos": Vector3(-0.002358, 0.137801, 0.012923), "scale": Vector3(1.220506, 1.278783, 1.166698)},
	"DEF-Bone.002": {"rot": Quaternion(-0.118095, -0.067334, -0.018900, 0.990536), "pos": Vector3(-0.000061, 0.135224, 0.000007), "scale": Vector3(0.980745, 1.031490, 1.006825)},
	"ORG-Bone": {"rot": Quaternion(0.100977, 0.172183, 0.979613, 0.022693), "pos": Vector3(-0.015890, 0.001986, -0.025532), "scale": Vector3(1.278382, 0.805955, 1.209559)},
	"ORG-Bone.001": {"rot": Quaternion(-0.043442, -0.036346, 0.186429, 0.980834), "pos": Vector3(-0.002358, 0.137801, 0.012923), "scale": Vector3(1.220506, 1.278783, 1.166698)},
	"ORG-Bone.002": {"rot": Quaternion(-0.118095, -0.067334, -0.018900, 0.990536), "pos": Vector3(-0.000061, 0.135224, 0.000007), "scale": Vector3(0.980745, 1.031490, 1.006825)},
	"balls.bone": {"rot": Quaternion(0.998003, 0.000414, -0.001969, -0.063127), "pos": Vector3(0.000080, 0.007671, -0.065414), "scale": Vector3(1.000000, 1.000707, 1.000011)},
	"root": {"rot": Quaternion(0.847492, -0.032294, -0.487638, -0.207179), "pos": Vector3(-0.065192, 0.850054, -0.066792), "scale": Vector3(1.742632, 1.616788, 1.617105)},
	"tweak_Bone": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"tweak_Bone.001": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"tweak_Bone.002": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"tweak_Bone.003": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.138603, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
}


func penis_base_pose() -> Dictionary:
	return PENIS_BASE_POSE


func male_base_pose() -> Dictionary:
	return MALE_BASE_POSE


func apply_to_character(model: Node3D) -> void:
	if model == null:
		return
	model.position = Vector3.ZERO
	model.rotation = Vector3.ZERO
	model.scale = Vector3.ONE


## Frame de Blender correspondente a `seconds` dentro do foco.
func frame_for_time(seconds: float) -> float:
	return FOCUS_START_FRAME + seconds * FPS


## Fase do ciclo de thrust (0..1): 0 no pico medido (frame 220), com
## periodo de 40 frames. O quadril e a haste compartilham este ciclo.
func cycle_phase(frame: float) -> float:
	return fposmod(frame - CYCLE_PEAK_FRAME, CYCLE_FRAMES) / CYCLE_FRAMES


## Amplitude senoidal de um canal: metade da faixa medida. O valor e
## amp * cos(TAU * fase): maximo na fase 0 (pico medido, frame 220).
func _chan(frame: float, range_value: float) -> float:
	return 0.5 * range_value * cos(TAU * cycle_phase(frame))


## Inclinacao do quadril em graus (faixa medida: 13,94 deg), em fase
## com o ciclo de thrust.
func hips_pitch_deg(frame: float) -> float:
	return _chan(frame, HIPS_ROTX_RANGE_DEG)


## Subida/descida do quadril em mm (faixa medida: 61,3 mm), em fase
## com o ciclo de thrust. Blender Z (altura) -> Godot Y.
func hips_rise_mm(frame: float) -> float:
	return _chan(frame, HIPS_LOCZ_RANGE_MM)


## Deslocamento lateral do quadril em mm (faixa medida: 12,6 mm).
## Blender Y (profundidade) -> Godot Z.
func hips_depth_mm(frame: float) -> float:
	return _chan(frame, HIPS_LOCY_RANGE_MM)


## Balanco da haste em graus (faixa medida por osso): `Bone` 51,71 deg,
## `Bone.002` 37,40 deg, `Bone.001` 25,98 deg. Em fase com o thrust.
func shaft_swing_deg(frame: float) -> float:
	return _chan(frame, SHAFT_BONE_ROTX_RANGE_DEG)


func shaft_swing_002_deg(frame: float) -> float:
	return _chan(frame, SHAFT_BONE_002_ROTX_RANGE_DEG)


func shaft_swing_001_deg(frame: float) -> float:
	return _chan(frame, SHAFT_BONE_001_ROTX_RANGE_DEG)


## Escala do `root` da peca no tempo de jogo (s desde o inicio da pose):
## cresce de murcha para ereta nos primeiros 8,29 s (curva medida no
## Blender, PIECE_GROWTH_KEYS), depois fica ereta (a escala final bate o
## PENIS_BASE_POSE). O palco aplica no osso `root` da peca todo frame.
func piece_root_scale(time_s: float) -> Vector3:
	if time_s <= 0.0:
		var k0: Array = PIECE_GROWTH_KEYS[0]
		return Vector3(k0[1], k0[2], k0[3])
	if time_s >= PIECE_GROWTH_DURATION:
		var kl: Array = PIECE_GROWTH_KEYS[PIECE_GROWTH_KEYS.size() - 1]
		return Vector3(kl[1], kl[2], kl[3])
	for i in range(PIECE_GROWTH_KEYS.size() - 1):
		var a: Array = PIECE_GROWTH_KEYS[i]
		var b: Array = PIECE_GROWTH_KEYS[i + 1]
		if time_s >= float(a[0]) and time_s <= float(b[0]):
			var f: float = (time_s - float(a[0])) / maxf(float(b[0]) - float(a[0]), 0.0001)
			return Vector3(
				lerpf(float(a[1]), float(b[1]), f),
				lerpf(float(a[2]), float(b[2]), f),
				lerpf(float(a[3]), float(b[3]), f)
			)
	var kl2: Array = PIECE_GROWTH_KEYS[PIECE_GROWTH_KEYS.size() - 1]
	return Vector3(kl2[1], kl2[2], kl2[3])


## Deslocamento da ponta da haste em mm ao longo do balanco. A haste
## tem ~52 deg de balanco na base; a ponta acompanha o ciclo de thrust.
func thrust_mm(frame: float) -> float:
	return hips_rise_mm(frame)


func describe() -> String:
	return "boner: thrust vaginal (f200-400), ciclo 40f 0,6 Hz, quadril 13,94 deg / 61,3 mm, haste 51,7 deg, sem jiggle, sem fluido"
