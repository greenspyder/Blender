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
## no espaco do esqueleto Godot (rot como Quaternion, pos como Vector3).
## Conversao CORRIGIDA: local = G[pai Godot]^-1 * G[osso], com o offset
## de cena removido so por translacao e a raiz Godot em repouso como pai
## do DEF-spine; um unico frame (nao media) para a hierarquia ficar
## consistente; ordem (w,x,y,z) do construtor mathutils corrigida.
## O palco aplica antes do movimento; o corpo fica congelado nesta
## postura (so o fluido anima, como estado).
const BASE_POSE := {
	"DEF-ass.L": {"rot": Quaternion(-0.850682, 0.365692, 0.291270, 0.240357), "pos": Vector3(0.206628, -0.025504, -0.069210)},
	"DEF-ass.R": {"rot": Quaternion(-0.879085, -0.441093, -0.127510, 0.128018), "pos": Vector3(-0.124196, 0.033353, -0.079110)},
	"DEF-breast.L": {"rot": Quaternion(-0.089644, -0.963969, 0.247215, 0.040155), "pos": Vector3(0.090850, -0.053136, -0.093181)},
	"DEF-breast.R": {"rot": Quaternion(0.075238, 0.959087, -0.270772, 0.034258), "pos": Vector3(-0.090350, -0.052761, -0.093586)},
	"DEF-brow.B.L": {"rot": Quaternion(0.041358, 0.506124, -0.564069, 0.651117), "pos": Vector3(0.128495, 0.150819, -0.072186)},
	"DEF-brow.B.L.001": {"rot": Quaternion(-0.229645, 0.014036, -0.003156, 0.973168), "pos": Vector3(0.000000, 0.000000, -0.036158)},
	"DEF-brow.B.L.002": {"rot": Quaternion(-0.259091, 0.051430, -0.007995, 0.964450), "pos": Vector3(0.000000, 0.000000, -0.036798)},
	"DEF-brow.B.L.003": {"rot": Quaternion(-0.197530, 0.070655, -0.004250, 0.977738), "pos": Vector3(0.000000, 0.000000, -0.021080)},
	"DEF-brow.B.L.004": {"rot": Quaternion(-0.432923, 0.894448, -0.111758, 0.007098), "pos": Vector3(0.033874, 0.189720, -0.076679)},
	"DEF-brow.B.R": {"rot": Quaternion(0.041357, -0.506124, 0.564069, 0.651118), "pos": Vector3(-0.128495, 0.150819, -0.072186)},
	"DEF-brow.B.R.001": {"rot": Quaternion(-0.229645, -0.014037, 0.003156, 0.973168), "pos": Vector3(-0.000000, 0.000000, -0.036158)},
	"DEF-brow.B.R.002": {"rot": Quaternion(-0.259087, -0.051426, 0.007994, 0.964451), "pos": Vector3(-0.000000, -0.000000, -0.036798)},
	"DEF-brow.B.R.003": {"rot": Quaternion(-0.197539, -0.070665, 0.004252, 0.977736), "pos": Vector3(0.000000, 0.000000, -0.021080)},
	"DEF-brow.B.R.004": {"rot": Quaternion(-0.432923, -0.894448, 0.111758, 0.007097), "pos": Vector3(-0.033874, 0.189720, -0.076679)},
	"DEF-brow.T.L": {"rot": Quaternion(-0.051886, -0.016547, 0.390875, 0.918831), "pos": Vector3(0.132137, 0.135201, -0.034449)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.646080, 0.189407, 0.312675, 0.670030), "pos": Vector3(0.137265, 0.129245, -0.106288)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.220431, 0.256167, 0.002640, 0.941160), "pos": Vector3(0.000000, 0.000000, -0.091497)},
	"DEF-brow.T.L.003": {"rot": Quaternion(0.791936, 0.554853, 0.218188, 0.131796), "pos": Vector3(0.031472, 0.209504, -0.102022)},
	"DEF-brow.T.R": {"rot": Quaternion(-0.051886, 0.016547, -0.390875, 0.918831), "pos": Vector3(-0.132137, 0.135201, -0.034449)},
	"DEF-brow.T.R.001": {"rot": Quaternion(0.646079, -0.189406, -0.312675, 0.670031), "pos": Vector3(-0.137265, 0.129245, -0.106288)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.220434, -0.256166, -0.002639, 0.941159), "pos": Vector3(-0.000000, -0.000000, -0.091497)},
	"DEF-brow.T.R.003": {"rot": Quaternion(0.791936, -0.554853, -0.218188, 0.131797), "pos": Vector3(-0.031472, 0.209504, -0.102022)},
	"DEF-cheek.B.L": {"rot": Quaternion(-0.564707, -0.342639, 0.295244, 0.690316), "pos": Vector3(0.035231, 0.202501, 0.062002)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.652830, 0.079141, -0.000204, 0.753359), "pos": Vector3(0.000000, 0.000000, -0.118302)},
	"DEF-cheek.B.R": {"rot": Quaternion(-0.564706, 0.342638, -0.295244, 0.690317), "pos": Vector3(-0.035231, 0.202501, 0.062002)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.652830, -0.079141, 0.000204, 0.753359), "pos": Vector3(-0.000000, -0.000000, -0.118302)},
	"DEF-cheek.T.L": {"rot": Quaternion(0.810034, -0.417486, 0.361686, 0.196811), "pos": Vector3(0.132137, 0.135201, -0.034449)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.368015, 0.499513, -0.008500, 0.784206), "pos": Vector3(0.000000, -0.000000, -0.077248)},
	"DEF-cheek.T.R": {"rot": Quaternion(0.810033, 0.417486, -0.361686, 0.196811), "pos": Vector3(-0.132137, 0.135201, -0.034449)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.368015, -0.499513, 0.008500, 0.784207), "pos": Vector3(0.000000, 0.000000, -0.077247)},
	"DEF-chin": {"rot": Quaternion(-0.686235, 0.007821, -0.002721, 0.727333), "pos": Vector3(-0.001463, -0.002870, -0.185865)},
	"DEF-chin.001": {"rot": Quaternion(-0.531356, 0.000000, -0.000000, 0.847149), "pos": Vector3(-0.000000, 0.000000, -0.023949)},
	"DEF-chin.L": {"rot": Quaternion(-0.488351, 0.271698, -0.002462, 0.829269), "pos": Vector3(0.000000, 0.000000, -0.092147)},
	"DEF-chin.R": {"rot": Quaternion(-0.488351, -0.271698, 0.002462, 0.829269), "pos": Vector3(0.000000, 0.000000, -0.092147)},
	"DEF-ear.L": {"rot": Quaternion(-0.010622, -0.067590, 0.103986, 0.992223), "pos": Vector3(0.141945, 0.057172, 0.014396)},
	"DEF-ear.L.001": {"rot": Quaternion(-0.404948, -0.179824, -0.004394, 0.896472), "pos": Vector3(0.000821, 0.000050, -0.047557)},
	"DEF-ear.L.002": {"rot": Quaternion(-0.875137, -0.371202, -0.000644, 0.310392), "pos": Vector3(0.010870, -0.022883, -0.066699)},
	"DEF-ear.L.003": {"rot": Quaternion(-0.535351, -0.192994, -0.003444, 0.822278), "pos": Vector3(0.000000, 0.000000, -0.043630)},
	"DEF-ear.L.004": {"rot": Quaternion(0.661626, 0.253008, 0.000044, 0.705859), "pos": Vector3(0.010921, -0.028552, -0.000108)},
	"DEF-ear.R": {"rot": Quaternion(-0.010957, 0.067857, -0.103415, 0.992260), "pos": Vector3(-0.141945, 0.057172, 0.014396)},
	"DEF-ear.R.001": {"rot": Quaternion(-0.404493, 0.179847, 0.003882, 0.896675), "pos": Vector3(-0.000800, 0.000089, -0.047557)},
	"DEF-ear.R.002": {"rot": Quaternion(-0.874810, 0.371615, 0.000428, 0.310822), "pos": Vector3(-0.010866, -0.022818, -0.066722)},
	"DEF-ear.R.003": {"rot": Quaternion(-0.535351, 0.192994, 0.003444, 0.822278), "pos": Vector3(0.000000, 0.000000, -0.043630)},
	"DEF-ear.R.004": {"rot": Quaternion(0.661768, -0.253529, -0.000387, 0.705540), "pos": Vector3(-0.010952, -0.028540, -0.000135)},
	"DEF-eye.L": {"rot": Quaternion(0.037250, 0.688303, -0.724398, 0.009971), "pos": Vector3(0.060665, 0.134366, -0.043931)},
	"DEF-eye.R": {"rot": Quaternion(0.038008, -0.691263, 0.721516, 0.011201), "pos": Vector3(-0.060665, 0.134366, -0.043931)},
	"DEF-eye_iris.L": {"rot": Quaternion(0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(0.000003, -0.000216, -0.037330)},
	"DEF-eye_iris.R": {"rot": Quaternion(-0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(0.000009, 0.000095, -0.037331)},
	"DEF-eye_master.L": {"rot": Quaternion(-0.002364, -0.022822, 0.000161, 0.999737), "pos": Vector3(0.000000, 0.000000, 0.000000)},
	"DEF-eye_master.R": {"rot": Quaternion(-0.002422, 0.022817, 0.000030, 0.999737), "pos": Vector3(-0.000000, 0.000000, 0.000000)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.128512, -0.044915, 0.011999, 0.990618), "pos": Vector3(-0.000573, 0.000180, -0.058541)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.243676, 0.006499, -0.021950, 0.969586), "pos": Vector3(0.003201, 0.005421, -0.082273)},
	"DEF-f_index.02.L": {"rot": Quaternion(0.111573, -0.015073, -0.001199, 0.993641), "pos": Vector3(-0.000000, -0.000000, -0.041808)},
	"DEF-f_index.02.R": {"rot": Quaternion(0.249524, 0.017469, 0.008399, 0.968175), "pos": Vector3(-0.000000, 0.000000, -0.048392)},
	"DEF-f_index.03.L": {"rot": Quaternion(0.230360, 0.007036, -0.009427, 0.973034), "pos": Vector3(0.000000, 0.000000, -0.023140)},
	"DEF-f_index.03.R": {"rot": Quaternion(0.362584, -0.005593, 0.010184, 0.931879), "pos": Vector3(-0.000000, 0.000000, -0.026845)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.063701, 0.057247, 0.070811, 0.993806), "pos": Vector3(0.000095, -0.000364, -0.059203)},
	"DEF-f_middle.01.R": {"rot": Quaternion(0.182117, -0.089692, -0.064874, 0.977026), "pos": Vector3(0.006744, 0.001743, -0.074997)},
	"DEF-f_middle.02.L": {"rot": Quaternion(0.128643, -0.027891, -0.025115, 0.990981), "pos": Vector3(0.000000, -0.000000, -0.049774)},
	"DEF-f_middle.02.R": {"rot": Quaternion(0.266386, 0.031043, 0.020114, 0.963156), "pos": Vector3(0.000000, 0.000000, -0.057603)},
	"DEF-f_middle.03.L": {"rot": Quaternion(0.221079, 0.009914, 0.025555, 0.974871), "pos": Vector3(0.000000, 0.000000, -0.020874)},
	"DEF-f_middle.03.R": {"rot": Quaternion(0.353629, -0.013176, -0.023934, 0.934987), "pos": Vector3(0.000000, -0.000000, -0.024217)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(0.032004, 0.147957, 0.063841, 0.986412), "pos": Vector3(0.000624, 0.000030, -0.060290)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(0.149193, -0.180852, -0.046334, 0.971024), "pos": Vector3(0.011682, 0.002448, -0.090120)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(0.119286, 0.050610, 0.029263, 0.991137), "pos": Vector3(-0.000000, 0.000000, -0.036839)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(0.256896, -0.055153, -0.027080, 0.964484), "pos": Vector3(-0.000000, -0.000000, -0.042631)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(0.212474, 0.021523, 0.030600, 0.976450), "pos": Vector3(0.000000, 0.000000, -0.016349)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(0.345615, -0.025003, -0.027104, 0.937652), "pos": Vector3(0.000000, -0.000000, -0.018960)},
	"DEF-f_ring.01.L": {"rot": Quaternion(0.041020, 0.118805, 0.007549, 0.992041), "pos": Vector3(0.000541, -0.000178, -0.060078)},
	"DEF-f_ring.01.R": {"rot": Quaternion(0.160043, -0.146517, 0.005679, 0.976159), "pos": Vector3(0.005817, 0.001947, -0.073809)},
	"DEF-f_ring.02.L": {"rot": Quaternion(0.119551, 0.006799, 0.000565, 0.992805), "pos": Vector3(-0.000000, 0.000000, -0.050049)},
	"DEF-f_ring.02.R": {"rot": Quaternion(0.257711, -0.007962, -0.005127, 0.966176), "pos": Vector3(-0.000000, -0.000000, -0.057917)},
	"DEF-f_ring.03.L": {"rot": Quaternion(0.221931, 0.018840, 0.061554, 0.972935), "pos": Vector3(0.000000, -0.000000, -0.019745)},
	"DEF-f_ring.03.R": {"rot": Quaternion(0.354288, -0.026848, -0.058225, 0.932936), "pos": Vector3(0.000000, 0.000000, -0.022902)},
	"DEF-foot.L": {"rot": Quaternion(-0.619559, -0.205791, -0.034959, 0.756687), "pos": Vector3(-0.000000, 0.000000, -0.255459)},
	"DEF-foot.R": {"rot": Quaternion(-0.799948, 0.101892, -0.055206, 0.588773), "pos": Vector3(0.000000, -0.000000, -0.205077)},
	"DEF-forearm.L": {"rot": Quaternion(0.346192, -0.076409, -0.182313, 0.917101), "pos": Vector3(0.000000, -0.000000, -0.107720)},
	"DEF-forearm.L.001": {"rot": Quaternion(0.000000, 0.000000, -0.138685, 0.990337), "pos": Vector3(-0.000000, -0.000000, -0.123221)},
	"DEF-forearm.R": {"rot": Quaternion(0.107898, 0.022638, 0.248869, 0.962242), "pos": Vector3(0.000000, -0.000000, -0.109528)},
	"DEF-forearm.R.001": {"rot": Quaternion(0.000000, -0.000001, -0.002500, 0.999997), "pos": Vector3(0.000000, -0.000000, -0.086112)},
	"DEF-forehead.L": {"rot": Quaternion(0.705486, 0.705352, 0.012362, 0.067933), "pos": Vector3(0.036761, 0.205843, -0.148265)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.768576, 0.621036, 0.013399, 0.153057), "pos": Vector3(0.084967, 0.189436, -0.150525)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.937081, 0.345080, 0.048459, 0.021243), "pos": Vector3(0.141331, 0.129000, -0.144614)},
	"DEF-forehead.R": {"rot": Quaternion(0.705486, -0.705352, -0.012362, 0.067933), "pos": Vector3(-0.036761, 0.205843, -0.148265)},
	"DEF-forehead.R.001": {"rot": Quaternion(0.768576, -0.621036, -0.013400, 0.153057), "pos": Vector3(-0.084967, 0.189436, -0.150525)},
	"DEF-forehead.R.002": {"rot": Quaternion(0.937081, -0.345079, -0.048459, 0.021243), "pos": Vector3(-0.141331, 0.129000, -0.144614)},
	"DEF-hand.L": {"rot": Quaternion(0.270576, 0.000260, -0.138505, 0.952683), "pos": Vector3(0.000000, -0.000000, -0.123221)},
	"DEF-hand.R": {"rot": Quaternion(0.219224, -0.040533, -0.002487, 0.974829), "pos": Vector3(-0.000000, -0.000000, -0.086112)},
	"DEF-jaw": {"rot": Quaternion(-0.417907, 0.006542, -0.005079, 0.908452), "pos": Vector3(-0.000382, 0.047989, -0.142281)},
	"DEF-jaw.L": {"rot": Quaternion(0.284691, 0.163633, 0.037654, 0.943799), "pos": Vector3(0.141546, -0.002080, -0.001082)},
	"DEF-jaw.L.001": {"rot": Quaternion(-0.300595, 0.160803, -0.000683, 0.940098), "pos": Vector3(0.000000, 0.000000, -0.071053)},
	"DEF-jaw.R": {"rot": Quaternion(0.281960, -0.160580, -0.053692, 0.944367), "pos": Vector3(-0.141546, 0.002080, 0.001082)},
	"DEF-jaw.R.001": {"rot": Quaternion(-0.300595, -0.160804, 0.000683, 0.940098), "pos": Vector3(0.000000, 0.000000, -0.071053)},
	"DEF-jaw_master": {"rot": Quaternion(0.951580, -0.008166, -0.001379, 0.307289), "pos": Vector3(-0.000000, 0.068570, -0.014625)},
	"DEF-lid.B.L": {"rot": Quaternion(0.217162, 0.631976, 0.553342, 0.497253), "pos": Vector3(0.021456, -0.007791, -0.041055)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.106956, -0.129310, 0.017453, 0.985665), "pos": Vector3(-0.000000, -0.000000, -0.010257)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.244609, -0.152728, 0.025379, 0.957182), "pos": Vector3(-0.000000, -0.000000, -0.013445)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.022345, -0.330122, 0.014053, 0.943569), "pos": Vector3(-0.000000, -0.000000, -0.015447)},
	"DEF-lid.B.R": {"rot": Quaternion(0.220153, -0.629463, -0.555276, 0.496969), "pos": Vector3(-0.021423, -0.007505, -0.041126)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.106956, 0.129336, -0.017451, 0.985661), "pos": Vector3(0.000000, -0.000000, -0.010258)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.244610, 0.152716, -0.025382, 0.957183), "pos": Vector3(-0.000000, -0.000000, -0.013445)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.022342, 0.330120, -0.014052, 0.943570), "pos": Vector3(-0.000000, 0.000000, -0.015447)},
	"DEF-lid.T.L": {"rot": Quaternion(0.588339, -0.005678, -0.385685, 0.710684), "pos": Vector3(-0.022092, -0.001110, -0.035462)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.143518, -0.359484, -0.034901, 0.921388), "pos": Vector3(0.000000, 0.000000, -0.012057)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.170331, -0.199423, -0.033725, 0.964407), "pos": Vector3(0.000000, 0.000000, -0.017503)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.245904, -0.316799, -0.000194, 0.916062), "pos": Vector3(-0.000000, -0.000000, -0.011893)},
	"DEF-lid.T.R": {"rot": Quaternion(0.591226, 0.004738, 0.386744, 0.707714), "pos": Vector3(0.022106, -0.000755, -0.035463)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.143518, 0.359477, 0.034900, 0.921391), "pos": Vector3(0.000000, 0.000000, -0.012057)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.170331, 0.199424, 0.033726, 0.964407), "pos": Vector3(0.000000, 0.000000, -0.017503)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.245906, 0.316810, 0.000196, 0.916058), "pos": Vector3(0.000000, -0.000000, -0.011893)},
	"DEF-lip.B.L": {"rot": Quaternion(-0.479616, -0.415558, 0.440836, 0.634778), "pos": Vector3(0.000000, 0.217931, 0.074174)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.085910, 0.159698, -0.029631, 0.982974), "pos": Vector3(-0.000000, 0.000000, -0.019359)},
	"DEF-lip.B.R": {"rot": Quaternion(-0.479618, 0.415559, -0.440835, 0.634777), "pos": Vector3(0.000000, 0.217931, 0.074174)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.085914, -0.159697, 0.029632, 0.982974), "pos": Vector3(-0.000000, 0.000000, -0.019358)},
	"DEF-lip.T.L": {"rot": Quaternion(-0.635585, -0.407629, 0.379879, 0.534380), "pos": Vector3(-0.000000, 0.226116, 0.054973)},
	"DEF-lip.T.L.001": {"rot": Quaternion(0.000359, 0.194800, 0.081729, 0.977432), "pos": Vector3(-0.000000, -0.000000, -0.020720)},
	"DEF-lip.T.R": {"rot": Quaternion(-0.635582, 0.407630, -0.379883, 0.534381), "pos": Vector3(-0.000000, 0.226116, 0.054973)},
	"DEF-lip.T.R.001": {"rot": Quaternion(0.000356, -0.194810, -0.081729, 0.977430), "pos": Vector3(-0.000000, 0.000000, -0.020721)},
	"DEF-nose": {"rot": Quaternion(0.975852, 0.000000, -0.000000, 0.218434), "pos": Vector3(-0.000000, 0.207368, -0.046349)},
	"DEF-nose.001": {"rot": Quaternion(-0.143587, -0.000000, -0.000000, 0.989638), "pos": Vector3(0.000000, 0.000000, -0.029587)},
	"DEF-nose.002": {"rot": Quaternion(-0.969749, 0.000000, 0.000000, 0.244106), "pos": Vector3(-0.000000, 0.246377, 0.009993)},
	"DEF-nose.003": {"rot": Quaternion(0.257601, -0.000000, -0.000000, 0.966251), "pos": Vector3(-0.000000, -0.000000, -0.020647)},
	"DEF-nose.004": {"rot": Quaternion(0.995807, 0.000000, 0.000000, 0.091475), "pos": Vector3(-0.000000, 0.222944, 0.036676)},
	"DEF-nose.L": {"rot": Quaternion(-0.000044, 0.007994, 0.177226, 0.984138), "pos": Vector3(0.000000, 0.000000, -0.060178)},
	"DEF-nose.L.001": {"rot": Quaternion(-0.134583, 0.498544, -0.815651, 0.260873), "pos": Vector3(0.022318, 0.211804, 0.031706)},
	"DEF-nose.R": {"rot": Quaternion(-0.000044, -0.007994, -0.177226, 0.984138), "pos": Vector3(-0.000000, 0.000000, -0.060178)},
	"DEF-nose.R.001": {"rot": Quaternion(-0.134583, -0.498545, 0.815651, 0.260873), "pos": Vector3(-0.022318, 0.211804, 0.031706)},
	"DEF-palm.01.L": {"rot": Quaternion(0.012482, 0.073815, -0.735519, 0.673355), "pos": Vector3(-0.002028, 0.011203, -0.019036)},
	"DEF-palm.01.R": {"rot": Quaternion(0.012482, -0.073815, 0.735519, 0.673355), "pos": Vector3(0.002329, 0.012864, -0.021858)},
	"DEF-palm.02.L": {"rot": Quaternion(-0.003358, -0.008756, -0.740178, 0.672345), "pos": Vector3(-0.004755, 0.000244, -0.021633)},
	"DEF-palm.02.R": {"rot": Quaternion(-0.003358, 0.008756, 0.740178, 0.672345), "pos": Vector3(0.005460, 0.000281, -0.024840)},
	"DEF-palm.03.L": {"rot": Quaternion(-0.026702, -0.051861, -0.705052, 0.706752), "pos": Vector3(-0.005263, -0.010250, -0.021173)},
	"DEF-palm.03.R": {"rot": Quaternion(-0.026702, 0.051861, 0.705052, 0.706752), "pos": Vector3(0.006043, -0.011770, -0.024313)},
	"DEF-palm.04.L": {"rot": Quaternion(-0.035085, -0.079435, -0.741244, 0.665595), "pos": Vector3(-0.004664, -0.020478, -0.019280)},
	"DEF-palm.04.R": {"rot": Quaternion(-0.035085, 0.079435, 0.741244, 0.665594), "pos": Vector3(0.005356, -0.023515, -0.022139)},
	"DEF-pelvis.L": {"rot": Quaternion(-0.070984, -0.268107, 0.923498, 0.265013), "pos": Vector3(0.000000, 0.000000, -0.000000)},
	"DEF-pelvis.R": {"rot": Quaternion(-0.071408, 0.262340, -0.925232, 0.264621), "pos": Vector3(-0.000000, 0.000000, -0.000000)},
	"DEF-shin.L": {"rot": Quaternion(0.904493, -0.248160, 0.016305, 0.346472), "pos": Vector3(-0.000000, 0.000000, -0.236072)},
	"DEF-shin.L.001": {"rot": Quaternion(-0.000000, -0.000000, -0.053836, 0.998550), "pos": Vector3(0.000000, -0.000000, -0.255459)},
	"DEF-shin.R": {"rot": Quaternion(0.912439, 0.209326, 0.097330, 0.337883), "pos": Vector3(-0.000000, -0.000000, -0.218755)},
	"DEF-shin.R.001": {"rot": Quaternion(0.000000, 0.000000, -0.060120, 0.998191), "pos": Vector3(-0.000000, -0.000000, -0.205077)},
	"DEF-shoulder.L": {"rot": Quaternion(-0.423378, -0.567100, 0.422745, 0.566070), "pos": Vector3(0.031185, 0.002152, -0.116247)},
	"DEF-shoulder.R": {"rot": Quaternion(-0.422745, 0.566070, -0.423378, 0.567100), "pos": Vector3(-0.058581, -0.023285, -0.158751)},
	"DEF-spine": {"rot": Quaternion(0.786936, -0.607051, 0.007768, 0.110277), "pos": Vector3(0.305814, -0.031003, 0.172323)},
	"DEF-spine.001": {"rot": Quaternion(-0.082112, -0.096236, 0.016343, 0.991831), "pos": Vector3(0.000000, 0.000000, -0.185301)},
	"DEF-spine.002": {"rot": Quaternion(0.304350, 0.003938, 0.025953, 0.952199), "pos": Vector3(-0.000000, 0.000000, -0.162231)},
	"DEF-spine.003": {"rot": Quaternion(-0.449551, 0.030495, 0.031317, 0.892185), "pos": Vector3(0.000000, -0.000000, -0.080535)},
	"DEF-spine.004": {"rot": Quaternion(0.346420, -0.050186, -0.022611, 0.936463), "pos": Vector3(-0.000000, 0.000000, -0.106135)},
	"DEF-spine.005": {"rot": Quaternion(-0.023051, -0.002750, 0.060809, 0.997879), "pos": Vector3(0.000000, -0.000000, -0.054884)},
	"DEF-spine.006": {"rot": Quaternion(0.026772, 0.060607, 0.029812, 0.997357), "pos": Vector3(-0.000000, 0.000000, -0.054642)},
	"DEF-teeth.B": {"rot": Quaternion(0.879984, -0.005225, -0.006530, 0.474929), "pos": Vector3(-0.002036, -0.059696, -0.151627)},
	"DEF-teeth.T": {"rot": Quaternion(-0.722389, 0.000483, 0.000448, 0.691487), "pos": Vector3(-0.000000, 0.211137, 0.041676)},
	"DEF-temple.L": {"rot": Quaternion(-0.995032, -0.010779, -0.093054, 0.033692), "pos": Vector3(0.155759, 0.073884, -0.090063)},
	"DEF-temple.R": {"rot": Quaternion(-0.995032, 0.010779, 0.093054, 0.033692), "pos": Vector3(-0.155759, 0.073884, -0.090063)},
	"DEF-thigh.L": {"rot": Quaternion(0.909177, -0.040691, -0.288615, 0.297394), "pos": Vector3(0.204497, -0.025718, -0.070894)},
	"DEF-thigh.L.001": {"rot": Quaternion(-0.000000, 0.000000, 0.137274, 0.990533), "pos": Vector3(0.000000, 0.000000, -0.236072)},
	"DEF-thigh.R": {"rot": Quaternion(0.793767, 0.375283, 0.421251, 0.227252), "pos": Vector3(-0.122312, 0.032738, -0.080980)},
	"DEF-thigh.R.001": {"rot": Quaternion(-0.000000, 0.000000, 0.085023, 0.996379), "pos": Vector3(0.000000, -0.000000, -0.218755)},
	"DEF-thumb.01.L": {"rot": Quaternion(0.184889, 0.331562, -0.702844, 0.601575), "pos": Vector3(0.010056, 0.022644, 0.001417)},
	"DEF-thumb.01.R": {"rot": Quaternion(0.249203, -0.375464, 0.688554, 0.568171), "pos": Vector3(0.002923, -0.006428, 0.032720)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.037541, -0.032349, -0.140801, 0.988797), "pos": Vector3(-0.000000, 0.000000, -0.070510)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.142947, 0.158172, 0.259579, 0.941895), "pos": Vector3(0.000000, -0.000000, -0.081615)},
	"DEF-thumb.03.L": {"rot": Quaternion(-0.098217, -0.022195, 0.015471, 0.994797), "pos": Vector3(-0.000000, 0.000000, -0.025537)},
	"DEF-thumb.03.R": {"rot": Quaternion(0.270619, -0.076088, -0.003935, 0.959667), "pos": Vector3(-0.000000, 0.000000, -0.048548)},
	"DEF-toe.L": {"rot": Quaternion(-0.008451, -0.426123, -0.904438, 0.018423), "pos": Vector3(-0.000000, -0.000000, -0.132306)},
	"DEF-toe.R": {"rot": Quaternion(0.000061, -0.186367, -0.982480, 0.000100), "pos": Vector3(0.000000, -0.000000, -0.126736)},
	"DEF-tongue": {"rot": Quaternion(0.925360, -0.005350, -0.006321, 0.378998), "pos": Vector3(-0.001802, -0.050262, -0.139085)},
	"DEF-tongue.001": {"rot": Quaternion(-0.179380, 0.000000, 0.000000, 0.983780), "pos": Vector3(-0.000000, -0.000000, -0.026180)},
	"DEF-tongue.002": {"rot": Quaternion(-0.355575, -0.000000, -0.000000, 0.934648), "pos": Vector3(-0.000000, 0.000000, -0.034757)},
	"DEF-upper_arm.L": {"rot": Quaternion(-0.516779, -0.415000, -0.504010, 0.553795), "pos": Vector3(-0.001091, -0.031510, -0.115638)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(0.000000, 0.000000, -0.176850, 0.984238), "pos": Vector3(0.000000, -0.000000, -0.107720)},
	"DEF-upper_arm.R": {"rot": Quaternion(-0.380166, 0.621363, 0.408071, 0.550327), "pos": Vector3(0.000634, -0.031247, -0.115525)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(0.000000, -0.000000, 0.249162, 0.968462), "pos": Vector3(-0.000000, 0.000000, -0.109528)},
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
