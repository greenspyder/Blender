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
	"DEF-ass.L": {"rot": Quaternion(0.074387, -0.187576, 0.334386, -0.920580), "pos": Vector3(0.292881, 0.733190, -0.211764), "scale": Vector3(0.795011, 0.799995, 0.789789)},
	"DEF-ass.R": {"rot": Quaternion(-0.087296, -0.896476, 0.049881, -0.431534), "pos": Vector3(0.351088, 0.761014, 0.091390), "scale": Vector3(0.795735, 0.800824, 0.788218)},
	"DEF-breast.L": {"rot": Quaternion(0.030586, -0.275638, 0.543048, -0.792583), "pos": Vector3(-0.400497, 0.398370, -0.690361), "scale": Vector3(1.091226, 1.096647, 1.093488)},
	"DEF-breast.R": {"rot": Quaternion(0.048820, -0.294594, 0.625955, -0.720425), "pos": Vector3(-0.606181, 0.259798, -0.722048), "scale": Vector3(1.092079, 1.095464, 1.093363)},
	"DEF-brow.B.L": {"rot": Quaternion(-0.377370, -0.100683, 0.416273, 0.821080), "pos": Vector3(0.192519, -0.782757, 0.075514), "scale": Vector3(0.999622, 1.000007, 1.000373)},
	"DEF-brow.B.L.001": {"rot": Quaternion(-0.229656, 0.003056, 0.014046, 0.973166), "pos": Vector3(-0.007516, 0.042070, 0.002855), "scale": Vector3(1.000290, 0.999383, 1.000327)},
	"DEF-brow.B.L.002": {"rot": Quaternion(-0.259137, 0.007996, 0.051408, 0.964438), "pos": Vector3(-0.002296, 0.039412, 0.004565), "scale": Vector3(1.000050, 0.999644, 1.000306)},
	"DEF-brow.B.L.003": {"rot": Quaternion(-0.197565, 0.004214, 0.070672, 0.977730), "pos": Vector3(0.002050, 0.019961, 0.001773), "scale": Vector3(0.999771, 1.000305, 0.999925)},
	"DEF-brow.B.L.004": {"rot": Quaternion(-0.957576, 0.036738, 0.283990, 0.032371), "pos": Vector3(0.149153, -0.782540, -0.023061), "scale": Vector3(0.999920, 1.000001, 1.000080)},
	"DEF-brow.B.R": {"rot": Quaternion(0.440965, -0.853645, -0.271751, 0.054698), "pos": Vector3(0.232840, -0.778500, -0.183858), "scale": Vector3(0.999622, 1.000007, 1.000372)},
	"DEF-brow.B.R.001": {"rot": Quaternion(-0.229652, -0.003106, -0.014086, 0.973166), "pos": Vector3(0.012430, 0.042154, 0.001893), "scale": Vector3(1.000290, 0.999384, 1.000327)},
	"DEF-brow.B.R.002": {"rot": Quaternion(-0.259106, -0.008016, -0.051322, 0.964451), "pos": Vector3(0.009383, 0.041148, 0.002983), "scale": Vector3(1.000056, 0.999634, 1.000310)},
	"DEF-brow.B.R.003": {"rot": Quaternion(-0.197560, -0.004219, -0.070643, 0.977733), "pos": Vector3(0.001950, 0.022527, 0.001571), "scale": Vector3(0.999758, 1.000328, 0.999915)},
	"DEF-brow.B.R.004": {"rot": Quaternion(-0.375030, 0.102763, 0.921132, 0.017542), "pos": Vector3(0.159782, -0.781418, -0.091438), "scale": Vector3(0.999919, 1.000001, 1.000079)},
	"DEF-brow.T.L": {"rot": Quaternion(0.007963, -0.943351, 0.007212, 0.331623), "pos": Vector3(0.218566, -0.810574, 0.086142), "scale": Vector3(0.999990, 0.999999, 1.000010)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.319323, -0.663849, 0.644651, 0.204360), "pos": Vector3(0.220122, -0.753334, 0.080248), "scale": Vector3(1.000666, 1.000001, 0.999334)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.220408, -0.002623, 0.256224, 0.941150), "pos": Vector3(0.021142, 0.111995, -0.006557), "scale": Vector3(1.000312, 0.999409, 1.000278)},
	"DEF-brow.T.L.003": {"rot": Quaternion(0.138824, -0.196504, 0.964080, -0.112532), "pos": Vector3(0.117842, -0.765028, -0.030719), "scale": Vector3(0.999800, 1.000000, 1.000202)},
	"DEF-brow.T.R": {"rot": Quaternion(-0.066592, -0.417508, 0.034245, 0.905583), "pos": Vector3(0.260030, -0.806196, -0.180578), "scale": Vector3(0.999992, 0.999998, 1.000010)},
	"DEF-brow.T.R.001": {"rot": Quaternion(0.558344, -0.240739, 0.393556, 0.689500), "pos": Vector3(0.263195, -0.748785, -0.196825), "scale": Vector3(1.000666, 1.000001, 0.999334)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.220475, 0.002557, -0.256212, 0.941137), "pos": Vector3(-0.022428, 0.122632, 0.005101), "scale": Vector3(1.000311, 0.999411, 1.000278)},
	"DEF-brow.T.R.003": {"rot": Quaternion(0.928578, 0.103900, 0.220012, 0.280253), "pos": Vector3(0.127718, -0.763985, -0.094247), "scale": Vector3(0.999800, 1.000000, 1.000201)},
	"DEF-cheek.B.L": {"rot": Quaternion(-0.104346, -0.741525, -0.604204, 0.272378), "pos": Vector3(0.142474, -0.893388, -0.000399), "scale": Vector3(1.000592, 1.000000, 0.999408)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.652794, 0.000155, 0.079129, 0.753391), "pos": Vector3(-0.022054, 0.128179, -0.017590), "scale": Vector3(0.999261, 1.000644, 1.000096)},
	"DEF-cheek.B.R": {"rot": Quaternion(-0.647228, -0.348360, -0.139477, 0.663541), "pos": Vector3(0.153530, -0.892220, -0.071513), "scale": Vector3(1.000592, 1.000000, 0.999408)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.652820, -0.000099, -0.079159, 0.753366), "pos": Vector3(0.027812, 0.147957, -0.003748), "scale": Vector3(0.999264, 1.000639, 1.000098)},
	"DEF-cheek.T.L": {"rot": Quaternion(0.877138, -0.333887, 0.326422, -0.112241), "pos": Vector3(0.218566, -0.810574, 0.086142), "scale": Vector3(0.999503, 1.000000, 1.000498)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.368073, 0.008526, 0.499543, 0.784160), "pos": Vector3(-0.018320, 0.077363, -0.017839), "scale": Vector3(1.000172, 0.999548, 1.000280)},
	"DEF-cheek.T.R": {"rot": Quaternion(0.215414, 0.147786, 0.892688, 0.367239), "pos": Vector3(0.260030, -0.806196, -0.180578), "scale": Vector3(0.999504, 0.999999, 1.000498)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.368069, -0.008582, -0.499532, 0.784168), "pos": Vector3(0.022583, 0.090661, -0.007460), "scale": Vector3(1.000174, 0.999544, 1.000281)},
	"DEF-chin": {"rot": Quaternion(-0.464673, 0.212622, 0.708486, 0.486743), "pos": Vector3(0.188555, 0.743355, 0.610841), "scale": Vector3(1.000783, 1.000012, 0.999205)},
	"DEF-chin.001": {"rot": Quaternion(-0.531268, -0.000074, -0.000049, 0.847204), "pos": Vector3(0.000279, 0.031437, 0.007224), "scale": Vector3(0.999693, 1.000958, 0.999350)},
	"DEF-chin.L": {"rot": Quaternion(-0.488324, 0.002469, 0.271701, 0.829284), "pos": Vector3(-0.000667, 0.090788, -0.028437), "scale": Vector3(0.999959, 1.000123, 0.999919)},
	"DEF-chin.R": {"rot": Quaternion(-0.488331, -0.002476, -0.271686, 0.829285), "pos": Vector3(0.008284, 0.109684, -0.024552), "scale": Vector3(0.999958, 1.000123, 0.999919)},
	"DEF-ear.L": {"rot": Quaternion(0.117149, -0.728202, 0.056962, 0.672869), "pos": Vector3(0.335769, -0.779517, 0.023375), "scale": Vector3(1.000000, 1.000000, 0.999999)},
	"DEF-ear.L.001": {"rot": Quaternion(-0.040655, -0.658330, -0.360672, 0.659443), "pos": Vector3(0.324840, -0.743878, 0.023833), "scale": Vector3(1.000467, 0.999999, 0.999535)},
	"DEF-ear.L.002": {"rot": Quaternion(0.280044, 0.239926, 0.869674, -0.328142), "pos": Vector3(0.350825, -0.723836, 0.033924), "scale": Vector3(0.999874, 0.999994, 1.000133)},
	"DEF-ear.L.003": {"rot": Quaternion(-0.535360, 0.003431, -0.192989, 0.822273), "pos": Vector3(-0.008913, 0.043977, 0.008190), "scale": Vector3(1.000032, 1.000549, 0.999420)},
	"DEF-ear.L.004": {"rot": Quaternion(0.335959, -0.503544, 0.697372, 0.383728), "pos": Vector3(0.373800, -0.772150, 0.034459), "scale": Vector3(1.000699, 1.000000, 0.999302)},
	"DEF-ear.R": {"rot": Quaternion(-0.135188, -0.725350, 0.053281, 0.672869), "pos": Vector3(0.416834, -0.897274, -0.115381), "scale": Vector3(1.000000, 1.000000, 0.999999)},
	"DEF-ear.R.001": {"rot": Quaternion(-0.519724, -0.647517, -0.129358, 0.542102), "pos": Vector3(0.422744, -0.860778, -0.130918), "scale": Vector3(1.000467, 0.999999, 0.999535)},
	"DEF-ear.R.002": {"rot": Quaternion(0.900473, 0.217784, 0.368097, -0.078880), "pos": Vector3(0.459485, -0.850505, -0.143143), "scale": Vector3(0.999874, 0.999995, 1.000132)},
	"DEF-ear.R.003": {"rot": Quaternion(-0.535356, -0.003424, 0.192988, 0.822276), "pos": Vector3(0.012463, 0.042354, 0.006520), "scale": Vector3(1.000034, 1.000546, 0.999421)},
	"DEF-ear.R.004": {"rot": Quaternion(0.539106, -0.512957, 0.340740, 0.574575), "pos": Vector3(0.459555, -0.902532, -0.121695), "scale": Vector3(1.000699, 1.000001, 0.999302)},
	"DEF-eye.L": {"rot": Quaternion(0.038533, -0.048239, 0.737120, -0.672936), "pos": Vector3(-0.232505, -0.109642, -0.824384), "scale": Vector3(0.999998, 1.000000, 1.000001)},
	"DEF-eye.R": {"rot": Quaternion(-0.057116, -0.048979, 0.735986, -0.672802), "pos": Vector3(-0.240675, -0.250978, -0.854562), "scale": Vector3(0.999998, 1.000001, 1.000000)},
	"DEF-eye_iris.L": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(-0.001782, 0.055839, -0.000312), "scale": Vector3(1.000000, 1.000001, 0.999999)},
	"DEF-eye_iris.R": {"rot": Quaternion(-0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(-0.003153, 0.055449, -0.000373), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_master.L": {"rot": Quaternion(-0.040769, 0.049816, -0.736955, 0.672869), "pos": Vector3(-0.227367, -0.116318, -0.824902), "scale": Vector3(0.999999, 1.000002, 1.000000)},
	"DEF-eye_master.R": {"rot": Quaternion(0.059355, 0.049703, -0.735699, 0.672869), "pos": Vector3(-0.251743, -0.235868, -0.855676), "scale": Vector3(0.999999, 1.000002, 1.000000)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.128512, -0.011999, -0.044916, 0.990618), "pos": Vector3(0.012617, 0.092256, -0.014003), "scale": Vector3(1.000000, 0.999999, 0.999999)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.243676, 0.021951, 0.006498, 0.969586), "pos": Vector3(-0.008017, 0.111285, -0.009608), "scale": Vector3(1.000056, 1.001043, 0.998913)},
	"DEF-f_index.02.L": {"rot": Quaternion(0.111573, 0.001199, -0.015073, 0.993641), "pos": Vector3(0.005284, 0.060679, -0.015039), "scale": Vector3(1.000000, 1.001466, 0.998537)},
	"DEF-f_index.02.R": {"rot": Quaternion(0.249339, -0.008510, 0.017501, 0.968221), "pos": Vector3(-0.000999, 0.055428, -0.010806), "scale": Vector3(1.000032, 1.004257, 0.995720)},
	"DEF-f_index.03.L": {"rot": Quaternion(0.229981, 0.009580, 0.006987, 0.973123), "pos": Vector3(0.001319, 0.029831, -0.008564), "scale": Vector3(1.000007, 1.003647, 0.996362)},
	"DEF-f_index.03.R": {"rot": Quaternion(0.362417, -0.010637, -0.005658, 0.931938), "pos": Vector3(0.002671, 0.026660, -0.001146), "scale": Vector3(0.999981, 1.006336, 0.993767)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.063701, -0.070811, 0.057246, 0.993806), "pos": Vector3(0.009968, 0.093344, -0.019621), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-f_middle.01.R": {"rot": Quaternion(0.182117, 0.064873, -0.089693, 0.977026), "pos": Vector3(0.001018, 0.100796, -0.015367), "scale": Vector3(0.999918, 1.000890, 0.999202)},
	"DEF-f_middle.02.L": {"rot": Quaternion(0.128644, 0.025115, -0.027890, 0.990980), "pos": Vector3(0.005586, 0.072453, -0.017180), "scale": Vector3(1.000000, 1.000928, 0.999075)},
	"DEF-f_middle.02.R": {"rot": Quaternion(0.266248, -0.020173, 0.031068, 0.963193), "pos": Vector3(-0.001382, 0.066582, -0.012326), "scale": Vector3(0.999999, 1.003836, 0.996170)},
	"DEF-f_middle.03.L": {"rot": Quaternion(0.220853, -0.025451, 0.009896, 0.974925), "pos": Vector3(0.000850, 0.026725, -0.007291), "scale": Vector3(1.000021, 1.003102, 0.996884)},
	"DEF-f_middle.03.R": {"rot": Quaternion(0.353557, 0.023552, -0.013245, 0.935022), "pos": Vector3(0.002347, 0.024451, -0.000479), "scale": Vector3(1.000076, 1.006227, 0.993772)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(0.032005, -0.063840, 0.147957, 0.986412), "pos": Vector3(0.007216, 0.094678, -0.022979), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(0.149194, 0.046335, -0.180854, 0.971023), "pos": Vector3(0.010383, 0.119561, -0.020994), "scale": Vector3(0.999802, 1.000818, 0.999391)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(0.119285, -0.029263, 0.050610, 0.991137), "pos": Vector3(0.004701, 0.053468, -0.012204), "scale": Vector3(1.000002, 1.000613, 0.999389)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(0.256785, 0.027038, -0.055135, 0.964516), "pos": Vector3(-0.001657, 0.049303, -0.008810), "scale": Vector3(1.000067, 1.003130, 0.996798)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(0.212356, -0.030519, 0.021510, 0.976479), "pos": Vector3(0.000672, 0.020939, -0.004721), "scale": Vector3(1.000174, 1.002434, 0.997404)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(0.345642, 0.026801, -0.025004, 0.937650), "pos": Vector3(0.001285, 0.019820, 0.000248), "scale": Vector3(1.000371, 1.005059, 0.994627)},
	"DEF-f_ring.01.L": {"rot": Quaternion(0.041020, -0.007550, 0.118805, 0.992041), "pos": Vector3(0.006081, 0.094730, -0.022646), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-f_ring.01.R": {"rot": Quaternion(0.160042, -0.005679, -0.146517, 0.976159), "pos": Vector3(0.005140, 0.098839, -0.017119), "scale": Vector3(0.999825, 1.000809, 0.999376)},
	"DEF-f_ring.02.L": {"rot": Quaternion(0.119550, -0.000565, 0.006798, 0.992805), "pos": Vector3(0.006782, 0.073128, -0.016419), "scale": Vector3(1.000000, 1.000508, 0.999493)},
	"DEF-f_ring.02.R": {"rot": Quaternion(0.257599, 0.005085, -0.007940, 0.966206), "pos": Vector3(-0.002568, 0.067335, -0.012120), "scale": Vector3(0.999996, 1.003184, 0.996823)},
	"DEF-f_ring.03.L": {"rot": Quaternion(0.221819, -0.061490, 0.018830, 0.972965), "pos": Vector3(0.001122, 0.025640, -0.006379), "scale": Vector3(1.000209, 1.002754, 0.997044)},
	"DEF-f_ring.03.R": {"rot": Quaternion(0.354241, 0.057899, -0.026868, 0.932973), "pos": Vector3(0.001799, 0.023577, -0.000426), "scale": Vector3(1.000457, 1.005751, 0.993849)},
	"DEF-foot.L": {"rot": Quaternion(0.756779, 0.482145, -0.351857, -0.266495), "pos": Vector3(-0.002318, 0.297684, 0.001895), "scale": Vector3(1.192479, 1.268524, 1.308294)},
	"DEF-foot.R": {"rot": Quaternion(0.821472, -0.326218, 0.428348, -0.187840), "pos": Vector3(0.002779, 0.300487, 0.003198), "scale": Vector3(1.242540, 1.342476, 1.159326)},
	"DEF-forearm.L": {"rot": Quaternion(0.347027, 0.190249, -0.089017, 0.914031), "pos": Vector3(0.000549, 0.096934, -0.001273), "scale": Vector3(0.972207, 0.972207, 0.972207)},
	"DEF-forearm.L.001": {"rot": Quaternion(-0.001956, 0.138709, -0.005368, 0.990317), "pos": Vector3(-0.013911, 0.132764, 0.019839), "scale": Vector3(0.783050, 1.253348, 0.816561)},
	"DEF-forearm.R": {"rot": Quaternion(0.103242, -0.246212, 0.020665, 0.963480), "pos": Vector3(0.000199, 0.116120, 0.000320), "scale": Vector3(0.980496, 0.922127, 1.102315)},
	"DEF-forearm.R.001": {"rot": Quaternion(-0.005610, -0.001256, 0.006254, 0.999964), "pos": Vector3(-0.001218, 0.098495, -0.001053), "scale": Vector3(0.916663, 0.916663, 0.916663)},
	"DEF-forehead.L": {"rot": Quaternion(-0.043852, -0.017405, 0.998802, -0.012961), "pos": Vector3(0.118276, -0.728236, -0.032518), "scale": Vector3(0.999543, 1.000001, 1.000457)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.061321, -0.076270, 0.994013, 0.048581), "pos": Vector3(0.134889, -0.725193, 0.016771), "scale": Vector3(0.999620, 0.999998, 1.000382)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.379520, 0.009769, 0.923819, -0.049272), "pos": Vector3(0.216384, -0.723187, 0.078267), "scale": Vector3(1.000074, 0.999998, 0.999929)},
	"DEF-forehead.R": {"rot": Quaternion(0.994130, 0.007830, 0.049685, 0.095787), "pos": Vector3(0.129812, -0.727018, -0.106721), "scale": Vector3(0.999543, 1.000001, 1.000456)},
	"DEF-forehead.R.001": {"rot": Quaternion(0.974902, -0.050666, 0.158380, 0.148039), "pos": Vector3(0.161551, -0.722378, -0.154737), "scale": Vector3(0.999625, 0.999989, 1.000386)},
	"DEF-forehead.R.002": {"rot": Quaternion(0.881877, 0.079194, 0.460008, 0.066438), "pos": Vector3(0.260734, -0.718504, -0.207013), "scale": Vector3(1.000074, 0.999998, 0.999928)},
	"DEF-hand.L": {"rot": Quaternion(0.293335, 0.155530, 0.071332, 0.940573), "pos": Vector3(-0.025937, 0.105729, 0.019069), "scale": Vector3(0.895453, 0.895453, 0.895453)},
	"DEF-hand.R": {"rot": Quaternion(0.217256, 0.003217, -0.036894, 0.975412), "pos": Vector3(0.000014, 0.107461, 0.000058), "scale": Vector3(0.980131, 0.980131, 0.980131)},
	"DEF-jaw": {"rot": Quaternion(-0.284821, 0.427823, 0.603430, 0.609685), "pos": Vector3(0.287243, 0.734522, 0.601047), "scale": Vector3(1.000917, 1.000000, 0.999083)},
	"DEF-jaw.L": {"rot": Quaternion(0.307693, 0.679614, 0.276458, 0.605822), "pos": Vector3(0.317888, 0.707045, 0.434270), "scale": Vector3(1.000365, 1.000002, 0.999635)},
	"DEF-jaw.L.001": {"rot": Quaternion(-0.300588, 0.000699, 0.160810, 0.940099), "pos": Vector3(0.000361, 0.054633, 0.001195), "scale": Vector3(1.000230, 0.999784, 0.999985)},
	"DEF-jaw.R": {"rot": Quaternion(0.066166, 0.739804, 0.057919, 0.667051), "pos": Vector3(0.362310, 0.543030, 0.668313), "scale": Vector3(1.000365, 1.000001, 0.999635)},
	"DEF-jaw.R.001": {"rot": Quaternion(-0.300601, -0.000676, -0.160773, 0.940101), "pos": Vector3(0.009729, 0.062758, -0.002001), "scale": Vector3(1.000230, 0.999784, 0.999985)},
	"DEF-jaw_master": {"rot": Quaternion(-0.009314, 0.637893, 0.374503, 0.672869), "pos": Vector3(0.340098, 0.625038, 0.551291), "scale": Vector3(1.000001, 1.000000, 1.000000)},
	"DEF-lid.B.L": {"rot": Quaternion(-0.237263, -0.492307, 0.086411, 0.832991), "pos": Vector3(-0.168835, -0.138252, -0.837279), "scale": Vector3(0.999780, 1.000004, 1.000218)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.106968, -0.017502, -0.129314, 0.985662), "pos": Vector3(0.000925, 0.010750, -0.000671), "scale": Vector3(1.000216, 0.999581, 1.000202)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.244623, -0.025377, -0.152734, 0.957177), "pos": Vector3(-0.000154, 0.014010, -0.000762), "scale": Vector3(1.000112, 0.999646, 1.000244)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.022328, -0.014068, -0.330156, 0.943558), "pos": Vector3(-0.002400, 0.015455, 0.001434), "scale": Vector3(1.000042, 1.000354, 0.999604)},
	"DEF-lid.B.R": {"rot": Quaternion(-0.558908, -0.261514, 0.764158, 0.187869), "pos": Vector3(-0.185724, -0.217675, -0.860171), "scale": Vector3(0.999753, 1.000059, 1.000190)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.106956, 0.017479, 0.129354, 0.985658), "pos": Vector3(-0.001231, 0.008877, 0.000522), "scale": Vector3(1.000252, 0.999507, 1.000241)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.244574, 0.025376, 0.152674, 0.957199), "pos": Vector3(-0.001322, 0.012943, 0.001612), "scale": Vector3(1.000098, 0.999668, 1.000235)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.022302, 0.014081, 0.330126, 0.943568), "pos": Vector3(0.000737, 0.017907, 0.003148), "scale": Vector3(1.000055, 1.000327, 0.999619)},
	"DEF-lid.T.L": {"rot": Quaternion(0.658572, -0.125074, -0.558402, 0.488699), "pos": Vector3(-0.172928, -0.094339, -0.833922), "scale": Vector3(0.999996, 1.000040, 0.999967)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.143516, 0.034902, -0.359486, 0.921387), "pos": Vector3(0.002090, 0.011413, -0.000849), "scale": Vector3(1.000287, 0.999127, 1.000587)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.170392, 0.033711, -0.199415, 0.964398), "pos": Vector3(0.000171, 0.018541, -0.001696), "scale": Vector3(1.000193, 0.999637, 1.000170)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.245914, 0.000190, -0.316833, 0.916047), "pos": Vector3(-0.001382, 0.011462, -0.000437), "scale": Vector3(0.999828, 1.000510, 0.999664)},
	"DEF-lid.T.R": {"rot": Quaternion(0.139708, -0.661954, -0.581193, 0.452231), "pos": Vector3(-0.203969, -0.261706, -0.857170), "scale": Vector3(0.999979, 1.000073, 0.999949)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.143508, -0.034898, 0.359482, 0.921390), "pos": Vector3(-0.001825, 0.010315, -0.002198), "scale": Vector3(1.000284, 0.999115, 1.000603)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.170427, -0.033748, 0.199308, 0.964413), "pos": Vector3(-0.003451, 0.018415, -0.003032), "scale": Vector3(1.000199, 0.999627, 1.000174)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.245927, -0.000210, 0.316792, 0.916058), "pos": Vector3(-0.000851, 0.012696, -0.001287), "scale": Vector3(0.999815, 1.000538, 0.999647)},
	"DEF-lip.B.L": {"rot": Quaternion(-0.121501, -0.801188, 0.583490, 0.053613), "pos": Vector3(0.126175, 0.701341, 0.596808), "scale": Vector3(1.000450, 0.999997, 0.999553)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.085875, 0.029607, 0.159693, 0.982979), "pos": Vector3(-0.000738, 0.018736, -0.002490), "scale": Vector3(0.999925, 1.000242, 0.999833)},
	"DEF-lip.B.R": {"rot": Quaternion(-0.887764, -0.088963, 0.186567, -0.411281), "pos": Vector3(0.126175, 0.701341, 0.596808), "scale": Vector3(1.000454, 0.999992, 0.999556)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.085909, -0.029571, -0.159672, 0.982980), "pos": Vector3(0.003202, 0.021261, 0.000088), "scale": Vector3(0.999920, 1.000252, 0.999828)},
	"DEF-lip.T.L": {"rot": Quaternion(-0.134074, -0.881027, 0.449253, -0.063148), "pos": Vector3(0.112279, 0.687680, 0.591852), "scale": Vector3(1.000509, 0.999993, 0.999499)},
	"DEF-lip.T.L.001": {"rot": Quaternion(0.000349, -0.081698, 0.194778, 0.977439), "pos": Vector3(-0.002361, 0.021829, -0.001035), "scale": Vector3(0.999989, 1.000188, 0.999823)},
	"DEF-lip.T.R": {"rot": Quaternion(-0.809700, -0.203723, 0.127328, -0.535416), "pos": Vector3(0.112279, 0.687680, 0.591852), "scale": Vector3(1.000501, 1.000008, 0.999491)},
	"DEF-lip.T.R.001": {"rot": Quaternion(0.000385, 0.081741, -0.194764, 0.977438), "pos": Vector3(0.004459, 0.022859, 0.002625), "scale": Vector3(0.999999, 1.000164, 0.999837)},
	"DEF-nose": {"rot": Quaternion(0.657988, -0.098344, 0.733136, 0.141039), "pos": Vector3(0.130983, -0.808084, -0.053493), "scale": Vector3(1.000552, 0.999993, 0.999455)},
	"DEF-nose.001": {"rot": Quaternion(-0.143645, 0.000001, 0.000032, 0.989629), "pos": Vector3(0.003250, 0.026953, -0.007412), "scale": Vector3(1.000116, 0.999860, 1.000025)},
	"DEF-nose.002": {"rot": Quaternion(0.321848, 0.341076, -0.580092, -0.666014), "pos": Vector3(-0.078105, -0.245421, -0.819634), "scale": Vector3(1.000568, 1.000000, 0.999432)},
	"DEF-nose.003": {"rot": Quaternion(0.257670, 0.000057, 0.000003, 0.966233), "pos": Vector3(0.000924, 0.020150, 0.006165), "scale": Vector3(1.000229, 0.999808, 0.999964)},
	"DEF-nose.004": {"rot": Quaternion(0.670642, -0.003505, 0.739695, 0.055485), "pos": Vector3(0.115337, -0.875427, -0.041228), "scale": Vector3(1.000459, 1.000044, 0.999497)},
	"DEF-nose.L": {"rot": Quaternion(-0.000043, -0.177239, 0.008000, 0.984135), "pos": Vector3(-0.007798, 0.048227, 0.000338), "scale": Vector3(0.999999, 1.000001, 1.000000)},
	"DEF-nose.L.001": {"rot": Quaternion(-0.062228, 0.165816, 0.887103, -0.426240), "pos": Vector3(-0.127941, -0.217294, -0.832660), "scale": Vector3(1.000634, 0.999999, 0.999367)},
	"DEF-nose.R": {"rot": Quaternion(-0.000051, 0.177242, -0.007996, 0.984135), "pos": Vector3(0.000903, 0.050858, 0.009941), "scale": Vector3(1.000001, 0.999998, 1.000001)},
	"DEF-nose.R.001": {"rot": Quaternion(-0.230445, 0.042894, 0.511643, -0.826605), "pos": Vector3(-0.134944, -0.262345, -0.832080), "scale": Vector3(1.000634, 1.000000, 0.999367)},
	"DEF-palm.01.L": {"rot": Quaternion(-0.000000, 0.000001, 0.000000, 1.000000), "pos": Vector3(0.000000, -0.000001, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-palm.01.R": {"rot": Quaternion(0.000000, 0.000001, -0.000000, 1.000000), "pos": Vector3(0.000001, -0.000001, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-palm.02.L": {"rot": Quaternion(-0.000000, -0.000000, -0.000001, 1.000000), "pos": Vector3(-0.000000, -0.000001, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-palm.02.R": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000001, -0.000001, 0.000000), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-palm.03.L": {"rot": Quaternion(-0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000000, -0.000000, 0.000001), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-palm.03.R": {"rot": Quaternion(-0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 0.999999, 1.000001)},
	"DEF-palm.04.L": {"rot": Quaternion(0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.04.R": {"rot": Quaternion(0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(0.000000, -0.000001, 0.000001), "scale": Vector3(0.999999, 0.999999, 1.000000)},
	"DEF-pelvis.L": {"rot": Quaternion(-0.273452, 0.553525, 0.343104, -0.707895), "pos": Vector3(-0.016735, -0.069333, -0.845210), "scale": Vector3(0.995201, 0.985720, 1.020181)},
	"DEF-pelvis.R": {"rot": Quaternion(-0.277417, 0.188045, 0.621638, -0.707987), "pos": Vector3(-0.453001, -0.380846, -0.607629), "scale": Vector3(1.005000, 1.011787, 0.984428)},
	"DEF-shin.L": {"rot": Quaternion(0.929391, 0.037060, -0.200315, 0.307784), "pos": Vector3(0.003503, 0.289278, -0.000222), "scale": Vector3(0.976462, 1.063395, 0.963811)},
	"DEF-shin.L.001": {"rot": Quaternion(0.000331, 0.053904, 0.000315, 0.998546), "pos": Vector3(-0.002277, 0.297682, 0.002338), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-shin.R": {"rot": Quaternion(0.914218, -0.099665, 0.211298, 0.331099), "pos": Vector3(-0.002641, 0.292431, -0.002047), "scale": Vector3(1.050805, 0.877960, 1.086961)},
	"DEF-shin.R.001": {"rot": Quaternion(-0.001047, 0.060220, 0.000867, 0.998184), "pos": Vector3(0.002582, 0.300496, 0.002244), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shoulder.L": {"rot": Quaternion(-0.101608, -0.120542, -0.671857, 0.723709), "pos": Vector3(-0.031555, 0.426452, -0.771801), "scale": Vector3(0.999081, 0.998842, 1.002093)},
	"DEF-shoulder.R": {"rot": Quaternion(0.101608, 0.120542, -0.671857, 0.723709), "pos": Vector3(0.127137, -0.548336, -0.749894), "scale": Vector3(0.999081, 0.998842, 1.002093)},
	"DEF-spine": {"rot": Quaternion(0.478470, -0.434743, -0.423757, 0.634425), "pos": Vector3(0.305834, -0.030995, 0.172389), "scale": Vector3(1.280577, 1.248937, 1.245233)},
	"DEF-spine.001": {"rot": Quaternion(-0.082112, -0.016349, -0.096263, 0.991829), "pos": Vector3(0.000004, 0.148373, 0.000008), "scale": Vector3(1.039859, 0.926922, 1.037535)},
	"DEF-spine.002": {"rot": Quaternion(0.304787, -0.025981, 0.003938, 0.952058), "pos": Vector3(0.000000, 0.140003, 0.000017), "scale": Vector3(0.990480, 0.583627, 1.045670)},
	"DEF-spine.003": {"rot": Quaternion(-0.439217, -0.034324, 0.035370, 0.897028), "pos": Vector3(-0.000001, 0.115116, -0.000018), "scale": Vector3(0.766291, 1.048395, 1.235023)},
	"DEF-spine.004": {"rot": Quaternion(0.346420, 0.022611, -0.050187, 0.936463), "pos": Vector3(0.000003, 0.106374, 0.000002), "scale": Vector3(1.109136, 0.811976, 1.110392)},
	"DEF-spine.005": {"rot": Quaternion(-0.024186, -0.060807, -0.002885, 0.997852), "pos": Vector3(0.000001, 0.067644, 0.000001), "scale": Vector3(1.001137, 0.997235, 1.002072)},
	"DEF-spine.006": {"rot": Quaternion(0.028086, -0.029807, 0.063534, 0.997139), "pos": Vector3(-0.000004, 0.067510, 0.000003), "scale": Vector3(0.943312, 1.284087, 0.939658)},
	"DEF-teeth.B": {"rot": Quaternion(-0.009314, -0.049913, -0.738017, 0.672869), "pos": Vector3(0.144300, 0.225205, -0.823703), "scale": Vector3(0.999999, 1.000000, 1.000000)},
	"DEF-teeth.T": {"rot": Quaternion(-0.009315, -0.049912, -0.738017, 0.672869), "pos": Vector3(0.133335, 0.237187, -0.829576), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-temple.L": {"rot": Quaternion(0.667386, 0.026000, 0.737777, -0.098002), "pos": Vector3(0.300950, -0.759460, 0.104857), "scale": Vector3(1.000436, 1.000000, 0.999565)},
	"DEF-temple.R": {"rot": Quaternion(0.671329, 0.151366, 0.724406, 0.040529), "pos": Vector3(0.349828, -0.754300, -0.209547), "scale": Vector3(1.000435, 1.000001, 0.999564)},
	"DEF-thigh.L": {"rot": Quaternion(0.486899, 0.215519, 0.449685, 0.717123), "pos": Vector3(0.392820, -0.373206, 0.638677), "scale": Vector3(0.777085, 0.816355, 0.791742)},
	"DEF-thigh.L.001": {"rot": Quaternion(-0.000000, -0.137261, -0.000293, 0.990535), "pos": Vector3(0.003598, 0.289249, 0.000776), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thigh.R": {"rot": Quaternion(0.353546, -0.122427, 0.918519, 0.127824), "pos": Vector3(0.252189, -0.583412, 0.423408), "scale": Vector3(0.819901, 0.748280, 0.818679)},
	"DEF-thigh.R.001": {"rot": Quaternion(0.000347, -0.085026, -0.000385, 0.996379), "pos": Vector3(-0.002053, 0.292408, -0.002237), "scale": Vector3(1.000000, 1.000002, 1.000000)},
	"DEF-thumb.01.L": {"rot": Quaternion(0.184889, 0.702845, 0.331561, 0.601575), "pos": Vector3(0.006652, -0.005496, 0.022809), "scale": Vector3(0.997877, 1.002514, 0.999633)},
	"DEF-thumb.01.R": {"rot": Quaternion(0.249203, -0.688554, -0.375464, 0.568171), "pos": Vector3(0.006392, -0.044054, -0.000002), "scale": Vector3(0.997801, 1.003585, 0.998643)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.037535, 0.141032, -0.032730, 0.988752), "pos": Vector3(0.013822, 0.078736, -0.000764), "scale": Vector3(1.000117, 0.999807, 1.000060)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.142813, -0.259634, 0.158419, 0.941859), "pos": Vector3(-0.005478, 0.083164, -0.005287), "scale": Vector3(1.415075, 1.643626, 1.417246)},
	"DEF-thumb.03.L": {"rot": Quaternion(-0.098223, -0.015480, -0.022167, 0.994797), "pos": Vector3(0.005616, 0.029413, 0.002721), "scale": Vector3(1.000104, 0.999890, 1.000006)},
	"DEF-thumb.03.R": {"rot": Quaternion(0.280348, 0.007268, -0.067102, 0.957522), "pos": Vector3(-0.004999, 0.033533, 0.005771), "scale": Vector3(0.997436, 0.902780, 0.964738)},
	"DEF-toe.L": {"rot": Quaternion(-0.000014, 0.982282, -0.187407, 0.000053), "pos": Vector3(0.002068, 0.160054, -0.001047), "scale": Vector3(0.999863, 1.005120, 0.995113)},
	"DEF-toe.R": {"rot": Quaternion(-0.000006, 0.982283, -0.187406, 0.000052), "pos": Vector3(-0.001310, 0.160838, -0.001406), "scale": Vector3(0.999129, 0.992050, 1.009198)},
	"DEF-tongue": {"rot": Quaternion(0.621218, 0.584742, -0.453031, 0.258705), "pos": Vector3(0.166154, 0.695445, 0.591855), "scale": Vector3(0.999999, 1.000001, 1.000000)},
	"DEF-tongue.001": {"rot": Quaternion(-0.179378, -0.000000, 0.000000, 0.983780), "pos": Vector3(-0.002199, 0.038326, -0.003525), "scale": Vector3(1.000001, 0.999900, 1.000101)},
	"DEF-tongue.002": {"rot": Quaternion(-0.355584, -0.000004, -0.000004, 0.934644), "pos": Vector3(-0.001806, 0.051231, 0.003752), "scale": Vector3(0.999998, 1.000173, 0.999829)},
	"DEF-upper_arm.L": {"rot": Quaternion(-0.040341, 0.598919, -0.789018, 0.130844), "pos": Vector3(0.084863, 0.426536, -0.800412), "scale": Vector3(0.942474, 0.942474, 0.942474)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(-0.000000, 0.176850, -0.000000, 0.984238), "pos": Vector3(0.000221, 0.114292, -0.001189), "scale": Vector3(1.132573, 1.179015, 0.814963)},
	"DEF-upper_arm.R": {"rot": Quaternion(-0.412767, -0.036244, 0.084169, 0.906215), "pos": Vector3(0.241213, -0.530483, -0.781473), "scale": Vector3(1.021294, 0.950927, 1.046936)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(-0.007049, -0.248761, 0.001872, 0.968537), "pos": Vector3(-0.000015, 0.115175, -0.001292), "scale": Vector3(0.940577, 0.991906, 1.063696)},
	"MCH-eye.L": {"rot": Quaternion(0.002290, -0.000001, 0.022724, 0.999739), "pos": Vector3(0.000000, -0.036917, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"MCH-eye.R": {"rot": Quaternion(0.002290, 0.000001, -0.022724, 0.999739), "pos": Vector3(-0.000000, -0.036917, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"MCH-jaw_master_bottom": {"rot": Quaternion(0.956095, -0.000000, 0.000000, 0.293056), "pos": Vector3(-0.000000, 0.010986, 0.066326), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"MCH-jaw_master_top": {"rot": Quaternion(0.956095, -0.000000, 0.000000, 0.293055), "pos": Vector3(-0.000000, 0.010986, 0.066326), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"MCH-spine": {"rot": Quaternion(-0.785633, 0.000000, 0.000000, 0.618692), "pos": Vector3(0.000000, -0.105659, 0.003599), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"MCH-spine.001": {"rot": Quaternion(-0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000000, -0.065223, 0.126200), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"MCH-spine.002": {"rot": Quaternion(-0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000053, -0.065453, 0.145214), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"MCH-spine.003": {"rot": Quaternion(-0.641567, -0.000000, -0.000000, 0.767067), "pos": Vector3(0.000058, 0.114779, 0.000981), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"MCH-thigh_tweak.L": {"rot": Quaternion(0.943991, 0.002330, -0.000910, 0.329961), "pos": Vector3(0.102390, 0.069326, 0.018330), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"MCH-thigh_tweak.R": {"rot": Quaternion(0.943991, -0.002345, 0.000916, 0.329961), "pos": Vector3(-0.102390, 0.069326, 0.018330), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"MCH-torso.parent": {"rot": Quaternion(-0.707107, 0.000000, 0.000000, 0.707107), "pos": Vector3(0.000000, 1.123403, -0.006307), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-breast.L": {"rot": Quaternion(-0.024750, 0.404944, 0.913998, 0.003777), "pos": Vector3(0.090529, 0.101775, -0.048059), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-breast.R": {"rot": Quaternion(-0.024750, -0.404944, -0.913999, 0.003777), "pos": Vector3(-0.090529, 0.101775, -0.048059), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-ear.L": {"rot": Quaternion(0.013792, -0.098521, -0.078542, 0.991935), "pos": Vector3(0.136241, -0.016288, 0.054135), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-ear.R": {"rot": Quaternion(0.013792, 0.098521, 0.078542, 0.991935), "pos": Vector3(-0.136241, -0.016288, 0.054135), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-eye.L": {"rot": Quaternion(0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, -0.036917, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-eye.R": {"rot": Quaternion(0.000000, -0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, -0.036917, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-face": {"rot": Quaternion(-0.022897, -0.000000, -0.000000, 0.999738), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-jaw_master": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-nose_master": {"rot": Quaternion(-0.000000, 0.705846, 0.708365, 0.000000), "pos": Vector3(-0.000000, -0.038604, 0.201443), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-palm.01.L": {"rot": Quaternion(0.012483, 0.735519, 0.073815, 0.673355), "pos": Vector3(-0.005818, 0.029057, 0.010397), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-palm.01.R": {"rot": Quaternion(0.012482, -0.735520, -0.073815, 0.673355), "pos": Vector3(0.005939, 0.029483, 0.010083), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-palm.02.L": {"rot": Quaternion(-0.003358, 0.740178, -0.008756, 0.672345), "pos": Vector3(-0.012860, 0.035595, -0.004004), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-palm.02.R": {"rot": Quaternion(-0.003358, -0.740178, 0.008756, 0.672345), "pos": Vector3(0.012612, 0.035093, -0.002238), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-palm.03.L": {"rot": Quaternion(-0.026702, 0.705052, -0.051861, 0.706752), "pos": Vector3(-0.016078, 0.036520, -0.016827), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-palm.03.R": {"rot": Quaternion(-0.026702, -0.705052, 0.051861, 0.706752), "pos": Vector3(0.015308, 0.035262, -0.013399), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-palm.04.L": {"rot": Quaternion(-0.035085, 0.741244, -0.079435, 0.665594), "pos": Vector3(-0.017413, 0.034785, -0.028833), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-palm.04.R": {"rot": Quaternion(-0.035085, -0.741244, 0.079435, 0.665594), "pos": Vector3(0.016044, 0.032858, -0.023952), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-pelvis.L": {"rot": Quaternion(-0.201099, -0.901563, -0.266767, 0.274917), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-pelvis.R": {"rot": Quaternion(-0.201099, 0.901563, 0.266767, 0.274916), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-shoulder.L": {"rot": Quaternion(-0.424921, -0.424921, -0.565192, 0.565192), "pos": Vector3(0.031147, 0.116327, 0.001456), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-shoulder.R": {"rot": Quaternion(-0.424921, 0.424921, 0.565192, 0.565192), "pos": Vector3(-0.031147, 0.116327, 0.001455), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-spine": {"rot": Quaternion(-0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, -0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-spine.003": {"rot": Quaternion(0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-spine.004": {"rot": Quaternion(0.230553, -0.000100, 0.000434, 0.973060), "pos": Vector3(0.000060, 0.106368, -0.001678), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-spine.005": {"rot": Quaternion(-0.030990, 0.000011, -0.000446, 0.999520), "pos": Vector3(0.000000, 0.067644, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-spine.006": {"rot": Quaternion(-0.012174, 0.000000, -0.000000, 0.999926), "pos": Vector3(-0.000000, 0.067500, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-teeth.B": {"rot": Quaternion(0.884117, 0.000000, -0.000000, 0.467266), "pos": Vector3(-0.000000, 0.146239, -0.054980), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-teeth.T": {"rot": Quaternion(-0.705847, -0.000000, -0.000000, 0.708365), "pos": Vector3(-0.000000, -0.049155, 0.200425), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.L.002": {"rot": Quaternion(0.158346, 0.118500, 0.014673, 0.980137), "pos": Vector3(0.007588, 0.118259, 0.030317), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.L.004": {"rot": Quaternion(-0.170160, 0.019712, 0.246818, 0.953802), "pos": Vector3(0.010201, 0.251610, 0.050367), "scale": Vector3(1.044553, 1.071045, 1.005633)},
	"breast.R.002": {"rot": Quaternion(0.160099, -0.120098, -0.014406, 0.979662), "pos": Vector3(-0.009160, 0.122483, 0.037650), "scale": Vector3(0.999999, 1.000000, 1.000000)},
	"breast.R.004": {"rot": Quaternion(-0.170306, -0.019640, -0.246889, 0.953759), "pos": Vector3(0.000251, 0.257906, 0.047681), "scale": Vector3(1.044553, 1.071045, 1.005633)},
	"eye_master.L": {"rot": Quaternion(0.021752, 0.705442, 0.707958, 0.025959), "pos": Vector3(0.058004, 0.036022, 0.167555), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"eye_master.R": {"rot": Quaternion(0.021752, -0.705442, -0.707958, 0.025958), "pos": Vector3(-0.058004, 0.036022, 0.167555), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"jaw_master": {"rot": Quaternion(0.956095, -0.000000, 0.000000, 0.293056), "pos": Vector3(-0.000000, 0.010987, 0.066326), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"spine_fk": {"rot": Quaternion(0.902277, -0.000000, -0.000000, 0.431156), "pos": Vector3(0.000000, 0.000000, -0.016157), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"spine_fk.001": {"rot": Quaternion(0.785633, -0.000000, -0.000000, 0.618692), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"spine_fk.002": {"rot": Quaternion(0.641567, 0.000000, 0.000000, 0.767067), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"spine_fk.003": {"rot": Quaternion(0.579213, 0.000000, 0.000000, 0.815176), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"thigh_tweak.L": {"rot": Quaternion(0.000000, -0.000000, -0.000000, 1.000000), "pos": Vector3(-0.006017, 0.002165, -0.000270), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"thigh_tweak.R": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.006017, 0.002165, -0.000270), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"torso": {"rot": Quaternion(-0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"tweak_spine": {"rot": Quaternion(0.000000, -0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, -0.148370, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"tweak_spine.003": {"rot": Quaternion(-0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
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
## RE-DERIVADO sem shear (2026-12-12, frente corpo-dele): rotacoes globais ja
## eram as do Blender (polar p50 0,0 deg) e origens = Blender+translacao
## (+levantamentos deliberados); a doenca era so a anisotropia da base global
## (sv p50 1.14, shear p90 0.24). Base global alvo =
## magnitude_geometrica * polar(base antiga): sv -> 1,000, shear -> 0, origens
## e volume preservados, escala local uniforme. Ver
## scratch/corpo-dele-reconstrucao/CORPO_DELE_CLEAN_REPORT.md.
const MALE_BASE_POSE := {
	"DEF-breast.L": {"rot": Quaternion(0.342112, 0.397549, 0.572109, 0.630560), "pos": Vector3(0.467973, -0.015115, -1.310993), "scale": Vector3(1.033883, 1.033883, 1.033883)},
	"DEF-breast.R": {"rot": Quaternion(0.351087, 0.397549, 0.566645, 0.630560), "pos": Vector3(0.294052, 0.148194, -1.334130), "scale": Vector3(1.033883, 1.033883, 1.033883)},
	"DEF-brow.B.L": {"rot": Quaternion(-0.320173, 0.855322, 0.374130, -0.161058), "pos": Vector3(-0.698741, -1.380925, -0.011103), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-brow.B.L.001": {"rot": Quaternion(-0.251231, 0.004436, 0.019276, 0.967725), "pos": Vector3(-0.000001, 0.026927, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.L.002": {"rot": Quaternion(-0.304000, 0.009493, 0.060799, 0.950683), "pos": Vector3(-0.000000, 0.025907, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.L.003": {"rot": Quaternion(-0.206728, 0.003956, 0.071051, 0.975807), "pos": Vector3(-0.000000, 0.015336, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.L.004": {"rot": Quaternion(-0.093450, -0.177007, -0.675677, 0.709504), "pos": Vector3(-0.693202, -1.370214, 0.062619), "scale": Vector3(1.033882, 1.033882, 1.033882)},
	"DEF-brow.B.R": {"rot": Quaternion(-0.092157, -0.161786, 0.297148, 0.936502), "pos": Vector3(-0.680436, -1.434506, 0.174965), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-brow.B.R.001": {"rot": Quaternion(-0.251233, -0.004435, -0.019275, 0.967725), "pos": Vector3(0.000001, 0.026928, -0.000000), "scale": Vector3(0.999999, 0.999999, 0.999999)},
	"DEF-brow.B.R.002": {"rot": Quaternion(-0.304002, -0.009491, -0.060795, 0.950682), "pos": Vector3(-0.000001, 0.025906, -0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R.003": {"rot": Quaternion(-0.206731, -0.003957, -0.071062, 0.975806), "pos": Vector3(0.000001, 0.015337, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R.004": {"rot": Quaternion(0.606443, 0.636369, 0.221271, -0.422256), "pos": Vector3(-0.687716, -1.386273, 0.118388), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-brow.T.L": {"rot": Quaternion(-0.178295, 0.165044, 0.675186, 0.696487), "pos": Vector3(-0.669900, -1.393949, -0.020571), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.382832, 0.595392, 0.272019, 0.651884), "pos": Vector3(-0.728886, -1.392493, -0.022076), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.230460, 0.001450, 0.250759, 0.940216), "pos": Vector3(-0.000001, 0.068701, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.L.003": {"rot": Quaternion(0.787498, 0.573443, 0.121787, 0.190205), "pos": Vector3(-0.705044, -1.353879, 0.070566), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-brow.T.R": {"rot": Quaternion(-0.583693, 0.632734, 0.425993, 0.278351), "pos": Vector3(-0.651077, -1.449047, 0.170769), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-brow.T.R.001": {"rot": Quaternion(-0.132243, 0.785151, -0.161062, 0.583189), "pos": Vector3(-0.708671, -1.451664, 0.183409), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.230460, -0.001449, -0.250760, 0.940216), "pos": Vector3(0.000001, 0.068701, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.R.003": {"rot": Quaternion(-0.032652, 0.452884, -0.689526, 0.564254), "pos": Vector3(-0.699932, -1.368842, 0.122531), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-cheek.B.L": {"rot": Quaternion(-0.577447, -0.290401, 0.580796, 0.494871), "pos": Vector3(-0.584947, -1.369364, 0.052339), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.666127, -0.000000, 0.080985, 0.741428), "pos": Vector3(-0.000000, 0.085694, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.B.R": {"rot": Quaternion(-0.581294, 0.287024, 0.743430, -0.164395), "pos": Vector3(-0.579483, -1.385358, 0.107878), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.666127, -0.000000, -0.080985, 0.741428), "pos": Vector3(0.000001, 0.085693, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.T.L": {"rot": Quaternion(0.376736, 0.200488, -0.372930, 0.823892), "pos": Vector3(-0.669900, -1.393949, -0.020571), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.371601, 0.000001, 0.522111, 0.767667), "pos": Vector3(0.000001, 0.058251, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.T.R": {"rot": Quaternion(0.376553, 0.910861, -0.168544, 0.011524), "pos": Vector3(-0.651077, -1.449047, 0.170769), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.371600, -0.000001, -0.522110, 0.767668), "pos": Vector3(-0.000001, 0.058251, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-chin": {"rot": Quaternion(0.663671, -0.473010, 0.568612, -0.111725), "pos": Vector3(-0.521617, 1.184979, 0.757717), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-chin.001": {"rot": Quaternion(-0.505831, 0.000000, -0.000000, 0.862633), "pos": Vector3(0.000000, 0.018715, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-chin.L": {"rot": Quaternion(-0.526525, 0.000000, 0.288906, 0.799565), "pos": Vector3(0.000000, 0.069995, 0.000000), "scale": Vector3(0.999999, 0.999999, 0.999999)},
	"DEF-chin.R": {"rot": Quaternion(-0.526526, 0.000000, -0.288906, 0.799565), "pos": Vector3(0.000001, 0.069995, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L": {"rot": Quaternion(-0.334691, 0.423207, 0.639051, 0.548171), "pos": Vector3(-0.527387, -1.539661, 0.076644), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-ear.L.001": {"rot": Quaternion(-0.591836, 0.069049, 0.654303, 0.465671), "pos": Vector3(-0.565225, -1.541230, 0.083334), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-ear.L.002": {"rot": Quaternion(0.737228, 0.559872, -0.361583, -0.110884), "pos": Vector3(-0.582290, -1.554978, 0.071954), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-ear.L.003": {"rot": Quaternion(-0.517760, 0.000000, -0.192016, 0.833699), "pos": Vector3(-0.000000, 0.033812, -0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L.004": {"rot": Quaternion(0.226877, 0.810518, 0.310677, 0.441665), "pos": Vector3(-0.529602, -1.556363, 0.059940), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-ear.R": {"rot": Quaternion(-0.422579, 0.534914, 0.484565, 0.548171), "pos": Vector3(-0.747823, -1.408980, 0.029563), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-ear.R.001": {"rot": Quaternion(-0.511684, 0.357584, 0.742287, 0.243564), "pos": Vector3(-0.785640, -1.402318, 0.031682), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-ear.R.002": {"rot": Quaternion(-0.411470, -0.104748, 0.818099, -0.387859), "pos": Vector3(-0.803604, -1.417767, 0.038636), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-ear.R.003": {"rot": Quaternion(-0.517759, -0.000000, 0.192017, 0.833699), "pos": Vector3(-0.000000, 0.033812, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R.004": {"rot": Quaternion(-0.070516, 0.585223, -0.145806, 0.794533), "pos": Vector3(-0.751362, -1.431461, 0.036271), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-eye.L": {"rot": Quaternion(0.394192, 0.563430, 0.476097, 0.548170), "pos": Vector3(0.734381, -0.032759, -1.459484), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-eye.R": {"rot": Quaternion(0.386690, 0.568546, 0.476167, 0.548170), "pos": Vector3(0.617214, 0.082459, -1.486805), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-eye_iris.L": {"rot": Quaternion(-0.000001, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.043891, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_iris.R": {"rot": Quaternion(-0.000001, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000001, 0.043891, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_master.L": {"rot": Quaternion(0.390449, 0.578775, 0.460519, 0.548171), "pos": Vector3(0.734710, -0.067738, -1.458114), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-eye_master.R": {"rot": Quaternion(0.390449, 0.578775, 0.460519, 0.548171), "pos": Vector3(0.617608, 0.037835, -1.488446), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.090348, -0.008405, -0.046016, 0.994811), "pos": Vector3(0.002224, 0.065695, -0.005089), "scale": Vector3(0.999977, 0.999977, 0.999977)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.125383, 0.010121, 0.041277, 0.991198), "pos": Vector3(0.000481, 0.064898, -0.000442), "scale": Vector3(1.000036, 1.000036, 1.000036)},
	"DEF-f_index.02.L": {"rot": Quaternion(0.067587, 0.001890, -0.014805, 0.997602), "pos": Vector3(0.000038, 0.048262, 0.000048), "scale": Vector3(0.999817, 0.999817, 0.999817)},
	"DEF-f_index.02.R": {"rot": Quaternion(-0.096616, -0.003946, 0.014741, 0.995205), "pos": Vector3(-0.000068, 0.048242, -0.000040), "scale": Vector3(0.999938, 0.999938, 0.999938)},
	"DEF-f_index.03.L": {"rot": Quaternion(0.187327, 0.008807, 0.007724, 0.982228), "pos": Vector3(0.000032, 0.026690, 0.000051), "scale": Vector3(0.999039, 0.999039, 0.999039)},
	"DEF-f_index.03.R": {"rot": Quaternion(0.023662, -0.007957, -0.008742, 0.999650), "pos": Vector3(-0.000017, 0.026685, -0.000037), "scale": Vector3(0.996353, 0.996353, 0.996353)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.025584, -0.070857, 0.053176, 0.995739), "pos": Vector3(0.002064, 0.069997, -0.005259), "scale": Vector3(0.999958, 0.999958, 0.999958)},
	"DEF-f_middle.01.R": {"rot": Quaternion(0.061041, 0.068713, -0.059884, 0.993965), "pos": Vector3(0.000547, 0.069416, -0.000521), "scale": Vector3(0.999985, 0.999985, 0.999985)},
	"DEF-f_middle.02.L": {"rot": Quaternion(0.084487, 0.026254, -0.025994, 0.995739), "pos": Vector3(0.000023, 0.057475, 0.000055), "scale": Vector3(0.999737, 0.999737, 0.999737)},
	"DEF-f_middle.02.R": {"rot": Quaternion(-0.079679, -0.029731, 0.021389, 0.996148), "pos": Vector3(-0.000018, 0.057454, -0.000057), "scale": Vector3(0.999931, 0.999931, 0.999931)},
	"DEF-f_middle.03.L": {"rot": Quaternion(0.178011, -0.026166, 0.008873, 0.983641), "pos": Vector3(0.000039, 0.024093, 0.000049), "scale": Vector3(0.999219, 0.999219, 0.999219)},
	"DEF-f_middle.03.R": {"rot": Quaternion(0.013979, 0.026423, -0.004014, 0.999545), "pos": Vector3(-0.000028, 0.024089, -0.000029), "scale": Vector3(0.999981, 0.999981, 0.999981)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(-0.006430, -0.067750, 0.143763, 0.987269), "pos": Vector3(0.001794, 0.068324, -0.005439), "scale": Vector3(0.999823, 0.999823, 0.999823)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(0.029166, 0.062089, -0.150745, 0.986190), "pos": Vector3(0.000644, 0.068074, -0.000591), "scale": Vector3(0.999889, 0.999889, 0.999889)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(0.076086, -0.031240, 0.048672, 0.995423), "pos": Vector3(0.000048, 0.042531, 0.000083), "scale": Vector3(0.999838, 0.999838, 0.999838)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(-0.088696, 0.038766, -0.041716, 0.994429), "pos": Vector3(-0.000081, 0.042514, -0.000029), "scale": Vector3(0.999836, 0.999836, 0.999836)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(0.169344, -0.031472, 0.020949, 0.984832), "pos": Vector3(0.000008, 0.018856, 0.000020), "scale": Vector3(0.999482, 0.999482, 0.999482)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(0.005430, 0.034137, -0.015578, 0.999281), "pos": Vector3(0.000027, 0.018855, -0.000023), "scale": Vector3(0.999963, 0.999963, 0.999963)},
	"DEF-f_ring.01.L": {"rot": Quaternion(0.002815, -0.010090, 0.116725, 0.993109), "pos": Vector3(0.001348, 0.069698, -0.005535), "scale": Vector3(0.999948, 0.999948, 0.999948)},
	"DEF-f_ring.01.R": {"rot": Quaternion(0.038492, 0.005613, -0.121344, 0.991848), "pos": Vector3(0.000649, 0.069293, -0.000498), "scale": Vector3(0.999988, 0.999988, 0.999988)},
	"DEF-f_ring.02.L": {"rot": Quaternion(0.075660, -0.000738, 0.006994, 0.997109), "pos": Vector3(0.000034, 0.057782, 0.000066), "scale": Vector3(0.999836, 0.999836, 0.999836)},
	"DEF-f_ring.02.R": {"rot": Quaternion(-0.088875, 0.002129, -0.006249, 0.996021), "pos": Vector3(-0.000046, 0.057762, -0.000051), "scale": Vector3(0.999968, 0.999968, 0.999968)},
	"DEF-f_ring.03.L": {"rot": Quaternion(0.178881, -0.062387, 0.016466, 0.981753), "pos": Vector3(0.000026, 0.022785, 0.000035), "scale": Vector3(0.999298, 0.999298, 0.999298)},
	"DEF-f_ring.03.R": {"rot": Quaternion(0.015207, 0.063386, -0.005773, 0.997856), "pos": Vector3(-0.000001, 0.022783, -0.000028), "scale": Vector3(0.999913, 0.999913, 0.999913)},
	"DEF-foot.L": {"rot": Quaternion(-0.534148, 0.648078, 0.176507, 0.513347), "pos": Vector3(-0.029022, 0.174614, 0.033488), "scale": Vector3(1.019569, 1.019569, 1.019569)},
	"DEF-foot.R": {"rot": Quaternion(-0.377227, 0.059422, 0.384849, 0.840274), "pos": Vector3(0.010528, 0.177817, 0.037698), "scale": Vector3(1.079009, 1.079009, 1.079009)},
	"DEF-forearm.L": {"rot": Quaternion(0.759802, 0.191224, -0.242695, 0.572043), "pos": Vector3(0.000021, 0.132178, 0.000068), "scale": Vector3(0.999676, 0.999676, 0.999676)},
	"DEF-forearm.L.001": {"rot": Quaternion(0.000935, 0.099791, 0.001188, 0.995007), "pos": Vector3(-0.000030, 0.126056, 0.000043), "scale": Vector3(1.075985, 1.075985, 1.075985)},
	"DEF-forearm.R": {"rot": Quaternion(0.840040, -0.147934, 0.253476, 0.456288), "pos": Vector3(-0.000092, 0.127925, -0.000225), "scale": Vector3(0.999926, 0.999926, 0.999926)},
	"DEF-forearm.R.001": {"rot": Quaternion(0.001927, -0.151269, -0.003230, 0.988485), "pos": Vector3(0.000089, 0.125770, 0.000120), "scale": Vector3(1.031817, 1.031817, 1.031817)},
	"DEF-forehead.L": {"rot": Quaternion(0.698109, 0.701605, 0.068956, -0.125059), "pos": Vector3(-0.749097, -1.354575, 0.074007), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.664625, 0.746600, 0.024335, -0.016438), "pos": Vector3(-0.755582, -1.356732, 0.035889), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.681278, 0.668630, -0.254380, 0.155194), "pos": Vector3(-0.759413, -1.390714, -0.018107), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-forehead.R": {"rot": Quaternion(0.061612, 0.138712, -0.695834, 0.701982), "pos": Vector3(-0.743860, -1.369904, 0.127239), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-forehead.R.001": {"rot": Quaternion(0.119848, 0.237638, -0.638075, 0.722513), "pos": Vector3(-0.743478, -1.392162, 0.158927), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-forehead.R.002": {"rot": Quaternion(0.363443, 0.399086, -0.632956, 0.554983), "pos": Vector3(-0.739280, -1.449647, 0.186547), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-hand.L": {"rot": Quaternion(-0.583572, 0.100746, 0.018418, 0.805578), "pos": Vector3(0.000263, 0.117152, -0.000156), "scale": Vector3(1.057251, 1.057251, 1.057251)},
	"DEF-hand.R": {"rot": Quaternion(-0.211687, -0.152390, 0.107632, 0.959365), "pos": Vector3(-0.000730, 0.121889, -0.000259), "scale": Vector3(1.025603, 1.025603, 1.025603)},
	"DEF-jaw": {"rot": Quaternion(0.583367, -0.245693, 0.697635, -0.335594), "pos": Vector3(-0.531150, 1.219316, 0.796272), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-jaw.L": {"rot": Quaternion(-0.256441, -0.238883, -0.576458, 0.738153), "pos": Vector3(-0.659693, 1.162124, 0.876182), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-jaw.L.001": {"rot": Quaternion(-0.298708, -0.000000, 0.157656, 0.941232), "pos": Vector3(0.000001, 0.055256, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw.R": {"rot": Quaternion(-0.169681, -0.307992, -0.777930, 0.520743), "pos": Vector3(-0.639526, 1.323881, 0.737107), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-jaw.R.001": {"rot": Quaternion(-0.298707, 0.000000, -0.157656, 0.941232), "pos": Vector3(-0.000001, 0.055257, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw_master": {"rot": Quaternion(-0.390449, -0.067380, -0.736558, 0.548171), "pos": Vector3(-0.649609, 1.243003, 0.806645), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-lid.B.L": {"rot": Quaternion(0.942604, -0.161880, 0.224635, 0.186630), "pos": Vector3(0.721454, -0.030652, -1.416123), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.097242, -0.016503, -0.126243, 0.987084), "pos": Vector3(0.000001, 0.012512, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.224858, -0.023274, -0.148991, 0.962652), "pos": Vector3(-0.000001, 0.016663, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.022744, -0.014688, -0.315969, 0.948383), "pos": Vector3(-0.000000, 0.019080, -0.000002), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.R": {"rot": Quaternion(-0.305388, 0.937996, -0.059421, 0.152873), "pos": Vector3(0.609093, 0.026717, -1.432606), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.097241, 0.016500, 0.126274, 0.987080), "pos": Vector3(-0.000001, 0.012512, -0.000000), "scale": Vector3(1.000001, 1.000001, 1.000001)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.224861, 0.023275, 0.148986, 0.962652), "pos": Vector3(0.000001, 0.016664, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.022744, 0.014688, 0.315968, 0.948383), "pos": Vector3(0.000000, 0.019080, -0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.L": {"rot": Quaternion(0.380267, 0.909987, 0.148039, -0.073515), "pos": Vector3(0.734456, -0.085767, -1.409505), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.145652, 0.031514, -0.342097, 0.927773), "pos": Vector3(0.000000, 0.013585, -0.000001), "scale": Vector3(1.000001, 1.000001, 1.000001)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.158857, 0.029528, -0.159886, 0.973822), "pos": Vector3(-0.000000, 0.021753, -0.000000), "scale": Vector3(0.999999, 0.999999, 0.999999)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.244099, -0.002717, -0.303550, 0.921013), "pos": Vector3(-0.000000, 0.014574, 0.000001), "scale": Vector3(1.000001, 1.000001, 1.000001)},
	"DEF-lid.T.R": {"rot": Quaternion(0.794238, 0.429285, -0.160947, 0.398743), "pos": Vector3(0.611595, 0.078346, -1.456658), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.145649, -0.031513, 0.342084, 0.927778), "pos": Vector3(-0.000000, 0.013585, -0.000001), "scale": Vector3(1.000001, 1.000001, 1.000001)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.158856, -0.029529, 0.159894, 0.973821), "pos": Vector3(-0.000000, 0.021753, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.244100, 0.002720, 0.303543, 0.921015), "pos": Vector3(-0.000000, 0.014573, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.B.L": {"rot": Quaternion(0.723911, -0.398593, -0.500211, 0.258585), "pos": Vector3(-0.570316, 1.166009, 0.728592), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.087969, 0.029604, 0.163554, 0.982158), "pos": Vector3(-0.000001, 0.015502, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.B.R": {"rot": Quaternion(-0.091891, -0.751831, 0.227567, 0.611980), "pos": Vector3(-0.570316, 1.166009, 0.728592), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.087967, -0.029604, -0.163546, 0.982160), "pos": Vector3(0.000001, 0.015502, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.T.L": {"rot": Quaternion(0.601798, -0.362190, -0.598560, 0.385205), "pos": Vector3(-0.586415, 1.161564, 0.721089), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-lip.T.L.001": {"rot": Quaternion(-0.002949, -0.082348, 0.196980, 0.976939), "pos": Vector3(-0.000001, 0.016617, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.T.R": {"rot": Quaternion(-0.171715, -0.738403, 0.043477, 0.650680), "pos": Vector3(-0.586415, 1.161564, 0.721089), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-lip.T.R.001": {"rot": Quaternion(-0.002959, 0.082350, -0.196993, 0.976936), "pos": Vector3(0.000001, 0.016617, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose": {"rot": Quaternion(0.458974, 0.659407, -0.335022, 0.492224), "pos": Vector3(-0.664591, -1.366625, 0.091305), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-nose.001": {"rot": Quaternion(-0.148098, -0.000000, -0.000001, 0.988973), "pos": Vector3(0.000001, 0.021986, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.002": {"rot": Quaternion(0.730711, -0.610257, 0.283774, -0.114541), "pos": Vector3(0.619180, -0.064017, -1.311946), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-nose.003": {"rot": Quaternion(0.262787, 0.000000, -0.000000, 0.964854), "pos": Vector3(0.000001, 0.015604, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.004": {"rot": Quaternion(0.523725, 0.605650, -0.424554, 0.422676), "pos": Vector3(-0.600446, -1.359283, 0.087108), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-nose.L": {"rot": Quaternion(-0.023361, -0.176837, 0.035903, 0.983308), "pos": Vector3(-0.000001, 0.045921, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.L.001": {"rot": Quaternion(0.361171, 0.688689, 0.127661, 0.615602), "pos": Vector3(0.606856, -0.089604, -1.334420), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-nose.R": {"rot": Quaternion(-0.023361, 0.176837, -0.035902, 0.983308), "pos": Vector3(0.000000, 0.045920, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.R.001": {"rot": Quaternion(0.589885, 0.579641, 0.501763, 0.253545), "pos": Vector3(0.603629, -0.056794, -1.343846), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-palm.01.L": {"rot": Quaternion(-0.000551, 0.001838, -0.001183, 0.999997), "pos": Vector3(0.000078, -0.000063, -0.000029), "scale": Vector3(0.999842, 0.999842, 0.999842)},
	"DEF-palm.01.R": {"rot": Quaternion(-0.001869, -0.001457, -0.002672, 0.999994), "pos": Vector3(0.000102, -0.000153, -0.000095), "scale": Vector3(0.999876, 0.999876, 0.999876)},
	"DEF-palm.02.L": {"rot": Quaternion(-0.001897, 0.001537, -0.000983, 0.999997), "pos": Vector3(0.000047, -0.000097, -0.000059), "scale": Vector3(0.999976, 0.999976, 0.999976)},
	"DEF-palm.02.R": {"rot": Quaternion(-0.002511, -0.001107, -0.003885, 0.999989), "pos": Vector3(0.000155, -0.000113, -0.000119), "scale": Vector3(0.999930, 0.999930, 0.999930)},
	"DEF-palm.03.L": {"rot": Quaternion(-0.003128, 0.001265, -0.000482, 0.999994), "pos": Vector3(0.000019, -0.000125, -0.000082), "scale": Vector3(0.999741, 0.999741, 0.999741)},
	"DEF-palm.03.R": {"rot": Quaternion(-0.002777, -0.001035, -0.004933, 0.999983), "pos": Vector3(0.000217, -0.000071, -0.000120), "scale": Vector3(0.999492, 0.999492, 0.999492)},
	"DEF-palm.04.L": {"rot": Quaternion(-0.003675, 0.000947, -0.000739, 0.999993), "pos": Vector3(0.000011, -0.000152, -0.000099), "scale": Vector3(0.999360, 0.999360, 0.999360)},
	"DEF-palm.04.R": {"rot": Quaternion(-0.003549, -0.000768, -0.005096, 0.999980), "pos": Vector3(0.000256, -0.000028, -0.000168), "scale": Vector3(0.998671, 0.998671, 0.998671)},
	"DEF-pelvis.L": {"rot": Quaternion(0.606511, 0.486851, 0.485877, 0.398804), "pos": Vector3(0.126616, -0.251855, -0.882398), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-pelvis.R": {"rot": Quaternion(0.293205, 0.866127, 0.069363, 0.398803), "pos": Vector3(-0.379072, -0.358277, -0.765527), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-shin.L": {"rot": Quaternion(0.311095, -0.201045, 0.003986, 0.928862), "pos": Vector3(0.000001, 0.237225, -0.000000), "scale": Vector3(1.224139, 1.224139, 1.224139)},
	"DEF-shin.L.001": {"rot": Quaternion(-0.107026, 0.395690, -0.026885, 0.911730), "pos": Vector3(-0.001992, 0.202882, 0.005876), "scale": Vector3(1.126716, 1.126716, 1.126716)},
	"DEF-shin.R": {"rot": Quaternion(0.336987, 0.176944, -0.002753, 0.924729), "pos": Vector3(0.000001, 0.235722, -0.000000), "scale": Vector3(1.206686, 1.206686, 1.206686)},
	"DEF-shin.R.001": {"rot": Quaternion(-0.092750, -0.172229, 0.003600, 0.980674), "pos": Vector3(0.001750, 0.202999, 0.006462), "scale": Vector3(1.115537, 1.115537, 1.115537)},
	"DEF-shoulder.L": {"rot": Quaternion(0.427592, -0.346610, 0.547193, 0.630560), "pos": Vector3(-0.067056, -0.453369, -1.318313), "scale": Vector3(1.033883, 1.033883, 1.033883)},
	"DEF-shoulder.R": {"rot": Quaternion(-0.427592, 0.346610, 0.547193, 0.630560), "pos": Vector3(0.023520, 0.412272, -1.325264), "scale": Vector3(1.033883, 1.033883, 1.033883)},
	"DEF-spine": {"rot": Quaternion(0.130992, 0.186689, 0.724153, 0.650839), "pos": Vector3(-0.009373, 0.055755, 0.292280), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-spine.001": {"rot": Quaternion(-0.142777, -0.010795, -0.047982, 0.988532), "pos": Vector3(0.000001, 0.161688, -0.000000), "scale": Vector3(0.999999, 0.999999, 0.999999)},
	"DEF-spine.002": {"rot": Quaternion(-0.209873, -0.035772, 0.019643, 0.976876), "pos": Vector3(-0.000001, 0.190396, 0.000001), "scale": Vector3(1.012721, 1.012721, 1.012721)},
	"DEF-spine.003": {"rot": Quaternion(0.179340, -0.046833, -0.052096, 0.981290), "pos": Vector3(0.000797, 0.125546, 0.005493), "scale": Vector3(0.999228, 0.999228, 0.999228)},
	"DEF-spine.004": {"rot": Quaternion(-0.081010, -0.008181, 0.152897, 0.984882), "pos": Vector3(0.000144, 0.108645, 0.001876), "scale": Vector3(0.997746, 0.997746, 0.997746)},
	"DEF-spine.005": {"rot": Quaternion(-0.044280, -0.060672, 0.006776, 0.997152), "pos": Vector3(-0.000517, 0.099907, -0.002989), "scale": Vector3(1.003491, 1.003491, 1.003491)},
	"DEF-spine.006": {"rot": Quaternion(0.086303, -0.008144, -0.104762, 0.990712), "pos": Vector3(0.000468, 0.107403, 0.001590), "scale": Vector3(0.990933, 0.990933, 0.990933)},
	"DEF-teeth.B": {"rot": Quaternion(-0.390449, -0.578775, 0.460519, 0.548171), "pos": Vector3(-0.568598, 0.072783, -1.310062), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-teeth.T": {"rot": Quaternion(-0.390449, -0.578775, 0.460519, 0.548171), "pos": Vector3(-0.593681, 0.073854, -1.328922), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-temple.L": {"rot": Quaternion(0.621243, 0.506320, -0.450448, 0.393439), "pos": Vector3(-0.720831, -1.432082, -0.045229), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-temple.R": {"rot": Quaternion(0.511954, 0.595196, -0.528341, 0.323266), "pos": Vector3(-0.698642, -1.497031, 0.180319), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-thigh.L": {"rot": Quaternion(0.982172, 0.022702, -0.002217, 0.186598), "pos": Vector3(0.079649, 0.075818, 0.019652), "scale": Vector3(0.896546, 0.896546, 0.896546)},
	"DEF-thigh.L.001": {"rot": Quaternion(-0.000000, -0.225984, -0.000000, 0.974131), "pos": Vector3(-0.000001, 0.237226, 0.000001), "scale": Vector3(0.999999, 0.999999, 0.999999)},
	"DEF-thigh.R": {"rot": Quaternion(0.953195, -0.204714, 0.114516, 0.190784), "pos": Vector3(-0.079649, 0.075817, 0.019653), "scale": Vector3(0.902267, 0.902267, 0.902267)},
	"DEF-thigh.R.001": {"rot": Quaternion(0.000001, 0.203462, -0.000000, 0.979083), "pos": Vector3(-0.000000, 0.235722, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.01.L": {"rot": Quaternion(-0.063869, 0.710125, 0.169475, 0.680384), "pos": Vector3(0.001071, -0.001031, 0.012953), "scale": Vector3(0.999875, 0.999875, 0.999875)},
	"DEF-thumb.01.R": {"rot": Quaternion(-0.066698, -0.710084, -0.170787, 0.679827), "pos": Vector3(-0.000881, -0.001106, 0.012883), "scale": Vector3(0.998902, 0.998902, 0.998902)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.195418, 0.007236, -0.029298, 0.980256), "pos": Vector3(0.000097, 0.081140, -0.000011), "scale": Vector3(0.999889, 0.999889, 0.999889)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.193455, -0.006647, 0.029532, 0.980642), "pos": Vector3(-0.000157, 0.081166, -0.000187), "scale": Vector3(0.999485, 0.999485, 0.999485)},
	"DEF-thumb.03.L": {"rot": Quaternion(0.057750, -0.018705, -0.019182, 0.997972), "pos": Vector3(-0.000005, 0.029417, 0.000016), "scale": Vector3(0.999996, 0.999996, 0.999996)},
	"DEF-thumb.03.R": {"rot": Quaternion(0.058263, 0.018370, 0.019091, 0.997950), "pos": Vector3(-0.000009, 0.029458, 0.000071), "scale": Vector3(0.999995, 0.999995, 0.999995)},
	"DEF-toe.L": {"rot": Quaternion(-0.106019, 0.990864, -0.083355, 0.000125), "pos": Vector3(-0.026673, 0.084518, 0.038425), "scale": Vector3(1.018195, 1.018195, 1.018195)},
	"DEF-toe.R": {"rot": Quaternion(0.065681, 0.995148, -0.071343, 0.016649), "pos": Vector3(0.035818, 0.089291, 0.034120), "scale": Vector3(0.988869, 0.988869, 0.988869)},
	"DEF-tongue": {"rot": Quaternion(0.360815, -0.707723, -0.214912, 0.568115), "pos": Vector3(-0.573464, 1.179706, 0.744067), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-tongue.001": {"rot": Quaternion(-0.185164, -0.000000, 0.000000, 0.982708), "pos": Vector3(-0.000000, 0.019861, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-tongue.002": {"rot": Quaternion(-0.360017, -0.000000, 0.000000, 0.932946), "pos": Vector3(-0.000000, 0.026375, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-upper_arm.L": {"rot": Quaternion(0.104340, 0.478333, -0.499378, 0.714796), "pos": Vector3(0.131627, 0.194270, 0.041422), "scale": Vector3(0.991552, 0.991552, 0.991552)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(0.001239, 0.191955, -0.000310, 0.981403), "pos": Vector3(0.000190, 0.132168, 0.000361), "scale": Vector3(0.999905, 0.999905, 0.999905)},
	"DEF-upper_arm.R": {"rot": Quaternion(0.048392, -0.507721, 0.401550, 0.760681), "pos": Vector3(-0.113116, 0.223849, 0.024790), "scale": Vector3(0.991760, 0.991760, 0.991760)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(0.000351, -0.147299, 0.000601, 0.989092), "pos": Vector3(-0.000190, 0.127925, -0.000173), "scale": Vector3(0.999993, 0.999993, 0.999993)},
	"breast.L.002": {"rot": Quaternion(0.141074, 0.035071, 0.122047, 0.981821), "pos": Vector3(0.000044, 0.050581, -0.000044), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.L.004": {"rot": Quaternion(0.283423, 0.222429, 0.782003, 0.508594), "pos": Vector3(0.401774, 0.001570, -1.180420), "scale": Vector3(1.033883, 1.033883, 1.033883)},
	"breast.R.002": {"rot": Quaternion(0.141074, -0.035071, -0.122047, 0.981821), "pos": Vector3(0.000028, 0.050689, 0.000056), "scale": Vector3(0.999999, 0.999999, 0.999999)},
	"breast.R.004": {"rot": Quaternion(0.151661, 0.334085, 0.445636, 0.816575), "pos": Vector3(0.229920, 0.164879, -1.202530), "scale": Vector3(1.033882, 1.033882, 1.033882)},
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
