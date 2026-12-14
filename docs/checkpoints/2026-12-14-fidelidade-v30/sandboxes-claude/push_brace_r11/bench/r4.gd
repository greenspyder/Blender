extends Node
## Rodada R4 (contato do pé, CoM seguidor, tornozelo rígido). Não substitui bench.gd.
##   godot --headless --fixed-fps 240 --path . res://bench/r4.tscn -- [--hz=120] [--load_k=3118]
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
	var sph := {"foot_contact": "spheres"}
	var comf := {"com_gain": 1500.0, "com_damp": 200.0, "com_offset": 0.08, "com_follow": true}
	var cases: Array = [
		["T0", "baseline (caixa)", {}],
		["T1", "baseline (esferas)", sph],
		["T2", "ff 0.75 (esferas)", _m(sph, {"ff_frac": 0.75})],
		["T3", "ff 1.0 (esferas)", _m(sph, {"ff_frac": 1.0})],
		["T4", "ff 1.0 + IK (esferas)", _m(sph, {"ff_frac": 1.0, "leg_ik": true})],
		["T5", "k_lin ×4 + ff 0.5 + IK (esferas)", _m(sph, {"k_lin": kl * 4.0, "ff_frac": 0.5, "leg_ik": true})],
		["T6", "CoM seguidor + ff 0.75 + IK (caixa)", _m(comf, {"ff_frac": 0.75, "leg_ik": true})],
		["T7", "CoM seguidor + ff 0.75 + IK (esferas)", _m(_m(comf, sph), {"ff_frac": 0.75, "leg_ik": true})],
		["T8", "CoM seguidor + ff 1.0 + IK (esferas)", _m(_m(comf, sph), {"ff_frac": 1.0, "leg_ik": true})],
		["T9", "tornozelo rígido (caixa)", {"rigid_ankle": true}],
		["T10", "tornozelo rígido + ff 0.75", {"rigid_ankle": true, "ff_frac": 0.75}],
		["T11", "tornozelo rígido + ff 1.0 (esferas)", _m(sph, {"rigid_ankle": true, "ff_frac": 1.0})],
	]
	print("R2 | Godot %s | %s | %d Hz | load_k=%.0f" % [Engine.get_version_info().string,
		str(ProjectSettings.get_setting("physics/3d/physics_engine")), Engine.physics_ticks_per_second, load_k])
	for cs in cases:
		await _trial(cs[0], cs[1], cs[2])
	_write()


func _m(a: Dictionary, b: Dictionary) -> Dictionary:
	var c := a.duplicate(true)
	c.merge(b, true)
	return c


func _write() -> void:
	var md: PackedStringArray = []
	md.append("# R4 — contato do pé, CoM seguidor, tornozelo rígido (%d Hz, load_k=%.0f N/m)" % [Engine.physics_ticks_per_second, load_k])
	md.append("")
	md.append("F_cpl = força média do acoplamento externo (X); F_carga = resistência média da carga; F_abs = F_cpl − F_carga (absorvido por pernas/chão). kp_tor = kp efetivo/pedido no tornozelo sagital.")
	md.append("")
	md.append("| id | mudança | desloc. (m) | desliz. empurrão (mm) | desliz. acomod. (mm) | incl. pé (°) | pé | v_rms carga | ω_max (rad/s) | corpo ω_max | F_cpl (N) | F_carga (N) | F_abs (N) | kp_tor | sat % | sep. máx (mm) | estado |")
	md.append("|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|")
	for r in rows:
		var st := "PASSA" if r["pass"] else ("explodiu" if r.exploded else ("jitter-v " if r.jitter_v else "") + ("jitter-ω " if r.jitter_w else "") + ("deslizou" if float(r.slip_mm) > 5.0 else ""))
		md.append("| %s | %s | %.4f | %.1f | %.1f | %.1f | %s | %.4f | %.2f | %s | %.0f | %.0f | %.0f | %.3f | %.0f | %.1f | %s |" % [
			r.id, r.label, float(r.disp), float(r.slip_mm), float(r.slip_settle_mm), float(r.foot_tilt_deg), r.slip_body, float(r.v_rms), float(r.w_max), r.w_max_body,
			float(r.f_cpl_N), float(r.f_load_N), float(r.f_absorbed_N), float(r.kp_ratio_ankle), float(r.sat_pct),
			float(r.max_sep_mm), st])
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://results"))
	var f := FileAccess.open("res://results/r4_%dhz.md" % Engine.physics_ticks_per_second, FileAccess.WRITE)
	f.store_string("\n".join(md) + "\n")
	f.close()
	print("ok: results/r4_%dhz.md" % Engine.physics_ticks_per_second)
