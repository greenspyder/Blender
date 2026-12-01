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
const MARGIN := 0.85             # fração do range admitida (evita extremos)
const STRENGTH := 0.85           # quanto a memória pesa sobre a referência

var limits:Dictionary = {}       # role -> [Vector3 lower, Vector3 upper]
var memory_angles:Dictionary = {}
var memory_travel := Vector3.ZERO
var has_memory := false
var confidence := 0.0
var stable_time := 0.0
var settle_time := 0.0
var effort_high := false
var suspended := false
var effective_supports:Array[String] = []
var contacts_only:Array[String] = []
var last_status := "sem memória"

func reset()->void:
	has_memory = false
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

func observe(dt:float, com_speed:float, rms:float, held:bool, state:int, active_support:Array, captured_angles:Dictionary, captured_travel:Vector3)->void:
	classify_supports(active_support)
	suspended = false
	if held:
		settle_time = SETTLE_AFTER_RELEASE
		stable_time = 0.0
		confidence = maxf(0.0, confidence - dt * 0.6)
		last_status = "segurado"
		return
	if settle_time > 0.0:
		settle_time = maxf(0.0, settle_time - dt)
		last_status = "acomodando"
		return
	if effective_supports.is_empty():
		suspended = true
	var stable:bool = com_speed < MAX_COM_SPEED and rms < MAX_RMS
	var viable:bool = within_limits(captured_angles, captured_travel)
	var low_effort:bool = (not effort_high) and state in [0, 1, 2]
	if not (stable and viable and low_effort):
		stable_time = 0.0
		confidence = maxf(0.0, confidence - dt * 1.2)
		last_status = "instável" if not stable else ("inviável" if not viable else "esforço alto")
		return
	stable_time += dt
	if stable_time < MIN_STABLE:
		last_status = "consolidando"
		return
	if not has_memory:
		memory_angles = captured_angles.duplicate(true)
		memory_travel = captured_travel
		has_memory = true
	else:
		for role in ROLES:
			if memory_angles.has(role):
				memory_angles[role] = Vector3(memory_angles[role]).lerp(captured_angles[role], COMMIT_ALPHA)
		memory_travel = memory_travel.lerp(captured_travel, COMMIT_ALPHA)
	confidence = minf(1.0, confidence + dt * 0.8)
	last_status = "memorizado"

func within_limits(angles:Dictionary, travel:Vector3)->bool:
	if not is_finite_vector(travel):return false
	if (travel - travel.clamp(TRAVEL_MIN, TRAVEL_MAX)).length_squared() > 1e-10:return false
	for role in ROLES:
		if not angles.has(role) or not limits.has(role):continue
		var lo:Vector3 = limits[role][0]
		var hi:Vector3 = limits[role][1]
		var v:Vector3 = angles[role]
		if not is_finite_vector(v):return false
		for a in 3:
			var mid:float = (lo[a] + hi[a]) * 0.5
			var half:float = (hi[a] - lo[a]) * 0.5
			if absf(v[a] - mid) > half * MARGIN:return false
	return true

static func is_finite_vector(v:Vector3)->bool:
	return v.is_finite()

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
