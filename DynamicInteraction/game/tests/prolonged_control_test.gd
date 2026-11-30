extends "res://tests/player_input_test.gd"

func run()->void:
    root.size=Vector2i(540,800)
    for profile in load("res://gameplay/ui/characters.tres").characters:
        g=load("res://gameplay/main.tscn").instantiate()
        g.profile=profile
        g.character_catalog=g.character_catalog.duplicate(true)
        g.character_catalog.characters.assign([profile])
        root.add_child(g)
        g.interface.set_minimal(true)
        g.framing.yaw=0.
        g.framing.apply(g.camera)
        g.request_action("head",true)
        for i in 180:await physics_frame
        var maximum_gap:=0.
        var grips:=0
        for cycle in 12:
            var side:="fore_l" if cycle%2==0 else "fore_r"
            var start:Vector3=g.core.bodies[side].global_position
            var initial:Vector2=g.camera.unproject_position(start)
            touch(25,initial,true)
            if g.drag_id==25:grips+=1
            for tick in 900:
                if tick<600 and tick%4==0:
                    var offset:=Vector3(sin(tick*.022)*.06,sin(tick*.011)*.11,0.)*float(g.core.leg)
                    motion(25,g.camera.unproject_position(start+offset))
                if tick==600:touch(25,initial,false)
                await physics_frame
                maximum_gap=maxf(maximum_gap,g.core.max_gap/g.core.leg)
            check(g.core.com.is_finite() and g.drag_id==-2 and g.camera_gestures.is_empty(),"soltura e estado finitos")
        check(grips==12 and maximum_gap<.14,"precisão da cadeia e ciclos "+profile.character_id)
        print(profile.character_id," · 90 s físicos · ",grips,"/12 pegas · folga máxima/perna ",maximum_gap)
        g.free()
    print("Interações prolongadas · ",failures)
    quit(int(not failures.is_empty()))
