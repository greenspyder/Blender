extends Node3D
## Sandbox genérico de pesos de skinning (Godot 4.7.2).
## 1) Executa E1..E5 (transferência, suavização, limites, diagnóstico, twist).
## 2) Executa C6: corrida contínua de 60 s (3600 ticks de física a 60 Hz,
##    desde o tick 0, sem descarte) com a configuração recomendada em E3.
## Saídas: results/godot/ (ou --results=<dir> após "--" na linha de comando).

const SK = preload("res://src/sk.gd")
const GEO = preload("res://src/geo.gd")
const EXP = preload("res://src/exp.gd")
const R2 = preload("res://src/r2_exp.gd")
const DG = preload("res://src/r2_diag.gd")
const NB := 17
const TICKS := 3600
const TICKS_PER_POSE := 900

var out_dir := ""
var rodada := 2
var json_name := "godot_r2_results.json"
var sk: Dictionary
var mesh: Dictionary
var W_base: PackedFloat64Array
var W_lim: PackedFloat64Array
var R := {}
var running := false
var tick := 0
var headless := false
var wall0 := 0
var csv := PackedStringArray()
var c6 := {"ticks": 0, "nan_inf": 0, "erro_max_cm": 0.0, "marcados": -1}
var tempo_lbs_us := PackedFloat64Array()
var view_mesh: ArrayMesh
var view_inst: MeshInstance3D


func _ready() -> void:
	headless = DisplayServer.get_name() == "headless"
	out_dir = ProjectSettings.globalize_path("res://results/godot")
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--results="):
			out_dir = a.substr(10)
		if a == "--rodada=1":
			rodada = 1
			json_name = "godot_results.json"
	DirAccess.make_dir_recursive_absolute(out_dir)
	print("[sandbox] rodada %d | saída: %s | headless=%s" % [rodada, out_dir, str(headless)])
	var t0 := Time.get_ticks_msec()
	sk = SK.build()
	var meshes := {
		"hi0": GEO.build_mesh(sk, "hi", 0.0), "lo0": GEO.build_mesh(sk, "lo", 0.0),
		"loA": GEO.build_mesh(sk, "lo", 0.006), "loB": GEO.build_mesh(sk, "lo", 0.012),
		"hiA": GEO.build_mesh(sk, "hi", 0.006)}
	R["versao_godot"] = Engine.get_version_info()
	R["malhas"] = {}
	for k: String in meshes:
		R["malhas"][k] = {"vertices": (meshes[k]["pos"] as PackedVector3Array).size(),
			"triangulos": (meshes[k]["tris"] as PackedInt32Array).size() / 3}
	print("[sandbox] malhas: ", R["malhas"])
	var pc := EXP.pose_cache(sk)
	if rodada == 1:
		R["E1_transferencia"] = EXP.e1_transfer(sk, meshes, pc)
		_save_json()
		R["E2_suavizacao"] = EXP.e2_smoothing(sk, meshes["loA"], pc)
		_save_json()
		R["E3_limites"] = EXP.e3_limits(sk, meshes["loA"], pc)
		R["E4_diagnostico"] = EXP.e4_diagnosis(sk, meshes["loA"])
		R["E5_twist"] = EXP.e5_twist()
	else:
		R["D_diagnostico"] = R2.d_experiment(sk, meshes)
		_save_json()
		var dv: String = R["D_diagnostico"]["_veredito"]["recomendado"]
		R["variante_diagnostico_usada"] = dv if dv != "nenhuma" else "visibilidade"
		R["T_transferencia"] = R2.t_experiment(sk, meshes, pc, R["variante_diagnostico_usada"])
		_save_json()
		R["R_regressao"] = R2.regression(sk, meshes, pc)
		R["E3_limites"] = {"_veredito": R["R_regressao"]["E3"]}
	R["tempo_experimentos_s"] = (Time.get_ticks_msec() - t0) / 1000.0
	_save_json()
	_setup_c6(meshes["loA"])
	_setup_view()
	csv.append("tick,pose,alpha,erro_max_cm,nan_inf,tempo_lbs_us")
	wall0 = Time.get_ticks_msec()
	running = true
	print("[C6] início da corrida contínua: %d ticks" % TICKS)


