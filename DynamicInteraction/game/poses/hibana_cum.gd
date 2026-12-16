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
	"DEF-forearm.L": {"rot": Quaternion(0.862929, -0.218994, 0.1585024, 0.4269335), "pos": Vector3(8.326673e-17, 0.115659, -5.551115e-17), "scale": Vector3(1, 1, 1)},
	"DEF-forearm.L.001": {"rot": Quaternion(-0, -0.569007, -0, 0.822332), "pos": Vector3(0, 0.091738, 0), "scale": Vector3(1, 1, 1)},
	"DEF-forearm.R": {"rot": Quaternion(0.862886, 0.2189891, -0.1580878, 0.4271765), "pos": Vector3(1.387779e-16, 0.115697, -5.551115e-17), "scale": Vector3(1, 1, 1)},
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
	"DEF-shin.L": {"rot": Quaternion(0.5610564, 0.00701385, -0.01181918, 0.8276635), "pos": Vector3(8.326673e-17, 0.230021, -2.220446e-16), "scale": Vector3(1, 1, 1)},
	"DEF-shin.L.001": {"rot": Quaternion(0, -0.000928, -0, 1), "pos": Vector3(-0, 0.238056, -0), "scale": Vector3(1, 1, 1)},
	"DEF-shin.R": {"rot": Quaternion(0.5610598, -0.007065424, 0.01164768, 0.8276632), "pos": Vector3(-5.551115e-17, 0.230021, 5.551115e-17), "scale": Vector3(1, 1, 1)},
	"DEF-shin.R.001": {"rot": Quaternion(-0, 0.000804, 0, 1), "pos": Vector3(0, 0.238056, 0), "scale": Vector3(1, 1, 1)},
	"DEF-shoulder.L": {"rot": Quaternion(-0, 0, -0, 1), "pos": Vector3(-0, -0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-shoulder.R": {"rot": Quaternion(-0, -0, 0, 1), "pos": Vector3(0, -0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-spine": {"rot": Quaternion(0.2496887, 0, 0, 0.9683262), "pos": Vector3(0, 0.00556304, 0.258798), "scale": Vector3(1, 1, 1)},
	"DEF-spine.001": {"rot": Quaternion(-0.259937, -2.1e-05, -9.3e-05, 0.965626), "pos": Vector3(-0, 0.14837, -0), "scale": Vector3(1, 1, 1)},
	"DEF-spine.002": {"rot": Quaternion(-0.159818, -8e-05, -0.000271, 0.987146), "pos": Vector3(0, 0.140022, 0), "scale": Vector3(1, 1, 1)},
	"DEF-spine.003": {"rot": Quaternion(-0.091555, -5.6e-05, 8.5e-05, 0.9958), "pos": Vector3(-0, 0.115109, -0), "scale": Vector3(1, 1, 1)},
	"DEF-spine.004": {"rot": Quaternion(0.238218, -3.8e-05, 0.000709, 0.971211), "pos": Vector3(-0, 0.106381, -0), "scale": Vector3(1, 1, 1)},
	"DEF-spine.005": {"rot": Quaternion(0.125751, 8.1e-05, -0.000439, 0.992062), "pos": Vector3(0, 0.067645, -0), "scale": Vector3(1, 1, 1)},
	"DEF-spine.006": {"rot": Quaternion(0.1616463, 4.782286e-06, 4.810549e-05, 0.9868488), "pos": Vector3(6.776264e-21, 0.0675, 0), "scale": Vector3(1, 1, 1)},
	"DEF-teeth.B": {"rot": Quaternion(0, -0, -0, 1), "pos": Vector3(-0, -0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-teeth.T": {"rot": Quaternion(0, 0, -0, 1), "pos": Vector3(-0, 0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-temple.L": {"rot": Quaternion(-0.993983, 0.093444, -0.008642, 0.056495), "pos": Vector3(0.1495, 0.082951, 0.074725), "scale": Vector3(1, 1, 1)},
	"DEF-temple.R": {"rot": Quaternion(-0.993983, -0.093444, 0.008642, 0.056495), "pos": Vector3(-0.1495, 0.082951, 0.074725), "scale": Vector3(1, 1, 1)},
	"DEF-thigh.L": {"rot": Quaternion(0.5945756, 0.1757436, 0.01051862, 0.7845275), "pos": Vector3(0.096384, 0.067777, 0.01991), "scale": Vector3(1, 1, 1)},
	"DEF-thigh.L.001": {"rot": Quaternion(-0, 8.5e-05, 0, 1), "pos": Vector3(0, 0.230021, -0), "scale": Vector3(1, 1, 1)},
	"DEF-thigh.R": {"rot": Quaternion(0.5945739, -0.1757478, -0.0105102, 0.784528), "pos": Vector3(-0.096384, 0.067777, 0.01991), "scale": Vector3(1, 1, 1)},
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
	"DEF-upper_arm.L": {"rot": Quaternion(-0.4648257, 0.3699752, 0.311343, 0.7417014), "pos": Vector3(-0.000862, 0.115608, -0.031376), "scale": Vector3(1, 1, 1)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(0, 0.001342, 1e-06, 0.999999), "pos": Vector3(0, 0.11566, 0), "scale": Vector3(1, 1, 1)},
	"DEF-upper_arm.R": {"rot": Quaternion(-0.4646981, -0.3699787, -0.3112252, 0.7418291), "pos": Vector3(0.000862, 0.115608, -0.031376), "scale": Vector3(1, 1, 1)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(-0, -0.001338, 1e-06, 0.999999), "pos": Vector3(-0, 0.115697, -0), "scale": Vector3(1, 1, 1)},
	"MCH-eye.L": {"rot": Quaternion(0.00229, -1e-06, 0.022724, 0.999739), "pos": Vector3(0, -0.036917, 0), "scale": Vector3(1, 1, 1)},
	"MCH-eye.R": {"rot": Quaternion(0.00229, 1e-06, -0.022724, 0.999739), "pos": Vector3(-0, -0.036917, 0), "scale": Vector3(1, 1, 1)},
	"MCH-jaw_master_bottom": {"rot": Quaternion(0.956095, -0, 0, 0.293056), "pos": Vector3(-0, 0.010986, 0.066326), "scale": Vector3(1, 1, 1)},
	"MCH-jaw_master_top": {"rot": Quaternion(0.956096, -0, 0, 0.293055), "pos": Vector3(-0, 0.010986, 0.066326), "scale": Vector3(1, 1, 1)},
	"MCH-spine": {"rot": Quaternion(-0.785633, 0, 0, 0.618692), "pos": Vector3(0, -0.105659, 0.003599), "scale": Vector3(1, 1, 1)},
	"MCH-spine.001": {"rot": Quaternion(-0, 0, 0, 1), "pos": Vector3(-0, -0.065223, 0.1262), "scale": Vector3(1, 1, 1)},
	"MCH-spine.002": {"rot": Quaternion(-0.5735764, 3.616801e-08, -4.961722e-07, 0.819152), "pos": Vector3(5.326651e-05, 0.2488628, 0.08576729), "scale": Vector3(1, 1, 1)},
	"MCH-spine.003": {"rot": Quaternion(-0.6415671, -1.478341e-07, -3.786242e-07, 0.7670669), "pos": Vector3(5.839985e-05, 0.1147786, 0.000981098), "scale": Vector3(1, 1, 1)},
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
	"ORG-spine.003": {"rot": Quaternion(1e-07, -2.316106e-23, -1.058791e-22, 1), "pos": Vector3(0, -5.551115e-17, 0), "scale": Vector3(1, 1, 1)},
	"ORG-spine.004": {"rot": Quaternion(0.2305522, -0.0001000038, 0.0004338957, 0.9730599), "pos": Vector3(6.029989e-05, 0.1063675, -0.001677597), "scale": Vector3(1, 1, 1)},
	"ORG-spine.005": {"rot": Quaternion(0.125751, 8.110836e-05, -0.0004390087, 0.9920617), "pos": Vector3(-2.928172e-13, 0.06764485, -8.907564e-08), "scale": Vector3(1, 1, 1)},
	"ORG-spine.006": {"rot": Quaternion(0.1616464, 4.694067e-06, 4.809636e-05, 0.9868487), "pos": Vector3(2.865567e-12, 0.06749997, 3.735452e-09), "scale": Vector3(1, 1, 1)},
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
	"spine_fk.002": {"rot": Quaternion(0.6415669, 1e-07, 1e-07, 0.7670671), "pos": Vector3(0, 0, -1.110223e-16), "scale": Vector3(1, 1, 1)},
	"spine_fk.003": {"rot": Quaternion(0.5792129, 1e-07, 1e-07, 0.8151763), "pos": Vector3(-1.355253e-20, 4.440892e-16, 1e-07), "scale": Vector3(1, 1, 1)},
	"thigh_tweak.L": {"rot": Quaternion(0, -0, -0, 1), "pos": Vector3(-0.006017, 0.002165, -0.00027), "scale": Vector3(1, 1, 1)},
	"thigh_tweak.R": {"rot": Quaternion(0, 0, 0, 1), "pos": Vector3(0.006017, 0.002165, -0.00027), "scale": Vector3(1, 1, 1)},
	"torso": {"rot": Quaternion(-0.258819, 0, 0, 0.9659258), "pos": Vector3(0, 0.01107661, -0.6899686), "scale": Vector3(1, 1, 1)},
	"tweak_spine": {"rot": Quaternion(0, -0, -0, 1), "pos": Vector3(-0, -0.14837, -0), "scale": Vector3(1, 1, 1)},
	"tweak_spine.003": {"rot": Quaternion(0, 5.790264e-24, -5.293956e-23, 1), "pos": Vector3(1.355253e-20, -1e-07, 0), "scale": Vector3(1, 1, 1)},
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
const MALE_BASE_POSE := {
	"root": {"rot": Quaternion(-0.486310, -0.486310, -0.513325, 0.513325), "pos": Vector3(0.007426, 0.036181, -0.076539), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"MCH-torso.parent": {"rot": Quaternion(-0.706849, 0.019102, -0.019102, 0.706849), "pos": Vector3(0.036553, 1.154392, -0.074440), "scale": Vector3(1, 1, 1)},
	"DEF-breast.L": {"rot": Quaternion(0.106037, 0.459922, 0.881510, -0.012956), "pos": Vector3(0.440860, -0.011412, -1.306856), "scale": Vector3(1.000001, 1.000001, 1.000001)},
	"DEF-breast.R": {"rot": Quaternion(0.116455, 0.457694, 0.881332, -0.014419), "pos": Vector3(0.266820, 0.146545, -1.329004), "scale": Vector3(1.000001, 1.000001, 1.000001)},
	"DEF-brow.B.L": {"rot": Quaternion(-0.320170, 0.855323, 0.374130, -0.161060), "pos": Vector3(-0.661155, -1.382653, -0.010332), "scale": Vector3(0.999999, 0.999999, 0.999999)},
	"DEF-brow.B.L.001": {"rot": Quaternion(-0.251226, 0.004434, 0.019270, 0.967726), "pos": Vector3(0.000000, 0.026927, -0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.L.002": {"rot": Quaternion(-0.304008, 0.009493, 0.060802, 0.950680), "pos": Vector3(-0.000000, 0.025907, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.L.003": {"rot": Quaternion(-0.206724, 0.003956, 0.071053, 0.975808), "pos": Vector3(0.000000, 0.015337, -0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.L.004": {"rot": Quaternion(-0.093450, -0.177007, -0.675677, 0.709504), "pos": Vector3(-0.655798, -1.372293, 0.060975), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R": {"rot": Quaternion(-0.092160, -0.161787, 0.297145, 0.936502), "pos": Vector3(-0.643450, -1.434477, 0.169639), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R.001": {"rot": Quaternion(-0.251227, -0.004435, -0.019272, 0.967726), "pos": Vector3(0.000000, 0.026928, -0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R.002": {"rot": Quaternion(-0.304003, -0.009492, -0.060795, 0.950682), "pos": Vector3(0.000000, 0.025906, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R.003": {"rot": Quaternion(-0.206731, -0.003958, -0.071063, 0.975806), "pos": Vector3(0.000001, 0.015337, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R.004": {"rot": Quaternion(0.606443, 0.636369, 0.221271, -0.422257), "pos": Vector3(-0.650492, -1.387825, 0.114916), "scale": Vector3(0.999999, 0.999999, 0.999999)},
	"DEF-brow.T.L": {"rot": Quaternion(-0.178295, 0.165044, 0.675187, 0.696487), "pos": Vector3(-0.633260, -1.395250, -0.019489), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.382832, 0.595393, 0.272019, 0.651884), "pos": Vector3(-0.690313, -1.393842, -0.020945), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.230460, 0.001449, 0.250760, 0.940216), "pos": Vector3(-0.000000, 0.068700, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.L.003": {"rot": Quaternion(0.787498, 0.573443, 0.121787, 0.190205), "pos": Vector3(-0.667253, -1.356494, 0.068662), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.R": {"rot": Quaternion(-0.583693, 0.632734, 0.425993, 0.278351), "pos": Vector3(-0.615053, -1.448543, 0.165581), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.R.001": {"rot": Quaternion(-0.132243, 0.785151, -0.161061, 0.583189), "pos": Vector3(-0.670760, -1.451075, 0.177806), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.230460, -0.001449, -0.250761, 0.940215), "pos": Vector3(0.000000, 0.068701, -0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.R.003": {"rot": Quaternion(-0.032652, 0.452884, -0.689526, 0.564255), "pos": Vector3(-0.662308, -1.370967, 0.118922), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.B.L": {"rot": Quaternion(-0.577447, -0.290401, 0.580796, 0.494871), "pos": Vector3(-0.551091, -1.371472, 0.051032), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.666127, 0.000000, 0.080984, 0.741428), "pos": Vector3(0.000000, 0.085694, -0.000000), "scale": Vector3(1.000001, 1.000001, 1.000001)},
	"DEF-cheek.B.R": {"rot": Quaternion(-0.581294, 0.287024, 0.743430, -0.164395), "pos": Vector3(-0.545806, -1.386940, 0.104750), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.666128, 0.000000, -0.080985, 0.741428), "pos": Vector3(0.000001, 0.085694, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.T.L": {"rot": Quaternion(0.376736, 0.200488, -0.372931, 0.823891), "pos": Vector3(-0.633260, -1.395250, -0.019489), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.371601, 0.000001, 0.522111, 0.767667), "pos": Vector3(0.000002, 0.058251, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.T.R": {"rot": Quaternion(0.376553, 0.910861, -0.168544, 0.011524), "pos": Vector3(-0.615053, -1.448543, 0.165581), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.371600, -0.000001, -0.522111, 0.767668), "pos": Vector3(0.000000, 0.058251, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-chin": {"rot": Quaternion(0.663671, -0.473010, 0.568613, -0.111725), "pos": Vector3(-0.489836, 1.184969, 0.759904), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-chin.001": {"rot": Quaternion(-0.505831, -0.000000, 0.000000, 0.862633), "pos": Vector3(-0.000001, 0.018715, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-chin.L": {"rot": Quaternion(-0.526525, -0.000000, 0.288906, 0.799566), "pos": Vector3(-0.000000, 0.069996, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-chin.R": {"rot": Quaternion(-0.526525, 0.000001, -0.288905, 0.799566), "pos": Vector3(-0.000000, 0.069995, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L": {"rot": Quaternion(-0.334691, 0.423207, 0.639051, 0.548170), "pos": Vector3(-0.492436, -1.533825, 0.071527), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L.001": {"rot": Quaternion(-0.591837, 0.069048, 0.654303, 0.465671), "pos": Vector3(-0.529033, -1.535344, 0.077997), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L.002": {"rot": Quaternion(0.737228, 0.559872, -0.361583, -0.110884), "pos": Vector3(-0.545539, -1.548641, 0.066990), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L.003": {"rot": Quaternion(-0.517759, 0.000000, -0.192016, 0.833700), "pos": Vector3(0.000000, 0.033811, -0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L.004": {"rot": Quaternion(0.226876, 0.810518, 0.310677, 0.441665), "pos": Vector3(-0.494578, -1.549980, 0.055370), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R": {"rot": Quaternion(-0.422579, 0.534914, 0.484565, 0.548171), "pos": Vector3(-0.712501, -1.411629, 0.031800), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R.001": {"rot": Quaternion(-0.511684, 0.357584, 0.742287, 0.243564), "pos": Vector3(-0.749078, -1.405186, 0.033850), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R.002": {"rot": Quaternion(-0.411470, -0.104748, 0.818099, -0.387859), "pos": Vector3(-0.766453, -1.420127, 0.040576), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R.003": {"rot": Quaternion(-0.517760, -0.000000, 0.192017, 0.833699), "pos": Vector3(0.000001, 0.033813, -0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R.004": {"rot": Quaternion(-0.070516, 0.585223, -0.145806, 0.794533), "pos": Vector3(-0.715923, -1.433373, 0.038288), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye.L": {"rot": Quaternion(0.394192, 0.563430, 0.476097, 0.548170), "pos": Vector3(0.697365, -0.032738, -1.459895), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye.R": {"rot": Quaternion(0.386691, 0.568547, 0.476167, 0.548170), "pos": Vector3(0.580564, 0.078512, -1.486323), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_iris.L": {"rot": Quaternion(-0.000001, 0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000001, 0.043890, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_iris.R": {"rot": Quaternion(-0.000001, 0.000000, -0.000000, 1.000000), "pos": Vector3(0.000001, 0.043890, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_master.L": {"rot": Quaternion(0.390449, 0.578775, 0.460519, 0.548170), "pos": Vector3(0.697695, -0.067971, -1.458522), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_master.R": {"rot": Quaternion(0.390449, 0.578775, 0.460519, 0.548171), "pos": Vector3(0.580933, 0.034142, -1.487860), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.075695, -0.007885, 0.146894, 0.986220), "pos": Vector3(0.002209, 0.065691, -0.005089), "scale": Vector3(0.999977, 0.999977, 0.999977)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.112639, 0.001918, -0.151569, 0.982006), "pos": Vector3(0.000557, 0.064857, -0.000348), "scale": Vector3(1.000037, 1.000037, 1.000037)},
	"DEF-f_index.02.L": {"rot": Quaternion(0.048587, 0.036132, 0.200242, 0.977874), "pos": Vector3(0.000017, 0.048253, 0.000041), "scale": Vector3(0.999818, 0.999818, 0.999818)},
	"DEF-f_index.02.R": {"rot": Quaternion(-0.112175, -0.018017, -0.202556, 0.972658), "pos": Vector3(-0.000024, 0.048234, 0.000009), "scale": Vector3(0.999938, 0.999938, 0.999938)},
	"DEF-f_index.03.L": {"rot": Quaternion(0.169225, 0.076895, 0.162800, 0.968992), "pos": Vector3(0.000018, 0.026685, 0.000048), "scale": Vector3(0.999039, 0.999039, 0.999039)},
	"DEF-f_index.03.R": {"rot": Quaternion(0.007317, -0.006418, -0.178061, 0.983971), "pos": Vector3(0.000004, 0.026668, -0.000012), "scale": Vector3(0.996353, 0.996353, 0.996353)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.023594, -0.059511, 0.293030, 0.953958), "pos": Vector3(0.002042, 0.069979, -0.005285), "scale": Vector3(0.999958, 0.999958, 0.999958)},
	"DEF-f_middle.01.R": {"rot": Quaternion(0.057532, 0.048757, -0.298996, 0.951270), "pos": Vector3(0.000611, 0.069350, -0.000434), "scale": Vector3(0.999985, 0.999985, 0.999985)},
	"DEF-f_middle.02.L": {"rot": Quaternion(0.091389, 0.057454, 0.190221, 0.975789), "pos": Vector3(-0.000001, 0.057467, 0.000050), "scale": Vector3(0.999737, 0.999737, 0.999737)},
	"DEF-f_middle.02.R": {"rot": Quaternion(-0.069753, -0.040623, -0.196758, 0.977124), "pos": Vector3(0.000026, 0.057443, 0.000010), "scale": Vector3(0.999931, 0.999931, 0.999931)},
	"DEF-f_middle.03.L": {"rot": Quaternion(0.181687, 0.042100, 0.164713, 0.968549), "pos": Vector3(0.000025, 0.024087, 0.000049), "scale": Vector3(0.999219, 0.999219, 0.999219)},
	"DEF-f_middle.03.R": {"rot": Quaternion(0.019546, 0.028147, -0.174053, 0.984140), "pos": Vector3(-0.000013, 0.024073, -0.000005), "scale": Vector3(0.999982, 0.999982, 0.999982)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(-0.017386, -0.023266, 0.477252, 0.878286), "pos": Vector3(0.001775, 0.068278, -0.005500), "scale": Vector3(0.999824, 0.999824, 0.999824)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(0.012570, 0.008125, -0.482774, 0.875617), "pos": Vector3(0.000663, 0.067990, -0.000533), "scale": Vector3(0.999889, 0.999889, 0.999889)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(0.103336, 0.007624, 0.260006, 0.960032), "pos": Vector3(0.000029, 0.042519, 0.000077), "scale": Vector3(0.999837, 0.999837, 0.999837)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(-0.055344, 0.019608, -0.255763, 0.964955), "pos": Vector3(-0.000052, 0.042501, 0.000020), "scale": Vector3(0.999837, 0.999837, 0.999837)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(0.202286, 0.036098, 0.172837, 0.963278), "pos": Vector3(-0.000003, 0.018854, 0.000022), "scale": Vector3(0.999482, 0.999482, 0.999482)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(0.041951, 0.035136, -0.181548, 0.981858), "pos": Vector3(0.000036, 0.018844, -0.000001), "scale": Vector3(0.999963, 0.999963, 0.999963)},
	"DEF-f_ring.01.L": {"rot": Quaternion(0.010736, 0.010139, 0.393731, 0.919107), "pos": Vector3(0.001322, 0.069666, -0.005580), "scale": Vector3(0.999948, 0.999948, 0.999948)},
	"DEF-f_ring.01.R": {"rot": Quaternion(0.042884, -0.023540, -0.397838, 0.916151), "pos": Vector3(0.000682, 0.069215, -0.000420), "scale": Vector3(0.999988, 0.999988, 0.999988)},
	"DEF-f_ring.02.L": {"rot": Quaternion(0.089313, 0.030056, 0.222218, 0.970432), "pos": Vector3(0.000009, 0.057771, 0.000061), "scale": Vector3(0.999836, 0.999836, 0.999836)},
	"DEF-f_ring.02.R": {"rot": Quaternion(-0.070823, -0.008500, -0.223401, 0.972113), "pos": Vector3(-0.000002, 0.057748, 0.000015), "scale": Vector3(0.999968, 0.999968, 0.999968)},
	"DEF-f_ring.03.L": {"rot": Quaternion(0.199480, 0.003879, 0.171650, 0.964743), "pos": Vector3(0.000013, 0.022781, 0.000037), "scale": Vector3(0.999298, 0.999298, 0.999298)},
	"DEF-f_ring.03.R": {"rot": Quaternion(0.038456, 0.066862, -0.174205, 0.981684), "pos": Vector3(0.000013, 0.022769, -0.000004), "scale": Vector3(0.999912, 0.999912, 0.999912)},
	"DEF-foot.L": {"rot": Quaternion(0.279526, 0.044068, -0.044339, 0.958101), "pos": Vector3(-0.010480, 0.161002, -0.085620), "scale": Vector3(1.054492, 1.054492, 1.054492)},
	"DEF-foot.R": {"rot": Quaternion(0.261988, -0.073545, 0.078655, 0.959045), "pos": Vector3(0.021456, 0.162815, -0.080242), "scale": Vector3(1.056734, 1.056734, 1.056734)},
	"DEF-forearm.L": {"rot": Quaternion(0.006168, 0.005925, -0.200017, 0.979755), "pos": Vector3(-0.049142, 0.093993, -0.078871), "scale": Vector3(0.999672, 0.999672, 0.999672)},
	"DEF-forearm.L.001": {"rot": Quaternion(-0.132214, -0.268844, 0.144978, 0.942987), "pos": Vector3(-0.000268, 0.126052, 0.000321), "scale": Vector3(1.076007, 1.076007, 1.076007)},
	"DEF-forearm.R": {"rot": Quaternion(-0.070270, 0.024960, 0.166052, 0.983293), "pos": Vector3(0.047437, 0.096318, -0.069551), "scale": Vector3(0.999932, 0.999932, 0.999932)},
	"DEF-forearm.R.001": {"rot": Quaternion(-0.153369, 0.283721, -0.098108, 0.941464), "pos": Vector3(0.000708, 0.125765, 0.000742), "scale": Vector3(1.031958, 1.031958, 1.031958)},
	"DEF-forehead.L": {"rot": Quaternion(0.698109, 0.701605, 0.068955, -0.125059), "pos": Vector3(-0.709861, -1.357167, 0.071989), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.664624, 0.746600, 0.024335, -0.016438), "pos": Vector3(-0.716134, -1.359252, 0.035121), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.681278, 0.668630, -0.254380, 0.155194), "pos": Vector3(-0.719840, -1.392122, -0.017106), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.R": {"rot": Quaternion(0.061612, 0.138713, -0.695833, 0.701982), "pos": Vector3(-0.704796, -1.371993, 0.123477), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.R.001": {"rot": Quaternion(0.119848, 0.237638, -0.638075, 0.722513), "pos": Vector3(-0.704427, -1.393522, 0.154126), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.R.002": {"rot": Quaternion(0.363443, 0.399086, -0.632956, 0.554983), "pos": Vector3(-0.700366, -1.449123, 0.180841), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-hand.L": {"rot": Quaternion(-0.418040, -0.251942, -0.009953, 0.872736), "pos": Vector3(0.040296, 0.108080, 0.020459), "scale": Vector3(1.057253, 1.057253, 1.057253)},
	"DEF-hand.R": {"rot": Quaternion(-0.345831, 0.181195, -0.094808, 0.915741), "pos": Vector3(-0.032919, 0.113609, 0.029367), "scale": Vector3(1.025469, 1.025469, 1.025469)},
	"DEF-jaw": {"rot": Quaternion(0.583367, -0.245693, 0.697635, -0.335594), "pos": Vector3(-0.499057, 1.218182, 0.797196), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw.L": {"rot": Quaternion(-0.256441, -0.238883, -0.576458, 0.738153), "pos": Vector3(-0.623387, 1.162865, 0.874487), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw.L.001": {"rot": Quaternion(-0.298708, 0.000000, 0.157656, 0.941232), "pos": Vector3(0.000001, 0.055256, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw.R": {"rot": Quaternion(-0.169681, -0.307992, -0.777930, 0.520744), "pos": Vector3(-0.603881, 1.319320, 0.739970), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw.R.001": {"rot": Quaternion(-0.298708, -0.000000, -0.157656, 0.941232), "pos": Vector3(-0.000000, 0.055256, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw_master": {"rot": Quaternion(-0.390449, -0.067380, -0.736558, 0.548171), "pos": Vector3(-0.613634, 1.241092, 0.807228), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.L": {"rot": Quaternion(0.942603, -0.161893, 0.224638, 0.186624), "pos": Vector3(0.684873, -0.032101, -1.417907), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.097239, -0.016500, -0.126274, 0.987080), "pos": Vector3(0.000000, 0.012513, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.224859, -0.023279, -0.148969, 0.962655), "pos": Vector3(-0.000000, 0.016663, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.022742, -0.014687, -0.315979, 0.948380), "pos": Vector3(-0.000001, 0.019080, -0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.R": {"rot": Quaternion(-0.305380, 0.937999, -0.059422, 0.152874), "pos": Vector3(0.572697, 0.023388, -1.433850), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.097240, 0.016502, 0.126262, 0.987082), "pos": Vector3(0.000000, 0.012512, -0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.224859, 0.023275, 0.148984, 0.962653), "pos": Vector3(0.000000, 0.016664, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.022744, 0.014687, 0.315981, 0.948379), "pos": Vector3(0.000000, 0.019080, -0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.L": {"rot": Quaternion(0.380264, 0.909989, 0.148039, -0.073515), "pos": Vector3(0.697449, -0.085409, -1.411506), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.145650, 0.031514, -0.342093, 0.927774), "pos": Vector3(0.000001, 0.013585, -0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.158857, 0.029530, -0.159896, 0.973820), "pos": Vector3(-0.000001, 0.021752, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.244100, -0.002720, -0.303541, 0.921016), "pos": Vector3(-0.000000, 0.014575, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.R": {"rot": Quaternion(0.794234, 0.429294, -0.160953, 0.398739), "pos": Vector3(0.575117, 0.073326, -1.457113), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.145648, -0.031516, 0.342102, 0.927771), "pos": Vector3(0.000000, 0.013584, -0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.158856, -0.029526, 0.159877, 0.973824), "pos": Vector3(0.000000, 0.021753, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.244101, 0.002718, 0.303553, 0.921012), "pos": Vector3(0.000001, 0.014574, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.B.L": {"rot": Quaternion(0.723904, -0.398598, -0.500210, 0.258596), "pos": Vector3(-0.536939, 1.166622, 0.731733), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.087981, 0.029608, 0.163532, 0.982161), "pos": Vector3(0.000000, 0.015502, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.B.R": {"rot": Quaternion(-0.091890, -0.751833, 0.227557, 0.611981), "pos": Vector3(-0.536939, 1.166622, 0.731733), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.087981, -0.029607, -0.163536, 0.982160), "pos": Vector3(0.000001, 0.015501, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.T.L": {"rot": Quaternion(0.601798, -0.362184, -0.598564, 0.385206), "pos": Vector3(-0.552511, 1.162323, 0.724477), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.T.L.001": {"rot": Quaternion(-0.002939, -0.082346, 0.196988, 0.976937), "pos": Vector3(-0.000001, 0.016616, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.T.R": {"rot": Quaternion(-0.171732, -0.738403, 0.043464, 0.650676), "pos": Vector3(-0.552511, 1.162323, 0.724477), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.T.R.001": {"rot": Quaternion(-0.002921, 0.082342, -0.196998, 0.976936), "pos": Vector3(0.000001, 0.016617, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose": {"rot": Quaternion(0.458974, 0.659408, -0.335022, 0.492224), "pos": Vector3(-0.628125, -1.368822, 0.088719), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.001": {"rot": Quaternion(-0.148096, 0.000000, -0.000000, 0.988973), "pos": Vector3(-0.000000, 0.021987, -0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.002": {"rot": Quaternion(0.730711, -0.610257, 0.283775, -0.114541), "pos": Vector3(0.584202, -0.066702, -1.315007), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.003": {"rot": Quaternion(0.262786, 0.000000, 0.000000, 0.964854), "pos": Vector3(-0.000000, 0.015604, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.004": {"rot": Quaternion(0.523722, 0.605652, -0.424553, 0.422676), "pos": Vector3(-0.566082, -1.361720, 0.084661), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.L": {"rot": Quaternion(-0.023361, -0.176837, 0.035903, 0.983308), "pos": Vector3(-0.000001, 0.045921, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.L.001": {"rot": Quaternion(0.361170, 0.688689, 0.127660, 0.615603), "pos": Vector3(0.572282, -0.091450, -1.336744), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.R": {"rot": Quaternion(-0.023362, 0.176837, -0.035903, 0.983308), "pos": Vector3(0.000000, 0.045919, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.R.001": {"rot": Quaternion(0.589885, 0.579642, 0.501763, 0.253544), "pos": Vector3(0.569161, -0.059715, -1.345861), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.01.L": {"rot": Quaternion(-0.000551, 0.001834, -0.001183, 0.999997), "pos": Vector3(0.000074, -0.000063, -0.000020), "scale": Vector3(0.999843, 0.999843, 0.999843)},
	"DEF-palm.01.R": {"rot": Quaternion(-0.001876, -0.001456, -0.002667, 0.999994), "pos": Vector3(0.000124, -0.000159, -0.000066), "scale": Vector3(0.999876, 0.999876, 0.999876)},
	"DEF-palm.02.L": {"rot": Quaternion(-0.001898, 0.001534, -0.000982, 0.999997), "pos": Vector3(0.000046, -0.000100, -0.000064), "scale": Vector3(0.999976, 0.999976, 0.999976)},
	"DEF-palm.02.R": {"rot": Quaternion(-0.002510, -0.001102, -0.003890, 0.999989), "pos": Vector3(0.000169, -0.000133, -0.000095), "scale": Vector3(0.999929, 0.999929, 0.999929)},
	"DEF-palm.03.L": {"rot": Quaternion(-0.003131, 0.001264, -0.000478, 0.999994), "pos": Vector3(0.000016, -0.000133, -0.000099), "scale": Vector3(0.999742, 0.999742, 0.999742)},
	"DEF-palm.03.R": {"rot": Quaternion(-0.002769, -0.001029, -0.004940, 0.999983), "pos": Vector3(0.000217, -0.000099, -0.000104), "scale": Vector3(0.999492, 0.999492, 0.999492)},
	"DEF-palm.04.L": {"rot": Quaternion(-0.003681, 0.000945, -0.000734, 0.999993), "pos": Vector3(0.000011, -0.000167, -0.000127), "scale": Vector3(0.999360, 0.999360, 0.999360)},
	"DEF-palm.04.R": {"rot": Quaternion(-0.003539, -0.000757, -0.005105, 0.999980), "pos": Vector3(0.000246, -0.000061, -0.000161), "scale": Vector3(0.998671, 0.998671, 0.998671)},
	"DEF-pelvis.L": {"rot": Quaternion(0.606511, 0.486851, 0.485877, 0.398804), "pos": Vector3(0.192908, -0.222805, -0.639883), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-pelvis.R": {"rot": Quaternion(0.293205, 0.866127, 0.069363, 0.398803), "pos": Vector3(-0.206408, -0.228495, -0.633633), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shin.L": {"rot": Quaternion(-0.424304, -0.004374, 0.008491, 0.905470), "pos": Vector3(0.004624, 0.155350, 0.186368), "scale": Vector3(1.233240, 1.233240, 1.233240)},
	"DEF-shin.L.001": {"rot": Quaternion(0.279526, 0.044068, -0.044339, 0.958101), "pos": Vector3(0.002255, 0.191847, 0.015645), "scale": Vector3(1.053881, 1.053881, 1.053881)},
	"DEF-shin.R": {"rot": Quaternion(-0.400202, 0.003237, -0.006410, 0.916399), "pos": Vector3(-0.003452, 0.163952, 0.176779), "scale": Vector3(1.215659, 1.215659, 1.215659)},
	"DEF-shin.R.001": {"rot": Quaternion(0.261988, -0.073545, 0.078655, 0.959045), "pos": Vector3(-0.001972, 0.192424, 0.016363), "scale": Vector3(1.056631, 1.056631, 1.056631)},
	"DEF-shoulder.L": {"rot": Quaternion(0.136771, -0.251184, 0.437628, 0.852456), "pos": Vector3(-0.065437, -0.424525, -1.316472), "scale": Vector3(1.000001, 1.000001, 1.000001)},
	"DEF-shoulder.R": {"rot": Quaternion(-0.334082, 0.101974, 0.780943, 0.517802), "pos": Vector3(0.023329, 0.383375, -1.323195), "scale": Vector3(1.000001, 1.000001, 1.000001)},
	"DEF-spine": {"rot": Quaternion(0.130992, 0.186689, 0.724153, 0.650839), "pos": Vector3(0.007964, -0.011320, 0.223678), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine.001": {"rot": Quaternion(0.018469, -0.016221, -0.036185, 0.999043), "pos": Vector3(0.000000, 0.161687, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine.002": {"rot": Quaternion(-0.049192, -0.039807, 0.022731, 0.997737), "pos": Vector3(0.000000, 0.190397, 0.000000), "scale": Vector3(1.012720, 1.012720, 1.012720)},
	"DEF-spine.003": {"rot": Quaternion(0.303512, -0.046055, -0.060031, 0.949819), "pos": Vector3(0.000798, 0.125547, 0.005493), "scale": Vector3(0.999228, 0.999228, 0.999228)},
	"DEF-spine.004": {"rot": Quaternion(0.005475, -0.017581, 0.141161, 0.989815), "pos": Vector3(0.000144, 0.108645, 0.001876), "scale": Vector3(0.997747, 0.997747, 0.997747)},
	"DEF-spine.005": {"rot": Quaternion(-0.044280, -0.060672, 0.006777, 0.997152), "pos": Vector3(-0.000517, 0.099907, -0.002989), "scale": Vector3(1.003491, 1.003491, 1.003491)},
	"DEF-spine.006": {"rot": Quaternion(0.086303, -0.008145, -0.104762, 0.990712), "pos": Vector3(0.000468, 0.107403, 0.001589), "scale": Vector3(0.990932, 0.990932, 0.990932)},
	"DEF-teeth.B": {"rot": Quaternion(-0.390449, -0.578775, 0.460519, 0.548171), "pos": Vector3(-0.535277, 0.074983, -1.312006), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-teeth.T": {"rot": Quaternion(-0.390449, -0.578775, 0.460519, 0.548171), "pos": Vector3(-0.559538, 0.076191, -1.331057), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-temple.L": {"rot": Quaternion(0.621243, 0.506319, -0.450448, 0.393439), "pos": Vector3(-0.682521, -1.432133, -0.043339), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-temple.R": {"rot": Quaternion(0.511954, 0.595196, -0.528341, 0.323266), "pos": Vector3(-0.661060, -1.494954, 0.174817), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thigh.L": {"rot": Quaternion(-0.015429, 0.438755, 0.887307, -0.141219), "pos": Vector3(0.079650, 0.075817, 0.019652), "scale": Vector3(0.906772, 0.906772, 0.906772)},
	"DEF-thigh.L.001": {"rot": Quaternion(-0.424304, -0.004374, 0.008491, 0.905470), "pos": Vector3(-0.000009, 0.242670, -0.000121), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thigh.R": {"rot": Quaternion(-0.048776, 0.386410, 0.854309, 0.344186), "pos": Vector3(-0.079649, 0.075817, 0.019653), "scale": Vector3(0.912559, 0.912559, 0.912559)},
	"DEF-thigh.R.001": {"rot": Quaternion(-0.400202, 0.003237, -0.006410, 0.916399), "pos": Vector3(0.000005, 0.241130, -0.000111), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.01.L": {"rot": Quaternion(-0.177367, 0.687493, 0.255898, 0.656057), "pos": Vector3(0.001053, -0.001030, 0.012963), "scale": Vector3(0.999875, 0.999875, 0.999875)},
	"DEF-thumb.01.R": {"rot": Quaternion(-0.180166, -0.687068, -0.257061, 0.655284), "pos": Vector3(-0.000849, -0.001098, 0.012914), "scale": Vector3(0.998902, 0.998902, 0.998902)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.075947, 0.013290, -0.048126, 0.995861), "pos": Vector3(0.000076, 0.081153, -0.000043), "scale": Vector3(0.999889, 0.999889, 0.999889)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.073931, -0.012537, 0.048339, 0.996012), "pos": Vector3(-0.000061, 0.081202, -0.000271), "scale": Vector3(0.999485, 0.999485, 0.999485)},
	"DEF-thumb.03.L": {"rot": Quaternion(-0.038858, -0.022470, -0.033246, 0.998439), "pos": Vector3(-0.000002, 0.029413, 0.000007), "scale": Vector3(0.999997, 0.999997, 0.999997)},
	"DEF-thumb.03.R": {"rot": Quaternion(-0.038351, 0.022238, 0.033085, 0.998469), "pos": Vector3(0.000019, 0.029443, 0.000045), "scale": Vector3(0.999995, 0.999995, 0.999995)},
	"DEF-toe.L": {"rot": Quaternion(-0.059033, 0.000000, -0.000000, 0.998256), "pos": Vector3(-0.005269, 0.137988, 0.007538), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-toe.R": {"rot": Quaternion(-0.059033, 0.000000, -0.000000, 0.998256), "pos": Vector3(0.021237, 0.124881, 0.008939), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-tongue": {"rot": Quaternion(0.360814, -0.707723, -0.214912, 0.568115), "pos": Vector3(-0.539984, 1.179870, 0.746702), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-tongue.001": {"rot": Quaternion(-0.185163, -0.000000, -0.000000, 0.982708), "pos": Vector3(-0.000000, 0.019860, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-tongue.002": {"rot": Quaternion(-0.360018, -0.000000, 0.000000, 0.932945), "pos": Vector3(-0.000000, 0.026374, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-upper_arm.L": {"rot": Quaternion(0.031716, -0.068222, 0.961427, -0.264573), "pos": Vector3(0.131628, 0.194269, 0.041421), "scale": Vector3(0.991552, 0.991552, 0.991552)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(0.322107, 0.013420, -0.206907, 0.923719), "pos": Vector3(0.000385, 0.132165, 0.000703), "scale": Vector3(0.999936, 0.999936, 0.999936)},
	"DEF-upper_arm.R": {"rot": Quaternion(-0.060485, -0.005586, 0.968919, 0.239804), "pos": Vector3(-0.113116, 0.223848, 0.024789), "scale": Vector3(0.991761, 0.991761, 0.991761)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(0.288621, -0.005711, 0.201227, 0.936041), "pos": Vector3(-0.000348, 0.127926, -0.000121), "scale": Vector3(0.999999, 0.999999, 0.999999)},
	"breast.L.002": {"rot": Quaternion(0.141074, 0.035071, 0.122047, 0.981821), "pos": Vector3(0.000044, 0.050580, -0.000044), "scale": Vector3(0.999999, 0.999999, 0.999999)},
	"breast.L.004": {"rot": Quaternion(0.283423, 0.222429, 0.782003, 0.508594), "pos": Vector3(0.376831, 0.004726, -1.180562), "scale": Vector3(1.000001, 1.000001, 1.000001)},
	"breast.R.002": {"rot": Quaternion(0.141074, -0.035070, -0.122047, 0.981821), "pos": Vector3(0.000028, 0.050688, 0.000055), "scale": Vector3(0.999999, 0.999999, 0.999999)},
	"breast.R.004": {"rot": Quaternion(0.151661, 0.334085, 0.445636, 0.816575), "pos": Vector3(0.204788, 0.162683, -1.201716), "scale": Vector3(1.000001, 1.000001, 1.000001)},
	"butt.l": {"rot": Quaternion(-0.076564, -0.817303, -0.095585, 0.563043), "pos": Vector3(0.008217, 0.864595, 0.292091), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"butt.r": {"rot": Quaternion(0.075382, -0.438368, -0.241547, 0.862442), "pos": Vector3(0.208210, 0.896368, 0.119127), "scale": Vector3(0.999999, 0.999999, 0.999999)},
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


## Re-mira estatica da peca (cum, ciclo 5 Fidelidade V30, V-VAL-16 por pose):
## o corpo e congelado (BODY_FROZEN), entao o acompanhamento e constante.
## Ancora vaginal adotada para o cum: HIBANA_ANCHORS["vaginal"]
## (0, -0.033, 0.054) — a re-medicao sobre o Fix A (1b70723) refutou o
## otimo NN por pose do V-VAL-16 (0.0043, 0.0653, 0.0471): ele cai 92,4 mm
## da ancora do jogo, 99,5 mm do patch e 109,3 mm da ponta, 86,2 mm fora
## do eixo do canal — e um ponto de pele do perineo, nao a abertura. A
## ancora do jogo e a que marca a abertura no cum: a ponta esta sobre o
## eixo do canal (perp 2,9 mm) e o patch desenhado esta a 0,4 mm dela
## (ancora dumpada, com escala); a ponta so fica 27,3 mm aquem dela.
## Solucao em malha fechada (clipr_solve.gd, alvo = ancora + 15 mm ao
## longo do canal, erro 2,2 mm, lateral 12,4 mm): rotacao MUNDO do root
## + escala do DEF-Bone, constantes (a pose nao tem ciclo). Antes (estado
## real do jogo): ponta 27,5 mm da ancora, axial -27,3 mm (fora), lateral
## 105,8 mm no metodo antigo / 27,5 mm ponta->ancora aqui; pen 9,1 mm.
## A escala cai de 1,27 (re-aim, 6298233) para 1,08 — o Fix A trouxe a
## pelve ate a peca, entao a mira compra menos alcance com gordura.
const TRACK_S := {"c": 1.0815, "amp": 0.0, "peak": 0.0}
const TRACK_RX := {"c": -0.0043, "amp": 0.0, "peak": 0.0}
const TRACK_RY := {"c": 0.1025, "amp": 0.0, "peak": 0.0}
const TRACK_RZ := {"c": 0.0844, "amp": 0.0, "peak": 0.0}


## Acompanhamento da peca no tempo t: {"scale": float, "rot": Vector3
## (vetor de rotacao em radianos, quadro mundo), "pos": Vector3 (m)}.
## Constante: o corpo do cum e congelado.
func penis_track(t: float) -> Dictionary:
	return {"scale": TRACK_S["c"], "rot": Vector3(TRACK_RX["c"], TRACK_RY["c"], TRACK_RZ["c"]), "pos": Vector3.ZERO}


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
