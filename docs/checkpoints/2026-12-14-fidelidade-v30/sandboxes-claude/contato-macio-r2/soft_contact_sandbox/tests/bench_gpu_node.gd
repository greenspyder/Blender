## Benchmark de custo do shader na GPU (precisa de janela/GPU; NÃO roda em --headless).
## Uso:  godot --path . res://scenes/bench_gpu.tscn
## Desenha N_INST cópias das duas massas (nível de malha 3) com o shader em 3 modos e mede o tempo de GPU do viewport.
## custo/vértice ≈ (t_modo - t_modo0) / (N_INST * 2 * vértices). Saída: res://results/godot/bench_gpu.json
extends Node3D

const ContactSim = preload("res://scripts/contact_sim.gd")
const SoftMath = preload("res://scripts/soft_math.gd")
const CONTACT_SHADER = preload("res://shaders/contact_parting.gdshader")
const N_INST: int = 64
const WARM: int = 120
const MEASURE: int = 600
const MODES: Array = [[0, 0, "afim (só jiggle)"], [1, 0, "abertura"], [2, 1, "abertura + bojo + máscara (R2C)"]]

var sim: ContactSim
var mats: Array = []
var frame_i: int = 0
var mode_i: int = 0
var acc_gpu: float = 0.0
var acc_cpu: float = 0.0
var results: Array = []
var nverts: int = 0


func _ready() -> void:
	sim = ContactSim.new("R2C", 0.06, 3)
	sim.cpu_vertices = false
	var cam := Camera3D.new()
	cam.position = Vector3(0, 0.3, 3.2)
	add_child(cam)
	cam.look_at(Vector3.ZERO)
	add_child(DirectionalLight3D.new())
	nverts = (sim.regions[0]["Pr"] as PackedVector3Array).size()
	for gi in range(2):
		var g: Dictionary = sim.regions[gi]
		var beta: PackedFloat32Array = g["beta"]
		var cols := PackedColorArray()
		cols.resize(beta.size())
		for i in range(beta.size()):
			cols[i] = Color(beta[i], 0, 0, 1)
		var mesh: ArrayMesh = SoftMath.to_array_mesh(g["Pr"], g["F"], g["Nr"], cols)
		var sm := ShaderMaterial.new()
		sm.shader = CONTACT_SHADER
		mats.append(sm)
		for j in range(N_INST):
			var mi := MeshInstance3D.new()
			mi.mesh = mesh
			mi.material_override = sm
			mi.position = Vector3((j % 8 - 3.5) * 0.4, (j / 8 - 3.5) * 0.4, 0) * 0.5
			add_child(mi)
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
	Engine.max_fps = 0
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)


func _process(_delta: float) -> void:
	if sim.done():
		sim = ContactSim.new("R2C", 0.06, 3)
		sim.cpu_vertices = false
	sim.step()
	var md: Array = MODES[mode_i]
	for gi in range(2):
		var g: Dictionary = sim.regions[gi]
		var sm: ShaderMaterial = mats[gi]
		sm.set_shader_parameter("mode", md[0])
		sm.set_shader_parameter("bulge_mask", md[1])
		sm.set_shader_parameter("region_center", g["c"])
		sm.set_shader_parameter("root_off", sim.last_root + g["o"])
		sm.set_shader_parameter("squash", g["S"])
		sm.set_shader_parameter("canal_S0", sim.canal.S0)
		sm.set_shader_parameter("canal_n", sim.canal.n)
		sm.set_shader_parameter("canal_Lp", sim.canal.Lp)
		sm.set_shader_parameter("w", sim.w)
		sm.set_shader_parameter("k", sim.k)
		sm.set_shader_parameter("Le", sim.Le)
		sm.set_shader_parameter("sgn", sim.canal.side_sign(sim.last_root + g["c"] + g["o"]))
		sm.set_shader_parameter("bulge_amp", sim.last_amp[gi])
		sm.set_shader_parameter("act", g.get("act", 1.0))
	var vp: RID = get_viewport().get_viewport_rid()
	frame_i += 1
	if frame_i > WARM:
		acc_gpu += RenderingServer.viewport_get_measured_render_time_gpu(vp)
		acc_cpu += RenderingServer.viewport_get_measured_render_time_cpu(vp)
	if frame_i >= WARM + MEASURE:
		results.append({"mode": md[2], "gpu_ms": acc_gpu / MEASURE, "cpu_render_ms": acc_cpu / MEASURE})
		acc_gpu = 0.0
		acc_cpu = 0.0
		frame_i = 0
		mode_i += 1
		if mode_i >= MODES.size():
			_finish()


func _finish() -> void:
	var base_ms: float = results[0]["gpu_ms"]
	var nv_total: int = N_INST * 2 * nverts
	for r in results:
		r["ns_per_vertex_over_affine"] = (r["gpu_ms"] - base_ms) * 1e6 / nv_total
	var out := {"adapter": RenderingServer.get_video_adapter_name(), "vendor": RenderingServer.get_video_adapter_vendor(),
		"n_instances": N_INST, "verts_per_region": nverts, "results": results,
		"note": "diferença sobre o modo afim; inclui custo de rasterização igual entre modos"}
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://results/godot"))
	var f := FileAccess.open(ProjectSettings.globalize_path("res://results/godot/bench_gpu.json"), FileAccess.WRITE)
	f.store_string(JSON.stringify(out, " "))
	f.close()
	print("[bench_gpu] ", JSON.stringify(out))
	get_tree().quit()
