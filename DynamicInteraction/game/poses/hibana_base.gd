extends RefCounted
## Menu V2 — pose `base` (referência).
##
## A Hibana na pose de referência do `hibana_base.blend`: em pé, de frente,
## no estado em que a lineart e o rig foram autorados. É a pose em que a
## lineart alinha com o corpo — a câmera fica reta à frente da personagem
## (o ângulo em que o desenho foi feito).
##
## A pose é estática (referência, sem movimento). O GLB já carrega a pose
## de viewport do frame 2 congelada na malha (bake `e800a7d`), então o
## estado de repouso importado É a pose de referência; não há keyframes
## para aplicar aqui.
##
## Dados medidos (não copiar de outra personagem):
## - Altura 1,595 m; perna 0,9362 m; 927 ossos; 173 DEF.
## - A malha olha para +Z (`front_sign = 1`); a frente da personagem é +Z.
## - Âncora oral: centróide de `skin.lips` medido no GLB pós-bake, em
##   espaço local de `DEF-spine.006`, em unidades de perna:
##   `Vector3(0., -.030, .138)` (commit `672e446`). A âncora antiga
##   `(0., .044, .098)` errava 69 mm para cima e 38 mm para trás.
## - A peça é o pênis novo do `hibana_blow` (`penis.001`, 860 v / 866 f),
##   exportado pelo agente 2 como `penis_hibana.glb`.

const ID := "base"
const DISPLAY_NAME := "Base / Referência"
const SOURCE_BLEND := "blender-models/hibana_base.blend"

## Perfil e modelo da personagem (totalmente Hibana — sem escolha).
const PROFILE_PATH := "res://rig/hibana.tres"
const MODEL_PATH := "res://assets/hibana.glb"
const SKELETON_PATH := "ArmatureHibana/Skeleton3D"

## Peça global nova (agente 2) e lineart (agente 3).
const PIECE_PATH := "res://assets/penis_hibana.glb"
const LINEART_PATH := "res://assets/hibana_lineart.glb"

## Medidas da personagem (metros, GLB pós-bake).
const HEIGHT_M := 1.595
const LEG_LENGTH_M := 0.9362
const BONE_COUNT := 927
const DEF_BONE_COUNT := 173

## Âncora oral medida (unidades de perna, local de DEF-spine.006).
const ORAL_ANCHOR := Vector3(0., -.030, .138)

## Enquadramento de referência: câmera reta à frente (+Z), na altura do
## meio do corpo, longe o bastante para o corpo inteiro (1,595 m) entrar
## no quadro. É o ângulo em que a lineart alinha com a personagem.
const CAMERA_EYE := Vector3(0., 1.0, 2.4)
const CAMERA_LOOK := Vector3(0., 1.0, 0.)

## A peça, na pose de referência, repousa na âncora oral (apontada para a
## boca), sem inserção. É o estado de repouso do POV; o engajamento
## pertence às poses de ação (oral, traseira), não à referência.
const PIECE_REST_ANCHOR := ORAL_ANCHOR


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


## A pose de referência não tem movimento: o repouso do GLB já é a pose.
func has_motion() -> bool:
	return false


## A lineart alinha nesta pose; ela deve ser mostrada.
func lineart_visible() -> bool:
	return true


func camera_eye() -> Vector3:
	return CAMERA_EYE


func camera_look() -> Vector3:
	return CAMERA_LOOK


func oral_anchor() -> Vector3:
	return ORAL_ANCHOR


func piece_rest_anchor() -> Vector3:
	return PIECE_REST_ANCHOR


## Coloca a personagem na pose de referência: na origem, de frente para
## +Z (a frente da malha), sem rotação. O repouso importado do GLB já é
## a pose do `hibana_base.blend`, então não há ossos para reposicionar.
func apply_to_character(model: Node3D) -> void:
	if model == null:
		return
	model.position = Vector3.ZERO
	model.rotation = Vector3.ZERO
	model.scale = Vector3.ONE