func _setup_c6(m: Dictionary) -> void:
	mesh = m
	W_base = GEO.add_paint_noise(sk, GEO.truth_weights(sk, mesh, GEO.B_TRUE))
	var rec: String = R["E3_limites"]["_veredito"]["recomendado"]
	var mi := 8
	var mw := 0.0
	var origem := "E3"
	if rec.begins_with("max"):
		var parts := rec.substr(3).split("_min")
		mi = int(parts[0])
		mw = float(parts[1])
	else:
		origem = "E3 sem recomendação; usado max8_min0.00 (declarado)"
	W_lim = EXP.limit_weights(W_base, mi, mw)
	if rodada == 1:
		var dg := EXP.diagnose(sk, mesh, W_lim)
		c6["marcados"] = EXP.count_bytes(dg["flagged"])
		c6["marcados_limite"] = 0
	else:
		var v: String = R["variante_diagnostico_usada"]
		var pre := {}
		if v != "pose_ref":
			pre = DG.precompute(sk, mesh, v, DG.make_grid(mesh))
		c6["marcados"] = EXP.count_bytes(DG.diagnose(sk, mesh, W_lim, v, pre)["flagged"])
		var Wt := GEO.truth_weights(sk, mesh, GEO.B_TRUE)
		c6["marcados_limite"] = EXP.count_bytes(DG.diagnose(sk, mesh, Wt, v, pre)["flagged"])
	c6["config"] = {"max_ossos": mi, "peso_min": mw, "origem": origem}


func _setup_view() -> void:
	if headless:
		return
	view_mesh = ArrayMesh.new()
	view_inst = MeshInstance3D.new()
	view_inst.mesh = view_mesh
	var mat := StandardMaterial3D.new()
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.albedo_color = Color(0.85, 0.72, 0.65)
	view_inst.material_override = mat
	add_child(view_inst)
	var cam := Camera3D.new()
	cam.position = Vector3(1.6, 1.1, 2.0)
	add_child(cam)
	cam.look_at(Vector3(0, 0.85, 0))
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-45, 30, 0)
	add_child(light)


func _update_view(posed: PackedVector3Array) -> void:
	if headless:
		return
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = posed
	arrays[Mesh.ARRAY_NORMAL] = GEO.vertex_normals(posed, mesh["tris"])
	arrays[Mesh.ARRAY_INDEX] = mesh["tris"]
	view_mesh.clear_surfaces()
	view_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)


func _physics_process(_delta: float) -> void:
	if not running:
		return
	var seg := int(floor(float(tick) / TICKS_PER_POSE))
	var u := float(tick % TICKS_PER_POSE) / TICKS_PER_POSE
	var alpha := sin(PI * u)
	var pose: String = SK.POSES[seg]
	var f := SK.fk(sk, SK.local_rotations(sk, pose, alpha))
	var pos: PackedVector3Array = mesh["pos"]
	var t0 := Time.get_ticks_usec()
	var posed := SK.lbs(pos, W_lim, f)
	var dt := float(Time.get_ticks_usec() - t0)
	var ref := SK.lbs(pos, W_base, f)
	var emax := 0.0
	var bad := 0
	for i in posed.size():
		var p := posed[i]
		if not (is_finite(p.x) and is_finite(p.y) and is_finite(p.z)):
			bad += 1
			continue
		emax = maxf(emax, p.distance_to(ref[i]) * 100.0)
	c6["ticks"] += 1
	c6["nan_inf"] += bad
	c6["erro_max_cm"] = maxf(c6["erro_max_cm"], emax)
	tempo_lbs_us.append(dt)
	csv.append("%d,%s,%.4f,%.5f,%d,%.1f" % [tick, pose, alpha, emax, bad, dt])
	_update_view(posed)
	tick += 1
	if tick >= TICKS:
		running = false
		_finish()


func _finish() -> void:
	var wall := (Time.get_ticks_msec() - wall0) / 1000.0
	var tl := tempo_lbs_us
	var ok: bool = c6["ticks"] == TICKS and c6["nan_inf"] == 0 and c6["erro_max_cm"] <= 0.5 and c6["marcados"] <= c6["marcados_limite"]
	R["C6_corrida_60s"] = {"ticks": c6["ticks"], "ticks_exigidos": TICKS, "nan_inf": c6["nan_inf"],
		"erro_max_cm": c6["erro_max_cm"], "marcados_diagnostico": c6["marcados"], "marcados_limite": c6["marcados_limite"], "config": c6["config"],
		"tempo_parede_s": wall, "tempo_lbs_us_p50": EXP.percentile(tl, 50.0), "tempo_lbs_us_p95": EXP.percentile(tl, 95.0),
		"tempo_lbs_us_max": EXP.percentile(tl, 100.0), "passa": ok}
	var fa := FileAccess.open(out_dir.path_join("c6_ticks_r%d.csv" % rodada), FileAccess.WRITE)
	fa.store_string("\n".join(csv) + "\n")
	fa.close()
	_save_json()
	if rodada == 1:
		_write_summary()
	else:
		_write_summary_r2()
	print("[C6] passa=%s ticks=%d nan=%d erro_max=%.4fcm marcados=%d parede=%.1fs" % [str(ok), c6["ticks"],
		c6["nan_inf"], c6["erro_max_cm"], c6["marcados"], wall])
	get_tree().quit(0)


