extends RefCounted
## Menu V2 — pose `blow` (oral).
##
## A Hibana na posição do `hibana_blow.blend`: oral frontal, a peça
## (o pênis novo, `penis.001`) entrando e saindo da boca dela, a boca
## abrindo por osso e o fluido (`cum.001`) como estado a partir do
## frame 722. A personagem age exatamente como no render nos frames de
## foco (630–775).
##
## Dados medidos no `hibana_blow.blend` (frames 620–775; não copiar de
## outra personagem nem de outra pose):
## - A cena vai de 630 a 775 (não 620). As ações terminam antes: a da
##   personagem (`kat.001`) em 693 e a do pênis
##   (`RIG-Armature.001Action`) em 678. De 694 em diante o pênis e a
##   boca ficam PARADOS (segurando a última pose); só o fluido anima.
## - Ejaculação: os primeiros traços do `cum.001` (Grease Pencil)
##   começam no frame 722 e crescem até 775.
## - Boca: por osso, SEM shape key (`head.002` e `body.011` não têm
##   shape keys). `jaw_master` / `jaw_master_mouth` / `DEF-jaw` giram
##   ~10° em rotX (pico de abertura em f665–f670, fechamento em
##   f620–f635) e a boca fica SEGURADA ABERTA na ejaculação. Não há
##   "abrir ao ejacular" no source — ela já está aberta e fica parada.
## - Lábios (`skin.lips`): extensão vertical 28,3 mm (f620, mais
##   fechada) → 35,3 mm (f665, mais aberta); 30,5 mm em f722 (parada,
##   na ejaculação). O modelo senoidal abaixo prevê 30,1 mm no
##   congelamento (f693) — consistente com os 30,5 mm medidos.
## - Pênis: `penis.001` (860 v / 866 f), `RIG-Armature.001` (15 ossos;
##   DEF + `balls.bone` deformam). Vaivém da ponta ~99 mm em Z com
##   ~5–6° de haste (`Bone` rotX 4,98°, `Bone.002` 5,70°,
##   `Bone.001` 5,75°). Extremos do movimento em f635 (retirado) e
##   f670 (introduzido): meio ciclo de 35 frames, período de 70
##   frames (0,343 Hz a 24 fps).
## - SACO: NÃO CONTRAI no source. `balls.bone` não tem keyframes nem
##   constraints e a escala fica CONSTANTE (1,8850; 1,7501; 1,7492) de
##   f635 a f775, inclusive durante toda a ejaculação. A ejaculação é
##   mostrada SÓ pelo fluido. Não inventar contração aqui — se o dono
##   quiser uma contração visível, é trabalho novo no Godot (escalar
##   `balls.bone` no clímax), não replicação.
## - Âncora oral: centróide de `skin.lips` medido no GLB pós-bake, em
##   espaço local de `DEF-spine.006`, em unidades de perna:
##   `Vector3(0., -.030, .138)` (commit `672e446`).
##
## Enquadramento: a pose reusa a estação oral legada (base 6, valores
## medidos na S25, ver `sex_positions.gd` "oral") — quadro sob a mesa,
## sentado, olhando para baixo na cara dela. A câmera é calculada pela
## estação a partir da âncora oral; esta pose só declara o `station_spec`.

const ID := "blow"
const DISPLAY_NAME := "Oral / Blow"
const SOURCE_BLEND := "blender-models/hibana_blow.blend"

## Perfil e modelo da personagem (totalmente Hibana — sem escolha).
const PROFILE_PATH := "res://rig/hibana.tres"
const MODEL_PATH := "res://assets/hibana.glb"
const SKELETON_PATH := "ArmatureHibana/Skeleton3D"

## Peça global nova (agente 2) e lineart (agente 3).
const PIECE_PATH := "res://assets/penis_hibana.glb"
const LINEART_PATH := "res://assets/hibana_lineart.glb"

## Linha do tempo do source (frames do Blender, 24 fps).
const FPS := 24.0
const FOCUS_START_FRAME := 630
const FOCUS_END_FRAME := 775
const ACTION_END_CHARACTER_FRAME := 693
const ACTION_END_PENIS_FRAME := 678
const FROZEN_FROM_FRAME := 694
const FLUID_START_FRAME := 722
const FLUID_END_FRAME := 775

## Boca: abertura por osso (canal `jaw` do perfil = `@DEF-jaw_master`).
const JAW_BONE := "DEF-jaw_master"
const JAW_BONE_DEF := "DEF-jaw"
## Faixa medida de `jaw_master`/`jaw_master_mouth`/`DEF-jaw` em rotX.
## Absolutos: `jaw_master` -101,88° (f635) → -91,92° (f670);
## `DEF-jaw` 28,71° (f635) → 38,69° (f670). Aqui vai o delta.
const JAW_OPEN_DEG := 10.0
## Extensão vertical dos lábios, em mm, medida em `skin.lips`.
const LIP_GAP_CLOSED_MM := 28.3
const LIP_GAP_OPEN_MM := 35.3
const LIP_GAP_HELD_MM := 30.5

## Vaivém oral da peça (ponta do `penis.001`, matriz avaliada).
const THRUST_MM := 99.0
const SHAFT_SWING_DEG := 6.0
## Meio ciclo medido: extremos f635 → f670 = 35 frames.
const STROKE_HALF_FRAMES := 35.0
const STROKE_PERIOD_FRAMES := 70.0

