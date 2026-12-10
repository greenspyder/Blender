extends RefCounted
## Menu V2 — pose `cum` (clímax, com fluido).
##
## A Hibana na posição do `hibana_cum.blend`: reclinada/supina, a peça
## (o pênis novo, `penis.001`) na pelve (zona vaginal), o corpo PARADO
## no foco e o fluido (`cum.001`) em TRÊS ONDAS. A personagem age
## exatamente como no render nos frames de foco (740–840).
##
## Dados medidos no `hibana_cum.blend` (não copiar de outra
## personagem nem de outra pose):
## - Cena: frames 740–840. Armature da personagem `rig.002` (924
##   ossos), ação `kat.001`, frames 1–775. `body.011`: 6533 v / 6670 f,
##   SEM shape keys.
## - Postura no foco (idêntica em f779 e f820 — o corpo NÃO se move):
##   quadril (0.144, 0.066, 0.540), rotX -46.4°; cabeça (0.156, 0.047,
##   0.860). Quadril a 0,54 m e cabeça a 0,86 m: reclinada/supina,
##   tronco quase horizontal, cabeça só 0,32 m acima do quadril.
## - Pênis: `penis.001` + `RIG-Armature.001` (15 ossos),
##   `RIG-Armature.001Action` frames 2–831. Ponta em f779 (-0.065,
##   0.017, 0.458) e em f820 (-0.061, -0.003, 0.451): quase parada
##   (~20 mm). Ponta→quadril 229–233 mm, ponta→cabeça 460–465 mm:
##   a peça está na PELVE (zona vaginal), não na boca.
## - Câmera: `Dolly_Camera` em (-0.544, -0.230, 0.946), PARADA,
##   vista frontal-esquerda, ~0,85 m da pelve.
## - Fluido (`cum.001`, Grease Pencil, origem (-0.0771, 0.0762,
##   0.5815), na pelve): TRÊS ONDAS, 1 traço cada, crescendo em
##   pontos e segurando:
##     onda 1: f779–796 (`GP_Layer`), 11 → 58 pontos (2 traços a
##       partir de f788), cheia em f788;
##     onda 2: f800–820 (`GP_Layer.002`), 11 → 36 pontos, cheia em
##       f814;
##     onda 3: f820–839 (`GP_Layer.001`), 9 → 41 pontos, cheia em
##       f835.
##   Total: f779–839, 60 frames, 2,5 s a 24 fps. A onda 2 começa 4
##   frames depois do fim da 1; a 3 começa junto com o fim da 2.
## - SACO: como no `hibana_blow`, NÃO há contração no source
##   (`balls.bone` sem keyframes; a ejaculação é só o fluido).
##   Não inventar contração aqui.
##
## Fluido — decisão do dono (2026-12-09): tem que ser IDÊNTICO E
## BONITO ao desenhado pelo amplected (Grease Pencil `cum` /
## material `CUM.002`, fluido branco desenhado à mão), com TODAS as
## funções de gozar dentro (vagina E boca). Pode usar a técnica
## híbrida (animação + simulação) e descartar o jato do Claude se
## ele não der o visual idêntico. O jato do Claude é uma simulação
## física (comportamento: voa, cai, escorre) — ele NÃO parece
## automaticamente com o desenho. O visual do amplected é o alvo:
## branco, opaco, em forma de depósito/poça, crescendo em ondas.
## O gozar dentro é estado do loop: o fluido entra, fica dentro,
## depois vaza/escorre por gravidade, faz poça e estrias (V6-D2:
## escorrimento sobre as coxas internas com a peça fora; V4:
## filete entre as nádegas até o lençol; V8/V15: gotejamento por
## gravidade, poça/estrias).
##
## Enquadramento: derivado da câmera do Blender (frontal-esquerda,
## ~0,85 m da pelve). A estação reusa a base de apoio no chão (base
## 8, como `prone`) porque o corpo está reclinado no chão/cama; os
## valores de quadro seguem a estação vaginal legada (`rear`) e
## devem ser confirmados no aparelho (S25).

const ID := "cum"
const DISPLAY_NAME := "Cum / Clímax"
const SOURCE_BLEND := "blender-models/hibana_cum.blend"

## Perfil e modelo da personagem (totalmente Hibana — sem escolha).
const PROFILE_PATH := "res://rig/hibana.tres"
const MODEL_PATH := "res://assets/hibana.glb"
const SKELETON_PATH := "ArmatureHibana/Skeleton3D"

## Peça global nova (agente 2) e lineart (agente 3).
const PIECE_PATH := "res://assets/penis_hibana.glb"
const LINEART_PATH := "res://assets/hibana_lineart.glb"

## Linha do tempo do source (frames do Blender, 24 fps).
const FPS := 24.0
const FOCUS_START_FRAME := 740
const FOCUS_END_FRAME := 840
const ACTION_END_CHARACTER_FRAME := 775
const ACTION_END_PENIS_FRAME := 831

## Postura medida no foco (mundo, metros; idêntica em f779 e f820).
const HIPS_POS := Vector3(0.144, 0.066, 0.540)
const HIPS_ROTX_DEG := -46.4
const HEAD_POS := Vector3(0.156, 0.047, 0.860)
const PENIS_TIP_F779 := Vector3(-0.065, 0.017, 0.458)
const PENIS_TIP_F820 := Vector3(-0.061, -0.003, 0.451)
const CAMERA_POS := Vector3(-0.544, -0.230, 0.946)
const CAMERA_TO_PELVIS_M := 0.85

## O corpo NÃO se move no foco (postura congelada; só o fluido anima).
const BODY_FROZEN := true

## O saco NÃO contrai no source — declarado para ninguém inventar.
const BALLS_CONTRACT := false

## Fluido (`cum.001`): três ondas, 1 traço cada, crescendo em pontos.
const FLUID_START_FRAME := 779
const FLUID_END_FRAME := 839
const FLUID_WAVES := [
	{"start": 779, "full": 788, "end": 796, "points_start": 11, "points_full": 58},
	{"start": 800, "full": 814, "end": 820, "points_start": 11, "points_full": 36},
	{"start": 820, "full": 835, "end": 839, "points_start": 9, "points_full": 41},
]
const FLUID_WAVE_COUNT := 3
## Origem do objeto `cum.001` (na pelve), em metros.
const FLUID_ORIGIN := Vector3(-0.0771, 0.0762, 0.5815)

## Visual alvo do fluido: branco opaco, como o desenho do amplected
## (Grease Pencil `cum` / `CUM.002`). Não é o jato genérico do
## sandbox — é um depósito/poça branco, em ondas, com brilho leve.
const FLUID_COLOR := Color(1.0, 1.0, 1.0, 1.0)
const FLUID_GLOSS := 0.35

