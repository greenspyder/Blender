extends SceneTree
## Benchmark headless — mesmos cenários do espelho Python (mirror/sim_mirror.py).
##
##   godot --headless --path . --import                       (1ª vez: gera o cache de classes)
##   godot --headless --path . -s res://tools/bench.gd         (métricas a cada 4 frames)
##   godot --headless --path . -s res://tools/bench.gd -- --full   (métricas em todo frame; lento)
##
## Imprime JSON com: clipping (vértices e centros de triângulo dentro do corpo, folgas
## mínimas), jiggle (frequência, overshoot, assentamento), contenção com impulso,
## reversibilidade e custo de CPU por frame do sistema (sem e com montagem do ArrayMesh).

const RigScript := preload("res://scripts/core/zipper_rig.gd")
const MetricsScript := preload("res://scripts/core/clip_metrics.gd")
const SpringScript := preload("res://scripts/core/soft_mass_spring.gd")

const DT := 1.0 / 60.0
var metrics_every := 4


func _initialize() -> void:
	if OS.get_cmdline_user_args().has("--full"):
		metrics_every = 1
	var out := {}
	out["top_down"] = _open_close(true)
	out["bottom_up"] = _open_close(false)
	out["impulse_closed"] = _impulse(0.0)
	out["impulse_open"] = _impulse(1.0)
	out["scrub_3hz"] = _scrub()
	out["cpu"] = _cpu()
	print(JSON.stringify(out, "  "))
	quit()


func _new_rig(top_down: bool) -> RigScript:
	var rig: RigScript = RigScript.new()
	rig.opening.top_down = top_down
	rig.build()
	rig.settle(600, DT)
	return rig


func _open_close_prog(t: float) -> float:
	if t < 6.0:
		return clampf((t - 0.5) / 1.6, 0.0, 1.0)
	return 1.0 - clampf((t - 6.0) / 1.6, 0.0, 1.0)


func _run(rig: RigScript, seconds: float, prog_fn: Callable, acc_fn: Callable) -> Dictionary:
	var n := int(round(seconds / DT))
	var rec := {"t": [], "c": [], "dn": [], "step": [], "inside": 0, "tri_inside": 0,
		"min_mm": INF, "edge_min_mm": INF, "tri_min_mm": INF}
	var s0: SpringScript = rig.spring(0)
	var s1: SpringScript = rig.spring(1)
	var prev0 := s0.d
	var prev1 := s1.d
	for it: int in n:
		var t := float(it) * DT
		var p: float = prog_fn.call(t)
		var a: Vector3 = acc_fn.call(t)
		rig.step(DT, p, a)
		rec["t"].append(t)
		rec["c"].append(rig.contain[0])
		rec["dn"].append(s0.normal_disp())
		rec["step"].append(maxf((s0.d - prev0).length(), (s1.d - prev1).length()))
		prev0 = s0.d
		prev1 = s1.d
		if it % metrics_every == 0:
			var m := MetricsScript.measure(rig.surface, rig.opening, PI, true)
			rec["inside"] = maxi(int(rec["inside"]), int(m["inside"]))
			rec["tri_inside"] = maxi(int(rec["tri_inside"]), int(m["tri_inside"]))
			rec["min_mm"] = minf(float(rec["min_mm"]), float(m["min_mm"]))
			rec["edge_min_mm"] = minf(float(rec["edge_min_mm"]), float(m["edge_min_mm"]))
			rec["tri_min_mm"] = minf(float(rec["tri_min_mm"]), float(m["tri_min_mm"]))
	rec["clamps"] = [s0.clamp_events, s1.clamp_events]
	return rec


func _zero_acc(_t: float) -> Vector3:
	return Vector3.ZERO


## Frequência por cruzamentos do valor final, overshoot no sentido do movimento,
## assentamento até ficar dentro de +-0,5 mm.
func _jiggle(ts: Array, xs: Array, t_from: float, t_to: float) -> Dictionary:
	var t2: Array = []
	var x2: Array = []
	for i: int in ts.size():
		if float(ts[i]) >= t_from and float(ts[i]) < t_to:
			t2.append(ts[i])
			x2.append(xs[i])
	var final_v: float = x2[x2.size() - 1]
	var zc: Array = []
	for i: int in x2.size() - 1:
		var y0: float = float(x2[i]) - final_v
		var y1: float = float(x2[i + 1]) - final_v
		if y0 * y1 < 0.0:
			zc.append(float(t2[i]) - y0 * (float(t2[i + 1]) - float(t2[i])) / (y1 - y0))
	var freq := 0.0
	if zc.size() >= 3:
		var m := mini(zc.size(), 6)
		freq = 1.0 / (2.0 * (float(zc[m - 1]) - float(zc[0])) / float(m - 1))
	var over := 0.0
	var settle := 0.0
	var rising := float(x2[0]) < final_v
	for i: int in x2.size():
		var y: float = float(x2[i]) - final_v
		over = maxf(over, y if rising else -y)
		if absf(y) > 0.0005:
			settle = float(t2[i]) - t_from
	return {"freq_hz": freq, "zero_crossings": zc.size(), "overshoot_mm": over * 1000.0, "settle_s": settle}


