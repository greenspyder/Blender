extends RefCounted
## Experimentos E1..E5 e métricas. Espelho de tools/ref_python/sandbox_ref.py.
## Critérios: ver CRITERIOS.md (pré-registrados, hash em results/PREREG_SHA256.txt).

const SK = preload("res://src/sk.gd")
const GEO = preload("res://src/geo.gd")
const XF = preload("res://src/xfer.gd")
const NB := 17
const REGIONS := ["abdomen", "peito", "coxa", "canela", "pe", "braco", "antebraco"]
const ALPHAS := [0.25, 0.5, 0.75, 1.0]
const TAU_W := 0.10
const REGION_CHAIN := {
	0: ["pelvis", "spine", "chest"], 1: ["spine", "chest"], 2: ["thigh", "shin"],
	3: ["thigh", "shin", "foot"], 4: ["shin", "foot"], 5: ["clav", "upperarm", "forearm"],
	6: ["upperarm", "forearm", "hand"]}


static func say(msg: String) -> void:
	print(msg)


# ------------------------------------------------------------------ utilitários
static func percentile(arr: PackedFloat64Array, q: float) -> float:
	if arr.is_empty():
		return NAN
	var a := arr.duplicate()
	a.sort()
	var idx := q / 100.0 * (a.size() - 1)
	var lo := floori(idx)
	var hi := mini(lo + 1, a.size() - 1)
	var t := idx - lo
	return a[lo] * (1.0 - t) + a[hi] * t


static func mean(arr: PackedFloat64Array) -> float:
	if arr.is_empty():
		return NAN
	var s := 0.0
	for v in arr:
		s += v
	return s / arr.size()


static func pose_cache(sk: Dictionary) -> Dictionary:
	var pc := {}
	for p: String in SK.POSES:
		for a: float in ALPHAS:
			pc[p + "@" + str(a)] = SK.fk(sk, SK.local_rotations(sk, p, a))
	return pc


static func pc_key(p: String, a: float) -> String:
	return p + "@" + str(a)


static func chain_bones(sk: Dictionary, reg: int, side: int) -> Array:
	var sfx := "_R" if side == 2 else "_L"
	var out: Array = []
	for n: String in REGION_CHAIN[reg]:
		if sk["index"].has(n):
			out.append(SK.bi(sk, n))
		else:
			out.append(SK.bi(sk, n + sfx))
	return out


# ------------------------------------------------------------------ métricas
static func deform_stats(mesh: Dictionary, a: PackedVector3Array, b: PackedVector3Array) -> Dictionary:
	var region: PackedInt32Array = mesh["region"]
	var mx := PackedFloat64Array()
	var sm := PackedFloat64Array()
	var ct := PackedInt32Array()
	mx.resize(7); sm.resize(7); ct.resize(7)
	mx.fill(0.0); sm.fill(0.0); ct.fill(0)
	for i in a.size():
		var d := a[i].distance_to(b[i]) * 100.0
		var r := region[i]
		mx[r] = maxf(mx[r], d)
		sm[r] += d
		ct[r] += 1
	var out := {}
	for r in 7:
		out[REGIONS[r]] = {"max_cm": mx[r], "mean_cm": sm[r] / maxi(ct[r], 1)}
	return out


static func radial_ratio(sk: Dictionary, mesh: Dictionary, posed: PackedVector3Array, f: Dictionary) -> PackedFloat64Array:
	var pos: PackedVector3Array = mesh["pos"]
	var region: PackedInt32Array = mesh["region"]
	var side: PackedInt32Array = mesh["side"]
	var ph: PackedVector3Array = f["ph"]
	var pt: PackedVector3Array = f["pt"]
	var cache := {}
	var out := PackedFloat64Array()
	out.resize(pos.size())
	for i in pos.size():
		var key := region[i] * 10 + side[i]
		if not cache.has(key):
			cache[key] = chain_bones(sk, region[i], side[i])
		var rr := INF
		var rp := INF
		for b: int in cache[key]:
			rr = minf(rr, SK.seg_dist(pos[i], sk["heads"][b], sk["tails"][b]))
			rp = minf(rp, SK.seg_dist(posed[i], ph[b], pt[b]))
		out[i] = rp / maxf(rr, 1e-6)
	return out


