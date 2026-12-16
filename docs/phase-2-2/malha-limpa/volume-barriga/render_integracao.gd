extends SceneTree
## Harness malha limpa Hibana (2026-12-15) — adaptado do render.gd do
## nadegas6-integracao. Palco real pose_stage.tscn, motion OFF (postura
## base congelada), sem roupa de verdade, masculino/peca/UI fora.
## Uso: -- <outdir> <poses_csv> <jogo|forma>
##   jogo  = luz/cabelo do jogo
##   forma = sem cabelo + luz lateral de volume (mesmas cameras)
## Vistas: posterior/perfil/tresquartos/frontal/zpost (640x800).
##
## Corretivos posados DESLIGADOS fora daqui, no patch scratch
## desligar_corretivos.patch aplicado so na wt/ (pose_stage.gd):
## _apply_amazon_buttock_fix, _apply_buttock_clothes_fix,
## _apply_hair_front_fix, ButtockRoundness, ButtockFlexion.
## _apply_chest_fix ja estava comentado em ce3b786.
## Cinto extra aqui: ButtockFlexion.enabled=false antes do palco.
## Cola ORG=DEF do rosto MANTIDA: chamada explicita apos o _ready
## (com motion OFF o _drive_motion nao roda; na base as cadeias
## coincidem, a chamada preserva o invariante nas outras poses).

func _initialize() -> void:
	_run()

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var outdir := args[0]
	var poses := args[1].split(",")
	var variant := args[2] if args.size() > 2 else "jogo"
	DirAccess.make_dir_recursive_absolute(outdir)
	root.size = Vector2i(640, 800)
	var bf = load("res://ui/menu_v2/buttock_flexion.gd")
	bf.enabled = false
	print("LIMPA buttock_flexion.enabled=false (cinto; patch ja remove a chamada)")
	for pose_id in poses:
		var packed := load("res://ui/menu_v2/pose_stage.tscn") as PackedScene
		var stage: Node3D = packed.instantiate()
		stage.set_meta("pose_id", pose_id)
		stage.set_meta("pose_script_path", "res://poses/hibana_%s.gd" % pose_id)
		stage.set("_motion_on", false)
		root.add_child(stage)
		await process_frame
		await process_frame
		stage.set("_motion_on", false)
		stage.set_process(false)
		if stage.has_method("_glue_org_face_chain"):
			stage.call("_glue_org_face_chain")
			print("LIMPA cola ORG=DEF aplicada ", pose_id)
		else:
			print("LIMPA AVISO sem _glue_org_face_chain ", pose_id)
		_hide(stage, variant)
		var aff = stage.get("_affordances")
		if aff != null and aff.has_method("set_layer_visible"):
			aff.set_layer_visible(false)
		var env_node := stage.get_node("WorldEnvironment") as WorldEnvironment
		if env_node and env_node.environment:
			env_node.environment.background_color = Color(0.54, 0.56, 0.58)
			if variant == "forma":
				env_node.environment.ambient_light_energy = 0.35
		if variant == "forma":
			for node in stage.find_children("*", "DirectionalLight3D", true, false):
				(node as DirectionalLight3D).light_energy = 0.25
			var side := DirectionalLight3D.new()
			side.light_energy = 1.6
			side.rotation_degrees = Vector3(-35.0, -55.0, 0.0)
			stage.add_child(side)
			var fill := DirectionalLight3D.new()
			fill.light_energy = 0.5
			fill.rotation_degrees = Vector3(-20.0, 130.0, 0.0)
			stage.add_child(fill)
		var cam := stage.get_node("Camera3D") as Camera3D
		var views := {
			"posterior": Vector3(0.0, 0.85, -2.9),
			"perfil": Vector3(2.9, 0.85, 0.0),
			"tresquartos": Vector3(-2.05, 1.05, -2.05),
			"frontal": Vector3(0.0, 0.85, 2.9),
			"zpost": Vector3(0.0, 0.92, -1.55),
			"zfrontal": Vector3(0.0, 1.02, 1.45),
			"zperfil": Vector3(1.45, 1.02, 0.0),
			"zbacia": Vector3(0.0, 0.55, -1.35),
		}
		for view_name in views.keys():
			cam.global_position = views[view_name]
			cam.look_at(Vector3(0.0, 0.82 if view_name in ["zfrontal","zperfil","zbacia"] else (0.78 if view_name.begins_with("z") else 0.68), 0.0), Vector3.UP)
			await process_frame
			await RenderingServer.frame_post_draw
			var img := root.get_texture().get_image()
			img.save_png("%s/%s_%s.png" % [outdir, pose_id, view_name])
			print("RENDER ", pose_id, " ", view_name, " ", variant)
		root.remove_child(stage)
		stage.queue_free()
		await process_frame
		await process_frame
	quit(0)

func _hide(stage: Node, variant: String) -> void:
	# Sem roupa de verdade: casaco body_010 tambem fora (regra Lucas).
	var clothes := ["body_006", "body_009", "body_010", "dress_001", "panties_001", "body_005", "body_007", "body_008", "head_009", "hair_001", "penis_001"]
	if variant == "vestida":
		clothes = ["penis_001"]
	for node in stage.find_children("*", "", true, false):
		var nm := String(node.name)
		if nm == "CanvasLayer" or nm == "ModelMale":
			node.set("visible", false)
		if node is MeshInstance3D:
			var mi := node as MeshInstance3D
			for c in clothes:
				if nm.contains(c):
					mi.visible = false
			if variant != "vestida" and (nm.contains("dress_") or nm.contains("panties_")):
				mi.visible = false
			if variant == "forma" and nm.to_lower().contains("hair"):
				mi.visible = false
		if nm.contains("Penis") or nm.contains("penis") or nm.contains("Affordance") or nm.contains("Fluid") or nm.contains("affordance") or nm.contains("PelvisPlane"):
			node.set("visible", false)
