extends Node3D
## Verificação pedida pelo autor do sandbox (2026-12-12):
## 1) fração de eixos sagitais limitados pelo teto de ganho por eixo no H0;
## 2) viabilidade a 120 ticks/s com solver_iterations 32/64 e pé mais pesado.
## Uso:
##   godot --headless --fixed-fps 240 --path . res://verify.tscn -- --mode=cap
##   godot --headless --fixed-fps 120 --path . res://verify.tscn -- --mode=hz120

const Sandbox := preload("res://sandbox/sandbox.gd")
const LOAD_K_CALIBRATED := 3118.0

var mode := "cap"


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--mode="):
			mode = a.get_slice("=", 1)
	await get_tree().process_frame
	if mode == "hz120":
		await _run_hz120()
	else:
		await _run_cap()
	get_tree().quit()


func _set_solver_iterations(iterations: int) -> int:
	var space := get_world_3d().space
	PhysicsServer3D.space_set_param(space, PhysicsServer3D.SPACE_PARAM_SOLVER_ITERATIONS, iterations)
	return int(PhysicsServer3D.space_get_param(space, PhysicsServer3D.SPACE_PARAM_SOLVER_ITERATIONS))


func _trial(overrides: Dictionary) -> Dictionary:
	var sb := Sandbox.new()
	sb.setup(overrides)
	add_child(sb)
	var res: Dictionary = await sb.trial_finished
	sb.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
	return res


func _emit(kind: String, label: String, config: Dictionary, r: Dictionary) -> void:
	var out := {
		"kind": kind,
		"label": label,
		"config": config,
		"disp_m": float(r.disp),
		"slip_mm": float(r.slip_mm),
		"perr_mm": float(r.perr_mm),
		"jerr_deg": float(r.jerr_deg),
		"v_rms": float(r.v_rms),
		"w_max": float(r.w_max),
		"sat_pct": float(r.sat_pct),
		"max_sep_mm": float(r.max_sep_mm),
		"exploded": bool(r.exploded),
		"jitter": bool(r.jitter),
		"stable": bool(r.stable),
		"pass": bool(r["pass"]),
		"cap_sag_capped_steps": int(r.cap_sag_capped_steps),
		"cap_sag_total_steps": int(r.cap_sag_total_steps),
		"cap_sag_frac": float(r.cap_sag_frac),
		"cap_sag_unique_count": int(r.cap_sag_unique_count),
		"cap_sag_joint_count": int(r.cap_sag_joint_count),
		"cap_sag_mean_kp_ratio": float(r.cap_sag_mean_kp_ratio),
		"cap_sag_by_joint": r.cap_sag_by_joint,
	}
	print("VERIFY_JSON " + JSON.stringify(out))


func _run_cap() -> void:
	Engine.physics_ticks_per_second = 240
	var solver := _set_solver_iterations(16)
	print("VERIFY_HEADER mode=cap ticks=%d solver_iterations=%d load_k=%.0f" % [
		Engine.physics_ticks_per_second, solver, LOAD_K_CALIBRATED])
	for f in [0.5, 1.0, 2.0, 4.0, 8.0]:
		var ov := {"load_k": LOAD_K_CALIBRATED, "k_ang": 300.0 * f}
		var r := await _trial(ov)
		_emit("cap", "k_ang x%s" % str(f), {
			"factor": f, "k_ang": 300.0 * f, "ticks": 240,
			"solver_iterations": solver, "load_k": LOAD_K_CALIBRATED,
		}, r)


func _run_hz120() -> void:
	Engine.physics_ticks_per_second = 120
	print("VERIFY_HEADER mode=hz120 ticks=%d load_k=%.0f" % [
		Engine.physics_ticks_per_second, LOAD_K_CALIBRATED])
	var variants: Array = [
		["iter16 foot1.2", 16, 1.2],
		["iter32 foot1.2", 32, 1.2],
		["iter64 foot1.2", 64, 1.2],
		["iter16 foot2.4", 16, 2.4],
		["iter16 foot4.8", 16, 4.8],
		["iter32 foot2.4", 32, 2.4],
		["iter64 foot4.8", 64, 4.8],
	]
	for v in variants:
		var solver := _set_solver_iterations(int(v[1]))
		var ov := {"load_k": LOAD_K_CALIBRATED, "foot_mass": float(v[2])}
		var r := await _trial(ov)
		_emit("hz120", String(v[0]), {
			"ticks": 120, "solver_iterations_requested": int(v[1]),
			"solver_iterations_actual": solver, "foot_mass": float(v[2]),
			"torso_foot_mass_ratio": 26.0 / float(v[2]),
			"load_k": LOAD_K_CALIBRATED,
		}, r)
	_set_solver_iterations(16)