## Gozar dentro: o fluido entra e fica dentro como estado do loop,
## depois vaza/escorre por gravidade. Taxas em fração por segundo.
## (V6-D2, V4, V8/V15: escorrimento, filete, gotejamento, poça.)
const INSIDE_LEAK_RATE := 0.12
const INSIDE_DRIP_RATE := 0.08
const POOL_GROW_RATE := 0.10

## Enquadramento da estação (mesmas chaves do `POSITIONS` de
## `sex_positions.gd`). Base 8 = apoio no chão/cama (reclinada).
const STATION := {
	"name": "Cum / Clímax",
	"primary": "vaginal",
	"base": 8,
	"zoom": 1.00,
	"reach": 0.60,
	"height": 0.10,
	"floor": 0.04,
	"push": 0.085,
	"face": "front",
	"pose": "cum",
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


## A pose tem movimento só no fluido (o corpo está parado no foco).
func has_motion() -> bool:
	return true


## O corpo não se move no foco; só o fluido anima.
func body_frozen() -> bool:
	return BODY_FROZEN


## A lineart alinha nesta pose; ela deve ser mostrada.
func lineart_visible() -> bool:
	return true


## A peça está na pelve (zona vaginal) nesta pose.
func primary_zone() -> String:
	return "vaginal"


## O saco não contrai no source; o valor fica aqui para o runtime não
## procurar (nem inventar) uma contração.
func balls_contract() -> bool:
	return BALLS_CONTRACT


## Enquadramento (mesmas chaves do `POSITIONS` de `sex_positions.gd`).
func station_spec() -> Dictionary:
	return STATION.duplicate()


## Coloca a personagem na pose: na origem, de frente para +Z (a frente
## da malha), sem rotação. A postura reclinada é a base 8 da estação
## (`sex_positions.gd`), aplicada pelo runtime — os ângulos de corpo
## do `hibana_cum` foram medidos só como referência de postura
## (quadril/cabeça), não como rotação osso a osso.
## Postura base medida no Blender (frame 760, meio do foco 740-780),
## Delta sobre o repouso do GLB (tentativa delta): a malha do GLB e a forma do frame 2; a pose absoluta aplicava a deformacao duas vezes.
## no espaco do esqueleto Godot (rot como Quaternion, pos como Vector3).
## Conversao CORRIGIDA: local = G[pai Godot]^-1 * G[osso], com o offset
## de cena removido so por translacao e a raiz Godot em repouso como pai
## do DEF-spine; um unico frame (nao media) para a hierarquia ficar
## consistente; ordem (w,x,y,z) do construtor mathutils corrigida.
## O palco aplica antes do movimento; o corpo fica congelado nesta
## postura (so o fluido anima, como estado).
const BASE_POSE := {
	"DEF-ass.L": {"rot": Quaternion(0.849016, 0.279465, -0.373398, -0.248282), "pos": Vector3(0.161341, 0.055407, -0.020475), "scale": Vector3(0.795011, 0.799995, 0.789789)},
	"DEF-ass.R": {"rot": Quaternion(0.874673, -0.118726, 0.449703, -0.136448), "pos": Vector3(-0.096970, 0.063332, 0.026790), "scale": Vector3(0.795735, 0.800824, 0.788218)},
	"DEF-breast.L": {"rot": Quaternion(0.060427, 0.211249, 0.974729, -0.040324), "pos": Vector3(0.090766, 0.093400, -0.053065), "scale": Vector3(1.091226, 1.096647, 1.093488)},
	"DEF-breast.R": {"rot": Quaternion(0.039633, 0.238256, 0.969896, 0.031070), "pos": Vector3(-0.090265, 0.093807, -0.052693), "scale": Vector3(1.092079, 1.095464, 1.093363)},
	"DEF-brow.B.L": {"rot": Quaternion(0.041358, 0.564069, 0.506124, 0.651117), "pos": Vector3(0.123331, 0.069158, 0.144624), "scale": Vector3(0.999622, 1.000007, 1.000373)},
	"DEF-brow.B.L.001": {"rot": Quaternion(-0.229646, 0.003157, 0.014037, 0.973168), "pos": Vector3(-0.000000, 0.034678, -0.000001), "scale": Vector3(1.000290, 0.999383, 1.000327)},
	"DEF-brow.B.L.002": {"rot": Quaternion(-0.259088, 0.007994, 0.051427, 0.964450), "pos": Vector3(0.000000, 0.035311, 0.000000), "scale": Vector3(1.000050, 0.999644, 1.000306)},
	"DEF-brow.B.L.003": {"rot": Quaternion(-0.197532, 0.004250, 0.070657, 0.977738), "pos": Vector3(-0.000001, 0.020230, 0.000001), "scale": Vector3(0.999771, 1.000305, 0.999925)},
	"DEF-brow.B.L.004": {"rot": Quaternion(-0.432922, 0.111757, 0.894449, 0.007099), "pos": Vector3(0.032512, 0.073462, 0.181928), "scale": Vector3(0.999920, 1.000001, 1.000080)},
	"DEF-brow.B.R": {"rot": Quaternion(0.041357, -0.564069, -0.506124, 0.651118), "pos": Vector3(-0.123333, 0.069157, 0.144625), "scale": Vector3(0.999622, 1.000007, 1.000372)},
	"DEF-brow.B.R.001": {"rot": Quaternion(-0.229646, -0.003156, -0.014038, 0.973168), "pos": Vector3(-0.000000, 0.034678, -0.000000), "scale": Vector3(1.000290, 0.999384, 1.000327)},
	"DEF-brow.B.R.002": {"rot": Quaternion(-0.259085, -0.007993, -0.051423, 0.964452), "pos": Vector3(-0.000000, 0.035312, -0.000001), "scale": Vector3(1.000056, 0.999634, 1.000310)},
	"DEF-brow.B.R.003": {"rot": Quaternion(-0.197540, -0.004252, -0.070667, 0.977735), "pos": Vector3(-0.000000, 0.020229, 0.000001), "scale": Vector3(0.999758, 1.000328, 0.999915)},
	"DEF-brow.B.R.004": {"rot": Quaternion(0.432923, 0.111758, 0.894448, -0.007097), "pos": Vector3(-0.032515, 0.073462, 0.181928), "scale": Vector3(0.999919, 1.000001, 1.000079)},
	"DEF-brow.T.L": {"rot": Quaternion(-0.051886, -0.390876, -0.016547, 0.918831), "pos": Vector3(0.126826, 0.033004, 0.129647), "scale": Vector3(0.999990, 0.999999, 1.000010)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.646080, -0.312675, 0.189407, 0.670030), "pos": Vector3(0.131748, 0.101829, 0.123936), "scale": Vector3(1.000666, 1.000001, 0.999334)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.220431, -0.002640, 0.256166, 0.941160), "pos": Vector3(0.000001, 0.087773, -0.000000), "scale": Vector3(1.000312, 0.999409, 1.000278)},
	"DEF-brow.T.L.003": {"rot": Quaternion(0.791935, -0.218188, 0.554853, 0.131797), "pos": Vector3(0.030207, 0.097742, 0.200899), "scale": Vector3(0.999800, 1.000000, 1.000202)},
	"DEF-brow.T.R": {"rot": Quaternion(-0.051886, 0.390875, 0.016547, 0.918831), "pos": Vector3(-0.126827, 0.033004, 0.129647), "scale": Vector3(0.999992, 0.999998, 1.000010)},
	"DEF-brow.T.R.001": {"rot": Quaternion(0.646079, 0.312675, -0.189406, 0.670031), "pos": Vector3(-0.131750, 0.101830, 0.123936), "scale": Vector3(1.000666, 1.000001, 0.999334)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.220434, 0.002639, -0.256166, 0.941159), "pos": Vector3(-0.000001, 0.087773, 0.000000), "scale": Vector3(1.000311, 0.999411, 1.000278)},
	"DEF-brow.T.R.003": {"rot": Quaternion(0.791936, 0.218188, -0.554853, 0.131797), "pos": Vector3(-0.030208, 0.097742, 0.200899), "scale": Vector3(0.999800, 1.000000, 1.000201)},
	"DEF-cheek.B.L": {"rot": Quaternion(-0.564707, -0.295244, -0.342639, 0.690316), "pos": Vector3(0.033814, -0.059402, 0.194184), "scale": Vector3(1.000592, 1.000000, 0.999408)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.652830, 0.000204, 0.079142, 0.753359), "pos": Vector3(-0.000000, 0.113510, 0.000001), "scale": Vector3(0.999261, 1.000644, 1.000096)},
	"DEF-cheek.B.R": {"rot": Quaternion(-0.564706, 0.295244, 0.342638, 0.690317), "pos": Vector3(-0.033816, -0.059401, 0.194184), "scale": Vector3(1.000592, 1.000000, 0.999408)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.652829, -0.000204, -0.079141, 0.753360), "pos": Vector3(0.000000, 0.113510, -0.000001), "scale": Vector3(0.999264, 1.000639, 1.000098)},
	"DEF-cheek.T.L": {"rot": Quaternion(0.810033, -0.361686, -0.417486, 0.196811), "pos": Vector3(0.126826, 0.033004, 0.129647), "scale": Vector3(0.999503, 1.000000, 1.000498)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.368015, 0.008500, 0.499513, 0.784206), "pos": Vector3(0.000001, 0.074058, 0.000000), "scale": Vector3(1.000172, 0.999548, 1.000280)},
	"DEF-cheek.T.R": {"rot": Quaternion(0.810033, 0.361686, 0.417486, 0.196811), "pos": Vector3(-0.126827, 0.033004, 0.129647), "scale": Vector3(0.999504, 0.999999, 1.000498)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.368015, -0.008500, -0.499513, 0.784206), "pos": Vector3(0.000000, 0.074058, -0.000001), "scale": Vector3(1.000174, 0.999544, 1.000281)},
	"DEF-chin": {"rot": Quaternion(-0.680441, -0.000000, -0.000000, 0.732802), "pos": Vector3(0.000000, 0.178153, 0.000000), "scale": Vector3(1.000783, 1.000012, 0.999205)},
	"DEF-chin.001": {"rot": Quaternion(-0.531357, 0.000000, 0.000000, 0.847148), "pos": Vector3(0.000000, 0.022958, 0.000000), "scale": Vector3(0.999693, 1.000958, 0.999350)},
	"DEF-chin.L": {"rot": Quaternion(-0.488351, 0.002462, 0.271699, 0.829269), "pos": Vector3(-0.000000, 0.088358, -0.000000), "scale": Vector3(0.999959, 1.000123, 0.999919)},
	"DEF-chin.R": {"rot": Quaternion(-0.488352, -0.002462, -0.271699, 0.829269), "pos": Vector3(-0.000000, 0.088359, -0.000001), "scale": Vector3(0.999958, 1.000123, 0.999919)},
	"DEF-ear.L": {"rot": Quaternion(-0.008924, -0.100294, -0.076266, 0.991990), "pos": Vector3(0.136241, -0.013793, 0.054824), "scale": Vector3(1.000000, 1.000000, 0.999999)},
	"DEF-ear.L.001": {"rot": Quaternion(-0.404750, -0.002698, -0.173520, 0.897809), "pos": Vector3(-0.000000, 0.045570, -0.000000), "scale": Vector3(1.000467, 0.999999, 0.999535)},
	"DEF-ear.L.002": {"rot": Quaternion(0.873840, 0.008415, 0.371833, -0.313167), "pos": Vector3(0.009500, 0.064059, -0.021941), "scale": Vector3(0.999874, 0.999994, 1.000133)},
	"DEF-ear.L.003": {"rot": Quaternion(-0.535350, 0.003444, -0.192994, 0.822278), "pos": Vector3(-0.000000, 0.041812, -0.000001), "scale": Vector3(1.000032, 1.000549, 0.999420)},
	"DEF-ear.L.004": {"rot": Quaternion(0.660248, 0.003172, 0.261726, 0.703961), "pos": Vector3(0.010692, 0.000264, -0.027302), "scale": Vector3(1.000699, 1.000000, 0.999302)},
	"DEF-ear.R": {"rot": Quaternion(-0.008924, 0.100293, 0.076266, 0.991991), "pos": Vector3(-0.136243, -0.013793, 0.054824), "scale": Vector3(1.000000, 1.000000, 0.999999)},
	"DEF-ear.R.001": {"rot": Quaternion(-0.404751, 0.002699, 0.173521, 0.897808), "pos": Vector3(0.000001, 0.045571, 0.000000), "scale": Vector3(1.000467, 0.999999, 0.999535)},
	"DEF-ear.R.002": {"rot": Quaternion(0.873840, -0.008415, -0.371833, -0.313166), "pos": Vector3(-0.009500, 0.064059, -0.021941), "scale": Vector3(0.999874, 0.999995, 1.000132)},
	"DEF-ear.R.003": {"rot": Quaternion(-0.535351, -0.003445, 0.192994, 0.822278), "pos": Vector3(-0.000000, 0.041812, 0.000000), "scale": Vector3(1.000034, 1.000546, 0.999421)},
	"DEF-ear.R.004": {"rot": Quaternion(0.660248, -0.003172, -0.261726, 0.703961), "pos": Vector3(-0.010692, 0.000264, -0.027301), "scale": Vector3(1.000699, 1.000001, 0.999302)},
	"DEF-eye.L": {"rot": Quaternion(0.037668, 0.722384, 0.690384, 0.010617), "pos": Vector3(0.058226, 0.042088, 0.128848), "scale": Vector3(0.999998, 1.000000, 1.000001)},
	"DEF-eye.R": {"rot": Quaternion(-0.037668, 0.722384, 0.690384, -0.010617), "pos": Vector3(-0.058229, 0.042088, 0.128847), "scale": Vector3(0.999998, 1.000001, 1.000000)},
	"DEF-eye_iris.L": {"rot": Quaternion(0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000001, 0.035796, -0.000000), "scale": Vector3(1.000000, 1.000001, 0.999999)},
	"DEF-eye_iris.R": {"rot": Quaternion(0.000000, -0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, 0.035798, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_master.L": {"rot": Quaternion(-0.002298, 0.000002, -0.022814, 0.999737), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(0.999999, 1.000002, 1.000000)},
	"DEF-eye_master.R": {"rot": Quaternion(-0.002298, -0.000002, 0.022814, 0.999737), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(0.999999, 1.000002, 1.000000)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.128512, -0.012000, -0.044916, 0.990618), "pos": Vector3(-0.000689, 0.070385, 0.000215), "scale": Vector3(1.000000, 0.999999, 0.999999)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.243676, 0.021950, 0.006498, 0.969586), "pos": Vector3(0.003351, 0.086140, 0.005672), "scale": Vector3(1.000056, 1.001043, 0.998913)},
	"DEF-f_index.02.L": {"rot": Quaternion(0.111573, 0.001199, -0.015073, 0.993641), "pos": Vector3(-0.000000, 0.050257, -0.000004), "scale": Vector3(1.000000, 1.001466, 0.998537)},
	"DEF-f_index.02.R": {"rot": Quaternion(0.249524, -0.008399, 0.017470, 0.968175), "pos": Vector3(-0.000000, 0.050603, -0.000007), "scale": Vector3(1.000032, 1.004257, 0.995720)},
	"DEF-f_index.03.L": {"rot": Quaternion(0.230360, 0.009427, 0.007036, 0.973034), "pos": Vector3(0.000000, 0.027771, -0.000006), "scale": Vector3(1.000007, 1.003647, 0.996362)},
	"DEF-f_index.03.R": {"rot": Quaternion(0.362585, -0.010184, -0.005593, 0.931878), "pos": Vector3(0.000000, 0.027963, -0.000012), "scale": Vector3(0.999981, 1.006336, 0.993767)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.063701, -0.070811, 0.057247, 0.993806), "pos": Vector3(0.000114, 0.071180, -0.000438), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-f_middle.01.R": {"rot": Quaternion(0.182117, 0.064873, -0.089693, 0.977026), "pos": Vector3(0.007060, 0.078521, 0.001823), "scale": Vector3(0.999918, 1.000890, 0.999202)},
	"DEF-f_middle.02.L": {"rot": Quaternion(0.128644, 0.025115, -0.027890, 0.990980), "pos": Vector3(-0.000000, 0.059834, -0.000005), "scale": Vector3(1.000000, 1.000928, 0.999075)},
	"DEF-f_middle.02.R": {"rot": Quaternion(0.266386, -0.020114, 0.031044, 0.963156), "pos": Vector3(0.000001, 0.060245, -0.000008), "scale": Vector3(0.999999, 1.003836, 0.996170)},
	"DEF-f_middle.03.L": {"rot": Quaternion(0.221078, -0.025555, 0.009913, 0.974871), "pos": Vector3(0.000000, 0.025066, -0.000006), "scale": Vector3(1.000021, 1.003102, 0.996884)},
	"DEF-f_middle.03.R": {"rot": Quaternion(0.353630, 0.023934, -0.013177, 0.934986), "pos": Vector3(-0.000001, 0.025237, -0.000012), "scale": Vector3(1.000076, 1.006227, 0.993772)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(0.032005, -0.063840, 0.147957, 0.986412), "pos": Vector3(0.000751, 0.072487, 0.000036), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(0.149194, 0.046334, -0.180854, 0.971023), "pos": Vector3(0.012228, 0.094356, 0.002561), "scale": Vector3(0.999802, 1.000818, 0.999391)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(0.119285, -0.029263, 0.050610, 0.991137), "pos": Vector3(0.000001, 0.044282, -0.000004), "scale": Vector3(1.000002, 1.000613, 0.999389)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(0.256894, 0.027081, -0.055152, 0.964484), "pos": Vector3(-0.000001, 0.044586, -0.000008), "scale": Vector3(1.000067, 1.003130, 0.996798)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(0.212476, -0.030600, 0.021524, 0.976450), "pos": Vector3(0.000001, 0.019634, -0.000006), "scale": Vector3(1.000174, 1.002434, 0.997404)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(0.345615, 0.027104, -0.025003, 0.937652), "pos": Vector3(-0.000001, 0.019768, -0.000011), "scale": Vector3(1.000371, 1.005059, 0.994627)},
	"DEF-f_ring.01.L": {"rot": Quaternion(0.041020, -0.007550, 0.118805, 0.992041), "pos": Vector3(0.000651, 0.072232, -0.000215), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-f_ring.01.R": {"rot": Quaternion(0.160042, -0.005679, -0.146517, 0.976159), "pos": Vector3(0.006089, 0.077276, 0.002037), "scale": Vector3(0.999825, 1.000809, 0.999376)},
	"DEF-f_ring.02.L": {"rot": Quaternion(0.119550, -0.000565, 0.006798, 0.992805), "pos": Vector3(-0.000000, 0.060164, -0.000004), "scale": Vector3(1.000000, 1.000508, 0.999493)},
	"DEF-f_ring.02.R": {"rot": Quaternion(0.257712, 0.005127, -0.007963, 0.966175), "pos": Vector3(0.000000, 0.060579, -0.000009), "scale": Vector3(0.999996, 1.003184, 0.996823)},
	"DEF-f_ring.03.L": {"rot": Quaternion(0.221932, -0.061553, 0.018840, 0.972935), "pos": Vector3(0.000002, 0.023718, -0.000006), "scale": Vector3(1.000209, 1.002754, 0.997044)},
	"DEF-f_ring.03.R": {"rot": Quaternion(0.354287, 0.058226, -0.026846, 0.932936), "pos": Vector3(-0.000002, 0.023880, -0.000010), "scale": Vector3(1.000457, 1.005751, 0.993849)},
	"DEF-foot.L": {"rot": Quaternion(-0.619185, 0.035406, -0.206203, 0.756860), "pos": Vector3(0.000000, 0.238055, 0.000001), "scale": Vector3(1.001862, 1.078699, 0.927982)},
	"DEF-foot.R": {"rot": Quaternion(-0.801629, 0.054692, 0.102324, 0.586455), "pos": Vector3(0.000001, 0.238056, 0.000001), "scale": Vector3(0.928636, 0.951086, 1.141763)},
	"DEF-forearm.L": {"rot": Quaternion(0.317609, 0.183784, -0.095861, 0.925289), "pos": Vector3(0.011881, 0.113901, -0.023869), "scale": Vector3(0.972207, 0.972207, 0.972207)},
	"DEF-forearm.L.001": {"rot": Quaternion(-0.001956, 0.138709, -0.005368, 0.990317), "pos": Vector3(0.013206, 0.113955, -0.007849), "scale": Vector3(0.783050, 1.253348, 0.816561)},
	"DEF-forearm.R": {"rot": Quaternion(0.113157, -0.249654, 0.022726, 0.961432), "pos": Vector3(-0.016279, 0.110656, -0.027997), "scale": Vector3(0.980496, 0.922127, 1.102315)},
	"DEF-forearm.R.001": {"rot": Quaternion(0.004977, 0.002617, -0.001438, 0.999983), "pos": Vector3(-0.022764, 0.087429, -0.011685), "scale": Vector3(0.916663, 0.916663, 0.916663)},
	"DEF-forehead.L": {"rot": Quaternion(0.705485, -0.012362, 0.705353, 0.067933), "pos": Vector3(0.035283, 0.142045, 0.197388), "scale": Vector3(0.999543, 1.000001, 1.000457)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.768575, -0.013400, 0.621036, 0.153057), "pos": Vector3(0.081552, 0.144210, 0.181655), "scale": Vector3(0.999620, 0.999998, 1.000382)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.937083, -0.048460, 0.345072, 0.021243), "pos": Vector3(0.135651, 0.138547, 0.123702), "scale": Vector3(1.000074, 0.999998, 0.999929)},
	"DEF-forehead.R": {"rot": Quaternion(0.705489, 0.012362, -0.705350, 0.067933), "pos": Vector3(-0.035284, 0.142045, 0.197388), "scale": Vector3(0.999543, 1.000001, 1.000456)},
	"DEF-forehead.R.001": {"rot": Quaternion(0.768576, 0.013401, -0.621035, 0.153058), "pos": Vector3(-0.081553, 0.144210, 0.181655), "scale": Vector3(0.999625, 0.999989, 1.000386)},
	"DEF-forehead.R.002": {"rot": Quaternion(0.937084, 0.048460, -0.345072, 0.021242), "pos": Vector3(-0.135653, 0.138547, 0.123702), "scale": Vector3(1.000074, 0.999998, 0.999928)},
	"DEF-hand.L": {"rot": Quaternion(0.271035, 0.138477, 0.004977, 0.952544), "pos": Vector3(0.017343, 0.091059, -0.004466), "scale": Vector3(0.895453, 0.895453, 0.895453)},
	"DEF-hand.R": {"rot": Quaternion(0.217256, 0.003217, -0.036894, 0.975412), "pos": Vector3(-0.025037, 0.095171, -0.013826), "scale": Vector3(0.980131, 0.980131, 0.980131)},
	"DEF-jaw": {"rot": Quaternion(-0.410671, 0.000001, -0.000000, 0.911783), "pos": Vector3(0.000000, 0.135587, 0.048109), "scale": Vector3(1.000917, 1.000000, 0.999083)},
	"DEF-jaw.L": {"rot": Quaternion(0.290847, -0.046965, 0.161743, 0.941829), "pos": Vector3(0.135876, 0.000000, 0.000001), "scale": Vector3(1.000365, 1.000002, 0.999635)},
	"DEF-jaw.L.001": {"rot": Quaternion(-0.300594, 0.000682, 0.160803, 0.940098), "pos": Vector3(0.000001, 0.068086, 0.000000), "scale": Vector3(1.000230, 0.999784, 0.999985)},
	"DEF-jaw.R": {"rot": Quaternion(0.290847, 0.046965, -0.161743, 0.941829), "pos": Vector3(-0.135877, -0.000000, 0.000000), "scale": Vector3(1.000365, 1.000001, 0.999635)},
	"DEF-jaw.R.001": {"rot": Quaternion(-0.300595, -0.000683, -0.160804, 0.940098), "pos": Vector3(-0.000000, 0.068087, 0.000001), "scale": Vector3(1.000230, 0.999784, 0.999985)},
	"DEF-jaw_master": {"rot": Quaternion(0.949135, -0.000000, 0.000000, 0.314870), "pos": Vector3(-0.000000, 0.014011, 0.065754), "scale": Vector3(1.000001, 1.000000, 1.000000)},
	"DEF-lid.B.L": {"rot": Quaternion(0.219076, -0.554824, 0.630232, 0.496975), "pos": Vector3(0.020580, 0.039414, -0.007268), "scale": Vector3(0.999780, 1.000004, 1.000218)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.106957, -0.017453, -0.129310, 0.985664), "pos": Vector3(0.000001, 0.009839, 0.000001), "scale": Vector3(1.000216, 0.999581, 1.000202)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.244609, -0.025379, -0.152728, 0.957182), "pos": Vector3(-0.000001, 0.012902, -0.000001), "scale": Vector3(1.000112, 0.999646, 1.000244)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.022344, -0.014052, -0.330121, 0.943570), "pos": Vector3(0.000001, 0.014825, -0.000001), "scale": Vector3(1.000042, 1.000354, 0.999604)},
	"DEF-lid.B.R": {"rot": Quaternion(-0.219067, -0.554828, 0.630239, -0.496965), "pos": Vector3(-0.020581, 0.039413, -0.007267), "scale": Vector3(0.999753, 1.000059, 1.000190)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.106956, 0.017450, 0.129337, 0.985661), "pos": Vector3(0.000001, 0.009839, -0.000000), "scale": Vector3(1.000252, 0.999507, 1.000241)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.244611, 0.025382, 0.152716, 0.957183), "pos": Vector3(-0.000001, 0.012903, 0.000000), "scale": Vector3(1.000098, 0.999668, 1.000235)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.022341, 0.014052, 0.330121, 0.943570), "pos": Vector3(-0.000000, 0.014823, -0.000000), "scale": Vector3(1.000055, 1.000327, 0.999619)},
	"DEF-lid.T.L": {"rot": Quaternion(0.590386, 0.386223, -0.004933, 0.708697), "pos": Vector3(-0.021209, 0.034009, -0.000835), "scale": Vector3(0.999996, 1.000040, 0.999967)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.143518, 0.034901, -0.359482, 0.921389), "pos": Vector3(0.000000, 0.011555, 0.000000), "scale": Vector3(1.000287, 0.999127, 1.000587)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.170332, 0.033725, -0.199423, 0.964407), "pos": Vector3(-0.000000, 0.016796, -0.000000), "scale": Vector3(1.000193, 0.999637, 1.000170)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.245905, 0.000194, -0.316800, 0.916061), "pos": Vector3(-0.000001, 0.011415, -0.000000), "scale": Vector3(0.999828, 1.000510, 0.999664)},
	"DEF-lid.T.R": {"rot": Quaternion(0.590387, -0.386222, 0.004932, 0.708697), "pos": Vector3(0.021208, 0.034009, -0.000834), "scale": Vector3(0.999979, 1.000073, 0.999949)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.143518, -0.034901, 0.359476, 0.921391), "pos": Vector3(0.000000, 0.011554, -0.000000), "scale": Vector3(1.000284, 0.999115, 1.000603)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.170331, -0.033726, 0.199423, 0.964407), "pos": Vector3(0.000000, 0.016797, 0.000000), "scale": Vector3(1.000199, 0.999627, 1.000174)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.245907, -0.000197, 0.316810, 0.916057), "pos": Vector3(0.000001, 0.011414, -0.000001), "scale": Vector3(0.999815, 1.000538, 0.999647)},
	"DEF-lip.B.L": {"rot": Quaternion(-0.479615, -0.440837, -0.415558, 0.634779), "pos": Vector3(-0.000000, -0.071062, 0.208979), "scale": Vector3(1.000450, 0.999997, 0.999553)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.085910, 0.029631, 0.159698, 0.982974), "pos": Vector3(0.000000, 0.018577, -0.000000), "scale": Vector3(0.999925, 1.000242, 0.999833)},
	"DEF-lip.B.R": {"rot": Quaternion(-0.479617, 0.440835, 0.415558, 0.634778), "pos": Vector3(-0.000000, -0.071062, 0.208979), "scale": Vector3(1.000454, 0.999992, 0.999556)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.085914, -0.029632, -0.159697, 0.982974), "pos": Vector3(-0.000000, 0.018579, -0.000000), "scale": Vector3(0.999920, 1.000252, 0.999828)},
	"DEF-lip.T.L": {"rot": Quaternion(-0.635585, -0.379879, -0.407629, 0.534380), "pos": Vector3(-0.000000, -0.052668, 0.216827), "scale": Vector3(1.000509, 0.999993, 0.999499)},
	"DEF-lip.T.L.001": {"rot": Quaternion(0.000359, -0.081729, 0.194800, 0.977432), "pos": Vector3(0.000001, 0.019884, 0.000000), "scale": Vector3(0.999989, 1.000188, 0.999823)},
	"DEF-lip.T.R": {"rot": Quaternion(-0.635582, 0.379882, 0.407629, 0.534381), "pos": Vector3(-0.000000, -0.052668, 0.216827), "scale": Vector3(1.000501, 1.000008, 0.999491)},
	"DEF-lip.T.R.001": {"rot": Quaternion(0.000356, 0.081730, -0.194809, 0.977430), "pos": Vector3(-0.000001, 0.019885, 0.000000), "scale": Vector3(0.999999, 1.000164, 0.999837)},
	"DEF-nose": {"rot": Quaternion(0.975852, -0.000000, 0.000000, 0.218435), "pos": Vector3(-0.000000, 0.044404, 0.198851), "scale": Vector3(1.000552, 0.999993, 0.999455)},
	"DEF-nose.001": {"rot": Quaternion(-0.143587, 0.000000, -0.000000, 0.989638), "pos": Vector3(-0.000001, 0.028350, 0.000000), "scale": Vector3(1.000116, 0.999860, 1.000025)},
	"DEF-nose.002": {"rot": Quaternion(0.969748, 0.000000, 0.000000, -0.244106), "pos": Vector3(-0.000001, -0.009574, 0.236258), "scale": Vector3(1.000568, 1.000000, 0.999432)},
	"DEF-nose.003": {"rot": Quaternion(0.257598, 0.000000, -0.000000, 0.966252), "pos": Vector3(0.000000, 0.019785, 0.000000), "scale": Vector3(1.000229, 0.999808, 0.999964)},
	"DEF-nose.004": {"rot": Quaternion(0.995807, -0.000000, 0.000000, 0.091475), "pos": Vector3(-0.000001, -0.035138, 0.213787), "scale": Vector3(1.000459, 1.000044, 0.999497)},
	"DEF-nose.L": {"rot": Quaternion(-0.000044, -0.177226, 0.007995, 0.984138), "pos": Vector3(-0.000000, 0.057656, -0.000000), "scale": Vector3(0.999999, 1.000001, 1.000000)},
	"DEF-nose.L.001": {"rot": Quaternion(-0.134583, 0.815650, 0.498545, 0.260873), "pos": Vector3(0.021420, -0.030378, 0.203104), "scale": Vector3(1.000634, 0.999999, 0.999367)},
	"DEF-nose.R": {"rot": Quaternion(-0.000045, 0.177226, -0.007995, 0.984138), "pos": Vector3(-0.000001, 0.057656, 0.000001), "scale": Vector3(1.000001, 0.999998, 1.000001)},
	"DEF-nose.R.001": {"rot": Quaternion(0.134583, 0.815650, 0.498546, -0.260873), "pos": Vector3(-0.021421, -0.030377, 0.203104), "scale": Vector3(1.000634, 1.000000, 0.999367)},
	"DEF-palm.01.L": {"rot": Quaternion(0.012483, 0.735520, 0.073815, 0.673355), "pos": Vector3(-0.002438, 0.022886, 0.013469), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-palm.01.R": {"rot": Quaternion(0.012482, -0.735519, -0.073815, 0.673355), "pos": Vector3(0.002438, 0.022886, 0.013471), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-palm.02.L": {"rot": Quaternion(-0.003359, 0.740178, -0.008757, 0.672345), "pos": Vector3(-0.005718, 0.026009, 0.000294), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-palm.02.R": {"rot": Quaternion(-0.003358, -0.740178, 0.008757, 0.672345), "pos": Vector3(0.005718, 0.026009, 0.000295), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-palm.03.L": {"rot": Quaternion(-0.026702, 0.705052, -0.051861, 0.706752), "pos": Vector3(-0.006326, 0.025457, -0.012324), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-palm.03.R": {"rot": Quaternion(-0.026702, -0.705052, 0.051861, 0.706752), "pos": Vector3(0.006327, 0.025457, -0.012324), "scale": Vector3(1.000000, 0.999999, 1.000001)},
	"DEF-palm.04.L": {"rot": Quaternion(-0.035085, 0.741244, -0.079435, 0.665595), "pos": Vector3(-0.005608, 0.023181, -0.024621), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.04.R": {"rot": Quaternion(-0.035085, -0.741244, 0.079435, 0.665595), "pos": Vector3(0.005608, 0.023180, -0.024621), "scale": Vector3(0.999999, 0.999999, 1.000000)},
	"DEF-pelvis.L": {"rot": Quaternion(0.211023, 0.898944, 0.271076, -0.271822), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(0.995201, 0.985720, 1.020181)},
	"DEF-pelvis.R": {"rot": Quaternion(-0.190509, 0.903437, 0.264717, 0.278269), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(1.005000, 1.011787, 0.984428)},
	"DEF-shin.L": {"rot": Quaternion(0.904477, -0.016330, -0.248164, 0.346511), "pos": Vector3(-0.000002, 0.230043, -0.000010), "scale": Vector3(0.976462, 1.063395, 0.963811)},
	"DEF-shin.L.001": {"rot": Quaternion(0.000000, 0.053836, -0.000000, 0.998550), "pos": Vector3(0.000000, 0.238056, -0.000001), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-shin.R": {"rot": Quaternion(0.912408, -0.097375, 0.209310, 0.337963), "pos": Vector3(0.000003, 0.230043, -0.000006), "scale": Vector3(1.050805, 0.877960, 1.086961)},
	"DEF-shin.R.001": {"rot": Quaternion(0.000001, 0.060120, 0.000000, 0.998191), "pos": Vector3(-0.000001, 0.238055, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shoulder.L": {"rot": Quaternion(-0.423377, -0.422808, -0.566939, 0.566185), "pos": Vector3(0.031156, 0.116517, 0.002148), "scale": Vector3(0.999081, 0.998842, 1.002093)},
	"DEF-shoulder.R": {"rot": Quaternion(-0.422808, 0.423377, 0.566185, 0.566939), "pos": Vector3(-0.058526, 0.159118, -0.023254), "scale": Vector3(0.999081, 0.998842, 1.002093)},
	"DEF-spine": {"rot": Quaternion(0.478470, -0.434743, -0.423757, 0.634425), "pos": Vector3(0.305834, -0.030995, 0.172389), "scale": Vector3(1.280577, 1.248937, 1.245233)},
	"DEF-spine.001": {"rot": Quaternion(-0.082112, -0.016349, -0.096263, 0.991828), "pos": Vector3(0.000004, 0.148373, 0.000008), "scale": Vector3(1.039859, 0.926922, 1.037535)},
	"DEF-spine.002": {"rot": Quaternion(0.304787, -0.025981, 0.003938, 0.952058), "pos": Vector3(-0.000000, 0.140003, 0.000017), "scale": Vector3(0.990480, 0.583627, 1.045670)},
	"DEF-spine.003": {"rot": Quaternion(-0.439217, -0.034324, 0.035370, 0.897028), "pos": Vector3(-0.000001, 0.115116, -0.000018), "scale": Vector3(0.766291, 1.048395, 1.235023)},
	"DEF-spine.004": {"rot": Quaternion(0.346420, 0.022611, -0.050187, 0.936463), "pos": Vector3(0.000003, 0.106374, 0.000002), "scale": Vector3(1.109136, 0.811976, 1.110392)},
	"DEF-spine.005": {"rot": Quaternion(-0.024186, -0.060807, -0.002885, 0.997852), "pos": Vector3(0.000001, 0.067644, 0.000001), "scale": Vector3(1.001137, 0.997235, 1.002072)},
	"DEF-spine.006": {"rot": Quaternion(0.028086, -0.029807, 0.063534, 0.997139), "pos": Vector3(-0.000004, 0.067510, 0.000003), "scale": Vector3(0.943312, 1.284087, 0.939658)},
	"DEF-teeth.B": {"rot": Quaternion(0.884117, 0.000000, -0.000000, 0.467266), "pos": Vector3(-0.000000, 0.146238, -0.054980), "scale": Vector3(0.999999, 1.000000, 1.000000)},
	"DEF-teeth.T": {"rot": Quaternion(-0.721881, -0.000000, -0.000000, 0.692017), "pos": Vector3(-0.000001, -0.039928, 0.202464), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-temple.L": {"rot": Quaternion(0.995032, -0.093055, 0.010779, -0.033693), "pos": Vector3(0.149499, 0.086285, 0.070849), "scale": Vector3(1.000436, 1.000000, 0.999565)},
	"DEF-temple.R": {"rot": Quaternion(0.995032, 0.093055, -0.010778, -0.033693), "pos": Vector3(-0.149501, 0.086285, 0.070849), "scale": Vector3(1.000435, 1.000001, 0.999564)},
	"DEF-thigh.L": {"rot": Quaternion(0.909167, 0.288645, -0.040693, 0.297395), "pos": Vector3(0.159682, 0.056761, -0.020649), "scale": Vector3(0.777085, 0.816355, 0.791742)},
	"DEF-thigh.L.001": {"rot": Quaternion(0.000000, -0.137274, -0.000000, 0.990533), "pos": Vector3(0.000000, 0.230022, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thigh.R": {"rot": Quaternion(0.793788, -0.421215, 0.375288, 0.227239), "pos": Vector3(-0.095499, 0.064833, 0.026304), "scale": Vector3(0.819901, 0.748280, 0.818679)},
	"DEF-thigh.R.001": {"rot": Quaternion(0.000000, -0.085022, -0.000000, 0.996379), "pos": Vector3(-0.000000, 0.230022, -0.000001), "scale": Vector3(1.000000, 1.000002, 1.000000)},
	"DEF-thumb.01.L": {"rot": Quaternion(0.184889, 0.702844, 0.331561, 0.601575), "pos": Vector3(0.012092, -0.001711, 0.027220), "scale": Vector3(0.997877, 1.002514, 0.999633)},
	"DEF-thumb.01.R": {"rot": Quaternion(0.249203, -0.688554, -0.375464, 0.568171), "pos": Vector3(0.003057, -0.034268, -0.006737), "scale": Vector3(0.997801, 1.003585, 0.998643)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.037542, 0.140802, -0.032350, 0.988797), "pos": Vector3(-0.000005, 0.084561, 0.000006), "scale": Vector3(1.000117, 0.999807, 1.000060)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.142948, -0.259579, 0.158174, 0.941895), "pos": Vector3(0.000016, 0.085163, 0.000008), "scale": Vector3(1.415075, 1.643626, 1.417246)},
	"DEF-thumb.03.L": {"rot": Quaternion(-0.098217, -0.015471, -0.022195, 0.994797), "pos": Vector3(0.000001, 0.030634, -0.000001), "scale": Vector3(1.000104, 0.999890, 1.000006)},
	"DEF-thumb.03.R": {"rot": Quaternion(0.271657, 0.003882, -0.076578, 0.959335), "pos": Vector3(0.000002, 0.030855, 0.000004), "scale": Vector3(0.997436, 0.902780, 0.964738)},
	"DEF-toe.L": {"rot": Quaternion(-0.008466, 0.904478, -0.426038, 0.018432), "pos": Vector3(-0.000000, 0.126795, -0.000001), "scale": Vector3(1.021444, 0.996383, 0.984498)},
	"DEF-toe.R": {"rot": Quaternion(0.000061, 0.982480, -0.186367, 0.000100), "pos": Vector3(0.000000, 0.126796, -0.000000), "scale": Vector3(0.999771, 1.000366, 0.999864)},
	"DEF-tongue": {"rot": Quaternion(0.928381, 0.000000, 0.000000, 0.371629), "pos": Vector3(-0.000000, 0.134071, -0.046122), "scale": Vector3(0.999999, 1.000001, 1.000000)},
	"DEF-tongue.001": {"rot": Quaternion(-0.179378, -0.000000, 0.000000, 0.983780), "pos": Vector3(0.000001, 0.025104, 0.000000), "scale": Vector3(1.000001, 0.999900, 1.000101)},
	"DEF-tongue.002": {"rot": Quaternion(-0.355575, 0.000000, 0.000000, 0.934648), "pos": Vector3(-0.000000, 0.033328, -0.000000), "scale": Vector3(0.999998, 1.000173, 0.999829)},
	"DEF-upper_arm.L": {"rot": Quaternion(-0.513488, 0.502356, -0.417326, 0.556604), "pos": Vector3(-0.003668, 0.113802, -0.030925), "scale": Vector3(0.942474, 0.942474, 0.942474)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(-0.000000, 0.176850, -0.000000, 0.984238), "pos": Vector3(0.005843, 0.134298, -0.022921), "scale": Vector3(1.132573, 1.179015, 0.814963)},
	"DEF-upper_arm.R": {"rot": Quaternion(-0.376677, -0.404350, 0.623612, 0.552923), "pos": Vector3(0.010850, 0.117164, -0.042820), "scale": Vector3(1.021294, 0.950927, 1.046936)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(0.007037, -0.249550, -0.001850, 0.968335), "pos": Vector3(0.000996, 0.110237, -0.031871), "scale": Vector3(0.940577, 0.991906, 1.063696)},
	"breast.L.002": {"rot": Quaternion(0.151275, 0.122594, 0.013618, 0.980766), "pos": Vector3(-0.000000, 0.110090, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.L.004": {"rot": Quaternion(-0.170505, 0.019711, 0.246890, 0.953721), "pos": Vector3(0.000001, 0.185914, 0.000004), "scale": Vector3(1.044553, 1.071045, 1.005633)},
	"breast.R.002": {"rot": Quaternion(0.151275, -0.122594, -0.013618, 0.980766), "pos": Vector3(-0.000000, 0.110090, 0.000000), "scale": Vector3(0.999999, 1.000000, 1.000000)},
	"breast.R.004": {"rot": Quaternion(-0.170506, -0.019711, -0.246891, 0.953721), "pos": Vector3(-0.000001, 0.185913, 0.000004), "scale": Vector3(1.044553, 1.071045, 1.005633)},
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


## Postura medida no foco (referência do Blender, em metros).
func hips_pos() -> Vector3:
	return HIPS_POS


func hips_rotx_deg() -> float:
	return HIPS_ROTX_DEG


func head_pos() -> Vector3:
	return HEAD_POS


func penis_tip_f779() -> Vector3:
	return PENIS_TIP_F779


func penis_tip_f820() -> Vector3:
	return PENIS_TIP_F820


func camera_pos() -> Vector3:
	return CAMERA_POS


## Frame de Blender correspondente a `seconds` dentro do foco.
func frame_for_time(seconds: float) -> float:
	return FOCUS_START_FRAME + seconds * FPS


## O corpo está parado em todo o foco; só o fluido anima.
func is_frozen(_frame: float) -> bool:
	return true


## O fluido (`cum.001`) existe de f779 a f839, em três ondas.
func is_ejaculating(frame: float) -> bool:
	return frame >= FLUID_START_FRAME and frame <= FLUID_END_FRAME


func fluid_waves() -> Array:
	return FLUID_WAVES.duplicate(true)


func fluid_wave_count() -> int:
	return FLUID_WAVE_COUNT


## Fração de uma onda (0..1): 0 antes do início, cresce até cheia
## (`full`), segura em 1 até o fim.
func wave_amount(wave_index: int, frame: float) -> float:
	if wave_index < 0 or wave_index >= FLUID_WAVES.size():
		return 0.0
	var w: Dictionary = FLUID_WAVES[wave_index]
	var start: float = float(w["start"])
	var full: float = float(w["full"])
	var end: float = float(w["end"])
	if frame < start:
		return 0.0
	if frame >= end:
		return 1.0
	if frame < full:
		return clampf((frame - start) / maxf(full - start, 1.0), 0.0, 1.0)
	return 1.0


## Quantidade total de fluido (0..1): soma das três ondas, cada uma
## 0..1, normalizada por 3. Cresce em três degraus (f779–796,
## f800–820, f820–839), como no desenho.
func fluid_amount(frame: float) -> float:
	var total := 0.0
	for i in FLUID_WAVES.size():
		total += wave_amount(i, frame)
	return total / float(FLUID_WAVE_COUNT)


## Quantas ondas já começaram neste frame.
func waves_started(frame: float) -> int:
	var n := 0
	for w in FLUID_WAVES:
		if frame >= float(w["start"]):
			n += 1
	return n


## Cor alvo do fluido: branco opaco, como o desenho do amplected.
func fluid_color() -> Color:
	return FLUID_COLOR


func fluid_gloss() -> float:
	return FLUID_GLOSS


## Gozar dentro (vaginal): o fluido entra na vagina, fica dentro
## como estado do loop e depois vaza/escorre por gravidade (coxas
## internas, lençol), fazendo poça e estrias. Frações por segundo.
func inside_vaginal_leak_rate() -> float:
	return INSIDE_LEAK_RATE


func inside_vaginal_drip_rate() -> float:
	return INSIDE_DRIP_RATE


func pool_grow_rate() -> float:
	return POOL_GROW_RATE


## Gozar dentro (oral): o mesmo estado do loop na boca — o fluido
## entra, fica dentro e depois escorre/goteja (boca, queixo, peito).
## Usa as mesmas taxas do vaginal; a zona muda só o ponto de
## vazamento (âncora oral em vez da vaginal).
func inside_oral_leak_rate() -> float:
	return INSIDE_LEAK_RATE


func inside_oral_drip_rate() -> float:
	return INSIDE_DRIP_RATE


## Modo do fluido para uma zona e um engajamento da peça:
## "inside" (peça engajada na zona — o fluido vai para dentro e
## depois vaza por gravidade) ou "outside" (peça fora — o fluido é
## depositado na superfície, faz poça e estrias).
func fluid_mode(zone: String, piece_engaged: bool) -> String:
	if piece_engaged and (zone == "vaginal" or zone == "oral"):
		return "inside"
	return "outside"


func describe() -> String:
	return "cum: reclinada/supina vaginal (f740-840), corpo parado, fluido em 3 ondas f779-839, saco sem contracao"
