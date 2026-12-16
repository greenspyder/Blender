extends Node3D
## Menu V2 — camada de affordances (descoberta das interações).
##
## Mostra os locais interagíveis da pose como uma pequena bolinha azul
## de luz acima de cada local, e a direção da interação como uma linha
## branca quando o local é selecionado. A camada é só visual: não move
## mãos, não escreve no esqueleto nem no Active Body — desde o 0.2
## (2026-12-16) o arraste a partir da bolinha selecionada é do palco
## (pose_stage + controles_02.gd: bandas/seios por lado, peça reta).
##
## Desenho (Lucas, 2026-12-09 17:21, DECIDIDO; CONTROL_INTERFACE_DESIGN.md
## §8.1 e docs/AFFORDANCES.md na V1):
##   - A bolinha fica acima do local e some quando o usuário interage
##     com aquele local, ou quando o interruptor no canto da tela
##     (botão "Affordances", como o do olho na V1) desliga a camada.
##   - A linha branca mostra a direção (e o alcance) da interação do
##     local selecionado. Não tem X nela — clicar fora da linha dispensa
##     (a linha some e as bolinhas voltam).
##   - As interações continuam existindo com a camada desligada (o
##     usuário agarra direto); a camada só mostra onde elas estão.
##
## Locais por pose (LOCATIONS_BY_POSE): os locais são anatômicos
## (quadril, peito, boca, peça) e seguem as formas da V1 (F1 quadril,
## F2 peito, F3 boca/cabeça, F4 peça). A peça só aparece quando o
## esqueleto dela existe no palco — o carregamento da peça é do trabalho
## do masculino, ainda não commitado em HEAD. A camada procura o
## esqueleto da peça por conta própria nos primeiros segundos e o local
## fica fora até ele existir.

const BALL_RADIUS := 0.035
const BALL_HIT_RADIUS_PX := 40.0
const BALL_BLUE := Color(0.1, 0.3, 1.0)
const LINE_WHITE := Color(1.0, 1.0, 1.0)
## D3: contorno escuro atrás da linha branca — a linha continua branca
## como na V1, mas sobre o vestido branco ela some; o contorno (halo de
## ~2 px de cada lado) faz a linha ler sobre qualquer fundo.
const LINE_OUTLINE := Color(0.02, 0.05, 0.2)
const LINE_OUTLINE_WIDTH := 7.0
const PULSE_SPEED := 3.0
const PULSE_AMOUNT := 0.08
const PENIS_TIP_BONE := "DEF-Bone.002"
const PENIS_BASE_BONE := "DEF-Bone"
const DISCOVERY_SECONDS := 3.0

## 0.2 (frente 2, 2026-12-16): bandas/seios POR LADO (pegar por lado
## e requisito) — buttock_l/r e breast_l/r sao os controles do
## jogador (controles_02.gd via pose_stage); titjob/opening nao
## tinham bolinha nenhuma. "hips"/"chest" seguem definidos em KINDS
## (base mantem chest; hips sai das poses de ato em favor das bandas).
const LOCATIONS_BY_POSE := {
	"base": ["buttock_l", "buttock_r", "chest"],
	"ride": ["buttock_l", "buttock_r", "piece"],
	"blow": ["mouth", "piece"],
	"blow_grossa": ["mouth", "piece"],
	"amazon": ["buttock_l", "buttock_r", "piece"],
	"ass": ["buttock_l", "buttock_r", "piece"],
	"boner": ["buttock_l", "buttock_r", "piece"],
	"cum": ["buttock_l", "buttock_r", "piece"],
	"titjob": ["breast_l", "breast_r", "piece"],
	"opening": ["buttock_l", "buttock_r"],
}

