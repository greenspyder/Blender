extends RefCounted
## Varreduras de ângulo + benchmark. Mesmas configurações e colunas de tools/sweep.py, para que os
## CSVs do Godot possam ser comparados com a referência numpy (compare_with_reference).

const Cfg = preload("res://scripts/limb_config.gd")
const Builder = preload("res://scripts/limb_builder.gd")
const Metrics = preload("res://scripts/mesh_metrics.gd")
const Table = preload("res://scripts/aux_rig_table.gd")
const LimbRig = preload("res://scripts/limb_rig.gd")
const QU = preload("res://scripts/quat_util.gd")

const COLS := ["angle", "config", "vol_region", "vol_total", "dihedral_max", "min_ring_radius",
	"max_ring_radius", "degenerate"]

var table = null
var mesh: Dictionary
var metrics = null
var _rigs: Array = []


func _init() -> void:
	table = Table.new()
	table.load_file()
	mesh = Builder.build_mesh()
	metrics = Metrics.new(mesh)


func make_rig(mode: int, helper: bool, n_twist: int):
	var r = LimbRig.new(table, mesh, metrics, mode, helper, n_twist)
	_rigs.append(r)
	return r


func dispose() -> void:
	for r in _rigs:
		r.dispose()
	_rigs.clear()


func _row(angle: float, cfg: String, m: Dictionary) -> Dictionary:
	return {"angle": angle, "config": cfg, "vol_region": m["vol_region"], "vol_total": m["vol_total"],
		"dihedral_max": m["dihedral_max"], "min_ring_radius": m["min_ring_radius"],
		"max_ring_radius": m["max_ring_radius"], "degenerate": m["degenerate"]}


func _measure(r, bend: float, az: float, twist: float, region: Vector2) -> Dictionary:
	r.set_pose(bend, az, twist)
	r.update()
	return r.evaluate(region)


func run_twist() -> Array:
	var out: Array = []
	var cfgs := [
		["lbs", make_rig(LimbRig.SkinMode.LBS, false, 0)],
		["dqs", make_rig(LimbRig.SkinMode.DQS, false, 0)],
	]
	for n in [1, 2, 3, 5, 8]:
		cfgs.append(["twist_bones_%d" % n, make_rig(LimbRig.SkinMode.LBS, false, n)])
	var scaled = make_rig(LimbRig.SkinMode.LBS, false, 3)
	scaled.solver.twist_scale_enabled = true
	cfgs.append(["twist_bones_3_scaled", scaled])
	for th in range(0, 181, 5):
		for c in cfgs:
			out.append(_row(th, c[0], _measure(c[1], 0.0, 0.0, th, Cfg.TWIST_REGION)))
	return out


func run_bend() -> Array:
	var out: Array = []
	var lbs = make_rig(LimbRig.SkinMode.LBS, false, 0)
	var dqs = make_rig(LimbRig.SkinMode.DQS, false, 0)
	var rot = make_rig(LimbRig.SkinMode.LBS, true, 0)
	rot.solver.mode = "rot_only"
	var crv = make_rig(LimbRig.SkinMode.LBS, true, 0)
	crv.solver.mode = "curve"
	var rbf = make_rig(LimbRig.SkinMode.LBS, true, 0)
	rbf.solver.mode = "rbf"
	for phi in range(0, 151, 5):
		out.append(_row(phi, "lbs", _measure(lbs, phi, 0.0, 0.0, Cfg.ELBOW_REGION)))
		out.append(_row(phi, "dqs", _measure(dqs, phi, 0.0, 0.0, Cfg.ELBOW_REGION)))
		out.append(_row(phi, "helper_rot_only", _measure(rot, phi, 0.0, 0.0, Cfg.ELBOW_REGION)))
		out.append(_row(phi, "helper_curve", _measure(crv, phi, 0.0, 0.0, Cfg.ELBOW_REGION)))
		out.append(_row(phi, "helper_rbf_az0", _measure(rbf, phi, 0.0, 0.0, Cfg.ELBOW_REGION)))
		out.append(_row(phi, "helper_rbf_az22.5", _measure(rbf, phi, 22.5, 0.0, Cfg.ELBOW_REGION)))
	return out


static func write_csv(path: String, rows: Array, cols: Array) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		push_error("não consegui escrever %s" % path)
		return
	f.store_line(",".join(PackedStringArray(cols)))
	for r in rows:
		var vals := PackedStringArray()
		for c in cols:
			var v = r[c]
			if typeof(v) == TYPE_FLOAT:
				vals.append("%.4f" % v)
			else:
				vals.append(str(v))
		f.store_line(",".join(vals))


static func read_csv(path: String) -> Array:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return []
	var header := f.get_csv_line()
	var out: Array = []
	while not f.eof_reached():
		var line := f.get_csv_line()
		if line.size() < header.size():
			continue
		var d := {}
		for i in header.size():
			d[header[i]] = line[i]
		out.append(d)
	return out


