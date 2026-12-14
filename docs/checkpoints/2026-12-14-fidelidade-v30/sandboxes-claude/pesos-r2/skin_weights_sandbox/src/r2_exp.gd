extends RefCounted
## Rodada 2 — experimentos D (diagnóstico), T (transferência) e R (regressão).
## Critérios: CRITERIOS_R2.md (hash em results/PREREG_R2_SHA256.txt).

const SK = preload("res://src/sk.gd")
const GEO = preload("res://src/geo.gd")
const EXP = preload("res://src/exp.gd")
const XF = preload("res://src/xfer.gd")
const GRID = preload("res://src/grid.gd")
const DG = preload("res://src/r2_diag.gd")
const X2 = preload("res://src/r2_xfer.gd")
const NB := 17
const REGIONS := ["abdomen", "peito", "coxa", "canela", "pe", "braco", "antebraco"]
const VARIANTS := ["euclidiano", "pose_ref", "visibilidade"]
const METHODS := ["projecao", "projecao_regiao", "robusta", "consistente", "robusta_consistente"]


static func say(msg: String) -> void:
	print(msg)


# ------------------------------------------------------------------ D
static func d_experiment(sk: Dictionary, meshes: Dictionary) -> Dictionary:
	var out := {}
	for mk: String in ["loA", "hiA"]:
		var m: Dictionary = meshes[mk]
		var grid = DG.make_grid(m)
		var Wt := GEO.truth_weights(sk, m, GEO.B_TRUE)
		var inj := EXP.inject_faults(sk, m, Wt)
		var Wf: PackedFloat64Array = inj["W"]
		var nv: int = (m["pos"] as PackedVector3Array).size()
		var bad := PackedByteArray()
		bad.resize(nv)
		bad.fill(0)
		for k: String in inj["F"]:
			for i in (inj["F"][k] as PackedInt32Array):
				bad[i] = 1
		out[mk] = {}
		for v: String in VARIANTS:
			var t0 := Time.get_ticks_usec()
			var pre := {}
			if v != "pose_ref":
				pre = DG.precompute(sk, m, v, grid)
			var d0 := DG.diagnose(sk, m, Wt, v, pre)
			var d1 := DG.diagnose(sk, m, Wf, v, pre)
			var fl: PackedByteArray = d1["flagged"]
			var dm: PackedByteArray = d1["dominated"]
			var per := {}
			var allrec := true
			for k: String in inj["F"]:
				var idx: PackedInt32Array = inj["F"][k]
				var hit := 0
				var dom := 0
				for i in idx:
					hit += fl[i]
					dom += dm[i]
				var rec := float(hit) / maxi(idx.size(), 1)
				per[k] = {"n": idx.size(), "recall": rec, "dominados": dom}
				if hit != idx.size():
					allrec = false
			var tp := 0
			var fp := 0
			for i in nv:
				if fl[i] == 1:
					if bad[i] == 1:
						tp += 1
					else:
						fp += 1
			var prec := float(tp) / maxi(tp + fp, 1)
			var ok := prec >= 0.90 and allrec
			out[mk][v] = {"precisao": prec, "verdadeiros_pos": tp, "falsos_pos": fp, "por_defeito": per,
				"fp_verdade": EXP.count_bytes(d0["flagged"]), "fp_verdade_por_regiao": EXP.flags_by_region(m, d0),
				"sem_osso_visivel": pre.get("sem_osso_visivel", 0), "passa": ok,
				"tempo_s": (Time.get_ticks_usec() - t0) / 1e6}
			say("[D] %s %s passa=%s prec=%.3f FPverdade=%d" % [mk, v, str(ok), prec, EXP.count_bytes(d0["flagged"])])
	var passing: Array = []
	for v: String in VARIANTS:
		if out["loA"][v]["passa"] and out["hiA"][v]["passa"]:
			passing.append(v)
	var rec := "nenhuma"
	if not passing.is_empty():
		var best := -1.0
		for v: String in passing:
			best = maxf(best, minf(out["loA"][v]["precisao"], out["hiA"][v]["precisao"]))
		var ties: Array = passing.filter(func(v): return best - minf(out["loA"][v]["precisao"], out["hiA"][v]["precisao"]) <= 0.01)
		rec = "visibilidade" if ties.has("visibilidade") else ties[0]
	out["_veredito"] = {"passam": passing, "recomendado": rec}
	return out


