extends RefCounted
## Menu V2 pose: ass — NOVA POSE (reverse cowgirl / cavalgada reversa).
##
## Definicao (Lucas, 2026-12-09 23:52, autorizou definir a forma):
## masculino deitado de costas (supino, rig.006/sam), peca para cima;
## ela sentada na peca de costas para ele (reverse cowgirl), tronco ereto,
## quicando na vertical a 0,6 Hz. Referencias: V30 atos 2 e 4 (vaginal por
## tras, 0,62 Hz e 1,20 Hz), V15 (POV traseiro) e a ride como base.
##
## Construcao (Blender-first, por transformacao rigida dos deltas):
## - ELA: ride (rig.002, be832c2, PC-confirmada, cavalgada ereta) rodada
##   180 graus em torno da vertical (Godot Y) pela pelve dela — a pelve
##   fica no lugar, o tronco/cabeca/pernas invertem o lado. O rig.001 da
##   ride (43ed801) NAO serve de base: e uma pose reclinada/deitada
##   (pelve y=0,082, tronco ~55-70 graus, maos abaixo do chao), nao uma
##   cavalgada sentada ereta — verificado por render (newass_rig001_*).
##   A rotacao vai no osso 'root' (o no ArmatureHibana nao e osso setavel).
## - ELE: cum supino (rig.006/sam, SCALE=1.0), pelve alinhada sob a dela
##   e levantada +0,200 m (padrao amazon, be832c2) para a peca conectar;
##   coxas inclinadas ~14,7 graus para os pes ficarem no chao.
## - PECA: vertical (+Y), base na pelve dele (8,6 mm), ponta dentro dela
##   (52,8 mm abaixo do centro da pelve dela). PIECE_THRUST=false (a peca
##   e estatica, presa a ele; ela quica sobre ela).
##
## Medido no palco (FK, Godot): pelve dela (0,008; 0,428; 0,011), cabeca
## dela (0,467; 0,781; -0,013); pelve dele (0,008; 0,224; 0,011); base da
## peca (0,012; 0,222; 0,019), ponta (0,013; 0,376; 0,019), haste 0,154 m
## vertical. Ciclo 0,6 Hz (40 frames a 24 fps), canais da ride.
## D-ASS-1 (lamina do vestido) preservado: o repeso da saia (1598fdd) nao
## foi tocado; o tronco ereto reduz o drapeado que causava a lamina.
## Limites conhecidos: a cabeca/ombros dele sobem com a pelve (a cabeca e
## removida em runtime, escala 0,001, entao nao aparece); os canais sao os
## da ride (rig.002) e devem ser re-derivados do ciclo rig.001 como
## follow-up (mesmo pendencia da ride, RIGFIX_RIDE_REPORT §6).

const POSE_ID := "ass"
const POSE_NAME := "Ass (traseira)"
const PRIMARY_ZONE := "vaginal"
const CHARACTER := "hibana"

## Frames de foco no hibana_ass.blend (um ciclo fundamental de 40 frames).
const FOCUS_START := 60
const FOCUS_END := 100
const CYCLE_FRAMES := 40
const CYCLE_FPS := 24.0
const CYCLE_HZ := 0.6
const CYCLE_PERIOD := 1.0 / CYCLE_HZ

## Enquadramento da estacao traseira (mesmo da "rear" legada e do ride):
## base 6, zoom 1,00, reach 0,60, altura 0,10, chao 0,10, push 0,090,
## pull 0,50, shift 0,03, de costas. Reusado do ride — nao medido no ass.
const FRAMING := {"base": 6, "zoom": 1.0, "reach": 0.60, "height": 0.10, "floor": 0.10, "push": 0.090, "pull": 0.50, "shift": 0.03, "face": "back", "pose": "rear"}

const PENIS_PATH := "res://assets/penis_hibana.glb"
const LINEART_PATH := "res://assets/hibana_lineart.glb"
## Chave da ancora vaginal em adult_interaction.HIBANA_ANCHORS.
const ANCHOR_KIND := "vaginal"
## A peca nao tem vaivem nesta pose (estatica no source, acao ate f50).
const PIECE_THRUST := false

## Canais de movimento. Cada canal: osso do esqueleto Godot, amplitude de
## rotacao (radianos, por eixo) e de translacao (metros, por eixo), e a
## fase de pico (em ciclos, 0-1) de cada eixo, medida a partir do inicio
## do ciclo (frame 60). O valor de um eixo e amp * cos(TAU * (fase - pico)):
## maximo na fase de pico medida, minimo meio ciclo depois.
## CORRIGIDO (2026-12-09): os valores sao DESVIOS LOCAIS em relacao a
## postura base (frame 80), ajustados por serie de Fourier de 2 harmonicos
## aos locais medidos no Blender a cada 2 frames no foco (60-100). Antes
## eram faixas GLOBAIS aplicadas como offsets locais — o que duplicava o
## movimento do pai e deixava de fora os ossos que realmente se movem. A
## ass tem DOIS picos por ciclo (fases 0 e 0,375), por isso um unico cosseno
## nao basta (residuo ate 74,6 mm / 20,2 deg na coluna); o 2o harmonico
## (amp2/peak2) captura o segundo pico (residuo <= 4,8 deg na maioria,
## exceto coluna 36,5 mm e DEF-spine.002 10,0 deg). Os canais cobrem todos
## os ossos com desvio local >3 deg ou >5 mm (21 ossos).
## Canais de movimento no QUADRO ABSOLUTO (convertidos do quadro delta):
## rotacao por transferencia direta; posicao por conjugacao D . Off . D^-1
## (D = inv(Mbake) . G_rest). Ver convert_channels.py (hibrido).
const CHANNELS := [
	{
		"bone": "DEF-spine", "label": "DEF-spine",
		"amp_rot": Vector3(0.120070, 0.000000, 0.000000),
		"peak_rot": Vector3(1.000000, 0.500000, 0.500000),
		"amp_pos": Vector3(0.015944, 0.051804, 0.003575),
		"peak_pos": Vector3(0.491955, 0.000996, 0.503226),
	},
	{
		"bone": "DEF-spine.002", "label": "DEF-spine.002",
		"amp_rot": Vector3(0.032120, 0.047880, 0.026760),
		"peak_rot": Vector3(0.591000, 0.613000, 0.631000),
		"amp_pos": Vector3(0.000001, 0.000002, 0.000001),
		"peak_pos": Vector3(0.637715, 0.089079, 0.588622),
	},
]

## Fase do ciclo (0-1) para o tempo t em segundos.
func cycle_phase(t: float) -> float:
	return fposmod(t * CYCLE_HZ, 1.0)

## Fase da postura base (frame 80, meio do foco 60-100) dentro do ciclo.
## Os canais sao desvios em relacao a base: em cycle_phase == BASE_PHASE o
## desvio tem de ser zero, senao a base seria contada duas vezes.
const BASE_PHASE := 0.5

func _chan(phase: float, amp: float, peak: float) -> float:
	return amp * cos(TAU * (phase - peak))

## 2o harmonico do ciclo (V-VAL-17b): periodo 0,5 de fase.
func _chan2(phase: float, amp: float, peak: float) -> float:
	return amp * cos(TAU * 2.0 * (phase - peak))

func _chan_dev(phase: float, amp: float, peak: float) -> float:
	return _chan(phase, amp, peak) - _chan(BASE_PHASE, amp, peak)

## 2o harmonico (dois picos por ciclo): o dobro da frequencia.
func _chan2_dev(phase: float, amp: float, peak: float) -> float:
	return amp * cos(2.0 * TAU * (phase - peak)) - amp * cos(2.0 * TAU * (BASE_PHASE - peak))
## 3o harmonico (o pulso da ass nao e senoidal: um pulso agudo +
## repouso por ciclo; o 3o harmonico tira o residuo da coluna Z
## de 40 mm para ~12 mm).
func _chan3_dev(phase: float, amp: float, peak: float) -> float:
	return amp * cos(3.0 * TAU * (phase - peak)) - amp * cos(3.0 * TAU * (BASE_PHASE - peak))


## Amostra do movimento no tempo t (segundos): {nome do osso: {"rot": Vector3
## (radianos), "pos": Vector3 (metros)}}. Offsets em torno da pose base,
## no espaco do esqueleto. O integrador aplica com
## Skeleton3D.set_bone_pose_rotation/position (ou soma ao pose do Active Body).
func sample(t: float) -> Dictionary:
	var phase: float = cycle_phase(t)
	var out: Dictionary = {}
	for ch in CHANNELS:
		var rot := Vector3(
			_chan_dev(phase, ch["amp_rot"].x, ch["peak_rot"].x),
			_chan_dev(phase, ch["amp_rot"].y, ch["peak_rot"].y),
			_chan_dev(phase, ch["amp_rot"].z, ch["peak_rot"].z)
		)
		var pos := Vector3(
			_chan_dev(phase, ch["amp_pos"].x, ch["peak_pos"].x),
			_chan_dev(phase, ch["amp_pos"].y, ch["peak_pos"].y),
			_chan_dev(phase, ch["amp_pos"].z, ch["peak_pos"].z)
		)
		var scale := Vector3(
			1.0 + _chan_dev(phase, ch.get("amp_scale", Vector3.ZERO).x, ch.get("peak_scale", Vector3(0.5, 0.5, 0.5)).x),
			1.0 + _chan_dev(phase, ch.get("amp_scale", Vector3.ZERO).y, ch.get("peak_scale", Vector3(0.5, 0.5, 0.5)).y),
			1.0 + _chan_dev(phase, ch.get("amp_scale", Vector3.ZERO).z, ch.get("peak_scale", Vector3(0.5, 0.5, 0.5)).z)
		)
		out[ch["bone"]] = {"rot": rot, "pos": pos, "scale": scale}
	return out

## Ossos dirigidos por esta pose, na ordem dos canais.
func bone_names() -> Array:
	var out: Array = []
	for ch in CHANNELS:
		out.append(ch["bone"])
	return out

## A peca tem vaivem nesta pose? Nao — estatica no source.
func piece_thrust() -> bool:
	return PIECE_THRUST

## A peca nova (agente 2) ja esta no projeto?
func penis_available() -> bool:
	return ResourceLoader.exists(PENIS_PATH)

## A lineart bakada (agente 3) ja esta no projeto?
func lineart_available() -> bool:
	return ResourceLoader.exists(LINEART_PATH)

