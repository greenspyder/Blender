extends SceneTree
## Sonda de leitura do blow_grossa e da opening (2026-12-18): mede
## boca/garganta/lingua/olho/pele no blow e sulco/maos/perfil na
## opening, e salva quadros reais do palco (frente, zoom, perfil).
## Uso: godot --path <game> -s tests/blow_opening_probe.gd -- <pose> <dir>
## NAO valida Android. Mede o que a camera le, nao estado interno.

var _stage: Node3D
var _skel: Skeleton3D
var _dir := ""


func _initialize() -> void:
	call_deferred("_run")


func _wait(n: int) -> void:
	for _i in n:
		await process_frame


func _skinned_world(mat_name: String) -> PackedVector3Array:
	return _skin_mat(mat_name)[0]


func _skin_mat(mat_name: String) -> Array:
	var out := PackedVector3Array()
	var topw := PackedFloat32Array()
	for node in _stage.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi.mesh == null or not mi.visible:
			continue
		for s in mi.mesh.get_surface_count():
			var smat := mi.mesh.surface_get_material(s)
			if smat == null or String(smat.resource_name) != mat_name:
				continue
			var arr := mi.mesh.surface_get_arrays(s)
			var vv: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var bb: PackedInt32Array = arr[Mesh.ARRAY_BONES]
			var ww: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS]
			var per: int = bb.size() / maxi(vv.size(), 1)
			var sk := mi.skin
			var skel := _skel_for(mi)
			var base := mi.global_transform
			if mat_name == "skin.lips":
				for q in mini(sk.get_bind_count(), 6):
					print("DBGN ", sk.get_bind_name(q))
			print("DBGB ", bb[0], " ", bb[1], " bn=", sk.get_bind_bone(bb[0]), " bc=", sk.get_bind_count())
			print("DBGSK ", mi.name, " sk=", sk != null, " per=", per, " vv=", vv.size(), " bb=", bb.size(), " skel=", skel != null)
			for i in vv.size():
				var p := Vector3.ZERO
				var tw := 0.0
				var wsum := 0.0
				for k in per:
					var bi := bb[i * per + k]
					var w := ww[i * per + k]
					if w <= 0.0 or bi < 0:
						continue
					if skel != null and sk != null and bi < sk.get_bind_count():
						var bn: int = skel.find_bone(String(sk.get_bind_name(bi)))
						wsum += w
						if bn >= 0:
							p += w * (skel.global_transform * skel.get_bone_global_pose(bn) * sk.get_bind_pose(bi) * vv[i])
					if bi < sk.get_bind_count() and String(sk.get_bind_name(bi)).begins_with("DEF-lip.T"):
						tw += w
				if wsum > 0.0:
					p /= wsum
				out.append(base * p if skel != null else base * vv[i])
				topw.append(tw)
	return [out, topw]


func _skel_for(mi: MeshInstance3D) -> Skeleton3D:
	var n: Node = mi
	while n != null:
		if n is Skeleton3D:
			return n
		n = n.get_parent()
	return _skel


func _mesh_verts_world(mat_name: String) -> PackedVector3Array:
	return _skinned_world(mat_name)


func _mesh_verts_local(mat_name: String) -> PackedVector3Array:
	var out := PackedVector3Array()
	for node in _stage.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi.mesh == null or not mi.visible:
			continue
		for s in mi.mesh.get_surface_count():
			var smat := mi.mesh.surface_get_material(s)
			if smat == null or String(smat.resource_name) != mat_name:
				continue
			var arr := mi.mesh.surface_get_arrays(s)
			out.append_array(arr[Mesh.ARRAY_VERTEX])
	return out


func _piece_verts_world() -> PackedVector3Array:
	return _mesh_verts_world("skin.coc.001")


func _bone(bn: String) -> Vector3:
	var i := _skel.find_bone(bn)
	if i < 0:
		return Vector3.ZERO
	return _skel.global_transform * _skel.get_bone_global_pose(i).origin


