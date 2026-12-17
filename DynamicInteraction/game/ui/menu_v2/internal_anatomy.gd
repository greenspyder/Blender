extends RefCounted
## Anatomia interna (frente 5, noite 2026-12-16): canais autorados no
## hibana.glb (canal vaginal em body.011, garganta em head.002; ver
## docs/phase-2-2/malha-limpa/interna/) como ALVO da peca + modelo de
## FRICCAO. Satisfacao = friccao em todo o comprimento inserido:
## aperto radial (raio da peca - raio do canal) integrado ao longo da
## profundidade, vezes coeficiente efetivo (lubrificacao reduz) e
## velocidade de vaivem. Peca no tamanho ORIGINAL autorado (Lucas
## 2026-12-16: nao diminuir a peca; adaptar o canal). Raios medidos
## da haste posada (diametro p50 60-110 mm por pose; valor medio de
## contato abaixo). Canais alargados/aprofundados p/ acomodar.

const PIECE_TIP_RADIUS := 0.052
const PIECE_SHAFT_RADIUS := 0.048

## entry/axis em espaco de repouso do modelo; bone = osso que carrega
## o canal (pesos da malha); radius = perfil [profundidade01, raio m].
const CANALS := {
	"vaginal": {
		"bone": "DEF-spine",
		# R3 (2026-12-17): entry/axis/length/radius medidos no prim
		# canal.vaginal do hibana.glb (48 aneis x 24 segs, aneis lidos
		# pelo UV v; linha central por TLS nos centros dos aneis). A
		# declaracao antiga (entry y0.872, eixo 45 graus, 253 mm)
		# descrevia o tubo pre-adaptacao: a colecao de pele falhava
		# (entry_i 0, verts do tubo comegam a along 70 mm da entry
		# antiga) e mira/medida caian no fallback do osso, ~95 mm
		# alem da boca real. Tubo real: boca (0, 0.9575, 0.047),
		# eixo quase vertical, fundo (0, 1.0974, 0.0354), 140 mm,
		# raio 33 mm na boca -> 43 mm a 43 mm -> 28 mm no fundo.
		"entry": Vector3(0.0, 0.9575, 0.047),
		"axis": Vector3(0.0, 0.9962, -0.0874),
		"length": 0.140,
		"deep_axis": Vector3(0.0, 0.9966, -0.0827),
		"radius": [[0.0, 0.0333], [0.31, 0.0432], [0.64, 0.0348], [1.0, 0.0282]],
		"friction": 0.55,
	},
	"garganta": {
		"bone": "DEF-spine.006",
		# Entrada na boca (labios repouso y1,575-1,586 z0,138-0,156;
		# a antiga y1,598 com raio 50-57mm lia saindo pelo rosto no
		# raio-X — Lucas 2026-12-16). Tubo refeito menor/mais fundo
		# dentro de cabeca/pescoco (blow-angulo-garganta); a peca
		# dobra so inserida, fora fica reta e dura.
		"entry": Vector3(0.0, 1.580, 0.120),
		"axis": Vector3(0.0, -0.478, -0.878),
		"deep_axis": Vector3(0.0, -0.99, 0.10),
		"length": 0.240,
		# Tubo fino que alarga acompanhando a peca (Lucas
		# 2026-12-16): raio perto do raio local da haste + folga
		# fina, nao a placa grossa autorada; afina depois da ponta.
		"radius": [[0.0, 0.0520], [0.3, 0.0580], [0.7, 0.0460], [1.0, 0.0160]],
		"friction": 0.45,
	},
}

## Pose -> canal que a peca mira ("" = sem canal: base/titjob).
const POSE_CANAL := {
	"blow": "garganta", "blow_grossa": "garganta",
	"ride": "vaginal", "amazon": "vaginal", "ass": "vaginal",
	"boner": "vaginal", "cum": "vaginal", "opening": "vaginal",
}

## Capacidade anatomica (V4 motor>pose, Lucas 2026-12-16): alem
## disto o canal barra/retrai, nunca atravessa o corpo. Garganta
## 60 mm = teto de engasgo; vaginal 115 mm acima das profundidades
## autoradas (ride/amazon/ass 90-95, cum 70) sem forcar a pelve.
const CAPACITY_M := {"garganta": 0.150, "vaginal": 0.115} # loop9 Lucas: funda igual a ref
const ENTRY_ALIGN_MAX_LAT := 0.035

static func capacity_m(canal: String) -> float:
	return float(CAPACITY_M.get(canal, 0.0))

