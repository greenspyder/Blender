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
## Postura base medida no Blender (frame 660, meio do foco 630-690),
## Delta sobre o repouso do GLB (tentativa delta): a malha do GLB e a forma do frame 2; a pose absoluta aplicava a deformacao duas vezes.
## no espaco do esqueleto Godot (rot como Quaternion, pos como Vector3).
## Conversao CORRIGIDA: local = G[pai Godot]^-1 * G[osso], com o offset
## de cena removido so por translacao e a raiz Godot em repouso como pai
## do DEF-spine; um unico frame (nao media) para a hierarquia ficar
## consistente; ordem (w,x,y,z) do construtor mathutils corrigida.
## O palco aplica antes do movimento; a mandibula soma POR CIMA desta
## postura (nao por cima da T-pose).
const BASE_POSE := {
	"DEF-ass.L": {"rot": Quaternion(0.869581, 0.130001, -0.089785, -0.467832), "pos": Vector3(0.173607, 0.029768, 0.037194), "scale": Vector3(0.845459, 0.854517, 0.853935)},
	"DEF-ass.R": {"rot": Quaternion(0.906772, -0.089350, 0.410617, -0.034269), "pos": Vector3(-0.094310, 0.048996, 0.039672), "scale": Vector3(0.850441, 0.854539, 0.848950)},
	"DEF-breast.L": {"rot": Quaternion(0.063822, 0.651809, 0.755001, -0.032325), "pos": Vector3(0.090745, 0.064842, -0.125193), "scale": Vector3(1.130660, 1.139736, 1.140299)},
	"DEF-breast.R": {"rot": Quaternion(0.099846, 0.620929, 0.772665, 0.086409), "pos": Vector3(-0.102811, 0.053157, -0.088279), "scale": Vector3(1.098913, 1.107542, 1.124121)},
	"DEF-brow.B.L": {"rot": Quaternion(0.041210, 0.563886, 0.506382, 0.651085), "pos": Vector3(0.123331, 0.069158, 0.144625), "scale": Vector3(0.999993, 1.000014, 0.999993)},
	"DEF-brow.B.L.001": {"rot": Quaternion(-0.229546, 0.003132, 0.013940, 0.973193), "pos": Vector3(0.000001, 0.034678, -0.000000), "scale": Vector3(1.000009, 0.999986, 1.000005)},
	"DEF-brow.B.L.002": {"rot": Quaternion(-0.258750, 0.007959, 0.051258, 0.964550), "pos": Vector3(-0.000001, 0.035310, -0.000000), "scale": Vector3(0.999997, 1.000004, 0.999999)},
	"DEF-brow.B.L.003": {"rot": Quaternion(-0.197361, 0.004239, 0.070549, 0.977780), "pos": Vector3(0.000000, 0.020230, 0.000002), "scale": Vector3(0.999999, 1.000003, 0.999998)},
	"DEF-brow.B.L.004": {"rot": Quaternion(-0.432921, 0.111877, 0.894434, 0.007150), "pos": Vector3(0.032512, 0.073462, 0.181928), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R": {"rot": Quaternion(0.041211, -0.563887, -0.506382, 0.651084), "pos": Vector3(-0.123333, 0.069158, 0.144624), "scale": Vector3(0.999995, 1.000010, 0.999994)},
	"DEF-brow.B.R.001": {"rot": Quaternion(-0.229546, -0.003131, -0.013935, 0.973193), "pos": Vector3(0.000001, 0.034678, -0.000001), "scale": Vector3(1.000006, 0.999991, 1.000003)},
	"DEF-brow.B.R.002": {"rot": Quaternion(-0.258752, -0.007960, -0.051264, 0.964550), "pos": Vector3(-0.000000, 0.035311, -0.000000), "scale": Vector3(1.000000, 0.999999, 1.000001)},
	"DEF-brow.B.R.003": {"rot": Quaternion(-0.197359, -0.004238, -0.070547, 0.977780), "pos": Vector3(-0.000000, 0.020229, 0.000001), "scale": Vector3(0.999991, 1.000016, 0.999992)},
	"DEF-brow.B.R.004": {"rot": Quaternion(0.432921, 0.111878, 0.894433, -0.007149), "pos": Vector3(-0.032514, 0.073462, 0.181928), "scale": Vector3(0.999999, 1.000000, 0.999999)},
	"DEF-brow.T.L": {"rot": Quaternion(-0.051945, -0.390876, -0.016592, 0.918826), "pos": Vector3(0.126826, 0.033004, 0.129647), "scale": Vector3(1.000000, 0.999998, 1.000001)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.646071, -0.312789, 0.189591, 0.669933), "pos": Vector3(0.131749, 0.101829, 0.123936), "scale": Vector3(0.999999, 1.000001, 0.999999)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.220143, -0.002707, 0.256120, 0.941240), "pos": Vector3(0.000000, 0.087774, -0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.L.003": {"rot": Quaternion(0.791850, -0.218505, 0.554801, 0.132009), "pos": Vector3(0.030207, 0.097742, 0.200899), "scale": Vector3(1.000001, 0.999998, 1.000001)},
	"DEF-brow.T.R": {"rot": Quaternion(-0.051945, 0.390876, 0.016592, 0.918827), "pos": Vector3(-0.126828, 0.033004, 0.129647), "scale": Vector3(1.000001, 0.999998, 1.000001)},
	"DEF-brow.T.R.001": {"rot": Quaternion(0.646071, 0.312788, -0.189591, 0.669933), "pos": Vector3(-0.131750, 0.101829, 0.123936), "scale": Vector3(1.000000, 1.000001, 0.999999)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.220143, 0.002708, -0.256121, 0.941239), "pos": Vector3(-0.000001, 0.087774, -0.000000), "scale": Vector3(0.999998, 1.000004, 0.999998)},
	"DEF-brow.T.R.003": {"rot": Quaternion(0.791850, 0.218505, -0.554800, 0.132009), "pos": Vector3(-0.030208, 0.097743, 0.200899), "scale": Vector3(1.000000, 0.999998, 1.000001)},
	"DEF-cheek.B.L": {"rot": Quaternion(-0.564690, -0.295365, -0.342805, 0.690195), "pos": Vector3(0.033814, -0.059401, 0.194184), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.652891, 0.000207, 0.079146, 0.753306), "pos": Vector3(-0.000000, 0.113510, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.B.R": {"rot": Quaternion(-0.564690, 0.295365, 0.342805, 0.690195), "pos": Vector3(-0.033817, -0.059401, 0.194184), "scale": Vector3(1.000000, 1.000000, 0.999999)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.652891, -0.000206, -0.079146, 0.753306), "pos": Vector3(0.000000, 0.113509, 0.000000), "scale": Vector3(1.000001, 1.000000, 1.000000)},
	"DEF-cheek.T.L": {"rot": Quaternion(0.809958, -0.361995, -0.417362, 0.196815), "pos": Vector3(0.126826, 0.033004, 0.129647), "scale": Vector3(1.000000, 0.999998, 1.000001)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.367914, 0.008668, 0.499024, 0.784563), "pos": Vector3(0.000001, 0.074058, 0.000000), "scale": Vector3(1.000001, 0.999998, 1.000001)},
	"DEF-cheek.T.R": {"rot": Quaternion(0.809958, 0.361994, 0.417362, 0.196815), "pos": Vector3(-0.126828, 0.033004, 0.129647), "scale": Vector3(1.000001, 0.999997, 1.000001)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.367914, -0.008668, -0.499025, 0.784562), "pos": Vector3(0.000001, 0.074057, -0.000001), "scale": Vector3(1.000002, 0.999996, 1.000001)},
	"DEF-chin": {"rot": Quaternion(-0.680291, 0.000000, 0.000000, 0.732942), "pos": Vector3(0.000000, 0.178152, -0.000000), "scale": Vector3(0.999992, 1.000016, 0.999992)},
	"DEF-chin.001": {"rot": Quaternion(-0.531577, -0.000000, -0.000000, 0.847010), "pos": Vector3(0.000000, 0.022958, 0.000000), "scale": Vector3(1.000009, 1.000002, 0.999989)},
	"DEF-chin.L": {"rot": Quaternion(-0.487965, 0.002501, 0.271545, 0.829547), "pos": Vector3(-0.000000, 0.088359, -0.000001), "scale": Vector3(0.999999, 1.000001, 0.999999)},
	"DEF-chin.R": {"rot": Quaternion(-0.487965, -0.002500, -0.271545, 0.829547), "pos": Vector3(-0.000000, 0.088359, -0.000001), "scale": Vector3(0.999999, 1.000001, 0.999999)},
	"DEF-ear.L": {"rot": Quaternion(-0.008924, -0.100294, -0.076266, 0.991990), "pos": Vector3(0.136241, -0.013793, 0.054824), "scale": Vector3(0.999999, 1.000000, 1.000000)},
	"DEF-ear.L.001": {"rot": Quaternion(-0.404866, -0.002722, -0.173841, 0.897695), "pos": Vector3(0.000000, 0.045571, -0.000001), "scale": Vector3(1.000001, 0.999999, 1.000001)},
	"DEF-ear.L.002": {"rot": Quaternion(0.873736, 0.008433, 0.371872, -0.313410), "pos": Vector3(0.009499, 0.064059, -0.021941), "scale": Vector3(1.000004, 0.999993, 1.000004)},
	"DEF-ear.L.003": {"rot": Quaternion(-0.535832, 0.003536, -0.193025, 0.821957), "pos": Vector3(-0.000000, 0.041812, 0.000000), "scale": Vector3(0.999993, 1.000006, 1.000001)},
	"DEF-ear.L.004": {"rot": Quaternion(0.660273, 0.002945, 0.261801, 0.703911), "pos": Vector3(0.010692, 0.000264, -0.027301), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R": {"rot": Quaternion(-0.008924, 0.100293, 0.076266, 0.991991), "pos": Vector3(-0.136242, -0.013793, 0.054823), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-ear.R.001": {"rot": Quaternion(-0.404867, 0.002722, 0.173842, 0.897694), "pos": Vector3(0.000000, 0.045571, -0.000000), "scale": Vector3(1.000001, 0.999999, 1.000001)},
	"DEF-ear.R.002": {"rot": Quaternion(0.873736, -0.008434, -0.371872, -0.313409), "pos": Vector3(-0.009500, 0.064059, -0.021941), "scale": Vector3(1.000002, 0.999995, 1.000002)},
	"DEF-ear.R.003": {"rot": Quaternion(-0.535835, -0.003538, 0.193023, 0.821956), "pos": Vector3(0.000001, 0.041813, -0.000000), "scale": Vector3(0.999997, 1.000003, 1.000001)},
	"DEF-ear.R.004": {"rot": Quaternion(0.660273, -0.002945, -0.261801, 0.703911), "pos": Vector3(-0.010693, 0.000265, -0.027301), "scale": Vector3(0.999999, 1.000001, 1.000000)},
	"DEF-eye.L": {"rot": Quaternion(0.037602, 0.722383, 0.690388, 0.010679), "pos": Vector3(0.058227, 0.042088, 0.128847), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye.R": {"rot": Quaternion(-0.037602, 0.722383, 0.690388, -0.010679), "pos": Vector3(-0.058229, 0.042088, 0.128847), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_iris.L": {"rot": Quaternion(0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, 0.035797, 0.000000), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-eye_iris.R": {"rot": Quaternion(0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000001, 0.035797, -0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_master.L": {"rot": Quaternion(-0.002291, 0.000002, -0.022724, 0.999739), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-eye_master.R": {"rot": Quaternion(-0.002291, -0.000001, 0.022724, 0.999739), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.083950, -0.009972, -0.045412, 0.995385), "pos": Vector3(-0.000689, 0.070383, 0.000182), "scale": Vector3(1.000000, 0.999746, 1.000249)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.050600, 0.008447, 0.045725, 0.997636), "pos": Vector3(0.000721, 0.070064, 0.000530), "scale": Vector3(1.000000, 0.999628, 1.000369)},
	"DEF-f_index.02.L": {"rot": Quaternion(0.042701, 0.002142, -0.014987, 0.998973), "pos": Vector3(0.000000, 0.050260, -0.000002), "scale": Vector3(0.999999, 1.000682, 0.999324)},
	"DEF-f_index.02.R": {"rot": Quaternion(0.145648, -0.000628, 0.015100, 0.989221), "pos": Vector3(-0.000000, 0.050606, -0.000005), "scale": Vector3(0.999998, 1.001316, 0.998691)},
	"DEF-f_index.03.L": {"rot": Quaternion(0.163428, 0.008911, 0.007613, 0.986486), "pos": Vector3(0.000000, 0.027773, -0.000003), "scale": Vector3(1.000005, 1.001729, 0.998267)},
	"DEF-f_index.03.R": {"rot": Quaternion(0.263565, -0.009681, -0.006726, 0.964569), "pos": Vector3(-0.000001, 0.027964, -0.000008), "scale": Vector3(1.000006, 1.003909, 0.996100)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.019040, -0.073308, 0.054015, 0.995663), "pos": Vector3(0.000120, 0.071178, -0.000474), "scale": Vector3(1.000000, 0.999889, 1.000109)},
	"DEF-f_middle.01.R": {"rot": Quaternion(-0.014291, 0.075076, -0.051538, 0.995743), "pos": Vector3(-0.000234, 0.070614, -0.000842), "scale": Vector3(0.999999, 0.999879, 1.000121)},
	"DEF-f_middle.02.L": {"rot": Quaternion(0.059845, 0.027090, -0.026080, 0.997499), "pos": Vector3(-0.000001, 0.059836, -0.000003), "scale": Vector3(1.000005, 1.000221, 0.999779)},
	"DEF-f_middle.02.R": {"rot": Quaternion(0.189821, -0.023459, 0.029426, 0.981097), "pos": Vector3(0.000001, 0.060248, -0.000005), "scale": Vector3(1.000008, 1.000857, 0.999135)},
	"DEF-f_middle.03.L": {"rot": Quaternion(0.153866, -0.026177, 0.008175, 0.987711), "pos": Vector3(0.000000, 0.025068, -0.000004), "scale": Vector3(1.000010, 1.001213, 0.998777)},
	"DEF-f_middle.03.R": {"rot": Quaternion(0.280676, 0.024897, -0.011461, 0.959411), "pos": Vector3(-0.000000, 0.025239, -0.000008), "scale": Vector3(1.000019, 1.003986, 0.996016)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(-0.012275, -0.070413, 0.144952, 0.986854), "pos": Vector3(0.000755, 0.072485, 0.000003), "scale": Vector3(1.000001, 0.999953, 1.000046)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(-0.045277, 0.075222, -0.142532, 0.985889), "pos": Vector3(-0.000364, 0.073538, 0.000521), "scale": Vector3(1.000000, 0.999987, 1.000015)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(0.050532, -0.032400, 0.048536, 0.997016), "pos": Vector3(0.000001, 0.044285, -0.000003), "scale": Vector3(0.999968, 1.000067, 0.999968)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(0.180466, 0.025976, -0.052267, 0.981848), "pos": Vector3(-0.000001, 0.044588, -0.000006), "scale": Vector3(0.999946, 1.000527, 0.999521)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(0.145072, -0.031973, 0.019588, 0.988710), "pos": Vector3(0.000000, 0.019636, -0.000004), "scale": Vector3(1.000086, 1.000866, 0.999051)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(0.272206, 0.029315, -0.023245, 0.961511), "pos": Vector3(-0.000001, 0.019769, -0.000008), "scale": Vector3(1.000161, 1.003125, 0.996730)},
	"DEF-f_ring.01.L": {"rot": Quaternion(-0.003529, -0.012873, 0.118353, 0.992882), "pos": Vector3(0.000652, 0.072231, -0.000250), "scale": Vector3(1.000000, 0.999952, 1.000047)},
	"DEF-f_ring.01.R": {"rot": Quaternion(-0.036744, 0.016825, -0.117869, 0.992206), "pos": Vector3(-0.000658, 0.072210, -0.000307), "scale": Vector3(1.000000, 0.999985, 1.000014)},
	"DEF-f_ring.02.L": {"rot": Quaternion(0.050632, -0.000791, 0.006785, 0.998694), "pos": Vector3(-0.000000, 0.060166, -0.000003), "scale": Vector3(0.999999, 0.999952, 1.000050)},
	"DEF-f_ring.02.R": {"rot": Quaternion(0.180841, 0.000006, -0.006774, 0.983489), "pos": Vector3(0.000000, 0.060582, -0.000006), "scale": Vector3(0.999998, 1.000396, 0.999608)},
	"DEF-f_ring.03.L": {"rot": Quaternion(0.154769, -0.062693, 0.014703, 0.985850), "pos": Vector3(0.000001, 0.023721, -0.000004), "scale": Vector3(1.000110, 1.001000, 0.998890)},
	"DEF-f_ring.03.R": {"rot": Quaternion(0.281431, 0.060332, -0.022522, 0.957418), "pos": Vector3(-0.000002, 0.023882, -0.000008), "scale": Vector3(1.000197, 1.003513, 0.996302)},
	"DEF-foot.L": {"rot": Quaternion(0.839746, 0.079203, -0.418685, -0.336536), "pos": Vector3(0.000000, 0.238057, 0.000000), "scale": Vector3(0.965890, 1.069196, 0.973179)},
	"DEF-foot.R": {"rot": Quaternion(0.781754, 0.548333, -0.183931, -0.233154), "pos": Vector3(0.000002, 0.238055, 0.000003), "scale": Vector3(1.096559, 0.962350, 0.952534)},
	"DEF-forearm.L": {"rot": Quaternion(0.957558, 0.042890, -0.192748, 0.209979), "pos": Vector3(-0.000000, 0.115695, -0.000005), "scale": Vector3(0.878866, 1.282550, 0.887963)},
	"DEF-forearm.L.001": {"rot": Quaternion(-0.000000, 0.406860, 0.000000, 0.913490), "pos": Vector3(0.000038, 0.091738, 0.000019), "scale": Vector3(1.092428, 1.000000, 1.092427)},
	"DEF-forearm.R": {"rot": Quaternion(0.914790, 0.011897, -0.030068, 0.402633), "pos": Vector3(-0.000003, 0.115724, -0.000015), "scale": Vector3(0.895961, 1.004563, 1.255041)},
	"DEF-forearm.R.001": {"rot": Quaternion(0.000000, -0.067128, -0.000000, 0.997744), "pos": Vector3(-0.000021, 0.091775, 0.000020), "scale": Vector3(0.995433, 1.000002, 0.995433)},
	"DEF-forehead.L": {"rot": Quaternion(0.705476, -0.012410, 0.705352, 0.068032), "pos": Vector3(0.035283, 0.142044, 0.197388), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.768541, -0.013486, 0.621030, 0.153246), "pos": Vector3(0.081553, 0.144210, 0.181655), "scale": Vector3(1.000005, 0.999990, 1.000004)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.937078, -0.048550, 0.345072, 0.021279), "pos": Vector3(0.135651, 0.138548, 0.123702), "scale": Vector3(1.000001, 0.999999, 1.000001)},
	"DEF-forehead.R": {"rot": Quaternion(0.705480, 0.012409, -0.705348, 0.068031), "pos": Vector3(-0.035284, 0.142045, 0.197388), "scale": Vector3(1.000000, 1.000001, 0.999999)},
	"DEF-forehead.R.001": {"rot": Quaternion(0.768542, 0.013485, -0.621030, 0.153245), "pos": Vector3(-0.081553, 0.144211, 0.181655), "scale": Vector3(1.000006, 0.999987, 1.000006)},
	"DEF-forehead.R.002": {"rot": Quaternion(0.937078, 0.048550, -0.345072, 0.021279), "pos": Vector3(-0.135653, 0.138548, 0.123701), "scale": Vector3(1.000001, 0.999999, 1.000000)},
	"DEF-hand.L": {"rot": Quaternion(-0.123583, 0.406586, 0.363410, 0.829065), "pos": Vector3(0.000034, 0.091760, -0.000033), "scale": Vector3(1.075440, 1.016489, 1.075823)},
	"DEF-hand.R": {"rot": Quaternion(-0.076527, -0.067130, -0.081421, 0.991467), "pos": Vector3(-0.000028, 0.091781, -0.000012), "scale": Vector3(0.946419, 1.110981, 0.947096)},
	"DEF-jaw": {"rot": Quaternion(-0.410706, 0.000001, -0.000001, 0.911768), "pos": Vector3(0.000000, 0.135587, 0.048109), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw.L": {"rot": Quaternion(0.290804, -0.046983, 0.162035, 0.941791), "pos": Vector3(0.135877, -0.000000, 0.000001), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-jaw.L.001": {"rot": Quaternion(-0.300643, 0.000699, 0.160882, 0.940069), "pos": Vector3(-0.000000, 0.068086, 0.000001), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-jaw.R": {"rot": Quaternion(0.290804, 0.046983, -0.162035, 0.941791), "pos": Vector3(-0.135877, -0.000001, 0.000001), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-jaw.R.001": {"rot": Quaternion(-0.300644, -0.000699, -0.160882, 0.940069), "pos": Vector3(-0.000000, 0.068087, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw_master": {"rot": Quaternion(0.949135, -0.000000, 0.000000, 0.314871), "pos": Vector3(-0.000001, 0.014012, 0.065754), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-lid.B.L": {"rot": Quaternion(0.219389, -0.554623, 0.630193, 0.497110), "pos": Vector3(0.020572, 0.039417, -0.007266), "scale": Vector3(1.000039, 0.999924, 1.000039)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.106849, -0.017453, -0.129176, 0.985694), "pos": Vector3(0.000000, 0.009840, 0.000000), "scale": Vector3(0.999955, 1.000089, 0.999952)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.244342, -0.025405, -0.152459, 0.957292), "pos": Vector3(-0.000001, 0.012901, -0.000000), "scale": Vector3(1.000009, 0.999987, 1.000004)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.022245, -0.014028, -0.329829, 0.943674), "pos": Vector3(0.000000, 0.014825, -0.000000), "scale": Vector3(1.000015, 0.999969, 1.000016)},
	"DEF-lid.B.R": {"rot": Quaternion(-0.219391, -0.554624, 0.630186, -0.497117), "pos": Vector3(-0.020573, 0.039417, -0.007267), "scale": Vector3(1.000009, 0.999982, 1.000008)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.106856, 0.017455, 0.129168, 0.985694), "pos": Vector3(-0.000001, 0.009838, 0.000000), "scale": Vector3(0.999996, 1.000010, 0.999995)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.244340, 0.025405, 0.152456, 0.957293), "pos": Vector3(0.000000, 0.012903, 0.000001), "scale": Vector3(0.999996, 1.000005, 0.999998)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.022245, 0.014029, 0.329836, 0.943672), "pos": Vector3(0.000001, 0.014823, -0.000000), "scale": Vector3(1.000027, 0.999944, 1.000028)},
	"DEF-lid.T.L": {"rot": Quaternion(0.590296, 0.386475, -0.005161, 0.708633), "pos": Vector3(-0.021215, 0.034006, -0.000833), "scale": Vector3(0.999973, 1.000057, 0.999971)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.143591, 0.034854, -0.359352, 0.921430), "pos": Vector3(0.000000, 0.011555, -0.000000), "scale": Vector3(1.000000, 0.999972, 1.000029)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.170142, 0.033704, -0.199057, 0.964517), "pos": Vector3(-0.000001, 0.016797, 0.000000), "scale": Vector3(1.000003, 0.999994, 1.000004)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.245827, 0.000170, -0.316608, 0.916149), "pos": Vector3(-0.000000, 0.011414, -0.000000), "scale": Vector3(0.999987, 1.000028, 0.999984)},
	"DEF-lid.T.R": {"rot": Quaternion(0.590299, -0.386471, 0.005156, 0.708633), "pos": Vector3(0.021216, 0.034006, -0.000834), "scale": Vector3(0.999958, 1.000084, 0.999958)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.143589, -0.034857, 0.359365, 0.921425), "pos": Vector3(0.000000, 0.011554, 0.000000), "scale": Vector3(1.000002, 0.999950, 1.000047)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.170140, -0.033702, 0.199043, 0.964520), "pos": Vector3(-0.000000, 0.016798, 0.000001), "scale": Vector3(1.000003, 0.999996, 1.000000)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.245831, -0.000169, 0.316607, 0.916148), "pos": Vector3(0.000000, 0.011412, -0.000001), "scale": Vector3(0.999982, 1.000040, 0.999977)},
	"DEF-lip.B.L": {"rot": Quaternion(-0.479736, -0.440970, -0.415604, 0.634564), "pos": Vector3(-0.000001, -0.071062, 0.208979), "scale": Vector3(1.000004, 0.999991, 1.000004)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.085829, 0.029628, 0.159594, 0.982998), "pos": Vector3(-0.000000, 0.018578, -0.000001), "scale": Vector3(0.999992, 1.000018, 0.999990)},
	"DEF-lip.B.R": {"rot": Quaternion(-0.479733, 0.440972, 0.415599, 0.634569), "pos": Vector3(-0.000001, -0.071062, 0.208979), "scale": Vector3(0.999999, 1.000002, 0.999999)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.085817, -0.029626, -0.159592, 0.983000), "pos": Vector3(0.000000, 0.018578, -0.000001), "scale": Vector3(1.000002, 0.999996, 1.000002)},
	"DEF-lip.T.L": {"rot": Quaternion(-0.635537, -0.380143, -0.407543, 0.534315), "pos": Vector3(-0.000001, -0.052667, 0.216828), "scale": Vector3(1.000003, 0.999994, 1.000003)},
	"DEF-lip.T.L.001": {"rot": Quaternion(0.000428, -0.081716, 0.194742, 0.977445), "pos": Vector3(0.000001, 0.019884, 0.000000), "scale": Vector3(0.999994, 1.000013, 0.999992)},
	"DEF-lip.T.R": {"rot": Quaternion(-0.635534, 0.380145, 0.407542, 0.534318), "pos": Vector3(-0.000001, -0.052667, 0.216828), "scale": Vector3(1.000001, 0.999999, 1.000001)},
	"DEF-lip.T.R.001": {"rot": Quaternion(0.000418, 0.081718, -0.194745, 0.977444), "pos": Vector3(-0.000000, 0.019885, -0.000000), "scale": Vector3(0.999998, 1.000005, 0.999997)},
	"DEF-nose": {"rot": Quaternion(0.975813, -0.000000, 0.000001, 0.218607), "pos": Vector3(-0.000000, 0.044404, 0.198851), "scale": Vector3(1.000004, 0.999991, 1.000004)},
	"DEF-nose.001": {"rot": Quaternion(-0.143633, 0.000000, -0.000000, 0.989631), "pos": Vector3(-0.000001, 0.028350, 0.000000), "scale": Vector3(0.999993, 1.000012, 0.999995)},
	"DEF-nose.002": {"rot": Quaternion(0.969702, -0.000001, -0.000000, -0.244289), "pos": Vector3(-0.000001, -0.009574, 0.236257), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.003": {"rot": Quaternion(0.257614, 0.000001, -0.000003, 0.966248), "pos": Vector3(0.000000, 0.019785, -0.000000), "scale": Vector3(1.000001, 0.999998, 1.000001)},
	"DEF-nose.004": {"rot": Quaternion(0.995800, -0.000001, 0.000000, 0.091557), "pos": Vector3(-0.000000, -0.035138, 0.213786), "scale": Vector3(0.999992, 1.000015, 0.999992)},
	"DEF-nose.L": {"rot": Quaternion(-0.000049, -0.177226, 0.008005, 0.984138), "pos": Vector3(-0.000000, 0.057657, -0.000000), "scale": Vector3(0.999999, 1.000001, 0.999999)},
	"DEF-nose.L.001": {"rot": Quaternion(-0.134788, 0.815497, 0.498708, 0.260936), "pos": Vector3(0.021420, -0.030377, 0.203103), "scale": Vector3(1.000001, 0.999997, 1.000001)},
	"DEF-nose.R": {"rot": Quaternion(-0.000049, 0.177226, -0.008005, 0.984138), "pos": Vector3(-0.000001, 0.057656, 0.000001), "scale": Vector3(1.000002, 0.999998, 1.000002)},
	"DEF-nose.R.001": {"rot": Quaternion(0.134788, 0.815497, 0.498709, -0.260935), "pos": Vector3(-0.021421, -0.030377, 0.203104), "scale": Vector3(1.000001, 0.999998, 1.000001)},
	"DEF-palm.01.L": {"rot": Quaternion(0.012483, 0.735520, 0.073815, 0.673355), "pos": Vector3(-0.002439, 0.022887, 0.013470), "scale": Vector3(1.000000, 1.000000, 1.000002)},
	"DEF-palm.01.R": {"rot": Quaternion(0.012482, -0.735519, -0.073815, 0.673355), "pos": Vector3(0.002439, 0.022886, 0.013471), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.02.L": {"rot": Quaternion(-0.003358, 0.740178, -0.008756, 0.672345), "pos": Vector3(-0.005718, 0.026010, 0.000294), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-palm.02.R": {"rot": Quaternion(-0.003358, -0.740178, 0.008756, 0.672345), "pos": Vector3(0.005718, 0.026010, 0.000294), "scale": Vector3(1.000000, 0.999999, 0.999999)},
	"DEF-palm.03.L": {"rot": Quaternion(-0.026702, 0.705052, -0.051861, 0.706752), "pos": Vector3(-0.006327, 0.025456, -0.012325), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-palm.03.R": {"rot": Quaternion(-0.026702, -0.705052, 0.051861, 0.706752), "pos": Vector3(0.006327, 0.025457, -0.012325), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-palm.04.L": {"rot": Quaternion(-0.035085, 0.741244, -0.079435, 0.665595), "pos": Vector3(-0.005608, 0.023180, -0.024622), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-palm.04.R": {"rot": Quaternion(-0.035085, -0.741244, 0.079435, 0.665595), "pos": Vector3(0.005608, 0.023180, -0.024621), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-pelvis.L": {"rot": Quaternion(0.201100, 0.901563, 0.266767, -0.274916), "pos": Vector3(0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-pelvis.R": {"rot": Quaternion(-0.201100, 0.901563, 0.266767, 0.274916), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-shin.L": {"rot": Quaternion(0.388534, -0.219492, -0.034303, 0.894253), "pos": Vector3(0.000002, 0.230025, -0.000008), "scale": Vector3(1.101074, 0.919873, 1.014373)},
	"DEF-shin.L.001": {"rot": Quaternion(-0.000000, -0.107156, -0.000000, 0.994242), "pos": Vector3(0.000000, 0.238056, -0.000001), "scale": Vector3(0.999999, 1.000001, 1.000000)},
	"DEF-shin.R": {"rot": Quaternion(0.836402, 0.103007, -0.163975, 0.512770), "pos": Vector3(-0.000004, 0.230039, -0.000009), "scale": Vector3(1.169800, 0.949833, 0.927658)},
	"DEF-shin.R.001": {"rot": Quaternion(-0.000000, -0.564047, 0.000001, 0.825743), "pos": Vector3(0.000002, 0.238056, -0.000002), "scale": Vector3(0.999999, 1.000001, 0.999999)},
	"DEF-shoulder.L": {"rot": Quaternion(-0.421289, -0.426088, -0.562845, 0.569360), "pos": Vector3(0.030052, 0.089548, 0.017998), "scale": Vector3(0.998072, 0.999312, 1.002878)},
	"DEF-shoulder.R": {"rot": Quaternion(-0.426088, 0.421289, 0.569360, 0.562845), "pos": Vector3(-0.044613, 0.134818, -0.013326), "scale": Vector3(0.998071, 0.999312, 1.002878)},
	"DEF-spine": {"rot": Quaternion(0.477254, 0.853719, -0.185416, 0.094939), "pos": Vector3(0.027775, -0.010242, 0.314672), "scale": Vector3(1.184198, 1.169970, 1.169970)},
	"DEF-spine.001": {"rot": Quaternion(-0.406302, -0.019573, -0.086996, 0.909377), "pos": Vector3(0.000005, 0.148366, -0.000008), "scale": Vector3(0.939780, 1.132730, 0.939403)},
	"DEF-spine.002": {"rot": Quaternion(0.027686, 0.047335, 0.054905, 0.996985), "pos": Vector3(-0.000001, 0.140017, 0.000012), "scale": Vector3(1.008322, 0.825201, 1.017086)},
	"DEF-spine.003": {"rot": Quaternion(-0.017186, 0.197280, -0.086908, 0.976336), "pos": Vector3(0.000009, 0.115107, 0.000002), "scale": Vector3(0.964999, 0.997648, 0.980154)},
	"DEF-spine.004": {"rot": Quaternion(-0.110409, -0.141844, 0.048357, 0.982523), "pos": Vector3(-0.000000, 0.106378, -0.000022), "scale": Vector3(1.071754, 0.880471, 1.059820)},
	"DEF-spine.005": {"rot": Quaternion(-0.062576, 0.145027, -0.008259, 0.987412), "pos": Vector3(-0.000002, 0.067644, -0.000002), "scale": Vector3(1.002331, 0.993519, 1.005371)},
	"DEF-spine.006": {"rot": Quaternion(-0.156871, 0.001307, -0.013922, 0.987520), "pos": Vector3(0.000001, 0.067499, -0.000008), "scale": Vector3(0.852531, 1.022373, 0.871656)},
	"DEF-teeth.B": {"rot": Quaternion(0.884117, 0.000000, -0.000000, 0.467265), "pos": Vector3(0.000000, 0.146238, -0.054980), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-teeth.T": {"rot": Quaternion(-0.721881, -0.000000, -0.000000, 0.692017), "pos": Vector3(-0.000001, -0.039928, 0.202464), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-temple.L": {"rot": Quaternion(0.995016, -0.093222, 0.010779, -0.033721), "pos": Vector3(0.149499, 0.086286, 0.070849), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-temple.R": {"rot": Quaternion(0.995016, 0.093222, -0.010779, -0.033721), "pos": Vector3(-0.149500, 0.086285, 0.070849), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thigh.L": {"rot": Quaternion(0.912109, 0.262234, 0.049857, 0.311133), "pos": Vector3(0.172909, 0.031976, 0.037403), "scale": Vector3(0.785981, 0.990640, 0.792364)},
	"DEF-thigh.L.001": {"rot": Quaternion(0.000000, -0.238291, -0.000000, 0.971194), "pos": Vector3(-0.000000, 0.230023, 0.000001), "scale": Vector3(1.000000, 1.000000, 0.999999)},
	"DEF-thigh.R": {"rot": Quaternion(0.779819, -0.292304, 0.224144, 0.506162), "pos": Vector3(-0.092772, 0.050403, 0.038651), "scale": Vector3(0.765999, 1.044830, 0.770876)},
	"DEF-thigh.R.001": {"rot": Quaternion(0.000001, 0.172911, -0.000000, 0.984937), "pos": Vector3(0.000001, 0.230021, 0.000001), "scale": Vector3(0.999999, 1.000001, 1.000000)},
	"DEF-thumb.01.L": {"rot": Quaternion(-0.096042, 0.704721, 0.137340, 0.689407), "pos": Vector3(0.006185, 0.004095, 0.021724), "scale": Vector3(1.000127, 0.999852, 1.000019)},
	"DEF-thumb.01.R": {"rot": Quaternion(-0.064849, -0.708030, -0.171975, 0.681845), "pos": Vector3(-0.000174, -0.002334, 0.013870), "scale": Vector3(1.000001, 0.999999, 0.999999)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.256679, 0.024066, -0.034227, 0.965591), "pos": Vector3(0.000001, 0.084570, 0.000002), "scale": Vector3(0.999920, 0.999845, 1.000238)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.180729, -0.008202, 0.028844, 0.983076), "pos": Vector3(-0.000000, 0.085156, 0.000000), "scale": Vector3(0.999999, 0.999553, 1.000449)},
	"DEF-thumb.03.L": {"rot": Quaternion(0.119487, -0.020153, -0.018186, 0.992465), "pos": Vector3(-0.000000, 0.030641, 0.000000), "scale": Vector3(0.999946, 1.000088, 0.999966)},
	"DEF-thumb.03.R": {"rot": Quaternion(0.041446, 0.018707, 0.019735, 0.998771), "pos": Vector3(0.000000, 0.030851, 0.000000), "scale": Vector3(1.000007, 0.999187, 1.000805)},
	"DEF-toe.L": {"rot": Quaternion(-0.008648, 0.904134, -0.426762, 0.018494), "pos": Vector3(0.000000, 0.126794, -0.000000), "scale": Vector3(1.021129, 0.996518, 0.984609)},
	"DEF-toe.R": {"rot": Quaternion(0.000170, 0.982482, -0.186360, 0.000076), "pos": Vector3(0.000000, 0.126797, 0.000001), "scale": Vector3(0.999913, 1.000139, 0.999949)},
	"DEF-tongue": {"rot": Quaternion(0.928354, 0.000000, 0.000000, 0.371698), "pos": Vector3(-0.000000, 0.134071, -0.046122), "scale": Vector3(0.999999, 1.000000, 1.000000)},
	"DEF-tongue.001": {"rot": Quaternion(-0.179220, -0.000000, -0.000000, 0.983809), "pos": Vector3(0.000001, 0.025104, 0.000001), "scale": Vector3(1.000001, 1.000000, 1.000002)},
	"DEF-tongue.002": {"rot": Quaternion(-0.355450, 0.000000, 0.000000, 0.934695), "pos": Vector3(-0.000000, 0.033329, -0.000000), "scale": Vector3(0.999997, 1.000005, 0.999998)},
	"DEF-upper_arm.L": {"rot": Quaternion(-0.608045, 0.603514, -0.103412, 0.505329), "pos": Vector3(-0.045355, 0.133037, -0.017110), "scale": Vector3(0.937932, 0.883373, 0.933619)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(-0.000000, 0.044246, -0.000000, 0.999021), "pos": Vector3(0.000000, 0.115660, 0.000002), "scale": Vector3(1.000004, 1.000002, 1.000002)},
	"DEF-upper_arm.R": {"rot": Quaternion(-0.307497, -0.693763, 0.075178, 0.646906), "pos": Vector3(0.000858, 0.115609, -0.031380), "scale": Vector3(1.093271, 0.649862, 1.088670)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(0.000000, 0.009402, 0.000001, 0.999956), "pos": Vector3(-0.000001, 0.115696, 0.000000), "scale": Vector3(1.000004, 1.000000, 1.000003)},
	"breast.L.002": {"rot": Quaternion(0.151275, 0.122594, 0.013618, 0.980766), "pos": Vector3(-0.000001, 0.110090, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.L.004": {"rot": Quaternion(0.018503, -0.057375, 0.197519, 0.978444), "pos": Vector3(-0.000003, 0.185905, -0.000003), "scale": Vector3(1.160272, 1.096748, 1.232896)},
	"breast.R.002": {"rot": Quaternion(0.151275, -0.122594, -0.013618, 0.980766), "pos": Vector3(0.000001, 0.110089, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.R.004": {"rot": Quaternion(0.018503, 0.057375, -0.197519, 0.978444), "pos": Vector3(0.000002, 0.185909, -0.000006), "scale": Vector3(1.000602, 0.945820, 1.063233)},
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
