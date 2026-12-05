extends RefCounted
## POSTURAL MEMORY — 1.3.5.1.2 · Adaptive Postural Intelligence.
## Mantém uma "postura memorizada" formada apenas por configurações estáveis,
## biomecanicamente viáveis, dentro dos limites articulares e com esforço baixo.
## A referência procedural é enviesada em direção a essa memória em vez de
## retornar obrigatoriamente à postura anterior. Cabeça, pescoço e olhar ficam
## de fora para preservar sua independência funcional.

const ROLES := [
	"pelvis","lumbar","chest","head",
	"upper_l","upper_r","fore_l","fore_r","palm_l","palm_r",
	"thigh_l","thigh_r","shin_l","shin_r","foot_l","foot_r",
]

const TRAVEL_MIN := Vector3(-1.5,-0.94,-1.5)
const TRAVEL_MAX := Vector3(1.5,0.45,1.5)

const MAX_COM_SPEED := 0.55      # m/s, componente horizontal do COM
const MAX_RMS := 0.075           # m, erro RMS do corpo
const MIN_STABLE := 0.40         # s contínuos estáveis antes de memorizar
const SETTLE_AFTER_RELEASE := 0.35  # s de acomodação após soltar
const COMMIT_ALPHA := 0.08       # suavização EMA ao gravar
const MARGIN := 1.0
const REGIONAL_RELEASE_STRENGTH := .22
const STRENGTH := 0.85           # quanto a memória pesa sobre a referência

var limits:Dictionary = {}       # role -> [Vector3 lower, Vector3 upper]
var memory_angles:Dictionary = {}
var memory_travel := Vector3.ZERO
var foot_anchors:Dictionary = {}  # "l"/"r" -> Vector3 local da sola
var has_memory := false
var armed := false
var confidence := 0.0
var stable_time := 0.0
var settle_time := 0.0
var effort_high := false
var suspended := false
var effective_supports:Array[String] = []
var contacts_only:Array[String] = []
var last_status := "sem memória"
var floor_grips: Dictionary = {}
var floor_legs: Dictionary = {}

func reset()->void:
	clear_floor_legs()
	has_memory = false
	armed = false
	memory_angles.clear()
	memory_travel = Vector3.ZERO
	confidence = 0.0
	stable_time = 0.0
	settle_time = 0.0
	effort_high = false
	suspended = false
	effective_supports.clear()
	contacts_only.clear()
	last_status = "sem memória"

## Apenas pés (solos), mãos e a pelve (assento) sustentam peso. Joelho, coxa,
## coluna, tórax e cabeça são contato, não apoio efetivo.
func classify_supports(active_support:Array)->void:
	effective_supports.clear()
	contacts_only.clear()
	for role in active_support:
		if role.begins_with("foot_") or role.begins_with("palm_") or role == "pelvis":
			effective_supports.append(role)
		else:
			contacts_only.append(role)

func observe(dt:float, com_speed:float, rms:float, held:bool, state:int, active_support:Array, captured_angles:Dictionary, captured_travel:Vector3, settled_on_seat:bool=false)->void:
	classify_supports(active_support)
	suspended = false
	if held:
		armed = true
		settle_time = SETTLE_AFTER_RELEASE
		stable_time = 0.0
		confidence = maxf(0.0, confidence - dt * 0.6)
		last_status = "segurado"
		return
	if armed:
		if settle_time > 0.0:
			settle_time = maxf(0.0, settle_time - dt)
			last_status = "acomodando"
			return
		if effective_supports.is_empty():
			suspended = true
		# Uma postura quieta sobre o assento pode divergir da referência livre.
		var stable:bool = com_speed < MAX_COM_SPEED and (rms < MAX_RMS or settled_on_seat)
		var viable:bool = within_limits(captured_angles, captured_travel)
		var low_effort:bool = (not effort_high) and state in [0, 1, 2]
		if not (stable and viable and low_effort):
			stable_time = 0.0
			last_status = "instável" if not stable else ("inviável" if not viable else "esforço alto")
			return
		stable_time += dt
		if stable_time < MIN_STABLE:
			last_status = "consolidando"
			return
		# Captura única após a liberação: o alvo é congelado, não persegue o corpo.
		memory_angles = captured_angles.duplicate(true)
		memory_travel = captured_travel
		has_memory = true
		armed = false
		stable_time = 0.0
		confidence = minf(1.0, confidence + 0.8)
		last_status = "memorizado"
		return
	# Fora de manipulação e sem nova captura: sustenta o alvo memorizado. O RMS é
	# a medida barata de proximidade; perturbações distantes reduzem a confiança.
	if has_memory:
		if effective_supports.is_empty():
			suspended = true
		if rms < MAX_RMS * 0.6:
			confidence = minf(1.0, confidence + dt * 0.5)
			last_status = "sustentado"
		else:
			confidence = maxf(0.0, confidence - dt * 0.8)
			last_status = "longe do alvo"
	else:
		last_status = "sem memória"

