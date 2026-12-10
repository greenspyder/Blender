extends RefCounted
## Menu V2 pose: ass — Hibana em foco traseiro (nadegas / vaginal).
##
## Fonte: blender-models/hibana_ass.blend, acao kat.001, armature rig.002.
## Cena 50-169; frames de foco 60-100: um ciclo fundamental de 40 frames.
## Tudo keyframed (405 ossos de pose) — sem fisica, mola, driver, shape
## keys, soft body ou cloth em body.011. A replicacao no Godot e um
## movimento ciclico travado no quadril, como no ride.
##
## Ciclo: 40 frames a 24 fps = 0,6 Hz (periodo 1,667 s). O quadril (hips
## locZ) tem DOIS picos por ciclo de 40 frames — em f60, f75, f100, f115,
## f140, f155 (intervalos alternados 15/25 frames; o ciclo fundamental
## e 60->100->140). O modelo senoidal abaixo captura o pulso principal
## (pico na fase 0); o segundo pulso (fase 0,375) e um refinamento.
##
## Medido na matriz avaliada (pb.matrix), janela 60-75 (pico a pico):
## Quadril (DEF-spine): rotX 18,50 deg, locZ 155,5 mm (sobe/desce),
## locX 25,8 mm. A rotacao do quadril (rotX) chega ao pico junto com o
## locZ (f60, fase 0).
## Peitos (DEF-breast.L/R): rotX ~7 deg, locX ~18 mm, locZ ~50 mm;
## o pico de rotX cai ~9-10 frames DEPOIS do quadril (f69-70, fase
## ~0,23-0,25) — movimento secundario com atraso, menor que no ride.
## Nadegas (DEF-ass.L/R): locZ ~115-130 mm, locX ~11-15 mm; a rotacao
## medida (rotX 22,16 deg L / 13,45 deg R) e documentada aqui, mas as
## nadegas sao dirigidas so por translacao, como no ride (convenção
## uniforme das poses; a rotacao em Euler dos ossos de nadega nao e
## confiavel para dirigir).
## Pelve (DEF-pelvis.L/R): rotX 30,45 deg L / 17,14 deg R, locZ 155,5 mm
## (mesma translacao do quadril). Nao e um canal separado — a pelve segue
## o canal do quadril (DEF-spine) e o das nadegas; canal proprio
## duplicaria a translacao (a pelve e filha da espinha).
##
## Eixos: medicao do Blender em espaco de mundo, mapeada para o espaco do
## esqueleto do Godot (Blender X -> Godot X lateral; Blender Y -> Godot Z
## profundidade; Blender Z -> Godot Y altura), como no ride. O movimento
## dominante e vertical (sobe/desce) com balanco lateral.
##
## Peca: o penis novo do agente 2 (penis.001 do hibana_blow),
## res://assets/penis_hibana.glb. No source a peca esta PRESENTE mas
## ESTATICA: a acao dela (RIG-Armature.001Action) termina em f50 e a cena
## comeca em f50 — a ponta fica parada em (-0,48; -0,17; 0,13) no mundo
## durante todo o foco. Nao ha ciclo de vaivem da peca nesta pose; a
## peca e colocada na ancora vaginal e segura a posicao.
## Lineart: malha bakada do Line Art do agente 3, seguida pelo rig.
## Este arquivo nao carrega nenhum dos dois (sao verificados com
## ResourceLoader.exists); o Menu V2 os resolve na integracao.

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
		"amp_rot": Vector3(0.05287, 0.00939, 0.00000),
		"peak_rot": Vector3(0.815, 0.928, 0.500),
		"amp_pos": Vector3(0.00441, 0.00388, 0.02588),
		"peak_pos": Vector3(0.357, 0.442, 0.854),
		"amp_rot2": Vector3(0.08399, 0.01305, 0.00000),
		"peak_rot2": Vector3(0.942, 0.950, 0.500),
		"amp_pos2": Vector3(0.00693, 0.00472, 0.04173),
		"peak_pos2": Vector3(0.196, 0.206, 0.945),
		"amp_rot3": Vector3(0.04632, 0.00000, 0.00000),
		"peak_rot3": Vector3(0.993, 0.500, 0.500),
		"amp_pos3": Vector3(0.00384, 0.00263, 0.02300),
		"peak_pos3": Vector3(0.157, 0.149, 0.993),
	},
	{
		"bone": "DEF-breast.L", "label": "breast_l",
		"amp_rot": Vector3(0.00000, 0.00000, 0.00000),
		"peak_rot": Vector3(0.500, 0.500, 0.500),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos": Vector3(0.500, 0.500, 0.500),
		"amp_rot2": Vector3(0.00000, 0.00000, 0.00000),
		"peak_rot2": Vector3(0.500, 0.500, 0.500),
		"amp_pos2": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos2": Vector3(0.500, 0.500, 0.500),
		"amp_rot3": Vector3(0.00000, 0.00000, 0.00000),
		"peak_rot3": Vector3(0.500, 0.500, 0.500),
		"amp_pos3": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos3": Vector3(0.500, 0.500, 0.500),
	},
	{
		"bone": "DEF-spine.002", "label": "spine_002",
		"amp_rot": Vector3(0.06199, 0.00892, 0.02416),
		"peak_rot": Vector3(0.364, 0.887, 0.464),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos": Vector3(0.500, 0.500, 0.500),
		"amp_rot2": Vector3(0.09564, 0.01301, 0.02175),
		"peak_rot2": Vector3(0.196, 0.952, 0.762),
		"amp_pos2": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos2": Vector3(0.500, 0.500, 0.500),
		"amp_rot3": Vector3(0.05091, 0.00000, 0.00909),
		"peak_rot3": Vector3(0.159, 0.500, 0.870),
		"amp_pos3": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos3": Vector3(0.500, 0.500, 0.500),
		"amp_scale": Vector3(0.05353, 0.08572, 0.02731),
		"peak_scale": Vector3(0.467, 0.986, 0.813),
		"amp_scale2": Vector3(0.04785, 0.07438, 0.06437),
		"peak_scale2": Vector3(0.756, 0.018, 0.915),
		"amp_scale3": Vector3(0.02115, 0.03665, 0.04152),
		"peak_scale3": Vector3(0.867, 0.044, 0.963),
	},
	{
		"bone": "DEF-shin.L", "label": "shin_l",
		"amp_rot": Vector3(0.04115, 0.00879, 0.01992),
		"peak_rot": Vector3(0.381, 0.337, 0.684),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos": Vector3(0.500, 0.500, 0.500),
		"amp_rot2": Vector3(0.06480, 0.01378, 0.01735),
		"peak_rot2": Vector3(0.196, 0.194, 0.929),
		"amp_pos2": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos2": Vector3(0.500, 0.500, 0.500),
		"amp_rot3": Vector3(0.03587, 0.00000, 0.00939),
		"peak_rot3": Vector3(0.159, 0.500, 0.999),
		"amp_pos3": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos3": Vector3(0.500, 0.500, 0.500),
	},
	{
		"bone": "DEF-spine.003", "label": "spine_003",
		"amp_rot": Vector3(0.05739, 0.00000, 0.01222),
		"peak_rot": Vector3(0.987, 0.500, 0.029),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos": Vector3(0.500, 0.500, 0.500),
		"amp_rot2": Vector3(0.05091, 0.00000, 0.00926),
		"peak_rot2": Vector3(0.044, 0.500, 0.062),
		"amp_pos2": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos2": Vector3(0.500, 0.500, 0.500),
		"amp_rot3": Vector3(0.02420, 0.00000, 0.00000),
		"peak_rot3": Vector3(0.070, 0.500, 0.500),
		"amp_pos3": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos3": Vector3(0.500, 0.500, 0.500),
		"amp_scale": Vector3(0.03821, 0.06076, 0.02014),
		"peak_scale": Vector3(0.012, 0.511, 0.062),
		"amp_scale2": Vector3(0.03352, 0.05335, 0.01570),
		"peak_scale2": Vector3(0.058, 0.808, 0.067),
		"amp_scale3": Vector3(0.01672, 0.02573, 0.00905),
		"peak_scale3": Vector3(0.076, 0.910, 0.066),
	},
	{
		"bone": "DEF-upper_arm.L", "label": "upper_arm_l",
		"amp_rot": Vector3(0.00000, 0.00000, 0.00000),
		"peak_rot": Vector3(0.500, 0.500, 0.500),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos": Vector3(0.500, 0.500, 0.500),
		"amp_rot2": Vector3(0.03027, 0.01671, 0.01124),
		"peak_rot2": Vector3(0.088, 0.090, 0.850),
		"amp_pos2": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos2": Vector3(0.500, 0.500, 0.500),
		"amp_rot3": Vector3(0.02680, 0.01477, 0.00978),
		"peak_rot3": Vector3(0.086, 0.086, 0.921),
		"amp_pos3": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos3": Vector3(0.500, 0.500, 0.500),
	},
	{
		"bone": "DEF-spine.006", "label": "spine_006",
		"amp_rot": Vector3(0.01864, 0.01132, 0.02759),
		"peak_rot": Vector3(0.621, 0.011, 0.017),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos": Vector3(0.500, 0.500, 0.500),
		"amp_rot2": Vector3(0.03222, 0.01151, 0.02655),
		"peak_rot2": Vector3(0.871, 0.067, 0.069),
		"amp_pos2": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos2": Vector3(0.500, 0.500, 0.500),
		"amp_rot3": Vector3(0.01565, 0.00000, 0.01193),
		"peak_rot3": Vector3(0.951, 0.500, 0.086),
		"amp_pos3": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos3": Vector3(0.500, 0.500, 0.500),
	},
	{
		"bone": "DEF-thigh.L", "label": "thigh_l",
		"amp_rot": Vector3(0.01243, 0.03771, 0.01139),
		"peak_rot": Vector3(0.185, 0.619, 0.194),
		"amp_pos": Vector3(0.00000, 0.00205, 0.00000),
		"peak_pos": Vector3(0.500, 0.779, 0.500),
		"amp_rot2": Vector3(0.01089, 0.01245, 0.01075),
		"peak_rot2": Vector3(0.180, 0.891, 0.181),
		"amp_pos2": Vector3(0.00000, 0.00304, 0.00131),
		"peak_pos2": Vector3(0.500, 0.940, 0.194),
		"amp_rot3": Vector3(0.00000, 0.00000, 0.00000),
		"peak_rot3": Vector3(0.500, 0.500, 0.500),
		"amp_pos3": Vector3(0.00000, 0.00168, 0.00000),
		"peak_pos3": Vector3(0.500, 0.995, 0.500),
	},
	{
		"bone": "DEF-shin.R", "label": "shin_r",
		"amp_rot": Vector3(0.02463, 0.00000, 0.01884),
		"peak_rot": Vector3(0.357, 0.500, 0.039),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos": Vector3(0.500, 0.500, 0.500),
		"amp_rot2": Vector3(0.03967, 0.00000, 0.01106),
		"peak_rot2": Vector3(0.195, 0.500, 0.970),
		"amp_pos2": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos2": Vector3(0.500, 0.500, 0.500),
		"amp_rot3": Vector3(0.02198, 0.00000, 0.00000),
		"peak_rot3": Vector3(0.159, 0.500, 0.500),
		"amp_pos3": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos3": Vector3(0.500, 0.500, 0.500),
	},
	{
		"bone": "DEF-ass.L", "label": "ass_l",
		"amp_rot": Vector3(0.01128, 0.00000, 0.03553),
		"peak_rot": Vector3(0.079, 0.500, 0.115),
		"amp_pos": Vector3(0.00000, 0.00204, 0.00000),
		"peak_pos": Vector3(0.500, 0.779, 0.500),
		"amp_rot2": Vector3(0.00000, 0.00000, 0.01063),
		"peak_rot2": Vector3(0.500, 0.500, 0.133),
		"amp_pos2": Vector3(0.00000, 0.00304, 0.00130),
		"peak_pos2": Vector3(0.500, 0.940, 0.193),
		"amp_rot3": Vector3(0.00000, 0.00000, 0.00000),
		"peak_rot3": Vector3(0.500, 0.500, 0.500),
		"amp_pos3": Vector3(0.00000, 0.00168, 0.00000),
		"peak_pos3": Vector3(0.500, 0.995, 0.500),
	},
	{
		"bone": "DEF-ass.R", "label": "ass_r",
		"amp_rot": Vector3(0.01294, 0.00000, 0.02590),
		"peak_rot": Vector3(0.318, 0.500, 0.530),
		"amp_pos": Vector3(0.00000, 0.00124, 0.00123),
		"peak_pos": Vector3(0.500, 0.788, 0.255),
		"amp_rot2": Vector3(0.02090, 0.00000, 0.01701),
		"peak_rot2": Vector3(0.192, 0.500, 0.218),
		"amp_pos2": Vector3(0.00000, 0.00191, 0.00165),
		"peak_pos2": Vector3(0.500, 0.940, 0.189),
		"amp_rot3": Vector3(0.01153, 0.00000, 0.00938),
		"peak_rot3": Vector3(0.161, 0.500, 0.151),
		"amp_pos3": Vector3(0.00000, 0.00106, 0.00000),
		"peak_pos3": Vector3(0.500, 0.995, 0.500),
	},
	{
		"bone": "DEF-forearm.L", "label": "forearm_l",
		"amp_rot": Vector3(0.00000, 0.00000, 0.00000),
		"peak_rot": Vector3(0.500, 0.500, 0.500),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos": Vector3(0.500, 0.500, 0.500),
		"amp_rot2": Vector3(0.03698, 0.00000, 0.00000),
		"peak_rot2": Vector3(0.855, 0.500, 0.500),
		"amp_pos2": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos2": Vector3(0.500, 0.500, 0.500),
		"amp_rot3": Vector3(0.03354, 0.00000, 0.00000),
		"peak_rot3": Vector3(0.924, 0.500, 0.500),
		"amp_pos3": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos3": Vector3(0.500, 0.500, 0.500),
	},
	{
		"bone": "DEF-thigh.R", "label": "thigh_r",
		"amp_rot": Vector3(0.01400, 0.02481, 0.01037),
		"peak_rot": Vector3(0.288, 0.041, 0.714),
		"amp_pos": Vector3(0.00000, 0.00124, 0.00121),
		"peak_pos": Vector3(0.500, 0.787, 0.255),
		"amp_rot2": Vector3(0.02140, 0.01395, 0.01156),
		"peak_rot2": Vector3(0.190, 0.973, 0.933),
		"amp_pos2": Vector3(0.00000, 0.00190, 0.00162),
		"peak_pos2": Vector3(0.500, 0.940, 0.189),
		"amp_rot3": Vector3(0.01184, 0.00000, 0.00000),
		"peak_rot3": Vector3(0.161, 0.500, 0.500),
		"amp_pos3": Vector3(0.00000, 0.00105, 0.00000),
		"peak_pos3": Vector3(0.500, 0.995, 0.500),
	},
	{
		"bone": "DEF-upper_arm.R", "label": "upper_arm_r",
		"amp_rot": Vector3(0.01151, 0.00000, 0.00000),
		"peak_rot": Vector3(0.986, 0.500, 0.500),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos": Vector3(0.500, 0.500, 0.500),
		"amp_rot2": Vector3(0.01806, 0.01067, 0.00000),
		"peak_rot2": Vector3(0.062, 0.812, 0.500),
		"amp_pos2": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos2": Vector3(0.500, 0.500, 0.500),
		"amp_rot3": Vector3(0.01379, 0.00000, 0.00000),
		"peak_rot3": Vector3(0.078, 0.500, 0.500),
		"amp_pos3": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos3": Vector3(0.500, 0.500, 0.500),
	},
	{
		"bone": "DEF-forearm.R", "label": "forearm_r",
		"amp_rot": Vector3(0.00000, 0.00000, 0.00000),
		"peak_rot": Vector3(0.500, 0.500, 0.500),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos": Vector3(0.500, 0.500, 0.500),
		"amp_rot2": Vector3(0.02623, 0.00000, 0.00000),
		"peak_rot2": Vector3(0.831, 0.500, 0.500),
		"amp_pos2": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos2": Vector3(0.500, 0.500, 0.500),
		"amp_rot3": Vector3(0.02280, 0.00000, 0.00000),
		"peak_rot3": Vector3(0.917, 0.500, 0.500),
		"amp_pos3": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos3": Vector3(0.500, 0.500, 0.500),
	},
	{
		"bone": "DEF-foot.R", "label": "foot_r",
		"amp_rot": Vector3(0.00000, 0.01461, 0.00995),
		"peak_rot": Vector3(0.500, 0.278, 0.414),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos": Vector3(0.500, 0.500, 0.500),
		"amp_rot2": Vector3(0.01243, 0.02151, 0.01459),
		"peak_rot2": Vector3(0.198, 0.190, 0.199),
		"amp_pos2": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos2": Vector3(0.500, 0.500, 0.500),
		"amp_rot3": Vector3(0.00000, 0.01180, 0.00000),
		"peak_rot3": Vector3(0.500, 0.161, 0.500),
		"amp_pos3": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos3": Vector3(0.500, 0.500, 0.500),
	},
	{
		"bone": "DEF-teeth.T", "label": "teeth_t",
		"amp_rot": Vector3(0.00000, 0.00000, 0.00000),
		"peak_rot": Vector3(0.500, 0.500, 0.500),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos": Vector3(0.500, 0.500, 0.500),
		"amp_rot2": Vector3(0.00000, 0.00000, 0.00000),
		"peak_rot2": Vector3(0.500, 0.500, 0.500),
		"amp_pos2": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos2": Vector3(0.500, 0.500, 0.500),
		"amp_rot3": Vector3(0.00000, 0.00000, 0.00000),
		"peak_rot3": Vector3(0.500, 0.500, 0.500),
		"amp_pos3": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos3": Vector3(0.500, 0.500, 0.500),
	},
	{
		"bone": "DEF-hand.R", "label": "hand_r",
		"amp_rot": Vector3(0.00000, 0.00000, 0.00000),
		"peak_rot": Vector3(0.500, 0.500, 0.500),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos": Vector3(0.500, 0.500, 0.500),
		"amp_rot2": Vector3(0.00000, 0.00000, 0.02531),
		"peak_rot2": Vector3(0.500, 0.500, 0.854),
		"amp_pos2": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos2": Vector3(0.500, 0.500, 0.500),
		"amp_rot3": Vector3(0.00000, 0.00000, 0.02396),
		"peak_rot3": Vector3(0.500, 0.500, 0.924),
		"amp_pos3": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos3": Vector3(0.500, 0.500, 0.500),
	},
	{
		"bone": "DEF-hand.L", "label": "hand_l",
		"amp_rot": Vector3(0.00000, 0.00000, 0.00000),
		"peak_rot": Vector3(0.500, 0.500, 0.500),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos": Vector3(0.500, 0.500, 0.500),
		"amp_rot2": Vector3(0.00000, 0.00000, 0.02084),
		"peak_rot2": Vector3(0.500, 0.500, 0.118),
		"amp_pos2": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos2": Vector3(0.500, 0.500, 0.500),
		"amp_rot3": Vector3(0.00000, 0.00000, 0.01948),
		"peak_rot3": Vector3(0.500, 0.500, 0.094),
		"amp_pos3": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos3": Vector3(0.500, 0.500, 0.500),
	},
	{
		"bone": "DEF-shin.R.001", "label": "shin_r_001",
		"amp_rot": Vector3(0.00000, 0.01701, 0.00000),
		"peak_rot": Vector3(0.500, 0.307, 0.500),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos": Vector3(0.500, 0.500, 0.500),
		"amp_rot2": Vector3(0.00000, 0.02660, 0.00000),
		"peak_rot2": Vector3(0.500, 0.192, 0.500),
		"amp_pos2": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos2": Vector3(0.500, 0.500, 0.500),
		"amp_rot3": Vector3(0.00000, 0.01463, 0.00000),
		"peak_rot3": Vector3(0.500, 0.160, 0.500),
		"amp_pos3": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos3": Vector3(0.500, 0.500, 0.500),
	},
	{
		"bone": "DEF-thigh.L.001", "label": "thigh_l_001",
		"amp_rot": Vector3(0.00000, 0.01650, 0.00000),
		"peak_rot": Vector3(0.500, 0.169, 0.500),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos": Vector3(0.500, 0.500, 0.500),
		"amp_rot2": Vector3(0.00000, 0.01243, 0.00000),
		"peak_rot2": Vector3(0.500, 0.174, 0.500),
		"amp_pos2": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos2": Vector3(0.500, 0.500, 0.500),
		"amp_rot3": Vector3(0.00000, 0.00000, 0.00000),
		"peak_rot3": Vector3(0.500, 0.500, 0.500),
		"amp_pos3": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos3": Vector3(0.500, 0.500, 0.500),
	},
	{
		"bone": "DEF-breast.R", "label": "breast_r",
		"amp_rot": Vector3(0.01066, 0.00000, 0.00000),
		"peak_rot": Vector3(0.250, 0.500, 0.500),
		"amp_pos": Vector3(0.00000, 0.00398, 0.00199),
		"peak_pos": Vector3(0.500, 0.159, 0.167),
		"amp_rot2": Vector3(0.01957, 0.00000, 0.00000),
		"peak_rot2": Vector3(0.119, 0.500, 0.500),
		"amp_pos2": Vector3(0.00000, 0.00211, 0.00108),
		"peak_pos2": Vector3(0.500, 0.153, 0.160),
		"amp_rot3": Vector3(0.01095, 0.00000, 0.00000),
		"peak_rot3": Vector3(0.127, 0.500, 0.500),
		"amp_pos3": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos3": Vector3(0.500, 0.500, 0.500),
	},
	{
		"bone": "breast.R.004", "label": "breast_r_004",
		"amp_rot": Vector3(0.02943, 0.01259, 0.01361),
		"peak_rot": Vector3(0.344, 0.418, 0.029),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos": Vector3(0.500, 0.500, 0.500),
		"amp_rot2": Vector3(0.05556, 0.02244, 0.01720),
		"peak_rot2": Vector3(0.186, 0.186, 0.928),
		"amp_pos2": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos2": Vector3(0.500, 0.500, 0.500),
		"amp_rot3": Vector3(0.02407, 0.00904, 0.00000),
		"peak_rot3": Vector3(0.875, 0.873, 0.500),
		"amp_pos3": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos3": Vector3(0.500, 0.500, 0.500),
	},
	{
		"bone": "DEF-spine.001", "label": "spine_001",
		"amp_rot": Vector3(0.00000, 0.00000, 0.00000),
		"peak_rot": Vector3(0.500, 0.500, 0.500),
		"amp_pos": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos": Vector3(0.500, 0.500, 0.500),
		"amp_rot2": Vector3(0.00000, 0.00000, 0.00000),
		"peak_rot2": Vector3(0.500, 0.500, 0.500),
		"amp_pos2": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos2": Vector3(0.500, 0.500, 0.500),
		"amp_rot3": Vector3(0.00000, 0.00000, 0.00000),
		"peak_rot3": Vector3(0.500, 0.500, 0.500),
		"amp_pos3": Vector3(0.00000, 0.00000, 0.00000),
		"peak_pos3": Vector3(0.500, 0.500, 0.500),
		"amp_scale": Vector3(0.01890, 0.03488, 0.01848),
		"peak_scale": Vector3(0.869, 0.353, 0.871),
		"amp_scale2": Vector3(0.03470, 0.06694, 0.03399),
		"peak_scale2": Vector3(0.935, 0.182, 0.934),
		"amp_scale3": Vector3(0.01993, 0.03830, 0.01959),
		"peak_scale3": Vector3(0.982, 0.149, 0.981),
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
			_chan_dev(phase, ch["amp_rot"].x, ch["peak_rot"].x) + _chan2_dev(phase, ch["amp_rot2"].x, ch["peak_rot2"].x) + _chan3_dev(phase, ch["amp_rot3"].x, ch["peak_rot3"].x),
			_chan_dev(phase, ch["amp_rot"].y, ch["peak_rot"].y) + _chan2_dev(phase, ch["amp_rot2"].y, ch["peak_rot2"].y) + _chan3_dev(phase, ch["amp_rot3"].y, ch["peak_rot3"].y),
			_chan_dev(phase, ch["amp_rot"].z, ch["peak_rot"].z) + _chan2_dev(phase, ch["amp_rot2"].z, ch["peak_rot2"].z) + _chan3_dev(phase, ch["amp_rot3"].z, ch["peak_rot3"].z)
		)
		var pos := Vector3(
			_chan_dev(phase, ch["amp_pos"].x, ch["peak_pos"].x) + _chan2_dev(phase, ch["amp_pos2"].x, ch["peak_pos2"].x) + _chan3_dev(phase, ch["amp_pos3"].x, ch["peak_pos3"].x),
			_chan_dev(phase, ch["amp_pos"].y, ch["peak_pos"].y) + _chan2_dev(phase, ch["amp_pos2"].y, ch["peak_pos2"].y) + _chan3_dev(phase, ch["amp_pos3"].y, ch["peak_pos3"].y),
			_chan_dev(phase, ch["amp_pos"].z, ch["peak_pos"].z) + _chan2_dev(phase, ch["amp_pos2"].z, ch["peak_pos2"].z) + _chan3_dev(phase, ch["amp_pos3"].z, ch["peak_pos3"].z)
		)
		var scale := Vector3(
			1.0 + _chan_dev(phase, ch.get("amp_scale", Vector3.ZERO).x, ch.get("peak_scale", Vector3(0.5, 0.5, 0.5)).x) + _chan2_dev(phase, ch.get("amp_scale2", Vector3.ZERO).x, ch.get("peak_scale2", Vector3(0.5, 0.5, 0.5)).x) + _chan3_dev(phase, ch.get("amp_scale3", Vector3.ZERO).x, ch.get("peak_scale3", Vector3(0.5, 0.5, 0.5)).x),
			1.0 + _chan_dev(phase, ch.get("amp_scale", Vector3.ZERO).y, ch.get("peak_scale", Vector3(0.5, 0.5, 0.5)).y) + _chan2_dev(phase, ch.get("amp_scale2", Vector3.ZERO).y, ch.get("peak_scale2", Vector3(0.5, 0.5, 0.5)).y) + _chan3_dev(phase, ch.get("amp_scale3", Vector3.ZERO).y, ch.get("peak_scale3", Vector3(0.5, 0.5, 0.5)).y),
			1.0 + _chan_dev(phase, ch.get("amp_scale", Vector3.ZERO).z, ch.get("peak_scale", Vector3(0.5, 0.5, 0.5)).z) + _chan2_dev(phase, ch.get("amp_scale2", Vector3.ZERO).z, ch.get("peak_scale2", Vector3(0.5, 0.5, 0.5)).z) + _chan3_dev(phase, ch.get("amp_scale3", Vector3.ZERO).z, ch.get("peak_scale3", Vector3(0.5, 0.5, 0.5)).z)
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
	"DEF-ass.L": {"rot": Quaternion(0.510033, 0.114085, -0.201482, 0.828406), "pos": Vector3(0.084704, 0.091987, 0.072633), "scale": Vector3(0.589753, 0.611121, 0.614485)},
	"DEF-ass.R": {"rot": Quaternion(0.568540, -0.109665, 0.189888, 0.792892), "pos": Vector3(-0.058139, 0.103898, 0.041958), "scale": Vector3(0.589107, 0.612400, 0.613830)},
	"DEF-breast.L": {"rot": Quaternion(-0.023810, 0.230676, 0.972735, -0.002851), "pos": Vector3(0.091741, 0.101901, -0.047015), "scale": Vector3(1.000291, 0.998346, 1.001591)},
	"DEF-breast.R": {"rot": Quaternion(0.026104, 0.237753, 0.970893, 0.012589), "pos": Vector3(-0.089529, 0.103070, -0.045097), "scale": Vector3(1.002161, 0.998461, 0.999606)},
	"DEF-brow.B.L": {"rot": Quaternion(0.041148, 0.563806, 0.506498, 0.651068), "pos": Vector3(0.123332, 0.069157, 0.144624), "scale": Vector3(1.000155, 1.000004, 0.999842)},
	"DEF-brow.B.L.001": {"rot": Quaternion(-0.229497, 0.003119, 0.013888, 0.973205), "pos": Vector3(-0.000000, 0.034677, -0.000000), "scale": Vector3(0.999884, 1.000248, 0.999867)},
	"DEF-brow.B.L.002": {"rot": Quaternion(-0.258611, 0.007947, 0.051200, 0.964591), "pos": Vector3(-0.000000, 0.035312, 0.000000), "scale": Vector3(0.999980, 1.000144, 0.999876)},
	"DEF-brow.B.L.003": {"rot": Quaternion(-0.197276, 0.004232, 0.070490, 0.977801), "pos": Vector3(-0.000000, 0.020230, 0.000001), "scale": Vector3(1.000094, 0.999874, 1.000031)},
	"DEF-brow.B.L.004": {"rot": Quaternion(-0.432920, 0.111926, 0.894428, 0.007171), "pos": Vector3(0.032513, 0.073462, 0.181928), "scale": Vector3(1.000032, 1.000003, 0.999965)},
	"DEF-brow.B.R": {"rot": Quaternion(0.041149, -0.563807, -0.506497, 0.651068), "pos": Vector3(-0.123333, 0.069157, 0.144624), "scale": Vector3(1.000157, 0.999999, 0.999844)},
	"DEF-brow.B.R.001": {"rot": Quaternion(-0.229496, -0.003119, -0.013890, 0.973205), "pos": Vector3(-0.000000, 0.034678, -0.000000), "scale": Vector3(0.999879, 1.000258, 0.999864)},
	"DEF-brow.B.R.002": {"rot": Quaternion(-0.258605, -0.007945, -0.051190, 0.964593), "pos": Vector3(0.000000, 0.035312, -0.000001), "scale": Vector3(0.999980, 1.000146, 0.999874)},
	"DEF-brow.B.R.003": {"rot": Quaternion(-0.197294, -0.004234, -0.070504, 0.977797), "pos": Vector3(0.000000, 0.020229, 0.000001), "scale": Vector3(1.000091, 0.999881, 1.000028)},
	"DEF-brow.B.R.004": {"rot": Quaternion(0.432921, 0.111926, 0.894427, -0.007171), "pos": Vector3(-0.032514, 0.073462, 0.181928), "scale": Vector3(1.000031, 1.000004, 0.999965)},
	"DEF-brow.T.L": {"rot": Quaternion(-0.051969, -0.390877, -0.016612, 0.918825), "pos": Vector3(0.126827, 0.033003, 0.129647), "scale": Vector3(1.000004, 1.000001, 0.999996)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.646070, -0.312836, 0.189669, 0.669890), "pos": Vector3(0.131749, 0.101829, 0.123936), "scale": Vector3(0.999722, 1.000000, 1.000279)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.220012, -0.002739, 0.256101, 0.941275), "pos": Vector3(0.000001, 0.087774, -0.000000), "scale": Vector3(0.999871, 1.000245, 0.999885)},
	"DEF-brow.T.L.003": {"rot": Quaternion(0.791813, -0.218638, 0.554779, 0.132097), "pos": Vector3(0.030208, 0.097742, 0.200899), "scale": Vector3(1.000083, 1.000000, 0.999916)},
	"DEF-brow.T.R": {"rot": Quaternion(-0.051970, 0.390876, 0.016611, 0.918825), "pos": Vector3(-0.126827, 0.033004, 0.129647), "scale": Vector3(1.000005, 0.999998, 0.999997)},
	"DEF-brow.T.R.001": {"rot": Quaternion(0.646069, 0.312836, -0.189668, 0.669891), "pos": Vector3(-0.131750, 0.101829, 0.123936), "scale": Vector3(0.999721, 1.000001, 1.000278)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.220015, 0.002738, -0.256101, 0.941275), "pos": Vector3(-0.000001, 0.087774, 0.000000), "scale": Vector3(0.999868, 1.000249, 0.999882)},
	"DEF-brow.T.R.003": {"rot": Quaternion(0.791814, 0.218637, -0.554778, 0.132096), "pos": Vector3(-0.030207, 0.097742, 0.200899), "scale": Vector3(1.000083, 1.000000, 0.999917)},
	"DEF-cheek.B.L": {"rot": Quaternion(-0.564684, -0.295415, -0.342874, 0.690145), "pos": Vector3(0.033815, -0.059402, 0.194184), "scale": Vector3(0.999752, 1.000000, 1.000248)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.652916, 0.000209, 0.079147, 0.753283), "pos": Vector3(-0.000000, 0.113510, 0.000000), "scale": Vector3(1.000307, 0.999736, 0.999957)},
	"DEF-cheek.B.R": {"rot": Quaternion(-0.564684, 0.295415, 0.342874, 0.690145), "pos": Vector3(-0.033815, -0.059402, 0.194184), "scale": Vector3(0.999752, 1.000001, 1.000247)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.652918, -0.000208, -0.079147, 0.753282), "pos": Vector3(0.000001, 0.113511, -0.000000), "scale": Vector3(1.000307, 0.999737, 0.999956)},
	"DEF-cheek.T.L": {"rot": Quaternion(0.809928, -0.362124, -0.417310, 0.196815), "pos": Vector3(0.126827, 0.033003, 0.129647), "scale": Vector3(1.000207, 1.000002, 0.999791)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.367871, 0.008737, 0.498822, 0.784711), "pos": Vector3(0.000000, 0.074058, -0.000000), "scale": Vector3(0.999929, 1.000186, 0.999886)},
	"DEF-cheek.T.R": {"rot": Quaternion(0.809928, 0.362122, 0.417311, 0.196816), "pos": Vector3(-0.126827, 0.033004, 0.129647), "scale": Vector3(1.000209, 0.999999, 0.999793)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.367874, -0.008739, -0.498822, 0.784710), "pos": Vector3(0.000001, 0.074058, -0.000000), "scale": Vector3(0.999930, 1.000186, 0.999884)},
	"DEF-chin": {"rot": Quaternion(-0.680225, 0.000003, 0.000002, 0.733004), "pos": Vector3(-0.000000, 0.178154, -0.000001), "scale": Vector3(0.999668, 1.000004, 1.000329)},
	"DEF-chin.001": {"rot": Quaternion(-0.531666, -0.000003, -0.000005, 0.846954), "pos": Vector3(0.000000, 0.022957, -0.000000), "scale": Vector3(1.000131, 0.999608, 1.000262)},
	"DEF-chin.L": {"rot": Quaternion(-0.487802, 0.002517, 0.271480, 0.829663), "pos": Vector3(-0.000000, 0.088358, -0.000000), "scale": Vector3(1.000016, 0.999952, 1.000033)},
	"DEF-chin.R": {"rot": Quaternion(-0.487802, -0.002516, -0.271480, 0.829663), "pos": Vector3(-0.000000, 0.088359, 0.000000), "scale": Vector3(1.000017, 0.999951, 1.000032)},
	"DEF-ear.L": {"rot": Quaternion(-0.008924, -0.100294, -0.076266, 0.991990), "pos": Vector3(0.136242, -0.013793, 0.054824), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L.001": {"rot": Quaternion(-0.404915, -0.002732, -0.173976, 0.897646), "pos": Vector3(0.000000, 0.045570, -0.000001), "scale": Vector3(0.999806, 1.000000, 1.000194)},
	"DEF-ear.L.002": {"rot": Quaternion(0.873693, 0.008443, 0.371889, -0.313509), "pos": Vector3(0.009500, 0.064058, -0.021941), "scale": Vector3(1.000053, 1.000002, 0.999945)},
	"DEF-ear.L.003": {"rot": Quaternion(-0.536037, 0.003576, -0.193036, 0.821820), "pos": Vector3(-0.000001, 0.041812, 0.000000), "scale": Vector3(0.999988, 0.999768, 1.000245)},
	"DEF-ear.L.004": {"rot": Quaternion(0.660283, 0.002851, 0.261832, 0.703890), "pos": Vector3(0.010692, 0.000264, -0.027301), "scale": Vector3(0.999707, 1.000000, 1.000292)},
	"DEF-ear.R": {"rot": Quaternion(-0.008924, 0.100293, 0.076266, 0.991990), "pos": Vector3(-0.136241, -0.013793, 0.054823), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R.001": {"rot": Quaternion(-0.404915, 0.002732, 0.173975, 0.897647), "pos": Vector3(0.000000, 0.045570, 0.000000), "scale": Vector3(0.999806, 1.000000, 1.000195)},
	"DEF-ear.R.002": {"rot": Quaternion(0.873693, -0.008441, -0.371888, -0.313511), "pos": Vector3(-0.009501, 0.064059, -0.021940), "scale": Vector3(1.000054, 1.000001, 0.999946)},
	"DEF-ear.R.003": {"rot": Quaternion(-0.536038, -0.003575, 0.193038, 0.821819), "pos": Vector3(0.000001, 0.041812, -0.000000), "scale": Vector3(0.999982, 0.999777, 1.000240)},
	"DEF-ear.R.004": {"rot": Quaternion(0.660283, -0.002851, -0.261832, 0.703891), "pos": Vector3(-0.010693, 0.000264, -0.027301), "scale": Vector3(0.999708, 0.999998, 1.000293)},
	"DEF-eye.L": {"rot": Quaternion(0.037574, 0.722382, 0.690390, 0.010705), "pos": Vector3(0.058228, 0.042087, 0.128848), "scale": Vector3(1.000001, 0.999999, 1.000000)},
	"DEF-eye.R": {"rot": Quaternion(-0.037575, 0.722382, 0.690390, -0.010705), "pos": Vector3(-0.058228, 0.042087, 0.128847), "scale": Vector3(1.000001, 1.000000, 1.000000)},
	"DEF-eye_iris.L": {"rot": Quaternion(0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(0.000000, 0.035796, -0.000000), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-eye_iris.R": {"rot": Quaternion(0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, 0.035797, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_master.L": {"rot": Quaternion(-0.002288, 0.000001, -0.022686, 0.999740), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000001, 0.999998, 1.000000)},
	"DEF-eye_master.R": {"rot": Quaternion(-0.002288, -0.000001, 0.022686, 0.999740), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(1.000001, 0.999999, 1.000000)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.177288, -0.020636, 0.005236, 0.983929), "pos": Vector3(-0.000727, 0.070365, 0.000248), "scale": Vector3(1.000058, 1.000339, 0.999607)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.177289, 0.020636, -0.005236, 0.983929), "pos": Vector3(0.000727, 0.070364, 0.000248), "scale": Vector3(1.000057, 1.000341, 0.999607)},
	"DEF-f_index.02.L": {"rot": Quaternion(0.085245, 0.008379, -0.015651, 0.996202), "pos": Vector3(0.000000, 0.050258, -0.000003), "scale": Vector3(1.000039, 1.001336, 0.998624)},
	"DEF-f_index.02.R": {"rot": Quaternion(0.085243, -0.008379, 0.015650, 0.996202), "pos": Vector3(0.000000, 0.050608, -0.000002), "scale": Vector3(1.000039, 1.001334, 0.998624)},
	"DEF-f_index.03.L": {"rot": Quaternion(0.204747, 0.009126, 0.007176, 0.978746), "pos": Vector3(0.000000, 0.027773, -0.000005), "scale": Vector3(0.999975, 1.003340, 0.996696)},
	"DEF-f_index.03.R": {"rot": Quaternion(0.204748, -0.009126, -0.007175, 0.978746), "pos": Vector3(-0.000000, 0.027966, -0.000006), "scale": Vector3(0.999975, 1.003341, 0.996696)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.115774, -0.070255, 0.104931, 0.985216), "pos": Vector3(0.000072, 0.071169, -0.000398), "scale": Vector3(0.999826, 1.000455, 0.999723)},
	"DEF-f_middle.01.R": {"rot": Quaternion(0.115775, 0.070255, -0.104931, 0.985216), "pos": Vector3(-0.000070, 0.071171, -0.000397), "scale": Vector3(0.999825, 1.000457, 0.999724)},
	"DEF-f_middle.02.L": {"rot": Quaternion(0.102412, 0.027005, -0.027350, 0.993999), "pos": Vector3(0.000000, 0.059835, -0.000005), "scale": Vector3(1.000029, 1.000898, 0.999071)},
	"DEF-f_middle.02.R": {"rot": Quaternion(0.102409, -0.027005, 0.027351, 0.994000), "pos": Vector3(0.000000, 0.060250, -0.000004), "scale": Vector3(1.000030, 1.000893, 0.999070)},
	"DEF-f_middle.03.L": {"rot": Quaternion(0.195352, -0.025894, 0.009170, 0.980349), "pos": Vector3(0.000000, 0.025068, -0.000005), "scale": Vector3(1.000044, 1.002828, 0.997134)},
	"DEF-f_middle.03.R": {"rot": Quaternion(0.195354, 0.025894, -0.009171, 0.980348), "pos": Vector3(0.000000, 0.025242, -0.000005), "scale": Vector3(1.000046, 1.002834, 0.997135)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(0.083243, -0.056991, 0.195512, 0.975499), "pos": Vector3(0.000706, 0.072496, 0.000075), "scale": Vector3(0.999623, 1.000572, 0.999811)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(0.083244, 0.056992, -0.195512, 0.975499), "pos": Vector3(-0.000705, 0.072495, 0.000074), "scale": Vector3(0.999622, 1.000573, 0.999811)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(0.093015, -0.031556, 0.049856, 0.993915), "pos": Vector3(0.000001, 0.044283, -0.000003), "scale": Vector3(0.999967, 1.000722, 0.999307)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(0.093015, 0.031555, -0.049855, 0.993915), "pos": Vector3(-0.000001, 0.044592, -0.000003), "scale": Vector3(0.999967, 1.000716, 0.999306)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(0.186667, -0.031152, 0.020680, 0.981711), "pos": Vector3(0.000000, 0.019635, -0.000005), "scale": Vector3(1.000201, 1.002201, 0.997610)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(0.186665, 0.031152, -0.020680, 0.981712), "pos": Vector3(-0.000001, 0.019773, -0.000006), "scale": Vector3(1.000202, 1.002196, 0.997611)},
	"DEF-f_ring.01.L": {"rot": Quaternion(0.094584, -0.002935, 0.164200, 0.981878), "pos": Vector3(0.000612, 0.072232, -0.000169), "scale": Vector3(0.999673, 1.000526, 0.999807)},
	"DEF-f_ring.01.R": {"rot": Quaternion(0.094585, 0.002934, -0.164201, 0.981877), "pos": Vector3(-0.000611, 0.072231, -0.000169), "scale": Vector3(0.999673, 1.000525, 0.999807)},
	"DEF-f_ring.02.L": {"rot": Quaternion(0.093289, -0.002369, 0.006914, 0.995612), "pos": Vector3(-0.000001, 0.060165, -0.000004), "scale": Vector3(0.999985, 1.000564, 0.999446)},
	"DEF-f_ring.02.R": {"rot": Quaternion(0.093290, 0.002369, -0.006915, 0.995612), "pos": Vector3(-0.000000, 0.060584, -0.000004), "scale": Vector3(0.999984, 1.000566, 0.999447)},
	"DEF-f_ring.03.L": {"rot": Quaternion(0.196212, -0.062072, 0.017167, 0.978444), "pos": Vector3(0.000002, 0.023719, -0.000005), "scale": Vector3(1.000275, 1.002532, 0.997201)},
	"DEF-f_ring.03.R": {"rot": Quaternion(0.196211, 0.062072, -0.017164, 0.978445), "pos": Vector3(-0.000001, 0.023885, -0.000004), "scale": Vector3(1.000276, 1.002528, 0.997199)},
	"DEF-foot.L": {"rot": Quaternion(-0.587052, -0.068691, 0.014009, 0.806508), "pos": Vector3(0.000000, 0.238056, 0.000001), "scale": Vector3(0.955165, 0.966785, 1.087264)},
	"DEF-foot.R": {"rot": Quaternion(-0.193575, -0.187715, 0.269154, 0.924580), "pos": Vector3(0.000001, 0.238055, -0.000003), "scale": Vector3(1.001049, 1.020515, 0.981566)},
	"DEF-forearm.L": {"rot": Quaternion(0.641090, 0.091664, -0.085921, 0.757112), "pos": Vector3(0.018671, 0.113730, -0.019751), "scale": Vector3(0.969601, 0.969601, 0.969601)},
	"DEF-forearm.L.001": {"rot": Quaternion(0.000001, 0.241927, -0.000001, 0.970294), "pos": Vector3(-0.001328, 0.098307, 0.008544), "scale": Vector3(1.137948, 1.075772, 0.854644)},
	"DEF-forearm.R": {"rot": Quaternion(0.702558, -0.100196, 0.096577, 0.697887), "pos": Vector3(0.016268, 0.117065, -0.030577), "scale": Vector3(0.894069, 1.274313, 1.036153)},
	"DEF-forearm.R.001": {"rot": Quaternion(0.014770, -0.422243, -0.001703, 0.906361), "pos": Vector3(-0.006545, 0.089021, 0.026838), "scale": Vector3(0.922498, 1.015665, 1.057083)},
	"DEF-forehead.L": {"rot": Quaternion(0.705473, -0.012429, 0.705351, 0.068073), "pos": Vector3(0.035284, 0.142044, 0.197388), "scale": Vector3(1.000191, 0.999999, 0.999811)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.768527, -0.013522, 0.621028, 0.153322), "pos": Vector3(0.081554, 0.144210, 0.181654), "scale": Vector3(1.000159, 0.999999, 0.999842)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.937076, -0.048586, 0.345072, 0.021296), "pos": Vector3(0.135652, 0.138548, 0.123702), "scale": Vector3(0.999972, 0.999994, 1.000034)},
	"DEF-forehead.R": {"rot": Quaternion(0.705476, 0.012429, -0.705347, 0.068073), "pos": Vector3(-0.035283, 0.142044, 0.197388), "scale": Vector3(1.000191, 1.000000, 0.999810)},
	"DEF-forehead.R.001": {"rot": Quaternion(0.768527, 0.013522, -0.621028, 0.153323), "pos": Vector3(-0.081553, 0.144210, 0.181655), "scale": Vector3(1.000163, 0.999990, 0.999846)},
	"DEF-forehead.R.002": {"rot": Quaternion(0.937076, 0.048587, -0.345072, 0.021293), "pos": Vector3(-0.135653, 0.138547, 0.123701), "scale": Vector3(0.999971, 0.999996, 1.000032)},
	"DEF-hand.L": {"rot": Quaternion(0.205657, 0.248237, 0.369099, 0.871694), "pos": Vector3(-0.004557, 0.091402, 0.008098), "scale": Vector3(0.932097, 1.150714, 0.920029)},
	"DEF-hand.R": {"rot": Quaternion(-0.078259, -0.420115, 0.126553, 0.895189), "pos": Vector3(0.016200, 0.088415, 0.018931), "scale": Vector3(0.949221, 0.949221, 0.949221)},
	"DEF-jaw": {"rot": Quaternion(-0.410721, 0.000001, -0.000001, 0.911761), "pos": Vector3(-0.000001, 0.135588, 0.048108), "scale": Vector3(0.999616, 1.000001, 1.000383)},
	"DEF-jaw.L": {"rot": Quaternion(0.290786, -0.046991, 0.162158, 0.941775), "pos": Vector3(0.135876, 0.000000, -0.000000), "scale": Vector3(0.999848, 1.000001, 1.000153)},
	"DEF-jaw.L.001": {"rot": Quaternion(-0.300664, 0.000706, 0.160913, 0.940057), "pos": Vector3(0.000001, 0.068086, 0.000001), "scale": Vector3(0.999904, 1.000089, 1.000006)},
	"DEF-jaw.R": {"rot": Quaternion(0.290786, 0.046991, -0.162157, 0.941775), "pos": Vector3(-0.135878, 0.000000, 0.000000), "scale": Vector3(0.999848, 1.000000, 1.000153)},
	"DEF-jaw.R.001": {"rot": Quaternion(-0.300664, -0.000706, -0.160915, 0.940057), "pos": Vector3(-0.000001, 0.068086, 0.000000), "scale": Vector3(0.999903, 1.000091, 1.000006)},
	"DEF-jaw_master": {"rot": Quaternion(0.949135, -0.000000, 0.000000, 0.314870), "pos": Vector3(0.000001, 0.014012, 0.065753), "scale": Vector3(1.000000, 1.000000, 0.999999)},
	"DEF-lid.B.L": {"rot": Quaternion(0.219514, -0.554541, 0.630182, 0.497160), "pos": Vector3(0.020569, 0.039417, -0.007267), "scale": Vector3(1.000132, 0.999924, 0.999948)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.106805, -0.017451, -0.129143, 0.985703), "pos": Vector3(0.000001, 0.009839, 0.000000), "scale": Vector3(0.999861, 1.000274, 0.999864)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.244232, -0.025420, -0.152327, 0.957341), "pos": Vector3(-0.000001, 0.012902, -0.000000), "scale": Vector3(0.999971, 1.000117, 0.999910)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.022194, -0.014015, -0.329730, 0.943710), "pos": Vector3(0.000000, 0.014824, -0.000001), "scale": Vector3(0.999994, 0.999836, 1.000172)},
	"DEF-lid.B.R": {"rot": Quaternion(-0.219516, -0.554542, 0.630175, -0.497167), "pos": Vector3(-0.020569, 0.039418, -0.007266), "scale": Vector3(1.000100, 0.999984, 0.999915)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.106807, 0.017453, 0.129125, 0.985705), "pos": Vector3(-0.000000, 0.009840, 0.000000), "scale": Vector3(0.999906, 1.000183, 0.999911)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.244238, 0.025417, 0.152344, 0.957337), "pos": Vector3(-0.000000, 0.012902, -0.000000), "scale": Vector3(0.999945, 1.000164, 0.999891)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.022207, 0.014020, 0.329727, 0.943711), "pos": Vector3(0.000000, 0.014823, 0.000000), "scale": Vector3(1.000008, 0.999793, 1.000200)},
	"DEF-lid.T.L": {"rot": Quaternion(0.590258, 0.386585, -0.005261, 0.708604), "pos": Vector3(-0.021218, 0.034005, -0.000833), "scale": Vector3(0.999985, 1.000021, 0.999995)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.143611, 0.034837, -0.359291, 0.921451), "pos": Vector3(-0.000000, 0.011556, 0.000000), "scale": Vector3(0.999893, 1.000320, 0.999787)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.170077, 0.033700, -0.198952, 0.964550), "pos": Vector3(0.000001, 0.016795, 0.000000), "scale": Vector3(0.999871, 1.000248, 0.999881)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.245794, 0.000145, -0.316470, 0.916205), "pos": Vector3(-0.000001, 0.011414, -0.000000), "scale": Vector3(1.000091, 0.999735, 1.000173)},
	"DEF-lid.T.R": {"rot": Quaternion(0.590248, -0.386589, 0.005262, 0.708610), "pos": Vector3(0.021219, 0.034006, -0.000833), "scale": Vector3(0.999964, 1.000060, 0.999975)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.143620, -0.034834, 0.359290, 0.921450), "pos": Vector3(0.000001, 0.011554, 0.000000), "scale": Vector3(0.999896, 1.000294, 0.999811)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.170054, -0.033698, 0.198912, 0.964562), "pos": Vector3(-0.000001, 0.016798, 0.000000), "scale": Vector3(0.999895, 1.000200, 0.999903)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.245806, -0.000152, 0.316513, 0.916187), "pos": Vector3(0.000001, 0.011413, -0.000000), "scale": Vector3(1.000057, 0.999815, 1.000129)},
	"DEF-lip.B.L": {"rot": Quaternion(-0.479802, -0.441013, -0.415623, 0.634472), "pos": Vector3(0.000000, -0.071062, 0.208979), "scale": Vector3(0.999817, 0.999990, 1.000193)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.085825, 0.029633, 0.159529, 0.983009), "pos": Vector3(-0.000000, 0.018577, -0.000000), "scale": Vector3(1.000019, 0.999925, 1.000056)},
	"DEF-lip.B.R": {"rot": Quaternion(-0.479801, 0.441013, 0.415618, 0.634476), "pos": Vector3(0.000000, -0.071062, 0.208979), "scale": Vector3(0.999806, 1.000013, 1.000182)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.085819, -0.029632, -0.159530, 0.983009), "pos": Vector3(-0.000001, 0.018579, -0.000001), "scale": Vector3(1.000039, 0.999882, 1.000079)},
	"DEF-lip.T.L": {"rot": Quaternion(-0.635532, -0.380238, -0.407513, 0.534276), "pos": Vector3(0.000001, -0.052668, 0.216828), "scale": Vector3(0.999789, 0.999999, 1.000211)},
	"DEF-lip.T.L.001": {"rot": Quaternion(0.000499, -0.081703, 0.194699, 0.977454), "pos": Vector3(-0.000000, 0.019884, -0.000000), "scale": Vector3(1.000002, 0.999926, 1.000072)},
	"DEF-lip.T.R": {"rot": Quaternion(-0.635526, 0.380244, 0.407511, 0.534281), "pos": Vector3(0.000001, -0.052668, 0.216828), "scale": Vector3(0.999786, 1.000004, 1.000209)},
	"DEF-lip.T.R.001": {"rot": Quaternion(0.000482, 0.081706, -0.194712, 0.977451), "pos": Vector3(-0.000001, 0.019886, 0.000000), "scale": Vector3(1.000005, 0.999921, 1.000074)},
	"DEF-nose": {"rot": Quaternion(0.975797, 0.000002, 0.000000, 0.218677), "pos": Vector3(0.000000, 0.044404, 0.198851), "scale": Vector3(0.999772, 0.999997, 1.000230)},
	"DEF-nose.001": {"rot": Quaternion(-0.143655, 0.000000, 0.000003, 0.989628), "pos": Vector3(-0.000000, 0.028350, 0.000000), "scale": Vector3(0.999948, 1.000065, 0.999987)},
	"DEF-nose.002": {"rot": Quaternion(0.969683, -0.000003, -0.000001, -0.244366), "pos": Vector3(0.000001, -0.009575, 0.236257), "scale": Vector3(0.999756, 1.000014, 1.000230)},
	"DEF-nose.003": {"rot": Quaternion(0.257623, 0.000001, -0.000005, 0.966246), "pos": Vector3(-0.000000, 0.019784, 0.000001), "scale": Vector3(0.999912, 1.000070, 1.000018)},
	"DEF-nose.004": {"rot": Quaternion(0.995796, -0.000004, 0.000001, 0.091597), "pos": Vector3(-0.000000, -0.035138, 0.213786), "scale": Vector3(0.999797, 1.000005, 1.000198)},
	"DEF-nose.L": {"rot": Quaternion(-0.000049, -0.177226, 0.008011, 0.984138), "pos": Vector3(0.000000, 0.057657, -0.000001), "scale": Vector3(1.000001, 0.999998, 1.000001)},
	"DEF-nose.L.001": {"rot": Quaternion(-0.134873, 0.815434, 0.498774, 0.260962), "pos": Vector3(0.021421, -0.030378, 0.203103), "scale": Vector3(0.999735, 0.999999, 1.000265)},
	"DEF-nose.R": {"rot": Quaternion(-0.000050, 0.177225, -0.008009, 0.984138), "pos": Vector3(0.000000, 0.057656, 0.000001), "scale": Vector3(1.000002, 0.999998, 1.000001)},
	"DEF-nose.R.001": {"rot": Quaternion(0.134873, 0.815434, 0.498775, -0.260962), "pos": Vector3(-0.021421, -0.030378, 0.203103), "scale": Vector3(0.999735, 1.000001, 1.000265)},
	"DEF-palm.01.L": {"rot": Quaternion(0.012483, 0.735519, 0.073815, 0.673355), "pos": Vector3(-0.002439, 0.022886, 0.013470), "scale": Vector3(0.999999, 1.000000, 1.000001)},
	"DEF-palm.01.R": {"rot": Quaternion(0.012482, -0.735520, -0.073815, 0.673355), "pos": Vector3(0.002438, 0.022886, 0.013470), "scale": Vector3(0.999999, 1.000000, 1.000001)},
	"DEF-palm.02.L": {"rot": Quaternion(-0.003359, 0.740178, -0.008756, 0.672345), "pos": Vector3(-0.005717, 0.026009, 0.000295), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.02.R": {"rot": Quaternion(-0.003358, -0.740178, 0.008756, 0.672345), "pos": Vector3(0.005717, 0.026009, 0.000294), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-palm.03.L": {"rot": Quaternion(-0.026702, 0.705052, -0.051861, 0.706752), "pos": Vector3(-0.006327, 0.025456, -0.012324), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.03.R": {"rot": Quaternion(-0.026702, -0.705052, 0.051862, 0.706752), "pos": Vector3(0.006326, 0.025457, -0.012324), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-palm.04.L": {"rot": Quaternion(-0.035085, 0.741244, -0.079435, 0.665595), "pos": Vector3(-0.005608, 0.023180, -0.024621), "scale": Vector3(0.999999, 1.000000, 1.000000)},
	"DEF-palm.04.R": {"rot": Quaternion(-0.035085, -0.741244, 0.079435, 0.665594), "pos": Vector3(0.005606, 0.023180, -0.024621), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-pelvis.L": {"rot": Quaternion(0.217972, 0.897527, 0.272406, -0.269680), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(1.011163, 0.970846, 1.020229)},
	"DEF-pelvis.R": {"rot": Quaternion(-0.183645, 0.905143, 0.261876, 0.280019), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(0.991740, 1.028830, 0.981743)},
	"DEF-shin.L": {"rot": Quaternion(0.655902, -0.166635, -0.032115, 0.735523), "pos": Vector3(0.000002, 0.230031, -0.000010), "scale": Vector3(1.062532, 0.921509, 1.021681)},
	"DEF-shin.L.001": {"rot": Quaternion(0.000000, -0.068946, -0.000000, 0.997620), "pos": Vector3(-0.000001, 0.238055, -0.000001), "scale": Vector3(0.999999, 1.000000, 1.000000)},
	"DEF-shin.R": {"rot": Quaternion(0.551965, 0.313858, -0.188198, 0.749272), "pos": Vector3(-0.000006, 0.230031, -0.000007), "scale": Vector3(1.057074, 0.974719, 0.972210)},
	"DEF-shin.R.001": {"rot": Quaternion(0.000000, -0.188343, -0.000000, 0.982103), "pos": Vector3(0.000000, 0.238055, -0.000000), "scale": Vector3(0.999999, 1.000001, 1.000000)},
	"DEF-shoulder.L": {"rot": Quaternion(-0.420531, -0.417992, -0.571161, 0.567636), "pos": Vector3(0.031841, 0.115812, 0.003465), "scale": Vector3(1.000886, 1.001249, 0.998094)},
	"DEF-shoulder.R": {"rot": Quaternion(-0.417992, 0.420531, 0.567636, 0.571161), "pos": Vector3(-0.025099, 0.089769, 0.009417), "scale": Vector3(1.000886, 1.001249, 0.998093)},
	"DEF-spine": {"rot": Quaternion(0.976891, -0.089633, 0.132757, -0.141511), "pos": Vector3(0.022889, 0.509509, 0.628075), "scale": Vector3(1.717155, 1.630781, 1.614355)},
	"DEF-spine.001": {"rot": Quaternion(-0.474473, -0.007408, -0.066368, 0.877733), "pos": Vector3(0.000002, 0.148357, -0.000002), "scale": Vector3(1.205621, 0.693149, 1.196823)},
	"DEF-spine.002": {"rot": Quaternion(-0.225747, 0.015092, 0.128190, 0.965597), "pos": Vector3(-0.000003, 0.140017, 0.000002), "scale": Vector3(0.657296, 0.766166, 0.744312)},
	"DEF-spine.003": {"rot": Quaternion(-0.156952, -0.140912, -0.042981, 0.976556), "pos": Vector3(0.000001, 0.115111, -0.000005), "scale": Vector3(0.772213, 1.052402, 0.831887)},
	"DEF-spine.004": {"rot": Quaternion(0.428010, 0.109004, -0.061842, 0.895043), "pos": Vector3(0.000006, 0.106375, 0.000011), "scale": Vector3(1.008319, 0.993234, 0.998580)},
	"DEF-spine.005": {"rot": Quaternion(-0.017590, -0.443677, 0.008575, 0.895973), "pos": Vector3(0.000002, 0.067644, 0.000002), "scale": Vector3(0.996872, 1.006591, 0.996626)},
	"DEF-spine.006": {"rot": Quaternion(0.089873, -0.300482, 0.362981, 0.877427), "pos": Vector3(-0.000023, 0.067489, -0.000001), "scale": Vector3(0.946787, 0.945230, 0.947322)},
	"DEF-teeth.B": {"rot": Quaternion(0.884117, -0.000000, -0.000000, 0.467266), "pos": Vector3(-0.000001, 0.146239, -0.054981), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-teeth.T": {"rot": Quaternion(-0.721881, -0.000000, -0.000000, 0.692017), "pos": Vector3(0.000001, -0.039928, 0.202464), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-temple.L": {"rot": Quaternion(0.995009, -0.093291, 0.010780, -0.033733), "pos": Vector3(0.149500, 0.086285, 0.070849), "scale": Vector3(0.999818, 1.000001, 1.000181)},
	"DEF-temple.R": {"rot": Quaternion(0.995009, 0.093291, -0.010779, -0.033734), "pos": Vector3(-0.149501, 0.086284, 0.070849), "scale": Vector3(0.999819, 1.000000, 1.000181)},
	"DEF-thigh.L": {"rot": Quaternion(-0.070738, 0.267468, 0.083885, 0.957299), "pos": Vector3(0.084251, 0.090405, 0.072388), "scale": Vector3(0.584059, 0.631436, 0.600752)},
	"DEF-thigh.L.001": {"rot": Quaternion(-0.000000, -0.249421, 0.000000, 0.968395), "pos": Vector3(-0.000000, 0.230022, 0.000001), "scale": Vector3(1.000000, 1.000000, 0.999999)},
	"DEF-thigh.R": {"rot": Quaternion(-0.044934, -0.244878, -0.014718, 0.968400), "pos": Vector3(-0.057677, 0.102370, 0.041486), "scale": Vector3(0.572521, 0.653252, 0.592248)},
	"DEF-thigh.R.001": {"rot": Quaternion(0.000000, 0.337537, -0.000000, 0.941312), "pos": Vector3(0.000001, 0.230021, 0.000003), "scale": Vector3(0.999999, 1.000001, 0.999999)},
	"DEF-thumb.01.L": {"rot": Quaternion(-0.029086, 0.715894, 0.137754, 0.683866), "pos": Vector3(0.000176, -0.002317, 0.013892), "scale": Vector3(1.000038, 0.999636, 1.000322)},
	"DEF-thumb.01.R": {"rot": Quaternion(-0.029086, -0.715894, -0.137754, 0.683866), "pos": Vector3(-0.000176, -0.002317, 0.013891), "scale": Vector3(1.000039, 0.999635, 1.000321)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.120067, 0.061799, -0.034640, 0.990235), "pos": Vector3(-0.000002, 0.084564, 0.000001), "scale": Vector3(0.999978, 0.999852, 1.000173)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.120069, -0.061799, 0.034640, 0.990235), "pos": Vector3(0.000002, 0.085154, 0.000002), "scale": Vector3(0.999978, 0.999854, 1.000172)},
	"DEF-thumb.03.L": {"rot": Quaternion(-0.018314, -0.017475, -0.020818, 0.999463), "pos": Vector3(0.000001, 0.030636, 0.000000), "scale": Vector3(0.999996, 0.999152, 1.000859)},
	"DEF-thumb.03.R": {"rot": Quaternion(-0.018315, 0.017475, 0.020816, 0.999463), "pos": Vector3(-0.000000, 0.030849, 0.000001), "scale": Vector3(0.999996, 0.999144, 1.000859)},
	"DEF-toe.L": {"rot": Quaternion(-0.000118, 0.982487, -0.186329, 0.000073), "pos": Vector3(0.000001, 0.126797, 0.000000), "scale": Vector3(0.999390, 1.000975, 0.999636)},
	"DEF-toe.R": {"rot": Quaternion(0.000031, 0.982415, -0.186711, 0.000045), "pos": Vector3(0.000000, 0.126796, 0.000001), "scale": Vector3(0.999524, 1.000759, 0.999718)},
	"DEF-tongue": {"rot": Quaternion(0.928342, -0.000001, 0.000001, 0.371727), "pos": Vector3(-0.000000, 0.134071, -0.046123), "scale": Vector3(1.000001, 0.999999, 1.000001)},
	"DEF-tongue.001": {"rot": Quaternion(-0.179157, 0.000000, -0.000001, 0.983821), "pos": Vector3(0.000000, 0.025104, -0.000000), "scale": Vector3(0.999999, 1.000044, 0.999958)},
	"DEF-tongue.002": {"rot": Quaternion(-0.355395, -0.000000, -0.000002, 0.934716), "pos": Vector3(-0.000000, 0.033329, -0.000000), "scale": Vector3(0.999997, 0.999935, 1.000068)},
	"DEF-upper_arm.L": {"rot": Quaternion(0.656588, -0.521700, 0.233939, -0.491928), "pos": Vector3(-0.001492, 0.111716, -0.012523), "scale": Vector3(0.955587, 0.955587, 0.955587)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(0.000000, 0.095918, -0.000000, 0.995389), "pos": Vector3(0.017097, 0.140200, -0.019610), "scale": Vector3(1.099443, 1.232855, 0.809349)},
	"DEF-upper_arm.R": {"rot": Quaternion(-0.505804, -0.423949, 0.527297, 0.535151), "pos": Vector3(0.014725, 0.123020, -0.052112), "scale": Vector3(1.101968, 0.949255, 1.001597)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(0.003529, -0.098647, 0.006218, 0.995097), "pos": Vector3(0.019211, 0.110532, -0.024560), "scale": Vector3(0.940856, 0.940856, 0.940856)},
	"breast.L.002": {"rot": Quaternion(0.151275, 0.122594, 0.013618, 0.980766), "pos": Vector3(0.000000, 0.110090, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.L.004": {"rot": Quaternion(-0.112942, -0.002858, 0.232456, 0.966023), "pos": Vector3(-0.000001, 0.185912, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.R.002": {"rot": Quaternion(0.151275, -0.122594, -0.013617, 0.980766), "pos": Vector3(-0.000000, 0.110091, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.R.004": {"rot": Quaternion(-0.115170, 0.002554, -0.231363, 0.966023), "pos": Vector3(-0.000000, 0.185912, 0.000001), "scale": Vector3(1.000451, 1.000747, 0.998805)},
}


## Postura base (dicionario osso -> {"rot","pos"}) para o palco aplicar.
func base_pose() -> Dictionary:
	return BASE_POSE


## Parceiro masculino na pose (delta sobre o repouso do male.glb,
## medido no hibana_ass.blend, frame base 80): 177 ossos (171 DEF + 6 nao-DEF
## com peso de pele). O no do modelo fica na identidade — o
## deslocamento relativo a Hibana esta nos locais dos ossos.
const MALE_BASE_POSE := {
	"DEF-breast.L": {"rot": Quaternion(-0.564820, 0.458616, -0.458044, 0.510731), "pos": Vector3(0.129572, -0.155449, -0.897148), "scale": Vector3(1.033794, 1.033885, 1.033966)},
	"DEF-breast.R": {"rot": Quaternion(-0.571969, 0.458616, -0.449084, 0.510731), "pos": Vector3(-0.016133, -0.317310, -0.890224), "scale": Vector3(1.033748, 1.033886, 1.034012)},
	"DEF-brow.B.L": {"rot": Quaternion(-0.054966, -0.326858, 0.738437, 0.587243), "pos": Vector3(-0.404196, -1.392252, -0.205272), "scale": Vector3(0.949406, 0.949403, 0.949405)},
	"DEF-brow.B.L.001": {"rot": Quaternion(-0.251232, 0.004434, 0.019271, 0.967725), "pos": Vector3(-0.000001, 0.026928, 0.000000), "scale": Vector3(0.999999, 1.000002, 1.000000)},
	"DEF-brow.B.L.002": {"rot": Quaternion(-0.303999, 0.009493, 0.060799, 0.950683), "pos": Vector3(0.000000, 0.025907, -0.000001), "scale": Vector3(1.000005, 0.999989, 1.000006)},
	"DEF-brow.B.L.003": {"rot": Quaternion(-0.206725, 0.003956, 0.071051, 0.975808), "pos": Vector3(0.000000, 0.015336, 0.000000), "scale": Vector3(1.000000, 0.999998, 1.000002)},
	"DEF-brow.B.L.004": {"rot": Quaternion(0.806933, 0.508224, -0.268551, -0.135824), "pos": Vector3(-0.426218, -1.386742, -0.270006), "scale": Vector3(0.949405, 0.949407, 0.949405)},
	"DEF-brow.B.R": {"rot": Quaternion(0.798073, -0.471225, -0.374322, 0.030172), "pos": Vector3(-0.421386, -1.315009, -0.365385), "scale": Vector3(0.949408, 0.949400, 0.949408)},
	"DEF-brow.B.R.001": {"rot": Quaternion(-0.251229, -0.004434, -0.019268, 0.967726), "pos": Vector3(0.000000, 0.026927, -0.000001), "scale": Vector3(0.999997, 1.000006, 0.999998)},
	"DEF-brow.B.R.002": {"rot": Quaternion(-0.304004, -0.009494, -0.060804, 0.950681), "pos": Vector3(0.000000, 0.025907, 0.000000), "scale": Vector3(1.000004, 0.999989, 1.000007)},
	"DEF-brow.B.R.003": {"rot": Quaternion(-0.206729, -0.003956, -0.071049, 0.975807), "pos": Vector3(0.000000, 0.015336, -0.000001), "scale": Vector3(0.999995, 1.000009, 0.999996)},
	"DEF-brow.B.R.004": {"rot": Quaternion(-0.382895, -0.276139, 0.807994, -0.352541), "pos": Vector3(-0.431370, -1.363590, -0.317994), "scale": Vector3(0.949402, 0.949410, 0.949402)},
	"DEF-brow.T.L": {"rot": Quaternion(-0.549521, 0.784677, 0.069194, -0.278426), "pos": Vector3(-0.374019, -1.394820, -0.206928), "scale": Vector3(0.949406, 0.949404, 0.949406)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.636781, -0.530398, 0.511850, -0.226266), "pos": Vector3(-0.418673, -1.373872, -0.184456), "scale": Vector3(0.949405, 0.949405, 0.949405)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.230458, 0.001448, 0.250761, 0.940216), "pos": Vector3(0.000000, 0.068701, 0.000000), "scale": Vector3(1.000002, 0.999997, 1.000003)},
	"DEF-brow.T.L.003": {"rot": Quaternion(-0.196365, 0.353534, -0.683965, 0.607162), "pos": Vector3(-0.444583, -1.393650, -0.273403), "scale": Vector3(0.949404, 0.949408, 0.949404)},
	"DEF-brow.T.R": {"rot": Quaternion(0.330221, -0.411751, 0.378881, 0.760174), "pos": Vector3(-0.391695, -1.315387, -0.371577), "scale": Vector3(0.949405, 0.949405, 0.949405)},
	"DEF-brow.T.R.001": {"rot": Quaternion(0.749544, -0.021513, 0.619464, 0.232349), "pos": Vector3(-0.437655, -1.288568, -0.361278), "scale": Vector3(0.949404, 0.949406, 0.949404)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.230459, -0.001449, -0.250761, 0.940216), "pos": Vector3(0.000000, 0.068702, 0.000000), "scale": Vector3(1.000002, 0.999996, 1.000002)},
	"DEF-brow.T.R.003": {"rot": Quaternion(0.784964, 0.493412, 0.372806, -0.037305), "pos": Vector3(-0.449383, -1.372078, -0.318119), "scale": Vector3(0.949404, 0.949407, 0.949404)},
	"DEF-cheek.B.L": {"rot": Quaternion(0.326787, -0.536606, -0.550251, 0.549989), "pos": Vector3(-0.341993, -1.430900, -0.300473), "scale": Vector3(0.949406, 0.949404, 0.949406)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.666127, 0.000000, 0.080984, 0.741428), "pos": Vector3(-0.000001, 0.085694, 0.000000), "scale": Vector3(0.999998, 1.000003, 0.999999)},
	"DEF-cheek.B.R": {"rot": Quaternion(-0.229765, -0.582747, 0.108052, 0.771971), "pos": Vector3(-0.347124, -1.407843, -0.348264), "scale": Vector3(0.949405, 0.949405, 0.949405)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.666127, 0.000000, -0.080985, 0.741429), "pos": Vector3(0.000001, 0.085694, -0.000001), "scale": Vector3(1.000000, 0.999999, 1.000001)},
	"DEF-cheek.T.L": {"rot": Quaternion(0.877746, 0.075426, 0.154583, -0.447187), "pos": Vector3(-0.374019, -1.394820, -0.206928), "scale": Vector3(0.949404, 0.949408, 0.949404)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.371601, 0.000000, 0.522112, 0.767666), "pos": Vector3(0.000001, 0.058251, 0.000000), "scale": Vector3(0.999998, 1.000002, 1.000000)},
	"DEF-cheek.T.R": {"rot": Quaternion(0.190435, 0.014020, 0.965416, -0.177512), "pos": Vector3(-0.391695, -1.315387, -0.371577), "scale": Vector3(0.949403, 0.949409, 0.949404)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.371601, 0.000000, -0.522112, 0.767666), "pos": Vector3(-0.000001, 0.058251, 0.000000), "scale": Vector3(0.999997, 1.000003, 0.999999)},
	"DEF-chin": {"rot": Quaternion(-0.027965, 0.324193, 0.588879, 0.739823), "pos": Vector3(-0.286783, 0.990181, 1.112613), "scale": Vector3(0.949405, 0.949405, 0.949405)},
	"DEF-chin.001": {"rot": Quaternion(-0.505834, 0.000000, -0.000001, 0.862631), "pos": Vector3(0.000000, 0.018714, 0.000000), "scale": Vector3(1.000005, 0.999991, 1.000005)},
	"DEF-chin.L": {"rot": Quaternion(-0.526524, 0.000000, 0.288906, 0.799566), "pos": Vector3(0.000000, 0.069995, 0.000000), "scale": Vector3(1.000001, 0.999996, 1.000002)},
	"DEF-chin.R": {"rot": Quaternion(-0.526525, 0.000000, -0.288905, 0.799566), "pos": Vector3(0.000000, 0.069995, -0.000001), "scale": Vector3(1.000002, 0.999996, 1.000002)},
	"DEF-ear.L": {"rot": Quaternion(0.621582, -0.555295, 0.101825, 0.543061), "pos": Vector3(-0.254605, -1.410428, -0.126607), "scale": Vector3(0.949405, 0.949405, 0.949405)},
	"DEF-ear.L.001": {"rot": Quaternion(0.434236, -0.437670, -0.221453, 0.755541), "pos": Vector3(-0.282890, -1.403134, -0.106759), "scale": Vector3(0.949405, 0.949405, 0.949406)},
	"DEF-ear.L.002": {"rot": Quaternion(-0.082240, -0.027665, -0.661089, 0.745274), "pos": Vector3(-0.283919, -1.391235, -0.087484), "scale": Vector3(0.949403, 0.949410, 0.949403)},
	"DEF-ear.L.003": {"rot": Quaternion(-0.517759, -0.000001, -0.192017, 0.833699), "pos": Vector3(0.000000, 0.033812, -0.000001), "scale": Vector3(1.000002, 1.000002, 0.999996)},
	"DEF-ear.L.004": {"rot": Quaternion(0.654960, -0.480076, 0.581723, -0.046402), "pos": Vector3(-0.242081, -1.398779, -0.113114), "scale": Vector3(0.949405, 0.949407, 0.949404)},
	"DEF-ear.R": {"rot": Quaternion(0.354358, -0.699258, 0.300921, 0.543061), "pos": Vector3(-0.335909, -1.238982, -0.431898), "scale": Vector3(0.949405, 0.949406, 0.949405)},
	"DEF-ear.R.001": {"rot": Quaternion(-0.015058, -0.809522, 0.080691, 0.581323), "pos": Vector3(-0.364952, -1.218932, -0.433168), "scale": Vector3(0.949405, 0.949405, 0.949405)},
	"DEF-ear.R.002": {"rot": Quaternion(0.631089, 0.604904, 0.319694, -0.365533), "pos": Vector3(-0.366526, -1.196562, -0.436528), "scale": Vector3(0.949406, 0.949402, 0.949407)},
	"DEF-ear.R.003": {"rot": Quaternion(-0.517757, 0.000000, 0.192015, 0.833701), "pos": Vector3(0.000000, 0.033812, -0.000001), "scale": Vector3(0.999997, 1.000003, 0.999999)},
	"DEF-ear.R.004": {"rot": Quaternion(0.789573, -0.210768, 0.531899, 0.221887), "pos": Vector3(-0.323516, -1.221276, -0.434648), "scale": Vector3(0.949404, 0.949406, 0.949405)},
	"DEF-eye.L": {"rot": Quaternion(-0.501831, 0.218381, -0.636835, 0.543061), "pos": Vector3(0.433851, -0.286948, -1.404987), "scale": Vector3(0.949405, 0.949405, 0.949405)},
	"DEF-eye.R": {"rot": Quaternion(-0.504536, 0.211787, -0.636925, 0.543061), "pos": Vector3(0.341458, -0.373887, -1.363647), "scale": Vector3(0.949405, 0.949406, 0.949405)},
	"DEF-eye_iris.L": {"rot": Quaternion(-0.000002, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.043891, -0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_iris.R": {"rot": Quaternion(-0.000001, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.043890, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_master.L": {"rot": Quaternion(-0.503195, 0.197640, -0.642509, 0.543061), "pos": Vector3(0.435847, -0.322309, -1.396677), "scale": Vector3(0.949405, 0.949405, 0.949405)},
	"DEF-eye_master.R": {"rot": Quaternion(-0.503195, 0.197640, -0.642509, 0.543061), "pos": Vector3(0.338879, -0.413166, -1.352913), "scale": Vector3(0.949405, 0.949405, 0.949405)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.133261, -0.011090, -0.026644, 0.990661), "pos": Vector3(0.008959, 0.060304, -0.001636), "scale": Vector3(1.027972, 0.969890, 1.004852)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.132306, 0.011151, 0.024728, 0.990838), "pos": Vector3(-0.010243, 0.059320, -0.001454), "scale": Vector3(1.030088, 0.969671, 1.003535)},
	"DEF-f_index.02.L": {"rot": Quaternion(-0.095845, 0.004870, -0.009712, 0.995337), "pos": Vector3(0.005592, 0.047999, -0.002112), "scale": Vector3(0.995113, 1.026111, 0.978306)},
	"DEF-f_index.02.R": {"rot": Quaternion(-0.096113, -0.005043, 0.008779, 0.995319), "pos": Vector3(-0.006521, 0.047880, -0.001795), "scale": Vector3(0.994342, 1.024653, 0.980669)},
	"DEF-f_index.03.L": {"rot": Quaternion(0.022938, 0.008202, 0.005966, 0.999685), "pos": Vector3(0.003857, 0.026480, -0.001190), "scale": Vector3(1.007062, 0.991466, 1.001460)},
	"DEF-f_index.03.R": {"rot": Quaternion(0.023175, -0.008021, -0.005609, 0.999684), "pos": Vector3(-0.004406, 0.026406, -0.001012), "scale": Vector3(1.007351, 0.991513, 1.001126)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.069685, -0.067267, 0.075130, 0.992459), "pos": Vector3(0.009842, 0.070835, -0.004065), "scale": Vector3(0.999022, 0.969825, 1.033701)},
	"DEF-f_middle.01.R": {"rot": Quaternion(0.068940, 0.067421, -0.077197, 0.992342), "pos": Vector3(-0.011306, 0.070820, -0.003631), "scale": Vector3(1.002437, 0.968681, 1.032084)},
	"DEF-f_middle.02.L": {"rot": Quaternion(-0.077350, 0.027964, -0.019183, 0.996427), "pos": Vector3(0.006677, 0.057133, -0.003332), "scale": Vector3(1.000319, 1.030881, 0.967890)},
	"DEF-f_middle.02.R": {"rot": Quaternion(-0.077606, -0.028333, 0.018264, 0.996414), "pos": Vector3(-0.007850, 0.056980, -0.003144), "scale": Vector3(0.998405, 1.031361, 0.969364)},
	"DEF-f_middle.03.L": {"rot": Quaternion(0.012316, -0.025289, 0.002505, 0.999601), "pos": Vector3(0.003355, 0.023904, -0.001381), "scale": Vector3(0.992539, 0.994875, 1.012537)},
	"DEF-f_middle.03.R": {"rot": Quaternion(0.012507, 0.025568, -0.001985, 0.999593), "pos": Vector3(-0.003876, 0.023837, -0.001263), "scale": Vector3(0.993170, 0.994941, 1.011863)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(0.037693, -0.056395, 0.165973, 0.983795), "pos": Vector3(0.005073, 0.076692, -0.008951), "scale": Vector3(0.965663, 0.987750, 1.048325)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(0.037062, 0.056424, -0.168635, 0.983364), "pos": Vector3(-0.005884, 0.078134, -0.008522), "scale": Vector3(0.965056, 0.990993, 1.046432)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(-0.086807, -0.043183, 0.041742, 0.994413), "pos": Vector3(0.004942, 0.042263, -0.002949), "scale": Vector3(1.004796, 1.007121, 0.988168)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(-0.087146, 0.043077, -0.040994, 0.994419), "pos": Vector3(-0.005925, 0.042154, -0.002846), "scale": Vector3(1.008676, 1.003435, 0.987960)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(0.004340, -0.032974, 0.014762, 0.999338), "pos": Vector3(0.002337, 0.018713, -0.001432), "scale": Vector3(0.994795, 0.990993, 1.014065)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(0.004461, 0.032951, -0.015132, 0.999332), "pos": Vector3(-0.002717, 0.018658, -0.001432), "scale": Vector3(0.996802, 0.989575, 1.013484)},
	"DEF-f_ring.01.L": {"rot": Quaternion(0.047945, -0.002591, 0.136047, 0.989538), "pos": Vector3(0.007238, 0.075079, -0.007395), "scale": Vector3(0.990984, 0.976310, 1.035332)},
	"DEF-f_ring.01.R": {"rot": Quaternion(0.047352, 0.002725, -0.138316, 0.989252), "pos": Vector3(-0.008510, 0.075893, -0.007050), "scale": Vector3(0.993236, 0.976432, 1.033676)},
	"DEF-f_ring.02.L": {"rot": Quaternion(-0.086771, -0.004556, 0.007888, 0.996187), "pos": Vector3(0.006805, 0.057425, -0.003535), "scale": Vector3(1.002486, 1.020536, 0.976568)},
	"DEF-f_ring.02.R": {"rot": Quaternion(-0.087010, 0.004293, -0.008234, 0.996164), "pos": Vector3(-0.008028, 0.057273, -0.003348), "scale": Vector3(1.003240, 1.019031, 0.977356)},
	"DEF-f_ring.03.L": {"rot": Quaternion(0.013371, -0.061956, 0.005103, 0.997976), "pos": Vector3(0.003116, 0.022602, -0.001459), "scale": Vector3(0.980196, 0.992921, 1.026349)},
	"DEF-f_ring.03.R": {"rot": Quaternion(0.013514, 0.062181, -0.005064, 0.997961), "pos": Vector3(-0.003592, 0.022536, -0.001393), "scale": Vector3(0.982037, 0.992542, 1.024954)},
	"DEF-foot.L": {"rot": Quaternion(-0.834846, -0.036519, 0.022240, 0.548821), "pos": Vector3(0.000021, 0.268624, -0.004269), "scale": Vector3(0.862240, 0.930906, 1.304749)},
	"DEF-foot.R": {"rot": Quaternion(-0.825302, -0.025491, 0.125338, 0.550015), "pos": Vector3(-0.000827, 0.269228, -0.005415), "scale": Vector3(0.877330, 0.927696, 1.296814)},
	"DEF-forearm.L": {"rot": Quaternion(0.643167, -0.000614, 0.016838, 0.765541), "pos": Vector3(-0.009115, 0.125098, 0.020377), "scale": Vector3(0.964409, 0.969323, 1.072912)},
	"DEF-forearm.L.001": {"rot": Quaternion(0.006070, 0.242559, 0.005682, 0.970101), "pos": Vector3(-0.007821, 0.102966, -0.028590), "scale": Vector3(0.905746, 0.999710, 1.086761)},
	"DEF-forearm.R": {"rot": Quaternion(0.619857, -0.018476, -0.002152, 0.784494), "pos": Vector3(0.009971, 0.125803, 0.023613), "scale": Vector3(0.946617, 1.014908, 1.044369)},
	"DEF-forearm.R.001": {"rot": Quaternion(0.005359, -0.263480, -0.001306, 0.964649), "pos": Vector3(0.009208, 0.103810, -0.032285), "scale": Vector3(0.874405, 1.002143, 1.110221)},
	"DEF-forehead.L": {"rot": Quaternion(-0.059885, -0.223178, 0.848107, -0.476782), "pos": Vector3(-0.478486, -1.375561, -0.260359), "scale": Vector3(0.949405, 0.949405, 0.949406)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.064919, -0.203499, 0.866332, -0.451490), "pos": Vector3(-0.471304, -1.379759, -0.225784), "scale": Vector3(0.949401, 0.949414, 0.949401)},
	"DEF-forehead.L.002": {"rot": Quaternion(-0.277343, -0.024514, -0.786379, 0.551442), "pos": Vector3(-0.443615, -1.362811, -0.176887), "scale": Vector3(0.949407, 0.949401, 0.949407)},
	"DEF-forehead.R": {"rot": Quaternion(0.851076, 0.474807, 0.070896, -0.212609), "pos": Vector3(-0.483404, -1.353464, -0.306165), "scale": Vector3(0.949406, 0.949404, 0.949406)},
	"DEF-forehead.R.001": {"rot": Quaternion(0.870914, 0.396262, 0.170090, -0.235699), "pos": Vector3(-0.482670, -1.328681, -0.331659), "scale": Vector3(0.949401, 0.949414, 0.949400)},
	"DEF-forehead.R.002": {"rot": Quaternion(0.721068, 0.372053, 0.411447, -0.415150), "pos": Vector3(-0.462521, -1.277852, -0.352994), "scale": Vector3(0.949407, 0.949402, 0.949407)},
	"DEF-hand.L": {"rot": Quaternion(-0.214650, 0.241540, 0.463045, 0.825332), "pos": Vector3(-0.001453, 0.079113, 0.020711), "scale": Vector3(1.067639, 0.815816, 1.094031)},
	"DEF-hand.R": {"rot": Quaternion(-0.221274, -0.264967, -0.472524, 0.810895), "pos": Vector3(-0.000396, 0.078300, 0.020540), "scale": Vector3(1.067627, 0.821296, 1.090970)},
	"DEF-jaw": {"rot": Quaternion(0.231113, 0.508780, 0.439345, 0.703354), "pos": Vector3(-0.268325, 0.965731, 1.075384), "scale": Vector3(0.949405, 0.949406, 0.949405)},
	"DEF-jaw.L": {"rot": Quaternion(0.736753, 0.562933, 0.053040, 0.370795), "pos": Vector3(-0.338289, 1.016268, 0.954442), "scale": Vector3(0.949405, 0.949405, 0.949405)},
	"DEF-jaw.L.001": {"rot": Quaternion(-0.298707, 0.000000, 0.157657, 0.941232), "pos": Vector3(0.000001, 0.055256, 0.000001), "scale": Vector3(1.000001, 1.000000, 1.000000)},
	"DEF-jaw.R": {"rot": Quaternion(0.524010, 0.764500, -0.066421, 0.369514), "pos": Vector3(-0.357226, 0.848387, 1.055309), "scale": Vector3(0.949405, 0.949404, 0.949405)},
	"DEF-jaw.R.001": {"rot": Quaternion(-0.298707, 0.000000, -0.157656, 0.941233), "pos": Vector3(-0.000001, 0.055257, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw_master": {"rot": Quaternion(0.503195, 0.645583, 0.187357, 0.543061), "pos": Vector3(-0.347757, 0.932327, 1.004875), "scale": Vector3(0.949405, 0.949405, 0.949405)},
	"DEF-lid.B.L": {"rot": Quaternion(-0.332943, -0.028759, 0.268347, 0.903500), "pos": Vector3(0.454981, -0.360847, -1.427395), "scale": Vector3(0.949398, 0.949419, 0.949398)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.097238, -0.016500, -0.126265, 0.987081), "pos": Vector3(0.000000, 0.012513, 0.000001), "scale": Vector3(1.000003, 0.999993, 1.000003)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.224862, -0.023275, -0.148986, 0.962652), "pos": Vector3(0.000000, 0.016664, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.022744, -0.014688, -0.315967, 0.948384), "pos": Vector3(0.000000, 0.019080, -0.000001), "scale": Vector3(0.999996, 1.000004, 1.000000)},
	"DEF-lid.B.R": {"rot": Quaternion(-0.109659, 0.088934, 0.979854, 0.141248), "pos": Vector3(0.353562, -0.410220, -1.403614), "scale": Vector3(0.949402, 0.949411, 0.949402)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.097244, 0.016504, 0.126242, 0.987084), "pos": Vector3(0.000000, 0.012510, 0.000001), "scale": Vector3(1.000001, 0.999999, 1.000002)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.224860, 0.023275, 0.148987, 0.962652), "pos": Vector3(0.000001, 0.016665, 0.000001), "scale": Vector3(1.000002, 0.999997, 1.000001)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.022746, 0.014688, 0.315980, 0.948379), "pos": Vector3(-0.000001, 0.019080, -0.000001), "scale": Vector3(0.999995, 1.000008, 0.999997)},
	"DEF-lid.T.L": {"rot": Quaternion(0.224544, -0.007508, -0.788827, 0.572080), "pos": Vector3(0.451585, -0.310129, -1.439926), "scale": Vector3(0.949412, 0.949392, 0.949411)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.145651, 0.031513, -0.342086, 0.927777), "pos": Vector3(0.000000, 0.013585, -0.000001), "scale": Vector3(0.999999, 1.000008, 0.999993)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.158855, 0.029532, -0.159909, 0.973818), "pos": Vector3(-0.000001, 0.021751, 0.000000), "scale": Vector3(1.000002, 0.999996, 1.000001)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.244100, -0.002724, -0.303528, 0.921021), "pos": Vector3(0.000000, 0.014575, 0.000000), "scale": Vector3(1.000001, 1.000003, 0.999997)},
	"DEF-lid.T.R": {"rot": Quaternion(-0.312389, -0.447752, -0.340109, 0.765674), "pos": Vector3(0.360025, -0.451364, -1.371895), "scale": Vector3(0.949392, 0.949431, 0.949392)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.145650, -0.031516, 0.342109, 0.927769), "pos": Vector3(0.000001, 0.013585, -0.000001), "scale": Vector3(1.000001, 0.999986, 1.000014)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.158855, -0.029524, 0.159860, 0.973827), "pos": Vector3(-0.000001, 0.021755, 0.000001), "scale": Vector3(0.999990, 1.000016, 0.999993)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.244102, 0.002714, 0.303568, 0.921007), "pos": Vector3(-0.000001, 0.014572, 0.000001), "scale": Vector3(0.999984, 1.000023, 0.999992)},
	"DEF-lip.B.L": {"rot": Quaternion(-0.254630, -0.737613, 0.332546, 0.529626), "pos": Vector3(-0.341436, 0.995710, 1.111556), "scale": Vector3(0.949403, 0.949410, 0.949403)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.087982, 0.029605, 0.163567, 0.982155), "pos": Vector3(0.000000, 0.015503, -0.000001), "scale": Vector3(1.000002, 0.999995, 1.000002)},
	"DEF-lip.B.R": {"rot": Quaternion(0.824310, -0.125239, -0.550403, 0.043420), "pos": Vector3(-0.341435, 0.995711, 1.111555), "scale": Vector3(0.949413, 0.949390, 0.949413)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.087981, -0.029605, -0.163565, 0.982155), "pos": Vector3(0.000000, 0.015502, 0.000000), "scale": Vector3(0.999986, 1.000031, 0.999983)},
	"DEF-lip.T.L": {"rot": Quaternion(0.365303, 0.805230, -0.242653, -0.399095), "pos": Vector3(-0.358103, 0.996313, 1.109430), "scale": Vector3(0.949401, 0.949414, 0.949401)},
	"DEF-lip.T.L.001": {"rot": Quaternion(-0.002935, -0.082345, 0.197011, 0.976933), "pos": Vector3(-0.000001, 0.016617, -0.000001), "scale": Vector3(1.000005, 0.999988, 1.000007)},
	"DEF-lip.T.R": {"rot": Quaternion(0.846572, 0.029593, -0.504420, 0.167332), "pos": Vector3(-0.358103, 0.996313, 1.109429), "scale": Vector3(0.949410, 0.949396, 0.949410)},
	"DEF-lip.T.R.001": {"rot": Quaternion(-0.002951, 0.082348, -0.197003, 0.976934), "pos": Vector3(0.000000, 0.016617, 0.000000), "scale": Vector3(0.999992, 1.000019, 0.999989)},
	"DEF-nose": {"rot": Quaternion(0.632752, 0.064702, 0.669100, -0.384375), "pos": Vector3(-0.414594, -1.394202, -0.304708), "scale": Vector3(0.949399, 0.949417, 0.949400)},
	"DEF-nose.001": {"rot": Quaternion(-0.148096, 0.000000, 0.000001, 0.988973), "pos": Vector3(0.000000, 0.021987, 0.000000), "scale": Vector3(1.000010, 0.999984, 1.000007)},
	"DEF-nose.002": {"rot": Quaternion(-0.145515, 0.169286, 0.720739, 0.656280), "pos": Vector3(0.392745, -0.483673, -1.403905), "scale": Vector3(0.949415, 0.949385, 0.949415)},
	"DEF-nose.003": {"rot": Quaternion(0.262792, 0.000001, -0.000004, 0.964853), "pos": Vector3(0.000000, 0.015605, 0.000001), "scale": Vector3(0.999979, 1.000033, 0.999988)},
	"DEF-nose.004": {"rot": Quaternion(0.572308, 0.158293, 0.653317, -0.469663), "pos": Vector3(-0.368220, -1.425461, -0.324766), "scale": Vector3(0.949406, 0.949404, 0.949406)},
	"DEF-nose.L": {"rot": Quaternion(-0.023362, -0.176837, 0.035903, 0.983308), "pos": Vector3(0.000000, 0.045920, 0.000001), "scale": Vector3(0.999998, 1.000003, 0.999998)},
	"DEF-nose.L.001": {"rot": Quaternion(0.477059, 0.133405, 0.741531, -0.452493), "pos": Vector3(0.366193, -0.465218, -1.396126), "scale": Vector3(0.949407, 0.949401, 0.949407)},
	"DEF-nose.R": {"rot": Quaternion(-0.023360, 0.176837, -0.035902, 0.983308), "pos": Vector3(0.000001, 0.045920, 0.000001), "scale": Vector3(1.000003, 0.999994, 1.000003)},
	"DEF-nose.R.001": {"rot": Quaternion(-0.246591, 0.245183, -0.540473, 0.766138), "pos": Vector3(0.369223, -0.493455, -1.382525), "scale": Vector3(0.949407, 0.949401, 0.949407)},
	"DEF-palm.01.L": {"rot": Quaternion(0.005683, -0.003031, 0.016881, 0.999837), "pos": Vector3(0.002194, -0.002605, 0.000142), "scale": Vector3(1.055651, 0.969943, 0.975680)},
	"DEF-palm.01.R": {"rot": Quaternion(0.004551, 0.003209, -0.018290, 0.999817), "pos": Vector3(-0.002518, -0.003044, 0.000129), "scale": Vector3(1.060714, 0.963266, 0.977459)},
	"DEF-palm.02.L": {"rot": Quaternion(0.006218, 0.001559, 0.020424, 0.999771), "pos": Vector3(0.002968, 0.000342, -0.000871), "scale": Vector3(0.998058, 1.016604, 0.988705)},
	"DEF-palm.02.R": {"rot": Quaternion(0.005178, -0.001375, -0.023022, 0.999721), "pos": Vector3(-0.003346, 0.000266, -0.000769), "scale": Vector3(0.995952, 1.018884, 0.989130)},
	"DEF-palm.03.L": {"rot": Quaternion(0.008132, 0.005741, 0.021965, 0.999709), "pos": Vector3(0.002065, 0.002701, -0.002411), "scale": Vector3(0.935577, 1.045446, 1.019254)},
	"DEF-palm.03.R": {"rot": Quaternion(0.007569, -0.005591, -0.025529, 0.999630), "pos": Vector3(-0.002350, 0.002977, -0.002302), "scale": Vector3(0.927787, 1.054013, 1.018181)},
	"DEF-palm.04.L": {"rot": Quaternion(0.006195, 0.007808, 0.022722, 0.999692), "pos": Vector3(0.000913, 0.004443, -0.003599), "scale": Vector3(0.922324, 1.062406, 1.013781)},
	"DEF-palm.04.R": {"rot": Quaternion(0.005460, -0.007883, -0.026483, 0.999603), "pos": Vector3(-0.000985, 0.005026, -0.003463), "scale": Vector3(0.909383, 1.075284, 1.012526)},
	"DEF-pelvis.L": {"rot": Quaternion(-0.082008, 0.272578, -0.766732, 0.575411), "pos": Vector3(-0.438634, -0.251268, -0.497820), "scale": Vector3(1.033857, 1.033861, 1.033879)},
	"DEF-pelvis.R": {"rot": Quaternion(-0.710890, -0.061668, -0.399669, 0.575411), "pos": Vector3(-0.370511, -0.592364, -0.123235), "scale": Vector3(1.033875, 1.033858, 1.033864)},
	"DEF-shin.L": {"rot": Quaternion(0.843487, 0.022884, -0.026684, 0.535997), "pos": Vector3(0.000283, 0.184500, 0.003505), "scale": Vector3(1.177492, 0.741613, 1.145541)},
	"DEF-shin.L.001": {"rot": Quaternion(0.002907, -0.034416, -0.000066, 0.999403), "pos": Vector3(0.000051, 0.268908, -0.002380), "scale": Vector3(1.000042, 0.999951, 1.000074)},
	"DEF-shin.R": {"rot": Quaternion(0.838566, 0.025151, -0.048291, 0.542072), "pos": Vector3(0.001222, 0.184639, 0.003160), "scale": Vector3(1.180973, 0.743194, 1.139941)},
	"DEF-shin.R.001": {"rot": Quaternion(0.003536, -0.020111, -0.000114, 0.999791), "pos": Vector3(-0.000017, 0.268892, -0.002730), "scale": Vector3(0.999968, 0.999925, 1.000204)},
	"DEF-shoulder.L": {"rot": Quaternion(0.433561, 0.568413, -0.477583, 0.510731), "pos": Vector3(-0.306506, -0.152230, -1.014236), "scale": Vector3(1.033888, 1.033770, 1.033987)},
	"DEF-shoulder.R": {"rot": Quaternion(-0.433562, -0.568412, -0.477583, 0.510731), "pos": Vector3(0.349789, 0.116893, -1.009803), "scale": Vector3(1.033888, 1.033770, 1.033987)},
	"DEF-spine": {"rot": Quaternion(0.720851, -0.661251, 0.113424, -0.173943), "pos": Vector3(0.477330, 0.348368, 0.488549), "scale": Vector3(1.033866, 1.033859, 1.033872)},
	"DEF-spine.001": {"rot": Quaternion(-0.174992, -0.003261, -0.014498, 0.984458), "pos": Vector3(-0.000727, 0.157011, -0.002125), "scale": Vector3(0.937282, 1.138310, 0.937279)},
	"DEF-spine.002": {"rot": Quaternion(0.092092, -0.008556, -0.042696, 0.994798), "pos": Vector3(-0.002808, 0.142500, -0.013721), "scale": Vector3(0.902205, 1.237158, 0.898558)},
	"DEF-spine.003": {"rot": Quaternion(-0.095275, 0.001157, -0.035620, 0.994813), "pos": Vector3(0.001327, 0.141064, 0.005614), "scale": Vector3(1.187639, 0.714910, 1.187481)},
	"DEF-spine.004": {"rot": Quaternion(0.079679, 0.010579, 0.028368, 0.996361), "pos": Vector3(0.004143, 0.106517, 0.009316), "scale": Vector3(0.997896, 0.993849, 1.011501)},
	"DEF-spine.005": {"rot": Quaternion(-0.028417, -0.089740, 0.002721, 0.995556), "pos": Vector3(0.003663, 0.083215, -0.005266), "scale": Vector3(0.997269, 1.007313, 0.995382)},
	"DEF-spine.006": {"rot": Quaternion(-0.259324, -0.122102, 0.058572, 0.956249), "pos": Vector3(0.005505, 0.095823, 0.003487), "scale": Vector3(0.924200, 0.970943, 0.856102)},
	"DEF-teeth.B": {"rot": Quaternion(0.503195, -0.197640, -0.642509, 0.543061), "pos": Vector3(-0.335449, 0.481432, -1.362979), "scale": Vector3(0.949405, 0.949405, 0.949405)},
	"DEF-teeth.T": {"rot": Quaternion(0.503195, -0.197640, -0.642509, 0.543061), "pos": Vector3(-0.358100, 0.481430, -1.381885), "scale": Vector3(0.949405, 0.949405, 0.949405)},
	"DEF-temple.L": {"rot": Quaternion(-0.524164, -0.179487, -0.589221, 0.588094), "pos": Vector3(-0.388588, -1.350131, -0.165492), "scale": Vector3(0.949406, 0.949403, 0.949406)},
	"DEF-temple.R": {"rot": Quaternion(0.501048, 0.283248, 0.667545, -0.472340), "pos": Vector3(-0.409424, -1.256499, -0.359577), "scale": Vector3(0.949405, 0.949405, 0.949405)},
	"DEF-thigh.L": {"rot": Quaternion(0.464298, 0.004402, -0.030975, 0.885126), "pos": Vector3(0.080472, 0.098556, 0.026316), "scale": Vector3(0.988826, 1.022773, 0.988829)},
	"DEF-thigh.L.001": {"rot": Quaternion(0.000000, 0.032883, 0.000000, 0.999459), "pos": Vector3(0.000329, 0.198955, 0.000111), "scale": Vector3(0.999999, 1.000001, 0.999999)},
	"DEF-thigh.R": {"rot": Quaternion(0.462728, 0.000262, -0.016183, 0.886352), "pos": Vector3(-0.078921, 0.098584, 0.026295), "scale": Vector3(0.985829, 1.029003, 0.985831)},
	"DEF-thigh.R.001": {"rot": Quaternion(0.000000, 0.024198, 0.000000, 0.999707), "pos": Vector3(0.000247, 0.198956, -0.000100), "scale": Vector3(0.999999, 1.000000, 0.999999)},
	"DEF-thumb.01.L": {"rot": Quaternion(-0.071040, 0.703191, 0.185635, 0.682654), "pos": Vector3(-0.001580, -0.005182, 0.000573), "scale": Vector3(0.975246, 0.881824, 1.130673)},
	"DEF-thumb.01.R": {"rot": Quaternion(-0.072284, -0.703323, -0.185550, 0.682410), "pos": Vector3(0.001290, -0.005683, 0.000526), "scale": Vector3(0.976102, 0.864414, 1.143870)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.185387, 0.015368, -0.030120, 0.982084), "pos": Vector3(-0.000358, 0.081205, 0.004509), "scale": Vector3(0.994306, 1.053570, 0.950477)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.181890, -0.015356, 0.030676, 0.982720), "pos": Vector3(0.000791, 0.081122, 0.005144), "scale": Vector3(0.995524, 1.061221, 0.941154)},
	"DEF-thumb.03.L": {"rot": Quaternion(0.060031, -0.020469, -0.019791, 0.997790), "pos": Vector3(0.000826, 0.029446, 0.001862), "scale": Vector3(1.004204, 1.016518, 0.979017)},
	"DEF-thumb.03.R": {"rot": Quaternion(0.061000, 0.020768, 0.019580, 0.997730), "pos": Vector3(-0.000545, 0.029433, 0.002235), "scale": Vector3(1.004604, 1.018307, 0.976818)},
	"DEF-toe.L": {"rot": Quaternion(0.044603, 0.775754, -0.629083, -0.021714), "pos": Vector3(-0.001816, 0.104203, -0.010312), "scale": Vector3(1.007552, 1.054229, 0.940476)},
	"DEF-toe.R": {"rot": Quaternion(-0.058384, 0.775120, -0.629067, 0.007395), "pos": Vector3(-0.003601, 0.104222, -0.010028), "scale": Vector3(0.986366, 1.068561, 0.947831)},
	"DEF-tongue": {"rot": Quaternion(0.692561, 0.416647, -0.527527, -0.261687), "pos": Vector3(-0.333533, 0.986055, 1.096967), "scale": Vector3(0.949405, 0.949404, 0.949406)},
	"DEF-tongue.001": {"rot": Quaternion(-0.185164, 0.000000, 0.000000, 0.982708), "pos": Vector3(0.000000, 0.019861, 0.000000), "scale": Vector3(1.000001, 1.000000, 1.000002)},
	"DEF-tongue.002": {"rot": Quaternion(-0.360017, 0.000000, -0.000001, 0.932946), "pos": Vector3(0.000000, 0.026374, 0.000001), "scale": Vector3(0.999996, 1.000007, 0.999998)},
	"DEF-upper_arm.L": {"rot": Quaternion(-0.108035, 0.440094, 0.758730, -0.467948), "pos": Vector3(0.157494, 0.200855, -0.025917), "scale": Vector3(0.936089, 1.068346, 1.118247)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(-0.001349, 0.014687, 0.006133, 0.999872), "pos": Vector3(-0.013115, 0.131689, 0.007109), "scale": Vector3(0.995914, 1.001022, 1.006065)},
	"DEF-upper_arm.R": {"rot": Quaternion(0.157817, 0.519179, 0.781488, 0.307936), "pos": Vector3(-0.146996, 0.190035, -0.013912), "scale": Vector3(1.033133, 1.065494, 1.035894)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(0.001748, -0.014865, -0.001292, 0.999887), "pos": Vector3(0.013092, 0.131178, 0.011832), "scale": Vector3(0.986687, 1.000527, 1.012651)},
	"breast.L.002": {"rot": Quaternion(0.141074, 0.035072, 0.122047, 0.981821), "pos": Vector3(0.000009, 0.050635, 0.000033), "scale": Vector3(1.000157, 1.000448, 0.999394)},
	"breast.L.004": {"rot": Quaternion(-0.500543, 0.676247, -0.257307, 0.475331), "pos": Vector3(0.122173, -0.163898, -1.044034), "scale": Vector3(1.034015, 1.033654, 1.033977)},
	"breast.R.002": {"rot": Quaternion(0.141074, -0.035072, -0.122047, 0.981821), "pos": Vector3(0.000004, 0.050635, -0.000036), "scale": Vector3(0.999888, 0.999498, 1.000613)},
	"breast.R.004": {"rot": Quaternion(0.765723, -0.358903, 0.443205, -0.297365), "pos": Vector3(-0.025845, -0.325760, -1.036975), "scale": Vector3(1.033577, 1.034064, 1.034005)},
	"butt.l": {"rot": Quaternion(0.507300, 0.600891, -0.188596, 0.588225), "pos": Vector3(0.308057, 0.486672, 0.396854), "scale": Vector3(1.033879, 1.033883, 1.033881)},
	"butt.r": {"rot": Quaternion(0.428968, 0.652306, -0.274629, 0.561304), "pos": Vector3(0.462866, 0.423145, 0.559308), "scale": Vector3(1.033882, 1.033880, 1.033881)},
}