## Por tipo de local: âncora da bolinha (ossos na Hibana, salvo "piece"),
## deslocamento da bolinha acima do local, âncora e modo da linha.
## Modos da linha: "lateral" (através do quadril), "up" (para cima, a
## partir do peito), "facing" (para frente/trás da boca, na direção da
## câmera), "piece_axis" (ao longo da haste).
const KINDS := {
	"hips": {
		"ball": {"bones": ["DEF-spine"], "offset": Vector3(0.0, 0.10, 0.0), "fwd": 0.15},
		"line": {"bones": ["DEF-spine"], "mode": "lateral", "half": 0.08},
	},
	"chest": {
		"ball": {"bones": ["DEF-breast.L", "DEF-breast.R"], "fallback": "DEF-spine.003", "offset": Vector3(0.0, 0.08, 0.0), "fwd": 0.15},
		"line": {"bones": ["DEF-breast.L", "DEF-breast.R"], "fallback": "DEF-spine.003", "mode": "up", "len": 0.12},
	},
	"mouth": {
		# D2: a bolinha era ancorada na cabeça + 0,20 m acima, sem `fwd`
		# — no `blow` ela caía dentro da massa do cabelo (só 72 px
		# azuis). A âncora na mandíbula (DEF-jaw) foi tentada e piorou
		# (0 px — a bola ficava dentro do ombro/cabelo, com a cabeça
		# curvada). A solução é manter a âncora na cabeça e empurrar
		# para a câmera (`fwd` 0,20): a bola sai da massa do cabelo,
		# acima e na frente da cabeça, visível.
		"ball": {"bones": ["DEF-spine.006"], "offset": Vector3(0.0, 0.20, 0.0), "fwd": 0.20},
		"line": {"bones": ["DEF-jaw"], "fallback": "DEF-spine.006", "mode": "facing", "half": 0.045},
	},
	"buttock_l": {
		"ball": {"bones": ["DEF-ass.L"], "offset": Vector3(0.0, 0.06, 0.0), "fwd": 0.15},
		"line": {"bones": ["DEF-ass.L"], "mode": "lateral", "half": 0.08},
	},
	"buttock_r": {
		"ball": {"bones": ["DEF-ass.R"], "offset": Vector3(0.0, 0.06, 0.0), "fwd": 0.15},
		"line": {"bones": ["DEF-ass.R"], "mode": "lateral", "half": 0.08},
	},
	"breast_l": {
		"ball": {"bones": ["DEF-breast.L"], "offset": Vector3(0.0, 0.08, 0.0), "fwd": 0.15},
		"line": {"bones": ["DEF-breast.L"], "mode": "lateral", "half": 0.08},
	},
	"breast_r": {
		"ball": {"bones": ["DEF-breast.R"], "offset": Vector3(0.0, 0.08, 0.0), "fwd": 0.15},
		"line": {"bones": ["DEF-breast.R"], "mode": "lateral", "half": 0.08},
	},
	"piece": {
		# A ponta da peça fica dentro da boca/corpo (engajada) — sem
		# `fwd` a bolinha ficava dentro da cabeça (0 px no blow). O
		# `fwd` empurra para a câmera, para fora da boca, visível. O
		# cabelo comprido cobre a boca por frente no `blow`, por isso
		# o `fwd` é maior que o do quadril/peito (0,30) e a bola fica
		# um pouco acima da ponta.
		# offset 0,18 (frente 2): com 0,08 a bolinha da ride caia fora
		# da tela (y=850/800 na vista do jogo) e a peca nao era agarrável.
		"ball": {"bones": [PENIS_TIP_BONE], "offset": Vector3(0.0, 0.18, 0.0), "fwd": 0.30, "penis": true},
		"line": {"bones": [PENIS_TIP_BONE], "mode": "piece_axis", "half": 0.06, "penis": true},
	},
}

var _skeleton: Skeleton3D = null
var _camera: Camera3D = null
var _pose_id: String = ""
var _layer_visible := true
var _selected := ""
var _time := 0.0
var _penis_skeleton: Skeleton3D = null
var _penis_search_done := false
var _balls: Dictionary = {}
var _line2d: Line2D = null
var _line2d_outline: Line2D = null
var _ball_material: StandardMaterial3D = null


func setup(skeleton: Skeleton3D, camera: Camera3D, pose_id: String) -> void:
	_skeleton = skeleton
	_camera = camera
	_pose_id = pose_id
	_make_materials()
	_make_line()
	_build_balls()


func layer_visible() -> bool:
	return _layer_visible


func set_layer_visible(value: bool) -> void:
	_layer_visible = value


func selected_id() -> String:
	return _selected


## Locais que a pose oferece (a tabela), com ou sem bolinha criada.
func offered_ids() -> Array:
	return (LOCATIONS_BY_POSE.get(_pose_id, []) as Array).duplicate()


func has_ball(location_id: String) -> bool:
	return _balls.has(location_id)


func is_ball_visible(location_id: String) -> bool:
	var ball: MeshInstance3D = _balls.get(location_id, null)
	if ball == null:
		return false
	return ball.visible


func is_line_visible() -> bool:
	return _line2d != null and _line2d.visible


## Posição na tela da bolinha do local (para a sonda e para o clique).
## Vector2.INF quando não há bolinha.
func ball_screen_position(location_id: String) -> Vector2:
	var ball: MeshInstance3D = _balls.get(location_id, null)
	if ball == null or _camera == null:
		return Vector2.INF
	return _camera.unproject_position(ball.global_position)


