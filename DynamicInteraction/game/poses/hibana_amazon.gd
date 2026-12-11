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
	"DEF-ass.L": {"rot": Quaternion(0.626226, 0.015577, 0.031160, 0.778863), "pos": Vector3(-0.000615, 0.000837, -0.002410), "scale": Vector3(0.989332, 1.049285, 0.961150)},
	"DEF-ass.R": {"rot": Quaternion(0.623090, -0.020239, -0.031961, 0.781234), "pos": Vector3(0.000716, 0.001031, -0.002503), "scale": Vector3(0.989703, 1.017454, 0.993821)},
	"DEF-breast.L": {"rot": Quaternion(-0.131589, 0.003746, -0.002090, 0.991295), "pos": Vector3(-0.000000, -0.000000, -0.000000), "scale": Vector3(1.000001, 1.000001, 0.999996)},
	"DEF-breast.R": {"rot": Quaternion(-0.131588, -0.003734, 0.002092, 0.991295), "pos": Vector3(-0.000000, 0.000000, 0.000000), "scale": Vector3(0.999999, 0.999997, 1.000003)},
	"DEF-brow.B.L": {"rot": Quaternion(0.055250, 0.522235, -0.552432, 0.647330), "pos": Vector3(0.067334, 0.089648, -0.038773), "scale": Vector3(0.887434, 0.923937, 1.212354)},
	"DEF-brow.B.L.001": {"rot": Quaternion(-0.223132, -0.002231, -0.002745, 0.974782), "pos": Vector3(0.002079, 0.001866, -0.017217), "scale": Vector3(1.016779, 1.036567, 0.937229)},
	"DEF-brow.B.L.002": {"rot": Quaternion(-0.258313, 0.056418, -0.005160, 0.964399), "pos": Vector3(0.001843, -0.000341, -0.018025), "scale": Vector3(1.042292, 0.971657, 0.992878)},
	"DEF-brow.B.L.003": {"rot": Quaternion(-0.195902, 0.073301, -0.003360, 0.977874), "pos": Vector3(0.000956, -0.000884, -0.010774), "scale": Vector3(1.011602, 0.924839, 1.068728)},
	"DEF-brow.B.L.004": {"rot": Quaternion(-0.432081, 0.897056, -0.091381, 0.015689), "pos": Vector3(0.018926, 0.108584, -0.047263), "scale": Vector3(0.963947, 0.930895, 1.116477)},
	"DEF-brow.B.R": {"rot": Quaternion(0.057323, -0.516320, 0.549835, 0.654072), "pos": Vector3(-0.066407, 0.083524, -0.051545), "scale": Vector3(0.830651, 1.010303, 1.170381)},
	"DEF-brow.B.R.001": {"rot": Quaternion(-0.229127, -0.024942, 0.010795, 0.973017), "pos": Vector3(0.000941, 0.001312, -0.017293), "scale": Vector3(1.007999, 1.026151, 0.964417)},
	"DEF-brow.B.R.002": {"rot": Quaternion(-0.256269, -0.047380, 0.009822, 0.965394), "pos": Vector3(0.001489, -0.000597, -0.018062), "scale": Vector3(1.001612, 0.959522, 1.053233)},
	"DEF-brow.B.R.003": {"rot": Quaternion(-0.197845, -0.070081, 0.003652, 0.977718), "pos": Vector3(0.001238, -0.000933, -0.010758), "scale": Vector3(0.962123, 0.928102, 1.120106)},
	"DEF-brow.B.R.004": {"rot": Quaternion(0.433584, 0.896100, -0.093634, -0.015584), "pos": Vector3(-0.016331, 0.106969, -0.050630), "scale": Vector3(0.902680, 0.952739, 1.163690)},
	"DEF-brow.T.L": {"rot": Quaternion(-0.033125, -0.024927, 0.389651, 0.920029), "pos": Vector3(0.070712, 0.078321, -0.017075), "scale": Vector3(0.988511, 0.933116, 1.085321)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.659631, 0.182324, 0.316188, 0.657016), "pos": Vector3(0.069585, 0.081064, -0.056600), "scale": Vector3(1.012943, 1.011106, 0.977281)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.219232, 0.257686, 0.003453, 0.941022), "pos": Vector3(-0.000173, -0.007039, -0.048315), "scale": Vector3(0.968782, 1.093132, 0.923745)},
	"DEF-brow.T.L.003": {"rot": Quaternion(0.795555, 0.549888, 0.228689, 0.111432), "pos": Vector3(0.016934, 0.121168, -0.062139), "scale": Vector3(0.963027, 1.031630, 1.004190)},
	"DEF-brow.T.R": {"rot": Quaternion(-0.033661, 0.022748, -0.391455, 0.919300), "pos": Vector3(-0.066820, 0.072024, -0.030210), "scale": Vector3(0.905960, 0.989095, 1.112547)},
	"DEF-brow.T.R.001": {"rot": Quaternion(0.658802, -0.186380, -0.314747, 0.657401), "pos": Vector3(-0.073285, 0.074521, -0.070245), "scale": Vector3(0.885201, 1.067957, 1.041517)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.217346, -0.257219, -0.013301, 0.941500), "pos": Vector3(-0.000981, -0.000948, -0.048844), "scale": Vector3(0.975031, 0.983178, 1.044122)},
	"DEF-brow.T.R.003": {"rot": Quaternion(0.793690, -0.551205, -0.229119, 0.117191), "pos": Vector3(-0.015823, 0.119669, -0.065267), "scale": Vector3(0.894190, 0.952835, 1.156637)},
	"DEF-cheek.B.L": {"rot": Quaternion(-0.553097, -0.350072, 0.286716, 0.699519), "pos": Vector3(0.026995, 0.104246, 0.029555), "scale": Vector3(0.993524, 1.056615, 0.938839)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.659657, 0.079492, -0.000875, 0.747350), "pos": Vector3(0.001464, -0.006343, -0.060821), "scale": Vector3(1.035074, 0.992277, 0.976023)},
	"DEF-cheek.B.R": {"rot": Quaternion(-0.551173, 0.347484, -0.291807, 0.700223), "pos": Vector3(-0.009675, 0.102567, 0.026053), "scale": Vector3(0.881090, 1.050715, 1.066319)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.653533, -0.072274, 0.010649, 0.753364), "pos": Vector3(0.000940, 0.000857, -0.061247), "scale": Vector3(1.049100, 0.966793, 0.986599)},
	"DEF-cheek.T.L": {"rot": Quaternion(0.814866, -0.426377, 0.348963, 0.180058), "pos": Vector3(0.070712, 0.078321, -0.017075), "scale": Vector3(1.123977, 1.012662, 0.844740)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.370453, 0.503632, -0.008539, 0.780414), "pos": Vector3(0.001112, -0.001246, -0.041589), "scale": Vector3(1.005816, 1.014590, 0.979016)},
	"DEF-cheek.T.R": {"rot": Quaternion(0.815037, 0.422752, -0.352559, 0.180823), "pos": Vector3(-0.066820, 0.072024, -0.030210), "scale": Vector3(1.062038, 0.934683, 1.002217)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.365512, -0.500523, 0.004257, 0.784767), "pos": Vector3(0.000051, 0.004321, -0.041446), "scale": Vector3(1.083645, 0.969665, 0.939942)},
	"DEF-chin": {"rot": Quaternion(-0.686317, 0.000519, -0.000080, 0.727303), "pos": Vector3(0.011243, 0.004144, -0.102184), "scale": Vector3(0.980952, 1.047712, 0.975819)},
	"DEF-chin.001": {"rot": Quaternion(-0.531179, 0.000774, -0.002377, 0.847256), "pos": Vector3(-0.000100, -0.000693, -0.013357), "scale": Vector3(1.023229, 1.018177, 0.959332)},
	"DEF-chin.L": {"rot": Quaternion(-0.488543, 0.276204, -0.000390, 0.827670), "pos": Vector3(0.003925, 0.000338, -0.049827), "scale": Vector3(1.053341, 0.961656, 0.983356)},
	"DEF-chin.R": {"rot": Quaternion(-0.487461, -0.273024, 0.001762, 0.829359), "pos": Vector3(0.002508, 0.000957, -0.049975), "scale": Vector3(0.948211, 1.030799, 1.018612)},
	"DEF-ear.L": {"rot": Quaternion(0.000080, -0.001738, 0.000773, 0.999998), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000264, 0.999951, 0.999811)},
	"DEF-ear.L.001": {"rot": Quaternion(-0.406020, -0.178151, -0.001213, 0.896331), "pos": Vector3(-0.001631, 0.003364, -0.026321), "scale": Vector3(1.015280, 1.127359, 0.843455)},
	"DEF-ear.L.002": {"rot": Quaternion(0.873435, 0.375113, -0.003288, -0.310468), "pos": Vector3(0.002530, -0.007399, -0.034935), "scale": Vector3(1.006590, 0.853133, 1.118850)},
	"DEF-ear.L.003": {"rot": Quaternion(-0.533689, -0.193666, -0.001524, 0.823205), "pos": Vector3(-0.000290, 0.000433, -0.024166), "scale": Vector3(1.015621, 1.035220, 0.949883)},
	"DEF-ear.L.004": {"rot": Quaternion(0.658904, 0.258018, 0.001389, 0.706590), "pos": Vector3(0.005375, -0.015090, 0.002361), "scale": Vector3(0.979812, 1.037889, 0.987119)},
	"DEF-ear.R": {"rot": Quaternion(0.000677, 0.004368, -0.001900, 0.999988), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(0.998974, 1.000117, 1.001085)},
	"DEF-ear.R.001": {"rot": Quaternion(-0.403774, 0.182162, 0.000353, 0.896540), "pos": Vector3(-0.003044, 0.001992, -0.026369), "scale": Vector3(0.891909, 1.096658, 0.998889)},
	"DEF-ear.R.002": {"rot": Quaternion(0.873472, -0.376990, 0.003333, -0.308082), "pos": Vector3(-0.010078, -0.009773, -0.036515), "scale": Vector3(0.891751, 1.060515, 1.033999)},
	"DEF-ear.R.003": {"rot": Quaternion(-0.536666, 0.183561, 0.002257, 0.823584), "pos": Vector3(0.002389, -0.000517, -0.024077), "scale": Vector3(1.066590, 0.979636, 0.953252)},
	"DEF-ear.R.004": {"rot": Quaternion(0.661226, -0.253706, -0.007655, 0.705943), "pos": Vector3(-0.006623, -0.015604, 0.000582), "scale": Vector3(1.024709, 0.937245, 1.033999)},
	"DEF-eye.L": {"rot": Quaternion(0.000260, 0.000190, -0.000163, 1.000000), "pos": Vector3(-0.000000, -0.000000, 0.000000), "scale": Vector3(0.999955, 0.999979, 1.000066)},
	"DEF-eye.R": {"rot": Quaternion(-0.000196, -0.000175, 0.000123, 1.000000), "pos": Vector3(-0.000000, 0.000000, 0.000000), "scale": Vector3(1.000038, 1.000018, 0.999945)},
	"DEF-eye_iris.L": {"rot": Quaternion(0.000004, 0.000003, -0.000001, 1.000000), "pos": Vector3(-0.001449, 0.003589, -0.035060), "scale": Vector3(1.000000, 0.999999, 1.000001)},
	"DEF-eye_iris.R": {"rot": Quaternion(-0.000004, -0.000003, 0.000001, 1.000000), "pos": Vector3(-0.001777, 0.003608, -0.035043), "scale": Vector3(1.000000, 1.000001, 0.999999)},
	"DEF-eye_master.L": {"rot": Quaternion(-0.000012, 0.000021, -0.000055, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(0.999989, 1.000012, 0.999998)},
	"DEF-eye_master.R": {"rot": Quaternion(-0.000053, 0.000042, -0.000122, 1.000000), "pos": Vector3(-0.000000, -0.000000, -0.000000), "scale": Vector3(0.999973, 1.000033, 0.999994)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.101615, -0.048228, 0.022465, 0.993400), "pos": Vector3(-0.004439, 0.014575, -0.051813), "scale": Vector3(1.011204, 0.872600, 1.102712)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.127428, 0.036084, -0.011694, 0.991122), "pos": Vector3(0.009227, 0.019274, -0.065988), "scale": Vector3(1.018425, 0.868116, 1.117333)},
	"DEF-f_index.02.L": {"rot": Quaternion(0.127585, -0.016837, -0.009960, 0.991635), "pos": Vector3(-0.004461, 0.012053, -0.037253), "scale": Vector3(1.016643, 0.866668, 1.109725)},
	"DEF-f_index.02.R": {"rot": Quaternion(0.211870, 0.008300, -0.027009, 0.976889), "pos": Vector3(0.003203, 0.010762, -0.037644), "scale": Vector3(1.003272, 0.818736, 1.155355)},
	"DEF-f_index.03.L": {"rot": Quaternion(0.245060, 0.000258, -0.020959, 0.969281), "pos": Vector3(-0.003447, 0.005908, -0.020637), "scale": Vector3(1.004503, 0.780697, 1.182970)},
	"DEF-f_index.03.R": {"rot": Quaternion(0.335347, -0.011559, 0.011033, 0.941959), "pos": Vector3(0.001342, 0.004722, -0.021085), "scale": Vector3(0.997158, 0.830455, 1.154248)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.055966, 0.053741, 0.063590, 0.994955), "pos": Vector3(-0.004327, 0.014236, -0.052505), "scale": Vector3(0.920990, 0.981167, 1.089487)},
	"DEF-f_middle.01.R": {"rot": Quaternion(0.073919, -0.063392, -0.071140, 0.992702), "pos": Vector3(0.010775, 0.019588, -0.065471), "scale": Vector3(0.984848, 0.930805, 1.097537)},
	"DEF-f_middle.02.L": {"rot": Quaternion(0.126995, -0.026645, -0.011778, 0.991475), "pos": Vector3(-0.003430, 0.014283, -0.044125), "scale": Vector3(1.028177, 0.831956, 1.119372)},
	"DEF-f_middle.02.R": {"rot": Quaternion(0.219573, 0.021905, -0.004516, 0.975340), "pos": Vector3(0.002463, 0.012977, -0.044664), "scale": Vector3(1.004324, 0.793135, 1.169202)},
	"DEF-f_middle.03.L": {"rot": Quaternion(0.241472, -0.000581, 0.011582, 0.970339), "pos": Vector3(-0.002361, 0.006024, -0.018646), "scale": Vector3(0.985049, 0.787539, 1.198357)},
	"DEF-f_middle.03.R": {"rot": Quaternion(0.329815, -0.015474, -0.025249, 0.943581), "pos": Vector3(0.000852, 0.004502, -0.019041), "scale": Vector3(1.002133, 0.821196, 1.158050)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(0.030841, 0.143448, 0.046160, 0.988100), "pos": Vector3(-0.004095, 0.013389, -0.053950), "scale": Vector3(0.891113, 1.008178, 1.091318)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(0.047181, -0.152230, -0.064020, 0.985140), "pos": Vector3(0.012988, 0.021384, -0.067328), "scale": Vector3(0.954310, 0.964268, 1.096376)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(0.112764, 0.051123, 0.044001, 0.991330), "pos": Vector3(-0.001932, 0.010471, -0.032630), "scale": Vector3(0.963612, 0.874720, 1.143576)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(0.203617, -0.061559, -0.053059, 0.975672), "pos": Vector3(0.001748, 0.009158, -0.033070), "scale": Vector3(1.004781, 0.798970, 1.163765)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(0.230102, 0.015485, 0.030624, 0.972561), "pos": Vector3(-0.000914, 0.005283, -0.014534), "scale": Vector3(0.978380, 0.769094, 1.214036)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(0.320158, -0.026797, -0.034286, 0.946364), "pos": Vector3(-0.000089, 0.003464, -0.014916), "scale": Vector3(1.010541, 0.823749, 1.148331)},
	"DEF-f_ring.01.L": {"rot": Quaternion(0.027989, 0.117180, 0.008506, 0.992680), "pos": Vector3(-0.003125, 0.013100, -0.053650), "scale": Vector3(0.946592, 0.963510, 1.083359)},
	"DEF-f_ring.01.R": {"rot": Quaternion(0.053106, -0.123952, -0.007753, 0.990836), "pos": Vector3(0.010013, 0.021515, -0.066512), "scale": Vector3(0.971981, 0.951080, 1.091900)},
	"DEF-f_ring.02.L": {"rot": Quaternion(0.118955, 0.006075, 0.008029, 0.992849), "pos": Vector3(-0.003289, 0.014865, -0.044277), "scale": Vector3(0.995596, 0.852502, 1.133222)},
	"DEF-f_ring.02.R": {"rot": Quaternion(0.206111, -0.014975, -0.028078, 0.978011), "pos": Vector3(0.002819, 0.012726, -0.044880), "scale": Vector3(1.000637, 0.799419, 1.167129)},
	"DEF-f_ring.03.L": {"rot": Quaternion(0.241670, 0.009048, 0.053681, 0.968830), "pos": Vector3(-0.001938, 0.006192, -0.017566), "scale": Vector3(0.957494, 0.784981, 1.221548)},
	"DEF-f_ring.03.R": {"rot": Quaternion(0.331056, -0.026551, -0.062820, 0.941143), "pos": Vector3(0.000539, 0.004395, -0.017998), "scale": Vector3(1.010510, 0.808206, 1.160140)},
	"DEF-foot.L": {"rot": Quaternion(-0.565708, -0.062832, 0.077677, 0.818531), "pos": Vector3(0.011733, 0.030925, -0.304531), "scale": Vector3(0.639442, 1.142628, 0.534574)},
	"DEF-foot.R": {"rot": Quaternion(0.839774, -0.232415, -0.023812, -0.490097), "pos": Vector3(-0.041453, -0.036156, -0.300123), "scale": Vector3(0.581932, 0.966620, 0.505571)},
	"DEF-forearm.L": {"rot": Quaternion(0.487330, -0.040305, -0.055991, 0.870489), "pos": Vector3(0.000838, 0.000364, -0.111982), "scale": Vector3(0.835359, 1.349854, 0.811147)},
	"DEF-forearm.L.001": {"rot": Quaternion(0.060007, 0.020876, -0.324352, 0.943800), "pos": Vector3(-0.002219, -0.017043, -0.112257), "scale": Vector3(1.282101, 1.283280, 0.980640)},
	"DEF-forearm.R": {"rot": Quaternion(0.701118, -0.189052, -0.176731, 0.664424), "pos": Vector3(0.002071, 0.001868, -0.111936), "scale": Vector3(0.975438, 1.449526, 0.568221)},
	"DEF-forearm.R.001": {"rot": Quaternion(0.003497, -0.002170, -0.309917, 0.950755), "pos": Vector3(-0.000747, -0.000218, -0.115800), "scale": Vector3(1.249082, 1.230470, 0.999949)},
	"DEF-forehead.L": {"rot": Quaternion(0.707114, 0.704636, 0.027470, 0.052189), "pos": Vector3(0.017247, 0.123073, -0.087488), "scale": Vector3(1.102340, 1.079047, 0.843006)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.772304, 0.620521, 0.026474, 0.133410), "pos": Vector3(0.041773, 0.115621, -0.085808), "scale": Vector3(1.144078, 1.113338, 0.784702)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.937639, 0.343062, 0.055981, 0.002751), "pos": Vector3(0.069756, 0.084128, -0.077718), "scale": Vector3(1.131132, 1.062945, 0.831976)},
	"DEF-forehead.R": {"rot": Quaternion(0.707149, -0.704634, -0.026346, 0.052310), "pos": Vector3(-0.021014, 0.121321, -0.091142), "scale": Vector3(1.101613, 1.032934, 0.876815)},
	"DEF-forehead.R.001": {"rot": Quaternion(0.772208, -0.620002, -0.026798, 0.136288), "pos": Vector3(-0.046664, 0.111571, -0.094253), "scale": Vector3(1.118249, 1.051075, 0.850246)},
	"DEF-forehead.R.002": {"rot": Quaternion(0.937186, -0.344846, -0.052488, 0.002944), "pos": Vector3(-0.077346, 0.077393, -0.091766), "scale": Vector3(1.010181, 1.138749, 0.861190)},
	"DEF-hand.L": {"rot": Quaternion(-0.195025, 0.312910, -0.336530, 0.866487), "pos": Vector3(0.013599, -0.020178, -0.111348), "scale": Vector3(1.399975, 1.009330, 1.139342)},
	"DEF-hand.R": {"rot": Quaternion(-0.116237, -0.171933, -0.308677, 0.928249), "pos": Vector3(-0.000561, -0.001254, -0.115797), "scale": Vector3(1.042436, 0.899403, 1.737187)},
	"DEF-jaw": {"rot": Quaternion(-0.418155, -0.000188, 0.001132, 0.908375), "pos": Vector3(0.009012, 0.030668, -0.079764), "scale": Vector3(0.966033, 1.076182, 0.958683)},
	"DEF-jaw.L": {"rot": Quaternion(0.283160, 0.159606, 0.046113, 0.944574), "pos": Vector3(0.073625, 0.000966, -0.008138), "scale": Vector3(1.054434, 0.975023, 0.974663)},
	"DEF-jaw.L.001": {"rot": Quaternion(-0.299909, 0.161181, -0.000475, 0.940253), "pos": Vector3(0.003961, 0.001438, -0.039240), "scale": Vector3(1.058130, 1.026853, 0.910952)},
	"DEF-jaw.R": {"rot": Quaternion(0.283403, -0.161698, -0.045941, 0.944154), "pos": Vector3(-0.073625, -0.000966, 0.008138), "scale": Vector3(0.923976, 0.976125, 1.088999)},
	"DEF-jaw.R.001": {"rot": Quaternion(-0.300330, -0.164132, 0.000241, 0.939608), "pos": Vector3(0.001967, 0.000116, -0.039464), "scale": Vector3(0.955480, 0.998791, 1.044583)},
	"DEF-jaw_master": {"rot": Quaternion(-0.000033, 0.000145, 0.000005, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000032, 1.000003, 0.999965)},
	"DEF-lid.B.L": {"rot": Quaternion(0.233903, 0.639268, 0.552140, 0.481423), "pos": Vector3(0.017270, -0.001020, -0.037950), "scale": Vector3(1.012824, 0.893755, 1.084885)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.107107, -0.128124, 0.010901, 0.985897), "pos": Vector3(-0.000402, 0.000171, -0.010110), "scale": Vector3(1.024351, 1.008956, 0.967781)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.243894, -0.152037, 0.025551, 0.957470), "pos": Vector3(-0.000762, -0.000168, -0.013347), "scale": Vector3(1.044161, 1.030036, 0.926572)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.022035, -0.332743, 0.013611, 0.942662), "pos": Vector3(-0.001269, -0.000324, -0.015349), "scale": Vector3(1.098977, 1.002183, 0.894375)},
	"DEF-lid.B.R": {"rot": Quaternion(-0.234561, 0.640941, 0.548614, -0.482906), "pos": Vector3(-0.022277, -0.005038, -0.039834), "scale": Vector3(1.107981, 0.964292, 0.921227)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.101998, 0.126280, -0.016923, 0.986592), "pos": Vector3(-0.000234, 0.001115, -0.010045), "scale": Vector3(0.990556, 0.958403, 1.045953)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.247847, 0.153955, -0.024874, 0.956165), "pos": Vector3(-0.000201, 0.001363, -0.013313), "scale": Vector3(1.001212, 0.938685, 1.052796)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.022700, 0.328712, -0.012076, 0.944080), "pos": Vector3(0.000484, 0.000434, -0.015407), "scale": Vector3(1.040227, 1.000505, 0.960266)},
	"DEF-lid.T.L": {"rot": Quaternion(0.583376, 0.011734, -0.395453, 0.709332), "pos": Vector3(-0.025003, 0.000474, -0.033162), "scale": Vector3(0.852756, 1.028234, 1.102188)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.141314, -0.365834, -0.038433, 0.919086), "pos": Vector3(0.000691, -0.000024, -0.011886), "scale": Vector3(0.956787, 1.008937, 1.029015)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.170173, -0.199237, -0.034919, 0.964431), "pos": Vector3(-0.000056, 0.000357, -0.017629), "scale": Vector3(0.994633, 0.985288, 1.019801)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.246082, -0.316266, -0.000467, 0.916198), "pos": Vector3(-0.000165, 0.000162, -0.011807), "scale": Vector3(1.003604, 0.971744, 1.024864)},
	"DEF-lid.T.R": {"rot": Quaternion(0.582532, -0.012085, 0.402551, 0.706019), "pos": Vector3(0.021810, 0.004628, -0.030973), "scale": Vector3(1.061739, 0.947634, 0.988081)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.141273, 0.358023, 0.026572, 0.922581), "pos": Vector3(-0.000227, -0.001341, -0.011826), "scale": Vector3(0.958337, 1.064205, 0.975552)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.169165, 0.200242, 0.038001, 0.964283), "pos": Vector3(-0.000537, -0.000363, -0.017620), "scale": Vector3(0.945218, 1.012967, 1.038807)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.243756, 0.318704, 0.002975, 0.915971), "pos": Vector3(-0.000454, 0.000103, -0.011800), "scale": Vector3(0.935752, 0.959335, 1.099872)},
	"DEF-lip.B.L": {"rot": Quaternion(0.746774, -0.291828, -0.535048, 0.266250), "pos": Vector3(0.008148, -0.033653, -0.085307), "scale": Vector3(1.018657, 1.128906, 0.858236)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.092498, 0.162934, -0.027175, 0.981916), "pos": Vector3(0.000501, -0.000505, -0.011045), "scale": Vector3(1.055242, 1.025727, 0.928165)},
	"DEF-lip.B.R": {"rot": Quaternion(0.751770, 0.295537, 0.527301, 0.263540), "pos": Vector3(0.008148, -0.033653, -0.085307), "scale": Vector3(0.952835, 1.074955, 0.973404)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.081745, -0.160622, 0.032162, 0.983099), "pos": Vector3(0.000551, 0.000910, -0.011022), "scale": Vector3(0.980917, 0.987203, 1.022945)},
	"DEF-lip.T.L": {"rot": Quaternion(0.698735, -0.236077, -0.507851, 0.445112), "pos": Vector3(0.007411, -0.043730, -0.078750), "scale": Vector3(1.023684, 1.077351, 0.908119)},
	"DEF-lip.T.L.001": {"rot": Quaternion(0.008651, 0.195843, 0.083283, 0.977054), "pos": Vector3(0.000383, -0.001137, -0.011793), "scale": Vector3(1.028057, 1.022497, 0.955568)},
	"DEF-lip.T.R": {"rot": Quaternion(0.704423, 0.242073, 0.499577, 0.442280), "pos": Vector3(0.007411, -0.043730, -0.078750), "scale": Vector3(0.956815, 1.120874, 0.925054)},
	"DEF-lip.T.R.001": {"rot": Quaternion(-0.005438, -0.195313, -0.076173, 0.977763), "pos": Vector3(0.000490, 0.000686, -0.011838), "scale": Vector3(1.012824, 0.986285, 0.998643)},
	"DEF-nose": {"rot": Quaternion(0.980869, -0.000217, -0.001479, 0.194665), "pos": Vector3(0.003313, 0.114774, -0.032652), "scale": Vector3(0.956908, 1.068286, 0.972166)},
	"DEF-nose.001": {"rot": Quaternion(-0.146462, -0.002152, 0.001061, 0.989213), "pos": Vector3(0.001727, 0.001205, -0.015570), "scale": Vector3(0.999009, 1.041158, 0.955553)},
	"DEF-nose.002": {"rot": Quaternion(0.001755, 0.868891, 0.494997, -0.001956), "pos": Vector3(0.000122, 0.012598, -0.020256), "scale": Vector3(0.964864, 0.913556, 1.114241)},
	"DEF-nose.003": {"rot": Quaternion(0.261148, -0.004870, -0.000565, 0.965286), "pos": Vector3(0.000717, 0.000500, -0.011130), "scale": Vector3(0.997365, 0.966280, 1.036104)},
	"DEF-nose.004": {"rot": Quaternion(0.997609, 0.000113, -0.000042, 0.069107), "pos": Vector3(0.007937, 0.116399, 0.013035), "scale": Vector3(1.101938, 1.175679, 0.772569)},
	"DEF-nose.L": {"rot": Quaternion(-0.013903, 0.008959, 0.176811, 0.984106), "pos": Vector3(0.000693, -0.005091, -0.028306), "scale": Vector3(1.045875, 1.071031, 0.893847)},
	"DEF-nose.L.001": {"rot": Quaternion(0.197724, -0.278171, 0.091595, 0.935487), "pos": Vector3(-0.011673, -0.001693, -0.000505), "scale": Vector3(1.012448, 0.902322, 1.081523)},
	"DEF-nose.R": {"rot": Quaternion(-0.002500, 0.008694, -0.178043, 0.983981), "pos": Vector3(-0.005129, 0.000307, -0.028350), "scale": Vector3(1.023807, 1.095629, 0.890199)},
	"DEF-nose.R.001": {"rot": Quaternion(0.204082, 0.278883, -0.093818, 0.933688), "pos": Vector3(0.011556, 0.000498, 0.000565), "scale": Vector3(0.917896, 1.016089, 1.064569)},
	"DEF-palm.01.L": {"rot": Quaternion(-0.011534, -0.000927, 0.003308, 0.999928), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(0.998868, 1.009167, 0.993252)},
	"DEF-palm.01.R": {"rot": Quaternion(-0.000070, -0.001794, 0.000302, 0.999998), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(0.999715, 1.000021, 1.000287)},
	"DEF-palm.02.L": {"rot": Quaternion(-0.000350, -0.001264, -0.004450, 0.999989), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.002409, 0.998199, 0.999589)},
	"DEF-palm.02.R": {"rot": Quaternion(0.008629, -0.001598, 0.000159, 0.999961), "pos": Vector3(0.000000, 0.000000, -0.000000), "scale": Vector3(0.999718, 0.995960, 1.004965)},
	"DEF-palm.03.L": {"rot": Quaternion(-0.003828, -0.000389, 0.001053, 0.999992), "pos": Vector3(-0.000000, 0.000000, 0.000000), "scale": Vector3(0.999497, 1.002675, 0.997969)},
	"DEF-palm.03.R": {"rot": Quaternion(0.009722, -0.000900, 0.000948, 0.999952), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(0.999981, 0.995322, 1.005507)},
	"DEF-palm.04.L": {"rot": Quaternion(0.003044, -0.002540, -0.013272, 0.999904), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.008381, 0.992199, 1.001169)},
	"DEF-palm.04.R": {"rot": Quaternion(0.012143, -0.000321, 0.001783, 0.999925), "pos": Vector3(0.000000, -0.000000, -0.000000), "scale": Vector3(1.000152, 0.994477, 1.006646)},
	"DEF-pelvis.L": {"rot": Quaternion(-0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-pelvis.R": {"rot": Quaternion(-0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shin.L": {"rot": Quaternion(0.841694, 0.057516, 0.139597, 0.518417), "pos": Vector3(-0.040568, -0.004383, -0.223984), "scale": Vector3(1.138891, 1.427328, 0.648510)},
	"DEF-shin.L.001": {"rot": Quaternion(-0.035814, 0.009752, 0.022123, 0.999066), "pos": Vector3(0.006575, 0.011753, -0.305329), "scale": Vector3(1.151727, 1.071442, 0.996692)},
	"DEF-shin.R": {"rot": Quaternion(0.793924, -0.110248, -0.075588, 0.593141), "pos": Vector3(0.041666, 0.012587, -0.222091), "scale": Vector3(1.355622, 1.674898, 0.424786)},
	"DEF-shin.R.001": {"rot": Quaternion(0.057663, -0.065947, -0.018193, 0.995989), "pos": Vector3(-0.008927, -0.004061, -0.304895), "scale": Vector3(1.159832, 1.107424, 0.994818)},
	"DEF-shoulder.L": {"rot": Quaternion(0.000000, -0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shoulder.R": {"rot": Quaternion(-0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine": {"rot": Quaternion(0.535527, -0.487502, 0.485590, -0.489647), "pos": Vector3(0.126956, -0.028345, 0.424825), "scale": Vector3(1.951868, 1.218348, 1.218217)},
	"DEF-spine.001": {"rot": Quaternion(-0.079893, -0.026026, 0.005321, 0.996449), "pos": Vector3(0.000000, -0.000000, -0.151457), "scale": Vector3(0.518420, 0.537289, 0.710942)},
	"DEF-spine.002": {"rot": Quaternion(-0.341717, -0.068382, 0.024159, 0.937000), "pos": Vector3(-0.003010, 0.000017, -0.094814), "scale": Vector3(0.614600, 0.687335, 0.657774)},
	"DEF-spine.003": {"rot": Quaternion(-0.003349, 0.072916, 0.000904, 0.997332), "pos": Vector3(-0.006960, -0.014825, -0.111873), "scale": Vector3(1.849728, 2.107724, 1.974623)},
	"DEF-spine.004": {"rot": Quaternion(0.242505, 0.016269, -0.006018, 0.969995), "pos": Vector3(-0.003435, -0.013844, -0.107468), "scale": Vector3(0.843073, 1.046252, 1.100151)},
	"DEF-spine.005": {"rot": Quaternion(-0.011378, 0.012205, 0.556402, 0.830746), "pos": Vector3(-0.003309, -0.008753, -0.079626), "scale": Vector3(0.899991, 0.906889, 0.957702)},
	"DEF-spine.006": {"rot": Quaternion(0.080477, 0.307667, 0.529452, 0.786476), "pos": Vector3(-0.010515, -0.001095, -0.085807), "scale": Vector3(2.001973, 1.824799, 1.872869)},
	"DEF-teeth.B": {"rot": Quaternion(0.000801, -0.001007, 0.001759, 0.999998), "pos": Vector3(0.000000, 0.000000, -0.000000), "scale": Vector3(0.999774, 1.000381, 0.999881)},
	"DEF-teeth.T": {"rot": Quaternion(-0.000018, 0.000001, -0.000015, 1.000000), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(1.000003, 0.999993, 1.000004)},
	"DEF-temple.L": {"rot": Quaternion(0.994168, 0.007618, 0.092978, -0.054093), "pos": Vector3(0.078520, 0.050552, -0.044821), "scale": Vector3(1.018337, 0.991642, 0.992079)},
	"DEF-temple.R": {"rot": Quaternion(0.994314, -0.008373, -0.091704, -0.053482), "pos": Vector3(-0.083599, 0.043128, -0.060304), "scale": Vector3(0.947380, 0.997264, 1.049176)},
	"DEF-thigh.L": {"rot": Quaternion(0.659628, 0.025147, -0.371293, 0.652993), "pos": Vector3(0.101493, 0.033259, -0.048946), "scale": Vector3(0.732166, 0.817410, 0.678573)},
	"DEF-thigh.L.001": {"rot": Quaternion(0.009144, -0.014061, 0.224832, 0.974253), "pos": Vector3(-0.029297, -0.017754, -0.224610), "scale": Vector3(1.014949, 1.299595, 0.997269)},
	"DEF-thigh.R": {"rot": Quaternion(0.747527, 0.243940, 0.261000, 0.559979), "pos": Vector3(-0.062824, 0.038738, -0.054613), "scale": Vector3(0.680448, 0.834732, 0.705617)},
	"DEF-thigh.R.001": {"rot": Quaternion(-0.001835, -0.004566, -0.094847, 0.995480), "pos": Vector3(0.052596, 0.004050, -0.222059), "scale": Vector3(1.170898, 1.154246, 1.001802)},
	"DEF-thumb.01.L": {"rot": Quaternion(-0.084353, 0.147061, -0.706239, 0.687375), "pos": Vector3(-0.001757, 0.009469, -0.001599), "scale": Vector3(0.903288, 0.937978, 1.141647)},
	"DEF-thumb.01.R": {"rot": Quaternion(0.044354, -0.448788, 0.672408, 0.586932), "pos": Vector3(0.002378, 0.021932, 0.005478), "scale": Vector3(0.800344, 0.952116, 1.222338)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.034156, 0.012507, -0.014329, 0.999236), "pos": Vector3(-0.025155, -0.005899, -0.061720), "scale": Vector3(1.010567, 1.019216, 0.981280)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.132162, 0.146303, 0.158266, 0.967513), "pos": Vector3(-0.002742, 0.005574, -0.064860), "scale": Vector3(1.544105, 1.247094, 1.656267)},
	"DEF-thumb.03.L": {"rot": Quaternion(-0.096569, -0.024291, 0.014148, 0.994929), "pos": Vector3(-0.007030, -0.001789, -0.022350), "scale": Vector3(1.034337, 0.961143, 1.003385)},
	"DEF-thumb.03.R": {"rot": Quaternion(0.247875, -0.074763, 0.006066, 0.965884), "pos": Vector3(0.000335, 0.000225, -0.023565), "scale": Vector3(0.985934, 0.959617, 0.930836)},
	"DEF-toe.L": {"rot": Quaternion(-0.000014, 0.982282, -0.187407, 0.000053), "pos": Vector3(-0.000000, 0.126797, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-toe.R": {"rot": Quaternion(-0.000006, 0.982283, -0.187406, 0.000052), "pos": Vector3(0.000000, 0.126797, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-tongue": {"rot": Quaternion(0.925382, 0.001076, 0.000399, 0.379033), "pos": Vector3(0.008025, -0.023260, -0.074987), "scale": Vector3(1.000032, 1.040146, 0.958224)},
	"DEF-tongue.001": {"rot": Quaternion(-0.179311, -0.002066, 0.001213, 0.983790), "pos": Vector3(-0.000962, 0.000042, -0.014162), "scale": Vector3(0.999951, 1.000665, 0.999421)},
	"DEF-tongue.002": {"rot": Quaternion(-0.355349, -0.000222, 0.000439, 0.934734), "pos": Vector3(-0.000675, -0.000148, -0.018841), "scale": Vector3(0.999993, 1.000821, 0.999638)},
	"DEF-upper_arm.L": {"rot": Quaternion(-0.177498, -0.640063, -0.411291, 0.624222), "pos": Vector3(-0.000850, -0.030623, -0.102893), "scale": Vector3(0.956267, 1.030094, 0.703321)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(-0.000642, 0.001375, -0.047105, 0.998889), "pos": Vector3(0.000744, 0.000214, -0.111982), "scale": Vector3(1.218877, 1.206701, 0.999978)},
	"DEF-upper_arm.R": {"rot": Quaternion(0.775469, -0.276290, -0.436039, -0.363568), "pos": Vector3(0.000833, -0.030633, -0.102895), "scale": Vector3(0.915573, 0.971896, 0.779870)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(-0.001670, 0.001942, -0.172776, 0.984958), "pos": Vector3(0.002667, 0.000931, -0.111937), "scale": Vector3(1.233532, 1.191883, 0.999873)},
	"MCH-eye.L": {"rot": Quaternion(0.002848, 0.024462, -0.003327, 0.999691), "pos": Vector3(0.001523, -0.003933, 0.036142), "scale": Vector3(0.996328, 0.999565, 1.004570)},
	"MCH-eye.R": {"rot": Quaternion(0.001946, -0.020078, -0.005776, 0.999780), "pos": Vector3(0.002139, -0.003538, 0.036149), "scale": Vector3(1.002910, 1.000289, 0.996550)},
	"MCH-jaw_master_bottom": {"rot": Quaternion(0.958392, -0.001397, -0.002033, 0.285446), "pos": Vector3(0.001131, 0.037895, -0.010406), "scale": Vector3(1.000101, 1.087740, 0.903684)},
	"MCH-jaw_master_top": {"rot": Quaternion(0.958391, -0.001397, -0.002033, 0.285446), "pos": Vector3(0.001131, 0.037895, -0.010406), "scale": Vector3(1.000101, 1.087740, 0.903684)},
	"MCH-spine": {"rot": Quaternion(-0.785878, -0.007825, 0.007452, 0.618287), "pos": Vector3(0.000095, -0.018191, 0.067922), "scale": Vector3(1.419834, 1.141834, 1.141985)},
	"MCH-spine.001": {"rot": Quaternion(-0.000470, -0.010859, -0.001560, 0.999940), "pos": Vector3(0.000094, 0.181552, 0.058435), "scale": Vector3(1.420048, 1.141831, 1.141830)},
	"MCH-spine.002": {"rot": Quaternion(0.039158, -0.006865, -0.012236, 0.999135), "pos": Vector3(0.005973, 0.129433, 0.068370), "scale": Vector3(1.096603, 1.047113, 1.047114)},
	"MCH-spine.003": {"rot": Quaternion(-0.610975, -0.013104, -0.004976, 0.791526), "pos": Vector3(0.005974, -0.005249, -0.092038), "scale": Vector3(1.096557, 1.047141, 1.047128)},
	"MCH-thigh_tweak.L": {"rot": Quaternion(0.630383, -0.144021, -0.380191, 0.661309), "pos": Vector3(0.087145, 0.042504, -0.033980), "scale": Vector3(0.651179, 0.742911, 0.655370)},
	"MCH-thigh_tweak.R": {"rot": Quaternion(0.640780, 0.159328, 0.421656, 0.621468), "pos": Vector3(-0.081699, 0.019084, -0.062250), "scale": Vector3(0.682714, 0.744921, 0.620043)},
	"MCH-torso.parent": {"rot": Quaternion(0.029712, -0.659779, 0.009832, 0.750808), "pos": Vector3(-0.051381, 1.066000, 0.032982), "scale": Vector3(0.934307, 0.934307, 0.934307)},
	"ORG-breast.L": {"rot": Quaternion(-0.024189, 0.914025, -0.404927, 0.002727), "pos": Vector3(0.080584, -0.046919, -0.099352), "scale": Vector3(1.533565, 1.813103, 1.347387)},
	"ORG-breast.R": {"rot": Quaternion(0.024188, 0.914025, -0.404927, -0.002727), "pos": Vector3(-0.080563, -0.046908, -0.099342), "scale": Vector3(1.533580, 1.813103, 1.347375)},
	"ORG-ear.L": {"rot": Quaternion(0.012287, -0.073096, 0.098182, 0.992404), "pos": Vector3(0.076158, 0.032829, 0.013175), "scale": Vector3(1.035142, 0.981409, 0.982520)},
	"ORG-ear.R": {"rot": Quaternion(0.012048, 0.070502, -0.098011, 0.992612), "pos": Vector3(-0.071583, 0.026064, -0.000935), "scale": Vector3(0.951789, 1.013922, 1.032514)},
	"ORG-eye.L": {"rot": Quaternion(0.000683, 0.001790, -0.003289, 0.999993), "pos": Vector3(0.001523, -0.003933, 0.036142), "scale": Vector3(0.999337, 1.000495, 1.000273)},
	"ORG-eye.R": {"rot": Quaternion(-0.000535, 0.003118, -0.005767, 0.999978), "pos": Vector3(0.002139, -0.003538, 0.036149), "scale": Vector3(0.998792, 1.001296, 1.000229)},
	"ORG-face": {"rot": Quaternion(-0.028669, -0.008268, 0.001295, 0.999554), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.001909, 1.010286, 0.988622)},
	"ORG-jaw_master": {"rot": Quaternion(-0.003639, 0.005486, -0.000435, 0.999978), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.001324, 1.000367, 0.998663)},
	"ORG-nose_master": {"rot": Quaternion(-0.000601, -0.706513, 0.707700, -0.000301), "pos": Vector3(0.007324, 0.110866, 0.010040), "scale": Vector3(1.000101, 0.999780, 1.000132)},
	"ORG-palm.01.L": {"rot": Quaternion(-0.003986, 0.090907, -0.714093, 0.694112), "pos": Vector3(0.003559, 0.010977, -0.016993), "scale": Vector3(1.003540, 1.047985, 0.962368)},
	"ORG-palm.01.R": {"rot": Quaternion(0.068574, -0.045259, 0.730650, 0.677791), "pos": Vector3(-0.005024, 0.012038, -0.017175), "scale": Vector3(0.983048, 1.024236, 1.023883)},
	"ORG-palm.02.L": {"rot": Quaternion(-0.021129, 0.012454, -0.715117, 0.698574), "pos": Vector3(0.000239, 0.000634, -0.017836), "scale": Vector3(1.034612, 0.990727, 0.989353)},
	"ORG-palm.02.R": {"rot": Quaternion(0.050103, 0.033576, 0.737993, 0.672107), "pos": Vector3(-0.003238, 0.002152, -0.018897), "scale": Vector3(1.007546, 0.974013, 1.048436)},
	"ORG-palm.03.L": {"rot": Quaternion(-0.040825, -0.032276, -0.680386, 0.731004), "pos": Vector3(-0.001706, -0.008950, -0.016652), "scale": Vector3(1.008652, 1.019463, 0.986996)},
	"ORG-palm.03.R": {"rot": Quaternion(0.025059, 0.078887, 0.705037, 0.704324), "pos": Vector3(-0.002391, -0.007535, -0.018153), "scale": Vector3(1.014857, 0.966005, 1.048790)},
	"ORG-palm.04.L": {"rot": Quaternion(-0.051710, -0.057292, -0.712632, 0.697280), "pos": Vector3(-0.002945, -0.018117, -0.014540), "scale": Vector3(1.071915, 0.954518, 0.985286)},
	"ORG-palm.04.R": {"rot": Quaternion(0.017731, 0.101960, 0.742245, 0.662089), "pos": Vector3(-0.002044, -0.017081, -0.016262), "scale": Vector3(1.036500, 0.942460, 1.049041)},
	"ORG-pelvis.L": {"rot": Quaternion(-0.126373, -0.250025, 0.928049, 0.245444), "pos": Vector3(-0.000000, 0.000000, 0.000000), "scale": Vector3(1.000822, 0.999714, 0.999463)},
	"ORG-pelvis.R": {"rot": Quaternion(0.126373, -0.250025, 0.928049, -0.245444), "pos": Vector3(-0.000000, 0.000000, 0.000000), "scale": Vector3(0.999177, 1.000292, 1.000531)},
	"ORG-shoulder.L": {"rot": Quaternion(-0.424921, -0.565192, 0.424921, 0.565192), "pos": Vector3(0.027729, 0.001417, -0.113552), "scale": Vector3(1.000007, 0.999992, 1.000000)},
	"ORG-shoulder.R": {"rot": Quaternion(-0.424921, 0.565192, -0.424921, 0.565192), "pos": Vector3(-0.052242, -0.023854, -0.154680), "scale": Vector3(1.000007, 0.999991, 1.000000)},
	"ORG-spine": {"rot": Quaternion(-0.000000, -0.000000, -0.000000, 1.000000), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-spine.003": {"rot": Quaternion(0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-spine.004": {"rot": Quaternion(0.239344, 0.012304, -0.006227, 0.970837), "pos": Vector3(0.000177, -0.001267, -0.103720), "scale": Vector3(0.863861, 0.947357, 1.204988)},
	"ORG-spine.005": {"rot": Quaternion(-0.011929, 0.007388, 0.555996, 0.831066), "pos": Vector3(0.000104, 0.000004, -0.080100), "scale": Vector3(0.905206, 0.906329, 0.950102)},
	"ORG-spine.006": {"rot": Quaternion(0.085227, 0.315833, 0.528804, 0.783169), "pos": Vector3(-0.000512, -0.000326, -0.086378), "scale": Vector3(2.047578, 1.950502, 1.704555)},
	"ORG-teeth.B": {"rot": Quaternion(0.879780, 0.001093, -0.000105, 0.475380), "pos": Vector3(0.008709, -0.028043, -0.081599), "scale": Vector3(1.000032, 1.036825, 0.961733)},
	"ORG-teeth.T": {"rot": Quaternion(-0.707700, -0.000301, -0.000601, 0.706513), "pos": Vector3(0.007868, 0.109674, 0.016207), "scale": Vector3(1.000101, 0.999780, 1.000132)},
	"breast.L.002": {"rot": Quaternion(0.118816, 0.003584, -0.132831, 0.983985), "pos": Vector3(0.000003, -0.000001, -0.059653), "scale": Vector3(0.999985, 1.000018, 0.999996)},
	"breast.L.004": {"rot": Quaternion(-0.097057, 0.202908, -0.011520, 0.974308), "pos": Vector3(0.000013, 0.000000, -0.131120), "scale": Vector3(1.196809, 1.300368, 1.206038)},
	"breast.R.002": {"rot": Quaternion(0.118815, -0.003584, 0.132827, 0.983985), "pos": Vector3(0.000004, 0.000000, -0.059653), "scale": Vector3(1.000014, 0.999983, 1.000003)},
	"breast.R.004": {"rot": Quaternion(-0.097057, -0.202908, 0.011520, 0.974308), "pos": Vector3(0.000012, -0.000001, -0.131120), "scale": Vector3(1.196650, 1.300367, 1.206198)},
	"eye_master.L": {"rot": Quaternion(-0.021985, -0.706329, 0.707076, -0.025682), "pos": Vector3(0.033860, 0.097658, -0.028070), "scale": Vector3(0.528166, 0.566294, 0.573251)},
	"eye_master.R": {"rot": Quaternion(0.020821, -0.705935, 0.707528, 0.025014), "pos": Vector3(-0.028882, 0.094973, -0.034034), "scale": Vector3(0.506799, 0.571057, 0.564696)},
	"jaw_master": {"rot": Quaternion(0.958392, -0.001397, -0.002033, 0.285446), "pos": Vector3(0.001131, 0.037895, -0.010406), "scale": Vector3(1.000101, 1.087740, 0.903684)},
	"spine_fk": {"rot": Quaternion(0.902278, 0.000058, -0.000086, 0.431156), "pos": Vector3(-0.000001, -0.016493, 0.000000), "scale": Vector3(1.036265, 1.000019, 0.999981)},
	"spine_fk.001": {"rot": Quaternion(0.785634, -0.000000, -0.000000, 0.618692), "pos": Vector3(0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"spine_fk.002": {"rot": Quaternion(0.641567, 0.000000, -0.000000, 0.767067), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"spine_fk.003": {"rot": Quaternion(0.579213, 0.000002, -0.000001, 0.815176), "pos": Vector3(-0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 0.999988, 1.000012)},
	"thigh_tweak.L": {"rot": Quaternion(0.007431, 0.002671, -0.099960, 0.994960), "pos": Vector3(0.031106, -0.011753, -0.008188), "scale": Vector3(1.167135, 1.095236, 0.999391)},
	"thigh_tweak.R": {"rot": Quaternion(0.008390, 0.011813, -0.112089, 0.993593), "pos": Vector3(0.041207, -0.003227, 0.003070), "scale": Vector3(1.106091, 1.162444, 0.995216)},
	"torso": {"rot": Quaternion(0.381290, 0.000539, 0.057397, 0.922672), "pos": Vector3(0.027210, -0.664095, -0.035072), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"tweak_spine": {"rot": Quaternion(0.000000, -0.000009, -0.000015, 1.000000), "pos": Vector3(0.000071, 0.000001, 0.151457), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"tweak_spine.003": {"rot": Quaternion(-0.000000, -0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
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
const MALE_BASE_POSE := {
	"DEF-breast.L": {"rot": Quaternion(0.330025, 0.386790, 0.577057, 0.639126), "pos": Vector3(0.479251, 0.081267, -1.202700), "scale": Vector3(1.033535, 1.034094, 1.034022)},
	"DEF-breast.R": {"rot": Quaternion(0.339079, 0.386790, 0.571784, 0.639126), "pos": Vector3(0.307891, 0.244482, -1.226583), "scale": Vector3(1.033583, 1.034094, 1.033974)},
	"DEF-brow.B.L": {"rot": Quaternion(0.059706, 0.936462, 0.321197, -0.127695), "pos": Vector3(-0.601512, -1.127090, 0.081715), "scale": Vector3(1.033885, 1.033874, 1.033885)},
	"DEF-brow.B.L.001": {"rot": Quaternion(-0.251231, 0.004436, 0.019276, 0.967725), "pos": Vector3(-0.000001, 0.026927, 0.000000), "scale": Vector3(0.999996, 1.000007, 0.999998)},
	"DEF-brow.B.L.002": {"rot": Quaternion(-0.304004, 0.009492, 0.060796, 0.950682), "pos": Vector3(0.000000, 0.025907, 0.000000), "scale": Vector3(1.000005, 0.999986, 1.000008)},
	"DEF-brow.B.L.003": {"rot": Quaternion(-0.206722, 0.003956, 0.071053, 0.975808), "pos": Vector3(0.000000, 0.015337, 0.000000), "scale": Vector3(0.999999, 1.000002, 1.000000)},
	"DEF-brow.B.L.004": {"rot": Quaternion(0.294987, 0.156075, 0.845012, -0.417825), "pos": Vector3(-0.572691, -1.110376, 0.148576), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-brow.B.R": {"rot": Quaternion(-0.235731, -0.000817, -0.030071, 0.971353), "pos": Vector3(-0.576678, -1.145576, 0.273727), "scale": Vector3(1.033887, 1.033870, 1.033887)},
	"DEF-brow.B.R.001": {"rot": Quaternion(-0.251221, -0.004434, -0.019267, 0.967728), "pos": Vector3(0.000000, 0.026927, 0.000001), "scale": Vector3(0.999994, 1.000008, 0.999997)},
	"DEF-brow.B.R.002": {"rot": Quaternion(-0.304013, -0.009494, -0.060808, 0.950678), "pos": Vector3(0.000000, 0.025907, 0.000000), "scale": Vector3(1.000002, 0.999990, 1.000009)},
	"DEF-brow.B.R.003": {"rot": Quaternion(-0.206717, -0.003955, -0.071043, 0.975810), "pos": Vector3(0.000001, 0.015337, 0.000000), "scale": Vector3(1.000004, 0.999990, 1.000006)},
	"DEF-brow.B.R.004": {"rot": Quaternion(0.857073, 0.364534, 0.223036, -0.287744), "pos": Vector3(-0.565248, -1.115916, 0.206126), "scale": Vector3(1.033879, 1.033883, 1.033879)},
	"DEF-brow.T.L": {"rot": Quaternion(-0.137351, 0.358907, 0.369857, 0.845888), "pos": Vector3(-0.590899, -1.157555, 0.074619), "scale": Vector3(1.033882, 1.033880, 1.033882)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.504988, 0.502247, -0.087452, 0.696482), "pos": Vector3(-0.633650, -1.116906, 0.076573), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.230457, 0.001448, 0.250761, 0.940216), "pos": Vector3(-0.000001, 0.068701, 0.000000), "scale": Vector3(1.000001, 0.999997, 1.000002)},
	"DEF-brow.T.L.003": {"rot": Quaternion(0.916219, 0.280867, -0.093276, 0.270105), "pos": Vector3(-0.569097, -1.089293, 0.152155), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-brow.T.R": {"rot": Quaternion(-0.313493, 0.867878, 0.263219, 0.281470), "pos": Vector3(-0.565361, -1.176562, 0.272072), "scale": Vector3(1.033881, 1.033880, 1.033882)},
	"DEF-brow.T.R.001": {"rot": Quaternion(0.069588, 0.799727, -0.443523, 0.398599), "pos": Vector3(-0.606224, -1.137319, 0.288623), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.230460, -0.001449, -0.250760, 0.940216), "pos": Vector3(0.000000, 0.068700, 0.000000), "scale": Vector3(1.000001, 0.999997, 1.000001)},
	"DEF-brow.T.R.003": {"rot": Quaternion(-0.001788, -0.389601, 0.890777, -0.233932), "pos": Vector3(-0.562161, -1.094455, 0.205778), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-cheek.B.L": {"rot": Quaternion(-0.649683, 0.051600, 0.445121, 0.614098), "pos": Vector3(-0.495179, -1.184716, 0.131516), "scale": Vector3(1.033880, 1.033882, 1.033880)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.666128, 0.000001, 0.080984, 0.741427), "pos": Vector3(0.000000, 0.085693, 0.000000), "scale": Vector3(1.000000, 1.000002, 0.999998)},
	"DEF-cheek.B.R": {"rot": Quaternion(-0.351584, 0.551113, 0.756600, 0.014831), "pos": Vector3(-0.487766, -1.190232, 0.188829), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.666128, 0.000000, -0.080985, 0.741428), "pos": Vector3(0.000000, 0.085693, -0.000001), "scale": Vector3(0.999998, 1.000002, 0.999999)},
	"DEF-cheek.T.L": {"rot": Quaternion(0.283635, 0.073099, -0.693199, 0.658546), "pos": Vector3(-0.590899, -1.157555, 0.074619), "scale": Vector3(1.033880, 1.033883, 1.033880)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.371600, -0.000001, 0.522112, 0.767667), "pos": Vector3(0.000001, 0.058251, -0.000001), "scale": Vector3(0.999999, 1.000001, 1.000000)},
	"DEF-cheek.T.R": {"rot": Quaternion(0.655091, 0.686440, -0.305945, -0.077803), "pos": Vector3(-0.565361, -1.176562, 0.272072), "scale": Vector3(1.033879, 1.033885, 1.033879)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.371602, -0.000001, -0.522112, 0.767666), "pos": Vector3(-0.000001, 0.058252, 0.000000), "scale": Vector3(0.999998, 1.000002, 1.000000)},
	"DEF-chin": {"rot": Quaternion(0.594728, -0.168579, 0.731728, -0.287148), "pos": Vector3(-0.462462, 1.102626, 0.605083), "scale": Vector3(1.033874, 1.033894, 1.033875)},
	"DEF-chin.001": {"rot": Quaternion(-0.505840, 0.000000, -0.000001, 0.862627), "pos": Vector3(0.000000, 0.018714, 0.000000), "scale": Vector3(1.000010, 0.999995, 0.999995)},
	"DEF-chin.L": {"rot": Quaternion(-0.526525, -0.000001, 0.288905, 0.799566), "pos": Vector3(0.000000, 0.069996, 0.000000), "scale": Vector3(0.999999, 1.000001, 1.000000)},
	"DEF-chin.R": {"rot": Quaternion(-0.526525, 0.000001, -0.288905, 0.799566), "pos": Vector3(0.000001, 0.069994, 0.000001), "scale": Vector3(0.999999, 1.000000, 1.000000)},
	"DEF-ear.L": {"rot": Quaternion(-0.251387, 0.656247, 0.342601, 0.623514), "pos": Vector3(-0.513398, -1.303836, 0.178224), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-ear.L.001": {"rot": Quaternion(-0.585794, 0.411780, 0.468292, 0.517673), "pos": Vector3(-0.542516, -1.279268, 0.183461), "scale": Vector3(1.033882, 1.033880, 1.033882)},
	"DEF-ear.L.002": {"rot": Quaternion(0.866041, 0.198630, -0.448385, -0.097316), "pos": Vector3(-0.566401, -1.282352, 0.178007), "scale": Vector3(1.033880, 1.033884, 1.033880)},
	"DEF-ear.L.003": {"rot": Quaternion(-0.517760, -0.000001, -0.192017, 0.833699), "pos": Vector3(0.000000, 0.033813, 0.000000), "scale": Vector3(1.000001, 1.000001, 0.999998)},
	"DEF-ear.L.004": {"rot": Quaternion(0.397461, 0.759547, -0.032685, 0.513853), "pos": Vector3(-0.528519, -1.320014, 0.169710), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-ear.R": {"rot": Quaternion(-0.170805, 0.718525, 0.256472, 0.623514), "pos": Vector3(-0.697522, -1.143194, 0.149318), "scale": Vector3(1.033881, 1.033882, 1.033881)},
	"DEF-ear.R.001": {"rot": Quaternion(-0.284619, 0.572644, 0.623063, 0.450403), "pos": Vector3(-0.719262, -1.112041, 0.155301), "scale": Vector3(1.033880, 1.033883, 1.033881)},
	"DEF-ear.R.002": {"rot": Quaternion(-0.332499, 0.057477, 0.939440, -0.059944), "pos": Vector3(-0.741169, -1.110521, 0.166591), "scale": Vector3(1.033881, 1.033882, 1.033881)},
	"DEF-ear.R.003": {"rot": Quaternion(-0.517758, 0.000000, 0.192015, 0.833701), "pos": Vector3(0.000000, 0.033812, 0.000000), "scale": Vector3(1.000001, 0.999998, 1.000000)},
	"DEF-ear.R.004": {"rot": Quaternion(0.108493, 0.628587, -0.449532, 0.625323), "pos": Vector3(-0.714097, -1.156772, 0.159508), "scale": Vector3(1.033881, 1.033882, 1.033881)},
	"DEF-eye.L": {"rot": Quaternion(0.219674, 0.293736, 0.690430, 0.623513), "pos": Vector3(0.660480, 0.062530, -1.197904), "scale": Vector3(1.033882, 1.033881, 1.033882)},
	"DEF-eye.R": {"rot": Quaternion(0.215683, 0.296589, 0.690468, 0.623514), "pos": Vector3(0.538299, 0.179564, -1.205242), "scale": Vector3(1.033882, 1.033882, 1.033881)},
	"DEF-eye_iris.L": {"rot": Quaternion(-0.000001, 0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000001, 0.043891, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_iris.R": {"rot": Quaternion(-0.000001, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000001, 0.043890, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-eye_master.L": {"rot": Quaternion(0.217683, 0.313889, 0.682143, 0.623514), "pos": Vector3(0.660163, 0.034164, -1.199223), "scale": Vector3(1.033880, 1.033881, 1.033881)},
	"DEF-eye_master.R": {"rot": Quaternion(0.217683, 0.313889, 0.682142, 0.623514), "pos": Vector3(0.539357, 0.143097, -1.209643), "scale": Vector3(1.033880, 1.033881, 1.033881)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.092475, -0.008240, -0.047184, 0.994562), "pos": Vector3(0.004651, 0.065380, -0.006364), "scale": Vector3(0.995891, 0.996725, 1.007421)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.125483, 0.012671, 0.042809, 0.991091), "pos": Vector3(-0.006596, 0.061579, 0.003613), "scale": Vector3(1.008166, 1.008299, 0.983384)},
	"DEF-f_index.02.L": {"rot": Quaternion(0.068103, 0.001967, -0.014956, 0.997564), "pos": Vector3(0.001716, 0.048381, -0.000431), "scale": Vector3(0.997506, 1.000137, 1.002351)},
	"DEF-f_index.02.R": {"rot": Quaternion(-0.096178, -0.004815, 0.014553, 0.995246), "pos": Vector3(-0.003691, 0.048233, 0.002022), "scale": Vector3(0.995989, 0.989606, 1.014247)},
	"DEF-f_index.03.L": {"rot": Quaternion(0.187960, 0.009033, 0.007150, 0.982109), "pos": Vector3(0.001070, 0.026745, -0.000205), "scale": Vector3(1.000516, 0.994090, 1.005361)},
	"DEF-f_index.03.R": {"rot": Quaternion(0.023350, -0.007390, -0.008880, 0.999661), "pos": Vector3(-0.002189, 0.026656, 0.000981), "scale": Vector3(1.003516, 1.000688, 0.995782)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.027642, -0.070525, 0.051991, 0.995771), "pos": Vector3(0.004795, 0.070810, -0.005605), "scale": Vector3(1.006612, 0.997073, 0.996362)},
	"DEF-f_middle.01.R": {"rot": Quaternion(0.061475, 0.071417, -0.058935, 0.993804), "pos": Vector3(-0.007491, 0.070300, 0.003478), "scale": Vector3(1.000649, 1.003741, 0.995649)},
	"DEF-f_middle.02.L": {"rot": Quaternion(0.085000, 0.026117, -0.026355, 0.995690), "pos": Vector3(0.001848, 0.057618, -0.000827), "scale": Vector3(0.992753, 0.999763, 1.007431)},
	"DEF-f_middle.02.R": {"rot": Quaternion(-0.079686, -0.030586, 0.021967, 0.996109), "pos": Vector3(-0.004798, 0.057429, 0.001740), "scale": Vector3(0.996069, 0.997726, 1.006178)},
	"DEF-f_middle.03.L": {"rot": Quaternion(0.178342, -0.025701, 0.008494, 0.983596), "pos": Vector3(0.000940, 0.024140, -0.000238), "scale": Vector3(1.003818, 0.991378, 1.004749)},
	"DEF-f_middle.03.R": {"rot": Quaternion(0.013996, 0.027129, -0.004390, 0.999524), "pos": Vector3(-0.002080, 0.024058, 0.000781), "scale": Vector3(0.998996, 1.000140, 1.000862)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(-0.004013, -0.067076, 0.142276, 0.987544), "pos": Vector3(0.003796, 0.071008, -0.004507), "scale": Vector3(1.002478, 1.002982, 0.994596)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(0.030042, 0.064404, -0.149931, 0.986139), "pos": Vector3(-0.004724, 0.074566, 0.001199), "scale": Vector3(0.980762, 1.021747, 0.997121)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(0.075689, -0.031277, 0.048915, 0.995440), "pos": Vector3(0.001434, 0.042626, -0.000516), "scale": Vector3(1.010898, 0.988821, 1.000159)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(-0.088599, 0.039129, -0.040961, 0.994455), "pos": Vector3(-0.003579, 0.042505, 0.000951), "scale": Vector3(1.009174, 0.979461, 1.011072)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(0.169727, -0.031211, 0.020610, 0.984781), "pos": Vector3(0.000677, 0.018895, -0.000312), "scale": Vector3(1.005955, 0.985307, 1.008578)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(0.005253, 0.034093, -0.016161, 0.999274), "pos": Vector3(-0.001600, 0.018836, 0.000266), "scale": Vector3(1.002275, 0.994780, 1.002940)},
	"DEF-f_ring.01.L": {"rot": Quaternion(0.004853, -0.009593, 0.115356, 0.993266), "pos": Vector3(0.003855, 0.071542, -0.005429), "scale": Vector3(1.004900, 0.998887, 0.996273)},
	"DEF-f_ring.01.R": {"rot": Quaternion(0.039105, 0.008204, -0.120429, 0.991918), "pos": Vector3(-0.006711, 0.073492, 0.001772), "scale": Vector3(0.995454, 1.008794, 0.995749)},
	"DEF-f_ring.02.L": {"rot": Quaternion(0.075872, -0.000845, 0.006828, 0.997094), "pos": Vector3(0.001884, 0.057923, -0.000776), "scale": Vector3(1.001057, 0.995144, 1.003778)},
	"DEF-f_ring.02.R": {"rot": Quaternion(-0.088769, 0.001725, -0.005712, 0.996034), "pos": Vector3(-0.004857, 0.057739, 0.001665), "scale": Vector3(1.001936, 0.988460, 1.009495)},
	"DEF-f_ring.03.L": {"rot": Quaternion(0.179197, -0.061962, 0.016152, 0.981727), "pos": Vector3(0.000860, 0.022833, -0.000299), "scale": Vector3(1.008356, 0.986688, 1.004822)},
	"DEF-f_ring.03.R": {"rot": Quaternion(0.015060, 0.063942, -0.006527, 0.997819), "pos": Vector3(-0.001990, 0.022754, 0.000582), "scale": Vector3(0.996886, 0.998996, 1.004108)},
	"DEF-foot.L": {"rot": Quaternion(-0.386581, 0.169744, 0.011533, 0.906426), "pos": Vector3(-0.009659, 0.263856, 0.043889), "scale": Vector3(0.854864, 1.000000, 1.000000)},
	"DEF-foot.R": {"rot": Quaternion(-0.351931, -0.179606, 0.053111, 0.917096), "pos": Vector3(0.007445, 0.266758, 0.029158), "scale": Vector3(0.917448, 1.000000, 1.000000)},
	"DEF-forearm.L": {"rot": Quaternion(0.565231, 0.234394, -0.166927, 0.773116), "pos": Vector3(0.001579, 0.163230, 0.005160), "scale": Vector3(1.048352, 0.972759, 1.025531)},
	"DEF-forearm.L.001": {"rot": Quaternion(0.006098, 0.086311, -0.000634, 0.996249), "pos": Vector3(-0.002635, 0.107669, -0.015474), "scale": Vector3(1.114937, 0.998827, 1.120339)},
	"DEF-forearm.R": {"rot": Quaternion(0.779070, -0.211100, 0.325822, 0.492266), "pos": Vector3(-0.009721, 0.142794, 0.011608), "scale": Vector3(1.073881, 0.890245, 1.050061)},
	"DEF-forearm.R.001": {"rot": Quaternion(-0.002157, -0.243680, 0.000647, 0.969853), "pos": Vector3(0.000143, 0.108820, 0.004220), "scale": Vector3(1.038802, 0.999704, 1.060110)},
	"DEF-forehead.L": {"rot": Quaternion(0.914577, 0.397818, -0.038841, -0.061490), "pos": Vector3(-0.601043, -1.059422, 0.158491), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.882222, 0.454662, -0.121429, 0.014906), "pos": Vector3(-0.616461, -1.063194, 0.123167), "scale": Vector3(1.033875, 1.033892, 1.033876)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.824977, 0.356007, -0.431032, 0.082967), "pos": Vector3(-0.653968, -1.094313, 0.081816), "scale": Vector3(1.033882, 1.033879, 1.033882)},
	"DEF-forehead.R": {"rot": Quaternion(0.040628, -0.077011, 0.913720, -0.396905), "pos": Vector3(-0.593938, -1.064711, 0.213423), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-forehead.R.001": {"rot": Quaternion(-0.050441, -0.156616, 0.885063, -0.435421), "pos": Vector3(-0.600038, -1.075417, 0.250136), "scale": Vector3(1.033879, 1.033885, 1.033879)},
	"DEF-forehead.R.002": {"rot": Quaternion(-0.354030, -0.205771, 0.861612, -0.299908), "pos": Vector3(-0.626653, -1.114643, 0.293009), "scale": Vector3(1.033883, 1.033878, 1.033883)},
	"DEF-hand.L": {"rot": Quaternion(-0.448053, 0.084917, 0.158013, 0.875825), "pos": Vector3(0.000037, 0.107593, -0.015189), "scale": Vector3(1.110258, 1.184978, 0.859939)},
	"DEF-hand.R": {"rot": Quaternion(-0.278835, -0.244205, -0.049671, 0.927441), "pos": Vector3(0.002284, 0.108833, 0.003842), "scale": Vector3(1.083430, 0.946214, 1.061516)},
	"DEF-jaw": {"rot": Quaternion(0.457714, 0.096460, 0.744675, -0.476080), "pos": Vector3(-0.504325, 1.130351, 0.620422), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-jaw.L": {"rot": Quaternion(-0.117309, -0.552655, -0.384282, 0.730163), "pos": Vector3(-0.620083, 1.022079, 0.652929), "scale": Vector3(1.033880, 1.033882, 1.033880)},
	"DEF-jaw.L.001": {"rot": Quaternion(-0.298707, 0.000000, 0.157657, 0.941232), "pos": Vector3(0.000001, 0.055257, 0.000000), "scale": Vector3(1.000001, 0.999999, 1.000001)},
	"DEF-jaw.R": {"rot": Quaternion(0.060778, -0.562562, -0.593059, 0.572810), "pos": Vector3(-0.592722, 1.155089, 0.487179), "scale": Vector3(1.033880, 1.033883, 1.033880)},
	"DEF-jaw.R.001": {"rot": Quaternion(-0.298707, 0.000000, -0.157656, 0.941232), "pos": Vector3(-0.000001, 0.055256, 0.000000), "scale": Vector3(1.000001, 0.999999, 1.000000)},
	"DEF-jaw_master": {"rot": Quaternion(-0.217683, -0.398011, -0.636735, 0.623514), "pos": Vector3(-0.606402, 1.088584, 0.570054), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-lid.B.L": {"rot": Quaternion(0.826952, -0.165352, 0.536921, -0.022892), "pos": Vector3(0.614791, 0.056444, -1.171669), "scale": Vector3(1.033881, 1.033882, 1.033880)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.097238, -0.016501, -0.126258, 0.987082), "pos": Vector3(0.000000, 0.012511, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.224861, -0.023277, -0.148981, 0.962653), "pos": Vector3(-0.000001, 0.016664, 0.000000), "scale": Vector3(1.000000, 0.999999, 1.000001)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.022742, -0.014687, -0.315980, 0.948380), "pos": Vector3(0.000001, 0.019080, -0.000001), "scale": Vector3(0.999993, 1.000015, 0.999993)},
	"DEF-lid.B.R": {"rot": Quaternion(-0.319554, 0.793181, -0.032143, 0.517412), "pos": Vector3(0.500417, 0.115640, -1.177332), "scale": Vector3(1.033878, 1.033887, 1.033879)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.097239, 0.016502, 0.126256, 0.987082), "pos": Vector3(-0.000001, 0.012512, 0.000000), "scale": Vector3(1.000005, 0.999991, 1.000004)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.224859, 0.023275, 0.148986, 0.962653), "pos": Vector3(0.000000, 0.016664, 0.000000), "scale": Vector3(0.999998, 1.000003, 0.999999)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.022745, 0.014688, 0.315967, 0.948384), "pos": Vector3(0.000000, 0.019080, -0.000001), "scale": Vector3(0.999999, 1.000003, 0.999998)},
	"DEF-lid.T.L": {"rot": Quaternion(0.213160, 0.878671, 0.380186, 0.194831), "pos": Vector3(0.633554, 0.002754, -1.167708), "scale": Vector3(1.033876, 1.033891, 1.033877)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.145648, 0.031516, -0.342099, 0.927772), "pos": Vector3(0.000001, 0.013586, -0.000001), "scale": Vector3(1.000002, 0.999993, 1.000005)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.158857, 0.029526, -0.159875, 0.973824), "pos": Vector3(-0.000001, 0.021752, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.244099, -0.002717, -0.303551, 0.921013), "pos": Vector3(0.000001, 0.014575, 0.000000), "scale": Vector3(0.999995, 1.000009, 0.999996)},
	"DEF-lid.T.R": {"rot": Quaternion(0.804389, 0.341058, 0.220769, 0.433472), "pos": Vector3(0.504935, 0.172091, -1.183907), "scale": Vector3(1.033872, 1.033899, 1.033872)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.145647, -0.031517, 0.342105, 0.927770), "pos": Vector3(0.000000, 0.013585, 0.000000), "scale": Vector3(0.999999, 0.999995, 1.000007)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.158856, -0.029528, 0.159885, 0.973822), "pos": Vector3(0.000000, 0.021753, 0.000000), "scale": Vector3(0.999995, 1.000007, 0.999997)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.244101, 0.002722, 0.303535, 0.921018), "pos": Vector3(-0.000001, 0.014574, 0.000001), "scale": Vector3(0.999997, 1.000002, 1.000002)},
	"DEF-lip.B.L": {"rot": Quaternion(0.867565, -0.317548, -0.154894, 0.350003), "pos": Vector3(-0.474643, 1.057938, 0.567211), "scale": Vector3(1.033881, 1.033879, 1.033882)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.087973, 0.029605, 0.163553, 0.982158), "pos": Vector3(0.000000, 0.015502, 0.000000), "scale": Vector3(0.999999, 1.000004, 0.999998)},
	"DEF-lip.B.R": {"rot": Quaternion(0.033481, 0.849830, -0.434053, -0.297095), "pos": Vector3(-0.474643, 1.057938, 0.567211), "scale": Vector3(1.033881, 1.033882, 1.033881)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.087983, -0.029606, -0.163557, 0.982157), "pos": Vector3(0.000000, 0.015502, 0.000001), "scale": Vector3(0.999999, 1.000002, 0.999999)},
	"DEF-lip.T.L": {"rot": Quaternion(0.755806, -0.360493, -0.250741, 0.485727), "pos": Vector3(-0.480565, 1.044915, 0.555784), "scale": Vector3(1.033876, 1.033891, 1.033876)},
	"DEF-lip.T.L.001": {"rot": Quaternion(-0.002942, -0.082346, 0.196989, 0.976937), "pos": Vector3(-0.000001, 0.016617, 0.000000), "scale": Vector3(1.000008, 0.999982, 1.000010)},
	"DEF-lip.T.R": {"rot": Quaternion(0.066695, 0.890927, -0.251118, -0.372480), "pos": Vector3(-0.480565, 1.044915, 0.555784), "scale": Vector3(1.033877, 1.033888, 1.033878)},
	"DEF-lip.T.R.001": {"rot": Quaternion(-0.002938, 0.082346, -0.196992, 0.976936), "pos": Vector3(0.000001, 0.016617, 0.000001), "scale": Vector3(1.000005, 0.999989, 1.000006)},
	"DEF-nose": {"rot": Quaternion(-0.567358, -0.444377, 0.605288, -0.338024), "pos": Vector3(-0.542420, -1.122168, 0.173048), "scale": Vector3(1.033875, 1.033893, 1.033875)},
	"DEF-nose.001": {"rot": Quaternion(-0.148098, 0.000000, 0.000000, 0.988973), "pos": Vector3(0.000000, 0.021988, -0.000001), "scale": Vector3(1.000010, 0.999983, 1.000008)},
	"DEF-nose.002": {"rot": Quaternion(0.609864, -0.497254, 0.434619, -0.438077), "pos": Vector3(0.491645, 0.006837, -1.105064), "scale": Vector3(1.033888, 1.033868, 1.033888)},
	"DEF-nose.003": {"rot": Quaternion(0.262793, 0.000000, -0.000001, 0.964852), "pos": Vector3(0.000000, 0.015604, 0.000000), "scale": Vector3(0.999988, 1.000017, 0.999993)},
	"DEF-nose.004": {"rot": Quaternion(-0.609308, -0.354705, 0.661838, -0.254753), "pos": Vector3(-0.491695, -1.160989, 0.162750), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-nose.L": {"rot": Quaternion(-0.023362, -0.176838, 0.035902, 0.983308), "pos": Vector3(0.000000, 0.045920, 0.000000), "scale": Vector3(0.999999, 1.000002, 0.999998)},
	"DEF-nose.L.001": {"rot": Quaternion(0.308147, 0.430908, 0.384140, 0.756175), "pos": Vector3(0.503067, -0.011812, -1.133931), "scale": Vector3(1.033881, 1.033880, 1.033882)},
	"DEF-nose.R": {"rot": Quaternion(-0.023359, 0.176837, -0.035904, 0.983308), "pos": Vector3(0.000001, 0.045920, 0.000001), "scale": Vector3(1.000001, 0.999999, 1.000000)},
	"DEF-nose.R.001": {"rot": Quaternion(0.349811, 0.430676, 0.766524, 0.323407), "pos": Vector3(0.498689, 0.022042, -1.137170), "scale": Vector3(1.033881, 1.033880, 1.033882)},
	"DEF-palm.01.L": {"rot": Quaternion(0.000306, 0.002391, -0.001979, 0.999995), "pos": Vector3(0.000710, -0.000357, -0.000659), "scale": Vector3(1.000055, 0.994966, 1.005032)},
	"DEF-palm.01.R": {"rot": Quaternion(-0.001628, 0.000651, -0.000740, 0.999998), "pos": Vector3(-0.001623, -0.001631, 0.001037), "scale": Vector3(1.023091, 0.972423, 1.003888)},
	"DEF-palm.02.L": {"rot": Quaternion(-0.000149, 0.002069, -0.002064, 0.999996), "pos": Vector3(0.000664, 0.000089, -0.000246), "scale": Vector3(0.988704, 1.005061, 1.006217)},
	"DEF-palm.02.R": {"rot": Quaternion(-0.002014, 0.000737, -0.002324, 0.999995), "pos": Vector3(-0.002124, -0.000159, 0.000981), "scale": Vector3(0.990583, 1.013839, 0.995483)},
	"DEF-palm.03.L": {"rot": Quaternion(-0.000725, 0.001920, -0.002091, 0.999996), "pos": Vector3(0.000490, 0.000504, 0.000071), "scale": Vector3(0.988029, 1.014011, 0.997867)},
	"DEF-palm.03.R": {"rot": Quaternion(-0.001721, 0.000505, -0.003650, 0.999992), "pos": Vector3(-0.001885, 0.001214, 0.000365), "scale": Vector3(0.958243, 1.041397, 0.998686)},
	"DEF-palm.04.L": {"rot": Quaternion(-0.000770, 0.001523, -0.002130, 0.999996), "pos": Vector3(0.000223, 0.000879, 0.000463), "scale": Vector3(0.973745, 1.021118, 1.004637)},
	"DEF-palm.04.R": {"rot": Quaternion(-0.001921, 0.000475, -0.003596, 0.999992), "pos": Vector3(-0.001106, 0.002331, -0.000036), "scale": Vector3(0.948824, 1.059028, 0.989093)},
	"DEF-pelvis.L": {"rot": Quaternion(0.620833, 0.484270, 0.478314, 0.388927), "pos": Vector3(0.120659, -0.157989, -0.680001), "scale": Vector3(1.033880, 1.033881, 1.033881)},
	"DEF-pelvis.R": {"rot": Quaternion(0.295993, 0.870759, 0.053879, 0.388927), "pos": Vector3(-0.303903, -0.235236, -0.595169), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-shin.L": {"rot": Quaternion(0.494504, -0.283713, 0.127472, 0.811618), "pos": Vector3(0.000001, 0.198955, 0.000000), "scale": Vector3(1.503041, 0.890000, 1.130663)},
	"DEF-shin.L.001": {"rot": Quaternion(-0.051588, 0.155801, -0.001099, 0.986440), "pos": Vector3(0.001307, 0.265269, 0.024290), "scale": Vector3(1.144927, 0.990537, 1.145854)},
	"DEF-shin.R": {"rot": Quaternion(0.542661, 0.278430, -0.150129, 0.778111), "pos": Vector3(0.000000, 0.198955, 0.000000), "scale": Vector3(1.466510, 0.890000, 1.121815)},
	"DEF-shin.R.001": {"rot": Quaternion(-0.033616, -0.168679, 0.001694, 0.985096), "pos": Vector3(-0.000782, 0.267371, 0.016012), "scale": Vector3(1.142705, 0.995993, 1.127723)},
	"DEF-shoulder.L": {"rot": Quaternion(0.417120, -0.334563, 0.552808, 0.639126), "pos": Vector3(0.035394, -0.462771, -1.213817), "scale": Vector3(1.034110, 1.033559, 1.033981)},
	"DEF-shoulder.R": {"rot": Quaternion(-0.417120, 0.334563, 0.552808, 0.639126), "pos": Vector3(-0.078896, 0.421905, -1.220913), "scale": Vector3(1.034110, 1.033559, 1.033981)},
	"DEF-spine": {"rot": Quaternion(0.117728, 0.173810, 0.725261, 0.655688), "pos": Vector3(0.142600, -0.035875, 0.305544), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-spine.001": {"rot": Quaternion(-0.105024, -0.000944, -0.004193, 0.994460), "pos": Vector3(0.000001, 0.161688, 0.000000), "scale": Vector3(0.852300, 1.376623, 0.852300)},
	"DEF-spine.002": {"rot": Quaternion(0.069181, -0.030999, 0.164868, 0.983398), "pos": Vector3(0.000000, 0.146198, 0.000000), "scale": Vector3(1.034714, 0.955804, 1.057947)},
	"DEF-spine.003": {"rot": Quaternion(-0.111542, -0.063517, -0.216013, 0.967917), "pos": Vector3(-0.016568, 0.131896, 0.007293), "scale": Vector3(1.141440, 0.752486, 1.114344)},
	"DEF-spine.004": {"rot": Quaternion(0.229470, -0.014034, 0.171620, 0.957963), "pos": Vector3(0.001778, 0.109919, -0.000530), "scale": Vector3(0.865218, 1.348791, 0.856636)},
	"DEF-spine.005": {"rot": Quaternion(-0.019529, 0.006095, -0.003085, 0.999786), "pos": Vector3(0.001739, 0.083554, 0.000394), "scale": Vector3(1.000396, 1.000846, 0.999252)},
	"DEF-spine.006": {"rot": Quaternion(0.146924, 0.015993, -0.112079, 0.982647), "pos": Vector3(0.001407, 0.090090, -0.001309), "scale": Vector3(1.155198, 0.786139, 1.151092)},
	"DEF-teeth.B": {"rot": Quaternion(-0.217683, -0.313889, 0.682142, 0.623514), "pos": Vector3(-0.479707, -0.005446, -1.130259), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-teeth.T": {"rot": Quaternion(-0.217683, -0.313889, 0.682142, 0.623514), "pos": Vector3(-0.493426, -0.004098, -1.133099), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"DEF-temple.L": {"rot": Quaternion(-0.665557, -0.222743, 0.670977, -0.239187), "pos": Vector3(-0.658465, -1.154725, 0.065521), "scale": Vector3(1.033881, 1.033880, 1.033881)},
	"DEF-temple.R": {"rot": Quaternion(-0.598606, -0.327832, 0.720016, -0.125592), "pos": Vector3(-0.628361, -1.177131, 0.298275), "scale": Vector3(1.033882, 1.033879, 1.033882)},
	"DEF-thigh.L": {"rot": Quaternion(0.409729, 0.522683, -0.108897, 0.739639), "pos": Vector3(0.079650, 0.075816, 0.019651), "scale": Vector3(0.872921, 1.069, 0.872921)},
	"DEF-thigh.L.001": {"rot": Quaternion(0.000000, -0.311623, 0.000000, 0.950206), "pos": Vector3(-0.000001, 0.198956, 0.000000), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-thigh.R": {"rot": Quaternion(0.248831, -0.703479, 0.180212, 0.640877), "pos": Vector3(-0.079649, 0.075817, 0.019652), "scale": Vector3(0.897293, 1.069, 0.897292)},
	"DEF-thigh.R.001": {"rot": Quaternion(0.000000, 0.312048, 0.000000, 0.950066), "pos": Vector3(0.000000, 0.198956, 0.000001), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-thumb.01.L": {"rot": Quaternion(-0.062374, 0.709966, 0.169609, 0.680655), "pos": Vector3(0.002184, -0.001524, 0.012464), "scale": Vector3(1.012706, 0.970611, 1.016119)},
	"DEF-thumb.01.R": {"rot": Quaternion(-0.065689, -0.708233, -0.170145, 0.682012), "pos": Vector3(-0.002322, -0.001914, 0.014049), "scale": Vector3(0.988857, 0.942551, 1.064834)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.195041, 0.007691, -0.028376, 0.980354), "pos": Vector3(0.001595, 0.081367, 0.002036), "scale": Vector3(0.999469, 1.018996, 0.981183)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.192544, -0.007952, 0.030415, 0.980785), "pos": Vector3(0.004427, 0.081194, 0.003297), "scale": Vector3(1.006250, 1.025664, 0.967279)},
	"DEF-thumb.03.L": {"rot": Quaternion(0.057921, -0.018647, -0.019373, 0.997959), "pos": Vector3(0.000195, 0.029500, 0.000503), "scale": Vector3(0.996915, 1.003889, 0.999182)},
	"DEF-thumb.03.R": {"rot": Quaternion(0.058550, 0.019315, 0.018756, 0.997921), "pos": Vector3(0.001575, 0.029445, 0.001084), "scale": Vector3(1.005665, 1.004396, 0.989876)},
	"DEF-toe.L": {"rot": Quaternion(-0.006126, 0.972655, -0.227965, 0.044009), "pos": Vector3(-0.018343, 0.095207, 0.024301), "scale": Vector3(0.986503, 0.649862, 1.343573)},
	"DEF-toe.R": {"rot": Quaternion(0.032370, 0.985637, -0.161081, -0.039038), "pos": Vector3(0.029910, 0.093411, 0.036196), "scale": Vector3(0.976648, 0.692230, 1.286913)},
	"DEF-tongue": {"rot": Quaternion(-0.495663, 0.739737, -0.128972, -0.436432), "pos": Vector3(-0.490915, 1.069354, 0.573686), "scale": Vector3(1.033881, 1.033880, 1.033882)},
	"DEF-tongue.001": {"rot": Quaternion(-0.185162, 0.000000, 0.000000, 0.982708), "pos": Vector3(0.000000, 0.019860, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-tongue.002": {"rot": Quaternion(-0.360017, 0.000000, 0.000000, 0.932946), "pos": Vector3(0.000000, 0.026375, 0.000001), "scale": Vector3(0.999997, 1.000006, 0.999998)},
	"DEF-upper_arm.L": {"rot": Quaternion(0.038519, -0.316810, 0.812321, -0.488142), "pos": Vector3(0.147184, 0.131854, 0.009391), "scale": Vector3(0.985029, 0.985029, 0.985029)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(0.000000, 0.233563, 0.000000, 0.972342), "pos": Vector3(0.003751, 0.163230, 0.003880), "scale": Vector3(1.000001, 1.000001, 1.000001)},
	"DEF-upper_arm.R": {"rot": Quaternion(-0.331639, -0.395742, 0.461008, 0.721717), "pos": Vector3(-0.116787, 0.244210, -0.035402), "scale": Vector3(0.985029, 0.985029, 0.985029)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(0.000000, -0.212740, 0.000000, 0.977109), "pos": Vector3(-0.013667, 0.142796, 0.006514), "scale": Vector3(1.000001, 1.000001, 1.000001)},
	"breast.L.002": {"rot": Quaternion(0.141074, 0.035071, 0.122047, 0.981821), "pos": Vector3(0.000046, 0.050634, -0.000044), "scale": Vector3(1.000325, 0.998901, 1.000772)},
	"breast.L.004": {"rot": Quaternion(0.267582, 0.214543, 0.786316, 0.513885), "pos": Vector3(0.408214, 0.098677, -1.074788), "scale": Vector3(1.034778, 1.032735, 1.034138)},
	"breast.R.002": {"rot": Quaternion(0.141074, -0.035070, -0.122047, 0.981821), "pos": Vector3(0.000030, 0.050635, 0.000056), "scale": Vector3(0.999824, 1.001072, 0.999104)},
	"breast.R.004": {"rot": Quaternion(0.141471, 0.319669, 0.447088, 0.823353), "pos": Vector3(0.238880, 0.261892, -1.097568), "scale": Vector3(1.032523, 1.035030, 1.034096)},
	"butt.l": {"rot": Quaternion(0.566655, 0.670496, 0.470199, 0.090828), "pos": Vector3(-0.002847, 0.854198, 0.272587), "scale": Vector3(1.033881, 1.033881, 1.033881)},
	"butt.r": {"rot": Quaternion(-0.216057, 0.406467, -0.535601, 0.707980), "pos": Vector3(0.197086, 0.892584, 0.091753), "scale": Vector3(1.033880, 1.033881, 1.033881)},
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
