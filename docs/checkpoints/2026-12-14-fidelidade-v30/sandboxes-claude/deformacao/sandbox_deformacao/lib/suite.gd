extends RefCounted
## Definição dos corpos de prova, variantes (técnicas) e avaliação por quadro.
## Tudo procedural. Nada aqui depende de asset externo.

const MX = preload("res://lib/mx.gd")
const SPEC = preload("res://lib/spec.gd")
const REF = preload("res://lib/ref.gd")
const RIG = preload("res://lib/rig.gd")
const PSD = preload("res://lib/psd.gd")
const MET = preload("res://lib/metrics.gd")


# ============================================================ corpos de prova
static func specimens() -> Array:
	return [
		{"name": "joelho", "kind": "hinge", "amp_deg": 160.0, "samples_deg": [75.0, 150.0],
		 "geom": {"L1": 0.40, "L2": 0.40, "a": 0.055, "b": 0.055, "d": 0.11, "s_hand": 0.34, "bumps": []},
		 "sweep": true, "iso": true, "pivot": true, "wrong_space": true},
		{"name": "cotovelo", "kind": "hinge", "amp_deg": 150.0, "samples_deg": [70.0, 140.0],
		 "geom": {"L1": 0.28, "L2": 0.26, "a": 0.036, "b": 0.036, "d": 0.072, "s_hand": 0.22, "bumps": []},
		 "sweep": true},
		{"name": "ombro_quadril", "kind": "ball", "amp_deg": 120.0, "samples_deg": [60.0, 120.0],
		 "alphas_deg": [0.0, 90.0],
		 "geom": {"L1": 0.18, "L2": 0.30, "a": 0.048, "b": 0.042, "d": 0.085, "s_hand": 0.26, "bumps": []},
		 "rbf": true, "wrong_space": true},
		{"name": "antebraco_torcao", "kind": "twist", "amp_deg": 160.0, "samples_deg": [80.0, 160.0],
		 "geom": {"L1": 0.10, "L2": 0.26, "a": 0.034, "b": 0.024, "d": 0.06, "s_hand": 0.22, "bumps": []}},
		{"name": "tronco_massas", "kind": "trunk", "amp_deg": 100.0, "samples_deg": [50.0, 100.0],
		 "alphas_deg": [0.0],
		 "geom": {"L1": 0.26, "L2": 0.36, "a": 0.115, "b": 0.15, "d": 0.10, "s_hand": 0.34,
			"bumps": [
				{"tag": "peito_e", "s": 0.19, "phi": 0.48, "h": 0.042, "w": 0.032},
				{"tag": "peito_d", "s": 0.19, "phi": -0.48, "h": 0.042, "w": 0.032},
				{"tag": "barriga", "s": -0.01, "phi": 0.0, "h": 0.018, "w": 0.055},
				{"tag": "nadega_e", "s": -0.17, "phi": PI - 0.55, "h": 0.038, "w": 0.05},
				{"tag": "nadega_d", "s": -0.17, "phi": -PI + 0.55, "h": 0.038, "w": 0.05}]},
		 "rbf": true, "iso": true},
	]


## Ciclos do teste de 60 s (3 × 20 s; u sobe 0→1 em 10 s e desce em 10 s).
static func pose_for(sd: Dictionary, cycle: int, u: float) -> Dictionary:
	var amp := deg_to_rad(float(sd["amp_deg"])) * u
	match String(sd["kind"]):
		"hinge":
			return {"theta": amp, "alpha": 0.0, "tau": 0.0}
		"ball":
			var al: float = [0.0, 45.0, 90.0][cycle]
			var tau := deg_to_rad(60.0) * u if cycle == 2 else 0.0
			return {"theta": amp, "alpha": deg_to_rad(al), "tau": tau}
		"twist":
			if cycle == 0:
				return {"theta": 0.0, "alpha": 0.0, "tau": amp}
			if cycle == 1:
				return {"theta": 0.0, "alpha": 0.0, "tau": -amp}
			return {"theta": deg_to_rad(60.0) * u, "alpha": 0.0, "tau": amp}
		"trunk":
			if cycle == 1:
				return {"theta": amp, "alpha": deg_to_rad(35.0), "tau": 0.0}
			if cycle == 2:
				return {"theta": amp, "alpha": 0.0, "tau": deg_to_rad(40.0) * u}
			return {"theta": amp, "alpha": 0.0, "tau": 0.0}
	return {"theta": 0.0, "alpha": 0.0, "tau": 0.0}