func _head_axis() -> Array:
	var hi := _skel.find_bone("DEF-spine.006")
	if hi < 0:
		return [Vector3.UP, Vector3.BACK, Vector3.ZERO]
	var xf := _skel.global_transform * _skel.get_bone_global_pose(hi)
	var up := (xf.basis * Vector3.UP).normalized()
	var fwd := (xf.basis * Vector3.FORWARD).normalized()
	return [up, fwd, xf.origin]


func _nearest(p: Vector3, pts: PackedVector3Array) -> float:
	var best := 999.0
	for v in pts:
		var d := p.distance_to(v)
		if d < best:
			best = d
	return best


func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	if img != null:
		img.save_png(_dir.path_join(name + ".png"))


func _cam_look(name: String, eye: Vector3, look: Vector3, fov: float = 32.0) -> void:
	var cam := _stage.get("_camera") as Camera3D
	if cam == null:
		return
	cam.fov = fov
	cam.global_transform = Transform3D(Basis.looking_at((look - eye).normalized(), Vector3.UP), eye)
	await _wait(2)
	await _shot(name)


func _apply(t: float) -> void:
	_stage.set("_time", t)
	await _wait(6)


func _lip_gap(lipv: PackedVector3Array, top_w: PackedFloat32Array, up: Vector3, c: Vector3) -> float:
	var top_in := INF
	var bot_in := -INF
	for i in lipv.size():
		var q := (lipv[i] - c).dot(up)
		if top_w[i] > 0.30:
			top_in = minf(top_in, q)
		elif top_w[i] < 0.05:
			bot_in = maxf(bot_in, q)
	if is_inf(top_in) or is_inf(bot_in):
		return 0.0
	print("DBGC ", c, " ", lipv[0], " ", lipv.size())
	var qmn := INF
	var qmx := -INF
	for q3 in lipv:
		var qq := (q3 - c).dot(up)
		qmn = minf(qmn, qq)
		qmx = maxf(qmx, qq)
	for i5 in lipv.size():
		var qq5 := (lipv[i5] - c).dot(up)
		if qq5 > 1.0:
			print("DBGX i=", i5, " q=", qq5, " w=", top_w[i5], " v=", lipv[i5])
	print("DBGG ", top_in, " ", bot_in, " qrange ", qmn, " ", qmx)
	return (top_in - bot_in) * 1000.0


func _lips_data() -> Array:
	return _skin_mat("skin.lips")