## O saco NÃO contrai no source — declarado para ninguém inventar.
const BALLS_CONTRACT := false

## Âncora oral medida (unidades de perna, local de DEF-spine.006).
const ORAL_ANCHOR := Vector3(0., -.030, .138)

## Escala de abertura da boca do jogo (`adult_interaction.gd`):
## `ORAL_GAPE_SOFT` é o piso suave, `ORAL_GAPE_MIN` o mínimo engajado.
const ORAL_GAPE_SOFT := 0.34
const ORAL_GAPE_MIN := 0.62

## Enquadramento da estação oral legada (S25, `sex_positions.gd`).
const STATION := {
	"name": "Oral / Blow",
	"primary": "oral",
	"base": 6,
	"zoom": 0.92,
	"reach": 0.58,
	"height": 0.10,
	"floor": 0.05,
	"push": 0.018,
	"lens": 0.55,
	"shift": -0.04,
	"gap": 0.055,
	"hip": true,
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


## A pose tem movimento (vaivém oral + boca + fluido).
func has_motion() -> bool:
	return true


## A lineart alinha nesta pose; ela deve ser mostrada.
func lineart_visible() -> bool:
	return true


func oral_anchor() -> Vector3:
	return ORAL_ANCHOR


## O saco não contrai no source; o valor fica aqui para o runtime não
## procurar (nem inventar) uma contração.
func balls_contract() -> bool:
	return BALLS_CONTRACT


## Enquadramento (mesmas chaves do `POSITIONS` de `sex_positions.gd`).
func station_spec() -> Dictionary:
	return STATION.duplicate()


## Coloca a personagem na pose: na origem, de frente para +Z (a frente
## da malha), sem rotação. A postura ajoelhada do oral é a base 6 da
## estação (`sex_positions.gd`), aplicada pelo runtime — os ângulos de
## corpo do `hibana_blow` não foram medidos osso a osso, só os canais
## desta pose (boca, peça, fluido).
func apply_to_character(model: Node3D) -> void:
	if model == null:
		return
	model.position = Vector3.ZERO
	model.rotation = Vector3.ZERO
	model.scale = Vector3.ONE


## Frame de Blender correspondente a `seconds` dentro do foco.
## Postura base medida no Blender (media nos frames de foco, frames 630-690 (oral ativo, antes do congelamento em 694)),
## relativa ao osso "root" (remove o posicionamento da personagem na cena),
## em espaco do esqueleto Godot (rot como Quaternion, pos como Vector3).
## O palco aplica antes do movimento; o movimento (sample/mandibula/quadril)
## soma POR CIMA desta postura (nao por cima da T-pose).
const BASE_POSE := {
	"DEF-ass.L": {"rot": Quaternion(0.791465, 0.514182, -0.330165, -0.013845), "pos": Vector3(0.136563, 0.273079, -0.067009)},
	"DEF-ass.R": {"rot": Quaternion(0.837502, 0.195607, -0.007369, 0.510171), "pos": Vector3(-0.176801, 0.366512, -0.000826)},
	"DEF-breast.L": {"rot": Quaternion(0.128284, -0.053460, -0.824504, 0.548524), "pos": Vector3(0.028431, 0.685499, -0.417265)},
	"DEF-breast.R": {"rot": Quaternion(0.127132, -0.180674, -0.798989, 0.559295), "pos": Vector3(-0.187554, 0.651406, -0.468415)},
	"DEF-brow.B.L": {"rot": Quaternion(0.241691, 0.588860, 0.769060, -0.058114), "pos": Vector3(0.117424, 0.677642, -0.766512)},
	"DEF-brow.B.L.001": {"rot": Quaternion(0.359846, 0.514378, 0.740315, -0.240539), "pos": Vector3(0.101523, 0.684670, -0.798105)},
	"DEF-brow.B.L.002": {"rot": Quaternion(0.444149, 0.384807, 0.674373, -0.447076), "pos": Vector3(0.072858, 0.685184, -0.821076)},
	"DEF-brow.B.L.003": {"rot": Quaternion(0.464546, 0.254203, 0.604118, -0.595500), "pos": Vector3(0.053020, 0.679698, -0.825419)},
	"DEF-brow.B.L.004": {"rot": Quaternion(0.316408, -0.149349, 0.615363, -0.706335), "pos": Vector3(0.032115, 0.668017, -0.822035)},
	"DEF-brow.B.R": {"rot": Quaternion(0.390315, 0.544806, -0.719521, 0.182015), "pos": Vector3(-0.133686, 0.684294, -0.818482)},
	"DEF-brow.B.R.001": {"rot": Quaternion(0.495453, 0.435818, -0.665597, 0.348669), "pos": Vector3(-0.106311, 0.690176, -0.841118)},
	"DEF-brow.B.R.002": {"rot": Quaternion(0.559312, 0.268995, -0.580651, 0.526931), "pos": Vector3(-0.070954, 0.688994, -0.850838)},
	"DEF-brow.B.R.003": {"rot": Quaternion(0.561243, 0.112998, -0.504352, 0.646426), "pos": Vector3(-0.051329, 0.682462, -0.847015)},
	"DEF-brow.B.R.004": {"rot": Quaternion(0.415590, -0.304770, -0.534756, 0.669654), "pos": Vector3(-0.034084, 0.669771, -0.835735)},
	"DEF-brow.T.L": {"rot": Quaternion(0.574889, 0.756284, -0.290785, -0.113933), "pos": Vector3(0.114287, 0.649918, -0.736743)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.159262, -0.939436, 0.189876, 0.236732), "pos": Vector3(0.125926, 0.717185, -0.759248)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.308723, -0.788029, 0.169938, 0.504799), "pos": Vector3(0.079744, 0.698107, -0.835643)},
	"DEF-brow.T.L.003": {"rot": Quaternion(0.595510, -0.597517, -0.048511, 0.534778), "pos": Vector3(0.035858, 0.682779, -0.850282)},
	"DEF-brow.T.R": {"rot": Quaternion(0.501221, 0.725039, 0.381035, 0.279121), "pos": Vector3(-0.143940, 0.656758, -0.790185)},
	"DEF-brow.T.R.001": {"rot": Quaternion(0.200406, -0.876954, -0.129324, -0.417210), "pos": Vector3(-0.142323, 0.724291, -0.814764)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.349691, -0.674100, -0.083584, -0.645228), "pos": Vector3(-0.070878, 0.702097, -0.866815)},
	"DEF-brow.T.R.003": {"rot": Quaternion(0.587178, -0.475841, 0.183213, -0.628674), "pos": Vector3(-0.025646, 0.684409, -0.863011)},
	"DEF-cheek.B.L": {"rot": Quaternion(0.886238, 0.254694, -0.349157, 0.166742), "pos": Vector3(0.020866, 0.537337, -0.777455)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.528920, 0.783748, -0.301692, -0.122329), "pos": Vector3(0.103991, 0.576819, -0.703491)},
	"DEF-cheek.B.R": {"rot": Quaternion(0.801579, 0.292098, 0.514066, -0.088801), "pos": Vector3(-0.047984, 0.539161, -0.791704)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.453794, 0.750517, 0.381724, 0.291688), "pos": Vector3(-0.151316, 0.583582, -0.756329)},
	"DEF-cheek.T.L": {"rot": Quaternion(0.519851, -0.577974, 0.593663, -0.208003), "pos": Vector3(0.114287, 0.649918, -0.736743)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.326052, -0.371141, 0.796701, 0.348155), "pos": Vector3(0.085248, 0.584726, -0.765473)},
	"DEF-cheek.T.R": {"rot": Quaternion(0.623363, -0.623304, -0.461304, 0.100545), "pos": Vector3(-0.143940, 0.656758, -0.790185)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.489060, -0.313850, -0.704584, -0.407284), "pos": Vector3(-0.109330, 0.589881, -0.805742)},
	"DEF-chin": {"rot": Quaternion(0.069052, 0.992357, -0.006004, 0.102092), "pos": Vector3(-0.025197, 0.482254, -0.735148)},
	"DEF-chin.001": {"rot": Quaternion(0.585999, 0.803833, 0.049183, 0.089666), "pos": Vector3(-0.020364, 0.485492, -0.758273)},
	"DEF-chin.L": {"rot": Quaternion(0.011917, 0.874356, -0.476837, -0.089367), "pos": Vector3(0.034720, 0.527280, -0.684082)},
	"DEF-chin.R": {"rot": Quaternion(0.086880, -0.850438, -0.446519, -0.264248), "pos": Vector3(-0.097948, 0.530795, -0.711539)},
	"DEF-ear.L": {"rot": Quaternion(0.553052, 0.823472, -0.076773, 0.100668), "pos": Vector3(0.105294, 0.637880, -0.645782)},
	"DEF-ear.L.001": {"rot": Quaternion(0.816598, 0.496137, -0.129990, 0.264797), "pos": Vector3(0.117382, 0.680223, -0.663078)},
	"DEF-ear.L.002": {"rot": Quaternion(0.863075, -0.264619, -0.149940, 0.403231), "pos": Vector3(0.132323, 0.703489, -0.648181)},
	"DEF-ear.L.003": {"rot": Quaternion(0.537251, -0.757273, -0.074710, 0.363756), "pos": Vector3(0.134332, 0.678412, -0.612775)},
	"DEF-ear.L.004": {"rot": Quaternion(0.132184, -0.971408, -0.024027, 0.195748), "pos": Vector3(0.116720, 0.645984, -0.618704)},
	"DEF-ear.R": {"rot": Quaternion(0.527568, 0.829237, 0.165183, 0.082170), "pos": Vector3(-0.172101, 0.645228, -0.703191)},
	"DEF-ear.R.001": {"rot": Quaternion(0.780175, 0.542576, 0.279148, -0.137894), "pos": Vector3(-0.174218, 0.687948, -0.723427)},
	"DEF-ear.R.002": {"rot": Quaternion(0.825255, -0.173812, 0.327854, -0.425740), "pos": Vector3(-0.192596, 0.712096, -0.715426)},
	"DEF-ear.R.003": {"rot": Quaternion(0.520399, -0.666084, 0.201264, -0.494984), "pos": Vector3(-0.209653, 0.687525, -0.683966)},
	"DEF-ear.R.004": {"rot": Quaternion(0.129664, -0.910962, 0.075472, -0.384240), "pos": Vector3(-0.192822, 0.654184, -0.682767)},
	"DEF-eye.L": {"rot": Quaternion(0.122359, -0.061094, -0.973175, 0.185006), "pos": Vector3(0.045317, 0.660684, -0.754260)},
	"DEF-eye.R": {"rot": Quaternion(0.071702, -0.002733, -0.979013, 0.190750), "pos": Vector3(-0.073237, 0.663824, -0.778795)},
	"DEF-eye_iris.L": {"rot": Quaternion(0.122359, -0.061094, -0.973175, 0.185006), "pos": Vector3(0.053322, 0.646672, -0.787750)},
	"DEF-eye_iris.R": {"rot": Quaternion(0.071702, -0.002733, -0.979013, 0.190750), "pos": Vector3(-0.068117, 0.649889, -0.812883)},
	"DEF-eye_master.L": {"rot": Quaternion(0.100077, -0.065633, -0.975264, 0.185839), "pos": Vector3(0.045317, 0.660684, -0.754260)},
	"DEF-eye_master.R": {"rot": Quaternion(0.093924, 0.001479, -0.976679, 0.193063), "pos": Vector3(-0.073237, 0.663824, -0.778795)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.173549, -0.953659, -0.190164, -0.155734), "pos": Vector3(0.128524, 0.495116, -0.516809)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.458699, -0.879312, -0.085016, -0.095800), "pos": Vector3(-0.278246, 0.429404, -0.623532)},
	"DEF-f_index.02.L": {"rot": Quaternion(0.211575, -0.942528, -0.187962, -0.177616), "pos": Vector3(0.149701, 0.479266, -0.568793)},
	"DEF-f_index.02.R": {"rot": Quaternion(0.583049, -0.804525, -0.062669, -0.094161), "pos": Vector3(-0.265237, 0.387686, -0.653134)},
	"DEF-f_index.03.L": {"rot": Quaternion(0.365765, -0.894890, -0.163183, -0.196873), "pos": Vector3(0.163068, 0.468556, -0.596127)},
	"DEF-f_index.03.R": {"rot": Quaternion(0.773103, -0.622322, -0.031765, -0.118397), "pos": Vector3(-0.258677, 0.360627, -0.661966)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.154525, -0.970936, -0.127879, -0.130587), "pos": Vector3(0.156035, 0.501661, -0.513330)},
	"DEF-f_middle.01.R": {"rot": Quaternion(0.446791, -0.876246, -0.155732, -0.091202), "pos": Vector3(-0.301229, 0.418436, -0.625363)},
	"DEF-f_middle.02.L": {"rot": Quaternion(0.212446, -0.952390, -0.150078, -0.159050), "pos": Vector3(0.176394, 0.483144, -0.577094)},
	"DEF-f_middle.02.R": {"rot": Quaternion(0.607119, -0.781209, -0.101774, -0.103737), "pos": Vector3(-0.282436, 0.371008, -0.662077)},
	"DEF-f_middle.03.L": {"rot": Quaternion(0.353440, -0.913226, -0.097093, -0.177962), "pos": Vector3(0.187068, 0.472757, -0.602100)},
	"DEF-f_middle.03.R": {"rot": Quaternion(0.803159, -0.575375, -0.094934, -0.121929), "pos": Vector3(-0.274907, 0.346561, -0.668437)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(0.154423, -0.972948, -0.130892, -0.111325), "pos": Vector3(0.193653, 0.513110, -0.497350)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(0.440527, -0.876494, -0.160572, -0.109137), "pos": Vector3(-0.337107, 0.406830, -0.621068)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(0.205874, -0.971885, -0.085858, -0.075387), "pos": Vector3(0.206869, 0.499163, -0.545029)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(0.585151, -0.771207, -0.183755, -0.170504), "pos": Vector3(-0.321624, 0.372533, -0.648427)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(0.343813, -0.935269, -0.038845, -0.074537), "pos": Vector3(0.211018, 0.490335, -0.565637)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(0.773284, -0.572892, -0.166481, -0.214733), "pos": Vector3(-0.311755, 0.355193, -0.653734)},
	"DEF-f_ring.01.L": {"rot": Quaternion(0.148027, -0.973330, -0.136851, -0.109489), "pos": Vector3(0.177212, 0.508108, -0.506229)},
	"DEF-f_ring.01.R": {"rot": Quaternion(0.433557, -0.880433, -0.156890, -0.110685), "pos": Vector3(-0.320880, 0.411507, -0.624231)},
	"DEF-f_ring.02.L": {"rot": Quaternion(0.197957, -0.965415, -0.129354, -0.109788), "pos": Vector3(0.194930, 0.490078, -0.571331)},
	"DEF-f_ring.02.R": {"rot": Quaternion(0.584554, -0.786742, -0.137225, -0.143190), "pos": Vector3(-0.299961, 0.365448, -0.662127)},
	"DEF-f_ring.03.L": {"rot": Quaternion(0.339591, -0.930841, -0.047097, -0.126471), "pos": Vector3(0.202179, 0.480337, -0.596045)},
	"DEF-f_ring.03.R": {"rot": Quaternion(0.786626, -0.577223, -0.151715, -0.158166), "pos": Vector3(-0.290343, 0.343494, -0.668999)},
	"DEF-foot.L": {"rot": Quaternion(0.362751, -0.931508, -0.025888, -0.005812), "pos": Vector3(0.602965, 0.032667, 0.720814)},
	"DEF-foot.R": {"rot": Quaternion(0.293266, -0.956013, 0.000950, 0.005713), "pos": Vector3(-0.151263, 0.167835, 0.523261)},
	"DEF-forearm.L": {"rot": Quaternion(0.058794, -0.005355, 0.885891, -0.460121), "pos": Vector3(0.142969, 0.680399, -0.290368)},
	"DEF-forearm.L.001": {"rot": Quaternion(0.216596, -0.349718, 0.816210, -0.405691), "pos": Vector3(0.129453, 0.598643, -0.349584)},
	"DEF-forearm.R": {"rot": Quaternion(0.430071, -0.364615, -0.762179, 0.318084), "pos": Vector3(-0.392944, 0.629691, -0.490224)},
	"DEF-forearm.R.001": {"rot": Quaternion(0.453508, -0.423924, -0.731079, 0.283096), "pos": Vector3(-0.357157, 0.562287, -0.526375)},
	"DEF-forehead.L": {"rot": Quaternion(0.583341, -0.502366, -0.307126, 0.559478), "pos": Vector3(0.045321, 0.725956, -0.864520)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.586424, -0.599856, -0.258752, 0.478881), "pos": Vector3(0.089853, 0.733557, -0.841092)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.783096, -0.556232, -0.059517, 0.271708), "pos": Vector3(0.133937, 0.751822, -0.773592)},
	"DEF-forehead.R": {"rot": Quaternion(0.523719, -0.370967, 0.431487, -0.633973), "pos": Vector3(-0.026518, 0.727859, -0.879388)},
	"DEF-forehead.R.001": {"rot": Quaternion(0.534403, -0.483939, 0.387285, -0.574653), "pos": Vector3(-0.076194, 0.737956, -0.875457)},
	"DEF-forehead.R.002": {"rot": Quaternion(0.761774, -0.488219, 0.230769, -0.357895), "pos": Vector3(-0.142257, 0.759138, -0.830752)},
	"DEF-hand.L": {"rot": Quaternion(0.027030, 0.796865, -0.566596, 0.207952), "pos": Vector3(0.115938, 0.516888, -0.408799)},
	"DEF-hand.R": {"rot": Quaternion(0.370994, -0.543028, -0.700638, 0.276749), "pos": Vector3(-0.321370, 0.494883, -0.562526)},
	"DEF-jaw": {"rot": Quaternion(0.251369, -0.962473, 0.038282, -0.094833), "pos": Vector3(-0.036043, 0.515007, -0.678053)},
	"DEF-jaw.L": {"rot": Quaternion(0.798016, -0.555633, 0.227695, 0.050978), "pos": Vector3(0.109967, 0.659392, -0.667641)},
	"DEF-jaw.L.001": {"rot": Quaternion(0.546474, -0.754209, 0.357373, 0.069417), "pos": Vector3(0.080253, 0.598347, -0.647947)},
	"DEF-jaw.R": {"rot": Quaternion(0.828597, -0.539647, -0.047441, -0.141273), "pos": Vector3(-0.166686, 0.666720, -0.724896)},
	"DEF-jaw.R.001": {"rot": Quaternion(0.608965, -0.733723, -0.219999, -0.205943), "pos": Vector3(-0.150301, 0.604454, -0.695662)},
	"DEF-jaw_master": {"rot": Quaternion(0.630623, -0.769219, 0.074481, -0.071205), "pos": Vector3(-0.028360, 0.663056, -0.696269)},
	"DEF-lid.B.L": {"rot": Quaternion(0.790755, -0.425884, -0.413152, -0.150446), "pos": Vector3(0.032302, 0.639859, -0.794131)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.768954, -0.323076, -0.485879, -0.261254), "pos": Vector3(0.040299, 0.634249, -0.791098)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.734343, -0.093905, -0.510316, -0.437607), "pos": Vector3(0.052590, 0.630994, -0.786808)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.520610, 0.064898, -0.712730, -0.465584), "pos": Vector3(0.065414, 0.635746, -0.779687)},
	"DEF-lid.B.R": {"rot": Quaternion(0.686925, -0.436586, 0.575164, 0.081932), "pos": Vector3(-0.046674, 0.641951, -0.810475)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.648024, -0.356395, 0.639292, 0.210603), "pos": Vector3(-0.055489, 0.636786, -0.810922)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.604617, -0.166971, 0.650270, 0.428610), "pos": Vector3(-0.068617, 0.634205, -0.811893)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.353780, -0.011868, 0.801189, 0.482488), "pos": Vector3(-0.082938, 0.639676, -0.810390)},
	"DEF-lid.T.L": {"rot": Quaternion(0.046210, 0.404101, -0.823561, -0.395366), "pos": Vector3(0.074010, 0.644956, -0.779986)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.297625, -0.549770, 0.704600, 0.335725), "pos": Vector3(0.071078, 0.653217, -0.788190)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.509539, -0.570198, 0.544708, 0.344294), "pos": Vector3(0.057298, 0.655759, -0.798630)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.779382, -0.506225, 0.252980, 0.268888), "pos": Vector3(0.046051, 0.653318, -0.801530)},
	"DEF-lid.T.R": {"rot": Quaternion(0.131229, -0.337290, -0.805147, -0.469843), "pos": Vector3(-0.090235, 0.649307, -0.813978)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.442315, -0.488855, -0.615501, -0.431899), "pos": Vector3(-0.083895, 0.657322, -0.820263)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.617754, -0.502968, -0.415660, -0.438897), "pos": Vector3(-0.067019, 0.659052, -0.824358)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.821124, -0.447957, -0.077249, -0.345140), "pos": Vector3(-0.055685, 0.656013, -0.822586)},
	"DEF-lip.B.L": {"rot": Quaternion(0.801872, 0.253551, -0.520434, 0.147854), "pos": Vector3(-0.012210, 0.520848, -0.793411)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.845152, 0.357085, -0.388792, 0.083962), "pos": Vector3(0.005364, 0.525723, -0.787028)},
	"DEF-lip.B.R": {"rot": Quaternion(0.683925, 0.291623, 0.664765, -0.072733), "pos": Vector3(-0.012210, 0.520848, -0.793411)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.751202, 0.376674, 0.541916, 0.011841), "pos": Vector3(-0.030592, 0.526676, -0.794470)},
	"DEF-lip.T.L": {"rot": Quaternion(0.872264, 0.083899, -0.455224, 0.157755), "pos": Vector3(-0.008762, 0.534807, -0.808395)},
	"DEF-lip.T.L.001": {"rot": Quaternion(0.954098, 0.075906, -0.282009, 0.066383), "pos": Vector3(0.008213, 0.534864, -0.796572)},
	"DEF-lip.T.R": {"rot": Quaternion(0.766261, 0.125821, 0.619538, -0.114831), "pos": Vector3(-0.008762, 0.534807, -0.808395)},
	"DEF-lip.T.R.001": {"rot": Quaternion(0.878959, 0.095051, 0.466667, -0.024854), "pos": Vector3(-0.028982, 0.535849, -0.804270)},
	"DEF-nose": {"rot": Quaternion(0.698618, -0.708148, 0.080543, -0.063021), "pos": Vector3(-0.001188, 0.634161, -0.832400)},
	"DEF-nose.001": {"rot": Quaternion(0.589661, -0.801150, 0.070656, -0.073937), "pos": Vector3(-0.001875, 0.604740, -0.832870)},
	"DEF-nose.002": {"rot": Quaternion(0.942682, -0.317633, 0.100296, -0.019994), "pos": Vector3(-0.000500, 0.567058, -0.844463)},
	"DEF-nose.003": {"rot": Quaternion(0.992692, -0.064063, 0.102061, 0.006518), "pos": Vector3(-0.004112, 0.554675, -0.828473)},
	"DEF-nose.004": {"rot": Quaternion(0.783729, -0.612626, 0.087966, -0.052162), "pos": Vector3(-0.007358, 0.552660, -0.812919)},
	"DEF-nose.L": {"rot": Quaternion(0.181275, -0.043592, 0.634569, -0.750041), "pos": Vector3(0.021431, 0.610324, -0.810184)},
	"DEF-nose.L.001": {"rot": Quaternion(0.155997, 0.155999, 0.974541, 0.039985), "pos": Vector3(0.013068, 0.561194, -0.800498)},
	"DEF-nose.R": {"rot": Quaternion(0.286022, -0.210544, -0.583581, 0.730271), "pos": Vector3(-0.031895, 0.611737, -0.821220)},
	"DEF-nose.R.001": {"rot": Quaternion(0.350432, 0.135449, -0.926735, -0.003610), "pos": Vector3(-0.030546, 0.562350, -0.809524)},
	"DEF-palm.01.L": {"rot": Quaternion(0.102876, -0.969003, -0.203989, -0.094013), "pos": Vector3(0.110847, 0.508788, -0.438234)},
	"DEF-palm.01.R": {"rot": Quaternion(0.408425, -0.896781, -0.103209, -0.135352), "pos": Vector3(-0.302900, 0.481030, -0.578047)},
	"DEF-palm.02.L": {"rot": Quaternion(0.138034, -0.953239, -0.209336, -0.168703), "pos": Vector3(0.124763, 0.517020, -0.438423)},
	"DEF-palm.02.R": {"rot": Quaternion(0.458590, -0.882523, -0.064955, -0.081423), "pos": Vector3(-0.315928, 0.476822, -0.582922)},
	"DEF-palm.03.L": {"rot": Quaternion(0.135620, -0.951160, -0.165539, -0.222484), "pos": Vector3(0.137398, 0.523011, -0.433970)},
	"DEF-palm.03.R": {"rot": Quaternion(0.479159, -0.873327, -0.085684, -0.019106), "pos": Vector3(-0.328859, 0.474247, -0.583314)},
	"DEF-palm.04.L": {"rot": Quaternion(0.153203, -0.932908, -0.218697, -0.241626), "pos": Vector3(0.149395, 0.527844, -0.427332)},
	"DEF-palm.04.R": {"rot": Quaternion(0.488673, -0.871814, -0.024644, -0.023077), "pos": Vector3(-0.341674, 0.472410, -0.581535)},
	"DEF-pelvis.L": {"rot": Quaternion(0.036527, -0.157838, 0.938498, -0.304917), "pos": Vector3(-0.038532, 0.387546, 0.011409)},
	"DEF-pelvis.R": {"rot": Quaternion(0.319095, 0.355822, 0.809793, -0.340300), "pos": Vector3(-0.038532, 0.387547, 0.011409)},
	"DEF-shin.L": {"rot": Quaternion(0.930039, 0.020585, -0.228477, -0.287056), "pos": Vector3(0.409042, -0.046870, 0.300858)},
	"DEF-shin.L.001": {"rot": Quaternion(0.893924, -0.004017, -0.229368, -0.385063), "pos": Vector3(0.506003, -0.007102, 0.510836)},
	"DEF-shin.R": {"rot": Quaternion(0.677625, 0.333169, -0.479358, 0.447258), "pos": Vector3(-0.576353, 0.157637, 0.380425)},
	"DEF-shin.R.001": {"rot": Quaternion(0.811818, 0.004732, -0.583749, -0.012892), "pos": Vector3(-0.363808, 0.162736, 0.451843)},
	"DEF-shoulder.L": {"rot": Quaternion(0.602776, 0.390549, -0.499970, 0.483903), "pos": Vector3(-0.026184, 0.560229, -0.524094)},
	"DEF-shoulder.R": {"rot": Quaternion(0.499970, 0.483903, 0.602776, -0.390549), "pos": Vector3(-0.102500, 0.617121, -0.568411)},
	"DEF-spine": {"rot": Quaternion(0.114387, -0.972184, 0.137628, 0.151104), "pos": Vector3(-0.038532, 0.387546, 0.011409)},
	"DEF-spine.001": {"rot": Quaternion(0.280703, 0.939634, -0.195669, 0.002631), "pos": Vector3(-0.097754, 0.354627, -0.157571)},
	"DEF-spine.002": {"rot": Quaternion(0.272272, 0.951349, -0.135216, -0.050205), "pos": Vector3(-0.075335, 0.457453, -0.322064)},
	"DEF-spine.003": {"rot": Quaternion(0.252475, 0.962137, 0.019089, 0.100914), "pos": Vector3(-0.078728, 0.529104, -0.435197)},
	"DEF-spine.004": {"rot": Quaternion(0.345250, 0.933588, -0.089869, 0.033757), "pos": Vector3(-0.057697, 0.587562, -0.537632)},
	"DEF-spine.005": {"rot": Quaternion(0.392074, 0.913929, 0.039016, 0.097415), "pos": Vector3(-0.050311, 0.630316, -0.586610)},
	"DEF-spine.006": {"rot": Quaternion(0.538297, 0.836527, 0.043890, 0.092372), "pos": Vector3(-0.041671, 0.678278, -0.629437)},
	"DEF-teeth.B": {"rot": Quaternion(0.976528, 0.189593, 0.097040, 0.032102), "pos": Vector3(-0.014231, 0.526580, -0.782818)},
	"DEF-teeth.T": {"rot": Quaternion(0.976528, 0.189593, 0.097040, 0.032102), "pos": Vector3(-0.009914, 0.553038, -0.800416)},
	"DEF-temple.L": {"rot": Quaternion(0.842372, -0.512492, 0.165571, 0.018642), "pos": Vector3(0.132778, 0.725004, -0.699777)},
	"DEF-temple.R": {"rot": Quaternion(0.858648, -0.502318, 0.021213, -0.099755), "pos": Vector3(-0.171611, 0.733067, -0.762772)},
	"DEF-thigh.L": {"rot": Quaternion(0.875845, -0.226702, -0.344232, 0.251008), "pos": Vector3(0.134830, 0.272601, -0.069230)},
	"DEF-thigh.L.001": {"rot": Quaternion(0.910429, -0.302199, -0.280296, 0.035072), "pos": Vector3(0.271936, 0.112865, 0.115814)},
	"DEF-thigh.R": {"rot": Quaternion(0.829347, -0.328784, 0.261640, 0.368280), "pos": Vector3(-0.175321, 0.366791, -0.003255)},
	"DEF-thigh.R.001": {"rot": Quaternion(0.753175, -0.369071, 0.200848, 0.506136), "pos": Vector3(-0.375837, 0.262214, 0.188585)},
	"DEF-thumb.01.L": {"rot": Quaternion(0.072127, -0.547074, -0.818408, 0.160360), "pos": Vector3(0.127846, 0.488422, -0.435802)},
	"DEF-thumb.01.R": {"rot": Quaternion(0.106744, -0.687750, 0.485559, -0.528997), "pos": Vector3(-0.302788, 0.473359, -0.565538)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.178200, -0.495529, -0.847042, -0.072216), "pos": Vector3(0.122219, 0.454924, -0.527863)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.210886, -0.668096, 0.581665, -0.413329), "pos": Vector3(-0.247363, 0.414686, -0.602627)},
	"DEF-thumb.03.L": {"rot": Quaternion(0.219204, -0.486260, -0.825285, -0.185484), "pos": Vector3(0.135495, 0.452995, -0.560779)},
	"DEF-thumb.03.R": {"rot": Quaternion(0.234565, -0.677574, 0.589744, -0.371583), "pos": Vector3(-0.237491, 0.390158, -0.620940)},
	"DEF-toe.L": {"rot": Quaternion(0.007132, -0.005534, 0.997539, 0.069533), "pos": Vector3(0.607071, -0.061012, 0.618642)},
	"DEF-toe.R": {"rot": Quaternion(0.005251, 0.002021, 0.993919, -0.109966), "pos": Vector3(-0.152790, 0.093282, 0.413180)},
	"DEF-tongue": {"rot": Quaternion(0.950956, 0.291932, 0.093126, 0.042268), "pos": Vector3(-0.016305, 0.537005, -0.771361)},
	"DEF-tongue.001": {"rot": Quaternion(0.987879, 0.116772, 0.099193, 0.024893), "pos": Vector3(-0.020262, 0.551681, -0.750180)},
	"DEF-tongue.002": {"rot": Quaternion(0.964873, -0.241996, 0.101563, -0.011990), "pos": Vector3(-0.026817, 0.559835, -0.717185)},
	"DEF-upper_arm.L": {"rot": Quaternion(0.214266, 0.122031, 0.211116, 0.945848), "pos": Vector3(0.116194, 0.596289, -0.465126)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(0.169975, 0.110164, 0.216720, 0.954990), "pos": Vector3(0.129582, 0.638344, -0.377747)},
	"DEF-upper_arm.R": {"rot": Quaternion(0.123697, 0.543560, 0.019489, -0.829977), "pos": Vector3(-0.236987, 0.612271, -0.559476)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(0.128730, 0.543536, 0.022808, -0.829142), "pos": Vector3(-0.314965, 0.620981, -0.524850)},
}

