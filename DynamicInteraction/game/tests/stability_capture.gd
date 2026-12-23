extends SceneTree
## Capturas da cena principal. Não valida Android.

const Game = preload("res://gameplay/main.tscn")

func _initialize() -> void:
	call_deferred("run")

func occupy(ticks: int) -> void:
	for _i in ticks:
		await physics_frame

func shot(folder: String, name: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	var image: Image = root.get_texture().get_image()
	image.save_png(folder.path_join(name + ".png"))

func mouth(g) -> float:
	var face := g.find_child("Rosto", true, false) as MeshInstance3D
	if face == null:
		return -1.
	var index := face.find_blend_shape_by_name("Mouth_Open01")
	if index < 0:
		return -1.
	return face.get_blend_shape_value(index)

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty():
		push_error("stability_capture: informe a pasta de saída após -- (diagnóstico, não é teste)")
		quit(2)
		return
	var folder := args[0]
	DirAccess.make_dir_recursive_absolute(folder)
	root.size = Vector2i(640, 760)
	var g = Game.instantiate()
	var test_path := "user://capture-%d" % OS.get_process_id()
	g.pose_library = preload("res://rig/active/pose_library.gd").new(test_path + "-poses.cfg")
	g.customizations.path = test_path + "-muscles.cfg"
	root.add_child(g)
	current_scene = g
	await occupy(220)
	if str(g.profile.character_id) != "buburosto":
		g.select_character("buburosto")
		await occupy(40)
		g = current_scene
		await occupy(200)
	g.interface.set_minimal(true)
	g.select_position("free")
	await occupy(30)
	g.framing.reset()
	g.player.position = g.framing.eye
	g.update_camera()
	await occupy(20)
	var pelvis: Vector3 = g.core.bodies.pelvis.global_position
	print("neutro boca ", snapped(mouth(g), 0.001), " pelve ", pelvis, " ", g.profile.character_id)
	await shot(folder, "neutro")
	var head: Vector3 = g.core.bodies.head.global_position
	g.framing.eye = head + Vector3(0.35, 0.08, 1.15)
	g.framing.yaw = rad_to_deg(atan2(-0.35, -1.15))
	g.framing.pitch = 2.
	g.framing.zoom = 2.4
	g.player.position = g.framing.eye
	g.update_camera()
	await occupy(12)
	print("rosto boca ", snapped(mouth(g), 0.001))
	await shot(folder, "rosto")
	for pose in ["chair", "low_front", "chest_close", "stand_lean"]:
		g.select_position(pose)
		await occupy(120)
		print(pose, " boca ", snapped(mouth(g), 0.001))
		await shot(folder, pose)
	var seated: Vector3 = g.core.bodies.pelvis.global_position
	g.toggle_observation()
	g.stick_wish = Vector2(1, 0.4)
	g.framing.yaw += 30.
	await occupy(12)
	g.stick_wish = Vector2.ZERO
	var drifted: float = g.core.bodies.pelvis.global_position.distance_to(seated)
	print("olhar_solto deriva ", snapped(drifted, 0.001), " boca ", snapped(mouth(g), 0.001))
	await shot(folder, "olhar_solto")
	for _cycle in 8:
		if g.observation.detached:
			g.toggle_observation()
		await occupy(20)
		if not g.observation.detached:
			g.toggle_observation()
		g.stick_wish = Vector2(0.6, 0.3)
		g.framing.yaw += 18.
		await occupy(6)
		g.stick_wish = Vector2.ZERO
	if g.observation.detached:
		g.toggle_observation()
	await occupy(40)
	print("depois pelve ", snapped(g.core.bodies.pelvis.global_position.distance_to(seated), 0.001), " solto ", g.observation.detached, " boca ", snapped(mouth(g), 0.001))
	await shot(folder, "depois_ciclos")
	_sheet(folder)
	quit(0)

func _sheet(folder: String) -> void:
	var names: PackedStringArray = ["neutro", "rosto", "chair", "low_front", "chest_close", "stand_lean", "olhar_solto", "depois_ciclos"]
	var sheet := Image.create(640 * 4, 760 * 2, false, Image.FORMAT_RGB8)
	sheet.fill(Color(0.12, 0.12, 0.13))
	for i in names.size():
		var image := Image.load_from_file(folder.path_join(names[i] + ".png"))
		if image == null:
			continue
		image.convert(Image.FORMAT_RGB8)
		if image.get_width() != 640:
			image.resize(640, 760, Image.INTERPOLATE_LANCZOS)
		sheet.blit_rect(image, Rect2i(0, 0, 640, 760), Vector2i((i % 4) * 640, int(i / 4) * 760))
	sheet.save_jpg(folder.path_join("sheet_estabilidade.jpg"), 0.84)

