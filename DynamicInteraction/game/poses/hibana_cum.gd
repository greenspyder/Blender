extends RefCounted
## Menu V2 — pose `cum` (clímax, com fluido).
##
## A Hibana na posição do `hibana_cum.blend`: reclinada/supina, a peça
## (o pênis novo, `penis.001`) na pelve (zona vaginal), o corpo PARADO
## no foco e o fluido (`cum.001`) em UM EVENTO CRESCENTE. A personagem age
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
##   0.5815), na pelve): UM EVENTO CRESCENTE, f779–839 (V30-C10, D-N9).
##   As TRÊS CAMADAS do GP são partes de um só evento, crescendo em
##   pontos e segurando:
##     parte 1: f779–796 (`GP_Layer`), 11 → 58 pontos (2 traços a
##       partir de f788), cheia em f788;
##     parte 2: f800–820 (`GP_Layer.002`), 11 → 36 pontos, cheia em
##       f814;
##     parte 3: f820–839 (`GP_Layer.001`), 9 → 41 pontos, cheia em
##       f835.
##   Total: f779–839, 60 frames, 2,5 s a 24 fps. A parte 2 começa 4
##   frames depois do fim da 1; a 3 começa junto com o fim da 2.
##   No jogo as partes são re-temporizadas para ladrilhar o evento
##   sem vãos (779–799, 799–819, 819–839 — ver `fluid_cum.json`):
##   a gramática de "três ondas" é do V28/.blend, não do V30; a forma
##   é o desenho da fonte, só a gramática muda.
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
## branco, opaco, em forma de depósito/poça, crescendo num evento único.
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
const HIPS_POS := Vector3(0.242, 0.001, 0.494)
const HIPS_ROTX_DEG := -46.4
const HEAD_POS := Vector3(0.156, 0.047, 0.860)
const PENIS_TIP_F779 := Vector3(-0.065, 0.017, 0.458)
const PENIS_TIP_F820 := Vector3(-0.061, -0.003, 0.451)
const CAMERA_POS := Vector3(-1.890, 1.100, 2.230)
const CAMERA_TO_PELVIS_M := 0.85

## O corpo NÃO se move no foco (postura congelada; só o fluido anima).
const BODY_FROZEN := true

## O saco NÃO contrai no source — declarado para ninguém inventar.
const BALLS_CONTRACT := false

## Fluido (`cum.001`): UM EVENTO CRESCENTE, f779–839 (V30-C10, D-N9).
## As três camadas do GP são partes de um só evento — ver o cabeçalho
## e `fluid_cum.json` (partes re-temporizadas 779–799, 799–819, 819–839).
const FLUID_EVENT_START_FRAME := 779
const FLUID_EVENT_END_FRAME := 839
## Origem do objeto `cum.001` (na pelve), em metros.
const FLUID_ORIGIN := Vector3(-0.0771, 0.0762, 0.5815)

