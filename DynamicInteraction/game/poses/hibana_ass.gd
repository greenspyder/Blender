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
## "assumido" = sem pico medido para o eixo; usa o pico do canal principal
## do mesmo osso (rotX para os peitos, locZ para as nadegas, 0 para o quadril).
const CHANNELS := [
	{
		"bone": "DEF-spine", "label": "hips",
		"amp_rot": Vector3(0.16144, 0.01946, 0.01641),
		"peak_rot": Vector3(0.0, 0.0, 0.0),
		"amp_pos": Vector3(0.0129, 0.07775, 0.00845),
		"peak_pos": Vector3(0.0, 0.0, 0.0),
	},
	{
		"bone": "DEF-breast.L", "label": "breast_l",
		"amp_rot": Vector3(0.06039, 0.00463, 0.00497),
		"peak_rot": Vector3(0.25, 0.25, 0.25),
		"amp_pos": Vector3(0.00905, 0.0249, 0.0115),
		"peak_pos": Vector3(0.25, 0.05, 0.25),
	},
	{
		"bone": "DEF-breast.R", "label": "breast_r",
		"amp_rot": Vector3(0.06275, 0.00663, 0.00628),
		"peak_rot": Vector3(0.225, 0.225, 0.225),
		"amp_pos": Vector3(0.0091, 0.0251, 0.01135),
		"peak_pos": Vector3(0.225, 0.05, 0.225),
	},
	{
		"bone": "DEF-ass.L", "label": "ass_l",
		"amp_rot": Vector3.ZERO,
		"peak_rot": Vector3.ZERO,
		"amp_pos": Vector3(0.00735, 0.0651, 0.0041),
		"peak_pos": Vector3(0.0, 0.0, 0.0),
	},
	{
		"bone": "DEF-ass.R", "label": "ass_r",
		"amp_rot": Vector3.ZERO,
		"peak_rot": Vector3.ZERO,
		"amp_pos": Vector3(0.00555, 0.0573, 0.00355),
		"peak_pos": Vector3(0.0, 0.0, 0.0),
	},
]

## Fase do ciclo (0-1) para o tempo t em segundos.
func cycle_phase(t: float) -> float:
	return fposmod(t * CYCLE_HZ, 1.0)

func _chan(phase: float, amp: float, peak: float) -> float:
	return amp * cos(TAU * (phase - peak))

## Amostra do movimento no tempo t (segundos): {nome do osso: {"rot": Vector3
## (radianos), "pos": Vector3 (metros)}}. Offsets em torno da pose base,
## no espaco do esqueleto. O integrador aplica com
## Skeleton3D.set_bone_pose_rotation/position (ou soma ao pose do Active Body).
func sample(t: float) -> Dictionary:
	var phase: float = cycle_phase(t)
	var out: Dictionary = {}
	for ch in CHANNELS:
		var rot := Vector3(
			_chan(phase, ch["amp_rot"].x, ch["peak_rot"].x),
			_chan(phase, ch["amp_rot"].y, ch["peak_rot"].y),
			_chan(phase, ch["amp_rot"].z, ch["peak_rot"].z)
		)
		var pos := Vector3(
			_chan(phase, ch["amp_pos"].x, ch["peak_pos"].x),
			_chan(phase, ch["amp_pos"].y, ch["peak_pos"].y),
			_chan(phase, ch["amp_pos"].z, ch["peak_pos"].z)
		)
		out[ch["bone"]] = {"rot": rot, "pos": pos}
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
