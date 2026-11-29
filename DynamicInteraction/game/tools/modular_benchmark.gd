extends SceneTree
## Uso: godot --headless --fixed-fps 60 --script tools/modular_benchmark.gd -- <id> <resultado.json> [passos]
func _initialize()->void:call_deferred("run")

func run()->void:
    var args:=OS.get_cmdline_user_args()
    if args.size()<2:quit(2);return
    var id:=args[0]
    var count_:int=int(args[2]) if args.size()>2 else 720
    var cfg:=ConfigFile.new()
    cfg.set_value("player","character",id)
    cfg.set_value("player","physics",1)
    cfg.set_value("player","graphics",1)
    cfg.save("user://gameplay_ui.cfg")
    var t:=Time.get_ticks_usec()
    var game=load("res://gameplay/main.tscn").instantiate()
    root.add_child(game)
    var launch:=Time.get_ticks_usec()-t
    if not game.ready_to_pose or game.profile.character_id!=id:quit(1);return
    for i in 180:await physics_frame
    var memory_start:=int(Performance.get_monitor(Performance.MEMORY_STATIC))
    var objects_start:=int(Performance.get_monitor(Performance.OBJECT_COUNT))
    game.select_base(4)
    game.request_action("head",true,{"repeat":true})
    game.request_action("arms",true,{"repeat":true})
    var physic:=0.
    var deformation:=0.
    var samples:=0
    var frames:=0
    var last_frame:=-1
    var gap:=0.
    var finite:=true
    t=Time.get_ticks_usec()
    for i in count_:
        await physics_frame
        gap=maxf(gap,game.core.max_gap)
        finite=finite and game.core.com.is_finite()
        physic+=game.cloth.physics_us
        if Engine.get_process_frames()!=last_frame:
            last_frame=Engine.get_process_frames()
            deformation+=game.cloth.render_us
            frames+=1
        samples+=1
    var result:={"personagem":id,"passos":samples,"passos_s":Engine.physics_ticks_per_second,"fps_fixo":60,"aquecimento":180,
        "carga_ms":launch/1000.,"tempo_passo_ms":(Time.get_ticks_usec()-t)/1000./samples,"tecido_fisica_us":physic/samples,
        "tecido_ultima_atualizacao_visual_us":deformation/maxi(1,frames),"memoria_inicial_bytes":memory_start,
        "memoria_final_bytes":int(Performance.get_monitor(Performance.MEMORY_STATIC)),
        "objetos_inicio":objects_start,"objetos_fim":int(Performance.get_monitor(Performance.OBJECT_COUNT)),
        "corpos":game.core.bodies.size(),"junta_max_m":gap,"valores_finitos":finite,"renderizador":DisplayServer.get_name(),
        "engine":Engine.get_version_info().string,"plataforma":OS.get_name(),"processador":OS.get_processor_name()}
    var file:=FileAccess.open(args[1],FileAccess.WRITE)
    if file==null:quit(2);return
    file.store_string(JSON.stringify(result,"  ")+"\n")
    file.close()
    print(JSON.stringify(result))
    game.free()
    quit(0 if finite and gap<.08 else 1)
