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
	"DEF-ass.L": {"rot": Quaternion(0.629614, -0.021809, 0.03004, 0.776021), "pos": Vector3(-0.000148, 0.002435, 0.001213), "scale": Vector3(1, 1, 1)},
	"DEF-ass.R": {"rot": Quaternion(0.629613, 0.021809, -0.03004, 0.776021), "pos": Vector3(0.000148, 0.002435, 0.001213), "scale": Vector3(1, 1, 1)},
	"DEF-breast.L": {"rot": Quaternion(-0.173567, 0.00169, 0.005289, 0.984806), "pos": Vector3(0, 0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-breast.R": {"rot": Quaternion(-0.173567, -0.00169, -0.005289, 0.984806), "pos": Vector3(0, -0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-brow.B.L": {"rot": Quaternion(-0.000754, 0.595288, 0.46907, 0.652384), "pos": Vector3(0.123332, 0.082085, 0.198783), "scale": Vector3(1, 1, 1)},
	"DEF-brow.B.L.001": {"rot": Quaternion(-0.229537, 0.003129, 0.013927, 0.973195), "pos": Vector3(0, 0.034678, -0), "scale": Vector3(1, 1, 1)},
	"DEF-brow.B.L.002": {"rot": Quaternion(-0.258753, 0.007961, 0.051266, 0.964549), "pos": Vector3(0, 0.035312, 0), "scale": Vector3(1, 1, 1)},
	"DEF-brow.B.L.003": {"rot": Quaternion(-0.197357, 0.004239, 0.070547, 0.977781), "pos": Vector3(-0, 0.02023, -0), "scale": Vector3(1, 1, 1)},
	"DEF-brow.B.L.004": {"rot": Quaternion(-0.432485, 0.169177, 0.885385, -0.020711), "pos": Vector3(0.032513, 0.091143, 0.235225), "scale": Vector3(1, 1, 1)},
	"DEF-brow.B.R": {"rot": Quaternion(-0.000755, -0.595288, -0.469069, 0.652384), "pos": Vector3(-0.123332, 0.082085, 0.198783), "scale": Vector3(1, 1, 1)},
	"DEF-brow.B.R.001": {"rot": Quaternion(-0.229538, -0.00313, -0.01393, 0.973195), "pos": Vector3(0, 0.034678, 0), "scale": Vector3(1, 1, 1)},
	"DEF-brow.B.R.002": {"rot": Quaternion(-0.258758, -0.007962, -0.05127, 0.964548), "pos": Vector3(-0, 0.035312, 0), "scale": Vector3(1, 1, 1)},
	"DEF-brow.B.R.003": {"rot": Quaternion(-0.197347, -0.004237, -0.070538, 0.977783), "pos": Vector3(0, 0.02023, 0), "scale": Vector3(1, 1, 1)},
	"DEF-brow.B.R.004": {"rot": Quaternion(0.432485, 0.169178, 0.885385, 0.020711), "pos": Vector3(-0.032513, 0.091143, 0.235225), "scale": Vector3(1, 1, 1)},
	"DEF-brow.T.L": {"rot": Quaternion(-0.110939, -0.391134, 0.008584, 0.913582), "pos": Vector3(0.126827, 0.044307, 0.188572), "scale": Vector3(1, 1, 1)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.601643, -0.299946, 0.209319, 0.710101), "pos": Vector3(0.13175, 0.11183, 0.174072), "scale": Vector3(1, 1, 1)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.220136, -0.00271, 0.256121, 0.941241), "pos": Vector3(-0, 0.087774, 0), "scale": Vector3(1, 1, 1)},
	"DEF-brow.T.L.003": {"rot": Quaternion(0.781719, -0.182366, 0.567706, 0.182669), "pos": Vector3(0.030207, 0.117657, 0.250922), "scale": Vector3(1, 1, 1)},
	"DEF-brow.T.R": {"rot": Quaternion(-0.110939, 0.391134, -0.008584, 0.913582), "pos": Vector3(-0.126827, 0.044307, 0.188572), "scale": Vector3(1, 1, 1)},
	"DEF-brow.T.R.001": {"rot": Quaternion(0.601644, 0.299945, -0.209318, 0.710101), "pos": Vector3(-0.13175, 0.11183, 0.174071), "scale": Vector3(1, 1, 1)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.220135, 0.00271, -0.256121, 0.941241), "pos": Vector3(0, 0.087774, -0), "scale": Vector3(1, 1, 1)},
	"DEF-brow.T.R.003": {"rot": Quaternion(0.781719, 0.182366, -0.567706, 0.182669), "pos": Vector3(-0.030208, 0.117657, 0.250922), "scale": Vector3(1, 1, 1)},
	"DEF-cheek.B.L": {"rot": Quaternion(-0.607916, -0.316804, -0.323096, 0.652443), "pos": Vector3(0.033815, -0.039048, 0.264436), "scale": Vector3(1, 1, 1)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.652891, 0.000207, 0.079145, 0.753305), "pos": Vector3(-0, 0.113509, 0), "scale": Vector3(1, 1, 1)},
	"DEF-cheek.B.R": {"rot": Quaternion(-0.607916, 0.316803, 0.323096, 0.652443), "pos": Vector3(-0.033815, -0.039048, 0.264436), "scale": Vector3(1, 1, 1)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.652892, -0.000207, -0.079145, 0.753305), "pos": Vector3(0, 0.113509, 0), "scale": Vector3(1, 1, 1)},
	"DEF-cheek.T.L": {"rot": Quaternion(0.795622, -0.388091, -0.393213, 0.248506), "pos": Vector3(0.126827, 0.044307, 0.188572), "scale": Vector3(1, 1, 1)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.367915, 0.008668, 0.499027, 0.784561), "pos": Vector3(-0, 0.074057, 0), "scale": Vector3(1, 1, 1)},
	"DEF-cheek.T.R": {"rot": Quaternion(0.795622, 0.38809, 0.393214, 0.248505), "pos": Vector3(-0.126827, 0.044307, 0.188572), "scale": Vector3(1, 1, 1)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.367915, -0.008667, -0.499028, 0.78456), "pos": Vector3(0, 0.074057, 0), "scale": Vector3(1, 1, 1)},
	"DEF-chin": {"rot": Quaternion(-0.680287, 0, 0, 0.732946), "pos": Vector3(-0, 0.178153, -0), "scale": Vector3(1, 1, 1)},
	"DEF-chin.001": {"rot": Quaternion(-0.53158, 0, 0, 0.847008), "pos": Vector3(0, 0.022959, 0), "scale": Vector3(1, 1, 1)},
	"DEF-chin.L": {"rot": Quaternion(-0.487965, 0.002501, 0.271545, 0.829547), "pos": Vector3(-0, 0.088358, -0), "scale": Vector3(1, 1, 1)},
	"DEF-chin.R": {"rot": Quaternion(-0.487964, -0.002501, -0.271545, 0.829547), "pos": Vector3(-0, 0.088358, 0), "scale": Vector3(1, 1, 1)},
	"DEF-ear.L": {"rot": Quaternion(0, 0, -0, 1), "pos": Vector3(0, -0, -0), "scale": Vector3(1, 1, 1)},
	"DEF-ear.L.001": {"rot": Quaternion(-0.404866, -0.002722, -0.173841, 0.897694), "pos": Vector3(0, 0.04557, -0), "scale": Vector3(1, 1, 1)},
	"DEF-ear.L.002": {"rot": Quaternion(0.873736, 0.008434, 0.371872, -0.313409), "pos": Vector3(0.0095, 0.064059, -0.021941), "scale": Vector3(1, 1, 1)},
	"DEF-ear.L.003": {"rot": Quaternion(-0.535835, 0.003537, -0.193024, 0.821955), "pos": Vector3(0, 0.041813, -0), "scale": Vector3(1, 1, 1)},
	"DEF-ear.L.004": {"rot": Quaternion(0.660273, 0.002945, 0.261801, 0.703911), "pos": Vector3(0.010693, 0.000264, -0.027301), "scale": Vector3(1, 1, 1)},
	"DEF-ear.R": {"rot": Quaternion(-0, 0, 0, 1), "pos": Vector3(-0, 0, -0), "scale": Vector3(1, 1, 1)},
	"DEF-ear.R.001": {"rot": Quaternion(-0.404866, 0.002722, 0.173841, 0.897694), "pos": Vector3(-0, 0.04557, 0), "scale": Vector3(1, 1, 1)},
	"DEF-ear.R.002": {"rot": Quaternion(0.873736, -0.008434, -0.371872, -0.313409), "pos": Vector3(-0.0095, 0.064059, -0.021941), "scale": Vector3(1, 1, 1)},
	"DEF-ear.R.003": {"rot": Quaternion(-0.535836, -0.003538, 0.193024, 0.821954), "pos": Vector3(-0, 0.041813, -0), "scale": Vector3(1, 1, 1)},
	"DEF-ear.R.004": {"rot": Quaternion(0.660273, -0.002946, -0.261801, 0.703911), "pos": Vector3(-0.010693, 0.000264, -0.027301), "scale": Vector3(1, 1, 1)},
	"DEF-eye.L": {"rot": Quaternion(0, 0, 0, 1), "pos": Vector3(0, -0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-eye.R": {"rot": Quaternion(0, 0, -0, 1), "pos": Vector3(-0, -0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-eye_iris.L": {"rot": Quaternion(0, 0, 0, 1), "pos": Vector3(0, 0.035797, 0), "scale": Vector3(1, 1, 1)},
	"DEF-eye_iris.R": {"rot": Quaternion(0, 0, -0, 1), "pos": Vector3(0, 0.035797, -0), "scale": Vector3(1, 1, 1)},
	"DEF-eye_master.L": {"rot": Quaternion(-1e-06, -0, -0, 1), "pos": Vector3(-0, -0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-eye_master.R": {"rot": Quaternion(-1e-06, 0, 0, 1), "pos": Vector3(0, 0, -0), "scale": Vector3(1, 1, 1)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.128512, -0.011999, -0.044916, 0.990618), "pos": Vector3(-0.000688, 0.070384, 0.000216), "scale": Vector3(1, 1, 1)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.128513, 0.012, 0.044915, 0.990618), "pos": Vector3(0.000689, 0.070385, 0.000215), "scale": Vector3(1, 1, 1)},
	"DEF-f_index.02.L": {"rot": Quaternion(-0.129235, 0.00459, -0.014416, 0.991499), "pos": Vector3(-0, 0.050267, 0), "scale": Vector3(1, 1, 1)},
	"DEF-f_index.02.R": {"rot": Quaternion(-0.129238, -0.00459, 0.014418, 0.991498), "pos": Vector3(0, 0.050617, 0), "scale": Vector3(1, 1, 1)},
	"DEF-f_index.03.L": {"rot": Quaternion(-0.007838, 0.007365, 0.008967, 0.999902), "pos": Vector3(0, 0.02778, -0), "scale": Vector3(1, 1, 1)},
	"DEF-f_index.03.R": {"rot": Quaternion(-0.007835, -0.007365, -0.008969, 0.999902), "pos": Vector3(0, 0.027974, 0), "scale": Vector3(1, 1, 1)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.0637, -0.070811, 0.057247, 0.993806), "pos": Vector3(0.000114, 0.07118, -0.000438), "scale": Vector3(1, 1, 1)},
	"DEF-f_middle.01.R": {"rot": Quaternion(0.063701, 0.070811, -0.057248, 0.993806), "pos": Vector3(-0.000114, 0.07118, -0.000438), "scale": Vector3(1, 1, 1)},
	"DEF-f_middle.02.L": {"rot": Quaternion(-0.112142, 0.031156, -0.021043, 0.992981), "pos": Vector3(-0, 0.059844, 0), "scale": Vector3(1, 1, 1)},
	"DEF-f_middle.02.R": {"rot": Quaternion(-0.112146, -0.031156, 0.021046, 0.99298), "pos": Vector3(-0, 0.06026, -0), "scale": Vector3(1, 1, 1)},
	"DEF-f_middle.03.L": {"rot": Quaternion(-0.017635, -0.027135, 0.003595, 0.99947), "pos": Vector3(0, 0.025074, -0), "scale": Vector3(1, 1, 1)},
	"DEF-f_middle.03.R": {"rot": Quaternion(-0.017632, 0.027135, -0.003598, 0.99947), "pos": Vector3(0, 0.025249, -0), "scale": Vector3(1, 1, 1)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(0.032005, -0.063841, 0.147957, 0.986412), "pos": Vector3(0.00075, 0.072487, 3.6e-05), "scale": Vector3(1, 1, 1)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(0.032006, 0.06384, -0.147958, 0.986412), "pos": Vector3(-0.00075, 0.072488, 3.6e-05), "scale": Vector3(1, 1, 1)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(-0.121125, -0.039979, 0.042275, 0.990931), "pos": Vector3(0, 0.044292, 0), "scale": Vector3(1, 1, 1)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(-0.121128, 0.039979, -0.042273, 0.99093), "pos": Vector3(0, 0.0446, 0), "scale": Vector3(1, 1, 1)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(-0.026349, -0.034491, 0.013983, 0.99896), "pos": Vector3(0, 0.019644, -0), "scale": Vector3(1, 1, 1)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(-0.026353, 0.034491, -0.013981, 0.99896), "pos": Vector3(0, 0.019781, 0), "scale": Vector3(1, 1, 1)},
	"DEF-f_ring.01.L": {"rot": Quaternion(0.04102, -0.00755, 0.118805, 0.992041), "pos": Vector3(0.000651, 0.072233, -0.000214), "scale": Vector3(1, 1, 1)},
	"DEF-f_ring.01.R": {"rot": Quaternion(0.04102, 0.00755, -0.118805, 0.992041), "pos": Vector3(-0.000651, 0.072233, -0.000214), "scale": Vector3(1, 1, 1)},
	"DEF-f_ring.02.L": {"rot": Quaternion(-0.121372, -0.001798, 0.006543, 0.992584), "pos": Vector3(0, 0.060174, 0), "scale": Vector3(1, 1, 1)},
	"DEF-f_ring.02.R": {"rot": Quaternion(-0.121367, 0.001798, -0.006546, 0.992584), "pos": Vector3(0, 0.060593, 0), "scale": Vector3(1, 1, 1)},
	"DEF-f_ring.03.L": {"rot": Quaternion(-0.016408, -0.06404, 0.003849, 0.997805), "pos": Vector3(0, 0.023728, -0), "scale": Vector3(1, 1, 1)},
	"DEF-f_ring.03.R": {"rot": Quaternion(-0.016414, 0.064039, -0.003846, 0.997805), "pos": Vector3(-0, 0.023893, 0), "scale": Vector3(1, 1, 1)},
	"DEF-foot.L": {"rot": Quaternion(-0.795741, -0.035754, -0.035359, 0.603545), "pos": Vector3(0, 0.238056, 0), "scale": Vector3(1, 1, 1)},
	"DEF-foot.R": {"rot": Quaternion(-0.79573, 0.035954, 0.035639, 0.603532), "pos": Vector3(0, 0.238056, -0), "scale": Vector3(1, 1, 1)},
	"DEF-forearm.L": {"rot": Quaternion(0.7404014, 0.0212435, -0.1110119, 0.662594), "pos": Vector3(5.551115e-17, 0.115659, 0), "scale": Vector3(1, 1, 1)},
	"DEF-forearm.L.001": {"rot": Quaternion(0, -0.569007, -0, 0.822332), "pos": Vector3(0, 0.091738, -0), "scale": Vector3(1, 1, 1)},
	"DEF-forearm.R": {"rot": Quaternion(0.7406684, -0.02113004, 0.1107015, 0.6623512), "pos": Vector3(-5.551115e-17, 0.115697, 6.245005e-17), "scale": Vector3(1, 1, 1)},
	"DEF-forearm.R.001": {"rot": Quaternion(1e-06, 0.569014, -1e-06, 0.822328), "pos": Vector3(0, 0.091775, 0), "scale": Vector3(1, 1, 1)},
	"DEF-forehead.L": {"rot": Quaternion(0.699639, 0.032985, 0.704689, 0.11327), "pos": Vector3(0.035284, 0.161142, 0.241753), "scale": Vector3(1, 1, 1)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.757093, 0.026489, 0.620612, 0.202361), "pos": Vector3(0.081553, 0.16127, 0.225871), "scale": Vector3(1, 1, 1)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.933769, -0.026253, 0.34748, 0.08151), "pos": Vector3(0.135652, 0.148214, 0.169124), "scale": Vector3(1, 1, 1)},
	"DEF-forehead.R": {"rot": Quaternion(-0.699643, 0.032986, 0.704685, -0.113269), "pos": Vector3(-0.035284, 0.161142, 0.241753), "scale": Vector3(1, 1, 1)},
	"DEF-forehead.R.001": {"rot": Quaternion(0.757093, -0.026488, -0.620611, 0.20236), "pos": Vector3(-0.081553, 0.16127, 0.225871), "scale": Vector3(1, 1, 1)},
	"DEF-forehead.R.002": {"rot": Quaternion(0.933769, 0.026253, -0.34748, 0.08151), "pos": Vector3(-0.135652, 0.148214, 0.169124), "scale": Vector3(1, 1, 1)},
	"DEF-hand.L": {"rot": Quaternion(0.015318, -0.568992, -0.059525, 0.820043), "pos": Vector3(-0, 0.091738, 0), "scale": Vector3(1, 1, 1)},
	"DEF-hand.R": {"rot": Quaternion(0.015128, 0.568999, 0.059465, 0.820046), "pos": Vector3(0, 0.091775, 0), "scale": Vector3(1, 1, 1)},
	"DEF-jaw": {"rot": Quaternion(-0.410708, 1e-06, -1e-06, 0.911767), "pos": Vector3(-0, 0.135588, 0.048109), "scale": Vector3(1, 1, 1)},
	"DEF-jaw.L": {"rot": Quaternion(0.290804, -0.046983, 0.162035, 0.941791), "pos": Vector3(0.135877, -0, -0), "scale": Vector3(1, 1, 1)},
	"DEF-jaw.L.001": {"rot": Quaternion(-0.300644, 0.000699, 0.160882, 0.940069), "pos": Vector3(-0, 0.068086, 0), "scale": Vector3(1, 1, 1)},
	"DEF-jaw.R": {"rot": Quaternion(0.290804, 0.046983, -0.162035, 0.941791), "pos": Vector3(-0.135877, -0, -0), "scale": Vector3(1, 1, 1)},
	"DEF-jaw.R.001": {"rot": Quaternion(-0.300644, -0.000699, -0.160882, 0.940069), "pos": Vector3(0, 0.068087, 0), "scale": Vector3(1, 1, 1)},
	"DEF-jaw_master": {"rot": Quaternion(0, 0, -0, 1), "pos": Vector3(-0, -0, -0), "scale": Vector3(1, 1, 1)},
	"DEF-lid.B.L": {"rot": Quaternion(0.233044, -0.550951, 0.640075, 0.482128), "pos": Vector3(0.018759, 0.040344, -0.007084), "scale": Vector3(1, 1, 1)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.106858, -0.017446, -0.129253, 0.985683), "pos": Vector3(-0, 0.00984, 0), "scale": Vector3(1, 1, 1)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.24434, -0.025415, -0.152416, 0.957299), "pos": Vector3(-0, 0.012902, -0), "scale": Vector3(1, 1, 1)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.02224, -0.014026, -0.329861, 0.943663), "pos": Vector3(0, 0.014823, -0), "scale": Vector3(1, 1, 1)},
	"DEF-lid.B.R": {"rot": Quaternion(-0.23306, -0.550944, 0.64006, -0.482148), "pos": Vector3(-0.018759, 0.040344, -0.007084), "scale": Vector3(1, 1, 1)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.106856, 0.017453, 0.129183, 0.985692), "pos": Vector3(-0, 0.009839, 0), "scale": Vector3(1, 1, 1)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.244343, 0.025405, 0.152458, 0.957292), "pos": Vector3(-0, 0.012903, 0), "scale": Vector3(1, 1, 1)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.022247, 0.014029, 0.32986, 0.943663), "pos": Vector3(0, 0.014823, 0), "scale": Vector3(1, 1, 1)},
	"DEF-lid.T.L": {"rot": Quaternion(0.582974, 0.399804, 0.011827, 0.707219), "pos": Vector3(-0.022739, 0.03301, -0.000681), "scale": Vector3(1, 1, 1)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.143594, 0.034849, -0.359327, 0.921439), "pos": Vector3(0, 0.011555, -0), "scale": Vector3(1, 1, 1)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.17014, 0.033711, -0.199099, 0.964508), "pos": Vector3(0, 0.016797, 0), "scale": Vector3(1, 1, 1)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.245828, 0.000161, -0.316576, 0.916159), "pos": Vector3(-0, 0.011413, -0), "scale": Vector3(1, 1, 1)},
	"DEF-lid.T.R": {"rot": Quaternion(0.582967, -0.39981, -0.011821, 0.707221), "pos": Vector3(0.022739, 0.03301, -0.00068), "scale": Vector3(1, 1, 1)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.143595, -0.034845, 0.359302, 0.921449), "pos": Vector3(0, 0.011555, 0), "scale": Vector3(1, 1, 1)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.170138, -0.033717, 0.199133, 0.964501), "pos": Vector3(0, 0.016797, 0), "scale": Vector3(1, 1, 1)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.245828, -0.000156, 0.316556, 0.916166), "pos": Vector3(0, 0.011414, 0), "scale": Vector3(1, 1, 1)},
	"DEF-lip.B.L": {"rot": Quaternion(0.753345, 0.533308, -0.287678, 0.255528), "pos": Vector3(-0, 0.153811, -0.063976), "scale": Vector3(1, 1, 1)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.085829, 0.029629, 0.159585, 0.983), "pos": Vector3(0, 0.018578, 0), "scale": Vector3(1, 1, 1)},
	"DEF-lip.B.R": {"rot": Quaternion(0.753345, -0.533309, 0.287678, 0.255528), "pos": Vector3(-0, 0.153811, -0.063976), "scale": Vector3(1, 1, 1)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.085828, -0.029629, -0.159587, 0.982999), "pos": Vector3(0, 0.018578, 0), "scale": Vector3(1, 1, 1)},
	"DEF-lip.T.L": {"rot": Quaternion(0.707251, 0.506507, -0.232482, 0.434971), "pos": Vector3(-0, 0.143755, -0.081264), "scale": Vector3(1, 1, 1)},
	"DEF-lip.T.L.001": {"rot": Quaternion(0.000429, -0.081716, 0.194737, 0.977446), "pos": Vector3(0, 0.019885, 0), "scale": Vector3(1, 1, 1)},
	"DEF-lip.T.R": {"rot": Quaternion(0.70725, -0.506507, 0.232482, 0.434971), "pos": Vector3(-0, 0.143755, -0.081264), "scale": Vector3(1, 1, 1)},
	"DEF-lip.T.R.001": {"rot": Quaternion(0.000429, 0.081716, -0.194739, 0.977445), "pos": Vector3(-0, 0.019885, 0), "scale": Vector3(1, 1, 1)},
	"DEF-nose": {"rot": Quaternion(0.959732, -0, 0, 0.280917), "pos": Vector3(-0, 0.064497, 0.255738), "scale": Vector3(1, 1, 1)},
	"DEF-nose.001": {"rot": Quaternion(-0.143642, -0, 0, 0.98963), "pos": Vector3(0, 0.02835, -0), "scale": Vector3(1, 1, 1)},
	"DEF-nose.002": {"rot": Quaternion(-0, -0.494701, 0.869063, -0), "pos": Vector3(0, 0.034063, 0.018345), "scale": Vector3(1, 1, 1)},
	"DEF-nose.003": {"rot": Quaternion(0.257607, -0, -0, 0.96625), "pos": Vector3(-0, 0.019785, 0), "scale": Vector3(1, 1, 1)},
	"DEF-nose.004": {"rot": Quaternion(0.987849, -0, 0, 0.155419), "pos": Vector3(-0, -0.01247, 0.280762), "scale": Vector3(1, 1, 1)},
	"DEF-nose.L": {"rot": Quaternion(-4.8e-05, -0.177226, 0.008006, 0.984138), "pos": Vector3(0, 0.057657, 0), "scale": Vector3(1, 1, 1)},
	"DEF-nose.L.001": {"rot": Quaternion(0.20433, -0.095089, -0.277872, 0.933807), "pos": Vector3(-0.021421, 6.1e-05, -0.001039), "scale": Vector3(1, 1, 1)},
	"DEF-nose.R": {"rot": Quaternion(-4.8e-05, 0.177226, -0.008006, 0.984138), "pos": Vector3(-0, 0.057657, 0), "scale": Vector3(1, 1, 1)},
	"DEF-nose.R.001": {"rot": Quaternion(0.20433, 0.095089, 0.277872, 0.933807), "pos": Vector3(0.021421, 6.1e-05, -0.001039), "scale": Vector3(1, 1, 1)},
	"DEF-palm.01.L": {"rot": Quaternion(-0, 0, 0, 1), "pos": Vector3(0, -0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-palm.01.R": {"rot": Quaternion(-0, 0, -0, 1), "pos": Vector3(0, 0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-palm.02.L": {"rot": Quaternion(-0, 0, 0, 1), "pos": Vector3(-0, 0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-palm.02.R": {"rot": Quaternion(0, -0, 0, 1), "pos": Vector3(0, 0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-palm.03.L": {"rot": Quaternion(-0, 0, 0, 1), "pos": Vector3(0, 0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-palm.03.R": {"rot": Quaternion(-0, 0, -0, 1), "pos": Vector3(-0, -0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-palm.04.L": {"rot": Quaternion(1e-06, -0, -0, 1), "pos": Vector3(-0, 0, -0), "scale": Vector3(1, 1, 1)},
	"DEF-palm.04.R": {"rot": Quaternion(-0, -0, 0, 1), "pos": Vector3(0, -0, -0), "scale": Vector3(1, 1, 1)},
	"DEF-pelvis.L": {"rot": Quaternion(0, 0, 0, 1), "pos": Vector3(0, 0, -0), "scale": Vector3(1, 1, 1)},
	"DEF-pelvis.R": {"rot": Quaternion(-0, 0, -0, 1), "pos": Vector3(-0, 0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-shin.L": {"rot": Quaternion(0.721383, 0.118074, 0.032431, 0.681626), "pos": Vector3(0, 0.230021, 0), "scale": Vector3(1, 1, 1)},
	"DEF-shin.L.001": {"rot": Quaternion(0, -0.000928, 0, 1), "pos": Vector3(-0, 0.238056, 0), "scale": Vector3(1, 1, 1)},
	"DEF-shin.R": {"rot": Quaternion(0.721371, -0.11815, -0.032683, 0.681613), "pos": Vector3(0, 0.230021, -0), "scale": Vector3(1, 1, 1)},
	"DEF-shin.R.001": {"rot": Quaternion(-0, 0.000804, -0, 1), "pos": Vector3(0, 0.238056, 0), "scale": Vector3(1, 1, 1)},
	"DEF-shoulder.L": {"rot": Quaternion(0, 0, 0, 1), "pos": Vector3(0, 0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-shoulder.R": {"rot": Quaternion(0, -0, 0, 1), "pos": Vector3(0, 0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-spine": {"rot": Quaternion(0.963439, 0, 0, 0.267927), "pos": Vector3(0, 0.055563, 0.458798), "scale": Vector3(1, 1, 1)},
	"DEF-spine.001": {"rot": Quaternion(-0.160162, -1.1e-05, -9.5e-05, 0.987091), "pos": Vector3(0, 0.14837, 0), "scale": Vector3(1, 1, 1)},
	"DEF-spine.002": {"rot": Quaternion(-0.159818, -8e-05, -0.000271, 0.987146), "pos": Vector3(0, 0.140022, 0), "scale": Vector3(1, 1, 1)},
	"DEF-spine.003": {"rot": Quaternion(0.033102, 2.5e-05, 8.5e-05, 0.999452), "pos": Vector3(-3e-06, 0.118916, -0.051205), "scale": Vector3(1, 1, 1)},
	"DEF-spine.004": {"rot": Quaternion(0.238218, -3.8e-05, 0.000709, 0.971211), "pos": Vector3(0, 0.106381, 0), "scale": Vector3(1, 1, 1)},
	"DEF-spine.005": {"rot": Quaternion(-0.338342, 0.000148, -0.00042, 0.941023), "pos": Vector3(0, 0.067645, -0), "scale": Vector3(1, 1, 1)},
	"DEF-spine.006": {"rot": Quaternion(-0.012174, 0, 0, 0.999926), "pos": Vector3(-0, 0.0675, 0), "scale": Vector3(1, 1, 1)},
	"DEF-teeth.B": {"rot": Quaternion(0, -0, 0, 1), "pos": Vector3(0, 0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-teeth.T": {"rot": Quaternion(-0, 0, -0, 1), "pos": Vector3(0, 0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-temple.L": {"rot": Quaternion(0.995124, -0.092335, 0.016753, 0.030351), "pos": Vector3(0.1495, 0.089598, 0.123419), "scale": Vector3(1, 1, 1)},
	"DEF-temple.R": {"rot": Quaternion(0.995124, 0.092335, -0.016753, 0.030351), "pos": Vector3(-0.1495, 0.089598, 0.123419), "scale": Vector3(1, 1, 1)},
	"DEF-thigh.L": {"rot": Quaternion(0.795322, 0.079607, -0.034451, 0.599949), "pos": Vector3(0.096384, 0.067777, 0.01991), "scale": Vector3(1, 1, 1)},
	"DEF-thigh.L.001": {"rot": Quaternion(0, 8.5e-05, 0, 1), "pos": Vector3(-0, 0.230021, -0), "scale": Vector3(1, 1, 1)},
	"DEF-thigh.R": {"rot": Quaternion(0.795321, -0.079615, 0.034458, 0.599949), "pos": Vector3(-0.096384, 0.067777, 0.01991), "scale": Vector3(1, 1, 1)},
	"DEF-thigh.R.001": {"rot": Quaternion(0, -0.000195, 0, 1), "pos": Vector3(0, 0.230021, -0), "scale": Vector3(1, 1, 1)},
	"DEF-thumb.01.L": {"rot": Quaternion(-0.064849, 0.70803, 0.171975, 0.681845), "pos": Vector3(0.000174, -0.002335, 0.01387), "scale": Vector3(1, 1, 1)},
	"DEF-thumb.01.R": {"rot": Quaternion(-0.064849, -0.70803, -0.171976, 0.681845), "pos": Vector3(-0.000174, -0.002334, 0.01387), "scale": Vector3(1, 1, 1)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.041549, 0.012233, -0.02741, 0.998685), "pos": Vector3(-0, 0.084562, -0), "scale": Vector3(1, 1, 1)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.041548, -0.012233, 0.027409, 0.998686), "pos": Vector3(0, 0.085151, -0), "scale": Vector3(1, 1, 1)},
	"DEF-thumb.03.L": {"rot": Quaternion(-0.09844, -0.015687, -0.022151, 0.994773), "pos": Vector3(-0, 0.030633, -0), "scale": Vector3(1, 1, 1)},
	"DEF-thumb.03.R": {"rot": Quaternion(-0.098437, 0.015687, 0.022153, 0.994773), "pos": Vector3(0, 0.030846, 0), "scale": Vector3(1, 1, 1)},
	"DEF-toe.L": {"rot": Quaternion(-1.4e-05, 0.982282, -0.187408, 5.3e-05), "pos": Vector3(-0, 0.126797, 0), "scale": Vector3(1, 1, 1)},
	"DEF-toe.R": {"rot": Quaternion(-6e-06, 0.982283, -0.187406, 5.2e-05), "pos": Vector3(0, 0.126797, 0), "scale": Vector3(1, 1, 1)},
	"DEF-tongue": {"rot": Quaternion(0.928352, 0, -0, 0.371702), "pos": Vector3(-0, 0.134071, -0.046123), "scale": Vector3(1, 1, 1)},
	"DEF-tongue.001": {"rot": Quaternion(-0.179217, -0, -0, 0.98381), "pos": Vector3(-0, 0.025104, 0), "scale": Vector3(1, 1, 1)},
	"DEF-tongue.002": {"rot": Quaternion(-0.355449, 0, -0, 0.934696), "pos": Vector3(0, 0.033328, 0), "scale": Vector3(1, 1, 1)},
	"DEF-upper_arm.L": {"rot": Quaternion(-0.2393463, 0.444567, -0.5688439, 0.6492227), "pos": Vector3(-0.000862, 0.115608, -0.031376), "scale": Vector3(1, 1, 1)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(0, 0.001342, 1e-06, 0.999999), "pos": Vector3(-0, 0.11566, -0), "scale": Vector3(1, 1, 1)},
	"DEF-upper_arm.R": {"rot": Quaternion(-0.2393533, -0.4448243, 0.5685442, 0.6493064), "pos": Vector3(0.000862, 0.115608, -0.031376), "scale": Vector3(1, 1, 1)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(0, -0.001338, 1e-06, 0.999999), "pos": Vector3(-0, 0.115697, -0), "scale": Vector3(1, 1, 1)},
	"MCH-eye.L": {"rot": Quaternion(0.00229, -1e-06, 0.022724, 0.999739), "pos": Vector3(-0, -0.036917, 0), "scale": Vector3(1, 1, 1)},
	"MCH-eye.R": {"rot": Quaternion(0.00229, 1e-06, -0.022724, 0.999739), "pos": Vector3(-0, -0.036917, 0), "scale": Vector3(1, 1, 1)},
	"MCH-jaw_master_bottom": {"rot": Quaternion(0.926916, -0, 0, 0.37527), "pos": Vector3(-0, 0.017268, 0.127645), "scale": Vector3(1, 1, 1)},
	"MCH-jaw_master_top": {"rot": Quaternion(0.926916, -0, 0, 0.375269), "pos": Vector3(-0, 0.017268, 0.127645), "scale": Vector3(1, 1, 1)},
	"MCH-spine": {"rot": Quaternion(-0.785633, 0, 0, 0.618692), "pos": Vector3(0, -0.105659, 0.003599), "scale": Vector3(1, 1, 1)},
	"MCH-spine.001": {"rot": Quaternion(0.101924, 0, 0, 0.994792), "pos": Vector3(0, -0.089058, 0.119399), "scale": Vector3(1, 1, 1)},
	"MCH-spine.002": {"rot": Quaternion(0.101924, 0, 0, 0.994792), "pos": Vector3(5.3e-05, -0.093139, 0.137971), "scale": Vector3(1, 1, 1)},
	"MCH-spine.003": {"rot": Quaternion(-0.452571, 0, 0, 0.891728), "pos": Vector3(5.8e-05, 0.114779, 0.000981), "scale": Vector3(1, 1, 1)},
	"MCH-thigh_tweak.L": {"rot": Quaternion(0.943991, 0.00233, -0.00091, 0.329961), "pos": Vector3(0.10239, 0.069326, 0.01833), "scale": Vector3(1, 1, 1)},
	"MCH-thigh_tweak.R": {"rot": Quaternion(0.943991, -0.002345, 0.000916, 0.329961), "pos": Vector3(-0.10239, 0.069326, 0.01833), "scale": Vector3(1, 1, 1)},
	"MCH-torso.parent": {"rot": Quaternion(-0.573576, 0, 0, 0.819152), "pos": Vector3(0, 0.599986, 0.027987), "scale": Vector3(1, 1, 1)},
	"ORG-breast.L": {"rot": Quaternion(-0.02475, 0.404944, 0.913999, 0.003777), "pos": Vector3(0.090529, 0.101775, -0.048059), "scale": Vector3(1, 1, 1)},
	"ORG-breast.R": {"rot": Quaternion(0.02475, 0.404944, 0.913999, -0.003777), "pos": Vector3(-0.090529, 0.101775, -0.048059), "scale": Vector3(1, 1, 1)},
	"ORG-ear.L": {"rot": Quaternion(-0.072713, -0.104992, -0.069656, 0.989362), "pos": Vector3(0.136241, -0.011708, 0.120375), "scale": Vector3(1, 1, 1)},
	"ORG-ear.R": {"rot": Quaternion(-0.072713, 0.104991, 0.069656, 0.989362), "pos": Vector3(-0.136241, -0.011708, 0.120375), "scale": Vector3(1, 1, 1)},
	"ORG-eye.L": {"rot": Quaternion(0, -0, -0, 1), "pos": Vector3(-0, -0.036917, 0), "scale": Vector3(1, 1, 1)},
	"ORG-eye.R": {"rot": Quaternion(0, 0, 0, 1), "pos": Vector3(-0, -0.036917, 0), "scale": Vector3(1, 1, 1)},
	"ORG-face": {"rot": Quaternion(0.064323, 0, 0, 0.997929), "pos": Vector3(-0, 0.013273, -0.063052), "scale": Vector3(1, 1, 1)},
	"ORG-jaw_master": {"rot": Quaternion(0, 0, -0, 1), "pos": Vector3(-0, -0, -0), "scale": Vector3(1, 1, 1)},
	"ORG-nose_master": {"rot": Quaternion(-0, 0.764898, 0.644151, 0), "pos": Vector3(-0, -0.008106, 0.26932), "scale": Vector3(1, 1, 1)},
	"ORG-palm.01.L": {"rot": Quaternion(0.012483, 0.735519, 0.073815, 0.673355), "pos": Vector3(-0.002439, 0.022887, 0.01347), "scale": Vector3(1, 1, 1)},
	"ORG-palm.01.R": {"rot": Quaternion(0.012482, -0.73552, -0.073815, 0.673355), "pos": Vector3(0.002439, 0.022887, 0.01347), "scale": Vector3(1, 1, 1)},
	"ORG-palm.02.L": {"rot": Quaternion(-0.003358, 0.740178, -0.008756, 0.672345), "pos": Vector3(-0.005718, 0.02601, 0.000294), "scale": Vector3(1, 1, 1)},
	"ORG-palm.02.R": {"rot": Quaternion(-0.003358, -0.740178, 0.008756, 0.672345), "pos": Vector3(0.005718, 0.02601, 0.000294), "scale": Vector3(1, 1, 1)},
	"ORG-palm.03.L": {"rot": Quaternion(-0.026702, 0.705052, -0.051861, 0.706752), "pos": Vector3(-0.006327, 0.025457, -0.012324), "scale": Vector3(1, 1, 1)},
	"ORG-palm.03.R": {"rot": Quaternion(-0.026702, -0.705052, 0.051861, 0.706752), "pos": Vector3(0.006327, 0.025457, -0.012324), "scale": Vector3(1, 1, 1)},
	"ORG-palm.04.L": {"rot": Quaternion(-0.035085, 0.741244, -0.079435, 0.665594), "pos": Vector3(-0.005608, 0.023181, -0.024621), "scale": Vector3(1, 1, 1)},
	"ORG-palm.04.R": {"rot": Quaternion(-0.035085, -0.741244, 0.079435, 0.665594), "pos": Vector3(0.005608, 0.023181, -0.024621), "scale": Vector3(1, 1, 1)},
	"ORG-pelvis.L": {"rot": Quaternion(0.201099, 0.901563, 0.266767, -0.274917), "pos": Vector3(0, 0, -0), "scale": Vector3(1, 1, 1)},
	"ORG-pelvis.R": {"rot": Quaternion(-0.201099, 0.901563, 0.266767, 0.274916), "pos": Vector3(0, 0, -0), "scale": Vector3(1, 1, 1)},
	"ORG-shoulder.L": {"rot": Quaternion(-0.424921, -0.424921, -0.565192, 0.565192), "pos": Vector3(0.031147, 0.116327, 0.001456), "scale": Vector3(1, 1, 1)},
	"ORG-shoulder.R": {"rot": Quaternion(-0.424921, 0.424921, 0.565192, 0.565192), "pos": Vector3(-0.031147, 0.116327, 0.001455), "scale": Vector3(1, 1, 1)},
	"ORG-spine": {"rot": Quaternion(-0, 0, 0, 1), "pos": Vector3(0, 0, -0), "scale": Vector3(1, 1, 1)},
	"ORG-spine.003": {"rot": Quaternion(-0, 0, 0, 1), "pos": Vector3(0, 0, 0), "scale": Vector3(1, 1, 1)},
	"ORG-spine.004": {"rot": Quaternion(0.443535, -0.000195, 0.0004, 0.896257), "pos": Vector3(6e-05, 0.096338, 0.045121), "scale": Vector3(1, 1, 1)},
	"ORG-spine.005": {"rot": Quaternion(-0.338342, 0.000148, -0.000421, 0.941023), "pos": Vector3(0, 0.067644, -0), "scale": Vector3(1, 1, 1)},
	"ORG-spine.006": {"rot": Quaternion(-0.012174, -0, 0, 0.999926), "pos": Vector3(0, 0.0675, 0), "scale": Vector3(1, 1, 1)},
	"ORG-teeth.B": {"rot": Quaternion(0.884117, -0, 0, 0.467266), "pos": Vector3(-0, 0.146239, -0.05498), "scale": Vector3(1, 1, 1)},
	"ORG-teeth.T": {"rot": Quaternion(-0.764899, -0, -0, 0.644151), "pos": Vector3(-0, -0.018673, 0.27015), "scale": Vector3(1, 1, 1)},
	"breast.L.002": {"rot": Quaternion(0.151275, 0.122594, 0.013618, 0.980766), "pos": Vector3(0, 0.11009, 0), "scale": Vector3(1, 1, 1)},
	"breast.L.004": {"rot": Quaternion(-0.112942, -0.002858, 0.232457, 0.966023), "pos": Vector3(0, 0.185912, -0), "scale": Vector3(1, 1, 1)},
	"breast.R.002": {"rot": Quaternion(0.151275, -0.122594, -0.013618, 0.980766), "pos": Vector3(0, 0.11009, 0), "scale": Vector3(1, 1, 1)},
	"breast.R.004": {"rot": Quaternion(-0.112942, 0.002858, -0.232457, 0.966023), "pos": Vector3(0, 0.185912, -0), "scale": Vector3(1, 1, 1)},
	"eye_master.L": {"rot": Quaternion(0.019407, 0.76446, 0.643781, 0.027756), "pos": Vector3(0.058004, 0.059502, 0.222988), "scale": Vector3(1, 1, 1)},
	"eye_master.R": {"rot": Quaternion(-0.019407, 0.76446, 0.643781, -0.027755), "pos": Vector3(-0.058004, 0.059502, 0.222988), "scale": Vector3(1, 1, 1)},
	"jaw_master": {"rot": Quaternion(0.926916, -0, 0, 0.37527), "pos": Vector3(-0, 0.017269, 0.127644), "scale": Vector3(1, 1, 1)},
	"spine_fk": {"rot": Quaternion(0.902277, 0, 0, 0.431156), "pos": Vector3(0, -0, -0.016157), "scale": Vector3(1, 1, 1)},
	"spine_fk.001": {"rot": Quaternion(0.718482, 0, 0, 0.695546), "pos": Vector3(0, 0.024719, 0.001826), "scale": Vector3(1, 1, 1)},
	"spine_fk.002": {"rot": Quaternion(0.560043, 0, 0, 0.828464), "pos": Vector3(0, 0.028579, 0.001478), "scale": Vector3(1, 1, 1)},
	"spine_fk.003": {"rot": Quaternion(0.380993, 0, 0, 0.924578), "pos": Vector3(0, 0, 0), "scale": Vector3(1, 1, 1)},
	"thigh_tweak.L": {"rot": Quaternion(0, 0, 0, 1), "pos": Vector3(-0.006017, 0.002165, -0.00027), "scale": Vector3(1, 1, 1)},
	"thigh_tweak.R": {"rot": Quaternion(0, -0, -0, 1), "pos": Vector3(0.006017, 0.002165, -0.00027), "scale": Vector3(1, 1, 1)},
	"torso": {"rot": Quaternion(0, 0, 0, 1), "pos": Vector3(0, -0, -0), "scale": Vector3(1, 1, 1)},
	"tweak_spine": {"rot": Quaternion(-0, 0, 0, 1), "pos": Vector3(0, -0.14837, -0), "scale": Vector3(1, 1, 1)},
	"tweak_spine.003": {"rot": Quaternion(0.224951, 0, 0, 0.97437), "pos": Vector3(0, -0, 0), "scale": Vector3(1, 1, 1)},
}


## Postura base (dicionario osso -> {"rot","pos"}) para o palco aplicar.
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
	"root": {"rot": Quaternion(-0.707107, 0.000000, 0.000000, 0.707107), "pos": Vector3(0.134623, 0.031801, 0.024558), "scale": Vector3(1, 1, 1)},
	"MCH-torso.parent": {"rot": Quaternion(-0.707107, 0.000000, 0.000000, 0.707107), "pos": Vector3(0.134623, 1.151647, 0.017944), "scale": Vector3(1, 1, 1)},
	"DEF-breast.L": {"rot": Quaternion(0.113260, 0.453426, 0.883930, -0.015615), "pos": Vector3(0.440860, -0.011412, -1.306856), "scale": Vector3(1.000001, 1.000001, 1.000001)},
	"DEF-breast.R": {"rot": Quaternion(0.123716, 0.451142, 0.883672, -0.017033), "pos": Vector3(0.266820, 0.146545, -1.329004), "scale": Vector3(1.000001, 1.000001, 1.000001)},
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
	"DEF-foot.L": {"rot": Quaternion(0.150289, 0.018047, -0.031679, 0.987970), "pos": Vector3(-0.008943, 0.177985, -0.040045), "scale": Vector3(1.054492, 1.054492, 1.054492)},
	"DEF-foot.R": {"rot": Quaternion(0.174841, -0.002338, 0.003672, 0.984587), "pos": Vector3(-0.000608, 0.176319, -0.048157), "scale": Vector3(1.056734, 1.056734, 1.056734)},
	"DEF-forearm.L": {"rot": Quaternion(0.107764, -0.235349, -0.590779, 0.764185), "pos": Vector3(-0.123863, 0.042215, 0.018602), "scale": Vector3(0.999672, 0.999672, 0.999672)},
	"DEF-forearm.L.001": {"rot": Quaternion(0.009211, -0.152202, 0.317593, 0.935887), "pos": Vector3(-0.000268, 0.126052, 0.000321), "scale": Vector3(1.076007, 1.076007, 1.076007)},
	"DEF-forearm.R": {"rot": Quaternion(0.062919, 0.194092, 0.604733, 0.769849), "pos": Vector3(0.117132, 0.048583, 0.016871), "scale": Vector3(0.999932, 0.999932, 0.999932)},
	"DEF-forearm.R.001": {"rot": Quaternion(0.132246, 0.046920, -0.403054, 0.904355), "pos": Vector3(0.000708, 0.125765, 0.000742), "scale": Vector3(1.031958, 1.031958, 1.031958)},
	"DEF-forehead.L": {"rot": Quaternion(0.698109, 0.701605, 0.068955, -0.125059), "pos": Vector3(-0.709861, -1.357167, 0.071989), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.664624, 0.746600, 0.024335, -0.016438), "pos": Vector3(-0.716134, -1.359252, 0.035121), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.681278, 0.668630, -0.254380, 0.155194), "pos": Vector3(-0.719840, -1.392122, -0.017106), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.R": {"rot": Quaternion(0.061612, 0.138713, -0.695833, 0.701982), "pos": Vector3(-0.704796, -1.371993, 0.123477), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.R.001": {"rot": Quaternion(0.119848, 0.237638, -0.638075, 0.722513), "pos": Vector3(-0.704427, -1.393522, 0.154126), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.R.002": {"rot": Quaternion(0.363443, 0.399086, -0.632956, 0.554983), "pos": Vector3(-0.700366, -1.449123, 0.180841), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-hand.L": {"rot": Quaternion(-0.146708, -0.197875, 0.437151, 0.864998), "pos": Vector3(0.069211, 0.093620, -0.012992), "scale": Vector3(1.057253, 1.057253, 1.057253)},
	"DEF-hand.R": {"rot": Quaternion(-0.152688, 0.238912, -0.476456, 0.832224), "pos": Vector3(-0.087008, 0.078665, -0.033083), "scale": Vector3(1.025469, 1.025469, 1.025469)},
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
	"DEF-shin.L": {"rot": Quaternion(-0.253436, -0.001230, 0.003870, 0.967344), "pos": Vector3(0.001960, 0.211548, 0.118877), "scale": Vector3(1.233240, 1.233240, 1.233240)},
	"DEF-shin.L.001": {"rot": Quaternion(0.150289, 0.018047, -0.031679, 0.987970), "pos": Vector3(0.002255, 0.191847, 0.015645), "scale": Vector3(1.053881, 1.053881, 1.053881)},
	"DEF-shin.R": {"rot": Quaternion(-0.287679, 0.001288, -0.003702, 0.957719), "pos": Vector3(-0.001883, 0.201273, 0.132773), "scale": Vector3(1.215659, 1.215659, 1.215659)},
	"DEF-shin.R.001": {"rot": Quaternion(0.174841, -0.002338, 0.003672, 0.984587), "pos": Vector3(-0.001972, 0.192424, 0.016363), "scale": Vector3(1.056631, 1.056631, 1.056631)},
	"DEF-shoulder.L": {"rot": Quaternion(0.255253, -0.221059, 0.571152, 0.748174), "pos": Vector3(-0.065437, -0.424525, -1.316472), "scale": Vector3(1.000001, 1.000001, 1.000001)},
	"DEF-shoulder.R": {"rot": Quaternion(-0.293008, 0.222641, 0.790680, 0.489288), "pos": Vector3(0.023329, 0.383375, -1.323195), "scale": Vector3(1.000001, 1.000001, 1.000001)},
	"DEF-spine": {"rot": Quaternion(0.130992, 0.186689, 0.724153, 0.650839), "pos": Vector3(0.007964, -0.011320, 0.223678), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine.001": {"rot": Quaternion(0.060221, -0.016557, -0.033184, 0.997496), "pos": Vector3(0.000000, 0.161687, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine.002": {"rot": Quaternion(-0.007325, -0.039652, 0.023436, 0.998912), "pos": Vector3(0.000000, 0.190397, 0.000000), "scale": Vector3(1.012720, 1.012720, 1.012720)},
	"DEF-spine.003": {"rot": Quaternion(0.332044, -0.044962, -0.061856, 0.940159), "pos": Vector3(0.000798, 0.125547, 0.005493), "scale": Vector3(0.999228, 0.999228, 0.999228)},
	"DEF-spine.004": {"rot": Quaternion(0.030761, -0.019741, 0.137378, 0.989844), "pos": Vector3(0.000144, 0.108645, 0.001876), "scale": Vector3(0.997747, 0.997747, 0.997747)},
	"DEF-spine.005": {"rot": Quaternion(-0.044280, -0.060672, 0.006777, 0.997152), "pos": Vector3(-0.000517, 0.099907, -0.002989), "scale": Vector3(1.003491, 1.003491, 1.003491)},
	"DEF-spine.006": {"rot": Quaternion(0.086303, -0.008145, -0.104762, 0.990712), "pos": Vector3(0.000468, 0.107403, 0.001589), "scale": Vector3(0.990932, 0.990932, 0.990932)},
	"DEF-teeth.B": {"rot": Quaternion(-0.390449, -0.578775, 0.460519, 0.548171), "pos": Vector3(-0.535277, 0.074983, -1.312006), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-teeth.T": {"rot": Quaternion(-0.390449, -0.578775, 0.460519, 0.548171), "pos": Vector3(-0.559538, 0.076191, -1.331057), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-temple.L": {"rot": Quaternion(0.621243, 0.506319, -0.450448, 0.393439), "pos": Vector3(-0.682521, -1.432133, -0.043339), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-temple.R": {"rot": Quaternion(0.511954, 0.595196, -0.528341, 0.323266), "pos": Vector3(-0.661060, -1.494954, 0.174817), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thigh.L": {"rot": Quaternion(-0.019534, 0.325809, 0.943485, -0.057477), "pos": Vector3(0.079650, 0.075817, 0.019652), "scale": Vector3(0.906772, 0.906772, 0.906772)},
	"DEF-thigh.L.001": {"rot": Quaternion(-0.253436, -0.001230, 0.003870, 0.967344), "pos": Vector3(-0.000009, 0.242670, -0.000121), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thigh.R": {"rot": Quaternion(-0.037811, 0.340744, 0.933310, 0.106753), "pos": Vector3(-0.079649, 0.075817, 0.019653), "scale": Vector3(0.912559, 0.912559, 0.912559)},
	"DEF-thigh.R.001": {"rot": Quaternion(-0.287679, 0.001288, -0.003702, 0.957719), "pos": Vector3(0.000005, 0.241130, -0.000111), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.01.L": {"rot": Quaternion(-0.177367, 0.687493, 0.255898, 0.656057), "pos": Vector3(0.001053, -0.001030, 0.012963), "scale": Vector3(0.999875, 0.999875, 0.999875)},
	"DEF-thumb.01.R": {"rot": Quaternion(-0.180166, -0.687068, -0.257061, 0.655284), "pos": Vector3(-0.000849, -0.001098, 0.012914), "scale": Vector3(0.998902, 0.998902, 0.998902)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.075947, 0.013290, -0.048126, 0.995861), "pos": Vector3(0.000076, 0.081153, -0.000043), "scale": Vector3(0.999889, 0.999889, 0.999889)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.073931, -0.012537, 0.048339, 0.996012), "pos": Vector3(-0.000061, 0.081202, -0.000271), "scale": Vector3(0.999485, 0.999485, 0.999485)},
	"DEF-thumb.03.L": {"rot": Quaternion(-0.038858, -0.022470, -0.033246, 0.998439), "pos": Vector3(-0.000002, 0.029413, 0.000007), "scale": Vector3(0.999997, 0.999997, 0.999997)},
	"DEF-thumb.03.R": {"rot": Quaternion(-0.038351, 0.022238, 0.033085, 0.998469), "pos": Vector3(0.000019, 0.029443, 0.000045), "scale": Vector3(0.999995, 0.999995, 0.999995)},
	"DEF-toe.L": {"rot": Quaternion(-0.059773, 0.000000, -0.000000, 0.998212), "pos": Vector3(-0.005269, 0.137988, 0.007538), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-toe.R": {"rot": Quaternion(-0.059773, 0.000000, -0.000000, 0.998212), "pos": Vector3(0.021237, 0.124881, 0.008939), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-tongue": {"rot": Quaternion(0.360814, -0.707723, -0.214912, 0.568115), "pos": Vector3(-0.539984, 1.179870, 0.746702), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-tongue.001": {"rot": Quaternion(-0.185163, -0.000000, -0.000000, 0.982708), "pos": Vector3(-0.000000, 0.019860, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-tongue.002": {"rot": Quaternion(-0.360018, -0.000000, 0.000000, 0.932945), "pos": Vector3(-0.000000, 0.026374, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-upper_arm.L": {"rot": Quaternion(-0.103447, 0.120020, -0.812204, 0.561443), "pos": Vector3(0.131628, 0.194269, 0.041421), "scale": Vector3(0.991552, 0.991552, 0.991552)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(0.071550, -0.214400, -0.580872, 0.781985), "pos": Vector3(0.000385, 0.132165, 0.000703), "scale": Vector3(0.999936, 0.999936, 0.999936)},
	"DEF-upper_arm.R": {"rot": Quaternion(-0.006773, -0.004291, 0.911261, 0.411751), "pos": Vector3(-0.113116, 0.223848, 0.024789), "scale": Vector3(0.991761, 0.991761, 0.991761)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(0.073509, 0.227245, 0.552884, 0.798295), "pos": Vector3(-0.000348, 0.127926, -0.000121), "scale": Vector3(0.999999, 0.999999, 0.999999)},
	"breast.L.002": {"rot": Quaternion(0.141074, 0.035071, 0.122047, 0.981821), "pos": Vector3(0.000044, 0.050580, -0.000044), "scale": Vector3(0.999999, 0.999999, 0.999999)},
	"breast.L.004": {"rot": Quaternion(0.283423, 0.222429, 0.782003, 0.508594), "pos": Vector3(0.376831, 0.004726, -1.180562), "scale": Vector3(1.000001, 1.000001, 1.000001)},
	"breast.R.002": {"rot": Quaternion(0.141074, -0.035070, -0.122047, 0.981821), "pos": Vector3(0.000028, 0.050688, 0.000055), "scale": Vector3(0.999999, 0.999999, 0.999999)},
	"breast.R.004": {"rot": Quaternion(0.151661, 0.334085, 0.445636, 0.816575), "pos": Vector3(0.204788, 0.162683, -1.201716), "scale": Vector3(1.000001, 1.000001, 1.000001)},
	"butt.l": {"rot": Quaternion(-0.076564, -0.817303, -0.095585, 0.563043), "pos": Vector3(0.008217, 0.864595, 0.292091), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"butt.r": {"rot": Quaternion(0.075382, -0.438368, -0.241547, 0.862442), "pos": Vector3(0.208210, 0.896368, 0.119127), "scale": Vector3(0.999999, 0.999999, 0.999999)},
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
	return Vector3(-0.099, -0.005, -0.097) # alvo peca 2026-12-15: ponta->ancora+15mm eixo t=0, medido palco 349b80c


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
