extends Node
## Execute esta cena pelo editor para registrar uma sessão manual da cena principal.
var file:FileAccess
var last_sample:=0
var previous_frame:=0
var worst_frame:=0
var touches:Dictionary={}
var touch_peak:=0
var frame_count:=0

func _ready()->void:
    set_process(false)
    set_process_input(false)
    call_deferred("begin_session")

func begin_session()->void:
    var tree:=get_tree()
    var path:="user://ROSE_1_3_5_1_%s_%d.csv"%[Time.get_datetime_string_from_system().replace(":","-"),Time.get_ticks_usec()]
    file=FileAccess.open(path,FileAccess.WRITE)
    if file:
        file.store_csv_line(PackedStringArray(["segundos_monotonicos","sistema","dispositivo","godot","video","personagem","alvo","estado","motor","ganho_cabeca","apoios","recuperacao","pegas_motoras","toques_simultaneos_max","fps_medio","pior_frame_ms","processo_ms","fisica_ms","tecido_us","malha_us","colisao_us_ultimo_passo","particulas","arestas","volumes","atualizacoes_das_pecas_soltas_ativas","memoria_estatica_bytes","recursos","objetos","nos_orfaos","falhas_motor","falhas_tecido"]))
        file.flush()
        print("ROSE · arquivo da medição: ",ProjectSettings.globalize_path(path))
        # Sobrevive à troca das personagens durante o ensaio. A cena normal não o instala.
        tree.current_scene=null
        last_sample=Time.get_ticks_usec()
        previous_frame=last_sample
        set_process(true)
        set_process_input(true)
    else:
        push_warning("Gravação indisponível: "+error_string(FileAccess.get_open_error()))
    var result:=tree.change_scene_to_file("res://gameplay/main.tscn")
    if result!=OK:push_error("Falha ao abrir a cena principal: "+error_string(result))

func _input(event:InputEvent)->void:
    if event is InputEventScreenTouch:
        if event.pressed and not event.canceled:touches[event.index]=true
        else:touches.erase(event.index)
        touch_peak=maxi(touch_peak,touches.size())

func _process(_delta:float)->void:
    var now:=Time.get_ticks_usec()
    worst_frame=maxi(worst_frame,now-previous_frame)
    previous_frame=now
    frame_count+=1
    var elapsed:=now-last_sample
    if elapsed<1000000:return
    var game=get_tree().current_scene
    if is_instance_valid(game) and game.has_method("posture_status") and game.ready_to_pose:
        var solvers:=[game.cloth.worn.solver]
        if game.cloth.accessory_enabled:solvers.append(game.cloth.accessory.solver)
        var writes:=0
        var secondary_faults:=0
        for item in game.cloth.dropped.values():
            solvers.append(item.solver)
            writes+=item.update_count
            secondary_faults+=maxi(0,item.faults-item.solver.fault_count)
        var particles:=0
        var edges:=0
        var volumes:=0
        var collision_us:=0
        var cloth_faults:=secondary_faults
        for solver in solvers:
            particles+=solver.position.size()
            edges+=solver.edges.size()
            volumes+=solver.volume_cells.size()
            collision_us+=solver.collision_us
            cloth_faults+=solver.fault_count
        var body_faults:=0
        for segment in game.core.bodies.values():body_faults+=segment.fault_count
        var row:=[now*.000001,OS.get_name(),OS.get_model_name(),Engine.get_version_info().string,DisplayServer.get_name(),game.profile.character_id,game.Library.BASES[game.composer.base],game.posture_status(),game.core.state,game.core.gain.head,"|".join(game.core.active_support),game.recovering,game.core.held_roles.size(),touch_peak,frame_count*1000000./elapsed,worst_frame*.001,1000.*Performance.get_monitor(Performance.TIME_PROCESS),1000.*Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS),game.cloth.physics_us,game.cloth.render_us,collision_us,particles,edges,volumes,writes,int(Performance.get_monitor(Performance.MEMORY_STATIC)),int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)),int(Performance.get_monitor(Performance.OBJECT_COUNT)),int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)),body_faults,cloth_faults]
        file.store_csv_line(PackedStringArray(row.map(func(value):return str(value))))
        file.flush()
    touch_peak=touches.size()
    worst_frame=0
    frame_count=0
    last_sample=now
