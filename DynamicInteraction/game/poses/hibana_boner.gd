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
## Postura base medida no Blender (frame 240, meio do foco 220-260),
## no espaco do esqueleto Godot (rot como Quaternion, pos como Vector3).
## Conversao CORRIGIDA: local = G[pai Godot]^-1 * G[osso], com o offset
## de cena removido so por translacao e a raiz Godot em repouso como pai
## do DEF-spine; um unico frame (nao media) para a hierarquia ficar
## consistente; ordem (w,x,y,z) do construtor mathutils corrigida.
## O palco aplica antes do movimento; o quadril soma POR CIMA desta
## postura (nao por cima da T-pose).
const BASE_POSE := {
	"DEF-ass.L": {"rot": Quaternion(0.467701, -0.569613, -0.344400, 0.581537), "pos": Vector3(0.168665, 0.048422, -0.082285)},
	"DEF-ass.R": {"rot": Quaternion(0.416893, 0.661118, 0.374753, 0.498681), "pos": Vector3(-0.141923, 0.040718, -0.076052)},
	"DEF-breast.L": {"rot": Quaternion(-0.017564, -0.961550, 0.272607, 0.028268), "pos": Vector3(0.090469, -0.046446, -0.102570)},
	"DEF-breast.R": {"rot": Quaternion(-0.062092, -0.961435, 0.267578, 0.013774), "pos": Vector3(-0.090585, -0.046447, -0.102467)},
	"DEF-brow.B.L": {"rot": Quaternion(0.041210, 0.506385, -0.563885, 0.651083), "pos": Vector3(0.112850, 0.132333, -0.063281)},
	"DEF-brow.B.L.001": {"rot": Quaternion(-0.229541, 0.013935, -0.003131, 0.973194), "pos": Vector3(0.000000, 0.000000, -0.031731)},
	"DEF-brow.B.L.002": {"rot": Quaternion(-0.258755, 0.051266, -0.007961, 0.964549), "pos": Vector3(0.000000, -0.000000, -0.032311)},
	"DEF-brow.B.L.003": {"rot": Quaternion(-0.197356, 0.070540, -0.004237, 0.977782), "pos": Vector3(-0.000000, 0.000000, -0.018511)},
	"DEF-brow.B.L.004": {"rot": Quaternion(-0.432922, 0.894434, -0.111876, 0.007150), "pos": Vector3(0.029750, 0.166466, -0.067220)},
	"DEF-brow.B.R": {"rot": Quaternion(0.041209, -0.506384, 0.563885, 0.651084), "pos": Vector3(-0.112850, 0.132333, -0.063281)},
	"DEF-brow.B.R.001": {"rot": Quaternion(-0.229541, -0.013934, 0.003130, 0.973194), "pos": Vector3(0.000000, 0.000000, -0.031731)},
	"DEF-brow.B.R.002": {"rot": Quaternion(-0.258754, -0.051273, 0.007962, 0.964549), "pos": Vector3(0.000000, -0.000000, -0.032311)},
	"DEF-brow.B.R.003": {"rot": Quaternion(-0.197357, -0.070535, 0.004237, 0.977782), "pos": Vector3(0.000000, -0.000000, -0.018511)},
	"DEF-brow.B.R.004": {"rot": Quaternion(-0.432921, -0.894434, 0.111877, 0.007150), "pos": Vector3(-0.029750, 0.166466, -0.067220)},
	"DEF-brow.T.L": {"rot": Quaternion(-0.051945, -0.016593, 0.390876, 0.918827), "pos": Vector3(0.116048, 0.118629, -0.030199)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.646073, 0.189591, 0.312789, 0.669932), "pos": Vector3(0.120553, 0.113404, -0.093176)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.220137, 0.256120, 0.002709, 0.941241), "pos": Vector3(0.000000, -0.000000, -0.080314)},
	"DEF-brow.T.L.003": {"rot": Quaternion(0.791850, 0.554800, 0.218505, 0.132009), "pos": Vector3(0.027640, 0.183825, -0.089436)},
	"DEF-brow.T.R": {"rot": Quaternion(-0.051945, 0.016593, -0.390876, 0.918827), "pos": Vector3(-0.116048, 0.118629, -0.030199)},
	"DEF-brow.T.R.001": {"rot": Quaternion(0.646072, -0.189591, -0.312789, 0.669932), "pos": Vector3(-0.120553, 0.113404, -0.093176)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.220141, -0.256120, -0.002708, 0.941240), "pos": Vector3(-0.000000, 0.000000, -0.080314)},
	"DEF-brow.T.R.003": {"rot": Quaternion(0.791850, -0.554800, -0.218505, 0.132009), "pos": Vector3(-0.027640, 0.183825, -0.089436)},
	"DEF-cheek.B.L": {"rot": Quaternion(-0.564690, -0.342806, 0.295365, 0.690195), "pos": Vector3(0.030941, 0.177680, 0.054353)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.652891, 0.079146, -0.000206, 0.753306), "pos": Vector3(0.000000, -0.000000, -0.103863)},
	"DEF-cheek.B.R": {"rot": Quaternion(-0.564690, 0.342805, -0.295365, 0.690196), "pos": Vector3(-0.030942, 0.177680, 0.054353)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.652891, -0.079145, 0.000208, 0.753305), "pos": Vector3(0.000000, -0.000000, -0.103863)},
	"DEF-cheek.T.L": {"rot": Quaternion(0.809959, -0.417362, 0.361994, 0.196815), "pos": Vector3(0.116048, 0.118629, -0.030199)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.367916, 0.499026, -0.008668, 0.784561), "pos": Vector3(0.000000, -0.000000, -0.067764)},
	"DEF-cheek.T.R": {"rot": Quaternion(0.809959, 0.417362, -0.361994, 0.196813), "pos": Vector3(-0.116048, 0.118629, -0.030199)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.367913, -0.499025, 0.008667, 0.784563), "pos": Vector3(-0.000000, -0.000000, -0.067763)},
	"DEF-chin": {"rot": Quaternion(-0.686125, -0.000445, 0.011045, 0.727400), "pos": Vector3(-0.002321, -0.002643, -0.162974)},
	"DEF-chin.001": {"rot": Quaternion(-0.531578, -0.000000, 0.000000, 0.847009), "pos": Vector3(0.000000, -0.000000, -0.021008)},
	"DEF-chin.L": {"rot": Quaternion(-0.487964, 0.271544, -0.002500, 0.829547), "pos": Vector3(0.000000, -0.000000, -0.080849)},
	"DEF-chin.R": {"rot": Quaternion(-0.487964, -0.271544, 0.002501, 0.829547), "pos": Vector3(-0.000000, 0.000000, -0.080849)},
	"DEF-ear.L": {"rot": Quaternion(-0.002898, -0.072407, 0.098333, 0.992512), "pos": Vector3(0.124663, 0.050165, 0.012620)},
	"DEF-ear.L.001": {"rot": Quaternion(-0.410027, -0.177746, 0.004650, 0.894574), "pos": Vector3(0.000275, -0.000518, -0.041693)},
	"DEF-ear.L.002": {"rot": Quaternion(-0.874787, -0.374953, 0.008638, 0.306729), "pos": Vector3(0.009175, -0.020760, -0.058302)},
	"DEF-ear.L.003": {"rot": Quaternion(-0.535834, -0.193025, -0.003536, 0.821956), "pos": Vector3(0.000000, -0.000000, -0.038259)},
	"DEF-ear.L.004": {"rot": Quaternion(0.655252, 0.261066, -0.000702, 0.708865), "pos": Vector3(0.009906, -0.024934, 0.000134)},
	"DEF-ear.R": {"rot": Quaternion(-0.002000, 0.072150, -0.098667, 0.992499), "pos": Vector3(-0.124663, 0.050165, 0.012620)},
	"DEF-ear.R.001": {"rot": Quaternion(-0.410917, 0.177779, -0.004509, 0.894160), "pos": Vector3(-0.000288, -0.000597, -0.041692)},
	"DEF-ear.R.002": {"rot": Quaternion(-0.875178, 0.374760, -0.008765, 0.305845), "pos": Vector3(-0.009183, -0.020875, -0.058260)},
	"DEF-ear.R.003": {"rot": Quaternion(-0.535836, 0.193025, 0.003537, 0.821954), "pos": Vector3(-0.000000, -0.000000, -0.038259)},
	"DEF-ear.R.004": {"rot": Quaternion(0.654656, -0.260772, 0.001030, 0.709523), "pos": Vector3(-0.009892, -0.024939, 0.000184)},
	"DEF-eye.L": {"rot": Quaternion(0.037592, 0.691241, -0.721553, 0.011557), "pos": Vector3(0.053279, 0.117897, -0.038511)},
	"DEF-eye.R": {"rot": Quaternion(0.036322, -0.688235, 0.724497, 0.010801), "pos": Vector3(-0.053279, 0.117897, -0.038511)},
	"DEF-eye_iris.L": {"rot": Quaternion(0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000038, 0.000080, -0.032755)},
	"DEF-eye_iris.R": {"rot": Quaternion(0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(0.000073, -0.000197, -0.032754)},
	"DEF-eye_master.L": {"rot": Quaternion(-0.002411, -0.022764, -0.000027, 0.999738), "pos": Vector3(0.000000, 0.000000, -0.000000)},
	"DEF-eye_master.R": {"rot": Quaternion(-0.002358, 0.022693, -0.000172, 0.999740), "pos": Vector3(0.000000, -0.000000, 0.000000)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.128513, -0.044916, 0.011999, 0.990618), "pos": Vector3(-0.000689, 0.000216, -0.070383)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.128512, 0.044916, -0.011999, 0.990618), "pos": Vector3(0.000689, 0.000216, -0.070383)},
	"DEF-f_index.02.L": {"rot": Quaternion(0.111572, -0.015072, -0.001198, 0.993641), "pos": Vector3(0.000000, 0.000000, -0.050266)},
	"DEF-f_index.02.R": {"rot": Quaternion(-0.129236, 0.014417, 0.004590, 0.991498), "pos": Vector3(-0.000000, 0.000000, -0.050616)},
	"DEF-f_index.03.L": {"rot": Quaternion(0.230359, 0.007036, -0.009427, 0.973035), "pos": Vector3(0.000000, 0.000000, -0.027820)},
	"DEF-f_index.03.R": {"rot": Quaternion(-0.007840, -0.008968, 0.007365, 0.999902), "pos": Vector3(-0.000000, 0.000000, -0.027973)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.063702, 0.057248, 0.070811, 0.993806), "pos": Vector3(0.000114, -0.000437, -0.071178)},
	"DEF-f_middle.01.R": {"rot": Quaternion(0.063701, -0.057248, -0.070811, 0.993806), "pos": Vector3(-0.000114, -0.000437, -0.071178)},
	"DEF-f_middle.02.L": {"rot": Quaternion(0.128643, -0.027892, -0.025115, 0.990981), "pos": Vector3(-0.000000, 0.000000, -0.059842)},
	"DEF-f_middle.02.R": {"rot": Quaternion(-0.112125, 0.021043, 0.031156, 0.992983), "pos": Vector3(0.000000, -0.000000, -0.060259)},
	"DEF-f_middle.03.L": {"rot": Quaternion(0.221079, 0.009914, 0.025555, 0.974871), "pos": Vector3(-0.000000, 0.000000, -0.025097)},
	"DEF-f_middle.03.R": {"rot": Quaternion(-0.017653, -0.003596, -0.027135, 0.999469), "pos": Vector3(-0.000000, -0.000001, -0.025248)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(0.032003, 0.147957, 0.063841, 0.986412), "pos": Vector3(0.000750, 0.000036, -0.072485)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(0.032004, -0.147957, -0.063841, 0.986412), "pos": Vector3(-0.000750, 0.000036, -0.072485)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(0.119288, 0.050609, 0.029263, 0.991137), "pos": Vector3(0.000000, 0.000000, -0.044291)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(-0.121124, -0.042276, -0.039979, 0.990931), "pos": Vector3(0.000000, -0.000000, -0.044599)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(0.212472, 0.021524, 0.030600, 0.976451), "pos": Vector3(0.000000, -0.000000, -0.019656)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(-0.026354, -0.013979, -0.034491, 0.998960), "pos": Vector3(0.000000, 0.000000, -0.019780)},
	"DEF-f_ring.01.L": {"rot": Quaternion(0.041020, 0.118805, 0.007550, 0.992041), "pos": Vector3(0.000651, -0.000213, -0.072231)},
	"DEF-f_ring.01.R": {"rot": Quaternion(0.041020, -0.118805, -0.007550, 0.992041), "pos": Vector3(-0.000651, -0.000214, -0.072231)},
	"DEF-f_ring.02.L": {"rot": Quaternion(0.119552, 0.006798, 0.000565, 0.992805), "pos": Vector3(-0.000000, -0.000000, -0.060173)},
	"DEF-f_ring.02.R": {"rot": Quaternion(-0.121370, -0.006544, -0.001798, 0.992584), "pos": Vector3(-0.000000, 0.000000, -0.060592)},
	"DEF-f_ring.03.L": {"rot": Quaternion(0.221930, 0.018841, 0.061553, 0.972935), "pos": Vector3(-0.000000, -0.000000, -0.023739)},
	"DEF-f_ring.03.R": {"rot": Quaternion(-0.016410, -0.003848, -0.064039, 0.997805), "pos": Vector3(0.000000, 0.000000, -0.023893)},
	"DEF-foot.L": {"rot": Quaternion(-0.836696, 0.078564, -0.164889, 0.516313), "pos": Vector3(-0.000000, -0.000000, -0.192299)},
	"DEF-foot.R": {"rot": Quaternion(-0.843657, 0.037080, 0.215962, 0.490131), "pos": Vector3(0.000000, 0.000000, -0.202128)},
	"DEF-forearm.L": {"rot": Quaternion(0.690235, 0.008044, 0.004214, 0.723528), "pos": Vector3(0.000000, 0.000000, -0.091847)},
	"DEF-forearm.L.001": {"rot": Quaternion(0.000001, 0.000000, 0.220087, 0.975480), "pos": Vector3(-0.000000, -0.000000, -0.082037)},
	"DEF-forearm.R": {"rot": Quaternion(0.137839, -0.002032, 0.019229, 0.990266), "pos": Vector3(0.000000, -0.000000, -0.108450)},
	"DEF-forearm.R.001": {"rot": Quaternion(0.000000, -0.000001, 0.131232, 0.991352), "pos": Vector3(-0.000000, 0.000000, -0.085361)},
	"DEF-forehead.L": {"rot": Quaternion(0.705477, 0.705351, 0.012410, 0.068032), "pos": Vector3(0.032285, 0.180613, -0.129973)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.768541, 0.621030, 0.013485, 0.153244), "pos": Vector3(0.074622, 0.166216, -0.131955)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.937075, 0.345079, 0.048549, 0.021279), "pos": Vector3(0.124123, 0.113188, -0.126773)},
	"DEF-forehead.R": {"rot": Quaternion(0.705477, -0.705350, -0.012409, 0.068032), "pos": Vector3(-0.032285, 0.180613, -0.129973)},
	"DEF-forehead.R.001": {"rot": Quaternion(0.768541, -0.621030, -0.013485, 0.153245), "pos": Vector3(-0.074622, 0.166216, -0.131955)},
	"DEF-forehead.R.002": {"rot": Quaternion(0.937076, -0.345079, -0.048548, 0.021280), "pos": Vector3(-0.124123, 0.113188, -0.126773)},
	"DEF-hand.L": {"rot": Quaternion(-0.186853, -0.227828, 0.220072, 0.929919), "pos": Vector3(0.000000, -0.000000, -0.082037)},
	"DEF-hand.R": {"rot": Quaternion(0.391047, -0.572671, 0.131242, 0.708453), "pos": Vector3(0.000000, 0.000000, -0.085361)},
	"DEF-jaw": {"rot": Quaternion(-0.418006, 0.003104, 0.010609, 0.908377), "pos": Vector3(-0.002511, 0.041996, -0.124739)},
	"DEF-jaw.L": {"rot": Quaternion(0.282174, 0.171610, 0.051494, 0.942484), "pos": Vector3(0.124299, 0.002074, -0.001804)},
	"DEF-jaw.L.001": {"rot": Quaternion(-0.300644, 0.160883, -0.000700, 0.940069), "pos": Vector3(0.000000, -0.000000, -0.062300)},
	"DEF-jaw.R": {"rot": Quaternion(0.284220, -0.153185, -0.039856, 0.945603), "pos": Vector3(-0.124299, -0.002074, 0.001804)},
	"DEF-jaw.R.001": {"rot": Quaternion(-0.300644, -0.160883, 0.000699, 0.940069), "pos": Vector3(-0.000000, 0.000000, -0.062300)},
	"DEF-jaw_master": {"rot": Quaternion(0.951580, 0.005708, -0.009467, 0.307202), "pos": Vector3(-0.000000, 0.060165, -0.012821)},
	"DEF-lid.B.L": {"rot": Quaternion(0.220695, 0.629659, 0.554969, 0.496822), "pos": Vector3(0.018775, -0.006584, -0.036105)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.106860, -0.129156, 0.017456, 0.985695), "pos": Vector3(-0.000000, 0.000000, -0.009003)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.244337, -0.152482, 0.025398, 0.957290), "pos": Vector3(-0.000000, 0.000000, -0.011806)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.022254, -0.329823, 0.014032, 0.943676), "pos": Vector3(-0.000000, -0.000000, -0.013564)},
	"DEF-lid.B.R": {"rot": Quaternion(0.218034, -0.632580, -0.552859, 0.496639), "pos": Vector3(-0.018754, -0.006838, -0.036068)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.106849, 0.129200, -0.017451, 0.985691), "pos": Vector3(0.000000, -0.000000, -0.009003)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.244341, 0.152461, -0.025404, 0.957292), "pos": Vector3(0.000000, 0.000000, -0.011806)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.022254, 0.329845, -0.014031, 0.943669), "pos": Vector3(-0.000000, 0.000000, -0.013564)},
	"DEF-lid.T.L": {"rot": Quaternion(0.590943, -0.004630, -0.387240, 0.707680), "pos": Vector3(-0.019449, -0.000663, -0.031096)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.143590, -0.359383, -0.034859, 0.921418), "pos": Vector3(0.000000, -0.000000, -0.010574)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.170138, -0.199026, -0.033699, 0.964524), "pos": Vector3(-0.000000, -0.000000, -0.015369)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.245833, -0.316617, -0.000170, 0.916144), "pos": Vector3(0.000000, 0.000000, -0.010443)},
	"DEF-lid.T.R": {"rot": Quaternion(0.587745, 0.005094, 0.386589, 0.710689), "pos": Vector3(0.019480, -0.000978, -0.031068)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.143587, 0.359365, 0.034857, 0.921425), "pos": Vector3(-0.000000, -0.000000, -0.010574)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.170149, 0.199054, 0.033702, 0.964516), "pos": Vector3(0.000000, 0.000000, -0.015369)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.245818, 0.316593, 0.000169, 0.916156), "pos": Vector3(-0.000000, 0.000000, -0.010443)},
	"DEF-lip.B.L": {"rot": Quaternion(-0.479740, -0.415611, 0.440968, 0.634558), "pos": Vector3(-0.000000, 0.191218, 0.065023)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.085847, 0.159601, -0.029630, 0.982995), "pos": Vector3(0.000000, 0.000000, -0.016999)},
	"DEF-lip.B.R": {"rot": Quaternion(-0.479745, 0.415604, -0.440963, 0.634563), "pos": Vector3(-0.000000, 0.191218, 0.065023)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.085845, -0.159583, 0.029631, 0.982998), "pos": Vector3(-0.000000, -0.000000, -0.016999)},
	"DEF-lip.T.L": {"rot": Quaternion(-0.635540, -0.407546, 0.380141, 0.534311), "pos": Vector3(-0.000000, 0.198401, 0.048191)},
	"DEF-lip.T.L.001": {"rot": Quaternion(0.000440, 0.194744, 0.081714, 0.977444), "pos": Vector3(0.000000, 0.000000, -0.018195)},
	"DEF-lip.T.R": {"rot": Quaternion(-0.635540, 0.407544, -0.380139, 0.534314), "pos": Vector3(-0.000000, 0.198401, 0.048191)},
	"DEF-lip.T.R.001": {"rot": Quaternion(0.000436, -0.194739, -0.081715, 0.977445), "pos": Vector3(-0.000000, -0.000000, -0.018195)},
	"DEF-nose": {"rot": Quaternion(0.975814, 0.000000, -0.000000, 0.218605), "pos": Vector3(-0.000000, 0.181951, -0.040631)},
	"DEF-nose.001": {"rot": Quaternion(-0.143636, 0.000000, -0.000000, 0.989631), "pos": Vector3(0.000000, -0.000000, -0.025941)},
	"DEF-nose.002": {"rot": Quaternion(-0.969703, -0.000000, -0.000000, 0.244287), "pos": Vector3(-0.000000, 0.216178, 0.008760)},
	"DEF-nose.003": {"rot": Quaternion(0.257621, -0.000001, -0.000000, 0.966246), "pos": Vector3(-0.000000, 0.000000, -0.018104)},
	"DEF-nose.004": {"rot": Quaternion(0.995800, 0.000000, -0.000001, 0.091551), "pos": Vector3(-0.000000, 0.195617, 0.032152)},
	"DEF-nose.L": {"rot": Quaternion(-0.000048, 0.008006, 0.177226, 0.984138), "pos": Vector3(0.000000, -0.000000, -0.052757)},
	"DEF-nose.L.001": {"rot": Quaternion(-0.134787, 0.498706, -0.815498, 0.260936), "pos": Vector3(0.019600, 0.185843, 0.027795)},
	"DEF-nose.R": {"rot": Quaternion(-0.000048, -0.008005, -0.177226, 0.984138), "pos": Vector3(-0.000000, -0.000000, -0.052757)},
	"DEF-nose.R.001": {"rot": Quaternion(-0.134787, -0.498708, 0.815497, 0.260935), "pos": Vector3(-0.019600, 0.185843, 0.027795)},
	"DEF-palm.01.L": {"rot": Quaternion(0.012482, 0.073815, -0.735519, 0.673355), "pos": Vector3(-0.002439, 0.013469, -0.022886)},
	"DEF-palm.01.R": {"rot": Quaternion(0.012482, -0.073815, 0.735519, 0.673355), "pos": Vector3(0.002439, 0.013470, -0.022886)},
	"DEF-palm.02.L": {"rot": Quaternion(-0.003358, -0.008756, -0.740178, 0.672346), "pos": Vector3(-0.005717, 0.000294, -0.026009)},
	"DEF-palm.02.R": {"rot": Quaternion(-0.003358, 0.008756, 0.740178, 0.672345), "pos": Vector3(0.005717, 0.000294, -0.026009)},
	"DEF-palm.03.L": {"rot": Quaternion(-0.026702, -0.051861, -0.705052, 0.706752), "pos": Vector3(-0.006327, -0.012324, -0.025456)},
	"DEF-palm.03.R": {"rot": Quaternion(-0.026702, 0.051861, 0.705052, 0.706752), "pos": Vector3(0.006327, -0.012324, -0.025456)},
	"DEF-palm.04.L": {"rot": Quaternion(-0.035085, -0.079435, -0.741244, 0.665595), "pos": Vector3(-0.005608, -0.024621, -0.023180)},
	"DEF-palm.04.R": {"rot": Quaternion(-0.035085, 0.079435, 0.741244, 0.665594), "pos": Vector3(0.005608, -0.024621, -0.023180)},
	"DEF-pelvis.L": {"rot": Quaternion(-0.136598, -0.160670, 0.945955, 0.246362), "pos": Vector3(0.000000, -0.000000, -0.000000)},
	"DEF-pelvis.R": {"rot": Quaternion(-0.136445, 0.148376, -0.949249, 0.241439), "pos": Vector3(-0.000000, -0.000000, 0.000000)},
	"DEF-shin.L": {"rot": Quaternion(0.921819, 0.216141, 0.086847, 0.309823), "pos": Vector3(0.000000, 0.000000, -0.216768)},
	"DEF-shin.L.001": {"rot": Quaternion(-0.000000, -0.000000, -0.168476, 0.985706), "pos": Vector3(0.000000, -0.000000, -0.192299)},
	"DEF-shin.R": {"rot": Quaternion(0.903505, -0.325876, -0.114247, 0.253834), "pos": Vector3(0.000000, 0.000000, -0.213356)},
	"DEF-shin.R.001": {"rot": Quaternion(0.000000, -0.000000, 0.220221, 0.975450), "pos": Vector3(-0.000000, -0.000000, -0.202129)},
	"DEF-shoulder.L": {"rot": Quaternion(-0.420331, -0.568365, 0.420572, 0.568685), "pos": Vector3(0.031081, 0.003290, -0.116305)},
	"DEF-shoulder.R": {"rot": Quaternion(-0.420572, 0.568685, -0.420331, 0.568365), "pos": Vector3(-0.031213, 0.003290, -0.116269)},
	"DEF-spine": {"rot": Quaternion(-0.532508, 0.461235, -0.493589, 0.509968), "pos": Vector3(0.005395, -0.016530, 0.331276)},
	"DEF-spine.001": {"rot": Quaternion(-0.290170, -0.000090, 0.000020, 0.956975), "pos": Vector3(0.000000, -0.000000, -0.159320)},
	"DEF-spine.002": {"rot": Quaternion(-0.193440, -0.000275, 0.000091, 0.981112), "pos": Vector3(-0.000000, -0.000000, -0.145167)},
	"DEF-spine.003": {"rot": Quaternion(-0.090162, 0.000085, 0.000061, 0.995927), "pos": Vector3(0.000000, -0.000000, -0.115000)},
	"DEF-spine.004": {"rot": Quaternion(0.238219, 0.000710, 0.000038, 0.971211), "pos": Vector3(-0.000000, -0.000000, -0.106379)},
	"DEF-spine.005": {"rot": Quaternion(-0.030991, -0.000446, -0.000011, 0.999520), "pos": Vector3(-0.000000, 0.000000, -0.067643)},
	"DEF-spine.006": {"rot": Quaternion(-0.012174, -0.000000, 0.000000, 0.999926), "pos": Vector3(0.000000, 0.000000, -0.067498)},
	"DEF-teeth.B": {"rot": Quaternion(0.879918, 0.011504, -0.002480, 0.474980), "pos": Vector3(-0.001055, -0.052464, -0.132976)},
	"DEF-teeth.T": {"rot": Quaternion(-0.722389, -0.000275, -0.000666, 0.691486), "pos": Vector3(-0.000000, 0.185258, 0.036534)},
	"DEF-temple.L": {"rot": Quaternion(-0.995016, -0.010780, -0.093221, 0.033721), "pos": Vector3(0.136794, 0.064828, -0.078952)},
	"DEF-temple.R": {"rot": Quaternion(-0.995016, 0.010780, 0.093221, 0.033720), "pos": Vector3(-0.136795, 0.064828, -0.078952)},
	"DEF-thigh.L": {"rot": Quaternion(0.266171, -0.135381, -0.581574, 0.756701), "pos": Vector3(0.166669, 0.048792, -0.080467)},
	"DEF-thigh.L.001": {"rot": Quaternion(0.000000, -0.000000, 0.190269, 0.981732), "pos": Vector3(-0.000000, 0.000000, -0.216768)},
	"DEF-thigh.R": {"rot": Quaternion(0.241337, 0.182171, 0.670366, 0.677628), "pos": Vector3(-0.139844, 0.041592, -0.074523)},
	"DEF-thigh.R.001": {"rot": Quaternion(-0.000000, 0.000000, -0.212794, 0.977097), "pos": Vector3(-0.000000, -0.000000, -0.213356)},
	"DEF-thumb.01.L": {"rot": Quaternion(-0.064849, 0.171975, -0.708030, 0.681845), "pos": Vector3(0.000174, 0.013870, 0.002334)},
	"DEF-thumb.01.R": {"rot": Quaternion(-0.064849, -0.171975, 0.708030, 0.681845), "pos": Vector3(-0.000173, 0.013870, 0.002335)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.041547, -0.027410, -0.012233, 0.998686), "pos": Vector3(0.000000, 0.000000, -0.084560)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.041548, 0.027410, 0.012233, 0.998686), "pos": Vector3(0.000000, 0.000000, -0.085149)},
	"DEF-thumb.03.L": {"rot": Quaternion(-0.098440, -0.022151, 0.015687, 0.994773), "pos": Vector3(-0.000000, -0.000000, -0.030632)},
	"DEF-thumb.03.R": {"rot": Quaternion(-0.098438, 0.022151, -0.015687, 0.994773), "pos": Vector3(-0.000000, -0.000000, -0.030846)},
	"DEF-toe.L": {"rot": Quaternion(-0.008338, -0.426030, -0.904484, 0.018380), "pos": Vector3(-0.000000, 0.000000, -0.132320)},
	"DEF-toe.R": {"rot": Quaternion(0.000157, -0.186211, -0.982510, 0.000079), "pos": Vector3(-0.000000, 0.000000, -0.126746)},
	"DEF-tongue": {"rot": Quaternion(0.925277, 0.010468, -0.003552, 0.379131), "pos": Vector3(-0.001033, -0.044181, -0.121975)},
	"DEF-tongue.001": {"rot": Quaternion(-0.179226, 0.000000, 0.000000, 0.983808), "pos": Vector3(0.000000, 0.000000, -0.022971)},
	"DEF-tongue.002": {"rot": Quaternion(-0.355452, 0.000000, -0.000000, 0.934695), "pos": Vector3(-0.000000, 0.000000, -0.030496)},
	"DEF-upper_arm.L": {"rot": Quaternion(0.113333, -0.506257, -0.481355, 0.706510), "pos": Vector3(-0.000862, -0.031375, -0.115606)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(0.000000, 0.000001, 0.001706, 0.999999), "pos": Vector3(0.000000, 0.000000, -0.091847)},
	"DEF-upper_arm.R": {"rot": Quaternion(-0.235358, 0.631253, 0.417062, 0.610070), "pos": Vector3(0.000862, -0.031376, -0.115606)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(0.000000, -0.000000, 0.019574, 0.999808), "pos": Vector3(-0.000000, -0.000000, -0.108450)},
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
