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
        g.framing.yaw=0
        g.framing.apply(g.camera)
        for i in 110:await physics_frame
        var p:Vector2=g.camera.unproject_position(g.core.bodies.fore_l.global_position)
        var q:Vector2=g.camera.unproject_position(g.core.bodies.fore_r.global_position)
        touch(11,p,true)
        touch(23,q,true)
        check(g.drag_id==11 and g.second_grip.get("id")==23,"duas pegas "+profile.character_id)
        if not g.second_grip.is_empty():
            var first:String=g.drag_role
            var second:String=g.second_grip.role
            motion(11,p+Vector2(30,-35))
            motion(23,q+Vector2(-20,25))
            for i in 80:await physics_frame
            check(g.core.local_strength[first]<.5 and g.core.local_strength[second]<.5,"autoridade local")
            check(g.core.local_strength.head>.9 and g.camera_gestures.is_empty(),"cabeça e câmera independentes")
            touch(11,p,false)
            check(g.drag_id==23,"segunda fica ativa")
            for i in 80:await physics_frame
            check(g.core.local_strength[first]>.95,"recuperação após soltar")
            touch(23,q,false,true)
        g.cancel_gestures()
        # Suspensão externa controlada pela pelve. O vínculo temporário é a única sustentação.
        var pin:=PinJoint3D.new()
        var anchor:=StaticBody3D.new()
        g.add_child(anchor)
        anchor.global_position=g.core.bodies.pelvis.global_position
        g.add_child(pin)
        pin.global_position=anchor.global_position
        pin.node_a=pin.get_path_to(anchor)
        pin.node_b=pin.get_path_to(g.core.bodies.pelvis)
        var air:=0
        var torque:=0.
        for i in 220:
            if i<100:anchor.position.y+=.006*g.core.leg
            await physics_frame
            if g.core.active_support.is_empty():
                air+=1
                torque=maxf(torque,g.core.applied_torque.head.length())
                check(g.core.applied_force.chest.is_zero_approx(),"força translacional no ar")
        check(air>80 and torque>.00001,"torque de cabeça durante suspensão")
        print(profile.character_id," · suspensão ",air," ticks · torque máximo de cabeça ",torque," N·m")
        g.free()
    print("Controle cooperativo · ",failures)
    quit(int(not failures.is_empty()))
