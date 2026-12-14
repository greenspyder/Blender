class_name GraspLane
extends RefCounted
## Roteiro + métricas de UMA mão com a SUA massa, em ciclos contínuos (sem reset).

enum Phase { SETTLE, APPROACH, CLOSE, HOLD, MOVE, PLACE, RELEASE, REPOSITION }

const SETTLE_T := 0.5
const CYCLE_T := 7.4
const APPROACH_SPEED := 0.15
const APPROACH_TIMEOUT := 1.0
const PALM_CONTACT_N := 0.3
const CLOSE_TIMEOUT := 1.2
const CLOSE_TOL := 0.2
const CLOSE_SETTLED_T := 0.1
const HOLD_T := 0.8
const HOLD_MEASURE_T := 0.3
const LIFT := 0.12
const CARRY := 0.15
const PLACE_T := 0.3
const RELEASE_RISE_DELAY := 0.15
const RISE_SPEED := 0.25
const JIGGLE_WINDOW := 1.3
const HOVER_CLEAR := 0.035
const PALM_BOTTOM := 0.016   # |PALM_Y - PALM_R|
const HAND_Z_OFFSET := 0.015
const FORCES := [1.0, 2.5]
const SPEEDS := {"lenta": 0.2, "rapida": 0.6}

var hand: ProcHand
var mass: SoftMass
var label: String
var phase: int = Phase.SETTLE
var phase_t: float = 0.0
var cycle: int = -1
var cycle_start: float = 0.0
var results: Array = []
var vol_err_run_max: float = 0.0

# por ciclo
var cur: Dictionary = {}
var target_f: float = 1.0
var speed_name: String = "lenta"
var base_indent := PackedFloat32Array()
var close_settled_t: float = 0.0
var hold_force_acc := PackedFloat32Array()
var hold_force_n: int = 0
var move_origin := Vector3.ZERO
var move_dir: float = 1.0
var leg_t := PackedFloat32Array()
var com_ref_local := Vector3.ZERO
var com_y0: float = 0.0
var probe := PackedInt32Array()
var jig := PackedFloat32Array()
var prev_x := PackedVector3Array()
var max_frame_disp: float = 0.0
var delta_max_release: float = 0.0
var repos_from := Vector3.ZERO
var repos_t: float = 0.0

var z_offset: float = HAND_Z_OFFSET
var metric_signed: bool = true
var substep_acc: int = 0
var substep_frames: int = 0

func _init(p_hand: ProcHand, p_mass: SoftMass, p_label: String, cfg: Dictionary = {}) -> void:
	hand = p_hand
	mass = p_mass
	label = p_label
	z_offset = float(cfg.get("hand_z_offset", HAND_Z_OFFSET))
	var hp := hover_pos()
	hand.xform = Transform3D(Basis.IDENTITY, hp)
	hand.xform_target = hand.xform
	hand.xform_frame_start = hand.xform
	hand.compute_capsules()

func hover_pos() -> Vector3:
	return Vector3(mass.com.x, mass.top_y() + PALM_BOTTOM + HOVER_CLEAR, mass.com.z + z_offset)

func _go(p: int) -> void:
	phase = p
	phase_t = 0.0

func _set_target(p: Vector3) -> void:
	hand.xform_target = Transform3D(Basis.IDENTITY, p)