func _blow(t: float) -> void:
	await _apply(t)
	var axis := _head_axis()
	var up: Vector3 = axis[0]
	var head: Vector3 = axis[2]
	var lat := (_bone("DEF-cheek.B.L") - _bone("DEF-cheek.B.R")).normalized()
	var lips_t := (_bone("DEF-lip.T.L") + _bone("DEF-lip.T.R")) * 0.5
	var lips_b := (_bone("DEF-lip.B.L") + _bone("DEF-lip.B.R")) * 0.5
	var mouth_c: Vector3 = (lips_t + lips_b) * 0.5
	var entry: Vector3 = _stage.get("_canal_state").get("entry", Vector3.ZERO)
	var fwd: Vector3 = ((entry - mouth_c).normalized() if entry != Vector3.ZERO else (mouth_c - head).normalized())
	var outw: Vector3 = -fwd
	var lipdata := _lips_data()
	var mxw := 0.0
	for q in lipdata[1]:
		mxw = maxf(mxw, q)
	print("DBGW maxw=", mxw, " n=", lipdata[1].size())
	var mxw2 := 0.0
	for q9 in lipdata[1]:
		mxw2 = maxf(mxw2, q9)
	print("DBGW2 ", mxw2, " ", lipdata[0][0] if lipdata[0].size() > 0 else Vector3.ZERO)
	var gap := _lip_gap(lipdata[0], lipdata[1], up, mouth_c)
	var gapb := (_bone("DEF-lip.T.L") + _bone("DEF-lip.T.R")).distance_to(_bone("DEF-lip.B.L") + _bone("DEF-lip.B.R")) * 500.0 # 0.0.5cj abertura por osso (a malha lia negativo)'
	print("GAPB %.1f" % gapb)
	var throat := _mesh_verts_world("canal.garganta")
	var tw := 0.0
	var tw_n := 0
	if throat.size() > 0:
		var mn := 999.0
		var mx := -999.0
		for v in throat:
			var rel := v - mouth_c
			var ax := rel.dot(fwd)
			if ax < -0.005 or ax > 0.120:
				continue
			tw_n += 1
			var q := rel.dot(lat)
			mn = minf(mn, q)
			mx = maxf(mx, q)
		if mx > mn:
			tw = (mx - mn) * 1000.0
	var face := _mesh_verts_world("skin.face.003")
	var cheek := 0.0
	for v in face:
		var rel := v - head
		if absf(rel.dot(up) - (mouth_c - head).dot(up)) > 0.030:
			continue
		cheek = maxf(cheek, absf(rel.dot(lat)))
	var chin: float = (_bone("DEF-chin") - head).dot(outw) * 1000.0
	var eyes := _mesh_verts_world("rosto.olho.claude.eye") # 0.0.5cj bake do GLB real
	var eye_d := -1.0
	if eyes.size() > 0:
		var c := Vector3.ZERO
		for v in eyes:
			c += v
		c /= float(eyes.size())
		var depth_eye := (c - head).dot(outw)
		var best := 999.0
		for v in face:
			var rel := v - head
			if absf(rel.dot(up) - (c - head).dot(up)) > 0.015 or absf(rel.dot(lat) - (c - head).dot(lat)) > 0.015:
				continue
			best = minf(best, absf(rel.dot(outw) - depth_eye))
		eye_d = best * 1000.0
	var tip := _bone("DEF-tongue.002")
	var piece_c := _piece_verts_world()
	var inside := 0
	for v in piece_c:
		var rel := v - mouth_c
		if rel.dot(fwd) > 0.010 and absf(rel.dot(lat)) > 0.045:
			inside += 1
	var ax0 := 999.0
	var ax1 := -999.0
	for v in throat:
		var q2 := (v - mouth_c).dot(fwd)
		ax0 = minf(ax0, q2)
		ax1 = maxf(ax1, q2)
	print("DBG2 mouth=%s entry=%s fwd=%s up=%s head=%s" % [mouth_c, _stage.get("_canal_state").get("entry", Vector3.ZERO), fwd, up, head])
	print("DBG3 lipv0=%s thv0=%s eyev0=%s" % [lipdata[0][0] if lipdata[0].size() > 0 else Vector3.ZERO, throat[0] if throat.size() > 0 else Vector3.ZERO, eyes[0] if eyes.size() > 0 else Vector3.ZERO])
	print("DBG lipi=%d thn=%d ax=%.3f..%.3f face=%d eyes=%d" % [lipdata[0].size(), throat.size(), ax0, ax1, face.size(), eyes.size()])
	print("M t=%.2f gap=%.1f throat=%.1f n=%d cheek=%.1f chinadv=%.1f eye_d=%.1f tongue_lip=%.1f depth=%.0f piece_out=%d" % [
		t, gap, tw, tw_n, cheek * 1000.0, chin, eye_d, tip.distance_to(lips_b) * 1000.0,
		float(_stage.get("_canal_state").get("depth", 0.0)) * 1000.0, inside])
	await _cam_look("blow_full_%.2f" % t, head + Vector3(-0.34, 0.16, -0.42), head + Vector3(0, -0.01, 0.02), 34.0)
	await _cam_look("blow_face_%.2f" % t, head + Vector3(-0.10, 0.02, -0.20), head + Vector3(0, -0.02, 0.03), 26.0)
	await _cam_look("blow_eye_%.2f" % t, head + Vector3(-0.06, 0.05, -0.12), head + Vector3(-0.01, 0.02, 0.03), 20.0)


