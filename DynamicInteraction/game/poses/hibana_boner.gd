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


## Deslocamento da ponta da haste em mm ao longo do balanco. A haste
## tem ~52 deg de balanco na base; a ponta acompanha o ciclo de thrust.
func thrust_mm(frame: float) -> float:
	return hips_rise_mm(frame)


func describe() -> String:
	return "boner: thrust vaginal (f200-400), ciclo 40f 0,6 Hz, quadril 13,94 deg / 61,3 mm, haste 51,7 deg, sem jiggle, sem fluido"