static func cycle_label(sd: Dictionary, cycle: int) -> String:
	match String(sd["kind"]):
		"hinge":
			return "dobra plana"
		"ball":
			return ["swing α=0° (amostrado)", "swing α=45° (NÃO amostrado)", "swing α=90° + torção 60°"][cycle]
		"twist":
			return ["torção +", "torção − (pronação inversa)", "torção + dobra 60° (combinação)"][cycle]
		"trunk":
			return ["flexão frontal (agachar/de quatro)", "flexão α=35° (NÃO amostrada)", "flexão + torção 40° (tronco torcido)"][cycle]
	return ""


# ============================================================ topologia
static func topo_cfg(sd: Dictionary, preset: String, nb: int = 0, na: int = 0) -> Dictionary:
	var g: Dictionary = sd["geom"]
	var cfg: Dictionary = g.duplicate(true)
	var a: float = g["a"]
	var d: float = g["d"]
	var trunk := String(sd["kind"]) == "trunk"
	match preset:
		"esparsa":
			cfg["spacing_out"] = 0.06 if trunk else 2.0 * a
			cfg["zones"] = [[-d, d, d]]
			cfg["phis"] = SPEC.phis_uniform(16 if trunk else 12)
		"deform":
			cfg["spacing_out"] = 0.02 if trunk else 0.8 * a
			cfg["zones"] = [[-d, d, 0.02 if trunk else d / 4.0]]
			cfg["phis"] = SPEC.phis_uniform(48 if trunk else 24)
		"deform_massas":
			cfg["spacing_out"] = 0.024
			cfg["zones"] = [[-d, d, 0.02], [0.12, 0.27, 0.012], [-0.25, -0.10, 0.012]]
			cfg["phis"] = SPEC.phis_adaptive(44, [0.48, -0.48, 0.0, PI - 0.55, -PI + 0.55], 0.22, 2.0)
		"sweep":
			cfg["spacing_out"] = 0.8 * a
			cfg["zones"] = [[-d, d, 2.0 * d / float(maxi(nb - 1, 1))]]
			cfg["phis"] = SPEC.phis_uniform(na)
		"gt":
			cfg["spacing_out"] = 0.004
			cfg["zones"] = []
			cfg["phis"] = SPEC.phis_uniform(96 if trunk else 72)
	return cfg


# ============================================================ variantes
static func _v(name: String, topo: String, role: String, extra: Dictionary) -> Dictionary:
	var v := {"name": name, "topo": topo, "role": role, "helper": false, "twist_n": 0,
		"psd": "none", "space": "rest", "mask": true, "noisy": false, "wide": false,
		"pivot": Vector3.ZERO, "raster": true, "views": ["frente", "lado", "topo"], "div": 1,
		"nb": 0, "na": 0, "alpha_err": 0.0}
	for k in extra.keys():
		v[k] = extra[k]
	return v


