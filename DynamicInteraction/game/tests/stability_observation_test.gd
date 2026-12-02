extends SceneTree
## Soltar olhar vinte vezes não leva o corpo atrás do jogador.
## Não valida Android.

const Game = preload("res://gameplay/main.tscn")
var failures := PackedStringArray()

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, title: String) -> void:
	if not ok:
		failures.append(title)

func occupy(ticks: int) -> void:
	for _i in ticks:
		await physics_frame

func mouth_open(g) -> float:
	var face := g.find_child("Rosto", true, false) as MeshInstance3D
	if face == null:
		return -1.
	var index := face.find_blend_shape_by_name("Mouth_Open01")
	if index < 0:
		return -1.
	return face.get_blend_shape_value(index)

func run() -> void:
	var g = Game.instantiate()
	var test_path := "user://stability-%d" % OS.get_process_id()
	g.pose_library = preload("res://rig/active/pose_library.gd").new(test_path + "-poses.cfg")
	g.customizations.path = test_path + "-muscles.cfg"
	root.add_child(g)
	await occupy(220)
	check(g.ready_to_pose, "jogo inicia")
	var pelvis0: Vector3 = g.core.bodies.pelvis.global_position
	var stand0: float = g.player.stand_height
	var home: Vector3 = g.framing.eye
	for cycle in 20:
		g.toggle_observation()
		check(g.observation.detached and g.framing.view_free, "ciclo %d solta o olhar" % cycle)
		g.framing.eye += Vector3(0.35, 0.25, -0.2)
		g.framing.yaw += 22.
		g.player.position = g.framing.eye
		g.player.height = g.framing.eye.y
		await occupy(4)
		var pelvis: Vector3 = g.core.bodies.pelvis.global_position
		check(pelvis.distance_to(pelvis0) < 0.12, "ciclo %d o corpo não segue o passeio (%.3f)" % [cycle, pelvis.distance_to(pelvis0)])
		check(is_equal_approx(g.player.stand_height, stand0), "ciclo %d não sobe a altura em pé" % cycle)
		g.toggle_observation()
		await occupy(40)
		check(not g.observation.detached and not g.framing.view_free, "ciclo %d volta ao quadro" % cycle)
		check(g.framing.eye.distance_to(home) < 0.08, "ciclo %d devolve a lente (%.3f)" % [cycle, g.framing.eye.distance_to(home)])
	check(mouth_open(g) < 0.2, "a boca de repouso não fica aberta (%.3f)" % mouth_open(g))
	check(g.core.bodies.pelvis.global_position.distance_to(pelvis0) < 0.12, "depois de vinte ciclos o corpo continua no lugar")
	g.select_position("chair")
	await occupy(150)
	check(g.positions.id == "chair" and g.framing.station, "a cadeira abre a estação")
	var seated: Vector3 = g.core.bodies.pelvis.global_position
	var station: Vector3 = g.framing.station_eye
	var tip_gap: float = g.adult.tip.global_position.distance_to(g.adult.anchor("vaginal"))
	check(tip_gap < 0.16, "a peça começa na pelve (%.3f)" % tip_gap)
	g.toggle_observation()
	for cycle in 20:
		g.framing.eye += Vector3(0.2, 0.08, 0.12)
		g.framing.yaw -= 18.
		g.player.position = g.framing.eye
		g.player.height = g.framing.eye.y
		await occupy(3)
		var walked: float = g.camera.global_position.distance_to(station)
		var body: float = g.core.bodies.pelvis.global_position.distance_to(seated)
		var gap: float = g.adult.tip.global_position.distance_to(g.adult.anchor("vaginal"))
		check(walked > 0.12, "cadeira %d a lente andou" % cycle)
		check(body < 0.18, "cadeira %d o corpo não acompanha (%.3f)" % [cycle, body])
		check(gap < 0.2, "cadeira %d a peça fica na zona (%.3f)" % [cycle, gap])
		check(g.framing.station_eye.distance_to(station) < 0.02, "cadeira %d a estação não anda" % cycle)
	g.toggle_observation()
	await occupy(8)
	check(not g.observation.detached and g.positions.id == "chair", "voltar não troca a cadeira")
	check(not g.framing.view_free, "voltar prende o olhar na estação")
	check(mouth_open(g) < 0.25, "a apresentação não abre a boca (%.3f)" % mouth_open(g))
	print("Estabilidade · ", failures.size())
	for item in failures:
		print(" - ", item)
	quit(0 if failures.is_empty() else 1)
