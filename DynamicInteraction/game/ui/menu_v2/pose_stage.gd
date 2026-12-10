extends Node3D
## Menu V2 — palco de pose (Hibana only).
##
## Recebe um `pose_id` (via metadata `pose_id` / `pose_script_path`,
## colocada pelo Menu V2 antes de `change_scene_to_node`), carrega a
## Hibana pelo `character_manager` (o mesmo mecanismo do V1 — não há
## carregador próprio aqui), aplica a pose e roda o movimento dela.
## Voltar: botão "Voltar ao Menu V2" (ou a cena inicial é o Menu V2).
##
## Interface das poses (cada arquivo `game/poses/hibana_<id>.gd` expõe
## um subconjunto — o palco testa com `has_method` antes de chamar):
##   - Todas: `apply_to_character(model)`, `piece_available()`,
##     `lineart_available()`, `has_motion()`.
##   - `sample(t)`: ride, amazon, ass — {osso: {"rot": Vector3 (rad),
##     "pos": Vector3 (m)}} no espaço do esqueleto, offsets em torno da
##     pose base. Aplicado com `set_bone_pose_rotation/position`.
##   - `frame_for_time(seconds)` + canais por frame: blow (boca por
##     `jaw_angle_deg`, ~10° no `DEF-jaw`), boner (quadril por
##     `hips_pitch_deg` / `hips_rise_mm` / `hips_depth_mm`, já em
##     espaço Godot — ver o arquivo da pose), cum (corpo congelado,
##     só o fluido, que é estado e não osso).
##   - Câmera: `camera_eye()`/`camera_look()` (base, já em Godot);
##     `camera_pos()` (cum, em coordenadas de MUNDO DO BLENDER —
##     Z é a altura — por isso é convertida (x, z, y) para Godot);
##     senão, derivada do dicionário de enquadramento (`spec()` /
##     `station_spec()`): lado por `face` ("front" → +Z, "back" → −Z),
##     distância 2,4 m / zoom, altura 1,0 m + `height`.
##
## A peça (`penis_hibana.glb`, agente 2) ainda não é mostrada no palco;
## o palco mostra a personagem na pose sem a peça e não quebra por isso.
## A lineart é em tempo real (screen-space, a partir da profundidade):
## desenha as bordas da visão atual a cada frame — o bake do GPencil
## (`hibana_lineart.glb`) foi removido do palco porque só era correto
## na pose frontal do frame 2.
## O fluido (blow/cum) é estado, não osso: o palco só mostra a
## quantidade no rótulo — o visual do fluido pertence ao trabalho de
## fluido.

const CharacterManagerScript := preload("res://gameplay/character_manager.gd")
const PelvisPlaneLoaderScript := preload("res://ui/menu_v2/pelvis_plane_loader.gd")
const RealtimeLineartScript := preload("res://ui/menu_v2/realtime_lineart.gd")
const AffordanceLayerScript := preload("res://ui/menu_v2/affordance_layer.gd")
const PROFILE_PATH := "res://rig/hibana.tres"
const MENU_V2_SCENE := "res://ui/menu_v2/menu_v2.tscn"

## Enquadramento padrão quando a pose não dá câmera nem enquadramento.
const DEFAULT_EYE := Vector3(0.0, 1.0, 2.4)
const DEFAULT_LOOK := Vector3(0.0, 1.0, 0.0)
const DEFAULT_DIST := 2.4

## N2 — olhar para trás (V15): o giro de ~180° é impossível por torção,
## então o botão "Olhar" muda a visão para um close frontal do rosto nas
## poses traseiras (face "back" explícita: ass, ride, boner). O close
## mostra o rosto em 3/4 (como as janelas de olhar do V15: rosto em 3/4,
## cabeça e ombros no alto do quadro), com a câmera na frente do rosto.
## É manual: clicar no botão muda a visão na hora (não há contagem de
## segundos). Nas poses frontais a personagem já olha para a câmera — sem corte.
const N2_DIST_FWD := 0.80
const N2_DIST_SIDE := 0.40
const N2_EYE_DROP := 0.12

