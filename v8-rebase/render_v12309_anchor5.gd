extends SceneTree
## Corpo Redondo (agente medida 5) — rasgo central, 6a tentativa.
## Direcao mesh-normal (medida 5, calculada do npz 951a489 + tris do piso):
##   cum : n=(0.720, -0.678, 0.151), ancora v359=(0.2995, 0.2258, 0.0607)
##   ride: n=(0.378, -0.923, -0.067), ancora v359=(0.0034, 0.4080, -0.0128)
## (medida 5, 2a tentativa: a 1a usava set_process(true) e a ancora ficou
## congelada em t0 — o ciclo so avanca com _time + _drive_motion explicitos,
## como no diag do V-VAL-24; a normal por pose continua fixa em t0.)
## FALHA na cum (medida 3/4) — nao usar. Ray-cast previo (Python):
## cum 1 tri atravessado no segmento (quase livre); ride 5 tris
## (parcialmente ocluso pela coxa) — verificar visualmente cada render.
## Ancora no v359 (o vertice rastreado correto, medida 4 §6.3), posicao
## local no GLB bind v3: (-0.002, 1.0695, -0.0441). Pesos esperados:
## pelvis.L 0.30 / spine 0.28 / pelvis.R 0.26 / thigh.L 0.16.
## Uso (sob Xvfb, no diretorio DynamicInteraction/game/):
##   xvfb-run -a <godot> --script <este arquivo> -- [pose_id ...]
## Saida: measure5-out/renders/<pose>_v359_f<NN>_{rear,lowrear}_off.png
const OUT_DIR := "/home/hatch/workspace/rose-1.4.10/phase-2-2/scratch/corpo-redondo-measure5-v8/measure5-out/renders"
const PoseRegistry := preload("res://ui/menu_v2/pose_registry.gd")
const ALL_POSES := ["cum", "ride"]
const V359_LOCAL := Vector3(-0.002, 1.0695, -0.0441)
const V359_TOL := 0.010
const NORMALS := {"cum": Vector3(0.720, -0.678, 0.151), "ride": Vector3(0.378, -0.923, -0.067)}

func _init() -> void:
	_run.call_deferred()

func _find_mi(n: Node, wanted: String) -> MeshInstance3D:
	var stack: Array[Node] = [n]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is MeshInstance3D and (cur as MeshInstance3D).name == wanted:
			return cur
		for c in cur.get_children():
			stack.append(c)
	return null

## Localiza v359 nas superficies de body_011. Devolve [surf, idx, local].
## Coleta TODOS os candidatos dentro da tolerancia e devolve o mais proximo
## de V359_LOCAL (o morfo ButtockRoundness desloca os verts locais por pose,
## e ha duplicatas de costura — o primeiro da ordem nao e deterministico).
func _find_v359(mi: MeshInstance3D) -> Array:
	var mesh := mi.mesh as ArrayMesh
	var skin: Skin = mi.skin
	var best := [-1, -1, Vector3.INF]
	var best_d := 1e9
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
			var d := verts[vi].distance_to(V359_LOCAL)
			if d > V359_TOL or d >= best_d:
				continue
			var wsum := 0.0
			var wdesc := ""
			for k in 4:
				var w: float = weights[vi * 4 + k]
				if w <= 0.0:
					continue
				var j: int = bones[vi * 4 + k]
				wsum += w
				wdesc += "%s:%.2f " % [String(skin.get_bind_name(j)), w]
			print("[V359] candidato surf=%d idx=%d local=%s d=%.4f wsum=%.3f pesos=[%s]" % [s, vi, str(verts[vi]), d, wsum, wdesc])
			best = [s, vi, verts[vi]]
			best_d = d
	if best[0] < 0:
		print("[V359] NAO ACHADO em nenhuma superficie de body_011")
	return best

## Posicao skinada ao vivo do vertice (LBS com as globais atuais).
func _skinned_pos(skel: Skeleton3D, mi: MeshInstance3D, surf: int, idx: int) -> Vector3:
	var mesh := mi.mesh as ArrayMesh
	var skin: Skin = mi.skin
	var arrays: Array = mesh.surface_get_arrays(surf)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
	var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
	var p := Vector3.ZERO
	for k in 4:
		var w: float = weights[idx * 4 + k]
		if w <= 0.0:
			continue
		var j: int = bones[idx * 4 + k]
		var bm: Transform3D = skel.get_bone_global_pose(j) * skin.get_bind_pose(j)
		p += bm * verts[idx] * w
	return skel.global_transform * p

