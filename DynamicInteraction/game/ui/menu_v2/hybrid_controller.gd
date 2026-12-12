extends Node3D
## Hibrido (ciclo 6, incremento 1) -- controlador minimo, SEM fiacao no
## palco: nada aqui e instanciado por pose_stage/menu_v2, entao o visual
## do usuario nao muda neste incremento. Quem usa e a sonda
## tests/probe_hybrid.gd (e, nos incrementos seguintes, o palco).
##
## Direcao (dono, 2026-12-09): render Blender como alvo, Active Body
## perseguindo, toque como entrada, peca como objeto controlado. Neste
## incremento so a primeira parte, so na pose `base`: o alvo e o
## esqueleto de referencia na pose de repouso importada (o bake do GLB
## E a pose base), e o Active Body persegue esse alvo com os pes
## plantados. Toque/peca sao os incrementos 2+.
##
## Correcoes pe/junta/postura que este controlador carrega (medidas na
## Hibana, nao copiadas de outra personagem):
## - Perna medida por get_bone_global_rest (0,9362 m). Medir pela pose
##   dava 0,1978 m -- era o bug real: caixa do pe, massas e apoios
##   saiam todos na escala errada.
## - Caixa do pe: sai de make_segment com a perna certa +
##   sole_half_width/length do hibana.tres -> (0,0693; 0,1187; 0,1891)
##   m, base no chao, centro sob o tornozelo. Para isso o
##   sole_offsets da Hibana foi re-medido nela (o anterior era copia
##   da Burnice e punha a sola a 0,072 m do chao, caixa de 0,047 m de
##   altura). Nao se toca nos colisores de make_segment (regra da casa).
## - Limites de junta da Hibana no hibana.tres: quadril (45,90,145),
##   joelho (4,160), tornozelo (55,65,50), medidos no frame da junta.
## - Postura: stance com os DOIS pes plantados. stance={} tratava todo
##   pe como balancando (~37 N para cima no ramo swing de drive()).
## O tronco (feed-forward ereto + TRUNK_SPRING_FACTORS) vive no
## ActiveBody atras de profile.gravity_comp_erect (so a Hibana liga).

const Core := preload("res://rig/active/active_body.gd")

var core: Node3D
var profile: Resource
var skin: Skeleton3D
var reference: Skeleton3D
var leg := 0.0
var ground_top_y := 0.0
## Forca de referencia (o `s` dos criterios): 1,0 = estado Active cheio.
var strength := 1.0
var _ready_ok := false


## Monta referencia (clone do esqueleto visual, pose de repouso = alvo),
## chao na altura das solas de repouso e o Active Body. Devolve false
## (sem montar nada pela metade) se faltar perfil/esqueleto/musculos.
func setup(skin_: Skeleton3D, profile_: Resource) -> bool:
	if skin_ == null or profile_ == null or profile_.muscle_settings == null:
		push_error("[Hybrid] setup sem esqueleto/perfil/musculos")
		return false
	skin = skin_
	profile = profile_
	# O objeto que o hibrido carrega e o do perfil (duplicado para nao
	# mutar o recurso compartilhado). A correcao de registro de
	# 2026-12-09: a versao anterior criava settings novos com defaults
	# (resource_path='') e nunca lia hibana_muscles.tres.
	var muscles: Resource = profile.muscle_settings.duplicate(true)
	print("[Hybrid] settings=%s gravity_comp_erect=%s" % [
		profile.muscle_settings.resource_path, str(profile.gravity_comp_erect)])
	reference = Skeleton3D.new()
	reference.name = "HybridReference"
	add_child(reference)
	reference.global_transform = skin.global_transform
	for id in skin.get_bone_count():
		reference.add_bone(skin.get_bone_name(id))
	for id in skin.get_bone_count():
		reference.set_bone_parent(id, skin.get_bone_parent(id))
		reference.set_bone_rest(id, skin.get_bone_rest(id))
	reference.reset_bone_poses()
	# Perna pelo repouso global (ver cabecalho): coxa+canela, media dos
	# dois lados, em metros do mundo.
	var ids: Dictionary = profile.resolve(skin)
	leg = 0.0
	for side in ["l", "r"]:
		var thigh: Vector3 = skin.to_global(skin.get_bone_global_rest(ids["thigh_" + side]).origin)
		var shin: Vector3 = skin.to_global(skin.get_bone_global_rest(ids["shin_" + side]).origin)
		var foot: Vector3 = skin.to_global(skin.get_bone_global_rest(ids["foot_" + side]).origin)
		leg += (thigh.distance_to(shin) + shin.distance_to(foot)) * 0.5
	# Chao: topo na sola de repouso mais baixa (base: ~0).
	ground_top_y = INF
	for side in ["l", "r"]:
		var foot_frame: Transform3D = skin.global_transform * skin.get_bone_global_rest(ids["foot_" + side])
		var sole: Vector3 = foot_frame * profile.sole_for(side)
		ground_top_y = minf(ground_top_y, sole.y)
	var ground := StaticBody3D.new()
	ground.name = "HybridGround"
	ground.collision_layer = profile.ground_mask
	ground.collision_mask = 0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(10.0, 0.1, 10.0)
	shape.shape = box
	ground.add_child(shape)
	add_child(ground)
	ground.global_position = Vector3(0.0, ground_top_y - 0.05, 0.0)
	core = Core.new()
	core.name = "HybridActiveBody"
	add_child(core)
	core.build(skin, reference, profile, muscles, leg)
	# Auto-colisao desligada no palco hibrido: as capsulas dos segmentos
	# se sobrepoem nas juntas por construcao (capsula da canela x caixa
	# do pe girava o pe 44 graus; antebraco x coxa idem). No alvo posado
	# quem mantem a forma e a mola+junta, nao o contato entre segmentos.
	# Chao/apoio continua (ground_mask); toque/peca (incrementos 2+)
	# entram por camadas proprias, nao pela camada de segmento.
	for role in core.bodies:
		core.bodies[role].collision_mask = profile.ground_mask
	core.select_state(1)
	reset_to_target()
	_ready_ok = true
	var foot_box: BoxShape3D = core.bodies["foot_l"].get_child(0).shape
	print("[Hybrid] leg=%.4f ground_top_y=%.4f foot_box=%s bodies=%d" % [
		leg, ground_top_y, str(foot_box.size), core.bodies.size()])
	return true