## Peca (penis_hibana.glb): postura base do esqueleto da peca
## (15 ossos, locais no espaco do esqueleto, medidos no hibana_ass.blend, frame
## base 80). O no do modelo fica na identidade — a peca e posada
## como um personagem (captura a dobra da haste, que um transform
## rigido do no nao captura).
const PENIS_BASE_POSE := {
	"Bone": {"rot": Quaternion(-0.076305, 0.501464, 0.858351, -0.077107), "pos": Vector3(-0.016872, 0.013601, -0.011622), "scale": Vector3(1.325727, 1.153179, 1.253889)},
	"Bone.001": {"rot": Quaternion(0.069170, -0.034169, 0.056595, 0.995412), "pos": Vector3(0.005590, 0.139134, -0.004967), "scale": Vector3(1.148128, 1.312625, 1.148244)},
	"Bone.002": {"rot": Quaternion(0.248219, -0.047308, -0.033581, 0.966965), "pos": Vector3(0.006541, 0.130573, 0.007186), "scale": Vector3(1.000001, 1.000000, 1.000000)},
	"DEF-Bone": {"rot": Quaternion(-0.093685, 0.524506, 0.844759, -0.049977), "pos": Vector3(-0.016872, 0.013601, -0.011622), "scale": Vector3(1.347048, 1.117353, 1.274218)},
	"DEF-Bone.001": {"rot": Quaternion(0.089623, -0.030854, 0.094066, 0.991044), "pos": Vector3(-0.003623, 0.138169, -0.007481), "scale": Vector3(1.147965, 1.296132, 1.162393)},
	"DEF-Bone.002": {"rot": Quaternion(0.222135, -0.033632, -0.037258, 0.973723), "pos": Vector3(-0.000111, 0.135224, -0.000034), "scale": Vector3(0.982897, 1.036276, 0.987786)},
	"ORG-Bone": {"rot": Quaternion(-0.093685, 0.524506, 0.844759, -0.049977), "pos": Vector3(-0.016872, 0.013601, -0.011622), "scale": Vector3(1.347047, 1.117353, 1.274218)},
	"ORG-Bone.001": {"rot": Quaternion(0.089623, -0.030854, 0.094066, 0.991044), "pos": Vector3(-0.003623, 0.138169, -0.007481), "scale": Vector3(1.147965, 1.296132, 1.162393)},
	"ORG-Bone.002": {"rot": Quaternion(0.222135, -0.033632, -0.037258, 0.973723), "pos": Vector3(-0.000111, 0.135224, -0.000034), "scale": Vector3(0.982897, 1.036276, 0.987786)},
	"balls.bone": {"rot": Quaternion(0.998003, 0.000414, -0.001969, -0.063127), "pos": Vector3(0.000079, 0.007671, -0.065414), "scale": Vector3(1.000000, 1.000707, 1.000010)},
	"root": {"rot": Quaternion(0.547616, -0.517190, 0.270887, 0.599376), "pos": Vector3(0.806529, 0.741959, -0.850201), "scale": Vector3(1.232249, 1.143261, 1.143487)},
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