func within_limits(angles:Dictionary, travel:Vector3)->bool:
	# Os limites articulares já são impostos pelo clamp de captura e pelas juntas
	# físicas. Aqui, a viabilidade rejeita apenas estados não-finitos e travel
	# fora do alcance anatômico da raiz — não restringe dobras no fim do range.
	if not is_finite_vector(travel):return false
	if (travel - travel.clamp(TRAVEL_MIN, TRAVEL_MAX)).length_squared() > 1e-10:return false
	for role in ROLES:
		if angles.has(role) and not is_finite_vector(angles[role]):return false
	return true

static func is_finite_vector(v:Vector3)->bool:
	return v.is_finite()

## Grava as âncoras das solas apenas quando o pé está efetivamente apoiado e o
## corpo não está sendo manipulado. Isso permite sustentar uma perna flexionada
## com o pé plantado que o IK, a partir da âncora, reconstrói em vez de esticar.
func observe_feet(held:bool, planted:Dictionary, anchors:Dictionary)->void:
	if held:return
	for side in ["l", "r"]:
		if not planted.get(side, false):continue
		var a:Vector3 = anchors.get(side, Vector3.ZERO)
		if foot_anchors.has(side):
			foot_anchors[side] = Vector3(foot_anchors[side]).lerp(a, COMMIT_ALPHA)
		else:
			foot_anchors[side] = a

func has_foot(side:String)->bool:
	return foot_anchors.has(side)

func foot_anchor(side:String)->Vector3:
	return foot_anchors.get(side, Vector3.ZERO)

## Aplica a memória à referência procedural (travel + coluna). Cabeça/pescoço
## permanecem guiados pela referência de olhar, mantendo sua independência.
func blend(preview:Dictionary, strength:float = STRENGTH)->Dictionary:
	if not has_memory:return preview
	var s:float = clampf(strength * confidence, 0.0, 1.0)
	var out:Dictionary = preview.duplicate(true)
	if out.has("travel") and out["travel"] is Vector3:
		out["travel"] = (out["travel"] as Vector3).lerp(memory_travel, s)
	for key in ["lumbar", "chest"]:
		if out.has(key) and memory_angles.has(key):
			out[key] = Vector3(out[key]).lerp(memory_angles[key], s)
	return out

func clear_floor_legs() -> void:
	floor_grips.clear()
	floor_legs.clear()

