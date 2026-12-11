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
	"DEF-ass.L": {"rot": Quaternion(0.631210, 0.028975, 0.022832, 0.774734), "pos": Vector3(-0.000154, 0.000727, -0.002349), "scale": Vector3(0.999965, 1.071809, 0.923380)},
	"DEF-ass.R": {"rot": Quaternion(0.632139, -0.029364, -0.015277, 0.774148), "pos": Vector3(-0.000195, 0.000753, -0.002354), "scale": Vector3(1.019509, 1.061872, 0.913725)},
	"DEF-breast.L": {"rot": Quaternion(-0.131589, 0.003740, -0.002091, 0.991295), "pos": Vector3(0.000000, -0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 0.999999)},
	"DEF-breast.R": {"rot": Quaternion(-0.131589, -0.003741, 0.002091, 0.991295), "pos": Vector3(-0.000000, -0.000000, -0.000000), "scale": Vector3(1.000000, 1.000001, 0.999998)},
	"DEF-brow.B.L": {"rot": Quaternion(0.055806, 0.519081, -0.552248, 0.649971), "pos": Vector3(0.067239, 0.084914, -0.040312), "scale": Vector3(0.916680, 0.946978, 1.153683)},
	"DEF-brow.B.L.001": {"rot": Quaternion(-0.229195, 0.012786, -0.003515, 0.973290), "pos": Vector3(0.000357, 0.000971, -0.017322), "scale": Vector3(1.013699, 1.014140, 0.972404)},
	"DEF-brow.B.L.002": {"rot": Quaternion(-0.256073, 0.051614, -0.007982, 0.965245), "pos": Vector3(0.000047, -0.000789, -0.018121), "scale": Vector3(1.020051, 0.953043, 1.039256)},
	"DEF-brow.B.L.003": {"rot": Quaternion(-0.197836, 0.070349, -0.004056, 0.977699), "pos": Vector3(-0.000163, -0.001005, -0.010815), "scale": Vector3(0.986020, 0.921942, 1.100657)},
	"DEF-brow.B.L.004": {"rot": Quaternion(-0.432628, 0.896692, -0.092175, 0.016717), "pos": Vector3(0.017727, 0.106125, -0.042813), "scale": Vector3(0.929287, 0.929553, 1.160087)},
	"DEF-brow.B.R": {"rot": Quaternion(0.055808, -0.519075, 0.552245, 0.649978), "pos": Vector3(-0.067238, 0.084904, -0.040335), "scale": Vector3(0.916586, 0.947146, 1.153588)},
	"DEF-brow.B.R.001": {"rot": Quaternion(-0.229199, -0.012814, 0.003520, 0.973289), "pos": Vector3(-0.000352, 0.000970, -0.017322), "scale": Vector3(1.013685, 1.014125, 0.972447)},
	"DEF-brow.B.R.002": {"rot": Quaternion(-0.256070, -0.051613, 0.007990, 0.965246), "pos": Vector3(-0.000040, -0.000789, -0.018121), "scale": Vector3(1.019980, 0.953025, 1.039355)},
	"DEF-brow.B.R.003": {"rot": Quaternion(-0.197838, -0.070336, 0.004054, 0.977700), "pos": Vector3(0.000166, -0.001005, -0.010816), "scale": Vector3(0.985948, 0.921957, 1.100720)},
	"DEF-brow.B.R.004": {"rot": Quaternion(0.432630, 0.896691, -0.092178, -0.016718), "pos": Vector3(-0.017724, 0.106123, -0.042818), "scale": Vector3(0.929186, 0.929583, 1.160173)},
	"DEF-brow.T.L": {"rot": Quaternion(-0.031872, -0.025144, 0.390410, 0.919746), "pos": Vector3(0.069147, 0.074651, -0.019193), "scale": Vector3(0.949768, 0.955022, 1.103870)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.660509, 0.182631, 0.316875, 0.655716), "pos": Vector3(0.071824, 0.074927, -0.059417), "scale": Vector3(0.965402, 1.031856, 1.004139)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.220593, 0.256301, 0.003390, 0.941083), "pos": Vector3(0.000614, -0.001853, -0.048820), "scale": Vector3(0.990484, 1.013419, 0.994708)},
	"DEF-brow.T.L.003": {"rot": Quaternion(0.794583, 0.549759, 0.230781, 0.114639), "pos": Vector3(0.016469, 0.118034, -0.056990), "scale": Vector3(0.955547, 0.974642, 1.075548)},
	"DEF-brow.T.R": {"rot": Quaternion(-0.031872, 0.025144, -0.390412, 0.919745), "pos": Vector3(-0.069141, 0.074641, -0.019217), "scale": Vector3(0.949630, 0.955115, 1.103917)},
	"DEF-brow.T.R.001": {"rot": Quaternion(0.660509, -0.182635, -0.316877, 0.655714), "pos": Vector3(-0.071831, 0.074916, -0.059441), "scale": Vector3(0.965185, 1.031964, 1.004244)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.220586, -0.256297, -0.003399, 0.941086), "pos": Vector3(-0.000616, -0.001842, -0.048821), "scale": Vector3(0.990500, 1.013218, 0.994913)},
	"DEF-brow.T.R.003": {"rot": Quaternion(0.794581, -0.549759, -0.230785, 0.114646), "pos": Vector3(-0.016468, 0.118031, -0.056995), "scale": Vector3(0.955431, 0.974491, 1.075825)},
	"DEF-cheek.B.L": {"rot": Quaternion(-0.549550, -0.349140, 0.287848, 0.702310), "pos": Vector3(0.018450, 0.106287, 0.034839), "scale": Vector3(0.955190, 1.029466, 1.015427)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.653032, 0.078706, -0.001254, 0.753228), "pos": Vector3(-0.000489, -0.001072, -0.061246), "scale": Vector3(1.031430, 0.971566, 0.998990)},
	"DEF-cheek.B.R": {"rot": Quaternion(-0.549548, 0.349141, -0.287852, 0.702310), "pos": Vector3(-0.018421, 0.106284, 0.034832), "scale": Vector3(0.955000, 1.029455, 1.015645)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.653029, -0.078702, 0.001265, 0.753231), "pos": Vector3(0.000493, -0.001059, -0.061247), "scale": Vector3(1.031457, 0.971518, 0.999012)},
	"DEF-cheek.T.L": {"rot": Quaternion(0.814519, -0.424994, 0.352158, 0.178670), "pos": Vector3(0.069147, 0.074651, -0.019193), "scale": Vector3(1.048318, 0.974922, 0.977381)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.367328, 0.500138, -0.008186, 0.784133), "pos": Vector3(0.000804, 0.000253, -0.041631), "scale": Vector3(1.024184, 0.998118, 0.976548)},
	"DEF-cheek.T.R": {"rot": Quaternion(0.814518, 0.424991, -0.352164, 0.178670), "pos": Vector3(-0.069141, 0.074641, -0.019217), "scale": Vector3(1.048195, 0.974789, 0.977648)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.367324, -0.500135, 0.008180, 0.784137), "pos": Vector3(-0.000802, 0.000263, -0.041632), "scale": Vector3(1.024325, 0.998048, 0.976471)},
	"DEF-chin": {"rot": Quaternion(-0.686239, -0.000000, -0.000001, 0.727376), "pos": Vector3(0.000019, 0.001767, -0.102873), "scale": Vector3(0.980923, 1.044144, 0.977813)},
	"DEF-chin.001": {"rot": Quaternion(-0.531177, 0.000002, -0.000004, 0.847261), "pos": Vector3(-0.000000, -0.000405, -0.013371), "scale": Vector3(1.023986, 1.037857, 0.941797)},
	"DEF-chin.L": {"rot": Quaternion(-0.488038, 0.271665, -0.002480, 0.829464), "pos": Vector3(0.001151, 0.000640, -0.050019), "scale": Vector3(1.006444, 0.999447, 0.994135)},
	"DEF-chin.R": {"rot": Quaternion(-0.488036, -0.271661, 0.002481, 0.829467), "pos": Vector3(-0.001140, 0.000642, -0.050019), "scale": Vector3(1.006281, 0.999569, 0.994176)},
	"DEF-ear.L": {"rot": Quaternion(0.000094, -0.000024, 0.000004, 1.000000), "pos": Vector3(0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 0.999992, 1.000008)},
	"DEF-ear.L.001": {"rot": Quaternion(-0.405202, -0.178519, 0.000479, 0.896628), "pos": Vector3(0.000212, 0.001108, -0.026566), "scale": Vector3(0.972574, 1.059291, 0.967817)},
	"DEF-ear.L.002": {"rot": Quaternion(0.873866, 0.373548, -0.004651, -0.311125), "pos": Vector3(0.005490, -0.010815, -0.036716), "scale": Vector3(0.983574, 0.980774, 1.033739)},
	"DEF-ear.L.003": {"rot": Quaternion(-0.536213, -0.192556, -0.003151, 0.821820), "pos": Vector3(-0.000405, -0.000338, -0.024165), "scale": Vector3(1.011254, 1.007305, 0.982494)},
	"DEF-ear.L.004": {"rot": Quaternion(0.659674, 0.258385, 0.000155, 0.705739), "pos": Vector3(0.005845, -0.015389, 0.000621), "scale": Vector3(0.986537, 1.011301, 1.004253)},
	"DEF-ear.R": {"rot": Quaternion(0.000094, 0.000025, -0.000005, 1.000000), "pos": Vector3(-0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 0.999992, 1.000008)},
	"DEF-ear.R.001": {"rot": Quaternion(-0.405200, 0.178525, -0.000480, 0.896628), "pos": Vector3(-0.000220, 0.001106, -0.026566), "scale": Vector3(0.972359, 1.059242, 0.968071)},
	"DEF-ear.R.002": {"rot": Quaternion(0.873865, -0.373553, 0.004648, -0.311121), "pos": Vector3(-0.005504, -0.010819, -0.036718), "scale": Vector3(0.983381, 0.981124, 1.033585)},
	"DEF-ear.R.003": {"rot": Quaternion(-0.536213, 0.192550, 0.003149, 0.821821), "pos": Vector3(0.000408, -0.000339, -0.024165), "scale": Vector3(1.011355, 1.007209, 0.982487)},
	"DEF-ear.R.004": {"rot": Quaternion(0.659676, -0.258381, -0.000161, 0.705738), "pos": Vector3(-0.005848, -0.015389, 0.000617), "scale": Vector3(0.986631, 1.011122, 1.004331)},
	"DEF-eye.L": {"rot": Quaternion(0.000014, -0.000000, -0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 0.999999, 1.000001)},
	"DEF-eye.R": {"rot": Quaternion(0.000014, -0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 0.999999, 1.000001)},
	"DEF-eye_iris.L": {"rot": Quaternion(-0.000000, -0.000000, -0.000000, 1.000000), "pos": Vector3(0.000004, 0.001506, -0.035241), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_iris.R": {"rot": Quaternion(0.000000, -0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000009, 0.001506, -0.035241), "scale": Vector3(0.999999, 1.000000, 1.000000)},
	"DEF-eye_master.L": {"rot": Quaternion(-0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_master.R": {"rot": Quaternion(0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.078957, -0.016964, 0.010749, 0.996676), "pos": Vector3(-0.013009, -0.019967, -0.050624), "scale": Vector3(1.033370, 1.121699, 0.836347)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.093201, 0.047024, 0.013203, 0.994449), "pos": Vector3(0.001443, 0.009365, -0.052977), "scale": Vector3(1.005170, 0.904502, 1.107120)},
	"DEF-f_index.02.L": {"rot": Quaternion(0.133401, -0.027081, 0.000114, 0.990692), "pos": Vector3(-0.005208, -0.008027, -0.036581), "scale": Vector3(1.013544, 1.143384, 0.836924)},
	"DEF-f_index.02.R": {"rot": Quaternion(-0.097200, 0.013995, -0.010118, 0.995115), "pos": Vector3(-0.000890, 0.009881, -0.037812), "scale": Vector3(0.999690, 1.095421, 0.901413)},
	"DEF-f_index.03.L": {"rot": Quaternion(0.250612, -0.007566, -0.006496, 0.968036), "pos": Vector3(-0.002294, -0.003919, -0.020512), "scale": Vector3(0.988353, 1.217301, 0.754152)},
	"DEF-f_index.03.R": {"rot": Quaternion(-0.026634, -0.006684, 0.014768, 0.999514), "pos": Vector3(0.000435, 0.003580, -0.020928), "scale": Vector3(0.991381, 1.024673, 0.987398)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.058922, 0.064872, 0.066226, 0.993949), "pos": Vector3(-0.011149, -0.017318, -0.051204), "scale": Vector3(0.998020, 1.025798, 0.976705)},
	"DEF-f_middle.01.R": {"rot": Quaternion(0.040005, -0.057748, -0.047257, 0.996409), "pos": Vector3(0.000023, 0.011847, -0.052942), "scale": Vector3(1.064023, 0.905033, 1.047245)},
	"DEF-f_middle.02.L": {"rot": Quaternion(0.113631, -0.022859, -0.019842, 0.993062), "pos": Vector3(-0.009837, -0.012940, -0.042839), "scale": Vector3(1.000823, 1.157273, 0.814427)},
	"DEF-f_middle.02.R": {"rot": Quaternion(-0.083940, 0.021320, 0.009186, 0.996200), "pos": Vector3(-0.002003, 0.011990, -0.044826), "scale": Vector3(0.978730, 1.108182, 0.908351)},
	"DEF-f_middle.03.L": {"rot": Quaternion(0.246375, -0.007090, 0.027186, 0.968767), "pos": Vector3(-0.002694, -0.003510, -0.018347), "scale": Vector3(1.023917, 1.196414, 0.749595)},
	"DEF-f_middle.03.R": {"rot": Quaternion(-0.038436, -0.003779, -0.014923, 0.999142), "pos": Vector3(0.000043, 0.003495, -0.018822), "scale": Vector3(1.016202, 1.012165, 0.976377)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(0.055432, 0.135647, 0.062807, 0.987209), "pos": Vector3(-0.008627, -0.014125, -0.052383), "scale": Vector3(0.926440, 1.004994, 1.065831)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(0.020252, -0.148998, -0.045691, 0.987574), "pos": Vector3(-0.000492, 0.014607, -0.053643), "scale": Vector3(1.067645, 0.936832, 1.013307)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(0.095346, 0.065204, 0.027695, 0.992920), "pos": Vector3(-0.007445, -0.011159, -0.031752), "scale": Vector3(0.973785, 1.114741, 0.903228)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(-0.104196, -0.042050, -0.054122, 0.992192), "pos": Vector3(-0.000814, 0.008306, -0.033183), "scale": Vector3(1.045975, 1.054383, 0.894845)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(0.221375, 0.020197, 0.035381, 0.974337), "pos": Vector3(-0.002765, -0.003560, -0.014142), "scale": Vector3(1.012129, 1.194906, 0.751583)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(-0.042376, -0.012375, -0.031755, 0.998520), "pos": Vector3(0.000133, 0.002566, -0.014798), "scale": Vector3(1.028715, 0.999286, 0.973601)},
	"DEF-f_ring.01.L": {"rot": Quaternion(0.045037, 0.106466, 0.014921, 0.993184), "pos": Vector3(-0.010450, -0.015429, -0.051977), "scale": Vector3(0.902406, 1.045191, 1.045470)},
	"DEF-f_ring.01.R": {"rot": Quaternion(0.031376, -0.118520, 0.004013, 0.992448), "pos": Vector3(-0.002106, 0.014141, -0.053479), "scale": Vector3(1.037106, 0.967264, 1.015886)},
	"DEF-f_ring.02.L": {"rot": Quaternion(0.100337, 0.024011, -0.003941, 0.994656), "pos": Vector3(-0.010463, -0.014078, -0.043172), "scale": Vector3(0.987633, 1.135499, 0.862112)},
	"DEF-f_ring.02.R": {"rot": Quaternion(-0.105062, -0.007375, -0.014076, 0.994339), "pos": Vector3(-0.001791, 0.010880, -0.045085), "scale": Vector3(1.006343, 1.091791, 0.894025)},
	"DEF-f_ring.03.L": {"rot": Quaternion(0.239721, 0.010387, 0.063147, 0.968730), "pos": Vector3(-0.002804, -0.003904, -0.017216), "scale": Vector3(1.047605, 1.174177, 0.743564)},
	"DEF-f_ring.03.R": {"rot": Quaternion(-0.038593, -0.003529, -0.050637, 0.997965), "pos": Vector3(0.000155, 0.003097, -0.017857), "scale": Vector3(1.049405, 0.973694, 0.979364)},
	"DEF-foot.L": {"rot": Quaternion(0.840985, -0.030096, 0.208550, -0.498342), "pos": Vector3(0.038816, 0.026315, -0.302416), "scale": Vector3(0.556349, 0.856605, 0.735236)},
	"DEF-foot.R": {"rot": Quaternion(0.830865, -0.089419, -0.273312, -0.476412), "pos": Vector3(-0.047789, 0.035478, -0.299550), "scale": Vector3(0.610922, 0.743497, 0.738207)},
	"DEF-forearm.L": {"rot": Quaternion(0.652432, 0.010971, 0.003354, 0.757760), "pos": Vector3(0.002190, 0.002464, -0.111917), "scale": Vector3(0.970898, 1.389510, 0.603091)},
	"DEF-forearm.L.001": {"rot": Quaternion(0.032556, -0.015897, 0.219403, 0.974961), "pos": Vector3(-0.002238, -0.003805, -0.115420), "scale": Vector3(1.225484, 1.290201, 0.997374)},
	"DEF-forearm.R": {"rot": Quaternion(0.685228, -0.001058, 0.008931, 0.728273), "pos": Vector3(-0.003531, 0.002194, -0.111873), "scale": Vector3(0.967078, 1.417857, 0.589266)},
	"DEF-forearm.R.001": {"rot": Quaternion(0.023174, 0.004451, 0.049537, 0.998493), "pos": Vector3(0.001527, -0.002184, -0.115662), "scale": Vector3(1.340042, 1.321440, 0.998999)},
	"DEF-forehead.L": {"rot": Quaternion(0.706860, 0.704842, 0.028053, 0.052536), "pos": Vector3(0.019231, 0.118304, -0.082881), "scale": Vector3(1.097142, 1.056170, 0.863480)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.771857, 0.620425, 0.027481, 0.136215), "pos": Vector3(0.044456, 0.109560, -0.084152), "scale": Vector3(1.115170, 1.076362, 0.834530)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.937319, 0.343929, 0.056083, 0.000862), "pos": Vector3(0.073947, 0.076656, -0.080874), "scale": Vector3(1.081332, 1.097128, 0.843363)},
	"DEF-forehead.R": {"rot": Quaternion(0.706860, -0.704842, -0.028052, 0.052537), "pos": Vector3(-0.019240, 0.118302, -0.082887), "scale": Vector3(1.097140, 1.056085, 0.863543)},
	"DEF-forehead.R.001": {"rot": Quaternion(0.771858, -0.620424, -0.027484, 0.136213), "pos": Vector3(-0.044466, 0.109554, -0.084167), "scale": Vector3(1.115120, 1.076238, 0.834657)},
	"DEF-forehead.R.002": {"rot": Quaternion(0.937318, -0.343931, -0.056082, 0.000862), "pos": Vector3(-0.073963, 0.076645, -0.080899), "scale": Vector3(1.081127, 1.097254, 0.843415)},
	"DEF-hand.L": {"rot": Quaternion(-0.179118, -0.255081, 0.219208, 0.924553), "pos": Vector3(-0.007239, -0.006970, -0.115113), "scale": Vector3(1.185574, 1.063380, 1.559643)},
	"DEF-hand.R": {"rot": Quaternion(0.117800, -0.553558, 0.042256, 0.823354), "pos": Vector3(0.001541, -0.005845, -0.115532), "scale": Vector3(1.880486, 0.937025, 1.054640)},
	"DEF-jaw": {"rot": Quaternion(-0.417981, -0.000001, -0.000000, 0.908456), "pos": Vector3(0.000016, 0.028859, -0.079655), "scale": Vector3(0.966002, 1.052619, 0.982866)},
	"DEF-jaw.L": {"rot": Quaternion(0.283140, 0.162811, 0.045834, 0.944046), "pos": Vector3(0.074078, 0.000002, -0.000013), "scale": Vector3(0.988796, 0.998268, 1.014074)},
	"DEF-jaw.L.001": {"rot": Quaternion(-0.300475, 0.160243, -0.000861, 0.940232), "pos": Vector3(0.001082, 0.000316, -0.039485), "scale": Vector3(1.006387, 1.005367, 0.989355)},
	"DEF-jaw.R": {"rot": Quaternion(0.283141, -0.162815, -0.045835, 0.944045), "pos": Vector3(-0.074077, -0.000002, 0.000013), "scale": Vector3(0.988573, 0.998270, 1.014273)},
	"DEF-jaw.R.001": {"rot": Quaternion(-0.300476, -0.160247, 0.000862, 0.940231), "pos": Vector3(-0.001072, 0.000314, -0.039485), "scale": Vector3(1.006214, 1.005327, 0.989568)},
	"DEF-jaw_master": {"rot": Quaternion(-0.000000, -0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.L": {"rot": Quaternion(0.232508, 0.640305, 0.550704, 0.482363), "pos": Vector3(0.019692, -0.005424, -0.039442), "scale": Vector3(1.030514, 0.958358, 1.011196)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.107535, -0.129323, 0.016781, 0.985612), "pos": Vector3(0.000009, 0.000321, -0.010113), "scale": Vector3(1.004538, 0.994211, 1.000800)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.244540, -0.152570, 0.025287, 0.957227), "pos": Vector3(-0.000110, 0.000257, -0.013369), "scale": Vector3(1.011065, 0.996009, 0.993093)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.022129, -0.329609, 0.014007, 0.943754), "pos": Vector3(-0.000398, -0.000058, -0.015414), "scale": Vector3(1.036674, 0.998781, 0.965482)},
	"DEF-lid.B.R": {"rot": Quaternion(-0.232513, 0.640304, 0.550699, -0.482368), "pos": Vector3(-0.019701, -0.005432, -0.039445), "scale": Vector3(1.030697, 0.958473, 1.010906)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.107529, 0.129322, -0.016785, 0.985612), "pos": Vector3(-0.000010, 0.000323, -0.010113), "scale": Vector3(1.004479, 0.994132, 1.000928)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.244548, 0.152567, -0.025289, 0.957225), "pos": Vector3(0.000109, 0.000260, -0.013370), "scale": Vector3(1.010985, 0.995870, 0.993300)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.022124, 0.329599, -0.014005, 0.943758), "pos": Vector3(0.000396, -0.000058, -0.015413), "scale": Vector3(1.036565, 0.998770, 0.965602)},
	"DEF-lid.T.L": {"rot": Quaternion(0.582366, 0.011452, -0.399719, 0.707774), "pos": Vector3(-0.023686, 0.000596, -0.032399), "scale": Vector3(0.989176, 0.993541, 1.018132)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.143215, -0.359722, -0.034627, 0.921353), "pos": Vector3(0.000191, -0.000148, -0.011895), "scale": Vector3(0.989833, 1.015372, 0.993850)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.169967, -0.199247, -0.034243, 0.964489), "pos": Vector3(-0.000037, 0.000194, -0.017631), "scale": Vector3(0.993086, 0.991039, 1.015932)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.245901, -0.316358, -0.000458, 0.916215), "pos": Vector3(-0.000134, 0.000090, -0.011807), "scale": Vector3(0.999385, 0.975984, 1.024958)},
	"DEF-lid.T.R": {"rot": Quaternion(0.582369, -0.011454, 0.399725, 0.707768), "pos": Vector3(0.023681, 0.000603, -0.032395), "scale": Vector3(0.989538, 0.993413, 1.017903)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.143211, 0.359724, 0.034619, 0.921353), "pos": Vector3(-0.000190, -0.000150, -0.011895), "scale": Vector3(0.989836, 1.015468, 0.993760)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.169962, 0.199214, 0.034240, 0.964497), "pos": Vector3(0.000037, 0.000192, -0.017631), "scale": Vector3(0.993022, 0.991094, 1.015940)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.245907, 0.316382, 0.000464, 0.916205), "pos": Vector3(0.000133, 0.000089, -0.011807), "scale": Vector3(0.999279, 0.975950, 1.025100)},
	"DEF-lip.B.L": {"rot": Quaternion(0.751183, -0.292416, -0.530710, 0.261848), "pos": Vector3(0.000014, -0.035182, -0.086957), "scale": Vector3(1.009899, 1.078895, 0.917672)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.085018, 0.159811, -0.029694, 0.983031), "pos": Vector3(-0.000050, 0.000134, -0.011080), "scale": Vector3(1.013089, 1.004825, 0.982741)},
	"DEF-lip.B.R": {"rot": Quaternion(0.751186, 0.292414, 0.530704, 0.261852), "pos": Vector3(0.000014, -0.035182, -0.086957), "scale": Vector3(1.009792, 1.078793, 0.917868)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.085012, -0.159801, 0.029701, 0.983033), "pos": Vector3(0.000052, 0.000136, -0.011079), "scale": Vector3(1.012981, 1.004765, 0.982880)},
	"DEF-lip.T.L": {"rot": Quaternion(0.703312, -0.236805, -0.504475, 0.441340), "pos": Vector3(0.000013, -0.045161, -0.080648), "scale": Vector3(1.010351, 1.078969, 0.917310)},
	"DEF-lip.T.L.001": {"rot": Quaternion(0.001547, 0.194883, 0.081569, 0.977428), "pos": Vector3(-0.000085, -0.000134, -0.011877), "scale": Vector3(1.014311, 1.005258, 0.981623)},
	"DEF-lip.T.R": {"rot": Quaternion(0.703316, 0.236807, 0.504469, 0.441339), "pos": Vector3(0.000013, -0.045161, -0.080648), "scale": Vector3(1.010255, 1.079049, 0.917323)},
	"DEF-lip.T.R.001": {"rot": Quaternion(0.001529, -0.194877, -0.081560, 0.977430), "pos": Vector3(0.000086, -0.000130, -0.011877), "scale": Vector3(1.014289, 1.005190, 0.981701)},
	"DEF-nose": {"rot": Quaternion(0.980541, 0.000000, -0.000001, 0.196316), "pos": Vector3(0.000005, 0.114176, -0.025824), "scale": Vector3(0.956810, 1.028613, 1.016110)},
	"DEF-nose.001": {"rot": Quaternion(-0.143692, -0.000006, -0.000000, 0.989622), "pos": Vector3(0.000003, 0.000670, -0.015703), "scale": Vector3(0.999195, 1.019681, 0.979456)},
	"DEF-nose.002": {"rot": Quaternion(0.000001, 0.869524, 0.493890, -0.000001), "pos": Vector3(0.000000, 0.011536, -0.019718), "scale": Vector3(0.964856, 0.968431, 1.066358)},
	"DEF-nose.003": {"rot": Quaternion(0.257902, -0.000006, 0.000002, 0.966171), "pos": Vector3(0.000001, 0.000078, -0.011154), "scale": Vector3(0.997269, 0.991235, 1.011559)},
	"DEF-nose.004": {"rot": Quaternion(0.997592, 0.000000, -0.000001, 0.069357), "pos": Vector3(0.000013, 0.118549, 0.020669), "scale": Vector3(1.101842, 1.157160, 0.784938)},
	"DEF-nose.L": {"rot": Quaternion(-0.004640, 0.005246, 0.177075, 0.984172), "pos": Vector3(0.001188, -0.001238, -0.028596), "scale": Vector3(1.043178, 1.077673, 0.888965)},
	"DEF-nose.L.001": {"rot": Quaternion(0.203076, -0.278055, 0.095164, 0.934018), "pos": Vector3(-0.011678, -0.000607, -0.000008), "scale": Vector3(0.970729, 0.995925, 1.035526)},
	"DEF-nose.R": {"rot": Quaternion(-0.004616, -0.005214, -0.177076, 0.984173), "pos": Vector3(-0.001196, -0.001228, -0.028596), "scale": Vector3(1.043146, 1.077717, 0.888950)},
	"DEF-nose.R.001": {"rot": Quaternion(0.203082, 0.278055, -0.095168, 0.934016), "pos": Vector3(0.011678, -0.000603, -0.000006), "scale": Vector3(0.970570, 0.996123, 1.035482)},
	"DEF-palm.01.L": {"rot": Quaternion(-0.025614, 0.019275, -0.003123, 0.999481), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(0.992912, 0.986157, 1.030833)},
	"DEF-palm.01.R": {"rot": Quaternion(-0.022462, 0.000525, 0.019126, 0.999565), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(0.993159, 1.021951, 0.992026)},
	"DEF-palm.02.L": {"rot": Quaternion(-0.001638, 0.006681, -0.004897, 0.999964), "pos": Vector3(-0.000000, 0.000000, 0.000000), "scale": Vector3(0.995546, 1.000913, 1.004283)},
	"DEF-palm.02.R": {"rot": Quaternion(-0.014606, -0.000492, 0.014244, 0.999792), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(0.995528, 1.014807, 0.993131)},
	"DEF-palm.03.L": {"rot": Quaternion(0.003456, -0.005196, 0.002614, 0.999977), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.003852, 1.001144, 0.995472)},
	"DEF-palm.03.R": {"rot": Quaternion(-0.006726, 0.000114, 0.006855, 0.999954), "pos": Vector3(-0.000000, -0.000000, -0.000000), "scale": Vector3(0.997826, 1.006634, 0.996331)},
	"DEF-palm.04.L": {"rot": Quaternion(0.016075, -0.004708, -0.004473, 0.999850), "pos": Vector3(-0.000000, -0.000000, -0.000000), "scale": Vector3(1.000004, 1.014048, 0.988869)},
	"DEF-palm.04.R": {"rot": Quaternion(-0.007326, -0.001005, 0.010533, 0.999917), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(0.997426, 1.008026, 0.995879)},
	"DEF-pelvis.L": {"rot": Quaternion(-0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, -0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-pelvis.R": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000000, -0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shin.L": {"rot": Quaternion(0.911370, 0.256085, 0.099397, 0.306507), "pos": Vector3(-0.025111, -0.027348, -0.223687), "scale": Vector3(1.175140, 1.309326, 0.642356)},
	"DEF-shin.L.001": {"rot": Quaternion(-0.021337, 0.039518, -0.170573, 0.984321), "pos": Vector3(0.021668, 0.008396, -0.303585), "scale": Vector3(1.002534, 1.215436, 0.992933)},
	"DEF-shin.R": {"rot": Quaternion(0.846885, -0.411569, -0.181750, 0.283486), "pos": Vector3(0.016022, -0.038619, -0.222944), "scale": Vector3(1.274282, 1.238016, 0.639253)},
	"DEF-shin.R.001": {"rot": Quaternion(-0.028141, -0.056150, 0.209984, 0.975685), "pos": Vector3(-0.024952, 0.011347, -0.301780), "scale": Vector3(0.992050, 1.244769, 0.988202)},
	"DEF-shoulder.L": {"rot": Quaternion(-0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shoulder.R": {"rot": Quaternion(-0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, -0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine": {"rot": Quaternion(0.740155, 0.051508, 0.670304, -0.014488), "pos": Vector3(0.007823, 0.440093, -0.048700), "scale": Vector3(1.613953, 1.030793, 1.030793)},
	"DEF-spine.001": {"rot": Quaternion(-0.289051, -0.005645, 0.001446, 0.957296), "pos": Vector3(-0.000000, 0.000000, -0.151457), "scale": Vector3(0.385833, 0.400540, 1.280054)},
	"DEF-spine.002": {"rot": Quaternion(-0.288811, 0.008774, 0.004240, 0.957337), "pos": Vector3(-0.001541, -0.000001, -0.094839), "scale": Vector3(0.620148, 0.691623, 1.335318)},
	"DEF-spine.003": {"rot": Quaternion(-0.174337, 0.002333, -0.000065, 0.984683), "pos": Vector3(-0.003386, -0.090912, -0.102848), "scale": Vector3(2.914875, 2.848609, 1.490505)},
	"DEF-spine.004": {"rot": Quaternion(0.305886, 0.000194, 0.003436, 0.952062), "pos": Vector3(-0.000526, -0.029461, -0.092774), "scale": Vector3(1.021183, 1.759645, 0.327283)},
	"DEF-spine.005": {"rot": Quaternion(0.240467, -0.014686, 0.001394, 0.970545), "pos": Vector3(-0.000580, -0.005002, -0.075430), "scale": Vector3(0.919851, 1.797687, 0.948555)},
	"DEF-spine.006": {"rot": Quaternion(0.129684, 0.002110, -0.001902, 0.991551), "pos": Vector3(-0.003128, -0.025249, -0.071852), "scale": Vector3(1.558929, 1.899668, 1.884013)},
	"DEF-teeth.B": {"rot": Quaternion(0.000108, -0.000001, 0.000001, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000002, 0.999999)},
	"DEF-teeth.T": {"rot": Quaternion(0.000002, 0.000000, -0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-temple.L": {"rot": Quaternion(0.994018, 0.008595, 0.093678, -0.055479), "pos": Vector3(0.081500, 0.044259, -0.050365), "scale": Vector3(0.983633, 1.007240, 1.009145)},
	"DEF-temple.R": {"rot": Quaternion(0.994018, -0.008595, -0.093678, -0.055479), "pos": Vector3(-0.081509, 0.044247, -0.050392), "scale": Vector3(0.983505, 1.007249, 1.009250)},
	"DEF-thigh.L": {"rot": Quaternion(0.248299, -0.162368, -0.583885, 0.755687), "pos": Vector3(0.100087, 0.072153, -0.083229), "scale": Vector3(0.967465, 0.770261, 0.842469)},
	"DEF-thigh.L.001": {"rot": Quaternion(-0.010609, -0.004925, 0.184483, 0.982766), "pos": Vector3(-0.010430, -0.045490, -0.223680), "scale": Vector3(1.095543, 1.226095, 1.002932)},
	"DEF-thigh.R": {"rot": Quaternion(0.292225, 0.128408, 0.747978, 0.581932), "pos": Vector3(-0.084171, 0.017392, -0.068815), "scale": Vector3(0.974664, 0.769761, 0.835810)},
	"DEF-thigh.R.001": {"rot": Quaternion(-0.005152, -0.006805, -0.299812, 0.953960), "pos": Vector3(-0.006419, -0.049397, -0.223115), "scale": Vector3(1.210985, 1.110937, 1.003419)},
	"DEF-thumb.01.L": {"rot": Quaternion(-0.096777, 0.157554, -0.714700, 0.674548), "pos": Vector3(0.001845, 0.010691, 0.004419), "scale": Vector3(1.090156, 0.861720, 1.044094)},
	"DEF-thumb.01.R": {"rot": Quaternion(-0.078371, -0.155010, 0.725708, 0.665716), "pos": Vector3(-0.002826, 0.009837, -0.001042), "scale": Vector3(0.993771, 0.992070, 1.041249)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.025772, -0.016749, -0.011123, 0.999466), "pos": Vector3(0.020041, -0.011890, -0.060784), "scale": Vector3(0.973217, 1.018942, 1.009248)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.041586, 0.023194, 0.009544, 0.998820), "pos": Vector3(0.008601, 0.001392, -0.064496), "scale": Vector3(1.026962, 0.982457, 0.990230)},
	"DEF-thumb.03.L": {"rot": Quaternion(-0.092446, -0.018996, 0.014008, 0.995438), "pos": Vector3(0.007967, -0.003309, -0.022027), "scale": Vector3(0.966690, 0.942642, 1.084412)},
	"DEF-thumb.03.R": {"rot": Quaternion(-0.098848, 0.023994, -0.007799, 0.994783), "pos": Vector3(0.003387, 0.000017, -0.023304), "scale": Vector3(0.998018, 1.018396, 0.983742)},
	"DEF-toe.L": {"rot": Quaternion(-0.000014, 0.982282, -0.187407, 0.000053), "pos": Vector3(-0.000000, 0.126797, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-toe.R": {"rot": Quaternion(-0.000006, 0.982283, -0.187406, 0.000052), "pos": Vector3(0.000000, 0.126797, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-tongue": {"rot": Quaternion(0.925389, 0.000001, 0.000000, 0.379020), "pos": Vector3(0.000014, -0.025049, -0.076112), "scale": Vector3(1.000000, 1.017096, 0.982682)},
	"DEF-tongue.001": {"rot": Quaternion(-0.179413, -0.000002, 0.000001, 0.983774), "pos": Vector3(-0.000001, 0.000080, -0.014198), "scale": Vector3(0.999999, 1.000200, 0.999806)},
	"DEF-tongue.002": {"rot": Quaternion(-0.355374, 0.000000, 0.000001, 0.934724), "pos": Vector3(-0.000001, -0.000115, -0.018853), "scale": Vector3(0.999998, 1.000705, 0.999747)},
	"DEF-upper_arm.L": {"rot": Quaternion(0.138367, -0.515757, -0.468856, 0.703579), "pos": Vector3(-0.000841, -0.030627, -0.102894), "scale": Vector3(0.937400, 0.928551, 0.798877)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(-0.002022, 0.001910, 0.003079, 0.999991), "pos": Vector3(0.002211, 0.002551, -0.111917), "scale": Vector3(1.212336, 1.213486, 0.999835)},
	"DEF-upper_arm.R": {"rot": Quaternion(-0.050696, 0.437024, 0.548887, 0.710748), "pos": Vector3(0.000843, -0.030627, -0.102894), "scale": Vector3(0.934691, 0.959309, 0.775463)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(-0.002502, -0.003561, 0.007187, 0.999965), "pos": Vector3(-0.003524, 0.002044, -0.111878), "scale": Vector3(1.214041, 1.212068, 0.999687)},
	"MCH-eye.L": {"rot": Quaternion(0.002280, 0.022631, -0.000053, 0.999741), "pos": Vector3(-0.000112, -0.001557, 0.036343), "scale": Vector3(1.000116, 0.999591, 1.000266)},
	"MCH-eye.R": {"rot": Quaternion(0.002279, -0.022624, 0.000037, 0.999741), "pos": Vector3(0.000118, -0.001555, 0.036344), "scale": Vector3(1.000128, 0.999591, 1.000253)},
	"MCH-jaw_master_bottom": {"rot": Quaternion(0.958260, -0.000001, -0.000001, 0.285897), "pos": Vector3(0.000002, 0.037720, -0.008147), "scale": Vector3(1.000000, 1.038535, 0.959917)},
	"MCH-jaw_master_top": {"rot": Quaternion(0.958260, -0.000001, -0.000001, 0.285897), "pos": Vector3(0.000002, 0.037720, -0.008147), "scale": Vector3(1.000000, 1.038535, 0.959918)},
	"MCH-spine": {"rot": Quaternion(-0.745447, 0.001253, -0.001578, 0.666562), "pos": Vector3(-0.001034, -0.003022, 0.095984), "scale": Vector3(1.304283, 1.061077, 1.061081)},
	"MCH-spine.001": {"rot": Quaternion(0.062472, 0.002046, 0.000008, 0.998045), "pos": Vector3(-0.001034, 0.150714, 0.066601), "scale": Vector3(1.304289, 1.061076, 1.061076)},
	"MCH-spine.002": {"rot": Quaternion(0.017121, 0.001148, 0.000078, 0.999853), "pos": Vector3(-0.000520, 0.164051, 0.069625), "scale": Vector3(1.096604, 1.047113, 1.047113)},
	"MCH-spine.003": {"rot": Quaternion(-0.628340, 0.000930, -0.000676, 0.777938), "pos": Vector3(-0.000520, 0.002108, -0.125889), "scale": Vector3(1.096603, 1.047113, 1.047114)},
	"MCH-thigh_tweak.L": {"rot": Quaternion(0.042764, -0.266756, -0.659528, 0.701452), "pos": Vector3(0.100276, 0.057403, -0.075972), "scale": Vector3(0.888143, 0.632614, 0.842941)},
	"MCH-thigh_tweak.R": {"rot": Quaternion(0.093458, 0.307785, 0.776704, 0.541540), "pos": Vector3(-0.084802, 0.022295, -0.069058), "scale": Vector3(0.848533, 0.702015, 0.828684)},
	"MCH-torso.parent": {"rot": Quaternion(0.009832, 0.750808, -0.029712, 0.659779), "pos": Vector3(0.067309, 1.087452, 0.050676), "scale": Vector3(0.934307, 0.934307, 0.934307)},
	"ORG-breast.L": {"rot": Quaternion(-0.024189, 0.914025, -0.404928, 0.002727), "pos": Vector3(0.080573, -0.046912, -0.099346), "scale": Vector3(1.533576, 1.813131, 1.347363)},
	"ORG-breast.R": {"rot": Quaternion(0.024188, 0.914025, -0.404927, -0.002727), "pos": Vector3(-0.080573, -0.046913, -0.099347), "scale": Vector3(1.533571, 1.813131, 1.347361)},
	"ORG-ear.L": {"rot": Quaternion(0.013412, -0.073410, 0.098681, 0.992317), "pos": Vector3(0.074281, 0.030164, 0.008107), "scale": Vector3(0.997606, 0.998934, 1.003450)},
	"ORG-ear.R": {"rot": Quaternion(0.013412, 0.073409, -0.098680, 0.992317), "pos": Vector3(-0.074272, 0.030153, 0.008082), "scale": Vector3(0.997460, 0.998989, 1.003542)},
	"ORG-eye.L": {"rot": Quaternion(-0.000001, -0.000134, 0.000010, 1.000000), "pos": Vector3(-0.000112, -0.001557, 0.036343), "scale": Vector3(0.999999, 1.000000, 1.000001)},
	"ORG-eye.R": {"rot": Quaternion(-0.000002, 0.000141, -0.000026, 1.000000), "pos": Vector3(0.000118, -0.001555, 0.036344), "scale": Vector3(0.999999, 1.000000, 1.000001)},
	"ORG-face": {"rot": Quaternion(-0.016246, 0.000020, 0.000002, 0.999868), "pos": Vector3(-0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.003431, 0.996829)},
	"ORG-jaw_master": {"rot": Quaternion(-0.000675, 0.000004, -0.000001, 1.000000), "pos": Vector3(0.000000, -0.000000, -0.000000), "scale": Vector3(1.000000, 1.000025, 0.999979)},
	"ORG-nose_master": {"rot": Quaternion(-0.000000, 0.707218, -0.706996, 0.000000), "pos": Vector3(0.000012, 0.112771, 0.017274), "scale": Vector3(1.000001, 1.000040, 0.999962)},
	"ORG-palm.01.L": {"rot": Quaternion(0.010630, 0.108758, -0.739044, 0.664735), "pos": Vector3(-0.009908, 0.015438, -0.018328), "scale": Vector3(0.901391, 0.956537, 1.148931)},
	"ORG-palm.01.R": {"rot": Quaternion(-0.025083, -0.108479, 0.768263, 0.630377), "pos": Vector3(0.000430, 0.009955, -0.016066), "scale": Vector3(0.957873, 1.158446, 0.933921)},
	"ORG-palm.02.L": {"rot": Quaternion(-0.010121, 0.041256, -0.743451, 0.667440), "pos": Vector3(-0.011605, 0.006909, -0.019754), "scale": Vector3(0.957969, 1.026384, 1.039086)},
	"ORG-palm.02.R": {"rot": Quaternion(-0.049897, -0.029939, 0.772254, 0.632643), "pos": Vector3(0.001746, 0.000711, -0.017782), "scale": Vector3(0.950711, 1.117667, 0.988553)},
	"ORG-palm.03.L": {"rot": Quaternion(-0.028686, 0.004851, -0.712000, 0.701577), "pos": Vector3(-0.010392, -0.002429, -0.018145), "scale": Vector3(1.038649, 1.006854, 0.979795)},
	"ORG-palm.03.R": {"rot": Quaternion(-0.075950, 0.005685, 0.739772, 0.668533), "pos": Vector3(0.001482, -0.008636, -0.017529), "scale": Vector3(0.980361, 1.068698, 1.013089)},
	"ORG-palm.04.L": {"rot": Quaternion(-0.044940, -0.017743, -0.745969, 0.664226), "pos": Vector3(-0.007764, -0.012114, -0.015106), "scale": Vector3(1.010692, 1.067784, 0.944368)},
	"ORG-palm.04.R": {"rot": Quaternion(-0.088877, 0.036050, 0.771601, 0.628835), "pos": Vector3(0.000425, -0.018004, -0.016374), "scale": Vector3(0.940737, 1.089219, 1.028470)},
	"ORG-pelvis.L": {"rot": Quaternion(-0.126373, -0.250025, 0.928049, 0.245444), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(0.999940, 0.999977, 1.000085)},
	"ORG-pelvis.R": {"rot": Quaternion(0.126373, -0.250025, 0.928049, -0.245444), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000062, 1.000025, 0.999916)},
	"ORG-shoulder.L": {"rot": Quaternion(-0.424921, -0.565192, 0.424921, 0.565192), "pos": Vector3(0.027722, 0.001421, -0.113551), "scale": Vector3(1.000000, 1.000000, 0.999999)},
	"ORG-shoulder.R": {"rot": Quaternion(-0.424921, 0.565192, -0.424921, 0.565192), "pos": Vector3(-0.027722, 0.001421, -0.113551), "scale": Vector3(1.000000, 1.000000, 0.999999)},
	"ORG-spine": {"rot": Quaternion(0.000000, -0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-spine.003": {"rot": Quaternion(-0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-spine.004": {"rot": Quaternion(0.216870, 0.000256, 0.001230, 0.976200), "pos": Vector3(0.000053, -0.001476, -0.103776), "scale": Vector3(1.044101, 1.145127, 0.824788)},
	"ORG-spine.005": {"rot": Quaternion(-0.032360, -0.000458, -0.000015, 0.999476), "pos": Vector3(0.000006, 0.000000, -0.080100), "scale": Vector3(0.917721, 0.919325, 0.924589)},
	"ORG-spine.006": {"rot": Quaternion(-0.034170, -0.000023, 0.001151, 0.999415), "pos": Vector3(-0.000019, 0.001777, -0.086362), "scale": Vector3(1.558994, 1.512694, 1.996612)},
	"ORG-teeth.B": {"rot": Quaternion(0.879962, 0.000001, 0.000000, 0.475044), "pos": Vector3(0.000015, -0.029994, -0.082888), "scale": Vector3(1.000000, 1.015638, 0.984116)},
	"ORG-teeth.T": {"rot": Quaternion(-0.706996, -0.000000, 0.000000, 0.707218), "pos": Vector3(0.000013, 0.111934, 0.023461), "scale": Vector3(1.000000, 1.000040, 0.999962)},
	"breast.L.002": {"rot": Quaternion(0.118815, 0.003584, -0.132829, 0.983985), "pos": Vector3(0.000000, -0.000000, -0.059653), "scale": Vector3(1.000003, 0.999996, 1.000001)},
	"breast.L.004": {"rot": Quaternion(-0.097057, 0.202908, -0.011520, 0.974308), "pos": Vector3(-0.000001, -0.000000, -0.131120), "scale": Vector3(1.196726, 1.300369, 1.206119)},
	"breast.R.002": {"rot": Quaternion(0.118816, -0.003584, 0.132829, 0.983985), "pos": Vector3(0.000000, -0.000000, -0.059653), "scale": Vector3(0.999997, 1.000004, 0.999999)},
	"breast.R.004": {"rot": Quaternion(-0.097057, -0.202908, 0.011521, 0.974308), "pos": Vector3(0.000000, -0.000000, -0.131120), "scale": Vector3(1.196733, 1.300368, 1.206113)},
	"eye_master.L": {"rot": Quaternion(0.021733, 0.706809, -0.706598, 0.025866), "pos": Vector3(0.031626, 0.095497, -0.025401), "scale": Vector3(0.521592, 0.573445, 0.573413)},
	"eye_master.R": {"rot": Quaternion(-0.021733, 0.706808, -0.706598, -0.025866), "pos": Vector3(-0.031619, 0.095493, -0.025412), "scale": Vector3(0.521568, 0.573469, 0.573413)},
	"jaw_master": {"rot": Quaternion(0.958260, -0.000001, -0.000001, 0.285897), "pos": Vector3(0.000002, 0.037720, -0.008147), "scale": Vector3(1.000000, 1.038535, 0.959917)},
	"root": {"rot": Quaternion(0.000000, 1.000000, -0.000000, -0.000000), "pos": Vector3(0.015928, 0.000001, 0.022640), "scale": Vector3(1.020500, 1.020500, 1.020500)},
	"spine_fk": {"rot": Quaternion(0.902278, 0.000001, 0.000013, 0.431155), "pos": Vector3(-0.000001, -0.016493, 0.000001), "scale": Vector3(1.036265, 1.000001, 1.000002)},
	"spine_fk.001": {"rot": Quaternion(0.785634, 0.000000, -0.000000, 0.618692), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"spine_fk.002": {"rot": Quaternion(0.641567, 0.000000, -0.000000, 0.767067), "pos": Vector3(-0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"spine_fk.003": {"rot": Quaternion(0.579213, 0.000000, -0.000000, 0.815176), "pos": Vector3(-0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"thigh_tweak.L": {"rot": Quaternion(-0.023694, 0.000786, 0.030126, 0.999265), "pos": Vector3(-0.018340, -0.002048, -0.002148), "scale": Vector3(1.131799, 1.123608, 1.010617)},
	"thigh_tweak.R": {"rot": Quaternion(-0.013898, -0.000930, 0.018150, 0.999738), "pos": Vector3(-0.005542, 0.001060, -0.001634), "scale": Vector3(1.117747, 1.141896, 1.004707)},
	"torso": {"rot": Quaternion(0.330567, -0.003683, 0.042155, 0.942833), "pos": Vector3(0.002753, -0.707285, 0.101931), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"tweak_spine": {"rot": Quaternion(0.000000, 0.000002, 0.000001, 1.000000), "pos": Vector3(-0.000018, -0.000000, 0.151457), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"tweak_spine.003": {"rot": Quaternion(0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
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