static func region_metrics(sk: Dictionary, mesh: Dictionary, W: PackedFloat64Array, f: Dictionary) -> Dictionary:
	var pos: PackedVector3Array = mesh["pos"]
	var tris: PackedInt32Array = mesh["tris"]
	var edges: PackedInt32Array = mesh["edges"]
	var region: PackedInt32Array = mesh["region"]
	var posed := SK.lbs(pos, W, f)
	var rr := radial_ratio(sk, mesh, posed, f)
	var rg: Array = f["rg"]
	var buckets_r: Array = []
	var buckets_e: Array = []
	var tri_n := PackedInt32Array()
	var tri_f := PackedInt32Array()
	tri_n.resize(7); tri_f.resize(7); tri_n.fill(0); tri_f.fill(0)
	for r in 7:
		buckets_r.append(PackedFloat64Array())
		buckets_e.append(PackedFloat64Array())
	for i in pos.size():
		var arr: PackedFloat64Array = buckets_r[region[i]]
		arr.append(rr[i])
		buckets_r[region[i]] = arr
	for t in range(0, tris.size(), 3):
		var a := tris[t]
		var b := tris[t + 1]
		var c := tris[t + 2]
		var n0 := (pos[b] - pos[a]).cross(pos[c] - pos[a])
		var n1 := (posed[b] - posed[a]).cross(posed[c] - posed[a])
		var dom := 0
		var best := -1.0
		for bb in NB:
			var s := W[a * NB + bb] + W[b * NB + bb] + W[c * NB + bb]
			if s > best:
				best = s
				dom = bb
		var expn: Vector3 = (rg[dom] as Basis) * n0
		var r := region[a]
		tri_n[r] += 1
		if n1.dot(expn) < 0.0:
			tri_f[r] += 1
	for e in range(0, edges.size(), 2):
		var a := edges[e]
		var b := edges[e + 1]
		var ratio := posed[a].distance_to(posed[b]) / pos[a].distance_to(pos[b])
		var arr: PackedFloat64Array = buckets_e[region[a]]
		arr.append(ratio)
		buckets_e[region[a]] = arr
	var out := {}
	for r in 7:
		out[REGIONS[r]] = {
			"radial_p5": percentile(buckets_r[r], 5.0),
			"radial_media": mean(buckets_r[r]),
			"invertidos_frac": float(tri_f[r]) / maxi(tri_n[r], 1),
			"aresta_p1": percentile(buckets_e[r], 1.0)}
	return out


static func passes_c2(m: Dictionary) -> bool:
	return m["radial_p5"] >= 0.85 and m["invertidos_frac"] <= 0.005 and m["aresta_p1"] >= 0.30


# ------------------------------------------------------------------ diagnóstico (C4)
static func diagnose(sk: Dictionary, mesh: Dictionary, W: PackedFloat64Array) -> Dictionary:
	var pos: PackedVector3Array = mesh["pos"]
	var H: Array = sk["hops"]
	var flagged := PackedByteArray()
	var dominated := PackedByteArray()
	flagged.resize(pos.size()); dominated.resize(pos.size())
	flagged.fill(0); dominated.fill(0)
	var D := PackedFloat64Array()
	D.resize(NB)
	for i in pos.size():
		var near := 0
		for b in NB:
			D[b] = SK.seg_dist(pos[i], sk["heads"][b], sk["tails"][b])
			if D[b] < D[near]:
				near = b
		var dmin := D[near]
		var lim := maxf(2.5 * dmin, dmin + 0.10)
		var hrow: PackedInt32Array = H[near]
		var o := i * NB
		var dom := 0
		for b in NB:
			if W[o + b] > W[o + dom]:
				dom = b
		for b in NB:
			if W[o + b] >= TAU_W and (hrow[b] >= 2 or D[b] > lim):
				flagged[i] = 1
				if b == dom:
					dominated[i] = 1
	return {"flagged": flagged, "dominated": dominated}


