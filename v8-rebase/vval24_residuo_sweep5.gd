extends SceneTree
## Varredura FINA da ponta REAL (V-VAL-24 residuo) — HEAD 29fe74f, GLB v7.
## O sweep3 media o APEX (b001 + 98,2 mm * d); a ponta real da malha fica a
## 92,4 mm de b001 (vi=382, 100% DEF-Bone.001) — 5,8 mm AQUEM do apex. Em
## ph 0,5 o apex mede -8,0 DENTRO mas a ponta real +7,3 FORA: a varredura
## do apex nao e a medida certa. Aqui cada candidato f (slerp canal->tronco
## medido em ph 0,25) e RESOLVIDO de verdade (iteracao em malha fechada,
## como vval24_rot.gd) e a PONTA REAL e medida por fase com o teste de
## sinal, junto com apex/meio para comparacao direta com o sweep3.
## Uso (sob Xvfb, no diretorio do projeto game/):
##   xvfb-run -a <godot> --script <este arquivo> -- ride
const PoseRegistry := preload("res://ui/menu_v2/pose_registry.gd")
const LEG := 0.9362
const VAG_LOCAL := Vector3(0.0, -0.033, 0.054) * LEG
const GLANS_LEN := 0.0982
const TARGET_F25 := Vector3(-0.651616, 0.758294, 0.019679)

var _cands := [0.10, 0.15, 0.20, 0.25, 0.30, 0.35, 0.40, 0.45]

func _init() -> void:
	_run.call_deferred()

func _bw(skel: Skeleton3D, b: String) -> Vector3:
	var idx := skel.find_bone(b)
	if idx < 0:
		return Vector3.INF
	return skel.global_transform * skel.get_bone_global_pose(idx).origin

func _anchor(skel: Skeleton3D) -> Vector3:
	var idx := skel.find_bone("DEF-spine")
	if idx < 0:
		return Vector3.INF
	return skel.global_transform * skel.get_bone_global_pose(idx) * VAG_LOCAL

func _skin_points(skel: Skeleton3D, model: Node) -> Array:
	var out: Array = []
	for n in model.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if not String(mi.name).begins_with("body"):
			continue
		var mesh: ArrayMesh = mi.mesh as ArrayMesh
		var skin: Skin = mi.skin
		if mesh == null or skin == null:
			continue
		for s in mesh.get_surface_count():
			var arrays: Array = mesh.surface_get_arrays(s)
			if arrays.is_empty():
				continue
			var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
			var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
			var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
			if verts.is_empty() or bones.is_empty() or normals.is_empty():
				continue
			for vi in verts.size():
				var p := Vector3.ZERO
				var nr := Vector3.ZERO
				for k in 4:
					var w: float = weights[vi * 4 + k]
					if w <= 0.0:
						continue
					var j: int = bones[vi * 4 + k]
					var bm: Transform3D = skel.get_bone_global_pose(j) * skin.get_bind_pose(j)
					p += bm * verts[vi] * w
					nr += (bm.basis * normals[vi]) * w
				out.append({"p": skel.global_transform * p, "n": (skel.global_transform.basis * nr).normalized()})
	return out

func _test2(pts: Array, q: Vector3) -> Dictionary:
	var best := {"d": 1e9, "p": Vector3.INF, "n": Vector3.UP, "sign": 0.0}
	for d in pts:
		var dd: float = (d["p"] as Vector3).distance_to(q)
		if dd < best["d"]:
			best = {"d": dd, "p": d["p"], "n": d["n"], "sign": 0.0}
	best["sign"] = (q - (best["p"] as Vector3)).dot(best["n"] as Vector3)
	return best