## Estado de contato do motor: fora/alinhado/contato/no_limite/
## alem_do_limite/desalinhado. Pose e alvo; quem decide e o contato.
static func contact_state(canal: String, depth_m: float,
		lateral_m: float) -> String:
	if canal == "":
		return "sem_canal"
	if depth_m > capacity_m(canal) + 0.001:
		return "alem_do_limite"
	if depth_m >= capacity_m(canal) - 0.005:
		return "no_limite"
	if depth_m > 0.01:
		return "contato"
	if lateral_m > ENTRY_ALIGN_MAX_LAT:
		return "desalinhado"
	return "alinhado"

static func canal_for_pose(pose_id: String) -> String:
	return String(POSE_CANAL.get(pose_id, ""))

static func radius_at(canal: String, depth01: float) -> float:
	var prof: Array = CANALS[canal]["radius"]
	var t := clampf(depth01, 0.0, 1.0)
	for i in range(prof.size() - 1):
		var a: Array = prof[i]
		var b: Array = prof[i + 1]
		if t <= float(b[0]):
			var k := (t - float(a[0])) / maxf(float(b[0]) - float(a[0]), 1e-6)
			return lerpf(float(a[1]), float(b[1]), k)
	return float(prof[prof.size() - 1][1])

## Aperto medio (m) sobre o trecho inserido: peca mais grossa que o
## canal aperta; onde o canal e mais largo, a parede colapsa sobre a
## peca e mantem contato base de 1,5 mm (friccao nao some).
static func mean_squeeze(canal: String, depth_m: float, piece_radius: float) -> float:
	var length := float(CANALS[canal]["length"])
	var d := clampf(depth_m, 0.0, length)
	if d <= 0.0:
		return 0.0
	var total := 0.0
	var n := 12
	for i in n:
		var s := d * (float(i) + 0.5) / float(n)
		total += maxf(piece_radius - radius_at(canal, s / length), 0.0015)
	return total / float(n)

## Forca de friccao (unidade do modelo, ~N): mu efetivo x aperto x
## comprimento de contato. Lubrificacao 0..1 reduz mu ate 60%.
static func friction_force(canal: String, depth_m: float, piece_radius: float,
		lubrication: float = 0.0) -> float:
	var mu := float(CANALS[canal]["friction"]) * (1.0 - 0.6 * clampf(lubrication, 0.0, 1.0))
	var d := clampf(depth_m, 0.0, float(CANALS[canal]["length"]))
	return mu * mean_squeeze(canal, d, piece_radius) * d * 4000.0

## Taxa de satisfacao = friccao x velocidade do vaivem (m/s).
static func satisfaction_rate(canal: String, depth_m: float, piece_radius: float,
		speed_m_s: float, lubrication: float = 0.0) -> float:
	return friction_force(canal, depth_m, piece_radius, lubrication) * absf(speed_m_s)

## Alvo no mundo: entrada e eixo do canal seguindo o osso que o
## carrega (offset de repouso transformado pela pose global do osso).
static func target_world(canal: String, skeleton: Skeleton3D) -> Dictionary:
	var def: Dictionary = CANALS[canal]
	var bi := skeleton.find_bone(String(def["bone"]))
	if bi < 0:
		return {}
	var rest := skeleton.get_bone_global_rest(bi)
	var pose := skeleton.get_bone_global_pose(bi)
	var entry_local: Vector3 = rest.affine_inverse() * (def["entry"] as Vector3)
	var axis_local: Vector3 = rest.affine_inverse().basis * (def["axis"] as Vector3)
	var entry_w: Vector3 = skeleton.global_transform * (pose * entry_local)
	var axis_w: Vector3 = (skeleton.global_transform.basis * (pose.basis * axis_local)).normalized()
	var deep_local: Vector3 = rest.affine_inverse().basis * (def.get("deep_axis", def["axis"]) as Vector3)
	var deep_w: Vector3 = (skeleton.global_transform.basis * (pose.basis * deep_local)).normalized()
	return {"entry": entry_w, "axis": axis_w, "deep_axis": deep_w,
		"length": float(def["length"])}

## Profundidade inserida da ponta da peca no canal (m, 0 fora) e
## desalinhamento lateral da ponta em relacao ao eixo (m).
static func insertion(canal: String, skeleton: Skeleton3D, tip_world: Vector3) -> Dictionary:
	var t := target_world(canal, skeleton)
	if t.is_empty():
		return {"depth": 0.0, "lateral": 0.0}
	var rel: Vector3 = tip_world - (t["entry"] as Vector3)
	var axis: Vector3 = t["axis"]
	var along := rel.dot(axis)
	var lateral := (rel - axis * along).length()
	return {"depth": clampf(along, 0.0, float(t["length"])), "lateral": lateral,
		"entry": t["entry"], "axis": axis}
