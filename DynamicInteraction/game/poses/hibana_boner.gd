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
	"DEF-foot.L": {"rot": Quaternion(-0.559871, -0.000837, 0.002992, 0.828574), "pos": Vector3(-0, 0.238056, -0), "scale": Vector3(1, 1, 1)},
	"DEF-foot.R": {"rot": Quaternion(-0.559873, 0.001116, -0.002791, 0.828573), "pos": Vector3(-0, 0.238056, -0), "scale": Vector3(1, 1, 1)},
	"DEF-forearm.L": {"rot": Quaternion(-1.593142e-06, -0.003475079, -7.388524e-06, 0.999994), "pos": Vector3(-3.330669e-16, 0.115659, 1.665335e-16), "scale": Vector3(1, 1, 1)},
	"DEF-forearm.L.001": {"rot": Quaternion(-0, -0.569007, -0, 0.822332), "pos": Vector3(0, 0.091738, 0), "scale": Vector3(1, 1, 1)},
	"DEF-forearm.R": {"rot": Quaternion(-1.726085e-06, 0.003483723, 7.139345e-06, 0.9999939), "pos": Vector3(3.330669e-16, 0.115697, -5.551115e-17), "scale": Vector3(1, 1, 1)},
	"DEF-forearm.R.001": {"rot": Quaternion(1e-06, 0.569014, -1e-06, 0.822328), "pos": Vector3(-0, 0.091775, -0), "scale": Vector3(1, 1, 1)},
	"DEF-forehead.L": {"rot": Quaternion(0.706849, -0.028558, 0.704882, 0.051861), "pos": Vector3(0.035284, 0.132859, 0.203684), "scale": Vector3(1, 1, 1)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.771849, -0.027702, 0.620559, 0.135606), "pos": Vector3(0.081553, 0.135743, 0.188066), "scale": Vector3(1, 1, 1)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.93732, -0.056438, 0.34387, -0.000183), "pos": Vector3(0.135652, 0.13274, 0.129914), "scale": Vector3(1, 1, 1)},
	"DEF-forehead.R": {"rot": Quaternion(0.706853, 0.028557, -0.704879, 0.05186), "pos": Vector3(-0.035284, 0.132859, 0.203684), "scale": Vector3(1, 1, 1)},
	"DEF-forehead.R.001": {"rot": Quaternion(0.771849, 0.027703, -0.620558, 0.135605), "pos": Vector3(-0.081553, 0.135743, 0.188066), "scale": Vector3(1, 1, 1)},
	"DEF-forehead.R.002": {"rot": Quaternion(0.93732, 0.056438, -0.34387, -0.000183), "pos": Vector3(-0.135652, 0.13274, 0.129914), "scale": Vector3(1, 1, 1)},
	"DEF-hand.L": {"rot": Quaternion(0.015318, -0.568992, -0.059525, 0.820043), "pos": Vector3(0, 0.091738, -0), "scale": Vector3(1, 1, 1)},
	"DEF-hand.R": {"rot": Quaternion(0.015128, 0.568999, 0.059465, 0.820046), "pos": Vector3(-0, 0.091775, 0), "scale": Vector3(1, 1, 1)},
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
	"DEF-shin.L": {"rot": Quaternion(0.6235518, 0.008233675, -0.04341048, 0.7805324), "pos": Vector3(8.326673e-17, 0.230021, 0), "scale": Vector3(1, 1, 1)},
	"DEF-shin.L.001": {"rot": Quaternion(0, -0.000928, -0, 1), "pos": Vector3(-0, 0.238056, -0), "scale": Vector3(1, 1, 1)},
	"DEF-shin.R": {"rot": Quaternion(0.6235674, -0.008290424, 0.04318413, 0.780532), "pos": Vector3(-1.665335e-16, 0.230021, 1.110223e-16), "scale": Vector3(1, 1, 1)},
	"DEF-shin.R.001": {"rot": Quaternion(-0, 0.000804, 0, 1), "pos": Vector3(0, 0.238056, 0), "scale": Vector3(1, 1, 1)},
	"DEF-shoulder.L": {"rot": Quaternion(-0, 0, -0, 1), "pos": Vector3(-0, -0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-shoulder.R": {"rot": Quaternion(-0, -0, 0, 1), "pos": Vector3(0, -0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-spine": {"rot": Quaternion(0.9954644, 0, 0, -0.09513504), "pos": Vector3(0, 0.04556303, 0.468798), "scale": Vector3(1, 1, 1)},
	"DEF-spine.001": {"rot": Quaternion(-0.259937, -2.1e-05, -9.3e-05, 0.965626), "pos": Vector3(-0, 0.14837, -0), "scale": Vector3(1, 1, 1)},
	"DEF-spine.002": {"rot": Quaternion(-0.604548, -0.0002855737, -0.0002196271, 0.7965686), "pos": Vector3(1.27612e-05, 0.08348349, -0.255298), "scale": Vector3(1, 1, 1)},
	"DEF-spine.003": {"rot": Quaternion(0.06535, -6.9e-05, 7.5e-05, 0.997862), "pos": Vector3(-0, 0.115109, -0), "scale": Vector3(1, 1, 1)},
	"DEF-spine.004": {"rot": Quaternion(0.238218, -3.8e-05, 0.000709, 0.971211), "pos": Vector3(-0, 0.106381, -0), "scale": Vector3(1, 1, 1)},
	"DEF-spine.005": {"rot": Quaternion(-0.221138, -7.4e-05, -0.00044, 0.975242), "pos": Vector3(0, 0.067645, -0), "scale": Vector3(1, 1, 1)},
	"DEF-spine.006": {"rot": Quaternion(-0.012174, 0, -0, 0.999926), "pos": Vector3(-0, 0.0675, -0), "scale": Vector3(1, 1, 1)},
	"DEF-teeth.B": {"rot": Quaternion(0, -0, -0, 1), "pos": Vector3(-0, -0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-teeth.T": {"rot": Quaternion(0, 0, -0, 1), "pos": Vector3(-0, 0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-temple.L": {"rot": Quaternion(-0.993983, 0.093444, -0.008642, 0.056495), "pos": Vector3(0.1495, 0.082951, 0.074725), "scale": Vector3(1, 1, 1)},
	"DEF-temple.R": {"rot": Quaternion(-0.993983, -0.093444, 0.008642, 0.056495), "pos": Vector3(-0.1495, 0.082951, 0.074725), "scale": Vector3(1, 1, 1)},
	"DEF-thigh.L": {"rot": Quaternion(0.5130779, 0.1173244, -0.01732793, 0.8501093), "pos": Vector3(0.096384, 0.067777, 0.01991), "scale": Vector3(1, 1, 1)},
	"DEF-thigh.L.001": {"rot": Quaternion(-0, 8.5e-05, 0, 1), "pos": Vector3(0, 0.230021, -0), "scale": Vector3(1, 1, 1)},
	"DEF-thigh.R": {"rot": Quaternion(0.5130737, -0.117342, 0.01734434, 0.850109), "pos": Vector3(-0.096384, 0.067777, 0.01991), "scale": Vector3(1, 1, 1)},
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
	"DEF-upper_arm.L": {"rot": Quaternion(-0.5890915, -0.2954872, -0.303102, 0.6883224), "pos": Vector3(-0.000862, 0.115608, -0.031376), "scale": Vector3(1, 1, 1)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(0, 0.001342, 1e-06, 0.999999), "pos": Vector3(0, 0.11566, 0), "scale": Vector3(1, 1, 1)},
	"DEF-upper_arm.R": {"rot": Quaternion(-0.5889738, 0.2954695, 0.3031991, 0.6883879), "pos": Vector3(0.000862, 0.115608, -0.031376), "scale": Vector3(1, 1, 1)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(-0, -0.001338, 1e-06, 0.999999), "pos": Vector3(-0, 0.115697, -0), "scale": Vector3(1, 1, 1)},
	"MCH-eye.L": {"rot": Quaternion(0.00229, -1e-06, 0.022724, 0.999739), "pos": Vector3(0, -0.036917, 0), "scale": Vector3(1, 1, 1)},
	"MCH-eye.R": {"rot": Quaternion(0.00229, 1e-06, -0.022724, 0.999739), "pos": Vector3(-0, -0.036917, 0), "scale": Vector3(1, 1, 1)},
	"MCH-jaw_master_bottom": {"rot": Quaternion(0.956095, -0, 0, 0.293056), "pos": Vector3(-0, 0.010986, 0.066326), "scale": Vector3(1, 1, 1)},
	"MCH-jaw_master_top": {"rot": Quaternion(0.956096, -0, 0, 0.293055), "pos": Vector3(-0, 0.010986, 0.066326), "scale": Vector3(1, 1, 1)},
	"MCH-spine": {"rot": Quaternion(-0.785633, 0, 0, 0.618692), "pos": Vector3(0, -0.105659, 0.003599), "scale": Vector3(1, 1, 1)},
	"MCH-spine.001": {"rot": Quaternion(-0, 0, 0, 1), "pos": Vector3(-0, -0.065223, 0.1262), "scale": Vector3(1, 1, 1)},
	"MCH-spine.002": {"rot": Quaternion(0.05233527, 3.340052e-07, -3.687332e-07, 0.9986296), "pos": Vector3(5.326651e-05, -0.09139189, 0.1318304), "scale": Vector3(1, 1, 1)},
	"MCH-spine.003": {"rot": Quaternion(-0.5136724, -8.847895e-05, -7.53473e-05, 0.8579864), "pos": Vector3(5.839985e-05, 0.1147786, 0.0009810775), "scale": Vector3(1, 1, 1)},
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
	"ORG-spine.003": {"rot": Quaternion(1e-07, -1.694066e-21, -3.388132e-21, 1), "pos": Vector3(4.065758e-20, -1.110223e-16, 1.110223e-16), "scale": Vector3(1, 1, 1)},
	"ORG-spine.004": {"rot": Quaternion(0.2305522, -0.0001000038, 0.0004338957, 0.9730599), "pos": Vector3(6.029989e-05, 0.1063675, -0.001677597), "scale": Vector3(1, 1, 1)},
	"ORG-spine.005": {"rot": Quaternion(-0.2211379, -7.391348e-05, -0.0004399893, 0.9752424), "pos": Vector3(-1.558719e-13, 0.06764499, 8.312397e-08), "scale": Vector3(1, 1, 1)},
	"ORG-spine.006": {"rot": Quaternion(-0.0121739, -9.999999e-08, 9.552285e-15, 0.9999259), "pos": Vector3(-7.981338e-14, 0.0675001, -6.483702e-14), "scale": Vector3(1, 1, 1)},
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
	"spine_fk.002": {"rot": Quaternion(0.6415669, 1e-07, 1e-07, 0.7670671), "pos": Vector3(-6.776264e-21, 0, 0), "scale": Vector3(1, 1, 1)},
	"spine_fk.003": {"rot": Quaternion(0.5792129, 1e-07, 1e-07, 0.8151763), "pos": Vector3(0, 0, 1e-07), "scale": Vector3(1, 1, 1)},
	"thigh_tweak.L": {"rot": Quaternion(0, -0, -0, 1), "pos": Vector3(-0.006017, 0.002165, -0.00027), "scale": Vector3(1, 1, 1)},
	"thigh_tweak.R": {"rot": Quaternion(0, 0, 0, 1), "pos": Vector3(0.006017, 0.002165, -0.00027), "scale": Vector3(1, 1, 1)},
	"torso": {"rot": Quaternion(0, 0, 0, 1), "pos": Vector3(0, -0.009999691, -0.4899997), "scale": Vector3(1, 1, 1)},
	"tweak_spine": {"rot": Quaternion(0, -0, -0, 1), "pos": Vector3(-0, -0.14837, -0), "scale": Vector3(1, 1, 1)},
	"tweak_spine.003": {"rot": Quaternion(2.775558e-17, -5.082198e-21, 0, 1), "pos": Vector3(5.421011e-20, -1e-07, 1.110223e-16), "scale": Vector3(1, 1, 1)},
}


## Postura base (dicionario osso -> {"rot","pos"}) para o palco aplicar.
func sample(t: float) -> Dictionary:
	return {}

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
## FRENTE3 HOMEM (2026-12-16): eixo do corpo dele alinhado ao dela
## (rotacao rigida 90 graus em Y pela pelve; pelve/peca/engajamento
## intactos) / tronco sentado / maos no alvo sem garra, conforme a
## pose. Ver docs/phase-2-2/malha-limpa/frente3-homem/.
## HELPERS ORG (2026-12-16 frente1): DEF-shoulder/breast/rosto sao
## filhos de ORG nao-posados; a compensacao local ficou velha apos
## levantar/rotacionar o tronco e arrastava o tronco ~0,5 m p/ o lado
## (massa fundida). Locais recalculados pelo frame atual da coluna
## (spine.003 ombro/peito, spine.006 rosto); cadeia principal intacta.
const MALE_BASE_POSE := {
	"root": {"rot": Quaternion(0.062788, -0.069878, 0.995429, -0.017213), "pos": Vector3(-0.138720, 0.412913, -0.924003), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"MCH-torso.parent": {"rot": Quaternion(-0.707107, 0.000000, 0.000000, 0.707107), "pos": Vector3(0.000000, 1.119846, -0.006614), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-breast.L": {"rot": Quaternion(-0.002437, 0.140850, 0.987525, -0.070348), "pos": Vector3(0.137098, 0.461094, -0.863444), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-breast.R": {"rot": Quaternion(0.013129, 0.140850, 0.987441, -0.070348), "pos": Vector3(-0.192846, 0.439245, -0.858175), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.L": {"rot": Quaternion(-0.468800, -0.611036, 0.126066, 0.625275), "pos": Vector3(-0.098574, -0.803872, 0.204173), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.L.001": {"rot": Quaternion(-0.251231, 0.004435, 0.019274, 0.967725), "pos": Vector3(-0.000000, 0.026928, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.L.002": {"rot": Quaternion(-0.304009, 0.009494, 0.060805, 0.950679), "pos": Vector3(0.000000, 0.025906, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.L.003": {"rot": Quaternion(-0.206723, 0.003956, 0.071048, 0.975809), "pos": Vector3(-0.000000, 0.015337, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.L.004": {"rot": Quaternion(0.920832, 0.051597, 0.369055, -0.114909), "pos": Vector3(-0.037586, -0.799721, 0.165653), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R": {"rot": Quaternion(-0.498125, 0.679657, -0.042332, 0.536792), "pos": Vector3(0.087624, -0.798803, 0.177851), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R.001": {"rot": Quaternion(-0.251228, -0.004434, -0.019271, 0.967726), "pos": Vector3(-0.000000, 0.026928, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R.002": {"rot": Quaternion(-0.304012, -0.009495, -0.060811, 0.950678), "pos": Vector3(-0.000000, 0.025906, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R.003": {"rot": Quaternion(-0.206722, -0.003955, -0.071043, 0.975809), "pos": Vector3(0.000000, 0.015337, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R.004": {"rot": Quaternion(0.861186, -0.042333, -0.497233, -0.096571), "pos": Vector3(0.018222, -0.798202, 0.157764), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.L": {"rot": Quaternion(-0.059983, 0.942662, 0.050074, 0.324473), "pos": Vector3(-0.098597, -0.832923, 0.217469), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.L.001": {"rot": Quaternion(-0.123363, -0.661628, 0.690509, -0.265005), "pos": Vector3(-0.106908, -0.776531, 0.220636), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.230464, 0.001450, 0.250759, 0.940215), "pos": Vector3(0.000000, 0.068701, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.L.003": {"rot": Quaternion(-0.485029, -0.157948, 0.814254, -0.277111), "pos": Vector3(-0.038353, -0.787110, 0.148912), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.R": {"rot": Quaternion(0.040973, 0.889258, 0.032425, -0.454412), "pos": Vector3(0.092879, -0.827710, 0.190401), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.R.001": {"rot": Quaternion(0.236553, -0.614471, 0.673343, 0.336270), "pos": Vector3(0.098721, -0.770933, 0.191567), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.230464, -0.001450, -0.250759, 0.940215), "pos": Vector3(0.000000, 0.068701, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.R.003": {"rot": Quaternion(0.598269, -0.104490, 0.745545, 0.274441), "pos": Vector3(0.013647, -0.785694, 0.141561), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.B.L": {"rot": Quaternion(-0.316506, 0.712280, 0.585765, 0.222172), "pos": Vector3(-0.035151, -0.904805, 0.161808), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.666127, 0.000000, 0.080985, 0.741428), "pos": Vector3(0.000000, 0.085693, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.B.R": {"rot": Quaternion(0.376044, 0.682454, 0.529514, -0.335355), "pos": Vector3(0.020427, -0.903292, 0.153952), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.666128, 0.000000, -0.080985, 0.741428), "pos": Vector3(0.000000, 0.085693, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.T.L": {"rot": Quaternion(0.488274, -0.198949, 0.778981, -0.339406), "pos": Vector3(-0.098597, -0.832923, 0.217469), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.371601, 0.000000, 0.522111, 0.767667), "pos": Vector3(-0.000000, 0.058252, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.T.R": {"rot": Quaternion(-0.368932, -0.162586, 0.848500, 0.342787), "pos": Vector3(0.092879, -0.827710, 0.190401), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.371600, -0.000000, -0.522111, 0.767667), "pos": Vector3(-0.000000, 0.058252, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-chin": {"rot": Quaternion(-0.040055, 0.203012, 0.976567, 0.059143), "pos": Vector3(-0.003162, 0.881582, 0.430100), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-chin.001": {"rot": Quaternion(-0.505838, -0.000000, -0.000000, 0.862629), "pos": Vector3(-0.000000, 0.018715, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-chin.L": {"rot": Quaternion(-0.526525, -0.000000, 0.288905, 0.799566), "pos": Vector3(0.000000, 0.069995, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-chin.R": {"rot": Quaternion(-0.526525, 0.000000, -0.288905, 0.799565), "pos": Vector3(0.000000, 0.069995, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L": {"rot": Quaternion(-0.161016, 0.984411, -0.009346, -0.070148), "pos": Vector3(-0.022193, -0.864886, 0.282535), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L.001": {"rot": Quaternion(-0.280560, 0.863641, 0.398341, -0.129360), "pos": Vector3(-0.034033, -0.829625, 0.282691), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L.002": {"rot": Quaternion(-0.353265, 0.245516, 0.888020, -0.162316), "pos": Vector3(-0.043146, -0.817081, 0.300858), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L.003": {"rot": Quaternion(-0.517760, -0.000000, -0.192017, 0.833699), "pos": Vector3(-0.000000, 0.033812, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L.004": {"rot": Quaternion(0.091285, 0.731064, -0.674286, 0.050509), "pos": Vector3(-0.026819, -0.866584, 0.304947), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R": {"rot": Quaternion(0.134879, 0.988267, -0.014678, -0.070148), "pos": Vector3(0.041357, -0.862404, 0.256422), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R.001": {"rot": Quaternion(0.313966, 0.873600, 0.371758, -0.006608), "pos": Vector3(0.051197, -0.826577, 0.254639), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R.002": {"rot": Quaternion(0.469990, 0.260561, 0.837504, 0.099020), "pos": Vector3(0.064416, -0.814004, 0.270053), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R.003": {"rot": Quaternion(-0.517760, 0.000000, 0.192017, 0.833699), "pos": Vector3(0.000000, 0.033812, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R.004": {"rot": Quaternion(-0.203221, 0.724788, -0.644555, -0.133913), "pos": Vector3(0.052078, -0.864389, 0.276613), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye.L": {"rot": Quaternion(0.013386, -0.027423, 0.997070, -0.070148), "pos": Vector3(0.108251, 0.161541, -0.849980), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye.R": {"rot": Quaternion(0.013566, -0.027246, 0.997072, -0.070148), "pos": Vector3(-0.105967, 0.146549, -0.847522), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_iris.L": {"rot": Quaternion(-0.000001, -0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, 0.043890, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_iris.R": {"rot": Quaternion(-0.000001, -0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000000, 0.043890, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_master.L": {"rot": Quaternion(0.013476, -0.000132, 0.997446, -0.070148), "pos": Vector3(0.107267, 0.139006, -0.854080), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_master.R": {"rot": Quaternion(0.013477, -0.000132, 0.997446, -0.070148), "pos": Vector3(-0.105080, 0.124072, -0.851213), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.127672, -0.012001, -0.044622, 0.990740), "pos": Vector3(-0.000000, 0.065258, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.127672, 0.012001, 0.044622, 0.990739), "pos": Vector3(0.000000, 0.065258, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_index.02.L": {"rot": Quaternion(-0.096935, 0.004239, -0.014452, 0.995177), "pos": Vector3(0.000000, 0.048413, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_index.02.R": {"rot": Quaternion(-0.096935, -0.004239, 0.014452, 0.995177), "pos": Vector3(-0.000000, 0.048413, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_index.03.L": {"rot": Quaternion(0.023879, 0.007650, 0.008670, 0.999648), "pos": Vector3(0.000000, 0.026767, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_index.03.R": {"rot": Quaternion(0.023879, -0.007650, -0.008670, 0.999648), "pos": Vector3(-0.000000, 0.026767, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.063270, -0.070814, 0.056860, 0.993856), "pos": Vector3(0.000000, 0.069742, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_middle.01.R": {"rot": Quaternion(0.063270, 0.070814, -0.056860, 0.993856), "pos": Vector3(0.000000, 0.069742, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_middle.02.L": {"rot": Quaternion(-0.079889, 0.030417, -0.021879, 0.996099), "pos": Vector3(-0.000000, 0.057654, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_middle.02.R": {"rot": Quaternion(-0.079888, -0.030417, 0.021878, 0.996099), "pos": Vector3(-0.000000, 0.057654, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_middle.03.L": {"rot": Quaternion(0.014137, -0.027014, 0.004431, 0.999525), "pos": Vector3(0.000000, 0.024160, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_middle.03.R": {"rot": Quaternion(0.014137, 0.027014, -0.004431, 0.999525), "pos": Vector3(-0.000000, 0.024160, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(0.031797, -0.063850, 0.147002, 0.986561), "pos": Vector3(0.000000, 0.068304, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(0.031797, 0.063850, -0.147002, 0.986561), "pos": Vector3(0.000000, 0.068304, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(-0.088952, -0.038880, 0.043307, 0.994334), "pos": Vector3(-0.000000, 0.042654, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(-0.088952, 0.038880, -0.043307, 0.994334), "pos": Vector3(0.000000, 0.042654, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(0.005431, -0.034085, 0.015009, 0.999291), "pos": Vector3(0.000000, 0.018910, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(0.005431, 0.034086, -0.015009, 0.999291), "pos": Vector3(0.000000, 0.018910, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_ring.01.L": {"rot": Quaternion(0.040750, -0.007551, 0.118022, 0.992146), "pos": Vector3(-0.000000, 0.069573, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_ring.01.R": {"rot": Quaternion(0.040750, 0.007550, -0.118022, 0.992146), "pos": Vector3(0.000000, 0.069573, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_ring.02.L": {"rot": Quaternion(-0.089104, -0.001784, 0.006571, 0.995999), "pos": Vector3(0.000000, 0.057960, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_ring.02.R": {"rot": Quaternion(-0.089105, 0.001784, -0.006570, 0.995999), "pos": Vector3(-0.000000, 0.057960, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_ring.03.L": {"rot": Quaternion(0.015288, -0.063911, 0.005856, 0.997821), "pos": Vector3(0.000000, 0.022851, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_ring.03.R": {"rot": Quaternion(0.015289, 0.063911, -0.005857, 0.997821), "pos": Vector3(-0.000000, 0.022851, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-foot.L": {"rot": Quaternion(-0.520316, 0.122592, 0.231011, 0.812943), "pos": Vector3(0.000000, 0.268928, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-foot.R": {"rot": Quaternion(-0.523927, -0.143306, -0.258056, 0.798981), "pos": Vector3(0.000000, 0.268929, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forearm.L": {"rot": Quaternion(0.546275, 0.104965, -0.426782, 0.713038), "pos": Vector3(-0.000000, 0.132381, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forearm.L.001": {"rot": Quaternion(-0.000000, -0.562822, -0.000000, 0.826578), "pos": Vector3(0.000000, 0.108935, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forearm.R": {"rot": Quaternion(0.693828, -0.102670, 0.381532, 0.602075), "pos": Vector3(-0.000000, 0.132381, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forearm.R.001": {"rot": Quaternion(-0.000000, 0.562822, 0.000000, 0.826578), "pos": Vector3(0.000000, 0.108934, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.L": {"rot": Quaternion(-0.653616, -0.030669, 0.756198, 0.003257), "pos": Vector3(-0.039856, -0.744447, 0.151077), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.L.001": {"rot": Quaternion(-0.562766, -0.096060, 0.820808, 0.018463), "pos": Vector3(-0.073118, -0.743068, 0.168244), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.L.002": {"rot": Quaternion(-0.278839, 0.015399, 0.960112, -0.013990), "pos": Vector3(-0.107453, -0.746732, 0.219522), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.R": {"rot": Quaternion(0.753583, -0.013197, 0.656937, -0.019311), "pos": Vector3(0.013413, -0.742997, 0.143546), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.R.001": {"rot": Quaternion(0.674463, -0.082497, 0.733190, -0.026953), "pos": Vector3(0.050006, -0.739716, 0.150838), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.R.002": {"rot": Quaternion(0.409922, 0.024714, 0.911676, -0.014182), "pos": Vector3(0.097346, -0.741156, 0.190570), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-hand.L": {"rot": Quaternion(-0.104617, -0.369966, 0.573315, 0.723526), "pos": Vector3(0.000000, 0.108935, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-hand.R": {"rot": Quaternion(-0.209930, 0.302123, -0.624080, 0.689330), "pos": Vector3(-0.000000, 0.108935, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw": {"rot": Quaternion(-0.016983, 0.530009, 0.844978, 0.069382), "pos": Vector3(0.003707, 0.903345, 0.384735), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw.L": {"rot": Quaternion(0.183859, 0.939055, 0.289971, 0.017007), "pos": Vector3(-0.097915, 0.834197, 0.287867), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw.L.001": {"rot": Quaternion(-0.298708, 0.000000, 0.157656, 0.941232), "pos": Vector3(0.000000, 0.055256, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw.R": {"rot": Quaternion(-0.118428, 0.949459, 0.269901, 0.107961), "pos": Vector3(0.107223, 0.813627, 0.309058), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw.R.001": {"rot": Quaternion(-0.298708, 0.000000, -0.157656, 0.941232), "pos": Vector3(-0.000000, 0.055256, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw_master": {"rot": Quaternion(0.013476, 0.833920, 0.547244, 0.070148), "pos": Vector3(0.004654, 0.823912, 0.298462), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.L": {"rot": Quaternion(-0.531346, -0.267994, -0.426271, 0.681281), "pos": Vector3(0.089856, 0.086637, -0.861488), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.097239, -0.016502, -0.126256, 0.987082), "pos": Vector3(0.000000, 0.012512, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.224860, -0.023276, -0.148983, 0.962653), "pos": Vector3(-0.000000, 0.016664, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.022743, -0.014688, -0.315970, 0.948383), "pos": Vector3(0.000000, 0.019080, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.R": {"rot": Quaternion(-0.551976, 0.209204, 0.531535, 0.607476), "pos": Vector3(-0.074262, 0.078521, -0.859930), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.097240, 0.016502, 0.126257, 0.987082), "pos": Vector3(-0.000000, 0.012512, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.224860, 0.023276, 0.148983, 0.962653), "pos": Vector3(-0.000000, 0.016664, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.022744, 0.014688, 0.315968, 0.948384), "pos": Vector3(-0.000000, 0.019080, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.L": {"rot": Quaternion(-0.453525, 0.539511, 0.708441, -0.036784), "pos": Vector3(0.142192, 0.103067, -0.855855), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.145649, 0.031514, -0.342090, 0.927776), "pos": Vector3(0.000000, 0.013585, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.158857, 0.029529, -0.159893, 0.973821), "pos": Vector3(0.000000, 0.021753, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.244099, -0.002720, -0.303540, 0.921017), "pos": Vector3(0.000000, 0.014574, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.R": {"rot": Quaternion(0.392430, 0.598460, 0.694176, -0.077224), "pos": Vector3(-0.128725, 0.079852, -0.851398), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.145648, -0.031514, 0.342094, 0.927774), "pos": Vector3(-0.000000, 0.013585, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.158855, -0.029527, 0.159879, 0.973823), "pos": Vector3(-0.000000, 0.021752, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.244100, 0.002719, 0.303549, 0.921013), "pos": Vector3(-0.000000, 0.014574, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.B.L": {"rot": Quaternion(-0.472351, 0.667652, -0.505733, -0.274519), "pos": Vector3(-0.008785, 0.824005, 0.428642), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.087964, 0.029603, 0.163556, 0.982158), "pos": Vector3(0.000000, 0.015501, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.B.R": {"rot": Quaternion(0.585505, 0.585888, -0.479523, 0.289787), "pos": Vector3(-0.008785, 0.824005, 0.428642), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.087964, -0.029603, -0.163557, 0.982158), "pos": Vector3(0.000000, 0.015501, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.T.L": {"rot": Quaternion(-0.409263, 0.793328, -0.356852, -0.275301), "pos": Vector3(-0.010261, 0.806557, 0.425997), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.T.L.001": {"rot": Quaternion(-0.002952, -0.082348, 0.196999, 0.976935), "pos": Vector3(0.000000, 0.016616, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.T.R": {"rot": Quaternion(0.520312, 0.716465, -0.338690, 0.318187), "pos": Vector3(-0.010261, 0.806557, 0.425997), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.T.R.001": {"rot": Quaternion(-0.002952, 0.082348, -0.196999, 0.976935), "pos": Vector3(-0.000000, 0.016616, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose": {"rot": Quaternion(0.071425, -0.200009, 0.977187, 0.000830), "pos": Vector3(-0.010749, -0.823482, 0.149442), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.001": {"rot": Quaternion(-0.148094, 0.000000, -0.000000, 0.988973), "pos": Vector3(0.000000, 0.021988, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.002": {"rot": Quaternion(-0.492565, -0.022931, 0.067650, 0.867339), "pos": Vector3(0.013462, -0.036700, -0.837843), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.003": {"rot": Quaternion(0.262795, 0.000000, -0.000000, 0.964852), "pos": Vector3(0.000000, 0.015604, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.004": {"rot": Quaternion(0.070830, -0.060388, 0.995616, -0.009238), "pos": Vector3(-0.010343, -0.885403, 0.140387), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.L": {"rot": Quaternion(-0.023361, -0.176837, 0.035902, 0.983308), "pos": Vector3(0.000000, 0.045921, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.L.001": {"rot": Quaternion(0.093570, 0.210620, 0.951389, 0.204313), "pos": Vector3(0.025700, -0.007703, -0.853221), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.R": {"rot": Quaternion(-0.023361, 0.176837, -0.035902, 0.983308), "pos": Vector3(0.000000, 0.045921, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.R.001": {"rot": Quaternion(-0.096530, 0.189887, 0.915602, -0.341024), "pos": Vector3(-0.007129, -0.012344, -0.852330), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.01.L": {"rot": Quaternion(-0.000000, -0.000000, -0.000000, 1.000000), "pos": Vector3(0.000000, -0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.01.R": {"rot": Quaternion(-0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, -0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.02.L": {"rot": Quaternion(0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.02.R": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.03.L": {"rot": Quaternion(0.000000, -0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.03.R": {"rot": Quaternion(-0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.04.L": {"rot": Quaternion(0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.04.R": {"rot": Quaternion(-0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-pelvis.L": {"rot": Quaternion(0.575250, 0.488530, 0.501684, 0.422775), "pos": Vector3(0.198075, -0.259239, -0.614362), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-pelvis.R": {"rot": Quaternion(0.289049, 0.852876, 0.101566, 0.422775), "pos": Vector3(-0.165109, -0.245342, -0.629624), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shin.L": {"rot": Quaternion(0.838924, 0.084386, 0.033603, 0.536616), "pos": Vector3(-0.000000, 0.198955, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shin.L.001": {"rot": Quaternion(-0.000000, -0.001799, -0.000000, 0.999998), "pos": Vector3(0.000000, 0.268929, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shin.R": {"rot": Quaternion(0.846734, -0.081165, 0.005871, 0.525756), "pos": Vector3(-0.000000, 0.198956, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shin.R.001": {"rot": Quaternion(-0.000000, 0.001807, 0.000000, 0.999998), "pos": Vector3(-0.000000, 0.268929, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shoulder.L": {"rot": Quaternion(0.193749, -0.005346, 0.978511, -0.070348), "pos": Vector3(0.335865, -0.020537, -0.871983), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shoulder.R": {"rot": Quaternion(-0.193749, 0.005346, 0.978511, -0.070348), "pos": Vector3(-0.330077, -0.064405, -0.870373), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine": {"rot": Quaternion(0.902278, -0.000000, -0.000000, 0.431156), "pos": Vector3(-0.000000, 0.056545, 0.924846), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine.001": {"rot": Quaternion(0.023383, -0.000045, 0.003599, 0.999720), "pos": Vector3(-0.000000, 0.161688, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine.002": {"rot": Quaternion(0.095390, -0.000144, 0.003597, 0.995434), "pos": Vector3(0.000000, 0.146198, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine.003": {"rot": Quaternion(0.086959, 0.000042, 0.002641, 0.996208), "pos": Vector3(-0.000000, 0.133355, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine.004": {"rot": Quaternion(0.420037, 0.000918, 0.001956, 0.907505), "pos": Vector3(-0.000000, 0.109956, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine.005": {"rot": Quaternion(-0.029295, -0.000000, -0.000000, 0.999571), "pos": Vector3(0.000000, 0.083561, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine.006": {"rot": Quaternion(-0.072979, 0.000000, -0.000000, 0.997333), "pos": Vector3(-0.000000, 0.090111, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-teeth.B": {"rot": Quaternion(-0.013476, 0.000132, 0.997446, -0.070148), "pos": Vector3(-0.007477, -0.001867, -0.852749), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-teeth.T": {"rot": Quaternion(-0.013476, 0.000132, 0.997446, -0.070148), "pos": Vector3(-0.008870, 0.008465, -0.852770), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-temple.L": {"rot": Quaternion(0.060188, 0.047881, 0.991560, -0.104370), "pos": Vector3(-0.110706, -0.787792, 0.264078), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-temple.R": {"rot": Quaternion(0.077879, 0.060375, 0.992676, 0.069883), "pos": Vector3(0.114999, -0.781647, 0.232170), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thigh.L": {"rot": Quaternion(0.733260, 0.400240, -0.157653, 0.526577), "pos": Vector3(0.079649, 0.075817, 0.019652), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thigh.L.001": {"rot": Quaternion(-0.000000, 0.000561, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.198956, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thigh.R": {"rot": Quaternion(0.674122, -0.509530, 0.196607, 0.497277), "pos": Vector3(-0.079649, 0.075817, 0.019652), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thigh.R.001": {"rot": Quaternion(-0.000000, -0.000560, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.198956, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.01.L": {"rot": Quaternion(-0.064445, 0.708184, 0.170903, 0.681993), "pos": Vector3(0.000930, -0.001006, 0.013027), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.01.R": {"rot": Quaternion(-0.064445, -0.708184, -0.170903, 0.681993), "pos": Vector3(-0.000930, -0.001006, 0.013027), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.195796, 0.007834, -0.028816, 0.980190), "pos": Vector3(-0.000000, 0.081411, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.195796, -0.007834, 0.028816, 0.980190), "pos": Vector3(-0.000000, 0.081412, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.03.L": {"rot": Quaternion(0.057633, -0.019001, -0.019288, 0.997971), "pos": Vector3(-0.000000, 0.029504, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.03.R": {"rot": Quaternion(0.057633, 0.019001, 0.019288, 0.997971), "pos": Vector3(-0.000000, 0.029504, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-toe.L": {"rot": Quaternion(0.000002, 0.982578, -0.185851, 0.000050), "pos": Vector3(-0.000000, 0.103644, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-toe.R": {"rot": Quaternion(-0.000022, 0.982578, -0.185850, 0.000055), "pos": Vector3(0.000000, 0.103644, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-tongue": {"rot": Quaternion(0.070059, 0.820962, -0.566497, 0.013928), "pos": Vector3(-0.006023, 0.833238, 0.410868), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-tongue.001": {"rot": Quaternion(-0.185166, 0.000000, 0.000000, 0.982707), "pos": Vector3(-0.000000, 0.019861, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-tongue.002": {"rot": Quaternion(-0.360012, 0.000000, -0.000000, 0.932948), "pos": Vector3(-0.000000, 0.026375, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-upper_arm.L": {"rot": Quaternion(-0.009080, 0.141216, 0.907945, -0.394477), "pos": Vector3(0.132790, 0.213997, -0.022851), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(-0.000000, 0.000831, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.132381, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-upper_arm.R": {"rot": Quaternion(0.002844, 0.039915, 0.910810, 0.410882), "pos": Vector3(-0.132790, 0.213997, -0.022851), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(0.000000, -0.000831, -0.000000, 1.000000), "pos": Vector3(-0.000000, 0.132381, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.L.002": {"rot": Quaternion(0.141074, 0.035072, 0.122047, 0.981821), "pos": Vector3(-0.000000, 0.050634, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.L.004": {"rot": Quaternion(0.000979, -0.044857, 0.949885, -0.309362), "pos": Vector3(0.156798, 0.325670, -0.823757), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.R.002": {"rot": Quaternion(0.141074, -0.035072, -0.122047, 0.981821), "pos": Vector3(-0.000000, 0.050634, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.R.004": {"rot": Quaternion(0.034385, -0.036177, 0.982926, 0.177104), "pos": Vector3(-0.172524, 0.303822, -0.818804), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"butt.l": {"rot": Quaternion(-0.085750, -0.719844, -0.152623, 0.671698), "pos": Vector3(-0.160694, 0.639534, 0.276710), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"butt.r": {"rot": Quaternion(-0.000511, -0.721462, -0.247389, 0.646755), "pos": Vector3(0.036746, 0.675194, 0.113663), "scale": Vector3(1.000000, 1.000000, 1.000000)},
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


## Ancora (frente 4): desloca masculino+peca juntos p/
## selar o engajamento medido (ver RELATORIO).
func male_shift() -> Vector3:
	return Vector3(0.019, 0.092, -0.060) # alvo peca 2026-12-15: ponta->ancora+15mm eixo, medido palco 349b80c

## Thrust dele em fase com o quadril dela (frente 4): masculino+
## peca sobem juntos +-18 mm no pico do ciclo (frame 220, fase 0),
## sem deslizar a peca contra a pelve dele.
func male_track(t: float) -> Vector3:
	var c := cos(TAU * cycle_phase(frame_for_time(t)))
	return Vector3(0.0, 0.018 * c, 0.008 * c)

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