func _open_close(top_down: bool) -> Dictionary:
	var rig := _new_rig(top_down)
	var dn0 := rig.spring(0).normal_disp()
	var lg := _run(rig, 10.0, _open_close_prog, _zero_acc)
	var t_rel := 0.0
	for i: int in lg["c"].size():
		if float(lg["c"][i]) < 0.5:
			t_rel = float(lg["t"][i])
			break
	var r := _jiggle(lg["t"], lg["dn"], t_rel, 6.0)
	var max_step := 0.0
	for s: float in lg["step"]:
		max_step = maxf(max_step, s)
	r.merge({
		"clip_vertices_inside_max": lg["inside"], "clip_tri_centroids_inside_max": lg["tri_inside"],
		"min_clearance_mm": lg["min_mm"], "min_edge_clearance_mm": lg["edge_min_mm"],
		"min_tri_centroid_clearance_mm": lg["tri_min_mm"], "release_time_s": t_rel,
		"max_mass_step_per_frame_mm": max_step * 1000.0,
		"dn_contained_mm": dn0 * 1000.0, "dn_final_closed_mm": float(lg["dn"][lg["dn"].size() - 1]) * 1000.0,
		"clamp_events": lg["clamps"]})
	return r


var _impulse_prog := 0.0


func _const_prog(_t: float) -> float:
	return _impulse_prog


func _pulse_acc(t: float) -> Vector3:
	return Vector3(0.0, 12.0, 6.0) if t >= 1.0 and t < 1.05 else Vector3.ZERO


func _impulse(prog: float) -> Dictionary:
	_impulse_prog = prog
	var rig := _new_rig(true)
	rig.progress = prog
	rig.settle(600, DT)
	var lg := _run(rig, 4.0, _const_prog, _pulse_acc)
	var base: float = lg["dn"][int(0.9 / DT)]
	var peak := 0.0
	for x: float in lg["dn"]:
		peak = maxf(peak, absf(x - base))
	var r := {"peak_dev_normal_mm": peak * 1000.0, "clip_vertices_inside_max": lg["inside"],
		"min_clearance_mm": lg["min_mm"], "clamp_events": lg["clamps"]}
	if prog >= 1.0:
		var j := _jiggle(lg["t"], lg["dn"], 1.05, 4.0)
		r["freq_hz"] = j["freq_hz"]
		r["settle_s"] = j["settle_s"]
	return r


func _scrub_prog(t: float) -> float:
	return absf(fmod(t * 3.0, 2.0) - 1.0) if t < 4.0 else 0.0


func _scrub() -> Dictionary:
	var rig := _new_rig(true)
	var dn0 := rig.spring(0).normal_disp()
	var lg := _run(rig, 6.0, _scrub_prog, _zero_acc)
	return {"clip_vertices_inside_max": lg["inside"], "min_clearance_mm": lg["min_mm"],
		"min_edge_clearance_mm": lg["edge_min_mm"],
		"final_vs_contained_mm": (float(lg["dn"][lg["dn"].size() - 1]) - dn0) * 1000.0,
		"clamp_events": lg["clamps"]}


## Custo por frame: passo do sistema (molas + contenção + LBS + tecido) e montagem do ArrayMesh.
func _cpu() -> Dictionary:
	var rig := _new_rig(true)
	var body := ArrayMesh.new()
	var cloth := ArrayMesh.new()
	var ba: Array = []
	ba.resize(Mesh.ARRAY_MAX)
	ba[Mesh.ARRAY_INDEX] = rig.surface.indices
	var ca: Array = []
	ca.resize(Mesh.ARRAY_MAX)
	ca[Mesh.ARRAY_INDEX] = rig.opening.indices
	ca[Mesh.ARRAY_COLOR] = rig.opening.cloth_colors
	var n := 600
	var core_sum := 0.0
	var core_max := 0.0
	var mesh_sum := 0.0
	for it: int in n:
		var t := float(it) * DT
		var t0 := Time.get_ticks_usec()
		rig.step(DT, _open_close_prog(fmod(t, 10.0)), Vector3.ZERO)
		var t1 := Time.get_ticks_usec()
		ba[Mesh.ARRAY_VERTEX] = rig.surface.pos
		ba[Mesh.ARRAY_NORMAL] = rig.surface.nrm
		body.clear_surfaces()
		body.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ba)
		ca[Mesh.ARRAY_VERTEX] = rig.opening.cloth_pos
		ca[Mesh.ARRAY_NORMAL] = rig.opening.cloth_nrm
		cloth.clear_surfaces()
		cloth.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ca)
		var t2 := Time.get_ticks_usec()
		var core := float(t1 - t0) / 1000.0
		core_sum += core
		core_max = maxf(core_max, core)
		mesh_sum += float(t2 - t1) / 1000.0
	return {"core_ms_mean": core_sum / n, "core_ms_max": core_max,
		"mesh_commit_ms_mean": mesh_sum / n,
		"cloth_vertices": rig.opening.cloth_pos.size(), "body_vertices": rig.surface.pos.size(),
		"note": "headless: o commit do ArrayMesh não inclui upload para GPU real"}
