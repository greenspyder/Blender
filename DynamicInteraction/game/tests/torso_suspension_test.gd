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
        for i in 144:await physics_frame
        var start:Vector3=g.core.bodies.chest.global_position
        var p:Vector2=g.camera.unproject_position(start)
        touch(15,p,true)
        check(g.drag_role=="chest","pega no tórax "+profile.character_id)
        var air:=0
        var upright:=0.
        var low:=1.
        var cervical:=0.
        var deviation:=0.
        for i in 360:
            var goal:Vector2=g.camera.unproject_position(start+Vector3.UP*g.core.leg*.80*smoothstep(0.,1.,i/120.))
            motion(15,goal)
            await physics_frame
            if i>150 and g.core.active_support.is_empty():
                air+=1
                var alignment:float=(g.core.bodies.head.global_position-g.core.bodies.pelvis.global_position).normalized().y
                var physical:Quaternion=g.core.bodies.head.global_basis.orthonormalized().get_rotation_quaternion()
                var desired:Quaternion=g.core.targets.head.basis.orthonormalized().get_rotation_quaternion()
                deviation+=physical.angle_to(desired)
                upright+=alignment
                low=minf(low,alignment)
                cervical=maxf(cervical,g.core.applied_torque.head.length())
        check(air>190 and low>.90 and rad_to_deg(deviation/maxi(1,air))<8. and cervical>.00001,"orientação ativa em suspensão "+profile.character_id)
        print(profile.character_id," · sem chão ",air," · eixo médio ",upright/maxi(air,1)," · desvio médio da cabeça (graus) ",rad_to_deg(deviation/maxi(1,air))," · mínimo ",low," · torque ",cervical," · apoios ",g.core.active_support)
        touch(15,p,false)
        g.free()
    print("Suspensão por toque · ",failures)
    quit(int(not failures.is_empty()))
