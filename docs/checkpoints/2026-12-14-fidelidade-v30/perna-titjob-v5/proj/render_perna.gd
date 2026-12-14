extends SceneTree
## Titjob proto P (sobre O): dedos dele atras do domo (maos P + indent4/underbulge2 medial+inferior/medialchannel), domo redondo sem prateleira; split UV/thumbtuck/cap r20 preservados.
## Titjob proto C: IK maos->haste + peca conectada + cage repintada (virilha).
## SEM ROUPA: hide SOMENTE dress_001* + panties_001* (nunca body_010*).
## body_010* NUNCA oculto (normativo); diag nao oculta nada.
## Args: -- cage=<res path> dict=<nome> hip=<forcar corr_hip_flex_ass ou -1> tag=<sufixo>
const OUT_DIR := "/home/hatch/workspace/scratch/perna-titjob-v5-2026-12-14/renders"
const MORPHS := ["corr_breast_titjob_l", "corr_breast_titjob_r", "corr_torso_titjob",
	"corr_hip_flex_ass", "corr_hip_flex_ride"]
const DriverScript := preload("res://aux_driver.gd")
# Peca: rot X -24deg escala 1.12, ponta (0,0.815,0.150) encostada esterno/peitos,
# base (0,0.591,0.185) p/ frente/baixo entre maos/coxas, meio haste z~0.205.
const PENIS_POS := Vector3(0.019, -0.592, 0.513)
const PENIS_ROT_X_DEG := -24.0
const PENIS_SCALE := 1.12
var world: Node3D
var cam: Camera3D
var vp: SubViewport
var table_iso: Dictionary
var base_iso: Dictionary
var probe := {}
var cage_path := "res://cage_bridge.glb"
var dict_name := "depoisC"
var hip_force := -1.0
var tag := "G"
var breast := "b"
var thigh := "a"
var indent_w := 1.0
var hands_path := "res://hands_pov.glb"
var fshort_w := 1.0
var groin_w := 1.0
var under_w := 1.0
var tuck_w := 1.0
var dose_w := 1.0
var medial_w := 1.0
var qdose_w := 1.0
var thighslim_w := 1.0
var rdose_w := 1.0
var rthigh_w := 1.0
var ndose_w := 1.0
var sdose_w := 1.0
var bdose_w := 1.0
var npdose_w := 1.0
var thdose_w := 1.0
var udose_w := 0.0
var vdose_w := 0.0
var xdose_w := 0.0
var diag := 0
var legdose_w := 0.0
var legstack_w := 1.0
var rotula_w := 0.0
var canela_w := 0.0
var cauda_w := 0.0
var ext_dy := 0.0
const CLAUSE := "Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."

func _find_skel(n: Node) -> Skeleton3D:
	if n is Skeleton3D: return n
	for c in n.get_children():
		var r := _find_skel(c)
		if r: return r
	return null

func _find_mesh(n: Node, out: Array) -> void:
	if n is MeshInstance3D: out.append(n)
	for c in n.get_children(): _find_mesh(c, out)

func _apply_dict(skel: Skeleton3D, path: String) -> int:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	var applied := 0
	for bone_name in d.keys():
		var i := skel.find_bone(bone_name)
		if i < 0: continue
		var e: Dictionary = d[bone_name]
		var p: Array = e["pos"]; var r: Array = e["rot"]; var s: Array = e["scale"]
		skel.set_bone_pose_position(i, Vector3(p[0], p[1], p[2]))
		skel.set_bone_pose_rotation(i, Quaternion(r[0], r[1], r[2], r[3]).normalized())
		skel.set_bone_pose_scale(i, Vector3(s[0], s[1], s[2]))
		applied += 1
	return applied

func _bone_global(skel: Skeleton3D, bone_name: String) -> Vector3:
	var i := skel.find_bone(bone_name)
	return skel.global_transform * skel.get_bone_global_pose_no_override(i).origin

func _driver_weights(skel: Skeleton3D, table: Dictionary) -> Dictionary:
	var out := {}
	for morph in MORPHS:
		var spec: Dictionary = table[morph]
		var guides: Array = spec["guides"]; var scale: float = spec["scale_deg"]
		var feat := []
		for gd in guides:
			var q := skel.get_bone_pose_rotation(skel.find_bone(gd))
			var br: Array = base_iso[gd]["rot"]
			var qb := Quaternion(br[0], br[1], br[2], br[3]).normalized()
			feat.append(rad_to_deg(q.angle_to(qb)))
		var total := 0.0
		var examples: Array = spec["examples"]; var coef: Array = spec["rbf_coef"]
		for ei in examples.size():
			var ef: Array = examples[ei]["features_deg"]; var d2 := 0.0
			for k in feat.size():
				var dd: float = (feat[k] - float(ef[k])) / scale
				d2 += dd * dd
			total += float(coef[ei]) * exp(-d2)
		out[morph] = clampf(total, 0.0, 1.0)
	return out