var _pose_id: String = ""
var _pose: RefCounted = null
var _profile: Resource = null
var _skeleton: Skeleton3D = null
var _model: Node3D = null
var _time: float = 0.0
## N2: câmera principal (restaurada fora do corte), se o corte vale
## nesta pose, e se estamos dentro do corte (para restaurar só na saída).
var _main_eye := DEFAULT_EYE
var _main_look := DEFAULT_LOOK
var _n2_applies := false
var _in_n2_cut := false
## Olhar para trás (o corte N2): desligado por padrão (visão normal); o
## botão "Olhar" no canto superior direito (embaixo do botão "Roupa")
## muda a visão na hora — clicar liga o close do rosto, clicar de novo
## volta à visão normal. Não há contagem de segundos.
var _lookback_on: bool = false
## Affordance (bolinha azul + linha branca): camada visual dos locais
## interagíveis; não move ossos nem toca no Active Body.
var _affordances: Node = null
var _bone_index: Dictionary = {}
## Postura base local por osso ({osso: {"rot": Quaternion, "pos": Vector3,
## "scale"?: Vector3}}), aplicada em _apply_base_pose(); o movimento soma
## por cima dela.
var _base_pose: Dictionary = {}
## Roupa: malhas de vestuário do perfil (upper/lower clothes), ligadas
## por padrão; o botão "Roupa" no canto superior direito desliga/liga.
## Sapatos e acessórios ficam (como no V1: choker e sapatos permanecem).
var _clothes_on: bool = true
var _clothes_meshes: Array[MeshInstance3D] = []

@onready var _camera: Camera3D = $Camera3D
@onready var _light: DirectionalLight3D = $Light
@onready var _mount: Node3D = $Model
@onready var _status_label: Label = $CanvasLayer/StatusLabel
@onready var _back_button: Button = $CanvasLayer/BackButton
@onready var _clothes_button: Button = $CanvasLayer/ClothesButton
@onready var _lookback_button: Button = $CanvasLayer/LookBackButton
@onready var _affordance_button: Button = $CanvasLayer/AffordanceButton


func _ready() -> void:
	_back_button.pressed.connect(_on_back_pressed)
	_clothes_button.pressed.connect(_on_clothes_pressed)
	_lookback_button.pressed.connect(_on_lookback_pressed)
	_affordance_button.pressed.connect(_on_affordance_pressed)
	# Luz vindo da frente e de cima, para a personagem não ficar escura.
	_light.rotation_degrees = Vector3(-50.0, 30.0, 0.0)
	var pose_id := str(get_meta("pose_id", ""))
	var script_path := str(get_meta("pose_script_path", ""))
	if pose_id.is_empty() or script_path.is_empty():
		_fail("Pose não informada.")
		return
	_setup(pose_id, script_path)


func _process(delta: float) -> void:
	if _pose == null or _skeleton == null:
		return
	_time += delta
	_drive_motion()
	_update_n2_camera()
	_update_status()


