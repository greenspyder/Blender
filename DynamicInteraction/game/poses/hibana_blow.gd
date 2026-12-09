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
## no espaco do esqueleto Godot (rot como Quaternion, pos como Vector3).
## Conversao CORRIGIDA: local = G[pai Godot]^-1 * G[osso], com o offset
## de cena removido so por translacao e a raiz Godot em repouso como pai
## do DEF-spine; um unico frame (nao media) para a hierarquia ficar
## consistente; ordem (w,x,y,z) do construtor mathutils corrigida.
## O palco aplica antes do movimento; a mandibula soma POR CIMA desta
## postura (nao por cima da T-pose).
const BASE_POSE := {
	"DEF-ass.L": {"rot": Quaternion(-0.873427, 0.094679, 0.148539, 0.453980), "pos": Vector3(0.205590, 0.043507, -0.034826)},
	"DEF-ass.R": {"rot": Quaternion(-0.905782, -0.413781, -0.089547, 0.018026), "pos": Vector3(-0.111699, 0.046412, -0.057338)},
	"DEF-breast.L": {"rot": Quaternion(-0.073301, -0.727564, 0.681503, 0.028820), "pos": Vector3(0.098235, -0.137298, -0.070611)},
	"DEF-breast.R": {"rot": Quaternion(0.103848, 0.748012, -0.648796, 0.093576), "pos": Vector3(-0.111299, -0.096807, -0.057885)},
	"DEF-brow.B.L": {"rot": Quaternion(0.041210, 0.506382, -0.563886, 0.651085), "pos": Vector3(0.122338, 0.143459, -0.068601)},
	"DEF-brow.B.L.001": {"rot": Quaternion(-0.229546, 0.013939, -0.003132, 0.973193), "pos": Vector3(-0.000000, -0.000000, -0.034399)},
	"DEF-brow.B.L.002": {"rot": Quaternion(-0.258753, 0.051261, -0.007960, 0.964550), "pos": Vector3(-0.000000, 0.000000, -0.035027)},
	"DEF-brow.B.L.003": {"rot": Quaternion(-0.197359, 0.070547, -0.004239, 0.977780), "pos": Vector3(0.000000, 0.000000, -0.020067)},
	"DEF-brow.B.L.004": {"rot": Quaternion(-0.432921, 0.894434, -0.111877, 0.007150), "pos": Vector3(0.032251, 0.180462, -0.072871)},
	"DEF-brow.B.R": {"rot": Quaternion(0.041211, -0.506383, 0.563887, 0.651084), "pos": Vector3(-0.122338, 0.143459, -0.068601)},
	"DEF-brow.B.R.001": {"rot": Quaternion(-0.229545, -0.013934, 0.003130, 0.973193), "pos": Vector3(0.000000, 0.000000, -0.034399)},
	"DEF-brow.B.R.002": {"rot": Quaternion(-0.258755, -0.051266, 0.007961, 0.964549), "pos": Vector3(-0.000000, 0.000000, -0.035027)},
	"DEF-brow.B.R.003": {"rot": Quaternion(-0.197357, -0.070544, 0.004238, 0.977781), "pos": Vector3(0.000000, 0.000000, -0.020067)},
	"DEF-brow.B.R.004": {"rot": Quaternion(-0.432921, -0.894434, 0.111878, 0.007149), "pos": Vector3(-0.032251, 0.180462, -0.072871)},
	"DEF-brow.T.L": {"rot": Quaternion(-0.051945, -0.016592, 0.390876, 0.918827), "pos": Vector3(0.125805, 0.128603, -0.032738)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.646071, 0.189591, 0.312789, 0.669933), "pos": Vector3(0.130688, 0.122938, -0.101009)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.220143, 0.256120, 0.002708, 0.941240), "pos": Vector3(0.000000, 0.000000, -0.087067)},
	"DEF-brow.T.L.003": {"rot": Quaternion(0.791850, 0.554800, 0.218505, 0.132009), "pos": Vector3(0.029964, 0.199280, -0.096955)},
	"DEF-brow.T.R": {"rot": Quaternion(-0.051945, 0.016592, -0.390876, 0.918827), "pos": Vector3(-0.125805, 0.128603, -0.032738)},
	"DEF-brow.T.R.001": {"rot": Quaternion(0.646071, -0.189591, -0.312789, 0.669933), "pos": Vector3(-0.130688, 0.122938, -0.101009)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.220143, -0.256121, -0.002708, 0.941240), "pos": Vector3(-0.000000, 0.000000, -0.087067)},
	"DEF-brow.T.R.003": {"rot": Quaternion(0.791850, -0.554800, -0.218505, 0.132009), "pos": Vector3(-0.029964, 0.199280, -0.096955)},
	"DEF-cheek.B.L": {"rot": Quaternion(-0.564690, -0.342805, 0.295365, 0.690195), "pos": Vector3(0.033543, 0.192619, 0.058922)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.652891, 0.079146, -0.000207, 0.753306), "pos": Vector3(-0.000000, 0.000000, -0.112595)},
	"DEF-cheek.B.R": {"rot": Quaternion(-0.564690, 0.342805, -0.295365, 0.690195), "pos": Vector3(-0.033543, 0.192619, 0.058922)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.652891, -0.079146, 0.000206, 0.753306), "pos": Vector3(-0.000000, 0.000000, -0.112595)},
	"DEF-cheek.T.L": {"rot": Quaternion(0.809958, -0.417362, 0.361995, 0.196815), "pos": Vector3(0.125805, 0.128603, -0.032738)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.367914, 0.499024, -0.008668, 0.784563), "pos": Vector3(-0.000000, 0.000000, -0.073461)},
	"DEF-cheek.T.R": {"rot": Quaternion(0.809958, 0.417362, -0.361994, 0.196815), "pos": Vector3(-0.125805, 0.128603, -0.032738)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.367915, -0.499024, 0.008668, 0.784563), "pos": Vector3(-0.000000, 0.000000, -0.073461)},
	"DEF-chin": {"rot": Quaternion(-0.686092, -0.002690, 0.000385, 0.727509), "pos": Vector3(0.000610, -0.002807, -0.176694)},
	"DEF-chin.001": {"rot": Quaternion(-0.531576, -0.000000, 0.000000, 0.847011), "pos": Vector3(0.000000, -0.000000, -0.022774)},
	"DEF-chin.L": {"rot": Quaternion(-0.487964, 0.271545, -0.002501, 0.829547), "pos": Vector3(-0.000000, -0.000000, -0.087646)},
	"DEF-chin.R": {"rot": Quaternion(-0.487964, -0.271544, 0.002500, 0.829547), "pos": Vector3(-0.000000, 0.000000, -0.087646)},
	"DEF-ear.L": {"rot": Quaternion(-0.005519, -0.073556, 0.097321, 0.992516), "pos": Vector3(0.135144, 0.054382, 0.013681)},
	"DEF-ear.L.001": {"rot": Quaternion(-0.407383, -0.177307, 0.005247, 0.895865), "pos": Vector3(0.000219, -0.000309, -0.045202)},
	"DEF-ear.L.002": {"rot": Quaternion(-0.873614, -0.375422, 0.008614, 0.309487), "pos": Vector3(0.009871, -0.022136, -0.063346)},
	"DEF-ear.L.003": {"rot": Quaternion(-0.535832, -0.193025, -0.003536, 0.821957), "pos": Vector3(-0.000000, 0.000000, -0.041475)},
	"DEF-ear.L.004": {"rot": Quaternion(0.657011, 0.262226, 0.000029, 0.706806), "pos": Vector3(0.010783, -0.027013, -0.000025)},
	"DEF-ear.R": {"rot": Quaternion(-0.008949, 0.073790, -0.097235, 0.992482), "pos": Vector3(-0.135144, 0.054382, 0.013681)},
	"DEF-ear.R.001": {"rot": Quaternion(-0.404335, 0.177344, -0.004446, 0.897242), "pos": Vector3(-0.000228, 0.000001, -0.045203)},
	"DEF-ear.R.002": {"rot": Quaternion(-0.872611, 0.375332, -0.007186, 0.312449), "pos": Vector3(-0.009877, -0.021704, -0.063494)},
	"DEF-ear.R.003": {"rot": Quaternion(-0.535834, 0.193023, 0.003538, 0.821956), "pos": Vector3(0.000000, 0.000000, -0.041475)},
	"DEF-ear.R.004": {"rot": Quaternion(0.659479, -0.262043, -0.000875, 0.704571), "pos": Vector3(-0.010774, -0.027016, -0.000208)},
	"DEF-eye.L": {"rot": Quaternion(0.037431, 0.690235, -0.722532, 0.011064), "pos": Vector3(0.057759, 0.127809, -0.041749)},
	"DEF-eye.R": {"rot": Quaternion(0.037145, -0.689360, 0.723386, 0.010761), "pos": Vector3(-0.057759, 0.127809, -0.041749)},
	"DEF-eye_iris.L": {"rot": Quaternion(-0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000028, -0.000014, -0.035509)},
	"DEF-eye_iris.R": {"rot": Quaternion(0.000000, -0.000000, -0.000000, 1.000000), "pos": Vector3(0.000031, -0.000101, -0.035509)},
	"DEF-eye_master.L": {"rot": Quaternion(-0.002356, -0.022735, 0.000027, 0.999739), "pos": Vector3(-0.000000, -0.000000, -0.000000)},
	"DEF-eye_master.R": {"rot": Quaternion(-0.002339, 0.022726, -0.000084, 0.999739), "pos": Vector3(0.000000, 0.000000, -0.000000)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.083951, -0.045412, 0.009972, 0.995385), "pos": Vector3(-0.000762, 0.000202, -0.077888)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.050600, 0.045725, -0.008447, 0.997636), "pos": Vector3(0.000718, 0.000525, -0.069683)},
	"DEF-f_index.02.L": {"rot": Quaternion(0.042700, -0.014987, -0.002142, 0.998973), "pos": Vector3(0.000000, -0.000000, -0.055614)},
	"DEF-f_index.02.R": {"rot": Quaternion(0.145649, 0.015099, 0.000628, 0.989221), "pos": Vector3(0.000000, 0.000000, -0.050326)},
	"DEF-f_index.03.L": {"rot": Quaternion(0.163428, 0.007613, -0.008911, 0.986486), "pos": Vector3(-0.000000, -0.000000, -0.030757)},
	"DEF-f_index.03.R": {"rot": Quaternion(0.263565, -0.006726, 0.009681, 0.964570), "pos": Vector3(-0.000000, 0.000000, -0.027851)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.019041, 0.054015, 0.073308, 0.995663), "pos": Vector3(0.000132, -0.000526, -0.078768)},
	"DEF-f_middle.01.R": {"rot": Quaternion(-0.014291, -0.051538, -0.075075, 0.995743), "pos": Vector3(-0.000234, -0.000837, -0.070230)},
	"DEF-f_middle.02.L": {"rot": Quaternion(0.059844, -0.026081, -0.027090, 0.997499), "pos": Vector3(0.000000, 0.000000, -0.066219)},
	"DEF-f_middle.02.R": {"rot": Quaternion(0.189822, 0.029425, 0.023459, 0.981097), "pos": Vector3(0.000000, 0.000000, -0.059929)},
	"DEF-f_middle.03.L": {"rot": Quaternion(0.153867, 0.008175, 0.026177, 0.987711), "pos": Vector3(0.000000, 0.000000, -0.027752)},
	"DEF-f_middle.03.R": {"rot": Quaternion(0.280675, -0.011460, -0.024897, 0.959412), "pos": Vector3(0.000000, -0.000000, -0.025133)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(-0.012276, 0.144952, 0.070413, 0.986854), "pos": Vector3(0.000836, 0.000003, -0.080215)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(-0.045278, -0.142531, -0.075223, 0.985889), "pos": Vector3(-0.000362, 0.000518, -0.073139)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(0.050533, 0.048536, 0.032399, 0.997016), "pos": Vector3(0.000000, -0.000000, -0.049014)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(0.180468, -0.052268, -0.025976, 0.981848), "pos": Vector3(-0.000000, -0.000000, -0.044360)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(0.145069, 0.019587, 0.031974, 0.988711), "pos": Vector3(0.000000, 0.000000, -0.021740)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(0.272207, -0.023245, -0.029315, 0.961511), "pos": Vector3(0.000000, 0.000000, -0.019685)},
	"DEF-f_ring.01.L": {"rot": Quaternion(-0.003529, 0.118353, 0.012872, 0.992882), "pos": Vector3(0.000722, -0.000277, -0.079933)},
	"DEF-f_ring.01.R": {"rot": Quaternion(-0.036744, -0.117869, -0.016825, 0.992207), "pos": Vector3(-0.000656, -0.000306, -0.071819)},
	"DEF-f_ring.02.L": {"rot": Quaternion(0.050633, 0.006785, 0.000791, 0.998694), "pos": Vector3(0.000000, 0.000000, -0.066589)},
	"DEF-f_ring.02.R": {"rot": Quaternion(0.180839, -0.006773, -0.000006, 0.983489), "pos": Vector3(0.000000, 0.000000, -0.060266)},
	"DEF-f_ring.03.L": {"rot": Quaternion(0.154768, 0.014703, 0.062694, 0.985850), "pos": Vector3(-0.000000, -0.000000, -0.026256)},
	"DEF-f_ring.03.R": {"rot": Quaternion(0.281434, -0.022524, -0.060332, 0.957417), "pos": Vector3(-0.000000, -0.000000, -0.023774)},
	"DEF-foot.L": {"rot": Quaternion(-0.839876, 0.418728, 0.079067, 0.336189), "pos": Vector3(-0.000000, -0.000000, -0.223756)},
	"DEF-foot.R": {"rot": Quaternion(-0.780819, 0.184262, 0.549649, 0.232926), "pos": Vector3(-0.000000, -0.000000, -0.213843)},
	"DEF-forearm.L": {"rot": Quaternion(0.957599, -0.192756, -0.042851, 0.209793), "pos": Vector3(-0.000000, 0.000000, -0.111406)},
	"DEF-forearm.L.001": {"rot": Quaternion(-0.000000, 0.000000, -0.406860, 0.913490), "pos": Vector3(0.000000, -0.000000, -0.114401)},
	"DEF-forearm.R": {"rot": Quaternion(0.913643, -0.029991, -0.012063, 0.405231), "pos": Vector3(-0.000000, 0.000000, -0.082564)},
	"DEF-forearm.R.001": {"rot": Quaternion(0.000000, -0.000000, 0.067128, 0.997744), "pos": Vector3(0.000000, -0.000000, -0.081587)},
	"DEF-forehead.L": {"rot": Quaternion(0.705477, 0.705351, 0.012410, 0.068031), "pos": Vector3(0.034999, 0.195798, -0.140901)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.768541, 0.621030, 0.013485, 0.153245), "pos": Vector3(0.080896, 0.180191, -0.143049)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.937075, 0.345079, 0.048549, 0.021279), "pos": Vector3(0.134559, 0.122705, -0.137431)},
	"DEF-forehead.R": {"rot": Quaternion(0.705477, -0.705351, -0.012410, 0.068031), "pos": Vector3(-0.034999, 0.195798, -0.140901)},
	"DEF-forehead.R.001": {"rot": Quaternion(0.768541, -0.621030, -0.013486, 0.153244), "pos": Vector3(-0.080896, 0.180191, -0.143049)},
	"DEF-forehead.R.002": {"rot": Quaternion(0.937076, -0.345079, -0.048549, 0.021279), "pos": Vector3(-0.134559, 0.122705, -0.137432)},
	"DEF-hand.L": {"rot": Quaternion(-0.123068, 0.361919, -0.406871, 0.829653), "pos": Vector3(-0.000000, -0.000000, -0.114401)},
	"DEF-hand.R": {"rot": Quaternion(-0.075527, -0.080353, 0.067142, 0.991631), "pos": Vector3(-0.000000, 0.000000, -0.081587)},
	"DEF-jaw": {"rot": Quaternion(-0.417936, -0.002427, 0.001223, 0.908472), "pos": Vector3(0.000264, 0.045578, -0.135236)},
	"DEF-jaw.L": {"rot": Quaternion(0.282887, 0.161407, 0.048181, 0.944246), "pos": Vector3(0.134780, 0.000573, 0.000456)},
	"DEF-jaw.L.001": {"rot": Quaternion(-0.300644, 0.160882, -0.000699, 0.940069), "pos": Vector3(-0.000000, 0.000000, -0.067538)},
	"DEF-jaw.R": {"rot": Quaternion(0.283732, -0.163398, -0.043208, 0.943891), "pos": Vector3(-0.134780, -0.000573, -0.000456)},
	"DEF-jaw.R.001": {"rot": Quaternion(-0.300644, -0.160882, 0.000700, 0.940069), "pos": Vector3(0.000000, -0.000000, -0.067538)},
	"DEF-jaw_master": {"rot": Quaternion(0.951603, 0.002543, 0.000957, 0.307317), "pos": Vector3(0.000000, 0.065224, -0.013899)},
	"DEF-lid.B.L": {"rot": Quaternion(0.219614, 0.630464, 0.554329, 0.496996), "pos": Vector3(0.020373, -0.007230, -0.039113)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.106848, -0.129176, 0.017453, 0.985694), "pos": Vector3(-0.000000, 0.000000, -0.009760)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.244342, -0.152458, 0.025405, 0.957292), "pos": Vector3(0.000000, -0.000000, -0.012799)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.022246, -0.329830, 0.014029, 0.943674), "pos": Vector3(-0.000000, -0.000000, -0.014704)},
	"DEF-lid.B.R": {"rot": Quaternion(0.218779, -0.631244, -0.553741, 0.497029), "pos": Vector3(-0.020376, -0.007310, -0.039096)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.106856, 0.129167, -0.017455, 0.985694), "pos": Vector3(-0.000000, 0.000000, -0.009760)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.244339, 0.152455, -0.025405, 0.957293), "pos": Vector3(0.000000, 0.000000, -0.012799)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.022246, 0.329836, -0.014029, 0.943672), "pos": Vector3(-0.000000, 0.000000, -0.014704)},
	"DEF-lid.T.L": {"rot": Quaternion(0.590002, -0.005053, -0.386824, 0.708688), "pos": Vector3(-0.021072, -0.000833, -0.033715)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.143592, -0.359354, -0.034854, 0.921429), "pos": Vector3(-0.000000, 0.000000, -0.011463)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.170142, -0.199057, -0.033704, 0.964517), "pos": Vector3(0.000000, -0.000000, -0.016661)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.245826, -0.316606, -0.000170, 0.916150), "pos": Vector3(0.000000, -0.000000, -0.011321)},
	"DEF-lid.T.R": {"rot": Quaternion(0.589120, 0.005263, 0.386558, 0.709566), "pos": Vector3(0.021074, -0.000933, -0.033711)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.143589, 0.359366, 0.034857, 0.921425), "pos": Vector3(-0.000000, 0.000000, -0.011463)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.170140, 0.199044, 0.033702, 0.964520), "pos": Vector3(-0.000000, -0.000000, -0.016661)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.245830, 0.316607, 0.000169, 0.916148), "pos": Vector3(-0.000000, 0.000000, -0.011321)},
	"DEF-lip.B.L": {"rot": Quaternion(-0.479737, -0.415605, 0.440969, 0.634564), "pos": Vector3(-0.000000, 0.207295, 0.070490)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.085830, 0.159594, -0.029628, 0.982998), "pos": Vector3(0.000000, -0.000000, -0.018429)},
	"DEF-lip.B.R": {"rot": Quaternion(-0.479733, 0.415601, -0.440971, 0.634568), "pos": Vector3(-0.000000, 0.207295, 0.070490)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.085818, -0.159592, 0.029626, 0.983000), "pos": Vector3(-0.000000, 0.000000, -0.018429)},
	"DEF-lip.T.L": {"rot": Quaternion(-0.635537, -0.407544, 0.380143, 0.534315), "pos": Vector3(-0.000000, 0.215081, 0.052243)},
	"DEF-lip.T.L.001": {"rot": Quaternion(0.000429, 0.194742, 0.081716, 0.977444), "pos": Vector3(-0.000000, -0.000000, -0.019724)},
	"DEF-lip.T.R": {"rot": Quaternion(-0.635534, 0.407542, -0.380145, 0.534318), "pos": Vector3(-0.000000, 0.215081, 0.052243)},
	"DEF-lip.T.R.001": {"rot": Quaternion(0.000418, -0.194746, -0.081718, 0.977444), "pos": Vector3(0.000000, -0.000000, -0.019725)},
	"DEF-nose": {"rot": Quaternion(0.975813, 0.000000, 0.000000, 0.218606), "pos": Vector3(-0.000000, 0.197249, -0.044047)},
	"DEF-nose.001": {"rot": Quaternion(-0.143633, -0.000000, -0.000000, 0.989631), "pos": Vector3(-0.000000, 0.000000, -0.028122)},
	"DEF-nose.002": {"rot": Quaternion(-0.969702, 0.000000, -0.000001, 0.244289), "pos": Vector3(-0.000000, 0.234353, 0.009496)},
	"DEF-nose.003": {"rot": Quaternion(0.257617, -0.000003, -0.000001, 0.966247), "pos": Vector3(-0.000000, 0.000000, -0.019626)},
	"DEF-nose.004": {"rot": Quaternion(0.995800, 0.000000, 0.000001, 0.091556), "pos": Vector3(-0.000000, 0.212064, 0.034855)},
	"DEF-nose.L": {"rot": Quaternion(-0.000049, 0.008005, 0.177226, 0.984138), "pos": Vector3(-0.000000, -0.000000, -0.057193)},
	"DEF-nose.L.001": {"rot": Quaternion(-0.134787, 0.498707, -0.815497, 0.260936), "pos": Vector3(0.021248, 0.201468, 0.030132)},
	"DEF-nose.R": {"rot": Quaternion(-0.000049, -0.008005, -0.177226, 0.984138), "pos": Vector3(-0.000000, -0.000000, -0.057192)},
	"DEF-nose.R.001": {"rot": Quaternion(-0.134788, -0.498708, 0.815497, 0.260936), "pos": Vector3(-0.021248, 0.201468, 0.030132)},
	"DEF-palm.01.L": {"rot": Quaternion(0.012483, 0.073815, -0.735519, 0.673355), "pos": Vector3(-0.002699, 0.014907, -0.025328)},
	"DEF-palm.01.R": {"rot": Quaternion(0.012482, -0.073815, 0.735519, 0.673355), "pos": Vector3(0.002426, 0.013397, -0.022764)},
	"DEF-palm.02.L": {"rot": Quaternion(-0.003358, -0.008756, -0.740178, 0.672345), "pos": Vector3(-0.006327, 0.000325, -0.028784)},
	"DEF-palm.02.R": {"rot": Quaternion(-0.003359, 0.008756, 0.740178, 0.672345), "pos": Vector3(0.005687, 0.000292, -0.025870)},
	"DEF-palm.03.L": {"rot": Quaternion(-0.026702, -0.051861, -0.705052, 0.706752), "pos": Vector3(-0.007002, -0.013639, -0.028172)},
	"DEF-palm.03.R": {"rot": Quaternion(-0.026702, 0.051861, 0.705052, 0.706752), "pos": Vector3(0.006293, -0.012258, -0.025320)},
	"DEF-palm.04.L": {"rot": Quaternion(-0.035085, -0.079435, -0.741244, 0.665594), "pos": Vector3(-0.006206, -0.027247, -0.025654)},
	"DEF-palm.04.R": {"rot": Quaternion(-0.035085, 0.079435, 0.741244, 0.665594), "pos": Vector3(0.005578, -0.024489, -0.023056)},
	"DEF-pelvis.L": {"rot": Quaternion(-0.164325, -0.177048, 0.941852, 0.233596), "pos": Vector3(-0.000000, -0.000000, 0.000000)},
	"DEF-pelvis.R": {"rot": Quaternion(0.000903, 0.393594, -0.866993, 0.305623), "pos": Vector3(-0.000000, -0.000000, 0.000000)},
	"DEF-shin.L": {"rot": Quaternion(0.388271, -0.033352, 0.219147, 0.894488), "pos": Vector3(0.000000, -0.000000, -0.267233)},
	"DEF-shin.L.001": {"rot": Quaternion(-0.000000, -0.000000, 0.107157, 0.994242), "pos": Vector3(0.000000, -0.000000, -0.223756)},
	"DEF-shin.R": {"rot": Quaternion(0.833478, -0.163441, -0.103894, 0.517502), "pos": Vector3(0.000000, -0.000000, -0.282755)},
	"DEF-shin.R.001": {"rot": Quaternion(-0.000000, 0.000001, 0.564047, 0.825743), "pos": Vector3(0.000000, -0.000000, -0.213843)},
	"DEF-shoulder.L": {"rot": Quaternion(-0.422964, -0.566003, 0.424448, 0.566204), "pos": Vector3(0.032532, 0.019744, -0.097514)},
	"DEF-shoulder.R": {"rot": Quaternion(-0.424448, 0.566204, -0.422964, 0.566003), "pos": Vector3(-0.048294, -0.014619, -0.146812)},
	"DEF-spine": {"rot": Quaternion(-0.404602, -0.472561, 0.734779, 0.270338), "pos": Vector3(0.027759, -0.010258, 0.314611)},
	"DEF-spine.001": {"rot": Quaternion(-0.406303, -0.086991, 0.019572, 0.909377), "pos": Vector3(0.000000, -0.000000, -0.173585)},
	"DEF-spine.002": {"rot": Quaternion(0.027222, 0.054103, -0.047334, 0.997041), "pos": Vector3(0.000000, -0.000000, -0.185629)},
	"DEF-spine.003": {"rot": Quaternion(-0.017181, -0.086874, -0.197280, 0.976339), "pos": Vector3(0.000000, 0.000000, -0.125534)},
	"DEF-spine.004": {"rot": Quaternion(-0.110407, 0.048356, 0.141835, 0.982525), "pos": Vector3(-0.000000, 0.000000, -0.115845)},
	"DEF-spine.005": {"rot": Quaternion(-0.061498, -0.008111, -0.145036, 0.987480), "pos": Vector3(0.000000, 0.000000, -0.064881)},
	"DEF-spine.006": {"rot": Quaternion(-0.154612, -0.013692, -0.001303, 0.987880), "pos": Vector3(-0.000000, -0.000000, -0.064480)},
	"DEF-teeth.B": {"rot": Quaternion(0.880023, 0.001254, 0.002438, 0.474923), "pos": Vector3(0.000730, -0.056834, -0.144174)},
	"DEF-teeth.T": {"rot": Quaternion(-0.722389, -0.000116, -0.000159, 0.691487), "pos": Vector3(0.000000, 0.200834, 0.039606)},
	"DEF-temple.L": {"rot": Quaternion(-0.995016, -0.010780, -0.093221, 0.033721), "pos": Vector3(0.148296, 0.070278, -0.085590)},
	"DEF-temple.R": {"rot": Quaternion(-0.995016, 0.010780, 0.093221, 0.033722), "pos": Vector3(-0.148295, 0.070278, -0.085590)},
	"DEF-thigh.L": {"rot": Quaternion(0.912112, 0.049854, -0.262226, 0.311134), "pos": Vector3(0.204769, 0.043760, -0.037412)},
	"DEF-thigh.L.001": {"rot": Quaternion(0.000000, -0.000000, 0.238291, 0.971194), "pos": Vector3(-0.000000, -0.000000, -0.267232)},
	"DEF-thigh.R": {"rot": Quaternion(0.779819, 0.224142, 0.292304, 0.506162), "pos": Vector3(-0.109879, 0.045223, -0.058980)},
	"DEF-thigh.R.001": {"rot": Quaternion(0.000000, -0.000000, -0.172911, 0.984937), "pos": Vector3(-0.000000, 0.000000, -0.282755)},
	"DEF-thumb.01.L": {"rot": Quaternion(-0.096042, 0.137340, -0.704721, 0.689407), "pos": Vector3(0.006845, 0.024040, -0.004530)},
	"DEF-thumb.01.R": {"rot": Quaternion(-0.064849, -0.171975, 0.708030, 0.681845), "pos": Vector3(-0.000173, 0.013796, 0.002322)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.256677, -0.034228, -0.024066, 0.965591), "pos": Vector3(-0.000000, -0.000000, -0.093568)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.180728, 0.028847, 0.008203, 0.983076), "pos": Vector3(0.000000, -0.000000, -0.084693)},
	"DEF-thumb.03.L": {"rot": Quaternion(0.119489, -0.018185, 0.020153, 0.992464), "pos": Vector3(-0.000000, 0.000000, -0.033892)},
	"DEF-thumb.03.R": {"rot": Quaternion(0.041445, 0.019741, -0.018707, 0.998771), "pos": Vector3(0.000000, 0.000000, -0.030667)},
	"DEF-toe.L": {"rot": Quaternion(-0.008633, -0.426846, -0.904094, 0.018486), "pos": Vector3(0.000000, -0.000000, -0.132224)},
	"DEF-toe.R": {"rot": Quaternion(0.000170, -0.186360, -0.982482, 0.000076), "pos": Vector3(-0.000000, 0.000000, -0.126772)},
	"DEF-tongue": {"rot": Quaternion(0.925368, 0.001326, 0.002372, 0.379061), "pos": Vector3(0.000651, -0.047858, -0.132246)},
	"DEF-tongue.001": {"rot": Quaternion(-0.179223, -0.000000, 0.000000, 0.983809), "pos": Vector3(0.000000, -0.000000, -0.024902)},
	"DEF-tongue.002": {"rot": Quaternion(-0.355450, 0.000000, -0.000000, 0.934695), "pos": Vector3(0.000000, -0.000000, -0.033059)},
	"DEF-upper_arm.L": {"rot": Quaternion(-0.607030, -0.099566, -0.602688, 0.508300), "pos": Vector3(-0.049064, -0.016517, -0.143284)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(-0.000000, 0.000000, -0.044246, 0.999021), "pos": Vector3(0.000000, 0.000000, -0.111406)},
	"DEF-upper_arm.R": {"rot": Quaternion(-0.308993, 0.079718, 0.694084, 0.645303), "pos": Vector3(0.001618, -0.036329, -0.124987)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(0.000000, 0.000000, -0.009402, 0.999956), "pos": Vector3(0.000000, -0.000000, -0.082564)},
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
