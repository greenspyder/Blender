extends "res://tests/horizontal_leg_release_test.gd"

func exercise_release(profile: Resource, posture: int, observe_only: bool) -> void:
    g = load("res://gameplay/main.tscn").instantiate()
    g.profile = profile
    g.character_catalog = g.character_catalog.duplicate(true)
    g.character_catalog.characters.assign([profile])
    root.add_child(g)
    current_scene = g
    g.interface.set_minimal(true)
    g.cloth.set_accessory_enabled(false)
    g.framing.yaw = 66.
    g.framing.pitch = 16.
    g.set_interaction(0)
    g.select_base(posture)
    await settle(360)
    g.framing.target = g.core.com
    g.framing.apply(g.camera)
    var pixel := leg_touch("l")
    if not pixel.is_finite():
        check(false, profile.character_id + " pega da perna")
        g.free()
        return
    var capture := OS.get_environment("ROSE_RELEASE_CAPTURE")
    if not capture.is_empty():
        var floor_material := StandardMaterial3D.new()
        floor_material.albedo_color = Color("#656071")
        g.get_node("Ground").material_override = floor_material
    var foot: RigidBody3D = g.core.bodies.foot_l
    var rest_height := foot.global_position.y
    var goal: Vector3 = g.drag_goal + Vector3.UP * g.core.leg * .48
    var raised: Vector2 = g.camera.unproject_position(goal)
    for tick in 85:
        motion(12, pixel.lerp(raised, smoothstep(0., 1., tick / 42.)))
        await physics_frame
    var lift := foot.global_position.y - rest_height
    var previous := foot.global_position
    var max_step := 0.
    if not capture.is_empty():
        await save_frame(capture, profile.character_id, posture, "held")
    touch(12, raised, false)
    for tick in 210:
        await physics_frame
        max_step = maxf(max_step, previous.distance_to(foot.global_position))
        previous = foot.global_position
    if not capture.is_empty():
        await save_frame(capture, profile.character_id, posture, "released")
    var residual := foot.global_position.y - rest_height
    var collider: CollisionShape3D = foot.get_child(0)
    var floor_y: float = g.get_node("Ground").global_position.y
    var foot_gap: float = g.core.support_coordinate(collider.shape, collider.global_transform, Vector3.UP) - floor_y
    print("LEG_RELEASE ", JSON.stringify({"profile": profile.character_id, "pose": posture, "lift_mm": lift * 1000., "residual_mm": residual * 1000., "floor_gap_mm": foot_gap * 1000., "max_step_mm": max_step * 1000., "supports": g.core.active_support, "memory": g.postural_memory.last_status}))
    check(lift > g.core.leg * .12 and max_step < g.core.leg * .10, profile.character_id + " levantamento e continuidade")
    if not observe_only:
        check(residual < maxf(.06 * g.core.leg, .30 * lift), profile.character_id + " pé se acomoda após soltar")
        check(foot_gap < .065 * g.core.leg and foot_gap > -.015, profile.character_id + " calcanhar perto do piso")
    g.free()

func save_frame(directory: String, model: String, posture: int, phase: String) -> void:
    await RenderingServer.frame_post_draw
    var filename := "%s-%d-%s.png" % [model, posture, phase]
    check(root.get_texture().get_image().save_png(directory.path_join(filename)) == OK, filename)

func run() -> void:
    root.size = Vector2i(480, 800)
    for profile: Resource in load("res://gameplay/ui/characters.tres").characters:
        for posture in [7, 8]:
            await exercise_release(profile, posture, "base" in OS.get_cmdline_user_args())
    print("Pernas suspensas · ", failures)
    quit(int(not failures.is_empty()))