static func flags_by_region(mesh: Dictionary, dg: Dictionary) -> Dictionary:
	var region: PackedInt32Array = mesh["region"]
	var fl: PackedByteArray = dg["flagged"]
	var dm: PackedByteArray = dg["dominated"]
	var out := {}
	for r in 7:
		out[REGIONS[r]] = {"marcados": 0, "dominados": 0}
	for i in fl.size():
		if fl[i] == 1:
			out[REGIONS[region[i]]]["marcados"] += 1
		if dm[i] == 1:
			out[REGIONS[region[i]]]["dominados"] += 1
	return out


static func count_bytes(a: PackedByteArray) -> int:
	var n := 0
	for v in a:
		n += v
	return n


static func _put(W: PackedFloat64Array, idx: PackedInt32Array, bone: int, w: float) -> PackedFloat64Array:
	for i in idx:
		for b in NB:
			W[i * NB + b] *= (1.0 - w)
		W[i * NB + bone] += w
	return W


static func inject_faults(sk: Dictionary, mesh: Dictionary, W0: PackedFloat64Array) -> Dictionary:
	var W := W0.duplicate()
	var pos: PackedVector3Array = mesh["pos"]
	var region: PackedInt32Array = mesh["region"]
	var side: PackedInt32Array = mesh["side"]
	var sv: PackedFloat64Array = mesh["s"]
	var a := deg_to_rad(SK.ARM_ANGLE_DEG)
	var inward := Vector3(-cos(a), -sin(a), 0.0)
	var sh: Vector3 = sk["heads"][SK.bi(sk, "upperarm_L")]
	var f1 := PackedInt32Array()
	var f2 := PackedInt32Array()
	var f3 := PackedInt32Array()
	var f4 := PackedInt32Array()
	for i in pos.size():
		var P := pos[i]
		var L := side[i] == 1
		if L and region[i] == 2 and P.x < 0.05 and P.y > 0.60 and P.y < 0.90:
			f1.append(i)
		if L and region[i] == 3 and P.y > 0.28 and P.y < 0.40:
			f2.append(i)
		if region[i] == 1 and absf(P.x) < 0.06 and P.z > 0.05 and P.y < 1.38:
			f3.append(i)
		if region[i] == 5 and L and (P - sh).dot(inward) > 0.02 and sv[i] > 0.08:
			f4.append(i)
	var F := {"F1_coxa": f1, "F2_canela": f2, "F3_peito": f3, "F4_braco": f4}
	W = _put(W, F["F1_coxa"], SK.bi(sk, "thigh_R"), 0.5)
	W = _put(W, F["F2_canela"], SK.bi(sk, "foot_L"), 0.4)
	W = _put(W, F["F3_peito"], SK.bi(sk, "upperarm_L"), 0.2)
	W = _put(W, F["F3_peito"], SK.bi(sk, "upperarm_R"), 0.2)
	W = _put(W, F["F4_braco"], SK.bi(sk, "chest"), 0.5)
	return {"W": W, "F": F}


