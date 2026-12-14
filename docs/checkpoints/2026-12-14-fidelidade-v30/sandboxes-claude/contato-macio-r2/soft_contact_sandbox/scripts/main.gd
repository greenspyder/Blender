## Demo interativo (não é o teste medido — o teste é tests/run_all.gd).
## Teclas: 1-5 diâmetro | M método de contato | G alterna GPU (shader) / CPU | J método da junta | T topologia | P pausa
extends Node3D

const ContactSim = preload("res://scripts/contact_sim.gd")
const JointSim = preload("res://scripts/joint_sim.gd")
const SoftMath = preload("res://scripts/soft_math.gd")
const JointLUT = preload("res://generated/joint_lut.gd")
const CONTACT_SHADER = preload("res://shaders/contact_parting.gdshader")
const JOINT_SHADER = preload("res://shaders/joint_implicit.gdshader")

const DIAMS: Array = [0.02, 0.04, 0.06, 0.09, 0.12]
const C_METHODS: Array = ["B0", "B1", "B2", "M_nb", "M", "R2A", "R2C"]
const J_METHODS: Array = ["LBS", "DQS", "IMP", "IMP_V", "PSD"]
const TOPOS: Array = ["T2", "T4", "T8", "T4J", "T4H"]

var d_idx: int = 2
var cm_idx: int = 6
var jm_idx: int = 3
var tp_idx: int = 1
var gpu: bool = true
var paused: bool = false

var sim: ContactSim
var jsim: JointSim
var region_mi: Array = []
var region_mat: Array = []
var rod_mi: MeshInstance3D
var limb_mi: MeshInstance3D
var limb_mat: ShaderMaterial
var label: Label
var acc_ms: float = 0.0
var skin_mat := StandardMaterial3D.new()


func _ready() -> void:
	skin_mat.albedo_color = Color(0.93, 0.74, 0.66)
	skin_mat.roughness = 0.55
	var cam := Camera3D.new()
	cam.position = Vector3(0.55, 0.25, 1.35)
	add_child(cam)
	cam.look_at(Vector3(0.55, 0.0, 0.0))
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 30, 0)
	add_child(sun)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.12, 0.12, 0.14)
	env.environment.ambient_light_color = Color(0.5, 0.5, 0.55)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	add_child(env)
	label = Label.new()
	label.position = Vector2(12, 12)
	var layer := CanvasLayer.new()
	add_child(layer)
	layer.add_child(label)
	for _i in range(2):
		var mi := MeshInstance3D.new()
		add_child(mi)
		region_mi.append(mi)
		var sm := ShaderMaterial.new()
		sm.shader = CONTACT_SHADER
		region_mat.append(sm)
	rod_mi = MeshInstance3D.new()
	add_child(rod_mi)
	limb_mi = MeshInstance3D.new()
	limb_mi.position = Vector3(1.1, 0.0, 0.0)
	add_child(limb_mi)
	limb_mat = ShaderMaterial.new()
	limb_mat.shader = JOINT_SHADER
	_rebuild_contact()
	_rebuild_joint()


func _rebuild_contact() -> void:
	sim = ContactSim.new(C_METHODS[cm_idx], DIAMS[d_idx], 3)
	sim.cpu_vertices = not gpu
	for gi in range(2):
		var g: Dictionary = sim.regions[gi]
		var beta: PackedFloat32Array = g["beta"]
		var cols := PackedColorArray()
		cols.resize(beta.size())
		for i in range(beta.size()):
			cols[i] = Color(beta[i], 0, 0, 1)
		region_mi[gi].mesh = SoftMath.to_array_mesh(g["Pr"], g["F"], g["Nr"], cols)
		region_mi[gi].material_override = region_mat[gi] if gpu else skin_mat
	var cyl := CylinderMesh.new()
	cyl.top_radius = DIAMS[d_idx] / 2.0
	cyl.bottom_radius = DIAMS[d_idx] / 2.0
	cyl.height = 0.5
	rod_mi.mesh = cyl


func _rebuild_joint() -> void:
	var m: String = J_METHODS[jm_idx]
	jsim = JointSim.new(m, TOPOS[tp_idx])
	var shader_ok: bool = gpu and m != "PSD"
	limb_mi.mesh = SoftMath.to_array_mesh(jsim.Pr, jsim.F, SoftMath.vertex_normals(jsim.Pr, jsim.F))
	limb_mi.material_override = limb_mat if shader_ok else skin_mat
	limb_mat.set_shader_parameter("mode", {"LBS": 0, "DQS": 1, "IMP": 2, "IMP_V": 2}.get(m, 2))


