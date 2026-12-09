extends RefCounted
## Menu V2 — pose `boner` (erecao / thrust vaginal).
##
## A Hibana na posicao do `hibana_boner.blend`: quadril em thrust com
## ciclo de 40 frames e o penis ereto (`penis.001`) balancando com a
## haste. A personagem age exatamente como no render nos frames de
## foco (200–400).
##
## Dados medidos no `hibana_boner.blend` (nao copiar de outra
## personagem nem de outra pose):
## - Cena: frames 200–400 (atual 275). Marcadores: F_200 (200),
##   F_210 (220), F_240 (240). Acao da personagem `kat.001` (rig.002,
##   927 ossos, 405 ossos com keyframes), range 1–410.
## - `body.011`: armature `rig.002`, SEM shape keys.
## - Ciclo de thrust: picos do quadril em 220, 260, 300, 340, 380 —
##   periodo de 40 frames (0,6 Hz a 24 fps, periodo 1,667 s), o mesmo
##   do ride. O thrust e dirigido pelo quadril.
## - Quadril (`hips`, F-Curve local): rotX 13,94 deg, locZ 61,3 mm,
##   locY 12,6 mm, locX 4,1 mm. Assinatura de thrust quase identica a
##   do ride (rotX 13,9 deg, locZ 51 mm) — por isso o enquadramento
##   reusa a estacao traseira/vaginal do ride.
## - Peitos (`DEF-breast.L/R`), nadegas (`DEF-ass.L/R`), maxilar
##   (`jaw_master`, `DEF-jaw`) e pelve (`DEF-pelvis.L/R`): SEM
##   keyframes neste arquivo (0,00 em todos os canais). Nao ha jiggle
##   independente keyframed aqui — peitos e nadegas so acompanham o
##   corpo passivamente (via constraints). Diferente do ride, onde
##   `DEF-breast`/`DEF-ass` sao keyframed com balanco proprio. Nao
##   inventar jiggle nesta pose.
## - Penis: `penis.001` presente, `RIG-Armature.001`, acao
##   `RIG-Armature.001Action` (2–401). Ossos keyframed: `Bone`,
##   `Bone.001`, `Bone.002`, `root`, `tweak_Bone`, `tweak_Bone.001`,
##   `tweak_Bone.002`, `tweak_Bone.003`. Haste (rotX, F-Curve local):
##   `Bone` 51,71 deg, `Bone.002` 37,40 deg, `Bone.001` 25,98 deg —
##   a haste balanca bastante (base ~52 deg, afinando para ~26 deg
##   na ponta). `root` e os `tweak_*` estao parados no foco (0,00).
##   O pico de fase do balanco da haste nao foi medido separadamente;
##   ele e dirigido em fase com o thrust (pico em 220), melhor leitura
##   disponivel — o penis e a personagem compartilham a mesma janela
##   de acao e o mesmo ciclo.
## - Fluido: `cum.001` AUSENTE neste arquivo — nao ha fluido no boner.
##   Nao inventar fluido aqui.
## - Lineart: objeto `GPencil` presente na colecao `lineart` (0 tracos
##   guardados; os modificadores Line Art geram ao vivo, como no base).
##   A lineart bakada do agente 3 segue o rig.
## - Ha um segundo penis no arquivo (`penis.005` + `RIG-Armature.003`)
##   que NAO e o do boner. O do boner e `penis.001`/`RIG-Armature.001`.
##
## Enquadramento: a pose reusa a estacao traseira legada (mesma do ride,
## `sex_positions.gd` "rear") — o thrust e vaginal e a assinatura do
## quadril bate com a do ride. A postura-base do corpo (em pe, ajoelhada,
## deitada) nao foi medida osso a osso; so os canais desta pose (quadril,
## haste) foram medidos. A estacao e o enquadramento de thrust, nao uma
## camera medida no arquivo.

const ID := "boner"
const DISPLAY_NAME := "Boner"
const SOURCE_BLEND := "blender-models/hibana_boner.blend"

## Perfil e modelo da personagem (totalmente Hibana — sem escolha).
const PROFILE_PATH := "res://rig/hibana.tres"
const MODEL_PATH := "res://assets/hibana.glb"
const SKELETON_PATH := "ArmatureHibana/Skeleton3D"

## Peca global nova (agente 2) e lineart (agente 3).
const PIECE_PATH := "res://assets/penis_hibana.glb"
const LINEART_PATH := "res://assets/hibana_lineart.glb"

## Linha do tempo do source (frames do Blender, 24 fps).
const FPS := 24.0
const FOCUS_START_FRAME := 200
const FOCUS_END_FRAME := 400
const CYCLE_FRAMES := 40.0
const CYCLE_HZ := 0.6
const CYCLE_PERIOD := 1.0 / CYCLE_HZ
## Primeiro pico do ciclo medido (quadril locZ e rotQ-X).
const CYCLE_PEAK_FRAME := 220.0

## Quadril (faixa medida, F-Curve local de `hips`, frames 200–400).
## Amplitude = metade da faixa (o valor senoidal oscila em torno da media).
const HIPS_ROTX_RANGE_DEG := 13.94
const HIPS_LOCZ_RANGE_MM := 61.3
const HIPS_LOCY_RANGE_MM := 12.6
const HIPS_LOCX_RANGE_MM := 4.1

## Haste do penis (faixa medida, F-Curve local, frames 200–400).
const SHAFT_BONE_ROTX_RANGE_DEG := 51.71
const SHAFT_BONE_002_ROTX_RANGE_DEG := 37.40
const SHAFT_BONE_001_ROTX_RANGE_DEG := 25.98