func _setup(pose_id: String, script_path: String) -> void:
	_pose_id = pose_id
	var script := load(script_path) as GDScript
	if script == null:
		_fail("Não consegui carregar a pose: %s" % script_path)
		return
	_pose = script.new()
	if _pose == null:
		_fail("Não consegui instanciar a pose: %s" % script_path)
		return
	# The pose declares its own profile (male_base -> res://rig/male.tres);
	# Hibana poses keep the default below. The stage stays character-agnostic.
	var profile_path := PROFILE_PATH
	if _pose.has_method("profile_path"):
		var pose_profile := str(_pose.profile_path())
		if not pose_profile.is_empty():
			profile_path = pose_profile
	var profile := load(profile_path) as Resource
	if profile == null:
		_fail("Não consegui carregar o perfil: %s" % profile_path)
		return
	_profile = profile
	# Mesmo mecanismo do V1 (character_manager.prepare): instancia o
	# modelo do perfil, monta em $Model e valida (o validador exige a
	# instância na árvore — por isso o carregamento é no _ready, e não
	# antes da troca de cena).
	var manager := CharacterManagerScript.new()
	var prepared: Dictionary = manager.prepare(_mount, profile)
	if prepared.is_empty():
		var errors: PackedStringArray = manager.last_errors
		_fail("Não consegui carregar a Hibana: %s" % "; ".join(errors))
		return
	_model = prepared["model"] as Node3D
	_skeleton = prepared["skeleton"] as Skeleton3D
	if _model == null or _skeleton == null:
		_fail("Personagem sem modelo ou esqueleto.")
		return
	if _pose.has_method("apply_to_character"):
		_pose.apply_to_character(_model)
	_cache_bones()
	_collect_clothes_meshes()
	# Postura base ANTES do movimento: sem ela a personagem fica em
	# T-pose e só o jiggle é aplicado por cima. A postura base é a pose
	# LOCAL (rot + pos) medida no Blender; o palco aplica direto.
	_apply_base_pose()
	# Desenho da pelve (Plane.001 do hibana_ride.blend): o patch segue a
	# pelve via DEF-spine. Não quebra se o GLB não existir.
	PelvisPlaneLoaderScript.attach_pelvis_plane(_skeleton)
	# Lineart em tempo real (screen-space, profundidade): desenha as
	# bordas da VISÃO atual (pose + câmera) a cada frame. Substitui o
	# bake do GPencil (hibana_lineart.glb), que era correto só para a
	# pose frontal do frame 2 e flutuava nas outras poses (print do
	# Lucas, 2026-12-09). O GLB bakado e o lineart_loader.gd ficam no
	# projeto (não apagados), mas sem ligação no palco. O outline cobre
	# tudo o que está na viewport (Hibana, masculino, peça, patch).
	RealtimeLineartScript.attach(_camera)
	# Affordance: bolinha azul sobre os locais interagíveis + linha
	# branca da direção. A camada descobre o esqueleto da peça sozinha
	# (o palco ainda não a carrega em HEAD) — a ordem aqui não importa.
	_affordances = AffordanceLayerScript.new()
	add_child(_affordances)
	_affordances.setup(_skeleton, _camera, _pose_id)
	_frame_camera()
	_status_label.text = "Pose: %s" % _pose_name()
	print("[PoseStage] pose %s loaded" % _pose_id)


func _cache_bones() -> void:
	_bone_index.clear()
	if _skeleton == null:
		return
	var names: Array = []
	if _pose.has_method("bone_names"):
		names = _pose.bone_names()
	# Canais por frame (blow: mandíbula; boner: quadril) e a cabeça
	# (DEF-spine.006, o alvo do close frontal do N2).
	for extra in ["DEF-jaw", "DEF-jaw_master", "DEF-spine", "DEF-spine.006"]:
		if not names.has(extra):
			names.append(extra)
	# Ossos da postura base.
	if _pose.has_method("base_pose"):
		var bp: Dictionary = _pose.base_pose()
		for bone_name in bp.keys():
			if not names.has(bone_name):
				names.append(bone_name)
	for bone_name in names:
		var idx := _skeleton.find_bone(String(bone_name))
		if idx >= 0:
			_bone_index[String(bone_name)] = idx


## Profundidade de um osso na hierarquia (0 = sem pai). Usada para
## ordenar a aplicação da postura base (pais primeiro).
func _bone_depth(idx: int) -> int:
	var depth := 0
	var cur := _skeleton.get_bone_parent(idx)
	while cur >= 0:
		depth += 1
		cur = _skeleton.get_bone_parent(cur)
	return depth


