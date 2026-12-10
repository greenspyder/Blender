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
const BASE_POSE := {
	"DEF-ass.L": {"rot": Quaternion(0.569358, 0.293710, -0.553813, 0.531843), "pos": Vector3(0.149860, 0.078651, 0.074496), "scale": Vector3(0.930736, 0.921721, 0.930120)},
	"DEF-ass.R": {"rot": Quaternion(0.512989, -0.379700, 0.661058, 0.394555), "pos": Vector3(-0.130562, 0.067837, 0.016589), "scale": Vector3(0.930953, 0.921976, 0.929652)},
	"DEF-breast.L": {"rot": Quaternion(-0.024529, 0.233969, 0.971915, -0.006167), "pos": Vector3(0.090422, 0.102523, -0.046693), "scale": Vector3(0.999557, 1.000631, 0.999812)},
	"DEF-breast.R": {"rot": Quaternion(0.024414, 0.233981, 0.971918, 0.005704), "pos": Vector3(-0.090553, 0.102448, -0.046728), "scale": Vector3(0.999530, 1.000631, 0.999840)},
	"DEF-brow.B.L": {"rot": Quaternion(0.041210, 0.563887, 0.506379, 0.651086), "pos": Vector3(0.123332, 0.069158, 0.144624), "scale": Vector3(0.999993, 1.000013, 0.999994)},
	"DEF-brow.B.L.001": {"rot": Quaternion(-0.229550, 0.003133, 0.013944, 0.973192), "pos": Vector3(-0.000001, 0.034677, -0.000001), "scale": Vector3(1.000007, 0.999989, 1.000004)},
	"DEF-brow.B.L.002": {"rot": Quaternion(-0.258750, 0.007960, 0.051261, 0.964550), "pos": Vector3(0.000000, 0.035310, 0.000001), "scale": Vector3(0.999997, 1.000005, 0.999997)},
	"DEF-brow.B.L.003": {"rot": Quaternion(-0.197354, 0.004238, 0.070542, 0.977782), "pos": Vector3(0.000001, 0.020231, 0.000001), "scale": Vector3(1.000004, 0.999994, 1.000003)},
	"DEF-brow.B.L.004": {"rot": Quaternion(-0.432921, 0.111875, 0.894434, 0.007151), "pos": Vector3(0.032513, 0.073461, 0.181928), "scale": Vector3(1.000001, 0.999998, 1.000001)},
	"DEF-brow.B.R": {"rot": Quaternion(0.041210, -0.563886, -0.506384, 0.651084), "pos": Vector3(-0.123332, 0.069157, 0.144624), "scale": Vector3(0.999997, 1.000007, 0.999996)},
	"DEF-brow.B.R.001": {"rot": Quaternion(-0.229538, -0.003130, -0.013934, 0.973195), "pos": Vector3(-0.000000, 0.034678, -0.000001), "scale": Vector3(1.000003, 0.999997, 1.000001)},
	"DEF-brow.B.R.002": {"rot": Quaternion(-0.258766, -0.007961, -0.051269, 0.964546), "pos": Vector3(0.000000, 0.035312, 0.000000), "scale": Vector3(0.999999, 1.000002, 0.999999)},
	"DEF-brow.B.R.003": {"rot": Quaternion(-0.197347, -0.004238, -0.070541, 0.977783), "pos": Vector3(0.000000, 0.020230, 0.000001), "scale": Vector3(0.999997, 1.000006, 0.999997)},
	"DEF-brow.B.R.004": {"rot": Quaternion(0.432922, 0.111876, 0.894434, -0.007150), "pos": Vector3(-0.032513, 0.073462, 0.181928), "scale": Vector3(0.999998, 1.000002, 0.999998)},
	"DEF-brow.T.L": {"rot": Quaternion(-0.051945, -0.390876, -0.016593, 0.918826), "pos": Vector3(0.126827, 0.033004, 0.129647), "scale": Vector3(1.000000, 0.999999, 1.000001)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.646072, -0.312789, 0.189591, 0.669932), "pos": Vector3(0.131749, 0.101829, 0.123936), "scale": Vector3(0.999999, 1.000001, 1.000000)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.220140, -0.002709, 0.256121, 0.941240), "pos": Vector3(0.000001, 0.087773, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.L.003": {"rot": Quaternion(0.791849, -0.218505, 0.554800, 0.132009), "pos": Vector3(0.030208, 0.097741, 0.200899), "scale": Vector3(1.000001, 0.999998, 1.000001)},
	"DEF-brow.T.R": {"rot": Quaternion(-0.051945, 0.390876, 0.016592, 0.918827), "pos": Vector3(-0.126827, 0.033004, 0.129647), "scale": Vector3(1.000001, 0.999998, 1.000001)},
	"DEF-brow.T.R.001": {"rot": Quaternion(0.646073, 0.312788, -0.189591, 0.669932), "pos": Vector3(-0.131750, 0.101829, 0.123935), "scale": Vector3(0.999999, 1.000001, 0.999999)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.220140, 0.002709, -0.256122, 0.941240), "pos": Vector3(-0.000001, 0.087774, -0.000001), "scale": Vector3(0.999999, 1.000002, 0.999999)},
	"DEF-brow.T.R.003": {"rot": Quaternion(0.791850, 0.218505, -0.554800, 0.132009), "pos": Vector3(-0.030208, 0.097741, 0.200898), "scale": Vector3(1.000002, 0.999997, 1.000001)},
	"DEF-cheek.B.L": {"rot": Quaternion(-0.564690, -0.295365, -0.342805, 0.690195), "pos": Vector3(0.033815, -0.059402, 0.194183), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.652891, 0.000207, 0.079146, 0.753305), "pos": Vector3(0.000000, 0.113510, 0.000001), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-cheek.B.R": {"rot": Quaternion(-0.564690, 0.295364, 0.342805, 0.690195), "pos": Vector3(-0.033815, -0.059402, 0.194183), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.652891, -0.000207, -0.079145, 0.753306), "pos": Vector3(-0.000000, 0.113510, -0.000000), "scale": Vector3(1.000000, 1.000001, 0.999999)},
	"DEF-cheek.T.L": {"rot": Quaternion(0.809959, -0.361995, -0.417362, 0.196814), "pos": Vector3(0.126827, 0.033004, 0.129647), "scale": Vector3(1.000002, 0.999996, 1.000002)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.367914, 0.008668, 0.499024, 0.784563), "pos": Vector3(0.000000, 0.074058, -0.000000), "scale": Vector3(1.000002, 0.999997, 1.000001)},
	"DEF-cheek.T.R": {"rot": Quaternion(0.809959, 0.361993, 0.417363, 0.196814), "pos": Vector3(-0.126827, 0.033004, 0.129647), "scale": Vector3(1.000001, 0.999999, 1.000001)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.367915, -0.008668, -0.499026, 0.784562), "pos": Vector3(0.000000, 0.074058, -0.000001), "scale": Vector3(1.000001, 0.999996, 1.000001)},
	"DEF-chin": {"rot": Quaternion(-0.680294, -0.000000, -0.000000, 0.732939), "pos": Vector3(0.000000, 0.178152, 0.000001), "scale": Vector3(0.999997, 1.000006, 0.999997)},
	"DEF-chin.001": {"rot": Quaternion(-0.531572, -0.000000, -0.000001, 0.847013), "pos": Vector3(0.000000, 0.022958, 0.000001), "scale": Vector3(1.000008, 0.999991, 1.000001)},
	"DEF-chin.L": {"rot": Quaternion(-0.487964, 0.002501, 0.271545, 0.829547), "pos": Vector3(-0.000000, 0.088358, -0.000001), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-chin.R": {"rot": Quaternion(-0.487964, -0.002500, -0.271545, 0.829547), "pos": Vector3(0.000000, 0.088359, -0.000001), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-ear.L": {"rot": Quaternion(-0.008924, -0.100294, -0.076266, 0.991990), "pos": Vector3(0.136241, -0.013793, 0.054824), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L.001": {"rot": Quaternion(-0.404867, -0.002722, -0.173841, 0.897694), "pos": Vector3(0.000000, 0.045570, -0.000001), "scale": Vector3(0.999999, 1.000000, 0.999999)},
	"DEF-ear.L.002": {"rot": Quaternion(0.873736, 0.008434, 0.371872, -0.313408), "pos": Vector3(0.009500, 0.064059, -0.021942), "scale": Vector3(1.000002, 0.999993, 1.000003)},
	"DEF-ear.L.003": {"rot": Quaternion(-0.535832, 0.003537, -0.193023, 0.821957), "pos": Vector3(-0.000000, 0.041811, -0.000001), "scale": Vector3(0.999997, 1.000000, 1.000003)},
	"DEF-ear.L.004": {"rot": Quaternion(0.660273, 0.002945, 0.261802, 0.703911), "pos": Vector3(0.010692, 0.000264, -0.027301), "scale": Vector3(1.000001, 0.999997, 1.000001)},
	"DEF-ear.R": {"rot": Quaternion(-0.008924, 0.100293, 0.076266, 0.991991), "pos": Vector3(-0.136242, -0.013793, 0.054823), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R.001": {"rot": Quaternion(-0.404866, 0.002723, 0.173842, 0.897694), "pos": Vector3(0.000001, 0.045570, -0.000001), "scale": Vector3(1.000001, 0.999997, 1.000001)},
	"DEF-ear.R.002": {"rot": Quaternion(0.873736, -0.008432, -0.371871, -0.313411), "pos": Vector3(-0.009499, 0.064058, -0.021940), "scale": Vector3(1.000001, 0.999999, 1.000000)},
	"DEF-ear.R.003": {"rot": Quaternion(-0.535836, -0.003536, 0.193027, 0.821954), "pos": Vector3(0.000000, 0.041812, 0.000001), "scale": Vector3(0.999998, 1.000005, 0.999998)},
	"DEF-ear.R.004": {"rot": Quaternion(0.660273, -0.002946, -0.261801, 0.703911), "pos": Vector3(-0.010693, 0.000265, -0.027300), "scale": Vector3(0.999999, 1.000002, 0.999999)},
	"DEF-eye.L": {"rot": Quaternion(0.037602, 0.722383, 0.690388, 0.010679), "pos": Vector3(0.058228, 0.042087, 0.128847), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-eye.R": {"rot": Quaternion(-0.037602, 0.722382, 0.690388, -0.010679), "pos": Vector3(-0.058228, 0.042088, 0.128846), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-eye_iris.L": {"rot": Quaternion(0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, 0.035796, -0.000000), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-eye_iris.R": {"rot": Quaternion(0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000001, 0.035797, 0.000000), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-eye_master.L": {"rot": Quaternion(-0.002291, 0.000001, -0.022724, 0.999739), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_master.R": {"rot": Quaternion(-0.002291, -0.000001, 0.022724, 0.999739), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(1.000001, 1.000000, 1.000001)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.128512, -0.011999, -0.044916, 0.990618), "pos": Vector3(-0.000688, 0.070384, 0.000216), "scale": Vector3(1.000001, 0.999999, 1.000000)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.128512, 0.012000, 0.044915, 0.990618), "pos": Vector3(0.000689, 0.070385, 0.000215), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-f_index.02.L": {"rot": Quaternion(0.111573, 0.001199, -0.015073, 0.993641), "pos": Vector3(-0.000001, 0.050258, -0.000004), "scale": Vector3(1.000000, 1.001466, 0.998536)},
	"DEF-f_index.02.R": {"rot": Quaternion(-0.129236, -0.004590, 0.014418, 0.991498), "pos": Vector3(-0.000000, 0.050617, 0.000001), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-f_index.03.L": {"rot": Quaternion(0.230360, 0.009427, 0.007036, 0.973034), "pos": Vector3(-0.000000, 0.027771, -0.000006), "scale": Vector3(1.000007, 1.003646, 0.996361)},
	"DEF-f_index.03.R": {"rot": Quaternion(-0.007836, -0.007365, -0.008969, 0.999902), "pos": Vector3(-0.000001, 0.027973, -0.000000), "scale": Vector3(1.000001, 0.999998, 1.000000)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.063700, -0.070811, 0.057247, 0.993806), "pos": Vector3(0.000114, 0.071180, -0.000437), "scale": Vector3(1.000000, 0.999998, 1.000000)},
	"DEF-f_middle.01.R": {"rot": Quaternion(0.063701, 0.070811, -0.057247, 0.993806), "pos": Vector3(-0.000113, 0.071180, -0.000438), "scale": Vector3(0.999999, 1.000000, 1.000001)},
	"DEF-f_middle.02.L": {"rot": Quaternion(0.128645, 0.025115, -0.027891, 0.990980), "pos": Vector3(-0.000000, 0.059834, -0.000004), "scale": Vector3(1.000001, 1.000929, 0.999075)},
	"DEF-f_middle.02.R": {"rot": Quaternion(-0.112145, -0.031156, 0.021045, 0.992980), "pos": Vector3(-0.000001, 0.060259, 0.000001), "scale": Vector3(1.000001, 1.000000, 0.999999)},
	"DEF-f_middle.03.L": {"rot": Quaternion(0.221077, -0.025555, 0.009914, 0.974871), "pos": Vector3(-0.000001, 0.025066, -0.000006), "scale": Vector3(1.000021, 1.003101, 0.996885)},
	"DEF-f_middle.03.R": {"rot": Quaternion(-0.017633, 0.027135, -0.003598, 0.999470), "pos": Vector3(0.000000, 0.025249, -0.000001), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(0.032005, -0.063840, 0.147957, 0.986412), "pos": Vector3(0.000750, 0.072488, 0.000036), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(0.032005, 0.063840, -0.147957, 0.986412), "pos": Vector3(-0.000750, 0.072486, 0.000036), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(0.119283, -0.029264, 0.050610, 0.991138), "pos": Vector3(0.000001, 0.044281, -0.000004), "scale": Vector3(1.000001, 1.000614, 0.999389)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(-0.121127, 0.039979, -0.042275, 0.990930), "pos": Vector3(-0.000001, 0.044601, 0.000000), "scale": Vector3(1.000000, 0.999993, 1.000000)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(0.212478, -0.030600, 0.021524, 0.976449), "pos": Vector3(0.000001, 0.019634, -0.000006), "scale": Vector3(1.000173, 1.002433, 0.997404)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(-0.026354, 0.034491, -0.013980, 0.998960), "pos": Vector3(0.000001, 0.019781, 0.000000), "scale": Vector3(1.000000, 1.000006, 0.999999)},
	"DEF-f_ring.01.L": {"rot": Quaternion(0.041020, -0.007550, 0.118805, 0.992041), "pos": Vector3(0.000652, 0.072233, -0.000214), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-f_ring.01.R": {"rot": Quaternion(0.041020, 0.007550, -0.118805, 0.992041), "pos": Vector3(-0.000651, 0.072233, -0.000213), "scale": Vector3(1.000001, 0.999998, 1.000000)},
	"DEF-f_ring.02.L": {"rot": Quaternion(0.119551, -0.000565, 0.006797, 0.992805), "pos": Vector3(-0.000001, 0.060164, -0.000005), "scale": Vector3(1.000001, 1.000508, 0.999493)},
	"DEF-f_ring.02.R": {"rot": Quaternion(-0.121369, 0.001798, -0.006545, 0.992584), "pos": Vector3(0.000000, 0.060593, -0.000001), "scale": Vector3(0.999999, 1.000004, 1.000000)},
	"DEF-f_ring.03.L": {"rot": Quaternion(0.221931, -0.061553, 0.018841, 0.972935), "pos": Vector3(0.000002, 0.023718, -0.000006), "scale": Vector3(1.000209, 1.002754, 0.997043)},
	"DEF-f_ring.03.R": {"rot": Quaternion(-0.016412, 0.064039, -0.003846, 0.997805), "pos": Vector3(-0.000001, 0.023893, 0.000001), "scale": Vector3(1.000001, 0.999998, 0.999999)},
	"DEF-foot.L": {"rot": Quaternion(0.885659, -0.173789, -0.038915, -0.428824), "pos": Vector3(-0.000001, 0.238054, 0.000001), "scale": Vector3(0.908972, 1.064102, 1.090076)},
	"DEF-foot.R": {"rot": Quaternion(0.888977, 0.230432, -0.093293, -0.384601), "pos": Vector3(0.000000, 0.238055, 0.000003), "scale": Vector3(0.986593, 1.019510, 1.034250)},
	"DEF-forearm.L": {"rot": Quaternion(0.733133, 0.001656, 0.006925, 0.680048), "pos": Vector3(-0.004154, 0.115705, 0.000101), "scale": Vector3(0.934938, 0.792201, 1.357761)},
	"DEF-forearm.L.001": {"rot": Quaternion(-0.003889, -0.194084, -0.000375, 0.980977), "pos": Vector3(-0.002255, 0.091642, 0.001897), "scale": Vector3(1.024661, 0.999471, 0.975259)},
	"DEF-forearm.R": {"rot": Quaternion(0.054363, -0.010629, -0.004142, 0.998456), "pos": Vector3(-0.000225, 0.115704, -0.003644), "scale": Vector3(0.999998, 0.999998, 0.999998)},
	"DEF-forearm.R.001": {"rot": Quaternion(0.000000, -0.104241, -0.000000, 0.994552), "pos": Vector3(-0.000227, 0.090174, -0.003561), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.L": {"rot": Quaternion(0.705476, -0.012411, 0.705352, 0.068031), "pos": Vector3(0.035284, 0.142044, 0.197388), "scale": Vector3(1.000000, 1.000002, 1.000000)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.768541, -0.013485, 0.621031, 0.153245), "pos": Vector3(0.081553, 0.144210, 0.181654), "scale": Vector3(1.000003, 0.999993, 1.000004)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.937078, -0.048549, 0.345072, 0.021279), "pos": Vector3(0.135652, 0.138548, 0.123701), "scale": Vector3(1.000000, 0.999999, 1.000001)},
	"DEF-forehead.R": {"rot": Quaternion(0.705480, 0.012410, -0.705348, 0.068031), "pos": Vector3(-0.035284, 0.142045, 0.197388), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.R.001": {"rot": Quaternion(0.768542, 0.013485, -0.621030, 0.153245), "pos": Vector3(-0.081553, 0.144210, 0.181655), "scale": Vector3(1.000004, 0.999992, 1.000004)},
	"DEF-forehead.R.002": {"rot": Quaternion(0.937078, 0.048550, -0.345072, 0.021277), "pos": Vector3(-0.135652, 0.138548, 0.123701), "scale": Vector3(1.000001, 0.999999, 1.000001)},
	"DEF-hand.L": {"rot": Quaternion(-0.163478, -0.197349, -0.211846, 0.943106), "pos": Vector3(-0.001260, 0.091670, 0.003409), "scale": Vector3(0.998531, 0.998531, 0.998531)},
	"DEF-hand.R": {"rot": Quaternion(0.512583, -0.104683, -0.636786, 0.566395), "pos": Vector3(-0.000960, 0.090203, -0.003438), "scale": Vector3(0.992103, 1.019343, 0.994484)},
	"DEF-jaw": {"rot": Quaternion(-0.410706, 0.000001, -0.000000, 0.911768), "pos": Vector3(0.000001, 0.135587, 0.048109), "scale": Vector3(1.000000, 1.000000, 0.999999)},
	"DEF-jaw.L": {"rot": Quaternion(0.290804, -0.046983, 0.162035, 0.941791), "pos": Vector3(0.135877, 0.000000, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw.L.001": {"rot": Quaternion(-0.300644, 0.000699, 0.160882, 0.940069), "pos": Vector3(-0.000000, 0.068086, 0.000001), "scale": Vector3(0.999999, 0.999999, 1.000000)},
	"DEF-jaw.R": {"rot": Quaternion(0.290804, 0.046983, -0.162035, 0.941791), "pos": Vector3(-0.135877, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000001, 0.999999)},
	"DEF-jaw.R.001": {"rot": Quaternion(-0.300644, -0.000699, -0.160883, 0.940069), "pos": Vector3(0.000000, 0.068087, 0.000002), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-jaw_master": {"rot": Quaternion(0.949135, -0.000000, 0.000000, 0.314870), "pos": Vector3(-0.000000, 0.014011, 0.065754), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.L": {"rot": Quaternion(0.219368, -0.554634, 0.630205, 0.497092), "pos": Vector3(0.020573, 0.039416, -0.007266), "scale": Vector3(1.000023, 0.999956, 1.000023)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.106857, -0.017451, -0.129197, 0.985690), "pos": Vector3(0.000000, 0.009839, 0.000001), "scale": Vector3(0.999966, 1.000069, 0.999965)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.244341, -0.025402, -0.152471, 0.957290), "pos": Vector3(-0.000001, 0.012902, -0.000001), "scale": Vector3(1.000006, 0.999992, 1.000001)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.022247, -0.014029, -0.329845, 0.943668), "pos": Vector3(0.000001, 0.014824, 0.000000), "scale": Vector3(1.000002, 0.999990, 1.000009)},
	"DEF-lid.B.R": {"rot": Quaternion(-0.219375, -0.554632, 0.630198, -0.497100), "pos": Vector3(-0.020573, 0.039417, -0.007267), "scale": Vector3(0.999991, 1.000021, 0.999989)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.106857, 0.017453, 0.129184, 0.985692), "pos": Vector3(0.000000, 0.009839, 0.000000), "scale": Vector3(1.000014, 0.999970, 1.000014)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.244349, 0.025401, 0.152476, 0.957288), "pos": Vector3(-0.000001, 0.012904, -0.000000), "scale": Vector3(0.999988, 1.000022, 0.999991)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.022238, 0.014026, 0.329831, 0.943674), "pos": Vector3(0.000000, 0.014822, -0.000000), "scale": Vector3(1.000019, 0.999954, 1.000027)},
	"DEF-lid.T.L": {"rot": Quaternion(0.590297, 0.386473, -0.005158, 0.708634), "pos": Vector3(-0.021216, 0.034006, -0.000833), "scale": Vector3(0.999978, 1.000047, 0.999978)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.143590, 0.034858, -0.359381, 0.921419), "pos": Vector3(0.000001, 0.011556, 0.000000), "scale": Vector3(1.000003, 0.999968, 1.000028)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.170141, 0.033700, -0.199030, 0.964522), "pos": Vector3(-0.000000, 0.016796, 0.000001), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.245829, 0.000165, -0.316593, 0.916153), "pos": Vector3(-0.000000, 0.011414, -0.000000), "scale": Vector3(1.000011, 0.999980, 1.000008)},
	"DEF-lid.T.R": {"rot": Quaternion(0.590298, -0.386471, 0.005155, 0.708634), "pos": Vector3(0.021214, 0.034006, -0.000835), "scale": Vector3(0.999954, 1.000091, 0.999955)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.143588, -0.034859, 0.359379, 0.921420), "pos": Vector3(0.000001, 0.011554, 0.000000), "scale": Vector3(1.000000, 0.999951, 1.000048)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.170140, -0.033701, 0.199038, 0.964521), "pos": Vector3(-0.000000, 0.016797, -0.000000), "scale": Vector3(1.000002, 0.999997, 1.000001)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.245834, -0.000165, 0.316594, 0.916152), "pos": Vector3(0.000001, 0.011413, -0.000001), "scale": Vector3(0.999994, 1.000019, 0.999988)},
	"DEF-lip.B.L": {"rot": Quaternion(-0.479729, -0.440975, -0.415603, 0.634567), "pos": Vector3(0.000001, -0.071063, 0.208979), "scale": Vector3(1.000005, 0.999990, 1.000005)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.085819, 0.029626, 0.159599, 0.982998), "pos": Vector3(-0.000000, 0.018578, -0.000000), "scale": Vector3(0.999989, 1.000023, 0.999988)},
	"DEF-lip.B.R": {"rot": Quaternion(-0.479735, 0.440971, 0.415605, 0.634564), "pos": Vector3(0.000001, -0.071063, 0.208979), "scale": Vector3(0.999999, 1.000003, 0.999999)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.085832, -0.029628, -0.159598, 0.982997), "pos": Vector3(-0.000000, 0.018579, 0.000000), "scale": Vector3(1.000000, 0.999998, 1.000001)},
	"DEF-lip.T.L": {"rot": Quaternion(-0.635540, -0.380141, -0.407546, 0.534311), "pos": Vector3(0.000001, -0.052668, 0.216827), "scale": Vector3(0.999996, 1.000009, 0.999995)},
	"DEF-lip.T.L.001": {"rot": Quaternion(0.000440, -0.081714, 0.194742, 0.977445), "pos": Vector3(0.000001, 0.019884, -0.000001), "scale": Vector3(1.000008, 0.999981, 1.000010)},
	"DEF-lip.T.R": {"rot": Quaternion(-0.635545, 0.380137, 0.407548, 0.534307), "pos": Vector3(0.000001, -0.052668, 0.216827), "scale": Vector3(1.000005, 0.999991, 1.000005)},
	"DEF-lip.T.R.001": {"rot": Quaternion(0.000453, 0.081712, -0.194736, 0.977446), "pos": Vector3(-0.000001, 0.019885, -0.000000), "scale": Vector3(0.999996, 1.000009, 0.999995)},
	"DEF-nose": {"rot": Quaternion(0.975814, -0.000000, 0.000001, 0.218602), "pos": Vector3(-0.000000, 0.044404, 0.198850), "scale": Vector3(1.000002, 0.999996, 1.000001)},
	"DEF-nose.001": {"rot": Quaternion(-0.143641, 0.000000, -0.000000, 0.989630), "pos": Vector3(0.000001, 0.028351, 0.000001), "scale": Vector3(0.999998, 1.000006, 0.999998)},
	"DEF-nose.002": {"rot": Quaternion(0.969703, -0.000000, 0.000000, -0.244288), "pos": Vector3(0.000000, -0.009574, 0.236256), "scale": Vector3(0.999999, 1.000003, 0.999999)},
	"DEF-nose.003": {"rot": Quaternion(0.257620, 0.000000, -0.000001, 0.966246), "pos": Vector3(-0.000001, 0.019785, -0.000001), "scale": Vector3(1.000000, 1.000001, 0.999999)},
	"DEF-nose.004": {"rot": Quaternion(0.995800, -0.000000, 0.000001, 0.091558), "pos": Vector3(-0.000000, -0.035138, 0.213786), "scale": Vector3(0.999992, 1.000017, 0.999991)},
	"DEF-nose.L": {"rot": Quaternion(-0.000047, -0.177226, 0.008007, 0.984138), "pos": Vector3(0.000000, 0.057656, -0.000000), "scale": Vector3(0.999997, 1.000005, 0.999998)},
	"DEF-nose.L.001": {"rot": Quaternion(-0.134787, 0.815496, 0.498709, 0.260935), "pos": Vector3(0.021422, -0.030378, 0.203103), "scale": Vector3(0.999999, 1.000001, 0.999999)},
	"DEF-nose.R": {"rot": Quaternion(-0.000047, 0.177226, -0.008007, 0.984138), "pos": Vector3(-0.000001, 0.057656, -0.000000), "scale": Vector3(1.000003, 0.999996, 1.000003)},
	"DEF-nose.R.001": {"rot": Quaternion(0.134787, 0.815497, 0.498708, -0.260935), "pos": Vector3(-0.021420, -0.030377, 0.203103), "scale": Vector3(1.000001, 0.999999, 1.000001)},
	"DEF-palm.01.L": {"rot": Quaternion(0.012483, 0.735519, 0.073815, 0.673355), "pos": Vector3(-0.002439, 0.022886, 0.013469), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-palm.01.R": {"rot": Quaternion(0.012482, -0.735519, -0.073815, 0.673355), "pos": Vector3(0.002439, 0.022886, 0.013470), "scale": Vector3(0.999999, 1.000000, 1.000000)},
	"DEF-palm.02.L": {"rot": Quaternion(-0.003358, 0.740178, -0.008756, 0.672345), "pos": Vector3(-0.005718, 0.026009, 0.000294), "scale": Vector3(1.000001, 1.000000, 1.000001)},
	"DEF-palm.02.R": {"rot": Quaternion(-0.003358, -0.740178, 0.008756, 0.672346), "pos": Vector3(0.005718, 0.026010, 0.000294), "scale": Vector3(0.999999, 0.999999, 1.000000)},
	"DEF-palm.03.L": {"rot": Quaternion(-0.026702, 0.705052, -0.051861, 0.706752), "pos": Vector3(-0.006327, 0.025456, -0.012324), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.03.R": {"rot": Quaternion(-0.026702, -0.705052, 0.051861, 0.706752), "pos": Vector3(0.006328, 0.025457, -0.012324), "scale": Vector3(0.999999, 1.000000, 1.000000)},
	"DEF-palm.04.L": {"rot": Quaternion(-0.035085, 0.741244, -0.079435, 0.665595), "pos": Vector3(-0.005608, 0.023180, -0.024622), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.04.R": {"rot": Quaternion(-0.035085, -0.741244, 0.079435, 0.665595), "pos": Vector3(0.005609, 0.023181, -0.024621), "scale": Vector3(0.999999, 1.000000, 1.000001)},
	"DEF-pelvis.L": {"rot": Quaternion(0.200787, 0.901634, 0.266671, -0.275005), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(0.999159, 1.000800, 1.000044)},
	"DEF-pelvis.R": {"rot": Quaternion(-0.201412, 0.901493, 0.266860, 0.274827), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(1.000845, 0.999205, 0.999952)},
	"DEF-shin.L": {"rot": Quaternion(0.903772, -0.090646, 0.237531, 0.344323), "pos": Vector3(0.000004, 0.230041, -0.000005), "scale": Vector3(1.112050, 0.810358, 1.109694)},
	"DEF-shin.L.001": {"rot": Quaternion(0.000000, 0.178918, -0.000000, 0.983864), "pos": Vector3(-0.000000, 0.238056, -0.000002), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shin.R": {"rot": Quaternion(0.863855, 0.166839, -0.355341, 0.315676), "pos": Vector3(-0.000005, 0.230043, -0.000003), "scale": Vector3(1.087534, 0.849366, 1.082643)},
	"DEF-shin.R.001": {"rot": Quaternion(0.000000, -0.232752, 0.000000, 0.972536), "pos": Vector3(0.000001, 0.238057, -0.000001), "scale": Vector3(0.999999, 1.000000, 0.999999)},
	"DEF-shoulder.L": {"rot": Quaternion(-0.421136, -0.421339, -0.567807, 0.568077), "pos": Vector3(0.031069, 0.116417, 0.002973), "scale": Vector3(0.999659, 0.999542, 1.000799)},
	"DEF-shoulder.R": {"rot": Quaternion(-0.421339, 0.421136, 0.568077, 0.567807), "pos": Vector3(-0.031197, 0.116391, 0.002961), "scale": Vector3(0.999658, 0.999542, 1.000799)},
	"DEF-spine": {"rot": Quaternion(0.732656, -0.668170, 0.111778, -0.065345), "pos": Vector3(-0.069719, -0.012346, 0.413404), "scale": Vector3(1.086874, 1.073831, 1.073831)},
	"DEF-spine.001": {"rot": Quaternion(-0.292998, -0.001113, -0.004234, 0.956103), "pos": Vector3(0.000000, 0.148367, 0.000000), "scale": Vector3(1.072849, 0.868807, 1.072849)},
	"DEF-spine.002": {"rot": Quaternion(-0.214086, -0.002640, 0.008179, 0.976777), "pos": Vector3(-0.000000, 0.140028, -0.000003), "scale": Vector3(0.833576, 1.171906, 0.876542)},
	"DEF-spine.003": {"rot": Quaternion(-0.068273, 0.002182, -0.003327, 0.997659), "pos": Vector3(0.000001, 0.115105, 0.000001), "scale": Vector3(1.029360, 0.889368, 1.031691)},
	"DEF-spine.004": {"rot": Quaternion(0.212565, -0.002059, 0.000342, 0.977145), "pos": Vector3(-0.000001, 0.106382, -0.000002), "scale": Vector3(0.998985, 1.001800, 0.999218)},
	"DEF-spine.005": {"rot": Quaternion(-0.030486, 0.000009, -0.000444, 0.999535), "pos": Vector3(0.000001, 0.067644, 0.000001), "scale": Vector3(0.999886, 1.000232, 0.999881)},
	"DEF-spine.006": {"rot": Quaternion(-0.048528, -0.002042, -0.000037, 0.998820), "pos": Vector3(-0.000001, 0.067497, -0.000002), "scale": Vector3(0.915650, 0.913821, 0.915633)},
	"DEF-teeth.B": {"rot": Quaternion(0.884117, 0.000000, -0.000000, 0.467266), "pos": Vector3(0.000001, 0.146239, -0.054980), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-teeth.T": {"rot": Quaternion(-0.721881, -0.000000, -0.000000, 0.692017), "pos": Vector3(0.000001, -0.039929, 0.202464), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-temple.L": {"rot": Quaternion(0.995016, -0.093222, 0.010780, -0.033721), "pos": Vector3(0.149499, 0.086284, 0.070849), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-temple.R": {"rot": Quaternion(0.995016, 0.093222, -0.010779, -0.033722), "pos": Vector3(-0.149500, 0.086285, 0.070849), "scale": Vector3(1.000001, 1.000000, 1.000000)},
	"DEF-thigh.L": {"rot": Quaternion(0.305023, 0.542435, -0.147638, 0.768719), "pos": Vector3(0.147798, 0.077212, 0.074388), "scale": Vector3(0.928254, 0.930755, 0.923599)},
	"DEF-thigh.L.001": {"rot": Quaternion(0.000000, -0.199120, -0.000000, 0.979975), "pos": Vector3(-0.000001, 0.230022, 0.000001), "scale": Vector3(1.000001, 1.000000, 1.000000)},
	"DEF-thigh.R": {"rot": Quaternion(0.338933, -0.669855, 0.117383, 0.650107), "pos": Vector3(-0.128396, 0.066667, 0.017087), "scale": Vector3(0.927967, 0.933587, 0.921069)},
	"DEF-thigh.R.001": {"rot": Quaternion(0.000000, 0.274544, -0.000000, 0.961574), "pos": Vector3(0.000001, 0.230021, 0.000001), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-thumb.01.L": {"rot": Quaternion(-0.064850, 0.708030, 0.171975, 0.681845), "pos": Vector3(0.000174, -0.002334, 0.013871), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.01.R": {"rot": Quaternion(-0.064850, -0.708030, -0.171975, 0.681845), "pos": Vector3(-0.000174, -0.002334, 0.013870), "scale": Vector3(1.000001, 0.999999, 0.999999)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.041549, 0.012233, -0.027409, 0.998686), "pos": Vector3(0.000000, 0.084562, -0.000001), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.041548, -0.012233, 0.027410, 0.998686), "pos": Vector3(0.000001, 0.085151, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.03.L": {"rot": Quaternion(-0.098439, -0.015687, -0.022151, 0.994773), "pos": Vector3(-0.000000, 0.030633, 0.000000), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-thumb.03.R": {"rot": Quaternion(-0.098439, 0.015687, 0.022151, 0.994773), "pos": Vector3(0.000000, 0.030846, -0.000000), "scale": Vector3(1.000000, 0.999998, 1.000001)},
	"DEF-toe.L": {"rot": Quaternion(-0.008375, 0.904502, -0.425989, 0.018397), "pos": Vector3(0.000000, 0.126795, -0.000001), "scale": Vector3(1.021547, 0.996362, 0.984435)},
	"DEF-toe.R": {"rot": Quaternion(0.000078, 0.982446, -0.186548, 0.000097), "pos": Vector3(0.000001, 0.126796, 0.000000), "scale": Vector3(0.999761, 1.000381, 0.999859)},
	"DEF-tongue": {"rot": Quaternion(0.928352, 0.000000, -0.000000, 0.371701), "pos": Vector3(0.000001, 0.134072, -0.046122), "scale": Vector3(0.999998, 1.000004, 0.999999)},
	"DEF-tongue.001": {"rot": Quaternion(-0.179217, -0.000000, 0.000000, 0.983810), "pos": Vector3(-0.000001, 0.025104, 0.000001), "scale": Vector3(1.000003, 0.999996, 1.000002)},
	"DEF-tongue.002": {"rot": Quaternion(-0.355450, 0.000000, -0.000000, 0.934695), "pos": Vector3(0.000000, 0.033329, -0.000000), "scale": Vector3(0.999997, 1.000004, 0.999999)},
	"DEF-upper_arm.L": {"rot": Quaternion(0.077899, 0.495101, -0.498911, 0.707032), "pos": Vector3(-0.002623, 0.115470, -0.031170), "scale": Vector3(1.142178, 0.744198, 1.165814)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(-0.000060, 0.000858, -0.003786, 0.999992), "pos": Vector3(-0.003272, 0.115551, 0.000093), "scale": Vector3(0.998538, 0.998538, 0.998538)},
	"DEF-upper_arm.R": {"rot": Quaternion(-0.235512, -0.408681, 0.644801, 0.601453), "pos": Vector3(0.002784, 0.115755, -0.032166), "scale": Vector3(1.027674, 0.897344, 1.072206)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(0.001399, -0.010664, -0.000053, 0.999942), "pos": Vector3(-0.000139, 0.115628, -0.003322), "scale": Vector3(0.999272, 0.999272, 0.999272)},
	"breast.L.002": {"rot": Quaternion(0.151275, 0.122594, 0.013618, 0.980766), "pos": Vector3(-0.000000, 0.110090, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.L.004": {"rot": Quaternion(-0.112942, -0.002858, 0.232457, 0.966023), "pos": Vector3(0.000000, 0.185912, 0.000000), "scale": Vector3(0.999999, 1.000000, 1.000000)},
	"breast.R.002": {"rot": Quaternion(0.151275, -0.122594, -0.013617, 0.980766), "pos": Vector3(0.000001, 0.110090, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.R.004": {"rot": Quaternion(-0.112942, 0.002858, -0.232457, 0.966023), "pos": Vector3(-0.000000, 0.185912, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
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
const MALE_BASE_POSE := {
	"DEF-breast.L": {"rot": Quaternion(0.202759, 0.199836, 0.673689, 0.681980), "pos": Vector3(0.690450, -0.026888, -1.046028), "scale": Vector3(1.033880, 1.033883, 1.033880)},
	"DEF-breast.R": {"rot": Quaternion(0.213352, 0.199836, 0.670410, 0.681980), "pos": Vector3(0.517633, 0.137445, -1.054390), "scale": Vector3(1.033874, 1.033883, 1.033885)},
	"DEF-brow.B.L": {"rot": Quaternion(0.102958, 0.952179, 0.286859, -0.021586), "pos": Vector3(-0.615144, -0.920947, -0.126725), "scale": Vector3(1.033883, 1.033876, 1.033883)},
	"DEF-brow.B.L.001": {"rot": Quaternion(-0.251230, 0.004435, 0.019273, 0.967725), "pos": Vector3(0.000000, 0.026927, 0.000000), "scale": Vector3(0.999998, 1.000002, 1.000000)},
	"DEF-brow.B.L.002": {"rot": Quaternion(-0.304007, 0.009491, 0.060794, 0.950681), "pos": Vector3(0.000000, 0.025907, -0.000001), "scale": Vector3(1.000003, 0.999991, 1.000006)},
	"DEF-brow.B.L.003": {"rot": Quaternion(-0.206718, 0.003958, 0.071058, 0.975809), "pos": Vector3(0.000000, 0.015336, 0.000000), "scale": Vector3(1.000001, 0.999997, 1.000003)},
	"DEF-brow.B.L.004": {"rot": Quaternion(0.251958, 0.211663, 0.885345, -0.328451), "pos": Vector3(-0.595468, -0.900891, -0.057508), "scale": Vector3(1.033881, 1.033882, 1.033881)},
	"DEF-brow.B.R": {"rot": Quaternion(-0.279158, -0.068945, -0.117225, 0.950566), "pos": Vector3(-0.624871, -0.921395, 0.067524), "scale": Vector3(1.033885, 1.033874, 1.033885)},
	"DEF-brow.B.R.001": {"rot": Quaternion(-0.251224, -0.004434, -0.019270, 0.967727), "pos": Vector3(0.000001, 0.026927, 0.000000), "scale": Vector3(0.999996, 1.000005, 0.999997)},
	"DEF-brow.B.R.002": {"rot": Quaternion(-0.304009, -0.009493, -0.060803, 0.950679), "pos": Vector3(-0.000001, 0.025907, 0.000000), "scale": Vector3(1.000003, 0.999990, 1.000008)},
	"DEF-brow.B.R.003": {"rot": Quaternion(-0.206724, -0.003956, -0.071052, 0.975808), "pos": Vector3(0.000000, 0.015337, 0.000000), "scale": Vector3(0.999997, 1.000004, 0.999999)},
	"DEF-brow.B.R.004": {"rot": Quaternion(0.871145, 0.338047, 0.296678, -0.197009), "pos": Vector3(-0.598384, -0.901024, 0.000712), "scale": Vector3(1.033880, 1.033881, 1.033880)},
	"DEF-brow.T.L": {"rot": Quaternion(-0.184594, 0.311687, 0.279235, 0.889272), "pos": Vector3(-0.608076, -0.953118, -0.129203), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.509397, 0.399823, -0.116553, 0.753042), "pos": Vector3(-0.644181, -0.907321, -0.138308), "scale": Vector3(1.033881, 1.033879, 1.033881)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.230459, 0.001449, 0.250759, 0.940216), "pos": Vector3(0.000000, 0.068701, 0.000000), "scale": Vector3(1.000001, 0.999999, 1.000001)},
	"DEF-brow.T.L.003": {"rot": Quaternion(0.923720, 0.187713, -0.046810, 0.330627), "pos": Vector3(-0.589468, -0.880185, -0.055169), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-brow.T.R": {"rot": Quaternion(-0.287400, 0.872142, 0.172444, 0.356416), "pos": Vector3(-0.618080, -0.953578, 0.070549), "scale": Vector3(1.033882, 1.033880, 1.033882)},
	"DEF-brow.T.R.001": {"rot": Quaternion(0.142806, 0.733273, -0.501195, 0.436717), "pos": Vector3(-0.654924, -0.907816, 0.076211), "scale": Vector3(1.033881, 1.033880, 1.033881)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.230456, -0.001448, -0.250760, 0.940217), "pos": Vector3(0.000001, 0.068701, 0.000000), "scale": Vector3(1.000002, 0.999997, 1.000002)},
	"DEF-brow.T.R.003": {"rot": Quaternion(-0.093383, -0.322951, 0.919459, -0.203906), "pos": Vector3(-0.592184, -0.880309, -0.000921), "scale": Vector3(1.033881, 1.033882, 1.033881)},
	"DEF-cheek.B.L": {"rot": Quaternion(-0.709538, 0.065597, 0.341313, 0.612991), "pos": Vector3(-0.527898, -0.986032, -0.054200), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.666127, 0.000000, 0.080985, 0.741428), "pos": Vector3(-0.000001, 0.085694, 0.000000), "scale": Vector3(1.000000, 1.000002, 0.999999)},
	"DEF-cheek.B.R": {"rot": Quaternion(-0.376221, 0.607307, 0.692989, 0.096959), "pos": Vector3(-0.530802, -0.986166, 0.003780), "scale": Vector3(1.033881, 1.033881, 1.033880)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.666127, 0.000000, -0.080985, 0.741428), "pos": Vector3(0.000001, 0.085693, 0.000000), "scale": Vector3(0.999999, 1.000002, 0.999999)},
	"DEF-cheek.T.L": {"rot": Quaternion(0.313544, -0.037350, -0.713119, 0.625904), "pos": Vector3(-0.608076, -0.953118, -0.129203), "scale": Vector3(1.033881, 1.033882, 1.033881)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.371601, 0.000001, 0.522111, 0.767667), "pos": Vector3(0.000001, 0.058250, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-cheek.T.R": {"rot": Quaternion(0.727821, 0.627709, -0.276042, -0.007641), "pos": Vector3(-0.618080, -0.953578, 0.070549), "scale": Vector3(1.033879, 1.033885, 1.033880)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.371601, 0.000000, -0.522112, 0.767666), "pos": Vector3(0.000000, 0.058252, 0.000000), "scale": Vector3(0.999998, 1.000002, 1.000000)},
	"DEF-chin": {"rot": Quaternion(0.646647, -0.078764, 0.684682, -0.326888), "pos": Vector3(-0.507887, 0.841456, 0.643342), "scale": Vector3(1.033874, 1.033895, 1.033874)},
	"DEF-chin.001": {"rot": Quaternion(-0.505829, 0.000000, 0.000000, 0.862634), "pos": Vector3(-0.000001, 0.018714, 0.000000), "scale": Vector3(1.000015, 0.999985, 1.000000)},
	"DEF-chin.L": {"rot": Quaternion(-0.526524, 0.000000, 0.288905, 0.799566), "pos": Vector3(-0.000001, 0.069995, 0.000000), "scale": Vector3(0.999999, 1.000000, 1.000000)},
	"DEF-chin.R": {"rot": Quaternion(-0.526525, 0.000000, -0.288905, 0.799566), "pos": Vector3(0.000001, 0.069996, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L": {"rot": Quaternion(-0.274541, 0.623542, 0.249062, 0.688325), "pos": Vector3(-0.607023, -1.110718, -0.017786), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-ear.L.001": {"rot": Quaternion(-0.627222, 0.416015, 0.360137, 0.551203), "pos": Vector3(-0.633375, -1.082829, -0.020376), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-ear.L.002": {"rot": Quaternion(0.918099, 0.135239, -0.367433, -0.061620), "pos": Vector3(-0.656065, -1.083970, -0.030052), "scale": Vector3(1.033882, 1.033879, 1.033883)},
	"DEF-ear.L.003": {"rot": Quaternion(-0.517759, -0.000001, -0.192017, 0.833700), "pos": Vector3(0.000000, 0.033812, 0.000000), "scale": Vector3(0.999998, 1.000003, 0.999999)},
	"DEF-ear.L.004": {"rot": Quaternion(0.416201, 0.681247, -0.060991, 0.599133), "pos": Vector3(-0.622210, -1.126046, -0.027647), "scale": Vector3(1.033880, 1.033883, 1.033880)},
	"DEF-ear.R": {"rot": Quaternion(-0.164383, 0.688288, 0.159519, 0.688325), "pos": Vector3(-0.685902, -0.917720, -0.061747), "scale": Vector3(1.033881, 1.033882, 1.033881)},
	"DEF-ear.R.001": {"rot": Quaternion(-0.309874, 0.583254, 0.534379, 0.527477), "pos": Vector3(-0.703049, -0.883298, -0.062005), "scale": Vector3(1.033882, 1.033879, 1.033883)},
	"DEF-ear.R.002": {"rot": Quaternion(-0.398343, 0.131316, 0.907787, 0.001429), "pos": Vector3(-0.725894, -0.877450, -0.054684), "scale": Vector3(1.033882, 1.033880, 1.033881)},
	"DEF-ear.R.003": {"rot": Quaternion(-0.517758, 0.000000, 0.192016, 0.833700), "pos": Vector3(0.000000, 0.033812, 0.000000), "scale": Vector3(0.999998, 1.000002, 0.999999)},
	"DEF-ear.R.004": {"rot": Quaternion(0.162632, 0.544423, -0.514835, 0.641950), "pos": Vector3(-0.705784, -0.927612, -0.053401), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-eye.L": {"rot": Quaternion(0.227664, 0.196964, 0.659987, 0.688325), "pos": Vector3(0.684254, -0.150577, -0.992065), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-eye.R": {"rot": Quaternion(0.224946, 0.199930, 0.660027, 0.688325), "pos": Vector3(0.584426, -0.032102, -0.989135), "scale": Vector3(1.033881, 1.033882, 1.033882)},
	"DEF-eye_iris.L": {"rot": Quaternion(-0.000001, 0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000001, 0.043890, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_iris.R": {"rot": Quaternion(-0.000001, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.043890, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_master.L": {"rot": Quaternion(0.226309, 0.216378, 0.654350, 0.688325), "pos": Vector3(0.685315, -0.173090, -0.987651), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-eye_master.R": {"rot": Quaternion(0.226310, 0.216377, 0.654349, 0.688325), "pos": Vector3(0.584115, -0.062894, -0.987839), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.119979, -0.013671, -0.047835, 0.991529), "pos": Vector3(0.003122, 0.065569, -0.010963), "scale": Vector3(0.984467, 0.971444, 1.042970)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.120683, 0.012886, 0.048193, 0.991437), "pos": Vector3(-0.003483, 0.065397, -0.010377), "scale": Vector3(0.984940, 0.972790, 1.041236)},
	"DEF-f_index.02.L": {"rot": Quaternion(-0.092865, 0.008135, -0.013465, 0.995554), "pos": Vector3(0.002643, 0.048175, -0.003713), "scale": Vector3(0.995165, 1.030633, 0.973518)},
	"DEF-f_index.02.R": {"rot": Quaternion(-0.093269, -0.007850, 0.013471, 0.995519), "pos": Vector3(-0.002806, 0.048184, -0.003510), "scale": Vector3(0.995049, 1.029159, 0.975170)},
	"DEF-f_index.03.L": {"rot": Quaternion(0.021415, 0.005942, 0.007950, 0.999721), "pos": Vector3(0.000930, 0.026682, -0.002042), "scale": Vector3(0.997803, 0.992500, 1.009668)},
	"DEF-f_index.03.R": {"rot": Quaternion(0.021678, -0.006109, -0.007910, 0.999715), "pos": Vector3(-0.001035, 0.026686, -0.001914), "scale": Vector3(0.997990, 0.992747, 1.009234)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.056246, -0.071393, 0.054128, 0.994389), "pos": Vector3(0.003191, 0.069980, -0.008613), "scale": Vector3(1.017765, 0.975598, 1.006494)},
	"DEF-f_middle.01.R": {"rot": Quaternion(0.056774, 0.070678, -0.053663, 0.994435), "pos": Vector3(-0.003615, 0.070047, -0.008091), "scale": Vector3(1.017336, 0.976511, 1.006006)},
	"DEF-f_middle.02.L": {"rot": Quaternion(-0.077500, 0.029680, -0.020669, 0.996336), "pos": Vector3(0.002088, 0.057361, -0.005223), "scale": Vector3(0.984093, 1.029146, 0.986139)},
	"DEF-f_middle.02.R": {"rot": Quaternion(-0.077718, -0.029662, 0.020583, 0.996321), "pos": Vector3(-0.002319, 0.057374, -0.004985), "scale": Vector3(0.984067, 1.028160, 0.987192)},
	"DEF-f_middle.03.L": {"rot": Quaternion(0.012416, -0.026223, 0.003720, 0.999572), "pos": Vector3(0.000596, 0.024072, -0.002058), "scale": Vector3(1.013044, 0.995437, 0.991413)},
	"DEF-f_middle.03.R": {"rot": Quaternion(0.012579, 0.026191, -0.003626, 0.999571), "pos": Vector3(-0.000705, 0.024079, -0.001946), "scale": Vector3(1.012779, 0.995564, 0.991551)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(0.025106, -0.065596, 0.144592, 0.986995), "pos": Vector3(0.002647, 0.069552, -0.002900), "scale": Vector3(1.021019, 0.976393, 1.002418)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(0.025491, 0.064887, -0.144091, 0.987106), "pos": Vector3(-0.002956, 0.069908, -0.002662), "scale": Vector3(1.019392, 0.978519, 1.001968)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(-0.086243, -0.038002, 0.044124, 0.994571), "pos": Vector3(0.001722, 0.042469, -0.003438), "scale": Vector3(1.021809, 1.025168, 0.951310)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(-0.086540, 0.037994, -0.044113, 0.994546), "pos": Vector3(-0.001888, 0.042475, -0.003287), "scale": Vector3(1.022100, 1.023084, 0.953233)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(0.002289, -0.037295, 0.015060, 0.999188), "pos": Vector3(0.000289, 0.018833, -0.001809), "scale": Vector3(1.016361, 0.998282, 0.985334)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(0.002565, 0.037144, -0.015049, 0.999193), "pos": Vector3(-0.000374, 0.018836, -0.001732), "scale": Vector3(1.016211, 0.997975, 0.985771)},
	"DEF-f_ring.01.L": {"rot": Quaternion(0.033716, -0.008820, 0.115794, 0.992662), "pos": Vector3(0.002366, 0.070187, -0.005999), "scale": Vector3(1.016958, 0.976796, 1.006147)},
	"DEF-f_ring.01.R": {"rot": Quaternion(0.034149, 0.008084, -0.115287, 0.992712), "pos": Vector3(-0.002792, 0.070431, -0.005654), "scale": Vector3(1.016237, 0.978016, 1.005656)},
	"DEF-f_ring.02.L": {"rot": Quaternion(-0.086396, -0.001443, 0.007479, 0.996232), "pos": Vector3(0.002169, 0.057681, -0.005072), "scale": Vector3(1.001628, 1.029471, 0.967975)},
	"DEF-f_ring.02.R": {"rot": Quaternion(-0.086660, 0.001480, -0.007533, 0.996208), "pos": Vector3(-0.002400, 0.057692, -0.004840), "scale": Vector3(1.001730, 1.027884, 0.969552)},
	"DEF-f_ring.03.L": {"rot": Quaternion(0.013046, -0.064370, 0.005658, 0.997825), "pos": Vector3(0.000431, 0.022764, -0.002077), "scale": Vector3(1.029839, 0.995042, 0.974423)},
	"DEF-f_ring.03.R": {"rot": Quaternion(0.013268, 0.064306, -0.005565, 0.997826), "pos": Vector3(-0.000536, 0.022769, -0.001974), "scale": Vector3(1.029205, 0.995098, 0.975023)},
	"DEF-foot.L": {"rot": Quaternion(-0.305853, 0.204282, 0.032745, 0.929328), "pos": Vector3(-0.005147, 0.268538, 0.013573), "scale": Vector3(0.871965, 1.166380, 1.088829)},
	"DEF-foot.R": {"rot": Quaternion(-0.308464, -0.205042, -0.051685, 0.927435), "pos": Vector3(0.003621, 0.268742, 0.009389), "scale": Vector3(0.864620, 1.178217, 1.083412)},
	"DEF-forearm.L": {"rot": Quaternion(0.620214, 0.031300, -0.011308, 0.783727), "pos": Vector3(-0.005278, 0.155200, -0.006869), "scale": Vector3(0.929196, 1.060724, 1.033795)},
	"DEF-forearm.L.001": {"rot": Quaternion(-0.001097, 0.197178, 0.005130, 0.980354), "pos": Vector3(-0.016936, 0.108935, 0.000461), "scale": Vector3(1.121217, 1.012021, 1.120716)},
	"DEF-forearm.R": {"rot": Quaternion(0.617637, -0.031159, 0.009481, 0.785788), "pos": Vector3(0.005209, 0.155145, -0.006137), "scale": Vector3(0.904204, 1.117670, 1.032408)},
	"DEF-forearm.R.001": {"rot": Quaternion(-0.000794, -0.201854, -0.003574, 0.979409), "pos": Vector3(0.017337, 0.108025, 0.000797), "scale": Vector3(1.113828, 1.004369, 1.115254)},
	"DEF-forehead.L": {"rot": Quaternion(0.941809, 0.334927, 0.024317, 0.015126), "pos": Vector3(-0.617314, -0.845927, -0.057147), "scale": Vector3(1.033880, 1.033883, 1.033880)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.916934, 0.383018, -0.068514, 0.088514), "pos": Vector3(-0.627157, -0.851512, -0.094183), "scale": Vector3(1.033877, 1.033888, 1.033878)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.876384, 0.268041, -0.380628, 0.123400), "pos": Vector3(-0.661565, -0.881856, -0.138685), "scale": Vector3(1.033883, 1.033877, 1.033883)},
	"DEF-forehead.R": {"rot": Quaternion(-0.023589, -0.000525, 0.941809, -0.335319), "pos": Vector3(-0.620096, -0.846054, -0.001576), "scale": Vector3(1.033881, 1.033882, 1.033881)},
	"DEF-forehead.R.001": {"rot": Quaternion(-0.115172, -0.071359, 0.912153, -0.386807), "pos": Vector3(-0.633590, -0.851808, 0.034265), "scale": Vector3(1.033876, 1.033891, 1.033876)},
	"DEF-forehead.R.002": {"rot": Quaternion(-0.424601, -0.111857, 0.855963, -0.273000), "pos": Vector3(-0.672264, -0.882349, 0.074967), "scale": Vector3(1.033883, 1.033876, 1.033884)},
	"DEF-hand.L": {"rot": Quaternion(-0.279289, 0.198353, 0.239316, 0.908505), "pos": Vector3(-0.013154, 0.107810, -0.005057), "scale": Vector3(1.032263, 1.166695, 0.974234)},
	"DEF-hand.R": {"rot": Quaternion(-0.277586, -0.203318, -0.237404, 0.908431), "pos": Vector3(0.013933, 0.107678, -0.005198), "scale": Vector3(1.037153, 1.168672, 0.966740)},
	"DEF-jaw": {"rot": Quaternion(-0.492565, -0.164307, -0.669325, 0.531401), "pos": Vector3(-0.553734, 0.861472, 0.659279), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-jaw.L": {"rot": Quaternion(-0.107246, -0.555333, -0.273949, 0.777853), "pos": Vector3(-0.641988, 0.735795, 0.710229), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-jaw.L.001": {"rot": Quaternion(-0.298708, 0.000000, 0.157656, 0.941232), "pos": Vector3(0.000001, 0.055257, 0.000001), "scale": Vector3(1.000001, 1.000000, 1.000000)},
	"DEF-jaw.R": {"rot": Quaternion(0.071314, -0.562023, -0.503167, 0.652585), "pos": Vector3(-0.652705, 0.853538, 0.531524), "scale": Vector3(1.033881, 1.033880, 1.033882)},
	"DEF-jaw.R.001": {"rot": Quaternion(-0.298707, 0.000000, -0.157656, 0.941233), "pos": Vector3(-0.000001, 0.055256, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw_master": {"rot": Quaternion(-0.226310, -0.428286, -0.539966, 0.688325), "pos": Vector3(-0.647347, 0.794666, 0.620876), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-lid.B.L": {"rot": Quaternion(0.768518, -0.259591, 0.584089, -0.028848), "pos": Vector3(0.640652, -0.145592, -0.963914), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.097240, -0.016502, -0.126255, 0.987082), "pos": Vector3(0.000001, 0.012512, 0.000001), "scale": Vector3(0.999999, 1.000002, 0.999998)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.224860, -0.023274, -0.148992, 0.962651), "pos": Vector3(-0.000001, 0.016664, 0.000001), "scale": Vector3(0.999999, 1.000002, 1.000000)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.022744, -0.014688, -0.315968, 0.948383), "pos": Vector3(0.000000, 0.019079, -0.000001), "scale": Vector3(0.999998, 1.000003, 0.999999)},
	"DEF-lid.B.R": {"rot": Quaternion(-0.221833, 0.780487, -0.059339, 0.581471), "pos": Vector3(0.536933, -0.085711, -0.964016), "scale": Vector3(1.033877, 1.033890, 1.033877)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.097244, 0.016501, 0.126268, 0.987080), "pos": Vector3(0.000000, 0.012511, 0.000001), "scale": Vector3(1.000002, 0.999996, 1.000002)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.224860, 0.023275, 0.148985, 0.962653), "pos": Vector3(0.000000, 0.016664, 0.000000), "scale": Vector3(1.000000, 0.999999, 0.999999)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.022745, 0.014688, 0.315974, 0.948381), "pos": Vector3(0.000000, 0.019080, -0.000001), "scale": Vector3(0.999988, 1.000022, 0.999990)},
	"DEF-lid.T.L": {"rot": Quaternion(0.269956, 0.821918, 0.418630, 0.276265), "pos": Vector3(0.649637, -0.201890, -0.963454), "scale": Vector3(1.033880, 1.033883, 1.033880)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.145651, 0.031513, -0.342087, 0.927776), "pos": Vector3(0.000001, 0.013585, 0.000000), "scale": Vector3(1.000001, 0.999998, 1.000001)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.158859, 0.029530, -0.159900, 0.973819), "pos": Vector3(-0.000001, 0.021752, 0.000000), "scale": Vector3(0.999995, 1.000010, 0.999996)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.244098, -0.002720, -0.303537, 0.921018), "pos": Vector3(0.000001, 0.014575, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-lid.T.R": {"rot": Quaternion(0.833675, 0.228977, 0.254524, 0.433327), "pos": Vector3(0.551497, -0.030592, -0.963747), "scale": Vector3(1.033886, 1.033871, 1.033886)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.145652, -0.031511, 0.342077, 0.927780), "pos": Vector3(0.000000, 0.013585, -0.000001), "scale": Vector3(0.999999, 1.000007, 0.999995)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.158853, -0.029529, 0.159893, 0.973821), "pos": Vector3(0.000000, 0.021754, 0.000001), "scale": Vector3(1.000005, 0.999989, 1.000005)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.244102, 0.002718, 0.303552, 0.921012), "pos": Vector3(0.000000, 0.014573, 0.000000), "scale": Vector3(0.999994, 1.000017, 0.999990)},
	"DEF-lip.B.L": {"rot": Quaternion(0.872150, -0.220230, -0.130567, 0.416900), "pos": Vector3(-0.512460, 0.791516, 0.610713), "scale": Vector3(1.033886, 1.033870, 1.033887)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.088016, 0.029612, 0.163552, 0.982154), "pos": Vector3(0.000000, 0.015501, 0.000001), "scale": Vector3(0.999989, 1.000025, 0.999987)},
	"DEF-lip.B.R": {"rot": Quaternion(-0.055744, 0.815913, -0.504832, -0.276266), "pos": Vector3(-0.512460, 0.791516, 0.610713), "scale": Vector3(1.033883, 1.033878, 1.033883)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.087988, -0.029606, -0.163557, 0.982156), "pos": Vector3(0.000000, 0.015502, 0.000000), "scale": Vector3(0.999997, 1.000008, 0.999995)},
	"DEF-lip.T.L": {"rot": Quaternion(0.755843, -0.274725, -0.205650, 0.557616), "pos": Vector3(-0.516130, 0.776437, 0.600998), "scale": Vector3(1.033878, 1.033887, 1.033878)},
	"DEF-lip.T.L.001": {"rot": Quaternion(-0.002925, -0.082343, 0.196996, 0.976936), "pos": Vector3(0.000000, 0.016616, 0.000000), "scale": Vector3(1.000005, 0.999990, 1.000007)},
	"DEF-lip.T.R": {"rot": Quaternion(-0.017253, 0.866639, -0.334262, -0.370012), "pos": Vector3(-0.516130, 0.776437, 0.600998), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-lip.T.R.001": {"rot": Quaternion(-0.002945, 0.082347, -0.197001, 0.976935), "pos": Vector3(0.000000, 0.016616, 0.000000), "scale": Vector3(0.999999, 1.000002, 0.999999)},
	"DEF-nose": {"rot": Quaternion(0.629133, 0.343273, -0.597625, 0.359444), "pos": Vector3(-0.571634, -0.913748, -0.027161), "scale": Vector3(1.033878, 1.033887, 1.033879)},
	"DEF-nose.001": {"rot": Quaternion(-0.148096, 0.000000, 0.000000, 0.988973), "pos": Vector3(0.000000, 0.021987, -0.000001), "scale": Vector3(1.000005, 0.999992, 1.000003)},
	"DEF-nose.002": {"rot": Quaternion(-0.511348, 0.536766, -0.486713, 0.462077), "pos": Vector3(0.522490, -0.183419, -0.903987), "scale": Vector3(1.033887, 1.033871, 1.033887)},
	"DEF-nose.003": {"rot": Quaternion(0.262787, 0.000000, 0.000000, 0.964854), "pos": Vector3(0.000001, 0.015604, 0.000000), "scale": Vector3(0.999992, 1.000010, 0.999997)},
	"DEF-nose.004": {"rot": Quaternion(0.673487, 0.255679, -0.640016, 0.267251), "pos": Vector3(-0.526124, -0.959684, -0.024987), "scale": Vector3(1.033883, 1.033877, 1.033883)},
	"DEF-nose.L": {"rot": Quaternion(-0.023359, -0.176837, 0.035904, 0.983308), "pos": Vector3(0.000000, 0.045921, 0.000001), "scale": Vector3(1.000000, 1.000001, 0.999999)},
	"DEF-nose.L.001": {"rot": Quaternion(0.353250, 0.330252, 0.359180, 0.798209), "pos": Vector3(0.534806, -0.201252, -0.933003), "scale": Vector3(1.033881, 1.033880, 1.033881)},
	"DEF-nose.R": {"rot": Quaternion(-0.023361, 0.176837, -0.035903, 0.983308), "pos": Vector3(0.000000, 0.045921, 0.000001), "scale": Vector3(0.999999, 1.000002, 0.999998)},
	"DEF-nose.R.001": {"rot": Quaternion(0.346893, 0.337650, 0.778643, 0.399215), "pos": Vector3(0.536521, -0.167005, -0.933061), "scale": Vector3(1.033882, 1.033879, 1.033882)},
	"DEF-palm.01.L": {"rot": Quaternion(-0.005886, -0.000034, -0.002610, 0.999979), "pos": Vector3(0.000871, -0.000010, -0.003705), "scale": Vector3(0.985612, 1.011645, 1.002900)},
	"DEF-palm.01.R": {"rot": Quaternion(-0.005366, -0.000697, 0.002905, 0.999981), "pos": Vector3(-0.000955, -0.000082, -0.003524), "scale": Vector3(0.986944, 1.009613, 1.003606)},
	"DEF-palm.02.L": {"rot": Quaternion(-0.006363, -0.002407, -0.002471, 0.999974), "pos": Vector3(0.000357, 0.000294, -0.002492), "scale": Vector3(0.977027, 1.003857, 1.018997)},
	"DEF-palm.02.R": {"rot": Quaternion(-0.005884, 0.001603, 0.002804, 0.999977), "pos": Vector3(-0.000477, 0.000292, -0.002347), "scale": Vector3(0.976584, 1.004573, 1.018683)},
	"DEF-palm.03.L": {"rot": Quaternion(-0.006001, -0.002170, -0.001882, 0.999978), "pos": Vector3(-0.000178, 0.000568, -0.001035), "scale": Vector3(0.998256, 1.003893, 0.998172)},
	"DEF-palm.03.R": {"rot": Quaternion(-0.005697, 0.001459, 0.002288, 0.999980), "pos": Vector3(0.000055, 0.000626, -0.000966), "scale": Vector3(0.995644, 1.006429, 0.998196)},
	"DEF-palm.04.L": {"rot": Quaternion(-0.005777, -0.005225, -0.001858, 0.999968), "pos": Vector3(-0.000425, 0.000902, 0.000497), "scale": Vector3(0.964491, 1.007309, 1.027497)},
	"DEF-palm.04.R": {"rot": Quaternion(-0.005502, 0.004398, 0.002245, 0.999973), "pos": Vector3(0.000333, 0.001005, 0.000506), "scale": Vector3(0.961841, 1.010971, 1.026352)},
	"DEF-pelvis.L": {"rot": Quaternion(0.440709, 0.510244, 0.543759, 0.499752), "pos": Vector3(0.305080, -0.345168, -0.763539), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-pelvis.R": {"rot": Quaternion(0.245120, 0.799356, 0.226262, 0.499752), "pos": Vector3(-0.165551, -0.286349, -0.828132), "scale": Vector3(1.033881, 1.033881, 1.033882)},
	"DEF-shin.L": {"rot": Quaternion(0.557399, -0.209247, 0.120290, 0.794388), "pos": Vector3(0.000001, 0.198956, 0.000000), "scale": Vector3(1.224460, 0.766970, 1.070455)},
	"DEF-shin.L.001": {"rot": Quaternion(-0.008614, 0.204603, -0.001192, 0.978806), "pos": Vector3(0.000359, 0.268579, 0.009808), "scale": Vector3(1.004597, 0.999369, 0.996619)},
	"DEF-shin.R": {"rot": Quaternion(0.586628, 0.176477, -0.106228, 0.783224), "pos": Vector3(0.000001, 0.198955, 0.000000), "scale": Vector3(1.213652, 0.763823, 1.081456)},
	"DEF-shin.R.001": {"rot": Quaternion(-0.006196, -0.205775, 0.000912, 0.978579), "pos": Vector3(-0.000239, 0.268762, 0.006670), "scale": Vector3(1.003695, 0.999690, 0.996914)},
	"DEF-shoulder.L": {"rot": Quaternion(0.235687, -0.208062, 0.660352, 0.681980), "pos": Vector3(-0.070826, -0.629267, -1.032443), "scale": Vector3(1.033883, 1.033877, 1.033883)},
	"DEF-shoulder.R": {"rot": Quaternion(-0.235687, 0.208062, 0.660352, 0.681980), "pos": Vector3(0.026751, 0.587313, -1.034505), "scale": Vector3(1.033883, 1.033877, 1.033883)},
	"DEF-spine": {"rot": Quaternion(0.276477, 0.308852, 0.700835, 0.580518), "pos": Vector3(-0.027711, 0.026484, 0.276499), "scale": Vector3(1.033882, 1.033880, 1.033881)},
	"DEF-spine.001": {"rot": Quaternion(-0.158224, -0.014008, -0.062261, 0.985339), "pos": Vector3(0.000000, 0.161688, 0.000000), "scale": Vector3(0.856127, 1.364342, 0.856128)},
	"DEF-spine.002": {"rot": Quaternion(-0.098904, -0.025931, -0.030090, 0.994304), "pos": Vector3(0.000000, 0.146198, 0.000000), "scale": Vector3(1.072699, 0.890877, 1.062839)},
	"DEF-spine.003": {"rot": Quaternion(0.160366, 0.000012, -0.000932, 0.987057), "pos": Vector3(0.002570, 0.132840, -0.009463), "scale": Vector3(1.087972, 0.815428, 1.111256)},
	"DEF-spine.004": {"rot": Quaternion(0.263335, 0.003394, 0.004485, 0.964688), "pos": Vector3(0.002114, 0.109919, 0.000089), "scale": Vector3(0.985623, 1.031193, 0.984006)},
	"DEF-spine.005": {"rot": Quaternion(-0.028018, -0.009656, -0.000224, 0.999561), "pos": Vector3(0.001878, 0.083542, 0.000078), "scale": Vector3(0.999398, 1.000092, 1.000517)},
	"DEF-spine.006": {"rot": Quaternion(-0.074991, -0.009514, -0.004117, 0.997130), "pos": Vector3(0.002017, 0.090088, -0.000184), "scale": Vector3(1.014151, 0.972745, 1.013860)},
	"DEF-teeth.B": {"rot": Quaternion(-0.226310, -0.216378, 0.654350, 0.688325), "pos": Vector3(-0.518554, 0.177324, -0.930650), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-teeth.T": {"rot": Quaternion(-0.226310, -0.216378, 0.654350, 0.688325), "pos": Vector3(-0.529387, 0.183038, -0.931612), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-temple.L": {"rot": Quaternion(0.721728, 0.121670, -0.636727, 0.242658), "pos": Vector3(-0.672114, -0.942598, -0.150287), "scale": Vector3(1.033881, 1.033880, 1.033881)},
	"DEF-temple.R": {"rot": Quaternion(-0.672307, -0.237930, 0.688418, -0.132188), "pos": Vector3(-0.683905, -0.943141, 0.085177), "scale": Vector3(1.033881, 1.033880, 1.033881)},
	"DEF-thigh.L": {"rot": Quaternion(0.849994, 0.182963, -0.066144, 0.489551), "pos": Vector3(0.079649, 0.075817, 0.019651), "scale": Vector3(0.949136, 1.110051, 0.949138)},
	"DEF-thigh.L.001": {"rot": Quaternion(0.000000, -0.223532, 0.000000, 0.974697), "pos": Vector3(-0.000001, 0.198956, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-thigh.R": {"rot": Quaternion(0.775966, -0.355306, 0.152412, 0.498403), "pos": Vector3(-0.079649, 0.075817, 0.019651), "scale": Vector3(0.958357, 1.088794, 0.958357)},
	"DEF-thigh.R.001": {"rot": Quaternion(0.000000, 0.191025, 0.000000, 0.981585), "pos": Vector3(0.000000, 0.198956, 0.000000), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-thumb.01.L": {"rot": Quaternion(-0.067951, 0.709161, 0.162441, 0.682705), "pos": Vector3(0.003195, -0.002138, 0.009443), "scale": Vector3(1.042061, 0.954953, 1.001418)},
	"DEF-thumb.01.R": {"rot": Quaternion(-0.067116, -0.709639, -0.162693, 0.682231), "pos": Vector3(-0.003267, -0.002155, 0.009628), "scale": Vector3(1.040977, 0.952391, 1.004947)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.194041, 0.009389, -0.022890, 0.980681), "pos": Vector3(0.009146, 0.080718, 0.003421), "scale": Vector3(0.992099, 1.037149, 0.969829)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.193819, -0.009161, 0.023070, 0.980723), "pos": Vector3(-0.008698, 0.080769, 0.003549), "scale": Vector3(0.992556, 1.038090, 0.968339)},
	"DEF-thumb.03.L": {"rot": Quaternion(0.058634, -0.017261, -0.020827, 0.997913), "pos": Vector3(0.002625, 0.029386, 0.000876), "scale": Vector3(0.985307, 1.010642, 1.003925)},
	"DEF-thumb.03.R": {"rot": Quaternion(0.058696, 0.017230, 0.020779, 0.997911), "pos": Vector3(-0.002469, 0.029397, 0.000918), "scale": Vector3(0.985959, 1.010654, 1.003275)},
	"DEF-toe.L": {"rot": Quaternion(-0.007597, 0.985884, -0.167209, 0.003985), "pos": Vector3(-0.007635, 0.101038, 0.023972), "scale": Vector3(0.999092, 0.846147, 1.135002)},
	"DEF-toe.R": {"rot": Quaternion(0.004851, 0.986186, -0.165552, -0.002499), "pos": Vector3(0.004755, 0.101144, 0.024314), "scale": Vector3(0.999723, 0.847050, 1.133575)},
	"DEF-tongue": {"rot": Quaternion(-0.552457, 0.661489, -0.193456, -0.468827), "pos": Vector3(-0.530386, 0.799972, 0.617359), "scale": Vector3(1.033880, 1.033882, 1.033881)},
	"DEF-tongue.001": {"rot": Quaternion(-0.185163, 0.000000, 0.000000, 0.982708), "pos": Vector3(0.000000, 0.019861, 0.000000), "scale": Vector3(1.000001, 0.999999, 1.000001)},
	"DEF-tongue.002": {"rot": Quaternion(-0.360018, 0.000000, 0.000000, 0.932945), "pos": Vector3(0.000000, 0.026374, 0.000000), "scale": Vector3(0.999995, 1.000009, 0.999996)},
	"DEF-upper_arm.L": {"rot": Quaternion(-0.167283, 0.651432, -0.646416, 0.360275), "pos": Vector3(0.146655, 0.207005, 0.000331), "scale": Vector3(0.994823, 0.994823, 0.994823)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(0.000000, 0.031689, 0.000000, 0.999498), "pos": Vector3(-0.005701, 0.155202, -0.006520), "scale": Vector3(1.000001, 1.000001, 1.000001)},
	"DEF-upper_arm.R": {"rot": Quaternion(-0.167809, -0.647541, 0.656857, 0.347950), "pos": Vector3(-0.137685, 0.200117, -0.001280), "scale": Vector3(0.994822, 0.994822, 0.994822)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(0.000000, -0.034612, 0.000000, 0.999401), "pos": Vector3(0.005620, 0.155146, -0.005762), "scale": Vector3(1.000001, 1.000001, 1.000001)},
	"breast.L.002": {"rot": Quaternion(0.141074, 0.035072, 0.122047, 0.981821), "pos": Vector3(0.000006, 0.050634, 0.000002), "scale": Vector3(1.000070, 0.999978, 0.999953)},
	"breast.L.004": {"rot": Quaternion(0.089745, 0.051239, 0.849705, 0.517032), "pos": Vector3(0.567023, -0.025378, -0.965622), "scale": Vector3(1.034085, 1.033677, 1.033881)},
	"breast.R.002": {"rot": Quaternion(0.141074, -0.035072, -0.122047, 0.981821), "pos": Vector3(0.000007, 0.050635, -0.000003), "scale": Vector3(0.999933, 1.000019, 1.000048)},
	"breast.R.004": {"rot": Quaternion(0.062839, 0.091894, 0.502910, 0.857139), "pos": Vector3(0.395488, 0.138955, -0.972048), "scale": Vector3(1.033672, 1.034089, 1.033883)},
	"butt.l": {"rot": Quaternion(0.077349, 0.892754, 0.205694, -0.393317), "pos": Vector3(-0.216683, 0.806901, 0.306761), "scale": Vector3(1.033881, 1.033882, 1.033881)},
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
