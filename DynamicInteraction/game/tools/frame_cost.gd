extends "res://tests/garment_removal_test.gd"
## Mede intervalos de apresentação com relógio monotônico e sem FPS fixo.
func run()->void:
    if DisplayServer.get_name()=="headless":quit(2);return
    var model:=OS.get_cmdline_user_args()[0]
    var profile=load("res://rig/"+("rose_131" if model=="rose" else "buburosto")+".tres")
    var g=load("res://gameplay/main.tscn").instantiate()
    g.profile=profile
    g.character_catalog=g.character_catalog.duplicate(true)
    g.character_catalog.characters.assign([profile])
    root.add_child(g)
    current_scene=g
    root.size=Vector2i(448,576)
    var id:String="short" if model=="rose" else "calca"
    g.cloth.set_quality(0)
    g.cloth.set_layer_enabled(id,true)
    g.interface.set_minimal(true)
    g.set_interaction(1)
    for i in 80:await physics_frame
    var p:=locate(g,id)
    if not p.is_finite():quit(1);return
    var drag:=InputEventScreenDrag.new()
    drag.index=3
    drag.position=p+Vector2(145,24)
    var t0:=Time.get_ticks_usec()
    root.push_input(drag,true)
    var detach:=Time.get_ticks_usec()-t0
    if not g.cloth.dropped.has(id):quit(1);return
    var samples:Array[float]=[]
    var cloth:=0.
    var mesh_cost:=0.
    var physics:=0.
    var process:=0.
    var mem_start:=Performance.get_monitor(Performance.MEMORY_STATIC)
    var resources_start:=Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)
    var allocation_file:FileAccess
    var first_allocations:=0
    if OS.has_environment("ROSE_ALLOC_FILE") and FileAccess.file_exists(OS.get_environment("ROSE_ALLOC_FILE")):
        allocation_file=FileAccess.open(OS.get_environment("ROSE_ALLOC_FILE"),FileAccess.READ)
        if allocation_file:first_allocations=allocation_file.get_64()
    var start:=Time.get_ticks_usec()
    var prev:=start
    var released:=false
    while prev-start<6000000:
        await process_frame
        await RenderingServer.frame_post_draw
        var now:=Time.get_ticks_usec()
        samples.append((now-prev)*.001)
        if now-start>2200000 and not released:
            touch(drag.position,false)
            released=true
        prev=now
        cloth+=g.cloth.physics_us
        mesh_cost+=g.cloth.render_us
        physics+=Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)
        process+=Performance.get_monitor(Performance.TIME_PROCESS)
    if allocation_file:
        allocation_file.seek(0)
        var calls:=allocation_file.get_64()-first_allocations
        print(model," chamadas_malloc_calloc_realloc ",calls," chamadas_por_frame ",calls/float(samples.size()))
        allocation_file.close()
    samples.sort()
    var n:=samples.size()
    print(model," frames ",n," segundos ",(prev-start)*.000001," FPS ",n*1000000./(prev-start)," frame_ms p50 ",samples[n/2]," p95 ",samples[int(n*.95)]," fisica_ms ",physics*1000./n," processo_ms ",process*1000./n," cloth_ms ",cloth*.001/n," mesh_ms ",mesh_cost*.001/n," detach_ms ",detach*.001," memoria_inicial_final ",mem_start," ",Performance.get_monitor(Performance.MEMORY_STATIC)," recursos_inicial_final ",resources_start," ",Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT))
    g.free()
    quit()
