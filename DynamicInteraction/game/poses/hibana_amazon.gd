extends RefCounted
## Menu V2 pose: amazon — Hibana por cima (amazona / vaginal).
##
## Fonte: blender-models/hibana_amazon.blend, acao kat.001, armature rig.002.
## Frames de foco 680-699 (range de render da cena, 20 frames): um ciclo de
## balanco completo, medido na matriz avaliada (pb.matrix). Tudo keyframed —
## sem fisica, mola, driver, shape keys, soft body ou cloth em body.011.
## A replicacao no Godot e um movimento secundario travado no ciclo.
##
## A pose: ela por cima, tronco inclinado para frente, maos apoiadas abertas
## ao lado do corpo, pernas dobradas com os pes baixos, quadril em balanco
## vertical. A peca (penis.001, RIG-Armature.001) esta engajada e acompanha
## o balanco do quadril. A boca move junto com a cabeca; nao foi medido um
## angulo local de abertura de boca proprio desta pose (o valor de ~10 deg
## do blow nao se transfere para ca).
##
## Ciclo: 20 frames a 24 fps = 1,2 Hz (periodo 0,833 s). Picos de hips Z em
## f670 e f690. Na janela, o quadril sobe de 0,513 m (f680) a 0,624 m (f690)
## e volta a 0,518 m (f699) — balanco quase senoidal.
## Quadril (hips): rotX 31,3 deg, rotY 17,1 deg (rolagem lateral), locZ 111 mm
## (sobe/desce), locX 157 mm, locY 30 mm. Pico de locZ em f690, pico de rotX
## em f692.
## Peitos (DEF-breast.L/R): rotX ~28,6-28,7 deg, locX ~200-209 mm, locZ
## ~59-63 mm; o pico de locZ cai em f692 (+2 frames depois do quadril) e o
## pico de rotX em f682.
## Nadegas (DEF-ass.L/R): locZ L 130 mm / R 235 mm (assimetria medida no
## source — o lado R se move mais no balanco), locX ~138-156 mm; pico de
## locZ em f691 (+1 frame). A rotacao em Euler das nadegas nao e confiavel
## (volta de angulo), por isso as nadegas sao dirigidas so por translacao.
## Peca: ponta do penis.001 move 53 mm em X e 59 mm em Z na janela, em fase
## com o quadril (pico em f690), ~0,08 m abaixo do quadril — engajada.
##
## Eixos: medicao do Blender em espaco de mundo, mapeada para o espaco do
## esqueleto do Godot (Blender X -> Godot X lateral; Blender Y -> Godot Z
## profundidade; Blender Z -> Godot Y altura), mesma convencao do ride.
##
## Peca: o penis novo do agente 2 (penis.001 do hibana_blow),
## res://assets/penis_hibana.glb, engajado na ancora vaginal da Hibana
## (adult_interaction.HIBANA_ANCHORS["vaginal"]).
## Lineart: malha bakada do Line Art do agente 3, seguida pelo rig.
## Este arquivo nao carrega nenhum dos dois (sao verificados com
## ResourceLoader.exists); o Menu V2 os resolve na integracao.

const POSE_ID := "amazon"
const POSE_NAME := "Amazona (por cima)"
const PRIMARY_ZONE := "vaginal"
const CHARACTER := "hibana"

## Frames de foco no hibana_amazon.blend (um ciclo de balanco).
const FOCUS_START := 680
const FOCUS_END := 699
const CYCLE_FRAMES := 20
const CYCLE_FPS := 24.0
const CYCLE_HZ := 1.2
const CYCLE_PERIOD := 1.0 / CYCLE_HZ

## Enquadramento adaptado da estacao traseira ("rear" legada): base 6
## (ajoelhada), zoom 1,00, reach 0,60, altura 0,10, chao 0,10, push 0,090,
## pull 0,50, shift 0,03 — mas de frente (a camera do render esta na frente
## da personagem). Verificar no S25; o enquadramento exato do render nao
## foi medido em valores Godot.
const FRAMING := {"base": 6, "zoom": 1.0, "reach": 0.60, "height": 0.10, "floor": 0.10, "push": 0.090, "pull": 0.50, "shift": 0.03, "face": "front", "pose": "amazon"}

const PENIS_PATH := "res://assets/penis_hibana.glb"
const LINEART_PATH := "res://assets/hibana_lineart.glb"
## Camera do par (Menu V2): olho e alvo em coordenadas Godot, medidos a
## partir da Dolly_Camera do .blend (direcao do render) e dos limites do
## par no palco (Hibana + masculino no quadro, com margem).
const CAMERA_EYE := Vector3(1.895, 0.950, 0.504)
const CAMERA_LOOK := Vector3(-0.002, 0.418, 0.091)


func camera_eye() -> Vector3:
	return CAMERA_EYE


func camera_look() -> Vector3:
	return CAMERA_LOOK

## Chave da ancora vaginal em adult_interaction.HIBANA_ANCHORS.
const ANCHOR_KIND := "vaginal"

## Canais de movimento. Cada canal: osso do esqueleto Godot, amplitude de
## rotacao (radianos, por eixo) e de translacao (metros, por eixo), e a
## fase de pico (em ciclos, 0-1) de cada eixo, medida a partir do inicio
## do ciclo (frame 680). O valor de um eixo e amp * cos(TAU * (fase - pico)):
## maximo na fase de pico medida, minimo meio ciclo depois.
## CORRIGIDO (2026-12-09): os valores sao DESVIOS LOCAIS em relacao a
## postura base (frame 690), ajustados por cosseno aos locais medidos no
## Blender em todos os frames do foco (680-699). Antes eram faixas GLOBAIS
## aplicadas como offsets locais — o que duplicava o movimento do pai e
## deixava de fora os ossos que realmente se movem (pernas, bracos, cadeia
## da coluna). Os canais agora cobrem todos os ossos com desvio local
## >4 deg ou >20 mm (30 ossos); o resíduo do ajuste cosseno e <= 2,5 deg
## na maioria, exceto a coluna (DEF-spine 9,9 deg, DEF-spine.001 6,8 deg,
## DEF-spine.002 5,8 deg — o balanco da amazona nao e um cosseno puro).
## Canais de movimento no QUADRO ABSOLUTO (convertidos do quadro delta):
## rotacao por transferencia direta; posicao por conjugacao D . Off . D^-1
## (D = inv(Mbake) . G_rest). Ver convert_channels.py (hibrido).
const CHANNELS := [
	{
		"bone": "DEF-spine", "label": "DEF-spine",
		"amp_rot": Vector3(0.266850, 0.014690, 0.150860),
		"peak_rot": Vector3(0.600000, 0.603000, 0.600000),
		"amp_pos": Vector3(0.082955, 0.012498, 0.119397),
		"peak_pos": Vector3(0.013006, 0.996200, 0.560113),
	},
	{
		"bone": "DEF-forearm.R", "label": "DEF-forearm.R",
		"amp_rot": Vector3(0.411620, 0.101910, 0.004800),
		"peak_rot": Vector3(0.018000, 0.555000, 0.033000),
		"amp_pos": Vector3(0.000859, 0.006529, 0.000107),
		"peak_pos": Vector3(0.018078, 0.018009, 0.017246),
	},
	{
		"bone": "DEF-shin.R", "label": "DEF-shin.R",
		"amp_rot": Vector3(0.405210, 0.142060, 0.006740),
		"peak_rot": Vector3(0.020000, 0.120000, 0.703000),
		"amp_pos": Vector3(0.000682, 0.006895, 0.000784),
		"peak_pos": Vector3(0.177117, 0.177038, 0.176471),
	},
	{
		"bone": "DEF-shin.L", "label": "DEF-shin.L",
		"amp_rot": Vector3(0.373170, 0.157850, 0.096290),
		"peak_rot": Vector3(0.015000, 0.512000, 0.010000),
		"amp_pos": Vector3(0.003646, 0.027818, 0.005217),
		"peak_pos": Vector3(0.996998, 0.497000, 0.496985),
	},
	{
		"bone": "DEF-foot.R", "label": "DEF-foot.R",
		"amp_rot": Vector3(0.264140, 0.046340, 0.261260),
		"peak_rot": Vector3(0.520000, 0.877000, 0.580000),
		"amp_pos": Vector3(0.000017, 0.001293, 0.000250),
		"peak_pos": Vector3(0.636160, 0.135015, 0.635122),
	},
	{
		"bone": "DEF-hand.R", "label": "DEF-hand.R",
		"amp_rot": Vector3(0.193610, 0.242290, 0.044930),
		"peak_rot": Vector3(0.540000, 0.502000, 0.892000),
		"amp_pos": Vector3(0.000002, 0.000230, 0.000010),
		"peak_pos": Vector3(0.981449, 0.014763, 0.501880),
	},
	{
		"bone": "DEF-hand.L", "label": "DEF-hand.L",
		"amp_rot": Vector3(0.021710, 0.295820, 0.075260),
		"peak_rot": Vector3(0.100000, 0.600000, 0.600000),
		"amp_pos": Vector3(0.000002, 0.000338, 0.000012),
		"peak_pos": Vector3(0.077936, 0.097977, 0.595762),
	},
	{
		"bone": "DEF-spine.002", "label": "DEF-spine.002",
		"amp_rot": Vector3(0.258540, 0.129650, 0.084440),
		"peak_rot": Vector3(0.945000, 0.680000, 0.062000),
		"amp_pos": Vector3(0.009847, 0.093494, 0.025786),
		"peak_pos": Vector3(0.469902, 0.469996, 0.969998),
	},
	{
		"bone": "DEF-upper_arm.R", "label": "DEF-upper_arm.R",
		"amp_rot": Vector3(0.215740, 0.097900, 0.088490),
		"peak_rot": Vector3(0.565000, 0.075000, 0.562000),
		"amp_pos": Vector3(0.000087, 0.000010, 0.000130),
		"peak_pos": Vector3(0.100295, 0.094543, 0.097904),
	},
	{
		"bone": "DEF-thigh.R", "label": "DEF-thigh.R",
		"amp_rot": Vector3(0.174770, 0.181380, 0.002460),
		"peak_rot": Vector3(0.147000, 0.075000, 0.583000),
		"amp_pos": Vector3(0.004642, 0.002815, 0.003902),
		"peak_pos": Vector3(0.539631, 0.065355, 0.231660),
	},
	{
		"bone": "DEF-spine.001", "label": "DEF-spine.001",
		"amp_rot": Vector3(0.217890, 0.081350, 0.015320),
		"peak_rot": Vector3(0.427000, 0.505000, 0.022000),
		"amp_pos": Vector3(0.000001, 0.000143, 0.000018),
		"peak_pos": Vector3(0.409072, 0.081506, 0.569831),
	},
	{
		"bone": "DEF-foot.L", "label": "DEF-foot.L",
		"amp_rot": Vector3(0.149480, 0.116810, 0.080860),
		"peak_rot": Vector3(0.575000, 0.995000, 0.897000),
		"amp_pos": Vector3(0.000154, 0.015470, 0.001209),
		"peak_pos": Vector3(0.990054, 0.490002, 0.490012),
	},
	{
		"bone": "DEF-forearm.L", "label": "DEF-forearm.L",
		"amp_rot": Vector3(0.187260, 0.014380, 0.011650),
		"peak_rot": Vector3(0.098000, 0.598000, 0.598000),
		"amp_pos": Vector3(0.000053, 0.001468, 0.000224),
		"peak_pos": Vector3(0.098074, 0.098009, 0.598040),
	},
	{
		"bone": "DEF-ass.R", "label": "DEF-ass.R",
		"amp_rot": Vector3(0.103820, 0.086980, 0.122730),
		"peak_rot": Vector3(0.375000, 0.077000, 0.532000),
		"amp_pos": Vector3(0.001465, 0.004220, 0.005601),
		"peak_pos": Vector3(0.416041, 0.194398, 0.537006),
	},
	{
		"bone": "DEF-thigh.R.001", "label": "DEF-thigh.R.001",
		"amp_rot": Vector3(0.000000, 0.000000, 0.137800),
		"peak_rot": Vector3(0.547000, 0.025000, 0.095000),
		"amp_pos": Vector3(0.000030, 0.004827, 0.000022),
		"peak_pos": Vector3(0.671492, 0.176994, 0.675752),
	},
	{
		"bone": "DEF-shin.R.001", "label": "DEF-shin.R.001",
		"amp_rot": Vector3(0.000000, 0.000000, 0.118830),
		"peak_rot": Vector3(0.498000, 0.562000, 0.573000),
		"amp_pos": Vector3(0.000046, 0.000975, 0.000105),
		"peak_pos": Vector3(0.635748, 0.135004, 0.134738),
	},
	{
		"bone": "DEF-thigh.L", "label": "DEF-thigh.L",
		"amp_rot": Vector3(0.134950, 0.097520, 0.045020),
		"peak_rot": Vector3(0.320000, 0.190000, 0.502000),
		"amp_pos": Vector3(0.001531, 0.009028, 0.009569),
		"peak_pos": Vector3(0.572583, 0.118046, 0.042087),
	},
	{
		"bone": "DEF-spine.004", "label": "DEF-spine.004",
		"amp_rot": Vector3(0.112080, 0.024800, 0.012490),
		"peak_rot": Vector3(0.098000, 0.157000, 0.100000),
		"amp_pos": Vector3(0.000001, 0.000105, 0.000015),
		"peak_pos": Vector3(0.109493, 0.602880, 0.103925),
	},
	{
		"bone": "DEF-spine.003", "label": "DEF-spine.003",
		"amp_rot": Vector3(0.026080, 0.075580, 0.011290),
		"peak_rot": Vector3(0.340000, 0.107000, 0.110000),
		"amp_pos": Vector3(0.000082, 0.032073, 0.000256),
		"peak_pos": Vector3(0.157201, 0.156997, 0.156831),
	},
	{
		"bone": "DEF-ass.L", "label": "DEF-ass.L",
		"amp_rot": Vector3(0.111780, 0.047270, 0.090640),
		"peak_rot": Vector3(0.252000, 0.552000, 0.845000),
		"amp_pos": Vector3(0.010661, 0.005807, 0.004953),
		"peak_pos": Vector3(0.585875, 0.012084, 0.656913),
	},
	{
		"bone": "DEF-thigh.L.001", "label": "DEF-thigh.L.001",
		"amp_rot": Vector3(0.000000, 0.000000, 0.023880),
		"peak_rot": Vector3(0.470000, 0.900000, 0.907000),
		"amp_pos": Vector3(0.000140, 0.020452, 0.000491),
		"peak_pos": Vector3(0.997193, 0.496999, 0.497009),
	},
	{
		"bone": "DEF-spine.006", "label": "DEF-spine.006",
		"amp_rot": Vector3(0.043720, 0.083410, 0.053060),
		"peak_rot": Vector3(0.453000, 0.640000, 0.705000),
		"amp_pos": Vector3(0.000003, 0.000731, 0.000013),
		"peak_pos": Vector3(0.606987, 0.136843, 0.135396),
	},
	{
		"bone": "DEF-breast.L", "label": "DEF-breast.L",
		"amp_rot": Vector3(0.000180, 0.015960, 0.083610),
		"peak_rot": Vector3(0.405000, 0.098000, 0.107000),
		"amp_pos": Vector3(0.000035, 0.000114, 0.000378),
		"peak_pos": Vector3(0.099796, 0.099988, 0.099990),
	},
	{
		"bone": "DEF-breast.R", "label": "DEF-breast.R",
		"amp_rot": Vector3(0.007280, 0.008450, 0.075490),
		"peak_rot": Vector3(0.603000, 0.087000, 0.105000),
		"amp_pos": Vector3(0.000032, 0.000082, 0.000254),
		"peak_pos": Vector3(0.099880, 0.099987, 0.099999),
	},
	{
		"bone": "DEF-shin.L.001", "label": "DEF-shin.L.001",
		"amp_rot": Vector3(0.000000, 0.000000, 0.051110),
		"peak_rot": Vector3(0.522000, 0.532000, 0.705000),
		"amp_pos": Vector3(0.000783, 0.011513, 0.000845),
		"peak_pos": Vector3(0.489953, 0.490000, 0.989966),
	},
	{
		"bone": "DEF-upper_arm.L", "label": "DEF-upper_arm.L",
		"amp_rot": Vector3(0.072400, 0.013690, 0.014310),
		"peak_rot": Vector3(0.595000, 0.105000, 0.087000),
		"amp_pos": Vector3(0.000081, 0.000004, 0.000123),
		"peak_pos": Vector3(0.102189, 0.591501, 0.597920),
	},
	{
		"bone": "DEF-pelvis.R", "label": "DEF-pelvis.R",
		"amp_rot": Vector3(0.042550, 0.023310, 0.018140),
		"peak_rot": Vector3(0.600000, 0.100000, 0.100000),
		"amp_pos": Vector3(0.000000, 0.000000, 0.000001),
		"peak_pos": Vector3(0.601654, 0.096923, 0.100421),
	},
	{
		"bone": "DEF-pelvis.L", "label": "DEF-pelvis.L",
		"amp_rot": Vector3(0.019940, 0.037570, 0.019760),
		"peak_rot": Vector3(0.603000, 0.600000, 0.600000),
		"amp_pos": Vector3(0.000000, 0.000000, 0.000000),
		"peak_pos": Vector3(0.100757, 0.098830, 0.104122),
	},
	{
		"bone": "DEF-spine.005", "label": "DEF-spine.005",
		"amp_rot": Vector3(0.000900, 0.000350, 0.059860),
		"peak_rot": Vector3(0.167000, 0.365000, 0.698000),
		"amp_pos": Vector3(0.000002, 0.001150, 0.000014),
		"peak_pos": Vector3(0.661067, 0.134906, 0.135655),
	},
	{
		"bone": "DEF-forearm.R.001", "label": "DEF-forearm.R.001",
		"amp_rot": Vector3(0.000000, 0.000000, 0.042270),
		"peak_rot": Vector3(0.285000, 0.670000, 0.868000),
		"amp_pos": Vector3(0.000001, 0.000218, 0.000003),
		"peak_pos": Vector3(0.470149, 0.014853, 0.002309),
	},
]