## Postura base da pose: {osso: {"rot": Quaternion, "pos": Vector3}} em
## espaco do esqueleto. O palco converte para pose local (via matriz de
## mundo -> pose local, usando a hierarquia do Godot) e aplica com
## set_bone_pose_rotation/position.
func base_pose() -> Dictionary:
	return BASE_POSE
func frame_for_time(seconds: float) -> float:
	return FOCUS_START_FRAME + seconds * FPS


## A partir de 694 o corpo congela; só o fluido anima.
func is_frozen(frame: float) -> bool:
	return frame >= FROZEN_FROM_FRAME


## A ejaculação (`cum.001`) começa em 722.
func is_ejaculating(frame: float) -> bool:
	return frame >= FLUID_START_FRAME


## Frame efetivo de cada canal (congela no fim da sua ação).
func _penis_frame(frame: float) -> float:
	return clampf(frame, FOCUS_START_FRAME, ACTION_END_PENIS_FRAME)


func _mouth_frame(frame: float) -> float:
	return clampf(frame, FOCUS_START_FRAME, ACTION_END_CHARACTER_FRAME)


## Fase do vaivém (0..1): 0 em f635 (retirado), 0,5 em f670 (introduzido).
func stroke_phase(frame: float) -> float:
	return fposmod(_penis_frame(frame) - 635.0, STROKE_PERIOD_FRAMES) / STROKE_PERIOD_FRAMES


