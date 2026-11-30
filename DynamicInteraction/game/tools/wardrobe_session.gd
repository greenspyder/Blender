extends "res://tests/wardrobe_recovery_touch_test.gd"
## Sessão contínua na cena distribuída. Duração configurável em minutos físicos.
func run()->void:
    var args:=OS.get_cmdline_user_args()
    var model:=args[0]
    var minutes:=int(args[1]) if args.size()>1 else 15
    var path:="rose_131" if model=="rose" else "buburosto"
    var profile=load("res://rig/"+path+".tres")
    root.size=Vector2i(480,800)
    game=load("res://gameplay/main.tscn").instantiate()
    game.profile=profile
    game.character_catalog=game.character_catalog.duplicate(true)
    game.character_catalog.characters.assign([profile])
    root.add_child(game)
    current_scene=game
    game.set_interaction(1)
    game.cloth.set_quality(0)
    game.interface.set_minimal(true)
    var start:=Time.get_ticks_msec()
    for minute in minutes:
        var id:String=["blusa","short" if model=="rose" else "calca"][minute%2]
        game.cloth.select_catalog_outfit(game.cloth.outfit_id)
        game.request_action("arms",minute%2==0)
        for tick in Engine.physics_ticks_per_second*60:
            await physics_frame
            if tick==200:expect(await remove(id),"remoção "+id)
            if tick==Engine.physics_ticks_per_second*20:
                game.cloth.select_catalog_outfit(game.cloth.outfit_id)
                expect(visible(id),"restauração "+id)
        expect(game.core.com.is_finite() and game.core.gain.head>.1,"ragdoll")
        print(model," minuto ",minute+1," relógio_s ",(Time.get_ticks_msec()-start)*.001," nós ",get_node_count()," órfãos ",Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)," instâncias soltas ",game.cloth.dropped.size()," memória ",Performance.get_monitor(Performance.MEMORY_STATIC)," falhas ",issues)
    game.free()
    quit(int(not issues.is_empty()))
