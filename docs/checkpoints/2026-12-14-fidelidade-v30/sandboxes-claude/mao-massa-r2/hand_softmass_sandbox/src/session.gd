class_name GraspSession
extends RefCounted
## Sessão = 60 s contínuos desde t = 0, duas mãos (esquerda/direita), cada uma com a sua massa.
## Rodada 2: preset "r1" reproduz a rodada 1 exatamente; "r2" liga as correções. Cada correção é
## uma flag independente para a ablação.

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
const PRESET_R1 := {
	"contact_sign": "face_plane", "max_corr_frac": 0.0, "vol_max_dx": 0.0, "volume_K": 0.0,
	"strain_limit": 0.0, "adaptive_substeps": false, "thumb": "r1", "hand_z_offset": 0.015,
	"force_est": "substep", "inside_backoff": false,
}
const PRESET_R2 := {
	"contact_sign": "pseudonormal", "max_corr_frac": 0.5, "vol_max_dx": 0.002, "volume_K": 5.0e5,
	"strain_limit": 0.30, "adaptive_substeps": true, "thumb": "opposed", "hand_z_offset": 0.0,
	"force_est": "frame", "inside_backoff": true,
}

var id: String
var res_name: String
var cfg: Dictionary
var world := GraspWorld.new()
var lanes: Array[GraspLane] = []
var t: float = 0.0
var trace: bool = false
var step_us := PackedInt64Array()
var mesh_us := PackedInt64Array()
var measure_us := PackedInt64Array()
var substeps_log := PackedInt32Array()

static func preset(name: String) -> Dictionary:
	return (PRESET_R1 if name == "r1" else PRESET_R2).duplicate()

func _init(p_id: String, p_cfg: Dictionary = {}, p_trace: bool = false) -> void:
	id = p_id
	cfg = p_cfg if not p_cfg.is_empty() else preset("r2")
	trace = p_trace
	world.apply_cfg(cfg)
	var sc: Dictionary = SESSIONS[p_id]
	res_name = sc["res"]
	_add_lane(-1.0, sc["left"], "esquerda")
	_add_lane(1.0, sc["right"], "direita")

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

func _add_lane(side: float, kind: String, lane_name: String) -> void:
	var m := make_mass(kind, res_name, Vector2(side * LANE_X, 0.0))
	m.apply_cfg(cfg)
	var h := ProcHand.new(side, cfg)
	world.add_pair(h, m)
	lanes.append(GraspLane.new(h, m, lane_name, cfg))

func step_frame(dt: float, build_mesh: bool) -> void:
	for k in range(lanes.size()):
		var ln := lanes[k]
		ln.pre_step(t, dt)
		var on := trace and ln.tracing_now()
		world.set_trace(k, on, "%s/%s/%s" % [ln.label, ln.mass.size_label, ln.phase_name()])
	var t0 := Time.get_ticks_usec()
	world.step(dt)
	step_us.append(Time.get_ticks_usec() - t0)
	substeps_log.append(world.last_substeps)
	if build_mesh:
		var t1 := Time.get_ticks_usec()
		for m in world.masses:
			m.build_mesh_arrays()
		mesh_us.append(Time.get_ticks_usec() - t1)
	t += dt
	var mu := 0
	for ln in lanes:
		mu += ln.post_step(t, dt, world.last_substeps)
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
	var sub_sum := 0
	for v in substeps_log:
		sub_sum += v
	return {
		"session": id, "resolution": res_name, "sim_seconds": t, "cfg": cfg,
		"substeps_mean": float(sub_sum) / float(maxi(substeps_log.size(), 1)),
		"godot_version": Engine.get_version_info().get("string", "?"),
		"cpu": OS.get_processor_name(), "threads": OS.get_processor_count(),
		"cost_step": _stats_ms(step_us), "cost_mesh_arrays": _stats_ms(mesh_us), "cost_measure": _stats_ms(measure_us),
		"lanes": lanes_out,
	}

func trace_csv() -> String:
	if world.trace_rows.is_empty():
		return ""
	var keys: Array = world.trace_rows[0].keys()
	var lines := PackedStringArray([",".join(PackedStringArray(keys))])
	for row in world.trace_rows:
		var vals := PackedStringArray()
		for k in keys:
			vals.append(str(row.get(k, "")))
		lines.append(",".join(vals))
	return "\n".join(lines) + "\n"
