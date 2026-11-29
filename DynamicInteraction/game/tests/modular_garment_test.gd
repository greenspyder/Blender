extends SceneTree
const Game=preload("res://gameplay/main.tscn")
var errors:=PackedStringArray()

func _initialize()->void:call_deferred("run")

func ticks(n:int)->void:
    for i in n:await physics_frame

func check(ok:bool,label_:String)->void:
    if not ok:errors.append(label_)

func run()->void:
    var tested:=PackedStringArray()
    for profile in load("res://gameplay/ui/characters.tres").characters.duplicate():
        var g=Game.instantiate()
        g.profile=profile
        g.character_catalog=g.character_catalog.duplicate()
        g.character_catalog.characters=g.character_catalog.characters.duplicate()
        g.character_catalog.characters.assign([profile])
        root.add_child(g)
        await ticks(60)
        var point:Vector2=g.camera.unproject_position(g.core.bodies.chest.global_position)
        for down in [true,false]:
            var touch:=InputEventScreenTouch.new()
            touch.index=2
            touch.position=point
            touch.pressed=down
            root.push_input(touch,true)
            check(g.drag_id==(2 if down else -2),profile.character_id+" toque corporal")
        for id in ["calcinha","sutia"]:g.cloth.set_layer_enabled(id,true)
        var worn=g.cloth.worn
        for id in ["calcinha","sutia"]:
            var peaks:Dictionary={}
            var parts:Array=worn.records.filter(func(record):return record.piece.id==id)
            check(not parts.is_empty(),profile.character_id+" peça "+id)
            if parts.is_empty():continue
            var actual:Dictionary=parts[0].surface
            var hit:={"surface":actual,"face":0,"bary":Vector3(.34,.33,.33)}
            check(worn.begin_grip(hit),profile.character_id+" agarre "+id)
            worn.move_grip(Vector3(.014,.015,.012))
            g.select_base(4)
            for j in 7:
                await ticks(18)
                worn.render()
                for rec in parts:
                    var node:MeshInstance3D=rec.surface.node
                    var index:int=rec.surface.surface_index
                    var drawn:Array=node.mesh.surface_get_arrays(index)
                    var source:Array=rec.original.surface_get_arrays(index)
                    for k in [Mesh.ARRAY_TEX_UV,Mesh.ARRAY_BONES,Mesh.ARRAY_WEIGHTS,Mesh.ARRAY_INDEX]:
                        check(source[k]==drawn[k],profile.character_id+" canais de autoria "+id)
                    var verts:PackedVector3Array=rec.render_vertices
                    var rest:PackedVector3Array=source[Mesh.ARRAY_VERTEX]
                    var peak:=0.
                    for i in range(verts.size()):peak=maxf(peak,verts[i].distance_to(rest[i]))
                    peaks[index]=maxf(peaks.get(index,0.),peak)
            worn.release_grip()
            for peak in peaks.values():check(peak>.00001 and peak<worn.radius*1.1,profile.character_id+" flexibilidade limitada "+id+" "+str(peak))
            var roles:PackedStringArray=parts[0].piece.collider_roles
            check(not roles.is_empty() and not g.cloth.colliders.filter(func(c):return c.role in roles).is_empty(),profile.character_id+" colisores "+id)
            print(profile.character_id," · ",id," · deslocamento local do tecido em metros ",peaks)
        tested.append(g.profile.character_id)
        g.free()
    check(tested.has("rose") and tested.has("buburosto"),"dois modelos reais")
    print("Vestuário e toque contextual · ",errors)
    quit(0 if errors.is_empty() else 1)
