extends "res://tests/garment_removal_test.gd"
func run()->void:
    var args:=OS.get_cmdline_user_args()
    var model:String=args[0] if args.size() else "rose"
    var passed:=true
    var id:String="short" if model=="rose" else "calca"
    var profile=load("res://rig/"+("rose_131" if model=="rose" else "buburosto")+".tres")
    var g=load("res://gameplay/main.tscn").instantiate()
    g.profile=profile
    g.character_catalog=g.character_catalog.duplicate(true)
    g.character_catalog.characters.assign([profile])
    root.add_child(g)
    current_scene=g
    g.interface.set_minimal(true)
    g.cloth.set_quality(0)
    g.cloth.set_layer_enabled(id,true)
    g.set_interaction(1)
    for i in 70:await physics_frame
    var p:=locate(g,id)
    if not p.is_finite():quit(2);return
    var channels:=[]
    for rec in g.cloth.worn.records:
        if rec.piece.id==id:channels.append([rec.arrays[Mesh.ARRAY_TEX_UV],rec.surface.indices])
    var drag:=InputEventScreenDrag.new()
    drag.index=3
    drag.position=p+Vector2(145,24)
    var t:=Time.get_ticks_usec()
    root.push_input(drag,true)
    var detach:=Time.get_ticks_usec()-t
    var item=g.cloth.dropped[id]
    var collision_us:=0.
    var first_grip:Vector3=item.solver.grip_position(item.grip_ids,item.grip_weights)
    var travel:=0.
    var phys:=0.
    var render:=0.
    var time:=Time.get_ticks_usec()
    for i in 260:
        if i==90:touch(drag.position,false)
        await physics_frame
        travel=maxf(travel,first_grip.distance_to(item.solver.grip_position(item.grip_ids,item.grip_weights)))
        collision_us+=item.solver.collision_us
        phys+=g.cloth.physics_us
        render+=g.cloth.render_us
    item.render()
    var ratios:Array[float]=[]
    var floor_min:=INF
    var panel_number:=0
    for panel in item.panels:
        var idx:PackedInt32Array=panel.arrays[Mesh.ARRAY_INDEX]
        var drawn:PackedVector3Array=panel.arrays[Mesh.ARRAY_VERTEX]
        passed=passed and panel.arrays[Mesh.ARRAY_TEX_UV]==channels[panel_number][0] and idx==channels[panel_number][1]
        panel_number+=1
        for v in drawn:floor_min=minf(floor_min,v.y-g.cloth.ground.global_position.y)
        var orig:PackedVector3Array=panel.vertices
        for f in range(0,idx.size(),3):
            for k in 3:
                var a:=idx[f+k]
                var b:=idx[f+(1+k)%3]
                var length:=orig[a].distance_to(orig[b])
                if length>.001:ratios.append(drawn[a].distance_to(drawn[b])/length)
    ratios.sort()
    print(model," piso_min_m ",floor_min," grip_travel ",travel," colisao_us_ultimo_passo ",collision_us/260.," tetras ",item.solver.volume_cells.size()," particles ",item.solver.position.size()," edges ",item.solver.edges.size()," stretch p99 ",ratios[int(ratios.size()*.99)]," max ",ratios[-1]," cloth_us ",phys/260.," mesh_us ",render/260.," host_us/tick ",(Time.get_ticks_usec()-time)/260.," peak_speed ",item.solver.peak_speed," detach_ms ",detach*.001)
    passed=passed and floor_min>=-.0001 and ratios[-1]<1.5 and ratios[int(ratios.size()*.99)]<1.12 and travel>.08
    item.solver.wake()
    item.solver.position[0]=Vector3(NAN,0,0)
    item.step(1./60.,g.cloth.colliders)
    passed=passed and item.faults>0 and item.solver.position[0].is_finite() and g.core.com.is_finite()
    g.interface.wardrobe.options[g.cloth.outfit_id].pressed.emit()
    print("Catálogo: vestida ",g.cloth.layer_enabled[id]," solta ",g.cloth.dropped.has(id))
    passed=passed and g.cloth.piece_state(id)=="Vestida" and g.cloth.dropped.is_empty() and g.cloth.loose_hold==null
    var count_:int=g.cloth.get_child_count()
    for i in 5:
        g.cloth.set_layer_enabled(id,false)
        g.cloth.set_layer_enabled(id,true)
    await process_frame
    passed=passed and g.cloth.get_child_count()<=count_ and g.cloth.piece_state(id)=="Vestida"
    print("Integridade, isolamento e catálogo: ",passed)
    g.free()
    quit(int(not passed))
