extends SceneTree
## Diagnostico V-VAL-24 (Fidelidade V30) — HEAD 12a75ce, worktree limpa.
## Uso (sob Xvfb, no diretorio do projeto game/):
##   xvfb-run -a <godot> --script <este arquivo> -- ride
## Mede por fase (ride 0,6 Hz, 4 fases), roupa OFF:
##   - os 15 ossos da peca (nome, pai, posicao mundial)
##   - vertice da ponta da malha: indice, superficie, pesos de osso
##   - direcao da glande (Bone.001->meshtip) vs direcao do canal
##     (ancora->DEF-spine) vs eixo da haste; angulos entre elas
##   - VARREDURA 1 (glande): ponta = Bone.001 + 98,2mm * slerp(g0, canal, f),
##     f=0..1 passo 0,125 -> dentro/fora + distancia a pele, por fase
##   - VARREDURA 2 (peca inteira): rotacao rigida da peca em torno da base
##     (DEF-Bone) em direcao ao canal, theta=0..60 deg passo 10 -> ponta e
##     estacoes 150/180/210 dentro/fora, por fase
##   - quaternioes globais de DEF-Bone.001 e do pai, para calcular a nova
##     rotacao local de um f escolhido
const PoseRegistry := preload("res://ui/menu_v2/pose_registry.gd")
const LEG := 0.9362
const VAG_LOCAL := Vector3(0.0, -0.033, 0.054) * LEG

var _pose_id := "ride"

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() >= 1:
		_pose_id = args[0]
	_run.call_deferred()

func _bw(skel: Skeleton3D, b: String) -> Vector3:
	var idx := skel.find_bone(b)
	if idx < 0:
		return Vector3.INF
	return skel.global_transform * skel.get_bone_global_pose(idx).origin

func _bname(skel: Skeleton3D, idx: int) -> String:
	if idx < 0:
		return "-"
	return skel.get_bone_name(idx)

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

func _nearest(pts: Array, q: Vector3) -> Dictionary:
	var best := {"p": Vector3.INF, "n": Vector3.UP, "d": 1e9}
	for d in pts:
		var dd: float = (d["p"] as Vector3).distance_to(q)
		if dd < best["d"]:
			best = {"p": d["p"], "n": d["n"], "d": dd}
	return best

func _test(pts: Array, label: String, q: Vector3) -> String:
	var nr := _nearest(pts, q)
	var sign: float = (q - (nr["p"] as Vector3)).dot(nr["n"] as Vector3)
	return "%s dist=%.1f sign=%+.1f -> %s" % [label, nr["d"] * 1000.0, sign * 1000.0, "DENTRO" if sign < 0.0 else "FORA"]

