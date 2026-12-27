extends SceneTree
## Verifica o selo do blow e a abertura controlada no palco real.
## SceneTree encerra sozinho; nao usar --quit-after.
var failures := PackedStringArray()

func check(ok: bool, title: String) -> void:
	if not ok:
		failures.append(title)
	print(("PASS " if ok else "FAIL ") + title)

func _initialize() -> void:
	call_deferred("_run")

func _stage(pose_id: String) -> Node3D:
	var packed := load("res://ui/menu_v2/pose_stage.tscn") as PackedScene
	var st: Node3D = packed.instantiate()
	st.set_meta("pose_id", pose_id)
	st.set_meta("pose_script_path", "res://poses/hibana_%s.gd" % pose_id)
	st.set("_motion_on", false)
	root.add_child(st)
	for _i in 24:
		await process_frame
	# blow_grossa nasce parada/fora (Lucas 2026-12-27); este teste
	# mede o ciclo, entao solta o hold como o botao Animacao faria.
	st.set("_blow_entry_hold", false)
	st.set("_blow_entry_ramp", 1.0)
	return st

func _sulco(st: Node3D) -> float:
	var lefts: Array[Vector3] = []
	var rights: Array[Vector3] = []
	for entry in st.get("_patch_lips"):
		var node := entry[0] as Node3D
		if node == null:
			continue
		if float(entry[2]) < 0.0:
			lefts.append(node.global_position)
		else:
			rights.append(node.global_position)
	if lefts.size() > 1 and rights.size() > 1:
		return lefts[1].distance_to(rights[1]) * 1000.0
	return 0.0

func _run() -> void:
	var bs := await _stage("blow_grossa")
	# Nasce parada/fora (Lucas 2026-12-27): dirige ao engajamento
	# antes de medir o morph do selo.
	bs.set("_time", 1.17)
	for _i in 6:
		bs.call("_drive_motion")
		bs.call("_update_canal", 0.016)
	# 0.0.5fg boca fonte fenda->bolsa: selo e a propria boca
	# (morph boca_abre dirigido por contato + bolsa na malha);
	# anel/pads/cavidade runtime aposentados (fio rosa/disco).
	var boca_morph := -1.0
	var haste_morph := -1.0
	var boca_bolsa := false
	for node in bs.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi.mesh is ArrayMesh:
			for b in mi.mesh.get_blend_shape_count():
				var bn := String(mi.mesh.get_blend_shape_name(b))
				if bn == "boca_abre":
					boca_morph = maxf(boca_morph, mi.get_blend_shape_value(b))
				elif bn == "boca_haste":
					haste_morph = maxf(haste_morph, mi.get_blend_shape_value(b))
			for sf in mi.mesh.get_surface_count():
				var m := mi.mesh.surface_get_material(sf)
				if m != null and String(m.resource_name) == "rosto.boca.bolsa":
					boca_bolsa = true
	# Selo no raio da haste e boca_haste; boca_abre fica pra fala
	# e nao soma com o contato (os dois juntos rasgam).
	var seal := haste_morph if haste_morph >= 0.0 else boca_morph
	check(seal > 0.3, "selo labial na fonte: morph aberto por contato")
	check(boca_bolsa, "bolsa oral na fonte: boca le aberta na retirada")
	for t in [0.05, 0.30, 0.62, 0.95, 1.40, 2.20, 2.73]:
		bs.set("_time", t)
		for _i in 4:
			await process_frame
		var state := bs.get("_canal_state") as Dictionary
		var d := float(state.get("depth", 0.0))
		var lateral := float(state.get("lateral", 0.0))
		print("BLOW_FINAL t=%.2f depth=%.1f lateral=%.1f" % [t, d * 1000.0, lateral * 1000.0])
		check(d >= 0.0 and d <= 0.160 and lateral < 0.04, "contato blow dentro do limite t=%.2f" % t)
	bs.queue_free()
	await process_frame
	var os := await _stage("opening")
	os.set("_time", 0.10)
	for _i in 6:
		await process_frame
	var closed := _sulco(os)
	os.set("_time", 2.30)
	for _i in 30:
		await process_frame
	var opened := _sulco(os)
	print("OPENING_FINAL closed=%.1f opened=%.1f" % [closed, opened])
	check(closed < 8.0, "sulco fechado sem badge")
	check(opened > 10.0 and opened < 55.0, "sulco abre controlado")
	check((os.get("_opening_meshes") as Array).size() > 0, "morph opening presente")
	os.queue_free()
	await process_frame
	print("FAILURES %d %s" % [failures.size(), failures])
	quit(0 if failures.is_empty() else 1)