## Teleporta os corpos para o alvo e zera velocidades/ganhos: ponto de
## partida deterministico de cada fase da sonda (assentar, empurrar).
func reset_to_target() -> void:
	if core == null:
		return
	for role in core.bodies:
		var target: Transform3D = reference.global_transform \
			* reference.get_bone_global_pose(core.ids[role]) \
			* Transform3D(core.offsets[role])
		var body: RigidBody3D = core.bodies[role]
		body.global_transform = target
		body.linear_velocity = Vector3.ZERO
		body.angular_velocity = Vector3.ZERO
		body.sleeping = false
		core.gain[role] = core.settings.state_strength[core.state] * strength
		core.local_strength[role] = 1.0
	core.support_scale = 1.0


func _physics_process(delta: float) -> void:
	if not _ready_ok:
		return
	# Os dois pes plantados (postura da base). stance vazio = swing.
	core.drive(delta, {"l": true, "r": true}, 1.0, strength)
	core.present()


## Medida de tracking contra o alvo: erro angular por papel (16),
## pelvis_dy, apoio (pes no chao), erro dos pes, tilt do tronco.
func tracking() -> Dictionary:
	var per_role := {}
	var max_deg := 0.0
	var max_role := ""
	for role in core.bodies:
		var target: Transform3D = reference.global_transform \
			* reference.get_bone_global_pose(core.ids[role])
		var physical: Transform3D = core.physical_pose(role)
		var q: Quaternion = (target.basis.orthonormalized() \
			* physical.basis.orthonormalized().inverse()).get_rotation_quaternion()
		var deg := rad_to_deg(q.get_angle())
		per_role[role] = deg
		if deg > max_deg:
			max_deg = deg
			max_role = role
	var pelvis_target: Transform3D = reference.global_transform \
		* reference.get_bone_global_pose(core.ids["pelvis"])
	var chest_target: Transform3D = reference.global_transform \
		* reference.get_bone_global_pose(core.ids["chest"])
	var tilt := rad_to_deg(core.physical_pose("chest").basis.y.normalized().angle_to(
		chest_target.basis.y.normalized()))
	return {
		"max_deg": max_deg,
		"max_role": max_role,
		"per_role": per_role,
		"pelvis_dy": core.physical_pose("pelvis").origin.y - pelvis_target.origin.y,
		"support": float(core.active_support.size()),
		"foot_l_deg": per_role.get("foot_l", -1.0),
		"foot_r_deg": per_role.get("foot_r", -1.0),
		"trunk_tilt_deg": tilt,
	}