## Peitos, nadegas e maxilar NAO tem keyframes neste arquivo — seguem o
## corpo passivamente. Declarado para ninguem inventar jiggle ou boca aqui.
const BREAST_JIGGLE := false
const ASS_JIGGLE := false
const JAW_MOTION := false

## Sem fluido neste arquivo (`cum.001` ausente).
const HAS_FLUID := false

## Ancora da zona de thrust (vaginal, como no ride).
const ANCHOR_KIND := "vaginal"

## Enquadramento da estacao traseira legada (S25, `sex_positions.gd`).
const STATION := {
	"name": "Boner",
	"primary": "vaginal",
	"base": 6,
	"zoom": 1.0,
	"reach": 0.60,
	"height": 0.10,
	"floor": 0.10,
	"push": 0.090,
	"pull": 0.50,
	"shift": 0.03,
	"face": "back",
	"pose": "rear",
}


func id() -> String:
	return ID


func display_name() -> String:
	return DISPLAY_NAME


func source_blend() -> String:
	return SOURCE_BLEND


func profile_path() -> String:
	return PROFILE_PATH


func model_path() -> String:
	return MODEL_PATH


func skeleton_path() -> String:
	return SKELETON_PATH


func piece_path() -> String:
	return PIECE_PATH


func lineart_path() -> String:
	return LINEART_PATH


func piece_available() -> bool:
	return ResourceLoader.exists(PIECE_PATH)


func lineart_available() -> bool:
	return ResourceLoader.exists(LINEART_PATH)


## A pose tem movimento (thrust do quadril + balanco da haste).
func has_motion() -> bool:
	return true


## A lineart alinha nesta pose; ela deve ser mostrada.
func lineart_visible() -> bool:
	return true


## Peitos, nadegas e maxilar nao tem movimento proprio nesta pose.
func breast_jiggle() -> bool:
	return BREAST_JIGGLE


func ass_jiggle() -> bool:
	return ASS_JIGGLE


func jaw_motion() -> bool:
	return JAW_MOTION


## Sem fluido neste arquivo.
func has_fluid() -> bool:
	return HAS_FLUID


## Enquadramento (mesmas chaves do `POSITIONS` de `sex_positions.gd`).
func station_spec() -> Dictionary:
	return STATION.duplicate()


## Coloca a personagem na pose: na origem, de frente para +Z (a frente
## da malha), sem rotacao. A postura-base do corpo do `hibana_boner`
## nao foi medida osso a osso — so os canais desta pose (quadril, haste)
## foram medidos; o runtime aplica a base da estacao (`sex_positions.gd`).
func apply_to_character(model: Node3D) -> void:
	if model == null:
		return
	model.position = Vector3.ZERO
	model.rotation = Vector3.ZERO
	model.scale = Vector3.ONE


## Frame de Blender correspondente a `seconds` dentro do foco.
func frame_for_time(seconds: float) -> float:
	return FOCUS_START_FRAME + seconds * FPS


## Fase do ciclo de thrust (0..1): 0 no pico medido (frame 220), com
## periodo de 40 frames. O quadril e a haste compartilham este ciclo.
func cycle_phase(frame: float) -> float:
	return fposmod(frame - CYCLE_PEAK_FRAME, CYCLE_FRAMES) / CYCLE_FRAMES


## Amplitude senoidal de um canal: metade da faixa medida. O valor e
## amp * cos(TAU * fase): maximo na fase 0 (pico medido, frame 220).
func _chan(frame: float, range_value: float) -> float:
	return 0.5 * range_value * cos(TAU * cycle_phase(frame))


## Inclinacao do quadril em graus (faixa medida: 13,94 deg), em fase
## com o ciclo de thrust.
func hips_pitch_deg(frame: float) -> float:
	return _chan(frame, HIPS_ROTX_RANGE_DEG)


## Subida/descida do quadril em mm (faixa medida: 61,3 mm), em fase
## com o ciclo de thrust. Blender Z (altura) -> Godot Y.
func hips_rise_mm(frame: float) -> float:
	return _chan(frame, HIPS_LOCZ_RANGE_MM)


## Deslocamento lateral do quadril em mm (faixa medida: 12,6 mm).
## Blender Y (profundidade) -> Godot Z.
func hips_depth_mm(frame: float) -> float:
	return _chan(frame, HIPS_LOCY_RANGE_MM)


## Balanco da haste em graus (faixa medida por osso): `Bone` 51,71 deg,
## `Bone.002` 37,40 deg, `Bone.001` 25,98 deg. Em fase com o thrust.
func shaft_swing_deg(frame: float) -> float:
	return _chan(frame, SHAFT_BONE_ROTX_RANGE_DEG)


func shaft_swing_002_deg(frame: float) -> float:
	return _chan(frame, SHAFT_BONE_002_ROTX_RANGE_DEG)


func shaft_swing_001_deg(frame: float) -> float:
	return _chan(frame, SHAFT_BONE_001_ROTX_RANGE_DEG)


## Deslocamento da ponta da haste em mm ao longo do balanco. A haste
## tem ~52 deg de balanco na base; a ponta acompanha o ciclo de thrust.
func thrust_mm(frame: float) -> float:
	return hips_rise_mm(frame)


func describe() -> String:
	return "boner: thrust vaginal (f200-400), ciclo 40f 0,6 Hz, quadril 13,94 deg / 61,3 mm, haste 51,7 deg, sem jiggle, sem fluido"