func _save_json() -> void:
	var fa := FileAccess.open(out_dir.path_join(json_name), FileAccess.WRITE)
	fa.store_string(JSON.stringify(R, " "))
	fa.close()


func _pf(b: bool) -> String:
	return "PASSA" if b else "FALHA"


func _write_summary() -> void:
	var L := PackedStringArray()
	L.append("# Resumo — execução Godot %s" % str(Engine.get_version_info()["string"]))
	L.append("")
	var e1: Dictionary = R["E1_transferencia"]
	L.append("## C1 transferência")
	for m: String in e1["_veredito"]["por_direcao"]:
		var d: Dictionary = e1["_veredito"]["por_direcao"][m]
		L.append("- %s: alta→baixa %s, baixa→alta %s, pior deformação %.3f cm" % [m, _pf(d["alta_baixa"]),
			_pf(d["baixa_alta"]), e1["_veredito"]["pior_deform_cm"][m]])
	L.append("- Recomendado: %s" % str(e1["_veredito"]["recomendado"]))
	var e2: Dictionary = R["E2_suavizacao"]
	L.append("")
	L.append("## C2 suavização")
	L.append("- Recomendado (pela letra): %s, menor teto %.2f, tetos %s" % [e2["_veredito"]["recomendado"],
		e2["_veredito"]["menor_teto"], str(e2["_veredito"]["tetos"])])
	L.append("")
	L.append("## C3 limites")
	L.append("- Recomendado: %s" % R["E3_limites"]["_veredito"]["recomendado"])
	L.append("")
	L.append("## C4 diagnóstico: %s (precisão %.3f, FP em pesos verdade %d)" % [_pf(R["E4_diagnostico"]["passa"]),
		R["E4_diagnostico"]["precisao"], R["E4_diagnostico"]["falsos_positivos_verdade"]])
	L.append("")
	L.append("## C5 twist: recomendado %s" % R["E5_twist"]["_veredito"]["recomendado"])
	L.append("")
	var c: Dictionary = R["C6_corrida_60s"]
	L.append("## C6 corrida 60 s: %s (ticks %d/%d, NaN %d, erro máx %.4f cm, marcados %d, parede %.1f s)" % [
		_pf(c["passa"]), c["ticks"], TICKS, c["nan_inf"], c["erro_max_cm"], c["marcados_diagnostico"], c["tempo_parede_s"]])
	var fa := FileAccess.open(out_dir.path_join("resumo_godot.md"), FileAccess.WRITE)
	fa.store_string("\n".join(L) + "\n")
	fa.close()


func _write_summary_r2() -> void:
	var L := PackedStringArray()
	L.append("# Resumo rodada 2 — execução Godot %s" % str(Engine.get_version_info()["string"]))
	var d: Dictionary = R["D_diagnostico"]
	L.append("")
	L.append("## D diagnóstico — recomendado: %s" % str(d["_veredito"]["recomendado"]))
	for mk: String in ["loA", "hiA"]:
		for v: String in ["euclidiano", "pose_ref", "visibilidade"]:
			var x: Dictionary = d[mk][v]
			L.append("- %s %s: %s, precisão %.3f, FP em verdade %d" % [mk, v, _pf(x["passa"]), x["precisao"], x["fp_verdade"]])
	var t: Dictionary = R["T_transferencia"]
	L.append("")
	L.append("## T transferência — recomendado: %s; passam: %s" % [str(t["_veredito"]["recomendado"]), str(t["_veredito"]["passam"])])
	for n: String in t["_veredito"]["pior_deform_cm"]:
		L.append("- %s: pior deformação %.3f cm, pior costura %.3f cm, pior erro de peso médio %.4f" % [n,
			t["_veredito"]["pior_deform_cm"][n], t["_veredito"]["pior_costura_cm"][n], t["_veredito"]["pior_peso_medio"][n]])
	L.append("")
	L.append("## R regressão: %s (%s)" % [_pf(R["R_regressao"]["passa"]), str(R["R_regressao"])])
	var c: Dictionary = R["C6_corrida_60s"]
	L.append("")
	L.append("## C6 corrida 60 s: %s (ticks %d/%d, NaN %d, erro máx %.4f cm, marcados %d ≤ %d, parede %.1f s)" % [
		_pf(c["passa"]), c["ticks"], TICKS, c["nan_inf"], c["erro_max_cm"], c["marcados_diagnostico"], c["marcados_limite"],
		c["tempo_parede_s"]])
	var fa := FileAccess.open(out_dir.path_join("resumo_godot_r2.md"), FileAccess.WRITE)
	fa.store_string("\n".join(L) + "\n")
	fa.close()
