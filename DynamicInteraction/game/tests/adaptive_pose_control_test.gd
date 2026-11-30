extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
    var failures:=PackedStringArray()
    for profile in load("res://gameplay/ui/characters.tres").characters:
        var g=load("res://gameplay/main.tscn").instantiate()
        g.profile=profile
        g.character_catalog=g.character_catalog.duplicate(true)
        g.character_catalog.characters.assign([profile])
        root.add_child(g)
        for i in 120:await physics_frame
        for base in [1,2,6,7,8,5,0]:
            g.select_base(base)
            g.request_action("head",true)
            g.request_action("arms",true)
            var gap:=0.
            var supported:=0
            var duration:=660 if base in [7,8] else 380
            for i in duration:
                await physics_frame
                if i>=duration-60 and not g.core.active_support.is_empty():supported+=1
                gap=maxf(gap,g.core.max_gap/g.core.leg)
            var hip:float=g.core.bodies.pelvis.global_position.y/g.core.leg
            var axis:Vector3=g.core.bodies.head.global_position-g.core.bodies.pelvis.global_position
            var face:Vector3=g.core.physical_pose("pelvis").basis*g.core.rest("pelvis").basis.inverse()*Vector3.BACK
            var valid:bool=g.core.com.is_finite() and gap<.18 and supported>30
            if base in [7,8]:valid=valid and absf(axis.normalized().y)<.62 and face.y*(1. if base==7 else -1.)>.40
            if base==0:valid=valid and hip>.86 and axis.normalized().y>.80
            if base==6:valid=valid and hip<.85 and hip>.30
            print(profile.character_id," · ",g.Library.BASES[base]," · pelve/perna %.3f · eixo vertical %.3f · face Y %.3f · folga/perna %.3f · "%[hip,axis.normalized().y,face.y,gap],g.core.active_support)
            if not valid:failures.append(profile.character_id+" "+g.Library.BASES[base])
        g.free()
    print("Posturas físicas · ",failures)
    quit(int(not failures.is_empty()))