static func variants(sd: Dictionary) -> Array:
	var kind := String(sd["kind"])
	var a: float = sd["geom"]["a"]
	var out: Array = []
	if kind == "twist":
		out.append(_v("esparsa_LBS", "esparsa", "tec", {}))
		out.append(_v("deform_LBS", "deform", "tec", {}))
		out.append(_v("deform_torcao1", "deform", "tec", {"twist_n": 1}))
		out.append(_v("deform_torcao3", "deform", "tec", {"twist_n": 3}))
		out.append(_v("deform_torcao5", "deform", "tec", {"twist_n": 5}))
		out.append(_v("deform_psd_semTorcao", "deform", "tec", {"psd": "twist"}))
		out.append(_v("deform_torcao3_psd", "deform", "main", {"twist_n": 3, "psd": "twist"}))
		return out
	var psd_kind := "inbetween" if kind == "hinge" else "cone"
	out.append(_v("esparsa_LBS", "esparsa", "tec", {}))
	out.append(_v("deform_LBS", "deform", "tec", {}))
	out.append(_v("deform_helper", "deform", "tec", {"helper": true}))
	out.append(_v("deform_psd_semHelper", "deform", "tec", {"psd": psd_kind}))
	out.append(_v("deform_helper_psd", "deform", "main", {"helper": true, "psd": psd_kind}))
	if sd.get("rbf", false):
		out.append(_v("deform_helper_psdRBF", "deform", "tec", {"helper": true, "psd": "rbf"}))
	if sd.get("wrong_space", false):
		out.append(_v("deform_helper_psd_espacoErrado", "deform", "tec", {"helper": true, "psd": psd_kind, "space": "posed"}))
	if kind == "trunk":
		out.append(_v("deform_LBS_pesoLargo", "deform", "tec", {"wide": true}))
		out.append(_v("deform_helper_psd_pesoLargo", "deform", "tec", {"wide": true, "helper": true, "psd": psd_kind}))
		out.append(_v("massas_helper_psd", "deform_massas", "tec", {"helper": true, "psd": psd_kind}))
	if sd.get("iso", false):
		out.append(_v("iso_semMascara", "deform", "iso", {"helper": true, "psd": psd_kind, "noisy": true, "mask": false, "raster": false, "div": 4}))
		out.append(_v("iso_comMascara", "deform", "iso", {"helper": true, "psd": psd_kind, "noisy": true, "mask": true, "raster": false, "div": 4}))
	if sd.get("pivot", false):
		var offs := {"fora": Vector3(0, -0.25 * a, 0), "dentro": Vector3(0, 0.25 * a, 0), "axial": Vector3(0.25 * a, 0, 0)}
		for nm in offs.keys():
			out.append(_v("pivo_%s_helper" % nm, "deform", "bind", {"helper": true, "pivot": offs[nm], "views": ["frente"], "div": 4}))
			out.append(_v("pivo_%s_full" % nm, "deform", "bind", {"helper": true, "psd": psd_kind, "pivot": offs[nm], "views": ["frente"], "div": 4}))
		# eixo de dobra desalinhado (roll errado do osso): canela/antebraço saem do plano
		for eg in [5.0, 10.0]:
			out.append(_v("eixo_%dgraus_helper" % int(eg), "deform", "bind", {"helper": true, "alpha_err": deg_to_rad(eg), "views": ["frente", "topo"], "div": 4}))
			out.append(_v("eixo_%dgraus_full" % int(eg), "deform", "bind", {"helper": true, "psd": psd_kind, "alpha_err": deg_to_rad(eg), "views": ["frente", "topo"], "div": 4}))
	if sd.get("sweep", false):
		for na in [12, 24]:
			for nb in [2, 3, 5, 7, 9, 13]:
				out.append(_v("n%d_a%d_LBS" % [nb, na], "sweep", "sweep", {"nb": nb, "na": na, "views": ["frente"], "div": 4}))
				out.append(_v("n%d_a%d_full" % [nb, na], "sweep", "sweep", {"nb": nb, "na": na, "helper": true, "psd": psd_kind, "views": ["frente"], "div": 4}))
	# Junta esférica e coluna: variantes com helper também recebem cadeia de torção (3),
	# como em rigs de produção (twist bones no braço/coxa; coluna em vários ossos).
	if kind == "ball" or kind == "trunk":
		for v in out:
			if v["helper"]:
				v["twist_n"] = 3
	return out