## A memória horizontal confirma apoio na própria perna. O apoio do tronco
## permite a acomodação, mas não torna sustentável uma perna no ar.
func floor_leg_reference(dt: float, core, reference) -> void:
	var captured: Dictionary = {}
	# C4/R2: a memória é do apoio de joelho deitado — só semeia com o
	# tronco deitado. No ajoelhado ereto (oral) a pelve de referência
	# fica acima da física e os ângulos capturados empurram a sola de
	# referência para baixo do chão (−0,24 m).
	var trunk_up: float = (core.bodies["chest"].global_position - core.bodies["pelvis"].global_position).normalized().dot(Vector3.UP)
	var lying: bool = absf(trunk_up) < .5
	for side in ["l", "r"]:
		var roles := ["thigh_" + side, "shin_" + side, "foot_" + side]
		var held := false
		for role in roles:
			held = held or core.held_roles.has(role)
		if held:
			floor_grips[side] = true
			floor_legs.erase(side)
			last_status = "perna em manipulação"
			continue

		var foot = core.bodies[roles[2]]
		var shin = core.bodies[roles[1]]
		var desired_height: float = reference.solver.sk.to_global(reference.solver.pose(roles[2]).origin).y
		var elevated: bool = foot.global_position.y - desired_height > core.leg * .15
		var distal_support: bool = foot.grounded or (shin.grounded and not elevated)
		var body_supported: bool = not core.active_support.is_empty()
		# Uma abertura próxima do plano da postura pode ser intencional mesmo
		# com contato intermitente da perna. A elevação exige apoio distal.
		var supported: bool = distal_support or (body_supported and not elevated)
		var speed_scale: float = sqrt(core.gravity * core.leg)
		var quiet: bool = foot.linear_velocity.length() < speed_scale * .14 and shin.angular_velocity.length() < 2.
		var effort: Vector3 = core.applied_torque.get(roles[1], Vector3.ZERO)
		var within_budget: bool = not elevated or effort.length() < core.settings.max_torque[core.groups[roles[1]]] * .90

		if not floor_grips.has(side) and not floor_legs.has(side):
			# C4/R2: sem manipulação a memória nunca nascia — o grip só
			# existe ao arrastar — e a perna assentada não era sustentada.
			# Semeia a memória na perna quieta e com apoio distal real
			# (pé ou canela no chão), com os ângulos físicos atuais; a
			# lógica abaixo a mantém ou solta. Só "corpo apoiado" não
			# basta: a perna dobrada sem apoio distal seria congelada
			# dobrada.
			if distal_support and quiet and within_budget and not elevated and lying:
				if captured.is_empty():
					captured = reference.capture(core.physical_pose, false).angles
				# Semeia no primeiro apoio distal (ainda na transição,
				# joelho ~73°): é o que mantém os pés no chão. Limite
				# conhecido: a captura lê o esqueleto (que segue a
				# referência), então a referência de joelho fica em
				# ~73–84° em vez dos 108° do alvo — o físico assenta a
				# ~102–107° mesmo assim, porque a geometria (pés
				# plantados + coxas verticais) não deixa a perna
				# esticar. Recapturar não resolve (a captura veria os
				# mesmos 74°); corrigir a referência exigiria ler o
				# ângulo articular dos corpos rígidos, fora da R2.
				var angles: Dictionary = {}
				for role in roles:
					var value: Vector3 = captured[role]
					if value.is_finite():
						angles[role] = value
				if angles.size() == roles.size():
					floor_legs[side] = {"angles": angles, "weight": .65, "age": 0., "stable": 0., "unsupported": 0., "lowering": false}
					last_status = "perna assentada memorizada"
			if not floor_legs.has(side):
				continue

		if floor_grips.erase(side):
			if captured.is_empty():
				captured = reference.capture(core.physical_pose, false).angles
			var angles: Dictionary = {}
			for role in roles:
				var value: Vector3 = captured[role]
				if value.is_finite():
					angles[role] = value
			if angles.size() == roles.size():
				floor_legs[side] = {"angles": angles, "weight": .65, "age": 0., "stable": 0., "unsupported": 0., "lowering": elevated and not distal_support}
		if not floor_legs.has(side):
			continue

		var memory: Dictionary = floor_legs[side]
		memory.age += dt
		if memory.lowering:
			# O Active Body reduz a autoridade nesta cadeia enquanto a gravidade
			# assenta o membro. A captura seguinte usa apenas apoio da própria perna.
			memory.weight = move_toward(memory.weight, 0., dt * 3.)
			for role in roles:core.accommodating_legs[role] = REGIONAL_RELEASE_STRENGTH
			if memory.weight > 0.:reference.apply_roles(memory, roles, memory.weight)
			memory.stable = memory.stable + dt if distal_support and quiet and within_budget else 0.
			if memory.stable > .14:
				if captured.is_empty():
					captured = reference.capture(core.physical_pose, false).angles
				for role in roles:memory.angles[role] = captured[role]
				memory.lowering = false
				memory.age = 0.
			elif memory.age > 2.4:
				floor_legs.erase(side)
			last_status = "perna cedendo ao peso"
			continue
		memory.unsupported = 0. if supported and within_budget else memory.unsupported + dt
		memory.stable = minf(.16, memory.stable + dt) if supported and quiet and within_budget else 0.
		var confirmed: bool = memory.stable >= .08 or memory.weight >= .99
		var target := 1. if supported and confirmed else .65
		if memory.unsupported > .10 or (not confirmed and memory.age > .35):
			target = 0.
		var strength := move_toward(memory.weight, target, dt * (3. if target == 0. else 5.))
		memory.weight = strength
		if strength <= 0.:
			floor_legs.erase(side)
			last_status = "perna acomodada à referência atual"
			continue
		reference.apply_roles(memory, roles, strength)
		last_status = "abertura preservada" if target == 1. else "perna em acomodação"