## Visual alvo do fluido: branco opaco, como o desenho do amplected
## (Grease Pencil `cum` / `CUM.002`). Não é o jato genérico do
## sandbox — é um depósito/poça branco, num evento crescente, com brilho leve.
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
## Postura base ABSOLUTA (metodo bind): locais absolutos do Blender
## (frame da pose) sobre a malha de bind do GLB novo; 228 ossos
## (177 DEF + 4 breast + ORG/MCH ancestrais da cadeia Blender; ass: +root).
const BASE_POSE := {
	"DEF-ass.L": {"rot": Quaternion(0.623437, 0.017859, 0.032003, 0.781014), "pos": Vector3(-0.000578, 0.000979, -0.002488), "scale": Vector3(0.998033, 1.027769, 0.975150)},
	"DEF-ass.R": {"rot": Quaternion(0.617674, -0.018601, -0.030053, 0.785639), "pos": Vector3(0.000632, 0.001219, -0.002619), "scale": Vector3(0.997646, 0.981439, 1.022105)},
	"DEF-breast.L": {"rot": Quaternion(-0.131586, 0.003732, -0.002109, 0.991295), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(0.999995, 0.999993, 1.000010)},
	"DEF-breast.R": {"rot": Quaternion(-0.131592, -0.003747, 0.002073, 0.991295), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(1.000004, 1.000008, 0.999987)},
	"DEF-brow.B.L": {"rot": Quaternion(0.057834, 0.517278, -0.552686, 0.650859), "pos": Vector3(0.070321, 0.083390, -0.041585), "scale": Vector3(0.946714, 0.989243, 1.063791)},
	"DEF-brow.B.L.001": {"rot": Quaternion(-0.231859, 0.017138, -0.004802, 0.972586), "pos": Vector3(-0.000718, 0.000506, -0.017324), "scale": Vector3(1.010479, 1.000522, 0.995466)},
	"DEF-brow.B.L.002": {"rot": Quaternion(-0.256053, 0.049275, -0.008338, 0.965370), "pos": Vector3(-0.001135, -0.001032, -0.018074), "scale": Vector3(1.007752, 0.943005, 1.063391)},
	"DEF-brow.B.L.003": {"rot": Quaternion(-0.199250, 0.070949, -0.004170, 0.977368), "pos": Vector3(-0.000844, -0.001071, -0.010784), "scale": Vector3(0.972433, 0.921589, 1.115689)},
	"DEF-brow.B.L.004": {"rot": Quaternion(-0.432179, 0.896941, -0.091797, 0.017060), "pos": Vector3(0.021174, 0.104389, -0.038978), "scale": Vector3(0.932790, 0.894273, 1.195860)},
	"DEF-brow.B.R": {"rot": Quaternion(0.054760, -0.519829, 0.552027, 0.649650), "pos": Vector3(-0.063699, 0.082966, -0.030601), "scale": Vector3(0.978652, 0.864132, 1.173353)},
	"DEF-brow.B.R.001": {"rot": Quaternion(-0.229783, -0.010511, 0.004600, 0.973174), "pos": Vector3(-0.000948, 0.000422, -0.017322), "scale": Vector3(1.016063, 0.995004, 0.995338)},
	"DEF-brow.B.R.002": {"rot": Quaternion(-0.256397, -0.052942, 0.007471, 0.965092), "pos": Vector3(-0.000852, -0.001118, -0.018085), "scale": Vector3(1.029974, 0.939641, 1.041882)},
	"DEF-brow.B.R.003": {"rot": Quaternion(-0.198827, -0.070898, 0.004206, 0.977458), "pos": Vector3(-0.000381, -0.001134, -0.010801), "scale": Vector3(0.998195, 0.914407, 1.094771)},
	"DEF-brow.B.R.004": {"rot": Quaternion(0.433005, 0.896631, -0.091184, -0.015676), "pos": Vector3(-0.014157, 0.104277, -0.036083), "scale": Vector3(0.917752, 0.942959, 1.157259)},
	"DEF-brow.T.L": {"rot": Quaternion(-0.031574, -0.025627, 0.390219, 0.919823), "pos": Vector3(0.070471, 0.074143, -0.021140), "scale": Vector3(0.951565, 0.937687, 1.119778)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.660622, 0.182351, 0.317078, 0.655582), "pos": Vector3(0.076484, 0.072444, -0.061554), "scale": Vector3(0.958900, 1.050767, 0.989671)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.217463, 0.256174, 0.004797, 0.941839), "pos": Vector3(0.001662, 0.002254, -0.048776), "scale": Vector3(1.011080, 0.942590, 1.046520)},
	"DEF-brow.T.L.003": {"rot": Quaternion(0.794668, 0.549361, 0.231481, 0.114552), "pos": Vector3(0.021093, 0.115631, -0.052456), "scale": Vector3(0.967898, 0.896602, 1.139244)},
	"DEF-brow.T.R": {"rot": Quaternion(-0.031066, 0.024323, -0.390572, 0.919726), "pos": Vector3(-0.067346, 0.073707, -0.009845), "scale": Vector3(0.950711, 0.961305, 1.095783)},
	"DEF-brow.T.R.001": {"rot": Quaternion(0.661162, -0.183574, -0.315704, 0.655360), "pos": Vector3(-0.066683, 0.071991, -0.049820), "scale": Vector3(0.996726, 0.996583, 1.008946)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.218966, -0.256046, -0.003394, 0.941532), "pos": Vector3(-0.000230, -0.002687, -0.048788), "scale": Vector3(0.999195, 1.041514, 0.952959)},
	"DEF-brow.T.R.003": {"rot": Quaternion(0.795373, -0.550347, -0.227792, 0.112300), "pos": Vector3(-0.011732, 0.115527, -0.049765), "scale": Vector3(0.987052, 1.016589, 0.993964)},
	"DEF-cheek.B.L": {"rot": Quaternion(-0.549623, -0.349900, 0.287240, 0.702124), "pos": Vector3(0.015437, 0.108382, 0.038593), "scale": Vector3(0.955335, 1.004128, 1.043492)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.653988, 0.079476, -0.001982, 0.752316), "pos": Vector3(-0.001564, 0.004570, -0.061083), "scale": Vector3(1.031907, 0.948696, 1.019516)},
	"DEF-cheek.B.R": {"rot": Quaternion(-0.549477, 0.348268, -0.287851, 0.702799), "pos": Vector3(-0.021309, 0.108266, 0.041604), "scale": Vector3(0.983362, 1.010430, 1.006104)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.653113, -0.079479, -0.000289, 0.753078), "pos": Vector3(0.001061, -0.003495, -0.061148), "scale": Vector3(1.010741, 0.981932, 1.009540)},
	"DEF-cheek.T.L": {"rot": Quaternion(0.813111, -0.426049, 0.354069, 0.178797), "pos": Vector3(0.070471, 0.074143, -0.021140), "scale": Vector3(0.958712, 0.977373, 1.063846)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.368791, 0.498466, -0.008356, 0.784509), "pos": Vector3(0.001193, 0.001332, -0.041609), "scale": Vector3(1.052927, 0.994244, 0.949036)},
	"DEF-cheek.T.R": {"rot": Quaternion(0.814573, 0.425736, -0.350823, 0.179286), "pos": Vector3(-0.067346, 0.073707, -0.009845), "scale": Vector3(1.053055, 0.974138, 0.972548)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.368629, -0.499199, 0.010559, 0.784093), "pos": Vector3(-0.000638, -0.002588, -0.041555), "scale": Vector3(0.958971, 1.017597, 1.022641)},
	"DEF-chin": {"rot": Quaternion(-0.686341, -0.000070, 0.000297, 0.727280), "pos": Vector3(-0.006883, -0.000424, -0.102656), "scale": Vector3(0.981694, 1.040296, 0.979476)},
	"DEF-chin.001": {"rot": Quaternion(-0.531160, -0.001093, 0.001311, 0.847270), "pos": Vector3(0.000593, -0.000136, -0.013365), "scale": Vector3(1.023396, 1.053600, 0.928426)},
	"DEF-chin.L": {"rot": Quaternion(-0.488319, 0.271863, -0.001974, 0.829236), "pos": Vector3(-0.000930, 0.001443, -0.050009), "scale": Vector3(0.990689, 1.041012, 0.967470)},
	"DEF-chin.R": {"rot": Quaternion(-0.488589, -0.272361, 0.001380, 0.828914), "pos": Vector3(-0.002882, -0.000304, -0.049939), "scale": Vector3(1.027699, 0.959183, 1.011602)},
	"DEF-ear.L": {"rot": Quaternion(-0.000249, -0.001711, -0.000075, 0.999999), "pos": Vector3(-0.000000, -0.000000, 0.000000), "scale": Vector3(0.999749, 0.999990, 1.000284)},
	"DEF-ear.L.001": {"rot": Quaternion(-0.406627, -0.180292, 0.000383, 0.895628), "pos": Vector3(0.002120, -0.000592, -0.026506), "scale": Vector3(0.938948, 1.012957, 1.044542)},
	"DEF-ear.L.002": {"rot": Quaternion(0.874628, 0.374408, -0.001567, -0.307965), "pos": Vector3(0.007991, -0.013140, -0.037737), "scale": Vector3(0.991156, 1.057547, 0.950443)},
	"DEF-ear.L.003": {"rot": Quaternion(-0.533851, -0.193251, -0.003330, 0.823193), "pos": Vector3(-0.000895, -0.001154, -0.024118), "scale": Vector3(1.025145, 0.964328, 1.009699)},
	"DEF-ear.L.004": {"rot": Quaternion(0.659256, 0.255707, 0.001953, 0.707101), "pos": Vector3(0.005634, -0.015326, -0.000715), "scale": Vector3(1.019452, 0.983072, 0.996382)},
	"DEF-ear.R": {"rot": Quaternion(-0.000121, 0.001828, 0.000024, 0.999998), "pos": Vector3(-0.000000, -0.000000, 0.000000), "scale": Vector3(1.000303, 1.000002, 0.999722)},
	"DEF-ear.R.001": {"rot": Quaternion(-0.405875, 0.177542, -0.000533, 0.896518), "pos": Vector3(0.001997, 0.000254, -0.026506), "scale": Vector3(1.030349, 1.011319, 0.962372)},
	"DEF-ear.R.002": {"rot": Quaternion(0.874652, -0.372693, 0.003506, -0.309953), "pos": Vector3(-0.002335, -0.012002, -0.036556), "scale": Vector3(1.026052, 0.934475, 1.038028)},
	"DEF-ear.R.003": {"rot": Quaternion(-0.534778, 0.191949, 0.005569, 0.822883), "pos": Vector3(-0.001187, 0.000430, -0.024139), "scale": Vector3(0.953357, 1.045274, 0.999822)},
	"DEF-ear.R.004": {"rot": Quaternion(0.659435, -0.257291, -0.001789, 0.706360), "pos": Vector3(-0.005771, -0.015379, 0.000659), "scale": Vector3(0.925539, 1.072019, 1.002181)},
	"DEF-eye.L": {"rot": Quaternion(0.000001, 0.000005, 0.000082, 1.000000), "pos": Vector3(0.000000, 0.000000, -0.000000), "scale": Vector3(0.999986, 1.000014, 1.000000)},
	"DEF-eye.R": {"rot": Quaternion(0.000004, 0.000000, 0.000039, 1.000000), "pos": Vector3(0.000000, 0.000000, -0.000000), "scale": Vector3(0.999994, 1.000006, 1.000000)},
	"DEF-eye_iris.L": {"rot": Quaternion(0.000000, 0.000000, 0.000001, 1.000000), "pos": Vector3(-0.000233, -0.000102, -0.035271), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-eye_iris.R": {"rot": Quaternion(0.000000, 0.000000, 0.000001, 1.000000), "pos": Vector3(-0.000018, -0.000358, -0.035272), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_master.L": {"rot": Quaternion(0.000003, 0.000001, 0.000064, 1.000000), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(0.999989, 1.000011, 1.000000)},
	"DEF-eye_master.R": {"rot": Quaternion(0.000002, 0.000001, 0.000040, 1.000000), "pos": Vector3(-0.000000, 0.000000, 0.000000), "scale": Vector3(0.999993, 1.000007, 1.000000)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.128013, -0.044893, 0.011698, 0.990687), "pos": Vector3(-0.000493, 0.001840, -0.054154), "scale": Vector3(1.000417, 0.982344, 1.016746)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.240966, -0.006712, -0.021794, 0.970265), "pos": Vector3(-0.012916, 0.008108, -0.063686), "scale": Vector3(1.005783, 0.953549, 1.059211)},
	"DEF-f_index.02.L": {"rot": Quaternion(0.111910, -0.015050, -0.001040, 0.993604), "pos": Vector3(0.000257, 0.001112, -0.038656), "scale": Vector3(0.999295, 0.987026, 1.013406)},
	"DEF-f_index.02.R": {"rot": Quaternion(0.251330, 0.022423, 0.007813, 0.967610), "pos": Vector3(-0.009806, 0.001511, -0.037509), "scale": Vector3(0.987108, 0.973284, 1.038903)},
	"DEF-f_index.03.L": {"rot": Quaternion(0.230566, 0.007105, -0.009316, 0.972986), "pos": Vector3(0.000241, 0.000534, -0.021373), "scale": Vector3(0.999788, 0.978566, 1.021290)},
	"DEF-f_index.03.R": {"rot": Quaternion(0.363784, -0.000312, 0.008226, 0.931447), "pos": Vector3(-0.003828, 0.000489, -0.021064), "scale": Vector3(1.010326, 0.981420, 1.008392)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.063481, 0.057242, 0.070579, 0.993837), "pos": Vector3(0.000178, 0.001606, -0.054742), "scale": Vector3(1.008273, 0.984447, 1.007011)},
	"DEF-f_middle.01.R": {"rot": Quaternion(0.183353, -0.073839, -0.067152, 0.977967), "pos": Vector3(-0.010941, 0.005725, -0.057184), "scale": Vector3(1.085414, 0.969115, 0.962778)},
	"DEF-f_middle.02.L": {"rot": Quaternion(0.128809, -0.027757, -0.024876, 0.990969), "pos": Vector3(0.000469, 0.001395, -0.046031), "scale": Vector3(0.996404, 0.986457, 1.016734)},
	"DEF-f_middle.02.R": {"rot": Quaternion(0.264714, 0.015975, 0.025313, 0.963862), "pos": Vector3(-0.009704, 0.002362, -0.044671), "scale": Vector3(0.992298, 0.948084, 1.058336)},
	"DEF-f_middle.03.L": {"rot": Quaternion(0.221346, 0.009898, 0.025649, 0.974808), "pos": Vector3(0.000266, 0.000516, -0.019290), "scale": Vector3(1.002461, 0.976450, 1.020656)},
	"DEF-f_middle.03.R": {"rot": Quaternion(0.355823, -0.006913, -0.020462, 0.934304), "pos": Vector3(-0.003340, 0.000616, -0.019035), "scale": Vector3(0.982830, 1.000626, 1.016607)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(0.032023, 0.147938, 0.063715, 0.986423), "pos": Vector3(0.000605, 0.002163, -0.055755), "scale": Vector3(1.007982, 0.989670, 1.002231)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(0.154302, -0.144187, -0.052058, 0.976059), "pos": Vector3(-0.011623, 0.007649, -0.068829), "scale": Vector3(1.143919, 0.972414, 0.894427)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(0.119325, 0.050694, 0.029390, 0.991125), "pos": Vector3(0.000256, 0.001032, -0.034055), "scale": Vector3(1.005258, 0.983343, 1.011091)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(0.252872, -0.075926, -0.019316, 0.964323), "pos": Vector3(-0.005091, 0.002565, -0.033326), "scale": Vector3(1.039804, 0.934006, 1.027785)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(0.212692, 0.021609, 0.030826, 0.976394), "pos": Vector3(0.000246, 0.000337, -0.015099), "scale": Vector3(1.004602, 0.979899, 1.015213)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(0.348769, -0.022551, -0.021385, 0.936693), "pos": Vector3(-0.002151, 0.001100, -0.014914), "scale": Vector3(0.992094, 0.951910, 1.054436)},
	"DEF-f_ring.01.L": {"rot": Quaternion(0.041072, 0.118797, 0.007528, 0.992040), "pos": Vector3(0.000775, 0.001912, -0.055556), "scale": Vector3(1.003877, 0.993598, 1.002465)},
	"DEF-f_ring.01.R": {"rot": Quaternion(0.163489, -0.115283, 0.002472, 0.979783), "pos": Vector3(-0.012629, 0.004490, -0.056653), "scale": Vector3(1.130458, 0.971843, 0.909758)},
	"DEF-f_ring.02.L": {"rot": Quaternion(0.119525, 0.006889, 0.000628, 0.992807), "pos": Vector3(0.000411, 0.001414, -0.046274), "scale": Vector3(1.000370, 0.985577, 1.013718)},
	"DEF-f_ring.02.R": {"rot": Quaternion(0.253533, -0.030461, 0.001529, 0.966846), "pos": Vector3(-0.007920, 0.003304, -0.045101), "scale": Vector3(1.016882, 0.933796, 1.050288)},
	"DEF-f_ring.03.L": {"rot": Quaternion(0.222185, 0.018847, 0.061689, 0.972868), "pos": Vector3(0.000283, 0.000469, -0.018245), "scale": Vector3(1.006855, 0.974886, 1.017825)},
	"DEF-f_ring.03.R": {"rot": Quaternion(0.357617, -0.022762, -0.051582, 0.932165), "pos": Vector3(-0.003062, 0.001085, -0.017985), "scale": Vector3(0.967149, 0.993158, 1.038913)},
	"DEF-foot.L": {"rot": Quaternion(-0.609074, -0.217229, -0.046296, 0.761379), "pos": Vector3(0.047363, 0.003351, -0.302167), "scale": Vector3(0.658109, 1.192095, 0.636251)},
	"DEF-foot.R": {"rot": Quaternion(-0.821957, 0.105645, -0.052568, 0.557191), "pos": Vector3(-0.057373, 0.025348, -0.297514), "scale": Vector3(0.585243, 1.025372, 0.602158)},
	"DEF-forearm.L": {"rot": Quaternion(0.346467, -0.075702, -0.182474, 0.917024), "pos": Vector3(0.001133, 0.000259, -0.111978), "scale": Vector3(0.847303, 0.912239, 1.051775)},
	"DEF-forearm.L.001": {"rot": Quaternion(-0.004753, -0.001802, -0.138659, 0.990327), "pos": Vector3(0.001479, -0.009310, -0.115521), "scale": Vector3(1.075447, 1.073481, 1.000827)},
	"DEF-forearm.R": {"rot": Quaternion(0.109020, 0.023206, 0.248840, 0.962110), "pos": Vector3(0.000476, -0.000304, -0.111984), "scale": Vector3(1.031954, 1.036135, 0.754620)},
	"DEF-forearm.R.001": {"rot": Quaternion(0.005173, 0.000351, -0.002503, 0.999983), "pos": Vector3(0.000178, -0.002709, -0.115749), "scale": Vector3(1.202296, 1.202874, 0.999755)},
	"DEF-forehead.L": {"rot": Quaternion(0.706845, 0.704891, 0.027824, 0.052200), "pos": Vector3(0.026000, 0.114634, -0.078550), "scale": Vector3(1.092722, 1.035479, 0.881082)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.772025, 0.620325, 0.027037, 0.135807), "pos": Vector3(0.051249, 0.105879, -0.082320), "scale": Vector3(1.107474, 1.025931, 0.874286)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.937285, 0.343969, 0.056406, 0.000646), "pos": Vector3(0.080384, 0.073128, -0.083091), "scale": Vector3(1.077463, 1.085566, 0.853771)},
	"DEF-forehead.R": {"rot": Quaternion(0.706797, -0.705008, -0.027192, 0.051587), "pos": Vector3(-0.012341, 0.114513, -0.075408), "scale": Vector3(1.092606, 1.077186, 0.851211)},
	"DEF-forehead.R.001": {"rot": Quaternion(0.771755, -0.620940, -0.025670, 0.134792), "pos": Vector3(-0.037372, 0.105599, -0.075057), "scale": Vector3(1.094151, 1.114603, 0.821677)},
	"DEF-forehead.R.002": {"rot": Quaternion(0.937371, -0.343971, -0.054956, 0.000105), "pos": Vector3(-0.067023, 0.072661, -0.071010), "scale": Vector3(1.100408, 1.101387, 0.826667)},
	"DEF-hand.L": {"rot": Quaternion(0.272908, 0.001245, -0.139236, 0.951910), "pos": Vector3(0.003174, -0.007000, -0.115514), "scale": Vector3(1.069919, 1.098665, 0.968937)},
	"DEF-hand.R": {"rot": Quaternion(0.236193, -0.045845, -0.001446, 0.970623), "pos": Vector3(0.000230, -0.003247, -0.115742), "scale": Vector3(0.917475, 1.130026, 1.527782)},
	"DEF-jaw": {"rot": Quaternion(-0.417980, 0.000071, 0.000029, 0.908456), "pos": Vector3(-0.006615, 0.027145, -0.078903), "scale": Vector3(0.966889, 1.031688, 1.002485)},
	"DEF-jaw.L": {"rot": Quaternion(0.283229, 0.161836, 0.045560, 0.944201), "pos": Vector3(0.073826, -0.003548, 0.004955), "scale": Vector3(0.932009, 1.016306, 1.045468)},
	"DEF-jaw.L.001": {"rot": Quaternion(-0.300780, 0.163234, 0.000284, 0.939620), "pos": Vector3(-0.001949, 0.000038, -0.039461), "scale": Vector3(0.966157, 1.007659, 1.026125)},
	"DEF-jaw.R": {"rot": Quaternion(0.283381, -0.159779, -0.044887, 0.944537), "pos": Vector3(-0.073826, 0.003549, -0.004955), "scale": Vector3(1.038693, 1.016379, 0.947964)},
	"DEF-jaw.R.001": {"rot": Quaternion(-0.300728, -0.162478, 0.000004, 0.939768), "pos": Vector3(-0.003051, -0.000011, -0.039358), "scale": Vector3(1.040542, 0.991089, 0.968393)},
	"DEF-jaw_master": {"rot": Quaternion(-0.000000, 0.000001, -0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.L": {"rot": Quaternion(0.233145, 0.639906, 0.549789, 0.483627), "pos": Vector3(0.019952, -0.008974, -0.039703), "scale": Vector3(1.061441, 0.993355, 0.943813)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.106730, -0.125506, 0.018611, 0.986160), "pos": Vector3(0.000472, 0.000129, -0.010102), "scale": Vector3(0.978898, 0.995608, 1.023169)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.244912, -0.153428, 0.025721, 0.956983), "pos": Vector3(0.000665, 0.000154, -0.013357), "scale": Vector3(0.974612, 0.998834, 1.023908)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.022183, -0.331392, 0.014224, 0.943125), "pos": Vector3(0.000564, -0.000191, -0.015409), "scale": Vector3(0.976274, 0.997588, 1.024605)},
	"DEF-lid.B.R": {"rot": Quaternion(-0.232907, 0.640031, 0.550482, -0.482788), "pos": Vector3(-0.019037, -0.005750, -0.039825), "scale": Vector3(0.940571, 0.972959, 1.081095)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.106757, 0.126479, -0.017426, 0.986054), "pos": Vector3(0.000416, -0.000049, -0.010111), "scale": Vector3(1.023375, 1.007148, 0.970229)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.244646, 0.153167, -0.025504, 0.957099), "pos": Vector3(0.000473, -0.000077, -0.013363), "scale": Vector3(1.026881, 1.009530, 0.964900)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.022553, 0.330492, -0.013987, 0.943436), "pos": Vector3(0.000498, -0.000094, -0.015409), "scale": Vector3(1.045357, 0.995681, 0.959679)},
	"DEF-lid.T.L": {"rot": Quaternion(0.582707, 0.012567, -0.400050, 0.707287), "pos": Vector3(-0.023752, 0.000933, -0.032622), "scale": Vector3(1.071565, 0.999489, 0.926455)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.144826, -0.360680, -0.033532, 0.920767), "pos": Vector3(-0.000244, -0.000220, -0.011892), "scale": Vector3(1.026950, 1.019532, 0.955112)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.169775, -0.199602, -0.033589, 0.964473), "pos": Vector3(-0.000039, 0.000294, -0.017629), "scale": Vector3(0.990890, 0.986679, 1.021941)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.246107, -0.316530, -0.000681, 0.916100), "pos": Vector3(-0.000125, 0.000200, -0.011807), "scale": Vector3(0.997480, 0.965828, 1.036687)},
	"DEF-lid.T.R": {"rot": Quaternion(0.582174, -0.013333, 0.398705, 0.708470), "pos": Vector3(0.023676, -0.002944, -0.032470), "scale": Vector3(0.949790, 0.994553, 1.053954)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.145026, 0.361413, 0.035112, 0.920388), "pos": Vector3(-0.000426, 0.000738, -0.011871), "scale": Vector3(1.001788, 0.979408, 1.015426)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.170808, 0.199019, 0.034036, 0.964395), "pos": Vector3(0.000388, 0.000342, -0.017624), "scale": Vector3(1.027870, 0.986141, 0.987318)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.245444, 0.316950, 0.000532, 0.916133), "pos": Vector3(0.000505, -0.000175, -0.011796), "scale": Vector3(1.041515, 1.005671, 0.950090)},
	"DEF-lip.B.L": {"rot": Quaternion(0.750893, -0.291066, -0.531706, 0.262163), "pos": Vector3(-0.004156, -0.036898, -0.087599), "scale": Vector3(1.024375, 1.032087, 0.947836)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.082385, 0.159863, -0.029882, 0.983241), "pos": Vector3(-0.000153, 0.000859, -0.011040), "scale": Vector3(1.004162, 0.984941, 1.006247)},
	"DEF-lip.B.R": {"rot": Quaternion(0.751605, 0.291516, 0.530565, 0.261934), "pos": Vector3(-0.004156, -0.036898, -0.087599), "scale": Vector3(1.034035, 1.083458, 0.888593)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.091277, -0.159623, 0.028487, 0.982536), "pos": Vector3(0.000065, -0.000572, -0.011059), "scale": Vector3(1.015059, 1.028511, 0.961231)},
	"DEF-lip.T.L": {"rot": Quaternion(0.704011, -0.236199, -0.504574, 0.440436), "pos": Vector3(-0.003273, -0.046744, -0.081526), "scale": Vector3(1.029575, 1.078518, 0.898226)},
	"DEF-lip.T.L.001": {"rot": Quaternion(-0.005402, 0.194692, 0.079966, 0.977584), "pos": Vector3(-0.000158, 0.000655, -0.011850), "scale": Vector3(1.025959, 0.993471, 0.981745)},
	"DEF-lip.T.R": {"rot": Quaternion(0.704168, 0.237059, 0.504128, 0.440234), "pos": Vector3(-0.003273, -0.046744, -0.081526), "scale": Vector3(1.023925, 1.042237, 0.938835)},
	"DEF-lip.T.R.001": {"rot": Quaternion(0.003651, -0.194629, -0.081829, 0.977451), "pos": Vector3(0.000142, -0.000861, -0.011839), "scale": Vector3(0.990741, 1.022723, 0.986579)},
	"DEF-nose": {"rot": Quaternion(0.980426, -0.000328, 0.000378, 0.196889), "pos": Vector3(0.002095, 0.113248, -0.020145), "scale": Vector3(0.957284, 0.992650, 1.052414)},
	"DEF-nose.001": {"rot": Quaternion(-0.143497, 0.003346, 0.000956, 0.989645), "pos": Vector3(-0.001292, 0.000115, -0.015674), "scale": Vector3(0.998793, 1.001615, 0.999557)},
	"DEF-nose.002": {"rot": Quaternion(-0.000284, 0.869312, 0.494264, -0.000109), "pos": Vector3(-0.000942, 0.010557, -0.019207), "scale": Vector3(0.965410, 1.012832, 1.023195)},
	"DEF-nose.003": {"rot": Quaternion(0.257513, 0.001854, -0.001155, 0.966272), "pos": Vector3(-0.000860, -0.000172, -0.011124), "scale": Vector3(0.997123, 1.011217, 0.991342)},
	"DEF-nose.004": {"rot": Quaternion(0.997584, -0.000150, 0.000301, 0.069467), "pos": Vector3(-0.001766, 0.119927, 0.026547), "scale": Vector3(1.102297, 1.140559, 0.795340)},
	"DEF-nose.L": {"rot": Quaternion(0.007084, 0.001285, 0.176601, 0.984256), "pos": Vector3(0.001650, 0.002094, -0.028557), "scale": Vector3(1.045764, 1.075254, 0.889068)},
	"DEF-nose.L.001": {"rot": Quaternion(0.204335, -0.276937, 0.095617, 0.934029), "pos": Vector3(-0.011589, 0.000355, -0.000073), "scale": Vector3(0.968648, 1.065008, 0.964674)},
	"DEF-nose.R": {"rot": Quaternion(-0.005487, -0.015561, -0.177347, 0.984010), "pos": Vector3(0.002023, -0.002286, -0.028523), "scale": Vector3(1.049870, 1.067586, 0.893454)},
	"DEF-nose.R.001": {"rot": Quaternion(0.203111, 0.277799, -0.094031, 0.934201), "pos": Vector3(0.011688, -0.001567, -0.000000), "scale": Vector3(0.981237, 0.982741, 1.037849)},
	"DEF-palm.01.L": {"rot": Quaternion(-0.000274, 0.000000, -0.000199, 1.000000), "pos": Vector3(0.000000, -0.000000, -0.000000), "scale": Vector3(0.999989, 1.000029, 0.999983)},
	"DEF-palm.01.R": {"rot": Quaternion(-0.001728, -0.009965, -0.000352, 0.999949), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(1.005635, 1.000215, 0.995013)},
	"DEF-palm.02.L": {"rot": Quaternion(-0.000063, -0.000004, -0.000102, 1.000000), "pos": Vector3(-0.000000, -0.000000, 0.000000), "scale": Vector3(0.999995, 1.000009, 0.999996)},
	"DEF-palm.02.R": {"rot": Quaternion(0.000980, 0.007701, 0.000150, 0.999970), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(0.996232, 0.999861, 1.004409)},
	"DEF-palm.03.L": {"rot": Quaternion(0.000115, -0.000011, 0.000014, 1.000000), "pos": Vector3(0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 0.999991, 1.000009)},
	"DEF-palm.03.R": {"rot": Quaternion(0.001726, 0.018263, 0.000249, 0.999832), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(0.991935, 0.999850, 1.011011)},
	"DEF-palm.04.L": {"rot": Quaternion(0.000105, -0.000001, -0.000050, 1.000000), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(0.999998, 0.999993, 1.000008)},
	"DEF-palm.04.R": {"rot": Quaternion(0.003504, 0.023547, -0.000765, 0.999716), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(0.990814, 0.999540, 1.014314)},
	"DEF-pelvis.L": {"rot": Quaternion(0.000000, 0.000002, -0.000003, 1.000000), "pos": Vector3(-0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-pelvis.R": {"rot": Quaternion(-0.000000, -0.000002, 0.000003, 1.000000), "pos": Vector3(-0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shin.L": {"rot": Quaternion(0.905828, -0.244168, 0.019395, 0.345661), "pos": Vector3(-0.043462, 0.006287, -0.222374), "scale": Vector3(1.239595, 1.027205, 0.770213)},
	"DEF-shin.L.001": {"rot": Quaternion(-0.000550, 0.038094, -0.038820, 0.998520), "pos": Vector3(0.028831, 0.000327, -0.303110), "scale": Vector3(1.091171, 1.130811, 0.992946)},
	"DEF-shin.R": {"rot": Quaternion(0.910547, 0.214754, 0.083857, 0.343152), "pos": Vector3(0.034486, 0.024170, -0.222383), "scale": Vector3(1.130319, 1.406935, 0.629116)},
	"DEF-shin.R.001": {"rot": Quaternion(-0.032565, -0.055990, -0.044416, 0.996911), "pos": Vector3(-0.032661, 0.012559, -0.299660), "scale": Vector3(1.180212, 1.082429, 0.983875)},
	"DEF-shoulder.L": {"rot": Quaternion(0.000000, -0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shoulder.R": {"rot": Quaternion(-0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine": {"rot": Quaternion(0.786936, -0.607051, 0.007768, 0.110277), "pos": Vector3(0.305813, -0.031003, 0.172372), "scale": Vector3(1.940575, 1.219830, 1.223459)},
	"DEF-spine.001": {"rot": Quaternion(-0.082033, -0.105446, 0.017951, 0.990873), "pos": Vector3(-0.000000, 0.000000, -0.151457), "scale": Vector3(0.379800, 0.382969, 1.382381)},
	"DEF-spine.002": {"rot": Quaternion(0.341909, 0.040722, 0.017311, 0.938691), "pos": Vector3(-0.030948, 0.000294, -0.094458), "scale": Vector3(0.717464, 0.738089, 0.954704)},
	"DEF-spine.003": {"rot": Quaternion(-0.520700, 0.056607, 0.018269, 0.851665), "pos": Vector3(-0.008046, 0.070407, -0.098986), "scale": Vector3(2.239310, 2.581328, 1.174430)},
	"DEF-spine.004": {"rot": Quaternion(0.554055, -0.092457, 0.024042, 0.826981), "pos": Vector3(-0.011058, -0.020490, -0.096464), "scale": Vector3(1.194701, 1.929425, 0.291023)},
	"DEF-spine.005": {"rot": Quaternion(-0.233497, -0.047777, 0.037466, 0.970460), "pos": Vector3(-0.001266, 0.002191, -0.078600), "scale": Vector3(0.956123, 1.494185, 0.877380)},
	"DEF-spine.006": {"rot": Quaternion(-0.089514, 0.069184, 0.007592, 0.993551), "pos": Vector3(-0.007418, 0.023426, -0.076187), "scale": Vector3(1.592943, 1.695254, 2.704353)},
	"DEF-teeth.B": {"rot": Quaternion(0.000003, 0.000004, 0.000095, 1.000000), "pos": Vector3(-0.000000, -0.000000, 0.000000), "scale": Vector3(1.000016, 0.999984, 1.000000)},
	"DEF-teeth.T": {"rot": Quaternion(-0.000000, 0.000000, -0.000004, 1.000000), "pos": Vector3(0.000000, 0.000000, -0.000000), "scale": Vector3(0.999999, 1.000001, 1.000000)},
	"DEF-temple.L": {"rot": Quaternion(0.994064, 0.008839, 0.093011, -0.055754), "pos": Vector3(0.085390, 0.042159, -0.054820), "scale": Vector3(0.952124, 1.018248, 1.026174)},
	"DEF-temple.R": {"rot": Quaternion(0.994200, -0.008693, -0.091615, -0.055661), "pos": Vector3(-0.077066, 0.041646, -0.041505), "scale": Vector3(1.015003, 1.017567, 0.970383)},
	"DEF-thigh.L": {"rot": Quaternion(0.902550, -0.037682, -0.308016, 0.298514), "pos": Vector3(0.105286, -0.023172, -0.064896), "scale": Vector3(0.648519, 0.820750, 0.747511)},
	"DEF-thigh.L.001": {"rot": Quaternion(0.003992, 0.013437, 0.141853, 0.989789), "pos": Vector3(-0.055658, -0.005801, -0.222562), "scale": Vector3(1.135673, 1.184683, 1.007287)},
	"DEF-thigh.R": {"rot": Quaternion(0.804554, 0.379031, 0.400592, 0.220353), "pos": Vector3(-0.063454, 0.028099, -0.062099), "scale": Vector3(0.806821, 0.806008, 0.614970)},
	"DEF-thigh.R.001": {"rot": Quaternion(-0.018620, 0.022795, 0.084219, 0.996012), "pos": Vector3(0.024905, 0.026026, -0.222878), "scale": Vector3(1.150878, 1.193722, 0.990966)},
	"DEF-thumb.01.L": {"rot": Quaternion(0.184679, 0.331527, -0.703035, 0.601436), "pos": Vector3(0.009825, 0.021005, 0.000633), "scale": Vector3(0.978288, 0.995821, 1.025301)},
	"DEF-thumb.01.R": {"rot": Quaternion(0.243775, -0.374122, 0.688260, 0.571755), "pos": Vector3(0.008557, -0.006809, 0.026465), "scale": Vector3(0.862805, 1.105882, 1.037472)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.037795, -0.032273, -0.140436, 0.988842), "pos": Vector3(0.000012, 0.001613, -0.065011), "scale": Vector3(1.014267, 0.983204, 1.002217)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.130681, 0.159843, 0.275283, 0.938932), "pos": Vector3(0.004387, 0.010784, -0.063902), "scale": Vector3(1.328889, 1.446671, 1.709220)},
	"DEF-thumb.03.L": {"rot": Quaternion(-0.097945, -0.022206, 0.015080, 0.994830), "pos": Vector3(-0.000178, 0.000495, -0.023562), "scale": Vector3(0.999254, 1.008463, 0.992250)},
	"DEF-thumb.03.R": {"rot": Quaternion(0.272435, -0.088281, 0.008985, 0.958074), "pos": Vector3(0.004237, 0.004304, -0.023050), "scale": Vector3(0.969252, 0.852310, 1.036152)},
	"DEF-toe.L": {"rot": Quaternion(-0.000014, 0.982282, -0.187407, 0.000053), "pos": Vector3(-0.000000, 0.126797, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-toe.R": {"rot": Quaternion(-0.000006, 0.982283, -0.187406, 0.000052), "pos": Vector3(0.000000, 0.126797, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-tongue": {"rot": Quaternion(0.925371, 0.000027, -0.000122, 0.379062), "pos": Vector3(-0.003860, -0.026653, -0.076513), "scale": Vector3(1.000000, 0.997540, 1.002511)},
	"DEF-tongue.001": {"rot": Quaternion(-0.179439, 0.000188, 0.000088, 0.983769), "pos": Vector3(0.000204, 0.000069, -0.014196), "scale": Vector3(1.000016, 0.999985, 1.000018)},
	"DEF-tongue.002": {"rot": Quaternion(-0.355515, -0.000035, -0.000330, 0.934671), "pos": Vector3(-0.000297, -0.000105, -0.018851), "scale": Vector3(0.999999, 1.000451, 0.999971)},
	"DEF-upper_arm.L": {"rot": Quaternion(-0.516757, -0.414838, -0.504070, 0.553882), "pos": Vector3(-0.000838, -0.030653, -0.102902), "scale": Vector3(0.822729, 0.897402, 0.937450)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(0.000116, -0.000772, -0.177339, 0.984150), "pos": Vector3(0.001562, -0.000185, -0.111979), "scale": Vector3(1.202976, 1.222476, 1.000022)},
	"DEF-upper_arm.R": {"rot": Quaternion(-0.380176, 0.621330, 0.408132, 0.550312), "pos": Vector3(0.000847, -0.030602, -0.102886), "scale": Vector3(0.813614, 0.890985, 0.954342)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(-0.000127, -0.000472, 0.248887, 0.968532), "pos": Vector3(0.000795, -0.000043, -0.111986), "scale": Vector3(1.218989, 1.206524, 1.000005)},
	"MCH-eye.L": {"rot": Quaternion(0.002279, 0.023064, 0.004715, 0.999720), "pos": Vector3(0.000147, 0.000242, 0.036375), "scale": Vector3(0.998871, 1.000882, 1.000460)},
	"MCH-eye.R": {"rot": Quaternion(0.002271, -0.022721, 0.002993, 0.999735), "pos": Vector3(0.000105, 0.000231, 0.036376), "scale": Vector3(0.999647, 1.000606, 0.999827)},
	"MCH-jaw_master_bottom": {"rot": Quaternion(0.958203, -0.000185, 0.000219, 0.286088), "pos": Vector3(0.000660, 0.037433, -0.006271), "scale": Vector3(0.999949, 0.994159, 1.005857)},
	"MCH-jaw_master_top": {"rot": Quaternion(0.958203, -0.000185, 0.000219, 0.286089), "pos": Vector3(0.000660, 0.037433, -0.006271), "scale": Vector3(0.999949, 0.994160, 1.005857)},
	"MCH-spine": {"rot": Quaternion(-0.805314, 0.037464, 0.033915, 0.590691), "pos": Vector3(-0.009034, -0.009129, 0.124085), "scale": Vector3(1.415475, 1.145119, 1.141917)},
	"MCH-spine.001": {"rot": Quaternion(-0.034171, -0.003519, 0.051172, 0.998099), "pos": Vector3(-0.009034, 0.124829, 0.054076), "scale": Vector3(1.420048, 1.141832, 1.141831)},
	"MCH-spine.002": {"rot": Quaternion(0.099288, -0.019596, 0.012175, 0.994791), "pos": Vector3(-0.001745, 0.109059, 0.116428), "scale": Vector3(1.096603, 1.047113, 1.047113)},
	"MCH-spine.003": {"rot": Quaternion(-0.562065, -0.007214, 0.021891, 0.826772), "pos": Vector3(-0.001745, 0.038452, -0.063490), "scale": Vector3(1.096481, 1.047176, 1.047162)},
	"MCH-thigh_tweak.L": {"rot": Quaternion(0.797544, -0.166834, -0.437968, 0.379835), "pos": Vector3(0.090560, -0.016096, -0.048496), "scale": Vector3(0.702492, 0.765486, 0.568622)},
	"MCH-thigh_tweak.R": {"rot": Quaternion(0.802047, 0.166787, 0.426257, 0.383677), "pos": Vector3(-0.081254, 0.008804, -0.073091), "scale": Vector3(0.673895, 0.766281, 0.601228)},
	"MCH-torso.parent": {"rot": Quaternion(0.029712, -0.659779, 0.009832, 0.750808), "pos": Vector3(-0.051381, 1.066000, 0.032981), "scale": Vector3(0.934307, 0.934307, 0.934307)},
	"ORG-breast.L": {"rot": Quaternion(0.053148, 0.922090, -0.380538, -0.045996), "pos": Vector3(0.080724, -0.052272, -0.090800), "scale": Vector3(1.677126, 1.982911, 1.473497)},
	"ORG-breast.R": {"rot": Quaternion(0.043074, 0.912750, -0.405811, 0.018686), "pos": Vector3(-0.080586, -0.052267, -0.090841), "scale": Vector3(1.677212, 1.982883, 1.473440)},
	"ORG-ear.L": {"rot": Quaternion(0.013586, -0.072868, 0.098738, 0.992349), "pos": Vector3(0.073340, 0.030883, 0.003522), "scale": Vector3(0.977550, 0.999439, 1.022506)},
	"ORG-ear.R": {"rot": Quaternion(0.013579, 0.072205, -0.098704, 0.992401), "pos": Vector3(-0.074709, 0.030415, 0.015656), "scale": Vector3(1.022584, 1.000868, 0.976006)},
	"ORG-eye.L": {"rot": Quaternion(0.000036, 0.000207, 0.004756, 0.999989), "pos": Vector3(0.000147, 0.000242, 0.036375), "scale": Vector3(0.999306, 1.000874, 1.000001)},
	"ORG-eye.R": {"rot": Quaternion(-0.000037, 0.000124, 0.002965, 0.999996), "pos": Vector3(0.000105, 0.000231, 0.036376), "scale": Vector3(0.999548, 1.000522, 1.000001)},
	"ORG-face": {"rot": Quaternion(-0.023904, -0.020640, -0.000476, 0.999501), "pos": Vector3(0.000000, 0.000000, -0.000000), "scale": Vector3(0.998294, 0.999410, 1.005751)},
	"ORG-jaw_master": {"rot": Quaternion(-0.000034, 0.000197, -0.000140, 1.000000), "pos": Vector3(-0.000000, -0.000000, 0.000000), "scale": Vector3(0.999987, 0.999987, 1.000027)},
	"ORG-nose_master": {"rot": Quaternion(0.000217, 0.707304, -0.706910, 0.000215), "pos": Vector3(-0.001482, 0.113964, 0.022866), "scale": Vector3(0.999949, 1.000043, 1.000007)},
	"ORG-palm.01.L": {"rot": Quaternion(0.011494, 0.075090, -0.735242, 0.673535), "pos": Vector3(-0.001563, 0.010256, -0.017474), "scale": Vector3(0.996196, 1.010564, 0.993271)},
	"ORG-palm.01.R": {"rot": Quaternion(-0.009567, -0.033990, 0.735959, 0.676104), "pos": Vector3(0.001010, 0.004140, -0.015129), "scale": Vector3(1.038329, 1.017800, 0.955462)},
	"ORG-palm.02.L": {"rot": Quaternion(-0.004409, -0.007400, -0.739925, 0.672634), "pos": Vector3(-0.003743, 0.000236, -0.019838), "scale": Vector3(0.995313, 1.004126, 1.000556)},
	"ORG-palm.02.R": {"rot": Quaternion(-0.019104, 0.041294, 0.737479, 0.673836), "pos": Vector3(0.002976, -0.006357, -0.019231), "scale": Vector3(0.971727, 1.004052, 1.035542)},
	"ORG-palm.03.L": {"rot": Quaternion(-0.027729, -0.050396, -0.704808, 0.707062), "pos": Vector3(-0.003982, -0.009393, -0.019452), "scale": Vector3(0.998882, 0.997426, 1.003653)},
	"ORG-palm.03.R": {"rot": Quaternion(-0.040568, 0.079086, 0.701210, 0.707392), "pos": Vector3(0.003117, -0.015546, -0.020569), "scale": Vector3(0.928701, 0.995482, 1.081615)},
	"ORG-palm.04.L": {"rot": Quaternion(-0.036179, -0.078036, -0.740988, 0.665987), "pos": Vector3(-0.003256, -0.018795, -0.017778), "scale": Vector3(0.994374, 0.999985, 1.005556)},
	"ORG-palm.04.R": {"rot": Quaternion(-0.045124, 0.105576, 0.737186, 0.665864), "pos": Vector3(0.002346, -0.024079, -0.020602), "scale": Vector3(0.899102, 0.994928, 1.106496)},
	"ORG-pelvis.L": {"rot": Quaternion(-0.126373, -0.250025, 0.928049, 0.245443), "pos": Vector3(0.000000, -0.000000, -0.000000), "scale": Vector3(0.999508, 1.002298, 0.998190)},
	"ORG-pelvis.R": {"rot": Quaternion(0.126373, -0.250025, 0.928049, -0.245442), "pos": Vector3(0.000000, -0.000000, -0.000000), "scale": Vector3(1.000515, 0.997536, 1.001944)},
	"ORG-shoulder.L": {"rot": Quaternion(-0.424921, -0.565192, 0.424921, 0.565192), "pos": Vector3(0.027694, 0.001424, -0.113545), "scale": Vector3(0.999977, 1.000023, 1.000000)},
	"ORG-shoulder.R": {"rot": Quaternion(-0.424921, 0.565192, -0.424921, 0.565192), "pos": Vector3(-0.052292, -0.023848, -0.154696), "scale": Vector3(0.999977, 1.000023, 1.000000)},
	"ORG-spine": {"rot": Quaternion(0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-spine.003": {"rot": Quaternion(-0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-spine.004": {"rot": Quaternion(0.343375, -0.049770, -0.022698, 0.937604), "pos": Vector3(-0.000066, -0.000673, -0.103599), "scale": Vector3(1.160559, 1.271530, 0.668350)},
	"ORG-spine.005": {"rot": Quaternion(-0.028068, -0.005697, 0.060793, 0.997739), "pos": Vector3(-0.000377, -0.000000, -0.080098), "scale": Vector3(0.919050, 0.921501, 0.922407)},
	"ORG-spine.006": {"rot": Quaternion(0.032431, 0.072951, 0.030364, 0.996346), "pos": Vector3(-0.000973, 0.002844, -0.086328), "scale": Vector3(1.619113, 1.537555, 2.814728)},
	"ORG-teeth.B": {"rot": Quaternion(0.879987, 0.000042, -0.000026, 0.474998), "pos": Vector3(-0.004076, -0.031740, -0.083382), "scale": Vector3(0.999999, 0.997689, 1.002305)},
	"ORG-teeth.T": {"rot": Quaternion(-0.706910, -0.000215, -0.000217, 0.707304), "pos": Vector3(-0.001995, 0.113429, 0.029009), "scale": Vector3(0.999949, 1.000043, 1.000007)},
	"breast.L.002": {"rot": Quaternion(0.118817, 0.003584, -0.132832, 0.983984), "pos": Vector3(-0.000009, -0.000003, -0.059653), "scale": Vector3(0.999954, 1.000073, 0.999972)},
	"breast.L.004": {"rot": Quaternion(-0.153005, 0.215385, -0.033300, 0.963893), "pos": Vector3(-0.000027, -0.000002, -0.131120), "scale": Vector3(1.244180, 1.352162, 1.254409)},
	"breast.R.002": {"rot": Quaternion(0.118814, -0.003584, 0.132825, 0.983986), "pos": Vector3(-0.000009, 0.000003, -0.059654), "scale": Vector3(1.000051, 0.999918, 1.000030)},
	"breast.R.004": {"rot": Quaternion(-0.153005, -0.215385, 0.033300, 0.963893), "pos": Vector3(-0.000025, 0.000002, -0.131120), "scale": Vector3(1.244627, 1.352189, 1.253933)},
	"eye_master.L": {"rot": Quaternion(0.021627, 0.706909, -0.706504, 0.025769), "pos": Vector3(0.033583, 0.094631, -0.023239), "scale": Vector3(0.515817, 0.579726, 0.573408)},
	"eye_master.R": {"rot": Quaternion(-0.021195, 0.706899, -0.706543, -0.025336), "pos": Vector3(-0.029447, 0.094432, -0.018073), "scale": Vector3(0.527268, 0.567101, 0.573446)},
	"jaw_master": {"rot": Quaternion(0.958203, -0.000185, 0.000219, 0.286088), "pos": Vector3(0.000660, 0.037433, -0.006271), "scale": Vector3(0.999950, 0.994160, 1.005857)},
	"spine_fk": {"rot": Quaternion(0.902278, -0.000300, -0.000295, 0.431155), "pos": Vector3(0.000050, -0.016492, -0.000007), "scale": Vector3(1.036269, 0.999534, 1.000462)},
	"spine_fk.001": {"rot": Quaternion(0.785633, 0.000000, 0.000000, 0.618692), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 0.999999)},
	"spine_fk.002": {"rot": Quaternion(0.641567, 0.000000, 0.000000, 0.767067), "pos": Vector3(0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"spine_fk.003": {"rot": Quaternion(0.579213, -0.000004, -0.000004, 0.815176), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000035, 0.999966)},
	"thigh_tweak.L": {"rot": Quaternion(0.006929, -0.019702, -0.107327, 0.994004), "pos": Vector3(0.031136, -0.008768, -0.006199), "scale": Vector3(1.146448, 1.127494, 0.993163)},
	"thigh_tweak.R": {"rot": Quaternion(0.000774, 0.012331, -0.110017, 0.993853), "pos": Vector3(0.041437, -0.006881, 0.002588), "scale": Vector3(1.133838, 1.135156, 0.995235)},
	"torso": {"rot": Quaternion(-0.369658, 0.002418, -0.003964, 0.929156), "pos": Vector3(0.034255, -0.715912, -0.407277), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"tweak_spine": {"rot": Quaternion(-0.000000, -0.000066, 0.000025, 1.000000), "pos": Vector3(0.000552, -0.000016, 0.151456), "scale": Vector3(1.000001, 1.000000, 1.000000)},
	"tweak_spine.003": {"rot": Quaternion(-0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000000, 0.000001, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
}


## Postura base (dicionario osso -> {"rot","pos"}) para o palco aplicar.
func base_pose() -> Dictionary:
	return BASE_POSE


## Parceiro masculino na pose (delta sobre o repouso do male.glb,
## medido no hibana_cum.blend, frame base 760): 177 ossos (171 DEF + 6 nao-DEF
## com peso de pele). O no do modelo fica na identidade — o
## deslocamento relativo a Hibana esta nos locais dos ossos.
## DESVIO DELIBERADO (2026-12-10, Fidelidade V30, V-VAL-11): o DEF-spine dele foi
## levantado (+0,230 m em Y no mundo, -0,060 m em X) porque na fonte a pelve dele esta
## 239 mm abaixo da base da peca — a peca flutua, sem conexao com ele (base->pelve
## 238,6 mm, medido no HEAD 2f65863). Padrao do fix da amazon (be832c2, +0,200 m) e
## da ride (12a75ce, +0,214 m). A BASE_POSE dela nao foi tocada.
const MALE_BASE_POSE := {
	"DEF-breast.L": {"rot": Quaternion(0.342112, 0.397549, 0.572109, 0.630560), "pos": Vector3(0.467973, -0.015115, -1.310993), "scale": Vector3(1.033547, 1.034082, 1.034020)},
	"DEF-breast.R": {"rot": Quaternion(0.351087, 0.397549, 0.566645, 0.630560), "pos": Vector3(0.294052, 0.148194, -1.334130), "scale": Vector3(1.033595, 1.034082, 1.033972)},
	"DEF-brow.B.L": {"rot": Quaternion(-0.320173, 0.855322, 0.374130, -0.161058), "pos": Vector3(-0.698741, -1.380925, -0.011103), "scale": Vector3(1.033883, 1.033878, 1.033882)},
	"DEF-brow.B.L.001": {"rot": Quaternion(-0.251231, 0.004436, 0.019276, 0.967725), "pos": Vector3(-0.000001, 0.026927, 0.000000), "scale": Vector3(0.999999, 1.000000, 1.000001)},
	"DEF-brow.B.L.002": {"rot": Quaternion(-0.304000, 0.009493, 0.060799, 0.950683), "pos": Vector3(0.000000, 0.025907, 0.000000), "scale": Vector3(1.000001, 0.999996, 1.000004)},
	"DEF-brow.B.L.003": {"rot": Quaternion(-0.206728, 0.003956, 0.071051, 0.975807), "pos": Vector3(0.000000, 0.015336, 0.000000), "scale": Vector3(1.000000, 0.999997, 1.000002)},
	"DEF-brow.B.L.004": {"rot": Quaternion(-0.093450, -0.177007, -0.675677, 0.709504), "pos": Vector3(-0.693202, -1.370214, 0.062619), "scale": Vector3(1.033882, 1.033881, 1.033882)},
	"DEF-brow.B.R": {"rot": Quaternion(-0.092157, -0.161786, 0.297148, 0.936502), "pos": Vector3(-0.680436, -1.434506, 0.174965), "scale": Vector3(1.033881, 1.033883, 1.033880)},
	"DEF-brow.B.R.001": {"rot": Quaternion(-0.251233, -0.004435, -0.019275, 0.967725), "pos": Vector3(0.000001, 0.026928, 0.000000), "scale": Vector3(1.000000, 0.999999, 0.999999)},
	"DEF-brow.B.R.002": {"rot": Quaternion(-0.304002, -0.009491, -0.060795, 0.950682), "pos": Vector3(-0.000001, 0.025906, -0.000001), "scale": Vector3(1.000006, 0.999990, 1.000005)},
	"DEF-brow.B.R.003": {"rot": Quaternion(-0.206731, -0.003957, -0.071062, 0.975806), "pos": Vector3(0.000001, 0.015337, 0.000000), "scale": Vector3(0.999988, 1.000020, 0.999991)},
	"DEF-brow.B.R.004": {"rot": Quaternion(0.606443, 0.636369, 0.221271, -0.422256), "pos": Vector3(-0.687716, -1.386273, 0.118388), "scale": Vector3(1.033880, 1.033883, 1.033880)},
	"DEF-brow.T.L": {"rot": Quaternion(-0.178295, 0.165044, 0.675186, 0.696487), "pos": Vector3(-0.669900, -1.393949, -0.020571), "scale": Vector3(1.033882, 1.033879, 1.033881)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.382832, 0.595392, 0.272019, 0.651884), "pos": Vector3(-0.728886, -1.392493, -0.022076), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.230460, 0.001450, 0.250759, 0.940216), "pos": Vector3(-0.000001, 0.068701, 0.000000), "scale": Vector3(1.000001, 0.999999, 1.000001)},
	"DEF-brow.T.L.003": {"rot": Quaternion(0.787498, 0.573443, 0.121787, 0.190205), "pos": Vector3(-0.705044, -1.353879, 0.070566), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-brow.T.R": {"rot": Quaternion(-0.583693, 0.632734, 0.425993, 0.278351), "pos": Vector3(-0.651077, -1.449047, 0.170769), "scale": Vector3(1.033881, 1.033880, 1.033882)},
	"DEF-brow.T.R.001": {"rot": Quaternion(-0.132243, 0.785151, -0.161062, 0.583189), "pos": Vector3(-0.708671, -1.451664, 0.183409), "scale": Vector3(1.033881, 1.033880, 1.033881)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.230460, -0.001449, -0.250760, 0.940216), "pos": Vector3(0.000001, 0.068701, 0.000000), "scale": Vector3(1.000001, 0.999998, 1.000001)},
	"DEF-brow.T.R.003": {"rot": Quaternion(-0.032652, 0.452884, -0.689526, 0.564254), "pos": Vector3(-0.699932, -1.368842, 0.122531), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-cheek.B.L": {"rot": Quaternion(-0.577447, -0.290401, 0.580796, 0.494871), "pos": Vector3(-0.584947, -1.369364, 0.052339), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.666127, 0.000000, 0.080985, 0.741428), "pos": Vector3(0.000000, 0.085694, 0.000000), "scale": Vector3(1.000001, 0.999999, 1.000001)},
	"DEF-cheek.B.R": {"rot": Quaternion(-0.581294, 0.287024, 0.743430, -0.164395), "pos": Vector3(-0.579483, -1.385358, 0.107878), "scale": Vector3(1.033881, 1.033881, 1.033880)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.666127, 0.000000, -0.080985, 0.741428), "pos": Vector3(0.000001, 0.085693, 0.000000), "scale": Vector3(1.000001, 0.999999, 1.000000)},
	"DEF-cheek.T.L": {"rot": Quaternion(0.376736, 0.200488, -0.372930, 0.823891), "pos": Vector3(-0.669900, -1.393949, -0.020571), "scale": Vector3(1.033881, 1.033882, 1.033881)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.371601, 0.000001, 0.522111, 0.767667), "pos": Vector3(0.000001, 0.058251, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.T.R": {"rot": Quaternion(0.376553, 0.910861, -0.168544, 0.011524), "pos": Vector3(-0.651077, -1.449047, 0.170769), "scale": Vector3(1.033880, 1.033882, 1.033881)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.371600, -0.000001, -0.522110, 0.767668), "pos": Vector3(-0.000001, 0.058251, 0.000000), "scale": Vector3(1.000000, 0.999999, 1.000001)},
	"DEF-chin": {"rot": Quaternion(0.663671, -0.473010, 0.568612, -0.111725), "pos": Vector3(-0.521617, 1.184979, 0.757717), "scale": Vector3(1.033876, 1.033889, 1.033877)},
	"DEF-chin.001": {"rot": Quaternion(-0.505831, 0.000000, 0.000000, 0.862633), "pos": Vector3(0.000000, 0.018715, 0.000000), "scale": Vector3(1.000009, 0.999992, 1.000000)},
	"DEF-chin.L": {"rot": Quaternion(-0.526525, 0.000000, 0.288906, 0.799565), "pos": Vector3(0.000000, 0.069995, 0.000000), "scale": Vector3(0.999999, 1.000000, 0.999999)},
	"DEF-chin.R": {"rot": Quaternion(-0.526526, 0.000000, -0.288906, 0.799565), "pos": Vector3(0.000001, 0.069995, 0.000000), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-ear.L": {"rot": Quaternion(-0.334691, 0.423207, 0.639051, 0.548171), "pos": Vector3(-0.527387, -1.539661, 0.076644), "scale": Vector3(1.033881, 1.033882, 1.033881)},
	"DEF-ear.L.001": {"rot": Quaternion(-0.591836, 0.069049, 0.654303, 0.465671), "pos": Vector3(-0.565225, -1.541230, 0.083334), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-ear.L.002": {"rot": Quaternion(0.737228, 0.559872, -0.361583, -0.110884), "pos": Vector3(-0.582290, -1.554978, 0.071954), "scale": Vector3(1.033879, 1.033885, 1.033879)},
	"DEF-ear.L.003": {"rot": Quaternion(-0.517760, 0.000000, -0.192016, 0.833699), "pos": Vector3(0.000000, 0.033812, -0.000001), "scale": Vector3(1.000003, 0.999999, 0.999999)},
	"DEF-ear.L.004": {"rot": Quaternion(0.226877, 0.810518, 0.310677, 0.441665), "pos": Vector3(-0.529602, -1.556363, 0.059940), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-ear.R": {"rot": Quaternion(-0.422579, 0.534914, 0.484565, 0.548171), "pos": Vector3(-0.747823, -1.408980, 0.029563), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-ear.R.001": {"rot": Quaternion(-0.511684, 0.357584, 0.742287, 0.243564), "pos": Vector3(-0.785640, -1.402318, 0.031682), "scale": Vector3(1.033882, 1.033880, 1.033882)},
	"DEF-ear.R.002": {"rot": Quaternion(-0.411470, -0.104748, 0.818099, -0.387859), "pos": Vector3(-0.803604, -1.417767, 0.038636), "scale": Vector3(1.033880, 1.033883, 1.033880)},
	"DEF-ear.R.003": {"rot": Quaternion(-0.517759, 0.000000, 0.192017, 0.833699), "pos": Vector3(0.000000, 0.033812, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R.004": {"rot": Quaternion(-0.070516, 0.585223, -0.145806, 0.794533), "pos": Vector3(-0.751362, -1.431461, 0.036271), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-eye.L": {"rot": Quaternion(0.394192, 0.563430, 0.476097, 0.548170), "pos": Vector3(0.734381, -0.032759, -1.459484), "scale": Vector3(1.033882, 1.033881, 1.033881)},
	"DEF-eye.R": {"rot": Quaternion(0.386690, 0.568546, 0.476167, 0.548170), "pos": Vector3(0.617214, 0.082459, -1.486805), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-eye_iris.L": {"rot": Quaternion(-0.000001, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.043891, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_iris.R": {"rot": Quaternion(-0.000001, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000001, 0.043891, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_master.L": {"rot": Quaternion(0.390449, 0.578775, 0.460519, 0.548171), "pos": Vector3(0.734710, -0.067738, -1.458114), "scale": Vector3(1.033881, 1.033882, 1.033881)},
	"DEF-eye_master.R": {"rot": Quaternion(0.390449, 0.578775, 0.460519, 0.548171), "pos": Vector3(0.617608, 0.037835, -1.488446), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.090565, -0.008428, -0.046103, 0.994787), "pos": Vector3(0.003965, 0.063839, -0.000729), "scale": Vector3(0.997011, 1.009197, 0.993789)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.125436, 0.010112, 0.041393, 0.991186), "pos": Vector3(-0.003971, 0.062896, 0.000997), "scale": Vector3(0.997713, 1.005251, 0.997165)},
	"DEF-f_index.02.L": {"rot": Quaternion(0.068042, 0.001824, -0.014963, 0.997569), "pos": Vector3(0.001464, 0.048312, 0.002811), "scale": Vector3(0.997869, 1.017431, 0.984426)},
	"DEF-f_index.02.R": {"rot": Quaternion(-0.096727, -0.004099, 0.014715, 0.995194), "pos": Vector3(-0.003096, 0.048300, 0.001264), "scale": Vector3(0.995857, 0.993015, 1.011036)},
	"DEF-f_index.03.L": {"rot": Quaternion(0.188098, 0.008787, 0.007379, 0.982083), "pos": Vector3(0.000890, 0.026711, 0.001543), "scale": Vector3(1.000441, 1.037040, 0.961083)},
	"DEF-f_index.03.R": {"rot": Quaternion(0.023662, -0.007957, -0.008742, 0.999650), "pos": Vector3(-0.001515, 0.026715, 0.000668), "scale": Vector3(0.996353, 0.996353, 0.996353)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.025807, -0.070956, 0.053192, 0.995726), "pos": Vector3(0.004345, 0.070027, 0.000450), "scale": Vector3(1.005787, 1.005403, 0.988780)},
	"DEF-f_middle.01.R": {"rot": Quaternion(0.061094, 0.068861, -0.059989, 0.993945), "pos": Vector3(-0.004599, 0.070193, 0.002269), "scale": Vector3(1.008795, 1.001857, 0.989401)},
	"DEF-f_middle.02.L": {"rot": Quaternion(0.084977, 0.026222, -0.026268, 0.995691), "pos": Vector3(0.002129, 0.057534, 0.003100), "scale": Vector3(0.993368, 1.022221, 0.984016)},
	"DEF-f_middle.02.R": {"rot": Quaternion(-0.079737, -0.029916, 0.021531, 0.996134), "pos": Vector3(-0.003741, 0.057522, 0.000956), "scale": Vector3(0.990178, 0.999086, 1.010634)},
	"DEF-f_middle.03.L": {"rot": Quaternion(0.178660, -0.026133, 0.008583, 0.983526), "pos": Vector3(0.000923, 0.024110, 0.001324), "scale": Vector3(1.002783, 1.032173, 0.963880)},
	"DEF-f_middle.03.R": {"rot": Quaternion(0.014000, 0.026520, -0.004090, 0.999542), "pos": Vector3(-0.001429, 0.024114, 0.000490), "scale": Vector3(1.005219, 1.000085, 0.994668)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(-0.005962, -0.067763, 0.143629, 0.987291), "pos": Vector3(0.003387, 0.071452, 0.000583), "scale": Vector3(0.999534, 1.017326, 0.982906)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(0.029317, 0.062140, -0.150453, 0.986227), "pos": Vector3(-0.002931, 0.073168, 0.002925), "scale": Vector3(0.997942, 1.016462, 0.985504)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(0.076382, -0.031347, 0.048714, 0.995394), "pos": Vector3(0.001689, 0.042562, 0.002333), "scale": Vector3(1.010859, 1.006957, 0.981945)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(-0.088730, 0.038881, -0.042194, 0.994402), "pos": Vector3(-0.002884, 0.042555, 0.000680), "scale": Vector3(1.016035, 0.984642, 0.999079)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(0.169815, -0.031431, 0.020735, 0.984756), "pos": Vector3(0.000836, 0.018870, 0.000906), "scale": Vector3(1.005433, 1.024323, 0.969471)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(0.005426, 0.034267, -0.015765, 0.999274), "pos": Vector3(-0.001100, 0.018874, 0.000112), "scale": Vector3(1.008889, 0.996355, 0.994704)},
	"DEF-f_ring.01.L": {"rot": Quaternion(0.003089, -0.010153, 0.116688, 0.993112), "pos": Vector3(0.004083, 0.071460, 0.000285), "scale": Vector3(1.003686, 1.008115, 0.988154)},
	"DEF-f_ring.01.R": {"rot": Quaternion(0.038579, 0.005721, -0.121329, 0.991846), "pos": Vector3(-0.004298, 0.072505, 0.002338), "scale": Vector3(1.005224, 1.005895, 0.988939)},
	"DEF-f_ring.02.L": {"rot": Quaternion(0.076054, -0.000809, 0.006853, 0.997080), "pos": Vector3(0.002164, 0.057837, 0.003159), "scale": Vector3(1.001150, 1.014927, 0.983678)},
	"DEF-f_ring.02.R": {"rot": Quaternion(-0.088925, 0.002078, -0.006387, 0.996016), "pos": Vector3(-0.003806, 0.057827, 0.000995), "scale": Vector3(1.001920, 0.992233, 1.005799)},
	"DEF-f_ring.03.L": {"rot": Quaternion(0.179416, -0.062348, 0.016238, 0.981661), "pos": Vector3(0.000941, 0.022803, 0.001197), "scale": Vector3(1.006458, 1.028145, 0.964350)},
	"DEF-f_ring.03.R": {"rot": Quaternion(0.015213, 0.063604, -0.005960, 0.997841), "pos": Vector3(-0.001344, 0.022809, 0.000332), "scale": Vector3(1.011760, 0.999253, 0.988857)},
	"DEF-foot.L": {"rot": Quaternion(-0.531629, 0.644290, 0.186134, 0.517315), "pos": Vector3(-0.047779, 0.251245, 0.059831), "scale": Vector3(0.929493, 1.000000, 1.140259)},
	"DEF-foot.R": {"rot": Quaternion(-0.380518, 0.061870, 0.384299, 0.838864), "pos": Vector3(0.016541, 0.254203, 0.067091), "scale": Vector3(1.089181, 1.000000, 1.153387)},
	"DEF-forearm.L": {"rot": Quaternion(0.760659, 0.190326, -0.242247, 0.571393), "pos": Vector3(0.005665, 0.131990, -0.008360), "scale": Vector3(0.920189, 1.190441, 0.911997)},
	"DEF-forearm.L.001": {"rot": Quaternion(0.000594, 0.100700, 0.000600, 0.994916), "pos": Vector3(-0.001888, 0.108913, 0.002146), "scale": Vector3(1.147645, 1.000139, 1.085303)},
	"DEF-forearm.R": {"rot": Quaternion(0.841587, -0.145349, 0.252521, 0.454795), "pos": Vector3(-0.004638, 0.131949, -0.009622), "scale": Vector3(0.921669, 1.195853, 0.907090)},
	"DEF-forearm.R.001": {"rot": Quaternion(0.001716, -0.152098, -0.002291, 0.988361), "pos": Vector3(0.004803, 0.108815, 0.004607), "scale": Vector3(1.084550, 1.000774, 1.012097)},
	"DEF-forehead.L": {"rot": Quaternion(0.698109, 0.701605, 0.068956, -0.125059), "pos": Vector3(-0.749097, -1.354575, 0.074007), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.664625, 0.746600, 0.024335, -0.016438), "pos": Vector3(-0.755582, -1.356732, 0.035889), "scale": Vector3(1.033879, 1.033885, 1.033879)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.681278, 0.668630, -0.254380, 0.155194), "pos": Vector3(-0.759413, -1.390714, -0.018107), "scale": Vector3(1.033882, 1.033879, 1.033882)},
	"DEF-forehead.R": {"rot": Quaternion(0.061612, 0.138712, -0.695834, 0.701982), "pos": Vector3(-0.743860, -1.369904, 0.127239), "scale": Vector3(1.033880, 1.033883, 1.033881)},
	"DEF-forehead.R.001": {"rot": Quaternion(0.119848, 0.237638, -0.638075, 0.722513), "pos": Vector3(-0.743478, -1.392162, 0.158927), "scale": Vector3(1.033879, 1.033885, 1.033878)},
	"DEF-forehead.R.002": {"rot": Quaternion(0.363443, 0.399086, -0.632956, 0.554983), "pos": Vector3(-0.739280, -1.449647, 0.186547), "scale": Vector3(1.033882, 1.033878, 1.033883)},
	"DEF-hand.L": {"rot": Quaternion(-0.583913, 0.101954, 0.018648, 0.805173), "pos": Vector3(-0.001863, 0.108901, 0.001483), "scale": Vector3(1.126727, 1.059086, 0.990341)},
	"DEF-hand.R": {"rot": Quaternion(-0.209854, -0.153190, 0.107007, 0.959710), "pos": Vector3(0.004997, 0.108767, 0.002626), "scale": Vector3(1.124726, 0.925762, 1.036075)},
	"DEF-jaw": {"rot": Quaternion(0.583367, -0.245693, 0.697635, -0.335594), "pos": Vector3(-0.531150, 1.219316, 0.796272), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-jaw.L": {"rot": Quaternion(-0.256441, -0.238883, -0.576458, 0.738153), "pos": Vector3(-0.659693, 1.162124, 0.876182), "scale": Vector3(1.033880, 1.033882, 1.033881)},
	"DEF-jaw.L.001": {"rot": Quaternion(-0.298708, 0.000000, 0.157656, 0.941232), "pos": Vector3(0.000001, 0.055256, 0.000000), "scale": Vector3(1.000001, 1.000000, 1.000000)},
	"DEF-jaw.R": {"rot": Quaternion(-0.169681, -0.307992, -0.777930, 0.520743), "pos": Vector3(-0.639526, 1.323881, 0.737107), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-jaw.R.001": {"rot": Quaternion(-0.298707, 0.000000, -0.157656, 0.941232), "pos": Vector3(-0.000001, 0.055257, 0.000000), "scale": Vector3(1.000001, 0.999999, 1.000000)},
	"DEF-jaw_master": {"rot": Quaternion(-0.390449, -0.067380, -0.736558, 0.548171), "pos": Vector3(-0.649609, 1.243003, 0.806645), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-lid.B.L": {"rot": Quaternion(0.942604, -0.161880, 0.224635, 0.186630), "pos": Vector3(0.721454, -0.030652, -1.416123), "scale": Vector3(1.033884, 1.033875, 1.033884)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.097242, -0.016503, -0.126243, 0.987084), "pos": Vector3(0.000001, 0.012512, 0.000000), "scale": Vector3(0.999995, 1.000011, 0.999993)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.224858, -0.023274, -0.148991, 0.962652), "pos": Vector3(-0.000001, 0.016663, 0.000001), "scale": Vector3(1.000003, 0.999993, 1.000003)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.022744, -0.014688, -0.315969, 0.948383), "pos": Vector3(0.000000, 0.019080, -0.000002), "scale": Vector3(1.000002, 0.999996, 1.000001)},
	"DEF-lid.B.R": {"rot": Quaternion(-0.305388, 0.937996, -0.059421, 0.152873), "pos": Vector3(0.609093, 0.026717, -1.432606), "scale": Vector3(1.033871, 1.033900, 1.033871)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.097241, 0.016500, 0.126274, 0.987080), "pos": Vector3(-0.000001, 0.012512, 0.000000), "scale": Vector3(1.000010, 0.999982, 1.000010)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.224861, 0.023275, 0.148986, 0.962652), "pos": Vector3(0.000001, 0.016664, 0.000000), "scale": Vector3(0.999995, 1.000008, 0.999996)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.022744, 0.014688, 0.315968, 0.948383), "pos": Vector3(0.000000, 0.019080, -0.000001), "scale": Vector3(0.999991, 1.000014, 0.999995)},
	"DEF-lid.T.L": {"rot": Quaternion(0.380267, 0.909988, 0.148039, -0.073515), "pos": Vector3(0.734456, -0.085767, -1.409505), "scale": Vector3(1.033873, 1.033897, 1.033873)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.145652, 0.031514, -0.342097, 0.927773), "pos": Vector3(0.000000, 0.013585, -0.000001), "scale": Vector3(0.999999, 0.999998, 1.000005)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.158857, 0.029528, -0.159886, 0.973822), "pos": Vector3(0.000000, 0.021753, 0.000000), "scale": Vector3(0.999997, 1.000002, 0.999999)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.244099, -0.002717, -0.303550, 0.921013), "pos": Vector3(0.000000, 0.014574, 0.000001), "scale": Vector3(0.999989, 1.000020, 0.999993)},
	"DEF-lid.T.R": {"rot": Quaternion(0.794238, 0.429285, -0.160947, 0.398743), "pos": Vector3(0.611595, 0.078346, -1.456658), "scale": Vector3(1.033884, 1.033875, 1.033884)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.145649, -0.031513, 0.342084, 0.927778), "pos": Vector3(0.000000, 0.013585, -0.000001), "scale": Vector3(0.999998, 1.000007, 0.999997)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.158856, -0.029529, 0.159894, 0.973821), "pos": Vector3(0.000000, 0.021753, 0.000000), "scale": Vector3(1.000001, 0.999999, 0.999999)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.244100, 0.002720, 0.303543, 0.921015), "pos": Vector3(0.000000, 0.014573, 0.000000), "scale": Vector3(1.000001, 0.999998, 1.000000)},
	"DEF-lip.B.L": {"rot": Quaternion(0.723911, -0.398593, -0.500211, 0.258585), "pos": Vector3(-0.570316, 1.166009, 0.728592), "scale": Vector3(1.033876, 1.033890, 1.033876)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.087969, 0.029604, 0.163554, 0.982158), "pos": Vector3(-0.000001, 0.015502, 0.000000), "scale": Vector3(1.000008, 0.999984, 1.000009)},
	"DEF-lip.B.R": {"rot": Quaternion(-0.091891, -0.751831, 0.227567, 0.611980), "pos": Vector3(-0.570316, 1.166009, 0.728592), "scale": Vector3(1.033884, 1.033874, 1.033885)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.087967, -0.029604, -0.163546, 0.982160), "pos": Vector3(0.000001, 0.015502, 0.000001), "scale": Vector3(0.999997, 1.000007, 0.999996)},
	"DEF-lip.T.L": {"rot": Quaternion(0.601798, -0.362190, -0.598560, 0.385205), "pos": Vector3(-0.586415, 1.161564, 0.721089), "scale": Vector3(1.033883, 1.033878, 1.033882)},
	"DEF-lip.T.L.001": {"rot": Quaternion(-0.002949, -0.082348, 0.196980, 0.976939), "pos": Vector3(-0.000001, 0.016617, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.T.R": {"rot": Quaternion(-0.171715, -0.738403, 0.043477, 0.650680), "pos": Vector3(-0.586415, 1.161564, 0.721089), "scale": Vector3(1.033875, 1.033893, 1.033875)},
	"DEF-lip.T.R.001": {"rot": Quaternion(-0.002959, 0.082350, -0.196993, 0.976936), "pos": Vector3(0.000001, 0.016617, 0.000000), "scale": Vector3(1.000009, 0.999981, 1.000011)},
	"DEF-nose": {"rot": Quaternion(0.458974, 0.659407, -0.335022, 0.492224), "pos": Vector3(-0.664591, -1.366625, 0.091305), "scale": Vector3(1.033876, 1.033890, 1.033876)},
	"DEF-nose.001": {"rot": Quaternion(-0.148098, 0.000000, -0.000001, 0.988973), "pos": Vector3(0.000001, 0.021986, 0.000000), "scale": Vector3(1.000008, 0.999987, 1.000006)},
	"DEF-nose.002": {"rot": Quaternion(0.730711, -0.610257, 0.283774, -0.114541), "pos": Vector3(0.619180, -0.064017, -1.311946), "scale": Vector3(1.033889, 1.033866, 1.033889)},
	"DEF-nose.003": {"rot": Quaternion(0.262787, 0.000000, 0.000000, 0.964854), "pos": Vector3(0.000001, 0.015604, 0.000000), "scale": Vector3(0.999988, 1.000017, 0.999994)},
	"DEF-nose.004": {"rot": Quaternion(0.523725, 0.605650, -0.424554, 0.422676), "pos": Vector3(-0.600446, -1.359283, 0.087108), "scale": Vector3(1.033883, 1.033877, 1.033883)},
	"DEF-nose.L": {"rot": Quaternion(-0.023361, -0.176837, 0.035903, 0.983308), "pos": Vector3(-0.000001, 0.045921, 0.000001), "scale": Vector3(0.999998, 1.000003, 0.999998)},
	"DEF-nose.L.001": {"rot": Quaternion(0.361171, 0.688689, 0.127661, 0.615602), "pos": Vector3(0.606856, -0.089604, -1.334420), "scale": Vector3(1.033881, 1.033880, 1.033882)},
	"DEF-nose.R": {"rot": Quaternion(-0.023361, 0.176837, -0.035902, 0.983308), "pos": Vector3(0.000000, 0.045920, 0.000000), "scale": Vector3(1.000002, 0.999996, 1.000002)},
	"DEF-nose.R.001": {"rot": Quaternion(0.589885, 0.579641, 0.501763, 0.253545), "pos": Vector3(0.603629, -0.056794, -1.343846), "scale": Vector3(1.033882, 1.033880, 1.033882)},
	"DEF-palm.01.L": {"rot": Quaternion(-0.000983, 0.001976, -0.001089, 0.999997), "pos": Vector3(0.000524, -0.000711, 0.000836), "scale": Vector3(1.000533, 0.983296, 1.015965)},
	"DEF-palm.01.R": {"rot": Quaternion(-0.002025, -0.001521, -0.002992, 0.999992), "pos": Vector3(-0.000979, -0.001084, -0.000062), "scale": Vector3(1.006310, 0.981619, 1.011962)},
	"DEF-palm.02.L": {"rot": Quaternion(-0.001852, 0.001606, -0.001083, 0.999996), "pos": Vector3(0.000587, -0.000322, 0.001378), "scale": Vector3(0.990707, 1.006162, 1.003126)},
	"DEF-palm.02.R": {"rot": Quaternion(-0.002480, -0.001286, -0.003532, 0.999990), "pos": Vector3(-0.001069, -0.000123, 0.000532), "scale": Vector3(0.984683, 1.009805, 1.005482)},
	"DEF-palm.03.L": {"rot": Quaternion(-0.002650, 0.001277, -0.000766, 0.999995), "pos": Vector3(0.000666, 0.000197, 0.001579), "scale": Vector3(0.985834, 1.023435, 0.990373)},
	"DEF-palm.03.R": {"rot": Quaternion(-0.002529, -0.001175, -0.004147, 0.999988), "pos": Vector3(-0.000873, 0.000852, 0.000786), "scale": Vector3(0.974339, 1.031318, 0.993655)},
	"DEF-palm.04.L": {"rot": Quaternion(-0.002940, 0.000951, -0.001024, 0.999995), "pos": Vector3(0.000278, 0.000715, 0.001746), "scale": Vector3(0.977429, 1.035805, 0.985831)},
	"DEF-palm.04.R": {"rot": Quaternion(-0.003141, -0.000964, -0.004080, 0.999986), "pos": Vector3(-0.000270, 0.001741, 0.001079), "scale": Vector3(0.956056, 1.046782, 0.995241)},
	"DEF-pelvis.L": {"rot": Quaternion(0.606511, 0.486851, 0.485877, 0.398804), "pos": Vector3(0.126616, -0.251855, -0.882398), "scale": Vector3(1.033880, 1.033882, 1.033882)},
	"DEF-pelvis.R": {"rot": Quaternion(0.293205, 0.866127, 0.069363, 0.398803), "pos": Vector3(-0.379072, -0.358277, -0.765527), "scale": Vector3(1.033881, 1.033881, 1.033882)},
	"DEF-shin.L": {"rot": Quaternion(0.299626, -0.201397, 0.005057, 0.932544), "pos": Vector3(0.000001, 0.198955, 0.000000), "scale": Vector3(1.575200, 0.890000, 1.308478)},
	"DEF-shin.L.001": {"rot": Quaternion(-0.116572, 0.395470, -0.028877, 0.910594), "pos": Vector3(0.002981, 0.258586, 0.032122), "scale": Vector3(1.220520, 0.968996, 1.209419)},
	"DEF-shin.R": {"rot": Quaternion(0.326719, 0.177120, -0.003996, 0.928368), "pos": Vector3(0.000001, 0.198956, 0.000000), "scale": Vector3(1.564551, 0.890000, 1.261838)},
	"DEF-shin.R.001": {"rot": Quaternion(-0.102783, -0.171046, 0.002784, 0.979883), "pos": Vector3(-0.002671, 0.259432, 0.032917), "scale": Vector3(1.151044, 0.972475, 1.240171)},
	"DEF-shoulder.L": {"rot": Quaternion(0.427592, -0.346610, 0.547193, 0.630560), "pos": Vector3(-0.067056, -0.453369, -1.318313), "scale": Vector3(1.034098, 1.033571, 1.033981)},
	"DEF-shoulder.R": {"rot": Quaternion(-0.427592, 0.346610, 0.547193, 0.630560), "pos": Vector3(0.023520, 0.412272, -1.325264), "scale": Vector3(1.034098, 1.033571, 1.033980)},
	"DEF-spine": {"rot": Quaternion(0.130992, 0.186689, 0.724153, 0.650839), "pos": Vector3(-0.009373, 0.055755, 0.292280), "scale": Vector3(1.033882, 1.033881, 1.033881)},
	"DEF-spine.001": {"rot": Quaternion(-0.142777, -0.010795, -0.047982, 0.988532), "pos": Vector3(0.000001, 0.161688, 0.000000), "scale": Vector3(0.876277, 1.302314, 0.876278)},
	"DEF-spine.002": {"rot": Quaternion(-0.197727, -0.035825, 0.018330, 0.979431), "pos": Vector3(-0.000001, 0.146198, 0.000001), "scale": Vector3(1.167440, 0.791577, 1.123935)},
	"DEF-spine.003": {"rot": Quaternion(0.183633, -0.046583, -0.052137, 0.980505), "pos": Vector3(-0.001546, 0.132111, -0.012693), "scale": Vector3(0.983702, 0.941549, 1.077179)},
	"DEF-spine.004": {"rot": Quaternion(-0.092451, -0.009564, 0.154855, 0.983555), "pos": Vector3(-0.003279, 0.109008, -0.012228), "scale": Vector3(0.893211, 1.288209, 0.863217)},
	"DEF-spine.005": {"rot": Quaternion(-0.045255, -0.060671, 0.007006, 0.997107), "pos": Vector3(-0.002562, 0.082995, -0.014258), "scale": Vector3(0.993533, 1.023082, 0.994139)},
	"DEF-spine.006": {"rot": Quaternion(0.093363, -0.009110, -0.102779, 0.990271), "pos": Vector3(-0.003413, 0.089282, -0.012077), "scale": Vector3(1.100742, 0.782257, 1.130049)},
	"DEF-teeth.B": {"rot": Quaternion(-0.390449, -0.578775, 0.460519, 0.548171), "pos": Vector3(-0.568598, 0.072783, -1.310062), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-teeth.T": {"rot": Quaternion(-0.390449, -0.578775, 0.460519, 0.548171), "pos": Vector3(-0.593681, 0.073854, -1.328922), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-temple.L": {"rot": Quaternion(0.621243, 0.506320, -0.450448, 0.393439), "pos": Vector3(-0.720831, -1.432082, -0.045229), "scale": Vector3(1.033881, 1.033880, 1.033881)},
	"DEF-temple.R": {"rot": Quaternion(0.511954, 0.595196, -0.528341, 0.323266), "pos": Vector3(-0.698642, -1.497031, 0.180319), "scale": Vector3(1.033881, 1.033880, 1.033881)},
	"DEF-thigh.L": {"rot": Quaternion(0.982172, 0.022702, -0.002217, 0.186598), "pos": Vector3(0.079649, 0.075818, 0.019652), "scale": Vector3(0.821051, 1.069000, 0.821051)},
	"DEF-thigh.L.001": {"rot": Quaternion(0.000000, -0.225984, 0.000000, 0.974131), "pos": Vector3(-0.000001, 0.198956, 0.000001), "scale": Vector3(0.999999, 1.000000, 0.999999)},
	"DEF-thigh.R": {"rot": Quaternion(0.953195, -0.204714, 0.114516, 0.190784), "pos": Vector3(-0.079649, 0.075817, 0.019653), "scale": Vector3(0.828922, 1.069000, 0.828923)},
	"DEF-thigh.R.001": {"rot": Quaternion(0.000001, 0.203462, 0.000000, 0.979083), "pos": Vector3(0.000000, 0.198956, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.01.L": {"rot": Quaternion(-0.064106, 0.710029, 0.169415, 0.680476), "pos": Vector3(0.001979, -0.000951, 0.014020), "scale": Vector3(1.004672, 0.983395, 1.011777)},
	"DEF-thumb.01.R": {"rot": Quaternion(-0.067352, -0.709752, -0.171245, 0.679993), "pos": Vector3(-0.002517, -0.001685, 0.013124), "scale": Vector3(1.010141, 0.953805, 1.034492)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.195481, 0.007397, -0.029266, 0.980243), "pos": Vector3(-0.003445, 0.081320, 0.001550), "scale": Vector3(1.007416, 1.007405, 0.985015)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.193811, -0.006918, 0.029310, 0.980576), "pos": Vector3(0.001068, 0.081335, 0.003097), "scale": Vector3(1.004035, 1.025351, 0.969855)},
	"DEF-thumb.03.L": {"rot": Quaternion(0.057749, -0.018681, -0.019246, 0.997971), "pos": Vector3(-0.001753, 0.029450, 0.000353), "scale": Vector3(1.002592, 0.998345, 0.999056)},
	"DEF-thumb.03.R": {"rot": Quaternion(0.058308, 0.018345, 0.019054, 0.997948), "pos": Vector3(0.000937, 0.029480, 0.000835), "scale": Vector3(0.999789, 1.003741, 0.996468)},
	"DEF-toe.L": {"rot": Quaternion(-0.103167, 0.989944, -0.095356, 0.016580), "pos": Vector3(-0.063555, 0.091295, 0.051588), "scale": Vector3(0.950332, 0.880951, 1.260855)},
	"DEF-toe.R": {"rot": Quaternion(0.067117, 0.994706, -0.077811, 0.000787), "pos": Vector3(0.047089, 0.089645, 0.057276), "scale": Vector3(0.971578, 0.799485, 1.244884)},
	"DEF-tongue": {"rot": Quaternion(0.360815, -0.707723, -0.214912, 0.568115), "pos": Vector3(-0.573464, 1.179706, 0.744067), "scale": Vector3(1.033880, 1.033882, 1.033881)},
	"DEF-tongue.001": {"rot": Quaternion(-0.185164, 0.000000, 0.000000, 0.982708), "pos": Vector3(0.000000, 0.019861, 0.000001), "scale": Vector3(1.000001, 0.999997, 1.000001)},
	"DEF-tongue.002": {"rot": Quaternion(-0.360017, 0.000000, 0.000000, 0.932946), "pos": Vector3(0.000000, 0.026375, 0.000000), "scale": Vector3(0.999996, 1.000007, 0.999997)},
	"DEF-upper_arm.L": {"rot": Quaternion(0.105482, 0.478574, -0.500398, 0.713752), "pos": Vector3(0.126353, 0.197311, 0.011565), "scale": Vector3(0.857042, 1.030600, 1.103709)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(0.001409, 0.192041, -0.000470, 0.981386), "pos": Vector3(0.002191, 0.131969, -0.009605), "scale": Vector3(0.988164, 0.999655, 1.012040)},
	"DEF-upper_arm.R": {"rot": Quaternion(0.048141, -0.507467, 0.402126, 0.760562), "pos": Vector3(-0.116145, 0.235494, -0.007231), "scale": Vector3(0.867640, 1.054774, 1.065911)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(0.000296, -0.147303, 0.000563, 0.989091), "pos": Vector3(-0.001818, 0.131948, -0.010472), "scale": Vector3(1.003327, 0.999965, 0.996699)},
	"breast.L.002": {"rot": Quaternion(0.141074, 0.035071, 0.122047, 0.981821), "pos": Vector3(0.000044, 0.050635, -0.000044), "scale": Vector3(1.000312, 0.998924, 1.000764)},
	"breast.L.004": {"rot": Quaternion(0.283423, 0.222429, 0.782003, 0.508594), "pos": Vector3(0.401774, 0.001570, -1.180420), "scale": Vector3(1.034747, 1.032771, 1.034131)},
	"breast.R.002": {"rot": Quaternion(0.141074, -0.035071, -0.122047, 0.981821), "pos": Vector3(0.000028, 0.050635, 0.000056), "scale": Vector3(0.999831, 1.001050, 0.999118)},
	"breast.R.004": {"rot": Quaternion(0.151661, 0.334085, 0.445636, 0.816575), "pos": Vector3(0.229920, 0.164879, -1.202530), "scale": Vector3(1.032570, 1.034989, 1.034089)},
	"butt.l": {"rot": Quaternion(-0.076564, -0.817303, -0.095585, 0.563043), "pos": Vector3(-0.003633, 0.866818, 0.297097), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"butt.r": {"rot": Quaternion(0.075382, -0.438367, -0.241547, 0.862442), "pos": Vector3(0.197029, 0.900062, 0.118308), "scale": Vector3(1.033881, 1.033881, 1.033881)},
}

## Peca (penis_hibana.glb): postura base do esqueleto da peca
## (15 ossos, locais no espaco do esqueleto, medidos no hibana_cum.blend, frame
## base 760). O no do modelo fica na identidade — a peca e posada
## como um personagem (captura a dobra da haste, que um transform
## rigido do no nao captura).
## DESVIO DELIBERADO (2026-12-10, Fidelidade V30, V-VAL-11): o "root" foi
## re-mirado (78,2 deg) para o eixo passar pela ancora vaginal — na fonte a peca
## aponta para o peito (eixo a 166 mm da ancora vaginal), e o .gd declara a peca
## na pelve (zona vaginal). A escala e a dobra da haste nao foram tocadas; so
## rotacao + posicao do root. A BASE_POSE dela nao foi tocada.
## DESVIO DELIBERADO (2026-12-10, Fidelidade V30, engajamento cum): o "root"
## foi re-mirado na malha (10,3 deg + 7,7 deg) para a linha central da haste
## passar pela ancora vaginal (o eixo osseo mirava a ancora mas a malha
## passava 39,7 mm acima dela), e peca + male recuados 120 mm ao longo do
## eixo (a ponta ultrapassava a ancora em 149 mm e irrompia pela pele das
## costas; agora 39,5 mm alem do plano, sem irrupcao). DEF-Bone.001 girado
## em malha fechada (erro 0,10 deg) para a glande apontar 40 mm dentro da
## abertura ao longo do canal. Base da peca mantida a ~20 mm da pelve dele.
## DESVIO DELIBERADO 2 (2026-12-10, Fidelidade V30, V-VAL-15 visual): a malha
## e pesada na cadeia DEF (ponta DEF-Bone.001 w=1,0; zero pesos Bone.* — parse
## de penis_hibana.glb), entao o comprimento visivel e o da DEF, nao o da Bone.
## Aqui as posicoes locais de DEF-Bone/DEF-Bone.002/DEF-Bone.001 sao escaladas
## por k=150,4/173,3=0,8679 (mesmo mecanismo do fix da amazon, 42da3f8):
## root->DEF-Bone.001 passa de 173,3 para 150,4 mm. Rotacoes e escalas
## intactas; Bone.* nao muda. O corpo do cum e congelado (BODY_FROZEN) —
## nao ha quique, e o engajamento e o mesmo em todas as fases; verificado
## no palco pela DEF e por dump de pele (ace_analyze).
## DESVIO DELIBERADO 3 (2026-12-10, Fidelidade V30, V-VAL-28 gancho): a mira
## de 9089c57 (glande 40 mm dentro da abertura ao longo do canal, erro
## 0,10 deg) foi invalidada pelo encurtamento DEF do ee11a4e (a origem de
## DEF-Bone.001 moveu-se e a glande ficou 21,2 deg fora da ancora; ponta
## 59,1 mm lateral da ancora, que esta a 6,6 mm da pele = gancho real).
## DEF-Bone.001 re-girado em malha fechada (v28_rot.gd, erro 0,29 deg)
## para a glande apontar PARA A ANCORA (Bone.001 -> ancora); so rotacao.
const PENIS_BASE_POSE := {
	"Bone": {"rot": Quaternion(-0.108930, 0.715299, 0.686880, -0.068393), "pos": Vector3(-0.013382, 0.019657, -0.040014), "scale": Vector3(1.320044, 1.125271, 1.248524)},
	"Bone.001": {"rot": Quaternion(0.123270, -0.029390, 0.062632, 0.989959), "pos": Vector3(0.006083, 0.133978, -0.005231), "scale": Vector3(1.148129, 1.312625, 1.148243)},
	"Bone.002": {"rot": Quaternion(0.105769, -0.045750, -0.018024, 0.993174), "pos": Vector3(0.007008, 0.126015, 0.011381), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-Bone": {"rot": Quaternion(-0.139826, 0.744819, 0.651413, -0.036816), "pos": Vector3(-0.011614, 0.017060, -0.034727), "scale": Vector3(1.363805, 1.056109, 1.288702)},
	"DEF-Bone.001": {"rot": Quaternion(-0.013643, -0.082570, 0.132303, 0.987670), "pos": Vector3(-0.003022, 0.120047, -0.002671), "scale": Vector3(1.133501, 1.343344, 1.143534)},
	"DEF-Bone.002": {"rot": Quaternion(0.049678, -0.040238, -0.017697, 0.997797), "pos": Vector3(-0.001041, 0.117347, -0.000261), "scale": Vector3(0.984752, 1.036597, 0.980828)},
	"ORG-Bone": {"rot": Quaternion(-0.139826, 0.744819, 0.651413, -0.036816), "pos": Vector3(-0.013382, 0.019657, -0.040014), "scale": Vector3(1.363805, 1.056109, 1.288702)},
	"ORG-Bone.001": {"rot": Quaternion(0.154865, -0.024071, 0.108966, 0.981613), "pos": Vector3(-0.003482, 0.138325, -0.003078), "scale": Vector3(1.133501, 1.343344, 1.143534)},
	"ORG-Bone.002": {"rot": Quaternion(0.049678, -0.040238, -0.017697, 0.997797), "pos": Vector3(-0.001199, 0.135214, -0.000301), "scale": Vector3(0.984752, 1.036597, 0.980828)},
	"balls.bone": {"rot": Quaternion(0.998003, 0.000414, -0.001969, -0.063127), "pos": Vector3(0.000080, 0.007671, -0.065414), "scale": Vector3(1.000000, 1.000707, 1.000011)},
	"root": {"rot": Quaternion(0.311309, 0.519938, -0.077656, 0.791657), "pos": Vector3(0.029802, 0.847665, -0.119676), "scale": Vector3(1.701687, 1.578801, 1.579110)},
	"tweak_Bone": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"tweak_Bone.001": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"tweak_Bone.002": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"tweak_Bone.003": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.138604, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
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


## O fluido (`cum.001`) existe de f779 a f839, num único evento crescente.
func is_ejaculating(frame: float) -> bool:
	return frame >= FLUID_EVENT_START_FRAME and frame <= FLUID_EVENT_END_FRAME


## O evento de fluido (V30-C10): um só, crescente, f779–839.
func fluid_event() -> Dictionary:
	return {"start": FLUID_EVENT_START_FRAME, "end": FLUID_EVENT_END_FRAME}


## Âncora do depósito no `.blend` (coords Godot): o ponto médio das
## cabeças de `DEF-thigh.L/R` no `hibana_cum.blend` (rig.002, f779 =
## f820, pose congelada) — o MESMO ponto anatómico que o palco ancora
## (`fluid_anchor_bones`). NÃO usar HIPS_POS: ele é o osso de controle
## `hips` do Rigify, 23 cm acima do ponto médio das coxas no `.blend`
## (e o valor novo de `c4b946f` não é o `hips` do rig.002 em f779) — com
## ele o depósito flutua ~18 cm à frente da barriga (verificado
## 2026-12-10: T implicado por pelve/coluna/coxas é (+0,247, −0,024)).
const FLUID_ANCHOR_BLEND := Vector3(0.0764, 0.3315, -0.0097)
func fluid_anchor_blend() -> Vector3:
	return FLUID_ANCHOR_BLEND


func fluid_anchor_bones() -> Array:
	return ["DEF-thigh.L", "DEF-thigh.R"]


## Quantidade total de fluido (0..1): rampa única e contínua de f779 a
## f839 — sem degraus, sem pausas entre ondas. O depósito cresce junto.
func fluid_amount(frame: float) -> float:
	return clampf((frame - float(FLUID_EVENT_START_FRAME)) / float(FLUID_EVENT_END_FRAME - FLUID_EVENT_START_FRAME), 0.0, 1.0)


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
	return "cum: reclinada/supina vaginal (f740-840), corpo parado, fluido em 1 evento f779-839, saco sem contracao"