# ============================================================ preparo (autoria)
static func _sample_poses(sd: Dictionary) -> Array:
	var kind := String(sd["kind"])
	var poses: Array = []
	var samples: Array = sd["samples_deg"]
	if kind == "hinge":
		for th in samples:
			poses.append({"theta": deg_to_rad(float(th)), "alpha": 0.0, "tau": 0.0})
	elif kind == "twist":
		for sg in [1.0, -1.0]:
			for th in samples:
				poses.append({"theta": 0.0, "alpha": 0.0, "tau": sg * deg_to_rad(float(th))})
	else:
		for al in sd["alphas_deg"]:
			for th in samples:
				poses.append({"theta": deg_to_rad(float(th)), "alpha": deg_to_rad(float(al)), "tau": 0.0})
	return poses


static func _sculpt_noise(spec: Dictionary, ref_pos: PackedVector3Array, far: PackedByteArray) -> PackedVector3Array:
	# Simula erros de escultura: ruído baixo em toda a malha + deslocamento acidental na
	# região distante (o "rosto" do corpo de prova). Determinístico.
	var vn := MET.vertex_normals(ref_pos, spec["idx"])
	var sarr: PackedFloat32Array = spec["s"]
	var parr: PackedFloat32Array = spec["phi"]
	var out := ref_pos.duplicate()
	for i in out.size():
		var amp := 0.0004 * sin(37.0 * sarr[i]) * cos(3.0 * parr[i])
		if far[i] != 0:
			amp += 0.0015
		out[i] += vn[i] * amp
	return out