## Extremos da linha em espaço de mundo ([a, b]) ou vazio.
func line_endpoints() -> Array:
	if _selected.is_empty():
		return []
	return _line_ends(_selected)


## Extremos da linha em pixels de tela ([a, b]) ou vazio.
func line_screen_points() -> Array:
	if _line2d == null or not _line2d.visible or _line2d.points.size() != 2:
		return []
	return [_line2d.points[0], _line2d.points[1]]


## Clique na viewport: devolve true quando atingiu uma bolinha (seleciona
## o local — a bolinha some e a linha aparece) e false quando foi fora
## (dispensa a seleção — a linha some e as bolinhas voltam).
func handle_click(screen_pos: Vector2) -> bool:
	if not _layer_visible or _camera == null:
		return false
	# Pega a bolinha MAIS PRÓXIMA dentro do raio, não a primeira da
	# tabela: na `amazon` e na `cum` a peça está engajada e a bolinha
	# dela fica a < 40 px da do quadril — o primeiro da tabela
	# (quadril) ganhava o clique mesmo quando o usuário clicou na
	# bolinha da peça.
	var best_id := ""
	var best_dist := BALL_HIT_RADIUS_PX
	for location_id in _balls.keys():
		if String(location_id) == _selected:
			continue
		var ball: MeshInstance3D = _balls[String(location_id)]
		if not ball.visible:
			continue
		var projected: Vector2 = _camera.unproject_position(ball.global_position)
		var d := projected.distance_to(screen_pos)
		if d <= best_dist:
			best_dist = d
			best_id = String(location_id)
	if best_id != "":
		_selected = best_id
		return true
	if _selected != "":
		_selected = ""
	return false


func _process(delta: float) -> void:
	_time += delta
	_maybe_discover_penis()
	_update_balls()
	_update_line()


func _make_materials() -> void:
	_ball_material = StandardMaterial3D.new()
	_ball_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_ball_material.albedo_color = BALL_BLUE
	# Sem emissão: a cor pura (0.1, 0.3, 1.0) já é um azul saturado e
	# distinto da listra ciano-clara do vestido; a emissão empurrava o
	# verde para 1.0 e virava ciano.
	_ball_material.emission_enabled = false


## A linha é HUD (espaço de tela, como na V1 — docs/AFFORDANCES.md
## §4.1): desenhada por cima da cena, nunca escondida pelo corpo. Uma
## linha 3D ficava enterrada no tronco e só as pontas apareciam. Sem X
## nela: clicar fora dispensa.
func _make_line() -> void:
	var parent_node: Node = get_parent()
	if parent_node == null:
		return
	var canvas_layer := parent_node.get_node_or_null("CanvasLayer") as CanvasLayer
	if canvas_layer == null:
		return
	# Contorno escuro atrás da linha branca (D3): a linha é branca como
	# na V1, mas sobre o vestido branco ela some — o contorno escuro
	# (um halo de ~2 px de cada lado) faz a linha ler sobre qualquer
	# fundo, claro ou escuro. A linha continua branca; só ganha contraste.
	_line2d_outline = Line2D.new()
	_line2d_outline.name = "AffordanceLineOutline"
	_line2d_outline.width = LINE_OUTLINE_WIDTH
	_line2d_outline.default_color = LINE_OUTLINE
	_line2d_outline.begin_cap_mode = Line2D.LINE_CAP_ROUND
	_line2d_outline.end_cap_mode = Line2D.LINE_CAP_ROUND
	_line2d_outline.joint_mode = Line2D.LINE_JOINT_ROUND
	_line2d_outline.visible = false
	canvas_layer.add_child(_line2d_outline)
	_line2d = Line2D.new()
	_line2d.name = "AffordanceLine"
	_line2d.width = 3.0
	_line2d.default_color = LINE_WHITE
	_line2d.begin_cap_mode = Line2D.LINE_CAP_ROUND
	_line2d.end_cap_mode = Line2D.LINE_CAP_ROUND
	_line2d.joint_mode = Line2D.LINE_JOINT_ROUND
	_line2d.visible = false
	canvas_layer.add_child(_line2d)
	# Atrás dos botões (nunca cobre um botão nem o painel); o contorno
	# fica atrás da linha branca.
	canvas_layer.move_child(_line2d_outline, 0)
	canvas_layer.move_child(_line2d, 1)