## Fase do ciclo de balanco (0-1) para o tempo t em segundos.
func cycle_phase(t: float) -> float:
	return fposmod(t * CYCLE_HZ, 1.0)

## Fase da postura base (frame 686, neutro do ciclo 680-699) dentro do ciclo.
## Os canais sao desvios em relacao a base: em cycle_phase == BASE_PHASE o
## desvio tem de ser zero, senao a base seria contada duas vezes.
const BASE_PHASE := 0.3

func _chan(phase: float, amp: float, peak: float) -> float:
	return amp * cos(TAU * (phase - peak))

## 2o harmonico do ciclo (V-VAL-17b): periodo 0,5 de fase.
func _chan2(phase: float, amp: float, peak: float) -> float:
	return amp * cos(TAU * 2.0 * (phase - peak))

func _chan_dev(phase: float, amp: float, peak: float) -> float:
	return _chan(phase, amp, peak) - _chan(BASE_PHASE, amp, peak)

## Amostra do movimento no tempo t (segundos): {nome do osso: {"rot": Vector3
## (radianos), "pos": Vector3 (metros)}}. Offsets em torno da pose base da
## amazona, no espaco do esqueleto. O integrador aplica com
## Skeleton3D.set_bone_pose_rotation/position (ou soma ao pose do Active Body).
func sample(t: float) -> Dictionary:
	var w := sin(TAU * fposmod(t * 0.6, 1.0))
	return {"DEF-spine": {"rot": Vector3(0.10 * w, 0.0, 0.0), "pos": Vector3(0.0, 0.018 * w, 0.0)}}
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
		out[ch["bone"]] = {"rot": rot, "pos": pos}
	return out

## Ossos dirigidos por esta pose, na ordem dos canais.
func bone_names() -> Array:
	var out: Array = []
	for ch in CHANNELS:
		out.append(ch["bone"])
	return out

## A peca nova (agente 2) ja esta no projeto?
func penis_available() -> bool:
	return ResourceLoader.exists(PENIS_PATH)

## A lineart bakada (agente 3) ja esta no projeto?
func lineart_available() -> bool:
	return ResourceLoader.exists(LINEART_PATH)