# ------------------------------------------------------------------ E1 transferência
static func e1_transfer(sk: Dictionary, meshes: Dictionary, pc: Dictionary) -> Dictionary:
	var cases := {"alta_baixa_A": ["hi0", "loA"], "alta_baixa_B": ["hi0", "loB"], "baixa_alta_A": ["lo0", "hiA"]}
	var methods := ["vizinho", "projecao", "projecao_regiao", "robusta"]
	var out := {}
	for cname: String in cases:
		var src: Dictionary = meshes[cases[cname][0]]
		var tgt: Dictionary = meshes[cases[cname][1]]
		var Ws := GEO.truth_weights(sk, src, GEO.B_TRUE)
		var Wt := GEO.truth_weights(sk, tgt, GEO.B_TRUE)
		var tpos: PackedVector3Array = tgt["pos"]
		var region: PackedInt32Array = tgt["region"]
		var truth_posed := {}
		for p: String in SK.POSES:
			truth_posed[p] = SK.lbs(tpos, Wt, pc[pc_key(p, 1.0)])
		out[cname] = {}
		for m: String in methods:
			var t0 := Time.get_ticks_usec()
			var res: Dictionary = XF.transfer(src, Ws, tgt, m)
			var dt := (Time.get_ticks_usec() - t0) / 1e6
			var W: PackedFloat64Array = res["W"]
			var regs := {}
			var tvs: Array = []
			for r in 7:
				tvs.append(PackedFloat64Array())
			for i in tpos.size():
				var tv := 0.0
				for b in NB:
					tv += absf(W[i * NB + b] - Wt[i * NB + b])
				var arr: PackedFloat64Array = tvs[region[i]]
				arr.append(0.5 * tv)
				tvs[region[i]] = arr
			var worst := {}
			var worst_mean := {}
			for r in 7:
				worst[REGIONS[r]] = 0.0
				worst_mean[REGIONS[r]] = 0.0
			for p: String in SK.POSES:
				var st := deform_stats(tgt, SK.lbs(tpos, W, pc[pc_key(p, 1.0)]), truth_posed[p])
				for rn: String in REGIONS:
					worst[rn] = maxf(worst[rn], st[rn]["max_cm"])
					worst_mean[rn] = maxf(worst_mean[rn], st[rn]["mean_cm"])
			var dg := diagnose(sk, tgt, W)
			var fr := flags_by_region(tgt, dg)
			var ok := true
			for r in 7:
				var rn: String = REGIONS[r]
				var a: PackedFloat64Array = tvs[r]
				var mx := 0.0
				for v in a:
					mx = maxf(mx, v)
				regs[rn] = {"erro_peso_medio": mean(a), "erro_peso_max": mx,
					"deform_max_cm": worst[rn], "deform_media_cm": worst_mean[rn],
					"marcados": fr[rn]["marcados"], "dominados": fr[rn]["dominados"]}
				if regs[rn]["erro_peso_medio"] > 0.02 or regs[rn]["deform_max_cm"] > 1.0:
					ok = false
			var nflag := count_bytes(dg["flagged"])
			ok = ok and nflag == 0
			var maxdef := 0.0
			for rn: String in REGIONS:
				maxdef = maxf(maxdef, worst[rn])
			out[cname][m] = {"regioes": regs, "marcados_total": nflag, "passa": ok, "tempo_s": dt, "info": res["info"],
				"cond_1_2_passam": _c12(regs)}
			say("[E1] %s %s passa=%s max_def=%.3fcm marcados=%d (%.1fs)" % [cname, m, str(ok), maxdef, nflag, dt])
	var dirs := {}
	var passing: Array = []
	var worst_def := {}
	for m: String in methods:
		var ab: bool = out["alta_baixa_A"][m]["passa"] and out["alta_baixa_B"][m]["passa"]
		var ba: bool = out["baixa_alta_A"][m]["passa"]
		dirs[m] = {"alta_baixa": ab, "baixa_alta": ba}
		var wd := 0.0
		for c: String in cases:
			for rn: String in REGIONS:
				wd = maxf(wd, out[c][m]["regioes"][rn]["deform_max_cm"])
		worst_def[m] = wd
		if ab and ba:
			passing.append(m)
	var rec := "nenhum método passa"
	if not passing.is_empty():
		passing.sort_custom(func(x, y): return worst_def[x] < worst_def[y])
		var best: float = worst_def[passing[0]]
		var ties: Array = passing.filter(func(x): return worst_def[x] - best <= 0.05)
		var nolabel: Array = ties.filter(func(x): return x != "projecao_regiao")
		rec = nolabel[0] if not nolabel.is_empty() else ties[0]
	out["_veredito"] = {"por_direcao": dirs, "passam": passing, "recomendado": rec, "pior_deform_cm": worst_def}
	return out