## Aplica a postura base da pose (`base_pose()`: {osso: {"rot":
## Quaternion, "pos": Vector3, "scale"?: Vector3}} em espaço do esqueleto
## — poses LOCAIS já convertidas no Blender (local = G[pai Godot]^-1 *
## G[osso]). Aplica direto via set_bone_pose_*, pais primeiro. Preenche
## _base_pose com a pose local por osso (para o movimento somar por cima).
## A "scale" é opcional e retrocompatível: poses sem ela não mudam. Quando
## presente (ride, tentativa 3 — delta sobre o repouso do GLB), a escala
## por osso é aplicada via set_bone_pose_scale e sobrevive ao _drive_motion
## (que só toca rotação/posição).
func _apply_base_pose() -> void:
	_base_pose.clear()
	if _skeleton == null or _pose == null:
		return
	if not _pose.has_method("base_pose"):
		return
	var base: Dictionary = _pose.base_pose()
	if base.is_empty():
		return
	# Ordena por profundidade (pais primeiro).
	var items: Array = []
	for bone_name in base.keys():
		var idx: int = _bone_index.get(String(bone_name), -1)
		if idx < 0:
			continue
		items.append({"name": String(bone_name), "idx": idx, "depth": _bone_depth(idx)})
	items.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["depth"] < b["depth"])
	for item in items:
		var idx: int = item["idx"]
		var ch: Dictionary = base[item["name"]]
		if not ch.has("rot") or not ch.has("pos"):
			continue
		_skeleton.set_bone_pose_rotation(idx, ch["rot"])
		_skeleton.set_bone_pose_position(idx, ch["pos"])
		var stored: Dictionary = {"rot": ch["rot"], "pos": ch["pos"]}
		if ch.has("scale"):
			_skeleton.set_bone_pose_scale(idx, ch["scale"])
			stored["scale"] = ch["scale"]
		_base_pose[item["name"]] = stored
	print("[PoseStage] base pose aplicada: %d ossos" % _base_pose.size())


## Pose local base de um osso (rotação + posição). Identidade quando o
## osso não está na postura base (ex.: pose `base`, sem base_pose()).
func _base_of(bone_name: String) -> Dictionary:
	if _base_pose.has(bone_name):
		return _base_pose[bone_name]
	return {"rot": Quaternion.IDENTITY, "pos": Vector3.ZERO}


func _drive_motion() -> void:
	# 1. Poses com sample(t) (ride, amazon, ass): offsets por osso,
	# SOMADOS à postura base (rotação: base * offset; posição: base + offset;
	# escala: base * fator, quando o canal traz "scale" -- a escala da
	# cadeia da coluna varia ao longo do ciclo e move o peito, que nao tem
	# canal proprio; sem ela o jiggle do peito fica parcial).
	if _pose.has_method("sample"):
		var offsets: Dictionary = _pose.sample(_time)
		for bone_name in offsets.keys():
			var idx: int = _bone_index.get(String(bone_name), -1)
			if idx < 0:
				continue
			var ch: Dictionary = offsets[bone_name]
			var base: Dictionary = _base_of(String(bone_name))
			if ch.has("rot"):
				var off_rot := Quaternion.from_euler(ch["rot"])
				_skeleton.set_bone_pose_rotation(idx, base["rot"] * off_rot)
			if ch.has("pos"):
				_skeleton.set_bone_pose_position(idx, base["pos"] + ch["pos"])
			if ch.has("scale"):
				var base_scale: Vector3 = base.get("scale", Vector3.ONE)
				_skeleton.set_bone_pose_scale(idx, base_scale * ch["scale"])
		return
	# 2. Poses por frame (blow, boner, cum).
	if not _pose.has_method("frame_for_time"):
		return
	var frame: float = _pose.frame_for_time(_time)
	# Blow: abertura da boca por osso (~10° no DEF-jaw).
	if _pose.has_method("jaw_angle_deg"):
		_set_jaw(_pose.jaw_angle_deg(frame))
	# Boner: quadril (pitch em rotX; no quadro local do pai, Z é altura
	# e Y é profundidade — rise vai em Z, depth em Y).
	if _pose.has_method("hips_pitch_deg"):
		var pitch: float = deg_to_rad(float(_pose.hips_pitch_deg(frame)))
		var rise: float = 0.0
		var depth: float = 0.0
		if _pose.has_method("hips_rise_mm"):
			rise = float(_pose.hips_rise_mm(frame)) / 1000.0
		if _pose.has_method("hips_depth_mm"):
			depth = float(_pose.hips_depth_mm(frame)) / 1000.0
		_set_hips(pitch, rise, depth)
	# Cum: corpo congelado — nenhum movimento de osso (só o fluido,
	# que é estado e aparece no rótulo).