func _tip_vertex(pskel: Skeleton3D, penis: Node, base: Vector3, axis: Vector3) -> Dictionary:
	var best := Vector3.INF
	var best_along := -1e9
	var best_vi := -1
	for mi in penis.find_children("*", "MeshInstance3D", true, false):
		var mesh: ArrayMesh = mi.mesh as ArrayMesh
		var skin: Skin = mi.skin
		if mesh == null or skin == null:
			continue
		for s in mesh.get_surface_count():
			var arrays: Array = mesh.surface_get_arrays(s)
			if arrays.is_empty():
				continue
			var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
			var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
			if verts.is_empty() or bones.is_empty():
				continue
			for vi in verts.size():
				var p := Vector3.ZERO
				for k in 4:
					var w: float = weights[vi * 4 + k]
					if w <= 0.0:
						continue
					var j: int = bones[vi * 4 + k]
					p += (pskel.get_bone_global_pose(j) * skin.get_bind_pose(j)) * verts[vi] * w
				var w := pskel.global_transform * p
				var along := (w - base).dot(axis) * 1000.0
				if along > best_along:
					best_along = along
					best = w
					best_vi = vi
	return {"p": best, "along": best_along, "vi": best_vi}

func _glans_dir(pskel: Skeleton3D, penis: Node, base: Vector3, axis: Vector3) -> Vector3:
	var tip: Dictionary = _tip_vertex(pskel, penis, base, axis)
	var b001 := _bw(pskel, "Bone.001")
	return ((tip["p"] as Vector3) - b001).normalized()