static func _c12(regs: Dictionary) -> bool:
	for rn: String in regs:
		if regs[rn]["erro_peso_medio"] > 0.02 or regs[rn]["deform_max_cm"] > 1.0:
			return false
	return true


# ------------------------------------------------------------------ E2 suavização
static func smooth_pass(W: PackedFloat64Array, ring: Array, lam: float) -> PackedFloat64Array:
	var Wn := PackedFloat64Array()
	Wn.resize(W.size())
	var nv := ring.size()
	var acc := PackedFloat64Array()
	acc.resize(NB)
	for i in nv:
		acc.fill(0.0)
		var r: PackedInt32Array = ring[i]
		for j in r:
			for b in NB:
				acc[b] += W[j * NB + b]
		var inv := 1.0 / r.size()
		var s := 0.0
		for b in NB:
			var v := (1.0 - lam) * W[i * NB + b] + lam * acc[b] * inv
			Wn[i * NB + b] = v
			s += v
		for b in NB:
			Wn[i * NB + b] /= s
	return Wn


static func _teto_eval(sk: Dictionary, mesh: Dictionary, W: PackedFloat64Array, pc: Dictionary) -> Dictionary:
	var teto := {}
	var res := {}
	for rn: String in REGIONS:
		teto[rn] = 0.0
	for a: float in ALPHAS:
		var allpass := {}
		for rn: String in REGIONS:
			allpass[rn] = true
		for p: String in SK.POSES:
			var rm := region_metrics(sk, mesh, W, pc[pc_key(p, a)])
			res[p + "@" + str(a)] = rm
			for rn: String in REGIONS:
				allpass[rn] = allpass[rn] and passes_c2(rm[rn])
		var prev := a - 0.25
		for rn: String in REGIONS:
			if allpass[rn] and is_equal_approx(float(teto[rn]), prev):
				teto[rn] = a
	return {"teto": teto, "metricas": res}


static func e2_smoothing(sk: Dictionary, mesh: Dictionary, pc: Dictionary) -> Dictionary:
	var W0 := GEO.truth_weights(sk, mesh, GEO.B_RAW)
	var Wt := GEO.truth_weights(sk, mesh, GEO.B_TRUE)
	var out := {"configs": {}}
	var Ns := [0, 1, 2, 4, 8, 16, 32]
	var keys: Array = []
	for k in [1, 2]:
		var ring := GEO.k_ring(mesh, k)
		var W := W0.duplicate()
		var done := 0
		for N: int in Ns:
			while done < N:
				W = smooth_pass(W, ring, 0.5)
				done += 1
			var key := "N%d_k%d" % [N, k]
			var ev := _teto_eval(sk, mesh, W, pc)
			var mt := 1e9
			for rn: String in REGIONS:
				mt = minf(mt, ev["teto"][rn])
			var dif := 0.0
			var nv := W.size() / NB
			for i in nv:
				var tv := 0.0
				for b in NB:
					tv += absf(W[i * NB + b] - Wt[i * NB + b])
				dif += 0.5 * tv
			dif /= nv
			out["configs"][key] = {"N": N, "k": k, "teto": ev["teto"], "menor_teto": mt,
				"metricas": ev["metricas"], "desvio_vs_verdade": dif}
			keys.append(key)
			say("[E2] %s tetos=%s desvio=%.3f" % [key, str(ev["teto"]), dif])
	var ref := _teto_eval(sk, mesh, Wt, pc)
	out["referencia_verdade_b005"] = ref
	var cfg: Dictionary = out["configs"]
	keys.sort_custom(func(x, y): return _cmp_e2(cfg, x, y))
	out["_veredito"] = {"recomendado": keys[0], "menor_teto": cfg[keys[0]]["menor_teto"], "tetos": cfg[keys[0]]["teto"]}
	return out


