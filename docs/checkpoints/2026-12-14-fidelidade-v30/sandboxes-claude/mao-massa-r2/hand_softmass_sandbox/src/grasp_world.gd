class_name GraspWorld
extends RefCounted
## Mundo: pares mão/massa independentes (cada mão só toca a sua massa), chão em y = 0.
## Laço XPBD "small steps" (Macklin et al. 2019): N subpassos, 1 iteração por subpasso.
## Rodada 2: subpassos adaptativos (travessia por subpasso ≤ 0,25·r_min, entre 4 e 12) e rastro
## por subpasso/estágio para diagnóstico.

var hands: Array[ProcHand] = []
var masses: Array[SoftMass] = []
var substeps: int = 4
var adaptive_substeps: bool = false
var min_substeps: int = 4
var max_substeps: int = 12
var travel_frac: float = 0.25
var gravity := Vector3(0.0, -9.81, 0.0)
var mu_s: float = 0.9
var mu_k: float = 0.7
var cand_margin: float = 0.012
var last_substeps: int = 4

# rastro
var trace_on := PackedByteArray()     # por par
var trace_label: Array[String] = []
var trace_rows: Array = []
var frame_index: int = 0
var t_now: float = 0.0

func apply_cfg(cfg: Dictionary) -> void:
	adaptive_substeps = bool(cfg.get("adaptive_substeps", false))

func add_pair(hand: ProcHand, mass: SoftMass) -> void:
	hands.append(hand)
	masses.append(mass)
	trace_on.append(0)
	trace_label.append("")

## Escrita via método (PackedByteArray tem cópia-na-escrita; escrever de fora não persiste).
func set_trace(k: int, on: bool, label: String) -> void:
	trace_on[k] = 1 if on else 0
	trace_label[k] = label

func _choose_substeps(dt: float) -> int:
	if not adaptive_substeps:
		return substeps
	var need := min_substeps
	for hand in hands:
		var travel := hand.max_capsule_travel(hand.xform_frame_start, hand.xform_target)
		# fechamento de dedo: velocidade angular máx × alavanca (~0,1 m)
		travel += maxf(hand.close_speed, hand.open_speed) * 0.1 * dt
		var lim := travel_frac * hand.min_radius()
		need = maxi(need, int(ceil(travel / maxf(lim, 1e-6))))
	return clampi(need, min_substeps, max_substeps)

func step(dt: float) -> void:
	for k in range(hands.size()):
		var hand := hands[k]
		var m := masses[k]
		hand.begin_frame()
		var saved := hand.xform
		hand.xform = hand.xform_target
		hand.compute_capsules()
		var travel := (hand.xform_target.origin - hand.xform_frame_start.origin).length()
		m.gather_candidates(hand, cand_margin + travel)
		hand.xform = saved
		hand.compute_capsules()
		m.update_shape_match()
		m.tracing = trace_on[k] != 0
	var ns := _choose_substeps(dt)
	last_substeps = ns
	var h := dt / float(ns)
	var inv_sub := 1.0 / float(ns)
	for s in range(ns):
		var alpha := float(s + 1) * inv_sub
		for k in range(hands.size()):
			var hand := hands[k]
			var m := masses[k]
			var tr := trace_on[k] != 0
			hand.begin_substep(alpha)
			var st := []
			if tr:
				m.trace_snap()
			m.predict(h, gravity)
			if tr: st.append(m.trace_stage())
			m.solve_edges(h)
			if tr: st.append(m.trace_stage())
			m.solve_strain_limit()
			if tr: st.append(m.trace_stage())
			m.solve_volume(h)
			if tr: st.append(m.trace_stage())
			m.solve_ground(h)
			if tr: st.append(m.trace_stage())
			m.collide_hand(hand, h, mu_s, mu_k)
			if tr: st.append(m.trace_stage())
			m.end_substep(h)
			hand.control(h, inv_sub)
			if tr:
				trace_rows.append(_trace_row(k, s, ns, h, st))
	frame_index += 1
	t_now += dt

const STAGES := ["pred", "edges", "strain", "vol", "ground", "coll"]

func _trace_row(k: int, s: int, ns: int, h: float, st: Array) -> Dictionary:
	var hand := hands[k]
	var m := masses[k]
	var row := {"t": t_now + float(s + 1) * h, "frame": frame_index, "sub": s, "nsub": ns, "pair": trace_label[k]}
	for i in range(STAGES.size()):
		var v: Vector2 = st[i]
		row["dx_" + STAGES[i] + "_mm"] = v.x * 1000.0
		row["volerr_" + STAGES[i]] = v.y
	row["strain_max"] = m.edge_strain_stats(0.2).x
	# grupos: 0..4 dígitos, 5 palma
	for g in range(6):
		var f := 0.0
		var sdmin := 1e9
		var ins := 0
		var pmax := 0.0
		var beh := 0
		for c in range(hand.cap_r.size()):
			var dg := hand.cap_digit[c]
			if (g == 5 and dg >= 0) or (g < 5 and dg != g):
				continue
			f += hand.cap_force[c]
			sdmin = minf(sdmin, hand.cap_sd[c] - hand.cap_r[c])
			ins += hand.cap_inside[c]
			pmax = maxf(pmax, hand.cap_maxpush[c])
			beh += hand.cap_behind[c]
		var nm := "palma" if g == 5 else "d%d" % g
		row[nm + "_F_raw"] = f
		row[nm + "_F_ctrl"] = hand.force_f[g] if g < 5 else 0.0
		row[nm + "_theta"] = (hand.theta[g * 3] + hand.theta[g * 3 + 1] + hand.theta[g * 3 + 2]) if g < 5 else 0.0
		row[nm + "_clear_mm"] = sdmin * 1000.0     # distância eixo->superfície menos r (negativo = penetração)
		row[nm + "_inside"] = ins
		row[nm + "_push_mm"] = pmax * 1000.0
		row[nm + "_behind_r1"] = beh
	return row