## Chamado antes de world.step.
func pre_step(t: float, dt: float) -> void:
	phase_t += dt
	var pos := hand.xform_target.origin
	match phase:
		Phase.SETTLE:
			if t >= SETTLE_T:
				_start_cycle(t)
		Phase.APPROACH:
			hand.mode = ProcHand.Mode.OPEN
			var palm_touch := hand.palm_force_frame() > PALM_CONTACT_N or hand.palm_touching(0.001)
			if palm_touch or phase_t > APPROACH_TIMEOUT:
				cur["approach_timeout"] = not palm_touch
				_go(Phase.CLOSE)
				cur["close_start"] = t
			else:
				_set_target(pos + Vector3(0, -APPROACH_SPEED * dt, 0))
		Phase.CLOSE:
			hand.mode = ProcHand.Mode.CLOSE
			hand.set_target_force(target_f)
			var ok := hand.digits_in_contact() == 5
			if ok:
				for d in range(5):
					if absf(hand.force_f[d] - target_f) > CLOSE_TOL * target_f:
						ok = false
			close_settled_t = close_settled_t + dt if ok else 0.0
			if close_settled_t >= CLOSE_SETTLED_T or phase_t >= CLOSE_TIMEOUT:
				cur["close_time_s"] = phase_t
				cur["close_timeout"] = close_settled_t < CLOSE_SETTLED_T
				cur["digits_in_contact"] = hand.digits_in_contact()
				_go(Phase.HOLD)
		Phase.HOLD:
			if phase_t >= HOLD_T:
				_hold_end_metrics()
				_go(Phase.MOVE)
				move_origin = pos
				move_dir = 1.0 if cycle % 2 == 0 else -1.0
				var v: float = SPEEDS[speed_name]
				leg_t = PackedFloat32Array([LIFT / v, CARRY / v, LIFT / v])
				com_ref_local = mass.com - pos
				com_y0 = mass.com.y
		Phase.MOVE:
			var total := leg_t[0] + leg_t[1] + leg_t[2]
			var tt := minf(phase_t, total)
			var off := Vector3.ZERO
			off.y += LIFT * _ss(clampf(tt / leg_t[0], 0.0, 1.0))
			off.z += move_dir * CARRY * _ss(clampf((tt - leg_t[0]) / leg_t[1], 0.0, 1.0))
			off.y -= LIFT * _ss(clampf((tt - leg_t[0] - leg_t[1]) / leg_t[2], 0.0, 1.0))
			_set_target(move_origin + off)
			if phase_t >= total:
				_go(Phase.PLACE)
		Phase.PLACE:
			if phase_t >= PLACE_T:
				_start_release()
				_go(Phase.RELEASE)
		Phase.RELEASE:
			hand.mode = ProcHand.Mode.OPEN
			if phase_t > RELEASE_RISE_DELAY:
				var hy := hover_pos().y
				_set_target(Vector3(pos.x, minf(pos.y + RISE_SPEED * dt, maxf(hy, pos.y)), pos.z))
			if phase_t >= JIGGLE_WINDOW:
				_release_end_metrics()
				repos_from = hand.xform_target.origin
				repos_t = 0.0
				_go(Phase.REPOSITION)
		Phase.REPOSITION:
			var t_end := cycle_start + CYCLE_T
			var dur := maxf(t_end - (t - phase_t), 0.05)
			var a := _ss(clampf(phase_t / dur, 0.0, 1.0))
			_set_target(repos_from.lerp(hover_pos(), a))
			if t >= t_end:
				_finish_cycle()
				_start_cycle(t)

static func _ss(u: float) -> float:
	return u * u * (3.0 - 2.0 * u)

func _start_cycle(t: float) -> void:
	cycle += 1
	cycle_start = t
	target_f = FORCES[cycle % 2]
	speed_name = "lenta" if (cycle / 2) % 2 == 0 else "rapida"
	cur = {
		"lane": label, "cycle": cycle, "shape": mass.shape_name, "size": mass.size_label,
		"target_force_N": target_f, "speed": speed_name, "t_start": t,
		"max_pen_close_hold_mm": 0.0, "max_pen_move_mm": 0.0, "force_overshoot": 0.0,
		"vol_err_hold": 0.0, "slip_mm": 0.0, "lift_ratio": 0.0,
		"edge_strain_max": 0.0, "frac_strain_hi_max": 0.0, "sag_ratio_max": 0.0,
		"max_pen_close_hold_r1metric_mm": 0.0, "max_pen_move_r1metric_mm": 0.0,
		"inside_events": 0, "vol_err_cycle_max": 0.0,
	}
	substep_acc = 0
	substep_frames = 0
	base_indent.resize(mass.n)
	for i in range(mass.n):
		base_indent[i] = mass.indentation(i)
	cur["rest_extent"] = mass.vertical_extent()
	close_settled_t = 0.0
	hold_force_acc = PackedFloat32Array([0, 0, 0, 0, 0])
	hold_force_n = 0
	hand.set_target_force(0.0)
	_go(Phase.APPROACH)

