extends RefCounted
## Menu V2 pose: ride — Hibana cavalgando (traseira / vaginal).
##
## Fonte: blender-models/hibana_ride.blend, acao kat.001, armature rig.002.
## Frames de foco 221-261: um ciclo de thrust completo, medido na matriz
## avaliada (pb.matrix). Tudo keyframed — sem fisica, mola, driver, shape
## keys, soft body ou cloth em body.011. A replicacao no Godot e um
## movimento secundario com atraso, travado no ciclo de thrust.
##
## Ciclo: 40 frames a 24 fps = 0,6 Hz (periodo 1,667 s).
## Quadril (hips): rotX 13,9 deg, locZ 51 mm (sobe/desce), locX 31 mm.
## Peitos (DEF-breast.L/R): rotX ~13,6 deg, locX ~78 mm, locZ ~32 mm;
## o pico de rotX cai ~17 frames DEPOIS do quadril (lag de 0,425 ciclo).
## Nadegas (DEF-ass.L/R): locZ ~84-100 mm, locX ~20-26 mm. A rotacao
## em Euler das nadegas nao e confiavel (volta de angulo: 354/192 deg),
## por isso as nadegas sao dirigidas so por translacao.
##
## Eixos: medicao do Blender em espaco de mundo, mapeada para o espaco do
## esqueleto do Godot (Blender X -> Godot X lateral; Blender Y -> Godot Z
## profundidade; Blender Z -> Godot Y altura). Na cavalgada o movimento
## dominante e vertical (sobe/desce) com balanco lateral; quase nao ha
## avancado/recuo em profundidade.
##
## Peca: o penis novo do agente 2 (penis.001 do hibana_blow),
## res://assets/penis_hibana.glb, engajado na ancora vaginal da Hibana
## (adult_interaction.HIBANA_ANCHORS["vaginal"]).
## Lineart: malha bakada do Line Art do agente 3, seguida pelo rig.
## Este arquivo nao carrega nenhum dos dois (sao verificados com
## ResourceLoader.exists); o Menu V2 os resolve na integracao.

const POSE_ID := "ride"
const POSE_NAME := "Cavalgada (traseira)"
const PRIMARY_ZONE := "vaginal"
const CHARACTER := "hibana"

## Frames de foco no hibana_ride.blend (um ciclo de thrust).
const FOCUS_START := 221
const FOCUS_END := 261
const CYCLE_FRAMES := 40
const CYCLE_FPS := 24.0
const CYCLE_HZ := 0.6
const CYCLE_PERIOD := 1.0 / CYCLE_HZ

## Enquadramento da estacao traseira (mesmo da "rear" legada):
## base 6, zoom 1,00, reach 0,60, altura 0,10, chao 0,10, push 0,090,
## pull 0,50, shift 0,03, de costas.
const FRAMING := {"base": 6, "zoom": 1.0, "reach": 0.60, "height": 0.10, "floor": 0.10, "push": 0.090, "pull": 0.50, "shift": 0.03, "face": "back", "pose": "rear"}

const PENIS_PATH := "res://assets/penis_hibana.glb"
const LINEART_PATH := "res://assets/hibana_lineart.glb"
## Chave da ancora vaginal em adult_interaction.HIBANA_ANCHORS.
const ANCHOR_KIND := "vaginal"

## Canais de movimento. Cada canal: osso do esqueleto Godot, amplitude de
## rotacao (radianos, por eixo) e de translacao (metros, por eixo), e a
## fase de pico (em ciclos, 0-1) de cada eixo, medida a partir do inicio
## do ciclo (frame 221). O valor de um eixo e amp * cos(TAU * (fase - pico)):
## maximo na fase de pico medida, minimo meio ciclo depois.
## "assumido" = sem pico medido para o eixo; usa o pico do canal principal
## do mesmo osso (rotX para os peitos, locZ para as nadegas, 0 para o quadril).
const CHANNELS := [
	{
		"bone": "DEF-spine", "label": "hips",
		"amp_rot": Vector3(0.12139, 0.0, 0.0),
		"peak_rot": Vector3(0.0, 0.0, 0.0),
		"amp_pos": Vector3(0.01535, 0.0256, 0.00185),
		"peak_pos": Vector3(0.0, 0.0, 0.0),
	},
	{
		"bone": "DEF-breast.L", "label": "breast_l",
		"amp_rot": Vector3(0.11878, 0.0, 0.0),
		"peak_rot": Vector3(0.425, 0.0, 0.0),
		"amp_pos": Vector3(0.03885, 0.0168, 0.00015),
		"peak_pos": Vector3(0.425, 0.925, 0.425),
	},
	{
		"bone": "DEF-breast.R", "label": "breast_r",
		"amp_rot": Vector3(0.11791, 0.0, 0.0),
		"peak_rot": Vector3(0.425, 0.0, 0.0),
		"amp_pos": Vector3(0.03975, 0.01565, 0.00015),
		"peak_pos": Vector3(0.425, 0.925, 0.425),
	},
	{
		"bone": "DEF-ass.L", "label": "ass_l",
		"amp_rot": Vector3.ZERO,
		"peak_rot": Vector3.ZERO,
		"amp_pos": Vector3(0.01315, 0.0422, 0.00595),
		"peak_pos": Vector3(0.9, 0.9, 0.9),
	},
	{
		"bone": "DEF-ass.R", "label": "ass_r",
		"amp_rot": Vector3.ZERO,
		"peak_rot": Vector3.ZERO,
		"amp_pos": Vector3(0.0099, 0.04985, 0.0038),
		"peak_pos": Vector3(0.075, 0.075, 0.075),
	},
]

## Fase do ciclo de thrust (0-1) para o tempo t em segundos.
func cycle_phase(t: float) -> float:
	return fposmod(t * CYCLE_HZ, 1.0)

func _chan(phase: float, amp: float, peak: float) -> float:
	return amp * cos(TAU * (phase - peak))

## Amostra do movimento no tempo t (segundos): {nome do osso: {"rot": Vector3
## (radianos), "pos": Vector3 (metros)}}. Offsets em torno da pose base da
## cavalgada, no espaco do esqueleto. O integrador aplica com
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
		"bones": bone_names(),
	}
