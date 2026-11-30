extends "res://tests/garment_removal_test.gd"
var serial:=0
var dest:String
func frames(n:int)->void:
    for i in n:
        for t in 4:await physics_frame
        await process_frame
        await RenderingServer.frame_post_draw
        root.get_texture().get_image().save_jpg(dest+"/%04d.jpg"%serial,.86)
        serial+=1
func move(p:Vector2)->void:
    var e:=InputEventScreenDrag.new()
    e.index=3
    e.position=p
    root.push_input(e,true)
func run()->void:
    dest=OS.get_cmdline_user_args()[0]
    root.size=Vector2i(480,640)
    var g=load("res://gameplay/main.tscn").instantiate()
    g.profile=load("res://rig/rose_131.tres")
    g.character_catalog=g.character_catalog.duplicate()
    g.character_catalog.characters=g.character_catalog.characters.duplicate()
    g.character_catalog.characters.assign([g.profile])
    root.add_child(g)
    current_scene=g
    g.cloth.set_layer_enabled("short",true)
    g.set_interaction(1)
    g.interface.set_minimal(true)
    g.select_base(1)
    for i in 140:await physics_frame
    g.framing.yaw=-64.
    g.framing.target.y=.73
    g.framing.zoom=1.95
    g.framing.apply(g.camera)
    await frames(10)
    var p:=locate(g,"short")
    if not p.is_finite():quit(1);return
    for i in 22:
        move(p+Vector2(6.,64.)*(i+1)/22.)
        await frames(1)
    var item=g.cloth.dropped.get("short")
    if item==null:quit(1);return
    await frames(9)
    touch(p+Vector2(6,64),false)
    await frames(4)
    item.render()
    var resumed:=false
    for pos in item.solver.position:
        var screen:Vector2=g.camera.unproject_position(pos)
        if g.interface.blocks_input(screen):continue
        touch(screen,true)
        if g.cloth.loose_hold==item:
            resumed=true
            p=screen
            break
        touch(screen,false)
    if not resumed:print("Falha ao retomar a pega");quit(1);return
    for i in 30:
        move(p+Vector2(24,180)*(i+1)/30.)
        await frames(1)
    for i in 16:
        move(p+Vector2(24+9*i,154-2*i))
        await frames(1)
    var forward:=p+Vector2(159,124)
    for i in 18:
        move(forward+Vector2(2*i,-i))
        await frames(1)
    await frames(10)
    print("Pega ",item.solver.grip_position(item.solver.hold.ids,item.solver.hold.weights)," · destino ",item.solver.hold.goal)
    touch(forward+Vector2(34,-17),false)
    await frames(28)
    var bounds:AABB=item.mesh.get_aabb()
    print("Pés ",g.core.bodies.foot_l.global_position," ",g.core.bodies.foot_r.global_position)
    print("Retomada confirmada · centro final ",bounds.get_center()," · altura máxima ",bounds.end.y)
    g.free()
    quit()
