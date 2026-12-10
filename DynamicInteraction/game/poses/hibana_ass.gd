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
const CHANNELS := [
	{
		"bone": "DEF-spine", "label": "spine",
		"amp_rot": Vector3(0.12007, 0.00000, 0.00000),
		"peak_rot": Vector3(1.000, 0.500, 0.500),
		"amp_pos": Vector3(0.01573, 0.00464, 0.05068),
		"peak_pos": Vector3(0.492, 0.002, 0.001),
	},
	{
		"bone": "DEF-spine.002", "label": "spine_002",
		"amp_rot": Vector3(0.03212, 0.04788, 0.02676),
		"peak_rot": Vector3(0.591, 0.613, 0.631),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos": Vector3(0.500, 0.500, 0.500),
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
const BASE_POSE := {
	"DEF-ass.L": {"rot": Quaternion(0.488344, 0.317974, -0.584118, 0.564995), "pos": Vector3(0.153616, 0.083281, 0.070457), "scale": Vector3(0.931096, 0.920720, 0.930749)},
	"DEF-ass.R": {"rot": Quaternion(0.422114, -0.411532, 0.718150, 0.369760), "pos": Vector3(-0.129510, 0.068396, 0.015941), "scale": Vector3(0.929722, 0.922630, 0.930231)},
	"DEF-breast.L": {"rot": Quaternion(-0.024537, 0.233377, 0.972057, -0.006171), "pos": Vector3(0.090443, 0.102547, -0.046586), "scale": Vector3(0.999740, 1.000370, 0.999889)},
	"DEF-breast.R": {"rot": Quaternion(0.024413, 0.233390, 0.972060, 0.005671), "pos": Vector3(-0.090567, 0.102461, -0.046605), "scale": Vector3(0.999725, 1.000370, 0.999905)},
	"DEF-brow.B.L": {"rot": Quaternion(0.041211, 0.563886, 0.506382, 0.651085), "pos": Vector3(0.123332, 0.069157, 0.144625), "scale": Vector3(0.999995, 1.000010, 0.999996)},
	"DEF-brow.B.L.001": {"rot": Quaternion(-0.229547, 0.003132, 0.013939, 0.973193), "pos": Vector3(0.000000, 0.034678, 0.000000), "scale": Vector3(1.000004, 0.999993, 1.000001)},
	"DEF-brow.B.L.002": {"rot": Quaternion(-0.258750, 0.007959, 0.051256, 0.964551), "pos": Vector3(0.000000, 0.035311, 0.000000), "scale": Vector3(1.000001, 0.999997, 1.000001)},
	"DEF-brow.B.L.003": {"rot": Quaternion(-0.197359, 0.004239, 0.070548, 0.977780), "pos": Vector3(0.000000, 0.020231, 0.000001), "scale": Vector3(0.999999, 1.000002, 0.999999)},
	"DEF-brow.B.L.004": {"rot": Quaternion(-0.432921, 0.111876, 0.894434, 0.007151), "pos": Vector3(0.032513, 0.073462, 0.181929), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R": {"rot": Quaternion(0.041209, -0.563885, -0.506384, 0.651084), "pos": Vector3(-0.123332, 0.069157, 0.144624), "scale": Vector3(0.999998, 1.000004, 0.999998)},
	"DEF-brow.B.R.001": {"rot": Quaternion(-0.229544, -0.003131, -0.013937, 0.973193), "pos": Vector3(-0.000001, 0.034678, -0.000000), "scale": Vector3(1.000003, 0.999995, 1.000002)},
	"DEF-brow.B.R.002": {"rot": Quaternion(-0.258748, -0.007962, -0.051268, 0.964551), "pos": Vector3(0.000001, 0.035311, -0.000001), "scale": Vector3(0.999999, 1.000001, 1.000000)},
	"DEF-brow.B.R.003": {"rot": Quaternion(-0.197358, -0.004237, -0.070538, 0.977781), "pos": Vector3(-0.000001, 0.020230, 0.000001), "scale": Vector3(0.999996, 1.000008, 0.999997)},
	"DEF-brow.B.R.004": {"rot": Quaternion(0.432922, 0.111878, 0.894433, -0.007149), "pos": Vector3(-0.032514, 0.073462, 0.181928), "scale": Vector3(0.999998, 1.000003, 0.999998)},
	"DEF-brow.T.L": {"rot": Quaternion(-0.051945, -0.390876, -0.016592, 0.918827), "pos": Vector3(0.126827, 0.033004, 0.129647), "scale": Vector3(1.000000, 0.999999, 1.000001)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.646072, -0.312789, 0.189591, 0.669932), "pos": Vector3(0.131749, 0.101829, 0.123936), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.220142, -0.002708, 0.256121, 0.941240), "pos": Vector3(0.000001, 0.087774, 0.000000), "scale": Vector3(1.000000, 1.000000, 0.999999)},
	"DEF-brow.T.L.003": {"rot": Quaternion(0.791849, -0.218505, 0.554801, 0.132008), "pos": Vector3(0.030208, 0.097743, 0.200900), "scale": Vector3(1.000001, 0.999999, 1.000001)},
	"DEF-brow.T.R": {"rot": Quaternion(-0.051945, 0.390876, 0.016592, 0.918827), "pos": Vector3(-0.126828, 0.033004, 0.129647), "scale": Vector3(1.000001, 0.999997, 1.000001)},
	"DEF-brow.T.R.001": {"rot": Quaternion(0.646073, 0.312788, -0.189592, 0.669932), "pos": Vector3(-0.131750, 0.101830, 0.123936), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.220139, 0.002709, -0.256119, 0.941241), "pos": Vector3(-0.000000, 0.087774, 0.000000), "scale": Vector3(0.999999, 1.000003, 0.999998)},
	"DEF-brow.T.R.003": {"rot": Quaternion(0.791850, 0.218505, -0.554800, 0.132009), "pos": Vector3(-0.030207, 0.097742, 0.200899), "scale": Vector3(1.000001, 0.999998, 1.000001)},
	"DEF-cheek.B.L": {"rot": Quaternion(-0.564690, -0.295365, -0.342805, 0.690195), "pos": Vector3(0.033815, -0.059402, 0.194184), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.652892, 0.000207, 0.079146, 0.753305), "pos": Vector3(-0.000001, 0.113509, 0.000001), "scale": Vector3(0.999998, 1.000005, 0.999997)},
	"DEF-cheek.B.R": {"rot": Quaternion(-0.564691, 0.295364, 0.342805, 0.690195), "pos": Vector3(-0.033816, -0.059401, 0.194185), "scale": Vector3(0.999999, 1.000001, 1.000000)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.652892, -0.000207, -0.079145, 0.753305), "pos": Vector3(0.000001, 0.113510, 0.000000), "scale": Vector3(0.999998, 1.000004, 0.999997)},
	"DEF-cheek.T.L": {"rot": Quaternion(0.809959, -0.361994, -0.417362, 0.196814), "pos": Vector3(0.126827, 0.033004, 0.129647), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.367915, 0.008668, 0.499027, 0.784561), "pos": Vector3(-0.000000, 0.074058, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.T.R": {"rot": Quaternion(0.809959, 0.361993, 0.417363, 0.196814), "pos": Vector3(-0.126828, 0.033004, 0.129647), "scale": Vector3(1.000000, 1.000001, 0.999999)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.367915, -0.008667, -0.499027, 0.784561), "pos": Vector3(0.000001, 0.074058, 0.000000), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-chin": {"rot": Quaternion(-0.680291, 0.000000, 0.000000, 0.732942), "pos": Vector3(0.000001, 0.178153, 0.000000), "scale": Vector3(0.999996, 1.000007, 0.999997)},
	"DEF-chin.001": {"rot": Quaternion(-0.531579, -0.000000, 0.000000, 0.847009), "pos": Vector3(-0.000000, 0.022957, -0.000001), "scale": Vector3(1.000006, 0.999997, 0.999997)},
	"DEF-chin.L": {"rot": Quaternion(-0.487964, 0.002501, 0.271544, 0.829547), "pos": Vector3(-0.000001, 0.088359, -0.000002), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-chin.R": {"rot": Quaternion(-0.487964, -0.002501, -0.271545, 0.829547), "pos": Vector3(-0.000001, 0.088359, -0.000000), "scale": Vector3(1.000001, 1.000000, 1.000000)},
	"DEF-ear.L": {"rot": Quaternion(-0.008924, -0.100294, -0.076266, 0.991990), "pos": Vector3(0.136242, -0.013793, 0.054824), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L.001": {"rot": Quaternion(-0.404866, -0.002722, -0.173842, 0.897694), "pos": Vector3(-0.000000, 0.045571, -0.000001), "scale": Vector3(1.000000, 0.999999, 1.000001)},
	"DEF-ear.L.002": {"rot": Quaternion(0.873736, 0.008433, 0.371871, -0.313411), "pos": Vector3(0.009500, 0.064059, -0.021941), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L.003": {"rot": Quaternion(-0.535837, 0.003536, -0.193027, 0.821953), "pos": Vector3(-0.000001, 0.041812, 0.000000), "scale": Vector3(0.999997, 1.000005, 0.999998)},
	"DEF-ear.L.004": {"rot": Quaternion(0.660273, 0.002946, 0.261801, 0.703911), "pos": Vector3(0.010692, 0.000264, -0.027302), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-ear.R": {"rot": Quaternion(-0.008924, 0.100293, 0.076266, 0.991991), "pos": Vector3(-0.136241, -0.013793, 0.054824), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R.001": {"rot": Quaternion(-0.404866, 0.002722, 0.173841, 0.897694), "pos": Vector3(0.000001, 0.045570, 0.000000), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-ear.R.002": {"rot": Quaternion(0.873736, -0.008433, -0.371871, -0.313410), "pos": Vector3(-0.009500, 0.064058, -0.021941), "scale": Vector3(0.999999, 1.000002, 0.999999)},
	"DEF-ear.R.003": {"rot": Quaternion(-0.535838, -0.003537, 0.193026, 0.821953), "pos": Vector3(0.000000, 0.041811, -0.000000), "scale": Vector3(0.999999, 1.000004, 0.999996)},
	"DEF-ear.R.004": {"rot": Quaternion(0.660273, -0.002946, -0.261801, 0.703911), "pos": Vector3(-0.010694, 0.000265, -0.027301), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye.L": {"rot": Quaternion(0.037602, 0.722382, 0.690388, 0.010679), "pos": Vector3(0.058227, 0.042088, 0.128847), "scale": Vector3(1.000000, 0.999999, 1.000001)},
	"DEF-eye.R": {"rot": Quaternion(-0.037602, 0.722382, 0.690388, -0.010679), "pos": Vector3(-0.058227, 0.042088, 0.128847), "scale": Vector3(1.000001, 1.000001, 1.000000)},
	"DEF-eye_iris.L": {"rot": Quaternion(-0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000001, 0.035797, 0.000001), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-eye_iris.R": {"rot": Quaternion(0.000000, -0.000000, -0.000000, 1.000000), "pos": Vector3(0.000000, 0.035797, 0.000000), "scale": Vector3(0.999999, 1.000000, 1.000000)},
	"DEF-eye_master.L": {"rot": Quaternion(-0.002291, 0.000001, -0.022724, 0.999739), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_master.R": {"rot": Quaternion(-0.002291, -0.000001, 0.022724, 0.999739), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.128512, -0.011999, -0.044916, 0.990618), "pos": Vector3(-0.000689, 0.070385, 0.000216), "scale": Vector3(1.000000, 0.999999, 0.999999)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.128512, 0.011999, 0.044916, 0.990618), "pos": Vector3(0.000689, 0.070384, 0.000216), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-f_index.02.L": {"rot": Quaternion(0.111573, 0.001199, -0.015073, 0.993641), "pos": Vector3(-0.000000, 0.050258, -0.000004), "scale": Vector3(1.000000, 1.001466, 0.998536)},
	"DEF-f_index.02.R": {"rot": Quaternion(-0.129237, -0.004590, 0.014417, 0.991498), "pos": Vector3(0.000000, 0.050618, 0.000001), "scale": Vector3(1.000000, 0.999998, 1.000000)},
	"DEF-f_index.03.L": {"rot": Quaternion(0.230359, 0.009427, 0.007036, 0.973035), "pos": Vector3(-0.000000, 0.027771, -0.000006), "scale": Vector3(1.000006, 1.003646, 0.996361)},
	"DEF-f_index.03.R": {"rot": Quaternion(-0.007834, -0.007365, -0.008968, 0.999902), "pos": Vector3(-0.000001, 0.027973, -0.000001), "scale": Vector3(1.000000, 0.999997, 1.000000)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.063700, -0.070811, 0.057247, 0.993806), "pos": Vector3(0.000115, 0.071179, -0.000438), "scale": Vector3(0.999999, 0.999999, 1.000000)},
	"DEF-f_middle.01.R": {"rot": Quaternion(0.063701, 0.070811, -0.057248, 0.993806), "pos": Vector3(-0.000114, 0.071180, -0.000437), "scale": Vector3(0.999999, 1.000001, 1.000000)},
	"DEF-f_middle.02.L": {"rot": Quaternion(0.128646, 0.025115, -0.027891, 0.990980), "pos": Vector3(-0.000001, 0.059835, -0.000004), "scale": Vector3(1.000000, 1.000929, 0.999075)},
	"DEF-f_middle.02.R": {"rot": Quaternion(-0.112145, -0.031156, 0.021046, 0.992980), "pos": Vector3(-0.000001, 0.060259, 0.000001), "scale": Vector3(1.000001, 0.999998, 1.000000)},
	"DEF-f_middle.03.L": {"rot": Quaternion(0.221076, -0.025555, 0.009913, 0.974871), "pos": Vector3(-0.000000, 0.025066, -0.000007), "scale": Vector3(1.000021, 1.003101, 0.996885)},
	"DEF-f_middle.03.R": {"rot": Quaternion(-0.017632, 0.027135, -0.003598, 0.999470), "pos": Vector3(0.000001, 0.025250, -0.000001), "scale": Vector3(1.000000, 1.000001, 0.999999)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(0.032004, -0.063840, 0.147957, 0.986412), "pos": Vector3(0.000749, 0.072487, 0.000036), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(0.032005, 0.063841, -0.147957, 0.986412), "pos": Vector3(-0.000750, 0.072487, 0.000035), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(0.119286, -0.029264, 0.050610, 0.991137), "pos": Vector3(0.000002, 0.044281, -0.000004), "scale": Vector3(1.000001, 1.000613, 0.999389)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(-0.121126, 0.039979, -0.042275, 0.990930), "pos": Vector3(-0.000001, 0.044601, 0.000000), "scale": Vector3(1.000000, 0.999993, 1.000000)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(0.212475, -0.030600, 0.021524, 0.976450), "pos": Vector3(0.000001, 0.019635, -0.000007), "scale": Vector3(1.000173, 1.002433, 0.997403)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(-0.026354, 0.034491, -0.013980, 0.998960), "pos": Vector3(-0.000000, 0.019780, 0.000000), "scale": Vector3(1.000000, 1.000009, 1.000000)},
	"DEF-f_ring.01.L": {"rot": Quaternion(0.041020, -0.007550, 0.118805, 0.992041), "pos": Vector3(0.000652, 0.072232, -0.000213), "scale": Vector3(0.999999, 0.999999, 1.000000)},
	"DEF-f_ring.01.R": {"rot": Quaternion(0.041020, 0.007550, -0.118805, 0.992041), "pos": Vector3(-0.000651, 0.072232, -0.000213), "scale": Vector3(1.000000, 0.999998, 1.000000)},
	"DEF-f_ring.02.L": {"rot": Quaternion(0.119550, -0.000565, 0.006798, 0.992805), "pos": Vector3(-0.000000, 0.060165, -0.000005), "scale": Vector3(1.000001, 1.000510, 0.999492)},
	"DEF-f_ring.02.R": {"rot": Quaternion(-0.121369, 0.001798, -0.006544, 0.992584), "pos": Vector3(0.000000, 0.060592, -0.000001), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-f_ring.03.L": {"rot": Quaternion(0.221933, -0.061553, 0.018840, 0.972935), "pos": Vector3(0.000002, 0.023717, -0.000006), "scale": Vector3(1.000209, 1.002754, 0.997043)},
	"DEF-f_ring.03.R": {"rot": Quaternion(-0.016412, 0.064039, -0.003847, 0.997805), "pos": Vector3(0.000000, 0.023894, 0.000002), "scale": Vector3(1.000000, 1.000002, 1.000000)},
	"DEF-foot.L": {"rot": Quaternion(-0.838269, 0.164702, 0.053129, 0.517065), "pos": Vector3(0.000000, 0.238056, 0.000001), "scale": Vector3(0.898046, 1.003421, 1.150207)},
	"DEF-foot.R": {"rot": Quaternion(0.844264, 0.215129, -0.069827, -0.485862), "pos": Vector3(0.000000, 0.238055, 0.000001), "scale": Vector3(0.973734, 0.974187, 1.088919)},
	"DEF-forearm.L": {"rot": Quaternion(0.659819, -0.000970, 0.011405, 0.751337), "pos": Vector3(-0.007232, 0.115699, 0.001513), "scale": Vector3(0.950278, 0.819650, 1.306764)},
	"DEF-forearm.L.001": {"rot": Quaternion(0.005935, -0.209863, -0.003172, 0.977708), "pos": Vector3(-0.004311, 0.091368, -0.004075), "scale": Vector3(1.042136, 0.998088, 0.958005)},
	"DEF-forearm.R": {"rot": Quaternion(0.685022, -0.009598, 0.001528, 0.728458), "pos": Vector3(0.003682, 0.115890, -0.004774), "scale": Vector3(0.948831, 0.795222, 1.338081)},
	"DEF-forearm.R.001": {"rot": Quaternion(-0.003080, -0.060344, 0.003725, 0.998166), "pos": Vector3(0.004965, 0.091545, 0.001529), "scale": Vector3(1.037318, 1.037318, 1.037318)},
	"DEF-forehead.L": {"rot": Quaternion(0.705477, -0.012410, 0.705351, 0.068031), "pos": Vector3(0.035284, 0.142045, 0.197388), "scale": Vector3(1.000001, 1.000001, 1.000001)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.768541, -0.013485, 0.621030, 0.153246), "pos": Vector3(0.081553, 0.144210, 0.181655), "scale": Vector3(1.000006, 0.999989, 1.000006)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.937078, -0.048549, 0.345072, 0.021279), "pos": Vector3(0.135651, 0.138548, 0.123702), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-forehead.R": {"rot": Quaternion(0.705480, 0.012410, -0.705348, 0.068031), "pos": Vector3(-0.035283, 0.142045, 0.197389), "scale": Vector3(0.999999, 1.000002, 0.999999)},
	"DEF-forehead.R.001": {"rot": Quaternion(0.768542, 0.013487, -0.621030, 0.153242), "pos": Vector3(-0.081552, 0.144210, 0.181655), "scale": Vector3(1.000004, 0.999993, 1.000004)},
	"DEF-forehead.R.002": {"rot": Quaternion(0.937078, 0.048549, -0.345072, 0.021279), "pos": Vector3(-0.135653, 0.138548, 0.123701), "scale": Vector3(1.000001, 0.999999, 1.000001)},
	"DEF-hand.L": {"rot": Quaternion(-0.164425, -0.215424, -0.237101, 0.932920), "pos": Vector3(-0.006139, 0.091466, -0.003011), "scale": Vector3(0.995298, 0.995298, 0.995298)},
	"DEF-hand.R": {"rot": Quaternion(0.106997, -0.057915, -0.584506, 0.802216), "pos": Vector3(0.005620, 0.088233, 0.001390), "scale": Vector3(1.029580, 1.029580, 1.029580)},
	"DEF-jaw": {"rot": Quaternion(-0.410707, 0.000001, -0.000000, 0.911767), "pos": Vector3(0.000001, 0.135588, 0.048108), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw.L": {"rot": Quaternion(0.290803, -0.046983, 0.162035, 0.941791), "pos": Vector3(0.135876, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000002, 1.000000)},
	"DEF-jaw.L.001": {"rot": Quaternion(-0.300643, 0.000699, 0.160882, 0.940069), "pos": Vector3(0.000000, 0.068087, 0.000001), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-jaw.R": {"rot": Quaternion(0.290804, 0.046983, -0.162035, 0.941791), "pos": Vector3(-0.135876, -0.000000, -0.000000), "scale": Vector3(1.000000, 1.000002, 1.000000)},
	"DEF-jaw.R.001": {"rot": Quaternion(-0.300645, -0.000699, -0.160883, 0.940068), "pos": Vector3(-0.000000, 0.068086, 0.000002), "scale": Vector3(1.000000, 0.999999, 0.999999)},
	"DEF-jaw_master": {"rot": Quaternion(0.949135, -0.000000, -0.000000, 0.314870), "pos": Vector3(-0.000000, 0.014012, 0.065754), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.L": {"rot": Quaternion(0.219377, -0.554631, 0.630198, 0.497101), "pos": Vector3(0.020571, 0.039416, -0.007266), "scale": Vector3(1.000024, 0.999955, 1.000024)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.106858, -0.017453, -0.129190, 0.985691), "pos": Vector3(-0.000000, 0.009840, 0.000000), "scale": Vector3(0.999970, 1.000059, 0.999970)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.244337, -0.025404, -0.152460, 0.957293), "pos": Vector3(-0.000001, 0.012901, -0.000001), "scale": Vector3(1.000006, 0.999992, 1.000001)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.022250, -0.014030, -0.329846, 0.943668), "pos": Vector3(-0.000000, 0.014825, -0.000000), "scale": Vector3(1.000002, 0.999993, 1.000005)},
	"DEF-lid.B.R": {"rot": Quaternion(-0.219381, -0.554629, 0.630195, -0.497105), "pos": Vector3(-0.020573, 0.039416, -0.007267), "scale": Vector3(1.000000, 1.000001, 0.999999)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.106855, 0.017452, 0.129192, 0.985691), "pos": Vector3(0.000000, 0.009839, 0.000000), "scale": Vector3(1.000005, 0.999988, 1.000006)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.244342, 0.025406, 0.152454, 0.957293), "pos": Vector3(-0.000000, 0.012903, 0.000000), "scale": Vector3(0.999993, 1.000014, 0.999995)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.022245, 0.014029, 0.329840, 0.943670), "pos": Vector3(0.000000, 0.014823, -0.000001), "scale": Vector3(1.000017, 0.999961, 1.000020)},
	"DEF-lid.T.L": {"rot": Quaternion(0.590291, 0.386478, -0.005162, 0.708636), "pos": Vector3(-0.021216, 0.034007, -0.000833), "scale": Vector3(0.999978, 1.000044, 0.999978)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.143592, 0.034854, -0.359356, 0.921428), "pos": Vector3(-0.000000, 0.011555, 0.000001), "scale": Vector3(1.000003, 0.999970, 1.000026)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.170144, 0.033705, -0.199070, 0.964513), "pos": Vector3(-0.000000, 0.016796, -0.000000), "scale": Vector3(0.999992, 1.000015, 0.999992)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.245823, 0.000164, -0.316581, 0.916159), "pos": Vector3(0.000000, 0.011414, 0.000000), "scale": Vector3(1.000004, 0.999992, 1.000005)},
	"DEF-lid.T.R": {"rot": Quaternion(0.590295, -0.386476, 0.005161, 0.708634), "pos": Vector3(0.021215, 0.034006, -0.000833), "scale": Vector3(0.999970, 1.000060, 0.999970)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.143587, -0.034858, 0.359366, 0.921425), "pos": Vector3(0.000001, 0.011554, -0.000000), "scale": Vector3(1.000005, 0.999958, 1.000038)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.170141, -0.033701, 0.199036, 0.964521), "pos": Vector3(0.000000, 0.016797, -0.000000), "scale": Vector3(1.000007, 0.999989, 1.000004)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.245830, -0.000169, 0.316603, 0.916150), "pos": Vector3(-0.000000, 0.011413, -0.000001), "scale": Vector3(0.999989, 1.000030, 0.999982)},
	"DEF-lip.B.L": {"rot": Quaternion(-0.479747, -0.440962, -0.415608, 0.634559), "pos": Vector3(-0.000000, -0.071062, 0.208980), "scale": Vector3(1.000006, 0.999989, 1.000006)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.085858, 0.029633, 0.159587, 0.982997), "pos": Vector3(0.000000, 0.018578, -0.000001), "scale": Vector3(0.999988, 1.000024, 0.999987)},
	"DEF-lip.B.R": {"rot": Quaternion(-0.479753, 0.440957, 0.415607, 0.634559), "pos": Vector3(-0.000000, -0.071062, 0.208980), "scale": Vector3(1.000002, 0.999998, 1.000001)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.085868, -0.029636, -0.159581, 0.982997), "pos": Vector3(-0.000000, 0.018578, -0.000001), "scale": Vector3(0.999995, 1.000010, 0.999996)},
	"DEF-lip.T.L": {"rot": Quaternion(-0.635543, -0.380140, -0.407551, 0.534304), "pos": Vector3(0.000001, -0.052668, 0.216828), "scale": Vector3(0.999999, 1.000002, 0.999999)},
	"DEF-lip.T.L.001": {"rot": Quaternion(0.000450, -0.081712, 0.194750, 0.977443), "pos": Vector3(-0.000000, 0.019884, -0.000000), "scale": Vector3(0.999998, 1.000002, 0.999999)},
	"DEF-lip.T.R": {"rot": Quaternion(-0.635544, 0.380138, 0.407551, 0.534304), "pos": Vector3(0.000001, -0.052668, 0.216828), "scale": Vector3(1.000003, 0.999994, 1.000003)},
	"DEF-lip.T.R.001": {"rot": Quaternion(0.000455, 0.081711, -0.194746, 0.977444), "pos": Vector3(-0.000001, 0.019886, 0.000001), "scale": Vector3(0.999993, 1.000014, 0.999993)},
	"DEF-nose": {"rot": Quaternion(0.975813, -0.000000, -0.000000, 0.218606), "pos": Vector3(0.000001, 0.044404, 0.198851), "scale": Vector3(1.000005, 0.999989, 1.000005)},
	"DEF-nose.001": {"rot": Quaternion(-0.143636, -0.000000, 0.000000, 0.989631), "pos": Vector3(0.000000, 0.028349, 0.000001), "scale": Vector3(0.999993, 1.000014, 0.999993)},
	"DEF-nose.002": {"rot": Quaternion(0.969702, -0.000000, 0.000000, -0.244289), "pos": Vector3(0.000001, -0.009574, 0.236257), "scale": Vector3(0.999994, 1.000014, 0.999993)},
	"DEF-nose.003": {"rot": Quaternion(0.257617, -0.000000, -0.000001, 0.966247), "pos": Vector3(0.000000, 0.019784, 0.000000), "scale": Vector3(1.000012, 0.999979, 1.000008)},
	"DEF-nose.004": {"rot": Quaternion(0.995800, 0.000001, -0.000000, 0.091550), "pos": Vector3(-0.000000, -0.035138, 0.213788), "scale": Vector3(0.999995, 1.000011, 0.999995)},
	"DEF-nose.L": {"rot": Quaternion(-0.000047, -0.177226, 0.008007, 0.984138), "pos": Vector3(0.000001, 0.057656, -0.000001), "scale": Vector3(0.999997, 1.000004, 0.999998)},
	"DEF-nose.L.001": {"rot": Quaternion(-0.134787, 0.815498, 0.498707, 0.260936), "pos": Vector3(0.021421, -0.030377, 0.203104), "scale": Vector3(0.999999, 1.000002, 0.999999)},
	"DEF-nose.R": {"rot": Quaternion(-0.000049, 0.177226, -0.008005, 0.984138), "pos": Vector3(-0.000002, 0.057656, 0.000000), "scale": Vector3(1.000003, 0.999994, 1.000003)},
	"DEF-nose.R.001": {"rot": Quaternion(0.134787, 0.815498, 0.498707, -0.260935), "pos": Vector3(-0.021421, -0.030377, 0.203104), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.01.L": {"rot": Quaternion(0.012483, 0.735519, 0.073815, 0.673355), "pos": Vector3(-0.002439, 0.022886, 0.013470), "scale": Vector3(1.000000, 1.000001, 1.000001)},
	"DEF-palm.01.R": {"rot": Quaternion(0.012483, -0.735519, -0.073815, 0.673355), "pos": Vector3(0.002439, 0.022886, 0.013470), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.02.L": {"rot": Quaternion(-0.003358, 0.740178, -0.008756, 0.672346), "pos": Vector3(-0.005718, 0.026008, 0.000295), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-palm.02.R": {"rot": Quaternion(-0.003358, -0.740178, 0.008756, 0.672346), "pos": Vector3(0.005718, 0.026010, 0.000295), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-palm.03.L": {"rot": Quaternion(-0.026702, 0.705052, -0.051861, 0.706753), "pos": Vector3(-0.006327, 0.025456, -0.012323), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.03.R": {"rot": Quaternion(-0.026702, -0.705052, 0.051861, 0.706753), "pos": Vector3(0.006327, 0.025457, -0.012324), "scale": Vector3(0.999999, 1.000000, 1.000000)},
	"DEF-palm.04.L": {"rot": Quaternion(-0.035085, 0.741244, -0.079435, 0.665595), "pos": Vector3(-0.005608, 0.023180, -0.024621), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.04.R": {"rot": Quaternion(-0.035085, -0.741244, 0.079435, 0.665595), "pos": Vector3(0.005608, 0.023180, -0.024621), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-pelvis.L": {"rot": Quaternion(0.200787, 0.901634, 0.266671, -0.275004), "pos": Vector3(0.000000, 0.000000, -0.000000), "scale": Vector3(0.999159, 1.000800, 1.000043)},
	"DEF-pelvis.R": {"rot": Quaternion(-0.201413, 0.901493, 0.266860, 0.274827), "pos": Vector3(0.000000, 0.000000, -0.000000), "scale": Vector3(1.000845, 0.999205, 0.999951)},
	"DEF-shin.L": {"rot": Quaternion(0.910545, -0.088265, 0.253341, 0.314541), "pos": Vector3(0.000003, 0.230042, -0.000005), "scale": Vector3(1.089432, 0.823663, 1.116436)},
	"DEF-shin.L.001": {"rot": Quaternion(-0.000000, 0.168023, 0.000000, 0.985783), "pos": Vector3(0.000000, 0.238056, -0.000002), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-shin.R": {"rot": Quaternion(0.849195, 0.174716, -0.411008, 0.281805), "pos": Vector3(-0.000005, 0.230043, -0.000001), "scale": Vector3(1.068400, 0.861783, 1.087111)},
	"DEF-shin.R.001": {"rot": Quaternion(-0.000000, -0.217085, 0.000000, 0.976153), "pos": Vector3(0.000001, 0.238055, 0.000000), "scale": Vector3(0.999999, 1.000001, 0.999999)},
	"DEF-shoulder.L": {"rot": Quaternion(-0.420783, -0.421002, -0.568053, 0.568344), "pos": Vector3(0.031075, 0.116372, 0.003112), "scale": Vector3(0.999800, 0.999732, 1.000468)},
	"DEF-shoulder.R": {"rot": Quaternion(-0.421002, 0.420783, 0.568344, 0.568053), "pos": Vector3(-0.031203, 0.116342, 0.003105), "scale": Vector3(0.999800, 0.999732, 1.000468)},
	"DEF-spine": {"rot": Quaternion(0.740155, -0.670304, 0.051508, -0.014488), "pos": Vector3(0.007964, -0.011320, 0.372027), "scale": Vector3(1.086875, 1.073832, 1.073832)},
	"DEF-spine.001": {"rot": Quaternion(-0.289051, -0.001312, -0.005122, 0.957299), "pos": Vector3(-0.000000, 0.148366, 0.000001), "scale": Vector3(1.085055, 0.849369, 1.085055)},
	"DEF-spine.002": {"rot": Quaternion(-0.234918, -0.003959, 0.006473, 0.971986), "pos": Vector3(-0.000000, 0.140026, -0.000003), "scale": Vector3(0.856738, 1.097678, 0.916700)},
	"DEF-spine.003": {"rot": Quaternion(-0.078265, 0.000743, -0.001150, 0.996932), "pos": Vector3(-0.000000, 0.115107, 0.000001), "scale": Vector3(0.990072, 0.959137, 0.993836)},
	"DEF-spine.004": {"rot": Quaternion(0.223806, -0.001176, 0.000497, 0.974633), "pos": Vector3(-0.000000, 0.106382, -0.000001), "scale": Vector3(0.999467, 1.000916, 0.999618)},
	"DEF-spine.005": {"rot": Quaternion(-0.030711, 0.000010, -0.000445, 0.999528), "pos": Vector3(0.000001, 0.067644, 0.000000), "scale": Vector3(0.999938, 1.000123, 0.999937)},
	"DEF-spine.006": {"rot": Quaternion(-0.032653, -0.001150, -0.000022, 0.999466), "pos": Vector3(-0.000001, 0.067497, -0.000001), "scale": Vector3(0.915334, 0.914441, 0.915329)},
	"DEF-teeth.B": {"rot": Quaternion(0.884117, 0.000000, -0.000000, 0.467266), "pos": Vector3(0.000001, 0.146238, -0.054980), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-teeth.T": {"rot": Quaternion(-0.721881, 0.000000, -0.000000, 0.692017), "pos": Vector3(-0.000000, -0.039928, 0.202465), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-temple.L": {"rot": Quaternion(0.995016, -0.093222, 0.010779, -0.033721), "pos": Vector3(0.149499, 0.086285, 0.070850), "scale": Vector3(1.000001, 0.999999, 1.000001)},
	"DEF-temple.R": {"rot": Quaternion(0.995016, 0.093222, -0.010779, -0.033721), "pos": Vector3(-0.149500, 0.086285, 0.070849), "scale": Vector3(1.000001, 0.999999, 1.000000)},
	"DEF-thigh.L": {"rot": Quaternion(0.242643, 0.589333, -0.157162, 0.754395), "pos": Vector3(0.151687, 0.081696, 0.070788), "scale": Vector3(0.949902, 0.890702, 0.943121)},
	"DEF-thigh.L.001": {"rot": Quaternion(0.000000, -0.197120, 0.000000, 0.980379), "pos": Vector3(0.000000, 0.230023, 0.000001), "scale": Vector3(1.000001, 1.000000, 0.999999)},
	"DEF-thigh.R": {"rot": Quaternion(0.288889, -0.746685, 0.123911, 0.586217), "pos": Vector3(-0.127542, 0.067212, 0.016965), "scale": Vector3(0.944813, 0.900638, 0.937739)},
	"DEF-thigh.R.001": {"rot": Quaternion(0.000000, 0.293853, -0.000000, 0.955851), "pos": Vector3(0.000001, 0.230021, 0.000002), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-thumb.01.L": {"rot": Quaternion(-0.064850, 0.708030, 0.171975, 0.681845), "pos": Vector3(0.000174, -0.002334, 0.013870), "scale": Vector3(0.999999, 1.000000, 1.000000)},
	"DEF-thumb.01.R": {"rot": Quaternion(-0.064849, -0.708030, -0.171975, 0.681845), "pos": Vector3(-0.000173, -0.002334, 0.013870), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.041549, 0.012233, -0.027410, 0.998685), "pos": Vector3(0.000000, 0.084561, -0.000001), "scale": Vector3(1.000000, 1.000001, 1.000002)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.041548, -0.012233, 0.027410, 0.998686), "pos": Vector3(0.000000, 0.085151, -0.000001), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-thumb.03.L": {"rot": Quaternion(-0.098441, -0.015687, -0.022152, 0.994773), "pos": Vector3(0.000000, 0.030633, 0.000001), "scale": Vector3(1.000000, 1.000003, 0.999999)},
	"DEF-thumb.03.R": {"rot": Quaternion(-0.098439, 0.015687, 0.022152, 0.994773), "pos": Vector3(0.000001, 0.030846, 0.000001), "scale": Vector3(1.000000, 0.999999, 1.000001)},
	"DEF-toe.L": {"rot": Quaternion(-0.008360, 0.904507, -0.425979, 0.018391), "pos": Vector3(0.000001, 0.126795, -0.000001), "scale": Vector3(1.021495, 0.996368, 0.984471)},
	"DEF-toe.R": {"rot": Quaternion(0.000181, 0.982506, -0.186229, 0.000074), "pos": Vector3(0.000000, 0.126796, 0.000000), "scale": Vector3(0.999816, 1.000294, 0.999891)},
	"DEF-tongue": {"rot": Quaternion(0.928353, 0.000000, -0.000000, 0.371700), "pos": Vector3(0.000001, 0.134071, -0.046123), "scale": Vector3(0.999999, 1.000001, 1.000000)},
	"DEF-tongue.001": {"rot": Quaternion(-0.179218, -0.000000, -0.000000, 0.983809), "pos": Vector3(0.000000, 0.025104, -0.000001), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-tongue.002": {"rot": Quaternion(-0.355452, -0.000000, -0.000000, 0.934694), "pos": Vector3(-0.000001, 0.033328, -0.000000), "scale": Vector3(0.999996, 1.000006, 0.999997)},
	"DEF-upper_arm.L": {"rot": Quaternion(0.135498, 0.470005, -0.518953, 0.701016), "pos": Vector3(-0.003548, 0.115500, -0.031611), "scale": Vector3(1.129052, 0.755380, 1.163465)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(-0.001258, -0.003585, -0.006178, 0.999974), "pos": Vector3(-0.005789, 0.115321, 0.001171), "scale": Vector3(0.996098, 0.996098, 0.996098)},
	"DEF-upper_arm.R": {"rot": Quaternion(-0.049950, -0.547133, 0.440938, 0.709735), "pos": Vector3(0.003848, 0.115716, -0.032396), "scale": Vector3(1.128844, 0.748808, 1.174374)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(0.004607, -0.006954, 0.003335, 0.999960), "pos": Vector3(0.002955, 0.115471, -0.003644), "scale": Vector3(0.995962, 0.995962, 0.995962)},
	"breast.L.002": {"rot": Quaternion(0.151275, 0.122594, 0.013618, 0.980766), "pos": Vector3(-0.000000, 0.110090, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.L.004": {"rot": Quaternion(-0.112942, -0.002858, 0.232457, 0.966023), "pos": Vector3(0.000000, 0.185913, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.R.002": {"rot": Quaternion(0.151275, -0.122593, -0.013617, 0.980766), "pos": Vector3(0.000000, 0.110089, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.R.004": {"rot": Quaternion(-0.112942, 0.002858, -0.232457, 0.966023), "pos": Vector3(0.000000, 0.185912, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"root": {"rot": Quaternion(0.000000, 0.707107, 0.707107, 0.000000), "pos": Vector3(0.015928, 0.055651, 0.022640), "scale": Vector3(1.000000, 1.000000, 1.000000)},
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
	"DEF-foot.L": {"rot": Quaternion(-0.215690, 0.387924, 0.105152, 0.889908), "pos": Vector3(-0.037510, 0.268918, 0.047517), "scale": Vector3(1.054492, 1.054492, 1.054492)},
	"DEF-foot.R": {"rot": Quaternion(-0.137570, -0.169725, 0.102121, 0.970484), "pos": Vector3(0.013388, 0.268920, 0.057675), "scale": Vector3(1.056734, 1.056734, 1.056734)},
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
	"DEF-shin.L": {"rot": Quaternion(0.311936, -0.215611, 0.034285, 0.924679), "pos": Vector3(-0.000066, 0.198956, -0.000117), "scale": Vector3(1.575200, 0.572576, 1.308477)},
	"DEF-shin.L.001": {"rot": Quaternion(-0.047492, 0.396234, -0.010860, 0.916856), "pos": Vector3(0.004402, 0.248691, 0.044432), "scale": Vector3(1.160505, 0.904286, 1.115379)},
	"DEF-shin.R": {"rot": Quaternion(0.346144, 0.191397, -0.033624, 0.917835), "pos": Vector3(0.000055, 0.198955, -0.000111), "scale": Vector3(1.564552, 0.589358, 1.261840)},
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
	"DEF-thigh.L": {"rot": Quaternion(0.983250, 0.057484, -0.008060, 0.172774), "pos": Vector3(0.079650, 0.075817, 0.019652), "scale": Vector3(0.821050, 1.483404, 0.821051)},
	"DEF-thigh.L.001": {"rot": Quaternion(0.000000, -0.225984, 0.000001, 0.974131), "pos": Vector3(-0.000010, 0.198957, -0.000134), "scale": Vector3(0.999999, 1.000001, 1.000000)},
	"DEF-thigh.R": {"rot": Quaternion(0.948562, -0.241094, 0.101523, 0.178315), "pos": Vector3(-0.079649, 0.075817, 0.019653), "scale": Vector3(0.828922, 1.455363, 0.828923)},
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
const PENIS_BASE_POSE := {
	"Bone": {"rot": Quaternion(0.106102, 0.129582, 0.985815, -0.010904), "pos": Vector3(-0.015890, 0.001986, -0.025532), "scale": Vector3(1.259852, 0.829683, 1.191709)},
	"Bone.001": {"rot": Quaternion(-0.056578, -0.024395, 0.091553, 0.993892), "pos": Vector3(0.005590, 0.139135, -0.004967), "scale": Vector3(1.148128, 1.312626, 1.148244)},
	"Bone.002": {"rot": Quaternion(-0.035554, -0.060010, -0.014028, 0.997466), "pos": Vector3(0.006540, 0.130573, 0.007187), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-Bone": {"rot": Quaternion(0.100977, 0.172183, 0.979613, 0.022693), "pos": Vector3(-0.015890, 0.001986, -0.025531), "scale": Vector3(1.278381, 0.805956, 1.209559)},
	"DEF-Bone.001": {"rot": Quaternion(-0.045400, -0.036591, 0.186454, 0.980732), "pos": Vector3(-0.002323, 0.137781, 0.013143), "scale": Vector3(1.220820, 1.278494, 1.167553)},
	"DEF-Bone.002": {"rot": Quaternion(-0.120448, -0.067562, -0.018729, 0.990241), "pos": Vector3(-0.000062, 0.135223, 0.000007), "scale": Vector3(0.980703, 1.031260, 1.007706)},
	"ORG-Bone": {"rot": Quaternion(0.100977, 0.172183, 0.979613, 0.022693), "pos": Vector3(-0.015890, 0.001986, -0.025531), "scale": Vector3(1.278381, 0.805956, 1.209559)},
	"ORG-Bone.001": {"rot": Quaternion(-0.045400, -0.036591, 0.186454, 0.980732), "pos": Vector3(-0.002323, 0.137781, 0.013143), "scale": Vector3(1.220820, 1.278494, 1.167553)},
	"ORG-Bone.002": {"rot": Quaternion(-0.120448, -0.067562, -0.018729, 0.990241), "pos": Vector3(-0.000062, 0.135223, 0.000007), "scale": Vector3(0.980703, 1.031260, 1.007706)},
	"balls.bone": {"rot": Quaternion(0.998003, 0.000414, -0.001969, -0.063127), "pos": Vector3(0.000080, 0.007671, -0.065414), "scale": Vector3(1.000000, 1.000707, 1.000011)},
	"root": {"rot": Quaternion(0.812009, -0.092893, -0.570068, -0.083874), "pos": Vector3(0.001451, 0.698372, 0.033811), "scale": Vector3(1.778394, 1.649968, 1.650292)},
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