static func _cmp_e2(cfg: Dictionary, x: String, y: String) -> bool:
	if cfg[x]["menor_teto"] != cfg[y]["menor_teto"]:
		return cfg[x]["menor_teto"] > cfg[y]["menor_teto"]
	if cfg[x]["N"] != cfg[y]["N"]:
		return cfg[x]["N"] < cfg[y]["N"]
	return cfg[x]["k"] < cfg[y]["k"]


# ------------------------------------------------------------------ E3 limites
static func limit_weights(W0: PackedFloat64Array, maxinf: int, minw: float) -> PackedFloat64Array:
	var W := W0.duplicate()
	var nv := W.size() / NB
	for i in nv:
		var o := i * NB
		if maxinf < NB:
			var idx: Array = []
			for b in NB:
				idx.append(b)
			idx.sort_custom(func(x, y): return W[o + x] > W[o + y] or (W[o + x] == W[o + y] and x < y))
			for k in range(maxinf, NB):
				W[o + int(idx[k])] = 0.0
		var dom := 0
		for b in NB:
			if W[o + b] > W[o + dom]:
				dom = b
		for b in NB:
			if b != dom and W[o + b] < minw:
				W[o + b] = 0.0
		var s := 0.0
		for b in NB:
			s += W[o + b]
		for b in NB:
			W[o + b] /= s
	return W


static func mean_influences(W: PackedFloat64Array) -> float:
	var nv := W.size() / NB
	var c := 0
	for v in W:
		if v > 0.0:
			c += 1
	return float(c) / nv


static func e3_limits(sk: Dictionary, mesh: Dictionary, pc: Dictionary) -> Dictionary:
	var pos: PackedVector3Array = mesh["pos"]
	var Wb := GEO.add_paint_noise(sk, GEO.truth_weights(sk, mesh, GEO.B_TRUE))
	var base_posed := {}
	for p: String in SK.POSES:
		base_posed[p] = SK.lbs(pos, Wb, pc[pc_key(p, 1.0)])
	var maxc := 0
	for i in pos.size():
		var c := 0
		for b in NB:
			if Wb[i * NB + b] > 0.0:
				c += 1
		maxc = maxi(maxc, c)
	var out := {"configs": {}, "influencias_base_media": mean_influences(Wb), "influencias_base_max": maxc}
	var rec := "nenhum"
	var found := false
	for mi: int in [1, 2, 3, 4, 8]:
		var best_mw := -1.0
		for mw: float in [0.0, 0.01, 0.02, 0.05, 0.10]:
			var W := limit_weights(Wb, mi, mw)
			var worst := {}
			for rn: String in REGIONS:
				worst[rn] = [0.0, 0.0]
			var tsum := 0.0
			for p: String in SK.POSES:
				var t0 := Time.get_ticks_usec()
				var posed := SK.lbs(pos, W, pc[pc_key(p, 1.0)])
				tsum += (Time.get_ticks_usec() - t0) / 1000.0
				var st := deform_stats(mesh, posed, base_posed[p])
				for rn: String in REGIONS:
					worst[rn][0] = maxf(worst[rn][0], st[rn]["max_cm"])
					worst[rn][1] = maxf(worst[rn][1], st[rn]["mean_cm"])
			var ok := true
			var regs := {}
			var mx := 0.0
			for rn: String in REGIONS:
				regs[rn] = {"max_cm": worst[rn][0], "media_cm": worst[rn][1]}
				mx = maxf(mx, worst[rn][0])
				if worst[rn][0] > 0.5 or worst[rn][1] > 0.1:
					ok = false
			var key := "max%d_min%.2f" % [mi, mw]
			out["configs"][key] = {"max_ossos": mi, "peso_min": mw, "passa": ok,
				"influencias_media": mean_influences(W), "regioes": regs,
				"tempo_lbs_ms_gdscript": tsum / SK.POSES.size()}
			say("[E3] %s passa=%s max=%.3fcm infl=%.2f lbs=%.2fms" % [key, str(ok), mx, mean_influences(W), tsum / SK.POSES.size()])
			if ok:
				best_mw = maxf(best_mw, mw)
		if not found and best_mw >= 0.0:
			rec = "max%d_min%.2f" % [mi, best_mw]
			found = true
	out["_veredito"] = {"recomendado": rec}
	return out