# ------------------------------------------------------------------ T
static func seam_mask(sk: Dictionary, tgt: Dictionary) -> PackedByteArray:
	var specs := GEO.parts_spec(sk)
	var pos: PackedVector3Array = tgt["pos"]
	var part: PackedInt32Array = tgt["part"]
	var out := PackedByteArray()
	for i in pos.size():
		var n: String = specs[part[i]]["name"]
		var ok := (n == "torso" or n.begins_with("leg")) and absf(pos[i].y - 0.97) <= 0.06
		out.append(1 if ok else 0)
	return out


static func t_experiment(sk: Dictionary, meshes: Dictionary, pc: Dictionary, dvar: String) -> Dictionary:
	var cases := {"alta_baixa_A": ["hi0", "loA"], "alta_baixa_B": ["hi0", "loB"], "baixa_alta_A": ["lo0", "hiA"]}
	var names: Array = []
	for m: String in METHODS:
		names.append(m)
		names.append(m + "_mg")
	var out := {}
	for cname: String in cases:
		var src: Dictionary = meshes[cases[cname][0]]
		var tgt: Dictionary = meshes[cases[cname][1]]
		var tpos: PackedVector3Array = tgt["pos"]
		var region: PackedInt32Array = tgt["region"]
		var Ws := GEO.truth_weights(sk, src, GEO.B_TRUE)
		var Wt := GEO.truth_weights(sk, tgt, GEO.B_TRUE)
		var t0 := Time.get_ticks_usec()
		var sgrid = GRID.new()
		sgrid.build_tris(src, 0.03)
		var m_un := X2.match_all(src, tgt, sgrid, false)
		var m_rg := X2.match_all(src, tgt, sgrid, true)
		var g := X2.src_graph(src)
		var ring2 := GEO.k_ring(tgt, 2)
		var m_cs := X2.consistency(src, tgt, m_un, g, ring2)
		var G := X2.gradients(src, Ws)
		var t_common := (Time.get_ticks_usec() - t0) / 1e6
		var tgrid = DG.make_grid(tgt)
		var pre := {}
		if dvar != "pose_ref":
			pre = DG.precompute(sk, tgt, dvar, tgrid)
		var base_flags := EXP.count_bytes(DG.diagnose(sk, tgt, Wt, dvar, pre)["flagged"])
		var seam := seam_mask(sk, tgt)
		var truth_posed := {}
		for p: String in SK.POSES:
			truth_posed[p] = SK.lbs(tpos, Wt, pc[EXP.pc_key(p, 1.0)])
		out[cname] = {"_comum": {"consistencia": m_cs["info"], "marcados_verdade": base_flags,
			"n_costura": EXP.count_bytes(seam), "tempo_matches_s": t_common, "h_src": g["h"]}}
		for name: String in names:
			var mg := name.ends_with("_mg")
			var base := name.substr(0, name.length() - 3) if mg else name
			var mm: Dictionary = m_un
			if base == "projecao_regiao":
				mm = m_rg
			elif base == "consistente" or base == "robusta_consistente":
				mm = m_cs
			var W := X2.weights_from(src, Ws, G, mm, mg)
			var info := {}
			if base.begins_with("robusta"):
				var okf := X2.robust_flags(src, tgt, mm)
				var nm := 0
				for v in okf:
					if v == 0:
						nm += 1
				W = XF.inpaint(tgt, W, okf)
				info["nao_casados"] = nm
			var sums := PackedFloat64Array()
			var cnt := PackedInt32Array()
			var dmax := PackedFloat64Array()
			sums.resize(7); cnt.resize(7); dmax.resize(7)
			sums.fill(0.0); cnt.fill(0); dmax.fill(0.0)
			for i in tpos.size():
				var tv := 0.0
				for b in NB:
					tv += absf(W[i * NB + b] - Wt[i * NB + b])
				sums[region[i]] += 0.5 * tv
				cnt[region[i]] += 1
			var seam_max := 0.0
			for p: String in SK.POSES:
				var posed := SK.lbs(tpos, W, pc[EXP.pc_key(p, 1.0)])
				var tpz: PackedVector3Array = truth_posed[p]
				for i in tpos.size():
					var d := posed[i].distance_to(tpz[i]) * 100.0
					dmax[region[i]] = maxf(dmax[region[i]], d)
					if seam[i] == 1:
						seam_max = maxf(seam_max, d)
			var nflag := EXP.count_bytes(DG.diagnose(sk, tgt, W, dvar, pre)["flagged"])
			var regs := {}
			var c1 := true
			var c2 := true
			var wm := 0.0
			var wd := 0.0
			for r in 7:
				var em := sums[r] / maxi(cnt[r], 1)
				regs[REGIONS[r]] = {"erro_peso_medio": em, "deform_max_cm": dmax[r]}
				c1 = c1 and em <= 0.02
				c2 = c2 and dmax[r] <= 1.0
				wm = maxf(wm, em)
				wd = maxf(wd, dmax[r])
			var c3 := seam_max <= 1.0
			var c4 := nflag <= base_flags
			out[cname][name] = {"regioes": regs, "costura_max_cm": seam_max, "marcados": nflag,
				"condicoes": {"c1": c1, "c2": c2, "c3": c3, "c4": c4}, "passa": c1 and c2 and c3 and c4, "info": info}
			say("[T] %s %s passa=%s pesoMed=%.4f defMax=%.3f costura=%.3f marc=%d/%d" % [cname, name,
				str(c1 and c2 and c3 and c4), wm, wd, seam_max, nflag, base_flags])
	var passing: Array = []
	var worst := {}
	var worst_seam := {}
	var worst_w := {}
	for n: String in names:
		var all_ok := true
		var wd := 0.0
		var ws := 0.0
		var ww := 0.0
		for c: String in cases:
			all_ok = all_ok and out[c][n]["passa"]
			ws = maxf(ws, out[c][n]["costura_max_cm"])
			for rn: String in REGIONS:
				wd = maxf(wd, out[c][n]["regioes"][rn]["deform_max_cm"])
				ww = maxf(ww, out[c][n]["regioes"][rn]["erro_peso_medio"])
		worst[n] = wd
		worst_seam[n] = ws
		worst_w[n] = ww
		if all_ok:
			passing.append(n)
	var rec := "nenhum"
	if not passing.is_empty():
		var pool: Array = passing.filter(func(n): return not n.begins_with("projecao_regiao"))
		if pool.is_empty():
			pool = passing
		var best := INF
		for n: String in pool:
			best = minf(best, worst[n])
		var ties: Array = pool.filter(func(n): return worst[n] - best <= 0.05)
		ties.sort_custom(func(x, y): return _simpl(x) < _simpl(y))
		rec = ties[0]
	out["_veredito"] = {"passam": passing, "recomendado": rec, "pior_deform_cm": worst,
		"pior_costura_cm": worst_seam, "pior_peso_medio": worst_w}
	return out


static func _simpl(n: String) -> int:
	return (2 if n.ends_with("_mg") else 0) + (1 if n.begins_with("robusta") else 0)


# ------------------------------------------------------------------ R
static func regression(sk: Dictionary, meshes: Dictionary, pc: Dictionary) -> Dictionary:
	var e3 := EXP.e3_limits(sk, meshes["loA"], pc)
	var e5 := EXP.e5_twist()
	var ok: bool = e3["_veredito"]["recomendado"] == "max3_min0.01" and e5["_veredito"]["recomendado"] == "T2_linear"
	return {"E3": e3["_veredito"], "E5": e5["_veredito"], "passa": ok}