func _d(i: int) -> float:
	return mass.indentation(i) - base_indent[i]

func _hold_end_metrics() -> void:
	var cd := mass.contact_digit
	var sum := 0.0
	var cnt := 0
	for i in range(mass.n):
		if cd[i] >= 0:
			sum += _d(i)
			cnt += 1
	var mean_ind := sum / float(maxi(cnt, 1))
	var bulge := 0.0
	for i in range(mass.n):
		if cd[i] >= 0 or mass.x[i].y < 0.003:
			continue
		var near := false
		for k in range(mass.nb_off[i], mass.nb_off[i + 1]):
			if cd[mass.nb_idx[k]] >= 0:
				near = true
				break
		if not near:
			bulge = maxf(bulge, -_d(i))
	var crater := 0.0
	var per_digit := []
	for d in range(5):
		var best := -1
		var bd := -1e9
		for i in range(mass.n):
			if cd[i] == d and _d(i) > bd:
				bd = _d(i)
				best = i
		if best < 0 or bd * 1000.0 < GraspCriteria.CRATER_MIN_INDENT_MM:
			per_digit.append(null)
			continue
		var ring := {}
		for k in range(mass.nb_off[best], mass.nb_off[best + 1]):
			var j := mass.nb_idx[k]
			ring[j] = true
			for k2 in range(mass.nb_off[j], mass.nb_off[j + 1]):
				ring[mass.nb_idx[k2]] = true
		ring.erase(best)
		var rs := 0.0
		for j in ring.keys():
			rs += _d(int(j))
		var ratio := 1.0 - (rs / float(maxi(ring.size(), 1))) / bd
		per_digit.append(ratio)
		crater = maxf(crater, ratio)
	var forces := []
	var errs := PackedFloat32Array()
	for d in range(5):
		var fm := hold_force_acc[d] / float(maxi(hold_force_n, 1))
		forces.append(fm)
		var touching := false
		for c in range(hand.cap_r.size()):
			if hand.cap_digit[c] == d and hand.cap_gap[c] < hand.contact_eps:
				touching = true
		if touching:
			errs.append(absf(fm - target_f) / target_f)
	errs.sort()
	var med := INF
	if errs.size() > 0:
		med = errs[errs.size() / 2] if errs.size() % 2 == 1 else 0.5 * (errs[errs.size() / 2 - 1] + errs[errs.size() / 2])
	cur["mean_indent_mm"] = mean_ind * 1000.0
	cur["bulge_mm"] = bulge * 1000.0
	cur["crater_ratio_max"] = crater
	cur["crater_ratio_per_digit"] = per_digit
	cur["force_per_digit_N"] = forces
	cur["force_err_median"] = med
	cur["digits_in_contact_hold_end"] = hand.digits_in_contact()

func _start_release() -> void:
	var cd := mass.contact_digit
	probe = PackedInt32Array()
	delta_max_release = 0.0
	for i in range(mass.n):
		if cd[i] >= 0 and cd[i] != 5:
			probe.append(i)
			delta_max_release = maxf(delta_max_release, _d(i))
	jig = PackedFloat32Array()
	prev_x = mass.x.duplicate()
	max_frame_disp = 0.0

func _release_end_metrics() -> void:
	var a := JiggleAnalysis.analyze(jig, 1.0 / 60.0)
	for k in a.keys():
		cur[k] = a[k]
	var om := TAU * mass.jiggle_hz
	var ideal := delta_max_release * om / 60.0
	cur["delta_max_release_mm"] = delta_max_release * 1000.0
	cur["max_frame_disp_mm"] = max_frame_disp * 1000.0
	cur["pop_ratio"] = (max_frame_disp / ideal) if ideal > 1e-6 else INF