## Postura base ABSOLUTA (metodo bind): locais absolutos do Blender
## (frame da pose) sobre a malha de bind do GLB novo; 228 ossos
## (177 DEF + 4 breast + ORG/MCH ancestrais da cadeia Blender; ass: +root).
const BASE_POSE := {
	"DEF-ass.L": {"rot": Quaternion(0.619399, 0.029393, 0.022184, 0.784212), "pos": Vector3(-0.000145, 0.001148, -0.002606), "scale": Vector3(0.999920, 1.000009, 1.000072)},
	"DEF-ass.R": {"rot": Quaternion(0.619399, -0.029392, -0.022184, 0.784212), "pos": Vector3(0.000145, 0.001148, -0.002607), "scale": Vector3(0.999919, 1.000009, 1.000073)},
	"DEF-breast.L": {"rot": Quaternion(-0.131589, 0.003740, -0.002091, 0.991295), "pos": Vector3(0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-breast.R": {"rot": Quaternion(-0.131589, -0.003740, 0.002091, 0.991295), "pos": Vector3(0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 0.999999)},
	"DEF-brow.B.L": {"rot": Quaternion(0.055720, 0.518977, -0.552337, 0.649986), "pos": Vector3(0.067228, 0.084467, -0.039214), "scale": Vector3(0.929369, 0.941960, 1.144857)},
	"DEF-brow.B.L.001": {"rot": Quaternion(-0.229597, 0.013154, -0.003361, 0.973191), "pos": Vector3(0.000297, 0.000839, -0.017327), "scale": Vector3(1.013590, 1.009932, 0.978340)},
	"DEF-brow.B.L.002": {"rot": Quaternion(-0.255971, 0.051491, -0.007969, 0.965279), "pos": Vector3(0.000003, -0.000863, -0.018118), "scale": Vector3(1.019693, 0.949985, 1.042915)},
	"DEF-brow.B.L.003": {"rot": Quaternion(-0.198083, 0.070374, -0.004090, 0.977647), "pos": Vector3(-0.000180, -0.001032, -0.010813), "scale": Vector3(0.985812, 0.920817, 1.102053)},
	"DEF-brow.B.L.004": {"rot": Quaternion(-0.432625, 0.896692, -0.092184, 0.016737), "pos": Vector3(0.017714, 0.105672, -0.041435), "scale": Vector3(0.928166, 0.926812, 1.164534)},
	"DEF-brow.B.R": {"rot": Quaternion(0.055728, -0.518967, 0.552339, 0.649992), "pos": Vector3(-0.067249, 0.084471, -0.039243), "scale": Vector3(0.929289, 0.942317, 1.144527)},
	"DEF-brow.B.R.001": {"rot": Quaternion(-0.229608, -0.013184, 0.003367, 0.973188), "pos": Vector3(-0.000293, 0.000839, -0.017327), "scale": Vector3(1.013579, 1.009952, 0.978327)},
	"DEF-brow.B.R.002": {"rot": Quaternion(-0.255975, -0.051484, 0.007974, 0.965278), "pos": Vector3(0.000002, -0.000862, -0.018118), "scale": Vector3(1.019634, 0.949992, 1.042973)},
	"DEF-brow.B.R.003": {"rot": Quaternion(-0.198075, -0.070363, 0.004088, 0.977649), "pos": Vector3(0.000183, -0.001031, -0.010814), "scale": Vector3(0.985761, 0.920849, 1.102077)},
	"DEF-brow.B.R.004": {"rot": Quaternion(0.432623, 0.896693, -0.092187, -0.016741), "pos": Vector3(-0.017737, 0.105673, -0.041443), "scale": Vector3(0.928255, 0.926638, 1.164634)},
	"DEF-brow.T.L": {"rot": Quaternion(-0.031790, -0.025200, 0.390410, 0.919747), "pos": Vector3(0.069138, 0.074470, -0.018210), "scale": Vector3(0.950068, 0.953660, 1.104913)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.660595, 0.182578, 0.316941, 0.655612), "pos": Vector3(0.071813, 0.074218, -0.058472), "scale": Vector3(0.968576, 1.029909, 1.002952)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.220544, 0.256168, 0.003125, 0.941132), "pos": Vector3(0.000687, -0.001393, -0.048836), "scale": Vector3(0.994377, 1.007936, 0.996536)},
	"DEF-brow.T.L.003": {"rot": Quaternion(0.794578, 0.549740, 0.230877, 0.114578), "pos": Vector3(0.016454, 0.117408, -0.055467), "scale": Vector3(0.961507, 0.970431, 1.073723)},
	"DEF-brow.T.R": {"rot": Quaternion(-0.031792, 0.025202, -0.390408, 0.919748), "pos": Vector3(-0.069149, 0.074475, -0.018240), "scale": Vector3(0.950121, 0.953547, 1.104977)},
	"DEF-brow.T.R.001": {"rot": Quaternion(0.660593, -0.182577, -0.316942, 0.655614), "pos": Vector3(-0.071842, 0.074223, -0.058504), "scale": Vector3(0.968525, 1.030055, 1.002848)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.220543, -0.256169, -0.003134, 0.941132), "pos": Vector3(-0.000691, -0.001379, -0.048836), "scale": Vector3(0.994413, 1.007678, 0.996780)},
	"DEF-brow.T.R.003": {"rot": Quaternion(0.794577, -0.549737, -0.230884, 0.114587), "pos": Vector3(-0.016484, 0.117409, -0.055474), "scale": Vector3(0.961482, 0.970083, 1.074112)},
	"DEF-cheek.B.L": {"rot": Quaternion(-0.549389, -0.349196, 0.287760, 0.702444), "pos": Vector3(0.018441, 0.106852, 0.036300), "scale": Vector3(0.958830, 1.023726, 1.018053)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.652884, 0.079073, -0.000944, 0.753319), "pos": Vector3(-0.000699, -0.000665, -0.061250), "scale": Vector3(1.028891, 0.969875, 1.003090)},
	"DEF-cheek.B.R": {"rot": Quaternion(-0.549388, 0.349197, -0.287761, 0.702444), "pos": Vector3(-0.018430, 0.106854, 0.036292), "scale": Vector3(0.958802, 1.023710, 1.018103)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.652882, -0.079068, 0.000953, 0.753321), "pos": Vector3(0.000699, -0.000643, -0.061251), "scale": Vector3(1.028951, 0.969780, 1.003119)},
	"DEF-cheek.T.L": {"rot": Quaternion(0.814409, -0.425088, 0.352285, 0.178697), "pos": Vector3(0.069138, 0.074470, -0.018210), "scale": Vector3(1.037640, 0.974953, 0.988740)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.367533, 0.499864, -0.008312, 0.784211), "pos": Vector3(0.000843, 0.000016, -0.041631), "scale": Vector3(1.019565, 0.999687, 0.979840)},
	"DEF-cheek.T.R": {"rot": Quaternion(0.814407, 0.425088, -0.352291, 0.178696), "pos": Vector3(-0.069149, 0.074475, -0.018240), "scale": Vector3(1.037372, 0.975010, 0.988966)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.367530, -0.499864, 0.008307, 0.784212), "pos": Vector3(-0.000846, 0.000026, -0.041631), "scale": Vector3(1.019826, 0.999626, 0.979627)},
	"DEF-chin": {"rot": Quaternion(-0.686221, 0.000000, -0.000001, 0.727393), "pos": Vector3(0.000017, 0.001220, -0.102880), "scale": Vector3(0.980926, 1.043338, 0.978254)},
	"DEF-chin.001": {"rot": Quaternion(-0.531209, 0.000002, -0.000003, 0.847241), "pos": Vector3(-0.000002, -0.000339, -0.013374), "scale": Vector3(1.023980, 1.042246, 0.937969)},
	"DEF-chin.L": {"rot": Quaternion(-0.488026, 0.271637, -0.002482, 0.829481), "pos": Vector3(0.001149, 0.000637, -0.050018), "scale": Vector3(1.007119, 0.999808, 0.993108)},
	"DEF-chin.R": {"rot": Quaternion(-0.488025, -0.271636, 0.002485, 0.829482), "pos": Vector3(-0.001139, 0.000641, -0.050018), "scale": Vector3(1.007042, 1.000031, 0.992964)},
	"DEF-ear.L": {"rot": Quaternion(0.000044, -0.000011, 0.000002, 1.000000), "pos": Vector3(-0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 0.999997, 1.000003)},
	"DEF-ear.L.001": {"rot": Quaternion(-0.405380, -0.178471, 0.000606, 0.896557), "pos": Vector3(0.000143, 0.000767, -0.026578), "scale": Vector3(0.976026, 1.046903, 0.977796)},
	"DEF-ear.L.002": {"rot": Quaternion(0.873918, 0.373491, -0.004587, -0.311048), "pos": Vector3(0.005370, -0.011289, -0.036876), "scale": Vector3(0.990369, 0.985423, 1.023559)},
	"DEF-ear.L.003": {"rot": Quaternion(-0.536188, -0.192832, -0.003342, 0.821771), "pos": Vector3(-0.000239, -0.000376, -0.024167), "scale": Vector3(1.005000, 1.007207, 0.988724)},
	"DEF-ear.L.004": {"rot": Quaternion(0.659568, 0.258439, 0.000092, 0.705818), "pos": Vector3(0.005816, -0.015384, 0.000441), "scale": Vector3(0.982794, 1.016186, 1.002996)},
	"DEF-ear.R": {"rot": Quaternion(0.000046, 0.000012, -0.000002, 1.000000), "pos": Vector3(0.000000, -0.000000, -0.000000), "scale": Vector3(1.000000, 0.999997, 1.000003)},
	"DEF-ear.R.001": {"rot": Quaternion(-0.405378, 0.178477, -0.000607, 0.896557), "pos": Vector3(-0.000154, 0.000765, -0.026578), "scale": Vector3(0.975791, 1.046919, 0.977998)},
	"DEF-ear.R.002": {"rot": Quaternion(0.873917, -0.373495, 0.004583, -0.311045), "pos": Vector3(-0.005384, -0.011291, -0.036879), "scale": Vector3(0.990318, 0.985724, 1.023322)},
	"DEF-ear.R.003": {"rot": Quaternion(-0.536190, 0.192827, 0.003337, 0.821771), "pos": Vector3(0.000245, -0.000380, -0.024167), "scale": Vector3(1.005204, 1.006976, 0.988750)},
	"DEF-ear.R.004": {"rot": Quaternion(0.659571, -0.258431, -0.000097, 0.705819), "pos": Vector3(-0.005815, -0.015384, 0.000438), "scale": Vector3(0.983074, 1.015947, 1.002949)},
	"DEF-eye.L": {"rot": Quaternion(0.000008, 0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye.R": {"rot": Quaternion(0.000008, -0.000000, -0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_iris.L": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000023, 0.001040, -0.035258), "scale": Vector3(1.000000, 1.000000, 0.999999)},
	"DEF-eye_iris.R": {"rot": Quaternion(0.000000, -0.000000, -0.000000, 1.000000), "pos": Vector3(0.000026, 0.001041, -0.035258), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_master.L": {"rot": Quaternion(0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_master.R": {"rot": Quaternion(0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.122817, -0.045349, 0.011808, 0.991322), "pos": Vector3(0.000576, -0.006288, -0.053788), "scale": Vector3(0.996143, 1.054793, 0.946848)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.122845, 0.045344, -0.011809, 0.991319), "pos": Vector3(-0.000567, -0.006272, -0.053790), "scale": Vector3(1.003109, 1.062009, 0.953544)},
	"DEF-f_index.02.L": {"rot": Quaternion(-0.121530, -0.013761, -0.004527, 0.992482), "pos": Vector3(0.000656, -0.003554, -0.038462), "scale": Vector3(0.998934, 0.949554, 1.048599)},
	"DEF-f_index.02.R": {"rot": Quaternion(-0.121567, 0.013769, 0.004528, 0.992477), "pos": Vector3(-0.000651, -0.003547, -0.038463), "scale": Vector3(0.998942, 0.949675, 1.048483)},
	"DEF-f_index.03.L": {"rot": Quaternion(-0.012113, 0.008505, -0.007334, 0.999864), "pos": Vector3(0.000403, -0.002092, -0.021294), "scale": Vector3(1.000651, 0.996525, 1.002945)},
	"DEF-f_index.03.R": {"rot": Quaternion(-0.012090, -0.008512, 0.007334, 0.999864), "pos": Vector3(-0.000399, -0.002086, -0.021294), "scale": Vector3(1.000645, 0.996538, 1.002934)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.061290, 0.057087, 0.070787, 0.993969), "pos": Vector3(0.001113, -0.006811, -0.054443), "scale": Vector3(1.000601, 1.030642, 0.968208)},
	"DEF-f_middle.01.R": {"rot": Quaternion(0.061306, -0.057089, -0.070787, 0.993968), "pos": Vector3(-0.001104, -0.006795, -0.054444), "scale": Vector3(1.007553, 1.037733, 0.975048)},
	"DEF-f_middle.02.L": {"rot": Quaternion(-0.106024, -0.020967, -0.030979, 0.993660), "pos": Vector3(-0.000027, -0.004970, -0.045748), "scale": Vector3(1.000655, 0.948888, 1.047447)},
	"DEF-f_middle.02.R": {"rot": Quaternion(-0.106058, 0.020971, 0.030981, 0.993656), "pos": Vector3(0.000032, -0.004959, -0.045750), "scale": Vector3(1.000658, 0.949015, 1.047335)},
	"DEF-f_middle.03.L": {"rot": Quaternion(-0.022341, 0.003600, 0.027034, 0.999378), "pos": Vector3(0.000137, -0.002193, -0.019195), "scale": Vector3(0.999595, 0.992121, 1.008333)},
	"DEF-f_middle.03.R": {"rot": Quaternion(-0.022318, -0.003602, -0.027035, 0.999379), "pos": Vector3(-0.000134, -0.002187, -0.019196), "scale": Vector3(0.999596, 0.992142, 1.008303)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(0.031741, 0.147774, 0.063841, 0.986448), "pos": Vector3(0.001675, -0.006313, -0.055419), "scale": Vector3(1.005493, 1.015263, 0.979162)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(0.031749, -0.147777, -0.063840, 0.986447), "pos": Vector3(-0.001666, -0.006297, -0.055421), "scale": Vector3(1.012432, 1.022283, 0.986086)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(-0.116492, 0.042291, 0.040407, 0.991468), "pos": Vector3(-0.000006, -0.003822, -0.033840), "scale": Vector3(0.995872, 0.949274, 1.051645)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(-0.116519, -0.042288, -0.040405, 0.991465), "pos": Vector3(0.000009, -0.003813, -0.033840), "scale": Vector3(0.995873, 0.949391, 1.051547)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(-0.031043, 0.014240, 0.033690, 0.998849), "pos": Vector3(-0.000016, -0.001677, -0.015029), "scale": Vector3(0.995294, 0.992900, 1.011805)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(-0.031022, -0.014240, -0.033695, 0.998849), "pos": Vector3(0.000018, -0.001672, -0.015029), "scale": Vector3(0.995303, 0.992919, 1.011778)},
	"DEF-f_ring.01.L": {"rot": Quaternion(0.039936, 0.118767, 0.007552, 0.992090), "pos": Vector3(0.000864, -0.006699, -0.055232), "scale": Vector3(1.001899, 1.019258, 0.978706)},
	"DEF-f_ring.01.R": {"rot": Quaternion(0.039947, -0.118768, -0.007552, 0.992089), "pos": Vector3(-0.000857, -0.006683, -0.055234), "scale": Vector3(1.008820, 1.026307, 0.985622)},
	"DEF-f_ring.02.L": {"rot": Quaternion(-0.116305, 0.006629, 0.002154, 0.993189), "pos": Vector3(0.000079, -0.005184, -0.045981), "scale": Vector3(0.999956, 0.944857, 1.051706)},
	"DEF-f_ring.02.R": {"rot": Quaternion(-0.116330, -0.006628, -0.002152, 0.993186), "pos": Vector3(-0.000075, -0.005172, -0.045982), "scale": Vector3(0.999955, 0.944991, 1.051586)},
	"DEF-f_ring.03.L": {"rot": Quaternion(-0.021629, 0.004091, 0.063535, 0.997737), "pos": Vector3(0.000103, -0.002077, -0.018158), "scale": Vector3(0.995405, 0.996733, 1.007979)},
	"DEF-f_ring.03.R": {"rot": Quaternion(-0.021606, -0.004091, -0.063538, 0.997737), "pos": Vector3(-0.000101, -0.002071, -0.018157), "scale": Vector3(0.995420, 0.996741, 1.007956)},
	"DEF-foot.L": {"rot": Quaternion(-0.539983, 0.003399, 0.000880, 0.841669), "pos": Vector3(-0.002028, -0.000868, -0.306631), "scale": Vector3(0.744921, 1.342494, 0.873750)},
	"DEF-foot.R": {"rot": Quaternion(-0.539985, -0.003204, -0.001162, 0.841668), "pos": Vector3(0.002029, -0.000869, -0.306631), "scale": Vector3(0.744923, 1.342497, 0.873746)},
	"DEF-forearm.L": {"rot": Quaternion(-0.003308, 0.009476, -0.001331, 0.999949), "pos": Vector3(0.004274, -0.000276, -0.111868), "scale": Vector3(1.026159, 1.024628, 0.766071)},
	"DEF-forearm.L.001": {"rot": Quaternion(0.004364, 0.005563, 0.568997, 0.822309), "pos": Vector3(0.004106, -0.000231, -0.115678), "scale": Vector3(1.253115, 1.247852, 0.999498)},
	"DEF-forearm.R": {"rot": Quaternion(-0.003310, -0.009475, 0.001326, 0.999949), "pos": Vector3(-0.004275, -0.000275, -0.111866), "scale": Vector3(1.026115, 1.024585, 0.766135)},
	"DEF-forearm.R.001": {"rot": Quaternion(0.004363, -0.005562, -0.569004, 0.822305), "pos": Vector3(-0.004107, -0.000232, -0.115678), "scale": Vector3(1.253112, 1.247857, 0.999496)},
	"DEF-forehead.L": {"rot": Quaternion(0.706845, 0.704858, 0.028078, 0.052518), "pos": Vector3(0.019215, 0.117339, -0.081381), "scale": Vector3(1.096072, 1.056181, 0.864203)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.771829, 0.620449, 0.027423, 0.136280), "pos": Vector3(0.044441, 0.108566, -0.082770), "scale": Vector3(1.111405, 1.074970, 0.838238)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.937313, 0.343934, 0.056161, 0.000737), "pos": Vector3(0.073936, 0.075667, -0.079928), "scale": Vector3(1.083308, 1.096282, 0.842527)},
	"DEF-forehead.R": {"rot": Quaternion(0.706845, -0.704857, -0.028078, 0.052518), "pos": Vector3(-0.019257, 0.117340, -0.081390), "scale": Vector3(1.096072, 1.056068, 0.864283)},
	"DEF-forehead.R.001": {"rot": Quaternion(0.771830, -0.620447, -0.027426, 0.136282), "pos": Vector3(-0.044482, 0.108569, -0.082790), "scale": Vector3(1.111461, 1.074708, 0.838384)},
	"DEF-forehead.R.002": {"rot": Quaternion(0.937313, -0.343933, -0.056161, 0.000739), "pos": Vector3(-0.073974, 0.075672, -0.079961), "scale": Vector3(1.083303, 1.096183, 0.842600)},
	"DEF-hand.L": {"rot": Quaternion(0.022375, -0.069561, 0.568880, 0.819168), "pos": Vector3(0.001368, -0.004397, -0.115664), "scale": Vector3(0.973875, 0.947281, 1.624844)},
	"DEF-hand.R": {"rot": Quaternion(0.022156, 0.069478, -0.568889, 0.819175), "pos": Vector3(-0.001368, -0.004397, -0.115666), "scale": Vector3(0.973936, 0.947465, 1.624255)},
	"DEF-jaw": {"rot": Quaternion(-0.417984, -0.000000, -0.000001, 0.908454), "pos": Vector3(0.000017, 0.028440, -0.079515), "scale": Vector3(0.966002, 1.047259, 0.988204)},
	"DEF-jaw.L": {"rot": Quaternion(0.283170, 0.162768, 0.045812, 0.944046), "pos": Vector3(0.074078, 0.000011, -0.000012), "scale": Vector3(0.988235, 1.003285, 1.009674)},
	"DEF-jaw.L.001": {"rot": Quaternion(-0.300547, 0.160333, -0.000857, 0.940193), "pos": Vector3(0.001020, 0.000232, -0.039487), "scale": Vector3(1.005799, 1.003724, 0.991598)},
	"DEF-jaw.R": {"rot": Quaternion(0.283168, -0.162773, -0.045814, 0.944045), "pos": Vector3(-0.074077, -0.000011, 0.000012), "scale": Vector3(0.987947, 1.003284, 1.009934)},
	"DEF-jaw.R.001": {"rot": Quaternion(-0.300546, -0.160336, 0.000856, 0.940193), "pos": Vector3(-0.001007, 0.000233, -0.039487), "scale": Vector3(1.005611, 1.003782, 0.991728)},
	"DEF-jaw_master": {"rot": Quaternion(-0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.L": {"rot": Quaternion(0.232487, 0.640379, 0.550602, 0.482392), "pos": Vector3(0.019661, -0.005948, -0.039540), "scale": Vector3(1.023066, 0.965038, 1.012296)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.107352, -0.129321, 0.017144, 0.985626), "pos": Vector3(0.000024, 0.000245, -0.010115), "scale": Vector3(1.003842, 0.996201, 0.999586)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.244498, -0.152502, 0.025345, 0.957247), "pos": Vector3(-0.000065, 0.000199, -0.013372), "scale": Vector3(1.008452, 0.998036, 0.993674)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.022188, -0.329686, 0.014020, 0.943726), "pos": Vector3(-0.000290, -0.000077, -0.015415), "scale": Vector3(1.029780, 0.998254, 0.972964)},
	"DEF-lid.B.R": {"rot": Quaternion(-0.232505, 0.640364, 0.550592, -0.482414), "pos": Vector3(-0.019660, -0.005957, -0.039539), "scale": Vector3(1.023421, 0.965092, 1.011891)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.107345, 0.129247, -0.017153, 0.985636), "pos": Vector3(-0.000026, 0.000245, -0.010115), "scale": Vector3(1.003684, 0.996152, 0.999782)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.244502, 0.152545, -0.025335, 0.957239), "pos": Vector3(0.000063, 0.000199, -0.013371), "scale": Vector3(1.008335, 0.998054, 0.993765)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.022196, 0.329684, -0.014023, 0.943726), "pos": Vector3(0.000286, -0.000077, -0.015416), "scale": Vector3(1.029570, 0.998236, 0.973193)},
	"DEF-lid.T.L": {"rot": Quaternion(0.582343, 0.011492, -0.399789, 0.707752), "pos": Vector3(-0.023711, 0.000162, -0.032443), "scale": Vector3(0.995457, 0.994389, 1.011352)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.143431, -0.359540, -0.034742, 0.921386), "pos": Vector3(0.000148, -0.000040, -0.011897), "scale": Vector3(0.996519, 1.010753, 0.992061)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.170062, -0.199227, -0.034028, 0.964484), "pos": Vector3(-0.000090, 0.000233, -0.017630), "scale": Vector3(0.997668, 0.989562, 1.013036)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.245955, -0.316295, -0.000358, 0.916222), "pos": Vector3(-0.000185, 0.000076, -0.011806), "scale": Vector3(1.005138, 0.978341, 1.016889)},
	"DEF-lid.T.R": {"rot": Quaternion(0.582337, -0.011484, 0.399799, 0.707752), "pos": Vector3(0.023714, 0.000172, -0.032445), "scale": Vector3(0.995767, 0.994468, 1.010973)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.143433, 0.359507, 0.034732, 0.921399), "pos": Vector3(-0.000147, -0.000042, -0.011898), "scale": Vector3(0.996610, 1.010841, 0.991898)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.170056, 0.199263, 0.034035, 0.964477), "pos": Vector3(0.000090, 0.000233, -0.017630), "scale": Vector3(0.997578, 0.989559, 1.013123)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.245956, 0.316276, 0.000355, 0.916228), "pos": Vector3(0.000184, 0.000077, -0.011807), "scale": Vector3(1.005042, 0.978233, 1.017092)},
	"DEF-lip.B.L": {"rot": Quaternion(0.751274, -0.292225, -0.530804, 0.261608), "pos": Vector3(0.000009, -0.035589, -0.087184), "scale": Vector3(1.014986, 1.073469, 0.917957)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.085092, 0.159738, -0.029670, 0.983037), "pos": Vector3(-0.000065, 0.000127, -0.011080), "scale": Vector3(1.012113, 1.005115, 0.983312)},
	"DEF-lip.B.R": {"rot": Quaternion(0.751277, 0.292223, 0.530801, 0.261609), "pos": Vector3(0.000009, -0.035589, -0.087184), "scale": Vector3(1.014980, 1.073330, 0.918100)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.085065, -0.159741, 0.029676, 0.983039), "pos": Vector3(0.000065, 0.000131, -0.011080), "scale": Vector3(1.012104, 1.004997, 0.983417)},
	"DEF-lip.T.L": {"rot": Quaternion(0.703508, -0.236622, -0.504548, 0.441041), "pos": Vector3(0.000006, -0.045541, -0.080934), "scale": Vector3(1.014609, 1.074145, 0.917775)},
	"DEF-lip.T.L.001": {"rot": Quaternion(0.001344, 0.194819, 0.081657, 0.977433), "pos": Vector3(-0.000102, -0.000120, -0.011877), "scale": Vector3(1.012689, 1.005846, 0.982493)},
	"DEF-lip.T.R": {"rot": Quaternion(0.703512, 0.236621, 0.504542, 0.441043), "pos": Vector3(0.000006, -0.045541, -0.080934), "scale": Vector3(1.014653, 1.074241, 0.917640)},
	"DEF-lip.T.R.001": {"rot": Quaternion(0.001319, -0.194822, -0.081648, 0.977433), "pos": Vector3(0.000102, -0.000116, -0.011877), "scale": Vector3(1.012804, 1.005764, 0.982464)},
	"DEF-nose": {"rot": Quaternion(0.980484, -0.000000, -0.000001, 0.196598), "pos": Vector3(-0.000008, 0.113956, -0.024321), "scale": Vector3(0.956805, 1.019239, 1.025959)},
	"DEF-nose.001": {"rot": Quaternion(-0.143451, -0.000006, -0.000004, 0.989657), "pos": Vector3(0.000003, 0.000535, -0.015709), "scale": Vector3(0.999202, 1.014843, 0.984766)},
	"DEF-nose.002": {"rot": Quaternion(0.000001, 0.869544, 0.493856, -0.000001), "pos": Vector3(0.000003, 0.011287, -0.019586), "scale": Vector3(0.964863, 0.980692, 1.054962)},
	"DEF-nose.003": {"rot": Quaternion(0.257611, -0.000008, 0.000003, 0.966249), "pos": Vector3(0.000002, 0.000000, -0.011155), "scale": Vector3(0.997257, 0.996680, 1.006092)},
	"DEF-nose.004": {"rot": Quaternion(0.997586, 0.000000, -0.000000, 0.069440), "pos": Vector3(0.000002, 0.118943, 0.022279), "scale": Vector3(1.101847, 1.152889, 0.787714)},
	"DEF-nose.L": {"rot": Quaternion(-0.003664, 0.006150, 0.177079, 0.984171), "pos": Vector3(0.000827, -0.000973, -0.028611), "scale": Vector3(1.044622, 1.076221, 0.889023)},
	"DEF-nose.L.001": {"rot": Quaternion(0.203344, -0.277984, 0.095235, 0.933973), "pos": Vector3(-0.011678, -0.000608, -0.000014), "scale": Vector3(0.971640, 1.003865, 1.026733)},
	"DEF-nose.R": {"rot": Quaternion(-0.003637, -0.006115, -0.177076, 0.984172), "pos": Vector3(-0.000836, -0.000963, -0.028611), "scale": Vector3(1.044613, 1.076234, 0.889014)},
	"DEF-nose.R.001": {"rot": Quaternion(0.203351, 0.277982, -0.095240, 0.933972), "pos": Vector3(0.011678, -0.000603, -0.000015), "scale": Vector3(0.971655, 1.004080, 1.026505)},
	"DEF-palm.01.L": {"rot": Quaternion(-0.002887, -0.000199, -0.000155, 0.999996), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(0.999996, 0.999370, 1.000702)},
	"DEF-palm.01.R": {"rot": Quaternion(-0.002872, 0.000197, 0.000154, 0.999996), "pos": Vector3(0.000000, 0.000000, -0.000000), "scale": Vector3(0.999996, 0.999375, 1.000696)},
	"DEF-palm.02.L": {"rot": Quaternion(-0.000584, -0.000083, 0.000002, 1.000000), "pos": Vector3(0.000000, -0.000000, -0.000000), "scale": Vector3(0.999997, 0.999864, 1.000142)},
	"DEF-palm.02.R": {"rot": Quaternion(-0.000578, 0.000082, -0.000002, 1.000000), "pos": Vector3(0.000000, -0.000000, -0.000000), "scale": Vector3(0.999997, 0.999865, 1.000140)},
	"DEF-palm.03.L": {"rot": Quaternion(0.000117, -0.000016, -0.000042, 1.000000), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(0.999999, 1.000029, 0.999972)},
	"DEF-palm.03.R": {"rot": Quaternion(0.000120, 0.000016, 0.000042, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(0.999999, 1.000030, 0.999971)},
	"DEF-palm.04.L": {"rot": Quaternion(0.000785, -0.000057, -0.000182, 1.000000), "pos": Vector3(0.000000, 0.000000, -0.000000), "scale": Vector3(0.999992, 1.000191, 0.999822)},
	"DEF-palm.04.R": {"rot": Quaternion(0.000787, 0.000055, 0.000181, 1.000000), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(0.999992, 1.000191, 0.999822)},
	"DEF-pelvis.L": {"rot": Quaternion(-0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-pelvis.R": {"rot": Quaternion(0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shin.L": {"rot": Quaternion(0.009243, 0.005068, -0.000005, 0.999944), "pos": Vector3(-0.001656, -0.000000, -0.227821), "scale": Vector3(1.134538, 1.134825, 0.769006)},
	"DEF-shin.L.001": {"rot": Quaternion(0.000578, -0.001347, 0.000928, 0.999998), "pos": Vector3(-0.001404, -0.000603, -0.306633), "scale": Vector3(1.100413, 1.100388, 0.999985)},
	"DEF-shin.R": {"rot": Quaternion(0.009240, -0.005091, 0.000115, 0.999944), "pos": Vector3(0.001658, 0.000000, -0.227820), "scale": Vector3(1.134538, 1.134825, 0.769008)},
	"DEF-shin.R.001": {"rot": Quaternion(0.000579, 0.001347, -0.000804, 0.999999), "pos": Vector3(0.001405, -0.000604, -0.306634), "scale": Vector3(1.100414, 1.100388, 0.999984)},
	"DEF-shoulder.L": {"rot": Quaternion(-0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shoulder.R": {"rot": Quaternion(-0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000000, -0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine": {"rot": Quaternion(0.942880, -0.000000, -0.000000, -0.333133), "pos": Vector3(0.000000, 0.055561, 0.903126), "scale": Vector3(1.515391, 0.979600, 0.979600)},
	"DEF-spine.001": {"rot": Quaternion(-0.259937, -0.000102, 0.000023, 0.965626), "pos": Vector3(-0.000000, -0.000000, -0.151456), "scale": Vector3(0.355560, 0.369142, 1.507112)},
	"DEF-spine.002": {"rot": Quaternion(-0.251563, -0.000272, 0.000087, 0.967841), "pos": Vector3(-0.000035, -0.000001, -0.094840), "scale": Vector3(0.724038, 0.844053, 1.102699)},
	"DEF-spine.003": {"rot": Quaternion(-0.120789, 0.000089, 0.000045, 0.992678), "pos": Vector3(0.000036, -0.061250, -0.102954), "scale": Vector3(2.944222, 2.946202, 1.456057)},
	"DEF-spine.004": {"rot": Quaternion(0.349185, 0.000955, 0.000326, 0.937053), "pos": Vector3(-0.000003, -0.027307, -0.093408), "scale": Vector3(1.021592, 1.799612, 0.301910)},
	"DEF-spine.005": {"rot": Quaternion(0.228565, -0.001412, 0.000038, 0.973528), "pos": Vector3(-0.000031, -0.003611, -0.077155), "scale": Vector3(0.917791, 1.645329, 0.959105)},
	"DEF-spine.006": {"rot": Quaternion(0.111201, 0.000158, -0.000218, 0.993798), "pos": Vector3(-0.000221, -0.026153, -0.073814), "scale": Vector3(1.703195, 1.982919, 2.028352)},
	"DEF-teeth.B": {"rot": Quaternion(0.000051, 0.000000, 0.000001, 1.000000), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-teeth.T": {"rot": Quaternion(0.000001, 0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-temple.L": {"rot": Quaternion(0.994011, 0.008629, 0.093667, -0.055633), "pos": Vector3(0.081493, 0.043636, -0.049821), "scale": Vector3(0.983688, 1.010228, 1.006307)},
	"DEF-temple.R": {"rot": Quaternion(0.994011, -0.008629, -0.093668, -0.055632), "pos": Vector3(-0.081516, 0.043641, -0.049857), "scale": Vector3(0.983520, 1.010227, 1.006457)},
	"DEF-thigh.L": {"rot": Quaternion(0.942491, -0.003190, -0.008863, 0.334100), "pos": Vector3(0.063602, 0.020324, -0.069187), "scale": Vector3(0.671012, 1.037807, 1.030537)},
	"DEF-thigh.L.001": {"rot": Quaternion(-0.000000, 0.001710, -0.000094, 0.999999), "pos": Vector3(-0.002706, 0.000000, -0.227821), "scale": Vector3(1.163514, 1.163534, 1.000041)},
	"DEF-thigh.R": {"rot": Quaternion(0.942491, 0.003194, 0.008874, 0.334099), "pos": Vector3(-0.063602, 0.020324, -0.069187), "scale": Vector3(0.671012, 1.037807, 1.030537)},
	"DEF-thigh.R.001": {"rot": Quaternion(-0.000001, -0.001712, 0.000203, 0.999999), "pos": Vector3(0.002709, -0.000000, -0.227822), "scale": Vector3(1.163514, 1.163534, 1.000040)},
	"DEF-thumb.01.L": {"rot": Quaternion(-0.067933, 0.168392, -0.708706, 0.681737), "pos": Vector3(-0.000022, 0.010746, 0.002923), "scale": Vector3(1.029086, 1.014043, 0.955961)},
	"DEF-thumb.01.R": {"rot": Quaternion(-0.067918, -0.168412, 0.708703, 0.681737), "pos": Vector3(0.000022, 0.010746, 0.002921), "scale": Vector3(1.036190, 1.020998, 0.962789)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.041263, -0.023129, -0.011864, 0.998810), "pos": Vector3(0.005945, 0.000596, -0.064712), "scale": Vector3(0.987602, 1.000137, 1.012047)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.041267, 0.023151, 0.011863, 0.998809), "pos": Vector3(-0.005933, 0.000590, -0.064713), "scale": Vector3(0.987628, 1.000151, 1.012009)},
	"DEF-thumb.03.L": {"rot": Quaternion(-0.098404, -0.023176, 0.015396, 0.994757), "pos": Vector3(0.002441, 0.000327, -0.023444), "scale": Vector3(0.994314, 1.002278, 1.003364)},
	"DEF-thumb.03.R": {"rot": Quaternion(-0.098402, 0.023172, -0.015397, 0.994758), "pos": Vector3(-0.002436, 0.000324, -0.023445), "scale": Vector3(0.994325, 1.002239, 1.003393)},
	"DEF-toe.L": {"rot": Quaternion(-0.000055, 0.221686, 0.975118, -0.000803), "pos": Vector3(-0.000241, 0.016662, -0.112239), "scale": Vector3(1.000300, 1.174436, 0.811773)},
	"DEF-toe.R": {"rot": Quaternion(0.000080, 0.221686, 0.975118, 0.000702), "pos": Vector3(0.000243, 0.016661, -0.112239), "scale": Vector3(1.000300, 1.174434, 0.811777)},
	"DEF-tongue": {"rot": Quaternion(0.925376, 0.000001, 0.000000, 0.379051), "pos": Vector3(0.000009, -0.025458, -0.076259), "scale": Vector3(1.000001, 1.011851, 0.988074)},
	"DEF-tongue.001": {"rot": Quaternion(-0.179379, -0.000001, 0.000001, 0.983780), "pos": Vector3(-0.000000, 0.000080, -0.014197), "scale": Vector3(0.999999, 1.000145, 0.999866)},
	"DEF-tongue.002": {"rot": Quaternion(-0.355370, 0.000000, 0.000001, 0.934726), "pos": Vector3(0.000001, -0.000116, -0.018853), "scale": Vector3(1.000001, 1.000645, 0.999803)},
	"DEF-upper_arm.L": {"rot": Quaternion(-0.302214, -0.277085, -0.627690, 0.661737), "pos": Vector3(-0.000841, -0.030628, -0.102895), "scale": Vector3(0.825726, 0.867275, 0.969990)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(-0.000174, -0.003687, -0.001429, 0.999992), "pos": Vector3(0.006006, -0.000390, -0.111869), "scale": Vector3(1.212398, 1.212794, 1.000395)},
	"DEF-upper_arm.R": {"rot": Quaternion(-0.302075, 0.276966, 0.627754, 0.661790), "pos": Vector3(0.000841, -0.030628, -0.102894), "scale": Vector3(0.825625, 0.867137, 0.970265)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(-0.000174, 0.003698, 0.001425, 0.999992), "pos": Vector3(-0.006008, -0.000390, -0.111870), "scale": Vector3(1.212397, 1.212793, 1.000399)},
	"MCH-eye.L": {"rot": Quaternion(0.002285, 0.022668, -0.000053, 0.999740), "pos": Vector3(-0.000081, -0.001077, 0.036360), "scale": Vector3(1.000049, 0.999713, 1.000223)},
	"MCH-eye.R": {"rot": Quaternion(0.002283, -0.022671, 0.000033, 0.999740), "pos": Vector3(0.000078, -0.001076, 0.036360), "scale": Vector3(1.000043, 0.999713, 1.000230)},
	"MCH-jaw_master_bottom": {"rot": Quaternion(0.958230, -0.000001, -0.000001, 0.285998), "pos": Vector3(-0.000003, 0.037652, -0.007650), "scale": Vector3(1.000000, 1.026833, 0.972427)},
	"MCH-jaw_master_top": {"rot": Quaternion(0.958230, -0.000001, -0.000001, 0.285998), "pos": Vector3(-0.000003, 0.037652, -0.007650), "scale": Vector3(1.000000, 1.026833, 0.972427)},
	"MCH-spine": {"rot": Quaternion(-0.785634, 0.000000, 0.000000, 0.618692), "pos": Vector3(0.000000, 0.003762, 0.110440), "scale": Vector3(1.251072, 1.023952, 1.023952)},
	"MCH-spine.001": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.135070, 0.069808), "scale": Vector3(1.251072, 1.023953, 1.023953)},
	"MCH-spine.002": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000057, 0.155422, 0.070054), "scale": Vector3(1.096603, 1.047114, 1.047114)},
	"MCH-spine.003": {"rot": Quaternion(-0.641567, 0.000000, 0.000000, 0.767067), "pos": Vector3(0.000057, 0.001003, -0.117319), "scale": Vector3(1.096603, 1.047113, 1.047113)},
	"MCH-thigh_tweak.L": {"rot": Quaternion(0.943991, -0.000998, -0.002555, 0.329960), "pos": Vector3(0.067565, 0.018711, -0.070767), "scale": Vector3(0.616556, 0.953764, 0.953757)},
	"MCH-thigh_tweak.R": {"rot": Quaternion(0.943991, 0.001004, 0.002572, 0.329960), "pos": Vector3(-0.067565, 0.018711, -0.070767), "scale": Vector3(0.616556, 0.953764, 0.953757)},
	"MCH-torso.parent": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 1.067728, -0.006307), "scale": Vector3(0.934307, 0.934307, 0.934307)},
	"ORG-breast.L": {"rot": Quaternion(-0.024189, 0.914025, -0.404927, 0.002727), "pos": Vector3(0.080573, -0.046912, -0.099347), "scale": Vector3(1.533572, 1.813130, 1.347361)},
	"ORG-breast.R": {"rot": Quaternion(0.024188, 0.914025, -0.404927, -0.002727), "pos": Vector3(-0.080573, -0.046912, -0.099347), "scale": Vector3(1.533572, 1.813129, 1.347360)},
	"ORG-ear.L": {"rot": Quaternion(0.013508, -0.073421, 0.098678, 0.992315), "pos": Vector3(0.074278, 0.030294, 0.008523), "scale": Vector3(0.998343, 0.999289, 1.002363)},
	"ORG-ear.R": {"rot": Quaternion(0.013507, 0.073420, -0.098678, 0.992315), "pos": Vector3(-0.074275, 0.030299, 0.008490), "scale": Vector3(0.998242, 0.999265, 1.002488)},
	"ORG-eye.L": {"rot": Quaternion(-0.000000, -0.000096, 0.000001, 1.000000), "pos": Vector3(-0.000081, -0.001077, 0.036360), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-eye.R": {"rot": Quaternion(-0.000001, 0.000094, -0.000021, 1.000000), "pos": Vector3(0.000078, -0.001076, 0.036360), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-face": {"rot": Quaternion(-0.017979, 0.000027, 0.000000, 0.999838), "pos": Vector3(0.000000, -0.000000, -0.000000), "scale": Vector3(1.000000, 1.002452, 0.997679)},
	"ORG-jaw_master": {"rot": Quaternion(-0.000322, 0.000002, -0.000002, 1.000000), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000008, 0.999993)},
	"ORG-nose_master": {"rot": Quaternion(0.000000, 0.707268, -0.706945, 0.000000), "pos": Vector3(0.000001, 0.113116, 0.018803), "scale": Vector3(1.000000, 1.000031, 0.999969)},
	"ORG-palm.01.L": {"rot": Quaternion(-0.008377, 0.090375, -0.735809, 0.671079), "pos": Vector3(-0.004927, 0.010099, -0.017597), "scale": Vector3(1.004669, 0.974689, 1.026038)},
	"ORG-palm.01.R": {"rot": Quaternion(-0.008294, -0.090345, 0.735807, 0.671086), "pos": Vector3(0.004919, 0.010102, -0.017598), "scale": Vector3(1.004625, 0.974765, 1.025971)},
	"ORG-palm.02.L": {"rot": Quaternion(-0.025169, 0.008609, -0.739773, 0.672331), "pos": Vector3(-0.007846, -0.000001, -0.020183), "scale": Vector3(0.999462, 0.998367, 1.008449)},
	"ORG-palm.02.R": {"rot": Quaternion(-0.025083, -0.008575, 0.739775, 0.672331), "pos": Vector3(0.007836, 0.000003, -0.020183), "scale": Vector3(0.999461, 0.998388, 1.008391)},
	"ORG-palm.03.L": {"rot": Quaternion(-0.047845, -0.033207, -0.703894, 0.707913), "pos": Vector3(-0.008241, -0.009641, -0.019826), "scale": Vector3(0.998542, 1.004920, 1.002915)},
	"ORG-palm.03.R": {"rot": Quaternion(-0.047760, 0.033246, 0.703901, 0.707910), "pos": Vector3(0.008231, -0.009637, -0.019825), "scale": Vector3(0.998571, 1.004917, 1.002849)},
	"ORG-palm.04.L": {"rot": Quaternion(-0.057381, -0.061722, -0.739757, 0.667575), "pos": Vector3(-0.007393, -0.019021, -0.018085), "scale": Vector3(0.993985, 1.013061, 0.999296)},
	"ORG-palm.04.R": {"rot": Quaternion(-0.057294, 0.061757, 0.739766, 0.667570), "pos": Vector3(0.007384, -0.019017, -0.018084), "scale": Vector3(0.994028, 1.013046, 0.999227)},
	"ORG-pelvis.L": {"rot": Quaternion(-0.126373, -0.250025, 0.928049, 0.245444), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-pelvis.R": {"rot": Quaternion(0.126373, -0.250025, 0.928049, -0.245444), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-shoulder.L": {"rot": Quaternion(-0.424921, -0.565192, 0.424921, 0.565192), "pos": Vector3(0.027722, 0.001421, -0.113551), "scale": Vector3(0.999999, 1.000000, 1.000000)},
	"ORG-shoulder.R": {"rot": Quaternion(-0.424921, 0.565192, -0.424921, 0.565192), "pos": Vector3(-0.027722, 0.001421, -0.113551), "scale": Vector3(0.999999, 1.000000, 1.000000)},
	"ORG-spine": {"rot": Quaternion(-0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-spine.003": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-spine.004": {"rot": Quaternion(0.230553, 0.000436, 0.000101, 0.973060), "pos": Vector3(0.000054, -0.001638, -0.103830), "scale": Vector3(1.044380, 1.145432, 0.824348)},
	"ORG-spine.005": {"rot": Quaternion(-0.032662, -0.000460, -0.000011, 0.999466), "pos": Vector3(0.000005, -0.000000, -0.080101), "scale": Vector3(0.917776, 0.919415, 0.924461)},
	"ORG-spine.006": {"rot": Quaternion(-0.012729, 0.000001, 0.000000, 0.999919), "pos": Vector3(-0.000019, 0.001797, -0.086361), "scale": Vector3(1.703197, 1.646195, 2.187977)},
	"ORG-teeth.B": {"rot": Quaternion(0.879975, 0.000000, -0.000000, 0.475020), "pos": Vector3(0.000010, -0.030440, -0.083062), "scale": Vector3(1.000000, 1.010821, 0.989061)},
	"ORG-teeth.T": {"rot": Quaternion(-0.706945, -0.000000, -0.000000, 0.707268), "pos": Vector3(0.000003, 0.112359, 0.024985), "scale": Vector3(1.000000, 1.000031, 0.999969)},
	"breast.L.002": {"rot": Quaternion(0.118816, 0.003584, -0.132829, 0.983985), "pos": Vector3(0.000000, 0.000000, -0.059653), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.L.004": {"rot": Quaternion(-0.097057, 0.202908, -0.011520, 0.974308), "pos": Vector3(-0.000000, -0.000000, -0.131120), "scale": Vector3(1.196730, 1.300369, 1.206116)},
	"breast.R.002": {"rot": Quaternion(0.118815, -0.003584, 0.132829, 0.983985), "pos": Vector3(-0.000000, 0.000000, -0.059653), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.R.004": {"rot": Quaternion(-0.097057, -0.202908, 0.011520, 0.974308), "pos": Vector3(0.000000, -0.000000, -0.131120), "scale": Vector3(1.196730, 1.300369, 1.206116)},
	"eye_master.L": {"rot": Quaternion(0.021735, 0.706859, -0.706547, 0.025865), "pos": Vector3(0.031615, 0.095261, -0.024147), "scale": Vector3(0.521600, 0.573432, 0.573414)},
	"eye_master.R": {"rot": Quaternion(-0.021734, 0.706859, -0.706547, -0.025864), "pos": Vector3(-0.031630, 0.095263, -0.024161), "scale": Vector3(0.521570, 0.573465, 0.573413)},
	"jaw_master": {"rot": Quaternion(0.958230, -0.000001, -0.000001, 0.285998), "pos": Vector3(-0.000003, 0.037652, -0.007650), "scale": Vector3(1.000000, 1.026833, 0.972427)},
	"spine_fk": {"rot": Quaternion(0.902278, -0.000000, 0.000000, 0.431156), "pos": Vector3(0.000000, -0.016493, 0.000000), "scale": Vector3(1.036265, 1.000000, 1.000000)},
	"spine_fk.001": {"rot": Quaternion(0.785634, 0.000000, 0.000000, 0.618692), "pos": Vector3(0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 0.999999, 0.999999)},
	"spine_fk.002": {"rot": Quaternion(0.641567, 0.000000, 0.000000, 0.767067), "pos": Vector3(0.000000, -0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"spine_fk.003": {"rot": Quaternion(0.579213, 0.000000, 0.000000, 0.815176), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"thigh_tweak.L": {"rot": Quaternion(0.000000, 0.000507, -0.000018, 1.000000), "pos": Vector3(-0.006448, -0.000290, -0.002327), "scale": Vector3(1.131110, 1.131112, 1.000004)},
	"thigh_tweak.R": {"rot": Quaternion(0.000000, -0.000510, 0.000018, 1.000000), "pos": Vector3(0.006448, -0.000290, -0.002327), "scale": Vector3(1.131111, 1.131112, 1.000004)},
	"torso": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"tweak_spine": {"rot": Quaternion(0.000000, -0.000000, -0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.151456), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"tweak_spine.003": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
}


## Postura base (dicionario osso -> {"rot","pos","scale"}) para o palco aplicar.
func base_pose() -> Dictionary:
	return BASE_POSE