func _build_balls() -> void:
	for location_id in offered_ids():
		var kind: Dictionary = KINDS.get(String(location_id), {})
		if kind.is_empty():
			continue
		var ball_spec: Dictionary = kind.get("ball", {})
		var anchor: Vector3 = _anchor_point(ball_spec, _skeleton_for(ball_spec))
		if anchor == Vector3.INF:
			continue
		var mesh := SphereMesh.new()
		mesh.radius = BALL_RADIUS
		mesh.height = BALL_RADIUS * 2.0
		mesh.radial_segments = 16
		mesh.rings = 8
		var ball := MeshInstance3D.new()
		ball.name = "AffordanceBall_" + String(location_id)
		ball.mesh = mesh
		ball.material_override = _ball_material
		ball.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(ball)
		ball.global_position = _ball_position(ball_spec, anchor)
		_balls[String(location_id)] = ball


## A peça ainda não está no palco em HEAD — procura o esqueleto dela
## por conta própria nos primeiros segundos (o carregamento da peça é
## do trabalho do masculino). Quando aparece, cria a bolinha da peça.
func _maybe_discover_penis() -> void:
	if _penis_search_done or _penis_skeleton != null:
		return
	if _time > DISCOVERY_SECONDS:
		_penis_search_done = true
		return
	if not offered_ids().has("piece"):
		_penis_search_done = true
		return
	var found := _find_penis_skeleton()
	if found != null:
		_penis_skeleton = found
		_penis_search_done = true
		_build_ball_for("piece")


func _build_ball_for(location_id: String) -> void:
	if _balls.has(location_id):
		return
	var kind: Dictionary = KINDS.get(location_id, {})
	if kind.is_empty():
		return
	var ball_spec: Dictionary = kind.get("ball", {})
	var anchor: Vector3 = _anchor_point(ball_spec, _skeleton_for(ball_spec))
	if anchor == Vector3.INF:
		return
	var mesh := SphereMesh.new()
	mesh.radius = BALL_RADIUS
	mesh.height = BALL_RADIUS * 2.0
	mesh.radial_segments = 16
	mesh.rings = 8
	var ball := MeshInstance3D.new()
	ball.name = "AffordanceBall_" + location_id
	ball.mesh = mesh
	ball.material_override = _ball_material
	ball.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(ball)
	ball.global_position = _ball_position(ball_spec, anchor)
	_balls[location_id] = ball


func _find_penis_skeleton() -> Skeleton3D:
	var root_node: Node = get_parent()
	if root_node == null:
		return null
	for node in root_node.find_children("*", "Skeleton3D", true, false):
		var skel := node as Skeleton3D
		if skel != null and skel.find_bone(PENIS_TIP_BONE) >= 0:
			return skel
	return null


func _skeleton_for(spec: Dictionary) -> Skeleton3D:
	if bool(spec.get("penis", false)):
		return _penis_skeleton
	return _skeleton


func _offset_of(spec: Dictionary) -> Vector3:
	return spec.get("offset", Vector3.ZERO) as Vector3


## Posição da bolinha: o deslocamento fixo ("offset") mais um empurrão
## para o lado da câmera ("fwd"). O osso-âncora fica dentro do corpo;
## só "para cima" não basta — na vista frontal o quadril/peito ficam
## dentro do tronco e a bolinha some dentro da malha. O "fwd" tira a
## bolinha da profundidade do corpo, para o lado da câmera, onde ela é
## visível. A boca também usa "fwd" (D2): acima da cabeça, sem ele, ela
## caía dentro do cabelo.
func _ball_position(spec: Dictionary, anchor: Vector3) -> Vector3:
	var pos := anchor + _offset_of(spec)
	var fwd: float = float(spec.get("fwd", 0.0))
	if fwd > 0.0 and _camera != null:
		var to_camera: Vector3 = _camera.global_position - anchor
		if to_camera.length_squared() > 0.000001:
			pos += to_camera.normalized() * fwd
	return pos


## Posição global da âncora (média dos ossos listados que existirem;
## o fallback quando nenhum existir). Vector3.INF quando não há âncora.
## O `global_transform` do esqueleto importa: o da Hibana é identidade,
## mas o da peça tem escala 0,4158 + deslocamento (o rest do GLB) — sem
## ele a bolinha da peça caía a ~0,9 m de distância (medido no blow).
func _anchor_point(spec: Dictionary, skeleton: Skeleton3D) -> Vector3:
	if skeleton == null:
		return Vector3.INF
	var names: Array = spec.get("bones", [])
	var sum := Vector3.ZERO
	var count := 0
	for bone_name in names:
		var idx := skeleton.find_bone(String(bone_name))
		if idx < 0:
			continue
		sum += skeleton.global_transform * skeleton.get_bone_global_pose(idx).origin
		count += 1
	if count > 0:
		return sum / float(count)
	var fallback := String(spec.get("fallback", ""))
	if fallback.is_empty():
		return Vector3.INF
	var fallback_idx := skeleton.find_bone(fallback)
	if fallback_idx < 0:
		return Vector3.INF
	return skeleton.global_transform * skeleton.get_bone_global_pose(fallback_idx).origin


