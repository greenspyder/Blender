extends Node3D
## Sandbox genérico: personagem de corpos rígidos + juntas empurrando uma carga
## elástica com os pés plantados (GodotPhysics, Godot 4.7.x).
##
## Personagem: 13 RigidBody3D + Generic6DOFJoint3D (linear travado, angular livre).
## Controle (tudo calculado em script, a cada passo de física):
##   * PD angular por junta, aplicado como torque INTERNO (+tau no filho, -tau no pai).
##     Opcional: forma "stable PD" 1-DOF (Tan, Liu & Turk 2011).
##   * Acoplamento linear EXTERNO na pelve (e opcionalmente no tronco) = "mão de Deus".
##   * Torque de raiz externo mantendo a pelve na orientação-alvo.
##   * Forças virtuais via Jacobiana transposta (internas, reagidas pelo chão):
##     compensação de gravidade, controle de CoM e feedforward de empurrão.
##   * Limite de torque por junta feito em script (o limite nativo do 6DOF é só do Jolt).

signal trial_finished(summary: Dictionary)

const G := 9.8
const L_THIGH := 0.44
const L_SHIN := 0.42
const ANKLE_H := 0.08
const HIP_OFS := Vector3(0.0, -0.06, 0.1)
const SHOULDER_OFS := Vector3(0.0, 0.45, 0.22)
const ARM_SEG := 0.30
const SHOULDER_ABOVE_PELVIS := 0.45
const LAYER_WORLD := 1
const LAYER_CHAR := 2
const LAYER_LOAD := 4
const Z_AXIS := Vector3(0, 0, 1)

const DEFAULTS := {
	# --- PD angular ---
	"k_ang": 300.0,          # Nm/rad (base, multiplicada pelo peso do grupo)
	"zeta": 1.0,             # razão de amortecimento
	"spd": true,             # stable-PD 1-DOF
	"w_leg": 1.0, "w_arm": 0.4, "w_spine": 1.5, "w_neck": 0.15,
	"torque_limit": 150.0,   # Nm (0 = sem limite)
	"tl_leg": 1.0, "tl_arm": 0.5, "tl_spine": 1.5, "tl_neck": 0.3,
	"gravity_comp": true,
	"native_spring": false,  # usar molas nativas do Generic6DOFJoint3D em vez do PD em script
	"joint_limits": false,
	# --- acoplamento linear externo (pelve/tronco) ---
	"k_lin": 1500.0, "c_lin": 150.0, "lin_spd": false, "lin_torso_share": 0.0,
	"k_root": 600.0, "c_root": 60.0,
	# --- tarefa ---
	"push_dist": 0.08, "push_ramp": 1.0, "t_settle": 1.5, "t_total": 6.0, "win": 1.0,
	"pelvis_drop": 0.04,
	# --- hipóteses ---
	"leg_ik": false,         # alvos das pernas coerentes com o alvo da pelve (IK 2 elos)
	"brace_lean_deg": 0.0,   # inclinação de escora (ombros ficam no lugar, pelve recua)
	"stagger": 0.0,          # pé direito recuado (m) — base em tesoura
	"ff_frac": 0.0,          # feedforward = ff_frac * target_disp * load_k (N), via JT
	"ff_arms": true,
	"com_gain": 0.0, "com_damp": 0.0, "com_offset": 0.0,
	"foot_friction": 0.8, "foot_rough": false, "floor_friction": 1.0,
	"foot_mass": 1.2,        # kg por pé (verificação 120 Hz: razão de massa tronco:pé)
	"foot_inertia_scale": 1.0, # R2: multiplica o tensor de inércia do pé (1 = analítico)
	"foot_ang_damp": 0.0,    # R3: amortecimento angular só nos pés (1/s, modo combine)
	"foot_contact": "box",   # R4/R5: "box" | "spheres" (4 cantos) | "spheres2" (calcanhar+ponta) | "capsules" (2 bordas) | "pads" (4 caixinhas)
	"com_follow": false,     # R4: alvo do CoM acompanha o avanço do alvo da pelve
	"rigid_ankle": false,    # R4: tornozelo travado pelo solver (sem PD/JT) — teste de limite
	"hinge_lock": false,     # R5: tornozelo/joelho/cotovelo viram dobradiça (eixos X e Y travados pelo solver)
	"sole_r": 0.012,         # R5: raio das esferas-proxy (m)
	"settle_anchor": false,  # R5: trava X/Z dos pés até t_settle (separa acomodação do empurrão)
	"ff_load_k": 0.0,        # R8: rigidez ASSUMIDA pelo feedforward (0 = usa load_k real). Premissa do sandbox.
	"sample_every": 5.0,     # R8: período de amostragem do deslizamento/deslocamento (s, após t_settle)
	"anchor_k": 0.0,         # R7: âncora de atrito estático (N/m); 0 = desligada
	"anchor_c": 0.0,         # R7: amortecimento da âncora (N·s/m)
	"anchor_safety": 0.5,    # R9: o total |s·Ft_motor + F_âncora| fica ≤ safety·μ·Fn_min
	"anchor_fn_window": 8,   # R9: Fn_min = mínimo de Fn nos últimos N passos (por pé)
	"diag": false,           # R10: registra a decomposição cinemática, contatos das mãos, deriva por junta e forças
	"pin_hands": false,
	"arm_world": false,      # R11(a): alvo do braço no referencial do mundo (compensa a inclinação REAL do tronco)
	"arm_ik_hold": false,    # R11(b): IK de 2 elos mantendo a mão na altura do contato inicial, mirando a face
	"hand_tan_gain": 0.0,    # R11(c): força virtual na mão = ganho × atrito medido na mão (descarrega a tangencial)
	"hand_tan_tau": 0.05,    # R11(c): constante de tempo do filtro da tangencial medida (s)
	"hand_ft_sign": 1,       # R11(c): convenção do impulso relatado (= +1, igual à sondagem dos pés no R9)
	"palm": false,           # R11(d): palma plana — 4 esferas-proxy na ponta do antebraço
	"hand_friction": 0.0,    # R11(e): atrito do material da mão (0 = material padrão, μ = 1,0)
	"hand_rough": false,     # R11(e): rough na mão (o atrito da mão prevalece na combinação)
	# --- R12: grip auditável (força tangencial em script, entre mão e carga) ---
	"grip_mode": "",         # "" desligado | "fixed" (limite fixo) | "mu" (limite = grip_mu × Fn medida)
	"grip_k": 20000.0,       # N/m — mola tangencial (y, z) para o ponto de pega na face
	"grip_c": 300.0,         # N·s/m
	"grip_limit": 50.0,      # N por mão (modo fixed)
	"grip_mu": 1.0,          # modo mu: limite = grip_mu × Fn medida no passo anterior
	"grip_floor": 0.0,       # N (modo mu)
	"grip_ceiling": 150.0,   # N (modo mu)
	"grip_engage_fn": 5.0,   # N — a pega engata quando a normal da mão passa disso pela 1ª vez após t_settle
	"grip_release_steps": 24, # passos seguidos sem contato (Fn ≤ 1 N) → pega solta (sem reengate)
	# --- R13: pega de pé declarada (premissa: solado com cravos / apoio que trava) ---
	"fgrip_limit": 0.0,      # N por pé; 0 = desligada
	"fgrip_k": 20000.0,      # N/m — mola tangencial (x, z) para a posição do pé no início do empurrão
	"fgrip_c": 300.0,        # N·s/m
	"fgrip_implicit": false, # R14 (diagnóstico declarado): forma implícita/SPD da mola da pega, F = (−k(e + dt·v) − c·v)/(1 + c·dt/m_eff)
	"fgrip_meff": 5.2,       # R14: massa efetiva vista pela pega (pé 1,2 kg + canela 4 kg, tornozelo travado)
	"ft_sign": 0,            # R9: sinal do impulso tangencial relatado (+1/−1, da sondagem estática); 0 = desconhecido → pior caso (soma de módulos)
	"build_order_rl": false, # R6: cria o lado direito antes do esquerdo (testa viés de ordem do solver)
	"solver_iter": 0,        # R5: >0 sobrescreve solver_iterations do espaço (por trial)
	"omega_cap_dt": 0.5,     # R2: teto de ganho omega_cap = omega_cap_dt / dt (0,5 -> 120 rad/s a 240 Hz)
	# --- carga ---
	"load_k": 4000.0, "load_c": 150.0, "load_mass": 20.0, "load_gap": 0.01,
	"target_disp": 0.03,
	# --- critérios ---
	"slip_tol_mm": 5.0, "jitter_v_rms": 0.01, "jitter_w_max": 3.0,
	"explode_speed": 15.0, "explode_sep": 0.05,
	# --- modo ---
	"interactive": false,
}

var cfg: Dictionary = {}
var bodies: Dictionary = {}          # nome -> RigidBody3D
var seg_len: Dictionary = {}         # nome -> comprimento característico
var body_inertia: Dictionary = {}    # nome -> Vector3 inércia diagonal no frame da shape
var body_shape_basis: Dictionary = {} # nome -> Basis da shape no frame do corpo
var joints: Array[Dictionary] = []
var jidx: Dictionary = {}            # nome -> índice
var children_of: Dictionary = {}     # corpo -> Array[String]
var load_body: RigidBody3D
var load_rest_x := 0.0
var foot_mat: PhysicsMaterial
var floor_mat: PhysicsMaterial
var total_mass := 0.0
var legs_mass := 0.0
var p0 := Vector3.ZERO
var ankle_pos: Dictionary = {}
var leg_rel_spawn: Dictionary = {}   # lado -> Vector3(hip_rel, knee_rel, ankle_rel)
var chain_legs: Dictionary = {}
var chain_legs_spine: Dictionary = {}
var chain_arm: Dictionary = {}
var marker: MeshInstance3D
var floor_body: StaticBody3D
# R7: contato por pé (valores do último passo resolvido pelo motor)
var foot_fn: Dictionary = {"l": 0.0, "r": 0.0}      # força normal (N)
var foot_ft: Dictionary = {"l": Vector2.ZERO, "r": Vector2.ZERO}   # força tangencial do motor (N, XZ)
var anchor_pos: Dictionary = {}                      # lado -> Vector2 (XZ) no início do empurrão
var anchor_prev: Dictionary = {"l": 0.0, "r": 0.0}  # |F_âncora| aplicada no passo anterior
var anchor_vec_prev: Dictionary = {"l": Vector2.ZERO, "r": Vector2.ZERO}
var fn_hist: Dictionary = {"l": [], "r": []}
var hand_fn: Dictionary = {"l": 0.0, "r": 0.0}       # R10: força normal mão-carga (N)
var hand_ft: Dictionary = {"l": 0.0, "r": 0.0}       # R10: força tangencial mão-carga (N, YZ)
var hands_pinned := false
var hand_ft_vec: Dictionary = {"l": Vector2.ZERO, "r": Vector2.ZERO}   # R11: tangencial (y, z) com sinal, força NA mão
var hand_ft_f: Dictionary = {"l": Vector2.ZERO, "r": Vector2.ZERO}     # R11: idem filtrada
var hand0_y: Dictionary = {}
var grip: Dictionary = {}          # R12: estado por mão
var hand_probe: Dictionary = {"sum": 0.0, "n": 0, "sign": 0}
var foot_probe: Dictionary = {"sum": 0.0, "n": 0, "sign": 0}   # R13: sinal pelo impulso NORMAL do pé (chão empurra +Y)
var foot_ft_raw: Dictionary = {"l": Vector2.ZERO, "r": Vector2.ZERO}   # R13: tangencial relatada, sem convenção
var hand_ft_raw: Dictionary = {"l": Vector2.ZERO, "r": Vector2.ZERO}
var fgrip: Dictionary = {}          # R13: estado da pega por pé
var caudit: Dictionary = {}         # R13: auditoria por contato (regra pré-registrada)   # R12: sondagem do sinal pelo impulso NORMAL da mão                                            # R11(b): altura da mão no início do empurrão
var dacc: Dictionary = {}                             # R10: acumuladores do intervalo entre amostras         # R9: histórico de Fn para o mínimo recente

