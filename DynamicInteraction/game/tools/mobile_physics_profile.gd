extends "res://tests/wardrobe_recovery_touch_test.gd"
## Deterministic input. Timings measure host work per physics tick, not Android FPS.

func percentile(values: PackedFloat32Array, fraction: float) -> float:
    if values.is_empty():return 0.
    values.sort()
    return values[mini(values.size() - 1, ceili(fraction * values.size()) - 1)]

func mean(values: PackedFloat32Array) -> float:
    var total := 0.
    for v in values:total += v
    return total / maxi(1,values.size())

func run() -> void:
    var args := OS.get_cmdline_user_args()
    var model := args[0] if not args.is_empty() else "rose"
    var profile: Resource = load("res://rig/" + ("rose_131" if model == "rose" else "buburosto") + ".tres")
    root.size = Vector2i(480, 800)
    game = load("res://gameplay/main.tscn").instantiate()
    game.profile = profile
    game.character_catalog = game.character_catalog.duplicate(true)
    game.character_catalog.characters.assign([profile])
    root.add_child(game)
    current_scene = game
    game.set_interaction(1)
    game.cloth.set_quality(0)
    game.framing.yaw = 0.
    game.framing.apply(game.camera)
    var tick_us := PackedFloat32Array()
    var cloth_us := PackedFloat32Array()
    var body_us := PackedFloat32Array()
    var envelope_us := PackedFloat32Array()
    var worn_us := PackedFloat32Array()
    var solve_us := PackedFloat32Array()
    var detach := PackedFloat32Array()
    var prepare := PackedFloat32Array()
    var worn_nodes := 0
    var live_constraints := 0
    var maximum_step := 0.
    var particles := 0
    var distances := 0
    var volumes := 0
    var memory_before := 0
    for cycle in 6:
        game.select_base(0 if cycle % 2 == 0 else 2)
        var id := "blusa" if cycle % 2 == 0 else ("short" if model == "rose" else "calca")
        game.cloth.select_catalog_outfit(game.cloth.outfit_id)
        for tick in 160:await physics_frame
        if cycle == 0:memory_before = int(Performance.get_monitor(Performance.MEMORY_STATIC))
        var point := locate(game, id)
        if not point.is_finite():
            issues.append("sem pega em " + id)
            continue
        var motion := InputEventScreenDrag.new()
        motion.index = 3
        motion.position = point + Vector2(130, 20)
        var started := Time.get_ticks_usec()
        root.push_input(motion, true)
        detach.append((Time.get_ticks_usec() - started) * .001)
        var item = game.cloth.dropped.get(id)
        if item == null:
            issues.append("sem peça solta " + id)
            touch(motion.position,false,true)
            continue
        prepare.append(item.build_us * .001)
        var fit = game.cloth.worn.solver
        if "particle_ids" in fit:
            worn_nodes = maxi(worn_nodes,fit.particle_ids.size())
            live_constraints = maxi(live_constraints,fit.edge_ids.size())
        else:
            worn_nodes = maxi(worn_nodes,fit.position.size())
            live_constraints = maxi(live_constraints,fit.edges.size())
        particles = maxi(particles,item.solver.position.size())
        distances = maxi(distances,item.solver.edges.size())
        volumes = maxi(volumes,item.solver.volume_cells.size())
        var before: PackedVector3Array = item.solver.position.duplicate()
        var last := Time.get_ticks_usec()
        for tick in 120:
            if tick < 90:
                motion = InputEventScreenDrag.new()
                motion.index = 3
                motion.position = point + Vector2(114. * cos(tick * .063), 20. + sin(tick * .08) * 33.)
                root.push_input(motion, true)
            elif tick == 90:
                touch(motion.position, false)
            await physics_frame
            var now := Time.get_ticks_usec()
            tick_us.append(now - last)
            last = now
            cloth_us.append(game.cloth.physics_us)
            body_us.append(game.tick_us)
            solve_us.append(item.solver.collision_us)
            if "envelope_us" in game.cloth:
                envelope_us.append(game.cloth.envelope_us)
                worn_us.append(game.cloth.worn_us)
            for i in before.size():
                maximum_step = maxf(maximum_step, before[i].distance_to(item.solver.position[i]))
            before = item.solver.position.duplicate()
        expect(item.faults == 0 and item.solver.fault_count == 0,"estado físico em " + id)
        var old_item: WeakRef = weakref(item)
        await open_menu()
        await tap_control(game.interface.wardrobe.options[game.cloth.outfit_id])
        await process_frame
        expect(visible(id) and old_item.get_ref() == null,"restauração em " + id)
        await close_menu()
    expect(detach.size() == 6 and maximum_step<game.core.leg*.35,"continuidade após desprender")
    if not "base" in args:
        # Passos máximos medidos com os mesmos gestos na 1.3.5.1.5.
        var baseline_steps := {"rose": .095961, "buburosto": .084220}
        expect(maximum_step <= float(baseline_steps[model]), "passo máximo frente à 1.3.5.1.5")
    print("MOBILE_PROFILE ",JSON.stringify({"perfil":model,"amostras":cloth_us.size(),"tick_media_ms":mean(tick_us)*.001,"tick_p95_ms":percentile(tick_us,.95)*.001,"tick_p99_ms":percentile(tick_us,.99)*.001,"cloth_p50_ms":percentile(cloth_us,.50)*.001,"cloth_p95_ms":percentile(cloth_us,.95)*.001,"ragdoll_p95_ms":percentile(body_us,.95)*.001,"volumes_p95_ms":percentile(envelope_us,.95)*.001,"worn_p95_ms":percentile(worn_us,.95)*.001,"colisao_p95_ms":percentile(solve_us,.95)*.001,"desprender_mediana_ms":percentile(detach,.5),"desprender_max_ms":percentile(detach,1.),"preparacao_p95_ms":percentile(prepare,.95),"vestida_particulas_max":worn_nodes,"vestida_restricoes_max":live_constraints,"particulas_max":particles,"distancias_max":distances,"tetraedros_max":volumes,"passo_max_mm":maximum_step*1000.,"memoria_amostrada_inicial":memory_before,"memoria_amostrada_final":Performance.get_monitor(Performance.MEMORY_STATIC),"falhas":issues}))
    game.free()
    quit(int(not issues.is_empty()))