func _bone_basis(skeleton: Skeleton3D, bone_name: String) -> Basis:
	if skeleton == null:
		return Basis.IDENTITY
	var idx := skeleton.find_bone(bone_name)
	if idx < 0:
		return Basis.IDENTITY
	return skeleton.global_transform.basis * skeleton.get_bone_global_pose(idx).basis


func _update_balls() -> void:
	if _camera == null:
		return
	var pulse := 1.0 + PULSE_AMOUNT * sin(_time * PULSE_SPEED)
	for location_id in _balls.keys():
		var ball: MeshInstance3D = _balls[String(location_id)]
		var kind: Dictionary = KINDS.get(String(location_id), {})
		var ball_spec: Dictionary = kind.get("ball", {})
		var anchor: Vector3 = _anchor_point(ball_spec, _skeleton_for(ball_spec))
		if anchor == Vector3.INF:
			ball.visible = false
			continue
		ball.global_position = _ball_position(ball_spec, anchor)
		ball.scale = Vector3.ONE * pulse
		var on_screen := not _camera.is_position_behind(ball.global_position)
		ball.visible = _layer_visible and String(location_id) != _selected and on_screen


func _update_line() -> void:
	if _line2d == null:
		return
	if not _layer_visible or _selected.is_empty():
		_set_line_visible(false)
		return
	var ends: Array = _line_ends(_selected)
	if ends.size() != 2:
		_set_line_visible(false)
		return
	var a: Vector3 = ends[0]
	var b: Vector3 = ends[1]
	if _camera.is_position_behind(a) or _camera.is_position_behind(b):
		_set_line_visible(false)
		return
	var pa := _camera.unproject_position(a)
	var pb := _camera.unproject_position(b)
	if pa.distance_to(pb) < 4.0:
		# Eixo colapsado na tela (a direção aponta para a câmera): linha
		# vertical de 40 px, como na V1 (_drag_piece) — para cima é para
		# a frente (o extremo "b" é o avanço).
		var mid := (pa + pb) * 0.5
		pa = mid + Vector2(0.0, 20.0)
		pb = mid + Vector2(0.0, -20.0)
	_line2d.points = PackedVector2Array([pa, pb])
	if _line2d_outline != null:
		_line2d_outline.points = PackedVector2Array([pa, pb])
	_set_line_visible(true)


func _set_line_visible(value: bool) -> void:
	_line2d.visible = value
	if _line2d_outline != null:
		_line2d_outline.visible = value


func _line_ends(location_id: String) -> Array:
	var kind: Dictionary = KINDS.get(location_id, {})
	if kind.is_empty():
		return []
	var line_spec: Dictionary = kind.get("line", {})
	var skeleton := _skeleton_for(line_spec)
	var anchor: Vector3 = _anchor_point(line_spec, skeleton)
	if anchor == Vector3.INF or _camera == null:
		return []
	match String(line_spec.get("mode", "")):
		"lateral":
			var lateral: Vector3 = _bone_basis(skeleton, "DEF-spine").x.normalized()
			var half: float = float(line_spec.get("half", 0.08))
			return [anchor - lateral * half, anchor + lateral * half]
		"up":
			var up_dir: Vector3 = _bone_basis(skeleton, "DEF-spine.003").y.normalized()
			return [anchor, anchor + up_dir * float(line_spec.get("len", 0.12))]
		"facing":
			var facing: Vector3 = _camera.global_position - anchor
			if facing.length_squared() < 0.000001:
				facing = Vector3.FORWARD
			facing = facing.normalized()
			var half_f: float = float(line_spec.get("half", 0.045))
			return [anchor - facing * half_f, anchor + facing * half_f]
		"piece_axis":
			if skeleton == null:
				return []
			var tip_idx := skeleton.find_bone(PENIS_TIP_BONE)
			var base_idx := skeleton.find_bone(PENIS_BASE_BONE)
			if tip_idx < 0 or base_idx < 0:
				return []
			var tip: Vector3 = skeleton.global_transform * skeleton.get_bone_global_pose(tip_idx).origin
			var base_pos: Vector3 = skeleton.global_transform * skeleton.get_bone_global_pose(base_idx).origin
			var axis := tip - base_pos
			if axis.length_squared() < 0.000001:
				return []
			axis = axis.normalized()
			var half_p: float = float(line_spec.get("half", 0.06))
			return [tip - axis * half_p, tip + axis * half_p]
	return []