static func prepare(sd: Dictionary, vd: Dictionary) -> Dictionary:
	var kind := String(sd["kind"])
	var cfg := topo_cfg(sd, vd["topo"], vd["nb"], vd["na"])
	var spec := SPEC.build(cfg)
	var a: float = spec["a"]
	var d: float = spec["d"]
	var L1: float = spec["L1"]
	var L2: float = spec["L2"]
	var lo := -d
	var hi := d
	if vd["wide"]:
		lo = -2.2 * d
		hi = 2.2 * d
	var W := RIG.make_weights(spec, {"lo": lo, "hi": hi, "helper": vd["helper"], "helper_peak": 0.85,
		"twist_n": vd["twist_n"], "hand_blend": 0.04})
	var n := (spec["pos"] as PackedVector3Array).size()
	var sarr: PackedFloat32Array = spec["s"]
	var ringarr: PackedInt32Array = spec["ring"]
	# região distante ("rosto"): nunca deve ser tocada por corretivo de junta
	var far := PackedByteArray()
	far.resize(n)
	var far_list := PackedInt32Array()
	for i in n:
		var is_far := sarr[i] <= -0.5 * L1 if kind == "twist" else sarr[i] >= 0.88 * L2
		if is_far:
			far[i] = 1
			far_list.append(i)
	# máscara do corretivo
	var mask := PackedFloat32Array()
	if vd["mask"]:
		if kind == "twist":
			mask = SPEC.mask_range(spec, -d, float(spec["s_hand"]) + 0.02, 0.03)
		else:
			# a máscara precisa cobrir a faixa de CONTATO da maior amostra (achatamento
			# coxa/panturrilha, barriga dobrada): |s| < d + a·tan(θmax/2)
			var th_max := 0.0
			for x in sd["samples_deg"]:
				th_max = maxf(th_max, deg_to_rad(float(x)))
			var ext := maxf(a, a * tan(0.5 * th_max))
			mask = SPEC.mask_range(spec, -d - ext, d + ext, a)
		for i in n:
			if far[i] != 0:
				mask[i] = 0.0
	# autoria
	var poses := _sample_poses(sd)
	var deltas: Array = []
	var ts: Array = []
	var author_info: Array = []
	var pivot: Vector3 = vd["pivot"]
	var tn: int = int(vd["twist_n"])
	if String(vd["psd"]) != "none" or vd["helper"]:
		for p in poses:
			var refp: PackedVector3Array = REF.evaluate(spec, p)["pos"]
			var target := refp
			if vd["noisy"]:
				target = _sculpt_noise(spec, refp, far)
			var t := Vector3.ZERO
			var prig := _rig_pose(p, vd)
			var mats0 := RIG.bone_mats(W["nbones"], prig, pivot, Vector3.ZERO, tn)
			if vd["helper"]:
				t = PSD.fit_helper_t(spec, W, mats0, target)
			ts.append(t)
			if String(vd["psd"]) != "none":
				var mats := RIG.bone_mats(W["nbones"], prig, pivot, t, tn)
				var res := PSD.author_delta(spec, W, mats, PackedVector3Array(), target, vd["space"], mask)
				deltas.append(res["delta"])
				author_info.append({"singular": res["singular"], "max_len_mm": float(res["max_len"]) * 1000.0})
	var rbf := {}
	if String(vd["psd"]) == "rbf" or (vd["helper"] and String(vd["psd"]) == "rbf"):
		var feats: Array = [Vector2.ZERO]
		for p in poses:
			var th: float = p["theta"]
			var al: float = p["alpha"]
			feats.append(Vector2(th * cos(al), th * sin(al)))
		rbf = PSD.rbf_setup(feats, deg_to_rad(float(sd["samples_deg"][0])))
	# regiões e auxiliares de métrica
	var reg_lo := -d - a
	var reg_hi := d + a
	if kind == "twist":
		reg_lo = 0.0
		reg_hi = float(spec["s_hand"])
	var reg_tris := SPEC.tris_in(spec, reg_lo, reg_hi)
	var body_verts := PackedInt32Array()
	var vmask := PackedByteArray()
	vmask.resize(n)
	for i in n:
		if ringarr[i] >= 0:
			body_verts.append(i)
			vmask[i] = 1
	var loops: PackedFloat32Array = spec["loops"]
	var ring_mid := _nearest_ring(loops, 0.5 * float(spec["s_hand"]))
	var ring_end := _nearest_ring(loops, float(spec["s_hand"]))
	var mass := {}
	if kind == "trunk":
		mass = _mass_probes(spec)
	return {"sd": sd, "vd": vd, "spec": spec, "W": W, "mask": mask, "far": far, "far_list": far_list,
		"poses": poses, "deltas": deltas, "ts": ts, "rbf": rbf, "author_info": author_info,
		"reg_tris": reg_tris, "body_verts": body_verts, "vmask": vmask,
		"ring_mid": ring_mid, "ring_end": ring_end, "mass": mass}


## Pose aplicada ao RIG (pode conter erro de eixo); a referência usa a pose verdadeira.
static func _rig_pose(p: Dictionary, vd: Dictionary) -> Dictionary:
	var ae := float(vd.get("alpha_err", 0.0))
	if ae == 0.0:
		return p
	var q := p.duplicate()
	q["alpha"] = float(p.get("alpha", 0.0)) + ae
	return q


static func _nearest_ring(loops: PackedFloat32Array, s: float) -> int:
	var best := 0
	for r in loops.size():
		if absf(loops[r] - s) < absf(loops[best] - s):
			best = r
	return best


