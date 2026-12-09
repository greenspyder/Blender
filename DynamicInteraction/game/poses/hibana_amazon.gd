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
## Chave da ancora vaginal em adult_interaction.HIBANA_ANCHORS.
const ANCHOR_KIND := "vaginal"

## Canais de movimento. Cada canal: osso do esqueleto Godot, amplitude de
## rotacao (radianos, por eixo) e de translacao (metros, por eixo), e a
## fase de pico (em ciclos, 0-1) de cada eixo, medida a partir do inicio
## do ciclo (frame 680). O valor de um eixo e amp * cos(TAU * (fase - pico)):
## maximo na fase de pico medida, minimo meio ciclo depois.
## "assumido" = sem pico medido para o eixo; usa o pico do canal principal
## do mesmo osso (rotX para os peitos, locZ para as nadegas e para o quadril).
const CHANNELS := [
	{
		"bone": "DEF-spine", "label": "hips",
		"amp_rot": Vector3(0.27323, 0.14896, 0.01597),
		"peak_rot": Vector3(0.6, 0.6, 0.6),
		"amp_pos": Vector3(0.0785, 0.0555, 0.0151),
		"peak_pos": Vector3(0.5, 0.5, 0.5),
	},
	{
		"bone": "DEF-breast.L", "label": "breast_l",
		"amp_rot": Vector3(0.24958, 0.02199, 0.02409),
		"peak_rot": Vector3(0.1, 0.1, 0.1),
		"amp_pos": Vector3(0.1047, 0.0296, 0.009),
		"peak_pos": Vector3(0.1, 0.6, 0.1),
	},
	{
		"bone": "DEF-breast.R", "label": "breast_r",
		"amp_rot": Vector3(0.2508, 0.00192, 0.03002),
		"peak_rot": Vector3(0.1, 0.1, 0.1),
		"amp_pos": Vector3(0.09985, 0.03165, 0.0085),
		"peak_pos": Vector3(0.1, 0.6, 0.1),
	},
	{
		"bone": "DEF-ass.L", "label": "ass_l",
		"amp_rot": Vector3.ZERO,
		"peak_rot": Vector3.ZERO,
		"amp_pos": Vector3(0.0779, 0.06515, 0.0141),
		"peak_pos": Vector3(0.55, 0.55, 0.55),
	},
	{
		"bone": "DEF-ass.R", "label": "ass_r",
		"amp_rot": Vector3.ZERO,
		"peak_rot": Vector3.ZERO,
		"amp_pos": Vector3(0.06895, 0.1175, 0.01735),
		"peak_pos": Vector3(0.55, 0.55, 0.55),
	},
]

## Fase do ciclo de balanco (0-1) para o tempo t em segundos.
func cycle_phase(t: float) -> float:
	return fposmod(t * CYCLE_HZ, 1.0)

func _chan(phase: float, amp: float, peak: float) -> float:
	return amp * cos(TAU * (phase - peak))

## Amostra do movimento no tempo t (segundos): {nome do osso: {"rot": Vector3
## (radianos), "pos": Vector3 (metros)}}. Offsets em torno da pose base da
## amazona, no espaco do esqueleto. O integrador aplica com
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
