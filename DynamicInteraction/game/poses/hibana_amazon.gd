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
const CAMERA_EYE := Vector3(1.50, 1.10, 1.35) # 0.0.5ek amazon mais longe/frontal, cabeca em proporcao
const CAMERA_LOOK := Vector3(-0.002, 0.58, 0.091) # 0.0.5do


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
## RE-AUTORADO RIGIDO (2026-12-15): casca provada limpa (controle
## masculino-casca); a quebra era a MALE_BASE_POSE derivada. Base =
## locais de repouso do male.glb, root rigido ate a pelve anterior
## (pos+rot de DEF-spine preservadas: peca x pelve dele e engajamento
## intactos), coluna reclinada com apoio, IK bracos/pernas com pole,
## maos no alvo nela dedos fechando, pes plantados, escala 1.
## FRENTE3 HOMEM (2026-12-16): eixo do corpo dele alinhado ao dela
## (rotacao rigida 90 graus em Y pela pelve; pelve/peca/engajamento
## intactos) / tronco sentado / maos no alvo sem garra, conforme a
## pose. Ver docs/phase-2-2/malha-limpa/frente3-homem/.
## HELPERS ORG (2026-12-16 frente1): DEF-shoulder/breast/rosto sao
## filhos de ORG nao-posados; a compensacao local ficou velha apos
## levantar/rotacionar o tronco e arrastava o tronco ~0,5 m p/ o lado
## (massa fundida). Locais recalculados pelo frame atual da coluna
## (spine.003 ombro/peito, spine.006 rosto); cadeia principal intacta.
## FRENTE6 MASCULINO POS-SOLVER (2026-12-16): tronco/maos/pernas
## re-autorados ao redor da pelve nova do aim (alvos em mundo
## final menos aim_delta; pelve/peca intactas), apoio plantado
## chao/cama/mesa, maos no alvo sem garra, helpers ORG
## recalculados (fix_helpers.py). Ver scratch frente6.
const MALE_BASE_POSE := {
	"root": {"rot": Quaternion(0.062000, -0.112091, 0.991563, -0.019865), "pos": Vector3(0.023314, 0.513866, -0.845908), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"MCH-torso.parent": {"rot": Quaternion(-0.707107, 0.000000, 0.000000, 0.707107), "pos": Vector3(0.000000, 1.119846, -0.006614), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-breast.L": {"rot": Quaternion(-0.002100, 0.463465, 0.884310, -0.056485), "pos": Vector3(-0.023398, 0.555407, -1.005157), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-breast.R": {"rot": Quaternion(0.011839, 0.463465, 0.884234, -0.056485), "pos": Vector3(-0.356078, 0.540243, -0.992473), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.L": {"rot": Quaternion(-0.201147, -0.599933, -0.147997, 0.760077), "pos": Vector3(0.083841, -0.909285, 0.568686), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.L.001": {"rot": Quaternion(-0.251231, 0.004435, 0.019274, 0.967725), "pos": Vector3(-0.000000, 0.026928, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.L.002": {"rot": Quaternion(-0.304009, 0.009494, 0.060805, 0.950679), "pos": Vector3(0.000000, 0.025906, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.L.003": {"rot": Quaternion(-0.206723, 0.003956, 0.071048, 0.975809), "pos": Vector3(-0.000000, 0.015337, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.L.004": {"rot": Quaternion(0.798815, -0.126051, 0.367511, -0.459284), "pos": Vector3(0.146227, -0.882048, 0.544464), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R": {"rot": Quaternion(-0.223488, 0.652399, 0.211906, 0.692477), "pos": Vector3(0.270839, -0.897729, 0.551758), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R.001": {"rot": Quaternion(-0.251228, -0.004434, -0.019271, 0.967726), "pos": Vector3(-0.000000, 0.026928, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R.002": {"rot": Quaternion(-0.304012, -0.009495, -0.060811, 0.950678), "pos": Vector3(-0.000000, 0.025906, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R.003": {"rot": Quaternion(-0.206722, -0.003955, -0.071043, 0.975809), "pos": Vector3(0.000000, 0.015337, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R.004": {"rot": Quaternion(0.753246, 0.133044, -0.465417, -0.445316), "pos": Vector3(0.202275, -0.878584, 0.539391), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.L": {"rot": Quaternion(0.101682, 0.845052, 0.409750, 0.328106), "pos": Vector3(0.081895, -0.938815, 0.556646), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.241895, 0.875754, -0.378401, 0.177073), "pos": Vector3(0.076355, -0.902076, 0.599990), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.230464, 0.001450, 0.250759, 0.940215), "pos": Vector3(0.000000, 0.068701, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.L.003": {"rot": Quaternion(-0.564070, -0.451795, 0.690101, -0.038290), "pos": Vector3(0.146668, -0.861203, 0.542184), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.R": {"rot": Quaternion(-0.116117, 0.804251, 0.396304, -0.427364), "pos": Vector3(0.274192, -0.926931, 0.539239), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.R.001": {"rot": Quaternion(-0.328302, 0.839747, -0.365259, -0.231577), "pos": Vector3(0.282867, -0.889314, 0.581296), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.230464, -0.001450, -0.250759, 0.940215), "pos": Vector3(0.000000, 0.068701, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.R.003": {"rot": Quaternion(0.650563, -0.411010, 0.637588, 0.036323), "pos": Vector3(0.198891, -0.857976, 0.537457), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.B.L": {"rot": Quaternion(-0.184070, 0.429473, 0.811540, 0.350818), "pos": Vector3(0.143452, -0.951230, 0.465284), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.666127, 0.000000, 0.080985, 0.741428), "pos": Vector3(0.000000, 0.085693, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.B.R": {"rot": Quaternion(0.229617, 0.406656, 0.768596, -0.437227), "pos": Vector3(0.199268, -0.947781, 0.460232), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.666128, 0.000000, -0.080985, 0.741428), "pos": Vector3(0.000000, 0.085693, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.T.L": {"rot": Quaternion(0.303168, -0.504301, 0.648630, -0.482751), "pos": Vector3(0.081895, -0.938815, 0.556646), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.371601, 0.000000, 0.522111, 0.767667), "pos": Vector3(-0.000000, 0.058252, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.T.R": {"rot": Quaternion(-0.212018, -0.476483, 0.701704, 0.485411), "pos": Vector3(0.274192, -0.926931, 0.539239), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.371600, -0.000000, -0.522111, 0.767667), "pos": Vector3(-0.000000, 0.058252, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-chin": {"rot": Quaternion(-0.030632, -0.202891, 0.977680, 0.045147), "pos": Vector3(0.171898, 1.055094, 0.238348), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-chin.001": {"rot": Quaternion(-0.505838, -0.000000, -0.000000, 0.862629), "pos": Vector3(-0.000000, 0.018715, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-chin.L": {"rot": Quaternion(-0.526525, -0.000000, 0.288905, 0.799566), "pos": Vector3(0.000000, 0.069995, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-chin.R": {"rot": Quaternion(-0.526525, 0.000000, -0.288905, 0.799565), "pos": Vector3(0.000000, 0.069995, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L": {"rot": Quaternion(-0.068689, 0.920568, 0.380743, -0.053587), "pos": Vector3(0.227881, -0.966763, 0.540776), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L.001": {"rot": Quaternion(-0.193431, 0.664927, 0.721318, -0.012525), "pos": Vector3(0.224694, -0.940702, 0.567125), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L.002": {"rot": Quaternion(-0.314747, -0.081885, 0.943144, 0.068616), "pos": Vector3(0.218982, -0.943459, 0.590151), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L.003": {"rot": Quaternion(-0.517760, -0.000000, -0.192017, 0.833699), "pos": Vector3(-0.000000, 0.033812, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L.004": {"rot": Quaternion(0.147949, 0.919384, -0.351151, -0.097653), "pos": Vector3(0.223212, -0.983047, 0.556256), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R": {"rot": Quaternion(0.048814, 0.923500, 0.376688, -0.053587), "pos": Vector3(0.134180, -1.007453, 0.594937), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R.001": {"rot": Quaternion(0.219031, 0.672499, 0.701023, -0.091309), "pos": Vector3(0.139036, -0.980990, 0.620622), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R.002": {"rot": Quaternion(0.403937, -0.070447, 0.904548, -0.116895), "pos": Vector3(0.149129, -0.982873, 0.642186), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R.003": {"rot": Quaternion(-0.517760, 0.000000, 0.192017, 0.833699), "pos": Vector3(0.000000, 0.033812, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R.004": {"rot": Quaternion(-0.233389, 0.914616, -0.328418, 0.033885), "pos": Vector3(0.143466, -1.022950, 0.609086), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye.L": {"rot": Quaternion(0.012770, 0.372308, 0.926473, -0.053587), "pos": Vector3(-0.070350, 0.512965, -0.960427), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye.R": {"rot": Quaternion(0.007725, 0.372442, 0.926475, -0.053587), "pos": Vector3(-0.289626, 0.500824, -0.954174), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_iris.L": {"rot": Quaternion(-0.000001, -0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, 0.043890, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_iris.R": {"rot": Quaternion(-0.000001, -0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000000, 0.043890, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_master.L": {"rot": Quaternion(0.010248, 0.397512, 0.915974, -0.053587), "pos": Vector3(-0.073623, 0.486109, -0.974053), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_master.R": {"rot": Quaternion(0.010248, 0.397512, 0.915974, -0.053587), "pos": Vector3(-0.286424, 0.476502, -0.967503), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.127672, -0.012001, -0.044622, 0.990740), "pos": Vector3(-0.000000, 0.065258, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.127672, 0.012001, 0.044622, 0.990739), "pos": Vector3(0.000000, 0.065258, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_index.02.L": {"rot": Quaternion(-0.096935, 0.004239, -0.014452, 0.995177), "pos": Vector3(0.000000, 0.048413, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_index.02.R": {"rot": Quaternion(-0.096935, -0.004239, 0.014452, 0.995177), "pos": Vector3(-0.000000, 0.048413, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_index.03.L": {"rot": Quaternion(0.023879, 0.007650, 0.008670, 0.999648), "pos": Vector3(0.000000, 0.026767, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_index.03.R": {"rot": Quaternion(0.023879, -0.007650, -0.008670, 0.999648), "pos": Vector3(-0.000000, 0.026767, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.063270, -0.070814, 0.056860, 0.993856), "pos": Vector3(0.000000, 0.069742, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_middle.01.R": {"rot": Quaternion(0.063270, 0.070814, -0.056860, 0.993856), "pos": Vector3(0.000000, 0.069742, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_middle.02.L": {"rot": Quaternion(-0.079889, 0.030417, -0.021879, 0.996099), "pos": Vector3(-0.000000, 0.057654, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_middle.02.R": {"rot": Quaternion(-0.079888, -0.030417, 0.021878, 0.996099), "pos": Vector3(-0.000000, 0.057654, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_middle.03.L": {"rot": Quaternion(0.014137, -0.027014, 0.004431, 0.999525), "pos": Vector3(0.000000, 0.024160, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_middle.03.R": {"rot": Quaternion(0.014137, 0.027014, -0.004431, 0.999525), "pos": Vector3(-0.000000, 0.024160, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(0.031797, -0.063850, 0.147002, 0.986561), "pos": Vector3(0.000000, 0.068304, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(0.031797, 0.063850, -0.147002, 0.986561), "pos": Vector3(0.000000, 0.068304, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(-0.088952, -0.038880, 0.043307, 0.994334), "pos": Vector3(-0.000000, 0.042654, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(-0.088952, 0.038880, -0.043307, 0.994334), "pos": Vector3(0.000000, 0.042654, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(0.005431, -0.034085, 0.015009, 0.999291), "pos": Vector3(0.000000, 0.018910, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(0.005431, 0.034086, -0.015009, 0.999291), "pos": Vector3(0.000000, 0.018910, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_ring.01.L": {"rot": Quaternion(0.040750, -0.007551, 0.118022, 0.992146), "pos": Vector3(-0.000000, 0.069573, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_ring.01.R": {"rot": Quaternion(0.040750, 0.007550, -0.118022, 0.992146), "pos": Vector3(0.000000, 0.069573, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_ring.02.L": {"rot": Quaternion(-0.089104, -0.001784, 0.006571, 0.995999), "pos": Vector3(0.000000, 0.057960, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_ring.02.R": {"rot": Quaternion(-0.089105, 0.001784, -0.006570, 0.995999), "pos": Vector3(-0.000000, 0.057960, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_ring.03.L": {"rot": Quaternion(0.015288, -0.063911, 0.005856, 0.997821), "pos": Vector3(0.000000, 0.022851, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_ring.03.R": {"rot": Quaternion(0.015289, 0.063911, -0.005857, 0.997821), "pos": Vector3(-0.000000, 0.022851, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-foot.L": {"rot": Quaternion(-0.369501, 0.068364, 0.163912, 0.912101), "pos": Vector3(0.000000, 0.268928, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-foot.R": {"rot": Quaternion(-0.395145, -0.071360, -0.131283, 0.906384), "pos": Vector3(0.000000, 0.268929, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forearm.L": {"rot": Quaternion(0.088450, 0.228107, -0.094026, 0.965040), "pos": Vector3(-0.000000, 0.132381, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forearm.L.001": {"rot": Quaternion(-0.000000, -0.562822, -0.000000, 0.826578), "pos": Vector3(0.000000, 0.108935, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forearm.R": {"rot": Quaternion(0.299958, -0.347073, 0.222153, 0.860357), "pos": Vector3(-0.000000, 0.132381, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forearm.R.001": {"rot": Quaternion(-0.000000, 0.562822, 0.000000, 0.826578), "pos": Vector3(0.000000, 0.108934, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.L": {"rot": Quaternion(-0.603411, -0.308455, 0.677986, 0.284754), "pos": Vector3(0.147260, -0.833525, 0.574750), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.L.001": {"rot": Quaternion(-0.516342, -0.396885, 0.711366, 0.264257), "pos": Vector3(0.113551, -0.843095, 0.587981), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.L.002": {"rot": Quaternion(-0.266126, -0.358220, 0.885896, 0.126660), "pos": Vector3(0.077362, -0.880862, 0.620931), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.R": {"rot": Quaternion(0.679775, -0.295174, 0.602161, -0.296951), "pos": Vector3(0.200758, -0.830219, 0.569908), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.R.001": {"rot": Quaternion(0.601660, -0.386582, 0.644436, -0.270670), "pos": Vector3(0.237203, -0.835453, 0.576788), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.R.002": {"rot": Quaternion(0.366263, -0.351137, 0.848895, -0.148092), "pos": Vector3(0.283040, -0.868152, 0.602312), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-hand.L": {"rot": Quaternion(-0.438173, -0.373657, 0.409711, 0.707476), "pos": Vector3(0.000000, 0.108935, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-hand.R": {"rot": Quaternion(-0.506379, 0.344365, -0.325531, 0.720432), "pos": Vector3(-0.000000, 0.108935, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw": {"rot": Quaternion(-0.013017, 0.149838, 0.987204, 0.052982), "pos": Vector3(0.177408, 1.103310, 0.223395), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw.L": {"rot": Quaternion(0.145608, 0.751516, 0.641153, -0.054268), "pos": Vector3(0.080153, 1.122313, 0.102267), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw.L.001": {"rot": Quaternion(-0.298708, 0.000000, 0.157656, 0.941232), "pos": Vector3(0.000000, 0.055256, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw.R": {"rot": Quaternion(-0.095713, 0.759450, 0.625817, 0.149759), "pos": Vector3(0.286172, 1.101441, 0.110883), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw.R.001": {"rot": Quaternion(-0.298708, 0.000000, -0.157656, 0.941232), "pos": Vector3(-0.000000, 0.055256, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw_master": {"rot": Quaternion(0.010248, 0.547601, 0.834959, 0.053587), "pos": Vector3(0.183162, 1.111877, 0.106575), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.L": {"rot": Quaternion(0.746370, 0.432499, 0.304462, -0.403956), "pos": Vector3(-0.092396, 0.444583, -0.942056), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.097239, -0.016502, -0.126256, 0.987082), "pos": Vector3(0.000000, 0.012512, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.224860, -0.023276, -0.148983, 0.962653), "pos": Vector3(-0.000000, 0.016664, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.022743, -0.014688, -0.315970, 0.948383), "pos": Vector3(0.000000, 0.019080, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.R": {"rot": Quaternion(0.762174, -0.387527, -0.384823, -0.347598), "pos": Vector3(-0.256761, 0.439363, -0.938497), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.097240, 0.016502, 0.126257, 0.987082), "pos": Vector3(-0.000000, 0.012512, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.224860, 0.023276, 0.148983, 0.962653), "pos": Vector3(-0.000000, 0.016664, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.022744, 0.014688, 0.315968, 0.948384), "pos": Vector3(-0.000000, 0.019080, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.L": {"rot": Quaternion(-0.419836, 0.779542, 0.422590, -0.193573), "pos": Vector3(-0.039888, 0.460668, -0.947049), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.145649, 0.031514, -0.342090, 0.927776), "pos": Vector3(0.000000, 0.013585, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.158857, 0.029529, -0.159893, 0.973821), "pos": Vector3(0.000000, 0.021753, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.244099, -0.002720, -0.303540, 0.921017), "pos": Vector3(0.000000, 0.014574, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.R": {"rot": Quaternion(0.373098, 0.824576, 0.411732, 0.106534), "pos": Vector3(-0.311510, 0.445734, -0.936867), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.145648, -0.031514, 0.342094, 0.927774), "pos": Vector3(-0.000000, 0.013585, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.158855, -0.029527, 0.159879, 0.973823), "pos": Vector3(-0.000000, 0.021752, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.244100, 0.002719, 0.303549, 0.921013), "pos": Vector3(-0.000000, 0.014574, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.B.L": {"rot": Quaternion(-0.554970, 0.803145, -0.212536, -0.042366), "pos": Vector3(0.169796, 1.016547, 0.195237), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.087964, 0.029603, 0.163556, 0.982158), "pos": Vector3(0.000000, 0.015501, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.B.R": {"rot": Quaternion(0.641386, 0.740712, -0.192465, 0.054101), "pos": Vector3(0.169796, 1.016547, 0.195237), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.087964, -0.029603, -0.163557, 0.982158), "pos": Vector3(0.000000, 0.015501, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.T.L": {"rot": Quaternion(-0.502701, 0.861184, -0.025367, -0.070788), "pos": Vector3(0.169385, 1.006481, 0.180673), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.T.L.001": {"rot": Quaternion(-0.002952, -0.082348, 0.196999, 0.976935), "pos": Vector3(0.000000, 0.016616, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.T.R": {"rot": Quaternion(0.587491, 0.802488, -0.011444, 0.103616), "pos": Vector3(0.169385, 1.006481, 0.180673), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.T.R.001": {"rot": Quaternion(-0.002952, 0.082348, -0.196999, 0.976935), "pos": Vector3(-0.000000, 0.016616, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose": {"rot": Quaternion(0.054553, -0.573219, 0.817584, 0.000680), "pos": Vector3(0.172356, -0.888092, 0.515681), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.001": {"rot": Quaternion(-0.148094, 0.000000, -0.000000, 0.988973), "pos": Vector3(0.000000, 0.021988, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.002": {"rot": Quaternion(-0.798072, -0.017558, 0.051655, 0.600087), "pos": Vector3(-0.168403, 0.307108, -0.868612), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.003": {"rot": Quaternion(0.262795, 0.000000, -0.000000, 0.964852), "pos": Vector3(0.000000, 0.015604, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.004": {"rot": Quaternion(0.054105, -0.452356, 0.890167, -0.007010), "pos": Vector3(0.169923, -0.923857, 0.464387), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.L": {"rot": Quaternion(-0.023361, -0.176837, 0.035902, 0.983308), "pos": Vector3(0.000000, 0.045921, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.L.001": {"rot": Quaternion(-0.022593, 0.563932, 0.791039, 0.236066), "pos": Vector3(-0.154428, 0.315953, -0.899491), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.R": {"rot": Quaternion(-0.023361, 0.176837, -0.035902, 0.983308), "pos": Vector3(0.000000, 0.045921, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.R.001": {"rot": Quaternion(0.020244, 0.548120, 0.763693, -0.340482), "pos": Vector3(-0.187398, 0.312967, -0.897455), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.01.L": {"rot": Quaternion(-0.000000, -0.000000, -0.000000, 1.000000), "pos": Vector3(0.000000, -0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.01.R": {"rot": Quaternion(-0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, -0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.02.L": {"rot": Quaternion(0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.02.R": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.03.L": {"rot": Quaternion(0.000000, -0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.03.R": {"rot": Quaternion(-0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.04.L": {"rot": Quaternion(0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.04.R": {"rot": Quaternion(-0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-pelvis.L": {"rot": Quaternion(0.606511, 0.486851, 0.485876, 0.398804), "pos": Vector3(0.082845, -0.141190, -0.670915), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-pelvis.R": {"rot": Quaternion(0.293205, 0.866127, 0.069363, 0.398803), "pos": Vector3(-0.324551, -0.243081, -0.559020), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shin.L": {"rot": Quaternion(0.790327, -0.006341, 0.094167, 0.605372), "pos": Vector3(-0.000000, 0.198955, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shin.L.001": {"rot": Quaternion(-0.000000, -0.001799, -0.000000, 0.999998), "pos": Vector3(0.000000, 0.268929, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shin.R": {"rot": Quaternion(0.792045, -0.054881, -0.119866, 0.596058), "pos": Vector3(-0.000000, 0.198956, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shin.R.001": {"rot": Quaternion(-0.000000, 0.001807, 0.000000, 0.999998), "pos": Vector3(-0.000000, 0.268929, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shoulder.L": {"rot": Quaternion(0.510347, -0.004870, 0.858097, -0.056485), "pos": Vector3(0.486038, 0.145731, -1.024066), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shoulder.R": {"rot": Quaternion(-0.510347, 0.004870, 0.858097, -0.056485), "pos": Vector3(-0.482113, -0.230823, -1.021248), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine": {"rot": Quaternion(0.902278, -0.000000, -0.000000, 0.431156), "pos": Vector3(-0.000000, 0.056545, 0.924846), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine.001": {"rot": Quaternion(-0.081367, 0.000322, -0.004485, 0.996674), "pos": Vector3(-0.000000, 0.161688, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine.002": {"rot": Quaternion(-0.014194, 0.000095, -0.004496, 0.999889), "pos": Vector3(0.000000, 0.146198, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine.003": {"rot": Quaternion(0.004159, -0.000316, -0.003285, 0.999986), "pos": Vector3(-0.000000, 0.133355, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine.004": {"rot": Quaternion(0.357140, -0.001441, -0.002284, 0.934047), "pos": Vector3(-0.000000, 0.109956, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine.005": {"rot": Quaternion(-0.029295, -0.000000, -0.000000, 0.999571), "pos": Vector3(0.000000, 0.083561, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine.006": {"rot": Quaternion(-0.072979, 0.000000, -0.000000, 0.997333), "pos": Vector3(-0.000000, 0.090111, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-teeth.B": {"rot": Quaternion(-0.010248, -0.397512, 0.915973, -0.053587), "pos": Vector3(0.170694, -0.298301, -0.891463), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-teeth.T": {"rot": Quaternion(-0.010248, -0.397512, 0.915974, -0.053587), "pos": Vector3(0.170728, -0.307555, -0.895479), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-temple.L": {"rot": Quaternion(0.009882, -0.350577, 0.932185, -0.089605), "pos": Vector3(0.070525, -0.941150, 0.621616), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-temple.R": {"rot": Quaternion(0.095594, -0.341034, 0.933029, 0.063354), "pos": Vector3(0.297200, -0.927142, 0.601097), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thigh.L": {"rot": Quaternion(0.737422, 0.357313, -0.094383, 0.565356), "pos": Vector3(0.079649, 0.075817, 0.019652), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thigh.L.001": {"rot": Quaternion(-0.000000, 0.000561, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.198956, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thigh.R": {"rot": Quaternion(0.685496, -0.467441, 0.131592, 0.542474), "pos": Vector3(-0.079649, 0.075817, 0.019652), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thigh.R.001": {"rot": Quaternion(-0.000000, -0.000560, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.198956, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.01.L": {"rot": Quaternion(-0.064445, 0.708184, 0.170903, 0.681993), "pos": Vector3(0.000930, -0.001006, 0.013027), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.01.R": {"rot": Quaternion(-0.064445, -0.708184, -0.170903, 0.681993), "pos": Vector3(-0.000930, -0.001006, 0.013027), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.195796, 0.007834, -0.028816, 0.980190), "pos": Vector3(-0.000000, 0.081411, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.195796, -0.007834, 0.028816, 0.980190), "pos": Vector3(-0.000000, 0.081412, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.03.L": {"rot": Quaternion(0.057633, -0.019001, -0.019288, 0.997971), "pos": Vector3(-0.000000, 0.029504, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.03.R": {"rot": Quaternion(0.057633, 0.019001, 0.019288, 0.997971), "pos": Vector3(-0.000000, 0.029504, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-toe.L": {"rot": Quaternion(0.000002, 0.982578, -0.185851, 0.000050), "pos": Vector3(-0.000000, 0.103644, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-toe.R": {"rot": Quaternion(-0.000022, 0.982578, -0.185850, 0.000055), "pos": Vector3(0.000000, 0.103644, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-tongue": {"rot": Quaternion(0.053501, 0.979697, -0.192917, 0.010683), "pos": Vector3(0.171983, 1.035924, 0.189895), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-tongue.001": {"rot": Quaternion(-0.185166, 0.000000, 0.000000, 0.982707), "pos": Vector3(-0.000000, 0.019861, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-tongue.002": {"rot": Quaternion(-0.360012, 0.000000, -0.000000, 0.932948), "pos": Vector3(0.000000, 0.026375, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-upper_arm.L": {"rot": Quaternion(-0.139904, 0.240342, 0.945571, -0.168994), "pos": Vector3(0.132790, 0.213997, -0.022851), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(-0.000000, 0.000831, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.132381, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-upper_arm.R": {"rot": Quaternion(0.077826, 0.179808, 0.943585, 0.266944), "pos": Vector3(-0.132790, 0.213997, -0.022851), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(0.000000, -0.000831, -0.000000, 1.000000), "pos": Vector3(-0.000000, 0.132381, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.L.002": {"rot": Quaternion(0.141074, 0.035072, 0.122047, 0.981821), "pos": Vector3(-0.000000, 0.050634, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.L.004": {"rot": Quaternion(0.080316, 0.281738, 0.912515, -0.285462), "pos": Vector3(-0.009441, 0.475041, -0.888327), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.R.002": {"rot": Quaternion(0.141074, -0.035072, -0.122047, 0.981821), "pos": Vector3(-0.000000, 0.050634, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.R.004": {"rot": Quaternion(-0.050821, 0.288985, 0.938986, 0.179472), "pos": Vector3(-0.340281, 0.459877, -0.875877), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"butt.l": {"rot": Quaternion(-0.116958, -0.708648, -0.179173, 0.672337), "pos": Vector3(-0.002681, 0.636338, 0.214326), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"butt.r": {"rot": Quaternion(-0.032739, -0.713999, -0.273843, 0.643540), "pos": Vector3(0.193763, 0.666240, 0.050479), "scale": Vector3(1.000000, 1.000000, 1.000000)},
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
## CORRECAO MURCHO (Lucas 2026-12-16, mesma da ride 3765fb1): a escala
## do track encolhia/esticava a peca no ciclo (0,712 na fase 0 -> 1,574
## na fase 0,5; haste medida 91 -> 200 mm). Peca nao muda de tamanho:
## escala CONSTANTE no valor da fase de referencia t=0 (TRACK_S(0) =
## 0,7122, fase em que o aim do palco foi resolvido) e quem varia e a
## profundidade no canal vaginal adaptado (253 mm, ecbb8fc).
const TRACK_S_FIXED := 0.7122
const TRACK_RX := {"c": -0.1133, "amp": 0.0703, "peak": 0.5323, "amp2": 0.0766, "peak2": 0.3981}
const TRACK_RY := {"c": -0.0515, "amp": 0.0443, "peak": 0.5377, "amp2": 0.0370, "peak2": 0.3895}
const TRACK_RZ := {"c": -0.4999, "amp": 0.2685, "peak": 0.5091, "amp2": 0.0220, "peak2": 0.2546}


func penis_track(t: float) -> Dictionary:
	var phase: float = cycle_phase(t)
	var s: float = TRACK_S_FIXED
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