static func _mass_probes(spec: Dictionary) -> Dictionary:
	var a: float = spec["a"]
	var b: float = spec["b"]
	var bumps: Array = spec["cfg"]["bumps"]
	var sarr: PackedFloat32Array = spec["s"]
	var parr: PackedFloat32Array = spec["phi"]
	var ringarr: PackedInt32Array = spec["ring"]
	var rmean := 0.5 * (a + b)
	var apex := {}
	var rims := {}
	for bp in bumps:
		var tag := String(bp["tag"])
		var sb: float = bp["s"]
		var pb: float = bp["phi"]
		var w: float = bp["w"]
		var p := Vector3(sb, 0, 0) + SPEC.section_offset(a, b, pb, sb, bumps)
		apex[tag] = SPEC.nearest_vertex(spec, p)
		var cand: Array = []
		for i in sarr.size():
			if ringarr[i] < 0:
				continue
			var ds := sarr[i] - sb
			var da := MX.wrap_pi(parr[i] - pb) * rmean
			var r := sqrt(ds * ds + da * da)
			if r >= 1.7 * w and r <= 2.3 * w:
				cand.append([atan2(da, ds), i])
		cand.sort_custom(func(x, y): return x[0] < y[0])
		var rim := PackedInt32Array()
		for c in cand:
			rim.append(int(c[1]))
		rims[tag] = rim
	var sb0: float = bumps[0]["s"]
	var midp := Vector3(sb0, 0, 0) + SPEC.section_offset(a, b, 0.0, sb0, bumps)
	return {"apex": apex, "rims": rims, "mid": SPEC.nearest_vertex(spec, midp)}


# ============================================================ avaliação por quadro
static func driver_weights(vp: Dictionary, inp: Dictionary) -> PackedFloat32Array:
	var sd: Dictionary = vp["sd"]
	var vd: Dictionary = vp["vd"]
	var samples := PackedFloat32Array()
	for x in sd["samples_deg"]:
		samples.append(deg_to_rad(float(x)))
	var mode := String(vd["psd"])
	var kind := String(sd["kind"])
	if kind == "twist":
		var wp := PSD.inbetween_weights(float(inp["twist"]), samples)
		var wn := PSD.inbetween_weights(-float(inp["twist"]), samples)
		wp.append_array(wn)
		return wp
	if kind == "hinge":
		return PSD.inbetween_weights(float(inp["swing"]), samples)
	if mode == "rbf":
		return PSD.rbf_weights(vp["rbf"], inp["feat"])
	var alphas := PackedFloat32Array()
	for x in sd["alphas_deg"]:
		alphas.append(deg_to_rad(float(x)))
	return PSD.cone_weights(inp, alphas, samples)