## Fração de abertura da boca (0 = mais fechada, 1 = mais aberta).
## A boca acompanha o vaivém: mais aberta na introdução (f670), mais
## fechada na retirada (f635).
func jaw_fraction(frame: float) -> float:
	var phase := fposmod(_mouth_frame(frame) - 635.0, STROKE_PERIOD_FRAMES) / STROKE_PERIOD_FRAMES
	return 0.5 * (1.0 - cos(TAU * phase))


## Abertura do maxilar em graus, acima da linha de base fechada
## (faixa medida: ~10°).
func jaw_angle_deg(frame: float) -> float:
	return JAW_OPEN_DEG * jaw_fraction(frame)


## Balanço da haste em graus (faixa medida: ~6°), em fase com o vaivém.
func shaft_swing_deg(frame: float) -> float:
	return SHAFT_SWING_DEG * 0.5 * (1.0 - cos(TAU * stroke_phase(frame)))


## Extensão vertical dos lábios em mm (28,3 fechada → 35,3 aberta).
## Congelada, a boca segura 30,5 mm (valor medido em f722).
func lip_gap_mm(frame: float) -> float:
	if is_frozen(frame):
		return LIP_GAP_HELD_MM
	return LIP_GAP_CLOSED_MM + (LIP_GAP_OPEN_MM - LIP_GAP_CLOSED_MM) * jaw_fraction(frame)


