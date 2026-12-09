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
func apply_to_character(model: Node3D) -> void:
	if model == null:
		return
	model.position = Vector3.ZERO
	model.rotation = Vector3.ZERO
	model.scale = Vector3.ONE


## Frame de Blender correspondente a `seconds` dentro do foco.
## Postura base medida no Blender (media nos frames de foco, frames 220-260 (1 ciclo, 0,6 Hz)),
## relativa ao osso "root" (remove o posicionamento da personagem na cena),
## em espaco do esqueleto Godot (rot como Quaternion, pos como Vector3).
## O palco aplica antes do movimento; o movimento (sample/mandibula/quadril)
## soma POR CIMA desta postura (nao por cima da T-pose).
const BASE_POSE := {
	"DEF-ass.L": {"rot": Quaternion(0.516640, -0.465632, -0.422591, -0.581108), "pos": Vector3(0.170648, 0.431123, -0.104624)},
	"DEF-ass.R": {"rot": Quaternion(0.553355, -0.424743, 0.375463, 0.610262), "pos": Vector3(-0.150659, 0.412734, -0.083541)},
	"DEF-breast.L": {"rot": Quaternion(0.003441, 0.065197, -0.702867, 0.708318), "pos": Vector3(0.050973, 0.747140, -0.407163)},
	"DEF-breast.R": {"rot": Quaternion(0.039151, 0.031315, -0.705226, 0.707207), "pos": Vector3(-0.137903, 0.728936, -0.400230)},
	"DEF-brow.B.L": {"rot": Quaternion(0.205973, 0.582178, 0.733933, -0.282821), "pos": Vector3(0.061934, 0.753454, -0.709833)},
	"DEF-brow.B.L.001": {"rot": Quaternion(0.324745, 0.513055, 0.654032, -0.451173), "pos": Vector3(0.040921, 0.747629, -0.734914)},
	"DEF-brow.B.L.002": {"rot": Quaternion(0.416048, 0.382500, 0.534837, -0.628130), "pos": Vector3(0.010843, 0.738937, -0.747827)},
	"DEF-brow.B.L.003": {"rot": Quaternion(0.447226, 0.245316, 0.429959, -0.744946), "pos": Vector3(-0.007126, 0.732084, -0.745199)},
	"DEF-brow.B.L.004": {"rot": Quaternion(0.378169, -0.189379, 0.419738, -0.803084), "pos": Vector3(-0.023884, 0.722693, -0.733824)},
	"DEF-brow.B.R": {"rot": Quaternion(0.199727, 0.656266, -0.687218, 0.239073), "pos": Vector3(-0.173636, 0.732462, -0.699985)},
	"DEF-brow.B.R.001": {"rot": Quaternion(0.336187, 0.587347, -0.618756, 0.398927), "pos": Vector3(-0.154051, 0.730255, -0.726763)},
	"DEF-brow.B.R.002": {"rot": Quaternion(0.447702, 0.454154, -0.515506, 0.572329), "pos": Vector3(-0.124069, 0.726915, -0.742187)},
	"DEF-brow.B.R.003": {"rot": Quaternion(0.493444, 0.313154, -0.424610, 0.691487), "pos": Vector3(-0.105016, 0.723361, -0.741107)},
	"DEF-brow.B.R.004": {"rot": Quaternion(0.430306, -0.117953, -0.450189, 0.773469), "pos": Vector3(-0.085986, 0.717159, -0.731228)},
	"DEF-brow.T.L": {"rot": Quaternion(0.374996, 0.846827, -0.339702, -0.163909), "pos": Vector3(0.067908, 0.740424, -0.675033)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.368804, -0.864411, 0.174352, 0.293902), "pos": Vector3(0.066405, 0.789933, -0.719143)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.493565, -0.656684, 0.196208, 0.535409), "pos": Vector3(0.012788, 0.744939, -0.765812)},
	"DEF-brow.T.L.003": {"rot": Quaternion(0.712117, -0.403180, -0.035461, 0.573653), "pos": Vector3(-0.027548, 0.725269, -0.763082)},
	"DEF-brow.T.R": {"rot": Quaternion(0.401807, 0.819363, 0.397760, 0.094769), "pos": Vector3(-0.174338, 0.718837, -0.664906)},
	"DEF-brow.T.R.001": {"rot": Quaternion(0.333711, -0.856929, -0.265550, -0.289471), "pos": Vector3(-0.185243, 0.767509, -0.708623)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.435517, -0.658255, -0.274014, -0.549493), "pos": Vector3(-0.128513, 0.732347, -0.759905)},
	"DEF-brow.T.R.003": {"rot": Quaternion(0.659208, -0.428129, -0.029990, -0.617455), "pos": Vector3(-0.085246, 0.720127, -0.760670)},
	"DEF-cheek.B.L": {"rot": Quaternion(0.780353, 0.453330, -0.397892, 0.164993), "pos": Vector3(-0.010620, 0.627184, -0.649917)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.323326, 0.864122, -0.345601, -0.171208), "pos": Vector3(0.073310, 0.689840, -0.620327)},
	"DEF-cheek.B.R": {"rot": Quaternion(0.778410, 0.408981, 0.403947, -0.252268), "pos": Vector3(-0.075209, 0.621428, -0.647217)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.351279, 0.836354, 0.407306, 0.105907), "pos": Vector3(-0.166197, 0.668498, -0.610314)},
	"DEF-cheek.T.L": {"rot": Quaternion(0.677368, -0.509552, 0.454783, -0.273315), "pos": Vector3(0.067908, 0.740424, -0.675033)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.494330, -0.290895, 0.790969, 0.213039), "pos": Vector3(0.043915, 0.673815, -0.670268)},
	"DEF-cheek.T.R": {"rot": Quaternion(0.679563, -0.455397, -0.525883, 0.232926), "pos": Vector3(-0.174338, 0.718837, -0.664906)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.440296, -0.228060, -0.833457, -0.243880), "pos": Vector3(-0.138621, 0.657549, -0.662637)},
	"DEF-chin": {"rot": Quaternion(0.122081, -0.991307, -0.046661, 0.015127), "pos": Vector3(-0.037617, 0.593998, -0.585980)},
	"DEF-chin.001": {"rot": Quaternion(0.423550, 0.904544, 0.031481, -0.037616), "pos": Vector3(-0.038021, 0.588644, -0.607309)},
	"DEF-chin.L": {"rot": Quaternion(0.216139, -0.862790, 0.447199, 0.094287), "pos": Vector3(0.020563, 0.652440, -0.572154)},
	"DEF-chin.R": {"rot": Quaternion(0.188218, -0.822821, -0.530622, -0.077324), "pos": Vector3(-0.103895, 0.641349, -0.566951)},
	"DEF-ear.L": {"rot": Quaternion(0.373472, 0.923711, -0.085180, -0.004621), "pos": Vector3(0.078392, 0.762399, -0.593574)},
	"DEF-ear.L.001": {"rot": Quaternion(0.694586, 0.677042, -0.147709, 0.193254), "pos": Vector3(0.081121, 0.792599, -0.624981)},
	"DEF-ear.L.002": {"rot": Quaternion(0.891006, -0.037949, -0.176591, 0.416514), "pos": Vector3(0.094662, 0.818177, -0.623839)},
	"DEF-ear.L.003": {"rot": Quaternion(0.676473, -0.588397, -0.094087, 0.432805), "pos": Vector3(0.106009, 0.809576, -0.586400)},
	"DEF-ear.L.004": {"rot": Quaternion(0.322654, -0.896721, -0.040065, 0.300302), "pos": Vector3(0.092814, 0.779329, -0.576404)},
	"DEF-ear.R": {"rot": Quaternion(0.375515, 0.911913, 0.151438, -0.066862), "pos": Vector3(-0.181836, 0.739210, -0.582695)},
	"DEF-ear.R.001": {"rot": Quaternion(0.680192, 0.652667, 0.178386, -0.282034), "pos": Vector3(-0.192433, 0.768223, -0.613545)},
	"DEF-ear.R.002": {"rot": Quaternion(0.857033, -0.070688, 0.135496, -0.492075), "pos": Vector3(-0.210149, 0.791015, -0.611096)},
	"DEF-ear.R.003": {"rot": Quaternion(0.638671, -0.611834, 0.013380, -0.466453), "pos": Vector3(-0.216688, 0.780821, -0.572910)},
	"DEF-ear.R.004": {"rot": Quaternion(0.296088, -0.908392, -0.053124, -0.290404), "pos": Vector3(-0.197572, 0.753452, -0.564264)},
	"DEF-eye.L": {"rot": Quaternion(0.027497, 0.024861, -0.927761, 0.371330), "pos": Vector3(0.001574, 0.741098, -0.678060)},
	"DEF-eye.R": {"rot": Quaternion(0.032699, -0.073054, 0.924377, -0.372989), "pos": Vector3(-0.109644, 0.731187, -0.673410)},
	"DEF-eye_iris.L": {"rot": Quaternion(0.027497, 0.024861, -0.927761, 0.371330), "pos": Vector3(0.004027, 0.717481, -0.702804)},
	"DEF-eye_iris.R": {"rot": Quaternion(0.032699, -0.073054, 0.924377, -0.372989), "pos": Vector3(-0.109897, 0.707329, -0.698041)},
	"DEF-eye_master.L": {"rot": Quaternion(0.006474, 0.016294, -0.927275, 0.373969), "pos": Vector3(0.001574, 0.741098, -0.678060)},
	"DEF-eye_master.R": {"rot": Quaternion(0.011528, -0.081644, 0.924001, -0.373394), "pos": Vector3(-0.109644, 0.731187, -0.673410)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.578401, -0.554438, 0.545416, 0.246112), "pos": Vector3(0.023487, 0.525360, -0.659926)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.028053, 0.972977, 0.218408, -0.069474), "pos": Vector3(-0.180616, 0.314557, -0.466240)},
	"DEF-f_index.02.L": {"rot": Quaternion(0.644510, -0.490742, 0.505106, 0.297736), "pos": Vector3(-0.024158, 0.505735, -0.670951)},
	"DEF-f_index.02.R": {"rot": Quaternion(0.150090, 0.961081, 0.203511, -0.111265), "pos": Vector3(-0.188444, 0.315844, -0.518730)},
	"DEF-f_index.03.L": {"rot": Quaternion(0.733817, -0.331707, 0.422808, 0.415592), "pos": Vector3(-0.051681, 0.496071, -0.670707)},
	"DEF-f_index.03.R": {"rot": Quaternion(0.158611, 0.962307, 0.194194, -0.105334), "pos": Vector3(-0.196511, 0.322979, -0.546020)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.560809, -0.521090, 0.602833, 0.224834), "pos": Vector3(0.025065, 0.502171, -0.648969)},
	"DEF-f_middle.01.R": {"rot": Quaternion(0.056338, 0.960064, 0.272050, -0.033050), "pos": Vector3(-0.202347, 0.300913, -0.468321)},
	"DEF-f_middle.02.L": {"rot": Quaternion(0.633952, -0.465658, 0.539744, 0.299907), "pos": Vector3(-0.032072, 0.482536, -0.665861)},
	"DEF-f_middle.02.R": {"rot": Quaternion(0.156854, 0.954787, 0.237708, -0.085290), "pos": Vector3(-0.208295, 0.306614, -0.530982)},
	"DEF-f_middle.03.L": {"rot": Quaternion(0.723282, -0.297036, 0.478062, 0.400112), "pos": Vector3(-0.057436, 0.475529, -0.666283)},
	"DEF-f_middle.03.R": {"rot": Quaternion(0.176775, 0.945372, 0.261421, -0.081742), "pos": Vector3(-0.214582, 0.313472, -0.555775)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(0.546564, -0.523187, 0.609710, 0.236214), "pos": Vector3(0.035769, 0.471800, -0.628253)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(0.064111, 0.962263, 0.263905, -0.017160), "pos": Vector3(-0.232418, 0.278047, -0.461678)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(0.580184, -0.423556, 0.619101, 0.317335), "pos": Vector3(-0.006667, 0.458637, -0.641731)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(0.191926, 0.935945, 0.295193, -0.005726), "pos": Vector3(-0.235546, 0.283394, -0.508042)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(0.652901, -0.264534, 0.562544, 0.432766), "pos": Vector3(-0.027017, 0.456608, -0.644305)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(0.220716, 0.919812, 0.324334, 0.006204), "pos": Vector3(-0.238119, 0.290777, -0.527258)},
	"DEF-f_ring.01.L": {"rot": Quaternion(0.541780, -0.530419, 0.608385, 0.234516), "pos": Vector3(0.029917, 0.484669, -0.638482)},
	"DEF-f_ring.01.R": {"rot": Quaternion(0.070818, 0.963157, 0.258693, -0.019782), "pos": Vector3(-0.219475, 0.288970, -0.466005)},
	"DEF-f_ring.02.L": {"rot": Quaternion(0.597291, -0.459894, 0.579953, 0.308861), "pos": Vector3(-0.027379, 0.466438, -0.657550)},
	"DEF-f_ring.02.R": {"rot": Quaternion(0.188919, 0.947084, 0.255642, -0.044603), "pos": Vector3(-0.224226, 0.296988, -0.528867)},
	"DEF-f_ring.03.L": {"rot": Quaternion(0.691275, -0.273373, 0.535272, 0.401111), "pos": Vector3(-0.051700, 0.461687, -0.659922)},
	"DEF-f_ring.03.R": {"rot": Quaternion(0.207886, 0.925705, 0.314273, -0.032958), "pos": Vector3(-0.228763, 0.305384, -0.552037)},
	"DEF-foot.L": {"rot": Quaternion(0.361929, -0.931832, -0.025805, -0.005520), "pos": Vector3(0.341630, 0.142955, -0.088408)},
	"DEF-foot.R": {"rot": Quaternion(0.293303, -0.956002, 0.000935, 0.005671), "pos": Vector3(-0.231814, 0.129583, -0.064793)},
	"DEF-forearm.L": {"rot": Quaternion(0.351096, -0.311887, 0.881419, 0.050587), "pos": Vector3(0.218351, 0.571103, -0.481398)},
	"DEF-forearm.L.001": {"rot": Quaternion(0.354933, -0.135733, 0.924812, -0.017970), "pos": Vector3(0.162401, 0.560044, -0.545239)},
	"DEF-forearm.R": {"rot": Quaternion(0.128207, -0.080852, -0.674625, 0.722431), "pos": Vector3(-0.184484, 0.459566, -0.386928)},
	"DEF-forearm.R.001": {"rot": Quaternion(0.200263, -0.150512, -0.662579, 0.705854), "pos": Vector3(-0.179383, 0.369702, -0.379686)},
	"DEF-forehead.L": {"rot": Quaternion(0.653383, -0.299546, -0.277148, 0.637614), "pos": Vector3(-0.026688, 0.757185, -0.791661)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.677535, -0.404990, -0.250047, 0.560719), "pos": Vector3(0.016767, 0.773448, -0.784619)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.874712, -0.356016, -0.116929, 0.307343), "pos": Vector3(0.066919, 0.814506, -0.744583)},
	"DEF-forehead.R": {"rot": Quaternion(0.605077, -0.349107, 0.222171, -0.680181), "pos": Vector3(-0.094081, 0.751180, -0.788844)},
	"DEF-forehead.R.001": {"rot": Quaternion(0.634822, -0.448454, 0.184835, -0.601437), "pos": Vector3(-0.139004, 0.759568, -0.778107)},
	"DEF-forehead.R.002": {"rot": Quaternion(0.848044, -0.377407, 0.048547, -0.368820), "pos": Vector3(-0.192182, 0.791418, -0.733751)},
	"DEF-hand.L": {"rot": Quaternion(0.506457, -0.003060, 0.821011, -0.263502), "pos": Vector3(0.106451, 0.548985, -0.609079)},
	"DEF-hand.R": {"rot": Quaternion(0.146022, 0.501425, 0.852740, 0.009238), "pos": Vector3(-0.174283, 0.279837, -0.372444)},
	"DEF-jaw": {"rot": Quaternion(0.432162, -0.900461, -0.049049, -0.000560), "pos": Vector3(-0.040303, 0.641886, -0.547429)},
	"DEF-jaw.L": {"rot": Quaternion(0.912769, -0.389366, 0.118112, 0.035993), "pos": Vector3(0.075996, 0.773024, -0.620041)},
	"DEF-jaw.L.001": {"rot": Quaternion(0.721978, -0.634742, 0.268431, 0.061607), "pos": Vector3(0.060063, 0.727218, -0.576407)},
	"DEF-jaw.R": {"rot": Quaternion(0.900292, -0.378492, -0.189900, -0.100775), "pos": Vector3(-0.183536, 0.749898, -0.609191)},
	"DEF-jaw.R.001": {"rot": Quaternion(0.701923, -0.610396, -0.353393, -0.099166), "pos": Vector3(-0.156224, 0.707945, -0.567365)},
	"DEF-jaw_master": {"rot": Quaternion(0.768993, -0.637364, -0.044198, -0.021506), "pos": Vector3(-0.053770, 0.761461, -0.614616)},
	"DEF-lid.B.L": {"rot": Quaternion(0.799397, -0.261210, -0.538729, -0.050045), "pos": Vector3(-0.015233, 0.708734, -0.701153)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.745396, -0.174987, -0.624392, -0.154593), "pos": Vector3(-0.006854, 0.705306, -0.698487)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.657200, 0.022320, -0.669146, -0.346169), "pos": Vector3(0.005340, 0.704468, -0.696525)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.394110, 0.140479, -0.840839, -0.343412), "pos": Vector3(0.017631, 0.711463, -0.695059)},
	"DEF-lid.B.R": {"rot": Quaternion(0.822293, -0.305727, 0.479852, -0.010386), "pos": Vector3(-0.089322, 0.702132, -0.698056)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.781380, -0.223203, 0.574997, 0.094886), "pos": Vector3(-0.096715, 0.697299, -0.694730)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.712474, -0.022891, 0.640714, 0.285207), "pos": Vector3(-0.108366, 0.694336, -0.691771)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.457515, 0.079334, 0.832958, 0.300943), "pos": Vector3(-0.121539, 0.699062, -0.689241)},
	"DEF-lid.T.L": {"rot": Quaternion(0.143328, -0.391030, 0.867279, 0.272727), "pos": Vector3(0.024226, 0.719462, -0.700331)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.490379, -0.467962, 0.694834, 0.240303), "pos": Vector3(0.019106, 0.723457, -0.709298)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.682809, -0.439172, 0.515912, 0.273377), "pos": Vector3(0.004499, 0.721445, -0.715788)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.896807, -0.321135, 0.189203, 0.238354), "pos": Vector3(-0.005848, 0.717972, -0.714889)},
	"DEF-lid.T.R": {"rot": Quaternion(0.082527, -0.323407, -0.903767, -0.267961), "pos": Vector3(-0.129855, 0.705731, -0.693890)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.437919, -0.413942, -0.753348, -0.263333), "pos": Vector3(-0.126276, 0.710502, -0.703221)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.633889, -0.402552, -0.580695, -0.314530), "pos": Vector3(-0.112125, 0.711053, -0.710912)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.863490, -0.312649, -0.253935, -0.303568), "pos": Vector3(-0.101288, 0.709467, -0.710899)},
	"DEF-lip.B.L": {"rot": Quaternion(0.678201, 0.440670, -0.558746, 0.183457), "pos": Vector3(-0.041385, 0.606404, -0.650258)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.712573, 0.537233, -0.443705, 0.082141), "pos": Vector3(-0.024990, 0.613394, -0.650490)},
	"DEF-lip.B.R": {"rot": Quaternion(0.681767, 0.381330, 0.567129, -0.261048), "pos": Vector3(-0.041385, 0.606404, -0.650258)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.720211, 0.491842, 0.459794, -0.167265), "pos": Vector3(-0.058721, 0.610388, -0.649080)},
	"DEF-lip.T.L": {"rot": Quaternion(0.787503, 0.287656, -0.508276, 0.196846), "pos": Vector3(-0.042718, 0.613026, -0.668187)},
	"DEF-lip.T.L.001": {"rot": Quaternion(0.884683, 0.278316, -0.367042, 0.071813), "pos": Vector3(-0.025283, 0.617845, -0.662138)},
	"DEF-lip.T.R": {"rot": Quaternion(0.787265, 0.232980, 0.498788, -0.277747), "pos": Vector3(-0.042718, 0.613026, -0.668187)},
	"DEF-lip.T.R.001": {"rot": Quaternion(0.889237, 0.241406, 0.353383, -0.161560), "pos": Vector3(-0.060176, 0.614736, -0.660679)},
	"DEF-nose": {"rot": Quaternion(0.824248, -0.564100, -0.042208, -0.024991), "pos": Vector3(-0.051813, 0.689141, -0.723569)},
	"DEF-nose.001": {"rot": Quaternion(0.734676, -0.676643, -0.045360, -0.018669), "pos": Vector3(-0.049156, 0.663944, -0.713792)},
	"DEF-nose.002": {"rot": Quaternion(0.989976, -0.132446, -0.026430, -0.041322), "pos": Vector3(-0.045806, 0.627819, -0.710874)},
	"DEF-nose.003": {"rot": Quaternion(0.990681, 0.127064, -0.014893, -0.046736), "pos": Vector3(-0.044610, 0.622890, -0.692612)},
	"DEF-nose.004": {"rot": Quaternion(0.889832, -0.453644, -0.038652, -0.030202), "pos": Vector3(-0.044354, 0.626630, -0.678323)},
	"DEF-nose.L": {"rot": Quaternion(0.226474, -0.118434, 0.449632, -0.855870), "pos": Vector3(-0.024629, 0.677546, -0.702013)},
	"DEF-nose.L.001": {"rot": Quaternion(0.234019, 0.146916, 0.945091, -0.174510), "pos": Vector3(-0.024682, 0.638979, -0.675422)},
	"DEF-nose.R": {"rot": Quaternion(0.282792, -0.042510, -0.467360, 0.836538), "pos": Vector3(-0.074655, 0.673088, -0.699922)},
	"DEF-nose.R.001": {"rot": Quaternion(0.209280, 0.237371, -0.937179, 0.146806), "pos": Vector3(-0.065596, 0.635333, -0.673712)},
	"DEF-palm.01.L": {"rot": Quaternion(0.474271, -0.619058, 0.591254, 0.205553), "pos": Vector3(0.083939, 0.550017, -0.625599)},
	"DEF-palm.01.R": {"rot": Quaternion(0.161805, 0.965984, 0.194495, -0.053525), "pos": Vector3(-0.169081, 0.292932, -0.396605)},
	"DEF-palm.02.L": {"rot": Quaternion(0.542731, -0.609145, 0.544418, 0.194920), "pos": Vector3(0.086652, 0.535816, -0.623673)},
	"DEF-palm.02.R": {"rot": Quaternion(0.099232, 0.967901, 0.203502, -0.109126), "pos": Vector3(-0.183284, 0.289527, -0.397046)},
	"DEF-palm.03.L": {"rot": Quaternion(0.586219, -0.580876, 0.544792, 0.148767), "pos": Vector3(0.091041, 0.524526, -0.618330)},
	"DEF-palm.03.R": {"rot": Quaternion(0.078880, 0.952189, 0.256965, -0.145199), "pos": Vector3(-0.194789, 0.283401, -0.394597)},
	"DEF-palm.04.L": {"rot": Quaternion(0.597524, -0.607444, 0.494716, 0.170975), "pos": Vector3(0.096159, 0.514676, -0.611344)},
	"DEF-palm.04.R": {"rot": Quaternion(0.053894, 0.961445, 0.207824, -0.171838), "pos": Vector3(-0.204937, 0.275961, -0.390821)},
	"DEF-pelvis.L": {"rot": Quaternion(0.149067, 0.308404, -0.898850, 0.273377), "pos": Vector3(-0.005619, 0.481279, -0.018148)},
	"DEF-pelvis.R": {"rot": Quaternion(0.152950, 0.208629, 0.916318, -0.305683), "pos": Vector3(-0.005619, 0.481279, -0.018148)},
	"DEF-shin.L": {"rot": Quaternion(0.936571, -0.103808, 0.151957, -0.298274), "pos": Vector3(0.431263, 0.257608, -0.463811)},
	"DEF-shin.L.001": {"rot": Quaternion(0.974169, -0.128733, 0.131780, -0.130604), "pos": Vector3(0.386446, 0.200281, -0.276110)},
	"DEF-shin.R": {"rot": Quaternion(0.935563, -0.094925, -0.269771, 0.207207), "pos": Vector3(-0.428116, 0.251536, -0.417655)},
	"DEF-shin.R.001": {"rot": Quaternion(0.958097, -0.153464, -0.241683, -0.009432), "pos": Vector3(-0.329965, 0.190559, -0.241224)},
	"DEF-shoulder.L": {"rot": Quaternion(0.646118, 0.326821, -0.641066, 0.254470), "pos": Vector3(-0.011329, 0.726268, -0.456416)},
	"DEF-shoulder.R": {"rot": Quaternion(0.641066, 0.254470, 0.646118, -0.326821), "pos": Vector3(-0.076313, 0.720004, -0.454031)},
	"DEF-spine": {"rot": Quaternion(0.069416, -0.996270, -0.049309, 0.014040), "pos": Vector3(-0.005619, 0.481279, -0.018148)},
	"DEF-spine.001": {"rot": Quaternion(0.223975, 0.973411, 0.042343, -0.022671), "pos": Vector3(-0.008991, 0.458148, -0.182086)},
	"DEF-spine.002": {"rot": Quaternion(0.428567, 0.901908, 0.035099, -0.040750), "pos": Vector3(-0.017491, 0.517660, -0.302132)},
	"DEF-spine.003": {"rot": Quaternion(0.485995, 0.872467, 0.033250, -0.038795), "pos": Vector3(-0.031770, 0.622554, -0.389216)},
	"DEF-spine.004": {"rot": Quaternion(0.292165, 0.955035, 0.038751, -0.032348), "pos": Vector3(-0.042777, 0.715918, -0.447149)},
	"DEF-spine.005": {"rot": Quaternion(0.321097, 0.945720, 0.037630, -0.033085), "pos": Vector3(-0.048724, 0.755182, -0.505629)},
	"DEF-spine.006": {"rot": Quaternion(0.370272, 0.927628, 0.033614, -0.035724), "pos": Vector3(-0.054825, 0.797847, -0.561485)},
	"DEF-teeth.B": {"rot": Quaternion(0.926146, 0.373960, -0.002526, -0.048997), "pos": Vector3(-0.041852, 0.614996, -0.642987)},
	"DEF-teeth.T": {"rot": Quaternion(0.926146, 0.373959, -0.002526, -0.048997), "pos": Vector3(-0.044328, 0.631336, -0.667528)},
	"DEF-temple.L": {"rot": Quaternion(0.939183, -0.339894, 0.048071, 0.009866), "pos": Vector3(0.082875, 0.818046, -0.674024)},
	"DEF-temple.R": {"rot": Quaternion(0.931798, -0.334397, -0.116895, -0.079168), "pos": Vector3(-0.202677, 0.792600, -0.662086)},
	"DEF-thigh.L": {"rot": Quaternion(0.338190, -0.678741, -0.647265, -0.077374), "pos": Vector3(0.168420, 0.430884, -0.102915)},
	"DEF-thigh.L.001": {"rot": Quaternion(0.311232, -0.810382, -0.471528, -0.155167), "pos": Vector3(0.299841, 0.344246, -0.283363)},
	"DEF-thigh.R": {"rot": Quaternion(0.350806, -0.683968, 0.629821, 0.111575), "pos": Vector3(-0.148182, 0.412538, -0.082209)},
	"DEF-thigh.R.001": {"rot": Quaternion(0.313549, -0.816884, 0.442394, 0.196660), "pos": Vector3(-0.288149, 0.332037, -0.249932)},
	"DEF-thumb.01.L": {"rot": Quaternion(0.036015, -0.836134, 0.059725, 0.544074), "pos": Vector3(0.078158, 0.552854, -0.612347)},
	"DEF-thumb.01.R": {"rot": Quaternion(0.168521, 0.795072, -0.582628, 0.002454), "pos": Vector3(-0.163627, 0.279461, -0.399142)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.065689, -0.849182, 0.025826, 0.523363), "pos": Vector3(-0.002900, 0.553273, -0.648212)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.151265, 0.793969, -0.587071, -0.045610), "pos": Vector3(-0.145742, 0.303137, -0.483373)},
	"DEF-thumb.03.L": {"rot": Quaternion(-0.009465, -0.862397, 0.089076, 0.498244), "pos": Vector3(-0.031561, 0.550562, -0.662428)},
	"DEF-thumb.03.R": {"rot": Quaternion(0.242351, 0.783127, -0.572686, -0.002796), "pos": Vector3(-0.142339, 0.312640, -0.514110)},
	"DEF-toe.L": {"rot": Quaternion(0.007132, -0.005534, 0.997539, 0.069533), "pos": Vector3(0.345650, 0.049380, -0.190827)},
	"DEF-toe.R": {"rot": Quaternion(0.005251, 0.002021, 0.993919, -0.109966), "pos": Vector3(-0.233328, 0.055038, -0.174842)},
	"DEF-tongue": {"rot": Quaternion(0.881338, 0.469934, 0.002639, -0.048980), "pos": Vector3(-0.042739, 0.627883, -0.636585)},
	"DEF-tongue.001": {"rot": Quaternion(0.951290, 0.304370, -0.006182, -0.048660), "pos": Vector3(-0.043964, 0.647797, -0.623158)},
	"DEF-tongue.002": {"rot": Quaternion(0.997355, -0.053644, -0.023075, -0.043285), "pos": Vector3(-0.044542, 0.666304, -0.597149)},
	"DEF-upper_arm.L": {"rot": Quaternion(0.010553, -0.471504, 0.631589, -0.615360), "pos": Vector3(0.112155, 0.717145, -0.435832)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(0.011822, -0.472529, 0.630808, -0.615351), "pos": Vector3(0.165253, 0.644124, -0.458615)},
	"DEF-upper_arm.R": {"rot": Quaternion(0.114679, -0.071137, -0.643687, 0.753296), "pos": Vector3(-0.194029, 0.687635, -0.424594)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(0.120971, -0.076622, -0.642994, 0.752366), "pos": Vector3(-0.189257, 0.573600, -0.405761)},
}

## Postura base da pose: {osso: {"rot": Quaternion, "pos": Vector3}} em
## espaco do esqueleto. O palco converte para pose local (via matriz de
## mundo -> pose local, usando a hierarquia do Godot) e aplica com
## set_bone_pose_rotation/position.
func base_pose() -> Dictionary:
	return BASE_POSE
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
