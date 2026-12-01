extends "res://tests/player_input_test.gd"
## Exercita a cadeia inferior deitada na cena principal, por eventos do viewport.

func settle(ticks: int) -> void:
    for tick in ticks:
        await physics_frame

func leg_touch(side: String) -> Vector2:
    for joint: String in ["shin_", "foot_", "thigh_"]:
        var pixel: Vector2 = g.camera.unproject_position(g.core.bodies[joint + side].global_position)
        for shift: Vector2 in [Vector2.ZERO, Vector2(7, 0), Vector2(-7, 0), Vector2(0, 7), Vector2(0, -7)]:
            var point: Vector2 = pixel + shift
            touch(12, point, true)
            if g.drag_id == 12 and g.drag_role.ends_with("_" + side) and g.drag_role.split("_")[0] in ["shin", "foot", "thigh"]:
                return point
            touch(12, point, false)
    return Vector2.INF

func measure(profile: Resource, posture: int, observe_only: bool) -> void:
    g = load("res://gameplay/main.tscn").instantiate()
    g.profile = profile
    g.character_catalog = g.character_catalog.duplicate(true)
    g.character_catalog.characters.assign([profile])
    root.add_child(g)
    current_scene = g
    g.interface.set_minimal(true)
    g.set_interaction(0)
    g.framing.yaw = 0.
    g.framing.pitch = 55.
    g.framing.apply(g.camera)
    g.select_base(posture)
    await settle(360)
    if absf((g.core.bodies.chest.global_position - g.core.bodies.pelvis.global_position).normalized().y) > .5:
        check(false, profile.character_id + " tronco não horizontal")
    g.framing.target = g.core.com
    g.framing.apply(g.camera)
    var pixel := leg_touch("l")
    if not pixel.is_finite():
        check(false, profile.character_id + " sem pega da perna")
        g.free()
        return

    var side: float = signf(g.core.bodies.foot_l.global_position.x - g.core.bodies.foot_r.global_position.x)
    var initial_gap: float = (g.core.bodies.foot_l.global_position.x - g.core.bodies.foot_r.global_position.x) * side
    var start: Vector3 = g.drag_goal
    var destination: Vector2 = g.camera.unproject_position(start + Vector3(side * .38, .05, .13) * g.core.leg)
    for tick in 90:
        motion(12, pixel.lerp(destination, smoothstep(0., 1., tick / 40.)))
        await physics_frame
    var pulled_gap: float = (g.core.bodies.foot_l.global_position.x - g.core.bodies.foot_r.global_position.x) * side
    var opened := pulled_gap - initial_gap
    touch(12, destination, false)
    var step_max := 0.
    var previous: Vector3 = g.core.bodies.foot_l.global_position
    var supported := 0
    for tick in 240:
        await physics_frame
        var actual: Vector3 = g.core.bodies.foot_l.global_position
        step_max = maxf(step_max, previous.distance_to(actual))
        previous = actual
        if tick>=120 and not g.core.active_support.is_empty():
            supported += 1
    var released_gap: float = (g.core.bodies.foot_l.global_position.x - g.core.bodies.foot_r.global_position.x) * side
    var retained := released_gap - initial_gap
    print("POSTURE ", JSON.stringify({"perfil":profile.character_id,"postura":posture,"abertura_mm":opened*1000.,"retida_mm":retained*1000.,"passo_mm":step_max*1000.,"apoio_ticks":supported,"apoios":g.core.active_support,"memoria":g.postural_memory.last_status,"rms":g.core.rms}))
    check(g.drag_id == -2 and previous.is_finite() and step_max < .12, "continuidade e soltura")
    check(opened > g.core.leg * .04, "arraste abriu a perna em " + profile.character_id)
    if not observe_only:
        check(retained > opened * .40 and supported>=100, "acomodação após soltura em " + profile.character_id)
    g.free()

func run() -> void:
    root.size = Vector2i(480, 800)
    var observe_only := "base" in OS.get_cmdline_user_args()
    for profile: Resource in load("res://gameplay/ui/characters.tres").characters:
        for posture in [7, 8]:
            await measure(profile, posture, observe_only)
    print("Horizontal · ", failures)
    quit(int(not failures.is_empty()))
