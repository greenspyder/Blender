class_name JiggleMetrics
extends RefCounted
## Gravação e análise de um teste: frequência, amortecimento estimado,
## assentamento, atraso (lag) e overshoot, contagens de clipping e custo.
## Mesma matemática de tools/refsim.py (analyse_impulse / analyse_event).

const STRIDE := 5  # t, dx, dy, dz, ângulo

var test: String = ""
var names: PackedStringArray = PackedStringArray()
var rec: Array[PackedFloat32Array] = []
var limit_frames: PackedInt32Array = PackedInt32Array()
var inversions: int = 0
var clip_totals: Dictionary = {}
var clip_frames: int = 0
var cloth_min_gap_mm: float = INF
var frill_min_gap_mm: float = INF
var cost_us: PackedFloat32Array = PackedFloat32Array()
var measure_us: PackedFloat32Array = PackedFloat32Array()


func begin(p_test: String, p_names: PackedStringArray) -> void:
	test = p_test
	names = p_names
	rec.clear()
	for i in names.size():
		rec.append(PackedFloat32Array())
	limit_frames = PackedInt32Array()
	limit_frames.resize(names.size())
	inversions = 0
	clip_totals = {}
	clip_frames = 0
	cloth_min_gap_mm = INF
	frill_min_gap_mm = INF
	cost_us = PackedFloat32Array()
	measure_us = PackedFloat32Array()


func record(index: int, t: float, disp: Vector3, swing_deg: float, tip_local: Vector3, limit_hit: bool) -> void:
	var r := rec[index]
	r.append(t)
	r.append(disp.x)
	r.append(disp.y)
	r.append(disp.z)
	r.append(swing_deg)
	rec[index] = r
	if limit_hit:
		limit_frames[index] += 1
	if tip_local.z <= 0.0 or swing_deg > 90.0:
		inversions += 1


func add_clip(frame: Dictionary) -> void:
	clip_frames += 1
	for key in frame:
		if key == "cloth_min_gap_mm":
			cloth_min_gap_mm = minf(cloth_min_gap_mm, frame[key])
		elif key == "frill_min_gap_mm":
			frill_min_gap_mm = minf(frill_min_gap_mm, frame[key])
		else:
			clip_totals[key] = int(clip_totals.get(key, 0)) + int(frame[key])


func analyse_impulse(index: int, t_event: float) -> Dictionary:
	var r := rec[index]
	var ts := PackedFloat32Array()
	var ys := PackedFloat32Array()
	for i in range(0, r.size(), STRIDE):
		if r[i] > t_event + 0.02:
			ts.append(r[i])
			ys.append(r[i + 2])
	var zc := PackedFloat32Array()
	for i in range(1, ys.size()):
		if (ys[i - 1] < 0.0) != (ys[i] < 0.0):
			zc.append(ts[i - 1] + (0.0 - ys[i - 1]) * (ts[i] - ts[i - 1]) / (ys[i] - ys[i - 1]))
	var freq := NAN
	var n_use := mini(zc.size(), 7)
	if n_use > 2:
		var sum := 0.0
		for i in range(1, n_use):
			sum += (zc[i] - zc[i - 1]) * 2.0
		freq = 1.0 / (sum / float(n_use - 1))
	var peaks := PackedFloat32Array()
	for i in range(1, ys.size() - 1):
		var a := absf(ys[i])
		if a >= absf(ys[i - 1]) and a > absf(ys[i + 1]):
			peaks.append(a)
	var zeta := NAN
	if peaks.size() >= 3 and peaks[2] > 0.0:
		var d := log(peaks[0] / peaks[2])
		zeta = d / sqrt(4.0 * PI * PI + d * d)
	var peak := 0.0
	for y in ys:
		peak = maxf(peak, absf(y))
	return {
		"freq_hz": freq, "zeta_est": zeta, "peak_mm": peak * 1000.0,
		"settle_1mm_s": _settle(ts, ys, 0.001, t_event),
		"settle_5pct_s": _settle(ts, ys, 0.05 * peak, t_event),
	}


func _settle(ts: PackedFloat32Array, ys: PackedFloat32Array, threshold: float, t_event: float) -> float:
	for i in range(ys.size() - 1, -1, -1):
		if absf(ys[i]) > threshold:
			return ts[i] - t_event
	return 0.0


func analyse_event(index: int, t_event: float) -> Dictionary:
	var r := rec[index]
	var lag_mm := 0.0
	var lag_deg := 0.0
	var over_mm := 0.0
	var over_deg := 0.0
	for i in range(0, r.size(), STRIDE):
		var t := r[i]
		var disp := Vector3(r[i + 1], r[i + 2], r[i + 3]).length() * 1000.0
		var ang := r[i + 4]
		if t >= t_event - 0.8 and t < t_event:
			lag_mm = maxf(lag_mm, disp)
			lag_deg = maxf(lag_deg, ang)
		elif t >= t_event:
			over_mm = maxf(over_mm, disp)
			over_deg = maxf(over_deg, ang)
	return {"lag_mm": lag_mm, "lag_deg": lag_deg, "overshoot_mm": over_mm, "overshoot_deg": over_deg}


static func _stats_ms(samples: PackedFloat32Array) -> Dictionary:
	if samples.is_empty():
		return {"mean_ms": 0.0, "p95_ms": 0.0, "max_ms": 0.0}
	var s := samples.duplicate()
	s.sort()
	var sum := 0.0
	for x in s:
		sum += x
	var p95 := s[clampi(int(ceil(0.95 * s.size())) - 1, 0, s.size() - 1)]
	return {"mean_ms": sum / s.size() / 1000.0, "p95_ms": p95 / 1000.0, "max_ms": s[s.size() - 1] / 1000.0}


func summary(t_event: float) -> Dictionary:
	var per_mass := {}
	for i in names.size():
		per_mass[names[i]] = analyse_impulse(i, t_event) if test == "impulse" else analyse_event(i, t_event)
	var limits := {}
	for i in names.size():
		limits[names[i]] = limit_frames[i]
	return {
		"test": test, "masses": per_mass, "limit_frames": limits, "inversions": inversions,
		"clip": clip_totals, "clip_frames": clip_frames,
		"cloth_min_gap_mm": cloth_min_gap_mm if cloth_min_gap_mm != INF else -1.0,
		"frill_min_gap_mm": frill_min_gap_mm if frill_min_gap_mm != INF else -1.0,
		"cost_solver_plus_strands": _stats_ms(cost_us),
		"cost_measurement_only": _stats_ms(measure_us),
	}
