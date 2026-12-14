class_name GraspSession
extends RefCounted
## Sessão = 60 s contínuos desde t = 0, duas mãos (esquerda/direita), cada uma com a sua massa.

const DENSITY := 300.0
const LANE_X := 0.25
const RES := {
	"mobile": {"rings": 10, "segs": 16, "cyl": 3},
	"high": {"rings": 16, "segs": 24, "cyl": 5},
}
const SESSIONS := {
	"A": {"left": "S", "right": "M", "res": "mobile"},
	"B": {"left": "L", "right": "CAP", "res": "mobile"},
	"C": {"left": "S", "right": "M", "res": "high"},
}

var id: String
var res_name: String
var world := GraspWorld.new()
var lanes: Array[GraspLane] = []
var t: float = 0.0
var step_us := PackedInt64Array()
var mesh_us := PackedInt64Array()
var measure_us := PackedInt64Array()

func _init(p_id: String) -> void:
	id = p_id
	var cfg: Dictionary = SESSIONS[p_id]
	res_name = cfg["res"]
	_add_lane(-1.0, cfg["left"], "esquerda")
	_add_lane(1.0, cfg["right"], "direita")

static func make_mass(kind: String, res: String, center_xz: Vector2) -> SoftMass:
	var r: Dictionary = RES[res]
	var m := SoftMass.new()
	var vol := 0.0
	var prof: PackedVector2Array
	var basis := Basis.IDENTITY
	var rad := 0.0
	match kind:
		"S", "M", "L":
			rad = {"S": 0.035, "M": 0.050, "L": 0.065}[kind]
			prof = SoftMass.sphere_profile(rad, r["rings"])
			vol = 4.0 / 3.0 * PI * rad * rad * rad
			m.shape_name = "esfera"
		"CAP":
			rad = 0.035
			var hh := 0.05
			prof = SoftMass.capsule_profile(rad, hh, r["rings"], r["cyl"])
			basis = Basis(Vector3(0, 0, 1), -PI / 2.0)  # eixo Y -> X
			vol = PI * rad * rad * 2.0 * hh + 4.0 / 3.0 * PI * rad * rad * rad
			m.shape_name = "capsula"
	m.size_label = kind
	m.build(prof, r["segs"], basis, Vector3(center_xz.x, rad + 0.002, center_xz.y), DENSITY * vol)
	return m

func _add_lane(side: float, kind: String, name: String) -> void:
	var m := make_mass(kind, res_name, Vector2(side * LANE_X, 0.0))
	var h := ProcHand.new(side)
	world.add_pair(h, m)
	lanes.append(GraspLane.new(h, m, name))

func step_frame(dt: float, build_mesh: bool) -> void:
	for ln in lanes:
		ln.pre_step(t, dt)
	var t0 := Time.get_ticks_usec()
	world.step(dt)
	step_us.append(Time.get_ticks_usec() - t0)
	if build_mesh:
		var t1 := Time.get_ticks_usec()
		for m in world.masses:
			m.build_mesh_arrays()
		mesh_us.append(Time.get_ticks_usec() - t1)
	t += dt
	var mu := 0
	for ln in lanes:
		mu += ln.post_step(t, dt)
	measure_us.append(mu)

func run_headless(duration: float) -> Dictionary:
	var dt := 1.0 / 60.0
	var frames := int(round(duration / dt))
	for _f in range(frames):
		step_frame(dt, true)
	return summary()

static func _stats_ms(a: PackedInt64Array) -> Dictionary:
	if a.is_empty():
		return {}
	var s := Array(a)
	s.sort()
	var sum := 0.0
	for v in s:
		sum += float(v)
	return {
		"mean_ms": sum / s.size() / 1000.0,
		"p50_ms": float(s[s.size() / 2]) / 1000.0,
		"p95_ms": float(s[mini(s.size() - 1, int(0.95 * s.size()))]) / 1000.0,
		"max_ms": float(s[s.size() - 1]) / 1000.0,
		"frames": s.size(),
	}

func summary() -> Dictionary:
	var lanes_out := []
	for ln in lanes:
		lanes_out.append({
			"lane": ln.label, "shape": ln.mass.shape_name, "size": ln.mass.size_label,
			"particles": ln.mass.n, "triangles": ln.mass.ntris, "mass_kg": ln.mass.total_mass,
			"vol_err_run_max": ln.vol_err_run_max, "cycles": ln.results,
		})
	var cost := _stats_ms(step_us)
	return {
		"session": id, "resolution": res_name, "sim_seconds": t,
		"substeps": world.substeps, "godot_version": Engine.get_version_info().get("string", "?"),
		"cpu": OS.get_processor_name(), "threads": OS.get_processor_count(),
		"cost_step": cost, "cost_mesh_arrays": _stats_ms(mesh_us), "cost_measure": _stats_ms(measure_us),
		"lanes": lanes_out,
	}