func _shot(vp: SubViewport, cam: Camera3D, pos: Vector3, look: Vector3, prefix: String) -> void:
	cam.position = pos
	cam.look_at(look, Vector3.UP)
	for i in 8:
		await process_frame
	var img: Image = vp.get_texture().get_image()
	print("[V359] -> %s.png (err=%d)" % [prefix, img.save_png(OUT_DIR + "/" + prefix + ".png")])

func _run_pose(pose_id: String) -> void:
	var script_path := ""
	for pose in PoseRegistry.get_poses():
		if pose["id"] == pose_id:
			script_path = pose["script_path"]
	if script_path == "":
		print("[V359] FAIL %s: nao encontrada" % pose_id)
		return
	var packed: PackedScene = load("res://ui/menu_v2/pose_stage.tscn")
	var stage: Node = packed.instantiate()
	stage.set_meta("pose_id", pose_id)
	stage.set_meta("pose_script_path", script_path)
	var vp := SubViewport.new()
	vp.size = Vector2i(960, 720)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp.transparent_bg = false
	root.add_child(vp)
	vp.add_child(stage)
	for i in 3:
		await process_frame
	var skel: Skeleton3D = stage.get("_skeleton")
	var cam: Camera3D = stage.get_node("Camera3D")
	var aff = stage.get("_affordances")
	if aff != null:
		aff.visible = false
	var mi := _find_mi(stage, "body_011")
	if mi == null:
		print("[V359] FAIL %s: body_011 nao achado" % pose_id)
		return
	var found := _find_v359(mi)
	if found[0] < 0:
		return
	var surf: int = found[0]
	var idx: int = found[1]
	# A normal foi calculada no espaco do esqueleto (npz). O palco ROTACIONA
	# o esqueleto (skel.global_transform tem rotacao — a ancora de palco da
	# ride fica a 433 mm em x da de esqueleto), entao a normal precisa da
	# mesma base; usar a normal de esqueleto crua poe a camera DENTRO do
	# corpo (closes em branco na 2a tentativa — camera contra a pele).
	var n: Vector3 = (skel.global_transform.basis * (NORMALS[pose_id] as Vector3)).normalized()
	print("[V359] %s normal palco=%s (esqueleto %s)" % [pose_id, str(n), str(NORMALS[pose_id])])
	# roupa OFF
	stage._on_clothes_pressed()
	for i in 6:
		await process_frame
	# A animacao NAO avanca com set_process(true) neste contexto (ancora
	# ficou bit-identica em f00/f02/f04 na 1a tentativa). Dirigir o ciclo
	# explicitamente como o diag do V-VAL-24: _time + _drive_motion.
	stage.set_process(false)
	var period := 1.0 / 0.6
	for k in 4:
		var ph: float = float(k * 2) / 8.0
		stage.set("_time", ph * period)
		stage.call("_drive_motion")
		for i in 6:
			await process_frame
		var anchor := _skinned_pos(skel, mi, surf, idx)
		print("[V359] %s f%02d anchor=%s normal=%s" % [pose_id, k * 2, str(anchor), str(n)])
		cam.fov = 30.0
		await _shot(vp, cam, anchor + n * 0.35, anchor, "%s_v359_f%02d_rear_off" % [pose_id, k * 2])
		if k == 0:
			cam.fov = 35.0
			await _shot(vp, cam, anchor + n * 0.30 + Vector3(0, -0.28, 0), anchor, "%s_v359_f%02d_lowrear_off" % [pose_id, k * 2])
	vp.queue_free()
	for i in 2:
		await process_frame

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(OUT_DIR)
	var wanted: Array = OS.get_cmdline_user_args()
	if wanted.is_empty():
		wanted = ALL_POSES
	for pose_id in wanted:
		await _run_pose(pose_id)
	print("[V359] done")
	quit()
