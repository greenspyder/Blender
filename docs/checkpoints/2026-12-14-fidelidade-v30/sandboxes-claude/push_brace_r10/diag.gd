extends Node
const Sandbox := preload("res://sandbox/sandbox.gd")
var variants: Array = [
	["baseline", {}],
	["tl=40", {"torque_limit": 40.0}],
]
func _ready() -> void:
	await get_tree().process_frame
	for v in variants:
		var sb := Sandbox.new()
		sb.setup((v[1] as Dictionary).duplicate(true))
		add_child(sb)
		var r: Dictionary = await sb.trial_finished
		print("DIAG %-20s disp=%.4f slip=%.1fmm perr=%.1fmm jerr=%.2f sat=%.0f%% maxsep=%.1fmm exploded=%s" % [
			v[0], float(r.disp), float(r.slip_mm), float(r.perr_mm), float(r.jerr_deg),
			float(r.sat_pct), float(r.max_sep_mm), str(r.exploded)])
		sb.queue_free()
		await get_tree().process_frame
		await get_tree().process_frame
	get_tree().quit()
