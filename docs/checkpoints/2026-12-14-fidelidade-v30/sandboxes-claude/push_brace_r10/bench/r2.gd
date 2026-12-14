extends Node
## Rodada R2 (diagnóstico dirigido). Não substitui bench.gd.
##   godot --headless --fixed-fps 240 --path . res://bench/r2.tscn -- [--hz=120] [--load_k=3118]
## Saída: results/r2.md (+ stdout). Critério de 0,03 m intacto.

const Sandbox := preload("res://sandbox/sandbox.gd")

var load_k := 3118.0
var hz := 0
var rows: Array[Dictionary] = []


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--load_k="):
			load_k = float(a.get_slice("=", 1))
		elif a.begins_with("--hz="):
			hz = int(a.get_slice("=", 1))
	if hz > 0:
		Engine.physics_ticks_per_second = hz
	await get_tree().process_frame
	await _run()
	get_tree().quit()


func _trial(id: String, label: String, ov: Dictionary) -> void:
	var c := {"load_k": load_k}
	c.merge(ov, true)
	var sb := Sandbox.new()
	sb.setup(c)
	add_child(sb)
	var r: Dictionary = await sb.trial_finished
	sb.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
	r["id"] = id
	r["label"] = label
	rows.append(r)
	print("%-4s %-34s disp=%.4f slip=%.1f(%s) v_rms=%.4f w_max=%.2f(%s) Fcpl=%.0f Fload=%.0f Fabs=%.0f kp_tor=%.3f %s" % [
		id, label, float(r.disp), float(r.slip_mm), r.slip_body, float(r.v_rms), float(r.w_max), r.w_max_body,
		float(r.f_cpl_N), float(r.f_load_N), float(r.f_absorbed_N), float(r.kp_ratio_ankle),
		"PASSA" if r["pass"] else ("explodiu" if r.exploded else "falha")])


func _run() -> void:
	var kb := float(Sandbox.DEFAULTS.k_ang)
	var kl := float(Sandbox.DEFAULTS.k_lin)
	var cases: Array = [
		["R0", "baseline", {}],
		["R1", "pé inércia ×4", {"foot_inertia_scale": 4.0}],
		["R2", "pé inércia ×10", {"foot_inertia_scale": 10.0}],
		["R3", "ff 0.5", {"ff_frac": 0.5}],
		["R4", "ff 0.75", {"ff_frac": 0.75}],
		["R5", "ff 1.0", {"ff_frac": 1.0}],
		["R6", "ff 0.75 + pé ×10", {"ff_frac": 0.75, "foot_inertia_scale": 10.0}],
		["R7", "ff 1.0 + pé ×10", {"ff_frac": 1.0, "foot_inertia_scale": 10.0}],
		["R8", "ff 1.0 + IK pernas", {"ff_frac": 1.0, "leg_ik": true}],
		["R9", "ff 1.0 + pé ×10 + IK", {"ff_frac": 1.0, "foot_inertia_scale": 10.0, "leg_ik": true}],
		["R10", "k_lin ×4 + pé ×10", {"k_lin": kl * 4.0, "foot_inertia_scale": 10.0}],
		["R11", "k_lin ×2 + ff 0.5 + pé ×10", {"k_lin": kl * 2.0, "ff_frac": 0.5, "foot_inertia_scale": 10.0}],
		["K1", "pé ×10, k_ang ×1", {"foot_inertia_scale": 10.0}],
		["K2", "pé ×10, k_ang ×2", {"foot_inertia_scale": 10.0, "k_ang": kb * 2.0}],
		["K4", "pé ×10, k_ang ×4", {"foot_inertia_scale": 10.0, "k_ang": kb * 4.0}],
		["W1", "ω_cap 0.7/dt", {"omega_cap_dt": 0.7}],
		["W2", "ω_cap 0.7/dt + pé ×10 + ff 1.0", {"omega_cap_dt": 0.7, "foot_inertia_scale": 10.0, "ff_frac": 1.0}],
	]
	if hz > 0 and hz < 240:
		cases = [cases[0], cases[2], cases[7], cases[9]]
	print("R2 | Godot %s | %s | %d Hz | load_k=%.0f" % [Engine.get_version_info().string,
		str(ProjectSettings.get_setting("physics/3d/physics_engine")), Engine.physics_ticks_per_second, load_k])
	for cs in cases:
		await _trial(cs[0], cs[1], cs[2])
	_write()


func _write() -> void:
	var md: PackedStringArray = []
	md.append("# R2 — diagnóstico dirigido (%d Hz, load_k=%.0f N/m)" % [Engine.physics_ticks_per_second, load_k])
	md.append("")
	md.append("F_cpl = força média do acoplamento externo (X); F_carga = resistência média da carga; F_abs = F_cpl − F_carga (absorvido por pernas/chão). kp_tor = kp efetivo/pedido no tornozelo sagital.")
	md.append("")
	md.append("| id | mudança | desloc. (m) | desliz. (mm) | pé | v_rms carga | ω_max (rad/s) | corpo ω_max | F_cpl (N) | F_carga (N) | F_abs (N) | kp_tor | sat % | sep. máx (mm) | estado |")
	md.append("|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|")
	for r in rows:
		var st := "PASSA" if r["pass"] else ("explodiu" if r.exploded else ("jitter-v " if r.jitter_v else "") + ("jitter-ω " if r.jitter_w else "") + ("deslizou" if float(r.slip_mm) > 5.0 else ""))
		md.append("| %s | %s | %.4f | %.1f | %s | %.4f | %.2f | %s | %.0f | %.0f | %.0f | %.3f | %.0f | %.1f | %s |" % [
			r.id, r.label, float(r.disp), float(r.slip_mm), r.slip_body, float(r.v_rms), float(r.w_max), r.w_max_body,
			float(r.f_cpl_N), float(r.f_load_N), float(r.f_absorbed_N), float(r.kp_ratio_ankle), float(r.sat_pct),
			float(r.max_sep_mm), st])
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://results"))
	var f := FileAccess.open("res://results/r2_%dhz.md" % Engine.physics_ticks_per_second, FileAccess.WRITE)
	f.store_string("\n".join(md) + "\n")
	f.close()
	print("ok: results/r2_%dhz.md" % Engine.physics_ticks_per_second)