func _unhandled_input(ev: InputEvent) -> void:
	var kev := ev as InputEventKey
	if kev == null or not kev.pressed or kev.echo:
		return
	var kc: int = kev.keycode
	if kc >= KEY_1 and kc <= KEY_5:
		d_idx = kc - KEY_1
		_rebuild_contact()
	elif kc == KEY_M:
		cm_idx = (cm_idx + 1) % C_METHODS.size()
		_rebuild_contact()
	elif kc == KEY_G:
		gpu = not gpu
		_rebuild_contact()
		_rebuild_joint()
	elif kc == KEY_J:
		jm_idx = (jm_idx + 1) % J_METHODS.size()
		_rebuild_joint()
	elif kc == KEY_T:
		tp_idx = (tp_idx + 1) % TOPOS.size()
		_rebuild_joint()
	elif kc == KEY_P:
		paused = not paused


func _physics_process(_delta: float) -> void:
	if paused:
		return
	if sim.done():
		_rebuild_contact()
	var t0: int = Time.get_ticks_usec()
	sim.step()
	var cms: float = (Time.get_ticks_usec() - t0) / 1000.0
	acc_ms = lerpf(acc_ms, cms, 0.05)
	var z: float = sim.sched_z[sim.frame - 1]
	rod_mi.position = Vector3(0, 0, z)
	for gi in range(2):
		var g: Dictionary = sim.regions[gi]
		if gpu:
			var sm: ShaderMaterial = region_mat[gi]
			sm.set_shader_parameter("region_center", g["c"])
			sm.set_shader_parameter("root_off", sim.last_root + g["o"])
			sm.set_shader_parameter("squash", g["S"])
			var mode: int = 0
			if sim.method == "M_nb":
				mode = 1
			elif sim.method == "M" or sim.base.begins_with("R2"):
				mode = 2
			sm.set_shader_parameter("bulge_mask", 1 if sim.base.begins_with("R2") else 0)
			sm.set_shader_parameter("act", g.get("act", 1.0))
			sm.set_shader_parameter("mode", mode)
			sm.set_shader_parameter("canal_S0", sim.canal.S0)
			sm.set_shader_parameter("canal_a", sim.canal.a)
			sm.set_shader_parameter("canal_ph", sim.canal.ph)
			sm.set_shader_parameter("canal_n", sim.canal.n)
			sm.set_shader_parameter("canal_h", sim.canal.h)
			sm.set_shader_parameter("canal_Lp", sim.canal.Lp)
			sm.set_shader_parameter("w", sim.w)
			sm.set_shader_parameter("k", sim.k)
			sm.set_shader_parameter("Le", sim.Le)
			sm.set_shader_parameter("sgn", sim.canal.side_sign(sim.last_root + g["c"] + g["o"]))
			sm.set_shader_parameter("bulge_amp", sim.last_amp[gi])
		else:
			var pf: PackedVector3Array = g["Pf"]
			region_mi[gi].mesh = SoftMath.to_array_mesh(pf, g["F"], SoftMath.vertex_normals(pf, g["F"]))
	# junta
	var th: float = JointSim.theta_at(sim.frame * ContactSim.DT)
	var jm: String = J_METHODS[jm_idx]
	if gpu and jm != "PSD":
		limb_mat.set_shader_parameter("theta", th)
		limb_mat.set_shader_parameter("iso_eps", JointLUT.eval_eps(th) if jm == "IMP_V" else 0.0)
	else:
		jsim.deform_all(th)
		limb_mi.mesh = SoftMath.to_array_mesh(jsim.Q, jsim.F, SoftMath.vertex_normals(jsim.Q, jsim.F))
	label.text = "contato: %s  D=%.2f  %s | junta: %s %s  theta=%.0f\nCPU sim.step(): %.3f ms (média móvel)  amp bojo L/R: %.4f / %.4f\n[1-5] diâmetro [M] método [G] GPU/CPU [J] método junta [T] topologia [P] pausa" % [
		sim.method, sim.D, "GPU" if gpu else "CPU", jm, TOPOS[tp_idx], rad_to_deg(th), acc_ms, sim.last_amp[0], sim.last_amp[1]]