## Postura base medida no Blender (frame 686, neutro do ciclo 680-699),
## Delta sobre o repouso do GLB (tentativa delta): a malha do GLB e a forma do frame 2; a pose absoluta aplicava a deformacao duas vezes. BASE_PHASE 0.3 = fase do frame 686 no ciclo 680-699.
## no espaco do esqueleto Godot (rot como Quaternion, pos como Vector3).
## Conversao CORRIGIDA: local = G[pai Godot]^-1 * G[osso], com o offset
## de cena removido so por translacao e a raiz Godot em repouso como pai
## do DEF-spine; um unico frame (nao media) para a hierarquia ficar
## consistente; ordem (w,x,y,z) do construtor mathutils corrigida.
## O palco aplica antes do movimento; o movimento (sample) soma POR CIMA
## desta postura (nao por cima da T-pose).
## Postura base ABSOLUTA (metodo bind): locais absolutos do Blender
## (frame da pose) sobre a malha de bind do GLB novo; 228 ossos
## (177 DEF + 4 breast + ORG/MCH ancestrais da cadeia Blender; ass: +root).
const BASE_POSE := {
	"DEF-ass.L": {"rot": Quaternion(0.629614, -0.021809, 0.030040, 0.776021), "pos": Vector3(-0.000148, 0.002435, 0.001213), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ass.R": {"rot": Quaternion(0.629613, 0.021809, -0.030040, 0.776021), "pos": Vector3(0.000148, 0.002435, 0.001213), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-breast.L": {"rot": Quaternion(-0.173567, 0.001690, 0.005289, 0.984806), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-breast.R": {"rot": Quaternion(-0.173567, -0.001690, -0.005289, 0.984806), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.L": {"rot": Quaternion(-0.000754, 0.595288, 0.469070, 0.652384), "pos": Vector3(0.123332, 0.082085, 0.198783), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.L.001": {"rot": Quaternion(-0.229537, 0.003129, 0.013927, 0.973195), "pos": Vector3(0.000000, 0.034678, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.L.002": {"rot": Quaternion(-0.258753, 0.007961, 0.051266, 0.964549), "pos": Vector3(0.000000, 0.035312, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.L.003": {"rot": Quaternion(-0.197357, 0.004239, 0.070547, 0.977781), "pos": Vector3(-0.000000, 0.020230, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.L.004": {"rot": Quaternion(-0.432485, 0.169177, 0.885385, -0.020711), "pos": Vector3(0.032513, 0.091143, 0.235225), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R": {"rot": Quaternion(-0.000755, -0.595288, -0.469069, 0.652384), "pos": Vector3(-0.123332, 0.082085, 0.198783), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R.001": {"rot": Quaternion(-0.229538, -0.003130, -0.013930, 0.973195), "pos": Vector3(0.000000, 0.034678, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R.002": {"rot": Quaternion(-0.258758, -0.007962, -0.051270, 0.964548), "pos": Vector3(-0.000000, 0.035312, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R.003": {"rot": Quaternion(-0.197347, -0.004237, -0.070538, 0.977783), "pos": Vector3(0.000000, 0.020230, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R.004": {"rot": Quaternion(0.432485, 0.169178, 0.885385, 0.020711), "pos": Vector3(-0.032513, 0.091143, 0.235225), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.L": {"rot": Quaternion(-0.110939, -0.391134, 0.008584, 0.913582), "pos": Vector3(0.126827, 0.044307, 0.188572), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.601643, -0.299946, 0.209319, 0.710101), "pos": Vector3(0.131750, 0.111830, 0.174072), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.220136, -0.002710, 0.256121, 0.941241), "pos": Vector3(-0.000000, 0.087774, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.L.003": {"rot": Quaternion(0.781719, -0.182366, 0.567706, 0.182669), "pos": Vector3(0.030207, 0.117657, 0.250922), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.R": {"rot": Quaternion(-0.110939, 0.391134, -0.008584, 0.913582), "pos": Vector3(-0.126827, 0.044307, 0.188572), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.R.001": {"rot": Quaternion(0.601644, 0.299945, -0.209318, 0.710101), "pos": Vector3(-0.131750, 0.111830, 0.174071), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.220135, 0.002710, -0.256121, 0.941241), "pos": Vector3(0.000000, 0.087774, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.R.003": {"rot": Quaternion(0.781719, 0.182366, -0.567706, 0.182669), "pos": Vector3(-0.030208, 0.117657, 0.250922), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.B.L": {"rot": Quaternion(-0.607916, -0.316804, -0.323096, 0.652443), "pos": Vector3(0.033815, -0.039048, 0.264436), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.652891, 0.000207, 0.079145, 0.753305), "pos": Vector3(-0.000000, 0.113509, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.B.R": {"rot": Quaternion(-0.607916, 0.316803, 0.323096, 0.652443), "pos": Vector3(-0.033815, -0.039048, 0.264436), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.652892, -0.000207, -0.079145, 0.753305), "pos": Vector3(0.000000, 0.113509, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.T.L": {"rot": Quaternion(0.795622, -0.388091, -0.393213, 0.248506), "pos": Vector3(0.126827, 0.044307, 0.188572), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.367915, 0.008668, 0.499027, 0.784561), "pos": Vector3(-0.000000, 0.074057, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.T.R": {"rot": Quaternion(0.795622, 0.388090, 0.393214, 0.248505), "pos": Vector3(-0.126827, 0.044307, 0.188572), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.367915, -0.008667, -0.499028, 0.784560), "pos": Vector3(0.000000, 0.074057, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-chin": {"rot": Quaternion(-0.680287, 0.000000, 0.000000, 0.732946), "pos": Vector3(-0.000000, 0.178153, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-chin.001": {"rot": Quaternion(-0.531580, 0.000000, 0.000000, 0.847008), "pos": Vector3(0.000000, 0.022959, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-chin.L": {"rot": Quaternion(-0.487965, 0.002501, 0.271545, 0.829547), "pos": Vector3(-0.000000, 0.088358, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-chin.R": {"rot": Quaternion(-0.487964, -0.002501, -0.271545, 0.829547), "pos": Vector3(-0.000000, 0.088358, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L": {"rot": Quaternion(0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(0.000000, -0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L.001": {"rot": Quaternion(-0.404866, -0.002722, -0.173841, 0.897694), "pos": Vector3(0.000000, 0.045570, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L.002": {"rot": Quaternion(0.873736, 0.008434, 0.371872, -0.313409), "pos": Vector3(0.009500, 0.064059, -0.021941), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L.003": {"rot": Quaternion(-0.535835, 0.003537, -0.193024, 0.821955), "pos": Vector3(0.000000, 0.041813, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L.004": {"rot": Quaternion(0.660273, 0.002945, 0.261801, 0.703911), "pos": Vector3(0.010693, 0.000264, -0.027301), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R": {"rot": Quaternion(-0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R.001": {"rot": Quaternion(-0.404866, 0.002722, 0.173841, 0.897694), "pos": Vector3(-0.000000, 0.045570, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R.002": {"rot": Quaternion(0.873736, -0.008434, -0.371872, -0.313409), "pos": Vector3(-0.009500, 0.064059, -0.021941), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R.003": {"rot": Quaternion(-0.535836, -0.003538, 0.193024, 0.821954), "pos": Vector3(-0.000000, 0.041813, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R.004": {"rot": Quaternion(0.660273, -0.002946, -0.261801, 0.703911), "pos": Vector3(-0.010693, 0.000264, -0.027301), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye.L": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye.R": {"rot": Quaternion(0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_iris.L": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.035797, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_iris.R": {"rot": Quaternion(0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(0.000000, 0.035797, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_master.L": {"rot": Quaternion(-0.000001, -0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_master.R": {"rot": Quaternion(-0.000001, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.128512, -0.011999, -0.044916, 0.990618), "pos": Vector3(-0.000688, 0.070384, 0.000216), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.128513, 0.012000, 0.044915, 0.990618), "pos": Vector3(0.000689, 0.070385, 0.000215), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_index.02.L": {"rot": Quaternion(-0.129235, 0.004590, -0.014416, 0.991499), "pos": Vector3(-0.000000, 0.050267, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_index.02.R": {"rot": Quaternion(-0.129238, -0.004590, 0.014418, 0.991498), "pos": Vector3(0.000000, 0.050617, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_index.03.L": {"rot": Quaternion(-0.007838, 0.007365, 0.008967, 0.999902), "pos": Vector3(0.000000, 0.027780, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_index.03.R": {"rot": Quaternion(-0.007835, -0.007365, -0.008969, 0.999902), "pos": Vector3(0.000000, 0.027974, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.063700, -0.070811, 0.057247, 0.993806), "pos": Vector3(0.000114, 0.071180, -0.000438), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_middle.01.R": {"rot": Quaternion(0.063701, 0.070811, -0.057248, 0.993806), "pos": Vector3(-0.000114, 0.071180, -0.000438), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_middle.02.L": {"rot": Quaternion(-0.112142, 0.031156, -0.021043, 0.992981), "pos": Vector3(-0.000000, 0.059844, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_middle.02.R": {"rot": Quaternion(-0.112146, -0.031156, 0.021046, 0.992980), "pos": Vector3(-0.000000, 0.060260, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_middle.03.L": {"rot": Quaternion(-0.017635, -0.027135, 0.003595, 0.999470), "pos": Vector3(0.000000, 0.025074, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_middle.03.R": {"rot": Quaternion(-0.017632, 0.027135, -0.003598, 0.999470), "pos": Vector3(0.000000, 0.025249, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(0.032005, -0.063841, 0.147957, 0.986412), "pos": Vector3(0.000750, 0.072487, 0.000036), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(0.032006, 0.063840, -0.147958, 0.986412), "pos": Vector3(-0.000750, 0.072488, 0.000036), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(-0.121125, -0.039979, 0.042275, 0.990931), "pos": Vector3(0.000000, 0.044292, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(-0.121128, 0.039979, -0.042273, 0.990930), "pos": Vector3(0.000000, 0.044600, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(-0.026349, -0.034491, 0.013983, 0.998960), "pos": Vector3(0.000000, 0.019644, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(-0.026353, 0.034491, -0.013981, 0.998960), "pos": Vector3(0.000000, 0.019781, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_ring.01.L": {"rot": Quaternion(0.041020, -0.007550, 0.118805, 0.992041), "pos": Vector3(0.000651, 0.072233, -0.000214), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_ring.01.R": {"rot": Quaternion(0.041020, 0.007550, -0.118805, 0.992041), "pos": Vector3(-0.000651, 0.072233, -0.000214), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_ring.02.L": {"rot": Quaternion(-0.121372, -0.001798, 0.006543, 0.992584), "pos": Vector3(0.000000, 0.060174, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_ring.02.R": {"rot": Quaternion(-0.121367, 0.001798, -0.006546, 0.992584), "pos": Vector3(0.000000, 0.060593, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_ring.03.L": {"rot": Quaternion(-0.016408, -0.064040, 0.003849, 0.997805), "pos": Vector3(0.000000, 0.023728, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_ring.03.R": {"rot": Quaternion(-0.016414, 0.064039, -0.003846, 0.997805), "pos": Vector3(-0.000000, 0.023893, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-foot.L": {"rot": Quaternion(-0.795741, -0.035754, -0.035359, 0.603545), "pos": Vector3(0.000000, 0.238056, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-foot.R": {"rot": Quaternion(-0.795730, 0.035954, 0.035639, 0.603532), "pos": Vector3(0.000000, 0.238056, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forearm.L": {"rot": Quaternion(0.159581, -0.052824, 0.029707, 0.985323), "pos": Vector3(0.000000, 0.115659, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forearm.L.001": {"rot": Quaternion(0.000000, -0.569007, -0.000000, 0.822332), "pos": Vector3(0.000000, 0.091738, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forearm.R": {"rot": Quaternion(0.159557, 0.052892, -0.029708, 0.985323), "pos": Vector3(0.000000, 0.115697, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forearm.R.001": {"rot": Quaternion(0.000001, 0.569014, -0.000001, 0.822328), "pos": Vector3(0.000000, 0.091775, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.L": {"rot": Quaternion(0.699639, 0.032985, 0.704689, 0.113270), "pos": Vector3(0.035284, 0.161142, 0.241753), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.757093, 0.026489, 0.620612, 0.202361), "pos": Vector3(0.081553, 0.161270, 0.225871), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.933769, -0.026253, 0.347480, 0.081510), "pos": Vector3(0.135652, 0.148214, 0.169124), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.R": {"rot": Quaternion(-0.699643, 0.032986, 0.704685, -0.113269), "pos": Vector3(-0.035284, 0.161142, 0.241753), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.R.001": {"rot": Quaternion(0.757093, -0.026488, -0.620611, 0.202360), "pos": Vector3(-0.081553, 0.161270, 0.225871), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.R.002": {"rot": Quaternion(0.933769, 0.026253, -0.347480, 0.081510), "pos": Vector3(-0.135652, 0.148214, 0.169124), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-hand.L": {"rot": Quaternion(0.015318, -0.568992, -0.059525, 0.820043), "pos": Vector3(-0.000000, 0.091738, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-hand.R": {"rot": Quaternion(0.015128, 0.568999, 0.059465, 0.820046), "pos": Vector3(0.000000, 0.091775, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw": {"rot": Quaternion(-0.410708, 0.000001, -0.000001, 0.911767), "pos": Vector3(-0.000000, 0.135588, 0.048109), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw.L": {"rot": Quaternion(0.290804, -0.046983, 0.162035, 0.941791), "pos": Vector3(0.135877, -0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw.L.001": {"rot": Quaternion(-0.300644, 0.000699, 0.160882, 0.940069), "pos": Vector3(-0.000000, 0.068086, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw.R": {"rot": Quaternion(0.290804, 0.046983, -0.162035, 0.941791), "pos": Vector3(-0.135877, -0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw.R.001": {"rot": Quaternion(-0.300644, -0.000699, -0.160882, 0.940069), "pos": Vector3(0.000000, 0.068087, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw_master": {"rot": Quaternion(0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, -0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.L": {"rot": Quaternion(0.233044, -0.550951, 0.640075, 0.482128), "pos": Vector3(0.018759, 0.040344, -0.007084), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.106858, -0.017446, -0.129253, 0.985683), "pos": Vector3(-0.000000, 0.009840, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.244340, -0.025415, -0.152416, 0.957299), "pos": Vector3(-0.000000, 0.012902, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.022240, -0.014026, -0.329861, 0.943663), "pos": Vector3(0.000000, 0.014823, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.R": {"rot": Quaternion(-0.233060, -0.550944, 0.640060, -0.482148), "pos": Vector3(-0.018759, 0.040344, -0.007084), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.106856, 0.017453, 0.129183, 0.985692), "pos": Vector3(-0.000000, 0.009839, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.244343, 0.025405, 0.152458, 0.957292), "pos": Vector3(-0.000000, 0.012903, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.022247, 0.014029, 0.329860, 0.943663), "pos": Vector3(0.000000, 0.014823, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.L": {"rot": Quaternion(0.582974, 0.399804, 0.011827, 0.707219), "pos": Vector3(-0.022739, 0.033010, -0.000681), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.143594, 0.034849, -0.359327, 0.921439), "pos": Vector3(0.000000, 0.011555, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.170140, 0.033711, -0.199099, 0.964508), "pos": Vector3(0.000000, 0.016797, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.245828, 0.000161, -0.316576, 0.916159), "pos": Vector3(-0.000000, 0.011413, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.R": {"rot": Quaternion(0.582967, -0.399810, -0.011821, 0.707221), "pos": Vector3(0.022739, 0.033010, -0.000680), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.143595, -0.034845, 0.359302, 0.921449), "pos": Vector3(0.000000, 0.011555, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.170138, -0.033717, 0.199133, 0.964501), "pos": Vector3(0.000000, 0.016797, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.245828, -0.000156, 0.316556, 0.916166), "pos": Vector3(0.000000, 0.011414, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.B.L": {"rot": Quaternion(0.753345, 0.533308, -0.287678, 0.255528), "pos": Vector3(-0.000000, 0.153811, -0.063976), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.085829, 0.029629, 0.159585, 0.983000), "pos": Vector3(0.000000, 0.018578, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.B.R": {"rot": Quaternion(0.753345, -0.533309, 0.287678, 0.255528), "pos": Vector3(-0.000000, 0.153811, -0.063976), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.085828, -0.029629, -0.159587, 0.982999), "pos": Vector3(0.000000, 0.018578, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.T.L": {"rot": Quaternion(0.707251, 0.506507, -0.232482, 0.434971), "pos": Vector3(-0.000000, 0.143755, -0.081264), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.T.L.001": {"rot": Quaternion(0.000429, -0.081716, 0.194737, 0.977446), "pos": Vector3(0.000000, 0.019885, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.T.R": {"rot": Quaternion(0.707250, -0.506507, 0.232482, 0.434971), "pos": Vector3(-0.000000, 0.143755, -0.081264), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.T.R.001": {"rot": Quaternion(0.000429, 0.081716, -0.194739, 0.977445), "pos": Vector3(-0.000000, 0.019885, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose": {"rot": Quaternion(0.959732, -0.000000, 0.000000, 0.280917), "pos": Vector3(-0.000000, 0.064497, 0.255738), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.001": {"rot": Quaternion(-0.143642, -0.000000, 0.000000, 0.989630), "pos": Vector3(0.000000, 0.028350, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.002": {"rot": Quaternion(-0.000000, -0.494701, 0.869063, -0.000000), "pos": Vector3(0.000000, 0.034063, 0.018345), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.003": {"rot": Quaternion(0.257607, -0.000000, -0.000000, 0.966250), "pos": Vector3(-0.000000, 0.019785, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.004": {"rot": Quaternion(0.987849, -0.000000, 0.000000, 0.155419), "pos": Vector3(-0.000000, -0.012470, 0.280762), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.L": {"rot": Quaternion(-0.000048, -0.177226, 0.008006, 0.984138), "pos": Vector3(0.000000, 0.057657, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.L.001": {"rot": Quaternion(0.204330, -0.095089, -0.277872, 0.933807), "pos": Vector3(-0.021421, 0.000061, -0.001039), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.R": {"rot": Quaternion(-0.000048, 0.177226, -0.008006, 0.984138), "pos": Vector3(-0.000000, 0.057657, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.R.001": {"rot": Quaternion(0.204330, 0.095089, 0.277872, 0.933807), "pos": Vector3(0.021421, 0.000061, -0.001039), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.01.L": {"rot": Quaternion(-0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.01.R": {"rot": Quaternion(-0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.02.L": {"rot": Quaternion(-0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.02.R": {"rot": Quaternion(0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.03.L": {"rot": Quaternion(-0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.03.R": {"rot": Quaternion(-0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.04.L": {"rot": Quaternion(0.000001, -0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.04.R": {"rot": Quaternion(-0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, -0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-pelvis.L": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-pelvis.R": {"rot": Quaternion(-0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shin.L": {"rot": Quaternion(0.721383, 0.118074, 0.032431, 0.681626), "pos": Vector3(0.000000, 0.230021, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shin.L.001": {"rot": Quaternion(0.000000, -0.000928, 0.000000, 1.000000), "pos": Vector3(-0.000000, 0.238056, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shin.R": {"rot": Quaternion(0.721371, -0.118150, -0.032683, 0.681613), "pos": Vector3(0.000000, 0.230021, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shin.R.001": {"rot": Quaternion(-0.000000, 0.000804, -0.000000, 1.000000), "pos": Vector3(0.000000, 0.238056, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shoulder.L": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shoulder.R": {"rot": Quaternion(0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine": {"rot": Quaternion(0.963439, 0.000000, 0.000000, 0.267927), "pos": Vector3(0.000000, 0.055563, 0.458798), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine.001": {"rot": Quaternion(-0.160162, -0.000011, -0.000095, 0.987091), "pos": Vector3(0.000000, 0.148370, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine.002": {"rot": Quaternion(-0.159818, -0.000080, -0.000271, 0.987146), "pos": Vector3(0.000000, 0.140022, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine.003": {"rot": Quaternion(0.033102, 0.000025, 0.000085, 0.999452), "pos": Vector3(-0.000003, 0.118916, -0.051205), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine.004": {"rot": Quaternion(0.238218, -0.000038, 0.000709, 0.971211), "pos": Vector3(0.000000, 0.106381, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine.005": {"rot": Quaternion(-0.338342, 0.000148, -0.000420, 0.941023), "pos": Vector3(0.000000, 0.067645, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine.006": {"rot": Quaternion(-0.012174, 0.000000, 0.000000, 0.999926), "pos": Vector3(-0.000000, 0.067500, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-teeth.B": {"rot": Quaternion(0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-teeth.T": {"rot": Quaternion(-0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-temple.L": {"rot": Quaternion(0.995124, -0.092335, 0.016753, 0.030351), "pos": Vector3(0.149500, 0.089598, 0.123419), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-temple.R": {"rot": Quaternion(0.995124, 0.092335, -0.016753, 0.030351), "pos": Vector3(-0.149500, 0.089598, 0.123419), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thigh.L": {"rot": Quaternion(0.795322, 0.079607, -0.034451, 0.599949), "pos": Vector3(0.096384, 0.067777, 0.019910), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thigh.L.001": {"rot": Quaternion(0.000000, 0.000085, 0.000000, 1.000000), "pos": Vector3(-0.000000, 0.230021, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thigh.R": {"rot": Quaternion(0.795321, -0.079615, 0.034458, 0.599949), "pos": Vector3(-0.096384, 0.067777, 0.019910), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thigh.R.001": {"rot": Quaternion(0.000000, -0.000195, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.230021, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.01.L": {"rot": Quaternion(-0.064849, 0.708030, 0.171975, 0.681845), "pos": Vector3(0.000174, -0.002335, 0.013870), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.01.R": {"rot": Quaternion(-0.064849, -0.708030, -0.171976, 0.681845), "pos": Vector3(-0.000174, -0.002334, 0.013870), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.041549, 0.012233, -0.027410, 0.998685), "pos": Vector3(-0.000000, 0.084562, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.041548, -0.012233, 0.027409, 0.998686), "pos": Vector3(0.000000, 0.085151, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.03.L": {"rot": Quaternion(-0.098440, -0.015687, -0.022151, 0.994773), "pos": Vector3(-0.000000, 0.030633, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.03.R": {"rot": Quaternion(-0.098437, 0.015687, 0.022153, 0.994773), "pos": Vector3(0.000000, 0.030846, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-toe.L": {"rot": Quaternion(-0.000014, 0.982282, -0.187408, 0.000053), "pos": Vector3(-0.000000, 0.126797, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-toe.R": {"rot": Quaternion(-0.000006, 0.982283, -0.187406, 0.000052), "pos": Vector3(0.000000, 0.126797, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-tongue": {"rot": Quaternion(0.928352, 0.000000, -0.000000, 0.371702), "pos": Vector3(-0.000000, 0.134071, -0.046123), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-tongue.001": {"rot": Quaternion(-0.179217, -0.000000, -0.000000, 0.983810), "pos": Vector3(-0.000000, 0.025104, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-tongue.002": {"rot": Quaternion(-0.355449, 0.000000, -0.000000, 0.934696), "pos": Vector3(0.000000, 0.033328, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-upper_arm.L": {"rot": Quaternion(-0.295286, 0.503695, -0.509431, 0.632122), "pos": Vector3(-0.000862, 0.115608, -0.031376), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(0.000000, 0.001342, 0.000001, 0.999999), "pos": Vector3(-0.000000, 0.115660, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-upper_arm.R": {"rot": Quaternion(-0.295169, -0.503753, 0.509314, 0.632224), "pos": Vector3(0.000862, 0.115608, -0.031376), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(0.000000, -0.001338, 0.000001, 0.999999), "pos": Vector3(-0.000000, 0.115697, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"MCH-eye.L": {"rot": Quaternion(0.002290, -0.000001, 0.022724, 0.999739), "pos": Vector3(-0.000000, -0.036917, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"MCH-eye.R": {"rot": Quaternion(0.002290, 0.000001, -0.022724, 0.999739), "pos": Vector3(-0.000000, -0.036917, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"MCH-jaw_master_bottom": {"rot": Quaternion(0.926916, -0.000000, 0.000000, 0.375270), "pos": Vector3(-0.000000, 0.017268, 0.127645), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"MCH-jaw_master_top": {"rot": Quaternion(0.926916, -0.000000, 0.000000, 0.375269), "pos": Vector3(-0.000000, 0.017268, 0.127645), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"MCH-spine": {"rot": Quaternion(-0.785633, 0.000000, 0.000000, 0.618692), "pos": Vector3(0.000000, -0.105659, 0.003599), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"MCH-spine.001": {"rot": Quaternion(0.101924, 0.000000, 0.000000, 0.994792), "pos": Vector3(0.000000, -0.089058, 0.119399), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"MCH-spine.002": {"rot": Quaternion(0.101924, 0.000000, 0.000000, 0.994792), "pos": Vector3(0.000053, -0.093139, 0.137971), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"MCH-spine.003": {"rot": Quaternion(-0.452571, 0.000000, 0.000000, 0.891728), "pos": Vector3(0.000058, 0.114779, 0.000981), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"MCH-thigh_tweak.L": {"rot": Quaternion(0.943991, 0.002330, -0.000910, 0.329961), "pos": Vector3(0.102390, 0.069326, 0.018330), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"MCH-thigh_tweak.R": {"rot": Quaternion(0.943991, -0.002345, 0.000916, 0.329961), "pos": Vector3(-0.102390, 0.069326, 0.018330), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"MCH-torso.parent": {"rot": Quaternion(-0.573576, 0.000000, 0.000000, 0.819152), "pos": Vector3(0.000000, 0.599986, 0.027987), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-breast.L": {"rot": Quaternion(-0.024750, 0.404944, 0.913999, 0.003777), "pos": Vector3(0.090529, 0.101775, -0.048059), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-breast.R": {"rot": Quaternion(0.024750, 0.404944, 0.913999, -0.003777), "pos": Vector3(-0.090529, 0.101775, -0.048059), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-ear.L": {"rot": Quaternion(-0.072713, -0.104992, -0.069656, 0.989362), "pos": Vector3(0.136241, -0.011708, 0.120375), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-ear.R": {"rot": Quaternion(-0.072713, 0.104991, 0.069656, 0.989362), "pos": Vector3(-0.136241, -0.011708, 0.120375), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-eye.L": {"rot": Quaternion(0.000000, -0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, -0.036917, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-eye.R": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000000, -0.036917, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-face": {"rot": Quaternion(0.064323, 0.000000, 0.000000, 0.997929), "pos": Vector3(-0.000000, 0.013273, -0.063052), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-jaw_master": {"rot": Quaternion(0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, -0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-nose_master": {"rot": Quaternion(-0.000000, 0.764898, 0.644151, 0.000000), "pos": Vector3(-0.000000, -0.008106, 0.269320), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-palm.01.L": {"rot": Quaternion(0.012483, 0.735519, 0.073815, 0.673355), "pos": Vector3(-0.002439, 0.022887, 0.013470), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-palm.01.R": {"rot": Quaternion(0.012482, -0.735520, -0.073815, 0.673355), "pos": Vector3(0.002439, 0.022887, 0.013470), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-palm.02.L": {"rot": Quaternion(-0.003358, 0.740178, -0.008756, 0.672345), "pos": Vector3(-0.005718, 0.026010, 0.000294), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-palm.02.R": {"rot": Quaternion(-0.003358, -0.740178, 0.008756, 0.672345), "pos": Vector3(0.005718, 0.026010, 0.000294), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-palm.03.L": {"rot": Quaternion(-0.026702, 0.705052, -0.051861, 0.706752), "pos": Vector3(-0.006327, 0.025457, -0.012324), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-palm.03.R": {"rot": Quaternion(-0.026702, -0.705052, 0.051861, 0.706752), "pos": Vector3(0.006327, 0.025457, -0.012324), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-palm.04.L": {"rot": Quaternion(-0.035085, 0.741244, -0.079435, 0.665594), "pos": Vector3(-0.005608, 0.023181, -0.024621), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-palm.04.R": {"rot": Quaternion(-0.035085, -0.741244, 0.079435, 0.665594), "pos": Vector3(0.005608, 0.023181, -0.024621), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-pelvis.L": {"rot": Quaternion(0.201099, 0.901563, 0.266767, -0.274917), "pos": Vector3(0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-pelvis.R": {"rot": Quaternion(-0.201099, 0.901563, 0.266767, 0.274916), "pos": Vector3(0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-shoulder.L": {"rot": Quaternion(-0.424921, -0.424921, -0.565192, 0.565192), "pos": Vector3(0.031147, 0.116327, 0.001456), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-shoulder.R": {"rot": Quaternion(-0.424921, 0.424921, 0.565192, 0.565192), "pos": Vector3(-0.031147, 0.116327, 0.001455), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-spine": {"rot": Quaternion(-0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-spine.003": {"rot": Quaternion(-0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-spine.004": {"rot": Quaternion(0.443535, -0.000195, 0.000400, 0.896257), "pos": Vector3(0.000060, 0.096338, 0.045121), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-spine.005": {"rot": Quaternion(-0.338342, 0.000148, -0.000421, 0.941023), "pos": Vector3(0.000000, 0.067644, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-spine.006": {"rot": Quaternion(-0.012174, -0.000000, 0.000000, 0.999926), "pos": Vector3(0.000000, 0.067500, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-teeth.B": {"rot": Quaternion(0.884117, -0.000000, 0.000000, 0.467266), "pos": Vector3(-0.000000, 0.146239, -0.054980), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-teeth.T": {"rot": Quaternion(-0.764899, -0.000000, -0.000000, 0.644151), "pos": Vector3(-0.000000, -0.018673, 0.270150), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.L.002": {"rot": Quaternion(0.151275, 0.122594, 0.013618, 0.980766), "pos": Vector3(0.000000, 0.110090, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.L.004": {"rot": Quaternion(-0.112942, -0.002858, 0.232457, 0.966023), "pos": Vector3(0.000000, 0.185912, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.R.002": {"rot": Quaternion(0.151275, -0.122594, -0.013618, 0.980766), "pos": Vector3(0.000000, 0.110090, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.R.004": {"rot": Quaternion(-0.112942, 0.002858, -0.232457, 0.966023), "pos": Vector3(0.000000, 0.185912, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"eye_master.L": {"rot": Quaternion(0.019407, 0.764460, 0.643781, 0.027756), "pos": Vector3(0.058004, 0.059502, 0.222988), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"eye_master.R": {"rot": Quaternion(-0.019407, 0.764460, 0.643781, -0.027755), "pos": Vector3(-0.058004, 0.059502, 0.222988), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"jaw_master": {"rot": Quaternion(0.926916, -0.000000, 0.000000, 0.375270), "pos": Vector3(-0.000000, 0.017269, 0.127644), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"spine_fk": {"rot": Quaternion(0.902277, 0.000000, 0.000000, 0.431156), "pos": Vector3(0.000000, -0.000000, -0.016157), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"spine_fk.001": {"rot": Quaternion(0.718482, 0.000000, 0.000000, 0.695546), "pos": Vector3(0.000000, 0.024719, 0.001826), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"spine_fk.002": {"rot": Quaternion(0.560043, 0.000000, 0.000000, 0.828464), "pos": Vector3(0.000000, 0.028579, 0.001478), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"spine_fk.003": {"rot": Quaternion(0.380993, 0.000000, 0.000000, 0.924578), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"thigh_tweak.L": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(-0.006017, 0.002165, -0.000270), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"thigh_tweak.R": {"rot": Quaternion(0.000000, -0.000000, -0.000000, 1.000000), "pos": Vector3(0.006017, 0.002165, -0.000270), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"torso": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, -0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"tweak_spine": {"rot": Quaternion(-0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, -0.148370, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"tweak_spine.003": {"rot": Quaternion(0.224951, 0.000000, 0.000000, 0.974370), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
}


## Postura base (dicionario osso -> {"rot","pos"}) para o palco aplicar.
func base_pose() -> Dictionary:
	return BASE_POSE


## Parceiro masculino na pose (delta sobre o repouso do male.glb,
## medido no hibana_amazon.blend, frame base 686): 177 ossos (171 DEF + 6 nao-DEF
## com peso de pele). O no do modelo fica na identidade — o
## deslocamento relativo a Hibana esta nos locais dos ossos.
## DESVIO DELIBERADO (2026-12-10, Fidelidade V30, V-VAL-11): o DEF-spine dele foi
## levantado (+0,074 m em Y no mundo, +0,035 m em X) porque na fonte a pelve dele esta
## 82 mm abaixo da base da peca — a peca flutua, sem conexao com ele (medido no HEAD
## 2f65863, apos o V-VAL-15). Padrao do fix da ride (12a75ce, +0,214 m). Sem re-aim
## da peca: o eixo ja passa a 34,7 mm da ancora vaginal, dentro do raio da haste.
## A BASE_POSE dela nao foi tocada.
## RE-DERIVADO sem shear (2026-12-12, frente corpo-dele): rotacoes globais ja
## eram as do Blender (polar p50 0,0 deg) e origens = Blender+translacao
## (+levantamentos deliberados); a doenca era so a anisotropia da base global
## (sv p50 1.07, shear p90 0.23). Base global alvo =
## magnitude_geometrica * polar(base antiga): sv -> 1,000, shear -> 0, origens
## e volume preservados, escala local uniforme. Ver
## scratch/corpo-dele-reconstrucao/CORPO_DELE_CLEAN_REPORT.md.
const MALE_BASE_POSE := {
	"DEF-breast.L": {"rot": Quaternion(0.330025, 0.386790, 0.577057, 0.639126), "pos": Vector3(0.479251, 0.081267, -1.202700), "scale": Vector3(1.033884, 1.033884, 1.033884)},
	"DEF-breast.R": {"rot": Quaternion(0.339079, 0.386790, 0.571784, 0.639126), "pos": Vector3(0.307891, 0.244482, -1.226583), "scale": Vector3(1.033884, 1.033884, 1.033884)},
	"DEF-brow.B.L": {"rot": Quaternion(0.059706, 0.936462, 0.321197, -0.127695), "pos": Vector3(-0.601512, -1.127090, 0.081715), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-brow.B.L.001": {"rot": Quaternion(-0.251231, 0.004436, 0.019276, 0.967725), "pos": Vector3(-0.000001, 0.026927, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.L.002": {"rot": Quaternion(-0.304004, 0.009492, 0.060796, 0.950682), "pos": Vector3(-0.000000, 0.025907, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.L.003": {"rot": Quaternion(-0.206722, 0.003956, 0.071053, 0.975808), "pos": Vector3(0.000000, 0.015337, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.L.004": {"rot": Quaternion(0.294987, 0.156075, 0.845012, -0.417825), "pos": Vector3(-0.572691, -1.110376, 0.148576), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-brow.B.R": {"rot": Quaternion(-0.235731, -0.000817, -0.030071, 0.971353), "pos": Vector3(-0.576678, -1.145576, 0.273727), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-brow.B.R.001": {"rot": Quaternion(-0.251221, -0.004434, -0.019267, 0.967728), "pos": Vector3(0.000000, 0.026927, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R.002": {"rot": Quaternion(-0.304013, -0.009494, -0.060808, 0.950678), "pos": Vector3(0.000000, 0.025907, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R.003": {"rot": Quaternion(-0.206717, -0.003955, -0.071043, 0.975810), "pos": Vector3(0.000001, 0.015337, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R.004": {"rot": Quaternion(0.857073, 0.364534, 0.223036, -0.287744), "pos": Vector3(-0.565248, -1.115916, 0.206126), "scale": Vector3(1.033880, 1.033880, 1.033880)},
	"DEF-brow.T.L": {"rot": Quaternion(-0.137351, 0.358907, 0.369857, 0.845888), "pos": Vector3(-0.590899, -1.157555, 0.074619), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.504988, 0.502247, -0.087452, 0.696482), "pos": Vector3(-0.633650, -1.116906, 0.076573), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.230457, 0.001448, 0.250761, 0.940216), "pos": Vector3(-0.000001, 0.068701, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.L.003": {"rot": Quaternion(0.916219, 0.280867, -0.093276, 0.270105), "pos": Vector3(-0.569097, -1.089293, 0.152155), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-brow.T.R": {"rot": Quaternion(-0.313493, 0.867878, 0.263219, 0.281470), "pos": Vector3(-0.565361, -1.176562, 0.272072), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-brow.T.R.001": {"rot": Quaternion(0.069588, 0.799727, -0.443523, 0.398599), "pos": Vector3(-0.606224, -1.137319, 0.288623), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.230460, -0.001449, -0.250760, 0.940216), "pos": Vector3(0.000000, 0.068700, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.R.003": {"rot": Quaternion(-0.001788, -0.389601, 0.890777, -0.233932), "pos": Vector3(-0.562161, -1.094455, 0.205778), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-cheek.B.L": {"rot": Quaternion(-0.649683, 0.051600, 0.445121, 0.614098), "pos": Vector3(-0.495179, -1.184716, 0.131516), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.666128, 0.000001, 0.080984, 0.741427), "pos": Vector3(-0.000000, 0.085693, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.B.R": {"rot": Quaternion(-0.351584, 0.551113, 0.756600, 0.014831), "pos": Vector3(-0.487766, -1.190232, 0.188829), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.666128, 0.000000, -0.080985, 0.741428), "pos": Vector3(-0.000000, 0.085693, -0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.T.L": {"rot": Quaternion(0.283635, 0.073099, -0.693199, 0.658546), "pos": Vector3(-0.590899, -1.157555, 0.074619), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.371600, -0.000001, 0.522112, 0.767667), "pos": Vector3(0.000001, 0.058251, -0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.T.R": {"rot": Quaternion(0.655091, 0.686440, -0.305945, -0.077803), "pos": Vector3(-0.565361, -1.176562, 0.272072), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.371602, -0.000001, -0.522112, 0.767666), "pos": Vector3(-0.000001, 0.058252, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-chin": {"rot": Quaternion(0.594728, -0.168579, 0.731728, -0.287148), "pos": Vector3(-0.462462, 1.102626, 0.605083), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-chin.001": {"rot": Quaternion(-0.505840, 0.000000, -0.000001, 0.862627), "pos": Vector3(-0.000000, 0.018714, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-chin.L": {"rot": Quaternion(-0.526525, -0.000001, 0.288905, 0.799566), "pos": Vector3(0.000000, 0.069996, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-chin.R": {"rot": Quaternion(-0.526525, 0.000001, -0.288905, 0.799566), "pos": Vector3(0.000001, 0.069994, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L": {"rot": Quaternion(-0.251387, 0.656247, 0.342601, 0.623514), "pos": Vector3(-0.513398, -1.303836, 0.178224), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-ear.L.001": {"rot": Quaternion(-0.585794, 0.411780, 0.468292, 0.517673), "pos": Vector3(-0.542516, -1.279268, 0.183461), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-ear.L.002": {"rot": Quaternion(0.866041, 0.198630, -0.448385, -0.097316), "pos": Vector3(-0.566401, -1.282352, 0.178007), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-ear.L.003": {"rot": Quaternion(-0.517760, -0.000001, -0.192017, 0.833699), "pos": Vector3(-0.000000, 0.033813, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L.004": {"rot": Quaternion(0.397461, 0.759547, -0.032685, 0.513853), "pos": Vector3(-0.528519, -1.320014, 0.169710), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-ear.R": {"rot": Quaternion(-0.170805, 0.718525, 0.256472, 0.623514), "pos": Vector3(-0.697522, -1.143194, 0.149318), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-ear.R.001": {"rot": Quaternion(-0.284619, 0.572644, 0.623063, 0.450403), "pos": Vector3(-0.719262, -1.112041, 0.155301), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-ear.R.002": {"rot": Quaternion(-0.332499, 0.057477, 0.939440, -0.059944), "pos": Vector3(-0.741169, -1.110521, 0.166591), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-ear.R.003": {"rot": Quaternion(-0.517758, -0.000000, 0.192015, 0.833701), "pos": Vector3(-0.000000, 0.033812, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R.004": {"rot": Quaternion(0.108493, 0.628587, -0.449532, 0.625323), "pos": Vector3(-0.714097, -1.156772, 0.159508), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-eye.L": {"rot": Quaternion(0.219674, 0.293736, 0.690430, 0.623513), "pos": Vector3(0.660480, 0.062530, -1.197904), "scale": Vector3(1.033882, 1.033882, 1.033882)},
	"DEF-eye.R": {"rot": Quaternion(0.215683, 0.296589, 0.690468, 0.623514), "pos": Vector3(0.538299, 0.179564, -1.205242), "scale": Vector3(1.033882, 1.033882, 1.033882)},
	"DEF-eye_iris.L": {"rot": Quaternion(-0.000001, 0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000001, 0.043891, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_iris.R": {"rot": Quaternion(-0.000001, 0.000000, -0.000000, 1.000000), "pos": Vector3(0.000001, 0.043890, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_master.L": {"rot": Quaternion(0.217683, 0.313889, 0.682143, 0.623514), "pos": Vector3(0.660163, 0.034164, -1.199223), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-eye_master.R": {"rot": Quaternion(0.217683, 0.313889, 0.682142, 0.623514), "pos": Vector3(0.539357, 0.143097, -1.209643), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.092539, -0.008237, -0.047181, 0.994557), "pos": Vector3(0.003984, 0.066227, -0.008460), "scale": Vector3(0.999999, 0.999999, 0.999999)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.125597, 0.012679, 0.042805, 0.991076), "pos": Vector3(-0.000255, 0.063516, 0.005678), "scale": Vector3(0.999881, 0.999881, 0.999881)},
	"DEF-f_index.02.L": {"rot": Quaternion(0.068114, 0.001971, -0.014951, 0.997564), "pos": Vector3(0.001297, 0.048045, -0.001596), "scale": Vector3(0.999996, 0.999996, 0.999996)},
	"DEF-f_index.02.R": {"rot": Quaternion(-0.096334, -0.004738, 0.014668, 0.995230), "pos": Vector3(0.000074, 0.049195, 0.002853), "scale": Vector3(0.999893, 0.999893, 0.999893)},
	"DEF-f_index.03.L": {"rot": Quaternion(0.187969, 0.009042, 0.007142, 0.982107), "pos": Vector3(0.000854, 0.026385, -0.000752), "scale": Vector3(0.999978, 0.999978, 0.999978)},
	"DEF-f_index.03.R": {"rot": Quaternion(0.023379, -0.007412, -0.008826, 0.999660), "pos": Vector3(-0.000141, 0.026553, 0.001626), "scale": Vector3(0.999990, 0.999990, 0.999990)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.027640, -0.070530, 0.051962, 0.995772), "pos": Vector3(0.003926, 0.070909, -0.007915), "scale": Vector3(1.000005, 1.000005, 1.000005)},
	"DEF-f_middle.01.R": {"rot": Quaternion(0.061532, 0.071414, -0.058996, 0.993797), "pos": Vector3(-0.000354, 0.069184, 0.005320), "scale": Vector3(1.000007, 1.000007, 1.000007)},
	"DEF-f_middle.02.L": {"rot": Quaternion(0.085041, 0.026135, -0.026338, 0.995686), "pos": Vector3(0.001166, 0.057329, -0.002127), "scale": Vector3(0.999964, 0.999964, 0.999964)},
	"DEF-f_middle.02.R": {"rot": Quaternion(-0.079746, -0.030551, 0.021931, 0.996106), "pos": Vector3(-0.000513, 0.058349, 0.003447), "scale": Vector3(0.999981, 0.999981, 0.999981)},
	"DEF-f_middle.03.L": {"rot": Quaternion(0.178363, -0.025694, 0.008471, 0.983593), "pos": Vector3(0.000715, 0.023803, -0.000741), "scale": Vector3(0.999963, 0.999963, 0.999963)},
	"DEF-f_middle.03.R": {"rot": Quaternion(0.013990, 0.027135, -0.004411, 0.999524), "pos": Vector3(-0.000272, 0.023993, 0.001447), "scale": Vector3(0.999999, 0.999999, 0.999999)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(-0.004056, -0.067092, 0.142274, 0.987542), "pos": Vector3(0.003220, 0.070003, -0.006406), "scale": Vector3(1.000011, 1.000011, 1.000011)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(0.030191, 0.064412, -0.150678, 0.986020), "pos": Vector3(0.000328, 0.069159, 0.003155), "scale": Vector3(0.999735, 0.999735, 0.999735)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(0.075749, -0.031282, 0.048841, 0.995439), "pos": Vector3(0.000919, 0.042482, -0.001426), "scale": Vector3(0.999919, 0.999919, 0.999919)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(-0.088927, 0.039192, -0.040464, 0.994444), "pos": Vector3(-0.000420, 0.043436, 0.002316), "scale": Vector3(0.999797, 0.999797, 0.999797)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(0.169775, -0.031192, 0.020542, 0.984775), "pos": Vector3(0.000428, 0.018550, -0.000689), "scale": Vector3(0.999892, 0.999892, 0.999892)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(0.005157, 0.034095, -0.016042, 0.999277), "pos": Vector3(-0.000350, 0.018819, 0.001092), "scale": Vector3(0.999991, 0.999991, 0.999991)},
	"DEF-f_ring.01.L": {"rot": Quaternion(0.004839, -0.009601, 0.115338, 0.993268), "pos": Vector3(0.002844, 0.071004, -0.007502), "scale": Vector3(1.000013, 1.000013, 1.000013)},
	"DEF-f_ring.01.R": {"rot": Quaternion(0.039201, 0.008202, -0.120674, 0.991884), "pos": Vector3(-0.000543, 0.069897, 0.004282), "scale": Vector3(0.999980, 0.999980, 0.999980)},
	"DEF-f_ring.02.L": {"rot": Quaternion(0.075917, -0.000840, 0.006811, 0.997091), "pos": Vector3(0.001197, 0.057682, -0.002075), "scale": Vector3(0.999986, 0.999986, 0.999986)},
	"DEF-f_ring.02.R": {"rot": Quaternion(-0.088951, 0.001778, -0.005472, 0.996019), "pos": Vector3(-0.000527, 0.058722, 0.003391), "scale": Vector3(0.999926, 0.999926, 0.999926)},
	"DEF-f_ring.03.L": {"rot": Quaternion(0.179231, -0.061958, 0.016090, 0.981722), "pos": Vector3(0.000600, 0.022482, -0.000778), "scale": Vector3(0.999910, 0.999910, 0.999910)},
	"DEF-f_ring.03.R": {"rot": Quaternion(0.015002, 0.063964, -0.006559, 0.997818), "pos": Vector3(-0.000336, 0.022644, 0.001361), "scale": Vector3(0.999992, 0.999992, 0.999992)},
	"DEF-foot.L": {"rot": Quaternion(-0.386814, 0.174396, 0.008680, 0.905475), "pos": Vector3(-0.004746, 0.181996, 0.022448), "scale": Vector3(0.949072, 0.949072, 0.949072)},
	"DEF-foot.R": {"rot": Quaternion(-0.352027, -0.182270, 0.055639, 0.916384), "pos": Vector3(0.003478, 0.185146, 0.014038), "scale": Vector3(0.971689, 0.971689, 0.971689)},
	"DEF-forearm.L": {"rot": Quaternion(0.563814, 0.234462, -0.166089, 0.774310), "pos": Vector3(-0.000101, 0.141561, -0.000275), "scale": Vector3(1.015049, 1.015049, 1.015049)},
	"DEF-forearm.L.001": {"rot": Quaternion(0.001794, 0.086308, -0.000282, 0.996267), "pos": Vector3(0.000481, 0.125382, 0.002639), "scale": Vector3(1.076540, 1.076540, 1.076540)},
	"DEF-forearm.R": {"rot": Quaternion(0.779984, -0.210491, 0.326103, 0.490892), "pos": Vector3(-0.000117, 0.130402, 0.000136), "scale": Vector3(1.001290, 1.001290, 1.001290)},
	"DEF-forearm.R.001": {"rot": Quaternion(-0.001583, -0.243644, 0.000576, 0.969863), "pos": Vector3(-0.000045, 0.126238, -0.001033), "scale": Vector3(1.032567, 1.032567, 1.032567)},
	"DEF-forehead.L": {"rot": Quaternion(0.914577, 0.397818, -0.038841, -0.061490), "pos": Vector3(-0.601043, -1.059422, 0.158491), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.882222, 0.454662, -0.121429, 0.014906), "pos": Vector3(-0.616461, -1.063194, 0.123167), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.824977, 0.356007, -0.431032, 0.082967), "pos": Vector3(-0.653968, -1.094313, 0.081816), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-forehead.R": {"rot": Quaternion(0.040628, -0.077011, 0.913720, -0.396905), "pos": Vector3(-0.593938, -1.064711, 0.213423), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-forehead.R.001": {"rot": Quaternion(-0.050441, -0.156616, 0.885063, -0.435421), "pos": Vector3(-0.600038, -1.075417, 0.250136), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-forehead.R.002": {"rot": Quaternion(-0.354030, -0.205771, 0.861612, -0.299908), "pos": Vector3(-0.626653, -1.114643, 0.293009), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-hand.L": {"rot": Quaternion(-0.447307, 0.085329, 0.158223, 0.876128), "pos": Vector3(-0.000012, 0.116473, 0.002068), "scale": Vector3(1.041999, 1.041999, 1.041999)},
	"DEF-hand.R": {"rot": Quaternion(-0.280608, -0.244285, -0.051046, 0.926811), "pos": Vector3(-0.000279, 0.122260, -0.000519), "scale": Vector3(1.028582, 1.028582, 1.028582)},
	"DEF-jaw": {"rot": Quaternion(0.457714, 0.096460, 0.744675, -0.476080), "pos": Vector3(-0.504325, 1.130351, 0.620422), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-jaw.L": {"rot": Quaternion(-0.117309, -0.552655, -0.384282, 0.730163), "pos": Vector3(-0.620083, 1.022079, 0.652929), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-jaw.L.001": {"rot": Quaternion(-0.298707, -0.000000, 0.157657, 0.941232), "pos": Vector3(0.000001, 0.055257, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw.R": {"rot": Quaternion(0.060778, -0.562562, -0.593059, 0.572810), "pos": Vector3(-0.592722, 1.155089, 0.487179), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-jaw.R.001": {"rot": Quaternion(-0.298707, 0.000000, -0.157656, 0.941232), "pos": Vector3(-0.000001, 0.055256, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw_master": {"rot": Quaternion(-0.217683, -0.398011, -0.636735, 0.623514), "pos": Vector3(-0.606402, 1.088584, 0.570054), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-lid.B.L": {"rot": Quaternion(0.826952, -0.165352, 0.536921, -0.022892), "pos": Vector3(0.614791, 0.056444, -1.171669), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.097238, -0.016501, -0.126258, 0.987082), "pos": Vector3(0.000000, 0.012511, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.224861, -0.023277, -0.148981, 0.962653), "pos": Vector3(-0.000001, 0.016664, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.022742, -0.014687, -0.315980, 0.948380), "pos": Vector3(0.000001, 0.019080, -0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.R": {"rot": Quaternion(-0.319554, 0.793181, -0.032143, 0.517412), "pos": Vector3(0.500417, 0.115640, -1.177332), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.097239, 0.016502, 0.126256, 0.987082), "pos": Vector3(-0.000001, 0.012512, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.224859, 0.023275, 0.148986, 0.962653), "pos": Vector3(0.000000, 0.016664, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.022745, 0.014688, 0.315967, 0.948384), "pos": Vector3(-0.000000, 0.019080, -0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.L": {"rot": Quaternion(0.213160, 0.878671, 0.380186, 0.194831), "pos": Vector3(0.633554, 0.002754, -1.167708), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.145648, 0.031516, -0.342099, 0.927772), "pos": Vector3(0.000001, 0.013586, -0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.158857, 0.029526, -0.159875, 0.973824), "pos": Vector3(-0.000001, 0.021752, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.244099, -0.002717, -0.303551, 0.921013), "pos": Vector3(0.000001, 0.014575, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.R": {"rot": Quaternion(0.804389, 0.341058, 0.220769, 0.433472), "pos": Vector3(0.504935, 0.172091, -1.183907), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.145647, -0.031517, 0.342105, 0.927770), "pos": Vector3(0.000000, 0.013585, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.158856, -0.029528, 0.159885, 0.973822), "pos": Vector3(0.000000, 0.021753, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.244101, 0.002722, 0.303535, 0.921018), "pos": Vector3(-0.000001, 0.014574, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.B.L": {"rot": Quaternion(0.867565, -0.317548, -0.154894, 0.350003), "pos": Vector3(-0.474643, 1.057938, 0.567211), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.087973, 0.029605, 0.163553, 0.982158), "pos": Vector3(-0.000000, 0.015502, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.B.R": {"rot": Quaternion(0.033481, 0.849830, -0.434053, -0.297095), "pos": Vector3(-0.474643, 1.057938, 0.567211), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.087983, -0.029606, -0.163557, 0.982157), "pos": Vector3(-0.000000, 0.015502, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.T.L": {"rot": Quaternion(0.755806, -0.360493, -0.250741, 0.485727), "pos": Vector3(-0.480565, 1.044915, 0.555784), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-lip.T.L.001": {"rot": Quaternion(-0.002942, -0.082346, 0.196989, 0.976937), "pos": Vector3(-0.000001, 0.016617, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.T.R": {"rot": Quaternion(0.066695, 0.890927, -0.251118, -0.372480), "pos": Vector3(-0.480565, 1.044915, 0.555784), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-lip.T.R.001": {"rot": Quaternion(-0.002938, 0.082346, -0.196992, 0.976936), "pos": Vector3(0.000001, 0.016617, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose": {"rot": Quaternion(-0.567358, -0.444377, 0.605288, -0.338024), "pos": Vector3(-0.542420, -1.122168, 0.173048), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-nose.001": {"rot": Quaternion(-0.148098, 0.000000, 0.000000, 0.988973), "pos": Vector3(-0.000000, 0.021988, -0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.002": {"rot": Quaternion(0.609864, -0.497254, 0.434619, -0.438077), "pos": Vector3(0.491645, 0.006837, -1.105064), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-nose.003": {"rot": Quaternion(0.262793, -0.000000, -0.000001, 0.964852), "pos": Vector3(0.000000, 0.015604, -0.000000), "scale": Vector3(0.999999, 0.999999, 0.999999)},
	"DEF-nose.004": {"rot": Quaternion(-0.609308, -0.354705, 0.661838, -0.254753), "pos": Vector3(-0.491695, -1.160989, 0.162750), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-nose.L": {"rot": Quaternion(-0.023362, -0.176838, 0.035902, 0.983307), "pos": Vector3(-0.000000, 0.045920, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.L.001": {"rot": Quaternion(0.308147, 0.430908, 0.384140, 0.756175), "pos": Vector3(0.503067, -0.011812, -1.133931), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-nose.R": {"rot": Quaternion(-0.023359, 0.176837, -0.035904, 0.983308), "pos": Vector3(0.000001, 0.045920, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.R.001": {"rot": Quaternion(0.349811, 0.430676, 0.766524, 0.323407), "pos": Vector3(0.498689, 0.022042, -1.137170), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-palm.01.L": {"rot": Quaternion(0.000366, 0.002389, -0.001989, 0.999995), "pos": Vector3(0.000556, -0.000075, -0.001194), "scale": Vector3(1.000009, 1.000009, 1.000009)},
	"DEF-palm.01.R": {"rot": Quaternion(-0.001809, 0.000571, 0.000197, 0.999998), "pos": Vector3(-0.000087, -0.000598, 0.001704), "scale": Vector3(0.999582, 0.999582, 0.999582)},
	"DEF-palm.02.L": {"rot": Quaternion(-0.000142, 0.002087, -0.002029, 0.999996), "pos": Vector3(0.000423, 0.000207, -0.000862), "scale": Vector3(0.999962, 0.999962, 0.999962)},
	"DEF-palm.02.R": {"rot": Quaternion(-0.001924, 0.000752, -0.002764, 0.999994), "pos": Vector3(-0.000303, -0.000438, 0.001502), "scale": Vector3(0.999918, 0.999918, 0.999918)},
	"DEF-palm.03.L": {"rot": Quaternion(-0.000811, 0.001940, -0.002029, 0.999996), "pos": Vector3(0.000195, 0.000420, -0.000481), "scale": Vector3(0.999912, 0.999912, 0.999912)},
	"DEF-palm.03.R": {"rot": Quaternion(-0.001440, 0.000663, -0.005052, 0.999986), "pos": Vector3(-0.000440, -0.000197, 0.001022), "scale": Vector3(0.998865, 0.998865, 0.998865)},
	"DEF-palm.04.L": {"rot": Quaternion(-0.000852, 0.001611, -0.002069, 0.999996), "pos": Vector3(0.000060, 0.000608, -0.000019), "scale": Vector3(0.999640, 0.999640, 0.999640)},
	"DEF-palm.04.R": {"rot": Quaternion(-0.001569, 0.000580, -0.005257, 0.999985), "pos": Vector3(-0.000221, 0.000001, 0.000500), "scale": Vector3(0.997953, 0.997953, 0.997953)},
	"DEF-pelvis.L": {"rot": Quaternion(0.620833, 0.484270, 0.478314, 0.388927), "pos": Vector3(0.120659, -0.157989, -0.680001), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-pelvis.R": {"rot": Quaternion(0.295993, 0.870759, 0.053879, 0.388927), "pos": Vector3(-0.303903, -0.235236, -0.595169), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-shin.L": {"rot": Quaternion(0.498937, -0.283379, 0.127679, 0.808985), "pos": Vector3(0.000001, 0.227732, 0.000000), "scale": Vector3(1.147884, 1.147884, 1.147884)},
	"DEF-shin.L.001": {"rot": Quaternion(-0.047402, 0.155843, -0.000957, 0.986643), "pos": Vector3(0.000049, 0.200081, 0.006153), "scale": Vector3(1.091254, 1.091254, 1.091254)},
	"DEF-shin.R": {"rot": Quaternion(0.545560, 0.278211, -0.150246, 0.776137), "pos": Vector3(-0.000000, 0.223589, -0.000000), "scale": Vector3(1.135530, 1.135530, 1.135530)},
	"DEF-shin.R.001": {"rot": Quaternion(-0.031115, -0.168541, 0.001467, 0.985202), "pos": Vector3(0.000025, 0.201796, 0.003176), "scale": Vector3(1.086753, 1.086753, 1.086753)},
	"DEF-shoulder.L": {"rot": Quaternion(0.417120, -0.334563, 0.552808, 0.639126), "pos": Vector3(0.035394, -0.462771, -1.213817), "scale": Vector3(1.033883, 1.033883, 1.033883)},
	"DEF-shoulder.R": {"rot": Quaternion(-0.417120, 0.334563, 0.552808, 0.639126), "pos": Vector3(-0.078896, 0.421905, -1.220913), "scale": Vector3(1.033883, 1.033883, 1.033883)},
	"DEF-spine": {"rot": Quaternion(0.117728, 0.173810, 0.725261, 0.655688), "pos": Vector3(0.142600, -0.035875, 0.305544), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-spine.001": {"rot": Quaternion(-0.105024, -0.000944, -0.004193, 0.994460), "pos": Vector3(0.000001, 0.161688, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine.002": {"rot": Quaternion(0.070736, -0.031044, 0.167675, 0.982811), "pos": Vector3(0.000000, 0.201260, 0.000000), "scale": Vector3(1.015199, 1.015199, 1.015199)},
	"DEF-spine.003": {"rot": Quaternion(-0.112093, -0.063710, -0.218704, 0.967236), "pos": Vector3(0.004914, 0.159659, -0.002466), "scale": Vector3(0.985501, 0.985501, 0.985501)},
	"DEF-spine.004": {"rot": Quaternion(0.229120, -0.014475, 0.173000, 0.957792), "pos": Vector3(-0.001155, 0.109899, 0.000313), "scale": Vector3(0.999898, 0.999898, 0.999898)},
	"DEF-spine.005": {"rot": Quaternion(-0.019523, 0.006090, -0.003083, 0.999786), "pos": Vector3(0.000310, 0.114753, 0.000075), "scale": Vector3(1.000164, 1.000164, 1.000164)},
	"DEF-spine.006": {"rot": Quaternion(0.157257, 0.016261, -0.122373, 0.979812), "pos": Vector3(-0.000448, 0.123730, 0.000413), "scale": Vector3(1.014897, 1.014897, 1.014897)},
	"DEF-teeth.B": {"rot": Quaternion(-0.217683, -0.313889, 0.682142, 0.623514), "pos": Vector3(-0.479707, -0.005446, -1.130259), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-teeth.T": {"rot": Quaternion(-0.217683, -0.313889, 0.682142, 0.623514), "pos": Vector3(-0.493426, -0.004098, -1.133099), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-temple.L": {"rot": Quaternion(-0.665557, -0.222743, 0.670977, -0.239187), "pos": Vector3(-0.658465, -1.154725, 0.065521), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-temple.R": {"rot": Quaternion(-0.598606, -0.327832, 0.720016, -0.125592), "pos": Vector3(-0.628361, -1.177131, 0.298275), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-thigh.L": {"rot": Quaternion(0.409729, 0.522683, -0.108897, 0.739639), "pos": Vector3(0.079650, 0.075816, 0.019651), "scale": Vector3(0.933919, 0.933919, 0.933919)},
	"DEF-thigh.L.001": {"rot": Quaternion(-0.000000, -0.311623, -0.000000, 0.950206), "pos": Vector3(-0.000001, 0.227733, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thigh.R": {"rot": Quaternion(0.248831, -0.703479, 0.180212, 0.640877), "pos": Vector3(-0.079649, 0.075817, 0.019652), "scale": Vector3(0.951222, 0.951222, 0.951222)},
	"DEF-thigh.R.001": {"rot": Quaternion(-0.000000, 0.312048, 0.000000, 0.950066), "pos": Vector3(-0.000000, 0.223590, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.01.L": {"rot": Quaternion(-0.062165, 0.709995, 0.169741, 0.680611), "pos": Vector3(0.002013, -0.001576, 0.011906), "scale": Vector3(0.999596, 0.999596, 0.999596)},
	"DEF-thumb.01.R": {"rot": Quaternion(-0.064800, -0.708499, -0.168939, 0.682121), "pos": Vector3(-0.000567, -0.000632, 0.014678), "scale": Vector3(0.997486, 0.997486, 0.997486)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.195131, 0.007719, -0.028504, 0.980332), "pos": Vector3(0.003525, 0.079318, 0.001725), "scale": Vector3(0.999763, 0.999763, 0.999763)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.192039, -0.007861, 0.030366, 0.980886), "pos": Vector3(0.005659, 0.081917, -0.000753), "scale": Vector3(0.999434, 0.999434, 0.999434)},
	"DEF-thumb.03.L": {"rot": Quaternion(0.057930, -0.018648, -0.019421, 0.997958), "pos": Vector3(0.001000, 0.029469, 0.000785), "scale": Vector3(0.999991, 0.999991, 0.999991)},
	"DEF-thumb.03.R": {"rot": Quaternion(0.058434, 0.019366, 0.018766, 0.997927), "pos": Vector3(0.001952, 0.029392, 0.000043), "scale": Vector3(0.999953, 0.999953, 0.999953)},
	"DEF-toe.L": {"rot": Quaternion(0.000183, 0.975970, -0.214733, 0.037047), "pos": Vector3(-0.015700, 0.098185, -0.003354), "scale": Vector3(0.951467, 0.951467, 0.951467)},
	"DEF-toe.R": {"rot": Quaternion(0.032248, 0.990380, -0.131471, -0.028681), "pos": Vector3(0.022362, 0.083217, 0.009409), "scale": Vector3(0.954654, 0.954654, 0.954654)},
	"DEF-tongue": {"rot": Quaternion(-0.495663, 0.739737, -0.128972, -0.436432), "pos": Vector3(-0.490915, 1.069354, 0.573686), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-tongue.001": {"rot": Quaternion(-0.185162, 0.000000, 0.000000, 0.982708), "pos": Vector3(0.000000, 0.019860, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-tongue.002": {"rot": Quaternion(-0.360017, -0.000000, 0.000000, 0.932946), "pos": Vector3(0.000000, 0.026375, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-upper_arm.L": {"rot": Quaternion(0.038519, -0.316810, 0.812321, -0.488142), "pos": Vector3(0.156205, 0.184802, -0.004794), "scale": Vector3(0.985029, 0.985029, 0.985029)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(0.000000, 0.233563, -0.000000, 0.972342), "pos": Vector3(-0.000214, 0.141561, -0.000199), "scale": Vector3(1.000001, 1.000001, 1.000001)},
	"DEF-upper_arm.R": {"rot": Quaternion(-0.331639, -0.395742, 0.461008, 0.721717), "pos": Vector3(-0.069232, 0.285792, -0.046369), "scale": Vector3(0.985029, 0.985029, 0.985029)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(0.000000, -0.212740, -0.000000, 0.977109), "pos": Vector3(-0.000162, 0.130404, 0.000073), "scale": Vector3(1.000001, 1.000001, 1.000001)},
	"breast.L.002": {"rot": Quaternion(0.141074, 0.035071, 0.122047, 0.981821), "pos": Vector3(0.000046, 0.050578, -0.000044), "scale": Vector3(0.999999, 0.999999, 0.999999)},
	"breast.L.004": {"rot": Quaternion(0.267582, 0.214543, 0.786316, 0.513885), "pos": Vector3(0.408214, 0.098677, -1.074788), "scale": Vector3(1.033883, 1.033883, 1.033883)},
	"breast.R.002": {"rot": Quaternion(0.141074, -0.035070, -0.122047, 0.981821), "pos": Vector3(0.000030, 0.050691, 0.000056), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.R.004": {"rot": Quaternion(0.141471, 0.319669, 0.447088, 0.823353), "pos": Vector3(0.238880, 0.261892, -1.097568), "scale": Vector3(1.033882, 1.033882, 1.033882)},
	"butt.l": {"rot": Quaternion(0.566655, 0.670496, 0.470199, 0.090828), "pos": Vector3(-0.002847, 0.854198, 0.272587), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"butt.r": {"rot": Quaternion(-0.216057, 0.406467, -0.535601, 0.707980), "pos": Vector3(0.197086, 0.892584, 0.091753), "scale": Vector3(1.033881, 1.033881, 1.033881)},
}

## Peca (penis_hibana.glb): postura base do esqueleto da peca
## (15 ossos, locais no espaco do esqueleto, medidos no hibana_amazon.blend, frame
## base 686). O no do modelo fica na identidade — a peca e posada
## como um personagem (captura a dobra da haste, que um transform
## rigido do no nao captura).
## DESVIO DELIBERADO (2026-12-10, Fidelidade V30, V-VAL-15): as posicoes locais de
## Bone/Bone.002/Bone.001 foram escaladas por k=0,616 para normalizar o comprimento
## da peca (244,2 mm) ao canonico da ride/ass/boner (150,4 mm, medido no HEAD
## 2f65863). Rotacoes e escalas dos ossos nao mudam: a dobra e o diametro da haste
## (~105 mm) ficam intactos; so o comprimento muda. A BASE_POSE dela nao foi tocada.
## DESVIO DELIBERADO 2 (2026-12-10, Fidelidade V30, V-VAL-15 visual): o fix acima
## escalou SO a cadeia Bone (controle) — a malha e pesada na cadeia DEF
## (ponta DEF-Bone.001 w=1,0; zero pesos Bone.* — parse de penis_hibana.glb),
## entao a peca visivel continuou com 244,2 mm (root->DEF-Bone.001, ciclo 3).
## Aqui as posicoes locais de DEF-Bone/DEF-Bone.002/DEF-Bone.001 sao escaladas
## pelo mesmo k=150,4/244,2=0,6159: root->DEF-Bone.001 passa a 150,4 mm, a
## ponta da malha recua ~94 mm (de dentro da cintura dela para logo acima da
## pelve) e a base da haste (DEF-Bone) cai sobre a pelve dele (~0,1 mm).
## Rotacoes e escalas intactas; Bone.* nao muda (a cadeia de controle ja
## estava em 150,4 mm). Verificado no palco pela cadeia DEF, nao pela Bone.
const PENIS_BASE_POSE := {
	"Bone": {"rot": Quaternion(-0.145091, 0.876801, 0.458367, 0.008307), "pos": Vector3(-0.013005, 0.036801, 0.006784), "scale": Vector3(1.320044, 1.125270, 1.248524)},
	"Bone.001": {"rot": Quaternion(0.123270, -0.029390, 0.062632, 0.989959), "pos": Vector3(0.003442, 0.085682, -0.003059), "scale": Vector3(1.148128, 1.312626, 1.148243)},
	"Bone.002": {"rot": Quaternion(0.174506, -0.045567, -0.031059, 0.983111), "pos": Vector3(0.004027, 0.080409, 0.004425), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-Bone": {"rot": Quaternion(-0.180930, 0.884108, 0.429655, 0.031858), "pos": Vector3(-0.013006, 0.036805, 0.006785), "scale": Vector3(1.344132, 1.090465, 1.266905)},
	"DEF-Bone.001": {"rot": Quaternion(0.150021, -0.022149, 0.105550, 0.982783), "pos": Vector3(-0.003778, 0.085100, -0.003435), "scale": Vector3(1.146719, 1.295868, 1.163343)},
	"DEF-Bone.002": {"rot": Quaternion(0.144279, -0.032862, -0.034518, 0.988389), "pos": Vector3(-0.001635, 0.083258, -0.000172), "scale": Vector3(0.983295, 1.041027, 0.982241)},
	"ORG-Bone": {"rot": Quaternion(-0.180930, 0.884108, 0.429655, 0.031858), "pos": Vector3(-0.021118, 0.059759, 0.011017), "scale": Vector3(1.344132, 1.090465, 1.266905)},
	"ORG-Bone.001": {"rot": Quaternion(0.150021, -0.022149, 0.105550, 0.982783), "pos": Vector3(-0.006135, 0.138174, -0.005577), "scale": Vector3(1.146719, 1.295868, 1.163343)},
	"ORG-Bone.002": {"rot": Quaternion(0.144279, -0.032862, -0.034518, 0.988389), "pos": Vector3(-0.002655, 0.135184, -0.000279), "scale": Vector3(0.983295, 1.041027, 0.982241)},
	"balls.bone": {"rot": Quaternion(0.998003, 0.000414, -0.001969, -0.063127), "pos": Vector3(0.000080, 0.007671, -0.065414), "scale": Vector3(1.000000, 1.000707, 1.000010)},
	"root": {"rot": Quaternion(-0.395596, 0.599164, 0.295174, 0.630380), "pos": Vector3(0.389878, 0.845655, 0.102842), "scale": Vector3(1.742631, 1.616788, 1.617105)},
	"tweak_Bone": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"tweak_Bone.001": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"tweak_Bone.002": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"tweak_Bone.003": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.138604, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
}


func penis_base_pose() -> Dictionary:
	return PENIS_BASE_POSE


## Deslocamento estatico do masculino (V-VAL-17): a posicao do masculino
## no palco estava ~76 mm em -X, ~112 mm em +Y e ~31 mm em -Z em relacao
## a Hibana, medida contra o .blend (ancora vaginal vs pen_base, 5 fases,
## f680-f699; media do erro: [+76, -32, +8] mm). A altura dela bate a
## verdade (<=12 mm), entao o erro e dele, nao dela — e estatico (o ciclo
## A/C3/H1 nao o move: H1 muda a ancora relativa em 2-10 mm). Sem ele, a
## mira fiel nao fecha nem no fundo (58 deg) nem no topo. O palco aplica
## este deslocamento aos nos do masculino e da peca (pose_stage).
func male_shift() -> Vector3:
	return Vector3(0.0764, -0.0318, 0.0082)


## Acompanhamento por fase da peca (V-VAL-17, iteracao 1; V-VAL-17b, iteracao
## 2): a peca alonga / encurta e mira por fase, seguindo o quique dela,
## SOBRE a geometria com o male_shift aplicado. Ajuste 1-harmonico ponderado
## (ph2/ph3/ph4 peso 3, ph1 peso 2, ph0 peso 1) das solucoes de mao offline
## contra a ancora vaginal (5 fases, estacoes FULL): s 0,55-1,64, mira ate
## 65 deg no fundo. ABSOLUTO (via _chan), como o amztrack: a PENIS_BASE_POSE
## nao e a mira neutra. O masculino nao se move por fase (pos zero); a subida
## de 49 mm da fonte fica para depois, se o residuo pedir.
## V-VAL-17b: 2o harmonico em TRACK_S e TRACK_RZ (ajuste conjunto 1o+2o,
## v17b_fit2h.json variante B) — o 1-harmonico nao consegue subir s em ph0
## sem quebrar ph1 nem fechar a mira em ph0 (residuo rot_z 0,146 rad):
## a correcao ace pede s ph0 0,533->0,593 e rot_z ph0 -0,826->-0,973, com
## ph4 pedindo rotacao (nao comprimento: s 1,303->1,274). Grade densa
## verificada: s em [0,553; 1,682], rot_z em [-0,979; -0,276] — sem
## extrapolacao nem batida no clamp [0,5; 1,7].
## V-VAL-17c: movimento do masculino por fase (male_track, abaixo) + re-ajuste
## do tracking sobre a nova geometria em 4 iteracoes ace (v17c_fit2h.py,
## v17c_fit2h_tilt.py e o modo hibrido). A 1a (alvo ancora + 10 mm) mostrou
## que o movimento sozinho NAO baixa o tilt — o tracking e malha aberta e
## a ponta acompanha a base (tilt ph0 26,2 deg em m1). A 2a muda o alvo:
## a ponta vai para o raio que sai da base a tau graus da vertical (tau =
## min(angulo ancora-base, 15 deg)), 10 mm alem da projecao axial da
## ancora. A fonte autoriza: no Blender a abertura fica 27-40 mm lateral
## ao eixo da peca e a peca aponta quase vertical (aim 3,0 deg em ph0) —
## a peca NAO aponta para a abertura. Mas no topo do quique o tilt de
## 15 deg e a folga(tangente) >= 0 sao incompativeis com s <= 1,7 (a
## tangente esta ~65 deg fora do eixo): o estado final e HIBRIDO — ph0
## no raio de 15 deg (slack 14 mm) e ph1-ph4 no alvo classico
## (ancora + 10 mm ao longo da tangente). A correcao pediu RX/RY tambem
## (residuo rot_x 0,091 rad em ph0 — 3x o do 17b, que os deixou fixos):
## os 4 canais passam a ter 1o+2o harmonicos (variante B).
## Grade densa verificada (estado final): s em [0,687; 1,606], rot_z em
## [-0,790; -0,253], rot_x em [-0,245; +0,014], rot_y em [-0,126; +0,016]
## — sem batida no clamp [0,5; 1,7], sem oscilacao entre fases.
const TRACK_S := {"c": 1.1167, "amp": 0.4592, "peak": 0.5563, "amp2": 0.0305, "peak2": 0.0426}
const TRACK_RX := {"c": -0.1133, "amp": 0.0703, "peak": 0.5323, "amp2": 0.0766, "peak2": 0.3981}
const TRACK_RY := {"c": -0.0515, "amp": 0.0443, "peak": 0.5377, "amp2": 0.0370, "peak2": 0.3895}
const TRACK_RZ := {"c": -0.4999, "amp": 0.2685, "peak": 0.5091, "amp2": 0.0220, "peak2": 0.2546}


func penis_track(t: float) -> Dictionary:
	var phase: float = cycle_phase(t)
	var s: float = clampf(TRACK_S["c"] + _chan(phase, TRACK_S["amp"], TRACK_S["peak"]) + _chan2(phase, TRACK_S["amp2"], TRACK_S["peak2"]), 0.5, 1.7)
	var rot := Vector3(
		TRACK_RX["c"] + _chan(phase, TRACK_RX["amp"], TRACK_RX["peak"]),
		TRACK_RY["c"] + _chan(phase, TRACK_RY["amp"], TRACK_RY["peak"]),
		TRACK_RZ["c"] + _chan(phase, TRACK_RZ["amp"], TRACK_RZ["peak"]) + _chan2(phase, TRACK_RZ["amp2"], TRACK_RZ["peak2"])
	)
	return {"scale": s, "rot": rot, "pos": Vector3.ZERO}


## Movimento do masculino por fase (V-VAL-17c): a fonte (pen_base = pelve
## dele, 0,0 mm da base da peca no game) sobe 48,9 mm no ciclo no Blender
## (f680-f699, medido aqui — o "~49 mm" do V-VAL-17 confere; male_spine
## 45,7 mm). Ajuste 1o+2o harmonicos por eixo, mesma forma de _chan/_chan2,
## zerado na media das 5 fases-sonda: a media estatica continua sendo o
## male_shift do V-VAL-17. Y e 1o harmonico quase puro (amp 24,1 mm, pico
## em 0,60; residuo max 0,4 mm no ajuste de 20 quadros); X/Z sao desvios
## de 4-6 mm (residuo max 5,0/2,0 mm). O palco aplica como translacao de
## no em quadro mundo, junto com o male_shift, ao masculino E a peca —
## a peca continua presa a pelve dele. Efeito esperado: a base desce
## 24 mm em ph0 (e sobe 19 mm em ph3), entao o vetor base->ancora fica
## mais vertical no fundo e o tilt ph0 cai; o preco e alcance (s sobe
## em ph0, desce em ph2/ph3) — o tracking foi re-ajustado sobre a nova
## geometria em 4 iteracoes ace (v17c_fit2h.py, depois v17c_fit2h_tilt.py
## com alvo de tilt e o modo hibrido; os 4 canais com 1o+2o harmonicos,
## variante B). Medido: o movimento sozinho NAO baixa o tilt (m1: ph0
## continua 26,2 deg — o tracking e malha aberta, a ponta acompanha a
## base); o que baixa o tilt e o re-ajuste com o alvo de tilt sobre a
## nova geometria (m7: ph0 15,4 deg).
const TRACK_MALE_X := {"c": 0.000316, "amp": 0.004428, "peak": 0.100000, "amp2": 0.003091, "peak2": 0.200000}
const TRACK_MALE_Y := {"c": -0.004637, "amp": 0.024080, "peak": 0.600000, "amp2": 0.000160, "peak2": 0.700001}
const TRACK_MALE_Z := {"c": -0.000818, "amp": 0.005472, "peak": 0.600000, "amp2": 0.001383, "peak2": 0.700000}


func male_track(t: float) -> Vector3:
	var phase: float = cycle_phase(t)
	return Vector3(
		TRACK_MALE_X["c"] + _chan(phase, TRACK_MALE_X["amp"], TRACK_MALE_X["peak"]) + _chan2(phase, TRACK_MALE_X["amp2"], TRACK_MALE_X["peak2"]),
		TRACK_MALE_Y["c"] + _chan(phase, TRACK_MALE_Y["amp"], TRACK_MALE_Y["peak"]) + _chan2(phase, TRACK_MALE_Y["amp2"], TRACK_MALE_Y["peak2"]),
		TRACK_MALE_Z["c"] + _chan(phase, TRACK_MALE_Z["amp"], TRACK_MALE_Z["peak"]) + _chan2(phase, TRACK_MALE_Z["amp2"], TRACK_MALE_Z["peak2"])
	)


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
		"bones": bone_names(),
	}