## Avalia uma variante numa pose. Retorna métricas + posições deformadas.
static func eval_frame(vp: Dictionary, pose: Dictionary, C: Dictionary) -> Dictionary:
	var spec: Dictionary = vp["spec"]
	var vd: Dictionary = vp["vd"]
	var sd: Dictionary = vp["sd"]
	var W: Dictionary = vp["W"]
	var rest: PackedVector3Array = spec["pos"]
	var idx: PackedInt32Array = spec["idx"]
	var n := rest.size()
	var tn: int = int(vd["twist_n"])
	var pivot: Vector3 = vd["pivot"]
	var prig := _rig_pose(pose, vd)
	var mats0 := RIG.bone_mats(W["nbones"], prig, pivot, Vector3.ZERO, tn)
	var w := PackedFloat32Array()
	var delta := PackedVector3Array()
	var ht := Vector3.ZERO
	var has_driver: bool = String(vd["psd"]) != "none" or bool(vd["helper"])
	if has_driver:
		var inp := PSD.read_driver_inputs(mats0)
		w = driver_weights(vp, inp)
		if vd["helper"]:
			var ts: Array = vp["ts"]
			for k in mini(ts.size(), w.size()):
				ht += (ts[k] as Vector3) * w[k]
		if String(vd["psd"]) != "none":
			delta = PSD.combine(vp["deltas"], w, n)
	var mats := RIG.bone_mats(W["nbones"], prig, pivot, ht, tn)
	var pos := RIG.skin(rest, W, mats, delta)
	var R := REF.evaluate(spec, pose)
	var rpos: PackedVector3Array = R["pos"]
	var rcen: PackedVector3Array = R["center"]
	var rn := MET.vertex_normals(rpos, idx)
	var m := {}
	m["vol_total"] = MET.volume(pos, idx) / maxf(MET.volume(rpos, idx), 1e-12)
	var rv := MET.region_volume(rpos, idx, vp["reg_tris"], rcen)
	m["vol_regiao"] = MET.region_volume(pos, idx, vp["reg_tris"], rcen) / rv if absf(rv) > 1e-12 else 1.0
	var fn := MET.face_normals(pos, idx)
	var fr := MET.face_normals(rpos, idx)
	var dh := MET.dihedrals(fn, spec["edge_f"])
	var dhr := MET.dihedrals(fr, spec["edge_f"])
	var dx := MET.dihedral_excess_max(dh, dhr, spec["edge_v"], vp["vmask"])
	m["diedro_excesso"] = dx["excess"]
	m["diedro_abs"] = dx["abs"]
	var se := MET.shape_error(pos, rpos, rn, spec["ring1"], vp["body_verts"])
	m["err_mean_mm"] = float(se["mean"]) * 1000.0
	m["err_p95_mm"] = float(se["p95"]) * 1000.0
	m["err_max_mm"] = float(se["max"]) * 1000.0
	m["err_win_mm"] = float(se["win_max"]) * 1000.0
	var twist_rel := String(sd["kind"]) == "twist" or absf(float(pose.get("tau", 0.0))) > 1e-6
	m["torcao_meio"] = MET.ring_twist_error_deg(pos, rpos, spec, vp["ring_mid"]) if twist_rel else 0.0
	m["torcao_fim"] = MET.ring_twist_error_deg(pos, rpos, spec, vp["ring_end"]) if twist_rel else 0.0
	m["sulco_razao"] = 1.0
	m["massa_razao_min"] = 1.0
	if String(sd["kind"]) == "trunk":
		var ms: Dictionary = vp["mass"]
		var ap: Dictionary = ms["apex"]
		var vr := MET.valley_depth(rpos, ap["peito_e"], ap["peito_d"], ms["mid"])
		var vs := MET.valley_depth(pos, ap["peito_e"], ap["peito_d"], ms["mid"])
		m["sulco_razao"] = vs / vr if vr > 1e-6 else 1.0
		var mn := INF
		for tag in ap.keys():
			var rim: PackedInt32Array = ms["rims"][tag]
			var hr := MET.bump_height(rpos, ap[tag], rim)
			var hs := MET.bump_height(pos, ap[tag], rim)
			if hr > 1e-5:
				mn = minf(mn, hs / hr)
		m["massa_razao_min"] = mn if mn < INF else 1.0
	m["far_mm"] = 0.0
	if String(vd["role"]) == "iso" and delta.size() == n:
		var p0 := RIG.skin(rest, W, mats, PackedVector3Array())
		var fmax := 0.0
		for i in vp["far_list"]:
			fmax = maxf(fmax, pos[i].distance_to(p0[i]))
		m["far_mm"] = fmax * 1000.0
	# critérios geométricos (pré-declarados em criterios.json)
	var G: Dictionary = C["geom"]
	var fails: Array = []
	if float(m["vol_regiao"]) < float(G["vol_regiao_min"]) or float(m["vol_regiao"]) > float(G["vol_regiao_max"]):
		fails.append("volume")
	if float(m["diedro_excesso"]) > float(G["diedro_excesso_max_deg"]):
		fails.append("diedro")
	if float(m["err_win_mm"]) > float(G["erro_janela_vertice_max_mm"]):
		fails.append("janela_vertice")
	if twist_rel and maxf(float(m["torcao_meio"]), float(m["torcao_fim"])) > float(G["torcao_erro_max_deg"]):
		fails.append("torcao")
	if String(sd["kind"]) == "trunk":
		if float(m["sulco_razao"]) < float(G["sulco_razao_min"]):
			fails.append("sulco")
		if float(m["massa_razao_min"]) < float(G["massa_altura_razao_min"]):
			fails.append("massa")
	if String(vd["role"]) == "iso" and float(m["far_mm"]) > float(G["isolamento_max_mm"]):
		fails.append("isolamento")
	m["fails"] = fails
	m["pass"] = fails.is_empty()
	m["pos"] = pos
	m["ref_pos"] = rpos
	return m
