extends SceneTree
## 0.0.5ci: boca/garganta/olho/lingua do blow e sulco/maos/perfil da
## opening por fisica de contato. Roda no Godot real (cena do palco).
## Um processo por vez; sem --quit-after (SceneTree encerra sozinho).
const CP := preload("res://ui/menu_v2/contact_physics.gd")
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
	return st


func _run() -> void:
	# Canal novo da lingua: subamortecido (overshoot) e assenta.
	var cp = CP.new()
	var t := {"tongue_jiggle": 1.0}
	cp.step(1.0 / 60.0, {"tongue_jiggle": 0.0})
	var peak := 0.0
	var dip := 9.0
	for i in 160:
		cp.step(1.0 / 60.0, t)
		peak = maxf(peak, cp.value("tongue_jiggle"))
		if peak > 0.998:
			dip = minf(dip, cp.value("tongue_jiggle"))
	check(peak > 0.99, "lingua chega ao alvo (%.2f)" % peak)
	check(dip < 0.90, "lingua oscila com massa (mergulho %.2f)" % dip)
	cp.step(1.0 / 60.0, {"tongue_jiggle": 0.0})
	for i in 90:
		cp.step(1.0 / 60.0, {"tongue_jiggle": 0.0})
	check(absf(cp.value("tongue_jiggle")) < 0.08, "jiggle da lingua assenta")
	# Blow: olho assentado/castanho, massa labial ancorada, peca sem sair.
	var bs := await _stage("blow_grossa")
	var bpose = bs.get("_pose")
	var gap_peak := 0.0
	for i in range(40):
		gap_peak = maxf(gap_peak, bpose.lip_gap_mm(630.0 + float(i) * 0.5))
	check(gap_peak > 90.0 and gap_peak <= 97.0, "boca alvo %.0f mm" % gap_peak)
	await process_frame
	check((bs.get("_blow_lip_mass") as Array).size() == 2, "massa labial nao vazia")
	check((bs.get("_blow_iris") as Array).size() == 2, "iris assentada")
	check(bool(bs.get("_blow_eyes_seated")), "olho tratado (assentado)")
	for t2 in [0.05, 0.62, 1.40]:
		bs.set("_time", t2)
		for _i in 4:
			await process_frame
		var d: float = float((bs.get("_canal_state") as Dictionary).get("depth", 0.0))
		check(d >= 0.0 and d <= 0.160, "profundidade dentro do limite (%.0f mm)" % (d * 1000.0))
	check((bs.get("_blow_lip_mass") as Array).size() == 2, "massa labial sobrevive aos quadros")
	bs.queue_free()
	# Opening: sulco progressivo, assimetrico, maos na banda, sem badge.
	var os := await _stage("opening")
	var oamt = os.get("_pose")
	var vals: Array[float] = []
	for i in range(0, 28):
		vals.append(float(oamt.opening_amount(float(i) * 0.15)))
	var vmax := 0.0
	for v in vals:
		vmax = maxf(vmax, v)
	check(vmax > 0.95 and vmax <= 1.0, "opening atinge aberto (%.2f)" % vmax)
	var rising := 0
	var falling := 0
	for i in range(1, vals.size()):
		if vals[i] > vals[i - 1] + 0.001:
			rising += 1
		elif vals[i] < vals[i - 1] - 0.001:
			falling += 1
	check(rising >= 3 and falling >= 3, "abre e fecha progressivo (%d/%d)" % [rising, falling])
	os.set("_time", 0.20)
	for _i in 6:
		await process_frame
	var closed: float = os.call("_opening_sulco_mm")
	os.set("_time", 2.30)
	for _i in 8:
		await process_frame
	var opened: float = os.call("_opening_sulco_mm")
	check(closed < 8.0, "sulco fechado sem badge (%.1f mm)" % closed)
	check(opened > 10.0 and opened < 40.0, "sulco abre controlado (%.1f mm)" % opened)
	var hands: float = os.call("_opening_hand_gap_mm")
	check(hands < 60.0, "maos perto da banda (%.1f mm)" % hands)
	var ratio: float = os.call("_opening_profile_ratio")
	check(ratio < 1.32, "perfil redondo preservado (%.2f)" % ratio)
	check((os.get("_opening_meshes") as Array).size() > 0, "morph opening presente")
	os.queue_free()
	await process_frame
	print("FAILURES %d %s" % [failures.size(), failures])
	quit(0 if failures.is_empty() else 1)
