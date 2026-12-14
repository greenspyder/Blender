## Registro por tick + cálculo das métricas e dos critérios pré-declarados.
## Mesma lógica em tools/reference_sim.py (compute_metrics).
extends RefCounted

const COLS := ["t", "dragging", "alpha", "ax", "ay", "bx", "by", "rtx", "rty", "err",
	"tier", "tier_naive", "speed", "freq", "freq_lo", "freq_hi", "freq_value", "amp", "firm",
	"tipx", "tipy", "viol", "cpu_us"]

const HOLD0 := 2040
const HOLD1 := 2400
const HOLD_MEASURE0 := 2070


static func new_log() -> Dictionary:
	var d: Dictionary = {}
	for c in COLS:
		d[c] = []
	return d


static func record(rec: Dictionary, sim, cpu_us: float) -> void:
	var tip: Vector2 = sim.chain_b.tip()
	var pf = sim.params["freq"]
	var row: Array = [sim.time, 1.0 if sim.dragging else 0.0, sim.alpha_eff,
		sim.a.x.x, sim.a.x.y, sim.b.x.x, sim.b.x.y, sim.r_target_clean.x, sim.r_target_clean.y,
		sim.err_clean, float(sim.schmitt.tier), float(sim.schmitt_naive.tier), sim.speed,
		sim.f_out, pf.lo, pf.hi, pf.value, sim.amp_out, sim.firm_out, tip.x, tip.y,
		float(sim.env_violations_tick), cpu_us]
	for i in range(COLS.size()):
		rec[COLS[i]].append(row[i])


static func _rms(xs: Array) -> float:
	if xs.is_empty():
		return 0.0
	var s: float = 0.0
	for x in xs:
		s += float(x) * float(x)
	return sqrt(s / float(xs.size()))


static func _mean(xs: Array) -> float:
	if xs.is_empty():
		return 0.0
	var s: float = 0.0
	for x in xs:
		s += float(x)
	return s / float(xs.size())


static func _pct(xs: Array, q: float) -> float:
	if xs.is_empty():
		return 0.0
	var c: Array = xs.duplicate()
	c.sort()
	return float(c[int(round(q * float(c.size() - 1)))])


static func _max_dv(rec: Dictionary, dt: float, i0: int, i1: int) -> float:
	var m: float = 0.0
	for pair in [["ax", "ay"], ["bx", "by"]]:
		var xs: Array = rec[pair[0]]
		var ys: Array = rec[pair[1]]
		for i in range(maxi(i0, 2), i1):
			var dvx: float = ((xs[i] - xs[i - 1]) - (xs[i - 1] - xs[i - 2])) / dt
			var dvy: float = ((ys[i] - ys[i - 1]) - (ys[i - 1] - ys[i - 2])) / dt
			m = maxf(m, sqrt(dvx * dvx + dvy * dvy))
	return m


static func _jerks(rec: Dictionary, dt: float) -> Array:
	var out: Array = []
	var n: int = rec["t"].size()
	var dt3: float = dt * dt * dt
	for pair in [["ax", "ay"], ["bx", "by"]]:
		var xs: Array = rec[pair[0]]
		var ys: Array = rec[pair[1]]
		for i in range(3, n):
			var jx: float = (xs[i] - 3.0 * xs[i - 1] + 3.0 * xs[i - 2] - xs[i - 3]) / dt3
			var jy: float = (ys[i] - 3.0 * ys[i - 1] + 3.0 * ys[i - 2] - ys[i - 3]) / dt3
			out.append(sqrt(jx * jx + jy * jy))
	return out


static func _switches(tiers: Array, i0: int, i1: int) -> int:
	var c: int = 0
	for i in range(i0 + 1, i1):
		if tiers[i] != tiers[i - 1]:
			c += 1
	return c


static func _transition_time(alphas: Array, start: int, target: float, dt: float) -> float:
	for i in range(start, alphas.size()):
		if absf(float(alphas[i]) - target) <= 0.02:
			return float(i - start + 1) * dt
	return -1.0