func _finish_cycle() -> void:
	cur["substeps_mean"] = float(substep_acc) / float(maxi(substep_frames, 1))
	cur["retained"] = float(cur["lift_ratio"]) >= GraspCriteria.MIN_LIFT_RATIO
	cur["criteria"] = GraspCriteria.eval_cycle(cur)
	results.append(cur)

## Chamado depois de world.step. Retorna custo de medição em µs.
func post_step(_t: float, _dt: float, nsub: int) -> int:
	var t0 := Time.get_ticks_usec()
	# métrica primária r2 (sinal por feição global + pseudonormal); r1 reportada à parte
	var pen := mass.measure_contacts_signed(hand, hand.contact_eps)
	var pen_r1 := mass.measure_contacts_r1(hand, hand.contact_eps, false)
	var verr := absf(mass._signed_volume(mass.x) / mass.rest_volume - 1.0)
	vol_err_run_max = maxf(vol_err_run_max, verr)
	if cycle >= 0:
		substep_acc += nsub
		substep_frames += 1
		cur["vol_err_cycle_max"] = maxf(cur["vol_err_cycle_max"], verr)
		for c in range(hand.cap_r.size()):
			cur["inside_events"] = int(cur["inside_events"]) + hand.cap_inside[c]
	match phase:
		Phase.CLOSE, Phase.HOLD:
			cur["max_pen_close_hold_mm"] = maxf(cur["max_pen_close_hold_mm"], pen)
			cur["max_pen_close_hold_r1metric_mm"] = maxf(cur["max_pen_close_hold_r1metric_mm"], pen_r1)
			for d in range(5):
				if target_f > 0.0:
					cur["force_overshoot"] = maxf(cur["force_overshoot"], hand.force_f[d] / target_f)
			if phase == Phase.HOLD:
				cur["vol_err_hold"] = maxf(cur["vol_err_hold"], verr)
				if phase_t >= HOLD_T - HOLD_MEASURE_T:
					for d in range(5):
						hold_force_acc[d] += hand.force_frame[d]
					hold_force_n += 1
		Phase.MOVE, Phase.PLACE:
			cur["max_pen_move_mm"] = maxf(cur["max_pen_move_mm"], pen)
			cur["max_pen_move_r1metric_mm"] = maxf(cur["max_pen_move_r1metric_mm"], pen_r1)
			var loc := mass.com - hand.xform.origin
			cur["slip_mm"] = maxf(cur["slip_mm"], (loc - com_ref_local).length() * 1000.0)
			cur["lift_ratio"] = maxf(cur["lift_ratio"], (mass.com.y - com_y0) / LIFT)
			var st := mass.edge_strain_stats(GraspCriteria.STRAIN_HI)
			cur["edge_strain_max"] = maxf(cur["edge_strain_max"], st.x)
			cur["frac_strain_hi_max"] = maxf(cur["frac_strain_hi_max"], st.y)
			cur["sag_ratio_max"] = maxf(cur["sag_ratio_max"], mass.vertical_extent() / maxf(cur["rest_extent"], 1e-6))
		Phase.RELEASE:
			if phase_t <= JIGGLE_WINDOW + 1e-6:
				var s := 0.0
				for i in probe:
					s += _d(i)
				jig.append(s / float(maxi(probe.size(), 1)))
				for i in range(mass.n):
					max_frame_disp = maxf(max_frame_disp, (mass.x[i] - prev_x[i]).length())
				prev_x = mass.x.duplicate()
	return Time.get_ticks_usec() - t0

## Janela de rastro: primeiro agarre (ciclo 0) da aproximação até 1 s de transporte.
func tracing_now() -> bool:
	if cycle != 0:
		return false
	return phase in [Phase.APPROACH, Phase.CLOSE, Phase.HOLD] or (phase == Phase.MOVE and phase_t < 1.0)

func phase_name() -> String:
	return Phase.keys()[phase]