var t := 0.0
var _solver_prev := -1.0
var m_solver_read := 0.0
var dt := 1.0 / 120.0
var finished := false

# alvos correntes
var pelvis_t := Vector3.ZERO
var pelvis_v := Vector3.ZERO
var pitch_t := 0.0
var push_s := 0.0

# métricas
var m: Dictionary = {}
var live: Dictionary = {}
var feet_ref: Dictionary = {}


func setup(overrides: Dictionary) -> void:
	cfg = DEFAULTS.duplicate(true)
	cfg.merge(overrides, true)


func _ready() -> void:
	if cfg.is_empty():
		setup({})
	dt = 1.0 / float(Engine.physics_ticks_per_second)
	if int(cfg.solver_iter) > 0:
		# R6: guarda o valor do espaço e restaura em _exit_tree (o parâmetro é do ESPAÇO e persiste)
		_solver_prev = PhysicsServer3D.space_get_param(get_world_3d().space, PhysicsServer3D.SPACE_PARAM_SOLVER_ITERATIONS)
		PhysicsServer3D.space_set_param(get_world_3d().space, PhysicsServer3D.SPACE_PARAM_SOLVER_ITERATIONS, float(cfg.solver_iter))
	m_solver_read = PhysicsServer3D.space_get_param(get_world_3d().space, PhysicsServer3D.SPACE_PARAM_SOLVER_ITERATIONS)
	_build_world()
	_build_character()
	_build_load()
	_init_metrics()
	if bool(cfg.diag) or float(cfg.hand_tan_gain) > 0.0 or String(cfg.grip_mode) != "":   # pega de mão precisa da Fn da mão
		for side in ["l", "r"]:
			var fa: RigidBody3D = bodies["farm_" + side]
			fa.contact_monitor = true
			fa.max_contacts_reported = 8
	for side in ["l", "r"]:
		var fa2: RigidBody3D = bodies["farm_" + side]
		if bool(cfg.palm):
			# R11(d): palma plana. A cápsula continua, mas as 4 esferas tocam a face antes da ponta arredondada.
			for sy in [-0.025, 0.025]:
				for sz in [-0.025, 0.025]:
					var cs := CollisionShape3D.new()
					var sp := SphereShape3D.new()
					sp.radius = 0.01
					cs.shape = sp
					cs.position = Vector3(ARM_SEG * 0.5 - 0.005, sy, sz)
					fa2.add_child(cs)
			fa2.center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
			fa2.center_of_mass = Vector3.ZERO
			var bi: Vector3 = body_inertia["farm_" + side]   # no frame da cápsula (eixo = Y da shape)
			fa2.inertia = Vector3(bi.y, bi.x, bi.z)           # no frame do corpo (eixo do braço = X)
		if float(cfg.hand_friction) > 0.0:
			var hm := PhysicsMaterial.new()
			hm.friction = float(cfg.hand_friction)
			hm.rough = bool(cfg.hand_rough)
			fa2.physics_material_override = hm
	_reset_dacc()


func _exit_tree() -> void:
	if _solver_prev >= 0.0:
		PhysicsServer3D.space_set_param(get_world_3d().space, PhysicsServer3D.SPACE_PARAM_SOLVER_ITERATIONS, _solver_prev)
		_solver_prev = -1.0


func _build_sides() -> Array:
	return ["r", "l"] if bool(cfg.build_order_rl) else ["l", "r"]


# ------------------------------------------------------------------ construção