static func compute(rec: Dictionary, rec_naive: Dictionary, dt: float, has_cpu: bool) -> Dictionary:
	var n: int = rec["t"].size()
	var drag: Array = rec["dragging"]
	var errs: Array = []
	var tspeeds: Array = []
	for i in range(n):
		var moving_window: bool = drag[i] > 0.5 and not (i >= HOLD0 and i < HOLD1)
		if not moving_window:
			continue
		errs.append(rec["err"][i])
		if i > 0 and drag[i - 1] > 0.5:
			var dx: float = (rec["rtx"][i] - rec["rtx"][i - 1]) / dt
			var dy: float = (rec["rty"][i] - rec["rty"][i - 1]) / dt
			tspeeds.append(sqrt(dx * dx + dy * dy))
	var err_rms: float = _rms(errs)
	var tspeed_rms: float = _rms(tspeeds)
	var lag_s: float = err_rms / maxf(tspeed_rms, 1e-9)

	var hold_max: float = 0.0
	for i in range(HOLD_MEASURE0, HOLD1):
		hold_max = maxf(hold_max, float(rec["err"][i]))

	var t_trans: float = _transition_time(rec["alpha"], 600, 1.0, dt)
	var t_trans2: float = _transition_time(rec["alpha"], 3000, 0.0, dt)
	var dv_pre: float = _max_dv(rec, dt, 540, 600)
	var dv_post: float = _max_dv(rec, dt, 600, 660)
	var dv_ratio: float = dv_post / maxf(dv_pre, 1e-9)
	var dv_pre_n: float = _max_dv(rec_naive, dt, 540, 600)
	var dv_post_n: float = _max_dv(rec_naive, dt, 600, 660)
	var dv_ratio_n: float = dv_post_n / maxf(dv_pre_n, 1e-9)

	var j: Array = _jerks(rec, dt)
	var jn: Array = _jerks(rec_naive, dt)
	var jerk_rms: float = _rms(j)
	var jerk_rms_n: float = _rms(jn)
	var jerk_ratio: float = jerk_rms / maxf(jerk_rms_n, 1e-9)

	var sw: int = _switches(rec["tier"], 1440, 2040)
	var sw_n: int = _switches(rec["tier_naive"], 1440, 2040)

	var settle: float = -1.0
	for i in range(2430, 2580):
		var width: float = float(rec["freq_hi"][i]) - float(rec["freq_lo"][i])
		if absf(float(rec["freq"][i]) - 1.6) <= 0.02 * width:
			settle = float(i - 2430 + 1) * dt
			break

	var rel_step: float = 0.0
	for i in range(2580, 2760):
		var w2: float = float(rec["freq_hi"][i]) - float(rec["freq_lo"][i])
		rel_step = maxf(rel_step, absf(float(rec["freq"][i]) - float(rec["freq"][i - 1])) / maxf(w2, 1e-9))

	var viol: int = 0
	for i in range(n):
		if float(rec["viol"][i]) > 0.0:
			viol += 1

	var fmin: float = 1e9
	var fmax: float = -1e9
	for i in range(720, 1320):
		fmin = minf(fmin, float(rec["freq"][i]))
		fmax = maxf(fmax, float(rec["freq"][i]))
	var util: float = (fmax - fmin) / (2.2 - 0.4)

	var cpu_mean = null
	var cpu_p99 = null
	if has_cpu:
		cpu_mean = _mean(rec["cpu_us"])
		cpu_p99 = _pct(rec["cpu_us"], 0.99)

	var crit: Dictionary = {}
	crit["C1_lag_s"] = _c(lag_s, 0.10, lag_s <= 0.10)
	crit["C2_hold_err_max_px"] = _c(hold_max, 1.0, hold_max <= 1.0)
	crit["C3_alpha_transition_s"] = _c(t_trans, 0.60, t_trans >= 0.0 and t_trans <= 0.60)
	crit["C4_pose_jump_dv_ratio"] = _c(dv_ratio, 2.0, dv_ratio <= 2.0)
	crit["C5_jerk_ratio_vs_naive"] = _c(jerk_ratio, 0.25, jerk_ratio <= 0.25)
	crit["C6_tier_switches"] = _c(sw, 2, sw <= 2)
	crit["C7_manual_settle_s"] = _c(settle, 0.30, settle >= 0.0 and settle <= 0.30)
	crit["C8_release_step_frac"] = _c(rel_step, 0.02, rel_step <= 0.02)
	crit["C9_envelope_violations"] = _c(viol, 0, viol == 0)
	if has_cpu:
		crit["C10_cpu_us_mean_p99"] = _c([cpu_mean, cpu_p99], [250, 1000], cpu_mean <= 250.0 and cpu_p99 <= 1000.0)
	else:
		crit["C10_cpu_us_mean_p99"] = _c(null, [250, 1000], null)

	return {
		"ticks": n,
		"sim_seconds": float(n) * dt,
		"rel_err_rms_px": err_rms,
		"target_speed_rms_px_s": tspeed_rms,
		"lag_equiv_s": lag_s,
		"hold_err_max_px": hold_max,
		"alpha_transition_0to1_s": t_trans,
		"alpha_transition_05to0_s": t_trans2,
		"dv_max_pre_px_s": dv_pre,
		"dv_max_post_px_s": dv_post,
		"dv_ratio": dv_ratio,
		"naive_dv_ratio": dv_ratio_n,
		"naive_dv_max_post_px_s": dv_post_n,
		"jerk_rms_px_s3": jerk_rms,
		"jerk_p99_px_s3": _pct(j, 0.99),
		"naive_jerk_rms_px_s3": jerk_rms_n,
		"naive_jerk_p99_px_s3": _pct(jn, 0.99),
		"jerk_ratio": jerk_ratio,
		"tier_switches_hysteresis": sw,
		"tier_switches_single_threshold": sw_n,
		"manual_settle_s": settle,
		"release_max_step_frac": rel_step,
		"envelope_violation_ticks": viol,
		"freq_envelope_utilization_fast_phase": util,
		"cpu_us_mean": cpu_mean,
		"cpu_us_p99": cpu_p99,
		"criteria": crit,
	}


static func _c(value, threshold, passed) -> Dictionary:
	return {"value": value, "threshold": threshold, "pass": passed}