# ------------------------------------------------------------------ E4 diagnóstico
static func e4_diagnosis(sk: Dictionary, mesh: Dictionary) -> Dictionary:
	var Wt := GEO.truth_weights(sk, mesh, GEO.B_TRUE)
	var d0 := diagnose(sk, mesh, Wt)
	var inj := inject_faults(sk, mesh, Wt)
	var dg := diagnose(sk, mesh, inj["W"])
	var fl: PackedByteArray = dg["flagged"]
	var dm: PackedByteArray = dg["dominated"]
	var bad := PackedByteArray()
	bad.resize(fl.size())
	bad.fill(0)
	var per := {}
	var ok := true
	for k: String in inj["F"]:
		var idx: PackedInt32Array = inj["F"][k]
		var hit := 0
		var dom := 0
		for i in idx:
			bad[i] = 1
			hit += fl[i]
			dom += dm[i]
		var rec := float(hit) / maxi(idx.size(), 1) if idx.size() > 0 else NAN
		per[k] = {"n": idx.size(), "recall": rec, "dominados": dom}
		if not (rec >= 0.95):
			ok = false
	var tp := 0
	var fp := 0
	for i in fl.size():
		if fl[i] == 1:
			if bad[i] == 1:
				tp += 1
			else:
				fp += 1
	var prec := float(tp) / maxi(tp + fp, 1)
	var fp0 := count_bytes(d0["flagged"])
	ok = ok and prec >= 0.95 and fp0 == 0
	var dn := diagnose(sk, mesh, GEO.add_paint_noise(sk, Wt))
	var out := {"falsos_positivos_verdade": fp0, "falsos_positivos_verdade_com_ruido": count_bytes(dn["flagged"]),
		"falsos_positivos_verdade_por_regiao": flags_by_region(mesh, d0),
		"por_defeito": per, "precisao": prec, "verdadeiros_pos": tp, "falsos_pos": fp,
		"por_regiao": flags_by_region(mesh, dg), "passa": ok}
	say("[E4] passa=%s prec=%.3f FP_verdade=%d %s" % [str(ok), prec, fp0, str(per)])
	return out