func _material(c: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = c
	return mat


func _mesh_for(shape: Shape3D) -> Mesh:
	if shape is BoxShape3D:
		var bm := BoxMesh.new()
		bm.size = (shape as BoxShape3D).size
		return bm
	if shape is SphereShape3D:
		var sm := SphereMesh.new()
		sm.radius = (shape as SphereShape3D).radius
		sm.height = 2.0 * sm.radius
		return sm
	var cm := CapsuleMesh.new()
	cm.radius = (shape as CapsuleShape3D).radius
	cm.height = (shape as CapsuleShape3D).height
	return cm


func _box(sx: float, sy: float, sz: float) -> BoxShape3D:
	var s := BoxShape3D.new()
	s.size = Vector3(sx, sy, sz)
	return s


func _capsule(r: float, h: float) -> CapsuleShape3D:
	var s := CapsuleShape3D.new()
	s.radius = r
	s.height = h
	return s


func _build_world() -> void:
	floor_mat = PhysicsMaterial.new()
	floor_mat.friction = float(cfg.floor_friction)
	var fl := StaticBody3D.new()
	fl.name = "Floor"
	fl.collision_layer = LAYER_WORLD
	fl.collision_mask = LAYER_CHAR | LAYER_LOAD
	fl.physics_material_override = floor_mat
	var shape := _box(20.0, 1.0, 20.0)
	var cs := CollisionShape3D.new()
	cs.shape = shape
	fl.add_child(cs)
	var mi := MeshInstance3D.new()
	mi.mesh = _mesh_for(shape)
	mi.material_override = _material(Color(0.35, 0.37, 0.4))
	fl.add_child(mi)
	fl.position = Vector3(0, -0.5, 0)
	floor_body = fl
	add_child(fl)

	marker = MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.025
	sm.height = 0.05
	marker.mesh = sm
	marker.material_override = _material(Color(1, 0.2, 0.2))
	marker.top_level = true
	add_child(marker)


func _make_body(n: String, shape: Shape3D, mass: float, xf: Transform3D, length: float,
		shape_basis: Basis = Basis.IDENTITY, color: Color = Color(0.85, 0.75, 0.6)) -> RigidBody3D:
	var b := RigidBody3D.new()
	b.name = n
	b.mass = mass
	b.can_sleep = false
	b.collision_layer = LAYER_CHAR
	b.collision_mask = LAYER_WORLD | LAYER_LOAD   # sem autocolisão
	var cs := CollisionShape3D.new()
	cs.shape = shape
	cs.transform = Transform3D(shape_basis, Vector3.ZERO)
	b.add_child(cs)
	var mi := MeshInstance3D.new()
	mi.mesh = _mesh_for(shape)
	mi.transform = Transform3D(shape_basis, Vector3.ZERO)
	mi.material_override = _material(color)
	b.add_child(mi)
	b.transform = xf
	add_child(b)
	bodies[n] = b
	seg_len[n] = length
	body_shape_basis[n] = shape_basis
	if shape is BoxShape3D:
		var s := (shape as BoxShape3D).size
		body_inertia[n] = mass / 12.0 * Vector3(s.y * s.y + s.z * s.z, s.x * s.x + s.z * s.z, s.x * s.x + s.y * s.y)
	elif shape is SphereShape3D:
		var r := (shape as SphereShape3D).radius
		body_inertia[n] = Vector3.ONE * (0.4 * mass * r * r)
	else:
		var cap := shape as CapsuleShape3D
		var ia := 0.5 * mass * cap.radius * cap.radius
		var it := mass * (3.0 * cap.radius * cap.radius + cap.height * cap.height) / 12.0
		body_inertia[n] = Vector3(it, ia, it)
	total_mass += mass
	return b


static func _u(a: float) -> Vector3:
	# direção "para baixo" girada por a em torno de +Z (a>0 aponta para +X / frente)
	return Vector3(sin(a), -cos(a), 0.0)


static func leg_ik(hip: Vector3, ankle: Vector3) -> Vector2:
	## IK planar (XY) de 2 elos, joelho para a frente. Retorna ângulos absolutos (coxa, canela).
	var d := Vector2(ankle.x - hip.x, ankle.y - hip.y)
	var dl := clampf(d.length(), 0.05, L_THIGH + L_SHIN - 1e-4)
	var phi := atan2(d.x, -d.y)
	var beta := acos(clampf((L_THIGH * L_THIGH + dl * dl - L_SHIN * L_SHIN) / (2.0 * L_THIGH * dl), -1.0, 1.0))
	var gamma := acos(clampf((L_SHIN * L_SHIN + dl * dl - L_THIGH * L_THIGH) / (2.0 * L_SHIN * dl), -1.0, 1.0))
	return Vector2(phi + beta, phi - gamma)


func _build_character() -> void:
	var drop := float(cfg.pelvis_drop)
	p0 = Vector3(0.0, 1.0 - drop, 0.0)
	ankle_pos["l"] = Vector3(0.0, ANKLE_H, HIP_OFS.z)
	ankle_pos["r"] = Vector3(-float(cfg.stagger), ANKLE_H, -HIP_OFS.z)

	foot_mat = PhysicsMaterial.new()
	foot_mat.friction = float(cfg.foot_friction)
	foot_mat.rough = bool(cfg.foot_rough)

	var rot_x := Basis(Z_AXIS, -PI / 2.0)   # cápsula (eixo Y local) deitada ao longo de +X
	_make_body("pelvis", _box(0.2, 0.16, 0.32), 10.0, Transform3D(Basis.IDENTITY, p0), 0.32, Basis.IDENTITY, Color(0.5, 0.6, 0.85))
	_make_body("torso", _box(0.22, 0.44, 0.34), 26.0, Transform3D(Basis.IDENTITY, p0 + Vector3(0, 0.32, 0)), 0.44, Basis.IDENTITY, Color(0.5, 0.6, 0.85))
	_make_body("head", _sphere(0.11), 5.0, Transform3D(Basis.IDENTITY, p0 + Vector3(0, 0.67, 0)), 0.22)

	for side in _build_sides():
		var s := 1.0 if side == "l" else -1.0
		var sh := p0 + Vector3(SHOULDER_OFS.x, SHOULDER_OFS.y, SHOULDER_OFS.z * s)
		_make_body("uarm_" + side, _capsule(0.045, ARM_SEG), 2.5, Transform3D(Basis.IDENTITY, sh + Vector3(ARM_SEG * 0.5, 0, 0)), ARM_SEG, rot_x)
		_make_body("farm_" + side, _capsule(0.04, ARM_SEG), 2.0, Transform3D(Basis.IDENTITY, sh + Vector3(ARM_SEG * 1.5, 0, 0)), ARM_SEG, rot_x)

		var hip := p0 + Vector3(HIP_OFS.x, HIP_OFS.y, HIP_OFS.z * s)
		var ank: Vector3 = ankle_pos[side]
		var ang := leg_ik(hip, ank)
		leg_rel_spawn[side] = Vector3(ang.x, ang.y - ang.x, -ang.y)
		var knee := hip + L_THIGH * _u(ang.x)
		_make_body("thigh_" + side, _capsule(0.07, L_THIGH), 8.0, Transform3D(Basis(Z_AXIS, ang.x), (hip + knee) * 0.5), L_THIGH)
		_make_body("shin_" + side, _capsule(0.05, L_SHIN), 4.0, Transform3D(Basis(Z_AXIS, ang.y), (knee + ank) * 0.5), L_SHIN)
		var foot_mass := float(cfg.foot_mass)
		var foot := _make_body("foot_" + side, _box(0.24, 0.07, 0.1), foot_mass, Transform3D(Basis.IDENTITY, ank + Vector3(0.05, -0.043, 0)), 0.24, Basis.IDENTITY, Color(0.3, 0.3, 0.3))
		foot.physics_material_override = foot_mat
		foot.contact_monitor = true          # R7: necessário para ler impulsos de contato
		foot.max_contacts_reported = 16
		if String(cfg.foot_contact) != "box":
			_make_sole_proxies(foot, side)
		if bool(cfg.settle_anchor):
			# R5: ancora X/Z do pé durante a acomodação; liberado em t_settle (_update_targets)
			foot.axis_lock_linear_x = true
			foot.axis_lock_linear_z = true
		if float(cfg.foot_ang_damp) > 0.0:
			foot.angular_damp = float(cfg.foot_ang_damp)
		var fis := float(cfg.foot_inertia_scale)
		if not is_equal_approx(fis, 1.0):
			var ifoot: Vector3 = (body_inertia["foot_" + side] as Vector3) * fis
			foot.inertia = ifoot          # override do tensor (corpo e shape alinhados)
			body_inertia["foot_" + side] = ifoot
		legs_mass += 8.0 + 4.0 + foot_mass

	_make_joint("spine", "pelvis", "torso", p0 + Vector3(0, 0.09, 0), "spine")
	_make_joint("neck", "torso", "head", p0 + Vector3(0, 0.55, 0), "neck")
	for side in _build_sides():
		var s := 1.0 if side == "l" else -1.0
		var sh := p0 + Vector3(SHOULDER_OFS.x, SHOULDER_OFS.y, SHOULDER_OFS.z * s)
		_make_joint("shoulder_" + side, "torso", "uarm_" + side, sh, "arm")
		_make_joint("elbow_" + side, "uarm_" + side, "farm_" + side, sh + Vector3(ARM_SEG, 0, 0), "arm")
		var hip := p0 + Vector3(HIP_OFS.x, HIP_OFS.y, HIP_OFS.z * s)
		var thigh: RigidBody3D = bodies["thigh_" + side]
		var knee_w := thigh.global_position + (thigh.global_position - hip)
		_make_joint("hip_" + side, "pelvis", "thigh_" + side, hip, "leg")
		_make_joint("knee_" + side, "thigh_" + side, "shin_" + side, knee_w, "leg")
		_make_joint("ankle_" + side, "shin_" + side, "foot_" + side, ankle_pos[side], "leg")

	for side in ["l", "r"]:
		chain_legs[side] = [[jidx["ankle_" + side], -1.0], [jidx["knee_" + side], -1.0], [jidx["hip_" + side], -1.0]]
		var cls: Array = (chain_legs[side] as Array).duplicate()
		cls.append([jidx["spine"], 1.0])
		chain_legs_spine[side] = cls
		chain_arm[side] = [[jidx["shoulder_" + side], 1.0], [jidx["elbow_" + side], 1.0]]

	# Inércia efetiva para o stable-PD 1-DOF: subárvore do filho (membros livres).
	# Nas pernas em apoio o lado "móvel" é o resto do corpo (o pé está no chão), então
	# usamos a média geométrica entre subárvore e complemento (meio-termo estável).
	for J in joints:
		var ic := _subtree_inertia(J["child"], J["anchor_w0"])
		var sub := _subtree(J["child"])
		var icomp := 0.0
		for bn in bodies.keys():
			if not sub.has(bn):
				var b: RigidBody3D = bodies[bn]
				var L := float(seg_len[bn])
				icomp += b.mass * ((b.global_position - (J["anchor_w0"] as Vector3)).length_squared() + L * L / 12.0)
		# Inércia efetiva do par ação/reação: 1/I = 1/I_filho + 1/I_pai.
		# Superestimar I (ex.: média geométrica com o resto do corpo no tornozelo,
		# I~0,65 contra I~0,011 do pé) torna o amortecimento do SPD instável a
		# dt=1/120: o Δω por passo amplifica em vez de amortecer (explosão).
		J["I"] = 1.0 / (1.0 / ic + 1.0 / maxf(icomp, 1e-3))


func _make_sole_proxies(foot: RigidBody3D, side: String) -> void:
	## Proxies de contato na sola. A caixa fica só visual; massa, CoM e inércia continuam
	## os da caixa. O atrito é por CORPO no Godot (physics_material_override), então o atrito
	## do pé já vale só para os proxies — a caixa desativada não participa do contato.
	for ch in foot.get_children():
		if ch is CollisionShape3D:
			(ch as CollisionShape3D).disabled = true
	var mode := String(cfg.foot_contact)
	var rr := float(cfg.sole_r)
	var bottom := -0.035
	var shapes: Array = []   # [Shape3D, Vector3 pos, Basis]
	match mode:
		"spheres2":
			for sx in [-0.11, 0.11]:
				var sp := SphereShape3D.new()
				sp.radius = rr
				shapes.append([sp, Vector3(sx, bottom + rr, 0.0), Basis.IDENTITY])
		"capsules":
			for sz in [-0.04, 0.04]:
				var cp := CapsuleShape3D.new()
				cp.radius = rr
				cp.height = 0.22 + 2.0 * rr
				shapes.append([cp, Vector3(0.0, bottom + rr, sz), Basis(Z_AXIS, -PI / 2.0)])
		"pads":
			for sx in [-0.105, 0.105]:
				for sz in [-0.035, 0.035]:
					var bx := BoxShape3D.new()
					bx.size = Vector3(0.03, 2.0 * rr, 0.03)
					shapes.append([bx, Vector3(sx, bottom + rr, sz), Basis.IDENTITY])
		_:
			for sx in [-0.11, 0.11]:
				for sz in [-0.04, 0.04]:
					var sp4 := SphereShape3D.new()
					sp4.radius = rr
					shapes.append([sp4, Vector3(sx, bottom + rr, sz), Basis.IDENTITY])
	for it in shapes:
		var cs := CollisionShape3D.new()
		cs.shape = it[0]
		cs.transform = Transform3D(it[2], it[1])
		foot.add_child(cs)
	foot.center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
	foot.center_of_mass = Vector3.ZERO
	foot.inertia = body_inertia["foot_" + side]


func _sphere(r: float) -> SphereShape3D:
	var s := SphereShape3D.new()
	s.radius = r
	return s


func _jflag(jn: Generic6DOFJoint3D, axis: int, flag: Generic6DOFJoint3D.Flag, v: bool) -> void:
	match axis:
		0: jn.set_flag_x(flag, v)
		1: jn.set_flag_y(flag, v)
		_: jn.set_flag_z(flag, v)


func _jparam(jn: Generic6DOFJoint3D, axis: int, param: Generic6DOFJoint3D.Param, v: float) -> void:
	match axis:
		0: jn.set_param_x(param, v)
		1: jn.set_param_y(param, v)
		_: jn.set_param_z(param, v)


func _make_joint(n: String, parent: String, child: String, anchor: Vector3, group: String) -> void:
	var pa: RigidBody3D = bodies[parent]
	var ch: RigidBody3D = bodies[child]
	var jn := Generic6DOFJoint3D.new()
	jn.name = "J_" + n
	jn.transform = Transform3D(Basis.IDENTITY, anchor)
	jn.node_a = pa.get_path()
	jn.node_b = ch.get_path()
	var rigid := bool(cfg.rigid_ankle) and n.begins_with("ankle")
	var hinge := bool(cfg.hinge_lock) and (n.begins_with("ankle") or n.begins_with("knee") or n.begins_with("elbow"))
	for axis in 3:
		var lim := bool(cfg.joint_limits)
		if rigid or (hinge and axis < 2):
			_jflag(jn, axis, Generic6DOFJoint3D.FLAG_ENABLE_ANGULAR_LIMIT, true)
			_jparam(jn, axis, Generic6DOFJoint3D.PARAM_ANGULAR_LOWER_LIMIT, 0.0)
			_jparam(jn, axis, Generic6DOFJoint3D.PARAM_ANGULAR_UPPER_LIMIT, 0.0)
			continue
		_jflag(jn, axis, Generic6DOFJoint3D.FLAG_ENABLE_ANGULAR_LIMIT, lim)
		if lim:
			_jparam(jn, axis, Generic6DOFJoint3D.PARAM_ANGULAR_LOWER_LIMIT, -1.4)
			_jparam(jn, axis, Generic6DOFJoint3D.PARAM_ANGULAR_UPPER_LIMIT, 1.4)
	add_child(jn)

	var w := float(cfg["w_" + group])
	var tl := float(cfg.torque_limit) * float(cfg["tl_" + group])
	var rel := (pa.global_transform.basis.inverse() * ch.global_transform.basis).get_rotation_quaternion()
	var J := {
		"name": n, "group": group, "node": jn,
		"parent": parent, "child": child,
		"pb": pa, "cb": ch,
		"anchor_p": pa.to_local(anchor), "anchor_c": ch.to_local(anchor), "anchor_w0": anchor,
		"w": w, "tl": tl,
		"q_spawn": rel, "q_t": rel,
		"err": 0.0, "sat": false, "rigid": rigid,
	}
	jidx[n] = joints.size()
	joints.append(J)
	if not children_of.has(parent):
		children_of[parent] = []
	(children_of[parent] as Array).append(child)

	if bool(cfg.native_spring):
		for axis in 3:
			_jflag(jn, axis, Generic6DOFJoint3D.FLAG_ENABLE_ANGULAR_SPRING, true)


func _subtree(name: String) -> Array:
	var out: Array = [name]
	if children_of.has(name):
		for c in children_of[name]:
			out.append_array(_subtree(c))
	return out


func _subtree_inertia(child: String, anchor: Vector3) -> float:
	var I := 0.0
	for n in _subtree(child):
		var b: RigidBody3D = bodies[n]
		var L := float(seg_len[n])
		I += b.mass * ((b.global_position - anchor).length_squared() + L * L / 12.0)
	return maxf(I, 1e-3)


func _build_load() -> void:
	var tip_x := p0.x + SHOULDER_OFS.x + 2.0 * ARM_SEG   # altura da cápsula já inclui as calotas
	var face_x := tip_x + float(cfg.load_gap)
	load_body = RigidBody3D.new()
	load_body.name = "Load"
	load_body.mass = float(cfg.load_mass)
	load_body.gravity_scale = 0.0
	load_body.can_sleep = false
	load_body.collision_layer = LAYER_LOAD
	load_body.collision_mask = LAYER_CHAR
	load_body.axis_lock_linear_y = true
	load_body.axis_lock_linear_z = true
	load_body.axis_lock_angular_x = true
	load_body.axis_lock_angular_y = true
	load_body.axis_lock_angular_z = true
	var shape := _box(0.4, 1.4, 1.0)
	var cs := CollisionShape3D.new()
	cs.shape = shape
	load_body.add_child(cs)
	var mi := MeshInstance3D.new()
	mi.mesh = _mesh_for(shape)
	mi.material_override = _material(Color(0.8, 0.5, 0.25))
	load_body.add_child(mi)
	load_body.position = Vector3(face_x + 0.2, 1.0, 0.0)
	add_child(load_body)
	load_rest_x = load_body.position.x


func apply_live() -> void:
	## Atualiza parâmetros que vivem em recursos (atrito) e pesos/limites por junta.
	foot_mat.friction = float(cfg.foot_friction)
	foot_mat.rough = bool(cfg.foot_rough)
	floor_mat.friction = float(cfg.floor_friction)
	for J in joints:
		J["w"] = float(cfg["w_" + String(J["group"])])
		J["tl"] = float(cfg.torque_limit) * float(cfg["tl_" + String(J["group"])])


# ------------------------------------------------------------------ alvo

static func _smooth(x: float) -> float:
	var s := clampf(x, 0.0, 1.0)
	return s * s * (3.0 - 2.0 * s)


func _update_targets() -> void:
	if bool(cfg.pin_hands) and not hands_pinned and t >= float(cfg.t_settle):
		# R10 (contrafactual declarado): mão presa à carga no ponto da ponta do antebraço
		for side in ["l", "r"]:
			var fa: RigidBody3D = bodies["farm_" + side]
			var pj := PinJoint3D.new()
			pj.name = "PinHand_" + side
			pj.transform = Transform3D(Basis.IDENTITY, fa.to_global(Vector3(ARM_SEG * 0.5, 0, 0)))
			pj.node_a = fa.get_path()
			pj.node_b = load_body.get_path()
			add_child(pj)
		hands_pinned = true
	if bool(cfg.settle_anchor) and t >= float(cfg.t_settle):
		for side in ["l", "r"]:
			var fb: RigidBody3D = bodies["foot_" + side]
			if fb.axis_lock_linear_x:
				fb.axis_lock_linear_x = false
				fb.axis_lock_linear_z = false
	var ramp := maxf(float(cfg.push_ramp), 1e-3)
	var s := clampf((t - float(cfg.t_settle)) / ramp, 0.0, 1.0)
	push_s = _smooth(s)
	var ds := 0.0
	if s > 0.0 and s < 1.0:
		ds = 6.0 * s * (1.0 - s) / ramp

	var lean := deg_to_rad(float(cfg.brace_lean_deg)) * _smooth(t / (0.8 * float(cfg.t_settle)))
	pitch_t = -lean
	var back := SHOULDER_ABOVE_PELVIS * sin(lean)
	pelvis_t = p0 + Vector3(float(cfg.push_dist) * push_s - back, 0.0, 0.0)
	pelvis_v = Vector3(float(cfg.push_dist) * ds, 0.0, 0.0)
	marker.global_position = pelvis_t

	var pb := Basis(Z_AXIS, pitch_t)
	for side in ["l", "r"]:
		var rel: Vector3
		if bool(cfg.leg_ik):
			var s_sign := 1.0 if side == "l" else -1.0
			var hip_t := pelvis_t + pb * Vector3(HIP_OFS.x, HIP_OFS.y, HIP_OFS.z * s_sign)
			var ang := leg_ik(hip_t, ankle_pos[side])
			rel = Vector3(ang.x - pitch_t, ang.y - ang.x, -ang.y)
		else:
			rel = leg_rel_spawn[side]
		joints[jidx["hip_" + side]]["q_t"] = Quaternion(Z_AXIS, rel.x)
		joints[jidx["knee_" + side]]["q_t"] = Quaternion(Z_AXIS, rel.y)
		joints[jidx["ankle_" + side]]["q_t"] = Quaternion(Z_AXIS, rel.z)
		joints[jidx["shoulder_" + side]]["q_t"] = Quaternion(Z_AXIS, -pitch_t)   # braços horizontais
		joints[jidx["elbow_" + side]]["q_t"] = Quaternion.IDENTITY
		_arm_targets(side)
	joints[jidx["spine"]]["q_t"] = Quaternion.IDENTITY
	joints[jidx["neck"]]["q_t"] = Quaternion(Z_AXIS, -pitch_t)


# ------------------------------------------------------------------ controle

func _arm_targets(side: String) -> void:
	## R11(a)/(b): alvos dos braços. Sem as opções, fica o alvo original (relativo ao alvo do tronco).
	var tor: RigidBody3D = bodies["torso"]
	var q_tor := tor.global_transform.basis.get_rotation_quaternion()
	var tip := (bodies["farm_" + side] as RigidBody3D).to_global(Vector3(ARM_SEG * 0.5, 0, 0))
	if bool(cfg.arm_ik_hold) and t >= float(cfg.t_settle):
		if not hand0_y.has(side):
			hand0_y[side] = tip.y
		var sh: Vector3 = tor.to_global(joints[jidx["shoulder_" + side]]["anchor_p"])
		var face_x := load_body.global_position.x - 0.2
		var d := Vector2(face_x - sh.x, float(hand0_y[side]) - sh.y)
		var L := ARM_SEG
		var dl := clampf(d.length(), 0.05, 2.0 * L - 1e-4)
		var phi := atan2(d.y, d.x)
		var beta := acos(clampf(dl / (2.0 * L), -1.0, 1.0))   # elos iguais: β = γ
		var a_u := phi - beta     # cotovelo para baixo
		var a_f := phi + beta
		joints[jidx["shoulder_" + side]]["q_t"] = q_tor.inverse() * Quaternion(Z_AXIS, a_u)
		joints[jidx["elbow_" + side]]["q_t"] = Quaternion(Z_AXIS, a_f - a_u)
	elif bool(cfg.arm_world):
		joints[jidx["shoulder_" + side]]["q_t"] = q_tor.inverse()   # braço horizontal no mundo
		joints[jidx["elbow_" + side]]["q_t"] = Quaternion.IDENTITY


static func rotvec(q: Quaternion) -> Vector3:
	var qq := q
	if qq.w < 0.0:
		qq = Quaternion(-qq.x, -qq.y, -qq.z, -qq.w)
	var v := Vector3(qq.x, qq.y, qq.z)
	var s := v.length()
	if s < 1e-7:
		return 2.0 * v
	return v / s * (2.0 * atan2(s, qq.w))


func _joint_error(J: Dictionary) -> Vector3:
	var pa: RigidBody3D = J["pb"]
	var ch: RigidBody3D = J["cb"]
	var qp := pa.global_transform.basis.get_rotation_quaternion()
	var qc := ch.global_transform.basis.get_rotation_quaternion()
	var qd: Quaternion = qp * (J["q_t"] as Quaternion)
	return rotvec(qd * qc.inverse())


func _world_inertia_diag(body_name: String) -> Vector3:
	# Diagonal do tensor de inércia no frame do mundo (aproximação por eixo):
	# I_mundo[a] = soma_k B[a][k]^2 * I_local[k], B = basis do corpo * basis da shape.
	var b: RigidBody3D = bodies[body_name]
	var basis := b.global_transform.basis * (body_shape_basis[body_name] as Basis)
	var il: Vector3 = body_inertia[body_name]
	var out := Vector3.ZERO
	for a in 3:
		var row := Vector3(basis[0][a], basis[1][a], basis[2][a])
		out[a] = row.x * row.x * il.x + row.y * row.y * il.y + row.z * row.z * il.z
	return out


func _com() -> Array:
	var c := Vector3.ZERO
	var v := Vector3.ZERO
	for b in bodies.values():
		var rb: RigidBody3D = b
		c += rb.global_position * rb.mass
		v += rb.linear_velocity * rb.mass
	return [c / total_mass, v / total_mass]


func _jt(chain: Array, point: Vector3, f: Vector3, tau: Array[Vector3]) -> void:
	for item in chain:
		var j: int = item[0]
		var sgn: float = item[1]
		var J := joints[j]
		if bool(J["rigid"]):
			continue
		var a: Vector3 = (J["pb"] as RigidBody3D).to_global(J["anchor_p"])
		tau[j] += (point - a).cross(f) * sgn


func _control() -> void:
	var n := joints.size()
	var tau: Array[Vector3] = []
	tau.resize(n)
	tau.fill(Vector3.ZERO)
	var k_ang := float(cfg.k_ang)
	var zeta := float(cfg.zeta)
	var spd := bool(cfg.spd)

	# 1) PD angular (interno) ou molas nativas
	for j in n:
		var J := joints[j]
		var e := _joint_error(J)
		J["err"] = e.length()
		if bool(J["rigid"]):
			continue
		var kp := k_ang * float(J["w"])
		var I := float(J["I"])
		var kd := 2.0 * zeta * sqrt(kp * I)
		if bool(cfg.native_spring):
			var jn: Generic6DOFJoint3D = J["node"]
			var dq: Quaternion = (J["q_spawn"] as Quaternion).inverse() * (J["q_t"] as Quaternion)
			var eul := Basis(dq).get_euler(EULER_ORDER_XYZ)
			for axis in 3:
				_jparam(jn, axis, Generic6DOFJoint3D.PARAM_ANGULAR_SPRING_STIFFNESS, kp)
				_jparam(jn, axis, Generic6DOFJoint3D.PARAM_ANGULAR_SPRING_DAMPING, kd)
				_jparam(jn, axis, Generic6DOFJoint3D.PARAM_ANGULAR_SPRING_EQUILIBRIUM_POINT, eul[axis])
			continue
		var w_rel := (J["cb"] as RigidBody3D).angular_velocity - (J["pb"] as RigidBody3D).angular_velocity
		# Ganhos por eixo com teto de rigidez pela inércia efetiva do eixo.
		# kp escalar fixo sobre a inércia axial minúscula das cápsulas
		# (braço I_axial ~0,0025) dá omega_n > 200 rad/s e explode a 120 Hz.
		# O SPD de Tan et al. é formulado com a inércia; aqui kp_eixo =
		# min(kp, I_eixo * omega_cap^2), kd_eixo = 2*zeta*sqrt(kp_eixo*I_eixo).
		var omega_cap := float(cfg.omega_cap_dt) / dt
		var ic_w := _world_inertia_diag(J["child"])
		var ip_w := _world_inertia_diag(J["parent"])
		var tau_pd := Vector3.ZERO
		for axis in 3:
			var i_ax := 1.0 / (1.0 / maxf(ic_w[axis], 1e-5) + 1.0 / maxf(ip_w[axis], 1e-5))
			var kp_cap := i_ax * omega_cap * omega_cap
			var kp_ax := minf(kp, kp_cap)
			# Instrumentação de verificação (2026-12-12): eixo Z é o eixo de
			# rotação sagital (X = frente, Y = cima). Contar em quantos
			# passos-junta o teto reduziu o kp pedido, sem alterar o controle.
			if axis == 2:
				var capped := kp > kp_cap
				m["cap_sag_total_steps"] = int(m["cap_sag_total_steps"]) + 1
				m["cap_sag_ratio_sum"] = float(m["cap_sag_ratio_sum"]) + kp_ax / kp
				if capped:
					m["cap_sag_capped_steps"] = int(m["cap_sag_capped_steps"]) + 1
					(m["cap_sag_unique"] as Dictionary)[J["name"]] = true
				var by_joint: Dictionary = m["cap_sag_by_joint"]
				if not by_joint.has(J["name"]):
					by_joint[J["name"]] = [0, 0, 0.0]
				var rec: Array = by_joint[J["name"]]
				rec[0] = int(rec[0]) + (1 if capped else 0)
				rec[1] = int(rec[1]) + 1
				rec[2] = float(rec[2]) + kp_ax / kp
			var kd_ax := 2.0 * zeta * sqrt(kp_ax * i_ax)
			if spd:
				tau_pd[axis] = (kp_ax * (e[axis] - dt * w_rel[axis]) - kd_ax * w_rel[axis]) / (1.0 + kd_ax * dt / i_ax)
			else:
				tau_pd[axis] = kp_ax * e[axis] - kd_ax * w_rel[axis]
		tau[j] += tau_pd

	var com_data := _com()
	var com: Vector3 = com_data[0]
	var com_v: Vector3 = com_data[1]

	# 2) compensação de gravidade: membros "pendurados" por subárvore; pernas por JT
	var f_legs := Vector3.ZERO
	if bool(cfg.gravity_comp):
		for j in n:
			var J := joints[j]
			if J["group"] == "leg":
				continue
			var a: Vector3 = (J["pb"] as RigidBody3D).to_global(J["anchor_p"])
			var tg := Vector3.ZERO
			for bn in _subtree(J["child"]):
				var b: RigidBody3D = bodies[bn]
				tg += (b.global_position - a).cross(Vector3(0, -G * b.mass, 0))
			tau[j] -= tg
		f_legs.y += (total_mass - legs_mass) * G

	# 3) controle de CoM (força virtual horizontal no CoM, realizada pelas pernas)
	if float(cfg.com_gain) > 0.0:
		var feet_x := (float(ankle_pos["l"].x) + float(ankle_pos["r"].x)) * 0.5 + 0.05
		var follow := float(cfg.push_dist) * push_s if bool(cfg.com_follow) else 0.0
		var c_ref := Vector3(feet_x + float(cfg.com_offset) + follow, com.y, 0.0)
		var fc := float(cfg.com_gain) * (c_ref - com) - float(cfg.com_damp) * com_v
		f_legs += Vector3(fc.x, 0.0, fc.z)

	for side in ["l", "r"]:
		_jt(chain_legs[side], com, f_legs * 0.5, tau)

	# 4) feedforward de empurrão (interno: chão -> pernas -> coluna -> braços -> carga)
	var k_ff := float(cfg.ff_load_k) if float(cfg.ff_load_k) > 0.0 else float(cfg.load_k)
	var ff := float(cfg.ff_frac) * float(cfg.target_disp) * k_ff * push_s
	m["ff_now"] = ff
	if ff > 0.0:
		var torso: RigidBody3D = bodies["torso"]
		var sh_mid := torso.to_global(Vector3(0, SHOULDER_ABOVE_PELVIS - 0.32, 0))
		for side in ["l", "r"]:
			_jt(chain_legs_spine[side], sh_mid, Vector3(ff * 0.5, 0, 0), tau)
			if bool(cfg.ff_arms):
				var tip := (bodies["farm_" + side] as RigidBody3D).to_global(Vector3(ARM_SEG * 0.5, 0, 0))
				_jt(chain_arm[side], tip, Vector3(ff * 0.5, 0, 0), tau)
	# R11(c): descarrega a tangencial da mão — força virtual na mão na direção do atrito medido NA mão,
	# para o braço deixar de exigir do contato a componente vertical/lateral (interna, base no tronco).
	if float(cfg.hand_tan_gain) > 0.0 and t >= float(cfg.t_settle):
		for side in ["l", "r"]:
			var tip2 := (bodies["farm_" + side] as RigidBody3D).to_global(Vector3(ARM_SEG * 0.5, 0, 0))
			var fv: Vector2 = (hand_ft_f[side] as Vector2) * float(cfg.hand_tan_gain)
			_jt(chain_arm[side], tip2, Vector3(0.0, fv.x, fv.y), tau)

	# 5) limite de torque + aplicação ação/reação
	var sat := 0
	for j in n:
		var J := joints[j]
		var tc := tau[j]
		var lim := float(J["tl"])
		J["sat"] = false
		if lim > 0.0 and tc.length() > lim:
			tc = tc.normalized() * lim
			J["sat"] = true
			sat += 1
		(J["cb"] as RigidBody3D).apply_torque(tc)
		(J["pb"] as RigidBody3D).apply_torque(-tc)
	m["sat_now"] = float(sat) / float(n)

	# 6) externos: torque de raiz e acoplamento linear
	var pel: RigidBody3D = bodies["pelvis"]
	var qt := Quaternion(Z_AXIS, pitch_t)
	var er := rotvec(qt * pel.global_transform.basis.get_rotation_quaternion().inverse())
	# Forma SPD (como nas juntas): o PD explícito com c_root=60 sobre a inércia
	# pequena da pelve (I~0,055) é instável a dt=1/120 (kd*dt/I ~ 9 >> 2).
	var i_pelvis := 10.0 * (0.2 * 0.2 + 0.16 * 0.16) / 12.0
	var tau_root := (float(cfg.k_root) * (er - dt * pel.angular_velocity)
		- float(cfg.c_root) * pel.angular_velocity) / (1.0 + float(cfg.c_root) * dt / i_pelvis)
	pel.apply_torque(tau_root)

	var share := clampf(float(cfg.lin_torso_share), 0.0, 1.0)
	var pel_f := _lin_force(pelvis_t - pel.global_position, pelvis_v - pel.linear_velocity)
	pel.apply_central_force(pel_f * (1.0 - share))
	var f_cpl := pel_f.x * (1.0 - share)
	if share > 0.0:
		var torso: RigidBody3D = bodies["torso"]
		var tt := pelvis_t + Basis(Z_AXIS, pitch_t) * Vector3(0, 0.32, 0)
		var tf := _lin_force(tt - torso.global_position, pelvis_v - torso.linear_velocity) * share
		torso.apply_central_force(tf)
		f_cpl += tf.x
	m["f_cpl_now"] = f_cpl


func _lin_force(e: Vector3, ev: Vector3) -> Vector3:
	var k := float(cfg.k_lin)
	var c := float(cfg.c_lin)
	if bool(cfg.lin_spd):
		var m_eff := 36.0
		return (k * (e + dt * ev) + c * ev) / (1.0 + c * dt / m_eff)
	return k * e + c * ev


func _apply_load_force() -> void:
	var x := load_body.global_position.x - load_rest_x
	var f_res := float(cfg.load_k) * x + float(cfg.load_c) * load_body.linear_velocity.x
	load_body.apply_central_force(Vector3(-f_res, 0, 0))
	m["f_load_now"] = f_res


# ------------------------------------------------------------------ métricas

func _init_metrics() -> void:
	m = {
		"exploded": false, "max_sep": 0.0, "max_speed": 0.0, "slip_max": 0.0,
		"n": 0, "disp_sum": 0.0, "v2_sum": 0.0, "perr_sum": 0.0, "jerr_sum": 0.0,
		"w_max": 0.0, "sat_sum": 0.0, "ctrl_us_sum": 0.0, "ctrl_us_max": 0.0,
		"phys_ms_sum": 0.0, "frames": 0, "sat_now": 0.0, "disp_max": 0.0,
		"cap_sag_capped_steps": 0, "cap_sag_total_steps": 0,
		"cap_sag_ratio_sum": 0.0, "cap_sag_unique": {}, "cap_sag_by_joint": {},
		"f_cpl_now": 0.0, "f_load_now": 0.0, "f_cpl_sum": 0.0, "f_load_sum": 0.0,
		"w_max_body": "", "slip_body": "", "slip_settle": 0.0, "tilt_max": 0.0,
		"slip_now": 0.0, "slip_ramp_end": -1.0,
		"slip_push_l": 0.0, "slip_push_r": 0.0, "slip_settle_l": 0.0, "slip_settle_r": 0.0,
		"fn_sum_l": 0.0, "fn_sum_r": 0.0, "ft_sum_l": 0.0, "ft_sum_r": 0.0,
		"util_sum_l": 0.0, "util_sum_r": 0.0, "util_max_l": 0.0, "util_max_r": 0.0, "util_n": 0,
		"anc_sum_l": 0.0, "anc_sum_r": 0.0, "anc_capped": 0, "anc_steps": 0,
		"audit_max_l": 0.0, "audit_max_r": 0.0, "audit_viol": 0, "audit_steps": 0,
		"sum_ft_x": 0.0, "yaw_max": 0.0, "pel_z_max": 0.0,
		"audit_tot_sum": 0.0, "audit_tot_max": 0.0,
		"audit_mod_max": 0.0, "contact_us_sum": 0.0, "anchor_us_sum": 0.0,
		"sft_x_signed_sum": 0.0, "g_signed_sum": 0.0, "diag": [], "ff_now": 0.0,
		"slip_now_l": 0.0, "slip_now_r": 0.0, "samples": [], "next_sample": -1.0,
	}


func _metrics(ctrl_us: float) -> void:
	var disp := load_body.global_position.x - load_rest_x
	m["frames"] = int(m["frames"]) + 1
	m["ctrl_us_sum"] = float(m["ctrl_us_sum"]) + ctrl_us
	m["ctrl_us_max"] = maxf(float(m["ctrl_us_max"]), ctrl_us)
	var phys_ms := Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0
	m["phys_ms_sum"] = float(m["phys_ms_sum"]) + phys_ms
	m["disp_max"] = maxf(float(m["disp_max"]), disp)

	var vmax := 0.0
	var wmax := 0.0
	var wmax_name := ""
	for bn in bodies.keys():
		var rb: RigidBody3D = bodies[bn]
		if not rb.global_position.is_finite() or not rb.linear_velocity.is_finite():
			m["exploded"] = true
			continue
		vmax = maxf(vmax, rb.linear_velocity.length())
		var wl := rb.angular_velocity.length()
		if wl > wmax:
			wmax = wl
			wmax_name = String(bn)
	m["max_speed"] = maxf(float(m["max_speed"]), vmax)
	if vmax > float(cfg.explode_speed):
		m["exploded"] = true
	var sep := 0.0
	var jerr := 0.0
	for J in joints:
		var pa: RigidBody3D = J["pb"]
		var ch: RigidBody3D = J["cb"]
		sep = maxf(sep, (pa.to_global(J["anchor_p"]) - ch.to_global(J["anchor_c"])).length())
		jerr += float(J["err"])
	jerr /= float(joints.size())
	m["max_sep"] = maxf(float(m["max_sep"]), sep)
	if sep > float(cfg.explode_sep):
		m["exploded"] = true

	# R3: deslizamento durante a acomodação (0,5 s -> t_settle), separado do empurrão
	if t >= 0.5 and t < float(cfg.t_settle):
		for side in ["l", "r"]:
			var fp0 := (bodies["foot_" + side] as RigidBody3D).global_position
			var key: String = "ref0_" + side
			if not feet_ref.has(key):
				feet_ref[key] = fp0
			var d0: Vector3 = fp0 - (feet_ref[key] as Vector3)
			var s0 := Vector2(d0.x, d0.z).length()
			m["slip_settle"] = maxf(float(m["slip_settle"]), s0)
			m["slip_settle_" + side] = maxf(float(m["slip_settle_" + side]), s0)
	var slip := 0.0
	if t >= float(cfg.t_settle):
		for side in ["l", "r"]:
			var fp := (bodies["foot_" + side] as RigidBody3D).global_position
			if not feet_ref.has(side):  # referência do empurrão
				feet_ref[side] = fp
			var d: Vector3 = fp - (feet_ref[side] as Vector3)
			var sl := Vector2(d.x, d.z).length()
			m["slip_push_" + side] = maxf(float(m["slip_push_" + side]), sl)
			m["slip_now_" + side] = sl
			if sl > slip:
				slip = sl
				if sl > float(m["slip_max"]):
					m["slip_body"] = "foot_" + side
		m["slip_max"] = maxf(float(m["slip_max"]), slip)
		m["slip_now"] = slip
		if float(m["slip_ramp_end"]) < 0.0 and t >= float(cfg.t_settle) + float(cfg.push_ramp):
			m["slip_ramp_end"] = slip
		# R8: série temporal (t após t_settle, desliz. atual E/D em mm, deslocamento da carga em m)
		if float(m["next_sample"]) < 0.0:
			m["next_sample"] = float(cfg.t_settle)
		if t >= float(m["next_sample"]):
			(m["samples"] as Array).append([t - float(cfg.t_settle), float(m["slip_now_l"]) * 1000.0,
				float(m["slip_now_r"]) * 1000.0, load_body.global_position.x - load_rest_x])
			m["next_sample"] = float(m["next_sample"]) + float(cfg.sample_every)
			if bool(cfg.diag):
				(m["diag"] as Array).append(_diag_sample(t - float(cfg.t_settle)))
				_reset_dacc()
		if bool(cfg.diag):
			_diag_accumulate()
		for side in ["l", "r"]:
			var up := (bodies["foot_" + side] as RigidBody3D).global_transform.basis.y.normalized()
			m["tilt_max"] = maxf(float(m["tilt_max"]), rad_to_deg(acos(clampf(up.y, -1.0, 1.0))))
		var pel: RigidBody3D = bodies["pelvis"]
		var bx := pel.global_transform.basis.x
		m["yaw_max"] = maxf(float(m["yaw_max"]), absf(rad_to_deg(atan2(-bx.z, bx.x))))
		m["pel_z_max"] = maxf(float(m["pel_z_max"]), absf(pel.global_position.z))

	var perr := (pelvis_t - (bodies["pelvis"] as RigidBody3D).global_position).length()
	if t >= float(cfg.t_total) - float(cfg.win):
		m["n"] = int(m["n"]) + 1
		m["disp_sum"] = float(m["disp_sum"]) + disp
		m["v2_sum"] = float(m["v2_sum"]) + load_body.linear_velocity.x * load_body.linear_velocity.x
		m["perr_sum"] = float(m["perr_sum"]) + perr
		m["jerr_sum"] = float(m["jerr_sum"]) + jerr
		if wmax > float(m["w_max"]):
			m["w_max"] = wmax
			m["w_max_body"] = wmax_name
		m["sat_sum"] = float(m["sat_sum"]) + float(m["sat_now"])
		m["f_cpl_sum"] = float(m["f_cpl_sum"]) + float(m["f_cpl_now"])
		m["f_load_sum"] = float(m["f_load_sum"]) + float(m["f_load_now"])
		var mu_w := mu_eff()
		m["util_n"] = int(m["util_n"]) + 1
		var sft := Vector2.ZERO
		for side in ["l", "r"]:
			var fn := float(foot_fn[side])
			var ftv: Vector2 = foot_ft[side]
			sft += ftv + (anchor_vec_prev[side] as Vector2)
			m["fn_sum_" + side] = float(m["fn_sum_" + side]) + fn
			m["ft_sum_" + side] = float(m["ft_sum_" + side]) + ftv.length()
			m["anc_sum_" + side] = float(m["anc_sum_" + side]) + float(anchor_prev[side])
			var u := 0.0 if fn < 1.0 else ftv.length() / (mu_w * fn)
			m["util_sum_" + side] = float(m["util_sum_" + side]) + u
			m["util_max_" + side] = maxf(float(m["util_max_" + side]), u)
		m["sum_ft_x"] = float(m["sum_ft_x"]) + absf(sft.x)
		# R9: sondagem de sinal — atrito relatado (só motor, com sinal) × força do chão exigida pela estática
		m["sft_x_signed_sum"] = float(m["sft_x_signed_sum"]) + (foot_ft["l"] as Vector2).x + (foot_ft["r"] as Vector2).x
		m["g_signed_sum"] = float(m["g_signed_sum"]) + float(m["f_load_now"]) - float(m["f_cpl_now"])
		# Auditoria independente do relato tangencial do motor: pela estática, a força horizontal
		# total do chão ≈ F_carga − F_cpl. Ela precisa caber em μ·(Fn_E + Fn_D).
		var fn_tot := float(foot_fn["l"]) + float(foot_fn["r"])
		var need := absf(float(m["f_load_now"]) - float(m["f_cpl_now"]))
		var at := 1.0e9 if fn_tot < 1.0 else need / (mu_w * fn_tot)
		m["audit_tot_sum"] = float(m["audit_tot_sum"]) + at
		m["audit_tot_max"] = maxf(float(m["audit_tot_max"]), at)

	# leituras ao vivo (média exponencial ~0,25 s)
	var a := clampf(dt / 0.25, 0.0, 1.0)
	live["t"] = t
	live["disp"] = lerpf(float(live.get("disp", disp)), disp, a)
	live["slip"] = float(m["slip_max"])
	live["perr"] = lerpf(float(live.get("perr", perr)), perr, a)
	live["jerr"] = lerpf(float(live.get("jerr", jerr)), jerr, a)
	live["ctrl_ms"] = lerpf(float(live.get("ctrl_ms", ctrl_us / 1000.0)), ctrl_us / 1000.0, a)
	live["phys_ms"] = lerpf(float(live.get("phys_ms", phys_ms)), phys_ms, a)
	live["sat"] = lerpf(float(live.get("sat", 0.0)), float(m["sat_now"]), a)
	live["wmax"] = wmax
	live["exploded"] = m["exploded"]


func _kp_ratio(jname: String) -> float:
	var by_joint: Dictionary = m["cap_sag_by_joint"]
	if not by_joint.has(jname):
		return 1.0
	var rec: Array = by_joint[jname]
	return float(rec[2]) / maxf(float(rec[1]), 1.0)


func mu_eff() -> float:
	## Regra de combinação do GodotPhysics: se o pé é rough, vale o atrito do pé;
	## senão vale o menor dos dois (o chão não é rough neste sandbox).
	if bool(cfg.foot_rough):
		return float(cfg.foot_friction)
	return minf(float(cfg.foot_friction), float(cfg.floor_friction))


func _read_foot_contacts() -> void:
	## Lê os impulsos de contato pé-chão do último passo resolvido (contact_monitor ligado).
	## Fn = |impulso_y|/dt; Ft = |(impulso_x, impulso_z)|/dt somado por pé (vetorial).
	for side in ["l", "r"]:
		var foot: RigidBody3D = bodies["foot_" + side]
		var st := PhysicsServer3D.body_get_direct_state(foot.get_rid())
		var fn := 0.0
		var ft := Vector2.ZERO
		if st:
			for i in st.get_contact_count():
				if st.get_contact_collider_object(i) != floor_body:
					continue
				var imp := st.get_contact_impulse(i)
				fn += absf(imp.y)
				ft += Vector2(imp.x, imp.z)
				foot_probe["sum"] = float(foot_probe["sum"]) + imp.y / dt
				foot_probe["n"] = int(foot_probe["n"]) + 1
		foot_fn[side] = fn / dt
		foot_ft[side] = ft / dt
		foot_ft_raw[side] = ft / dt
		if int(foot_probe["sign"]) == 0 and int(foot_probe["n"]) >= 240:
			foot_probe["sign"] = 1 if float(foot_probe["sum"]) > 0.0 else -1   # relato = força SOBRE o pé → +1


func _fn_min(side: String) -> float:
	var h: Array = fn_hist[side]
	if h.is_empty():
		return 0.0
	return float(h.min())


func _total_tangential(side: String, fa: Vector2) -> float:
	## Força tangencial total do chão sobre o pé = atrito do motor + âncora.
	## Com o sinal do relato conhecido (ft_sign = ±1), soma vetorial; senão, pior caso (soma de módulos).
	var ft: Vector2 = foot_ft[side]
	var sg := int(cfg.ft_sign)
	if sg == 0:
		return ft.length() + fa.length()
	return (ft * float(sg) + fa).length()


func _audit_anchor() -> void:
	## JUIZ (R9): pareia a âncora aplicada no passo anterior com os impulsos medidos NESSE MESMO passo.
	## razão = |s·Ft_motor + F_âncora| / (μ·Fn medido no passo). > 1 = violação de Coulomb.
	## Também registra a razão por soma de módulos (critério do R7), só para comparação.
	if float(cfg.anchor_k) <= 0.0 or t < float(cfg.t_settle) + dt:
		return
	var mu := mu_eff()
	m["audit_steps"] = int(m["audit_steps"]) + 1
	for side in ["l", "r"]:
		var fa: Vector2 = anchor_vec_prev[side]
		if fa.length() <= 0.0:
			continue
		var cap := mu * float(foot_fn[side])
		var ratio := 1.0e9 if cap <= 1e-6 else _total_tangential(side, fa) / cap
		var ratio_mod := 1.0e9 if cap <= 1e-6 else ((foot_ft[side] as Vector2).length() + fa.length()) / cap
		m["audit_max_" + side] = maxf(float(m["audit_max_" + side]), ratio)
		m["audit_mod_max"] = maxf(float(m["audit_mod_max"]), ratio_mod)
		if ratio > 1.0:
			m["audit_viol"] = int(m["audit_viol"]) + 1


func _apply_anchor() -> void:
	## Âncora de atrito estático v2 (R9) — força EXTERNA do chão sobre o pé, hipótese declarada.
	## Desejada: mola+amortecedor para a posição XZ do pé no início do empurrão.
	## Limite: maior λ ∈ [0,1] tal que |s·Ft_motor + λ·F_desejada| ≤ safety·μ·Fn_min,
	## com Fn_min = mínimo de Fn nos últimos N passos (protege contra queda de Fn entre passos).
	for side in ["l", "r"]:
		var h: Array = fn_hist[side]
		h.append(float(foot_fn[side]))
		while h.size() > maxi(int(cfg.anchor_fn_window), 1):
			h.pop_front()
		anchor_prev[side] = 0.0
		anchor_vec_prev[side] = Vector2.ZERO
	if float(cfg.anchor_k) <= 0.0 or t < float(cfg.t_settle):
		return
	var mu := mu_eff()
	var sg := int(cfg.ft_sign)
	for side in ["l", "r"]:
		var foot: RigidBody3D = bodies["foot_" + side]
		var p := Vector2(foot.global_position.x, foot.global_position.z)
		if not anchor_pos.has(side):
			anchor_pos[side] = p
		var v := Vector2(foot.linear_velocity.x, foot.linear_velocity.z)
		var fd := -float(cfg.anchor_k) * (p - (anchor_pos[side] as Vector2)) - float(cfg.anchor_c) * v
		var r_cap := float(cfg.anchor_safety) * mu * _fn_min(side)
		var ft: Vector2 = foot_ft[side]
		var lam := 1.0
		m["anc_steps"] = int(m["anc_steps"]) + 1
		if sg == 0:
			# pior caso: |Ft| + λ|Fd| ≤ R
			var room := r_cap - ft.length()
			lam = 0.0 if room <= 0.0 or fd.length() <= 1e-9 else minf(1.0, room / fd.length())
		else:
			var f0 := ft * float(sg)
			var a := fd.length_squared()
			var c := f0.length_squared() - r_cap * r_cap
			if a <= 1e-12:
				lam = 0.0
			elif c > 0.0:
				lam = 0.0          # o motor já usa todo o orçamento: sem âncora
			else:
				var b := 2.0 * f0.dot(fd)
				var disc := b * b - 4.0 * a * c
				lam = clampf((-b + sqrt(maxf(disc, 0.0))) / (2.0 * a), 0.0, 1.0)
		if lam < 1.0:
			m["anc_capped"] = int(m["anc_capped"]) + 1
		var f := fd * lam
		foot.apply_central_force(Vector3(f.x, 0.0, f.y))
		anchor_prev[side] = f.length()
		anchor_vec_prev[side] = f


func _read_hand_contacts() -> void:
	## R10: contato mão(antebraço)-carga. Normal = |impulso_x| (a face é normal a X); tangencial = |(y, z)|.
	for side in ["l", "r"]:
		var fa: RigidBody3D = bodies["farm_" + side]
		var st := PhysicsServer3D.body_get_direct_state(fa.get_rid())
		var fn := 0.0
		var ft := Vector2.ZERO
		if st:
			for i in st.get_contact_count():
				if st.get_contact_collider_object(i) != load_body:
					continue
				var imp := st.get_contact_impulse(i)
				fn += absf(imp.x)
				ft += Vector2(imp.y, imp.z)
		hand_fn[side] = fn / dt
		hand_ft[side] = ft.length() / dt
		hand_ft_raw[side] = ft / dt
		# R12: sondagem no próprio caso — a força da carga SOBRE a mão aponta para −X.
		# Se o impulso normal relatado (com sinal) for negativo, o relato é a força sobre a mão (sinal +1).
		if fn > 0.0:
			var raw_x := 0.0
			for i in st.get_contact_count():
				if st.get_contact_collider_object(i) == load_body:
					raw_x += st.get_contact_impulse(i).x
			hand_probe["sum"] = float(hand_probe["sum"]) + raw_x / dt
			hand_probe["n"] = int(hand_probe["n"]) + 1
			if int(hand_probe["sign"]) == 0 and int(hand_probe["n"]) >= 240:
				var mean_x := float(hand_probe["sum"]) / float(hand_probe["n"])
				hand_probe["sign"] = 1 if mean_x < 0.0 else -1
		var sg := int(cfg.hand_ft_sign)
		if sg == 0:
			sg = int(hand_probe["sign"])   # 0 enquanto a sondagem não fecha → descarga inativa
		hand_ft_vec[side] = ft / dt * float(sg)
		var a := clampf(dt / maxf(float(cfg.hand_tan_tau), dt), 0.0, 1.0)
		hand_ft_f[side] = (hand_ft_f[side] as Vector2).lerp(hand_ft_vec[side] as Vector2, a)


func _grip_limit(side: String, fn: float) -> float:
	if String(cfg.grip_mode) == "mu":
		return clampf(float(cfg.grip_mu) * fn, float(cfg.grip_floor), float(cfg.grip_ceiling))
	return float(cfg.grip_limit)


func _apply_grip() -> void:
	## R12 — grip auditável: mola+amortecedor TANGENCIAL (y, z) entre a ponta da mão e o ponto de pega na
	## face da carga. Só age com contato (não puxa a carga na normal). Ruptura no estilo breakForce:
	## se a força exigida passar do limite declarado, a pega rompe de vez (força zero a partir dali).
	if String(cfg.grip_mode) == "" or t < float(cfg.t_settle):
		return
	for side in ["l", "r"]:
		if not grip.has(side):
			grip[side] = {"engaged": false, "broken": false, "released": false, "p0": Vector2.ZERO, "nocontact": 0,
				"f_prev": Vector2.ZERO, "lim_prev": 0.0, "break_t": -1.0, "break_disp": 0.0, "demand_at_break": 0.0,
				"f_sum": 0.0, "n": 0, "near": 0, "viol": 0, "audit_n": 0, "audit_max": 0.0, "f_max": 0.0}
		var g: Dictionary = grip[side]
		var fa: RigidBody3D = bodies["farm_" + side]
		var tip := fa.to_global(Vector3(ARM_SEG * 0.5, 0, 0))
		var fn := float(hand_fn[side])
		# --- juiz: a força aplicada no passo anterior × o limite medido NESSE MESMO passo
		var fp: Vector2 = g.f_prev
		if fp.length() > 0.0:
			var lim_now := _grip_limit(side, fn)
			var ratio := 1.0e9 if lim_now <= 1e-6 else fp.length() / lim_now
			g["audit_n"] = int(g.audit_n) + 1
			g["audit_max"] = maxf(float(g.audit_max), ratio)
			if ratio > 1.0:
				g["viol"] = int(g.viol) + 1
		g["f_prev"] = Vector2.ZERO
		if bool(g.broken) or bool(g.released):
			continue
		if not bool(g.engaged):
			if fn > float(cfg.grip_engage_fn):
				g["engaged"] = true
				g["p0"] = Vector2(tip.y, tip.z)
			continue
		if fn <= 1.0:
			g["nocontact"] = int(g.nocontact) + 1
			if int(g.nocontact) >= int(cfg.grip_release_steps):
				g["released"] = true
			continue
		g["nocontact"] = 0
		var r := tip - fa.global_position
		var vtip := fa.linear_velocity + fa.angular_velocity.cross(r)
		var p := Vector2(tip.y, tip.z)
		var demand := -float(cfg.grip_k) * (p - (g.p0 as Vector2)) - float(cfg.grip_c) * Vector2(vtip.y, vtip.z)
		var lim := _grip_limit(side, fn)
		if demand.length() > lim:
			g["broken"] = true
			g["break_t"] = t - float(cfg.t_settle)
			g["break_disp"] = load_body.global_position.x - load_rest_x
			g["demand_at_break"] = demand.length()
			continue
		if demand.length() >= 0.9 * lim:
			g["near"] = int(g.near) + 1
		fa.apply_force(Vector3(0.0, demand.x, demand.y), r)
		load_body.apply_central_force(Vector3(0.0, -demand.x, -demand.y))   # carga travada em y/z: reação absorvida
		g["f_prev"] = demand
		g["f_sum"] = float(g.f_sum) + demand.length()
		g["n"] = int(g.n) + 1
		g["f_max"] = maxf(float(g.f_max), demand.length())


func _apply_foot_grip() -> void:
	## R13 — pega de pé declarada: mola+amortecedor TANGENCIAL (x, z) do chão sobre o pé, para a posição que o pé
	## tinha no início do empurrão, aplicada no centro da sola. Só com contato. Ruptura permanente se a força
	## exigida passar do limite declarado (semântica breakForce). Premissa física: solado com cravos.
	if float(cfg.fgrip_limit) <= 0.0 or t < float(cfg.t_settle):
		return
	var lim := float(cfg.fgrip_limit)
	for side in ["l", "r"]:
		if not fgrip.has(side):
			fgrip[side] = {"engaged": false, "broken": false, "released": false, "p0": Vector2.ZERO, "nocontact": 0,
				"f_prev": Vector2.ZERO, "break_t": -1.0, "break_disp": 0.0, "break_slip_mm": 0.0, "demand_at_break": 0.0,
				"f_sum": 0.0, "n": 0, "near": 0, "f_max": 0.0, "viol": 0, "audit_n": 0, "audit_max": 0.0,
				"defl_mm": 0.0, "defl_max_mm": 0.0, "f_end": 0.0}
		var g: Dictionary = fgrip[side]
		var foot: RigidBody3D = bodies["foot_" + side]
		var fn := float(foot_fn[side])
		var fp: Vector2 = g["f_prev"]
		if fp.length() > 0.0:
			g["audit_n"] = int(g["audit_n"]) + 1
			g["audit_max"] = maxf(float(g["audit_max"]), fp.length() / lim)
			if fp.length() > lim:
				g["viol"] = int(g["viol"]) + 1
		g["f_prev"] = Vector2.ZERO
		if bool(g["broken"]) or bool(g["released"]):
			continue
		if not bool(g["engaged"]):
			if fn > 1.0:
				g["engaged"] = true
				g["p0"] = Vector2(foot.global_position.x, foot.global_position.z)
			continue
		if fn <= 1.0:
			g["nocontact"] = int(g["nocontact"]) + 1
			if int(g["nocontact"]) >= int(cfg.grip_release_steps):
				g["released"] = true
			continue
		g["nocontact"] = 0
		var r := foot.global_transform.basis * Vector3(0.0, -0.035, 0.0)
		var v := foot.linear_velocity + foot.angular_velocity.cross(r)
		var p := Vector2(foot.global_position.x, foot.global_position.z)
		var e := p - (g["p0"] as Vector2)
		var vv := Vector2(v.x, v.z)
		g["defl_mm"] = e.length() * 1000.0
		g["defl_max_mm"] = maxf(float(g["defl_max_mm"]), e.length() * 1000.0)
		var demand := -float(cfg.fgrip_k) * e - float(cfg.fgrip_c) * vv
		if bool(cfg.fgrip_implicit):
			demand = (-float(cfg.fgrip_k) * (e + dt * vv) - float(cfg.fgrip_c) * vv) / (1.0 + float(cfg.fgrip_c) * dt / float(cfg.fgrip_meff))
		if demand.length() > lim:
			g["broken"] = true
			g["break_t"] = t - float(cfg.t_settle)
			g["break_disp"] = load_body.global_position.x - load_rest_x
			g["break_slip_mm"] = (p - (g["p0"] as Vector2)).length() * 1000.0
			g["demand_at_break"] = demand.length()
			continue
		if demand.length() >= 0.9 * lim:
			g["near"] = int(g["near"]) + 1
		foot.apply_force(Vector3(demand.x, 0.0, demand.y), r)
		g["f_prev"] = demand
		g["f_sum"] = float(g["f_sum"]) + demand.length()
		g["n"] = int(g["n"]) + 1
		g["f_max"] = maxf(float(g["f_max"]), demand.length())
		g["f_end"] = demand.length()


func _audit_contacts() -> void:
	## R13 — regra pré-registrada: em cada contato com pega, |tangencial do motor + pega| ≤ capacidade declarada
	## da pega + μ·Fn, com a pega aplicada no passo anterior e os impulsos medidos NESSE MESMO passo.
	## Sinal do relato: sondado no próprio caso (normal da mão / do pé). Antes da sondagem fechar: pior caso (módulos).
	var mu_h := 1.0
	if float(cfg.hand_friction) > 0.0:
		mu_h = float(cfg.hand_friction) if bool(cfg.hand_rough) else minf(float(cfg.hand_friction), 1.0)
	var mu_f := mu_eff()
	var items: Array = []
	for side in ["l", "r"]:
		if grip.has(side):
			items.append(["mao_" + side, grip[side]["f_prev"], hand_ft_raw[side], int(hand_probe["sign"]),
				float(cfg.grip_limit) if String(cfg.grip_mode) == "fixed" else _grip_limit(side, float(hand_fn[side])), mu_h * float(hand_fn[side])])
		if fgrip.has(side):
			items.append(["pe_" + side, fgrip[side]["f_prev"], foot_ft_raw[side], int(foot_probe["sign"]),
				float(cfg.fgrip_limit), mu_f * float(foot_fn[side])])
	for it in items:
		var fg: Vector2 = it[1]
		if fg.length() <= 0.0:
			continue
		var key: String = it[0]
		if not caudit.has(key):
			caudit[key] = {"n": 0, "viol": 0, "max": 0.0, "worst_case_steps": 0}
		var a: Dictionary = caudit[key]
		var raw: Vector2 = it[2]
		var sg: int = it[3]
		var total := 0.0
		if sg == 0:
			total = raw.length() + fg.length()
			a["worst_case_steps"] = int(a["worst_case_steps"]) + 1
		else:
			total = (raw * float(sg) + fg).length()
		var cap := float(it[4]) + float(it[5])
		var ratio := 1.0e9 if cap <= 1e-6 else total / cap
		a["n"] = int(a["n"]) + 1
		a["max"] = maxf(float(a["max"]), ratio)
		if ratio > 1.0:
			a["viol"] = int(a["viol"]) + 1


func fgrip_summary() -> Dictionary:
	var out := {}
	for side in ["l", "r"]:
		if not fgrip.has(side):
			continue
		var g: Dictionary = fgrip[side]
		var steps_push := maxf((t - float(cfg.t_settle)) / dt, 1.0)
		out[side] = {
			"engaged": g["engaged"], "broken": g["broken"], "released": g["released"], "break_t": g["break_t"],
			"break_disp": g["break_disp"], "break_slip_mm": g["break_slip_mm"], "demand_at_break": g["demand_at_break"],
			"f_mean": float(g["f_sum"]) / maxf(float(g["n"]), 1.0), "f_max": g["f_max"],
			"active_frac": float(g["n"]) / steps_push, "near_frac": float(g["near"]) / maxf(float(g["n"]), 1.0),
			"viol": g["viol"], "audit_n": g["audit_n"], "audit_max": g["audit_max"],
			"defl_end_mm": g["defl_mm"], "defl_max_mm": g["defl_max_mm"], "f_end": g["f_end"],
		}
	return out


func grip_summary() -> Dictionary:
	var out := {}
	for side in ["l", "r"]:
		if not grip.has(side):
			continue
		var g: Dictionary = grip[side]
		var steps_push := maxf((t - float(cfg.t_settle)) / dt, 1.0)
		out[side] = {
			"engaged": g.engaged, "broken": g.broken, "released": g.released, "break_t": g.break_t,
			"break_disp": g.break_disp, "demand_at_break": g.demand_at_break,
			"f_mean": float(g.f_sum) / maxf(float(g.n), 1.0), "f_max": g.f_max,
			"active_frac": float(g.n) / steps_push, "near_frac": float(g.near) / maxf(float(g.n), 1.0),
			"viol": g.viol, "audit_n": g.audit_n, "audit_max": g.audit_max,
		}
	return out


func _reset_dacc() -> void:
	dacc = {"n": 0, "f_cpl": 0.0, "f_load": 0.0, "ff": 0.0, "hfn_l": 0.0, "hfn_r": 0.0, "hft_l": 0.0, "hft_r": 0.0,
		"ffn_l": 0.0, "ffn_r": 0.0, "fft_l": 0.0, "fft_r": 0.0}


func _diag_accumulate() -> void:
	dacc["n"] = int(dacc["n"]) + 1
	dacc["f_cpl"] = float(dacc["f_cpl"]) + float(m.get("f_cpl_now", 0.0))
	dacc["f_load"] = float(dacc["f_load"]) + float(m.get("f_load_now", 0.0))
	dacc["ff"] = float(dacc["ff"]) + float(m.get("ff_now", 0.0))
	for side in ["l", "r"]:
		dacc["hfn_" + side] = float(dacc["hfn_" + side]) + float(hand_fn[side])
		dacc["hft_" + side] = float(dacc["hft_" + side]) + float(hand_ft[side])
		dacc["ffn_" + side] = float(dacc["ffn_" + side]) + float(foot_fn[side])
		dacc["fft_" + side] = float(dacc["fft_" + side]) + (foot_ft[side] as Vector2).length()


func _diag_sample(t_rel: float) -> Dictionary:
	## R10: fotografia do estado. Decomposição telescópica em X (exata):
	## face_x = pés + (pelve − pés) + (ombros − pelve) + (mãos − ombros) + (face − mãos)
	var n := maxf(float(dacc["n"]), 1.0)
	var fl: RigidBody3D = bodies["foot_l"]
	var fr: RigidBody3D = bodies["foot_r"]
	var pel: RigidBody3D = bodies["pelvis"]
	var tor: RigidBody3D = bodies["torso"]
	var feet_x := (fl.global_position.x + fr.global_position.x) * 0.5
	var sh_l: Vector3 = tor.to_global(joints[jidx["shoulder_l"]]["anchor_p"])
	var sh_r: Vector3 = tor.to_global(joints[jidx["shoulder_r"]]["anchor_p"])
	var sh_x := (sh_l.x + sh_r.x) * 0.5
	var tip_l := (bodies["farm_l"] as RigidBody3D).to_global(Vector3(ARM_SEG * 0.5, 0, 0))
	var tip_r := (bodies["farm_r"] as RigidBody3D).to_global(Vector3(ARM_SEG * 0.5, 0, 0))
	var tip_x := (tip_l.x + tip_r.x) * 0.5
	var face_x := load_body.global_position.x - 0.2
	var lp := load_body.global_position
	var jd: Dictionary = {}
	for J in joints:
		var pa: RigidBody3D = J["pb"]
		var ch: RigidBody3D = J["cb"]
		var rel := (pa.global_transform.basis.inverse() * ch.global_transform.basis).get_rotation_quaternion()
		var dev := rotvec(rel * (J["q_spawn"] as Quaternion).inverse())   # no frame do pai
		var trk := _joint_error(J)                                          # erro vs alvo (mundo)
		jd[J["name"]] = {
			"track_z_deg": rad_to_deg(trk.z),
			"track_deg": rad_to_deg(trk.length()),
			"spawn_z_deg": rad_to_deg(dev.z),
			"offaxis_deg": rad_to_deg(Vector2(dev.x, dev.y).length()),
			"rigid": bool(J["rigid"]),
			"hinge": bool(cfg.hinge_lock) and (String(J["name"]).begins_with("ankle") or String(J["name"]).begins_with("knee") or String(J["name"]).begins_with("elbow")),
		}
	return {
		"t": t_rel,
		"disp": lp.x - load_rest_x,
		"c_foot": feet_x, "c_legs": pel.global_position.x - feet_x, "c_spine": sh_x - pel.global_position.x,
		"c_arm": tip_x - sh_x, "c_contact": face_x - tip_x, "face_x": face_x,
		"foot_l_x": fl.global_position.x, "foot_r_x": fr.global_position.x,
		"pel_x": pel.global_position.x, "pel_y": pel.global_position.y,
		"tor_x": tor.global_position.x, "tor_y": tor.global_position.y,
		"pel_pitch_deg": rad_to_deg(pel.global_transform.basis.get_euler().z),
		"tor_pitch_deg": rad_to_deg(tor.global_transform.basis.get_euler().z),
		"hand_l_y": tip_l.y - lp.y, "hand_l_z": tip_l.z - lp.z, "hand_r_y": tip_r.y - lp.y, "hand_r_z": tip_r.z - lp.z,
		"f_cpl": float(dacc["f_cpl"]) / n, "f_load": float(dacc["f_load"]) / n, "ff": float(dacc["ff"]) / n,
		"hfn_l": float(dacc["hfn_l"]) / n, "hfn_r": float(dacc["hfn_r"]) / n,
		"hft_l": float(dacc["hft_l"]) / n, "hft_r": float(dacc["hft_r"]) / n,
		"grip_l": (grip["l"].f_prev as Vector2).length() if grip.has("l") else 0.0,
		"grip_r": (grip["r"].f_prev as Vector2).length() if grip.has("r") else 0.0,
		"grip_broken_l": bool(grip["l"].broken) if grip.has("l") else false,
		"grip_broken_r": bool(grip["r"].broken) if grip.has("r") else false,
		"fgrip_l": (fgrip["l"]["f_prev"] as Vector2).length() if fgrip.has("l") else 0.0,
		"fgrip_r": (fgrip["r"]["f_prev"] as Vector2).length() if fgrip.has("r") else 0.0,
		"fgrip_broken_l": bool(fgrip["l"]["broken"]) if fgrip.has("l") else false,
		"fgrip_broken_r": bool(fgrip["r"]["broken"]) if fgrip.has("r") else false,
		"fdefl_l": float(fgrip["l"]["defl_mm"]) if fgrip.has("l") else 0.0,
		"fdefl_r": float(fgrip["r"]["defl_mm"]) if fgrip.has("r") else 0.0,
		"ffn_l": float(dacc["ffn_l"]) / n, "ffn_r": float(dacc["ffn_r"]) / n,
		"fft_l": float(dacc["fft_l"]) / n, "fft_r": float(dacc["fft_r"]) / n,
		"joints": jd,
	}


func reset_slip() -> void:
	feet_ref.clear()
	m["slip_max"] = 0.0


func summary() -> Dictionary:
	var n := maxi(int(m["n"]), 1)
	var frames := maxi(int(m["frames"]), 1)
	var disp := float(m["disp_sum"]) / n
	var v_rms := sqrt(float(m["v2_sum"]) / n)
	var slip_mm := float(m["slip_max"]) * 1000.0
	var jitter := v_rms > float(cfg.jitter_v_rms) or float(m["w_max"]) > float(cfg.jitter_w_max)
	var exploded := bool(m["exploded"])
	var stable := not exploded and not jitter and slip_mm <= float(cfg.slip_tol_mm)
	return {
		"disp": disp,
		"disp_max": float(m["disp_max"]),
		"slip_mm": slip_mm,
		"perr_mm": float(m["perr_sum"]) / n * 1000.0,
		"jerr_deg": rad_to_deg(float(m["jerr_sum"]) / n),
		"v_rms": v_rms,
		"w_max": float(m["w_max"]),
		"sat_pct": float(m["sat_sum"]) / n * 100.0,
		"cap_sag_capped_steps": int(m["cap_sag_capped_steps"]),
		"cap_sag_total_steps": int(m["cap_sag_total_steps"]),
		"cap_sag_frac": float(m["cap_sag_capped_steps"]) / maxf(float(m["cap_sag_total_steps"]), 1.0),
		"cap_sag_unique_count": (m["cap_sag_unique"] as Dictionary).size(),
		"cap_sag_joint_count": joints.size(),
		"cap_sag_mean_kp_ratio": float(m["cap_sag_ratio_sum"]) / maxf(float(m["cap_sag_total_steps"]), 1.0),
		"cap_sag_by_joint": (m["cap_sag_by_joint"] as Dictionary).duplicate(true),
		"max_sep_mm": float(m["max_sep"]) * 1000.0,
		# R2: diagnóstico de jitter e balanço de forças (médias na janela final)
		"jitter_v": v_rms > float(cfg.jitter_v_rms),
		"jitter_w": float(m["w_max"]) > float(cfg.jitter_w_max),
		"w_max_body": String(m["w_max_body"]),
		"slip_body": String(m["slip_body"]),
		"slip_settle_mm": float(m["slip_settle"]) * 1000.0,
		"foot_tilt_deg": float(m["tilt_max"]),
		"solver_iter_read": m_solver_read,
		"mu_eff": mu_eff(),
		"fn_l_N": float(m["fn_sum_l"]) / maxf(float(m["util_n"]), 1.0),
		"fn_r_N": float(m["fn_sum_r"]) / maxf(float(m["util_n"]), 1.0),
		"ft_l_N": float(m["ft_sum_l"]) / maxf(float(m["util_n"]), 1.0),
		"ft_r_N": float(m["ft_sum_r"]) / maxf(float(m["util_n"]), 1.0),
		"util_l": float(m["util_sum_l"]) / maxf(float(m["util_n"]), 1.0),
		"util_r": float(m["util_sum_r"]) / maxf(float(m["util_n"]), 1.0),
		"util_max_l": float(m["util_max_l"]),
		"util_max_r": float(m["util_max_r"]),
		"sum_ft_x_N": float(m["sum_ft_x"]) / maxf(float(m["util_n"]), 1.0),
		"anc_l_N": float(m["anc_sum_l"]) / maxf(float(m["util_n"]), 1.0),
		"anc_r_N": float(m["anc_sum_r"]) / maxf(float(m["util_n"]), 1.0),
		"anc_capped_frac": float(m["anc_capped"]) / maxf(float(m["anc_steps"]), 1.0),
		"audit_max_l": float(m["audit_max_l"]),
		"audit_max_r": float(m["audit_max_r"]),
		"audit_viol": int(m["audit_viol"]),
		"audit_steps": int(m["audit_steps"]),
		"slip_end_l_mm": float(m["slip_now_l"]) * 1000.0,
		"slip_end_r_mm": float(m["slip_now_r"]) * 1000.0,
		"samples": (m["samples"] as Array).duplicate(true),
		"audit_tot_mean": float(m["audit_tot_sum"]) / maxf(float(m["util_n"]), 1.0),
		"audit_mod_max": float(m["audit_mod_max"]),
		"sft_x_signed_N": float(m["sft_x_signed_sum"]) / maxf(float(m["util_n"]), 1.0),
		"g_signed_N": float(m["g_signed_sum"]) / maxf(float(m["util_n"]), 1.0),
		"contact_ms": float(m["contact_us_sum"]) / maxf(float(m["frames"]), 1.0) / 1000.0,
		"anchor_ms": float(m["anchor_us_sum"]) / maxf(float(m["frames"]), 1.0) / 1000.0,
		"grip": grip_summary(),
		"fgrip": fgrip_summary(),
		"contact_audit": caudit.duplicate(true),
		"foot_probe_mean_y": float(foot_probe["sum"]) / maxf(float(foot_probe["n"]), 1.0),
		"foot_probe_sign": int(foot_probe["sign"]),
		"hand_probe_mean_x": float(hand_probe["sum"]) / maxf(float(hand_probe["n"]), 1.0),
		"hand_probe_sign": int(hand_probe["sign"]),
		"hand_sign_used": int(cfg.hand_ft_sign) if int(cfg.hand_ft_sign) != 0 else int(hand_probe["sign"]),
		"diag": (m["diag"] as Array).duplicate(true),
		"audit_tot_max": float(m["audit_tot_max"]),
		"need_ground_N": absf(float(m["f_load_sum"]) - float(m["f_cpl_sum"])) / maxf(float(m["n"]), 1.0),
		"yaw_max_deg": float(m["yaw_max"]),
		"pel_z_max_mm": float(m["pel_z_max"]) * 1000.0,
		"slip_push_l_mm": float(m["slip_push_l"]) * 1000.0,
		"slip_push_r_mm": float(m["slip_push_r"]) * 1000.0,
		"slip_settle_l_mm": float(m["slip_settle_l"]) * 1000.0,
		"slip_settle_r_mm": float(m["slip_settle_r"]) * 1000.0,
		"slip_ramp_mm": maxf(float(m["slip_ramp_end"]), 0.0) * 1000.0,
		"creep_mm": (float(m["slip_now"]) - maxf(float(m["slip_ramp_end"]), 0.0)) * 1000.0,
		"f_cpl_N": float(m["f_cpl_sum"]) / n,
		"f_load_N": float(m["f_load_sum"]) / n,
		"f_absorbed_N": (float(m["f_cpl_sum"]) - float(m["f_load_sum"])) / n,
		"kp_ratio_ankle": _kp_ratio("ankle_l"),
		"exploded": exploded,
		"jitter": jitter,
		"stable": stable,
		"pass": stable and disp >= float(cfg.target_disp),
		"ctrl_ms": float(m["ctrl_us_sum"]) / frames / 1000.0,
		"ctrl_ms_max": float(m["ctrl_us_max"]) / 1000.0,
		"phys_ms": float(m["phys_ms_sum"]) / frames,
		"sim_s": t,
	}


# ------------------------------------------------------------------ passo

func _physics_process(_delta: float) -> void:
	if finished:
		return
	t += dt
	var tc0 := Time.get_ticks_usec()
	_read_foot_contacts()   # R7: impulsos do passo anterior
	if bool(cfg.diag) or float(cfg.hand_tan_gain) > 0.0 or String(cfg.grip_mode) != "":   # pega de mão precisa da Fn da mão
		_read_hand_contacts()   # R10/R11
	var tc1 := Time.get_ticks_usec()
	_audit_anchor()         # R9: juiz — âncora do passo anterior × impulsos desse mesmo passo
	_audit_contacts()       # R13: juiz da regra pré-registrada (antes de as pegas zerarem f_prev)
	var tc2 := Time.get_ticks_usec()
	_update_targets()
	var t0 := Time.get_ticks_usec()
	_control()
	var ta0 := Time.get_ticks_usec()
	_apply_anchor()         # R9: âncora v2 (se ligada)
	_apply_grip()           # R12: grip auditável (se ligado)
	_apply_foot_grip()      # R13: pega de pé declarada (se ligada)
	var ta1 := Time.get_ticks_usec()
	_apply_load_force()
	var ctrl_us := float(Time.get_ticks_usec() - t0)
	m["contact_us_sum"] = float(m["contact_us_sum"]) + float(tc1 - tc0)
	m["anchor_us_sum"] = float(m["anchor_us_sum"]) + float(tc2 - tc1) + float(ta1 - ta0)
	_metrics(ctrl_us)
	if t >= float(cfg.t_total):
		finished = true
		trial_finished.emit(summary())
