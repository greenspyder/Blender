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
	"DEF-forearm.L": {"rot": Quaternion(0.649443, 0.094518, -0.078434, 0.750425), "pos": Vector3(-0.000003, 0.115670, -0.000015), "scale": Vector3(0.935168, 1.116811, 0.957497)},
	"DEF-forearm.L.001": {"rot": Quaternion(0.000001, 0.241927, -0.000001, 0.970294), "pos": Vector3(0.000030, 0.091738, 0.000020), "scale": Vector3(1.000001, 1.000000, 1.000000)},
	"DEF-forearm.R": {"rot": Quaternion(0.696810, -0.098904, 0.094645, 0.704072), "pos": Vector3(0.000003, 0.115711, -0.000014), "scale": Vector3(0.928207, 1.104038, 0.975817)},
	"DEF-forearm.R.001": {"rot": Quaternion(0.000000, -0.420343, -0.000001, 0.907365), "pos": Vector3(-0.000037, 0.091775, 0.000017), "scale": Vector3(0.999999, 1.000003, 0.999999)},
	"DEF-forehead.L": {"rot": Quaternion(0.705473, -0.012429, 0.705351, 0.068073), "pos": Vector3(0.035284, 0.142044, 0.197388), "scale": Vector3(1.000191, 0.999999, 0.999811)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.768527, -0.013522, 0.621028, 0.153322), "pos": Vector3(0.081554, 0.144210, 0.181654), "scale": Vector3(1.000159, 0.999999, 0.999842)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.937076, -0.048586, 0.345072, 0.021296), "pos": Vector3(0.135652, 0.138548, 0.123702), "scale": Vector3(0.999972, 0.999994, 1.000034)},
	"DEF-forehead.R": {"rot": Quaternion(0.705476, 0.012429, -0.705347, 0.068073), "pos": Vector3(-0.035283, 0.142044, 0.197388), "scale": Vector3(1.000191, 1.000000, 0.999810)},
	"DEF-forehead.R.001": {"rot": Quaternion(0.768527, 0.013522, -0.621028, 0.153323), "pos": Vector3(-0.081553, 0.144210, 0.181655), "scale": Vector3(1.000163, 0.999990, 0.999846)},
	"DEF-forehead.R.002": {"rot": Quaternion(0.937076, 0.048587, -0.345072, 0.021293), "pos": Vector3(-0.135653, 0.138547, 0.123701), "scale": Vector3(0.999971, 0.999996, 1.000032)},
	"DEF-hand.L": {"rot": Quaternion(0.201336, 0.241732, 0.372278, 0.873178), "pos": Vector3(0.000034, 0.091758, -0.000024), "scale": Vector3(0.968184, 0.993679, 1.056167)},
	"DEF-hand.R": {"rot": Quaternion(-0.069925, -0.420254, 0.120212, 0.896686), "pos": Vector3(-0.000028, 0.091774, -0.000027), "scale": Vector3(1.048048, 0.904372, 1.059439)},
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
	"DEF-upper_arm.L": {"rot": Quaternion(0.656959, -0.521679, 0.233429, -0.491697), "pos": Vector3(-0.000860, 0.115629, -0.031385), "scale": Vector3(1.007728, 0.980773, 1.012170)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(-0.000000, 0.095918, -0.000001, 0.995389), "pos": Vector3(0.000001, 0.115660, 0.000004), "scale": Vector3(1.000005, 0.999999, 1.000003)},
	"DEF-upper_arm.R": {"rot": Quaternion(-0.506793, -0.425971, 0.525350, 0.534525), "pos": Vector3(0.000866, 0.115631, -0.031389), "scale": Vector3(1.025175, 0.966781, 1.009249)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(0.000001, -0.100507, 0.000001, 0.994936), "pos": Vector3(-0.000002, 0.115696, 0.000005), "scale": Vector3(1.000005, 0.999998, 1.000003)},
	"breast.L.002": {"rot": Quaternion(0.151275, 0.122594, 0.013618, 0.980766), "pos": Vector3(0.000000, 0.110090, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.L.004": {"rot": Quaternion(-0.112942, -0.002858, 0.232456, 0.966023), "pos": Vector3(-0.000001, 0.185912, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.R.002": {"rot": Quaternion(0.151275, -0.122594, -0.013617, 0.980766), "pos": Vector3(-0.000000, 0.110091, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.R.004": {"rot": Quaternion(-0.115170, 0.002554, -0.231363, 0.966023), "pos": Vector3(-0.000000, 0.185912, 0.000001), "scale": Vector3(1.000451, 1.000747, 0.998805)},
}


## Postura base (dicionario osso -> {"rot","pos"}) para o palco aplicar.
func base_pose() -> Dictionary:
	return BASE_POSE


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
