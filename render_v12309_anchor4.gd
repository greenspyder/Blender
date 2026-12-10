extends SceneTree
## Corpo Redondo (agente medida 4) — rasgo central, 5a tentativa.
## O medida 3 provou que camera ancorada no quadro da pelve NAO enquadra
## a fenda da `cum` em movimento (o climax gira a pelve; duas tentativas
## mostraram a frente dela) e que na `ride` a fenda aponta para baixo.
## Esta tentativa ancora a camera no VERTICE v12309 (fundo da fenda,
## linha media, suspeito numerico: leque ate 53,1 mm na `cum` com morph
## peso 1,0) — posicao skinada ao vivo, por fase do ciclo 0,6 Hz.
## O vertice e localizado nas superficies de body_011 pela posicao local
## do GLB (0.00136, 0.99999, -0.05520) + pesos de osso (DEF-spine 0.296,
## DEF-pelvis.L/R 0.295, DEF-thigh.R 0.115); a identidade encontrada e
## impressa para verificacao (o indice Godot NAO e assumido igual ao GLB:
## surf0 do Godot nao bate com pos[0:3] do GLB).
## Uso (sob Xvfb, no diretorio DynamicInteraction/game/):
##   xvfb-run -a <godot> --script <este arquivo> -- [pose_id ...]
## Saida: measure4-out/renders/<pose>_v12309_f<NN>_{rear,lowrear}_{off,on}.png
const OUT_DIR := "/home/hatch/workspace/rose-1.4.10/phase-2-2/scratch/corpo-redondo-measure4/measure4-out/renders"
const PoseRegistry := preload("res://ui/menu_v2/pose_registry.gd")
const ALL_POSES := ["cum", "ride"]
const V12309_LOCAL := Vector3(0.001362, 0.999992, -0.055199)
const V12309_TOL := 0.010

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

func _pelvis_frame(skel: Skeleton3D) -> Array:
	var li := skel.find_bone("DEF-pelvis.L")
	var ri := skel.find_bone("DEF-pelvis.R")
	var pl := skel.get_bone_global_pose(li).origin
	var pr := skel.get_bone_global_pose(ri).origin
	var mid := (pl + pr) * 0.5
	var pel: Vector3 = skel.global_transform * mid
	var sl := skel.global_transform * skel.get_bone_global_pose(skel.find_bone("DEF-shoulder.L")).origin
	var sr := skel.global_transform * skel.get_bone_global_pose(skel.find_bone("DEF-shoulder.R")).origin
	var sp := skel.global_transform * skel.get_bone_global_pose(skel.find_bone("DEF-spine")).origin
	var sp6 := skel.global_transform * skel.get_bone_global_pose(skel.find_bone("DEF-spine.006")).origin
	var x := (sl - sr).normalized()
	var y := (sp6 - sp)
	y = (y - x * y.dot(x)).normalized()
	var z := x.cross(y).normalized()
	return [pel, z, x, y]

## Localiza v12309 nas superficies de body_011. Devolve [surf, idx, local].
func _find_v12309(mi: MeshInstance3D) -> Array:
	var mesh := mi.mesh as ArrayMesh
	var skin: Skin = mi.skin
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
			if verts[vi].distance_to(V12309_LOCAL) > V12309_TOL:
				continue
			# confere os pesos: DEF-spine ~0.30, pelvis.L/R ~0.29, thigh.R ~0.12
			var wsum := 0.0
			var wdesc := ""
			for k in 4:
				var w: float = weights[vi * 4 + k]
				if w <= 0.0:
					continue
				var j: int = bones[vi * 4 + k]
				wsum += w
				wdesc += "%s:%.2f " % [String(skin.get_bind_name(j)), w]
			print("[V12309] candidato surf=%d idx=%d local=%s wsum=%.3f pesos=[%s]" % [s, vi, str(verts[vi]), wsum, wdesc])
			return [s, vi, verts[vi]]
	print("[V12309] NAO ACHADO em nenhuma superficie de body_011")
	return [-1, -1, Vector3.INF]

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
	print("[V12309] -> %s.png (err=%d)" % [prefix, img.save_png(OUT_DIR + "/" + prefix + ".png")])

func _run_pose(pose_id: String) -> void:
	var script_path := ""
	for pose in PoseRegistry.get_poses():
		if pose["id"] == pose_id:
			script_path = pose["script_path"]
	if script_path == "":
		print("[V12309] FAIL %s: nao encontrada" % pose_id)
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
		print("[V12309] FAIL %s: body_011 nao achado" % pose_id)
		return
	var found := _find_v12309(mi)
	if found[0] < 0:
		return
	var surf: int = found[0]
	var idx: int = found[1]
	# roupa OFF primeiro
	stage._on_clothes_pressed()
	for i in 6:
		await process_frame
	stage.set_process(true)
	for k in 8:
		for i in 12:
			await process_frame
		var anchor := _skinned_pos(skel, mi, surf, idx)
		var pf := _pelvis_frame(skel)
		var fwd: Vector3 = pf[1]
		var up: Vector3 = pf[3]
		print("[V12309] %s f%02d anchor=%s pelve=%s" % [pose_id, k, str(anchor), str(pf[0])])
		cam.fov = 30.0
		await _shot(vp, cam, anchor - fwd * 0.35 + up * 0.04, anchor, "%s_v12309_f%02d_rear_off" % [pose_id, k])
		# por baixo-tras: a fenda aponta para baixo na ride (e na cum o
		# climax baixa a pelve); camera 0,30 m atras e 0,28 m abaixo
		cam.fov = 35.0
		await _shot(vp, cam, anchor - fwd * 0.30 - up * 0.28, anchor, "%s_v12309_f%02d_lowrear_off" % [pose_id, k])
	# roupa ON: 4 fases, close traseiro ancorado
	stage.set_process(false)
	stage._on_clothes_pressed()
	for i in 6:
		await process_frame
	stage.set_process(true)
	for k in 4:
		for i in 25:
			await process_frame
		var anchor2 := _skinned_pos(skel, mi, surf, idx)
		var pf2 := _pelvis_frame(skel)
		var fwd2: Vector3 = pf2[1]
		var up2: Vector3 = pf2[3]
		cam.fov = 30.0
		await _shot(vp, cam, anchor2 - fwd2 * 0.35 + up2 * 0.04, anchor2, "%s_v12309_f%02d_rear_on" % [pose_id, k * 2])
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
	print("[V12309] done")
	quit()
