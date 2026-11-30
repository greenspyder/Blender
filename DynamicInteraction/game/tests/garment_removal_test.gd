extends SceneTree

var errors:=PackedStringArray()

func _initialize()->void:call_deferred("run")

func touch(pixel:Vector2,pressed:bool,cancel:=false)->void:
    var event:=InputEventScreenTouch.new()
    event.index=3
    event.position=pixel
    event.pressed=pressed
    event.canceled=cancel
    root.push_input(event,true)

func locate(game,id:String)->Vector2:
    var picker=game.interaction_mode.picker
    var query:Array=picker.prepare_query()
    for rec in game.cloth.worn.records:
        if rec.piece.id!=id:continue
        var surface:Dictionary=rec.surface
        for f in range(0,surface.indices.size(),15):
            var p:=Vector3.ZERO
            for k in 3:p+=Vector3(picker.vertex(surface,surface.indices[f+k]))/3.
            var pixel:Vector2=game.camera.unproject_position(p)
            if game.interface.blocks_input(pixel):continue
            var hit:Dictionary=picker.cast(game.camera,pixel,0.,query)
            if not hit.is_empty() and hit.surface.node==surface.node:
                touch(pixel,true)
                if game.gesture_id==3 and game.cloth.held_piece==id:return pixel
                touch(pixel,false,true)
    return Vector2.INF

func run()->void:
    root.size=Vector2i(640,900)
    var game=load("res://gameplay/main.tscn").instantiate()
    root.add_child(game)
    current_scene=game
    for model in ["rose","buburosto"]:
        if model!=game.profile.character_id:
            if not game.select_character(model):quit(1);return
            await scene_changed
            game=current_scene
        game.set_interaction(1)
        game.interface.open_tab("")
        for i in 40:await physics_frame
        for id in ["blusa","short" if model=="rose" else "calca"]:
            game.cloth.set_layer_enabled(id,true)
            for cancel in [true,false]:
                var p:=locate(game,id)
                if not p.is_finite():
                    errors.append(model+" sem toque visível em "+id)
                    break
                var drag:=InputEventScreenDrag.new()
                drag.index=3
                drag.position=p+Vector2(180,120)
                root.push_input(drag,true)
                touch(drag.position,false,cancel)
                if game.cloth.layer_enabled[id]!=cancel or game.cloth.dropped.has(id)==cancel:
                    errors.append(model+" estado incorreto após soltura de "+id)
            print(model," · ",id," · vestida ",game.cloth.layer_enabled[id]," · no chão ",game.cloth.dropped.has(id))
        if not game.cloth.layer_enabled.calcinha or not game.cloth.layer_enabled.sutia:errors.append(model+" perdeu roupa íntima")
        for id in game.cloth.layers:
            for slot in game.cloth.layers[id].meshes:
                if game.cloth.garment_nodes[slot].visible!=(id in ["sutia","calcinha"]):errors.append(model+" visibilidade "+slot)
        game.cloth.reset_outfit()
        if not game.cloth.dropped.is_empty():errors.append("duplicação após restaurar")
        game.cloth.set_layer_enabled("sutia",false)
        game.cloth.wear_underlayers()
        for id in game.cloth.layers:
            if game.cloth.layer_enabled[id]!=(id in ["sutia","calcinha"]):errors.append("atalho "+model+" "+id)
    game.free()
    print("Remoção por toque · ",errors)
    quit(0 if errors.is_empty() else 1)