## Compara com a referência numpy. Tolerâncias: volume 2e-3 (float32 vs float64), diedro 0,5°.
static func compare_with_reference(rows: Array, ref_path: String) -> Dictionary:
	var ref := read_csv(ref_path)
	var lookup := {}
	for r in ref:
		lookup["%s|%d" % [r["config"], int(float(r["angle"]))]] = r
	var worst := {"vol_region": 0.0, "vol_total": 0.0, "dihedral_max": 0.0, "min_ring_radius": 0.0}
	var missing := 0
	for r in rows:
		var key := "%s|%d" % [r["config"], int(r["angle"])]
		if not lookup.has(key):
			missing += 1
			continue
		var e: Dictionary = lookup[key]
		for k in worst:
			worst[k] = maxf(worst[k], absf(float(r[k]) - float(e[k])))
	var ok: bool = missing == 0 and worst["vol_region"] <= 2e-3 and worst["vol_total"] <= 2e-3 \
		and worst["min_ring_radius"] <= 2e-3 and worst["dihedral_max"] <= 0.5
	return {"ok": ok, "missing": missing, "worst": worst}


## Custo por frame do solver com N ossos auxiliares (helpers de volume replicados) e do skinning CPU.
func bench(counts: Array, iters: int) -> Array:
	var out: Array = []
	var base_rules: Array = table.build_rules(0, true)
	var helper_rule = base_rules[0]
	for n in counts:
		var sk := Skeleton3D.new()
		for b in Builder.bone_layout(0, false, table.twist_zone()):
			sk.add_bone(b["name"])
			var i := sk.find_bone(b["name"])
			if String(b["parent"]) != "":
				sk.set_bone_parent(i, sk.find_bone(b["parent"]))
			sk.set_bone_rest(i, Transform3D(Basis.IDENTITY, b["offset"]))
			sk.reset_bone_pose(i)
		var rules: Array = []
		for k in n:
			var nm := "H%d" % k
			sk.add_bone(nm)
			var hi := sk.find_bone(nm)
			sk.set_bone_parent(hi, sk.find_bone("U"))
			sk.set_bone_rest(hi, Transform3D(Basis.IDENTITY, Vector3(0, 1, 0)))
			var r = Table.AuxRule.new()
			for prop in ["kind", "parent_bone", "driver_bone", "twist_axis", "rest_offset", "swing_fraction",
					"twist_fraction", "push_radius", "curve_keys", "curve_push", "curve_scale", "has_rbf",
					"rbf_sigma", "rbf_dirs", "rbf_coef_push", "rbf_coef_scale"]:
				r.set(prop, helper_rule.get(prop))
			r.bone = nm
			rules.append(r)
		var solver = preload("res://scripts/aux_rig_solver.gd").new()
		solver.setup(rules, sk)
		for mode in ["curve", "rbf"]:
			solver.mode = mode
			sk.set_bone_pose_rotation(sk.find_bone("D"), Quaternion(Vector3.RIGHT, deg_to_rad(90.0)))
			var t0 := Time.get_ticks_usec()
			for it in iters:
				sk.set_bone_pose_rotation(sk.find_bone("D"),
					Quaternion(Vector3.RIGHT, deg_to_rad(float(it % 150))))
				solver.solve(sk)
			var dt := float(Time.get_ticks_usec() - t0) / float(iters) / 1000.0
			out.append({"what": "solver_%s" % mode, "aux_bones": n, "ms_per_frame": dt})
		sk.free()
	# skinning CPU (só para medição; em produção o skinning é na GPU)
	for cfg in [["skin_lbs", LimbRig.SkinMode.LBS, false, 0], ["skin_dqs", LimbRig.SkinMode.DQS, false, 0],
			["skin_lbs_aux", LimbRig.SkinMode.LBS, true, 3]]:
		var r = make_rig(cfg[1], cfg[2], cfg[3])
		r.set_pose(90.0, 0.0, 90.0)
		var k := maxi(10, iters / 50)
		var t0 := Time.get_ticks_usec()
		for it in k:
			r.update()
		var dt := float(Time.get_ticks_usec() - t0) / float(k) / 1000.0
		out.append({"what": cfg[0], "aux_bones": cfg[3] + (1 if cfg[2] else 0), "ms_per_frame": dt})
		var t1 := Time.get_ticks_usec()
		for it in 5:
			r.evaluate(Cfg.ELBOW_REGION)
		out.append({"what": "metrics_" + String(cfg[0]), "aux_bones": cfg[3] + (1 if cfg[2] else 0),
			"ms_per_frame": float(Time.get_ticks_usec() - t1) / 5.0 / 1000.0})
	return out