## Deslocamento da ponta da peça em mm ao longo do vaivém (0 → 99).
func thrust_mm(frame: float) -> float:
	return THRUST_MM * 0.5 * (1.0 - cos(TAU * stroke_phase(frame)))


## Abertura da boca na escala `oral_gape` do jogo: 0,62 (fechada,
## mínimo engajado) a 1,0 (aberta). Mapeia a fração medida do maxilar
## para a banda que `_oral_jaw` usa.
func mouth_gape(frame: float) -> float:
	return ORAL_GAPE_MIN + (1.0 - ORAL_GAPE_MIN) * jaw_fraction(frame)


## Quantidade de fluido (0..1): zero antes de 722, cresce até 775.
## No source o fluido é o Grease Pencil `cum.001`; o visual no jogo
## pertence ao trabalho de fluido — a pose só define o estado.
func fluid_amount(frame: float) -> float:
	if frame < FLUID_START_FRAME:
		return 0.0
	return smoothstep(0.0, 1.0, clampf((frame - FLUID_START_FRAME) / float(FLUID_END_FRAME - FLUID_START_FRAME), 0.0, 1.0))


func describe() -> String:
	return "blow: oral frontal (f630-775), boca por osso ~10 deg, vaivem 99 mm, fluido de f722, saco sem contracao"