func _shot(path: String) -> void:
	for i in 5: await process_frame
	var img: Image = vp.get_texture().get_image()
	print("[render] ", path, " err=", img.save_png(path))

func _init() -> void: _run.call_deferred()

func _run() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("cage="): cage_path = a.trim_prefix("cage=")
		elif a.begins_with("dict="): dict_name = a.trim_prefix("dict=")
		elif a.begins_with("hip="): hip_force = float(a.trim_prefix("hip="))
		elif a.begins_with("tag="): tag = a.trim_prefix("tag=")
		elif a.begins_with("breast="): breast = a.trim_prefix("breast=")
		elif a.begins_with("thigh="): thigh = a.trim_prefix("thigh=")
		elif a.begins_with("indent="): indent_w = float(a.trim_prefix("indent="))
		elif a.begins_with("hands="): hands_path = a.trim_prefix("hands=")
		elif a.begins_with("fshort="): fshort_w = float(a.trim_prefix("fshort="))
		elif a.begins_with("groin="): groin_w = float(a.trim_prefix("groin="))
		elif a.begins_with("under="): under_w = float(a.trim_prefix("under="))
		elif a.begins_with("tuck="): tuck_w = float(a.trim_prefix("tuck="))
		elif a.begins_with("dose="): dose_w = float(a.trim_prefix("dose="))
		elif a.begins_with("medial="): medial_w = float(a.trim_prefix("medial="))
		elif a.begins_with("qdose="): qdose_w = float(a.trim_prefix("qdose="))
		elif a.begins_with("thighslim="): thighslim_w = float(a.trim_prefix("thighslim="))
		elif a.begins_with("rdose="): rdose_w = float(a.trim_prefix("rdose="))
		elif a.begins_with("rthigh="): rthigh_w = float(a.trim_prefix("rthigh="))
		elif a.begins_with("ndose="): ndose_w = float(a.trim_prefix("ndose="))
		elif a.begins_with("sdose="): sdose_w = float(a.trim_prefix("sdose="))
		elif a.begins_with("bdose="): bdose_w = float(a.trim_prefix("bdose="))
		elif a.begins_with("npdose="): npdose_w = float(a.trim_prefix("npdose="))
		elif a.begins_with("thdose="): thdose_w = float(a.trim_prefix("thdose="))
		elif a.begins_with("udose="): udose_w = float(a.trim_prefix("udose="))
		elif a.begins_with("vdose="): vdose_w = float(a.trim_prefix("vdose="))
		elif a.begins_with("xdose="): xdose_w = float(a.trim_prefix("xdose="))
		elif a.begins_with("diag="): diag = int(a.trim_prefix("diag="))
		elif a.begins_with("legdose="): legdose_w = float(a.trim_prefix("legdose="))
		elif a.begins_with("legstack="): legstack_w = float(a.trim_prefix("legstack="))
		elif a.begins_with("rotula="): rotula_w = float(a.trim_prefix("rotula="))
		elif a.begins_with("canela="): canela_w = float(a.trim_prefix("canela="))
		elif a.begins_with("cauda="): cauda_w = float(a.trim_prefix("cauda="))
		elif a.begins_with("ext_dy="): ext_dy = float(a.trim_prefix("ext_dy="))
	DirAccess.make_dir_recursive_absolute(OUT_DIR)
	table_iso = JSON.parse_string(FileAccess.get_file_as_string("res://driver_table_ISO.json"))
	base_iso = JSON.parse_string(FileAccess.get_file_as_string("res://dicts_reparent_ISO/base.json"))
	vp = SubViewport.new(); vp.size = Vector2i(720, 960)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	world = Node3D.new(); vp.add_child(world)
	var env := WorldEnvironment.new(); var e := Environment.new()
	e.background_mode = Environment.BG_COLOR; e.background_color = Color(0.16, 0.16, 0.18)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.85, 0.85, 0.88); e.ambient_light_energy = 1.0
	env.environment = e; world.add_child(env)
	var sun := DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-35, 30, 0)
	sun.light_energy = 0.8; world.add_child(sun)
	var fill := DirectionalLight3D.new(); fill.rotation_degrees = Vector3(-10, -140, 0)
	fill.light_energy = 0.35; world.add_child(fill)
	cam = Camera3D.new(); cam.fov = 35.0; world.add_child(cam); cam.current = true

	var packed: PackedScene = load(cage_path)
	var inst: Node = packed.instantiate(); world.add_child(inst)
	var skel := _find_skel(inst)
	var applied := _apply_dict(skel, "res://dicts/" + dict_name + ".json")
	var driver = DriverScript.new(); skel.add_child(driver)
	var meshes: Array = []; _find_mesh(inst, meshes)
	var hidden := []; var visible_names := []
	for mi in meshes:
		var m := mi as MeshInstance3D
		if m.name.begins_with("dress_001") or m.name.begins_with("panties_001"):
			m.visible = false; hidden.append(m.name)
		else:
			visible_names.append(m.name)
	for i in 4: await process_frame
	var w := _driver_weights(skel, table_iso)
	if hip_force >= 0.0: w["corr_hip_flex_ass"] = hip_force
	w["protoD_squeeze"] = 1.0
	w["protoD_groin"] = legstack_w
	w["protoE_wrap"] = 1.0
	w["protoF_breast"] = 0.0
	w["protoG_breast_a"] = 1.0 if breast == "a" else 0.0
	w["protoG_breast_b"] = 1.0 if breast == "b" else 0.0
	w["protoG_breast_c"] = 1.0 if breast == "c" else 0.0
	w["protoG_thigh"] = legstack_w
	w["protoH_cap"] = 1.0
	w["protoH_thigh2"] = legstack_w
	w["protoH_breast_b2"] = 1.0 if breast == "b2" else 0.0
	w["protoI_squeeze"] = 1.0
	w["protoI_thigh3"] = legstack_w
	w["protoJ_capdome"] = 1.0
	w["protoJ_squeeze2"] = 1.0
	w["protoJ_thigh4"] = legstack_w
	w["protoK_capdome2"] = 1.0
	w["protoL_thigh5"] = 1.0 if thigh == "l" else 0.0
	w["protoM_thigh6a"] = legstack_w if thigh == "a" else 0.0
	w["protoM_thigh6b"] = 1.0 if thigh == "b" else 0.0
	w["protoM_indent"] = 0.0
	w["protoM_fingervol"] = 1.0
	w["protoN_grointopo_a"] = groin_w if thigh == "a" else 0.0
	w["protoN_grointopo_b"] = groin_w if thigh == "b" else 0.0
	w["protoN_fingershort"] = fshort_w
	w["protoN_indent2"] = 0.0
	w["protoO_thumbtuck"] = tuck_w
	w["protoO_indent3"] = 0.0
	w["protoO_underbulge"] = 0.0
	w["protoP_indent4"] = indent_w * dose_w
	w["protoP_underbulge2"] = under_w * dose_w
	w["protoP_medialchannel"] = medial_w * dose_w
	w["protoQ_sidewall"] = qdose_w
	w["protoQ_topsep"] = qdose_w
	w["protoQ_thighslim"] = thighslim_w * legstack_w
	w["protoR_tophump"] = rdose_w
	w["protoR_volume"] = rdose_w
	w["protoR_groinread"] = rthigh_w * legstack_w
	w["protoS_nipcap"] = ndose_w
	w["protoS_thighpose"] = sdose_w * legstack_w
	w["protoT_bigbreast"] = bdose_w
	w["protoT_nipprotrude"] = npdose_w
	w["protoT_thumbdent"] = thdose_w
	w["protoU_nipdense"] = udose_w
	w["protoU_valleyfill"] = vdose_w
	w["protoV_nipprofile"] = xdose_w
	w["protoPerna_legfix"] = legdose_w
	w["protoPerna_rotula"] = rotula_w
	w["protoPerna_canela"] = canela_w
	w["protoPerna_coxacauda"] = cauda_w
	for mi in meshes:
		var m := mi as MeshInstance3D
		for morph in MORPHS + ["protoD_squeeze", "protoD_groin", "protoE_wrap", "protoF_breast", "protoG_breast_a", "protoG_breast_b", "protoG_breast_c", "protoG_thigh", "protoH_cap", "protoH_thigh2", "protoH_breast_b2", "protoI_squeeze", "protoI_thigh3", "protoJ_capdome", "protoJ_squeeze2", "protoJ_thigh4", "protoK_capdome2", "protoL_thigh5", "protoM_thigh6a", "protoM_thigh6b", "protoM_indent", "protoM_fingervol", "protoN_grointopo_a", "protoN_grointopo_b", "protoN_fingershort", "protoN_indent2", "protoO_thumbtuck", "protoO_indent3", "protoO_underbulge", "protoP_indent4", "protoP_underbulge2", "protoP_medialchannel", "protoQ_sidewall", "protoQ_topsep", "protoQ_thighslim", "protoR_tophump", "protoR_volume", "protoR_groinread", "protoS_nipcap", "protoS_thighpose", "protoT_bigbreast", "protoT_nipprotrude", "protoT_thumbdent", "protoU_nipdense", "protoU_valleyfill", "protoV_nipprofile", "protoPerna_legfix", "protoPerna_rotula", "protoPerna_canela", "protoPerna_coxacauda"]:
			var bi := m.find_blend_shape_by_name(morph)
			if bi >= 0: m.set_blend_shape_value(bi, w[morph])
	var pp: PackedScene = load("res://penis_hibana.glb")
	var pinst: Node3D = pp.instantiate()
	pinst.position = PENIS_POS + Vector3(0, ext_dy, 0)
	pinst.rotation_degrees = Vector3(PENIS_ROT_X_DEG, 0, 0)
	pinst.scale = Vector3.ONE * PENIS_SCALE
	world.add_child(pinst)
	var hp: PackedScene = load(hands_path)
	var hinst: Node3D = hp.instantiate()
	hinst.position = Vector3(0, ext_dy, 0)
	world.add_child(hinst)
	for i in 4: await process_frame
	var lo := Vector3(1e9, 1e9, 1e9); var hi := Vector3(-1e9, -1e9, -1e9)
	for bi in skel.get_bone_count():
		if not skel.get_bone_name(bi).begins_with("DEF-"): continue
		var o := _bone_global(skel, skel.get_bone_name(bi))
		lo = lo.min(o); hi = hi.max(o)
	var center := (lo + hi) * 0.5; var ext := hi - lo
	var size: float = maxf(maxf(ext.y, ext.x * 1.33), 0.6); var dist := size * 2.3
	var chest := (_bone_global(skel, "DEF-breast.L") + _bone_global(skel, "DEF-breast.R")) * 0.5
	var head := _bone_global(skel, "DEF-spine.006") + Vector3(0, 0.10, 0)
	var hand_l := _bone_global(skel, "DEF-hand.L"); var hand_r := _bone_global(skel, "DEF-hand.R")
	var elbow_l := _bone_global(skel, "DEF-forearm.L"); var elbow_r := _bone_global(skel, "DEF-forearm.R")
	var torso_mid := chest + Vector3(0, -0.22, 0)
	var grip_mid := (hand_l + hand_r) * 0.5 + Vector3(0, -0.04, 0.03)
	probe[tag] = {"cage": cage_path, "dict": dict_name, "hip_force": hip_force,
		"applied": applied, "weights": w, "hidden": hidden, "visible_meshes": visible_names,
		"chest": str(chest), "head": str(head), "hand_l": str(hand_l), "hand_r": str(hand_r),
		"elbow_l": str(elbow_l), "elbow_r": str(elbow_r), "bbox_lo": str(lo), "bbox_hi": str(hi),
		"penis_pos": str(PENIS_POS + Vector3(0, ext_dy, 0)), "ext_dy": ext_dy, "penis_rot_x": PENIS_ROT_X_DEG, "penis_scale": PENIS_SCALE, "breast_variant": breast, "thigh": thigh, "indent": indent_w, "hands": hands_path, "fshort": fshort_w, "groin": groin_w, "under": under_w, "tuck": tuck_w, "dose": dose_w, "medial": medial_w, "qdose": qdose_w, "thighslim": thighslim_w, "rdose": rdose_w, "rthigh": rthigh_w, "ndose": ndose_w, "sdose": sdose_w, "bdose": bdose_w, "npdose": npdose_w, "thdose": thdose_w, "udose": udose_w, "vdose": vdose_w, "xdose": xdose_w, "diag": diag, "clause": CLAUSE}
	print("[probe] ", tag, " cage=", cage_path, " applied=", applied, " hidden_n=", hidden.size(), " w=", w)
	print("[probe] ", tag, " chest=", chest, " handL=", hand_l, " handR=", hand_r, " elbowL=", elbow_l, " elbowR=", elbow_r)
	var views := {
		"front": [center + Vector3(0, 0, dist), center],
		"f080close": [torso_mid + Vector3(0, 0.22, 1.18), torso_mid],
		"gripclose": [grip_mid + Vector3(0.12, 0.10, 0.62), grip_mid],
		"quarter": [center + Vector3(dist * 0.54, 0, dist * 0.84), center],
		"profile": [center + Vector3(dist, 0, 0), center],
		"face": [head + Vector3(0, 0.05, 0.55), head + Vector3(0, 0.02, 0)],
		"groin": [Vector3(0, 0.42, 1.05), Vector3(0, 0.40, 0.05)],
		"chestprof": [Vector3(0.95, 0.72, 0.25), Vector3(0, 0.70, 0.15)],
		"nipclose": [Vector3(0.30, 0.80, 0.74), Vector3(0.04, 0.66, 0.20)],
	}
	for view in views.keys():
		cam.position = views[view][0]; cam.look_at(views[view][1], Vector3.UP)
		await _shot(OUT_DIR + "/" + tag + "_" + view + ".png")
	var f := FileAccess.open(OUT_DIR + "/../probe_" + tag + ".json", FileAccess.WRITE)
	f.store_string(JSON.stringify(probe, "\t")); f.close()
	quit(0)