func _set_jaw(angle_deg: float) -> void:
	# DEF-jaw é o osso de deformação (tem o peso da pele); DEF-jaw_master
	# é o controle. Girar só um evita dobrar a abertura. O eixo é o X
	# local (dobradiça); o sinal é a melhor leitura do medido no blow
	# (rotX do maxilar aumenta ~10° ao abrir) — se abrir ao contrário no
	# aparelho, é uma inversão de sinal aqui. Soma por cima da postura
	# base do maxilar.
	var idx: int = _bone_index.get("DEF-jaw", -1)
	var bone_name := "DEF-jaw"
	if idx < 0:
		idx = _bone_index.get("DEF-jaw_master", -1)
		bone_name = "DEF-jaw_master"
	if idx < 0:
		return
	var base: Dictionary = _base_of(bone_name)
	_skeleton.set_bone_pose_rotation(idx, base["rot"] * Quaternion(Vector3.RIGHT, deg_to_rad(angle_deg)))


func _set_hips(pitch_rad: float, rise_m: float, depth_m: float) -> void:
	var idx: int = _bone_index.get("DEF-spine", -1)
	if idx < 0:
		return
	# Soma por cima da postura base da coluna.
	var base: Dictionary = _base_of("DEF-spine")
	_skeleton.set_bone_pose_rotation(idx, base["rot"] * Quaternion(Vector3.RIGHT, pitch_rad))
	_skeleton.set_bone_pose_position(idx, base["pos"] + Vector3(0.0, depth_m, rise_m))


func _framing_dict() -> Dictionary:
	if _pose.has_method("spec"):
		var spec: Dictionary = _pose.spec()
		if spec.has("framing") and spec["framing"] is Dictionary:
			return spec["framing"]
	if _pose.has_method("station_spec"):
		return _pose.station_spec()
	return {}


func _face_for(framing: Dictionary) -> String:
	if framing.has("face"):
		return str(framing["face"])
	# Sem "face": o oral é frontal, o vaginal é traseiro.
	var primary := ""
	if _pose.has_method("spec"):
		primary = str(_pose.spec().get("primary", ""))
	if primary.is_empty() and _pose.has_method("station_spec"):
		primary = str(_pose.station_spec().get("primary", ""))
	if primary == "oral":
		return "front"
	return "back"


## AABB dos ossos da pose no espaço do palco (para enquadrar a câmera
## na personagem de verdade). Os ossos são os da pose (_bone_index);
## a margem no enquadramento cobre a malha além dos ossos.
func _skeleton_aabb() -> AABB:
	var aabb := AABB()
	var first := true
	for bone_name in _bone_index.keys():
		var idx := int(_bone_index[bone_name])
		var xf: Transform3D = _skeleton.get_bone_global_pose(idx)
		var p: Vector3 = _skeleton.global_transform * xf.origin
		if first:
			aabb = AABB(p, Vector3.ZERO)
			first = false
		else:
			aabb = aabb.expand(p)
	return aabb