func _run() -> void:
	var script_path := ""
	for pose in PoseRegistry.get_poses():
		if pose["id"] == "ride":
			script_path = pose["script_path"]
	var packed: PackedScene = load("res://ui/menu_v2/pose_stage.tscn")
	var stage: Node = packed.instantiate()
	stage.set_meta("pose_id", "ride")
	stage.set_meta("pose_script_path", script_path)
	stage.set_process(false)
	var vp := SubViewport.new()
	vp.size = Vector2i(960, 720)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	vp.add_child(stage)
	stage.set_process(false)
	for i in 3:
		await process_frame
	stage.call("_on_affordance_pressed")
	stage.call("_on_clothes_pressed")
	for i in 6:
		await process_frame
	var skel: Skeleton3D = stage.get("_skeleton")
	var pskel: Skeleton3D = stage.get("_penis_skeleton")
	var penis: Node = stage.get("_penis")
	var her_model: Node = stage.get("_model")
	var period := 1.0 / 0.6
	# --- referencia em ph 0,25 (fase da base) ---
	stage.set("_time", 0.25 * period)
	stage.call("_drive_motion")
	for i in 6:
		await process_frame
	var her_pelvis0 := _bw(skel, "DEF-spine")
	var head0 := _bw(skel, "DEF-spine.006")
	var anchor0 := _anchor(skel)
	var canal0 := (her_pelvis0 - anchor0).normalized()
	var torso0 := (head0 - her_pelvis0).normalized()
	var base := _bw(pskel, "DEF-Bone")
	var b001_0 := _bw(pskel, "Bone.001")
	var axis := (b001_0 - base).normalized()
	var g0 := _glans_dir(pskel, penis, base, axis)
	var f25 := canal0.slerp(torso0, 0.25).normalized()
	print("[ResSweep] canal0=%s torso0=%s angulo=%.1f deg" % [str(canal0), str(torso0), rad_to_deg(canal0.angle_to(torso0))])
	print("[ResSweep] f25_medido=%s alvo_29fe74f=%s angulo=%.2f deg" % [str(f25), str(TARGET_F25), rad_to_deg(f25.angle_to(TARGET_F25))])
	print("[ResSweep] g0_atual=%s angulo_g0_f25=%.2f deg |tip-b001|=%.1f mm" % [str(g0), rad_to_deg(g0.angle_to(f25)), ((_tip_vertex(pskel, penis, base, axis)["p"] as Vector3) - b001_0).length() * 1000.0])
	# --- resolver cada candidato (rotacao local de DEF-Bone.001) ---
	var d001_idx := pskel.find_bone("DEF-Bone.001")
	var par_idx := pskel.get_bone_parent(d001_idx)
	var q_par: Quaternion = (pskel.global_transform * pskel.get_bone_global_pose(par_idx)).basis.get_rotation_quaternion()
	var q0: Quaternion = pskel.get_bone_pose(d001_idx).basis.get_rotation_quaternion()
	var solved := {}
	for f in _cands:
		var target: Vector3 = canal0.slerp(torso0, f).normalized()
		var q: Quaternion = q0
		pskel.set_bone_pose_rotation(d001_idx, q)
		var err := 999.0
		for it in 6:
			var g := _glans_dir(pskel, penis, base, axis)
			err = rad_to_deg(g.angle_to(target))
			if err < 0.5:
				break
			var r_delta := Quaternion(g, target)
			var q_c: Quaternion = q_par.inverse() * r_delta * q_par
			q = (q_c * q).normalized()
			pskel.set_bone_pose_rotation(d001_idx, q)
			for i in 3:
				await process_frame
		var gfin := _glans_dir(pskel, penis, base, axis)
		print("[ResSweep] f=%.2f alvo=%s q=Quaternion(%.6f, %.6f, %.6f, %.6f) erro=%.2f deg b001_drift=%.2f mm" % [f, str(target), q.x, q.y, q.z, q.w, rad_to_deg(gfin.angle_to(target)), (_bw(pskel, "Bone.001") - b001_0).length() * 1000.0])
		solved[f] = {"q": q, "dir": target, "err": rad_to_deg(gfin.angle_to(target))}
		pskel.set_bone_pose_rotation(d001_idx, q0)
		for i in 2:
			await process_frame
	# --- medir ponta real por fase x candidato (skin 1x por fase) ---
	stage.set_process(false)
	for ph in [0.0, 0.25, 0.5, 0.75]:
		stage.set("_time", float(ph) * period)
		stage.call("_drive_motion")
		for i in 6:
			await process_frame
		var pts := _skin_points(skel, her_model)
		var anchor := _anchor(skel)
		var her_pelvis := _bw(skel, "DEF-spine")
		var canal := (her_pelvis - anchor).normalized()
		print("[ResSweep][ph %.2f] skin=%d anchor=%s canal=%s" % [ph, pts.size(), str(anchor), str(canal)])
		for f in _cands:
			var sol: Dictionary = solved[f]
			pskel.set_bone_pose_rotation(d001_idx, sol["q"])
			for i in 2:
				await process_frame
			var b001 := _bw(pskel, "Bone.001")
			var tipd: Dictionary = _tip_vertex(pskel, penis, base, axis)
			var tip: Vector3 = tipd["p"]
			var d: Vector3 = sol["dir"]
			var apex: Vector3 = b001 + d * GLANS_LEN
			var meio: Vector3 = b001 + d * (GLANS_LEN * 0.5)
			var rt := _test2(pts, tip)
			var ra := _test2(pts, apex)
			var rm := _test2(pts, meio)
			var tip_anchor: Vector3 = tip - anchor
			print("[ResSweep][ph %.2f] f=%.2f TIP dist=%.1f sign=%+.1f %s |tip-b001|=%.1f vi=%d near=%s | APEX dist=%.1f sign=%+.1f %s | MEIO dist=%.1f sign=%+.1f %s | tip-anchor=%s ang_gc=%.1f" % [ph, f, rt["d"] * 1000.0, rt["sign"] * 1000.0, "DENTRO" if rt["sign"] < 0.0 else "FORA", (tip - b001).length() * 1000.0, tipd["vi"], str(rt["p"]), ra["d"] * 1000.0, ra["sign"] * 1000.0, "DENTRO" if ra["sign"] < 0.0 else "FORA", rm["d"] * 1000.0, rm["sign"] * 1000.0, "DENTRO" if rm["sign"] < 0.0 else "FORA", str(tip_anchor), rad_to_deg(((tip - b001).normalized()).angle_to(canal))])
		pskel.set_bone_pose_rotation(d001_idx, q0)
		for i in 2:
			await process_frame
	print("[ResSweep] done")
	quit()