## Postura base medida no Blender (frame 80, meio do foco 60-100),
## Delta sobre o repouso do GLB (tentativa delta): a malha do GLB e a forma do frame 2; a pose absoluta aplicava a deformacao duas vezes.
## no espaco do esqueleto Godot (rot como Quaternion, pos como Vector3).
## Conversao CORRIGIDA: local = G[pai Godot]^-1 * G[osso], com o offset
## de cena removido so por translacao e a raiz Godot em repouso como pai
## do DEF-spine; um unico frame (nao media) para a hierarquia ficar
## consistente; ordem (w,x,y,z) do construtor mathutils corrigida.
## O palco aplica antes do movimento; o movimento (sample) soma POR CIMA
## desta postura (nao por cima da T-pose).
## Postura base ABSOLUTA (metodo bind): locais absolutos do Blender
## (frame da pose) sobre a malha de bind do GLB novo; 229 ossos
## (177 DEF + 4 breast + ORG/MCH ancestrais da cadeia Blender; ass: +root).
const BASE_POSE := {
	"DEF-ass.L": {"rot": Quaternion(0.477207, -0.645700, -0.463525, 0.374819), "pos": Vector3(-0.026575, 0.701830, 0.165024), "scale": Vector3(0.931096, 0.920720, 0.930749)},
	"DEF-ass.R": {"rot": Quaternion(-0.543304, -0.306443, 0.581800, 0.521941), "pos": Vector3(0.192336, 0.656744, -0.144856), "scale": Vector3(0.929722, 0.922630, 0.930231)},
	"DEF-breast.L": {"rot": Quaternion(-0.390634, -0.601588, 0.423166, 0.553559), "pos": Vector3(-0.211236, 0.235885, -0.723224), "scale": Vector3(0.999740, 1.000370, 0.999889)},
	"DEF-breast.R": {"rot": Quaternion(-0.366608, -0.595955, 0.443166, 0.560393), "pos": Vector3(-0.449348, 0.423206, -0.633605), "scale": Vector3(0.999725, 1.000370, 0.999905)},
	"DEF-brow.B.L": {"rot": Quaternion(0.696052, 0.652525, 0.268773, 0.132228), "pos": Vector3(0.586141, -0.884527, -0.157851), "scale": Vector3(0.999995, 1.000010, 0.999996)},
	"DEF-brow.B.L.001": {"rot": Quaternion(-0.229547, 0.003132, 0.013939, 0.973193), "pos": Vector3(-0.000995, 0.030499, -0.001254), "scale": Vector3(1.000004, 0.999993, 1.000001)},
	"DEF-brow.B.L.002": {"rot": Quaternion(-0.258750, 0.007959, 0.051256, 0.964551), "pos": Vector3(-0.000893, 0.032147, -0.000791), "scale": Vector3(1.000001, 0.999997, 1.000001)},
	"DEF-brow.B.L.003": {"rot": Quaternion(-0.197359, 0.004239, 0.070548, 0.977780), "pos": Vector3(-0.000423, 0.018589, 0.000344), "scale": Vector3(0.999999, 1.000002, 0.999999)},
	"DEF-brow.B.L.004": {"rot": Quaternion(0.381496, -0.054803, 0.881181, 0.273819), "pos": Vector3(0.619661, -0.912476, -0.078766), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R": {"rot": Quaternion(-0.294935, 0.226931, -0.661178, 0.651429), "pos": Vector3(0.607027, -0.896021, 0.066602), "scale": Vector3(0.999998, 1.000004, 0.999998)},
	"DEF-brow.B.R.001": {"rot": Quaternion(-0.229544, -0.003131, -0.013937, 0.973193), "pos": Vector3(0.001099, 0.030329, -0.001230), "scale": Vector3(1.000003, 0.999995, 1.000002)},
	"DEF-brow.B.R.002": {"rot": Quaternion(-0.258748, -0.007962, -0.051268, 0.964551), "pos": Vector3(0.001031, 0.032040, -0.000933), "scale": Vector3(0.999999, 1.000001, 1.000000)},
	"DEF-brow.B.R.003": {"rot": Quaternion(-0.197358, -0.004237, -0.070538, 0.977781), "pos": Vector3(0.000490, 0.018649, 0.000242), "scale": Vector3(0.999996, 1.000008, 0.999997)},
	"DEF-brow.B.R.004": {"rot": Quaternion(0.913459, -0.287704, 0.285979, 0.032169), "pos": Vector3(0.625166, -0.915506, -0.019594), "scale": Vector3(0.999998, 1.000003, 0.999998)},
	"DEF-brow.T.L": {"rot": Quaternion(0.102747, 0.411488, -0.316092, 0.848649), "pos": Vector3(0.556070, -0.899247, -0.159278), "scale": Vector3(1.000000, 0.999999, 1.000001)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.630504, 0.052433, -0.586202, 0.506045), "pos": Vector3(0.590866, -0.846125, -0.163868), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.220142, -0.002708, 0.256121, 0.941240), "pos": Vector3(0.002032, 0.081296, 0.005228), "scale": Vector3(1.000000, 1.000000, 0.999999)},
	"DEF-brow.T.L.003": {"rot": Quaternion(0.852976, -0.397033, -0.297129, 0.162819), "pos": Vector3(0.645444, -0.908983, -0.078685), "scale": Vector3(1.000001, 0.999999, 1.000001)},
	"DEF-brow.T.R": {"rot": Quaternion(0.327053, 0.886336, -0.085367, 0.316475), "pos": Vector3(0.577548, -0.911068, 0.071536), "scale": Vector3(1.000001, 0.999997, 1.000001)},
	"DEF-brow.T.R.001": {"rot": Quaternion(0.529360, 0.541508, -0.652653, -0.024319), "pos": Vector3(0.613179, -0.858404, 0.075904), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.220139, 0.002709, -0.256119, 0.941241), "pos": Vector3(-0.002141, 0.081122, 0.005592), "scale": Vector3(0.999999, 1.000003, 0.999998)},
	"DEF-brow.T.R.003": {"rot": Quaternion(0.198048, 0.171740, -0.866283, -0.425247), "pos": Vector3(0.650559, -0.911798, -0.023710), "scale": Vector3(1.000001, 0.999998, 1.000001)},
	"DEF-cheek.B.L": {"rot": Quaternion(-0.477060, 0.532229, -0.078739, 0.694943), "pos": Vector3(0.552344, -1.015405, -0.079852), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.652892, 0.000207, 0.079146, 0.753305), "pos": Vector3(-0.003730, 0.106690, 0.004138), "scale": Vector3(0.999998, 1.000005, 0.999997)},
	"DEF-cheek.B.R": {"rot": Quaternion(0.149313, 0.713448, 0.504366, 0.462939), "pos": Vector3(0.558071, -1.018557, -0.018311), "scale": Vector3(0.999999, 1.000001, 1.000000)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.652892, -0.000207, -0.079145, 0.753305), "pos": Vector3(0.003720, 0.106726, 0.004766), "scale": Vector3(0.999998, 1.000004, 0.999997)},
	"DEF-cheek.T.L": {"rot": Quaternion(0.172225, -0.184282, -0.966529, 0.046905), "pos": Vector3(0.556070, -0.899247, -0.159278), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.367915, 0.008668, 0.499027, 0.784561), "pos": Vector3(-0.000776, 0.073392, -0.003439), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.T.R": {"rot": Quaternion(0.936061, 0.039309, -0.255319, -0.238864), "pos": Vector3(0.577548, -0.911068, 0.071536), "scale": Vector3(1.000000, 1.000001, 0.999999)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.367915, -0.008667, -0.499027, 0.784561), "pos": Vector3(0.000707, 0.073627, -0.003188), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-chin": {"rot": Quaternion(-0.238431, -0.392912, -0.624805, 0.631181), "pos": Vector3(0.502310, 0.815969, 0.688133), "scale": Vector3(0.999996, 1.000007, 0.999997)},
	"DEF-chin.001": {"rot": Quaternion(-0.531579, -0.000000, 0.000000, 0.847009), "pos": Vector3(-0.000053, 0.019833, 0.001352), "scale": Vector3(1.000006, 0.999997, 0.999997)},
	"DEF-chin.L": {"rot": Quaternion(-0.487964, 0.002501, 0.271544, 0.829547), "pos": Vector3(0.003005, 0.086640, -0.003342), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-chin.R": {"rot": Quaternion(-0.487964, -0.002501, -0.271545, 0.829547), "pos": Vector3(-0.002957, 0.086964, -0.003040), "scale": Vector3(1.000001, 1.000000, 1.000000)},
	"DEF-ear.L": {"rot": Quaternion(0.089274, 0.717157, -0.295488, 0.624822), "pos": Vector3(0.429935, -0.807302, -0.268316), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L.001": {"rot": Quaternion(-0.298305, 0.777240, -0.083768, 0.547627), "pos": Vector3(0.447443, -0.771886, -0.280216), "scale": Vector3(1.000000, 0.999999, 1.000001)},
	"DEF-ear.L.002": {"rot": Quaternion(0.787132, -0.510872, -0.300891, -0.169993), "pos": Vector3(0.436257, -0.747206, -0.292548), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L.003": {"rot": Quaternion(-0.535837, 0.003536, -0.193027, 0.821953), "pos": Vector3(0.001137, 0.035476, 0.000177), "scale": Vector3(0.999997, 1.000005, 0.999998)},
	"DEF-ear.L.004": {"rot": Quaternion(0.664017, 0.288181, -0.517674, 0.456121), "pos": Vector3(0.407483, -0.793986, -0.276740), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-ear.R": {"rot": Quaternion(0.403817, 0.639189, -0.194848, 0.624823), "pos": Vector3(0.475768, -0.960323, 0.169920), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R.001": {"rot": Quaternion(0.221183, 0.584185, 0.193591, 0.756524), "pos": Vector3(0.504727, -0.932758, 0.180479), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-ear.R.002": {"rot": Quaternion(0.180031, -0.225675, -0.733174, -0.615723), "pos": Vector3(0.503661, -0.907319, 0.196083), "scale": Vector3(0.999999, 1.000002, 0.999999)},
	"DEF-ear.R.003": {"rot": Quaternion(-0.535838, -0.003537, 0.193026, 0.821953), "pos": Vector3(-0.000985, 0.035357, -0.000014), "scale": Vector3(0.999999, 1.000004, 0.999996)},
	"DEF-ear.R.004": {"rot": Quaternion(0.528891, 0.425159, -0.723964, 0.124062), "pos": Vector3(0.460096, -0.942117, 0.183080), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye.L": {"rot": Quaternion(-0.216471, -0.232682, 0.713159, 0.624822), "pos": Vector3(-0.578451, -0.205487, -0.895041), "scale": Vector3(1.000000, 0.999999, 1.000001)},
	"DEF-eye.R": {"rot": Quaternion(-0.291233, -0.252839, 0.678862, 0.624822), "pos": Vector3(-0.564744, -0.144828, -0.977513), "scale": Vector3(1.000001, 1.000001, 1.000000)},
	"DEF-eye_iris.L": {"rot": Quaternion(0.000000, -0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000135, 0.033889, -0.003044), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-eye_iris.R": {"rot": Quaternion(-0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(0.000186, 0.033893, -0.003032), "scale": Vector3(0.999999, 1.000000, 1.000000)},
	"DEF-eye_master.L": {"rot": Quaternion(-0.205604, -0.245541, 0.712063, 0.624822), "pos": Vector3(-0.568608, -0.227457, -0.896034), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_master.R": {"rot": Quaternion(-0.302491, -0.242452, 0.677728, 0.624821), "pos": Vector3(-0.570642, -0.114542, -0.978106), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.128512, -0.012000, -0.044916, 0.990618), "pos": Vector3(0.002710, 0.070288, 0.001156), "scale": Vector3(1.000000, 0.999999, 0.999999)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.128513, 0.012000, 0.044915, 0.990618), "pos": Vector3(0.003914, 0.070827, -0.006006), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-f_index.02.L": {"rot": Quaternion(0.111573, 0.001199, -0.015073, 0.993641), "pos": Vector3(0.001880, 0.050681, -0.000393), "scale": Vector3(1.000000, 1.001466, 0.998536)},
	"DEF-f_index.02.R": {"rot": Quaternion(-0.129237, -0.004590, 0.014417, 0.991498), "pos": Vector3(0.001677, 0.048418, -0.003641), "scale": Vector3(1.000000, 0.999998, 1.000000)},
	"DEF-f_index.03.L": {"rot": Quaternion(0.230330, 0.009482, 0.007008, 0.973041), "pos": Vector3(0.000595, 0.027873, -0.000591), "scale": Vector3(1.000006, 1.003646, 0.996361)},
	"DEF-f_index.03.R": {"rot": Quaternion(-0.007834, -0.007365, -0.008968, 0.999902), "pos": Vector3(0.001194, 0.027849, -0.002343), "scale": Vector3(1.000000, 0.999997, 1.000000)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.063700, -0.070811, 0.057247, 0.993806), "pos": Vector3(0.003806, 0.072177, -0.000491), "scale": Vector3(0.999999, 0.999999, 1.000000)},
	"DEF-f_middle.01.R": {"rot": Quaternion(0.063701, 0.070811, -0.057248, 0.993806), "pos": Vector3(0.002498, 0.069626, -0.006201), "scale": Vector3(0.999999, 1.000001, 1.000000)},
	"DEF-f_middle.02.L": {"rot": Quaternion(0.128646, 0.025115, -0.027891, 0.990980), "pos": Vector3(0.002101, 0.060023, -0.000253), "scale": Vector3(1.000000, 1.000929, 0.999075)},
	"DEF-f_middle.02.R": {"rot": Quaternion(-0.112145, -0.031156, 0.021046, 0.992980), "pos": Vector3(0.002927, 0.058312, -0.004415), "scale": Vector3(1.000001, 0.999998, 1.000000)},
	"DEF-f_middle.03.L": {"rot": Quaternion(0.221062, -0.025517, 0.009898, 0.974876), "pos": Vector3(0.000398, 0.025088, -0.000406), "scale": Vector3(1.000021, 1.003101, 0.996885)},
	"DEF-f_middle.03.R": {"rot": Quaternion(-0.017632, 0.027135, -0.003598, 0.999470), "pos": Vector3(0.001275, 0.025221, -0.002064), "scale": Vector3(1.000000, 1.000001, 0.999999)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(0.032004, -0.063840, 0.147957, 0.986412), "pos": Vector3(0.004594, 0.074546, -0.001055), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(0.032005, 0.063841, -0.147957, 0.986412), "pos": Vector3(0.000872, 0.069554, -0.004987), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(0.119286, -0.029264, 0.050610, 0.991137), "pos": Vector3(0.001499, 0.044312, -0.000021), "scale": Vector3(1.000001, 1.000613, 0.999389)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(-0.121126, 0.039979, -0.042275, 0.990930), "pos": Vector3(0.002228, 0.043361, -0.003384), "scale": Vector3(1.000000, 0.999993, 1.000000)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(0.212477, -0.030573, 0.021516, 0.976451), "pos": Vector3(0.000126, 0.019573, 0.000041), "scale": Vector3(1.000173, 1.002433, 0.997403)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(-0.026354, 0.034491, -0.013980, 0.998960), "pos": Vector3(0.001306, 0.020180, -0.001512), "scale": Vector3(1.000000, 1.000009, 1.000000)},
	"DEF-f_ring.01.L": {"rot": Quaternion(0.041020, -0.007550, 0.118805, 0.992041), "pos": Vector3(0.004405, 0.073927, -0.001320), "scale": Vector3(0.999999, 0.999999, 1.000000)},
	"DEF-f_ring.01.R": {"rot": Quaternion(0.041020, 0.007550, -0.118805, 0.992041), "pos": Vector3(0.001932, 0.069763, -0.005313), "scale": Vector3(1.000000, 0.999998, 1.000000)},
	"DEF-f_ring.02.L": {"rot": Quaternion(0.119550, -0.000565, 0.006798, 0.992805), "pos": Vector3(0.002110, 0.060210, 0.000016), "scale": Vector3(1.000001, 1.000510, 0.999492)},
	"DEF-f_ring.02.R": {"rot": Quaternion(-0.121369, 0.001798, -0.006544, 0.992584), "pos": Vector3(0.003011, 0.059036, -0.004676), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-f_ring.03.L": {"rot": Quaternion(0.221931, -0.061532, 0.018832, 0.972937), "pos": Vector3(0.000318, 0.023688, -0.000141), "scale": Vector3(1.000209, 1.002754, 0.997043)},
	"DEF-f_ring.03.R": {"rot": Quaternion(-0.016412, 0.064039, -0.003847, 0.997805), "pos": Vector3(0.001393, 0.024251, -0.001926), "scale": Vector3(1.000000, 1.000002, 1.000000)},
	"DEF-foot.L": {"rot": Quaternion(0.885443, -0.148134, -0.082152, -0.432780), "pos": Vector3(-0.000741, 0.255816, 0.000192), "scale": Vector3(0.898046, 1.003421, 1.150207)},
	"DEF-foot.R": {"rot": Quaternion(0.854578, 0.213935, -0.066671, -0.468491), "pos": Vector3(0.001086, 0.256065, 0.000200), "scale": Vector3(0.973734, 0.974187, 1.088919)},
	"DEF-forearm.L": {"rot": Quaternion(0.659819, -0.000970, 0.011405, 0.751337), "pos": Vector3(0.000782, 0.123759, -0.000174), "scale": Vector3(0.950278, 0.819650, 1.306764)},
	"DEF-forearm.L.001": {"rot": Quaternion(0.006771, -0.219566, 0.000493, 0.975574), "pos": Vector3(-0.000119, 0.087230, -0.004269), "scale": Vector3(1.042136, 0.998088, 0.958005)},
	"DEF-forearm.R": {"rot": Quaternion(0.685022, -0.009598, 0.001528, 0.728458), "pos": Vector3(-0.000422, 0.123256, 0.000657), "scale": Vector3(0.948831, 0.795222, 1.338081)},
	"DEF-forearm.R.001": {"rot": Quaternion(0.010500, -0.054846, -0.002562, 0.998436), "pos": Vector3(0.000292, 0.088475, -0.001142), "scale": Vector3(1.037318, 1.037318, 1.037318)},
	"DEF-forehead.L": {"rot": Quaternion(0.939541, -0.331979, -0.072332, 0.042676), "pos": Vector3(0.667784, -0.874818, -0.083391), "scale": Vector3(1.000001, 1.000001, 1.000001)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.942878, -0.267275, -0.190370, 0.057479), "pos": Vector3(0.655217, -0.859836, -0.124032), "scale": Vector3(1.000006, 0.999989, 1.000006)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.811786, -0.349465, -0.453151, -0.116325), "pos": Vector3(0.611088, -0.819743, -0.167743), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-forehead.R": {"rot": Quaternion(-0.029816, 0.062674, -0.938641, -0.337841), "pos": Vector3(0.673760, -0.878107, -0.019179), "scale": Vector3(0.999999, 1.000002, 0.999999)},
	"DEF-forehead.R.001": {"rot": Quaternion(0.090718, 0.083366, -0.951739, -0.281093), "pos": Vector3(0.669028, -0.867438, 0.024386), "scale": Vector3(1.000004, 0.999993, 1.000004)},
	"DEF-forehead.R.002": {"rot": Quaternion(0.359437, -0.103819, -0.854125, -0.361244), "pos": Vector3(0.634060, -0.832386, 0.079131), "scale": Vector3(1.000001, 0.999999, 1.000001)},
	"DEF-hand.L": {"rot": Quaternion(-0.164730, -0.215116, -0.236000, 0.933217), "pos": Vector3(-0.002027, 0.087334, -0.005195), "scale": Vector3(0.995298, 0.995298, 0.995298)},
	"DEF-hand.R": {"rot": Quaternion(0.106997, -0.057915, -0.584506, 0.802216), "pos": Vector3(-0.000375, 0.085278, -0.002890), "scale": Vector3(1.029580, 1.029580, 1.029580)},
	"DEF-jaw": {"rot": Quaternion(-0.024454, -0.571816, -0.466676, 0.674272), "pos": Vector3(0.465181, 0.778124, 0.655305), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw.L": {"rot": Quaternion(0.297016, -0.797583, 0.117077, 0.511796), "pos": Vector3(0.504514, 0.599154, 0.680229), "scale": Vector3(1.000000, 1.000002, 1.000000)},
	"DEF-jaw.L.001": {"rot": Quaternion(-0.300643, 0.000699, 0.160882, 0.940069), "pos": Vector3(0.000078, 0.061781, -0.005469), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-jaw.R": {"rot": Quaternion(0.546003, -0.656353, -0.061481, 0.517012), "pos": Vector3(0.527525, 0.748215, 0.482518), "scale": Vector3(1.000000, 1.000002, 1.000000)},
	"DEF-jaw.R.001": {"rot": Quaternion(-0.300645, -0.000699, -0.160883, 0.940069), "pos": Vector3(0.000279, 0.062067, -0.005437), "scale": Vector3(1.000000, 0.999999, 0.999999)},
	"DEF-jaw_master": {"rot": Quaternion(0.254631, -0.713031, -0.190651, 0.624822), "pos": Vector3(0.516020, 0.673685, 0.581374), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.L": {"rot": Quaternion(0.281638, -0.165077, 0.913745, -0.241868), "pos": Vector3(-0.595553, -0.213582, -0.927063), "scale": Vector3(1.000024, 0.999955, 1.000024)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.106860, -0.017453, -0.129189, 0.985691), "pos": Vector3(0.000130, 0.009088, -0.000447), "scale": Vector3(0.999970, 1.000059, 0.999970)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.244336, -0.025404, -0.152460, 0.957293), "pos": Vector3(0.000098, 0.011803, -0.000232), "scale": Vector3(1.000006, 0.999992, 1.000001)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.022250, -0.014030, -0.329846, 0.943668), "pos": Vector3(0.000247, 0.013820, 0.000506), "scale": Vector3(1.000002, 0.999993, 1.000005)},
	"DEF-lid.B.R": {"rot": Quaternion(0.218429, -0.191687, 0.183302, -0.939120), "pos": Vector3(-0.590042, -0.135768, -1.010570), "scale": Vector3(1.000000, 1.000001, 0.999999)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.106855, 0.017452, 0.129192, 0.985691), "pos": Vector3(-0.000162, 0.009029, -0.000452), "scale": Vector3(1.000005, 0.999988, 1.000006)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.244342, 0.025406, 0.152454, 0.957293), "pos": Vector3(-0.000176, 0.011762, -0.000222), "scale": Vector3(0.999993, 1.000014, 0.999995)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.022245, 0.014029, 0.329840, 0.943670), "pos": Vector3(-0.000337, 0.013839, 0.000509), "scale": Vector3(1.000017, 0.999961, 1.000020)},
	"DEF-lid.T.L": {"rot": Quaternion(-0.068737, 0.493704, 0.571918, 0.651492), "pos": Vector3(-0.588486, -0.251033, -0.918179), "scale": Vector3(0.999978, 1.000044, 0.999978)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.143594, 0.034855, -0.359356, 0.921428), "pos": Vector3(-0.000142, 0.010050, 0.000602), "scale": Vector3(1.000003, 0.999970, 1.000026)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.170144, 0.033704, -0.199069, 0.964514), "pos": Vector3(0.000395, 0.015190, 0.000272), "scale": Vector3(0.999992, 1.000015, 0.999992)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.245823, 0.000164, -0.316581, 0.916159), "pos": Vector3(0.000135, 0.010486, -0.000216), "scale": Vector3(1.000004, 0.999992, 1.000005)},
	"DEF-lid.T.R": {"rot": Quaternion(0.424158, -0.029744, 0.734188, 0.529314), "pos": Vector3(-0.591057, -0.097024, -1.004932), "scale": Vector3(0.999970, 1.000060, 0.999970)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.143589, -0.034859, 0.359365, 0.921425), "pos": Vector3(0.000183, 0.009992, 0.000564), "scale": Vector3(1.000005, 0.999958, 1.000038)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.170140, -0.033700, 0.199035, 0.964521), "pos": Vector3(-0.000477, 0.015120, 0.000295), "scale": Vector3(1.000007, 0.999989, 1.000004)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.245830, -0.000169, 0.316603, 0.916150), "pos": Vector3(-0.000199, 0.010510, -0.000180), "scale": Vector3(0.999989, 1.000030, 0.999982)},
	"DEF-lip.B.L": {"rot": Quaternion(-0.842567, -0.080642, -0.444491, -0.293268), "pos": Vector3(0.557917, 0.801648, 0.683282), "scale": Vector3(1.000006, 0.999989, 1.000006)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.085858, 0.029633, 0.159587, 0.982997), "pos": Vector3(-0.000496, 0.017161, 0.000188), "scale": Vector3(0.999988, 1.000024, 0.999987)},
	"DEF-lip.B.R": {"rot": Quaternion(-0.228983, 0.732312, -0.532377, 0.357576), "pos": Vector3(0.557917, 0.801648, 0.683282), "scale": Vector3(1.000002, 0.999998, 1.000001)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.085868, -0.029636, -0.159581, 0.982997), "pos": Vector3(0.000484, 0.017197, 0.000304), "scale": Vector3(0.999995, 1.000010, 0.999996)},
	"DEF-lip.T.L": {"rot": Quaternion(-0.814991, 0.069312, -0.405071, -0.408539), "pos": Vector3(0.573208, 0.795000, 0.679886), "scale": Vector3(0.999999, 1.000002, 0.999999)},
	"DEF-lip.T.L.001": {"rot": Quaternion(0.000450, -0.081712, 0.194750, 0.977443), "pos": Vector3(-0.000028, 0.018150, 0.000586), "scale": Vector3(0.999998, 1.000002, 0.999999)},
	"DEF-lip.T.R": {"rot": Quaternion(-0.290328, 0.820668, -0.437637, 0.225138), "pos": Vector3(0.573208, 0.795000, 0.679886), "scale": Vector3(1.000003, 0.999994, 1.000003)},
	"DEF-lip.T.R.001": {"rot": Quaternion(0.000455, 0.081711, -0.194746, 0.977444), "pos": Vector3(0.000012, 0.018102, 0.000704), "scale": Vector3(0.999993, 1.000014, 0.999993)},
	"DEF-nose": {"rot": Quaternion(0.662637, -0.100132, -0.731255, -0.127088), "pos": Vector3(0.616650, -0.946735, -0.050502), "scale": Vector3(1.000005, 0.999989, 1.000005)},
	"DEF-nose.001": {"rot": Quaternion(-0.143635, -0.000000, 0.000000, 0.989631), "pos": Vector3(0.000080, 0.027657, -0.002068), "scale": Vector3(0.999993, 1.000014, 0.999993)},
	"DEF-nose.002": {"rot": Quaternion(0.132399, -0.087812, 0.668976, -0.726107), "pos": Vector3(-0.609689, -0.251491, -0.974145), "scale": Vector3(0.999994, 1.000014, 0.999993)},
	"DEF-nose.003": {"rot": Quaternion(0.257617, -0.000000, -0.000001, 0.966247), "pos": Vector3(0.000064, 0.016705, -0.000475), "scale": Vector3(1.000012, 0.999979, 1.000008)},
	"DEF-nose.004": {"rot": Quaternion(0.640845, -0.193161, -0.712354, -0.211088), "pos": Vector3(0.581183, -1.013846, -0.051158), "scale": Vector3(0.999995, 1.000011, 0.999995)},
	"DEF-nose.L": {"rot": Quaternion(-0.000047, -0.177226, 0.008007, 0.984138), "pos": Vector3(-0.004066, 0.053897, 0.002889), "scale": Vector3(0.999997, 1.000004, 0.999998)},
	"DEF-nose.L.001": {"rot": Quaternion(0.023970, -0.215829, 0.550902, 0.805822), "pos": Vector3(-0.575350, -0.267697, -0.964162), "scale": Vector3(0.999999, 1.000002, 0.999999)},
	"DEF-nose.R": {"rot": Quaternion(-0.000049, 0.177226, -0.008005, 0.984138), "pos": Vector3(0.003826, 0.053978, 0.003161), "scale": Vector3(1.000003, 0.999994, 1.000003)},
	"DEF-nose.R.001": {"rot": Quaternion(-0.244177, 0.044507, 0.849718, 0.465161), "pos": Vector3(-0.578978, -0.228706, -0.966020), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.01.L": {"rot": Quaternion(-0.000000, -0.000001, 0.000000, 1.000000), "pos": Vector3(-0.000000, -0.000001, -0.000000), "scale": Vector3(1.000000, 1.000001, 1.000001)},
	"DEF-palm.01.R": {"rot": Quaternion(0.000001, 0.000001, -0.000001, 1.000000), "pos": Vector3(0.000000, -0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.02.L": {"rot": Quaternion(-0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000001, -0.000002, -0.000000), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-palm.02.R": {"rot": Quaternion(-0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(0.000001, 0.000000, -0.000000), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-palm.03.L": {"rot": Quaternion(-0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000001, -0.000001, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.03.R": {"rot": Quaternion(-0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(0.999999, 1.000000, 1.000000)},
	"DEF-palm.04.L": {"rot": Quaternion(0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000000, -0.000001, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.04.R": {"rot": Quaternion(0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(0.000000, -0.000001, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-pelvis.L": {"rot": Quaternion(-0.597999, 0.158920, 0.526739, 0.582828), "pos": Vector3(0.158032, -0.162108, -0.545512), "scale": Vector3(0.999159, 1.000800, 1.000043)},
	"DEF-pelvis.R": {"rot": Quaternion(0.082572, -0.182893, 0.787429, 0.582827), "pos": Vector3(-0.170264, -0.170220, -0.539326), "scale": Vector3(1.000845, 0.999205, 0.999951)},
	"DEF-shin.L": {"rot": Quaternion(0.920751, -0.068864, 0.252444, 0.289391), "pos": Vector3(0.000868, 0.247847, 0.001017), "scale": Vector3(1.089432, 0.823663, 1.116436)},
	"DEF-shin.L.001": {"rot": Quaternion(-0.000185, 0.167960, -0.000374, 0.985794), "pos": Vector3(-0.000463, 0.255817, 0.000298), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-shin.R": {"rot": Quaternion(0.854934, 0.162939, -0.412791, 0.268592), "pos": Vector3(-0.000578, 0.248025, 0.001292), "scale": Vector3(1.068400, 0.861783, 1.087111)},
	"DEF-shin.R.001": {"rot": Quaternion(-0.000197, -0.217044, 0.000424, 0.976162), "pos": Vector3(0.000711, 0.256066, 0.000494), "scale": Vector3(0.999999, 1.000001, 0.999999)},
	"DEF-shoulder.L": {"rot": Quaternion(0.228710, -0.276544, -0.702857, -0.614172), "pos": Vector3(-0.086753, 0.347265, -0.792247), "scale": Vector3(0.999800, 0.999732, 1.000468)},
	"DEF-shoulder.R": {"rot": Quaternion(0.228710, -0.276544, 0.702857, 0.614172), "pos": Vector3(0.025092, -0.415505, -0.798846), "scale": Vector3(0.999800, 0.999732, 1.000468)},
	"DEF-spine": {"rot": Quaternion(0.740155, -0.670304, 0.051508, -0.014488), "pos": Vector3(0.007964, -0.011320, 0.372027), "scale": Vector3(1.086875, 1.073832, 1.073832)},
	"DEF-spine.001": {"rot": Quaternion(-0.289051, -0.001312, -0.005122, 0.957299), "pos": Vector3(-0.000000, 0.148366, 0.000001), "scale": Vector3(1.085055, 0.849369, 1.085055)},
	"DEF-spine.002": {"rot": Quaternion(-0.234918, -0.003959, 0.006473, 0.971986), "pos": Vector3(0.000000, 0.140026, -0.000003), "scale": Vector3(0.856738, 1.097678, 0.916700)},
	"DEF-spine.003": {"rot": Quaternion(-0.078265, 0.000743, -0.001150, 0.996932), "pos": Vector3(0.000000, 0.115107, 0.000001), "scale": Vector3(0.990072, 0.959137, 0.993836)},
	"DEF-spine.004": {"rot": Quaternion(0.223806, -0.001176, 0.000497, 0.974633), "pos": Vector3(0.000000, 0.106382, -0.000001), "scale": Vector3(0.999467, 1.000916, 0.999618)},
	"DEF-spine.005": {"rot": Quaternion(-0.030711, 0.000010, -0.000445, 0.999528), "pos": Vector3(0.000001, 0.067644, 0.000000), "scale": Vector3(0.999938, 1.000123, 0.999937)},
	"DEF-spine.006": {"rot": Quaternion(-0.032653, -0.001150, -0.000022, 0.999466), "pos": Vector3(-0.000001, 0.067497, -0.000001), "scale": Vector3(0.915334, 0.914441, 0.915329)},
	"DEF-teeth.B": {"rot": Quaternion(0.254631, 0.244146, 0.696530, 0.624822), "pos": Vector3(0.550943, 0.239701, -0.948484), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-teeth.T": {"rot": Quaternion(0.254631, 0.244144, 0.696530, 0.624822), "pos": Vector3(0.571379, 0.247051, -0.960848), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-temple.L": {"rot": Quaternion(0.590122, -0.340194, -0.697940, -0.221142), "pos": Vector3(0.547298, -0.818224, -0.174870), "scale": Vector3(1.000001, 0.999999, 1.000001)},
	"DEF-temple.R": {"rot": Quaternion(0.623232, -0.219020, -0.661152, -0.355654), "pos": Vector3(0.572615, -0.832157, 0.097205), "scale": Vector3(1.000001, 0.999999, 1.000000)},
	"DEF-thigh.L": {"rot": Quaternion(0.739494, 0.478170, -0.469311, 0.065190), "pos": Vector3(0.071769, -0.582970, 0.330057), "scale": Vector3(0.949902, 0.890702, 0.943121)},
	"DEF-thigh.L.001": {"rot": Quaternion(-0.000134, -0.197129, 0.000080, 0.980378), "pos": Vector3(0.000377, 0.247827, 0.001206), "scale": Vector3(1.000001, 1.000000, 0.999999)},
	"DEF-thigh.R": {"rot": Quaternion(-0.105761, -0.492983, -0.655670, 0.562032), "pos": Vector3(0.091048, -0.358404, 0.541919), "scale": Vector3(0.944813, 0.900638, 0.937739)},
	"DEF-thigh.R.001": {"rot": Quaternion(-0.000115, 0.293848, -0.000010, 0.955852), "pos": Vector3(0.000242, 0.248002, 0.001338), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-thumb.01.L": {"rot": Quaternion(-0.064850, 0.708030, 0.171975, 0.681845), "pos": Vector3(-0.000788, -0.002145, 0.013180), "scale": Vector3(0.999999, 1.000000, 1.000000)},
	"DEF-thumb.01.R": {"rot": Quaternion(-0.064849, -0.708029, -0.171976, 0.681846), "pos": Vector3(-0.000723, -0.003579, 0.014136), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.041549, 0.012233, -0.027410, 0.998686), "pos": Vector3(-0.002325, 0.083406, 0.000436), "scale": Vector3(1.000000, 1.000001, 1.000002)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.041548, -0.012233, 0.027410, 0.998686), "pos": Vector3(-0.008045, 0.085721, -0.003273), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-thumb.03.L": {"rot": Quaternion(-0.098441, -0.015687, -0.022152, 0.994773), "pos": Vector3(-0.000788, 0.030182, 0.000523), "scale": Vector3(1.000000, 1.000003, 0.999999)},
	"DEF-thumb.03.R": {"rot": Quaternion(-0.098439, 0.015687, 0.022152, 0.994773), "pos": Vector3(-0.002953, 0.031179, -0.001168), "scale": Vector3(1.000000, 0.999999, 1.000001)},
	"DEF-toe.L": {"rot": Quaternion(-0.113678, -0.451148, 0.883272, 0.058073), "pos": Vector3(-0.000004, 0.136155, 0.000001), "scale": Vector3(1.021495, 0.996368, 0.984471)},
	"DEF-toe.R": {"rot": Quaternion(0.117786, -0.451167, 0.882581, -0.060220), "pos": Vector3(-0.000061, 0.136158, 0.000008), "scale": Vector3(0.999816, 1.000294, 0.999891)},
	"DEF-tongue": {"rot": Quaternion(0.674702, -0.442025, 0.591079, -0.004141), "pos": Vector3(0.544440, 0.784453, 0.668735), "scale": Vector3(0.999999, 1.000001, 1.000000)},
	"DEF-tongue.001": {"rot": Quaternion(-0.179218, -0.000000, -0.000000, 0.983809), "pos": Vector3(0.000000, 0.024607, 0.001751), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-tongue.002": {"rot": Quaternion(-0.355452, -0.000000, 0.000000, 0.934695), "pos": Vector3(0.000040, 0.030701, 0.002894), "scale": Vector3(0.999996, 1.000006, 0.999997)},
	"DEF-upper_arm.L": {"rot": Quaternion(-0.550958, 0.459074, 0.029028, 0.696315), "pos": Vector3(-0.201639, 0.314904, -0.802508), "scale": Vector3(1.129052, 0.755380, 1.163465)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(0.001267, -0.002940, 0.006493, 0.999974), "pos": Vector3(-0.000822, 0.123265, 0.000140), "scale": Vector3(0.996098, 0.996098, 0.996098)},
	"DEF-upper_arm.R": {"rot": Quaternion(0.394261, -0.668253, 0.630717, -0.013893), "pos": Vector3(-0.088899, -0.404551, -0.834020), "scale": Vector3(1.128844, 0.748808, 1.174374)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(-0.004927, -0.008097, -0.003591, 0.999949), "pos": Vector3(0.000460, 0.122746, -0.000555), "scale": Vector3(0.995962, 0.995962, 0.995962)},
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
	"ORG-palm.01.L": {"rot": Quaternion(0.012483, 0.735519, 0.073815, 0.673355), "pos": Vector3(-0.001420, 0.022492, 0.012831), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-palm.01.R": {"rot": Quaternion(0.012482, -0.735520, -0.073815, 0.673355), "pos": Vector3(0.004848, 0.023238, 0.015129), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-palm.02.L": {"rot": Quaternion(-0.003358, 0.740178, -0.008756, 0.672345), "pos": Vector3(-0.005603, 0.026337, -0.001451), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-palm.02.R": {"rot": Quaternion(-0.003358, -0.740178, 0.008756, 0.672345), "pos": Vector3(0.007829, 0.025958, 0.001737), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-palm.03.L": {"rot": Quaternion(-0.026702, 0.705052, -0.051861, 0.706752), "pos": Vector3(-0.007151, 0.026422, -0.014753), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-palm.03.R": {"rot": Quaternion(-0.026702, -0.705052, 0.051861, 0.706752), "pos": Vector3(0.007846, 0.024891, -0.011359), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-palm.04.L": {"rot": Quaternion(-0.035085, 0.741244, -0.079435, 0.665594), "pos": Vector3(-0.007387, 0.024741, -0.027529), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-palm.04.R": {"rot": Quaternion(-0.035085, -0.741244, 0.079435, 0.665594), "pos": Vector3(0.006398, 0.022046, -0.024260), "scale": Vector3(1.000000, 1.000000, 1.000000)},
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
	"breast.L.002": {"rot": Quaternion(0.151275, 0.122594, 0.013618, 0.980766), "pos": Vector3(0.003724, 0.117702, 0.006071), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.L.004": {"rot": Quaternion(-0.112936, -0.002859, 0.232458, 0.966023), "pos": Vector3(-0.000563, 0.205567, 0.004971), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.R.002": {"rot": Quaternion(0.151275, -0.122593, -0.013617, 0.980766), "pos": Vector3(-0.004019, 0.117289, 0.006321), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.R.004": {"rot": Quaternion(-0.112936, 0.002859, -0.232457, 0.966023), "pos": Vector3(-0.000064, 0.205565, 0.005002), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"eye_master.L": {"rot": Quaternion(0.021752, 0.705442, 0.707958, 0.025959), "pos": Vector3(0.058004, 0.036022, 0.167555), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"eye_master.R": {"rot": Quaternion(0.021752, -0.705442, -0.707958, 0.025958), "pos": Vector3(-0.058004, 0.036022, 0.167555), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"jaw_master": {"rot": Quaternion(0.956095, -0.000000, 0.000000, 0.293056), "pos": Vector3(-0.000000, 0.010987, 0.066326), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"root": {"rot": Quaternion(0.000000, 0.707107, 0.707107, 0.000000), "pos": Vector3(0.015928, 0.055651, 0.022640), "scale": Vector3(1.000000, 1.000000, 1.000000)},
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
## medido no hibana_ass.blend, frame base 80): 177 ossos (171 DEF + 6 nao-DEF
## com peso de pele). O no do modelo fica na identidade — o
## deslocamento relativo a Hibana esta nos locais dos ossos.
const MALE_BASE_POSE := {
	"DEF-breast.L": {"rot": Quaternion(0.342112, 0.397549, 0.572109, 0.630560), "pos": Vector3(0.440860, -0.011412, -1.306856), "scale": Vector3(0.999676, 1.000193, 1.000134)},
	"DEF-breast.R": {"rot": Quaternion(0.351087, 0.397549, 0.566645, 0.630560), "pos": Vector3(0.266820, 0.146545, -1.329004), "scale": Vector3(0.999723, 1.000194, 1.000087)},
	"DEF-brow.B.L": {"rot": Quaternion(-0.320170, 0.855323, 0.374130, -0.161060), "pos": Vector3(-0.661155, -1.382653, -0.010332), "scale": Vector3(1.000003, 0.999992, 1.000003)},
	"DEF-brow.B.L.001": {"rot": Quaternion(-0.251226, 0.004434, 0.019270, 0.967726), "pos": Vector3(-0.000000, 0.026927, -0.000001), "scale": Vector3(0.999995, 1.000007, 0.999998)},
	"DEF-brow.B.L.002": {"rot": Quaternion(-0.304008, 0.009493, 0.060802, 0.950680), "pos": Vector3(0.000000, 0.025907, 0.000000), "scale": Vector3(1.000004, 0.999991, 1.000006)},
	"DEF-brow.B.L.003": {"rot": Quaternion(-0.206724, 0.003956, 0.071053, 0.975808), "pos": Vector3(0.000000, 0.015337, -0.000001), "scale": Vector3(1.000000, 0.999999, 1.000001)},
	"DEF-brow.B.L.004": {"rot": Quaternion(-0.093450, -0.177007, -0.675677, 0.709504), "pos": Vector3(-0.655798, -1.372293, 0.060975), "scale": Vector3(1.000000, 1.000002, 0.999999)},
	"DEF-brow.B.R": {"rot": Quaternion(-0.092160, -0.161787, 0.297145, 0.936502), "pos": Vector3(-0.643450, -1.434477, 0.169639), "scale": Vector3(1.000001, 0.999999, 1.000001)},
	"DEF-brow.B.R.001": {"rot": Quaternion(-0.251227, -0.004435, -0.019272, 0.967726), "pos": Vector3(0.000000, 0.026928, -0.000001), "scale": Vector3(1.000001, 0.999999, 1.000000)},
	"DEF-brow.B.R.002": {"rot": Quaternion(-0.304003, -0.009492, -0.060795, 0.950682), "pos": Vector3(-0.000000, 0.025906, 0.000000), "scale": Vector3(1.000005, 0.999990, 1.000006)},
	"DEF-brow.B.R.003": {"rot": Quaternion(-0.206731, -0.003958, -0.071063, 0.975806), "pos": Vector3(0.000001, 0.015337, -0.000000), "scale": Vector3(0.999991, 1.000012, 0.999996)},
	"DEF-brow.B.R.004": {"rot": Quaternion(0.606443, 0.636369, 0.221271, -0.422257), "pos": Vector3(-0.650492, -1.387825, 0.114916), "scale": Vector3(0.999998, 1.000001, 0.999999)},
	"DEF-brow.T.L": {"rot": Quaternion(-0.178295, 0.165044, 0.675187, 0.696487), "pos": Vector3(-0.633260, -1.395250, -0.019489), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.382832, 0.595393, 0.272019, 0.651884), "pos": Vector3(-0.690313, -1.393842, -0.020945), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.230460, 0.001449, 0.250760, 0.940216), "pos": Vector3(-0.000000, 0.068700, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-brow.T.L.003": {"rot": Quaternion(0.787498, 0.573443, 0.121787, 0.190205), "pos": Vector3(-0.667253, -1.356494, 0.068662), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-brow.T.R": {"rot": Quaternion(-0.583693, 0.632734, 0.425993, 0.278351), "pos": Vector3(-0.615053, -1.448543, 0.165581), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.R.001": {"rot": Quaternion(-0.132243, 0.785151, -0.161061, 0.583189), "pos": Vector3(-0.670760, -1.451075, 0.177806), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.230460, -0.001449, -0.250761, 0.940215), "pos": Vector3(-0.000000, 0.068701, -0.000001), "scale": Vector3(1.000001, 0.999999, 1.000001)},
	"DEF-brow.T.R.003": {"rot": Quaternion(-0.032652, 0.452884, -0.689526, 0.564255), "pos": Vector3(-0.662308, -1.370967, 0.118922), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.B.L": {"rot": Quaternion(-0.577447, -0.290401, 0.580796, 0.494871), "pos": Vector3(-0.551091, -1.371472, 0.051032), "scale": Vector3(1.000000, 1.000001, 0.999999)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.666127, 0.000000, 0.080984, 0.741428), "pos": Vector3(-0.000000, 0.085694, 0.000000), "scale": Vector3(1.000001, 1.000001, 1.000000)},
	"DEF-cheek.B.R": {"rot": Quaternion(-0.581294, 0.287024, 0.743430, -0.164395), "pos": Vector3(-0.545806, -1.386940, 0.104750), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.666128, -0.000000, -0.080985, 0.741428), "pos": Vector3(0.000001, 0.085694, 0.000000), "scale": Vector3(0.999999, 1.000002, 0.999999)},
	"DEF-cheek.T.L": {"rot": Quaternion(0.376736, 0.200488, -0.372931, 0.823891), "pos": Vector3(-0.633260, -1.395250, -0.019489), "scale": Vector3(0.999999, 1.000001, 1.000000)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.371601, 0.000001, 0.522111, 0.767667), "pos": Vector3(0.000002, 0.058251, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-cheek.T.R": {"rot": Quaternion(0.376553, 0.910861, -0.168544, 0.011524), "pos": Vector3(-0.615053, -1.448543, 0.165581), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.371600, -0.000001, -0.522111, 0.767668), "pos": Vector3(-0.000000, 0.058251, -0.000000), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-chin": {"rot": Quaternion(0.663671, -0.473010, 0.568613, -0.111725), "pos": Vector3(-0.489836, 1.184969, 0.759904), "scale": Vector3(0.999996, 1.000007, 0.999997)},
	"DEF-chin.001": {"rot": Quaternion(-0.505831, -0.000000, -0.000000, 0.862633), "pos": Vector3(-0.000001, 0.018715, 0.000001), "scale": Vector3(1.000010, 0.999988, 1.000002)},
	"DEF-chin.L": {"rot": Quaternion(-0.526525, -0.000000, 0.288906, 0.799566), "pos": Vector3(0.000000, 0.069996, -0.000000), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-chin.R": {"rot": Quaternion(-0.526525, 0.000001, -0.288905, 0.799566), "pos": Vector3(0.000000, 0.069995, 0.000000), "scale": Vector3(1.000000, 0.999998, 1.000001)},
	"DEF-ear.L": {"rot": Quaternion(-0.334691, 0.423207, 0.639051, 0.548170), "pos": Vector3(-0.492436, -1.533825, 0.071527), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-ear.L.001": {"rot": Quaternion(-0.591837, 0.069048, 0.654303, 0.465671), "pos": Vector3(-0.529033, -1.535344, 0.077997), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-ear.L.002": {"rot": Quaternion(0.737228, 0.559872, -0.361583, -0.110884), "pos": Vector3(-0.545539, -1.548641, 0.066990), "scale": Vector3(0.999998, 1.000004, 0.999998)},
	"DEF-ear.L.003": {"rot": Quaternion(-0.517759, -0.000000, -0.192016, 0.833700), "pos": Vector3(-0.000000, 0.033811, -0.000001), "scale": Vector3(1.000002, 0.999999, 0.999999)},
	"DEF-ear.L.004": {"rot": Quaternion(0.226876, 0.810518, 0.310677, 0.441665), "pos": Vector3(-0.494578, -1.549980, 0.055370), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-ear.R": {"rot": Quaternion(-0.422579, 0.534914, 0.484565, 0.548171), "pos": Vector3(-0.712501, -1.411629, 0.031800), "scale": Vector3(0.999999, 1.000000, 1.000000)},
	"DEF-ear.R.001": {"rot": Quaternion(-0.511684, 0.357584, 0.742287, 0.243564), "pos": Vector3(-0.749078, -1.405186, 0.033850), "scale": Vector3(1.000000, 0.999999, 1.000001)},
	"DEF-ear.R.002": {"rot": Quaternion(-0.411470, -0.104748, 0.818099, -0.387859), "pos": Vector3(-0.766453, -1.420127, 0.040576), "scale": Vector3(0.999999, 1.000002, 0.999999)},
	"DEF-ear.R.003": {"rot": Quaternion(-0.517760, 0.000000, 0.192017, 0.833699), "pos": Vector3(0.000001, 0.033813, -0.000001), "scale": Vector3(1.000002, 0.999999, 1.000000)},
	"DEF-ear.R.004": {"rot": Quaternion(-0.070516, 0.585223, -0.145806, 0.794533), "pos": Vector3(-0.715923, -1.433373, 0.038288), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye.L": {"rot": Quaternion(0.394192, 0.563430, 0.476097, 0.548170), "pos": Vector3(0.697365, -0.032738, -1.459895), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye.R": {"rot": Quaternion(0.386691, 0.568547, 0.476167, 0.548170), "pos": Vector3(0.580564, 0.078512, -1.486323), "scale": Vector3(1.000001, 1.000000, 1.000000)},
	"DEF-eye_iris.L": {"rot": Quaternion(-0.000001, -0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000001, 0.043890, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_iris.R": {"rot": Quaternion(-0.000001, -0.000000, 0.000000, 1.000000), "pos": Vector3(0.000001, 0.043890, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_master.L": {"rot": Quaternion(0.390449, 0.578775, 0.460519, 0.548170), "pos": Vector3(0.697695, -0.067971, -1.458522), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_master.R": {"rot": Quaternion(0.390449, 0.578775, 0.460519, 0.548171), "pos": Vector3(0.580933, 0.034142, -1.487860), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.090565, -0.008428, -0.046103, 0.994787), "pos": Vector3(0.003965, 0.063839, -0.000729), "scale": Vector3(0.997012, 1.009197, 0.993789)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.125436, 0.010111, 0.041393, 0.991186), "pos": Vector3(-0.003970, 0.062895, 0.000996), "scale": Vector3(0.997713, 1.005252, 0.997165)},
	"DEF-f_index.02.L": {"rot": Quaternion(0.068042, 0.001824, -0.014963, 0.997569), "pos": Vector3(0.001464, 0.048311, 0.002811), "scale": Vector3(0.997869, 1.017433, 0.984426)},
	"DEF-f_index.02.R": {"rot": Quaternion(-0.096727, -0.004099, 0.014715, 0.995194), "pos": Vector3(-0.003097, 0.048300, 0.001264), "scale": Vector3(0.995856, 0.993014, 1.011037)},
	"DEF-f_index.03.L": {"rot": Quaternion(0.188098, 0.008787, 0.007378, 0.982083), "pos": Vector3(0.000891, 0.026712, 0.001543), "scale": Vector3(1.000440, 1.037038, 0.961084)},
	"DEF-f_index.03.R": {"rot": Quaternion(0.023662, -0.007957, -0.008742, 0.999650), "pos": Vector3(-0.001514, 0.026714, 0.000668), "scale": Vector3(0.996353, 0.996353, 0.996353)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.025807, -0.070956, 0.053192, 0.995726), "pos": Vector3(0.004344, 0.070027, 0.000451), "scale": Vector3(1.005787, 1.005402, 0.988780)},
	"DEF-f_middle.01.R": {"rot": Quaternion(0.061094, 0.068861, -0.059989, 0.993945), "pos": Vector3(-0.004598, 0.070192, 0.002269), "scale": Vector3(1.008795, 1.001856, 0.989401)},
	"DEF-f_middle.02.L": {"rot": Quaternion(0.084977, 0.026221, -0.026269, 0.995691), "pos": Vector3(0.002130, 0.057535, 0.003100), "scale": Vector3(0.993368, 1.022222, 0.984016)},
	"DEF-f_middle.02.R": {"rot": Quaternion(-0.079737, -0.029916, 0.021531, 0.996134), "pos": Vector3(-0.003741, 0.057523, 0.000956), "scale": Vector3(0.990178, 0.999086, 1.010634)},
	"DEF-f_middle.03.L": {"rot": Quaternion(0.178661, -0.026133, 0.008584, 0.983526), "pos": Vector3(0.000923, 0.024109, 0.001325), "scale": Vector3(1.002783, 1.032172, 0.963881)},
	"DEF-f_middle.03.R": {"rot": Quaternion(0.014000, 0.026520, -0.004091, 0.999542), "pos": Vector3(-0.001430, 0.024113, 0.000490), "scale": Vector3(1.005219, 1.000087, 0.994668)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(-0.005962, -0.067763, 0.143629, 0.987291), "pos": Vector3(0.003387, 0.071452, 0.000584), "scale": Vector3(0.999535, 1.017327, 0.982906)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(0.029317, 0.062140, -0.150453, 0.986227), "pos": Vector3(-0.002932, 0.073167, 0.002925), "scale": Vector3(0.997942, 1.016462, 0.985504)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(0.076382, -0.031347, 0.048715, 0.995394), "pos": Vector3(0.001690, 0.042561, 0.002333), "scale": Vector3(1.010858, 1.006957, 0.981945)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(-0.088730, 0.038881, -0.042194, 0.994402), "pos": Vector3(-0.002884, 0.042554, 0.000681), "scale": Vector3(1.016035, 0.984643, 0.999079)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(0.169816, -0.031431, 0.020732, 0.984756), "pos": Vector3(0.000836, 0.018871, 0.000906), "scale": Vector3(1.005433, 1.024322, 0.969471)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(0.005426, 0.034266, -0.015766, 0.999274), "pos": Vector3(-0.001100, 0.018874, 0.000113), "scale": Vector3(1.008890, 0.996355, 0.994704)},
	"DEF-f_ring.01.L": {"rot": Quaternion(0.003089, -0.010153, 0.116688, 0.993112), "pos": Vector3(0.004083, 0.071460, 0.000285), "scale": Vector3(1.003686, 1.008115, 0.988154)},
	"DEF-f_ring.01.R": {"rot": Quaternion(0.038579, 0.005721, -0.121329, 0.991846), "pos": Vector3(-0.004299, 0.072504, 0.002338), "scale": Vector3(1.005224, 1.005895, 0.988939)},
	"DEF-f_ring.02.L": {"rot": Quaternion(0.076054, -0.000809, 0.006853, 0.997080), "pos": Vector3(0.002164, 0.057837, 0.003160), "scale": Vector3(1.001150, 1.014927, 0.983678)},
	"DEF-f_ring.02.R": {"rot": Quaternion(-0.088925, 0.002078, -0.006387, 0.996016), "pos": Vector3(-0.003805, 0.057827, 0.000995), "scale": Vector3(1.001920, 0.992233, 1.005800)},
	"DEF-f_ring.03.L": {"rot": Quaternion(0.179416, -0.062348, 0.016238, 0.981661), "pos": Vector3(0.000941, 0.022803, 0.001198), "scale": Vector3(1.006458, 1.028144, 0.964351)},
	"DEF-f_ring.03.R": {"rot": Quaternion(0.015213, 0.063604, -0.005960, 0.997841), "pos": Vector3(-0.001344, 0.022809, 0.000332), "scale": Vector3(1.011760, 0.999252, 0.988856)},
	"DEF-foot.L": {"rot": Quaternion(-0.169777, -0.110598, -0.164947, 0.965265), "pos": Vector3(-0.037510, 0.268918, 0.047517), "scale": Vector3(1.054492, 1.054492, 1.054492)},
	"DEF-foot.R": {"rot": Quaternion(-0.193649, -0.059924, 0.116852, 0.972242), "pos": Vector3(0.013388, 0.268920, 0.057675), "scale": Vector3(1.056734, 1.056734, 1.056734)},
	"DEF-forearm.L": {"rot": Quaternion(0.759925, 0.191236, -0.242804, 0.571830), "pos": Vector3(0.005740, 0.131990, -0.008313), "scale": Vector3(0.919845, 1.190754, 0.912086)},
	"DEF-forearm.L.001": {"rot": Quaternion(0.001952, 0.099925, 0.002264, 0.994990), "pos": Vector3(-0.002151, 0.108906, 0.002434), "scale": Vector3(1.147802, 1.000180, 1.085177)},
	"DEF-forearm.R": {"rot": Quaternion(0.840004, -0.147947, 0.253478, 0.456348), "pos": Vector3(-0.004660, 0.131949, -0.009629), "scale": Vector3(0.921761, 1.195588, 0.907219)},
	"DEF-forearm.R.001": {"rot": Quaternion(0.004052, -0.151494, -0.006123, 0.988431), "pos": Vector3(0.005512, 0.108777, 0.005315), "scale": Vector3(1.084754, 1.001023, 1.012069)},
	"DEF-forehead.L": {"rot": Quaternion(0.698109, 0.701605, 0.068955, -0.125059), "pos": Vector3(-0.709861, -1.357167, 0.071989), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.664624, 0.746600, 0.024335, -0.016438), "pos": Vector3(-0.716134, -1.359252, 0.035121), "scale": Vector3(0.999998, 1.000002, 0.999999)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.681278, 0.668630, -0.254380, 0.155194), "pos": Vector3(-0.719840, -1.392122, -0.017106), "scale": Vector3(1.000002, 0.999996, 1.000002)},
	"DEF-forehead.R": {"rot": Quaternion(0.061612, 0.138713, -0.695833, 0.701982), "pos": Vector3(-0.704796, -1.371993, 0.123477), "scale": Vector3(0.999999, 1.000002, 0.999999)},
	"DEF-forehead.R.001": {"rot": Quaternion(0.119848, 0.237638, -0.638075, 0.722513), "pos": Vector3(-0.704427, -1.393522, 0.154126), "scale": Vector3(0.999997, 1.000005, 0.999997)},
	"DEF-forehead.R.002": {"rot": Quaternion(0.363443, 0.399086, -0.632956, 0.554983), "pos": Vector3(-0.700366, -1.449123, 0.180841), "scale": Vector3(1.000002, 0.999996, 1.000002)},
	"DEF-hand.L": {"rot": Quaternion(-0.583729, 0.101869, 0.018394, 0.805323), "pos": Vector3(-0.001794, 0.108903, 0.001460), "scale": Vector3(1.127044, 1.058813, 0.990322)},
	"DEF-hand.R": {"rot": Quaternion(-0.211728, -0.153411, 0.108459, 0.959100), "pos": Vector3(0.004979, 0.108766, 0.002718), "scale": Vector3(1.125853, 0.924520, 1.036024)},
	"DEF-jaw": {"rot": Quaternion(0.583367, -0.245693, 0.697635, -0.335594), "pos": Vector3(-0.499057, 1.218182, 0.797196), "scale": Vector3(0.999999, 1.000001, 0.999999)},
	"DEF-jaw.L": {"rot": Quaternion(-0.256441, -0.238883, -0.576458, 0.738153), "pos": Vector3(-0.623387, 1.162865, 0.874487), "scale": Vector3(1.000000, 1.000000, 0.999999)},
	"DEF-jaw.L.001": {"rot": Quaternion(-0.298708, -0.000000, 0.157656, 0.941232), "pos": Vector3(0.000001, 0.055256, 0.000000), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-jaw.R": {"rot": Quaternion(-0.169681, -0.307992, -0.777930, 0.520744), "pos": Vector3(-0.603881, 1.319320, 0.739970), "scale": Vector3(0.999999, 1.000001, 1.000000)},
	"DEF-jaw.R.001": {"rot": Quaternion(-0.298708, 0.000000, -0.157656, 0.941232), "pos": Vector3(-0.000000, 0.055256, 0.000001), "scale": Vector3(1.000001, 0.999999, 1.000000)},
	"DEF-jaw_master": {"rot": Quaternion(-0.390449, -0.067380, -0.736558, 0.548171), "pos": Vector3(-0.613634, 1.241092, 0.807228), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.L": {"rot": Quaternion(0.942603, -0.161893, 0.224638, 0.186624), "pos": Vector3(0.684873, -0.032101, -1.417907), "scale": Vector3(0.999997, 1.000006, 0.999997)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.097239, -0.016500, -0.126274, 0.987080), "pos": Vector3(0.000000, 0.012513, 0.000000), "scale": Vector3(1.000004, 0.999993, 1.000003)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.224859, -0.023279, -0.148969, 0.962655), "pos": Vector3(-0.000000, 0.016663, 0.000000), "scale": Vector3(0.999999, 1.000000, 1.000001)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.022742, -0.014687, -0.315979, 0.948380), "pos": Vector3(-0.000001, 0.019080, -0.000001), "scale": Vector3(0.999995, 1.000011, 0.999993)},
	"DEF-lid.B.R": {"rot": Quaternion(-0.305380, 0.937999, -0.059422, 0.152874), "pos": Vector3(0.572697, 0.023388, -1.433850), "scale": Vector3(0.999998, 1.000003, 0.999999)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.097240, 0.016502, 0.126262, 0.987082), "pos": Vector3(-0.000000, 0.012512, -0.000001), "scale": Vector3(1.000001, 1.000000, 1.000000)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.224859, 0.023275, 0.148984, 0.962653), "pos": Vector3(0.000000, 0.016664, 0.000001), "scale": Vector3(1.000001, 0.999999, 1.000000)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.022744, 0.014687, 0.315981, 0.948379), "pos": Vector3(-0.000000, 0.019080, -0.000001), "scale": Vector3(0.999987, 1.000024, 0.999989)},
	"DEF-lid.T.L": {"rot": Quaternion(0.380264, 0.909989, 0.148039, -0.073515), "pos": Vector3(0.697449, -0.085409, -1.411506), "scale": Vector3(0.999994, 1.000011, 0.999994)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.145650, 0.031514, -0.342093, 0.927774), "pos": Vector3(0.000001, 0.013585, -0.000001), "scale": Vector3(1.000000, 0.999996, 1.000004)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.158857, 0.029530, -0.159896, 0.973820), "pos": Vector3(-0.000001, 0.021752, 0.000000), "scale": Vector3(0.999995, 1.000008, 0.999997)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.244100, -0.002720, -0.303541, 0.921016), "pos": Vector3(0.000000, 0.014575, -0.000000), "scale": Vector3(0.999992, 1.000013, 0.999996)},
	"DEF-lid.T.R": {"rot": Quaternion(0.794234, 0.429294, -0.160953, 0.398739), "pos": Vector3(0.575117, 0.073326, -1.457113), "scale": Vector3(0.999991, 1.000019, 0.999991)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.145648, -0.031516, 0.342102, 0.927771), "pos": Vector3(-0.000000, 0.013584, -0.000001), "scale": Vector3(0.999997, 0.999996, 1.000007)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.158856, -0.029526, 0.159877, 0.973824), "pos": Vector3(0.000000, 0.021753, 0.000001), "scale": Vector3(0.999997, 1.000005, 0.999998)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.244101, 0.002718, 0.303553, 0.921012), "pos": Vector3(0.000001, 0.014574, -0.000000), "scale": Vector3(0.999988, 1.000018, 0.999994)},
	"DEF-lip.B.L": {"rot": Quaternion(0.723904, -0.398598, -0.500210, 0.258596), "pos": Vector3(-0.536939, 1.166622, 0.731733), "scale": Vector3(1.000000, 0.999999, 1.000001)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.087981, 0.029608, 0.163532, 0.982161), "pos": Vector3(-0.000000, 0.015502, 0.000001), "scale": Vector3(1.000003, 0.999995, 1.000002)},
	"DEF-lip.B.R": {"rot": Quaternion(-0.091890, -0.751833, 0.227557, 0.611981), "pos": Vector3(-0.536939, 1.166622, 0.731733), "scale": Vector3(0.999995, 1.000011, 0.999995)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.087981, -0.029607, -0.163536, 0.982160), "pos": Vector3(0.000001, 0.015501, 0.000000), "scale": Vector3(1.000012, 0.999977, 1.000012)},
	"DEF-lip.T.L": {"rot": Quaternion(0.601798, -0.362184, -0.598564, 0.385206), "pos": Vector3(-0.552511, 1.162323, 0.724477), "scale": Vector3(0.999999, 1.000002, 0.999998)},
	"DEF-lip.T.L.001": {"rot": Quaternion(-0.002939, -0.082346, 0.196988, 0.976937), "pos": Vector3(-0.000001, 0.016616, 0.000000), "scale": Vector3(1.000003, 0.999993, 1.000005)},
	"DEF-lip.T.R": {"rot": Quaternion(-0.171732, -0.738403, 0.043464, 0.650676), "pos": Vector3(-0.552511, 1.162323, 0.724477), "scale": Vector3(0.999992, 1.000015, 0.999993)},
	"DEF-lip.T.R.001": {"rot": Quaternion(-0.002921, 0.082342, -0.196998, 0.976936), "pos": Vector3(0.000001, 0.016617, -0.000000), "scale": Vector3(1.000010, 0.999977, 1.000013)},
	"DEF-nose": {"rot": Quaternion(0.458974, 0.659408, -0.335022, 0.492224), "pos": Vector3(-0.628125, -1.368822, 0.088719), "scale": Vector3(0.999997, 1.000006, 0.999997)},
	"DEF-nose.001": {"rot": Quaternion(-0.148096, 0.000000, 0.000000, 0.988973), "pos": Vector3(-0.000000, 0.021987, -0.000001), "scale": Vector3(1.000004, 0.999993, 1.000003)},
	"DEF-nose.002": {"rot": Quaternion(0.730711, -0.610257, 0.283775, -0.114541), "pos": Vector3(0.584202, -0.066702, -1.315007), "scale": Vector3(1.000005, 0.999990, 1.000005)},
	"DEF-nose.003": {"rot": Quaternion(0.262786, 0.000000, 0.000000, 0.964854), "pos": Vector3(-0.000000, 0.015604, -0.000000), "scale": Vector3(0.999990, 1.000015, 0.999994)},
	"DEF-nose.004": {"rot": Quaternion(0.523722, 0.605652, -0.424553, 0.422676), "pos": Vector3(-0.566082, -1.361720, 0.084661), "scale": Vector3(1.000002, 0.999995, 1.000002)},
	"DEF-nose.L": {"rot": Quaternion(-0.023361, -0.176837, 0.035903, 0.983308), "pos": Vector3(-0.000001, 0.045921, 0.000001), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-nose.L.001": {"rot": Quaternion(0.361170, 0.688689, 0.127660, 0.615603), "pos": Vector3(0.572282, -0.091450, -1.336744), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-nose.R": {"rot": Quaternion(-0.023362, 0.176837, -0.035903, 0.983308), "pos": Vector3(0.000000, 0.045919, 0.000001), "scale": Vector3(1.000000, 1.000001, 0.999999)},
	"DEF-nose.R.001": {"rot": Quaternion(0.589885, 0.579642, 0.501763, 0.253544), "pos": Vector3(0.569161, -0.059715, -1.345861), "scale": Vector3(0.999999, 1.000001, 1.000000)},
	"DEF-palm.01.L": {"rot": Quaternion(-0.000983, 0.001976, -0.001089, 0.999997), "pos": Vector3(0.000524, -0.000711, 0.000837), "scale": Vector3(1.000534, 0.983297, 1.015965)},
	"DEF-palm.01.R": {"rot": Quaternion(-0.002025, -0.001521, -0.002992, 0.999992), "pos": Vector3(-0.000979, -0.001084, -0.000063), "scale": Vector3(1.006310, 0.981619, 1.011962)},
	"DEF-palm.02.L": {"rot": Quaternion(-0.001852, 0.001606, -0.001083, 0.999996), "pos": Vector3(0.000588, -0.000322, 0.001379), "scale": Vector3(0.990707, 1.006163, 1.003126)},
	"DEF-palm.02.R": {"rot": Quaternion(-0.002480, -0.001286, -0.003532, 0.999990), "pos": Vector3(-0.001069, -0.000124, 0.000532), "scale": Vector3(0.984682, 1.009804, 1.005482)},
	"DEF-palm.03.L": {"rot": Quaternion(-0.002650, 0.001277, -0.000765, 0.999995), "pos": Vector3(0.000666, 0.000197, 0.001580), "scale": Vector3(0.985835, 1.023435, 0.990373)},
	"DEF-palm.03.R": {"rot": Quaternion(-0.002529, -0.001175, -0.004147, 0.999988), "pos": Vector3(-0.000873, 0.000852, 0.000786), "scale": Vector3(0.974339, 1.031318, 0.993654)},
	"DEF-palm.04.L": {"rot": Quaternion(-0.002940, 0.000951, -0.001024, 0.999995), "pos": Vector3(0.000278, 0.000715, 0.001746), "scale": Vector3(0.977430, 1.035805, 0.985831)},
	"DEF-palm.04.R": {"rot": Quaternion(-0.003141, -0.000964, -0.004080, 0.999986), "pos": Vector3(-0.000271, 0.001740, 0.001079), "scale": Vector3(0.956056, 1.046782, 0.995241)},
	"DEF-pelvis.L": {"rot": Quaternion(0.606511, 0.486851, 0.485877, 0.398804), "pos": Vector3(0.192908, -0.222805, -0.639883), "scale": Vector3(0.999999, 1.000000, 1.000000)},
	"DEF-pelvis.R": {"rot": Quaternion(0.293205, 0.866127, 0.069363, 0.398803), "pos": Vector3(-0.206408, -0.228495, -0.633633), "scale": Vector3(0.999999, 1.000000, 1.000001)},
	"DEF-shin.L": {"rot": Quaternion(0.348777, -0.220004, 0.049535, 0.909670), "pos": Vector3(-0.000066, 0.198956, -0.000117), "scale": Vector3(1.575200, 0.910000, 1.308477)},
	"DEF-shin.L.001": {"rot": Quaternion(-0.047492, 0.396234, -0.010860, 0.916856), "pos": Vector3(0.004402, 0.248691, 0.044432), "scale": Vector3(1.160505, 0.904286, 1.115379)},
	"DEF-shin.R": {"rot": Quaternion(0.381449, 0.195498, -0.046957, 0.902260), "pos": Vector3(0.000055, 0.198955, -0.000111), "scale": Vector3(1.564552, 0.910000, 1.261840)},
	"DEF-shin.R.001": {"rot": Quaternion(-0.043954, -0.169468, 0.000727, 0.984555), "pos": Vector3(-0.003899, 0.251096, 0.044673), "scale": Vector3(1.145003, 0.915497, 1.125398)},
	"DEF-shoulder.L": {"rot": Quaternion(0.427592, -0.346610, 0.547193, 0.630560), "pos": Vector3(-0.065437, -0.424525, -1.316472), "scale": Vector3(1.000209, 0.999700, 1.000095)},
	"DEF-shoulder.R": {"rot": Quaternion(-0.427592, 0.346610, 0.547193, 0.630560), "pos": Vector3(0.023329, 0.383375, -1.323195), "scale": Vector3(1.000209, 0.999699, 1.000095)},
	"DEF-spine": {"rot": Quaternion(0.130992, 0.186689, 0.724153, 0.650839), "pos": Vector3(0.007964, -0.011320, 0.223678), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine.001": {"rot": Quaternion(-0.142777, -0.010795, -0.047982, 0.988532), "pos": Vector3(0.000000, 0.161687, 0.000000), "scale": Vector3(0.876278, 1.302314, 0.876279)},
	"DEF-spine.002": {"rot": Quaternion(-0.197727, -0.035825, 0.018329, 0.979431), "pos": Vector3(-0.000000, 0.146199, -0.000000), "scale": Vector3(1.167439, 0.791578, 1.123934)},
	"DEF-spine.003": {"rot": Quaternion(0.183633, -0.046583, -0.052137, 0.980505), "pos": Vector3(-0.001545, 0.132111, -0.012693), "scale": Vector3(0.983703, 0.941548, 1.077179)},
	"DEF-spine.004": {"rot": Quaternion(-0.092450, -0.009564, 0.154855, 0.983555), "pos": Vector3(-0.003279, 0.109008, -0.012228), "scale": Vector3(0.893211, 1.288209, 0.863218)},
	"DEF-spine.005": {"rot": Quaternion(-0.045255, -0.060671, 0.007007, 0.997107), "pos": Vector3(-0.002562, 0.082995, -0.014258), "scale": Vector3(0.993533, 1.023083, 0.994139)},
	"DEF-spine.006": {"rot": Quaternion(0.093363, -0.009111, -0.102779, 0.990271), "pos": Vector3(-0.003413, 0.089282, -0.012078), "scale": Vector3(1.100741, 0.782257, 1.130049)},
	"DEF-teeth.B": {"rot": Quaternion(-0.390449, -0.578775, 0.460519, 0.548171), "pos": Vector3(-0.535277, 0.074983, -1.312006), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-teeth.T": {"rot": Quaternion(-0.390449, -0.578775, 0.460519, 0.548171), "pos": Vector3(-0.559538, 0.076191, -1.331057), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-temple.L": {"rot": Quaternion(0.621243, 0.506319, -0.450448, 0.393439), "pos": Vector3(-0.682521, -1.432133, -0.043339), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-temple.R": {"rot": Quaternion(0.511954, 0.595196, -0.528341, 0.323266), "pos": Vector3(-0.661060, -1.494954, 0.174817), "scale": Vector3(1.000001, 0.999997, 1.000001)},
	"DEF-thigh.L": {"rot": Quaternion(0.971681, 0.070099, -0.018733, 0.224879), "pos": Vector3(0.079650, 0.075817, 0.019652), "scale": Vector3(0.821050, 1.106000, 0.821051)},
	"DEF-thigh.L.001": {"rot": Quaternion(0.000000, -0.225984, 0.000001, 0.974131), "pos": Vector3(-0.000010, 0.198957, -0.000134), "scale": Vector3(0.999999, 1.000001, 1.000000)},
	"DEF-thigh.R": {"rot": Quaternion(0.932899, -0.258119, 0.101501, 0.229721), "pos": Vector3(-0.079649, 0.075817, 0.019653), "scale": Vector3(0.828922, 1.106000, 0.828923)},
	"DEF-thigh.R.001": {"rot": Quaternion(0.000000, 0.203461, 0.000000, 0.979083), "pos": Vector3(0.000006, 0.198956, -0.000122), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.01.L": {"rot": Quaternion(-0.064106, 0.710029, 0.169415, 0.680476), "pos": Vector3(0.001979, -0.000950, 0.014021), "scale": Vector3(1.004672, 0.983395, 1.011777)},
	"DEF-thumb.01.R": {"rot": Quaternion(-0.067352, -0.709752, -0.171245, 0.679994), "pos": Vector3(-0.002516, -0.001685, 0.013123), "scale": Vector3(1.010141, 0.953805, 1.034492)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.195482, 0.007397, -0.029266, 0.980243), "pos": Vector3(-0.003445, 0.081320, 0.001549), "scale": Vector3(1.007416, 1.007405, 0.985015)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.193811, -0.006918, 0.029310, 0.980577), "pos": Vector3(0.001069, 0.081335, 0.003097), "scale": Vector3(1.004035, 1.025351, 0.969855)},
	"DEF-thumb.03.L": {"rot": Quaternion(0.057749, -0.018681, -0.019246, 0.997971), "pos": Vector3(-0.001754, 0.029450, 0.000353), "scale": Vector3(1.002592, 0.998347, 0.999056)},
	"DEF-thumb.03.R": {"rot": Quaternion(0.058308, 0.018345, 0.019054, 0.997948), "pos": Vector3(0.000937, 0.029479, 0.000836), "scale": Vector3(0.999789, 1.003742, 0.996468)},
	"DEF-toe.L": {"rot": Quaternion(0.000227, 0.982462, -0.186461, 0.000007), "pos": Vector3(-0.032414, 0.166354, 0.048905), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-toe.R": {"rot": Quaternion(-0.000040, 0.982406, -0.186759, 0.000059), "pos": Vector3(0.040229, 0.156584, 0.049925), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-tongue": {"rot": Quaternion(0.360814, -0.707723, -0.214912, 0.568115), "pos": Vector3(-0.539984, 1.179870, 0.746702), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-tongue.001": {"rot": Quaternion(-0.185163, -0.000000, -0.000000, 0.982708), "pos": Vector3(-0.000000, 0.019860, 0.000000), "scale": Vector3(1.000001, 0.999999, 1.000001)},
	"DEF-tongue.002": {"rot": Quaternion(-0.360018, 0.000000, 0.000000, 0.932945), "pos": Vector3(-0.000000, 0.026374, 0.000001), "scale": Vector3(0.999998, 1.000005, 0.999998)},
	"DEF-upper_arm.L": {"rot": Quaternion(0.104339, 0.478333, -0.499379, 0.714795), "pos": Vector3(0.126354, 0.197310, 0.011565), "scale": Vector3(0.857042, 1.030600, 1.103708)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(0.002646, 0.193094, -0.000772, 0.981176), "pos": Vector3(0.002395, 0.131992, -0.009291), "scale": Vector3(0.987802, 0.999689, 1.012468)},
	"DEF-upper_arm.R": {"rot": Quaternion(0.048391, -0.507721, 0.401551, 0.760681), "pos": Vector3(-0.116145, 0.235493, -0.007231), "scale": Vector3(0.867641, 1.054774, 1.065912)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(0.000649, -0.147030, 0.001177, 0.989131), "pos": Vector3(-0.002017, 0.131951, -0.010418), "scale": Vector3(1.003404, 0.999971, 0.996632)},
	"breast.L.002": {"rot": Quaternion(0.141074, 0.035071, 0.122047, 0.981821), "pos": Vector3(0.000044, 0.050634, -0.000044), "scale": Vector3(1.000312, 0.998923, 1.000764)},
	"breast.L.004": {"rot": Quaternion(0.283423, 0.222429, 0.782003, 0.508594), "pos": Vector3(0.376831, 0.004726, -1.180562), "scale": Vector3(1.000838, 0.998925, 1.000240)},
	"breast.R.002": {"rot": Quaternion(0.141074, -0.035070, -0.122047, 0.981821), "pos": Vector3(0.000028, 0.050634, 0.000055), "scale": Vector3(0.999830, 1.001050, 0.999118)},
	"breast.R.004": {"rot": Quaternion(0.151661, 0.334085, 0.445636, 0.816575), "pos": Vector3(0.204788, 0.162683, -1.201716), "scale": Vector3(0.998731, 1.001071, 1.000201)},
	"butt.l": {"rot": Quaternion(-0.076564, -0.817303, -0.095585, 0.563043), "pos": Vector3(0.008217, 0.864595, 0.292091), "scale": Vector3(0.999999, 1.000000, 1.000000)},
	"butt.r": {"rot": Quaternion(0.075382, -0.438368, -0.241547, 0.862442), "pos": Vector3(0.208210, 0.896368, 0.119127), "scale": Vector3(0.999999, 0.999999, 1.000000)},
}

## Peca (penis_hibana.glb): postura base do esqueleto da peca
## (15 ossos, locais no espaco do esqueleto, medidos no hibana_ass.blend, frame
## base 80). O no do modelo fica na identidade — a peca e posada
## como um personagem (captura a dobra da haste, que um transform
## rigido do no nao captura).
## DESVIO DELIBERADO (2026-12-10, Fidelidade V30, engajamento ass): o "root"
## foi re-mirado 24,3 deg para o eixo passar pela ancora vaginal (lateral
## 76,1 mm -> 26,9 mm no cruzamento; a haste cobre a abertura) e DEF-Bone.001
## girado em malha fechada (erro 0,37 deg) para a glande apontar +Y (eixo da
## haste vertical), em vez do gancho para o lado. Base da peca mantida a
## 8,6 mm da pelve dele. A BASE_POSE dela nao foi tocada.
const PENIS_BASE_POSE := {
	"Bone": {"rot": Quaternion(0.106102, 0.129582, 0.985815, -0.010904), "pos": Vector3(-0.015890, 0.001986, -0.025532), "scale": Vector3(1.259852, 0.829683, 1.191709)},
	"Bone.001": {"rot": Quaternion(-0.056578, -0.024395, 0.091553, 0.993892), "pos": Vector3(0.005590, 0.139135, -0.004967), "scale": Vector3(1.148128, 1.312626, 1.148244)},
	"Bone.002": {"rot": Quaternion(-0.035554, -0.060010, -0.014028, 0.997466), "pos": Vector3(0.006540, 0.130573, 0.007187), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-Bone": {"rot": Quaternion(0.100977, 0.172183, 0.979613, 0.022693), "pos": Vector3(-0.015890, 0.001986, -0.025531), "scale": Vector3(1.278381, 0.805956, 1.209559)},
	"DEF-Bone.001": {"rot": Quaternion(0.035269, -0.014285, 0.144744, 0.988737), "pos": Vector3(-0.002323, 0.137781, 0.013143), "scale": Vector3(1.220820, 1.278494, 1.167553)},
	"DEF-Bone.002": {"rot": Quaternion(-0.120448, -0.067562, -0.018729, 0.990241), "pos": Vector3(-0.000062, 0.135223, 0.000007), "scale": Vector3(0.980703, 1.031260, 1.007706)},
	"ORG-Bone": {"rot": Quaternion(0.100977, 0.172183, 0.979613, 0.022693), "pos": Vector3(-0.015890, 0.001986, -0.025531), "scale": Vector3(1.278381, 0.805956, 1.209559)},
	"ORG-Bone.001": {"rot": Quaternion(-0.045400, -0.036591, 0.186454, 0.980732), "pos": Vector3(-0.002323, 0.137781, 0.013143), "scale": Vector3(1.220820, 1.278494, 1.167553)},
	"ORG-Bone.002": {"rot": Quaternion(-0.120448, -0.067562, -0.018729, 0.990241), "pos": Vector3(-0.000062, 0.135223, 0.000007), "scale": Vector3(0.980703, 1.031260, 1.007706)},
	"balls.bone": {"rot": Quaternion(0.998003, 0.000414, -0.001969, -0.063127), "pos": Vector3(0.000080, 0.007671, -0.065414), "scale": Vector3(1.000000, 1.000707, 1.000011)},
	"root": {"rot": Quaternion(0.794864, 0.113911, -0.583005, -0.123779), "pos": Vector3(-0.000169, 0.699688, 0.035530), "scale": Vector3(1.778394, 1.649968, 1.650292)},
	"tweak_Bone": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"tweak_Bone.001": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"tweak_Bone.002": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"tweak_Bone.003": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.138604, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
}


## Acompanhamento por fase da peca (V-VAL-17 re-solve2 sobre o Fix A
## 7e38a14, ciclo 3 Fidelidade V30): o Fix A desceu a pelve dela ~105 mm
## e moveu a ancora verdadeira 124,0 mm (ride t=0 [33,8; 541,3; -59,6] ->
## [32,0; 436,3; 6,3]); as constantes re-aim antigas miravam um alvo que
## nao existe mais ali (ponta travada 114-116 mm da abertura). Re-solve em
## malha fechada por fase (clipr_solve.gd, alvo = ancora verdadeira + 15 mm
## ao longo do canal, erro <0,5 deg e <2 mm em 5 fases-sonda): rotacao MUNDO
## do root + escala do DEF-Bone, ajuste 1o+2o harmonicos (residuo 0 nas
## fases-sonda por construcao; 1o harmonico so deixava residuo ate 0,029 rad
## em RZ). ABSOLUTO (via _chan/_chan2), como o amztrack: a PENIS_BASE_POSE
## nao e a mira neutra. Grade densa verificada: s em [0.699; 0.846], sem batida no clamp
## [0,5; 1,7]. O masculino nao se move. Escala < 1 no meio do ciclo: a
## ancora vem ate a peca quando ela desce no quique (ride s 0,62 em t=0,8;
## ass s 0,70 em t=0,667/1,0) — a peca encurta em vez de engrossar.
const TRACK_S := {"c": 0.7576, "amp": 0.0736, "peak": 0.0007, "amp2": 0.0148, "peak2": 0.0004}
const TRACK_RX := {"c": 0.0343, "amp": 0.2825, "peak": 0.0010, "amp2": 0.0134, "peak2": 0.7508}
const TRACK_RY := {"c": 0.0169, "amp": 0.0487, "peak": 0.9961, "amp2": 0.0017, "peak2": 0.2483}
const TRACK_RZ := {"c": -0.0423, "amp": 0.0663, "peak": 0.4896, "amp2": 0.0023, "peak2": 0.9937}


## Acompanhamento da peca no tempo t: {"scale": float, "rot": Vector3
## (vetor de rotacao em radianos, quadro mundo), "pos": Vector3 (m)}.
func penis_track(t: float) -> Dictionary:
	var phase: float = cycle_phase(t)
	var s: float = clampf(TRACK_S["c"] + _chan(phase, TRACK_S["amp"], TRACK_S["peak"]) + _chan2(phase, TRACK_S["amp2"], TRACK_S["peak2"]), 0.5, 1.7)
	var rot := Vector3(
		TRACK_RX["c"] + _chan(phase, TRACK_RX["amp"], TRACK_RX["peak"]) + _chan2(phase, TRACK_RX["amp2"], TRACK_RX["peak2"]),
		TRACK_RY["c"] + _chan(phase, TRACK_RY["amp"], TRACK_RY["peak"]) + _chan2(phase, TRACK_RY["amp2"], TRACK_RY["peak2"]),
		TRACK_RZ["c"] + _chan(phase, TRACK_RZ["amp"], TRACK_RZ["peak"]) + _chan2(phase, TRACK_RZ["amp2"], TRACK_RZ["peak2"])
	)
	return {"scale": s, "rot": rot, "pos": Vector3.ZERO}

func penis_base_pose() -> Dictionary:
	return PENIS_BASE_POSE


func male_base_pose() -> Dictionary:
	return MALE_BASE_POSE


## Especificacao completa da pose para o Menu V2 consumir.
func spec() -> Dictionary:
	return {
		"id": POSE_ID,
		"name": POSE_NAME,
		"character": CHARACTER,
		"primary": PRIMARY_ZONE,
		"anchor": ANCHOR_KIND,
		"framing": FRAMING,
		"penis": PENIS_PATH,
		"lineart": LINEART_PATH,
		"focus_frames": Vector2i(FOCUS_START, FOCUS_END),
		"cycle_hz": CYCLE_HZ,
		"cycle_period": CYCLE_PERIOD,
		"piece_thrust": PIECE_THRUST,
		"bones": bone_names(),
	}