func _frame_camera() -> void:
	var eye := DEFAULT_EYE
	var look := DEFAULT_LOOK
	if _pose.has_method("camera_eye") and _pose.has_method("camera_look"):
		# Base: já em coordenadas Godot.
		eye = _pose.camera_eye()
		look = _pose.camera_look()
	elif _pose.has_method("camera_pos"):
		# Cum: camera_pos/hips_pos estão em mundo do Blender (Z é a
		# altura) — converte (x, y, z) Blender -> (x, z, y) Godot.
		eye = _blender_to_godot(_pose.camera_pos())
		if _pose.has_method("hips_pos"):
			look = _blender_to_godot(_pose.hips_pos())
	else:
		var framing := _framing_dict()
		if not framing.is_empty():
			var face := _face_for(framing)
			var zoom := float(framing.get("zoom", 1.0))
			var height := float(framing.get("height", 0.10))
			var side := 1.0 if face == "front" else -1.0
			# Enquadra a AABB da pose: a câmera fica na frente/atrás,
			# olhando para o centro da personagem, à distância que cabe
			# a altura e a largura dela no quadro (com margem para a
			# malha além dos ossos). Antes era um ponto fixo (0,1,0) e
			# uma distância fixa (2,4/zoom) para todas as poses — por
			# isso umas ficavam longe demais e outras perto demais.
			var aabb := _skeleton_aabb()
			var center := aabb.get_center()
			var half_h := maxf(aabb.size.y * 0.5, 0.1)
			var half_w := maxf(aabb.size.x * 0.5, 0.1)
			var vp_size := _camera.get_viewport().get_visible_rect().size
			var aspect := 16.0 / 9.0
			if vp_size.x > 0.0 and vp_size.y > 0.0:
				aspect = vp_size.aspect()
			var fov_rad := deg_to_rad(_camera.fov * 0.5)
			var dist_h := half_h / tan(fov_rad)
			var dist_w := half_w / (tan(fov_rad) * maxf(aspect, 0.1))
			var dist := maxf(dist_h, dist_w) * 1.2 / maxf(zoom, 0.1)
			dist += aabb.size.z * 0.5
			eye = Vector3(center.x, center.y + height, center.z + side * dist)
			look = Vector3(center.x, center.y + height, center.z)
	_camera.position = eye
	_camera.look_at(look, Vector3.UP)
	# N2: guarda a câmera principal e decide se o corte vale nesta pose
	# (só poses traseiras com face "back" explícita — base/blow/cum/amazon
	# não têm face "back" e ficam sem corte).
	_main_eye = eye
	_main_look = look
	_n2_applies = str(_framing_dict().get("face", "")) == "back"
	_in_n2_cut = false


## N2 — corte para o close frontal do rosto. Chamado todo frame depois
## de _drive_motion(): durante 4 s a cada 20 s (janelas do V15: ~0–5,
## ~20–23, ~40–47 s), a câmera corta para a frente do rosto em 3/4;
## fora da janela, volta à câmera principal. É um corte (troca
## instantânea), não um movimento de câmera.
func _update_n2_camera() -> void:
	if not _n2_applies or not _lookback_on:
		if _in_n2_cut:
			_camera.position = _main_eye
			_camera.look_at(_main_look, Vector3.UP)
			_in_n2_cut = false
		return
	var head_idx: int = _bone_index.get("DEF-spine.006", -1)
	if head_idx < 0:
		return
	# Rosto no espaço do palco (a pele recebe a pose; com o híbrido ela é
	# sincronizada a partir da referência, então o valor é o visível).
	var head_xf: Transform3D = _skeleton.get_bone_global_pose(head_idx)
	var head_pos: Vector3 = _skeleton.global_transform * head_xf.origin
	# Direção do rosto = eixo Z local da cabeça (na base, ereta e de
	# frente para +Z, é o +Z — medido na sonda probe_n2.gd). Só a
	# componente horizontal: a câmera fica na altura do rosto.
	var face_dir: Vector3 = _skeleton.global_transform.basis * head_xf.basis.z
	face_dir.y = 0.0
	if face_dir.length() < 0.01:
		# Rosto na vertical (olhando para cima/baixo): usa a frente do
		# corpo (da câmera principal ao rosto, no plano horizontal).
		face_dir = head_pos - _main_eye
		face_dir.y = 0.0
		if face_dir.length() < 0.01:
			face_dir = Vector3(0.0, 0.0, 1.0)
	face_dir = face_dir.normalized()
	# 3/4 pela direita dela (~30°): frente + lateral; câmera levemente
	# abaixo do rosto (POV baixo do V15 — rosto no alto do quadro).
	var right := face_dir.cross(Vector3.UP).normalized()
	var eye := head_pos + face_dir * N2_DIST_FWD + right * N2_DIST_SIDE
	eye.y = head_pos.y - N2_EYE_DROP
	_camera.position = eye
	_camera.look_at(head_pos, Vector3.UP)
	_in_n2_cut = true