# ------------------------------------------------------------------ E5 twist
static func e5_twist() -> Dictionary:
	var L := 0.25
	var s0 := -0.04
	var s1 := L + 0.08
	var spacing := 0.005
	var nr := int(round((s1 - s0) / spacing)) + 1
	var s := PackedFloat64Array()
	for i in nr:
		s.append(s0 + (s1 - s0) * i / (nr - 1))
	var configs := [["T0_degrau", 0, "degrau"], ["T0_linear", 0, "linear"], ["T1_linear", 1, "linear"],
		["T2_linear", 2, "linear"], ["T3_linear", 3, "linear"], ["T2_degrau", 2, "degrau"], ["T3_degrau", 3, "degrau"]]
	var thetas := [60, 90, 120, 150, 180]
	var out := {"configs": {}}
	var passing: Array = []
	for cfg: Array in configs:
		var name: String = cfg[0]
		var n: int = cfg[1]
		var kind: String = cfg[2]
		var nodes := PackedFloat64Array()
		var frac := PackedFloat64Array()
		for k in n + 2:
			nodes.append(k * L / (n + 1))
			frac.append(float(k) / (n + 1))
		var nn := nodes.size()
		var Wn: Array = []
		for i in nr:
			var row := PackedFloat64Array()
			row.resize(nn)
			row.fill(0.0)
			var si := s[i]
			if kind == "linear":
				if si <= nodes[0]:
					row[0] = 1.0
				elif si >= nodes[nn - 1]:
					row[nn - 1] = 1.0
				else:
					var k := 0
					while not (si >= nodes[k] and si < nodes[k + 1]):
						k += 1
					var t := (si - nodes[k]) / (nodes[k + 1] - nodes[k])
					row[k] = 1.0 - t
					row[k + 1] = t
			else:
				var joints := PackedFloat64Array()
				for k in range(1, n + 1):
					joints.append(k * L / (n + 1))
				joints.append(L)
				var b := 0.015 if n == 0 else 0.01
				var S := PackedFloat64Array()
				for j in joints:
					S.append(GEO.ss(j - b, j + b, si))
				row[0] = 1.0 - S[0]
				for k in range(1, nn - 1):
					row[k] = S[k - 1] - S[k]
				row[nn - 1] = S[S.size() - 1]
			Wn.append(row)
		var res := {}
		var teto := 0
		var prev := 0
		for th: int in thetas:
			var q := PackedFloat64Array()
			q.resize(nr)
			for i in nr:
				var re := 0.0
				var im := 0.0
				var row: PackedFloat64Array = Wn[i]
				for k in nn:
					var ang := deg_to_rad(float(th)) * frac[k]
					re += row[k] * cos(ang)
					im += row[k] * sin(ang)
				q[i] = sqrt(re * re + im * im)
			var dd := int(round(0.02 / spacing))
			var qmin := INF
			var gmax := 0.0
			for i in nr:
				if s[i] < 0.0 or s[i] > L + 0.03:
					continue
				qmin = minf(qmin, q[i])
				if i >= dd and i < nr - dd:
					gmax = maxf(gmax, (q[i - dd] + q[i + dd]) / 2.0 - q[i])
			var ok := qmin >= 0.85 and gmax <= 0.03
			res[str(th)] = {"razao_min": qmin, "sulco": gmax, "passa": ok}
			if ok and teto == prev:
				teto = th
			prev = th
		out["configs"][name] = {"twist_bones": n, "distribuicao": kind, "por_theta": res, "teto_graus": teto}
		say("[E5] %s 150: min=%.3f sulco=%.3f teto=%d" % [name, res["150"]["razao_min"], res["150"]["sulco"], teto])
		if res["150"]["passa"]:
			passing.append(name)
	var cfgs: Dictionary = out["configs"]
	passing.sort_custom(func(x, y): return _cmp_e5(cfgs, x, y))
	out["_veredito"] = {"recomendado": passing[0] if not passing.is_empty() else "nenhum", "passam_150": passing}
	out["sanidade_lbs_explicito"] = _twist_check()
	return out


static func _cmp_e5(cfgs: Dictionary, x: String, y: String) -> bool:
	if cfgs[x]["twist_bones"] != cfgs[y]["twist_bones"]:
		return cfgs[x]["twist_bones"] < cfgs[y]["twist_bones"]
	return cfgs[x]["distribuicao"] == "linear" and cfgs[y]["distribuicao"] != "linear"


## Confere a fórmula fechada contra LBS explícito com Basis do Godot.
static func _twist_check() -> Dictionary:
	var r := 0.03
	var R := Basis(Vector3(1, 0, 0), deg_to_rad(150.0))
	var acc := 0.0
	for j in 24:
		var a := TAU * j / 24.0
		var p := Vector3(0, r * cos(a), r * sin(a))
		var q := p * 0.5 + (R * p) * 0.5
		acc += Vector2(q.y, q.z).length()
	return {"lbs_explicito": acc / 24.0 / r, "formula": absf(cos(deg_to_rad(75.0)))}
