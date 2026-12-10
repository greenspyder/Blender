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
	"DEF-ass.L": {"rot": Quaternion(0.633301, 0.028373, 0.024496, 0.772997), "pos": Vector3(-0.000246, 0.000683, -0.002315), "scale": Vector3(0.994163, 1.078709, 0.921906)},
	"DEF-ass.R": {"rot": Quaternion(0.634939, -0.030522, -0.018594, 0.771735), "pos": Vector3(-0.000046, 0.000668, -0.002297), "scale": Vector3(1.009277, 1.078368, 0.905930)},
	"DEF-breast.L": {"rot": Quaternion(-0.131589, 0.003739, -0.002090, 0.991295), "pos": Vector3(0.000000, -0.000000, -0.000000), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-breast.R": {"rot": Quaternion(-0.131589, -0.003741, 0.002092, 0.991295), "pos": Vector3(0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 0.999998)},
	"DEF-brow.B.L": {"rot": Quaternion(0.055867, 0.519166, -0.552188, 0.649950), "pos": Vector3(0.067248, 0.085237, -0.041131), "scale": Vector3(0.907114, 0.950718, 1.160183)},
	"DEF-brow.B.L.001": {"rot": Quaternion(-0.228879, 0.012462, -0.003626, 0.973368), "pos": Vector3(0.000403, 0.001067, -0.017317), "scale": Vector3(1.013780, 1.017196, 0.968060)},
	"DEF-brow.B.L.002": {"rot": Quaternion(-0.256171, 0.051727, -0.007990, 0.965214), "pos": Vector3(0.000079, -0.000735, -0.018123), "scale": Vector3(1.020323, 0.955273, 1.036559)},
	"DEF-brow.B.L.003": {"rot": Quaternion(-0.197653, 0.070328, -0.004033, 0.977738), "pos": Vector3(-0.000149, -0.000986, -0.010817), "scale": Vector3(0.986192, 0.922764, 1.099613)},
	"DEF-brow.B.L.004": {"rot": Quaternion(-0.432633, 0.896692, -0.092157, 0.016705), "pos": Vector3(0.017738, 0.106449, -0.043838), "scale": Vector3(0.930137, 0.931575, 1.156764)},
	"DEF-brow.B.R": {"rot": Quaternion(0.055867, -0.519167, 0.552180, 0.649955), "pos": Vector3(-0.067229, 0.085216, -0.041146), "scale": Vector3(0.907014, 0.950705, 1.160311)},
	"DEF-brow.B.R.001": {"rot": Quaternion(-0.228867, -0.012483, 0.003631, 0.973371), "pos": Vector3(-0.000399, 0.001066, -0.017318), "scale": Vector3(1.013761, 1.017147, 0.968152)},
	"DEF-brow.B.R.002": {"rot": Quaternion(-0.256185, -0.051721, 0.007998, 0.965210), "pos": Vector3(-0.000073, -0.000736, -0.018123), "scale": Vector3(1.020249, 0.955232, 1.036688)},
	"DEF-brow.B.R.003": {"rot": Quaternion(-0.197651, -0.070324, 0.004032, 0.977738), "pos": Vector3(0.000154, -0.000987, -0.010817), "scale": Vector3(0.986105, 0.922763, 1.099709)},
	"DEF-brow.B.R.004": {"rot": Quaternion(0.432639, 0.896689, -0.092159, -0.016703), "pos": Vector3(-0.017713, 0.106444, -0.043842), "scale": Vector3(0.929870, 0.931788, 1.156829)},
	"DEF-brow.T.L": {"rot": Quaternion(-0.031938, -0.025097, 0.390410, 0.919745), "pos": Vector3(0.069154, 0.074778, -0.019929), "scale": Vector3(0.949558, 0.956023, 1.103091)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.660435, 0.182683, 0.316812, 0.655807), "pos": Vector3(0.071833, 0.075446, -0.060119), "scale": Vector3(0.963040, 1.033308, 1.005009)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.220605, 0.256416, 0.003591, 0.941048), "pos": Vector3(0.000558, -0.002193, -0.048806), "scale": Vector3(0.987564, 1.017452, 0.993393)},
	"DEF-brow.T.L.003": {"rot": Quaternion(0.794587, 0.549784, 0.230676, 0.114712), "pos": Vector3(0.016482, 0.118486, -0.058122), "scale": Vector3(0.951093, 0.977747, 1.076920)},
	"DEF-brow.T.R": {"rot": Quaternion(-0.031937, 0.025093, -0.390415, 0.919743), "pos": Vector3(-0.069133, 0.074756, -0.019944), "scale": Vector3(0.949255, 0.956294, 1.103123)},
	"DEF-brow.T.R.001": {"rot": Quaternion(0.660435, -0.182688, -0.316813, 0.655805), "pos": Vector3(-0.071822, 0.075423, -0.060134), "scale": Vector3(0.962686, 1.033369, 1.005298)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.220598, -0.256414, -0.003599, 0.941050), "pos": Vector3(-0.000558, -0.002186, -0.048806), "scale": Vector3(0.987562, 1.017313, 0.993551)},
	"DEF-brow.T.R.003": {"rot": Quaternion(0.794583, -0.549788, -0.230678, 0.114715), "pos": Vector3(-0.016456, 0.118480, -0.058125), "scale": Vector3(0.950902, 0.977780, 1.077081)},
	"DEF-cheek.B.L": {"rot": Quaternion(-0.549701, -0.349081, 0.287933, 0.702186), "pos": Vector3(0.018457, 0.105853, 0.033741), "scale": Vector3(0.952481, 1.033715, 1.013462)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.653184, 0.078375, -0.001536, 0.753131), "pos": Vector3(-0.000326, -0.001371, -0.061241), "scale": Vector3(1.033316, 0.972809, 0.995948)},
	"DEF-cheek.B.R": {"rot": Quaternion(-0.549700, 0.349082, -0.287938, 0.702185), "pos": Vector3(-0.018413, 0.105847, 0.033737), "scale": Vector3(0.952155, 1.033710, 1.013819)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.653180, -0.078372, 0.001547, 0.753135), "pos": Vector3(0.000334, -0.001365, -0.061242), "scale": Vector3(1.033312, 0.972801, 0.995960)},
	"DEF-cheek.T.L": {"rot": Quaternion(0.814607, -0.424898, 0.352082, 0.178651), "pos": Vector3(0.069154, 0.074778, -0.019929), "scale": Vector3(1.056185, 0.974915, 0.968839)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.367119, 0.500339, -0.008098, 0.784104), "pos": Vector3(0.000775, 0.000430, -0.041631), "scale": Vector3(1.027662, 0.996839, 0.974151)},
	"DEF-cheek.T.R": {"rot": Quaternion(0.814607, 0.424893, -0.352087, 0.178652), "pos": Vector3(-0.069133, 0.074756, -0.019944), "scale": Vector3(1.056198, 0.974620, 0.969127)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.367117, -0.500334, 0.008089, 0.784109), "pos": Vector3(-0.000770, 0.000439, -0.041631), "scale": Vector3(1.027684, 0.996765, 0.974203)},
	"DEF-chin": {"rot": Quaternion(-0.686254, 0.000000, -0.000000, 0.727362), "pos": Vector3(0.000019, 0.002179, -0.102864), "scale": Vector3(0.980923, 1.044752, 0.977476)},
	"DEF-chin.001": {"rot": Quaternion(-0.531151, 0.000001, -0.000004, 0.847277), "pos": Vector3(0.000001, -0.000454, -0.013370), "scale": Vector3(1.023988, 1.034552, 0.944660)},
	"DEF-chin.L": {"rot": Quaternion(-0.488048, 0.271688, -0.002479, 0.829451), "pos": Vector3(0.001152, 0.000644, -0.050018), "scale": Vector3(1.005932, 0.999194, 0.994892)},
	"DEF-chin.R": {"rot": Quaternion(-0.488045, -0.271681, 0.002479, 0.829455), "pos": Vector3(-0.001140, 0.000642, -0.050018), "scale": Vector3(1.005702, 0.999220, 0.995095)},
	"DEF-ear.L": {"rot": Quaternion(0.000142, -0.000036, 0.000007, 1.000000), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(0.999999, 0.999986, 1.000015)},
	"DEF-ear.L.001": {"rot": Quaternion(-0.405063, -0.178574, 0.000383, 0.896680), "pos": Vector3(0.000264, 0.001363, -0.026554), "scale": Vector3(0.969987, 1.068412, 0.960337)},
	"DEF-ear.L.002": {"rot": Quaternion(0.873828, 0.373600, -0.004720, -0.311168), "pos": Vector3(0.005582, -0.010460, -0.036593), "scale": Vector3(0.978492, 0.977315, 1.041228)},
	"DEF-ear.L.003": {"rot": Quaternion(-0.536221, -0.192260, -0.003000, 0.821885), "pos": Vector3(-0.000530, -0.000309, -0.024163), "scale": Vector3(1.015921, 1.007388, 0.977785)},
	"DEF-ear.L.004": {"rot": Quaternion(0.659781, 0.258331, 0.000213, 0.705659), "pos": Vector3(0.005868, -0.015390, 0.000754), "scale": Vector3(0.989329, 1.007645, 1.005177)},
	"DEF-ear.R": {"rot": Quaternion(0.000140, 0.000038, -0.000008, 1.000000), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(0.999999, 0.999986, 1.000015)},
	"DEF-ear.R.001": {"rot": Quaternion(-0.405063, 0.178581, -0.000384, 0.896679), "pos": Vector3(-0.000269, 0.001361, -0.026554), "scale": Vector3(0.969805, 1.068312, 0.960617)},
	"DEF-ear.R.002": {"rot": Quaternion(0.873828, -0.373603, 0.004716, -0.311164), "pos": Vector3(-0.005592, -0.010464, -0.036594), "scale": Vector3(0.978181, 0.977690, 1.041160)},
	"DEF-ear.R.003": {"rot": Quaternion(-0.536220, 0.192259, 0.003000, 0.821885), "pos": Vector3(0.000531, -0.000307, -0.024163), "scale": Vector3(1.015924, 1.007415, 0.977756)},
	"DEF-ear.R.004": {"rot": Quaternion(0.659781, -0.258331, -0.000217, 0.705659), "pos": Vector3(-0.005873, -0.015392, 0.000751), "scale": Vector3(0.989248, 1.007527, 1.005366)},
	"DEF-eye.L": {"rot": Quaternion(0.000021, -0.000000, 0.000001, 1.000000), "pos": Vector3(-0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 0.999998, 1.000002)},
	"DEF-eye.R": {"rot": Quaternion(0.000020, 0.000000, -0.000001, 1.000000), "pos": Vector3(-0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 0.999998, 1.000002)},
	"DEF-eye_iris.L": {"rot": Quaternion(0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(0.000024, 0.001852, -0.035223), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_iris.R": {"rot": Quaternion(0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000035, 0.001852, -0.035225), "scale": Vector3(1.000000, 1.000000, 0.999999)},
	"DEF-eye_master.L": {"rot": Quaternion(0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_master.R": {"rot": Quaternion(0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.091147, -0.005089, 0.009707, 0.995777), "pos": Vector3(-0.016768, -0.016503, -0.050925), "scale": Vector3(1.036440, 1.105064, 0.856112)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.114494, 0.040284, -0.000456, 0.992607), "pos": Vector3(0.007049, -0.012472, -0.052461), "scale": Vector3(1.028678, 1.106866, 0.875486)},
	"DEF-f_index.02.L": {"rot": Quaternion(0.127524, -0.029153, 0.001102, 0.991406), "pos": Vector3(-0.007139, -0.006670, -0.036698), "scale": Vector3(1.021494, 1.110619, 0.863527)},
	"DEF-f_index.02.R": {"rot": Quaternion(-0.100782, 0.017333, 0.018653, 0.994583), "pos": Vector3(0.001513, -0.005767, -0.037937), "scale": Vector3(0.997361, 0.920986, 1.078936)},
	"DEF-f_index.03.L": {"rot": Quaternion(0.242959, -0.008167, -0.002201, 0.970000), "pos": Vector3(-0.003465, -0.003234, -0.020568), "scale": Vector3(0.990558, 1.173202, 0.809629)},
	"DEF-f_index.03.R": {"rot": Quaternion(-0.019413, -0.011496, -0.002414, 0.999743), "pos": Vector3(0.002231, -0.004044, -0.020999), "scale": Vector3(0.993136, 0.993633, 1.015148)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.060694, 0.065758, 0.067539, 0.993695), "pos": Vector3(-0.014374, -0.014715, -0.051331), "scale": Vector3(0.983572, 1.016623, 1.000631)},
	"DEF-f_middle.01.R": {"rot": Quaternion(0.073072, -0.058086, -0.050586, 0.994348), "pos": Vector3(0.005552, -0.010161, -0.053484), "scale": Vector3(1.042059, 1.007179, 0.974672)},
	"DEF-f_middle.02.L": {"rot": Quaternion(0.116559, -0.017329, -0.020897, 0.992813), "pos": Vector3(-0.012275, -0.010633, -0.043111), "scale": Vector3(1.003005, 1.133253, 0.844297)},
	"DEF-f_middle.02.R": {"rot": Quaternion(-0.101056, 0.026758, 0.030419, 0.994056), "pos": Vector3(0.003942, -0.009983, -0.044684), "scale": Vector3(0.985779, 0.927050, 1.080286)},
	"DEF-f_middle.03.L": {"rot": Quaternion(0.237981, -0.006299, 0.027665, 0.970855), "pos": Vector3(-0.003571, -0.002915, -0.018416), "scale": Vector3(1.026224, 1.147902, 0.807162)},
	"DEF-f_middle.03.R": {"rot": Quaternion(-0.028811, -0.008719, -0.030080, 0.999094), "pos": Vector3(0.002656, -0.004433, -0.018764), "scale": Vector3(1.024328, 0.951453, 1.024760)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(0.051640, 0.126868, 0.065619, 0.988399), "pos": Vector3(-0.011334, -0.011986, -0.052391), "scale": Vector3(0.900048, 0.996403, 1.095106)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(0.052148, -0.144792, -0.044197, 0.987098), "pos": Vector3(0.003906, -0.007255, -0.054819), "scale": Vector3(1.001724, 0.988550, 1.034894)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(0.100361, 0.072792, 0.025187, 0.991965), "pos": Vector3(-0.009581, -0.009353, -0.032037), "scale": Vector3(0.962563, 1.095416, 0.941554)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(-0.112536, -0.039669, -0.033311, 0.992296), "pos": Vector3(0.002588, -0.008278, -0.033046), "scale": Vector3(1.009048, 0.845072, 1.124782)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(0.216617, 0.023470, 0.032103, 0.975446), "pos": Vector3(-0.003370, -0.003061, -0.014269), "scale": Vector3(1.009886, 1.155864, 0.806771)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(-0.050048, -0.019548, -0.046498, 0.997472), "pos": Vector3(0.002079, -0.004158, -0.014660), "scale": Vector3(1.021398, 0.935578, 1.048893)},
	"DEF-f_ring.01.L": {"rot": Quaternion(0.045007, 0.099466, 0.015327, 0.993904), "pos": Vector3(-0.012979, -0.012567, -0.052088), "scale": Vector3(0.883875, 1.036329, 1.069760)},
	"DEF-f_ring.01.R": {"rot": Quaternion(0.050102, -0.114617, -0.008595, 0.992108), "pos": Vector3(0.004968, -0.008605, -0.054439), "scale": Vector3(0.958595, 1.040137, 1.021147)},
	"DEF-f_ring.02.L": {"rot": Quaternion(0.104342, 0.032250, -0.005725, 0.994002), "pos": Vector3(-0.013365, -0.011691, -0.043511), "scale": Vector3(0.982156, 1.115315, 0.897010)},
	"DEF-f_ring.02.R": {"rot": Quaternion(-0.108973, -0.005706, 0.013361, 0.993939), "pos": Vector3(0.003644, -0.010362, -0.044948), "scale": Vector3(0.993800, 0.890090, 1.104075)},
	"DEF-f_ring.03.L": {"rot": Quaternion(0.233469, 0.013561, 0.060884, 0.970361), "pos": Vector3(-0.003653, -0.003324, -0.017323), "scale": Vector3(1.048251, 1.126993, 0.802959)},
	"DEF-f_ring.03.R": {"rot": Quaternion(-0.032326, -0.011173, -0.068825, 0.997042), "pos": Vector3(0.002359, -0.004567, -0.017751), "scale": Vector3(1.056262, 0.915459, 1.027857)},
	"DEF-foot.L": {"rot": Quaternion(0.875426, -0.015061, 0.227339, -0.426286), "pos": Vector3(0.042479, 0.018940, -0.302836), "scale": Vector3(0.652630, 1.331799, 1.344140)},
	"DEF-foot.R": {"rot": Quaternion(0.861792, -0.107617, -0.293078, -0.399798), "pos": Vector3(-0.054170, 0.029090, -0.299578), "scale": Vector3(0.811121, 1.131284, 1.331299)},
	"DEF-forearm.L": {"rot": Quaternion(0.734320, 0.007548, -0.000267, 0.678762), "pos": Vector3(0.002656, 0.002573, -0.111897), "scale": Vector3(0.957014, 1.453081, 0.578440)},
	"DEF-forearm.L.001": {"rot": Quaternion(-0.004028, -0.009202, 0.203295, 0.979066), "pos": Vector3(-0.002584, 0.000229, -0.115728), "scale": Vector3(1.221804, 1.279345, 0.999557)},
	"DEF-forearm.R": {"rot": Quaternion(0.054307, -0.004593, 0.010657, 0.998457), "pos": Vector3(-0.000467, 0.000123, -0.111987), "scale": Vector3(1.030915, 1.030124, 0.758495)},
	"DEF-forearm.R.001": {"rot": Quaternion(0.001696, -0.000762, 0.104156, 0.994559), "pos": Vector3(-0.000339, -0.000961, -0.115800), "scale": Vector3(1.261322, 1.238500, 0.999966)},
	"DEF-forehead.L": {"rot": Quaternion(0.706871, 0.704831, 0.028031, 0.052554), "pos": Vector3(0.019246, 0.119009, -0.083993), "scale": Vector3(1.097942, 1.056156, 0.862940)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.771878, 0.620410, 0.027538, 0.136151), "pos": Vector3(0.044470, 0.110287, -0.085177), "scale": Vector3(1.117968, 1.077377, 0.831772)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.937325, 0.343925, 0.056012, 0.000971), "pos": Vector3(0.073959, 0.077383, -0.081574), "scale": Vector3(1.079870, 1.097746, 0.843983)},
	"DEF-forehead.R": {"rot": Quaternion(0.706871, -0.704831, -0.028031, 0.052555), "pos": Vector3(-0.019226, 0.119003, -0.083997), "scale": Vector3(1.097940, 1.056103, 0.862980)},
	"DEF-forehead.R.001": {"rot": Quaternion(0.771877, -0.620410, -0.027538, 0.136153), "pos": Vector3(-0.044453, 0.110273, -0.085187), "scale": Vector3(1.117832, 1.077387, 0.831865)},
	"DEF-forehead.R.002": {"rot": Quaternion(0.937323, -0.343930, -0.056011, 0.000968), "pos": Vector3(-0.073951, 0.077359, -0.081590), "scale": Vector3(1.079496, 1.098067, 0.844017)},
	"DEF-hand.L": {"rot": Quaternion(-0.177961, -0.235266, 0.194765, 0.935439), "pos": Vector3(-0.003417, 0.002019, -0.115704), "scale": Vector3(1.054987, 1.145835, 1.600190)},
	"DEF-hand.R": {"rot": Quaternion(0.526855, -0.635882, 0.086672, 0.557284), "pos": Vector3(-0.000592, -0.001002, -0.115801), "scale": Vector3(1.531488, 1.126268, 1.068344)},
	"DEF-jaw": {"rot": Quaternion(-0.417981, -0.000001, -0.000001, 0.908456), "pos": Vector3(0.000013, 0.029174, -0.079759), "scale": Vector3(0.966002, 1.056626, 0.978838)},
	"DEF-jaw.L": {"rot": Quaternion(0.283112, 0.162845, 0.045851, 0.944048), "pos": Vector3(0.074078, -0.000005, -0.000014), "scale": Vector3(0.989207, 0.994483, 1.017374)},
	"DEF-jaw.L.001": {"rot": Quaternion(-0.300410, 0.160171, -0.000860, 0.940265), "pos": Vector3(0.001128, 0.000379, -0.039483), "scale": Vector3(1.006814, 1.006608, 0.987672)},
	"DEF-jaw.R": {"rot": Quaternion(0.283114, -0.162848, -0.045850, 0.944047), "pos": Vector3(-0.074078, 0.000006, 0.000014), "scale": Vector3(0.989054, 0.994487, 1.017508)},
	"DEF-jaw.R.001": {"rot": Quaternion(-0.300412, -0.160175, 0.000861, 0.940264), "pos": Vector3(-0.001121, 0.000376, -0.039483), "scale": Vector3(1.006666, 1.006486, 0.987945)},
	"DEF-jaw_master": {"rot": Quaternion(-0.000001, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.L": {"rot": Quaternion(0.232518, 0.640253, 0.550818, 0.482297), "pos": Vector3(0.019718, -0.005033, -0.039365), "scale": Vector3(1.036026, 0.953333, 1.010397)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.107684, -0.129395, 0.016432, 0.985592), "pos": Vector3(-0.000001, 0.000381, -0.010111), "scale": Vector3(1.005080, 0.992702, 1.001709)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.244583, -0.152600, 0.025246, 0.957212), "pos": Vector3(-0.000143, 0.000303, -0.013369), "scale": Vector3(1.012990, 0.994450, 0.992720)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.022053, -0.329567, 0.013979, 0.943771), "pos": Vector3(-0.000478, -0.000044, -0.015411), "scale": Vector3(1.041775, 0.999175, 0.959873)},
	"DEF-lid.B.R": {"rot": Quaternion(-0.232525, 0.640248, 0.550812, -0.482307), "pos": Vector3(-0.019731, -0.005039, -0.039371), "scale": Vector3(1.036056, 0.953511, 1.010203)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.107684, 0.129381, -0.016444, 0.985593), "pos": Vector3(0.000002, 0.000383, -0.010111), "scale": Vector3(1.005092, 0.992579, 1.001807)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.244594, 0.152608, -0.025244, 0.957208), "pos": Vector3(0.000141, 0.000307, -0.013369), "scale": Vector3(1.012963, 0.994184, 0.992996)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.022043, 0.329547, -0.013975, 0.943778), "pos": Vector3(0.000479, -0.000043, -0.015410), "scale": Vector3(1.041744, 0.999159, 0.959920)},
	"DEF-lid.T.L": {"rot": Quaternion(0.582407, 0.011420, -0.399647, 0.707781), "pos": Vector3(-0.023667, 0.000919, -0.032361), "scale": Vector3(0.984495, 0.992934, 1.023103)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.142992, -0.359892, -0.034513, 0.921325), "pos": Vector3(0.000225, -0.000229, -0.011895), "scale": Vector3(0.984826, 1.018742, 0.995233)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.169877, -0.199264, -0.034448, 0.964494), "pos": Vector3(0.000002, 0.000166, -0.017630), "scale": Vector3(0.989673, 0.992105, 1.018104)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.245854, -0.316431, -0.000551, 0.916203), "pos": Vector3(-0.000095, 0.000101, -0.011808), "scale": Vector3(0.995087, 0.974137, 1.031003)},
	"DEF-lid.T.R": {"rot": Quaternion(0.582408, -0.011428, 0.399655, 0.707775), "pos": Vector3(0.023655, 0.000922, -0.032354), "scale": Vector3(0.984876, 0.992624, 1.023034)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.142992, 0.359884, 0.034495, 0.921329), "pos": Vector3(-0.000225, -0.000231, -0.011894), "scale": Vector3(0.984744, 1.018837, 0.995219)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.169876, 0.199274, 0.034452, 0.964492), "pos": Vector3(-0.000003, 0.000162, -0.017631), "scale": Vector3(0.989607, 0.992184, 1.018092)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.245857, 0.316435, 0.000551, 0.916200), "pos": Vector3(0.000094, 0.000100, -0.011807), "scale": Vector3(0.994989, 0.974186, 1.031055)},
	"DEF-lip.B.L": {"rot": Quaternion(0.751099, -0.292625, -0.530608, 0.262062), "pos": Vector3(0.000018, -0.034890, -0.086779), "scale": Vector3(1.006060, 1.082938, 0.917468)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.084899, 0.159871, -0.029703, 0.983032), "pos": Vector3(-0.000038, 0.000140, -0.011080), "scale": Vector3(1.013843, 1.004613, 0.982287)},
	"DEF-lip.B.R": {"rot": Quaternion(0.751099, 0.292627, 0.530605, 0.262064), "pos": Vector3(0.000018, -0.034890, -0.086779), "scale": Vector3(1.005872, 1.082881, 0.917700)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.084905, -0.159861, 0.029709, 0.983033), "pos": Vector3(0.000041, 0.000141, -0.011080), "scale": Vector3(1.013652, 1.004606, 0.982447)},
	"DEF-lip.T.L": {"rot": Quaternion(0.703139, -0.236991, -0.504385, 0.441618), "pos": Vector3(0.000018, -0.044888, -0.080423), "scale": Vector3(1.007149, 1.082575, 0.916957)},
	"DEF-lip.T.L.001": {"rot": Quaternion(0.001679, 0.194911, 0.081495, 0.977428), "pos": Vector3(-0.000072, -0.000144, -0.011877), "scale": Vector3(1.015553, 1.004822, 0.980941)},
	"DEF-lip.T.R": {"rot": Quaternion(0.703140, 0.236995, 0.504382, 0.441618), "pos": Vector3(0.000018, -0.044888, -0.080423), "scale": Vector3(1.006934, 1.082638, 0.917095)},
	"DEF-lip.T.R.001": {"rot": Quaternion(0.001673, -0.194900, -0.081487, 0.977431), "pos": Vector3(0.000075, -0.000142, -0.011877), "scale": Vector3(1.015408, 1.004766, 0.981114)},
	"DEF-nose": {"rot": Quaternion(0.980593, 0.000001, -0.000002, 0.196056), "pos": Vector3(0.000016, 0.114325, -0.026945), "scale": Vector3(0.956807, 1.035530, 1.008725)},
	"DEF-nose.001": {"rot": Quaternion(-0.143967, -0.000007, 0.000004, 0.989583), "pos": Vector3(0.000003, 0.000766, -0.015699), "scale": Vector3(0.999200, 1.023311, 0.975432)},
	"DEF-nose.002": {"rot": Quaternion(0.000002, 0.869486, 0.493957, -0.000001), "pos": Vector3(-0.000002, 0.011721, -0.019815), "scale": Vector3(0.964863, 0.959212, 1.074747)},
	"DEF-nose.003": {"rot": Quaternion(0.258197, -0.000002, -0.000000, 0.966092), "pos": Vector3(-0.000000, 0.000138, -0.011154), "scale": Vector3(0.997257, 0.987106, 1.015688)},
	"DEF-nose.004": {"rot": Quaternion(0.997597, 0.000001, -0.000000, 0.069290), "pos": Vector3(0.000022, 0.118241, 0.019462), "scale": Vector3(1.101838, 1.160337, 0.782858)},
	"DEF-nose.L": {"rot": Quaternion(-0.005331, 0.004598, 0.177074, 0.984172), "pos": Vector3(0.001456, -0.001432, -0.028581), "scale": Vector3(1.042100, 1.078725, 0.888959)},
	"DEF-nose.L.001": {"rot": Quaternion(0.202833, -0.278118, 0.095114, 0.934057), "pos": Vector3(-0.011678, -0.000606, -0.000002), "scale": Vector3(0.970061, 0.989980, 1.042006)},
	"DEF-nose.R": {"rot": Quaternion(-0.005307, -0.004572, -0.177080, 0.984172), "pos": Vector3(-0.001462, -0.001424, -0.028582), "scale": Vector3(1.042046, 1.078789, 0.888947)},
	"DEF-nose.R.001": {"rot": Quaternion(0.202838, 0.278120, -0.095116, 0.934055), "pos": Vector3(0.011678, -0.000603, 0.000001), "scale": Vector3(0.969753, 0.990150, 1.042133)},
	"DEF-palm.01.L": {"rot": Quaternion(-0.021224, 0.027612, -0.002459, 0.999390), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(0.988452, 0.990560, 1.032408)},
	"DEF-palm.01.R": {"rot": Quaternion(-0.002235, -0.006044, 0.014330, 0.999877), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(0.992740, 1.006785, 1.002784)},
	"DEF-palm.02.L": {"rot": Quaternion(-0.002666, 0.009042, -0.003242, 0.999950), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(0.994412, 0.999645, 1.006914)},
	"DEF-palm.02.R": {"rot": Quaternion(0.009329, -0.001491, 0.017413, 0.999804), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(0.991502, 1.015469, 0.996616)},
	"DEF-palm.03.L": {"rot": Quaternion(0.001751, -0.007635, 0.003164, 0.999964), "pos": Vector3(-0.000000, 0.000000, 0.000000), "scale": Vector3(1.006030, 0.999740, 0.994931)},
	"DEF-palm.03.R": {"rot": Quaternion(0.008522, 0.002996, 0.004423, 0.999949), "pos": Vector3(0.000000, -0.000000, -0.000000), "scale": Vector3(0.998239, 1.006321, 0.996407)},
	"DEF-palm.04.L": {"rot": Quaternion(0.012181, -0.008904, -0.001864, 0.999884), "pos": Vector3(-0.000000, 0.000000, 0.000000), "scale": Vector3(1.004340, 1.008283, 0.989654)},
	"DEF-palm.04.R": {"rot": Quaternion(0.013773, 0.001433, 0.018909, 0.999725), "pos": Vector3(-0.000000, 0.000000, 0.000000), "scale": Vector3(0.990657, 1.018662, 0.995675)},
	"DEF-pelvis.L": {"rot": Quaternion(-0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, -0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-pelvis.R": {"rot": Quaternion(-0.000000, -0.000000, -0.000000, 1.000000), "pos": Vector3(0.000000, -0.000000, -0.000000), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-shin.L": {"rot": Quaternion(0.905907, 0.240427, 0.102656, 0.333150), "pos": Vector3(-0.030991, -0.023484, -0.223501), "scale": Vector3(1.182481, 1.348812, 0.617314)},
	"DEF-shin.L.001": {"rot": Quaternion(-0.012549, 0.044094, -0.183295, 0.981988), "pos": Vector3(0.019754, 0.004019, -0.304171), "scale": Vector3(0.984960, 1.227563, 0.994120)},
	"DEF-shin.R": {"rot": Quaternion(0.864944, -0.354163, -0.175410, 0.309307), "pos": Vector3(0.025298, -0.032159, -0.222829), "scale": Vector3(1.265439, 1.279940, 0.618649)},
	"DEF-shin.R.001": {"rot": Quaternion(-0.019740, -0.063102, 0.228857, 0.971212), "pos": Vector3(-0.024604, 0.005626, -0.302260), "scale": Vector3(0.990082, 1.245393, 0.989138)},
	"DEF-shoulder.L": {"rot": Quaternion(-0.000000, -0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shoulder.R": {"rot": Quaternion(0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine": {"rot": Quaternion(-0.471860, 0.393428, -0.551506, 0.564272), "pos": Vector3(-0.069698, -0.012345, 0.413393), "scale": Vector3(1.647039, 1.051924, 1.051925)},
	"DEF-spine.001": {"rot": Quaternion(-0.292998, -0.004667, 0.001226, 0.956101), "pos": Vector3(-0.000000, -0.000000, -0.151457), "scale": Vector3(0.381483, 0.396034, 1.309360)},
	"DEF-spine.002": {"rot": Quaternion(-0.276143, 0.010547, 0.002807, 0.961055), "pos": Vector3(-0.001319, -0.000001, -0.094840), "scale": Vector3(0.603352, 0.684278, 1.367586)},
	"DEF-spine.003": {"rot": Quaternion(-0.175953, -0.000112, -0.001453, 0.984397), "pos": Vector3(-0.003731, -0.092817, -0.103142), "scale": Vector3(3.030709, 3.006869, 1.381683)},
	"DEF-spine.004": {"rot": Quaternion(0.328153, -0.000010, 0.003695, 0.944617), "pos": Vector3(-0.000235, -0.025909, -0.092730), "scale": Vector3(1.020612, 1.860626, 0.308341)},
	"DEF-spine.005": {"rot": Quaternion(0.254008, -0.011528, 0.001256, 0.967133), "pos": Vector3(-0.000399, -0.004449, -0.075453), "scale": Vector3(0.918984, 1.976084, 0.956657)},
	"DEF-spine.006": {"rot": Quaternion(0.145451, 0.001535, -0.000732, 0.989364), "pos": Vector3(-0.002407, -0.023865, -0.070895), "scale": Vector3(1.559764, 1.985810, 1.921088)},
	"DEF-teeth.B": {"rot": Quaternion(0.000164, -0.000002, 0.000001, 1.000000), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000003, 0.999997)},
	"DEF-teeth.T": {"rot": Quaternion(0.000002, -0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-temple.L": {"rot": Quaternion(0.994026, 0.008570, 0.093685, -0.055327), "pos": Vector3(0.081506, 0.044717, -0.050768), "scale": Vector3(0.983584, 1.005015, 1.011261)},
	"DEF-temple.R": {"rot": Quaternion(0.994026, -0.008571, -0.093686, -0.055328), "pos": Vector3(-0.081503, 0.044692, -0.050786), "scale": Vector3(0.983500, 1.005033, 1.011319)},
	"DEF-thigh.L": {"rot": Quaternion(0.308652, -0.150708, -0.537657, 0.770030), "pos": Vector3(0.097519, 0.075834, -0.078657), "scale": Vector3(0.925686, 0.791686, 0.868890)},
	"DEF-thigh.L.001": {"rot": Quaternion(-0.010475, -0.004772, 0.186347, 0.982416), "pos": Vector3(-0.017337, -0.043596, -0.223577), "scale": Vector3(1.075206, 1.243953, 1.002714)},
	"DEF-thigh.R": {"rot": Quaternion(0.342696, 0.121117, 0.668034, 0.649323), "pos": Vector3(-0.084735, 0.017520, -0.068259), "scale": Vector3(0.961476, 0.763141, 0.855420)},
	"DEF-thigh.R.001": {"rot": Quaternion(-0.012246, -0.001111, -0.271179, 0.962450), "pos": Vector3(0.003672, -0.052900, -0.222849), "scale": Vector3(1.137893, 1.183748, 1.005453)},
	"DEF-thumb.01.L": {"rot": Quaternion(-0.093202, 0.166101, -0.714125, 0.673610), "pos": Vector3(0.001762, 0.010767, 0.003946), "scale": Vector3(1.080542, 0.824615, 1.084343)},
	"DEF-thumb.01.R": {"rot": Quaternion(-0.071857, -0.170634, 0.713486, 0.675765), "pos": Vector3(-0.003025, 0.010497, 0.004126), "scale": Vector3(1.105274, 0.914758, 0.994437)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.013724, -0.025147, -0.010915, 0.999530), "pos": Vector3(0.017508, -0.016186, -0.061425), "scale": Vector3(0.973416, 1.022021, 1.009511)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.039448, 0.011544, 0.026212, 0.998811), "pos": Vector3(-0.016303, -0.004004, -0.062345), "scale": Vector3(0.991939, 1.001163, 1.009818)},
	"DEF-thumb.03.L": {"rot": Quaternion(-0.089362, -0.019460, 0.013850, 0.995713), "pos": Vector3(0.006680, -0.004344, -0.022239), "scale": Vector3(0.972027, 0.925990, 1.093789)},
	"DEF-thumb.03.R": {"rot": Quaternion(-0.097789, 0.018069, -0.015167, 0.994928), "pos": Vector3(-0.006442, -0.001213, -0.022670), "scale": Vector3(0.964779, 0.977320, 1.055011)},
	"DEF-toe.L": {"rot": Quaternion(-0.022911, 0.434523, 0.895734, -0.091238), "pos": Vector3(0.025550, -0.045176, -0.105333), "scale": Vector3(0.994920, 0.538612, 1.362960)},
	"DEF-toe.R": {"rot": Quaternion(0.033543, 0.176750, 0.982823, 0.041144), "pos": Vector3(-0.042428, -0.048715, -0.104264), "scale": Vector3(0.967478, 0.709761, 1.287905)},
	"DEF-tongue": {"rot": Quaternion(0.925397, 0.000000, 0.000001, 0.379000), "pos": Vector3(0.000016, -0.024740, -0.076002), "scale": Vector3(0.999999, 1.021014, 0.978610)},
	"DEF-tongue.001": {"rot": Quaternion(-0.179436, -0.000002, -0.000000, 0.983770), "pos": Vector3(-0.000003, 0.000081, -0.014197), "scale": Vector3(1.000002, 1.000244, 0.999758)},
	"DEF-tongue.002": {"rot": Quaternion(-0.355373, -0.000001, 0.000000, 0.934725), "pos": Vector3(-0.000003, -0.000114, -0.018854), "scale": Vector3(0.999998, 1.000755, 0.999698)},
	"DEF-upper_arm.L": {"rot": Quaternion(0.079571, -0.496496, -0.494858, 0.708714), "pos": Vector3(-0.000841, -0.030627, -0.102894), "scale": Vector3(0.949828, 0.952129, 0.769063)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(-0.002969, 0.003035, -0.000968, 0.999991), "pos": Vector3(0.002548, 0.002450, -0.111902), "scale": Vector3(1.213189, 1.212849, 0.999736)},
	"DEF-upper_arm.R": {"rot": Quaternion(-0.235550, 0.644608, 0.409359, 0.601184), "pos": Vector3(0.000843, -0.030628, -0.102894), "scale": Vector3(0.816497, 0.885282, 0.957925)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(0.000055, 0.000405, 0.009872, 0.999951), "pos": Vector3(-0.000662, 0.000149, -0.111985), "scale": Vector3(1.213876, 1.211677, 1.000003)},
	"MCH-eye.L": {"rot": Quaternion(0.002277, 0.022605, -0.000051, 0.999742), "pos": Vector3(-0.000136, -0.001913, 0.036325), "scale": Vector3(1.000165, 0.999500, 1.000300)},
	"MCH-eye.R": {"rot": Quaternion(0.002276, -0.022589, 0.000041, 0.999742), "pos": Vector3(0.000149, -0.001912, 0.036327), "scale": Vector3(1.000192, 0.999500, 1.000270)},
	"MCH-jaw_master_bottom": {"rot": Quaternion(0.958291, -0.000000, -0.000002, 0.285794), "pos": Vector3(0.000005, 0.037766, -0.008517), "scale": Vector3(1.000000, 1.047166, 0.950497)},
	"MCH-jaw_master_top": {"rot": Quaternion(0.958291, -0.000000, -0.000002, 0.285795), "pos": Vector3(0.000005, 0.037766, -0.008517), "scale": Vector3(1.000000, 1.047166, 0.950496)},
	"MCH-spine": {"rot": Quaternion(-0.745447, 0.001253, -0.001578, 0.666562), "pos": Vector3(-0.001034, -0.003022, 0.095983), "scale": Vector3(1.304283, 1.061078, 1.061081)},
	"MCH-spine.001": {"rot": Quaternion(0.062472, 0.002046, 0.000008, 0.998045), "pos": Vector3(-0.001034, 0.150714, 0.066602), "scale": Vector3(1.304288, 1.061076, 1.061076)},
	"MCH-spine.002": {"rot": Quaternion(0.030403, 0.002038, 0.000139, 0.999536), "pos": Vector3(-0.000966, 0.170736, 0.069295), "scale": Vector3(1.096604, 1.047114, 1.047113)},
	"MCH-spine.003": {"rot": Quaternion(-0.617948, 0.001652, -0.001200, 0.786216), "pos": Vector3(-0.000966, 0.002963, -0.132527), "scale": Vector3(1.096602, 1.047113, 1.047115)},
	"MCH-thigh_tweak.L": {"rot": Quaternion(0.124742, -0.251402, -0.623388, 0.729811), "pos": Vector3(0.098646, 0.060118, -0.073085), "scale": Vector3(0.886045, 0.667460, 0.817905)},
	"MCH-thigh_tweak.R": {"rot": Quaternion(0.148292, 0.284554, 0.715210, 0.620897), "pos": Vector3(-0.084629, 0.022870, -0.068256), "scale": Vector3(0.879987, 0.692251, 0.803717)},
	"MCH-torso.parent": {"rot": Quaternion(0.029712, -0.659779, 0.009832, 0.750808), "pos": Vector3(-0.051381, 1.066000, 0.032982), "scale": Vector3(0.934307, 0.934307, 0.934307)},
	"ORG-breast.L": {"rot": Quaternion(-0.024188, 0.914025, -0.404927, 0.002727), "pos": Vector3(0.080572, -0.046911, -0.099347), "scale": Vector3(1.533574, 1.813129, 1.347360)},
	"ORG-breast.R": {"rot": Quaternion(0.024189, 0.914025, -0.404927, -0.002727), "pos": Vector3(-0.080574, -0.046913, -0.099346), "scale": Vector3(1.533570, 1.813132, 1.347360)},
	"ORG-ear.L": {"rot": Quaternion(0.013322, -0.073399, 0.098682, 0.992319), "pos": Vector3(0.074282, 0.030064, 0.007793), "scale": Vector3(0.997057, 0.998669, 1.004260)},
	"ORG-ear.R": {"rot": Quaternion(0.013323, 0.073398, -0.098682, 0.992319), "pos": Vector3(-0.074271, 0.030040, 0.007777), "scale": Vector3(0.996878, 0.998792, 1.004316)},
	"ORG-eye.L": {"rot": Quaternion(-0.000002, -0.000162, 0.000018, 1.000000), "pos": Vector3(-0.000136, -0.001913, 0.036325), "scale": Vector3(0.999999, 1.000000, 1.000001)},
	"ORG-eye.R": {"rot": Quaternion(-0.000002, 0.000177, -0.000029, 1.000000), "pos": Vector3(0.000149, -0.001912, 0.036327), "scale": Vector3(0.999999, 1.000000, 1.000001)},
	"ORG-face": {"rot": Quaternion(-0.015048, 0.000013, 0.000003, 0.999887), "pos": Vector3(-0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.004121, 0.996253)},
	"ORG-jaw_master": {"rot": Quaternion(-0.001022, 0.000005, 0.000002, 0.999999), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000047, 0.999961)},
	"ORG-nose_master": {"rot": Quaternion(0.000000, 0.707171, -0.707043, -0.000000), "pos": Vector3(0.000021, 0.112501, 0.016128), "scale": Vector3(1.000000, 1.000042, 0.999959)},
	"ORG-palm.01.L": {"rot": Quaternion(0.003482, 0.115384, -0.728695, 0.675039), "pos": Vector3(-0.009448, 0.016165, -0.018710), "scale": Vector3(0.893835, 0.960083, 1.157909)},
	"ORG-palm.01.R": {"rot": Quaternion(0.036195, -0.045869, 0.754917, 0.653212), "pos": Vector3(0.005912, 0.012594, -0.019012), "scale": Vector3(0.909944, 1.043178, 1.060094)},
	"ORG-palm.02.L": {"rot": Quaternion(-0.011868, 0.047390, -0.734063, 0.677322), "pos": Vector3(-0.010953, 0.007717, -0.019571), "scale": Vector3(0.964027, 1.020130, 1.046363)},
	"ORG-palm.02.R": {"rot": Quaternion(0.014510, 0.029636, 0.758571, 0.650754), "pos": Vector3(0.006822, 0.004007, -0.020712), "scale": Vector3(0.940224, 1.092067, 0.982647)},
	"ORG-palm.03.L": {"rot": Quaternion(-0.027297, 0.012446, -0.701921, 0.711622), "pos": Vector3(-0.009618, -0.001588, -0.017539), "scale": Vector3(1.048691, 1.001070, 0.982249)},
	"ORG-palm.03.R": {"rot": Quaternion(-0.009623, 0.071793, 0.729989, 0.679609), "pos": Vector3(0.005496, -0.005172, -0.019162), "scale": Vector3(1.016950, 1.054657, 0.946943)},
	"ORG-palm.04.L": {"rot": Quaternion(-0.041929, -0.010955, -0.737295, 0.674180), "pos": Vector3(-0.006903, -0.011260, -0.014151), "scale": Vector3(1.030122, 1.056302, 0.943830)},
	"ORG-palm.04.R": {"rot": Quaternion(-0.020824, 0.095839, 0.760226, 0.642213), "pos": Vector3(0.003072, -0.014605, -0.016079), "scale": Vector3(0.964357, 1.119871, 0.927154)},
	"ORG-pelvis.L": {"rot": Quaternion(-0.126373, -0.250025, 0.928049, 0.245444), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(0.999939, 0.999976, 1.000085)},
	"ORG-pelvis.R": {"rot": Quaternion(0.126373, -0.250025, 0.928049, -0.245444), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(1.000061, 1.000023, 0.999916)},
	"ORG-shoulder.L": {"rot": Quaternion(-0.424921, -0.565192, 0.424921, 0.565192), "pos": Vector3(0.027721, 0.001422, -0.113551), "scale": Vector3(0.999999, 0.999999, 0.999999)},
	"ORG-shoulder.R": {"rot": Quaternion(-0.424921, 0.565192, -0.424921, 0.565192), "pos": Vector3(-0.027722, 0.001420, -0.113551), "scale": Vector3(0.999999, 0.999999, 0.999999)},
	"ORG-spine": {"rot": Quaternion(-0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-spine.003": {"rot": Quaternion(-0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-spine.004": {"rot": Quaternion(0.206207, 0.000124, 0.002107, 0.978506), "pos": Vector3(0.000051, -0.001349, -0.103739), "scale": Vector3(1.043796, 1.144788, 0.825272)},
	"ORG-spine.005": {"rot": Quaternion(-0.032115, -0.000457, -0.000018, 0.999484), "pos": Vector3(0.000007, -0.000000, -0.080101), "scale": Vector3(0.917673, 0.919248, 0.924701)},
	"ORG-spine.006": {"rot": Quaternion(-0.050718, -0.000039, 0.002043, 0.998711), "pos": Vector3(-0.000019, 0.001760, -0.086362), "scale": Vector3(1.559535, 1.519174, 1.990981)},
	"ORG-teeth.B": {"rot": Quaternion(0.879948, 0.000001, 0.000000, 0.475070), "pos": Vector3(0.000018, -0.029658, -0.082756), "scale": Vector3(1.000000, 1.019239, 0.980383)},
	"ORG-teeth.T": {"rot": Quaternion(-0.707043, 0.000000, -0.000000, 0.707171), "pos": Vector3(0.000022, 0.111604, 0.022318), "scale": Vector3(1.000000, 1.000042, 0.999959)},
	"breast.L.002": {"rot": Quaternion(0.118815, 0.003584, -0.132828, 0.983985), "pos": Vector3(-0.000000, 0.000000, -0.059654), "scale": Vector3(1.000006, 0.999992, 1.000003)},
	"breast.L.004": {"rot": Quaternion(-0.097057, 0.202908, -0.011520, 0.974308), "pos": Vector3(-0.000001, -0.000000, -0.131120), "scale": Vector3(1.196726, 1.300369, 1.206119)},
	"breast.R.002": {"rot": Quaternion(0.118816, -0.003584, 0.132829, 0.983985), "pos": Vector3(0.000000, -0.000000, -0.059654), "scale": Vector3(0.999994, 1.000008, 0.999998)},
	"breast.R.004": {"rot": Quaternion(-0.097057, -0.202908, 0.011520, 0.974308), "pos": Vector3(-0.000001, 0.000000, -0.131120), "scale": Vector3(1.196734, 1.300368, 1.206113)},
	"eye_master.L": {"rot": Quaternion(0.021731, 0.706762, -0.706645, 0.025868), "pos": Vector3(0.031636, 0.095663, -0.026337), "scale": Vector3(0.521584, 0.573451, 0.573413)},
	"eye_master.R": {"rot": Quaternion(-0.021731, 0.706762, -0.706645, -0.025868), "pos": Vector3(-0.031610, 0.095653, -0.026344), "scale": Vector3(0.521567, 0.573468, 0.573414)},
	"jaw_master": {"rot": Quaternion(0.958291, -0.000000, -0.000002, 0.285794), "pos": Vector3(0.000005, 0.037766, -0.008517), "scale": Vector3(1.000000, 1.047166, 0.950497)},
	"spine_fk": {"rot": Quaternion(0.902277, 0.000001, 0.000013, 0.431156), "pos": Vector3(-0.000001, -0.016493, 0.000001), "scale": Vector3(1.036265, 0.999999, 1.000000)},
	"spine_fk.001": {"rot": Quaternion(0.785634, 0.000000, 0.000000, 0.618692), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 0.999999)},
	"spine_fk.002": {"rot": Quaternion(0.641567, 0.000000, -0.000000, 0.767067), "pos": Vector3(-0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"spine_fk.003": {"rot": Quaternion(0.579213, -0.000000, 0.000000, 0.815176), "pos": Vector3(0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"thigh_tweak.L": {"rot": Quaternion(-0.019255, -0.000361, 0.025218, 0.999496), "pos": Vector3(-0.018703, -0.001054, -0.002495), "scale": Vector3(1.127208, 1.128441, 1.008957)},
	"thigh_tweak.R": {"rot": Quaternion(-0.014763, -0.001753, 0.024906, 0.999579), "pos": Vector3(-0.005890, 0.000639, -0.001561), "scale": Vector3(1.124043, 1.133289, 1.006415)},
	"torso": {"rot": Quaternion(0.403266, -0.001791, 0.053606, 0.913510), "pos": Vector3(-0.006935, -0.678273, 0.176968), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"tweak_spine": {"rot": Quaternion(0.000000, 0.000002, 0.000001, 1.000000), "pos": Vector3(-0.000017, -0.000000, 0.151457), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"tweak_spine.003": {"rot": Quaternion(0.000000, -0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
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
