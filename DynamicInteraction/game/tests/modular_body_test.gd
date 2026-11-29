extends SceneTree

const Game=preload("res://gameplay/main.tscn")
const Profiles=[preload("res://rig/rose_131.tres"),preload("res://rig/buburosto.tres")]
var errors:=PackedStringArray()

func _initialize()->void:call_deferred("run")

func check(ok:bool,message:String)->void:
    if not ok:errors.append(message)

func ticks(count_:int)->void:
    for i in count_:await physics_frame

func sample(game)->Dictionary:
    var result:Dictionary={}
    var picker=game.interaction_mode.picker
    var frames:Dictionary={}
    for record in game.cloth.worn.records:
        if not game.cloth.layers.has(record.piece.id):continue
        var surface:Dictionary=record.surface
        picker.update_surface(surface,frames)
        var node:MeshInstance3D=surface.node
        var points:=PackedVector3Array()
        for i in range(0,surface.vertices.size(),maxi(1,surface.vertices.size()/16)):
            points.append(picker.vertex(surface,i))
        result[str(node.name)+str(surface.surface_index)]=points
        check(node.get_node_or_null(node.skeleton)==game.core.skin and node.get_active_material(surface.surface_index)!=null and surface.influences>0,"Skin e material · "+str(node.name))
    return result

func exercise(p)->void:
    var game=Game.instantiate()
    game.profile=p
    game.character_catalog=game.character_catalog.duplicate()
    game.character_catalog.characters=game.character_catalog.characters.duplicate()
    game.character_catalog.characters.assign([p])
    root.add_child(game)
    var tag:String=p.display_name+" · "
    check(game.ready_to_pose and game.core.bodies.size()==16,tag+"16 segmentos")
    if not game.ready_to_pose:
        game.free()
        return
    game.cloth.set_quality(0)
    await ticks(180)
    print(tag,"apoio ",game.core.active_support," junta ",game.core.max_gap)
    check("foot_l" in game.core.active_support or "foot_r" in game.core.active_support,tag+"apoio dos pés")
    for layer in ["calcinha","sutia"]:
        var other:String="sutia" if layer=="calcinha" else "calcinha"
        check(game.cloth.set_layer_enabled(other,false) and game.cloth.set_layer_enabled(layer,true),tag+layer+" isolada")
        for slot in game.cloth.layers[layer].meshes:
            check(game.cloth.garment_nodes[slot].visible,tag+"peça ativa "+slot)
        for slot in game.cloth.layers[other].meshes:
            check(not game.cloth.garment_nodes[slot].visible,tag+"alternância independente "+slot)
    game.cloth.set_layer_enabled("calcinha",true)
    var initial:=sample(game)
    var peaks:Dictionary={}
    for base in [1,2,3,4,5,0]:
        game.select_base(base)
        await ticks(155)
        check(game.core.com.is_finite() and game.core.max_gap<game.core.leg*.14,tag+"estabilidade em "+game.Library.BASES[base])
        var positions:=sample(game)
        for key in initial:
            var a:PackedVector3Array=initial[key]
            var b:PackedVector3Array=positions[key]
            var peak:=0.
            for i in a.size():
                check(b[i].is_finite(),tag+"vértice finito "+key)
                peak=maxf(peak,a[i].distance_to(b[i]))
            peaks[key]=maxf(peaks.get(key,0.),peak)
    check(initial.size()>=2,tag+"duas camadas no solver")
    for key in peaks:check(peaks[key]>.012 and peaks[key]<game.core.leg*2.,tag+"deformação "+key)
    for id in ["head","arms","flex","squat","sway"]:
        var response:Dictionary=game.request_action(id,true,{"intensity":.65,"amplitude":.7,"speed":1.3,"repeat":true})
        check(response.accepted,tag+id+" "+str(response.reason))
    await ticks(90)
    check(game.composer.actions.head.weight>.5 and game.composer.actions.arms.weight>.5,tag+"composição simultânea")
    game.request_action("head",true,{"paused":true})
    check(game.composer.actions.head.paused,tag+"pausa individual")
    var grip:Dictionary=game.core.apply_grip("palm_l",Vector3.ZERO,game.core.bodies.palm_l.global_position+Vector3.UP*.06,1./120.)
    check(not grip.is_empty(),tag+"interação física")
    game.select_state(3)
    await ticks(45)
    var refused:Dictionary=game.request_action("squat",true)
    check(not refused.accepted and not str(refused.reason).is_empty(),tag+"motivo da inviabilidade")
    game.recover_standing()
    await ticks(330)
    check(game.core.state==4 and game.core.recovery_phase>.95 and game.core.com.is_finite() and game.core.max_gap<.1*game.core.leg,tag+"recuperação")
    print(tag,"deslocamento medido em metros ",peaks," · recuperação ",game.core.state," · erro das juntas ",game.core.max_gap)
    game.free()

func run()->void:
    for p in Profiles:await exercise(p)
    print("Integração corporal · ",errors)
    quit(0 if errors.is_empty() else 1)