func _blender_to_godot(v: Vector3) -> Vector3:
	return Vector3(v.x, v.z, v.y)


func _pose_name() -> String:
	if _pose == null:
		return _pose_id
	if _pose.has_method("display_name"):
		return str(_pose.display_name())
	# Poses sample(t) (ride, amazon, ass) expõem o nome na constante
	# POSE_NAME, não num método display_name().
	var script := _pose.get_script() as GDScript
	if script != null and script.has_method("get_script_constant_map"):
		var constants: Dictionary = script.get_script_constant_map()
		if constants.has("POSE_NAME"):
			return str(constants["POSE_NAME"])
	return _pose_id


func _update_status() -> void:
	var text := "Pose: %s" % _pose_name()
	if _pose.has_method("fluid_amount") and _pose.has_method("frame_for_time"):
		var fluid: float = _pose.fluid_amount(_pose.frame_for_time(_time))
		if fluid > 0.0:
			text += "  · fluido %.0f%%" % (fluid * 100.0)
	_status_label.text = text


## Malhas de vestuário do perfil (upper/lower clothes — `body_010` e
## `dress_001` no `hibana.tres`). Sapatos (`body_009`) e acessórios ficam.
## Os nomes dos nós do GLB podem ter sufixo, por isso a busca é por
## "contém o nome do papel".
func _collect_clothes_meshes() -> void:
	_clothes_meshes.clear()
	if _model == null:
		return
	# Garment meshes come from the profile (upper/lower clothes), not
	# hardcoded names, so the toggle works for any character.
	var roles: Array = []
	if _profile != null:
		roles.append_array(_profile.mesh_roles.get("upper_clothes", []))
		roles.append_array(_profile.mesh_roles.get("lower_clothes", []))
	if roles.is_empty():
		roles = ["body_010", "dress_001"]
	for node in _model.find_children("*", "MeshInstance3D", true, false):
		var mesh_instance := node as MeshInstance3D
		if mesh_instance == null:
			continue
		for role in roles:
			if String(mesh_instance.name).contains(String(role)):
				_clothes_meshes.append(mesh_instance)
				break
	print("[PoseStage] malhas de roupa: %d" % _clothes_meshes.size())


func _on_clothes_pressed() -> void:
	_clothes_on = not _clothes_on
	for mesh_instance in _clothes_meshes:
		mesh_instance.visible = _clothes_on
	_clothes_button.text = "Roupa: ON" if _clothes_on else "Roupa: OFF"
	print("[PoseStage] roupa %s" % ("ON" if _clothes_on else "OFF"))


## Olhar para trás (N2): muda a visão na hora — clicar liga o close do
## rosto, clicar de novo volta à visão normal.
func _on_lookback_pressed() -> void:
	_lookback_on = not _lookback_on
	_lookback_button.text = "Olhar: ON" if _lookback_on else "Olhar: OFF"
	_update_n2_camera()
	print("[PoseStage] olhar para trás %s" % ("ON" if _lookback_on else "OFF"))


## Affordance: interruptor no canto (como o toggle do olho na V1) —
## liga/desliga a camada das bolinhas e da linha. Com a camada
## desligada as interações continuam existindo (agarre direto); só o
## indicador some. A seleção é preservada (semântica da V1).
func _on_affordance_pressed() -> void:
	if _affordances == null:
		return
	var show: bool = not _affordances.layer_visible()
	_affordances.set_layer_visible(show)
	_affordance_button.text = "Affordances: ON" if show else "Affordances: OFF"
	print("[PoseStage] affordances %s" % ("ON" if show else "OFF"))


func _on_back_pressed() -> void:
	get_tree().change_scene_to_file(MENU_V2_SCENE)


func _fail(message: String) -> void:
	_status_label.text = message
	push_warning("[PoseStage] %s" % message)
	print("[PoseStage] FAILED: %s" % message)