func _run() -> void:
	var script_path := ""
	for pose in PoseRegistry.get_poses():
		if pose["id"] == _pose_id:
			script_path = pose["script_path"]
	var packed: PackedScene = load("res://ui/menu_v2/pose_stage.tscn")
	var stage: Node = packed.instantiate()
	stage.set_meta("pose_id", _pose_id)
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
	# --- ossos da peca: hierarquia + posicoes (t0) ---
	print("[Diag] === ossos da peca (t0) ===")
	for bi in pskel.get_bone_count():
		var nm := pskel.get_bone_name(bi)
		var par := pskel.get_bone_parent(bi)
		print("[Diag] bone %d %s parent=%s world=%s" % [bi, nm, _bname(pskel, par), str(_bw(pskel, nm))])
	# --- ponta da malha: vertice + pesos (t0) ---
	var base := _bw(pskel, "DEF-Bone")
	var b001 := _bw(pskel, "Bone.001")
	var axis := (b001 - base).normalized()
	var best_tip := Vector3.INF
	var best_along := -1e9
	var best_vi := -1
	var best_surf := -1
	var best_mi: MeshInstance3D = null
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
					best_tip = w
					best_vi = vi
					best_surf = s
					best_mi = mi
	print("[Diag] meshtip vi=%d surf=%d mesh=%s tip=%s along=%.1f" % [best_vi, best_surf, best_mi.name if best_mi else "?", str(best_tip), best_along])
	if best_mi != null:
		var arrays: Array = (best_mi.mesh as ArrayMesh).surface_get_arrays(best_surf)
		var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
		var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
		for k in 4:
			var w: float = weights[best_vi * 4 + k]
			var j: int = bones[best_vi * 4 + k]
			print("[Diag] meshtip peso k=%d bone=%s w=%.3f" % [k, _bname(pskel, j), w])
	# quaternioes para o calculo da nova rotacao local de DEF-Bone.001
	var d001_idx := pskel.find_bone("DEF-Bone.001")
	var d001_par := pskel.get_bone_parent(d001_idx)
	var d001_global: Transform3D = pskel.global_transform * pskel.get_bone_global_pose(d001_idx)
	var par_global: Transform3D = pskel.global_transform * pskel.get_bone_global_pose(d001_par) if d001_par >= 0 else Transform3D.IDENTITY
	print("[Diag] DEF-Bone.001 parent=%s global_rot=%s global_pos=%s" % [_bname(pskel, d001_par), str(d001_global.basis.get_rotation_quaternion()), str(d001_global.origin)])
	print("[Diag] parent global_rot=%s" % str(par_global.basis.get_rotation_quaternion()))
	# --- varredura por fase ---
	var period := 1.0 / 0.6
	stage.set_process(false)
	for ph in [0.0, 0.25, 0.5, 0.75]:
		stage.set("_time", float(ph) * period)
		stage.call("_drive_motion")
		for i in 6:
			await process_frame
		var her_pelvis := _bw(skel, "DEF-spine")
		var anchor := _anchor(skel)
		base = _bw(pskel, "DEF-Bone")
		b001 = _bw(pskel, "Bone.001")
		axis = (b001 - base).normalized()
		# ponta da malha nesta fase (recalculada: a peca e estatica, mas recalcular e barato e prova)
		var tip := Vector3.INF
		var tip_along := -1e9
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
					if along > tip_along:
						tip_along = along
						tip = w
		var glans_dir := (tip - b001).normalized()
		var glans_len := (tip - b001).length()
		var canal_dir := (her_pelvis - anchor).normalized()
		var ang_gc := rad_to_deg(glans_dir.angle_to(canal_dir))
		var ang_ac := rad_to_deg(axis.angle_to(canal_dir))
		var ang_ag := rad_to_deg(axis.angle_to(glans_dir))
		print("[Diag][ph %.2f] her_pelvis=%s anchor=%s | axis=%s canal=%s glans=%s len=%.1f mm" % [ph, str(her_pelvis), str(anchor), str(axis), str(canal_dir), str(glans_dir), glans_len * 1000.0])
		print("[Diag][ph %.2f] angulos: glande-canal=%.1f eixo-canal=%.1f eixo-glande=%.1f | tip atual: %s" % [ph, ang_gc, ang_ac, ang_ag, _test(_skin_points(skel, her_model), "tip", tip)])
		var pts := _skin_points(skel, her_model)
		print("[Diag][ph %.2f] skin verts=%d" % [ph, pts.size()])
		# VARREDURA 1: so a glande gira (em torno de Bone.001), f=0..1 ate o canal
		print("[Diag][ph %.2f] --- varredura 1: glande -> canal ---" % ph)
		for f in [0.0, 0.125, 0.25, 0.375, 0.5, 0.625, 0.75, 0.875, 1.0]:
			var d: Vector3 = glans_dir.slerp(canal_dir, f).normalized()
			var q: Vector3 = b001 + d * glans_len
			print("[Diag][ph %.2f] f=%.3f dir=%s %s" % [ph, f, str(d), _test(pts, "tip", q)])
		# VARREDURA 2: peca inteira gira em torno da base, theta ate o canal
		print("[Diag][ph %.2f] --- varredura 2: peca inteira -> canal ---" % ph)
		var rot_axis := axis.cross(canal_dir)
		if rot_axis.length() < 0.001:
			rot_axis = Vector3.UP
		rot_axis = rot_axis.normalized()
		for theta_deg in [0.0, 10.0, 20.0, 30.0, 40.0, 50.0, 60.0]:
			var qrot := Quaternion(rot_axis, deg_to_rad(theta_deg))
			var rtip: Vector3 = base + qrot * (tip - base)
			var line := "[Diag][ph %.2f] th=%.0f tip %s" % [ph, theta_deg, _test(pts, "tip", rtip)]
			for along_mm in [150.0, 180.0, 210.0]:
				var st: Vector3 = base + qrot * (axis * (along_mm / 1000.0))
				line += " | " + _test(pts, "st%d" % int(along_mm), st)
			print(line)
	print("[Diag] done %s" % _pose_id)
	quit()
