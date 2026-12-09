extends RefCounted
## Menu V2 — pose `base` (referência).
##
## A Hibana na pose de referência do `hibana_base.blend`: em pé, de frente,
## no estado em que a lineart e o rig foram autorados. É a pose em que a
## lineart alinha com o corpo — a câmera fica reta à frente da personagem
## (o ângulo em que o desenho foi feito).
##
## A pose é estática (referência, sem movimento). O GLB já carrega a pose
## de viewport do frame 2 congelada na malha (bake `e800a7d`), então o
## estado de repouso importado É a pose de referência; não há keyframes
## para aplicar aqui.
##
## Dados medidos (não copiar de outra personagem):
## - Altura 1,595 m; perna 0,9362 m; 927 ossos; 173 DEF.
## - A malha olha para +Z (`front_sign = 1`); a frente da personagem é +Z.
## - Âncora oral: centróide de `skin.lips` medido no GLB pós-bake, em
##   espaço local de `DEF-spine.006`, em unidades de perna:
##   `Vector3(0., -.030, .138)` (commit `672e446`). A âncora antiga
##   `(0., .044, .098)` errava 69 mm para cima e 38 mm para trás.
## - A peça é o pênis novo do `hibana_blow` (`penis.001`, 860 v / 866 f),
##   exportado pelo agente 2 como `penis_hibana.glb`.

const ID := "base"
const DISPLAY_NAME := "Base / Referência"
const SOURCE_BLEND := "blender-models/hibana_base.blend"

## Perfil e modelo da personagem (totalmente Hibana — sem escolha).
const PROFILE_PATH := "res://rig/hibana.tres"
const MODEL_PATH := "res://assets/hibana.glb"
const SKELETON_PATH := "ArmatureHibana/Skeleton3D"

## Peça global nova (agente 2) e lineart (agente 3).
const PIECE_PATH := "res://assets/penis_hibana.glb"
const LINEART_PATH := "res://assets/hibana_lineart.glb"

## Medidas da personagem (metros, GLB pós-bake).
const HEIGHT_M := 1.595
const LEG_LENGTH_M := 0.9362
const BONE_COUNT := 927
const DEF_BONE_COUNT := 173

## Âncora oral medida (unidades de perna, local de DEF-spine.006).
const ORAL_ANCHOR := Vector3(0., -.030, .138)

## Enquadramento de referência: câmera reta à frente (+Z), na altura do
## meio do corpo, longe o bastante para o corpo inteiro (1,595 m) entrar
## no quadro. É o ângulo em que a lineart alinha com a personagem.
const CAMERA_EYE := Vector3(0., 1.0, 2.4)
const CAMERA_LOOK := Vector3(0., 1.0, 0.)

## A peça, na pose de referência, repousa na âncora oral (apontada para a
## boca), sem inserção. É o estado de repouso do POV; o engajamento
## pertence às poses de ação (oral, traseira), não à referência.
const PIECE_REST_ANCHOR := ORAL_ANCHOR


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


## A pose de referência não tem movimento: o repouso do GLB já é a pose.
func has_motion() -> bool:
	return false


## A lineart alinha nesta pose; ela deve ser mostrada.
func lineart_visible() -> bool:
	return true


func camera_eye() -> Vector3:
	return CAMERA_EYE


func camera_look() -> Vector3:
	return CAMERA_LOOK


func oral_anchor() -> Vector3:
	return ORAL_ANCHOR


func piece_rest_anchor() -> Vector3:
	return PIECE_REST_ANCHOR


## Coloca a personagem na pose de referência: na origem, de frente para
## +Z (a frente da malha), sem rotação. O repouso importado do GLB já é
## a pose do `hibana_base.blend`, então não há ossos para reposicionar.
func apply_to_character(model: Node3D) -> void:
	if model == null:
		return
	model.position = Vector3.ZERO
	model.rotation = Vector3.ZERO
	model.scale = Vector3.ONE
