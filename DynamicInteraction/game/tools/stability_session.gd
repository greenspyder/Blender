extends "res://tests/player_input_test.gd"
## Um perfil por processo; imprime memória, referências e custo do controlador a cada minuto físico.
func run()->void:
    var args:=OS.get_cmdline_user_args()
    var profile=load("res://rig/"+("rose_131" if args[0]=="rose" else "buburosto")+".tres")
    g=load("res://gameplay/main.tscn").instantiate()
    g.profile=profile
    g.character_catalog=g.character_catalog.duplicate(true)
    g.character_catalog.characters.assign([profile])
    root.add_child(g)
    g.cloth.set_quality(0)
    g.interface.set_minimal(true)
    g.framing.yaw=0.
    g.framing.apply(g.camera)
    var previous:=Time.get_ticks_usec()
    var session_start:=previous
    for minute in 15:
        g.request_action("head",minute%2==0)
        g.cloth.set_layer_enabled("blusa",minute%2==0)
        for tick in Engine.physics_ticks_per_second*60:
            if tick==180:
                var p:Vector2=g.camera.unproject_position(g.core.bodies.fore_l.global_position)
                touch(17,p,true)
                motion(17,p+Vector2(25,-30))
            if tick==300:touch(17,Vector2.ZERO,false)
            await physics_frame
        var wall:=Time.get_ticks_usec()
        print(profile.character_id," minuto ",minute+1," tempo_host_s ",(wall-previous)*.000001," memoria ",int(Performance.get_monitor(Performance.MEMORY_STATIC))," objetos ",int(Performance.get_monitor(Performance.OBJECT_COUNT))," nos ",int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))," orfaos ",int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))," cloth_us ",g.cloth.physics_us," mesh_us ",g.cloth.render_us)
        previous=wall
        check(g.core.com.is_finite() and g.core.gain.head>.1 and g.drag_id==-2,"simulação contínua")
    print("Sessão concluída: ",(Time.get_ticks_usec()-session_start)*.000001," s de relógio, 900 s físicos; ",failures)
    g.free()
    quit(int(not failures.is_empty()))