func _jiggle() -> void:
	_stage.set("_time", 0.10)
	await _wait(4)
	var first := _bone("DEF-tongue.002")
	var samples: Array[float] = []
	for i in 30:
		await process_frame
		samples.append((_bone("DEF-tongue.002") - first).length() * 1000.0)
	var peak := 0.0
	var settle := 999.0
	for i in samples.size():
		peak = maxf(peak, samples[i])
		if i > 20:
			settle = minf(settle, samples[i])
	print("JIGGLE peak=%.2f settle=%.2f samples=%s" % [peak, settle, str(samples.slice(0, 16))])


func _opening(t: float) -> void:
	await _apply(t)
	var skin := _mesh_verts_world("skin.001")
	var hip := (_bone("DEF-ass.L") + _bone("DEF-ass.R")) * 0.5
	var lat := (_bone("DEF-ass.L") - _bone("DEF-ass.R")).normalized()
	var lefts := PackedVector3Array()
	var rights := PackedVector3Array()
	for entry in _stage.get("_patch_lips"):
		var node := entry[0] as Node3D
		if node == null:
			continue
		if float(entry[2]) < 0.0:
			lefts.append(node.global_position)
		else:
			rights.append(node.global_position)
	var sulco := 0.0
	if lefts.size() > 1 and rights.size() > 1:
		sulco = lefts[1].distance_to(rights[1]) * 1000.0
	var hands := 0.0
	for side in ["L", "R"]:
		var w := _bone("DEF-hand." + side)
		hands = maxf(hands, _nearest(w, skin) * 1000.0)
	var width_at := func(h: float) -> float:
		var mn := 999.0
		var mx := -999.0
		for v in skin:
			if absf(v.y - (hip.y + h)) > 0.025:
				continue
			var q := (v - hip).dot(lat)
			mn = minf(mn, q)
			mx = maxf(mx, q)
		if mx <= mn:
			return 0.0
		return (mx - mn) * 1000.0
	var w_hi: float = width_at.call(0.075)
	var w_mid: float = width_at.call(0.0)
	var w_lo: float = width_at.call(-0.075)
	var amt := float(_stage.get("_opening_amt"))
	print("O t=%.2f amt=%.3f sulco=%.1f mao=%.1f w_hi=%.1f w_mid=%.1f w_lo=%.1f ratio=%.3f" % [
		t, amt, sulco, hands, w_hi, w_mid, w_lo, w_mid / maxf(w_hi, 1.0)])
	var butt := (_bone("DEF-ass.L") + _bone("DEF-ass.R")) * 0.5
	await _cam_look("open_back_%.2f" % t, butt + Vector3(0.16, 0.08, -0.85), butt, 30.0)
	await _cam_look("open_zoom_%.2f" % t, butt + Vector3(0.03, 0.02, -0.42), butt, 26.0)
	await _cam_look("open_side_%.2f" % t, butt + Vector3(0.85, 0.06, -0.35), butt, 30.0)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var pose_id: String = args[0] if args.size() > 0 else "blow_grossa"
	_dir = args[1] if args.size() > 1 else "/tmp/probe"
	DirAccess.make_dir_recursive_absolute(_dir)
	root.size = Vector2i(640, 760)
	var packed := load("res://ui/menu_v2/pose_stage.tscn") as PackedScene
	_stage = packed.instantiate()
	_stage.set_meta("pose_id", pose_id)
	_stage.set_meta("pose_script_path", "res://poses/hibana_%s.gd" % pose_id)
	_stage.set("_motion_on", false)
	root.add_child(_stage)
	await _wait(30)
	for node in _stage.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi.mesh == null:
			continue
		for si in mi.mesh.get_surface_count():
			var mm := mi.mesh.surface_get_material(si)
			if mm != null and String(mm.resource_name).begins_with("clothes"):
				mi.visible = false
	_skel = _stage.get("_skeleton") as Skeleton3D
	if _skel == null:
		print("FAIL sem esqueleto")
		quit(1)
		return
	if pose_id == "blow_grossa":
		for t in [0.05, 0.30, 0.62, 0.95, 1.40, 2.20, 2.73]:
			await _blow(t)
		await _jiggle()
	else:
		for t in [0.10, 1.10, 1.80, 2.30, 2.80, 3.50]:
			await _opening(t)
	print("PROBE_OK ", pose_id)
	quit(0)
